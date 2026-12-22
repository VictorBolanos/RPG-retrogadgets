-- Imports
local Utils = require("/Scripts/UI/Utils.lua")
local Player = require("/Scripts/Core/Player.lua")
local Skill = require("/Scripts/Core/Skill.lua")
local Enemy = require("/Scripts/Core/Enemy.lua")
local Chapters = require("/Scripts/Core/Chapters.lua")
local CombatSystem = require("/Scripts/Core/CombatSystem.lua")
local BD = require("/Scripts/Data/BD.lua")
local Trader = require("/Scripts/Core/Trader.lua")
local Stash = require("/Scripts/Core/Stash.lua")
local Cartridge = require("/Scripts/Core/Cartridge.lua")
local Lang = require("/Scripts/Core/Lang.lua")
local WorldMap = require("/Scripts/Core/WorldMap.lua")
local Sound = require("/Scripts/Core/Sound.lua")
local Minigame = require("/Scripts/Core/Minigame.lua")
local Craft = require("/Scripts/Core/Craft.lua")
local MinigameUI = require("/Scripts/UI/MinigameUI.lua")
local FishLogUI = require("/Scripts/UI/FishLogUI.lua")
local EndingUI = require("/Scripts/UI/EndingUI.lua")
local MgDraw = require("/Scripts/UI/MgDraw.lua")

-- Class instances
Utils = Utils:new()

-- DEBUG = true: test gear and items in Testing()
local DEBUG = false

-- Chip inits
local rom = gdt.ROM
local cpu = gdt.CPU0
local flashMemory = nil                -- save game: FlashMemory of the loaded cartridge (Cartridge:Flash)
local settingsMemory = gdt.FlashMemory0  -- console: language (Lang) and settings
local video1, video2, video3, video4 = gdt.VideoChip0, gdt.VideoChip1, gdt.VideoChip2, gdt.VideoChip3

-- Output
local skillLeds = {gdt.Led8, gdt.Led9}

-- Input
local volumeSlider = gdt.Slider0   -- master volume (0-100)
local muteSwitch = gdt.Switch0     -- on: sound; off: mute
local screenButtonSkills = {gdt.ScreenButton0, gdt.ScreenButton1}
local buttonA, buttonS, buttonD, buttonZ, buttonX = gdt.LedButton5, gdt.LedButton2, gdt.LedButton11, gdt.LedButton0, gdt.LedButton1
local buttonLogUp, buttonLogDown = gdt.LedButton3, gdt.LedButton4
local dPad = gdt.DPad0
local buttonSelect, buttonStart = gdt.LedButton14, gdt.LedButton15
local buttonM = gdt.LedButton6  -- world map (if the board has no M button, there is no map)

-- Sprites
local gameFont = rom.User.SpriteSheets["Img/Fonts/gameFont.png"]
local gameFontAlter1 = rom.User.SpriteSheets["Img/Fonts/gameFontAlter1.png"]
local gameFontAlter1Shadow = rom.User.SpriteSheets["Img/Fonts/gameFontAlter1Shadow.png"]
-- The cartridge's own sheets (items, skills, enemies, NPCs and backgrounds) are in BD.sheets
local guiIcons = rom.User.SpriteSheets["Img/Icons/guiIcons.png"]
local logIcons = rom.User.SpriteSheets["Img/Icons/logIcons.png"]
local guiButtons = rom.User.SpriteSheets["Img/GUI/guiButtons.png"]
local guiSelectors = rom.User.SpriteSheets["Img/GUI/guiSelectors.png"]
local guiOptionSelector = rom.User.SpriteSheets["Img/GUI/guiOptionSelector.png"]
local guiInventory = rom.User.SpriteSheets["Img/GUI/guiInventory.png"]
local guiSkillList = rom.User.SpriteSheets["Img/GUI/guiSkillList.png"]
local guiPlayerSheet = rom.User.SpriteSheets["Img/GUI/guiPlayerSheet.png"]
local guiPlayerConstants = rom.User.SpriteSheets["Img/GUI/guiPlayerConstants.png"]
local guiExtraStats = rom.User.SpriteSheets["Img/GUI/guiExtraStats.png"]
local guiExtraWindow = rom.User.SpriteSheets["Img/GUI/guiExtraWindow.png"]
local statusIcons = rom.User.SpriteSheets["Img/Icons/statusIcons.png"]
local debugSpr = rom.User.SpriteSheets["Img/Debug/debugSpr.png"]

-- Game locals
local inventorySlotDiff, needsUpdate, logScrollOffset = 14, true, 0
local player, log = nil, {}

-- Cartridge (see the CARTRIDGES section, at the end)
local cartReady = false        -- true: a cartridge with a game is in and its title is done; input goes to the game
local isCartTitleOpen = false  -- cartridge title screen ("Press a key to continue")
local cartTitleKeysHeld = true -- a key was held: it must be released before another one is accepted

-- Language (see the LANGUAGE section, at the end)
local chapterCard = nil         -- chapter card playing (StartChapterCard)
local langScreenOpen = nil     -- nil: not decided yet (first tick); true: LANGUAGE / IDIOMA screen
local selectedLangIndex = 1
local settingsFrom = nil       -- console settings open: "console" (no cartridge) or "title"; nil: closed
local settingsIndex = 1        -- selected settings row
local bootIntro = true         -- boot animation (setting saved in FlashMemory0 as data.intro)

-- Game state for chapters and combat
local gameState = {
    currentEvent = 0,
    inCombat = false,
    enemies = {},             -- enemy group of the current fight (Enemy)
    targetIndex = 1,          -- targeted enemy (index in enemies)
    selectingTarget = false,  -- true: the D-pad picks a target, Z confirms, X cancels
    pendingAction = nil,      -- action waiting for a target ({type="attack"} or {type="skill", skillId})
    playerTurn = true,
    waitingForInput = false,
    waitingForDecision = false,
    currentDecision = nil,
    nextEvent = nil,
    combatVictoryEvent = nil,
    combatDefeatEvent = nil,
    combatFleeEvent = nil,    -- event when fleeing; nil = no fleeing (bosses)
    chapterComplete = false,
    gameOver = false,
    enemyAnimFrame = 0,
    enemyAnimTimer = 0,
    combatMenuActive = false,
    combatOptions = {},
    selectedCombatOption = 1,
    minigame = nil,           -- open minigame (Chapters:HandleMinigame): {game, npc, bet, casts, nextEvent, ...}
    trader = nil,             -- shop open (Chapters:HandleShop): {npc, nextEvent, tab, index, onTabs, scroll, popup}
                              -- or the inn chest (Chapters:HandleStash): same fields with stash = true and no npc
    stash = {},               -- shared inn chest: itemName = qty (Stash), saved
    npcGold = {},             -- current gold of each trader (BD.npcs), saved with the game
    shops = {},               -- shop window of each trader (Trader:GetShop), saved
    clock = 0,                -- seconds played (traders' restock, Trader.RESTOCK_SECONDS); saved
    flags = {},               -- story flags (setFlag in Chapters), saved with the game
    resume = {},              -- last decision of each place in the chapter (Chapters:TravelTarget), saved
    kills = {},               -- enemies defeated by name (CombatSystem:HandleVictory), saved
    bounties = {},            -- bounty board jobs: id = kills when accepted, or -1 paid (Bounty), saved
    fishLog = {},             -- fishing journal: species = record size in cm (Minigame), saved
}

-- true during the tick in which a menu used Z or X (or one was open when the tick
-- started): neither combat nor the story (dialogues and decisions) reads them again
local combatInputBlocked = false
local zHintShown = false  -- true if video3 shows the "Continue" hint (to clear it when it goes away)

-- World map (M key): covers video1 and video3 and pauses the game while open
local isMapOpen = false
local mapJustOpened = false  -- the tick it opens: that M does not close it
-- Quest journal: a page of the map (A opens and closes it)
local isJournalOpen = false
local isFishLogOpen = false  -- fishing journal (from the quest journal, with A)
local fishLogPage = 1
local journalIndex, journalScroll = 1, 0

-- Title screen
local isTitleOpen = false
-- Save slots: the slot screen (Load game / New game) on the title
local isSlotScreenOpen = false
local slotMode = "load"          -- "load" or "new"
local selectedSlotIndex = 1
local slotConfirm = false        -- new game over a used slot: asks before overwriting
local slotSummaries = {}         -- {chapter, event, level} of each slot (or false)
local titleOptions = {}   -- Continue (if there is a save) / New game / Settings (built by Init)
local selectedTitleIndex = 1
-- Starting kit screen (after New game, if the cartridge has kits): Easy / Normal / Hard
local isKitScreenOpen = false
local selectedKitIndex = 1

-- Skill tree locals
local isSkillTreeOpen = false
local selectedSkillId = nil
local skillTreeScrollOffset = 0
local selectedDecisionIndex = 1
local isSkillConfirmationOpen = false
local skillToLearn = nil
local skillConfirmationJustOpened = false  -- NEW: Flag to prevent same-frame confirmation
local isEquipModeActive = false  -- NEW: equipped skill swap mode
local equipModeSkillId = nil  -- NEW: Skill a equipar
local selectedEquipSlot = 1  -- NEW: selected slot in video4 (1 or 2)
local equipModeJustActivated = false  -- NEW: Flag to prevent same-frame equip

-- Inventory locals
local isInventoryOpen, isPlayerSheetOpen = false, false
local selectedItemIndex, confirmedItemIndex = vec2(1, 1), nil
local selectedEquipmentIndex, confirmedEquipmentIndex = vec2(1, 1), nil
local selectedStatIndex = nil
local isSelectingEquipment = false
local inventoryFilterType = nil
local inventoryFilterSubType = nil
local isFilteredInventoryOpen = false
local filteredInventoryFromCombat = false  -- NEW: Track if opened from combat
local isEquipmentMode = false
local showSubStatsSelector = false
local isSubStatsOpen = false
local isOptionMenuOpen = false
local currentOptions = {}
local selectedOptionIndex = 1
local isRecipesMenuOpen = false
local selectedItemForRecipes = nil
local selectedRecipeIndex = 1
local recipeScrollOffset = 0  -- New: scroll offset of the recipe list
local recipeItemIndex = 1     -- targeted slot of the recipe (left/right)

---------------------------------------------------------------------------

-- debug

-- Animated backgrounds: a background is a sheet (still, cell 0,0) or a list of frames {sheet, column};
-- DrawBackgroundSprite draws the frame due by bgTime and sheets.backgroundFrameTime
local bgTime = 0
function DrawBackgroundSprite(bg, tint)
    local sheet, col = bg, 0
    if type(bg) == "table" and bg[1] then
        local step = BD.sheets.backgroundFrameTime or 0.25
        local f = bg[math.floor(bgTime / step) % #bg + 1]
        sheet, col = f[1], f[2]
    end
    if sheet then
        video1:DrawSprite(vec2(0, 0), sheet, col, 0, tint, color.clear)
    end
end

function DrawBackground()
    -- Get current phase and background
    local held = gameState.heldBackground   -- chapter end: the background of the chapter that ends
    -- Event, room, place or phase background (Chapters:GetBackground)
    local key
    if held then
        key = Chapters:GetBackground(held.chapter, held.event)
    else
        key = Chapters:GetBackground(player.chapter, gameState.currentEvent)
    end

    if key then
        -- Cartridge backgrounds (BD.sheets); if the event asks for a missing one, the default
        local bgs = BD.sheets.backgrounds
        local bgSprite = bgs[key] or bgs[BD.sheets.defaultBackground]
        if bgSprite then
            DrawBackgroundSprite(bgSprite, color.white)
        end
    end
end

-- Creates the starting player of the loaded cartridge (always, with or without DEBUG).
-- kit: entry of the manifest's kits (nil = its default kit)
function CreatePlayer(kit)
    player = Cartridge.manifest:NewPlayer(Player, kit)
end

-- DEBUG only: the cartridge's test gear and items (CNMain:Testing) on the player already created
function Testing()
    Cartridge.manifest:Testing(player)
end

---------------------------------------------------------------------------

-- functions

function Init()
    -- Title screen: Continue (with a saved game), New game and Settings (console settings)
    titleOptions = {}
    titleSave = nil
    isSlotScreenOpen = false
    -- Continue = the last slot played or, if it is empty (death), the first one with a game
    local last = LastSaveSlot()
    local slots = {last}
    for i = 1, SAVE_SLOTS do
        if i ~= last then table.insert(slots, i) end
    end
    local anySave = false
    for _, i in ipairs(slots) do
        local summary = SlotSummary(i)
        if summary then
            anySave = true
            if not titleSave then
                saveSlot = i
                -- Where the saved game stopped: its background and a short summary on the title
                titleSave = summary
            end
        end
    end
    if titleSave then
        table.insert(titleOptions, {text = "Continue", action = "continue"})
    end
    if anySave then
        table.insert(titleOptions, {text = "Load game", action = "load"})
    end
    table.insert(titleOptions, {text = "New game", action = "new"})
    table.insert(titleOptions, {text = "Settings", action = "settings"})
    isTitleOpen = true
    selectedTitleIndex = 1
end

function LogController()
    local totalLogHeight = Utils:CalculateTotalLogHeight(log)
    local maxScrollUp = totalLogHeight - 32

    -- Move the scroll by the button pressed
    if buttonLogDown.ButtonState and logScrollOffset > 0 then logScrollOffset = logScrollOffset - 1 end
    if buttonLogUp.ButtonState and logScrollOffset < maxScrollUp then logScrollOffset = logScrollOffset + 1 end

    -- Print the log with the current scroll
    Utils:PrintLogEntries(log, video2, vec2(0, 0), gameFont, logScrollOffset)
end

---------------------------------------------------------------------------------------
-- Handle buttons and toggle states

function ToggleInventory()
    -- Don't allow opening inventory during combat (it opens via combat menu only)
    if gameState.inCombat then return end

    -- With the shop open no menus open (the SELL tab already shows the inventory)
    if gameState.trader then return end
    
    -- Don't toggle inventory if filtered inventory is open (combat items menu)
    if isFilteredInventoryOpen then return end
    
    if buttonA.ButtonDown then
        -- Close other menus
        isPlayerSheetOpen = false
        isSkillTreeOpen = false
        
        -- **Open or close the normal inventory**
        isInventoryOpen = not isInventoryOpen
        showSubStatsSelector = false -- **Close the sub-stats selector**
        selectedStatIndex, selectedEquipmentIndex = nil, "lHand"

        -- **Reset the selection in the normal inventory**
        if isInventoryOpen then
            selectedItemIndex = vec2(1, 1) -- **Always start at the first slot**
            confirmedItemIndex = nil -- **Clear the previous selection marker**
            Utils:PrintInventory(player, nil, nil, selectedItemIndex, confirmedItemIndex)
        end
    end
end


function TogglePlayerSheet()
    if buttonS.ButtonDown then
        if gameState.trader then return end

        -- Don't toggle player sheet if filtered inventory is open
        if isFilteredInventoryOpen then
            return
        end
        
        if isSubStatsOpen then
            isSubStatsOpen = false
        end
        
        -- Close other menus
        isInventoryOpen = false
        isSkillTreeOpen = false
        
        isPlayerSheetOpen = not isPlayerSheetOpen
        selectedStatIndex = nil
        showSubStatsSelector = false
        selectedEquipmentIndex = "lHand"
        if isPlayerSheetOpen then
            selectedEquipmentIndex = "lHand"
            
            -- In combat, player sheet is READ-ONLY
            if gameState.inCombat then
                gameState.combatPlayerSheetReadOnly = true
            end
        else
            gameState.combatPlayerSheetReadOnly = false
        end
    end
end


---------------------------------------------------------------------------------------
-- **Get the confirmed item**


local function GetConfirmedItem()
    if not confirmedItemIndex then return nil end
    
    
    local items = {}
    for name, qty in pairs(player.inventory) do
        local data = Utils:GetItemData(name)
        if data then 
            table.insert(items, {name = name, quantity = qty, data = data}) 
        end
    end
    
    -- Sort the same as PrintInventory (32 = width of itemSprites in cells)
    table.sort(items, function(a, b)
        local ka = a.data.spr[2] * 32 + a.data.spr[1]
        local kb = b.data.spr[2] * 32 + b.data.spr[1]
        if ka ~= kb then return ka < kb end
        return a.name < b.name
    end)

    -- confirmedItemIndex is absolute (row 1..5), it does not depend on the scroll
    local index = (confirmedItemIndex.y - 1) * 5 + (confirmedItemIndex.x - 1) + 1

    return items[index]
end

-----------------------------------------------------------------------------------------------
-- **Handle the Z button**

function HandleButtonZ()
    if not buttonZ.ButtonDown then return end

    -- 1. If the option menu is open, handle the selection
    if isOptionMenuOpen then
        HandleOptionSelection()
        return
    end

    -- 2. In the recipe menu, craft the selected recipe
    if isRecipesMenuOpen then
        -- The recipes of the menu (the same PrintRecipes draws)
        local filteredRecipes = Utils:FilterRecipes(player, selectedItemForRecipes)

        -- Craft the selected recipe
        if filteredRecipes[selectedRecipeIndex] then
            local recipe = filteredRecipes[selectedRecipeIndex]
            -- Mortar, Anvil or Sewing kit: the crafting minigame crafts it when it ends
            -- (outside combat and only if the recipe can be made right now)
            if Craft:KindOf(recipe) and not gameState.inCombat and player:CanCraft(recipe) then
                isRecipesMenuOpen = false
                selectedItemForRecipes = nil
                selectedRecipeIndex = 1
                recipeScrollOffset = 0
                gameState.minigame = {game = "craft", recipe = recipe}
                return
            end
            local success, message = player:executeRecipe(recipe)
            if success then Sound:Play("craft") end
            if success then
                Utils:AddLogEntry(log, logIcons, 1, 0, Lang:F("Crafted: %s", Lang:T((recipe.name:gsub(" Recipe", "")))))
                -- Close the recipe menu and go back to the inventory
                isRecipesMenuOpen = false
                selectedItemForRecipes = nil
                selectedRecipeIndex = 1
                recipeScrollOffset = 0
                
                -- Open the inventory and refresh it
                isInventoryOpen = true
                selectedItemIndex = vec2(1, 1)
                confirmedItemIndex = nil
                Utils:PrintInventory(player, nil, nil, selectedItemIndex, nil)
            else
                -- Show the error message in the log
                Utils:AddLogEntry(log, logIcons, 0, 0, message)
                -- If the bag is full, go back to the inventory
                if message:find("Inventory full") or message:find("inventory space") then
                    isRecipesMenuOpen = false
                    selectedItemForRecipes = nil
                    selectedRecipeIndex = 1
                    recipeScrollOffset = 0
                    
                    -- Open the inventory and refresh it
                    isInventoryOpen = true
                    selectedItemIndex = vec2(1, 1)
                    confirmedItemIndex = nil
                    Utils:PrintInventory(player, nil, nil, selectedItemIndex, nil)
                end
            end
        end
        return
    end

    -- 3. In the inventory with no confirmed item
    if isInventoryOpen and not confirmedItemIndex then
        confirmedItemIndex = vec2(selectedItemIndex.x, selectedItemIndex.y)
        local item = GetConfirmedItem()
        if item then
            currentOptions = Utils:GetItemOptions(item.data)
            selectedOptionIndex = 1
            isOptionMenuOpen = true
            Utils:ShowOptions(video3, currentOptions, selectedOptionIndex)
        end
        return
    end

    -- Rest of the original logic...
    if isSubStatsOpen then return end
    
    if showSubStatsSelector then
        isSubStatsOpen, isPlayerSheetOpen = true, false
        return
    end
    
    if selectedStatIndex and isPlayerSheetOpen then
        handleStatUpgrade()
    elseif isFilteredInventoryOpen then
        handleFilteredInventorySelection()
    elseif isPlayerSheetOpen and not selectedStatIndex then
        -- Don't allow equipping during combat (read-only mode)
        if not gameState.combatPlayerSheetReadOnly then
            openFilteredInventoryForEquipment()
        end
    end
end


-- Helper functions
function handleStatUpgrade()
    if player.points > 0 and player.baseStats[selectedStatIndex] < 99 then
        player:plusStat(selectedStatIndex, 1)
        player:minusPoints(1)
        Sound:Play("upgrade")
        if player.points == 0 then
            selectedStatIndex, selectedEquipmentIndex = nil, "lHand"
        end
    end
end

function handleFilteredInventorySelection()
    local filteredItems = buildFilteredItemsList()
    local selectedItem = getSelectedFilteredItem(filteredItems)
    
    if selectedItem then
        if filteredInventoryFromCombat then
            -- Combat: use consumable item
            useCombatItem(selectedItem)
        else
            -- Player sheet: equip item
            processEquipmentSelection(selectedItem)
        end
    end
end

function useCombatItem(item)
    -- Use consumable in combat
    if item.data.type == "consumable" then
        
        -- Use the item (applies effects and removes from inventory)
        local success = player:useItem(item.name)
        
        if not success then
            return
        end
        
        -- Execute combat turn with item action
        local action = {type = "item", itemName = item.name}
        CombatSystem:ExecuteTurn(player, gameState.enemies, action, gameState, log, logIcons, Utils)

        -- Close filtered inventory
        isFilteredInventoryOpen = false
        inventoryFilterType, inventoryFilterSubType = nil, nil
        filteredInventoryFromCombat = false
        gameState.combatMenuActive = false  -- Item turn ends, enemy attacks next
        video3:Clear(color.black)
    end
end

function buildFilteredItemsList()
    local items = {}
    
    -- Only add UNEQUIP option if NOT from combat
    if not filteredInventoryFromCombat and player.equipment[selectedEquipmentIndex] then
        table.insert(items, {
            name = "UNEQUIP",
            data = {
                type = "unequip",
                spr = {6, 0},
                effectTags = {"Unequip"},
                description = "Take off the equipped item."
            }
        })
    end
    
    for itemName, _ in pairs(player.inventory) do
        local itemData = Utils:GetItemData(itemName)
        if itemData and itemData.type == inventoryFilterType then
            -- If itemSubType filter is set, check it; otherwise accept all
            if inventoryFilterSubType == nil or itemData.subType == inventoryFilterSubType then
                table.insert(items, {name = itemName, data = itemData})
            end
        end
    end
    
    -- Sort items by sprite position (same as PrintInventory)
    table.sort(items, function(a, b)
        local au, bu = a.data.type == "unequip", b.data.type == "unequip"
        if au or bu then return au and not bu end
        local ka = a.data.spr[2] * 32 + a.data.spr[1]
        local kb = b.data.spr[2] * 32 + b.data.spr[1]
        if ka ~= kb then return ka < kb end
        return a.name < b.name
    end)
    
    return items
end

function getSelectedFilteredItem(items)
    local index = (selectedItemIndex.y - 1) * 5 + (selectedItemIndex.x - 1) + 1
    return items[index]
end

function processEquipmentSelection(item)
    if item.data.type == "unequip" then
        player:unequipItem(selectedEquipmentIndex)
    else
        if player.equipment[selectedEquipmentIndex] then
            player:unequipItem(selectedEquipmentIndex)
        end
        player:equipItem(item.name, selectedEquipmentIndex)
    end
    Sound:Play("equip")
    
    isFilteredInventoryOpen = false
    inventoryFilterType, inventoryFilterSubType = nil, nil
    isPlayerSheetOpen, selectedItemIndex = true, vec2(1, 1)
end

function openFilteredInventoryForEquipment()
    local equipData = player.equipment[selectedEquipmentIndex] and 
                     Utils:GetItemData(player.equipment[selectedEquipmentIndex])
    
    -- Hands take any weapon (subType nil): one or two handed
    local defaultEquipment = {
        lHand = {type = "weapon", subType = nil},
        head = {type = "armor", subType = "head"},
        rHand = {type = "weapon", subType = nil},
        accesory1 = {type = "armor", subType = "accesory"},
        body = {type = "armor", subType = "body"},
        accesory2 = {type = "armor", subType = "accesory"},
        feet = {type = "armor", subType = "feet"}
    }
    
    -- The filter comes from the slot, not the equipped item (otherwise a hand with a Knife would hide the Greatsword)
    inventoryFilterType = defaultEquipment[selectedEquipmentIndex].type
    inventoryFilterSubType = defaultEquipment[selectedEquipmentIndex].subType
    
    isFilteredInventoryOpen, isInventoryOpen = true, false
    isPlayerSheetOpen, selectedItemIndex = false, vec2(1, 1)
end

--------------------------------------------------------------------------------------
-- **Handle the X button**

function HandleButtonX()
    if buttonX.ButtonDown then
        if isRecipesMenuOpen then
            isRecipesMenuOpen = false
            selectedItemForRecipes = nil
            selectedRecipeIndex = 1
            recipeItemIndex = 1
            recipeScrollOffset = 0  -- Reset the scroll when the menu closes
            
            -- Open the inventory and refresh it
            isInventoryOpen = true
            selectedItemIndex = vec2(1, 1)
            confirmedItemIndex = nil
            Utils:PrintInventory(player, nil, nil, selectedItemIndex, nil)
        elseif isOptionMenuOpen then
            isOptionMenuOpen = false
            confirmedItemIndex = nil
            video3:Clear(color.black)
        elseif isSubStatsOpen then
            isSubStatsOpen = false
            isPlayerSheetOpen = true
        elseif isFilteredInventoryOpen then
            isFilteredInventoryOpen = false
            inventoryFilterType, inventoryFilterSubType = nil, nil
            
            -- Only reopen player sheet if NOT from combat
            if not filteredInventoryFromCombat then
                isPlayerSheetOpen = true
            else
                -- From combat: reopen combat menu
                gameState.combatMenuActive = true
                filteredInventoryFromCombat = false  -- Reset flag
            end
        elseif isInventoryOpen then
            -- First X drops the selected item; with nothing selected, it closes the inventory (A)
            if confirmedItemIndex then
                confirmedItemIndex = nil
            else
                isInventoryOpen = false
                showSubStatsSelector, selectedStatIndex, selectedEquipmentIndex = false, nil, "lHand"
            end
        elseif isPlayerSheetOpen then
            -- Closes the player sheet (S), like pressing S again
            isPlayerSheetOpen = false
            selectedStatIndex, showSubStatsSelector, selectedEquipmentIndex = nil, false, "lHand"
            gameState.combatPlayerSheetReadOnly = false
        elseif isSkillTreeOpen and not isSkillConfirmationOpen and not isEquipModeActive then
            -- Closes the skill tree (D); with the learn window or equip mode open, X cancels
            -- those instead (HandleSkillConfirmation / HandleEquipModeInput, later this tick)
            isSkillTreeOpen = false
        end
    end
end

--------------------------------------------------------------------------------------
-- Events

--------------------------------------------------------------------------------------
-- Skill tree: find skills by column (tree) and row

-- Returns the skill of the column in that row. If exact is false, the one in the nearest row.
function FindSkillAt(column, gridRow, exact)
    local best, bestDist = nil, nil
    for _, skill in ipairs(BD.skills) do
        if skill.treeColumn == column then
            local dist = math.abs(skill.gridRow - gridRow)
            if (not exact or dist == 0) and (not best or dist < bestDist) then
                best, bestDist = skill, dist
            end
        end
    end
    return best
end

-- Returns the nearest tree column in direction dir (1 = right, -1 = left)
function FindNeighbourTreeColumn(column, dir)
    local best = nil
    for _, skill in ipairs(BD.skills) do
        local c = skill.treeColumn
        if (c - column) * dir > 0 and (not best or math.abs(c - column) < math.abs(best - column)) then
            best = c
        end
    end
    return best
end

--------------------------------------------------------------------------------------
-- **Handle the D-Pad event**

function eventChannel1(sender, event)
    -- Console settings (no cartridge or from the title)
    if settingsFrom then
        MoveSettings(event)
        return
    end
    -- Language screen: up/down between English and Castellano
    if langScreenOpen then
        if event.Y < 0 then
            selectedLangIndex = math.min(selectedLangIndex + 1, #Lang.codes)
        elseif event.Y > 0 then
            selectedLangIndex = math.max(selectedLangIndex - 1, 1)
        end
        return
    end
    if not cartReady then return end  -- no cartridge or on its title: the D-pad moves nothing
    if event.X == 0 and event.Y == 0 then return end  -- No movement

    -- Kit screen: up/down between the starting kits
    if isTitleOpen and isKitScreenOpen then
        local kits = Cartridge.manifest.kits or {}
        if event.Y < 0 then
            selectedKitIndex = math.min(selectedKitIndex + 1, #kits)
        elseif event.Y > 0 then
            selectedKitIndex = math.max(selectedKitIndex - 1, 1)
        end
        return
    end

    -- Slot screen: up/down between the save slots
    if isTitleOpen and isSlotScreenOpen then
        if event.Y < 0 then
            MoveSlotCursor(1)
        elseif event.Y > 0 then
            MoveSlotCursor(-1)
        end
        return
    end

    -- Title screen: up/down between Continue and New game
    if isTitleOpen then
        if event.Y < 0 then
            selectedTitleIndex = math.min(selectedTitleIndex + 1, #titleOptions)
        elseif event.Y > 0 then
            selectedTitleIndex = math.max(selectedTitleIndex - 1, 1)
        end
        return
    end

    -- Map: the D-pad moves the cursor from place to place (or the journal selection)
    if isMapOpen then
        if isFishLogOpen then
            local n = #FishLogUI:Pages()
            if event.X > 0 then fishLogPage = fishLogPage % n + 1
            elseif event.X < 0 then fishLogPage = (fishLogPage - 2) % n + 1 end
        elseif isJournalOpen then
            MoveJournal(event.Y)
        else
            WorldMap:Move(gameState.flags or {}, event.X, event.Y)
        end
        return
    end

    -- Minigame: the D-pad belongs to it (in the cards, up = higher and down = lower)
    if gameState.minigame then
        Minigame:DPad(gameState.minigame, event)
        return
    end

    -- Shop: the D-pad only moves its cursor
    if gameState.trader then
        HandleTraderDPad(event)
        return
    end

    -- Equip mode navigation (LEFT/RIGHT only)
    if isEquipModeActive then
        if event.X > 0 then
            -- Right: move to slot 2
            selectedEquipSlot = 2
        elseif event.X < 0 then
            -- Left: move to slot 1
            selectedEquipSlot = 1
        end
        return  -- Block all other navigation while in equip mode
    end

    -- Skill tree navigation (only if NOT in equip mode)
    if isSkillTreeOpen and not isSkillConfirmationOpen then
        local currentSkill = selectedSkillId and Skill:GetSkillData(selectedSkillId)
        if not currentSkill then return end

        local target = nil
        if event.Y < 0 then
            -- Down: next row of the same tree
            target = FindSkillAt(currentSkill.treeColumn, currentSkill.gridRow + 1, true)
        elseif event.Y > 0 then
            -- Up: previous row of the same tree
            target = FindSkillAt(currentSkill.treeColumn, currentSkill.gridRow - 1, true)
        elseif event.X ~= 0 then
            -- Left/right: neighbour tree, in the nearest row
            local column = FindNeighbourTreeColumn(currentSkill.treeColumn, event.X > 0 and 1 or -1)
            if column then
                target = FindSkillAt(column, currentSkill.gridRow, false)
            end
        end

        if target then
            selectedSkillId = target.id
            -- Scroll so the selected row stays visible (rows 0-4)
            if target.gridRow - skillTreeScrollOffset > 4 then
                skillTreeScrollOffset = target.gridRow - 4
            elseif target.gridRow - skillTreeScrollOffset < 0 then
                skillTreeScrollOffset = target.gridRow
            end
        end
        return
    end

    if isRecipesMenuOpen then
        -- The recipes of the menu (the same PrintRecipes draws)
        local filteredRecipes = Utils:FilterRecipes(player, selectedItemForRecipes)

        -- Work out the largest possible offset
        local maxVisibleRecipes = 3  -- 51 pixels / 15 pixels per recipe
        local maxScrollOffset = math.max(0, (#filteredRecipes - maxVisibleRecipes) * 15)

        -- Recipe menu navigation: left and right walk the slots of the
        -- recipe (ingredients, result and tool); up and down change recipe
        local current = filteredRecipes[selectedRecipeIndex]
        if event.X ~= 0 and current then
            local count = #Utils:RecipeSlots(current)
            recipeItemIndex = math.max(1, math.min(count, recipeItemIndex + (event.X > 0 and 1 or -1)))
        elseif event.Y < 0 then -- Down
            if selectedRecipeIndex < #filteredRecipes then
                selectedRecipeIndex = selectedRecipeIndex + 1
                -- Fix the scroll if the selected recipe is out of view
                if selectedRecipeIndex * 15 - recipeScrollOffset > 51 then
                    recipeScrollOffset = math.min(maxScrollOffset, (selectedRecipeIndex - maxVisibleRecipes) * 15)
                end
            end
        elseif event.Y > 0 then -- Up
            if selectedRecipeIndex > 1 then
                selectedRecipeIndex = selectedRecipeIndex - 1
                -- Fix the scroll if the selected recipe is out of view
                if selectedRecipeIndex * 15 - recipeScrollOffset < 2 then
                    recipeScrollOffset = math.max(0, (selectedRecipeIndex - 1) * 15)
                end
            end
        end
        -- The new recipe may have fewer slots
        local shown = filteredRecipes[selectedRecipeIndex]
        if shown then
            recipeItemIndex = math.min(recipeItemIndex, #Utils:RecipeSlots(shown))
        end
        Utils:PrintRecipes(player, nil, selectedItemForRecipes, selectedRecipeIndex, recipeScrollOffset, recipeItemIndex)
        return
    elseif isOptionMenuOpen then
        if event.Y < 0 then -- Down
            selectedOptionIndex = math.min(selectedOptionIndex + 1, #currentOptions)
        elseif event.Y > 0 then -- Up
            selectedOptionIndex = math.max(selectedOptionIndex - 1, 1)
        end
        Utils:ShowOptions(video3, currentOptions, selectedOptionIndex)
        return
    elseif gameState.inCombat and gameState.selectingTarget and not IsAnyMenuOpen() then
        -- Pick a target: left/right (or up/down) jump between living enemies
        if event.X > 0 or event.Y < 0 then
            MoveTarget(1)
        elseif event.X < 0 or event.Y > 0 then
            MoveTarget(-1)
        end
        return
    elseif gameState.waitingForDecision and gameState.currentDecision and not IsAdventureInputBlocked() then
        -- Handle decision navigation (only if no menus open)
        local options = gameState.currentDecision.options
        if event.Y < 0 then -- Down
            selectedDecisionIndex = math.min(selectedDecisionIndex + 1, #options)
        elseif event.Y > 0 then -- Up
            selectedDecisionIndex = math.max(selectedDecisionIndex - 1, 1)
        end
        return
    elseif gameState.combatMenuActive and not IsAnyMenuOpen() then
        -- Handle combat menu navigation (only if no menus open)
        if event.Y < 0 then -- Down
            gameState.selectedCombatOption = math.min(gameState.selectedCombatOption + 1, #gameState.combatOptions)
        elseif event.Y > 0 then -- Up
            gameState.selectedCombatOption = math.max(gameState.selectedCombatOption - 1, 1)
        end
        return
    end

    -- Initial setup
    local maxCols = 5
    local totalItems = countInventoryItems()
    local maxAccessibleRow = math.min(4, math.ceil(totalItems / maxCols))

    -- Main navigation
    if isPlayerSheetOpen and not isFilteredInventoryOpen then
        handlePlayerSheetNavigation(event)
    elseif isInventoryOpen or isFilteredInventoryOpen then
        handleInventoryNavigation(event, totalItems, maxAccessibleRow, maxCols)
    end
end

-- Helper functions
function countInventoryItems()
    if isFilteredInventoryOpen then
        -- Only count equipment slot if NOT consumables (i.e., not in combat)
        local count = 0
        if inventoryFilterType ~= "consumable" and player.equipment[selectedEquipmentIndex] then
            count = 1
        end
        
        for itemName, _ in pairs(player.inventory) do
            local itemData = Utils:GetItemData(itemName)
            if itemData and itemData.type == inventoryFilterType then
                -- If itemSubType filter is set, check it; otherwise accept all
                if inventoryFilterSubType == nil or itemData.subType == inventoryFilterSubType then
                    count = count + 1
                end
            end
        end
        return count
    else
        local count = 0
        for _ in pairs(player.inventory) do count = count + 1 end
        return count
    end
end

function handlePlayerSheetNavigation(event)
    local rowMap = { {"lHand", "head", "rHand"}, {"accesory1", "body"}, {"accesory2", "feet"} }
    local statList = { "strength", "agility", "dexterity", "intelligence", "vitality" }

    -- Stat selector handling
    if selectedStatIndex and event.X > 0 then
        showSubStatsSelector, selectedStatIndex = true, nil
        return
    elseif showSubStatsSelector and event.X < 0 then
        showSubStatsSelector = false
        if player.points > 0 then
            selectedStatIndex = "vitality"
        else
            selectedStatIndex, selectedEquipmentIndex = nil, "rHand"
        end
        return
    end

    -- Move between stats
    if selectedStatIndex then
        navigateStats(event, statList)
        return
    end

    -- Move between equipment
    navigateEquipment(event, rowMap)
end

function navigateStats(event, statList)
    if player.points <= 0 then
        selectedStatIndex, selectedEquipmentIndex = nil, "lHand"
        return
    end

    local index = table.find(statList, selectedStatIndex)
    if not index then return end

    if event.Y < 0 and index < #statList then
        selectedStatIndex = statList[index + 1]
    elseif event.Y > 0 and index > 1 then
        selectedStatIndex = statList[index - 1]
    elseif event.X < 0 then
        selectedStatIndex, selectedEquipmentIndex = nil, "lHand"
    end
end

function navigateEquipment(event, rowMap)
    local currentRow, currentCol = findCurrentEquipmentPosition(rowMap)
    if not currentRow or not currentCol then return end

    -- Horizontal movement
    if event.X ~= 0 then
        handleHorizontalMovement(event, rowMap, currentRow, currentCol)
        return
    end

    -- Vertical movement
    if event.Y ~= 0 then
        handleVerticalMovement(event, rowMap, currentRow, currentCol)
    end
end

function findCurrentEquipmentPosition(rowMap)
    for rowIdx, row in ipairs(rowMap) do
        for colIdx, item in ipairs(row) do
            if item == selectedEquipmentIndex then
                return rowIdx, colIdx
            end
        end
    end
    return nil, nil
end

function handleHorizontalMovement(event, rowMap, currentRow, currentCol)
    if event.X < 0 and currentCol > 1 then
        selectedEquipmentIndex = rowMap[currentRow][currentCol - 1]
    elseif event.X > 0 and currentCol < #rowMap[currentRow] then
        selectedEquipmentIndex = rowMap[currentRow][currentCol + 1]
    elseif event.X > 0 then
        handleRightEdgeMovement()
    end
end

function handleRightEdgeMovement()
    if player.points > 0 then
        selectedEquipmentIndex, selectedStatIndex = nil, "strength"
    else
        showSubStatsSelector, selectedEquipmentIndex = true, nil
    end
end

function handleVerticalMovement(event, rowMap, currentRow, currentCol)
    local newRow = currentRow + (event.Y < 0 and 1 or -1)
    if newRow < 1 or newRow > #rowMap then return end

    if currentCol == 1 and selectedEquipmentIndex:find("accesory") then
        selectedEquipmentIndex = rowMap[newRow][1]
    elseif currentCol == 2 and (selectedEquipmentIndex == "body" or selectedEquipmentIndex == "feet") then
        selectedEquipmentIndex = rowMap[newRow][2]
    elseif currentRow == 1 then
        local targetCol = math.min(currentCol, #rowMap[newRow])
        selectedEquipmentIndex = rowMap[newRow][targetCol]
    end
end

function handleInventoryNavigation(event, totalItems, maxAccessibleRow, maxCols)
    if confirmedItemIndex then return end

    local newX, newY = selectedItemIndex.x, selectedItemIndex.y
    
    -- Turn the current position into an absolute index (1-20)
    local currentAbsolutePos = (newY - 1) * maxCols + newX
    
    -- Work out the new absolute position from the move
    local newAbsolutePos = currentAbsolutePos
    if event.X < 0 then
        newAbsolutePos = currentAbsolutePos - 1
    elseif event.X > 0 then
        newAbsolutePos = currentAbsolutePos + 1
    elseif event.Y < 0 then
        newAbsolutePos = currentAbsolutePos + maxCols
    elseif event.Y > 0 then
        newAbsolutePos = currentAbsolutePos - maxCols
    end
    
    -- Check the new absolute position is inside the limits
    if newAbsolutePos >= 1 and newAbsolutePos <= totalItems then
        -- Turn the absolute position back into coordinates (x,y)
        newY = math.ceil(newAbsolutePos / maxCols)
        newX = ((newAbsolutePos - 1) % maxCols) + 1
        
        -- Update the cursor position
        selectedItemIndex = vec2(newX, newY)
    end
end

--------------------------------------------------------------------------------------
-- Options system

local function ResetSelection()
    isOptionMenuOpen = false
    confirmedItemIndex = nil
    selectedItemIndex = vec2(1, 1)  -- Reset to the starting position
    video3:Clear(color.black)
    
    -- Redraw the inventory if it is open
    if isInventoryOpen then
        Utils:PrintInventory(player, nil, nil, selectedItemIndex, nil)
    end
end

local function GetAppropriateSlot(itemData)
    if not itemData then return "lHand" end  -- Safety
    
    if itemData.type == "weapon" then
        if not player.equipment.lHand then return "lHand" end
        if not player.equipment.rHand then return "rHand" end
        return "lHand" -- Default
    elseif itemData.type == "armor" then
        if itemData.subType == "head" then return "head" end
        if itemData.subType == "body" then return "body" end
        if itemData.subType == "feet" then return "feet" end
        if itemData.subType == "accesory" then
            if not player.equipment.accesory1 then return "accesory1" end
            if not player.equipment.accesory2 then return "accesory2" end
            return "accesory1"
        end
    end
    return "lHand" -- Default slot
end

function HandleOptionSelection()
    if #currentOptions == 0 or not confirmedItemIndex then 
        ResetSelection()
        return 
    end
    
    local option = currentOptions[selectedOptionIndex]
    local item = GetConfirmedItem()
    
    if not item then
        ResetSelection()
        return
    end
    
    if option.action == "equip" then
        local slot = GetAppropriateSlot(item.data)
        
        -- Unequip first if something is already in that slot
        if player.equipment[slot] then
            player:unequipItem(slot)  -- This puts it back in the inventory automatically
        end
        
        -- Equip the new item
        player:equipItem(item.name, slot)
        Sound:Play("equip")
        
    elseif option.action == "use" then
        player:useItem(item.name)
        
        -- If in combat, using item counts as player turn
        if gameState.inCombat then
            local action = {type = "item", itemName = item.name}
            -- Close inventory
            isFilteredInventoryOpen = false
            isInventoryOpen = false
            isOptionMenuOpen = false
            inventoryFilterType = nil
            inventoryFilterSubType = nil
            -- Execute turn (ExecuteTurn handles playerTurn internally)
            CombatSystem:ExecuteTurn(player, gameState.enemies, action, gameState, log, logIcons, Utils)
        end
    elseif option.action == "drop" then
        player:removeItemFromInventory(item.name, item.quantity)
    elseif option.action == "recipes" then
        isRecipesMenuOpen = true
        isInventoryOpen = false
        isOptionMenuOpen = false
        selectedItemForRecipes = item.name
        selectedRecipeIndex = 1
        recipeItemIndex = 1
        recipeScrollOffset = 0  -- Reset the scroll when the menu opens
        confirmedItemIndex = nil 
    end
    
    ResetSelection()
end


--------------------------------------------------------------------------------------
-- SKILL TREE SYSTEM

function ToggleSkillTree()
    if buttonD.ButtonDown then
        if gameState.trader then return end

        -- Don't toggle skill tree if filtered inventory is open (combat items menu)
        if isFilteredInventoryOpen then return end
        
        -- Close other menus
        isInventoryOpen = false
        isPlayerSheetOpen = false
        showSubStatsSelector, selectedStatIndex, selectedEquipmentIndex = false, nil, "lHand"
        
        isSkillTreeOpen = not isSkillTreeOpen
        if isSkillTreeOpen then
            selectedSkillId = BD.skills[1] and BD.skills[1].id  -- first skill in the BD
            skillTreeScrollOffset = 0
        end
    end
end

function HandleSkillTreeInput()
    if not isSkillTreeOpen then return end
    
    -- Don't handle input if confirmation window or equip mode is active
    if isSkillConfirmationOpen or isEquipModeActive then return end
    
    -- Try to learn/equip skill with button Z
    if buttonZ.ButtonDown and selectedSkillId then
        
        local skillData = Skill:GetSkillData(selectedSkillId)
        if not skillData then 
            return 
        end
        
        
        -- Check if already learned
        local isLearned = false
        for _, learnedId in ipairs(player.skills) do
            if learnedId == selectedSkillId then
                isLearned = true
                break
            end
        end
        
        
        if isLearned then
            -- Passives are not equipped (only actives go to the video4 slots)
            if skillData.type ~= "active" then
                Utils:AddLogEntry(log, logIcons, 1, 0, Lang:F("%s is passive: always active.", Lang:T(skillData.name)))
                return
            end
            -- Skill already learned: ACTIVATE EQUIP MODE
            isEquipModeActive = true
            equipModeSkillId = selectedSkillId
            selectedEquipSlot = 1  -- Start at slot 1
            equipModeJustActivated = true  -- Prevent equip in same frame
        else
            -- Skill not learned: show confirmation if requirements met
            -- (points, level and previous skill). If something is missing, the log explains it.
            local canLearn, reason, missing = Skill:CanLearnSkill(player, selectedSkillId)
            if not canLearn then
                local skillName = Lang:T(skillData.name)
                local msg = Lang:F("You can't learn %s yet.", skillName)
                if reason == "Insufficient level" then
                    msg = Lang:F("%s requires level %s.", skillName, skillData.requiredLevel)
                elseif reason == "Missing prerequisite" then
                    -- missing is the previous skill nearest to the root of the tree
                    msg = Lang:F("%s requires %s first.", skillName, Lang:T(missing and missing.name or "another skill"))
                elseif reason == "No skill points" then
                    msg = Lang:F("%s needs %s skill points.", skillName, Skill:GetCost(skillData))
                end
                Utils:AddLogEntry(log, logIcons, 0, 0, msg)
                return
            end

            -- All checks passed, show confirmation window
            isSkillConfirmationOpen = true
            skillToLearn = selectedSkillId
            skillConfirmationJustOpened = true  -- Prevent confirmation in same frame
        end
    end
end

function HandleEquipModeInput()
    if not isEquipModeActive then return end
    
    -- Don't handle input if mode just activated (wait for next frame)
    if equipModeJustActivated then
        equipModeJustActivated = false
        return
    end
    
    -- Confirm equip with button Z
    if buttonZ.ButtonDown then
        -- Check if skill is already equipped in another slot
        local otherSlot = selectedEquipSlot == 1 and 2 or 1  -- If slot 1, check slot 2, vice versa
        
        if player.selectedSkills[otherSlot] == equipModeSkillId then
            -- Skill is in the other slot: SWAP them
            local temp = player.selectedSkills[selectedEquipSlot]
            player.selectedSkills[selectedEquipSlot] = equipModeSkillId
            player.selectedSkills[otherSlot] = temp
            
        else
            -- Skill is not equipped or is in the same slot: just equip normally
            player.selectedSkills[selectedEquipSlot] = equipModeSkillId
            
        end
        
        -- Exit equip mode
        isEquipModeActive = false
        equipModeSkillId = nil
    end
    
    -- Cancel with button X
    if buttonX.ButtonDown then
        
        -- Exit equip mode without equipping
        isEquipModeActive = false
        equipModeSkillId = nil
    end
end

function HandleSkillConfirmation()
    if not isSkillConfirmationOpen then return end
    
    -- Don't handle input if window just opened (wait for next frame)
    if skillConfirmationJustOpened then
        skillConfirmationJustOpened = false
        return
    end
    
    -- Confirm with button Z
    if buttonZ.ButtonDown then
        -- LearnSkill checks the requirements, takes the point and applies the passives' statBonus
        local learned = Skill:LearnSkill(player, skillToLearn)
        if learned then Sound:Play("upgrade") end

        -- Auto-equip (actives only) in the first free slot
        -- If 2 skills already equipped, just learn (don't auto-equip)
        if learned then
            if not player.selectedSkills[1] then
                Skill:EquipSkill(player, skillToLearn, 1)
            elseif not player.selectedSkills[2] then
                Skill:EquipSkill(player, skillToLearn, 2)
            end
        end

        -- NO LOG MESSAGES AT ALL
        
        -- Close confirmation window
        isSkillConfirmationOpen = false
        skillToLearn = nil
    end
    
    -- Cancel with button X
    if buttonX.ButtonDown then
        isSkillConfirmationOpen = false
        skillToLearn = nil
    end
end

--------------------------------------------------------------------------------------
-- COMBAT SYSTEM

-- true if a menu is open over the combat (inventory, sheet, options...)
function IsAnyMenuOpen()
    return isInventoryOpen or isFilteredInventoryOpen or isPlayerSheetOpen or isSubStatsOpen
        or isOptionMenuOpen or isRecipesMenuOpen or isSkillTreeOpen or gameState.trader ~= nil
        or gameState.minigame ~= nil
end

-- true if Z, X and the D-pad belong to a menu: the story (dialogues, decisions)
-- does not read them. Includes the tick in which a menu closes (combatInputBlocked).
function IsAdventureInputBlocked()
    return chapterCard ~= nil or combatInputBlocked or IsAnyMenuOpen() or confirmedItemIndex ~= nil
        or selectedStatIndex ~= nil or isSkillConfirmationOpen or isEquipModeActive
end

function HandleCombatInput()
    if not gameState.inCombat or not gameState.playerTurn then
        return
    end

    -- With a menu open (or if a menu already used that Z this tick) combat reads no buttons
    if IsAnyMenuOpen() or combatInputBlocked then
        return
    end

    -- Target selection: the D-pad changes targetIndex (eventChannel1), Z confirms, X cancels
    if gameState.selectingTarget then
        local target = gameState.enemies[gameState.targetIndex]
        if not target or target.health <= 0 then
            gameState.targetIndex = FindAliveTargetIndex(gameState.targetIndex, 1)
        end

        if buttonZ.ButtonDown then
            local action = gameState.pendingAction
            gameState.selectingTarget = false
            gameState.pendingAction = nil
            if action then
                action.targetIndex = gameState.targetIndex
                RunCombatAction(action)
            end
        elseif buttonX.ButtonDown then
            -- Back to the combat menu without spending the turn
            gameState.selectingTarget = false
            gameState.pendingAction = nil
            video3:Clear(color.black)
        end
        return
    end

    -- If no combat menu is active, show it
    if not gameState.combatMenuActive then
        gameState.combatMenuActive = true
        gameState.combatOptions = BuildCombatOptions()
        gameState.selectedCombatOption = 1
        return
    end

    -- Rebuild the options every tick: a skill learned or equipped mid-fight shows up at once
    gameState.combatOptions = BuildCombatOptions()
    if gameState.selectedCombatOption > #gameState.combatOptions then
        gameState.selectedCombatOption = #gameState.combatOptions
    end

    -- ScreenButton0/1: shortcut to cast the skill equipped in that slot
    for slot = 1, 2 do
        if screenButtonSkills[slot].ButtonDown and player.selectedSkills[slot] then
            UseCombatSkill(player.selectedSkills[slot])
            return
        end
    end

    -- Confirm selection with buttonZ
    if buttonZ.ButtonDown then
        local option = gameState.combatOptions[gameState.selectedCombatOption]

        if option.action == "skill" then
            UseCombatSkill(option.skillId)

        elseif option.action == "attack" then
            RequestTarget({type = "attack"})

        elseif option.action == "defend" then
            RunCombatAction({type = "defend"})

        elseif option.action == "flee" then
            RunCombatAction({type = "flee"})

        elseif option.action == "item" then
            -- Open consumables inventory
            gameState.combatMenuActive = false
            isFilteredInventoryOpen = true
            filteredInventoryFromCombat = true  -- Mark as opened from combat
            inventoryFilterType = "consumable"
            inventoryFilterSubType = nil
            selectedItemIndex = vec2(1, 1)
            confirmedItemIndex = nil
            video3:Clear(color.black)
        end
    end
end

-- Index of the next living enemy from 'from' in direction dir (1 or -1), wrapping around.
-- If 'from' is alive and dir is 1, it may return 'from' itself (used to fix the target).
function FindAliveTargetIndex(from, dir)
    local n = #gameState.enemies
    if n == 0 then return 1 end
    local i = from or 1
    for _ = 1, n do
        if i < 1 then i = n elseif i > n then i = 1 end
        local e = gameState.enemies[i]
        if e and e.health > 0 then return i end
        i = i + dir
    end
    return 1
end

-- Changes target with the D-pad (skips the dead)
function MoveTarget(dir)
    local n = #gameState.enemies
    if n == 0 then return end
    local start = gameState.targetIndex + dir
    if start < 1 then start = n elseif start > n then start = 1 end
    gameState.targetIndex = FindAliveTargetIndex(start, dir)
end

-- Single target action: with one living enemy it goes at once; with more, the D-pad picks
function RequestTarget(action)
    local alive = CombatSystem:GetAliveEnemies(gameState.enemies)
    if #alive <= 1 then
        action.targetIndex = FindAliveTargetIndex(1, 1)
        RunCombatAction(action)
        return
    end
    gameState.targetIndex = FindAliveTargetIndex(gameState.targetIndex, 1)
    gameState.pendingAction = action
    gameState.selectingTarget = true
    gameState.combatMenuActive = false
end

-- Runs the turn with the action complete and closes the menu
function RunCombatAction(action)
    gameState.combatMenuActive = false
    video3:Clear(color.black)
    CombatSystem:ExecuteTurn(player, gameState.enemies, action, gameState, log, logIcons, Utils)
end

-- Combat menu options: Attack, the equipped active skills, Defend, Use Item and,
-- if the fight has onFlee (not bosses), Flee with its chance
function BuildCombatOptions()
    local options = {{text = "Attack", action = "attack"}}
    for slot = 1, 2 do
        local skillData = player.selectedSkills[slot] and Skill:GetSkillData(player.selectedSkills[slot])
        if skillData and skillData.type == "active" then
            -- cost: mana on the right of the row (red when there is not enough)
            table.insert(options, {text = skillData.name, action = "skill", skillId = skillData.id,
                cost = skillData.manaCost, costOk = player.mana >= skillData.manaCost})
        end
    end
    table.insert(options, {text = "Defend", action = "defend"})
    table.insert(options, {text = "Use Item", action = "item"})
    if gameState.combatFleeEvent then
        local chance = CombatSystem:FleeChance(player, gameState.enemies)
        table.insert(options, {text = Lang:F("Flee (%s%%)", chance), action = "flee"})
    end
    return options
end

-- Casts a skill as the turn's action. Without enough mana the turn is not spent.
-- Single target ones ask for a target; area ("all") and "self" ones go at once.
function UseCombatSkill(skillId)
    local skillData = Skill:GetSkillData(skillId)
    if not skillData or skillData.type ~= "active" then return end

    if player.mana < skillData.manaCost then
        Utils:AddLogEntry(log, logIcons, 0, 0, Lang:F("Not enough mana for %s!", Lang:T(skillData.name)))
        return
    end

    local action = {type = "skill", skillId = skillId}
    if skillData.target == "all" or skillData.target == "self" then
        RunCombatAction(action)
    else
        RequestTarget(action)
    end
end

function UpdateCombatAnimation()
    if not gameState.inCombat then return end
    local dt = cpu.DeltaTime

    -- Animate enemy sprite (alternate every 0.5s, with the tick's real time)
    gameState.enemyAnimTimer = gameState.enemyAnimTimer + dt
    if gameState.enemyAnimTimer >= 0.5 then
        gameState.enemyAnimFrame = (gameState.enemyAnimFrame + 1) % 2
        gameState.enemyAnimTimer = 0
    end

    -- Hit flashes and floating numbers of each enemy
    for _, e in ipairs(gameState.enemies) do
        if e.hitTimer > 0 then e.hitTimer = math.max(0, e.hitTimer - dt) end
        if e.popup then
            e.popup.timer = e.popup.timer - dt
            if e.popup.timer <= 0 then e.popup = nil end
        end
    end
end

-- The player's flash (red border) also runs outside combat (poison, traps...)
function UpdatePlayerHitTimer()
    if player.hitTimer and player.hitTimer > 0 then
        player.hitTimer = math.max(0, player.hitTimer - cpu.DeltaTime)
    end
    if player.missTimer and player.missTimer > 0 then
        player.missTimer = math.max(0, player.missTimer - cpu.DeltaTime)
    end
end

--------------------------------------------------------------------------------------
-- CHAPTER SYSTEM

function HandleChapterProgression()
    -- Don't handle if chapter is complete
    if gameState.chapterComplete then
        return
    end
    
    -- With any menu open (inventory, sheet, sub-stats, recipes, skills, shop...)
    -- Z belongs to that menu: it neither advances the story nor picks decisions
    if IsAdventureInputBlocked() then
        return
    end
    
    -- Continue after a dialogue with buttonZ
    if gameState.waitingForInput and buttonZ.ButtonDown then
        gameState.waitingForInput = false
        local nextEv = gameState.nextEvent  -- Save before clearing
        gameState.nextEvent = nil  -- Clear to prevent re-execution
        local cardFor = gameState.chapterCardFor
        gameState.chapterCardFor = nil
        gameState.heldBackground = nil
        if nextEv and cardFor then
            -- New chapter: first its title card, then the entry event
            StartChapterCard(cardFor, function()
                Chapters:ExecuteEvent(nextEv, player, gameState, log, logIcons, Utils)
            end)
        elseif nextEv then
            Chapters:ExecuteEvent(nextEv, player, gameState, log, logIcons, Utils)
        end
        return -- Don't process decisions in same frame
    end
    
    -- Manejar decisiones (only if we didn't just advance dialogue)
    if gameState.waitingForDecision then
        HandleDecisionInput()
    end
end

function HandleDecisionInput()
    if not gameState.currentDecision then return end
    
    -- Don't handle if interactive menus are open
    if IsAdventureInputBlocked() then
        return
    end
    
    local options = gameState.currentDecision.options
    
    -- DPad navigation is handled in eventChannel1
    
    -- Confirm the decision with buttonZ
    if buttonZ.ButtonDown then
        local selectedOption = options[selectedDecisionIndex]
        if not selectedOption then return end

        local chosenIndex = selectedDecisionIndex
        gameState.waitingForDecision = false
        gameState.currentDecision = nil
        selectedDecisionIndex = 1
        video3:Clear(color.black)

        -- Forge: upgrades the item and reopens the same forge (without the event tick),
        -- with the cursor where it was
        if selectedOption.forge then
            Chapters:Forge(selectedOption, player, gameState, log, logIcons, Utils)
            Chapters:HandleForge(selectedOption.forgeEvent, player, gameState, log, logIcons, Utils, true)
            local count = gameState.currentDecision and #gameState.currentDecision.options or 1
            selectedDecisionIndex = math.max(1, math.min(chosenIndex, count))
            return
        end

        -- Sockets: picking a piece opens the gem list; picking a gem sets it and goes back to the list
        if selectedOption.socketItem or selectedOption.socketBack then
            local ev = selectedOption.socketEvent
            if selectedOption.socketGem then
                Chapters:Socket(selectedOption, player, gameState, log, logIcons, Utils)
                Chapters:HandleSocket(ev, player, gameState, log, logIcons, Utils, true)
            elseif selectedOption.socketBack then
                Chapters:HandleSocket(ev, player, gameState, log, logIcons, Utils, true)
            else
                Chapters:HandleSocket(ev, player, gameState, log, logIcons, Utils, true, selectedOption.socketItem)
            end
            return
        end

        -- Run the next event
        if selectedOption.nextEvent then
            Chapters:ExecuteEvent(selectedOption.nextEvent, player, gameState, log, logIcons, Utils)
        end
    end
end

--------------------------------------------------------------------------------------
-- NPCS AND SHOP (logic in Trader.lua, drawing in Utils:PrintNpcScene / PrintTraderScreen)
-- Shop grid: 5 columns x 3 visible rows; state.index starts at 1.

local TRADER_COLS, TRADER_ROWS = Trader.COLS, Trader.VISIBLE_ROWS

-- NPC animation frame (2 frames, changes every 0.5 s)
function NpcFrame()
    return math.floor(cpu.Time * 2) % 2
end

-- Draws the current event's NPC (event.npc) over the background, outside combat and the shop
function DrawNpcScene()
    if gameState.inCombat or gameState.trader then return end
    local event = Chapters:GetEvent(player.chapter, gameState.currentEvent)
    local npc = event and Trader:GetNpc(event.npc)
    if npc then
        Utils:PrintNpcScene(npc, Trader:GetGold(gameState, event.npc), player.gold, NpcFrame())
    end
end

-- List of the open tab: the shop's (Trader) or the inn chest's (Stash)
function TraderList(state)
    if state.stash then
        return Stash:GetList(player, gameState, state.tab)
    end
    return Trader:GetList(player, state.npc, state.tab, gameState)
end

-- Keeps the index inside the list and the selected row in view
function ClampTraderSelection(state, count)
    if count == 0 then
        state.index, state.scroll = 1, 0
        return
    end
    state.index = math.max(1, math.min(state.index, count))
    local row = math.floor((state.index - 1) / TRADER_COLS)
    if row < state.scroll then
        state.scroll = row
    elseif row > state.scroll + TRADER_ROWS - 1 then
        state.scroll = row - (TRADER_ROWS - 1)
    end
    local maxScroll = math.max(0, math.ceil(count / TRADER_COLS) - TRADER_ROWS)
    state.scroll = math.max(0, math.min(state.scroll, maxScroll))
end

-- D-pad in the shop. Up from the first row goes to the tabs; on them,
-- left/right switch BUY/SELL (CHEST/BAG in the inn chest) and down goes back to the grid.
function HandleTraderDPad(event)
    local state = gameState.trader
    if state.onTabs then
        if event.X ~= 0 then
            local tab
            if state.stash then
                tab = event.X > 0 and "bag" or "chest"
            else
                tab = event.X > 0 and "sell" or "buy"
            end
            if tab ~= state.tab then
                state.tab, state.index, state.scroll = tab, 1, 0
            end
        elseif event.Y < 0 then
            state.onTabs = false
        end
        return
    end

    local count = #TraderList(state)
    local i = state.index - 1
    local col, row = i % TRADER_COLS, math.floor(i / TRADER_COLS)
    local lastRow = math.floor(math.max(0, count - 1) / TRADER_COLS)

    if event.Y > 0 then
        if row == 0 then
            state.onTabs = true
        else
            state.index = state.index - TRADER_COLS
        end
    elseif event.Y < 0 then
        if state.index + TRADER_COLS <= count then
            state.index = state.index + TRADER_COLS
        elseif row < lastRow then
            state.index = count  -- Last incomplete row: to the last item
        end
    elseif event.X > 0 then
        if col < TRADER_COLS - 1 and state.index < count then
            state.index = state.index + 1
        end
    elseif event.X < 0 then
        if col > 0 then
            state.index = state.index - 1
        end
    end
    ClampTraderSelection(state, count)
end

-- Minigame (fishing, cards, darts, locks...): runs alone, full screen, until Minigame:Update
-- returns true. Then it closes and the story goes on (nextEvent of the minigame event).
function HandleMinigame()
    local state = gameState.minigame
    local finished = Minigame:Update(state, {
        dt = cpu.DeltaTime,
        zDown = buttonZ.ButtonDown,
        xDown = buttonX.ButtonDown,
        zHeld = buttonZ.ButtonState,
        player = player,
        gameState = gameState,
        log = log,
        logIcons = logIcons,
        Utils = Utils,
    })
    if finished then
        gameState.minigame = nil
        combatInputBlocked = true  -- that Z/X already belongs to the minigame
        video1:Clear(color.black)
        video3:Clear(color.black)
        -- exitEvent: the exit the game picks (an opened lock goes to its okEvent)
        local nextId = state.exitEvent or state.nextEvent
        if nextId then
            Chapters:ExecuteEvent(nextId, player, gameState, log, logIcons, Utils)
        end
        -- Crafting: back to the inventory, like a plain craft
        if state.game == "craft" then
            isInventoryOpen = true
            selectedItemIndex = vec2(1, 1)
            confirmedItemIndex = nil
        end
        return
    end
    MinigameUI:Draw(state, Utils, player)
end

-- Closes the shop and the story goes on (nextEvent of the shop event)
function CloseTrader()
    local state = gameState.trader
    gameState.trader = nil
    combatInputBlocked = true  -- that X/Z already belongs to the shop
    video3:Clear(color.black)
    if state and state.nextEvent then
        Chapters:ExecuteEvent(state.nextEvent, player, gameState, log, logIcons, Utils)
    end
end

-- Z buys or sells one unit (on the tabs, goes down to the grid); X leaves
function HandleTraderInput()
    local state = gameState.trader
    if not state then return end

    if state.popup then
        state.popup.timer = state.popup.timer - cpu.DeltaTime
        if state.popup.timer <= 0 then state.popup = nil end
    end

    if buttonX.ButtonDown then
        CloseTrader()
        return
    end

    if state.stash then
        HandleStashInput(state)
        return
    end

    if not buttonZ.ButtonDown then return end
    if state.onTabs then
        state.onTabs = false
        return
    end

    local list = TraderList(state)
    local entry = list[state.index]
    if not entry then return end

    local ok, msg
    if state.tab == "sell" then
        ok, msg = Trader:Sell(player, gameState, state.npc, entry)
    else
        ok, msg = Trader:Buy(player, gameState, state.npc, entry)
    end

    if ok then Sound:Play("coin") end
    if ok then
        -- green +N when selling, red -N when buying (in the footer, 1.2 s)
        state.popup = {amount = state.tab == "sell" and entry.price or -entry.price, timer = 1.2}
        ClampTraderSelection(state, #TraderList(state))
    elseif msg then
        Utils:AddLogEntry(log, logIcons, 0, 0, msg)
    end
end

-- Inn chest: Z moves one unit (CHEST tab: to the bag; BAG tab: to the chest),
-- A moves the whole stack. Footer popup: +N green taken, -N red stored.
function HandleStashInput(state)
    local zDown, aDown = buttonZ.ButtonDown, buttonA.ButtonDown
    if not zDown and not aDown then return end
    if state.onTabs then
        state.onTabs = false
        return
    end

    local entry = TraderList(state)[state.index]
    if not entry then return end
    local amount = aDown and entry.owned or 1
    local taking = state.tab == "chest"
    local moved, msg
    if taking then
        moved, msg = Stash:Take(player, gameState, entry.name, amount)
    else
        moved, msg = Stash:Store(player, gameState, entry.name, amount)
    end

    if moved > 0 then
        Sound:Play("item")
        state.popup = {amount = taking and moved or -moved, timer = 1.2}
        ClampTraderSelection(state, #TraderList(state))
    elseif msg then
        Utils:AddLogEntry(log, logIcons, 0, 0, msg)
    end
end

function DrawTraderScreen()
    local state = gameState.trader
    if state.stash then
        local list = TraderList(state)
        ClampTraderSelection(state, #list)
        Utils:PrintStashScreen(player, state, list, Stash:Get(gameState), Stash.MAX_SLOTS, Player.MAX_SLOTS, NpcFrame())
        Utils:PrintStashHint(state)
        return
    end
    local npc = Trader:GetNpc(state.npc)
    if not npc then return end
    local list = TraderList(state)
    ClampTraderSelection(state, #list)
    Utils:PrintTraderScreen(player, state, npc, Trader:GetGold(gameState, state.npc), list, NpcFrame())
    Utils:PrintTraderHint(state)
end

--------------------------------------------------------------------------------------
-- GAME OVER

-- PERMADEATH: on death the saved game is wiped in the same tick the game over
-- shows (before the cartridge can be pulled out). There is no Continue nor retry:
-- Z only starts a new game.
function SealDeath()
    gameState.deathSealed = true
    if flashMemory then
        -- Only the slot in play is wiped (the other slots keep their games)
        ClearSaveSlot(saveSlot)
    end
end

-- Draws the game over screen. Z starts from scratch.
function HandleGameOver()
    if not gameState.deathSealed then SealDeath() end

    video1:Clear(color.black)
    -- Centred with the translated length (4 px per character)
    local title = Lang:T("GAME OVER")
    local note = Lang:T("Permadeath: no retries")
    local hint = Lang:T("Press Z for a new game")
    Utils:Tprint(video1, vec2(64 - #title * 2, 18), gameFontAlter1, nil, nil, nil, title)
    Utils:Tprint(video1, vec2(64 - #note * 2, 32), gameFont, nil, nil, nil, note)
    Utils:Tprint(video1, vec2(64 - #hint * 2, 42), gameFont, nil, nil, nil, hint)
    video3:Clear(color.black)

    if buttonZ.ButtonDown then
        OpenNewGame()
    end
end

--------------------------------------------------------------------------------------
-- ENDING (the last chapter's chapter_end with ending = "name", Chapters:HandleChapterEnd)
-- The game stops on EndingUI's screen: the ending card and the credits roll. At the end Z goes
-- back to the title. The save is not touched: it stays at the last decision before the end,
-- so Continue lets the player look for another ending. The endings found are kept in
-- FlashMemory0 (data.endings["c<cartridge id>_<kind>"] = 1) and the roll counts them.

-- Writes this ending as found and returns how many of this cartridge's have been found
local function RecordEnding(kind)
    local prefix = "c" .. tostring(Cartridge.manifest and Cartridge.manifest.id or 0) .. "_"
    if not settingsMemory then return 1 end
    local ok, data = pcall(function() return settingsMemory:Load() end)
    if not ok or type(data) ~= "table" then data = {} end
    if type(data.endings) ~= "table" then data.endings = {} end
    data.endings[prefix .. kind] = 1
    pcall(function() return settingsMemory:Save(data) end)
    local found = 0
    for key in pairs(data.endings) do
        if key:sub(1, #prefix) == prefix then found = found + 1 end
    end
    return found
end

local function StartEnding(ending)
    ending.started = true
    local kills = 0
    for _, n in pairs(gameState.kills or {}) do kills = kills + n end
    local manifest = Cartridge.manifest or {}
    local bgKey = Chapters:GetBackground(player.chapter, gameState.currentEvent)
    local bgs = BD.sheets.backgrounds or {}
    local bg = bgKey and (bgs[bgKey] or bgs[BD.sheets.defaultBackground])
    EndingUI:Start(ending, {
        drawBg = bg and function(tint) DrawBackgroundSprite(bg, tint) end or nil,
        level = player.level, kills = kills, gold = player.gold,
        found = RecordEnding(ending.kind or "normal"), count = manifest.endingCount or 3,
        cast = manifest.endingCast, playerName = player.name,
    })
    Sound:Play("discover")
end

function HandleEnding()
    local ending = gameState.ending
    if not ending.started then StartEnding(ending) end
    video4:Clear(color.black)
    if EndingUI:Update(Utils, cpu.DeltaTime, buttonZ.ButtonDown, buttonZ.ButtonState) then
        -- Back to the title (Continue returns to the last decision)
        ResetState()
        Init()
    end
end

-- Leaves the chapter, combat, menu and log state as at boot
function ResetState()
    chapterCard = nil
    gameState.lastPlace = nil  -- no place card for the first event after loading
    -- Sound: no pending effects and every place's music from the start
    Sound:ClearQueue()
    Sound:ResetMusic()

    -- Chapter and combat state
    gameState.currentEvent = 0
    gameState.inCombat = false
    gameState.enemies = {}
    gameState.targetIndex = 1
    gameState.selectingTarget = false
    gameState.pendingAction = nil
    gameState.playerTurn = true
    gameState.waitingForInput = false
    gameState.waitingForDecision = false
    gameState.currentDecision = nil
    gameState.nextEvent = nil
    gameState.combatVictoryEvent = nil
    gameState.combatDefeatEvent = nil
    gameState.combatFleeEvent = nil
    gameState.chapterComplete = false
    gameState.chapterCardFor = nil
    gameState.heldBackground = nil
    gameState.gameOver = false
    gameState.deathSealed = false
    gameState.ending = nil   -- the last chapter's ending (HandleEnding)
    EndingUI:Stop()
    gameState.combatMenuActive = false
    gameState.combatOptions = {}
    gameState.selectedCombatOption = 1
    gameState.trader = nil
    gameState.minigame = nil
    gameState.npcGold = {}
    gameState.shops = {}
    gameState.stash = {}
    gameState.clock = 0
    gameState.flags = {}
    gameState.resume = {}
    gameState.kills, gameState.bounties, gameState.fishLog = {}, {}, {}
    gameState.hazard, gameState.hazardTicks = nil, 0  -- zone hazard (Chapters:ApplyHazard)

    -- Menus
    isInventoryOpen, isPlayerSheetOpen, isSubStatsOpen, showSubStatsSelector = false, false, false, false
    isFilteredInventoryOpen, filteredInventoryFromCombat = false, false
    inventoryFilterType, inventoryFilterSubType = nil, nil
    isOptionMenuOpen, isRecipesMenuOpen = false, false
    isSkillTreeOpen, isSkillConfirmationOpen, isEquipModeActive = false, false, false
    selectedItemIndex, confirmedItemIndex = vec2(1, 1), nil
    selectedEquipmentIndex, selectedStatIndex = "lHand", nil
    selectedDecisionIndex = 1

    -- Log
    log = {}
    logScrollOffset = 0

    -- Half-played skill effects
    Utils:ClearVfx()

    -- Map closed and without the "new" hint
    isMapOpen = false
    isJournalOpen = false
    WorldMap:Close()
    WorldMap.fresh = false

    video3:Clear(color.black)
end

-- New game: new player (with the chosen starting kit) and chapter 0
function ResetGame(kit)
    ResetState()
    CreatePlayer(kit)
    if DEBUG then
        Testing()
    end
    StartChapter0()
end

function StartChapter0()
    -- First event of the cartridge (CreatePlayer already sets the starting chapter)
    local startEvent = Cartridge.manifest.startEvent or 0
    gameState.currentEvent = startEvent
    Utils:AddLogEntry(log, logIcons, 0, 0, "Permadeath: death is final.")
    Utils:AddLogEntry(log, logIcons, 1, 0, "Tip: A inventory, S stats, D skills, M map.")
    Utils:AddLogEntry(log, logIcons, 1, 0, "A lit S or D button means points to spend.")
    StartChapterCard(player.chapter, function()
        Chapters:ExecuteEvent(startEvent, player, gameState, log, logIcons, Utils)
    end)
end

--------------------------------------------------------------------------------------
-- CHAPTER CARD (title card)
-- When a chapter starts (new game or after chapter_end) the game pauses ~4.3 s on
-- video1: the background of its first phase, dimmed and with cinema bars that open; the
-- rule lines grow from the centre, "CHAPTER N" appears and the name is typed
-- letter by letter with a flash at the end. Z cuts it short (after 1.2 s). When it ends,
-- it runs the entry event (onDone). It saves nothing: it is only a presentation.

local CARD_TOTAL = 4.3
local CARD_SKIP = 1.2
local CARD_GOLD = Color(249, 194, 43)

function StartChapterCard(chapterId, onDone)
    local data = Chapters.list and Chapters.list[chapterId]
    if not data then
        onDone()
        return
    end
    local label = chapterId == 0 and Lang:T("PROLOGUE") or Lang:F("CHAPTER %s", chapterId)
    local phase = data.phases and data.phases[1]
    chapterCard = {
        t = 0, onDone = onDone, label = label, name = Lang:T(data.name or ""),
        bg = phase and phase.background, typed = 0,
        total = CARD_TOTAL, skip = CARD_SKIP, dim = 70,
    }
    Sound:Play("discover")
    video2:Clear(color.black)
    video3:Clear(color.black)
end

-- PLACE CARD: the same card, shorter, each time the player walks or travels into another
-- place (Chapters.onPlaceChange). Label = the map (region) in gold, name = the place.
-- The first visit lasts longer; Z cuts it short almost at once.
local PLACE_CARD_NEW = 3.0
local PLACE_CARD_SEEN = 1.8

local function StartPlaceCard(place, eventId, onDone)
    local node, mapId = WorldMap:FindNode(place)
    if not node then return false end
    local map = WorldMap:GetMap(mapId)
    local seen = (gameState.flags or {})["map_" .. place]
    chapterCard = {
        t = 0, onDone = onDone,
        label = string.upper(Lang:T(map and map.name or "")),
        name = Lang:T(node.name or place),
        bg = Chapters:GetBackground(player.chapter, eventId), typed = 0,
        total = seen and PLACE_CARD_SEEN or PLACE_CARD_NEW, skip = 0.3, dim = 90,
    }
    Sound:Play("map")
    video2:Clear(color.black)
    video3:Clear(color.black)
    return true
end

Chapters.onPlaceChange = function(place, eventId, resume)
    return StartPlaceCard(place, eventId, resume)
end

local function CardCentered(y, text, col)
    Utils:Tprint(video1, vec2(64 - #text * 2, y), gameFont, nil, nil, nil, text, col, 32)
end

-- true while the card is on screen (the game waits)
function UpdateChapterCard()
    local c = chapterCard
    if not c then return false end
    c.t = c.t + cpu.DeltaTime
    -- Every card plays on the same CARD_TOTAL timeline, scaled to its own length
    local scale = CARD_TOTAL / (c.total or CARD_TOTAL)
    local t = c.t * scale

    if (c.t > (c.skip or CARD_SKIP) and t < CARD_TOTAL - 0.5 and buttonZ.ButtonDown) then
        c.t = (CARD_TOTAL - 0.5) / scale
        t = CARD_TOTAL - 0.5
    end
    if t >= CARD_TOTAL then
        chapterCard = nil
        video1:Clear(color.black)
        c.onDone()
        return false
    end

    local fade = math.min(1, t / 0.6)
    if t > CARD_TOTAL - 0.5 then fade = (CARD_TOTAL - t) / 0.5 end
    local v = math.floor(255 * fade)

    video1:Clear(color.black)
    -- Dimmed background (the one of the chapter's first phase)
    local bgs = BD.sheets.backgrounds
    local bg = bgs and (bgs[c.bg] or bgs[BD.sheets.defaultBackground])
    if bg then
        local d = math.floor((c.dim or 70) * fade)
        DrawBackgroundSprite(bg, Color(d, d, d + 8))
    end

    -- Cinema bars: they open at the start and close again at the end
    local bar = 14
    if t < 0.8 then bar = 32 - math.floor(18 * (t / 0.8)) end
    if t > CARD_TOTAL - 0.5 then bar = 14 + math.floor(18 * (1 - fade)) end
    video1:FillRect(vec2(0, 0), vec2(127, bar - 1), color.black)
    video1:FillRect(vec2(0, 64 - bar), vec2(127, 63), color.black)
    local lineC = Color(math.floor(249 * fade), math.floor(194 * fade), math.floor(43 * fade))
    video1:DrawLine(vec2(0, bar), vec2(127, bar), lineC)
    video1:DrawLine(vec2(0, 63 - bar), vec2(127, 63 - bar), lineC)

    -- "CHAPTER N", with rule lines that open from the centre
    if t >= 0.6 then
        local u = math.min(1, (t - 0.6) / 0.5)
        local half = math.floor(56 * u)
        if half > 0 then
            video1:DrawLine(vec2(64 - half, 24), vec2(64 + half, 24), lineC)
        end
        local shown = math.min(#c.label, math.floor((t - 0.7) / 0.05))
        if shown > 0 then
            CardCentered(18, c.label:sub(1, shown), Color(v, math.floor(v * 0.76), math.floor(v * 0.17)))
        end
    end

    -- The name, letter by letter
    if t >= 1.4 then
        local shown = math.min(#c.name, math.floor((t - 1.4) / 0.07) + 1)
        if shown > c.typed then
            c.typed = shown
        end
        local txt = c.name:sub(1, shown)
        local w = #c.name * 4
        Utils:Tprint(video1, vec2(64 - math.floor(w / 2) + 1, 33), gameFont, nil, nil, nil, txt, color.black, 32)
        Utils:Tprint(video1, vec2(64 - math.floor(w / 2), 32), gameFont, nil, nil, nil, txt, Color(v, v, v), 32)
        local doneAt = 1.4 + #c.name * 0.07
        if t > doneAt then
            local ru = math.min(1, (t - doneAt) / 0.4)
            local half = math.floor((math.floor(w / 2) + 6) * ru)
            video1:DrawLine(vec2(64 - half, 42), vec2(64 + half, 42), lineC)
            -- Flash that runs along the name
            if t < doneAt + 0.6 then
                local gx = math.floor(64 - math.floor(w / 2) + w * ((t - doneAt) / 0.6))
                video1:DrawLine(vec2(gx + 2, 31), vec2(gx - 2, 39), color.white)
            end
        end
    end
    return true
end

--------------------------------------------------------------------------------------
-- SAVING IN FLASHMEMORY
-- Saved when each decision is reached (gameState.onDecisionReached, called by Chapters).
-- Plain data only: the player is rebuilt with Player:new on load.

local SAVE_VERSION = 1
local SKILL_SLOT_EMPTY = 0   -- FlashMemory does not keep nil holes in a list

-- SAVE SLOTS: the cartridge's FlashMemory holds {last = n, slots = {s1 = save, s2, s3}}
-- (string keys: FlashMemory does not keep nil holes in a list). A memory written before
-- the slots (one save at the top, with "version") reads as slot 1 and becomes a container
-- the next time it is written. saveSlot is the slot in play.
SAVE_SLOTS = 3
saveSlot = 1

function ReadSaveContainer()
    local ok, data = pcall(function() return flashMemory and flashMemory:Load() end)
    if not ok or type(data) ~= "table" then return {last = 1, slots = {}} end
    if type(data.slots) == "table" then
        return {last = tonumber(data.last) or 1, slots = data.slots}
    end
    if data.version == SAVE_VERSION then
        return {last = 1, slots = {s1 = data}}
    end
    return {last = 1, slots = {}}
end

local function WriteSaveContainer(container)
    if not flashMemory then return false end
    local ok, saved = pcall(function()
        return flashMemory:Save({last = container.last, slots = container.slots})
    end)
    return ok and saved ~= false
end

-- Slot played last (the one Continue offers)
function LastSaveSlot()
    local last = math.floor(ReadSaveContainer().last or 1)
    return math.max(1, math.min(SAVE_SLOTS, last))
end

-- Wipes a slot (permadeath); the others stay
function ClearSaveSlot(slot)
    local container = ReadSaveContainer()
    container.slots["s" .. slot] = nil
    -- An empty container still marks the memory as used (MigrateLegacySave does not refill it)
    container.slots.dead = 1
    return WriteSaveContainer(container)
end

-- Short summary of a slot for the title: {chapter, event, level}, or nil if it is empty
function SlotSummary(slot)
    local save = ReadSaveData(slot)
    if not save then return nil end
    return {chapter = tonumber(save.chapter) or 0, event = tonumber(save.event) or 0,
        level = tonumber(save.level) or 1}
end

function SaveGame()
    local p = player
    local recipeNames = {}
    for _, recipe in ipairs(p.recipes) do
        table.insert(recipeNames, recipe.name)
    end
    local skills = {}
    for _, id in ipairs(p.skills) do
        table.insert(skills, id)
    end

    local data = {
        version = SAVE_VERSION,
        chapter = p.chapter, subChapter = p.subChapter, event = gameState.currentEvent,
        gold = p.gold, level = p.level, exp = p.exp, expToNextLevel = p.expToNextLevel,
        points = p.points, skillPoints = p.skillPoints,
        hunger = p.hunger, sleepyness = p.sleepyness,
        health = p.health, maxHealth = p.maxHealth, mana = p.mana, maxMana = p.maxMana,
        baseStats = {
            strength = p.baseStats.strength, agility = p.baseStats.agility,
            dexterity = p.baseStats.dexterity, intelligence = p.baseStats.intelligence,
            vitality = p.baseStats.vitality,
        },
        equipment = {},
        inventory = {},
        skills = skills,
        skill1 = p.selectedSkills[1] or SKILL_SLOT_EMPTY,
        skill2 = p.selectedSkills[2] or SKILL_SLOT_EMPTY,
        recipes = recipeNames,
        buffs = {},
        debuffs = {},
        npcGold = {},
        shops = {},
        stash = {},
        clock = math.floor(gameState.clock or 0),
        flags = {},
        forge = {},
        gems = {},
        resume = {},
        kills = {},
        bounties = {},
        fish = {},
    }
    for slot, itemName in pairs(p.equipment) do data.equipment[slot] = itemName end
    for itemName, qty in pairs(p.inventory) do data.inventory[itemName] = qty end
    for name, turns in pairs(p.buffs) do data.buffs[name] = turns end
    for name, turns in pairs(p.debuffs) do data.debuffs[name] = turns end
    for id, gold in pairs(gameState.npcGold or {}) do data.npcGold[id] = gold end
    for id, shop in pairs(gameState.shops or {}) do
        local items = {}
        for name, qty in pairs(shop.items or {}) do items[name] = qty end
        data.shops[id] = {at = math.floor(shop.at or 0), ch = shop.ch or 0, v = shop.v or 0, items = items}
    end
    for itemName, qty in pairs(gameState.stash or {}) do data.stash[itemName] = qty end
    for itemName, level in pairs(p.forge or {}) do data.forge[itemName] = level end
    for itemName, gem in pairs(p.gems or {}) do data.gems[itemName] = gem end
    for name, n in pairs(gameState.kills or {}) do data.kills[name] = n end
    for id, b in pairs(gameState.bounties or {}) do data.bounties[id] = b end
    for name, size in pairs(gameState.fishLog or {}) do data.fish[name] = size end
    for place, eventId in pairs(gameState.resume or {}) do data.resume[place] = eventId end
    -- Flags as 1 (only the ones set)
    for name, on in pairs(gameState.flags or {}) do
        if on then data.flags[name] = 1 end
    end

    local container = ReadSaveContainer()
    container.slots["s" .. saveSlot] = data
    container.slots.dead = nil
    container.last = saveSlot
    return WriteSaveContainer(container)
end

-- Returns the save of a slot (the one in play by default) if it is valid, or nil
function ReadSaveData(slot)
    local data = ReadSaveContainer().slots["s" .. (slot or saveSlot)]
    if type(data) ~= "table" or data.version ~= SAVE_VERSION then
        return nil
    end
    return data
end

-- Whether any slot has a game
function HasSaveGame()
    for i = 1, SAVE_SLOTS do
        if ReadSaveData(i) then return true end
    end
    return false
end

-- Rebuilds the player from the save. Returns the event where it was saved, or nil.
-- Fixed item names (typos): given by the cartridge (CNMain.itemRenames).
-- Recipes are named "<item> Recipe", so they are translated with the same map.
local function ItemRenames()
    return Cartridge.manifest.itemRenames or {}
end

local function RenamedItem(name)
    return ItemRenames()[name] or name
end

local function RenamedRecipe(name)
    local itemName = name:gsub(" Recipe$", "")
    local renames = ItemRenames()
    if renames[itemName] then
        return renames[itemName].." Recipe"
    end
    return name
end

function LoadGame()
    local data = ReadSaveData()
    if not data then return nil end

    local b = data.baseStats
    player = Player:new(data.chapter, data.subChapter, data.gold, Cartridge.manifest.playerName or "Player", data.level, data.exp,
        data.expToNextLevel, data.points, data.skillPoints, data.hunger, data.sleepyness,
        data.health, data.maxHealth, data.mana, data.maxMana,
        {b.strength, b.agility, b.dexterity, b.intelligence, b.vitality}, {}, {}, {}, {})

    -- Forge levels before the gear, so equipItem adds their bonus
    -- (saves without forge start with none)
    for itemName, level in pairs(data.forge or {}) do
        level = tonumber(level)
        if level and level > 0 then player.forge[RenamedItem(itemName)] = math.min(3, math.floor(level)) end
    end
    -- Socketed gems (like the forge: before the gear)
    for itemName, gem in pairs(data.gems or {}) do
        if type(gem) == "string" and player:GemEffect(gem) then player.gems[RenamedItem(itemName)] = gem end
    end

    -- Gear first (with an empty inventory it always fits): equipItem takes it out of the inventory
    for slot, itemName in pairs(data.equipment or {}) do
        itemName = RenamedItem(itemName)
        player:addItemToInventory(itemName, 1)
        player:equipItem(itemName, slot, true)
    end
    for itemName, qty in pairs(data.inventory or {}) do
        player:addItemToInventory(RenamedItem(itemName), tonumber(qty) or 1)
    end

    -- Skills: added in tree order (root first) and only if their chain of previous
    -- skills is complete. A skill saved without its previous ones (old save or from a
    -- version with other requirements) is dropped and its points are returned.
    local savedSkills = {}
    for _, id in pairs(data.skills or {}) do
        id = tonumber(id)
        if id and Skill:GetSkillData(id) then savedSkills[id] = true end
    end
    local added = true
    while added do
        added = false
        for id in pairs(savedSkills) do
            local skillData = Skill:GetSkillData(id)
            if not Skill:GetMissingPrerequisite(player, skillData) then
                table.insert(player.skills, id)
                Skill:ApplyPassiveBonus(player, skillData)
                savedSkills[id] = nil
                added = true
            end
        end
    end
    for id in pairs(savedSkills) do
        player.skillPoints = player.skillPoints + Skill:GetCost(Skill:GetSkillData(id))
    end
    local s1, s2 = tonumber(data.skill1), tonumber(data.skill2)
    if s1 and s1 ~= SKILL_SLOT_EMPTY and Skill:IsLearned(player, s1) then player.selectedSkills[1] = s1 end
    if s2 and s2 ~= SKILL_SLOT_EMPTY and Skill:IsLearned(player, s2) then player.selectedSkills[2] = s2 end

    -- Known recipes (besides the ones the inventory already discovered)
    local known = {}
    for _, recipe in ipairs(player.recipes) do known[recipe.name] = true end
    for _, name in pairs(data.recipes or {}) do
        name = RenamedRecipe(name)
        if not known[name] then
            for _, category in ipairs(BD.recipeLists) do
                for _, recipe in ipairs(category) do
                    if recipe.name == name and not known[name] then
                        table.insert(player.recipes, recipe)
                        known[name] = true
                    end
                end
            end
        end
    end

    for name, turns in pairs(data.buffs or {}) do player.buffs[name] = turns end
    for name, turns in pairs(data.debuffs or {}) do player.debuffs[name] = turns end

    -- Traders' gold (saves without npcGold use the starting one from BD.npcs)
    gameState.npcGold = {}
    for id, gold in pairs(data.npcGold or {}) do
        if BD.npcs[id] and tonumber(gold) then gameState.npcGold[id] = tonumber(gold) end
    end

    -- Shop windows and restock clock (saves without them restock when the shop opens)
    gameState.clock = tonumber(data.clock) or 0
    gameState.shops = {}
    for id, shop in pairs(data.shops or {}) do
        if BD.npcs[id] and type(shop) == "table" then
            local items = {}
            for name, qty in pairs(shop.items or {}) do
                if tonumber(qty) then items[name] = tonumber(qty) end
            end
            gameState.shops[id] = {at = tonumber(shop.at) or 0, ch = tonumber(shop.ch) or 0,
                v = tonumber(shop.v) or 0, items = items}
        end
    end

    -- Inn chest (saves without it start empty)
    gameState.stash = {}
    for itemName, qty in pairs(data.stash or {}) do
        qty = tonumber(qty)
        if qty and qty > 0 then
            itemName = RenamedItem(itemName)
            gameState.stash[itemName] = math.min(Stash.MAX_STACK, (gameState.stash[itemName] or 0) + math.floor(qty))
        end
    end

    -- Story flags (saves without flags start with none)
    gameState.flags = {}
    for name, on in pairs(data.flags or {}) do
        if on then gameState.flags[name] = true end
    end
    -- The cartridge can fix flags of older saves
    if Cartridge.manifest and Cartridge.manifest.FixFlags then
        Cartridge.manifest:FixFlags(gameState.flags, player)
    end

    -- Kills per enemy (bounty board), accepted bounties (Bounty) and
    -- fishing journal (record size per species). Saves without them start empty
    gameState.kills, gameState.bounties, gameState.fishLog = {}, {}, {}
    for name, n in pairs(data.kills or {}) do
        if tonumber(n) then gameState.kills[name] = tonumber(n) end
    end
    for id, b in pairs(data.bounties or {}) do
        if tonumber(b) then gameState.bounties[id] = tonumber(b) end
    end
    for name, size in pairs(data.fish or {}) do
        if tonumber(size) then gameState.fishLog[name] = tonumber(size) end
    end

    -- Last decision of each place in the chapter (Chapters:TravelTarget); saves without
    -- resume enter each place through its hub
    gameState.resume = {}
    for place, eventId in pairs(data.resume or {}) do
        if tonumber(eventId) then gameState.resume[place] = tonumber(eventId) end
    end

    -- The saved maximums already include the gear's MAXHEALTH/MAXMANA, which equipItem
    -- has just added again: the saved ones win
    player.maxHealth = data.maxHealth
    player.maxMana = data.maxMana
    player.health = math.min(data.health, player.maxHealth)
    player.mana = math.min(data.mana, player.maxMana)
    player:updateSubStats()

    return tonumber(data.event) or 0
end

-- Loads the save and repeats the decision where it was saved
function ContinueGame()
    ResetState()
    local eventId = LoadGame()
    if not eventId then
        ResetGame()
        return
    end
    Utils:AddLogEntry(log, logIcons, 3, 0, "Game loaded.")
    -- Games from before the map: mark the places already walked as visited
    Chapters:RestoreMap(gameState, player.chapter, eventId)
    Chapters:ExecuteEvent(eventId, player, gameState, log, logIcons, Utils)
end

-- Autosave on reaching a decision
gameState.onDecisionReached = function()
    if SaveGame() then
        Utils:AddLogEntry(log, logIcons, 1, 0, "Game saved.")
    else
        Utils:AddLogEntry(log, logIcons, 0, 0, "Save failed: cartridge memory full?")
    end
end

--------------------------------------------------------------------------------------
-- TITLE SCREEN (only if there is a saved game): Continue / New game on video3

-- New game: the starting kit screen if the cartridge has kits; if not, straight in
function OpenNewGame()
    local kits = Cartridge.manifest.kits
    if kits and #kits > 0 then
        isTitleOpen = true
        isKitScreenOpen = true
        selectedKitIndex = math.min(Cartridge.manifest.defaultKit or 1, #kits)
        video3:Clear(color.black)
        return
    end
    isTitleOpen = false
    video3:Clear(color.black)
    ResetGame()
end

-- Kit screen: the background, a panel with "Choose your start" and the selected kit's
-- two lines on video1, and the kits as options on video3. Z starts, X goes back to the title.
function HandleKitScreen()
    local kits = Cartridge.manifest.kits
    local kit = kits[selectedKitIndex]
    video1:Clear(color.black)
    DrawBackground()
    video1:FillRect(vec2(6, 14), vec2(121, 49), color.black)
    video1:DrawRect(vec2(6, 14), vec2(121, 49), Color(62, 53, 70))
    local head = Lang:T("Choose your start")
    Utils:Tprint(video1, vec2(64 - #head * 2, 18), gameFontAlter1, nil, nil, nil, head)
    for i, line in ipairs(kit.lines or {}) do
        local txt = Lang:T(line)
        Utils:Tprint(video1, vec2(64 - #txt * 2, 23 + i * 8), gameFont, nil, nil, nil, txt, nil, 28)
    end

    local options = {}
    for _, k in ipairs(kits) do table.insert(options, {text = k.name}) end
    Utils:PrintDecisionOptions(options, selectedKitIndex)

    if buttonZ.ButtonDown then
        isKitScreenOpen = false
        isTitleOpen = false
        video3:Clear(color.black)
        ResetGame(kit)
    elseif buttonX.ButtonDown then
        isKitScreenOpen = false
        Init()
    end
end

-- Title screen art: the background where the saved game stopped (no spoilers: the player
-- has already been there; with no save, the opening one), dimmed, the cartridge logo
-- floating over it and, with a save, its chapter and level
local TITLE_DIM = Color(120, 120, 140)

-- Dimmed background of a save summary (nil: the opening one)
local function DrawTitleBackground(summary)
    video1:Clear(color.black)
    local key
    if summary then
        key = Chapters:GetBackground(summary.chapter, summary.event)
    else
        key = Chapters:GetBackground(0, Cartridge.manifest.startEvent or 1)
    end
    local bgs = BD.sheets.backgrounds or {}
    local bg = (key and bgs[key]) or bgs[BD.sheets.defaultBackground]
    if bg then DrawBackgroundSprite(bg, TITLE_DIM) end
end

-- "PROLOGUE  Level 3" / "CHAPTER 4  Level 12"
local function SummaryText(summary)
    local where = (summary.chapter == 0) and Lang:T("PROLOGUE") or Lang:F("CHAPTER %s", summary.chapter)
    return where .. "  " .. Lang:F("Level %s", summary.level)
end

function DrawTitleScreen()
    DrawTitleBackground(titleSave)

    if BD.sheets.title then
        local bob = math.floor(math.sin(cpu.Time * 2) * 1.5 + 0.5)
        video1:DrawSprite(vec2(29, 5 + bob), BD.sheets.title, 0, 0, color.white, color.clear)
    end
    if titleSave then
        local found = Lang:F("Saved game (slot %s)", saveSlot)
        Utils:OutlinedText(video1, vec2(64 - #found * 2, 39), gameFont, found)
        local info = SummaryText(titleSave)
        Utils:OutlinedText(video1, vec2(64 - #info * 2, 48), gameFontAlter1, info)
    end
end

-- SLOT SCREEN: Load game (only slots with a game) or New game (any slot; a used one asks
-- before it is overwritten, and the old game stays until the new one first saves).
-- video1: the selected slot's background and the 3 slots; video3: the buttons.
local SLOT_FRAME = Color(62, 53, 70)
local SLOT_GREY = Color(155, 171, 178)
local SLOT_WARN = Color(249, 194, 43)

local function OpenSlotScreen(mode)
    isSlotScreenOpen = true
    slotMode = mode
    slotConfirm = false
    slotSummaries = {}
    for i = 1, SAVE_SLOTS do slotSummaries[i] = SlotSummary(i) or false end
    selectedSlotIndex = saveSlot
    if mode == "new" then
        -- New game: the first empty slot, if any
        for i = SAVE_SLOTS, 1, -1 do
            if not slotSummaries[i] then selectedSlotIndex = i end
        end
    elseif not slotSummaries[selectedSlotIndex] then
        for i = SAVE_SLOTS, 1, -1 do
            if slotSummaries[i] then selectedSlotIndex = i end
        end
    end
end

function MoveSlotCursor(dir)
    selectedSlotIndex = math.max(1, math.min(SAVE_SLOTS, selectedSlotIndex + dir))
    slotConfirm = false
end

local function DrawSlotScreen()
    DrawTitleBackground(slotSummaries[selectedSlotIndex] or nil)
    local head = Lang:T(slotMode == "load" and "LOAD GAME" or "NEW GAME")
    Utils:OutlinedText(video1, vec2(64 - #head * 2, 3), gameFontAlter1, head)
    for i = 1, SAVE_SLOTS do
        local y = 12 + (i - 1) * 17
        local selected = (i == selectedSlotIndex)
        video1:FillRect(vec2(4, y), vec2(123, y + 15), color.black)
        video1:DrawRect(vec2(4, y), vec2(123, y + 15), selected and color.white or SLOT_FRAME)
        local summary = slotSummaries[i]
        local name = Lang:F("Slot %s", i)
        Utils:Tprint(video1, vec2(8, y + 2), selected and gameFontAlter1 or gameFont, nil, nil, nil, name)
        local info = summary and SummaryText(summary) or Lang:T("Empty")
        Utils:Tprint(video1, vec2(8, y + 9), gameFont, nil, nil, nil, info, summary and nil or SLOT_GREY)
    end

    video3:Clear(color.black)
    local line1, zText
    if slotConfirm then
        line1, zText = Lang:F("Overwrite slot %s?", selectedSlotIndex), "Yes"
    elseif slotMode == "load" then
        line1, zText = Lang:T("Choose a game"), "Load"
    else
        line1, zText = Lang:T("Choose a slot"), "Start"
    end
    Utils:Tprint(video3, vec2(2, 3), gameFont, nil, nil, nil, line1, slotConfirm and SLOT_WARN or nil)
    video3:DrawSprite(vec2(2, 13), guiButtons, 4, 0, color.white, color.clear)
    Utils:Tprint(video3, vec2(16, 16), gameFont, nil, nil, nil, zText)
    video3:DrawSprite(vec2(2, 27), guiButtons, 5, 0, color.white, color.clear)
    Utils:Tprint(video3, vec2(16, 30), gameFont, nil, nil, nil, slotConfirm and "No" or "Back")
end

local function HandleSlotScreen()
    DrawSlotScreen()
    local summary = slotSummaries[selectedSlotIndex]
    if buttonZ.ButtonDown then
        if slotMode == "load" then
            if not summary then
                Sound:Play("error")
                return
            end
            saveSlot = selectedSlotIndex
            isSlotScreenOpen = false
            isTitleOpen = false
            video3:Clear(color.black)
            ContinueGame()
        elseif summary and not slotConfirm then
            slotConfirm = true
        else
            saveSlot = selectedSlotIndex
            isSlotScreenOpen = false
            OpenNewGame()
        end
    elseif buttonX.ButtonDown then
        if slotConfirm then
            slotConfirm = false
        else
            isSlotScreenOpen = false
        end
    end
end

function HandleTitleScreen()
    if settingsFrom then
        HandleSettingsScreen()
        return
    end
    if isKitScreenOpen then
        HandleKitScreen()
        return
    end
    if isSlotScreenOpen then
        HandleSlotScreen()
        return
    end
    DrawTitleScreen()
    Utils:PrintDecisionOptions(titleOptions, selectedTitleIndex)

    if buttonZ.ButtonDown then
        local action = titleOptions[selectedTitleIndex].action
        if action == "settings" then
            OpenSettings("title")
            return
        end
        if action == "continue" then
            isTitleOpen = false
            video3:Clear(color.black)
            ContinueGame()
        elseif action == "load" then
            OpenSlotScreen("load")
        else
            OpenSlotScreen("new")
        end
    end
end

--------------------------------------------------------------------------------------
--------------------------------------------------------------------------------------

--------------------------------------------------------------------------------------
-- CARTRIDGES (Scripts/Core/Cartridge.lua)
-- No cartridge: "Insert a cartridge" and the game stopped. Inserting one with a game loads its
-- content, lights its LED and shows its title ("Press a key to continue"); then the
-- usual title (Continue / New game) or the new game. Pulling it out forgets it: on
-- inserting it again (the same or another) it starts from scratch, from its title.

local function Blink()
    return math.floor(cpu.Time * 2) % 2 == 0
end

-- Turns off the game LEDs (Z, S, D and skills) while no game is running
local function GameLedsOff()
    buttonZ.LedState = false
    buttonS.LedState = false
    buttonD.LedState = false
    if buttonM then buttonM.LedState = false end
    for _, led in ipairs(skillLeds) do
        if led then led.State = false end
    end
end

-- Console screen with no game: logo, fixed notice and a blinking hint on video1,
-- the short notice on video3, and the log (video2) and skills (video4) in black
local consoleLogo = rom.User.SpriteSheets["Img/Stickers/ConsoleSticker.png"]  -- VOLTEX RPG SYSTEM logo, 102x12 cell
local MSG_COLOR = Color(249, 194, 43)    -- Resurrect 64 yellow
local HINT_COLOR = Color(155, 171, 178)  -- Resurrect 64 grey
local FRAME_COLOR = Color(62, 53, 70)    -- Resurrect 64 dark grey

local function CenterX(text)
    return 64 - #text * 2
end

-- Splits a short video3 text into its two lines ("No\ncartridge"), already translated
local function ShortLines(key)
    return Lang:T(key):match("^([^\n]*)\n?(.*)$")
end

-- text and hint: English keys; short: video3 notice in two lines split by "\n";
-- settings: adds "Z: Settings" on video3 (no cartridge)
local function DrawCartMessage(text, hint, short, settings)
    text, hint = Lang:T(text), hint and Lang:T(hint)
    local short1, short2 = ShortLines(short)
    video1:Clear(color.black)
    video1:DrawRect(vec2(1, 1), vec2(126, 62), FRAME_COLOR)
    if consoleLogo then
        video1:DrawSprite(vec2(13, 8), consoleLogo, 0, 0, color.white, color.clear)
    end
    Utils:Tprint(video1, vec2(CenterX(text), 30), gameFont, nil, nil, nil, text, MSG_COLOR, 32)
    if hint and Blink() then
        Utils:Tprint(video1, vec2(CenterX(hint), 42), gameFont, nil, nil, nil, hint, HINT_COLOR, 32)
    end

    video2:Clear(color.black)
    video3:Clear(color.black)
    Utils:Tprint(video3, vec2(2, 4), gameFont, nil, nil, nil, short1, MSG_COLOR)
    Utils:Tprint(video3, vec2(2, 12), gameFont, nil, nil, nil, short2, MSG_COLOR)
    if settings then
        video3:DrawSprite(vec2(2, 23), guiButtons, 4, 0, color.white, color.clear)
        Utils:Tprint(video3, vec2(16, 26), gameFont, nil, nil, nil, "Settings")
    end
    video4:Clear(color.black)
end

-- If the cartridge's FlashMemory has no game, copy the one that was in the console
-- (before cartridges the game went in FlashMemory0)
local function MigrateLegacySave()
    if HasSaveGame() then return end
    -- A memory with something written (e.g. the permadeath mark) is not overwritten with
    -- the old game: it only migrates if the cartridge is really empty
    local okCur, current = pcall(function() return flashMemory and flashMemory:Load() end)
    if okCur and type(current) == "table" and next(current) ~= nil then return end
    local legacy = Cartridge:LegacyFlash()
    if not legacy or not flashMemory then return end
    local ok, data = pcall(function() return legacy:Load() end)
    if ok and type(data) == "table" and data.version == SAVE_VERSION then
        pcall(function() return flashMemory:Save(data) end)
    end
end

-- Loads the cartridge and prepares its title screen
function StartCartridge(slot)
    Cartridge:Load(slot)
    flashMemory = Cartridge:Flash()
    MigrateLegacySave()

    ResetState()
    CreatePlayer()
    if DEBUG then
        Testing()
    end

    isTitleOpen = false
    isCartTitleOpen = true
    cartTitleKeysHeld = true
    video2:Clear(color.black)
    video3:Clear(color.black)
    video4:Clear(color.black)
end

local function AnyKeyHeld()
    return buttonZ.ButtonState or buttonX.ButtonState or buttonA.ButtonState or buttonS.ButtonState
        or buttonD.ButtonState or dPad.X ~= 0 or dPad.Y ~= 0
end

-- Cartridge title: its logo (70x28, the same as the sticker) centred on video1
-- and "Press a key to continue" on video3. Any key goes on.
function HandleCartTitle()
    video1:Clear(color.black)
    if BD.sheets.title then
        video1:DrawSprite(vec2(29, 18), BD.sheets.title, 0, 0, color.white, color.clear)
    end
    video3:Clear(color.black)
    if Blink() then
        local line1, line2 = ShortLines("Press a key\nto continue")
        Utils:Tprint(video3, vec2(2, 4), gameFont, nil, nil, nil, line1)
        Utils:Tprint(video3, vec2(2, 12), gameFont, nil, nil, nil, line2)
    end

    -- A new key (not the one already held when the title appeared)
    local held = AnyKeyHeld()
    if held and not cartTitleKeysHeld then
        isCartTitleOpen = false
        Sound:Play("start")
        video3:Clear(color.black)
        Init()
    end
    cartTitleKeysHeld = held
end

-- At the start of each update(). Returns true if the game can go on this tick.
function UpdateCartridge()
    local slot = Cartridge:Detect()
    local playable = slot and slot.load and slot or nil
    Cartridge:UpdateLeds(playable)

    if not slot then
        -- Pulling it out forgets it: inserting it again starts from scratch (title and Continue / New game)
        if Cartridge.current then Sound:Play("cartOut") end
        cartReady = false
        Cartridge:Eject()
        GameLedsOff()
        -- No cartridge: Z opens the console settings
        if settingsFrom == "console" then
            HandleSettingsScreen()
        elseif buttonZ.ButtonDown then
            OpenSettings("console")
        else
            DrawCartMessage("Insert a cartridge", "into any slot", "No\ncartridge", true)
        end
        return false
    end
    if not playable then
        if Cartridge.current then Sound:Play("cartOut") end
        cartReady = false
        Cartridge:Eject()
        GameLedsOff()
        DrawCartMessage("No game on this cartridge", "Try another one", "Empty\ncartridge")
        return false
    end
    if settingsFrom == "console" then
        CloseSettings()  -- inserting a cartridge closes the console settings
    end
    if slot ~= Cartridge.current then
        -- No effect on inserting the cartridge: it overlapped with the cartridge's title theme
        cartReady = false
        GameLedsOff()
        StartCartridge(slot)
    end
    if isCartTitleOpen then
        cartReady = false
        HandleCartTitle()
        return false
    end
    cartReady = true
    return true
end

-- The player and the game are created when a cartridge is inserted (StartCartridge, in update)

--------------------------------------------------------------------------------------
-- LANGUAGE (Scripts/Core/Lang.lua)
-- The first time (no language saved in FlashMemory0) LANGUAGE / IDIOMA shows: the D-pad
-- picks English or Castellano and Z confirms. After that, Select (LedButton14) changes the language
-- at any time (also with no cartridge). The language is saved in FlashMemory0.

local langOptions = {{text = "English"}, {text = "Castellano"}}

function ChangeLanguage(code)
    Lang:Set(code)
    Lang:Save(settingsMemory)
    if cartReady and player then
        -- In Spanish it shows "Idioma: castellano"
        Utils:AddLogEntry(log, logIcons, 3, 0, "Language: English")
        -- The combat menu keeps "Flee (N%)" already built: it is rebuilt
        if gameState.inCombat then
            gameState.combatOptions = BuildCombatOptions()
        end
    end
end

function HandleLanguageScreen()
    video1:Clear(color.black)
    video1:DrawRect(vec2(1, 1), vec2(126, 62), FRAME_COLOR)
    if consoleLogo then
        video1:DrawSprite(vec2(13, 8), consoleLogo, 0, 0, color.white, color.clear)
    end
    local title = "LANGUAGE / IDIOMA"
    Utils:Tprint(video1, vec2(CenterX(title), 30), gameFont, nil, nil, nil, title, MSG_COLOR, 32)
    video2:Clear(color.black)
    video4:Clear(color.black)
    Utils:PrintDecisionOptions(langOptions, selectedLangIndex)
    GameLedsOff()
    buttonZ.LedColor = Color(249, 194, 43)
    buttonZ.LedState = Blink()

    if buttonZ.ButtonDown then
        langScreenOpen = false
        video3:Clear(color.black)
        ChangeLanguage(Lang.codes[selectedLangIndex])
    end
end

--------------------------------------------------------------------------------------
-- CONSOLE SETTINGS (in FlashMemory0, next to the language)
-- Opened with Z with no cartridge, or with "Settings" on the game title. Up/down pick the
-- row, left/right change the value (Z too on the yes/no ones), X or "Back" close and
-- save. Rows: language, master volume, music volume and boot animation.
-- On video1: title at y=3, 9 px rows from y=14 (marker at x=3, name at x=12 and value
-- from x=72: text or a 10 segment bar with the % after it). On video3, the keys.

local SETTING_ROWS = {"Language", "Volume", "Music", "Boot intro", "Back"}
local SET_BAR_ON = Color(249, 194, 43)
local SET_BAR_OFF = Color(62, 53, 70)

-- Reads the settings that are not Lang's nor Sound's (the boot animation)
local function LoadConsoleSettings()
    local ok, data = pcall(function() return settingsMemory and settingsMemory:Load() end)
    if ok and type(data) == "table" and data.intro ~= nil then
        bootIntro = data.intro ~= false and data.intro ~= 0
    end
end

local function SaveConsoleSettings()
    Lang:Save(settingsMemory)
    Sound:Save(settingsMemory)
    if not settingsMemory then return end
    local ok, data = pcall(function() return settingsMemory:Load() end)
    if not ok or type(data) ~= "table" then data = {} end
    data.intro = bootIntro and 1 or 0
    pcall(function() return settingsMemory:Save(data) end)
end

function OpenSettings(from)
    settingsFrom = from
    settingsIndex = 1
    video3:Clear(color.black)
end

function CloseSettings()
    if not settingsFrom then return end
    SaveConsoleSettings()
    settingsFrom = nil
    video3:Clear(color.black)
end

-- Changes the value of the selected row: dir = -1 (left) or 1 (right)
function ChangeSetting(dir)
    local row = SETTING_ROWS[settingsIndex]
    if row == "Language" then
        ChangeLanguage(Lang:Next())
    elseif row == "Volume" then
        Sound:SetLevel(math.max(0, math.min(100, math.floor(Sound.level / 10 + 0.5) * 10 + dir * 10)))
    elseif row == "Music" then
        Sound:SetMusicLevel(math.max(0, math.min(100, math.floor(Sound.musicLevel / 10 + 0.5) * 10 + dir * 10)))
    elseif row == "Boot intro" then
        bootIntro = not bootIntro
    end
end

-- D-pad in the settings (eventChannel1)
function MoveSettings(event)
    if event.Y < 0 then
        settingsIndex = math.min(settingsIndex + 1, #SETTING_ROWS)
    elseif event.Y > 0 then
        settingsIndex = math.max(settingsIndex - 1, 1)
    elseif event.X ~= 0 then
        ChangeSetting(event.X > 0 and 1 or -1)
    end
end

local function DrawSettingBar(y, level)
    for i = 0, 9 do
        local x = 72 + i * 4
        video1:FillRect(vec2(x, y + 1), vec2(x + 2, y + 5), (i < math.floor(level / 10 + 0.5)) and SET_BAR_ON or SET_BAR_OFF)
    end
    Utils:Tprint(video1, vec2(114, y), gameFont, nil, nil, nil, tostring(level))
end

function HandleSettingsScreen()
    video1:Clear(color.black)
    video1:DrawRect(vec2(1, 1), vec2(126, 62), FRAME_COLOR)
    local title = Lang:T("Settings")
    Utils:Tprint(video1, vec2(CenterX(title), 3), gameFontAlter1, nil, nil, nil, title)
    for i, row in ipairs(SETTING_ROWS) do
        local y = 5 + i * 9
        video1:DrawSprite(vec2(3, y - 1), logIcons, i == settingsIndex and 5 or 4, 0, color.white, color.clear)
        Utils:Tprint(video1, vec2(12, y), gameFont, nil, nil, nil, row, i == settingsIndex and MSG_COLOR or nil)
        if row == "Language" then
            Utils:Tprint(video1, vec2(72, y), gameFont, nil, nil, nil, Lang.code == "es" and "Castellano" or "English")
        elseif row == "Volume" then
            DrawSettingBar(y, Sound.level)
        elseif row == "Music" then
            DrawSettingBar(y, Sound.musicLevel)
        elseif row == "Boot intro" then
            Utils:Tprint(video1, vec2(72, y), gameFont, nil, nil, nil, bootIntro and "On" or "Off")
        end
    end

    video2:Clear(color.black)
    video4:Clear(color.black)
    video3:Clear(color.black)
    Utils:Tprint(video3, vec2(2, 4), gameFont, nil, nil, nil, "Left/Right: change")
    video3:DrawSprite(vec2(2, 13), guiButtons, 5, 0, color.white, color.clear)
    Utils:Tprint(video3, vec2(16, 16), gameFont, nil, nil, nil, "Back")
    GameLedsOff()

    if buttonX.ButtonDown then
        CloseSettings()
    elseif buttonZ.ButtonDown then
        local row = SETTING_ROWS[settingsIndex]
        if row == "Back" then
            CloseSettings()
        elseif row == "Language" or row == "Boot intro" then
            ChangeSetting(1)
        end
    end
end

--------------------------------------------------------------------------------------
-- BOOT ANIMATION (before any other screen, once per power on)
-- ~3.8 s on video1: VOLTEX comes in from the left with speed lines and lands
-- with a shake; a lightning bolt lights the screen and "RPG SYSTEM" appears below; a
-- flash runs along the logo and everything fades to black. The jingle is "SfxBoot" (Sound.sfx),
-- synced with these times (tools/make_boot_jingle.py). Any key cuts it short.
-- The logo (ConsoleSticker.png, 102x12) is split into VOLTEX (x 0..59) and RPG SYSTEM (60..101)
-- with DrawCustomSprite; if the engine rejects it, it is drawn whole after the lightning.

local introTime = nil        -- nil: not started; number: seconds; false: finished
local introSplitOk = true

local INTRO_LAND = 0.9       -- VOLTEX lands
local INTRO_BOLT = 1.3       -- lightning
local INTRO_FADE = 3.4       -- the fade starts
local INTRO_END = 3.8
local INTRO_ORANGE = Color(247, 150, 23)
local INTRO_GOLD = Color(249, 194, 43)
local INTRO_CYAN = Color(143, 211, 255)

local function DrawLogoPart(x, y, px, w, tint)
    if introSplitOk then
        local ok = pcall(function()
            video1:DrawCustomSprite(vec2(x, y), consoleLogo, vec2(px, 0), vec2(w, 12), tint, color.clear)
        end)
        if ok then return end
        introSplitOk = false
    end
    -- No clipping: the whole logo, only once (when drawing the left part)
    if px == 0 then
        video1:DrawSprite(vec2(13, y + 8), consoleLogo, 0, 0, tint, color.clear)
    end
end

local function Fade(v)
    return Color(math.floor(255 * v), math.floor(255 * v), math.floor(255 * v))
end

local function HandleIntro()
    if not introTime then
        introTime = 0
        Sound:Play("boot")
    end
    local dt = cpu.DeltaTime
    introTime = introTime + dt
    local t = introTime

    -- Any key cuts it short: jumps to the fade
    if t > 0.6 and t < INTRO_FADE and AnyKeyHeld() then
        introTime = INTRO_FADE
        t = INTRO_FADE
    end
    if t >= INTRO_END then
        introTime = false
        video1:Clear(color.black)
        return
    end

    GameLedsOff()
    video2:Clear(color.black)
    video3:Clear(color.black)
    video4:Clear(color.black)

    local v = 1
    if t > INTRO_FADE then v = 1 - (t - INTRO_FADE) / (INTRO_END - INTRO_FADE) end
    local tint = Fade(v)

    -- Lightning: two white flashes in a row
    local flash = (t >= INTRO_BOLT and t < INTRO_BOLT + 0.07) or (t >= INTRO_BOLT + 0.12 and t < INTRO_BOLT + 0.17)
    if flash then
        video1:Clear(color.white)
        return
    end
    video1:Clear(color.black)

    -- Shake on landing (and a little during the lightning)
    local ox, oy = 0, 0
    if t >= INTRO_LAND and t < INTRO_LAND + 0.2 then
        local k = math.floor((t - INTRO_LAND) * 40)
        ox, oy = (k % 2 == 0) and 2 or -2, (k % 3 == 0) and 1 or -1
    elseif t >= INTRO_BOLT + 0.17 and t < INTRO_BOLT + 0.3 then
        ox = (math.floor(t * 60) % 2 == 0) and 1 or -1
    end

    -- VOLTEX: comes in from the left braking softly
    local fx, fy = 34, 16
    local x = fx
    if t < INTRO_LAND then
        local u = math.max(0, (t - 0.2) / (INTRO_LAND - 0.2))
        local e = 1 - (1 - u) ^ 3
        x = math.floor(-64 + (fx + 64) * e)
        -- Speed lines behind the logo while it brakes
        if u > 0 and u < 1 then
            local len = math.floor(30 * (1 - e)) + 4
            for i = 0, 3 do
                local ly = fy + 1 + i * 3
                video1:DrawLine(vec2(x - len - i * 3, ly), vec2(x - 2, ly), i % 2 == 0 and INTRO_ORANGE or INTRO_GOLD)
            end
        end
    end
    local boltPhase = t >= INTRO_BOLT and t < INTRO_BOLT + 0.45
    local volTint = (boltPhase and math.floor(t * 30) % 2 == 0) and color.white or tint
    if t >= 0.2 then
        DrawLogoPart(x + ox, fy + oy, 0, 60, volTint)
    end

    -- Zigzag bolt from the top edge down to RPG SYSTEM's spot
    if boltPhase and t >= INTRO_BOLT + 0.17 then
        local pts = {{70, 0}, {58, 12}, {68, 22}, {56, 34}, {64, 40}}
        local c = (math.floor(t * 40) % 2 == 0) and color.white or INTRO_CYAN
        for i = 1, #pts - 1 do
            video1:DrawLine(vec2(pts[i][1] + ox, pts[i][2]), vec2(pts[i + 1][1] + ox, pts[i + 1][2]), c)
            video1:DrawLine(vec2(pts[i][1] + 1 + ox, pts[i][2]), vec2(pts[i + 1][1] + 1 + ox, pts[i + 1][2]), c)
        end
    end

    -- RPG SYSTEM below, blinking as it appears
    if t >= INTRO_BOLT + 0.17 then
        local since = t - (INTRO_BOLT + 0.17)
        if since > 0.25 or math.floor(since * 40) % 2 == 0 then
            DrawLogoPart(43 + ox, 34 + oy, 60, 42, tint)
        end
    end

    -- Rule line that opens from the centre, and a flash that crosses VOLTEX
    if t >= 1.9 then
        local u = math.min(1, (t - 1.9) / 0.4)
        local half = math.floor(30 * u)
        local lc = Fade(v)
        video1:DrawLine(vec2(64 - half, 52), vec2(64 + half, 52), v >= 1 and INTRO_ORANGE or lc)
    end
    if t >= 2.1 and t < 2.6 then
        local u = (t - 2.1) / 0.5
        local gx = math.floor(34 + u * 62)
        video1:DrawLine(vec2(gx + 3, fy), vec2(gx - 3, fy + 11), color.white)
        video1:DrawLine(vec2(gx + 4, fy), vec2(gx - 2, fy + 11), INTRO_CYAN)
    end
end

-- true while the animation runs (the game waits)
function UpdateIntro()
    if introTime == false then return false end
    if not consoleLogo then introTime = false return false end
    HandleIntro()
    return introTime ~= false
end

-- At the start of each update(), before the cartridge. Returns false while the language screen is up.
function UpdateLanguage()
    if langScreenOpen == nil then
        Lang:Load(settingsMemory)
        Sound:Load(settingsMemory)
        LoadConsoleSettings()
        if not bootIntro then introTime = false end  -- setting: no boot animation
        langScreenOpen = not Lang.chosen
    end
    -- The boot animation goes before any other screen
    if UpdateIntro() then
        return false
    end
    if langScreenOpen then
        HandleLanguageScreen()
        return false
    end
    if buttonSelect.ButtonDown then
        ChangeLanguage(Lang:Next())
    end
    return true
end

--------------------------------------------------------------------------------------
-- SONIDO (Scripts/Core/Sound.lua)
-- Music: each tick SelectMusic picks the track for the situation (title, combat, boss,
-- shop, game over) or the place; Sound changes it with a fade. Effects: the button
-- clicks here, the D-pad in eventChannel1 and the rest where each thing happens.
-- Start (LedButton15) changes the master volume (100/70/40/0); saved in FlashMemory0.

function SelectMusic()
    if langScreenOpen ~= false or not Cartridge.current then return nil end
    if isCartTitleOpen or isTitleOpen then return Sound:Track("title") end
    if not player then return nil end
    if gameState.gameOver then return Sound:Track("gameover") end
    if gameState.ending then return Sound:Track("title") end
    if gameState.inCombat then
        -- combatBoss: false, true ("boss" track) or the id of a boss with its own track (music.bosses)
        local boss = gameState.combatBoss
        local own = type(boss) == "string" and Sound.cart and Sound.cart.music.bosses and Sound.cart.music.bosses[boss]
        return own or Sound:Track(boss and "boss" or "battle") or Sound:Track("battle")
    end
    if gameState.trader and not gameState.trader.stash then return Sound:Track("shop") or Sound:ZoneTrack(nil, nil) end
    local place = Chapters:GetPlace(player.chapter, gameState.currentEvent)
    return Sound:ZoneTrack(place, Chapters:GetBackground(player.chapter, gameState.currentEvent))
end

local sliderLast, sliderSaveTimer = nil, 0
local switchLast = nil   -- previous position of Switch0 (nil: not read yet)
local sliderTop = nil   -- maximum value of the slider (found out once)

-- Maximum of Slider0. The engine has no "Interval": other properties are tried inside
-- a pcall and, if none exists, 100 is assumed and raised if the value goes over it.
local function SliderTop(val)
    -- A value with decimals between 0 and 1: the slider goes from 0 to 1
    if not sliderTop and val > 0 and val < 1 then sliderTop = 1 end
    if not sliderTop then
        for _, prop in ipairs({"Max", "MaxValue", "Maximum"}) do
            local ok, n = pcall(function() return volumeSlider[prop] end)
            if ok and type(n) == "number" and n > 0 then sliderTop = n break end
        end
        sliderTop = sliderTop or 100
    end
    if val > sliderTop then sliderTop = val end
    return sliderTop
end

function UpdateSound()
    -- Switch0: mute / unmute (on = sound). Slider0: volume; when released (1 s without
    -- moving it) it is saved. If the board does not have them, nothing happens (Start still works).
    -- The switch only counts when moved: its position at power on mutes nothing
    -- (it is not clear which position is State = true on each board).
    if muteSwitch then
        local okS, st = pcall(function() return muteSwitch.State end)
        if okS and type(st) == "boolean" then
            if switchLast ~= nil and st ~= switchLast then
                Sound:SetMuted(not Sound.muted)
                if cartReady and player then
                    Utils:AddLogEntry(log, logIcons, 3, 0, Sound.muted and "Sound off" or "Sound on")
                end
            end
            switchLast = st
        end
    end
    if volumeSlider then
        local okV, val = pcall(function() return volumeSlider.Value end)
        if not okV or type(val) ~= "number" then val = sliderLast end
        if val ~= nil and val ~= sliderLast then
            if sliderLast ~= nil then
                -- Inverted: on this board the slider gives the maximum at the bottom, so top = 100
                if Sound:SetLevel(100 - 100 * val / SliderTop(val)) then
                    sliderSaveTimer = 1
                end
            end
            sliderLast = val
        end
        if sliderSaveTimer > 0 then
            sliderSaveTimer = sliderSaveTimer - cpu.DeltaTime
            if sliderSaveTimer <= 0 then
                Sound:Save(settingsMemory)
                if cartReady and player then
                    Utils:AddLogEntry(log, logIcons, 3, 0, Lang:F("Sound: %s%%", Sound.level))
                end
            end
        end
    end
    if buttonStart and buttonStart.ButtonDown then
        local level = Sound:CycleVolume()
        Sound:Save(settingsMemory)
        if cartReady and player then
            Utils:AddLogEntry(log, logIcons, 3, 0, Lang:F("Sound: %s%%", level))
        end
    end
    -- No effects when pressing buttons (Z, X, A, S, D, D-pad): the console already clicks.
    -- Only the important actions sound (crafting, equipping, buying, learning...).
    Sound:Update(cpu.DeltaTime, SelectMusic())
end

--------------------------------------------------------------------------------------
-- DRAW EQUIPPED SKILLS ON VIDEO4

local COST_BLUE = Color(77, 155, 230)   -- Resurrect 64 #4d9be6: enough mana
local COST_RED = Color(232, 59, 59)     -- Resurrect 64 #e83b3b: not enough

-- 3x5 digits right-aligned to the button's right edge (buttonX + 15), on its last 5 rows,
-- over a black box so they read on top of the icon corner
function DrawSkillCost(buttonX, cost, ok)
    local digits = tostring(cost or 0)
    local right = buttonX + 15
    local left = right - (#digits * 4 - 1) + 1
    video4:FillRect(vec2(left - 1, 10), vec2(right, 15), color.black)
    for i = 1, #digits do
        local n = tonumber(string.sub(digits, i, i))
        MgDraw.DrawDigit(n, left + (i - 1) * 4, 11, 1, ok and COST_BLUE or COST_RED, video4)
    end
end

function DrawEquippedSkills()
    -- Always clear video4 first
    video4:Clear(color.black)
    
    -- Draw equipped skills (slots 0 and 1)
    for slotIndex = 1, 2 do
        local skillId = player.selectedSkills[slotIndex]
        
        if skillId then
            -- Find skill data from BD.skills
            local skillData = nil
            for _, skill in ipairs(BD.skills) do
                if skill.id == skillId then
                    skillData = skill
                    break
                end
            end
            
            if skillData then
                -- Calculate X position: slot 1 = 4, slot 2 = 30
                local posX = slotIndex == 1 and 4 or 30
                local posY = 4
                
                -- Draw skill icon
                video4:DrawSprite(
                    vec2(posX, posY),
                    BD.sheets.skills,
                    skillData.spriteX, skillData.spriteY,
                    color.white, color.clear
                )

                -- Mana cost in the bottom right corner of the 16x16 button (not in equip
                -- mode, where the selector uses that corner)
                if skillData.type == "active" and not isEquipModeActive then
                    DrawSkillCost(posX - 4, skillData.manaCost, player.mana >= skillData.manaCost)
                end
            end
        end
    end
    
    -- Draw selector if in equip mode
    if isEquipModeActive then
        -- Calculate selector position (icon position - 2, -2)
        local posX = selectedEquipSlot == 1 and 2 or 28  -- 4-2=2, 30-2=28
        local posY = 2  -- 4-2=2
        
        -- Draw white selector (same as skill tree cursor)
        video4:DrawSprite(
            vec2(posX, posY),
            guiSelectors,
            0, 3,
            color.white, color.clear
        )
    end
end

--------------------------------------------------------------------------------------
-- GADGET LEDS: they show what can be done
-- Z blinks when the game waits for Z to go on (story, title, game over).
-- S and D light up if there are stat or skill points left to spend.
-- Led8/Led9 (the equipped skills): lit if that skill can be cast now (active and with mana).
local LED_ON = Color(249, 194, 43)     -- Resurrect 64 yellow
local LED_SKILL = Color(77, 155, 230)  -- Resurrect 64 blue

function UpdateLeds(waitingZ)
    local blink = math.floor(cpu.Time * 2) % 2 == 0

    buttonZ.LedColor = LED_ON
    buttonZ.LedState = waitingZ and blink

    buttonS.LedColor = LED_ON
    buttonS.LedState = (player.points or 0) > 0

    buttonD.LedColor = LED_ON
    buttonD.LedState = (player.skillPoints or 0) > 0

    -- M: lit with the map open; blinks if there are new places not looked at
    if buttonM then
        buttonM.LedColor = LED_ON
        buttonM.LedState = isMapOpen or (WorldMap.fresh and blink)
    end

    for slot = 1, 2 do
        local led = skillLeds[slot]
        if led then
            local id = player.selectedSkills and player.selectedSkills[slot]
            local data = id and Skill:GetSkillData(id)
            led.Color = LED_SKILL
            led.State = data ~= nil and data.type == "active" and player.mana >= (data.manaCost or 0)
        end
    end
end

--------------------------------------------------------------------------------------
-- WORLD MAP (Scripts/Core/WorldMap.lua; drawn by Utils:PrintMap)
-- M opens it on the deepest map where the player is. D-pad: from place to place.
-- Z enters the map of a place (town, underground), X goes back to the map above or closes, M closes.
-- Z on a visited place of the chapter (without zoom) travels to it, if you are waiting on a decision in a place with a hub.

function ToggleMap()
    if isMapOpen or not buttonM or not buttonM.ButtonDown or not WorldMap.data then return end
    if gameState.inCombat or IsAnyMenuOpen() or isSkillConfirmationOpen or isEquipModeActive then return end
    if WorldMap:Open(Chapters:GetPlace(player.chapter, gameState.currentEvent)) then
        isMapOpen = true
        mapJustOpened = true
    end
end

function CloseMap()
    WorldMap:Close()
    isMapOpen = false
    isJournalOpen = false
    isFishLogOpen = false
    video3:Clear(color.black)
end

function HandleMapScreen()
    local flags = gameState.flags or {}
    local place = Chapters:GetPlace(player.chapter, gameState.currentEvent)
    if mapJustOpened then
        mapJustOpened = false  -- the M that opened it does not close it
    elseif buttonM.ButtonDown then
        CloseMap()
        return
    elseif buttonA.ButtonDown then
        -- A: map -> quest journal -> fishing journal (if the cartridge has one) -> map
        if isFishLogOpen then
            isFishLogOpen = false
        elseif isJournalOpen then
            isJournalOpen = false
            if #FishLogUI:Pages() > 0 then
                isFishLogOpen = true
                fishLogPage = math.max(1, math.min(fishLogPage, #FishLogUI:Pages()))
            end
        else
            isJournalOpen = true
            journalIndex, journalScroll = 1, 0
        end
    elseif isFishLogOpen then
        if buttonX.ButtonDown then isFishLogOpen = false end
    elseif isJournalOpen then
        if buttonX.ButtonDown then
            isJournalOpen = false
        elseif buttonZ.ButtonDown then
            -- Z: see the quest's place on the map (the cursor jumps to it)
            local quests = Chapters:Quests(player, gameState)
            local q = quests[journalIndex]
            if q and q.place and WorldMap:Focus(q.place, flags) then
                isJournalOpen = false
                Sound:Play("map")
            end
        end
    elseif buttonX.ButtonDown then
        if not WorldMap:Back() then
            CloseMap()
            return
        end
    elseif buttonZ.ButtonDown then
        if not WorldMap:Enter(flags) then
            local hub, node, canGo = MapTravelTarget(flags, place)
            if hub and canGo then
                TravelTo(hub, node)
                return
            end
        end
    end
    if isFishLogOpen then
        FishLogUI:Draw(gameState, fishLogPage, Utils)
        video2:Clear(color.black)
        return
    end
    if isJournalOpen then
        local quests, openCount, doneCount = Chapters:Quests(player, gameState)
        journalIndex = math.max(1, math.min(journalIndex, #quests))
        Utils:PrintQuests(quests, journalIndex, journalScroll)
        Utils:PrintQuestsHint(quests[journalIndex], openCount, doneCount,
            #FishLogUI:Pages() > 0 and "Fish log" or nil)
        Utils:PrintQuestReward(quests[journalIndex])
        return
    end
    local hub, _, canGo = MapTravelTarget(flags, place)
    Utils:PrintMap(WorldMap, flags, place)
    Utils:PrintMapHint(WorldMap, flags, place, hub and (canGo and "go" or "no") or nil)
end

-- Journal: up/down change quest and scroll the visible rows
function MoveJournal(dy)
    if dy == 0 then return end
    local count = #Chapters:Quests(player, gameState)
    if dy < 0 then
        journalIndex = math.min(journalIndex + 1, math.max(count, 1))
    else
        journalIndex = math.max(journalIndex - 1, 1)
    end
    if journalIndex > journalScroll + Utils.QUEST_ROWS then
        journalScroll = journalIndex - Utils.QUEST_ROWS
    elseif journalIndex <= journalScroll then
        journalScroll = journalIndex - 1
    end
end

-- Fast travel: the cursor's node is a visited place of the current chapter with a hub (Chapters:HubOf).
-- Returns its hub event, the node and whether you can go now (from any decision in a place
-- with a hub). On arrival the place resumes where it was left (Chapters:TravelTarget).
function MapTravelTarget(flags, place)
    local view = WorldMap.view
    local map = view and WorldMap:GetMap(view.map)
    local node = map and map.nodes[view.cursor]
    if not node or node.zoom or node.id == place or not flags["map_" .. node.id] then return nil end
    local hub = Chapters:HubOf(player.chapter, node.id)
    if not hub or Chapters:IsClosed(player.chapter, node.id, gameState) then return nil end
    return hub, node, Chapters:AtHub(player.chapter, gameState.currentEvent, gameState)
end

-- Closes the map, drops the current decision and travels to the chosen place
function TravelTo(hub, node)
    CloseMap()
    gameState.waitingForDecision = false
    gameState.currentDecision = nil
    selectedDecisionIndex = 1
    Chapters:TravelTo(node.id, player, gameState, log, logIcons, Utils)
end

-- Menus that cover the whole main screen: with them neither the background nor the effects are drawn
function IsFullScreenMenuOpen()
    return isInventoryOpen or isPlayerSheetOpen or isFilteredInventoryOpen or isSubStatsOpen
        or isRecipesMenuOpen or isSkillTreeOpen or gameState.trader ~= nil or gameState.minigame ~= nil
end

-- update
function update()
    -- Sound: the situation's music, effect queue and volume (Start)
    bgTime = bgTime + cpu.DeltaTime   -- clock of the animated backgrounds (once per tick)
    UpdateSound()

    -- Language: the first time, its screen; after that, Select changes it
    if not UpdateLanguage() then
        return
    end

    -- Cartridge: without one (or on its title) nothing else runs
    if not UpdateCartridge() then
        return
    end

    -- Chapter cinematic: the game waits until it ends
    if UpdateChapterCard() then
        return
    end

    UpdatePlayerHitTimer()
    -- Skill effects: time always runs, even with a menu on top
    Utils:UpdateVfx(cpu.DeltaTime)

    -- Title screen (only when booting with a saved game)
    if isTitleOpen then
        HandleTitleScreen()
        LogController()
        UpdateLeds(true)
        return
    end

    -- Play clock (seconds): the traders restock every Trader.RESTOCK_SECONDS of play
    gameState.clock = (gameState.clock or 0) + cpu.DeltaTime

    -- Death outside combat (hunger, poison...). In combat CombatSystem:HandleDefeat handles it
    if not gameState.inCombat and player.health <= 0 then
        gameState.gameOver = true
    end

    -- Game over: only its screen, the log and Z for a new game (permadeath)
    if gameState.gameOver then
        HandleGameOver()
        LogController()
        UpdateLeds(true)
        return
    end

    -- Ending of the last chapter: its card and the credits, then the title
    if gameState.ending then
        HandleEnding()
        LogController()
        UpdateLeds(true)
        return
    end

    -- Minigame: while it lasts, only it, the log, video4 and the LEDs run
    if gameState.minigame then
        HandleMinigame()
        LogController()
        DrawEquippedSkills()
        UpdateLeds(gameState.minigame ~= nil and Minigame:WantsZ(gameState.minigame))
        return
    end

    -- World map: M opens it (outside combat and without menus) and, while open, stops everything else
    ToggleMap()
    if isMapOpen then
        HandleMapScreen()
        if not isJournalOpen and not isFishLogOpen then LogController() end  -- with the journal, video2 shows the reward
        DrawEquippedSkills()
        UpdateLeds(false)
        return
    end

    -- If a menu is open when the tick starts, Z and X belong to that menu: combat does not read them
    combatInputBlocked = IsAnyMenuOpen()

    -- Shop: before the story, so the Z that opened it (already read) buys nothing
    HandleTraderInput()

    -- Draw background ALWAYS on video1 (behind everything) - including combat
    if not IsFullScreenMenuOpen() then
        video1:Clear(color.black)
        DrawBackground()
        DrawNpcScene()
    end

    -- Chapter progression (PRIORITY - handle first)
    HandleChapterProgression()

    HandleButtonZ()
    HandleButtonX()

    TogglePlayerSheet()
    ToggleInventory()
    ToggleSkillTree()

    -- Skill tree handling
    if isSkillTreeOpen then
        HandleSkillTreeInput()
        HandleSkillConfirmation()
        HandleEquipModeInput()
        Utils:PrintSkillTree(player, selectedSkillId, skillTreeScrollOffset, isSkillConfirmationOpen)

        -- Draw confirmation window on top if open
        if isSkillConfirmationOpen then
            local learnData = Skill:GetSkillData(skillToLearn)
            Utils:PrintSkillConfirmation(video1, gameFont, guiExtraWindow, guiButtons, Skill:GetCost(learnData))
        end
    end

    -- Combat handling (draws on top of background)
    if gameState.inCombat and not isSkillTreeOpen then
        HandleCombatInput()
        UpdateCombatAnimation()

        -- If the turn ended the combat, enemies is already empty and nothing is drawn
        local targetIndex = gameState.selectingTarget and gameState.targetIndex or nil
        Utils:PrintCombatScreen(player, gameState.enemies, gameState.enemyAnimFrame, targetIndex, BD.sheets.enemies)

        -- video3: target choice or combat menu (not on top of another menu)
        if gameState.inCombat and not IsAnyMenuOpen() then
            if gameState.selectingTarget then
                Utils:PrintTargetSelection(gameState.enemies[gameState.targetIndex])
            elseif gameState.combatMenuActive then
                Utils:PrintDecisionOptions(gameState.combatOptions, gameState.selectedCombatOption)
            end
        end
    end

    -- Decision handling (render options)
    if gameState.waitingForDecision and gameState.currentDecision and not IsAnyMenuOpen() then
        Utils:PrintDecisionOptions(gameState.currentDecision.options, selectedDecisionIndex)
    end

    -- "Continue" hint on video3 while the game waits for Z to go on with the story
    if not IsAnyMenuOpen() then
        local waitingZ = gameState.waitingForInput and not gameState.waitingForDecision
            and not gameState.inCombat and not gameState.chapterComplete
        if waitingZ then
            Utils:PrintContinueHint()
            zHintShown = true
        elseif zHintShown then
            zHintShown = false
            if not gameState.waitingForDecision and not gameState.inCombat then
                video3:Clear(color.black)
            end
        end
    end

    -- Skill effects (over the combat, under the HUD), only without a full screen menu
    if not IsFullScreenMenuOpen() then
        Utils:DrawVfx()
    end

    -- Draw player constants FIRST (so inventory/playersheet draw on top)
    player:updateSubStats()
    if not isSkillTreeOpen then
        local hazardName, hazardDef, hazardSafe = Chapters:GetHazard(player, gameState.currentEvent)
        Utils:PrintPlayerConstants(player, hazardName and {icon = hazardDef.icon, protected = hazardSafe} or nil)
        if gameState.inCombat and not IsFullScreenMenuOpen() then
            Utils:PrintDodge(player)   -- an enemy just missed the player
        end
    end

    -- Render the right screen for the state (AFTER player constants)
    if gameState.trader then
        DrawTraderScreen()
    elseif isRecipesMenuOpen then
        Utils:PrintRecipes(player, nil, selectedItemForRecipes, selectedRecipeIndex, recipeScrollOffset, recipeItemIndex)
    elseif isFilteredInventoryOpen then
        -- Combat items: don't use filtered mode (no UNEQUIP option)
        if filteredInventoryFromCombat then
            Utils:PrintInventory(player, inventoryFilterType, inventoryFilterSubType,
                               selectedItemIndex, confirmedItemIndex, false, nil)
        else
            -- Player sheet equipment: use filtered mode with UNEQUIP
            Utils:PrintInventory(player, inventoryFilterType, inventoryFilterSubType,
                               selectedItemIndex, confirmedItemIndex, true, selectedEquipmentIndex)
        end
    elseif isInventoryOpen then
        Utils:PrintInventory(player, nil, nil, selectedItemIndex, confirmedItemIndex)
    elseif isSubStatsOpen then
        Utils:PrintSubStats(player)
    elseif isPlayerSheetOpen then
        Utils:PrintPlayerSheet(player, selectedEquipmentIndex, confirmedEquipmentIndex, selectedStatIndex, showSubStatsSelector)
    end

    -- Red border on taking damage (on top of everything on video1)
    if player.hitTimer and player.hitTimer > 0 then
        video1:DrawRect(vec2(0, 0), vec2(127, 63), Color(232, 59, 59))
    end

    LogController()

    -- Draw equipped skills on video4 (ALWAYS)
    DrawEquippedSkills()

    UpdateLeds(gameState.waitingForInput and not gameState.waitingForDecision
        and not gameState.inCombat and not gameState.chapterComplete and not IsAnyMenuOpen())
end
