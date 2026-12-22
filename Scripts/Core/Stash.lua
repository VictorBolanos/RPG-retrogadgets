-- Stash.lua - The player's private chest, shared by every inn (one strongroom, same contents)
-- Logic only: drawing is in Utils:PrintStashScreen and input in GameController (the stash
-- reuses the shop screen: gameState.trader with stash = true, tabs "chest" and "bag").
-- Contents live in gameState.stash = {itemName = qty} and are saved with the game (data.stash).
-- The chest belongs to the run: permadeath wipes it with the save.
-- Equipped gear is not in the inventory, so it cannot be stored until it is taken off.
-- Forge levels and gems are keyed by item name (player.forge, player.gems), so a stored
-- item keeps them.
local BD = require("/Scripts/Data/BD.lua")
local Lang = require("/Scripts/Core/Lang.lua")

local Stash = {}

Stash.MAX_SLOTS = 40   -- distinct stacks in the chest
Stash.MAX_STACK = 99   -- units per stack (same as the bag)

local function FindItem(name)
    for _, category in ipairs({BD.weapons, BD.armor, BD.consumables, BD.misc}) do
        for _, item in ipairs(category) do
            if item.name == name then return item end
        end
    end
    return nil
end

-- Same order as the inventory (32 = width of the item sheet in cells)
local function SortKey(entry)
    return entry.data.spr[2] * 32 + entry.data.spr[1]
end

function Stash:Get(gameState)
    gameState.stash = gameState.stash or {}
    return gameState.stash
end

-- Distinct stacks in the chest
function Stash:Count(gameState)
    local n = 0
    for _ in pairs(self:Get(gameState)) do n = n + 1 end
    return n
end

-- List of a tab: "chest" (what is stored) or "bag" (the inventory).
-- Entries: {name, data, owned} with owned = units on that side; sorted like the inventory.
function Stash:GetList(player, gameState, tab)
    local source = tab == "bag" and player.inventory or self:Get(gameState)
    local list = {}
    for name, qty in pairs(source or {}) do
        local data = FindItem(name)
        if data and qty > 0 then
            table.insert(list, {name = name, data = data, owned = qty})
        end
    end
    table.sort(list, function(a, b)
        local ka, kb = SortKey(a), SortKey(b)
        if ka ~= kb then return ka < kb end
        return a.name < b.name
    end)
    return list
end

-- Moves up to amount units from the bag to the chest. Returns the units moved and a message.
function Stash:Store(player, gameState, name, amount)
    local stash = self:Get(gameState)
    local have = player.inventory[name] or 0
    local current = stash[name] or 0
    if have <= 0 then return 0, nil end
    if current == 0 and self:Count(gameState) >= self.MAX_SLOTS then
        return 0, Lang:T("Your chest is full!")
    end
    local moved = math.min(amount, have, self.MAX_STACK - current)
    if moved <= 0 then return 0, Lang:T("Your chest is full!") end
    if not player:removeItemFromInventory(name, moved) then return 0, nil end
    stash[name] = current + moved
    return moved, nil
end

-- Moves up to amount units from the chest to the bag. Returns the units moved and a message.
function Stash:Take(player, gameState, name, amount)
    local stash = self:Get(gameState)
    local stored = stash[name] or 0
    local current = player.inventory[name] or 0
    if stored <= 0 then return 0, nil end
    local moved = math.min(amount, stored, self.MAX_STACK - current)
    if moved <= 0 or not player:addItemToInventory(name, moved) then
        return 0, Lang:T("Your bag is full!")
    end
    stash[name] = stored - moved
    if stash[name] <= 0 then stash[name] = nil end
    return moved, nil
end

return Stash
