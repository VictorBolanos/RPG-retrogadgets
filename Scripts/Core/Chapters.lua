-- Chapters.lua - Chapter and event engine (common to all cartridges).
-- Each story's data is in Scripts/Carts/CartN/CNChapters.lua.
local Enemy = require("/Scripts/Core/Enemy.lua")
local BD = require("/Scripts/Data/BD.lua")
local Lang = require("/Scripts/Core/Lang.lua")
local WorldMap = require("/Scripts/Core/WorldMap.lua")
local Sound = require("/Scripts/Core/Sound.lua")

local Chapters = {}

---------------------------------------------------------------------------
-- Event Data Retrieval

-- Chapters by number of the active cartridge: Cartridge:Load puts the cartridge's list here
-- (for example C1Chapters.list). chapter_end only moves to the next one if its
-- startEvent exists (0 if it has none).
Chapters.list = {}

function Chapters:GetChapter(chapter)
    return self.list[chapter or 0]
end

function Chapters:GetEvent(chapter, eventId)
    local data = self:GetChapter(chapter)
    if data then
        return data.events[eventId]
    end
    return nil
end

-- Phase (and with it the background) that holds the event; if it is in none, phase 1
function Chapters:GetCurrentPhase(chapter, eventId)
    local data = self:GetChapter(chapter)
    if not data then return nil end
    for _, phase in pairs(data.phases) do
        for _, evId in ipairs(phase.events) do
            if evId == eventId then
                return phase
            end
        end
    end
    return data.phases[1]
end

-- Map place (WorldMap) where the event happens: the one in chapter.places (id -> list of events)
-- or, if it is in none, its phase's place. nil if the chapter says nothing.
local placeIndex = setmetatable({}, {__mode = "k"})  -- cache per chapter: eventId -> place

function Chapters:GetPlace(chapter, eventId)
    local data = self:GetChapter(chapter)
    if not data then return nil end
    local index = placeIndex[data]
    if not index then
        index = {}
        for place, events in pairs(data.places or {}) do
            for _, evId in ipairs(events) do index[evId] = place end
        end
        placeIndex[data] = index
    end
    if index[eventId] then return index[eventId] end
    local phase = self:GetCurrentPhase(chapter, eventId)
    return phase and phase.place or nil
end

-- Background of an event (key of BD.sheets.backgrounds). Priority: the event's own
-- (event.background), the chapter's eventBackgrounds ({bgKey = {eventIds}}: a room inside
-- a place, like a crypt), the chapter's backgrounds by place ({place = bgKey}: taverns,
-- halls, caves...) and last the phase's background.
local bgIndex = setmetatable({}, {__mode = "k"})  -- cache per chapter: eventId -> bgKey

function Chapters:GetBackground(chapter, eventId)
    local data = self:GetChapter(chapter)
    if not data then return nil end
    local event = data.events and data.events[eventId]
    if event and event.background then return event.background end
    local index = bgIndex[data]
    if not index then
        index = {}
        for key, events in pairs(data.eventBackgrounds or {}) do
            for _, evId in ipairs(events) do index[evId] = key end
        end
        bgIndex[data] = index
    end
    if index[eventId] then return index[eventId] end
    local place = self:GetPlace(chapter, eventId)
    if place and data.backgrounds and data.backgrounds[place] then return data.backgrounds[place] end
    local phase = self:GetCurrentPhase(chapter, eventId)
    return phase and phase.background or nil
end

-- All the places of a chapter (those in places and those of its phases)
function Chapters:PlacesOf(chapter)
    local data = self:GetChapter(chapter)
    local out = {}
    if not data then return out end
    for place in pairs(data.places or {}) do table.insert(out, place) end
    for _, phase in pairs(data.phases or {}) do
        if phase.place then table.insert(out, phase.place) end
    end
    return out
end

-- Travel from the map: hubs = {place = event} of the chapter (the place's entry: its main
-- decision or a branch that leads to it). You only travel while waiting on a decision in a place that
-- has a hub: places without a hub (the boss's, the final scene) do not let you leave mid scene.
function Chapters:HubOf(chapter, place)
    local data = self:GetChapter(chapter)
    return data and data.hubs and place and data.hubs[place] or nil
end

function Chapters:AtHub(chapter, eventId, gameState)
    if not gameState.waitingForDecision then return false end
    return self:HubOf(chapter, self:GetPlace(chapter, eventId)) ~= nil
end

-- Places closed once the chapter's story is done: closed = {place = flag} of the chapter.
-- With the flag set you cannot travel there from the map, and decision options that lead
-- into the place (from another place) are hidden, so a beaten boss cannot be re-entered
-- while you finish your business before leaving.
function Chapters:IsClosed(chapter, place, gameState)
    local data = self:GetChapter(chapter)
    local flag = data and data.closed and place and data.closed[place]
    return (flag and (gameState.flags or {})[flag]) and true or false
end

---------------------------------------------------------------------------
-- Free exploration: resume each place and travel between them from the map
--
-- * gameState.resume[place] = the last decision you reached in that place (saved with
--   the game and cleared on changing chapter).
-- * Travelling is only done from the map (M, then Z on a visited place of the chapter): the
--   decisions never get a "Travel" option, so their own options (go to a place, go back) are the
--   only way on foot. The first landing decision with a visited neighbour shows a one-time tip.
-- * On returning to a place from the map, Chapters:TravelTarget picks the event: if the
--   saved decision is a "landing" one (the one that reaches the hub without going through another decision),
--   you enter through the hub, so its pending scenes fire (quest rewards, first
--   visits...); if it is an inner decision (talking to someone, a corner of the place), you go back
--   right there.

-- Landing decisions of a place: the ones reached from its hub following dialogues,
-- rewards and branches (both arms), without going through another decision. Cached per chapter.
function Chapters:LandingsOf(chapter, place)
    local data = self:GetChapter(chapter)
    local hub = self:HubOf(chapter, place)
    if not data or not hub then return {} end
    data._landings = data._landings or {}
    if data._landings[place] then return data._landings[place] end
    local out, seen, stack = {}, {}, {hub}
    while #stack > 0 do
        local id = table.remove(stack)
        local ev = id and not seen[id] and data.events[id]
        if ev then
            seen[id] = true
            if ev.type == "decision" then
                out[id] = true
            elseif ev.type == "branch" then
                table.insert(stack, ev.onTrue)
                table.insert(stack, ev.onFalse)
            elseif ev.type == "dialogue" or ev.type == "reward" then
                table.insert(stack, ev.nextEvent)
            end
        end
    end
    data._landings[place] = out
    return out
end

-- Event reached when travelling to a place (see above). nil if the place has no hub.
function Chapters:TravelTarget(chapter, place, gameState)
    local hub = self:HubOf(chapter, place)
    if not hub or self:IsClosed(chapter, place, gameState) then return nil end
    local last = (gameState.resume or {})[place]
    local ev = last and self:GetEvent(chapter, last)
    if ev and ev.type == "decision" and self:GetPlace(chapter, last) == place
        and not self:LandingsOf(chapter, place)[last] then
        return last
    end
    return hub
end

-- Places next to the given one (path on the map), visited and with a hub in the chapter:
-- list of map nodes, in the order of their paths
function Chapters:Neighbours(chapter, place, gameState)
    local out = {}
    local node, mapId = WorldMap:FindNode(place)
    local map = node and WorldMap:GetMap(mapId)
    if not map then return out end
    local flags = gameState.flags or {}
    for _, link in ipairs(map.links or {}) do
        local other = (link[1] == place and link[2]) or (link[2] == place and link[1]) or nil
        if other and flags["map_" .. other] and self:HubOf(chapter, other)
            and not self:IsClosed(chapter, other, gameState) then
            local n = WorldMap:FindNode(other)
            if n then table.insert(out, n) end
        end
    end
    return out
end

-- Travels to a place of the current chapter: log, sound and its event (TravelTarget)
function Chapters:TravelTo(place, player, gameState, log, logIcons, Utils)
    local target = self:TravelTarget(player.chapter, place, gameState)
    if not target then return false end
    local node = WorldMap:FindNode(place)
    Utils:AddLogEntry(log, logIcons, 6, 0, Lang:F("You travel to %s.", Lang:T(node and node.name or place)))
    Sound:Play("door")
    self:ExecuteEvent(target, player, gameState, log, logIcons, Utils)
    return true
end

-- On loading a game: silently marks the places of the previous chapters and the current one
-- (games from before the map do not have them)
function Chapters:RestoreMap(gameState, chapter, eventId)
    for c = 0, (chapter or 0) - 1 do
        for _, place in ipairs(self:PlacesOf(c)) do
            WorldMap:Visit(gameState, place)
        end
    end
    WorldMap:Visit(gameState, self:GetPlace(chapter, eventId))
    WorldMap.fresh = false
end

---------------------------------------------------------------------------
-- Event Handlers (dispatch only, no logic)

function Chapters:ExecuteEvent(eventId, player, gameState, log, logIcons, Utils)
    local event = self:GetEvent(player.chapter, eventId)
    if not event then
        return
    end

    -- Place card: walking or travelling into another place first shows its card
    -- (GameController sets onPlaceChange); the event runs when the card ends. Not after
    -- loading (lastPlace is nil), nor in combat, nor for a chapter end.
    local place = self:GetPlace(player.chapter, eventId)
    if place and event.type ~= "chapter_end" then
        local last = gameState.lastPlace
        gameState.lastPlace = place
        if last and last ~= place and not gameState.inCombat and self.onPlaceChange then
            local resume = function()
                self:ExecuteEvent(eventId, player, gameState, log, logIcons, Utils)
            end
            if self.onPlaceChange(place, eventId, resume) then
                return {type = "place_card"}
            end
        end
    end

    -- Current event (used by the phase/background and the save)
    gameState.currentEvent = eventId

    -- setFlag (optional, any type): sets a story flag as soon as the event is entered
    if event.setFlag then
        gameState.flags = gameState.flags or {}
        gameState.flags[event.setFlag] = true
    end

    -- sound (optional, any type): effect on entering the event (name in Sound.sfx)
    if event.sound then
        Sound:Seq(event.sound)
    end

    -- Map: the event's place becomes visited (the first time, a note in the log);
    -- reveal (optional) uncovers places on the map without visiting them
    local newPlace = WorldMap:Visit(gameState, self:GetPlace(player.chapter, eventId))
    if newPlace then
        Utils:AddLogEntry(log, logIcons, 6, 0, Lang:F("New place: %s", Lang:T(newPlace.name)))
        Sound:Seq("discover")
    end
    if event.reveal then
        WorldMap:Reveal(gameState, event.reveal)
        if not newPlace then Sound:Seq("discover") end
        Utils:AddLogEntry(log, logIcons, 6, 0, "Your map has new places.")
    end

    -- Side quests (optional, any type): they only note it in the log; their state is flags
    if event.questStart then
        Utils:AddLogEntry(log, logIcons, 3, 0, Lang:F("New quest: %s", Lang:T(event.questStart)))
        Sound:Seq("discover")
    end
    if event.questDone then
        Utils:AddLogEntry(log, logIcons, 3, 0, Lang:F("Quest done: %s", Lang:T(event.questDone)))
        Sound:Seq("upgrade")
    end

    -- Instant branch: does not count as a turn (no buffs nor regeneration)
    if event.type == "branch" then
        return self:HandleBranch(event, player, gameState, log, logIcons, Utils)
    end

    -- Update player status effects each turn (outside combat)
    if not gameState.inCombat then
        player:UpdateBuffs(log, logIcons, Utils)
        player:UpdateDebuffs(log, logIcons, Utils)

        -- Natural regeneration (sub-stat healthRegen = 0.5*VIT, half per event):
        -- only on a full stomach (hunger >= 25) and without killing nor healing a dead player
        if player.health > 0 and player.health < player.maxHealth and player.hunger >= 25 then
            player:plusHealth(math.max(1, math.floor((player.subStats.healthRegen or 0) / 2)))
        end

        -- Zone hazard (cold, heat, darkness, gas): notice on entering and damage every few events
        self:ApplyHazard(eventId, player, gameState, log, logIcons, Utils)
    end

    if event.type == "dialogue" then
        return self:HandleDialogue(event, player, gameState, log, logIcons, Utils)

    elseif event.type == "decision" then
        return self:HandleDecision(event, player, gameState, log, logIcons, Utils)

    elseif event.type == "combat" then
        return self:HandleCombat(event, player, gameState, log, logIcons, Utils)

    elseif event.type == "reward" then
        return self:HandleReward(event, player, gameState, log, logIcons, Utils)

    elseif event.type == "check" then
        return self:HandleCheck(event, player, gameState, log, logIcons, Utils)

    elseif event.type == "rest" then
        return self:HandleRest(event, player, gameState, log, logIcons, Utils)

    elseif event.type == "shop" then
        return self:HandleShop(event, player, gameState, log, logIcons, Utils)

    elseif event.type == "stash" then
        return self:HandleStash(event, player, gameState, log, logIcons, Utils)

    elseif event.type == "chapter_end" then
        return self:HandleChapterEnd(event, player, gameState, log, logIcons, Utils)

    elseif event.type == "explore" then
        return self:HandleExplore(event, player, gameState, log, logIcons, Utils)

    elseif event.type == "forge" then
        return self:HandleForge(event, player, gameState, log, logIcons, Utils)

    elseif event.type == "minigame" then
        return self:HandleMinigame(event, player, gameState, log, logIcons, Utils)

    elseif event.type == "socket" then
        return self:HandleSocket(event, player, gameState, log, logIcons, Utils)
    end
end

function Chapters:HandleDialogue(event, player, gameState, log, logIcons, Utils)
    Utils:AddLogEntry(log, logIcons, 1, 0, event.text)

    gameState.waitingForInput = true
    gameState.nextEvent = event.nextEvent

    return {type = "dialogue", waitInput = true}
end

-- Conditions (all optional; if there are several, all must hold):
--   ifFlag / ifNotFlag = "name"        story flag set (or not) with setFlag
--   ifItem = "item", ifCount = N       carry at least N (1 by default) in the inventory
--   ifGold = N                         carry at least N gold
--   ifFlags = {"a", "b", ...}, atLeast = N   at least N of those flags set (all of them without atLeast)
-- Used by decision options and "branch" events.
function Chapters:CheckCondition(cond, player, gameState)
    local flags = gameState.flags or {}
    if cond.ifFlag and not flags[cond.ifFlag] then return false end
    if cond.ifNotFlag and flags[cond.ifNotFlag] then return false end
    if cond.ifItem and ((player.inventory or {})[cond.ifItem] or 0) < (cond.ifCount or 1) then return false end
    if cond.ifGold and (player.gold or 0) < cond.ifGold then return false end
    if cond.ifFlags then
        local count = 0
        for _, flag in ipairs(cond.ifFlags) do
            if flags[flag] then count = count + 1 end
        end
        if count < (cond.atLeast or #cond.ifFlags) then return false end
    end
    return true
end

-- Quest journal. Each chapter may declare
--   quests = {{name = "...", start = flag, done = flag, doneText = "...",
--              hints = {{ifFlag/ifNotFlag/ifItem/ifCount/ifGold..., text = "..."}, ..., {text = "..."}}}}
-- The state comes from the flags (nothing else is saved): a quest is open if its start
-- flag is set and closed if its done flag is set too. The hint is the first of hints that
-- meets its condition (the last one, without a condition, is the default).
-- Returns {name, done, hint}: open ones first and then the done ones, from the newest chapter to the oldest.
-- Reward of a quest: the one of the chapter event with questDone = its name
-- (items, gold and exp). A quest can end in several ways, each with its own reward
-- event: the one whose setFlag is set wins (the one the player went through); if none
-- is, the lowest event id. The candidates are worked out once and kept in the quest.
function Chapters:QuestReward(chapterId, quest, flags)
    if quest.rewards == nil then
        local ids = {}
        for id, ev in pairs(self.list[chapterId].events or {}) do
            if ev.questDone == quest.name then table.insert(ids, id) end
        end
        table.sort(ids)
        quest.rewards = {}
        for _, id in ipairs(ids) do
            local ev = self.list[chapterId].events[id]
            table.insert(quest.rewards, {flag = ev.setFlag,
                items = ev.items or {}, gold = ev.gold or 0, exp = ev.exp or 0})
        end
    end
    flags = flags or {}
    for _, r in ipairs(quest.rewards) do
        if r.flag and flags[r.flag] then return r end
    end
    return quest.rewards[1]
end

-- Started quests, in order: open, completed and failed.
-- Failed: its `fail` flag is set, or its chapter already ended without completing it.
-- Each entry: name, state ("open" | "done" | "failed"), hint, place (map place
-- of the active hint or of the quest) and reward. Returns the list and the counts.
function Chapters:Quests(player, gameState)
    local flags = gameState.flags or {}
    local ids = {}
    for id in pairs(self.list or {}) do table.insert(ids, id) end
    table.sort(ids, function(a, b) return a > b end)
    local open, done, failed = {}, {}, {}
    for _, id in ipairs(ids) do
        for _, q in ipairs(self.list[id].quests or {}) do
            -- Also shown once done, even if nobody gave it (objective met before asking)
            if flags[q.start] or flags[q.done] then
                local entry = {name = q.name, reward = self:QuestReward(id, q, flags)}
                if flags[q.done] then
                    entry.state, entry.done = "done", true
                    entry.hint = q.doneText or "Quest done."
                    table.insert(done, entry)
                elseif (q.fail and flags[q.fail]) or id < (player.chapter or 0) then
                    entry.state = "failed"
                    entry.hint = q.failText or "Too late. This quest is lost."
                    table.insert(failed, entry)
                else
                    entry.state = "open"
                    entry.place = q.place
                    for _, h in ipairs(q.hints or {}) do
                        if self:CheckCondition(h, player, gameState) then
                            entry.hint = h.text
                            entry.place = h.place or q.place
                            break
                        end
                    end
                    table.insert(open, entry)
                end
            end
        end
    end
    local openCount, doneCount = #open, #done
    for _, entry in ipairs(done) do table.insert(open, entry) end
    for _, entry in ipairs(failed) do table.insert(open, entry) end
    return open, openCount, doneCount
end

function Chapters:HandleDecision(event, player, gameState, log, logIcons, Utils)
    Utils:AddLogEntry(log, logIcons, 3, 0, event.question)

    -- Clear any previous state
    gameState.waitingForInput = false
    gameState.nextEvent = nil

    -- Only the options whose conditions hold (each decision must have
    -- at least one option without conditions, like "Go back")
    -- (and not those that lead into a closed place, see IsClosed)
    local eventId = gameState.currentEvent
    local place = self:GetPlace(player.chapter, eventId)
    local options = {}
    for _, option in ipairs(event.options or {}) do
        local to = option.nextEvent and self:GetPlace(player.chapter, option.nextEvent)
        local target = option.nextEvent and self:GetEvent(player.chapter, option.nextEvent)
        if self:CheckCondition(option, player, gameState)
            and (to == place or (target and target.type == "chapter_end")
                or not self:IsClosed(player.chapter, to, gameState)) then
            table.insert(options, option)
        end
    end

    -- Free exploration: the decision is remembered in its place. Travelling is done from the map;
    -- the first time a landing decision has a visited neighbour, the log says how (once per game)
    if place and self:HubOf(player.chapter, place) then
        gameState.resume = gameState.resume or {}
        gameState.resume[place] = eventId
        gameState.flags = gameState.flags or {}
        if not gameState.flags.tip_travel and self:LandingsOf(player.chapter, place)[eventId]
            and #self:Neighbours(player.chapter, place, gameState) > 0 then
            gameState.flags.tip_travel = true
            Utils:AddLogEntry(log, logIcons, 6, 0, "Tip: open the map (M) and press Z on a place to travel.")
        end
    end

    -- Safeguard: if the conditions hide every option (e.g. when resuming an already
    -- exhausted decision), go back to the place's hub instead of leaving the game stuck
    if #options == 0 then
        local hub = place and self:HubOf(player.chapter, place)
        if hub and hub ~= eventId then
            if gameState.resume then gameState.resume[place] = nil end
            table.insert(options, {text = "Back", nextEvent = hub})
        end
    end

    gameState.currentDecision = {question = event.question, options = options}
    gameState.waitingForDecision = true

    -- Autosave at each decision (stable point: nothing half done)
    if gameState.onDecisionReached then
        gameState.onDecisionReached()
    end

    return {type = "decision", options = options}
end

-- Combat against one or several enemies: enemyIds = {...} (or enemyId, old format)
function Chapters:HandleCombat(event, player, gameState, log, logIcons, Utils)
    local ids = event.enemyIds or {event.enemyId}
    local enemies = {}
    for _, id in ipairs(ids) do
        local enemy = Enemy:new(id)
        if enemy then
            table.insert(enemies, enemy)
        end
    end

    if #enemies == 0 then
        -- Broken data: do not block the game
        gameState.waitingForInput = true
        gameState.nextEvent = event.onVictory
        return {type = "combat_skip"}
    end

    if #enemies == 1 then
        Utils:AddLogEntry(log, logIcons, 0, 0, Lang:F("A %s appears!", Lang:T(enemies[1].name)))
    else
        local names = {}
        for _, e in ipairs(enemies) do table.insert(names, Lang:T(e.name)) end
        Utils:AddLogEntry(log, logIcons, 0, 0, Lang:F("Enemies appear: %s!", table.concat(names, ", ")))
    end

    gameState.inCombat = true
    gameState.enemies = enemies
    gameState.targetIndex = 1
    gameState.selectingTarget = false
    gameState.pendingAction = nil
    gameState.combatVictoryEvent = event.onVictory
    gameState.combatDefeatEvent = event.onDefeat
    gameState.combatFleeEvent = event.onFlee      -- nil = no fleeing
    gameState.combatBoss = event.boss or false     -- boss music (Sound)
    gameState.playerTurn = true

    return {type = "combat_start", enemies = enemies}
end

function Chapters:HandleReward(event, player, gameState, log, logIcons, Utils)
    -- Remove items (hand-ins): removeItems = {{"item", N}, ...}
    for _, entry in ipairs(event.removeItems or {}) do
        if player:removeItemFromInventory(entry[1], entry[2] or 1) then
            Utils:AddLogEntry(log, logIcons, 1, 0, Lang:F("You give: %sx %s", entry[2] or 1, Lang:T(entry[1])))
        end
    end

    -- Add items
    for _, itemName in ipairs(event.items or {}) do
        if player:addItemToInventory(itemName, 1) then
            Utils:AddLogEntry(log, logIcons, 1, 0, Lang:F("You get: %s", Lang:T(itemName)))
            Sound:Seq("item")
        else
            Utils:AddLogEntry(log, logIcons, 0, 0, Lang:F("No room for %s", Lang:T(itemName)))
        end
    end

    -- Gold
    if event.gold then
        player.gold = math.max(0, player.gold + event.gold)
        if event.gold > 0 then Sound:Seq("coin") end
    end

    -- Health (negative = damage; outside combat it never kills)
    if event.health then
        if event.health >= 0 then
            player:plusHealth(event.health)
            if event.health > 0 then Sound:Seq("skill_heal") end
        else
            player:minusHealth(math.min(-event.health, player.health - 1))
            Sound:Seq("hurt")
        end
    end

    -- EXP (quests): levels up the same as in combat
    if event.exp then
        Utils:AddLogEntry(log, logIcons, 1, 0, Lang:F("You gained %s EXP", event.exp))
        local pointsBefore, skillPointsBefore = player.points, player.skillPoints
        local levels = player:addExp(event.exp)
        if levels and levels > 0 then
            Utils:AddLogEntry(log, logIcons, 3, 0, Lang:F("Level up! You are now level %s!", player.level))
            Sound:Jingle("levelUp")
            Utils:AddLogEntry(log, logIcons, 3, 0, Lang:F("+%s stat pts (S), +%s skill pts (D). HP and MP restored.",
                player.points - pointsBefore, player.skillPoints - skillPointsBefore))
        end
    end

    -- Modify hunger
    if event.hunger then
        player.hunger = math.min(100, player.hunger + event.hunger)
    end

    -- Modify sleep
    if event.sleepyness then
        player.sleepyness = math.min(100, player.sleepyness + event.sleepyness)
    end

    Utils:AddLogEntry(log, logIcons, 1, 0, event.text)

    gameState.waitingForInput = true
    gameState.nextEvent = event.nextEvent

    return {type = "reward"}
end

-- Picks an entry of the list by its weight (1 by default), only among those that meet
-- their conditions (ifFlag, ifNotFlag, ifItem...). nil if none is left.
function Chapters:PickWeighted(list, player, gameState)
    local pool, total = {}, 0
    for _, entry in ipairs(list or {}) do
        if self:CheckCondition(entry, player, gameState) and (entry.weight or 1) > 0 then
            table.insert(pool, entry)
            total = total + (entry.weight or 1)
        end
    end
    if total == 0 then return nil end
    local roll = math.random(1, total)
    for _, entry in ipairs(pool) do
        roll = roll - (entry.weight or 1)
        if roll <= 0 then return entry end
    end
    return pool[#pool]
end

-- Explore (repeatable, from a hub's decision; sets no flags except those of its finds):
--   text      (optional) what the player does when searching
--   chance    % of encounter (50 by default); otherwise, a find
--   enemies = {{ids = {18, 18}, weight = 3, ifFlag...}, ...}   possible groups
--   finds   = {{items = {...}, gold = N, health = N, text = "...", weight = 2, ifFlag...}, ...}
--   hunger    (optional, -3 by default) what searching costs
--   nextEvent the hub: you go back to it after the find, on winning or on fleeing
-- Inside it reuses HandleCombat and HandleReward with an event made on the fly.
function Chapters:HandleExplore(event, player, gameState, log, logIcons, Utils)
    Utils:AddLogEntry(log, logIcons, 6, 0, event.text or "You search the area...")
    player.hunger = math.max(0, player.hunger + (event.hunger or -3))

    local group = nil
    if math.random(1, 100) <= (event.chance or 50) then
        group = self:PickWeighted(event.enemies, player, gameState)
    end
    if group then
        return self:HandleCombat({
            enemyIds = group.ids,
            onVictory = event.nextEvent,
            onDefeat = "game_over",
            onFlee = event.nextEvent
        }, player, gameState, log, logIcons, Utils)
    end

    local find = self:PickWeighted(event.finds, player, gameState) or {}
    return self:HandleReward({
        items = find.items,
        gold = find.gold,
        health = find.health,
        text = find.text or "You find nothing of use.",
        nextEvent = event.nextEvent
    }, player, gameState, log, logIcons, Utils)
end

---------------------------------------------------------------------------
-- Zone hazards. The chapter declares them by place (hazards = {place = "cold"}) or by
-- phase (phase.hazard = "dark"); the place wins. An effectTag on the worn gear cancels it
-- (tag; see Player:HasTag). Only outside combat:
--   damage  takes that much health every HAZARD_EVERY events (never kills: leaves 1 HP)
--   penalty taken off rolls (check)
--   icon    icon column in row 2 of statusIcons (the status bar draws it at x=60)
-- The notice shows on entering the zone (or when the hazard changes). gameState.hazard is not saved:
-- on loading a game the notice shows again.
Chapters.HAZARD_EVERY = 3
Chapters.HAZARDS = {
    cold = {tag = "WARM", damage = 3, icon = 0,
        enter = "Bitter cold here. Wear something WARM.", hurt = "The cold bites: -%s HP"},
    heat = {tag = "COOL", damage = 3, icon = 1,
        enter = "Scorching heat. Wear something COOL.", hurt = "The heat burns: -%s HP"},
    dark = {tag = "LIGHT", penalty = 3, icon = 2,
        enter = "Pitch dark. Rolls are harder without LIGHT."},
    poison = {tag = "FILTER", damage = 2, icon = 3,
        enter = "Foul gas here. A FILTER mask would help.", hurt = "The gas chokes you: -%s HP"},
}

-- Name of the event's hazard (or nil), its definition and whether the gear protects from it
function Chapters:GetHazard(player, eventId)
    local data = self:GetChapter(player.chapter)
    if not data then return nil end
    local place = self:GetPlace(player.chapter, eventId)
    local name = place and data.hazards and data.hazards[place]
    if not name then
        local phase = self:GetCurrentPhase(player.chapter, eventId)
        name = phase and phase.hazard
    end
    local def = name and self.HAZARDS[name]
    if not def then return nil end
    return name, def, player:HasTag(def.tag)
end

function Chapters:ApplyHazard(eventId, player, gameState, log, logIcons, Utils)
    local name, def, protected = self:GetHazard(player, eventId)
    if name ~= gameState.hazard then
        gameState.hazard = name
        gameState.hazardTicks = 0
        if def then
            Utils:AddLogEntry(log, logIcons, 0, 0, protected and "Your gear protects you here." or def.enter)
        end
    end
    if not def or protected or not def.damage or player.health <= 1 then return end
    gameState.hazardTicks = (gameState.hazardTicks or 0) + 1
    if gameState.hazardTicks >= self.HAZARD_EVERY then
        gameState.hazardTicks = 0
        local dmg = math.min(def.damage, player.health - 1)
        player:minusHealth(dmg)
        Utils:AddLogEntry(log, logIcons, 0, 0, Lang:F(def.hurt or "You lose %s HP", dmg))
        Sound:Seq("hurt")
    end
end

-- What the zone hazard takes off rolls (0 if there is none or the gear protects)
function Chapters:HazardPenalty(player, gameState)
    local _, def, protected = self:GetHazard(player, gameState.currentEvent)
    if not def or protected then return 0 end
    return def.penalty or 0
end

-- Stat roll: stat + 1d10 >= dc (minus the zone hazard penalty)
function Chapters:HandleCheck(event, player, gameState, log, logIcons, Utils)
    local statValue = math.floor(player.stats[event.stat] or 0)
    local roll = math.random(1, 10)
    local penalty = self:HazardPenalty(player, gameState)
    local total = statValue + roll - penalty
    local passed = total >= event.dc

    -- text (optional): what is attempted, before the result
    if event.text then
        Utils:AddLogEntry(log, logIcons, 1, 0, event.text)
    end
    if penalty > 0 then
        Utils:AddLogEntry(log, logIcons, 0, 0, Lang:F("Hard to see: -%s to the roll.", penalty))
    end

    local statName = event.stat:sub(1, 1):upper()..event.stat:sub(2)
    Utils:AddLogEntry(log, logIcons, 3, 0, Lang:F("%s check: %s + %s = %s vs %s", Lang:T(statName), statValue, roll, total, event.dc)
        ..Lang:T(passed and " Success!" or " Fail!"))

    gameState.waitingForInput = true
    gameState.nextEvent = passed and event.onPass or event.onFail
    Sound:Seq(passed and "item" or "error")

    return {type = "check", passed = passed}
end

-- Branch: jumps at once to onTrue if its conditions hold (see CheckCondition)
-- and otherwise to onFalse. Writes nothing and does not wait for Z.
function Chapters:HandleBranch(event, player, gameState, log, logIcons, Utils)
    local target = self:CheckCondition(event, player, gameState) and event.onTrue or event.onFalse
    if target and self:GetEvent(player.chapter, target) then
        return self:ExecuteEvent(target, player, gameState, log, logIcons, Utils)
    end
    -- Broken data: do not block the game
    gameState.waitingForInput = true
    gameState.nextEvent = nil
    return {type = "branch"}
end

-- Rest: 50% of health, full mana, +40 sleep, -10 food (player.hunger is a food meter: 100 = full)
function Chapters:HandleRest(event, player, gameState, log, logIcons, Utils)
    player:plusHealth(math.floor(player.maxHealth * 0.5))
    player.mana = player.maxMana
    player.sleepyness = math.min(100, player.sleepyness + 40)
    player.hunger = math.max(0, player.hunger - 10)

    Utils:AddLogEntry(log, logIcons, 1, 0, event.text)
    Utils:AddLogEntry(log, logIcons, 3, 0, "HP and MP restored. +40 sleep, -10 food.")
    Sound:Jingle("rest")

    gameState.waitingForInput = true
    gameState.nextEvent = event.nextEvent

    return {type = "rest"}
end

-- Shop: opens the trader's buy and sell screen (event.trader, from BD.npcs).
-- GameController handles it while gameState.trader exists; on leaving with X it goes on to nextEvent.
function Chapters:HandleShop(event, player, gameState, log, logIcons, Utils)
    if event.text then
        Utils:AddLogEntry(log, logIcons, 1, 0, event.text)
    end

    gameState.waitingForDecision = false
    gameState.currentDecision = nil

    -- Without a valid trader there is no shop: the story goes on with Z
    if not (event.trader and BD.npcs[event.trader]) then
        gameState.waitingForInput = true
        gameState.nextEvent = event.nextEvent
        return {type = "shop"}
    end

    gameState.waitingForInput = false
    gameState.nextEvent = nil
    Sound:Seq("door")
    gameState.trader = {
        npc = event.trader,
        nextEvent = event.nextEvent,
        tab = "buy",       -- "buy" or "sell"
        index = 1,         -- selected item in the tab's list (from 1)
        onTabs = false,    -- true: the cursor is on the BUY / SELL tabs
        scroll = 0,        -- grid rows scrolled
        popup = nil,       -- {amount, timer}: +N / -N gold in the footer
    }
    return {type = "shop"}
end

-- Inn chest (Scripts/Core/Stash.lua): the player's private stash, the same in every inn.
-- Reuses the shop screen (gameState.trader with stash = true and tabs "chest" / "bag");
-- X closes it and the story goes on to nextEvent (the inn's decision).
--   {type = "stash", text = "...", nextEvent = N}
function Chapters:HandleStash(event, player, gameState, log, logIcons, Utils)
    if event.text then
        Utils:AddLogEntry(log, logIcons, 1, 0, event.text)
    end
    gameState.waitingForDecision = false
    gameState.currentDecision = nil
    gameState.waitingForInput = false
    gameState.nextEvent = nil
    Sound:Seq("door")
    gameState.trader = {
        stash = true,
        nextEvent = event.nextEvent,
        tab = "chest",     -- "chest" (take out) or "bag" (store)
        index = 1,
        onTabs = false,
        scroll = 0,
        popup = nil,       -- {amount, timer}: +N taken / -N stored in the footer
    }
    return {type = "stash"}
end

-- Minigame (Scripts/Core/Minigame.lua and the modules it dispatches). Like the shop:
-- GameController handles it while gameState.minigame exists and, when it ends, goes on to nextEvent
-- (or to okEvent if the game asks for it: an opened lock).
--   {type = "minigame", game = "fishing", spot = "docks", casts = 3, text = "...", nextEvent = N}
--   {type = "minigame", game = "cards" | "twentyone" | "darts", npc = "pell", bet = 5, nextEvent = N}
--   {type = "minigame", game = "lockpick", level = 2, flag = "...", loot = "...", okEvent = M, nextEvent = N}
--   {type = "minigame", game = "loot", loot = "...", flag = "...", title = "...", nextEvent = N}
--   {type = "minigame", game = "bounty", board = "gearford", nextEvent = N}
-- npc (betting games) is the BD.npcs id acting as the bank: pays with its gold (Trader:GetGold).
local MINIGAMES = {fishing = true, lockpick = true, loot = true, bounty = true,
    cards = "npc", twentyone = "npc", darts = "npc", dice = "npc"}
local MINIGAME_FIELDS = {"game", "npc", "bet", "casts", "spot", "level", "flag", "loot", "title", "okEvent", "board", "patron", "nextEvent"}

function Chapters:HandleMinigame(event, player, gameState, log, logIcons, Utils)
    if event.text then
        Utils:AddLogEntry(log, logIcons, 1, 0, event.text)
    end

    gameState.waitingForDecision = false
    gameState.currentDecision = nil

    -- Unknown game (or a betting game without a bank: an npc or a random patron): the story goes on with Z
    local kind = MINIGAMES[event.game]
    local ok = kind == true or (kind == "npc" and (event.patron or (event.npc and BD.npcs[event.npc])))
    if not ok then
        gameState.waitingForInput = true
        gameState.nextEvent = event.nextEvent
        return {type = "minigame"}
    end

    gameState.waitingForInput = false
    gameState.nextEvent = nil
    local state = {}
    for _, key in ipairs(MINIGAME_FIELDS) do state[key] = event[key] end
    gameState.minigame = state
    return {type = "minigame"}
end

-- Forge: the smith raises +1 a weapon or an armour piece (not accessories) you carry, equipped or
-- in the inventory. The level is kept apart (player.forge[name], saved) and shows as "Sword +2".
--   {type = "forge", text = "...", question = "...", maxLevel = 2, nextEvent = N}
-- Cost in BD.forge: levels = {{count = 1, gold = 20}, ...} (material units and gold per
-- level), materials = {iron = "Iron ingot", ...} (item of each material) and items = {Sword = "iron",
-- ...} (material of each piece; if missing, `default`). The maximum level is the smaller of maxLevel and
-- #levels. It is a decision with generated options: one per
-- upgradable item ("Sword +1") and "Leave" (to nextEvent). On picking an item, GameController calls
-- Chapters:Forge and reopens the forge with again = true (without the event tick: no
-- regeneration, no hunger, no zone hazard).
local FORGE_SLOTS = {"rHand", "lHand", "head", "body", "feet"}

function Chapters:ForgeMax(event)
    local levels = (BD.forge or {}).levels or {}
    return math.min(event.maxLevel or #levels, #levels)
end

-- Cost of raising that piece to that level: {item, count, gold} (nil if there is no such level)
function Chapters:ForgeCost(itemName, level)
    local forge = BD.forge or {}
    local lv = (forge.levels or {})[level]
    if not lv then return nil end
    local material = (forge.items or {})[itemName] or forge.default or "iron"
    return {item = (forge.materials or {})[material] or "Iron ingot", count = lv.count, gold = lv.gold}
end

function Chapters:HandleForge(event, player, gameState, log, logIcons, Utils, again)
    local levels = (BD.forge or {}).levels or {}
    local maxLevel = self:ForgeMax(event)

    if not again then
        if event.text then
            Utils:AddLogEntry(log, logIcons, 1, 0, event.text)
        end
        -- Price of each level (in units of the piece's material) and which material each one uses
        Utils:AddLogEntry(log, logIcons, 1, 0, "Each piece is forged with its material: iron, steel, leather, linen or wood.")
        for level = 1, maxLevel do
            local lv = levels[level]
            Utils:AddLogEntry(log, logIcons, 1, 0, Lang:F("+%s: %sx material, %s gold", level, lv.count, lv.gold))
        end
        Utils:AddLogEntry(log, logIcons, 3, 0, event.question or "What should I forge?")
    end

    -- Options: the equipped gear first (by slot) and then the inventory (by name)
    local options, seen = {}, {}
    local function add(name)
        if not name or seen[name] then return end
        seen[name] = true
        local level = player:ForgeLevel(name)
        if player:CanForge(Utils:GetItemData(name)) and level < maxLevel then
            table.insert(options, {text = name, suffix = " +"..(level + 1), forge = name, forgeEvent = event})
        end
    end
    for _, slot in ipairs(FORGE_SLOTS) do add(player.equipment[slot]) end
    local names = {}
    for name in pairs(player.inventory or {}) do table.insert(names, name) end
    table.sort(names)
    for _, name in ipairs(names) do add(name) end

    if #options == 0 and not again then
        Utils:AddLogEntry(log, logIcons, 1, 0, "Nothing to forge.")
    end
    table.insert(options, {text = "Leave", nextEvent = event.nextEvent})

    gameState.waitingForInput = false
    gameState.nextEvent = nil
    gameState.currentDecision = {question = event.question or "What should I forge?", options = options}
    gameState.waitingForDecision = true

    -- Autosave (as in decisions): on loading, the forge opens again
    if gameState.onDecisionReached then
        gameState.onDecisionReached()
    end
    return {type = "decision", options = options}
end

-- Upgrades the item one level if you carry the material and the gold. Returns true if it forged it.
function Chapters:Forge(option, player, gameState, log, logIcons, Utils)
    local name = option.forge
    local level = player:ForgeLevel(name) + 1
    local c = self:ForgeCost(name, level)
    if not c or level > self:ForgeMax(option.forgeEvent) then return false end

    if (player.inventory[c.item] or 0) < c.count or player.gold < c.gold then
        Utils:AddLogEntry(log, logIcons, 0, 0, Lang:F("You need %s %s, %s gold.", c.count, Lang:T(c.item), c.gold))
        Sound:Play("error")
        return false
    end

    player:removeItemFromInventory(c.item, c.count)
    player.gold = player.gold - c.gold
    player:SetForgeLevel(name, level)
    Utils:AddLogEntry(log, logIcons, 1, 0, Lang:F("%s is now +%s!", Lang:T(name), level))
    Sound:Seq("upgrade")
    return true
end

-- Sockets: the jeweller (or the smith) sets a gem in a weapon or an armour piece (not accessories).
-- One socket per piece, apart from the forge; setting another gem destroys the one that was there.
--   {type = "socket", text = "...", question = "...", gold = 15, nextEvent = N}
-- Effect of each gem in BD.gems = {Ruby = "2 STR", ...}. It is a decision with options
-- generated in two steps: first the pieces ("Sword", with " *" if it already has a gem) and "Leave";
-- on picking one, the gems you carry ("Ruby 2 STR") and "Back". GameController calls
-- Chapters:Socket and reopens the list with again = true (without the event tick).
function Chapters:HandleSocket(event, player, gameState, log, logIcons, Utils, again, pickedItem)
    local cost = event.gold or 0
    local options = {}
    local question

    if pickedItem then
        -- Step 2: which gem
        local current = player:GemOf(pickedItem)
        if current then
            Utils:AddLogEntry(log, logIcons, 1, 0, Lang:F("%s holds a %s. A new gem breaks it.", Lang:T(pickedItem), Lang:T(current)))
        end
        local names = {}
        for name, qty in pairs(player.inventory or {}) do
            if qty > 0 and player:GemEffect(name) then table.insert(names, name) end
        end
        table.sort(names)
        for _, name in ipairs(names) do
            table.insert(options, {text = name, suffix = " "..Lang:Tags({player:GemEffect(name)}),
                socketItem = pickedItem, socketGem = name, socketEvent = event})
        end
        if #names == 0 then
            Utils:AddLogEntry(log, logIcons, 1, 0, "You have no gems.")
        end
        table.insert(options, {text = "Back", socketBack = true, socketEvent = event})
        question = "Which gem?"
    else
        -- Step 1: which piece (the equipped gear first and then the inventory)
        if not again then
            if event.text then
                Utils:AddLogEntry(log, logIcons, 1, 0, event.text)
            end
            Utils:AddLogEntry(log, logIcons, 1, 0, Lang:F("One gem per weapon or armor. %s gold each.", cost))
        end
        local seen = {}
        local function add(name)
            if not name or seen[name] then return end
            seen[name] = true
            if player:CanForge(Utils:GetItemData(name)) then
                table.insert(options, {text = name, suffix = player:GemOf(name) and " *" or nil,
                    socketItem = name, socketEvent = event})
            end
        end
        for _, slot in ipairs(FORGE_SLOTS) do add(player.equipment[slot]) end
        local names = {}
        for name in pairs(player.inventory or {}) do table.insert(names, name) end
        table.sort(names)
        for _, name in ipairs(names) do add(name) end
        table.insert(options, {text = "Leave", nextEvent = event.nextEvent})
        question = event.question or "Set a gem in what?"
    end
    Utils:AddLogEntry(log, logIcons, 3, 0, question)

    gameState.waitingForInput = false
    gameState.nextEvent = nil
    gameState.currentDecision = {question = question, options = options}
    gameState.waitingForDecision = true

    -- Autosave (like the forge): on loading, the list of pieces opens again
    if gameState.onDecisionReached then
        gameState.onDecisionReached()
    end
    return {type = "decision", options = options}
end

-- Sets the chosen gem if you have the gold. Returns true if it set it.
function Chapters:Socket(option, player, gameState, log, logIcons, Utils)
    local item, gem = option.socketItem, option.socketGem
    local cost = (option.socketEvent and option.socketEvent.gold) or 0
    if (player.inventory[gem] or 0) < 1 or not player:GemEffect(gem) then return false end
    if player.gold < cost then
        Utils:AddLogEntry(log, logIcons, 0, 0, Lang:F("You need %s gold.", cost))
        Sound:Play("error")
        return false
    end
    player:removeItemFromInventory(gem, 1)
    player.gold = player.gold - cost
    player:SetGem(item, gem)
    Utils:AddLogEntry(log, logIcons, 1, 0, Lang:F("%s set in %s: %s", Lang:T(gem), Lang:T(item), Lang:Tags({player:GemEffect(gem)})))
    Sound:Seq("upgrade")
    return true
end

function Chapters:HandleChapterEnd(event, player, gameState, log, logIcons, Utils)
    Utils:AddLogEntry(log, logIcons, 3, 0, event.text)

    -- The game's ending (event.ending = its name, event.endingKind = "bad" | "normal" | "good"):
    -- GameController shows the ending card and the credits (HandleEnding, EndingUI)
    if event.ending then
        Utils:AddLogEntry(log, logIcons, 3, 0, "THE END")
        Sound:Jingle("chapter")
        gameState.waitingForInput = false
        gameState.nextEvent = nil
        gameState.chapterComplete = true
        gameState.ending = {title = event.ending, kind = event.endingKind or "normal"}
        return {type = "chapter_end"}
    end

    -- Only move to the next chapter if its entry event exists (startEvent, or 0).
    -- Otherwise, a clean ending.
    local startEvent = event.startEvent or 0

    -- travel = true: a road between chapters already played (going back, or forth again).
    -- No "End of Chapter", no jingle and no title card: the place card of the arrival plays.
    if event.travel and event.nextChapter and self:GetEvent(event.nextChapter, startEvent) then
        gameState.resume = {}
        player.chapter = event.nextChapter
        Sound:Play("door")
        return self:ExecuteEvent(startEvent, player, gameState, log, logIcons, Utils)
    end

    Utils:AddLogEntry(log, logIcons, 3, 0, Lang:F("End of Chapter %s", player.chapter))
    Sound:Jingle("chapter")
    gameState.lastPlace = nil  -- the chapter title card plays instead of a place card
    if event.nextChapter and self:GetEvent(event.nextChapter, startEvent) then
        -- While waiting for Z the background of the ending chapter stays: the new one only shows
        -- on its title card (DrawBackground reads heldBackground)
        gameState.heldBackground = {chapter = player.chapter, event = gameState.currentEvent}
        gameState.resume = {}  -- the resumable places belong to the ending chapter
        player.chapter = event.nextChapter
        player.subChapter = event.nextSubchapter

        -- The background moves now to the entry event's phase (otherwise, while waiting for Z,
        -- the chapter_end id would be looked up in the new chapter)
        gameState.currentEvent = startEvent
        gameState.chapterCardFor = event.nextChapter  -- title card on pressing Z

        -- Z starts the new chapter from its entry event
        gameState.waitingForInput = true
        gameState.nextEvent = startEvent
        return {type = "chapter_end"}
    end

    Utils:AddLogEntry(log, logIcons, 3, 0, "To be continued...")

    gameState.waitingForInput = false
    gameState.nextEvent = nil
    gameState.chapterComplete = true

    return {type = "chapter_end"}
end

---------------------------------------------------------------------------

return Chapters
