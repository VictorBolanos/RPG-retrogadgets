-- C1Data.lua - Cartridge 1 database: items, recipes, skills, enemies and NPCs.
-- On inserting the cartridge, Cartridge:Load copies these tables into BD (Scripts/Data/BD.lua),
-- which is what every script reads. The code always uses BD.xxx, never C1Data.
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
    -- Chapter 3: Dunstan's reward (Blackiron)
    {name = "Pickaxe", type = "weapon", subType = "oneHanded", effectTags = {"5 DMG"}, price = 120, description = "Bites through anything.", spr = {11, 0}},
    -- Chapter 4: sold by master Corra (Forge Row) or crafted with steel and gears
    {name = "Piston hammer", type = "weapon", subType = "twoHanded", effectTags = {"7 DMG"}, price = 180, description = "Steam does the swinging.", spr = {12, 0}},
    -- Chapter 5 (Saltmere): Brann's harpoon and captain Marrow's sabre (peaceful ending)
    {name = "Harpoon", type = "weapon", subType = "oneHanded", effectTags = {"5 DMG", "1 DEX"}, price = 160, description = "Barbed, for big fish.", spr = {13, 0}},
    {name = "Marrow's blade", type = "weapon", subType = "oneHanded", effectTags = {"6 DMG", "2 AGI"}, price = 0, description = "Salt never dulls it.", spr = {14, 0}},
    -- Chapter 6 (Barrow Fields): Hale's bog-iron blade (quest) and the Order's longsword (recipe)
    {name = "Wightbane", type = "weapon", subType = "oneHanded", effectTags = {"6 DMG", "2 STR"}, price = 0, description = "Bog iron. Bites the dead.", spr = {15, 0}},
    {name = "Order longsword", type = "weapon", subType = "twoHanded", effectTags = {"8 DMG", "1 DEF"}, price = 240, description = "A knight's blade, lion hilt.", spr = {16, 0}},
    -- Chapter 7 (Lionsgate Keep): the Bronze Lion's fang (peaceful ending) and the keep halberd
    {name = "Lion's fang", type = "weapon", subType = "oneHanded", effectTags = {"7 DMG", "1 STR", "1 AGI"}, price = 0, description = "A bronze fang made blade.", spr = {17, 0}},
    {name = "Keep halberd", type = "weapon", subType = "twoHanded", effectTags = {"9 DMG"}, price = 260, description = "Axe, spike and hook.", spr = {18, 0}},
    -- Elemental weapons: "N% status" = chance of inflicting it on each basic attack (CombatSystem:WeaponOnHit)
    {name = "Viper knife", type = "weapon", subType = "oneHanded", effectTags = {"3 DMG", "1 DEX", "20% poison"}, price = 130, description = "Its groove holds venom.", spr = {22, 0}},
    {name = "Ember sword", type = "weapon", subType = "oneHanded", effectTags = {"6 DMG", "15% burn"}, price = 230, description = "Warm to the touch, always.", spr = {21, 0}},
    {name = "Barbed spear", type = "weapon", subType = "oneHanded", effectTags = {"6 DMG", "1 DEX", "20% bleeding"}, price = 210, description = "Hooks that never let go.", spr = {25, 0}},
    {name = "Hex rod", type = "weapon", subType = "oneHanded", effectTags = {"3 DMG", "3 INT", "15% confusion"}, price = 220, description = "Its eye follows you.", spr = {26, 0}},
    {name = "Spark mace", type = "weapon", subType = "oneHanded", effectTags = {"8 DMG", "12% paralyze"}, price = 270, description = "It hums before a storm.", spr = {24, 0}},
    {name = "Rime axe", type = "weapon", subType = "twoHanded", effectTags = {"10 DMG", "10% freeze"}, price = 320, description = "Frost never leaves its edge.", spr = {23, 0}},
    -- Chapter 8 (The Clockspire): Oswin's reward and the winders' maul
    {name = "Clockhand", type = "weapon", subType = "oneHanded", effectTags = {"8 DMG", "2 DEX"}, price = 0, description = "A minute hand, honed.", spr = {19, 0}},
    {name = "Winder's maul", type = "weapon", subType = "twoHanded", effectTags = {"11 DMG", "1 STR"}, price = 300, description = "Spire steel. Heavy as a bell.", spr = {20, 0}},
    -- Chapter 9 (The Shattered North): Brask's reward and the obsidian glaive
    {name = "Ashbrand", type = "weapon", subType = "oneHanded", effectTags = {"11 DMG", "10% burn", "2 STR"}, price = 0, description = "Forged in the mountain's breath.", spr = {27, 0}},
    {name = "Obsidian glaive", type = "weapon", subType = "twoHanded", effectTags = {"13 DMG", "1 STR", "1 DEX"}, price = 380, description = "Black glass on a long haft.", spr = {28, 0}},
}

C1Data.armor = {
    {name = "Leather cap", type = "armor", subType = "head", effectTags = {"1 DEF"}, price = 50, description = "A basic cap.", spr = {0, 2}},
    {name = "Leather coif", type = "armor", subType = "head", effectTags = {"2 DEF"}, price = 50, description = "A basic coif.", spr = {1, 2}},

    {name = "Skullcap", type = "armor", subType = "head", effectTags = {"3 DEF"}, price = 50, description = "A basic skullcap.", spr = {2, 2}},
    {name = "Iron helmet", type = "armor", subType = "head", effectTags = {"4 DEF"}, price = 50, description = "An iron helmet.", spr = {3, 2}},
    {name = "Steel helmet", type = "armor", subType = "head", effectTags = {"5 DEF"}, price = 50, description = "A steel helmet.", spr = {4, 2}},
    -- Chapter 3: miner's helmet with a lamp (LIGHT tag: beats the smelter's darkness)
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
    {name = "Fur boots", type = "armor", subType = "feet", effectTags = {"2 DEF", "WARM"}, price = 60, description = "Lined with thick fur.", spr = {5, 4}, set = "fur"},
    {name = "Sealskin boots", type = "armor", subType = "feet", effectTags = {"2 DEF", "2 AGI"}, price = 90, description = "Light, and they never slip.", spr = {6, 4}, set = "sealskin"},
    {name = "Brass sabatons", type = "armor", subType = "feet", effectTags = {"4 DEF"}, price = 140, description = "Riveted brass plates.", spr = {7, 4}, set = "brass"},
    {name = "Warden sabatons", type = "armor", subType = "feet", effectTags = {"5 DEF", "1 VIT"}, price = 220, description = "The keep's old guard wore them.", spr = {8, 4}, set = "warden"},
    -- Armour sets: hood or helm and chest piece for each set of boots (BD.sets)
    {name = "Fur hood", type = "armor", subType = "head", effectTags = {"2 DEF", "WARM"}, price = 50, description = "Wolf fur, ears and all.", spr = {8, 2}, set = "fur"},
    {name = "Fur coat", type = "armor", subType = "body", effectTags = {"4 DEF", "WARM", "RESIST freeze"}, price = 110, description = "Heavy, and warm as a hearth.", spr = {10, 3}, set = "fur"},
    {name = "Sealskin hood", type = "armor", subType = "head", effectTags = {"2 DEF", "1 AGI", "RESIST poison"}, price = 80, description = "Oiled hide, sealed tight.", spr = {9, 2}, set = "sealskin"},
    {name = "Sealskin vest", type = "armor", subType = "body", effectTags = {"3 DEF", "2 AGI", "RESIST poison"}, price = 140, description = "Supple, and it sheds water.", spr = {11, 3}, set = "sealskin"},
    {name = "Brass helm", type = "armor", subType = "head", effectTags = {"3 DEF", "RESIST burn"}, price = 120, description = "A guild helm with a visor.", spr = {10, 2}, set = "brass"},
    {name = "Brass cuirass", type = "armor", subType = "body", effectTags = {"6 DEF", "RESIST burn"}, price = 230, description = "Riveted plates, foundry made.", spr = {12, 3}, set = "brass"},
    {name = "Warden helm", type = "armor", subType = "head", effectTags = {"4 DEF", "1 MDEF", "RESIST confusion"}, price = 200, description = "The old guard's lion helm.", spr = {11, 2}, set = "warden"},
    -- Chapter 8 (The Clockspire): Sorrel's mail, Quill's lens and Mirren's charm
    {name = "Clockwork mail", type = "armor", subType = "body", effectTags = {"8 DEF", "1 AGI", "RESIST bleeding"}, price = 0, description = "Plates that move with you.", spr = {13, 3}},
    {name = "Vell's lens", type = "armor", subType = "accesory", effectTags = {"LIGHT", "2 INT"}, price = 0, description = "It sees in the dark.", spr = {18, 1}},
    {name = "Hearth charm", type = "armor", subType = "accesory", effectTags = {"WARM", "1 VIT", "RESIST freeze"}, price = 0, description = "Kept three Mirrens warm.", spr = {24, 1}},
    -- Chapter 9 (The Shattered North): the Cinder set, Hesk's mantle and the Order's sigil
    {name = "Cinder helm", type = "armor", subType = "head", effectTags = {"5 DEF", "1 MDEF"}, price = 240, description = "Black iron, still warm.", spr = {14, 3}, set = "cinder"},
    {name = "Cinder plate", type = "armor", subType = "body", effectTags = {"9 DEF", "1 VIT"}, price = 0, description = "Hammered on a volcano.", spr = {15, 3}, set = "cinder"},
    {name = "Cinder greaves", type = "armor", subType = "feet", effectTags = {"5 DEF", "1 AGI"}, price = 250, description = "They never feel the snow.", spr = {16, 3}, set = "cinder"},
    {name = "Wolfskin mantle", type = "armor", subType = "accesory", effectTags = {"WARM", "2 AGI"}, price = 0, description = "Three white wolves. Warm.", spr = {25, 1}},
    {name = "Order sigil", type = "armor", subType = "accesory", effectTags = {"2 STR", "2 VIT", "RESIST paralyze"}, price = 0, description = "The last march's oath.", spr = {26, 1}},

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
    -- Chapter 2: Briar's gift for hanging the forest bells again
    {name = "Whisper bell", type = "armor", subType = "accesory", effectTags = {"3 MDEF", "2 VIT"}, price = 90, description = "The fog knows its sound.", spr = {10, 5}},
    -- Zone hazards (Chapters.HAZARDS): the tag without a number protects while worn
    {name = "Fur cloak", type = "armor", subType = "accesory", effectTags = {"WARM", "1 DEF"}, price = 60, description = "Keeps the cold out.", spr = {11, 5}},
    {name = "Frost charm", type = "armor", subType = "accesory", effectTags = {"COOL", "1 MDEF"}, price = 60, description = "Cold to the touch, always.", spr = {12, 5}},
    {name = "Lantern", type = "armor", subType = "accesory", effectTags = {"LIGHT"}, price = 40, description = "Light for dark places.", spr = {13, 5}},
    {name = "Reed mask", type = "armor", subType = "accesory", effectTags = {"FILTER"}, price = 30, description = "Filters foul air.", spr = {14, 5}},
    -- Chapter 3: sold by Maud (filters the gallery gas)
    {name = "Respirator", type = "armor", subType = "accesory", effectTags = {"FILTER", "2 MDEF"}, price = 70, description = "Miners' gas filter.", spr = {15, 5}},
    -- Chapter 4: only in the peaceful ending with the Mourner
    {name = "Brass locket", type = "armor", subType = "accesory", effectTags = {"3 INT", "3 MDEF"}, price = 0, description = "It hums a lullaby.", spr = {16, 5}},
    -- Chapter 4 (Gearford): welder's mask (COOL, slag pits) and guild coat
    {name = "Welder's mask", type = "armor", subType = "head", effectTags = {"3 DEF", "COOL"}, price = 80, description = "Dark glass, cool steel.", spr = {6, 2}},
    {name = "Guild coat", type = "armor", subType = "body", effectTags = {"4 DEF", "2 MDEF"}, price = 140, description = "Blue wool, brass buttons.", spr = {5, 3}},
    -- Chapter 5 (Saltmere): Brann's mail (the shells job) and the lighthouse spyglass
    {name = "Crabshell mail", type = "armor", subType = "body", effectTags = {"5 DEF", "1 MDEF"}, price = 150, description = "Plates of salt crab.", spr = {6, 3}},
    -- Chapter 6 (Barrow Fields)
    {name = "Barrow mail", type = "armor", subType = "body", effectTags = {"6 DEF"}, price = 200, description = "Bronze rings from a barrow.", spr = {7, 3}},
    {name = "Lion tabard", type = "armor", subType = "body", effectTags = {"5 DEF", "2 MDEF", "1 VIT"}, price = 0, description = "The Order's lion, faded.", spr = {8, 3}},
    {name = "Marshal's helm", type = "armor", subType = "head", effectTags = {"4 DEF", "1 MDEF", "1 STR"}, price = 0, description = "Isolde's bronze helm.", spr = {7, 2}},
    {name = "Watch lantern", type = "armor", subType = "accesory", effectTags = {"LIGHT", "1 VIT", "1 DEF"}, price = 0, description = "Lit from the Last Lantern.", spr = {31, 5}},
    -- Chapter 7 (Lionsgate Keep): quest rewards and the captain's shield
    {name = "Ridge boots", type = "armor", subType = "feet", effectTags = {"3 DEF", "1 AGI"}, price = 0, description = "A shepherd's boots.", spr = {4, 4}},
    {name = "Ghost cloak", type = "armor", subType = "accesory", effectTags = {"WARM", "2 MDEF"}, price = 0, description = "Cold to see, warm to wear.", spr = {11, 1}},
    {name = "Warden plate", type = "armor", subType = "body", effectTags = {"7 DEF", "1 VIT"}, price = 0, description = "Forged in ghost fire.", spr = {9, 3}, set = "warden"},
    {name = "Lion shield", type = "armor", subType = "accesory", effectTags = {"3 DEF", "1 MDEF", "1 VIT"}, price = 0, description = "Your old shield.", spr = {12, 1}},
    {name = "Spyglass", type = "armor", subType = "accesory", effectTags = {"2 DEX", "1 INT"}, price = 80, description = "Sees ships, and lies.", spr = {18, 5}},
}

C1Data.consumables = {
    {name = "Health Potion", type = "consumable", subType = "potion", effectTags = {"50 HP"}, price = 25, description = "Restores health.", spr = {0, 6}},
    {name = "Mana Potion", type = "consumable", subType = "potion", effectTags = {"50 MANA"}, price = 30, description = "Restores mana.", spr = {1, 6}},
    {name = "Green Potion", type = "consumable", subType = "potion", effectTags = {"CLEANSE poison", "20 HP"}, price = 30, description = "An antidote.", spr = {2, 6}},
    {name = "Yellow Potion", type = "consumable", subType = "potion", effectTags = {"CLEANSE ALL", "10 HP"}, price = 50, description = "Cures all ailments.", spr = {3, 6}},
    {name = "Glow tonic", type = "consumable", subType = "potion", effectTags = {"80 MANA"}, price = 45, description = "Glowfin brew. Restores a lot of mana.", spr = {30, 6}},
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
    -- Chapter 5: sold by Nessa at the Drowned Anchor
    {name = "Salted fish", type = "consumable", subType = "food", effectTags = {"8 HP", "20 HUNG"}, price = 10, description = "Keeps for a whole voyage.", spr = {18, 6}},
    -- Chapter 6: Tilda's kitchen and the sexton's draught
    {name = "Barley bread", type = "consumable", subType = "food", effectTags = {"10 HP", "35 HUNG"}, price = 8, description = "Dark moor bread.", spr = {8, 1}},
    {name = "Peat tea", type = "consumable", subType = "food", effectTags = {"5 HP", "30 SLEEP"}, price = 9, description = "Smoky. Keeps you awake.", spr = {9, 1}},
    {name = "Lion's draught", type = "consumable", subType = "potion", effectTags = {"CLEANSE ALL", "25 HP"}, price = 60, description = "Grave dust and herbs.", spr = {10, 1}},
    -- Chapter 7: Wenna's kitchen and the ghost-fire tonic
    {name = "Mutton stew", type = "consumable", subType = "food", effectTags = {"28 HP", "70 HUNG"}, price = 16, description = "Thick and peppery.", spr = {15, 1}},
    {name = "Goat cheese", type = "consumable", subType = "food", effectTags = {"8 HP", "20 HUNG"}, price = 9, description = "Sharp and crumbly.", spr = {16, 1}},
    {name = "Spirit tonic", type = "consumable", subType = "potion", effectTags = {"40 MANA", "CLEANSE freeze"}, price = 50, description = "Blue, and it hums.", spr = {17, 1}},
    -- Chapter 8: the Stopped Clock's kitchen
    {name = "Pilgrim bread", type = "consumable", subType = "food", effectTags = {"14 HP", "45 HUNG"}, price = 12, description = "Hard, sweet, keeps forever.", spr = {19, 1}},
    {name = "Hot cider", type = "consumable", subType = "food", effectTags = {"18 HP", "25 HUNG", "CLEANSE freeze"}, price = 18, description = "Spiced. Thaws you out.", spr = {20, 1}},
    -- Chapter 9: the steam vents
    {name = "Vent egg", type = "consumable", subType = "food", effectTags = {"20 HP", "35 HUNG", "CLEANSE freeze"}, price = 16, description = "Boiled in a hot spring.", spr = {27, 1}},
    {name = "Ember salve", type = "consumable", subType = "potion", effectTags = {"35 HP", "CLEANSE burn"}, price = 40, description = "Cools any burn.", spr = {28, 1}},
    -- Fishing journal species: the ice hole on Mirror Lake
    {name = "Ice char", type = "consumable", subType = "food", effectTags = {"10 HP", "20 HUNG"}, price = 14, description = "Red belly, cold eyes.", spr = {9, 4}},
    {name = "Glass perch", type = "consumable", subType = "food", effectTags = {"8 HP", "8 MANA", "16 HUNG"}, price = 24, description = "You can see its bones.", spr = {10, 4}},
    {name = "Lake king", type = "consumable", subType = "food", effectTags = {"30 HP", "50 HUNG"}, price = 55, description = "Old as the ice itself.", spr = {11, 4}},
    -- Fishing (minigame at the Saltmere docks)
    {name = "Eel", type = "consumable", subType = "food", effectTags = {"12 HP", "25 HUNG"}, price = 20, description = "Slippery. Good grilled.", spr = {19, 6}},
    -- Fishing journal species (BD.fishing): brook, flooded shaft and Saltmere docks
    {name = "Trout", type = "consumable", subType = "food", effectTags = {"8 HP", "18 HUNG"}, price = 12, description = "Speckled. Lives in cold brooks.", spr = {20, 6}},
    {name = "Perch", type = "consumable", subType = "food", effectTags = {"6 HP", "15 HUNG"}, price = 10, description = "Striped and bony.", spr = {21, 6}},
    {name = "Pike", type = "consumable", subType = "food", effectTags = {"15 HP", "30 HUNG"}, price = 25, description = "All teeth and temper.", spr = {22, 6}},
    {name = "Cave fish", type = "consumable", subType = "food", effectTags = {"6 HP", "14 HUNG"}, price = 10, description = "Pale. Never saw the sun.", spr = {23, 6}},
    {name = "Glowfin", type = "consumable", subType = "food", effectTags = {"5 HP", "10 MANA", "12 HUNG"}, price = 22, description = "Its fins glow. So do you.", spr = {24, 6}},
    {name = "Blind gar", type = "consumable", subType = "food", effectTags = {"18 HP", "35 HUNG"}, price = 30, description = "Long, eyeless, ancient.", spr = {25, 6}},
    {name = "Herring", type = "consumable", subType = "food", effectTags = {"6 HP", "16 HUNG"}, price = 8, description = "Silver and plentiful.", spr = {26, 6}},
    {name = "Sturgeon", type = "consumable", subType = "food", effectTags = {"25 HP", "45 HUNG"}, price = 45, description = "A river giant. Rare.", spr = {27, 6}},
    {name = "Fish stew", type = "consumable", subType = "food", effectTags = {"30 HP", "70 HUNG"}, price = 20, description = "Trout and carrot, slow cooked.", spr = {28, 6}},
    {name = "Smoked eel", type = "consumable", subType = "food", effectTags = {"22 HP", "40 HUNG"}, price = 16, description = "Smoked over slag coal.", spr = {29, 6}},
    {name = "Fish whipping", type = "consumable", subType = "food", effectTags = {"25 HP", "40 HUNG"}, price = 12, description = "Bread with a slab of fish.", spr = {31, 6}},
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
    -- Chapter 2: moss from the mire (Briar's job)
    {name = "Moonmoss", type = "misc", subType = "", effectTags = {}, price = 8, description = "Glows faintly. Briar wants it.", spr = {26, 7}},
    -- Chapter 3: Ironhollow black iron and the miner knight's seal
    {name = "Blackiron ore", type = "misc", subType = "", effectTags = {}, price = 20, description = "Smelt 2 into an ingot.", spr = {27, 7}},
    {name = "Blackiron ingot", type = "misc", subType = "", effectTags = {}, price = 60, description = "Dense, dark, hard to work.", spr = {28, 7}},
    {name = "Harrow's seal", type = "misc", subType = "", effectTags = {}, price = 0, description = "An Order seal, still warm.", spr = {29, 7}},
    -- Chapter 4 (Gearford)
    {name = "Brass gear", type = "misc", subType = "", effectTags = {}, price = 15, description = "Cogs for clocks.", spr = {30, 7}},
    {name = "Slag coal", type = "misc", subType = "", effectTags = {}, price = 10, description = "Burns hotter than coal.", spr = {31, 7}},
    {name = "Winding key", type = "misc", subType = "", effectTags = {}, price = 0, description = "Fits a clock. Or a heart.", spr = {17, 5}},
    -- Chapter 5 (Saltmere)
    {name = "Crab shell", type = "misc", subType = "", effectTags = {}, price = 12, description = "Hard and salty. Brann wants it.", spr = {19, 5}},
    {name = "Lamp oil", type = "misc", subType = "", effectTags = {}, price = 15, description = "Feeds a lamp, or a lighthouse.", spr = {20, 5}},
    {name = "Tide bell", type = "misc", subType = "", effectTags = {}, price = 0, description = "It rings under water.", spr = {21, 5}},
    -- Fishing (minigame at the Saltmere docks)
    {name = "Sea pearl", type = "misc", subType = "", effectTags = {}, price = 80, description = "A pearl. Worth good coin.", spr = {22, 5}},
    {name = "Old boot", type = "misc", subType = "", effectTags = {}, price = 1, description = "Someone lost it. Long ago.", spr = {23, 5}},
    {name = "Order seal", type = "misc", subType = "", effectTags = {}, price = 0, description = "An Order seal. Vell wants it.", spr = {29, 7}},
    -- Chapter 6 (Barrow Fields)
    {name = "Bronze plate", type = "misc", subType = "", effectTags = {}, price = 14, description = "A dead knight's name plate.", spr = {4, 1}},
    {name = "Grave dust", type = "misc", subType = "", effectTags = {}, price = 10, description = "Grey dust from a barrow.", spr = {5, 1}},
    {name = "Bog iron", type = "misc", subType = "", effectTags = {}, price = 16, description = "Rusty lumps from the peat.", spr = {6, 1}},
    {name = "Ledger page", type = "misc", subType = "", effectTags = {}, price = 0, description = "Dask's list of stolen seals.", spr = {7, 1}},
    {name = "Marshal's seal", type = "misc", subType = "", effectTags = {}, price = 0, description = "Isolde's iron seal.", spr = {29, 7}},
    -- Chapter 7 (Lionsgate Keep)
    {name = "Stone shard", type = "misc", subType = "", effectTags = {}, price = 14, description = "Gargoyle stone. Still warm.", spr = {13, 1}},
    {name = "Lion key", type = "misc", subType = "", effectTags = {}, price = 0, description = "It ticks. It opens the spire.", spr = {14, 1}},
    -- Chapter 8 (The Clockspire)
    {name = "Spire cog", type = "misc", subType = "", effectTags = {}, price = 18, description = "It won't stop turning.", spr = {21, 1}},
    {name = "Pilgrim token", type = "misc", subType = "", effectTags = {}, price = 0, description = "A pilgrim's brass token.", spr = {22, 1}},
    {name = "Music box", type = "misc", subType = "", effectTags = {}, price = 0, description = "Painted brass. A crank.", spr = {23, 1}},
    -- Chapter 9 (The Shattered North)
    {name = "Frost pelt", type = "misc", subType = "", effectTags = {}, price = 20, description = "White wolf fur.", spr = {29, 1}},
    {name = "Order badge", type = "misc", subType = "", effectTags = {}, price = 0, description = "A frozen knight's badge.", spr = {30, 1}},
    {name = "Rimeglass heart", type = "misc", subType = "", effectTags = {}, price = 0, description = "Ice that never melts.", spr = {31, 1}},
    {name = "Brask's hammer", type = "misc", subType = "", effectTags = {}, price = 0, description = "Worn smooth by one hand.", spr = {12, 2}},
    {name = "Child's drawing", type = "misc", subType = "", effectTags = {}, price = 0, description = "A girl, a woman, a sun.", spr = {13, 2}},
    {name = "Salamander scale", type = "misc", subType = "", effectTags = {}, price = 22, description = "Hot to the touch.", spr = {14, 2}},
    -- Recipe tools (recipe.tool): not used up when used
    {name = "Mortar", type = "misc", subType = "tool", effectTags = {}, price = 30, description = "Tool. Grind herbs for potions.", spr = {26, 5}},
    {name = "Cooking pot", type = "misc", subType = "tool", effectTags = {}, price = 40, description = "Tool. For hot meals.", spr = {27, 5}},
    {name = "Anvil", type = "misc", subType = "tool", effectTags = {}, price = 120, description = "Tool. Smelt and hammer metal.", spr = {28, 5}},
    {name = "Sewing kit", type = "misc", subType = "tool", effectTags = {}, price = 40, description = "Tool. Sew leather and cloth.", spr = {29, 5}},
    {name = "Jeweler's kit", type = "misc", subType = "tool", effectTags = {}, price = 100, description = "Tool. Set gems in silver.", spr = {30, 5}},
    -- Fishing and lockpicking
    {name = "Fishing rod", type = "misc", subType = "tool", effectTags = {}, price = 25, description = "Tool. Fish where the water is.", spr = {24, 5}},
    {name = "Lockpick", type = "misc", subType = "", effectTags = {}, price = 8, description = "Opens locks. Snaps easily.", spr = {25, 5}},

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
    -- fish dishes and the glowfin tonic
    {name = "Fish stew Recipe", ingredients = {"1 Glass jar", "1 Trout", "1 Carrot"}, tool = "Cooking pot", type = "potion", description = "Recipe to create a fish stew."},
    {name = "Smoked eel Recipe", ingredients = {"1 Eel", "1 Slag coal"}, tool = "Cooking pot", type = "potion", description = "Recipe to create a smoked eel."},
    {name = "Salted fish Recipe", ingredients = {"1 Herring"}, type = "potion", description = "Recipe to create a salted fish."},
    {name = "Fish whipping Recipe", ingredients = {"1 Bread", "1 Fish"}, type = "potion", description = "Recipe to create a fish whipping."},
    {name = "Glow tonic Recipe", ingredients = {"1 Glass jar", "1 Glowfin", "1 Blue herb"}, tool = "Mortar", type = "potion", description = "Recipe to create a glow tonic."},
    -- Chapter 6
    {name = "Lion's draught Recipe", ingredients = {"1 Glass jar", "1 Grave dust", "1 Yellow herb"}, tool = "Mortar", type = "potion", description = "Recipe to create a lion's draught."},
    -- Chapter 7
    {name = "Spirit tonic Recipe", ingredients = {"1 Glass jar", "1 Stone shard", "1 Blue herb"}, tool = "Mortar", type = "potion", description = "Recipe to create a spirit tonic."},
    -- Chapter 8
    {name = "Hot cider Recipe", ingredients = {"1 Glass jar", "2 Apple", "1 Yellow herb"}, tool = "Cooking pot", type = "potion", description = "Recipe to create a hot cider."},
    -- Chapter 9
    {name = "Ember salve Recipe", ingredients = {"1 Glass jar", "1 Salamander scale", "1 Red herb"}, tool = "Mortar", type = "potion", description = "Recipe to create an ember salve."},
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
    -- Chapter 4
    {name = "Piston hammer Recipe", ingredients = {"2 Steel ingot", "3 Brass gear"}, tool = "Anvil", type = "weapon", description = "Recipe to create a piston hammer."},
    -- Chapter 5
    {name = "Harpoon Recipe", ingredients = {"1 Steel ingot", "2 Wood"}, tool = "Anvil", type = "weapon", description = "Recipe to create a harpoon."},
    -- Chapter 6
    {name = "Order longsword Recipe", ingredients = {"2 Steel ingot", "1 Bronze plate"}, tool = "Anvil", type = "weapon", description = "Recipe to create an order longsword."},
    -- Chapter 7
    {name = "Keep halberd Recipe", ingredients = {"3 Steel ingot", "1 Wood"}, tool = "Anvil", type = "weapon", description = "Recipe to create a keep halberd."},
    -- Chapter 8
    {name = "Winder's maul Recipe", ingredients = {"3 Steel ingot", "2 Spire cog"}, tool = "Anvil", type = "weapon", description = "Recipe to create a winder's maul."},
    -- Chapter 9
    {name = "Cinder greaves Recipe", ingredients = {"2 Steel ingot", "2 Salamander scale"}, tool = "Anvil", type = "armor", description = "Recipe to create cinder greaves."},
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

    -- ranged weapons and the rod
    {name = "Slingshot Recipe", ingredients = {"1 Stick", "1 Leather"}, type = "weapon", description = "Recipe to create a slingshot."},
    {name = "Bow Recipe", ingredients = {"2 Wood", "1 Linen"}, type = "weapon", description = "Recipe to create a bow."},
    {name = "Crossbow Recipe", ingredients = {"1 Steel ingot", "2 Wood", "1 Linen"}, tool = "Anvil", type = "weapon", description = "Recipe to create a crossbow."},
    {name = "Rod Recipe", ingredients = {"1 Wood", "1 Moonmoss"}, type = "weapon", description = "Recipe to create a rod."},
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
    -- Chapter 4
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

    -- protection against the zone hazards
    {name = "Fur cloak Recipe", ingredients = {"3 Leather", "1 Linen"}, tool = "Sewing kit", type = "armor", description = "Recipe to create a fur cloak."},
    {name = "Reed mask Recipe", ingredients = {"1 Linen", "1 Green herb"}, tool = "Sewing kit", type = "armor", description = "Recipe to create a reed mask."},
    {name = "Respirator Recipe", ingredients = {"1 Reed mask", "1 Brass gear", "1 Glass jar"}, tool = "Anvil", type = "armor", description = "Recipe to create a respirator."},
    {name = "Frost charm Recipe", ingredients = {"1 Silver ingot", "1 Sea pearl"}, tool = "Jeweler's kit", type = "armor", description = "Recipe to create a frost charm."},
    {name = "Lantern Recipe", ingredients = {"1 Glass jar", "1 Copper ingot", "1 Moonmoss"}, tool = "Anvil", type = "armor", description = "Recipe to create a lantern."},
}

-- misc: smelting (ore -> ingot) and carpentry. Without these recipes the ingots and the
-- wood that weapons and armour ask for could only be bought or looted.
C1Data.misc_recipes = {
    {name = "Copper ingot Recipe", ingredients = {"2 Copper ore"}, tool = "Anvil", type = "misc", description = "Smelt copper ore into an ingot."},
    {name = "Iron ingot Recipe", ingredients = {"2 Iron ore"}, tool = "Anvil", type = "misc", description = "Smelt iron ore into an ingot."},
    {name = "Silver ingot Recipe", ingredients = {"2 Silver ore"}, tool = "Anvil", type = "misc", description = "Smelt silver ore into an ingot."},
    {name = "Gold ingot Recipe", ingredients = {"2 Gold ore"}, tool = "Anvil", type = "misc", description = "Smelt gold ore into an ingot."},
    {name = "Steel ingot Recipe", ingredients = {"1 Iron ingot", "1 Iron ore"}, tool = "Anvil", type = "misc", description = "Refine iron into steel."},
    {name = "Blackiron ingot Recipe", ingredients = {"2 Blackiron ore"}, tool = "Anvil", type = "misc", description = "Smelt blackiron ore into an ingot."},
    {name = "Wood Recipe", ingredients = {"3 Stick"}, type = "misc", description = "Bind sticks into a piece of wood."},
    {name = "Brass gear Recipe", ingredients = {"1 Copper ingot", "1 Iron ingot"}, tool = "Anvil", type = "misc", description = "Cast a brass gear."},
    {name = "Lockpick Recipe", ingredients = {"1 Iron ingot"}, tool = "Anvil", yield = 3, type = "misc", description = "Hammer an ingot into 3 lockpicks."},
    {name = "Fishing rod Recipe", ingredients = {"2 Stick", "1 Linen"}, type = "misc", description = "Recipe to create a fishing rod."},
    {name = "Leather Recipe", ingredients = {"2 Old boot"}, tool = "Sewing kit", type = "misc", description = "Cut two old boots into leather."},
}

-- yield: units the recipe makes (1 by default).
-- tool: tool you must carry in the inventory to make the recipe (not used up).
--   Mortar (potions), Cooking pot (hot food), Anvil (ingots and everything metal),
--   Sewing kit (leather and cloth) and Jeweler's kit (pendants and necklaces). Without tool, by hand.

-- All the recipe lists (walked by Player:discoverRecipes and LoadGame)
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
    -- ==================== PHYSICAL TREE (Orange) ====================
    -- target: nil = one enemy (chosen), "all" = every living enemy, "self" = the caster
    -- debuffChance: % to apply applyDebuff to each target hit (100 if not given)
    -- skillCost: skill points to learn it (rises with the row: 1, 2, 3, 4 and 6 the ultimate).
    -- requiredLevel spreads each tree over the whole game: 1, 4, 7, 10 and 15 the ultimate.
    -- statPercent (passives): % bonus to a sub-stat, so it keeps its worth late in the game
    -- vfx: on-screen effect (Img/Effects/vfxSprites.png): slash, smash, stab, fire, bolt, ice,
    --   fog (over the enemy), aura and heal (on self, over the HUD). vfxTint = {r,g,b} tints it.
    --   Without vfx one is picked from target/damageType (Utils:SpawnSkillVfx).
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
        description = "Permanent +15% ATK",
        requiredLevel = 4,
        skillCost = 2,
        requiredSkill = 1,
        statPercent = {attack = 15}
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
        requiredLevel = 10,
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
        requiredLevel = 7,
        skillCost = 3,
        requiredSkill = 2,
        target = "self",
        applyBuff = "strength",
        buffDuration = 4    -- the turn it is cast already counts 1: 3 buffed attacks are left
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
        description = "Permanent +15% mATK",
        requiredLevel = 4,
        skillCost = 2,
        requiredSkill = 4,
        statPercent = {mAttack = 15}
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
        requiredLevel = 10,
        skillCost = 4,
        requiredSkill = 5,
        damageMultiplier = 1.8,
        damageType = "magical",
        applyDebuff = "paralyze"  -- was "stun", which does not exist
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
        requiredLevel = 7,
        skillCost = 3,
        requiredSkill = 5,
        damageMultiplier = 1.2,
        damageType = "magical",
        target = "all",
        applyDebuff = "burn",
        debuffChance = 50
    },
    -- ==================== ROGUE (Purple, column 1) ====================
    -- bonusCrit: extra crit %. stealGold: steals half the enemy's gold (once)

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
        description = "Permanent +6 Dodge, +3 Speed",
        requiredLevel = 4,
        skillCost = 2,
        requiredSkill = 9,
        statBonus = {dodge = 6, speed = 3}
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
        requiredLevel = 10,
        skillCost = 4,
        requiredSkill = 10,
        damageMultiplier = 1.5,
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
        requiredLevel = 7,
        skillCost = 3,
        requiredSkill = 10,
        damageMultiplier = 1.3,
        damageType = "physical",
        applyDebuff = "poison"
    },

    -- ==================== CONTROL (Pink, column 3) ====================
    -- Without damageMultiplier: rolls the hit and only applies the effect. dispel: removes buffs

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
        damageMultiplier = 1.2,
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
        description = "Permanent +4 mana regen",
        requiredLevel = 4,
        skillCost = 2,
        requiredSkill = 13,
        statBonus = {manaRegen = 4}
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
        requiredLevel = 10,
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
        requiredLevel = 7,
        skillCost = 3,
        requiredSkill = 14,
        dispel = true,
        applyDebuff = "paralyze",
        debuffChance = 40
    },

    -- ==================== SURVIVAL (Green, column 4) ====================
    -- healPercent: heals % of max health. cleanse: removes all debuffs.
    -- perk: hand-coded passive effect (Skill:HasPerk): "iron_gut", "forager"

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
        description = "Heal 35% of your max HP",
        requiredLevel = 1,
        skillCost = 1,
        requiredSkill = nil,
        target = "self",
        healPercent = 35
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
        requiredLevel = 4,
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
        requiredLevel = 10,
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
        requiredLevel = 7,
        skillCost = 3,
        requiredSkill = 18,
        perk = "forager"
    },

    -- ==================== ULTIMATES (row 4, level 6) ====================
    -- One per tree; they need the row 2 skill. debuffDuration: turns of the debuff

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
        requiredLevel = 15,
        skillCost = 6,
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
        requiredLevel = 15,
        skillCost = 6,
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
        requiredLevel = 15,
        skillCost = 6,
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
        requiredLevel = 15,
        skillCost = 6,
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
        requiredLevel = 15,
        skillCost = 6,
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
-- Sprite: Img/Carts/Cart1/Sprites/C1Enemies.png (16x16). spriteRow = row; spriteCol = column of frame 0 (default
-- 0), frame 1 goes in spriteCol + 1. Taken: cols 0-1 (rat, bat, slug,
-- cockroach) and cols 2-3 (dog, skeleton, -, spider). Free: row 2 cols 2+, and cols 4-15.
-- Optional fields:
--   tint = {r, g, b}      sprite tint (variants of a species in the same row)
--   attackName / magicName name of the physical / magic attack in the log
--   onHit = {status, chance, duration}  status it may apply on hitting
--   itemDrops = {{name, chance}}       chance in %
--   immunity, initialBuffs (permanent)
-- Sub-stats: attack = 2*STR, defense = floor(1.5*VIT + 0.5*STR). See rg-content.

C1Data.enemies = {
    -- ==================== CHAPTER 0 ====================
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
        health = 16,
        maxHealth = 16,
        mana = 0,
        maxMana = 0,
        stats = {
            strength = 4,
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
        tint = {255, 170, 150},          -- Reddish fur: the boss stands out from the normal rats
        level = 4,
        health = 36,
        maxHealth = 36,
        mana = 0,
        maxMana = 0,
        stats = {
            strength = 3,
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
            strength = 3,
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
        tint = {150, 255, 130},          -- Greenish rat: poisonous variant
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

    -- ==================== CHAPTER 1 (ready to use) ====================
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
            strength = 5,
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
        tint = {190, 255, 160},          -- Greenish fur and foam: sick variant of the dog
        level = 4,
        health = 22,
        maxHealth = 22,
        mana = 0,
        maxMana = 0,
        stats = {
            strength = 6,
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
            strength = 5,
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
        immunity = {"bleeding", "poison"}   -- No blood nor flesh
    },

    {
        id = 12,
        name = "Bone knight",
        spriteRow = 1,
        spriteCol = 4,                   -- Own sprite: skeleton with helm, shield and sword (boss)
        level = 6,
        health = 55,
        maxHealth = 55,
        mana = 10,
        maxMana = 10,
        stats = {
            strength = 6,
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
        tint = {170, 170, 190},          -- Grey fur of grave soil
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
        tint = {210, 210, 255},          -- Pale, from never seeing the sun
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
        tint = {255, 230, 190},          -- Bone colour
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
        tint = {170, 200, 255},          -- Bluish bone: armoury guard
        level = 5,
        health = 34,
        maxHealth = 34,
        mana = 0,
        maxMana = 0,
        stats = {
            strength = 6,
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
            strength = 5,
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
        immunity = {"bleeding", "poison"}   -- Weakened variant of the boss (the seal): no shield nor freeze
    },

    -- ==================== CHAPTER 2: WHISPERWOOD ====================
    -- One step above chapter 1 (player level 6-8, attack ~16, defence ~11).

    {
        id = 18,
        name = "Mist wolf",
        spriteRow = 0,
        spriteCol = 6,                   -- Mist wolf (own sprite)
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
        immunity = {"bleeding", "poison"}   -- It is mist: neither bleeds nor gets poisoned
    },

    {
        id = 19,
        name = "Bog wisp",
        spriteRow = 1,
        spriteCol = 6,                   -- Mire wisp (own sprite)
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
        spriteCol = 6,                   -- Hooded thief with a brass mask (own sprite)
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
        spriteCol = 6,                   -- Same sprite as the thief, tinted with earth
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
        spriteCol = 8,                   -- Camp leader: broken brass mask (own sprite)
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
        -- Boss abilities (Enemy.lua): calls another Unstrung once, warns before the
        -- knife rain (defending halves it) and at half health gets faster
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
        spriteCol = 10,                  -- Chapter 2 boss: rotten oak with a face (own sprite)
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
        -- Full boss (fight without giving back the seal): warned root strike, heals once
        -- drinking from the earth and at half health lets loose a rot wisp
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
        immunity = {"bleeding"},  -- Half variant (you give back the seal without the bell): no poison
        -- Only hardens its bark (shield) and warns of the root strike, weaker
        abilities = {
            buff = {status = "shield", turns = 3, chance = 25},
            charge = {chance = 20, power = 1.6, name = "Crushing roots", text = "The roots coil under your feet..."}
        }
    },

    -- ==================== CHAPTER 3 ====================
    {
        id = 25,
        name = "Iron mole",
        spriteRow = 0,
        spriteCol = 12,                  -- Mole with iron plates on its back (own sprite)
        level = 8,
        health = 34,
        maxHealth = 34,
        mana = 0,
        maxMana = 0,
        stats = {
            strength = 9,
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
        spriteCol = 12,                  -- Gallery insect: the gas feeds it (own sprite)
        level = 8,
        health = 26,
        maxHealth = 26,
        mana = 0,
        maxMana = 0,
        stats = {
            strength = 7,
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
        spriteCol = 12,                  -- Unstrung foreman: yellow helmet and hammer (own sprite)
        level = 10,
        health = 62,
        maxHealth = 62,
        mana = 10,
        maxMana = 10,
        stats = {
            strength = 13,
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
        -- Boss abilities (Enemy.lua): shouts for a digger, warned charged strike and
        -- enrages at half HP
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
        spriteCol = 14,                  -- Chapter 3 boss: miner knight of the Order (own sprite)
        level = 11,
        health = 90,
        maxHealth = 90,
        mana = 20,
        maxMana = 20,
        stats = {
            strength = 14,
            agility = 4,
            dexterity = 8,
            intelligence = 6,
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
        -- Two phase boss: guards with the shield and heals once; at half health calls his crew
        -- of moles and strikes with the force of the cave-in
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
            strength = 12,
            agility = 4,
            dexterity = 7,
            intelligence = 5,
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
        -- Half variant (you give him the seal without knowing his story): he does not understand, but hesitates
        abilities = {
            charge = {chance = 20, power = 1.6, name = "Cave-in", text = "Harrow's pick rises. The ceiling groans..."},
            phase2 = {below = 0.5, buffs = {"strength"}, text = "'Twelve... where is the twelfth?' he mutters, swinging wild."}
        }
    },
    {
        id = 30,
        name = "Brass hound",
        spriteRow = 0,
        spriteCol = 4,                 -- Guild automaton dog (own sprite)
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
        spriteCol = 8,                 -- Guild guard (own sprite)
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
        -- Raises the shield now and then
        abilities = {
            buff = {status = "shield", turns = 3, chance = 30}
        }
    },
    {
        id = 32,
        name = "Guild sergeant",
        spriteRow = 1,
        spriteCol = 8,                 -- Same sprite as the guard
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
        tint = {255, 190, 160},          -- Reddish coat: the sergeant stands out from the guard
        attackName = "Halberd sweep",
        onHit = {status = "bleeding", chance = 20, duration = 2}
    },
    {
        id = 33,
        name = "Slag crawler",
        spriteRow = 1,
        spriteCol = 10,                -- Slag pit bug (own sprite)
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
        spriteCol = 2,                 -- Sluice leech (own sprite)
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
        spriteCol = 4,                 -- Foundry automaton (own sprite)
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
        spriteCol = 8,                 -- Guild warden (mid boss)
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
        tint = {255, 225, 120},          -- Gold braid: the warden shares the guard's sprite
        attackName = "Warden's mace",
        -- Mid boss: calls his guards and heals once
        abilities = {
            heal = {below = 0.4, amount = 0.25, uses = 1, text = "Coyle gulps a flask. 'The Guild pays for its own.'"},
            summon = {id = 31, chance = 35, uses = 2, text = "Coyle blows a whistle. A guard runs in."}
        }
    },
    {
        id = 37,
        name = "Brass Mourner",
        spriteRow = 2,
        spriteCol = 8,                 -- Chapter 4 boss: the brass Mourner (own sprite)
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
        -- Chapter 4 boss: warned charged strike; at half health calls the workshop dogs
        abilities = {
            charge = {chance = 25, power = 1.8, name = "Toll of grief", text = "The Mourner's bell-head rings, louder, louder..."},
            phase2 = {below = 0.5, summon = 30, buffs = {"strength"}, text = "'Mother?' The Mourner's springs scream. Hounds wake."}
        }
    },
    {
        id = 38,
        name = "Brass Mourner",
        spriteRow = 2,
        spriteCol = 8,                 -- Same Mourner, half strength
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
        -- Half variant (the key slows her, but you do not know what to tell her)
        abilities = {
            charge = {chance = 20, power = 1.6, name = "Toll of grief", text = "The Mourner's bell-head rings, louder, louder..."},
            phase2 = {below = 0.5, buffs = {"strength"}, text = "The key turns in her back. She staggers, then swings."}
        }
    },

    -- Chapter 5 (Saltmere)
    {
        id = 39,
        name = "Salt crab",
        spriteRow = 1,
        spriteCol = 14,              -- Salt flats crab (own sprite)
        level = 12,
        health = 44,
        maxHealth = 44,
        mana = 0,
        maxMana = 0,
        stats = {
            strength = 10,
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
        spriteCol = 10,              -- Grey Gull smuggler (own sprite)
        level = 12,
        health = 46,
        maxHealth = 46,
        mana = 0,
        maxMana = 0,
        stats = {
            strength = 10,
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
        spriteCol = 10,              -- Same sprite as the smuggler, tinted
        level = 13,
        health = 50,
        maxHealth = 50,
        mana = 0,
        maxMana = 0,
        stats = {
            strength = 11,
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
        tint = {170, 200, 255},          -- Bluish clothes: the cutthroat shares the smuggler's sprite
        onHit = {status = "poison", chance = 30, duration = 3}
    },
    {
        id = 42,
        name = "Drowned sailor",
        spriteRow = 2,
        spriteCol = 14,              -- Drowned sailor (own sprite)
        level = 13,
        health = 52,
        maxHealth = 52,
        mana = 10,
        maxMana = 10,
        stats = {
            strength = 11,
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
        spriteCol = 10,              -- Boatswain (mid boss, smuggler's sprite)
        level = 13,
        health = 90,
        maxHealth = 90,
        mana = 10,
        maxMana = 10,
        stats = {
            strength = 12,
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
        tint = {255, 200, 140},          -- Sun tanned: shares the smuggler's sprite
        -- Mid boss: calls the crew and heals once
        abilities = {
            heal = {below = 0.4, amount = 0.25, uses = 1, text = "Krell swigs from a bottle. 'Rum heals all.'"},
            summon = {id = 40, chance = 30, uses = 2, text = "Krell bellows. A smuggler drops from the rigging."}
        }
    },
    {
        id = 44,
        name = "Salt wraith",
        spriteRow = 1,
        spriteCol = 6,               -- Salt wraith (wisp sprite, tinted)
        level = 13,
        health = 38,
        maxHealth = 38,
        mana = 30,
        maxMana = 30,
        stats = {
            strength = 5,
            agility = 10,
            dexterity = 9,
            intelligence = 11,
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
        tint = {230, 240, 255},          -- Saltpetre white: shares the wisp's sprite
        magicName = "Brine wail",
        onHit = {status = "confusion", chance = 25, duration = 2},
        immunity = {"bleeding", "poison"}
    },
    {
        id = 45,
        name = "Captain Marrow",
        spriteRow = 3,
        spriteCol = 4,               -- Chapter 5 boss: the drowned captain (own sprite)
        level = 15,
        health = 140,
        maxHealth = 140,
        mana = 30,
        maxMana = 30,
        stats = {
            strength = 14,
            agility = 9,
            dexterity = 12,
            intelligence = 9,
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
        -- Chapter 5 boss: charged strike, calls his drowned and at half health goes into a rage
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
        spriteCol = 4,               -- Same captain, half strength (the bell slows him)
        level = 15,
        health = 95,
        maxHealth = 95,
        mana = 20,
        maxMana = 20,
        stats = {
            strength = 12,
            agility = 8,
            dexterity = 10,
            intelligence = 7,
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
        -- Half variant (the bell reminds him who he was, but you do not know his story)
        abilities = {
            charge = {chance = 20, power = 1.6, name = "Undertow", text = "Marrow raises his blade. The deck tilts, water rising..."},
            phase2 = {below = 0.5, buffs = {"strength"}, text = "The bell rings. Marrow staggers, then swings again."}
        }
    },
    {
        id = 47,
        name = "Barrow wight",
        spriteRow = 3,
        spriteCol = 6,              -- Chapter 6: wight in bronze rags (own sprite)
        level = 14,
        health = 58,
        maxHealth = 58,
        mana = 0,
        maxMana = 0,
        stats = {
            strength = 12,
            agility = 6,
            dexterity = 9,
            intelligence = 3,
            vitality = 10
        },
        expReward = 40,
        goldReward = 8,
        itemDrops = {
            {name = "Bronze plate", chance = 55},
            {name = "Grave dust", chance = 25}
        },
        aiPattern = "basic_physical",
        attackName = "Barrow chill",
        onHit = {status = "freeze", chance = 20, duration = 1},
        immunity = {"bleeding", "poison"}
    },
    {
        id = 48,
        name = "Carrion crow",
        spriteRow = 3,
        spriteCol = 8,              -- Chapter 6: big moor crow (own sprite)
        level = 14,
        health = 40,
        maxHealth = 40,
        mana = 0,
        maxMana = 0,
        stats = {
            strength = 9,
            agility = 13,
            dexterity = 11,
            intelligence = 2,
            vitality = 6
        },
        expReward = 34,
        goldReward = 4,
        itemDrops = {
            {name = "Grave dust", chance = 20}
        },
        aiPattern = "smart_aggressive",
        attackName = "Peck",
        onHit = {status = "bleeding", chance = 30, duration = 2}
    },
    {
        id = 49,
        name = "Order knight",
        spriteRow = 3,
        spriteCol = 10,             -- Chapter 6: risen knight of the Order (own sprite)
        level = 15,
        health = 72,
        maxHealth = 72,
        mana = 0,
        maxMana = 0,
        stats = {
            strength = 13,
            agility = 7,
            dexterity = 10,
            intelligence = 4,
            vitality = 12
        },
        expReward = 48,
        goldReward = 12,
        itemDrops = {
            {name = "Bronze plate", chance = 35},
            {name = "Steel ingot", chance = 15}
        },
        aiPattern = "balanced",
        attackName = "Bronze blade",
        immunity = {"bleeding", "poison"},
        abilities = {
            buff = {status = "shield", turns = 2, chance = 25}
        }
    },
    {
        id = 50,
        name = "Bog crawler",
        spriteRow = 1,
        spriteCol = 12,             -- Gas crawler's sprite, peat brown
        level = 14,
        health = 54,
        maxHealth = 54,
        mana = 0,
        maxMana = 0,
        stats = {
            strength = 11,
            agility = 5,
            dexterity = 8,
            intelligence = 2,
            vitality = 11
        },
        expReward = 38,
        goldReward = 6,
        itemDrops = {
            {name = "Bog iron", chance = 45},
            {name = "Green herb", chance = 20}
        },
        aiPattern = "basic_physical",
        attackName = "Acid spit",
        onHit = {status = "poison", chance = 30, duration = 3},
        immunity = {"poison"},
        tint = {190, 150, 100}
    },
    {
        id = 51,
        name = "Corpse light",
        spriteRow = 1,
        spriteCol = 6,              -- Bog wisp's sprite, grave green
        level = 14,
        health = 36,
        maxHealth = 36,
        mana = 30,
        maxMana = 30,
        stats = {
            strength = 5,
            agility = 12,
            dexterity = 10,
            intelligence = 12,
            vitality = 6
        },
        expReward = 36,
        goldReward = 5,
        itemDrops = {
            {name = "Grave dust", chance = 40},
            {name = "Mana Potion", chance = 15}
        },
        aiPattern = "balanced",
        attackName = "Flicker",
        magicName = "Grave fire",
        onHit = {status = "burn", chance = 20, duration = 2},
        immunity = {"bleeding", "poison"},
        tint = {150, 255, 200}
    },
    {
        id = 52,
        name = "Unwound sapper",
        spriteRow = 2,
        spriteCol = 6,              -- Unwound thief's sprite, orange
        level = 14,
        health = 50,
        maxHealth = 50,
        mana = 0,
        maxMana = 0,
        stats = {
            strength = 11,
            agility = 9,
            dexterity = 10,
            intelligence = 4,
            vitality = 8
        },
        expReward = 38,
        goldReward = 14,
        itemDrops = {
            {name = "Health Potion", chance = 25},
            {name = "Iron ingot", chance = 20}
        },
        aiPattern = "balanced",
        attackName = "Blasting charge",
        onHit = {status = "burn", chance = 25, duration = 2},
        tint = {255, 170, 120}
    },
    {
        id = 53,
        name = "Overseer Dask",
        spriteRow = 2,
        spriteCol = 6,              -- Chapter 6 mid boss: Unwound thief's sprite, gold mask
        level = 15,
        health = 115,
        maxHealth = 115,
        mana = 20,
        maxMana = 20,
        stats = {
            strength = 13,
            agility = 9,
            dexterity = 11,
            intelligence = 7,
            vitality = 11
        },
        expReward = 160,
        goldReward = 80,
        itemDrops = {
            {name = "Health Potion", chance = 60},
            {name = "Steel ingot", chance = 40}
        },
        aiPattern = "smart_aggressive",
        attackName = "Gold spade",
        tint = {249, 194, 43},
        -- Mid boss: patches himself up once, calls a sapper and brings the trench down
        abilities = {
            heal = {below = 0.35, amount = 0.2, uses = 1, text = "Dask gulps a flask. His wounds close a little."},
            summon = {id = 52, chance = 25, uses = 1, text = "Dask blows a whistle. A sapper climbs out of the trench."},
            charge = {chance = 20, power = 1.7, name = "Cave-in", text = "Dask kicks a prop. The trench wall groans..."}
        }
    },
    {
        id = 54,
        name = "Dame Isolde",
        spriteRow = 3,
        spriteCol = 12,             -- Chapter 6 boss: the Marshal in bronze (own sprite)
        level = 17,
        health = 175,
        maxHealth = 175,
        mana = 30,
        maxMana = 30,
        stats = {
            strength = 16,
            agility = 10,
            dexterity = 13,
            intelligence = 9,
            vitality = 13
        },
        expReward = 280,
        goldReward = 150,
        itemDrops = {
            {name = "Health Potion", chance = 60},
            {name = "Steel ingot", chance = 50}
        },
        aiPattern = "balanced",
        attackName = "Marshal's sword",
        magicName = "Grave command",
        onHit = {status = "freeze", chance = 20, duration = 1},
        immunity = {"bleeding", "poison", "freeze"},
        -- Chapter 6 boss: charged strike, calls her knights and at half health rages
        abilities = {
            charge = {chance = 25, power = 1.8, name = "Last charge", text = "Isolde levels her sword. The hall shakes with hooves..."},
            summon = {id = 49, chance = 25, uses = 2, text = "Isolde raises a hand. A knight steps out of the wall."},
            phase2 = {below = 0.5, buffs = {"strength", "haste"}, text = "'I held the north gate!' Isolde's eyes burn green."}
        }
    },
    {
        id = 55,
        name = "Dame Isolde",
        spriteRow = 3,
        spriteCol = 12,             -- Same Marshal, half strength (her seal half calms her)
        level = 17,
        health = 120,
        maxHealth = 120,
        mana = 20,
        maxMana = 20,
        stats = {
            strength = 14,
            agility = 9,
            dexterity = 12,
            intelligence = 8,
            vitality = 11
        },
        expReward = 220,
        goldReward = 120,
        itemDrops = {
            {name = "Health Potion", chance = 50},
            {name = "Steel ingot", chance = 40}
        },
        aiPattern = "balanced",
        attackName = "Marshal's sword",
        magicName = "Grave command",
        onHit = {status = "freeze", chance = 15, duration = 1},
        immunity = {"bleeding", "poison", "freeze"},
        -- Half variant: the seal slows her, but a stranger's hand holds no oath
        abilities = {
            charge = {chance = 20, power = 1.6, name = "Last charge", text = "Isolde levels her sword. The hall shakes with hooves..."},
            phase2 = {below = 0.5, buffs = {"strength"}, text = "Isolde clutches the seal, then swings again."}
        }
    },
    {
        id = 56,
        name = "Order ghost",
        spriteRow = 3,
        spriteCol = 14,            -- Chapter 7: pale knight of Lionsgate (own sprite)
        level = 16,
        health = 60,
        maxHealth = 60,
        mana = 20,
        maxMana = 20,
        stats = {
            strength = 14,
            agility = 10,
            dexterity = 12,
            intelligence = 8,
            vitality = 11
        },
        expReward = 44,
        goldReward = 4,
        itemDrops = {
            {name = "Mana Potion", chance = 15},
            {name = "Spirit tonic", chance = 8}
        },
        aiPattern = "balanced",
        attackName = "Pale blade",
        magicName = "Chill touch",
        onHit = {status = "freeze", chance = 20, duration = 1},
        immunity = {"bleeding", "poison"}
    },
    {
        id = 57,
        name = "Ghost archer",
        spriteRow = 3,
        spriteCol = 14,            -- Order ghost's sprite, ice blue
        level = 16,
        health = 46,
        maxHealth = 46,
        mana = 0,
        maxMana = 0,
        stats = {
            strength = 10,
            agility = 13,
            dexterity = 15,
            intelligence = 6,
            vitality = 8
        },
        expReward = 42,
        goldReward = 4,
        itemDrops = {
            {name = "Health Potion", chance = 15},
            {name = "Lockpick", chance = 15}
        },
        aiPattern = "basic_physical",
        attackName = "Pale arrow",
        onHit = {status = "bleeding", chance = 25, duration = 3},
        immunity = {"bleeding", "poison"},
        tint = {170, 220, 255}
    },
    {
        id = 58,
        name = "Gargoyle",
        sheet = 2,                 -- drawn from C1Enemies2.png
        spriteRow = 0,
        spriteCol = 0,             -- Chapter 7: stone beast of the walls (own sprite)
        level = 17,
        health = 80,
        maxHealth = 80,
        mana = 0,
        maxMana = 0,
        stats = {
            strength = 16,
            agility = 6,
            dexterity = 9,
            intelligence = 4,
            vitality = 16
        },
        expReward = 50,
        goldReward = 8,
        itemDrops = {
            {name = "Stone shard", chance = 50},
            {name = "Health Potion", chance = 15}
        },
        aiPattern = "basic_physical",
        attackName = "Stone claws",
        immunity = {"bleeding", "poison", "freeze"},
        -- Hardens its stone hide
        abilities = {
            buff = {status = "shield", turns = 3, chance = 25}
        }
    },
    {
        id = 59,
        name = "Unwound breaker",
        spriteRow = 2,
        spriteCol = 6,             -- Unwound thief's sprite, iron grey
        level = 16,
        health = 62,
        maxHealth = 62,
        mana = 0,
        maxMana = 0,
        stats = {
            strength = 15,
            agility = 8,
            dexterity = 10,
            intelligence = 4,
            vitality = 11
        },
        expReward = 42,
        goldReward = 16,
        itemDrops = {
            {name = "Steel ingot", chance = 20},
            {name = "Health Potion", chance = 20}
        },
        aiPattern = "balanced",
        attackName = "Pick swing",
        tint = {175, 175, 190}
    },
    {
        id = 60,
        name = "Unwound bolter",
        spriteRow = 2,
        spriteCol = 10,            -- Smuggler's sprite, brass
        level = 16,
        health = 48,
        maxHealth = 48,
        mana = 0,
        maxMana = 0,
        stats = {
            strength = 11,
            agility = 12,
            dexterity = 15,
            intelligence = 5,
            vitality = 8
        },
        expReward = 42,
        goldReward = 14,
        itemDrops = {
            {name = "Lockpick", chance = 20},
            {name = "Health Potion", chance = 20}
        },
        aiPattern = "basic_physical",
        attackName = "Crossbow bolt",
        onHit = {status = "bleeding", chance = 25, duration = 3},
        tint = {220, 190, 130}
    },
    {
        id = 61,
        name = "Cistern leech",
        spriteRow = 2,
        spriteCol = 2,             -- River leech's sprite, black water
        level = 16,
        health = 50,
        maxHealth = 50,
        mana = 0,
        maxMana = 0,
        stats = {
            strength = 13,
            agility = 9,
            dexterity = 10,
            intelligence = 2,
            vitality = 12
        },
        expReward = 38,
        goldReward = 3,
        itemDrops = {
            {name = "Green herb", chance = 25},
            {name = "Blue herb", chance = 20}
        },
        aiPattern = "basic_physical",
        attackName = "Leech bite",
        onHit = {status = "poison", chance = 35, duration = 3},
        immunity = {"poison"},
        tint = {110, 130, 170}
    },
    {
        id = 62,
        name = "Breaker Vosk",
        spriteRow = 1,
        spriteCol = 8,             -- Chapter 7 mid boss: guard's sprite, dented brass
        level = 17,
        health = 135,
        maxHealth = 135,
        mana = 20,
        maxMana = 20,
        stats = {
            strength = 17,
            agility = 8,
            dexterity = 11,
            intelligence = 6,
            vitality = 14
        },
        expReward = 180,
        goldReward = 60,
        itemDrops = {
            {name = "Steel ingot", chance = 60},
            {name = "Health Potion", chance = 50}
        },
        aiPattern = "smart_aggressive",
        attackName = "Breaker's maul",
        tint = {205, 150, 90},
        -- Mid boss: drinks once, calls a breaker and charges like a ram
        abilities = {
            heal = {below = 0.35, amount = 0.2, uses = 1, text = "Vosk gulps a flask. His wounds close a little."},
            summon = {id = 59, chance = 25, uses = 1, text = "Vosk bellows. A breaker runs in from the tents."},
            charge = {chance = 20, power = 1.8, name = "Battering ram", text = "Vosk lowers his maul and paws the ground..."}
        }
    },
    {
        id = 63,
        name = "Bronze Lion",
        sheet = 2,
        spriteRow = 0,
        spriteCol = 2,             -- Chapter 7 boss: the keep's guardian (own sprite)
        level = 19,
        health = 210,
        maxHealth = 210,
        mana = 30,
        maxMana = 30,
        stats = {
            strength = 19,
            agility = 11,
            dexterity = 13,
            intelligence = 10,
            vitality = 16
        },
        expReward = 320,
        goldReward = 100,
        itemDrops = {
            {name = "Brass gear", chance = 80},
            {name = "Steel ingot", chance = 50}
        },
        aiPattern = "balanced",
        attackName = "Bronze claws",
        magicName = "Furnace roar",
        onHit = {status = "burn", chance = 20, duration = 2},
        immunity = {"bleeding", "poison", "freeze"},
        -- Chapter 7 boss: pounces and, at half health, its mane flares into blades
        abilities = {
            charge = {chance = 25, power = 1.8, name = "Pounce", text = "The lion crouches low, gears whirring..."},
            phase2 = {below = 0.5, buffs = {"strength", "haste"}, text = "Its mane flares into blades. The furnace in its chest roars."}
        }
    },
    {
        id = 64,
        name = "Bronze Lion",
        sheet = 2,
        spriteRow = 0,
        spriteCol = 2,             -- Same lion, half strength (the shield confuses it)
        level = 19,
        health = 140,
        maxHealth = 140,
        mana = 20,
        maxMana = 20,
        stats = {
            strength = 17,
            agility = 10,
            dexterity = 12,
            intelligence = 9,
            vitality = 14
        },
        expReward = 260,
        goldReward = 80,
        itemDrops = {
            {name = "Brass gear", chance = 70},
            {name = "Steel ingot", chance = 40}
        },
        aiPattern = "balanced",
        attackName = "Bronze claws",
        magicName = "Furnace roar",
        onHit = {status = "burn", chance = 15, duration = 2},
        immunity = {"bleeding", "poison", "freeze"},
        -- Half variant: it knows the shield, not the voice
        abilities = {
            charge = {chance = 20, power = 1.6, name = "Pounce", text = "The lion crouches low, gears whirring..."},
            phase2 = {below = 0.5, buffs = {"strength"}, text = "The lion grinds to a halt, then pounces again."}
        }
    },
    {
        id = 65,
        name = "Living gear",
        sheet = 2,                 -- drawn from C1Enemies2.png
        spriteRow = 0,
        spriteCol = 4,             -- Chapter 8: a gear that rolls and bites (own sprite)
        level = 18,
        health = 64,
        maxHealth = 64,
        mana = 0,
        maxMana = 0,
        stats = {
            strength = 15,
            agility = 13,
            dexterity = 13,
            intelligence = 4,
            vitality = 12
        },
        expReward = 48,
        goldReward = 6,
        itemDrops = {
            {name = "Spire cog", chance = 50},
            {name = "Brass gear", chance = 30}
        },
        aiPattern = "basic_physical",
        attackName = "Gear teeth",
        onHit = {status = "bleeding", chance = 20, duration = 2},
        immunity = {"bleeding", "poison"}
    },
    {
        id = 66,
        name = "Spire warden",
        spriteRow = 2,
        spriteCol = 4,             -- Iron automaton's sprite, spire steel
        level = 19,
        health = 95,
        maxHealth = 95,
        mana = 0,
        maxMana = 0,
        stats = {
            strength = 18,
            agility = 7,
            dexterity = 12,
            intelligence = 5,
            vitality = 17
        },
        expReward = 58,
        goldReward = 12,
        itemDrops = {
            {name = "Steel ingot", chance = 25},
            {name = "Spire cog", chance = 25}
        },
        aiPattern = "balanced",
        attackName = "Iron fist",
        immunity = {"bleeding", "poison"},
        tint = {150, 170, 215},
        -- Locks its plates
        abilities = {
            buff = {status = "shield", turns = 3, chance = 25}
        }
    },
    {
        id = 67,
        name = "Rime crow",
        spriteRow = 3,
        spriteCol = 8,             -- Carrion crow's sprite, ice blue
        level = 18,
        health = 50,
        maxHealth = 50,
        mana = 0,
        maxMana = 0,
        stats = {
            strength = 12,
            agility = 16,
            dexterity = 15,
            intelligence = 6,
            vitality = 9
        },
        expReward = 46,
        goldReward = 5,
        itemDrops = {
            {name = "Pilgrim token", chance = 12},
            {name = "Health Potion", chance = 15}
        },
        aiPattern = "basic_physical",
        attackName = "Ice beak",
        onHit = {status = "freeze", chance = 20, duration = 1},
        immunity = {"freeze"},
        tint = {170, 220, 255}
    },
    {
        id = 68,
        name = "Unwound sentry",
        spriteRow = 2,
        spriteCol = 6,             -- Unwound thief's sprite, night blue
        level = 19,
        health = 72,
        maxHealth = 72,
        mana = 0,
        maxMana = 0,
        stats = {
            strength = 16,
            agility = 11,
            dexterity = 13,
            intelligence = 5,
            vitality = 13
        },
        expReward = 52,
        goldReward = 18,
        itemDrops = {
            {name = "Health Potion", chance = 20},
            {name = "Lockpick", chance = 20}
        },
        aiPattern = "balanced",
        attackName = "Clock blade",
        onHit = {status = "bleeding", chance = 20, duration = 3},
        tint = {125, 145, 200}
    },
    {
        id = 69,
        name = "Unwound winder",
        spriteRow = 2,
        spriteCol = 10,            -- Smuggler's sprite, oily bronze
        level = 19,
        health = 60,
        maxHealth = 60,
        mana = 24,
        maxMana = 24,
        stats = {
            strength = 11,
            agility = 12,
            dexterity = 14,
            intelligence = 13,
            vitality = 10
        },
        expReward = 52,
        goldReward = 16,
        itemDrops = {
            {name = "Mana Potion", chance = 20},
            {name = "Spire cog", chance = 20}
        },
        aiPattern = "balanced",
        attackName = "Wrench",
        magicName = "Rewind",
        onHit = {status = "confusion", chance = 20, duration = 2},
        tint = {200, 165, 110}
    },
    {
        id = 70,
        name = "Bell wraith",
        spriteRow = 3,
        spriteCol = 6,             -- Barrow wight's sprite, bell bronze
        level = 19,
        health = 66,
        maxHealth = 66,
        mana = 30,
        maxMana = 30,
        stats = {
            strength = 10,
            agility = 12,
            dexterity = 12,
            intelligence = 16,
            vitality = 10
        },
        expReward = 54,
        goldReward = 8,
        itemDrops = {
            {name = "Mana Potion", chance = 20},
            {name = "Spirit tonic", chance = 8}
        },
        aiPattern = "balanced",
        attackName = "Cold toll",
        magicName = "Death knell",
        onHit = {status = "paralyze", chance = 15, duration = 1},
        immunity = {"bleeding", "poison"},
        tint = {225, 185, 105}
    },
    {
        id = 71,
        name = "Iron Governor",
        spriteRow = 2,
        spriteCol = 4,             -- Chapter 8 mid boss: iron automaton's sprite, red lamps
        level = 20,
        health = 180,
        maxHealth = 180,
        mana = 20,
        maxMana = 20,
        stats = {
            strength = 20,
            agility = 8,
            dexterity = 13,
            intelligence = 8,
            vitality = 18
        },
        expReward = 220,
        goldReward = 80,
        itemDrops = {
            {name = "Steel ingot", chance = 60},
            {name = "Spire cog", chance = 60}
        },
        aiPattern = "smart_aggressive",
        attackName = "Governor's fist",
        immunity = {"bleeding", "poison", "freeze"},
        tint = {225, 95, 75},
        -- Mid boss: calls living gears, crushes and locks its plates
        abilities = {
            summon = {id = 65, chance = 25, uses = 2, text = "The governor shudders. A living gear rolls off the axle."},
            charge = {chance = 20, power = 1.8, name = "Gear crush", text = "The governor's arms lock together, grinding..."},
            buff = {status = "shield", turns = 3, chance = 15}
        }
    },
    {
        id = 72,
        name = "Captain Sorrel",
        sheet = 2,                 -- drawn from C1Enemies2.png
        spriteRow = 0,
        spriteCol = 6,             -- Chapter 8 boss: the Unwound captain (own sprite)
        level = 21,
        health = 250,
        maxHealth = 250,
        mana = 30,
        maxMana = 30,
        stats = {
            strength = 21,
            agility = 15,
            dexterity = 16,
            intelligence = 10,
            vitality = 16
        },
        expReward = 360,
        goldReward = 120,
        itemDrops = {
            {name = "Health Potion", chance = 50},
            {name = "Spire cog", chance = 50}
        },
        aiPattern = "smart_aggressive",
        attackName = "Clock hands",
        magicName = "Unwind",
        onHit = {status = "bleeding", chance = 25, duration = 3},
        immunity = {"poison"},
        -- Chapter 8 boss: drinks once, strikes at midnight and, at half health, winds herself faster
        abilities = {
            heal = {below = 0.3, amount = 0.2, uses = 1, text = "Sorrel winds the key in her chest. Her wounds close."},
            charge = {chance = 20, power = 1.9, name = "Midnight", text = "Sorrel crosses her blades like clock hands at twelve..."},
            phase2 = {below = 0.5, buffs = {"strength", "haste"}, text = "Sorrel winds herself tighter. Her blades blur."}
        }
    },
    {
        id = 73,
        name = "Captain Sorrel",
        sheet = 2,                 -- drawn from C1Enemies2.png
        spriteRow = 0,
        spriteCol = 6,             -- Same captain, half strength (the spire ticks again)
        level = 21,
        health = 165,
        maxHealth = 165,
        mana = 20,
        maxMana = 20,
        stats = {
            strength = 18,
            agility = 12,
            dexterity = 14,
            intelligence = 8,
            vitality = 14
        },
        expReward = 300,
        goldReward = 100,
        itemDrops = {
            {name = "Health Potion", chance = 40},
            {name = "Spire cog", chance = 40}
        },
        aiPattern = "smart_aggressive",
        attackName = "Clock hands",
        magicName = "Unwind",
        onHit = {status = "bleeding", chance = 20, duration = 2},
        immunity = {"poison"},
        -- Half variant: every tick of the spire hurts her
        abilities = {
            charge = {chance = 15, power = 1.6, name = "Midnight", text = "Sorrel crosses her blades like clock hands at twelve..."},
            phase2 = {below = 0.5, buffs = {"strength"}, text = "Sorrel staggers at a tick, then comes on again."}
        }
    },
    {
        id = 74,
        name = "Frost wolf",
        spriteRow = 0,
        spriteCol = 6,             -- Mist wolf's sprite, snow white
        level = 21,
        health = 82,
        maxHealth = 82,
        mana = 0,
        maxMana = 0,
        stats = {
            strength = 15,
            agility = 18,
            dexterity = 15,
            intelligence = 4,
            vitality = 13
        },
        expReward = 62,
        goldReward = 8,
        itemDrops = {
            {name = "Frost pelt", chance = 40},
            {name = "Health Potion", chance = 15}
        },
        aiPattern = "basic_physical",
        attackName = "Frost fang",
        onHit = {status = "freeze", chance = 15, duration = 1},
        immunity = {"freeze"},
        tint = {215, 235, 255}
    },
    {
        id = 75,
        name = "Frozen knight",
        spriteRow = 3,
        spriteCol = 14,            -- Order ghost's sprite, ice blue: the Order's last march
        level = 22,
        health = 100,
        maxHealth = 100,
        mana = 0,
        maxMana = 0,
        stats = {
            strength = 16,
            agility = 10,
            dexterity = 14,
            intelligence = 5,
            vitality = 17
        },
        expReward = 66,
        goldReward = 10,
        itemDrops = {
            {name = "Order badge", chance = 40},
            {name = "Steel ingot", chance = 15}
        },
        aiPattern = "balanced",
        attackName = "Frozen sword",
        onHit = {status = "freeze", chance = 15, duration = 1},
        immunity = {"freeze", "poison", "bleeding"},
        tint = {150, 200, 255},
        abilities = {
            buff = {status = "shield", turns = 3, chance = 20}
        }
    },
    {
        id = 76,
        name = "Ice golem",
        sheet = 2,                 -- drawn from C1Enemies2.png
        spriteRow = 0,
        spriteCol = 8,             -- Chapter 9 guardian of the Rimeglass caves (own sprite)
        level = 23,
        health = 190,
        maxHealth = 190,
        mana = 0,
        maxMana = 0,
        stats = {
            strength = 19,
            agility = 6,
            dexterity = 12,
            intelligence = 3,
            vitality = 22
        },
        expReward = 200,
        goldReward = 70,
        itemDrops = {
            {name = "Health Potion", chance = 40},
            {name = "Diamond", chance = 15}
        },
        aiPattern = "smart_aggressive",
        attackName = "Glacier fist",
        onHit = {status = "freeze", chance = 25, duration = 1},
        immunity = {"freeze", "poison", "bleeding"},
        -- Guardian: crushes, grows a crust of ice, then splits
        abilities = {
            charge = {chance = 20, power = 1.8, name = "Avalanche", text = "The golem raises both fists. The ceiling creaks..."},
            buff = {status = "shield", turns = 3, chance = 20},
            phase2 = {below = 0.4, buffs = {"strength"}, text = "The golem cracks. Inside, blue light. It roars."}
        }
    },
    {
        id = 77,
        name = "Salamander",
        sheet = 2,                 -- drawn from C1Enemies2.png
        spriteRow = 0,
        spriteCol = 10,            -- Chapter 9 fire lizard of the Ember Fields (own sprite)
        level = 22,
        health = 88,
        maxHealth = 88,
        mana = 20,
        maxMana = 20,
        stats = {
            strength = 14,
            agility = 17,
            dexterity = 16,
            intelligence = 9,
            vitality = 13
        },
        expReward = 64,
        goldReward = 9,
        itemDrops = {
            {name = "Salamander scale", chance = 45},
            {name = "Ember salve", chance = 10}
        },
        aiPattern = "balanced",
        attackName = "Searing bite",
        magicName = "Fire spit",
        onHit = {status = "burn", chance = 25, duration = 2},
        immunity = {"burn"}
    },
    {
        id = 78,
        name = "Ember wisp",
        spriteRow = 1,
        spriteCol = 6,             -- Bog wisp's sprite, glowing ember
        level = 22,
        health = 64,
        maxHealth = 64,
        mana = 34,
        maxMana = 34,
        stats = {
            strength = 9,
            agility = 16,
            dexterity = 14,
            intelligence = 15,
            vitality = 10
        },
        expReward = 60,
        goldReward = 8,
        itemDrops = {
            {name = "Mana Potion", chance = 20},
            {name = "Spirit tonic", chance = 8}
        },
        aiPattern = "balanced",
        attackName = "Cinder touch",
        magicName = "Ash flare",
        onHit = {status = "burn", chance = 20, duration = 2},
        immunity = {"burn", "poison", "bleeding"},
        tint = {255, 150, 70}
    },
    {
        id = 79,
        name = "Unwound stoker",
        spriteRow = 2,
        spriteCol = 6,             -- Unwound thief's sprite, soot and ember
        level = 22,
        health = 92,
        maxHealth = 92,
        mana = 0,
        maxMana = 0,
        stats = {
            strength = 16,
            agility = 12,
            dexterity = 14,
            intelligence = 5,
            vitality = 15
        },
        expReward = 66,
        goldReward = 20,
        itemDrops = {
            {name = "Steel ingot", chance = 20},
            {name = "Lockpick", chance = 20}
        },
        aiPattern = "balanced",
        attackName = "Hot poker",
        onHit = {status = "burn", chance = 20, duration = 2},
        tint = {200, 110, 80}
    },
    {
        id = 80,
        name = "Obsidian Smith",
        sheet = 2,                 -- drawn from C1Enemies2.png
        spriteRow = 0,
        spriteCol = 12,            -- Chapter 9 mid boss: the masks' smith at the volcano forge (own sprite)
        level = 24,
        health = 240,
        maxHealth = 240,
        mana = 20,
        maxMana = 20,
        stats = {
            strength = 20,
            agility = 9,
            dexterity = 15,
            intelligence = 7,
            vitality = 20
        },
        expReward = 300,
        goldReward = 110,
        itemDrops = {
            {name = "Steel ingot", chance = 60},
            {name = "Salamander scale", chance = 50}
        },
        aiPattern = "smart_aggressive",
        attackName = "Black hammer",
        onHit = {status = "burn", chance = 25, duration = 2},
        immunity = {"burn", "poison"},
        -- Mid boss: calls stokers, pours molten glass and tempers its own skin
        abilities = {
            summon = {id = 79, chance = 25, uses = 2, text = "The smith bangs the anvil. A stoker runs in with a poker."},
            charge = {chance = 20, power = 1.9, name = "Molten pour", text = "The smith lifts a crucible of black glass..."},
            buff = {status = "shield", turns = 3, chance = 15}
        }
    },
    {
        id = 82,
        name = "Brass Colossus",
        sheet = 2,                 -- drawn from C1Enemies2.png
        spriteRow = 0,
        spriteCol = 14,            -- Final boss: the Heart of Ash's guardian, full strength (own sprite)
        level = 26,
        health = 320,
        maxHealth = 320,
        mana = 40,
        maxMana = 40,
        stats = {
            strength = 23,
            agility = 10,
            dexterity = 17,
            intelligence = 11,
            vitality = 22
        },
        expReward = 500,
        goldReward = 200,
        itemDrops = {
            {name = "Health Potion", chance = 60},
            {name = "Diamond", chance = 40}
        },
        aiPattern = "smart_aggressive",
        attackName = "Piston fist",
        magicName = "Ash wind",
        onHit = {status = "burn", chance = 25, duration = 2},
        immunity = {"poison", "bleeding", "freeze"},
        -- Final boss: vents, calls hounds, stamps and, at half health, opens its furnace
        abilities = {
            heal = {below = 0.3, amount = 0.15, uses = 1, text = "The Colossus draws heat from the Heart. Its plates glow."},
            summon = {id = 85, chance = 20, uses = 2, text = "A hatch opens in its chest. A cinder hound leaps out."},
            charge = {chance = 20, power = 2.0, name = "Furnace stamp", text = "The Colossus lifts one huge foot. The floor glows..."},
            phase2 = {below = 0.5, buffs = {"strength", "haste"}, text = "Its chest opens. A furnace roars inside. It moves faster."}
        }
    },
    {
        id = 83,
        name = "Brass Colossus",
        sheet = 2,                 -- drawn from C1Enemies2.png
        spriteRow = 0,
        spriteCol = 14,            -- Same Colossus, weakened (allies came to help)
        level = 26,
        health = 230,
        maxHealth = 230,
        mana = 30,
        maxMana = 30,
        stats = {
            strength = 20,
            agility = 8,
            dexterity = 15,
            intelligence = 10,
            vitality = 18
        },
        expReward = 420,
        goldReward = 170,
        itemDrops = {
            {name = "Health Potion", chance = 50},
            {name = "Diamond", chance = 30}
        },
        aiPattern = "smart_aggressive",
        attackName = "Piston fist",
        magicName = "Ash wind",
        onHit = {status = "burn", chance = 20, duration = 2},
        immunity = {"poison", "bleeding", "freeze"},
        -- Weakened variant: your allies jammed its gears
        abilities = {
            charge = {chance = 15, power = 1.7, name = "Furnace stamp", text = "The Colossus lifts one huge foot. The floor glows..."},
            phase2 = {below = 0.5, buffs = {"strength"}, text = "Its chest opens, coughing smoke. It limps on."}
        }
    },
    {
        id = 84,
        name = "Vell",
        sheet = 2,                 -- drawn from C1Enemies2.png
        spriteRow = 1,
        spriteCol = 0,             -- Final boss companion: the Clockmaker herself (own sprite)
        level = 25,
        health = 140,
        maxHealth = 140,
        mana = 60,
        maxMana = 60,
        stats = {
            strength = 11,
            agility = 15,
            dexterity = 18,
            intelligence = 19,
            vitality = 12
        },
        expReward = 300,
        goldReward = 0,
        itemDrops = {
            {name = "Mana Potion", chance = 50}
        },
        aiPattern = "smart_aggressive",
        attackName = "Winding key",
        magicName = "Rewind",
        onHit = {status = "confusion", chance = 20, duration = 2},
        immunity = {"poison"},
        -- Vell fights beside her Colossus: she rewinds her own wounds once
        abilities = {
            heal = {below = 0.4, amount = 0.25, uses = 1, text = "Vell turns her key backwards. Her wounds unhappen."},
            buff = {status = "haste", turns = 3, chance = 15}
        }
    },
    {
        id = 85,
        name = "Cinder hound",
        spriteRow = 0,
        spriteCol = 4,             -- Brass hound's sprite, red hot
        level = 23,
        health = 70,
        maxHealth = 70,
        mana = 0,
        maxMana = 0,
        stats = {
            strength = 16,
            agility = 17,
            dexterity = 15,
            intelligence = 4,
            vitality = 12
        },
        expReward = 40,
        goldReward = 0,
        itemDrops = {
            {name = "Steel ingot", chance = 10}
        },
        aiPattern = "basic_physical",
        attackName = "Hot jaws",
        onHit = {status = "burn", chance = 20, duration = 2},
        immunity = {"burn", "poison", "bleeding"},
        tint = {255, 120, 60}
    }
}

---------------------------------------------------------------------------
-- NPCs (traders and characters with a portrait). The event carries npc = "id" to draw it
-- on video1, and "shop" events carry trader = "id" to open its shop.
--   spriteCol/spriteRow: cell of frame 0 in Img/Carts/Cart1/Sprites/C1Npcs.png (16x16); frame 1
--     is spriteCol + 1, like the enemies.
--   gold: the trader's starting gold (the current one is kept in gameState.npcGold and in the
--     save). It pays with it for what the player sells; it cannot pay more than it has.
--   sellRate: fraction of the C1Data price it pays for an item (minimum 1; items with price 0 are not
--     bought). It never pays as much as it charges for that item itself.
--   stock: what it sells, with no unit limit, at its price (not the C1Data price).

-- Forge ("forge" events in Chapters): +1 to +3. Each level gives +1 DMG to a weapon or +1 DEF to
-- an armour piece (head, body or feet). Each piece is forged with its material:
--   levels: material units and gold of each level
--   materials: item of each material
--   items: material of each piece (the missing ones use `default`)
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
        -- Steel
        ["Katana"] = "steel", ["Falchion"] = "steel", ["Greatsword"] = "steel", ["Piston hammer"] = "steel",
        ["Harpoon"] = "steel", ["Marrow's blade"] = "steel", ["Order longsword"] = "steel",
        ["Wightbane"] = "iron", ["Barrow mail"] = "iron", ["Marshal's helm"] = "steel",
        ["Lion's fang"] = "steel", ["Keep halberd"] = "steel", ["Warden plate"] = "steel",
        ["Ember sword"] = "steel", ["Spark mace"] = "steel", ["Rime axe"] = "steel", ["Barbed spear"] = "steel",
        ["Steel helmet"] = "steel", ["Steel Chestplate"] = "steel", ["Steel boots"] = "steel",
        ["Warden sabatons"] = "steel", ["Warden helm"] = "steel", ["Brass cuirass"] = "steel",
        ["Clockhand"] = "steel", ["Winder's maul"] = "steel", ["Clockwork mail"] = "steel",
        ["Ashbrand"] = "steel", ["Obsidian glaive"] = "steel", ["Cinder helm"] = "steel", ["Cinder plate"] = "steel",
        ["Cinder greaves"] = "steel",
        -- Leather
        ["Leather cap"] = "leather", ["Leather coif"] = "leather", ["Leather shirt"] = "leather",
        ["Leather sandals"] = "leather", ["Leather boots"] = "leather", ["Crabshell mail"] = "leather",
        ["Ridge boots"] = "leather", ["Fur boots"] = "leather", ["Sealskin boots"] = "leather",
        ["Fur hood"] = "leather", ["Fur coat"] = "leather", ["Sealskin hood"] = "leather", ["Sealskin vest"] = "leather",
        -- Cloth
        ["Linen shirt"] = "cloth", ["Guild coat"] = "cloth", ["Lion tabard"] = "cloth",
        -- Wood
        ["Slingshot"] = "wood", ["Bow"] = "wood", ["Crossbow"] = "wood", ["Rod"] = "wood", ["Hex rod"] = "wood",
        -- The rest (knife, sword, axes, maces, spear, pick, helmets and iron pieces): iron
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
            {item = "Sewing kit", price = 20, fixed = true},
            {item = "Lockpick", price = 10, fixed = true}
        }
    },

    -- Chapter 1, the city market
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

    -- Chapter 2, the forest herbalist (Whisperwood)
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
            {item = "Viper knife", price = 120},
            {item = "Mortar", price = 12, fixed = true},
            {item = "Cooking pot", price = 18, fixed = true},
            {item = "Leather", price = 12},
            {item = "Linen", price = 12},
            {item = "Wood", price = 8},
            {item = "Fishing rod", price = 20, fixed = true}
        }
    },

    -- Chapter 3, the miners' camp (Ironhollow)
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
            {item = "Wood", price = 8},
            {item = "Lockpick", price = 9, fixed = true},
            {item = "Fishing rod", price = 22, fixed = true},
            {item = "Fur boots", price = 55},
            {item = "Fur hood", price = 45},
            {item = "Fur coat", price = 100}
        }
    },

    -- Chapter 3, the camp's old smith: forge only (does not trade)
    dunstan = {
        name = "Dunstan",
        spriteCol = 8, spriteRow = 0,
        gold = 0,
        sellRate = 0,
        stock = {}
    },

    -- Chapter 4, the innkeeper of The Copper Kettle (Gearford)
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
            {item = "Linen", price = 12},
            {item = "Lockpick", price = 8, fixed = true}
        }
    },

    -- Chapter 4, the master smith of Forge Row: forges and sells metal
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
            {item = "Wood", price = 8},
            {item = "Brass sabatons", price = 130},
            {item = "Brass helm", price = 110},
            {item = "Brass cuirass", price = 210},
            {item = "Ember sword", price = 220}
        }
    },

    -- Chapter 5, the innkeeper of the Drowned Anchor (Saltmere): shop and bed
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
            {item = "Cooking pot", price = 18, fixed = true},
            {item = "Lockpick", price = 8, fixed = true}
        }
    },

    -- Chapter 5, the harbour's shipwright and smith: forges and sells metal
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
            {item = "Sewing kit", price = 18, fixed = true},
            {item = "Fishing rod", price = 22, fixed = true},
            {item = "Sealskin boots", price = 85},
            {item = "Sealskin hood", price = 75},
            {item = "Sealskin vest", price = 130},
            {item = "Barbed spear", price = 200}
        }
    },

    -- Chapter 5, the old smuggler of the pier (father of Nessa and Tam): only talks and rows
    hobb = {
        name = "Hobb",
        spriteCol = 2, spriteRow = 1,
        gold = 0,
        sellRate = 0,
        stock = {}
    },

    -- Chapter 6, the innkeeper of The Last Lantern (Barrow Fields): shop, bed and darts
    tilda = {
        name = "Tilda",
        spriteCol = 4, spriteRow = 1,
        gold = 200,
        sellRate = 0.3,
        slots = 6,
        stock = {
            {item = "Health Potion", price = 22, weight = 20},
            {item = "Mana Potion", price = 30, weight = 15},
            {item = "Barley bread", price = 7, weight = 20},
            {item = "Peat tea", price = 8, weight = 15},
            {item = "Meat soup", price = 14},
            {item = "Cheese", price = 7},
            {item = "Turkey", price = 16},
            {item = "Green Potion", price = 26},
            {item = "Yellow Potion", price = 42},
            {item = "Lantern", price = 30, fixed = true},
            {item = "Reed mask", price = 20, fixed = true},
            {item = "Respirator", price = 45, fixed = true},
            {item = "Cooking pot", price = 18, fixed = true},
            {item = "Lockpick", price = 9, fixed = true}
        }
    },

    -- Chapter 6, Thornby's smith: forges, sets gems and sells metal
    hale = {
        name = "Hale",
        spriteCol = 6, spriteRow = 1,
        gold = 240,
        sellRate = 0.35,
        slots = 5,
        stock = {
            {item = "Barrow mail", price = 230},
            {item = "Hex rod", price = 210},
            {item = "Steel helmet", price = 120},
            {item = "Steel ingot", price = 55, weight = 15},
            {item = "Iron ingot", price = 25},
            {item = "Leather", price = 12},
            {item = "Topaz", price = 60},
            {item = "Emerald", price = 60},
            {item = "Anvil", price = 50, fixed = true},
            {item = "Jeweler's kit", price = 45, fixed = true},
            {item = "Mortar", price = 12, fixed = true}
        }
    },

    -- Chapter 6, the sexton of the Lion Chapel: only talks
    marten = {
        name = "Marten",
        spriteCol = 8, spriteRow = 1,
        gold = 0,
        sellRate = 0,
        stock = {}
    },

    -- Chapter 7, the shepherd of Hollin's Hut (Lionsgate Keep): shop, bed and darts
    wenna = {
        name = "Wenna",
        spriteCol = 10, spriteRow = 1,
        gold = 220,
        sellRate = 0.3,
        slots = 6,
        stock = {
            {item = "Health Potion", price = 24, weight = 20},
            {item = "Mana Potion", price = 32, weight = 15},
            {item = "Goat cheese", price = 8, weight = 20},
            {item = "Mutton stew", price = 15, weight = 15},
            {item = "Barley bread", price = 7},
            {item = "Yellow Potion", price = 44},
            {item = "Spirit tonic", price = 48},
            {item = "Leather", price = 12},
            {item = "Blue herb", price = 6},
            {item = "Fur cloak", price = 45, fixed = true},
            {item = "Lantern", price = 30, fixed = true},
            {item = "Cooking pot", price = 18, fixed = true},
            {item = "Mortar", price = 12, fixed = true},
            {item = "Lockpick", price = 9, fixed = true}
        }
    },

    -- Chapter 7, the ghost quartermaster of the Armory: forges, sets gems and sells Order stock
    gage = {
        name = "Gage",
        spriteCol = 12, spriteRow = 1,
        gold = 260,
        sellRate = 0.35,
        slots = 5,
        stock = {
            {item = "Keep halberd", price = 270},
            {item = "Order longsword", price = 250},
            {item = "Barrow mail", price = 220},
            {item = "Steel helmet", price = 120},
            {item = "Steel boots", price = 110},
            {item = "Warden sabatons", price = 200},
            {item = "Warden helm", price = 190},
            {item = "Spark mace", price = 260},
            {item = "Steel ingot", price = 55, weight = 15},
            {item = "Iron ingot", price = 25},
            {item = "Wood", price = 10},
            {item = "Sapphire", price = 60},
            {item = "Ruby", price = 60},
            {item = "Anvil", price = 50, fixed = true},
            {item = "Jeweler's kit", price = 45, fixed = true},
            {item = "Lockpick", price = 9, fixed = true}
        }
    },

    -- Chapter 7, the ghost sergeant of the Barracks: only talks (the three trials)
    brannoc = {
        name = "Brannoc",
        spriteCol = 14, spriteRow = 1,
        gold = 0,
        sellRate = 0,
        stock = {}
    },

    -- Chapter 8, the innkeeper of the Stopped Clock (Tickhollow): shop, bed and darts
    mirren = {
        name = "Mirren",
        spriteCol = 0, spriteRow = 2,
        gold = 240,
        sellRate = 0.3,
        slots = 6,
        stock = {
            {item = "Health Potion", price = 25, weight = 20},
            {item = "Mana Potion", price = 33, weight = 15},
            {item = "Pilgrim bread", price = 11, weight = 20},
            {item = "Hot cider", price = 17, weight = 15},
            {item = "Mutton stew", price = 16},
            {item = "Spirit tonic", price = 48},
            {item = "Yellow Potion", price = 45},
            {item = "Apple", price = 9},
            {item = "Yellow herb", price = 7},
            {item = "Fur cloak", price = 45, fixed = true},
            {item = "Lantern", price = 30, fixed = true},
            {item = "Cooking pot", price = 18, fixed = true},
            {item = "Glass jar", price = 4, fixed = true},
            {item = "Lockpick", price = 10, fixed = true}
        }
    },

    -- Chapter 8, the old clockmaker of Tickhollow: forges, sets gems and sells clockwork
    oswin = {
        name = "Oswin",
        spriteCol = 2, spriteRow = 2,
        gold = 300,
        sellRate = 0.35,
        slots = 5,
        stock = {
            {item = "Rime axe", price = 310},
            {item = "Winder's maul", price = 290},
            {item = "Keep halberd", price = 260},
            {item = "Warden helm", price = 195},
            {item = "Steel Chestplate", price = 170},
            {item = "Steel ingot", price = 55, weight = 15},
            {item = "Spire cog", price = 30, weight = 10},
            {item = "Topaz", price = 60},
            {item = "Sapphire", price = 60},
            {item = "Emerald", price = 70},
            {item = "Anvil", price = 50, fixed = true},
            {item = "Jeweler's kit", price = 45, fixed = true},
            {item = "Lockpick", price = 10, fixed = true}
        }
    },

    -- Chapter 8, Vell's automaton clerk in the Archive: only talks (the music box)
    quill = {
        name = "Quill",
        spriteCol = 4, spriteRow = 2,
        gold = 0,
        sellRate = 0,
        stock = {}
    },

    -- Chapter 9, the trapper of Frostfang Pass: shop, a fire and the wolves
    hesk = {
        name = "Hesk",
        spriteCol = 6, spriteRow = 2,
        gold = 260,
        sellRate = 0.35,
        slots = 5,
        stock = {
            {item = "Health Potion", price = 26, weight = 20},
            {item = "Hot cider", price = 18, weight = 15},
            {item = "Pilgrim bread", price = 12, weight = 15},
            {item = "Mutton stew", price = 16},
            {item = "Fur boots", price = 70},
            {item = "Fur hood", price = 60},
            {item = "Frost pelt", price = 30, weight = 5},
            {item = "Fur cloak", price = 45, fixed = true},
            {item = "Lantern", price = 30, fixed = true},
            {item = "Lockpick", price = 11, fixed = true}
        }
    },

    -- Chapter 9, the keeper of the bathhouse at the Steam Vents: shop, bed and games
    yrsa = {
        name = "Yrsa",
        spriteCol = 8, spriteRow = 2,
        gold = 300,
        sellRate = 0.3,
        slots = 6,
        stock = {
            {item = "Health Potion", price = 25, weight = 20},
            {item = "Mana Potion", price = 33, weight = 15},
            {item = "Vent egg", price = 15, weight = 20},
            {item = "Ember salve", price = 38, weight = 15},
            {item = "Spirit tonic", price = 48},
            {item = "Lion's draught", price = 58},
            {item = "Yellow Potion", price = 45},
            {item = "Red herb", price = 6},
            {item = "Respirator", price = 40, fixed = true},
            {item = "Mortar", price = 20, fixed = true},
            {item = "Glass jar", price = 4, fixed = true},
            {item = "Cooking pot", price = 18, fixed = true}
        }
    },

    -- Chapter 9, the old smith at the Steam Vents: forges, sets gems and sells his work
    brask = {
        name = "Brask",
        spriteCol = 10, spriteRow = 2,
        gold = 340,
        sellRate = 0.35,
        slots = 5,
        stock = {
            {item = "Obsidian glaive", price = 370},
            {item = "Cinder helm", price = 235},
            {item = "Cinder greaves", price = 245},
            {item = "Winder's maul", price = 280},
            {item = "Rime axe", price = 300},
            {item = "Steel ingot", price = 55, weight = 15},
            {item = "Salamander scale", price = 30, weight = 10},
            {item = "Ruby", price = 65},
            {item = "Diamond", price = 120},
            {item = "Anvil", price = 50, fixed = true},
            {item = "Jeweler's kit", price = 45, fixed = true},
            {item = "Lockpick", price = 11, fixed = true}
        }
    }
}

---------------------------------------------------------------------------

-- GEM SOCKETING (Chapters:HandleSocket): one gem per weapon or armor piece, its tag is added
-- to the piece (Player:GemTag). A new gem destroys the old one.
-- Armour sets: wearing 2 or 3 pieces (item field set = id) adds the tags of each tier reached
-- (Player:RefreshSets). "RESIST x" halves the chance of status x, "IMMUNE x" blocks it.
C1Data.sets = {
    fur = {name = "Fur set", pieces = {"Fur hood", "Fur coat", "Fur boots"},
        bonus = {[2] = {"RESIST freeze"}, [3] = {"IMMUNE freeze", "2 VIT"}}},
    sealskin = {name = "Sealskin set", pieces = {"Sealskin hood", "Sealskin vest", "Sealskin boots"},
        bonus = {[2] = {"3 DODGE"}, [3] = {"IMMUNE poison", "FILTER", "2 SPEED"}}},
    brass = {name = "Brass set", pieces = {"Brass helm", "Brass cuirass", "Brass sabatons"},
        bonus = {[2] = {"COOL"}, [3] = {"IMMUNE burn", "2 STR"}}},
    warden = {name = "Warden set", pieces = {"Warden helm", "Warden plate", "Warden sabatons"},
        bonus = {[2] = {"RESIST paralyze", "2 MDEF"}, [3] = {"IMMUNE paralyze", "IMMUNE confusion", "LIGHT", "1 STR"}}},
    cinder = {name = "Cinder set", pieces = {"Cinder helm", "Cinder plate", "Cinder greaves"},
        bonus = {[2] = {"COOL", "1 STR"}, [3] = {"IMMUNE burn", "RESIST freeze", "2 VIT"}}},
}

C1Data.gems = {
    ["Ruby"] = "2 STR",
    ["Emerald"] = "2 AGI",
    ["Sapphire"] = "2 DEX",
    ["Amethyst"] = "2 INT",
    ["Topaz"] = "2 VIT",
    ["Sea pearl"] = "2 MDEF",
    ["Diamond"] = "2 DMG",
}

-- Colour of each gem's star on socketed items (Utils:DrawGemStar), {r, g, b} from Resurrect 64
C1Data.gemColors = {
    ["Ruby"] = {232, 59, 59},
    ["Emerald"] = {30, 188, 115},
    ["Sapphire"] = {77, 155, 230},
    ["Amethyst"] = {168, 132, 243},
    ["Topaz"] = {249, 194, 43},
    ["Sea pearl"] = {199, 220, 208},
    ["Diamond"] = {143, 211, 255},
}

-- FISHING (Minigame.lua): three spots, each with its species and junk.
--   fish[name] = {weight = chance, size = {min, max} in cm, speed = fish speed, rest = {a, b} s}
--   Bigger catches swim faster and rest less (see PickCatch).
C1Data.fishing = {
    spots = {
        {id = "brook", name = "Whisperwood brook", fish = {"Trout", "Perch", "Pike"}, junk = {{"Old boot", 2}}},
        {id = "cavelake", name = "Flooded shaft", fish = {"Cave fish", "Glowfin", "Blind gar"}, junk = {{"Old boot", 1}}},
        {id = "docks", name = "Saltmere docks", fish = {"Herring", "Eel", "Sturgeon"},
            junk = {{"Crab shell", 3}, {"Sea pearl", 0.6}, {"Old boot", 2}}},
        {id = "icehole", name = "Mirror Lake", fish = {"Ice char", "Glass perch", "Lake king"},
            junk = {{"Order badge", 1}, {"Old boot", 1}}},
    },
    fish = {
        ["Trout"] = {weight = 5, size = {20, 45}, speed = 20, rest = {0.5, 1.3}},
        ["Perch"] = {weight = 4, size = {15, 35}, speed = 24, rest = {0.4, 1.1}},
        ["Pike"] = {weight = 2, size = {50, 110}, speed = 30, rest = {0.3, 0.9}},
        ["Cave fish"] = {weight = 5, size = {10, 25}, speed = 22, rest = {0.4, 1.2}},
        ["Glowfin"] = {weight = 3, size = {12, 30}, speed = 28, rest = {0.35, 1.0}},
        ["Blind gar"] = {weight = 1.5, size = {60, 140}, speed = 34, rest = {0.25, 0.8}},
        ["Herring"] = {weight = 6, size = {18, 32}, speed = 24, rest = {0.4, 1.1}},
        ["Eel"] = {weight = 3, size = {40, 90}, speed = 30, rest = {0.3, 0.9}},
        ["Sturgeon"] = {weight = 1, size = {90, 200}, speed = 36, rest = {0.2, 0.7}},
        ["Ice char"] = {weight = 5, size = {20, 50}, speed = 26, rest = {0.4, 1.1}},
        ["Glass perch"] = {weight = 3, size = {15, 35}, speed = 32, rest = {0.3, 0.9}},
        ["Lake king"] = {weight = 1, size = {100, 220}, speed = 40, rest = {0.2, 0.6}},
    },
    junk = {
        ["Old boot"] = {speed = 10, rest = {0.8, 1.6}},
        ["Crab shell"] = {speed = 14, rest = {0.6, 1.3}},
        ["Sea pearl"] = {speed = 38, rest = {0.2, 0.6}},
        ["Order badge"] = {speed = 12, rest = {0.7, 1.4}},
    },
}

-- LOOT CHESTS (Loot.lua): gold = {min, max}, `always` items, then `rolls` weighted picks.
C1Data.loot = {
    catacomb_chest = {gold = {20, 40}, rolls = 2,
        always = {{"Health Potion", 1}},
        items = {{item = "Ruby", weight = 2}, {item = "Topaz", weight = 2}, {item = "Silver ore", weight = 3, qty = {1, 2}}, {item = "Mana Potion", weight = 3}, {item = "Lockpick", weight = 2, qty = {1, 2}}}},
    hollow_chest = {gold = {30, 60}, rolls = 2,
        always = {{"Green Potion", 1}},
        items = {{item = "Emerald", weight = 3}, {item = "Amethyst", weight = 2}, {item = "Moonmoss", weight = 3, qty = {1, 3}}, {item = "Silver ingot", weight = 1}, {item = "Yellow Potion", weight = 2}}},
    mine_chest = {gold = {50, 90}, rolls = 3,
        always = {{"Blackiron ore", 2}},
        items = {{item = "Sapphire", weight = 2}, {item = "Ruby", weight = 2}, {item = "Gold ore", weight = 3, qty = {1, 2}}, {item = "Steel ingot", weight = 2}, {item = "Diamond", weight = 0.5}}},
    guild_vault = {gold = {90, 150}, rolls = 3,
        always = {{"Brass gear", 2}},
        items = {{item = "Gold ingot", weight = 2}, {item = "Diamond", weight = 1}, {item = "Sapphire necklace", weight = 0.5}, {item = "Steel ingot", weight = 3}, {item = "Topaz", weight = 3}}},
    wreck_chest = {gold = {120, 200}, rolls = 3,
        always = {{"Sea pearl", 1}},
        items = {{item = "Diamond", weight = 1.5}, {item = "Emerald necklace", weight = 0.5}, {item = "Gold ingot", weight = 3}, {item = "Yellow Potion", weight = 3, qty = {1, 2}}, {item = "Amethyst", weight = 3}}},
    barrow_chest = {gold = {100, 170}, rolls = 3,
        always = {{"Bronze plate", 1}},
        items = {{item = "Topaz", weight = 3}, {item = "Ruby", weight = 2}, {item = "Topaz necklace", weight = 0.5}, {item = "Silver ingot", weight = 2}, {item = "Grave dust", weight = 3, qty = {1, 2}}}},
    dig_chest = {gold = {140, 220}, rolls = 3,
        always = {{"Steel ingot", 1}},
        items = {{item = "Diamond", weight = 1}, {item = "Gold ingot", weight = 3}, {item = "Lion's draught", weight = 2}, {item = "Lockpick", weight = 3, qty = {1, 3}}, {item = "Emerald", weight = 2}}},
    keep_chest = {gold = {150, 230}, rolls = 3,
        always = {{"Steel ingot", 1}},
        items = {{item = "Diamond", weight = 1}, {item = "Gold ingot", weight = 3}, {item = "Ruby", weight = 2}, {item = "Lockpick", weight = 3, qty = {1, 3}}, {item = "Spirit tonic", weight = 2}}},
    tower_chest = {gold = {130, 210}, rolls = 3,
        always = {{"Spirit tonic", 1}},
        items = {{item = "Sapphire", weight = 2}, {item = "Amethyst", weight = 2}, {item = "Silver ingot", weight = 2}, {item = "Yellow Potion", weight = 3, qty = {1, 2}}, {item = "Sapphire necklace", weight = 0.5}}},
    spire_chest = {gold = {160, 240}, rolls = 3,
        always = {{"Pilgrim token", 1}},
        items = {{item = "Diamond", weight = 1}, {item = "Gold ingot", weight = 3}, {item = "Hot cider", weight = 3, qty = {1, 2}}, {item = "Lockpick", weight = 3, qty = {1, 3}}, {item = "Topaz", weight = 2}}},
    bell_chest = {gold = {170, 260}, rolls = 3,
        always = {{"Spire cog", 1}},
        items = {{item = "Diamond", weight = 1}, {item = "Emerald", weight = 2}, {item = "Spirit tonic", weight = 2}, {item = "Silver ingot", weight = 2}, {item = "Lion's draught", weight = 2}}},
    rime_chest = {gold = {190, 280}, rolls = 3,
        always = {{"Hot cider", 1}},
        items = {{item = "Diamond", weight = 1.5}, {item = "Gold ingot", weight = 3}, {item = "Sapphire", weight = 2}, {item = "Lockpick", weight = 3, qty = {1, 3}}, {item = "Spirit tonic", weight = 2}}},
    forge_chest = {gold = {210, 300}, rolls = 3,
        always = {{"Cinder plate", 1}, {"Salamander scale", 1}},
        items = {{item = "Diamond", weight = 1.5}, {item = "Ruby", weight = 3}, {item = "Steel ingot", weight = 3, qty = {1, 2}}, {item = "Ember salve", weight = 2}, {item = "Lion's draught", weight = 2}}},
}

-- BOUNTY BOARDS (Bounty.lua): up to 3 notices each; hunts (enemy) and deliveries (item, from
-- the drops of the zone's monsters).
C1Data.bounties = {
    gearford = {title = "Gearford watch", list = {
        {id = "b_leech", enemy = "River leech", count = 4, gold = 60, exp = 30},
        {id = "b_crawler", enemy = "Slag crawler", count = 3, gold = 80, exp = 40},
        {id = "b_gears", item = "Brass gear", count = 3, gold = 75, exp = 35},   -- brass hounds, automatons
    }},
    saltmere = {title = "Harbor guard", list = {
        {id = "b_silver", item = "Silver ore", count = 2, gold = 80, exp = 40},  -- drowned sailors
        {id = "b_sailor", enemy = "Drowned sailor", count = 3, gold = 100, exp = 50},
        {id = "b_smuggler", enemy = "Smuggler", count = 2, gold = 110, exp = 55},
    }},
    barrow = {title = "Moor wardens", list = {
        {id = "b_wight", enemy = "Barrow wight", count = 3, gold = 120, exp = 60},
        {id = "b_crow", enemy = "Carrion crow", count = 4, gold = 110, exp = 55},
        {id = "b_dust", item = "Grave dust", count = 3, gold = 100, exp = 50},  -- wights, crows, corpse lights
    }},
    keep = {title = "Ridge herders", list = {
        {id = "b_breaker", enemy = "Unwound breaker", count = 3, gold = 130, exp = 65},
        {id = "b_gargoyle", enemy = "Gargoyle", count = 3, gold = 140, exp = 70},
        {id = "b_shard", item = "Stone shard", count = 3, gold = 120, exp = 60},  -- gargoyles on the ramparts
    }},
    spire = {title = "Tickhollow clocks", list = {
        {id = "b_livegear", enemy = "Living gear", count = 4, gold = 150, exp = 75},
        {id = "b_rimecrow", enemy = "Rime crow", count = 3, gold = 140, exp = 70},
        {id = "b_cog", item = "Spire cog", count = 3, gold = 130, exp = 65},  -- living gears, wardens
    }},
    north = {title = "Bathhouse wall", list = {
        {id = "b_frostwolf", enemy = "Frost wolf", count = 4, gold = 170, exp = 85},
        {id = "b_salamander", enemy = "Salamander", count = 3, gold = 180, exp = 90},
        {id = "b_scale", item = "Salamander scale", count = 3, gold = 160, exp = 80},  -- salamanders
    }},
}

---------------------------------------------------------------------------

return C1Data