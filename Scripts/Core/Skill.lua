-- Skill.lua - Complete skill system
local BD = require("/Scripts/Data/BD.lua")

local Skill = {}

-- Duración por defecto de cada debuff aplicado por una skill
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

function Skill:CanLearnSkill(player, skillId)
    local skillData = self:GetSkillData(skillId)
    if not skillData then return false, "Skill doesn't exist" end

    -- Check if already learned
    for _, learnedId in ipairs(player.skills) do
        if learnedId == skillId then
            return false, "Already learned"
        end
    end

    -- Check required level
    if player.level < skillData.requiredLevel then
        return false, "Insufficient level"
    end

    -- Check prerequisite skill
    if skillData.requiredSkill then
        local hasPrerequisite = false
        for _, learnedId in ipairs(player.skills) do
            if learnedId == skillData.requiredSkill then
                hasPrerequisite = true
                break
            end
        end
        if not hasPrerequisite then
            return false, "Missing prerequisite"
        end
    end

    -- Check skill points
    if player.skillPoints < 1 then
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
    player.skillPoints = player.skillPoints - 1

    -- If passive, apply bonus immediately
    self:ApplyPassiveBonus(player, skillData)

    return true, "Skill learned!"
end

-- Suma el statBonus de una pasiva al jugador (al aprenderla y al cargar partida)
function Skill:ApplyPassiveBonus(player, skillData)
    if skillData and skillData.type == "passive" and skillData.statBonus then
        for stat, bonus in pairs(skillData.statBonus) do
            player.equipmentStatBonuss[stat] = (player.equipmentStatBonuss[stat] or 0) + bonus
        end
        player:updateSubStats()
    end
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

function Skill:UnequipSkill(player, slot)
    player.selectedSkills[slot] = nil
    return true, "Skill unequipped"
end

---------------------------------------------------------------------------
-- Skill execution in combat
-- targets: lista de objetivos (vacía para target = "self").
-- CombatSystem:ExecutePlayerAction la construye según skillData.target.

function Skill:UseSkill(user, targets, skillId, log, logIcons, Utils)
    local skillData = self:GetSkillData(skillId)
    if not skillData then return false, "Skill doesn't exist" end

    -- Check mana
    if user.mana < skillData.manaCost then
        Utils:AddLogEntry(log, logIcons, 0, 0, user.name.." has no mana!")
        return false, "No mana"
    end

    -- Consume mana
    user.mana = math.max(0, user.mana - skillData.manaCost)

    if skillData.target == "all" then
        Utils:AddLogEntry(log, logIcons, 1, 0, user.name.." used "..skillData.name.." on all enemies!")
    else
        Utils:AddLogEntry(log, logIcons, 1, 0, user.name.." used "..skillData.name.."!")
    end

    -- Golpe a cada objetivo (las skills "self" no tienen damageMultiplier)
    if skillData.damageMultiplier and skillData.target ~= "self" then
        for _, target in ipairs(targets or {}) do
            if target.health > 0 then
                self:ApplySkillHit(user, target, skillData, log, logIcons, Utils)
            end
        end
    end

    -- Buff propio (Battle Cry...)
    if skillData.applyBuff then
        local CombatSystem = require("/Scripts/Core/CombatSystem.lua")
        CombatSystem:ApplyStatus(user, skillData.applyBuff, skillData.buffDuration or 3)
        local statusData = CombatSystem.StatusEffects[skillData.applyBuff]
        if statusData then
            Utils:AddLogEntry(log, logIcons, 3, 0, user.name.." gains "..statusData.name.."!")
        end
        user:updateSubStats()
    end

    return true, "Skill executed"
end

-- Daño, acierto, crítico y debuff de una skill sobre un solo objetivo
function Skill:ApplySkillHit(user, target, skillData, log, logIcons, Utils)
    local isPhysical = skillData.damageType == "physical"
    local baseDamage = isPhysical and user.subStats.attack or user.subStats.mAttack
    local defense = isPhysical and target.subStats.defense or target.subStats.mDefense

    local totalDamage = math.max(1, baseDamage * skillData.damageMultiplier - defense)

    -- Check hit
    local hitChance = 75 + (user.subStats.hit - target.subStats.dodge)
    hitChance = math.max(10, math.min(95, hitChance))

    if math.random(1, 100) > hitChance then
        Utils:AddLogEntry(log, logIcons, 0, 0, skillData.name.." misses "..target.name.."!")
        return
    end

    -- Check critical
    local isCrit = math.random(1, 100) <= user.subStats.crit
    if isCrit then
        totalDamage = totalDamage * 2
    end

    -- Shield / Freeze del objetivo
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
        Utils:AddLogEntry(log, logIcons, 1, 0, "Critical! "..target.name.." takes "..totalDamage.." damage!")
    else
        Utils:AddLogEntry(log, logIcons, 1, 0, target.name.." takes "..totalDamage.." damage")
    end

    -- Debuff (con probabilidad debuffChance, 100 por defecto)
    if skillData.applyDebuff and target.health > 0
        and math.random(1, 100) <= (skillData.debuffChance or 100) then
        local CombatSystem = require("/Scripts/Core/CombatSystem.lua")
        local duration = DEBUFF_DURATIONS[skillData.applyDebuff] or 3

        if CombatSystem:ApplyStatus(target, skillData.applyDebuff, duration) then
            local statusData = CombatSystem.StatusEffects[skillData.applyDebuff]
            if statusData then
                Utils:AddLogEntry(log, logIcons, 0, 0, target.name.." is "..statusData.name.."!")
            end
            target:updateSubStats()
        else
            Utils:AddLogEntry(log, logIcons, 0, 0, target.name.." is immune!")
        end
    end
end

---------------------------------------------------------------------------

return Skill
