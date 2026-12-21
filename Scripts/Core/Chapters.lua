-- Chapters.lua - Motor de capitulos y eventos (comun a todos los cartuchos).
-- Los datos de cada historia estan en Scripts/Carts/CartN/CNChapters.lua.
local Enemy = require("/Scripts/Core/Enemy.lua")
local BD = require("/Scripts/Data/BD.lua")
local Lang = require("/Scripts/Core/Lang.lua")
local WorldMap = require("/Scripts/Core/WorldMap.lua")
local Sound = require("/Scripts/Core/Sound.lua")

local Chapters = {}

---------------------------------------------------------------------------
-- Event Data Retrieval

-- Capítulos por número del cartucho activo: Cartridge:Load pone aquí la lista del cartucho
-- (por ejemplo C1Chapters.list). chapter_end solo pasa al siguiente si existe su evento
-- startEvent (0 si no lo lleva).
Chapters.list = {}

function Chapters:GetChapter(chapter)
    return self.list[chapter or 0]
end

function Chapters:GetEvent(chapter, eventId)
    local data = self:GetChapter(chapter)
    if data then
        return data.events[eventId]
    end
    return nil
end

-- Fase (y con ella el fondo) que contiene el evento; si no está en ninguna, la fase 1
function Chapters:GetCurrentPhase(chapter, eventId)
    local data = self:GetChapter(chapter)
    if not data then return nil end
    for _, phase in pairs(data.phases) do
        for _, evId in ipairs(phase.events) do
            if evId == eventId then
                return phase
            end
        end
    end
    return data.phases[1]
end

-- Lugar del mapa (WorldMap) donde ocurre el evento: el de chapter.places (id -> lista de eventos)
-- o, si no esta en ninguno, el place de su fase. nil si el capitulo no dice nada.
local placeIndex = setmetatable({}, {__mode = "k"})  -- cache por capitulo: eventId -> lugar

function Chapters:GetPlace(chapter, eventId)
    local data = self:GetChapter(chapter)
    if not data then return nil end
    local index = placeIndex[data]
    if not index then
        index = {}
        for place, events in pairs(data.places or {}) do
            for _, evId in ipairs(events) do index[evId] = place end
        end
        placeIndex[data] = index
    end
    if index[eventId] then return index[eventId] end
    local phase = self:GetCurrentPhase(chapter, eventId)
    return phase and phase.place or nil
end

-- Todos los lugares de un capitulo (los de places y los de sus fases)
function Chapters:PlacesOf(chapter)
    local data = self:GetChapter(chapter)
    local out = {}
    if not data then return out end
    for place in pairs(data.places or {}) do table.insert(out, place) end
    for _, phase in pairs(data.phases or {}) do
        if phase.place then table.insert(out, phase.place) end
    end
    return out
end

-- Viaje desde el mapa: hubs = {lugar = evento} del capitulo (la entrada del lugar: su decision
-- principal o un branch que lleva a ella). Solo se viaja esperando una decision en un lugar que
-- tiene hub: los lugares sin hub (el del jefe, la escena final) no dejan salir a mitad de escena.
function Chapters:HubOf(chapter, place)
    local data = self:GetChapter(chapter)
    return data and data.hubs and place and data.hubs[place] or nil
end

function Chapters:AtHub(chapter, eventId, gameState)
    if not gameState.waitingForDecision then return false end
    return self:HubOf(chapter, self:GetPlace(chapter, eventId)) ~= nil
end

-- Al cargar partida: marca sin avisar los lugares de los capitulos anteriores y el actual
-- (las partidas de antes del mapa no los tienen)
function Chapters:RestoreMap(gameState, chapter, eventId)
    for c = 0, (chapter or 0) - 1 do
        for _, place in ipairs(self:PlacesOf(c)) do
            WorldMap:Visit(gameState, place)
        end
    end
    WorldMap:Visit(gameState, self:GetPlace(chapter, eventId))
    WorldMap.fresh = false
end

---------------------------------------------------------------------------
-- Event Handlers (dispatch only, no logic)

function Chapters:ExecuteEvent(eventId, player, gameState, log, logIcons, Utils)
    local event = self:GetEvent(player.chapter, eventId)
    if not event then
        return
    end

    -- Evento actual (lo usan la fase/fondo y el guardado)
    gameState.currentEvent = eventId

    -- setFlag (opcional, cualquier tipo): marca un flag de historia en cuanto se entra al evento
    if event.setFlag then
        gameState.flags = gameState.flags or {}
        gameState.flags[event.setFlag] = true
    end

    -- sound (opcional, cualquier tipo): efecto al entrar al evento (nombre de Sound.sfx)
    if event.sound then
        Sound:Seq(event.sound)
    end

    -- Mapa: el lugar del evento queda visitado (la primera vez, aviso en el log);
    -- reveal (opcional) descubre lugares en el mapa sin visitarlos
    local newPlace = WorldMap:Visit(gameState, self:GetPlace(player.chapter, eventId))
    if newPlace then
        Utils:AddLogEntry(log, logIcons, 6, 0, Lang:F("New place: %s", Lang:T(newPlace.name)))
        Sound:Seq("discover")
    end
    if event.reveal then
        WorldMap:Reveal(gameState, event.reveal)
        if not newPlace then Sound:Seq("discover") end
        Utils:AddLogEntry(log, logIcons, 6, 0, "Your map has new places.")
    end

    -- Misiones secundarias (opcional, cualquier tipo): solo avisan en el log; su estado son flags
    if event.questStart then
        Utils:AddLogEntry(log, logIcons, 3, 0, Lang:F("New quest: %s", Lang:T(event.questStart)))
        Sound:Seq("discover")
    end
    if event.questDone then
        Utils:AddLogEntry(log, logIcons, 3, 0, Lang:F("Quest done: %s", Lang:T(event.questDone)))
        Sound:Seq("upgrade")
    end

    -- Bifurcación instantánea: no cuenta como turno (sin buffs ni regeneración)
    if event.type == "branch" then
        return self:HandleBranch(event, player, gameState, log, logIcons, Utils)
    end

    -- Update player status effects each turn (outside combat)
    if not gameState.inCombat then
        player:UpdateBuffs(log, logIcons, Utils)
        player:UpdateDebuffs(log, logIcons, Utils)

        -- Regeneración natural (sub-stat healthRegen = 0.5*VIT, la mitad por evento):
        -- solo con el estómago lleno (hambre >= 25) y sin matar ni curar a un muerto
        if player.health > 0 and player.health < player.maxHealth and player.hunger >= 25 then
            player:plusHealth(math.max(1, math.floor((player.subStats.healthRegen or 0) / 2)))
        end
    end

    if event.type == "dialogue" then
        return self:HandleDialogue(event, player, gameState, log, logIcons, Utils)

    elseif event.type == "decision" then
        return self:HandleDecision(event, player, gameState, log, logIcons, Utils)

    elseif event.type == "combat" then
        return self:HandleCombat(event, player, gameState, log, logIcons, Utils)

    elseif event.type == "reward" then
        return self:HandleReward(event, player, gameState, log, logIcons, Utils)

    elseif event.type == "check" then
        return self:HandleCheck(event, player, gameState, log, logIcons, Utils)

    elseif event.type == "rest" then
        return self:HandleRest(event, player, gameState, log, logIcons, Utils)

    elseif event.type == "shop" then
        return self:HandleShop(event, player, gameState, log, logIcons, Utils)

    elseif event.type == "chapter_end" then
        return self:HandleChapterEnd(event, player, gameState, log, logIcons, Utils)
    end
end

function Chapters:HandleDialogue(event, player, gameState, log, logIcons, Utils)
    Utils:AddLogEntry(log, logIcons, 1, 0, event.text)

    gameState.waitingForInput = true
    gameState.nextEvent = event.nextEvent

    return {type = "dialogue", waitInput = true}
end

-- Condiciones (todas opcionales; si hay varias, se tienen que cumplir todas):
--   ifFlag / ifNotFlag = "nombre"      flag de historia puesto (o no) con setFlag
--   ifItem = "Ítem", ifCount = N       llevar al menos N (1 por defecto) en el inventario
--   ifGold = N                         llevar al menos N de oro
-- Las usan las opciones de las decisiones y los eventos "branch".
function Chapters:CheckCondition(cond, player, gameState)
    local flags = gameState.flags or {}
    if cond.ifFlag and not flags[cond.ifFlag] then return false end
    if cond.ifNotFlag and flags[cond.ifNotFlag] then return false end
    if cond.ifItem and ((player.inventory or {})[cond.ifItem] or 0) < (cond.ifCount or 1) then return false end
    if cond.ifGold and (player.gold or 0) < cond.ifGold then return false end
    return true
end

function Chapters:HandleDecision(event, player, gameState, log, logIcons, Utils)
    Utils:AddLogEntry(log, logIcons, 3, 0, event.question)

    -- Clear any previous state
    gameState.waitingForInput = false
    gameState.nextEvent = nil

    -- Solo las opciones cuyas condiciones se cumplen (cada decisión debe tener
    -- al menos una opción sin condiciones, como "Go back")
    local options = {}
    for _, option in ipairs(event.options or {}) do
        if self:CheckCondition(option, player, gameState) then
            table.insert(options, option)
        end
    end

    gameState.currentDecision = {question = event.question, options = options}
    gameState.waitingForDecision = true

    -- Autoguardado en cada decisión (punto estable: nada a medias)
    if gameState.onDecisionReached then
        gameState.onDecisionReached()
    end

    return {type = "decision", options = options}
end

-- Combate contra uno o varios enemigos: enemyIds = {...} (o enemyId, formato antiguo)
function Chapters:HandleCombat(event, player, gameState, log, logIcons, Utils)
    local ids = event.enemyIds or {event.enemyId}
    local enemies = {}
    for _, id in ipairs(ids) do
        local enemy = Enemy:new(id)
        if enemy then
            table.insert(enemies, enemy)
        end
    end

    if #enemies == 0 then
        -- Datos rotos: no bloquear la partida
        gameState.waitingForInput = true
        gameState.nextEvent = event.onVictory
        return {type = "combat_skip"}
    end

    if #enemies == 1 then
        Utils:AddLogEntry(log, logIcons, 0, 0, Lang:F("A %s appears!", Lang:T(enemies[1].name)))
    else
        local names = {}
        for _, e in ipairs(enemies) do table.insert(names, Lang:T(e.name)) end
        Utils:AddLogEntry(log, logIcons, 0, 0, Lang:F("Enemies appear: %s!", table.concat(names, ", ")))
    end

    gameState.inCombat = true
    gameState.enemies = enemies
    gameState.targetIndex = 1
    gameState.selectingTarget = false
    gameState.pendingAction = nil
    gameState.combatVictoryEvent = event.onVictory
    gameState.combatDefeatEvent = event.onDefeat
    gameState.combatFleeEvent = event.onFlee      -- nil = no se puede huir
    gameState.combatBoss = event.boss == true     -- musica de jefe (Sound)
    gameState.playerTurn = true

    return {type = "combat_start", enemies = enemies}
end

function Chapters:HandleReward(event, player, gameState, log, logIcons, Utils)
    -- Quitar ítems (entregas): removeItems = {{"Ítem", N}, ...}
    for _, entry in ipairs(event.removeItems or {}) do
        if player:removeItemFromInventory(entry[1], entry[2] or 1) then
            Utils:AddLogEntry(log, logIcons, 1, 0, Lang:F("You give: %sx %s", entry[2] or 1, Lang:T(entry[1])))
        end
    end

    -- Add items
    for _, itemName in ipairs(event.items or {}) do
        if player:addItemToInventory(itemName, 1) then
            Utils:AddLogEntry(log, logIcons, 1, 0, Lang:F("You get: %s", Lang:T(itemName)))
            Sound:Seq("item")
        else
            Utils:AddLogEntry(log, logIcons, 0, 0, Lang:F("No room for %s", Lang:T(itemName)))
        end
    end

    -- Gold
    if event.gold then
        player.gold = math.max(0, player.gold + event.gold)
        if event.gold > 0 then Sound:Seq("coin") end
    end

    -- Health (negativo = daño; fuera de combate nunca mata)
    if event.health then
        if event.health >= 0 then
            player:plusHealth(event.health)
            if event.health > 0 then Sound:Seq("skill_heal") end
        else
            player:minusHealth(math.min(-event.health, player.health - 1))
            Sound:Seq("hurt")
        end
    end

    -- EXP (misiones): sube de nivel igual que en combate
    if event.exp then
        Utils:AddLogEntry(log, logIcons, 1, 0, Lang:F("You gained %s EXP", event.exp))
        local pointsBefore, skillPointsBefore = player.points, player.skillPoints
        local levels = player:addExp(event.exp)
        if levels and levels > 0 then
            Utils:AddLogEntry(log, logIcons, 3, 0, Lang:F("Level up! You are now level %s!", player.level))
            Sound:Jingle("levelUp")
            Utils:AddLogEntry(log, logIcons, 3, 0, Lang:F("+%s stat pts (S), +%s skill pts (D). HP and MP restored.",
                player.points - pointsBefore, player.skillPoints - skillPointsBefore))
        end
    end

    -- Modify hunger
    if event.hunger then
        player.hunger = math.min(100, player.hunger + event.hunger)
    end

    -- Modify sleep
    if event.sleepyness then
        player.sleepyness = math.min(100, player.sleepyness + event.sleepyness)
    end

    Utils:AddLogEntry(log, logIcons, 1, 0, event.text)

    gameState.waitingForInput = true
    gameState.nextEvent = event.nextEvent

    return {type = "reward"}
end

-- Tirada de stat: stat + 1d10 >= dc
function Chapters:HandleCheck(event, player, gameState, log, logIcons, Utils)
    local statValue = math.floor(player.stats[event.stat] or 0)
    local roll = math.random(1, 10)
    local total = statValue + roll
    local passed = total >= event.dc

    -- text (opcional): qué se intenta, antes del resultado
    if event.text then
        Utils:AddLogEntry(log, logIcons, 1, 0, event.text)
    end

    local statName = event.stat:sub(1, 1):upper()..event.stat:sub(2)
    Utils:AddLogEntry(log, logIcons, 3, 0, Lang:F("%s check: %s + %s = %s vs %s", Lang:T(statName), statValue, roll, total, event.dc)
        ..Lang:T(passed and " Success!" or " Fail!"))

    gameState.waitingForInput = true
    gameState.nextEvent = passed and event.onPass or event.onFail
    Sound:Seq(passed and "item" or "error")

    return {type = "check", passed = passed}
end

-- Bifurcación: salta al instante a onTrue si se cumplen sus condiciones (ver CheckCondition)
-- y si no a onFalse. No escribe nada ni espera a Z.
function Chapters:HandleBranch(event, player, gameState, log, logIcons, Utils)
    local target = self:CheckCondition(event, player, gameState) and event.onTrue or event.onFalse
    if target and self:GetEvent(player.chapter, target) then
        return self:ExecuteEvent(target, player, gameState, log, logIcons, Utils)
    end
    -- Datos rotos: no bloquear la partida
    gameState.waitingForInput = true
    gameState.nextEvent = nil
    return {type = "branch"}
end

-- Descanso: 50% de la vida, maná lleno, +40 sueño, -10 hambre
function Chapters:HandleRest(event, player, gameState, log, logIcons, Utils)
    player:plusHealth(math.floor(player.maxHealth * 0.5))
    player.mana = player.maxMana
    player.sleepyness = math.min(100, player.sleepyness + 40)
    player.hunger = math.max(0, player.hunger - 10)

    Utils:AddLogEntry(log, logIcons, 1, 0, event.text)
    Utils:AddLogEntry(log, logIcons, 3, 0, "HP and MP restored. +40 sleep, -10 hunger.")
    Sound:Jingle("rest")

    gameState.waitingForInput = true
    gameState.nextEvent = event.nextEvent

    return {type = "rest"}
end

-- Tienda: abre la pantalla de compra y venta del comerciante (event.trader, de BD.npcs).
-- La maneja GameController mientras gameState.trader exista; al salir con X sigue a nextEvent.
function Chapters:HandleShop(event, player, gameState, log, logIcons, Utils)
    if event.text then
        Utils:AddLogEntry(log, logIcons, 1, 0, event.text)
    end

    gameState.waitingForDecision = false
    gameState.currentDecision = nil

    -- Sin comerciante válido no hay tienda: se sigue la historia con Z
    if not (event.trader and BD.npcs[event.trader]) then
        gameState.waitingForInput = true
        gameState.nextEvent = event.nextEvent
        return {type = "shop"}
    end

    gameState.waitingForInput = false
    gameState.nextEvent = nil
    Sound:Seq("door")
    gameState.trader = {
        npc = event.trader,
        nextEvent = event.nextEvent,
        tab = "buy",       -- "buy" o "sell"
        index = 1,         -- ítem seleccionado en la lista de la pestaña (desde 1)
        onTabs = false,    -- true: el cursor está en las pestañas BUY / SELL
        scroll = 0,        -- filas de la rejilla desplazadas
        popup = nil,       -- {amount, timer}: +N / -N de oro en el pie
    }
    return {type = "shop"}
end

function Chapters:HandleChapterEnd(event, player, gameState, log, logIcons, Utils)
    Utils:AddLogEntry(log, logIcons, 3, 0, event.text)
    Utils:AddLogEntry(log, logIcons, 3, 0, Lang:F("End of Chapter %s", player.chapter))
    Sound:Jingle("chapter")

    -- Solo se pasa al siguiente capítulo si existe su evento de entrada (startEvent, o 0).
    -- Si no, final limpio.
    local startEvent = event.startEvent or 0
    if event.nextChapter and self:GetEvent(event.nextChapter, startEvent) then
        player.chapter = event.nextChapter
        player.subChapter = event.nextSubchapter

        -- El fondo pasa ya a la fase del evento de entrada (si no, mientras se espera Z,
        -- se buscaría el id del chapter_end en el capítulo nuevo)
        gameState.currentEvent = startEvent

        -- Z arranca el capítulo nuevo desde su evento de entrada
        gameState.waitingForInput = true
        gameState.nextEvent = startEvent
        return {type = "chapter_end"}
    end

    Utils:AddLogEntry(log, logIcons, 3, 0, "To be continued...")

    gameState.waitingForInput = false
    gameState.nextEvent = nil
    gameState.chapterComplete = true

    return {type = "chapter_end"}
end

---------------------------------------------------------------------------

return Chapters
