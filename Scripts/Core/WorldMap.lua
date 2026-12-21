-- WorldMap.lua - Mapa del mundo (tecla M), comun a todos los cartuchos.
-- Los mapas los trae el cartucho (CNMap.lua, en el manifiesto como `map`; Cartridge:Load llama a SetCart).
-- Lo descubierto se guarda en los flags de historia (gameState.flags), asi que viaja con la partida:
--   map_<id>   lugar visitado (lo marca Chapters:ExecuteEvent con el lugar de cada evento)
--   known_<id> lugar revelado por la historia (evento con reveal = "id" o {"id", ...})
-- Un nodo se ve si esta visitado, revelado o (si no es secret) unido por un camino a uno visitado.
-- Un nodo con zoom cuenta como visitado si lo esta cualquier lugar de su mapa (recursivo).
local WorldMap = {}

WorldMap.data = nil   -- mapas del cartucho cargado (o nil: sin mapa)
WorldMap.fresh = false -- hay algo nuevo en el mapa desde la ultima vez que se abrio (LED de M)
WorldMap.view = nil   -- mapa abierto: {map = id, cursor = indice del nodo}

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

-- Nodo con ese id (en cualquier mapa): node, mapId
function WorldMap:FindNode(id)
    if not self.data or not id then return nil end
    for mapId, map in pairs(self.data.maps) do
        for _, node in ipairs(map.nodes) do
            if node.id == id then return node, mapId end
        end
    end
    return nil
end

-- Marca el lugar como visitado. Devuelve el nodo si es la primera vez (para avisar en el log).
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

-- Revela uno o varios lugares (sin visitarlos): salen con su icono y su nombre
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

-- true si el nodo (o, si tiene zoom, algun lugar de su mapa) esta visitado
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

-- Estado de un nodo en su mapa: "visited", "known" (revelado: icono y nombre), "near" ("?") o nil (no sale)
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

-- true si el lugar esta en ese mapa o dentro de alguno de sus zoom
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

-- Indice del nodo del mapa donde esta el jugador (el lugar mismo o el zoom que lo contiene)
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

-- Celda de niebla (cx 0-15, cy 0-7) despejada: fuera del mapa, sin letra o con su nodo visitado
function WorldMap:FogClear(flags, map, cx, cy)
    if cx < 0 or cx > 15 or cy < 0 or cy > 7 or not map.fogRows then return true end
    local row = map.fogRows[cy + 1]
    local key = row and row:sub(cx + 1, cx + 1)
    local index = key and string.find(FOG_KEYS, key, 1, true)
    local node = index and map.nodes[index]
    return node == nil or self:IsVisited(flags, node)
end

---------------------------------------------------------------------------
-- Navegacion (mapa abierto)

-- Abre el mapa mas profundo que contiene el lugar actual, con el cursor en el jugador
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

-- Diario: lleva la vista al lugar de una mision (cursor encima). Si ese lugar aun no sale en su
-- mapa, sube al nodo que lo contiene (el zoom de arriba). false si no hay nada visible que mostrar.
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
        -- Nodo padre: el que tiene este mapa como zoom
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

-- Cruceta: el nodo visible mas cercano en esa direccion (dx, dy de la cruceta; arriba es dy > 0)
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

-- Z: entra en el mapa del nodo (si tiene zoom y esta visitado). true si ha entrado.
function WorldMap:Enter(flags)
    local view = self.view
    local map = view and self:GetMap(view.map)
    local node = map and map.nodes[view.cursor]
    if not node or not node.zoom or not self:IsVisited(flags, node) then return false end
    local sub = self:GetMap(node.zoom)
    if not sub then return false end
    -- Cursor en el primer lugar visitado del submapa
    local cursor = 1
    for i, n in ipairs(sub.nodes) do
        if self:IsVisited(flags, n) then cursor = i break end
    end
    self.view = {map = node.zoom, cursor = cursor}
    return true
end

-- X: vuelve al mapa padre (con el cursor en el nodo del que se vino). false si no hay padre: se cierra.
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
