-- C1Chapters.lua - Capitulos del cartucho 1. Cartridge:Load los pone en Chapters.list.
-- Los eventos usan las claves de BD (que rellena C1Data) y los fondos de C1Main (sheets.backgrounds).
local C1Chapters = {}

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

C1Chapters.CHAPTER_0 = {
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

    -- ==================== PLACES (mapa, tecla M: id del nodo de C1Map -> eventos) ====================
    places = {
        drain = {0, 1, 2, 3, 4, 100},
        storeroom = {10, 11, 12, 104},
        crack = {5, 6, 7, 8, 9, 13, 101, 105},
        camp = {50, 51, 52, 53, 56, 57},
        ratden = {14, 15, 20, 21, 30, 40, 102, 103},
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
            boss = true,  -- musica de jefe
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
--   66 branch [tinker_done: 84 (el reloj vuelve a sonar) -> 67 | si no: 67]
--   67 (revela Gearford y Saltmere) -> 68 (revela Whisperwood) -> 69 fin de capítulo (fin del acto 1)
--   (sigue en el capítulo 2, Whisperwood, por su evento 0)
--
-- Ninguna recompensa se repite: los sitios ya hechos se esconden con [no flag]. Se puede
-- volver de las catacumbas a la ciudad (cementerio o escalera del túnel) y regresar.

C1Chapters.CHAPTER_1 = {
    id = 1,
    name = "The Surface",

    -- ==================== PHASES (for background changes) ====================
    phases = {
        [1] = {
            name = "City",
            background = "cityBG",
            events = {0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19,
                      20, 21, 22, 23, 24, 25, 26, 27, 28, 30, 31, 32, 33, 34, 35, 36, 37, 38, 39,
                      40, 50, 51, 52, 53, 54, 55, 56, 57, 58, 59, 65, 66, 67, 68, 69, 84, 87, 88, 99,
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

    -- ==================== PLACES (mapa, tecla M: id del nodo de C1Map -> eventos) ====================
    places = {
        plaza = {0, 1, 2, 3, 66, 67, 68, 69, 84, 87, 88},
        market = {10, 11, 12, 13, 14, 15, 16, 17},
        tavern = {4, 5, 6, 18, 20, 21, 22, 23, 24, 25, 26, 27, 28},
        alleys = {7, 8, 9, 19, 30, 31, 32, 33, 34, 35, 36, 37, 38, 39, 40, 100, 101},
        churchyard = {41, 50, 51, 52, 53, 54, 55, 56, 57, 58, 59, 99, 106},
        tunnel = {60, 61, 62, 63, 64, 65, 102},
        catacombs = {70, 71, 72, 73, 74, 75, 76, 77, 78, 103, 104},
        galleries = {80, 81, 82, 83, 85, 86, 107, 108},
        tomb = {89, 90, 91, 92, 93, 94, 95, 96, 97, 98, 105, 109},
    },

    -- Viaje rápido desde el mapa (tecla M): lugar -> evento de entrada
    hubs = {
        plaza = 3, market = 10, tavern = 20, alleys = 30, churchyard = 50,
        tunnel = 60, catacombs = 70, galleries = 80, tomb = 90,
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
            boss = true,
            enemyIds = {12},
            onVictory = 97,
            onDefeat = "game_over"
        },

        -- Jefe debilitado por el sello (sin escudo ni congelación)
        [109] = {
            type = "combat",
            boss = true,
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
            onFalse = 67
        },

        [84] = {
            type = "dialogue",
            text = "High above, the great clock shudders and strikes. The whole town cheers.",
            nextEvent = 67
        },

        -- Fin del acto 1: las noticias abren el valle en el mapa (reveal)
        [67] = {
            type = "dialogue",
            reveal = {"gearford", "saltmere"},
            text = "A courier rides in, grey with dust. The clocks of Gearford and Saltmere stopped at midnight too.",
            nextEvent = 68
        },

        [68] = {
            type = "dialogue",
            reveal = {"whisperwood"},
            text = "By the churchyard wall you find a brass mask and boot prints. They lead west, to Whisperwood.",
            nextEvent = 69
        },

        -- Fin del acto 1: las huellas llevan al bosque (capítulo 2)
        [69] = {
            type = "chapter_end",
            text = "The dead sleep again. But who stole the seal, and why?",
            nextChapter = 2,
            startEvent = 0
        }
    }
}

---------------------------------------------------------------------------
-- CHAPTER 2: "Whisperwood"  (CONTIENE SPOILERS: ver tambien docs/WORLD.md)
--
-- Se entra por el chapter_end del capitulo 1 (69 -> startEvent 0): las huellas de la mascara
-- de laton llevan al oeste, al bosque. Mapa zoom "wood" (C1Map), musica por lugar (C1Main).
-- Historia: el bosque crecio sobre los soldados rasos de la Orden, enterrados sin sello, y por
-- eso susurra. Briar, una ermitaña, cuelga campanas de laton que los acallan. Los Sin Cuerda
-- (los de las mascaras) han cortado las campanas y la niebla toma forma de lobo. Bajo el gran
-- roble del corazon del bosque duerme Dame Wren, caballera de la Orden; Sallow, el jefe del
-- campamento, le ha arrancado el sello y el roble se ha podrido.
-- Pistas sobre el jugador (no se dicen nunca claras): la cancion de marcha que conoce, la niebla
-- que se aparta, las manos "frias como piedra", "otro de los suyos" (Sallow) y "te esperabamos".
--
-- Flags (setFlag en el evento; las opciones y los branch los consultan):
--   edge_listen  escucho a los arboles         met_hut / met_briar / met_mire / met_camp  primeras visitas
--   grove_clear  lobos de la arboleda vencidos bells_fixed  campanas colgadas    bell_gift  campana de Briar
--   briar_tea    tomo el te                    knows_seals  Briar le hablo de los sellos
--   wisp_done / read_note / herbs_done         cienaga hecha (nota del ahogado / musgo)
--   disguised    entro con la mascara          camp_done  vencio a Sallow    tent_done  registro su tienda
--   spared_sallow  salvo a Sallow (para mas adelante)   wren_seal  tiene el sello   wren_peace  final sin combate
-- Misiones secundarias (questStart / questDone, con flags):
-- Diario (quests, abajo): "The fallen bells" empieza con grove_clear y acaba con bell_gift.
--   "The lost woodcutter": odo_quest (el chatarrero) -> odo_found (arboleda) -> odo_done (cabaña: Axe)
--   "Moonmoss": moss_quest (Briar) -> 3 Moonmoss (2 recogiendo + 1 de los fuegos) -> moss_done (pociones)
--   Las campanas (bells_fixed -> bell_gift: Whisper bell) son la tercera; abren el final sin combate.
--
-- Viaje rapido (hubs): con el mapa (M), Z sobre un lugar visitado lleva a su entrada si esperas
-- una decision en un lugar con hub. El corazon del bosque no tiene hub: no hay vuelta atras.
--
-- Grafo de eventos (ids). [cond] = la opcion solo sale si se cumple.
-- LINDE: 0 -> 1 -> 2 -> 3 {Woodcutter's hut: 6 | Follow the prints: 20 | Listen to the trees [no edge_listen]: 4 -> 5 -> 3
--   | Explore: 107 explorar -> 3}
-- Explorar (type "explore", repetible): encuentro o hallazgo al azar y vuelta al hub (al ganar o huir tambien).
-- CABAÑA: 6 branch [odo_found y no odo_done: 18 (recompensa) -> 9] -> 7 branch [met_hut: 9 | si no: 8 -> 9]
--   9 {Trade: 10 tienda -> 9 | Talk: 11 | Rest (5 gold) [5 oro]: 16 -> 17 descanso -> 9
--      | Odo's anvil [odo_done]: 110 forja (hasta +2) -> 9 | Leave: 3}
-- Forja (type "forge"): una opcion por arma o armadura mejorable; al forjar se queda en la forja.
-- Peligro de zona (hazards): la cienaga tiene gas (poison); la Reed mask de Briar lo filtra.
--   11 {The forest: 12 -> 13 branch [no odo_quest: 19 (mision) -> 11] | The masked men: 14 -> 11
--       | That song you hum: 15 -> 11 | Never mind: 9}
-- ARBOLEDA: 20 branch [grove_clear: 25 | si no: 21 -> 22 -> combate 100 (2 lobos; huir: 3) -> 23] -> 25
--   25 {Look around: 26 | Smoke to the north: 35 | Follow the prints: 55 | Explore: 108 -> 25 | Go back: 3}
--   26 {Rehang the bells [no bells_fixed]: 27 tirada DEX dc11 {pasa: 28 | falla: 29 -> combate 101
--        (1 lobo; huir: 25) -> 30 -> 28} -> 25
--      | Search the hollows [odo_quest, no odo_found]: 31 -> 32 -> 33 -> 25 | Never mind: 25}
-- ERMITA: 35 branch [bells_fixed y no bell_gift: 48 regalo] -> 34 branch [moss_quest, no moss_done,
--   3 Moonmoss: 51 entrega] -> 53 branch [met_briar: 38 | si no: 36 -> 37 -> 38]
--   38 {Talk: 39 | Trade: 44 tienda -> 38 | Share her tea [no briar_tea]: 45 -> 52 branch [blessed: 54] -> 38 | Leave: 25}
--   39 {The voices: 40 -> 47 -> 49 branch [no moss_quest: 50 (mision)] -> 39
--       | The seals: 41 -> 42 -> 39 | The masks: 43 -> 39 | Never mind: 38}
-- CIENAGA: 55 branch [met_mire: 57 | si no: 56] -> 57
--   57 {Follow the lights [no wisp_done]: 58 tirada INT dc11 {pasa: 59 -> 60 | falla: 61 -> combate 102
--        (2 fuegos; huir: 57) -> 62} -> 57
--      | Gather moonmoss [no herbs_done]: 63 -> 57 | Follow the prints: 65 | Explore: 109 -> 57 | Go back: 25}
-- CAMPAMENTO: 65 branch [camp_done: 77 | si no: 66 branch [met_camp: 68 | si no: 67 -> 68]]
--   68 {Sneak in: 69 tirada AGI dc12 {pasa: 70 -> 73 | falla: 71 -> combate 103} | Wear the brass mask: 72 -> 73
--      | Charge!: combate 103 (ladron + cavador; huir: 57) -> 73 | Go back: 57}
--   73 -> 74 -> 75 {Who is she?: 78 | Give me that seal: 79 | Attack: combate 104} -> combate 104
--   (Sallow + ladron; huir: 57) -> 64 -> 77
--   77 {Follow Sallow: 46 {Go in: 80 | Not yet: 77} | Search his tent [no tent_done]: 24 -> 77 | Go back: 57}
-- CORAZON: 80 -> 81 -> 82 {Cut him free: 83 tirada STR dc12 {pasa: 84 | falla: 85} | Take the seal: 86} -> 87
--   87 -> 88 -> 89 {Give back the seal: 90 branch [bell_gift: 91 -> 92 | si no: 93 -> combate 106 (jefe a medias)]
--      | Fight: combate 105 (jefe entero)}  combates -> 94 -> 95;  92 -> 95
--   95 -> 96 -> 97 branch [tent_done: 98 | si no: 76 (revela Ironhollow) -> 98] -> 98 (ermita) -> 99 fin
--   (sin capitulo 3 todavia: "To be continued...")

C1Chapters.CHAPTER_2 = {
    id = 2,
    name = "Whisperwood",

    phases = {
        [1] = {
            name = "Forest",
            background = "forestBG",
            events = {0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19,
                      20, 21, 22, 23, 24, 25, 26, 27, 28, 29, 30, 31, 32, 33, 34, 35, 36, 37, 38, 39,
                      40, 41, 42, 43, 44, 45, 46, 47, 48, 49, 50, 51, 52, 53, 54, 55, 56, 57, 58, 59,
                      60, 61, 62, 63, 64, 65, 66, 67, 68, 69, 70, 71, 72, 73, 74, 75, 76, 77, 78, 79,
                      80, 81, 82, 83, 84, 85, 86, 87, 88, 89, 90, 91, 92, 93, 94, 95, 96, 97, 98, 99,
                      100, 101, 102, 103, 104, 105, 106, 107, 108, 109, 110}
        }
    },

    -- Lugares del mapa "wood" (C1Map) -> eventos
    places = {
        woodedge = {0, 1, 2, 3, 4, 5, 107},
        woodhut = {6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 110},
        bellgrove = {20, 21, 22, 23, 25, 26, 27, 28, 29, 30, 31, 32, 33, 100, 101, 108},
        hermit = {34, 35, 36, 37, 38, 39, 40, 41, 42, 43, 44, 45, 47, 48, 49, 50, 51, 52, 53, 54, 98, 99},
        mire = {55, 56, 57, 58, 59, 60, 61, 62, 63, 102, 109},
        maskcamp = {24, 46, 64, 65, 66, 67, 68, 69, 70, 71, 72, 73, 74, 75, 77, 78, 79, 103, 104},
        heartwood = {76, 80, 81, 82, 83, 84, 85, 86, 87, 88, 89, 90, 91, 92, 93, 94, 95, 96, 97, 105, 106},
    },

    -- Viaje rapido desde el mapa: lugar -> evento de entrada (el corazon del bosque no tiene)
    hubs = {
        woodedge = 3,
        woodhut = 6,
        bellgrove = 20,
        hermit = 35,
        mire = 55,
        maskcamp = 65,
    },

    -- Peligros de zona (Chapters.HAZARDS): el gas de la cienaga quita vida sin una mascara (FILTER;
    -- Briar vende la Reed mask)
    hazards = {
        mire = "poison",
    },

    -- Diario (A en el mapa, Chapters:Quests): el estado sale de los flags. Pistas <= 2 lineas de 31.
    quests = {
        {
            name = "The lost woodcutter",
            start = "odo_quest",
            done = "odo_done",
            hints = {
                { ifFlag = "odo_found", text = "Odo limped home. Visit him at the woodcutter's hut." },
                { ifFlag = "grove_clear", text = "Search the hollow oaks in the bell grove." },
                { text = "Odo went to the bell grove, past the forest edge." }
            },
            doneText = "Odo is home, safe and sound."
        },
        {
            name = "Moonmoss",
            start = "moss_quest",
            done = "moss_done",
            hints = {
                { ifItem = "Moonmoss", ifCount = 3, text = "You have three moonmoss. Bring them to Briar." },
                { text = "Find three moonmoss. It glows in the black mire." }
            },
            doneText = "Briar's voices sleep well now."
        },
        {
            name = "The fallen bells",
            start = "grove_clear",
            done = "bell_gift",
            hints = {
                { ifFlag = "bells_fixed", text = "The bells ring again. Tell the hermit to the north." },
                { text = "Hang the bells of the grove back on their oaks." }
            },
            doneText = "The bells ring. The fog listens."
        },
    },

    events = {
        -- ==================== LINDE DEL BOSQUE ====================
        [0] = {
            type = "dialogue",
            text = "The road west ends at a wall of fog and black pines. The boot prints walk straight in.",
            nextEvent = 1
        },
        [1] = {
            type = "dialogue",
            text = "Under the trees the air goes still. The pines whisper, too faint to make out.",
            nextEvent = 2
        },
        [2] = {
            type = "dialogue",
            text = "Chimney smoke rises from a woodcutter's hut nearby. The prints go deeper in.",
            nextEvent = 3
        },
        [3] = {
            type = "decision",
            question = "The edge of Whisperwood.",
            options = {
                { text = "Woodcutter's hut", nextEvent = 6 },
                { text = "Follow the prints", nextEvent = 20 },
                { text = "Listen to the trees", nextEvent = 4, ifNotFlag = "edge_listen" },
                { text = "Explore", nextEvent = 107 }
            }
        },
        [4] = {
            type = "dialogue",
            setFlag = "edge_listen",
            text = "You lay a hand on the bark. Under the whisper, men are singing. A marching song.",
            nextEvent = 5
        },
        [5] = {
            type = "dialogue",
            text = "You know the tune. You do not know how you know it.",
            nextEvent = 3
        },

        -- Explorar la linde (repetible): lobos sueltos o cosas del suelo del bosque
        [107] = {
            type = "explore",
            text = "You wander under the pines.",
            chance = 35,
            enemies = {
                { ids = {18}, weight = 1 }
            },
            finds = {
                { items = {"Stick", "Stick"}, weight = 3, text = "Dry sticks. They'll make good wood." },
                { items = {"Mushroom"}, weight = 2, text = "A brown mushroom under the needles." },
                { gold = 4, weight = 1, text = "A lost purse, nearly empty." },
                { weight = 2, text = "Only pine needles and fog." }
            },
            nextEvent = 3
        },

        -- ==================== CABAÑA DEL LEÑADOR (el chatarrero) ====================
        [6] = {
            type = "branch",
            ifFlag = "odo_found",
            ifNotFlag = "odo_done",
            onTrue = 18,
            onFalse = 7
        },
        [7] = {
            type = "branch",
            ifFlag = "met_hut",
            onTrue = 9,
            onFalse = 8
        },
        [8] = {
            type = "dialogue",
            npc = "scavenger",
            setFlag = "met_hut",
            text = "By the fire sits a familiar hood. The scavenger! 'Small world, friend. Sit, sit.'",
            nextEvent = 9
        },
        [9] = {
            type = "decision",
            npc = "scavenger",
            question = "The scavenger pokes at the fire.",
            options = {
                { text = "Trade", nextEvent = 10 },
                { text = "Talk", nextEvent = 11 },
                { text = "Rest (5 gold)", nextEvent = 16, ifGold = 5 },
                { text = "Odo's anvil", nextEvent = 110, ifFlag = "odo_done" },
                { text = "Leave", nextEvent = 3 }
            }
        },
        -- Forja (type "forge", costes en C1Data.forge): Odo mejora armas y armaduras hasta +2
        [110] = {
            type = "forge",
            text = "Odo drags a little anvil to the fire. 'Bring me iron, friend. I owe you.'",
            question = "'What shall I hammer?'",
            maxLevel = 2,
            nextEvent = 9
        },
        [10] = {
            type = "shop",
            npc = "scavenger",
            trader = "scavenger",
            text = "'Prices went up. Wolves, you see.'",
            nextEvent = 9
        },
        [11] = {
            type = "decision",
            npc = "scavenger",
            question = "'What's on your mind?'",
            options = {
                { text = "The forest", nextEvent = 12 },
                { text = "The masked men", nextEvent = 14 },
                { text = "That song you hum", nextEvent = 15 },
                { text = "Never mind", nextEvent = 9 }
            }
        },
        [12] = {
            type = "dialogue",
            npc = "scavenger",
            text = "'Wolves made of fog, since the bells went quiet. Old Briar hung them, past the grove.'",
            nextEvent = 13
        },
        [13] = {
            type = "branch",
            ifNotFlag = "odo_quest",
            onTrue = 19,
            onFalse = 11
        },
        [19] = {
            type = "dialogue",
            npc = "scavenger",
            setFlag = "odo_quest",
            questStart = "The lost woodcutter",
            text = "'And Odo the woodcutter went to the bell grove three days ago. He never came back.'",
            nextEvent = 11
        },
        [14] = {
            type = "dialogue",
            npc = "scavenger",
            text = "'Masks went by two nights ago, with shovels and a cart. Grave work. They went west.'",
            nextEvent = 11
        },
        [15] = {
            type = "dialogue",
            npc = "scavenger",
            text = "'An old marching song of the Order.' He frowns. 'How do you know the next line?'",
            nextEvent = 11
        },
        [16] = {
            type = "reward",
            npc = "scavenger",
            gold = -5,
            text = "You pay five coins for a blanket by the fire.",
            nextEvent = 17
        },
        [17] = {
            type = "rest",
            npc = "scavenger",
            text = "You sleep to the crackle of the fire. Nothing whispers here.",
            nextEvent = 9
        },
        [18] = {
            type = "reward",
            npc = "scavenger",
            setFlag = "odo_done",
            questDone = "The lost woodcutter",
            items = {"Axe"},
            exp = 30,
            text = "Odo waves from the fire, leg in rags. 'Take my axe, friend. You saved my neck.'",
            nextEvent = 9
        },

        -- ==================== ARBOLEDA DE LAS CAMPANAS ====================
        [20] = {
            type = "branch",
            ifFlag = "grove_clear",
            onTrue = 25,
            onFalse = 21
        },
        [21] = {
            type = "dialogue",
            text = "A ring of old oaks hung with brass bells. The ropes are cut. The bells lie in the moss.",
            nextEvent = 22
        },
        [22] = {
            type = "dialogue",
            text = "The whisper swells. The fog curls and thickens... and stands up on four legs.",
            nextEvent = 100
        },
        [100] = {
            type = "combat",
            enemyIds = {18, 18},
            onVictory = 23,
            onDefeat = "game_over",
            onFlee = 3
        },
        [23] = {
            type = "reward",
            setFlag = "grove_clear",
            questStart = "The fallen bells",
            text = "The wolves come apart like smoke. For a moment, the grove is silent.",
            nextEvent = 25
        },
        [25] = {
            type = "decision",
            question = "The bell grove. Prints lead on.",
            options = {
                { text = "Look around", nextEvent = 26 },
                { text = "Smoke to the north", nextEvent = 35 },
                { text = "Follow the prints", nextEvent = 55 },
                { text = "Explore", nextEvent = 108 },
                { text = "Go back", nextEvent = 3 }
            }
        },
        -- Explorar la arboleda: con las campanas colgadas ya no salen lobos en pareja
        [108] = {
            type = "explore",
            text = "You search between the old oaks.",
            chance = 45,
            enemies = {
                { ids = {18}, weight = 3 },
                { ids = {18, 18}, weight = 1, ifNotFlag = "bells_fixed" }
            },
            finds = {
                { items = {"Red herb"}, weight = 2, text = "A red herb between the roots." },
                { items = {"Blue herb"}, weight = 2, text = "A blue herb under a fallen bell." },
                { gold = 6, weight = 1, text = "An old coin, green with moss." },
                { weight = 2, text = "Moss, roots and silence." }
            },
            nextEvent = 25
        },
        [26] = {
            type = "decision",
            question = "You walk among the oaks.",
            options = {
                { text = "Rehang the bells", nextEvent = 27, ifNotFlag = "bells_fixed" },
                { text = "Search the hollows", nextEvent = 31, ifFlag = "odo_quest", ifNotFlag = "odo_found" },
                { text = "Never mind", nextEvent = 25 }
            }
        },
        [27] = {
            type = "check",
            stat = "dexterity",
            dc = 11,
            text = "You climb, knot the ropes and haul the bells up, one by one.",
            onPass = 28,
            onFail = 29
        },
        [28] = {
            type = "reward",
            setFlag = "bells_fixed",
            exp = 15,
            text = "The last bell swings and rings. All around you, the whispering stops.",
            nextEvent = 25
        },
        [29] = {
            type = "reward",
            health = -6,
            text = "A knot slips. A bell crashes into the moss, and the fog stirs again.",
            nextEvent = 101
        },
        [101] = {
            type = "combat",
            enemyIds = {18},
            onVictory = 30,
            onDefeat = "game_over",
            onFlee = 25
        },
        [30] = {
            type = "dialogue",
            text = "You haul the bell back up and tie it twice. This time it holds.",
            nextEvent = 28
        },
        [31] = {
            type = "dialogue",
            text = "Inside a hollow oak, a man in a woodcutter's coat shivers. 'Are they gone? The wolves?'",
            nextEvent = 32
        },
        [32] = {
            type = "dialogue",
            text = "It is Odo. His ankle is twisted. You splint it with a branch and help him up.",
            nextEvent = 33
        },
        [33] = {
            type = "reward",
            setFlag = "odo_found",
            text = "'I'll limp back to the hut. Come find me there. I owe you!'",
            nextEvent = 25
        },

        -- ==================== ERMITA DE BRIAR ====================
        -- Al llegar se entregan solas las misiones hechas (35 y 34), y luego la escena
        [35] = {
            type = "branch",
            ifFlag = "bells_fixed",
            ifNotFlag = "bell_gift",
            onTrue = 48,
            onFalse = 34
        },
        [48] = {
            type = "reward",
            npc = "briar",
            setFlag = "bell_gift",
            questDone = "The fallen bells",
            items = {"Whisper bell"},
            text = "Briar beams. 'You hung my bells! Take this one. The fog will know you as a friend.'",
            nextEvent = 34
        },
        [34] = {
            type = "branch",
            ifFlag = "moss_quest",
            ifNotFlag = "moss_done",
            ifItem = "Moonmoss",
            ifCount = 3,
            onTrue = 51,
            onFalse = 53
        },
        [51] = {
            type = "reward",
            npc = "briar",
            setFlag = "moss_done",
            questDone = "Moonmoss",
            removeItems = {{"Moonmoss", 3}},
            items = {"Health Potion", "Health Potion", "Mana Potion"},
            exp = 35,
            text = "'Moonmoss! The voices will sleep well tonight. Take these, with my thanks.'",
            nextEvent = 53
        },
        [53] = {
            type = "branch",
            ifFlag = "met_briar",
            onTrue = 38,
            onFalse = 36
        },
        [36] = {
            type = "dialogue",
            npc = "briar",
            setFlag = "met_briar",
            text = "A hut of roots and moss. An old woman with a lantern of tiny bells watches you come.",
            nextEvent = 37
        },
        [37] = {
            type = "dialogue",
            npc = "briar",
            text = "'The fog parted for you. It never does that for the living. Call me Briar, dearie.'",
            nextEvent = 38
        },
        [38] = {
            type = "decision",
            npc = "briar",
            question = "Briar stirs a pot that smells of moss.",
            options = {
                { text = "Talk", nextEvent = 39 },
                { text = "Trade", nextEvent = 44 },
                { text = "Share her tea", nextEvent = 45, ifNotFlag = "briar_tea" },
                { text = "Leave", nextEvent = 25 }
            }
        },
        [39] = {
            type = "decision",
            npc = "briar",
            question = "'Ask, dearie. I have time.'",
            options = {
                { text = "The voices", nextEvent = 40 },
                { text = "The seals", nextEvent = 41 },
                { text = "The masks", nextEvent = 43 },
                { text = "Never mind", nextEvent = 38 }
            }
        },
        [40] = {
            type = "dialogue",
            npc = "briar",
            text = "'Soldiers. The Order buried its foot soldiers here, with no seals to hold them.'",
            nextEvent = 47
        },
        [47] = {
            type = "dialogue",
            npc = "briar",
            text = "'So they whisper. My bells hush them, and my moonmoss tea, when I reach the mire.'",
            nextEvent = 49
        },
        [49] = {
            type = "branch",
            ifNotFlag = "moss_quest",
            onTrue = 50,
            onFalse = 39
        },
        [50] = {
            type = "dialogue",
            npc = "briar",
            setFlag = "moss_quest",
            questStart = "Moonmoss",
            text = "'My knees won't take the mire now. Bring me three moonmoss? It glows in the dark.'",
            nextEvent = 39
        },
        [41] = {
            type = "dialogue",
            npc = "briar",
            setFlag = "knows_seals",
            text = "'Every knight of the Order was buried with an iron seal. It keeps them asleep.'",
            nextEvent = 42
        },
        [42] = {
            type = "dialogue",
            npc = "briar",
            text = "'Dame Wren sleeps under the great oak. If the masks took her seal... gods help us.'",
            nextEvent = 39
        },
        [43] = {
            type = "dialogue",
            npc = "briar",
            text = "'They camp by the old lion stone, past the mire. Digging. Always digging.'",
            nextEvent = 39
        },
        [44] = {
            type = "shop",
            npc = "briar",
            trader = "briar",
            text = "'Herbs, jars, potions. Coin is coin, even out here.'",
            nextEvent = 38
        },
        [45] = {
            type = "reward",
            npc = "briar",
            setFlag = "briar_tea",
            health = 15,
            sleepyness = 20,
            text = "The tea is bitter and warm. 'Your hands are cold as stone, dearie,' she murmurs.",
            nextEvent = 52
        },
        [52] = {
            type = "branch",
            ifFlag = "blessed",
            onTrue = 54,
            onFalse = 38
        },
        [54] = {
            type = "dialogue",
            npc = "briar",
            text = "'And a priest blessed you. How kind. It will not help where you are going.'",
            nextEvent = 38
        },

        -- ==================== CIENAGA NEGRA ====================
        [55] = {
            type = "branch",
            ifFlag = "met_mire",
            onTrue = 57,
            onFalse = 56
        },
        [56] = {
            type = "dialogue",
            setFlag = "met_mire",
            text = "The trees drown in black water. Pale lights drift over the reeds, slow as breathing.",
            nextEvent = 57
        },
        [57] = {
            type = "decision",
            question = "The black mire.",
            options = {
                { text = "Follow the lights", nextEvent = 58, ifNotFlag = "wisp_done" },
                { text = "Gather moonmoss", nextEvent = 63, ifNotFlag = "herbs_done" },
                { text = "Follow the prints", nextEvent = 65 },
                { text = "Explore", nextEvent = 109 },
                { text = "Go back", nextEvent = 25 }
            }
        },
        [58] = {
            type = "check",
            stat = "intelligence",
            dc = 11,
            text = "The lights sway in a pattern. You try to read it.",
            onPass = 59,
            onFail = 61
        },
        [59] = {
            type = "dialogue",
            setFlag = "read_note",
            text = "You step only where the lights do not. They lead you to a drowned man in a brass mask.",
            nextEvent = 60
        },
        [60] = {
            type = "reward",
            setFlag = "wisp_done",
            items = {"Moonmoss", "Health Potion"},
            gold = 15,
            text = "In his coat, a wet note: 'Seven seals. The first one already walks.'",
            nextEvent = 57
        },
        [61] = {
            type = "dialogue",
            text = "The lights close in, singing. Their song is sweet, and very hungry.",
            nextEvent = 102
        },
        [102] = {
            type = "combat",
            enemyIds = {19, 19},
            onVictory = 62,
            onDefeat = "game_over",
            onFlee = 57
        },
        [62] = {
            type = "reward",
            setFlag = "wisp_done",
            items = {"Moonmoss"},
            text = "Where the lights died, moonmoss glows in the mud.",
            nextEvent = 57
        },
        [63] = {
            type = "reward",
            setFlag = "herbs_done",
            items = {"Moonmoss", "Moonmoss", "Green herb", "Blue herb"},
            text = "You wade the shallows and pick whatever glows. Cold work. The reeds whisper.",
            nextEvent = 57
        },

        -- Explorar la cienaga: fuegos fatuos; el musgo solo sale con el encargo de Briar abierto
        [109] = {
            type = "explore",
            text = "You wade into the black water.",
            chance = 50,
            enemies = {
                { ids = {19}, weight = 3 },
                { ids = {19, 19}, weight = 1 }
            },
            finds = {
                { items = {"Moonmoss"}, weight = 2, ifFlag = "moss_quest", ifNotFlag = "moss_done", text = "Moonmoss, glowing in the mud." },
                { items = {"Green herb"}, weight = 3, text = "A green herb on a dry tussock." },
                { items = {"Fish"}, weight = 1, text = "A fish, stranded in the reeds." },
                { weight = 2, text = "Black water and reeds. Nothing more." }
            },
            nextEvent = 57
        },

        -- ==================== CAMPAMENTO DE LOS SIN CUERDA ====================
        [65] = {
            type = "branch",
            ifFlag = "camp_done",
            onTrue = 77,
            onFalse = 66
        },
        [66] = {
            type = "branch",
            ifFlag = "met_camp",
            onTrue = 68,
            onFalse = 67
        },
        [67] = {
            type = "dialogue",
            setFlag = "met_camp",
            text = "Lanterns in the mist. Tents round a stone lion, and masked men digging by torchlight.",
            nextEvent = 68
        },
        [68] = {
            type = "decision",
            question = "How do you go in?",
            options = {
                { text = "Sneak in", nextEvent = 69 },
                { text = "Wear the brass mask", nextEvent = 72 },
                { text = "Charge!", nextEvent = 103 },
                { text = "Go back", nextEvent = 57 }
            }
        },
        [69] = {
            type = "check",
            stat = "agility",
            dc = 12,
            text = "You creep between the tents, low and slow.",
            onPass = 70,
            onFail = 71
        },
        [70] = {
            type = "reward",
            items = {"Health Potion", "Iron ore", "Iron ore"},
            gold = 20,
            text = "A wagon full of loot, and nobody watching it. You help yourself.",
            nextEvent = 73
        },
        [71] = {
            type = "dialogue",
            text = "A tent rope catches your boot. 'Oi! Who's there?'",
            nextEvent = 103
        },
        [103] = {
            type = "combat",
            enemyIds = {20, 21},
            onVictory = 73,
            onDefeat = "game_over",
            onFlee = 57
        },
        [72] = {
            type = "dialogue",
            setFlag = "disguised",
            text = "You tie on the mask from the churchyard. The diggers nod as you pass. One even waves.",
            nextEvent = 73
        },
        [73] = {
            type = "dialogue",
            text = "By the stone lion stands a tall thief in a cracked mask. An iron seal hangs from his fist.",
            nextEvent = 74
        },
        [74] = {
            type = "dialogue",
            text = "He looks at your face and laughs. 'Another one of hers. She does make them well.'",
            nextEvent = 75
        },
        [75] = {
            type = "decision",
            question = "Sallow waits, knives out.",
            options = {
                { text = "Who is she?", nextEvent = 78 },
                { text = "Give me that seal", nextEvent = 79 },
                { text = "Attack", nextEvent = 104 }
            }
        },
        [78] = {
            type = "dialogue",
            text = "'You don't even remember? Pity.' He whistles, and a thief steps out of the fog.",
            nextEvent = 104
        },
        [79] = {
            type = "dialogue",
            text = "'This old thing? Come and take it, tin soldier.'",
            nextEvent = 104
        },
        [104] = {
            type = "combat",
            enemyIds = {22, 20},
            onVictory = 64,
            onDefeat = "game_over",
            onFlee = 57
        },
        [64] = {
            type = "reward",
            setFlag = "camp_done",
            items = {"Health Potion"},
            text = "Sallow staggers back and bolts into the deep wood, the seal still in his fist.",
            nextEvent = 77
        },
        [77] = {
            type = "decision",
            question = "The camp is empty. Sallow's trail leads to the heart of the wood.",
            options = {
                { text = "Follow Sallow", nextEvent = 46 },
                { text = "Search his tent", nextEvent = 24, ifNotFlag = "tent_done" },
                { text = "Go back", nextEvent = 57 }
            }
        },
        [24] = {
            type = "reward",
            setFlag = "tent_done",
            reveal = "ironhollow",
            items = {"Iron ingot"},
            gold = 15,
            text = "In his tent, a letter: 'All seals to Ironhollow. The foreman will forge the key. -V'",
            nextEvent = 77
        },
        [46] = {
            type = "decision",
            question = "The heartwood. Once inside, there is no turning back.",
            options = {
                { text = "Go in", nextEvent = 80 },
                { text = "Not yet", nextEvent = 77 }
            }
        },

        -- ==================== CORAZON DEL BOSQUE ====================
        [80] = {
            type = "dialogue",
            text = "The heart of the wood. A vast oak, black with rot. Its roots have torn a grave open.",
            nextEvent = 81
        },
        [81] = {
            type = "dialogue",
            text = "Sallow hangs in the roots, choking. The seal lies in the mud below him, glinting.",
            nextEvent = 82
        },
        [82] = {
            type = "decision",
            question = "The roots squeeze tighter.",
            options = {
                { text = "Cut him free", nextEvent = 83 },
                { text = "Take the seal", nextEvent = 86 }
            }
        },
        [83] = {
            type = "check",
            stat = "strength",
            dc = 12,
            text = "You hack at the roots and pull with everything you have.",
            onPass = 84,
            onFail = 85
        },
        [84] = {
            type = "dialogue",
            setFlag = "spared_sallow",
            text = "Sallow tumbles free, gasping. 'Why...?' Then he is gone, limping into the fog.",
            nextEvent = 87
        },
        [85] = {
            type = "reward",
            setFlag = "spared_sallow",
            health = -8,
            text = "A root lashes your ribs, but Sallow slips free and flees without a word.",
            nextEvent = 87
        },
        [86] = {
            type = "dialogue",
            text = "You leave him. The roots drag him down into the dark, and the earth closes.",
            nextEvent = 87
        },
        [87] = {
            type = "reward",
            setFlag = "wren_seal",
            text = "You pick up the seal. Cold iron, with a little wren carved on its face.",
            nextEvent = 88
        },
        [88] = {
            type = "dialogue",
            text = "The oak groans. The bark splits into a face, and two green eyes open in the rot.",
            nextEvent = 89
        },
        [89] = {
            type = "decision",
            question = "The great oak looms over you.",
            options = {
                { text = "Give back the seal", nextEvent = 90 },
                { text = "Fight", nextEvent = 105 }
            }
        },
        [90] = {
            type = "branch",
            ifFlag = "bell_gift",
            onTrue = 91,
            onFalse = 93
        },
        [91] = {
            type = "dialogue",
            text = "You ring Briar's little bell. The oak goes still, listening, and lowers its roots.",
            nextEvent = 92
        },
        [92] = {
            type = "reward",
            setFlag = "wren_peace",
            exp = 70,
            text = "You press the seal into the grave. The rot drains from the bark like black water.",
            nextEvent = 95
        },
        [93] = {
            type = "dialogue",
            text = "You hold up the seal. The oak hesitates... then lashes out, half mad with rot.",
            nextEvent = 106
        },
        [105] = {
            type = "combat",
            enemyId = 23,
            boss = true,
            onVictory = 94,
            onDefeat = "game_over"
        },
        [106] = {
            type = "combat",
            enemyId = 24,
            boss = true,
            onVictory = 94,
            onDefeat = "game_over"
        },
        [94] = {
            type = "dialogue",
            text = "The oak sags, still at last. You kneel and push the seal deep into the grave.",
            nextEvent = 95
        },
        [95] = {
            type = "dialogue",
            text = "Mist rises from the grave: a knight, tall and tired, a wren painted on her shield.",
            nextEvent = 96
        },
        [96] = {
            type = "dialogue",
            text = "She looks at you a long time. 'We waited for you,' she says softly. Then she is gone.",
            nextEvent = 97
        },
        [97] = {
            type = "branch",
            ifFlag = "tent_done",
            onTrue = 98,
            onFalse = 76
        },
        [76] = {
            type = "dialogue",
            reveal = "ironhollow",
            text = "In the mud lies Sallow's satchel. Inside, a letter: 'All seals to Ironhollow. -V'",
            nextEvent = 98
        },

        -- ==================== FINAL (de vuelta en la ermita) ====================
        [98] = {
            type = "dialogue",
            npc = "briar",
            text = "Back at the hollow, every bell is ringing. 'Whoever you were, child, you are welcome.'",
            nextEvent = 99
        },
        -- Sin capitulo 3 todavia: HandleChapterEnd escribe "To be continued..."
        [99] = {
            type = "chapter_end",
            text = "The wood sleeps. The trail of seals leads north, to the iron mines."
        }
    }
}

-- Capitulos por numero. Para anadir uno: C1Chapters.CHAPTER_N = {...} y list[N] = C1Chapters.CHAPTER_N.
C1Chapters.list = {
    [0] = C1Chapters.CHAPTER_0,
    [1] = C1Chapters.CHAPTER_1,
    [2] = C1Chapters.CHAPTER_2
}

return C1Chapters
