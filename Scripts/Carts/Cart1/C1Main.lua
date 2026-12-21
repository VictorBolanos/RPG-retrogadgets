-- C1Main.lua - Manifiesto del cartucho 1. Cartridge.lua lo carga al detectar el cartucho.
-- Junta todo lo que es propio de esta historia: datos (C1Data), capitulos (C1Chapters),
-- hojas de sprites (Img/Carts/Cart1 e Img/Titles), el jugador inicial y el equipo de prueba.
local rom = gdt.ROM

local C1Main = {
    id = 1,
    name = "Cartridge 1",

    data = require("/Scripts/Carts/Cart1/C1Data.lua"),
    chapters = require("/Scripts/Carts/Cart1/C1Chapters.lua"),
    -- Traducciones de los textos del cartucho (clave: el texto en ingles)
    lang = require("/Scripts/Carts/Cart1/C1Lang.lua"),
    -- Mapas del mundo, la ciudad, el subsuelo, el norte, el bosque, las minas, Gearford y Saltmere (tecla M)
    map = require("/Scripts/Carts/Cart1/C1Map.lua"),
    startChapter = 0,
    startEvent = 0,

    sheets = {
        items = rom.User.SpriteSheets["Img/Carts/Cart1/C1Items.png"],
        skills = rom.User.SpriteSheets["Img/Carts/Cart1/C1Skills.png"],
        enemies = rom.User.SpriteSheets["Img/Carts/Cart1/C1Enemies.png"],
        npcs = rom.User.SpriteSheets["Img/Carts/Cart1/C1Npcs.png"],
        -- Fondos por phase.background (claves de C1Chapters). Animados: lista de fotogramas
        -- {hoja, columna}. Las hojas son de 256x64 (2 celdas de 128x64): cada C1*BG.png lleva
        -- los fotogramas 0 y 1, y su C1*BG2.png el fotograma 2 (celda 0; la celda 1 va vacia).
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
        -- Fondos animados: segundos por fotograma
        backgroundFrameTime = 0.25,
        -- Mapas (celda 128x64, por map.sheet de C1Map) e iconos del mapa (celda 8x8)
        maps = {
            mapWorld = rom.User.SpriteSheets["Img/Carts/Cart1/C1MapWorld.png"],
            mapUnder = rom.User.SpriteSheets["Img/Carts/Cart1/C1MapUnder.png"],
            mapWild = rom.User.SpriteSheets["Img/Carts/Cart1/C1MapWild.png"],
            mapCity = rom.User.SpriteSheets["Img/Carts/Cart1/C1MapCity.png"]
        },
        mapIcons = rom.User.SpriteSheets["Img/Carts/Cart1/C1MapIcons.png"],
        -- Imagen de titulo (64x64, celda 0,0); es la misma que la pegatina del cartucho
        title = rom.User.SpriteSheets["Img/Titles/C1Title.png"]
    },

    -- Musica (Scripts/Core/Sound.lua). Los samples se importan en el juego (tools/build_audio.py).
    -- Por situacion; fuera de ellas, la del lugar del mapa (places), la del fondo de la fase
    -- (backgrounds) o la de por defecto.
    sound = {
        music = {
            title = "C1MusTitle.ogg",
            battle = "C1MusBattle.ogg",
            boss = "C1MusBoss.ogg",       -- combates con boss = true
            bosses = {harrow = "C1MusHarrow.ogg", mourner = "C1MusHarrow.ogg", marrow = "C1MusHarrow.ogg"},  -- jefes con musica propia (boss = "id")
            shop = "C1MusShop.ogg",
            gameover = "C1MusGameOver.ogg",
            places = {
                tavern = "C1MusTavern.ogg",
                -- Whisperwood (capitulo 2)
                hermit = "C1MusHermit.ogg",
                mire = "C1MusMire.ogg",
                maskcamp = "C1MusCamp.ogg",
                heartwood = "C1MusHeart.ogg",
                -- Ironhollow (capitulo 3)
                gasgallery = "C1MusGas.ogg",
                smelter = "C1MusSmelter.ogg",
                -- Gearford (capitulo 4)
                kettle = "C1MusTavern.ogg",
                clocktower = "C1MusCamp.ogg",
                slagpits = "C1MusSmelter.ogg",
                sluice = "C1MusSewers.ogg",
                guildhall = "C1MusCrypt.ogg",
                workshop = "C1MusHeart.ogg",
                -- Saltmere (capitulo 5)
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

    -- Nombres de items corregidos (erratas): los guardados antiguos se traducen al cargar.
    -- Las recetas se llaman "<item> Recipe", asi que se traducen con el mismo mapa.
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

-- Jugador inicial de una partida nueva
function C1Main:NewPlayer(Player)
    --(chapter, subChapter, gold, name, level, exp, expToNextLevel, points, skillPoints, hunger, sleepyness, health, maxHealth, mana, maxMana, stats, equipment, inventory, skills, selectedSkills)
    -- stats: {str, agi, dex, int, vit}. 20 de oro, 3 puntos de stat, 5 de skill, 40 HP y 15 MP
    local player = Player:new(self.startChapter, 0, 20, self.playerName, 1, 0, 10, 3, 5, 50, 50, 40, 40, 15, 15, {5,3,3,3,5}, {}, {}, {}, {})

    -- Equipo y provisiones iniciales
    player:addItemToInventory("Knife", 1)
    player:equipItem("Knife", "rHand")
    player:addItemToInventory("Health Potion", 1)
    player:addItemToInventory("Bread", 1)
    player:updateSubStats()
    return player
end

-- Solo con DEBUG (GameController): equipo e items de prueba sobre el jugador ya creado
function C1Main:Testing(player)
    player:addItemToInventory("Knife", 1)
    player:addItemToInventory("Axe", 1)
    player:addItemToInventory("Greatsword", 1)   -- prueba de arma a dos manos

    player:addItemToInventory("Leather cap", 1)
    player:addItemToInventory("Leather shirt", 1)
    player:addItemToInventory("Leather boots", 1)

    player:addItemToInventory("Health Potion", 1)
    player:addItemToInventory("Mana Potion", 2)   -- prueba bug #6
    player:addItemToInventory("Mushroom", 2)      -- prueba bug #5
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

    -- Herramientas de las recetas (prueba del hueco "tool")
    player:addItemToInventory("Mortar", 1)
    player:addItemToInventory("Anvil", 1)
    player:addItemToInventory("Jeweler's kit", 1)

    -- Equipar todos los huecos
    player:equipItem("Knife", "lHand")
    player:equipItem("Axe", "rHand")
    player:equipItem("Leather cap", "head")
    player:equipItem("Iron Chestplate", "body")
    player:equipItem("Leather boots", "feet")
    player:equipItem("Emerald pendant", "accesory1")
    player:equipItem("Ruby necklace", "accesory2")

    -- Nivel 6 (113 EXP) para poder aprender todas las skills, y mana de sobra para usarlas
    player:addExp(113)
    player.maxMana = 30
    player.mana = 30
    player.skillPoints = 75   -- los 5 arboles completos (cada arbol cuesta 1+2+3+4+5 = 15)
end

return C1Main
