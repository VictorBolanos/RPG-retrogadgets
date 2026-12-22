-- WorldMap.lua - World map (M key), common to all cartridges.
-- The maps come with the cartridge (CNMap.lua, in the manifest as `map`; Cartridge:Load calls SetCart).
-- What was discovered is saved in the story flags (gameState.flags), so it travels with the save:
--   map_<id>   visited place (marked by Chapters:ExecuteEvent with each event's place)
--   known_<id> place revealed by the story (event with reveal = "id" or {"id", ...})
-- A node shows if it is visited, revealed or (if not secret) joined by a path to a visited one.
-- A node with zoom counts as visited if any place of its map is (recursive).
local WorldMap = {}

WorldMap.data = nil   -- maps of the loaded cartridge (or nil: no map)
WorldMap.fresh = false -- something new on the map since the last time it was opened (M LED)
WorldMap.view = nil   -- open map: {map = id, cursor = node index}

local FOG_KEYS = "abcdefghijklmnop"

function WorldMap:SetCart(data)
    self.data = data
    self.fresh = false
    self.view = nil
end

local function Flags(gameState)
    gameState.flags = gameState.flags or {}
    return gameState.flags
end

function WorldMap:GetMap(mapId)
    return self.data and self.data.maps[mapId] or nil
end

-- Node with that id (in any map): node, mapId
function WorldMap:FindNode(id)
    if not self.data or not id then return nil end
    for mapId, map in pairs(self.data.maps) do
        for _, node in ipairs(map.nodes) do
            if node.id == id then return node, mapId end
        end
    end
    return nil
end

-- Marks the place as visited. Returns the node if it is the first time (to note it in the log).
function WorldMap:Visit(gameState, place)
    if not place or not self.data then return nil end
    local flags = Flags(gameState)
    local key = "map_" .. place
    if flags[key] then return nil end
    local node = self:FindNode(place)
    if not node then return nil end
    flags[key] = true
    self.fresh = true
    return node
end

-- Reveals one or several places (without visiting them): they show with their icon and name
function WorldMap:Reveal(gameState, ids)
    if not self.data or not ids then return end
    if type(ids) == "string" then ids = {ids} end
    local flags = Flags(gameState)
    for _, id in ipairs(ids) do
        if not flags["known_" .. id] then
            flags["known_" .. id] = true
            self.fresh = true
        end
    end
end

-- true if the node (or, if it has zoom, some place of its map) is visited
function WorldMap:IsVisited(flags, node, depth)
    if flags["map_" .. node.id] then return true end
    depth = depth or 0
    local sub = node.zoom and self:GetMap(node.zoom)
    if sub and depth < 4 then
        for _, n in ipairs(sub.nodes) do
            if self:IsVisited(flags, n, depth + 1) then return true end
        end
    end
    return false
end

-- State of a node in its map: "visited", "known" (revealed: icon and name), "near" ("?") or nil (hidden)
function WorldMap:State(flags, map, node)
    if self:IsVisited(flags, node) then return "visited" end
    if flags["known_" .. node.id] then return "known" end
    if node.secret then return nil end
    for _, link in ipairs(map.links) do
        local other = (link[1] == node.id and link[2]) or (link[2] == node.id and link[1]) or nil
        if other then
            for _, n in ipairs(map.nodes) do
                if n.id == other and self:IsVisited(flags, n) then return "near" end
            end
        end
    end
    return nil
end

-- true if the place is in that map or inside one of its zooms
function WorldMap:Contains(mapId, place, depth)
    local map = self:GetMap(mapId)
    if not map or not place then return false end
    depth = depth or 0
    for _, node in ipairs(map.nodes) do
        if node.id == place then return true end
        if node.zoom and depth < 4 and self:Contains(node.zoom, place, depth + 1) then return true end
    end
    return false
end

-- Index of the map node where the player is (the place itself or the zoom that holds it)
function WorldMap:PlayerIndex(mapId, place)
    local map = self:GetMap(mapId)
    if not map or not place then return nil end
    for i, node in ipairs(map.nodes) do
        if node.id == place or (node.zoom and self:Contains(node.zoom, place)) then
            return i
        end
    end
    return nil
end

-- Fog cell (cx 0-15, cy 0-7) cleared: outside the map, without a letter or with its node visited
function WorldMap:FogClear(flags, map, cx, cy)
    if cx < 0 or cx > 15 or cy < 0 or cy > 7 or not map.fogRows then return true end
    local row = map.fogRows[cy + 1]
    local key = row and row:sub(cx + 1, cx + 1)
    local index = key and string.find(FOG_KEYS, key, 1, true)
    local node = index and map.nodes[index]
    return node == nil or self:IsVisited(flags, node)
end

---------------------------------------------------------------------------
-- Navigation (map open)

-- Opens the deepest map that holds the current place, with the cursor on the player
function WorldMap:Open(place)
    if not self.data then return false end
    local mapId = self.data.start
    local changed = true
    while changed do
        changed = false
        local map = self:GetMap(mapId)
        for _, node in ipairs(map.nodes) do
            if node.zoom and self:Contains(node.zoom, place) then
                mapId = node.zoom
                changed = true
                break
            end
        end
    end
    self.view = {map = mapId, cursor = self:PlayerIndex(mapId, place) or 1}
    self.fresh = false
    return true
end

-- Journal: brings the view to a quest's place (cursor on it). If that place does not show yet in its
-- map, goes up to the node that holds it (the zoom above). false if there is nothing visible to show.
function WorldMap:Focus(place, flags)
    local node, mapId = self:FindNode(place)
    while node do
        local map = self:GetMap(mapId)
        if self:State(flags, map, node) then
            for i, n in ipairs(map.nodes) do
                if n == node then
                    self.view = {map = mapId, cursor = i}
                    return true
                end
            end
        end
        -- Parent node: the one that has this map as its zoom
        local parent, parentMap = nil, nil
        for id, m in pairs(self.data.maps) do
            for _, n in ipairs(m.nodes) do
                if n.zoom == mapId then parent, parentMap = n, id end
            end
        end
        node, mapId = parent, parentMap
    end
    return false
end

function WorldMap:Close()
    self.view = nil
end

-- D-pad: the nearest visible node in that direction (dx, dy of the D-pad; up is dy > 0)
function WorldMap:Move(flags, dx, dy)
    local view = self.view
    local map = view and self:GetMap(view.map)
    if not map then return end
    local cur = map.nodes[view.cursor]
    local ux, uy = (dx > 0 and 1) or (dx < 0 and -1) or 0, (dy > 0 and -1) or (dy < 0 and 1) or 0
    local best, bestScore = nil, nil
    for i, node in ipairs(map.nodes) do
        if i ~= view.cursor and self:State(flags, map, node) then
            local vx, vy = node.x - cur.x, node.y - cur.y
            local along = vx * ux + vy * uy
            if along > 0 then
                local across = math.abs(vx * uy - vy * ux)
                local score = along + across * 2
                if not bestScore or score < bestScore then
                    best, bestScore = i, score
                end
            end
        end
    end
    if best then view.cursor = best end
end

-- Z: enters the node's map (if it has zoom and is visited). true if it entered.
function WorldMap:Enter(flags)
    local view = self.view
    local map = view and self:GetMap(view.map)
    local node = map and map.nodes[view.cursor]
    if not node or not node.zoom or not self:IsVisited(flags, node) then return false end
    local sub = self:GetMap(node.zoom)
    if not sub then return false end
    -- Cursor on the first visited place of the submap
    local cursor = 1
    for i, n in ipairs(sub.nodes) do
        if self:IsVisited(flags, n) then cursor = i break end
    end
    self.view = {map = node.zoom, cursor = cursor}
    return true
end

-- X: back to the parent map (with the cursor on the node it came from). false if there is no parent: it closes.
function WorldMap:Back()
    local view = self.view
    local map = view and self:GetMap(view.map)
    if not map or not map.parent then return false end
    local parent = self:GetMap(map.parent)
    local cursor = 1
    for i, node in ipairs(parent.nodes) do
        if node.zoom == view.map then cursor = i break end
    end
    self.view = {map = map.parent, cursor = cursor}
    return true
end

return WorldMap
