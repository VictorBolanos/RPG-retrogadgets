-- Lockpicks and loot. Logic only; drawn by Scripts/UI/LootUI.lua.
-- Opened by a minigame event (see Minigame.lua, which dispatches here by s.game).
--
-- Lock {type = "minigame", game = "lockpick", level = 1..3, flag = "chest_x",
--            loot = "BD.loot id", title = "...", okEvent = M, nextEvent = N}
--   Each pin has a golden zone in its slot and a pick that goes back and forth: Z with the pick
--   inside the zone sets the pin; outside, the pick breaks (uses up a Lockpick). There are
--   level + 2 pins. Dexterity (DEX) widens the zone and slows the pick; the level narrows it
--   and speeds it up. Without lockpicks you cannot. X gives up (the lock stays shut).
--   On opening it: sets `flag` (so it does not repeat) and, with `loot`, moves to the loot screen.
--   Opened, it goes on at okEvent (if any) and otherwise at nextEvent. Not opened, at nextEvent.
-- Loot {type = "minigame", game = "loot", loot = "id", flag = "chest_x", title = "...", nextEvent = N}
--   Loot screen (chests without a lock). Z takes it all; what does not fit is lost.
-- BD.loot = {id = {gold = {min, max}, rolls = N, always = {{"Item", qty}, ...},
--                  items = {{item = "...", weight = N, qty = {min, max}}, ...}}}

local BD = require("/Scripts/Data/BD.lua")
local Lang = require("/Scripts/Core/Lang.lua")
local Sound = require("/Scripts/Core/Sound.lua")

local Loot = {}

Loot.PICK = "Lockpick"     -- item the lock uses up
Loot.TRACK_W = 64          -- slot width (px)
Loot.MAX_ROWS = 6          -- rows of the loot screen

local function DexOf(ctx)
    local stats = ctx.player.stats or {}
    return stats.dexterity or 0
end

local function Picks(ctx)
    return (ctx.player.inventory or {})[Loot.PICK] or 0
end
Loot.Picks = function(_, player) return (player.inventory or {})[Loot.PICK] or 0 end

---------------------------------------------------------------------------
-- Loot roll: list of {item, qty} (adding up repeats) and gold

function Loot:Roll(id)
    local t = (BD.loot or {})[id]
    local out, gold = {}, 0
    if not t then return out, gold end
    local index = {}
    local function add(name, qty)
        if index[name] then
            index[name].qty = index[name].qty + qty
        else
            index[name] = {item = name, qty = qty}
            table.insert(out, index[name])
        end
    end
    for _, a in ipairs(t.always or {}) do add(a[1], a[2] or 1) end
    local total = 0
    for _, it in ipairs(t.items or {}) do total = total + (it.weight or 1) end
    for _ = 1, (t.rolls or 0) do
        if total <= 0 then break end
        local roll = math.random() * total
        for _, it in ipairs(t.items) do
            roll = roll - (it.weight or 1)
            if roll <= 0 then
                local q = it.qty or {1, 1}
                add(it.item, math.random(q[1], q[2] or q[1]))
                break
            end
        end
    end
    if t.gold then gold = math.random(t.gold[1], t.gold[2] or t.gold[1]) end
    return out, gold
end

local function OpenLoot(s)
    s.game = "loot"
    s.items, s.gold = Loot:Roll(s.loot)
    s.phase = "show"
    Sound:Play("discover")
end

-- Takes everything: the gold and the items (what does not fit goes to the log and is lost)
local function TakeAll(s, ctx)
    local U = ctx.Utils
    if (s.gold or 0) > 0 then
        ctx.player.gold = ctx.player.gold + s.gold
        U:AddLogEntry(ctx.log, ctx.logIcons, 1, 0, Lang:F("You get %s gold.", tostring(s.gold)))
    end
    for _, it in ipairs(s.items or {}) do
        if ctx.player:addItemToInventory(it.item, it.qty) then
            U:AddLogEntry(ctx.log, ctx.logIcons, 1, 0, Lang:F("You get: %s x%s", Lang:T(it.item), tostring(it.qty)))
        else
            U:AddLogEntry(ctx.log, ctx.logIcons, 0, 0, Lang:F("No room for %s.", Lang:T(it.item)))
        end
    end
    Sound:Play("item")
end

local function UpdateLoot(s, ctx)
    if not s.phase or s.phase ~= "show" then
        -- Chest without a lock: opens (and is marked) on entering
        if s.flag then
            ctx.gameState.flags = ctx.gameState.flags or {}
            ctx.gameState.flags[s.flag] = true
        end
        OpenLoot(s)
    end
    if ctx.zDown or ctx.xDown then
        TakeAll(s, ctx)
        return true
    end
    return false
end

---------------------------------------------------------------------------
-- Lock

local function Level(s) return math.max(1, math.min(3, s.level or 1)) end

-- Width of the golden zone and speed of the pick (px and px/s)
function Loot:ZoneWidth(s, dex)
    return math.max(4, math.min(26, math.floor(16 - Level(s) * 3 + dex * 0.5)))
end

function Loot:PickSpeed(s, dex)
    return (40 + Level(s) * 16) / (1 + dex * 0.04)
end

local function NewPin(s, ctx)
    local w = Loot:ZoneWidth(s, DexOf(ctx))
    s.zoneW = w
    s.zoneX = math.random(0, Loot.TRACK_W - w)
    s.pickX = 0
    s.pickDir = 1
end

local function StartLock(s, ctx)
    if Picks(ctx) <= 0 then
        Sound:Play("error")
        s.message, s.good = "You have no lockpicks.", false
        return
    end
    s.pins = Level(s) + 2
    s.set = 0
    s.message, s.good = "Z inside the gold mark!", nil
    s.phase = "pick"
    NewPin(s, ctx)
    Sound:Play("map")
end

local function TryPin(s, ctx)
    local x = s.pickX
    if x >= s.zoneX - 1 and x <= s.zoneX + s.zoneW then
        s.set = s.set + 1
        if s.set >= s.pins then
            -- Open
            Sound:Play("door")
            ctx.Utils:AddLogEntry(ctx.log, ctx.logIcons, 1, 0, "Click! The lock opens.")
            if s.flag then
                ctx.gameState.flags = ctx.gameState.flags or {}
                ctx.gameState.flags[s.flag] = true
            end
            s.opened = true
            s.exitEvent = s.okEvent
            s.phase = "open"
            s.timer = 0.8
        else
            Sound:Play("upgrade")
            s.message, s.good = Lang:F("Pin %s of %s set!", tostring(s.set), tostring(s.pins)), true
            NewPin(s, ctx)
        end
    else
        ctx.player:removeItemFromInventory(Loot.PICK, 1)
        Sound:Play("error")
        if Picks(ctx) <= 0 then
            ctx.Utils:AddLogEntry(ctx.log, ctx.logIcons, 0, 0, "Your last lockpick snapped.")
            s.message, s.good = "Your last pick snapped!", false
            s.phase = "fail"
        else
            s.message, s.good = "Snap! The pick broke.", false
            NewPin(s, ctx)
        end
    end
end

local function UpdateLock(s, ctx)
    if not s.phase then s.phase = "rules" end
    s.timer = (s.timer or 0) - ctx.dt

    if s.phase == "rules" or s.phase == "fail" then
        if ctx.xDown then return true end
        if ctx.zDown then StartLock(s, ctx) end
    elseif s.phase == "pick" then
        if ctx.xDown then return true end
        local speed = Loot:PickSpeed(s, DexOf(ctx))
        s.pickX = s.pickX + s.pickDir * speed * ctx.dt
        if s.pickX >= Loot.TRACK_W - 1 then
            s.pickX, s.pickDir = Loot.TRACK_W - 1, -1
        elseif s.pickX <= 0 then
            s.pickX, s.pickDir = 0, 1
        end
        if ctx.zDown then TryPin(s, ctx) end
    elseif s.phase == "open" then
        if s.timer <= 0 then
            if s.loot then
                OpenLoot(s)
            else
                return true
            end
        end
    end
    return false
end

---------------------------------------------------------------------------
-- Entry (Minigame dispatches here)

function Loot:Update(s, ctx)
    if s.game == "loot" then return UpdateLoot(s, ctx) end
    return UpdateLock(s, ctx)
end

function Loot:DPad(s, event) end

function Loot:WantsZ(s)
    return s.game == "loot" or s.phase == "rules" or s.phase == "pick" or s.phase == "fail"
end

return Loot
