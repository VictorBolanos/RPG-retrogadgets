-- Lang.lua - Idiomas (comun a todos los cartuchos): ingles (en) y castellano (es).
-- El texto de origen esta siempre en ingles y sirve de clave: T("Continue") -> "Continuar".
-- Busca primero en el diccionario del cartucho (SetCart, CNLang.lua) y despues en el de la
-- consola (abajo). Si no hay entrada, devuelve el ingles tal cual.
-- Utils:Tprint traduce cada texto que pinta, asi que los textos fijos (opciones, nombres,
-- dialogos, mensajes del log) se traducen solos. Los mensajes con datos se montan con
-- F(formato, ...), que traduce el formato (siempre con %s; "%%" para el %).
-- El castellano va en ASCII mas la enye: sin tildes ni signos de apertura (las fuentes no los
-- tienen). La ñ y la Ñ se escriben tal cual (UTF-8) y Glyphs() las pasa a los bytes 1 y 2,
-- donde las fuentes (Img/Fonts, celdas 1,0 y 2,0) tienen sus glifos. Asi cada una ocupa un
-- caracter y los anchos (#texto) cuadran.
-- El idioma es un ajuste de la consola: se guarda en FlashMemory0 (campo lang).

local Lang = {}

Lang.code = "en"      -- "en" o "es"
Lang.index = 0        -- columna de las hojas GUI con texto pintado (0 = ingles, 1 = castellano)
Lang.chosen = false   -- true si ya se eligio idioma alguna vez (si no, sale la pantalla de idioma)
Lang.codes = {"en", "es"}
Lang.names = {en = "English", es = "Castellano"}

local cartDict = nil  -- {es = {...}} del cartucho cargado

-- ñ (UTF-8 C3 B1) y Ñ (C3 91) -> bytes 1 y 2 (glifos de la fila 0 de las fuentes)
local GLYPHS = {["\195\177"] = "\1", ["\195\145"] = "\2"}

function Lang:Glyphs(s)
    return (string.gsub(s, "\195[\177\145]", GLYPHS))
end

-- Pasa a glifos todos los textos de un diccionario {code = {clave = texto}} (en el sitio)
local function PrepareDict(dict)
    for _, entries in pairs(dict or {}) do
        for k, v in pairs(entries) do
            entries[k] = Lang:Glyphs(v)
        end
    end
end

-- Diccionario de la consola: textos de GameController, Utils y Scripts/Core
local console = {
    es = {
        -- Consola, titulo y guardado
        ["Continue"] = "Continuar",
        ["New game"] = "Nueva partida",
        ["Settings"] = "Ajustes",
        ["Language"] = "Idioma",
        ["Volume"] = "Volumen",
        ["Music"] = "Musica",
        ["Boot intro"] = "Arranque",
        ["On"] = "Si",
        ["Off"] = "No",
        ["Left/Right: change"] = "Izq/Der: cambiar",
        ["Saved game found"] = "Partida guardada",
        ["GAME OVER"] = "FIN DE PARTIDA",
        ["Permadeath: no retries"] = "Muerte permanente",
        ["Press Z for a new game"] = "Z: partida nueva",
        ["Permadeath: death is final."] = "Muerte permanente. Cuidado!",
        ["Insert a cartridge"] = "Inserta un cartucho",
        ["into any slot"] = "en cualquier ranura",
        ["No game on this cartridge"] = "El cartucho no tiene juego",
        ["Try another one"] = "Prueba con otro",
        ["No\ncartridge"] = "Sin\ncartucho",
        ["Empty\ncartridge"] = "Cartucho\nvacio",
        ["Press a key\nto continue"] = "Pulsa una\ntecla",
        ["Game loaded."] = "Partida cargada.",
        ["Game saved."] = "Partida guardada.",
        ["Save failed: cartridge memory full?"] = "Error al guardar: memoria del cartucho llena?",
        -- Mapa del mundo (tecla M)
        ["New place: %s"] = "Nuevo lugar: %s",
        ["Your map has new places."] = "Tu mapa tiene sitios nuevos.",
        ["You are here"] = "Estas aqui",
        ["Visited"] = "Visitado",
        ["Not visited"] = "Sin visitar",
        ["Unexplored"] = "Sin explorar",
        ["Enter"] = "Entrar",
        ["Back"] = "Volver",
        ["Close"] = "Cerrar",
        ["Travel"] = "Viajar",
        ["Can't travel now"] = "Ahora no puedes ir",
        ["You travel to %s."] = "Viajas a %s.",
        ["Where to?"] = "A donde vas?",
        ["Stay"] = "Quedarse",
        -- Misiones y recompensas de la historia
        ["New quest: %s"] = "Nueva mision: %s",
        ["Quest done: %s"] = "Mision hecha: %s",
        ["Quests"] = "Misiones",
        ["Explore"] = "Explorar",
        -- Peligros de zona
        ["Bitter cold here. Wear something WARM."] = "Hace un frio atroz. Ponte algo de ABRIGO.",
        ["The cold bites: -%s HP"] = "El frio muerde: -%s HP",
        ["Scorching heat. Wear something COOL."] = "Calor abrasador. Ponte algo FRESCO.",
        ["The heat burns: -%s HP"] = "El calor quema: -%s HP",
        ["Pitch dark. Rolls are harder without LIGHT."] = "Oscuridad total. Sin LUZ, las tiradas cuestan mas.",
        ["Foul gas here. A FILTER mask would help."] = "Aqui hay gas. Una mascara con FILTRO ayudaria.",
        ["The gas chokes you: -%s HP"] = "El gas te ahoga: -%s HP",
        ["You lose %s HP"] = "Pierdes %s HP",
        ["Your gear protects you here."] = "Tu equipo te protege aqui.",
        -- Forja
        ["+%s: %sx material, %s gold"] = "+%s: %sx material, %s oro",
        ["Each piece is forged with its material: iron, steel, leather, linen or wood."] = "Cada pieza se forja con su material: hierro, acero, cuero, lino o madera.",
        ["What should I forge?"] = "Que forjo?",
        ["Nothing to forge."] = "No hay nada que forjar.",
        ["You need %s %s, %s gold."] = "Te faltan %s %s, %s oro.",
        ["%s is now +%s!"] = "%s ahora es +%s!",
        ["Hard to see: -%s to the roll."] = "No se ve: -%s a la tirada.",
        ["%s is enraged!"] = "%s se enfurece!",
        ["%s calls for help!"] = "%s pide ayuda!",
        ["%s heals %s HP!"] = "%s recupera %s HP!",
        ["%s gathers its strength..."] = "%s reune fuerzas...",
        ["You search the area..."] = "Registras la zona...",
        ["You find nothing of use."] = "No encuentras nada util.",
        ["Quest done."] = "Mision hecha.",
        ["No quests yet."] = "Aun no hay misiones.",
        ["Map"] = "Mapa",
        ["Open: %s  Done: %s"] = "Abiertas: %s Hechas: %s",
        ["Too late. This quest is lost."] = "Demasiado tarde. Mision perdida.",
        ["See on map"] = "Ver en mapa",
        ["Reward:"] = "Recompensa:",
        ["Received:"] = "Recibido:",
        ["Lost:"] = "Perdido:",
        ["Unknown"] = "Desconocida",
        ["Nothing"] = "Nada",
        ["EXP %s"] = "EXP %s",
        ["You gained %s EXP"] = "Ganas %s EXP",
        ["Language: English"] = "Idioma: castellano",
        ["Sound: %s%%"] = "Sonido: %s%%",
        ["Sound off"] = "Sonido apagado",
        ["Sound on"] = "Sonido encendido",

        -- Inventario, ficha y recetas
        ["Crafted: %s"] = "Fabricado: %s",
        ["Unequip"] = "Quitar",
        ["Take off the equipped item."] = "Quita el objeto equipado.",
        ["No special effects"] = "Sin efectos especiales",
        ["Equip"] = "Equipar",
        ["Drop"] = "Tirar",
        ["Use"] = "Usar",
        ["Recipes"] = "Recetas",
        ["No recipes discovered yet!"] = "Aun no conoces recetas!",
        ["No recipes found for this item!"] = "No hay recetas con este objeto!",
        ["Missing ingredients!"] = "Faltan ingredientes!",
        ["Tool needed: %s"] = "Necesitas: %s",
        ["Tool: OK"] = "Herramienta: si",
        ["Tool: none"] = "Herramienta: no",
        ["Not enough inventory space"] = "No hay sitio en el inventario",
        ["Recipe completed!"] = "Receta completada!",
        ["Inventory full (30 slots max)"] = "Inventario lleno (30 huecos max)",
        ["Error: Result item not found"] = "Error: no existe el resultado",
        ["Error adding item"] = "Error al añadir el objeto",

        -- Tecnicas (skills)
        ["%s is passive: always active."] = "%s es pasiva: siempre activa.",
        ["You can't learn %s yet."] = "Aun no puedes aprender %s.",
        ["%s requires level %s."] = "%s requiere nivel %s.",
        ["%s requires %s first."] = "%s requiere antes %s.",
        ["another skill"] = "otra tecnica",
        ["%s needs %s skill points."] = "%s necesita %s puntos de tecnica.",
        ["Cost: %s pt"] = "Coste: %s pt",
        ["Cost: %s pts"] = "Coste: %s pts",
        ["Learn skill?"] = "Aprender tecnica?",
        ["Learn for %s pt?"] = "Aprender por %s pt?",
        ["Learn for %s pts?"] = "Aprender por %s pts?",
        ["Skill learned!"] = "Tecnica aprendida!",
        ["Skill equipped"] = "Tecnica equipada",
        ["Skill unequipped"] = "Tecnica desequipada",
        ["%s has no mana!"] = "%s no tiene mana!",
        ["%s used %s on all enemies!"] = "%s usa %s contra todos!",
        ["%s recovers %s HP"] = "%s recupera %s HP",
        ["%s shakes off all ailments!"] = "%s se libra de todos los males!",
        ["%s gains %s!"] = "%s obtiene %s!",
        ["Critical! %s takes %s damage!"] = "Critico! %s recibe %s de daño!",
        ["%s takes %s damage"] = "%s recibe %s de daño",
        ["%s misses %s!"] = "%s falla contra %s!",
        ["Miss"] = "Fallo",
        ["Nothing left to steal"] = "No queda nada que robar",
        ["You steal %s gold!"] = "Robas %s de oro!",
        ["%s loses all buffs!"] = "%s pierde todas sus mejoras!",
        ["%s has no buffs"] = "%s no tiene mejoras",
        ["%s is %s!"] = "%s sufre %s!",
        ["%s is immune!"] = "%s es inmune!",

        -- Combate
        ["Attack"] = "Atacar",
        ["Defend"] = "Defender",
        ["Use Item"] = "Usar objeto",
        ["Flee (%s%%)"] = "Huir (%s%%)",
        ["Not enough mana for %s!"] = "No hay mana para %s!",
        ["Choose target"] = "Elige objetivo",
        ["Z: OK  X: Back"] = "Z: OK  X: Atras",
        ["A %s appears!"] = "Aparece %s!",
        ["Enemies appear: %s!"] = "Aparecen enemigos: %s!",
        ["%s is defeated!"] = "Derrotas a %s!",
        ["You raise your guard. +%s MP"] = "Te pones en guardia. +%s MP",
        ["You raise your guard."] = "Te pones en guardia.",
        ["You run away! (%s%%)"] = "Huyes! (%s%%)",
        ["You couldn't escape! (%s%%)"] = "No logras escapar! (%s%%)",
        ["You are %s and can't act!"] = "Estas %s y no puedes actuar!",
        ["%s is %s and can't act!"] = "%s esta %s y no puede actuar!",
        ["frozen"] = "congelado",
        ["paralyzed"] = "paralizado",
        ["Confused! You hit yourself for %s damage!"] = "Confuso! Te golpeas: %s de daño!",
        ["Critical hit! %s takes %s damage!"] = "Critico! %s recibe %s de daño!",
        ["You attack %s: %s damage"] = "Atacas a %s: %s de daño",
        ["%s used %s!"] = "%s usa %s!",
        ["Victory!"] = "Victoria!",
        ["You gained %s EXP and %s gold"] = "Ganas %s EXP y %s de oro",
        ["Level up! You are now level %s!"] = "Subes de nivel! Ahora eres nivel %s!",
        ["+%s stat pts (S), +%s skill pts (D). HP and MP restored."] = "+%s pts de atributo (S), +%s pts de tecnica (D). HP y MP restaurados.",
        ["You have been defeated..."] = "Has sido derrotado...",
        ["%s is confused and hits itself for %s!"] = "%s, confuso, se golpea: %s!",
        ["%s uses %s but misses!"] = "%s usa %s pero falla!",
        ["%s uses %s! Critical! %s damage!"] = "%s usa %s! Critico! %s de daño!",
        ["%s uses %s: %s damage (guarded)"] = "%s usa %s: %s de daño (en guardia)",
        ["%s uses %s: %s damage"] = "%s usa %s: %s de daño",
        ["You suffer %s!"] = "Sufres %s!",
        ["%s takes %s from %s!"] = "%s recibe %s por %s!",
        ["%s regenerates %s HP!"] = "%s regenera %s HP!",
        ["Strike"] = "Golpe",
        ["Dark spell"] = "Hechizo oscuro",
        ["Regen heals %s HP!"] = "Regen cura %s HP!",
        ["%s deals %s damage!"] = "%s causa %s de daño!",
        ["Starving! -3 HP"] = "Hambre extrema! -3 HP",
        ["Hungry -1 HP"] = "Hambre -1 HP",
        ["You faint! Lose %s EXP"] = "Te desmayas! Pierdes %s EXP",

        -- Estados (CombatSystem.StatusEffects)
        ["Regen"] = "Regen",
        ["Shield"] = "Escudo",
        ["Strength"] = "Fuerza",
        ["Haste"] = "Prisa",
        ["Focus"] = "Foco",
        ["Berserk"] = "Furia",
        ["Bleeding"] = "Sangrado",
        ["Poison"] = "Veneno",
        ["Burn"] = "Quemadura",
        ["Freeze"] = "Congelacion",
        ["Paralyze"] = "Paralisis",
        ["Confusion"] = "Confusion",
        ["Recovers 10% max HP per turn"] = "Recupera 10% HP max por turno",
        ["Reduces damage taken by 40%"] = "Reduce el daño recibido 40%",
        ["Increases ATK by 40%"] = "Aumenta ATQ un 40%",
        ["Increases Dodge by 30% and Crit by 15%"] = "Esquiva +30% y Crit +15%",
        ["+50% accuracy and +30% Magic ATK"] = "+50% precision y +30% ATQ magico",
        ["ATK +60%, DEF -40%"] = "ATQ +60%, DEF -40%",
        ["Loses 6% max HP per turn"] = "Pierde 6% HP max por turno",
        ["Loses 8% max HP per turn"] = "Pierde 8% HP max por turno",
        ["Loses 10% max HP per turn, -30% DEF"] = "Pierde 10% HP max por turno, -30% DEF",
        ["Skips next turn and takes +40% damage"] = "Pierde el turno y recibe +40% daño",
        ["50% chance to skip turn"] = "50% de perder el turno",
        ["40% chance to hit self"] = "40% de golpearse a si mismo",

        -- Historia (Chapters)
        ["You give: %sx %s"] = "Entregas: %sx %s",
        ["You get: %s"] = "Obtienes: %s",
        ["No room for %s"] = "No cabe: %s",
        ["%s check: %s + %s = %s vs %s"] = "Tirada de %s: %s + %s = %s vs %s",
        [" Success!"] = " Exito!",
        [" Fail!"] = " Fallo!",
        ["Str"] = "Fue",
        ["Agi"] = "Agi",
        ["Dex"] = "Des",
        ["Int"] = "Int",
        ["Vit"] = "Vit",
        ["HP and MP restored. +40 sleep, -10 hunger."] = "HP y MP restaurados. +40 sueño, -10 hambre.",
        ["End of Chapter %s"] = "Fin del capitulo %s",
        ["CHAPTER %s"] = "CAPITULO %s",
        ["PROLOGUE"] = "PROLOGO",
        ["To be continued..."] = "Continuara...",

        -- Tienda (Trader)
        ["You"] = "Tu",
        ["BUY"] = "COMPRA",
        ["SELL"] = "VENTA",
        ["Buy"] = "Comprar",
        ["Sell"] = "Vender",
        ["Leave"] = "Salir",
        ["L/R: tabs"] = "I/D: pestaña",
        ["Up: tabs"] = "Arr: pestaña",
        ["Nothing he wants to buy."] = "No quiere comprar nada.",
        ["Sold out."] = "Agotado.",
        ["Sold out"] = "Agotado",
        ["%s is sold out."] = "Agotado: %s.",
        ["Not enough gold for %s."] = "No tienes oro para %s.",
        ["Your bag is full!"] = "Tu bolsa esta llena!",
        ["Bought %s for %s gold."] = "Compras %s por %s de oro.",
        ["%s can't afford %s."] = "%s no puede pagar %s.",
        ["The trader"] = "El comerciante",
        ["Sold %s for %s gold."] = "Vendes %s por %s de oro.",
        ["You caught: %s!"] = "Has pescado: %s!",
        ["No room for %s."] = "No cabe: %s.",
        ["The fish got away."] = "El pez se ha escapado.",
        ["The house"] = "La casa",
        ["You win %s gold!"] = "Ganas %s de oro!",
        ["You take %s gold!"] = "Te llevas %s de oro!",
        ["Higher or lower?"] = "Mayor o menor?",
        ["You need %s gold."] = "Necesitas %s de oro.",
        ["%s has no coin left."] = "%s no tiene mas oro.",
        ["Same card! Guess again."] = "Misma carta! Otra vez.",
        ["Max pot! You take %s gold!"] = "Bote maximo! Te llevas %s!",
        ["%s can't cover more. +%s"] = "%s no cubre mas. +%s",
        ["Right! Pot: %s"] = "Acierto! Bote: %s",
        ["You lose %s gold."] = "Pierdes %s de oro.",
        ["Wrong! You lose %s."] = "Fallo! Pierdes %s.",
        ["FISHING"] = "PESCA",
        ["Hold Z:"] = "Manten Z:",
        ["box goes up"] = "sube la caja",
        ["Let go:"] = "Suelta Z:",
        ["box falls"] = "cae la caja",
        ["Fish in box"] = "Pez en caja",
        ["fills bar"] = "llena barra",
        ["Press Z"] = "Pulsa Z",
        ["to cast"] = "y lanza",
        ["Wait..."] = "Espera...",
        ["BITE!"] = "PICA!",
        ["Reeling!"] = "Dentro!",
        ["Catch it!"] = "Atrapalo!",
        ["It got away!"] = "Se escapo!",
        ["Bag full!"] = "Sin sitio!",
        ["Caught!"] = "Pescado!",
        ["Casts: %s"] = "Lances: %s",
        ["Cast line"] = "Lanzar",
        ["Stop fishing"] = "Dejar de pescar",
        ["Wait for a bite..."] = "Espera que pique...",
        ["Bite! Get ready!"] = "Pica! Atento!",
        ["Hold Z = box up"] = "Manten Z = sube",
        ["Hold = box up"] = "Manten = sube",
        ["Let go = box down"] = "Suelta = baja",
        ["Keep fish in box!"] = "Pez dentro de caja!",
        ["Cast again"] = "Lanzar otra vez",
        ["Casts left: %s"] = "Lances: %s",
        ["No casts left"] = "No quedan lances",
        ["HIGHER OR LOWER"] = "MAYOR O MENOR",
        ["Guess if the next card is HIGHER or LOWER. Each right guess doubles the pot. A miss loses it. Take the pot any time."] = "Adivina si la siguiente carta es MAYOR o MENOR. Cada acierto dobla el bote. Un fallo lo pierde. Plantate cuando quieras.",
        ["Bet: %s gold. Cards 1 to 9."] = "Apuesta %s oro. Cartas 1 a 9.",
        ["Pot %s"] = "Bote %s",
        ["Gold %s"] = "Oro %s",
        ["Deal"] = "Repartir",
        ["Up: higher"] = "Arriba: mayor",
        ["Down: lower"] = "Abajo: menor",
        ["Take %s gold"] = "Llevate %s oro",
        ["Play again"] = "Otra mano",
        ["Bet: %s gold"] = "Apuesta: %s oro",
        ["You get your bet back."] = "Recuperas tu apuesta."
    }
}

-- Palabras de los effectTags ("2 STR", "CLEANSE poison"...): se traducen una a una
local tagWords = {
    es = {
        DMG = "DAÑO", STR = "FUE", DEX = "DES", HUNG = "HAMB", SLEEP = "SUEÑO",
        Ranged = "Distancia", CLEANSE = "CURA", ALL = "TODO", poison = "veneno",
        Unequip = "Quitar", ATK = "ATQ",
        WARM = "ABRIGO", COOL = "FRESCO", LIGHT = "LUZ", FILTER = "FILTRO"
    }
}

PrepareDict(console)
PrepareDict(tagWords)

-- Diccionario del cartucho cargado ({es = {...}}, o nil)
function Lang:SetCart(dict)
    if dict and not dict.prepared then
        PrepareDict({es = dict.es})
        dict.prepared = true
    end
    cartDict = dict
end

-- Traduce un texto de origen (ingles). Lo que no es texto o no tiene traduccion sale igual.
function Lang:T(s)
    if self.code == "en" or type(s) ~= "string" then return s end
    local d = cartDict and cartDict[self.code]
    local t = d and d[s]
    if t then return t end
    d = console[self.code]
    t = d and d[s]
    return t or s
end

-- Traduce el formato y lo rellena: F("You get: %s", nombre)
function Lang:F(fmt, ...)
    return string.format(self:T(fmt), ...)
end

-- Une los effectTags con ", " traduciendo cada palabra
function Lang:Tags(list)
    if self.code == "en" then return table.concat(list, ", ") end
    local words = tagWords[self.code] or {}
    local out = {}
    for i, tag in ipairs(list) do
        out[i] = tag:gsub("%a+", function(w) return words[w] or w end)
    end
    return table.concat(out, ", ")
end

function Lang:Set(code)
    self.code = code
    self.index = code == "es" and 1 or 0
    self.chosen = true
end

-- Siguiente idioma de la lista (Select)
function Lang:Next()
    for i, code in ipairs(self.codes) do
        if code == self.code then
            return self.codes[i % #self.codes + 1]
        end
    end
    return "en"
end

-- Lee el idioma guardado en la memoria de la consola (si lo hay)
function Lang:Load(mem)
    if not mem then return end
    local ok, data = pcall(function() return mem:Load() end)
    if ok and type(data) == "table" and (data.lang == "en" or data.lang == "es") then
        self:Set(data.lang)
    end
end

-- Guarda el idioma en la memoria de la consola sin borrar lo que ya haya
-- (FlashMemory0 puede tener todavia la partida antigua que se migra al cartucho 1)
function Lang:Save(mem)
    if not mem then return false end
    local ok, data = pcall(function() return mem:Load() end)
    if not ok or type(data) ~= "table" then data = {} end
    data.lang = self.code
    local okSave, saved = pcall(function() return mem:Save(data) end)
    return okSave and saved ~= false
end

return Lang
