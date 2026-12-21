-- Trader.lua - Compra y venta con los NPCs comerciantes (BD.npcs)
-- Solo lógica: el pintado está en Utils:PrintTraderScreen y la entrada en GameController.
-- El oro de cada comerciante vive en gameState.npcGold[id] (se guarda con la partida);
-- si no hay valor, vale el gold inicial de BD.npcs.
--
-- Existencias: el stock de cada NPC es su catálogo (pool). Cada entrada:
--   {item, price, fixed = true, weight = 10, qty = N}
--   fixed  siempre a la venta y sin límite (equipo de protección, herramientas)
--   weight peso para salir en el escaparate (10 por defecto)
--   qty    unidades por reposición (por defecto: 1 armas y armaduras, 3 consumibles, 4 resto)
-- npc.slots = cuántas entradas no fijas salen a la vez (todas si falta).
-- El escaparate vive en gameState.shops[id] = {at, ch, items = {nombre = unidades}} y se
-- repone al abrir la tienda si cambió el capítulo o el reloj (gameState.clock: +1 por
-- decisión, +REST_TICKS al descansar) avanzó RESTOCK_TICKS. Al reponer, el NPC recupera
-- la mitad de su oro inicial (sin pasarse de él). Todo se guarda con la partida.
local BD = require("/Scripts/Data/BD.lua")
local Lang = require("/Scripts/Core/Lang.lua")

local Trader = {}

-- Rejilla de la tienda: 5 columnas por 3 filas visibles
Trader.COLS = 5
Trader.VISIBLE_ROWS = 3

Trader.RESTOCK_TICKS = 15
Trader.REST_TICKS = 15

local function FindItem(name)
    for _, category in ipairs({BD.weapons, BD.armor, BD.consumables, BD.misc}) do
        for _, item in ipairs(category) do
            if item.name == name then return item end
        end
    end
    return nil
end

-- Mismo orden que el inventario (32 = ancho de itemSprites en celdas)
local function SortKey(entry)
    return entry.data.spr[2] * 32 + entry.data.spr[1]
end

function Trader:GetNpc(npcId)
    return npcId and BD.npcs[npcId] or nil
end

function Trader:GetGold(gameState, npcId)
    local npc = self:GetNpc(npcId)
    if not npc then return 0 end
    gameState.npcGold = gameState.npcGold or {}
    local gold = gameState.npcGold[npcId]
    if gold == nil then
        gold = npc.gold or 0
        gameState.npcGold[npcId] = gold
    end
    return gold
end

function Trader:SetGold(gameState, npcId, gold)
    gameState.npcGold = gameState.npcGold or {}
    gameState.npcGold[npcId] = math.max(0, math.floor(gold))
end

-- Precio al que el comerciante vende un ítem de su stock (nil si no lo vende)
function Trader:GetStockPrice(npc, itemName)
    for _, entry in ipairs(npc.stock or {}) do
        if entry.item == itemName then return entry.price end
    end
    return nil
end

-- Lo que paga el comerciante por una unidad: sellRate del price de BD (mínimo 1).
-- Nunca paga lo mismo o más de lo que él cobra por ese ítem. 0 = no lo compra.
function Trader:GetSellPrice(npc, itemData)
    if not itemData or not itemData.price or itemData.price <= 0 then return 0 end
    local price = math.max(1, math.floor(itemData.price * (npc.sellRate or 0.25)))
    local stockPrice = self:GetStockPrice(npc, itemData.name)
    if stockPrice then
        price = math.min(price, stockPrice - 1)
    end
    return math.max(0, price)
end

-- Unidades que trae cada reposición de una entrada del catálogo
local function DefaultQty(entry, data)
    if entry.qty then return entry.qty end
    if data.type == "weapon" or data.type == "armor" then return 1 end
    if data.type == "consumable" then return 3 end
    return 4
end

-- Elige el escaparate: las fijas no cuentan; de las demás, npc.slots al azar por peso
local function RollShop(npc)
    local items, pool = {}, {}
    for _, entry in ipairs(npc.stock or {}) do
        local data = FindItem(entry.item)
        if data and not entry.fixed then
            table.insert(pool, {entry = entry, data = data})
        end
    end
    local slots = math.min(npc.slots or #pool, #pool)
    for _ = 1, slots do
        local total = 0
        for _, c in ipairs(pool) do total = total + (c.entry.weight or 10) end
        local roll = math.random() * total
        for i, c in ipairs(pool) do
            roll = roll - (c.entry.weight or 10)
            if roll <= 0 or i == #pool then
                items[c.entry.item] = DefaultQty(c.entry, c.data)
                table.remove(pool, i)
                break
            end
        end
    end
    return items
end

-- Escaparate actual del NPC; lo repone si toca (ver cabecera)
function Trader:GetShop(gameState, npcId, chapter)
    local npc = self:GetNpc(npcId)
    if not npc then return nil end
    gameState.shops = gameState.shops or {}
    local clock = gameState.clock or 0
    local shop = gameState.shops[npcId]
    local due = not shop or shop.ch ~= chapter or clock - (shop.at or 0) >= self.RESTOCK_TICKS
    if due then
        if shop then
            local gold, start = self:GetGold(gameState, npcId), npc.gold or 0
            if gold < start then
                self:SetGold(gameState, npcId, math.min(start, gold + math.ceil(start / 2)))
            end
        end
        shop = {at = clock, ch = chapter, items = RollShop(npc)}
        gameState.shops[npcId] = shop
    end
    return shop
end

-- Lista de compra: {name, price, data, owned, left}, en el orden del catálogo.
-- left = unidades que quedan (nil = fija, sin límite; 0 = agotada, sigue en la lista).
function Trader:GetBuyList(player, npcId, gameState)
    local npc = self:GetNpc(npcId)
    local list = {}
    if not npc then return list end
    local shop = gameState and self:GetShop(gameState, npcId, player.chapter)
    for _, entry in ipairs(npc.stock or {}) do
        local data = FindItem(entry.item)
        local left = nil
        if shop and not entry.fixed then left = shop.items[entry.item] end
        if data and (entry.fixed or not shop or left ~= nil) then
            table.insert(list, {name = entry.item, price = entry.price, data = data,
                owned = player.inventory[entry.item] or 0, left = left})
        end
    end
    return list
end

-- Lista de venta: el inventario (lo equipado no está en él) con los ítems que el
-- comerciante compra, ordenada como el inventario. {name, price, data, owned}
function Trader:GetSellList(player, npcId)
    local npc = self:GetNpc(npcId)
    local list = {}
    if not npc then return list end
    for name, qty in pairs(player.inventory) do
        local data = FindItem(name)
        if data then
            local price = self:GetSellPrice(npc, data)
            if price > 0 then
                table.insert(list, {name = name, price = price, data = data, owned = qty})
            end
        end
    end
    table.sort(list, function(a, b) return SortKey(a) < SortKey(b) end)
    return list
end

function Trader:GetList(player, npcId, tab, gameState)
    if tab == "sell" then
        return self:GetSellList(player, npcId)
    end
    return self:GetBuyList(player, npcId, gameState)
end

-- Compra una unidad. Devuelve ok y el mensaje para el log.
function Trader:Buy(player, gameState, npcId, entry)
    if not entry then return false, nil end
    if entry.left and entry.left <= 0 then
        return false, Lang:F("%s is sold out.", Lang:T(entry.name))
    end
    if player.gold < entry.price then
        return false, Lang:F("Not enough gold for %s.", Lang:T(entry.name))
    end
    if not player:addItemToInventory(entry.name, 1) then
        return false, Lang:T("Your bag is full!")
    end
    player.gold = player.gold - entry.price
    local shop = gameState.shops and gameState.shops[npcId]
    if entry.left and shop and shop.items[entry.name] then
        shop.items[entry.name] = math.max(0, shop.items[entry.name] - 1)
    end
    self:SetGold(gameState, npcId, self:GetGold(gameState, npcId) + entry.price)
    return true, Lang:F("Bought %s for %s gold.", Lang:T(entry.name), entry.price)
end

-- Vende una unidad. El comerciante solo paga si le llega su oro.
function Trader:Sell(player, gameState, npcId, entry)
    if not entry then return false, nil end
    local npc = self:GetNpc(npcId)
    local traderGold = self:GetGold(gameState, npcId)
    if traderGold < entry.price then
        return false, Lang:F("%s can't afford %s.", Lang:T(npc and npc.name or "The trader"), Lang:T(entry.name))
    end
    if not player:removeItemFromInventory(entry.name, 1) then
        return false, nil
    end
    player.gold = player.gold + entry.price
    self:SetGold(gameState, npcId, traderGold - entry.price)
    return true, Lang:F("Sold %s for %s gold.", Lang:T(entry.name), entry.price)
end

return Trader
