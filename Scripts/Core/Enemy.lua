-- Enemy.lua - Enemy system with AI
local BD = require("/Scripts/Data/BD.lua")
local Lang = require("/Scripts/Core/Lang.lua")
local Sound = require("/Scripts/Core/Sound.lua")

local Enemy = {}

-- Turnos >= PERMANENT = estado permanente (no caduca)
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
        spriteRow = template.spriteRow,
        spriteCol = template.spriteCol or 0,        -- columna del frame 0 (el frame 1 va en la siguiente)
        tint = template.tint,                       -- {r,g,b} o nil (sin tinte)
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
        attackName = template.attackName or "Strike",  -- no "Attack": es la opcion del menu (otra traduccion)
        magicName = template.magicName or "Dark spell",
        onHit = template.onHit,                     -- {status, chance, duration} o nil
        immunity = template.immunity or {},         -- Status immunities
        initialBuffs = template.initialBuffs or {}, -- Start with buffs
        abilities = template.abilities,             -- habilidades de jefe (ver "Habilidades de jefe") o nil
        abilityUses = {},                           -- veces usada cada una (heal, summon...)
        charging = false,                           -- true: el turno que viene suelta el golpe cargado
        enraged = false,                            -- true: ya entro en la fase 2
        summoned = false,                           -- true: refuerzo llamado en combate (sin recompensas)
        debuffs = {},
        buffs = {},
        stunned = false,

        -- Feedback visual (lo pinta Utils:PrintCombatScreen, lo descuenta GameController)
        hitTimer = 0,       -- > 0: destello rojo y temblor
        popup = nil,        -- {text, heal, timer}: número flotante
        dead = false        -- true cuando ya se anunció su muerte
    }

    setmetatable(obj, self)
    self.__index = self

    -- Apply initial buffs
    for _, buffName in ipairs(obj.initialBuffs) do
        obj.buffs[buffName] = PERMANENT
    end

    -- Calculate substats (con los buffs iniciales ya puestos)
    obj:updateSubStats()

    return obj
end

---------------------------------------------------------------------------
-- Vida: todo el daño y la curación pasan por aquí para el feedback visual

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

function Enemy:IsAlive()
    return self.health > 0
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

-- enemies (opcional): todos los enemigos del combate (para llamar refuerzos)
function Enemy:DecideAction(player, log, logIcons, Utils, enemies)
    local healthPercent = self.health / self.maxHealth
    local playerHealthPercent = player.health / player.maxHealth

    -- Habilidades de jefe primero; si no toca ninguna, su IA de siempre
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

    -- 50% physical, 50% magical (Attack cae a físico si no tiene ataque mágico)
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
-- Habilidades de jefe (campo abilities del enemigo en los datos; todas opcionales):
--   heal   = {below = 0.4, amount = 0.2, uses = 1, text = "..."}
--            se cura amount * vida maxima cuando baja de below (uses veces)
--   summon = {id = 20, chance = 35, uses = 1, max = 3, text = "..."}
--            llama al enemigo id si hay sitio (max enemigos en pantalla, 3 como mucho); el refuerzo no da EXP, oro ni drops
--   charge = {chance = 20, power = 1.8, name = "...", text = "..."}
--            un turno avisa en el log (text) y el siguiente suelta un golpe fisico de power (defender lo reduce a la mitad)
--   buff   = {status = "shield", turns = 3, chance = 25}
--            se pone un buff de StatusEffects si no lo tiene ya
--   phase2 = {below = 0.5, text = "...", buffs = {"haste"}, ai = "smart_aggressive", summon = id}
--            una vez, al actuar con menos de below de vida: avisa, se pone buffs permanentes,
--            cambia de IA y (opcional) llama un refuerzo. No gasta el turno.
-- Orden: golpe cargado pendiente, fase 2, curacion, refuerzos, buff, cargar. Si no, la IA normal.

local MAX_ENEMIES = 3

local function StatusLabel(name)
    return name:sub(1, 1):upper() .. name:sub(2)
end

-- Hueco para un refuerzo: al final de la lista (si cabe) o en el sitio de un refuerzo ya muerto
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

    -- El golpe cargado sale si o si (aunque haya bajado de vida)
    if self.charging then
        return {type = "charged"}
    end

    -- Fase 2: no gasta el turno (luego decide como siempre)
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

-- Llama un refuerzo (id); text: aviso del log (si no, el generico)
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

-- Las acciones de habilidad (heal, summon, buff, charge, charged). true si la ha hecho.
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

    -- Check Confusion FIRST
    if self.debuffs and self.debuffs.confusion and self.debuffs.confusion > 0 then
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

-- nameOverride (opcional): nombre del golpe en el log (el golpe cargado)
function Enemy:Attack(target, attackType, powerMultiplier, log, logIcons, Utils, nameOverride)
    -- Sin ataque mágico (INT 0): siempre físico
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
    local totalDamage = 0
    if attackType == "physical" then
        totalDamage = math.max(1, baseDamage - target.subStats.defense)
    else
        totalDamage = math.max(1, baseDamage - target.subStats.mDefense)
    end

    -- Check hit
    local hitChance = 75 + (self.subStats.hit - target.subStats.dodge)
    hitChance = math.max(10, math.min(95, hitChance))

    if math.random(1, 100) > hitChance then
        Utils:AddLogEntry(log, logIcons, 0, 0, Lang:F("%s uses %s but misses!", Lang:T(self.name), Lang:T(attackName)))
        Sound:Seq("miss")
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

    -- El jugador se defiende esta ronda: mitad de daño
    local guarded = target.defending == true
    if guarded then
        totalDamage = totalDamage * 0.5
    end

    -- Apply damage (mínimo 1)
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

    -- Estado al golpear (veneno de la babosa, sangrado del murciélago...)
    if self.onHit and target.health > 0 and math.random(1, 100) <= (self.onHit.chance or 100) then
        local CombatSystem = require("/Scripts/Core/CombatSystem.lua")
        if CombatSystem:ApplyStatus(target, self.onHit.status, self.onHit.duration or 2) then
            local statusData = CombatSystem.StatusEffects[self.onHit.status]
            if statusData then
                Utils:AddLogEntry(log, logIcons, 0, 0, Lang:F("You suffer %s!", Lang:T(statusData.name)))
                Sound:Seq("debuff")
            end
            target:updateSubStats()
        end
    end
end

---------------------------------------------------------------------------
-- Update debuffs each turn

function Enemy:UpdateDebuffs(log, logIcons, Utils)
    if not self.debuffs then self.debuffs = {} return end
    local CombatSystem = require("/Scripts/Core/CombatSystem.lua")

    -- Daño por turno (bleeding, poison, burn): ver CombatSystem:DotDamage
    for _, dot in ipairs({"bleeding", "poison", "burn"}) do
        if self.debuffs[dot] and self.debuffs[dot] > 0 then
            local dmg = self:TakeDamage(CombatSystem:DotDamage(self, dot))
            Utils:AddLogEntry(log, logIcons, 0, 0, Lang:F("%s takes %s from %s!", Lang:T(self.name), dmg, Lang:T(CombatSystem.StatusEffects[dot].name)))
        end
    end

    -- Todos los debuffs descuentan un turno (los permanentes no)
    for name, turnsLeft in pairs(self.debuffs) do
        if turnsLeft > 0 and turnsLeft < PERMANENT then
            self.debuffs[name] = turnsLeft - 1
        end
    end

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

    -- Todos los buffs descuentan un turno (los permanentes no)
    for name, turnsLeft in pairs(self.buffs) do
        if turnsLeft > 0 and turnsLeft < PERMANENT then
            self.buffs[name] = turnsLeft - 1
        end
    end

    self:updateSubStats()
end

function Enemy:CanAct()
    -- Freeze blocks action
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
