-- Chapters.lua - Chapter data and narrative structure ONLY
local Enemy = require("/Scripts/Core/Enemy.lua")
local BD = require("/Scripts/Data/BD.lua")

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

-- npc = "id": mientras dure el evento, video1 pinta ese NPC de BD.npcs (retrato, nombre y oro).
-- Los eventos "shop" llevan trader = "id": abren la tienda de ese NPC (su stock está en BD.npcs).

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
            npc = "scavenger",
            text = "An old scavenger sits by a small fire, surrounded by junk.",
            nextEvent = 51
        },

        [51] = {
            type = "decision",
            npc = "scavenger",
            question = "\"Need something, kid?\"",
            options = {
                {text = "Trade", nextEvent = 52},
                {text = "Rest by the fire", nextEvent = 53},
                {text = "Move on", nextEvent = 14}
            }
        },

        [52] = {
            type = "shop",
            npc = "scavenger",
            trader = "scavenger",
            text = "\"Take a look.\"",
            nextEvent = 51
        },

        [53] = {
            type = "rest",
            npc = "scavenger",
            text = "You rest by the fire. The scavenger hums an old song.",
            nextEvent = 56
        },

        -- Después de descansar ya no se puede volver a descansar
        [56] = {
            type = "decision",
            npc = "scavenger",
            question = "\"Anything else?\"",
            options = {
                {text = "Trade", nextEvent = 57},
                {text = "Move on", nextEvent = 14}
            }
        },

        [57] = {
            type = "shop",
            npc = "scavenger",
            trader = "scavenger",
            text = "\"Take a look.\"",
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

        -- Ending A: City (el capítulo 1 empieza en la ciudad, evento 0)
        [30] = {
            type = "chapter_end",
            text = "You climb the stairs and reach a walled town.",
            nextChapter = 1,
            nextSubchapter = 0,
            startEvent = 0
        },

        -- Ending B: Dungeons (el capítulo 1 empieza en el túnel, evento 60)
        [40] = {
            type = "chapter_end",
            text = "You delve into the dark tunnel...",
            nextChapter = 1,
            nextSubchapter = 1,
            startEvent = 60
        }
    }
}

---------------------------------------------------------------------------
-- CHAPTER 1: "The Surface"
--
-- Se entra por el chapter_end del capítulo 0: las escaleras (30) llevan a la ciudad
-- (startEvent 0) y el túnel (40) al túnel de las catacumbas (startEvent 60).
-- Ciudad medieval con toques steampunk: el gran reloj de latón se paró la noche en que
-- los muertos despertaron bajo el cementerio. Sir Aldric, el antiguo capitán de la guardia,
-- no descansa porque unos ladrones de tumbas le robaron su sello.
--
-- Flags de historia (setFlag en el evento; las opciones y los "branch" los consultan):
--   seen_town    ha llegado a la plaza          bounty       aceptó la recompensa del alguacil
--   reeve_gift   ya recibió su poción
--   know_seal    sabe lo del sello robado       has_seal     tiene el sello de Aldric
--   blessed      el cura le bendijo             tinker_job / tinker_done   encargo del tinker
--   wrestled     ya echó el pulso               alleys_safe / roofs_done   callejones hechos
--   graves_done  registró las tumbas            gate_open    la reja de la cripta está abierta
--   tunnel_bones / crypt_done / ossuary_done / flooded_done / armory_done / rested_tomb
--
-- Grafo de eventos (ids). [cond] = la opción solo sale si se cumple.
-- PLAZA: 0 -> 1 -> 2 -> 3 {Market: 10 | Rusty Cog tavern: 20 | Back alleys: 30 | Churchyard: 50}
-- MERCADO: 10 -> 11 (tinker) {Trade: 12 tienda -> 11 | Ask about the town: 13 -> 14 -> 11
--   | Offer help [no tinker_job]: 15 -> 11
--   | Give 2 Iron ore [tinker_job, no tinker_done, 2 Iron ore]: 16 recompensa -> 17 -> 11 | Leave: 3}
-- TABERNA: 20 -> 21 {Rent a room (5g) [5 oro]: 22 -> 28 descanso -> 21
--   | Talk to someone: 23 {The reeve: 24 -> 25 branch [no reeve_gift: 26 poción] -> 23
--                        | Hooded stranger: 27 -> 18 -> 23 | Never mind: 21}
--   | Arm wrestling (5g) [5 oro, no wrestled]: 4 tirada STR dc11 {pasa: 5 | falla: 6} -> 21
--   | Leave: 3}
-- CALLEJONES: 30 branch [alleys_safe: 33 | si no: 31 -> combate 100 (perro; huir: 3) -> 32] -> 33
--   33 {Climb the roofs [no roofs_done]: 34 tirada AGI dc10 {pasa: 35 | falla: 36 -> combate 101
--        (perro rabioso + perro; huir: 33) -> 39} -> 33
--      | Visit the fence: 37 -> 38 (chatarrero) {Trade: 7 tienda -> 38
--        | Ask about the seal [know_seal, no has_seal]: 8 -> 9 {Pay 40 gold [40 oro]: 19 -> 38 | Too much: 38}
--        | Leave: 33}
--      | Sewer grate: 40 -> 60 | Go back: 3}
-- CEMENTERIO: 50 -> 51 {Chapel: 52 -> 53 -> 54 branch [no blessed: 55 bendición] -> 51
--   | Search the graves [no graves_done]: 56 tirada DEX dc10 {pasa: 57 | falla: combate 106 (2 ratas; huir: 51) -> 58} -> 51
--   | Crypt gate [no gate_open]: 59 tirada STR dc9 {pasa: 70 | falla: 41 (-5 HP) -> 70}
--   | Go down [gate_open]: 70 | Go back: 3}
-- TÚNEL: 60 -> 61 {Follow the bones [no tunnel_bones]: combate 102 (esqueleto; huir: 61) -> 62 -> 70
--   | Follow the water: 63 -> 64 descanso -> 70 | Ladder up: 65 branch [seen_town: 3 | si no: 0]}
-- CATACUMBAS: 70 -> 71 {Crypt [no crypt_done]: 72 -> combate 103 (2 esqueletos; huir: 71) -> 73 -> 71
--   | Ossuary [no ossuary_done]: 75 tirada INT dc10 {pasa: 77 branch [has_seal: 78 | si no: 76 sello]
--     | falla: combate 104
--     (araña + esqueleto; huir: 71) -> 74} -> 71
--   | Go deeper: 80 | Climb to churchyard: 50}
-- GALERÍAS: 80 -> 81 {Flooded hall [no flooded_done]: 82 -> combate 107 (2 murciélagos; huir: 81) -> 83 -> 81
--   | Old armory [no armory_done]: 85 -> combate 108 (guardia esqueleto; huir: 81) -> 86 -> 81
--   | Sealed door: 90 -> 91 | Go back: 71}
-- TUMBA: 91 {Rest first [no rested_tomb]: 92 descanso -> 91 | Open the door: 93 | Go back: 81}
--   93 -> 94 branch [has_seal: 95 | si no: combate 105]
--   95 {Lay him to rest [blessed]: 98 -> 89 | Show the seal: 96 -> combate 109 (jefe sin escudo) | Fight: combate 105}
--   combates 105 / 109 (jefe, sin huida) -> 97 -> 99
-- FINAL (ciudad): 99 -> 87 branch [bounty: 88 recompensa -> 66 | si no: 66]
--   66 branch [tinker_done: 84 (el reloj vuelve a sonar) -> 69 | si no: 69] -> 69 fin de capítulo
--   (sin capítulo 2 todavía: "To be continued...")
--
-- Ninguna recompensa se repite: los sitios ya hechos se esconden con [no flag]. Se puede
-- volver de las catacumbas a la ciudad (cementerio o escalera del túnel) y regresar.

Chapters.CHAPTER_1 = {
    id = 1,
    name = "The Surface",

    -- ==================== PHASES (for background changes) ====================
    phases = {
        [1] = {
            name = "City",
            background = "cityBG",
            events = {0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19,
                      20, 21, 22, 23, 24, 25, 26, 27, 28, 30, 31, 32, 33, 34, 35, 36, 37, 38, 39,
                      40, 50, 51, 52, 53, 54, 55, 56, 57, 58, 59, 65, 66, 69, 84, 87, 88, 99,
                      100, 101, 106}
        },
        [2] = {
            name = "Catacombs",
            background = "catacombsBG",
            events = {41, 60, 61, 62, 63, 64, 70, 71, 72, 73, 74, 75, 76, 77, 78, 80, 81, 82, 83, 85, 86,
                      89, 90, 91, 92, 93, 94, 95, 96, 97, 98,
                      102, 103, 104, 105, 107, 108, 109}
        }
    },

    -- ==================== EVENTS ====================
    events = {
        -- ===== PLAZA =====
        [0] = {
            type = "dialogue",
            text = "You climb into daylight. A walled town of timber houses and smoking chimneys lies ahead.",
            nextEvent = 1
        },

        [1] = {
            type = "dialogue",
            text = "Above the square stands a great brass clock. Its hands are frozen at midnight.",
            nextEvent = 2
        },

        [2] = {
            type = "dialogue",
            text = "A crier rings his bell: \"The dead walk beneath the churchyard! The reeve pays well!\"",
            nextEvent = 3
        },

        [3] = {
            type = "decision",
            setFlag = "seen_town",
            question = "The town square. Where to?",
            options = {
                {text = "Market", nextEvent = 10},
                {text = "Rusty Cog tavern", nextEvent = 20},
                {text = "Back alleys", nextEvent = 30},
                {text = "Churchyard", nextEvent = 50}
            }
        },

        -- ===== MERCADO =====
        [10] = {
            type = "dialogue",
            npc = "tinker",
            text = "Among the stalls, a tinker sits by a cart of brass gears and odd contraptions.",
            nextEvent = 11
        },

        [11] = {
            type = "decision",
            npc = "tinker",
            question = "\"Gears, potions, gadgets. Well?\"",
            options = {
                {text = "Trade", nextEvent = 12},
                {text = "Ask about the town", nextEvent = 13},
                {text = "Offer help", nextEvent = 15, ifNotFlag = "tinker_job"},
                {text = "Give 2 Iron ore", nextEvent = 16, ifFlag = "tinker_job", ifNotFlag = "tinker_done",
                    ifItem = "Iron ore", ifCount = 2},
                {text = "Leave", nextEvent = 3}
            }
        },

        [12] = {
            type = "shop",
            npc = "tinker",
            trader = "tinker",
            nextEvent = 11
        },

        [13] = {
            type = "dialogue",
            npc = "tinker",
            text = "\"The clock stopped the night the dead woke under the churchyard. Bad omen.\"",
            nextEvent = 14
        },

        [14] = {
            type = "dialogue",
            npc = "tinker",
            text = "\"Folk say it is Sir Aldric, our old guard captain. He was buried down there.\"",
            nextEvent = 11
        },

        [15] = {
            type = "dialogue",
            npc = "tinker",
            setFlag = "tinker_job",
            text = "\"The clock needs new teeth. Bring me 2 Iron ore and I will pay you well.\"",
            nextEvent = 11
        },

        [16] = {
            type = "reward",
            npc = "tinker",
            setFlag = "tinker_done",
            removeItems = {{"Iron ore", 2}},
            gold = 30,
            items = {"Mana Potion"},
            text = "The tinker grins and pays you 30 gold and a Mana Potion.",
            nextEvent = 17
        },

        [17] = {
            type = "dialogue",
            npc = "tinker",
            text = "\"With this iron the old clock will tick again. Listen for the bells!\"",
            nextEvent = 11
        },

        -- ===== TABERNA "THE RUSTY COG" =====
        [20] = {
            type = "dialogue",
            text = "The Rusty Cog smells of ale and lamp oil. A brass fan creaks above the hearth.",
            nextEvent = 21
        },

        [21] = {
            type = "decision",
            question = "\"What will it be?\" asks the innkeeper.",
            options = {
                {text = "Rent a room (5g)", nextEvent = 22, ifGold = 5},
                {text = "Talk to someone", nextEvent = 23},
                {text = "Arm wrestling (5g)", nextEvent = 4, ifGold = 5, ifNotFlag = "wrestled"},
                {text = "Leave", nextEvent = 3}
            }
        },

        [22] = {
            type = "reward",
            gold = -5,
            hunger = 20,
            text = "You pay 5 gold for a bowl of stew and a straw bed upstairs.",
            nextEvent = 28
        },

        [28] = {
            type = "rest",
            text = "You sleep to the hiss of the brewery boiler below.",
            nextEvent = 21
        },

        [23] = {
            type = "decision",
            question = "Who do you approach?",
            options = {
                {text = "The reeve", nextEvent = 24},
                {text = "Hooded stranger", nextEvent = 27},
                {text = "Never mind", nextEvent = 21}
            }
        },

        [24] = {
            type = "dialogue",
            setFlag = "bounty",
            text = "The reeve mops his brow. \"Put the dead to rest and the town pays you 50 gold.\"",
            nextEvent = 25
        },

        -- La poción del alguacil, solo la primera vez
        [25] = {
            type = "branch",
            ifNotFlag = "reeve_gift",
            onTrue = 26,
            onFalse = 23
        },

        [26] = {
            type = "reward",
            setFlag = "reeve_gift",
            items = {"Health Potion"},
            text = "\"Take this. The last one who went down there never came back.\"",
            nextEvent = 23
        },

        [27] = {
            type = "dialogue",
            setFlag = "know_seal",
            text = "A hooded woman whispers: \"Grave robbers stole Aldric's seal. He cannot rest.\"",
            nextEvent = 18
        },

        [18] = {
            type = "dialogue",
            text = "\"Seek the fence in the back alleys. And the priest knows how to calm the dead.\"",
            nextEvent = 23
        },

        -- Pulso con el herrero: apuesta de 5 de oro, una sola vez
        [4] = {
            type = "check",
            setFlag = "wrestled",
            stat = "strength",
            dc = 11,
            text = "A burly smith slams his elbow on the table. \"Five gold says you lose.\"",
            onPass = 5,
            onFail = 6
        },

        [5] = {
            type = "reward",
            gold = 5,
            items = {"Iron ore"},
            text = "You slam his hand down! He pays 5 gold and tosses you a lump of Iron ore.",
            nextEvent = 21
        },

        [6] = {
            type = "reward",
            gold = -5,
            text = "He flattens your arm with a grin. You pay him 5 gold.",
            nextEvent = 21
        },

        -- ===== CALLEJONES =====
        [30] = {
            type = "branch",
            ifFlag = "alleys_safe",
            onTrue = 33,
            onFalse = 31
        },

        [31] = {
            type = "dialogue",
            text = "Narrow alleys twist between leaning houses. Something growls in the dark.",
            nextEvent = 100
        },

        [100] = {
            type = "combat",
            enemyIds = {9},
            onVictory = 32,
            onFlee = 3,
            onDefeat = "game_over"
        },

        [32] = {
            type = "reward",
            setFlag = "alleys_safe",
            gold = 10,
            items = {"Bread"},
            text = "The dog was guarding a torn sack: 10 gold and a loaf of bread.",
            nextEvent = 33
        },

        [33] = {
            type = "decision",
            question = "The back alleys.",
            options = {
                {text = "Climb the roofs", nextEvent = 34, ifNotFlag = "roofs_done"},
                {text = "Visit the fence", nextEvent = 37},
                {text = "Sewer grate", nextEvent = 40},
                {text = "Go back", nextEvent = 3}
            }
        },

        [34] = {
            type = "check",
            setFlag = "roofs_done",
            stat = "agility",
            dc = 10,
            text = "You climb a drainpipe onto the thatched roofs.",
            onPass = 35,
            onFail = 36
        },

        [35] = {
            type = "reward",
            gold = 15,
            items = {"Health Potion"},
            text = "Behind a chimney: a cutpurse's stash. 15 gold and a Health Potion.",
            nextEvent = 33
        },

        [36] = {
            type = "dialogue",
            text = "The thatch gives way! You crash into a yard full of angry dogs.",
            nextEvent = 101
        },

        [101] = {
            type = "combat",
            enemyIds = {10, 9},
            onVictory = 39,
            onFlee = 33,
            onDefeat = "game_over"
        },

        [39] = {
            type = "reward",
            gold = 5,
            text = "Bruised, you climb out of the yard. A few coins lie in the mud. +5 gold.",
            nextEvent = 33
        },

        [37] = {
            type = "dialogue",
            npc = "scavenger",
            text = "In a doorway sits the scavenger from the sewers. \"Small world, eh?\"",
            nextEvent = 38
        },

        [38] = {
            type = "decision",
            npc = "scavenger",
            question = "\"Buying or selling?\"",
            options = {
                {text = "Trade", nextEvent = 7},
                {text = "Ask about the seal", nextEvent = 8, ifFlag = "know_seal", ifNotFlag = "has_seal"},
                {text = "Leave", nextEvent = 33}
            }
        },

        [7] = {
            type = "shop",
            npc = "scavenger",
            trader = "scavenger",
            nextEvent = 38
        },

        [8] = {
            type = "dialogue",
            npc = "scavenger",
            text = "\"An iron seal with a lion? A grave robber sold it to me. 40 gold.\"",
            nextEvent = 9
        },

        [9] = {
            type = "decision",
            npc = "scavenger",
            question = "Buy Aldric's seal?",
            options = {
                {text = "Pay 40 gold", nextEvent = 19, ifGold = 40},
                {text = "Too much", nextEvent = 38}
            }
        },

        [19] = {
            type = "reward",
            npc = "scavenger",
            setFlag = "has_seal",
            gold = -40,
            text = "You pay 40 gold. The seal bears a lion and a gear. It feels cold.",
            nextEvent = 38
        },

        [40] = {
            type = "dialogue",
            text = "You lift a rusty grate and drop into an old tunnel below the town.",
            nextEvent = 60
        },

        -- ===== CEMENTERIO =====
        [50] = {
            type = "dialogue",
            text = "Rusty iron gates guard the churchyard. Crows watch from leaning gravestones.",
            nextEvent = 51
        },

        [51] = {
            type = "decision",
            question = "The churchyard.",
            options = {
                {text = "Chapel", nextEvent = 52},
                {text = "Search the graves", nextEvent = 56, ifNotFlag = "graves_done"},
                {text = "Crypt gate", nextEvent = 59, ifNotFlag = "gate_open"},
                {text = "Go down", nextEvent = 70, ifFlag = "gate_open"},
                {text = "Go back", nextEvent = 3}
            }
        },

        [52] = {
            type = "dialogue",
            text = "A tired priest tends the candles. \"The dead below need rest, not hatred.\"",
            nextEvent = 53
        },

        [53] = {
            type = "dialogue",
            text = "\"If you find what was taken from him, give it back. Then he may sleep.\"",
            nextEvent = 54
        },

        -- La bendición, solo la primera vez
        [54] = {
            type = "branch",
            ifNotFlag = "blessed",
            onTrue = 55,
            onFalse = 51
        },

        [55] = {
            type = "reward",
            setFlag = "blessed",
            health = 20,
            text = "He blesses you with holy water. Warmth spreads through you. +20 HP.",
            nextEvent = 51
        },

        [56] = {
            type = "check",
            setFlag = "graves_done",
            stat = "dexterity",
            dc = 10,
            text = "One grave has been dug up. You sift carefully through the loose soil.",
            onPass = 57,
            onFail = 106
        },

        [57] = {
            type = "reward",
            gold = 8,
            items = {"Silver ore"},
            text = "The robbers dropped some loot: 8 gold and a chunk of Silver ore.",
            nextEvent = 51
        },

        [106] = {
            type = "combat",
            enemyIds = {13, 13},
            onVictory = 58,
            onFlee = 51,
            onDefeat = "game_over"
        },

        [58] = {
            type = "reward",
            gold = 5,
            text = "The rats scatter into the graves. You pick 5 gold from the soil.",
            nextEvent = 51
        },

        [59] = {
            type = "check",
            stat = "strength",
            dc = 9,
            text = "The crypt gate is chained shut. You pull at the rusted links.",
            onPass = 70,
            onFail = 41
        },

        [41] = {
            type = "reward",
            health = -5,
            text = "The chain snaps and the gate slams into your arm. -5 HP.",
            nextEvent = 70
        },

        -- ===== TÚNEL (entrada desde el capítulo 0 o desde la reja de los callejones) =====
        [60] = {
            type = "dialogue",
            text = "The tunnel is dry and narrow. Old bones are scattered along the floor.",
            nextEvent = 61
        },

        [61] = {
            type = "decision",
            question = "The tunnel forks.",
            options = {
                {text = "Follow the bones", nextEvent = 102, ifNotFlag = "tunnel_bones"},
                {text = "Follow the water", nextEvent = 63},
                {text = "Ladder up", nextEvent = 65}
            }
        },

        [102] = {
            type = "combat",
            enemyIds = {11},
            onVictory = 62,
            onFlee = 61,
            onDefeat = "game_over"
        },

        [62] = {
            type = "reward",
            setFlag = "tunnel_bones",
            gold = 12,
            items = {"Glass jar"},
            text = "The skeleton falls apart. Among its rags: 12 gold and a glass jar.",
            nextEvent = 70
        },

        [63] = {
            type = "dialogue",
            text = "The water leads to a dry niche, hidden and quiet. You can rest here.",
            nextEvent = 64
        },

        [64] = {
            type = "rest",
            text = "You sleep against the cold stone. Then you follow the water to the catacombs.",
            nextEvent = 70
        },

        -- La escalera sale a la plaza (si nunca la vio, por la llegada a la ciudad)
        [65] = {
            type = "branch",
            ifFlag = "seen_town",
            onTrue = 3,
            onFalse = 0
        },

        -- ===== CATACUMBAS =====
        [70] = {
            type = "dialogue",
            setFlag = "gate_open",
            text = "Stone stairs end in a hall of skulls. Cold air flows from three passages.",
            nextEvent = 71
        },

        [71] = {
            type = "decision",
            question = "The catacombs.",
            options = {
                {text = "Crypt", nextEvent = 72, ifNotFlag = "crypt_done"},
                {text = "Ossuary", nextEvent = 75, ifNotFlag = "ossuary_done"},
                {text = "Go deeper", nextEvent = 80},
                {text = "Climb to churchyard", nextEvent = 50}
            }
        },

        [72] = {
            type = "dialogue",
            text = "Rows of stone coffins line the crypt. Two lids slide open as you enter.",
            nextEvent = 103
        },

        [103] = {
            type = "combat",
            enemyIds = {11, 11},
            onVictory = 73,
            onFlee = 71,
            onDefeat = "game_over"
        },

        [73] = {
            type = "reward",
            setFlag = "crypt_done",
            gold = 20,
            items = {"Health Potion"},
            text = "In an open coffin you find 20 gold and a Health Potion.",
            nextEvent = 71
        },

        [75] = {
            type = "check",
            setFlag = "ossuary_done",
            stat = "intelligence",
            dc = 10,
            text = "Bones are stacked in strange patterns. One wall looks different.",
            onPass = 77,
            onFail = 104
        },

        [76] = {
            type = "reward",
            setFlag = "has_seal",
            items = {"Mana Potion"},
            text = "Behind a loose skull: a Mana Potion and an iron seal with a lion and a gear.",
            nextEvent = 71
        },

        -- Si ya compró el sello al chatarrero, aquí solo hay botín
        [77] = {
            type = "branch",
            ifFlag = "has_seal",
            onTrue = 78,
            onFalse = 76
        },

        [78] = {
            type = "reward",
            items = {"Mana Potion", "Silver ore"},
            text = "Behind a loose skull: a Mana Potion and a chunk of Silver ore.",
            nextEvent = 71
        },

        [104] = {
            type = "combat",
            enemyIds = {15, 11},
            onVictory = 74,
            onFlee = 71,
            onDefeat = "game_over"
        },

        [74] = {
            type = "reward",
            gold = 10,
            text = "The wall of bones collapses. Whatever was hidden is buried for good. +10 gold.",
            nextEvent = 71
        },

        -- ===== GALERÍAS =====
        [80] = {
            type = "dialogue",
            text = "The passage slopes down. You hear dripping water and the scrape of iron.",
            nextEvent = 81
        },

        [81] = {
            type = "decision",
            question = "The lower galleries.",
            options = {
                {text = "Flooded hall", nextEvent = 82, ifNotFlag = "flooded_done"},
                {text = "Old armory", nextEvent = 85, ifNotFlag = "armory_done"},
                {text = "Sealed door", nextEvent = 90},
                {text = "Go back", nextEvent = 71}
            }
        },

        [82] = {
            type = "dialogue",
            text = "Black water covers the floor. Pale wings beat somewhere above.",
            nextEvent = 107
        },

        [107] = {
            type = "combat",
            enemyIds = {14, 14},
            onVictory = 83,
            onFlee = 81,
            onDefeat = "game_over"
        },

        [83] = {
            type = "reward",
            setFlag = "flooded_done",
            gold = 10,
            items = {"Blue herb", "Green herb"},
            text = "Herbs grow on the wet stones. A drowned purse holds 10 gold.",
            nextEvent = 81
        },

        [85] = {
            type = "dialogue",
            text = "Racks of rotten spears fill the old armory. A skeleton guard still keeps watch.",
            nextEvent = 108
        },

        [108] = {
            type = "combat",
            enemyIds = {16},
            onVictory = 86,
            onFlee = 81,
            onDefeat = "game_over"
        },

        [86] = {
            type = "reward",
            setFlag = "armory_done",
            gold = 10,
            items = {"Iron ore", "Iron ore"},
            text = "Among the racks you find 10 gold and two lumps of Iron ore.",
            nextEvent = 81
        },

        -- ===== TUMBA DE SIR ALDRIC =====
        [90] = {
            type = "dialogue",
            text = "A great door bears a lion and a gear. Behind it, something in armor waits.",
            nextEvent = 91
        },

        [91] = {
            type = "decision",
            question = "The tomb of Sir Aldric.",
            options = {
                {text = "Rest first", nextEvent = 92, ifNotFlag = "rested_tomb"},
                {text = "Open the door", nextEvent = 93},
                {text = "Go back", nextEvent = 81}
            }
        },

        [92] = {
            type = "rest",
            setFlag = "rested_tomb",
            text = "You rest by the door. Steel scrapes on stone behind it, again and again.",
            nextEvent = 91
        },

        [93] = {
            type = "dialogue",
            text = "Sir Aldric rises from his tomb, sword in hand. His eyes burn red.",
            nextEvent = 94
        },

        -- Con el sello hay más caminos; sin él, combate directo
        [94] = {
            type = "branch",
            ifFlag = "has_seal",
            onTrue = 95,
            onFalse = 105
        },

        [95] = {
            type = "decision",
            question = "The knight raises his blade.",
            options = {
                {text = "Lay him to rest", nextEvent = 98, ifFlag = "blessed"},
                {text = "Show the seal", nextEvent = 96},
                {text = "Fight", nextEvent = 105}
            }
        },

        [96] = {
            type = "dialogue",
            text = "He sees his seal and falters. His shield clatters to the floor.",
            nextEvent = 109
        },

        -- Jefe: sin onFlee no se puede huir
        [105] = {
            type = "combat",
            enemyIds = {12},
            onVictory = 97,
            onDefeat = "game_over"
        },

        -- Jefe debilitado por el sello (sin escudo ni congelación)
        [109] = {
            type = "combat",
            enemyIds = {17},
            onVictory = 97,
            onDefeat = "game_over"
        },

        [97] = {
            type = "reward",
            gold = 40,
            items = {"Iron ingot"},
            text = "Sir Aldric crumbles to dust. The catacombs fall silent. +40 gold.",
            nextEvent = 99
        },

        -- Final pacífico: sello + bendición
        [98] = {
            type = "dialogue",
            text = "You lay the seal on his chest and speak the priest's words. He lowers his sword.",
            nextEvent = 89
        },

        [89] = {
            type = "reward",
            gold = 30,
            items = {"Silver ingot", "Health Potion"},
            text = "\"At last...\" he sighs, and lies down. In his tomb: 30 gold and a silver ingot.",
            nextEvent = 99
        },

        -- ===== FINAL (de vuelta en la ciudad) =====
        [99] = {
            type = "dialogue",
            text = "You climb out through the churchyard. Dawn breaks over the rooftops.",
            nextEvent = 87
        },

        [87] = {
            type = "branch",
            ifFlag = "bounty",
            onTrue = 88,
            onFalse = 66
        },

        [88] = {
            type = "reward",
            gold = 50,
            text = "The reeve keeps his word and pays the bounty. +50 gold.",
            nextEvent = 66
        },

        [66] = {
            type = "branch",
            ifFlag = "tinker_done",
            onTrue = 84,
            onFalse = 69
        },

        [84] = {
            type = "dialogue",
            text = "High above, the great clock shudders and strikes. The whole town cheers.",
            nextEvent = 69
        },

        -- Sin capítulo 2 todavía: HandleChapterEnd escribe "To be continued..."
        [69] = {
            type = "chapter_end",
            text = "The dead sleep again. But who stole the seal, and why?"
        }
    }
}

---------------------------------------------------------------------------
-- Event Data Retrieval

-- Capítulos por número. Para añadir uno: Chapters.CHAPTER_N = {...} y Chapters.list[N] = Chapters.CHAPTER_N.
-- chapter_end solo pasa al siguiente si existe su evento startEvent (0 si no lo lleva).
Chapters.list = {
    [0] = Chapters.CHAPTER_0,
    [1] = Chapters.CHAPTER_1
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

    -- setFlag (opcional, cualquier tipo): marca un flag de historia en cuanto se entra al evento
    if event.setFlag then
        gameState.flags = gameState.flags or {}
        gameState.flags[event.setFlag] = true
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
    -- Quitar ítems (entregas): removeItems = {{"Ítem", N}, ...}
    for _, entry in ipairs(event.removeItems or {}) do
        if player:removeItemFromInventory(entry[1], entry[2] or 1) then
            Utils:AddLogEntry(log, logIcons, 1, 0, "You give: "..(entry[2] or 1).."x "..entry[1])
        end
    end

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

    -- text (opcional): qué se intenta, antes del resultado
    if event.text then
        Utils:AddLogEntry(log, logIcons, 1, 0, event.text)
    end

    local statName = event.stat:sub(1, 1):upper()..event.stat:sub(2)
    Utils:AddLogEntry(log, logIcons, 3, 0, statName.." check: "..statValue.." + "..roll.." = "..total.." vs "..event.dc..(passed and " Success!" or " Fail!"))

    gameState.waitingForInput = true
    gameState.nextEvent = passed and event.onPass or event.onFail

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
    Utils:AddLogEntry(log, logIcons, 3, 0, "End of Chapter "..player.chapter)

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
