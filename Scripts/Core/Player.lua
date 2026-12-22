-- imports
local Utils = require("/Scripts/UI/Utils.lua")
local BD = require("/Scripts/Data/BD.lua")
local Lang = require("/Scripts/Core/Lang.lua")
local Sound = require("/Scripts/Core/Sound.lua")
-- local items = require("Items.lua")
-- local skills = require("Skills.lua")

---------------------------------------------------------------------------
-- Player class

local Player = {}

function Player:new(chapter, subChapter, gold, name, level, exp, expToNextLevel, points, skillPoints, hunger, sleepyness, health, maxHealth, mana, maxMana, baseStats, equipment, inventory, skills, selectedSkills)
    local obj = {
        chapter = chapter,
        subChapter = subChapter,

        gold = gold,

        name = name or "Unknown",
        level = level or 1,
        exp = exp or 0,
        expToNextLevel = expToNextLevel or CalculateExpToNextLevel(level or 1),
        points = points or 0,
        skillPoints = skillPoints or 0,

        hunger = hunger,
        sleepyness = sleepyness,

        health = health,
        maxHealth = maxHealth,
        mana = mana,
        maxMana = maxMana,

        baseStats = {
            strength = baseStats[1],
            agility = baseStats[2],
            dexterity = baseStats[3],
            intelligence = baseStats[4],
            vitality = baseStats[5],
        },
        
        stats = {
            strength = baseStats[1],
            agility = baseStats[2],
            dexterity = baseStats[3],
            intelligence = baseStats[4],
            vitality = baseStats[5],
        },

        subStats = {
            attack = 0,
            mAttack = 0,
            defense = 0,
            mDefense = 0,
            speed = 0,
            dodge = 0,

            hit = 0,
            crit = 0,
            healthRegen = 0,
            manaRegen = 0,
            hungerDecay = 0,
            sleepDecay = 0,
        },

        equipmentStatBonuss = {
            strength = 0,
            agility = 0,
            dexterity = 0,
            intelligence = 0,
            vitality = 0,

            attack = 0,
            mAttack = 0,
            defense = 0,
            mDefense = 0,
            speed = 0,
            dodge = 0,

            hit = 0,
            crit = 0,
            healthRegen = 0,
            manaRegen = 0,
            hungerDecay = 0,
            sleepDecay = 0,
        },

        equipment = {
            lHand = equipment.lHand or nil,
            head = equipment.head or nil,
            rHand = equipment.rHand or nil,
            accesory1 = equipment.accesory1 or nil,
            accesory2 = equipment.accesory2 or nil,
            body = equipment.body or nil,
            feet = equipment.feet or nil,
        },

        inventory = inventory or {},
        
        skills = skills or {},
        selectedSkills = selectedSkills or {},

        recipes = {},
        
        -- Forge upgrades: forge[item name] = level (1..3). Goes by item type
        -- (all "Sword"s share a level) and is saved with the game (data.forge)
        forge = {},

        -- Socketed gems: gems[item name] = gem name (BD.gems gives its effect).
        -- Like the forge, goes by item type and is saved (data.gems)
        gems = {},

        -- Armour sets (BD.sets): bonus tags applied now and the tier reached per set
        setBonusTags = {},
        setTiers = {},

        -- Status effects
        immunity = {},      -- Player never has immunities by default
        buffs = {},         -- Active buffs
        debuffs = {},       -- Active debuffs

        hitTimer = 0,       -- > 0: red border on the main screen on taking damage
        missTimer = 0       -- > 0: an enemy just missed: "Dodged!" on the HUD bar (Utils:PrintDodge)
    }
    setmetatable(obj, self)
    self.__index = self
    return obj
end

---------------------------------------------------------------------------
-- health

function Player:plusHealth(health)
    if (self.health + health > self.maxHealth) then
        self.health = self.maxHealth
    else
        self.health = self.health + health
    end
end

function Player:minusHealth(health)
    if health > 0 then
        self.hitTimer = 0.3
    end
    if (self.health - health < 0) then
        self.health = 0
    else
        self.health = self.health - health
    end
end

function Player:plusMaxHealth(health)
    if (self.maxHealth + health > 100) then
        self.maxHealth = 100
    else
        self.maxHealth = self.maxHealth + health
    end
end

---------------------------------------------------------------------------
-- mana (same pattern as health)

function Player:plusMana(mana)
    if (self.mana + mana > self.maxMana) then
        self.mana = self.maxMana
    else
        self.mana = self.mana + mana
    end
end

function Player:plusMaxMana(mana)
    if (self.maxMana + mana > 100) then
        self.maxMana = 100
    else
        self.maxMana = self.maxMana + mana
    end
    -- processEquipEffects calls it with a negative value when unequipping
    if self.mana > self.maxMana then
        self.mana = self.maxMana
    end
end

---------------------------------------------------------------------------
-- lvl up

-- Returns how many levels were gained (0 if none)
function Player:addExp(expGained)
    self.exp = self.exp + expGained
    local levelsGained = 0

    -- While there is enough XP to level up
    while self.exp >= self.expToNextLevel and self.level < 20 do
        self.exp = self.exp - self.expToNextLevel
        self.level = self.level + 1
        levelsGained = levelsGained + 1

        -- Grant stat points
        self.points = self.points + 2

        -- Grant skill points
        self.skillPoints = self.skillPoints + 1

        -- Bonus every 5 levels
        if self.level % 5 == 0 then
            self.points = self.points + 2
        end

        -- More max health and mana
        self:plusMaxHealth(5)
        self:plusMaxMana(3)

        self.expToNextLevel = CalculateExpToNextLevel(self.level)
    end

    -- Levelling up heals fully
    if levelsGained > 0 then
        self.health = self.maxHealth
        self.mana = self.maxMana
    end

    return levelsGained
end

function CalculateExpToNextLevel(currentLevel)
    if currentLevel >= 20 then return 9999 end  -- Hard limit
    -- 6*L^2 + 28: 34 EXP for level 2, ~1950 in total for level 10 and ~15300 for level 20.
    -- Tuned so the player ends each chapter about level with its foes (see rg-content)
    return math.floor(6 * currentLevel * currentLevel + 28)
end

---------------------------------------------------------------------------
-- stats

-- stats = baseStats + gear bonus: only the difference is added so the bonus is not lost
function Player:plusStat(stat, value)
    local old = self.baseStats[stat]
    self.baseStats[stat] = math.min(99, old + value)
    self.stats[stat] = self.stats[stat] + (self.baseStats[stat] - old)
end

function Player:plusPoints(points)
    if (self.points + points > 100) then
        self.points = 100
    else
        self.points = self.points + points
    end
end

function Player:minusPoints(points)
    if (self.points - points < 0) then
        self.points = 0
    else
        self.points = self.points - points
    end
end

function Player:updateSubStats()
    -- Direct reference to the base stats for readability
    local str = self.stats.strength
    local agi = self.stats.agility
    local dex = self.stats.dexterity
    local int = self.stats.intelligence
    local vit = self.stats.vitality

    -- Calcular stats base
    local baseAttack = (1 * str) + (0.5 * agi) + self.equipmentStatBonuss.attack
    local baseMAttack = (1 * int) + (0.5 * dex) + self.equipmentStatBonuss.mAttack
    local baseDef = (1 * vit) + self.equipmentStatBonuss.defense
    local baseMDef = (1 * vit) + (0.5 * int) + self.equipmentStatBonuss.mDefense
    local baseSpeed = (1 * agi) + (0.5 * dex) + self.equipmentStatBonuss.speed
    local baseDodge = (0.5 * agi) + (0.5 * dex) + self.equipmentStatBonuss.dodge
    local baseHit = (1 * dex) + self.equipmentStatBonuss.hit
    local baseCrit = (0.5 * str) + (0.5 * dex) + self.equipmentStatBonuss.crit

    -- Passives that grow with the player (statPercent: Brute Force, Sharp Mind)
    local percent = self:PassivePercent()
    baseAttack = baseAttack * (1 + (percent.attack or 0) / 100)
    baseMAttack = baseMAttack * (1 + (percent.mAttack or 0) / 100)
    
    -- Apply BUFFS
    if self.buffs then
        -- Strength: +40% ATK
        if self.buffs.strength and self.buffs.strength > 0 then
            baseAttack = baseAttack * 1.4
        end
        
        -- Berserk: +60% ATK, -40% DEF
        if self.buffs.berserk and self.buffs.berserk > 0 then
            baseAttack = baseAttack * 1.6
            baseDef = baseDef * 0.6
        end
        
        -- Haste: +30% Dodge, +15% Crit
        if self.buffs.haste and self.buffs.haste > 0 then
            baseDodge = baseDodge * 1.3
            baseCrit = baseCrit * 1.15
        end
        
        -- Focus: +50% Hit (changed from 100%), +30% mATK
        if self.buffs.focus and self.buffs.focus > 0 then
            baseHit = baseHit * 1.5
            baseMAttack = baseMAttack * 1.3
        end
    end
    
    -- Apply DEBUFFS
    if self.debuffs then
        -- Burn: -30% DEF
        if self.debuffs.burn and self.debuffs.burn > 0 then
            baseDef = baseDef * 0.7
        end
    end

    -- Full update of every subStat
    self.subStats = {
        attack = baseAttack,
        mAttack = baseMAttack,
        defense = baseDef,
        mDefense = baseMDef,
        speed = baseSpeed,
        dodge = baseDodge,
        hit = baseHit,
        crit = baseCrit,
        healthRegen = (0.5 * vit) + self.equipmentStatBonuss.healthRegen,
        manaRegen = (0.5 * int) + self.equipmentStatBonuss.manaRegen,
        hungerDecay = (0.25 * str) + (0.25 * agi) + self.equipmentStatBonuss.hungerDecay,
        sleepDecay = (0.25 * str) + (0.25 * agi) + self.equipmentStatBonuss.sleepDecay
    }
end

---------------------------------------------------------------------------
-- equipmen

-- quiet = true: no log line if a set bonus turns on (loading a game)
function Player:equipItem(itemName, slot, quiet)
    local itemData = Utils:GetItemData(itemName)
    if not itemData then
        return
    end

    -- Check the slot is valid
    local validSlots = {
        ["lHand"] = "weapon",
        ["rHand"] = "weapon",
        ["head"] = "armor",
        ["body"] = "armor",
        ["feet"] = "armor",
        ["accesory1"] = "armor",
        ["accesory2"] = "armor"
    }

    if validSlots[slot] ~= itemData.type then
        return
    end

    -- Two handed weapons: take one hand and leave the other empty.
    -- Equipping something in one hand while the other holds a two handed weapon also empties it.
    if slot == "lHand" or slot == "rHand" then
        local otherSlot = (slot == "lHand") and "rHand" or "lHand"
        local otherName = self.equipment[otherSlot]
        local otherData = otherName and Utils:GetItemData(otherName)
        if otherData and (itemData.subType == "twoHanded" or otherData.subType == "twoHanded") then
            self:unequipItem(otherSlot)
        end
    end

    -- Unequip the current item if there is one
    if self.equipment[slot] then
        local oldItemData = Utils:GetItemData(self.equipment[slot])
        if oldItemData then
            self:removeEquipEffects(oldItemData)
        end
    end

    -- Equip the new item
    self.equipment[slot] = itemName
    self:applyEquipEffects(itemData)
    self:removeItemFromInventory(itemName, 1)
    self:RefreshSets(not quiet)
end

function Player:unequipItem(slot)
    local itemName = self.equipment[slot]
    if not itemName then
        return
    end

    local itemData = Utils:GetItemData(itemName)
    if itemData then
        self:removeEquipEffects(itemData)
    end

    self.equipment[slot] = nil
    self:addItemToInventory(itemName, 1)
    self:RefreshSets(false)
end

---------------------------------------------------------------------------
-- armour sets (BD.sets): wearing 2 or 3 pieces of a set adds its bonus tags

-- Set of an item and how many of its pieces are equipped (nil if it has no set)
function Player:SetOf(itemData)
    local set = itemData and itemData.set and (BD.sets or {})[itemData.set]
    if not set then return nil end
    local worn = 0
    for _, piece in ipairs(set.pieces or {}) do
        for _, name in pairs(self.equipment or {}) do
            if name == piece then worn = worn + 1; break end
        end
    end
    return set, worn, #(set.pieces or {})
end

-- Removes the old set bonuses and applies the ones the current gear reaches. announce:
-- logs each set whose tier went up
function Player:RefreshSets(announce)
    local function neg(v) return -v end
    local function pos(v) return v end
    if self.setBonusTags and #self.setBonusTags > 0 then
        self:processEquipEffects({effectTags = self.setBonusTags}, neg)
    end
    local tags, tiers = {}, {}
    for id, set in pairs(BD.sets or {}) do
        local worn = 0
        for _, piece in ipairs(set.pieces or {}) do
            for _, name in pairs(self.equipment or {}) do
                if name == piece then worn = worn + 1; break end
            end
        end
        local tier = 0
        for n, bonus in pairs(set.bonus or {}) do
            if worn >= n then
                for _, t in ipairs(bonus) do table.insert(tags, t) end
                if n > tier then tier = n end
            end
        end
        if tier > 0 then tiers[id] = tier end
        if announce and tier > ((self.setTiers or {})[id] or 0) then
            Utils:AddLogEntry(log, logIcons, 1, 0, Lang:F("%s (%s/%s): %s", Lang:T(set.name), worn, #set.pieces, Lang:Tags(set.bonus[tier])))
            Sound:Seq("upgrade")
        end
    end
    self.setBonusTags = tags
    self.setTiers = tiers
    if #tags > 0 then
        self:processEquipEffects({effectTags = tags}, pos)
    else
        self:updateSubStats()
    end
end

-- Chance multiplier of a status on the player (1 = normal, 0 = immune): every "RESIST x"
-- tag of the gear or the sets halves it and an "IMMUNE x" tag blocks it
function Player:StatusResist(status)
    local mult = 1
    local function check(t)
        if t == "IMMUNE "..status then mult = 0
        elseif t == "RESIST "..status then mult = mult * 0.5 end
    end
    for _, itemName in pairs(self.equipment or {}) do
        local data = Utils:GetItemData(itemName)
        for _, t in ipairs(data and data.effectTags or {}) do check(t) end
    end
    for _, t in ipairs(self.setBonusTags or {}) do check(t) end
    return mult
end


function Player:applyEquipEffects(itemData)
    self:processEquipEffects(itemData, function(value, stat)
        return value
    end)
end

function Player:removeEquipEffects(itemData)
    self:processEquipEffects(itemData, function(value, stat)
        return -value
    end)
end

function Player:processEquipEffects(itemData, operation)
    if not itemData or not itemData.effectTags then return end
    
    -- Mapping of effects to properties and operations
    local effectHandlers = {
        -- Stats base
        { pattern = "(%d+) STR",     field = "stats.strength" },
        { pattern = "(%d+) AGI",     field = "stats.agility" },
        { pattern = "(%d+) DEX",     field = "stats.dexterity" },
        { pattern = "(%d+) INT",     field = "stats.intelligence" },
        { pattern = "(%d+) VIT",     field = "stats.vitality" },
        
        -- SubStats
        { pattern = "(%d+) DMG",     field = "equipmentStatBonuss.attack" },
        { pattern = "(%d+) MATK",    field = "equipmentStatBonuss.mAttack" },
        { pattern = "(%d+) DEF",     field = "equipmentStatBonuss.defense" },
        { pattern = "(%d+) MDEF",    field = "equipmentStatBonuss.mDefense" },
        { pattern = "(%d+) SPEED",   field = "equipmentStatBonuss.speed" },
        { pattern = "(%d+) DODGE",   field = "equipmentStatBonuss.dodge" },
        { pattern = "(%d+) HIT",     field = "equipmentStatBonuss.hit" },
        { pattern = "(%d+) CRIT",    field = "equipmentStatBonuss.crit" },
        { pattern = "(%d+) HEALTHR", field = "equipmentStatBonuss.healthRegen" },
        { pattern = "(%d+) MANAR",   field = "equipmentStatBonuss.manaRegen" },
        
        -- Special attributes
        { pattern = "(%d+) MAXHEALTH", method = "plusMaxHealth" },
        { pattern = "(%d+) MAXMANA",   method = "plusMaxMana" }
    }

    -- The item's tags and, if it has a socketed gem, the gem's
    local tags = {}
    for _, t in ipairs(itemData.effectTags) do table.insert(tags, t) end
    local gemTag = self:GemTag(itemData)
    if gemTag then table.insert(tags, gemTag) end

    for _, effect in ipairs(tags) do
        for _, handler in ipairs(effectHandlers) do
            local value = effect:match(handler.pattern)
            if value then
                value = tonumber(value)
                if handler.field then
                    -- Nested field access via string.split
                    local parts = handler.field:split(".")
                    local obj = self
                    for i = 1, #parts - 1 do
                        obj = obj[parts[i]]
                    end
                    obj[parts[#parts]] = obj[parts[#parts]] + operation(value)
                elseif handler.method then
                    self[handler.method](self, operation(value))
                end
            end
        end
    end
    
    -- Forge bonus: +level DMG on weapons, +level DEF on armour (not on accessories)
    local field, level = self:ForgeBonus(itemData)
    if field then
        self.equipmentStatBonuss[field] = self.equipmentStatBonuss[field] + operation(level)
    end

    self:updateSubStats()
end

---------------------------------------------------------------------------
-- forge ("forge" event in Chapters)

-- Can be forged: weapons and head, body and feet armour (not accessories)
function Player:CanForge(itemData)
    if not itemData then return false end
    return itemData.type == "weapon" or (itemData.type == "armor" and itemData.subType ~= "accesory")
end

function Player:ForgeLevel(itemName)
    return (self.forge or {})[itemName] or 0
end

-- Sub-stat the forge raises and by how much (nil if the item is not forged)
function Player:ForgeBonus(itemData)
    local level = itemData and self:ForgeLevel(itemData.name) or 0
    if level <= 0 or not self:CanForge(itemData) then return nil end
    return itemData.type == "weapon" and "attack" or "defense", level
end

-- Sets the item's forge level. Each equipped copy (two swords, one in each hand)
-- removes its effects with the old level and puts them back with the new one
function Player:SetForgeLevel(itemName, level)
    self.forge = self.forge or {}
    local data = Utils:GetItemData(itemName)
    local copies = 0
    for _, name in pairs(self.equipment) do
        if name == itemName then copies = copies + 1 end
    end
    if data then
        for _ = 1, copies do self:removeEquipEffects(data) end
    end
    self.forge[itemName] = level > 0 and level or nil
    if data then
        for _ = 1, copies do self:applyEquipEffects(data) end
    end
end

---------------------------------------------------------------------------
-- gems ("socket" event in Chapters): one socket per weapon or armour piece (not accessories)

-- Effect of a gem ("2 STR"), or nil if it is not a gem
function Player:GemEffect(gemName)
    return gemName and (BD.gems or {})[gemName] or nil
end

function Player:GemOf(itemName)
    return (self.gems or {})[itemName]
end

-- Tag of the gem socketed in that item (nil if it has none or cannot be socketed)
function Player:GemTag(itemData)
    if not itemData or not self:CanForge(itemData) then return nil end
    return self:GemEffect(self:GemOf(itemData.name))
end

-- Sets (or removes, with gemName = nil) the item's gem. Like SetForgeLevel: each equipped
-- copy removes its effects with the old gem and puts them back with the new one
function Player:SetGem(itemName, gemName)
    self.gems = self.gems or {}
    local data = Utils:GetItemData(itemName)
    local copies = 0
    for _, name in pairs(self.equipment) do
        if name == itemName then copies = copies + 1 end
    end
    if data then
        for _ = 1, copies do self:removeEquipEffects(data) end
    end
    self.gems[itemName] = gemName
    if data then
        for _ = 1, copies do self:applyEquipEffects(data) end
    end
end

---------------------------------------------------------------------------
-- inventory

-- Inventory slots (6 rows of 5 in the grid) and the cap of each stack
Player.MAX_SLOTS = 30

function Player:addItemToInventory(itemName, quantity)
    self.inventory = self.inventory or {}
    local current = self.inventory[itemName] or 0
    
    if current + quantity > 99 then
        return false
    end
    
    if current == 0 and self:countInventoryItems() >= Player.MAX_SLOTS then
        return false
    end
    
    self.inventory[itemName] = current + quantity
    self:discoverRecipes()
    return true
end

function Player:countInventoryItems()
    local count = 0
    for _ in pairs(self.inventory) do count = count + 1 end
    return count
end

function Player:removeItemFromInventory(itemName, quantity)
    self.inventory = self.inventory or {}
    
    if not self.inventory[itemName] then
        return false
    end
    
    if self.inventory[itemName] < quantity then
        return false
    end
    
    self.inventory[itemName] = self.inventory[itemName] - quantity
    if self.inventory[itemName] <= 0 then self.inventory[itemName] = nil end
    return true
end

function Player:useItem(itemName)
    local itemData = Utils:GetItemData(itemName)
    if not itemData or itemData.type ~= "consumable" then 
        return false 
    end
    
    -- Process effects
    for _, effect in ipairs(itemData.effectTags) do
        -- HP
        local value = effect:match("(%d+) HP")
        if value then
            -- Forager: food and potions heal 50% more
            if self:HasPerk("forager") then
                value = math.floor(tonumber(value) * 1.5)
            end
            self:plusHealth(tonumber(value))
        end
        
        -- MANA
        value = effect:match("(%d+) MANA")
        if value then
            self:plusMana(tonumber(value))
        end
        
        -- HUNGER (HUNG) - decrease hunger (add satiety)
        value = effect:match("(%d+) HUNG")
        if value then
            self.hunger = math.min(100, self.hunger + tonumber(value))
        end
        
        -- SLEEPYNESS (SLEEP) - decrease sleepyness (add rest)
        value = effect:match("(%d+) SLEEP")
        if value then
            self.sleepyness = math.min(100, self.sleepyness + tonumber(value))
        end
        
        -- CLEANSE specific debuff - "CLEANSE poison", "CLEANSE burn"
        local debuffName = effect:match("CLEANSE (%w+)")
        if debuffName then
            if self.debuffs and self.debuffs[debuffName] then
                self.debuffs[debuffName] = nil
            end
        end
        
        -- CLEANSE ALL - "CLEANSE ALL"
        if effect == "CLEANSE ALL" then
            self.debuffs = {}
        end
        
        -- APPLY BUFF - "APPLY regen 4", "APPLY strength 3"
        local buffName, duration = effect:match("APPLY (%w+) (%d+)")
        if buffName and duration then
            self.buffs = self.buffs or {}
            self.buffs[buffName] = (self.buffs[buffName] or 0) + tonumber(duration)
        end
    end
    
    -- Sound: eating if it takes away hunger; otherwise, the potion one
    local isFood = false
    for _, effect in ipairs(itemData.effectTags) do
        if effect:match("HUNG") then isFood = true end
    end
    Sound:Play(isFood and "eat" or "potion")

    -- Remove one item from inventory
    return self:removeItemFromInventory(itemName, 1)
end

---------------------------------------------------------------------------
-- process

function Player:discoverRecipes()
    local allRecipes = {}
    -- Combine every recipe in BD
    for _, category in ipairs(BD.recipeLists) do
        for _, recipe in ipairs(category) do
            table.insert(allRecipes, recipe)
        end
    end

    for _, recipe in ipairs(allRecipes) do
        local alreadyKnown = false
        -- Check whether we already know it
        for _, knownRecipe in ipairs(self.recipes) do
            if knownRecipe.name == recipe.name then
                alreadyKnown = true
                break
            end
        end

        if not alreadyKnown then
            local hasAnyIngredient = false
            -- Check whether we have ANY of the ingredients
            for _, ingredient in ipairs(recipe.ingredients) do
                local quantity, itemName = ingredient:match("(%d+) (.+)")
                quantity = tonumber(quantity)
                
                if self:CountIngredient(itemName) >= 1 then
                    hasAnyIngredient = true
                    break
                end
            end

            if hasAnyIngredient then
                table.insert(self.recipes, recipe)
            end
        end
    end
end

-- Ingredient groups (BD.ingredientGroups): "Any fish" takes any fish. Returns the group or nil.
function Player.IngredientGroup(name)
    return BD.ingredientGroups and BD.ingredientGroups[name] or nil
end

-- Units of an ingredient in the bag (for a group, all its items added up)
function Player:CountIngredient(name)
    local group = Player.IngredientGroup(name)
    if not group then return self.inventory[name] or 0 end
    local n = 0
    for _, itemName in ipairs(group.items) do n = n + (self.inventory[itemName] or 0) end
    return n
end

-- Whether itemName counts as the ingredient `name` (itself or a member of its group)
function Player.IngredientMatches(name, itemName)
    if name == itemName then return true end
    local group = Player.IngredientGroup(name)
    if not group then return false end
    for _, member in ipairs(group.items) do
        if member == itemName then return true end
    end
    return false
end

-- Spends `quantity` of an ingredient (a group spends its cheapest items first).
-- Returns the list of {name, qty} actually removed, to give them back if needed.
function Player:SpendIngredient(name, quantity)
    local group = Player.IngredientGroup(name)
    if not group then
        self:removeItemFromInventory(name, quantity)
        return {{name, quantity}}
    end
    local members = {}
    for _, itemName in ipairs(group.items) do
        if (self.inventory[itemName] or 0) > 0 then table.insert(members, itemName) end
    end
    local function price(itemName)
        local data = Utils:GetItemData(itemName)
        return data and data.price or 0
    end
    table.sort(members, function(a, b) return price(a) < price(b) end)
    local spent = {}
    for _, itemName in ipairs(members) do
        if quantity <= 0 then break end
        local take = math.min(quantity, self.inventory[itemName])
        self:removeItemFromInventory(itemName, take)
        table.insert(spent, {itemName, take})
        quantity = quantity - take
    end
    return spent
end

-- Method to check ingredients
function Player:hasIngredients(recipe)
    for _, ingredient in ipairs(recipe.ingredients) do
        local quantity, itemName = ingredient:match("(%d+) (.+)")
        quantity = tonumber(quantity)
        if self:CountIngredient(itemName) < quantity then
            return false
        end
    end
    return true
end

-- The recipe's tool (recipe.tool) in the inventory; without tool, always true
function Player:hasTool(recipe)
    return not recipe.tool or (self.inventory[recipe.tool] or 0) > 0
end

-- Item a recipe makes ("Sword Recipe" -> "Sword")
function Player.RecipeResult(recipe)
    return (recipe.name:gsub(" Recipe", ""))
end

-- Room in the bag for `amount` of the result once the ingredients are spent
-- (an ingredient used up frees its slot)
function Player:hasRoomFor(recipe, amount)
    local result = Player.RecipeResult(recipe)
    local current = self.inventory[result] or 0
    if current > 0 then return current + amount <= 99 end
    if self:countInventoryItems() < Player.MAX_SLOTS then return true end
    for _, ingredient in ipairs(recipe.ingredients) do
        local quantity, itemName = ingredient:match("(%d+) (.+)")
        if Player.IngredientGroup(itemName) then
            -- A group frees a slot if one of its items is used up entirely
            local group = Player.IngredientGroup(itemName)
            for _, member in ipairs(group.items) do
                local have = self.inventory[member] or 0
                if have > 0 and have <= tonumber(quantity) then return true end
            end
        elseif (self.inventory[itemName] or 0) == tonumber(quantity) then
            return true
        end
    end
    return false
end

-- Checks a recipe without spending anything. Returns true, or false and the reason.
function Player:CanCraft(recipe)
    if not self:hasIngredients(recipe) then
        return false, "Missing ingredients!"
    end
    if not self:hasTool(recipe) then
        return false, Lang:F("Tool needed: %s", Lang:T(recipe.tool))
    end
    if not Utils:GetItemData(Player.RecipeResult(recipe)) then
        return false, "Error: Result item not found"
    end
    if not self:hasRoomFor(recipe, recipe.yield or 1) then
        return false, "Inventory full (30 slots max)"
    end
    return true
end

-- Crafts a recipe: spends the ingredients (the tool stays) and adds recipe.yield units
-- of the result (1 by default) plus `extra` (crafting minigame bonus).
-- Returns ok and a message. If the bonus does not fit, it crafts without it.
function Player:executeRecipe(recipe, extra)
    local ok, reason = self:CanCraft(recipe)
    if not ok then return false, reason end

    local amount = (recipe.yield or 1) + (extra or 0)
    if extra and extra > 0 and not self:hasRoomFor(recipe, amount) then
        amount = recipe.yield or 1
    end

    local spent = {}
    for _, ingredient in ipairs(recipe.ingredients) do
        local quantity, itemName = ingredient:match("(%d+) (.+)")
        for _, s in ipairs(self:SpendIngredient(itemName, tonumber(quantity))) do
            table.insert(spent, s)
        end
    end

    if not self:addItemToInventory(Player.RecipeResult(recipe), amount) then
        -- Should not happen (hasRoomFor said yes): give the ingredients back
        for _, s in ipairs(spent) do
            self:addItemToInventory(s[1], s[2])
        end
        return false, "Not enough inventory space"
    end
    return true, "Recipe completed!", amount
end

---------------------------------------------------------------------------
-- STATUS EFFECTS UPDATE

-- Turns >= 999 = permanent status (never runs out)
local PERMANENT = 999

function Player:UpdateBuffs(log, logIcons, Utils)
    if not self.buffs then self.buffs = {} return end
    local CombatSystem = require("/Scripts/Core/CombatSystem.lua")

    -- Regen (10% of max health, see CombatSystem:DotDamage)
    if self.buffs.regen and self.buffs.regen > 0 and self.health < self.maxHealth then
        local heal = CombatSystem:DotDamage(self, "regen")
        self:plusHealth(heal)
        Utils:AddLogEntry(log, logIcons, 3, 0, Lang:F("Regen heals %s HP!", heal))
    end

    -- Every buff counts down a turn (effects in updateSubStats)
    for buffName, turnsLeft in pairs(self.buffs) do
        if turnsLeft > 0 and turnsLeft < PERMANENT then
            self.buffs[buffName] = turnsLeft - 1
        end
    end

    self:updateSubStats()
end

function Player:UpdateDebuffs(log, logIcons, Utils)
    if not self.debuffs then self.debuffs = {} return end
    local CombatSystem = require("/Scripts/Core/CombatSystem.lua")

    -- Damage per turn (bleeding, poison, burn), scaled with max health
    for _, dot in ipairs({"bleeding", "poison", "burn"}) do
        if self.debuffs[dot] and self.debuffs[dot] > 0 then
            local dmg = CombatSystem:DotDamage(self, dot)
            self:minusHealth(dmg)
            Utils:AddLogEntry(log, logIcons, 0, 0, Lang:F("%s deals %s damage!", Lang:T(CombatSystem.StatusEffects[dot].name), dmg))
        end
    end

    -- Every debuff counts down a turn (freeze/paralyze in CanAct, confusion on acting:
    -- CombatSystem.TURN_STATUSES)
    for name, turnsLeft in pairs(self.debuffs) do
        if turnsLeft > 0 and turnsLeft < PERMANENT and not CombatSystem.TURN_STATUSES[name] then
            self.debuffs[name] = turnsLeft - 1
        end
    end
    self.thawed = nil

    self:updateSubStats()
end

-- Called once per round, at its start: spends a turn of freeze or paralyze
function Player:CanAct()
    local CombatSystem = require("/Scripts/Core/CombatSystem.lua")
    -- Freeze blocks action completely (and it cannot be frozen again this round)
    if self.debuffs and self.debuffs.freeze and self.debuffs.freeze > 0 then
        CombatSystem:ConsumeTurn(self, "freeze")
        self.thawed = true
        return false, "frozen"
    end
    
    -- Paralyze has 50% chance to block
    if self.debuffs and self.debuffs.paralyze and self.debuffs.paralyze > 0 then
        CombatSystem:ConsumeTurn(self, "paralyze")
        if math.random(100) <= 50 then
            return false, "paralyzed"
        end
    end
    
    return true, nil
end

---------------------------------------------------------------------------
-- Hunger and Sleep Decay System

-- true if some equipped item carries that effectTag as is ("WARM", "LIGHT"...): zone hazards
function Player:HasTag(tag)
    if not tag then return false end
    for _, itemName in pairs(self.equipment or {}) do
        local data = Utils:GetItemData(itemName)
        for _, t in ipairs(data and data.effectTags or {}) do
            if t == tag then return true end
        end
    end
    for _, t in ipairs(self.setBonusTags or {}) do
        if t == tag then return true end
    end
    return false
end

-- Percent bonuses of the learned passives ({attack = 15, ...}; BD.skills[].statPercent)
function Player:PassivePercent()
    local total = {}
    for _, id in ipairs(self.skills or {}) do
        for _, data in ipairs(BD.skills or {}) do
            if data.id == tonumber(id) and data.statPercent then
                for stat, value in pairs(data.statPercent) do
                    total[stat] = (total[stat] or 0) + value
                end
            end
        end
    end
    return total
end

-- Has a passive with this perk been learned? (BD.skills[].perk: "iron_gut", "forager")
function Player:HasPerk(perk)
    for _, id in ipairs(self.skills or {}) do
        for _, data in ipairs(BD.skills) do
            if data.id == id and data.perk == perk then return true end
        end
    end
    return false
end

function Player:ApplyHungerSleepDecay(log, logIcons, Utils)
    -- Iron Gut: hunger and sleep only drop one round out of two
    if self:HasPerk("iron_gut") then
        self.decayTick = ((self.decayTick or 0) + 1) % 2
        if self.decayTick == 1 then return end
    end

    -- hunger is a food meter: 100 = full, 0 = starving. The hungerDecay and sleepDecay
    -- sub-stats are the % chance (up to 60) that the meter does not drop this round
    local s = self.subStats or {}
    local function Skips(value)
        return math.random(1, 100) <= math.min(60, math.floor((value or 0) * 4))
    end

    -- Hunger decay
    if not Skips(s.hungerDecay) then
        self.hunger = math.max(0, self.hunger - 1)
    end

    if self.hunger == 0 then
        self:minusHealth(3)
        Utils:AddLogEntry(log, logIcons, 0, 0, "Starving! -3 HP")
    elseif self.hunger < 25 then
        self:minusHealth(1)
        Utils:AddLogEntry(log, logIcons, 0, 0, "Hungry -1 HP")
    end
    
    -- Sleep decay
    if not Skips(s.sleepDecay) then
        self.sleepyness = math.max(0, self.sleepyness - 1)
    end
    
    if self.sleepyness == 0 then
        -- Faint
        local expLoss = math.floor(self.exp * 0.1)
        self.exp = math.max(0, self.exp - expLoss)
        Utils:AddLogEntry(log, logIcons, 0, 0, Lang:F("You faint! Lose %s EXP", expLoss))
        self.sleepyness = 50 -- Wake up with 50% sleep
    end
end

---------------------------------------------------------------------------

return Player