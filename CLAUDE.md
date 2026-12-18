# CLAUDE.md — RPG-retrogadgets

RPG de texto para **Retro Gadgets**, escrito en **Luau**. El gadget tiene una pantalla principal de 128×64, una pantalla de log, una de opciones y otra de skills, una cruceta, varios LedButtons y keypads de test. Los textos del juego están en inglés; los comentarios del código y el README, en español.

## Reglas de trabajo

- **No hagas commit, push ni PR** sin el OK explícito del usuario en la conversación.
- **No hay test runner.** El código solo se ejecuta dentro de Retro Gadgets. Cada cambio lo verifica el usuario in-game. Antes de dárselo para probar:
  - Revisa la sintaxis a mano.
  - Indica qué debería ver en pantalla y qué botones pulsar para comprobarlo.
- **No toques `img/` a ciegas.** Para los sprites, usa `tools/rgsprite.py` (ver skill `rg-sprites`). Escribe siempre a un archivo nuevo o temporal, salvo que el usuario pida sobrescribir. Ojo: lo que entra en `img/` lo sube `rgsync` al gadget.
- **`Backups/`** son copias antiguas. No las edites ni las uses como referencia; la verdad está en la raíz y en git.

## Archivos

| Archivo | Rol |
|---|---|
| `GameController.lua` | Script raíz del CPU. Contiene el mapa de hardware, el estado global (flags de menú y `gameState`), la entrada (`update()`, `eventChannel1`) y el orquestador. |
| `Utils.lua` | Todo el **pintado**: `Tprint`, inventario, ficha, sub-stats, opciones, recetas, skill tree, combate, barra de estados, log. |
| `Player.lua` | Clase del jugador: stats, subStats, equipo, inventario, uso de ítems, recetas, buffs y debuffs, hambre y sueño. |
| `Enemy.lua` | Clase del enemigo, creada desde `BD.enemies[id]`. Contiene la IA, los ataques, los estados y los drops. |
| `CombatSystem.lua` | `StatusEffects`, `ExecuteTurn`, victoria y derrota. |
| `Skill.lua` | Aprender, equipar y usar skills (`BD.skills`). |
| `Chapters.lua` | Datos de capítulos y eventos, más el despachador `ExecuteEvent`. |
| `BD.lua` | Base de datos: ítems, recetas, skills, enemigos. |
| `img/` | Sprite sheets PNG. `rgsync` los sincroniza con las hojas del gadget del mismo nombre. |
| `mp3/` | Audio. Todavía no se reproduce nada. |
| `tools/rgsprite.py` | Herramienta de pixel art: PNG ↔ texto, preview, info y place. Solo stdlib. |
| `tools/palettes/resurrect64.pal` | La paleta de la casa, **Resurrect 64**. |
| `tools/rgsync.cmd` | Lanzador de `rgsync`, que sincroniza el código y los sprites con el gadget (doble clic = `watch`). |

## Sincronizar código y sprites con el gadget (`rgsync`)

La herramienta es compartida por todos los gadgets y está en `..\rgsync\rgsync.py`, fuera de este repo (ver su `README.md`). El código y las hojas de sprites viven dentro de `Documents\My Games\Retro\Gadgets\E8EE4DC4.rgadget`; `rgsync` lee y reescribe directamente esos assets. Este proyecto está enlazado en `.rgsync/config.json`, que no se versiona.

- **Funciona con el juego abierto.** El juego escribe el gadget al guardarlo en el archivo y lo lee del disco al sacarlo. Para cargar cambios: guardar el gadget y volver a sacarlo.
- Sincroniza `*.lua` (raíz) y `img/*.png` (hojas de sprites).
- `tools\rgsync.cmd` con doble clic muestra `status` y entra en `watch`, que sincroniza en los dos sentidos:
  - Guardar un `.lua` o un `.png` lo sube al gadget.
  - Lo editado en el juego (código o sprites) se baja al repo.
  - Si el juego guarda encima una copia vieja (gadget en la mesa durante un push), se detecta y se vuelve a subir.
  - Si cambió en los dos lados, sale `CONFLICTO` y no toca nada.
- **Archivos nuevos:** un `.lua` o un `.png` que el gadget no tiene se **crea** como asset nuevo al subirlo. No hace falta tocar nada en el juego.
  - Una hoja nueva hereda la celda de otra hoja: ajústala con `tools\rgsync.cmd grid img/NOMBRE.png WxH`.
  - Un `.lua` nuevo solo se ejecuta si alguien lo carga con `require`.
- Comandos: `tools\rgsync.cmd status | push [F] | pull [F] | grid F WxH | backups | restore [N]`, más `--force` y `--no-create`. `F` es, por ejemplo, `Utils.lua` o `img/itemSprites.png`.
- `status` muestra la celda (`gridSize`) de cada hoja. Esa celda es la que usa `DrawSprite`.
- Cada escritura deja un backup en `.rgsync/backups/` (guarda los 20 últimos), y el archivo nuevo se verifica antes de reemplazar al antiguo.
- Tras editar código o sprites, si `watch` no está corriendo, la IA puede hacer `tools\rgsync.cmd push`. Después le dice al usuario que guarde el gadget en el archivo y lo vuelva a sacar.

Las convenciones de código son:
- `require("X.lua")` devuelve una tabla.
- Las clases siguen el patrón `X:new()` con `setmetatable`.
- `Utils = Utils:new()` es una instancia global.
- Los handlers globales están en GameController.

## Hardware

| Variable | Módulo | Uso |
|---|---|---|
| `video1` | `VideoChip0` | Pantalla principal, 128×64 (`videoPrincipal` en Utils). |
| `video2` | `VideoChip1` | Log, 32 px de alto. |
| `video3` | `VideoChip2` | Opciones, decisiones y menú de combate. |
| `video4` | `VideoChip3` | Skills equipadas (ScreenButton0/1). |
| `buttonZ` / `buttonX` | `LedButton0` / `1` | Confirmar / cancelar. |
| `buttonA` / `S` / `D` | `LedButton5` / `2` / `11` | Inventario / ficha / skill tree. |
| `buttonLogUp` / `Down` | `LedButton3` / `4` | Scroll del log. |
| `dPad` | `DPad0` | Navegación por eventos en `eventChannel1`. |
| `keypad0` / `1` | `Keypad0` / `1` | Test: alternan buffs y debuffs. |

Declarados pero sin usar: `buttonSelect` y `buttonStart` (`LedButton14`/`15`), `skillLeds`, `ligthSwitch`, `screenButtonSkills`, `flashMemory`, `audio`.

## Skills del proyecto (`.claude/skills/`)

| Skill | Para qué |
|---|---|
| `rg-luau` | API de Retro Gadgets, gotchas de Luau y del motor, y estructura de `update()` y eventos. |
| `rg-sprites` | Crear y editar sprites con `rgsprite.py`, el catálogo de cada sheet y la guía de estilo. |
| `rg-ui` | Pintar en cada pantalla: coordenadas, `Tprint`, números alineados, selectores, inventario, menús y prioridades de entrada. |
| `rg-dialogue` | Sistema de capítulos, eventos, diálogos y decisiones (`gameState`), el log y cómo añadir historia. |
| `rg-content` | Esquemas de BD (ítems, effectTags, recetas, enemigos, skills, estados) y fórmulas de combate y progresión. |

## Bugs conocidos (sin arreglar a 2026-12-18)

1. **Rata o lobo.** Los textos del capítulo 0 dicen "wolf", pero los enemigos son ratas.
2. **Skills en combate.** No se pueden usar: el menú de combate solo tiene Attack y Use Item, y los ScreenButtons no se leen.
3. **Game over.** `gameState.gameOver` y `onDefeat = "game_over"` no se manejan.
4. **Estado `stun`.** Lightning Bolt aplica `"stun"`, que no existe en `CombatSystem.StatusEffects`.
5. **effectTags de comida.** Las tags compuestas en un solo string (`"1 HP, 2 HUNG"`) se parsean mal. Debe ser una tag por elemento.
6. **Mana Potion.** `plusMana` y `plusMaxMana` no existen, así que usar una Mana Potion revienta el juego.
7. **Color del tinte.** `vec3(60,60,60)` se usa como tinte en `DrawPlayerStatusBar`; debe ser `Color(60,60,60)`.
8. **Código muerto en el bucle.**
   - `Update()` (con mayúscula) nunca se llama.
   - `TestingUpdate()` corre en cada frame.
   - `Testing()` crea el jugador con equipo de prueba.
9. **Animación de combate.** `UpdateCombatAnimation` asume 1/60 s por tick; debe usar `gdt.CPU0.DeltaTime`.
10. **Eventos.**
    - `gameState.currentEvent` no se actualiza.
    - `chapter_end` cambia `player.chapter` a 1, pero el capítulo 1 no existe.
11. **Skill tree.** La navegación horizontal tiene hardcodeados los ids 4 y 1.
12. **Aprender skills.** La UI no pasa por `Skill:LearnSkill`, así que las pasivas no aplican `statBonus` y `requiredLevel` no se comprueba.
13. **`ResetSelection` duplicado.** Hay dos `local function ResetSelection` en GameController; el segundo es código muerto.
14. **Altura del log.** El log calcula 8 px por línea y `Tprint` pinta a 7 px.
15. **Datos sin usar.**
    - `BD.tier*_enemies`, `BD.bosses`, `BD.active_skills` y `BD.passive_skills`.
    - El audio no se usa: existe `Utils:PlayAudio`, pero nadie la llama.
