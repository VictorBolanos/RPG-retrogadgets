-- BD.lua - Base de datos del cartucho activo (comun a todos los cartuchos).
-- Empieza vacia. Al meter un cartucho, Cartridge:Load la rellena con los datos de su
-- CNData.lua (weapons, armor, consumables, misc, recetas, skills, enemies, npcs...) y con
-- sus hojas de sprites en BD.sheets. Todos los scripts hacen require de esta tabla y leen
-- BD.xxx al usarla, asi que se rellena en el sitio (sin cambiar la referencia).
--
-- BD.sheets (del manifiesto CNMain.lua del cartucho):
--   items, skills, enemies, npcs: hojas de iconos, skills, enemigos y NPCs
--   backgrounds = {clave = hoja}: fondos de escena por phase.background
--   defaultBackground: clave del fondo que se usa si la fase pide uno que no existe
--   title: imagen de titulo del cartucho (es tambien su pegatina)

local BD = {}

-- Vacia la tabla y copia en ella los datos y las hojas del cartucho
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
