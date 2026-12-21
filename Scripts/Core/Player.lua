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
        
        -- Mejoras de forja: forge[nombre del item] = nivel (1..3). Va por tipo de item
        -- (todas las "Sword" comparten nivel) y se guarda con la partida (data.forge)
        forge = {},

        -- Status effects
        immunity = {},      -- Player never has immunities by default
        buffs = {},         -- Active buffs
        debuffs = {},       -- Active debuffs

        hitTimer = 0        -- > 0: borde rojo en la pantalla principal al recibir daño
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

function Player:minusMaxHealth(health)
    if (self.maxHealth - health < 0) then
        self.maxHealth = 0
    else
        self.maxHealth = self.maxHealth - health
    end
end

---------------------------------------------------------------------------
-- mana (mismo patrón que health)

function Player:plusMana(mana)
    if (self.mana + mana > self.maxMana) then
        self.mana = self.maxMana
    else
        self.mana = self.mana + mana
    end
end

function Player:minusMana(mana)
    if (self.mana - mana < 0) then
        self.mana = 0
    else
        self.mana = self.mana - mana
    end
end

function Player:plusMaxMana(mana)
    if (self.maxMana + mana > 100) then
        self.maxMana = 100
    else
        self.maxMana = self.maxMana + mana
    end
    -- processEquipEffects la llama con valor negativo al desequipar
    if self.mana > self.maxMana then
        self.mana = self.maxMana
    end
end

function Player:minusMaxMana(mana)
    if (self.maxMana - mana < 0) then
        self.maxMana = 0
    else
        self.maxMana = self.maxMana - mana
    end
    -- El mana actual no puede superar el nuevo máximo
    if self.mana > self.maxMana then
        self.mana = self.maxMana
    end
end

---------------------------------------------------------------------------
-- lvl up

-- Devuelve cuántos niveles se han subido (0 si ninguno)
function Player:addExp(expGained)
    self.exp = self.exp + expGained
    local levelsGained = 0

    -- Mientras tenga suficiente XP para subir de nivel
    while self.exp >= self.expToNextLevel and self.level < 20 do
        self.exp = self.exp - self.expToNextLevel
        self.level = self.level + 1
        levelsGained = levelsGained + 1

        -- Otorgar puntos de stats
        self.points = self.points + 2

        -- Otorgar puntos de skills
        self.skillPoints = self.skillPoints + 1

        -- Bonus cada 5 niveles
        if self.level % 5 == 0 then
            self.points = self.points + 2
        end

        -- Más vida y maná máximos
        self:plusMaxHealth(5)
        self:plusMaxMana(3)

        self.expToNextLevel = CalculateExpToNextLevel(self.level)
    end

    -- Subir de nivel cura del todo
    if levelsGained > 0 then
        self.health = self.maxHealth
        self.mana = self.maxMana
    end

    return levelsGained
end

function CalculateExpToNextLevel(currentLevel)
    if currentLevel >= 20 then return 9999 end  -- Límite duro
    return math.floor(10 * (1.425 ^ (currentLevel - 1)))
end

---------------------------------------------------------------------------
-- stats

-- stats = baseStats + bonus del equipo: se suma solo la diferencia para no perder el bonus
function Player:plusStat(stat, value)
    local old = self.baseStats[stat]
    self.baseStats[stat] = math.min(99, old + value)
    self.stats[stat] = self.stats[stat] + (self.baseStats[stat] - old)
end

function Player:minusStat(stat, value)
    local old = self.baseStats[stat]
    self.baseStats[stat] = math.max(0, old - value)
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
    -- Referencia directa a los stats base para mejor legibilidad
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

    -- Actualización completa de todos los subStats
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

function Player:equipItem(itemName, slot)
    local itemData = Utils:GetItemData(itemName)
    if not itemData then
        return
    end

    -- Verificar slot válido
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

    -- Armas a dos manos: ocupan una mano y dejan la otra vacía.
    -- Equipar algo en una mano cuando la otra lleva un arma a dos manos también la vacía.
    if slot == "lHand" or slot == "rHand" then
        local otherSlot = (slot == "lHand") and "rHand" or "lHand"
        local otherName = self.equipment[otherSlot]
        local otherData = otherName and Utils:GetItemData(otherName)
        if otherData and (itemData.subType == "twoHanded" or otherData.subType == "twoHanded") then
            self:unequipItem(otherSlot)
        end
    end

    -- Desequipar item actual si hay uno
    if self.equipment[slot] then
        local oldItemData = Utils:GetItemData(self.equipment[slot])
        if oldItemData then
            self:removeEquipEffects(oldItemData)
        end
    end

    -- Equipar nuevo item
    self.equipment[slot] = itemName
    self:applyEquipEffects(itemData)
    self:removeItemFromInventory(itemName, 1)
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
    
    -- Mapeo de efectos a propiedades y operaciones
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
        
        -- Atributos especiales
        { pattern = "(%d+) MAXHEALTH", method = "plusMaxHealth" },
        { pattern = "(%d+) MAXMANA",   method = "plusMaxMana" }
    }

    for _, effect in ipairs(itemData.effectTags) do
        for _, handler in ipairs(effectHandlers) do
            local value = effect:match(handler.pattern)
            if value then
                value = tonumber(value)
                if handler.field then
                    -- Acceso a propiedades anidadas usando string.split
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
    
    -- Bonus de forja: +nivel DMG en armas, +nivel DEF en armaduras (no en accesorios)
    local field, level = self:ForgeBonus(itemData)
    if field then
        self.equipmentStatBonuss[field] = self.equipmentStatBonuss[field] + operation(level)
    end

    self:updateSubStats()
end

---------------------------------------------------------------------------
-- forja (evento "forge" de Chapters)

-- Se puede forjar: armas y armaduras de cabeza, cuerpo y pies (los accesorios no)
function Player:CanForge(itemData)
    if not itemData then return false end
    return itemData.type == "weapon" or (itemData.type == "armor" and itemData.subType ~= "accesory")
end

function Player:ForgeLevel(itemName)
    return (self.forge or {})[itemName] or 0
end

-- Sub-stat que sube la forja y cuanto (nil si el item no esta forjado)
function Player:ForgeBonus(itemData)
    local level = itemData and self:ForgeLevel(itemData.name) or 0
    if level <= 0 or not self:CanForge(itemData) then return nil end
    return itemData.type == "weapon" and "attack" or "defense", level
end

-- Pone el nivel de forja del item. Cada copia equipada (dos espadas, una en cada mano)
-- quita sus efectos con el nivel viejo y los vuelve a poner con el nuevo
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
-- inventory

-- Huecos del inventario (6 filas de 5 en la rejilla) y tope de cada pila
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
    
    -- Procesar efectos
    for _, effect in ipairs(itemData.effectTags) do
        -- HP
        local value = effect:match("(%d+) HP")
        if value then
            -- Forager: la comida y las pociones curan un 50% mas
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
    
    -- Sonido: comer si quita hambre; si no, el de pocion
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
    -- Combinar todas las recetas de BD
    for _, category in ipairs(BD.recipeLists) do
        for _, recipe in ipairs(category) do
            table.insert(allRecipes, recipe)
        end
    end

    for _, recipe in ipairs(allRecipes) do
        local alreadyKnown = false
        -- Verificar si ya la conocemos
        for _, knownRecipe in ipairs(self.recipes) do
            if knownRecipe.name == recipe.name then
                alreadyKnown = true
                break
            end
        end

        if not alreadyKnown then
            local hasAnyIngredient = false
            -- Verificar si tenemos ALGUNO de los ingredientes
            for _, ingredient in ipairs(recipe.ingredients) do
                local quantity, itemName = ingredient:match("(%d+) (.+)")
                quantity = tonumber(quantity)
                
                if self.inventory[itemName] and self.inventory[itemName] >= 1 then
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

-- Método para verificar ingredientes
function Player:hasIngredients(recipe)
    for _, ingredient in ipairs(recipe.ingredients) do
        local quantity, itemName = ingredient:match("(%d+) (.+)")
        quantity = tonumber(quantity)
        if not self.inventory[itemName] or self.inventory[itemName] < quantity then
            return false
        end
    end
    return true
end

-- La herramienta de la receta (recipe.tool) en el inventario; sin tool, siempre true
function Player:hasTool(recipe)
    return not recipe.tool or (self.inventory[recipe.tool] or 0) > 0
end

function Player:executeRecipe(recipe)
    -- Verificar que tenemos todos los ingredientes y la herramienta (que no se gasta)
    if not self:hasIngredients(recipe) then
        return false, "Missing ingredients!"
    end
    if not self:hasTool(recipe) then
        return false, Lang:F("Tool needed: %s", Lang:T(recipe.tool))
    end
    
    -- Eliminar los ingredientes
    for _, ingredient in ipairs(recipe.ingredients) do
        local quantity, itemName = ingredient:match("(%d+) (.+)")
        quantity = tonumber(quantity)
        self:removeItemFromInventory(itemName, quantity)
    end
    
    -- Añadir el item resultante
    local resultItemName = recipe.name:gsub(" Recipe", "")
    
    -- Si el item ya existe en el inventario, solo incrementamos su cantidad
    if self.inventory[resultItemName] then
        local success = self:addItemToInventory(resultItemName, 1)
        if not success then
            -- Si falla al incrementar, devolvemos los ingredientes
            for _, ingredient in ipairs(recipe.ingredients) do
                local quantity, itemName = ingredient:match("(%d+) (.+)")
                quantity = tonumber(quantity)
                self:addItemToInventory(itemName, quantity)
            end
            return false, "Not enough inventory space"
        end
        return true, "Recipe completed!"
    end
    
    -- Si es un item nuevo, verificamos si hay espacio en el inventario
    if self:countInventoryItems() >= Player.MAX_SLOTS then
        -- Si no hay espacio, devolvemos los ingredientes
        for _, ingredient in ipairs(recipe.ingredients) do
            local quantity, itemName = ingredient:match("(%d+) (.+)")
            quantity = tonumber(quantity)
            self:addItemToInventory(itemName, quantity)
        end
        return false, "Inventory full (30 slots max)"
    end
    
    -- Si hay espacio, procedemos a añadir el item nuevo
    local itemData = Utils:GetItemData(resultItemName)
    if not itemData then
        -- Si no encontramos el item, devolvemos los ingredientes
        for _, ingredient in ipairs(recipe.ingredients) do
            local quantity, itemName = ingredient:match("(%d+) (.+)")
            quantity = tonumber(quantity)
            self:addItemToInventory(itemName, quantity)
        end
        return false, "Error: Result item not found"
    end
    
    -- Encontrar el sprite más alto usado en el inventario
    local maxSpriteY = 0
    local maxSpriteX = 0
    for name, _ in pairs(self.inventory) do
        local data = Utils:GetItemData(name)
        if data and data.spr then
            if data.spr[2] > maxSpriteY then
                maxSpriteY = data.spr[2]
                maxSpriteX = data.spr[1]
            elseif data.spr[2] == maxSpriteY and data.spr[1] > maxSpriteX then
                maxSpriteX = data.spr[1]
            end
        end
    end
    
    -- Guardar temporalmente el sprite original
    local originalSpr = itemData.spr
    
    -- Temporalmente modificar el sprite solo para este item
    itemData.spr = {maxSpriteX + 1, maxSpriteY}
    
    -- Añadir el item
    local success = self:addItemToInventory(resultItemName, 1)
    
    -- Restaurar el sprite original
    itemData.spr = originalSpr
    
    if not success then
        -- Si falla al añadir, devolvemos los ingredientes
        for _, ingredient in ipairs(recipe.ingredients) do
            local quantity, itemName = ingredient:match("(%d+) (.+)")
            quantity = tonumber(quantity)
            self:addItemToInventory(itemName, quantity)
        end
        return false, "Error adding item"
    end
    
    return true, "Recipe completed!"
end

---------------------------------------------------------------------------
-- STATUS EFFECTS UPDATE

-- Turnos >= 999 = estado permanente (no caduca)
local PERMANENT = 999

function Player:UpdateBuffs(log, logIcons, Utils)
    if not self.buffs then self.buffs = {} return end
    local CombatSystem = require("/Scripts/Core/CombatSystem.lua")

    -- Regen (10% de la vida máxima, ver CombatSystem:DotDamage)
    if self.buffs.regen and self.buffs.regen > 0 and self.health < self.maxHealth then
        local heal = CombatSystem:DotDamage(self, "regen")
        self:plusHealth(heal)
        Utils:AddLogEntry(log, logIcons, 3, 0, Lang:F("Regen heals %s HP!", heal))
    end

    -- Todos los buffs descuentan un turno (efectos en updateSubStats)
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

    -- Daño por turno (bleeding, poison, burn), escalado con la vida máxima
    for _, dot in ipairs({"bleeding", "poison", "burn"}) do
        if self.debuffs[dot] and self.debuffs[dot] > 0 then
            local dmg = CombatSystem:DotDamage(self, dot)
            self:minusHealth(dmg)
            Utils:AddLogEntry(log, logIcons, 0, 0, Lang:F("%s deals %s damage!", Lang:T(CombatSystem.StatusEffects[dot].name), dmg))
        end
    end

    -- Todos los debuffs descuentan un turno (freeze/paralyze en CanAct, confusion al actuar)
    for name, turnsLeft in pairs(self.debuffs) do
        if turnsLeft > 0 and turnsLeft < PERMANENT then
            self.debuffs[name] = turnsLeft - 1
        end
    end

    self:updateSubStats()
end

function Player:CanAct()
    -- Freeze blocks action completely
    if self.debuffs and self.debuffs.freeze and self.debuffs.freeze > 0 then
        return false, "frozen"
    end
    
    -- Paralyze has 50% chance to block
    if self.debuffs and self.debuffs.paralyze and self.debuffs.paralyze > 0 then
        if math.random(100) <= 50 then
            return false, "paralyzed"
        end
    end
    
    return true, nil
end

---------------------------------------------------------------------------
-- Hunger and Sleep Decay System

-- true si algun ítem equipado lleva ese effectTag tal cual ("WARM", "LIGHT"...): peligros de zona
function Player:HasTag(tag)
    if not tag then return false end
    for _, itemName in pairs(self.equipment or {}) do
        local data = Utils:GetItemData(itemName)
        for _, t in ipairs(data and data.effectTags or {}) do
            if t == tag then return true end
        end
    end
    return false
end

-- ¿Tiene aprendida una pasiva con este perk? (BD.skills[].perk: "iron_gut", "forager")
function Player:HasPerk(perk)
    for _, id in ipairs(self.skills or {}) do
        for _, data in ipairs(BD.skills) do
            if data.id == id and data.perk == perk then return true end
        end
    end
    return false
end

function Player:ApplyHungerSleepDecay(log, logIcons, Utils)
    -- Iron Gut: el hambre y el sueño solo bajan una ronda de cada dos
    if self:HasPerk("iron_gut") then
        self.decayTick = ((self.decayTick or 0) + 1) % 2
        if self.decayTick == 1 then return end
    end

    -- Hunger decay
    self.hunger = math.max(0, self.hunger - 1)
    
    if self.hunger == 0 then
        self:minusHealth(3)
        Utils:AddLogEntry(log, logIcons, 0, 0, "Starving! -3 HP")
    elseif self.hunger < 25 then
        self:minusHealth(1)
        Utils:AddLogEntry(log, logIcons, 0, 0, "Hungry -1 HP")
    end
    
    -- Sleep decay
    self.sleepyness = math.max(0, self.sleepyness - 1)
    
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