-- BD.lua - Database of the active cartridge (common to all cartridges).
-- Starts empty. On inserting a cartridge, Cartridge:Load fills it with the data of its
-- CNData.lua (weapons, armor, consumables, misc, recipes, skills, enemies, npcs...) and with
-- its sprite sheets in BD.sheets. Every script requires this table and reads
-- BD.xxx when using it, so it is filled in place (without changing the reference).
--
-- BD.sheets (from the cartridge's CNMain.lua manifest):
--   items, skills, enemies, npcs: icon, skill, enemy and NPC sheets
--   backgrounds = {key = sheet}: scene backgrounds by phase.background
--   defaultBackground: key of the background used if the phase asks for one that does not exist
--   title: the cartridge's title image (also its sticker)

local BD = {}

-- Empties the table and copies the cartridge's data and sheets into it
function BD:Fill(data, sheets)
    for key, value in pairs(self) do
        if type(value) ~= "function" then
            self[key] = nil
        end
    end
    for key, value in pairs(data) do
        self[key] = value
    end
    self.sheets = sheets
end

return BD
