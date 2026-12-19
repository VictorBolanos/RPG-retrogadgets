# CLAUDE.md — RPG-retrogadgets

RPG de texto para **Retro Gadgets**, escrito en **Luau**. El gadget tiene una pantalla principal de 128×64, una pantalla de log, una de opciones y otra de skills, una cruceta, varios LedButtons y keypads de test. Los textos del juego están en inglés; los comentarios del código y el README, en español.

## Reglas de trabajo

- **No hagas commit, push ni PR** sin el OK explícito del usuario en la conversación.
- **No hay test runner.** El código solo se ejecuta dentro de Retro Gadgets. Cada cambio lo verifica el usuario in-game. Antes de dárselo para probar:
  - Revisa la sintaxis a mano.
  - Indica qué debería ver en pantalla y qué botones pulsar para comprobarlo.
- **No toques `Img/` a ciegas.** Para los sprites, usa `tools/rgsprite.py` (ver skill `rg-sprites`). Escribe siempre a un archivo nuevo o temporal, salvo que el usuario pida sobrescribir. Ojo: lo que entra en `Img/` lo sube `rgsync` al gadget.
- **`Backups/`** son copias antiguas. No las edites ni las uses como referencia; la verdad está en `GameController.lua`, `Scripts/`, `Img/` y git.

## Archivos

Las carpetas del repo son las mismas que las del gadget (ver [Carpetas y referencias](#carpetas-y-referencias)).

| Archivo | Rol |
|---|---|
| `GameController.lua` | Script raíz del CPU (en la raíz del gadget). Contiene el mapa de hardware, el estado global (flags de menú y `gameState`), la entrada (`update()`, `eventChannel1`) y el orquestador. |
| `Scripts/UI/Utils.lua` | Todo el **pintado**: `Tprint`, inventario, ficha, sub-stats, opciones, recetas, skill tree, combate, barra de estados, log. |
| `Scripts/Core/Player.lua` | Clase del jugador: stats, subStats, equipo, inventario, uso de ítems, recetas, buffs y debuffs, hambre y sueño. |
| `Scripts/Core/Enemy.lua` | Clase del enemigo, creada desde `BD.enemies[id]`. Contiene la IA, los ataques, los estados y los drops. |
| `Scripts/Core/CombatSystem.lua` | `StatusEffects`, `ExecuteTurn`, victoria y derrota. |
| `Scripts/Core/Skill.lua` | Aprender, equipar y usar skills (`BD.skills`). |
| `Scripts/Data/Chapters.lua` | Datos de capítulos y eventos, más el despachador `ExecuteEvent`. |
| `Scripts/Data/BD.lua` | Base de datos: ítems, recetas, skills, enemigos. |
| `Img/Fonts/` | Las 5 fuentes (`gameFont*.png`). |
| `Img/GUI/` | Fondos de pantalla y ventanas (`gui*.png`), selectores y botones. |
| `Img/Icons/` | Iconos: ítems, skills, estados, log y GUI. |
| `Img/Enemies/` | `enemySprites.png`. |
| `Img/Backgrounds/` | Fondos de escena (`sewersBG.png`). |
| `Img/Debug/` | `debugSpr.png`. |
| `grids.json` | Celda (`gridSize`) de cada hoja de sprites, por nombre. |
| `mp3/` | Audio. Todavía no se reproduce nada. |
| `tools/rgsprite.py` | Herramienta de pixel art: PNG ↔ texto, preview, info y place. Solo stdlib. |
| `tools/palettes/resurrect64.pal` | La paleta de la casa, **Resurrect 64**. |
| `tools/rgsync.cmd` | Lanzador de `rgsync`, que sincroniza el código y los sprites con el gadget (doble clic = `watch`). |

## Sincronizar código y sprites con el gadget (`rgsync`)

La herramienta es compartida por todos los gadgets y está en `..\rgsync\rgsync.py`, fuera de este repo (ver su `README.md`). El código y las hojas de sprites viven dentro de `Documents\My Games\Retro\Gadgets\E8EE4DC4.rgadget`; `rgsync` lee y reescribe directamente esos assets, **y sus carpetas**. Este proyecto está enlazado en `.rgsync/config.json`, que no se versiona.

- **Funciona con el juego abierto.** El juego escribe el gadget al guardarlo en el archivo y lo lee del disco al sacarlo. Para cargar cambios: guardar el gadget y volver a sacarlo.
- Sincroniza todos los `*.lua` y `*.png` del proyecto, en cualquier subcarpeta (menos `tools/`, `Backups/`, `mp3/` y las carpetas que empiezan por `.`), y `grids.json`, que guarda la **celda** (el corte, `gridSize`) de cada hoja, como `"itemSprites.png": "8x8"`.
- **La carpeta del repo es la carpeta del gadget.** `Scripts/Core/Player.lua` está en la carpeta `Scripts/Core` del gadget.
  - Mover un archivo en el repo lo mueve en el gadget (y crea las carpetas que falten), y moverlo en el juego lo mueve en el repo.
  - El archivo se identifica por su **nombre**, así que no puede haber dos con el mismo nombre aunque estén en carpetas distintas: salen como `NO VALE`.
- `tools\rgsync.cmd` con doble clic muestra `status` y entra en `watch`, que sincroniza en los dos sentidos:
  - Guardar un `.lua` o un `.png` lo sube al gadget.
  - Lo editado en el juego (código o sprites) se baja al repo.
  - Si el juego guarda encima una copia vieja (gadget en la mesa durante un push), se detecta y se vuelve a subir.
  - Si cambió en los dos lados, sale `CONFLICTO` y no toca nada.
- **Archivos nuevos:** un `.lua` o un `.png` que el gadget no tiene se **crea** como asset nuevo al subirlo. No hace falta tocar nada en el juego.
  - Se crea en la misma carpeta que tenga en el repo.
  - Una hoja nueva usa la celda que diga `grids.json`. Si no aparece ahí, hereda la de otra hoja y se apunta.
  - Un `.lua` nuevo solo se ejecuta si alguien lo carga con `require`.
- Comandos: `tools\rgsync.cmd status | push [F] | pull [F] | grid F WxH | backups | restore [N]`, más `--force` y `--no-create`. `F` es el nombre o la ruta, por ejemplo `Utils.lua` o `Img/Icons/itemSprites.png`.
- Celdas: la que usa `DrawSprite(pos, hoja, col, fila)` es la del gadget, y `status` la muestra. Para cambiarla, edita `grids.json` (`watch` la sube) o usa `tools\rgsync.cmd grid NOMBRE.png WxH`. Si la cambias en el juego, se baja al JSON.
- Un archivo que no se puede leer (un PNG roto o un `.lua` que no está en UTF-8) sale como `NO VALE` y no bloquea al resto.
- Cada escritura deja un backup en `.rgsync/backups/` (guarda los 20 últimos), y el archivo nuevo se verifica antes de reemplazar al antiguo.
- **Referencias rotas.** `status`, `push` y `watch` revisan cada `SpriteSheets["..."]` y `require("...")` del código, y avisan con `REFERENCIAS ROTAS` si apuntan a algo que no existe (con una pista de dónde está).
- Tras editar código o sprites, si `watch` no está corriendo, la IA puede hacer `tools\rgsync.cmd push`. Después le dice al usuario que guarde el gadget en el archivo y lo vuelva a sacar.

## Carpetas y referencias

Comprobado in-game y en la [documentación de `require`](https://docs.retrogadgets.game/interfaces/require.html):

- **Sprites:** `rom.User.SpriteSheets["Img/Icons/itemSprites.png"]`. Es la ruta desde la raíz del gadget, **sin `/` inicial**. Ni el nombre solo (`"itemSprites.png"`) ni `"/Img/..."` funcionan.
- **Scripts:** `require("/Scripts/Core/Player.lua")`. La `/` inicial es la raíz del gadget. Sin ella, la ruta es relativa a la carpeta del script que llama (`./` y `../` también valen). El `.lua` es opcional. En este proyecto se usa siempre la ruta absoluta con `/`.
- **Si mueves o renombras un archivo o una carpeta, hay que cambiar sus referencias en el código.** `rgsync` avisa de las que se rompen, pero no las arregla.
- Un archivo nuevo va en la carpeta que le toque: lógica en `Scripts/Core`, datos en `Scripts/Data`, pintado en `Scripts/UI`, y cada hoja en su carpeta de `Img/`.

Las convenciones de código son:
- `require("/Scripts/.../X.lua")` devuelve una tabla.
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
