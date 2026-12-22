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
        items = rom.User.SpriteSheets["Img/Carts/Cart1/C1Items.png"],
        skills = rom.User.SpriteSheets["Img/Carts/Cart1/C1Skills.png"],
        enemies = rom.User.SpriteSheets["Img/Carts/Cart1/C1Enemies.png"],
        npcs = rom.User.SpriteSheets["Img/Carts/Cart1/C1Npcs.png"],
        -- Backgrounds by phase.background (C1Chapters keys). Animated: list of frames
        -- {sheet, column}. The sheets are 256x64 (2 cells of 128x64): each C1*BG.png holds
        -- frames 0 and 1, and its C1*BG2.png frame 2 (cell 0; cell 1 is empty).
        backgrounds = (function()
            local function anim(a, b) return {{a, 0}, {a, 1}, {b, 0}} end
            return {
                sewersBG = anim(rom.User.SpriteSheets["Img/Carts/Cart1/C1SewersBG.png"], rom.User.SpriteSheets["Img/Carts/Cart1/C1SewersBG2.png"]),
                cityBG = anim(rom.User.SpriteSheets["Img/Carts/Cart1/C1CityBG.png"], rom.User.SpriteSheets["Img/Carts/Cart1/C1CityBG2.png"]),
                catacombsBG = anim(rom.User.SpriteSheets["Img/Carts/Cart1/C1CatacombsBG.png"], rom.User.SpriteSheets["Img/Carts/Cart1/C1CatacombsBG2.png"]),
                forestBG = anim(rom.User.SpriteSheets["Img/Carts/Cart1/C1ForestBG.png"], rom.User.SpriteSheets["Img/Carts/Cart1/C1ForestBG2.png"]),
                minesBG = anim(rom.User.SpriteSheets["Img/Carts/Cart1/C1MinesBG.png"], rom.User.SpriteSheets["Img/Carts/Cart1/C1MinesBG2.png"]),
                foundryBG = anim(rom.User.SpriteSheets["Img/Carts/Cart1/C1FoundryBG.png"], rom.User.SpriteSheets["Img/Carts/Cart1/C1FoundryBG2.png"]),
                harborBG = anim(rom.User.SpriteSheets["Img/Carts/Cart1/C1HarborBG.png"], rom.User.SpriteSheets["Img/Carts/Cart1/C1HarborBG2.png"])
            }
        end)(),
        defaultBackground = "sewersBG",
        -- Animated backgrounds: seconds per frame
        backgroundFrameTime = 0.25,
        -- Maps (128x64 cell, by map.sheet of C1Map) and map icons (8x8 cell)
        maps = {
            mapWorld = rom.User.SpriteSheets["Img/Carts/Cart1/C1MapWorld.png"],
            mapUnder = rom.User.SpriteSheets["Img/Carts/Cart1/C1MapUnder.png"],
            mapWild = rom.User.SpriteSheets["Img/Carts/Cart1/C1MapWild.png"],
            mapCity = rom.User.SpriteSheets["Img/Carts/Cart1/C1MapCity.png"]
        },
        mapIcons = rom.User.SpriteSheets["Img/Carts/Cart1/C1MapIcons.png"],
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
            bosses = {harrow = "C1MusHarrow.ogg", mourner = "C1MusHarrow.ogg", marrow = "C1MusHarrow.ogg"},  -- bosses with their own music (boss = "id")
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
                ship = "C1MusHeart.ogg"
            },
            backgrounds = {
                sewersBG = "C1MusSewers.ogg",
                cityBG = "C1MusTown.ogg",
                catacombsBG = "C1MusCrypt.ogg",
                forestBG = "C1MusForest.ogg",
                minesBG = "C1MusMines.ogg",
                foundryBG = "C1MusTown.ogg",
                harborBG = "C1MusTown.ogg"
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
        ["Topaz necklance"] = "Topaz necklace"
    },

    playerName = "SirBolas"
}

-- Starting player of a new game
function C1Main:NewPlayer(Player)
    --(chapter, subChapter, gold, name, level, exp, expToNextLevel, points, skillPoints, hunger, sleepyness, health, maxHealth, mana, maxMana, stats, equipment, inventory, skills, selectedSkills)
    -- stats: {str, agi, dex, int, vit}. 20 gold, 3 stat points, 5 skill points, 40 HP and 15 MP
    local player = Player:new(self.startChapter, 0, 20, self.playerName, 1, 0, 10, 3, 5, 50, 50, 40, 40, 15, 15, {5,3,3,3,5}, {}, {}, {}, {})

    -- Starting gear and supplies
    player:addItemToInventory("Knife", 1)
    player:equipItem("Knife", "rHand")
    player:addItemToInventory("Health Potion", 1)
    player:addItemToInventory("Bread", 1)
    player:updateSubStats()
    return player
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
    player:addItemToInventory("Sausage whipping", 2)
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

    -- Level 6 (113 EXP) to be able to learn every skill, and plenty of mana to use them
    player:addExp(113)
    player.maxMana = 30
    player.mana = 30
    player.skillPoints = 75   -- the 5 full trees (each tree costs 1+2+3+4+5 = 15)
end

return C1Main
