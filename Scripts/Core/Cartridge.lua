-- Cartridge.lua - Cartridges: detection, content loading and LED (common to all).
-- The console (CPU0) runs everything; each cartridge only carries its connector, its FlashMemory
-- (the save) and a LED (Led or LedButton). It needs no CPU. Its content (data, chapters and sheets) is in the repo,
-- in Scripts/Carts/CartN/ and Img/Carts/CartN/, and is loaded with the CNMain.lua manifest.
local BD = require("/Scripts/Data/BD.lua")
local Chapters = require("/Scripts/Core/Chapters.lua")
local Lang = require("/Scripts/Core/Lang.lua")
local WorldMap = require("/Scripts/Core/WorldMap.lua")
local Sound = require("/Scripts/Core/Sound.lua")

local Cartridge = {}

-- One slot per physical cartridge. load = nil: cartridge without a game yet.
-- led: name of the cartridge's LED; if it does not exist (for example, if the LedButton is swapped
-- for a Led), any Led* on the cartridge's board is looked for (FindOnBoard).
-- legacySave: FlashMemory the save is copied from if the cartridge's one is empty
-- (cartridge 1 inherits the save that used to be kept in the console).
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
local LED_ON = Color(56, 183, 100)   -- Resurrect 64 green

Cartridge.current = nil    -- loaded slot; Eject() forgets it when the cartridge is pulled out
Cartridge.manifest = nil   -- CNMain manifest of the loaded slot

-- Module by name, or nil if it does not exist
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

-- First module whose name starts with prefix on the board where the connector is
-- connectorName (gdt.Motherboards: list of boards, each with its modules by name)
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

-- LED of the slot: the listed one or, if missing, the first on its board (remembered)
local function SlotLed(slot)
    if slot.ledModule == nil then
        slot.ledModule = Module(slot.led) or FindOnBoard(slot.connector, "Led") or false
    end
    return slot.ledModule or nil
end

-- Turns a LedButton (LedState/LedColor) or a Led (State/Color) on or off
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

-- Slot of the cartridge plugged into the console, or nil if there is none
function Cartridge:Detect()
    local mc0 = Module(CONSOLE_CONNECTOR)
    if not mc0 or not Get(mc0, "IsConnected") then
        return nil
    end
    -- First by the attached connector; if it cannot be compared, by the one that says it is connected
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

-- Loads the slot's content into BD and Chapters. Returns the manifest, or nil if it has no game.
function Cartridge:Load(slot)
    if not slot.load then return nil end
    local manifest = slot.load()
    BD:Fill(manifest.data, manifest.sheets)
    Chapters.list = manifest.chapters.list
    Lang:SetCart(manifest.lang)  -- cartridge translations (CNLang.lua), or nil
    WorldMap:SetCart(manifest.map)  -- cartridge maps (CNMap.lua), or nil: no map
    Sound:SetCart(manifest.sound)  -- cartridge music (sound.music), or nil: no music
    Sound:ResetMusic()
    self.current = slot
    self.manifest = manifest
    return manifest
end

-- Forgets the loaded cartridge (when pulled out): the next one inserted starts from scratch
function Cartridge:Eject()
    self.current = nil
    Sound:SetCart(nil)
end

-- FlashMemory of the loaded cartridge's save (the listed one or, if missing, the one on its board)
function Cartridge:Flash()
    if not self.current then return nil end
    return Module(self.current.flash) or FindOnBoard(self.current.connector, "FlashMemory")
end

function Cartridge:LegacyFlash()
    return self.current and self.current.legacySave and Module(self.current.legacySave) or nil
end

-- Lights the active cartridge's LED and turns off the others
function Cartridge:UpdateLeds(activeSlot)
    for _, slot in ipairs(self.slots) do
        local led = SlotLed(slot)
        if led then
            SetLed(led, slot == activeSlot)
        end
    end
end

return Cartridge
