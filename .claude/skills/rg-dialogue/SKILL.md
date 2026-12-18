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
    [100] = { type = "combat", enemyId = 1, onVictory = 3, onDefeat = "game_over" },
    [11]  = { type = "reward", items = {"Rock"}, hunger = 20, sleepyness = 0, text = "...", nextEvent = 12 },
    [30]  = { type = "chapter_end", text = "...", nextChapter = 1, nextSubchapter = 0 },
  }
}
```
- **Ids de evento.** Son claves numéricas libres. Convención actual: 0–99 para narrativa y decisiones, 100 en adelante para combates.
- **Elegir capítulo.** `Chapters:GetEvent(chapter, id)` y `GetCurrentPhase` solo conocen el **capítulo 0**, con `if chapter == 0`. Para añadir el capítulo 1:
  - Generaliza con una tabla `Chapters.list = { [0] = CHAPTER_0, [1] = CHAPTER_1 }`.
  - Arranca el capítulo nuevo al terminar el anterior. Ahora `chapter_end` solo pone `chapterComplete = true` y todo se detiene.
- **Fondos.** En teoría, `phases` decide el fondo. Pero `DrawBackground()` solo comprueba que la fase tenga `background` y **siempre pinta `bgsSpr[1]`** (las alcantarillas). Para un fondo nuevo:
  - Añade el PNG de 128×64 a `bgsSpr`.
  - Cambia `DrawBackground` para que busque el sheet por `phase.background`, por ejemplo con un mapa `{sewersBG = ..., cityBG = ...}`.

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
   - Crea `Enemy:new(enemyId)`, pone `inCombat = true` y guarda `combatVictoryEvent` y `combatDefeatEvent`.
   - Al ganar, `CombatSystem:HandleVictory` deja `waitingForInput = true` con `nextEvent = onVictory`. El jugador pulsa Z para seguir.
   - Al perder, se pone `gameOver = true` y **nada lo procesa**. Hay que implementar la pantalla de game over y el reintento o la carga.
5. **Avance con Z.** Lo hace `HandleChapterProgression()`, la primera función de `update()`:
   - Está bloqueado si hay menús abiertos: inventario, filtrado, skill tree, opciones, ítem confirmado o selección de stat.
   - Con `waitingForInput` y Z, ejecuta `nextEvent` y hace `return` para no procesar una decisión en el mismo tick.

## Problemas conocidos
- **Texto que no cuadra.** Los textos del capítulo 0 dicen "wolf" o "alpha", pero los enemigos 1 a 3 son ratas (`Weak rat`, `Rat`, `Alpha Rat`).
- **`currentEvent` desactualizado.** `gameState.currentEvent` nunca se actualiza tras el evento 0, así que la fase o fondo y el guardado no saben dónde está el jugador.
  - **Arreglo:** poner `gameState.currentEvent = eventId` en `ExecuteEvent`.
- **Sin indicador de continuar.** No hay nada que avise de que el juego espera Z.
  - **Recomendado:** mientras `waitingForInput` sea true, pintar en video3 el botón Z (`guiButtons` 4,0) o la flecha `logIcons` 5, con parpadeo usando `CPU.Time`.
- **Texto de una tirada.** Cada `dialogue` es una sola entrada de log. Un texto largo hace scroll en un log de 32 px (unas 4 líneas).
  - Divide la narrativa larga en varios eventos `dialogue` encadenados: **máximo unos 80–90 caracteres por evento**, es decir, 3 líneas con icono.

## Escribir historia: checklist
- [ ] **Texto en inglés y solo ASCII.** Sin tildes, `ñ` ni comillas tipográficas: no hay glifos.
- [ ] **Cada `nextEvent` y `onVictory` existe** en `events`, y no hay ids duplicados.
- [ ] **Decisiones de 2 a 4 opciones**, de 22 caracteres o menos cada una para que quepan en video3 con el icono.
- [ ] **Combates.** `enemyId` existe en `BD.enemies` y su `spriteRow` tiene sprite (ver `rg-content` y `rg-sprites`).
- [ ] **Recompensas.** Los nombres de `items` coinciden exactamente con un `name` de BD.
- [ ] **Fases.** Los eventos nuevos están en el `events` de alguna fase (si no, se usa la fase 1 por defecto).
- [ ] **Ramas.** Toda rama converge o acaba en `chapter_end`; no puede haber callejones sin salida.
- [ ] **Diagrama.** Antes de escribir un capítulo, dibuja el grafo de eventos en texto, con ids y flechas, y enséñaselo al usuario.

## Ideas de tipos de evento nuevos (no implementados)
Para cada tipo nuevo hace falta un handler en `ExecuteEvent` y documentarlo aquí.
- `shop`: lista de ítems en video3 y compra con oro.
- `rest`: recupera sueño y salud, y avanza el tiempo.
- `check`: tirada de stat. Ejemplo: `{stat="agility", dc=8, onPass=…, onFail=…}`.
- `give_skill_point` y `set_flag` / `if_flag`, para que las decisiones tengan memoria y el guardado en FlashMemory sea más fácil.
