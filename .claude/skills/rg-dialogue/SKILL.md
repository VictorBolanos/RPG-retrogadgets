---
name: rg-dialogue
description: Chapter / event / dialogue / decision system of this Retro Gadgets RPG - event types (dialogue, decision, combat, reward, check, rest, shop, branch, chapter_end), story flags and conditional options, gameState flags (waitingForInput, waitingForDecision, nextEvent), how Z advances text, how choices are shown on video3 and navigated with the DPad, how the log shows story text, and the checklist for writing new chapters or branching story. Use when adding story content, new event types, or changing dialogue/choice flow.
---

# Capítulos, diálogos y decisiones

## Modelo de datos (capítulos del cartucho)

Los capítulos son del cartucho: los del 1 están en `Scripts/Carts/Cart1/C1Chapters.lua` (`C1Chapters.CHAPTER_0`, `CHAPTER_1` y `C1Chapters.list`). El motor (`ExecuteEvent`, handlers, flags) es común y está en `Scripts/Core/Chapters.lua`; `Cartridge:Load` pone `Chapters.list = manifiesto.chapters.list`. En los ejemplos, `Chapters.CHAPTER_0` equivale a `C1Chapters.CHAPTER_0`. Un capítulo nuevo se añade a `C1Chapters.list`.
```lua
Chapters.CHAPTER_0 = {
  id = 0, name = "Awakening",
  phases = { [1] = { name = "Sewers", background = "sewersBG", events = {0,1,2,...} } },
  events = {
    [0]   = { type = "dialogue", text = "...", nextEvent = 1 },
    [1]   = { type = "decision", question = "...", options = {
                { text = "Look around", nextEvent = 2 }, ... } },
    [100] = { type = "combat", enemyIds = {2, 4}, onVictory = 3, onDefeat = "game_over" },  -- o enemyId = 1
    [11]  = { type = "reward", items = {"Rock"}, gold = 5, health = -5, hunger = 20, sleepyness = 0, text = "...", nextEvent = 12 },
    [7]   = { type = "check", stat = "agility", dc = 9, text = "...", onPass = 8, onFail = 9 },
    [53]  = { type = "rest", text = "...", nextEvent = 56 },
    [25]  = { type = "branch", ifNotFlag = "reeve_gift", onTrue = 26, onFalse = 23 },   -- instantáneo
    [16]  = { type = "reward", setFlag = "tinker_done", removeItems = {{"Iron ore", 2}}, gold = 30, text = "...", nextEvent = 17 },
    [52]  = { type = "shop", npc = "scavenger", trader = "scavenger", text = "...", nextEvent = 51 },
    [30]  = { type = "chapter_end", text = "...", nextChapter = 1, nextSubchapter = 0, startEvent = 0 },
    [107] = { type = "explore", chance = 35, nextEvent = 3, text = "...",         -- repetible
              enemies = {{ids = {18}, weight = 3}, {ids = {18, 18}, ifNotFlag = "x"}},
              finds = {{items = {"Stick", "Stick"}}, {gold = 4}, {text = "Nothing but mud."}} },
    [110] = { type = "forge", text = "...", question = "...", maxLevel = 2, nextEvent = 9 },
  },
  quests = { {name = "The lost woodcutter", start = "odo_quest", done = "odo_done", doneText = "...",
              hints = {{ifFlag = "odo_found", text = "..."}, {text = "..."}}} },
  hazards = { mire = "poison" },   -- lugar -> peligro (Chapters.HAZARDS); tambien phase.hazard
}
```
- **Flags de historia (memoria).** Cualquier evento puede llevar `setFlag = "nombre"`: al entrar en él, `gameState.flags[nombre] = true`. Los flags se guardan con la partida (`data.flags`, como 1), se cargan en `LoadGame` y se borran en `ResetState`; pasan de un capítulo al siguiente. Pon el `setFlag` en la recompensa (no en el combate), para que huir no cuente como hecho.
- **Condiciones** (`Chapters:CheckCondition`; todas opcionales, y si hay varias se exigen todas): `ifFlag`, `ifNotFlag`, `ifItem` + `ifCount` (al menos N, 1 por defecto) e `ifGold` (al menos N de oro).
  - En una **opción de decisión**, la opción solo sale si se cumple. `HandleDecision` guarda en `gameState.currentDecision` una copia `{question, options}` con las opciones ya filtradas, así que el DPad, Z y el pintado solo ven esas. **Cada decisión necesita al menos una opción sin condiciones** (`Go back`, `Leave`...). Puede haber más de 4 en los datos si las condicionales se excluyen entre sí (por ejemplo `ifNotFlag = "x"` frente a `ifFlag = "x"`); en pantalla nunca más de 4.
  - Un evento **`branch`** salta al instante a `onTrue` si se cumple y a `onFalse` si no: no escribe nada, no espera a Z y no cuenta como turno (sin buffs ni regeneración). Sirve para recompensas de una sola vez y para finales distintos.
- **`removeItems = {{"Ítem", N}, ...}`** en un `reward` quita esos ítems antes de dar los nuevos (entregas de encargos). Condiciona la opción que lleva ahí con `ifItem`/`ifCount`.
- **Viaje rápido (`hubs`).** `hubs = {lugar = evento}` en el capítulo: el evento de entrada de cada lugar (normalmente su decisión principal). Con el mapa abierto (M), Z sobre un lugar visitado del capítulo, sin `zoom`, salta a su evento de hub, pero solo si el juego espera una decisión y el lugar actual también tiene hub (así no se sale a mitad de una escena ni de un sitio sin vuelta atrás). Pon hub en todos los lugares a los que se pueda volver y no en los finales.
- **Misiones.** `questStart = "Nombre"` y `questDone = "Nombre"` en un evento escriben en el log "New quest: X" / "Quest done: X" (icono 3). Llevan la lógica con flags (`setFlag` + `ifFlag`/`branch`); el nombre necesita su entrada en `CNLang.lua` (el extractor de textos no lo coge solo).
- **Diario (`quests` del capitulo).** Lo abre **A** con el mapa (M) abierto (`Chapters:Quests` → `Utils:PrintQuests`). No guarda nada aparte: una mision esta abierta si su flag `start` esta puesto y hecha si tambien lo esta `done`. La pista es la primera de `hints` que cumple su condicion (`CheckCondition`); la ultima, sin condicion, es la de por defecto. Pistas de 2 lineas de 31 caracteres como mucho; nombres de 26. Cada texto necesita su entrada en `CNLang.lua`. Cada pista puede llevar `place` (lugar del mapa al que lleva Z en el diario; si no, el `place` de la mision). `fail` (flag) y `failText` la dan por perdida; tambien se pierde si su capitulo acaba sin completarla. La recompensa del diario sale sola del evento con `questDone` = nombre de la mision.
- **Exploracion libre.** Cada lugar con hub recuerda su ultima decision (`gameState.resume`) y se retoma ahi al volver, salvo las decisiones "de llegada" (las que alcanza el hub sin otra decision por medio), que entran por el hub para que salten sus escenas pendientes: **los hubs que dan recompensas o escenas al volver deben ser branches antes de la decision de llegada** (como Odo en la cabaña o Maud en el campamento). Se viaja solo desde el mapa (M y Z sobre un lugar visitado del capitulo); las decisiones no reciben ninguna opcion extra, asi que cada lugar necesita sus propias opciones para ir a pie a los contiguos.
- **Explorar (`explore`).** Evento repetible para una opcion "Explore" que vuelve al hub (`nextEvent`). Escribe `text` (o "You search the area..."), gasta `hunger` (-3 por defecto) y tira `chance` (50 por defecto): si sale, un combate de `enemies` (cada entrada `{ids = {...}, weight}`) (victoria y huida a `nextEvent`, derrota a game over); si no, un hallazgo de `finds` (`items`, `gold`, `health`, `text`, como un `reward`). Las dos listas eligen al azar por `weight` (1 por defecto) entre las entradas que cumplen sus condiciones (`Chapters:PickWeighted`).
- **Forja (`forge`).** El herrero sube +1 un arma o una armadura de cabeza, cuerpo o pies (los accesorios no). Coste por nivel en `BD.forge = {{item, count, gold}, ...}` (`C1Data.forge`: +1 a +3); el tope es el menor de `maxLevel` y `#BD.forge`. `HandleForge` escribe los precios en el log y monta una decision con una opcion por item mejorable (`{text = nombre, suffix = " +N", forge = nombre, forgeEvent = evento}`) mas "Leave" (a `nextEvent`). Al elegir un item, `HandleDecisionInput` llama a `Chapters:Forge` (cobra y llama a `player:SetForgeLevel`) y reabre la forja con `again = true`, sin pasar el tick de evento. El nivel va por tipo de item (`player.forge[nombre]`, se guarda en `data.forge`).
- **Minijuego (`minigame`).** `{type = "minigame", game = "fishing", casts = 3, text, nextEvent}` o `{type = "minigame", game = "cards", npc = "pell", bet = 5, text, nextEvent}`. Como la tienda: `HandleMinigame` escribe `text` en el log, quita la decision y deja `gameState.minigame`; GameController lo corre (`Minigame:Update`, `MinigameUI:Draw`) hasta que acaba y sigue a `nextEvent`, que debe ser una decision (alli se guarda). Si `game` no existe, o las cartas no tienen `npc` valido de `BD.npcs`, sigue con Z. Pon el id del evento en `places` del lugar. Reglas y botones: CLAUDE.md, Mecanicas de aventura.
- **Peligros de zona (`hazards`).** `hazards = {lugar = "cold" | "heat" | "dark" | "poison"}` en el capitulo, o `hazard` en la fase. Al entrar en la zona se avisa en el log (o "Your gear protects you here." si llevas el tag), y la barra de estado pinta su icono (fila 2 de `statusIcons`; gris si estas protegido). Cada `Chapters.HAZARD_EVERY` (3) eventos fuera de combate, frio, calor y gas quitan vida sin llegar a matar. La oscuridad no hace daño: resta 3 a las tiradas (`check`). Protege un ítem equipado con el tag exacto (`Player:HasTag`): WARM, COOL, LIGHT y FILTER. Los peligros se definen en `Chapters.HAZARDS` (tag, daño o penalizacion, icono y textos).
- **`exp = N`** en un `reward` da EXP (con subida de nivel y su jingle) además de lo demás.
- **Ids de evento.** Son claves numéricas libres. Convención actual: 0–99 para narrativa y decisiones, 100 en adelante para combates.
- **Elegir capítulo.** `Chapters.list = { [0] = CHAPTER_0, [1] = CHAPTER_1 }`; `GetChapter`, `GetEvent` y `GetCurrentPhase` lo leen. Para añadir el capítulo 2, define `Chapters.CHAPTER_2` y añade `[2] = Chapters.CHAPTER_2` a la lista, y pon `nextChapter = 2` en el `chapter_end` (evento 69) del capítulo 1.
- **Capítulos actuales.**
  - **0 "Awakening"** (alcantarillas, `sewersBG`). Acaba en 30 (escaleras → capítulo 1, `startEvent = 0`) o 40 (túnel → capítulo 1, `startEvent = 60`).
  - **1 "The Surface"** (ciudad medieval con toques steampunk; usa flags). Ciudad (`cityBG`): plaza 3 con mercado y tinker (10–17, encargo de 2 Iron ore), taberna The Rusty Cog (20–28, 4–6 y 18: habitación, alguacil, desconocida y pulso), callejones (30–40, 7–9 y 19: perro, tejados, el chatarrero con el sello de Aldric y la reja del túnel) y cementerio (50–59: capilla y bendición, tumbas, reja de la cripta). Catacumbas (`catacombsBG`): túnel 60–65 (entrada desde el capítulo 0, con escalera a la ciudad), sala 70–78 (cripta, osario con el sello), galerías 80–86 (sala inundada, armería) y tumba 90–98. El jefe Sir Aldric (Bone knight) tiene tres salidas: luchar (105), enseñar el sello (109, sin escudo) o, con sello y bendición, dejarle descansar sin combate (98–89). El final (99, 87, 88, 66, 84) vuelve a la ciudad: recompensa del alguacil y el reloj, según los flags. El grafo completo y la lista de flags están en el comentario de cabecera de `CHAPTER_1`. Acaba en 69, que pasa al capítulo 2.
  - **2 "Whisperwood"** (bosque, `forestBG`, mapa zoom `wood`). Siete lugares con hub (menos el corazón del bosque, sin vuelta atrás): linde, cabaña del leñador (chatarrero: tienda y descanso), claro de campanas, claro de Briar (tienda), ciénaga, campamento y corazón. Tiene tres misiones secundarias (el leñador perdido, el musgo lunar y las campanas) y varios finales según los flags. El grafo y los flags están en la cabecera de `CHAPTER_2` (con spoilers). Acaba en 99 sin capítulo 3 ("To be continued...").
- **Fondos.** `phase.background` es una clave de `BD.sheets.backgrounds`, que viene de `sheets.backgrounds` en el manifiesto (`C1Main.lua`: `sewersBG`, `cityBG` y `catacombsBG`). `DrawBackground` usa `sheets.defaultBackground` (las alcantarillas) si la clave no existe. Para un fondo nuevo:
  - Añade el PNG a `Img/Carts/Cart1/Backgrounds/Outdoor/` o `Backgrounds/Indoor/` (fotogramas 0 y 1, y su `C1*BG2.png` con el fotograma 2; ver fondos animados en `rg-sprites`) con el prefijo `C1` (por ejemplo `C1ForestBG.png`) y su celda `128x64` en `grids.json`.
  - Añade la entrada a `sheets.backgrounds` en `C1Main.lua`, por ejemplo `forestBG = rom.User.SpriteSheets["Img/Carts/Cart1/Backgrounds/Outdoor/C1ForestBG.png"]`.

## Flujo en ejecución
1. `Chapters:ExecuteEvent(id, player, gameState, log, logIcons, Utils)`:
   - Fuera de combate, avanza un turno de buffs y debuffs.
   - Despacha según `type`.
2. **dialogue / reward**
   - Escriben en el log (icono 1).
   - Ponen `gameState.waitingForInput = true` y `gameState.nextEvent = event.nextEvent`.
   - `reward` también añade ítems (1 de cada) y hambre o sueño, con tope en 100.
3. **decision**
   - Escribe `question` en el log (icono 3).
   - Pone `gameState.currentDecision = event` y `waitingForDecision = true`.
   - `update()` pinta las opciones en **video3** con `Utils:PrintDecisionOptions(options, selectedDecisionIndex)`. El DPad mueve `selectedDecisionIndex` en `eventChannel1`, y Z confirma en `HandleDecisionInput`: limpia video3 y ejecuta `option.nextEvent`.
4. **combat**
   - Crea un `Enemy:new(id)` por cada id de `enemyIds` (o el de `enemyId`) en `gameState.enemies`, pone `inCombat = true` y guarda `combatVictoryEvent`, `combatDefeatEvent` y `combatFleeEvent`. Caben 3 enemigos en pantalla.
   - **`onFlee`** (opcional): si existe, el menú de combate ofrece "Flee (N%)". Al huir se limpia el combate como en una victoria, pero sin EXP ni botín, y Z lleva a `onFlee`. Los jefes (102) no lo llevan.
   - **`boss = true`** (opcional): suena la música de jefe (`sound.music.boss` del manifiesto) en vez de la de combate.
   - Al ganar, `CombatSystem:HandleVictory` deja `waitingForInput = true` con `nextEvent = onVictory`. El jugador pulsa Z para seguir.
   - Al perder (o con HP 0 fuera de combate), se pone `gameOver = true`: `HandleGameOver` pinta la pantalla y Z carga el último guardado (`ContinueGame`) o, si no hay, empieza de cero (`ResetGame`).
6. **check / rest / shop**
   - `check`: tirada de `stat` + 1d10 contra `dc`, con el resultado en el log; sigue a `onPass` u `onFail` (pulsando Z). Si lleva `text`, se escribe en el log antes de la tirada.
   - `rest`: cura el 50% de la vida, llena el maná, +40 de sueño y -10 de hambre.
   - `shop`: abre la tienda del comerciante `trader` (un id de `BD.npcs`, que tiene su `stock`, `gold` y `sellRate`). `Chapters:HandleShop` crea `gameState.trader = {npc, nextEvent, tab, index, onTabs, scroll, popup}` y GameController la maneja (`HandleTraderInput`, `HandleTraderDPad`, `DrawTraderScreen`): pestañas BUY/SELL, Z compra o vende una unidad y X sale a `nextEvent`. La lógica está en `Trader.lua`. Sin `trader` válido, el evento solo espera Z y sigue.
   - `stash` (`{type = "stash", text = "...", nextEvent = N}`): abre el cofre del jugador, el mismo en todas las posadas (`Stash.lua`, `gameState.stash`, se guarda como `data.stash`). `Chapters:HandleStash` crea `gameState.trader` con `stash = true` y pestañas `"chest"` / `"bag"`; usa la pantalla de la tienda. Z mueve una unidad, A la pila entera y X vuelve a `nextEvent` (la decisión de la posada). Cada posada lleva la opción "Your chest" antes de la última (eventos 240, y 430 y 431 en el capítulo 9).
   - **`npc = "id"`** (en cualquier evento): mientras sea el evento actual y no haya combate, video1 pinta ese NPC encima del fondo con su nombre, tu oro y el suyo (`DrawNpcScene` → `Utils:PrintNpcScene`). Ponlo en todos los eventos de la escena (diálogo, decisión, descanso, tienda).
7. **Guardado (FlashMemory del cartucho, `FlashMemory3` en el 1).** Al llegar a cada `decision`, Chapters llama a `gameState.onDecisionReached`, que hace `SaveGame()` (log "Game saved.", o "Save failed: cartridge memory full?" si `Save` falla). Al arrancar con partida guardada sale la pantalla de título (Continue / New game). Continuar repite esa decisión. El guardado es plano: stats base, nivel, vida, inventario, equipo, skills, recetas, estados y `currentEvent`. Si cambia el formato, sube `SAVE_VERSION` en GameController (los guardados viejos se ignoran).
5. **Avance con Z.** Lo hace `HandleChapterProgression()`, la primera función de `update()`:
   - Está bloqueado con `IsAdventureInputBlocked()`: cualquier menú abierto (`IsAnyMenuOpen()`, que incluye la tienda), ítem confirmado, selección de stat, confirmación de skill, modo equipar, o un menú que se cerró en este mismo tick (`combatInputBlocked`). La misma guarda protege `HandleDecisionInput` y la cruceta de las decisiones.
   - Con `waitingForInput` y Z, ejecuta `nextEvent` y hace `return` para no procesar una decisión en el mismo tick.

## Problemas conocidos
- **Fin de capítulo.** `chapter_end` solo pasa al siguiente si `GetEvent(nextChapter, startEvent or 0)` existe; si no, escribe "To be continued..." y pone `chapterComplete = true`.
- **No fuerces el fin de capítulo.** Tras la última escena, una decisión de partida (`setFlag = "leave_cN"`: "Set out" → `chapter_end`, "Not yet" → la posada) y en la posada una opción de camino con `ifFlag = "leave_cN"`. Cierra el lugar del jefe final con `closed = {lugar = "leave_cN"}` en el capítulo (`Chapters:IsClosed`: sin viaje por mapa ni opciones que entren desde otro lugar) y pon `ifNotFlag` a las entradas que no sean opciones directas (recompensas o pruebas que llevan dentro).
- **Camino entre capítulos:** `chapter_end` con `travel = true` cambia de capítulo en silencio (sin tarjeta de título) y entra en `startEvent`; úsalo para volver a un capítulo ya jugado.
- **Tarjeta de lugar:** cada cambio de lugar entre eventos (`GetPlace`) pinta una tarjeta corta antes del evento (`Chapters.onPlaceChange`). Pon cada evento en su lugar (`places`) para que no salgan tarjetas de más.
  - **`startEvent`** (opcional, 0 por defecto): evento del capítulo nuevo por el que se entra, para que cada final llegue a un sitio distinto. Z ejecuta ese evento, y `currentEvent` pasa a él al instante para que el fondo ya sea el de la fase nueva mientras se espera Z.
- **Indicador de continuar.** Mientras `waitingForInput` sea true (fuera de combate y sin decisión), video3 muestra el botón Z parpadeando y "Continue" (`Utils:PrintContinueHint`).
- **Texto de una tirada.** Cada `dialogue` es una sola entrada de log. Un texto largo hace scroll en un log de 32 px (unas 4 líneas).
  - Divide la narrativa larga en varios eventos `dialogue` encadenados: **máximo unos 80–90 caracteres por evento**, es decir, 3 líneas con icono.

## Idiomas

- Los capítulos se escriben en inglés.
- Cada texto nuevo (diálogo, opción, resultado) necesita su entrada en castellano en `CNLang.lua`. El castellano va sin tildes ni ¡¿, y con ñ.
- El log guarda el texto en inglés y Tprint lo traduce al pintarlo.

## Escribir historia: checklist
- [ ] **Texto en inglés y solo ASCII.** Sin tildes, `ñ` ni comillas tipográficas: no hay glifos.
- [ ] **Cada `nextEvent` y `onVictory` existe** en `events`, y no hay ids duplicados.
- [ ] **Decisiones de 2 a 4 opciones**, de 22 caracteres o menos cada una para que quepan en video3 con el icono.
- [ ] **Combates.** Cada id de `enemyIds`/`enemyId` existe en `BD.enemies` y su `spriteRow` tiene sprite (ver `rg-content` y `rg-sprites`). Como mucho 3 enemigos por combate.
- [ ] **Recompensas.** Los nombres de `items` coinciden exactamente con un `name` de BD.
- [ ] **Fases.** Los eventos nuevos están en el `events` de alguna fase (si no, se usa la fase 1 por defecto).
- [ ] **Ramas.** Toda rama converge o acaba en `chapter_end`; no puede haber callejones sin salida.
- [ ] **Flags.** Cada `ifFlag`/`ifNotFlag` tiene su `setFlag` en algún evento, y cada lugar con recompensa se esconde (`ifNotFlag`) o pasa por un `branch` cuando ya se hizo, para que no se repita.
- [ ] **Lugares (mapa).** Cada evento nuevo está en un lugar: en `places = {id = {eventos...}}` del capítulo o en `place` de su fase. El id es un nodo de `CNMap.lua`; si el lugar es nuevo, añade el nodo (x, y, icono, nombre), sus caminos (`links`), su letra en `fogRows` y su nombre al diccionario. Para que la historia descubra un lugar sin visitarlo, usa `reveal = "id"` (o `{"id", ...}`) en el evento. Los lugares `secret` solo salen así. El mundo y los actos están en `docs/WORLD.md`.
- [ ] **Sonido.** Si el lugar o la fase son nuevos, dales música en `sound.music` del manifiesto (`places` o `backgrounds`). Para un efecto puntual (una puerta, un grito...), usa `sound = "nombre"` en el evento, con un nombre de `Sound.sfx`.
- [ ] **Diagrama.** Antes de escribir un capítulo, dibuja el grafo de eventos en texto, con ids y flechas, y enséñaselo al usuario.

- [ ] **Misiones.** Si el capitulo tiene misiones secundarias, declaralas en `quests` con sus pistas.
- [ ] **Peligros.** Si una zona tiene peligro (`hazards`), que se pueda conseguir antes el ítem que protege.

## Ideas de tipos de evento nuevos (no implementados)
Para cada tipo nuevo hace falta un handler en `ExecuteEvent` y documentarlo aquí.
- `give_skill_point`. (Los flags y `branch` ya están implementados: ver arriba.)

## Añadidos del capítulo 3

- `boss` en un evento `combat` puede ser `true` (pista `boss`) o un id de string con pista propia en `sound.music.bosses[id]` del manifiesto.
- Un evento `forge` con `npc` y `maxLevel` limita la forja de ese herrero (Dunstan: 2, o 3 tras `dunstan_done`).
- Al pasar de capítulo con `chapter_end`, `Chapters` pone `gameState.chapterCardFor` y la siguiente Z muestra la tarjeta de título (`StartChapterCard`) antes del evento de entrada. La partida nueva también la muestra.

## Añadidos del capítulo 4

- **4 "Gearford"** (`foundryBG`, mapa zoom `city`). Siete lugares con hub (el taller no tiene: sin vuelta atrás). Cuatro misiones en el diario (el aprendiz, el carbón, el reloj y el secreto del gremio), tres entradas al gremio y tres salidas con la jefa. El grafo y los flags están en la cabecera de `CHAPTER_4` (con spoilers). Acaba en 99 sin capítulo 5 ("To be continued...").
- Un `branch` puede llevar `ifFlag` e `ifNotFlag` a la vez (regalo de una sola vez según un flag heredado: eventos 2 y 42).
- Pagar con `ifGold` en la opción y `gold = -N` en el `reward` (peaje y cama).

## Añadidos de los minijuegos (2026-12-22)

Todos son `type = "minigame"` con `nextEvent` (una decision) y los despacha `Minigame.lua` por `game`:

- `fishing` (`spot`, `casts`), `cards` y `twentyone` (`npc` = banca, `bet`), `darts` (`npc`, `bet`).
- `lockpick` (`level` 1-3, `flag`, `loot`, `title`, `okEvent` al abrir) y `loot` (`loot`, `flag`, `title`): un cofre con `flag` ya puesto no se repite; condiciona su opcion con `[no flag]`.
- `bounty` (`board`): tablon de recompensas.
- `craft` no sale en capitulos: lo abre el menu de recetas.
- Evento `socket` (`text`, `question`, `gold`, `nextEvent`): decision en dos pasos (pieza y gema) que genera `Chapters`.

## Final del juego (capítulo 9)

- **`chapter_end` con `ending`**: `ending = "Titulo"` y `endingKind = "bad" | "normal" | "good"`. En vez de pasar de capítulo, `HandleChapterEnd` pone `gameState.ending` y GameController pinta `EndingUI` (FIN, nombre y tipo del final, el viaje y el reparto de `endingCast` del manifiesto). Los finales vistos se guardan en `FlashMemory0` (`data.endings`) y salen como "Finales: N/endingCount". Z vuelve al título.
- **Epílogo sin decisiones**: la partida se guarda en cada decisión, así que entre la elección del final y el `chapter_end` solo hay `dialogue` y `branch`. El lugar del epílogo no tiene peligro de zona.
- **Condición por cuenta**: una opción o un `branch` acepta `ifFlags = {"a", "b", ...}` con `atLeast = N` (al menos N puestos; sin `atLeast`, todos). Sirve para sumar decisiones de toda la partida.
- **Fondo por evento**: `background = "clave"` en el evento manda sobre `eventBackgrounds`, el lugar y la fase (`GetBackground`).
- Las reglas de los tres finales están en la cabecera de `C1Chapters.CHAPTER_9` (flags de piedad y de aliados).
