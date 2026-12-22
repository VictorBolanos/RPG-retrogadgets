-- Skill.lua - Complete skill system
local BD = require("/Scripts/Data/BD.lua")
local Lang = require("/Scripts/Core/Lang.lua")

local Skill = {}

-- Default duration of each debuff applied by a skill
local DEBUFF_DURATIONS = {
    bleeding = 3,
    poison = 4,
    burn = 2,
    freeze = 1,
    paralyze = 2,
    confusion = 2
}

---------------------------------------------------------------------------
-- Skill functions

function Skill:GetSkillData(skillId)
    for _, skill in ipairs(BD.skills) do
        if skill.id == skillId then
            return skill
        end
    end
    return nil
end

-- Skill points it costs to learn (BD.skills[].skillCost, 1 if not given)
function Skill:GetCost(skillData)
    return (skillData and skillData.skillCost) or 1
end

-- Has this skill been learned? (the list may come from a save with string ids)
function Skill:IsLearned(player, skillId)
    for _, learnedId in ipairs(player.skills or {}) do
        if tonumber(learnedId) == skillId then
            return true
        end
    end
    return false
end

-- First skill of a tree (the one with gridRow 0): the root that opens the whole tree
function Skill:GetTreeRoot(tree)
    for _, skill in ipairs(BD.skills) do
        if skill.tree == tree and skill.gridRow == 0 then
            return skill
        end
    end
    return nil
end

-- Returns the first skill missing to be able to learn skillData, or nil if none is missing.
-- Walks the whole requiredSkill chain (not only the direct previous one) and always requires the
-- tree's root. Returns the one closest to the root, so the notice says where to start.
function Skill:GetMissingPrerequisite(player, skillData)
    local missing = nil
    local visited = {}
    local current = skillData
    while current and current.requiredSkill and not visited[current.id] do
        visited[current.id] = true
        local required = self:GetSkillData(current.requiredSkill)
        if not required then break end
        if not self:IsLearned(player, required.id) then
            missing = required
        end
        current = required
    end

    local root = self:GetTreeRoot(skillData.tree)
    if root and root.id ~= skillData.id and not self:IsLearned(player, root.id) then
        missing = root
    end
    return missing
end

-- Returns canLearn, reason and, if a previous skill is missing, the missing skill
function Skill:CanLearnSkill(player, skillId)
    local skillData = self:GetSkillData(skillId)
    if not skillData then return false, "Skill doesn't exist" end

    if self:IsLearned(player, skillId) then
        return false, "Already learned"
    end

    -- Previous skills: the whole chain up to the first of the tree
    local missing = self:GetMissingPrerequisite(player, skillData)
    if missing then
        return false, "Missing prerequisite", missing
    end

    if player.level < (skillData.requiredLevel or 1) then
        return false, "Insufficient level"
    end

    if player.skillPoints < self:GetCost(skillData) then
        return false, "No skill points"
    end

    return true, "OK"
end

function Skill:LearnSkill(player, skillId)
    local canLearn, reason = self:CanLearnSkill(player, skillId)
    if not canLearn then
        return false, reason
    end

    local skillData = self:GetSkillData(skillId)

    -- Add skill to learned list
    table.insert(player.skills, skillId)
    player.skillPoints = player.skillPoints - self:GetCost(skillData)

    -- If passive, apply bonus immediately
    self:ApplyPassiveBonus(player, skillData)

    return true, "Skill learned!"
end

-- Adds a passive's statBonus to the player (when learning it and when loading a game).
-- statPercent passives are read by Player:updateSubStats itself: it only has to refresh
function Skill:ApplyPassiveBonus(player, skillData)
    if not (skillData and skillData.type == "passive") then return end
    for stat, bonus in pairs(skillData.statBonus or {}) do
        player.equipmentStatBonuss[stat] = (player.equipmentStatBonuss[stat] or 0) + bonus
    end
    player:updateSubStats()
end

function Skill:CanEquipSkill(player, skillId, slot)
    -- Check if skill is learned
    local isLearned = false
    for _, learnedId in ipairs(player.skills) do
        if learnedId == skillId then
            isLearned = true
            break
        end
    end
    if not isLearned then return false, "Skill not learned" end

    -- Check if it's active
    local skillData = self:GetSkillData(skillId)
    if skillData.type ~= "active" then
        return false, "Only actives"
    end

    return true, "OK"
end

function Skill:EquipSkill(player, skillId, slot)
    local canEquip, reason = self:CanEquipSkill(player, skillId, slot)
    if not canEquip then return false, reason end

    -- Slot must be 1 or 2
    if slot ~= 1 and slot ~= 2 then
        return false, "Invalid slot"
    end

    player.selectedSkills[slot] = skillId
    return true, "Skill equipped"
end

---------------------------------------------------------------------------
-- Skill execution in combat
-- targets: list of targets (empty for target = "self").
-- CombatSystem:ExecutePlayerAction builds it from skillData.target.

function Skill:UseSkill(user, targets, skillId, log, logIcons, Utils)
    local skillData = self:GetSkillData(skillId)
    if not skillData then return false, "Skill doesn't exist" end

    -- Check mana
    if user.mana < skillData.manaCost then
        Utils:AddLogEntry(log, logIcons, 0, 0, Lang:F("%s has no mana!", Lang:T(user.name)))
        return false, "No mana"
    end

    -- Consume mana
    user.mana = math.max(0, user.mana - skillData.manaCost)

    if skillData.target == "all" then
        Utils:AddLogEntry(log, logIcons, 1, 0, Lang:F("%s used %s on all enemies!", Lang:T(user.name), Lang:T(skillData.name)))
    else
        Utils:AddLogEntry(log, logIcons, 1, 0, Lang:F("%s used %s!", Lang:T(user.name), Lang:T(skillData.name)))
    end

    -- Hit on each target. Skills without damageMultiplier (Mind Fog, Dispel) still roll
    -- the hit and then only apply their effect.
    if skillData.target ~= "self" then
        for _, target in ipairs(targets or {}) do
            if target.health > 0 then
                if skillData.damageMultiplier then
                    self:ApplySkillHit(user, target, skillData, log, logIcons, Utils)
                else
                    self:ApplySkillEffectOnly(user, target, skillData, log, logIcons, Utils)
                end
            end
        end
    end

    -- Effects on self
    local CombatSystem = require("/Scripts/Core/CombatSystem.lua")
    local healed = nil
    if skillData.healPercent then
        local amount = math.max(1, math.floor(user.maxHealth * skillData.healPercent / 100))
        user:plusHealth(amount)
        healed = amount
        Utils:AddLogEntry(log, logIcons, 3, 0, Lang:F("%s recovers %s HP", Lang:T(user.name), amount))
    end
    if skillData.cleanse then
        CombatSystem:ClearAllDebuffs(user)
        Utils:AddLogEntry(log, logIcons, 3, 0, Lang:F("%s shakes off all ailments!", Lang:T(user.name)))
        user:updateSubStats()
    end

    -- Self buff (Battle Cry...)
    if skillData.applyBuff then
        CombatSystem:ApplyStatus(user, skillData.applyBuff, skillData.buffDuration or 3)
        local statusData = CombatSystem.StatusEffects[skillData.applyBuff]
        if statusData then
            Utils:AddLogEntry(log, logIcons, 3, 0, Lang:F("%s gains %s!", Lang:T(user.name), Lang:T(statusData.name)))
        end
        user:updateSubStats()
    end

    -- healed: health recovered, for the label of the self effect (Utils:SpawnSkillVfx)
    return true, "Skill executed", healed
end

-- Damage, hit, crit and debuff of a skill on a single target
function Skill:ApplySkillHit(user, target, skillData, log, logIcons, Utils)
    local isPhysical = skillData.damageType == "physical"
    local baseDamage = isPhysical and user.subStats.attack or user.subStats.mAttack
    local defense = isPhysical and target.subStats.defense or target.subStats.mDefense

    local CombatSystem = require("/Scripts/Core/CombatSystem.lua")
    local totalDamage = CombatSystem:Mitigate(baseDamage * skillData.damageMultiplier, defense)

    if not self:RollHit(user, target, skillData, log, logIcons, Utils) then return end

    -- Check critical (bonusCrit: Backstab)
    local isCrit = math.random(1, 100) <= user.subStats.crit + (skillData.bonusCrit or 0)
    if isCrit then
        totalDamage = totalDamage * 2
    end

    -- The target's Shield / Freeze
    if target.buffs and target.buffs.shield and target.buffs.shield > 0 then
        totalDamage = totalDamage * 0.6
    end
    if target.debuffs and target.debuffs.freeze and target.debuffs.freeze > 0 then
        totalDamage = totalDamage * 1.4
    end

    totalDamage = math.max(1, math.floor(totalDamage))
    if target.TakeDamage then
        target:TakeDamage(totalDamage)
    else
        target:minusHealth(totalDamage)
    end

    if isCrit then
        Utils:AddLogEntry(log, logIcons, 1, 0, Lang:F("Critical! %s takes %s damage!", Lang:T(target.name), totalDamage))
    else
        Utils:AddLogEntry(log, logIcons, 1, 0, Lang:F("%s takes %s damage", Lang:T(target.name), totalDamage))
    end

    if target.health > 0 then
        self:ApplyRiders(user, target, skillData, log, logIcons, Utils)
    end
end

-- Hit roll of a skill (75 + hit - dodge, between 10 and 95)
function Skill:RollHit(user, target, skillData, log, logIcons, Utils)
    local hitChance = 75 + (user.subStats.hit - target.subStats.dodge)
    hitChance = math.max(10, math.min(95, hitChance))
    if math.random(1, 100) > hitChance then
        Utils:AddLogEntry(log, logIcons, 0, 0, Lang:F("%s misses %s!", Lang:T(skillData.name), Lang:T(target.name)))
        target.popup = {text = "Miss", heal = false, miss = true, timer = 0.9}
        target.missed = true   -- Utils:SpawnSkillVfx draws no effect on it
        return false
    end
    target.missed = nil
    return true
end

-- Skill without damage on an enemy: hit and effects
function Skill:ApplySkillEffectOnly(user, target, skillData, log, logIcons, Utils)
    if self:RollHit(user, target, skillData, log, logIcons, Utils) then
        self:ApplyRiders(user, target, skillData, log, logIcons, Utils)
    end
end

-- Side effects after hitting: steal gold, dispel buffs and debuff
function Skill:ApplyRiders(user, target, skillData, log, logIcons, Utils)
    local CombatSystem = require("/Scripts/Core/CombatSystem.lua")

    -- Mug: steals half the enemy's gold, once per enemy (does not take it off the loot)
    if skillData.stealGold and user.gold then
        if target.stolen or (target.goldReward or 0) <= 0 then
            Utils:AddLogEntry(log, logIcons, 1, 0, "Nothing left to steal")
        else
            local amount = math.max(1, math.floor(target.goldReward / 2))
            user.gold = user.gold + amount
            target.stolen = true
            Utils:AddLogEntry(log, logIcons, 3, 0, Lang:F("You steal %s gold!", amount))
        end
    end

    -- Dispel: removes every buff of the target (permanent ones included)
    if skillData.dispel then
        local hadBuffs = false
        for _, turns in pairs(target.buffs or {}) do
            if turns > 0 then hadBuffs = true end
        end
        CombatSystem:ClearAllBuffs(target)
        target:updateSubStats()
        if hadBuffs then
            Utils:AddLogEntry(log, logIcons, 3, 0, Lang:F("%s loses all buffs!", Lang:T(target.name)))
        else
            Utils:AddLogEntry(log, logIcons, 1, 0, Lang:F("%s has no buffs", Lang:T(target.name)))
        end
    end

    -- Debuff (with chance debuffChance, 100 by default)
    if skillData.applyDebuff and math.random(1, 100) <= (skillData.debuffChance or 100) then
        local duration = skillData.debuffDuration or DEBUFF_DURATIONS[skillData.applyDebuff] or 3

        local applied, why = CombatSystem:ApplyStatus(target, skillData.applyDebuff, duration)
        if applied then
            local statusData = CombatSystem.StatusEffects[skillData.applyDebuff]
            if statusData then
                Utils:AddLogEntry(log, logIcons, 0, 0, Lang:F("%s is %s!", Lang:T(target.name), Lang:T(statusData.name)))
            end
            target:updateSubStats()
        elseif why == "thaw" then
            Utils:AddLogEntry(log, logIcons, 1, 0, Lang:F("%s is still thawing", Lang:T(target.name)))
        else
            Utils:AddLogEntry(log, logIcons, 0, 0, Lang:F("%s is immune!", Lang:T(target.name)))
        end
    end
end

---------------------------------------------------------------------------

return Skill
