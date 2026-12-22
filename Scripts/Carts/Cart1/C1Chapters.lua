-- C1Chapters.lua - Chapters of cartridge 1. Cartridge:Load puts them in Chapters.list.
-- Events use the BD keys (filled by C1Data) and the backgrounds of C1Main (sheets.backgrounds).
local C1Chapters = {}

---------------------------------------------------------------------------
-- CHAPTER 0: "Awakening in Darkness"
--
-- Event graph (ids):
--   0 -> 1 {Look around: 2 -> combat 100 -> 3 | Go forward: 3 | Search for exit: 10}
--   3 -> 4 {Go forward: 5 | Find exit: 10}
--   10 -> combat 104 (slug) -> 11 (supplies) -> 12 -> 5
--   5 -> combat 101 (rat + bat) -> 6 -> 7 roll AGI {pass: 8 -> 50 | fail: 9 -> 13 -> combat 105 (spider) -> 50}
--   50 -> 51 {Trade: 52 shop -> 51 | Rest: 53 -> 56 {Trade: 57 -> 56 | Move on: 14} | Move on: 14}
--   14 -> combat 103 (cockroach) -> 15 -> combat 102 (boss: plague rat + alpha rat)
--   -> 20 -> 21 {Climb stairs: 30 | Explore tunnel: 40}  (chapter end)
--
-- onFlee: where the player goes on fleeing (no rewards). Without onFlee there is no fleeing (bosses).
-- Fleeing the slug (104) skips the storeroom: back to the path (12) without the supplies.

-- npc = "id": while the event lasts, video1 draws that NPC from BD.npcs (portrait, name and gold).
-- "shop" events carry trader = "id": they open that NPC's shop (its stock is in BD.npcs).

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

    -- ==================== PLACES (map, M key: C1Map node id -> events) ====================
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

        -- The crack: agility roll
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

        -- On falling, the spider from the crack's nest comes for you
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

        -- The scrapper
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

        -- After resting you cannot rest again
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
            boss = true,  -- boss music
            enemyIds = {7, 3}, -- Plague rat + Alpha Rat (boss)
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

        -- Ending A: City (chapter 1 starts in the city, event 0)
        [30] = {
            type = "chapter_end",
            text = "You climb the stairs and reach a walled town.",
            nextChapter = 1,
            nextSubchapter = 0,
            startEvent = 0
        },

        -- Ending B: Dungeons (chapter 1 starts in the tunnel, event 60)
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
-- Entered through chapter 0's chapter_end: the stairs (30) lead to the city
-- (startEvent 0) and the tunnel (40) to the catacombs tunnel (startEvent 60).
-- Medieval city with steampunk touches: the great brass clock stopped the night
-- the dead woke under the graveyard. Sir Aldric, the old captain of the guard,
-- cannot rest because some grave robbers stole his seal.
--
-- Story flags (setFlag in the event; options and "branch" events check them):
--   seen_town    reached the square             bounty       took the reeve's bounty
--   reeve_gift   already got his potion
--   know_seal    knows about the stolen seal    has_seal     has Aldric's seal
--   blessed      the priest blessed them        tinker_job / tinker_done   the tinker's job
--   wrestled     already arm wrestled           alleys_safe / roofs_done   alleys done
--   graves_done  searched the graves            gate_open    the crypt gate is open
--   tunnel_bones / crypt_done / ossuary_done / flooded_done / armory_done / rested_tomb
--
-- Event graph (ids). [cond] = the option only shows if it holds.
-- SQUARE: 0 -> 1 -> 2 -> 3 {Market: 10 | Rusty Cog tavern: 20 | Back alleys: 30 | Churchyard: 50}
-- MARKET: 10 -> 11 (tinker) {Trade: 12 shop -> 11 | Ask about the town: 13 -> 14 -> 11
--   | Offer help [no tinker_job]: 15 -> 11
--   | Give 2 Iron ore [tinker_job, no tinker_done, 2 Iron ore]: 16 reward -> 17 -> 11 | Leave: 3}
-- TAVERN: 20 -> 21 {Rent a room (5g) [5 gold]: 22 -> 28 rest -> 21
--   | Talk to someone: 23 {The reeve: 24 -> 25 branch [no reeve_gift: 26 potion] -> 23
--                        | Hooded stranger: 27 -> 18 -> 23 | Never mind: 21}
--   | Arm wrestling (5g) [5 gold, no wrestled]: 4 roll STR dc11 {pass: 5 | fail: 6} -> 21
--   | Leave: 3}
-- ALLEYS: 30 branch [alleys_safe: 33 | else: 31 -> combat 100 (dog; flee: 3) -> 32] -> 33
--   33 {Climb the roofs [no roofs_done]: 34 roll AGI dc10 {pass: 35 | fail: 36 -> combat 101
--        (rabid dog + dog; flee: 33) -> 39} -> 33
--      | Visit the fence: 37 -> 38 (chatarrero) {Trade: 7 shop -> 38
--        | Ask about the seal [know_seal, no has_seal]: 8 -> 9 {Pay 40 gold [40 gold]: 19 -> 38 | Too much: 38}
--        | Leave: 33}
--      | Sewer grate: 40 -> 60 | Go back: 3}
-- GRAVEYARD: 50 -> 51 {Chapel: 52 -> 53 -> 54 branch [no blessed: 55 blessing] -> 51
--   | Search the graves [no graves_done]: 56 roll DEX dc10 {pass: 57 | fail: combat 106 (2 rats; flee: 51) -> 58} -> 51
--   | Crypt gate [no gate_open]: 59 roll STR dc9 {pass: 70 | fail: 41 (-5 HP) -> 70}
--   | Go down [gate_open]: 70 | Go back: 3}
-- TUNNEL: 60 -> 61 {Follow the bones [no tunnel_bones]: combat 102 (skeleton; flee: 61) -> 62 -> 70
--   | Follow the water: 63 -> 64 rest -> 70 | Ladder up: 65 branch [seen_town: 3 | else: 0]}
-- CATACOMBS: 70 -> 71 {Crypt [no crypt_done]: 72 -> combat 103 (2 skeletons; flee: 71) -> 73 -> 71
--   | Ossuary [no ossuary_done]: 75 INT roll dc10 {pass: 77 branch [has_seal: 78 | else: 76 seal]
--     | fail: combat 104
--     (spider + skeleton; flee: 71) -> 74} -> 71
--   | Go deeper: 80 | Climb to churchyard: 50}
-- GALLERIES: 80 -> 81 {Flooded hall [no flooded_done]: 82 -> combat 107 (2 bats; flee: 81) -> 83 -> 81
--   | Old armory [no armory_done]: 85 -> combat 108 (guard skeleton; flee: 81) -> 86 -> 81
--   | Sealed door: 90 -> 91 | Go back: 71}
-- TOMB: 91 {Rest first [no rested_tomb]: 92 rest -> 91 | Open the door: 93 | Go back: 81}
--   93 -> 94 branch [has_seal: 95 | else: combat 105]
--   95 {Lay him to rest [blessed]: 98 -> 89 | Show the seal: 96 -> combat 109 (boss without shield) | Fight: combat 105}
--   combats 105 / 109 (boss, no fleeing) -> 97 -> 99
-- ENDING (city): 99 -> 87 branch [bounty: 88 reward -> 66 | else: 66]
--   66 branch [tinker_done: 84 (the clock rings again) -> 67 | else: 67]
--   67 (reveals Gearford and Saltmere) -> 68 (reveals Whisperwood) -> 69 chapter end (end of act 1)
--   (continues in chapter 2, Whisperwood, through its event 0)
--
-- No reward repeats: places already done are hidden with [no flag]. You can
-- go back from the catacombs to the city (graveyard or tunnel ladder) and return.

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

    -- ==================== PLACES (map, M key: C1Map node id -> events) ====================
    places = {
        plaza = {0, 1, 2, 3, 66, 67, 68, 69, 84, 87, 88},
        market = {10, 11, 12, 13, 14, 15, 16, 17},
        tavern = {4, 5, 6, 18, 20, 21, 22, 23, 24, 25, 26, 27, 28, 210},
        alleys = {7, 8, 9, 19, 30, 31, 32, 33, 34, 35, 36, 37, 38, 39, 40, 100, 101},
        churchyard = {41, 50, 51, 52, 53, 54, 55, 56, 57, 58, 59, 99, 106},
        tunnel = {60, 61, 62, 63, 64, 65, 102},
        catacombs = {70, 71, 72, 73, 74, 75, 76, 77, 78, 103, 104},
        galleries = {80, 81, 82, 83, 85, 86, 107, 108, 211},
        tomb = {89, 90, 91, 92, 93, 94, 95, 96, 97, 98, 105, 109},
    },

    -- Fast travel from the map (M key): place -> entry event
    hubs = {
        plaza = 3, market = 10, tavern = 20, alleys = 30, churchyard = 50,
        tunnel = 60, catacombs = 70, galleries = 80, tomb = 90,
    },

    -- ==================== EVENTS ====================
    events = {
        -- Darts with the scavenger (TavernGames.lua) and the lockpick chest of the galleries (Loot.lua)
        [210] = {
            type = "minigame",
            game = "darts",
            npc = "scavenger",
            bet = 5,
            text = "The scavenger pulls three darts from the wall. 'Five a round?'",
            nextEvent = 21
        },
        [211] = {
            type = "minigame",
            game = "lockpick",
            level = 1,
            flag = "chest_c1",
            loot = "catacomb_chest",
            title = "Rusted chest",
            text = "A rusted chest under the arms racks. Its lock still holds.",
            nextEvent = 81
        },
        -- ===== SQUARE =====
        [0] = {
            type = "dialogue",
            text = "You climb into daylight. A walled town of timber and smoking chimneys lies ahead.",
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

        -- ===== MARKET =====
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

        -- ===== TAVERN "THE RUSTY COG" =====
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
                {text = "Darts (5g)", ifGold = 5, nextEvent = 210},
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

        -- The reeve's potion, only the first time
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

        -- Arm wrestling with the smith: 5 gold bet, only once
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

        -- ===== ALLEYS =====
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

        -- ===== GRAVEYARD =====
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

        -- The blessing, only the first time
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

        -- ===== TUNNEL (entry from chapter 0 or from the alleys' gate) =====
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

        -- The ladder comes out in the square (if they never saw it, through the arrival in the city)
        [65] = {
            type = "branch",
            ifFlag = "seen_town",
            onTrue = 3,
            onFalse = 0
        },

        -- ===== CATACOMBS =====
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

        -- If they already bought the seal from the scrapper, there is only loot here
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

        -- ===== GALLERIES =====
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
                {text = "Rusted chest", ifNotFlag = "chest_c1", nextEvent = 211},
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

        -- ===== SIR ALDRIC'S TOMB =====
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

        -- With the seal there are more paths; without it, straight to combat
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

        -- Boss: without onFlee there is no fleeing
        [105] = {
            type = "combat",
            boss = true,
            enemyIds = {12},
            onVictory = 97,
            onDefeat = "game_over"
        },

        -- Boss weakened by the seal (no shield nor freeze)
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

        -- Peaceful ending: seal + blessing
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

        -- ===== ENDING (back in the city) =====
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

        -- End of act 1: the news open the valley on the map (reveal)
        [67] = {
            type = "dialogue",
            reveal = {"gearford", "saltmere"},
            text = "A courier rides in, grey with dust. The clocks of Gearford and Saltmere stopped at midnight too.",
            nextEvent = 68
        },

        [68] = {
            type = "dialogue",
            reveal = {"whisperwood"},
            text = "By the churchyard wall: a brass mask and boot prints, heading west to Whisperwood.",
            nextEvent = 69
        },

        -- End of act 1: the tracks lead to the forest (chapter 2)
        [69] = {
            type = "chapter_end",
            text = "The dead sleep again. But who stole the seal, and why?",
            nextChapter = 2,
            startEvent = 0
        }
    }
}

---------------------------------------------------------------------------
-- CHAPTER 2: "Whisperwood"  (CONTAINS SPOILERS: see also docs/WORLD.md)
--
-- Entered through chapter 1's chapter_end (69 -> startEvent 0): the tracks of the brass
-- mask lead west, to the forest. Zoom map "wood" (C1Map), music per place (C1Main).
-- Story: the forest grew over the Order's rank and file, buried without a seal, and that is
-- why it whispers. Briar, a hermit, hangs brass bells that hush them. The Unstrung
-- (the masked ones) have cut the bells and the mist takes the shape of wolves. Under the great
-- oak at the heart of the forest sleeps Dame Wren, a knight of the Order; Sallow, the camp's
-- leader, has torn her seal off and the oak has rotted.
-- Hints about the player (never said plainly): the marching song they know, the mist
-- that parts, the hands "cold as stone", "another of theirs" (Sallow) and "we were expecting you".
--
-- Flags (setFlag in the event; options and branch events check them):
--   edge_listen  listened to the trees         met_hut / met_briar / met_mire / met_camp  first visits
--   grove_clear  grove wolves beaten           bells_fixed  bells hung          bell_gift  Briar's bell
--   briar_tea    drank the tea                 knows_seals  Briar told them about the seals
--   wisp_done / read_note / herbs_done         mire done (drowned man's note / moss)
--   disguised    went in with the mask         camp_done  beat Sallow    tent_done  searched his tent
--   spared_sallow  spared Sallow (for later)   wren_seal  has the seal   wren_peace  ending without combat
-- Side quests (questStart / questDone, with flags):
-- Journal (quests, below): "The fallen bells" starts with grove_clear and ends with bell_gift.
--   "The lost woodcutter": odo_quest (the scrapper) -> odo_found (grove) -> odo_done (hut: Axe)
--   "Moonmoss": moss_quest (Briar) -> 3 Moonmoss (2 gathered + 1 from the wisps) -> moss_done (potions)
--   The bells (bells_fixed -> bell_gift: Whisper bell) are the third; they open the ending without combat.
--
-- Fast travel (hubs): with the map (M), Z on a visited place takes you to its entry if you are waiting on
-- a decision in a place with a hub. The heart of the forest has no hub: there is no way back.
--
-- Event graph (ids). [cond] = the option only shows if it holds.
-- EDGE: 0 -> 1 -> 2 -> 3 {Woodcutter's hut: 6 | Follow the prints: 20 | Listen to the trees [no edge_listen]: 4 -> 5 -> 3
--   | Explore: 107 explore -> 3}
-- Explore (type "explore", repeatable): random encounter or find and back to the hub (also on winning or fleeing).
-- HUT: 6 branch [odo_found and no odo_done: 18 (reward) -> 9] -> 7 branch [met_hut: 9 | else: 8 -> 9]
--   9 {Trade: 10 shop -> 9 | Talk: 11 | Rest (5 gold) [5 gold]: 16 -> 17 rest -> 9
--      | Odo's anvil [odo_done]: 110 forge (up to +2) -> 9 | Leave: 3}
-- Forge (type "forge"): one option per upgradable weapon or armour; after forging you stay at the forge.
-- Zone hazard (hazards): the mire has gas (poison); Briar's Reed mask filters it.
--   11 {The forest: 12 -> 13 branch [no odo_quest: 19 (quest) -> 11] | The masked men: 14 -> 11
--       | That song you hum: 15 -> 11 | Never mind: 9}
-- GROVE: 20 branch [grove_clear: 25 | else: 21 -> 22 -> combat 100 (2 wolves; flee: 3) -> 23] -> 25
--   25 {Look around: 26 | Smoke to the north: 35 | Follow the prints: 55 | Explore: 108 -> 25 | Go back: 3}
--   26 {Rehang the bells [no bells_fixed]: 27 roll DEX dc11 {pass: 28 | fail: 29 -> combat 101
--        (1 wolf; flee: 25) -> 30 -> 28} -> 25
--      | Search the hollows [odo_quest, no odo_found]: 31 -> 32 -> 33 -> 25 | Never mind: 25}
-- HERMITAGE: 35 branch [bells_fixed and no bell_gift: 48 gift] -> 34 branch [moss_quest, no moss_done,
--   3 Moonmoss: 51 hand-in] -> 53 branch [met_briar: 38 | else: 36 -> 37 -> 38]
--   38 {Talk: 39 | Trade: 44 shop -> 38 | Share her tea [no briar_tea]: 45 -> 52 branch [blessed: 54] -> 38 | Leave: 25}
--   39 {The voices: 40 -> 47 -> 49 branch [no moss_quest: 50 (quest)] -> 39
--       | The seals: 41 -> 42 -> 39 | The masks: 43 -> 39 | Never mind: 38}
-- MIRE: 55 branch [met_mire: 57 | else: 56] -> 57
--   57 {Follow the lights [no wisp_done]: 58 roll INT dc11 {pass: 59 -> 60 | fail: 61 -> combat 102
--        (2 wisps; flee: 57) -> 62} -> 57
--      | Gather moonmoss [no herbs_done]: 63 -> 57 | Follow the prints: 65 | Explore: 109 -> 57 | Go back: 25}
-- CAMP: 65 branch [camp_done: 77 | else: 66 branch [met_camp: 68 | else: 67 -> 68]]
--   68 {Sneak in: 69 roll AGI dc12 {pass: 70 -> 73 | fail: 71 -> combat 103} | Wear the brass mask: 72 -> 73
--      | Charge!: combat 103 (thief + digger; flee: 57) -> 73 | Go back: 57}
--   73 -> 74 -> 75 {Who is she?: 78 | Give me that seal: 79 | Attack: combat 104} -> combat 104
--   (Sallow + thief; flee: 57) -> 64 -> 77
--   77 {Follow Sallow: 46 {Go in: 80 | Not yet: 77} | Search his tent [no tent_done]: 24 -> 77 | Go back: 57}
-- HEART: 80 -> 81 -> 82 {Cut him free: 83 roll STR dc12 {pass: 84 | fail: 85} | Take the seal: 86} -> 87
--   87 -> 88 -> 89 {Give back the seal: 90 branch [bell_gift: 91 -> 92 | else: 93 -> combat 106 (half boss)]
--      | Fight: combat 105 (full boss)}  combats -> 94 -> 95;  92 -> 95
--   95 -> 96 -> 97 branch [tent_done: 98 | else: 76 (reveals Ironhollow) -> 98] -> 98 (hermitage) -> 99 end
--   99 -> chapter 3 (Ironhollow)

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

    -- Places of the "wood" map (C1Map) -> events
    places = {
        woodedge = {0, 1, 2, 3, 4, 5, 107},
        woodhut = {6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 110, 210, 211, 212, 214, 215},
        bellgrove = {20, 21, 22, 23, 25, 26, 27, 28, 29, 30, 31, 32, 33, 100, 101, 108, 213},
        hermit = {34, 35, 36, 37, 38, 39, 40, 41, 42, 43, 44, 45, 47, 48, 49, 50, 51, 52, 53, 54, 98, 99},
        mire = {55, 56, 57, 58, 59, 60, 61, 62, 63, 102, 109},
        maskcamp = {24, 46, 64, 65, 66, 67, 68, 69, 70, 71, 72, 73, 74, 75, 77, 78, 79, 103, 104},
        heartwood = {76, 80, 81, 82, 83, 84, 85, 86, 87, 88, 89, 90, 91, 92, 93, 94, 95, 96, 97, 105, 106},
    },

    -- Fast travel from the map: place -> entry event (the heart of the forest has none)
    hubs = {
        woodedge = 3,
        woodhut = 6,
        bellgrove = 20,
        hermit = 35,
        mire = 55,
        maskcamp = 65,
    },

    -- Zone hazards (Chapters.HAZARDS): the mire gas takes health without a mask (FILTER;
    -- Briar sells the Reed mask)
    hazards = {
        mire = "poison",
    },

    -- Journal (A on the map, Chapters:Quests): the state comes from the flags. Hints <= 2 lines of 31.
    quests = {
        {
            name = "The lost woodcutter",
            start = "odo_quest",
            done = "odo_done",
            hints = {
                { ifFlag = "odo_found", text = "Odo limped home. Visit him at the woodcutter's hut.", place = "woodhut" },
                { ifFlag = "grove_clear", text = "Search the hollow oaks in the bell grove.", place = "bellgrove" },
                { text = "Odo went to the bell grove, past the forest edge.", place = "bellgrove" }
            },
            doneText = "Odo is home, safe and sound."
        },
        {
            name = "Moonmoss",
            start = "moss_quest",
            done = "moss_done",
            hints = {
                { ifItem = "Moonmoss", ifCount = 3, text = "You have three moonmoss. Bring them to Briar.", place = "hermit" },
                { text = "Find three moonmoss. It glows in the black mire.", place = "mire" }
            },
            doneText = "Briar's voices sleep well now."
        },
        {
            name = "The fallen bells",
            start = "grove_clear",
            done = "bell_gift",
            hints = {
                { ifFlag = "bells_fixed", text = "The bells ring again. Tell the hermit to the north.", place = "hermit" },
                { text = "Hang the bells of the grove back on their oaks.", place = "bellgrove" }
            },
            doneText = "The bells ring. The fog listens."
        },
    },

    events = {
        -- Fishing in the brook behind the hut: the scavenger gives an old rod once
        [210] = {
            type = "branch",
            ifItem = "Fishing rod",
            onTrue = 212,
            onFalse = 214
        },
        [214] = {
            type = "branch",
            ifFlag = "free_rod",
            onTrue = 215,
            onFalse = 211
        },
        [211] = {
            type = "reward",
            npc = "scavenger",
            setFlag = "free_rod",
            items = {"Fishing rod"},
            text = "'Fishing? Take my old rod. When one bites, hold Z and keep it in the box.'",
            nextEvent = 212
        },
        [215] = {
            type = "dialogue",
            npc = "scavenger",
            text = "'Lost the rod? Briar sells them. I only had the one.'",
            nextEvent = 9
        },
        [212] = {
            type = "minigame",
            game = "fishing",
            spot = "brook",
            casts = 3,
            text = "You cast into the cold brook behind the hut.",
            nextEvent = 9
        },
        [213] = {
            type = "minigame",
            game = "lockpick",
            level = 1,
            flag = "chest_c2",
            loot = "hollow_chest",
            title = "Mossy chest",
            text = "A chest sunk in moss between the roots. Someone hid it well.",
            nextEvent = 26
        },
        -- ==================== FOREST EDGE ====================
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

        -- Explore the edge (repeatable): stray wolves or things on the forest floor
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

        -- ==================== WOODCUTTER'S HUT (the scrapper) ====================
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
                { text = "Fish the brook", nextEvent = 210 },
                { text = "Leave", nextEvent = 3 }
            }
        },
        -- Forge (type "forge", costs in C1Data.forge): Odo upgrades weapons and armour up to +2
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

        -- ==================== GROVE OF THE BELLS ====================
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
        -- Explore the grove: with the bells hung, wolves no longer come in pairs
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
                { text = "Mossy chest", ifNotFlag = "chest_c2", nextEvent = 213 },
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

        -- ==================== BRIAR'S HERMITAGE ====================
        -- On arrival the finished quests are handed in on their own (35 and 34), then the scene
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

        -- ==================== BLACK MIRE ====================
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

        -- Explore the mire: wisps; the moss only shows with Briar's job open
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

        -- ==================== CAMP OF THE UNSTRUNG ====================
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

        -- ==================== HEART OF THE FOREST ====================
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

        -- ==================== ENDING (back at the hermitage) ====================
        [98] = {
            type = "dialogue",
            npc = "briar",
            text = "Back at the hollow, every bell is ringing. 'Whoever you were, child, you are welcome.'",
            nextEvent = 99
        },
        [99] = {
            type = "chapter_end",
            text = "The wood sleeps. The trail of seals leads north, to the iron mines.",
            nextChapter = 3,
            nextSubchapter = 0,
            startEvent = 0
        }
    }
}

---------------------------------------------------------------------------
-- CHAPTER 3: "Ironhollow"  (CONTAINS SPOILERS: see also docs/WORLD.md)
--
-- Entered through chapter 2's chapter_end (99 -> startEvent 0): Sallow's letter sends
-- "all the seals to Ironhollow". Zoom map "mines" (C1Map), background minesBG, music per place
-- (gasgallery, smelter) and for the boss (music.bosses.harrow) in C1Main.
-- Story: the Unstrung force the miners to dig black iron to forge Vell's
-- key. The foreman Grist rules the smelter. At the bottom of the mine sleeps (awake) Sir
-- Harrow, a miner knight of the Order: he looks for his eleven men, who went down with him.
-- Hint about the player: Harrow greets them "Captain" without the player saying anything.
--
-- Flags:
--   met_camp / met_dunstan / met_shaft / gate_look   first visits
--   maud_quest -> gas_clear -> miners_freed -> maud_done   quest "Trapped in the gas" (zone A)
--   dunstan_quest -> chipped -> dunstan_done               quest "Dunstan's pick" (zone B)
--   tobb_hint (zone A) / survey_read (zone B)    hints: either opens the smelter (zone C)
--   grist_dead / foundry_done                    foundry
--   harrow_peace / harrow_seal                   ending with and without combat
--
-- Event graph (ids). [cond] = the option only shows if it holds.
-- GATE: 0 -> 1 -> 2 -> 3 {Miners' camp: 6 | Look around [no gate_look]: 4 -> 5 -> 3}
-- CAMP (hub): 6 branch [miners_freed and no maud_done: 29 reward -> 7] -> 7 branch
--   [met_camp: 9 | else: 8 -> 190 -> 9]
--   9 {Maud: 13 | Dunstan's anvil: 14 | Tunnels: 12}
--   13 {Trade: 10 shop | Talk: 11 | Rest (5 gold): 170 -> 171 rest | Back: 9}
--   11 {The mine: 15 | The foreman: 17 | The gas gallery: 18 branch [no maud_quest: 27 quest | 28] | Never mind: 13}
--   14 branch [met_dunstan: 19 | else: 20 -> 19]
--   19 {Forge: 26 branch [dunstan_done: 161 forge +3 | 160 forge +2] | Talk [no dunstan_done]: 21 branch
--      [no dunstan_quest: 22 quest | 24 branch [4 Blackiron ore: 25 hand-in | 23]] | Back: 9}
--   12 {Gas gallery: 30 | Old shaft: 50 | The smelter: 70 | Back to camp: 9}
-- GAS GALLERY (A, poison hazard): 30 branch [gas_clear: 34 | else: 31 -> 32 -> combat 180 (2 gas
--   spiders; flee: 12) -> 33] -> 34 {Search the gallery: 35 | Explore: 181 -> 34 | Go back: 12}
--   35 {Free the miners [maud_quest, no miners_freed]: 36 roll STR dc12 {pass: 37 | fail: 38 -> combat
--   182 -> 39 -> 37} | Never mind: 34};  37 -> 41 (tobb_hint) -> 34
-- SHAFT (B): 50 branch [met_shaft: 53 | else: 51 -> 52 -> 53] -> 53 {Search the shaft: 55 | Explore: 184 | Go back: 12}
--   55 {Study the survey [no survey_read]: 54 roll INT dc11 {56 | 57} | Chip blackiron [dunstan_quest, no
--   chipped]: 58 roll STR dc11 {59 | 60 -> combat 183 -> 61 -> 59} | Never mind: 53}
-- FOUNDRY (C, dark hazard): 70 branch [tobb_hint: 73 | 71 branch [survey_read: 73 | 72 locked -> 12]]
--   73 branch [grist_dead: 78 | 74 -> 75 -> 76 -> combat 185 (Grist; flee: 12) -> 77 -> 78]
--   78 {Search the foundry [no foundry_done]: 79 roll DEX dc12 {80 | 81 -> 78} | Deeper: 90 | Go back: 12}
-- CAVE-IN: 90 -> 91 -> 92 {Cross the rubble: 93 roll AGI dc11 {94 | 95 -> 94} | Explore: 186 -> 92 | Go back: 78}
--   94 -> 96 {Open the door: 110 | Go back: 92}
-- LAIR (no way back): 110 -> 111 -> 112 {Speak to him: 113 branch [miners_freed: 114 -> 115 branch
--   [dunstan_done: 116 -> 130 (peace) | 117 -> combat 123 (half)] | 118 -> 120 -> combat 122 (full)]
--   | Draw steel: 120}; combats -> 140 -> 141;  130 -> 141;  141 -> 142 -> 143 -> 144 -> 99 end
--   (99 goes on to chapter 4, Gearford, through its event 0)

C1Chapters.CHAPTER_3 = {
    id = 3,
    name = "Ironhollow",

    phases = {
        [1] = {
            name = "Mines",
            background = "minesBG",
            events = {}  -- filled in below with all the event ids
        }
    },

    -- Places of the "mines" map (C1Map) -> events
    places = {
        gate = {0, 1, 2, 3, 4, 5},
        hollow = {6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 17, 18, 19, 20, 21, 22, 23, 24, 25, 26, 27, 28, 29, 160, 161, 170, 171, 190, 210, 211},
        gasgallery = {30, 31, 32, 33, 34, 35, 36, 37, 38, 39, 41, 180, 181, 182},
        shaft = {50, 51, 52, 53, 54, 55, 56, 57, 58, 59, 60, 61, 183, 184, 212, 213},
        smelter = {70, 71, 72, 73, 74, 75, 76, 77, 78, 79, 80, 81, 185},
        rubble = {90, 91, 92, 93, 94, 95, 96, 186},
        lair = {110, 111, 112, 113, 114, 115, 116, 117, 118, 120, 122, 123, 130, 140, 141, 142, 143, 144, 99},
    },

    -- Fast travel from the map: place -> entry event (the lair has none)
    hubs = {
        gate = 3,
        hollow = 6,
        gasgallery = 30,
        shaft = 50,
        smelter = 70,
        rubble = 92,
    },

    -- Zone hazards (Chapters.HAZARDS): gas in the gallery (FILTER: Respirator or Reed mask) and
    -- darkness in the smelter (LIGHT: Lantern or Miner's helm; takes 3 off rolls)
    hazards = {
        gasgallery = "poison",
        smelter = "dark",
    },

    -- Journal (A on the map). Hints <= 2 lines of 31
    quests = {
        {
            name = "Trapped in the gas",
            start = "maud_quest",
            done = "maud_done",
            hints = {
                { ifFlag = "miners_freed", text = "The miners are free. Tell Maud at the camp.", place = "hollow" },
                { ifFlag = "gas_clear", text = "Lift the beam off the trapped miners.", place = "gasgallery" },
                { text = "Tobb is in the gas gallery. Wear a respirator.", place = "gasgallery" }
            },
            doneText = "Tobb and his men breathe again."
        },
        {
            name = "Dunstan's pick",
            start = "dunstan_quest",
            done = "dunstan_done",
            hints = {
                { ifItem = "Blackiron ore", ifCount = 4, text = "You have the ore. Take it to Dunstan.", place = "hollow" },
                { text = "Bring Dunstan 4 blackiron ore from the shaft.", place = "shaft" }
            },
            doneText = "Dunstan's anvil rings for you now."
        },
        {
            name = "The blackiron key",
            start = "met_camp",
            done = "harrow_seal",
            hints = {
                { ifFlag = "grist_dead", text = "The foreman is down. Dig deeper, past the rubble.", place = "lair" },
                { text = "Grist guards the smelter. Find a way in.", place = "smelter" }
            },
            doneText = "The seal of Ironhollow is yours."
        },
    },

    events = {
        -- Darts with Maud, gem setting at Dunstan's anvil, fishing the flooded shaft and its strongbox
        [210] = {
            type = "minigame",
            game = "darts",
            npc = "maud",
            bet = 8,
            text = "Maud wipes her hands. 'Miners throw darts. Eight a round, if you dare.'",
            nextEvent = 13
        },
        [211] = {
            type = "socket",
            npc = "dunstan",
            gold = 15,
            text = "Dunstan taps an empty socket on his bench. 'One stone per piece. Choose well.'",
            question = "Set a gem in what?",
            nextEvent = 19
        },
        [212] = {
            type = "minigame",
            game = "fishing",
            spot = "cavelake",
            casts = 3,
            text = "Black water fills the bottom of the shaft. Something pale moves in it.",
            nextEvent = 53
        },
        [213] = {
            type = "minigame",
            game = "lockpick",
            level = 2,
            flag = "chest_c3",
            loot = "mine_chest",
            title = "Rusted strongbox",
            text = "A foreman's strongbox, chained to a beam. The lock is old but stubborn.",
            nextEvent = 55
        },
        -- ==================== MINE GATE ====================
        [0] = {
            type = "dialogue",
            text = "Iron rails climb a grey hillside to a black mouth in the rock. The prints end here.",
            nextEvent = 1
        },
        [1] = {
            type = "dialogue",
            text = "Nothing moves. Somewhere deep inside, a hammer rings: slow, tired, steady.",
            nextEvent = 2
        },
        [2] = {
            type = "dialogue",
            text = "A scratched wooden sign says IRONHOLLOW. Under it, in fresh paint: QUOTA.",
            nextEvent = 3
        },
        [3] = {
            type = "decision",
            question = "The mine gate.",
            options = {
                { text = "Miners' camp", nextEvent = 6 },
                { text = "Look around", nextEvent = 4, ifNotFlag = "gate_look" }
            }
        },
        [4] = {
            type = "dialogue",
            setFlag = "gate_look",
            text = "Fresh cart tracks go in loaded with shovels. They come out with sacks of grey ash.",
            nextEvent = 5
        },
        [5] = {
            type = "dialogue",
            text = "Not coal ash. Iron ash, the grey kind that does not burn. Someone is making something.",
            nextEvent = 3
        },

        -- ==================== MINERS' CAMP (hub) ====================
        [6] = {
            type = "branch",
            ifFlag = "miners_freed",
            ifNotFlag = "maud_done",
            onTrue = 29,
            onFalse = 7
        },
        [7] = {
            type = "branch",
            ifFlag = "met_camp",
            onTrue = 9,
            onFalse = 8
        },
        [8] = {
            type = "dialogue",
            npc = "maud",
            setFlag = "met_camp",
            text = "In a wide cavern, miners huddle round a stove. A broad woman with a cap lamp watches you.",
            nextEvent = 190
        },
        [190] = {
            type = "dialogue",
            npc = "maud",
            text = "'You're not Unwound. Good. I'm Maud. This camp is all that's left of Ironhollow.'",
            nextEvent = 9
        },
        [9] = {
            type = "decision",
            npc = "maud",
            question = "The miners' camp. The stove still burns.",
            options = {
                { text = "Maud", nextEvent = 13 },
                { text = "Dunstan's anvil", nextEvent = 14 },
                { text = "Tunnels", nextEvent = 12 }
            }
        },
        [12] = {
            type = "decision",
            question = "Tunnels branch off the cavern.",
            options = {
                { text = "Gas gallery", nextEvent = 30 },
                { text = "Old shaft", nextEvent = 50 },
                { text = "The smelter", nextEvent = 70 },
                { text = "Back to camp", nextEvent = 9 }
            }
        },
        [13] = {
            type = "decision",
            npc = "maud",
            question = "Maud wipes her hands.",
            options = {
                { text = "Trade", nextEvent = 10 },
                { text = "Talk", nextEvent = 11 },
                { text = "Rest (5 gold)", nextEvent = 170, ifGold = 5 },
                { text = "Darts (8g)", ifGold = 8, nextEvent = 210 },
                { text = "Back", nextEvent = 9 }
            }
        },
        [10] = {
            type = "shop",
            npc = "maud",
            trader = "maud",
            text = "'Honest prices. Breathing isn't free down here.'",
            nextEvent = 13
        },
        [170] = {
            type = "reward",
            npc = "maud",
            gold = -5,
            text = "You pay five coins for a bunk near the stove.",
            nextEvent = 171
        },
        [171] = {
            type = "rest",
            npc = "maud",
            text = "You sleep to the hiss of the stove. The hammering is far away.",
            nextEvent = 13
        },
        [11] = {
            type = "decision",
            npc = "maud",
            question = "'What do you want to know?'",
            options = {
                { text = "The mine", nextEvent = 15 },
                { text = "The foreman", nextEvent = 17 },
                { text = "The gas gallery", nextEvent = 18 },
                { text = "Never mind", nextEvent = 13 }
            }
        },
        [15] = {
            type = "dialogue",
            npc = "maud",
            text = "'We dug iron for the Order for a century. Now masks with whips dig black iron for a key.'",
            nextEvent = 11
        },
        [17] = {
            type = "dialogue",
            npc = "maud",
            text = "'Grist, the foreman. He keeps the smelter barred and the lamps cut. No light, no escape.'",
            nextEvent = 11
        },
        [18] = {
            type = "branch",
            ifNotFlag = "maud_quest",
            onTrue = 27,
            onFalse = 28
        },
        [27] = {
            type = "dialogue",
            npc = "maud",
            setFlag = "maud_quest",
            questStart = "Trapped in the gas",
            text = "'My brother Tobb and five men went into the gas gallery. A beam fell. Take a mask if you go.'",
            nextEvent = 11
        },
        [28] = {
            type = "dialogue",
            npc = "maud",
            text = "'The gallery is the north tunnel. Don't go without a respirator or a reed mask.'",
            nextEvent = 11
        },
        [29] = {
            type = "reward",
            npc = "maud",
            setFlag = "maud_done",
            questDone = "Trapped in the gas",
            items = {"Miner's helm"},
            gold = 30,
            exp = 40,
            text = "Maud hugs you hard. 'Tobb told me everything. Take this. It was my husband's.'",
            nextEvent = 7
        },

        -- ==================== DUNSTAN'S ANVIL (forge up to +3) ====================
        [14] = {
            type = "branch",
            ifFlag = "met_dunstan",
            onTrue = 19,
            onFalse = 20
        },
        [20] = {
            type = "dialogue",
            npc = "dunstan",
            setFlag = "met_dunstan",
            text = "By a cold anvil sits an old grey-bearded smith. 'Dunstan. They took my coal, not my hands.'",
            nextEvent = 19
        },
        [19] = {
            type = "decision",
            npc = "dunstan",
            question = "Dunstan taps the anvil.",
            options = {
                { text = "Forge", nextEvent = 26 },
                { text = "Talk", nextEvent = 21, ifNotFlag = "dunstan_done" },
                { text = "Set a gem", nextEvent = 211 },
                { text = "Back", nextEvent = 9 }
            }
        },
        [26] = {
            type = "branch",
            ifFlag = "dunstan_done",
            onTrue = 161,
            onFalse = 160
        },
        -- Until the black iron is brought he only forges up to +2; after that, up to +3
        [160] = {
            type = "forge",
            npc = "dunstan",
            text = "Dunstan lights the forge. 'Iron I have. Bring me iron, I'll bring you edge.'",
            question = "'What shall I hammer?'",
            maxLevel = 2,
            nextEvent = 19
        },
        [161] = {
            type = "forge",
            npc = "dunstan",
            text = "Dunstan blows the coals white. 'Now I can work steel. Anything, lad.'",
            question = "'What shall I hammer?'",
            maxLevel = 3,
            nextEvent = 19
        },
        [21] = {
            type = "branch",
            ifNotFlag = "dunstan_quest",
            onTrue = 22,
            onFalse = 24
        },
        [22] = {
            type = "dialogue",
            npc = "dunstan",
            setFlag = "dunstan_quest",
            questStart = "Dunstan's pick",
            text = "'My pick broke on blackiron. Bring me four ore from the old shaft and I'll make you a better one.'",
            nextEvent = 19
        },
        [24] = {
            type = "branch",
            ifItem = "Blackiron ore",
            ifCount = 4,
            onTrue = 25,
            onFalse = 23
        },
        [23] = {
            type = "dialogue",
            npc = "dunstan",
            text = "'Blackiron, in the old shaft. Four pieces. Mind the moles, they bite.'",
            nextEvent = 19
        },
        [25] = {
            type = "reward",
            npc = "dunstan",
            setFlag = "dunstan_done",
            questDone = "Dunstan's pick",
            removeItems = {{"Blackiron ore", 4}},
            items = {"Pickaxe"},
            exp = 40,
            text = "Dunstan hammers all night. At dawn he hands you a pick that sings. 'My steel is yours.'",
            nextEvent = 19
        },

        -- ==================== GAS GALLERY (zone A) ====================
        [30] = {
            type = "branch",
            ifFlag = "gas_clear",
            onTrue = 34,
            onFalse = 31
        },
        [31] = {
            type = "dialogue",
            text = "A long gallery, props bowed. A sweet green haze hangs at head height.",
            nextEvent = 32
        },
        [32] = {
            type = "dialogue",
            text = "The haze moves. Things all legs and pale mouths uncurl from the ceiling.",
            nextEvent = 180
        },
        [180] = {
            type = "combat",
            enemyIds = {26, 26},
            onVictory = 33,
            onDefeat = "game_over",
            onFlee = 12
        },
        [33] = {
            type = "reward",
            setFlag = "gas_clear",
            text = "The last crawler curls up and goes still. The haze thins a little.",
            nextEvent = 34
        },
        [34] = {
            type = "decision",
            question = "The gas gallery. Something taps on rock, far off.",
            options = {
                { text = "Search the gallery", nextEvent = 35 },
                { text = "Explore", nextEvent = 181 },
                { text = "Go back", nextEvent = 12 }
            }
        },
        [181] = {
            type = "explore",
            text = "You creep along the props.",
            chance = 45,
            enemies = {
                { ids = {26}, weight = 3 },
                { ids = {26, 26}, weight = 1, ifNotFlag = "miners_freed" }
            },
            finds = {
                { items = {"Green herb"}, weight = 2, text = "A green herb grows from a crack." },
                { items = {"Iron ore"}, weight = 2, text = "A vein of iron, half dug." },
                { gold = 8, weight = 1, text = "A miner's pay pouch, dropped in a hurry." },
                { weight = 2, text = "Dust, props and green haze." }
            },
            nextEvent = 34
        },
        [35] = {
            type = "decision",
            question = "You walk along the props.",
            options = {
                { text = "Free the miners", nextEvent = 36, ifFlag = "maud_quest", ifNotFlag = "miners_freed" },
                { text = "Never mind", nextEvent = 34 }
            }
        },
        [36] = {
            type = "check",
            stat = "strength",
            dc = 12,
            text = "Behind a cave-in, voices cough. You brace a shoulder under the fallen beam.",
            onPass = 37,
            onFail = 38
        },
        [37] = {
            type = "reward",
            setFlag = "miners_freed",
            exp = 30,
            text = "Six miners crawl out coughing. Tobb: 'Grist's smelter has a back flue. Nobody watches it.'",
            nextEvent = 41
        },
        [41] = {
            type = "reward",
            setFlag = "tobb_hint",
            text = "'Take the flue through the gallery wall. And tell Maud we owe her a stove.'",
            nextEvent = 34
        },
        [38] = {
            type = "reward",
            health = -6,
            text = "The beam slips and bites your shoulder. The crash wakes something in the haze.",
            nextEvent = 182
        },
        [182] = {
            type = "combat",
            enemyIds = {26},
            onVictory = 39,
            onDefeat = "game_over",
            onFlee = 34
        },
        [39] = {
            type = "dialogue",
            text = "You set your feet and heave again. This time the beam rises.",
            nextEvent = 37
        },

        -- ==================== OLD SHAFT (zone B) ====================
        [50] = {
            type = "branch",
            ifFlag = "met_shaft",
            onTrue = 53,
            onFalse = 51
        },
        [51] = {
            type = "dialogue",
            setFlag = "met_shaft",
            text = "A vertical shaft, rusted ladders and a dead lift. Old rails run into side tunnels.",
            nextEvent = 52
        },
        [52] = {
            type = "dialogue",
            text = "Claws have scored the walls. Black ore glints in the cuts.",
            nextEvent = 53
        },
        [53] = {
            type = "decision",
            question = "The old shaft. Water drips far below.",
            options = {
                { text = "Search the shaft", nextEvent = 55 },
                { text = "Explore", nextEvent = 184 },
                { text = "Fish the flood", ifItem = "Fishing rod", nextEvent = 212 },
                { text = "Go back", nextEvent = 12 }
            }
        },
        [184] = {
            type = "explore",
            text = "You follow the rails into the side tunnels.",
            chance = 45,
            enemies = {
                { ids = {25}, weight = 3 },
                { ids = {25, 25}, weight = 1 }
            },
            finds = {
                { items = {"Blackiron ore"}, weight = 2, text = "A lump of blackiron, fallen from the wall." },
                { items = {"Iron ore"}, weight = 2, text = "Iron ore in a rusted cart." },
                { items = {"Stick"}, weight = 1, text = "A broken prop. Good for wood." },
                { weight = 2, text = "Rails, rust and dripping water." }
            },
            nextEvent = 53
        },
        [55] = {
            type = "decision",
            question = "Chalk marks, and ore in the cuts.",
            options = {
                { text = "Study the survey", nextEvent = 54, ifNotFlag = "survey_read" },
                { text = "Chip blackiron", nextEvent = 58, ifFlag = "dunstan_quest", ifNotFlag = "chipped" },
                { text = "Rusted strongbox", ifNotFlag = "chest_c3", nextEvent = 213 },
                { text = "Never mind", nextEvent = 53 }
            }
        },
        [54] = {
            type = "check",
            stat = "intelligence",
            dc = 11,
            text = "You trace the old chalk marks: depths, vents, flues.",
            onPass = 56,
            onFail = 57
        },
        [56] = {
            type = "reward",
            setFlag = "survey_read",
            exp = 20,
            text = "A flue climbs past the smelter door and comes out at the back. A way in.",
            nextEvent = 55
        },
        [57] = {
            type = "dialogue",
            text = "A century of damp has smeared the chalk. You can't make it out. Maybe try again.",
            nextEvent = 55
        },
        [58] = {
            type = "check",
            stat = "strength",
            dc = 11,
            text = "You wedge your boot and pry at a black seam.",
            onPass = 59,
            onFail = 60
        },
        [59] = {
            type = "reward",
            setFlag = "chipped",
            items = {"Blackiron ore", "Blackiron ore"},
            text = "The seam cracks. Two lumps of blackiron roll out, heavy as lead.",
            nextEvent = 55
        },
        [60] = {
            type = "reward",
            health = -5,
            text = "The rock gives all at once. A mole, woken by the noise, comes snarling.",
            nextEvent = 183
        },
        [183] = {
            type = "combat",
            enemyIds = {25},
            onVictory = 61,
            onDefeat = "game_over",
            onFlee = 53
        },
        [61] = {
            type = "dialogue",
            text = "The mole lies still. The seam is still there, waiting.",
            nextEvent = 59
        },

        -- ==================== FOUNDRY (zone C) ====================
        [70] = {
            type = "branch",
            ifFlag = "tobb_hint",
            onTrue = 73,
            onFalse = 71
        },
        [71] = {
            type = "branch",
            ifFlag = "survey_read",
            onTrue = 73,
            onFalse = 72
        },
        [72] = {
            type = "dialogue",
            text = "The smelter door is barred with a beam of black iron. There must be another way in.",
            nextEvent = 12
        },
        [73] = {
            type = "branch",
            ifFlag = "grist_dead",
            onTrue = 78,
            onFalse = 74
        },
        [74] = {
            type = "dialogue",
            text = "You squeeze through the old flue into a furnace hall. It is pitch black. A light would help.",
            nextEvent = 75
        },
        [75] = {
            type = "dialogue",
            text = "A man in a yellow cap and a brass mask hammers a glowing bar. 'More! The key won't forge itself!'",
            nextEvent = 76
        },
        [76] = {
            type = "dialogue",
            text = "Grey miners work the bellows. Grist turns, hammer high. 'Visitor! Quota, quota!'",
            nextEvent = 185
        },
        [185] = {
            type = "combat",
            enemyId = 27,
            boss = true,
            onVictory = 77,
            onDefeat = "game_over",
            onFlee = 12
        },
        [77] = {
            type = "reward",
            setFlag = "grist_dead",
            exp = 20,
            text = "Grist falls with a clang. The miners drop the bellows and stare at you, then at the door.",
            nextEvent = 78
        },
        [78] = {
            type = "decision",
            question = "The smelter. The forges hiss in the dark.",
            options = {
                { text = "Search the foundry", nextEvent = 79, ifNotFlag = "foundry_done" },
                { text = "Deeper", nextEvent = 90 },
                { text = "Go back", nextEvent = 12 }
            }
        },
        [79] = {
            type = "check",
            stat = "dexterity",
            dc = 12,
            text = "You feel along the forge racks in the dark.",
            onPass = 80,
            onFail = 81
        },
        [80] = {
            type = "reward",
            setFlag = "foundry_done",
            items = {"Steel ingot", "Blackiron ingot"},
            exp = 25,
            text = "Under a rack, wrapped in cloth: a steel ingot and a bar of blackiron.",
            nextEvent = 78
        },
        [81] = {
            type = "reward",
            health = -4,
            text = "You grab a bar still hot. Maybe a lamp would help.",
            nextEvent = 78
        },

        -- ==================== CAVE-IN HALL ====================
        [90] = {
            type = "dialogue",
            text = "A long hall, half collapsed. The hammering you heard is louder here, and slower.",
            nextEvent = 91
        },
        [91] = {
            type = "dialogue",
            text = "Beyond the rubble, a faint warm light. Someone has kept a lamp lit here for a very long time.",
            nextEvent = 92
        },
        [92] = {
            type = "decision",
            question = "The rubble hall. Cold air from below.",
            options = {
                { text = "Cross the rubble", nextEvent = 93 },
                { text = "Explore", nextEvent = 186 },
                { text = "Go back", nextEvent = 78 }
            }
        },
        [186] = {
            type = "explore",
            text = "You pick through the fallen stone.",
            chance = 50,
            enemies = {
                { ids = {25}, weight = 3 },
                { ids = {25, 25}, weight = 2 }
            },
            finds = {
                { items = {"Blackiron ore"}, weight = 2, text = "Blackiron in the rubble." },
                { items = {"Health Potion"}, weight = 1, text = "A miner's flask under a slab." },
                { gold = 10, weight = 1, text = "A cracked purse." },
                { weight = 2, text = "Stone on stone." }
            },
            nextEvent = 92
        },
        [93] = {
            type = "check",
            stat = "agility",
            dc = 11,
            text = "You climb across the shifting slabs.",
            onPass = 94,
            onFail = 95
        },
        [95] = {
            type = "reward",
            health = -6,
            text = "A slab slides. You land hard, but you land on the far side.",
            nextEvent = 94
        },
        [94] = {
            type = "dialogue",
            text = "Beyond the last cave-in, a door of black iron. It is warm to the touch.",
            nextEvent = 96
        },
        [96] = {
            type = "decision",
            question = "A door of black iron, warm to the touch.",
            options = {
                { text = "Open the door", nextEvent = 110 },
                { text = "Go back", nextEvent = 92 }
            }
        },

        -- ==================== LAIR ====================
        [110] = {
            type = "dialogue",
            text = "The door opens on a rock tomb. A knight in a miner's apron sits there, a lamp at his belt.",
            nextEvent = 111
        },
        [111] = {
            type = "dialogue",
            text = "A seal of iron ash glows in his chest. 'Twelve,' he says. 'Twelve of us went down. Where are my eleven?'",
            nextEvent = 112
        },
        [112] = {
            type = "decision",
            question = "Sir Harrow does not look at you.",
            options = {
                { text = "Speak to him", nextEvent = 113 },
                { text = "Draw steel", nextEvent = 120 }
            }
        },
        [113] = {
            type = "branch",
            ifFlag = "miners_freed",
            onTrue = 114,
            onFalse = 118
        },
        [114] = {
            type = "dialogue",
            text = "'Your men live. Tobb, Maud, all of them. They are at the camp, breathing.'",
            nextEvent = 115
        },
        [115] = {
            type = "branch",
            ifFlag = "dunstan_done",
            onTrue = 116,
            onFalse = 117
        },
        [116] = {
            type = "dialogue",
            text = "You lay Dunstan's pick down. Harrow turns it over. 'He always cut it too thin.' He almost smiles.",
            nextEvent = 130
        },
        [117] = {
            type = "dialogue",
            text = "'Everyone says they live.' He lifts his pick. 'Prove it.'",
            nextEvent = 123
        },
        [118] = {
            type = "dialogue",
            text = "'You have nothing to say. Then you are another digger.' The lamp flares.",
            nextEvent = 120
        },
        [120] = {
            type = "dialogue",
            text = "Harrow rises. The ceiling shivers.",
            nextEvent = 122
        },
        [122] = {
            type = "combat",
            enemyId = 28,
            boss = "harrow",
            onVictory = 140,
            onDefeat = "game_over"
        },
        [123] = {
            type = "combat",
            enemyId = 29,
            boss = "harrow",
            onVictory = 140,
            onDefeat = "game_over"
        },
        [130] = {
            type = "reward",
            setFlag = "harrow_peace",
            exp = 100,
            text = "Harrow sets down the pick. The seal slides from his chest into your hand, warm as bread.",
            nextEvent = 141
        },
        [140] = {
            type = "dialogue",
            text = "Harrow sags onto the bench. The lamp gutters. A seal rolls from his chest into your hand.",
            nextEvent = 141
        },
        [141] = {
            type = "reward",
            setFlag = "harrow_seal",
            questDone = "The blackiron key",
            items = {"Harrow's seal"},
            text = "An iron seal, ash-grey and still warm.",
            nextEvent = 142
        },
        [142] = {
            type = "dialogue",
            text = "Mist rises from the bench: a knight with a lamp. 'Captain.' He salutes. 'Eleven came home. Good.'",
            nextEvent = 143
        },
        [143] = {
            type = "dialogue",
            reveal = "barrowfield",
            text = "He fades. On the wall, a fresh chalk line: 'Barrow Fields next. -V'",
            nextEvent = 144
        },
        [144] = {
            type = "dialogue",
            text = "Up in the camp the hammering has stopped. For the first time in months, miners see daylight.",
            nextEvent = 99
        },
        [99] = {
            type = "chapter_end",
            text = "Ironhollow is quiet. The trail of seals runs east, to the barrow fields.",
            nextChapter = 4,
            nextSubchapter = 0,
            startEvent = 0
        }
    }
}

-- Phase 1 lists all the chapter's events
do
    local ids = C1Chapters.CHAPTER_3.phases[1].events
    for id in pairs(C1Chapters.CHAPTER_3.events) do table.insert(ids, id) end
    table.sort(ids)
end

---------------------------------------------------------------------------
-- CHAPTER 4: "Gearford"  (CONTAINS SPOILERS: see also docs/WORLD.md)
--
-- Entered through chapter 3's chapter_end (99 -> startEvent 0): the road to the barrows
-- crosses the river at Gearford. Zoom map "city" (C1Map, sheet mapCity), background foundryBG, music
-- per place and for the boss (music.bosses.mourner) in C1Main.
-- Story: Gearford's clocks stopped at midnight. The clockmakers' guild hides,
-- under its hall, Vell's workshop (she was their master and they quietly pay her a debt). In the
-- workshop: her journal (the Great Mechanism, the seven seals turned over, her daughter Lisette) and
-- the brass Mourner, an automaton with Lisette's face. Vell leaves by barge for Saltmere.
--
-- Flags:
--   ford_arrived / ford_miner / toll_paid         ford (Ironhollow miner if miners_freed)
--   met_pell / met_corra / met_sluice / met_slag  first visits
--   nim_quest -> nim_saved -> nim_done            quest "The lost apprentice" (Pell, sluice)
--   slag_quest -> corra_done (+ corra_trust)      quest "Slag coal" (Corra, slag pits)
--   corra_trust                                   Corra forges up to +3 (dunstan_done, harrow_peace or the quest)
--   clock_quest / clock_look -> clock_fixed       quest "The Ford Clock" (gives the Winding key)
--   sallow_warn                                   Sallow warns of the trap (spared_sallow from ch. 2)
--   guild_in / guild_books / cellar_clear         guild (tinker's letter, back door or Coyle)
--   read_journal / mourner_peace / knows_vell     workshop and ending
--
-- Event graph (ids). [cond] = the option only shows if it holds.
-- FORD: 0 -> 1 -> 2 branch [miners_freed and no ford_miner: 4 gift] -> 3
--   3 {Into town [toll_paid]: 5 | Toll keeper [no toll_paid]: 7 | Scavenger: 6 shop}
--   7 -> 9 {Pay 10 gold: 160 -> 3 | Refuse: 161 -> combat 100 (2 dogs; flee: 3) -> 162 -> 3 | Back: 3}
--   5 {Copper Kettle: 10 | Forge Row: 20 | Ford Clock: 30 | Other streets: 8}
--   8 {The Sluice: 40 | Slag Pits: 50 | Guild Hall: 60 | Main streets: 5 | The Ford: 3}
-- INN: 10 branch [met_pell: 12 | 11 -> 12]  12 {Trade: 163 | Talk: 13 | Rest: 14 | Back: 5}
--   14 branch [blessed: 165 free | 15 {Pay 8 gold: 167}] -> 166 rest -> 12
--   13 {The clocks: 16 | The Guild: 17 | Your apprentice [no nim_done]: 18 branch [nim_saved: 170
--      reward | 19 branch [no nim_quest: 171 quest | 172 hint]] | Never mind: 12}
-- FORGE ROW: 20 branch [met_corra: 22 | 21 -> 23 branch [dunstan_done or (25) harrow_peace: 24 corra_trust] -> 22]
--   22 {Forge: 26 branch [corra_trust: 175 forge +3 | 174 forge +2] | Trade: 173 | Talk: 27 | Back: 5}
--   27 branch [corra_done: 178 | 176 branch [no slag_quest: 29 quest | 28 branch [3 Slag coal: 177 -> 168 | 179]]]
-- CLOCK: 30 branch [clock_fixed: 34 | 32 branch [clock_quest: 33 | 31 quest -> 33]]
--   33 {Fix the clock [3 Brass gear]: 35 branch [tinker_done: 36 INT 11 | 37 INT 13] {39 key | 150 -> 33}
--      | Look closer [no clock_look]: 38 | Back: 5};  34 {Listen: 151 | Back: 5}
-- SLUICE (cold): 40 branch [met_sluice | 41] -> 42 branch [spared_sallow and no sallow_warn: 44 -> 48] -> 43
--   43 {Search the grates [nim_quest, no nim_saved]: 45 -> combat 101 (2 leeches) -> 46 -> 47 -> 43
--      | Explore: 180 | Back stair [nim_saved]: 152 | Back: 8}
--   152 branch [guild_in: 66 | 153 branch [sallow_warn: 154 AGI 9 | 155 AGI 12] {156 | 157 -8 HP} -> 66]
-- SLAG PITS (heat): 50 branch [met_slag | 51] -> 52 {Dig for coal: 53 STR 10 {55 | 56 -> combat 102 -> 57}
--   | Explore: 181 | Foundry yard: 54 -> combat 103 (automaton) | Back: 8}
-- GUILD: 60 branch [guild_in: 66 | 61 {Show the letter [tinker_done]: 62 | Force the doors: 63 -> combat
--   104 (Coyle, boss) -> 64 | Back: 8}]
--   66 {Read the ledgers [no guild_books]: 67 INT 12 {69 | 65} | Cellar stair: 68 | Leave: 8}
--   68 branch [cellar_clear: 72 | 71 -> combat 105 (dog and sergeant) -> 70 (reveals workshop)] -> 72 {Go down: 80 | Go back: 66}
-- WORKSHOP (darkness, no way back): 80 -> 81 -> 82 {Read the journal [no read_journal]: 83 INT 10
--   {84 | 85} -> 86 -> 87 -> 82 | The far door: 88}
--   88 -> 89 -> 90 {Wind her down [Winding key]: 91 branch [read_journal: 92 -> 130 (peace) | 93 -> combat
--   106 (half)] | Draw steel: 94 -> combat 107 (full)};  combats -> 139 -> 140;  130 -> 140
--   140 -> 141 -> 142 (knows_vell, reveals saltmere) -> 143 branch [clock_fixed: 144 | 145] -> 99 end
--   (no chapter 5 yet: HandleChapterEnd writes "To be continued...")

C1Chapters.CHAPTER_4 = {
    id = 4,
    name = "Gearford",

    phases = {
        [1] = {
            name = "Gearford",
            background = "foundryBG",
            events = {}  -- filled in below with all the event ids
        }
    },

    -- Places of the "city" map (C1Map) -> events
    places = {
        ford = {0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 100, 160, 161, 162, 210},
        kettle = {10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 163, 165, 166, 167, 170, 171, 172, 200, 212},
        forgerow = {20, 21, 22, 23, 24, 25, 26, 27, 28, 29, 168, 173, 174, 175, 176, 177, 178, 179, 211},
        clocktower = {30, 31, 32, 33, 34, 35, 36, 37, 38, 39, 150, 151},
        sluice = {40, 41, 42, 43, 44, 45, 46, 47, 48, 101, 152, 153, 154, 155, 156, 157, 180},
        slagpits = {50, 51, 52, 53, 54, 55, 56, 57, 102, 103, 181},
        guildhall = {60, 61, 62, 63, 64, 65, 66, 67, 68, 69, 70, 71, 72, 104, 105, 213, 214},
        workshop = {80, 81, 82, 83, 84, 85, 86, 87, 88, 89, 90, 91, 92, 93, 94, 106, 107, 130, 139, 140, 141, 142, 143, 144, 145, 99},
    },

    -- Fast travel from the map: place -> entry event (the workshop has none)
    hubs = {
        ford = 3,
        kettle = 10,
        forgerow = 20,
        clocktower = 30,
        sluice = 40,
        slagpits = 50,
        guildhall = 60,
    },

    -- Zone hazards (Chapters.HAZARDS): heat in the slag pits (COOL: Frost charm or Welder's
    -- mask), cold in the sluice (WARM: Fur cloak) and darkness in the workshop (LIGHT: Lantern or
    -- Miner's helm; takes 3 off rolls)
    hazards = {
        slagpits = "heat",
        sluice = "cold",
        workshop = "dark",
    },

    -- Journal (A on the map). Hints <= 2 lines of 31
    quests = {
        {
            name = "The lost apprentice",
            start = "nim_quest",
            done = "nim_done",
            hints = {
                { ifFlag = "nim_saved", text = "Nim is safe. Tell Pell at the Copper Kettle.", place = "kettle" },
                { text = "Nim is lost in the icy sluice. Dress warm.", place = "sluice" }
            },
            doneText = "Nim is home, and Pell owes you."
        },
        {
            name = "Slag coal",
            start = "slag_quest",
            done = "corra_done",
            hints = {
                { ifItem = "Slag coal", ifCount = 3, text = "You have the coal. Take it to Corra.", place = "forgerow" },
                { text = "Dig 3 slag coal in the Slag Pits. A cold charm helps.", place = "slagpits" }
            },
            doneText = "Corra's forge burns for you."
        },
        {
            name = "The Ford Clock",
            start = "clock_quest",
            done = "clock_fixed",
            hints = {
                { ifItem = "Brass gear", ifCount = 3, text = "You have 3 gears. Fix the Ford Clock.", place = "clocktower" },
                { text = "The clock needs 3 brass gears. Automatons carry them.", place = "clocktower" }
            },
            doneText = "The Ford Clock ticks again."
        },
        {
            name = "The Guild's secret",
            start = "ford_arrived",
            done = "knows_vell",
            hints = {
                { ifFlag = "cellar_clear", text = "Go down to the workshop below the Guild Hall.", place = "workshop" },
                { ifFlag = "guild_in", text = "Something is hidden in the Guild cellar.", place = "guildhall" },
                { text = "Get into the Guild Hall: a letter, a back stair or force.", place = "guildhall" }
            },
            doneText = "You know who Vell is now."
        },
    },

    events = {
        -- Bounty board, Corra's gem setting, darts with Pell, the guild doors and the guild vault
        [210] = {
            type = "minigame",
            game = "bounty",
            board = "gearford",
            text = "Notices flap on the watch board by the ford.",
            nextEvent = 5
        },
        [211] = {
            type = "socket",
            npc = "corra",
            gold = 20,
            text = "Corra holds a gem to the forge light. 'I can set it. Twenty a stone.'",
            question = "Set a gem in what?",
            nextEvent = 22
        },
        [212] = {
            type = "minigame",
            game = "darts",
            npc = "pell",
            bet = 5,
            text = "Pell points at a battered board. 'Five a round. The house rarely misses.'",
            nextEvent = 12
        },
        [213] = {
            type = "minigame",
            game = "lockpick",
            level = 3,
            flag = "guild_in",
            okEvent = 66,
            title = "Brass doors",
            text = "While the warden looks away, you kneel at the brass lock.",
            nextEvent = 61
        },
        [214] = {
            type = "minigame",
            game = "lockpick",
            level = 3,
            flag = "chest_c4",
            loot = "guild_vault",
            title = "Guild vault",
            text = "Behind the ledgers, a small iron vault. Three locks in one.",
            nextEvent = 66
        },
        -- ==================== THE FORD (arrival, toll and scrapper) ====================
        [0] = {
            type = "dialogue",
            setFlag = "ford_arrived",
            text = "The road to the barrow fields crosses a wide river. On the far bank: Gearford, all chimneys.",
            nextEvent = 1
        },
        [1] = {
            type = "dialogue",
            text = "Every clock on every tower shows midnight. The forges still roar, but nobody rings the hour.",
            nextEvent = 2
        },
        [2] = {
            type = "branch",
            ifFlag = "miners_freed",
            ifNotFlag = "ford_miner",
            onTrue = 4,
            onFalse = 3
        },
        [4] = {
            type = "reward",
            setFlag = "ford_miner",
            items = {"Health Potion", "Health Potion"},
            text = "A miner from Ironhollow waves at you. 'You got Tobb out! Here, for the road.'",
            nextEvent = 3
        },
        [3] = {
            type = "decision",
            question = "The Ford. Carts queue at the bridge.",
            options = {
                { ifFlag = "toll_paid", text = "Into town", nextEvent = 5 },
                { ifNotFlag = "toll_paid", text = "Toll keeper", nextEvent = 7 },
                { text = "Scavenger", nextEvent = 6 }
            }
        },
        [6] = {
            type = "shop",
            npc = "scavenger",
            trader = "scavenger",
            text = "'You again! I follow the coin, and the coin follows you.'",
            nextEvent = 3
        },
        [7] = {
            type = "dialogue",
            text = "A Guild clerk in a blue coat blocks the bridge. 'Toll is ten coins. Guild rules.'",
            nextEvent = 9
        },
        [9] = {
            type = "decision",
            question = "'Ten coins, or turn back.'",
            options = {
                { ifGold = 10, text = "Pay 10 gold", nextEvent = 160 },
                { text = "Refuse", nextEvent = 161 },
                { text = "Back", nextEvent = 3 }
            }
        },
        [160] = {
            type = "reward",
            setFlag = "toll_paid",
            gold = -10,
            text = "The clerk bites the coin and lifts the bar. 'Welcome to Gearford.'",
            nextEvent = 3
        },
        [161] = {
            type = "dialogue",
            text = "'No coin?' The clerk whistles. Two brass hounds clank out of the gatehouse.",
            nextEvent = 100
        },
        [100] = {
            type = "combat",
            enemyIds = {30, 30},
            onVictory = 162,
            onDefeat = "game_over",
            onFlee = 3
        },
        [162] = {
            type = "reward",
            setFlag = "toll_paid",
            text = "The clerk drops his ledger and runs. The bar is up.",
            nextEvent = 3
        },
        [5] = {
            type = "decision",
            question = "Gearford's streets. Steam, soot and silent clocks.",
            options = {
                { text = "Copper Kettle", nextEvent = 10 },
                { text = "Forge Row", nextEvent = 20 },
                { text = "Ford Clock", nextEvent = 30 },
                { text = "Bounty board", nextEvent = 210 },
                { text = "Other streets", nextEvent = 8 }
            }
        },
        [8] = {
            type = "decision",
            question = "Back lanes and canals.",
            options = {
                { text = "The Sluice", nextEvent = 40 },
                { text = "Slag Pits", nextEvent = 50 },
                { text = "Guild Hall", nextEvent = 60 },
                { text = "Main streets", nextEvent = 5 },
                { text = "The Ford", nextEvent = 3 }
            }
        },

        -- ==================== THE COPPER KETTLE (Pell's inn: shop, bed and the apprentice's quest) ====================
        [10] = {
            type = "branch",
            ifFlag = "met_pell",
            onTrue = 12,
            onFalse = 11
        },
        [11] = {
            type = "dialogue",
            npc = "pell",
            setFlag = "met_pell",
            text = "A warm inn that smells of soup and oil. A thin man polishes mugs. 'Pell. Bed, food, gossip.'",
            nextEvent = 12
        },
        [12] = {
            type = "decision",
            npc = "pell",
            question = "The Copper Kettle.",
            options = {
                { text = "Trade", nextEvent = 163 },
                { text = "Talk", nextEvent = 13 },
                { text = "Rest", nextEvent = 14 },
                { text = "Play cards", nextEvent = 200 },
                { text = "Darts (5g)", ifGold = 5, nextEvent = 212 },
                { text = "Back", nextEvent = 5 }
            }
        },
        -- Card minigame (Higher or Lower): Pell is the bank with his gold
        [200] = {
            type = "minigame",
            game = "cards",
            npc = "pell",
            bet = 5,
            text = "Pell shuffles a worn deck. 'Higher or Lower. Five a hand.'",
            nextEvent = 12
        },
        [163] = {
            type = "shop",
            npc = "pell",
            trader = "pell",
            text = "'Hot soup, cold charms, warm cloaks. Pick.'",
            nextEvent = 12
        },
        [14] = {
            type = "branch",
            ifFlag = "blessed",
            onTrue = 165,
            onFalse = 15
        },
        [165] = {
            type = "reward",
            npc = "pell",
            text = "Pell sees the chapel mark on you. 'Blessed folk sleep free here.'",
            nextEvent = 166
        },
        [15] = {
            type = "decision",
            npc = "pell",
            question = "'A bed is eight coins.'",
            options = {
                { ifGold = 8, text = "Pay 8 gold", nextEvent = 167 },
                { text = "Never mind", nextEvent = 12 }
            }
        },
        [167] = {
            type = "reward",
            npc = "pell",
            gold = -8,
            text = "You pay eight coins. The sheets smell of soot and lavender.",
            nextEvent = 166
        },
        [166] = {
            type = "rest",
            npc = "pell",
            text = "You sleep under a stopped clock. Nobody wakes you at dawn.",
            nextEvent = 12
        },
        [13] = {
            type = "decision",
            npc = "pell",
            question = "'What do you want to know?'",
            options = {
                { text = "The clocks", nextEvent = 16 },
                { text = "The Guild", nextEvent = 17 },
                { ifNotFlag = "nim_done", text = "Your apprentice", nextEvent = 18 },
                { text = "Never mind", nextEvent = 12 }
            }
        },
        [16] = {
            type = "dialogue",
            npc = "pell",
            text = "'Stopped at midnight, all of them. The Guild says maintenance. Maintenance my eye.'",
            nextEvent = 13
        },
        [17] = {
            type = "dialogue",
            npc = "pell",
            text = "'The Clockmakers' Guild runs this town. Since the clocks died, they keep their doors shut.'",
            nextEvent = 13
        },
        [18] = {
            type = "branch",
            ifFlag = "nim_saved",
            onTrue = 170,
            onFalse = 19
        },
        [19] = {
            type = "branch",
            ifNotFlag = "nim_quest",
            onTrue = 171,
            onFalse = 172
        },
        [171] = {
            type = "dialogue",
            npc = "pell",
            setFlag = "nim_quest",
            questStart = "The lost apprentice",
            text = "'My boy Nim went down to the sluice for scrap. Three days ago. Please, find him.'",
            nextEvent = 13
        },
        [172] = {
            type = "dialogue",
            npc = "pell",
            text = "'Nim went down the sluice by the old canal. It's freezing there. Wear something warm.'",
            nextEvent = 13
        },
        [170] = {
            type = "reward",
            npc = "pell",
            setFlag = "nim_done",
            questDone = "The lost apprentice",
            items = {"Guild coat"},
            gold = 40,
            exp = 40,
            text = "Pell hugs Nim, then you. 'Take my old Guild coat. I was one of them, once.'",
            nextEvent = 13
        },

        -- ==================== FORGE ROW (master Corra: forge, shop and the coal quest) ====================
        [20] = {
            type = "branch",
            ifFlag = "met_corra",
            onTrue = 22,
            onFalse = 21
        },
        [21] = {
            type = "dialogue",
            npc = "corra",
            setFlag = "met_corra",
            text = "Hammers ring down a street of anvils. A tall woman in a leather apron looks up. 'Corra.'",
            nextEvent = 23
        },
        [23] = {
            type = "branch",
            ifFlag = "dunstan_done",
            onTrue = 24,
            onFalse = 25
        },
        [25] = {
            type = "branch",
            ifFlag = "harrow_peace",
            onTrue = 24,
            onFalse = 22
        },
        [24] = {
            type = "dialogue",
            npc = "corra",
            setFlag = "corra_trust",
            text = "'You smell of Ironhollow. Dunstan's friend?' She grins. 'Then I'll forge steel for you.'",
            nextEvent = 22
        },
        [22] = {
            type = "decision",
            npc = "corra",
            question = "Forge Row. Sparks fly.",
            options = {
                { text = "Forge", nextEvent = 26 },
                { text = "Trade", nextEvent = 173 },
                { text = "Talk", nextEvent = 27 },
                { text = "Set a gem", nextEvent = 211 },
                { text = "Back", nextEvent = 5 }
            }
        },
        [173] = {
            type = "shop",
            npc = "corra",
            trader = "corra",
            text = "'Good metal isn't cheap. Cheap metal isn't good.'",
            nextEvent = 22
        },
        [26] = {
            type = "branch",
            ifFlag = "corra_trust",
            onTrue = 175,
            onFalse = 174
        },
        [174] = {
            type = "forge",
            npc = "corra",
            text = "Corra heats the forge. 'Iron, I'll do. Steel needs trust.'",
            question = "'What needs work?'",
            maxLevel = 2,
            nextEvent = 22
        },
        [175] = {
            type = "forge",
            npc = "corra",
            text = "Corra blows the coals white. 'Anything, up to steel.'",
            question = "'What needs work?'",
            maxLevel = 3,
            nextEvent = 22
        },
        [27] = {
            type = "branch",
            ifFlag = "corra_done",
            onTrue = 178,
            onFalse = 176
        },
        [176] = {
            type = "branch",
            ifNotFlag = "slag_quest",
            onTrue = 29,
            onFalse = 28
        },
        [29] = {
            type = "dialogue",
            npc = "corra",
            setFlag = "slag_quest",
            questStart = "Slag coal",
            text = "'The Guild took my coal. Bring me 3 slag coal from the pits and I'll make it worth it.'",
            nextEvent = 22
        },
        [28] = {
            type = "branch",
            ifItem = "Slag coal",
            ifCount = 3,
            onTrue = 177,
            onFalse = 179
        },
        [177] = {
            type = "reward",
            npc = "corra",
            setFlag = "corra_done",
            questDone = "Slag coal",
            removeItems = {{"Slag coal", 3}},
            items = {"Welder's mask"},
            exp = 40,
            text = "Corra grins at the black lumps. 'Take my spare mask. It keeps the heat off.'",
            nextEvent = 168
        },
        [168] = {
            type = "dialogue",
            npc = "corra",
            setFlag = "corra_trust",
            text = "'And my forge is yours now: steel and all. Bring ingots.'",
            nextEvent = 22
        },
        [179] = {
            type = "dialogue",
            npc = "corra",
            text = "'Three lumps of slag coal, from the pits. Mind the heat: a cold charm helps.'",
            nextEvent = 22
        },
        [178] = {
            type = "dialogue",
            npc = "corra",
            text = "'The Guild bought my steel for years. Now they buy brass. Lots of it. For what?'",
            nextEvent = 22
        },

        -- ==================== FORD CLOCK (clock quest: 3 gears and an INT roll) ====================
        [30] = {
            type = "branch",
            ifFlag = "clock_fixed",
            onTrue = 34,
            onFalse = 32
        },
        [32] = {
            type = "branch",
            ifFlag = "clock_quest",
            onTrue = 33,
            onFalse = 31
        },
        [31] = {
            type = "dialogue",
            setFlag = "clock_quest",
            questStart = "The Ford Clock",
            text = "The great clock's door hangs open. Inside, a gap where three brass gears should be.",
            nextEvent = 33
        },
        [33] = {
            type = "decision",
            question = "The Ford Clock. Its hands point at midnight.",
            options = {
                { ifItem = "Brass gear", ifCount = 3, text = "Fix the clock", nextEvent = 35 },
                { ifNotFlag = "clock_look", text = "Look closer", nextEvent = 38 },
                { text = "Back", nextEvent = 5 }
            }
        },
        [38] = {
            type = "dialogue",
            setFlag = "clock_look",
            text = "Scratched on the casing: 'L. - wound by her mother.' The scratch is old, but careful.",
            nextEvent = 33
        },
        [35] = {
            type = "branch",
            ifFlag = "tinker_done",
            onTrue = 36,
            onFalse = 37
        },
        [36] = {
            type = "check",
            stat = "intelligence",
            dc = 11,
            text = "The tinker's tricks from Cogwick help. You fit the gears, tooth by tooth.",
            onPass = 39,
            onFail = 150
        },
        [37] = {
            type = "check",
            stat = "intelligence",
            dc = 13,
            text = "You fit the gears tooth by tooth, guessing at the order.",
            onPass = 39,
            onFail = 150
        },
        [39] = {
            type = "reward",
            setFlag = "clock_fixed",
            questDone = "The Ford Clock",
            removeItems = {{"Brass gear", 3}},
            items = {"Winding key"},
            exp = 50,
            text = "The clock coughs and ticks. From the casing, a small key falls free: a winding key.",
            nextEvent = 34
        },
        [150] = {
            type = "reward",
            health = -4,
            text = "A spring snaps back and bites your fingers. Try again.",
            nextEvent = 33
        },
        [34] = {
            type = "decision",
            question = "The Ford Clock ticks again.",
            options = {
                { text = "Listen", nextEvent = 151 },
                { text = "Back", nextEvent = 5 }
            }
        },
        [151] = {
            type = "dialogue",
            text = "Tick, tock. Down by the river, a dog stops howling. The town breathes easier.",
            nextEvent = 34
        },

        -- ==================== THE SLUICE (cold: the apprentice, explore and the guild's back door) ====================
        [40] = {
            type = "branch",
            ifFlag = "met_sluice",
            onTrue = 42,
            onFalse = 41
        },
        [41] = {
            type = "dialogue",
            setFlag = "met_sluice",
            text = "Stone steps lead under the town to the sluice gates. The water is black and icy.",
            nextEvent = 42
        },
        [42] = {
            type = "branch",
            ifFlag = "spared_sallow",
            ifNotFlag = "sallow_warn",
            onTrue = 44,
            onFalse = 43
        },
        [44] = {
            type = "dialogue",
            text = "A thin figure waits by a grate: Sallow, his mask in his hand. 'I owe you. Listen.'",
            nextEvent = 48
        },
        [48] = {
            type = "dialogue",
            setFlag = "sallow_warn",
            text = "'The Guild's back stair is trapped. Skip the third step.' He slips away into the dark.",
            nextEvent = 43
        },
        [43] = {
            type = "decision",
            question = "The Sluice. Your breath steams.",
            options = {
                { ifFlag = "nim_quest", ifNotFlag = "nim_saved", text = "Search the grates", nextEvent = 45 },
                { text = "Explore", nextEvent = 180 },
                { ifFlag = "nim_saved", text = "Back stair", nextEvent = 152 },
                { text = "Back", nextEvent = 8 }
            }
        },
        [45] = {
            type = "dialogue",
            text = "Behind a grate, a boy clings to a chain. Around him, the water writhes with leeches.",
            nextEvent = 101
        },
        [101] = {
            type = "combat",
            enemyIds = {34, 34},
            onVictory = 46,
            onDefeat = "game_over",
            onFlee = 43
        },
        [46] = {
            type = "reward",
            setFlag = "nim_saved",
            exp = 20,
            text = "You pull the boy out. 'I'm Nim! The Guild has a back stair down here. Look!'",
            nextEvent = 47
        },
        [47] = {
            type = "dialogue",
            text = "Nim points at a rusted hatch. 'It goes up to the Guild cellar. Tell Pell I'm fine!'",
            nextEvent = 43
        },
        [152] = {
            type = "branch",
            ifFlag = "guild_in",
            onTrue = 66,
            onFalse = 153
        },
        [153] = {
            type = "branch",
            ifFlag = "sallow_warn",
            onTrue = 154,
            onFalse = 155
        },
        [154] = {
            type = "check",
            stat = "agility",
            dc = 9,
            text = "You climb the stair, skipping the third step as Sallow said.",
            onPass = 156,
            onFail = 157
        },
        [155] = {
            type = "check",
            stat = "agility",
            dc = 12,
            text = "You climb the narrow stair to the hatch in the dark.",
            onPass = 156,
            onFail = 157
        },
        [156] = {
            type = "reward",
            setFlag = "guild_in",
            text = "You lift the hatch quietly. You are inside the Guild Hall.",
            nextEvent = 66
        },
        [157] = {
            type = "reward",
            setFlag = "guild_in",
            health = -8,
            text = "A step gives way. Spikes graze your leg. You haul yourself into the Guild Hall.",
            nextEvent = 66
        },
        [180] = {
            type = "explore",
            chance = 45,
            text = "You wade through the icy channels.",
            enemies = {
                { ids = {34}, weight = 3 },
                { ids = {34, 34}, weight = 1 }
            },
            finds = {
                { items = {"Red herb"}, text = "A red herb on a mossy ledge.", weight = 2 },
                { items = {"Iron ore"}, text = "Scrap iron, washed down from the forges.", weight = 2 },
                { items = {"Fish"}, text = "A fish, stunned in a sluice gate.", weight = 1 },
                { gold = 7, text = "Coins glint in the silt.", weight = 1 },
                { text = "Cold water and rust. Nothing else.", weight = 2 }
            },
            nextEvent = 43
        },

        -- ==================== SLAG PITS (heat: slag coal, explore and the foundry yard) ====================
        [50] = {
            type = "branch",
            ifFlag = "met_slag",
            onTrue = 52,
            onFalse = 51
        },
        [51] = {
            type = "dialogue",
            setFlag = "met_slag",
            text = "Beyond the forges, heaps of glowing slag smoke under a red sky. The air burns your throat.",
            nextEvent = 52
        },
        [52] = {
            type = "decision",
            question = "The Slag Pits. The heat is fierce.",
            options = {
                { text = "Dig for coal", nextEvent = 53 },
                { text = "Explore", nextEvent = 181 },
                { text = "Foundry yard", nextEvent = 54 },
                { text = "Back", nextEvent = 8 }
            }
        },
        [53] = {
            type = "check",
            stat = "strength",
            dc = 10,
            text = "You rake the hot slag for black, glassy lumps.",
            onPass = 55,
            onFail = 56
        },
        [55] = {
            type = "reward",
            items = {"Slag coal"},
            hunger = -3,
            text = "A lump of slag coal, still warm.",
            nextEvent = 52
        },
        [56] = {
            type = "dialogue",
            text = "The slag shifts. Something with a molten back crawls out.",
            nextEvent = 102
        },
        [102] = {
            type = "combat",
            enemyIds = {33},
            onVictory = 57,
            onDefeat = "game_over",
            onFlee = 52
        },
        [57] = {
            type = "reward",
            items = {"Slag coal"},
            text = "Under the crawler's nest: a lump of slag coal.",
            nextEvent = 52
        },
        [54] = {
            type = "dialogue",
            text = "In the foundry yard, a broken automaton twitches awake and turns its furnace eye on you.",
            nextEvent = 103
        },
        [103] = {
            type = "combat",
            enemyIds = {35},
            onVictory = 52,
            onDefeat = "game_over",
            onFlee = 52
        },
        [181] = {
            type = "explore",
            chance = 50,
            text = "You pick through the smoking heaps.",
            enemies = {
                { ids = {33}, weight = 3 },
                { ids = {35}, weight = 1 },
                { ids = {33, 33}, weight = 1 }
            },
            finds = {
                { items = {"Slag coal"}, text = "A lump of slag coal.", weight = 2 },
                { items = {"Copper ore"}, text = "Copper, spilled from a cart.", weight = 2 },
                { items = {"Iron ore"}, text = "A chunk of iron ore.", weight = 1 },
                { gold = 6, text = "A smith's lost coins, half melted.", weight = 1 },
                { text = "Ash and hot glass. Nothing useful.", weight = 2 }
            },
            nextEvent = 52
        },

        -- ==================== GUILD HALL (three ways in: tinker's letter, back door or the warden) ====================
        [60] = {
            type = "branch",
            ifFlag = "guild_in",
            onTrue = 66,
            onFalse = 61
        },
        [61] = {
            type = "decision",
            question = "The Guild Hall. Brass doors, and a warden.",
            options = {
                { ifFlag = "tinker_done", text = "Show the letter", nextEvent = 62 },
                { text = "Force the doors", nextEvent = 63 },
                { text = "Pick the lock", nextEvent = 213 },
                { text = "Back", nextEvent = 8 }
            }
        },
        [62] = {
            type = "reward",
            setFlag = "guild_in",
            text = "Warden Coyle reads the tinker's letter and frowns. 'A member's guest. Go in. Quietly.'",
            nextEvent = 66
        },
        [63] = {
            type = "dialogue",
            text = "Warden Coyle raises his mace. 'No one enters the Hall. Guild orders.'",
            nextEvent = 104
        },
        [104] = {
            type = "combat",
            enemyId = 36,
            boss = true,
            onVictory = 64,
            onDefeat = "game_over"
        },
        [64] = {
            type = "reward",
            setFlag = "guild_in",
            text = "Coyle drops his keys and limps off down the street. The brass doors swing open.",
            nextEvent = 66
        },
        [66] = {
            type = "decision",
            question = "Inside the Guild Hall. Ledgers and dust.",
            options = {
                { ifNotFlag = "guild_books", text = "Read the ledgers", nextEvent = 67 },
                { text = "Cellar stair", nextEvent = 68 },
                { text = "Guild vault", ifNotFlag = "chest_c4", nextEvent = 214 },
                { text = "Leave", nextEvent = 8 }
            }
        },
        [67] = {
            type = "check",
            stat = "intelligence",
            dc = 12,
            text = "Rows of ledgers. You look for the month the clocks stopped.",
            onPass = 69,
            onFail = 65
        },
        [69] = {
            type = "reward",
            setFlag = "guild_books",
            exp = 25,
            text = "Payments to 'V.', every month for years. A note: 'Our master's debt. Pay, and stay silent.'",
            nextEvent = 66
        },
        [65] = {
            type = "dialogue",
            text = "The numbers swim before your eyes. You learn nothing.",
            nextEvent = 66
        },
        [68] = {
            type = "branch",
            ifFlag = "cellar_clear",
            onTrue = 72,
            onFalse = 71
        },
        [71] = {
            type = "dialogue",
            text = "In the cellar, a sergeant guards an iron door. A brass hound growls at his side.",
            nextEvent = 105
        },
        [105] = {
            type = "combat",
            enemyIds = {30, 32},
            onVictory = 70,
            onDefeat = "game_over",
            onFlee = 66
        },
        [70] = {
            type = "reward",
            setFlag = "cellar_clear",
            reveal = "workshop",
            text = "Behind the iron door, stairs lead down into the dark. A sign: WORKSHOP. KEEP OUT.",
            nextEvent = 72
        },
        [72] = {
            type = "decision",
            question = "The workshop stair. There is no coming back.",
            options = {
                { text = "Go down", nextEvent = 80 },
                { text = "Go back", nextEvent = 66 }
            }
        },

        -- ==================== VELL'S WORKSHOP (darkness, no way back: journal, the Mourner and the ending) ====================
        [80] = {
            type = "dialogue",
            text = "Dark rooms full of gears, springs and half-built hands. Something ticks, very softly.",
            nextEvent = 81
        },
        [81] = {
            type = "dialogue",
            text = "On a workbench lies a thick journal, its cover stamped with a lion and a gear.",
            nextEvent = 82
        },
        [82] = {
            type = "decision",
            question = "Vell's workshop.",
            options = {
                { ifNotFlag = "read_journal", text = "Read the journal", nextEvent = 83 },
                { text = "The far door", nextEvent = 88 }
            }
        },
        [83] = {
            type = "check",
            stat = "intelligence",
            dc = 10,
            text = "You squint at small, careful handwriting.",
            onPass = 84,
            onFail = 85
        },
        [84] = {
            type = "reward",
            setFlag = "read_journal",
            exp = 30,
            text = "'The Great Mechanism keeps the dead asleep. Seven seals wind it. Wound backward...'",
            nextEvent = 86
        },
        [85] = {
            type = "reward",
            setFlag = "read_journal",
            text = "Too dark to read much. One line is underlined: 'Seven seals, wound backward.'",
            nextEvent = 86
        },
        [86] = {
            type = "dialogue",
            text = "Every page is signed Vell, and every page says: 'For Lisette.'",
            nextEvent = 87
        },
        [87] = {
            type = "dialogue",
            text = "The last page is a sketch: a girl's face, drawn again and again, in brass.",
            nextEvent = 82
        },
        [88] = {
            type = "dialogue",
            text = "Behind the far door a music box plays. A brass girl in a mourning veil turns to you.",
            nextEvent = 89
        },
        [89] = {
            type = "dialogue",
            text = "'Mother?' it asks, in a voice of springs. 'No. You are not Mother.' Its hands rise.",
            nextEvent = 90
        },
        [90] = {
            type = "decision",
            question = "The Brass Mourner.",
            options = {
                { ifItem = "Winding key", text = "Wind her down", nextEvent = 91 },
                { text = "Draw steel", nextEvent = 94 }
            }
        },
        [91] = {
            type = "branch",
            ifFlag = "read_journal",
            onTrue = 92,
            onFalse = 93
        },
        [92] = {
            type = "dialogue",
            text = "'Lisette,' you say, and turn the key in her back. She hums. Slower. Slower.",
            nextEvent = 130
        },
        [130] = {
            type = "reward",
            setFlag = "mourner_peace",
            items = {"Brass locket"},
            exp = 120,
            text = "She sits, still as a doll. A locket drops from her hands: inside, a girl's portrait.",
            nextEvent = 140
        },
        [93] = {
            type = "dialogue",
            text = "You turn the key. She staggers, but you don't know the words to calm her.",
            nextEvent = 106
        },
        [106] = {
            type = "combat",
            enemyId = 38,
            boss = "mourner",
            onVictory = 139,
            onDefeat = "game_over"
        },
        [94] = {
            type = "dialogue",
            text = "'Then sleep, like the others.' Her bell-head begins to ring.",
            nextEvent = 107
        },
        [107] = {
            type = "combat",
            enemyId = 37,
            boss = "mourner",
            onVictory = 139,
            onDefeat = "game_over"
        },
        [139] = {
            type = "dialogue",
            text = "The Mourner falls in a shower of springs. The music box winds down and stops.",
            nextEvent = 140
        },
        [140] = {
            type = "dialogue",
            text = "Behind her, a hatch opens on the river. Cold air, and the creak of a barge.",
            nextEvent = 141
        },
        [141] = {
            type = "dialogue",
            text = "On the barge, by a pile of seals, stands the hooded woman from the Cogwick tavern.",
            nextEvent = 142
        },
        [142] = {
            type = "dialogue",
            setFlag = "knows_vell",
            questDone = "The Guild's secret",
            reveal = "saltmere",
            text = "'Vell,' you say. She bows. 'Saltmere's clock is next, Captain.' The barge slides away.",
            nextEvent = 143
        },
        [143] = {
            type = "branch",
            ifFlag = "clock_fixed",
            onTrue = 144,
            onFalse = 145
        },
        [144] = {
            type = "dialogue",
            text = "Up in the town, the Ford Clock strikes one. Vell looks back, just once, then is gone.",
            nextEvent = 99
        },
        [145] = {
            type = "dialogue",
            text = "Up in the town, the clocks stay silent. The barge vanishes into the river mist.",
            nextEvent = 99
        },
        [99] = {
            type = "chapter_end",
            text = "Gearford's secret is out. The seals sail south, toward Saltmere.",
            nextChapter = 5,
            nextSubchapter = 0,
            startEvent = 0
        }
    }
}

-- Phase 1 lists all the chapter's events
do
    local ids = C1Chapters.CHAPTER_4.phases[1].events
    for id in pairs(C1Chapters.CHAPTER_4.events) do table.insert(ids, id) end
    table.sort(ids)
end

---------------------------------------------------------------------------
-- CHAPTER 5: "Saltmere"  (CONTAINS SPOILERS: see also docs/WORLD.md)
--
-- Entered through chapter 4's chapter_end (99 -> startEvent 0): Vell went downriver, to
-- Saltmere. Zoom map "harbor" (C1Map, sheet mapCity col 1), background harborBG, music per place and
-- for the boss (music.bosses.marrow) in C1Main.
-- Story: the harbour's tide clock stopped at midnight. The Unstrung stole the seal
-- of admiral Marrow, of the Order, buried under the clock; Marrow woke drowned and furious and
-- took over the Grey Gull, Krell's smuggling ship that carries Vell's seals north.
-- Vell already left on a fast ship with five seals; two are left on the Gull.
--
-- Flags:
--   salt_arrived                                  arrival (starts "The Grey Gull")
--   met_nessa / met_docks / met_brann / met_hobb / met_clock / met_flats / met_light / met_caves
--   tam_quest -> tam_saved -> tam_done            quest "Nessa's brother" (caves; chain_found)
--   crab_quest -> brann_done (+ brann_trust)      quest "Crab shells" (Brann, salt flats)
--   brann_trust                                   Brann forges up to +3 (corra_trust from ch. 4 or the quest)
--   light_quest -> lamp_clear -> lighthouse_lit   quest "The dark lighthouse" (reveals ship; Hobb rows)
--   knows_marrow                                  Marrow's story (the clock's plaque or Hobb)
--   bell_taken                                    the Tide bell from the clock's crypt
--   flats_shack                                   the salt flats shack (oil)
--   krell_down / board_pier / board_boat / board_chain   how you board the Gull
--   hold_done / marrow_peace / seals_saved        the ship and the ending
--
-- Event graph (ids). [cond] = the option only shows if it holds.
-- GATE: 0 -> 1 -> 2 -> 7 -> 3 {Harbor streets: 5 | Scavenger: 6 shop}
--   5 {Drowned Anchor: 10 | Tide Clock: 30 | The Docks: 20 | Salt Flats: 40 | Salt Gate: 3}
-- INN: 10 branch [met_nessa: 12 | 11 -> 12]  12 {Trade: 160 | Talk: 13 | Rest: 14 | Back: 5}
--   13 {The smugglers: 16 | Your brother [no tam_done]: 17 branch [tam_saved: 170 reward |
--      18 branch [tam_quest: 172 hint | 171 quest]] | Never mind: 12}
--   14 branch [blessed: 165 free | 15 {Pay 10 gold: 167}] -> 166 rest -> 12
-- DOCKS: 20 branch [met_docks: 22 | 21 -> 22]
--   22 {Brann's yard: 23 | Old Hobb: 24 | Smugglers' pier: 25 | Lighthouse: 50 | Sea caves: 60 | Town: 5}
--   23 branch [met_brann: 27 | 26 -> 141 branch [corra_trust: 142 brann_trust] -> 27]
--   27 {Forge: 28 branch [brann_trust: 164 forge +3 | 163 forge +2] | Trade: 162 | Talk: 29 | Back: 22}
--   29 branch [brann_done: 143 | 144 branch [crab_quest: 145 branch [3 Crab shell: 147 -> 149 | 148] | 146 quest]]
--   24 branch [met_hobb: 151 | 150 -> 151]
--   151 {Row me out [lighthouse_lit]: 152 branch [tam_saved: 156 | 157 {Pay 50 gold: 158 | Not now: 151}]
--        -> SHIP 70 | The lighthouse [no lighthouse_lit]: 153 | The Grey Gull: 154
--        | Captain Marrow [no knows_marrow]: 155 branch [tam_saved: 159 knows_marrow | 140] | Back: 22}
--   25 branch [krell_down: 193 | 191 -> 192 {Fight: combat 103 (Krell, boss; flee: 22) -> 194 | Back: 22}]
--   193 {Row out: 195 -> SHIP 70 | Back: 22}
-- CLOCK: 30 branch [met_clock: 32 | 31 -> 32]
--   32 {Read the plaque [no knows_marrow]: 33 branch [clock_fixed: 35 INT 10 | 36 INT 12] {37 -> 39 | 38}
--      | Crypt stair [no bell_taken]: 34 -> combat 104 (2 drowned; flee: 32) -> 120 Tide bell | Back: 5}
-- SALT FLATS (heat): 40 branch [met_flats: 42 | 41 -> 42]
--   42 {Hunt crabs [crab_quest]: 43 -> combat 101 (flee: 42) -> 45 | Salt shacks [no flats_shack]: 44
--      | Explore: 180 | Back: 5}
-- LIGHTHOUSE (darkness): 50 branch [lighthouse_lit: 58 | 51 branch [met_light: 52 | 53 -> 55 -> 52]]
--   52 {Climb the stairs: 56 branch [lamp_clear: 57 | 59 -> combat 105 (flee: 52) -> 121 -> 57] | Back: 20}
--   57 {Pour the oil [2 Lamp oil]: 122 -> 123 (reveals ship) -> 58 | Back down: 52}
--   58 {Look out: 124 -> 58 | Back: 20}
-- CAVES (cold): 60 branch [met_caves: 62 | 61 -> 62]
--   62 {Go deeper [no tam_saved]: 63 -> combat 106 (flee: 62) -> 64 -> 65 -> 68 -> 62
--      | Climb the chain [chain_found]: 66 AGI 12 {67 -> SHIP 70 | 69 -10 HP -> 62} | Explore: 181 | Back: 20}
-- SHIP (no way back): 70 (reveals ship) -> 71 branch [board_pier: 72 -> combat 107 | 73]
--   73 {The hold [no hold_done]: 74 branch [board_pier: 77 | 75 DEX 11 {77 | 76 -> combat 108 -> 77}]
--      -> 78 -> 73 | Captain's cabin: 80}
--   80 -> 81 -> 82 -> 83 {Ring the Tide bell [Tide bell]: 84 branch [knows_marrow: 85 -> 130 (peace)
--      | 86 -> combat 109 (half)] | Draw steel: 87 -> combat 110 (full)};  combats -> 89
--   89 / 130 -> 90 (seals_saved) -> 91 branch [hold_done: 92 | 93 -> 92] -> 95 branch [marrow_peace: 96 | 97]
--   -> 98 branch [tam_saved: 88 | 79] -> 99 end (no chapter 6 yet: "To be continued...")

C1Chapters.CHAPTER_5 = {
    id = 5,
    name = "Saltmere",

    phases = {
        [1] = {
            name = "Saltmere",
            background = "harborBG",
            events = {}  -- filled in below with all the event ids
        }
    },

    -- Places of the "harbor" map (C1Map) -> events
    places = {
        saltgate = {0, 1, 2, 3, 5, 6, 7, 210},
        anchor = {10, 11, 12, 13, 14, 15, 16, 17, 18, 160, 165, 166, 167, 170, 171, 172, 200, 212},
        docks = {20, 21, 22, 23, 24, 25, 26, 27, 28, 29, 103, 140, 141, 142, 143, 144, 145, 146, 147, 148, 149, 150, 151, 152, 153, 154, 155, 156, 157, 158, 159, 162, 163, 164, 191, 192, 193, 194, 195, 196, 197, 198, 211, 213},
        tideclock = {30, 31, 32, 33, 34, 35, 36, 37, 38, 39, 104, 120},
        saltflats = {40, 41, 42, 43, 44, 45, 101, 180},
        lighthouse = {50, 51, 52, 53, 55, 56, 57, 58, 59, 105, 121, 122, 123, 124},
        caves = {60, 61, 62, 63, 64, 65, 66, 67, 68, 69, 106, 181, 214},
        ship = {70, 71, 72, 73, 74, 75, 76, 77, 78, 79, 80, 81, 82, 83, 84, 85, 86, 87, 88, 89, 90, 91, 92, 93, 95, 96, 97, 98, 107, 108, 109, 110, 130, 99},
    },

    -- Fast travel from the map: place -> entry event (the ship has none)
    hubs = {
        saltgate = 3,
        anchor = 10,
        docks = 20,
        tideclock = 30,
        saltflats = 40,
        lighthouse = 50,
        caves = 60,
    },

    -- Zone hazards (Chapters.HAZARDS): heat in the salt flats (COOL), darkness in the lighthouse
    -- (LIGHT) and cold in the caves (WARM; Nessa sells the Fur cloak)
    hazards = {
        saltflats = "heat",
        lighthouse = "dark",
        caves = "cold",
    },

    -- Journal (A on the map). Hints <= 2 lines of 31
    quests = {
        {
            name = "Hobb's tally",
            start = "hobb_rod",
            done = "tally_done",
            hints = {
                { ifFlag = "fish_all_docks", text = "Your tally is full. Show it to old Hobb.", place = "docks" },
                { text = "Catch every kind of fish off the Saltmere docks.", place = "docks" }
            },
            doneText = "Hobb paid you in pearls."
        },
        {
            name = "Nessa's brother",
            start = "tam_quest",
            done = "tam_done",
            hints = {
                { ifFlag = "tam_saved", text = "Tam is safe. Tell Nessa at the Drowned Anchor.", place = "anchor" },
                { text = "Tam is held in the icy sea caves. Dress warm.", place = "caves" }
            },
            doneText = "Tam is home with his sister."
        },
        {
            name = "Crab shells",
            start = "crab_quest",
            done = "brann_done",
            hints = {
                { ifItem = "Crab shell", ifCount = 3, text = "You have 3 shells. Take them to Brann.", place = "docks" },
                { text = "Hunt salt crabs on the Salt Flats. Keep cool.", place = "saltflats" }
            },
            doneText = "Brann made you crab mail."
        },
        {
            name = "The dark lighthouse",
            start = "light_quest",
            done = "lighthouse_lit",
            hints = {
                { ifItem = "Lamp oil", ifCount = 2, text = "You have the oil. Climb to the lamp room.", place = "lighthouse" },
                { text = "The lamp needs 2 lamp oil. Nessa sells it.", place = "anchor" }
            },
            doneText = "The light sweeps the bay again."
        },
        {
            name = "The Grey Gull",
            start = "salt_arrived",
            done = "seals_saved",
            hints = {
                { ifFlag = "lighthouse_lit", text = "Hobb will row you to the Gull now.", place = "docks" },
                { ifFlag = "chain_found", text = "Climb the anchor chain in the sea caves.", place = "caves" },
                { text = "Board the Gull: Krell's pier, a boat or a chain.", place = "docks" }
            },
            doneText = "Two seals saved from the Gull."
        },
    },

    events = {
        -- Bounty board, Brann's gem setting, Twenty-One with Nessa, Hobb's tally and the cave chest
        [210] = {
            type = "minigame",
            game = "bounty",
            board = "saltmere",
            text = "The harbor guard pins fresh notices to the gate post.",
            nextEvent = 5
        },
        [211] = {
            type = "socket",
            npc = "brann",
            gold = 25,
            text = "Brann squints at your gear. 'I set stones in hulls for luck. Blades too. Twenty-five.'",
            question = "Set a gem in what?",
            nextEvent = 27
        },
        [212] = {
            type = "minigame",
            game = "twentyone",
            npc = "nessa",
            bet = 10,
            text = "Nessa deals two cards. 'Twenty-One. Ten a hand. Don't go over.'",
            nextEvent = 12
        },
        [213] = {
            type = "reward",
            npc = "hobb",
            setFlag = "tally_done",
            questDone = "Hobb's tally",
            gold = 80,
            exp = 40,
            items = {"Sea pearl"},
            text = "Hobb reads your tally and laughs. 'Every one! Here, a pearl I fished out in my day.'",
            nextEvent = 151
        },
        [214] = {
            type = "minigame",
            game = "lockpick",
            level = 3,
            flag = "chest_c5",
            loot = "wreck_chest",
            title = "Smugglers' chest",
            text = "A tarred chest wedged in the rocks. The smugglers' mark is on the lid.",
            nextEvent = 62
        },
        -- ==================== SALT GATE (arrival and scrapper) ====================
        [0] = {
            type = "dialogue",
            setFlag = "salt_arrived",
            text = "The river ends at the sea. Saltmere: white salt hills, grey docks, gulls.",
            nextEvent = 1
        },
        [1] = {
            type = "dialogue",
            text = "The Tide Clock on the sea wall shows midnight. Its bell is gone. The boats stay tied up.",
            nextEvent = 2
        },
        [2] = {
            type = "dialogue",
            text = "Vell's barge lies empty at the quay. Fresh crate marks lead to the water.",
            nextEvent = 7
        },
        [7] = {
            type = "dialogue",
            text = "A gate warden: 'Smugglers rule the night. Their ship, the Grey Gull, hides in the fog.'",
            nextEvent = 3
        },
        [3] = {
            type = "decision",
            question = "Salt Gate. Carts of salt roll in.",
            options = {
                { text = "Harbor streets", nextEvent = 5 },
                { text = "Scavenger", nextEvent = 6 }
            }
        },
        [6] = {
            type = "shop",
            npc = "scavenger",
            trader = "scavenger",
            text = "'Salt and seals, eh? I go where the story goes.'",
            nextEvent = 3
        },
        [5] = {
            type = "decision",
            question = "Saltmere harbor. Fog, gulls and fish.",
            options = {
                { text = "Drowned Anchor", nextEvent = 10 },
                { text = "Tide Clock", nextEvent = 30 },
                { text = "The Docks", nextEvent = 20 },
                { text = "Salt Flats", nextEvent = 40 },
                { text = "Bounty board", nextEvent = 210 },
                { text = "Salt Gate", nextEvent = 3 }
            }
        },

        -- ==================== THE DROWNED ANCHOR (Nessa's inn: shop, bed and Tam's quest) ====================
        [10] = {
            type = "branch",
            ifFlag = "met_nessa",
            onTrue = 12,
            onFalse = 11
        },
        [11] = {
            type = "dialogue",
            npc = "nessa",
            setFlag = "met_nessa",
            text = "An inn hung with nets. A red-haired woman wipes the bar. 'Nessa. You look like you need soup.'",
            nextEvent = 12
        },
        [12] = {
            type = "decision",
            npc = "nessa",
            question = "The Drowned Anchor.",
            options = {
                { text = "Trade", nextEvent = 160 },
                { text = "Talk", nextEvent = 13 },
                { text = "Rest", nextEvent = 14 },
                { text = "Play cards", nextEvent = 200 },
                { text = "Twenty-One (10g)", ifGold = 10, nextEvent = 212 },
                { text = "Back", nextEvent = 5 }
            }
        },
        -- Card minigame (Higher or Lower): Nessa is the bank with her gold
        [200] = {
            type = "minigame",
            game = "cards",
            npc = "nessa",
            bet = 10,
            text = "Nessa cuts the deck. 'Sailors' game. Ten a hand.'",
            nextEvent = 12
        },
        [160] = {
            type = "shop",
            npc = "nessa",
            trader = "nessa",
            text = "'Fish, oil, potions. Pay in coin, not stories.'",
            nextEvent = 12
        },
        [13] = {
            type = "decision",
            npc = "nessa",
            question = "'What's on your mind?'",
            options = {
                { text = "The smugglers", nextEvent = 16 },
                { ifNotFlag = "tam_done", text = "Your brother", nextEvent = 17 },
                { text = "Never mind", nextEvent = 12 }
            }
        },
        [16] = {
            type = "dialogue",
            npc = "nessa",
            text = "'Krell's crew ships crates north for a hooded woman. Ask my father, Hobb, on the docks.'",
            nextEvent = 13
        },
        [17] = {
            type = "branch",
            ifFlag = "tam_saved",
            onTrue = 170,
            onFalse = 18
        },
        [170] = {
            type = "reward",
            npc = "nessa",
            setFlag = "tam_done",
            questDone = "Nessa's brother",
            items = {"Sapphire necklace"},
            gold = 60,
            exp = 60,
            text = "Nessa hugs Tam, then you. 'Mother's necklace. Take it. I insist.'",
            nextEvent = 13
        },
        [18] = {
            type = "branch",
            ifFlag = "tam_quest",
            onTrue = 172,
            onFalse = 171
        },
        [171] = {
            type = "dialogue",
            npc = "nessa",
            setFlag = "tam_quest",
            text = "'My brother Tam spied on their ship. They dragged him to the sea caves. Please, find him.'",
            nextEvent = 13
        },
        [172] = {
            type = "dialogue",
            npc = "nessa",
            text = "'Tam is somewhere in the sea caves. Dress warm, the spray freezes.'",
            nextEvent = 13
        },
        [14] = {
            type = "branch",
            ifFlag = "blessed",
            onTrue = 165,
            onFalse = 15
        },
        [165] = {
            type = "reward",
            npc = "nessa",
            text = "Nessa sees the chapel mark on you. 'Blessed folk sleep free. Mother's rule.'",
            nextEvent = 166
        },
        [15] = {
            type = "decision",
            npc = "nessa",
            question = "'A bed is ten coins.'",
            options = {
                { ifGold = 10, text = "Pay 10 gold", nextEvent = 167 },
                { text = "Never mind", nextEvent = 12 }
            }
        },
        [167] = {
            type = "reward",
            npc = "nessa",
            gold = -10,
            text = "You pay ten coins. The room smells of salt and tar.",
            nextEvent = 166
        },
        [166] = {
            type = "rest",
            npc = "nessa",
            text = "Waves slap the pilings all night. You sleep like a drowned man.",
            nextEvent = 12
        },

        -- ==================== THE DOCKS (Brann, Hobb and Krell's pier) ====================
        [20] = {
            type = "branch",
            ifFlag = "met_docks",
            onTrue = 22,
            onFalse = 21
        },
        [21] = {
            type = "dialogue",
            setFlag = "met_docks",
            text = "Grey docks over black water. Out in the fog, a lantern bobs: the Grey Gull.",
            nextEvent = 22
        },
        [22] = {
            type = "decision",
            question = "The Docks. Ropes creak.",
            options = {
                { text = "Brann's yard", nextEvent = 23 },
                { text = "Old Hobb", nextEvent = 24 },
                { text = "Smugglers' pier", nextEvent = 25 },
                { text = "Lighthouse", nextEvent = 50 },
                { text = "Sea caves", nextEvent = 60 },
                { text = "Go fishing", nextEvent = 196 },
                { text = "Town", nextEvent = 5 }
            }
        },
        -- Fishing: the first time, Hobb lends the rod and explains; after that, straight to the minigame
        [196] = {
            type = "branch",
            ifItem = "Fishing rod",
            onTrue = 198,
            onFalse = 197
        },
        [197] = {
            type = "reward",
            npc = "hobb",
            setFlag = "hobb_rod",
            items = {"Fishing rod"},
            text = "Hobb hands you an old rod. 'Catch one of each kind off this pier. I'll pay.'",
            nextEvent = 198
        },
        [198] = {
            type = "minigame",
            game = "fishing",
            spot = "docks",
            casts = 3,
            text = "You cast from the end of the pier.",
            nextEvent = 22
        },
        -- Brann: forge (+2, or +3 with brann_trust), shop and the shells quest
        [23] = {
            type = "branch",
            ifFlag = "met_brann",
            onTrue = 27,
            onFalse = 26
        },
        [26] = {
            type = "dialogue",
            npc = "brann",
            setFlag = "met_brann",
            text = "A huge man planes a keel. 'Brann. I build boats and mend blades. Both float, mostly.'",
            nextEvent = 141
        },
        [141] = {
            type = "branch",
            ifFlag = "corra_trust",
            ifNotFlag = "brann_trust",
            onTrue = 142,
            onFalse = 27
        },
        [142] = {
            type = "reward",
            npc = "brann",
            setFlag = "brann_trust",
            text = "'Corra wrote about you. Her friends get my best work.' He will forge up to +3.",
            nextEvent = 27
        },
        [27] = {
            type = "decision",
            npc = "brann",
            question = "Brann's yard.",
            options = {
                { text = "Forge", nextEvent = 28 },
                { text = "Trade", nextEvent = 162 },
                { text = "Talk", nextEvent = 29 },
                { text = "Set a gem", nextEvent = 211 },
                { text = "Back", nextEvent = 22 }
            }
        },
        [28] = {
            type = "branch",
            ifFlag = "brann_trust",
            onTrue = 164,
            onFalse = 163
        },
        [163] = {
            type = "forge",
            npc = "brann",
            text = "Brann stokes the forge. 'Up to +2. The best work is for friends.'",
            question = "'What needs work?'",
            maxLevel = 2,
            nextEvent = 27
        },
        [164] = {
            type = "forge",
            npc = "brann",
            text = "Brann grins. 'Bring it here. I'll make it sing.'",
            question = "'What needs work?'",
            maxLevel = 3,
            nextEvent = 27
        },
        [162] = {
            type = "shop",
            npc = "brann",
            trader = "brann",
            text = "'Harpoons, steel, timber. Good for boats, and for bones.'",
            nextEvent = 27
        },
        [29] = {
            type = "branch",
            ifFlag = "brann_done",
            onTrue = 143,
            onFalse = 144
        },
        [143] = {
            type = "dialogue",
            npc = "brann",
            text = "'That mail fits you like a shell fits a crab.'",
            nextEvent = 27
        },
        [144] = {
            type = "branch",
            ifFlag = "crab_quest",
            onTrue = 145,
            onFalse = 146
        },
        [146] = {
            type = "dialogue",
            npc = "brann",
            setFlag = "crab_quest",
            text = "'Salt crab shell is harder than steel. Bring me three and I'll make you mail.'",
            nextEvent = 27
        },
        [145] = {
            type = "branch",
            ifItem = "Crab shell",
            ifCount = 3,
            onTrue = 147,
            onFalse = 148
        },
        [147] = {
            type = "reward",
            npc = "brann",
            setFlag = "brann_done",
            questDone = "Crab shells",
            removeItems = {{"Crab shell", 3}},
            items = {"Crabshell mail"},
            exp = 50,
            text = "Brann rivets the shells onto leather. 'Wear it well.'",
            nextEvent = 149
        },
        [149] = {
            type = "reward",
            npc = "brann",
            setFlag = "brann_trust",
            text = "'And from now on, I forge anything you bring.' He will forge up to +3.",
            nextEvent = 27
        },
        [148] = {
            type = "dialogue",
            npc = "brann",
            text = "'Three shells. The crabs on the Salt Flats grow them thick.'",
            nextEvent = 27
        },
        -- Hobb: the old smuggler, father of Nessa and Tam. Rows to the Gull with the lighthouse lit
        [24] = {
            type = "branch",
            ifFlag = "met_hobb",
            onTrue = 151,
            onFalse = 150
        },
        [150] = {
            type = "dialogue",
            npc = "hobb",
            setFlag = "met_hobb",
            text = "An old man mends nets by a boat. 'Hobb. I rowed for smugglers once. Not anymore.'",
            nextEvent = 151
        },
        [151] = {
            type = "decision",
            npc = "hobb",
            question = "'What do you want?'",
            options = {
                { ifFlag = "lighthouse_lit", text = "Row me out", nextEvent = 152 },
                { ifNotFlag = "lighthouse_lit", text = "The lighthouse", nextEvent = 153 },
                { text = "The Grey Gull", nextEvent = 154 },
                { ifNotFlag = "knows_marrow", text = "Captain Marrow", nextEvent = 155 },
                { text = "Show the tally", ifFlag = "fish_all_docks", ifNotFlag = "tally_done", nextEvent = 213 },
                { text = "Back", nextEvent = 22 }
            }
        },
        [152] = {
            type = "branch",
            ifFlag = "tam_saved",
            onTrue = 156,
            onFalse = 157
        },
        [156] = {
            type = "reward",
            npc = "hobb",
            setFlag = "board_boat",
            text = "'You brought my boy home. I row for free.' Hobb pushes off. The oars barely splash.",
            nextEvent = 70
        },
        [157] = {
            type = "decision",
            npc = "hobb",
            question = "'Fifty coins. No way back.'",
            options = {
                { ifGold = 50, text = "Pay 50 gold", nextEvent = 158 },
                { text = "Not now", nextEvent = 151 }
            }
        },
        [158] = {
            type = "reward",
            npc = "hobb",
            setFlag = "board_boat",
            gold = -50,
            text = "Hobb pockets the coins and pushes off. The oars barely splash.",
            nextEvent = 70
        },
        [153] = {
            type = "dialogue",
            npc = "hobb",
            setFlag = "light_quest",
            text = "'Krell's men killed the light. Relight it and the Gull can't hide. Then I'll row you out.'",
            nextEvent = 151
        },
        [154] = {
            type = "dialogue",
            npc = "hobb",
            text = "'Krell's ship. But her captain is no man now. They say he walks under the water.'",
            nextEvent = 151
        },
        [155] = {
            type = "branch",
            ifFlag = "tam_saved",
            onTrue = 159,
            onFalse = 140
        },
        [159] = {
            type = "dialogue",
            npc = "hobb",
            setFlag = "knows_marrow",
            text = "'Marrow, the Order's admiral. His seal slept under the Tide Clock. Its bell called him home.'",
            nextEvent = 151
        },
        [140] = {
            type = "dialogue",
            npc = "hobb",
            text = "'Bring my boy Tam home from the caves. Then I'll tell you about Marrow.'",
            nextEvent = 151
        },
        -- Krell's pier: the mid boss and his launch (noisy boarding)
        [25] = {
            type = "branch",
            ifFlag = "krell_down",
            onTrue = 193,
            onFalse = 191
        },
        [191] = {
            type = "dialogue",
            text = "Krell's longboat at the far pier. A sunburnt bosun hefts an axe. 'Lost, landlubber?'",
            nextEvent = 192
        },
        [192] = {
            type = "decision",
            question = "Bosun Krell blocks the pier.",
            options = {
                { text = "Fight", nextEvent = 103 },
                { text = "Back", nextEvent = 22 }
            }
        },
        [103] = {
            type = "combat",
            enemyIds = {43, 40},
            boss = true,
            onVictory = 194,
            onDefeat = "game_over",
            onFlee = 22
        },
        [194] = {
            type = "reward",
            setFlag = "krell_down",
            text = "Krell topples into the harbor. His longboat bobs, empty.",
            nextEvent = 193
        },
        [193] = {
            type = "decision",
            question = "Krell's longboat. No way back.",
            options = {
                { text = "Row out", nextEvent = 195 },
                { text = "Back", nextEvent = 22 }
            }
        },
        [195] = {
            type = "reward",
            setFlag = "board_pier",
            text = "You row hard. Lanterns swing on the Gull's deck. They see you coming.",
            nextEvent = 70
        },

        -- ==================== THE TIDE CLOCK (Marrow's story and the Tide bell) ====================
        [30] = {
            type = "branch",
            ifFlag = "met_clock",
            onTrue = 32,
            onFalse = 31
        },
        [31] = {
            type = "dialogue",
            setFlag = "met_clock",
            text = "A stone clock on the sea wall, stuck at midnight. Under it, a shrine to drowned sailors.",
            nextEvent = 32
        },
        [32] = {
            type = "decision",
            question = "The Tide Clock.",
            options = {
                { ifNotFlag = "knows_marrow", text = "Read the plaque", nextEvent = 33 },
                { ifNotFlag = "bell_taken", text = "Crypt stair", nextEvent = 34 },
                { text = "Back", nextEvent = 5 }
            }
        },
        [33] = {
            type = "branch",
            ifFlag = "clock_fixed",
            onTrue = 35,
            onFalse = 36
        },
        [35] = {
            type = "check",
            stat = "intelligence",
            dc = 10,
            text = "The Ford Clock taught you how these old shrines read.",
            onPass = 37,
            onFail = 38
        },
        [36] = {
            type = "check",
            stat = "intelligence",
            dc = 12,
            text = "Salt has eaten half the letters. You try to piece them together.",
            onPass = 37,
            onFail = 38
        },
        [37] = {
            type = "reward",
            setFlag = "knows_marrow",
            exp = 30,
            text = "'Admiral Marrow of the Order. Sleep under the tide. The bell calls you home.'",
            nextEvent = 39
        },
        [39] = {
            type = "dialogue",
            text = "So the bell was his. Without it, and without his seal, he woke up angry.",
            nextEvent = 32
        },
        [38] = {
            type = "dialogue",
            text = "You can't make out the words. Maybe old Hobb, on the docks, knows the tale.",
            nextEvent = 32
        },
        [34] = {
            type = "dialogue",
            text = "Steps down to a flooded crypt. A bronze bell lies in the water. Two shapes rise beside it.",
            nextEvent = 104
        },
        [104] = {
            type = "combat",
            enemyIds = {42, 42},
            onVictory = 120,
            onDefeat = "game_over",
            onFlee = 32
        },
        [120] = {
            type = "reward",
            setFlag = "bell_taken",
            items = {"Tide bell"},
            text = "You lift the bell. It rings softly, though nobody shakes it. The seal niche is empty.",
            nextEvent = 32
        },

        -- ==================== SALT FLATS (heat: crabs, shack and explore) ====================
        [40] = {
            type = "branch",
            ifFlag = "met_flats",
            onTrue = 42,
            onFalse = 41
        },
        [41] = {
            type = "dialogue",
            setFlag = "met_flats",
            text = "White salt pans under a hard sun. The glare burns. Crabs the size of shields click about.",
            nextEvent = 42
        },
        [42] = {
            type = "decision",
            question = "The Salt Flats. The air shimmers.",
            options = {
                { ifFlag = "crab_quest", text = "Hunt crabs", nextEvent = 43 },
                { ifNotFlag = "flats_shack", text = "Salt shacks", nextEvent = 44 },
                { text = "Explore", nextEvent = 180 },
                { text = "Back", nextEvent = 5 }
            }
        },
        [43] = {
            type = "dialogue",
            text = "You stalk the pans. Two crabs rear up, claws wide.",
            nextEvent = 101
        },
        [101] = {
            type = "combat",
            enemyIds = {39, 39},
            onVictory = 45,
            onDefeat = "game_over",
            onFlee = 42
        },
        [45] = {
            type = "reward",
            items = {"Crab shell"},
            text = "You crack the crabs open. Their shells are thick as plate.",
            nextEvent = 42
        },
        [44] = {
            type = "reward",
            setFlag = "flats_shack",
            items = {"Lamp oil"},
            gold = 15,
            text = "An empty salter's shack. A can of lamp oil and a few coins.",
            nextEvent = 42
        },
        [180] = {
            type = "explore",
            chance = 45,
            text = "You cross the blinding pans.",
            enemies = {
                { ids = {39}, weight = 3 },
                { ids = {39, 39}, weight = 1 }
            },
            finds = {
                { items = {"Crab shell"}, text = "An old crab shell, bleached white.", weight = 2 },
                { items = {"Fish"}, text = "A fish, dried stiff in the salt.", weight = 1 },
                { gold = 8, text = "A salter's purse, half buried.", weight = 1 },
                { text = "Salt, sun and nothing else.", weight = 2 }
            },
            nextEvent = 42
        },

        -- ==================== THE LIGHTHOUSE (darkness: wraiths and the lamp) ====================
        [50] = {
            type = "branch",
            ifFlag = "lighthouse_lit",
            onTrue = 58,
            onFalse = 51
        },
        [51] = {
            type = "branch",
            ifFlag = "met_light",
            onTrue = 52,
            onFalse = 53
        },
        [53] = {
            type = "dialogue",
            setFlag = "met_light",
            text = "The lighthouse on the cape is dark. Its door hangs open on black stairs.",
            nextEvent = 55
        },
        [55] = {
            type = "dialogue",
            setFlag = "light_quest",
            text = "Someone smashed the oil tank. Two cans of lamp oil would light it again.",
            nextEvent = 52
        },
        [52] = {
            type = "decision",
            question = "The dark lighthouse.",
            options = {
                { text = "Climb the stairs", nextEvent = 56 },
                { text = "Back", nextEvent = 20 }
            }
        },
        [56] = {
            type = "branch",
            ifFlag = "lamp_clear",
            onTrue = 57,
            onFalse = 59
        },
        [59] = {
            type = "dialogue",
            text = "Cold whispers on the stairs. Ghosts of salt drift down, wailing.",
            nextEvent = 105
        },
        [105] = {
            type = "combat",
            enemyIds = {44, 44},
            onVictory = 121,
            onDefeat = "game_over",
            onFlee = 52
        },
        [121] = {
            type = "reward",
            setFlag = "lamp_clear",
            text = "The ghosts scatter into white dust. The stairs are quiet now.",
            nextEvent = 57
        },
        [57] = {
            type = "decision",
            question = "The lamp room. Cold glass.",
            options = {
                { ifItem = "Lamp oil", ifCount = 2, text = "Pour the oil", nextEvent = 122 },
                { text = "Back down", nextEvent = 52 }
            }
        },
        [122] = {
            type = "reward",
            setFlag = "lighthouse_lit",
            questDone = "The dark lighthouse",
            removeItems = {{"Lamp oil", 2}},
            items = {"Spyglass"},
            exp = 60,
            text = "The wick catches. Light pours over the bay. In the keeper's chest: a spyglass.",
            nextEvent = 123
        },
        [123] = {
            type = "dialogue",
            reveal = "ship",
            text = "The beam sweeps the fog. Behind the rocks sits the Grey Gull, caught like a moth.",
            nextEvent = 58
        },
        [58] = {
            type = "decision",
            question = "The lighthouse burns bright.",
            options = {
                { text = "Look out", nextEvent = 124 },
                { text = "Back", nextEvent = 20 }
            }
        },
        [124] = {
            type = "dialogue",
            text = "Through the spyglass: smugglers on the Gull's deck, and a still figure at the helm.",
            nextEvent = 58
        },

        -- ==================== SEA CAVES (cold: Tam, the anchor chain and explore) ====================
        [60] = {
            type = "branch",
            ifFlag = "met_caves",
            onTrue = 62,
            onFalse = 61
        },
        [61] = {
            type = "dialogue",
            setFlag = "met_caves",
            text = "Sea caves under the cliffs. The spray freezes on your skin. Crate marks lead deeper.",
            nextEvent = 62
        },
        [62] = {
            type = "decision",
            question = "The Sea Caves. Water drips.",
            options = {
                { ifNotFlag = "tam_saved", text = "Go deeper", nextEvent = 63 },
                { ifFlag = "chain_found", text = "Climb the chain", nextEvent = 66 },
                { text = "Explore", nextEvent = 181 },
                { text = "Smugglers' chest", ifNotFlag = "chest_c5", nextEvent = 214 },
                { text = "Back", nextEvent = 20 }
            }
        },
        [63] = {
            type = "dialogue",
            text = "Torchlight. Two smugglers guard a boy tied to a post.",
            nextEvent = 106
        },
        [106] = {
            type = "combat",
            enemyIds = {40, 41},
            onVictory = 64,
            onDefeat = "game_over",
            onFlee = 62
        },
        [64] = {
            type = "reward",
            setFlag = "tam_saved",
            exp = 40,
            text = "You cut the boy free. 'I'm Tam! Nessa's brother. Thank you!'",
            nextEvent = 65
        },
        [65] = {
            type = "dialogue",
            setFlag = "chain_found",
            text = "'The Gull's anchor chain runs into the cave pool. You can climb it to the deck.'",
            nextEvent = 68
        },
        [68] = {
            type = "dialogue",
            setFlag = "tam_quest",
            text = "Tam runs off home, to the Drowned Anchor.",
            nextEvent = 62
        },
        [66] = {
            type = "check",
            stat = "agility",
            dc = 12,
            text = "Wet iron and freezing water. You climb hand over hand.",
            onPass = 67,
            onFail = 69
        },
        [67] = {
            type = "reward",
            setFlag = "board_chain",
            text = "You haul yourself over the rail. Nobody saw you.",
            nextEvent = 70
        },
        [69] = {
            type = "reward",
            health = -10,
            text = "Your hand slips. You splash into the icy pool and crawl out, shaking.",
            nextEvent = 62
        },
        [181] = {
            type = "explore",
            chance = 45,
            text = "You wade through the freezing caves.",
            enemies = {
                { ids = {42}, weight = 2 },
                { ids = {40}, weight = 2 },
                { ids = {42, 42}, weight = 1 }
            },
            finds = {
                { items = {"Lamp oil"}, text = "A smuggler's can of lamp oil.", weight = 1 },
                { items = {"Silver ore"}, text = "Silver ore glints in the rock.", weight = 1 },
                { items = {"Fish"}, text = "A fish, trapped in a rock pool.", weight = 1 },
                { gold = 12, text = "A sodden purse, dropped by a smuggler.", weight = 1 },
                { text = "Ice, salt and echoes.", weight = 2 }
            },
            nextEvent = 62
        },

        -- ==================== THE GREY GULL (no way back: hold, Marrow and the ending) ====================
        [70] = {
            type = "dialogue",
            reveal = "ship",
            text = "The Grey Gull. Wet planks, torn sails and a smell of the deep sea.",
            nextEvent = 71
        },
        [71] = {
            type = "branch",
            ifFlag = "board_pier",
            onTrue = 72,
            onFalse = 73
        },
        [72] = {
            type = "dialogue",
            text = "Smugglers rush the rail, blades out!",
            nextEvent = 107
        },
        [107] = {
            type = "combat",
            enemyIds = {40, 41},
            onVictory = 73,
            onDefeat = "game_over"
        },
        [73] = {
            type = "decision",
            question = "The deck of the Grey Gull.",
            options = {
                { ifNotFlag = "hold_done", text = "The hold", nextEvent = 74 },
                { text = "Captain's cabin", nextEvent = 80 }
            }
        },
        [74] = {
            type = "branch",
            ifFlag = "board_pier",
            onTrue = 77,
            onFalse = 75
        },
        [75] = {
            type = "check",
            stat = "dexterity",
            dc = 11,
            text = "The crew sleeps in the hold. You pry a crate open, slow and quiet.",
            onPass = 77,
            onFail = 76
        },
        [76] = {
            type = "dialogue",
            text = "The lid cracks loud. A cutthroat wakes, knife in hand!",
            nextEvent = 108
        },
        [108] = {
            type = "combat",
            enemyId = 41,
            onVictory = 77,
            onDefeat = "game_over"
        },
        [77] = {
            type = "reward",
            setFlag = "hold_done",
            items = {"Order seal"},
            exp = 30,
            text = "Straw and salt. Inside: an iron seal, a lion and a gear. The other crates are empty.",
            nextEvent = 78
        },
        [78] = {
            type = "dialogue",
            text = "A manifest: 'Seven seals. Five north on the fast boat. Two stay with the captain. -V'",
            nextEvent = 73
        },
        [80] = {
            type = "dialogue",
            text = "The cabin door swings open by itself. Water drips from the ceiling.",
            nextEvent = 81
        },
        [81] = {
            type = "dialogue",
            text = "At the chart table sits a drowned man in an admiral's coat. A seal hangs on his chest.",
            nextEvent = 82
        },
        [82] = {
            type = "dialogue",
            text = "'Another thief?' His voice is the sea in a shell. 'Vell stole my rest. Not my ship.'",
            nextEvent = 83
        },
        [83] = {
            type = "decision",
            question = "Captain Marrow rises.",
            options = {
                { ifItem = "Tide bell", text = "Ring the Tide bell", nextEvent = 84 },
                { text = "Draw steel", nextEvent = 87 }
            }
        },
        [84] = {
            type = "branch",
            ifFlag = "knows_marrow",
            onTrue = 85,
            onFalse = 86
        },
        [85] = {
            type = "dialogue",
            text = "The bell rings. 'Admiral Marrow. Your crew is home. Sleep.' He lowers his blade.",
            nextEvent = 130
        },
        [130] = {
            type = "reward",
            setFlag = "marrow_peace",
            items = {"Marrow's blade"},
            exp = 150,
            text = "He bows. 'Take my blade and my seal. Stop her.' He sinks away like water.",
            nextEvent = 90
        },
        [86] = {
            type = "dialogue",
            text = "The bell rings. Marrow staggers, but you don't know his name. He screams and attacks!",
            nextEvent = 109
        },
        [109] = {
            type = "combat",
            enemyId = 46,
            boss = "marrow",
            onVictory = 89,
            onDefeat = "game_over"
        },
        [87] = {
            type = "dialogue",
            text = "'So be it.' Water pours from his coat. Drowned sailors climb in through the windows.",
            nextEvent = 110
        },
        [110] = {
            type = "combat",
            enemyId = 45,
            boss = "marrow",
            onVictory = 89,
            onDefeat = "game_over"
        },
        [89] = {
            type = "dialogue",
            text = "Marrow crumbles into salt and seawater. His seal clatters on the floor.",
            nextEvent = 90
        },
        [90] = {
            type = "reward",
            setFlag = "seals_saved",
            questDone = "The Grey Gull",
            items = {"Order seal"},
            text = "You take the admiral's seal. Cold iron, a lion and a gear.",
            nextEvent = 91
        },
        [91] = {
            type = "branch",
            ifFlag = "hold_done",
            onTrue = 92,
            onFalse = 93
        },
        [93] = {
            type = "reward",
            setFlag = "hold_done",
            items = {"Order seal"},
            text = "On your way out, you check the hold. One crate holds another seal.",
            nextEvent = 92
        },
        [92] = {
            type = "dialogue",
            text = "Marrow's charts show a course north. Vell's fast boat left days ago, with five seals.",
            nextEvent = 95
        },
        [95] = {
            type = "branch",
            ifFlag = "marrow_peace",
            onTrue = 96,
            onFalse = 97
        },
        [96] = {
            type = "dialogue",
            text = "Across the bay, the Tide Clock tolls one. The fishing boats light their lamps.",
            nextEvent = 98
        },
        [97] = {
            type = "dialogue",
            text = "The Tide Clock stays silent. Without its admiral, the sea forgets the hour.",
            nextEvent = 98
        },
        [98] = {
            type = "branch",
            ifFlag = "tam_saved",
            onTrue = 88,
            onFalse = 79
        },
        [88] = {
            type = "dialogue",
            text = "Hobb and Tam row out to fetch you. 'Saltmere owes you,' says the old smuggler.",
            nextEvent = 99
        },
        [79] = {
            type = "dialogue",
            text = "You sail the Gull back to the docks yourself, badly. Nobody laughs.",
            nextEvent = 99
        },
        [99] = {
            type = "chapter_end",
            text = "Two seals are safe. Five sail north with Vell. The barrow fields wait.",
            nextChapter = 6,
            nextSubchapter = 0,
            startEvent = 0
        }
    }
}

-- Phase 1 lists all the chapter's events
do
    local ids = C1Chapters.CHAPTER_5.phases[1].events
    for id in pairs(C1Chapters.CHAPTER_5.events) do table.insert(ids, id) end
    table.sort(ids)
end

-- Chapters by number. To add one: C1Chapters.CHAPTER_N = {...} and list[N] = C1Chapters.CHAPTER_N.
C1Chapters.list = {
    [0] = C1Chapters.CHAPTER_0,
    [1] = C1Chapters.CHAPTER_1,
    [2] = C1Chapters.CHAPTER_2,
    [3] = C1Chapters.CHAPTER_3,
    [4] = C1Chapters.CHAPTER_4,
    [5] = C1Chapters.CHAPTER_5
}

return C1Chapters
