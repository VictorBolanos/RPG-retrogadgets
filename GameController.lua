-- Imports
local Utils = require("/Scripts/UI/Utils.lua")
local Player = require("/Scripts/Core/Player.lua")
local Skill = require("/Scripts/Core/Skill.lua")
local Enemy = require("/Scripts/Core/Enemy.lua")
local Chapters = require("/Scripts/Core/Chapters.lua")
local CombatSystem = require("/Scripts/Core/CombatSystem.lua")
local BD = require("/Scripts/Data/BD.lua")
local Trader = require("/Scripts/Core/Trader.lua")
local Cartridge = require("/Scripts/Core/Cartridge.lua")
local Lang = require("/Scripts/Core/Lang.lua")
local WorldMap = require("/Scripts/Core/WorldMap.lua")
local Sound = require("/Scripts/Core/Sound.lua")
local Minigame = require("/Scripts/Core/Minigame.lua")
local MinigameUI = require("/Scripts/UI/MinigameUI.lua")

-- Instancias de clases
Utils = Utils:new()

-- DEBUG = true: equipo e items de prueba en Testing()
local DEBUG = false

-- Chip inits
local rom = gdt.ROM
local cpu = gdt.CPU0
local flashMemory = nil                -- partida: FlashMemory del cartucho cargado (Cartridge:Flash)
local settingsMemory = gdt.FlashMemory0  -- consola: idioma (Lang) y ajustes
local video1, video2, video3, video4 = gdt.VideoChip0, gdt.VideoChip1, gdt.VideoChip2, gdt.VideoChip3

-- Output
local skillLeds = {gdt.Led8, gdt.Led9}

-- Input
local volumeSlider = gdt.Slider0   -- volumen general (0-100)
local muteSwitch = gdt.Switch0     -- encendido: suena; apagado: mute
local screenButtonSkills = {gdt.ScreenButton0, gdt.ScreenButton1}
local buttonA, buttonS, buttonD, buttonZ, buttonX = gdt.LedButton5, gdt.LedButton2, gdt.LedButton11, gdt.LedButton0, gdt.LedButton1
local buttonLogUp, buttonLogDown = gdt.LedButton3, gdt.LedButton4
local dPad = gdt.DPad0
local buttonSelect, buttonStart = gdt.LedButton14, gdt.LedButton15
local buttonM = gdt.LedButton6  -- mapa del mundo (si la placa no lo tiene, no hay mapa)

-- Sprites
local gameFont = rom.User.SpriteSheets["Img/Fonts/gameFont.png"]
local gameFontAlter1 = rom.User.SpriteSheets["Img/Fonts/gameFontAlter1.png"]
local gameFontAlter1Shadow = rom.User.SpriteSheets["Img/Fonts/gameFontAlter1Shadow.png"]
-- Las hojas propias del cartucho (items, skills, enemigos, NPCs y fondos) estan en BD.sheets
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

-- Cartucho (ver la seccion CARTUCHOS, al final)
local cartReady = false        -- true: hay un cartucho con juego y ya paso su titulo; la entrada va al juego
local isCartTitleOpen = false  -- pantalla de titulo del cartucho ("Press a key to continue")
local cartTitleKeysHeld = true -- habia una tecla pulsada: hay que soltarla antes de aceptar otra

-- Idioma (ver la seccion IDIOMA, al final)
local chapterCard = nil         -- cinematica de capitulo en curso (StartChapterCard)
local langScreenOpen = nil     -- nil: aun sin decidir (primer tick); true: pantalla LANGUAGE / IDIOMA
local selectedLangIndex = 1
local settingsFrom = nil       -- ajustes de la consola abiertos: "console" (sin cartucho) o "title"; nil: cerrados
local settingsIndex = 1        -- fila seleccionada de los ajustes
local bootIntro = true         -- animacion de arranque (ajuste guardado en FlashMemory0 como data.intro)

-- Game state para capítulos y combate
local gameState = {
    currentEvent = 0,
    inCombat = false,
    enemies = {},             -- grupo de enemigos del combate actual (Enemy)
    targetIndex = 1,          -- enemigo apuntado (índice en enemies)
    selectingTarget = false,  -- true: la cruceta elige objetivo, Z confirma, X cancela
    pendingAction = nil,      -- acción que espera objetivo ({type="attack"} o {type="skill", skillId})
    playerTurn = true,
    waitingForInput = false,
    waitingForDecision = false,
    currentDecision = nil,
    nextEvent = nil,
    combatVictoryEvent = nil,
    combatDefeatEvent = nil,
    combatFleeEvent = nil,    -- evento al huir; nil = no se puede huir (jefes)
    chapterComplete = false,
    gameOver = false,
    enemyAnimFrame = 0,
    enemyAnimTimer = 0,
    combatMenuActive = false,
    combatOptions = {},
    selectedCombatOption = 1,
    minigame = nil,           -- minijuego abierto (Chapters:HandleMinigame): {game, npc, bet, casts, nextEvent, ...}
    trader = nil,             -- tienda abierta (Chapters:HandleShop): {npc, nextEvent, tab, index, onTabs, scroll, popup}
    npcGold = {},             -- oro actual de cada comerciante (BD.npcs), se guarda con la partida
    shops = {},               -- escaparate de cada comerciante (Trader:GetShop), se guarda
    clock = 0,                -- reloj de reposicion: +1 por decision, +15 al descansar; se guarda
    flags = {},               -- flags de historia (setFlag en Chapters), se guardan con la partida
    resume = {}               -- ultima decision de cada lugar del capitulo (Chapters:TravelTarget), se guarda
}

-- true durante el tick en que Z o X los ha usado un menú (o había uno abierto al empezar
-- el tick): ni el combate ni la historia (diálogos y decisiones) los vuelven a leer
local combatInputBlocked = false
local zHintShown = false  -- true si video3 muestra el aviso "Continue" (para limpiarlo al quitarlo)

-- Mapa del mundo (tecla M): tapa video1 y video3 y para el juego mientras esta abierto
local isMapOpen = false
local mapJustOpened = false  -- el tick en que se abre: ese M no lo cierra
-- Diario de misiones: pagina del mapa (A la abre y la cierra)
local isJournalOpen = false
local journalIndex, journalScroll = 1, 0

-- Pantalla de título
local isTitleOpen = false
local titleOptions = {}   -- Continue (si hay partida) / New game / Settings (Init las monta)
local selectedTitleIndex = 1

-- Skill tree locals
local isSkillTreeOpen = false
local selectedSkillId = nil
local skillTreeScrollOffset = 0
local selectedDecisionIndex = 1
local isSkillConfirmationOpen = false
local skillToLearn = nil
local skillConfirmationJustOpened = false  -- NEW: Flag to prevent same-frame confirmation
local isEquipModeActive = false  -- NEW: Modo cambio de skill equipada
local equipModeSkillId = nil  -- NEW: Skill a equipar
local selectedEquipSlot = 1  -- NEW: Slot seleccionado en video4 (1 o 2)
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
local recipeScrollOffset = 0  -- Nuevo: offset para el scroll de recetas
local recipeItemIndex = 1     -- hueco apuntado de la receta (izquierda/derecha)

---------------------------------------------------------------------------

-- debugies

-- Fondos animados: un fondo es una hoja (fijo, celda 0,0) o una lista de fotogramas {hoja, columna};
-- DrawBackgroundSprite pinta el fotograma que toca segun bgTime y sheets.backgroundFrameTime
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
    local held = gameState.heldBackground   -- fin de capitulo: el fondo del que acaba
    local phase = held and Chapters:GetCurrentPhase(held.chapter, held.event)
        or Chapters:GetCurrentPhase(player.chapter, gameState.currentEvent)
    
    if phase and phase.background then
        -- Fondos del cartucho (BD.sheets); si la fase pide uno que no existe, el de por defecto
        local bgs = BD.sheets.backgrounds
        local bgSprite = bgs[phase.background] or bgs[BD.sheets.defaultBackground]
        if bgSprite then
            DrawBackgroundSprite(bgSprite, color.white)
        end
    end
end

-- Crea el jugador inicial del cartucho cargado (siempre, con o sin DEBUG)
function CreatePlayer()
    player = Cartridge.manifest:NewPlayer(Player)
end

-- Solo con DEBUG: equipo e ítems de prueba del cartucho (CNMain:Testing) sobre el jugador ya creado
function Testing()
    Cartridge.manifest:Testing(player)
end

---------------------------------------------------------------------------

-- functions

function Init()
    -- Pantalla de título: Continue (con partida guardada), New game y Settings (ajustes de la consola)
    titleOptions = {}
    if HasSaveGame() then
        table.insert(titleOptions, {text = "Continue", action = "continue"})
    end
    table.insert(titleOptions, {text = "New game", action = "new"})
    table.insert(titleOptions, {text = "Settings", action = "settings"})
    isTitleOpen = true
    selectedTitleIndex = 1
end

function LogController()
    local totalLogHeight = Utils:CalculateTotalLogHeight(log)
    local maxScrollUp = totalLogHeight - 32

    -- Ajustar desplazamiento según el botón presionado
    if buttonLogDown.ButtonState and logScrollOffset > 0 then logScrollOffset = logScrollOffset - 1 end
    if buttonLogUp.ButtonState and logScrollOffset < maxScrollUp then logScrollOffset = logScrollOffset + 1 end

    -- Imprimir los logs con el desplazamiento actual
    Utils:PrintLogEntries(log, video2, vec2(0, 0), gameFont, logScrollOffset)
end

---------------------------------------------------------------------------------------
-- Handle buttons and toggle states

function ToggleInventory()
    -- Don't allow opening inventory during combat (it opens via combat menu only)
    if gameState.inCombat then return end

    -- Con la tienda abierta no se abren menús (la pestaña SELL ya enseña el inventario)
    if gameState.trader then return end
    
    -- Don't toggle inventory if filtered inventory is open (combat items menu)
    if isFilteredInventoryOpen then return end
    
    if buttonA.ButtonDown then
        -- Close other menus
        isPlayerSheetOpen = false
        isSkillTreeOpen = false
        
        -- **Abrir o cerrar el inventario normal**
        isInventoryOpen = not isInventoryOpen
        showSubStatsSelector = false -- **Cerrar el selector de subestadísticas**
        selectedStatIndex, selectedEquipmentIndex = nil, "lHand"

        -- **Resetear la posición de selección en inventario normal**
        if isInventoryOpen then
            selectedItemIndex = vec2(1, 1) -- **Siempre empezar en la primera posición**
            confirmedItemIndex = nil -- **Eliminar marcador de selección anterior**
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


function ShowRecipesMenu()
    if isRecipesMenuOpen then
        Utils:PrintRecipes(player, nil, selectedItemForRecipes)
    end
end

---------------------------------------------------------------------------------------
-- **Función para obtener el ítem confirmado**


local function GetConfirmedItem()
    if not confirmedItemIndex then return nil end
    
    
    local items = {}
    for name, qty in pairs(player.inventory) do
        local data = Utils:GetItemData(name)
        if data then 
            table.insert(items, {name = name, quantity = qty, data = data}) 
        end
    end
    
    -- Ordenar igual que en PrintInventory (32 = ancho de itemSprites en celdas)
    table.sort(items, function(a, b)
        local ka = a.data.spr[2] * 32 + a.data.spr[1]
        local kb = b.data.spr[2] * 32 + b.data.spr[1]
        if ka ~= kb then return ka < kb end
        return a.name < b.name
    end)

    -- confirmedItemIndex es absoluto (fila 1..5), no depende del scroll
    local index = (confirmedItemIndex.y - 1) * 5 + (confirmedItemIndex.x - 1) + 1

    return items[index]
end

-----------------------------------------------------------------------------------------------
-- **Función para manejar el botón Z**

function HandleButtonZ()
    if not buttonZ.ButtonDown then return end

    -- 1. Si el menú de opciones está abierto, manejar selección
    if isOptionMenuOpen then
        HandleOptionSelection()
        return
    end

    -- 2. Si estamos en el menú de recetas, ejecutar la receta seleccionada
    if isRecipesMenuOpen then
        -- Las recetas del menú (las mismas que pinta PrintRecipes)
        local filteredRecipes = Utils:FilterRecipes(player, selectedItemForRecipes)

        -- Ejecutar la receta seleccionada
        if filteredRecipes[selectedRecipeIndex] then
            local recipe = filteredRecipes[selectedRecipeIndex]
            local success, message = player:executeRecipe(recipe)
            if success then Sound:Play("craft") end
            if success then
                Utils:AddLogEntry(log, logIcons, 1, 0, Lang:F("Crafted: %s", Lang:T((recipe.name:gsub(" Recipe", "")))))
                -- Cerrar menú de recetas y volver al inventario
                isRecipesMenuOpen = false
                selectedItemForRecipes = nil
                selectedRecipeIndex = 1
                recipeScrollOffset = 0
                
                -- Abrir inventario y actualizar visualización
                isInventoryOpen = true
                selectedItemIndex = vec2(1, 1)
                confirmedItemIndex = nil
                Utils:PrintInventory(player, nil, nil, selectedItemIndex, nil)
            else
                -- Mostrar mensaje de error en el log
                Utils:AddLogEntry(log, logIcons, 0, 0, message)
                -- Si el error es por inventario lleno, volver al inventario
                if message:find("Inventory full") or message:find("inventory space") then
                    isRecipesMenuOpen = false
                    selectedItemForRecipes = nil
                    selectedRecipeIndex = 1
                    recipeScrollOffset = 0
                    
                    -- Abrir inventario y actualizar visualización
                    isInventoryOpen = true
                    selectedItemIndex = vec2(1, 1)
                    confirmedItemIndex = nil
                    Utils:PrintInventory(player, nil, nil, selectedItemIndex, nil)
                end
            end
        end
        return
    end

    -- 3. Si estamos en inventario y no hay ítem confirmado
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

    -- Resto de lógica original...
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


-- Funciones auxiliares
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
    
    -- Las manos aceptan cualquier arma (subType nil): una o dos manos
    local defaultEquipment = {
        lHand = {type = "weapon", subType = nil},
        head = {type = "armor", subType = "head"},
        rHand = {type = "weapon", subType = nil},
        accesory1 = {type = "armor", subType = "accesory"},
        body = {type = "armor", subType = "body"},
        accesory2 = {type = "armor", subType = "accesory"},
        feet = {type = "armor", subType = "feet"}
    }
    
    -- El filtro sale del slot, no del ítem equipado (si no, una mano con Knife no dejaría ver la Greatsword)
    inventoryFilterType = defaultEquipment[selectedEquipmentIndex].type
    inventoryFilterSubType = defaultEquipment[selectedEquipmentIndex].subType
    
    isFilteredInventoryOpen, isInventoryOpen = true, false
    isPlayerSheetOpen, selectedItemIndex = false, vec2(1, 1)
end

--------------------------------------------------------------------------------------
-- **Función para manejar el botón X**

function HandleButtonX()
    if buttonX.ButtonDown then
        if isRecipesMenuOpen then
            isRecipesMenuOpen = false
            selectedItemForRecipes = nil
            selectedRecipeIndex = 1
            recipeItemIndex = 1
            recipeScrollOffset = 0  -- Resetear el scroll al cerrar el menú
            
            -- Abrir inventario y actualizar visualización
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
            confirmedItemIndex = nil
        end
    end
end

--------------------------------------------------------------------------------------
-- Events

--------------------------------------------------------------------------------------
-- Skill tree: búsqueda de skills por columna (árbol) y fila

-- Devuelve la skill de la columna en esa fila. Si exact es false, la de la fila más cercana.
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

-- Devuelve la columna de árbol más cercana en la dirección dir (1 = derecha, -1 = izquierda)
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
-- **Función para manejar el evento del D-Pad**

function eventChannel1(sender, event)
    -- Ajustes de la consola (sin cartucho o desde el titulo)
    if settingsFrom then
        MoveSettings(event)
        return
    end
    -- Pantalla de idioma: arriba/abajo entre English y Castellano
    if langScreenOpen then
        if event.Y < 0 then
            selectedLangIndex = math.min(selectedLangIndex + 1, #Lang.codes)
        elseif event.Y > 0 then
            selectedLangIndex = math.max(selectedLangIndex - 1, 1)
        end
        return
    end
    if not cartReady then return end  -- sin cartucho o en su titulo: la cruceta no mueve nada
    if event.X == 0 and event.Y == 0 then return end  -- No hay movimiento

    -- Pantalla de título: arriba/abajo entre Continue y New game
    if isTitleOpen then
        if event.Y < 0 then
            selectedTitleIndex = math.min(selectedTitleIndex + 1, #titleOptions)
        elseif event.Y > 0 then
            selectedTitleIndex = math.max(selectedTitleIndex - 1, 1)
        end
        return
    end

    -- Mapa: la cruceta mueve el cursor de lugar en lugar (o la seleccion del diario)
    if isMapOpen then
        if isJournalOpen then
            MoveJournal(event.Y)
        else
            WorldMap:Move(gameState.flags or {}, event.X, event.Y)
        end
        return
    end

    -- Minijuego: la cruceta es suya (en las cartas, arriba = mayor y abajo = menor)
    if gameState.minigame then
        Minigame:DPad(gameState.minigame, event)
        return
    end

    -- Tienda: la cruceta solo mueve su cursor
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
            -- Abajo: siguiente fila del mismo árbol
            target = FindSkillAt(currentSkill.treeColumn, currentSkill.gridRow + 1, true)
        elseif event.Y > 0 then
            -- Arriba: fila anterior del mismo árbol
            target = FindSkillAt(currentSkill.treeColumn, currentSkill.gridRow - 1, true)
        elseif event.X ~= 0 then
            -- Izquierda/derecha: árbol vecino, en la fila más cercana
            local column = FindNeighbourTreeColumn(currentSkill.treeColumn, event.X > 0 and 1 or -1)
            if column then
                target = FindSkillAt(column, currentSkill.gridRow, false)
            end
        end

        if target then
            selectedSkillId = target.id
            -- Scroll para que la fila seleccionada quede visible (filas 0-4)
            if target.gridRow - skillTreeScrollOffset > 4 then
                skillTreeScrollOffset = target.gridRow - 4
            elseif target.gridRow - skillTreeScrollOffset < 0 then
                skillTreeScrollOffset = target.gridRow
            end
        end
        return
    end

    if isRecipesMenuOpen then
        -- Las recetas del menú (las mismas que pinta PrintRecipes)
        local filteredRecipes = Utils:FilterRecipes(player, selectedItemForRecipes)

        -- Calcular el máximo offset posible
        local maxVisibleRecipes = 3  -- 51 píxeles ÷ 15 píxeles por receta
        local maxScrollOffset = math.max(0, (#filteredRecipes - maxVisibleRecipes) * 15)

        -- Navegación en el menú de recetas: izquierda y derecha recorren los huecos de la
        -- receta (ingredientes, resultado y herramienta); arriba y abajo cambian de receta
        local current = filteredRecipes[selectedRecipeIndex]
        if event.X ~= 0 and current then
            local count = #Utils:RecipeSlots(current)
            recipeItemIndex = math.max(1, math.min(count, recipeItemIndex + (event.X > 0 and 1 or -1)))
        elseif event.Y < 0 then -- Abajo
            if selectedRecipeIndex < #filteredRecipes then
                selectedRecipeIndex = selectedRecipeIndex + 1
                -- Ajustar el scroll si la receta seleccionada está fuera de la vista
                if selectedRecipeIndex * 15 - recipeScrollOffset > 51 then
                    recipeScrollOffset = math.min(maxScrollOffset, (selectedRecipeIndex - maxVisibleRecipes) * 15)
                end
            end
        elseif event.Y > 0 then -- Arriba
            if selectedRecipeIndex > 1 then
                selectedRecipeIndex = selectedRecipeIndex - 1
                -- Ajustar el scroll si la receta seleccionada está fuera de la vista
                if selectedRecipeIndex * 15 - recipeScrollOffset < 2 then
                    recipeScrollOffset = math.max(0, (selectedRecipeIndex - 1) * 15)
                end
            end
        end
        -- La receta nueva puede tener menos huecos
        local shown = filteredRecipes[selectedRecipeIndex]
        if shown then
            recipeItemIndex = math.min(recipeItemIndex, #Utils:RecipeSlots(shown))
        end
        Utils:PrintRecipes(player, nil, selectedItemForRecipes, selectedRecipeIndex, recipeScrollOffset, recipeItemIndex)
        return
    elseif isOptionMenuOpen then
        if event.Y < 0 then -- Abajo
            selectedOptionIndex = math.min(selectedOptionIndex + 1, #currentOptions)
        elseif event.Y > 0 then -- Arriba
            selectedOptionIndex = math.max(selectedOptionIndex - 1, 1)
        end
        Utils:ShowOptions(video3, currentOptions, selectedOptionIndex)
        return
    elseif gameState.inCombat and gameState.selectingTarget and not IsAnyMenuOpen() then
        -- Elegir objetivo: izquierda/derecha (o arriba/abajo) saltan entre enemigos vivos
        if event.X > 0 or event.Y < 0 then
            MoveTarget(1)
        elseif event.X < 0 or event.Y > 0 then
            MoveTarget(-1)
        end
        return
    elseif gameState.waitingForDecision and gameState.currentDecision and not IsAdventureInputBlocked() then
        -- Handle decision navigation (only if no menus open)
        local options = gameState.currentDecision.options
        if event.Y < 0 then -- Abajo
            selectedDecisionIndex = math.min(selectedDecisionIndex + 1, #options)
        elseif event.Y > 0 then -- Arriba
            selectedDecisionIndex = math.max(selectedDecisionIndex - 1, 1)
        end
        return
    elseif gameState.combatMenuActive and not IsAnyMenuOpen() then
        -- Handle combat menu navigation (only if no menus open)
        if event.Y < 0 then -- Abajo
            gameState.selectedCombatOption = math.min(gameState.selectedCombatOption + 1, #gameState.combatOptions)
        elseif event.Y > 0 then -- Arriba
            gameState.selectedCombatOption = math.max(gameState.selectedCombatOption - 1, 1)
        end
        return
    end

    -- Configuración inicial
    local maxCols = 5
    local totalItems = countInventoryItems()
    local maxAccessibleRow = math.min(4, math.ceil(totalItems / maxCols))

    -- Navegación principal
    if isPlayerSheetOpen and not isFilteredInventoryOpen then
        handlePlayerSheetNavigation(event)
    elseif isInventoryOpen or isFilteredInventoryOpen then
        handleInventoryNavigation(event, totalItems, maxAccessibleRow, maxCols)
    end
end

-- Funciones auxiliares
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

    -- Manejo de selector de stats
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

    -- Navegación entre stats
    if selectedStatIndex then
        navigateStats(event, statList)
        return
    end

    -- Navegación entre equipamiento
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

    -- Movimiento horizontal
    if event.X ~= 0 then
        handleHorizontalMovement(event, rowMap, currentRow, currentCol)
        return
    end

    -- Movimiento vertical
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
    
    -- Convertir posición actual a índice absoluto (1-20)
    local currentAbsolutePos = (newY - 1) * maxCols + newX
    
    -- Calcular nueva posición absoluta basada en el movimiento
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
    
    -- Validar que la nueva posición absoluta está dentro de los límites
    if newAbsolutePos >= 1 and newAbsolutePos <= totalItems then
        -- Convertir posición absoluta de vuelta a coordenadas (x,y)
        newY = math.ceil(newAbsolutePos / maxCols)
        newX = ((newAbsolutePos - 1) % maxCols) + 1
        
        -- Actualizar la posición del cursor
        selectedItemIndex = vec2(newX, newY)
    end
end

--------------------------------------------------------------------------------------
-- Options system

local function ResetSelection()
    isOptionMenuOpen = false
    confirmedItemIndex = nil
    selectedItemIndex = vec2(1, 1)  -- Resetear a posición inicial
    video3:Clear(color.black)
    
    -- Redibujar inventario si está abierto
    if isInventoryOpen then
        Utils:PrintInventory(player, nil, nil, selectedItemIndex, nil)
    end
end

local function GetAppropriateSlot(itemData)
    if not itemData then return "lHand" end  -- Seguridad
    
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
    return "lHand" -- Slot por defecto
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
        
        -- Desequipar primero si ya hay algo en ese slot
        if player.equipment[slot] then
            player:unequipItem(slot)  -- Esto automáticamente lo devuelve al inventario
        end
        
        -- Equipar el nuevo item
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
        recipeScrollOffset = 0  -- Resetear el scroll al abrir el menú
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
            selectedSkillId = BD.skills[1] and BD.skills[1].id  -- primera skill de la BD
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
            -- Las pasivas no se equipan (solo las activas van a los slots de video4)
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
            -- (puntos, nivel y skill previa). Si falta algo, se explica en el log.
            local canLearn, reason, missing = Skill:CanLearnSkill(player, selectedSkillId)
            if not canLearn then
                local skillName = Lang:T(skillData.name)
                local msg = Lang:F("You can't learn %s yet.", skillName)
                if reason == "Insufficient level" then
                    msg = Lang:F("%s requires level %s.", skillName, skillData.requiredLevel)
                elseif reason == "Missing prerequisite" then
                    -- missing es la skill previa más cercana a la raíz del árbol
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
        -- LearnSkill comprueba requisitos, resta el punto y aplica el statBonus de las pasivas
        local learned = Skill:LearnSkill(player, skillToLearn)
        if learned then Sound:Play("upgrade") end

        -- Auto-equip (solo activas) en el primer slot libre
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

-- true si hay algún menú abierto encima del combate (inventario, ficha, opciones...)
function IsAnyMenuOpen()
    return isInventoryOpen or isFilteredInventoryOpen or isPlayerSheetOpen or isSubStatsOpen
        or isOptionMenuOpen or isRecipesMenuOpen or isSkillTreeOpen or gameState.trader ~= nil
        or gameState.minigame ~= nil
end

-- true si Z, X y la cruceta son de un menú: la historia (seguir diálogos, elegir decisiones)
-- no los lee. Incluye el tick en que se cierra un menú (combatInputBlocked).
function IsAdventureInputBlocked()
    return chapterCard ~= nil or combatInputBlocked or IsAnyMenuOpen() or confirmedItemIndex ~= nil
        or selectedStatIndex ~= nil or isSkillConfirmationOpen or isEquipModeActive
end

function HandleCombatInput()
    if not gameState.inCombat or not gameState.playerTurn then
        return
    end

    -- Con un menú abierto (o si ese Z ya lo usó un menú en este tick) el combate no lee botones
    if IsAnyMenuOpen() or combatInputBlocked then
        return
    end

    -- Selección de objetivo: la cruceta cambia targetIndex (eventChannel1), Z confirma, X cancela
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
            -- Volver al menú de combate sin gastar el turno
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

    -- Rehacer las opciones cada tick: si se aprende o equipa una skill a mitad de combate, sale ya
    gameState.combatOptions = BuildCombatOptions()
    if gameState.selectedCombatOption > #gameState.combatOptions then
        gameState.selectedCombatOption = #gameState.combatOptions
    end

    -- ScreenButton0/1: atajo para lanzar la skill equipada en ese slot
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

-- Índice del siguiente enemigo vivo desde 'from' en la dirección dir (1 o -1), dando la vuelta.
-- Si 'from' está vivo y dir es 1, puede devolver el propio 'from' (se usa para corregir el objetivo).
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

-- Cambia de objetivo con la cruceta (salta los muertos)
function MoveTarget(dir)
    local n = #gameState.enemies
    if n == 0 then return end
    local start = gameState.targetIndex + dir
    if start < 1 then start = n elseif start > n then start = 1 end
    gameState.targetIndex = FindAliveTargetIndex(start, dir)
end

-- Acción de un solo objetivo: con un enemigo vivo se lanza ya; con más, se elige con la cruceta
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

-- Ejecuta el turno con la acción ya completa y cierra el menú
function RunCombatAction(action)
    gameState.combatMenuActive = false
    video3:Clear(color.black)
    CombatSystem:ExecuteTurn(player, gameState.enemies, action, gameState, log, logIcons, Utils)
end

-- Opciones del menú de combate: Attack, las skills activas equipadas, Defend, Use Item y,
-- si el combate tiene onFlee (no en jefes), Flee con su probabilidad
function BuildCombatOptions()
    local options = {{text = "Attack", action = "attack"}}
    for slot = 1, 2 do
        local skillData = player.selectedSkills[slot] and Skill:GetSkillData(player.selectedSkills[slot])
        if skillData and skillData.type == "active" then
            table.insert(options, {text = skillData.name, action = "skill", skillId = skillData.id})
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

-- Lanza una skill como acción del turno. Sin mana suficiente no se gasta el turno.
-- Las de objetivo único piden objetivo; las de área ("all") y las de "self" se lanzan ya.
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

    -- Animate enemy sprite (alternate every 0.5s, con el tiempo real del tick)
    gameState.enemyAnimTimer = gameState.enemyAnimTimer + dt
    if gameState.enemyAnimTimer >= 0.5 then
        gameState.enemyAnimFrame = (gameState.enemyAnimFrame + 1) % 2
        gameState.enemyAnimTimer = 0
    end

    -- Destellos de golpe y números flotantes de cada enemigo
    for _, e in ipairs(gameState.enemies) do
        if e.hitTimer > 0 then e.hitTimer = math.max(0, e.hitTimer - dt) end
        if e.popup then
            e.popup.timer = e.popup.timer - dt
            if e.popup.timer <= 0 then e.popup = nil end
        end
    end
end

-- El destello del jugador (borde rojo) corre también fuera de combate (veneno, trampas...)
function UpdatePlayerHitTimer()
    if player.hitTimer and player.hitTimer > 0 then
        player.hitTimer = math.max(0, player.hitTimer - cpu.DeltaTime)
    end
end

--------------------------------------------------------------------------------------
-- CHAPTER SYSTEM

function HandleChapterProgression()
    -- Don't handle if chapter is complete
    if gameState.chapterComplete then
        return
    end
    
    -- Con cualquier menú abierto (inventario, ficha, sub-stats, recetas, skills, tienda...)
    -- Z es de ese menú: no avanza la historia ni elige decisiones
    if IsAdventureInputBlocked() then
        return
    end
    
    -- Continuar después de diálogo con buttonZ
    if gameState.waitingForInput and buttonZ.ButtonDown then
        gameState.waitingForInput = false
        local nextEv = gameState.nextEvent  -- Save before clearing
        gameState.nextEvent = nil  -- Clear to prevent re-execution
        local cardFor = gameState.chapterCardFor
        gameState.chapterCardFor = nil
        gameState.heldBackground = nil
        if nextEv and cardFor then
            -- Capitulo nuevo: primero su tarjeta de titulo, luego el evento de entrada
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
    
    -- Confirmar decisión con buttonZ
    if buttonZ.ButtonDown then
        local selectedOption = options[selectedDecisionIndex]
        if not selectedOption then return end

        local chosenIndex = selectedDecisionIndex
        gameState.waitingForDecision = false
        gameState.currentDecision = nil
        selectedDecisionIndex = 1
        video3:Clear(color.black)

        -- Forja: mejora el item y vuelve a abrir la misma forja (sin el tick de evento),
        -- con el cursor donde estaba
        if selectedOption.forge then
            Chapters:Forge(selectedOption, player, gameState, log, logIcons, Utils)
            Chapters:HandleForge(selectedOption.forgeEvent, player, gameState, log, logIcons, Utils, true)
            local count = gameState.currentDecision and #gameState.currentDecision.options or 1
            selectedDecisionIndex = math.max(1, math.min(chosenIndex, count))
            return
        end

        -- Exploracion libre: "Travel" abre la lista de lugares contiguos y cada uno viaja alli
        if selectedOption.travel then
            Chapters:HandleTravelMenu(selectedOption.travel, player, gameState, log, logIcons, Utils)
            return
        end
        if selectedOption.travelTo then
            Chapters:TravelTo(selectedOption.travelTo, player, gameState, log, logIcons, Utils)
            return
        end

        -- Ejecutar siguiente evento
        if selectedOption.nextEvent then
            Chapters:ExecuteEvent(selectedOption.nextEvent, player, gameState, log, logIcons, Utils)
        end
    end
end

--------------------------------------------------------------------------------------
-- NPCs Y TIENDA (lógica en Trader.lua, pintado en Utils:PrintNpcScene / PrintTraderScreen)
-- Rejilla de la tienda: 5 columnas x 3 filas visibles; state.index va desde 1.

local TRADER_COLS, TRADER_ROWS = Trader.COLS, Trader.VISIBLE_ROWS

-- Frame de animación de los NPC (2 frames, cambia cada 0,5 s)
function NpcFrame()
    return math.floor(cpu.Time * 2) % 2
end

-- Pinta el NPC del evento actual (event.npc) encima del fondo, fuera de combate y de la tienda
function DrawNpcScene()
    if gameState.inCombat or gameState.trader then return end
    local event = Chapters:GetEvent(player.chapter, gameState.currentEvent)
    local npc = event and Trader:GetNpc(event.npc)
    if npc then
        Utils:PrintNpcScene(npc, Trader:GetGold(gameState, event.npc), player.gold, NpcFrame())
    end
end

-- Mantiene el índice dentro de la lista y la fila seleccionada a la vista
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

-- Cruceta en la tienda. Arriba desde la primera fila sube a las pestañas; en ellas,
-- izquierda/derecha cambian BUY/SELL y abajo vuelve a la rejilla.
function HandleTraderDPad(event)
    local state = gameState.trader
    if state.onTabs then
        if event.X ~= 0 then
            local tab = event.X > 0 and "sell" or "buy"
            if tab ~= state.tab then
                state.tab, state.index, state.scroll = tab, 1, 0
            end
        elseif event.Y < 0 then
            state.onTabs = false
        end
        return
    end

    local count = #Trader:GetList(player, state.npc, state.tab, gameState)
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
            state.index = count  -- última fila incompleta: al último ítem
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

-- Minijuego (pesca o cartas): corre solo, a pantalla completa, hasta que Minigame:Update
-- devuelve true. Entonces se cierra y sigue la historia (nextEvent del evento minigame).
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
        combatInputBlocked = true  -- ese Z/X ya es del minijuego
        video1:Clear(color.black)
        video3:Clear(color.black)
        if state.nextEvent then
            Chapters:ExecuteEvent(state.nextEvent, player, gameState, log, logIcons, Utils)
        end
        return
    end
    MinigameUI:Draw(state, Utils, player)
end

-- Cierra la tienda y sigue la historia (nextEvent del evento shop)
function CloseTrader()
    local state = gameState.trader
    gameState.trader = nil
    combatInputBlocked = true  -- ese X/Z ya es de la tienda
    video3:Clear(color.black)
    if state and state.nextEvent then
        Chapters:ExecuteEvent(state.nextEvent, player, gameState, log, logIcons, Utils)
    end
end

-- Z compra o vende una unidad (en las pestañas, baja a la rejilla); X sale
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

    if not buttonZ.ButtonDown then return end
    if state.onTabs then
        state.onTabs = false
        return
    end

    local list = Trader:GetList(player, state.npc, state.tab, gameState)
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
        -- +N verde al vender, -N rojo al comprar (en el pie, 1,2 s)
        state.popup = {amount = state.tab == "sell" and entry.price or -entry.price, timer = 1.2}
        ClampTraderSelection(state, #Trader:GetList(player, state.npc, state.tab, gameState))
    elseif msg then
        Utils:AddLogEntry(log, logIcons, 0, 0, msg)
    end
end

function DrawTraderScreen()
    local state = gameState.trader
    local npc = Trader:GetNpc(state.npc)
    if not npc then return end
    local list = Trader:GetList(player, state.npc, state.tab, gameState)
    ClampTraderSelection(state, #list)
    Utils:PrintTraderScreen(player, state, npc, Trader:GetGold(gameState, state.npc), list, NpcFrame())
    Utils:PrintTraderHint(state)
end

--------------------------------------------------------------------------------------
-- GAME OVER

-- MUERTE PERMANENTE: al morir se borra la partida guardada en el mismo tick en que sale el
-- game over (antes de que se pueda sacar el cartucho). No hay Continue ni reintento:
-- Z solo empieza una partida nueva.
function SealDeath()
    gameState.deathSealed = true
    if flashMemory then
        -- Una tabla sin "version" no vale como partida (ReadSaveData la rechaza)
        pcall(function() return flashMemory:Save({ dead = 1 }) end)
    end
end

-- Pinta la pantalla de game over. Z empieza de cero.
function HandleGameOver()
    if not gameState.deathSealed then SealDeath() end

    video1:Clear(color.black)
    -- Centrados con la longitud ya traducida (4 px por caracter)
    local title = Lang:T("GAME OVER")
    local note = Lang:T("Permadeath: no retries")
    local hint = Lang:T("Press Z for a new game")
    Utils:Tprint(video1, vec2(64 - #title * 2, 18), gameFontAlter1, nil, nil, nil, title)
    Utils:Tprint(video1, vec2(64 - #note * 2, 32), gameFont, nil, nil, nil, note)
    Utils:Tprint(video1, vec2(64 - #hint * 2, 42), gameFont, nil, nil, nil, hint)
    video3:Clear(color.black)

    if buttonZ.ButtonDown then
        ResetGame()
    end
end

-- Deja el estado de capítulo, combate, menús y log como al arrancar
function ResetState()
    chapterCard = nil
    -- Sonido: sin efectos pendientes y la musica de cada lugar desde el principio
    Sound:ClearQueue()
    Sound:ResetMusic()

    -- Estado de capítulo y combate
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
    gameState.combatMenuActive = false
    gameState.combatOptions = {}
    gameState.selectedCombatOption = 1
    gameState.trader = nil
    gameState.minigame = nil
    gameState.npcGold = {}
    gameState.shops = {}
    gameState.clock = 0
    gameState.flags = {}
    gameState.resume = {}
    gameState.hazard, gameState.hazardTicks = nil, 0  -- peligro de la zona (Chapters:ApplyHazard)

    -- Menús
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

    -- Efectos de skill a medias
    Utils:ClearVfx()

    -- Mapa cerrado y sin aviso de "nuevo"
    isMapOpen = false
    isJournalOpen = false
    WorldMap:Close()
    WorldMap.fresh = false

    video3:Clear(color.black)
end

-- Partida nueva: jugador nuevo y capítulo 0
function ResetGame()
    ResetState()
    CreatePlayer()
    if DEBUG then
        Testing()
    end
    StartChapter0()
end

function StartChapter0()
    -- Primer evento del cartucho (el capítulo inicial ya lo pone CreatePlayer)
    local startEvent = Cartridge.manifest.startEvent or 0
    gameState.currentEvent = startEvent
    Utils:AddLogEntry(log, logIcons, 0, 0, "Permadeath: death is final.")
    StartChapterCard(player.chapter, function()
        Chapters:ExecuteEvent(startEvent, player, gameState, log, logIcons, Utils)
    end)
end

--------------------------------------------------------------------------------------
-- CINEMATICA DE CAPITULO (tarjeta de titulo)
-- Al empezar un capitulo (partida nueva o tras chapter_end) el juego se para ~4,3 s en
-- video1: el fondo de su primera fase, en penumbra y con barras de cine que se abren; las
-- lineas del filete se extienden desde el centro, sale "CAPITULO N" y el nombre se escribe
-- letra a letra con un destello al acabar. Z lo acorta (a partir de 1,2 s). Cuando acaba,
-- ejecuta el evento de entrada (onDone). No guarda nada: es solo presentacion.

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
    }
    Sound:Play("discover")
    video2:Clear(color.black)
    video3:Clear(color.black)
end

local function CardCentered(y, text, col)
    Utils:Tprint(video1, vec2(64 - #text * 2, y), gameFont, nil, nil, nil, text, col, 32)
end

-- true mientras la tarjeta esta en pantalla (el juego espera)
function UpdateChapterCard()
    local c = chapterCard
    if not c then return false end
    c.t = c.t + cpu.DeltaTime
    local t = c.t

    if (t > CARD_SKIP and t < CARD_TOTAL - 0.5 and buttonZ.ButtonDown) then
        c.t = CARD_TOTAL - 0.5
        t = c.t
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
    -- Fondo en penumbra (el de la primera fase del capitulo)
    local bgs = BD.sheets.backgrounds
    local bg = bgs and (bgs[c.bg] or bgs[BD.sheets.defaultBackground])
    if bg then
        local d = math.floor(70 * fade)
        DrawBackgroundSprite(bg, Color(d, d, d + 8))
    end

    -- Barras de cine: se abren al principio y se vuelven a cerrar al final
    local bar = 14
    if t < 0.8 then bar = 32 - math.floor(18 * (t / 0.8)) end
    if t > CARD_TOTAL - 0.5 then bar = 14 + math.floor(18 * (1 - fade)) end
    video1:FillRect(vec2(0, 0), vec2(127, bar - 1), color.black)
    video1:FillRect(vec2(0, 64 - bar), vec2(127, 63), color.black)
    local lineC = Color(math.floor(249 * fade), math.floor(194 * fade), math.floor(43 * fade))
    video1:DrawLine(vec2(0, bar), vec2(127, bar), lineC)
    video1:DrawLine(vec2(0, 63 - bar), vec2(127, 63 - bar), lineC)

    -- "CAPITULO N", con filetes que se abren desde el centro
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

    -- El nombre, letra a letra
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
            -- Destello que recorre el nombre
            if t < doneAt + 0.6 then
                local gx = math.floor(64 - math.floor(w / 2) + w * ((t - doneAt) / 0.6))
                video1:DrawLine(vec2(gx + 2, 31), vec2(gx - 2, 39), color.white)
            end
        end
    end
    return true
end

--------------------------------------------------------------------------------------
-- GUARDADO EN FLASHMEMORY
-- Se guarda al llegar a cada decisión (gameState.onDecisionReached, lo llama Chapters).
-- Solo datos planos: el jugador se reconstruye con Player:new al cargar.

local SAVE_VERSION = 1
local SKILL_SLOT_EMPTY = 0   -- FlashMemory no guarda huecos nil en una lista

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
        clock = gameState.clock or 0,
        flags = {},
        forge = {},
        resume = {},
    }
    for slot, itemName in pairs(p.equipment) do data.equipment[slot] = itemName end
    for itemName, qty in pairs(p.inventory) do data.inventory[itemName] = qty end
    for name, turns in pairs(p.buffs) do data.buffs[name] = turns end
    for name, turns in pairs(p.debuffs) do data.debuffs[name] = turns end
    for id, gold in pairs(gameState.npcGold or {}) do data.npcGold[id] = gold end
    for id, shop in pairs(gameState.shops or {}) do
        local items = {}
        for name, qty in pairs(shop.items or {}) do items[name] = qty end
        data.shops[id] = {at = shop.at or 0, ch = shop.ch or 0, items = items}
    end
    for itemName, level in pairs(p.forge or {}) do data.forge[itemName] = level end
    for place, eventId in pairs(gameState.resume or {}) do data.resume[place] = eventId end
    -- Flags como 1 (solo los puestos)
    for name, on in pairs(gameState.flags or {}) do
        if on then data.flags[name] = 1 end
    end

    local ok, saved = pcall(function() return flashMemory:Save(data) end)
    return ok and saved ~= false
end

-- Devuelve la tabla guardada si es válida, o nil
function ReadSaveData()
    local ok, data = pcall(function() return flashMemory:Load() end)
    if not ok or type(data) ~= "table" or data.version ~= SAVE_VERSION then
        return nil
    end
    return data
end

function HasSaveGame()
    return ReadSaveData() ~= nil
end

-- Reconstruye el jugador desde el guardado. Devuelve el evento donde se guardó, o nil.
-- Nombres de ítems corregidos (erratas): los da el cartucho (CNMain.itemRenames).
-- Las recetas se llaman "<ítem> Recipe", así que se traducen con el mismo mapa.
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

    -- Niveles de forja antes del equipo, para que equipItem sume su bonus
    -- (los guardados sin forge empiezan sin ninguno)
    for itemName, level in pairs(data.forge or {}) do
        level = tonumber(level)
        if level and level > 0 then player.forge[RenamedItem(itemName)] = math.min(3, math.floor(level)) end
    end

    -- Equipo primero (con el inventario vacío siempre cabe): equipItem lo saca del inventario
    for slot, itemName in pairs(data.equipment or {}) do
        itemName = RenamedItem(itemName)
        player:addItemToInventory(itemName, 1)
        player:equipItem(itemName, slot)
    end
    for itemName, qty in pairs(data.inventory or {}) do
        player:addItemToInventory(RenamedItem(itemName), tonumber(qty) or 1)
    end

    -- Skills: se añaden por orden de árbol (raíz primero) y solo si su cadena de skills
    -- previas está completa. Una skill guardada sin sus previas (guardado viejo o de una
    -- versión con otros requisitos) se descarta y devuelve sus puntos.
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

    -- Recetas conocidas (además de las que ya descubrió el inventario)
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

    -- Oro de los comerciantes (los guardados sin npcGold usan el inicial de BD.npcs)
    gameState.npcGold = {}
    for id, gold in pairs(data.npcGold or {}) do
        if BD.npcs[id] and tonumber(gold) then gameState.npcGold[id] = tonumber(gold) end
    end

    -- Escaparates y reloj de reposicion (los guardados sin ellos reponen al abrir la tienda)
    gameState.clock = tonumber(data.clock) or 0
    gameState.shops = {}
    for id, shop in pairs(data.shops or {}) do
        if BD.npcs[id] and type(shop) == "table" then
            local items = {}
            for name, qty in pairs(shop.items or {}) do
                if tonumber(qty) then items[name] = tonumber(qty) end
            end
            gameState.shops[id] = {at = tonumber(shop.at) or 0, ch = tonumber(shop.ch) or 0, items = items}
        end
    end

    -- Flags de historia (los guardados sin flags empiezan sin ninguno)
    gameState.flags = {}
    for name, on in pairs(data.flags or {}) do
        if on then gameState.flags[name] = true end
    end

    -- Ultima decision de cada lugar del capitulo (Chapters:TravelTarget); los guardados sin
    -- resume entran por el hub de cada lugar
    gameState.resume = {}
    for place, eventId in pairs(data.resume or {}) do
        if tonumber(eventId) then gameState.resume[place] = tonumber(eventId) end
    end

    -- Los máximos guardados ya incluyen el MAXHEALTH/MAXMANA del equipo, que equipItem
    -- acaba de volver a sumar: mandan los guardados
    player.maxHealth = data.maxHealth
    player.maxMana = data.maxMana
    player.health = math.min(data.health, player.maxHealth)
    player.mana = math.min(data.mana, player.maxMana)
    player:updateSubStats()

    return tonumber(data.event) or 0
end

-- Carga el guardado y repite la decisión donde se guardó
function ContinueGame()
    ResetState()
    local eventId = LoadGame()
    if not eventId then
        ResetGame()
        return
    end
    Utils:AddLogEntry(log, logIcons, 3, 0, "Game loaded.")
    -- Partidas de antes del mapa: marca como visitados los lugares ya recorridos
    Chapters:RestoreMap(gameState, player.chapter, eventId)
    Chapters:ExecuteEvent(eventId, player, gameState, log, logIcons, Utils)
end

-- Autoguardado al llegar a una decisión
gameState.onDecisionReached = function()
    if SaveGame() then
        Utils:AddLogEntry(log, logIcons, 1, 0, "Game saved.")
    else
        Utils:AddLogEntry(log, logIcons, 0, 0, "Save failed: cartridge memory full?")
    end
end

--------------------------------------------------------------------------------------
-- PANTALLA DE TÍTULO (solo si hay partida guardada): Continue / New game en video3

function HandleTitleScreen()
    if settingsFrom then
        HandleSettingsScreen()
        return
    end
    video1:Clear(color.black)
    DrawBackground()
    if titleOptions[1] and titleOptions[1].action == "continue" then
        local found = Lang:T("Saved game found")
        Utils:Tprint(video1, vec2(64 - #found * 2, 22), gameFontAlter1, nil, nil, nil, found)
    end
    Utils:PrintDecisionOptions(titleOptions, selectedTitleIndex)

    if buttonZ.ButtonDown then
        local action = titleOptions[selectedTitleIndex].action
        if action == "settings" then
            OpenSettings("title")
            return
        end
        isTitleOpen = false
        video3:Clear(color.black)
        if action == "continue" then
            ContinueGame()
        else
            ResetGame()
        end
    end
end

--------------------------------------------------------------------------------------
--------------------------------------------------------------------------------------

--------------------------------------------------------------------------------------
-- CARTUCHOS (Scripts/Core/Cartridge.lua)
-- Sin cartucho: "Insert a cartridge" y el juego parado. Al meter uno con juego se carga su
-- contenido, se enciende su LED y sale su título ("Press a key to continue"); después, el
-- título de siempre (Continue / New game) o la partida nueva. Al sacarlo se olvida: al
-- volver a meterlo (el mismo u otro) arranca de cero, desde su título.

local function Blink()
    return math.floor(cpu.Time * 2) % 2 == 0
end

-- Apaga los LEDs del juego (Z, S, D y skills) mientras no hay partida en marcha
local function GameLedsOff()
    buttonZ.LedState = false
    buttonS.LedState = false
    buttonD.LedState = false
    if buttonM then buttonM.LedState = false end
    for _, led in ipairs(skillLeds) do
        if led then led.State = false end
    end
end

-- Pantalla de la consola sin partida: logo, aviso fijo y una pista que parpadea en video1,
-- el aviso corto en video3, y el log (video2) y las skills (video4) en negro
local consoleLogo = rom.User.SpriteSheets["Img/Stickers/ConsoleSticker.png"]  -- logo VOLTEX RPG SYSTEM, celda de 102x12
local MSG_COLOR = Color(249, 194, 43)    -- amarillo de Resurrect 64
local HINT_COLOR = Color(155, 171, 178)  -- gris de Resurrect 64
local FRAME_COLOR = Color(62, 53, 70)    -- gris oscuro de Resurrect 64

local function CenterX(text)
    return 64 - #text * 2
end

-- Parte un texto corto de video3 en sus dos lineas ("No\ncartridge"), ya traducido
local function ShortLines(key)
    return Lang:T(key):match("^([^\n]*)\n?(.*)$")
end

-- text y hint: claves en ingles; short: aviso de video3 en dos lineas separadas por "\n";
-- settings: anade "Z: Settings" en video3 (sin cartucho)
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

-- Si la FlashMemory del cartucho no tiene partida, copia la que había en la consola
-- (antes de los cartuchos la partida iba en FlashMemory0)
local function MigrateLegacySave()
    if ReadSaveData() then return end
    -- Una memoria con algo escrito (p. ej. la marca de muerte permanente) no se pisa con
    -- la partida vieja: solo se migra si el cartucho esta de verdad vacio
    local okCur, current = pcall(function() return flashMemory and flashMemory:Load() end)
    if okCur and type(current) == "table" and next(current) ~= nil then return end
    local legacy = Cartridge:LegacyFlash()
    if not legacy or not flashMemory then return end
    local ok, data = pcall(function() return legacy:Load() end)
    if ok and type(data) == "table" and data.version == SAVE_VERSION then
        pcall(function() return flashMemory:Save(data) end)
    end
end

-- Carga el cartucho y prepara su pantalla de título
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

-- Título del cartucho: su logo (70x28, el mismo que la pegatina) centrado en video1
-- y "Press a key to continue" en video3. Cualquier tecla sigue.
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

    -- Una tecla nueva (no la que ya estaba pulsada al salir el título)
    local held = AnyKeyHeld()
    if held and not cartTitleKeysHeld then
        isCartTitleOpen = false
        Sound:Play("start")
        video3:Clear(color.black)
        Init()
    end
    cartTitleKeysHeld = held
end

-- Al principio de cada update(). Devuelve true si el juego puede seguir este tick.
function UpdateCartridge()
    local slot = Cartridge:Detect()
    local playable = slot and slot.load and slot or nil
    Cartridge:UpdateLeds(playable)

    if not slot then
        -- Al sacarlo se olvida: al volver a meterlo arranca de cero (título y Continue / New game)
        if Cartridge.current then Sound:Play("cartOut") end
        cartReady = false
        Cartridge:Eject()
        GameLedsOff()
        -- Sin cartucho: Z abre los ajustes de la consola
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
        CloseSettings()  -- al meter un cartucho se cierran los ajustes de la consola
    end
    if slot ~= Cartridge.current then
        -- Sin efecto al meter el cartucho: se solapaba con el tema de titulo del cartucho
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

-- El jugador y la partida se crean al meter un cartucho (StartCartridge, en update)

--------------------------------------------------------------------------------------
-- IDIOMA (Scripts/Core/Lang.lua)
-- La primera vez (sin idioma guardado en FlashMemory0) sale LANGUAGE / IDIOMA: la cruceta
-- elige English o Castellano y Z confirma. Despues, Select (LedButton14) cambia de idioma
-- en cualquier momento (tambien sin cartucho). El idioma se guarda en FlashMemory0.

local langOptions = {{text = "English"}, {text = "Castellano"}}

function ChangeLanguage(code)
    Lang:Set(code)
    Lang:Save(settingsMemory)
    if cartReady and player then
        -- En castellano sale "Idioma: castellano"
        Utils:AddLogEntry(log, logIcons, 3, 0, "Language: English")
        -- El menu de combate guarda "Flee (N%)" ya montado: se rehace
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
-- AJUSTES DE LA CONSOLA (en FlashMemory0, junto al idioma)
-- Se abren con Z sin cartucho, o con "Settings" en el titulo del juego. Arriba/abajo eligen la
-- fila, izquierda/derecha cambian el valor (Z tambien en las de si/no), X o "Back" cierran y
-- guardan. Filas: idioma, volumen general, volumen de la musica y animacion de arranque.
-- En video1: titulo en y=3, filas de 9 px desde y=14 (marcador en x=3, nombre en x=12 y valor
-- desde x=72: texto o barra de 10 segmentos con el % detras). En video3, las teclas.

local SETTING_ROWS = {"Language", "Volume", "Music", "Boot intro", "Back"}
local SET_BAR_ON = Color(249, 194, 43)
local SET_BAR_OFF = Color(62, 53, 70)

-- Lee los ajustes que no son de Lang ni de Sound (la animacion de arranque)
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

-- Cambia el valor de la fila seleccionada: dir = -1 (izquierda) o 1 (derecha)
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

-- Cruceta en los ajustes (eventChannel1)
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
-- ANIMACION DE ARRANQUE (antes de cualquier otra pantalla, una vez por encendido)
-- ~3,8 s en video1: VOLTEX entra desde la izquierda con lineas de velocidad y aterriza
-- con un temblor; un relampago ilumina la pantalla y aparece "RPG SYSTEM" debajo; un
-- destello recorre el logo y todo se funde a negro. El jingle es "SfxBoot" (Sound.sfx),
-- sincronizado con estos tiempos (tools/make_boot_jingle.py). Cualquier tecla lo acorta.
-- El logo (ConsoleSticker.png, 102x12) se parte en VOLTEX (x 0..59) y RPG SYSTEM (60..101)
-- con DrawCustomSprite; si el motor lo rechaza, se pinta entero tras el relampago.

local introTime = nil        -- nil: sin empezar; numero: segundos; false: terminada
local introSplitOk = true

local INTRO_LAND = 0.9       -- VOLTEX aterriza
local INTRO_BOLT = 1.3       -- relampago
local INTRO_FADE = 3.4       -- empieza el fundido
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
    -- Sin recorte: el logo entero, una sola vez (al pintar la parte de la izquierda)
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

    -- Cualquier tecla acorta: salta al fundido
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

    -- Relampago: dos fogonazos blancos seguidos
    local flash = (t >= INTRO_BOLT and t < INTRO_BOLT + 0.07) or (t >= INTRO_BOLT + 0.12 and t < INTRO_BOLT + 0.17)
    if flash then
        video1:Clear(color.white)
        return
    end
    video1:Clear(color.black)

    -- Temblor al aterrizar (y un poco en el relampago)
    local ox, oy = 0, 0
    if t >= INTRO_LAND and t < INTRO_LAND + 0.2 then
        local k = math.floor((t - INTRO_LAND) * 40)
        ox, oy = (k % 2 == 0) and 2 or -2, (k % 3 == 0) and 1 or -1
    elseif t >= INTRO_BOLT + 0.17 and t < INTRO_BOLT + 0.3 then
        ox = (math.floor(t * 60) % 2 == 0) and 1 or -1
    end

    -- VOLTEX: entra desde la izquierda con freno suave
    local fx, fy = 34, 16
    local x = fx
    if t < INTRO_LAND then
        local u = math.max(0, (t - 0.2) / (INTRO_LAND - 0.2))
        local e = 1 - (1 - u) ^ 3
        x = math.floor(-64 + (fx + 64) * e)
        -- Lineas de velocidad detras del logo mientras frena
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

    -- Rayo en zigzag del borde de arriba hasta el sitio de RPG SYSTEM
    if boltPhase and t >= INTRO_BOLT + 0.17 then
        local pts = {{70, 0}, {58, 12}, {68, 22}, {56, 34}, {64, 40}}
        local c = (math.floor(t * 40) % 2 == 0) and color.white or INTRO_CYAN
        for i = 1, #pts - 1 do
            video1:DrawLine(vec2(pts[i][1] + ox, pts[i][2]), vec2(pts[i + 1][1] + ox, pts[i + 1][2]), c)
            video1:DrawLine(vec2(pts[i][1] + 1 + ox, pts[i][2]), vec2(pts[i + 1][1] + 1 + ox, pts[i + 1][2]), c)
        end
    end

    -- RPG SYSTEM debajo, con parpadeo al aparecer
    if t >= INTRO_BOLT + 0.17 then
        local since = t - (INTRO_BOLT + 0.17)
        if since > 0.25 or math.floor(since * 40) % 2 == 0 then
            DrawLogoPart(43 + ox, 34 + oy, 60, 42, tint)
        end
    end

    -- Filete que se abre desde el centro, y un destello que cruza VOLTEX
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

-- true mientras la animacion corre (el juego espera)
function UpdateIntro()
    if introTime == false then return false end
    if not consoleLogo then introTime = false return false end
    HandleIntro()
    return introTime ~= false
end

-- Al principio de cada update(), antes del cartucho. Devuelve false mientras esta la pantalla de idioma.
function UpdateLanguage()
    if langScreenOpen == nil then
        Lang:Load(settingsMemory)
        Sound:Load(settingsMemory)
        LoadConsoleSettings()
        if not bootIntro then introTime = false end  -- ajuste: sin animacion de arranque
        langScreenOpen = not Lang.chosen
    end
    -- La animacion de arranque va antes de cualquier otra pantalla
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
-- Musica: cada tick SelectMusic elige la pista segun la situacion (titulo, combate, jefe,
-- tienda, game over) o el lugar; Sound la cambia con fundido. Efectos: los clics de los
-- botones aqui, la cruceta en eventChannel1 y el resto donde pasa cada cosa.
-- Start (LedButton15) cambia el volumen general (100/70/40/0); se guarda en FlashMemory0.

function SelectMusic()
    if langScreenOpen ~= false or not Cartridge.current then return nil end
    if isCartTitleOpen or isTitleOpen then return Sound:Track("title") end
    if not player then return nil end
    if gameState.gameOver then return Sound:Track("gameover") end
    if gameState.inCombat then
        -- combatBoss: false, true (pista "boss") o el id de un jefe con pista propia (music.bosses)
        local boss = gameState.combatBoss
        local own = type(boss) == "string" and Sound.cart and Sound.cart.music.bosses and Sound.cart.music.bosses[boss]
        return own or Sound:Track(boss and "boss" or "battle") or Sound:Track("battle")
    end
    if gameState.trader then return Sound:Track("shop") or Sound:ZoneTrack(nil, nil) end
    local place = Chapters:GetPlace(player.chapter, gameState.currentEvent)
    local phase = Chapters:GetCurrentPhase(player.chapter, gameState.currentEvent)
    return Sound:ZoneTrack(place, phase and phase.background)
end

local sliderLast, sliderSaveTimer = nil, 0
local switchLast = nil   -- posicion anterior de Switch0 (nil: aun sin leer)
local sliderTop = nil   -- valor maximo del slider (se averigua una vez)

-- Maximo de Slider0. El motor no tiene "Interval": se prueban otras propiedades dentro de
-- un pcall y, si ninguna existe, se asume 100 y se amplia si el valor lo supera.
local function SliderTop(val)
    -- Un valor con decimales entre 0 y 1: el slider va de 0 a 1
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
    -- Switch0: mute / desmute (encendido = suena). Slider0: volumen; al soltarlo (1 s sin
    -- moverlo) se guarda. Si la placa no los tiene, no pasa nada (Start sigue valiendo).
    -- El interruptor solo cuenta al moverlo: su posicion al encender no silencia nada
    -- (no esta claro que posicion es State = true en cada placa).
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
                -- Invertido: en esta placa el slider da el maximo abajo, asi que arriba = 100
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
    -- Sin efectos al pulsar botones (Z, X, A, S, D, cruceta): la consola ya hace su clic.
    -- Solo suenan las acciones importantes (fabricar, equipar, comprar, aprender...).
    Sound:Update(cpu.DeltaTime, SelectMusic())
end

--------------------------------------------------------------------------------------
-- DRAW EQUIPPED SKILLS ON VIDEO4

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
-- LEDS DEL GADGET: avisan de lo que se puede hacer
-- Z parpadea cuando el juego espera Z para seguir (historia, título, game over).
-- S y D se encienden si quedan puntos de stat o de skill por gastar.
-- Led8/Led9 (las skills equipadas): encendidos si esa skill se puede lanzar ya (activa y con maná).
local LED_ON = Color(249, 194, 43)     -- amarillo de Resurrect 64
local LED_SKILL = Color(77, 155, 230)  -- azul de Resurrect 64

function UpdateLeds(waitingZ)
    local blink = math.floor(cpu.Time * 2) % 2 == 0

    buttonZ.LedColor = LED_ON
    buttonZ.LedState = waitingZ and blink

    buttonS.LedColor = LED_ON
    buttonS.LedState = (player.points or 0) > 0

    buttonD.LedColor = LED_ON
    buttonD.LedState = (player.skillPoints or 0) > 0

    -- M: encendido con el mapa abierto; parpadea si hay lugares nuevos sin mirar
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
-- MAPA DEL MUNDO (Scripts/Core/WorldMap.lua; lo pinta Utils:PrintMap)
-- M lo abre en el mapa mas profundo donde esta el jugador. Cruceta: de lugar en lugar.
-- Z entra en el mapa de un lugar (ciudad, subsuelo), X vuelve al mapa de arriba o cierra, M cierra.
-- Z sobre un lugar visitado del capitulo (sin zoom) viaja a el, si esperas una decision en un lugar con hub.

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
    video3:Clear(color.black)
end

function HandleMapScreen()
    local flags = gameState.flags or {}
    local place = Chapters:GetPlace(player.chapter, gameState.currentEvent)
    if mapJustOpened then
        mapJustOpened = false  -- el M que lo ha abierto no lo cierra
    elseif buttonM.ButtonDown then
        CloseMap()
        return
    elseif buttonA.ButtonDown then
        -- A: abre o cierra el diario de misiones
        isJournalOpen = not isJournalOpen
        journalIndex, journalScroll = 1, 0
    elseif isJournalOpen then
        if buttonX.ButtonDown then
            isJournalOpen = false
        elseif buttonZ.ButtonDown then
            -- Z: ver en el mapa el lugar de la mision (el cursor salta a el)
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
    if isJournalOpen then
        local quests, openCount, doneCount = Chapters:Quests(player, gameState)
        journalIndex = math.max(1, math.min(journalIndex, #quests))
        Utils:PrintQuests(quests, journalIndex, journalScroll)
        Utils:PrintQuestsHint(quests[journalIndex], openCount, doneCount)
        Utils:PrintQuestReward(quests[journalIndex])
        return
    end
    local hub, _, canGo = MapTravelTarget(flags, place)
    Utils:PrintMap(WorldMap, flags, place)
    Utils:PrintMapHint(WorldMap, flags, place, hub and (canGo and "go" or "no") or nil)
end

-- Diario: arriba/abajo cambian de mision y desplazan las filas visibles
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

-- Viaje rapido: el nodo del cursor es un lugar visitado del capitulo actual con hub (Chapters:HubOf).
-- Devuelve su evento hub, el nodo y si se puede ir ahora (desde cualquier decision de un lugar
-- con hub). Al llegar se retoma el lugar donde se dejo (Chapters:TravelTarget).
function MapTravelTarget(flags, place)
    local view = WorldMap.view
    local map = view and WorldMap:GetMap(view.map)
    local node = map and map.nodes[view.cursor]
    if not node or node.zoom or node.id == place or not flags["map_" .. node.id] then return nil end
    local hub = Chapters:HubOf(player.chapter, node.id)
    if not hub then return nil end
    return hub, node, Chapters:AtHub(player.chapter, gameState.currentEvent, gameState)
end

-- Cierra el mapa, abandona la decision actual y viaja al lugar elegido
function TravelTo(hub, node)
    CloseMap()
    gameState.waitingForDecision = false
    gameState.currentDecision = nil
    selectedDecisionIndex = 1
    Chapters:TravelTo(node.id, player, gameState, log, logIcons, Utils)
end

-- Menús que tapan toda la pantalla principal: con ellos no se pinta el fondo ni los efectos
function IsFullScreenMenuOpen()
    return isInventoryOpen or isPlayerSheetOpen or isFilteredInventoryOpen or isSubStatsOpen
        or isRecipesMenuOpen or isSkillTreeOpen or gameState.trader ~= nil or gameState.minigame ~= nil
end

-- update
function update()
    -- Sonido: musica de la situacion, cola de efectos y volumen (Start)
    bgTime = bgTime + cpu.DeltaTime   -- reloj de los fondos animados (una vez por tick)
    UpdateSound()

    -- Idioma: la primera vez, su pantalla; despues, Select lo cambia
    if not UpdateLanguage() then
        return
    end

    -- Cartucho: sin él (o en su título) no corre nada más
    if not UpdateCartridge() then
        return
    end

    -- Cinematica de capitulo: el juego espera hasta que acaba
    if UpdateChapterCard() then
        return
    end

    UpdatePlayerHitTimer()
    -- Efectos de skill: el tiempo corre siempre, aunque haya un menú encima
    Utils:UpdateVfx(cpu.DeltaTime)

    -- Pantalla de título (solo al arrancar con partida guardada)
    if isTitleOpen then
        HandleTitleScreen()
        LogController()
        UpdateLeds(true)
        return
    end

    -- Muerte fuera de combate (hambre, veneno...). En combate la gestiona CombatSystem:HandleDefeat
    if not gameState.inCombat and player.health <= 0 then
        gameState.gameOver = true
    end

    -- Game over: solo su pantalla, el log y Z para una partida nueva (muerte permanente)
    if gameState.gameOver then
        HandleGameOver()
        LogController()
        UpdateLeds(true)
        return
    end

    -- Minijuego: mientras dure, solo corren el, el log, video4 y los LEDs
    if gameState.minigame then
        HandleMinigame()
        LogController()
        DrawEquippedSkills()
        UpdateLeds(gameState.minigame ~= nil and Minigame:WantsZ(gameState.minigame))
        return
    end

    -- Mapa del mundo: M lo abre (fuera de combate y sin menus) y, abierto, para todo lo demas
    ToggleMap()
    if isMapOpen then
        HandleMapScreen()
        if not isJournalOpen then LogController() end  -- con el diario, video2 muestra la recompensa
        DrawEquippedSkills()
        UpdateLeds(false)
        return
    end

    -- Si al empezar el tick hay un menú abierto, Z y X son de ese menú: el combate no los lee
    combatInputBlocked = IsAnyMenuOpen()

    -- Tienda: antes que la historia, para que el Z que la abrió (ya leído) no compre nada
    HandleTraderInput()

    -- Draw background ALWAYS on video1 (behind everything) - including combat
    if not IsFullScreenMenuOpen() then
        video1:Clear(color.black)
        DrawBackground()
        DrawNpcScene()
    end

    -- Progresión de capítulos (PRIORITY - handle first)
    HandleChapterProgression()

    HandleButtonZ()
    HandleButtonX()

    TogglePlayerSheet()
    ToggleInventory()
    ToggleSkillTree()

    -- Manejo de skill tree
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

    -- Manejo de combate (draws on top of background)
    if gameState.inCombat and not isSkillTreeOpen then
        HandleCombatInput()
        UpdateCombatAnimation()

        -- Si el turno acabó el combate, enemies ya está vacío y no se pinta nada
        local targetIndex = gameState.selectingTarget and gameState.targetIndex or nil
        Utils:PrintCombatScreen(player, gameState.enemies, gameState.enemyAnimFrame, targetIndex, BD.sheets.enemies)

        -- video3: elección de objetivo o menú de combate (no encima de otro menú)
        if gameState.inCombat and not IsAnyMenuOpen() then
            if gameState.selectingTarget then
                Utils:PrintTargetSelection(gameState.enemies[gameState.targetIndex])
            elseif gameState.combatMenuActive then
                Utils:PrintDecisionOptions(gameState.combatOptions, gameState.selectedCombatOption)
            end
        end
    end

    -- Manejo de decisiones (render options)
    if gameState.waitingForDecision and gameState.currentDecision and not IsAnyMenuOpen() then
        Utils:PrintDecisionOptions(gameState.currentDecision.options, selectedDecisionIndex)
    end

    -- Aviso "Continue" en video3 mientras el juego espera Z para seguir la historia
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

    -- Efectos de skill (encima del combate, debajo del HUD), solo sin menú de pantalla completa
    if not IsFullScreenMenuOpen() then
        Utils:DrawVfx()
    end

    -- Draw player constants FIRST (so inventory/playersheet draw on top)
    player:updateSubStats()
    if not isSkillTreeOpen then
        local hazardName, hazardDef, hazardSafe = Chapters:GetHazard(player, gameState.currentEvent)
        Utils:PrintPlayerConstants(player, hazardName and {icon = hazardDef.icon, protected = hazardSafe} or nil)
    end

    -- Renderizar la pantalla correcta según el estado (AFTER player constants)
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

    -- Borde rojo al recibir daño (encima de todo lo de video1)
    if player.hitTimer and player.hitTimer > 0 then
        video1:DrawRect(vec2(0, 0), vec2(127, 63), Color(232, 59, 59))
    end

    LogController()

    -- Draw equipped skills on video4 (ALWAYS)
    DrawEquippedSkills()

    UpdateLeds(gameState.waitingForInput and not gameState.waitingForDecision
        and not gameState.inCombat and not gameState.chapterComplete and not IsAnyMenuOpen())
end
