-- Enemy.lua - Enemy system with AI
local BD = require("/Scripts/Data/BD.lua")
local Lang = require("/Scripts/Core/Lang.lua")
local Sound = require("/Scripts/Core/Sound.lua")

local Enemy = {}

-- Turns >= PERMANENT = permanent status (never runs out)
local PERMANENT = 999

---------------------------------------------------------------------------
-- Constructor

function Enemy:new(enemyId)
    -- Find template in BD
    local template = nil
    for _, enemy in ipairs(BD.enemies) do
        if enemy.id == enemyId then
            template = enemy
            break
        end
    end

    if not template then
        return nil
    end

    local obj = {
        id = template.id,
        name = template.name,
        sheet = template.sheet,                     -- 2 = second enemy sheet (BD.sheets.enemies2)
        spriteRow = template.spriteRow,
        spriteCol = template.spriteCol or 0,        -- column of frame 0 (frame 1 goes in the next one)
        tint = template.tint,                       -- {r,g,b} or nil (no tint)
        level = template.level,
        health = template.health,
        maxHealth = template.maxHealth,
        mana = template.mana or 0,
        maxMana = template.maxMana or 0,
        stats = {
            strength = template.stats.strength,
            agility = template.stats.agility,
            dexterity = template.stats.dexterity,
            intelligence = template.stats.intelligence,
            vitality = template.stats.vitality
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
            sleepDecay = 0
        },
        expReward = template.expReward,
        goldReward = template.goldReward,
        itemDrops = template.itemDrops or {},
        aiPattern = template.aiPattern,
        attackName = template.attackName or "Strike",  -- not "Attack": that is the menu option (another translation)
        magicName = template.magicName or "Dark spell",
        onHit = template.onHit,                     -- {status, chance, duration} or nil
        immunity = template.immunity or {},         -- Status immunities
        initialBuffs = template.initialBuffs or {}, -- Start with buffs
        abilities = template.abilities,             -- boss abilities (see "Boss abilities") or nil
        abilityUses = {},                           -- times each one was used (heal, summon...)
        charging = false,                           -- true: the next turn it lets loose the charged strike
        enraged = false,                            -- true: already in phase 2
        summoned = false,                           -- true: reinforcement called in combat (no rewards)
        debuffs = {},
        buffs = {},
        stunned = false,

        -- Visual feedback (drawn by Utils:PrintCombatScreen, counted down by GameController)
        hitTimer = 0,       -- > 0: red flash and shake
        popup = nil,        -- {text, heal, timer}: floating number
        dead = false        -- true once its death was announced
    }

    setmetatable(obj, self)
    self.__index = self

    -- Apply initial buffs
    for _, buffName in ipairs(obj.initialBuffs) do
        obj.buffs[buffName] = PERMANENT
    end

    -- Calculate substats (with the starting buffs already set)
    obj:updateSubStats()

    return obj
end

---------------------------------------------------------------------------
-- Health: all damage and healing go through here for the visual feedback

function Enemy:TakeDamage(amount)
    amount = math.max(0, math.floor(amount))
    self.health = math.max(0, self.health - amount)
    self.hitTimer = 0.35
    self.popup = {text = tostring(amount), heal = false, timer = 0.9}
    return amount
end

function Enemy:Heal(amount)
    amount = math.max(0, math.floor(amount))
    self.health = math.min(self.maxHealth, self.health + amount)
    self.popup = {text = tostring(amount), heal = true, timer = 0.9}
    return amount
end

---------------------------------------------------------------------------
-- Calculate substats (same as Player but without equipment)

function Enemy:updateSubStats()
    local str = self.stats.strength
    local agi = self.stats.agility
    local dex = self.stats.dexterity
    local int = self.stats.intelligence
    local vit = self.stats.vitality

    -- Calculate base stats
    local baseAttack = (str * 2)
    local baseMAttack = (int * 2)
    local baseDef = math.floor((vit * 1.5) + (str * 0.5))
    local baseMDef = math.floor((vit * 1.5) + (int * 0.5))
    local baseSpeed = agi
    local baseDodge = math.min(80, math.floor(agi * 0.8))
    local baseHit = math.min(80, math.floor(dex * 0.8))
    local baseCrit = math.min(25, math.floor(dex * 0.25))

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
            baseDodge = math.min(95, baseDodge * 1.3)
            baseCrit = math.min(50, baseCrit * 1.15)
        end

        -- Focus: +50% Hit, +30% mATK
        if self.buffs.focus and self.buffs.focus > 0 then
            baseHit = math.min(95, baseHit * 1.5)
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

    self.subStats = {
        attack = baseAttack,
        mAttack = baseMAttack,
        defense = baseDef,
        mDefense = baseMDef,
        speed = baseSpeed,
        dodge = baseDodge,
        hit = baseHit,
        crit = baseCrit,
        healthRegen = math.floor(vit * 0.1),
        manaRegen = math.floor(int * 0.1),
        hungerDecay = 0,
        sleepDecay = 0
    }
end

---------------------------------------------------------------------------
-- AI System

-- enemies (optional): every enemy in the combat (to call reinforcements)
function Enemy:DecideAction(player, log, logIcons, Utils, enemies)
    local healthPercent = self.health / self.maxHealth
    local playerHealthPercent = player.health / player.maxHealth

    -- Boss abilities first; if none is due, its usual AI
    local special = self:DecideAbility(healthPercent, log, logIcons, Utils, enemies)
    if special then
        return special
    end

    if self.aiPattern == "basic_physical" then
        return self:BasicPhysicalAI(playerHealthPercent)
    elseif self.aiPattern == "balanced" then
        return self:BalancedAI(healthPercent, playerHealthPercent)
    elseif self.aiPattern == "smart_aggressive" then
        return self:SmartAggressiveAI(healthPercent, playerHealthPercent)
    else
        return {type = "attack", attackType = "physical"}
    end
end

function Enemy:BasicPhysicalAI(playerHealthPercent)
    -- Always physical attack
    return {type = "attack", attackType = "physical"}
end

function Enemy:BalancedAI(healthPercent, playerHealthPercent)
    -- If player is weak, strong attack
    if playerHealthPercent < 0.5 then
        return {type = "attack", attackType = "physical", power = 1.3}
    end

    -- 50% physical, 50% magical (Attack falls back to physical if it has no magic attack)
    if math.random() < 0.5 then
        return {type = "attack", attackType = "physical"}
    else
        return {type = "attack", attackType = "magical"}
    end
end

function Enemy:SmartAggressiveAI(healthPercent, playerHealthPercent)
    -- If player very weak, finish him
    if playerHealthPercent < 0.3 then
        return {type = "attack", attackType = "physical", power = 1.5}
    end

    -- If player medium weak, constant pressure
    if playerHealthPercent < 0.6 then
        return {type = "attack", attackType = "physical", power = 1.2}
    end

    -- Smart alternation
    if math.random() < 0.6 then
        return {type = "attack", attackType = "physical"}
    else
        return {type = "attack", attackType = "magical"}
    end
end

---------------------------------------------------------------------------
-- Boss abilities (abilities field of the enemy in the data; all optional):
--   heal   = {below = 0.4, amount = 0.2, uses = 1, text = "..."}
--            heals amount * max health when it drops below below (uses times)
--   summon = {id = 20, chance = 35, uses = 1, max = 3, text = "..."}
--            calls enemy id if there is room (max enemies on screen, 3 at most); the reinforcement gives no EXP, gold nor drops
--   charge = {chance = 20, power = 1.8, name = "...", text = "..."}
--            one turn it warns in the log (text) and the next it lets loose a physical strike of power (defending halves it)
--   buff   = {status = "shield", turns = 3, chance = 25}
--            puts on a StatusEffects buff if it does not have it yet
--   phase2 = {below = 0.5, text = "...", buffs = {"haste"}, ai = "smart_aggressive", summon = id}
--            once, when acting with less than below health: warns, puts on permanent buffs,
--            changes AI and (optionally) calls a reinforcement. Does not spend the turn.
-- Order: pending charged strike, phase 2, healing, reinforcements, buff, charge. Otherwise, the normal AI.

local MAX_ENEMIES = 3

local function StatusLabel(name)
    return name:sub(1, 1):upper() .. name:sub(2)
end

-- Slot for a reinforcement: at the end of the list (if it fits) or in the place of an already dead reinforcement
local function SummonSlot(enemies, max)
    if not enemies then return nil end
    local alive = 0
    for _, e in ipairs(enemies) do
        if e.health > 0 then alive = alive + 1 end
    end
    if alive >= math.min(max or MAX_ENEMIES, MAX_ENEMIES) then return nil end
    if #enemies < MAX_ENEMIES then return #enemies + 1 end
    for i, e in ipairs(enemies) do
        if e.health <= 0 and e.summoned then return i end
    end
    return nil
end

function Enemy:CanUse(key)
    local ability = self.abilities and self.abilities[key]
    if not ability then return nil end
    if ability.uses and (self.abilityUses[key] or 0) >= ability.uses then return nil end
    return ability
end

function Enemy:DecideAbility(healthPercent, log, logIcons, Utils, enemies)
    if not self.abilities then return nil end

    -- The charged strike always goes off (even if health has dropped)
    if self.charging then
        return {type = "charged"}
    end

    -- Phase 2: does not spend the turn (then it decides as usual)
    local phase2 = self.abilities.phase2
    if phase2 and not self.enraged and healthPercent < (phase2.below or 0.5) then
        self:EnterPhase2(phase2, log, logIcons, Utils, enemies)
    end

    local heal = self:CanUse("heal")
    if heal and healthPercent < (heal.below or 0.4) then
        return {type = "heal"}
    end

    local summon = self:CanUse("summon")
    if summon and math.random(1, 100) <= (summon.chance or 30) and SummonSlot(enemies, summon.max) then
        return {type = "summon"}
    end

    local buff = self:CanUse("buff")
    if buff and not ((self.buffs[buff.status] or 0) > 0) and math.random(1, 100) <= (buff.chance or 25) then
        return {type = "buff"}
    end

    local charge = self:CanUse("charge")
    if charge and math.random(1, 100) <= (charge.chance or 20) then
        return {type = "charge"}
    end

    return nil
end

function Enemy:EnterPhase2(phase2, log, logIcons, Utils, enemies)
    self.enraged = true
    Utils:AddLogEntry(log, logIcons, 0, 0, phase2.text or Lang:F("%s is enraged!", Lang:T(self.name)))
    Sound:Seq("skill_aura")
    for _, buffName in ipairs(phase2.buffs or {}) do
        self.buffs[buffName] = PERMANENT
    end
    if phase2.ai then
        self.aiPattern = phase2.ai
    end
    self:updateSubStats()
    if phase2.summon then
        self:Summon(phase2.summon, nil, log, logIcons, Utils, enemies)
    end
end

-- Calls a reinforcement (id); text: log notice (otherwise, the generic one)
function Enemy:Summon(id, text, log, logIcons, Utils, enemies)
    local slot = SummonSlot(enemies, MAX_ENEMIES)
    local ally = slot and Enemy:new(id)
    if not ally then return false end
    ally.summoned = true
    ally.expReward, ally.goldReward, ally.itemDrops = 0, 0, {}
    enemies[slot] = ally
    Utils:AddLogEntry(log, logIcons, 0, 0, text or Lang:F("%s calls for help!", Lang:T(self.name)))
    Utils:AddLogEntry(log, logIcons, 0, 0, Lang:F("A %s appears!", Lang:T(ally.name)))
    Sound:Seq("skill_fog")
    return true
end

-- The ability actions (heal, summon, buff, charge, charged). true if it did one.
function Enemy:ExecuteAbility(action, player, log, logIcons, Utils, enemies)
    local abilities = self.abilities or {}
    if action.type == "heal" then
        local heal = abilities.heal
        self.abilityUses.heal = (self.abilityUses.heal or 0) + 1
        local healed = self:Heal(self.maxHealth * (heal.amount or 0.2))
        if heal.text then Utils:AddLogEntry(log, logIcons, 0, 0, heal.text) end
        Utils:AddLogEntry(log, logIcons, 0, 0, Lang:F("%s heals %s HP!", Lang:T(self.name), healed))
        Sound:Seq("skill_heal")
        return true
    elseif action.type == "summon" then
        local summon = abilities.summon
        self.abilityUses.summon = (self.abilityUses.summon or 0) + 1
        self:Summon(summon.id, summon.text, log, logIcons, Utils, enemies)
        return true
    elseif action.type == "buff" then
        local buff = abilities.buff
        self.abilityUses.buff = (self.abilityUses.buff or 0) + 1
        self.buffs[buff.status] = buff.turns or 3
        self:updateSubStats()
        Utils:AddLogEntry(log, logIcons, 0, 0, Lang:F("%s gains %s!", Lang:T(self.name), Lang:T(StatusLabel(buff.status))))
        Sound:Seq("skill_aura")
        return true
    elseif action.type == "charge" then
        local charge = abilities.charge
        self.abilityUses.charge = (self.abilityUses.charge or 0) + 1
        self.charging = true
        Utils:AddLogEntry(log, logIcons, 0, 0, charge.text or Lang:F("%s gathers its strength...", Lang:T(self.name)))
        Sound:Seq("debuff")
        return true
    elseif action.type == "charged" then
        local charge = abilities.charge or {}
        self.charging = false
        self:Attack(player, "physical", charge.power or 1.8, log, logIcons, Utils, charge.name)
        return true
    end
    return false
end

---------------------------------------------------------------------------
-- Execute action

function Enemy:ExecuteAction(action, player, log, logIcons, Utils, enemies)
    if action.type == "skip" then
        return
    end

    -- Check Confusion FIRST (it spends a turn whenever the enemy acts)
    local confused = self.debuffs and (self.debuffs.confusion or 0) > 0
    if confused then
        require("/Scripts/Core/CombatSystem.lua"):ConsumeTurn(self, "confusion")
        if math.random(100) <= 40 then
            -- Hit self instead
            local selfDamage = self:TakeDamage(math.max(1, self.subStats.attack * 0.5))
            Utils:AddLogEntry(log, logIcons, 0, 0, Lang:F("%s is confused and hits itself for %s!", Lang:T(self.name), selfDamage))
            Sound:Seq("hit")
            return
        end
    end

    if action.type == "attack" then
        self:Attack(player, action.attackType, action.power or 1.0, log, logIcons, Utils)
    else
        self:ExecuteAbility(action, player, log, logIcons, Utils, enemies)
    end
end

-- nameOverride (optional): name of the strike in the log (the charged strike)
function Enemy:Attack(target, attackType, powerMultiplier, log, logIcons, Utils, nameOverride)
    -- No magic attack (INT 0): always physical
    if attackType ~= "physical" and self.subStats.mAttack <= 0 then
        attackType = "physical"
    end

    local attackName = nameOverride or (attackType == "physical" and self.attackName or self.magicName)

    -- Calculate base damage
    local baseDamage = 0
    if attackType == "physical" then
        baseDamage = self.subStats.attack
    else
        baseDamage = self.subStats.mAttack
    end

    baseDamage = baseDamage * powerMultiplier

    -- Apply defense
    local CombatSystem = require("/Scripts/Core/CombatSystem.lua")
    local defense = attackType == "physical" and target.subStats.defense or target.subStats.mDefense
    local totalDamage = CombatSystem:Mitigate(baseDamage, defense)

    -- Check hit
    local hitChance = 75 + (self.subStats.hit - target.subStats.dodge)
    hitChance = math.max(10, math.min(95, hitChance))

    if math.random(1, 100) > hitChance then
        Utils:AddLogEntry(log, logIcons, 0, 0, Lang:F("%s uses %s but misses!", Lang:T(self.name), Lang:T(attackName)))
        Sound:Seq("miss")
        target.missTimer = 0.9  -- "Dodged!" on the HUD bar instead of the red flash (Utils:PrintDodge)
        return
    end

    -- Check critical
    local isCrit = math.random(1, 100) <= self.subStats.crit
    if isCrit then
        totalDamage = totalDamage * 2
    end

    -- Apply target buffs (Shield reduces damage)
    if target.buffs and target.buffs.shield and target.buffs.shield > 0 then
        totalDamage = totalDamage * 0.6  -- -40% damage
    end

    -- Apply target debuffs (Freeze increases damage taken)
    if target.debuffs and target.debuffs.freeze and target.debuffs.freeze > 0 then
        totalDamage = totalDamage * 1.4  -- +40% damage
    end

    -- The player defends this round: half damage
    local guarded = target.defending == true
    if guarded then
        totalDamage = totalDamage * 0.5
    end

    -- Apply damage (minimum 1)
    totalDamage = math.max(1, math.floor(totalDamage))
    target:minusHealth(totalDamage)
    Sound:Seq(isCrit and "crit" or (guarded and "guard" or "hurt"))

    if isCrit then
        Utils:AddLogEntry(log, logIcons, 0, 0, Lang:F("%s uses %s! Critical! %s damage!", Lang:T(self.name), Lang:T(attackName), totalDamage))
    elseif guarded then
        Utils:AddLogEntry(log, logIcons, 0, 0, Lang:F("%s uses %s: %s damage (guarded)", Lang:T(self.name), Lang:T(attackName), totalDamage))
    else
        Utils:AddLogEntry(log, logIcons, 0, 0, Lang:F("%s uses %s: %s damage", Lang:T(self.name), Lang:T(attackName), totalDamage))
    end

    -- Status on hitting (the slug's poison, the bat's bleeding...)
    if self.onHit and target.health > 0 and math.random(1, 100) <= (self.onHit.chance or 100) then
        local CombatSystem = require("/Scripts/Core/CombatSystem.lua")
        local applied, why = CombatSystem:ApplyStatus(target, self.onHit.status, self.onHit.duration or 2)
        local statusData = CombatSystem.StatusEffects[self.onHit.status]
        if applied then
            if statusData then
                Utils:AddLogEntry(log, logIcons, 0, 0, Lang:F("You suffer %s!", Lang:T(statusData.name)))
                Sound:Seq("debuff")
            end
            target:updateSubStats()
        elseif why == "resist" and statusData then
            Utils:AddLogEntry(log, logIcons, 1, 0, Lang:F("Your gear resists %s!", Lang:T(statusData.name)))
        end
    end
end

---------------------------------------------------------------------------
-- Update debuffs each turn

function Enemy:UpdateDebuffs(log, logIcons, Utils)
    if not self.debuffs then self.debuffs = {} return end
    local CombatSystem = require("/Scripts/Core/CombatSystem.lua")

    -- Damage per turn (bleeding, poison, burn): see CombatSystem:DotDamage
    for _, dot in ipairs({"bleeding", "poison", "burn"}) do
        if self.debuffs[dot] and self.debuffs[dot] > 0 then
            local dmg = self:TakeDamage(CombatSystem:DotDamage(self, dot))
            Utils:AddLogEntry(log, logIcons, 0, 0, Lang:F("%s takes %s from %s!", Lang:T(self.name), dmg, Lang:T(CombatSystem.StatusEffects[dot].name)))
        end
    end

    -- Every debuff counts down a turn (permanent ones do not; freeze, paralyze and
    -- confusion count down on the enemy's own turns, see CombatSystem.TURN_STATUSES)
    for name, turnsLeft in pairs(self.debuffs) do
        if turnsLeft > 0 and turnsLeft < PERMANENT and not CombatSystem.TURN_STATUSES[name] then
            self.debuffs[name] = turnsLeft - 1
        end
    end
    self.thawed = nil

    self:updateSubStats()
end

function Enemy:UpdateBuffs(log, logIcons, Utils)
    if not self.buffs then self.buffs = {} return end
    local CombatSystem = require("/Scripts/Core/CombatSystem.lua")

    -- Regen
    if self.buffs.regen and self.buffs.regen > 0 and self.health > 0 then
        local healed = self:Heal(CombatSystem:DotDamage(self, "regen"))
        Utils:AddLogEntry(log, logIcons, 3, 0, Lang:F("%s regenerates %s HP!", Lang:T(self.name), healed))
    end

    -- Every buff counts down a turn (permanent ones do not)
    for name, turnsLeft in pairs(self.buffs) do
        if turnsLeft > 0 and turnsLeft < PERMANENT then
            self.buffs[name] = turnsLeft - 1
        end
    end

    self:updateSubStats()
end

-- Called once per turn of the enemy: spends a turn of freeze or paralyze
function Enemy:CanAct()
    local CombatSystem = require("/Scripts/Core/CombatSystem.lua")
    -- Freeze blocks action (and it cannot be frozen again this round)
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
-- Drop items on death

function Enemy:GetDrops()
    local drops = {}

    for _, drop in ipairs(self.itemDrops) do
        if math.random(1, 100) <= drop.chance then
            table.insert(drops, drop.name)
        end
    end

    return drops
end

---------------------------------------------------------------------------

return Enemy
