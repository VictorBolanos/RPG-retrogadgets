-- Imports and initial setup
local BD = require("/Scripts/Data/BD.lua")
local Skill = require("/Scripts/Core/Skill.lua")
local Lang = require("/Scripts/Core/Lang.lua")
local Sound = require("/Scripts/Core/Sound.lua")

-- Hardware devices
local videoPrincipal = gdt.VideoChip0
local videoLogs = gdt.VideoChip1
local videoOptions = gdt.VideoChip2
local videoSkills = gdt.VideoChip3
local rom = gdt.ROM

-- Utils class definition
local Utils = {}

function Utils:new()
    return setmetatable({}, { __index = Utils })
end

-- Graphic resources
local gameFont = rom.User.SpriteSheets["Img/Fonts/gameFont.png"]
local gameFontAlter1 = rom.User.SpriteSheets["Img/Fonts/gameFontAlter1.png"]
local gameFontAlter1Shadow = rom.User.SpriteSheets["Img/Fonts/gameFontAlter1Shadow.png"]
local gameFontAlter2 = rom.User.SpriteSheets["Img/Fonts/gameFontAlter2.png"]  -- red: damage
local gameFontAlter3 = rom.User.SpriteSheets["Img/Fonts/gameFontAlter3.png"]  -- green: healing
local statusIcons = rom.User.SpriteSheets["Img/Icons/statusIcons.png"]
local guiButtons = rom.User.SpriteSheets["Img/GUI/guiButtons.png"]
local guiIcons = rom.User.SpriteSheets["Img/Icons/guiIcons.png"]
local logIcons = rom.User.SpriteSheets["Img/Icons/logIcons.png"]
-- The cartridge's own sheets (items, skills, enemies, NPCs and backgrounds) are in BD.sheets
local guiSelectors = rom.User.SpriteSheets["Img/GUI/guiSelectors.png"]
local guiOptionSelector = rom.User.SpriteSheets["Img/GUI/guiOptionSelector.png"]
local guiInventory = rom.User.SpriteSheets["Img/GUI/guiInventory.png"]
local guiPlayerSheet = rom.User.SpriteSheets["Img/GUI/guiPlayerSheet.png"]
local guiExtraStats = rom.User.SpriteSheets["Img/GUI/guiExtraStats.png"]
local vfxSpr = rom.User.SpriteSheets["Img/Effects/vfxSprites.png"]  -- skill effects, 16x16

-- Splits the text by words into lines of maxCharsPerLine characters (used by Tprint and the log)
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

-- Marquee for one-line boxes: if the (already translated) text is longer than n characters,
-- it returns the n-character window that slides along it: it waits MARQUEE_PAUSE at each
-- end and moves one character every MARQUEE_STEP. slot names the box, so each one restarts
-- from the beginning when its text changes. Shorter texts come back as they are.
local MARQUEE_PAUSE, MARQUEE_STEP = 1.2, 0.25
local marquees = {}
function Utils:Marquee(slot, text, n)
    if #text <= n then return text end
    local m = marquees[slot]
    if not m or m.text ~= text then
        m = {text = text, start = gdt.CPU0.Time}
        marquees[slot] = m
    end
    local steps = #text - n
    local t = (gdt.CPU0.Time - m.start) % (MARQUEE_PAUSE * 2 + steps * MARQUEE_STEP)
    local offset = math.min(steps, math.max(0, math.floor((t - MARQUEE_PAUSE) / MARQUEE_STEP)))
    return text:sub(offset + 1, offset + n)
end

-- Draws text in a one-line box of n characters at pos, sliding it with Marquee if it is longer.
-- Tprint drops leading spaces, so a window that starts with one is moved right instead.
function Utils:PrintMarquee(chip, pos, font, slot, text, n, textColor)
    local window = self:Marquee(slot, text, n)
    local spaces = #window:match("^ *")
    self:Tprint(chip, pos + vec2(spaces * 4, 0), font, nil, nil, nil, window:sub(spaces + 1), textColor, n)
end

function Utils:Tprint(chip, pos, font, spriteSheet, spriteX, spriteY, txt, textColor, maxWidth)
    textColor = textColor or color.white
    maxWidth = maxWidth or 28  -- Default 28 characters for full screen
    
    -- Draw icon if exists
    if spriteSheet then
        chip:DrawSprite(pos, spriteSheet, spriteX, spriteY, color.white, color.clear)
        pos = pos + vec2(12, 0)
    end

    -- Translation (Lang): the English source text is the key; if there is none, it comes out the same
    txt = Lang:T(txt)
    -- ñ/Ñ written as they are (outside the dictionaries): to their glyphs (bytes 1 and 2)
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

-- Height in px of a log entry: the same lines Tprint draws (28 chars, 7 px per line).
-- With an icon, at least 8 px so the icon (8x8) does not overlap the next entry's.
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

    -- Walk the log in reverse order to print the most recent first
    for i = #log, 1, -1 do
        local entry = log[i]
        local logHeight = self:GetLogEntryHeight(entry)
        currentY = currentY - logHeight

        -- Print only if it is inside the visible area
        if currentY + logHeight > pos.Y and currentY < pos.Y + screenHeight then
            self:Tprint(chip, vec2(pos.X, currentY), font, entry.spriteSheet, entry.spriteX, entry.spriteY, entry.text)
        elseif currentY + logHeight <= pos.Y then
            break -- Stop printing if the next logs are completely off screen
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

-- hazard (optional): {icon, protected}, the zone hazard (Chapters:GetHazard)
function Utils:PrintPlayerConstants(player, hazard)
    -- Draw the background of the constants
    videoPrincipal:DrawSprite(vec2(0, 0), rom.User.SpriteSheets["Img/GUI/guiPlayerConstants.png"], 0, 0, color.white, color.clear)

    -- Function to print numbers with a position adjustment
    local function printAdjustedNumber(value, baseX, y)
        local str = tostring(value)
        local x = baseX - (#str * 4)  -- Steps back 4px per digit
        self:Tprint(videoPrincipal, vec2(x, y), gameFontAlter1, nil, nil, nil, str)
    end

    -- Print each stat at its base position
    printAdjustedNumber(player.health, 12, 56)     -- Health
    printAdjustedNumber(player.mana, 38, 56)      -- Mana
    printAdjustedNumber(player.hunger, 90, 56)    -- Hunger
    printAdjustedNumber(player.sleepyness, 116, 56)-- Sleep
    
    -- Draw status effects bar
    local statusIconsSprite = rom.User.SpriteSheets["Img/Icons/statusIcons.png"]
    if statusIconsSprite then
        self:DrawPlayerStatusBar(player, statusIconsSprite)
        -- Zone hazard in the gap between buffs and debuffs: white if it does damage, grey if the gear protects
        if hazard then
            videoPrincipal:DrawSprite(vec2(60, 2), statusIconsSprite, hazard.icon, 2,
                hazard.protected and Color(60, 60, 60) or color.white, color.clear)
        end
    end
end

---------------------------------------------------------------------------
-- inventory print

function Utils:PrintInventory(player, itemType, itemSubType, selectedIndex, confirmedIndex, isFiltered, equipSlot)
    -- Initial screen setup
    videoPrincipal:Clear(color.black)
    videoPrincipal:DrawSprite(vec2(0, 0), guiInventory, Lang.index, 0, color.white, color.clear)

    -- Build the item list with the unequip option if needed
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

    -- Add the inventory items
    for name, qty in pairs(player.inventory) do
        local data = self:GetItemData(name)
        if data then table.insert(items, {name = name, quantity = qty, data = data}) end
    end

    -- Sort keeping "UNEQUIP" first (32 = width of itemSprites in cells;
    -- the same order in GetConfirmedItem and buildFilteredItemsList)
    table.sort(items, function(a, b)
        local au, bu = a.data.type == "unequip", b.data.type == "unequip"
        if au or bu then return au and not bu end
        local ka = a.data.spr[2] * 32 + a.data.spr[1]
        local kb = b.data.spr[2] * 32 + b.data.spr[1]
        if ka ~= kb then return ka < kb end
        return a.name < b.name
    end)

    -- Scroll: 4 rows show; with the cursor on the 5th it scrolls one row.
    -- The indices (selectedIndex/confirmedIndex) are absolute, rows 1..5.
    local scroll = math.max(0, selectedIndex.y - 4)

    -- Draw the filtered items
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
                    self:DrawGemStar(videoPrincipal, pos, player, item.name)
                end
            end

            -- Check the selection
            if (selectedIndex.x == col + 1 and selectedIndex.y == row + 1) or
               (confirmedIndex and confirmedIndex.x == col + 1 and confirmedIndex.y == row + 1) then
                activeItem = item.data
            end

            visibleCount = visibleCount + 1
        end
    end

    -- Draw the selectors (only if their row is in view)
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

    -- Scroll arrows in the black strip under the grid, if there are hidden rows
    local totalRows = math.ceil(visibleCount / 5)
    if scroll > 0 then
        videoPrincipal:FillTriangle(vec2(28, 56), vec2(26, 58), vec2(30, 58), color.white)
    end
    if totalRows > scroll + 4 then
        videoPrincipal:FillTriangle(vec2(34, 56), vec2(38, 56), vec2(36, 58), color.white)
    end

    -- Details of the active item: name (68,8) and description in the right column (4 lines
    -- of 15 from y=24) and, in the bottom strip (y=53..63), the price with its coin (x 2..25)
    -- and, if the description does not fit, the rest in one line of 21 (x=42, after the arrows)
    if activeItem then
        local desc = self:ItemEffects(player, activeItem) or Lang:T(activeItem.description or "")
        self:Tprint(videoPrincipal, vec2(68, 8), gameFontAlter1, nil, nil, nil, self:ItemLabel(player, activeItem.name), nil, 15)
        self:PrintSplitText(desc, vec2(68, 24), 15, 4, vec2(42, 55), 21, gameFontAlter1)
        if activeItem.type ~= "unequip" then
            self:PrintPrice(activeItem.price or 0, 2, 54)
        end
    end
end

-- Gem star: a 5-pixel cross in the top-right corner of an 8x8 item cell (pos = its top-left),
-- in the colour of the gem socketed in that item (BD.gemColors; white if the gem has none).
-- The centre is lighter so it glints. Nothing if the item has no gem.
function Utils:DrawGemStar(chip, pos, player, itemName)
    local gem = player and player.GemOf and player:GemOf(itemName)
    if not gem then return end
    local rgb = BD.gemColors and BD.gemColors[gem] or {255, 255, 255}
    local arm = Color(rgb[1], rgb[2], rgb[3])
    local core = Color(math.floor((rgb[1] + 255) / 2), math.floor((rgb[2] + 255) / 2), math.floor((rgb[3] + 255) / 2))
    local x, y = pos.X + 6, pos.Y + 1
    chip:SetPixel(vec2(x, y - 1), arm)
    chip:SetPixel(vec2(x - 1, y), arm)
    chip:SetPixel(vec2(x + 1, y), arm)
    chip:SetPixel(vec2(x, y + 1), arm)
    chip:SetPixel(vec2(x, y), core)
end

-- Coin (guiIcons 2,2) and the amount to its right, at (x, y)
function Utils:PrintPrice(amount, x, y)
    videoPrincipal:DrawSprite(vec2(x, y), guiIcons, 2, 2, color.white, color.clear)
    self:Tprint(videoPrincipal, vec2(x + 10, y + 1), gameFontAlter1, nil, nil, nil, tostring(amount))
end

-- Text split into two zones: up to maxLines lines of width characters at pos and the rest,
-- in one line of width2, at pos2 (the bottom strip of video1). If there is still more, "..." at the end.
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

---------------------------------------------------------------------------
-- playersheet print

function Utils:PrintPlayerSheet(player, selEqIndex, confEqIndex, selStatIndex, showSubStats)
    -- Initial setup
    videoPrincipal:Clear(color.black)
    videoPrincipal:DrawSprite(vec2(0, 0), guiPlayerSheet, Lang.index, 0, color.white, color.clear)

    -- Slot and position definitions
    local slots = {
        lHand = {pos = vec2(2, 2), defaultSpr = {0,1}}, 
        head = {pos = vec2(15, 2), defaultSpr = {1,1}},
        rHand = {pos = vec2(28, 2), defaultSpr = {2,1}}, 
        accesory1 = {pos = vec2(2, 15), defaultSpr = {3,1}},
        body = {pos = vec2(15, 15), defaultSpr = {4,1}}, 
        accesory2 = {pos = vec2(2, 28), defaultSpr = {3,1}},
        feet = {pos = vec2(15, 28), defaultSpr = {5,1}}
    }

    -- Draw the gear with a nil check
    for slotName, slot in pairs(slots) do
        local itemName = player.equipment[slotName]
        if itemName then
            local itemData = self:GetItemData(itemName)
            if itemData and itemData.spr then
                videoPrincipal:DrawSprite(slot.pos, BD.sheets.items, itemData.spr[1], itemData.spr[2], color.white, color.clear)
                self:DrawGemStar(videoPrincipal, slot.pos, player, itemName)
            else
                videoPrincipal:DrawSprite(slot.pos, guiIcons, slot.defaultSpr[1], slot.defaultSpr[2], color.white, color.clear)
            end
        else
            videoPrincipal:DrawSprite(slot.pos, guiIcons, slot.defaultSpr[1], slot.defaultSpr[2], color.white, color.clear)
        end
    end

    self:DrawGearProtections(player)

    local statPos = {
        strength = vec2(96,0), agility = vec2(96,8), dexterity = vec2(96,16),
        intelligence = vec2(96,24), vitality = vec2(96,32)
    }

    -- Draw selectors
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

    -- Show the info of the selected gear
    if selEqIndex and not selStatIndex and not showSubStats then
        local itemName = player.equipment[selEqIndex]
        if itemName then
            local data = self:GetItemData(itemName)
            if data then
                -- Name (1,39) and effects: one line of 15 in the panel (y=46) and the rest in
                -- the bottom strip, full width (y=55, 31 characters)
                self:PrintMarquee(videoPrincipal, vec2(1, 39), gameFont, "sheetGear", self:ItemLabel(player, data.name), 15)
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

    -- Player info
    local function printNum(val, x, y)
        local str = tostring(val)
        local adjX = val < 10 and x or (val < 100 and x-4 or (val < 1000 and x-8 or x-12))
        self:Tprint(videoPrincipal, vec2(adjX, y), gameFontAlter1, nil,nil,nil, str)
    end

    printNum(player.level, 115,1)
    printNum(player.points, 115,9)
    printNum(player.gold, 115,16)
    -- EXP: the current one right aligned just before the bar (x=94) and the target to the
    -- left just after it (x=99), growing to the right (4 digits reach x=115)
    local expStr = tostring(player.exp)
    self:Tprint(videoPrincipal, vec2(94 - #expStr * 4, 44), gameFontAlter1, nil,nil,nil, expStr)
    self:Tprint(videoPrincipal, vec2(99, 44), gameFontAlter1, nil,nil,nil, tostring(player.expToNextLevel))

    -- Upgrade buttons
    if player.points > 0 then
        for _, pos in pairs(statPos) do
            videoPrincipal:DrawSprite(pos+vec2(0,1), guiIcons, 5,0, color.white, color.clear)
        end
    end
end


-- Gear protections panel of the player sheet (x 26..62, y 13..37): the 4 zone hazards
-- (statusIcons row 2), lit if the gear has its tag and dimmed if not, and under them
-- the debuffs the gear resists or blocks (statusIcons row 1, up to 4)
local GEAR_WARDS = {{tag = "WARM", icon = 0}, {tag = "COOL", icon = 1},
    {tag = "LIGHT", icon = 2}, {tag = "FILTER", icon = 3}}
local GEAR_RESISTS = {"bleeding", "poison", "burn", "freeze", "paralyze", "confusion"}
local WARD_OFF = Color(60, 58, 72)
function Utils:DrawGearProtections(player)
    local label = Lang:T("PROTECTS")
    self:Tprint(videoPrincipal, vec2(44 - #label * 2, 14), gameFont, nil, nil, nil, label)
    for k, w in ipairs(GEAR_WARDS) do
        local on = player.HasTag and player:HasTag(w.tag)
        videoPrincipal:DrawSprite(vec2(27 + (k - 1) * 9, 22), statusIcons, w.icon, 2,
            on and color.white or WARD_OFF, color.clear)
    end
    local CombatSystem = require("/Scripts/Core/CombatSystem.lua")
    local shown = 0
    for _, status in ipairs(GEAR_RESISTS) do
        local data = CombatSystem.StatusEffects[status]
        if shown < 4 and data and player.StatusResist and player:StatusResist(status) < 1 then
            videoPrincipal:DrawSprite(vec2(27 + shown * 9, 30), statusIcons,
                data.sprite[1], data.sprite[2], color.white, color.clear)
            shown = shown + 1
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
    
    -- Left
    local s = player.subStats
    ps(s.attack,50,2) ps(s.mAttack,50,10) ps(s.defense,50,18)
    ps(s.mDefense,50,26) ps(s.speed,50,34) ps(s.dodge,50,42)
    
    -- Right
    ps(s.hit,115,2) ps(s.crit,115,10) ps(s.healthRegen,115,18)
    ps(s.manaRegen,115,26) ps(s.hungerDecay,115,34) ps(s.sleepDecay,115,42)
end

---------------------------------------------------------------------------
-- options system

-- Option list (logIcons icon 5 = selected, 4 = not) in 8 px rows from y=2.
-- If they do not all fit on the screen, it scrolls so the selected one always shows
-- and draws arrows on the right (up/down) when there are hidden options.
local OPTION_ROW_H = 8
local ARROW_COLOR = Color(249, 194, 43)   -- Resurrect 64 yellow

-- Translated name of an item with its forge level: "Sword +2" (or just "Sword")
function Utils:ItemLabel(player, name)
    local level = player and player.ForgeLevel and player:ForgeLevel(name) or 0
    local label = Lang:T(name)
    if level > 0 then label = label.." +"..level end
    return label
end

-- An item's effects for the detail panels, with the forge bonus at the end
-- ("3 DMG, 2 DMG" on a Sword +2). nil if it has none
function Utils:ItemEffects(player, data)
    local tags = {}
    for _, t in ipairs(data.effectTags or {}) do table.insert(tags, t) end
    local field, level = nil, 0
    if player and player.ForgeBonus then field, level = player:ForgeBonus(data) end
    if field then table.insert(tags, "+"..level..(field == "attack" and " DMG" or " DEF")) end
    local gemTag = player and player.GemTag and player:GemTag(data)
    if gemTag then table.insert(tags, gemTag) end
    if #tags == 0 then return nil end
    local text = Lang:Tags(tags)
    -- Armour set: its name and how many pieces are worn ("Fur set 2/3")
    local set, worn, total = nil, 0, 0
    if player and player.SetOf then set, worn, total = player:SetOf(data) end
    if set then text = text..", "..Lang:T(set.name).." "..worn.."/"..total end
    return text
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
        -- suffix (optional, untranslated): the forge "+2" after the translated name
        local text = option.suffix and (Lang:T(option.text)..option.suffix) or option.text
        self:Tprint(chip, vec2(2, 2 + (row - 1) * OPTION_ROW_H), gameFont, logIcons, iconX, 0, text)
        -- cost (optional): skill mana on the right, yellow if it can be paid and red if not
        if option.cost then
            local t = option.cost .. " MP"
            local nameEnd = 2 + 12 + #Lang:T(text) * 4   -- never on top of the name
            local costX = math.max(chip.Width - 9 - #t * 4, nameEnd + 4)
            self:Tprint(chip, vec2(costX, 2 + (row - 1) * OPTION_ROW_H),
                        option.costOk == false and gameFontAlter2 or gameFontAlter1, nil, nil, nil, t)
        end
    end

    -- Scroll arrows (5 px wide triangles on the right edge)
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
        table.insert(options, {text = "Recipes", action = "recipes"})  -- New option
        table.insert(options, {text = "Drop", action = "drop"})
    else -- misc
        table.insert(options, {text = "Recipes", action = "recipes"})  -- New option
        table.insert(options, {text = "Drop", action = "drop"})
    end
    
    return options
end

---------------------------------------------------------------------------
-- recipes system

-- First we add the ParseIngredients method to Utils
function Utils:ParseIngredients(ingredients)
    local parsed = {}
    for _, ing in ipairs(ingredients) do
        -- The format is "1 Item Name" or "2 Item Name" etc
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

-- Recipes of the menu: all of them, or only those that use selectedItem (as ingredient or tool).
-- Used by PrintRecipes and GameController (Z and the D-pad), so the index matches.
function Utils:FilterRecipes(player, selectedItem)
    if not selectedItem then return player.recipes end
    local list = {}
    for _, recipe in ipairs(player.recipes) do
        local uses = recipe.tool == selectedItem
        for _, ing in ipairs(self:ParseIngredients(recipe.ingredients)) do
            if ing.itemName == selectedItem then uses = true end
            local group = BD.ingredientGroups and BD.ingredientGroups[ing.itemName]
            for _, member in ipairs(group and group.items or {}) do
                if member == selectedItem then uses = true end
            end
        end
        if uses then table.insert(list, recipe) end
    end
    return list
end

-- Slots of a recipe, in order from left to right (walked by the item cursor):
-- ingredients (x = 12, 36, 60), result (x = 12 + 24*n) and tool (x = 113), if any.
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

-- Recipe menu (video1, covers the HUD). 3 recipes show in 15 px rows (y = 2, 17, 32):
--   marker (x=1), ingredients with "+", "=" and the result; after a dotted line (x=106),
--   the tool (x=113). Under each ingredient and the tool, a green check or a red cross.
--   itemIndex: targeted slot of the selected recipe (yellow cursor, left and right).
--   Bottom strip (line at y=49, text at y=54): name of the targeted slot and, on the right,
--   "have/need" (ingredient), its effects (result) or whether you carry the tool.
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

    -- An ingredient group ("Any fish") counts all its items
    local function have(name) return player:CountIngredient(name) end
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
                local group = BD.ingredientGroups and BD.ingredientGroups[slot.name]
                if not data and group then data = self:GetItemData(group.icon) end
                if slot.kind == "ingredient" then
                    -- "+" between ingredients and "=" before the result (each one apart:
                    -- WrapText joins the spaces)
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
                elseif slot.kind == "result" and (recipe.yield or 1) > 1 then
                    self:Tprint(videoChip, vec2(slot.x, y + 6), gameFontAlter1Shadow, nil, nil, nil, tostring(recipe.yield))
                end

                -- Item cursor: four corners around the sprite, in the selected recipe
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

    -- Scroll arrows on the right if there are recipes out of view
    if scrollOffset > 0 then
        videoChip:FillTriangle(vec2(124, 2), vec2(122, 4), vec2(126, 4), color.white)
    end
    if scrollOffset < maxScrollOffset then
        videoChip:FillTriangle(vec2(122, 44), vec2(126, 44), vec2(124, 46), color.white)
    end

    -- Bottom strip: the targeted slot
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
        -- Name on the left; the info on the right, trimmed so it does not overlap it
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
    
    -- Draw the skill tree background
    videoPrincipal:DrawSprite(vec2(0, 0), guiSkillList, Lang.index, 0, color.white, color.clear)
    
    scrollOffset = scrollOffset or 0
    
    -- Draw the skills of the 5 trees (each one in its treeColumn)
    for _, skillData in ipairs(BD.skills) do
        self:DrawSkillIcon(player, skillData, selectedSkillId, scrollOffset, guiSelectors, skillSpr)
    end
    
    -- Draw the info of the selected skill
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

-- Frame colour of a learned skill per tree: guiSelectors column in row 3
-- (1 orange, 2 purple, 3 blue, 4 pink, 5 green)
local TREE_SELECTOR_COL = { physical = 1, rogue = 2, magic = 3, control = 4, survival = 5 }

function Utils:DrawSkillIcon(player, skillData, selectedSkillId, scrollOffset, guiSelectors, skillSpr)
    local col = skillData.treeColumn
    local row = skillData.gridRow - scrollOffset
    
    -- Only draw if visible (rows 0-4)
    if row < 0 or row > 4 then return end
    
    -- Base positions
    local selectorX = 1 + (col * 12)
    local selectorY = 1 + (row * 12)
    local iconX = 3 + (col * 12)
    local iconY = 3 + (row * 12)
    
    -- Learned / learnable: the same rule as pressing Z (Skill:CanLearnSkill),
    -- which requires the whole chain of previous skills up to the first of the tree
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

    -- Cost in skill points (at the bottom of the panel), only if not learned yet
    local learned = false
    for _, id in ipairs(player.skills) do
        if id == skillData.id then learned = true break end
    end
    if not learned then
        local cost = skillData.skillCost or 1
        self:Tprint(videoPrincipal, vec2(66, 56), gameFontAlter1, nil, nil, nil, Lang:F(cost > 1 and "Cost: %s pts" or "Cost: %s pt", cost))
    end
end

-- Combat screen (over the background). Up to 3 enemies spread every 40 px:
-- heart and HP at y=15, 16x16 sprite at y=25 (feet at y=40, on the background's floor)
-- and status icons at y=43. The free zone between the two HUD bars is y=13..52.
-- targetIndex: targeted enemy (blinking arrows on the sides) or nil if not choosing.
-- Careful: the HUD status bar (guiPlayerConstants) covers y=0..12 and is drawn afterwards,
-- so nothing of the combat can go above y=13.
local CURSOR_COLOR = Color(249, 194, 43)   -- Resurrect 64 yellow
local HIT_TINT = Color(255, 70, 70)
Utils.ENEMY_Y = 33   -- y of the enemy sprite (and of the NPC in a scene): feet (rows 14-15) on the background's floor (y~47)

-- The 8 neighbours of a pixel, for 1 px outlines
local OUTLINE_DIRS = {{-1,-1},{0,-1},{1,-1},{-1,0},{1,0},{-1,1},{0,1},{1,1}}

-- Single line text with a 1 px black outline: the glyphs tinted black in the 8
-- directions and then the text on top. Readable over any background.
function Utils:OutlinedText(chip, pos, font, txt)
    for _, d in ipairs(OUTLINE_DIRS) do
        self:Tprint(chip, pos + vec2(d[1], d[2]), font, nil, nil, nil, txt, color.black)
    end
    self:Tprint(chip, pos, font, nil, nil, nil, txt)
end

function Utils:PrintCombatScreen(player, enemies, enemyFrame, targetIndex, enemySpr)
    -- Don't clear - background is already drawn in update()
    local n = #enemies
    if n == 0 then return end

    local blink = math.floor(gdt.CPU0.Time * 4) % 2 == 0
    local maxStatus = (n > 1) and 3 or 6   -- with several enemies, 3 icons (30 px) so as not to overlap the neighbour

    for i, enemy in ipairs(enemies) do
        local x = self:EnemySlotX(i, n)
        local y = self.ENEMY_Y

        if enemy.health > 0 then
            -- Sprite: the variant's tint; on taking a hit, red and a 1 px shake
            local tint = color.white
            if enemy.tint then
                tint = Color(enemy.tint[1], enemy.tint[2], enemy.tint[3])
            end
            local sx = x
            if enemy.hitTimer and enemy.hitTimer > 0 then
                tint = HIT_TINT
                sx = x + ((math.floor(enemy.hitTimer * 30) % 2 == 0) and 1 or -1)
            end
            local sheet = (enemy.sheet == 2 and BD.sheets.enemies2) or enemySpr
            videoPrincipal:DrawSprite(vec2(sx, y), sheet, (enemy.spriteCol or 0) + enemyFrame, enemy.spriteRow, tint, color.clear)

            -- Heart and HP above the sprite (y-9) and, above them, buffs and debuffs (y-17 = 16,
            -- just under the player's status bar)
            -- Both with a 1 px black outline, so they read over any background
            for _, d in ipairs(OUTLINE_DIRS) do
                videoPrincipal:DrawSprite(vec2(x - 4 + d[1], y - 9 + d[2]), guiIcons, 0, 0, color.black, color.clear)
            end
            videoPrincipal:DrawSprite(vec2(x - 4, y - 9), guiIcons, 0, 0, color.white, color.clear)
            self:OutlinedText(videoPrincipal, vec2(x + 4, y - 9), gameFont, tostring(enemy.health))
            self:DrawEnemyStatusRow(enemy, x - 4, y - 17, maxStatus)

            -- Target: "> sprite <", two 4x8 px arrows 2 px from the sprite, centred on its height.
            -- Column k (0 = the farthest): height 8 - 2k. With 3 enemies (x = 16, 56, 96) they fit without touching.
            if targetIndex == i and blink then
                for k = 0, 3 do
                    local y0, y1 = y + 4 + k, y + 11 - k
                    videoPrincipal:FillRect(vec2(x - 6 + k, y0), vec2(x - 6 + k, y1), CURSOR_COLOR)
                    videoPrincipal:FillRect(vec2(x + 21 - k, y0), vec2(x + 21 - k, y1), CURSOR_COLOR)
                end
            end
        end

        -- Floating number (damage in red, healing in green): rises about 8 px while it lasts,
        -- over the sprite (from y+8 to y), always below the HUD bar
        -- Also drawn if the enemy has just died, to see the final blow
        if enemy.popup then
            local p = enemy.popup
            local rise = math.min(8, math.floor((0.9 - p.timer) * 9))
            local txt = p.heal and ("+"..p.text) or Lang:T(p.text)
            local font = p.heal and gameFontAlter3 or (p.miss and gameFont) or gameFontAlter2
            self:OutlinedText(videoPrincipal, vec2(x + 8 - #txt * 2, self.ENEMY_Y + 8 - rise), font, txt)
        end
    end

end

-- An enemy missed the player: "Dodged!" in the empty middle of the bottom HUD bar (next to
-- the player's HP and MP, away from the enemies, so it never reads as the player's miss),
-- on a black plate so it also covers a 3 digit hunger. Drawn after PrintPlayerConstants.
function Utils:PrintDodge(player)
    if player and player.missTimer and player.missTimer > 0 then
        local txt = Lang:T("Dodged!")
        local x = 65 - #txt * 2   -- between the MP icon (ends at x=47) and the hunger number
        videoPrincipal:FillRect(vec2(x - 1, 55), vec2(x + #txt * 4, 62), color.black)
        self:Tprint(videoPrincipal, vec2(x, 56), gameFontAlter1, nil, nil, nil, txt)
    end
end

-- Row of an enemy's status icons: buffs first and then debuffs, in alphabetical order
-- (stable between ticks). Turns left at (+5,+4); 999 = permanent, no number.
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
                self:OutlinedText(videoPrincipal, vec2(ix + 5, posY + 4), gameFontAlter1, tostring(s.turns))
            end
        end
    end
end

-- x of enemy i of n on the combat screen (16x16 sprite at y=ENEMY_Y).
-- n also counts the dead, who are not removed from the list.
function Utils:EnemySlotX(i, n)
    return math.floor(56 + (i - (n + 1) / 2) * 40)
end

---------------------------------------------------------------------------
-- Skill effects (vfxSprites.png, 16x16 cells, 4 frames in a row per effect)
-- On an enemy: drawn over its sprite (x, ENEMY_Y).
-- On self: strip of sparks just above the bottom HUD (y 41..52) and a
-- label centred at y=45 with the healing (+N, green) and the buff gained (icon + name).

local VFX = {
    slash = {col = 0, row = 0},  -- slash
    smash = {col = 4, row = 0},  -- impact
    stab  = {col = 8, row = 0},  -- thrust
    fire  = {col = 0, row = 1},  -- explosion
    bolt  = {col = 4, row = 1},  -- lightning
    ice   = {col = 8, row = 1},  -- ice shards
    fog   = {col = 12, row = 1}, -- spiral (control)
    aura  = {col = 0, row = 2},  -- rising sparks (on self, tinted)
    heal  = {col = 4, row = 2},  -- green crosses (self)
    -- Elemental weapon hits (CombatSystem:WeaponOnHit): coloured slash and particles
    hex   = {col = 8, row = 2},  -- purple slash, cursed motes
    blood = {col = 12, row = 2}, -- red slash, spray
    ember = {col = 0, row = 3},  -- fire slash, embers
    venom = {col = 4, row = 3},  -- green slash, drips
    frost = {col = 8, row = 3},  -- ice slash, crystals
    spark = {col = 12, row = 3}, -- electric slash, arcs
}
local VFX_FRAME_TIME = 0.08      -- hit on an enemy: 4 frames = 0.32 s
local SELF_FRAME_TIME = 0.1      -- self strip: 4 frame loop
local SELF_DURATION = 1.2

local activeVfx = {}             -- {name, x, y, t, tint}
local selfVfx = nil              -- {name, t, tint, heal, buff}

local function VfxTint(skillData)
    local t = skillData.vfxTint
    if t then return Color(t[1], t[2], t[3]) end
    return color.white
end

-- A skill's effect: explicit vfx or one by its type
local function VfxName(skillData)
    if skillData.vfx and VFX[skillData.vfx] then return skillData.vfx end
    if skillData.target == "self" then return skillData.healPercent and "heal" or "aura" end
    if skillData.damageType == "physical" then return "slash" end
    if skillData.damageType == "magical" then return "fire" end
    return "fog"
end

-- Spawns the effects of an already resolved skill.
-- enemies: the full combat list; targets: the enemies it was cast at;
-- healAmount: health recovered (or nil).
function Utils:SpawnSkillVfx(skillData, enemies, targets, healAmount)
    if not skillData then return end
    local name, tint = VfxName(skillData), VfxTint(skillData)

    if skillData.target == "self" then
        Sound:Seq("skill_" .. name)
        selfVfx = {name = name, t = 0, tint = tint, heal = healAmount, buff = skillData.applyBuff}
        return
    end

    -- A target the skill missed (Skill:RollHit) gets no effect, only its "Miss" popup
    local n, hits = #enemies, 0
    for _, target in ipairs(targets or {}) do
        if target.missed then
            target.missed = nil
        else
            for i, e in ipairs(enemies) do
                if e == target then
                    table.insert(activeVfx, {name = name, x = self:EnemySlotX(i, n), y = self.ENEMY_Y, t = 0, tint = tint})
                    hits = hits + 1
                end
            end
        end
    end
    Sound:Seq((hits > 0 or #(targets or {}) == 0) and ("skill_" .. name) or "miss")
end

-- A single effect over one enemy of the combat list, after delay seconds (or at once).
-- tint: {r, g, b} or nil
function Utils:SpawnHitVfx(name, enemies, target, delay, tint)
    if not VFX[name] then return end
    local n = #enemies
    for i, e in ipairs(enemies) do
        if e == target then
            table.insert(activeVfx, {name = name, x = self:EnemySlotX(i, n), y = self.ENEMY_Y, t = -(delay or 0),
                tint = tint and Color(tint[1], tint[2], tint[3]) or color.white})
        end
    end
end

function Utils:ClearVfx()
    activeVfx = {}
    selfVfx = nil
end

-- Advances the timers (always, even with a menu on top)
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

-- Draws the effects on video1 (after the combat and before the HUD)
function Utils:DrawVfx()
    for _, v in ipairs(activeVfx) do
        if v.t >= 0 then  -- delayed effects wait their turn
            local def = VFX[v.name]
            local frame = math.min(3, math.floor(v.t / VFX_FRAME_TIME))
            videoPrincipal:DrawSprite(vec2(v.x, v.y), vfxSpr, def.col + frame, def.row, v.tint, color.clear)
        end
    end

    if selfVfx then
        local def = VFX[selfVfx.name]
        local base = math.floor(selfVfx.t / SELF_FRAME_TIME)
        -- 8 copies across, each one offset, so the repetition does not show
        for k = 0, 7 do
            local frame = (base + k * 3) % 4
            videoPrincipal:DrawSprite(vec2(k * 16, 37), vfxSpr, def.col + frame, def.row, selfVfx.tint, color.clear)
        end

        -- Centred label: "+N" in green and, if there is a buff, its icon and name in yellow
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

-- video3 while choosing a target: name, health and controls
function Utils:PrintTargetSelection(enemy)
    videoOptions:Clear(color.black)
    if not enemy then return end
    self:Tprint(videoOptions, vec2(2, 2), gameFont, logIcons, 5, 0, "Choose target")
    self:Tprint(videoOptions, vec2(2, 10), gameFontAlter1, nil, nil, nil, "< "..Lang:T(enemy.name).." >")
    videoOptions:DrawSprite(vec2(2, 18), guiIcons, 0, 0, color.white, color.clear)
    self:Tprint(videoOptions, vec2(12, 18), gameFont, nil, nil, nil, enemy.health.."/"..enemy.maxHealth)
    self:Tprint(videoOptions, vec2(2, 26), gameFont, nil, nil, nil, "Z: OK  X: Back")
end

-- video3 while the game waits for Z to go on: blinking Z button and "Continue"
---------------------------------------------------------------------------
-- NPCs and shop (guiTrader: cell 0 = shop screen, cell 1 = NPC plates)

local guiTrader = rom.User.SpriteSheets["Img/GUI/guiTrader.png"]
local TAB_FILL = Color(62, 53, 70)        -- background of the active tab (#3e3546)
local TAB_CURSOR = Color(249, 194, 43)    -- yellow frame of the tab with the cursor
local TAB_OFF = Color(140, 140, 140)      -- text of the inactive tab
local SOLD_OUT = Color(60, 60, 60)        -- sold out item in the buy grid
local SOLD_OUT_X = Color(232, 59, 59)     -- red cross over the sold out one (#e83b3b)

-- First maxLines lines of a text split at maxChars characters
-- Shop description scroll: which selection it belongs to and when it was first shown
local SHOP_DESC_STEP = 2.5
local shopDescKey, shopDescStart = nil, 0

local function WrappedLines(self, text, maxChars, maxLines)
    local lines = {}
    for line in self:WrapText(text or "", maxChars):gmatch("[^\n]+") do
        if #lines >= maxLines then break end
        table.insert(lines, line)
    end
    return lines
end

-- Selected item in the right panel (shop and inn chest): name at (70,29), 14 characters
-- (longer ones slide), and the description at (70,36) in 2 lines of 14. A longer description
-- scrolls up one line every SHOP_DESC_STEP seconds, starting over from the top each time
-- the selection (key) changes.
local function PrintPanelItem(self, player, key, selected)
    local data = selected.data
    local desc = self:ItemEffects(player, data) or Lang:T(data.description)
    self:PrintMarquee(videoPrincipal, vec2(70, 29), gameFontAlter1, "shopItem", self:ItemLabel(player, selected.name), 14)
    local lines = WrappedLines(self, desc, 14, 20)
    if key ~= shopDescKey then
        shopDescKey, shopDescStart = key, gdt.CPU0.Time
    end
    local first = 0
    if #lines > 2 then
        first = math.floor((gdt.CPU0.Time - shopDescStart) / SHOP_DESC_STEP) % (#lines - 1)
    end
    for n = 1, 2 do
        if lines[first + n] then
            self:Tprint(videoPrincipal, vec2(70, 29 + n * 7), gameFont, nil, nil, nil, lines[first + n])
        end
    end
end

-- The scene's NPC over the background (video1), like an enemy in combat: sprite at
-- (56,ENEMY_Y), with its feet on the floor. Above, under the HUD bar (y=13..23), three plates
-- from guiTrader cell 1: your gold (x 0..28, coin at 3), the centred name (x 30..97) and the
-- NPC's gold (x 99..127, coin at 102). Your gold in white and theirs in yellow.
-- Goes before the HUD (guiPlayerConstants), which is drawn on top.
function Utils:PrintNpcScene(npc, npcGold, playerGold, frame)
    videoPrincipal:DrawSprite(vec2(0, 0), guiTrader, 1, 0, color.white, color.clear)
    videoPrincipal:DrawSprite(vec2(56, self.ENEMY_Y), BD.sheets.npcs, npc.spriteCol + frame, npc.spriteRow, color.white, color.clear)
    -- Name centred at x=64 (4 px per character)
    local npcName = Lang:T(npc.name)
    self:Tprint(videoPrincipal, vec2(64 - #npcName * 2, 16), gameFontAlter1, nil, nil, nil, npcName)
    self:Tprint(videoPrincipal, vec2(11, 16), gameFont, nil, nil, nil, tostring(playerGold))
    self:Tprint(videoPrincipal, vec2(110, 16), gameFontAlter1, nil, nil, nil, tostring(npcGold))
end

-- Shop screen (video1, covers the HUD).
--   state: gameState.trader (tab, index, onTabs, scroll, popup)
--   list: Trader:GetList of the tab ({name, price, data, owned, left})
--   When buying, the cells show the units left (left) and the
--   sold out ones show dark with a red cross; in the panel, "Sold out" instead of the price.
--   5x3 grid of 13 px cells: item at (2+col*13, 14+row*13), selector at (col*13, 12+row*13).
--   Right panel: portrait (70,8), name (89,8, 9 characters; longer ones slide), NPC gold (97,17), item (70,29, 14),
--   description (70,36) in 2 lines of 14 (longer ones scroll), price (78,54) and the "xN" you have (edge x=126).
--   Footer: "You" (3,55), your gold (25,55), +N/-N (43,55) and scroll arrows (x 60..64).
function Utils:PrintTraderScreen(player, state, npc, npcGold, list, frame)
    videoPrincipal:Clear(color.black)
    videoPrincipal:DrawSprite(vec2(0, 0), guiTrader, 0, 0, color.white, color.clear)

    local selling = state.tab == "sell"

    -- BUY / SELL tabs: the active one with a background and yellow text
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

    -- Item grid. Grey if it cannot be paid (you when buying, the NPC when selling).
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
                if selling then
                    self:DrawGemStar(videoPrincipal, pos, player, entry.name)
                end
            end
        end
    end

    -- Cursor in the grid (on the tabs its frame blinks)
    local selected = list[state.index]
    if selected and not state.onTabs then
        local i = state.index - 1
        local screenRow = math.floor(i / cols) - state.scroll
        if screenRow >= 0 and screenRow < rows then
            videoPrincipal:DrawSprite(vec2((i % cols) * 13, 12 + screenRow * 13), guiSelectors, 0, 0, color.white, color.clear)
        end
    end

    -- Scroll arrows in the footer if there are hidden rows
    local totalRows = math.ceil(#list / cols)
    if state.scroll > 0 then
        videoPrincipal:FillTriangle(vec2(62, 55), vec2(60, 57), vec2(64, 57), color.white)
    end
    if totalRows > state.scroll + rows then
        videoPrincipal:FillTriangle(vec2(60, 59), vec2(64, 59), vec2(62, 61), color.white)
    end

    -- Trader panel
    videoPrincipal:DrawSprite(vec2(70, 8), BD.sheets.npcs, npc.spriteCol + frame, npc.spriteRow, color.white, color.clear)
    self:PrintMarquee(videoPrincipal, vec2(89, 8), gameFontAlter1, "shopNpc", Lang:T(npc.name), 9)
    self:Tprint(videoPrincipal, vec2(97, 17), gameFontAlter1, nil, nil, nil, tostring(npcGold))

    -- Selected item
    if selected then
        local data = selected.data
        PrintPanelItem(self, player, state.tab..":"..state.index, selected)

        -- Price (red if whoever pays cannot afford it) and how many you have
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

    -- Footer: your gold and the last change (+N green when selling, -N red when buying)
    self:Tprint(videoPrincipal, vec2(3, 55), gameFont, nil, nil, nil, "You")
    self:Tprint(videoPrincipal, vec2(25, 55), gameFontAlter1, nil, nil, nil, tostring(player.gold))
    if state.popup and state.popup.timer > 0 then
        local amount = state.popup.amount
        self:Tprint(videoPrincipal, vec2(43, 55), amount >= 0 and gameFontAlter3 or gameFontAlter2,
            nil, nil, nil, (amount >= 0 and "+" or "")..amount)
    end
end

-- Shop help on video3: Z buys or sells, X leaves, up changes tab
function Utils:PrintTraderHint(state)
    videoOptions:Clear(color.black)
    videoOptions:DrawSprite(vec2(2, 1), guiButtons, 4, 0, color.white, color.clear)
    self:Tprint(videoOptions, vec2(16, 4), gameFont, nil, nil, nil, state.tab == "sell" and "Sell" or "Buy")
    videoOptions:DrawSprite(vec2(2, 15), guiButtons, 5, 0, color.white, color.clear)
    self:Tprint(videoOptions, vec2(16, 18), gameFont, nil, nil, nil, "Leave")
    self:Tprint(videoOptions, vec2(2, 29), gameFont, nil, nil, nil, state.onTabs and "L/R: tabs" or "Up: tabs")
end

---------------------------------------------------------------------------
-- Inn chest (Stash.lua): the shop screen (guiTrader cell 0) with tabs CHEST / BAG

local INK = Color(46, 34, 47)             -- #2e222f
local CHEST_BLUE = Color(77, 101, 180)    -- #4d65b4
local CHEST_LIGHT = Color(77, 155, 230)   -- #4d9be6
local CHEST_SHINE = Color(143, 211, 255)  -- #8fd3ff
local CHEST_DARK = Color(72, 74, 119)     -- #484a77
local CHEST_GOLD = Color(249, 194, 43)    -- #f9c22b
local CHEST_GOLD_DARK = Color(247, 150, 23) -- #f79617
local BAG_LIGHT = Color(190, 119, 43)     -- #be772b
local BAG_DARK = Color(138, 72, 54)       -- #8a4836

-- The blue chest of the portrait (16x14 at x 70..85, y 9..22); a glint blinks on the lid
local function DrawChestPortrait(frame)
    local v = videoPrincipal
    v:FillRect(vec2(71, 9), vec2(84, 9), INK)
    v:FillRect(vec2(70, 10), vec2(85, 22), INK)
    v:FillRect(vec2(71, 10), vec2(84, 14), CHEST_LIGHT)
    v:FillRect(vec2(72, 10), vec2(83, 10), CHEST_SHINE)
    v:FillRect(vec2(71, 16), vec2(84, 21), CHEST_BLUE)
    v:FillRect(vec2(71, 21), vec2(84, 21), CHEST_DARK)
    for _, x in ipairs({73, 81}) do
        v:FillRect(vec2(x, 10), vec2(x + 1, 14), CHEST_GOLD)
        v:FillRect(vec2(x, 16), vec2(x + 1, 21), CHEST_GOLD_DARK)
    end
    v:FillRect(vec2(76, 13), vec2(79, 18), INK)
    v:FillRect(vec2(77, 14), vec2(78, 17), CHEST_GOLD)
    v:FillRect(vec2(77, 16), vec2(78, 16), INK)
    if frame == 1 then
        v:SetPixel(vec2(83, 11), color.white)
    end
end

-- Mini chest (6x6) and mini bag (6x6) for the counts under the description
local function DrawMiniChest(x, y)
    local v = videoPrincipal
    v:FillRect(vec2(x, y), vec2(x + 5, y + 5), INK)
    v:FillRect(vec2(x + 1, y + 1), vec2(x + 4, y + 2), CHEST_LIGHT)
    v:FillRect(vec2(x + 1, y + 4), vec2(x + 4, y + 4), CHEST_BLUE)
    v:FillRect(vec2(x + 2, y + 2), vec2(x + 3, y + 3), CHEST_GOLD)
end

local function DrawMiniBag(x, y)
    local v = videoPrincipal
    v:FillRect(vec2(x + 2, y), vec2(x + 3, y), INK)
    v:FillRect(vec2(x, y + 1), vec2(x + 5, y + 5), INK)
    v:FillRect(vec2(x + 1, y + 2), vec2(x + 4, y + 4), BAG_LIGHT)
    v:FillRect(vec2(x + 1, y + 4), vec2(x + 4, y + 4), BAG_DARK)
    v:FillRect(vec2(x + 2, y + 1), vec2(x + 3, y + 1), CHEST_GOLD)
end

-- Inn chest screen (video1, covers the HUD).
--   state: gameState.trader with stash = true (tab "chest" or "bag", index, onTabs, scroll, popup)
--   list: Stash:GetList of the tab ({name, data, owned}); stash: gameState.stash
--   Same layout as the shop: 5x3 grid with the units of each stack, the chest in the portrait,
--   "Chest" and its stacks used (N/chestSlots) where the NPC's name and gold go, the item and
--   its description, and under them how many units are in the chest (mini chest) and in
--   the bag (mini bag). Footer: the bag's stacks (N/bagSlots) and the last move (+N / -N).
function Utils:PrintStashScreen(player, state, list, stash, chestSlots, bagSlots, frame)
    videoPrincipal:Clear(color.black)
    videoPrincipal:DrawSprite(vec2(0, 0), guiTrader, 0, 0, color.white, color.clear)
    -- No gold here: hide the three coins of the shop background
    videoPrincipal:FillRect(vec2(89, 17), vec2(94, 22), color.black)
    videoPrincipal:FillRect(vec2(70, 54), vec2(75, 59), color.black)
    videoPrincipal:FillRect(vec2(17, 55), vec2(22, 60), color.black)

    local bagTab = state.tab == "bag"
    if bagTab then
        videoPrincipal:FillRect(vec2(34, 1), vec2(64, 11), TAB_FILL)
    else
        videoPrincipal:FillRect(vec2(1, 1), vec2(31, 11), TAB_FILL)
    end
    local chestTab, bagTabName = Lang:T("CHEST"), Lang:T("BAG")
    self:Tprint(videoPrincipal, vec2(17 - #chestTab * 2, 3), bagTab and gameFont or gameFontAlter1, nil, nil, nil, chestTab, bagTab and TAB_OFF or nil)
    self:Tprint(videoPrincipal, vec2(49 - #bagTabName * 2, 3), bagTab and gameFontAlter1 or gameFont, nil, nil, nil, bagTabName, (not bagTab) and TAB_OFF or nil)
    if state.onTabs and math.floor(gdt.CPU0.Time * 3) % 2 == 0 then
        if bagTab then
            videoPrincipal:DrawRect(vec2(33, 0), vec2(65, 12), TAB_CURSOR)
        else
            videoPrincipal:DrawRect(vec2(0, 0), vec2(32, 12), TAB_CURSOR)
        end
    end

    -- Item grid with the units of each stack
    local cols, rows = 5, 3
    for row = 0, rows - 1 do
        for col = 0, cols - 1 do
            local entry = list[(row + state.scroll) * cols + col + 1]
            if entry then
                local pos = vec2(2 + col * 13, 14 + row * 13)
                videoPrincipal:DrawSprite(pos, BD.sheets.items, entry.data.spr[1], entry.data.spr[2], color.white, color.clear)
                if entry.owned > 1 then
                    self:Tprint(videoPrincipal, pos + vec2(entry.owned < 10 and 6 or 2, 4),
                        gameFontAlter1Shadow, nil, nil, nil, tostring(entry.owned))
                end
                self:DrawGemStar(videoPrincipal, pos, player, entry.name)
            end
        end
    end

    local selected = list[state.index]
    if selected and not state.onTabs then
        local i = state.index - 1
        local screenRow = math.floor(i / cols) - state.scroll
        if screenRow >= 0 and screenRow < rows then
            videoPrincipal:DrawSprite(vec2((i % cols) * 13, 12 + screenRow * 13), guiSelectors, 0, 0, color.white, color.clear)
        end
    end

    local totalRows = math.ceil(#list / cols)
    if state.scroll > 0 then
        videoPrincipal:FillTriangle(vec2(62, 55), vec2(60, 57), vec2(64, 57), color.white)
    end
    if totalRows > state.scroll + rows then
        videoPrincipal:FillTriangle(vec2(60, 59), vec2(64, 59), vec2(62, 61), color.white)
    end

    -- Chest panel: portrait, name and stacks used
    local used = 0
    for _ in pairs(stash) do used = used + 1 end
    DrawChestPortrait(frame)
    self:Tprint(videoPrincipal, vec2(89, 8), gameFontAlter1, nil, nil, nil, "Chest")
    self:Tprint(videoPrincipal, vec2(89, 17), used >= chestSlots and gameFontAlter2 or gameFont,
        nil, nil, nil, used.."/"..chestSlots)

    if selected then
        PrintPanelItem(self, player, "stash:"..state.tab..":"..state.index, selected)
        -- Units in the chest (left) and in the bag (right)
        DrawMiniChest(70, 54)
        self:Tprint(videoPrincipal, vec2(78, 54), gameFontAlter1, nil, nil, nil, tostring(stash[selected.name] or 0))
        local inBag = tostring(player.inventory[selected.name] or 0)
        local x = 127 - #inBag * 4
        DrawMiniBag(x - 8, 54)
        self:Tprint(videoPrincipal, vec2(x, 54), gameFont, nil, nil, nil, inBag)
    else
        local msg = Lang:T(bagTab and "Your bag is empty." or "Your chest is empty.")
        for n, line in ipairs(WrappedLines(self, msg, 14, 3)) do
            self:Tprint(videoPrincipal, vec2(70, 22 + n * 7), gameFont, nil, nil, nil, line)
        end
    end

    -- Footer: the bag's stacks and the last move (+N taken green, -N stored red)
    local bagUsed = 0
    for _ in pairs(player.inventory) do bagUsed = bagUsed + 1 end
    self:Tprint(videoPrincipal, vec2(3, 55), bagUsed >= bagSlots and gameFontAlter2 or gameFont,
        nil, nil, nil, Lang:F("Bag %s/%s", bagUsed, bagSlots))
    if state.popup and state.popup.timer > 0 then
        local amount = state.popup.amount
        self:Tprint(videoPrincipal, vec2(48, 55), amount >= 0 and gameFontAlter3 or gameFontAlter2,
            nil, nil, nil, (amount >= 0 and "+" or "")..amount)
    end
end

-- Inn chest help on video3: Z moves one unit, A the whole stack, X closes, up changes tab
function Utils:PrintStashHint(state)
    videoOptions:Clear(color.black)
    videoOptions:DrawSprite(vec2(2, 1), guiButtons, 4, 0, color.white, color.clear)
    self:Tprint(videoOptions, vec2(16, 4), gameFont, nil, nil, nil, state.tab == "bag" and "Store" or "Take")
    videoOptions:DrawSprite(vec2(2, 15), guiButtons, 5, 0, color.white, color.clear)
    self:Tprint(videoOptions, vec2(16, 18), gameFont, nil, nil, nil, "Close")
    videoOptions:DrawSprite(vec2(64, 15), guiButtons, 1, 0, color.white, color.clear)
    self:Tprint(videoOptions, vec2(78, 18), gameFont, nil, nil, nil, "All")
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
-- World map (M key). The data and navigation are in WorldMap; here it is only drawn.
--   Layers: map art (128x64), fog (8x8 cells), dotted paths, icons (8x8,
--   centred on x,y), player marker, cursor corners and labels.
local MAP_KNOWN_TINT = Color(120, 120, 120)  -- place revealed but not visited
local MAP_CURSOR = Color(249, 194, 43)
local MAP_LABEL_BG = Color(0, 0, 0)

-- Label with a black background (the text already translated); x is adjusted so it fits on screen
local function MapLabel(self, x, y, txt)
    local w = #txt * 4
    x = math.max(1, math.min(127 - w, x))
    videoPrincipal:FillRect(vec2(x - 1, y - 1), vec2(x + w, y + 6), MAP_LABEL_BG)
    self:Tprint(videoPrincipal, vec2(x, y), gameFont, nil, nil, nil, txt, color.white, 32)
end

-- Row of a place icon in C1MapIcons: 0-31 in row 0 and from 32 in row 2
-- (row 1 holds the "?", the marker and the fog)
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

    -- Fog: cell covered if its place is not visited; edge if it touches a cleared one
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

    -- State of each node (only once per frame)
    local states, byId = {}, {}
    for i, node in ipairs(map.nodes) do
        states[i] = WorldMap:State(flags, map, node)
        byId[node.id] = i
    end

    -- Dotted paths between two visible places, without going over the icons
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

    -- Icons: visited as is, revealed darkened, nearby as "?"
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

    -- Player marker (bobbing) over their place
    local here = WorldMap:PlayerIndex(view.map, place)
    if here then
        local node = map.nodes[here]
        local bob = math.floor(gdt.CPU0.Time * 3) % 2
        videoPrincipal:DrawSprite(vec2(node.x - 4, node.y - 13 + bob), icons, 1, 1, color.white, color.clear)
    end

    -- Cursor: four corners around the icon
    local cur = map.nodes[view.cursor]
    if cur then
        local x0, y0, x1, y1 = cur.x - 6, cur.y - 6, cur.x + 5, cur.y + 5
        for _, c in ipairs({{x0, y0, 1, 1}, {x1, y0, -1, 1}, {x0, y1, 1, -1}, {x1, y1, -1, -1}}) do
            videoPrincipal:DrawLine(vec2(c[1], c[2]), vec2(c[1] + c[3] * 2, c[2]), MAP_CURSOR)
            videoPrincipal:DrawLine(vec2(c[1], c[2]), vec2(c[1], c[2] + c[4] * 2), MAP_CURSOR)
        end
    end

    -- Labels: map name at the bottom left; name of the targeted place next to it
    MapLabel(self, 1, 57, Lang:T(map.name))
    if cur and states[view.cursor] then
        local name = (states[view.cursor] == "near") and "???" or Lang:T(cur.name)
        local y = (cur.y < 46) and (cur.y + 8) or (cur.y - 14)
        MapLabel(self, cur.x - #name * 2, y, name)
    end
end

-- Map help on video3: Z enters (if the place has a map and is visited), X goes back or closes,
-- and the state of the targeted place
-- travel: "go" (Z travels to that place), "no" (it has travel but not now) or nil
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
    -- A: quest journal, on the same row as X (fits in the 94 px of the options)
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

-- Quest journal (A on the map), on video1.
--   quests: list from Chapters:Quests ({name, state, hint, place, reward}); index: the selected one;
--   scroll: first row.
-- Title at y=1, 4 rows of 8 px from y=10 (log option marker and name at x=11: white if
-- open, green with a check at x=119 if done and red with a cross if failed), line at y=43
-- and the hint in 2 lines of 31 at y=46 and 53 (with a map marker at x=119 if it has a place).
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
    -- Arrows if there are more rows above or below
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

-- Journal hint on video3: Z shows the quest's place on the map (if it has one),
-- X goes back, A too (to the map), and the quest count
function Utils:PrintQuestsHint(quest, openCount, doneCount, aLabel)
    videoOptions:Clear(color.black)
    if quest and quest.place then
        videoOptions:DrawSprite(vec2(2, 1), guiButtons, 4, 0, color.white, color.clear)
        self:Tprint(videoOptions, vec2(16, 4), gameFont, nil, nil, nil, "See on map")
    end
    videoOptions:DrawSprite(vec2(2, 15), guiButtons, 5, 0, color.white, color.clear)
    self:Tprint(videoOptions, vec2(16, 18), gameFont, nil, nil, nil, "Back")
    videoOptions:DrawSprite(vec2(64, 15), guiButtons, 1, 0, color.white, color.clear)
    self:Tprint(videoOptions, vec2(78, 18), gameFont, nil, nil, nil, aLabel or "Map")
    self:Tprint(videoOptions, vec2(2, 29), gameFont, nil, nil, nil,
        Lang:F("Open: %s  Done: %s", openCount, doneCount))
end

-- Reward of the selected quest, on video2 (the log) while the journal is open.
-- Row 0: label (yellow "Reward", green "Received" or red "Lost") and, on the right, EXP and gold.
-- Rows y=8, 16 and 24: the items (8x8 icon and name; repeats with "x2").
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
    -- EXP and gold right aligned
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
    -- Items grouped by name, in the order they come out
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

function Utils:PrintDecisionOptions(options, selectedIndex)
    -- Same list as ShowOptions, on video3 (decisions, shop and combat menu)
    self:ShowOptions(gdt.VideoChip2, options, selectedIndex)
end

-- cost: skill points it costs (optional; shown in the question)
function Utils:PrintSkillConfirmation(videoChip, gameFont, guiExtraWindow, guiButtons, cost)
    -- Window position and size
    -- Window: 16,16 to 111,47 (96x32)
    local windowX = 16
    local windowY = 16
    
    
    -- Draw confirmation window (sprite index 0,1 not 0,0)
    videoChip:DrawSprite(vec2(windowX, windowY), guiExtraWindow, 0, 1, color.white, color.clear)
    
    -- Text centred in the 96 px window: "Learn skill? (N pts)" or "Learn skill?"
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
    
    local y = 2  -- Y position for all icons (1 px under the border)
    
    -- Draw buffs
    for i, buffName in ipairs(buffNames) do
        local statusData = CombatSystem.StatusEffects[buffName]
        if statusData then
            local isActive = player.buffs and player.buffs[buffName] and player.buffs[buffName] > 0
            
            -- Use color.white for active ones, grey for inactive ones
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
            
            -- Use color.white for active ones, grey for inactive ones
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