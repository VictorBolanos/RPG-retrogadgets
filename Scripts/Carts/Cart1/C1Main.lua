-- C1Main.lua - Cartridge 1 manifest. Cartridge.lua loads it on detecting the cartridge.
-- Gathers everything that belongs to this story: data (C1Data), chapters (C1Chapters),
-- sprite sheets (Img/Carts/Cart1 and Img/Titles), the starting player and the test gear.
local rom = gdt.ROM

local C1Main = {
    id = 1,
    name = "Cartridge 1",

    data = require("/Scripts/Carts/Cart1/C1Data.lua"),
    chapters = require("/Scripts/Carts/Cart1/C1Chapters.lua"),
    -- Translations of the cartridge texts (key: the English text)
    lang = require("/Scripts/Carts/Cart1/C1Lang.lua"),
    -- Maps of the world, the town, the underground, the north, the forest, the mines, Gearford and Saltmere (M key)
    map = require("/Scripts/Carts/Cart1/C1Map.lua"),
    startChapter = 0,
    startEvent = 0,

    sheets = {
        items = rom.User.SpriteSheets["Img/Carts/Cart1/Sprites/C1Items.png"],
        skills = rom.User.SpriteSheets["Img/Carts/Cart1/Sprites/C1Skills.png"],
        enemies = rom.User.SpriteSheets["Img/Carts/Cart1/Sprites/C1Enemies.png"],
        enemies2 = rom.User.SpriteSheets["Img/Carts/Cart1/Sprites/C1Enemies2.png"],   -- enemies with sheet = 2
        npcs = rom.User.SpriteSheets["Img/Carts/Cart1/Sprites/C1Npcs.png"],
        -- Backgrounds by phase.background (C1Chapters keys). Animated: list of frames
        -- {sheet, column}. The sheets are 256x64 (2 cells of 128x64): each C1*BG.png holds
        -- frames 0 and 1, and its C1*BG2.png frame 2 (cell 0; cell 1 is empty).
        backgrounds = (function()
            local function anim(a, b) return {{a, 0}, {a, 1}, {b, 0}} end
            return {
                sewersBG = anim(rom.User.SpriteSheets["Img/Carts/Cart1/Backgrounds/Outdoor/C1SewersBG.png"], rom.User.SpriteSheets["Img/Carts/Cart1/Backgrounds/Outdoor/C1SewersBG2.png"]),
                cityBG = anim(rom.User.SpriteSheets["Img/Carts/Cart1/Backgrounds/Outdoor/C1CityBG.png"], rom.User.SpriteSheets["Img/Carts/Cart1/Backgrounds/Outdoor/C1CityBG2.png"]),
                catacombsBG = anim(rom.User.SpriteSheets["Img/Carts/Cart1/Backgrounds/Outdoor/C1CatacombsBG.png"], rom.User.SpriteSheets["Img/Carts/Cart1/Backgrounds/Outdoor/C1CatacombsBG2.png"]),
                forestBG = anim(rom.User.SpriteSheets["Img/Carts/Cart1/Backgrounds/Outdoor/C1ForestBG.png"], rom.User.SpriteSheets["Img/Carts/Cart1/Backgrounds/Outdoor/C1ForestBG2.png"]),
                minesBG = anim(rom.User.SpriteSheets["Img/Carts/Cart1/Backgrounds/Outdoor/C1MinesBG.png"], rom.User.SpriteSheets["Img/Carts/Cart1/Backgrounds/Outdoor/C1MinesBG2.png"]),
                foundryBG = anim(rom.User.SpriteSheets["Img/Carts/Cart1/Backgrounds/Outdoor/C1FoundryBG.png"], rom.User.SpriteSheets["Img/Carts/Cart1/Backgrounds/Outdoor/C1FoundryBG2.png"]),
                harborBG = anim(rom.User.SpriteSheets["Img/Carts/Cart1/Backgrounds/Outdoor/C1HarborBG.png"], rom.User.SpriteSheets["Img/Carts/Cart1/Backgrounds/Outdoor/C1HarborBG2.png"]),
                cogBG = anim(rom.User.SpriteSheets["Img/Carts/Cart1/Backgrounds/Indoor/C1CogBG.png"], rom.User.SpriteSheets["Img/Carts/Cart1/Backgrounds/Indoor/C1CogBG2.png"]),
                kettleBG = anim(rom.User.SpriteSheets["Img/Carts/Cart1/Backgrounds/Indoor/C1KettleBG.png"], rom.User.SpriteSheets["Img/Carts/Cart1/Backgrounds/Indoor/C1KettleBG2.png"]),
                anchorBG = anim(rom.User.SpriteSheets["Img/Carts/Cart1/Backgrounds/Indoor/C1AnchorBG.png"], rom.User.SpriteSheets["Img/Carts/Cart1/Backgrounds/Indoor/C1AnchorBG2.png"]),
                guildBG = anim(rom.User.SpriteSheets["Img/Carts/Cart1/Backgrounds/Indoor/C1GuildBG.png"], rom.User.SpriteSheets["Img/Carts/Cart1/Backgrounds/Indoor/C1GuildBG2.png"]),
                workshopBG = anim(rom.User.SpriteSheets["Img/Carts/Cart1/Backgrounds/Indoor/C1WorkshopBG.png"], rom.User.SpriteSheets["Img/Carts/Cart1/Backgrounds/Indoor/C1WorkshopBG2.png"]),
                cryptBG = anim(rom.User.SpriteSheets["Img/Carts/Cart1/Backgrounds/Indoor/C1CryptBG.png"], rom.User.SpriteSheets["Img/Carts/Cart1/Backgrounds/Indoor/C1CryptBG2.png"]),
                caveBG = anim(rom.User.SpriteSheets["Img/Carts/Cart1/Backgrounds/Indoor/C1CaveBG.png"], rom.User.SpriteSheets["Img/Carts/Cart1/Backgrounds/Indoor/C1CaveBG2.png"]),
                shipBG = anim(rom.User.SpriteSheets["Img/Carts/Cart1/Backgrounds/Indoor/C1ShipBG.png"], rom.User.SpriteSheets["Img/Carts/Cart1/Backgrounds/Indoor/C1ShipBG2.png"]),
                lighthouseBG = anim(rom.User.SpriteSheets["Img/Carts/Cart1/Backgrounds/Indoor/C1LighthouseBG.png"], rom.User.SpriteSheets["Img/Carts/Cart1/Backgrounds/Indoor/C1LighthouseBG2.png"]),
                -- Chapter 6: the moor, the inn, the chapel and the barrow halls
                barrowBG = anim(rom.User.SpriteSheets["Img/Carts/Cart1/Backgrounds/Outdoor/C1BarrowBG.png"], rom.User.SpriteSheets["Img/Carts/Cart1/Backgrounds/Outdoor/C1BarrowBG2.png"]),
                lanternBG = anim(rom.User.SpriteSheets["Img/Carts/Cart1/Backgrounds/Indoor/C1LanternBG.png"], rom.User.SpriteSheets["Img/Carts/Cart1/Backgrounds/Indoor/C1LanternBG2.png"]),
                chapelBG = anim(rom.User.SpriteSheets["Img/Carts/Cart1/Backgrounds/Indoor/C1ChapelBG.png"], rom.User.SpriteSheets["Img/Carts/Cart1/Backgrounds/Indoor/C1ChapelBG2.png"]),
                barrowInBG = anim(rom.User.SpriteSheets["Img/Carts/Cart1/Backgrounds/Indoor/C1BarrowInBG.png"], rom.User.SpriteSheets["Img/Carts/Cart1/Backgrounds/Indoor/C1BarrowInBG2.png"]),
                keepBG = anim(rom.User.SpriteSheets["Img/Carts/Cart1/Backgrounds/Outdoor/C1KeepBG.png"], rom.User.SpriteSheets["Img/Carts/Cart1/Backgrounds/Outdoor/C1KeepBG2.png"]),
                hallBG = anim(rom.User.SpriteSheets["Img/Carts/Cart1/Backgrounds/Indoor/C1HallBG.png"], rom.User.SpriteSheets["Img/Carts/Cart1/Backgrounds/Indoor/C1HallBG2.png"]),
                -- Chapter 8: the snows under the spire and its gear halls
                spireBG = anim(rom.User.SpriteSheets["Img/Carts/Cart1/Backgrounds/Outdoor/C1SpireBG.png"], rom.User.SpriteSheets["Img/Carts/Cart1/Backgrounds/Outdoor/C1SpireBG2.png"]),
                gearsBG = anim(rom.User.SpriteSheets["Img/Carts/Cart1/Backgrounds/Indoor/C1GearsBG.png"], rom.User.SpriteSheets["Img/Carts/Cart1/Backgrounds/Indoor/C1GearsBG2.png"]),
                -- Chapter 9: the frozen north and the hall of the Heart of Ash
                northBG = anim(rom.User.SpriteSheets["Img/Carts/Cart1/Backgrounds/Outdoor/C1NorthBG.png"], rom.User.SpriteSheets["Img/Carts/Cart1/Backgrounds/Outdoor/C1NorthBG2.png"]),
                heartBG = anim(rom.User.SpriteSheets["Img/Carts/Cart1/Backgrounds/Indoor/C1HeartBG.png"], rom.User.SpriteSheets["Img/Carts/Cart1/Backgrounds/Indoor/C1HeartBG2.png"])
            }
        end)(),
        defaultBackground = "sewersBG",
        -- Animated backgrounds: seconds per frame
        backgroundFrameTime = 0.25,
        -- Maps (128x64 cell, by map.sheet of C1Map) and map icons (8x8 cell)
        maps = {
            mapWorld = rom.User.SpriteSheets["Img/Carts/Cart1/Maps/C1MapWorld.png"],
            mapUnder = rom.User.SpriteSheets["Img/Carts/Cart1/Maps/C1MapUnder.png"],
            mapWild = rom.User.SpriteSheets["Img/Carts/Cart1/Maps/C1MapWild.png"],
            mapCity = rom.User.SpriteSheets["Img/Carts/Cart1/Maps/C1MapCity.png"],
            mapBarrow = rom.User.SpriteSheets["Img/Carts/Cart1/Maps/C1MapBarrow.png"],
            mapSpire = rom.User.SpriteSheets["Img/Carts/Cart1/Maps/C1MapSpire.png"]
        },
        mapIcons = rom.User.SpriteSheets["Img/Carts/Cart1/Maps/C1MapIcons.png"],
        -- Title image (64x64, cell 0,0); it is the same as the cartridge sticker
        title = rom.User.SpriteSheets["Img/Titles/C1Title.png"]
    },

    -- Music (Scripts/Core/Sound.lua). The samples are imported in the game (tools/build_audio.py).
    -- By situation; outside them, the map place's (places), the phase background's
    -- (backgrounds) or the default one.
    sound = {
        music = {
            title = "C1MusTitle.ogg",
            battle = "C1MusBattle.ogg",
            boss = "C1MusBoss.ogg",       -- fights with boss = true
            bosses = {harrow = "C1MusHarrow.ogg", mourner = "C1MusHarrow.ogg", marrow = "C1MusHarrow.ogg", isolde = "C1MusHarrow.ogg", lion = "C1MusHarrow.ogg", sorrel = "C1MusHarrow.ogg", colossus = "C1MusHarrow.ogg"},  -- bosses with their own music (boss = "id")
            shop = "C1MusShop.ogg",
            gameover = "C1MusGameOver.ogg",
            places = {
                tavern = "C1MusTavern.ogg",
                -- Whisperwood (chapter 2)
                hermit = "C1MusHermit.ogg",
                mire = "C1MusMire.ogg",
                maskcamp = "C1MusCamp.ogg",
                heartwood = "C1MusHeart.ogg",
                -- Ironhollow (chapter 3)
                gasgallery = "C1MusGas.ogg",
                smelter = "C1MusSmelter.ogg",
                -- Gearford (chapter 4)
                kettle = "C1MusTavern.ogg",
                clocktower = "C1MusCamp.ogg",
                slagpits = "C1MusSmelter.ogg",
                sluice = "C1MusSewers.ogg",
                guildhall = "C1MusCrypt.ogg",
                workshop = "C1MusHeart.ogg",
                -- Saltmere (chapter 5)
                anchor = "C1MusTavern.ogg",
                tideclock = "C1MusCamp.ogg",
                saltflats = "C1MusMire.ogg",
                lighthouse = "C1MusCrypt.ogg",
                caves = "C1MusSewers.ogg",
                ship = "C1MusHeart.ogg",
                -- Barrow Fields (chapter 6)
                gallows = "C1MusTown.ogg",
                thornby = "C1MusTown.ogg",
                lantern = "C1MusTavern.ogg",
                chapel = "C1MusHermit.ogg",
                fields = "C1MusCrypt.ogg",
                peatbog = "C1MusMire.ogg",
                digsite = "C1MusCamp.ogg",
                kingsbarrow = "C1MusHeart.ogg",
                lastbarrow = "C1MusHermit.ogg",
                -- Lionsgate Keep (chapter 7)
                ridge = "C1MusTown.ogg",
                hollin = "C1MusTavern.ogg",
                bailey = "C1MusCamp.ogg",
                barracks = "C1MusHermit.ogg",
                armory = "C1MusSmelter.ogg",
                ramparts = "C1MusMines.ogg",
                cistern = "C1MusSewers.ogg",
                captainhall = "C1MusCrypt.ogg",
                liongate = "C1MusHeart.ogg",
                -- The Clockspire (chapter 8)
                frostroad = "C1MusTown.ogg",
                tickhollow = "C1MusTavern.ogg",
                oswinshop = "C1MusHermit.ogg",
                pendulum = "C1MusMines.ogg",
                spiregate = "C1MusCamp.ogg",
                gearworks = "C1MusSmelter.ogg",
                archive = "C1MusCrypt.ogg",
                bellchamber = "C1MusGas.ogg",
                clockface = "C1MusHeart.ogg",
                -- The Shattered North (chapter 9)
                frostpass = "C1MusMines.ogg",
                rimecaves = "C1MusCrypt.ogg",
                mirrorlake = "C1MusHermit.ogg",
                steamvents = "C1MusTavern.ogg",
                obsidian = "C1MusSmelter.ogg",
                emberfields = "C1MusGas.ogg",
                cinder = "C1MusHeart.ogg"
            },
            backgrounds = {
                sewersBG = "C1MusSewers.ogg",
                cityBG = "C1MusTown.ogg",
                catacombsBG = "C1MusCrypt.ogg",
                forestBG = "C1MusForest.ogg",
                minesBG = "C1MusMines.ogg",
                foundryBG = "C1MusTown.ogg",
                harborBG = "C1MusTown.ogg",
                barrowBG = "C1MusCrypt.ogg",
                keepBG = "C1MusTown.ogg",
                spireBG = "C1MusMines.ogg",
                northBG = "C1MusMines.ogg",
                heartBG = "C1MusHeart.ogg"
            },
            default = "C1MusTown.ogg"
        }
    },

    -- Fixed item names (typos): old saves are translated on load.
    -- Recipes are named "<item> Recipe", so they are translated with the same map.
    itemRenames = {
        ["Coffe"] = "Coffee",
        ["Coffe bean"] = "Coffee bean",
        ["Ruby necklance"] = "Ruby necklace",
        ["Emerald necklance"] = "Emerald necklace",
        ["Sapphire necklance"] = "Sapphire necklace",
        ["Amethyst necklance"] = "Amethyst necklace",
        ["Topaz necklance"] = "Topaz necklace",
        ["Cheese whipping"] = "Cheese bun",
        ["Sausage whipping"] = "Sausage bun",
        ["Fish whipping"] = "Fish bun"
    },

    playerName = "SirBolas",

    -- The game's endings (chapter 9) and the cast of the credits roll (EndingUI): npc = BD.npcs id
    endingCount = 3,
    endingCast = {
        {npc = "scavenger", role = "The squire"},
        {npc = "tinker", role = "Cogwick"},
        {npc = "briar", role = "Whisperwood"},
        {npc = "maud", role = "Ironhollow"},
        {npc = "dunstan", role = "Ironhollow"},
        {npc = "pell", role = "Gearford"},
        {npc = "corra", role = "Gearford"},
        {npc = "nessa", role = "Saltmere"},
        {npc = "brann", role = "Saltmere"},
        {npc = "hobb", role = "Saltmere"},
        {npc = "tilda", role = "Barrow Fields"},
        {npc = "hale", role = "Barrow Fields"},
        {npc = "marten", role = "Barrow Fields"},
        {npc = "wenna", role = "Lionsgate Keep"},
        {npc = "gage", role = "Lionsgate Keep"},
        {npc = "brannoc", role = "Lionsgate Keep"},
        {npc = "mirren", role = "The Clockspire"},
        {npc = "oswin", role = "The Clockspire"},
        {npc = "quill", role = "The Clockspire"},
        {npc = "hesk", role = "The North"},
        {npc = "yrsa", role = "The North"},
        {npc = "brask", role = "The North"}
    }
}

-- Starting kits, chosen after New game (GameController, kit screen). In menu order:
--   name and lines: option and its two description lines (English keys, <= 28 chars)
--   gold: added to the starting gold (it can be negative)
--   equip: {item, slot} equipped from the start; items: {item, qty} in the bag
C1Main.kits = {
    {id = "easy", name = "Easy", lines = {"Sword, cap, shirt and", "sandals. +10 gold."},
        gold = 10,
        equip = {{"Sword", "rHand"}, {"Leather cap", "head"}, {"Leather shirt", "body"}, {"Leather sandals", "feet"}},
        items = {{"Health Potion", 1}, {"Bread", 1}}},
    {id = "normal", name = "Normal", lines = {"Knife and leather shirt.", "A potion and a bread."},
        gold = 0,
        equip = {{"Knife", "rHand"}, {"Leather shirt", "body"}},
        items = {{"Health Potion", 1}, {"Bread", 1}}},
    {id = "hard", name = "Hard", lines = {"Nothing at all.", "-10 gold."},
        gold = -10,
        equip = {},
        items = {}},
}
C1Main.defaultKit = 2   -- Normal: the one first selected (and the one used without a choice)

-- Starting player of a new game. kit: entry of C1Main.kits (Normal if missing)
function C1Main:NewPlayer(Player, kit)
    kit = kit or self.kits[self.defaultKit]
    --(chapter, subChapter, gold, name, level, exp, expToNextLevel, points, skillPoints, hunger, sleepyness, health, maxHealth, mana, maxMana, stats, equipment, inventory, skills, selectedSkills)
    -- stats: {str, agi, dex, int, vit}, all 5. 25 gold (plus the kit's), 4 stat points, 2 skill points, 50 HP and 15 MP
    -- (2 points: one or two first skills; the rest is earned one per level)
    local gold = math.max(0, 25 + (kit.gold or 0))
    local player = Player:new(self.startChapter, 0, gold, self.playerName, 1, 0, nil, 4, 2, 50, 50, 50, 50, 15, 15, {5,5,5,5,5}, {}, {}, {}, {})

    -- The kit's gear (equipped) and supplies
    for _, e in ipairs(kit.equip or {}) do
        player:addItemToInventory(e[1], 1)
        player:equipItem(e[1], e[2], true)
    end
    for _, e in ipairs(kit.items or {}) do
        player:addItemToInventory(e[1], e[2])
    end
    player:updateSubStats()
    return player
end

-- Fixes the story flags of an older save (GameController LoadGame, after reading them).
-- Saves from before the chapter 1 journal: beating Sir Aldric left no flag, so the quests
-- stayed open and the reeve and the stranger did not react. Any sign of having left the
-- crypt behind (the courier's reveals, the chapter 1 exit, or a later chapter) means he rests.
function C1Main:FixFlags(flags, player)
    local beaten = flags.leave_c1 or flags.known_whisperwood or flags.known_gearford
        or (player.chapter or 0) >= 2
    if beaten and not flags.aldric_rest then
        flags.aldric_rest = true
        -- Past chapter 1 the old reeve paid on the way out: don't show it as lost.
        -- Still in chapter 1, the reeve pays when you talk to him
        if flags.bounty and (player.chapter or 0) >= 2 then flags.bounty_paid = true end
    end
    -- Which way he went to rest (the journal shows that reward): older saves don't say.
    -- The blessing and the seal open the peaceful ending, so they most likely took it
    if flags.aldric_rest and not flags.aldric_blessed and not flags.aldric_fought then
        if flags.blessed and flags.has_seal then
            flags.aldric_blessed = true
        else
            flags.aldric_fought = true
        end
    end
end

-- DEBUG only (GameController): test gear and items on the player already created
function C1Main:Testing(player)
    player:addItemToInventory("Knife", 1)
    player:addItemToInventory("Axe", 1)
    player:addItemToInventory("Greatsword", 1)   -- two handed weapon test

    player:addItemToInventory("Leather cap", 1)
    player:addItemToInventory("Leather shirt", 1)
    player:addItemToInventory("Leather boots", 1)

    player:addItemToInventory("Health Potion", 1)
    player:addItemToInventory("Mana Potion", 2)   -- test for bug #6
    player:addItemToInventory("Mushroom", 2)      -- test for bug #5
    player:addItemToInventory("Sausage bun", 2)
    player:addItemToInventory("Iron Chestplate", 1)
    player:addItemToInventory("Iron boots", 1)

    player:addItemToInventory("Emerald pendant", 1)
    player:addItemToInventory("Ruby necklace", 1)

    player:addItemToInventory("Silver ingot", 8)
    player:addItemToInventory("Emerald", 1)
    player:addItemToInventory("Sapphire", 3)
    player:addItemToInventory("Amethyst", 6)
    player:addItemToInventory("Topaz", 6)
    player:addItemToInventory("Diamond", 1)

    -- Recipe tools (test of the "tool" slot)
    player:addItemToInventory("Mortar", 1)
    player:addItemToInventory("Anvil", 1)
    player:addItemToInventory("Jeweler's kit", 1)

    -- Equip every slot
    player:equipItem("Knife", "lHand")
    player:equipItem("Axe", "rHand")
    player:equipItem("Leather cap", "head")
    player:equipItem("Iron Chestplate", "body")
    player:equipItem("Leather boots", "feet")
    player:equipItem("Emerald pendant", "accesory1")
    player:equipItem("Ruby necklace", "accesory2")

    -- Level 15 (6482 EXP) to be able to learn every skill, and plenty of mana to use them
    player:addExp(6482)
    player.maxMana = math.max(player.maxMana, 60)
    player.mana = player.maxMana
    player.skillPoints = 80   -- the 5 full trees (each tree costs 1+2+3+4+6 = 16)

    -- Minigame tests: 10 extra stat points, gold for bets and gems, lockpicks and craft materials
    player:plusPoints(10)
    player.gold = player.gold + 500
    player:addItemToInventory("Lockpick", 6)
    player:addItemToInventory("Sewing kit", 1)
    player:addItemToInventory("Iron ingot", 2)
    player:addItemToInventory("Glass jar", 2)
    player:addItemToInventory("Blue herb", 2)
    player:addItemToInventory("Glowfin", 2)
    player:addItemToInventory("Leather", 3)
    player:addItemToInventory("Linen", 1)
    player:addItemToInventory("Ruby", 1)

end

return C1Main
