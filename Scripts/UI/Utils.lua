-- Imports y configuraciones iniciales
local BD = require("/Scripts/Data/BD.lua")
local Skill = require("/Scripts/Core/Skill.lua")
local Lang = require("/Scripts/Core/Lang.lua")
local Sound = require("/Scripts/Core/Sound.lua")

-- Dispositivos hardware
local videoPrincipal = gdt.VideoChip0
local videoLogs = gdt.VideoChip1
local videoOptions = gdt.VideoChip2
local videoSkills = gdt.VideoChip3
local rom = gdt.ROM

-- Definición de la clase Utils
local Utils = {}

function Utils:new()
    return setmetatable({}, { __index = Utils })
end

-- Recursos gráficos
local gameFont = rom.User.SpriteSheets["Img/Fonts/gameFont.png"]
local gameFontAlter1 = rom.User.SpriteSheets["Img/Fonts/gameFontAlter1.png"]
local gameFontAlter1Shadow = rom.User.SpriteSheets["Img/Fonts/gameFontAlter1Shadow.png"]
local gameFontAlter2 = rom.User.SpriteSheets["Img/Fonts/gameFontAlter2.png"]  -- rojo: daño
local gameFontAlter3 = rom.User.SpriteSheets["Img/Fonts/gameFontAlter3.png"]  -- verde: curación
local statusIcons = rom.User.SpriteSheets["Img/Icons/statusIcons.png"]
local guiButtons = rom.User.SpriteSheets["Img/GUI/guiButtons.png"]
local guiIcons = rom.User.SpriteSheets["Img/Icons/guiIcons.png"]
local logIcons = rom.User.SpriteSheets["Img/Icons/logIcons.png"]
-- Las hojas propias del cartucho (items, skills, enemigos, NPCs y fondos) estan en BD.sheets
local guiSelectors = rom.User.SpriteSheets["Img/GUI/guiSelectors.png"]
local guiOptionSelector = rom.User.SpriteSheets["Img/GUI/guiOptionSelector.png"]
local guiInventory = rom.User.SpriteSheets["Img/GUI/guiInventory.png"]
local guiPlayerSheet = rom.User.SpriteSheets["Img/GUI/guiPlayerSheet.png"]
local guiExtraStats = rom.User.SpriteSheets["Img/GUI/guiExtraStats.png"]
local vfxSpr = rom.User.SpriteSheets["Img/Effects/vfxSprites.png"]  -- efectos de skill, 16x16

-- Parte el texto por palabras en líneas de maxCharsPerLine caracteres (lo usan Tprint y el log)
function Utils:WrapText(text, maxCharsPerLine)
    local lines = {}
    local currentLine = ""
    
    -- Split by explicit line breaks first
    for paragraph in text:gmatch("[^\n]+") do
        local words = {}
        for word in paragraph:gmatch("%S+") do
            table.insert(words, word)
        end
        
        for i, word in ipairs(words) do
            local testLine = currentLine
            if #currentLine > 0 then
                testLine = testLine .. " " .. word
            else
                testLine = word
            end
            
            -- Check if adding this word exceeds the limit
            if #testLine > maxCharsPerLine then
                -- If current line has content, save it and start new line
                if #currentLine > 0 then
                    table.insert(lines, currentLine)
                    currentLine = word
                else
                    -- Word itself is too long, force break it
                    table.insert(lines, word)
                    currentLine = ""
                end
            else
                currentLine = testLine
            end
        end
        
        -- Save the last line of this paragraph
        if #currentLine > 0 then
            table.insert(lines, currentLine)
            currentLine = ""
        end
    end
    
    return table.concat(lines, "\n")
end

function Utils:Tprint(chip, pos, font, spriteSheet, spriteX, spriteY, txt, textColor, maxWidth)
    textColor = textColor or color.white
    maxWidth = maxWidth or 28  -- Default 28 characters for full screen
    
    -- Draw icon if exists
    if spriteSheet then
        chip:DrawSprite(pos, spriteSheet, spriteX, spriteY, color.white, color.clear)
        pos = pos + vec2(12, 0)
    end

    -- Traduccion (Lang): el texto de origen en ingles es la clave; si no hay, sale igual
    txt = Lang:T(txt)
    -- ñ/Ñ escritas tal cual (fuera de los diccionarios): a sus glifos (bytes 1 y 2)
    if type(txt) == "string" and string.find(txt, "\195", 1, true) then
        txt = Lang:Glyphs(txt)
    end
    txt = self:WrapText(txt, maxWidth)

    -- Draw text
    local line, charPos = 0, 0
    for i = 1, #txt do
        local char = txt:sub(i, i)
        if char == "\n" then 
            line, charPos = line + 1, 0
        else
            chip:DrawSprite(
                pos + vec2(4 * charPos, 7 * line), 
                font, 
                char:byte() % 32, 
                math.floor(char:byte() / 32), 
                textColor, 
                color.clear
            )
            charPos = charPos + 1
        end
    end
end

function Utils:ListSize(list)

	local size = 0
	for item in pairs(list) do
  	size = size + 1
	end
	return size
	
end

---------------------------------------------------------------------------
-- log
	
function Utils:AddLogEntry(log, spriteSheet, spriteX, spriteY, text)
  table.insert(log, {
      spriteSheet = spriteSheet,
      spriteX = spriteX,
      spriteY = spriteY,
      text = text
  })
end

-- Alto en px de una entrada del log: mismas líneas que pinta Tprint (28 chars, 7 px por línea).
-- Con icono, mínimo 8 px para que el icono (8x8) no se monte con el de la entrada siguiente.
function Utils:GetLogEntryHeight(entry)
    local wrapped = self:WrapText(Lang:T(entry.text), 28)
    local _, breaks = wrapped:gsub("\n", "")
    local height = (breaks + 1) * 7
    if entry.spriteSheet then
        height = math.max(height, 8)
    end
    return height
end

function Utils:PrintLogEntries(log, chip, pos, font, scrollOffset)
    chip:Clear(color.black)

    local screenHeight = 32
    local currentY = pos.Y + screenHeight + scrollOffset

    -- Recorrer el log en orden inverso para imprimir los más recientes primero
    for i = #log, 1, -1 do
        local entry = log[i]
        local logHeight = self:GetLogEntryHeight(entry)
        currentY = currentY - logHeight

        -- Print solo si está dentro del área visible
        if currentY + logHeight > pos.Y and currentY < pos.Y + screenHeight then
            self:Tprint(chip, vec2(pos.X, currentY), font, entry.spriteSheet, entry.spriteX, entry.spriteY, entry.text)
        elseif currentY + logHeight <= pos.Y then
            break -- No imprimir más si los siguientes logs están completamente fuera de pantalla
        end
    end
end

function Utils:CalculateTotalLogHeight(log)
    local totalHeight = 0
    for _, entry in ipairs(log) do
        totalHeight = totalHeight + self:GetLogEntryHeight(entry)
    end
    return totalHeight
end

---------------------------------------------------------------------------
-- items

function Utils:GetItemData(itemName)
    for _, category in ipairs({BD.weapons, BD.armor, BD.consumables, BD.misc}) do
        for _, item in ipairs(category) do
            if item.name == itemName then return item end
        end
    end
    return nil
end

---------------------------------------------------------------------------
-- player constants

-- hazard (opcional): {icon, protected}, el peligro de la zona (Chapters:GetHazard)
function Utils:PrintPlayerConstants(player, hazard)
    -- Dibujar el fondo de las constantes
    videoPrincipal:DrawSprite(vec2(0, 0), rom.User.SpriteSheets["Img/GUI/guiPlayerConstants.png"], 0, 0, color.white, color.clear)

    -- Función para imprimir números con ajuste de posición
    local function printAdjustedNumber(value, baseX, y)
        local str = tostring(value)
        local x = baseX - (#str * 4)  -- Retrocede 4px por cada dígito
        self:Tprint(videoPrincipal, vec2(x, y), gameFontAlter1, nil, nil, nil, str)
    end

    -- Print cada estadística con su posición base
    printAdjustedNumber(player.health, 12, 56)     -- Health
    printAdjustedNumber(player.mana, 38, 56)      -- Mana
    printAdjustedNumber(player.hunger, 90, 56)    -- Hunger
    printAdjustedNumber(player.sleepyness, 116, 56)-- Sleep
    
    -- Draw status effects bar
    local statusIconsSprite = rom.User.SpriteSheets["Img/Icons/statusIcons.png"]
    if statusIconsSprite then
        self:DrawPlayerStatusBar(player, statusIconsSprite)
        -- Peligro de la zona en el hueco entre buffs y debuffs: blanco si hace daño, gris si el equipo protege
        if hazard then
            videoPrincipal:DrawSprite(vec2(60, 2), statusIconsSprite, hazard.icon, 2,
                hazard.protected and Color(60, 60, 60) or color.white, color.clear)
        end
    end
end

---------------------------------------------------------------------------
-- inventory print

function Utils:PrintInventory(player, itemType, itemSubType, selectedIndex, confirmedIndex, isFiltered, equipSlot)
    -- Configuración inicial de pantalla
    videoPrincipal:Clear(color.black)
    videoPrincipal:DrawSprite(vec2(0, 0), guiInventory, Lang.index, 0, color.white, color.clear)

    -- Preparar lista de ítems con opción de desequipar si es necesario
    local items = {}
    local shouldShowUnequip = isFiltered and equipSlot and player.equipment[equipSlot]
    
    
    if shouldShowUnequip then
        table.insert(items, {
            name = "UNEQUIP",
            quantity = 1,
            data = {
                name = "Unequip",
                type = "unequip",
                subType = "none",
                spr = {6, 0},
                effectTags = {"Unequip"},
                price = 0,
                description = "Take off the equipped item."
            }
        })
    end

    -- Agregar ítems del inventario
    for name, qty in pairs(player.inventory) do
        local data = self:GetItemData(name)
        if data then table.insert(items, {name = name, quantity = qty, data = data}) end
    end

    -- Ordenar manteniendo "UNEQUIP" primero (32 = ancho de itemSprites en celdas;
    -- el mismo orden en GetConfirmedItem y buildFilteredItemsList)
    table.sort(items, function(a, b)
        local au, bu = a.data.type == "unequip", b.data.type == "unequip"
        if au or bu then return au and not bu end
        local ka = a.data.spr[2] * 32 + a.data.spr[1]
        local kb = b.data.spr[2] * 32 + b.data.spr[1]
        if ka ~= kb then return ka < kb end
        return a.name < b.name
    end)

    -- Scroll: se ven 4 filas; con el cursor en la 5ª se desplaza una fila.
    -- Los índices (selectedIndex/confirmedIndex) son absolutos, filas 1..5.
    local scroll = math.max(0, selectedIndex.y - 4)

    -- Dibujar ítems filtrados
    local activeItem, visibleCount = nil, 0
    for i, item in ipairs(items) do
        -- Show UNEQUIP type only if equipSlot was provided
        local allowUnequip = equipSlot ~= nil and item.data.type == "unequip"

        local showItem = not itemType or item.data.type == itemType or allowUnequip
        showItem = showItem and (not itemSubType or item.data.subType == itemSubType or allowUnequip)

        if showItem then
            local row = math.floor(visibleCount / 5)
            local col = visibleCount % 5
            local screenRow = row - scroll

            if screenRow >= 0 and screenRow <= 3 then
                local pos = vec2(2 + col * 13, 2 + screenRow * 13)
                local drawPos = item.data.type == "unequip" and (pos + vec2(1,1)) or pos

                videoPrincipal:DrawSprite(drawPos,
                    item.data.type == "unequip" and guiIcons or BD.sheets.items,
                    item.data.spr[1], item.data.spr[2],
                    color.white, color.clear)

                if item.data.type ~= "unequip" then
                    self:Tprint(videoPrincipal, pos + vec2(item.quantity < 10 and 6 or 2, 4),
                              gameFontAlter1, nil, nil, nil, tostring(item.quantity))
                end
            end

            -- Verificar selección
            if (selectedIndex.x == col + 1 and selectedIndex.y == row + 1) or
               (confirmedIndex and confirmedIndex.x == col + 1 and confirmedIndex.y == row + 1) then
                activeItem = item.data
            end

            visibleCount = visibleCount + 1
        end
    end

    -- Dibujar selectores (solo si su fila está a la vista)
    if visibleCount > 0 then
        local function drawSel(index, frame)
            local screenRow = index.y - 1 - scroll
            if screenRow >= 0 and screenRow <= 3 then
                videoPrincipal:DrawSprite(vec2((index.x - 1) * 13, screenRow * 13),
                                        guiSelectors, frame, 0, color.white, color.clear)
            end
        end
        drawSel(selectedIndex, 0)
        if confirmedIndex then drawSel(confirmedIndex, 1) end
    end

    -- Flechas de scroll en la franja negra bajo la rejilla, si hay filas ocultas
    local totalRows = math.ceil(visibleCount / 5)
    if scroll > 0 then
        videoPrincipal:FillTriangle(vec2(28, 56), vec2(26, 58), vec2(30, 58), color.white)
    end
    if totalRows > scroll + 4 then
        videoPrincipal:FillTriangle(vec2(34, 56), vec2(38, 56), vec2(36, 58), color.white)
    end

    -- Detalles del ítem activo: nombre (68,8) y descripción en la columna derecha (4 líneas
    -- de 15 desde y=24) y, en la franja inferior (y=53..63), el precio con su moneda (x 2..25)
    -- y, si la descripción no cabe, su resto en una línea de 21 (x=42, tras las flechas)
    if activeItem then
        local desc = self:ItemEffects(player, activeItem) or Lang:T(activeItem.description or "")
        self:Tprint(videoPrincipal, vec2(68, 8), gameFontAlter1, nil, nil, nil, self:ItemLabel(player, activeItem.name), nil, 15)
        self:PrintSplitText(desc, vec2(68, 24), 15, 4, vec2(42, 55), 21, gameFontAlter1)
        if activeItem.type ~= "unequip" then
            self:PrintPrice(activeItem.price or 0, 2, 54)
        end
    end
end

-- Moneda (guiIcons 2,2) y la cantidad a su derecha, en (x, y)
function Utils:PrintPrice(amount, x, y)
    videoPrincipal:DrawSprite(vec2(x, y), guiIcons, 2, 2, color.white, color.clear)
    self:Tprint(videoPrincipal, vec2(x + 10, y + 1), gameFontAlter1, nil, nil, nil, tostring(amount))
end

-- Texto partido en dos zonas: hasta maxLines líneas de width caracteres en pos y el resto,
-- en una línea de width2, en pos2 (la franja inferior de video1). Si aún sobra, "..." al final.
function Utils:PrintSplitText(text, pos, width, maxLines, pos2, width2, font, col)
    local lines = {}
    for line in self:WrapText(Lang:T(text or ""), width):gmatch("[^\n]+") do
        table.insert(lines, line)
    end
    for n = 1, math.min(maxLines, #lines) do
        self:Tprint(videoPrincipal, pos + vec2(0, (n - 1) * 7), font, nil, nil, nil, lines[n], col, width)
    end
    if #lines > maxLines and pos2 then
        local rest = table.concat(lines, " ", maxLines + 1)
        if #rest > width2 then rest = rest:sub(1, width2 - 3) .. "..." end
        self:Tprint(videoPrincipal, pos2, font, nil, nil, nil, rest, col, width2)
    end
end

function Utils:PrintInventoryItem(pos, itemData, quantity)
    videoPrincipal:DrawSprite(pos, BD.sheets.items, itemData.spr[1], itemData.spr[2], color.white, color.clear)
    local quantityPos = pos + vec2(quantity < 10 and 6 or 2, 4)
    self:Tprint(videoPrincipal, quantityPos, gameFontAlter1, nil, nil, nil, tostring(quantity))
end

---------------------------------------------------------------------------
-- playersheet print

function Utils:PrintPlayerSheet(player, selEqIndex, confEqIndex, selStatIndex, showSubStats)
    -- Configuración inicial
    videoPrincipal:Clear(color.black)
    videoPrincipal:DrawSprite(vec2(0, 0), guiPlayerSheet, Lang.index, 0, color.white, color.clear)

    -- Definición de slots y posiciones
    local slots = {
        lHand = {pos = vec2(2, 2), defaultSpr = {0,1}}, 
        head = {pos = vec2(15, 2), defaultSpr = {1,1}},
        rHand = {pos = vec2(28, 2), defaultSpr = {2,1}}, 
        accesory1 = {pos = vec2(2, 15), defaultSpr = {3,1}},
        body = {pos = vec2(15, 15), defaultSpr = {4,1}}, 
        accesory2 = {pos = vec2(2, 28), defaultSpr = {3,1}},
        feet = {pos = vec2(15, 28), defaultSpr = {5,1}}
    }

    -- Dibujar equipo con verificación de nil
    for slotName, slot in pairs(slots) do
        local itemName = player.equipment[slotName]
        if itemName then
            local itemData = self:GetItemData(itemName)
            if itemData and itemData.spr then
                videoPrincipal:DrawSprite(slot.pos, BD.sheets.items, itemData.spr[1], itemData.spr[2], color.white, color.clear)
            else
                videoPrincipal:DrawSprite(slot.pos, guiIcons, slot.defaultSpr[1], slot.defaultSpr[2], color.white, color.clear)
            end
        else
            videoPrincipal:DrawSprite(slot.pos, guiIcons, slot.defaultSpr[1], slot.defaultSpr[2], color.white, color.clear)
        end
    end

    -- Resto del método permanece igual...
    local statPos = {
        strength = vec2(96,0), agility = vec2(96,8), dexterity = vec2(96,16),
        intelligence = vec2(96,24), vitality = vec2(96,32)
    }

    -- Dibujar selectores
    local function drawSel(pos, frame, isStat)
        local offset = isStat and vec2(1,0) or vec2(2,2)
        videoPrincipal:DrawSprite(pos - offset, guiSelectors, frame, isStat and 2 or 1, color.white, color.clear)
    end

    if not isSelectingEquipment then
        if selEqIndex and not selStatIndex and not showSubStats then
            drawSel(slots[selEqIndex].pos, 0)
        end
        
        if selStatIndex and not showSubStats then
            drawSel(statPos[selStatIndex], 0, true)
        end
        
        if showSubStats then
            videoPrincipal:DrawSprite(vec2(105, 33), guiOptionSelector, 0, 0, color.white, color.clear)
        end
        
        if confEqIndex then
            drawSel(slots[confEqIndex].pos, 1)
        end
    end

    -- Mostrar info del equipo seleccionado
    if selEqIndex and not selStatIndex and not showSubStats then
        local itemName = player.equipment[selEqIndex]
        if itemName then
            local data = self:GetItemData(itemName)
            if data then
                -- Nombre (1,39) y efectos: una línea de 15 en el panel (y=46) y el resto en
                -- la franja inferior, a todo lo ancho (y=55, 31 caracteres)
                self:Tprint(videoPrincipal, vec2(1,39), gameFont, nil,nil,nil, self:ItemLabel(player, data.name), nil, 15)
                local effects = self:ItemEffects(player, data) or "No special effects"
                self:PrintSplitText(effects, vec2(1, 46), 15, 1, vec2(1, 55), 31, gameFontAlter1)
            end
        end
    end

    -- Dibujar stats
    local stats = {
        {player.stats.strength, 84,1}, {player.stats.agility, 84,9},
        {player.stats.dexterity, 84,17}, {player.stats.intelligence, 84,25},
        {player.stats.vitality, 84,33}
    }

    for _, stat in ipairs(stats) do
        local x = stat[1] < 10 and stat[2] or (stat[1] < 100 and stat[2]-4 or stat[2]-8)
        self:Tprint(videoPrincipal, vec2(x, stat[3]), gameFontAlter1, nil,nil,nil, tostring(stat[1]))
    end

    -- Info jugador
    local function printNum(val, x, y)
        local str = tostring(val)
        local adjX = val < 10 and x or (val < 100 and x-4 or (val < 1000 and x-8 or x-12))
        self:Tprint(videoPrincipal, vec2(adjX, y), gameFontAlter1, nil,nil,nil, str)
    end

    printNum(player.level, 115,1)
    printNum(player.points, 115,9)
    printNum(player.gold, 115,16)
    -- EXP: la actual alineada a la derecha justo antes de la barra (x=94) y la objetivo a la
    -- izquierda justo despues (x=99), creciendo hacia la derecha (4 cifras llegan a x=115)
    local expStr = tostring(player.exp)
    self:Tprint(videoPrincipal, vec2(94 - #expStr * 4, 44), gameFontAlter1, nil,nil,nil, expStr)
    self:Tprint(videoPrincipal, vec2(99, 44), gameFontAlter1, nil,nil,nil, tostring(player.expToNextLevel))

    -- Botones de mejora
    if player.points > 0 then
        for _, pos in pairs(statPos) do
            videoPrincipal:DrawSprite(pos+vec2(0,1), guiIcons, 5,0, color.white, color.clear)
        end
    end
end


function Utils:PrintSubStats(player)
    videoPrincipal:Clear(color.black)
    videoPrincipal:DrawSprite(vec2(0,0), guiExtraStats, Lang.index, 0, color.white, color.clear)
    
    local function ps(v,x,y)
        local s = tostring(math.floor(v))
        self:Tprint(videoPrincipal, vec2(x-(#s-1)*4,y), gameFontAlter1,nil,nil,nil,s)
    end
    
    -- Izquierda
    local s = player.subStats
    ps(s.attack,50,2) ps(s.mAttack,50,10) ps(s.defense,50,18)
    ps(s.mDefense,50,26) ps(s.speed,50,34) ps(s.dodge,50,42)
    
    -- Derecha
    ps(s.hit,115,2) ps(s.crit,115,10) ps(s.healthRegen,115,18)
    ps(s.manaRegen,115,26) ps(s.hungerDecay,115,34) ps(s.sleepDecay,115,42)
end

---------------------------------------------------------------------------
-- options system

-- Lista de opciones (icono logIcons 5 = seleccionada, 4 = no) en filas de 8 px desde y=2.
-- Si no caben todas en la pantalla, se desplaza para que la seleccionada siempre se vea
-- y pinta flechas a la derecha (arriba/abajo) cuando hay opciones ocultas.
local OPTION_ROW_H = 8
local ARROW_COLOR = Color(249, 194, 43)   -- amarillo de Resurrect 64

-- Nombre traducido de un item con su nivel de forja: "Sword +2" (o solo "Sword")
function Utils:ItemLabel(player, name)
    local level = player and player.ForgeLevel and player:ForgeLevel(name) or 0
    local label = Lang:T(name)
    if level > 0 then label = label.." +"..level end
    return label
end

-- Efectos de un item para los paneles de detalle, con el bonus de forja al final
-- ("3 DMG, 2 DMG" en una Sword +2). nil si no tiene ninguno
function Utils:ItemEffects(player, data)
    local tags = {}
    for _, t in ipairs(data.effectTags or {}) do table.insert(tags, t) end
    local field, level = nil, 0
    if player and player.ForgeBonus then field, level = player:ForgeBonus(data) end
    if field then table.insert(tags, "+"..level..(field == "attack" and " DMG" or " DEF")) end
    if #tags == 0 then return nil end
    return Lang:Tags(tags)
end

function Utils:ShowOptions(chip, options, selectedIndex)
    chip:Clear(color.black)
    local n = #options
    local visible = math.max(1, math.floor((chip.Height - 2) / OPTION_ROW_H))
    local offset = 0
    if n > visible then
        offset = math.max(0, math.min((selectedIndex or 1) - visible, n - visible))
    end

    for row = 1, math.min(visible, n) do
        local i = row + offset
        local option = options[i]
        local iconX = (i == selectedIndex) and 5 or 4
        -- suffix (opcional, sin traducir): el "+2" de la forja detras del nombre traducido
        local text = option.suffix and (Lang:T(option.text)..option.suffix) or option.text
        self:Tprint(chip, vec2(2, 2 + (row - 1) * OPTION_ROW_H), gameFont, logIcons, iconX, 0, text)
    end

    -- Flechas de scroll (triángulos de 5 px de ancho en el borde derecho)
    local ax = chip.Width - 7
    if offset > 0 then
        chip:FillTriangle(vec2(ax + 2, 1), vec2(ax, 4), vec2(ax + 4, 4), ARROW_COLOR)
    end
    if offset + visible < n then
        local by = chip.Height - 2
        chip:FillTriangle(vec2(ax + 2, by), vec2(ax, by - 3), vec2(ax + 4, by - 3), ARROW_COLOR)
    end
end

function Utils:GetItemOptions(itemData)
    local options = {}
    
    if itemData.type == "weapon" or itemData.type == "armor" then
        table.insert(options, {text = "Equip", action = "equip"})
        table.insert(options, {text = "Drop", action = "drop"})
    elseif itemData.type == "consumable" then
        table.insert(options, {text = "Use", action = "use"})
        table.insert(options, {text = "Recipes", action = "recipes"})  -- Nueva opción
        table.insert(options, {text = "Drop", action = "drop"})
    else -- misc
        table.insert(options, {text = "Recipes", action = "recipes"})  -- Nueva opción
        table.insert(options, {text = "Drop", action = "drop"})
    end
    
    return options
end

---------------------------------------------------------------------------
-- recipes system

-- Primero añadimos el método ParseIngredients a Utils
function Utils:ParseIngredients(ingredients)
    local parsed = {}
    for _, ing in ipairs(ingredients) do
        -- El formato es "1 Item Name" o "2 Item Name" etc
        local quantity, itemName = ing:match("(%d+) (.+)")
        if quantity and itemName then
            table.insert(parsed, {
                itemName = itemName,
                quantity = tonumber(quantity)
            })
        end
    end
    return parsed
end

-- Recetas del menú: todas, o solo las que usan selectedItem (como ingrediente o herramienta).
-- La usan PrintRecipes y GameController (Z y la cruceta), para que el índice coincida.
function Utils:FilterRecipes(player, selectedItem)
    if not selectedItem then return player.recipes end
    local list = {}
    for _, recipe in ipairs(player.recipes) do
        local uses = recipe.tool == selectedItem
        for _, ing in ipairs(self:ParseIngredients(recipe.ingredients)) do
            if ing.itemName == selectedItem then uses = true end
        end
        if uses then table.insert(list, recipe) end
    end
    return list
end

-- Huecos de una receta, en orden de izquierda a derecha (los recorre el cursor de ítem):
-- ingredientes (x = 12, 36, 60), resultado (x = 12 + 24*n) y herramienta (x = 113), si la hay.
function Utils:RecipeSlots(recipe)
    local slots = {}
    local ingredients = self:ParseIngredients(recipe.ingredients)
    for k, ing in ipairs(ingredients) do
        table.insert(slots, {kind = "ingredient", name = ing.itemName, need = ing.quantity, x = 12 + (k - 1) * 24})
    end
    table.insert(slots, {kind = "result", name = (recipe.name:gsub(" Recipe", "")), x = 12 + #ingredients * 24})
    if recipe.tool then
        table.insert(slots, {kind = "tool", name = recipe.tool, x = 113})
    end
    return slots
end

-- Menú de recetas (video1, tapa el HUD). Se ven 3 recetas en filas de 15 px (y = 2, 17, 32):
--   marcador (x=1), ingredientes con "+", "=" y el resultado; tras una raya de puntos (x=106),
--   la herramienta (x=113). Bajo cada ingrediente y la herramienta, check verde o cruz roja.
--   itemIndex: hueco apuntado de la receta seleccionada (cursor amarillo, izquierda y derecha).
--   Franja inferior (raya en y=49, texto en y=54): nombre del hueco apuntado y, a la derecha,
--   "tienes/necesitas" (ingrediente), sus efectos (resultado) o si llevas la herramienta.
local RECIPE_CURSOR = Color(249, 194, 43)
local RECIPE_LINE = Color(62, 53, 70)
function Utils:PrintRecipes(player, videoChip, selectedItem, selectedRecipeIndex, scrollOffset, itemIndex)
    videoChip = videoChip or videoPrincipal
    videoChip:Clear(color.black)

    if #player.recipes == 0 then
        self:Tprint(videoChip, vec2(10, 15), gameFont, nil, nil, nil, "No recipes discovered yet!")
        return
    end

    local filteredRecipes = self:FilterRecipes(player, selectedItem)
    if #filteredRecipes == 0 then
        self:Tprint(videoChip, vec2(10, 15), gameFont, nil, nil, nil, "No recipes found for this item!")
        return
    end

    selectedRecipeIndex = math.max(1, math.min(#filteredRecipes, selectedRecipeIndex or 1))

    local RECIPE_HEIGHT, START_Y, VISIBLE = 15, 2, 3
    local maxScrollOffset = math.max(0, (#filteredRecipes - VISIBLE) * RECIPE_HEIGHT)
    scrollOffset = math.min(maxScrollOffset, math.max(0, scrollOffset or 0))

    local function have(name) return player.inventory[name] or 0 end
    local function mark(x, y, ok)
        videoChip:DrawSprite(vec2(x + 4, y + 6), guiIcons, ok and 0 or 1, 2, color.white, color.clear)
    end

    local selectedSlot = nil
    for i, recipe in ipairs(filteredRecipes) do
        local y = START_Y + (i - 1) * RECIPE_HEIGHT - scrollOffset
        if y >= START_Y and y <= START_Y + (VISIBLE - 1) * RECIPE_HEIGHT then
            videoChip:DrawSprite(vec2(1, y), logIcons, (i == selectedRecipeIndex) and 5 or 4, 0, color.white, color.clear)

            local slots = self:RecipeSlots(recipe)
            for k, slot in ipairs(slots) do
                local data = self:GetItemData(slot.name)
                if slot.kind == "ingredient" then
                    -- "+" entre ingredientes y "=" antes del resultado (cada uno por separado:
                    -- WrapText junta los espacios)
                    local nextKind = slots[k + 1] and slots[k + 1].kind
                    self:Tprint(videoChip, vec2(slot.x + 15, y), gameFont, nil, nil, nil, nextKind == "ingredient" and "+" or "=")
                elseif slot.kind == "tool" then
                    for dy = 0, 12, 2 do videoChip:SetPixel(vec2(106, y + dy), RECIPE_LINE) end
                end
                if data then
                    videoChip:DrawSprite(vec2(slot.x, y - 1), BD.sheets.items, data.spr[1], data.spr[2], color.white, color.clear)
                end
                if slot.kind == "ingredient" then
                    mark(slot.x, y, have(slot.name) >= slot.need)
                    if slot.need > 1 then
                        self:Tprint(videoChip, vec2(slot.x, y + 6), gameFontAlter1Shadow, nil, nil, nil, tostring(slot.need))
                    end
                elseif slot.kind == "tool" then
                    mark(slot.x, y, have(slot.name) > 0)
                end

                -- Cursor de ítem: cuatro esquinas alrededor del sprite, en la receta seleccionada
                if i == selectedRecipeIndex and k == math.max(1, math.min(#slots, itemIndex or 1)) then
                    selectedSlot = slot
                    local x0, y0, x1, y1 = slot.x - 2, y - 3, slot.x + 9, y + 8
                    for _, c in ipairs({{x0, y0, 1, 1}, {x1, y0, -1, 1}, {x0, y1, 1, -1}, {x1, y1, -1, -1}}) do
                        videoChip:DrawLine(vec2(c[1], c[2]), vec2(c[1] + c[3] * 2, c[2]), RECIPE_CURSOR)
                        videoChip:DrawLine(vec2(c[1], c[2]), vec2(c[1], c[2] + c[4] * 2), RECIPE_CURSOR)
                    end
                end
            end
        end
    end

    -- Flechas de scroll a la derecha si hay recetas fuera de la vista
    if scrollOffset > 0 then
        videoChip:FillTriangle(vec2(124, 2), vec2(122, 4), vec2(126, 4), color.white)
    end
    if scrollOffset < maxScrollOffset then
        videoChip:FillTriangle(vec2(122, 44), vec2(126, 44), vec2(124, 46), color.white)
    end

    -- Franja inferior: el hueco apuntado
    videoChip:DrawLine(vec2(2, 49), vec2(125, 49), RECIPE_LINE)
    if selectedSlot then
        local name = Lang:T(selectedSlot.name)
        local info, font = nil, gameFont
        if selectedSlot.kind == "ingredient" then
            local n = have(selectedSlot.name)
            info = n .. "/" .. selectedSlot.need
            font = (n >= selectedSlot.need) and gameFontAlter3 or gameFontAlter2
        elseif selectedSlot.kind == "tool" then
            info = Lang:T(have(selectedSlot.name) > 0 and "Tool: OK" or "Tool: none")
            font = (have(selectedSlot.name) > 0) and gameFontAlter3 or gameFontAlter2
        else
            local data = self:GetItemData(selectedSlot.name)
            info = data and self:ItemEffects(player, data) or nil
        end
        -- Nombre a la izquierda; la info a la derecha, recortada para no pisarlo
        local room = 30 - #name
        if info and room >= 3 then
            if #info > room then info = info:sub(1, room - 2) .. ".." end
            self:Tprint(videoChip, vec2(126 - #info * 4, 54), font, nil, nil, nil, info, nil, 32)
        end
        self:Tprint(videoChip, vec2(2, 54), gameFontAlter1, nil, nil, nil, name, nil, 32)
    end
end

---------------------------------------------------------------------------
-- SKILL SYSTEM UI

function Utils:PrintSkillTree(player, selectedSkillId, scrollOffset, skipClear)
    local skillSpr = BD.sheets.skills
    local guiSkillList = rom.User.SpriteSheets["Img/GUI/guiSkillList.png"]
    local guiSelectors = rom.User.SpriteSheets["Img/GUI/guiSelectors.png"]
    
    -- Only clear if not showing confirmation window
    if not skipClear then
        videoPrincipal:Clear(color.black)
    end
    
    -- Pintar fondo del skill tree
    videoPrincipal:DrawSprite(vec2(0, 0), guiSkillList, Lang.index, 0, color.white, color.clear)
    
    scrollOffset = scrollOffset or 0
    
    -- Pintar las skills de los 5 árboles (cada una en su treeColumn)
    for _, skillData in ipairs(BD.skills) do
        self:DrawSkillIcon(player, skillData, selectedSkillId, scrollOffset, guiSelectors, skillSpr)
    end
    
    -- Pintar info de la skill seleccionada
    if selectedSkillId then
        -- Find skill data directly from BD.skills
        local skillData = nil
        for _, skill in ipairs(BD.skills) do
            if skill.id == selectedSkillId then
                skillData = skill
                break
            end
        end
        
        if skillData then
            self:DrawSkillInfo(skillData, player)
        end
    end
end

-- Color del marco de skill aprendida por árbol: columna de guiSelectors en la fila 3
-- (1 naranja, 2 morado, 3 azul, 4 rosa, 5 verde)
local TREE_SELECTOR_COL = { physical = 1, rogue = 2, magic = 3, control = 4, survival = 5 }

function Utils:DrawSkillIcon(player, skillData, selectedSkillId, scrollOffset, guiSelectors, skillSpr)
    local col = skillData.treeColumn
    local row = skillData.gridRow - scrollOffset
    
    -- Solo pintar si está visible (filas 0-4)
    if row < 0 or row > 4 then return end
    
    -- Posiciones base
    local selectorX = 1 + (col * 12)
    local selectorY = 1 + (row * 12)
    local iconX = 3 + (col * 12)
    local iconY = 3 + (row * 12)
    
    -- Aprendida / aprendible: la misma regla que al pulsar Z (Skill:CanLearnSkill),
    -- que exige la cadena entera de skills previas hasta la primera del árbol
    local isLearned = Skill:IsLearned(player, skillData.id)
    local canLearn = isLearned or Skill:CanLearnSkill(player, skillData.id)

    -- Determine icon color based on state
    local iconColor
    if isLearned then
        iconColor = color.white  -- Learned: full color
    elseif canLearn then
        iconColor = color.white  -- Can learn: full color (colored border differentiates learned)
    else
        iconColor = color.gray  -- Cannot learn: gray (darker but still visible)
    end
    
    -- Draw skill icon
    videoPrincipal:DrawSprite(
        vec2(iconX, iconY),
        skillSpr,
        skillData.spriteX, skillData.spriteY,
        iconColor, color.clear
    )
    
    -- Draw colored selector ONLY if learned
    if isLearned then
        local selectorCol = TREE_SELECTOR_COL[skillData.tree] or 1
        videoPrincipal:DrawSprite(
            vec2(selectorX, selectorY),
            guiSelectors,
            selectorCol, 3,
            color.white, color.clear
        )
    end
    
    -- Draw cursor if this is the selected skill
    if selectedSkillId == skillData.id then
        videoPrincipal:DrawSprite(
            vec2(selectorX, selectorY),
            guiSelectors,
            0, 3,
            color.white, color.clear
        )
    end
end

function Utils:DrawSkillInfo(skillData, player)
    local guiIcons = rom.User.SpriteSheets["Img/Icons/guiIcons.png"]
    
    -- Name (66, 8)
    self:Tprint(videoPrincipal, vec2(66, 8), gameFontAlter1, nil, nil, nil, skillData.name)
    
    -- Available skill points (114, 0 for 1 digit / 110, 0 for 2 digits)
    local pointsStr = tostring(player.skillPoints)
    local pointsX = #pointsStr == 1 and 114 or 110
    self:Tprint(videoPrincipal, vec2(pointsX, 0), gameFontAlter1, nil, nil, nil, pointsStr)
    
    -- Description (66, 24) - NO "DESCRIPTION" title, it's already in the UI base
    -- maxWidth=15 chars (62 pixels / 4 pixels per char)
    self:Tprint(videoPrincipal, vec2(66, 24), gameFont, nil, nil, nil, skillData.description, nil, 15)
    
    -- Mana cost (114, 16 for 1 digit / 110, 16 for 2 digits)
    if skillData.type == "active" then
        local costStr = tostring(skillData.manaCost)
        local costX = #costStr == 1 and 114 or 110
        -- Only number, icon is already in UI base
        self:Tprint(videoPrincipal, vec2(costX, 16), gameFontAlter1, nil, nil, nil, costStr)
    end

    -- Coste en puntos de skill (abajo del panel), solo si aún no está aprendida
    local learned = false
    for _, id in ipairs(player.skills) do
        if id == skillData.id then learned = true break end
    end
    if not learned then
        local cost = skillData.skillCost or 1
        self:Tprint(videoPrincipal, vec2(66, 56), gameFontAlter1, nil, nil, nil, Lang:F(cost > 1 and "Cost: %s pts" or "Cost: %s pt", cost))
    end
end

-- Pantalla de combate (encima del fondo). Hasta 3 enemigos repartidos cada 40 px:
-- corazón y HP en y=15, sprite 16x16 en y=25 (los pies en y=40, sobre el suelo del fondo)
-- e iconos de estado en y=43. La zona libre entre las dos barras del HUD es y=13..52.
-- targetIndex: enemigo apuntado (flechas parpadeantes a los lados) o nil si no se está eligiendo.
-- Ojo: la barra de estados del HUD (guiPlayerConstants) tapa y=0..12 y se pinta después,
-- así que nada del combate puede ir por encima de y=13.
local CURSOR_COLOR = Color(249, 194, 43)   -- amarillo de Resurrect 64
local HIT_TINT = Color(255, 70, 70)
Utils.ENEMY_Y = 33   -- y del sprite del enemigo (y del NPC en escena): pies (fila 14-15) en el suelo del fondo (y~47)

function Utils:PrintCombatScreen(player, enemies, enemyFrame, targetIndex, enemySpr)
    -- Don't clear - background is already drawn in update()
    local n = #enemies
    if n == 0 then return end

    local blink = math.floor(gdt.CPU0.Time * 4) % 2 == 0
    local maxStatus = (n > 1) and 3 or 6   -- con varios enemigos, 3 iconos (30 px) para no pisar al vecino

    for i, enemy in ipairs(enemies) do
        local x = self:EnemySlotX(i, n)
        local y = self.ENEMY_Y

        if enemy.health > 0 then
            -- Sprite: tinte de la variante; al recibir un golpe, rojo y temblor de 1 px
            local tint = color.white
            if enemy.tint then
                tint = Color(enemy.tint[1], enemy.tint[2], enemy.tint[3])
            end
            local sx = x
            if enemy.hitTimer and enemy.hitTimer > 0 then
                tint = HIT_TINT
                sx = x + ((math.floor(enemy.hitTimer * 30) % 2 == 0) and 1 or -1)
            end
            videoPrincipal:DrawSprite(vec2(sx, y), enemySpr, (enemy.spriteCol or 0) + enemyFrame, enemy.spriteRow, tint, color.clear)

            -- Corazón y HP encima del sprite (y-9) y, sobre ellos, buffs y debuffs (y-17 = 16,
            -- justo bajo la barra de estados del jugador)
            videoPrincipal:DrawSprite(vec2(x - 4, y - 9), guiIcons, 0, 0, color.white, color.clear)
            self:Tprint(videoPrincipal, vec2(x + 4, y - 9), gameFont, nil, nil, nil, tostring(enemy.health))
            self:DrawEnemyStatusRow(enemy, x - 4, y - 17, maxStatus)

            -- Objetivo: "> sprite <", dos flechas de 4x8 px a 2 px del sprite, centradas en su altura.
            -- Columna k (0 = la más lejana): alto 8 - 2k. Con 3 enemigos (x = 16, 56, 96) caben sin tocarse.
            if targetIndex == i and blink then
                for k = 0, 3 do
                    local y0, y1 = y + 4 + k, y + 11 - k
                    videoPrincipal:FillRect(vec2(x - 6 + k, y0), vec2(x - 6 + k, y1), CURSOR_COLOR)
                    videoPrincipal:FillRect(vec2(x + 21 - k, y0), vec2(x + 21 - k, y1), CURSOR_COLOR)
                end
            end
        end

        -- Número flotante (daño en rojo, curación en verde): sube unos 8 px mientras dura,
        -- sobre el sprite (de y+8 a y), siempre por debajo de la barra del HUD
        -- Se pinta también si el enemigo acaba de morir, para ver el golpe final
        if enemy.popup then
            local p = enemy.popup
            local rise = math.min(8, math.floor((0.9 - p.timer) * 9))
            local txt = p.heal and ("+"..p.text) or Lang:T(p.text)
            local font = p.heal and gameFontAlter3 or gameFontAlter2
            self:Tprint(videoPrincipal, vec2(x + 8 - #txt * 2, self.ENEMY_Y + 8 - rise), font, nil, nil, nil, txt)
        end
    end
end

-- Fila de iconos de estado de un enemigo: primero buffs y luego debuffs, en orden alfabético
-- (estable entre ticks). Turnos restantes en (+5,+4); 999 = permanente, sin número.
function Utils:DrawEnemyStatusRow(enemy, posX, posY, maxIcons)
    local CombatSystem = require("/Scripts/Core/CombatSystem.lua")
    local list = {}
    for _, group in ipairs({enemy.buffs or {}, enemy.debuffs or {}}) do
        local names = {}
        for name, turns in pairs(group) do
            if turns > 0 then table.insert(names, name) end
        end
        table.sort(names)
        for _, name in ipairs(names) do
            table.insert(list, {name = name, turns = group[name]})
        end
    end

    for k, s in ipairs(list) do
        if k > maxIcons then break end
        local statusData = CombatSystem.StatusEffects[s.name]
        if statusData then
            local ix = posX + (k - 1) * 10
            videoPrincipal:DrawSprite(vec2(ix, posY), statusIcons,
                statusData.sprite[1], statusData.sprite[2], color.white, color.clear)
            if s.turns < 999 then
                self:Tprint(videoPrincipal, vec2(ix + 5, posY + 4), gameFontAlter1, nil, nil, nil, tostring(s.turns))
            end
        end
    end
end

-- x del enemigo i de n en la pantalla de combate (sprite 16x16 en y=ENEMY_Y).
-- n cuenta también los muertos, que no se quitan de la lista.
function Utils:EnemySlotX(i, n)
    return math.floor(56 + (i - (n + 1) / 2) * 40)
end

---------------------------------------------------------------------------
-- Efectos de skill (vfxSprites.png, celdas 16x16, 4 frames seguidos por efecto)
-- Sobre un enemigo: se pintan encima de su sprite (x, ENEMY_Y).
-- Propios: franja de chispas justo encima del HUD inferior (y 41..52) y una
-- etiqueta centrada en y=45 con la cura (+N, verde) y el buff ganado (icono + nombre).

local VFX = {
    slash = {col = 0, row = 0},  -- tajo
    smash = {col = 4, row = 0},  -- impacto
    stab  = {col = 8, row = 0},  -- estocada
    fire  = {col = 0, row = 1},  -- explosión
    bolt  = {col = 4, row = 1},  -- rayo
    ice   = {col = 8, row = 1},  -- esquirlas de hielo
    fog   = {col = 12, row = 1}, -- espiral (control)
    aura  = {col = 0, row = 2},  -- chispas que suben (propio, se tiñe)
    heal  = {col = 4, row = 2},  -- cruces verdes (propio)
}
local VFX_FRAME_TIME = 0.08      -- golpe sobre enemigo: 4 frames = 0,32 s
local SELF_FRAME_TIME = 0.1      -- franja propia: bucle de 4 frames
local SELF_DURATION = 1.2

local activeVfx = {}             -- {name, x, y, t, tint}
local selfVfx = nil              -- {name, t, tint, heal, buff}

local function VfxTint(skillData)
    local t = skillData.vfxTint
    if t then return Color(t[1], t[2], t[3]) end
    return color.white
end

-- Efecto de una skill: vfx explícito o uno según su tipo
local function VfxName(skillData)
    if skillData.vfx and VFX[skillData.vfx] then return skillData.vfx end
    if skillData.target == "self" then return skillData.healPercent and "heal" or "aura" end
    if skillData.damageType == "physical" then return "slash" end
    if skillData.damageType == "magical" then return "fire" end
    return "fog"
end

-- Lanza los efectos de una skill ya resuelta.
-- enemies: lista completa del combate; targets: los enemigos a los que se lanzó;
-- healAmount: vida recuperada (o nil).
function Utils:SpawnSkillVfx(skillData, enemies, targets, healAmount)
    if not skillData then return end
    local name, tint = VfxName(skillData), VfxTint(skillData)
    Sound:Seq("skill_" .. name)

    if skillData.target == "self" then
        selfVfx = {name = name, t = 0, tint = tint, heal = healAmount, buff = skillData.applyBuff}
        return
    end

    local n = #enemies
    for _, target in ipairs(targets or {}) do
        for i, e in ipairs(enemies) do
            if e == target then
                table.insert(activeVfx, {name = name, x = self:EnemySlotX(i, n), y = self.ENEMY_Y, t = 0, tint = tint})
            end
        end
    end
end

function Utils:ClearVfx()
    activeVfx = {}
    selfVfx = nil
end

-- Avanza los temporizadores (siempre, aunque haya un menú encima)
function Utils:UpdateVfx(dt)
    for i = #activeVfx, 1, -1 do
        local v = activeVfx[i]
        v.t = v.t + dt
        if v.t >= VFX_FRAME_TIME * 4 then table.remove(activeVfx, i) end
    end
    if selfVfx then
        selfVfx.t = selfVfx.t + dt
        if selfVfx.t >= SELF_DURATION then selfVfx = nil end
    end
end

-- Pinta los efectos en video1 (después del combate y antes del HUD)
function Utils:DrawVfx()
    for _, v in ipairs(activeVfx) do
        local def = VFX[v.name]
        local frame = math.min(3, math.floor(v.t / VFX_FRAME_TIME))
        videoPrincipal:DrawSprite(vec2(v.x, v.y), vfxSpr, def.col + frame, def.row, v.tint, color.clear)
    end

    if selfVfx then
        local def = VFX[selfVfx.name]
        local base = math.floor(selfVfx.t / SELF_FRAME_TIME)
        -- 8 copias a lo ancho, cada una desfasada, para que no se vea la repetición
        for k = 0, 7 do
            local frame = (base + k * 3) % 4
            videoPrincipal:DrawSprite(vec2(k * 16, 37), vfxSpr, def.col + frame, def.row, selfVfx.tint, color.clear)
        end

        -- Etiqueta centrada: "+N" en verde y, si hay buff, su icono y nombre en amarillo
        local CombatSystem = require("/Scripts/Core/CombatSystem.lua")
        local healTxt = selfVfx.heal and ("+"..selfVfx.heal) or nil
        local buffData = selfVfx.buff and CombatSystem.StatusEffects[selfVfx.buff] or nil
        local buffName = buffData and Lang:T(buffData.name) or ""
        local width = 0
        if healTxt then width = width + #healTxt * 4 end
        if buffData then width = width + (healTxt and 4 or 0) + 10 + #buffName * 4 end
        local x = 64 - math.floor(width / 2)
        if healTxt then
            self:Tprint(videoPrincipal, vec2(x, 45), gameFontAlter3, nil, nil, nil, healTxt)
            x = x + #healTxt * 4 + 4
        end
        if buffData then
            videoPrincipal:DrawSprite(vec2(x, 44), statusIcons, buffData.sprite[1], buffData.sprite[2], color.white, color.clear)
            self:Tprint(videoPrincipal, vec2(x + 10, 45), gameFontAlter1, nil, nil, nil, buffName)
        end
    end
end

-- video3 mientras se elige objetivo: nombre, vida y controles
function Utils:PrintTargetSelection(enemy)
    videoOptions:Clear(color.black)
    if not enemy then return end
    self:Tprint(videoOptions, vec2(2, 2), gameFont, logIcons, 5, 0, "Choose target")
    self:Tprint(videoOptions, vec2(2, 10), gameFontAlter1, nil, nil, nil, "< "..Lang:T(enemy.name).." >")
    videoOptions:DrawSprite(vec2(2, 18), guiIcons, 0, 0, color.white, color.clear)
    self:Tprint(videoOptions, vec2(12, 18), gameFont, nil, nil, nil, enemy.health.."/"..enemy.maxHealth)
    self:Tprint(videoOptions, vec2(2, 26), gameFont, nil, nil, nil, "Z: OK  X: Back")
end

-- video3 mientras el juego espera Z para seguir: botón Z parpadeante y "Continue"
---------------------------------------------------------------------------
-- NPCs y tienda (guiTrader: celda 0 = pantalla de la tienda, celda 1 = placas del NPC)

local guiTrader = rom.User.SpriteSheets["Img/GUI/guiTrader.png"]
local TAB_FILL = Color(62, 53, 70)        -- fondo de la pestaña activa (#3e3546)
local TAB_CURSOR = Color(249, 194, 43)    -- marco amarillo de la pestaña con el cursor
local TAB_OFF = Color(140, 140, 140)      -- texto de la pestaña inactiva
local SOLD_OUT = Color(60, 60, 60)        -- ítem agotado en la rejilla de compra
local SOLD_OUT_X = Color(232, 59, 59)     -- aspa roja sobre el agotado (#e83b3b)

-- Primeras maxLines líneas de un texto partido a maxChars caracteres
local function WrappedLines(self, text, maxChars, maxLines)
    local lines = {}
    for line in self:WrapText(text or "", maxChars):gmatch("[^\n]+") do
        if #lines >= maxLines then break end
        table.insert(lines, line)
    end
    return lines
end

-- NPC de la escena encima del fondo (video1), como un enemigo en combate: sprite en
-- (56,ENEMY_Y), con los pies en el suelo. Arriba, bajo la barra del HUD (y=13..23), tres placas
-- de guiTrader celda 1: tu oro (x 0..28, moneda en 3), el nombre centrado (x 30..97) y el oro
-- del NPC (x 99..127, moneda en 102). Tu oro en blanco y el suyo en amarillo.
-- Va antes del HUD (guiPlayerConstants), que se pinta encima.
function Utils:PrintNpcScene(npc, npcGold, playerGold, frame)
    videoPrincipal:DrawSprite(vec2(0, 0), guiTrader, 1, 0, color.white, color.clear)
    videoPrincipal:DrawSprite(vec2(56, self.ENEMY_Y), BD.sheets.npcs, npc.spriteCol + frame, npc.spriteRow, color.white, color.clear)
    -- Nombre centrado en x=64 (4 px por carácter)
    local npcName = Lang:T(npc.name)
    self:Tprint(videoPrincipal, vec2(64 - #npcName * 2, 16), gameFontAlter1, nil, nil, nil, npcName)
    self:Tprint(videoPrincipal, vec2(11, 16), gameFont, nil, nil, nil, tostring(playerGold))
    self:Tprint(videoPrincipal, vec2(110, 16), gameFontAlter1, nil, nil, nil, tostring(npcGold))
end

-- Pantalla de la tienda (video1, tapa el HUD).
--   state: gameState.trader (tab, index, onTabs, scroll, popup)
--   list: Trader:GetList de la pestaña ({name, price, data, owned, left})
--   Al comprar, las celdas muestran las unidades que quedan (left; las fijas no) y las
--   agotadas salen oscuras con un aspa roja; en el panel, "Sold out" en vez del precio.
--   Rejilla 5x3 de celdas de 13 px: ítem en (2+col*13, 14+fila*13), selector en (col*13, 12+fila*13).
--   Panel derecho: retrato (70,8), nombre (89,8), oro del NPC (97,17), ítem (70,29),
--   descripción (70,36) en 2 líneas de 14, precio (78,54) y "xN" que tienes (borde x=126).
--   Pie: "You" (3,55), tu oro (25,55), +N/-N (43,55) y flechas de scroll (x 60..64).
function Utils:PrintTraderScreen(player, state, npc, npcGold, list, frame)
    videoPrincipal:Clear(color.black)
    videoPrincipal:DrawSprite(vec2(0, 0), guiTrader, 0, 0, color.white, color.clear)

    local selling = state.tab == "sell"

    -- Pestañas BUY / SELL: la activa con fondo y texto amarillo
    if selling then
        videoPrincipal:FillRect(vec2(34, 1), vec2(64, 11), TAB_FILL)
    else
        videoPrincipal:FillRect(vec2(1, 1), vec2(31, 11), TAB_FILL)
    end
    local buyTab, sellTab = Lang:T("BUY"), Lang:T("SELL")
    self:Tprint(videoPrincipal, vec2(17 - #buyTab * 2, 3), selling and gameFont or gameFontAlter1, nil, nil, nil, buyTab, selling and TAB_OFF or nil)
    self:Tprint(videoPrincipal, vec2(49 - #sellTab * 2, 3), selling and gameFontAlter1 or gameFont, nil, nil, nil, sellTab, (not selling) and TAB_OFF or nil)
    if state.onTabs and math.floor(gdt.CPU0.Time * 3) % 2 == 0 then
        if selling then
            videoPrincipal:DrawRect(vec2(33, 0), vec2(65, 12), TAB_CURSOR)
        else
            videoPrincipal:DrawRect(vec2(0, 0), vec2(32, 12), TAB_CURSOR)
        end
    end

    -- Rejilla de ítems. Gris si no se puede pagar (tú al comprar, el NPC al vender).
    local cols, rows = 5, 3
    for row = 0, rows - 1 do
        for col = 0, cols - 1 do
            local entry = list[(row + state.scroll) * cols + col + 1]
            if entry then
                local pos = vec2(2 + col * 13, 14 + row * 13)
                local affordable = (selling and npcGold >= entry.price) or (not selling and player.gold >= entry.price)
                local soldOut = not selling and entry.left == 0
                videoPrincipal:DrawSprite(pos, BD.sheets.items, entry.data.spr[1], entry.data.spr[2],
                    soldOut and SOLD_OUT or (affordable and color.white or color.gray), color.clear)
                if soldOut then
                    videoPrincipal:DrawLine(pos + vec2(1, 1), pos + vec2(7, 7), SOLD_OUT_X)
                    videoPrincipal:DrawLine(pos + vec2(7, 1), pos + vec2(1, 7), SOLD_OUT_X)
                end
                local count = selling and entry.owned or entry.left
                if count and count > (selling and 1 or 0) then
                    self:Tprint(videoPrincipal, pos + vec2(count < 10 and 6 or 2, 4),
                        gameFontAlter1Shadow, nil, nil, nil, tostring(count))
                end
            end
        end
    end

    -- Cursor en la rejilla (en las pestañas parpadea su marco)
    local selected = list[state.index]
    if selected and not state.onTabs then
        local i = state.index - 1
        local screenRow = math.floor(i / cols) - state.scroll
        if screenRow >= 0 and screenRow < rows then
            videoPrincipal:DrawSprite(vec2((i % cols) * 13, 12 + screenRow * 13), guiSelectors, 0, 0, color.white, color.clear)
        end
    end

    -- Flechas de scroll en el pie si hay filas ocultas
    local totalRows = math.ceil(#list / cols)
    if state.scroll > 0 then
        videoPrincipal:FillTriangle(vec2(62, 55), vec2(60, 57), vec2(64, 57), color.white)
    end
    if totalRows > state.scroll + rows then
        videoPrincipal:FillTriangle(vec2(60, 59), vec2(64, 59), vec2(62, 61), color.white)
    end

    -- Panel del comerciante
    videoPrincipal:DrawSprite(vec2(70, 8), BD.sheets.npcs, npc.spriteCol + frame, npc.spriteRow, color.white, color.clear)
    self:Tprint(videoPrincipal, vec2(89, 8), gameFontAlter1, nil, nil, nil, npc.name)
    self:Tprint(videoPrincipal, vec2(97, 17), gameFontAlter1, nil, nil, nil, tostring(npcGold))

    -- Ítem seleccionado
    if selected then
        local data = selected.data
        local desc = self:ItemEffects(player, data) or Lang:T(data.description)
        self:Tprint(videoPrincipal, vec2(70, 29), gameFontAlter1, nil, nil, nil, self:ItemLabel(player, selected.name):sub(1, 14))
        for n, line in ipairs(WrappedLines(self, desc, 14, 2)) do
            self:Tprint(videoPrincipal, vec2(70, 29 + n * 7), gameFont, nil, nil, nil, line)
        end

        -- Precio (rojo si quien paga no llega) y cuántos tienes
        local canPay = (selling and npcGold >= selected.price) or (not selling and player.gold >= selected.price)
        if not selling and selected.left == 0 then
            self:Tprint(videoPrincipal, vec2(78, 54), gameFontAlter2, nil, nil, nil, "Sold out")
        else
            self:Tprint(videoPrincipal, vec2(78, 54), canPay and gameFontAlter1 or gameFontAlter2, nil, nil, nil, tostring(selected.price))
        end
        local owned = "x"..(player.inventory[selected.name] or 0)
        self:Tprint(videoPrincipal, vec2(126 - #owned * 4, 54), gameFont, nil, nil, nil, owned)
    else
        local msg = Lang:T(selling and "Nothing he wants to buy." or "Sold out.")
        for n, line in ipairs(WrappedLines(self, msg, 14, 3)) do
            self:Tprint(videoPrincipal, vec2(70, 22 + n * 7), gameFont, nil, nil, nil, line)
        end
    end

    -- Pie: tu oro y el último cambio (+N verde al vender, -N rojo al comprar)
    self:Tprint(videoPrincipal, vec2(3, 55), gameFont, nil, nil, nil, "You")
    self:Tprint(videoPrincipal, vec2(25, 55), gameFontAlter1, nil, nil, nil, tostring(player.gold))
    if state.popup and state.popup.timer > 0 then
        local amount = state.popup.amount
        self:Tprint(videoPrincipal, vec2(43, 55), amount >= 0 and gameFontAlter3 or gameFontAlter2,
            nil, nil, nil, (amount >= 0 and "+" or "")..amount)
    end
end

-- Ayuda de la tienda en video3: Z compra o vende, X sale, arriba cambia de pestaña
function Utils:PrintTraderHint(state)
    videoOptions:Clear(color.black)
    videoOptions:DrawSprite(vec2(2, 1), guiButtons, 4, 0, color.white, color.clear)
    self:Tprint(videoOptions, vec2(16, 4), gameFont, nil, nil, nil, state.tab == "sell" and "Sell" or "Buy")
    videoOptions:DrawSprite(vec2(2, 15), guiButtons, 5, 0, color.white, color.clear)
    self:Tprint(videoOptions, vec2(16, 18), gameFont, nil, nil, nil, "Leave")
    self:Tprint(videoOptions, vec2(2, 29), gameFont, nil, nil, nil, state.onTabs and "L/R: tabs" or "Up: tabs")
end

function Utils:PrintContinueHint()
    videoOptions:Clear(color.black)
    if math.floor(gdt.CPU0.Time * 2) % 2 == 0 then
        videoOptions:DrawSprite(vec2(2, 1), guiButtons, 4, 0, color.white, color.clear)
    end
    self:Tprint(videoOptions, vec2(16, 4), gameFont, nil, nil, nil, "Continue")
end

---------------------------------------------------------------------------
-- Mapa del mundo (tecla M). Los datos y la navegacion estan en WorldMap; aqui solo se pinta.
--   Capas: arte del mapa (128x64), niebla (celdas de 8x8), caminos punteados, iconos (8x8,
--   centrados en x,y), marcador del jugador, esquinas del cursor y rotulos.
local MAP_KNOWN_TINT = Color(120, 120, 120)  -- lugar revelado pero no visitado
local MAP_CURSOR = Color(249, 194, 43)
local MAP_LABEL_BG = Color(0, 0, 0)

-- Rotulo con fondo negro (el texto ya traducido); x se ajusta para que quepa en pantalla
local function MapLabel(self, x, y, txt)
    local w = #txt * 4
    x = math.max(1, math.min(127 - w, x))
    videoPrincipal:FillRect(vec2(x - 1, y - 1), vec2(x + w, y + 6), MAP_LABEL_BG)
    self:Tprint(videoPrincipal, vec2(x, y), gameFont, nil, nil, nil, txt, color.white, 32)
end

-- Fila de un icono de lugar en C1MapIcons: 0-31 en la fila 0 y desde 32 en la fila 2
-- (la fila 1 es la de "?", el marcador y la niebla)
local function MapIconRow(icon)
    return icon < 32 and 0 or 1 + math.floor(icon / 32)
end

function Utils:PrintMap(WorldMap, flags, place)
    local view = WorldMap.view
    local map = view and WorldMap:GetMap(view.map)
    if not map then return end
    local icons = BD.sheets.mapIcons
    videoPrincipal:Clear(color.black)
    videoPrincipal:DrawSprite(vec2(0, 0), BD.sheets.maps[map.sheet], map.col, 0, color.white, color.clear)

    -- Niebla: celda tapada si su lugar no esta visitado; borde si toca una despejada
    local base = (map.fog == "dark") and 5 or 2
    for cy = 0, 7 do
        for cx = 0, 15 do
            if not WorldMap:FogClear(flags, map, cx, cy) then
                local edge = WorldMap:FogClear(flags, map, cx - 1, cy) or WorldMap:FogClear(flags, map, cx + 1, cy)
                    or WorldMap:FogClear(flags, map, cx, cy - 1) or WorldMap:FogClear(flags, map, cx, cy + 1)
                local col = edge and (base + 2) or (base + (cx + cy) % 2)
                videoPrincipal:DrawSprite(vec2(cx * 8, cy * 8), icons, col, 1, color.white, color.clear)
            end
        end
    end

    -- Estado de cada nodo (una sola vez por frame)
    local states, byId = {}, {}
    for i, node in ipairs(map.nodes) do
        states[i] = WorldMap:State(flags, map, node)
        byId[node.id] = i
    end

    -- Caminos punteados entre dos lugares visibles, sin pisar los iconos
    local pathColor = map.path and Color(map.path[1], map.path[2], map.path[3]) or color.white
    for _, link in ipairs(map.links) do
        local ia, ib = byId[link[1]], byId[link[2]]
        if ia and ib and states[ia] and states[ib] then
            local a, b = map.nodes[ia], map.nodes[ib]
            local dx, dy = b.x - a.x, b.y - a.y
            local len = math.sqrt(dx * dx + dy * dy)
            local d = 6
            while d < len - 5 do
                local t = d / len
                videoPrincipal:SetPixel(vec2(math.floor(a.x + dx * t + 0.5), math.floor(a.y + dy * t + 0.5)), pathColor)
                d = d + 2
            end
        end
    end

    -- Iconos: visitado tal cual, revelado oscurecido, cercano como "?"
    for i, node in ipairs(map.nodes) do
        local state = states[i]
        local pos = vec2(node.x - 4, node.y - 4)
        if state == "visited" then
            videoPrincipal:DrawSprite(pos, icons, node.icon % 32, MapIconRow(node.icon), color.white, color.clear)
        elseif state == "known" then
            videoPrincipal:DrawSprite(pos, icons, node.icon % 32, MapIconRow(node.icon), MAP_KNOWN_TINT, color.clear)
        elseif state == "near" then
            videoPrincipal:DrawSprite(pos, icons, 0, 1, color.white, color.clear)
        end
    end

    -- Marcador del jugador (con bote) encima de su lugar
    local here = WorldMap:PlayerIndex(view.map, place)
    if here then
        local node = map.nodes[here]
        local bob = math.floor(gdt.CPU0.Time * 3) % 2
        videoPrincipal:DrawSprite(vec2(node.x - 4, node.y - 13 + bob), icons, 1, 1, color.white, color.clear)
    end

    -- Cursor: cuatro esquinas alrededor del icono
    local cur = map.nodes[view.cursor]
    if cur then
        local x0, y0, x1, y1 = cur.x - 6, cur.y - 6, cur.x + 5, cur.y + 5
        for _, c in ipairs({{x0, y0, 1, 1}, {x1, y0, -1, 1}, {x0, y1, 1, -1}, {x1, y1, -1, -1}}) do
            videoPrincipal:DrawLine(vec2(c[1], c[2]), vec2(c[1] + c[3] * 2, c[2]), MAP_CURSOR)
            videoPrincipal:DrawLine(vec2(c[1], c[2]), vec2(c[1], c[2] + c[4] * 2), MAP_CURSOR)
        end
    end

    -- Rotulos: nombre del mapa abajo a la izquierda; nombre del lugar apuntado junto a el
    MapLabel(self, 1, 57, Lang:T(map.name))
    if cur and states[view.cursor] then
        local name = (states[view.cursor] == "near") and "???" or Lang:T(cur.name)
        local y = (cur.y < 46) and (cur.y + 8) or (cur.y - 14)
        MapLabel(self, cur.x - #name * 2, y, name)
    end
end

-- Ayuda del mapa en video3: Z entra (si el lugar tiene mapa y esta visitado), X vuelve o cierra,
-- y el estado del lugar apuntado
-- travel: "go" (Z viaja a ese lugar), "no" (tiene viaje pero ahora no se puede) o nil
function Utils:PrintMapHint(WorldMap, flags, place, travel)
    videoOptions:Clear(color.black)
    local view = WorldMap.view
    local map = view and WorldMap:GetMap(view.map)
    local node = map and map.nodes[view.cursor]
    if not node then return end
    if (node.zoom and WorldMap:IsVisited(flags, node)) or travel == "go" then
        videoOptions:DrawSprite(vec2(2, 1), guiButtons, 4, 0, color.white, color.clear)
        self:Tprint(videoOptions, vec2(16, 4), gameFont, nil, nil, nil, node.zoom and "Enter" or "Travel")
    end
    videoOptions:DrawSprite(vec2(2, 15), guiButtons, 5, 0, color.white, color.clear)
    local xText = Lang:T(map.parent and "Back" or "Close")
    self:Tprint(videoOptions, vec2(16, 18), gameFont, nil, nil, nil, xText)
    -- A: diario de misiones, en la misma fila que X (cabe en los 94 px de las opciones)
    local ax = 22 + #xText * 4
    videoOptions:DrawSprite(vec2(ax, 15), guiButtons, 1, 0, color.white, color.clear)
    self:Tprint(videoOptions, vec2(ax + 14, 18), gameFont, nil, nil, nil, "Quests")
    local state = WorldMap:State(flags, map, node)
    local status
    if WorldMap:PlayerIndex(view.map, place) == view.cursor then
        status = "You are here"
    elseif travel == "no" then
        status = "Can't travel now"
    elseif state == "visited" then
        status = "Visited"
    elseif state == "known" then
        status = "Not visited"
    else
        status = "Unexplored"
    end
    self:Tprint(videoOptions, vec2(2, 29), gameFont, nil, nil, nil, status)
end

-- Diario de misiones (A en el mapa), en video1.
--   quests: lista de Chapters:Quests ({name, state, hint, place, reward}); index: la seleccionada;
--   scroll: primera fila.
-- Titulo en y=1, 4 filas de 8 px desde y=10 (marcador de opcion del log y nombre en x=11: blanco si
-- esta abierta, verde con check en x=119 si esta hecha y rojo con cruz si ha fallado), raya en y=43
-- y la pista en 2 lineas de 31 en y=46 y 53 (con un marcador de mapa en x=119 si tiene lugar).
Utils.QUEST_ROWS = 4
local QUEST_GREY = Color(155, 171, 178)
local QUEST_FONT = { done = gameFontAlter3, failed = gameFontAlter2 }

function Utils:PrintQuests(quests, index, scroll)
    videoPrincipal:Clear(color.black)
    local title = Lang:T("Quests")
    self:Tprint(videoPrincipal, vec2(64 - #title * 2, 1), gameFontAlter1, nil, nil, nil, title)
    if #quests == 0 then
        local msg = Lang:T("No quests yet.")
        self:Tprint(videoPrincipal, vec2(64 - #msg * 2, 28), gameFont, nil, nil, nil, msg, QUEST_GREY)
        return
    end
    for row = 1, self.QUEST_ROWS do
        local i = scroll + row
        local q = quests[i]
        if not q then break end
        local y = 10 + (row - 1) * 8
        videoPrincipal:DrawSprite(vec2(1, y - 1), logIcons, i == index and 5 or 4, 0, color.white, color.clear)
        local name = Lang:T(q.name):sub(1, 26)
        self:Tprint(videoPrincipal, vec2(11, y), QUEST_FONT[q.state] or gameFont, nil, nil, nil, name)
        if q.state == "done" then
            videoPrincipal:DrawSprite(vec2(119, y - 1), guiIcons, 0, 2, color.white, color.clear)
        elseif q.state == "failed" then
            videoPrincipal:DrawSprite(vec2(119, y - 1), guiIcons, 1, 2, color.white, color.clear)
        end
    end
    -- Flechas si hay mas filas arriba o abajo
    if scroll > 0 then
        videoPrincipal:FillTriangle(vec2(124, 9), vec2(122, 11), vec2(126, 11), color.white)
    end
    if #quests > scroll + self.QUEST_ROWS then
        videoPrincipal:FillTriangle(vec2(122, 39), vec2(126, 39), vec2(124, 41), color.white)
    end
    videoPrincipal:DrawLine(vec2(2, 43), vec2(125, 43), Color(62, 53, 70))
    local q = quests[index]
    if q and q.hint then
        local tint = q.state ~= "open" and QUEST_GREY or nil
        for n, line in ipairs(WrappedLines(self, Lang:T(q.hint), 31, 2)) do
            self:Tprint(videoPrincipal, vec2(2, 39 + n * 7), gameFont, nil, nil, nil, line, tint, 32)
        end
    end
end

-- Pista del diario en video3: Z ve el lugar de la mision en el mapa (si lo tiene),
-- X vuelve, A tambien (al mapa), y el recuento de misiones
function Utils:PrintQuestsHint(quest, openCount, doneCount)
    videoOptions:Clear(color.black)
    if quest and quest.place then
        videoOptions:DrawSprite(vec2(2, 1), guiButtons, 4, 0, color.white, color.clear)
        self:Tprint(videoOptions, vec2(16, 4), gameFont, nil, nil, nil, "See on map")
    end
    videoOptions:DrawSprite(vec2(2, 15), guiButtons, 5, 0, color.white, color.clear)
    self:Tprint(videoOptions, vec2(16, 18), gameFont, nil, nil, nil, "Back")
    videoOptions:DrawSprite(vec2(64, 15), guiButtons, 1, 0, color.white, color.clear)
    self:Tprint(videoOptions, vec2(78, 18), gameFont, nil, nil, nil, "Map")
    self:Tprint(videoOptions, vec2(2, 29), gameFont, nil, nil, nil,
        Lang:F("Open: %s  Done: %s", openCount, doneCount))
end

-- Recompensa de la mision seleccionada, en video2 (el log) mientras el diario esta abierto.
-- Fila 0: rotulo (amarillo "Reward", verde "Received" o rojo "Lost") y, a la derecha, EXP y oro.
-- Filas y=8, 16 y 24: los items (icono 8x8 y nombre; los repetidos, con "x2").
function Utils:PrintQuestReward(quest)
    videoLogs:Clear(color.black)
    if not quest then return end
    local reward = quest.reward
    local label, font = "Reward:", gameFontAlter1
    if quest.state == "done" then
        label, font = "Received:", gameFontAlter3
    elseif quest.state == "failed" then
        label, font = "Lost:", gameFontAlter2
    end
    self:Tprint(videoLogs, vec2(1, 1), font, nil, nil, nil, label)
    if not reward then
        self:Tprint(videoLogs, vec2(1, 10), gameFont, nil, nil, nil, "Unknown", QUEST_GREY)
        return
    end
    -- EXP y oro alineados a la derecha
    local x = 127
    if reward.gold > 0 then
        local g = tostring(reward.gold)
        x = x - #g * 4
        self:Tprint(videoLogs, vec2(x, 1), gameFontAlter1, nil, nil, nil, g)
        x = x - 10
        videoLogs:DrawSprite(vec2(x, 0), guiIcons, 2, 2, color.white, color.clear)
        x = x - 4
    end
    if reward.exp > 0 then
        local e = Lang:F("EXP %s", reward.exp)
        x = x - #e * 4
        self:Tprint(videoLogs, vec2(x, 1), gameFont, nil, nil, nil, e)
    end
    -- Items agrupados por nombre, en el orden en que salen
    local order, counts = {}, {}
    for _, name in ipairs(reward.items) do
        if not counts[name] then table.insert(order, name) end
        counts[name] = (counts[name] or 0) + 1
    end
    for row, name in ipairs(order) do
        if row > 3 then break end
        local y = (row - 1) * 8 + 8
        local data = self:GetItemData(name)
        if data then
            videoLogs:DrawSprite(vec2(1, y), BD.sheets.items, data.spr[1], data.spr[2], color.white, color.clear)
        end
        local text = Lang:T(name)
        if counts[name] > 1 then text = text .. " x" .. counts[name] end
        self:Tprint(videoLogs, vec2(11, y + 1), gameFont, nil, nil, nil, text, quest.state == "failed" and QUEST_GREY or nil)
    end
    if #order == 0 and reward.gold == 0 and reward.exp == 0 then
        self:Tprint(videoLogs, vec2(1, 10), gameFont, nil, nil, nil, "Nothing", QUEST_GREY)
    end
end

function Utils:PrintSkillButtons(player, Skill, skillSpr)
    local video4 = gdt.VideoChip3
    video4:Clear(color.black)
    
    -- Slot 1 (0, 0)
    if player.selectedSkills[1] then
        local skillData = Skill:GetSkillData(player.selectedSkills[1])
        if skillData then
            video4:DrawSprite(
                vec2(3, 3),
                skillSpr,
                skillData.spriteX, skillData.spriteY,
                color.white, color.clear
            )
        end
    end
    
    -- Slot 2 (27, 0)
    if player.selectedSkills[2] then
        local skillData = Skill:GetSkillData(player.selectedSkills[2])
        if skillData then
            video4:DrawSprite(
                vec2(30, 3),
                skillSpr,
                skillData.spriteX, skillData.spriteY,
                color.white, color.clear
            )
        end
    end
end

function Utils:PrintDecisionOptions(options, selectedIndex)
    -- Misma lista que ShowOptions, en video3 (decisiones, tienda y menú de combate)
    self:ShowOptions(gdt.VideoChip2, options, selectedIndex)
end

-- cost: puntos de skill que cuesta (opcional; se muestra en la pregunta)
function Utils:PrintSkillConfirmation(videoChip, gameFont, guiExtraWindow, guiButtons, cost)
    -- Window position and size
    -- Window: 16,16 to 111,47 (96x32)
    local windowX = 16
    local windowY = 16
    
    
    -- Draw confirmation window (sprite index 0,1 not 0,0)
    videoChip:DrawSprite(vec2(windowX, windowY), guiExtraWindow, 0, 1, color.white, color.clear)
    
    -- Texto centrado en la ventana de 96 px: "Learn skill? (N pts)" o "Learn skill?"
    local text = Lang:T("Learn skill?")
    if cost then
        text = Lang:F(cost > 1 and "Learn for %s pts?" or "Learn for %s pt?", cost)
    end
    local textX = windowX + math.floor((96 - #text * 4) / 2)
    local textY = windowY + 6
    self:Tprint(videoChip, vec2(textX, textY), gameFont, nil, nil, nil, text)
    
    -- Buttons centered on second row
    -- Button Z (confirm) - index 4
    -- Button X (cancel) - index 5
    -- Each button is 12x12
    -- Total width for 2 buttons with spacing: 12 + 4 + 12 = 28 pixels
    -- Center: (96 - 28) / 2 = 34 pixels from window left
    
    local buttonY = windowY + 18
    local buttonZX = windowX + 28
    local buttonXX = windowX + 56
    
    -- Draw button Z (confirm)
    videoChip:DrawSprite(vec2(buttonZX, buttonY), guiButtons, 4, 0, color.white, color.clear)
    
    -- Draw button X (cancel)
    videoChip:DrawSprite(vec2(buttonXX, buttonY), guiButtons, 5, 0, color.white, color.clear)
end

---------------------------------------------------------------------------
-- STATUS EFFECTS RENDERING

function Utils:DrawPlayerStatusBar(player, statusIconsSprite)
    local CombatSystem = require("/Scripts/Core/CombatSystem.lua")
    
    if not statusIconsSprite then return end
    
    -- Buffs positions: 5, 14, 23, 32, 41, 50
    local buffPositions = {5, 14, 23, 32, 41, 50}
    local buffNames = {"regen", "shield", "strength", "haste", "focus", "berserk"}
    
    -- Debuffs positions: 70, 79, 88, 97, 106, 115
    local debuffPositions = {70, 79, 88, 97, 106, 115}
    local debuffNames = {"bleeding", "poison", "burn", "freeze", "paralyze", "confusion"}
    
    local y = 2  -- Y position for all icons (1 px bajo el borde)
    
    -- Draw buffs
    for i, buffName in ipairs(buffNames) do
        local statusData = CombatSystem.StatusEffects[buffName]
        if statusData then
            local isActive = player.buffs and player.buffs[buffName] and player.buffs[buffName] > 0
            
            -- Usar color.white para activos, gris para inactivos
            local spriteColor = isActive and color.white or Color(60, 60, 60)
            
            videoPrincipal:DrawSprite(
                vec2(buffPositions[i], y),
                statusIconsSprite,
                statusData.sprite[1], statusData.sprite[2],
                spriteColor, color.clear
            )
            
            -- Draw turn count if active
            if isActive and player.buffs[buffName] < 999 then  -- 999 = permanent
                self:Tprint(videoPrincipal, vec2(buffPositions[i] + 5, y + 4), 
                          gameFontAlter1, nil, nil, nil, tostring(player.buffs[buffName]))
            end
        end
    end
    
    -- Draw debuffs
    for i, debuffName in ipairs(debuffNames) do
        local statusData = CombatSystem.StatusEffects[debuffName]
        if statusData then
            local isActive = player.debuffs and player.debuffs[debuffName] and player.debuffs[debuffName] > 0
            
            -- Usar color.white para activos, gris para inactivos
            local spriteColor = isActive and color.white or Color(60, 60, 60)
            
            videoPrincipal:DrawSprite(
                vec2(debuffPositions[i], y),
                statusIconsSprite,
                statusData.sprite[1], statusData.sprite[2],
                spriteColor, color.clear
            )
            
            -- Draw turn count if active
            if isActive then
                self:Tprint(videoPrincipal, vec2(debuffPositions[i] + 5, y + 4), 
                          gameFontAlter1, nil, nil, nil, tostring(player.debuffs[debuffName]))
            end
        end
    end
end

---------------------------------------------------------------------------

return Utils