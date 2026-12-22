-- Town bounty board. Logic only; drawn by Scripts/UI/BountyUI.lua.
-- Opened by a minigame event (see Minigame.lua, which dispatches here by s.game):
--   {type = "minigame", game = "bounty", board = "gearford", nextEvent = N}
-- BD.bounties = {gearford = {title = "...", list = {{id, enemy = "name", count, gold, exp}, ...}}}
-- Each notice: Z accepts it (counting from then, with the kills by name in gameState.kills,
-- added up by CombatSystem:HandleVictory) and, once you reach `count`, Z collects the gold and EXP.
-- gameState.bounties[id] = kills when accepted, or -1 if already paid (saved).

local BD = require("/Scripts/Data/BD.lua")
local Lang = require("/Scripts/Core/Lang.lua")
local Sound = require("/Scripts/Core/Sound.lua")

local Bounty = {}

function Bounty:Board(s)
    return (BD.bounties or {})[s.board] or {list = {}}
end

-- State of a notice: "new", "open" (with progress), "ready" or "done". Returns state and progress
function Bounty:State(gameState, b)
    local base = (gameState.bounties or {})[b.id]
    if base == nil then return "new", 0 end
    if base < 0 then return "done", b.count end
    local kills = (gameState.kills or {})[b.enemy] or 0
    local n = math.min(b.count, kills - base)
    return n >= b.count and "ready" or "open", n
end

-- Enemy data by name (for its sprite)
function Bounty:Enemy(name)
    for _, e in pairs(BD.enemies or {}) do
        if e.name == name then return e end
    end
    return nil
end

local function Claim(s, ctx, b)
    local p, U = ctx.player, ctx.Utils
    ctx.gameState.bounties[b.id] = -1
    p.gold = p.gold + (b.gold or 0)
    Sound:Play("coin")
    U:AddLogEntry(ctx.log, ctx.logIcons, 3, 0, Lang:F("Bounty paid: %s gold, %s EXP", tostring(b.gold or 0), tostring(b.exp or 0)))
    local pointsBefore, skillBefore = p.points, p.skillPoints
    local levels = p:addExp(b.exp or 0)
    if levels and levels > 0 then
        U:AddLogEntry(ctx.log, ctx.logIcons, 3, 0, Lang:F("Level up! You are now level %s!", p.level))
        U:AddLogEntry(ctx.log, ctx.logIcons, 3, 0, Lang:F("+%s stat pts (S), +%s skill pts (D). HP and MP restored.",
            p.points - pointsBefore, p.skillPoints - skillBefore))
        Sound:Jingle("levelUp")
    end
    s.message, s.good = "Bounty paid!", true
end

function Bounty:Update(s, ctx)
    s.index = s.index or 1
    s.gameStateRef = ctx.gameState   -- for drawing (BountyUI)
    ctx.gameState.bounties = ctx.gameState.bounties or {}
    local list = self:Board(s).list or {}
    if #list == 0 or ctx.xDown then return true end
    s.index = math.max(1, math.min(s.index, #list))

    if ctx.zDown then
        local b = list[s.index]
        local state = self:State(ctx.gameState, b)
        if state == "new" then
            ctx.gameState.bounties[b.id] = (ctx.gameState.kills or {})[b.enemy] or 0
            Sound:Play("discover")
            ctx.Utils:AddLogEntry(ctx.log, ctx.logIcons, 3, 0, Lang:F("Bounty: %s x%s", Lang:T(b.enemy), tostring(b.count)))
            s.message, s.good = "Bounty taken. Go hunt!", nil
        elseif state == "ready" then
            Claim(s, ctx, b)
        elseif state == "open" then
            Sound:Play("error")
            s.message, s.good = "Not done yet.", false
        else
            Sound:Play("error")
            s.message, s.good = "Already paid.", false
        end
    end
    return false
end

function Bounty:DPad(s, event)
    if event.Y ~= 0 then
        s.index = (s.index or 1) + (event.Y > 0 and -1 or 1)
        s.message = nil
    end
end

function Bounty:WantsZ(s)
    return true
end

return Bounty
