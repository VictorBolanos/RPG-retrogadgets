-- C1Data.lua - Base de datos del cartucho 1: items, recetas, skills, enemigos y NPCs.
-- Al meter el cartucho, Cartridge:Load copia estas tablas en BD (Scripts/Data/BD.lua),
-- que es la que leen todos los scripts. En el codigo se usa siempre BD.xxx, no C1Data.
local C1Data = {}

-- ITEMS
C1Data.weapons = {
    {name = "Knife", type = "weapon", subType = "oneHanded", effectTags = {"1 DMG"}, price = 80, description = "A basic knife.", spr = {0, 0}},
    {name = "Katana", type = "weapon", subType = "oneHanded", effectTags = {"2 DMG"}, price = 100, description = "A basic katana.", spr = {1, 0}},
    {name = "Falchion", type = "weapon", subType = "oneHanded", effectTags = {"4 DMG"}, price = 120, description = "A basic falchion.", spr = {2, 0}},
    {name = "Sword", type = "weapon", subType = "oneHanded", effectTags = {"3 DMG"}, price = 100, description = "A basic sword.", spr = {3, 0}},
    {name = "Greatsword", type = "weapon", subType = "twoHanded", effectTags = {"5 DMG"}, price = 150, description = "A basic greatsword.", spr = {4, 0}},

    {name = "Hatchet", type = "weapon", subType = "oneHanded", effectTags = {"1 DMG"}, price = 80, description = "A basic hatchet.", spr = {5, 0}},
    {name = "Axe", type = "weapon", subType = "oneHanded", effectTags = {"4 DMG"}, price = 120, description = "A basic axe.", spr = {6, 0}},

    {name = "Flail", type = "weapon", subType = "oneHanded", effectTags = {"2 DMG"}, price = 100, description = "A basic flail.", spr = {7, 0}},
    {name = "Mace", type = "weapon", subType = "oneHanded", effectTags = {"3 DMG"}, price = 120, description = "A basic mace.", spr = {8, 0}},
    {name = "Hammer", type = "weapon", subType = "oneHanded", effectTags = {"4 DMG"}, price = 150, description = "A basic hammer.", spr = {9, 0}},
    {name = "Spear", type = "weapon", subType = "oneHanded", effectTags = {"2 DMG"}, price = 100, description = "A basic spear.", spr = {10, 0}},

    ----------------------------------------------------------------------------------------------------------------------------------------------------------

    {name = "Slingshot", type = "weapon", subType = "oneHanded", effectTags = {"1 DMG", "Ranged"}, price = 80, description = "A basic slingshot.", spr = {0, 1}},
    {name = "Bow", type = "weapon", subType = "oneHanded", effectTags = {"3 DMG", "Ranged"}, price = 100, description = "A basic bow.", spr = {1, 1}},
    {name = "Crossbow", type = "weapon", subType = "oneHanded", effectTags = {"4 DMG", "Ranged"}, price = 120, description = "A basic crossbow.", spr = {2, 1}},

    {name = "Rod", type = "weapon", subType = "oneHanded", effectTags = {"1 DMG", "1 INT"}, price = 120, description = "A basic rod.", spr = {3, 1}},
    -- Capitulo 3: recompensa de Dunstan (Blackiron)
    {name = "Pickaxe", type = "weapon", subType = "oneHanded", effectTags = {"5 DMG"}, price = 120, description = "Bites through anything.", spr = {11, 0}},
    -- Capitulo 4: lo vende la maestra Corra (Forge Row) o se fabrica con acero y engranajes
    {name = "Piston hammer", type = "weapon", subType = "twoHanded", effectTags = {"7 DMG"}, price = 180, description = "Steam does the swinging.", spr = {12, 0}},
    -- Capitulo 5 (Saltmere): el arpon de Brann y el sable del capitan Marrow (final en paz)
    {name = "Harpoon", type = "weapon", subType = "oneHanded", effectTags = {"5 DMG", "1 DEX"}, price = 160, description = "Barbed, for big fish.", spr = {13, 0}},
    {name = "Marrow's blade", type = "weapon", subType = "oneHanded", effectTags = {"6 DMG", "2 AGI"}, price = 0, description = "Salt never dulls it.", spr = {14, 0}},
}

C1Data.armor = {
    {name = "Leather cap", type = "armor", subType = "head", effectTags = {"1 DEF"}, price = 50, description = "A basic cap.", spr = {0, 2}},
    {name = "Leather coif", type = "armor", subType = "head", effectTags = {"2 DEF"}, price = 50, description = "A basic coif.", spr = {1, 2}},

    {name = "Skullcap", type = "armor", subType = "head", effectTags = {"3 DEF"}, price = 50, description = "A basic skullcap.", spr = {2, 2}},
    {name = "Iron helmet", type = "armor", subType = "head", effectTags = {"4 DEF"}, price = 50, description = "An iron helmet.", spr = {3, 2}},
    {name = "Steel helmet", type = "armor", subType = "head", effectTags = {"5 DEF"}, price = 50, description = "A steel helmet.", spr = {4, 2}},
    -- Capitulo 3: casco de minero con lampara (tag LIGHT: vence a la oscuridad de la fundicion)
    {name = "Miner's helm", type = "armor", subType = "head", effectTags = {"3 DEF", "LIGHT"}, price = 90, description = "A lamp on an iron cap.", spr = {5, 2}},

    ----------------------------------------------------------------------------------------------------------------------------------------------------------

    {name = "Linen shirt", type = "armor", subType = "body", effectTags = {"1 DEF"}, price = 50, description = "A basic shirt.", spr = {0, 3}},
    {name = "Leather shirt", type = "armor", subType = "body", effectTags = {"2 DEF"}, price = 50, description = "A basic shirt.", spr = {1, 3}},

    {name = "Spaulders", type = "armor", subType = "body", effectTags = {"3 DEF"}, price = 50, description = "A basic spaulder.", spr = {2, 3}},
    {name = "Iron Chestplate", type = "armor", subType = "body", effectTags = {"3 DEF"}, price = 100, description = "A basic chestplate.", spr = {3, 3}},
    {name = "Steel Chestplate", type = "armor", subType = "body", effectTags = {"4 DEF"}, price = 100, description = "A steel chestplate.", spr = {4, 3}},

    ----------------------------------------------------------------------------------------------------------------------------------------------------------

    {name = "Leather sandals", type = "armor", subType = "feet", effectTags = {"1 DEF"}, price = 30, description = "A pair of sandals.", spr = {0, 4}},
    {name = "Leather boots", type = "armor", subType = "feet", effectTags = {"1 DEF"}, price = 30, description = "A basic pair of boots.", spr = {1, 4}},
    {name = "Iron boots", type = "armor", subType = "feet", effectTags = {"2 DEF"}, price = 30, description = "A pair of iron boots.", spr = {2, 4}},
    {name = "Steel boots", type = "armor", subType = "feet", effectTags = {"3 DEF"}, price = 30, description = "A pair of steel boots.", spr = {3, 4}},

    {name = "Ruby pendant", type = "armor", subType = "accesory", effectTags = {"2 STR"}, price = 120, description = "A ruby pendant.", spr = {0, 5}},
    {name = "Emerald pendant", type = "armor", subType = "accesory", effectTags = {"2 AGI"}, price = 120, description = "An emerald pendant.", spr = {1, 5}},
    {name = "Sapphire pendant", type = "armor", subType = "accesory", effectTags = {"2 DEX"}, price = 120, description = "A sapphire pendant.", spr = {2, 5}},
    {name = "Amethyst pendant", type = "armor", subType = "accesory", effectTags = {"2 INT"}, price = 120, description = "An amethyst pendant.", spr = {3, 5}},
    {name = "Topaz pendant", type = "armor", subType = "accesory", effectTags = {"2 VIT"}, price = 120, description = "A topaz pendant.", spr = {4, 5}},

    {name = "Ruby necklace", type = "armor", subType = "accesory", effectTags = {"4 STR"}, price = 200, description = "A ruby necklace.", spr = {5, 5}},
    {name = "Emerald necklace", type = "armor", subType = "accesory", effectTags = {"4 AGI"}, price = 200, description = "An emerald necklace.", spr = {6, 5}},
    {name = "Sapphire necklace", type = "armor", subType = "accesory", effectTags = {"4 DEX"}, price = 200, description = "A sapphire necklace.", spr = {7, 5}},
    {name = "Amethyst necklace", type = "armor", subType = "accesory", effectTags = {"4 INT"}, price = 200, description = "An amethyst necklace.", spr = {8, 5}},
    {name = "Topaz necklace", type = "armor", subType = "accesory", effectTags = {"4 VIT"}, price = 200, description = "A topaz necklace.", spr = {9, 5}},
    -- Capítulo 2: regalo de Briar por volver a colgar las campanas del bosque
    {name = "Whisper bell", type = "armor", subType = "accesory", effectTags = {"3 MDEF", "2 VIT"}, price = 90, description = "The fog knows its sound.", spr = {10, 5}},
    -- Peligros de zona (Chapters.HAZARDS): el tag sin numero protege mientras se lleva puesto
    {name = "Fur cloak", type = "armor", subType = "accesory", effectTags = {"WARM", "1 DEF"}, price = 60, description = "Keeps the cold out.", spr = {11, 5}},
    {name = "Frost charm", type = "armor", subType = "accesory", effectTags = {"COOL", "1 MDEF"}, price = 60, description = "Cold to the touch, always.", spr = {12, 5}},
    {name = "Lantern", type = "armor", subType = "accesory", effectTags = {"LIGHT"}, price = 40, description = "Light for dark places.", spr = {13, 5}},
    {name = "Reed mask", type = "armor", subType = "accesory", effectTags = {"FILTER"}, price = 30, description = "Filters foul air.", spr = {14, 5}},
    -- Capitulo 3: la vende Maud (filtra el gas de la galeria)
    {name = "Respirator", type = "armor", subType = "accesory", effectTags = {"FILTER", "2 MDEF"}, price = 70, description = "Miners' gas filter.", spr = {15, 5}},
    -- Capitulo 4: solo en el final en paz con la Doliente
    {name = "Brass locket", type = "armor", subType = "accesory", effectTags = {"3 INT", "3 MDEF"}, price = 0, description = "It hums a lullaby.", spr = {16, 5}},
    -- Capitulo 4 (Gearford): careta de soldador (COOL, escoriales) y casaca del gremio
    {name = "Welder's mask", type = "armor", subType = "head", effectTags = {"3 DEF", "COOL"}, price = 80, description = "Dark glass, cool steel.", spr = {6, 2}},
    {name = "Guild coat", type = "armor", subType = "body", effectTags = {"4 DEF", "2 MDEF"}, price = 140, description = "Blue wool, brass buttons.", spr = {5, 3}},
    -- Capitulo 5 (Saltmere): la cota de Brann (encargo de los caparazones) y el catalejo del faro
    {name = "Crabshell mail", type = "armor", subType = "body", effectTags = {"5 DEF", "1 MDEF"}, price = 150, description = "Plates of salt crab.", spr = {6, 3}},
    {name = "Spyglass", type = "armor", subType = "accesory", effectTags = {"2 DEX", "1 INT"}, price = 80, description = "Sees ships, and lies.", spr = {18, 5}},
}

C1Data.consumables = {
    {name = "Health Potion", type = "consumable", subType = "potion", effectTags = {"50 HP"}, price = 25, description = "Restores health.", spr = {0, 6}},
    {name = "Mana Potion", type = "consumable", subType = "potion", effectTags = {"50 MANA"}, price = 30, description = "Restores mana.", spr = {1, 6}},
    {name = "Green Potion", type = "consumable", subType = "potion", effectTags = {"CLEANSE poison", "20 HP"}, price = 30, description = "An antidote.", spr = {2, 6}},
    {name = "Yellow Potion", type = "consumable", subType = "potion", effectTags = {"CLEANSE ALL", "10 HP"}, price = 50, description = "Cures all ailments.", spr = {3, 6}},
    {name = "Coffee", type = "consumable", subType = "food", effectTags = {"25 SLEEP"}, price = 10, description = "Keeps you awake.", spr = {4, 6}},

    {name = "Mushroom", type = "consumable", subType = "food", effectTags = {"1 HP", "2 HUNG"}, price = 10, description = "A brown mushroom.", spr = {5, 6}},
    {name = "Cherry", type = "consumable", subType = "food", effectTags = {"2 HP", "4 HUNG"}, price = 10, description = "A red cherry.", spr = {6, 6}},
    {name = "Carrot", type = "consumable", subType = "food", effectTags = {"3 HP", "6 HUNG"}, price = 10, description = "An orange carrot.", spr = {7, 6}},
    {name = "Apple", type = "consumable", subType = "food", effectTags = {"4 HP", "8 HUNG"}, price = 10, description = "A red apple.", spr = {8, 6}},
    {name = "Cheese", type = "consumable", subType = "food", effectTags = {"5 HP", "10 HUNG"}, price = 10, description = "A piece of cheese.", spr = {9, 6}},
    {name = "Bread", type = "consumable", subType = "food", effectTags = {"5 HP", "15 HUNG"}, price = 10, description = "A piece of bread.", spr = {10, 6}},
    {name = "Fish", type = "consumable", subType = "food", effectTags = {"5 HP", "15 HUNG"}, price = 10, description = "A piece of fish.", spr = {11, 6}},
    {name = "Sausage", type = "consumable", subType = "food", effectTags = {"10 HP", "25 HUNG"}, price = 10, description = "A piece of sausage.", spr = {12, 6}},
    {name = "Turkey", type = "consumable", subType = "food", effectTags = {"20 HP", "40 HUNG"}, price = 10, description = "A piece of turkey.", spr = {13, 6}},

    {name = "Cheese whipping", type = "consumable", subType = "food", effectTags = {"25 HP", "40 HUNG"}, price = 10, description = "A cheese whipping.", spr = {14, 6}},
    {name = "Sausage whipping", type = "consumable", subType = "food", effectTags = {"25 HP", "40 HUNG"}, price = 10, description = "A sausage whipping.", spr = {15, 6}},
    {name = "Vegetable soup", type = "consumable", subType = "food", effectTags = {"25 HP", "75 HUNG"}, price = 10, description = "A vegetable soup.", spr = {16, 6}},
    {name = "Meat soup", type = "consumable", subType = "food", effectTags = {"30 HP", "90 HUNG"}, price = 10, description = "A meat soup.", spr = {17, 6}},
    -- Capitulo 5: la vende Nessa en el Drowned Anchor
    {name = "Salted fish", type = "consumable", subType = "food", effectTags = {"8 HP", "20 HUNG"}, price = 10, description = "Keeps for a whole voyage.", spr = {18, 6}},
    -- Pesca (minijuego de los muelles de Saltmere)
    {name = "Eel", type = "consumable", subType = "food", effectTags = {"12 HP", "25 HUNG"}, price = 20, description = "Slippery. Good grilled.", spr = {19, 6}},
}

C1Data.misc = {
    {name = "Rock", type = "misc", subType = "", effectTags = {}, price = 1, description = "Just a rock.", spr = {0, 7}},
    {name = "Copper ore", type = "misc", subType = "", effectTags = {}, price = 15, description = "Smelt 2 into an ingot.", spr = {1, 7}},
    {name = "Iron ore", type = "misc", subType = "", effectTags = {}, price = 15, description = "Smelt 2 into an ingot.", spr = {2, 7}},
    {name = "Silver ore", type = "misc", subType = "", effectTags = {}, price = 25, description = "Smelt 2 into an ingot.", spr = {3, 7}},
    {name = "Gold ore", type = "misc", subType = "", effectTags = {}, price = 25, description = "Smelt 2 into an ingot.", spr = {4, 7}},

    {name = "Copper ingot", type = "misc", subType = "", effectTags = {}, price = 30, description = "A copper ingot.", spr = {5, 7}},
    {name = "Iron ingot", type = "misc", subType = "", effectTags = {}, price = 30, description = "Forge iron gear.", spr = {6, 7}},
    {name = "Steel ingot", type = "misc", subType = "", effectTags = {}, price = 50, description = "For steel armor.", spr = {7, 7}},
    {name = "Silver ingot", type = "misc", subType = "", effectTags = {}, price = 150, description = "For pendants and necklaces.", spr = {8, 7}},
    {name = "Gold ingot", type = "misc", subType = "", effectTags = {}, price = 200, description = "Pure gold. Sells well.", spr = {9, 7}},

    {name = "Ruby", type = "misc", subType = "", effectTags = {}, price = 50, description = "A red gem.", spr = {10, 7}},
    {name = "Emerald", type = "misc", subType = "", effectTags = {}, price = 50, description = "A green gem.", spr = {11, 7}},
    {name = "Sapphire", type = "misc", subType = "", effectTags = {}, price = 50, description = "A blue gem.", spr = {12, 7}},
    {name = "Amethyst", type = "misc", subType = "", effectTags = {}, price = 50, description = "A purple gem.", spr = {13, 7}},
    {name = "Topaz", type = "misc", subType = "", effectTags = {}, price = 50, description = "A yellow gem.", spr = {14, 7}},
    {name = "Diamond", type = "misc", subType = "", effectTags = {}, price = 300, description = "A clear gem.", spr = {15, 7}},
    
    {name = "Stick", type = "misc", subType = "", effectTags = {}, price = 1, description = "Bind 3 into wood.", spr = {16, 7}},
    {name = "Wood", type = "misc", subType = "", effectTags = {}, price = 10, description = "For hilts and handles.", spr = {17, 7}},

    {name = "Glass jar", type = "misc", subType = "", effectTags = {}, price = 10, description = "Holds potions and soups.", spr = {18, 7}},
    {name = "Red herb", type = "misc", subType = "", effectTags = {}, price = 5, description = "Brew a health potion.", spr = {19, 7}},
    {name = "Blue herb", type = "misc", subType = "", effectTags = {}, price = 5, description = "Brew a mana potion.", spr = {20, 7}},
    {name = "Green herb", type = "misc", subType = "", effectTags = {}, price = 5, description = "Brew an antidote.", spr = {21, 7}},
    {name = "Yellow herb", type = "misc", subType = "", effectTags = {}, price = 5, description = "Brew a cleanser.", spr = {22, 7}},
    {name = "Coffee bean", type = "misc", subType = "", effectTags = {}, price = 5, description = "Brew a coffee.", spr = {23, 7}},

    {name = "Leather", type = "misc", subType = "", effectTags = {}, price = 10, description = "For leather gear.", spr = {24, 7}},
    {name = "Linen", type = "misc", subType = "", effectTags = {}, price = 10, description = "For a linen shirt.", spr = {25, 7}},
    -- Capítulo 2: musgo de la ciénaga (encargo de Briar)
    {name = "Moonmoss", type = "misc", subType = "", effectTags = {}, price = 8, description = "Glows faintly. Briar wants it.", spr = {26, 7}},
    -- Capitulo 3: hierro negro de Ironhollow y el sello del caballero minero
    {name = "Blackiron ore", type = "misc", subType = "", effectTags = {}, price = 20, description = "Smelt 2 into an ingot.", spr = {27, 7}},
    {name = "Blackiron ingot", type = "misc", subType = "", effectTags = {}, price = 60, description = "Dense, dark, hard to work.", spr = {28, 7}},
    {name = "Harrow's seal", type = "misc", subType = "", effectTags = {}, price = 0, description = "An Order seal, still warm.", spr = {29, 7}},
    -- Capitulo 4 (Gearford)
    {name = "Brass gear", type = "misc", subType = "", effectTags = {}, price = 15, description = "Cogs for clocks.", spr = {30, 7}},
    {name = "Slag coal", type = "misc", subType = "", effectTags = {}, price = 10, description = "Burns hotter than coal.", spr = {31, 7}},
    {name = "Winding key", type = "misc", subType = "", effectTags = {}, price = 0, description = "Fits a clock. Or a heart.", spr = {17, 5}},
    -- Capitulo 5 (Saltmere)
    {name = "Crab shell", type = "misc", subType = "", effectTags = {}, price = 12, description = "Hard and salty. Brann wants it.", spr = {19, 5}},
    {name = "Lamp oil", type = "misc", subType = "", effectTags = {}, price = 15, description = "Feeds a lamp, or a lighthouse.", spr = {20, 5}},
    {name = "Tide bell", type = "misc", subType = "", effectTags = {}, price = 0, description = "It rings under water.", spr = {21, 5}},
    -- Pesca (minijuego de los muelles de Saltmere)
    {name = "Sea pearl", type = "misc", subType = "", effectTags = {}, price = 80, description = "A pearl. Worth good coin.", spr = {22, 5}},
    {name = "Old boot", type = "misc", subType = "", effectTags = {}, price = 1, description = "Someone lost it. Long ago.", spr = {23, 5}},
    {name = "Order seal", type = "misc", subType = "", effectTags = {}, price = 0, description = "An Order seal. Vell wants it.", spr = {29, 7}},
    -- Herramientas de receta (recipe.tool): no se gastan al usarlas
    {name = "Mortar", type = "misc", subType = "tool", effectTags = {}, price = 30, description = "Tool. Grind herbs for potions.", spr = {26, 5}},
    {name = "Cooking pot", type = "misc", subType = "tool", effectTags = {}, price = 40, description = "Tool. For hot meals.", spr = {27, 5}},
    {name = "Anvil", type = "misc", subType = "tool", effectTags = {}, price = 120, description = "Tool. Smelt and hammer metal.", spr = {28, 5}},
    {name = "Sewing kit", type = "misc", subType = "tool", effectTags = {}, price = 40, description = "Tool. Sew leather and cloth.", spr = {29, 5}},
    {name = "Jeweler's kit", type = "misc", subType = "tool", effectTags = {}, price = 100, description = "Tool. Set gems in silver.", spr = {30, 5}},

}

---------------------------------------------------------------------------

-- RECIPES

-- consumables
C1Data.cons_recipes = {
    -- health potion recipe
    {name = "Health Potion Recipe", ingredients = {"1 Glass jar", "1 Red herb"}, tool = "Mortar", type = "potion", description = "Recipe to create a health potion."},
    -- mana potion recipe
    {name = "Mana Potion Recipe", ingredients = {"1 Glass jar", "1 Blue herb"}, tool = "Mortar", type = "potion", description = "Recipe to create a mana potion."},
    -- green potion recipe
    {name = "Green Potion Recipe", ingredients = {"1 Glass jar", "1 Green herb"}, tool = "Mortar", type = "potion", description = "Recipe to create a green potion."},
    -- yellow potion recipe
    {name = "Yellow Potion Recipe", ingredients = {"1 Glass jar", "1 Yellow herb"}, tool = "Mortar", type = "potion", description = "Recipe to create a yellow potion."},
    -- coffee recipe
    {name = "Coffee Recipe", ingredients = {"1 Glass jar", "1 Coffee bean"}, tool = "Cooking pot", type = "potion", description = "Recipe to create a coffee."},
    -- Cheese whipping recipe
    {name = "Cheese whipping Recipe", ingredients = {"1 Bread", "1 Cheese"}, type = "potion", description = "Recipe to create a cheese whipping."},
    -- Sausage whipping recipe
    {name = "Sausage whipping Recipe", ingredients = {"1 Bread", "1 Sausage"}, type = "potion", description = "Recipe to create a sausage whipping."},
    -- Vegetable soup recipe
    {name = "Vegetable soup Recipe", ingredients = {"1 Glass jar", "1 Mushroom", "1 Carrot"}, tool = "Cooking pot", type = "potion", description = "Recipe to create a vegetable soup."},
    -- Meat soup recipe
    {name = "Meat soup Recipe", ingredients = {"1 Glass jar", "1 Carrot", "1 Turkey"}, tool = "Cooking pot", type = "potion", description = "Recipe to create a meat soup."},
}

-- weapons
C1Data.weapon_recipes = {
    -- sword recipe
    {name = "Knife Recipe", ingredients = {"1 Iron ingot", "1 Wood"}, tool = "Anvil", type = "weapon", description = "Recipe to create a knife."},
    -- axe recipe
    {name = "Katana Recipe", ingredients = {"2 Iron ingot", "1 Wood"}, tool = "Anvil", type = "weapon", description = "Recipe to create a katana."},
    -- pickaxe recipe
    {name = "Pickaxe Recipe", ingredients = {"2 Blackiron ingot", "1 Wood"}, tool = "Anvil", type = "weapon", description = "Recipe to create a pickaxe."},
    -- falchion recipe
    {name = "Falchion Recipe", ingredients = {"3 Iron ingot", "1 Wood"}, tool = "Anvil", type = "weapon", description = "Recipe to create a falchion."},
    -- Capitulo 4
    {name = "Piston hammer Recipe", ingredients = {"2 Steel ingot", "3 Brass gear"}, tool = "Anvil", type = "weapon", description = "Recipe to create a piston hammer."},
    -- Capitulo 5
    {name = "Harpoon Recipe", ingredients = {"1 Steel ingot", "2 Wood"}, tool = "Anvil", type = "weapon", description = "Recipe to create a harpoon."},
    -- sword recipe
    {name = "Sword Recipe", ingredients = {"4 Iron ingot", "1 Wood"}, tool = "Anvil", type = "weapon", description = "Recipe to create a sword."},
    -- greatsword recipe
    {name = "Greatsword Recipe", ingredients = {"5 Iron ingot", "1 Wood"}, tool = "Anvil", type = "weapon", description = "Recipe to create a greatsword."},

    -- hatchet recipe
    {name = "Hatchet Recipe", ingredients = {"1 Iron ingot", "2 Wood"}, tool = "Anvil", type = "weapon", description = "Recipe to create a hatchet."},
    -- axe recipe
    {name = "Axe Recipe", ingredients = {"2 Iron ingot", "2 Wood"}, tool = "Anvil", type = "weapon", description = "Recipe to create an axe."},
    
    -- flail recipe
    {name = "Flail Recipe", ingredients = {"3 Iron ingot", "2 Wood"}, tool = "Anvil", type = "weapon", description = "Recipe to create a flail."},
    -- mace recipe
    {name = "Mace Recipe", ingredients = {"4 Iron ingot", "2 Wood"}, tool = "Anvil", type = "weapon", description = "Recipe to create a mace."},
    -- hammer recipe
    {name = "Hammer Recipe", ingredients = {"5 Iron ingot", "2 Wood"}, tool = "Anvil", type = "weapon", description = "Recipe to create a hammer."},
    -- spear recipe
    {name = "Spear Recipe", ingredients = {"2 Iron ingot", "3 Wood"}, tool = "Anvil", type = "weapon", description = "Recipe to create a spear."},

}

-- armor 
C1Data.armor_recipes = {
    -- Leather cap recipe
    {name = "Leather cap Recipe", ingredients = {"1 Leather"}, tool = "Sewing kit", type = "armor", description = "Recipe to create a leather cap."},
    -- Leather coif recipe
    {name = "Leather coif Recipe", ingredients = {"2 Leather"}, tool = "Sewing kit", type = "armor", description = "Recipe to create a leather coif."},
    -- Skullcap recipe
    {name = "Skullcap Recipe", ingredients = {"1 Iron ingot"}, tool = "Anvil", type = "armor", description = "Recipe to create a skullcap."},
    -- Miner's helm recipe
    {name = "Miner's helm Recipe", ingredients = {"2 Blackiron ingot", "1 Leather"}, tool = "Anvil", type = "armor", description = "Recipe to create a miner's helm."},
    -- Capitulo 4
    {name = "Welder's mask Recipe", ingredients = {"1 Steel ingot", "1 Glass jar"}, tool = "Anvil", type = "armor", description = "Recipe to create a welder's mask."},
    {name = "Guild coat Recipe", ingredients = {"2 Leather", "2 Brass gear", "1 Linen"}, tool = "Sewing kit", type = "armor", description = "Recipe to create a guild coat."},
    -- Iron helmet recipe
    {name = "Iron helmet Recipe", ingredients = {"2 Iron ingot"}, tool = "Anvil", type = "armor", description = "Recipe to create an iron helmet."},
    -- Steel helmet recipe
    {name = "Steel helmet Recipe", ingredients = {"1 Steel ingot"}, tool = "Anvil", type = "armor", description = "Recipe to create a steel helmet."},

    -- Linen shirt recipe
    {name = "Linen shirt Recipe", ingredients = {"1 Linen"}, tool = "Sewing kit", type = "armor", description = "Recipe to create a linen shirt."},
    -- Leather shirt recipe
    {name = "Leather shirt Recipe", ingredients = {"3 Leather"}, tool = "Sewing kit", type = "armor", description = "Recipe to create a leather shirt."},
    -- Spaulders recipe
    {name = "Spaulders Recipe", ingredients = {"1 Iron ingot", "1 Leather"}, tool = "Anvil", type = "armor", description = "Recipe to create a spaulder."},
    -- Iron Chestplate recipe
    {name = "Iron Chestplate Recipe", ingredients = {"2 Iron ingot", "1 Leather"}, tool = "Anvil", type = "armor", description = "Recipe to create an iron chestplate."},
    -- Steel Chestplate recipe
    {name = "Steel Chestplate Recipe", ingredients = {"2 Steel ingot", "1 Leather"}, tool = "Anvil", type = "armor", description = "Recipe to create a steel chestplate."},

    -- Leather sandals recipe
    {name = "Leather sandals Recipe", ingredients = {"2 Leather"}, tool = "Sewing kit", type = "armor", description = "Recipe to create a pair of sandals."},
    -- Leather boots recipe
    {name = "Leather boots Recipe", ingredients = {"3 Leather"}, tool = "Sewing kit", type = "armor", description = "Recipe to create a pair of boots."},
    -- Iron boots recipe
    {name = "Iron boots Recipe", ingredients = {"1 Iron ingot", "1 Leather"}, tool = "Anvil", type = "armor", description = "Recipe to create a pair of iron boots."},
    -- Steel boots recipe
    {name = "Steel boots Recipe", ingredients = {"1 Steel ingot", "1 Leather"}, tool = "Anvil", type = "armor", description = "Recipe to create a pair of steel boots."},

    -- Ruby pendant recipe
    {name = "Ruby pendant Recipe", ingredients = {"1 Silver ingot", "1 Ruby"}, tool = "Jeweler's kit", type = "armor", description = "Recipe to create a ruby pendant."},
    -- Emerald pendant recipe
    {name = "Emerald pendant Recipe", ingredients = {"1 Silver ingot", "1 Emerald"}, tool = "Jeweler's kit", type = "armor", description = "Recipe to create an emerald pendant."},
    -- Sapphire pendant recipe
    {name = "Sapphire pendant Recipe", ingredients = {"1 Silver ingot", "1 Sapphire"}, tool = "Jeweler's kit", type = "armor", description = "Recipe to create a sapphire pendant."},
    -- Amethyst pendant recipe
    {name = "Amethyst pendant Recipe", ingredients = {"1 Silver ingot", "1 Amethyst"}, tool = "Jeweler's kit", type = "armor", description = "Recipe to create an amethyst pendant."},
    -- Topaz pendant recipe
    {name = "Topaz pendant Recipe", ingredients = {"1 Silver ingot", "1 Topaz"}, tool = "Jeweler's kit", type = "armor", description = "Recipe to create a topaz pendant."},

    -- Ruby necklace recipe
    {name = "Ruby necklace Recipe", ingredients = {"2 Silver ingot", "1 Ruby"}, tool = "Jeweler's kit", type = "armor", description = "Recipe to create a ruby necklace."},
    -- Emerald necklace recipe
    {name = "Emerald necklace Recipe", ingredients = {"2 Silver ingot", "1 Emerald"}, tool = "Jeweler's kit", type = "armor", description = "Recipe to create an emerald necklace."},
    -- Sapphire necklace recipe
    {name = "Sapphire necklace Recipe", ingredients = {"2 Silver ingot", "1 Sapphire"}, tool = "Jeweler's kit", type = "armor", description = "Recipe to create a sapphire necklace."},
    -- Amethyst necklace recipe
    {name = "Amethyst necklace Recipe", ingredients = {"2 Silver ingot", "1 Amethyst"}, tool = "Jeweler's kit", type = "armor", description = "Recipe to create an amethyst necklace."},
    -- Topaz necklace recipe
    {name = "Topaz necklace Recipe", ingredients = {"2 Silver ingot", "1 Topaz"}, tool = "Jeweler's kit", type = "armor", description = "Recipe to create a topaz necklace."},

}

-- misc: fundición (mineral -> lingote) y carpintería. Sin estas recetas los lingotes y la
-- madera que piden las armas y armaduras solo se conseguían comprándolos o como botín.
C1Data.misc_recipes = {
    {name = "Copper ingot Recipe", ingredients = {"2 Copper ore"}, tool = "Anvil", type = "misc", description = "Smelt copper ore into an ingot."},
    {name = "Iron ingot Recipe", ingredients = {"2 Iron ore"}, tool = "Anvil", type = "misc", description = "Smelt iron ore into an ingot."},
    {name = "Silver ingot Recipe", ingredients = {"2 Silver ore"}, tool = "Anvil", type = "misc", description = "Smelt silver ore into an ingot."},
    {name = "Gold ingot Recipe", ingredients = {"2 Gold ore"}, tool = "Anvil", type = "misc", description = "Smelt gold ore into an ingot."},
    {name = "Steel ingot Recipe", ingredients = {"1 Iron ingot", "1 Iron ore"}, tool = "Anvil", type = "misc", description = "Refine iron into steel."},
    {name = "Blackiron ingot Recipe", ingredients = {"2 Blackiron ore"}, tool = "Anvil", type = "misc", description = "Smelt blackiron ore into an ingot."},
    {name = "Wood Recipe", ingredients = {"3 Stick"}, type = "misc", description = "Bind sticks into a piece of wood."},
    {name = "Brass gear Recipe", ingredients = {"1 Copper ingot", "1 Iron ingot"}, tool = "Anvil", type = "misc", description = "Cast a brass gear."},
}

-- tool: herramienta que hay que llevar en el inventario para hacer la receta (no se gasta).
--   Mortar (pociones), Cooking pot (comida caliente), Anvil (lingotes y todo lo de metal),
--   Sewing kit (cuero y tela) y Jeweler's kit (colgantes y collares). Sin tool, a mano.

-- Todas las listas de recetas (las recorren Player:discoverRecipes y LoadGame)
C1Data.recipeLists = {C1Data.cons_recipes, C1Data.weapon_recipes, C1Data.armor_recipes, C1Data.misc_recipes}

---------------------------------------------------------------------------

-- TEXT

-- intro


-- dialogues


-- options


-- gameplay

---------------------------------------------------------------------------
-- SKILLS DATABASE

C1Data.skills = {
    -- ==================== ÁRBOL FÍSICO (Naranja) ====================
    -- target: nil = un enemigo (se elige), "all" = todos los enemigos vivos, "self" = el que la lanza
    -- debuffChance: % de aplicar applyDebuff a cada objetivo golpeado (100 si no se indica)
    -- skillCost: puntos de skill para aprenderla (sube con el nivel: 1, 2, 3, 4 y 5 la definitiva)
    -- vfx: efecto en pantalla (Img/Effects/vfxSprites.png): slash, smash, stab, fire, bolt, ice,
    --   fog (sobre el enemigo), aura y heal (propios, encima del HUD). vfxTint = {r,g,b} lo tiñe.
    --   Sin vfx se elige uno según target/damageType (Utils:SpawnSkillVfx).
    {
        id = 1,
        name = "Power Strike",
        tree = "physical",
        treeColumn = 0,
        gridRow = 0,
        spriteX = 0, 
        spriteY = 0,
        type = "active",
        vfx = "slash",
        manaCost = 4,
        description = "Powerful physical blow",
        requiredLevel = 1,
        skillCost = 1,
        requiredSkill = nil,
        damageMultiplier = 1.6,
        damageType = "physical"
    },
    
    {
        id = 2,
        name = "Brute Force",
        tree = "physical",
        treeColumn = 0,
        gridRow = 1,
        spriteX = 1, 
        spriteY = 0,
        type = "passive",
        manaCost = 0,
        description = "Permanent +3 ATK",
        requiredLevel = 2,
        skillCost = 2,
        requiredSkill = 1,
        statBonus = {attack = 3}
    },
    
    {
        id = 3,
        name = "Spinning Slash",
        tree = "physical",
        treeColumn = 0,
        gridRow = 2,
        spriteX = 2, 
        spriteY = 0,
        type = "active",
        vfx = "slash",
        manaCost = 8,
        description = "Hits all enemies, may cause bleeding",
        requiredLevel = 4,
        skillCost = 4,
        requiredSkill = 2,
        damageMultiplier = 1.2,
        damageType = "physical",
        target = "all",
        applyDebuff = "bleeding",
        debuffChance = 60
    },

    {
        id = 8,
        name = "Battle Cry",
        tree = "physical",
        treeColumn = 0,
        gridRow = 3,
        spriteX = 3,
        spriteY = 0,
        type = "active",
        vfx = "aura",
        vfxTint = {245, 125, 74},
        manaCost = 5,
        description = "Gain Strength for 3 turns",
        requiredLevel = 3,
        skillCost = 3,
        requiredSkill = 2,
        target = "self",
        applyBuff = "strength",
        buffDuration = 4    -- el turno en que se lanza ya descuenta 1: quedan 3 ataques con buff
    },
    
    -- ==================== MAGIC TREE (Cyan) ====================
    {
        id = 4,
        name = "Fireball",
        tree = "magic",
        treeColumn = 2,
        gridRow = 0,
        spriteX = 0, 
        spriteY = 2,
        type = "active",
        vfx = "fire",
        manaCost = 6,
        description = "Basic magic projectile",
        requiredLevel = 1,
        skillCost = 1,
        requiredSkill = nil,
        damageMultiplier = 1.5,
        damageType = "magical"
    },
    
    {
        id = 5,
        name = "Sharp Mind",
        tree = "magic",
        treeColumn = 2,
        gridRow = 1,
        spriteX = 1, 
        spriteY = 2,
        type = "passive",
        manaCost = 0,
        description = "Permanent +3 mATK",
        requiredLevel = 2,
        skillCost = 2,
        requiredSkill = 4,
        statBonus = {mAttack = 3}
    },
    
    {
        id = 6,
        name = "Lightning Bolt",
        tree = "magic",
        treeColumn = 2,
        gridRow = 2,
        spriteX = 2, 
        spriteY = 2,
        type = "active",
        vfx = "bolt",
        manaCost = 10,
        description = "Fast electric discharge",
        requiredLevel = 4,
        skillCost = 4,
        requiredSkill = 5,
        damageMultiplier = 1.8,
        damageType = "magical",
        applyDebuff = "paralyze"  -- antes "stun", que no existe
    },

    {
        id = 7,
        name = "Flame Wave",
        tree = "magic",
        treeColumn = 2,
        gridRow = 3,
        spriteX = 3,
        spriteY = 2,
        type = "active",
        vfx = "fire",
        manaCost = 12,
        description = "Burns all enemies, may set them on fire",
        requiredLevel = 4,
        skillCost = 4,
        requiredSkill = 5,
        damageMultiplier = 1.0,
        damageType = "magical",
        target = "all",
        applyDebuff = "burn",
        debuffChance = 50
    },
    -- ==================== ROGUE (Morado, columna 1) ====================
    -- bonusCrit: % de critico extra. stealGold: roba la mitad del oro del enemigo (1 vez)

    {
        id = 9,
        name = "Backstab",
        tree = "rogue",
        treeColumn = 1,
        gridRow = 0,
        spriteX = 0,
        spriteY = 1,
        type = "active",
        vfx = "stab",
        manaCost = 4,
        description = "Sneaky stab, high crit chance",
        requiredLevel = 1,
        skillCost = 1,
        requiredSkill = nil,
        damageMultiplier = 1.3,
        damageType = "physical",
        bonusCrit = 40
    },

    {
        id = 10,
        name = "Light Feet",
        tree = "rogue",
        treeColumn = 1,
        gridRow = 1,
        spriteX = 1,
        spriteY = 1,
        type = "passive",
        manaCost = 0,
        description = "Permanent +4 Dodge, +2 Speed",
        requiredLevel = 2,
        skillCost = 2,
        requiredSkill = 9,
        statBonus = {dodge = 4, speed = 2}
    },

    {
        id = 11,
        name = "Mug",
        tree = "rogue",
        treeColumn = 1,
        gridRow = 2,
        spriteX = 3,
        spriteY = 1,
        type = "active",
        vfx = "stab",
        vfxTint = {249, 194, 43},
        manaCost = 5,
        description = "Hit and steal gold from the enemy",
        requiredLevel = 4,
        skillCost = 4,
        requiredSkill = 10,
        damageMultiplier = 1.1,
        damageType = "physical",
        stealGold = true
    },

    {
        id = 12,
        name = "Venom Blade",
        tree = "rogue",
        treeColumn = 1,
        gridRow = 3,
        spriteX = 2,
        spriteY = 1,
        type = "active",
        vfx = "stab",
        vfxTint = {145, 219, 105},
        manaCost = 6,
        description = "Poisoned cut, always poisons",
        requiredLevel = 3,
        skillCost = 3,
        requiredSkill = 10,
        damageMultiplier = 1.0,
        damageType = "physical",
        applyDebuff = "poison"
    },

    -- ==================== CONTROL (Rosa, columna 3) ====================
    -- Sin damageMultiplier: tira el acierto y aplica solo el efecto. dispel: quita los buffs

    {
        id = 13,
        name = "Frost Bolt",
        tree = "control",
        treeColumn = 3,
        gridRow = 0,
        spriteX = 0,
        spriteY = 3,
        type = "active",
        vfx = "ice",
        manaCost = 5,
        description = "Icy bolt, may freeze the enemy",
        requiredLevel = 1,
        skillCost = 1,
        requiredSkill = nil,
        damageMultiplier = 1.0,
        damageType = "magical",
        applyDebuff = "freeze",
        debuffChance = 35
    },

    {
        id = 14,
        name = "Mana Flow",
        tree = "control",
        treeColumn = 3,
        gridRow = 1,
        spriteX = 1,
        spriteY = 3,
        type = "passive",
        manaCost = 0,
        description = "Permanent +2 mana regen",
        requiredLevel = 2,
        skillCost = 2,
        requiredSkill = 13,
        statBonus = {manaRegen = 2}
    },

    {
        id = 15,
        name = "Mind Fog",
        tree = "control",
        treeColumn = 3,
        gridRow = 2,
        spriteX = 2,
        spriteY = 3,
        type = "active",
        vfx = "fog",
        manaCost = 8,
        description = "Confuses all enemies, no damage",
        requiredLevel = 4,
        skillCost = 4,
        requiredSkill = 14,
        target = "all",
        applyDebuff = "confusion",
        debuffChance = 70
    },

    {
        id = 16,
        name = "Dispel",
        tree = "control",
        treeColumn = 3,
        gridRow = 3,
        spriteX = 3,
        spriteY = 3,
        type = "active",
        vfx = "fog",
        manaCost = 6,
        description = "Strips enemy buffs, may paralyze",
        requiredLevel = 3,
        skillCost = 3,
        requiredSkill = 14,
        dispel = true,
        applyDebuff = "paralyze",
        debuffChance = 40
    },

    -- ==================== SURVIVAL (Verde, columna 4) ====================
    -- healPercent: cura % de la vida maxima. cleanse: quita todos los debuffs.
    -- perk: efecto de pasiva programado a mano (Skill:HasPerk): "iron_gut", "forager"

    {
        id = 17,
        name = "First Aid",
        tree = "survival",
        treeColumn = 4,
        gridRow = 0,
        spriteX = 0,
        spriteY = 4,
        type = "active",
        vfx = "heal",
        manaCost = 5,
        description = "Heal 30% of your max HP",
        requiredLevel = 1,
        skillCost = 1,
        requiredSkill = nil,
        target = "self",
        healPercent = 30
    },

    {
        id = 18,
        name = "Iron Gut",
        tree = "survival",
        treeColumn = 4,
        gridRow = 1,
        spriteX = 1,
        spriteY = 4,
        type = "passive",
        manaCost = 0,
        description = "Hunger and sleep drop half as fast",
        requiredLevel = 2,
        skillCost = 2,
        requiredSkill = 17,
        perk = "iron_gut"
    },

    {
        id = 19,
        name = "Second Wind",
        tree = "survival",
        treeColumn = 4,
        gridRow = 2,
        spriteX = 2,
        spriteY = 4,
        type = "active",
        vfx = "aura",
        vfxTint = {145, 219, 105},
        manaCost = 8,
        description = "Cure all ailments and gain Regen",
        requiredLevel = 4,
        skillCost = 4,
        requiredSkill = 18,
        target = "self",
        cleanse = true,
        applyBuff = "regen",
        buffDuration = 4
    },

    {
        id = 20,
        name = "Forager",
        tree = "survival",
        treeColumn = 4,
        gridRow = 3,
        spriteX = 3,
        spriteY = 4,
        type = "passive",
        manaCost = 0,
        description = "Food and potions heal 50% more",
        requiredLevel = 3,
        skillCost = 3,
        requiredSkill = 18,
        perk = "forager"
    },

    -- ==================== DEFINITIVAS (fila 4, nivel 6) ====================
    -- Una por árbol; requieren la skill de la fila 2. debuffDuration: turnos del debuff

    {
        id = 21,
        name = "Titan Smash",
        tree = "physical",
        treeColumn = 0,
        gridRow = 4,
        spriteX = 4,
        spriteY = 0,
        type = "active",
        vfx = "smash",
        manaCost = 14,
        description = "Crushing blow x3, may paralyze",
        requiredLevel = 6,
        skillCost = 5,
        requiredSkill = 3,
        damageMultiplier = 3.0,
        damageType = "physical",
        applyDebuff = "paralyze",
        debuffChance = 60
    },

    {
        id = 22,
        name = "Assassinate",
        tree = "rogue",
        treeColumn = 1,
        gridRow = 4,
        spriteX = 4,
        spriteY = 1,
        type = "active",
        vfx = "stab",
        vfxTint = {232, 59, 59},
        manaCost = 12,
        description = "Deadly strike, always critical",
        requiredLevel = 6,
        skillCost = 5,
        requiredSkill = 11,
        damageMultiplier = 2.0,
        damageType = "physical",
        bonusCrit = 100
    },

    {
        id = 23,
        name = "Meteor",
        tree = "magic",
        treeColumn = 2,
        gridRow = 4,
        spriteX = 4,
        spriteY = 2,
        type = "active",
        vfx = "fire",
        manaCost = 18,
        description = "Burns and crushes all enemies",
        requiredLevel = 6,
        skillCost = 5,
        requiredSkill = 6,
        damageMultiplier = 2.0,
        damageType = "magical",
        target = "all",
        applyDebuff = "burn"
    },

    {
        id = 24,
        name = "Time Stop",
        tree = "control",
        treeColumn = 3,
        gridRow = 4,
        spriteX = 4,
        spriteY = 3,
        type = "active",
        vfx = "ice",
        manaCost = 14,
        description = "Freezes all enemies for 2 turns",
        requiredLevel = 6,
        skillCost = 5,
        requiredSkill = 15,
        target = "all",
        applyDebuff = "freeze",
        debuffDuration = 2
    },

    {
        id = 25,
        name = "Rebirth",
        tree = "survival",
        treeColumn = 4,
        gridRow = 4,
        spriteX = 4,
        spriteY = 4,
        type = "active",
        vfx = "aura",
        vfxTint = {249, 194, 43},
        manaCost = 16,
        description = "Full heal, cure all and gain Shield",
        requiredLevel = 6,
        skillCost = 5,
        requiredSkill = 19,
        target = "self",
        healPercent = 100,
        cleanse = true,
        applyBuff = "shield",
        buffDuration = 4
    }
}

---------------------------------------------------------------------------
-- ENEMIES DATABASE
-- Sprite: Img/Carts/Cart1/C1Enemies.png (16x16). spriteRow = fila; spriteCol = columna del frame 0 (por
-- defecto 0), el frame 1 va en spriteCol + 1. Ocupado: cols 0-1 (rata, murcielago, babosa,
-- cucaracha) y cols 2-3 (perro, esqueleto, -, arana). Libre: fila 2 cols 2+, y cols 4-15.
-- Campos opcionales:
--   tint = {r, g, b}      tinte del sprite (variantes de una especie en la misma fila)
--   attackName / magicName nombre del ataque físico / mágico en el log
--   onHit = {status, chance, duration}  estado que puede aplicar al golpear
--   itemDrops = {{name, chance}}       chance en %
--   immunity, initialBuffs (permanentes)
-- Sub-stats: attack = 2*STR, defense = floor(1.5*VIT + 0.5*STR). Ver rg-content.

C1Data.enemies = {
    -- ==================== CAPÍTULO 0 ====================
    {
        id = 1,
        name = "Weak rat",
        spriteRow = 0,
        level = 1,
        health = 12,
        maxHealth = 12,
        mana = 0,
        maxMana = 0,
        stats = {
            strength = 4,
            agility = 3,
            dexterity = 2,
            intelligence = 0,
            vitality = 1
        },
        expReward = 6,
        goldReward = 3,
        itemDrops = {
            {name = "Red herb", chance = 25},
            {name = "Leather", chance = 15}
        },
        aiPattern = "basic_physical",
        attackName = "Bite"
    },
    
    {
        id = 2,
        name = "Rat",
        spriteRow = 0,
        level = 2,
        health = 18,
        maxHealth = 18,
        mana = 0,
        maxMana = 0,
        stats = {
            strength = 5,
            agility = 4,
            dexterity = 3,
            intelligence = 0,
            vitality = 0
        },
        expReward = 8,
        goldReward = 5,
        itemDrops = {
            {name = "Red herb", chance = 30},
            {name = "Leather", chance = 25}
        },
        aiPattern = "balanced",
        attackName = "Bite"
    },
    
    {
        id = 3,
        name = "Alpha Rat",
        spriteRow = 0,
        tint = {255, 170, 150},          -- Pelaje rojizo: el jefe se distingue de las ratas normales
        level = 4,
        health = 40,
        maxHealth = 40,
        mana = 0,
        maxMana = 0,
        stats = {
            strength = 4,
            agility = 5,
            dexterity = 4,
            intelligence = 0,
            vitality = 2
        },
        expReward = 30,
        goldReward = 25,
        itemDrops = {
            {name = "Health Potion", chance = 50},
            {name = "Leather", chance = 50}
        },
        aiPattern = "smart_aggressive",
        attackName = "Claw",
        onHit = {status = "bleeding", chance = 30, duration = 2},
        immunity = {"poison"},
        initialBuffs = {"strength"}
    },

    {
        id = 4,
        name = "Sewer bat",
        spriteRow = 1,
        level = 1,
        health = 10,
        maxHealth = 10,
        mana = 0,
        maxMana = 0,
        stats = {
            strength = 4,
            agility = 8,
            dexterity = 6,
            intelligence = 0,
            vitality = 0
        },
        expReward = 7,
        goldReward = 4,
        itemDrops = {
            {name = "Leather", chance = 20}
        },
        aiPattern = "basic_physical",
        attackName = "Bite",
        onHit = {status = "bleeding", chance = 25, duration = 2}
    },

    {
        id = 5,
        name = "Green slime",
        spriteRow = 2,
        level = 2,
        health = 20,
        maxHealth = 20,
        mana = 0,
        maxMana = 0,
        stats = {
            strength = 4,
            agility = 1,
            dexterity = 2,
            intelligence = 2,
            vitality = 1
        },
        expReward = 10,
        goldReward = 6,
        itemDrops = {
            {name = "Glass jar", chance = 40},
            {name = "Green herb", chance = 30}
        },
        aiPattern = "basic_physical",
        attackName = "Slam",
        onHit = {status = "poison", chance = 30, duration = 2},
        immunity = {"poison"}
    },

    {
        id = 6,
        name = "Giant roach",
        spriteRow = 3,
        level = 3,
        health = 14,
        maxHealth = 14,
        mana = 0,
        maxMana = 0,
        stats = {
            strength = 5,
            agility = 5,
            dexterity = 3,
            intelligence = 0,
            vitality = 2
        },
        expReward = 12,
        goldReward = 8,
        itemDrops = {
            {name = "Rock", chance = 40},
            {name = "Iron ore", chance = 15}
        },
        aiPattern = "basic_physical",
        attackName = "Gnaw"
    },

    {
        id = 7,
        name = "Plague rat",
        spriteRow = 0,
        tint = {150, 255, 130},          -- Rata verdosa: variante venenosa
        level = 2,
        health = 14,
        maxHealth = 14,
        mana = 0,
        maxMana = 0,
        stats = {
            strength = 4,
            agility = 4,
            dexterity = 2,
            intelligence = 0,
            vitality = 1
        },
        expReward = 9,
        goldReward = 5,
        itemDrops = {
            {name = "Green herb", chance = 30},
            {name = "Red herb", chance = 20}
        },
        aiPattern = "balanced",
        attackName = "Bite",
        onHit = {status = "poison", chance = 20, duration = 2}
    },

    {
        id = 8,
        name = "Sewer spider",
        spriteRow = 3,
        spriteCol = 2,
        level = 2,
        health = 13,
        maxHealth = 13,
        mana = 0,
        maxMana = 0,
        stats = {
            strength = 4,
            agility = 7,
            dexterity = 5,
            intelligence = 0,
            vitality = 1
        },
        expReward = 9,
        goldReward = 4,
        itemDrops = {
            {name = "Linen", chance = 35},
            {name = "Green herb", chance = 20}
        },
        aiPattern = "basic_physical",
        attackName = "Sticky bite",
        onHit = {status = "paralyze", chance = 20, duration = 1}
    },

    -- ==================== CAPÍTULO 1 (listos para usar) ====================
    {
        id = 9,
        name = "Stray dog",
        spriteRow = 0,
        spriteCol = 2,
        level = 3,
        health = 20,
        maxHealth = 20,
        mana = 0,
        maxMana = 0,
        stats = {
            strength = 6,
            agility = 6,
            dexterity = 3,
            intelligence = 0,
            vitality = 2
        },
        expReward = 12,
        goldReward = 6,
        itemDrops = {
            {name = "Leather", chance = 40},
            {name = "Sausage", chance = 15}
        },
        aiPattern = "balanced",
        attackName = "Bite",
        onHit = {status = "bleeding", chance = 20, duration = 2}
    },

    {
        id = 10,
        name = "Rabid dog",
        spriteRow = 0,
        spriteCol = 2,
        tint = {190, 255, 160},          -- Pelo verdoso y espuma: variante enferma del perro
        level = 4,
        health = 22,
        maxHealth = 22,
        mana = 0,
        maxMana = 0,
        stats = {
            strength = 7,
            agility = 6,
            dexterity = 4,
            intelligence = 0,
            vitality = 2
        },
        expReward = 15,
        goldReward = 7,
        itemDrops = {
            {name = "Leather", chance = 40},
            {name = "Green herb", chance = 25}
        },
        aiPattern = "smart_aggressive",
        attackName = "Frenzied bite",
        onHit = {status = "confusion", chance = 20, duration = 2}
    },

    {
        id = 11,
        name = "Skeleton",
        spriteRow = 1,
        spriteCol = 2,
        level = 4,
        health = 26,
        maxHealth = 26,
        mana = 0,
        maxMana = 0,
        stats = {
            strength = 6,
            agility = 3,
            dexterity = 4,
            intelligence = 0,
            vitality = 3
        },
        expReward = 16,
        goldReward = 10,
        itemDrops = {
            {name = "Iron ore", chance = 35},
            {name = "Copper ore", chance = 25}
        },
        aiPattern = "basic_physical",
        attackName = "Rusty slash",
        immunity = {"bleeding", "poison"}   -- Sin sangre ni carne
    },

    {
        id = 12,
        name = "Bone knight",
        spriteRow = 1,
        spriteCol = 4,                   -- Sprite propio: esqueleto con yelmo, escudo y espada (jefe)
        level = 6,
        health = 55,
        maxHealth = 55,
        mana = 10,
        maxMana = 10,
        stats = {
            strength = 7,
            agility = 4,
            dexterity = 5,
            intelligence = 3,
            vitality = 4
        },
        expReward = 40,
        goldReward = 35,
        itemDrops = {
            {name = "Iron ingot", chance = 60},
            {name = "Silver ore", chance = 40}
        },
        aiPattern = "smart_aggressive",
        attackName = "Cleave",
        magicName = "Grave chill",
        onHit = {status = "freeze", chance = 15, duration = 1},
        immunity = {"bleeding", "poison"},
        initialBuffs = {"shield"}
    },

    {
        id = 13,
        name = "Grave rat",
        spriteRow = 0,
        spriteCol = 0,
        tint = {170, 170, 190},          -- Pelo gris de tierra de tumba
        level = 3,
        health = 14,
        maxHealth = 14,
        mana = 0,
        maxMana = 0,
        stats = {
            strength = 5,
            agility = 6,
            dexterity = 5,
            intelligence = 0,
            vitality = 1
        },
        expReward = 9,
        goldReward = 3,
        itemDrops = {
            {name = "Leather", chance = 20},
            {name = "Red herb", chance = 20}
        },
        aiPattern = "basic_physical",
        attackName = "Filthy bite",
        onHit = {status = "poison", chance = 20, duration = 2}
    },

    {
        id = 14,
        name = "Crypt bat",
        spriteRow = 1,
        spriteCol = 0,
        tint = {210, 210, 255},          -- Pálido, de no ver nunca el sol
        level = 4,
        health = 14,
        maxHealth = 14,
        mana = 0,
        maxMana = 0,
        stats = {
            strength = 5,
            agility = 9,
            dexterity = 7,
            intelligence = 0,
            vitality = 1
        },
        expReward = 11,
        goldReward = 5,
        itemDrops = {
            {name = "Leather", chance = 25}
        },
        aiPattern = "basic_physical",
        attackName = "Screech bite",
        onHit = {status = "bleeding", chance = 25, duration = 2}
    },

    {
        id = 15,
        name = "Tomb spider",
        spriteRow = 3,
        spriteCol = 2,
        tint = {255, 230, 190},          -- Color hueso
        level = 4,
        health = 18,
        maxHealth = 18,
        mana = 0,
        maxMana = 0,
        stats = {
            strength = 5,
            agility = 7,
            dexterity = 6,
            intelligence = 0,
            vitality = 2
        },
        expReward = 13,
        goldReward = 6,
        itemDrops = {
            {name = "Linen", chance = 35},
            {name = "Green herb", chance = 20}
        },
        aiPattern = "basic_physical",
        attackName = "Venom bite",
        onHit = {status = "poison", chance = 25, duration = 2}
    },

    {
        id = 16,
        name = "Skeleton guard",
        spriteRow = 1,
        spriteCol = 2,
        tint = {170, 200, 255},          -- Hueso azulado: guardia de la armería
        level = 5,
        health = 34,
        maxHealth = 34,
        mana = 0,
        maxMana = 0,
        stats = {
            strength = 7,
            agility = 3,
            dexterity = 5,
            intelligence = 0,
            vitality = 4
        },
        expReward = 22,
        goldReward = 14,
        itemDrops = {
            {name = "Iron ore", chance = 40},
            {name = "Copper ore", chance = 30}
        },
        aiPattern = "balanced",
        attackName = "Spear thrust",
        immunity = {"bleeding", "poison"}
    },

    {
        id = 17,
        name = "Bone knight",
        spriteRow = 1,
        spriteCol = 4,
        level = 6,
        health = 40,
        maxHealth = 40,
        mana = 10,
        maxMana = 10,
        stats = {
            strength = 6,
            agility = 4,
            dexterity = 5,
            intelligence = 3,
            vitality = 3
        },
        expReward = 45,
        goldReward = 35,
        itemDrops = {
            {name = "Iron ingot", chance = 60},
            {name = "Silver ore", chance = 40}
        },
        aiPattern = "smart_aggressive",
        attackName = "Cleave",
        magicName = "Grave chill",
        immunity = {"bleeding", "poison"}   -- Variante debilitada del jefe (el sello): sin escudo ni congelación
    },

    -- ==================== CAPÍTULO 2: WHISPERWOOD ====================
    -- Un paso por encima del capítulo 1 (jugador de nivel 6-8, ataque ~16, defensa ~11).

    {
        id = 18,
        name = "Mist wolf",
        spriteRow = 0,
        spriteCol = 6,                   -- Lobo de niebla (sprite propio)
        level = 6,
        health = 26,
        maxHealth = 26,
        mana = 0,
        maxMana = 0,
        stats = {
            strength = 8,
            agility = 9,
            dexterity = 7,
            intelligence = 0,
            vitality = 2
        },
        expReward = 18,
        goldReward = 0,
        itemDrops = {},
        aiPattern = "basic_physical",
        attackName = "Chill bite",
        onHit = {status = "freeze", chance = 10, duration = 1},
        immunity = {"bleeding", "poison"}   -- Es niebla: ni sangra ni se envenena
    },

    {
        id = 19,
        name = "Bog wisp",
        spriteRow = 1,
        spriteCol = 6,                   -- Fuego fatuo de la ciénaga (sprite propio)
        level = 6,
        health = 18,
        maxHealth = 18,
        mana = 20,
        maxMana = 20,
        stats = {
            strength = 2,
            agility = 11,
            dexterity = 7,
            intelligence = 8,
            vitality = 1
        },
        expReward = 16,
        goldReward = 0,
        itemDrops = {
            {name = "Blue herb", chance = 30}
        },
        aiPattern = "balanced",
        attackName = "Flicker",
        magicName = "Lure song",
        onHit = {status = "confusion", chance = 25, duration = 2},
        immunity = {"bleeding", "poison"}
    },

    {
        id = 20,
        name = "Unwound thief",
        spriteRow = 2,
        spriteCol = 6,                   -- Ladron con capucha y mascara de laton (sprite propio)
        level = 6,
        health = 28,
        maxHealth = 28,
        mana = 0,
        maxMana = 0,
        stats = {
            strength = 8,
            agility = 8,
            dexterity = 8,
            intelligence = 0,
            vitality = 3
        },
        expReward = 18,
        goldReward = 12,
        itemDrops = {
            {name = "Health Potion", chance = 15},
            {name = "Linen", chance = 30}
        },
        aiPattern = "basic_physical",
        attackName = "Dirty knife",
        onHit = {status = "bleeding", chance = 25, duration = 2}
    },

    {
        id = 21,
        name = "Unwound digger",
        spriteRow = 2,
        spriteCol = 6,                   -- Mismo sprite que el ladron, teñido de tierra
        tint = {214, 170, 120},
        level = 6,
        health = 32,
        maxHealth = 32,
        mana = 0,
        maxMana = 0,
        stats = {
            strength = 9,
            agility = 4,
            dexterity = 5,
            intelligence = 0,
            vitality = 4
        },
        expReward = 18,
        goldReward = 8,
        itemDrops = {
            {name = "Iron ore", chance = 35},
            {name = "Stick", chance = 40}
        },
        aiPattern = "basic_physical",
        attackName = "Shovel swing",
        onHit = {status = "paralyze", chance = 15, duration = 1}
    },

    {
        id = 22,
        name = "Sallow",
        spriteRow = 0,
        spriteCol = 8,                   -- Jefe del campamento: mascara de laton rota (sprite propio)
        level = 7,
        health = 52,
        maxHealth = 52,
        mana = 10,
        maxMana = 10,
        stats = {
            strength = 9,
            agility = 9,
            dexterity = 10,
            intelligence = 4,
            vitality = 4
        },
        expReward = 50,
        goldReward = 30,
        itemDrops = {
            {name = "Emerald", chance = 40},
            {name = "Health Potion", chance = 50}
        },
        aiPattern = "smart_aggressive",
        attackName = "Twin knives",
        magicName = "Smoke powder",
        onHit = {status = "bleeding", chance = 30, duration = 3},
        -- Habilidades de jefe (Enemy.lua): llama a otro Sin Cuerda una vez, avisa antes de la
        -- lluvia de cuchillos (defender la reduce a la mitad) y a media vida se vuelve mas rapido
        abilities = {
            summon = {id = 20, chance = 35, uses = 1, text = "Sallow whistles. Another mask steps out of the fog."},
            charge = {chance = 20, power = 1.7, name = "Knife storm", text = "Sallow crouches, knives fanned out..."},
            phase2 = {below = 0.5, buffs = {"haste"}, text = "Sallow's grin drops. Now he moves like smoke."}
        }
    },

    {
        id = 23,
        name = "Rotting oak",
        spriteRow = 0,
        spriteCol = 10,                  -- Jefe del capítulo 2: roble podrido con cara (sprite propio)
        level = 8,
        health = 70,
        maxHealth = 70,
        mana = 20,
        maxMana = 20,
        stats = {
            strength = 9,
            agility = 2,
            dexterity = 6,
            intelligence = 7,
            vitality = 4
        },
        expReward = 70,
        goldReward = 0,
        itemDrops = {
            {name = "Wood", chance = 100},
            {name = "Green herb", chance = 60}
        },
        aiPattern = "balanced",
        attackName = "Root lash",
        magicName = "Rot spores",
        onHit = {status = "poison", chance = 25, duration = 2},
        immunity = {"bleeding"},
        -- Jefe entero (pelea sin devolver el sello): golpe de raices avisado, se cura una vez
        -- bebiendo de la tierra y a media vida suelta un fuego fatuo de la podredumbre
        abilities = {
            heal = {below = 0.35, amount = 0.2, uses = 1, text = "The oak drinks from the rotten earth."},
            charge = {chance = 25, power = 1.8, name = "Crushing roots", text = "The roots coil under your feet..."},
            phase2 = {below = 0.5, summon = 19, text = "The bark splits. A pale light crawls out of the rot."}
        }
    },

    {
        id = 24,
        name = "Rotting oak",
        spriteRow = 0,
        spriteCol = 10,
        level = 8,
        health = 50,
        maxHealth = 50,
        mana = 10,
        maxMana = 10,
        stats = {
            strength = 8,
            agility = 2,
            dexterity = 5,
            intelligence = 5,
            vitality = 3
        },
        expReward = 60,
        goldReward = 0,
        itemDrops = {
            {name = "Wood", chance = 100},
            {name = "Green herb", chance = 60}
        },
        aiPattern = "balanced",
        attackName = "Root lash",
        magicName = "Rot spores",
        immunity = {"bleeding"},  -- Variante a medias (le devuelves el sello sin la campana): sin veneno
        -- Solo endurece la corteza (escudo) y avisa del golpe de raices, mas flojo
        abilities = {
            buff = {status = "shield", turns = 3, chance = 25},
            charge = {chance = 20, power = 1.6, name = "Crushing roots", text = "The roots coil under your feet..."}
        }
    },

    -- ==================== CAPÍTULO 3 ====================
    {
        id = 25,
        name = "Iron mole",
        spriteRow = 0,
        spriteCol = 12,                  -- Topo con placas de hierro en el lomo (sprite propio)
        level = 8,
        health = 34,
        maxHealth = 34,
        mana = 0,
        maxMana = 0,
        stats = {
            strength = 8,
            agility = 3,
            dexterity = 4,
            intelligence = 0,
            vitality = 6
        },
        expReward = 22,
        goldReward = 6,
        itemDrops = {
            {name = "Blackiron ore", chance = 40},
            {name = "Iron ore", chance = 35},
            {name = "Gold ore", chance = 20},
            {name = "Amethyst", chance = 12}
        },
        aiPattern = "basic_physical",
        attackName = "Rending claws",
        immunity = {"bleeding"}
    },

    {
        id = 26,
        name = "Gas crawler",
        spriteRow = 1,
        spriteCol = 12,                  -- Insecto de la galeria: le alimenta el gas (sprite propio)
        level = 8,
        health = 26,
        maxHealth = 26,
        mana = 0,
        maxMana = 0,
        stats = {
            strength = 6,
            agility = 7,
            dexterity = 6,
            intelligence = 0,
            vitality = 3
        },
        expReward = 20,
        goldReward = 4,
        itemDrops = {
            {name = "Green herb", chance = 35},
            {name = "Iron ore", chance = 25},
            {name = "Topaz", chance = 12}
        },
        aiPattern = "basic_physical",
        attackName = "Spore sting",
        onHit = {status = "poison", chance = 30, duration = 3},
        immunity = {"poison"}
    },

    {
        id = 27,
        name = "Foreman Grist",
        spriteRow = 2,
        spriteCol = 12,                  -- Capataz de los Sin Cuerda: casco amarillo y martillo (sprite propio)
        level = 10,
        health = 62,
        maxHealth = 62,
        mana = 10,
        maxMana = 10,
        stats = {
            strength = 11,
            agility = 5,
            dexterity = 7,
            intelligence = 3,
            vitality = 6
        },
        expReward = 60,
        goldReward = 45,
        itemDrops = {
            {name = "Health Potion", chance = 50},
            {name = "Iron ingot", chance = 60},
            {name = "Gold ore", chance = 50}
        },
        aiPattern = "smart_aggressive",
        attackName = "Quota hammer",
        magicName = "Slag splash",
        onHit = {status = "bleeding", chance = 20, duration = 2},
        -- Habilidades de jefe (Enemy.lua): grita a un cavador, golpe cargado con aviso y se
        -- enfurece a media vida
        abilities = {
            summon = {id = 21, chance = 30, uses = 1, text = "Grist bellows. A digger drops his shovel and charges."},
            charge = {chance = 25, power = 1.7, name = "Quota smash", text = "Grist lifts the hammer over his head..."},
            phase2 = {below = 0.5, buffs = {"strength"}, text = "'The key WILL be forged!' Grist roars."}
        }
    },

    {
        id = 28,
        name = "Sir Harrow",
        spriteRow = 0,
        spriteCol = 14,                  -- Jefe del capitulo 3: caballero minero de la Orden (sprite propio)
        level = 11,
        health = 90,
        maxHealth = 90,
        mana = 20,
        maxMana = 20,
        stats = {
            strength = 12,
            agility = 4,
            dexterity = 8,
            intelligence = 5,
            vitality = 8
        },
        expReward = 110,
        goldReward = 0,
        itemDrops = {
            {name = "Blackiron ingot", chance = 100},
            {name = "Health Potion", chance = 60},
            {name = "Diamond", chance = 100}
        },
        aiPattern = "balanced",
        attackName = "Roof-breaker",
        magicName = "Lamp flare",
        immunity = {"bleeding", "poison"},
        -- Jefe de dos fases: guarda con el escudo y se cura una vez; a media vida llama a su cuadrilla
        -- de topos y golpea con la fuerza del derrumbe
        abilities = {
            heal = {below = 0.35, amount = 0.2, uses = 1, text = "Harrow raises his lamp. The dust settles on his wounds."},
            charge = {chance = 25, power = 1.8, name = "Cave-in", text = "Harrow's pick rises. The ceiling groans..."},
            phase2 = {below = 0.5, summon = 25, buffs = {"strength"}, text = "'Twelve! Back to the face!' The tunnel shakes."}
        }
    },

    {
        id = 29,
        name = "Sir Harrow",
        spriteRow = 0,
        spriteCol = 14,
        level = 11,
        health = 60,
        maxHealth = 60,
        mana = 10,
        maxMana = 10,
        stats = {
            strength = 10,
            agility = 4,
            dexterity = 7,
            intelligence = 4,
            vitality = 6
        },
        expReward = 90,
        goldReward = 0,
        itemDrops = {
            {name = "Blackiron ingot", chance = 100},
            {name = "Health Potion", chance = 50}
        },
        aiPattern = "balanced",
        attackName = "Roof-breaker",
        magicName = "Lamp flare",
        immunity = {"bleeding", "poison"},
        -- Variante a medias (le das el sello sin conocer su historia): no entiende, pero duda
        abilities = {
            charge = {chance = 20, power = 1.6, name = "Cave-in", text = "Harrow's pick rises. The ceiling groans..."},
            phase2 = {below = 0.5, buffs = {"strength"}, text = "'Twelve... where is the twelfth?' he mutters, swinging wild."}
        }
    },
    {
        id = 30,
        name = "Brass hound",
        spriteRow = 0,
        spriteCol = 4,                 -- Perro autómata del gremio (sprite propio)
        level = 10,
        health = 38,
        maxHealth = 38,
        mana = 0,
        maxMana = 0,
        stats = {
            strength = 9,
            agility = 9,
            dexterity = 7,
            intelligence = 0,
            vitality = 5
        },
        expReward = 28,
        goldReward = 6,
        itemDrops = {
            {name = "Brass gear", chance = 35},
            {name = "Copper ore", chance = 20}
        },
        aiPattern = "basic_physical",
        attackName = "Brass bite",
        onHit = {status = "paralyze", chance = 20, duration = 2},
        immunity = {"bleeding", "poison"}
    },
    {
        id = 31,
        name = "Guild guard",
        spriteRow = 1,
        spriteCol = 8,                 -- Guardia del gremio (sprite propio)
        level = 10,
        health = 44,
        maxHealth = 44,
        mana = 0,
        maxMana = 0,
        stats = {
            strength = 9,
            agility = 5,
            dexterity = 7,
            intelligence = 2,
            vitality = 7
        },
        expReward = 30,
        goldReward = 12,
        itemDrops = {
            {name = "Health Potion", chance = 20},
            {name = "Iron ingot", chance = 25}
        },
        aiPattern = "basic_physical",
        attackName = "Halberd",
        -- Levanta el escudo de vez en cuando
        abilities = {
            buff = {status = "shield", turns = 3, chance = 30}
        }
    },
    {
        id = 32,
        name = "Guild sergeant",
        spriteRow = 1,
        spriteCol = 8,                 -- Mismo sprite que el guardia
        level = 11,
        health = 54,
        maxHealth = 54,
        mana = 0,
        maxMana = 0,
        stats = {
            strength = 11,
            agility = 5,
            dexterity = 8,
            intelligence = 3,
            vitality = 8
        },
        expReward = 38,
        goldReward = 18,
        itemDrops = {
            {name = "Steel ingot", chance = 40},
            {name = "Health Potion", chance = 25}
        },
        aiPattern = "smart_aggressive",
        tint = {255, 190, 160},          -- Casaca rojiza: el sargento se distingue del guardia
        attackName = "Halberd sweep",
        onHit = {status = "bleeding", chance = 20, duration = 2}
    },
    {
        id = 33,
        name = "Slag crawler",
        spriteRow = 1,
        spriteCol = 10,                -- Bicho de los escoriales (sprite propio)
        level = 10,
        health = 34,
        maxHealth = 34,
        mana = 0,
        maxMana = 0,
        stats = {
            strength = 9,
            agility = 6,
            dexterity = 6,
            intelligence = 0,
            vitality = 5
        },
        expReward = 26,
        goldReward = 5,
        itemDrops = {
            {name = "Slag coal", chance = 50},
            {name = "Iron ore", chance = 20}
        },
        aiPattern = "basic_physical",
        attackName = "Molten bite",
        onHit = {status = "burn", chance = 30, duration = 3},
        immunity = {"burn"}
    },
    {
        id = 34,
        name = "River leech",
        spriteRow = 2,
        spriteCol = 2,                 -- Sanguijuela de las esclusas (sprite propio)
        level = 10,
        health = 30,
        maxHealth = 30,
        mana = 0,
        maxMana = 0,
        stats = {
            strength = 8,
            agility = 7,
            dexterity = 7,
            intelligence = 0,
            vitality = 4
        },
        expReward = 24,
        goldReward = 3,
        itemDrops = {
            {name = "Red herb", chance = 30},
            {name = "Fish", chance = 25}
        },
        aiPattern = "basic_physical",
        attackName = "Leech bite",
        onHit = {status = "bleeding", chance = 35, duration = 3}
    },
    {
        id = 35,
        name = "Iron automaton",
        spriteRow = 2,
        spriteCol = 4,                 -- Autómata de fundición (sprite propio)
        level = 11,
        health = 50,
        maxHealth = 50,
        mana = 0,
        maxMana = 0,
        stats = {
            strength = 12,
            agility = 3,
            dexterity = 6,
            intelligence = 0,
            vitality = 9
        },
        expReward = 40,
        goldReward = 10,
        itemDrops = {
            {name = "Brass gear", chance = 70},
            {name = "Iron ingot", chance = 30}
        },
        aiPattern = "basic_physical",
        attackName = "Iron fist",
        immunity = {"bleeding", "poison"},
        abilities = {
            charge = {chance = 25, power = 1.7, name = "Piston punch", text = "The automaton's piston hisses back..."}
        }
    },
    {
        id = 36,
        name = "Warden Coyle",
        spriteRow = 1,
        spriteCol = 8,                 -- Alcaide del gremio (jefe intermedio)
        level = 12,
        health = 80,
        maxHealth = 80,
        mana = 10,
        maxMana = 10,
        stats = {
            strength = 12,
            agility = 6,
            dexterity = 9,
            intelligence = 4,
            vitality = 9
        },
        expReward = 90,
        goldReward = 60,
        itemDrops = {
            {name = "Health Potion", chance = 60},
            {name = "Steel ingot", chance = 50}
        },
        aiPattern = "smart_aggressive",
        tint = {255, 225, 120},          -- Galones dorados: el alcaide comparte sprite con el guardia
        attackName = "Warden's mace",
        -- Jefe intermedio: llama a sus guardias y se cura una vez
        abilities = {
            heal = {below = 0.4, amount = 0.25, uses = 1, text = "Coyle gulps a flask. 'The Guild pays for its own.'"},
            summon = {id = 31, chance = 35, uses = 2, text = "Coyle blows a whistle. A guard runs in."}
        }
    },
    {
        id = 37,
        name = "Brass Mourner",
        spriteRow = 2,
        spriteCol = 8,                 -- Jefe del capitulo 4: la Doliente de latón (sprite propio)
        level = 13,
        health = 110,
        maxHealth = 110,
        mana = 20,
        maxMana = 20,
        stats = {
            strength = 13,
            agility = 7,
            dexterity = 10,
            intelligence = 8,
            vitality = 9
        },
        expReward = 150,
        goldReward = 0,
        itemDrops = {
            {name = "Health Potion", chance = 60},
            {name = "Brass gear", chance = 100}
        },
        aiPattern = "balanced",
        attackName = "Cold hand",
        magicName = "Lullaby",
        immunity = {"bleeding", "poison"},
        -- Jefe del capitulo 4: golpe cargado con aviso; a media vida llama a los perros del taller
        abilities = {
            charge = {chance = 25, power = 1.8, name = "Toll of grief", text = "The Mourner's bell-head rings, louder, louder..."},
            phase2 = {below = 0.5, summon = 30, buffs = {"strength"}, text = "'Mother?' The Mourner's springs scream. Hounds wake."}
        }
    },
    {
        id = 38,
        name = "Brass Mourner",
        spriteRow = 2,
        spriteCol = 8,                 -- Misma Doliente, a medias
        level = 13,
        health = 75,
        maxHealth = 75,
        mana = 10,
        maxMana = 10,
        stats = {
            strength = 11,
            agility = 6,
            dexterity = 9,
            intelligence = 6,
            vitality = 7
        },
        expReward = 120,
        goldReward = 0,
        itemDrops = {
            {name = "Health Potion", chance = 50},
            {name = "Brass gear", chance = 100}
        },
        aiPattern = "balanced",
        attackName = "Cold hand",
        magicName = "Lullaby",
        immunity = {"bleeding", "poison"},
        -- Variante a medias (la llave la frena, pero no sabes que decirle)
        abilities = {
            charge = {chance = 20, power = 1.6, name = "Toll of grief", text = "The Mourner's bell-head rings, louder, louder..."},
            phase2 = {below = 0.5, buffs = {"strength"}, text = "The key turns in her back. She staggers, then swings."}
        }
    },

    -- Capitulo 5 (Saltmere)
    {
        id = 39,
        name = "Salt crab",
        spriteRow = 1,
        spriteCol = 14,              -- Cangrejo de las salinas (sprite propio)
        level = 12,
        health = 44,
        maxHealth = 44,
        mana = 0,
        maxMana = 0,
        stats = {
            strength = 11,
            agility = 5,
            dexterity = 7,
            intelligence = 0,
            vitality = 8
        },
        expReward = 30,
        goldReward = 4,
        itemDrops = {
            {name = "Crab shell", chance = 60},
            {name = "Fish", chance = 20}
        },
        aiPattern = "basic_physical",
        attackName = "Pincer",
        immunity = {"bleeding"},
        abilities = {
            buff = {status = "shield", turns = 2, chance = 25}
        }
    },
    {
        id = 40,
        name = "Smuggler",
        spriteRow = 2,
        spriteCol = 10,              -- Contrabandista del Grey Gull (sprite propio)
        level = 12,
        health = 46,
        maxHealth = 46,
        mana = 0,
        maxMana = 0,
        stats = {
            strength = 11,
            agility = 9,
            dexterity = 9,
            intelligence = 2,
            vitality = 6
        },
        expReward = 32,
        goldReward = 14,
        itemDrops = {
            {name = "Health Potion", chance = 25},
            {name = "Lamp oil", chance = 20}
        },
        aiPattern = "balanced",
        attackName = "Cutlass slash",
        onHit = {status = "bleeding", chance = 25, duration = 2}
    },
    {
        id = 41,
        name = "Cutthroat",
        spriteRow = 2,
        spriteCol = 10,              -- Mismo sprite que el contrabandista, tenido
        level = 13,
        health = 50,
        maxHealth = 50,
        mana = 0,
        maxMana = 0,
        stats = {
            strength = 12,
            agility = 11,
            dexterity = 10,
            intelligence = 2,
            vitality = 6
        },
        expReward = 38,
        goldReward = 18,
        itemDrops = {
            {name = "Green Potion", chance = 30},
            {name = "Health Potion", chance = 25}
        },
        aiPattern = "smart_aggressive",
        attackName = "Poisoned dirk",
        tint = {170, 200, 255},          -- Ropa azulada: el degollador comparte sprite con el contrabandista
        onHit = {status = "poison", chance = 30, duration = 3}
    },
    {
        id = 42,
        name = "Drowned sailor",
        spriteRow = 2,
        spriteCol = 14,              -- Marinero ahogado (sprite propio)
        level = 13,
        health = 52,
        maxHealth = 52,
        mana = 10,
        maxMana = 10,
        stats = {
            strength = 12,
            agility = 5,
            dexterity = 8,
            intelligence = 4,
            vitality = 9
        },
        expReward = 36,
        goldReward = 6,
        itemDrops = {
            {name = "Fish", chance = 30},
            {name = "Silver ore", chance = 20}
        },
        aiPattern = "basic_physical",
        attackName = "Brine grip",
        onHit = {status = "freeze", chance = 20, duration = 1},
        immunity = {"bleeding", "poison"}
    },
    {
        id = 43,
        name = "Bosun Krell",
        spriteRow = 2,
        spriteCol = 10,              -- Contramaestre (jefe intermedio, sprite del contrabandista)
        level = 13,
        health = 90,
        maxHealth = 90,
        mana = 10,
        maxMana = 10,
        stats = {
            strength = 13,
            agility = 8,
            dexterity = 10,
            intelligence = 3,
            vitality = 10
        },
        expReward = 100,
        goldReward = 70,
        itemDrops = {
            {name = "Health Potion", chance = 60},
            {name = "Steel ingot", chance = 40}
        },
        aiPattern = "smart_aggressive",
        attackName = "Boarding axe",
        tint = {255, 200, 140},          -- Curtido por el sol: comparte sprite con el contrabandista
        -- Jefe intermedio: llama a la tripulacion y se cura una vez
        abilities = {
            heal = {below = 0.4, amount = 0.25, uses = 1, text = "Krell swigs from a bottle. 'Rum heals all.'"},
            summon = {id = 40, chance = 30, uses = 2, text = "Krell bellows. A smuggler drops from the rigging."}
        }
    },
    {
        id = 44,
        name = "Salt wraith",
        spriteRow = 1,
        spriteCol = 6,               -- Espectro de sal (sprite del fuego fatuo, tenido)
        level = 13,
        health = 38,
        maxHealth = 38,
        mana = 30,
        maxMana = 30,
        stats = {
            strength = 6,
            agility = 10,
            dexterity = 9,
            intelligence = 12,
            vitality = 5
        },
        expReward = 34,
        goldReward = 0,
        itemDrops = {
            {name = "Mana Potion", chance = 30},
            {name = "Blue herb", chance = 30}
        },
        aiPattern = "balanced",
        attackName = "Salt touch",
        tint = {230, 240, 255},          -- Blanco salitre: comparte sprite con el fuego fatuo
        magicName = "Brine wail",
        onHit = {status = "confusion", chance = 25, duration = 2},
        immunity = {"bleeding", "poison"}
    },
    {
        id = 45,
        name = "Captain Marrow",
        spriteRow = 3,
        spriteCol = 4,               -- Jefe del capitulo 5: el capitan ahogado (sprite propio)
        level = 15,
        health = 140,
        maxHealth = 140,
        mana = 30,
        maxMana = 30,
        stats = {
            strength = 15,
            agility = 9,
            dexterity = 12,
            intelligence = 10,
            vitality = 11
        },
        expReward = 220,
        goldReward = 120,
        itemDrops = {
            {name = "Health Potion", chance = 60},
            {name = "Steel ingot", chance = 50}
        },
        aiPattern = "balanced",
        attackName = "Drowned cutlass",
        magicName = "Tidecall",
        onHit = {status = "freeze", chance = 20, duration = 1},
        immunity = {"bleeding", "poison", "freeze"},
        -- Jefe del capitulo 5: golpe cargado, llama a sus ahogados y a media vida se enfurece
        abilities = {
            charge = {chance = 25, power = 1.8, name = "Undertow", text = "Marrow raises his blade. The deck tilts, water rising..."},
            summon = {id = 42, chance = 25, uses = 2, text = "Marrow whistles. A drowned sailor climbs aboard."},
            phase2 = {below = 0.5, buffs = {"strength", "haste"}, text = "'I swore an oath to the Order!' Marrow's eyes flare green."}
        }
    },
    {
        id = 46,
        name = "Captain Marrow",
        spriteRow = 3,
        spriteCol = 4,               -- Mismo capitan, a medias (la campana lo frena)
        level = 15,
        health = 95,
        maxHealth = 95,
        mana = 20,
        maxMana = 20,
        stats = {
            strength = 13,
            agility = 8,
            dexterity = 10,
            intelligence = 8,
            vitality = 9
        },
        expReward = 170,
        goldReward = 90,
        itemDrops = {
            {name = "Health Potion", chance = 50},
            {name = "Steel ingot", chance = 40}
        },
        aiPattern = "balanced",
        attackName = "Drowned cutlass",
        magicName = "Tidecall",
        onHit = {status = "freeze", chance = 15, duration = 1},
        immunity = {"bleeding", "poison", "freeze"},
        -- Variante a medias (la campana le recuerda quien era, pero no sabes su historia)
        abilities = {
            charge = {chance = 20, power = 1.6, name = "Undertow", text = "Marrow raises his blade. The deck tilts, water rising..."},
            phase2 = {below = 0.5, buffs = {"strength"}, text = "The bell rings. Marrow staggers, then swings again."}
        }
    }
}

---------------------------------------------------------------------------
-- NPCs (comerciantes y personajes con retrato). El evento lleva npc = "id" para pintarlo
-- en video1, y los eventos "shop" llevan trader = "id" para abrir su tienda.
--   spriteCol/spriteRow: celda del frame 0 en Img/Carts/Cart1/C1Npcs.png (16x16); el frame 1
--     es spriteCol + 1, como los enemigos.
--   gold: oro inicial del comerciante (el actual se guarda en gameState.npcGold y en la
--     partida). Con él paga lo que le vende el jugador; no puede pagar más de lo que tiene.
--   sellRate: fracción del price de C1Data que paga por un ítem (mínimo 1; los de price 0 no
--     los compra). Nunca paga tanto como lo que él mismo cobra por ese ítem.
--   stock: lo que vende, sin límite de unidades, a su precio (no al price de C1Data).

-- Forja (eventos "forge" de Chapters): +1 a +3. Cada nivel da +1 DMG a un arma o +1 DEF a
-- una armadura (cabeza, cuerpo o pies). Cada pieza se forja con su material:
--   levels: unidades del material y oro de cada nivel
--   materials: item de cada material
--   items: material de cada pieza (las que no salen usan `default`)
C1Data.forge = {
    levels = {
        {count = 1, gold = 20},
        {count = 2, gold = 40},
        {count = 3, gold = 60},
    },
    materials = {
        iron = "Iron ingot", steel = "Steel ingot", leather = "Leather", cloth = "Linen", wood = "Wood",
    },
    default = "iron",
    items = {
        -- Acero
        ["Katana"] = "steel", ["Falchion"] = "steel", ["Greatsword"] = "steel", ["Piston hammer"] = "steel",
        ["Harpoon"] = "steel", ["Marrow's blade"] = "steel",
        ["Steel helmet"] = "steel", ["Steel Chestplate"] = "steel", ["Steel boots"] = "steel",
        -- Cuero
        ["Leather cap"] = "leather", ["Leather coif"] = "leather", ["Leather shirt"] = "leather",
        ["Leather sandals"] = "leather", ["Leather boots"] = "leather", ["Crabshell mail"] = "leather",
        -- Tela
        ["Linen shirt"] = "cloth", ["Guild coat"] = "cloth",
        -- Madera
        ["Slingshot"] = "wood", ["Bow"] = "wood", ["Crossbow"] = "wood", ["Rod"] = "wood",
        -- El resto (cuchillo, espada, hachas, mazas, lanza, pico, cascos y piezas de hierro): hierro
    },
}

C1Data.npcs = {
    scavenger = {
        name = "Scavenger",
        spriteCol = 0, spriteRow = 0,
        gold = 60,
        sellRate = 0.25,
        slots = 3,
        stock = {
            {item = "Health Potion", price = 15, weight = 20},
            {item = "Bread", price = 5, weight = 20},
            {item = "Katana", price = 40},
            {item = "Apple", price = 4},
            {item = "Cheese", price = 7},
            {item = "Lantern", price = 30, fixed = true},
            {item = "Mortar", price = 15, fixed = true},
            {item = "Cooking pot", price = 20, fixed = true},
            {item = "Sewing kit", price = 20, fixed = true}
        }
    },

    -- Chapter 1, mercado de la ciudad
    tinker = {
        name = "Tinker",
        spriteCol = 2, spriteRow = 0,
        gold = 120,
        sellRate = 0.35,
        slots = 4,
        stock = {
            {item = "Mana Potion", price = 25, weight = 15},
            {item = "Green Potion", price = 25},
            {item = "Glass jar", price = 6, fixed = true},
            {item = "Leather coif", price = 35},
            {item = "Leather boots", price = 22},
            {item = "Mace", price = 70},
            {item = "Coffee", price = 8},
            {item = "Mortar", price = 15, fixed = true},
            {item = "Sewing kit", price = 18, fixed = true},
            {item = "Anvil", price = 60, fixed = true},
            {item = "Jeweler's kit", price = 50, fixed = true}
        }
    },

    -- Chapter 2, la herbolaria del bosque (Whisperwood)
    briar = {
        name = "Briar",
        spriteCol = 4, spriteRow = 0,
        gold = 90,
        sellRate = 0.3,
        slots = 7,
        stock = {
            {item = "Red herb", price = 4},
            {item = "Blue herb", price = 4},
            {item = "Green herb", price = 4},
            {item = "Yellow herb", price = 6},
            {item = "Glass jar", price = 6, fixed = true},
            {item = "Green Potion", price = 22},
            {item = "Yellow Potion", price = 40},
            {item = "Mushroom", price = 5},
            {item = "Cherry", price = 4},
            {item = "Carrot", price = 4},
            {item = "Reed mask", price = 18, fixed = true},
            {item = "Mortar", price = 12, fixed = true},
            {item = "Cooking pot", price = 18, fixed = true},
            {item = "Leather", price = 12},
            {item = "Linen", price = 12},
            {item = "Wood", price = 8}
        }
    },

    -- Chapter 3, el campamento de los mineros (Ironhollow)
    maud = {
        name = "Maud",
        spriteCol = 6, spriteRow = 0,
        gold = 140,
        sellRate = 0.3,
        slots = 5,
        stock = {
            {item = "Health Potion", price = 18, weight = 20},
            {item = "Mana Potion", price = 26, weight = 15},
            {item = "Bread", price = 6, weight = 20},
            {item = "Respirator", price = 45, fixed = true},
            {item = "Lantern", price = 28, fixed = true},
            {item = "Iron ore", price = 12},
            {item = "Gold ore", price = 30},
            {item = "Anvil", price = 55, fixed = true},
            {item = "Cooking pot", price = 18, fixed = true},
            {item = "Iron ingot", price = 28},
            {item = "Leather", price = 12},
            {item = "Wood", price = 8}
        }
    },

    -- Chapter 3, el herrero viejo del campamento: solo forja (no comercia)
    dunstan = {
        name = "Dunstan",
        spriteCol = 8, spriteRow = 0,
        gold = 0,
        sellRate = 0,
        stock = {}
    },

    -- Chapter 4, el posadero de The Copper Kettle (Gearford)
    pell = {
        name = "Pell",
        spriteCol = 10, spriteRow = 0,
        gold = 160,
        sellRate = 0.3,
        slots = 6,
        stock = {
            {item = "Health Potion", price = 18, weight = 20},
            {item = "Mana Potion", price = 26, weight = 15},
            {item = "Bread", price = 6, weight = 20},
            {item = "Meat soup", price = 14},
            {item = "Apple", price = 4},
            {item = "Cheese", price = 7},
            {item = "Turkey", price = 16},
            {item = "Fur cloak", price = 50, fixed = true},
            {item = "Frost charm", price = 50, fixed = true},
            {item = "Coffee", price = 8},
            {item = "Cooking pot", price = 18, fixed = true},
            {item = "Sewing kit", price = 18, fixed = true},
            {item = "Leather", price = 12},
            {item = "Linen", price = 12}
        }
    },

    -- Chapter 4, la maestra herrera de Forge Row: forja y vende metal
    corra = {
        name = "Corra",
        spriteCol = 12, spriteRow = 0,
        gold = 200,
        sellRate = 0.35,
        slots = 5,
        stock = {
            {item = "Piston hammer", price = 220},
            {item = "Welder's mask", price = 70, fixed = true},
            {item = "Steel ingot", price = 55},
            {item = "Iron ingot", price = 25},
            {item = "Brass gear", price = 18, fixed = true},
            {item = "Ruby", price = 55},
            {item = "Sapphire", price = 55},
            {item = "Anvil", price = 50, fixed = true},
            {item = "Jeweler's kit", price = 45, fixed = true},
            {item = "Leather", price = 12},
            {item = "Wood", price = 8}
        }
    },

    -- Chapter 5, la posadera del Drowned Anchor (Saltmere): tienda y cama
    nessa = {
        name = "Nessa",
        spriteCol = 14, spriteRow = 0,
        gold = 180,
        sellRate = 0.3,
        slots = 6,
        stock = {
            {item = "Health Potion", price = 20, weight = 20},
            {item = "Mana Potion", price = 28, weight = 15},
            {item = "Bread", price = 6, weight = 20},
            {item = "Fish", price = 6},
            {item = "Salted fish", price = 9, weight = 15},
            {item = "Meat soup", price = 14},
            {item = "Coffee", price = 8},
            {item = "Green Potion", price = 25},
            {item = "Yellow Potion", price = 40},
            {item = "Lamp oil", price = 15, fixed = true},
            {item = "Lantern", price = 30, fixed = true},
            {item = "Fur cloak", price = 50, fixed = true},
            {item = "Frost charm", price = 50, fixed = true},
            {item = "Cooking pot", price = 18, fixed = true}
        }
    },

    -- Chapter 5, el carpintero de ribera y herrero del puerto: forja y vende metal
    brann = {
        name = "Brann",
        spriteCol = 0, spriteRow = 1,
        gold = 220,
        sellRate = 0.35,
        slots = 5,
        stock = {
            {item = "Harpoon", price = 190},
            {item = "Steel Chestplate", price = 150},
            {item = "Steel ingot", price = 55},
            {item = "Iron ingot", price = 25},
            {item = "Leather", price = 12},
            {item = "Wood", price = 8, weight = 15},
            {item = "Silver ingot", price = 140},
            {item = "Anvil", price = 50, fixed = true},
            {item = "Sewing kit", price = 18, fixed = true}
        }
    },

    -- Chapter 5, el viejo contrabandista del muelle (padre de Nessa y Tam): solo habla y rema
    hobb = {
        name = "Hobb",
        spriteCol = 2, spriteRow = 1,
        gold = 0,
        sellRate = 0,
        stock = {}
    }
}

---------------------------------------------------------------------------

return C1Data