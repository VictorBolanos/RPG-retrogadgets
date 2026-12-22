-- Crafting minigames. Logic only; Scripts/UI/CraftUI.lua draws them.
-- A recipe that uses the Mortar (alchemy), the Anvil (forge) or the Sewing kit (sewing)
-- opens a short timing game before it is crafted. GameController opens it from the recipe
-- menu as gameState.minigame = {game = "craft", recipe = <recipe>}; Minigame.lua dispatches
-- here by s.game.
--
-- Every game has Craft.STEPS steps. A step scores 2 (perfect), 1 (good) or 0 (miss).
--   Total 5-6 = perfect, 3-4 = good, less = plain craft.
--   forge:   a hammer sweeps over the hot iron. Z when it is over the glowing mark.
--   alchemy: hold Z to pour into the flask and let go inside the band.
--   sewing:  press the arrow shown on the D-pad before the thread runs out.
-- Rewards (a failed game still crafts the item, nothing is ever lost):
--   potions and food: good or perfect gives +1 unit;
--   materials (ingots, gears, picks): perfect gives +1 unit;
--   weapons and armour (not accessories): perfect gives a free forge level (up to +3).
-- X skips the game and crafts plainly. Dexterity (DEX) widens the marks and slows the pace.

local Lang = require("/Scripts/Core/Lang.lua")
local Sound = require("/Scripts/Core/Sound.lua")

local Craft = {}

Craft.KINDS = {Mortar = "alchemy", Anvil = "forge", ["Sewing kit"] = "sewing"}
Craft.TITLES = {alchemy = "ALCHEMY", forge = "FORGE", sewing = "SEWING"}
Craft.STEPS = 3
Craft.TRACK_W = 80     -- forge: width of the iron bar (px)
Craft.FLASK_H = 26     -- alchemy: height of the flask (px)
Craft.MAX_FORGE = 3

-- Arrows for sewing: 1 up, 2 right, 3 down, 4 left (dx, dy as the D-pad sends them)
Craft.DIRS = {{0, 1}, {1, 0}, {0, -1}, {-1, 0}}

-- Kind of minigame for a recipe, or nil (no tool or a tool without a game)
function Craft:KindOf(recipe)
    return recipe and recipe.tool and Craft.KINDS[recipe.tool] or nil
end

local function DexOf(ctx)
    local stats = ctx.player.stats or {}
    return stats.dexterity or 0
end

local function Clamp(v, a, b) return math.max(a, math.min(b, v)) end

---------------------------------------------------------------------------
-- Steps

local function NewForgeStep(s, dex)
    s.goodW = Clamp(math.floor(22 + dex * 0.5), 10, 40)
    s.perfectW = Clamp(math.floor(6 + dex * 0.25), 4, 14)
    local half = math.floor(s.goodW / 2)
    s.center = math.random(half + 2, Craft.TRACK_W - half - 3)
    s.pos, s.dir = 0, 1
    s.speed = (70 + s.step * 15) / (1 + dex * 0.03)
end

local function NewAlchemyStep(s, dex)
    s.goodW = Clamp(math.floor(10 + dex * 0.3), 6, 18)
    s.perfectW = Clamp(math.floor(3 + dex * 0.15), 2, 7)
    local half = math.floor(s.goodW / 2)
    s.center = math.random(half + 4, Craft.FLASK_H - half - 2)
    s.level = 0
    s.pouring = false
    s.armed = false            -- Z must be let go once before the pour starts
    s.speed = (22 + s.step * 3) / (1 + dex * 0.03)
end

local function NewSewingStep(s, dex)
    s.want = math.random(1, 4)
    s.window = math.max(0.7, (1.5 - s.step * 0.15) * (1 + dex * 0.03))
    s.timer = s.window
    s.pendingDir = nil
end

local NEW_STEP = {forge = NewForgeStep, alchemy = NewAlchemyStep, sewing = NewSewingStep}

local function StartStep(s, ctx)
    s.step = s.step + 1
    s.phase = "play"
    NEW_STEP[s.kind](s, DexOf(ctx))
end

-- Scores the step and shows the feedback for a moment
local function Judge(s, points)
    s.points = s.points + points
    s.last = points
    table.insert(s.marks, points)
    if points == 2 then
        Sound:Play("upgrade")
    elseif points == 1 then
        Sound:Play("hit")
    else
        Sound:Play("miss")
    end
    s.phase = "feedback"
    s.timer = 0.5
end

-- Points by distance to the centre of the mark
local function ByDistance(s, value)
    local d = math.abs(value - s.center)
    if d <= s.perfectW / 2 then return 2 end
    if d <= s.goodW / 2 then return 1 end
    return 0
end

local function UpdateForge(s, ctx)
    s.pos = s.pos + s.dir * s.speed * ctx.dt
    if s.pos >= Craft.TRACK_W - 1 then
        s.pos, s.dir = Craft.TRACK_W - 1, -1
    elseif s.pos <= 0 then
        s.pos, s.dir = 0, 1
    end
    if ctx.zDown then Judge(s, ByDistance(s, s.pos)) end
end

local function UpdateAlchemy(s, ctx)
    if not s.armed then
        if not ctx.zHeld then s.armed = true end
        return
    end
    if ctx.zHeld then
        s.pouring = true
        s.level = s.level + s.speed * ctx.dt
        if s.level >= Craft.FLASK_H then
            s.level = Craft.FLASK_H
            s.spilled = true
            Judge(s, 0)
        end
    elseif s.pouring then
        Judge(s, ByDistance(s, s.level))
    end
end

local function UpdateSewing(s, ctx)
    s.timer = s.timer - ctx.dt
    local dir = s.pendingDir
    s.pendingDir = nil
    if dir then
        if dir == s.want then
            Judge(s, s.timer >= s.window * 0.55 and 2 or 1)
        else
            Judge(s, 0)
        end
    elseif s.timer <= 0 then
        Judge(s, 0)
    end
end

local UPDATE_STEP = {forge = UpdateForge, alchemy = UpdateAlchemy, sewing = UpdateSewing}

---------------------------------------------------------------------------
-- Result

local function TierOf(points)
    if points >= 5 then return "perfect" end
    if points >= 3 then return "good" end
    return "plain"
end

-- Crafts the recipe with the bonus the tier gives, and writes it to the log
local function Finish(s, ctx, tier)
    local p, U = ctx.player, ctx.Utils
    local recipe = s.recipe
    local result = (recipe.name:gsub(" Recipe", ""))
    local data = U:GetItemData(result)
    local extra, temper = 0, false
    if data then
        if data.type == "consumable" then
            extra = tier ~= "plain" and 1 or 0
        elseif p:CanForge(data) then
            temper = tier == "perfect"
        elseif tier == "perfect" then
            extra = 1
        end
    end

    local ok, message, amount = p:executeRecipe(recipe, extra)
    s.tier, s.ok, s.result = tier, ok, result
    s.amount, s.temper = amount or 0, nil
    if not ok then
        Sound:Play("error")
        s.message = message
        U:AddLogEntry(ctx.log, ctx.logIcons, 0, 0, message)
        return
    end

    Sound:Play("craft")
    if s.amount > 1 then
        U:AddLogEntry(ctx.log, ctx.logIcons, 1, 0, Lang:F("Crafted: %s x%s", Lang:T(result), tostring(s.amount)))
    else
        U:AddLogEntry(ctx.log, ctx.logIcons, 1, 0, Lang:F("Crafted: %s", Lang:T(result)))
    end
    if temper then
        local level = p:ForgeLevel(result)
        if level < Craft.MAX_FORGE then
            p:SetForgeLevel(result, level + 1)
            s.temper = level + 1
            Sound:Seq("upgrade")
            U:AddLogEntry(ctx.log, ctx.logIcons, 1, 0, Lang:F("Masterwork! %s +%s", Lang:T(result), tostring(level + 1)))
        end
    end
end

---------------------------------------------------------------------------
-- Entry (Minigame dispatches here)

-- ctx = {dt, zDown, xDown, zHeld, player, gameState, log, logIcons, Utils}
function Craft:Update(s, ctx)
    s.kind = s.kind or Craft:KindOf(s.recipe) or "forge"
    if not s.phase then
        s.phase, s.step, s.points, s.marks = "rules", 0, 0, {}
    end

    if s.phase == "rules" then
        if ctx.xDown then
            Finish(s, ctx, "plain")
            return true
        end
        if ctx.zDown then
            StartStep(s, ctx)
            Sound:Play("map")
        end
    elseif s.phase == "play" then
        if ctx.xDown then
            Finish(s, ctx, "plain")
            return true
        end
        UPDATE_STEP[s.kind](s, ctx)
    elseif s.phase == "feedback" then
        s.timer = s.timer - ctx.dt
        if s.timer <= 0 then
            if s.step >= Craft.STEPS then
                Finish(s, ctx, TierOf(s.points))
                s.phase = "done"
            else
                StartStep(s, ctx)
            end
        end
    elseif s.phase == "done" then
        if ctx.zDown or ctx.xDown then return true end
    end
    return false
end

-- D-pad: the arrow pressed in the sewing game (read on the next Update)
function Craft:DPad(s, event)
    if s.kind ~= "sewing" or s.phase ~= "play" then return end
    -- The D-pad sends any magnitude (sign only; Y > 0 is up)
    local sx = event.X > 0 and 1 or (event.X < 0 and -1 or 0)
    local sy = event.Y > 0 and 1 or (event.Y < 0 and -1 or 0)
    if sx == 0 and sy == 0 then return end
    for i, d in ipairs(Craft.DIRS) do
        if (d[1] ~= 0 and sx == d[1]) or (d[2] ~= 0 and sy == d[2]) then
            s.pendingDir = i
            return
        end
    end
end

function Craft:WantsZ(s)
    return s.phase == "rules" or s.phase == "done"
        or (s.phase == "play" and s.kind ~= "sewing")
end

return Craft
