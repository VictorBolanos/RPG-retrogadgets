---
name: rg-dialogue
description: Chapter / event / dialogue / decision system of this Retro Gadgets RPG - event types (dialogue, decision, combat, reward, chapter_end), gameState flags (waitingForInput, waitingForDecision, nextEvent), how Z advances text, how choices are shown on video3 and navigated with the DPad, how the log shows story text, and the checklist for writing new chapters or branching story. Use when adding story content, new event types, or changing dialogue/choice flow.
---

# Capítulos, diálogos y decisiones

## Modelo de datos (`Chapters.lua`)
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
    [52]  = { type = "shop", text = "...", stock = {{item = "Bread", price = 5}}, nextEvent = 51 },
    [30]  = { type = "chapter_end", text = "...", nextChapter = 1, nextSubchapter = 0 },
  }
}
```
- **Ids de evento.** Son claves numéricas libres. Convención actual: 0–99 para narrativa y decisiones, 100 en adelante para combates.
- **Elegir capítulo.** `Chapters.list = { [0] = CHAPTER_0 }`; `GetChapter`, `GetEvent` y `GetCurrentPhase` lo leen. Para añadir el capítulo 1, define `Chapters.CHAPTER_1` y añade `[1] = Chapters.CHAPTER_1` a la lista. El `chapter_end` del capítulo 0 ya salta a él en cuanto exista su evento 0.
- **Fondos.** `phase.background` es una clave de `bgsSpr` en GameController (`{sewersBG = ...}`). `DrawBackground` usa las alcantarillas si la clave no existe. Para un fondo nuevo:
  - Añade el PNG de 128×64 a `Img/Backgrounds/`.
  - Añade la entrada a `bgsSpr`, por ejemplo `cityBG = rom.User.SpriteSheets["Img/Backgrounds/cityBG.png"]`.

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
   - Al ganar, `CombatSystem:HandleVictory` deja `waitingForInput = true` con `nextEvent = onVictory`. El jugador pulsa Z para seguir.
   - Al perder (o con HP 0 fuera de combate), se pone `gameOver = true`: `HandleGameOver` pinta la pantalla y Z carga el último guardado (`ContinueGame`) o, si no hay, empieza de cero (`ResetGame`).
6. **check / rest / shop**
   - `check`: tirada de `stat` + 1d10 contra `dc`, con el resultado en el log; sigue a `onPass` u `onFail` (pulsando Z).
   - `rest`: cura el 50% de la vida, llena el maná, +40 de sueño y -10 de hambre.
   - `shop`: reutiliza el menú de decisiones. Cada ítem del `stock` es una opción (`buy`, `price`) que compra sin cerrar el menú (`Chapters:BuyOption`); "Leave" sigue a `nextEvent`.
7. **Guardado (FlashMemory).** Al llegar a cada `decision`, Chapters llama a `gameState.onDecisionReached`, que hace `SaveGame()` (log "Game saved."). Al arrancar con partida guardada sale la pantalla de título (Continue / New game). Continuar repite esa decisión. El guardado es plano: stats base, nivel, vida, inventario, equipo, skills, recetas, estados y `currentEvent`. Si cambia el formato, sube `SAVE_VERSION` en GameController (los guardados viejos se ignoran).
5. **Avance con Z.** Lo hace `HandleChapterProgression()`, la primera función de `update()`:
   - Está bloqueado si hay menús abiertos: inventario, filtrado, skill tree, opciones, ítem confirmado o selección de stat.
   - Con `waitingForInput` y Z, ejecuta `nextEvent` y hace `return` para no procesar una decisión en el mismo tick.

## Problemas conocidos
- **Fin de capítulo.** `chapter_end` solo pasa al siguiente si `GetEvent(nextChapter, 0)` existe; si no, escribe "To be continued..." y pone `chapterComplete = true`.
- **Indicador de continuar.** Mientras `waitingForInput` sea true (fuera de combate y sin decisión), video3 muestra el botón Z parpadeando y "Continue" (`Utils:PrintContinueHint`).
- **Texto de una tirada.** Cada `dialogue` es una sola entrada de log. Un texto largo hace scroll en un log de 32 px (unas 4 líneas).
  - Divide la narrativa larga en varios eventos `dialogue` encadenados: **máximo unos 80–90 caracteres por evento**, es decir, 3 líneas con icono.

## Escribir historia: checklist
- [ ] **Texto en inglés y solo ASCII.** Sin tildes, `ñ` ni comillas tipográficas: no hay glifos.
- [ ] **Cada `nextEvent` y `onVictory` existe** en `events`, y no hay ids duplicados.
- [ ] **Decisiones de 2 a 4 opciones**, de 22 caracteres o menos cada una para que quepan en video3 con el icono.
- [ ] **Combates.** Cada id de `enemyIds`/`enemyId` existe en `BD.enemies` y su `spriteRow` tiene sprite (ver `rg-content` y `rg-sprites`). Como mucho 3 enemigos por combate.
- [ ] **Recompensas.** Los nombres de `items` coinciden exactamente con un `name` de BD.
- [ ] **Fases.** Los eventos nuevos están en el `events` de alguna fase (si no, se usa la fase 1 por defecto).
- [ ] **Ramas.** Toda rama converge o acaba en `chapter_end`; no puede haber callejones sin salida.
- [ ] **Diagrama.** Antes de escribir un capítulo, dibuja el grafo de eventos en texto, con ids y flechas, y enséñaselo al usuario.

## Ideas de tipos de evento nuevos (no implementados)
Para cada tipo nuevo hace falta un handler en `ExecuteEvent` y documentarlo aquí.
- `give_skill_point` y `set_flag` / `if_flag`, para que las decisiones tengan memoria y el guardado en FlashMemory sea más fácil.
