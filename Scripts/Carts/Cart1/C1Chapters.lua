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
            text = "You eat something and pack some supplies. +20 food.",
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
                      100, 101, 106, 280, 281, 282, 283, 284, 285}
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
        tavern = {4, 5, 6, 18, 20, 21, 22, 23, 24, 25, 26, 27, 28, 210, 212, 213, 214, 240,
                  280, 281, 282, 283, 284, 285},
        alleys = {7, 8, 9, 19, 30, 31, 32, 33, 34, 35, 36, 37, 38, 39, 40, 100, 101},
        churchyard = {41, 50, 51, 52, 53, 54, 55, 56, 57, 58, 59, 99, 106},
        tunnel = {60, 61, 62, 63, 64, 65, 102},
        catacombs = {70, 71, 72, 73, 74, 75, 76, 77, 78, 103, 104},
        galleries = {80, 81, 82, 83, 85, 86, 107, 108, 211},
        tomb = {89, 90, 91, 92, 93, 94, 95, 96, 97, 98, 105, 109},
    },

    -- Interior backgrounds (Chapters:GetBackground): place -> background, and events that
    -- happen indoors inside an outdoor place (eventBackgrounds = {background = {ids}})
    backgrounds = {
        tavern = "cogBG",
    },

    -- Shut once you choose to leave (Chapters:IsClosed): no going back to the final boss
    closed = {tomb = "leave_c1"},

    -- Fast travel from the map (M key): place -> entry event
    hubs = {
        plaza = 3, market = 10, tavern = 20, alleys = 30, churchyard = 50,
        tunnel = 60, catacombs = 70, galleries = 80, tomb = 90,
    },

    -- Journal (A on the map, Chapters:Quests): the state comes from the flags. Hints <= 2 lines of 31.
    -- A quest also shows once its done flag is set, even if nobody gave it to you.
    quests = {
        {
            name = "Aldric's rest",
            start = "know_seal",
            done = "aldric_rest",
            hints = {
                { ifFlag = "has_seal", text = "Take the seal down to Aldric's tomb.", place = "tomb" },
                { text = "Ask the fence in the back alleys about the seal.", place = "alleys" }
            },
            doneText = "Sir Aldric sleeps at last."
        },
        {
            name = "The reeve's bounty",
            start = "bounty",
            done = "bounty_paid",
            hints = {
                { ifFlag = "aldric_rest", text = "The dead rest. Ask the reeve for your pay.", place = "tavern" },
                { text = "Put the dead under the churchyard to rest.", place = "catacombs" }
            },
            doneText = "The reeve paid the bounty."
        },
        {
            name = "The tinker's ore",
            start = "tinker_job",
            done = "tinker_done",
            hints = {
                { ifItem = "Iron ore", ifCount = 2, text = "You have the ore. Take it to the tinker.", place = "market" },
                { text = "Bring the tinker 2 iron ore.", place = "market" }
            },
            doneText = "The town clock has new teeth."
        },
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
            nextEvent = 212
        },
        -- Tavern games of the Rusty Cog: patrons play cards and dice (random patron, own purse)
        [212] = {
            type = "decision",
            question = "Cards rattle, dice clack. Who plays?",
            options = {
                {text = "Higher or Lower", ifGold = 5, nextEvent = 213},
                {text = "Dice: Farkle", ifGold = 5, nextEvent = 214},
                {text = "Darts", ifGold = 5, nextEvent = 210},
                {text = "Back", nextEvent = 21}
            }
        },
        [213] = {
            type = "minigame",
            game = "cards",
            patron = true,
            bet = 5,
            text = "A dockhand slaps a deck on the table. 'Higher or Lower. Five a hand.'",
            nextEvent = 212
        },
        [214] = {
            type = "minigame",
            game = "dice",
            patron = true,
            bet = 5,
            text = "A grey-bearded patron rattles five dice in a cup. 'Farkle? First to a thousand.'",
            nextEvent = 212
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
                {text = "Churchyard", nextEvent = 50},
                {text = "Head for the woods", nextEvent = 251, ifFlag = "leave_c1"}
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
            questDone = "The tinker's ore",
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
                {text = "Tavern games", nextEvent = 212},
                {text = "Your chest", nextEvent = 240},
                {text = "Leave", nextEvent = 3}
            }
        },
        -- Inn chest (type "stash", Scripts/Core/Stash.lua): the same contents in every inn
        [240] = {
            type = "stash",
            text = "Your chest. Every inn keeps it in the same strongroom.",
            nextEvent = 21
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
                {text = "The reeve", nextEvent = 280},
                {text = "Hooded stranger", nextEvent = 283},
                {text = "Never mind", nextEvent = 21}
            }
        },

        -- Aldric already laid to rest (flag aldric_rest, set at 99): the reeve pays the bounty
        -- even if you never asked him for the job, and the stranger thanks you
        [280] = {
            type = "branch",
            ifFlag = "aldric_rest",
            onTrue = 281,
            onFalse = 24
        },

        [281] = {
            type = "branch",
            ifNotFlag = "bounty_paid",
            onTrue = 282,
            onFalse = 284
        },

        [282] = {
            type = "reward",
            setFlag = "bounty_paid",
            questDone = "The reeve's bounty",
            gold = 50,
            text = "The reeve gapes. \"Aldric rests? Then the town keeps its word.\" +50 gold.",
            nextEvent = 23
        },

        [284] = {
            type = "dialogue",
            text = "The reeve raises his mug to you. \"Cogwick owes you, friend.\"",
            nextEvent = 23
        },

        [283] = {
            type = "branch",
            ifFlag = "aldric_rest",
            onTrue = 285,
            onFalse = 27
        },

        [285] = {
            type = "dialogue",
            setFlag = "know_seal",
            text = "The hooded woman bows her head. \"Aldric sleeps at last. Thank you.\"",
            nextEvent = 23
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
            setFlag = "aldric_fought",
            questDone = "Aldric's rest",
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
            setFlag = "aldric_blessed",
            questDone = "Aldric's rest",
            gold = 30,
            items = {"Silver ingot", "Health Potion"},
            text = "\"At last...\" he sighs, and lies down. In his tomb: 30 gold and a silver ingot.",
            nextEvent = 99
        },

        -- ===== ENDING (back in the city) =====
        [99] = {
            type = "dialogue",
            setFlag = "aldric_rest",
            text = "You climb out through the churchyard. Dawn breaks over the rooftops.",
            nextEvent = 87
        },

        [87] = {
            type = "branch",
            ifFlag = "bounty",
            ifNotFlag = "bounty_paid",
            onTrue = 88,
            onFalse = 66
        },

        [88] = {
            type = "reward",
            setFlag = "bounty_paid",
            questDone = "The reeve's bounty",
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
        -- Departure: the chapter only ends when you choose to leave; "Not yet" goes back
        -- to the plaza hub and its "Head for the woods" option leaves later (closed places stay shut)
        [69] = {
            type = "decision",
            setFlag = "leave_c1",
            question = "The road ahead is open. Set out now, or finish your business here first?",
            options = {
                { text = "Set out", nextEvent = 251 },
                { text = "Not yet", nextEvent = 3 }
            }
        },
        -- Leaving Cogwick: the first time the chapter ends; if the forest was already
        -- reached (you came back from chapter 2), it is just the road back to its edge
        [251] = {
            type = "branch",
            ifFlag = "map_woodedge",
            onTrue = 252,
            onFalse = 250
        },
        [252] = {
            type = "chapter_end",
            travel = true,
            text = "You take the west road back to Whisperwood.",
            nextChapter = 2,
            startEvent = 3
        },
        [250] = {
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
                      100, 101, 102, 103, 104, 105, 106, 107, 108, 109, 110, 286}
        }
    },

    -- Places of the "wood" map (C1Map) -> events
    places = {
        woodedge = {0, 1, 2, 3, 4, 5, 107},
        woodhut = {6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 110, 210, 211, 212, 214, 215, 240},
        bellgrove = {20, 21, 22, 23, 25, 26, 27, 28, 29, 30, 31, 32, 33, 100, 101, 108, 213},
        hermit = {34, 35, 36, 37, 38, 39, 40, 41, 42, 43, 44, 45, 47, 48, 49, 50, 51, 52, 53, 54, 98, 99, 286},
        mire = {55, 56, 57, 58, 59, 60, 61, 62, 63, 102, 109},
        maskcamp = {24, 46, 64, 65, 66, 67, 68, 69, 70, 71, 72, 73, 74, 75, 77, 78, 79, 103, 104},
        heartwood = {76, 80, 81, 82, 83, 84, 85, 86, 87, 88, 89, 90, 91, 92, 93, 94, 95, 96, 97, 105, 106},
    },

    -- Shut once you choose to leave (Chapters:IsClosed): no going back to the final boss
    closed = {heartwood = "leave_c2"},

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
                { text = "Explore", nextEvent = 107 },
                { text = "Back to Cogwick", nextEvent = 251 }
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
                { text = "Road to Ironhollow", nextEvent = 250, ifFlag = "leave_c2" },
                { text = "Your chest", nextEvent = 240 },
                { text = "Leave", nextEvent = 3 }
            }
        },
        -- Inn chest (type "stash", Scripts/Core/Stash.lua): the same contents in every inn
        [240] = {
            type = "stash",
            text = "Your chest. Every inn keeps it in the same strongroom.",
            nextEvent = 9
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
        -- No quest if you already have it or already found Odo
        [13] = {
            type = "branch",
            ifFlags = {"odo_quest", "odo_found"},
            atLeast = 1,
            onTrue = 11,
            onFalse = 19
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
            nextEvent = 286
        },

        -- Already carrying what was asked for: hand it in right away
        [286] = {
            type = "branch",
            ifItem = "Moonmoss",
            ifCount = 3,
            onTrue = 51,
            onFalse = 39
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
        -- Departure: the chapter only ends when you choose to leave; "Not yet" goes back
        -- to the inn hub and its "Road to Ironhollow" option leaves later (closed places stay shut)
        [99] = {
            type = "decision",
            setFlag = "leave_c2",
            question = "The road ahead is open. Set out now, or finish your business here first?",
            options = {
                { text = "Set out", nextEvent = 250 },
                { text = "Not yet", nextEvent = 9 }
            }
        },
        -- Road back to Cogwick (chapter 1 is over: its tomb stays shut, leave_c1)
        [251] = {
            type = "chapter_end",
            travel = true,
            setFlag = "leave_c1",
            text = "You take the east road back to Cogwick.",
            nextChapter = 1,
            startEvent = 3
        },
        [250] = {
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
        hollow = {6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 17, 18, 19, 20, 21, 22, 23, 24, 25, 26, 27, 28, 29, 160, 161, 170, 171, 190, 210, 211, 240, 286},
        gasgallery = {30, 31, 32, 33, 34, 35, 36, 37, 38, 39, 41, 180, 181, 182},
        shaft = {50, 51, 52, 53, 54, 55, 56, 57, 58, 59, 60, 61, 183, 184, 212, 213},
        smelter = {70, 71, 72, 73, 74, 75, 76, 77, 78, 79, 80, 81, 185},
        rubble = {90, 91, 92, 93, 94, 95, 96, 186},
        lair = {110, 111, 112, 113, 114, 115, 116, 117, 118, 120, 122, 123, 130, 140, 141, 142, 143, 144, 99},
    },

    -- Shut once you choose to leave (Chapters:IsClosed): no going back to the final boss
    closed = {lair = "leave_c3"},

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
                { text = "Road to Gearford", nextEvent = 250, ifFlag = "leave_c3" },
                { text = "Your chest", nextEvent = 240 },
                { text = "Back", nextEvent = 9 }
            }
        },
        -- Inn chest (type "stash", Scripts/Core/Stash.lua): the same contents in every inn
        [240] = {
            type = "stash",
            text = "Your chest. Every inn keeps it in the same strongroom.",
            nextEvent = 13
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
        -- No quest if you already have it or already freed the miners
        [18] = {
            type = "branch",
            ifFlags = {"maud_quest", "miners_freed"},
            atLeast = 1,
            onTrue = 28,
            onFalse = 27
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
            nextEvent = 286
        },

        -- Already carrying what was asked for: hand it in right away
        [286] = {
            type = "branch",
            ifItem = "Blackiron ore",
            ifCount = 4,
            onTrue = 25,
            onFalse = 19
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
        -- Departure: the chapter only ends when you choose to leave; "Not yet" goes back
        -- to the inn hub and its "Road to Gearford" option leaves later (closed places stay shut)
        [99] = {
            type = "decision",
            setFlag = "leave_c3",
            question = "The road ahead is open. Set out now, or finish your business here first?",
            options = {
                { text = "Set out", nextEvent = 250 },
                { text = "Not yet", nextEvent = 13 }
            }
        },
        [250] = {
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
        kettle = {10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 163, 165, 166, 167, 170, 171, 172, 200, 212, 215, 216, 217, 240},
        forgerow = {20, 21, 22, 23, 24, 25, 26, 27, 28, 29, 168, 173, 174, 175, 176, 177, 178, 179, 211, 286},
        clocktower = {30, 31, 32, 33, 34, 35, 36, 37, 38, 39, 150, 151},
        sluice = {40, 41, 42, 43, 44, 45, 46, 47, 48, 101, 152, 153, 154, 155, 156, 157, 180},
        slagpits = {50, 51, 52, 53, 54, 55, 56, 57, 102, 103, 181},
        guildhall = {60, 61, 62, 63, 64, 65, 66, 67, 68, 69, 70, 71, 72, 104, 105, 213, 214},
        workshop = {80, 81, 82, 83, 84, 85, 86, 87, 88, 89, 90, 91, 92, 93, 94, 106, 107, 130, 139, 140, 141, 142, 143, 144, 145, 99},
    },

    -- Interior backgrounds (Chapters:GetBackground): place -> background, and events that
    -- happen indoors inside an outdoor place (eventBackgrounds = {background = {ids}})
    backgrounds = {
        kettle = "kettleBG",
        workshop = "workshopBG",
    },
    eventBackgrounds = {
        guildBG = {65, 66, 67, 68, 69, 70, 71, 72, 105, 214},
    },

    -- Shut once you choose to leave (Chapters:IsClosed): no going back to the final boss
    closed = {workshop = "leave_c4"},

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
            nextEvent = 215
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
                { text = "Tavern games", nextEvent = 215 },
                { text = "Road to Saltmere", nextEvent = 250, ifFlag = "leave_c4" },
                { text = "Your chest", nextEvent = 240 },
                { text = "Back", nextEvent = 5 }
            }
        },
        -- Inn chest (type "stash", Scripts/Core/Stash.lua): the same contents in every inn
        [240] = {
            type = "stash",
            text = "Your chest. Every inn keeps it in the same strongroom.",
            nextEvent = 12
        },
        -- Tavern games of the Copper Kettle: a random patron with their own purse plays you
        [215] = {
            type = "decision",
            question = "Pell nods at the corner tables. 'Pick a game.'",
            options = {
                { text = "Higher or Lower", ifGold = 5, nextEvent = 200 },
                { text = "Twenty-One", ifGold = 5, nextEvent = 216 },
                { text = "Dice: Farkle", ifGold = 5, nextEvent = 217 },
                { text = "Darts", ifGold = 5, nextEvent = 212 },
                { text = "Back", nextEvent = 12 }
            }
        },
        [200] = {
            type = "minigame",
            game = "cards",
            patron = true,
            bet = 5,
            text = "A clerk with inky cuffs shuffles a worn deck. 'Higher or Lower. Five a hand.'",
            nextEvent = 215
        },
        [216] = {
            type = "minigame",
            game = "twentyone",
            patron = true,
            bet = 5,
            text = "A foundry hand deals two cards. 'Twenty-One. Five a hand.'",
            nextEvent = 215
        },
        [217] = {
            type = "minigame",
            game = "dice",
            patron = true,
            bet = 5,
            text = "Two carters clear the table for dice. 'Farkle. First to a thousand.'",
            nextEvent = 215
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
            nextEvent = 286
        },

        -- Already carrying what was asked for: hand it in right away
        [286] = {
            type = "branch",
            ifItem = "Slag coal",
            ifCount = 3,
            onTrue = 177,
            onFalse = 22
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
        -- Departure: the chapter only ends when you choose to leave; "Not yet" goes back
        -- to the inn hub and its "Road to Saltmere" option leaves later (closed places stay shut)
        [99] = {
            type = "decision",
            setFlag = "leave_c4",
            question = "The road ahead is open. Set out now, or finish your business here first?",
            options = {
                { text = "Set out", nextEvent = 250 },
                { text = "Not yet", nextEvent = 12 }
            }
        },
        [250] = {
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
        anchor = {10, 11, 12, 13, 14, 15, 16, 17, 18, 160, 165, 166, 167, 170, 171, 172, 200, 212, 215, 216, 240},
        docks = {20, 21, 22, 23, 24, 25, 26, 27, 28, 29, 103, 140, 141, 142, 143, 144, 145, 146, 147, 148, 149, 150, 151, 152, 153, 154, 155, 156, 157, 158, 159, 162, 163, 164, 191, 192, 193, 194, 195, 196, 197, 198, 211, 213, 286},
        tideclock = {30, 31, 32, 33, 34, 35, 36, 37, 38, 39, 104, 120},
        saltflats = {40, 41, 42, 43, 44, 45, 101, 180},
        lighthouse = {50, 51, 52, 53, 55, 56, 57, 58, 59, 105, 121, 122, 123, 124},
        caves = {60, 61, 62, 63, 64, 65, 66, 67, 68, 69, 106, 181, 214},
        ship = {70, 71, 72, 73, 74, 75, 76, 77, 78, 79, 80, 81, 82, 83, 84, 85, 86, 87, 88, 89, 90, 91, 92, 93, 95, 96, 97, 98, 107, 108, 109, 110, 130, 99},
    },

    -- Interior backgrounds (Chapters:GetBackground): place -> background, and events that
    -- happen indoors inside an outdoor place (eventBackgrounds = {background = {ids}})
    backgrounds = {
        anchor = "anchorBG",
        caves = "caveBG",
        ship = "shipBG",
    },
    eventBackgrounds = {
        cryptBG = {34, 35, 36, 37, 38, 104, 120},
        lighthouseBG = {55, 56, 57, 59, 105, 121, 122},
        shipBG = {67},
    },

    -- Shut once you choose to leave (Chapters:IsClosed): no going back to the final boss
    closed = {ship = "leave_c5"},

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
        -- Bounty board, Brann's gem setting, Twenty-One with a patron, Hobb's tally and the cave chest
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
            patron = true,
            bet = 10,
            text = "A one-eyed fisherman deals two cards. 'Twenty-One. Ten a hand. Don't go over.'",
            nextEvent = 215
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
                { text = "Tavern games", nextEvent = 215 },
                { text = "Road to the barrows", nextEvent = 250, ifFlag = "leave_c5" },
                { text = "Your chest", nextEvent = 240 },
                { text = "Back", nextEvent = 5 }
            }
        },
        -- Inn chest (type "stash", Scripts/Core/Stash.lua): the same contents in every inn
        [240] = {
            type = "stash",
            text = "Your chest. Every inn keeps it in the same strongroom.",
            nextEvent = 12
        },
        -- Tavern games of the Drowned Anchor: a random patron with their own purse plays you
        [215] = {
            type = "decision",
            question = "Sailors wave you to the back tables.",
            options = {
                { text = "Higher or Lower", ifGold = 10, nextEvent = 200 },
                { text = "Twenty-One", ifGold = 10, nextEvent = 212 },
                { text = "Dice: Farkle", ifGold = 10, nextEvent = 216 },
                { text = "Back", nextEvent = 12 }
            }
        },
        [200] = {
            type = "minigame",
            game = "cards",
            patron = true,
            bet = 10,
            text = "A sailor cuts the deck. 'Sailors' game. Ten a hand.'",
            nextEvent = 215
        },
        [216] = {
            type = "minigame",
            game = "dice",
            patron = true,
            bet = 10,
            text = "A net-mender rattles her dice cup. 'Farkle. Ten a game, first to a thousand.'",
            nextEvent = 215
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
            nextEvent = 286
        },

        -- Already carrying what was asked for: hand it in right away
        [286] = {
            type = "branch",
            ifItem = "Crab shell",
            ifCount = 3,
            onTrue = 147,
            onFalse = 27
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
                { ifFlag = "lighthouse_lit", text = "Row me out", nextEvent = 152, ifNotFlag = "leave_c5" },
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
                { text = "Row out", nextEvent = 195, ifNotFlag = "leave_c5" },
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
                { ifFlag = "chain_found", text = "Climb the chain", nextEvent = 66, ifNotFlag = "leave_c5" },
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
        -- Departure: the chapter only ends when you choose to leave; "Not yet" goes back
        -- to the inn hub and its "Road to the barrows" option leaves later (closed places stay shut)
        [99] = {
            type = "decision",
            setFlag = "leave_c5",
            question = "The road ahead is open. Set out now, or finish your business here first?",
            options = {
                { text = "Set out", nextEvent = 250 },
                { text = "Not yet", nextEvent = 12 }
            }
        },
        [250] = {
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

---------------------------------------------------------------------------
-- CHAPTER 6: "Barrow Fields"  (CONTAINS SPOILERS: see also docs/WORLD.md)
--
-- Entered through chapter 5's chapter_end (99 -> startEvent 0): five seals sail north with Vell.
-- Zoom map "barrow" (C1Map, sheet mapBarrow col 0), background barrowBG, interiors per place
-- (lanternBG, chapelBG, barrowInBG), music per place and for the boss (music.bosses.isolde) in C1Main.
-- Story: the Order's barrows were all opened in one night by the Unwound. Overseer Dask digs toward
-- the King's Barrow for the seal of Dame Isolde, the Marshal; without it "the north gate stays
-- shut". Under the King's Barrow lies a newer, empty grave with the player's name: the player is
-- the last captain of Lionsgate, reborn. The scavenger confesses he was his squire and reveals
-- Lionsgate Keep.
--
-- Flags:
--   fields_arrived                                arrival (starts "The open barrows")
--   met_thornby / met_hale / met_tilda / met_marten / met_fields / met_bog / met_dig / met_king
--   iron_quest -> hale_done (+ hale_trust)        quest "Bog iron" (Hale, Peat Bog)
--   hale_trust                                    Hale forges up to +3 (brann_trust, corra_trust or the quest)
--   watch_quest -> watch_done -> watch_paid       quest "The night watch" (Tilda, Thornby's fence)
--   names_quest -> names_done                     quest "Restless names" (Marten, 3 Bronze plate)
--   knows_isolde                                  the roll (INT 13) or Dask's ledger page
--   courier_read / bog_lights / dig_clear / sallow_help (spared_sallow in ch. 2) / dask_down
--   isolde_peace / isolde_fought                  quest "Isolde's seal" (peace, or fail)
--   knows_self / squire_told                      the empty grave and the scavenger's confession
--
-- Event graph (ids). [cond] = the option only shows if met.
-- GALLOWS: 0 -> 1 -> 2 -> 7 -> 3 {Moor roads: 5 | Scavenger: 6 shop | Notice post: 210 bounty}
--   5 {Thornby: 20 | Lion Chapel: 30 | Peat Bog: 60 | Gallows Cross: 3}
-- THORNBY: 20 branch [met_thornby: 22 | 21 -> 22]
--   22 {Hale's forge: 23 | The Last Lantern: 10 | Night watch [watch_quest, no watch_done]: 40
--      | Lion Chapel: 30 | Gallows Cross: 3}
--   23 branch [met_hale: 27 | 26 -> 141 branch [brann_trust | 145 corra_trust: 142 hale_trust] -> 27]
--   27 {Forge: 28 branch [hale_trust: 164 +3 | 163 +2] | Trade: 161 | Set a gem: 211 | Talk: 29 | Back: 22}
--   29 branch [hale_done: 143 | 146 branch [iron_quest: 147 branch [3 Bog iron: 149 -> 139 | 140] | 148]]
--   NIGHT WATCH: 40 -> fight 41 -> 42 -> fight 43 -> 44 -> fight 45 -> 46 (watch_done) -> 22 (flee: 22)
-- INN: 10 branch [met_tilda: 12 | 11 -> 12]  12 {Trade: 160 | Talk: 13 | Rest: 14 | Tavern games: 215 | Back: 22}
--   13 {The barrows: 16 -> 19 | Night watch [no watch_paid]: 17 branch [watch_done: 170 reward
--      | 173 branch [watch_quest: 172 | 171 quest]] | The lantern: 18 | Never mind: 12}
--   14 branch [blessed: 165 free | 15 {Pay 12 gold: 167}] -> 166 rest -> 12
--   215 {Higher or Lower: 200 | Twenty-One: 212 | Dice: 216 | Darts: 217 (Tilda) | Back: 12}
-- CHAPEL: 30 branch [met_marten: 32 | 31 -> 33 -> 32]
--   32 {Read the roll: 34 branch [knows_isolde: 39 | 37 INT 13 {38 knows_isolde | 150}] | Pray: 35
--      | Talk: 36 branch [names_done: 153 | 154 branch [names_quest: 155 branch [3 Bronze plate: 157 | 158] | 156]]
--      | The Barrows: 50 | Thornby: 22 | Gallows Cross: 3}
-- BARROWS: 50 branch [met_fields: 52 | 51 -> 53 -> fight 104 (flee: 52) -> 54 -> 52]
--   52 {Search the mounds: 180 explore | A sealed mound [no chest_c6a]: 214 lockpick | King's Barrow: 80
--      | Unwound Dig: 70 | Lion Chapel: 30}
-- PEAT BOG (poison): 60 branch [met_bog: 62 | 61 -> 62]
--   62 {Follow the lights [no bog_lights]: 63 -> fight 105 (flee: 62) -> 65 | Dig for bog iron: 181 explore
--      | A body in the peat [no courier_read]: 64 -> 66 | Unwound Dig: 70 | Gallows Cross: 3}
-- DIG: 70 branch [met_dig: 72 | 71 -> 73 branch [spared_sallow: 74 sallow_help | 72]]
--   72 {Rush the trench [no dig_clear]: fight 106 -> 78 | Dask's tent [no dask_down]: 77 branch
--      [sallow_help | 76 dig_clear: 79 | 75 DEX 12 {79 | 120 -> fight 121 -> 79}] -> 79 -> fight 107 (Dask,
--      boss) -> 122 -> 123 (knows_isolde) | Dask's chest [dask_down]: 213 | King's Barrow: 80 | ...}
-- KING'S BARROW (dark): 80 branch [met_king: 82 | 81 -> 82]
--   82 {Go inside: 83 -> fight 108 (flee: 82) -> 84 {Go on (no return): 85 | Not yet: 82} | Search: 182 | ...}
--   85 -> 86 -> 87 {Return her seal [Marshal's seal]: 88 branch [knows_isolde: 89 -> 130 (peace)
--      | 90 -> fight 109 (half)] | Draw steel: 92 -> fight 110 (full)};  all -> 91 -> 93
-- LAST BARROW: 94 -> 95 (knows_self) -> 96 -> 97 -> 98 (reveal lionsgate) -> 131 branch [isolde_peace: 132] -> 99
--   99 end (no chapter 7 yet: "To be continued...")

C1Chapters.CHAPTER_6 = {
    id = 6,
    name = "Barrow Fields",

    phases = {
        [1] = {
            name = "Barrow Fields",
            background = "barrowBG",
            events = {}  -- filled below with every id in events
        }
    },

    -- Places of the "barrow" map (C1Map) -> events
    places = {
        gallows = {0, 1, 2, 3, 5, 6, 7, 210},
        lantern = {10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 160, 165, 166, 167, 170, 171, 172, 173, 200, 212, 215, 216, 217, 240},
        thornby = {20, 21, 22, 23, 26, 27, 28, 29, 40, 41, 42, 43, 44, 45, 46, 139, 140, 141, 142, 143, 145, 146, 147, 148, 149, 161, 163, 164, 211, 287},
        chapel = {30, 31, 32, 33, 34, 35, 36, 37, 38, 39, 150, 153, 154, 155, 156, 157, 158, 286},
        fields = {50, 51, 52, 53, 54, 104, 180, 214},
        peatbog = {60, 61, 62, 63, 64, 65, 66, 105, 181},
        digsite = {70, 71, 72, 73, 74, 75, 76, 77, 78, 79, 106, 107, 120, 121, 122, 123, 213},
        kingsbarrow = {80, 81, 82, 83, 84, 85, 86, 87, 88, 89, 90, 91, 92, 93, 108, 109, 110, 130, 182},
        lastbarrow = {94, 95, 96, 97, 98, 131, 132, 99},
    },

    -- Interiors: their own background (Chapters:GetBackground)
    backgrounds = {lantern = "lanternBG", chapel = "chapelBG", kingsbarrow = "barrowInBG", lastbarrow = "barrowInBG"},

    -- Shut once you choose to leave (Chapters:IsClosed): no going back to the final boss
    closed = {kingsbarrow = "leave_c6"},

    -- Fast travel from the map: place -> entry event (the burial hall and the last barrow have none)
    hubs = {
        gallows = 3,
        lantern = 10,
        thornby = 20,
        chapel = 30,
        fields = 50,
        peatbog = 60,
        digsite = 70,
        kingsbarrow = 80,
    },

    -- Zone hazards (Chapters.HAZARDS): gas in the Peat Bog (FILTER) and darkness in the King's
    -- Barrow (LIGHT; Tilda's Watch lantern)
    hazards = {
        peatbog = "poison",
        kingsbarrow = "dark",
    },

    -- Journal (A on the map). Hints <= 2 lines of 31
    quests = {
        {
            name = "The open barrows",
            start = "fields_arrived",
            done = "knows_self",
            hints = {
                { ifFlag = "dask_down", text = "Dask dug toward the King's Barrow. Go inside.", place = "kingsbarrow" },
                { ifFlag = "courier_read", text = "Find Dask at the Unwound Dig, by the bog.", place = "digsite" },
                { text = "Who opened the barrows? Ask at the Last Lantern.", place = "lantern" }
            },
            doneText = "You found your own grave."
        },
        {
            name = "Restless names",
            start = "names_quest",
            done = "names_done",
            hints = {
                { ifItem = "Bronze plate", ifCount = 3, text = "You have 3 name plates. Take them to Marten.", place = "chapel" },
                { text = "The wights in the Barrows carry bronze name plates.", place = "fields" }
            },
            doneText = "Marten laid the names to rest."
        },
        {
            name = "Bog iron",
            start = "iron_quest",
            done = "hale_done",
            hints = {
                { ifItem = "Bog iron", ifCount = 3, text = "You have 3 bog iron. Take it to Hale.", place = "thornby" },
                { text = "Dig in the Peat Bog. Mind the gas.", place = "peatbog" }
            },
            doneText = "Hale forged you Wightbane."
        },
        {
            name = "The night watch",
            start = "watch_quest",
            done = "watch_paid",
            hints = {
                { ifFlag = "watch_done", text = "Thornby held. Tell Tilda at the Last Lantern.", place = "lantern" },
                { text = "Stand watch at Thornby's fence at night.", place = "thornby" }
            },
            doneText = "Tilda gave you her lantern."
        },
        {
            name = "Isolde's seal",
            start = "knows_isolde",
            done = "isolde_peace",
            fail = "isolde_fought",
            failText = "Isolde never got her peace.",
            hints = {
                { ifItem = "Marshal's seal", text = "Return the seal to Isolde in the King's Barrow.", place = "kingsbarrow" },
                { text = "Dask, at the Unwound Dig, has her seal.", place = "digsite" }
            },
            doneText = "Isolde has her seal back."
        },
    },

    events = {
        [0] = {
            type = "dialogue",
            setFlag = "fields_arrived",
            text = "North of Gearford the road climbs onto a grey moor. Mounds everywhere, and every one is open.",
            nextEvent = 1
        },
        [1] = {
            type = "dialogue",
            text = "A gallows marks the crossroads. Fresh spade marks in the mud, and a dropped brass buckle.",
            nextEvent = 2
        },
        [2] = {
            type = "dialogue",
            npc = "scavenger",
            text = "The scavenger sits under the gallows. For once he is not smiling.",
            nextEvent = 7
        },
        [3] = {
            type = "decision",
            question = "Gallows Cross. Crows on the beam.",
            options = {
                { text = "Moor roads", nextEvent = 5 },
                { text = "Scavenger", nextEvent = 6 },
                { text = "Notice post", nextEvent = 210 }
            }
        },
        [5] = {
            type = "decision",
            question = "Three roads cross the moor.",
            options = {
                { text = "Thornby", nextEvent = 20 },
                { text = "Lion Chapel", nextEvent = 30 },
                { text = "Peat Bog", nextEvent = 60 },
                { text = "Gallows Cross", nextEvent = 3 }
            }
        },
        [6] = {
            type = "shop",
            npc = "scavenger",
            trader = "scavenger",
            text = "'Graves and gear, eh? I sell to the living. Mostly.'",
            nextEvent = 3
        },
        [7] = {
            type = "dialogue",
            npc = "scavenger",
            text = "'The Order's dead lie here. Lay here. Watch yourself, friend. Watch who bows to you.'",
            nextEvent = 3
        },
        [210] = {
            type = "minigame",
            game = "bounty",
            board = "barrow",
            text = "Notices are nailed to the gallows post, some in fresh ink.",
            nextEvent = 3
        },
        [10] = {
            type = "branch",
            ifFlag = "met_tilda",
            onTrue = 12,
            onFalse = 11
        },
        [11] = {
            type = "dialogue",
            npc = "tilda",
            setFlag = "met_tilda",
            text = "A peat fire, a long table and one lantern that never goes out. 'Tilda. Sit. You look half dead.'",
            nextEvent = 12
        },
        [12] = {
            type = "decision",
            npc = "tilda",
            question = "The Last Lantern.",
            options = {
                { text = "Trade", nextEvent = 160 },
                { text = "Talk", nextEvent = 13 },
                { text = "Rest", nextEvent = 14 },
                { text = "Tavern games", nextEvent = 215 },
                { text = "Road to Lionsgate", nextEvent = 250, ifFlag = "leave_c6" },
                { text = "Your chest", nextEvent = 240 },
                { text = "Back", nextEvent = 22 }
            }
        },
        -- Inn chest (type "stash", Scripts/Core/Stash.lua): the same contents in every inn
        [240] = {
            type = "stash",
            text = "Your chest. Every inn keeps it in the same strongroom.",
            nextEvent = 12
        },
        [13] = {
            type = "decision",
            npc = "tilda",
            question = "'What's on your mind?'",
            options = {
                { text = "The barrows", nextEvent = 16 },
                { text = "Night watch", nextEvent = 17, ifNotFlag = "watch_paid" },
                { text = "The lantern", nextEvent = 18 },
                { text = "Never mind", nextEvent = 12 }
            }
        },
        [14] = {
            type = "branch",
            ifFlag = "blessed",
            onTrue = 165,
            onFalse = 15
        },
        [15] = {
            type = "decision",
            npc = "tilda",
            question = "'A bed is twelve coins.'",
            options = {
                { text = "Pay 12 gold", nextEvent = 167, ifGold = 12 },
                { text = "Never mind", nextEvent = 12 }
            }
        },
        [16] = {
            type = "dialogue",
            npc = "tilda",
            text = "'Opened in one night, every one. Brass masks with spades. Since then the dead walk at dusk.'",
            nextEvent = 19
        },
        [17] = {
            type = "branch",
            ifFlag = "watch_done",
            onTrue = 170,
            onFalse = 173
        },
        [18] = {
            type = "dialogue",
            npc = "tilda",
            text = "'My great-grandmother lit it for the Order's last march. Nobody ever came back for it.'",
            nextEvent = 13
        },
        [19] = {
            type = "dialogue",
            npc = "tilda",
            text = "'Marten keeps the old chapel and the roll of the dead. Mad as a crow, but kind.'",
            nextEvent = 13
        },
        [160] = {
            type = "shop",
            npc = "tilda",
            trader = "tilda",
            text = "'Bread, broth and peat tea. Nothing fancy out here.'",
            nextEvent = 12
        },
        [165] = {
            type = "dialogue",
            npc = "tilda",
            text = "Tilda sees the chapel mark on you. 'Blessed folk sleep free under my roof.'",
            nextEvent = 166
        },
        [166] = {
            type = "rest",
            npc = "tilda",
            text = "Something scratches at the shutters all night. The lantern keeps it out.",
            nextEvent = 12
        },
        [167] = {
            type = "reward",
            npc = "tilda",
            gold = -12,
            text = "You pay. The straw is dry and the fire is warm.",
            nextEvent = 166
        },
        [170] = {
            type = "reward",
            npc = "tilda",
            setFlag = "watch_paid",
            questDone = "The night watch",
            items = {"Watch lantern"},
            gold = 60,
            exp = 50,
            text = "Tilda hangs a small lantern on your belt. 'Lit from this fire. It never goes out.'",
            nextEvent = 13
        },
        [171] = {
            type = "dialogue",
            npc = "tilda",
            setFlag = "watch_quest",
            text = "'Thornby has no men left to watch the fence. Stand one night there and I'll pay you in light.'",
            nextEvent = 13
        },
        [172] = {
            type = "dialogue",
            npc = "tilda",
            text = "'The fence at Thornby, at midnight. They can't hold another night alone.'",
            nextEvent = 13
        },
        [173] = {
            type = "branch",
            ifFlag = "watch_quest",
            onTrue = 172,
            onFalse = 171
        },
        [200] = {
            type = "minigame",
            game = "cards",
            patron = true,
            text = "A shepherd shuffles a greasy deck. 'Twelve a hand. Higher or lower.'",
            bet = 12,
            nextEvent = 215
        },
        [212] = {
            type = "minigame",
            game = "twentyone",
            patron = true,
            text = "A grave-digger deals two cards. 'Twenty-One. Twelve a hand.'",
            bet = 12,
            nextEvent = 215
        },
        [215] = {
            type = "decision",
            question = "Moor folk play by the fire.",
            options = {
                { text = "Higher or Lower", nextEvent = 200, ifGold = 12 },
                { text = "Twenty-One", nextEvent = 212, ifGold = 12 },
                { text = "Dice: Farkle", nextEvent = 216, ifGold = 12 },
                { text = "Darts", nextEvent = 217, ifGold = 10 },
                { text = "Back", nextEvent = 12 }
            }
        },
        [216] = {
            type = "minigame",
            game = "dice",
            patron = true,
            text = "A peat cutter rattles her cup. 'Farkle. Twelve a game.'",
            bet = 12,
            nextEvent = 215
        },
        [217] = {
            type = "minigame",
            npc = "tilda",
            game = "darts",
            text = "Tilda wipes her hands. 'Ten a round. I've had a lot of long nights to practise.'",
            bet = 10,
            nextEvent = 215
        },
        [20] = {
            type = "branch",
            ifFlag = "met_thornby",
            onTrue = 22,
            onFalse = 21
        },
        [21] = {
            type = "dialogue",
            setFlag = "met_thornby",
            text = "Thornby: a dozen houses with nailed shutters, garlic on every door. A forge glows red.",
            nextEvent = 22
        },
        [22] = {
            type = "decision",
            question = "Thornby. Doors shut at dusk.",
            options = {
                { text = "Hale's forge", nextEvent = 23 },
                { text = "The Last Lantern", nextEvent = 10 },
                { text = "Night watch", nextEvent = 40, ifFlag = "watch_quest", ifNotFlag = "watch_done" },
                { text = "Lion Chapel", nextEvent = 30 },
                { text = "Gallows Cross", nextEvent = 3 }
            }
        },
        [23] = {
            type = "branch",
            ifFlag = "met_hale",
            onTrue = 27,
            onFalse = 26
        },
        [26] = {
            type = "dialogue",
            npc = "hale",
            setFlag = "met_hale",
            text = "A broad woman beats a red blade. 'Hale. I shoe horses and kill wights. Mostly wights now.'",
            nextEvent = 141
        },
        [27] = {
            type = "decision",
            npc = "hale",
            question = "Hale's forge.",
            options = {
                { text = "Forge", nextEvent = 28 },
                { text = "Trade", nextEvent = 161 },
                { text = "Set a gem", nextEvent = 211 },
                { text = "Talk", nextEvent = 29 },
                { text = "Back", nextEvent = 22 }
            }
        },
        [28] = {
            type = "branch",
            ifFlag = "hale_trust",
            onTrue = 164,
            onFalse = 163
        },
        [29] = {
            type = "branch",
            ifFlag = "hale_done",
            onTrue = 143,
            onFalse = 146
        },
        [40] = {
            type = "dialogue",
            text = "You stand watch at the garlic fence. At midnight the mist moves against the wind.",
            nextEvent = 41
        },
        [41] = {
            type = "combat",
            enemyIds = {47},
            onVictory = 42,
            onDefeat = "game_over",
            onFlee = 22
        },
        [42] = {
            type = "dialogue",
            text = "More shapes in the mist. Crows first, black and quiet.",
            nextEvent = 43
        },
        [43] = {
            type = "combat",
            enemyIds = {48, 48},
            onVictory = 44,
            onDefeat = "game_over",
            onFlee = 22
        },
        [44] = {
            type = "dialogue",
            text = "The last one walks right up to the fence, in bronze plate. It looks at you. Then it draws.",
            nextEvent = 45
        },
        [45] = {
            type = "combat",
            enemyIds = {49},
            onVictory = 46,
            onDefeat = "game_over",
            onFlee = 22
        },
        [46] = {
            type = "dialogue",
            setFlag = "watch_done",
            text = "Dawn. Thornby's doors creak open one by one. Tilda will want to hear.",
            nextEvent = 22
        },
        [139] = {
            type = "dialogue",
            npc = "hale",
            setFlag = "hale_trust",
            text = "'And my anvil's yours. Up to +3 from now on.'",
            nextEvent = 27
        },
        [140] = {
            type = "dialogue",
            npc = "hale",
            text = "'Three lumps of bog iron. Dig in the Peat Bog, or gut the crawlers that swallow it.'",
            nextEvent = 27
        },
        [141] = {
            type = "branch",
            ifFlag = "brann_trust",
            onTrue = 142,
            onFalse = 145
        },
        [142] = {
            type = "dialogue",
            npc = "hale",
            setFlag = "hale_trust",
            text = "She turns your blade in the light. 'A real smith worked this. Then you get my best.'",
            nextEvent = 27
        },
        [143] = {
            type = "dialogue",
            npc = "hale",
            text = "'Wightbane holding up? Bronze-eaters hate bog iron. Ha!'",
            nextEvent = 27
        },
        [145] = {
            type = "branch",
            ifFlag = "corra_trust",
            onTrue = 142,
            onFalse = 27
        },
        [146] = {
            type = "branch",
            ifFlag = "iron_quest",
            onTrue = 147,
            onFalse = 148
        },
        [147] = {
            type = "branch",
            ifItem = "Bog iron",
            ifCount = 3,
            onTrue = 149,
            onFalse = 140
        },
        [148] = {
            type = "dialogue",
            npc = "hale",
            setFlag = "iron_quest",
            text = "'Bog iron from the peat bites wights. Bring me three lumps and I'll forge you a blade.'",
            nextEvent = 287
        },

        -- Already carrying what was asked for: hand it in right away
        [287] = {
            type = "branch",
            ifItem = "Bog iron",
            ifCount = 3,
            onTrue = 149,
            onFalse = 27
        },
        [149] = {
            type = "reward",
            npc = "hale",
            setFlag = "hale_done",
            questDone = "Bog iron",
            removeItems = {{"Bog iron", 3}},
            items = {"Wightbane"},
            exp = 60,
            text = "Hale quenches a black blade in the trough. 'Wightbane. It'll bite what steel won't.'",
            nextEvent = 139
        },
        [161] = {
            type = "shop",
            npc = "hale",
            trader = "hale",
            text = "'Iron, bronze and garlic. All three keep the dead off.'",
            nextEvent = 27
        },
        [163] = {
            type = "forge",
            npc = "hale",
            text = "Hale heats the coals. 'Up to +2. My best work I keep for friends.'",
            question = "'What needs work?'",
            maxLevel = 2,
            nextEvent = 27
        },
        [164] = {
            type = "forge",
            npc = "hale",
            text = "Hale grins and pumps the bellows hard. 'Up to +3, friend.'",
            question = "'What needs work?'",
            maxLevel = 3,
            nextEvent = 27
        },
        [211] = {
            type = "socket",
            npc = "hale",
            gold = 30,
            text = "'I set stones too. A good stone in the hilt keeps a man brave. Thirty.'",
            question = "Set a gem in what?",
            nextEvent = 27
        },
        [30] = {
            type = "branch",
            ifFlag = "met_marten",
            onTrue = 32,
            onFalse = 31
        },
        [31] = {
            type = "dialogue",
            npc = "marten",
            setFlag = "met_marten",
            text = "A roofless chapel. A stone lion over the door, and a thin old man sweeping leaves off graves.",
            nextEvent = 33
        },
        [32] = {
            type = "decision",
            npc = "marten",
            question = "Lion Chapel.",
            options = {
                { text = "Read the roll", nextEvent = 34 },
                { text = "Pray", nextEvent = 35 },
                { text = "Talk", nextEvent = 36 },
                { text = "The Barrows", nextEvent = 50 },
                { text = "Thornby", nextEvent = 22 },
                { text = "Gallows Cross", nextEvent = 3 }
            }
        },
        [33] = {
            type = "dialogue",
            npc = "marten",
            text = "'Marten. Sexton. I keep the roll of the dead, and now they won't keep to it.'",
            nextEvent = 32
        },
        [34] = {
            type = "branch",
            ifFlag = "knows_isolde",
            onTrue = 39,
            onFalse = 37
        },
        [35] = {
            type = "dialogue",
            text = "You kneel. The words come by themselves: an old prayer you don't remember learning.",
            nextEvent = 32
        },
        [36] = {
            type = "branch",
            ifFlag = "names_done",
            onTrue = 153,
            onFalse = 154
        },
        [37] = {
            type = "check",
            stat = "intelligence",
            dc = 13,
            text = "Faded ink, a hundred knights. One line is scratched out with a knife.",
            onPass = 38,
            onFail = 150
        },
        [38] = {
            type = "dialogue",
            setFlag = "knows_isolde",
            text = "Under the scratches: 'Dame Isolde, Marshal. Buried with her seal in the King's Barrow.'",
            nextEvent = 32
        },
        [39] = {
            type = "dialogue",
            text = "The roll again. Isolde, Marshal. Lower down, a line with no name at all, only a lion.",
            nextEvent = 32
        },
        [150] = {
            type = "dialogue",
            npc = "marten",
            text = "The ink swims. Marten taps the scratched line. 'Her. Read it again when your head is clear.'",
            nextEvent = 32
        },
        [153] = {
            type = "dialogue",
            npc = "marten",
            text = "'They sleep easier with their names back. Strange, how you knew the rite.'",
            nextEvent = 32
        },
        [154] = {
            type = "branch",
            ifFlag = "names_quest",
            onTrue = 155,
            onFalse = 156
        },
        [155] = {
            type = "branch",
            ifItem = "Bronze plate",
            ifCount = 3,
            onTrue = 157,
            onFalse = 158
        },
        [156] = {
            type = "dialogue",
            npc = "marten",
            setFlag = "names_quest",
            text = "'The wights wear bronze plates with their names. Bring me three, so I can lay them down.'",
            nextEvent = 286
        },

        -- Already carrying what was asked for: hand it in right away
        [286] = {
            type = "branch",
            ifItem = "Bronze plate",
            ifCount = 3,
            onTrue = 157,
            onFalse = 32
        },
        [157] = {
            type = "reward",
            npc = "marten",
            setFlag = "names_done",
            questDone = "Restless names",
            removeItems = {{"Bronze plate", 3}},
            items = {"Lion tabard"},
            exp = 70,
            text = "Marten lays the plates on the altar. 'Take this tabard. The last one left in the vestry.'",
            nextEvent = 32
        },
        [158] = {
            type = "dialogue",
            npc = "marten",
            text = "'Three name plates, from the wights in the Barrows. Then I'll say the words.'",
            nextEvent = 32
        },
        [50] = {
            type = "branch",
            ifFlag = "met_fields",
            onTrue = 52,
            onFalse = 51
        },
        [51] = {
            type = "dialogue",
            setFlag = "met_fields",
            text = "Hundreds of mounds, every one broken open from inside. Bronze glints in the mist.",
            nextEvent = 53
        },
        [52] = {
            type = "decision",
            question = "The Barrows. Open graves.",
            options = {
                { text = "Search the mounds", nextEvent = 180 },
                { text = "A sealed mound", nextEvent = 214, ifNotFlag = "chest_c6a" },
                { text = "King's Barrow", nextEvent = 80 },
                { text = "Unwound Dig", nextEvent = 70 },
                { text = "Lion Chapel", nextEvent = 30 }
            }
        },
        [53] = {
            type = "dialogue",
            text = "Two wights shamble out of a mound. They stop and bow their heads to you. Then they come on.",
            nextEvent = 104
        },
        [54] = {
            type = "dialogue",
            text = "The wights crumble. Bronze plates lie in the mud, each one stamped with a name.",
            nextEvent = 52
        },
        [104] = {
            type = "combat",
            enemyIds = {47, 47},
            onVictory = 54,
            onDefeat = "game_over",
            onFlee = 52
        },
        [180] = {
            type = "explore",
            chance = 50,
            text = "You walk between the open graves.",
            enemies = {
                { ids = {47}, weight = 3 },
                { ids = {48, 48}, weight = 2 },
                { ids = {47, 48}, weight = 1 }
            },
            finds = {
                { items = {"Bronze plate"}, text = "A name plate, trodden into the mud.", weight = 2 },
                { items = {"Grave dust"}, text = "Grey dust spilt from a broken urn.", weight = 2 },
                { gold = 12, text = "Grave coins, green with age.", weight = 1 },
                { text = "Mist, crows and empty graves.", weight = 2 }
            },
            nextEvent = 52
        },
        [214] = {
            type = "minigame",
            game = "lockpick",
            level = 3,
            flag = "chest_c6a",
            loot = "barrow_chest",
            title = "Sealed mound",
            text = "One mound is still shut, a bronze hatch with a lock shaped like a lion's mouth.",
            nextEvent = 52
        },
        [60] = {
            type = "branch",
            ifFlag = "met_bog",
            onTrue = 62,
            onFalse = 61
        },
        [61] = {
            type = "dialogue",
            setFlag = "met_bog",
            text = "Black water and cut peat. A sweet, rotten smell that stings the eyes. Lights bob over the pools.",
            nextEvent = 62
        },
        [62] = {
            type = "decision",
            question = "Peat Bog. Lights over the water.",
            options = {
                { text = "Follow the lights", nextEvent = 63, ifNotFlag = "bog_lights" },
                { text = "Dig for bog iron", nextEvent = 181 },
                { text = "A body in the peat", nextEvent = 64, ifNotFlag = "courier_read" },
                { text = "Unwound Dig", nextEvent = 70 },
                { text = "Gallows Cross", nextEvent = 3 }
            }
        },
        [63] = {
            type = "dialogue",
            text = "The lights lead you to a pool. They are not lights. They are watching you.",
            nextEvent = 105
        },
        [64] = {
            type = "dialogue",
            setFlag = "courier_read",
            text = "A courier face down in the peat, a brass mask on his belt. A letter wrapped in oilcloth.",
            nextEvent = 66
        },
        [65] = {
            type = "reward",
            setFlag = "bog_lights",
            items = {"Grave dust"},
            gold = 20,
            text = "Where the lights hung, a dead peat cutter. His purse, and a pinch of grey dust.",
            nextEvent = 62
        },
        [66] = {
            type = "dialogue",
            text = "'Dask: dig faster. The Marshal's seal by the new moon, or the north gate stays shut. -V'",
            nextEvent = 62
        },
        [105] = {
            type = "combat",
            enemyIds = {51, 51},
            onVictory = 65,
            onDefeat = "game_over",
            onFlee = 62
        },
        [181] = {
            type = "explore",
            chance = 45,
            text = "You cut into the wet peat.",
            enemies = {
                { ids = {50}, weight = 3 },
                { ids = {50, 51}, weight = 1 }
            },
            finds = {
                { items = {"Bog iron"}, text = "A lump of rusty bog iron, heavy as a fist.", weight = 3 },
                { items = {"Grave dust"}, text = "A bog body. You take a pinch of its dust.", weight = 1 },
                { gold = 10, text = "A peat cutter's lost coins.", weight = 1 },
                { text = "Only peat and black water.", weight = 1 }
            },
            nextEvent = 62
        },
        [70] = {
            type = "branch",
            ifFlag = "met_dig",
            onTrue = 72,
            onFalse = 71
        },
        [71] = {
            type = "dialogue",
            setFlag = "met_dig",
            text = "Trenches, cranes and a camp of brass masks, digging toward the King's Barrow. One tent has a lamp.",
            nextEvent = 73
        },
        [72] = {
            type = "decision",
            question = "Unwound Dig. The spades never stop.",
            options = {
                { text = "Rush the trench", nextEvent = 106, ifNotFlag = "dig_clear" },
                { text = "Dask's tent", nextEvent = 77, ifNotFlag = "dask_down" },
                { text = "Dask's chest", nextEvent = 213, ifFlag = "dask_down", ifNotFlag = "chest_c6b" },
                { text = "King's Barrow", nextEvent = 80 },
                { text = "The Barrows", nextEvent = 50 },
                { text = "Peat Bog", nextEvent = 60 }
            }
        },
        [73] = {
            type = "branch",
            ifFlag = "spared_sallow",
            onTrue = 74,
            onFalse = 72
        },
        [74] = {
            type = "dialogue",
            setFlag = "sallow_help",
            text = "A mask by the trench lifts a little. Sallow's voice. 'I owe you. Dask's tent. Go round the back.'",
            nextEvent = 72
        },
        [75] = {
            type = "check",
            stat = "dexterity",
            dc = 12,
            text = "You slip between the cranes toward the tent.",
            onPass = 79,
            onFail = 120
        },
        [76] = {
            type = "branch",
            ifFlag = "dig_clear",
            onTrue = 79,
            onFalse = 75
        },
        [77] = {
            type = "branch",
            ifFlag = "sallow_help",
            onTrue = 79,
            onFalse = 76
        },
        [78] = {
            type = "dialogue",
            setFlag = "dig_clear",
            text = "The sappers scatter. Their trench runs straight under the King's Barrow.",
            nextEvent = 72
        },
        [79] = {
            type = "dialogue",
            text = "Overseer Dask counts seals by lamplight, in a gold mask. 'The old captain's dog, sniffing at last.'",
            nextEvent = 107
        },
        [106] = {
            type = "combat",
            enemyIds = {52, 52},
            onVictory = 78,
            onDefeat = "game_over",
            onFlee = 72
        },
        [107] = {
            type = "combat",
            enemyIds = {53},
            boss = true,
            onVictory = 122,
            onDefeat = "game_over",
            onFlee = 72
        },
        [120] = {
            type = "dialogue",
            text = "A spade clangs on your armour. 'Intruder!'",
            nextEvent = 121
        },
        [121] = {
            type = "combat",
            enemyIds = {52, 52},
            onVictory = 79,
            onDefeat = "game_over",
            onFlee = 72
        },
        [122] = {
            type = "reward",
            setFlag = "dask_down",
            items = {"Marshal's seal", "Ledger page"},
            gold = 60,
            exp = 80,
            text = "Dask falls. In his chest: an iron seal with a lion and a gear, and a torn ledger page.",
            nextEvent = 123
        },
        [123] = {
            type = "dialogue",
            setFlag = "knows_isolde",
            text = "The page lists seals by name. 'Marshal Isolde, King's Barrow: seal taken. She will wake angry.'",
            nextEvent = 72
        },
        [213] = {
            type = "minigame",
            game = "lockpick",
            level = 4,
            flag = "chest_c6b",
            loot = "dig_chest",
            title = "Dask's chest",
            text = "Dask's pay chest, under his cot. The Unwound pay well for graves.",
            nextEvent = 72
        },
        [80] = {
            type = "branch",
            ifFlag = "met_king",
            onTrue = 82,
            onFalse = 81
        },
        [81] = {
            type = "dialogue",
            setFlag = "met_king",
            text = "The King's Barrow: a hill of stone with a bronze door, forced open. Cold air breathes out.",
            nextEvent = 82
        },
        [82] = {
            type = "decision",
            question = "King's Barrow. The door breathes.",
            options = {
                { text = "Go inside", nextEvent = 83 },
                { text = "Search the passage", nextEvent = 182 },
                { text = "The Barrows", nextEvent = 50 },
                { text = "Unwound Dig", nextEvent = 70 }
            }
        },
        [83] = {
            type = "dialogue",
            text = "Knights in bronze stand along the passage as if on parade. Their heads turn, all at once.",
            nextEvent = 108
        },
        [84] = {
            type = "decision",
            question = "The burial hall is ahead. Once you go in, there is no way back.",
            options = {
                { text = "Go on", nextEvent = 85 },
                { text = "Not yet", nextEvent = 82 }
            }
        },
        [85] = {
            type = "dialogue",
            text = "A stone throne. On it a woman in bronze armour, a sword across her knees. Her eyes open, green.",
            nextEvent = 86
        },
        [86] = {
            type = "dialogue",
            text = "'Thief. You took my seal and woke me. Give it back, or join my knights in the dark.'",
            nextEvent = 87
        },
        [87] = {
            type = "decision",
            question = "Dame Isolde rises.",
            options = {
                { text = "Return her seal", nextEvent = 88, ifItem = "Marshal's seal" },
                { text = "Draw steel", nextEvent = 92 }
            }
        },
        [88] = {
            type = "branch",
            ifFlag = "knows_isolde",
            onTrue = 89,
            onFalse = 90
        },
        [89] = {
            type = "dialogue",
            text = "You kneel and hold out the seal. 'Isolde. Marshal.' She stops. 'You know my name... and that face.'",
            nextEvent = 130
        },
        [90] = {
            type = "dialogue",
            setFlag = "isolde_fought",
            text = "She snatches the seal, but a stranger's hand holds no oath. 'Not enough!' It only half calms her.",
            nextEvent = 109
        },
        [91] = {
            type = "dialogue",
            text = "Isolde sinks back onto the throne and is still. Behind it, a narrow stair leads down.",
            nextEvent = 93
        },
        [92] = {
            type = "dialogue",
            setFlag = "isolde_fought",
            text = "You draw. Isolde laughs, and the bones of her knights rise from the floor around her.",
            nextEvent = 110
        },
        [93] = {
            type = "dialogue",
            text = "The stair ends in a small barrow, newer than the rest. The air is dry. Nothing moves.",
            nextEvent = 94
        },
        [108] = {
            type = "combat",
            enemyIds = {49, 49},
            onVictory = 84,
            onDefeat = "game_over",
            onFlee = 82
        },
        [109] = {
            type = "combat",
            enemyIds = {55},
            boss = "isolde",
            onVictory = 91,
            onDefeat = "game_over"
        },
        [110] = {
            type = "combat",
            enemyIds = {54},
            boss = "isolde",
            onVictory = 91,
            onDefeat = "game_over"
        },
        [130] = {
            type = "reward",
            setFlag = "isolde_peace",
            questDone = "Isolde's seal",
            removeItems = {{"Marshal's seal", 1}},
            items = {"Marshal's helm"},
            exp = 200,
            text = "She takes the seal and hands you her helm. 'Wear it better than I did. Captain.'",
            nextEvent = 91
        },
        [182] = {
            type = "explore",
            chance = 50,
            text = "You feel your way along the dark passage.",
            enemies = {
                { ids = {49}, weight = 2 },
                { ids = {47, 47}, weight = 2 }
            },
            finds = {
                { items = {"Bronze plate"}, text = "A name plate, fallen from a niche.", weight = 2 },
                { gold = 25, text = "Grave gold, left for a dead king.", weight = 1 },
                { items = {"Grave dust"}, text = "Dust from a shattered burial urn.", weight = 1 },
                { text = "Only cold stone under your hand.", weight = 1 }
            },
            nextEvent = 82
        },
        [94] = {
            type = "dialogue",
            text = "A single grave, empty. The earth was thrown out from inside, long ago. A name is carved on the stone.",
            nextEvent = 95
        },
        [95] = {
            type = "dialogue",
            setFlag = "knows_self",
            text = "You know the name at once. It is yours. Below it: 'Captain of Lionsgate. The first to fall.'",
            nextEvent = 96
        },
        [96] = {
            type = "dialogue",
            npc = "scavenger",
            text = "Steps on the stair. The scavenger, hat in his hands. 'I knew you in the sewers. I was your squire.'",
            nextEvent = 97
        },
        [97] = {
            type = "dialogue",
            npc = "scavenger",
            text = "'She took your seal first, to see if it worked. It did. Lionsgate still stands. Your keep.'",
            nextEvent = 98
        },
        [98] = {
            type = "reward",
            npc = "scavenger",
            setFlag = "squire_told",
            questDone = "The open barrows",
            exp = 100,
            reveal = "lionsgate",
            text = "He draws a map in the dust: Lionsgate Keep, on the ridge to the north-east.",
            nextEvent = 131
        },
        [131] = {
            type = "branch",
            ifFlag = "isolde_peace",
            onTrue = 132,
            onFalse = 99
        },
        [132] = {
            type = "dialogue",
            text = "Above you, Isolde's knights lie down in their graves, one by one. The moor goes quiet.",
            nextEvent = 99
        },
        -- Departure: the chapter only ends when you choose to leave; "Not yet" goes back
        -- to the inn hub and its "Road to Lionsgate" option leaves later (closed places stay shut)
        [99] = {
            type = "decision",
            setFlag = "leave_c6",
            question = "The road ahead is open. Set out now, or finish your business here first?",
            options = {
                { text = "Set out", nextEvent = 250 },
                { text = "Not yet", nextEvent = 12 }
            }
        },
        [250] = {
            type = "chapter_end",
            text = "Your own grave is empty. Lionsgate waits on the northern ridge.",
            nextChapter = 7,
            nextSubchapter = 0,
            startEvent = 0
        }
    }
}

-- Phase 1 lists all the chapter's events
do
    local ids = C1Chapters.CHAPTER_6.phases[1].events
    for id in pairs(C1Chapters.CHAPTER_6.events) do table.insert(ids, id) end
    table.sort(ids)
end

---------------------------------------------------------------------------
-- CHAPTER 7: "Lionsgate Keep"  (CONTAINS SPOILERS: see also docs/WORLD.md)
--
-- Entered through chapter 6's chapter_end (99 -> startEvent 0): the player knows they were the last
-- captain of Lionsgate. Zoom map "keep" (C1Map, sheet mapBarrow col 1), background keepBG,
-- interiors per place (hallBG; the hut, barracks, armory and cistern reuse older interiors), music per place and
-- for the boss (music.bosses.lion) in C1Main.
-- Story: the ghosts of the Order still hold the keep and do not know their captain. Breaker Vosk's
-- Unwound dig a tunnel under the inner wall to steal the Lion key, the only key to the Clockspire.
-- Three memories (the banner, the letters, the oath) give the player back their name in the
-- captain's chair. The Bronze Lion guards the north gate: with the shield and the memory it lies
-- down (peace), otherwise it fights. The scavenger, his old squire, shows the road to the spire.
--
-- Flags:
--   keep_arrived                                 arrival (starts "Lionsgate")
--   met_wenna / met_bailey / met_brannoc / met_gage / met_ramparts / met_cistern / met_hall
--   mem_quest -> mem_banner + mem_letters + mem_oath -> captain_memory   quest "The captain's memory"
--   trials_quest -> trial_steel + trial_mercy + trial_oath -> trials_done
--                   (trial_cruel fails it)       quest "Brannoc's trials"
--   tobin_quest -> tobin_saved -> tobin_paid     quest "Wenna's boy" (also postern_known)
--   forge_quest -> gage_done                     quest "The cold forge"
--   gage_trust                                   Gage forges up to +3 (hale/brann/corra_trust or the quest)
--   vosk_down / knows_key / postern_known / has_lionshield
--   lion_peace / lion_fought                     the Bronze Lion (peace or fight)
--   keep_done                                    quest "Lionsgate" (reveal clockspire)
--
-- Event graph (ids). [cond] = the option only shows if met.
-- RIDGE: 0 -> 1 -> 2 -> 7 -> 3 {Up to the keep: 5 | Scavenger: 6 shop | Notice stone: 210 bounty}
--   5 {Outer Bailey: 20 | Hollin's Hut: 10 | Ramparts: 50 | The Cistern: 60 | Ridge Road: 3}
-- HUT: 10 branch [met_wenna: 12 | 11 -> 12]  12 {Trade: 160 | Talk: 13 | Rest: 14 | Games: 215 | Back: 5}
--   13 {The keep: 16 -> 19 | Your son [no tobin_paid]: 17 branch [tobin_saved: 170 reward -> 174
--      | 173 branch [tobin_quest: 172 | 171 quest]] | The ghosts: 18 | Never mind: 12}
--   14 branch [blessed: 165 free | 15 {Pay 14 gold: 167}] -> 166 rest -> 12
--   215 {Higher or Lower: 200 | Twenty-One: 212 | Dice: 216 | Darts: 217 (Wenna) | Back: 12}
-- BAILEY: 20 branch [met_bailey: 22 | 21 -> 23 -> fight 100 (flee: 3) -> 24 -> 22]
--   22 {Inner gate: 25 branch [trials_done: 27 -> 70 | 29] | Vosk's breach [no vosk_down]: 26 -> 120
--      -> fight 121 (boss, flee: 22) -> 122 -> 123 (knows_key) | Vosk's tunnel [vosk_down]: 28 -> 70
--      | Vosk's chest: 213 lockpick | Search: 180 explore | Barracks: 30 | Armory: 40 | Ridge Road: 3}
-- BARRACKS: 30 branch [met_brannoc: 32 | 31 -> 33 -> 34 (trials_quest) -> 32]
--   32 {Steel: 140 -> fight 141 -> 142 | Mercy: 139 branch [trial_cruel: 39 | 143 -> 144 {145 spare
--      | 148 trial_cruel}] | Oath: 146 {147 -> 152 (mem_oath) | 151 wrong} | Talk: 36 | ...}
--   142/145/152 -> 149 -> 153 -> 154 (all three) -> 155 reward (trials_done) -> 32
-- ARMORY: 40 branch [met_gage: 42 | 41 -> 43 -> 44/46/47 (any trust: 45 gage_trust) -> 42]
--   42 {Forge: 48 branch [gage_trust: 164 +3 | 163 +2] | Trade: 161 | Set a gem: 211 | Talk: 49
--      branch [gage_done: 156 | 157 branch [forge_quest: 158 (2 Steel ingot: 150 -> 175 | 162) | 159]]}
-- RAMPARTS (cold): 50 branch [met_ramparts: 52 | 51 -> fight 53 (flee: 52) -> 54 -> 52]
--   52 {Beacon tower [no mem_banner]: 55 -> fight 105 -> 56 -> 57 (mem_banner) | Tower chest: 214
--      | Walk the walls: 181 explore | Outer Bailey: 22 | Ridge Road: 3}
-- CISTERN (dark): 60 branch [met_cistern: 62 | 61 -> 62]
--   62 {Call for Tobin [tobin_quest]: 63 -> fight 106 -> 64 (tobin_saved) -> 65 (postern_known)
--      | A dry niche: 66 -> fight 107 -> 69 -> 67 (mem_letters) | Postern stair: 68 -> 70 | Wade: 182}
-- HALL: 70 branch [met_hall: 72 | 71 -> 73 -> 72]
--   72 {Take the shield: 74 | The captain's chair: 75 -> 76 -> 77 (all three memories: 78 -> 130
--      -> 131 branch [isolde_peace: 132]) else 79 | The Lion Gate: 80 {Go on: 81 | Not yet: 72}}
-- LION GATE: 81 -> 82 -> 83 branch [trials_done: 84 heal] -> 85 {Raise the shield [has_lionshield]:
--   86 branch [captain_memory: 87 -> 88 peace | 90 -> fight 109 (half)] | Draw steel: 92 -> fight 110}
--   fights -> 89; all -> 91 -> 93 -> 94 -> 95 branch [captain_memory: 96 | 97] -> 98 (reveal) -> 99
--   99 end -> chapter 8

C1Chapters.CHAPTER_7 = {
    id = 7,
    name = "Lionsgate Keep",

    phases = {
        [1] = {
            name = "Lionsgate Keep",
            background = "keepBG",
            events = {}  -- filled below with every id in events
        }
    },

    -- Places of the "keep" map (C1Map) -> events
    places = {
        ridge = {0, 1, 2, 3, 5, 6, 7, 210},
        hollin = {10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 160, 165, 166, 167, 170, 171, 172, 173, 174, 200, 212, 215, 216, 217, 240},
        bailey = {20, 21, 22, 23, 24, 25, 26, 27, 28, 29, 100, 120, 121, 122, 123, 180, 213},
        barracks = {30, 31, 32, 33, 34, 35, 36, 37, 38, 39, 139, 140, 141, 142, 143, 144, 145, 146, 147, 148, 149, 151, 152, 153, 154, 155},
        armory = {40, 41, 42, 43, 44, 45, 46, 47, 48, 49, 150, 156, 157, 158, 159, 161, 162, 163, 164, 175, 211, 286},
        ramparts = {50, 51, 52, 53, 54, 55, 56, 57, 105, 181, 214},
        cistern = {60, 61, 62, 63, 64, 65, 66, 67, 68, 69, 106, 107, 182},
        captainhall = {70, 71, 72, 73, 74, 75, 76, 77, 78, 79, 80, 130, 131, 132},
        liongate = {81, 82, 83, 84, 85, 86, 87, 88, 89, 90, 91, 92, 93, 94, 95, 96, 97, 98, 109, 110, 99},
    },

    -- Interiors: their own background (Chapters:GetBackground)
    backgrounds = {hollin = "lanternBG", barracks = "cryptBG", armory = "workshopBG", cistern = "caveBG", captainhall = "hallBG"},

    -- Shut once you choose to leave (Chapters:IsClosed): no going back to the final boss
    closed = {liongate = "leave_c7"},

    -- Fast travel from the map: place -> entry event (the Lion Gate has none)
    hubs = {
        ridge = 3,
        hollin = 10,
        bailey = 20,
        barracks = 30,
        armory = 40,
        ramparts = 50,
        cistern = 60,
        captainhall = 70,
    },

    -- Zone hazards (Chapters.HAZARDS): wind on the Ramparts (WARM; the Ghost cloak) and the
    -- black Cistern (LIGHT)
    hazards = {
        ramparts = "cold",
        cistern = "dark",
    },

    -- Journal (A on the map). Hints <= 2 lines of 31
    quests = {
        {
            name = "Lionsgate",
            start = "keep_arrived",
            done = "keep_done",
            hints = {
                { ifFlag = "vosk_down", text = "Get into the hall and find the Lion Gate.", place = "captainhall" },
                { ifFlag = "trials_done", text = "The inner gate is open. Go to the hall.", place = "bailey" },
                { ifFlag = "postern_known", text = "A stair in the Cistern leads into the keep.", place = "cistern" },
                { text = "Get past the inner gate, in the Outer Bailey.", place = "bailey" }
            },
            doneText = "You hold the Lion key."
        },
        {
            name = "The captain's memory",
            start = "mem_quest",
            done = "captain_memory",
            hints = {
                { ifFlag = "mem_oath", ifItem = "Lion shield", text = "Sit in the captain's chair, in the hall.", place = "captainhall" },
                { ifNotFlag = "mem_banner", text = "Climb the beacon tower on the Ramparts.", place = "ramparts" },
                { ifNotFlag = "mem_letters", text = "Something of yours lies in the Cistern.", place = "cistern" },
                { ifNotFlag = "mem_oath", text = "Brannoc in the Barracks knows the oath.", place = "barracks" },
                { text = "Sit in the captain's chair, in the hall.", place = "captainhall" }
            },
            doneText = "You remember your name."
        },
        {
            name = "Brannoc's trials",
            start = "trials_quest",
            done = "trials_done",
            fail = "trial_cruel",
            failText = "Brannoc will not open the gate.",
            hints = {
                { ifFlag = "trial_steel", text = "Pass the trials of mercy and the oath.", place = "barracks" },
                { text = "Steel, mercy and the oath. Ask Brannoc.", place = "barracks" }
            },
            doneText = "The inner gate is open to you."
        },
        {
            name = "Wenna's boy",
            start = "tobin_quest",
            done = "tobin_paid",
            hints = {
                { ifFlag = "tobin_saved", text = "Take Tobin home to Hollin's Hut.", place = "hollin" },
                { text = "Find Tobin in the dark Cistern. Take a light.", place = "cistern" }
            },
            doneText = "Tobin is home with his mother."
        },
        {
            name = "The cold forge",
            start = "forge_quest",
            done = "gage_done",
            hints = {
                { ifItem = "Steel ingot", ifCount = 2, text = "You have 2 steel ingots. Take them to Gage.", place = "armory" },
                { text = "Gage needs 2 steel ingots. Breakers carry them.", place = "bailey" }
            },
            doneText = "Gage lit the forge with ghost fire."
        },
    },

    events = {
        [0] = {
            type = "dialogue",
            setFlag = "keep_arrived",
            text = "The road leaves the moor and climbs a bare ridge. At the top, black against the sky: Lionsgate Keep.",
            nextEvent = 1
        },
        [1] = {
            type = "dialogue",
            text = "Banners hang in rags from the towers. Smoke rises in the outer yard: brass masks have made camp there.",
            nextEvent = 2
        },
        [2] = {
            type = "dialogue",
            npc = "scavenger",
            text = "The scavenger is waiting at the last bend, out of breath. 'Captain. Sir. I mean... welcome home.'",
            nextEvent = 7
        },
        [3] = {
            type = "decision",
            question = "Ridge Road. The keep looms above.",
            options = {
                { text = "Up to the keep", nextEvent = 5 },
                { text = "Scavenger", nextEvent = 6 },
                { text = "Notice stone", nextEvent = 210 }
            }
        },
        [5] = {
            type = "decision",
            question = "Paths up the ridge.",
            options = {
                { text = "Outer Bailey", nextEvent = 20 },
                { text = "Hollin's Hut", nextEvent = 10 },
                { text = "Ramparts", nextEvent = 50 },
                { text = "The Cistern", nextEvent = 60 },
                { text = "Ridge Road", nextEvent = 3 }
            }
        },
        [6] = {
            type = "shop",
            npc = "scavenger",
            trader = "scavenger",
            text = "'Still selling, sir. Old habits. You used to haggle worse than this.'",
            nextEvent = 3
        },
        [7] = {
            type = "dialogue",
            npc = "scavenger",
            setFlag = "mem_quest",
            text = "'The ghosts of your knights still hold the keep. They don't know you. Vell's breakers want in.'",
            nextEvent = 3
        },
        [210] = {
            type = "minigame",
            game = "bounty",
            board = "keep",
            text = "A milestone covered in notices, pinned under stones against the wind.",
            nextEvent = 3
        },
        [10] = {
            type = "branch",
            ifFlag = "met_wenna",
            onTrue = 12,
            onFalse = 11
        },
        [11] = {
            type = "dialogue",
            npc = "wenna",
            setFlag = "met_wenna",
            text = "A stone hut under the walls, goats in the yard. A tall shepherd bars the door. 'Wenna. Friend or mask?'",
            nextEvent = 12
        },
        [12] = {
            type = "decision",
            npc = "wenna",
            question = "Hollin's Hut. Goats and peat smoke.",
            options = {
                { text = "Trade", nextEvent = 160 },
                { text = "Talk", nextEvent = 13 },
                { text = "Rest", nextEvent = 14 },
                { text = "Fireside games", nextEvent = 215 },
                { text = "Road to the spire", nextEvent = 250, ifFlag = "leave_c7" },
                { text = "Your chest", nextEvent = 240 },
                { text = "Back", nextEvent = 5 }
            }
        },
        -- Inn chest (type "stash", Scripts/Core/Stash.lua): the same contents in every inn
        [240] = {
            type = "stash",
            text = "Your chest. Every inn keeps it in the same strongroom.",
            nextEvent = 12
        },
        [13] = {
            type = "decision",
            npc = "wenna",
            question = "'Well? Say it.'",
            options = {
                { text = "The keep", nextEvent = 16 },
                { text = "Your son", nextEvent = 17, ifNotFlag = "tobin_paid" },
                { text = "The ghosts", nextEvent = 18 },
                { text = "Never mind", nextEvent = 12 }
            }
        },
        [14] = {
            type = "branch",
            ifFlag = "blessed",
            onTrue = 165,
            onFalse = 15
        },
        [15] = {
            type = "decision",
            npc = "wenna",
            question = "'Fourteen coins for the loft.'",
            options = {
                { text = "Pay 14 gold", nextEvent = 167, ifGold = 14 },
                { text = "Never mind", nextEvent = 12 }
            }
        },
        [16] = {
            type = "dialogue",
            npc = "wenna",
            text = "'My family kept the Order's goats for two hundred years. Then the clock in the keep stopped.'",
            nextEvent = 19
        },
        [17] = {
            type = "branch",
            ifFlag = "tobin_saved",
            onTrue = 170,
            onFalse = 173
        },
        [18] = {
            type = "dialogue",
            npc = "wenna",
            text = "'They don't hurt us. They look for someone. Every night, the same name, and I can't make it out.'",
            nextEvent = 13
        },
        [19] = {
            type = "dialogue",
            npc = "wenna",
            text = "'Now the knights walk the walls at night, and the masks dig under them by day.'",
            nextEvent = 13
        },
        [160] = {
            type = "shop",
            npc = "wenna",
            trader = "wenna",
            text = "'Cheese, mutton, wool. And what the masks left behind.'",
            nextEvent = 12
        },
        [165] = {
            type = "dialogue",
            npc = "wenna",
            text = "Wenna sees the chapel mark on you. 'The blessed sleep free here. Mind the goats.'",
            nextEvent = 166
        },
        [166] = {
            type = "rest",
            npc = "wenna",
            text = "All night, armour clanks on the walls above. Nobody comes down.",
            nextEvent = 12
        },
        [167] = {
            type = "reward",
            npc = "wenna",
            gold = -14,
            text = "You pay. The loft smells of hay and goat, and it is warm.",
            nextEvent = 166
        },
        [170] = {
            type = "reward",
            npc = "wenna",
            setFlag = "tobin_paid",
            questDone = "Wenna's boy",
            items = {"Ridge boots"},
            gold = 70,
            exp = 80,
            text = "Wenna hugs Tobin until he squeaks. Then she gives you her husband's boots.",
            nextEvent = 174
        },
        [171] = {
            type = "dialogue",
            npc = "wenna",
            setFlag = "tobin_quest",
            text = "'My Tobin went into the old cistern for scrap. Three days gone. Bring him back. Please.'",
            nextEvent = 13
        },
        [172] = {
            type = "dialogue",
            npc = "wenna",
            text = "'The cistern is under the west wall, dark as a grave. Take a light, and bring my boy.'",
            nextEvent = 13
        },
        [173] = {
            type = "branch",
            ifFlag = "tobin_quest",
            onTrue = 172,
            onFalse = 171
        },
        [174] = {
            type = "dialogue",
            setFlag = "postern_known",
            text = "Tobin grins. 'There's a stair in the cistern, sir. It goes right up into the keep.'",
            nextEvent = 13
        },
        [200] = {
            type = "minigame",
            game = "cards",
            patron = true,
            text = "A drover cuts the deck on his knee. 'Fifteen a hand. Higher or lower.'",
            bet = 15,
            nextEvent = 215
        },
        [212] = {
            type = "minigame",
            game = "twentyone",
            patron = true,
            text = "An old herder deals by the fire. 'Twenty-One. Fifteen a hand.'",
            bet = 15,
            nextEvent = 215
        },
        [215] = {
            type = "decision",
            question = "Herders play by the fire.",
            options = {
                { text = "Higher or Lower", nextEvent = 200, ifGold = 15 },
                { text = "Twenty-One", nextEvent = 212, ifGold = 15 },
                { text = "Dice: Farkle", nextEvent = 216, ifGold = 15 },
                { text = "Darts", nextEvent = 217, ifGold = 12 },
                { text = "Back", nextEvent = 12 }
            }
        },
        [216] = {
            type = "minigame",
            game = "dice",
            patron = true,
            text = "A girl shakes the dice in a horn cup. 'Farkle. Fifteen a game.'",
            bet = 15,
            nextEvent = 215
        },
        [217] = {
            type = "minigame",
            npc = "wenna",
            game = "darts",
            text = "Wenna pulls three darts from the door. 'Twelve a round. I hunt crows.'",
            bet = 12,
            nextEvent = 215
        },
        [20] = {
            type = "branch",
            ifFlag = "met_bailey",
            onTrue = 22,
            onFalse = 21
        },
        [21] = {
            type = "dialogue",
            setFlag = "met_bailey",
            text = "The outer yard is a camp of tents and siege cranes. Breakers in brass masks hack at the inner wall.",
            nextEvent = 23
        },
        [22] = {
            type = "decision",
            question = "Outer Bailey. Picks ring on stone.",
            options = {
                { text = "The inner gate", nextEvent = 25 },
                { text = "Vosk's breach", nextEvent = 26, ifNotFlag = "vosk_down" },
                { text = "Vosk's tunnel", nextEvent = 28, ifFlag = "vosk_down" },
                { text = "Vosk's chest", nextEvent = 213, ifFlag = "vosk_down", ifNotFlag = "chest_c7a" },
                { text = "Search the camp", nextEvent = 180 },
                { text = "Barracks", nextEvent = 30 },
                { text = "Armory", nextEvent = 40 },
                { text = "Ridge Road", nextEvent = 3 }
            }
        },
        [23] = {
            type = "dialogue",
            text = "Two of them see you and drop their picks. 'It's him! The one Dask wrote about!'",
            nextEvent = 100
        },
        [24] = {
            type = "dialogue",
            text = "They run for the tents. On the inner wall, a carved lion's head watches the yard.",
            nextEvent = 22
        },
        [25] = {
            type = "branch",
            ifFlag = "trials_done",
            onTrue = 27,
            onFalse = 29
        },
        [26] = {
            type = "dialogue",
            text = "A tent of red canvas by the breach. Inside, a big man in a dented brass mask reads a map.",
            nextEvent = 120
        },
        [27] = {
            type = "dialogue",
            text = "Brannoc's ghosts lift the bar. The gate swings open without a sound. 'Your hall, Captain.'",
            nextEvent = 70
        },
        [28] = {
            type = "dialogue",
            text = "Vosk's tunnel runs under the inner wall, shored with stolen coffin boards. Light at the far end.",
            nextEvent = 70
        },
        [29] = {
            type = "dialogue",
            text = "The inner gate is oak and iron, barred from inside. A cold voice through the slot: 'Prove yourself first.'",
            nextEvent = 22
        },
        [100] = {
            type = "combat",
            enemyIds = {59, 60},
            onVictory = 24,
            onDefeat = "game_over",
            onFlee = 3
        },
        [120] = {
            type = "dialogue",
            text = "'Vosk. Breaker. Vell wants the Lion key from the hall in there. Step aside, dead man.'",
            nextEvent = 121
        },
        [121] = {
            type = "combat",
            enemyIds = {62},
            boss = true,
            onVictory = 122,
            onDefeat = "game_over",
            onFlee = 22
        },
        [122] = {
            type = "reward",
            setFlag = "vosk_down",
            gold = 80,
            exp = 120,
            text = "Vosk falls on his map. It shows a tunnel under the inner wall, almost done.",
            nextEvent = 123
        },
        [123] = {
            type = "dialogue",
            setFlag = "knows_key",
            text = "A note in his belt: 'Lion key to the Clockspire before the frost. Only it opens the spire. -V'",
            nextEvent = 22
        },
        [180] = {
            type = "explore",
            chance = 50,
            text = "You search between the tents.",
            enemies = {
                { ids = {59}, weight = 3 },
                { ids = {59, 60}, weight = 2 },
                { ids = {56}, weight = 1 }
            },
            finds = {
                { items = {"Steel ingot"}, text = "A steel ingot, meant for a battering ram.", weight = 1 },
                { items = {"Mutton stew"}, text = "A pot of stew, still warm. Nobody will miss it.", weight = 2 },
                { gold = 18, text = "A breaker's purse, dropped in the mud.", weight = 2 },
                { text = "Cold ashes and broken picks.", weight = 2 }
            },
            nextEvent = 22
        },
        [213] = {
            type = "minigame",
            game = "lockpick",
            level = 4,
            flag = "chest_c7a",
            loot = "keep_chest",
            title = "Vosk's chest",
            text = "Vosk's pay chest, iron-bound, under his map table.",
            nextEvent = 22
        },
        [30] = {
            type = "branch",
            ifFlag = "met_brannoc",
            onTrue = 32,
            onFalse = 31
        },
        [31] = {
            type = "dialogue",
            setFlag = "met_brannoc",
            text = "Bunks in neat rows, blankets folded. Pale knights sit on them, polishing swords that aren't there.",
            nextEvent = 33
        },
        [32] = {
            type = "decision",
            npc = "brannoc",
            question = "Barracks. The ghosts watch you.",
            options = {
                { text = "Trial of steel", nextEvent = 140, ifNotFlag = "trial_steel" },
                { text = "Trial of mercy", nextEvent = 139, ifNotFlag = "trial_mercy" },
                { text = "Trial of the oath", nextEvent = 146, ifNotFlag = "trial_oath" },
                { text = "Talk", nextEvent = 36 },
                { text = "Outer Bailey", nextEvent = 22 },
                { text = "Armory", nextEvent = 40 }
            }
        },
        [33] = {
            type = "dialogue",
            npc = "brannoc",
            text = "A broad ghost stands. 'Sergeant Brannoc. You wear the captain's face. Lots of things do, these days.'",
            nextEvent = 34
        },
        [34] = {
            type = "dialogue",
            npc = "brannoc",
            setFlag = "trials_quest",
            text = "'Pass the three trials of the Order, and the gate is yours. Steel, mercy and the oath.'",
            nextEvent = 32
        },
        [35] = {
            type = "dialogue",
            npc = "brannoc",
            text = "'Steel, mercy and the oath. The captain wrote them himself, the day the Order swore.'",
            nextEvent = 32
        },
        [36] = {
            type = "branch",
            ifFlag = "trials_done",
            onTrue = 37,
            onFalse = 38
        },
        [37] = {
            type = "dialogue",
            npc = "brannoc",
            text = "'The lads feel better with you here, sir. Even if you don't remember their names.'",
            nextEvent = 32
        },
        [38] = {
            type = "branch",
            ifFlag = "trial_cruel",
            onTrue = 39,
            onFalse = 35
        },
        [39] = {
            type = "dialogue",
            npc = "brannoc",
            text = "Brannoc won't look at you. 'The gate stays barred. Find your own way in, stranger.'",
            nextEvent = 32
        },
        [139] = {
            type = "branch",
            ifFlag = "trial_cruel",
            onTrue = 39,
            onFalse = 143
        },
        [140] = {
            type = "dialogue",
            npc = "brannoc",
            text = "'Steel first.' Two knights rise from their bunks and draw pale blades. 'Don't hold back, sir.'",
            nextEvent = 141
        },
        [141] = {
            type = "combat",
            enemyIds = {56, 56},
            onVictory = 142,
            onDefeat = "game_over",
            onFlee = 32
        },
        [142] = {
            type = "dialogue",
            npc = "brannoc",
            setFlag = "trial_steel",
            text = "The knights bow and sit down again. 'Good. The captain fought just like that. Badly, but bravely.'",
            nextEvent = 149
        },
        [143] = {
            type = "dialogue",
            npc = "brannoc",
            text = "Two ghosts drag in a boy in a brass mask, shaking. 'A breaker. Caught him in the well. Your call.'",
            nextEvent = 144
        },
        [144] = {
            type = "decision",
            question = "The boy waits for the blade.",
            options = {
                { text = "Let him go", nextEvent = 145 },
                { text = "Strike him down", nextEvent = 148 }
            }
        },
        [145] = {
            type = "dialogue",
            npc = "brannoc",
            setFlag = "trial_mercy",
            text = "You cut his ropes. He runs. Brannoc nods slowly. 'The captain never killed the beaten. Mercy, passed.'",
            nextEvent = 149
        },
        [146] = {
            type = "decision",
            npc = "brannoc",
            question = "'Finish the oath. Wind the clock...'",
            options = {
                { text = "...keep the gate", nextEvent = 147 },
                { text = "...wake the dead", nextEvent = 151 },
                { text = "...take the gold", nextEvent = 151 }
            }
        },
        [147] = {
            type = "dialogue",
            npc = "brannoc",
            setFlag = "trial_oath",
            text = "Every ghost in the room says it with you: 'Wind the clock, keep the gate.' Brannoc's voice cracks.",
            nextEvent = 152
        },
        [148] = {
            type = "dialogue",
            npc = "brannoc",
            setFlag = "trial_cruel",
            text = "The boy falls. The barracks go cold. 'The captain would never...' Brannoc turns away. 'Failed.'",
            nextEvent = 32
        },
        [149] = {
            type = "branch",
            ifFlag = "trial_steel",
            onTrue = 153,
            onFalse = 32
        },
        [151] = {
            type = "dialogue",
            npc = "brannoc",
            text = "'No. Not those words.' Brannoc shakes his head. 'Ask the quartermaster. He never forgets.'",
            nextEvent = 32
        },
        [152] = {
            type = "dialogue",
            npc = "brannoc",
            setFlag = "mem_oath",
            text = "'You remember the words. Not the man yet, maybe. But the words.'",
            nextEvent = 149
        },
        [153] = {
            type = "branch",
            ifFlag = "trial_mercy",
            onTrue = 154,
            onFalse = 32
        },
        [154] = {
            type = "branch",
            ifFlag = "trial_oath",
            onTrue = 155,
            onFalse = 32
        },
        [155] = {
            type = "reward",
            npc = "brannoc",
            setFlag = "trials_done",
            questDone = "Brannoc's trials",
            items = {"Ghost cloak"},
            exp = 150,
            text = "Brannoc kneels, and the barracks kneel with him. 'Captain. The inner gate is open to you.'",
            nextEvent = 32
        },
        [40] = {
            type = "branch",
            ifFlag = "met_gage",
            onTrue = 42,
            onFalse = 41
        },
        [41] = {
            type = "dialogue",
            setFlag = "met_gage",
            text = "Racks of rusty pikes, and a cold forge. A thin ghost counts arrows into a barrel, over and over.",
            nextEvent = 43
        },
        [42] = {
            type = "decision",
            npc = "gage",
            question = "The Armory. 'Next!'",
            options = {
                { text = "Forge", nextEvent = 48 },
                { text = "Trade", nextEvent = 161 },
                { text = "Set a gem", nextEvent = 211 },
                { text = "Talk", nextEvent = 49 },
                { text = "Barracks", nextEvent = 30 },
                { text = "Outer Bailey", nextEvent = 22 }
            }
        },
        [43] = {
            type = "dialogue",
            npc = "gage",
            text = "'Gage, quartermaster. Sign for what you take. Wind the clock, keep the gate. Next!'",
            nextEvent = 44
        },
        [44] = {
            type = "branch",
            ifFlag = "hale_trust",
            onTrue = 45,
            onFalse = 46
        },
        [45] = {
            type = "dialogue",
            npc = "gage",
            setFlag = "gage_trust",
            text = "He squints at your blade. 'Good smithing on that. A friend of smiths is a friend of mine.'",
            nextEvent = 42
        },
        [46] = {
            type = "branch",
            ifFlag = "brann_trust",
            onTrue = 45,
            onFalse = 47
        },
        [47] = {
            type = "branch",
            ifFlag = "corra_trust",
            onTrue = 45,
            onFalse = 42
        },
        [48] = {
            type = "branch",
            ifFlag = "gage_trust",
            onTrue = 164,
            onFalse = 163
        },
        [49] = {
            type = "branch",
            ifFlag = "gage_done",
            onTrue = 156,
            onFalse = 157
        },
        [150] = {
            type = "reward",
            npc = "gage",
            setFlag = "gage_done",
            questDone = "The cold forge",
            removeItems = {{"Steel ingot", 2}},
            items = {"Warden plate"},
            exp = 90,
            text = "Gage feeds the steel to the forge. Blue fire roars up. He hands you a coat of plate.",
            nextEvent = 175
        },
        [156] = {
            type = "dialogue",
            npc = "gage",
            text = "'Forge is hot, stock is counted. Wind the clock, keep the gate. Next!'",
            nextEvent = 42
        },
        [157] = {
            type = "branch",
            ifFlag = "forge_quest",
            onTrue = 158,
            onFalse = 159
        },
        [158] = {
            type = "branch",
            ifItem = "Steel ingot",
            ifCount = 2,
            onTrue = 150,
            onFalse = 162
        },
        [159] = {
            type = "dialogue",
            npc = "gage",
            setFlag = "forge_quest",
            text = "'Forge went cold with the clock. Two steel ingots and I can light it with ghost fire.'",
            nextEvent = 286
        },

        -- Already carrying what was asked for: hand it in right away
        [286] = {
            type = "branch",
            ifItem = "Steel ingot",
            ifCount = 2,
            onTrue = 150,
            onFalse = 42
        },
        [161] = {
            type = "shop",
            npc = "gage",
            trader = "gage",
            text = "'Order stock. Gold only, the dead take gold. Don't ask me why.'",
            nextEvent = 42
        },
        [162] = {
            type = "dialogue",
            npc = "gage",
            text = "'Two steel ingots, sir. The breakers in the bailey carry them for their rams.'",
            nextEvent = 42
        },
        [163] = {
            type = "forge",
            npc = "gage",
            text = "'The forge is cold. Up to +2 on embers. Bring steel and I'll light it proper.'",
            question = "'Sign here. What is it?'",
            maxLevel = 2,
            nextEvent = 42
        },
        [164] = {
            type = "forge",
            npc = "gage",
            text = "The forge roars blue with ghost fire. 'Up to +3, sir. Like the old days.'",
            question = "'Sign here. What is it?'",
            maxLevel = 3,
            nextEvent = 42
        },
        [175] = {
            type = "dialogue",
            npc = "gage",
            setFlag = "gage_trust",
            text = "'Forge is yours now, sir. Up to +3, any day.'",
            nextEvent = 42
        },
        [211] = {
            type = "socket",
            npc = "gage",
            gold = 35,
            text = "'Gems in the hilt? The captain liked a garnet. Thirty-five.'",
            question = "Set a gem in what?",
            nextEvent = 42
        },
        [50] = {
            type = "branch",
            ifFlag = "met_ramparts",
            onTrue = 52,
            onFalse = 51
        },
        [51] = {
            type = "dialogue",
            setFlag = "met_ramparts",
            text = "Wind howls along the walls. Frost on every stone. A stone beast on a merlon turns its head.",
            nextEvent = 53
        },
        [52] = {
            type = "decision",
            question = "The Ramparts. Ice and wind.",
            options = {
                { text = "Beacon tower", nextEvent = 55, ifNotFlag = "mem_banner" },
                { text = "Tower chest", nextEvent = 214, ifNotFlag = "chest_c7b" },
                { text = "Walk the walls", nextEvent = 181 },
                { text = "Outer Bailey", nextEvent = 22 },
                { text = "Ridge Road", nextEvent = 3 }
            }
        },
        [53] = {
            type = "combat",
            enemyIds = {58},
            onVictory = 54,
            onDefeat = "game_over",
            onFlee = 52
        },
        [54] = {
            type = "dialogue",
            text = "The gargoyle cracks apart. Further along, the beacon tower stands dark against the snow.",
            nextEvent = 52
        },
        [55] = {
            type = "dialogue",
            text = "Ghost archers still hold the beacon tower. They nock pale arrows as you climb.",
            nextEvent = 105
        },
        [56] = {
            type = "dialogue",
            text = "Behind the cold beacon, a chest. In it, a folded banner: a lion holding a gear, in your colours.",
            nextEvent = 57
        },
        [57] = {
            type = "dialogue",
            setFlag = "mem_banner",
            text = "You remember raising it here, the morning the Order rode north. Rain, horns, a squire laughing.",
            nextEvent = 52
        },
        [105] = {
            type = "combat",
            enemyIds = {57, 57},
            onVictory = 56,
            onDefeat = "game_over",
            onFlee = 52
        },
        [181] = {
            type = "explore",
            chance = 50,
            text = "You walk the frozen walls.",
            enemies = {
                { ids = {58}, weight = 3 },
                { ids = {57}, weight = 2 },
                { ids = {58, 57}, weight = 1 }
            },
            finds = {
                { items = {"Stone shard"}, text = "A chip of gargoyle, still warm.", weight = 2 },
                { items = {"Steel ingot"}, text = "A steel ingot in an old arrow crate.", weight = 1 },
                { gold = 20, text = "A purse frozen into the ice.", weight = 1 },
                { text = "Snow, wind and empty arrow slits.", weight = 2 }
            },
            nextEvent = 52
        },
        [214] = {
            type = "minigame",
            game = "lockpick",
            level = 4,
            flag = "chest_c7b",
            loot = "tower_chest",
            title = "Tower chest",
            text = "An archers' chest, frozen to the floor of a tower. The lock is rimed with ice.",
            nextEvent = 52
        },
        [60] = {
            type = "branch",
            ifFlag = "met_cistern",
            onTrue = 62,
            onFalse = 61
        },
        [61] = {
            type = "dialogue",
            setFlag = "met_cistern",
            text = "Stairs go down into black water. Arches, chains, and something moving under the surface.",
            nextEvent = 62
        },
        [62] = {
            type = "decision",
            question = "The Cistern. Water drips.",
            options = {
                { text = "Call for Tobin", nextEvent = 63, ifFlag = "tobin_quest", ifNotFlag = "tobin_saved" },
                { text = "A dry niche", nextEvent = 66, ifNotFlag = "mem_letters" },
                { text = "Postern stair", nextEvent = 68, ifFlag = "postern_known" },
                { text = "Wade the tunnels", nextEvent = 182 },
                { text = "Ridge Road", nextEvent = 3 }
            }
        },
        [63] = {
            type = "dialogue",
            text = "A thin voice from a ledge: 'Here! Mind the leeches!' Something long slides toward you.",
            nextEvent = 106
        },
        [64] = {
            type = "dialogue",
            setFlag = "tobin_saved",
            text = "Tobin: cold and starving, but alive. He clings to your arm and won't let go.",
            nextEvent = 65
        },
        [65] = {
            type = "dialogue",
            setFlag = "postern_known",
            text = "He points into the dark. 'There's a stair back there, sir. Up into the keep. Mum won't believe me.'",
            nextEvent = 62
        },
        [66] = {
            type = "dialogue",
            text = "A strongbox in a dry niche, stamped with a lion. A pale knight stands over it. 'The captain's. Begone.'",
            nextEvent = 107
        },
        [67] = {
            type = "dialogue",
            setFlag = "mem_letters",
            text = "Your own hand: 'If I fall, keep the gate.' You remember writing it by candlelight.",
            nextEvent = 62
        },
        [68] = {
            type = "dialogue",
            text = "A narrow stair climbs inside the wall, slick with damp. At the top, a door into the keep.",
            nextEvent = 70
        },
        [69] = {
            type = "dialogue",
            text = "Inside the box, letters tied with a ribbon. To a squire. To a marshal. Never sent.",
            nextEvent = 67
        },
        [106] = {
            type = "combat",
            enemyIds = {61, 61},
            onVictory = 64,
            onDefeat = "game_over",
            onFlee = 62
        },
        [107] = {
            type = "combat",
            enemyIds = {56},
            onVictory = 69,
            onDefeat = "game_over",
            onFlee = 62
        },
        [182] = {
            type = "explore",
            chance = 50,
            text = "You wade through the flooded tunnels.",
            enemies = {
                { ids = {61}, weight = 3 },
                { ids = {61, 61}, weight = 1 },
                { ids = {56}, weight = 1 }
            },
            finds = {
                { items = {"Health Potion"}, text = "A potion in a drowned pack.", weight = 1 },
                { gold = 22, text = "Coins thrown in a well, long ago.", weight = 2 },
                { items = {"Mana Potion"}, text = "A blue vial on a ledge.", weight = 1 },
                { text = "Only black water and the drip.", weight = 2 }
            },
            nextEvent = 62
        },
        [70] = {
            type = "branch",
            ifFlag = "met_hall",
            onTrue = 72,
            onFalse = 71
        },
        [71] = {
            type = "dialogue",
            setFlag = "met_hall",
            text = "The great hall of Lionsgate. Long tables, a cold hearth, and a chair at the end carved with a lion.",
            nextEvent = 73
        },
        [72] = {
            type = "decision",
            question = "The Captain's Hall.",
            options = {
                { text = "Take the shield", nextEvent = 74, ifNotFlag = "has_lionshield" },
                { text = "The captain's chair", nextEvent = 75, ifNotFlag = "captain_memory" },
                { text = "The Lion Gate", nextEvent = 80 },
                { text = "Outer Bailey", nextEvent = 22 }
            }
        },
        [73] = {
            type = "dialogue",
            text = "Over the hearth hangs a shield, dented and polished: a lion holding a gear.",
            nextEvent = 72
        },
        [74] = {
            type = "reward",
            setFlag = "has_lionshield",
            items = {"Lion shield"},
            text = "You lift it down. It fits your arm as if it had never left it.",
            nextEvent = 72
        },
        [75] = {
            type = "branch",
            ifFlag = "mem_banner",
            onTrue = 76,
            onFalse = 79
        },
        [76] = {
            type = "branch",
            ifFlag = "mem_letters",
            onTrue = 77,
            onFalse = 79
        },
        [77] = {
            type = "branch",
            ifFlag = "mem_oath",
            onTrue = 78,
            onFalse = 79
        },
        [78] = {
            type = "reward",
            setFlag = "captain_memory",
            questDone = "The captain's memory",
            exp = 200,
            text = "You sit in the chair, and it all comes back: your name, your knights, the night Vell took your seal.",
            nextEvent = 130
        },
        [79] = {
            type = "dialogue",
            text = "You sit. Pieces come back, but not enough. A banner, a letter, the words... something is missing.",
            nextEvent = 72
        },
        [80] = {
            type = "decision",
            question = "The Lion Gate is ahead. Once you go, there is no way back.",
            options = {
                { text = "Go on", nextEvent = 81 },
                { text = "Not yet", nextEvent = 72 }
            }
        },
        [130] = {
            type = "dialogue",
            text = "'I was the first to fall,' you say aloud. Somewhere in the keep, a ghost starts to sing.",
            nextEvent = 131
        },
        [131] = {
            type = "branch",
            ifFlag = "isolde_peace",
            onTrue = 132,
            onFalse = 72
        },
        [132] = {
            type = "dialogue",
            text = "A shape by the hearth, faint as smoke: Isolde. 'Captain. The lion will know you now.'",
            nextEvent = 72
        },
        [81] = {
            type = "dialogue",
            text = "A yard atop the keep, open to the north. Before the great gate, a bronze lion as big as a cart.",
            nextEvent = 82
        },
        [82] = {
            type = "dialogue",
            text = "Its eyes light up, gear by gear. It rises with the sound of a clock being wound, and roars.",
            nextEvent = 83
        },
        [83] = {
            type = "branch",
            ifFlag = "trials_done",
            onTrue = 84,
            onFalse = 85
        },
        [84] = {
            type = "reward",
            health = 60,
            text = "Brannoc's ghosts file in behind you, pale blades raised. Their strength flows into you.",
            nextEvent = 85
        },
        [85] = {
            type = "decision",
            question = "The Bronze Lion blocks the gate.",
            options = {
                { text = "Raise the shield", nextEvent = 86, ifFlag = "has_lionshield" },
                { text = "Draw steel", nextEvent = 92 }
            }
        },
        [86] = {
            type = "branch",
            ifFlag = "captain_memory",
            onTrue = 87,
            onFalse = 90
        },
        [87] = {
            type = "dialogue",
            text = "You raise the shield and give the old command. The lion stops. Slowly, it lies down at your feet.",
            nextEvent = 88
        },
        [88] = {
            type = "reward",
            setFlag = "lion_peace",
            items = {"Lion key", "Lion's fang"},
            exp = 250,
            text = "A hatch opens in its mane: the Lion key, and a bronze fang ground into a blade.",
            nextEvent = 91
        },
        [89] = {
            type = "reward",
            items = {"Lion key"},
            text = "The lion sinks down, smoking. A hatch in its mane falls open: inside lies the Lion key.",
            nextEvent = 91
        },
        [90] = {
            type = "dialogue",
            setFlag = "lion_fought",
            text = "The lion sees the shield and stalls, gears grinding. But it doesn't know your voice. It strikes.",
            nextEvent = 109
        },
        [91] = {
            type = "dialogue",
            text = "The key is heavy brass, its bow shaped like a lion's head. It ticks faintly in your hand.",
            nextEvent = 93
        },
        [92] = {
            type = "dialogue",
            setFlag = "lion_fought",
            text = "You draw. The lion's mane flares out in blades, and its chest opens on a furnace glow.",
            nextEvent = 110
        },
        [93] = {
            type = "dialogue",
            text = "From the gate you see the north: snow peaks, and on the highest a needle of a tower. The Clockspire.",
            nextEvent = 94
        },
        [94] = {
            type = "dialogue",
            npc = "scavenger",
            text = "The scavenger climbs up, out of breath. 'The spire, sir. Vell is up there. Everyone says so.'",
            nextEvent = 95
        },
        [95] = {
            type = "branch",
            ifFlag = "captain_memory",
            onTrue = 96,
            onFalse = 97
        },
        [96] = {
            type = "dialogue",
            npc = "scavenger",
            text = "You call him by his name. He cries like a boy. 'Welcome back, Captain.'",
            nextEvent = 98
        },
        [97] = {
            type = "dialogue",
            npc = "scavenger",
            text = "'You'll remember, sir. Maybe up there. It's where it all started.'",
            nextEvent = 98
        },
        [98] = {
            type = "reward",
            npc = "scavenger",
            setFlag = "keep_done",
            questDone = "Lionsgate",
            exp = 120,
            reveal = "clockspire",
            text = "He points out the road along the ridge, north toward the Clockspire.",
            nextEvent = 99
        },
        [109] = {
            type = "combat",
            enemyIds = {64},
            boss = "lion",
            onVictory = 89,
            onDefeat = "game_over"
        },
        [110] = {
            type = "combat",
            enemyIds = {63},
            boss = "lion",
            onVictory = 89,
            onDefeat = "game_over"
        },
        -- Departure: the chapter only ends when you choose to leave; "Not yet" goes back
        -- to the inn hub and its "Road to the spire" option leaves later (closed places stay shut)
        [99] = {
            type = "decision",
            setFlag = "leave_c7",
            question = "The road ahead is open. Set out now, or finish your business here first?",
            options = {
                { text = "Set out", nextEvent = 250 },
                { text = "Not yet", nextEvent = 12 }
            }
        },
        [250] = {
            type = "chapter_end",
            text = "The Lion key is yours. The Clockspire waits in the snow.",
            nextChapter = 8,
            nextSubchapter = 0,
            startEvent = 0
        }
    }
}

-- Phase 1 lists all the chapter's events
do
    local ids = C1Chapters.CHAPTER_7.phases[1].events
    for id in pairs(C1Chapters.CHAPTER_7.events) do table.insert(ids, id) end
    table.sort(ids)
end

---------------------------------------------------------------------------
-- CHAPTER 8: "The Clockspire"  (CONTAINS SPOILERS: see also docs/WORLD.md)
--
-- Entered through chapter 7's chapter_end (99 -> startEvent 0): the player holds the Lion key.
-- Zoom map "spire" (C1Map, sheet mapSpire col 0), background spireBG, interiors per place
-- (gearsBG; the inn, the shop, the archive and the bells reuse older interiors), music per place
-- and for the boss (music.bosses.sorrel) in C1Main.
-- Story: the Clockspire, the tower of the Great Mechanism, stands half stopped. The clockmakers
-- of Tickhollow live under it. The Lion key opens its gate. The Iron Governor jams the great
-- gears; beating it opens the stair to the clockface. Winding the three governors makes the spire
-- tick again, which weakens the Unwound. On the clockface Vell escapes north with the seals while
-- Captain Sorrel blocks the way. Lisette's music box (with knows_lisette) makes Vell doubt.
--
-- Flags:
--   spire_arrived                                arrival (starts "The Clockspire")
--   met_mirren / met_oswin / met_pendulum / met_gears / met_quill / met_bells
--   gate_open / governor_down / stair_open       the way up
--   spire_quest -> gov_bridge + gov_gears + gov_bells -> spire_wound   quest "Wind the spire"
--   pilgrims_quest -> pilgrims_done              quest "Frozen pilgrims" (3 Pilgrim token)
--   cog_quest -> oswin_done                      quest "Oswin's cogs" (3 Spire cog)
--   oswin_trust                                  Oswin forges up to +3 (gage/hale/brann/corra_trust or the quest)
--   box_quest -> has_box -> knows_lisette, quill_done   quest "Lisette's music box"
--   read_ledger / chest_c8a / chest_c8b
--   vell_doubt                                   Vell heard the music box (carried to chapter 9)
--   sorrel_weak / sorrel_down                    the boss (half strength with spire_wound)
--   spire_done                                   quest "The Clockspire" (reveal north)
--
-- Event graph (ids). [cond] = the option only shows if met.
-- FROST ROAD: 0 -> 1 -> 2 -> 7 -> 3 {To the spire: 5 | Scavenger: 6 shop | Mile post: 210 bounty
--   | Search: 183 explore}  5 {Tickhollow: 10 | Oswin's Clocks: 40 | Pendulum Bridge: 50 | Frost Road: 3}
-- TICKHOLLOW: 10 branch [met_mirren: 12 | 11 -> 19 -> 12]
--   12 {Trade: 160 | Talk: 13 | Rest: 14 | Inn games: 215 | Back: 5}
--   13 {The spire: 16 -> 168 | The pilgrims [no pilgrims_done]: 17 branch [pilgrims_quest: 171
--      (3 tokens: 172 reward -> 174 | 173) | 169 -> 170 quest] | The masks: 18 | Never mind: 12}
--   14 branch [blessed: 165 free | 15 {Pay 15 gold: 167}] -> 166 rest -> 12
--   215 {Higher or Lower: 200 | Twenty-One: 212 | Dice: 216 | Darts: 217 (Mirren) | Back: 12}
-- OSWIN: 40 branch [met_oswin: 42 | 41 -> 43 -> 44/46/47/48 (any trust: 45 oswin_trust) -> 42]
--   42 {Forge: 49 branch [oswin_trust: 164 +3 | 163 +2] | Trade: 161 | Set a gem: 211 | Talk: 150}
--   150 {The way in: 151 -> 155 | Spire cogs: 152 branch [cog_quest: 156 (3 cogs: 158 -> 176 | 159)
--      | 157] | The governors: 153 branch [spire_quest: 178 | 177 -> 179 quest] | Vell: 154}
-- PENDULUM (cold): 50 branch [met_pendulum: 52 | 51 -> 53 -> fight 105 (flee: 52) -> 54 -> 52]
--   52 {Wind the governor [spire_quest]: 55 -> fight 56 -> 57 (gov_bridge) -> 190 | Chain chest: 214
--      | Search: 181 explore | Spire Gate: 20 | Tickhollow: 10 | Frost Road: 3}
-- SPIRE GATE: 20 branch [gate_open: 22 | 21 -> 23 (Lion key: 24 -> fight 100 -> 25 gate_open | 29)]
--   22 {Gearworks: 30 | The Archive: 60 | Bell Chamber: 70 | Search: 184 explore | Pendulum Bridge: 50}
-- GEARWORKS (heat): 30 branch [met_gears: 32 | 31 -> 33 -> 32]
--   32 {The iron figure: 34 -> fight 120 (boss) -> 121 (governor_down) -> 122 (stair_open)
--      | Wind the governor: 35 branch [governor_down: 36 (gov_gears) -> 194 | 39] | Search: 180}
-- ARCHIVE: 60 branch [met_quill: 62 | 61 -> 63 -> 62]
--   62 {Talk: 64 {Vell: 140 | The masks: 141} | The music box: 65 branch [box_quest: 143
--      (Music box: 145 -> 147 knows_lisette -> 148 reward | 146) | 142 -> 144 quest]
--      | Read the ledgers: 66 -> 149}
-- BELLS (dark): 70 branch [met_bells: 72 | 71 -> 72]
--   72 {A dusty corner: 73 -> fight 106 -> 74 (Music box) | Wind the governor: 75 -> fight 107
--      -> 76 (gov_bells) -> 186 | Bell chest: 213 | Search: 182 | Up the stair [stair_open]: 80}
-- GOVERNORS: 190/194/186 branch gov_bridge -> gov_gears -> gov_bells -> 193/197/189 reward
--   (spire_wound), each chain back to its own place (52 / 32 / 72)
-- CLOCKFACE: 80 {Climb: 81 | Not yet: 72} 81 -> 82 -> 83 -> 84 branch [has_box: 85 branch
--   [knows_lisette: 86 {Play the music box: 87 -> 89 (vell_doubt) -> 90 | Stop her: 88}] ] -> 91
--   -> 92 branch [spire_wound: 93 -> fight 109 (half) | 94 -> fight 110] -> 95 -> 96 -> 97
--   -> 98 branch [vell_doubt: 130] -> 131 -> 132 (reveal north) -> 99 end -> chapter 9

C1Chapters.CHAPTER_8 = {
    id = 8,
    name = "The Clockspire",

    phases = {
        [1] = {
            name = "The Clockspire",
            background = "spireBG",
            events = {}  -- filled below with every id in events
        }
    },

    -- Places of the "spire" map (C1Map) -> events
    places = {
        frostroad = {0, 1, 2, 3, 5, 6, 7, 210, 183},
        tickhollow = {10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 160, 165, 166, 167, 168, 169, 170, 171, 172, 173, 174, 200, 212, 215, 216, 217, 240, 286},
        oswinshop = {40, 41, 42, 43, 44, 45, 46, 47, 48, 49, 150, 151, 152, 153, 154, 155, 156, 157, 158, 159, 161, 163, 164, 176, 177, 178, 179, 211, 287},
        pendulum = {50, 51, 52, 53, 54, 55, 56, 57, 105, 181, 214, 190, 191, 192, 193},
        spiregate = {20, 21, 22, 23, 24, 25, 29, 100, 184},
        gearworks = {30, 31, 32, 33, 34, 35, 36, 39, 120, 121, 122, 180, 194, 195, 196, 197},
        archive = {60, 61, 62, 63, 64, 65, 66, 140, 141, 142, 143, 144, 145, 146, 147, 148, 149, 288},
        bellchamber = {70, 71, 72, 73, 74, 75, 76, 106, 107, 182, 213, 186, 187, 188, 189},
        clockface = {80, 81, 82, 83, 84, 85, 86, 87, 88, 89, 90, 91, 92, 93, 94, 95, 96, 97, 98, 109, 110, 130, 131, 132, 99},
    },

    -- Interiors: their own background (Chapters:GetBackground)
    backgrounds = {tickhollow = "lanternBG", oswinshop = "workshopBG", archive = "guildBG", gearworks = "gearsBG", bellchamber = "gearsBG"},

    -- Shut once you choose to leave (Chapters:IsClosed): no going back to the final boss
    closed = {clockface = "leave_c8"},

    -- Fast travel from the map: place -> entry event (the clockface has none)
    hubs = {
        frostroad = 3,
        tickhollow = 10,
        oswinshop = 40,
        pendulum = 50,
        spiregate = 20,
        gearworks = 30,
        archive = 60,
        bellchamber = 70,
    },

    -- Zone hazards (Chapters.HAZARDS): wind on the bridge (WARM), the red-hot gears (COOL) and the
    -- black bell chamber (LIGHT; Vell's lens)
    hazards = {
        pendulum = "cold",
        gearworks = "heat",
        bellchamber = "dark",
    },

    -- Journal (A on the map). Hints <= 2 lines of 31
    quests = {
        {
            name = "The Clockspire",
            start = "spire_arrived",
            done = "spire_done",
            hints = {
                { ifFlag = "stair_open", text = "Climb to the clockface from the Bell Chamber.", place = "bellchamber" },
                { ifFlag = "gate_open", text = "Something jams the gears in the Gearworks.", place = "gearworks" },
                { ifFlag = "met_oswin", text = "Open the Spire Gate, past the bridge.", place = "spiregate" },
                { text = "Ask the clockmakers how to get in.", place = "oswinshop" }
            },
            doneText = "Vell fled north with the seals."
        },
        {
            name = "Wind the spire",
            start = "spire_quest",
            done = "spire_wound",
            hints = {
                { ifNotFlag = "gov_bridge", text = "Wind the governor on Pendulum Bridge.", place = "pendulum" },
                { ifNotFlag = "gov_gears", text = "Wind the governor in the Gearworks.", place = "gearworks" },
                { text = "Wind the governor in the Bell Chamber.", place = "bellchamber" }
            },
            doneText = "The spire ticks again."
        },
        {
            name = "Frozen pilgrims",
            start = "pilgrims_quest",
            done = "pilgrims_done",
            hints = {
                { ifItem = "Pilgrim token", ifCount = 3, text = "You have 3 tokens. Take them to Mirren.", place = "tickhollow" },
                { text = "Find 3 pilgrim tokens in the snow.", place = "pendulum" }
            },
            doneText = "The pilgrims are going home."
        },
        {
            name = "Oswin's cogs",
            start = "cog_quest",
            done = "oswin_done",
            hints = {
                { ifItem = "Spire cog", ifCount = 3, text = "You have 3 spire cogs. Take them to Oswin.", place = "oswinshop" },
                { text = "Living gears carry spire cogs.", place = "gearworks" }
            },
            doneText = "Oswin has his tools again."
        },
        {
            name = "Lisette's music box",
            start = "box_quest",
            done = "quill_done",
            hints = {
                { ifItem = "Music box", text = "Take the music box to Quill.", place = "archive" },
                { text = "Find the music box in the Bell Chamber.", place = "bellchamber" }
            },
            doneText = "Quill finished the inventory."
        },
    },

    events = {
        [0] = {
            type = "dialogue",
            setFlag = "spire_arrived",
            text = "The ridge road climbs into the snow. Ahead, on the highest peak, a needle of black iron: the Clockspire.",
            nextEvent = 1
        },
        [1] = {
            type = "dialogue",
            text = "Its great dial faces the valley. The hands are still. Now and then, deep inside, something ticks once.",
            nextEvent = 2
        },
        [2] = {
            type = "dialogue",
            npc = "scavenger",
            text = "The scavenger catches up, stamping the cold out of his boots. 'Vell's up there, sir. With every seal.'",
            nextEvent = 7
        },
        [3] = {
            type = "decision",
            question = "Frost Road. The spire above.",
            options = {
                { text = "To the spire", nextEvent = 5 },
                { text = "Scavenger", nextEvent = 6 },
                { text = "Mile post", nextEvent = 210 },
                { text = "Search the drifts", nextEvent = 183 }
            }
        },
        [5] = {
            type = "decision",
            question = "Roads under the spire.",
            options = {
                { text = "Tickhollow", nextEvent = 10 },
                { text = "Oswin's Clocks", nextEvent = 40 },
                { text = "Pendulum Bridge", nextEvent = 50 },
                { text = "Frost Road", nextEvent = 3 }
            }
        },
        [6] = {
            type = "shop",
            npc = "scavenger",
            trader = "scavenger",
            text = "'Last shop before the clouds, sir. Prices go up with the road.'",
            nextEvent = 3
        },
        [7] = {
            type = "dialogue",
            npc = "scavenger",
            text = "'There's a village under the spire, Tickhollow. Clockmakers. They'll know a way in.'",
            nextEvent = 3
        },
        [210] = {
            type = "minigame",
            game = "bounty",
            board = "spire",
            text = "A mile post plastered with frozen notices. Some are years old.",
            nextEvent = 3
        },
        [183] = {
            type = "explore",
            chance = 50,
            text = "You dig through the drifts by the road.",
            enemies = {
                { ids = {67}, weight = 3 },
                { ids = {67, 67}, weight = 1 },
                { ids = {68}, weight = 1 }
            },
            finds = {
                { items = {"Pilgrim token"}, text = "A frozen hand still clutches a pilgrim's token.", weight = 2 },
                { items = {"Pilgrim bread"}, text = "A loaf in a lost pack, hard as stone.", weight = 2 },
                { gold = 20, text = "A purse under the snow.", weight = 1 },
                { text = "Snow, and more snow.", weight = 2 }
            },
            nextEvent = 3
        },
        [10] = {
            type = "branch",
            ifFlag = "met_mirren",
            onTrue = 12,
            onFalse = 11
        },
        [11] = {
            type = "dialogue",
            setFlag = "met_mirren",
            text = "Crooked houses huddle under the spire. Every door has a clock on it, every clock stopped at twelve.",
            nextEvent = 19
        },
        [12] = {
            type = "decision",
            npc = "mirren",
            question = "The Stopped Clock. A fire.",
            options = {
                { text = "Trade", nextEvent = 160 },
                { text = "Talk", nextEvent = 13 },
                { text = "Rest", nextEvent = 14 },
                { text = "Inn games", nextEvent = 215 },
                { text = "Road north", nextEvent = 250, ifFlag = "leave_c8" },
                { text = "Your chest", nextEvent = 240 },
                { text = "Back", nextEvent = 5 }
            }
        },
        -- Inn chest (type "stash", Scripts/Core/Stash.lua): the same contents in every inn
        [240] = {
            type = "stash",
            text = "Your chest. Every inn keeps it in the same strongroom.",
            nextEvent = 12
        },
        [13] = {
            type = "decision",
            npc = "mirren",
            question = "'Go on, I'm listening.'",
            options = {
                { text = "The spire", nextEvent = 16 },
                { text = "The pilgrims", nextEvent = 17, ifNotFlag = "pilgrims_done" },
                { text = "The masks", nextEvent = 18 },
                { text = "Never mind", nextEvent = 12 }
            }
        },
        [14] = {
            type = "branch",
            ifFlag = "blessed",
            onTrue = 165,
            onFalse = 15
        },
        [15] = {
            type = "decision",
            npc = "mirren",
            question = "'Fifteen for a bed by the fire.'",
            options = {
                { text = "Pay 15 gold", nextEvent = 167, ifGold = 15 },
                { text = "Never mind", nextEvent = 12 }
            }
        },
        [16] = {
            type = "dialogue",
            npc = "mirren",
            text = "'The spire kept the valley's time. When it stopped, our clocks stopped with it, and the dead got restless.'",
            nextEvent = 168
        },
        [17] = {
            type = "branch",
            ifFlag = "pilgrims_quest",
            onTrue = 171,
            onFalse = 169
        },
        [18] = {
            type = "dialogue",
            npc = "mirren",
            text = "'Masks came through in autumn, wagons of them. Up to the spire. Nobody's come down since.'",
            nextEvent = 13
        },
        [19] = {
            type = "dialogue",
            npc = "mirren",
            text = "The inn is the Stopped Clock. A round woman wipes the bar. 'Mirren. Sit, before you freeze to it.'",
            nextEvent = 12
        },
        [160] = {
            type = "shop",
            npc = "mirren",
            trader = "mirren",
            text = "'Cider, bread, wool. And whatever the pilgrims left.'",
            nextEvent = 12
        },
        [165] = {
            type = "dialogue",
            npc = "mirren",
            text = "Mirren sees the chapel mark on you. 'No charge for the blessed. Bed's by the chimney.'",
            nextEvent = 166
        },
        [166] = {
            type = "rest",
            npc = "mirren",
            text = "You sleep under a stopped clock. Once, near dawn, it ticks.",
            nextEvent = 12
        },
        [167] = {
            type = "reward",
            npc = "mirren",
            gold = -15,
            text = "You pay. The bed is narrow and the chimney roars all night.",
            nextEvent = 166
        },
        [168] = {
            type = "dialogue",
            npc = "mirren",
            text = "'Old Oswin up the lane built half its gears. If anyone knows the way in, it's him.'",
            nextEvent = 13
        },
        [169] = {
            type = "dialogue",
            npc = "mirren",
            text = "'Pilgrims came every winter to hear the spire chime. This year the snow took them on the road.'",
            nextEvent = 170
        },
        [170] = {
            type = "dialogue",
            npc = "mirren",
            setFlag = "pilgrims_quest",
            text = "'Each one carried a brass token. Bring three back, so I can send them home to their families.'",
            nextEvent = 286
        },

        -- Already carrying what was asked for: hand it in right away
        [286] = {
            type = "branch",
            ifItem = "Pilgrim token",
            ifCount = 3,
            onTrue = 172,
            onFalse = 13
        },
        [171] = {
            type = "branch",
            ifItem = "Pilgrim token",
            ifCount = 3,
            onTrue = 172,
            onFalse = 173
        },
        [172] = {
            type = "reward",
            npc = "mirren",
            setFlag = "pilgrims_done",
            questDone = "Frozen pilgrims",
            removeItems = {{"Pilgrim token", 3}},
            items = {"Hearth charm"},
            gold = 60,
            exp = 110,
            text = "Mirren holds the tokens to the fire, one by one. Then she ties her own charm round your neck.",
            nextEvent = 174
        },
        [173] = {
            type = "dialogue",
            npc = "mirren",
            text = "'Three tokens. The drifts on the Frost Road, and the bridge. The snow keeps what it takes.'",
            nextEvent = 13
        },
        [174] = {
            type = "dialogue",
            npc = "mirren",
            text = "'My grandmother's. It's kept three Mirrens warm. It can keep one soldier.'",
            nextEvent = 13
        },
        [200] = {
            type = "minigame",
            game = "cards",
            patron = true,
            text = "A clockmaker shuffles with tweezer fingers. 'Sixteen a hand. Higher or lower.'",
            bet = 16,
            nextEvent = 215
        },
        [212] = {
            type = "minigame",
            game = "twentyone",
            patron = true,
            text = "An apprentice deals on a crate. 'Twenty-One. Sixteen a hand.'",
            bet = 16,
            nextEvent = 215
        },
        [215] = {
            type = "decision",
            question = "Clockmakers play by the fire.",
            options = {
                { text = "Higher or Lower", nextEvent = 200, ifGold = 16 },
                { text = "Twenty-One", nextEvent = 212, ifGold = 16 },
                { text = "Dice: Farkle", nextEvent = 216, ifGold = 16 },
                { text = "Darts", nextEvent = 217, ifGold = 14 },
                { text = "Back", nextEvent = 12 }
            }
        },
        [216] = {
            type = "minigame",
            game = "dice",
            patron = true,
            text = "An old winder rattles the dice. 'Farkle. Sixteen a game.'",
            bet = 16,
            nextEvent = 215
        },
        [217] = {
            type = "minigame",
            npc = "mirren",
            game = "darts",
            text = "Mirren takes the darts off the clock face. 'Fourteen a round.'",
            bet = 14,
            nextEvent = 215
        },
        [40] = {
            type = "branch",
            ifFlag = "met_oswin",
            onTrue = 42,
            onFalse = 41
        },
        [41] = {
            type = "dialogue",
            setFlag = "met_oswin",
            text = "A shop full of clocks, every one stopped. An old man with a lens in one eye files a tiny gear.",
            nextEvent = 43
        },
        [42] = {
            type = "decision",
            npc = "oswin",
            question = "Oswin's Clocks. Tick, tick.",
            options = {
                { text = "Forge", nextEvent = 49 },
                { text = "Trade", nextEvent = 161 },
                { text = "Set a gem", nextEvent = 211 },
                { text = "Talk", nextEvent = 150 },
                { text = "Tickhollow", nextEvent = 10 },
                { text = "Pendulum Bridge", nextEvent = 50 }
            }
        },
        [43] = {
            type = "dialogue",
            npc = "oswin",
            text = "'Oswin. I built the spire's bells, forty years ago. And you have a Lion key. Well, well.'",
            nextEvent = 44
        },
        [44] = {
            type = "branch",
            ifFlag = "gage_trust",
            onTrue = 45,
            onFalse = 46
        },
        [45] = {
            type = "dialogue",
            npc = "oswin",
            setFlag = "oswin_trust",
            text = "He turns your blade in the light. 'Good hands made this. I'll work my best for you.'",
            nextEvent = 42
        },
        [46] = {
            type = "branch",
            ifFlag = "hale_trust",
            onTrue = 45,
            onFalse = 47
        },
        [47] = {
            type = "branch",
            ifFlag = "brann_trust",
            onTrue = 45,
            onFalse = 48
        },
        [48] = {
            type = "branch",
            ifFlag = "corra_trust",
            onTrue = 45,
            onFalse = 42
        },
        [49] = {
            type = "branch",
            ifFlag = "oswin_trust",
            onTrue = 164,
            onFalse = 163
        },
        [150] = {
            type = "decision",
            npc = "oswin",
            question = "'Ask, then. Time is short.'",
            options = {
                { text = "The way in", nextEvent = 151 },
                { text = "Spire cogs", nextEvent = 152, ifNotFlag = "oswin_done" },
                { text = "The governors", nextEvent = 153, ifNotFlag = "spire_wound" },
                { text = "Vell", nextEvent = 154 },
                { text = "Never mind", nextEvent = 42 }
            }
        },
        [151] = {
            type = "dialogue",
            npc = "oswin",
            text = "'The Lion key opens the gate, past Pendulum Bridge. Inside: the gearworks, the archive, the bells.'",
            nextEvent = 155
        },
        [152] = {
            type = "branch",
            ifFlag = "cog_quest",
            onTrue = 156,
            onFalse = 157
        },
        [153] = {
            type = "branch",
            ifFlag = "spire_quest",
            onTrue = 178,
            onFalse = 177
        },
        [154] = {
            type = "dialogue",
            npc = "oswin",
            text = "'Vell was my best student. Brilliant. Then her girl died, and she stopped listening to anyone.'",
            nextEvent = 150
        },
        [155] = {
            type = "dialogue",
            npc = "oswin",
            text = "'The way to the clockface is through the bells. But the great gears are jammed. Something holds them.'",
            nextEvent = 150
        },
        [156] = {
            type = "branch",
            ifItem = "Spire cog",
            ifCount = 3,
            onTrue = 158,
            onFalse = 159
        },
        [157] = {
            type = "dialogue",
            npc = "oswin",
            setFlag = "cog_quest",
            text = "'My tools are spire-made, and they're worn out. Bring me three spire cogs. The living gears carry them.'",
            nextEvent = 287
        },

        -- Already carrying what was asked for: hand it in right away
        [287] = {
            type = "branch",
            ifItem = "Spire cog",
            ifCount = 3,
            onTrue = 158,
            onFalse = 150
        },
        [158] = {
            type = "reward",
            npc = "oswin",
            setFlag = "oswin_done",
            questDone = "Oswin's cogs",
            removeItems = {{"Spire cog", 3}},
            items = {"Clockhand"},
            exp = 110,
            text = "Oswin works all night. At dawn he hands you a blade made from a clock's minute hand.",
            nextEvent = 176
        },
        [159] = {
            type = "dialogue",
            npc = "oswin",
            text = "'Three cogs. Living gears roll about the spire gate and the gearworks. Mind their teeth.'",
            nextEvent = 150
        },
        [161] = {
            type = "shop",
            npc = "oswin",
            trader = "oswin",
            text = "'Clockwork, mostly. And one axe a hunter never paid for.'",
            nextEvent = 42
        },
        [163] = {
            type = "forge",
            npc = "oswin",
            text = "'I'm a clockmaker, not a smith. Up to +2, and fine work.'",
            question = "'What shall I tune?'",
            maxLevel = 2,
            nextEvent = 42
        },
        [164] = {
            type = "forge",
            npc = "oswin",
            text = "He opens a drawer of spire steel. 'For you, up to +3.'",
            question = "'What shall I tune?'",
            maxLevel = 3,
            nextEvent = 42
        },
        [176] = {
            type = "dialogue",
            npc = "oswin",
            setFlag = "oswin_trust",
            text = "'And now I have tools again. Bring me anything. Up to +3.'",
            nextEvent = 150
        },
        [177] = {
            type = "dialogue",
            npc = "oswin",
            text = "'Three governors keep the spire's time: on the bridge, in the gearworks and in the bell chamber.'",
            nextEvent = 179
        },
        [178] = {
            type = "dialogue",
            npc = "oswin",
            text = "'Each governor has a crank. Turn it till the bell inside rings. Mind your fingers.'",
            nextEvent = 150
        },
        [179] = {
            type = "dialogue",
            npc = "oswin",
            setFlag = "spire_quest",
            text = "'Wind all three and the spire will tick again. The masks hate the tick. It hurts them, somehow.'",
            nextEvent = 150
        },
        [211] = {
            type = "socket",
            npc = "oswin",
            gold = 40,
            text = "'A gem? I set jewels in bearings all my life. Forty.'",
            question = "Set a gem in what?",
            nextEvent = 42
        },
        [50] = {
            type = "branch",
            ifFlag = "met_pendulum",
            onTrue = 52,
            onFalse = 51
        },
        [51] = {
            type = "dialogue",
            setFlag = "met_pendulum",
            text = "A bridge of iron chains over a chasm. Under it swings a pendulum as big as a house, slow and silent.",
            nextEvent = 53
        },
        [52] = {
            type = "decision",
            question = "Pendulum Bridge. Wind howls.",
            options = {
                { text = "Wind the governor", nextEvent = 55, ifFlag = "spire_quest", ifNotFlag = "gov_bridge" },
                { text = "Chain chest", nextEvent = 214, ifNotFlag = "chest_c8a" },
                { text = "Search the bridge", nextEvent = 181 },
                { text = "Spire Gate", nextEvent = 20 },
                { text = "Tickhollow", nextEvent = 10 },
                { text = "Frost Road", nextEvent = 3 }
            }
        },
        [53] = {
            type = "dialogue",
            text = "Ice crows burst from the chains, shrieking, and dive at you.",
            nextEvent = 105
        },
        [54] = {
            type = "dialogue",
            text = "The crows scatter into the fog. Halfway across, a brass box with a crank hangs off the rail.",
            nextEvent = 52
        },
        [55] = {
            type = "dialogue",
            text = "You crank. The governor groans, then clicks. Far below, the great pendulum stirs.",
            nextEvent = 56
        },
        [56] = {
            type = "combat",
            enemyIds = {67, 66},
            onVictory = 57,
            onDefeat = "game_over",
            onFlee = 52
        },
        [57] = {
            type = "dialogue",
            setFlag = "gov_bridge",
            text = "A spire warden came down the chains to stop you. Too late: the governor's bell rings once.",
            nextEvent = 190
        },
        [105] = {
            type = "combat",
            enemyIds = {67, 67},
            onVictory = 54,
            onDefeat = "game_over",
            onFlee = 52
        },
        [181] = {
            type = "explore",
            chance = 55,
            text = "You edge along the icy chains.",
            enemies = {
                { ids = {67}, weight = 3 },
                { ids = {67, 67}, weight = 2 },
                { ids = {66}, weight = 1 }
            },
            finds = {
                { items = {"Pilgrim token"}, text = "A pilgrim's token, frozen to a chain.", weight = 3 },
                { items = {"Spire cog"}, text = "A cog fallen from the spire, still turning.", weight = 1 },
                { gold = 24, text = "Coins in a crack, offerings to the bells.", weight = 1 },
                { text = "Only wind and the creak of chains.", weight = 2 }
            },
            nextEvent = 52
        },
        [214] = {
            type = "minigame",
            game = "lockpick",
            level = 5,
            flag = "chest_c8a",
            loot = "spire_chest",
            title = "Chain chest",
            text = "A pilgrim's chest, chained to the bridge so the wind won't take it.",
            nextEvent = 52
        },
        [190] = {
            type = "branch",
            ifFlag = "gov_bridge",
            onTrue = 191,
            onFalse = 52
        },
        [191] = {
            type = "branch",
            ifFlag = "gov_gears",
            onTrue = 192,
            onFalse = 52
        },
        [192] = {
            type = "branch",
            ifFlag = "gov_bells",
            onTrue = 193,
            onFalse = 52
        },
        [193] = {
            type = "reward",
            setFlag = "spire_wound",
            questDone = "Wind the spire",
            exp = 150,
            text = "The third bell. Through the walls, slow and heavy, the spire begins to tick. TOCK. TOCK.",
            nextEvent = 52
        },
        [20] = {
            type = "branch",
            ifFlag = "gate_open",
            onTrue = 22,
            onFalse = 21
        },
        [21] = {
            type = "dialogue",
            text = "The spire's gate: two leaves of black iron, and in the middle a keyhole shaped like a lion's head.",
            nextEvent = 23
        },
        [22] = {
            type = "decision",
            question = "Spire Gate. Inside, the gears.",
            options = {
                { text = "Gearworks", nextEvent = 30 },
                { text = "The Archive", nextEvent = 60 },
                { text = "Bell Chamber", nextEvent = 70 },
                { text = "Search the hall", nextEvent = 184 },
                { text = "Pendulum Bridge", nextEvent = 50 }
            }
        },
        [23] = {
            type = "branch",
            ifItem = "Lion key",
            ifCount = 1,
            onTrue = 24,
            onFalse = 29
        },
        [24] = {
            type = "dialogue",
            text = "The key turns by itself, tick by tick. The gate opens, and two masks inside turn round.",
            nextEvent = 100
        },
        [25] = {
            type = "dialogue",
            setFlag = "gate_open",
            text = "The sentries fall. Beyond them, stairs go up into the dark, and the air smells of oil and cold iron.",
            nextEvent = 22
        },
        [29] = {
            type = "dialogue",
            text = "Without the Lion key, the gate won't even notice you.",
            nextEvent = 52
        },
        [100] = {
            type = "combat",
            enemyIds = {68, 69},
            onVictory = 25,
            onDefeat = "game_over",
            onFlee = 52
        },
        [184] = {
            type = "explore",
            chance = 55,
            text = "You search the gate hall.",
            enemies = {
                { ids = {65}, weight = 3 },
                { ids = {65, 65}, weight = 1 },
                { ids = {68}, weight = 2 },
                { ids = {68, 69}, weight = 1 }
            },
            finds = {
                { items = {"Spire cog"}, text = "A spire cog in a sentry's pouch.", weight = 2 },
                { items = {"Health Potion"}, text = "A potion in a guard box.", weight = 1 },
                { gold = 26, text = "A mask's dice money, left on a barrel.", weight = 1 },
                { text = "Oil stains and boot prints, all going up.", weight = 2 }
            },
            nextEvent = 22
        },
        [30] = {
            type = "branch",
            ifFlag = "met_gears",
            onTrue = 32,
            onFalse = 31
        },
        [31] = {
            type = "dialogue",
            setFlag = "met_gears",
            text = "A forest of turning gears, red-hot from the friction. Everything moves, but nothing goes anywhere.",
            nextEvent = 33
        },
        [32] = {
            type = "decision",
            question = "The Gearworks. Heat and noise.",
            options = {
                { text = "The iron figure", nextEvent = 34, ifNotFlag = "governor_down" },
                { text = "Wind the governor", nextEvent = 35, ifFlag = "spire_quest", ifNotFlag = "gov_gears" },
                { text = "Search the gears", nextEvent = 180 },
                { text = "Spire Gate", nextEvent = 22 },
                { text = "Bell Chamber", nextEvent = 70 }
            }
        },
        [33] = {
            type = "dialogue",
            text = "At the heart of it, a great iron figure is welded to the main axle. It holds the gears still.",
            nextEvent = 32
        },
        [34] = {
            type = "dialogue",
            text = "The figure lifts its head. Two red lamps light in its face. 'Time is stopped. By order of the Clockmaker.'",
            nextEvent = 120
        },
        [35] = {
            type = "branch",
            ifFlag = "governor_down",
            onTrue = 36,
            onFalse = 39
        },
        [36] = {
            type = "dialogue",
            setFlag = "gov_gears",
            text = "You crank, sweating in the heat. Somewhere above, a bell answers. The gears turn smoother.",
            nextEvent = 194
        },
        [39] = {
            type = "dialogue",
            text = "The governor's crank is behind the iron figure. It won't let you near.",
            nextEvent = 32
        },
        [120] = {
            type = "combat",
            enemyIds = {71},
            boss = true,
            onVictory = 121,
            onDefeat = "game_over",
            onFlee = 32
        },
        [121] = {
            type = "reward",
            setFlag = "governor_down",
            gold = 90,
            exp = 140,
            text = "The Iron Governor topples off the axle. All through the spire, gears groan and begin to turn.",
            nextEvent = 122
        },
        [122] = {
            type = "dialogue",
            setFlag = "stair_open",
            text = "Up through the bell chamber, a stair you could not see before swings into place. To the clockface.",
            nextEvent = 32
        },
        [180] = {
            type = "explore",
            chance = 55,
            text = "You climb between the hot gears.",
            enemies = {
                { ids = {65}, weight = 3 },
                { ids = {65, 65}, weight = 2 },
                { ids = {69}, weight = 1 }
            },
            finds = {
                { items = {"Spire cog"}, text = "A spire cog, worn loose from a gear.", weight = 3 },
                { items = {"Steel ingot"}, text = "A steel bar left by the masks.", weight = 1 },
                { gold = 22, text = "A winder's wages in an oily tin.", weight = 1 },
                { text = "Heat, noise and turning teeth.", weight = 2 }
            },
            nextEvent = 32
        },
        [194] = {
            type = "branch",
            ifFlag = "gov_bridge",
            onTrue = 195,
            onFalse = 32
        },
        [195] = {
            type = "branch",
            ifFlag = "gov_gears",
            onTrue = 196,
            onFalse = 32
        },
        [196] = {
            type = "branch",
            ifFlag = "gov_bells",
            onTrue = 197,
            onFalse = 32
        },
        [197] = {
            type = "reward",
            setFlag = "spire_wound",
            questDone = "Wind the spire",
            exp = 150,
            text = "The third bell. Through the walls, slow and heavy, the spire begins to tick. TOCK. TOCK.",
            nextEvent = 32
        },
        [60] = {
            type = "branch",
            ifFlag = "met_quill",
            onTrue = 62,
            onFalse = 61
        },
        [61] = {
            type = "dialogue",
            setFlag = "met_quill",
            text = "Shelves to the ceiling, ledgers of every clock in the valley. A brass clerk writes with three hands.",
            nextEvent = 63
        },
        [62] = {
            type = "decision",
            npc = "quill",
            question = "The Archive. Quill scribbles.",
            options = {
                { text = "Talk", nextEvent = 64 },
                { text = "The music box", nextEvent = 65, ifNotFlag = "quill_done" },
                { text = "Read the ledgers", nextEvent = 66, ifNotFlag = "read_ledger" },
                { text = "Spire Gate", nextEvent = 22 }
            }
        },
        [63] = {
            type = "dialogue",
            npc = "quill",
            text = "'Visitor. I am Quill, clerk of the spire. Mistress Vell built me. Please do not touch the shelves.'",
            nextEvent = 62
        },
        [64] = {
            type = "decision",
            npc = "quill",
            question = "'Ask. I keep every record.'",
            options = {
                { text = "Vell", nextEvent = 140 },
                { text = "The masks", nextEvent = 141 },
                { text = "Never mind", nextEvent = 62 }
            }
        },
        [65] = {
            type = "branch",
            ifFlag = "box_quest",
            onTrue = 143,
            onFalse = 142
        },
        [66] = {
            type = "dialogue",
            text = "The last page, in Vell's hand: 'Seven seals. The Heart of Ash. Wind it back, and she wakes.'",
            nextEvent = 149
        },
        [140] = {
            type = "dialogue",
            npc = "quill",
            text = "'Mistress Vell wrote here every night. Since the fever, she writes only one name. Lisette.'",
            nextEvent = 64
        },
        [141] = {
            type = "dialogue",
            npc = "quill",
            text = "'The Unwound obey Captain Sorrel. She winds them backwards, so they never tire. Nor rest.'",
            nextEvent = 64
        },
        [142] = {
            type = "dialogue",
            npc = "quill",
            text = "'My inventory is incomplete. Item four thousand and one: a music box. It was Lisette's.'",
            nextEvent = 144
        },
        [143] = {
            type = "branch",
            ifItem = "Music box",
            ifCount = 1,
            onTrue = 145,
            onFalse = 146
        },
        [144] = {
            type = "dialogue",
            npc = "quill",
            setFlag = "box_quest",
            text = "'It was lost in the bell chamber, the night the spire stopped. Bring it, please. I must finish my list.'",
            nextEvent = 288
        },

        -- Already carrying what was asked for: hand it in right away
        [288] = {
            type = "branch",
            ifItem = "Music box",
            ifCount = 1,
            onTrue = 145,
            onFalse = 62
        },
        [145] = {
            type = "dialogue",
            npc = "quill",
            text = "Quill winds the box. A thin tune plays: a lullaby. The clerk stops writing for the first time.",
            nextEvent = 147
        },
        [146] = {
            type = "dialogue",
            npc = "quill",
            text = "'The bell chamber. It is dark there now, and the bells are not empty.'",
            nextEvent = 62
        },
        [147] = {
            type = "dialogue",
            npc = "quill",
            setFlag = "knows_lisette",
            text = "'Lisette hummed this. Vell made it for her ninth birthday. She died on her tenth.'",
            nextEvent = 148
        },
        [148] = {
            type = "reward",
            npc = "quill",
            setFlag = "quill_done",
            questDone = "Lisette's music box",
            items = {"Vell's lens"},
            exp = 120,
            text = "'Keep the box. Mistress Vell should hear it again.' It hands you a lens from her desk.",
            nextEvent = 62
        },
        [149] = {
            type = "dialogue",
            setFlag = "read_ledger",
            text = "Under it, smaller: 'Whatever it costs the valley.' The ink is smudged, as if by a tear.",
            nextEvent = 62
        },
        [70] = {
            type = "branch",
            ifFlag = "met_bells",
            onTrue = 72,
            onFalse = 71
        },
        [71] = {
            type = "dialogue",
            setFlag = "met_bells",
            text = "Bells hang in the black, big as cottages. You can't see their tops. Something hums inside them.",
            nextEvent = 72
        },
        [72] = {
            type = "decision",
            question = "The Bell Chamber. Black and still.",
            options = {
                { text = "A dusty corner", nextEvent = 73, ifNotFlag = "has_box" },
                { text = "Wind the governor", nextEvent = 75, ifFlag = "spire_quest", ifNotFlag = "gov_bells" },
                { text = "Bell chest", nextEvent = 213, ifNotFlag = "chest_c8b" },
                { text = "Search the bells", nextEvent = 182 },
                { text = "Up the stair", nextEvent = 80, ifFlag = "stair_open" },
                { text = "Spire Gate", nextEvent = 22 }
            }
        },
        [73] = {
            type = "dialogue",
            text = "Under the smallest bell, a child's box of painted brass. A pale shape rises from the bell above it.",
            nextEvent = 106
        },
        [74] = {
            type = "reward",
            setFlag = "has_box",
            items = {"Music box"},
            text = "The wraith tolls once and fades. The box is cold and scratched. A little crank on the side.",
            nextEvent = 72
        },
        [75] = {
            type = "dialogue",
            text = "The governor hangs among the bells. As you crank, they all begin to hum, louder and louder.",
            nextEvent = 107
        },
        [76] = {
            type = "dialogue",
            setFlag = "gov_bells",
            text = "The wraiths shatter in the noise. The last crank turn, and every bell in the spire rings once.",
            nextEvent = 186
        },
        [106] = {
            type = "combat",
            enemyIds = {70},
            onVictory = 74,
            onDefeat = "game_over",
            onFlee = 72
        },
        [107] = {
            type = "combat",
            enemyIds = {70, 70},
            onVictory = 76,
            onDefeat = "game_over",
            onFlee = 72
        },
        [182] = {
            type = "explore",
            chance = 55,
            text = "You feel your way between the bells.",
            enemies = {
                { ids = {70}, weight = 3 },
                { ids = {70, 68}, weight = 1 },
                { ids = {65}, weight = 1 }
            },
            finds = {
                { items = {"Mana Potion"}, text = "A blue vial on a ringer's stool.", weight = 1 },
                { items = {"Spire cog"}, text = "A cog from a bell's wheel.", weight = 1 },
                { gold = 28, text = "Coins in a bell's lip, offerings from long ago.", weight = 1 },
                { text = "A low hum, and your own breath.", weight = 2 }
            },
            nextEvent = 72
        },
        [213] = {
            type = "minigame",
            game = "lockpick",
            level = 5,
            flag = "chest_c8b",
            loot = "bell_chest",
            title = "Bell chest",
            text = "The bell-ringers' chest, its lock green with age.",
            nextEvent = 72
        },
        [186] = {
            type = "branch",
            ifFlag = "gov_bridge",
            onTrue = 187,
            onFalse = 72
        },
        [187] = {
            type = "branch",
            ifFlag = "gov_gears",
            onTrue = 188,
            onFalse = 72
        },
        [188] = {
            type = "branch",
            ifFlag = "gov_bells",
            onTrue = 189,
            onFalse = 72
        },
        [189] = {
            type = "reward",
            setFlag = "spire_wound",
            questDone = "Wind the spire",
            exp = 150,
            text = "The third bell. Through the walls, slow and heavy, the spire begins to tick. TOCK. TOCK.",
            nextEvent = 72
        },
        [80] = {
            type = "decision",
            question = "The stair climbs to the clockface. Once you go, there is no way back.",
            options = {
                { text = "Climb", nextEvent = 81 },
                { text = "Not yet", nextEvent = 72 }
            }
        },
        [81] = {
            type = "dialogue",
            text = "You come out behind the great dial, high over the valley. Wind screams through the gears of the hands.",
            nextEvent = 82
        },
        [82] = {
            type = "dialogue",
            text = "On the ledge, a woman in a grey hood loads a sled with seven glowing seals. Vell.",
            nextEvent = 83
        },
        [83] = {
            type = "dialogue",
            text = "'You again. The knight who won't stay dead.' She doesn't turn round. 'You're late, Captain.'",
            nextEvent = 84
        },
        [84] = {
            type = "branch",
            ifFlag = "has_box",
            onTrue = 85,
            onFalse = 88
        },
        [85] = {
            type = "branch",
            ifFlag = "knows_lisette",
            onTrue = 86,
            onFalse = 88
        },
        [86] = {
            type = "decision",
            question = "Vell checks the sled's ropes.",
            options = {
                { text = "Play the music box", nextEvent = 87 },
                { text = "Stop her", nextEvent = 88 }
            }
        },
        [87] = {
            type = "dialogue",
            text = "You turn the crank. The lullaby, thin in the wind. Vell freezes. Her hands shake on the ropes.",
            nextEvent = 89
        },
        [88] = {
            type = "dialogue",
            text = "'Sorrel. Keep him busy.' Vell cuts the ropes. The sled slides off the ledge and down the north slope.",
            nextEvent = 91
        },
        [89] = {
            type = "dialogue",
            setFlag = "vell_doubt",
            text = "'Where did you...' She turns. Her eyes are wet. 'She hummed that. Every night.' Then she looks away.",
            nextEvent = 90
        },
        [90] = {
            type = "dialogue",
            text = "'It changes nothing.' But her voice does. 'Sorrel. Keep him busy.'",
            nextEvent = 91
        },
        [91] = {
            type = "dialogue",
            text = "A tall figure steps from the gears, a mask like the spire's own dial. Captain Sorrel of the Unwound.",
            nextEvent = 92
        },
        [92] = {
            type = "branch",
            ifFlag = "spire_wound",
            onTrue = 93,
            onFalse = 94
        },
        [93] = {
            type = "dialogue",
            setFlag = "sorrel_weak",
            text = "TOCK. The spire ticks, and Sorrel staggers. 'You wound it. You fool, you WOUND it!' Every tick hurts her.",
            nextEvent = 109
        },
        [94] = {
            type = "dialogue",
            text = "'Unwound, Captain? So are we. Let's see who runs down first.' Her blades unfold like clock hands.",
            nextEvent = 110
        },
        [95] = {
            type = "reward",
            setFlag = "sorrel_down",
            items = {"Clockwork mail"},
            gold = 120,
            exp = 260,
            text = "Sorrel falls against the dial. Her mask cracks. Under it: a young woman's face, very tired.",
            nextEvent = 96
        },
        [96] = {
            type = "dialogue",
            text = "'She'll wind it back. All of it. Then nobody has to stop.' Sorrel's eyes close. Her mask stops ticking.",
            nextEvent = 97
        },
        [97] = {
            type = "dialogue",
            text = "Far north, a black mountain smokes against the sky: Mount Cinder. Vell's sled tracks lead there.",
            nextEvent = 98
        },
        [98] = {
            type = "branch",
            ifFlag = "vell_doubt",
            onTrue = 130,
            onFalse = 131
        },
        [109] = {
            type = "combat",
            enemyIds = {73},
            boss = "sorrel",
            onVictory = 95,
            onDefeat = "game_over"
        },
        [110] = {
            type = "combat",
            enemyIds = {72},
            boss = "sorrel",
            onVictory = 95,
            onDefeat = "game_over"
        },
        [130] = {
            type = "dialogue",
            text = "Vell left a ledger page on the ledge. Crossed out, over and over: 'Lisette, forgive me.'",
            nextEvent = 131
        },
        [131] = {
            type = "dialogue",
            npc = "scavenger",
            text = "The scavenger climbs up, breathless. 'The north, sir. The Shattered North. Nobody comes back from there.'",
            nextEvent = 132
        },
        [132] = {
            type = "reward",
            npc = "scavenger",
            setFlag = "spire_done",
            questDone = "The Clockspire",
            exp = 150,
            reveal = "north",
            text = "'So we'll be the first,' you say. He laughs, and points out the old pass through the ice.",
            nextEvent = 99
        },
        -- Departure: the chapter only ends when you choose to leave; "Not yet" goes back
        -- to the inn hub and its "Road north" option leaves later (closed places stay shut)
        [99] = {
            type = "decision",
            setFlag = "leave_c8",
            question = "The road ahead is open. Set out now, or finish your business here first?",
            options = {
                { text = "Set out", nextEvent = 250 },
                { text = "Not yet", nextEvent = 12 }
            }
        },
        [250] = {
            type = "chapter_end",
            text = "The spire ticks again. Vell flees north to Mount Cinder with the seals.",
            nextChapter = 9,
            nextSubchapter = 0,
            startEvent = 0
        }
    }
}

-- Phase 1 lists all the chapter's events
do
    local ids = C1Chapters.CHAPTER_8.phases[1].events
    for id in pairs(C1Chapters.CHAPTER_8.events) do table.insert(ids, id) end
    table.sort(ids)
end

---------------------------------------------------------------------------
-- CHAPTER 9: "The Shattered North"  (CONTAINS SPOILERS: see also docs/WORLD.md)
--
-- The last chapter. Entered through chapter 8's chapter_end (99 -> startEvent 0).
-- Zoom map "north" (C1Map, sheet mapUnder col 1), background northBG, interiors per place
-- (caveBG, lanternBG, heartBG), music per place and for the boss (music.bosses.colossus) in C1Main.
-- Story: Vell has fled north with the seals to Mount Cinder, where the Heart of Ash lies. West is
-- ice (Rimeglass Caves, Mirror Lake, where the Order's last march froze), east is fire (the
-- Obsidian Forge, the Ember Fields) and in between the warm hamlet of the Steam Vents. Two ways
-- into the mountain: the black bridge behind the Obsidian Smith, or freezing the lava river with
-- the golem's Rimeglass heart. Inside: allies from the whole journey, Vell and the Brass Colossus.
-- Then the last choice and one of three endings, with an epilogue that reads the whole journey.
--
-- ENDINGS (chapter_end with ending/endingKind; GameController shows EndingUI and the credits):
--   good   "The Turning"        Forgive her: needs vell_heard (music box, drawing or vell_doubt)
--                                and at least 5 MERCY flags; otherwise she refuses (forgive_failed)
--   normal "The Stopped Clocks" Break the Heart
--   bad    "Ashen Dawn"         Strike her down
--   MERCY: wren_peace harrow_peace miners_freed mourner_peace nim_saved tam_saved marrow_peace
--          isolde_peace tobin_saved lion_peace pilgrims_done spared_sallow blessed captain_memory
--          trial_mercy march_rest vell_trail
--   ALLIES (2+ of them weaken the Colossus): march_rest spared_sallow squire_told hesk_done
-- The epilogue has no decisions, so the save stays at decision 136.
--
-- Flags:
--   north_arrived                               arrival (starts "Mount Cinder")
--   met_hesk / met_rime / met_lake / met_vents / met_yrsa / met_brask / met_obsidian / met_ember
--   knows_rime / golem_down / river_frozen      the lava river (Rimeglass heart)
--   smith_down / cinder_road                    the black bridge (reveal cinder)
--   wolf_quest -> hesk_done                     quest "Hesk's wolves" (3 Frost pelt)
--   march_quest -> march_rest                   quest "The last march" (3 Order badge)
--   hammer_quest -> brask_done                  quest "Brask's hammer" (Brask's hammer)
--   brask_trust                                 Brask forges up to +3 (any older trust or the quest)
--   trail_quest -> trail_caves + trail_vents + trail_ember -> vell_trail   quest "Vell's trail"
--   lake_seen / read_forge / chest_c9a / chest_c9b
--   vell_heard / vell_told / forgive_failed     the last scene
--   colossus_down                               quest "Mount Cinder"
--   ending_good / ending_normal / ending_bad
--
-- Event graph (ids). [cond] = the option only shows if met.
-- FROSTFANG PASS (cold): 0 -> 1 -> 2 -> 3 -> 4 {Hesk's camp: 10 | Scavenger: 6 | Search: 180
--   | Rimeglass Caves: 20 | Mirror Lake: 30 | Steam Vents: 40}
--   10 branch [met_hesk: 12 | 11 -> 19 -> 12]  12 {Trade: 150 | Talk: 13 | Rest: 14 | Back: 4}
--   13 {The north: 151 -> 156 knows_rime | The wolves: 152 branch [wolf_quest: 157 (3 pelts:
--      158 -> 155 | 159) | 154] | The woman: 153}
-- RIMEGLASS CAVES (dark): 20 branch [met_rime: 22 | 21 -> 23 -> 22]
--   22 {The ice giant: 24 -> fight 100 (boss) -> 26 (Rimeglass heart) -> 27 [knows_rime: 28 | 29]
--      | A frozen camp: 25 -> 115 -> 260 trail | Ice chest: 213 | Search: 181 | Pass: 4 | Vents: 40}
-- MIRROR LAKE (cold): 30 branch [met_lake: 32 | 31 -> 33 -> fight 101 -> 32]
--   32 {Look into the ice: 34 [captain_memory: 36 -> 38 | 37] | The knight: 35 branch
--      [march_quest: 39 (3 badges: 119 -> 113 | 114) | 117 -> 118] | Ice fishing: 220 | Search: 182}
-- STEAM VENTS: 40 branch [met_vents: 42 | 41 -> 43 -> 42]
--   42 {The bathhouse: 44 | Brask's forge: 50 | Notice wall: 210 | Obsidian Forge: 60
--      | Ember Fields: 70 | West, the ice: 45 {20 | 30 | 4}}
--   44 branch [met_yrsa: 47 | 46] 47 {Trade: 160 | Talk: 161 {The woman: 163 -> 166 -> 264 trail
--      | The mountain: 164 | The masks: 165} | Rest: 162 [hesk_done: 169 | 171 pay 167] -> 168
--      | Games: 215 {200 | 212 | 216 | 217}}
--   50 branch [met_brask: 52 | 51 -> 53 -> 54/56/57/58/59 (any trust: 55 brask_trust) -> 52]
--   52 {Forge: 172 [brask_trust: 177 +3 | 176 +2] | Trade: 173 | Set a gem: 174 | Talk: 175
--      {The hammer: 178 [hammer_quest: 186 (hammer: 189 -> 191 | 190) | 187 -> 188] | The forge: 179
--      | The Order: 185 -> 192}}
-- OBSIDIAN FORGE (heat): 60 branch [met_obsidian: 62 | 61 -> 63 -> fight 104 -> 64 -> 62]
--   62 {The smith: 65 -> fight 105 (boss) -> 68 (Brask's hammer) -> 69 (reveal cinder)
--      | The cooling vats: 66 -> 121 | Forge chest: 214 | Search: 183
--      | The black bridge [smith_down]: 67 {Cross: 81 | Not yet: 62}}
-- EMBER FIELDS (poison): 70 branch [met_ember: 72 | 71 -> 73 -> fight 108 -> 72]
--   72 {The lava river: 74 [river_frozen: 79 | 76 (Rimeglass heart: 77 -> 112 -> fight 106 -> 79
--      | 78)] 79 {Go in: 81 | Not yet: 72} | A burnt satchel: 75 -> 111 -> 110 -> 268 trail | Search: 184}
-- TRAIL: 260/264/268 branch trail_caves -> trail_vents -> trail_ember -> 263/267/271 (vell_trail)
-- MOUNT CINDER: 81 -> 82 -> 83 [march_rest: 84] -> 85 [spared_sallow: 86] -> 87 [squire_told: 88]
--   -> 89 [hesk_done: 90] -> 91 -> 92 -> 93 -> 94 [vell_doubt: 95 | 96 {Play the music box: 97
--   | Show the drawing: 98 | Draw your sword: 99}] -> 120 [vell_heard: 125 -> 127 | 126 -> 128]
--   127 [ALLIES 2+: 129 -> fight 109 | fight 107]   128 [ALLIES 2+: 130 -> fight 102 | fight 103]
--   -> 131 (colossus_down) -> 132 -> 133 -> 134 -> 135 -> 136 {Talk to her: 138 -> 139 -> 136
--   | Forgive her [vell_heard]: 137 [MERCY 5+: 140 good | 141 -> 142 -> 136] | Break the Heart: 240
--   | Strike her down: 250}
--   good 140 -> 143 -> 144 [has_box: 145 | 146] -> 147 .. 149 -> 230 .. 234 -> 300
--   normal 240 .. 246 -> 300      bad 250 .. 256 -> 400
-- EPILOGUE 300 .. 355 (good / normal, one slide per region by flags) -> 353 or 355 end
--   bad 400 .. 420 -> 420 end

C1Chapters.CHAPTER_9 = {
    id = 9,
    name = "The Shattered North",

    phases = {
        [1] = {
            name = "The Shattered North",
            background = "northBG",
            events = {}  -- filled below with every id in events
        }
    },

    -- Places of the "north" map (C1Map) -> events
    places = {
        frostpass = {0, 1, 2, 3, 4, 6, 10, 11, 12, 13, 14, 19, 150, 151, 152, 153, 154, 155, 156, 157, 158, 159, 180, 430, 286},
        rimecaves = {20, 21, 22, 23, 24, 25, 26, 27, 28, 29, 100, 115, 181, 213, 260, 261, 262, 263},
        mirrorlake = {30, 31, 32, 33, 34, 35, 36, 37, 38, 39, 101, 113, 114, 117, 118, 119, 182, 220, 287},
        steamvents = {40, 41, 42, 43, 44, 45, 46, 47, 50, 51, 52, 53, 54, 55, 56, 57, 58, 59, 160, 161, 162, 163, 164, 165, 166, 167, 168, 169, 171, 172, 173, 174, 175, 176, 177, 178, 179, 185, 186, 187, 188, 189, 190, 191, 192, 200, 210, 212, 215, 216, 217, 264, 265, 266, 267, 431, 288},
        obsidian = {60, 61, 62, 63, 64, 65, 66, 67, 68, 69, 104, 105, 121, 183, 214},
        emberfields = {70, 71, 72, 73, 74, 75, 76, 77, 78, 79, 106, 108, 110, 111, 112, 184, 268, 269, 270, 271},
        cinder = {81, 82, 83, 84, 85, 86, 87, 88, 89, 90, 91, 92, 93, 94, 95, 96, 97, 98, 99, 102, 103, 107, 109, 120, 125, 126, 127, 128, 129, 130, 131, 132, 133, 134, 135, 136, 137, 138, 139, 140, 141, 142, 143, 144, 145, 146, 147, 148, 149, 230, 231, 232, 233, 234, 240, 241, 242, 243, 244, 245, 246, 250, 251, 252, 253, 254, 255, 256, 300, 303, 304, 305, 306, 307, 308, 309, 310, 312, 313, 314, 315, 316, 317, 318, 319, 321, 322, 323, 324, 325, 327, 328, 329, 330, 331, 332, 333, 334, 336, 337, 338, 339, 342, 343, 345, 346, 347, 348, 349, 350, 351, 352, 353, 354, 355, 400, 401, 402, 403, 404, 405, 406, 407, 408, 409, 410, 411, 412, 413, 414, 415, 416, 417, 418, 419, 420},
    },

    -- Interiors: their own background (Chapters:GetBackground); the epilogue sets its own per event
    backgrounds = {rimecaves = "caveBG", steamvents = "lanternBG", cinder = "heartBG"},

    -- Fast travel from the map: place -> entry event (Mount Cinder has none: no way back)
    hubs = {
        frostpass = 4,
        rimecaves = 20,
        mirrorlake = 30,
        steamvents = 40,
        obsidian = 60,
        emberfields = 70,
    },

    -- Zone hazards (Chapters.HAZARDS): the pass and the lake (WARM), the blue caves (LIGHT), the
    -- volcano's forge (COOL) and the gas of the Ember Fields (FILTER). The Heart's hall has none.
    hazards = {
        frostpass = "cold",
        rimecaves = "dark",
        mirrorlake = "cold",
        obsidian = "heat",
        emberfields = "poison",
    },

    -- Journal (A on the map). Hints <= 2 lines of 31
    quests = {
        {
            name = "Mount Cinder",
            start = "north_arrived",
            done = "colossus_down",
            hints = {
                { ifFlag = "cinder_road", text = "Cross the black bridge into Mount Cinder.", place = "obsidian" },
                { ifFlag = "river_frozen", text = "Cross the frozen lava into Mount Cinder.", place = "emberfields" },
                { ifFlag = "met_vents", text = "Find a way across the lava to Mount Cinder.", place = "obsidian" },
                { text = "Follow Vell's tracks east to the Steam Vents.", place = "steamvents" }
            },
            doneText = "The Colossus fell. The rest is yours."
        },
        {
            name = "Hesk's wolves",
            start = "wolf_quest",
            done = "hesk_done",
            hints = {
                { ifItem = "Frost pelt", ifCount = 3, text = "You have 3 pelts. Take them to Hesk.", place = "frostpass" },
                { text = "Hunt frost wolves for 3 pelts.", place = "frostpass" }
            },
            doneText = "Hesk made you a warm mantle."
        },
        {
            name = "The last march",
            start = "march_quest",
            done = "march_rest",
            hints = {
                { ifItem = "Order badge", ifCount = 3, text = "You have 3 badges. Go back to the lake.", place = "mirrorlake" },
                { text = "Find 3 Order badges on the shore and in the caves.", place = "mirrorlake" }
            },
            doneText = "The Order marches with you."
        },
        {
            name = "Brask's hammer",
            start = "hammer_quest",
            done = "brask_done",
            hints = {
                { ifItem = "Brask's hammer", text = "Take the hammer back to Brask.", place = "steamvents" },
                { text = "The Obsidian Smith has Brask's hammer.", place = "obsidian" }
            },
            doneText = "Brask forged you the Ashbrand."
        },
        {
            name = "Vell's trail",
            start = "trail_quest",
            done = "vell_trail",
            hints = {
                { ifNotFlag = "trail_caves", text = "Vell camped in the Rimeglass Caves.", place = "rimecaves" },
                { ifNotFlag = "trail_vents", text = "Ask Yrsa about the woman in grey.", place = "steamvents" },
                { text = "Vell crossed the Ember Fields.", place = "emberfields" }
            },
            doneText = "You know who Vell is now."
        },
    },

    events = {
        [0] = {
            type = "dialogue",
            setFlag = "north_arrived",
            text = "The old pass climbs between two peaks like broken teeth. In the snow, the runners of Vell's sled.",
            nextEvent = 1
        },
        [1] = {
            type = "dialogue",
            text = "Below lies the Shattered North: ice to the west, and in the east a black mountain breathing smoke.",
            nextEvent = 2
        },
        [2] = {
            type = "dialogue",
            npc = "scavenger",
            text = "The scavenger stamps the snow off his boots. 'Mount Cinder, sir. The Heart of Ash is in there.'",
            nextEvent = 3
        },
        [3] = {
            type = "dialogue",
            npc = "scavenger",
            text = "'A trapper lives up here, Hesk. Mad as a goat, but nobody knows the ice better.'",
            nextEvent = 4
        },
        [4] = {
            type = "decision",
            question = "Frostfang Pass. Wind and snow.",
            options = {
                { text = "Hesk's camp", nextEvent = 10 },
                { text = "Scavenger", nextEvent = 6 },
                { text = "Search the snow", nextEvent = 180 },
                { text = "Rimeglass Caves", nextEvent = 20 },
                { text = "Mirror Lake", nextEvent = 30 },
                { text = "Steam Vents", nextEvent = 40 }
            }
        },
        [6] = {
            type = "shop",
            npc = "scavenger",
            trader = "scavenger",
            text = "'Last shop this side of the world, sir. Mind the prices.'",
            nextEvent = 4
        },
        [10] = {
            type = "branch",
            ifFlag = "met_hesk",
            onTrue = 12,
            onFalse = 11
        },
        [11] = {
            type = "dialogue",
            setFlag = "met_hesk",
            text = "A hide tent in the lee of a rock, smoke curling from the top. A man in white furs points a spear at you.",
            nextEvent = 19
        },
        [12] = {
            type = "decision",
            npc = "hesk",
            question = "Hesk's camp. A small fire.",
            options = {
                { text = "Trade", nextEvent = 150 },
                { text = "Talk", nextEvent = 13 },
                { text = "Rest", nextEvent = 14 },
                { text = "Your chest", nextEvent = 430 },
                { text = "Back", nextEvent = 4 }
            }
        },
        -- Inn chest (type "stash", Scripts/Core/Stash.lua): the same contents in every inn
        [430] = {
            type = "stash",
            text = "Your chest. Every inn keeps it in the same strongroom.",
            nextEvent = 12
        },
        [13] = {
            type = "decision",
            npc = "hesk",
            question = "'Ask. Then let me eat.'",
            options = {
                { text = "The north", nextEvent = 151 },
                { text = "The wolves", nextEvent = 152, ifNotFlag = "hesk_done" },
                { text = "The woman", nextEvent = 153 },
                { text = "Never mind", nextEvent = 12 }
            }
        },
        [14] = {
            type = "rest",
            npc = "hesk",
            text = "'Sleep. The fire's free. The wolves aren't.' You sleep with your sword in your hand.",
            nextEvent = 12
        },
        [19] = {
            type = "dialogue",
            npc = "hesk",
            text = "'Hesk. You've a dead man's eyes, stranger. Sit anyway. The fire doesn't care.'",
            nextEvent = 12
        },
        [150] = {
            type = "shop",
            npc = "hesk",
            trader = "hesk",
            text = "'Furs, food, and a lantern. Pay in silver or in pelts.'",
            nextEvent = 12
        },
        [151] = {
            type = "dialogue",
            npc = "hesk",
            text = "'West is ice: the caves, the lake. East is fire. In between, the Steam Vents. Warm. People.'",
            nextEvent = 156
        },
        [152] = {
            type = "branch",
            ifFlag = "wolf_quest",
            onTrue = 157,
            onFalse = 154
        },
        [153] = {
            type = "dialogue",
            npc = "hesk",
            setFlag = "trail_quest",
            text = "'A woman with a sled came by. Grey hood. She paid me in silver and cried. Went east, to the vents.'",
            nextEvent = 13
        },
        [154] = {
            type = "dialogue",
            npc = "hesk",
            setFlag = "wolf_quest",
            text = "'White wolves took my dogs. Three good dogs. Bring me three pelts and I'll make you something warm.'",
            nextEvent = 286
        },

        -- Already carrying what was asked for: hand it in right away
        [286] = {
            type = "branch",
            ifItem = "Frost pelt",
            ifCount = 3,
            onTrue = 158,
            onFalse = 13
        },
        [155] = {
            type = "dialogue",
            npc = "hesk",
            text = "'There. Now you look like a man who'll live.' He laughs. 'Well. Something like it.'",
            nextEvent = 13
        },
        [156] = {
            type = "dialogue",
            npc = "hesk",
            setFlag = "knows_rime",
            text = "'Cinder? A lava river guards it. The old knights froze a way across with ice from the caves.'",
            nextEvent = 13
        },
        [157] = {
            type = "branch",
            ifItem = "Frost pelt",
            ifCount = 3,
            onTrue = 158,
            onFalse = 159
        },
        [158] = {
            type = "reward",
            npc = "hesk",
            setFlag = "hesk_done",
            questDone = "Hesk's wolves",
            removeItems = {{"Frost pelt", 3}},
            items = {"Wolfskin mantle"},
            exp = 120,
            text = "Hesk scrapes the pelts all night. At dawn he throws a white mantle over your shoulders.",
            nextEvent = 155
        },
        [159] = {
            type = "dialogue",
            npc = "hesk",
            text = "'Three pelts. The wolves hunt the pass and the lake shore.'",
            nextEvent = 13
        },
        [180] = {
            type = "explore",
            chance = 50,
            text = "You dig along the pass.",
            enemies = {
                { ids = {74}, weight = 3 },
                { ids = {74, 74}, weight = 1 },
                { ids = {67, 67}, weight = 1 }
            },
            finds = {
                { items = {"Frost pelt"}, text = "A wolf that lost a fight. Its pelt is still good.", weight = 2 },
                { items = {"Hot cider"}, text = "A flask of cider in a dead man's pack. Still warm, somehow.", weight = 1 },
                { gold = 30, text = "A purse frozen into the ice.", weight = 1 },
                { text = "Snow, wind and wolf tracks.", weight = 2 }
            },
            nextEvent = 4
        },
        [20] = {
            type = "branch",
            ifFlag = "met_rime",
            onTrue = 22,
            onFalse = 21
        },
        [21] = {
            type = "dialogue",
            setFlag = "met_rime",
            text = "Caves of blue ice that glows from deep inside. Your breath freezes into needles as it leaves you.",
            nextEvent = 23
        },
        [22] = {
            type = "decision",
            question = "Rimeglass Caves. Blue dark.",
            options = {
                { text = "The ice giant", nextEvent = 24, ifNotFlag = "golem_down" },
                { text = "A frozen camp", nextEvent = 25, ifNotFlag = "trail_caves" },
                { text = "Ice chest", nextEvent = 213, ifNotFlag = "chest_c9a" },
                { text = "Search the ice", nextEvent = 181 },
                { text = "Frostfang Pass", nextEvent = 4 },
                { text = "Steam Vents", nextEvent = 40 }
            }
        },
        [23] = {
            type = "dialogue",
            text = "Far in, something huge sits in the ice, still as a statue. Around it, the floor is clean of frost.",
            nextEvent = 22
        },
        [24] = {
            type = "dialogue",
            text = "The statue opens two blue eyes. Ice cracks off its shoulders as it stands. It guards something.",
            nextEvent = 100
        },
        [25] = {
            type = "dialogue",
            setFlag = "trail_quest",
            text = "A tent, frozen stiff. A cold stove, a broken sled runner, and a letter in a neat clockmaker's hand.",
            nextEvent = 115
        },
        [26] = {
            type = "reward",
            setFlag = "golem_down",
            items = {"Rimeglass heart"},
            gold = 80,
            exp = 160,
            text = "The golem bursts into shards. In its chest: a heart of ice the size of a fist, that never melts.",
            nextEvent = 27
        },
        [27] = {
            type = "branch",
            ifFlag = "knows_rime",
            onTrue = 28,
            onFalse = 29
        },
        [28] = {
            type = "dialogue",
            text = "Hesk's words come back to you: the knights froze the lava river with ice from these caves.",
            nextEvent = 22
        },
        [29] = {
            type = "dialogue",
            text = "It burns your hand with cold. Fire would hate it.",
            nextEvent = 22
        },
        [100] = {
            type = "combat",
            enemyIds = {76},
            boss = true,
            onVictory = 26,
            onDefeat = "game_over",
            onFlee = 22
        },
        [115] = {
            type = "dialogue",
            setFlag = "trail_caves",
            text = "'Lisette. The cold here is like the night you left. I'm nearly there. Wait for me. Mama.'",
            nextEvent = 260
        },
        [181] = {
            type = "explore",
            chance = 55,
            text = "You feel your way through the blue tunnels.",
            enemies = {
                { ids = {74}, weight = 3 },
                { ids = {74, 74}, weight = 1 },
                { ids = {67, 67}, weight = 1 },
                { ids = {75}, weight = 1 }
            },
            finds = {
                { items = {"Sapphire"}, text = "A blue stone in the ice. Not ice: a sapphire.", weight = 1 },
                { items = {"Order badge"}, text = "A knight's badge, frozen into the floor.", weight = 1 },
                { gold = 32, text = "A frozen purse. The coins are old, with a lion on them.", weight = 1 },
                { text = "Blue walls, and your own face in them.", weight = 2 }
            },
            nextEvent = 22
        },
        [213] = {
            type = "minigame",
            game = "lockpick",
            level = 6,
            flag = "chest_c9a",
            loot = "rime_chest",
            title = "Ice chest",
            text = "A knight's chest, frozen into the wall. The lock is a block of ice.",
            nextEvent = 22
        },
        [260] = {
            type = "branch",
            ifFlag = "trail_caves",
            onTrue = 261,
            onFalse = 22
        },
        [261] = {
            type = "branch",
            ifFlag = "trail_vents",
            onTrue = 262,
            onFalse = 22
        },
        [262] = {
            type = "branch",
            ifFlag = "trail_ember",
            onTrue = 263,
            onFalse = 22
        },
        [263] = {
            type = "reward",
            setFlag = "vell_trail",
            questDone = "Vell's trail",
            exp = 140,
            text = "Three traces of her. You know Vell now: not a monster. A mother who never stopped walking.",
            nextEvent = 22
        },
        [30] = {
            type = "branch",
            ifFlag = "met_lake",
            onTrue = 32,
            onFalse = 31
        },
        [31] = {
            type = "dialogue",
            setFlag = "met_lake",
            text = "A frozen lake, smooth as glass. Under the ice, a column of knights stands in the water, frozen mid-march.",
            nextEvent = 33
        },
        [32] = {
            type = "decision",
            question = "Mirror Lake. The ice sings.",
            options = {
                { text = "Look into the ice", nextEvent = 34 },
                { text = "The knight", nextEvent = 35, ifNotFlag = "march_rest" },
                { text = "Ice fishing", nextEvent = 220, ifItem = "Fishing rod" },
                { text = "Search the shore", nextEvent = 182 },
                { text = "Frostfang Pass", nextEvent = 4 },
                { text = "Steam Vents", nextEvent = 40 }
            }
        },
        [33] = {
            type = "dialogue",
            text = "Their banners still fly under the ice: the Lion and the Gear. Then one of them breaks out, and draws.",
            nextEvent = 101
        },
        [34] = {
            type = "branch",
            ifFlag = "captain_memory",
            onTrue = 36,
            onFalse = 37
        },
        [35] = {
            type = "branch",
            ifFlag = "march_quest",
            onTrue = 39,
            onFalse = 117
        },
        [36] = {
            type = "dialogue",
            text = "In the ice, a captain in a lion helm leads this march north. He has your face. It is your last march.",
            nextEvent = 38
        },
        [37] = {
            type = "dialogue",
            text = "Your face looks back from the ice. Under it, deep down, a captain's helm. You don't know why it hurts.",
            nextEvent = 32
        },
        [38] = {
            type = "dialogue",
            setFlag = "lake_seen",
            text = "You remember now. The Order rode north to guard the Heart. The lake took them. Only you were carried home.",
            nextEvent = 32
        },
        [39] = {
            type = "branch",
            ifItem = "Order badge",
            ifCount = 3,
            onTrue = 119,
            onFalse = 114
        },
        [101] = {
            type = "combat",
            enemyIds = {75},
            onVictory = 32,
            onDefeat = "game_over",
            onFlee = 4
        },
        [113] = {
            type = "dialogue",
            text = "'When you climb the mountain, captain, look behind you. The Order will be there.'",
            nextEvent = 32
        },
        [114] = {
            type = "dialogue",
            text = "'Three badges, captain. The lost ones walk the shore, and the caves.'",
            nextEvent = 32
        },
        [117] = {
            type = "dialogue",
            text = "A knight kneels by a hole in the ice, frost in his beard. 'Captain? We... never reached the mountain.'",
            nextEvent = 118
        },
        [118] = {
            type = "dialogue",
            setFlag = "march_quest",
            text = "'The others are lost in the cold. Bring me three of our badges. Then we march, one last time.'",
            nextEvent = 287
        },

        -- Already carrying what was asked for: hand it in right away
        [287] = {
            type = "branch",
            ifItem = "Order badge",
            ifCount = 3,
            onTrue = 119,
            onFalse = 32
        },
        [119] = {
            type = "reward",
            setFlag = "march_rest",
            questDone = "The last march",
            removeItems = {{"Order badge", 3}},
            items = {"Order sigil"},
            exp = 150,
            text = "You lay the badges on the ice. The knight stands. Under the lake, a hundred frozen hands salute.",
            nextEvent = 113
        },
        [182] = {
            type = "explore",
            chance = 55,
            text = "You walk the shore of the frozen lake.",
            enemies = {
                { ids = {75}, weight = 3 },
                { ids = {74, 74}, weight = 1 },
                { ids = {75, 74}, weight = 1 }
            },
            finds = {
                { items = {"Order badge"}, text = "A badge on a broken chain, half in the ice.", weight = 2 },
                { items = {"Frost pelt"}, text = "A wolf, frozen where it lay. Its pelt is fine.", weight = 1 },
                { gold = 30, text = "Silver in a fallen knight's purse.", weight = 1 },
                { text = "Only the ice, singing to itself.", weight = 2 }
            },
            nextEvent = 32
        },
        [220] = {
            type = "minigame",
            game = "fishing",
            spot = "icehole",
            casts = 3,
            text = "You cut a hole in the ice and drop a line. Something huge turns below.",
            nextEvent = 32
        },
        [40] = {
            type = "branch",
            ifFlag = "met_vents",
            onTrue = 42,
            onFalse = 41
        },
        [41] = {
            type = "dialogue",
            setFlag = "met_vents",
            text = "Between the ice and the fire, hot springs steam in a stone bowl. Huts of black rock. People!",
            nextEvent = 43
        },
        [42] = {
            type = "decision",
            question = "The Steam Vents. Warm mist.",
            options = {
                { text = "The bathhouse", nextEvent = 44 },
                { text = "Brask's forge", nextEvent = 50 },
                { text = "Notice wall", nextEvent = 210 },
                { text = "Obsidian Forge", nextEvent = 60 },
                { text = "Ember Fields", nextEvent = 70 },
                { text = "West, the ice", nextEvent = 45 }
            }
        },
        [43] = {
            type = "dialogue",
            text = "Trappers, miners, runaways. Nobody asks who you are. Here, even the dead could get warm.",
            nextEvent = 42
        },
        [44] = {
            type = "branch",
            ifFlag = "met_yrsa",
            onTrue = 47,
            onFalse = 46
        },
        [45] = {
            type = "decision",
            question = "West, the ice.",
            options = {
                { text = "Rimeglass Caves", nextEvent = 20 },
                { text = "Mirror Lake", nextEvent = 30 },
                { text = "Frostfang Pass", nextEvent = 4 },
                { text = "Stay", nextEvent = 42 }
            }
        },
        [46] = {
            type = "dialogue",
            npc = "yrsa",
            setFlag = "met_yrsa",
            text = "A long hut over a hot spring. A broad woman with arms like a smith hands you a towel. 'Yrsa. Boots off.'",
            nextEvent = 47
        },
        [47] = {
            type = "decision",
            npc = "yrsa",
            question = "Yrsa's bathhouse. Steam.",
            options = {
                { text = "Trade", nextEvent = 160 },
                { text = "Talk", nextEvent = 161 },
                { text = "Rest", nextEvent = 162 },
                { text = "Games", nextEvent = 215 },
                { text = "Your chest", nextEvent = 431 },
                { text = "Back", nextEvent = 42 }
            }
        },
        -- Inn chest (type "stash", Scripts/Core/Stash.lua): the same contents in every inn
        [431] = {
            type = "stash",
            text = "Your chest. Every inn keeps it in the same strongroom.",
            nextEvent = 47
        },
        [50] = {
            type = "branch",
            ifFlag = "met_brask",
            onTrue = 52,
            onFalse = 51
        },
        [51] = {
            type = "dialogue",
            setFlag = "met_brask",
            text = "A forge built over a steam vent. An old smith with one hand works the bellows with his foot.",
            nextEvent = 53
        },
        [52] = {
            type = "decision",
            npc = "brask",
            question = "Brask's forge. Hiss of steam.",
            options = {
                { text = "Forge", nextEvent = 172 },
                { text = "Trade", nextEvent = 173 },
                { text = "Set a gem", nextEvent = 174 },
                { text = "Talk", nextEvent = 175 },
                { text = "Back", nextEvent = 42 }
            }
        },
        [53] = {
            type = "dialogue",
            npc = "brask",
            text = "'Brask. I made blades for the Order, once. Then the masks took my forge on the mountain, and my hammer.'",
            nextEvent = 54
        },
        [54] = {
            type = "branch",
            ifFlag = "oswin_trust",
            onTrue = 55,
            onFalse = 56
        },
        [55] = {
            type = "dialogue",
            npc = "brask",
            setFlag = "brask_trust",
            text = "He weighs your blade in his one hand. 'Someone good worked this steel. I'll work it like they did.'",
            nextEvent = 52
        },
        [56] = {
            type = "branch",
            ifFlag = "gage_trust",
            onTrue = 55,
            onFalse = 57
        },
        [57] = {
            type = "branch",
            ifFlag = "hale_trust",
            onTrue = 55,
            onFalse = 58
        },
        [58] = {
            type = "branch",
            ifFlag = "brann_trust",
            onTrue = 55,
            onFalse = 59
        },
        [59] = {
            type = "branch",
            ifFlag = "corra_trust",
            onTrue = 55,
            onFalse = 52
        },
        [160] = {
            type = "shop",
            npc = "yrsa",
            trader = "yrsa",
            text = "'Eggs boiled in the spring, salves, tonics. Fair prices, for the end of the world.'",
            nextEvent = 47
        },
        [161] = {
            type = "decision",
            npc = "yrsa",
            question = "'Talk while you soak.'",
            options = {
                { text = "The woman", nextEvent = 163, ifNotFlag = "trail_vents" },
                { text = "The mountain", nextEvent = 164 },
                { text = "The masks", nextEvent = 165 },
                { text = "Never mind", nextEvent = 47 }
            }
        },
        [162] = {
            type = "branch",
            ifFlag = "hesk_done",
            onTrue = 169,
            onFalse = 171
        },
        [163] = {
            type = "dialogue",
            npc = "yrsa",
            setFlag = "trail_quest",
            text = "'Grey hood, sled of glowing stones. She bathed here one night. Cried in the water so no one would see.'",
            nextEvent = 166
        },
        [164] = {
            type = "dialogue",
            npc = "yrsa",
            text = "'The masks go into Cinder over a black bridge, from the Obsidian Forge. Or you swim lava. Your choice.'",
            nextEvent = 161
        },
        [165] = {
            type = "dialogue",
            npc = "yrsa",
            text = "'Masks come down for eggs and water. They pay. They don't sleep, they don't bathe. Strange folk.'",
            nextEvent = 161
        },
        [166] = {
            type = "dialogue",
            npc = "yrsa",
            setFlag = "trail_vents",
            text = "'She left this on the bench.' A child's hair ribbon, faded red. 'Said she'd come back for it.'",
            nextEvent = 264
        },
        [167] = {
            type = "reward",
            npc = "yrsa",
            gold = -20,
            text = "You pay. The mat is thin, but the floor is warm.",
            nextEvent = 168
        },
        [168] = {
            type = "rest",
            npc = "yrsa",
            text = "You sleep in the warm mist. For once, you don't dream of the cold.",
            nextEvent = 47
        },
        [169] = {
            type = "dialogue",
            npc = "yrsa",
            text = "'That's Hesk's work on your back! Any friend of that old goat sleeps free.'",
            nextEvent = 168
        },
        [171] = {
            type = "decision",
            npc = "yrsa",
            question = "'Twenty for a mat by the spring.'",
            options = {
                { text = "Pay 20 gold", nextEvent = 167, ifGold = 20 },
                { text = "Never mind", nextEvent = 47 }
            }
        },
        [172] = {
            type = "branch",
            ifFlag = "brask_trust",
            onTrue = 177,
            onFalse = 176
        },
        [173] = {
            type = "shop",
            npc = "brask",
            trader = "brask",
            text = "'Black glass and good steel. The mountain gives, if you know how to ask.'",
            nextEvent = 52
        },
        [174] = {
            type = "socket",
            npc = "brask",
            gold = 45,
            text = "'A gem? I've one hand, not one eye. Forty-five.'",
            question = "Set a gem in what?",
            nextEvent = 52
        },
        [175] = {
            type = "decision",
            npc = "brask",
            question = "'Talk. The bellows don't mind.'",
            options = {
                { text = "The hammer", nextEvent = 178, ifNotFlag = "brask_done" },
                { text = "The forge", nextEvent = 179 },
                { text = "The Order", nextEvent = 185 },
                { text = "Never mind", nextEvent = 52 }
            }
        },
        [176] = {
            type = "forge",
            npc = "brask",
            text = "'One hand. Up to +2. Bring my hammer back and see what I can do.'",
            question = "'What shall I work?'",
            maxLevel = 2,
            nextEvent = 52
        },
        [177] = {
            type = "forge",
            npc = "brask",
            text = "He spits on the anvil. It hisses. 'For you, up to +3.'",
            question = "'What shall I work?'",
            maxLevel = 3,
            nextEvent = 52
        },
        [178] = {
            type = "branch",
            ifFlag = "hammer_quest",
            onTrue = 186,
            onFalse = 187
        },
        [179] = {
            type = "dialogue",
            npc = "brask",
            text = "'The Obsidian Forge was the Order's. Hot enough to melt seals. I'd wager that's what she wanted it for.'",
            nextEvent = 175
        },
        [185] = {
            type = "dialogue",
            npc = "brask",
            text = "'The Order rode north once, to guard the Heart. The lake took them. I shod their horses.' He looks at you.",
            nextEvent = 192
        },
        [186] = {
            type = "branch",
            ifItem = "Brask's hammer",
            ifCount = 1,
            onTrue = 189,
            onFalse = 190
        },
        [187] = {
            type = "dialogue",
            npc = "brask",
            text = "'The masks took my old forge up the mountain. Their smith uses my hammer now. The one I lost my hand for.'",
            nextEvent = 188
        },
        [188] = {
            type = "dialogue",
            npc = "brask",
            setFlag = "hammer_quest",
            text = "'Bring the hammer home and I'll forge you the best blade of my life. With one hand.'",
            nextEvent = 288
        },

        -- Already carrying what was asked for: hand it in right away
        [288] = {
            type = "branch",
            ifItem = "Brask's hammer",
            ifCount = 1,
            onTrue = 189,
            onFalse = 175
        },
        [189] = {
            type = "reward",
            npc = "brask",
            setFlag = "brask_done",
            questDone = "Brask's hammer",
            removeItems = {{"Brask's hammer", 1}},
            items = {"Ashbrand"},
            exp = 150,
            text = "Brask grips the hammer. He works three days without a word. Then he hands you a blade that glows.",
            nextEvent = 191
        },
        [190] = {
            type = "dialogue",
            npc = "brask",
            text = "'The Obsidian Forge, up the black slope. Their smith never puts my hammer down.'",
            nextEvent = 175
        },
        [191] = {
            type = "dialogue",
            npc = "brask",
            setFlag = "brask_trust",
            text = "'Ashbrand. The mountain's own fire is in it. And for you, from now on, up to +3.'",
            nextEvent = 175
        },
        [192] = {
            type = "dialogue",
            npc = "brask",
            text = "'Funny. You walk like their captain did.'",
            nextEvent = 175
        },
        [200] = {
            type = "minigame",
            game = "cards",
            patron = true,
            text = "A trapper deals on a wet stone. 'Eighteen a hand. Higher or lower.'",
            bet = 18,
            nextEvent = 215
        },
        [210] = {
            type = "minigame",
            game = "bounty",
            board = "north",
            text = "A bathhouse wall covered in notices, curling in the steam.",
            nextEvent = 42
        },
        [212] = {
            type = "minigame",
            game = "twentyone",
            patron = true,
            text = "A miner in a towel shuffles. 'Twenty-One. Eighteen a hand.'",
            bet = 18,
            nextEvent = 215
        },
        [215] = {
            type = "decision",
            question = "Bathers play on the warm stones.",
            options = {
                { text = "Higher or Lower", nextEvent = 200, ifGold = 18 },
                { text = "Twenty-One", nextEvent = 212, ifGold = 18 },
                { text = "Dice: Farkle", nextEvent = 216, ifGold = 18 },
                { text = "Darts", nextEvent = 217, ifGold = 16 },
                { text = "Back", nextEvent = 47 }
            }
        },
        [216] = {
            type = "minigame",
            game = "dice",
            patron = true,
            text = "An old runaway rattles the dice in a cup. 'Farkle. Eighteen a game.'",
            bet = 18,
            nextEvent = 215
        },
        [217] = {
            type = "minigame",
            npc = "yrsa",
            game = "darts",
            text = "Yrsa pulls darts out of a beam. 'Sixteen a round. I don't miss.'",
            bet = 16,
            nextEvent = 215
        },
        [264] = {
            type = "branch",
            ifFlag = "trail_caves",
            onTrue = 265,
            onFalse = 47
        },
        [265] = {
            type = "branch",
            ifFlag = "trail_vents",
            onTrue = 266,
            onFalse = 47
        },
        [266] = {
            type = "branch",
            ifFlag = "trail_ember",
            onTrue = 267,
            onFalse = 47
        },
        [267] = {
            type = "reward",
            setFlag = "vell_trail",
            questDone = "Vell's trail",
            exp = 140,
            text = "Three traces of her. You know Vell now: not a monster. A mother who never stopped walking.",
            nextEvent = 47
        },
        [60] = {
            type = "branch",
            ifFlag = "met_obsidian",
            onTrue = 62,
            onFalse = 61
        },
        [61] = {
            type = "dialogue",
            setFlag = "met_obsidian",
            text = "A forge cut into the volcano, its chimneys pouring black smoke. Its anvils never stop ringing.",
            nextEvent = 63
        },
        [62] = {
            type = "decision",
            question = "The Obsidian Forge. Heat and smoke.",
            options = {
                { text = "The smith", nextEvent = 65, ifNotFlag = "smith_down" },
                { text = "The cooling vats", nextEvent = 66, ifNotFlag = "read_forge" },
                { text = "Forge chest", nextEvent = 214, ifNotFlag = "chest_c9b" },
                { text = "Search the forge", nextEvent = 183 },
                { text = "The black bridge", nextEvent = 67, ifFlag = "smith_down" },
                { text = "Steam Vents", nextEvent = 40 }
            }
        },
        [63] = {
            type = "dialogue",
            text = "Here the snow turns to rain, and the rain to steam. Two masked stokers see you and lift their pokers.",
            nextEvent = 104
        },
        [64] = {
            type = "dialogue",
            text = "Inside, a giant in a mask of black glass hammers at something that glows. He hasn't noticed you. Yet.",
            nextEvent = 62
        },
        [65] = {
            type = "dialogue",
            text = "The smith turns, a hammer in his hand of black glass. Brask's hammer. 'The Clockmaker said you'd come.'",
            nextEvent = 105
        },
        [66] = {
            type = "dialogue",
            text = "In a cooling vat, seven empty moulds the shape of seals. Vell melted them all into one thing: a key.",
            nextEvent = 121
        },
        [67] = {
            type = "decision",
            question = "The black bridge into Mount Cinder. Once you cross, there is no way back.",
            options = {
                { text = "Cross", nextEvent = 81 },
                { text = "Not yet", nextEvent = 62 }
            }
        },
        [68] = {
            type = "reward",
            setFlag = "smith_down",
            items = {"Brask's hammer"},
            gold = 110,
            exp = 200,
            text = "The Obsidian Smith cracks like a dropped bottle. The hammer rings on the floor, still warm.",
            nextEvent = 69
        },
        [69] = {
            type = "dialogue",
            setFlag = "cinder_road",
            reveal = "cinder",
            text = "Behind the anvil, a bridge of black iron runs into the mountain, over the lava. The masks' road to the Heart.",
            nextEvent = 62
        },
        [104] = {
            type = "combat",
            enemyIds = {79, 79},
            onVictory = 64,
            onDefeat = "game_over",
            onFlee = 42
        },
        [105] = {
            type = "combat",
            enemyIds = {80},
            boss = true,
            onVictory = 68,
            onDefeat = "game_over",
            onFlee = 62
        },
        [121] = {
            type = "dialogue",
            setFlag = "read_forge",
            text = "Scratched on the anvil, small: 'Seven souls in one key. Forgive me, all of you. -V'",
            nextEvent = 62
        },
        [183] = {
            type = "explore",
            chance = 55,
            text = "You search between the roaring furnaces.",
            enemies = {
                { ids = {79}, weight = 3 },
                { ids = {79, 79}, weight = 1 },
                { ids = {78}, weight = 2 }
            },
            finds = {
                { items = {"Steel ingot"}, text = "A bar of steel cooling on an anvil.", weight = 2 },
                { items = {"Salamander scale"}, text = "A salamander scale, used as a pot holder.", weight = 1 },
                { gold = 34, text = "A stoker's wages in a soot-black tin.", weight = 1 },
                { text = "Heat, smoke and the ring of hammers.", weight = 2 }
            },
            nextEvent = 62
        },
        [214] = {
            type = "minigame",
            game = "lockpick",
            level = 6,
            flag = "chest_c9b",
            loot = "forge_chest",
            title = "Forge chest",
            text = "The smith's own chest, its lock half melted.",
            nextEvent = 62
        },
        [70] = {
            type = "branch",
            ifFlag = "met_ember",
            onTrue = 72,
            onFalse = 71
        },
        [71] = {
            type = "dialogue",
            setFlag = "met_ember",
            text = "Black fields of cooled lava, cracked and glowing. Yellow gas seeps from every crack.",
            nextEvent = 73
        },
        [72] = {
            type = "decision",
            question = "Ember Fields. Gas and embers.",
            options = {
                { text = "The lava river", nextEvent = 74 },
                { text = "A burnt satchel", nextEvent = 75, ifNotFlag = "trail_ember" },
                { text = "Search the fields", nextEvent = 184 },
                { text = "Steam Vents", nextEvent = 40 }
            }
        },
        [73] = {
            type = "dialogue",
            text = "A salamander as long as a horse uncoils from a hot rock, hissing. Beyond it, a river of lava.",
            nextEvent = 108
        },
        [74] = {
            type = "branch",
            ifFlag = "river_frozen",
            onTrue = 79,
            onFalse = 76
        },
        [75] = {
            type = "dialogue",
            setFlag = "trail_quest",
            text = "A satchel, half burnt, caught on a rock. Vell's. Tools, a stale loaf, and a folded paper.",
            nextEvent = 111
        },
        [76] = {
            type = "branch",
            ifItem = "Rimeglass heart",
            ifCount = 1,
            onTrue = 77,
            onFalse = 78
        },
        [77] = {
            type = "reward",
            setFlag = "river_frozen",
            removeItems = {{"Rimeglass heart", 1}},
            reveal = "cinder",
            text = "You throw the Rimeglass heart into the river. With a scream of steam, the lava turns black and hard.",
            nextEvent = 112
        },
        [78] = {
            type = "dialogue",
            text = "The lava river spits and roars between you and Mount Cinder. You'd need something colder than winter.",
            nextEvent = 72
        },
        [79] = {
            type = "decision",
            question = "Over the frozen lava, Mount Cinder. Once you go in, there is no way back.",
            options = {
                { text = "Go in", nextEvent = 81 },
                { text = "Not yet", nextEvent = 72 }
            }
        },
        [106] = {
            type = "combat",
            enemyIds = {77, 77},
            onVictory = 79,
            onDefeat = "game_over",
            onFlee = 72
        },
        [108] = {
            type = "combat",
            enemyIds = {77},
            onVictory = 72,
            onDefeat = "game_over",
            onFlee = 42
        },
        [110] = {
            type = "dialogue",
            text = "On the back, in Vell's neat hand: 'Ten years old. I will not let it end at ten.'",
            nextEvent = 268
        },
        [111] = {
            type = "reward",
            setFlag = "trail_ember",
            items = {"Child's drawing"},
            text = "A child's drawing: a girl, a woman in a grey hood and a big yellow sun. 'MAMA AND ME'.",
            nextEvent = 110
        },
        [112] = {
            type = "dialogue",
            text = "A bridge of black stone, still smoking. Salamanders pour out of the cooling rock, furious.",
            nextEvent = 106
        },
        [184] = {
            type = "explore",
            chance = 55,
            text = "You pick your way between the gas vents.",
            enemies = {
                { ids = {77}, weight = 3 },
                { ids = {78, 78}, weight = 1 },
                { ids = {77, 78}, weight = 1 },
                { ids = {79}, weight = 1 }
            },
            finds = {
                { items = {"Salamander scale"}, text = "A shed salamander scale, still glowing.", weight = 2 },
                { items = {"Ember salve"}, text = "A jar of salve in a dead stoker's belt.", weight = 1 },
                { gold = 34, text = "Coins fused together by the heat. Still gold.", weight = 1 },
                { text = "Hiss of gas. Crack of cooling stone.", weight = 2 }
            },
            nextEvent = 72
        },
        [268] = {
            type = "branch",
            ifFlag = "trail_caves",
            onTrue = 269,
            onFalse = 72
        },
        [269] = {
            type = "branch",
            ifFlag = "trail_vents",
            onTrue = 270,
            onFalse = 72
        },
        [270] = {
            type = "branch",
            ifFlag = "trail_ember",
            onTrue = 271,
            onFalse = 72
        },
        [271] = {
            type = "reward",
            setFlag = "vell_trail",
            questDone = "Vell's trail",
            exp = 140,
            text = "Three traces of her. You know Vell now: not a monster. A mother who never stopped walking.",
            nextEvent = 72
        },
        [81] = {
            type = "dialogue",
            text = "Inside the mountain, a cavern of red light. Over a river of lava, a path of black iron leads down.",
            nextEvent = 82
        },
        [82] = {
            type = "dialogue",
            text = "The heat roars. Then, from the dark ahead: TICK. TOCK. A heartbeat made of brass.",
            nextEvent = 83
        },
        [83] = {
            type = "branch",
            ifFlag = "march_rest",
            onTrue = 84,
            onFalse = 85
        },
        [84] = {
            type = "dialogue",
            text = "Steps behind you. Frost on the iron. The knights of the last march, swords drawn. 'Captain. We're with you.'",
            nextEvent = 85
        },
        [85] = {
            type = "branch",
            ifFlag = "spared_sallow",
            onTrue = 86,
            onFalse = 87
        },
        [86] = {
            type = "dialogue",
            text = "A masked man drops from a ledge: Sallow, of Whisperwood. 'I owe you a life. I'll pay it here.'",
            nextEvent = 87
        },
        [87] = {
            type = "branch",
            ifFlag = "squire_told",
            onTrue = 88,
            onFalse = 89
        },
        [88] = {
            type = "dialogue",
            npc = "scavenger",
            text = "Your old squire draws a rusty sword. 'I carried you home once, sir. Don't make me do it twice.'",
            nextEvent = 89
        },
        [89] = {
            type = "branch",
            ifFlag = "hesk_done",
            onTrue = 90,
            onFalse = 91
        },
        [90] = {
            type = "dialogue",
            text = "A spear hisses past your ear. Hesk, wrapped in white furs. 'Wolves, golems. What's one more?'",
            nextEvent = 91
        },
        [91] = {
            type = "dialogue",
            text = "The tunnel opens into a vast hall. Hung on chains in the middle: the Heart of Ash, a brass engine big as a house.",
            nextEvent = 92
        },
        [92] = {
            type = "dialogue",
            text = "Before it stands Vell, a key in her hands. Seven lights glow inside it. Over her looms a giant of brass.",
            nextEvent = 93
        },
        [93] = {
            type = "dialogue",
            text = "'You came. Of course you came. The dead never know when to lie down.' She doesn't turn round.",
            nextEvent = 94
        },
        [94] = {
            type = "branch",
            ifFlag = "vell_doubt",
            onTrue = 95,
            onFalse = 96
        },
        [95] = {
            type = "dialogue",
            setFlag = "vell_heard",
            text = "Her hands shake on the key. 'I hear that music box in my sleep. Every night, since the spire.'",
            nextEvent = 120
        },
        [96] = {
            type = "decision",
            question = "Vell lifts the key to the Heart.",
            options = {
                { text = "Play the music box", nextEvent = 97, ifItem = "Music box" },
                { text = "Show the drawing", nextEvent = 98, ifItem = "Child's drawing" },
                { text = "Draw your sword", nextEvent = 99 }
            }
        },
        [97] = {
            type = "dialogue",
            setFlag = "vell_heard",
            text = "The lullaby, thin and small in the roaring heat. Vell's shoulders shake. 'Not here. Not now. Please.'",
            nextEvent = 120
        },
        [98] = {
            type = "dialogue",
            setFlag = "vell_heard",
            text = "You hold up the drawing. A girl, a woman, a sun. Vell's breath catches. 'She drew that the week before...'",
            nextEvent = 120
        },
        [99] = {
            type = "dialogue",
            text = "Steel rings out in the great hall. Vell nods slowly. 'Good. That's simpler.'",
            nextEvent = 120
        },
        [102] = {
            type = "combat",
            enemyIds = {83, 84},
            boss = "colossus",
            onVictory = 131,
            onDefeat = "game_over"
        },
        [103] = {
            type = "combat",
            enemyIds = {82, 84},
            boss = "colossus",
            onVictory = 131,
            onDefeat = "game_over"
        },
        [107] = {
            type = "combat",
            enemyIds = {82},
            boss = "colossus",
            onVictory = 131,
            onDefeat = "game_over"
        },
        [109] = {
            type = "combat",
            enemyIds = {83},
            boss = "colossus",
            onVictory = 131,
            onDefeat = "game_over"
        },
        [120] = {
            type = "branch",
            ifFlag = "vell_heard",
            onTrue = 125,
            onFalse = 126
        },
        [125] = {
            type = "dialogue",
            text = "Vell steps back, the key clutched to her chest. She can't look at you. 'Colossus. Stop him.'",
            nextEvent = 127
        },
        [126] = {
            type = "dialogue",
            text = "Vell raises the key like a blade. 'Colossus! With me!' The giant of brass lurches into the light.",
            nextEvent = 128
        },
        [127] = {
            type = "branch",
            ifFlags = {"march_rest", "spared_sallow", "squire_told", "hesk_done"},
            atLeast = 2,
            onTrue = 129,
            onFalse = 107
        },
        [128] = {
            type = "branch",
            ifFlags = {"march_rest", "spared_sallow", "squire_told", "hesk_done"},
            atLeast = 2,
            onTrue = 130,
            onFalse = 103
        },
        [129] = {
            type = "dialogue",
            text = "Your allies swarm the Colossus. Swords jam its knees, a spear its gears. It staggers, smoking.",
            nextEvent = 109
        },
        [130] = {
            type = "dialogue",
            text = "Your allies swarm the Colossus. Swords jam its knees, a spear its gears. It staggers, smoking.",
            nextEvent = 102
        },
        [131] = {
            type = "reward",
            setFlag = "colossus_down",
            questDone = "Mount Cinder",
            gold = 200,
            exp = 400,
            text = "The Colossus falls in a storm of sparks and steam. Its furnace gutters out. The whole hall shakes.",
            nextEvent = 132
        },
        [132] = {
            type = "dialogue",
            text = "Vell stumbles to the Heart and pushes the key into its lock. She doesn't turn it. Not yet.",
            nextEvent = 133
        },
        [133] = {
            type = "dialogue",
            text = "'One turn back,' she whispers, 'and she wakes. And every grave in Ashmoor opens.' Her hand shakes.",
            nextEvent = 134
        },
        [134] = {
            type = "dialogue",
            text = "On a chain at her neck hangs an iron seal: a lion and a gear. Your name is on it. The first seal she stole.",
            nextEvent = 135
        },
        [135] = {
            type = "dialogue",
            text = "'Yes. Yours. I had to know it worked.' She laughs, or sobs. 'And look at you. It worked too well.'",
            nextEvent = 136
        },
        [136] = {
            type = "decision",
            question = "Vell's hand is on the key. The Heart ticks.",
            options = {
                { text = "Talk to her", nextEvent = 138, ifNotFlag = "vell_told" },
                { text = "Forgive her", nextEvent = 137, ifFlag = "vell_heard", ifNotFlag = "forgive_failed" },
                { text = "Break the Heart", nextEvent = 240 },
                { text = "Strike her down", nextEvent = 250 }
            }
        },
        [137] = {
            type = "branch",
            ifFlags = {"wren_peace", "harrow_peace", "miners_freed", "mourner_peace", "nim_saved", "tam_saved", "marrow_peace", "isolde_peace", "tobin_saved", "lion_peace", "pilgrims_done", "spared_sallow", "blessed", "captain_memory", "trial_mercy", "march_rest", "vell_trail"},
            atLeast = 5,
            onTrue = 140,
            onFalse = 141
        },
        [138] = {
            type = "dialogue",
            text = "'She was ten. A fever. I build clocks that run a hundred years. Her heart I couldn't keep a week.'",
            nextEvent = 139
        },
        [139] = {
            type = "dialogue",
            setFlag = "vell_told",
            text = "'So I tied her to the Heart. Her soul, there, in the brass. She's waiting for me.'",
            nextEvent = 136
        },
        [140] = {
            type = "dialogue",
            text = "You lower your sword. 'Lisette wouldn't want the valley's graves for her bed.' Vell stares at you.",
            nextEvent = 143
        },
        [141] = {
            type = "dialogue",
            setFlag = "forgive_failed",
            text = "'Forgive me?' Her eyes go hard. 'What do you know of mercy, soldier? You only ever killed for it.'",
            nextEvent = 142
        },
        [142] = {
            type = "dialogue",
            text = "She grips the key tighter. Whatever you did on the road here, it was not enough to reach her.",
            nextEvent = 136
        },
        [143] = {
            type = "dialogue",
            text = "'You saved them, didn't you? The miners. The boy. The knights. Even the ones who tried to kill you.'",
            nextEvent = 144
        },
        [144] = {
            type = "branch",
            ifFlag = "has_box",
            onTrue = 145,
            onFalse = 146
        },
        [145] = {
            type = "dialogue",
            text = "You wind the music box and set it on the Heart. The lullaby rises over the ticking, thin and sweet.",
            nextEvent = 147
        },
        [146] = {
            type = "dialogue",
            text = "Vell begins to hum. Softly, then louder: a lullaby. Her voice cracks, but she doesn't stop.",
            nextEvent = 147
        },
        [147] = {
            type = "dialogue",
            text = "Inside the brass, a small light stirs. A girl made of glow. She looks at her mother. She smiles.",
            nextEvent = 148
        },
        [148] = {
            type = "dialogue",
            text = "'I'm sorry, love,' Vell whispers. 'I kept you here. I couldn't let you go.' She lets go of the key.",
            nextEvent = 149
        },
        [149] = {
            type = "dialogue",
            text = "'Go on, Lisette. Mama's all right now.'",
            nextEvent = 230
        },
        [230] = {
            type = "dialogue",
            text = "The light rises. As it goes, the Heart turns: forward, one great slow turn. TOCK. The mountain sighs.",
            nextEvent = 231
        },
        [231] = {
            type = "dialogue",
            text = "The key cracks. Seven lights fly out, up through the rock, home to seven graves. The knights can rest.",
            nextEvent = 232
        },
        [232] = {
            type = "dialogue",
            text = "Vell lifts the chain from her neck and puts your seal in your hand. It's warm. For the first time, warm.",
            nextEvent = 233
        },
        [233] = {
            type = "dialogue",
            text = "'Keep it,' she says. 'Live. Somebody in this valley should get a second turn.'",
            nextEvent = 234
        },
        [234] = {
            type = "dialogue",
            setFlag = "ending_good",
            text = "Far away, in every town of Ashmoor, the clocks start at once. The sun comes up over the Shattered North.",
            background = "northBG",
            nextEvent = 300
        },
        [240] = {
            type = "dialogue",
            text = "You push Vell aside and raise your sword over the Heart. She screams. 'No! She's in there!'",
            nextEvent = 241
        },
        [241] = {
            type = "dialogue",
            text = "The blade comes down on the brass. Again. Again. Gears burst, and seven lights tear free from the key.",
            nextEvent = 242
        },
        [242] = {
            type = "dialogue",
            text = "With a sound like every clock in the world stopping at once, the Heart of Ash goes still. Silence.",
            nextEvent = 243
        },
        [243] = {
            type = "dialogue",
            text = "Across the valley the clocks stop, forever. The dead neither sleep nor rage now. They simply stay.",
            nextEvent = 244
        },
        [244] = {
            type = "dialogue",
            text = "Vell kneels by the broken Heart, very small. She never looks at you. At last she walks away into the dark.",
            nextEvent = 245
        },
        [245] = {
            type = "dialogue",
            text = "Then you feel it: a cold creeping up from your feet. You were only ever awake on borrowed time.",
            nextEvent = 246
        },
        [246] = {
            type = "dialogue",
            setFlag = "ending_normal",
            text = "Not today. Not tomorrow. But like a clock with no one to wind it, slowly, you are running down.",
            background = "northBG",
            nextEvent = 300
        },
        [250] = {
            type = "dialogue",
            text = "Your sword finds her before she can speak. Vell gasps, more surprised than hurt. Her hand is on the key.",
            nextEvent = 251
        },
        [251] = {
            type = "dialogue",
            text = "'Then... let her...' With the last of her strength, she turns the key. Backwards.",
            nextEvent = 252
        },
        [252] = {
            type = "dialogue",
            text = "The Heart screams. Its gears spin the wrong way, faster and faster. The seven lights in the key burn red.",
            nextEvent = 253
        },
        [253] = {
            type = "dialogue",
            text = "Through the rock you feel it: every grave in Ashmoor cracking open. The dead are waking. All of them.",
            nextEvent = 254
        },
        [254] = {
            type = "dialogue",
            text = "Your seal flares on her chain. Your soul, bound to the Heart, jams its gears. It slows. It won't stop.",
            nextEvent = 255
        },
        [255] = {
            type = "dialogue",
            text = "The Heart grinds on, half stopped, half backwards. Outside, the sun climbs, and freezes at dawn.",
            nextEvent = 256
        },
        [256] = {
            type = "dialogue",
            setFlag = "ending_bad",
            text = "You sit down against the brass. Your seal holds the Heart, and the Heart holds you. You won't stand again.",
            nextEvent = 400
        },
        [300] = {
            type = "dialogue",
            text = "And the valley?",
            background = "cityBG",
            nextEvent = 303
        },
        [303] = {
            type = "branch",
            ifFlag = "tinker_done",
            onTrue = 304,
            onFalse = 305
        },
        [304] = {
            type = "dialogue",
            npc = "tinker",
            text = "In Cogwick, the tinker takes an apprentice at last, and tells everyone he once fixed a clock for a dead knight.",
            background = "cityBG",
            nextEvent = 306
        },
        [305] = {
            type = "dialogue",
            text = "In Cogwick, the Rusty Cog tells tall tales about a knight who climbed up out of the sewers.",
            background = "cityBG",
            nextEvent = 306
        },
        [306] = {
            type = "branch",
            ifFlag = "wren_peace",
            onTrue = 307,
            onFalse = 308
        },
        [307] = {
            type = "dialogue",
            npc = "briar",
            text = "In Whisperwood the bells hang again. Briar swears the fog sings now, softly: a marching song.",
            background = "forestBG",
            nextEvent = 309
        },
        [308] = {
            type = "dialogue",
            npc = "briar",
            text = "In Whisperwood the fog still whispers. Briar hangs her bells, and on most nights they're enough.",
            background = "forestBG",
            nextEvent = 309
        },
        [309] = {
            type = "branch",
            ifFlag = "spared_sallow",
            onTrue = 310,
            onFalse = 312
        },
        [310] = {
            type = "dialogue",
            text = "Sallow the mask became Sallow the woodcutter. He never takes the mask off, but he's never late.",
            background = "forestBG",
            nextEvent = 312
        },
        [312] = {
            type = "branch",
            ifFlag = "miners_freed",
            onTrue = 313,
            onFalse = 314
        },
        [313] = {
            type = "dialogue",
            npc = "maud",
            text = "In Ironhollow, Tobb leads the miners back down. They sing in the dark now, and Maud sells them the lamps.",
            background = "minesBG",
            nextEvent = 315
        },
        [314] = {
            type = "dialogue",
            npc = "maud",
            text = "In Ironhollow the galleries stay shut. Maud sells pickaxes to no one, and waits for her brother.",
            background = "minesBG",
            nextEvent = 315
        },
        [315] = {
            type = "branch",
            ifFlag = "nim_saved",
            onTrue = 316,
            onFalse = 317
        },
        [316] = {
            type = "dialogue",
            npc = "pell",
            text = "In Gearford, Nim builds his first clock. It runs backwards. He swears it's a joke.",
            background = "foundryBG",
            nextEvent = 318
        },
        [317] = {
            type = "dialogue",
            npc = "pell",
            text = "In Gearford, the Copper Kettle keeps a candle in the window for an apprentice who never came home.",
            background = "foundryBG",
            nextEvent = 318
        },
        [318] = {
            type = "branch",
            ifFlag = "mourner_peace",
            onTrue = 319,
            onFalse = 321
        },
        [319] = {
            type = "dialogue",
            text = "In Vell's old workshop the brass mourner sits by the window, quiet, as if waiting for spring.",
            background = "workshopBG",
            nextEvent = 321
        },
        [321] = {
            type = "branch",
            ifFlag = "tam_saved",
            onTrue = 322,
            onFalse = 323
        },
        [322] = {
            type = "dialogue",
            npc = "nessa",
            text = "In Saltmere, Nessa and Tam haul nets with old Hobb. Every night, Tam tells the tale of the Grey Gull.",
            background = "harborBG",
            nextEvent = 324
        },
        [323] = {
            type = "dialogue",
            npc = "nessa",
            text = "In Saltmere, Nessa keeps the Drowned Anchor open all night: a lamp for a brother lost at sea.",
            background = "harborBG",
            nextEvent = 324
        },
        [324] = {
            type = "branch",
            ifFlag = "marrow_peace",
            onTrue = 325,
            onFalse = 327
        },
        [325] = {
            type = "dialogue",
            text = "Out at sea, sailors say the tide bell rings on calm nights, and that the fishing is good.",
            background = "harborBG",
            nextEvent = 327
        },
        [327] = {
            type = "branch",
            ifFlag = "isolde_peace",
            onTrue = 328,
            onFalse = 329
        },
        [328] = {
            type = "dialogue",
            npc = "marten",
            text = "On the Barrow Fields the graves are closed. Marten carves a name in his chapel: Dame Isolde.",
            background = "barrowBG",
            nextEvent = 330
        },
        [329] = {
            type = "dialogue",
            npc = "marten",
            text = "On the Barrow Fields, Marten closes the opened graves one by one. It will take him the rest of his life.",
            background = "barrowBG",
            nextEvent = 330
        },
        [330] = {
            type = "branch",
            ifFlag = "tobin_saved",
            onTrue = 331,
            onFalse = 332
        },
        [331] = {
            type = "dialogue",
            npc = "wenna",
            text = "On Ridge Road, Wenna's boy Tobin plays at knights in the empty keep. He always plays the captain.",
            background = "keepBG",
            nextEvent = 333
        },
        [332] = {
            type = "dialogue",
            npc = "wenna",
            text = "On Ridge Road, Wenna keeps a lamp in the window for her boy. Some nights she thinks she sees him.",
            background = "keepBG",
            nextEvent = 333
        },
        [333] = {
            type = "branch",
            ifFlag = "lion_peace",
            onTrue = 334,
            onFalse = 336
        },
        [334] = {
            type = "dialogue",
            text = "At Lionsgate the bronze lion sleeps across the north gate, and the old ghosts keep the walls.",
            background = "keepBG",
            nextEvent = 336
        },
        [336] = {
            type = "branch",
            ifFlag = "pilgrims_done",
            onTrue = 337,
            onFalse = 338
        },
        [337] = {
            type = "dialogue",
            npc = "mirren",
            text = "Under the Clockspire, pilgrims come again in winter. Mirren keeps them the bed by the chimney.",
            background = "spireBG",
            nextEvent = 339
        },
        [338] = {
            type = "dialogue",
            npc = "mirren",
            text = "Under the Clockspire, Mirren keeps a pot of cider on for travellers. Fewer come every year.",
            background = "spireBG",
            nextEvent = 339
        },
        [339] = {
            type = "dialogue",
            npc = "yrsa",
            text = "At the Steam Vents, Yrsa's bathhouse is full every night. Brask has two apprentices and a new anvil.",
            background = "northBG",
            nextEvent = 342
        },
        [342] = {
            type = "branch",
            ifFlag = "march_rest",
            onTrue = 343,
            onFalse = 345
        },
        [343] = {
            type = "dialogue",
            text = "Under Mirror Lake, the knights of the last march stand at ease. The ice above them is smooth and quiet.",
            background = "northBG",
            nextEvent = 345
        },
        [345] = {
            type = "branch",
            ifFlag = "ending_good",
            onTrue = 346,
            onFalse = 347
        },
        [346] = {
            type = "dialogue",
            text = "Vell went back to Gearford and teaches apprentices. She never builds clocks now. Only music boxes.",
            background = "workshopBG",
            nextEvent = 348
        },
        [347] = {
            type = "dialogue",
            text = "Vell was never seen again. In Tickhollow they say a woman in grey left a music box on the inn's step.",
            background = "spireBG",
            nextEvent = 348
        },
        [348] = {
            type = "branch",
            ifFlag = "squire_told",
            onTrue = 349,
            onFalse = 350
        },
        [349] = {
            type = "dialogue",
            npc = "scavenger",
            text = "And your old squire? He opened a shop in Cogwick. Over the door hangs a lion and a gear.",
            background = "cityBG",
            nextEvent = 351
        },
        [350] = {
            type = "dialogue",
            npc = "scavenger",
            text = "And the scavenger? He went back to his tunnels, humming the Order's march.",
            background = "cityBG",
            nextEvent = 351
        },
        [351] = {
            type = "branch",
            ifFlag = "ending_good",
            onTrue = 352,
            onFalse = 354
        },
        [352] = {
            type = "dialogue",
            text = "As for you, you walk down out of the mountain with a warm seal in your pocket. You have a name. And time.",
            background = "northBG",
            nextEvent = 353
        },
        [353] = {
            type = "chapter_end",
            text = "The Heart turns forward. The valley wakes, and so do you.",
            ending = "The Turning",
            endingKind = "good",
            background = "northBG"
        },
        [354] = {
            type = "dialogue",
            text = "As for you, you find a quiet hill over the valley where the light is good. You sit, and watch, and wait.",
            background = "northBG",
            nextEvent = 355
        },
        [355] = {
            type = "chapter_end",
            text = "The Heart is broken. The clocks of Ashmoor will never run again.",
            ending = "The Stopped Clocks",
            endingKind = "normal",
            background = "northBG"
        },
        [400] = {
            type = "dialogue",
            text = "And the valley?",
            background = "cityBG",
            nextEvent = 401
        },
        [401] = {
            type = "dialogue",
            text = "In Cogwick, the dead of the churchyard walk the square. The living bar their doors and pray.",
            background = "cityBG",
            nextEvent = 402
        },
        [402] = {
            type = "branch",
            ifFlag = "wren_peace",
            onTrue = 403,
            onFalse = 404
        },
        [403] = {
            type = "dialogue",
            npc = "briar",
            text = "In Whisperwood, Dame Wren's ghost stands guard over Briar's hut. As long as she can.",
            background = "forestBG",
            nextEvent = 405
        },
        [404] = {
            type = "dialogue",
            text = "Whisperwood's fog grew teeth. No one has seen Briar since the first night.",
            background = "forestBG",
            nextEvent = 405
        },
        [405] = {
            type = "branch",
            ifFlag = "miners_freed",
            onTrue = 406,
            onFalse = 407
        },
        [406] = {
            type = "dialogue",
            npc = "maud",
            text = "In Ironhollow, the miners you freed barricade the galleries. They hold. For now.",
            background = "minesBG",
            nextEvent = 408
        },
        [407] = {
            type = "dialogue",
            text = "Ironhollow is silent. Lamps move in the deep galleries, carried by no one living.",
            background = "minesBG",
            nextEvent = 408
        },
        [408] = {
            type = "branch",
            ifFlag = "tam_saved",
            onTrue = 409,
            onFalse = 410
        },
        [409] = {
            type = "dialogue",
            npc = "nessa",
            text = "Hobb's boat carries what's left of Saltmere out to sea. Nessa and Tam row. They don't look back.",
            background = "harborBG",
            nextEvent = 411
        },
        [410] = {
            type = "dialogue",
            text = "Saltmere's harbour fills with drowned sailors, walking up out of the tide.",
            background = "harborBG",
            nextEvent = 411
        },
        [411] = {
            type = "dialogue",
            npc = "marten",
            text = "On the Barrow Fields every grave stands open. Marten rings the chapel bell until his hands bleed.",
            background = "barrowBG",
            nextEvent = 412
        },
        [412] = {
            type = "branch",
            ifFlag = "lion_peace",
            onTrue = 413,
            onFalse = 414
        },
        [413] = {
            type = "dialogue",
            text = "At Lionsgate, the bronze lion wakes and holds the gate against the dead. The old ghosts stand with it.",
            background = "keepBG",
            nextEvent = 415
        },
        [414] = {
            type = "dialogue",
            text = "Lionsgate's ghosts march out of the keep, to whatever war the dead are fighting now.",
            background = "keepBG",
            nextEvent = 415
        },
        [415] = {
            type = "branch",
            ifFlag = "squire_told",
            onTrue = 416,
            onFalse = 417
        },
        [416] = {
            type = "dialogue",
            npc = "scavenger",
            text = "Your old squire waits at the foot of Mount Cinder every day, for a captain who doesn't come down.",
            background = "northBG",
            nextEvent = 418
        },
        [417] = {
            type = "dialogue",
            npc = "scavenger",
            text = "The scavenger went back to his tunnels. Down there, at least, the dead are used to him.",
            background = "northBG",
            nextEvent = 418
        },
        [418] = {
            type = "dialogue",
            text = "By the Heart, Vell lies still. Beside her, in the brass, a small light flickers. It never wakes.",
            background = "northBG",
            nextEvent = 419
        },
        [419] = {
            type = "dialogue",
            text = "And you sleep in the stone, captain of no one, while the sun stands still at dawn over Ashmoor.",
            background = "northBG",
            nextEvent = 420
        },
        [420] = {
            type = "chapter_end",
            text = "The Heart runs backwards. The dead of Ashmoor walk under an ashen dawn.",
            ending = "Ashen Dawn",
            endingKind = "bad",
            background = "northBG"
        }
    }
}

-- Phase 1 lists all the chapter's events
do
    local ids = C1Chapters.CHAPTER_9.phases[1].events
    for id in pairs(C1Chapters.CHAPTER_9.events) do table.insert(ids, id) end
    table.sort(ids)
end

-- Chapters by number. To add one: C1Chapters.CHAPTER_N = {...} and list[N] = C1Chapters.CHAPTER_N.
C1Chapters.list = {
    [0] = C1Chapters.CHAPTER_0,
    [1] = C1Chapters.CHAPTER_1,
    [2] = C1Chapters.CHAPTER_2,
    [3] = C1Chapters.CHAPTER_3,
    [4] = C1Chapters.CHAPTER_4,
    [5] = C1Chapters.CHAPTER_5,
    [6] = C1Chapters.CHAPTER_6,
    [7] = C1Chapters.CHAPTER_7,
    [8] = C1Chapters.CHAPTER_8,
    [9] = C1Chapters.CHAPTER_9
}

return C1Chapters
