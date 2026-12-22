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

---------------------------------------------------------------------------
-- Exploracion libre: retomar cada lugar y viajar a los contiguos
--
-- * gameState.resume[lugar] = la ultima decision a la que llegaste en ese lugar (se guarda con
--   la partida y se borra al cambiar de capitulo).
-- * Al volver a un lugar (mapa u opcion "Travel"), Chapters:TravelTarget elige el evento: si la
--   decision guardada es una "de llegada" (la que alcanza el hub sin pasar por otra decision),
--   se entra por el hub, para que salten sus escenas pendientes (recompensas de mision, primeras
--   visitas...); si es una decision interior (hablar con alguien, un rincon del lugar), se vuelve
--   justo ahi.
-- * Las decisiones de llegada de un lugar con hub reciben al final la opcion "Travel", que lista
--   los lugares unidos por camino en el mapa, ya visitados y con hub en este capitulo.

-- Decisiones de llegada de un lugar: las que se alcanzan desde su hub siguiendo dialogos,
-- recompensas y branches (las dos ramas), sin pasar por otra decision. Se cachean por capitulo.
function Chapters:LandingsOf(chapter, place)
    local data = self:GetChapter(chapter)
    local hub = self:HubOf(chapter, place)
    if not data or not hub then return {} end
    data._landings = data._landings or {}
    if data._landings[place] then return data._landings[place] end
    local out, seen, stack = {}, {}, {hub}
    while #stack > 0 do
        local id = table.remove(stack)
        local ev = id and not seen[id] and data.events[id]
        if ev then
            seen[id] = true
            if ev.type == "decision" then
                out[id] = true
            elseif ev.type == "branch" then
                table.insert(stack, ev.onTrue)
                table.insert(stack, ev.onFalse)
            elseif ev.type == "dialogue" or ev.type == "reward" then
                table.insert(stack, ev.nextEvent)
            end
        end
    end
    data._landings[place] = out
    return out
end

-- Evento al que se llega viajando a un lugar (ver arriba). nil si el lugar no tiene hub.
function Chapters:TravelTarget(chapter, place, gameState)
    local hub = self:HubOf(chapter, place)
    if not hub then return nil end
    local last = (gameState.resume or {})[place]
    local ev = last and self:GetEvent(chapter, last)
    if ev and ev.type == "decision" and self:GetPlace(chapter, last) == place
        and not self:LandingsOf(chapter, place)[last] then
        return last
    end
    return hub
end

-- Lugares contiguos (camino en el mapa) al lugar dado, visitados y con hub en el capitulo:
-- lista de nodos del mapa, en el orden de sus caminos
function Chapters:Neighbours(chapter, place, gameState)
    local out = {}
    local node, mapId = WorldMap:FindNode(place)
    local map = node and WorldMap:GetMap(mapId)
    if not map then return out end
    local flags = gameState.flags or {}
    for _, link in ipairs(map.links or {}) do
        local other = (link[1] == place and link[2]) or (link[2] == place and link[1]) or nil
        if other and flags["map_" .. other] and self:HubOf(chapter, other) then
            local n = WorldMap:FindNode(other)
            if n then table.insert(out, n) end
        end
    end
    return out
end

-- Menu "Travel": una opcion por lugar contiguo y "Stay" (vuelve a la decision de la que sale)
function Chapters:HandleTravelMenu(fromEvent, player, gameState, log, logIcons, Utils)
    local place = self:GetPlace(player.chapter, fromEvent)
    local options = {}
    for _, node in ipairs(self:Neighbours(player.chapter, place, gameState)) do
        table.insert(options, {text = node.name, travelTo = node.id})
    end
    table.insert(options, {text = "Stay", nextEvent = fromEvent})
    Utils:AddLogEntry(log, logIcons, 3, 0, "Where to?")
    gameState.waitingForInput = false
    gameState.nextEvent = nil
    gameState.currentDecision = {question = "Where to?", options = options}
    gameState.waitingForDecision = true
end

-- Viaja a un lugar del capitulo actual: log, sonido y su evento (TravelTarget)
function Chapters:TravelTo(place, player, gameState, log, logIcons, Utils)
    local target = self:TravelTarget(player.chapter, place, gameState)
    if not target then return false end
    local node = WorldMap:FindNode(place)
    Utils:AddLogEntry(log, logIcons, 6, 0, Lang:F("You travel to %s.", Lang:T(node and node.name or place)))
    Sound:Play("door")
    self:ExecuteEvent(target, player, gameState, log, logIcons, Utils)
    return true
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

        -- Peligro de la zona (frio, calor, oscuridad, gas): aviso al entrar y daño cada pocos eventos
        self:ApplyHazard(eventId, player, gameState, log, logIcons, Utils)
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

    elseif event.type == "explore" then
        return self:HandleExplore(event, player, gameState, log, logIcons, Utils)

    elseif event.type == "forge" then
        return self:HandleForge(event, player, gameState, log, logIcons, Utils)

    elseif event.type == "minigame" then
        return self:HandleMinigame(event, player, gameState, log, logIcons, Utils)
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

-- Diario de misiones. Cada capitulo puede declarar
--   quests = {{name = "...", start = flag, done = flag, doneText = "...",
--              hints = {{ifFlag/ifNotFlag/ifItem/ifCount/ifGold..., text = "..."}, ..., {text = "..."}}}}
-- El estado sale de los flags (no se guarda nada aparte): una mision esta abierta si su flag
-- start esta puesto y cerrada si tambien lo esta done. La pista es la primera de hints que
-- cumple su condicion (la ultima, sin condicion, es la de por defecto).
-- Devuelve {name, done, hint}: primero las abiertas y luego las hechas, del capitulo mas nuevo al mas viejo.
-- Recompensa de una mision: la del evento del capitulo con questDone = su nombre
-- (items, gold y exp). Se calcula una vez y se guarda en la propia mision.
function Chapters:QuestReward(chapterId, quest)
    if quest.reward == nil then
        quest.reward = false
        for _, ev in pairs(self.list[chapterId].events or {}) do
            if ev.questDone == quest.name then
                quest.reward = {items = ev.items or {}, gold = ev.gold or 0, exp = ev.exp or 0}
                break
            end
        end
    end
    return quest.reward or nil
end

-- Misiones empezadas, en orden: abiertas, completadas y fallidas.
-- Fallida: su flag `fail` esta puesto, o su capitulo ya acabo sin completarla.
-- Cada entrada: name, state ("open" | "done" | "failed"), hint, place (lugar del mapa
-- de la pista activa o de la mision) y reward. Devuelve la lista y los recuentos.
function Chapters:Quests(player, gameState)
    local flags = gameState.flags or {}
    local ids = {}
    for id in pairs(self.list or {}) do table.insert(ids, id) end
    table.sort(ids, function(a, b) return a > b end)
    local open, done, failed = {}, {}, {}
    for _, id in ipairs(ids) do
        for _, q in ipairs(self.list[id].quests or {}) do
            if flags[q.start] then
                local entry = {name = q.name, reward = self:QuestReward(id, q)}
                if flags[q.done] then
                    entry.state, entry.done = "done", true
                    entry.hint = q.doneText or "Quest done."
                    table.insert(done, entry)
                elseif (q.fail and flags[q.fail]) or id < (player.chapter or 0) then
                    entry.state = "failed"
                    entry.hint = q.failText or "Too late. This quest is lost."
                    table.insert(failed, entry)
                else
                    entry.state = "open"
                    entry.place = q.place
                    for _, h in ipairs(q.hints or {}) do
                        if self:CheckCondition(h, player, gameState) then
                            entry.hint = h.text
                            entry.place = h.place or q.place
                            break
                        end
                    end
                    table.insert(open, entry)
                end
            end
        end
    end
    local openCount, doneCount = #open, #done
    for _, entry in ipairs(done) do table.insert(open, entry) end
    for _, entry in ipairs(failed) do table.insert(open, entry) end
    return open, openCount, doneCount
end

function Chapters:HandleDecision(event, player, gameState, log, logIcons, Utils)
    Utils:AddLogEntry(log, logIcons, 3, 0, event.question)
    gameState.clock = (gameState.clock or 0) + 1  -- reloj de reposicion de los comerciantes (Trader)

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

    -- Exploracion libre: se recuerda la decision en su lugar y, si es la de llegada de un lugar
    -- con hub y hay lugares contiguos visitados, se ofrece "Travel" al final
    local eventId = gameState.currentEvent
    local place = self:GetPlace(player.chapter, eventId)
    if place and self:HubOf(player.chapter, place) then
        gameState.resume = gameState.resume or {}
        gameState.resume[place] = eventId
        if self:LandingsOf(player.chapter, place)[eventId]
            and #self:Neighbours(player.chapter, place, gameState) > 0 then
            table.insert(options, {text = "Travel", travel = eventId})
        end
    end

    -- Salvaguarda: si las condiciones esconden todas las opciones (p. ej. al retomar una decision
    -- ya agotada), se vuelve al hub del lugar en vez de dejar la partida sin salida
    if #options == 0 then
        local hub = place and self:HubOf(player.chapter, place)
        if hub and hub ~= eventId then
            if gameState.resume then gameState.resume[place] = nil end
            table.insert(options, {text = "Back", nextEvent = hub})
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
    gameState.combatBoss = event.boss or false     -- musica de jefe (Sound)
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

-- Elige una entrada de la lista segun su weight (1 por defecto), solo entre las que cumplen
-- sus condiciones (ifFlag, ifNotFlag, ifItem...). nil si no queda ninguna.
function Chapters:PickWeighted(list, player, gameState)
    local pool, total = {}, 0
    for _, entry in ipairs(list or {}) do
        if self:CheckCondition(entry, player, gameState) and (entry.weight or 1) > 0 then
            table.insert(pool, entry)
            total = total + (entry.weight or 1)
        end
    end
    if total == 0 then return nil end
    local roll = math.random(1, total)
    for _, entry in ipairs(pool) do
        roll = roll - (entry.weight or 1)
        if roll <= 0 then return entry end
    end
    return pool[#pool]
end

-- Explorar (repetible, desde la decision de un hub; no pone flags salvo los de sus hallazgos):
--   text      (opcional) lo que hace el jugador al buscar
--   chance    % de encuentro (50 por defecto); si no, un hallazgo
--   enemies = {{ids = {18, 18}, weight = 3, ifFlag...}, ...}   grupos posibles
--   finds   = {{items = {...}, gold = N, health = N, text = "...", weight = 2, ifFlag...}, ...}
--   hunger    (opcional, -3 por defecto) lo que cuesta buscar
--   nextEvent el hub: se vuelve a el tras el hallazgo, al ganar o al huir
-- Por dentro reutiliza HandleCombat y HandleReward con un evento hecho al vuelo.
function Chapters:HandleExplore(event, player, gameState, log, logIcons, Utils)
    Utils:AddLogEntry(log, logIcons, 6, 0, event.text or "You search the area...")
    player.hunger = math.max(0, player.hunger + (event.hunger or -3))

    local group = nil
    if math.random(1, 100) <= (event.chance or 50) then
        group = self:PickWeighted(event.enemies, player, gameState)
    end
    if group then
        return self:HandleCombat({
            enemyIds = group.ids,
            onVictory = event.nextEvent,
            onDefeat = "game_over",
            onFlee = event.nextEvent
        }, player, gameState, log, logIcons, Utils)
    end

    local find = self:PickWeighted(event.finds, player, gameState) or {}
    return self:HandleReward({
        items = find.items,
        gold = find.gold,
        health = find.health,
        text = find.text or "You find nothing of use.",
        nextEvent = event.nextEvent
    }, player, gameState, log, logIcons, Utils)
end

---------------------------------------------------------------------------
-- Peligros de zona. El capitulo los declara por lugar (hazards = {lugar = "cold"}) o por
-- fase (phase.hazard = "dark"); el lugar manda. Un effectTag del equipo puesto lo anula
-- (tag; ver Player:HasTag). Solo fuera de combate:
--   damage  quita esa vida cada HAZARD_EVERY eventos (nunca mata: deja 1 HP)
--   penalty resta a las tiradas (check)
--   icon    columna del icono en la fila 2 de statusIcons (la barra de estados lo pinta en x=60)
-- El aviso sale al entrar en la zona (o al cambiar de peligro). gameState.hazard no se guarda:
-- al cargar partida se vuelve a avisar.
Chapters.HAZARD_EVERY = 3
Chapters.HAZARDS = {
    cold = {tag = "WARM", damage = 3, icon = 0,
        enter = "Bitter cold here. Wear something WARM.", hurt = "The cold bites: -%s HP"},
    heat = {tag = "COOL", damage = 3, icon = 1,
        enter = "Scorching heat. Wear something COOL.", hurt = "The heat burns: -%s HP"},
    dark = {tag = "LIGHT", penalty = 3, icon = 2,
        enter = "Pitch dark. Rolls are harder without LIGHT."},
    poison = {tag = "FILTER", damage = 2, icon = 3,
        enter = "Foul gas here. A FILTER mask would help.", hurt = "The gas chokes you: -%s HP"},
}

-- Nombre del peligro del evento (o nil), su definicion y si el equipo protege de el
function Chapters:GetHazard(player, eventId)
    local data = self:GetChapter(player.chapter)
    if not data then return nil end
    local place = self:GetPlace(player.chapter, eventId)
    local name = place and data.hazards and data.hazards[place]
    if not name then
        local phase = self:GetCurrentPhase(player.chapter, eventId)
        name = phase and phase.hazard
    end
    local def = name and self.HAZARDS[name]
    if not def then return nil end
    return name, def, player:HasTag(def.tag)
end

function Chapters:ApplyHazard(eventId, player, gameState, log, logIcons, Utils)
    local name, def, protected = self:GetHazard(player, eventId)
    if name ~= gameState.hazard then
        gameState.hazard = name
        gameState.hazardTicks = 0
        if def then
            Utils:AddLogEntry(log, logIcons, 0, 0, protected and "Your gear protects you here." or def.enter)
        end
    end
    if not def or protected or not def.damage or player.health <= 1 then return end
    gameState.hazardTicks = (gameState.hazardTicks or 0) + 1
    if gameState.hazardTicks >= self.HAZARD_EVERY then
        gameState.hazardTicks = 0
        local dmg = math.min(def.damage, player.health - 1)
        player:minusHealth(dmg)
        Utils:AddLogEntry(log, logIcons, 0, 0, Lang:F(def.hurt or "You lose %s HP", dmg))
        Sound:Seq("hurt")
    end
end

-- Lo que el peligro de la zona resta a las tiradas (0 si no hay o el equipo protege)
function Chapters:HazardPenalty(player, gameState)
    local _, def, protected = self:GetHazard(player, gameState.currentEvent)
    if not def or protected then return 0 end
    return def.penalty or 0
end

-- Tirada de stat: stat + 1d10 >= dc (menos la penalizacion del peligro de la zona)
function Chapters:HandleCheck(event, player, gameState, log, logIcons, Utils)
    local statValue = math.floor(player.stats[event.stat] or 0)
    local roll = math.random(1, 10)
    local penalty = self:HazardPenalty(player, gameState)
    local total = statValue + roll - penalty
    local passed = total >= event.dc

    -- text (opcional): qué se intenta, antes del resultado
    if event.text then
        Utils:AddLogEntry(log, logIcons, 1, 0, event.text)
    end
    if penalty > 0 then
        Utils:AddLogEntry(log, logIcons, 0, 0, Lang:F("Hard to see: -%s to the roll.", penalty))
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
    gameState.clock = (gameState.clock or 0) + 15  -- los comerciantes reponen (Trader.REST_TICKS)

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

-- Minijuego: pesca o cartas (Scripts/Core/Minigame.lua). Igual que la tienda: lo maneja
-- GameController mientras gameState.minigame exista y, al acabar, sigue a nextEvent.
--   {type = "minigame", game = "fishing", casts = 3, text = "...", nextEvent = N}
--   {type = "minigame", game = "cards", npc = "pell", bet = 5, text = "...", nextEvent = N}
-- npc (cartas) es el id de BD.npcs que hace de banca: paga con su oro (Trader:GetGold).
function Chapters:HandleMinigame(event, player, gameState, log, logIcons, Utils)
    if event.text then
        Utils:AddLogEntry(log, logIcons, 1, 0, event.text)
    end

    gameState.waitingForDecision = false
    gameState.currentDecision = nil

    -- Juego desconocido (o cartas sin banca): se sigue la historia con Z
    local ok = event.game == "fishing" or (event.game == "cards" and event.npc and BD.npcs[event.npc])
    if not ok then
        gameState.waitingForInput = true
        gameState.nextEvent = event.nextEvent
        return {type = "minigame"}
    end

    gameState.waitingForInput = false
    gameState.nextEvent = nil
    gameState.minigame = {
        game = event.game,
        npc = event.npc,
        bet = event.bet,
        casts = event.casts,
        nextEvent = event.nextEvent,
    }
    return {type = "minigame"}
end

-- Forja: el herrero sube +1 un arma o una armadura (no accesorios) que lleves, equipada o
-- en el inventario. El nivel va aparte (player.forge[nombre], se guarda) y se ve como "Sword +2".
--   {type = "forge", text = "...", question = "...", maxLevel = 2, nextEvent = N}
-- Coste en BD.forge: levels = {{count = 1, gold = 20}, ...} (unidades del material y oro por
-- nivel), materials = {iron = "Iron ingot", ...} (item de cada material) e items = {Sword = "iron",
-- ...} (material de cada pieza; si no sale, `default`). El nivel maximo es el menor de maxLevel y
-- #levels. Es una decision con opciones generadas: una por
-- item mejorable ("Sword +1") y "Leave" (a nextEvent). Al elegir un item, GameController llama a
-- Chapters:Forge y vuelve a abrir la forja con again = true (sin pasar el tick de evento: ni
-- regeneracion, ni hambre, ni peligro de zona).
local FORGE_SLOTS = {"rHand", "lHand", "head", "body", "feet"}

function Chapters:ForgeMax(event)
    local levels = (BD.forge or {}).levels or {}
    return math.min(event.maxLevel or #levels, #levels)
end

-- Coste de subir esa pieza a ese nivel: {item, count, gold} (nil si no hay ese nivel)
function Chapters:ForgeCost(itemName, level)
    local forge = BD.forge or {}
    local lv = (forge.levels or {})[level]
    if not lv then return nil end
    local material = (forge.items or {})[itemName] or forge.default or "iron"
    return {item = (forge.materials or {})[material] or "Iron ingot", count = lv.count, gold = lv.gold}
end

function Chapters:HandleForge(event, player, gameState, log, logIcons, Utils, again)
    local levels = (BD.forge or {}).levels or {}
    local maxLevel = self:ForgeMax(event)

    if not again then
        if event.text then
            Utils:AddLogEntry(log, logIcons, 1, 0, event.text)
        end
        -- Precio de cada nivel (en unidades del material de la pieza) y que material usa cada una
        Utils:AddLogEntry(log, logIcons, 1, 0, "Each piece is forged with its material: iron, steel, leather, linen or wood.")
        for level = 1, maxLevel do
            local lv = levels[level]
            Utils:AddLogEntry(log, logIcons, 1, 0, Lang:F("+%s: %sx material, %s gold", level, lv.count, lv.gold))
        end
        Utils:AddLogEntry(log, logIcons, 3, 0, event.question or "What should I forge?")
    end

    -- Opciones: lo equipado primero (por hueco) y luego el inventario (por nombre)
    local options, seen = {}, {}
    local function add(name)
        if not name or seen[name] then return end
        seen[name] = true
        local level = player:ForgeLevel(name)
        if player:CanForge(Utils:GetItemData(name)) and level < maxLevel then
            table.insert(options, {text = name, suffix = " +"..(level + 1), forge = name, forgeEvent = event})
        end
    end
    for _, slot in ipairs(FORGE_SLOTS) do add(player.equipment[slot]) end
    local names = {}
    for name in pairs(player.inventory or {}) do table.insert(names, name) end
    table.sort(names)
    for _, name in ipairs(names) do add(name) end

    if #options == 0 and not again then
        Utils:AddLogEntry(log, logIcons, 1, 0, "Nothing to forge.")
    end
    table.insert(options, {text = "Leave", nextEvent = event.nextEvent})

    gameState.waitingForInput = false
    gameState.nextEvent = nil
    gameState.currentDecision = {question = event.question or "What should I forge?", options = options}
    gameState.waitingForDecision = true

    -- Autoguardado (como en las decisiones): al cargar se vuelve a abrir la forja
    if gameState.onDecisionReached then
        gameState.onDecisionReached()
    end
    return {type = "decision", options = options}
end

-- Mejora el item un nivel si llevas el material y el oro. Devuelve true si lo ha forjado.
function Chapters:Forge(option, player, gameState, log, logIcons, Utils)
    local name = option.forge
    local level = player:ForgeLevel(name) + 1
    local c = self:ForgeCost(name, level)
    if not c or level > self:ForgeMax(option.forgeEvent) then return false end

    if (player.inventory[c.item] or 0) < c.count or player.gold < c.gold then
        Utils:AddLogEntry(log, logIcons, 0, 0, Lang:F("You need %s %s, %s gold.", c.count, Lang:T(c.item), c.gold))
        Sound:Play("error")
        return false
    end

    player:removeItemFromInventory(c.item, c.count)
    player.gold = player.gold - c.gold
    player:SetForgeLevel(name, level)
    Utils:AddLogEntry(log, logIcons, 1, 0, Lang:F("%s is now +%s!", Lang:T(name), level))
    Sound:Seq("upgrade")
    return true
end

function Chapters:HandleChapterEnd(event, player, gameState, log, logIcons, Utils)
    Utils:AddLogEntry(log, logIcons, 3, 0, event.text)
    Utils:AddLogEntry(log, logIcons, 3, 0, Lang:F("End of Chapter %s", player.chapter))
    Sound:Jingle("chapter")

    -- Solo se pasa al siguiente capítulo si existe su evento de entrada (startEvent, o 0).
    -- Si no, final limpio.
    local startEvent = event.startEvent or 0
    if event.nextChapter and self:GetEvent(event.nextChapter, startEvent) then
        -- Mientras se espera Z sigue el fondo del capitulo que acaba: el nuevo solo se ve
        -- en su tarjeta de titulo (DrawBackground lee heldBackground)
        gameState.heldBackground = {chapter = player.chapter, event = gameState.currentEvent}
        gameState.resume = {}  -- los lugares retomables son del capitulo que acaba
        player.chapter = event.nextChapter
        player.subChapter = event.nextSubchapter

        -- El fondo pasa ya a la fase del evento de entrada (si no, mientras se espera Z,
        -- se buscaría el id del chapter_end en el capítulo nuevo)
        gameState.currentEvent = startEvent
        gameState.chapterCardFor = event.nextChapter  -- tarjeta de titulo al pulsar Z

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
