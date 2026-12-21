-- Cartridge.lua - Cartuchos: deteccion, carga del contenido y LED (comun a todos).
-- La consola (CPU0) ejecuta todo; cada cartucho solo lleva su conector, su FlashMemory
-- (la partida) y un LED (Led o LedButton). No necesita CPU. Su contenido (datos, capitulos y hojas) esta en el repo,
-- en Scripts/Carts/CartN/ e Img/Carts/CartN/, y se carga con el manifiesto CNMain.lua.
local BD = require("/Scripts/Data/BD.lua")
local Chapters = require("/Scripts/Core/Chapters.lua")
local Lang = require("/Scripts/Core/Lang.lua")
local WorldMap = require("/Scripts/Core/WorldMap.lua")
local Sound = require("/Scripts/Core/Sound.lua")

local Cartridge = {}

-- Un hueco por cartucho fisico. load = nil: cartucho sin juego todavia.
-- led: nombre del LED del cartucho; si no existe (por ejemplo, si se cambia el LedButton
-- por un Led), se busca cualquier Led* en la placa del cartucho (FindOnBoard).
-- legacySave: FlashMemory de la que se copia la partida si la del cartucho esta vacia
-- (el cartucho 1 hereda la partida que antes se guardaba en la consola).
Cartridge.slots = {
    {
        id = 1, connector = "MagneticConnector1", flash = "FlashMemory3", led = "LedButton13",
        legacySave = "FlashMemory0",
        load = function() return require("/Scripts/Carts/Cart1/C1Main.lua") end
    },
    { id = 2, connector = "MagneticConnector2", flash = "FlashMemory2", led = "LedButton16" },
    { id = 3, connector = "MagneticConnector3", flash = "FlashMemory4", led = "LedButton17" }
}

local CONSOLE_CONNECTOR = "MagneticConnector0"
local LED_ON = Color(56, 183, 100)   -- verde de Resurrect 64

Cartridge.current = nil    -- hueco cargado; Eject() lo olvida al sacar el cartucho
Cartridge.manifest = nil   -- manifiesto CNMain del hueco cargado

-- Modulo por nombre, o nil si no existe
local function Module(name)
    local ok, m = pcall(function() return gdt[name] end)
    if ok then return m end
    return nil
end

local function Get(obj, key)
    local ok, v = pcall(function() return obj[key] end)
    if ok then return v end
    return nil
end

-- Primer modulo cuyo nombre empieza por prefix en la placa donde esta el conector
-- connectorName (gdt.Motherboards: lista de placas, cada una con sus modulos por nombre)
local function FindOnBoard(connectorName, prefix)
    local ok, found = pcall(function()
        for _, board in gdt.Motherboards do
            local has = false
            for name, _ in board do
                if name == connectorName then has = true break end
            end
            if has then
                for name, module in board do
                    if string.sub(name, 1, #prefix) == prefix then return module end
                end
            end
        end
        return nil
    end)
    if ok then return found end
    return nil
end

-- LED del hueco: el de la lista o, si no esta, el primero de su placa (se recuerda)
local function SlotLed(slot)
    if slot.ledModule == nil then
        slot.ledModule = Module(slot.led) or FindOnBoard(slot.connector, "Led") or false
    end
    return slot.ledModule or nil
end

-- Enciende o apaga un LedButton (LedState/LedColor) o un Led (State/Color)
local function SetLed(led, on)
    local okButton = pcall(function()
        led.LedColor = LED_ON
        led.LedState = on
    end)
    if not okButton then
        pcall(function()
            led.Color = LED_ON
            led.State = on
        end)
    end
end

-- Hueco del cartucho puesto en la consola, o nil si no hay ninguno
function Cartridge:Detect()
    local mc0 = Module(CONSOLE_CONNECTOR)
    if not mc0 or not Get(mc0, "IsConnected") then
        return nil
    end
    -- Primero por el conector enganchado; si no se puede comparar, por el que dice estar conectado
    local attached = Get(mc0, "AttachedConnector")
    if attached ~= nil then
        for _, slot in ipairs(self.slots) do
            local mc = Module(slot.connector)
            if mc and attached == mc then return slot end
        end
    end
    for _, slot in ipairs(self.slots) do
        local mc = Module(slot.connector)
        if mc and Get(mc, "IsConnected") then return slot end
    end
    return nil
end

-- Carga el contenido del hueco en BD y Chapters. Devuelve el manifiesto, o nil si no tiene juego.
function Cartridge:Load(slot)
    if not slot.load then return nil end
    local manifest = slot.load()
    BD:Fill(manifest.data, manifest.sheets)
    Chapters.list = manifest.chapters.list
    Lang:SetCart(manifest.lang)  -- traducciones del cartucho (CNLang.lua), o nil
    WorldMap:SetCart(manifest.map)  -- mapas del cartucho (CNMap.lua), o nil: sin mapa
    Sound:SetCart(manifest.sound)  -- musica del cartucho (sound.music), o nil: sin musica
    Sound:ResetMusic()
    self.current = slot
    self.manifest = manifest
    return manifest
end

-- Olvida el cartucho cargado (al sacarlo): el siguiente que entre arranca de cero
function Cartridge:Eject()
    self.current = nil
    Sound:SetCart(nil)
end

-- FlashMemory de la partida del cartucho cargado (la de la lista o, si no esta, la de su placa)
function Cartridge:Flash()
    if not self.current then return nil end
    return Module(self.current.flash) or FindOnBoard(self.current.connector, "FlashMemory")
end

function Cartridge:LegacyFlash()
    return self.current and self.current.legacySave and Module(self.current.legacySave) or nil
end

-- Enciende el LED del cartucho activo y apaga los demas
function Cartridge:UpdateLeds(activeSlot)
    for _, slot in ipairs(self.slots) do
        local led = SlotLed(slot)
        if led then
            SetLed(led, slot == activeSlot)
        end
    end
end

return Cartridge
