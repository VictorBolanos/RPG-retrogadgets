-- CombatSystem.lua - Turn-based combat system

local Lang = require("/Scripts/Core/Lang.lua")
local Sound = require("/Scripts/Core/Sound.lua")

local CombatSystem = {}

---------------------------------------------------------------------------
-- HELPER FUNCTIONS

-- Check if table contains value
local function tableContains(tbl, value)
    if not tbl then return false end
    for _, v in ipairs(tbl) do
        if v == value then return true end
    end
    return false
end

---------------------------------------------------------------------------
-- STATUS EFFECTS DEFINITIONS

CombatSystem.StatusEffects = {
    -- BUFFS (Row 0)
    regen = {
        type = "buff",
        sprite = {0, 0},
        activeColor = {100, 255, 100},  -- Light green
        grayColor = {60, 60, 60},
        name = "Regen",
        description = "Recovers 10% max HP per turn"
    },
    shield = {
        type = "buff",
        sprite = {1, 0},
        activeColor = {100, 200, 255},  -- Light blue
        grayColor = {60, 60, 60},
        name = "Shield",
        description = "Reduces damage taken by 40%"
    },
    strength = {
        type = "buff",
        sprite = {2, 0},
        activeColor = {255, 100, 100},  -- Light red
        grayColor = {60, 60, 60},
        name = "Strength",
        description = "Increases ATK by 40%"
    },
    haste = {
        type = "buff",
        sprite = {3, 0},
        activeColor = {255, 255, 100},  -- Yellow
        grayColor = {60, 60, 60},
        name = "Haste",
        description = "Increases Dodge by 30% and Crit by 15%"
    },
    focus = {
        type = "buff",
        sprite = {4, 0},
        activeColor = {150, 220, 255},  -- Bright blue
        grayColor = {60, 60, 60},
        name = "Focus",
        description = "+50% accuracy and +30% Magic ATK"
    },
    berserk = {
        type = "buff",
        sprite = {5, 0},
        activeColor = {255, 50, 50},  -- Deep red
        grayColor = {60, 60, 60},
        name = "Berserk",
        description = "ATK +60%, DEF -40%"
    },
    
    -- DEBUFFS (Row 1)
    bleeding = {
        type = "debuff",
        sprite = {0, 1},
        activeColor = {255, 0, 0},  -- Red
        grayColor = {60, 60, 60},
        name = "Bleeding",
        description = "Loses 6% max HP per turn"
    },
    poison = {
        type = "debuff",
        sprite = {1, 1},
        activeColor = {100, 255, 100},  -- Green
        grayColor = {60, 60, 60},
        name = "Poison",
        description = "Loses 8% max HP per turn"
    },
    burn = {
        type = "debuff",
        sprite = {2, 1},
        activeColor = {255, 165, 0},  -- Orange
        grayColor = {60, 60, 60},
        name = "Burn",
        description = "Loses 10% max HP per turn, -30% DEF"
    },
    freeze = {
        type = "debuff",
        sprite = {3, 1},
        activeColor = {100, 255, 255},  -- Cyan
        grayColor = {60, 60, 60},
        name = "Freeze",
        description = "Skips next turn and takes +40% damage"
    },
    paralyze = {
        type = "debuff",
        sprite = {4, 1},
        activeColor = {255, 255, 0},  -- Yellow
        grayColor = {60, 60, 60},
        name = "Paralyze",
        description = "50% chance to skip turn"
    },
    confusion = {
        type = "debuff",
        sprite = {5, 1},
        activeColor = {200, 100, 255},  -- Purple
        grayColor = {60, 60, 60},
        name = "Confusion",
        description = "40% chance to hit self"
    }
}

---------------------------------------------------------------------------
-- STATUS EFFECTS FUNCTIONS

-- Statuses that cost turns count down when their target takes its turn (CanAct), not at the
-- end of the round: one inflicted after the target has acted still costs it its next turn.
-- Damage statuses (bleeding, poison, burn) and buffs tick at the end of the round.
CombatSystem.TURN_STATUSES = {freeze = true, paralyze = true, confusion = true}
local PERMANENT = 999

-- Spends one turn of a turn status (permanent ones do not run out)
function CombatSystem:ConsumeTurn(target, statusName)
    local turns = target.debuffs and target.debuffs[statusName]
    if turns and turns > 0 and turns < PERMANENT then
        target.debuffs[statusName] = turns - 1
    end
end

-- Turn statuses do not outlive the fight (damage statuses do: poison keeps biting)
function CombatSystem:ClearTurnStatuses(target)
    if not target then return end
    for name in pairs(self.TURN_STATUSES) do
        if target.debuffs then target.debuffs[name] = nil end
    end
    target.thawed = nil
end

-- Returns true, or false and a reason: nil (immune), "resist" (gear) or "thaw" (it has just
-- lost a turn to freeze and cannot be frozen again this round, so no one gets locked)
function CombatSystem:ApplyStatus(target, statusName, duration)
    if not target then return false end

    local statusData = self.StatusEffects[statusName]
    if not statusData then return false end

    -- Check immunity
    if target.immunity and type(target.immunity) == "table" and tableContains(target.immunity, statusName) then
        return false
    end

    if statusName == "freeze" and target.thawed then
        return false, "thaw"
    end

    -- Gear resistances (Player:StatusResist: RESIST halves the chance, IMMUNE blocks it)
    if statusData.type ~= "buff" and target.StatusResist then
        local mult = target:StatusResist(statusName)
        if mult <= 0 or (mult < 1 and math.random() >= mult) then
            return false, "resist"
        end
    end
    
    -- Apply status (stacking adds turns; freeze does not stack, it keeps the longest)
    if statusData.type == "buff" then
        target.buffs = target.buffs or {}
        target.buffs[statusName] = (target.buffs[statusName] or 0) + duration
    elseif statusName == "freeze" then
        target.debuffs = target.debuffs or {}
        target.debuffs.freeze = math.max(target.debuffs.freeze or 0, duration)
    else  -- debuff
        target.debuffs = target.debuffs or {}
        target.debuffs[statusName] = (target.debuffs[statusName] or 0) + duration
    end
    
    return true
end

function CombatSystem:ClearAllDebuffs(target)
    target.debuffs = {}
end

function CombatSystem:ClearAllBuffs(target)
    target.buffs = {}
end

-- Damage (or healing, for regen) per turn of a status, scaled with max health
-- so it is worth the same against a 12 HP rat as against the player or a boss.
function CombatSystem:DotDamage(target, statusName)
    local maxHP = target.maxHealth or 1
    if statusName == "bleeding" then
        return math.max(1, math.floor(maxHP * 0.06))
    elseif statusName == "poison" then
        return math.max(2, math.floor(maxHP * 0.08))
    elseif statusName == "burn" then
        return math.max(3, math.floor(maxHP * 0.10))
    elseif statusName == "regen" then
        return math.max(3, math.floor(maxHP * 0.10))
    end
    return 0
end

---------------------------------------------------------------------------
-- Enemy group helpers

-- List of living enemies (in screen order)
function CombatSystem:GetAliveEnemies(enemies)
    local alive = {}
    for _, e in ipairs(enemies or {}) do
        if e.health > 0 then table.insert(alive, e) end
    end
    return alive
end

-- Target of an action: the chosen index if still alive; otherwise, the first living one
function CombatSystem:ResolveTarget(enemies, targetIndex)
    local e = enemies[targetIndex or 1]
    if e and e.health > 0 then return e end
    for _, other in ipairs(enemies) do
        if other.health > 0 then return other end
    end
    return nil
end

-- Announces new deaths in the log (only once per enemy)
function CombatSystem:CheckDeaths(enemies, log, logIcons, Utils)
    for _, e in ipairs(enemies) do
        if e.health <= 0 and not e.dead then
            e.dead = true
            Utils:AddLogEntry(log, logIcons, 3, 0, Lang:F("%s is defeated!", Lang:T(e.name)))
            Sound:Seq("enemyDie")
        end
    end
end

---------------------------------------------------------------------------
-- Damage after defence, shared by every attack (player, enemies and skills):
-- attack^2 / (attack + defence). Defence equal to the attack halves the blow, double
-- the attack leaves a third, and it never drops to a flat 1 nor ignores armour, so
-- the balance holds from the sewers to the last chapter. Minimum 1.
function CombatSystem:Mitigate(attack, defense)
    attack = math.max(0, attack or 0)
    defense = math.max(0, defense or 0)
    if attack <= 0 then return 1 end
    return math.max(1, attack * attack / (attack + defense))
end

---------------------------------------------------------------------------
-- Combat Turn Logic
-- enemies: list of Enemy (gameState.enemies). action.targetIndex picks the target.

-- Flee chance (%): 50 + 5 per point of speed over the average of the living
-- enemies, clamped to 10-90. The menu also uses it to show it.
function CombatSystem:FleeChance(player, enemies)
    local alive = self:GetAliveEnemies(enemies)
    if #alive == 0 then return 90 end
    local total = 0
    for _, e in ipairs(alive) do total = total + e.subStats.speed end
    local chance = 50 + math.floor((player.subStats.speed - total / #alive) * 5)
    return math.max(10, math.min(90, chance))
end

-- "defend" action: kicks in at the start of the round (player.defending), Enemy:Attack does half
-- damage and the player recovers 10% of their max mana (min. 2). Lasts until the end of the round.
-- "flee" action: FleeChance roll at the start of the round; on success, HandleFlee (no rewards).
function CombatSystem:ExecuteTurn(player, enemies, action, gameState, log, logIcons, Utils)
    if not gameState.inCombat then return end

    -- Can the player act this round? (a single roll: paralyze is random)
    local playerCanAct, playerReason = player:CanAct()
    player.defending = false

    -- Defending and fleeing resolve at the start of the round, before anyone
    if playerCanAct and action.type == "defend" then
        player.defending = true
        local manaGain = (player.maxMana > 0) and math.max(2, math.floor(player.maxMana * 0.1)) or 0
        player:plusMana(manaGain)
        if manaGain > 0 then
            Utils:AddLogEntry(log, logIcons, 1, 0, Lang:F("You raise your guard. +%s MP", manaGain))
        else
            Utils:AddLogEntry(log, logIcons, 1, 0, "You raise your guard.")
        end
        Sound:Seq("guard")
    elseif playerCanAct and action.type == "flee" then
        local chance = self:FleeChance(player, enemies)
        if math.random(1, 100) <= chance then
            Utils:AddLogEntry(log, logIcons, 1, 0, Lang:F("You run away! (%s%%)", chance))
            Sound:Seq("flee")
            self:HandleFlee(player, gameState, log, logIcons, Utils)
            return
        end
        Utils:AddLogEntry(log, logIcons, 0, 0, Lang:F("You couldn't escape! (%s%%)", chance))
        Sound:Seq("error")
    end

    -- Initiative: speed + 1d10 for each living actor; the player wins ties
    local actors = {{isPlayer = true, init = player.subStats.speed + math.random(0, 10)}}
    for _, e in ipairs(enemies) do
        if e.health > 0 then
            table.insert(actors, {isPlayer = false, enemy = e, init = e.subStats.speed + math.random(0, 10)})
        end
    end
    table.sort(actors, function(a, b)
        if a.init == b.init then
            return a.isPlayer and not b.isPlayer
        end
        return a.init > b.init
    end)

    for _, actor in ipairs(actors) do
        if actor.isPlayer then
            if not playerCanAct then
                Utils:AddLogEntry(log, logIcons, 0, 0, Lang:F("You are %s and can't act!", Lang:T(playerReason)))
            else
                -- Confusion spends a turn whenever the player acts (defending and fleeing too)
                local confused = player.debuffs and (player.debuffs.confusion or 0) > 0
                self:ConsumeTurn(player, "confusion")
                if action.type ~= "defend" and action.type ~= "flee" then
                    self:ExecutePlayerAction(player, enemies, action, log, logIcons, Utils, confused)
                end
            end
        elseif actor.enemy.health > 0 then
            local enemy = actor.enemy
            local canAct, reason = enemy:CanAct()
            if not canAct then
                Utils:AddLogEntry(log, logIcons, 0, 0, Lang:F("%s is %s and can't act!", Lang:T(enemy.name), Lang:T(reason)))
            else
                -- enemies: for reinforcements (a new reinforcement acts from the next round)
                local enemyAction = enemy:DecideAction(player, log, logIcons, Utils, enemies)
                enemy:ExecuteAction(enemyAction, player, log, logIcons, Utils, enemies)
            end
        end

        self:CheckDeaths(enemies, log, logIcons, Utils)
        if #self:GetAliveEnemies(enemies) == 0 then
            self:HandleVictory(player, enemies, gameState, log, logIcons, Utils)
            return
        end
        if player.health <= 0 then
            self:HandleDefeat(player, gameState, log, logIcons, Utils)
            return
        end
    end

    -- End of round: everyone's statuses
    player:UpdateBuffs(log, logIcons, Utils)
    player:UpdateDebuffs(log, logIcons, Utils)
    for _, e in ipairs(enemies) do
        if e.health > 0 then
            e:UpdateDebuffs(log, logIcons, Utils)
            e:UpdateBuffs(log, logIcons, Utils)
        end
    end

    self:CheckDeaths(enemies, log, logIcons, Utils)
    if #self:GetAliveEnemies(enemies) == 0 then
        self:HandleVictory(player, enemies, gameState, log, logIcons, Utils)
        return
    end

    -- Mana regeneration per round (sub-stat manaRegen = 0.5*INT, half per round)
    if player.maxMana > 0 and player.mana < player.maxMana then
        player:plusMana(math.max(1, math.floor((player.subStats.manaRegen or 0) / 2)))
    end

    -- Apply hunger/sleep decay
    player:ApplyHungerSleepDecay(log, logIcons, Utils)

    -- The guard only lasts this round
    player.defending = false

    if player.health <= 0 then
        self:HandleDefeat(player, gameState, log, logIcons, Utils)
        return
    end

    -- Reset player turn for next round
    gameState.playerTurn = true
end

-- Successful flight: end of combat without rewards; Z goes on to onFlee
function CombatSystem:HandleFlee(player, gameState, log, logIcons, Utils)
    player.defending = false
    self:ClearTurnStatuses(player)
    gameState.inCombat = false
    gameState.enemies = {}
    gameState.targetIndex = 1
    gameState.selectingTarget = false
    gameState.pendingAction = nil
    gameState.combatMenuActive = false
    gameState.playerTurn = true
    gdt.VideoChip2:Clear(color.black)
    gameState.waitingForInput = true
    gameState.nextEvent = gameState.combatFleeEvent
end

---------------------------------------------------------------------------
-- Player Action Execution

-- confused: the player started this turn confused (ExecuteTurn has already spent the turn)
function CombatSystem:ExecutePlayerAction(player, enemies, action, log, logIcons, Utils, confused)
    -- Check Confusion FIRST (before any action)
    if confused then
        if math.random(100) <= 40 then
            -- Hit yourself instead
            local selfDamage = math.max(1, math.floor(player.subStats.attack * 0.5))
            player:minusHealth(selfDamage)
            Utils:AddLogEntry(log, logIcons, 0, 0, Lang:F("Confused! You hit yourself for %s damage!", selfDamage))
            Sound:Seq("hurt")
            return
        end
    end

    if action.type == "skill" then
        local Skill = require("/Scripts/Core/Skill.lua")
        local skillData = Skill:GetSkillData(action.skillId)
        local targets = {}
        if skillData and skillData.target == "all" then
            targets = self:GetAliveEnemies(enemies)
        elseif skillData and skillData.target ~= "self" then
            local t = self:ResolveTarget(enemies, action.targetIndex)
            if t then targets = {t} end
        end
        local ok, _, healed = Skill:UseSkill(player, targets, action.skillId, log, logIcons, Utils)
        -- On-screen effect: over each target or, if on self, over the HUD
        if ok then
            Utils:SpawnSkillVfx(skillData, enemies, targets, healed)
        else
            Sound:Seq("error")
        end
    elseif action.type == "attack" then
        local enemy = self:ResolveTarget(enemies, action.targetIndex)
        if not enemy then return end

        -- Basic physical attack (always hits)
        local damage = self:Mitigate(player.subStats.attack, enemy.subStats.defense)

        -- Critical (x2)
        local isCrit = math.random(1, 100) <= player.subStats.crit
        if isCrit then
            damage = damage * 2
        end

        -- Apply enemy buffs (Shield)
        if enemy.buffs and enemy.buffs.shield and enemy.buffs.shield > 0 then
            damage = damage * 0.6
        end

        -- Apply enemy debuffs (Freeze)
        if enemy.debuffs and enemy.debuffs.freeze and enemy.debuffs.freeze > 0 then
            damage = damage * 1.4
        end

        damage = enemy:TakeDamage(math.max(1, damage))
        Sound:Seq(isCrit and "crit" or "hit")
        if isCrit then
            Utils:AddLogEntry(log, logIcons, 1, 0, Lang:F("Critical hit! %s takes %s damage!", Lang:T(enemy.name), damage))
        else
            Utils:AddLogEntry(log, logIcons, 1, 0, Lang:F("You attack %s: %s damage", Lang:T(enemy.name), damage))
        end
        self:WeaponOnHit(player, enemies, enemy, log, logIcons, Utils)
    elseif action.type == "item" then
        -- Item already used by player:useItem() before calling this
        Utils:AddLogEntry(log, logIcons, 1, 0, Lang:F("%s used %s!", player.name, Lang:T(action.itemName)))
    end
end

-- Elemental weapons, by the status they inflict: turns of the status, the hit effect
-- (every blow) and the burst when the status takes hold (vfx name, tint and sound)
CombatSystem.WEAPON_ELEMENTS = {
    burn      = {turns = 2, hit = "ember", burst = "fire"},
    poison    = {turns = 3, hit = "venom", burst = "fog", tint = {120, 255, 120}},
    freeze    = {turns = 1, hit = "frost", burst = "ice"},
    paralyze  = {turns = 2, hit = "spark", burst = "bolt"},
    bleeding  = {turns = 3, hit = "blood", burst = "slash", tint = {255, 90, 90}},
    confusion = {turns = 2, hit = "hex", burst = "fog"},
}
local BURST_DELAY = 0.28  -- the burst plays as the hit slash ends

-- Elemental weapons: a "N% status" tag on a weapon in either hand ("15% burn") paints
-- its elemental slash on every basic attack and gives an N% chance of inflicting the status
function CombatSystem:WeaponOnHit(player, enemies, enemy, log, logIcons, Utils)
    if not enemy then return end
    local delay = 0
    for _, slot in ipairs({"rHand", "lHand"}) do
        local data = Utils:GetItemData(player.equipment and player.equipment[slot])
        if data and data.type == "weapon" then
            for _, tag in ipairs(data.effectTags or {}) do
                local chance, status = tag:match("^(%d+)%% (%a+)$")
                local statusData = status and self.StatusEffects[status]
                local element = status and self.WEAPON_ELEMENTS[status]
                if statusData and element then
                    Utils:SpawnHitVfx(element.hit, enemies, enemy, delay)
                    if enemy.health > 0 and math.random(1, 100) <= tonumber(chance)
                        and self:ApplyStatus(enemy, status, element.turns) then
                        Utils:SpawnHitVfx(element.burst, enemies, enemy, delay + BURST_DELAY, element.tint)
                        Utils:AddLogEntry(log, logIcons, 1, 0, Lang:F("%s is %s!", Lang:T(enemy.name), Lang:T(statusData.name)))
                        Sound:Seq("skill_" .. element.burst)
                        if enemy.updateSubStats then enemy:updateSubStats() end
                    end
                    delay = delay + BURST_DELAY  -- a second elemental weapon strikes after the first
                end
            end
        end
    end
end

---------------------------------------------------------------------------
-- Combat Victory: rewards of every enemy in the group

function CombatSystem:HandleVictory(player, enemies, gameState, log, logIcons, Utils)
    self:ClearTurnStatuses(player)
    local totalExp, totalGold = 0, 0
    local drops = {}
    -- Kills by enemy name (counted by the bounty board, Scripts/Core/Bounty.lua)
    gameState.kills = gameState.kills or {}
    for _, e in ipairs(enemies) do
        if e.name then gameState.kills[e.name] = (gameState.kills[e.name] or 0) + 1 end
    end
    for _, e in ipairs(enemies) do
        totalExp = totalExp + (e.expReward or 0)
        totalGold = totalGold + (e.goldReward or 0)
        for _, itemName in ipairs(e:GetDrops()) do
            table.insert(drops, itemName)
        end
    end

    Utils:AddLogEntry(log, logIcons, 3, 0, "Victory!")
    Sound:Jingle("victory")

    player.gold = player.gold + totalGold
    Utils:AddLogEntry(log, logIcons, 1, 0, Lang:F("You gained %s EXP and %s gold", totalExp, totalGold))

    local pointsBefore, skillPointsBefore = player.points, player.skillPoints
    local levels = player:addExp(totalExp)
    if levels and levels > 0 then
        Utils:AddLogEntry(log, logIcons, 3, 0, Lang:F("Level up! You are now level %s!", player.level))
        Sound:Jingle("levelUp")
        -- How much was gained and where to spend it (S sheet, D skill tree); the S and D LEDs light up
        Utils:AddLogEntry(log, logIcons, 3, 0, Lang:F("+%s stat pts (S), +%s skill pts (D). HP and MP restored.",
            player.points - pointsBefore, player.skillPoints - skillPointsBefore))
    end

    -- Item drops
    for _, itemName in ipairs(drops) do
        if player:addItemToInventory(itemName, 1) then
            Utils:AddLogEntry(log, logIcons, 1, 0, Lang:F("You get: %s", Lang:T(itemName)))
        else
            Utils:AddLogEntry(log, logIcons, 0, 0, Lang:F("No room for %s", Lang:T(itemName)))
        end
    end

    -- Clear combat state
    player.defending = false
    gameState.inCombat = false
    gameState.enemies = {}
    gameState.targetIndex = 1
    gameState.selectingTarget = false
    gameState.pendingAction = nil
    gameState.combatMenuActive = false
    gameState.playerTurn = true
    gdt.VideoChip2:Clear(color.black)
    gameState.waitingForInput = true
    gameState.nextEvent = gameState.combatVictoryEvent
end

---------------------------------------------------------------------------
-- Combat Defeat

function CombatSystem:HandleDefeat(player, gameState, log, logIcons, Utils)
    Utils:AddLogEntry(log, logIcons, 0, 0, "You have been defeated...")
    Sound:Jingle("defeat")

    player.defending = false
    gameState.inCombat = false
    gameState.enemies = {}
    gameState.selectingTarget = false
    gameState.pendingAction = nil
    gameState.combatMenuActive = false
    gdt.VideoChip2:Clear(color.black)
    gameState.gameOver = true
end

---------------------------------------------------------------------------

return CombatSystem

