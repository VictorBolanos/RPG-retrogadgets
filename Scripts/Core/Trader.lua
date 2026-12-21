-- Trader.lua - Compra y venta con los NPCs comerciantes (BD.npcs)
-- Solo lógica: el pintado está en Utils:PrintTraderScreen y la entrada en GameController.
-- El oro de cada comerciante vive en gameState.npcGold[id] (se guarda con la partida);
-- si no hay valor, vale el gold inicial de BD.npcs.
local BD = require("/Scripts/Data/BD.lua")
local Lang = require("/Scripts/Core/Lang.lua")

local Trader = {}

-- Rejilla de la tienda: 5 columnas por 3 filas visibles
Trader.COLS = 5
Trader.VISIBLE_ROWS = 3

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

-- Lista de compra: {name, price, data, owned}, en el orden del stock
function Trader:GetBuyList(player, npcId)
    local npc = self:GetNpc(npcId)
    local list = {}
    if not npc then return list end
    for _, entry in ipairs(npc.stock or {}) do
        local data = FindItem(entry.item)
        if data then
            table.insert(list, {name = entry.item, price = entry.price, data = data,
                owned = player.inventory[entry.item] or 0})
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

function Trader:GetList(player, npcId, tab)
    if tab == "sell" then
        return self:GetSellList(player, npcId)
    end
    return self:GetBuyList(player, npcId)
end

-- Compra una unidad. Devuelve ok y el mensaje para el log.
function Trader:Buy(player, gameState, npcId, entry)
    if not entry then return false, nil end
    if player.gold < entry.price then
        return false, Lang:F("Not enough gold for %s.", Lang:T(entry.name))
    end
    if not player:addItemToInventory(entry.name, 1) then
        return false, Lang:T("Your bag is full!")
    end
    player.gold = player.gold - entry.price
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
