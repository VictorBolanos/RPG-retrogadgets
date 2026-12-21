-- Skill.lua - Complete skill system
local BD = require("/Scripts/Data/BD.lua")
local Lang = require("/Scripts/Core/Lang.lua")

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

-- Puntos de skill que cuesta aprenderla (BD.skills[].skillCost, 1 si no se indica)
function Skill:GetCost(skillData)
    return (skillData and skillData.skillCost) or 1
end

-- ¿Tiene aprendida esta skill? (la lista puede venir de un guardado con ids en string)
function Skill:IsLearned(player, skillId)
    for _, learnedId in ipairs(player.skills or {}) do
        if tonumber(learnedId) == skillId then
            return true
        end
    end
    return false
end

-- Primera skill de un árbol (la de gridRow 0): es la raíz que abre todo el árbol
function Skill:GetTreeRoot(tree)
    for _, skill in ipairs(BD.skills) do
        if skill.tree == tree and skill.gridRow == 0 then
            return skill
        end
    end
    return nil
end

-- Devuelve la primera skill que falta para poder aprender skillData, o nil si no falta ninguna.
-- Recorre la cadena entera de requiredSkill (no solo la previa directa) y exige siempre la
-- raíz del árbol. Devuelve la más cercana a la raíz, para que el aviso diga por dónde empezar.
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

-- Devuelve canLearn, motivo y, si falta una skill previa, la skill que falta
function Skill:CanLearnSkill(player, skillId)
    local skillData = self:GetSkillData(skillId)
    if not skillData then return false, "Skill doesn't exist" end

    if self:IsLearned(player, skillId) then
        return false, "Already learned"
    end

    -- Skills previas: la cadena entera hasta la primera del árbol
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

    -- Golpe a cada objetivo. Las skills sin damageMultiplier (Mind Fog, Dispel) tiran
    -- igual el acierto y luego aplican solo su efecto.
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

    -- Efectos sobre uno mismo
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

    -- Buff propio (Battle Cry...)
    if skillData.applyBuff then
        CombatSystem:ApplyStatus(user, skillData.applyBuff, skillData.buffDuration or 3)
        local statusData = CombatSystem.StatusEffects[skillData.applyBuff]
        if statusData then
            Utils:AddLogEntry(log, logIcons, 3, 0, Lang:F("%s gains %s!", Lang:T(user.name), Lang:T(statusData.name)))
        end
        user:updateSubStats()
    end

    -- healed: vida recuperada, para la etiqueta del efecto propio (Utils:SpawnSkillVfx)
    return true, "Skill executed", healed
end

-- Daño, acierto, crítico y debuff de una skill sobre un solo objetivo
function Skill:ApplySkillHit(user, target, skillData, log, logIcons, Utils)
    local isPhysical = skillData.damageType == "physical"
    local baseDamage = isPhysical and user.subStats.attack or user.subStats.mAttack
    local defense = isPhysical and target.subStats.defense or target.subStats.mDefense

    local totalDamage = math.max(1, baseDamage * skillData.damageMultiplier - defense)

    if not self:RollHit(user, target, skillData, log, logIcons, Utils) then return end

    -- Check critical (bonusCrit: Backstab)
    local isCrit = math.random(1, 100) <= user.subStats.crit + (skillData.bonusCrit or 0)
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
        Utils:AddLogEntry(log, logIcons, 1, 0, Lang:F("Critical! %s takes %s damage!", Lang:T(target.name), totalDamage))
    else
        Utils:AddLogEntry(log, logIcons, 1, 0, Lang:F("%s takes %s damage", Lang:T(target.name), totalDamage))
    end

    if target.health > 0 then
        self:ApplyRiders(user, target, skillData, log, logIcons, Utils)
    end
end

-- Tirada de acierto de una skill (75 + hit - dodge, entre 10 y 95)
function Skill:RollHit(user, target, skillData, log, logIcons, Utils)
    local hitChance = 75 + (user.subStats.hit - target.subStats.dodge)
    hitChance = math.max(10, math.min(95, hitChance))
    if math.random(1, 100) > hitChance then
        Utils:AddLogEntry(log, logIcons, 0, 0, Lang:F("%s misses %s!", Lang:T(skillData.name), Lang:T(target.name)))
        target.popup = {text = "Miss", heal = false, timer = 0.9}
        return false
    end
    return true
end

-- Skill sin daño sobre un enemigo: acierto y efectos
function Skill:ApplySkillEffectOnly(user, target, skillData, log, logIcons, Utils)
    if self:RollHit(user, target, skillData, log, logIcons, Utils) then
        self:ApplyRiders(user, target, skillData, log, logIcons, Utils)
    end
end

-- Efectos secundarios tras acertar: robar oro, disipar buffs y debuff
function Skill:ApplyRiders(user, target, skillData, log, logIcons, Utils)
    local CombatSystem = require("/Scripts/Core/CombatSystem.lua")

    -- Mug: roba la mitad del oro del enemigo, una vez por enemigo (no resta del botin)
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

    -- Dispel: quita todos los buffs del objetivo (incluidos los permanentes)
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

    -- Debuff (con probabilidad debuffChance, 100 por defecto)
    if skillData.applyDebuff and math.random(1, 100) <= (skillData.debuffChance or 100) then
        local duration = skillData.debuffDuration or DEBUFF_DURATIONS[skillData.applyDebuff] or 3

        if CombatSystem:ApplyStatus(target, skillData.applyDebuff, duration) then
            local statusData = CombatSystem.StatusEffects[skillData.applyDebuff]
            if statusData then
                Utils:AddLogEntry(log, logIcons, 0, 0, Lang:F("%s is %s!", Lang:T(target.name), Lang:T(statusData.name)))
            end
            target:updateSubStats()
        else
            Utils:AddLogEntry(log, logIcons, 0, 0, Lang:F("%s is immune!", Lang:T(target.name)))
        end
    end
end

---------------------------------------------------------------------------

return Skill
