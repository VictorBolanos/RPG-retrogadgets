# CLAUDE.md — RPG-retrogadgets

RPG de texto para **Retro Gadgets**, escrito en **Luau**. El gadget es una **consola con 3 cartuchos magneticos**; el RPG es el cartucho 1 (ver [Cartuchos](#cartuchos)). La consola tiene una pantalla principal de 128×64, una pantalla de log, una de opciones y otra de skills, una cruceta y varios LedButtons. Los textos del juego están en inglés y castellano (ver [Idiomas](#idiomas)); **todo el código, incluidos los comentarios, va en inglés** (orden del usuario, 2026-12-22); el README y estos docs, en español.

## Empieza por el grafo (`docs/graph/`)

Para no gastar contexto, **no abras archivos enteros al empezar**. Lee primero `docs/graph/GRAPH.md` (unos 6 KB: archivos, orden de `update()`, datos del cartucho, mapas y resumen de capítulos). Después busca con grep lo que necesites, y lee del archivo real solo esas líneas.

- `docs/graph/FUNCTIONS.md`: cada función con su línea, a quién llama y quién la llama.
- `docs/graph/CHAPTERS.md`: el grafo de eventos de cada capítulo (tipo, lugar, saltos, condiciones, flags e ítems), con la línea de cada evento en `C1Chapters.lua`. No copia los diálogos.
- `docs/graph/graph.json`: lo mismo en JSON.
- Se genera con `python -I tools/build_graph.py` (solo stdlib; usa `tools/lualit.py`, un lector de tablas Lua). **Regenéralo al acabar cada cambio de código o de capítulos**, antes de dárselo al usuario. Los números de línea solo valen si está al día.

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
| `Scripts/Core/Player.lua` | Clase del jugador: stats, subStats, equipo, inventario, uso de ítems, recetas, buffs y debuffs, hambre y sueño (`hunger` es un medidor de comida: 100 lleno, 0 hambriento), forja (`forge`) y tags de protección (`HasTag`). |
| `Scripts/Core/Enemy.lua` | Clase del enemigo, creada desde `BD.enemies[id]`. Contiene la IA, los ataques, los estados y los drops. |
| `Scripts/Core/CombatSystem.lua` | `StatusEffects`, `ExecuteTurn`, victoria y derrota. |
| `Scripts/Core/Skill.lua` | Aprender, equipar y usar skills (`BD.skills`). Para aprender una skill hace falta toda su cadena de `requiredSkill`, hasta la primera del árbol. |
| `Scripts/Core/Trader.lua` | Comerciantes (`BD.npcs`): listas de compra y venta, precios, `Buy`/`Sell`, el oro de cada NPC (`gameState.npcGold`) y su escaparate con existencias y reposición (`gameState.shops`, `gameState.clock`). |
| `Scripts/Core/Stash.lua` | Cofre privado del jugador, compartido por todas las posadas (`gameState.stash`): listas de las pestañas cofre y bolsa, `Store` y `Take`. Lo pinta `Utils:PrintStashScreen`. |
| `Scripts/Core/Chapters.lua` | **Motor** de capítulos y eventos (común a todos los cartuchos): el despachador `ExecuteEvent`, los flags de historia (`setFlag`), las opciones condicionales, los eventos `branch`, `explore` y `forge`, el diario (`Quests`) y los peligros de zona (`HAZARDS`). `Chapters.list` lo rellena el cartucho. |
| `Scripts/Core/Lang.lua` | Idiomas: `Lang:T` (traduce), `Lang:F` (formatea), `Lang:Tags`, `Set`/`Next`/`Load`/`Save`, los glifos ñ/Ñ y el diccionario de la consola. |
| `Scripts/Core/Sound.lua` | Controlador de sonido (ver [Sonido](#sonido)): música con fundidos y posición guardada por pista, efectos en cola (`Play`, `Seq`, `Jingle`) y volumen general. |
| `Scripts/Core/WorldMap.lua` | Mapa del mundo (tecla M): lugares visitados y revelados (flags `map_<id>` y `known_<id>`), estado de cada nodo, niebla y navegación (`Open`, `Move`, `Enter`, `Back`). Lo pinta `Utils:PrintMap`. |
| `Scripts/Core/Minigame.lua` | Logica de los minijuegos (pesca y cartas Mayor o menor) y **despachador** del resto por `game` (Craft, TavernGames, Loot, Bounty): fases, fisica de la caja y el pez, especies por sitio (`BD.fishing`), diario de pesca (`gameState.fishLog`), apuestas con el oro del NPC (`Trader:GetGold`), `Update`, `DPad` y `WantsZ`. Ver [Minijuegos](#mecánicas-de-aventura-detalle-en-rg-dialogue-y-rg-content). |
| `Scripts/UI/EndingUI.lua` | Pantalla del final (`gameState.ending`): FIN, el nombre del final y su tipo (malo, normal o bueno), y créditos con el viaje (nivel, enemigos, oro, finales vistos) y el reparto (`endingCast` del manifiesto). Z vuelve al título. |
| `Scripts/UI/MinigameUI.lua` | Pintado de los minijuegos a pantalla completa en video1 (barra de pesca, tapete y cartas con cifras de 3x5 a x3) y su ayuda en video3. |
| `Scripts/Core/Craft.lua` | Minijuegos de artesania (forja con el Anvil, alquimia con el Mortar y costura con el Sewing kit): 3 pasos de 0-2 puntos, premio segun el total. Lo pinta `CraftUI.lua`. |
| `Scripts/Core/TavernGames.lua` | Juegos de taberna: Veintiuna (`twentyone`) y dardos (`darts`), con la banca del NPC. Los pinta `TavernUI.lua`. |
| `Scripts/Core/Loot.lua` | Cerraduras con ganzuas (`lockpick`) y pantalla de botin (`loot`, tablas `BD.loot`). La pinta `LootUI.lua`. |
| `Scripts/Core/Bounty.lua` | Tablon de recompensas (`bounty`, tablas `BD.bounties`): encargos de matar N enemigos por nombre (`gameState.kills`, `gameState.bounties`). Lo pinta `BountyUI.lua`. |
| `Scripts/UI/CraftUI.lua` / `TavernUI.lua` / `LootUI.lua` / `BountyUI.lua` | Pintado a pantalla completa (video1) y ayuda (video3) de cada minijuego. |
| `Scripts/UI/FishLogUI.lua` | Diario de pesca: una pagina por sitio de pesca con sus especies (sprite, nombre y record) o "???". |
| `Scripts/UI/MgDraw.lua` | Piezas de pintado comunes de los minijuegos: colores, fuentes, texto centrado, filas de ayuda en video3, cifras grandes y cartas. |
| `Scripts/Core/Cartridge.lua` | Cartuchos: los 3 huecos (conector, FlashMemory y LED de cada uno), `Detect()` (sondea cada tick), `Load(slot)` (llena `BD` y `Chapters.list` con el contenido del cartucho), `Flash()` y `UpdateLeds()`. |
| `Scripts/Data/BD.lua` | **Registro vacío** que comparten todos los módulos. `BD:Fill(data, sheets)` lo llena en el sitio con los datos del cartucho y pone `BD.sheets` (sus hojas de sprites). |
| `Scripts/Carts/Cart1/C1Main.lua` | Manifiesto del cartucho 1: datos, capítulos, hojas (`sheets`), evento inicial, `NewPlayer`, `kits` (equipo inicial), `Testing` (DEBUG), `itemRenames` y `playerName`. |
| `Scripts/Carts/Cart1/C1Data.lua` | Datos del cartucho 1: ítems, recetas, skills, enemigos, NPCs (y los datos viejos sin usar). Es lo que antes era `BD.lua`. |
| `Scripts/Carts/Cart1/C1Lang.lua` | Diccionario castellano del cartucho 1 (ítems, skills, enemigos, NPCs y capítulos), con el texto inglés como clave. |
| `Scripts/Carts/Cart1/C1Map.lua` | Mapas del cartucho 1: `world` (Ashmoor Vale), `town` (Cogwick), `under` (Under Cogwick), `north` (The Shattered North: hielo y volcán), `wood` (Whisperwood, zoom del bosque), `mines` (Ironhollow), `city` (Gearford), `harbor` (Saltmere), `barrow` (Barrow Fields) `keep` (Lionsgate Keep) y `spire` (The Clockspire), con sus nodos, caminos y niebla (`fogRows`). |
| `Scripts/Carts/Cart1/C1Chapters.lua` | Capítulos del cartucho 1 (capítulo 0, alcantarillas; capítulo 1, ciudad y catacumbas; capítulo 2, Whisperwood; capítulo 3, Ironhollow; capítulo 4, Gearford; capítulo 5, Saltmere; capítulo 6, Barrow Fields; capítulo 7, Lionsgate Keep; capítulo 8, The Clockspire; capítulo 9, The Shattered North, el último) y `C1Chapters.list`. |
| `Img/Fonts/` | Las 5 fuentes (`gameFont*.png`). |
| `Img/GUI/` | Fondos de pantalla y ventanas (`gui*.png`), selectores y botones. |
| `Img/Icons/` | Iconos comunes: estados (`statusIcons`; fila 2, peligros de zona), log y GUI. |
| `Img/Carts/Cart1/` | Hojas del cartucho 1, en 4 carpetas: `Sprites/` (ítems, skills, enemigos y NPCs), `Maps/` (mapas e iconos), `Backgrounds/Outdoor/` (fondos de exteriores, uno por capítulo) y `Backgrounds/Indoor/` (interiores); cada fondo va junto a su `BG2`. Son `C1Items.png` (8×8; los ítems van sin borde negro y llenan la celda), `C1Skills.png` (9×9), `C1Enemies.png` (16×16), `C1Enemies2.png` (16×16, segunda hoja de enemigos: la usan los que llevan `sheet = 2`), `C1Npcs.png` (16×16, chatarrero, tinker, Briar, Maud, Dunstan, Pell, Corra, Nessa, Brann, Hobb, Tilda, Hale, Marten, Wenna, Gage, Brannoc, Mirren, Oswin, Quill, Hesk, Yrsa y Brask) y los fondos de 128×64 `C1SewersBG.png` (capítulo 0), `C1CityBG.png` y `C1CatacombsBG.png` (capítulo 1) y `C1ForestBG.png` (capítulo 2), `C1MinesBG.png` (capítulo 3), `C1FoundryBG.png` (capítulo 4) `C1HarborBG.png` (capítulo 5) `C1BarrowBG.png` (capítulo 6) `C1KeepBG.png` (capítulo 7) `C1SpireBG.png` (capítulo 8) y `C1NorthBG.png` (capítulo 9), más los de interiores (`C1CogBG`, `C1CryptBG`, `C1GuildBG`, `C1WorkshopBG`, `C1KettleBG`, `C1AnchorBG`, `C1CaveBG`, `C1LighthouseBG`, `C1ShipBG`, `C1LanternBG`, `C1ChapelBG`, `C1BarrowInBG`, `C1HallBG`, `C1GearsBG` y `C1HeartBG`), cada uno con los fotogramas 0 y 1 de su animación; el fotograma 2 va en su `C1*BG2.png` (celda 0). Mapas: `C1MapWorld.png` (celda 128x64: col 0 el valle, col 1 Cogwick), `C1MapUnder.png` (128x64: col 0 el subsuelo, col 1 el norte), `C1MapWild.png` (128x64: col 0 el bosque, col 1 las minas), `C1MapCity.png` (128x64: col 0 Gearford, col 1 Saltmere), `C1MapBarrow.png` (128x64: col 0 Barrow Fields, col 1 Lionsgate Keep), `C1MapSpire.png` (128x64: col 0 The Clockspire) y `C1MapIcons.png` (8x8: fila 0 iconos de lugar 0-31, fila 1 "?", marcador y niebla, fila 2 iconos de lugar 32-63, fila 3 iconos 64-95, el 79-87 del capítulo 8; fila = 1 + icono / 32 desde el 32). |
| `Img/Titles/` | Logo de título de cada cartucho (`C1Title.png`, 70×28, celda 70x28: engranaje con calavera y "BRASS & BONE", fondo transparente y borde de 1 px). Es también la pegatina del cartucho. |
| `Img/Stickers/` | Pegatinas de la consola (`ConsoleSticker.png`, 102×12, celda 102x12: el logo **VOLTEX RPG SYSTEM**, en cursiva noventera con rayas de velocidad y un rayo entre VOL y TEX; fondo transparente y borde de 1 px; las letras ocupan 10 px y el rayo sobresale 1 px arriba y abajo; también sale en la pantalla sin cartucho). Se suben al gadget; la pegatina la pone el usuario a mano. |
| `Img/Debug/` | `debugSpr.png`. |
| `Img/Effects/` | `vfxSprites.png` (16×16, 4 frames por efecto): efectos de las skills y de los golpes de las armas elementales en combate. |
| `docs/WORLD.md` | El mundo del cartucho 1 (geografía y borrador de los 3 actos). Tiene spoilers. |
| `docs/graph/` | Grafo generado del proyecto (`GRAPH.md`, `FUNCTIONS.md`, `CHAPTERS.md`, `graph.json`). Ver [Empieza por el grafo](#empieza-por-el-grafo-docsgraph). |
| `tools/build_graph.py` / `tools/lualit.py` | Generador del grafo y lector de tablas Lua (solo stdlib). |
| `grids.json` | Celda (`gridSize`) de cada hoja de sprites, por nombre. |
| `mp3/` | Fuentes del audio: `loops/mp3/` (música) y `sfx/` (efectos; `gb/` y `retro/` vienen de los packs de `My Games/Retro/mp3 assets`). No van al gadget tal cual: ver [Sonido](#sonido). |
| `tools/build_audio.py` | Convierte las fuentes de `mp3/` a OGG lo-fi (mono, 8 bits, 11025/16000 Hz) con los nombres del código y las deja en `My Games/Retro/Import/VOLTEX Audio`, de donde las sube `rgsync audio`. Necesita ffmpeg. |
| `tools/rgsprite.py` | Herramienta de pixel art: PNG ↔ texto, preview, info y place. Solo stdlib. |
| `tools/palettes/resurrect64.pal` | La paleta de la casa, **Resurrect 64**. |
| `tools/rgsync.cmd` | Lanzador de `rgsync`, que sincroniza el código y los sprites con el gadget (doble clic = `watch`). |

## Sincronizar código y sprites con el gadget (`rgsync`)

La herramienta es compartida por todos los gadgets y está en `..\rgsync\rgsync.py`, fuera de este repo (ver su `README.md`). El código y las hojas de sprites viven dentro de `Documents\My Games\Retro\Gadgets\E8EE4DC4.rgadget`; `rgsync` lee y reescribe directamente esos assets, **y sus carpetas**. Este proyecto está enlazado en `.rgsync/config.json`, que no se versiona.

- **Funciona con el juego abierto.** El juego escribe el gadget al guardarlo en el archivo y lo lee del disco al sacarlo. Para cargar cambios: guardar el gadget y volver a sacarlo.
- Sincroniza todos los `*.lua` y `*.png` del proyecto, en cualquier subcarpeta (menos `tools/`, `Backups/`, `mp3/` y las carpetas que empiezan por `.`), y `grids.json`, que guarda la **celda** (el corte, `gridSize`) de cada hoja, como `"C1Items.png": "8x8"`.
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
- Comandos: `tools\rgsync.cmd status | push [F] | pull [F] | grid F WxH | backups | restore [N]`, más `--force` y `--no-create`. `F` es el nombre o la ruta, por ejemplo `Utils.lua` o `Img/Carts/Cart1/Sprites/C1Items.png`.
- Celdas: la que usa `DrawSprite(pos, hoja, col, fila)` es la del gadget, y `status` la muestra. Para cambiarla, edita `grids.json` (`watch` la sube) o usa `tools\rgsync.cmd grid NOMBRE.png WxH`. Si la cambias en el juego, se baja al JSON.
- Un archivo que no se puede leer (un PNG roto o un `.lua` que no está en UTF-8) sale como `NO VALE` y no bloquea al resto.
- Cada escritura deja un backup en `.rgsync/backups/` (guarda los 3 últimos), y el archivo nuevo se verifica antes de reemplazar al antiguo.
- **Referencias rotas.** `status`, `push` y `watch` revisan cada `SpriteSheets["..."]` y `require("...")` del código, y avisan con `REFERENCIAS ROTAS` si apuntan a algo que no existe (con una pista de dónde está).
- Tras editar código o sprites, si `watch` no está corriendo, la IA puede hacer `tools\rgsync.cmd push`. Después le dice al usuario que guarde el gadget en el archivo y lo vuelva a sacar.

## Carpetas y referencias

Comprobado in-game y en la [documentación de `require`](https://docs.retrogadgets.game/interfaces/require.html):

- **Sprites:** `rom.User.SpriteSheets["Img/Carts/Cart1/Sprites/C1Items.png"]`. Es la ruta desde la raíz del gadget, **sin `/` inicial**. Ni el nombre solo (`"C1Items.png"`) ni `"/Img/..."` funcionan.
- **Scripts:** `require("/Scripts/Core/Player.lua")`. La `/` inicial es la raíz del gadget. Sin ella, la ruta es relativa a la carpeta del script que llama (`./` y `../` también valen). El `.lua` es opcional. En este proyecto se usa siempre la ruta absoluta con `/`.
- **Si mueves o renombras un archivo o una carpeta, hay que cambiar sus referencias en el código.** `rgsync` avisa de las que se rompen, pero no las arregla.
- Un archivo nuevo va en la carpeta que le toque: lógica común en `Scripts/Core`, pintado en `Scripts/UI`, y cada hoja común en su carpeta de `Img/`. Todo lo que es de un cartucho (datos, capítulos, hojas) va en `Scripts/Carts/CartN/` e `Img/Carts/CartN/` (hojas en `Sprites/`, `Maps/`, `Backgrounds/Outdoor/` o `Backgrounds/Indoor/`), con el prefijo `CN` (los nombres no pueden repetirse entre carpetas).
- **Colores de una hoja nueva:** una hoja nueva solo se crea si sus colores caben en la paleta de la hoja plantilla (unos 230). Si sale "la imagen tiene mas de 256 colores", fusiona los colores casi iguales (diferencia de 1) en un temporal y súbelo.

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
| `buttonM` | `LedButton6` | Mapa del mundo. Si la placa no lo tiene, no hay mapa. Su LED se enciende con el mapa abierto y parpadea si hay lugares nuevos. |
| `dPad` | `DPad0` | Navegación por eventos en `eventChannel1`. |
| (Cartridge) | `MagneticConnector0` | Ranura de la consola. Sin conexión aquí, no hay cartucho. |
| (Cartridge) | `MagneticConnector1` / `2` / `3` | Conector de cada cartucho (1, 2 y 3). |
| (Cartridge) | `FlashMemory3` / `2` / `4` | Partida guardada de cada cartucho (1, 2 y 3). |
| (Cartridge) | `LedButton13` / `16` / `17` | LED de cada cartucho: verde mientras está metido y tiene juego. Vale un `Led` simple: si el nombre no existe, `Cartridge` busca el primer `Led*` de la placa del cartucho (igual con `FlashMemory*`). |
| `settingsMemory` | `FlashMemory0` | De la consola. Antes guardaba la partida; ahora solo se lee para migrarla al cartucho 1. |

**LEDs** (`UpdateLeds` en GameController): el LED de Z parpadea cuando el juego espera Z para seguir (historia, título y game over), los de S y D se encienden si quedan puntos de stat o de skill, y `skillLeds` (`Led8`/`Led9`) se encienden en azul si la skill equipada en ese hueco es activa y hay maná para lanzarla.

Un cartucho solo lleva **conector magnético, FlashMemory y LED**. No lleva CPU: la consola (`CPU0`) lo ejecuta todo.

`buttonSelect` (`LedButton14`) cambia de idioma y `buttonStart` (`LedButton15`) el volumen. `AudioChip0` lo usa `Sound.lua` (sin él, el juego va mudo y no falla). `Slider0` (`volumeSlider`) fija el volumen general de 0 a 100 (se guarda al soltarlo) y `Switch0` (`muteSwitch`) lo mutea: encendido suena, apagado silencio (`Sound:SetLevel`, `Sound:SetMuted`). Start sigue cambiando el volumen por pasos.

## Skills del proyecto (`.claude/skills/`)

| Skill | Para qué |
|---|---|
| `rg-luau` | API de Retro Gadgets, gotchas de Luau y del motor, y estructura de `update()` y eventos. |
| `rg-sprites` | Crear y editar sprites con `rgsprite.py`, el catálogo de cada sheet y la guía de estilo. |
| `rg-ui` | Pintar en cada pantalla: coordenadas, `Tprint`, números alineados, selectores, inventario, menús y prioridades de entrada. |
| `rg-dialogue` | Sistema de capítulos, eventos, diálogos y decisiones (`gameState`), el log y cómo añadir historia. |
| `rg-content` | Esquemas de BD (ítems, effectTags, recetas, enemigos, skills, estados) y fórmulas de combate y progresión. |

## Cartuchos

- **Común (consola):** `GameController.lua`, `Scripts/Core/*`, `Scripts/UI/*`, `Scripts/Data/BD.lua` (registro vacío) y las hojas de `Img/Fonts`, `Img/GUI`, `Img/Icons`, `Img/Effects` e `Img/Debug`.
- **De cada cartucho:** el manifiesto `CNMain.lua`, sus datos y capítulos, sus hojas y su título (`Img/Titles/CNTitle.png`).
- **Flujo** (`UpdateCartridge`, al principio de `update()`):
  - Sin cartucho: logo, "Insert a cartridge" en video1 y "No cartridge" en video3; el log y las skills en negro, y el juego parado.
  - Cartucho sin juego (`load = nil`): "No game on this cartridge".
  - Cartucho nuevo: `StartCartridge` (carga, migra la partida vieja, crea el jugador) y su título con "Press a key to continue". Después, el título de siempre (Continue / New game) o la partida nueva.
  - Al sacarlo, `Cartridge:Eject()` lo olvida: al volver a meterlo arranca de cero (su título y Continue / New game).
- **El código no puede leer `BD.items`, `BD.sheets`… al cargar el módulo**, solo dentro de funciones: hasta que hay cartucho, `BD` está vacío. Y nunca guardes `BD.x` en un `local` de módulo, porque `BD:Fill` lo cambia.
- **Cartucho nuevo:** crea `Scripts/Carts/CartN/CNMain.lua` (copia la forma de `C1Main.lua`), sus datos, capítulos y hojas, y pon `load` en su hueco de `Cartridge.slots`.

## Idiomas

- **Inglés y castellano.** El castellano va **sin tildes ni signos de apertura** (¡ ¿), pero **con ñ/Ñ**.
- **Los datos y capítulos se escriben en inglés.** El inglés es la clave de los diccionarios: `Lang.lua` (consola) y `CNLang.lua` (cartucho, en el manifiesto como `lang`; `Cartridge:Load` llama a `Lang:SetCart`). No hay campos `_es`.
- `Utils:Tprint` traduce todo lo que pinta con `Lang:T`. Así, los textos fijos (y las entradas fijas del log) se retraducen solos al cambiar de idioma.
- Mensajes con datos: `Lang:F("Inventory full: %s", Lang:T(nombre))`. El formato inglés también es clave. Los nombres se traducen antes de medir o centrar (`#Lang:T(x)`).
- Los mensajes que el código compara (`"Inventory full"`, reasons…) se quedan en inglés en origen.
- **Texto nuevo = entrada nueva** en el diccionario. Si no la tiene, sale en inglés. Respeta los anchos: log 28, opciones ≤20 y nombres de ítem y skill ≤15.
- **ñ/Ñ** son los bytes 1 y 2, en las celdas (1,0) y (2,0) de las 5 fuentes. `Lang:Glyphs` pasa el UTF-8 a esos bytes. Los diccionarios se convierten al cargarse, y Tprint convierte los literales sueltos.
- **Hojas GUI con texto pintado** (`guiInventory`, `guiSkillList`, `guiPlayerSheet` y `guiExtraStats`): la columna 0 está en inglés y la 1 en castellano, y se dibujan con `Lang.index`.
- **Selector:** pantalla LANGUAGE / IDIOMA en el primer arranque (si `FlashMemory0` no tiene `lang`). **Select** (`LedButton14`) cambia de idioma en cualquier momento, y también los ajustes de la consola. El idioma se guarda en `FlashMemory0` (`data.lang`).

## Bugs conocidos (a 2026-12-21)

No queda ninguno abierto. Revisión del 2026-12-21:

- Los textos del log que ocupaban más de 4 líneas (en inglés o en castellano) se han recortado, porque no se veían enteros.
- Se ha quitado una clave repetida del diccionario de la consola (`"%s gains %s!"`).
- Se han borrado los datos sin usar de `C1Data.lua` (`tier*_enemies`, `bosses`, `active_skills` y `passive_skills`).
- La Reed mask se llama en castellano "Careta de junco" (15 caracteres).
- Celdas libres de `C1Enemies.png` y `C1Enemies2.png`: ver `rg-sprites`. `rgsync` no cambia el tamaño de una hoja que ya existe, así que cuando una se llena se crea otra (`C1Enemies2.png`, `sheet = 2` en el enemigo).
- Límites aceptados:
  - Los nombres de ítem en inglés de más de 15 caracteres se parten en dos líneas en el inventario, y la tienda los corta a 14.
  - Los nombres de ataque de los enemigos en castellano de más de 15 caracteres solo salen en el log, que los parte.

## Sonido

- **`Scripts/Core/Sound.lua`** (común a la consola). Canal 0 del `AudioChip0` para la música y el resto para efectos.
- **Música:** `SelectMusic()` (GameController) elige la pista cada tick: título, `gameover`, combate (`boss` si el evento de combate lleva `boss = true`), tienda (`shop`) o la del lugar.
  - La del lugar se busca en `sound.music.places[lugar]`, luego en `backgrounds[fondo de la fase]` y luego en `default`. Todo está en el manifiesto del cartucho (`sound` en `C1Main.lua`).
  - Al cambiar de pista hay fundido. Las pistas de lugar siguen por donde iban; título, combate, jefe y game over empiezan de cero.
- **Efectos:** `Sound.sfx` (nombre lógico → sample y volumen).
  - `Sound:Play(n)` suena ya. Úsalo para los menús y la interfaz.
  - `Sound:Seq(n)` va a la cola, con 0,22 s entre efectos. Úsalo para el combate y los eventos, que resuelven varias cosas en el mismo tick.
  - `Sound:Jingle(n)` va a la cola y baja la música mientras suena (victoria, subida de nivel, descanso, fin de capítulo).
- Un evento puede llevar `sound = "nombre"`: el efecto suena al entrar en él.
- Las skills suenan por su efecto visual (`"skill_" .. vfx`).
- **Volumen:** Start pasa por 100, 70, 40 y 0. Se guarda en `FlashMemory0` (`data.volume`).
- **Los samples se suben con `rgsync audio`** (no con `push` ni `watch`, que no tocan el audio).
  1. `python -I tools/build_audio.py` los deja en `My Games/Retro/Import/VOLTEX Audio`. Calidad de consola portátil: mono y cuantizado a 8 bits. La música va a `MUSIC_RATE` con un paso bajo a 4,5 kHz; los efectos van a 11025 Hz, menos los de `SFX_HI`, que van a 16000 Hz porque a 11025 se ensucian. El volumen se normaliza, con un limitador para que no sature, y cada efecto se comprueba al generarlo (si sale mudo o con partes en silencio, para con error). Solo rehace lo que ha cambiado (`--force` lo rehace todo; `--only` y `--rate` sirven para pruebas).
  2. Guarda el gadget en el archivo en el juego.
  3. `tools\rgsync.cmd audio "<VOLTEX Audio>\C1Mus*.ogg" --folder Audio/Music` y `tools\rgsync.cmd audio "<VOLTEX Audio>\Sfx*.ogg" --folder Audio/Sfx`. Crean o reemplazan cada sample por su nombre (con backup y verificación), y no tocan los que no han cambiado.
  4. Saca el gadget en el juego.
  - Música en `Audio/Music` y efectos en `Audio/Sfx`. `status` resume el audio por carpeta (`--all`: uno por línea).
  - Dentro del gadget, el audio va sin comprimir (4 bytes por muestra): es casi todo el peso del gadget, y también el de cada backup.
  - Un sample que no está simplemente no suena.
- `Sound:Sample` los busca en la raíz del gadget o en `Audio/`, `Audio/Sfx/`, `Audio/Music/`, `Sound/`, `Sounds/` y `Music/`.
- **Para cambiar un sonido:** cambia la fuente en `build_audio.py` (mismo nombre de salida), vuelve a generarlo y reimpórtalo.
- **Música nueva:** añádela en `MUSIC` de `build_audio.py` y en `sound.music` del manifiesto.

## Mapa del mundo (tecla M)

- **M** lo abre fuera de combate y sin menús, en el mapa más profundo donde está el jugador. Mientras está abierto, el juego se para.
  - La cruceta salta al lugar visible más cercano en esa dirección.
  - **Z** entra en el mapa de un lugar visitado que tiene `zoom`.
  - **Z** sobre un lugar visitado sin `zoom` del capítulo actual **viaja** a él (viaje rápido), si el juego espera una decisión y el lugar donde estás tiene `hub`. Los `hubs = {lugar = evento}` del capítulo dicen a qué evento se entra. Así se puede volver atrás para las misiones secundarias. **Es la única forma de viajar**: las decisiones no tienen opción Travel (sus opciones propias son el camino a pie). La primera vez que llegas a la decisión de llegada de un lugar con vecinos visitados, el log da el consejo una vez por partida (flag `tip_travel`).
  - **X** vuelve al mapa de arriba o cierra.
  - **A** abre el **diario de misiones** (`quests` de cada capítulo, ver abajo); A o X vuelven al mapa. En el diario, **Z** lleva el cursor del mapa al lugar de la misión (`place` de su pista activa o de la misión; `WorldMap:Focus`).
  - **M** cierra.
- Estados de un lugar:
  - visitado: icono;
  - revelado (`reveal` en un evento): icono oscurecido;
  - unido por camino a uno visitado y no `secret`: "?";
  - si no, no sale.
- La niebla se despeja por zonas (`fogRows`) al visitar su lugar.
- Cada evento de un capítulo tiene su lugar (`places` del capítulo o `place` de la fase). Al continuar una partida, `Chapters:RestoreMap` marca los lugares ya recorridos.
- Un cartucho con mapa lo declara en su manifiesto (`map`, `sheets.maps` y `sheets.mapIcons`).

## Mecánicas de aventura (detalle en `rg-dialogue` y `rg-content`)

- **Diario de misiones** (`quests` del capítulo): sale de los flags, sin guardar nada aparte. Cada misión tiene `start`, `done`, pistas condicionales (`hints`, cada una con su `place` opcional) y, si se quiere, `place`, `fail` (flag que la da por perdida) y `failText`. Lo pinta `Utils:PrintQuests`: abiertas en blanco, hechas en verde (check) y fallidas en rojo (cruz). Una misión sale también si su flag `done` está puesto aunque nadie te la diera (objetivo cumplido antes de pedirla). Si cumples el objetivo antes, el NPC paga igual: las misiones de entregar objetos pasan, justo al darlas, por una rama (eventos 286-288) que entrega si ya los llevas, y en el capítulo 1 el alcalde paga la recompensa si Aldric ya descansa (flag `aldric_rest`, eventos 280-285; `bounty_paid` evita pagarla dos veces). Fallida = su flag `fail`, o su capítulo ya acabó sin completarla. La recompensa (items, oro y EXP del evento con `questDone` = su nombre, `Chapters:QuestReward`) sale en video2 mientras el diario está abierto (`Utils:PrintQuestReward`).
- **Exploración libre** (`Chapters.lua`, sección "Exploracion libre"):
  - Cada lugar con hub recuerda su última decisión (`gameState.resume[lugar]`, se guarda como `data.resume` y se vacía al cambiar de capítulo). Al volver desde el mapa se retoma ahí, salvo que sea una decisión "de llegada" (la que alcanza el hub sin pasar por otra decisión, `Chapters:LandingsOf`): entonces se entra por el hub, para que salten sus escenas pendientes (recompensas de misión, primeras visitas).
- **Explorar** (evento `explore`): opción repetible que da un combate o un hallazgo al azar, por pesos y con condiciones, y vuelve al hub.
- **Habilidades de jefe** (`abilities` del enemigo, en `Enemy.lua`): curarse, llamar refuerzos (sin recompensa), golpe cargado con aviso, buff y segunda fase.
- **Peligros de zona** (`hazards = {lugar = "cold" | "heat" | "dark" | "poison"}` del capítulo o `hazard` de la fase; definidos en `Chapters.HAZARDS`):
  - Frío, calor y gas quitan vida cada 3 eventos, sin llegar a matar. La oscuridad resta 3 a las tiradas.
  - Protege un ítem equipado con el tag exacto: WARM, COOL, LIGHT o FILTER.
  - El icono sale en la barra de estado (`statusIcons` fila 2).
- **Forja** (evento `forge`, costes en `BD.forge`): sube armas y armaduras (no accesorios) de +1 a +3. Cada nivel da +1 DMG o +1 DEF. Cada pieza se forja con su material (`BD.forge.items`: hierro, acero, cuero, lino o madera; si no sale, hierro), en 1, 2 y 3 unidades más 20, 40 y 60 de oro (`Chapters:ForgeCost`).
- **Recetas con herramienta** (`tool` de la receta: Mortar, Cooking pot, Anvil, Sewing kit o Jeweler's kit, ítems misc `subType = "tool"`): hay que llevarla en el inventario, no se gasta (`Player:hasTool`). El inventario tiene 30 huecos (`Player.MAX_SLOTS`).
- **Minijuegos** (evento `minigame`, logica en `Minigame.lua`, pintado en `MinigameUI.lua`): `Chapters:HandleMinigame` deja `gameState.minigame` y GameController (`HandleMinigame`, antes del mapa en `update()`) lo corre a pantalla completa hasta que acaba; entonces sigue a `nextEvent` (una decision, para que se guarde). No se guarda a medias. Las reglas estan siempre a la vista en video1 y los botones en video3.
  - **Pesca** (`game = "fishing"`, `spot`, `casts` lanzamientos por salida, 3 por defecto): Z lanza, pica sola y en la pelea **Z mantenido sube la caja verde** y soltarlo la deja caer. Con el pez dentro de la caja se llena la barra de captura; fuera se vacia. Llena = captura, vacia = se escapa. Cada sitio (`BD.fishing.spots`) tiene 3 especies con talla en cm (las grandes, mas rapidas) y basura. Sitios: el arroyo de Whisperwood (cap. 2, el chatarrero da una caña vieja), el pozo inundado de Ironhollow (cap. 3) los muelles de Saltmere (cap. 5; Hobb presta la caña la primera vez, flag `hobb_rod`) y el agujero en el hielo del Lago Espejo (cap. 9, `icehole`).
  - **Diario de pesca** (`FishLogUI.lua`): en el mapa, A abre el diario de misiones y otra A el de pesca; izquierda/derecha cambia de sitio. Guarda el record de cada especie (`gameState.fishLog`, `data.fish`).
  - **Veintiuna** (`game = "twentyone"`): cartas del 1 al 9; arriba pide carta, Z se planta; pasarse de 21 pierde y la banca pide hasta 17. Ganar paga x2, empate devuelve la apuesta. En el Copper Kettle (cap. 4), el Drowned Anchor (Nessa, cap. 5), el Last Lantern (cap. 6) y la cabaña de Hollin (cap. 7).
  - **Dardos** (`game = "darts"`): 3 dardos; la mira barre en horizontal (Z la fija) y luego en vertical (Z lanza). DEX la frena. Hay que superar la puntuacion del rival. Con el chatarrero (cap. 1), Maud (cap. 3), Pell (cap. 4), Tilda (cap. 6) y Wenna (cap. 7).
  - **Dados, Farkle** (`game = "dice"`): 5 dados (1 = 100, 5 = 50, trio = cara x100, tres 1 = 1000, escalera = 500). Tras cada tirada salen guardados los que puntuan, levantados y en amarillo; izquierda/derecha mueve el cursor y abajo guarda o suelta un dado (solo los que puntuan; lo guardado debe puntuar entero, `TavernGames:KeptPoints`). Arriba aparta lo guardado y tira el resto (con los 5 apartados, vuelven los 5), Z se planta con lo guardado; la banca suelta los 1 y 5 sueltos para tirar mas dados si no va a plantarse (`PatronKeep`); una tirada sin puntos pierde el turno. Gana el primero a 1000 (paga x2). En las tabernas de los cap. 1, 4, 5, 6 y 7.
  - **Banca de parroquianos** (`patron = true` en cartas, Veintiuna y dados): se sienta un cliente al azar con su propia bolsa; si se arruina, se va y entra otro. Sin `patron`, la banca es el oro del NPC.
  - **Ganzuas y cofres** (`game = "lockpick"` y `"loot"`, `Loot.lua`): `level + 2` pernos; Z con la ganzua dentro de la zona dorada fija el perno y fuera la rompe (gasta un Lockpick). DEX ensancha la zona. Al abrir pone `flag` y pasa al botin (`BD.loot`: oro, objetos fijos y tiradas por peso); lo que no cabe se pierde. Cofres en las galerias (cap. 1), Whisperwood (cap. 2), el pozo inundado (cap. 3), el gremio (cap. 4), las cuevas (cap. 5) los tumulos y la excavacion (cap. 6) y la brecha de Vosk y la torre de la muralla (cap. 7). Las ganzuas se compran o se forjan (receta con el Anvil).
  - **Tablon de recompensas** (`game = "bounty"`, `board`): Z acepta un encargo (cuenta las muertes desde entonces) y, cumplido, Z cobra oro y EXP. En Gearford (cap. 4), Saltmere (cap. 5), Gallows Cross (cap. 6), Ridge Road (cap. 7) y las Fumarolas (cap. 9, `north`).
  - **Artesania** (`game = "craft"`, `Craft.lua`): las recetas con Anvil, Mortar o Sewing kit abren un minijuego de 3 pasos (forja: Z con el martillo sobre la marca; alquimia: Z mantenido llena el frasco hasta la franja; costura: la flecha que sale en la cruceta). Perfecto (5-6) o bueno (3-4) dan premio: +1 unidad en pociones y comida, +1 en materiales solo con perfecto, y un nivel de forja gratis (hasta +3) en armas y armaduras con perfecto. Fallar fabrica igual; X se lo salta. DEX ensancha las marcas.
- **Engarzar gemas** (evento `socket`, `gold` por gema): un hueco por arma o armadura (no accesorios); otra gema rompe la que habia. Efecto en `BD.gems` (`Ruby = "2 STR"`...), por nombre de ítem en `player.gems` (`data.gems`); se suma a los tags del ítem (`Player:GemTag`). Un ítem engarzado lleva una estrellita de 5 px del color de su gema en la esquina superior derecha del icono (`Utils:DrawGemStar`, colores en `BD.gemColors`), en el inventario, la ficha y la venta. Dunstan (cap. 3), Corra (cap. 4), Brann (cap. 5), Hale (cap. 6) y Gage (cap. 7).
- **Pantalla de título** (`DrawTitleScreen`, GameController): el fondo del lugar donde se guardó la partida (`titleSave`, leído en `Init`; sin partida, el del evento inicial), oscurecido, con el logo del cartucho flotando y, si hay partida, "Partida guardada" y su capítulo y nivel.
- **Ficha: panel PROTEGE** (`Utils:DrawGearProtections`, donde antes estaba el hueco de técnicas de `guiPlayerSheet`): los 4 peligros de zona (`statusIcons` fila 2) encendidos si el equipo lleva su tag, y debajo hasta 4 estados que el equipo resiste o bloquea (`Player:StatusResist`).
- **Números sobre los fondos:** la vida de los enemigos, sus turnos de estado y los números flotantes van con borde negro de 1 px (`Utils:OutlinedText`), para leerse sobre cualquier fondo.
- **Textos largos en cajas fijas:** `Utils:PrintMarquee` desliza un nombre que no cabe (nombre del NPC y del ítem en la tienda, pieza en la ficha), y la descripción de la tienda (2 líneas de 14) va pasando de línea cada 2,5 s.
- **Grupos de ingredientes** (`BD.ingredientGroups`): un ingrediente como `"1 Any fish"` acepta cualquier objeto del grupo (todos los pescados) y gasta primero los más baratos (`Player:CountIngredient`, `Player:SpendIngredient`). El menú de recetas lo pinta con el icono del grupo (`icon`). Lo usan el guiso y el bocata de pescado.
- **Recetas con `yield`**: una receta puede dar varias unidades (`yield`, por ejemplo 3 ganzuas). `Player:hasRoomFor` comprueba que quepan.
  - **Cartas, Mayor o menor** (`game = "cards"`, `npc` = la banca, `bet`): sale una carta del 1 al 9; **arriba = la siguiente es mayor, abajo = menor**. La apuesta se paga al adivinar la primera vez; cada acierto dobla el bote (4 casillas, como mucho x16), un fallo lo pierde y un empate no cambia nada. Z (o X) se lleva el bote. La banca paga con el oro del NPC: si no cubre el siguiente bote, te llevas el que hay. En el Copper Kettle (Pell, 5 de oro, cap. 4, evento 200) el Drowned Anchor (Nessa, 10 de oro, cap. 5, evento 200) y el Last Lantern (un parroquiano, 12 de oro, cap. 6, evento 200) y la cabaña de Hollin (un parroquiano, 15 de oro, cap. 7, evento 200). En el cap. 1 tambien se juega.
- **Comerciantes con existencias** (`Trader:GetShop`, detalle en `rg-content`): el `stock` de cada NPC es un catálogo. Cada comerciante tiene **2 entradas `fixed`** (siempre a la venta) y del resto salen **4-6 al azar** por `weight`, todo con unidades limitadas (`qty`). Repone solo cada **10 minutos de juego** (`gameState.clock`, segundos con el juego en marcha) y recupera algo de oro; cambiar de capítulo (o volver a uno anterior), descansar o entrar y salir no repone. Se guarda como `data.shops` y `data.clock`.
- **Cofre de las posadas** (evento `stash`, `Stash.lua`): en cada posada, la opción "Your chest" abre un cofre privado con **el mismo contenido en todas** (como un almacén común). Usa la pantalla de la tienda con las pestañas CHEST / BAG: Z mueve una unidad, A la pila entera y X cierra. Caben 40 pilas de hasta 99. Lo equipado no se puede guardar (no está en el inventario); la forja y las gemas se conservan (van por nombre). Un objeto de misión guardado no cuenta para las opciones con `ifItem` hasta que lo sacas. Es de la partida: se guarda como `data.stash` y la muerte lo borra con el guardado.
- **Equipo inicial** (`kits` del manifiesto, `OpenNewGame` y `HandleKitScreen` en GameController): tras New game (y tras la muerte) se elige Easy (espada, gorro, camisa y sandalias de cuero, +10 de oro), Normal (cuchillo y camisa de cuero) o Hard (nada y -10 de oro); Easy y Normal llevan además una poción y un pan. Todos empiezan con 25 de oro de base, 4 puntos de stat, 2 de skill, todo a 5 y 50 PV (`C1Main:NewPlayer(Player, kit)`). X vuelve al título.
- **Ajustes de la consola** (GameController, sección AJUSTES): Z en la pantalla sin cartucho o "Settings" en el título del juego (que ahora sale siempre: Continue si hay partida, New game y Settings). Idioma, volumen general, volumen de la música (`Sound.musicLevel`) y animación de arranque (`data.intro`), en `FlashMemory0`. Cruceta: arriba/abajo la fila, izquierda/derecha el valor; X o Back cierran y guardan.
  - El nivel va por nombre de ítem en `player.forge` y se guarda como `data.forge`.
  - Se ve como "Sword +2" (`Utils:ItemLabel`).
- **Fondos animados:** cada fondo tiene 3 fotogramas de 128×64: los dos primeros en su `C1*BG.png` (las hojas son siempre de 256×64) y el tercero en la celda 0 de su `C1*BG2.png` (una pareja de hojas por fondo). En el manifiesto, cada fondo es una lista `{{hoja, col}, ...}` y `sheets.backgroundFrameTime` (0,25 s) da el ritmo; `DrawBackgroundSprite` (GameController) los pinta en `DrawBackground` y en la tarjeta de capítulo. Detalle en `rg-sprites`.
- **Arranque y capítulos:** al encender, `HandleIntro` (GameController) pinta la animación del logo VOLTEX RPG SYSTEM (~3,8 s, jingle `boot` = `SfxBoot.ogg`, generado por `tools/make_boot_jingle.py`) antes de cualquier otra pantalla. Al empezar un capítulo (partida nueva o tras `chapter_end`) sale su tarjeta de título (`StartChapterCard`); no se guarda nada.
- **Tarjeta de lugar:** cada vez que el jugador pasa a otro lugar (a pie o viajando con el mapa), `Chapters:ExecuteEvent` llama a `Chapters.onPlaceChange` y GameController (`StartPlaceCard`) pinta la misma tarjeta, más corta: la región (nombre del mapa) en dorado y el lugar, sobre su fondo. 3 s la primera visita y 1,8 s las demás; Z la corta. No sale al cargar (`gameState.lastPlace` vacío), en combate ni en un `chapter_end`. El evento corre al acabar la tarjeta.
- **Salida de capítulo a elección** (capítulos 1-8): el antiguo evento final (69 en el capítulo 1, 99 en el resto) es ahora una **decisión de partida** que pone el flag `leave_cN`: "Partir" lleva al `chapter_end` (evento 250) y "Aun no" vuelve a la posada (a la plaza en el capítulo 1), cuya opción de camino (`ifFlag = "leave_cN"`) sale más tarde. `closed = {lugar = flag}` del capítulo (`Chapters:IsClosed`) cierra el lugar del jefe final: sin viaje por mapa y sin las opciones que entran en él (salvo las que van a un `chapter_end`); en el capítulo 5 el bote y la cadena llevan `ifNotFlag = "leave_c5"`.
- **Caminos entre capítulos** (`chapter_end` con `travel = true`): cambia de capítulo sin "Fin del capitulo", jingle ni tarjeta de título, y entra en `startEvent` (sale la tarjeta de lugar). La linde de Whisperwood tiene "Volver a Cogwick" (capítulo 2 → plaza del capítulo 1, pone `leave_c1`) y la salida de Cogwick vuelve a la linde si ya la conoces (rama 251 por `map_woodedge`; si no, el fin del capítulo 1).
- `boss` de un evento de combate puede ser `true` (pista `boss`) o un id con pista propia en `sound.music.bosses`.
- En el capítulo 3 (Ironhollow, mapa `mines`): campamento con Maud (tienda) y Dunstan (forja hasta +3), galería de gas (FILTER), fundición a oscuras (LIGHT), jefe Grist y jefe Sir Harrow con tres finales.
- En el capítulo 4 (Gearford, mapa `city`, fondo `foundryBG`): peaje en el vado, posada de Pell (tienda, cama y misión del aprendiz), Corra en Forge Row (tienda, forja +2 o +3 con `corra_trust` y misión del carbón), misión del reloj (da la Winding key), esclusas con frío (WARM), escoriales con calor (COOL), tres entradas al gremio (carta del tinker, escalera trasera o el jefe Coyle) y el taller de Vell a oscuras (LIGHT) con la jefa Doliente de latón y tres salidas. Acaba en 250 (tras la decisión de partida 99) y lleva al capítulo 5.
- En el capítulo 5 (Saltmere, mapa `harbor`, fondo `harborBG`): posada de Nessa (tienda, cama y misión de su hermano Tam en las cuevas con frío), Brann en los muelles (tienda, forja +2 o +3 con `brann_trust`, que da su misión de los caparazones o `corra_trust`), el viejo Hobb (bote), Reloj de Mareas (placa de Marrow y Tide bell), salinas con calor, faro a oscuras (misión del aceite, revela el barco), tres formas de subir al Grey Gull (muelle de Krell con jefe, bote de Hobb o cadena del ancla) y el jefe capitán Marrow con tres finales. Acaba en 250 (tras la decisión de partida 99) y lleva al capítulo 6.
- En el capítulo 6 (Barrow Fields, mapa `barrow`, fondo `barrowBG`; interiores `lanternBG`, `chapelBG` y `barrowInBG` por `backgrounds` del capítulo): Gallows Cross (chatarrero y tablon), Thornby con Hale (tienda, forja +2 o +3 con `hale_trust`, que dan `brann_trust`, `corra_trust` o su misión del hierro de turbera, y engarce), la posada Last Lantern de Tilda (tienda, cama, misión de la ronda nocturna y juegos de taberna), la capilla de Marten (misión de las placas de bronce), los tumulos (explorar y cofre), la turbera con veneno (FILTER), la excavacion de los Desenrollados con el jefe Dask, el King's Barrow a oscuras (LIGHT) y la jefa Dame Isolde con tres finales. Acaba en 250 (tras la decisión de partida 99) y lleva al capítulo 7.
- En el capítulo 7 (Lionsgate Keep, mapa `keep`, fondo `keepBG`; interiores `hallBG`, y la cabaña, los barracones, la armería y la cisterna reutilizan interiores viejos): Ridge Road (chatarrero y tablon), la cabaña de Hollin con Wenna (tienda, cama, misión de su hijo Tobin y juegos de taberna), la armería de Gage (tienda, forja +2 o +3 con `gage_trust`, que dan `hale_trust`, `brann_trust`, `corra_trust` o su misión de la forja fría, y engarce), los barracones de Brannoc (misión de las tres pruebas), las murallas con frío (WARM), la cisterna a oscuras (LIGHT), el jefe Vosk en la brecha (cofre), el gran salón y el León de Bronce en la puerta norte (paz o combate). Cinco misiones. Acaba en 250 (tras la decisión de partida 99) y lleva al capítulo 8.
- En el capítulo 8 (The Clockspire, mapa `spire`, fondo `spireBG`; interiores `gearsBG` en los engranajes y el campanario, y la posada, el taller y el archivo reutilizan interiores viejos): Frost Road (chatarrero, explorar), Tickhollow con la posada de Mirren (tienda, cama, misión de los peregrinos, tablon y juegos de taberna), el taller de Oswin (tienda, forja +2 o +3 con `oswin_trust` o una confianza anterior, misión de las piezas y engarce), el puente del pendulo con frío (WARM), la puerta de la torre (con la Lion key), los engranajes con calor (COOL) y el jefe Iron Governor, el archivo de Quill (misión de la caja de musica), el campanario a oscuras (LIGHT) y la esfera con la jefa capitana Sorrel. Cinco misiones; hay que dar cuerda a tres reguladores. Acaba en 250 (tras la decisión de partida 99) y lleva al capítulo 9.
- En el capítulo 9 (The Shattered North, mapa `north`, fondo `northBG`; interiores `caveBG` en las cuevas, `lanternBG` en las fumarolas y `heartBG` dentro del Monte Ceniza, por `backgrounds` del capítulo): el Paso de Frostfang con Hesk (tienda, cama, misión de los lobos) con frío (WARM), las Cuevas de Escarcha a oscuras (LIGHT, jefe y cofre), el Lago Espejo con frío (misión de la Orden y pesca en el hielo), las Fumarolas con los baños de Yrsa (tienda, cama, tablon y juegos de taberna) y la forja de Brask (tienda, forja +2 o +3 con su misión del martillo, engarce), la Forja de Obsidiana con calor (COOL, jefe y cofre) y los Campos de Brasa con gas (FILTER). Dos caminos al Monte Ceniza, que es secreto y no tiene peligro (para que el epilogo no quite vida). Cinco misiones. Es el **último capítulo**:
  - **Tres finales** (eventos `chapter_end` con `ending = "titulo"` y `endingKind = "bad" | "normal" | "good"`): `Chapters:HandleChapterEnd` deja `gameState.ending` y GameController pinta `EndingUI` en vez de pasar de capítulo. El final bueno depende de flags de capítulos anteriores (ver `C1Chapters.CHAPTER_9`, la cabecera lo explica). El epilogo va sin decisiones, para que no se guarde a medias.
  - **Opciones por cuenta de flags**: una opción o un `branch` puede llevar `ifFlags = {...}` y `atLeast = N` (cumple si hay al menos N de esos flags puestos; `Chapters:CheckCondition`).
  - **Fondo por evento**: `background = "clave"` en un evento manda sobre el de la fase y el del lugar (`GetBackground`).
- **Botas** (`subType = "feet"`): Leather sandals, Leather, Iron, Steel y Ridge boots, más Fur boots (WARM, Maud), Sealskin boots (AGI, Brann), Brass sabatons (Corra) y Warden sabatons (Gage).
- **Sets de armadura** (`set` en el ítem, tabla `BD.sets`; `Player:RefreshSets` al equipar o quitar): cada set tiene casco, pechera y botas, y llevar 2 o 3 piezas suma las tags de ese nivel (`setBonusTags`, que también cuentan para `HasTag`). Al completar un nivel lo dice el log; la ficha del ítem muestra "Set forrado 2/3". Sets: forrado (Maud), de foca (Brann), de latón (Corra), guardián (Gage) y ceniza (Brask; la pechera sale del cofre de la forja).
- **Resistencias** (`Player:StatusResist`, llamada desde `CombatSystem:ApplyStatus`): cada tag `"RESIST x"` del equipo o del set divide a la mitad la probabilidad del estado x, y `"IMMUNE x"` lo bloquea. Vale para todos los estados negativos (freeze, poison, burn, bleeding, paralyze y confusion). El log dice "Tu equipo resiste...".
- **Armas elementales** (tag `"N% estado"` en el arma, `CombatSystem:WeaponOnHit`): cada ataque básico pinta el tajo de su elemento sobre el enemigo y tiene un N% de causarle el estado, con su explosión y su sonido (`WEAPON_ELEMENTS`: turnos, efecto de golpe y de estallido). Con dos armas, cada una tira por separado. Viper knife (veneno, Briar), Ember sword (quemadura, Corra), Barbed spear (sangrado, Brann), Hex rod (confusión, Hale), Spark mace (parálisis, Gage) Rime axe (hielo, Oswin en el capítulo 8) y Ashbrand (quemadura, recompensa de misión en el capítulo 9).
- En el capítulo 2: el diario tiene las 3 misiones, se puede explorar en la linde, el claro y la ciénaga, la ciénaga tiene gas (Briar vende la Reed mask) y Odo forja hasta +2 en la cabaña cuando lo rescatas. Todo funciona con guardados viejos, sin subir `SAVE_VERSION`.

## Modo de prueba (`DEBUG`)

`local DEBUG = true` en `GameController.lua`: `Testing()` (que llama a `C1Main:Testing`) añade al jugador inicial equipo e ítems de prueba, 6482 de EXP (nivel 15), 60 de maná máximo y 80 puntos de skill (lo que cuestan las 25 skills). La partida nueva empieza siempre en el capítulo 0 (ya no hay `testChapter`). La consola ya no tiene keypads de prueba. Con `false` (el valor publicado) se juega como una partida normal.

**Guardado:** la partida se guarda en la FlashMemory **del cartucho** (`FlashMemory3` en el 1) al llegar a cada decisión. Hay **3 ranuras** (`SAVE_SLOTS`, `saveSlot`): la memoria guarda `{last = n, slots = {s1, s2, s3}}` (`ReadSaveContainer`); un guardado viejo (una sola partida arriba) se lee como ranura 1. En el título, Continue carga la última ranura jugada (o la primera con partida), Load game y New game abren la pantalla de ranuras (fondo de la ranura elegida, arriba/abajo, Z elige, X vuelve; una ranura ocupada pide confirmar antes de sustituirla, y la partida vieja sigue hasta el primer guardado de la nueva). Las 3 partidas comparten la memoria del cartucho: si no caben, el log dice "Save failed". Si falla (memoria llena), el log dice "Save failed: cartridge memory full?". La primera vez, si el cartucho está vacío, se copia la partida vieja de `FlashMemory0`. También se guardan el oro y el escaparate de los comerciantes (`npcGold`, `shops`, `clock`) y los flags de historia (`flags`). Si al arrancar hay partida guardada, sale una pantalla de título (Continue / New game). Para empezar de cero, elige New game.

**Muerte permanente:** morir (en combate o por hambre o veneno) es el fin de la partida. `SealDeath` (GameController) borra la ranura en juego (`ClearSaveSlot`) en el mismo tick en que sale el game over; las otras ranuras no se tocan. No hay Continue ni reintento: Z solo empieza una partida nueva. `MigrateLegacySave` no copia la partida vieja de `FlashMemory0` si la memoria del cartucho ya tiene algo escrito, para no resucitarla. Al empezar una partida sale un aviso en el log. Limite aceptado: el guardado solo se hace en las decisiones, asi que si sacas el cartucho en mitad de un combate y continuas, vuelves a la ultima decision (la trampa clasica de guardar y cargar). No se castiga.
