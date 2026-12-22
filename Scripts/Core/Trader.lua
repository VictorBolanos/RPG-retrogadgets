-- Trader.lua - Buying and selling with the trader NPCs (BD.npcs)
-- Logic only: drawing is in Utils:PrintTraderScreen and input in GameController.
-- Each trader's gold lives in gameState.npcGold[id] (saved with the game);
-- if there is no value, the starting gold from BD.npcs applies.
--
-- Stock: each NPC's stock is its catalogue. Each entry:
--   {item, price, fixed = true, weight = 10, qty = N}
--   fixed  always in the window (each trader has two)
--   weight weight to come out in the window (10 by default; the fixed ones ignore it)
--   qty    units per restock (by default: 1 weapons and armour, 3 consumables, 4 the rest)
-- The window: the fixed entries plus MIN_RANDOM..MAX_RANDOM of the others, at random by weight.
-- It lives in gameState.shops[id] = {at, ch, v, items = {name = units}} and restocks on
-- opening the shop only once RESTOCK_SECONDS of play went by (gameState.clock: seconds
-- played, GameController). Changing chapter (or going back to an earlier one), resting or
-- walking in and out does not restock it.
-- On restocking, the NPC recovers half its starting gold (without going over
-- it). Everything is saved with the game.
local BD = require("/Scripts/Data/BD.lua")
local Lang = require("/Scripts/Core/Lang.lua")

local Trader = {}

-- Shop grid: 5 columns by 3 visible rows
Trader.COLS = 5
Trader.VISIBLE_ROWS = 3

Trader.RESTOCK_SECONDS = 600   -- 10 minutes of play
Trader.MIN_RANDOM = 4
Trader.MAX_RANDOM = 6
Trader.SHOP_VERSION = 2        -- windows saved before the fixed entries had units restock at once

local function FindItem(name)
    for _, category in ipairs({BD.weapons, BD.armor, BD.consumables, BD.misc}) do
        for _, item in ipairs(category) do
            if item.name == name then return item end
        end
    end
    return nil
end

-- Same order as the inventory (32 = width of itemSprites in cells)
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

-- Price the trader sells an item of its stock at (nil if it does not sell it)
function Trader:GetStockPrice(npc, itemName)
    for _, entry in ipairs(npc.stock or {}) do
        if entry.item == itemName then return entry.price end
    end
    return nil
end

-- What the trader pays for one unit: sellRate of the BD price (minimum 1).
-- It never pays the same or more than it charges for that item. 0 = it does not buy it.
function Trader:GetSellPrice(npc, itemData)
    if not itemData or not itemData.price or itemData.price <= 0 then return 0 end
    local price = math.max(1, math.floor(itemData.price * (npc.sellRate or 0.25)))
    local stockPrice = self:GetStockPrice(npc, itemData.name)
    if stockPrice then
        price = math.min(price, stockPrice - 1)
    end
    return math.max(0, price)
end

-- Units each restock brings of a catalogue entry
local function DefaultQty(entry, data)
    if entry.qty then return entry.qty end
    if data.type == "weapon" or data.type == "armor" then return 1 end
    if data.type == "consumable" then return 3 end
    return 4
end

-- Picks the window: every fixed entry, and MIN_RANDOM..MAX_RANDOM of the others by weight
local function RollShop(npc)
    local items, pool = {}, {}
    for _, entry in ipairs(npc.stock or {}) do
        local data = FindItem(entry.item)
        if data and entry.fixed then
            items[entry.item] = DefaultQty(entry, data)
        elseif data then
            table.insert(pool, {entry = entry, data = data})
        end
    end
    local slots = math.min(math.random(Trader.MIN_RANDOM, Trader.MAX_RANDOM), #pool)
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

-- The NPC's current window; restocks it if due (see header)
function Trader:GetShop(gameState, npcId, chapter)
    local npc = self:GetNpc(npcId)
    if not npc then return nil end
    gameState.shops = gameState.shops or {}
    local clock = gameState.clock or 0
    local shop = gameState.shops[npcId]
    local due = not shop or shop.v ~= self.SHOP_VERSION
        or clock - (shop.at or 0) >= self.RESTOCK_SECONDS
    if due then
        if shop then
            local gold, start = self:GetGold(gameState, npcId), npc.gold or 0
            if gold < start then
                self:SetGold(gameState, npcId, math.min(start, gold + math.ceil(start / 2)))
            end
        end
        shop = {at = clock, ch = chapter, v = self.SHOP_VERSION, items = RollShop(npc)}
        gameState.shops[npcId] = shop
    end
    return shop
end

-- Buy list: {name, price, data, owned, left}, in catalogue order.
-- left = units left (0 = sold out, stays in the list; nil only without a window).
function Trader:GetBuyList(player, npcId, gameState)
    local npc = self:GetNpc(npcId)
    local list = {}
    if not npc then return list end
    local shop = gameState and self:GetShop(gameState, npcId, player.chapter)
    for _, entry in ipairs(npc.stock or {}) do
        local data = FindItem(entry.item)
        local left = shop and shop.items[entry.item]
        if data and (not shop or left ~= nil) then
            table.insert(list, {name = entry.item, price = entry.price, data = data,
                owned = player.inventory[entry.item] or 0, left = left})
        end
    end
    return list
end

-- Sell list: the inventory (equipped gear is not in it) with the items the
-- trader buys, sorted like the inventory. {name, price, data, owned}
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

-- Buys one unit. Returns ok and the message for the log.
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

-- Sells one unit. The trader only pays if its gold covers it.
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
