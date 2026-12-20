-- Chapters.lua - Chapter data and narrative structure ONLY
local Enemy = require("/Scripts/Core/Enemy.lua")

local Chapters = {}

---------------------------------------------------------------------------
-- CHAPTER 0: "Awakening in Darkness"
--
-- Grafo de eventos (ids):
--   0 -> 1 {Look around: 2 -> combate 100 -> 3 | Go forward: 3 | Search for exit: 10}
--   3 -> 4 {Go forward: 5 | Find exit: 10}
--   10 -> combate 104 (babosa) -> 11 (provisiones) -> 12 -> 5
--   5 -> combate 101 (rata + murcielago) -> 6 -> 7 tirada AGI {pasa: 8 -> 50 | falla: 9 -> 13 -> combate 105 (arana) -> 50}
--   50 -> 51 {Trade: 52 tienda -> 51 | Rest: 53 -> 56 {Trade: 57 -> 56 | Move on: 14} | Move on: 14}
--   14 -> combate 103 (cucaracha) -> 15 -> combate 102 (jefe: rata de la plaga + rata alfa)
--   -> 20 -> 21 {Climb stairs: 30 | Explore tunnel: 40}  (fin de capitulo)
--
-- onFlee: a donde va el jugador si huye (sin recompensas). Sin onFlee no se puede huir (jefes).
-- Huir de la babosa (104) salta el almacen: vuelve al camino (12) sin las provisiones.

-- Género del chatarrero (las dos tiendas, 52 y 57, venden lo mismo)
local SCAVENGER_STOCK = {
    {item = "Health Potion", price = 15},
    {item = "Bread", price = 5},
    {item = "Katana", price = 40}
}

Chapters.CHAPTER_0 = {
    id = 0,
    name = "Awakening",

    -- ==================== PHASES (for background changes) ====================
    phases = {
        [1] = {
            name = "Sewers",
            background = "sewersBG",
            events = {0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 20, 21, 30, 40,
                      50, 51, 52, 53, 56, 57, 100, 101, 102, 103, 104, 105} -- All events use sewers background
        }
    },

    -- ==================== EVENTS ====================
    events = {
        -- Event 0: Intro dialogue
        [0] = {
            type = "dialogue",
            text = "You wake up in darkness... You're in sewers. You must escape.",
            nextEvent = 1
        },

        -- Event 1: FIRST DECISION (before any combat)
        [1] = {
            type = "decision",
            question = "What do you want to do?",
            options = {
                {text = "Look around", nextEvent = 2},
                {text = "Go forward", nextEvent = 3},
                {text = "Search for exit", nextEvent = 10}
            }
        },

        -- Event 2: Look around (leads to combat)
        [2] = {
            type = "dialogue",
            text = "You notice a suspicious shape in the dark... It's a rat!",
            nextEvent = 100
        },

        -- Event 100: First combat
        [100] = {
            type = "combat",
            enemyIds = {1}, -- Weak rat
            onVictory = 3,
            onFlee = 3,
            onDefeat = "game_over"
        },

        -- Event 3: After first combat OR direct path
        [3] = {
            type = "dialogue",
            text = "You see two paths ahead.",
            nextEvent = 4
        },

        -- Event 4: Second decision
        [4] = {
            type = "decision",
            question = "Which path to take?",
            options = {
                {text = "Go forward", nextEvent = 5},
                {text = "Find exit", nextEvent = 10}
            }
        },

        -- Branch A: Go forward
        [5] = {
            type = "dialogue",
            text = "You advance carefully... Squeaks and flapping wings!",
            nextEvent = 101
        },

        [101] = {
            type = "combat",
            enemyIds = {2, 4}, -- Rat + Sewer bat
            onVictory = 6,
            onFlee = 6,
            onDefeat = "game_over"
        },

        -- La grieta: tirada de agilidad
        [6] = {
            type = "dialogue",
            text = "A wide crack splits the tunnel floor. You must jump.",
            nextEvent = 7
        },

        [7] = {
            type = "check",
            stat = "agility",
            dc = 9,
            onPass = 8,
            onFail = 9
        },

        [8] = {
            type = "dialogue",
            text = "You leap across with ease.",
            nextEvent = 50
        },

        [9] = {
            type = "reward",
            health = -5,
            text = "You slip and scrape your knees on the far edge. -5 HP",
            nextEvent = 13
        },

        -- Al caer, la araña del nido de la grieta sale a por ti
        [13] = {
            type = "dialogue",
            text = "Sticky threads cling to your hands... Something skitters down!",
            nextEvent = 105
        },

        [105] = {
            type = "combat",
            enemyIds = {8}, -- Sewer spider
            onVictory = 50,
            onFlee = 50,
            onDefeat = "game_over"
        },

        -- El chatarrero
        [50] = {
            type = "dialogue",
            text = "An old scavenger sits by a small fire, surrounded by junk.",
            nextEvent = 51
        },

        [51] = {
            type = "decision",
            question = "\"Need something, kid?\"",
            options = {
                {text = "Trade", nextEvent = 52},
                {text = "Rest by the fire", nextEvent = 53},
                {text = "Move on", nextEvent = 14}
            }
        },

        [52] = {
            type = "shop",
            text = "\"Take a look.\"",
            stock = SCAVENGER_STOCK,
            nextEvent = 51
        },

        [53] = {
            type = "rest",
            text = "You rest by the fire. The scavenger hums an old song.",
            nextEvent = 56
        },

        -- Después de descansar ya no se puede volver a descansar
        [56] = {
            type = "decision",
            question = "\"Anything else?\"",
            options = {
                {text = "Trade", nextEvent = 57},
                {text = "Move on", nextEvent = 14}
            }
        },

        [57] = {
            type = "shop",
            text = "\"Take a look.\"",
            stock = SCAVENGER_STOCK,
            nextEvent = 56
        },

        [14] = {
            type = "dialogue",
            text = "Deeper in, something big crawls over a pile of trash.",
            nextEvent = 103
        },

        [103] = {
            type = "combat",
            enemyIds = {6}, -- Giant roach
            onVictory = 15,
            onFlee = 15,
            onDefeat = "game_over"
        },

        -- Branch B: Find exit
        [10] = {
            type = "dialogue",
            text = "You find a storage room... but a slime guards it!",
            nextEvent = 104
        },

        [104] = {
            type = "combat",
            enemyIds = {5}, -- Green slime
            onVictory = 11,
            onFlee = 12,
            onDefeat = "game_over"
        },

        [11] = {
            type = "reward",
            items = {"Glass jar", "Red herb", "Bread"},
            hunger = 20,
            text = "You eat something and pack some supplies. +20 hunger.",
            nextEvent = 12
        },

        [12] = {
            type = "dialogue",
            text = "You return to the main path.",
            nextEvent = 5 -- Converges with branch A
        },

        -- Event 15: Pre-boss
        [15] = {
            type = "dialogue",
            text = "A huge shadow appears... It's the alpha rat and its pack!",
            nextEvent = 102
        },

        [102] = {
            type = "combat",
            enemyIds = {7, 3}, -- Plague rat + Alpha Rat (jefe)
            onVictory = 20,
            onDefeat = "game_over"
        },

        -- Event 20: Post-boss final decision
        [20] = {
            type = "dialogue",
            text = "You defeated the alpha rat! You see stairs and a tunnel.",
            nextEvent = 21
        },

        [21] = {
            type = "decision",
            question = "Which way to take?",
            options = {
                {text = "Climb stairs", nextEvent = 30},
                {text = "Explore tunnel", nextEvent = 40}
            }
        },

        -- Ending A: City
        [30] = {
            type = "chapter_end",
            text = "You climb the stairs and reach a city.",
            nextChapter = 1,
            nextSubchapter = 0
        },

        -- Ending B: Dungeons
        [40] = {
            type = "chapter_end",
            text = "You delve into the dark tunnel...",
            nextChapter = 1,
            nextSubchapter = 1
        }
    }
}

---------------------------------------------------------------------------
-- Event Data Retrieval

-- Capítulos por número. Para añadir uno: Chapters.CHAPTER_N = {...} y Chapters.list[N] = Chapters.CHAPTER_N.
-- chapter_end solo pasa al siguiente si existe su evento 0.
Chapters.list = {
    [0] = Chapters.CHAPTER_0
}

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

---------------------------------------------------------------------------
-- Event Handlers (dispatch only, no logic)

function Chapters:ExecuteEvent(eventId, player, gameState, log, logIcons, Utils)
    local event = self:GetEvent(player.chapter, eventId)
    if not event then
        return
    end

    -- Evento actual (lo usan la fase/fondo y el guardado)
    gameState.currentEvent = eventId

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

function Chapters:HandleDecision(event, player, gameState, log, logIcons, Utils)
    Utils:AddLogEntry(log, logIcons, 3, 0, event.question)

    -- Clear any previous state
    gameState.waitingForInput = false
    gameState.nextEvent = nil

    gameState.currentDecision = event
    gameState.waitingForDecision = true

    -- Autoguardado en cada decisión (punto estable: nada a medias)
    if gameState.onDecisionReached then
        gameState.onDecisionReached()
    end

    return {type = "decision", options = event.options}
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
        Utils:AddLogEntry(log, logIcons, 0, 0, "A "..enemies[1].name.." appears!")
    else
        local names = {}
        for _, e in ipairs(enemies) do table.insert(names, e.name) end
        Utils:AddLogEntry(log, logIcons, 0, 0, "Enemies appear: "..table.concat(names, ", ").."!")
    end

    gameState.inCombat = true
    gameState.enemies = enemies
    gameState.targetIndex = 1
    gameState.selectingTarget = false
    gameState.pendingAction = nil
    gameState.combatVictoryEvent = event.onVictory
    gameState.combatDefeatEvent = event.onDefeat
    gameState.combatFleeEvent = event.onFlee      -- nil = no se puede huir
    gameState.playerTurn = true

    return {type = "combat_start", enemies = enemies}
end

function Chapters:HandleReward(event, player, gameState, log, logIcons, Utils)
    -- Add items
    for _, itemName in ipairs(event.items or {}) do
        if player:addItemToInventory(itemName, 1) then
            Utils:AddLogEntry(log, logIcons, 1, 0, "You get: "..itemName)
        else
            Utils:AddLogEntry(log, logIcons, 0, 0, "No room for "..itemName)
        end
    end

    -- Gold
    if event.gold then
        player.gold = math.max(0, player.gold + event.gold)
    end

    -- Health (negativo = daño; fuera de combate nunca mata)
    if event.health then
        if event.health >= 0 then
            player:plusHealth(event.health)
        else
            player:minusHealth(math.min(-event.health, player.health - 1))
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

    local statName = event.stat:sub(1, 1):upper()..event.stat:sub(2)
    Utils:AddLogEntry(log, logIcons, 3, 0, statName.." check: "..statValue.." + "..roll.." = "..total.." vs "..event.dc..(passed and " Success!" or " Fail!"))

    gameState.waitingForInput = true
    gameState.nextEvent = passed and event.onPass or event.onFail

    return {type = "check", passed = passed}
end

-- Descanso: 50% de la vida, maná lleno, +40 sueño, -10 hambre
function Chapters:HandleRest(event, player, gameState, log, logIcons, Utils)
    player:plusHealth(math.floor(player.maxHealth * 0.5))
    player.mana = player.maxMana
    player.sleepyness = math.min(100, player.sleepyness + 40)
    player.hunger = math.max(0, player.hunger - 10)

    Utils:AddLogEntry(log, logIcons, 1, 0, event.text)
    Utils:AddLogEntry(log, logIcons, 3, 0, "HP and MP restored. +40 sleep, -10 hunger.")

    gameState.waitingForInput = true
    gameState.nextEvent = event.nextEvent

    return {type = "rest"}
end

-- Tienda: reutiliza el menú de decisiones. Las opciones con buy compran sin cerrar el menú;
-- "Leave" sigue a nextEvent. La compra la hace Chapters:BuyOption (desde HandleDecisionInput).
function Chapters:HandleShop(event, player, gameState, log, logIcons, Utils)
    local options = {}
    for _, entry in ipairs(event.stock or {}) do
        table.insert(options, {text = entry.item.." "..entry.price.."g", buy = entry.item, price = entry.price})
    end
    table.insert(options, {text = "Leave", nextEvent = event.nextEvent})

    if event.text then
        Utils:AddLogEntry(log, logIcons, 1, 0, event.text)
    end
    Utils:AddLogEntry(log, logIcons, 3, 0, "You have "..player.gold.." gold.")

    gameState.waitingForInput = false
    gameState.nextEvent = nil

    gameState.currentDecision = {type = "shop", options = options}
    gameState.waitingForDecision = true

    return {type = "shop"}
end

function Chapters:BuyOption(option, player, log, logIcons, Utils)
    if player.gold < option.price then
        Utils:AddLogEntry(log, logIcons, 0, 0, "Not enough gold! ("..player.gold.."g)")
        return false
    end
    if not player:addItemToInventory(option.buy, 1) then
        Utils:AddLogEntry(log, logIcons, 0, 0, "Your bag is full!")
        return false
    end
    player.gold = player.gold - option.price
    Utils:AddLogEntry(log, logIcons, 1, 0, "Bought "..option.buy..". "..player.gold.." gold left.")
    return true
end

function Chapters:HandleChapterEnd(event, player, gameState, log, logIcons, Utils)
    Utils:AddLogEntry(log, logIcons, 3, 0, event.text)
    Utils:AddLogEntry(log, logIcons, 3, 0, "End of Chapter "..player.chapter)

    -- Solo se pasa al siguiente capítulo si existe (su evento 0). Si no, final limpio.
    if event.nextChapter and self:GetEvent(event.nextChapter, 0) then
        player.chapter = event.nextChapter
        player.subChapter = event.nextSubchapter

        -- Z arranca el capítulo nuevo desde su evento 0
        gameState.waitingForInput = true
        gameState.nextEvent = 0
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
