-- C1Map.lua - Mapas del cartucho 1 (tecla M). Los pinta Utils:PrintMap y los gestiona WorldMap.
-- Cada nodo es un lugar: su id es el que usan los capitulos (places / phase.place).
--   x, y: centro del icono en la pantalla de 128x64 (el arte de C1MapWorld/C1MapUnder cuenta con ellos)
--   icon: celda de C1MapIcons.png (0-31 fila 0, 32-63 fila 2); zoom: mapa que se abre con Z; secret: solo sale con reveal
--   fogRows: 8 filas de 16 celdas de 8x8; cada letra (a = nodo 1, b = nodo 2...) se despeja al visitar ese nodo
return {
    start = "world",
    maps = {
        world = {
            name = "Ashmoor Vale", sheet = "mapWorld", col = 0, fog = "cloud",
            path = {251, 185, 84},  -- color de los caminos
            nodes = {
                {id = "cogwick", x = 38, y = 34, icon = 0, name = "Cogwick", zoom = "town"},
                {id = "ironhollow", x = 15, y = 16, icon = 1, name = "Ironhollow Mines", zoom = "mines"},
                {id = "whisperwood", x = 17, y = 53, icon = 2, name = "Whisperwood", zoom = "wood"},
                {id = "gearford", x = 70, y = 36, icon = 3, name = "Gearford"},
                {id = "barrowfield", x = 94, y = 27, icon = 5, name = "Barrow Fields"},
                {id = "saltmere", x = 97, y = 52, icon = 4, name = "Saltmere"},
                {id = "lionsgate", x = 116, y = 13, icon = 6, name = "Lionsgate Keep", secret = true},
                {id = "clockspire", x = 62, y = 7, icon = 7, name = "The Clockspire", secret = true},
                {id = "north", x = 96, y = 7, icon = 23, name = "The Shattered North", zoom = "north", secret = true},
            },
            links = {{"cogwick", "ironhollow"}, {"cogwick", "whisperwood"}, {"cogwick", "gearford"}, {"gearford", "saltmere"}, {"gearford", "barrowfield"}, {"barrowfield", "lionsgate"}, {"lionsgate", "clockspire"}, {"ironhollow", "clockspire"}, {"whisperwood", "saltmere"}, {"lionsgate", "north"}, {"clockspire", "north"}},
            fogRows = {
                "bbbbbhhhhhiiiggg",
                "bbbbbhhhhhiiiggg",
                "bbbbaahhhdeeeggg",
                "bbbaaaadddeeeegg",
                "cccaaaadddeeeegg",
                "cccaaaadddffffff",
                "ccccaaadddffffff",
                "cccccaaddfffffff",
            },
        },
        town = {
            name = "Cogwick", sheet = "mapWorld", col = 1, fog = "cloud",
            parent = "world",
            path = {251, 185, 84},  -- color de los caminos
            nodes = {
                {id = "plaza", x = 64, y = 30, icon = 8, name = "Town square"},
                {id = "market", x = 36, y = 32, icon = 9, name = "Market"},
                {id = "tavern", x = 90, y = 22, icon = 10, name = "Rusty Cog tavern"},
                {id = "alleys", x = 30, y = 13, icon = 11, name = "Back alleys"},
                {id = "churchyard", x = 98, y = 46, icon = 12, name = "Churchyard"},
                {id = "under", x = 60, y = 50, icon = 13, name = "Underground", zoom = "under"},
            },
            links = {{"plaza", "market"}, {"plaza", "tavern"}, {"plaza", "alleys"}, {"plaza", "churchyard"}, {"plaza", "under"}, {"market", "alleys"}},
            fogRows = {
                "dddddddaaccccccc",
                "ddddddaaaccccccc",
                "dddddbaaaccccccc",
                "ddbbbbaaaaccccee",
                "bbbbbbaaaaceeeee",
                "bbbbbbffffeeeeee",
                "bbbbbfffffeeeeee",
                "bbbbffffffeeeeee",
            },
        },
        under = {
            name = "Under Cogwick", sheet = "mapUnder", col = 0, fog = "dark",
            parent = "town",
            path = {155, 171, 178},  -- color de los caminos
            nodes = {
                {id = "drain", x = 10, y = 11, icon = 14, name = "Waking drain"},
                {id = "storeroom", x = 12, y = 47, icon = 15, name = "Storeroom"},
                {id = "crack", x = 30, y = 24, icon = 16, name = "Broken tunnel"},
                {id = "camp", x = 45, y = 43, icon = 17, name = "Scavenger camp"},
                {id = "ratden", x = 60, y = 22, icon = 18, name = "Rat den"},
                {id = "tunnel", x = 77, y = 43, icon = 19, name = "Old tunnel"},
                {id = "catacombs", x = 94, y = 22, icon = 20, name = "Catacombs"},
                {id = "galleries", x = 104, y = 48, icon = 21, name = "Galleries"},
                {id = "tomb", x = 119, y = 30, icon = 22, name = "Aldric's tomb"},
            },
            links = {{"drain", "crack"}, {"drain", "storeroom"}, {"storeroom", "crack"}, {"crack", "camp"}, {"camp", "ratden"}, {"ratden", "tunnel"}, {"tunnel", "catacombs"}, {"catacombs", "galleries"}, {"galleries", "tomb"}},
            fogRows = {
                "aaaaceeeeeggggii",
                "aaaccceeeeggggii",
                "aacccceeeeggggii",
                "aacccceeefgggiii",
                "bbbcdddefffghiii",
                "bbbbddddfffhhhhi",
                "bbbbddddfffhhhhh",
                "bbbbddddfffhhhhh",
            },
        },
        north = {
            name = "The Shattered North", sheet = "mapUnder", col = 1, fog = "cloud",
            parent = "world",
            path = {245, 125, 74},  -- color de los caminos
            nodes = {
                {id = "frostpass", x = 8, y = 32, icon = 23, name = "Frostfang Pass"},
                {id = "rimecaves", x = 28, y = 12, icon = 24, name = "Rimeglass Caves"},
                {id = "mirrorlake", x = 30, y = 50, icon = 25, name = "Mirror Lake"},
                {id = "steamvents", x = 60, y = 32, icon = 26, name = "Steam Vents"},
                {id = "obsidian", x = 84, y = 12, icon = 27, name = "Obsidian Forge"},
                {id = "emberfields", x = 88, y = 50, icon = 28, name = "Ember Fields"},
                {id = "cinder", x = 114, y = 27, icon = 29, name = "Mount Cinder", secret = true},
            },
            links = {{"frostpass", "rimecaves"}, {"frostpass", "mirrorlake"}, {"rimecaves", "steamvents"}, {"mirrorlake", "steamvents"}, {"steamvents", "obsidian"}, {"steamvents", "emberfields"}, {"obsidian", "cinder"}, {"emberfields", "cinder"}},
            fogRows = {
                "bbbbbbbeeeeeeggg",
                "abbbbbddeeeeeggg",
                "aabbbbdddeeegggg",
                "aaabbdddddeegggg",
                "aaaccdddddffgggg",
                "aaccccdddffffggg",
                "acccccddffffffgg",
                "cccccccdfffffffg",
            },
        },
        wood = {
            name = "Whisperwood", sheet = "mapWild", col = 0, fog = "cloud",
            parent = "world",
            path = {230, 144, 78},  -- color de los caminos
            nodes = {
                {id = "woodedge", x = 112, y = 12, icon = 32, name = "Wood's edge"},
                {id = "woodhut", x = 110, y = 47, icon = 33, name = "Woodcutter's hut"},
                {id = "bellgrove", x = 78, y = 24, icon = 34, name = "Bell grove"},
                {id = "hermit", x = 80, y = 51, icon = 35, name = "Herbalist's glade"},
                {id = "mire", x = 47, y = 34, icon = 36, name = "The mire"},
                {id = "maskcamp", x = 24, y = 13, icon = 37, name = "Masked camp"},
                {id = "heartwood", x = 15, y = 48, icon = 38, name = "The heartwood"},
            },
            links = {{"woodedge", "woodhut"}, {"woodedge", "bellgrove"}, {"bellgrove", "hermit"}, {"bellgrove", "mire"}, {"mire", "maskcamp"}, {"maskcamp", "heartwood"}},
            fogRows = {
                "fffffffccccaaaaa",
                "ffffffecccccaaaa",
                "fffffeecccccaaaa",
                "gfffeeeeccccaaaa",
                "ggggeeeeccccbbbb",
                "ggggeeeeddddbbbb",
                "ggggeeedddddbbbb",
                "gggggeedddddbbbb",
            },
        },
        mines = {
            name = "Ironhollow Mines", sheet = "mapWild", col = 1, fog = "cloud",
            parent = "world",
            path = {251, 185, 84},  -- color de los caminos
            nodes = {
                {id = "gate", x = 112, y = 52, icon = 39, name = "Mine gate"},
                {id = "hollow", x = 92, y = 32, icon = 34, name = "Miners' camp"},
                {id = "gasgallery", x = 66, y = 14, icon = 40, name = "Gas gallery"},
                {id = "shaft", x = 66, y = 50, icon = 42, name = "The old shaft"},
                {id = "rubble", x = 40, y = 36, icon = 43, name = "Rubble hall"},
                {id = "smelter", x = 38, y = 10, icon = 41, name = "The smelter"},
                {id = "lair", x = 12, y = 44, icon = 44, name = "The deep lair"},
            },
            links = {{"gate", "hollow"}, {"hollow", "gasgallery"}, {"hollow", "shaft"}, {"gasgallery", "smelter"}, {"shaft", "rubble"}, {"rubble", "smelter"}, {"rubble", "lair"}},
            fogRows = {
                "fffffffcccccbbbb",
                "gfffffcccccbbbbb",
                "ggffffccccbbbbba",
                "gggeeeeccbbbbbaa",
                "gggeeeeddbbbbaaa",
                "gggeeeedddbbaaaa",
                "ggggeedddddaaaaa",
                "ggggeddddddaaaaa",
            },
        },
    },
}
