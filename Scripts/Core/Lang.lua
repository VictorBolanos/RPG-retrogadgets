-- Lang.lua - Languages (common to all cartridges): English (en) and Spanish (es).
-- The source text is always English and works as the key: T("Continue") -> "Continuar".
-- It looks first in the cartridge's dictionary (SetCart, CNLang.lua) and then in the
-- console's (below). If there is no entry, it returns the English as it is.
-- Utils:Tprint translates every text it draws, so the fixed texts (options, names,
-- dialogues, log messages) translate themselves. Messages with data are built with
-- F(format, ...), which translates the format (always with %s; "%%" for the %).
-- Spanish goes in ASCII plus the enye: no accents nor opening signs (the fonts do not
-- have them). ñ and Ñ are written as they are (UTF-8) and Glyphs() turns them into bytes 1 and 2,
-- where the fonts (Img/Fonts, cells 1,0 and 2,0) have their glyphs. That way each one takes one
-- character and the widths (#text) add up.
-- The language is a console setting: saved in FlashMemory0 (lang field).

local Lang = {}

Lang.code = "en"      -- "en" or "es"
Lang.index = 0        -- column of the GUI sheets with painted text (0 = English, 1 = Spanish)
Lang.chosen = false   -- true if a language was ever chosen (otherwise, the language screen shows)
Lang.codes = {"en", "es"}
Lang.names = {en = "English", es = "Castellano"}

local cartDict = nil  -- {es = {...}} of the loaded cartridge

-- ñ (UTF-8 C3 B1) and Ñ (C3 91) -> bytes 1 and 2 (glyphs in row 0 of the fonts)
local GLYPHS = {["\195\177"] = "\1", ["\195\145"] = "\2"}

function Lang:Glyphs(s)
    return (string.gsub(s, "\195[\177\145]", GLYPHS))
end

-- Turns every text of a dictionary {code = {key = text}} into glyphs (in place)
local function PrepareDict(dict)
    for _, entries in pairs(dict or {}) do
        for k, v in pairs(entries) do
            entries[k] = Lang:Glyphs(v)
        end
    end
end

-- Console dictionary: texts from GameController, Utils and Scripts/Core
local console = {
    es = {
        -- Console, title and saving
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
        ["Load game"] = "Cargar partida",
        ["Saved game (slot %s)"] = "Partida guardada (ranura %s)",
        ["LOAD GAME"] = "CARGAR PARTIDA",
        ["NEW GAME"] = "NUEVA PARTIDA",
        ["Slot %s"] = "Ranura %s",
        ["Empty"] = "Vacia",
        ["Overwrite slot %s?"] = "Sustituir ranura %s?",
        ["Choose a game"] = "Elige partida",
        ["Choose a slot"] = "Elige ranura",
        ["Load"] = "Cargar",
        ["Yes"] = "Si",
        ["No"] = "No",
        ["GAME OVER"] = "FIN DE PARTIDA",
        ["Permadeath: no retries"] = "Muerte permanente",
        ["Press Z for a new game"] = "Z: partida nueva",
        ["Permadeath: death is final."] = "Muerte permanente. Cuidado!",
        ["Tip: A inventory, S stats, D skills, M map."] = "Consejo: A inventario, S ficha, D habilidades, M mapa.",
        ["A lit S or D button means points to spend."] = "Si S o D se encienden, tienes puntos que gastar.",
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
        -- World map (M key)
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
        ["Tip: open the map (M) and press Z on a place to travel."] = "Consejo: abre el mapa (M) y pulsa Z en un lugar para viajar.",
        -- Story quests and rewards
        ["New quest: %s"] = "Nueva mision: %s",
        ["Quest done: %s"] = "Mision hecha: %s",
        ["Quests"] = "Misiones",
        ["Explore"] = "Explorar",
        -- Zone hazards
        ["Bitter cold here. Wear something WARM."] = "Hace un frio atroz. Ponte algo de ABRIGO.",
        ["The cold bites: -%s HP"] = "El frio muerde: -%s HP",
        ["Scorching heat. Wear something COOL."] = "Calor abrasador. Ponte algo FRESCO.",
        ["The heat burns: -%s HP"] = "El calor quema: -%s HP",
        ["Pitch dark. Rolls are harder without LIGHT."] = "Oscuridad total. Sin LUZ, las tiradas cuestan mas.",
        ["Foul gas here. A FILTER mask would help."] = "Aqui hay gas. Una mascara con FILTRO ayudaria.",
        ["The gas chokes you: -%s HP"] = "El gas te ahoga: -%s HP",
        ["You lose %s HP"] = "Pierdes %s HP",
        ["Your gear protects you here."] = "Tu equipo te protege aqui.",
        -- Forge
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

        -- Inventory, sheet and recipes
        ["Crafted: %s"] = "Fabricado: %s",
        ["Unequip"] = "Quitar",
        ["Take off the equipped item."] = "Quita el objeto equipado.",
        ["No special effects"] = "Sin efectos especiales",
        ["PROTECTS"] = "PROTEGE",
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
        ["%s is still thawing"] = "%s aun se descongela",
        ["%s is immune!"] = "%s es inmune!",

        -- Combat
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
        ["Your gear resists %s!"] = "Tu equipo resiste %s!",
        ["%s takes %s from %s!"] = "%s recibe %s por %s!",
        ["%s regenerates %s HP!"] = "%s regenera %s HP!",
        ["Dark spell"] = "Hechizo oscuro",
        ["Regen heals %s HP!"] = "Regen cura %s HP!",
        ["%s deals %s damage!"] = "%s causa %s de daño!",
        ["Starving! -3 HP"] = "Hambre extrema! -3 HP",
        ["Hungry -1 HP"] = "Hambre -1 HP",
        ["You faint! Lose %s EXP"] = "Te desmayas! Pierdes %s EXP",

        -- Statuses (CombatSystem.StatusEffects)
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

        -- Story (Chapters)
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
        ["HP and MP restored. +40 sleep, -10 food."] = "HP y MP restaurados. +40 sueño, -10 comida.",
        ["End of Chapter %s"] = "Fin del capitulo %s",
        ["CHAPTER %s"] = "CAPITULO %s",
        ["PROLOGUE"] = "PROLOGO",
        ["To be continued..."] = "Continuara...",

        -- Shop (Trader)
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

        -- Inn chest (Stash)
        ["CHEST"] = "COFRE",
        ["BAG"] = "BOLSA",
        ["Chest"] = "Cofre",
        ["Bag %s/%s"] = "Bolsa %s/%s",
        ["Your chest is empty."] = "Tu cofre esta vacio.",
        ["Your bag is empty."] = "Tu bolsa esta vacia.",
        ["Your chest is full!"] = "Tu cofre esta lleno!",
        ["Take"] = "Sacar",
        ["Store"] = "Guardar",
        ["All"] = "Todo",
        ["You caught: %s!"] = "Has pescado: %s!",
        ["No room for %s."] = "No cabe: %s.",
        ["The fish got away."] = "El pez se ha escapado.",
        ["The house"] = "La casa",
        ["ALCHEMY"] = "ALQUIMIA",
        ["FORGE"] = "FORJA",
        ["SEWING"] = "COSTURA",
        ["CRAFTING"] = "FABRICAR",
        ["Z when the hammer is"] = "Z cuando el martillo",
        ["over the glowing mark."] = "este sobre la marca.",
        ["Hold Z to pour, let go"] = "Manten Z para verter y",
        ["inside the gold band."] = "suelta en la franja.",
        ["Press the arrow shown"] = "Pulsa la flecha que sale",
        ["before the thread ends."] = "antes de que acabe el hilo.",
        ["Good: +1 unit."] = "Bien: +1 unidad.",
        ["Perfect: free forge +1."] = "Perfecto: forja +1 gratis.",
        ["Perfect: +1 unit."] = "Perfecto: +1 unidad.",
        ["Miss!"] = "Fallo!",
        ["Dodged!"] = "Esquivas!",
        ["Choose your start"] = "Elige tu comienzo",
        ["Good"] = "Bien",
        ["Perfect!"] = "Perfecto!",
        ["Spilled!"] = "Derramado!",
        ["Step %s/%s"] = "Paso %s/%s",
        ["Perfect work!"] = "Trabajo perfecto!",
        ["Good work!"] = "Buen trabajo!",
        ["Plain work."] = "Trabajo normal.",
        ["You made %s x%s"] = "Has hecho %s x%s",
        ["You made %s"] = "Has hecho %s",
        ["Masterwork! +%s"] = "Obra maestra! +%s",
        ["Masterwork! %s +%s"] = "Obra maestra! %s +%s",
        ["Crafted: %s x%s"] = "Fabricado: %s x%s",
        ["Start"] = "Empezar",
        ["Skip (plain)"] = "Saltar (normal)",
        ["Match the arrow"] = "Pulsa la flecha",
        ["Hold to pour"] = "Manten y vierte",
        ["Strike"] = "Golpea",
        ["A miss still crafts it."] = "Fallar tambien fabrica.",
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
        ["New hand"] = "Otra mano",
        ["Throw again"] = "Tirar de nuevo",
        ["Roll again"] = "Tirar de nuevo",
        ["Bet: %s gold"] = "Apuesta: %s oro",
        ["You get your bet back."] = "Recuperas tu apuesta.",
        ["Up: card. Z: stand."] = "Arriba: carta. Z: plantarse.",
        ["%s busts! +%s"] = "%s se pasa! +%s",
        ["%s beats %s! +%s"] = "%s gana a %s! +%s",
        ["Tie. You get your bet back."] = "Empate. Recuperas la apuesta.",
        ["%s wins with %s."] = "%s gana con %s.",
        ["Bust! %s is over 21."] = "Te pasas! %s es mas de 21.",
        ["Beat %s points!"] = "Supera %s puntos!",
        ["%s to %s! +%s"] = "%s a %s! +%s",
        ["%s to %s. You lose."] = "%s a %s. Pierdes.",
        ["You get %s gold."] = "Recibes %s de oro.",
        ["You get: %s x%s"] = "Recibes: %s x%s",
        ["You have no lockpicks."] = "No tienes ganzuas.",
        ["Z inside the gold mark!"] = "Z dentro de la marca!",
        ["Click! The lock opens."] = "Clic! Se abre la cerradura.",
        ["Pin %s of %s set!"] = "Perno %s de %s fijado!",
        ["Your last lockpick snapped."] = "Tu ultima ganzua se rompio.",
        ["Your last pick snapped!"] = "Ultima ganzua rota!",
        ["Snap! The pick broke."] = "Crac! Se rompio la ganzua.",
        ["Bounty paid: %s gold, %s EXP"] = "Recompensa: %s oro, %s EXP",
        ["Bounty paid!"] = "Recompensa cobrada!",
        ["Bounty: %s x%s"] = "Encargo: %s x%s",
        ["Bounty taken. Go hunt!"] = "Aceptado. A cazar!",
        ["Not done yet."] = "Aun no esta hecho.",
        ["Already paid."] = "Ya cobrado.",
        ["Every fish here is in your log!"] = "Ya tienes todos los peces de aqui!",
        ["%s: %s cm"] = "%s: %s cm",
        ["New record!"] = "Nuevo record!",
        ["New fish in your log!"] = "Pez nuevo en tu diario!",
        ["TWENTY-ONE"] = "VEINTIUNA",
        ["Get closer to 21 than the house. Over 21 loses. The house draws to 17."] = "Acercate a 21 mas que la casa. Pasarse pierde. La casa pide hasta 17.",
        ["Bet: %s gold. Win pays x2."] = "Apuesta %s oro. Ganar paga x2.",
        ["Up: one more card"] = "Arriba: otra carta",
        ["Stand"] = "Plantarse",
        ["%s draws..."] = "%s pide...",
        ["%s is broke. %s sits down."] = "%s se queda sin oro. Se sienta %s.",
        ["%s: %s"] = "%s: %s",
        ["FARKLE"] = "FARKLE",
        ["To 1000. 1=100, 5=50, trio=face x100, three 1s=1000, straight=500. Keep scoring dice, roll the rest. No points: turn lost."] = "Meta 1000. 1=100, 5=50, trio=cara x100, tres 1=1000, escalera=500. Guarda dados que puntuen y tira el resto. Sin puntos: pierdes turno.",
        ["Keep %s. Up: roll %s."] = "Guardas %s. Arriba: tira %s.",
        ["Keep only scoring dice."] = "Guarda solo dados que puntuen.",
        ["Pick, Down: keep"] = "Elige, abajo: guardar",
        ["Up: roll %s"] = "Arriba: tira %s",
        ["Z: bank %s"] = "Z: plantarse %s",
        ["Your turn. Z: roll."] = "Tu turno. Z: tirar.",
        ["%s rolls..."] = "%s tira...",
        ["You reach %s! +%s"] = "Llegas a %s! +%s",
        ["%s reaches %s."] = "%s llega a %s.",
        ["Farkle! Turn lost."] = "Farkle! Pierdes el turno.",
        ["You bank %s."] = "Te plantas con %s.",
        ["%s banks %s."] = "%s se planta con %s.",
        ["%s rolls again..."] = "%s vuelve a tirar...",
        ["%s farkles!"] = "%s hace farkle!",
        ["Goal %s"] = "Meta %s",
        ["Turn %s"] = "Turno %s",
        ["Roll the dice"] = "Tirar los dados",
        ["DARTS"] = "DARDOS",
        ["Z stops the line, then Z throws. DEX steadies you."] = "Z para la linea y Z lanza. La DES te da pulso.",
        ["Bet: %s"] = "Apuesta: %s",
        ["Last: %s"] = "Ultimo: %s",
        ["Play"] = "Jugar",
        ["Stop the line"] = "Parar la linea",
        ["Throw!"] = "Lanzar!",
        ["Center 50, rings 25-1"] = "Centro 50, aros 25-1",
        ["LOCKPICKING"] = "GANZUAS",
        ["Lock level %s. Pins: %s"] = "Cerradura nivel %s. Pernos: %s",
        ["Click! It opens."] = "Clic! Se abre.",
        ["Picks %s"] = "Ganzuas %s",
        ["DEX %s"] = "DES %s",
        ["Start picking"] = "Empezar",
        ["No lockpicks!"] = "Sin ganzuas!",
        ["Leave it"] = "Dejarlo",
        ["Set the pin"] = "Fijar perno",
        ["Give up"] = "Rendirse",
        ["Missing breaks a pick."] = "Fallar rompe la ganzua.",
        ["Treasure!"] = "Tesoro!",
        ["%s gold"] = "%s oro",
        ["It's empty."] = "Esta vacio.",
        ["Take all"] = "Cogerlo todo",
        ["%s items"] = "%s objetos",
        ["Wanted: %s"] = "Se busca: %s",
        ["Bring: %s"] = "Traer: %s",
        ["Bounty taken. Bring them!"] = "Aceptado. Traelos!",
        ["Paid"] = "Cobrado",
        ["%sg"] = "%so",
        ["%s EXP"] = "%s EXP",
        ["BOUNTIES"] = "RECOMPENSAS",
        ["Take bounty"] = "Aceptar encargo",
        ["Claim reward"] = "Cobrar",
        ["Choose a notice"] = "Elige un aviso",
        ["Kills count once taken."] = "Cuenta tras aceptarlo.",
        ["Record: %s cm"] = "Record: %s cm",
        ["Not caught yet"] = "Sin pescar aun",
        ["Place %s of %s"] = "Lugar %s de %s",
        ["Back to the map"] = "Volver al mapa",
        ["Logged: %s of %s"] = "Anotados: %s de %s",
        ["Record!"] = "Record!",
        ["%s holds a %s. A new gem breaks it."] = "%s lleva %s. Otra gema la rompe.",
        ["You have no gems."] = "No tienes gemas.",
        ["Which gem?"] = "Que gema?",
        ["One gem per weapon or armor. %s gold each."] = "Una gema por arma o armadura. %s oro cada una.",
        ["%s set in %s: %s"] = "%s en %s: %s",
        ["Fish log"] = "Peces",
        ["%s/%s"] = "%s/%s",

        -- Ending screen
        ["THE END"] = "FIN",
        ["BAD ENDING"] = "FINAL MALO",
        ["NORMAL ENDING"] = "FINAL NORMAL",
        ["GOOD ENDING"] = "FINAL BUENO",
        ["THE JOURNEY"] = "EL VIAJE",
        ["Level %s"] = "Nivel %s",
        ["Foes slain: %s"] = "Enemigos caidos: %s",
        ["Gold: %s"] = "Oro: %s",
        ["Endings found: %s/%s"] = "Finales: %s/%s",
        ["CAST"] = "REPARTO",
        ["and %s"] = "y %s",
        ["Thanks for playing"] = "Gracias por jugar",
        ["Skip"] = "Saltar",
        ["Hold: faster"] = "Manten: rapido",
        ["Title"] = "Titulo"
    }
}

-- effectTag words ("2 STR", "CLEANSE poison"...): translated one by one. HUNG fills the food
-- meter (100 = full), so it reads as food in both languages
local tagWords = {
    en = {
        HUNG = "FOOD"
    },
    es = {
        DMG = "DAÑO", STR = "FUE", DEX = "DES", HUNG = "COMIDA", SLEEP = "SUEÑO",
        Ranged = "Distancia", CLEANSE = "CURA", ALL = "TODO", poison = "veneno", freeze = "hielo",
        Unequip = "Quitar", ATK = "ATQ",
        WARM = "ABRIGO", COOL = "FRESCO", LIGHT = "LUZ", FILTER = "FILTRO",
        RESIST = "RESISTE", IMMUNE = "INMUNE", burn = "quemadura", bleeding = "sangrado",
        paralyze = "paralisis", confusion = "confusion"
    }
}

PrepareDict(console)
PrepareDict(tagWords)

-- Dictionary of the loaded cartridge ({es = {...}}, or nil)
function Lang:SetCart(dict)
    if dict and not dict.prepared then
        PrepareDict({es = dict.es})
        dict.prepared = true
    end
    cartDict = dict
end

-- Translates a source (English) text. Whatever is not text or has no translation comes out the same.
function Lang:T(s)
    if self.code == "en" or type(s) ~= "string" then return s end
    local d = cartDict and cartDict[self.code]
    local t = d and d[s]
    if t then return t end
    d = console[self.code]
    t = d and d[s]
    return t or s
end

-- Translates the format and fills it in: F("You get: %s", name)
function Lang:F(fmt, ...)
    return string.format(self:T(fmt), ...)
end

-- Joins the effectTags with ", " translating each word
function Lang:Tags(list)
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

-- Next language in the list (Select)
function Lang:Next()
    for i, code in ipairs(self.codes) do
        if code == self.code then
            return self.codes[i % #self.codes + 1]
        end
    end
    return "en"
end

-- Reads the language saved in the console's memory (if any)
function Lang:Load(mem)
    if not mem then return end
    local ok, data = pcall(function() return mem:Load() end)
    if ok and type(data) == "table" and (data.lang == "en" or data.lang == "es") then
        self:Set(data.lang)
    end
end

-- Saves the language in the console's memory without wiping what is already there
-- (FlashMemory0 may still hold the old save that is migrated to cartridge 1)
function Lang:Save(mem)
    if not mem then return false end
    local ok, data = pcall(function() return mem:Load() end)
    if not ok or type(data) ~= "table" then data = {} end
    data.lang = self.code
    local okSave, saved = pcall(function() return mem:Save(data) end)
    return okSave and saved ~= false
end

return Lang
