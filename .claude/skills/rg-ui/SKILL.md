---
name: rg-ui
description: How to draw data correctly on every screen of this Retro Gadgets RPG - exact pixel coordinates per screen (main 128x64, log, options, skills), Tprint text metrics and right-aligned numbers, selector sprites and offsets, inventory grid/filter/sort logic, player sheet, sub-stats, recipes, skill tree, combat HUD, status bar, option menus, menu flags and input priority (ButtonDown same-tick pitfalls). Use when adding or changing any screen, menu, selector or HUD element.
---

# UI: pantallas, coordenadas, selectores y menús

Todo el pintado vive en `Scripts/UI/Utils.lua`; el estado y la entrada, en `GameController.lua`. Antes de pintar algo nuevo, **mira el fondo de la pantalla** con `python -I tools/rgsprite.py preview Img/GUI/<gui>.png -o $TEMP/x.png --scale 6` y léelo con Read, para cuadrar los píxeles con las etiquetas que ya están dibujadas.

## 1. Texto: `Utils:Tprint(chip, pos, font, iconSheet, ix, iy, txt, tint, maxWidth=28)`
- **Métrica**: 4 px por carácter y **7 px por línea**. Con 28 caracteres se llena el ancho de 128 px (28×4 = 112, más el margen).
- **Icono opcional**: si `iconSheet` no es nil, pinta la celda (ix,iy) en `pos` y desplaza el texto **+12 px** en x.
- **Salto de línea**: parte por palabras al llegar a `maxWidth` caracteres y respeta los `\n` explícitos. Cuidado: `\n\n` no deja una línea vacía, porque `gmatch("[^\n]+")` descarta los párrafos vacíos.
- **Ancho de columna**: `maxWidth = floor(anchoDisponiblePx / 4)`. Ejemplo: la descripción de una skill en x=66 tiene 62 px, así que maxWidth es 15.
- **Fuentes**:

  | Fuente | Color | Uso |
  |---|---|---|
  | `gameFont` | blanco | texto normal |
  | `gameFontAlter1` | amarillo | números y datos |
  | `gameFontAlter1Shadow` | amarillo con sombra | cantidades sobre sprites |
  | `gameFontAlter2` | rojo | daño |
  | `gameFontAlter3` | verde | curación |

  Todas deben estar declaradas en el archivo donde se usan. Utils, por ejemplo, **no** declara `gameFontAlter2` ni `gameFontAlter3`: añádelas arriba si las vas a usar.
- **Solo ASCII**: sin tildes ni `ñ` (no hay glifos). Los textos del juego van en inglés.

### Números alineados a la derecha
El patrón general es `x = bordeDerecho - #str * 4`, como en `printAdjustedNumber` de `PrintPlayerConstants`. Variantes que ya existen:
- `PrintSubStats` usa `x - (#s - 1) * 4`: el borde es la x del **último** dígito.
- `PrintPlayerSheet` usa escalones (`<10`, `<100`, …).

Al crear uno nuevo, usa siempre la fórmula general y documenta en un comentario cuál es el borde.

### Idiomas en pantalla

- Tprint traduce con `Lang:T` y pasa ñ/Ñ a glifos. Mide y centra con el texto **ya traducido** (`#Lang:T(x)`).
- Las hojas GUI con texto se dibujan en la columna `Lang.index`.
- Ver la sección Idiomas de CLAUDE.md.

## 2. Mapa de pantallas

### video1 (`VideoChip0`, 128×64): pantalla principal
Prioridad de render en `update()`: el fondo solo se pinta si no hay menú de pantalla completa (`IsFullScreenMenuOpen()`: inventarios, ficha, sub-stats, recetas, skill tree y tienda). Después van el combate, los efectos de skill (`Utils:DrawVfx`, con la misma condición que el fondo), `PrintPlayerConstants` (oculto con el skill tree) y, encima, **un solo** menú según los flags: recetas > inventario filtrado > inventario > sub-stats > ficha.

**HUD siempre visible (`guiPlayerConstants`, celda 0,0)**
- Números en `gameFontAlter1`, a y=56, alineados a la derecha en x=12 (HP), x=38 (MP), x=90 (hambre) y x=116 (sueño).
- Barra de estados en y=2:
  - Buffs en x = 5, 14, 23, 32, 41, 50.
  - Debuffs en x = 70, 79, 88, 97, 106, 115.
  - Los inactivos se tiñen de gris. Los turnos van en `gameFontAlter1` en (+5,+4); con 999 el estado es permanente y no se pinta el número.
  - **Peligro de zona** en el hueco del medio, (60,2): `statusIcons` fila 2 (0 frio, 1 calor, 2 oscuridad, 3 gas), en blanco si hace daño y en `Color(60,60,60)` si el equipo protege. Lo pasa GameController: `PrintPlayerConstants(player, {icon, protected})` con `Chapters:GetHazard`, o nil fuera de un peligro.
- **Nombres de ítem con forja**: usa `Utils:ItemLabel(player, nombre)` ("Sword +2", ya traducido) y `Utils:ItemEffects(player, data)` (los effectTags con el bonus de forja al final) en el inventario, la ficha y la tienda.

**Inventario (`guiInventory`)**
- **Rejilla**: 5 columnas por 4 filas visibles, en celdas de 13 px. El ítem va en `(2 + col*13, 2 + fila*13)`.
- **Cantidad**: en `gameFontAlter1`, en pos + (6,4) si es menor que 10, o en pos + (2,4).
- **Selector**: `guiSelectors`, celda (frame, 0), en `((x-1)*13, (y-1)*13)`. El frame 0 es el cursor y el 1 el ítem confirmado. Los índices `selectedItemIndex` son `vec2` **desde 1**, de columna y fila.
- **Detalle del ítem activo** en `gameFontAlter1`: nombre en (68,8), descripción en (68,24) (son las effectTags unidas por ", ", o la description si no hay tags) y precio en (68,40). Ojo: la descripción no lleva `maxWidth`, así que el texto largo se sale por la derecha. Usa `maxWidth = 15`.
- **Orden de los ítems**: por `spr[2]*32 + spr[1]` (32 = ancho del sheet en celdas).
  - Está en **tres** sitios que deben coincidir: `Utils:PrintInventory`, `GetConfirmedItem` y `buildFilteredItemsList`. Si no, el ítem pintado y el seleccionado dejan de coincidir.
- **Filtros**: `PrintInventory(player, type, subType, sel, conf, isFiltered, equipSlot)`. Con `equipSlot` y algo equipado, pone el pseudo-ítem "UNEQUIP" primero (icono `guiIcons` 6,0, desplazado +1,+1).
- **Límites**: 30 slots (`Player.MAX_SLOTS`) y 99 por pila, en 6 filas. Se ven 4 filas: `scroll = max(0, selectedIndex.y - 4)`, y las filas y selectores se pintan en `(fila - 1 - scroll)*13`. Unas flechas en la franja inferior (triángulos en x 26–38, y 56–58) avisan de que hay más filas.

**Ficha del jugador (`guiPlayerSheet`)**
- **Slots de equipo**:

  | Slot | Posición |
  |---|---|
  | `lHand` | (2,2) |
  | `head` | (15,2) |
  | `rHand` | (28,2) |
  | `accesory1` | (2,15) |
  | `body` | (15,15) |
  | `accesory2` | (2,28) |
  | `feet` | (15,28) |

  Si el slot está vacío se pinta el icono `guiIcons` (n,1). Ojo: el nombre se escribe `accesory`, con una sola s.
- **Selector de slot**: `guiSelectors` (frame, **1**) en pos - (2,2).
- **Selector de stat**: `guiSelectors` (0, **2**) en pos - (1,0).
- **Posiciones de los stats**: `strength` (96,0), `agility` (96,8), `dexterity` (96,16), `intelligence` (96,24), `vitality` (96,32). Si quedan puntos, se pinta el "+" (`guiIcons` 5,0) en pos + (0,1).
- **Valores de los stats**: borde en x=84, en y = 1, 9, 17, 25, 33.
- **Nivel, puntos y oro**: en x=115, y = 1, 9, 16.
- **Experiencia**: EXP en (94 - len*4, 44) y la EXP necesaria en (99,44).
- **Info del slot**: nombre en `gameFont` en (1,39) y efectos en `gameFontAlter1` en (1,45).
- **Sub-stats**: el selector de la barra es `guiOptionSelector` en (105,33).

**Sub-stats (`guiExtraStats`)**
- La columna izquierda tiene el último dígito en x=50; la derecha, en x=115. Filas en y = 2, 10, 18, 26, 34, 42.
- Izquierda: attack, mAttack, defense, mDefense, speed, dodge.
- Derecha: hit, crit, healthRegen, manaRegen, hungerDecay, sleepDecay.

**Recetas (sin fondo; usa `Clear`)**
- Cada fila mide 15 px y se ven 3. Empiezan en y=2 - scroll. Selector `logIcons` 4 o 5 en (1,y).
- Plantilla `"    ="` (1 ingrediente), `"    +     ="` (2) o con 3 ingredientes, en x=11. Los ingredientes avanzan 24 px.
- Disponibilidad: `guiIcons` (0 o 1, 2) en (+4,+6), y la cantidad en `gameFontAlter1Shadow` si es mayor que 1.
- El resultado se obtiene quitando `" Recipe"` del nombre de la receta.

**Skill tree (`guiSkillList`; tapa el HUD)**
- **Icono**: `(3 + col*12, 3 + fila*12)`. **Cursor y marco**: `(1 + col*12, 1 + fila*12)`. Filas visibles 0–4, con `gridRow - scroll`.
- **Columnas**: `treeColumn` 0 físico, 1 rogue, 2 mágico, 3 control y 4 supervivencia. `PrintSkillTree` pinta todas las de `BD.skills`.
- **Estado del icono**: aprendida → marco `guiSelectors` en la fila 3, con la columna de `TREE_SELECTOR_COL` (1 naranja físico, 2 morado rogue, 3 azul mágico, 4 rosa control, 5 verde supervivencia). No aprendible → tinte `color.gray`. Cursor → (0,3).
- **Info**: nombre en (66,8) en `gameFontAlter1`. Puntos de skill en (114 o 110, 0). Maná en (114 o 110, 16), solo en activas. Descripción en (66,24) en `gameFont` con maxWidth=15.
- **Confirmación**: `guiExtraWindow` (0,1) en (16,16), con el texto en (40,22) y los botones Z y X (`guiButtons` 4 y 5) en (44,34) y (72,34).

**Combate (encima del fondo; `Utils:PrintCombatScreen(player, enemies, frame, targetIndex, enemySpr)`)**
- Hasta 3 enemigos, cada uno en `x = floor(56 + (i - (n+1)/2) * 40)` (n=1: 56; n=2: 36 y 76; n=3: 16, 56 y 96). Los muertos no se pintan.
- Sprite de 16×16 en (x,`Utils.ENEMY_Y` = 33, con los pies en el suelo del fondo; el NPC de `PrintNpcScene` va en (56,33)): columna = `enemyAnimFrame` (0/1), fila = `enemy.spriteRow`, tinte = `enemy.tint`. Con `hitTimer > 0`, tinte rojo y temblor de 1 px.
- Corazón (`guiIcons` 0,0) en (x-4,24) y HP en `gameFont` en (x+4,24).
- Estados del enemigo encima de la vida, en una fila desde (x-4,16), cada 10 px, buffs y luego debuffs en orden alfabético (`DrawEnemyStatusRow`). Como mucho 3 con varios enemigos y 6 con uno.
- **Objetivo**: dos flechas amarillas (`249,194,43`) de 4×8 px, `> sprite <`, a 2 px del sprite (x-6..x-3 y x+18..x+21, y 37–44), parpadeando sobre `targetIndex` mientras se elige.
- ⚠ **La barra de estados del HUD tapa y=0..12** (`guiPlayerConstants` es opaco ahí y se pinta después del combate). Nada del combate puede ir por encima de y=13. El número flotante de daño sube de y=41 a y=33.
- Número flotante (`enemy.popup`): daño en `gameFontAlter2`, curación en `gameFontAlter3` con "+", sube de y=41 a y=33 en 0,9 s.
- Borde rojo (`DrawRect` 0,0–127,63) en video1 mientras `player.hitTimer > 0`.
- **Efectos de skill** (`Utils:SpawnSkillVfx` / `UpdateVfx` / `DrawVfx` / `ClearVfx`; hoja `vfxSprites`, 16×16):
  - **Sobre el enemigo**: en la misma posición que su sprite, `(EnemySlotX(i, n), 14)`, uno por cada objetivo golpeado. 4 frames de 0,08 s (0,32 s en total) y desaparece.
  - **Propios** (skills `target = "self"`): franja de 8 copias a lo ancho, en `(k*16, 37)` con k = 0..7, desfasadas 3 frames entre sí; el dibujo ocupa más o menos y 41..52, justo encima de los números del HUD (y=56). Bucle de frames de 0,1 s durante 1,2 s.
  - **Etiqueta propia**, centrada en x=64: `+N` (vida curada) en `gameFontAlter3` en y=45 y, si la skill da un buff, su icono de `statusIcons` en y=44 y su nombre en `gameFontAlter1` en (+10, 45), separados 4 px del `+N`.
  - `UpdateVfx(cpu.DeltaTime)` corre cada tick al principio de `update()`, aunque haya menús. `ClearVfx` se llama en `ResetState` (partida nueva y cargar).
- Los temporizadores los descuentan `UpdateCombatAnimation` y `UpdatePlayerHitTimer` con `cpu.DeltaTime`.

**NPC en escena (`Utils:PrintNpcScene`; encima del fondo, debajo del HUD)**
- `guiTrader` celda (1,0) en (0,0): placa del nombre (30,32)-(97,42), placa de tu oro (1,41)-(42,51) con moneda en (15,42) y placa del oro del NPC (46,41)-(81,51) con moneda en (48,42).
- Sprite (`BD.sheets.npcs`, celda `spriteCol + frame`, `spriteRow`) en (56,14). Nombre en `gameFontAlter1` centrado en x=64 (`64 - len*2`, y=35). Oro del NPC en (57,44); "You" en (3,44) y tu oro en (24,44).

**Tienda (`Utils:PrintTraderScreen`; `guiTrader` celda (0,0), tapa el HUD)**
- **Pestañas**: BUY (0,0)-(32,12) y SELL (33,0)-(65,12). La activa se rellena con `Color(62,53,70)` y su texto va en amarillo; la otra en `gameFont` teñida de gris. Con el cursor en las pestañas, la activa parpadea con marco amarillo.
- **Rejilla** 5×3 de celdas de 13 px: ítem en `(2+col*13, 14+fila*13)`, selector `guiSelectors` (0,0) en `(col*13, 12+fila*13)`. Gris si quien paga no llega. En SELL, la cantidad que tienes en `gameFontAlter1Shadow`; en BUY, las unidades que quedan (`entry.left`, las fijas no llevan número). Agotado (`left == 0`): sprite en `Color(60,60,60)` con aspa roja `Color(232,59,59)` de (1,1) a (7,7).
- **Panel derecho**: retrato en (70,8), nombre en (89,8), oro del NPC en (97,17). Ítem en (70,29) (14 caracteres) y descripción en (70,36), 2 líneas de 14. Precio en (78,54), en rojo si no se puede pagar (o "Sold out" en rojo si está agotado), y "xN" (los que tienes) con borde en x=126.
- **Pie**: "You" (3,55), tu oro (25,55), +N verde / -N rojo durante 1,2 s en (43,55), y flechas de scroll en x 60–64.
- **video3** (`Utils:PrintTraderHint`): Z (2,1) "Buy"/"Sell" en (16,4), X (2,15) "Leave" en (16,18), "Up: tabs" en (2,29).

**Cofre de las posadas (`Utils:PrintStashScreen`; la misma pantalla de la tienda con `gameState.trader.stash = true`)**
- Tapa en negro las tres monedas del fondo: (89,17)-(94,22), (70,54)-(75,59) y (17,55)-(22,60).
- Pestañas CHEST / BAG en los huecos de BUY / SELL; rejilla igual, con las unidades de cada pila y la estrellita de gema.
- Panel: cofre azul pintado con `FillRect` en x 70..85, y 9..22 (un brillo parpadea con `NpcFrame`), "Chest" en (89,8) y las pilas usadas "N/40" en (89,17) (rojo si está lleno). Ítem y descripción como en la tienda (`PrintPanelItem`, común a las dos). Abajo, mini cofre (6x6) en (70,54) con las unidades del cofre en (78,54) y mini bolsa con las de la bolsa, con borde en x=127.
- **Pie**: `"Bag %s/%s"` en (3,55) (rojo si está llena) y +N verde (sacado) / -N rojo (guardado) en (48,55).
- **video3** (`Utils:PrintStashHint`): Z "Take"/"Store", X "Close", A (64,15) "All" en (78,18) y "Up: tabs".

**Minijuegos (`Scripts/UI/MinigameUI.lua`; tapan el HUD, el fondo y el NPC)**
- **Pesca**, fondo `#2e222f`: reglas a la izquierda (x=2, 13 caracteres: "FISHING", "Hold Z:" / "box goes up", "Let go:" / "box falls", "Fish in box" / "fills bar"). Barra de agua de 16x56 en (58,4) con marco de madera; caja verde de 18 px (clara con el pez dentro); pez = sprite de Fish en (62, 4+fishY). Barra de captura de 6x56 en (78,4), de abajo arriba (rojo, amarillo, verde). Estado a la derecha (x=88, 10 caracteres) y "Casts: N" en y=55.
- **Cartas**, tapete `#165a4c` con borde `#239063`: titulo centrado en y=2; cartas de 22x30 en (26,11) y (80,11) (cifra de 3x5 a x3 en +7,+8 y pequeña en las esquinas; dorso rojo con damero y marco amarillo); "?" o flecha en x=63; mensaje centrado en y=45 (verde, rojo o blanco); pie en y=55: "Pot N", 4 casillas de aciertos desde x=52 y "Gold N" con borde en x=125.
- **video3**: filas como la tienda (boton 12x12 de `guiButtons` en (2,1) y (2,15), texto en +14,+3; 6 = flechas arriba/abajo) y una linea amarilla en y=29.

### video2 (`VideoChip1`): log
- 32 px de alto. Las entradas se pintan de abajo arriba con `Utils:PrintLogEntries`; el scroll se controla con `buttonLogUp` y `buttonLogDown` (mantenidos, 1 px por tick).
- **Entrada**: `Utils:AddLogEntry(log, logIcons, iconX, 0, texto)`. Los iconos son: 0 combate o aviso, 1 info o diálogo, 3 pregunta o capítulo.
- **Altura de cada entrada**: `Utils:GetLogEntryHeight` usa `Utils:WrapText` (el mismo partido que `Tprint`, 28 caracteres) a 7 px por línea, con un mínimo de 8 px si lleva icono.

### video3 (`VideoChip2`): opciones, decisiones y menú de combate
- **No se pinta encima de un menú**: el menú de combate, las decisiones y el aviso de continuar solo se repintan si `IsAnyMenuOpen()` es false.
- **Elegir objetivo** (`Utils:PrintTargetSelection`): "Choose target" en y=2, "< nombre >" en y=10, corazón y HP en y=18, "Z: OK  X: Back" en y=26.
- **Aviso de continuar** (`Utils:PrintContinueHint`): botón Z (`guiButtons` 4,0) parpadeando en (2,1) y "Continue" en (16,4).
- `Utils:ShowOptions(chip, options, sel)` y `Utils:PrintDecisionOptions(options, sel)` son la misma lista: en `(2, 2 + (i-1)*8)`, icono `logIcons` 5 si está seleccionada o 4 si no, y texto +12 px.
- **Scroll**: se ven `floor((chip.Height - 2) / 8)` filas. Si hay más, la lista se desplaza con la selección y unas flechas amarillas en `chip.Width - 7` (arriba y abajo) avisan de que hay más.
- **Menú de combate** (`BuildCombatOptions`): Attack, las skills activas equipadas, Defend, Use Item y, si el evento tiene `onFlee`, "Flee (N%)".
- **Tamaño del chip**: no está documentado en el código. Compruébalo con `video3.Width` y `video3.Height` antes de diseñar.
- Cada opción es `{text = "...", action = "..."}` o `{text, nextEvent}` en las decisiones. Con `suffix` (texto sin traducir), se pinta `Lang:T(text)..suffix`: lo usa la forja para el "+2".

### video4 (`VideoChip3`): skills equipadas
- Iconos en (4,4) y (30,4). Cursor del modo equipar: `guiSelectors` (0,3) en (2,2) o (28,2).
- Se ve a través de ScreenButton0/1: pantallas de 16×16 en x 0 y 26 (el cursor de 14×14 en 2 y 28 llega justo al borde).
- Maná de las activas (`DrawSkillCost`): cifras de 3x5 (`MgDraw.DrawDigit` con `chip = video4`) alineadas a la derecha del botón (x+15) en y=11, sobre una caja negra desde y=10; azul `#4d9be6` si hay maná y rojo `#e83b3b` si no. No sale en el modo equipar.
- En el menú de combate (video3), cada skill lleva `cost` y `costOk` (`BuildCombatOptions`) y `ShowOptions` pinta "N MP" a la derecha (amarillo, o rojo si no alcanza), sin pisar el nombre.

### Pantallas de la consola (GameController, sección CARTUCHOS)
- **Sin cartucho** (`DrawCartMessage`): video1 en negro con marco gris oscuro `DrawRect((1,1),(126,62))`, el logo `ConsoleSticker` (102×12, celda 0,0) en (13,8), el aviso fijo en amarillo centrado en y=30 (`64 - len*2`) y la pista gris parpadeando en y=42. En video3, dos líneas amarillas en (2,4) y (2,12). video2 y video4, en negro. Textos: "Insert a cartridge" / "into any slot" / "No" "cartridge", o "No game on this cartridge" / "Try another one" / "Empty" "cartridge".
- **Título del cartucho** (`HandleCartTitle`): `BD.sheets.title` (70×28, celda 0,0) en (29,18) de video1, y "Press a key" / "to continue" parpadeando en (2,4) y (2,12) de video3. Una tecla nueva (Z, X, A, S, D o cruceta) sigue a `Init()`.

### Mapa del mundo (`Utils:PrintMap` y `PrintMapHint`)
- **video1**, por capas:
  1. el arte (`BD.sheets.maps[map.sheet]`, celda `map.col`, 0) en (0,0);
  2. la niebla, en celdas de 8×8;
  3. los caminos punteados cada 2 px con el color `map.path`, sin los 5–6 px de cada extremo y solo entre nodos visibles;
  4. los iconos 8×8 en (x-4, y-4), con tinte `Color(120,120,120)` si están revelados;
  5. el marcador del jugador en (x-4, y-13) con bote;
  6. las esquinas amarillas del cursor (x-6..x+5);
  7. los rótulos sobre fondo negro: el nombre del mapa en (1,58) y el del lugar apuntado debajo del icono (encima si y ≥ 46), o "???" si es un "?".
- **video3**: Z "Enter" en (2,1)/(16,4), solo si el lugar tiene zoom y está visitado; X "Back"/"Close" en (2,15)/(16,18); y el estado en (2,29): "You are here", "Visited", "Not visited" o "Unexplored".
- **Diario** (A con el mapa abierto; `isJournalOpen`, `journalIndex`, `journalScroll`):
  - **video1** (`Utils:PrintQuests(quests, index, scroll)`): titulo "Quests" centrado en amarillo en y=1; `Utils.QUEST_ROWS` (4) filas desde y=10, cada 8 px, con el marcador `logIcons` 5/4 en x=1 y el nombre en x=11 (26 caracteres; blanco si esta abierta, verde (`gameFontAlter3`) con el check `guiIcons` (0,2) en x=119 si esta hecha, rojo (`gameFontAlter2`) con la cruz (1,2) si ha fallado; la pista de las cerradas, en gris); flechas de scroll; una linea en y=43 y la pista de la seleccionada en 2 lineas de 31 caracteres (y=46 y 53). Sin misiones: "No quests yet.".
  - **video3** (`Utils:PrintQuestsHint(quest, open, done)`): Z "See on map" en la fila 1 (solo si la mision tiene `place`), X "Back" en (2,15), A "Map" en (64,15) y "Open: N  Done: N" en (2,29).
  - **video2** (`Utils:PrintQuestReward(quest)`, en lugar del log): rotulo en (1,1) ("Reward:" amarillo, "Received:" verde o "Lost:" rojo), EXP y moneda con el oro alineados a la derecha en y=1, y hasta 3 items (icono 8x8 en x=1 y nombre en x=11, "x2" si se repite) en y=8, 16 y 24.
  - **Ajustes de la consola** (GameController `HandleSettingsScreen`): marco como la pantalla sin cartucho, "Settings" amarillo centrado en y=3, 5 filas desde y=14 cada 9 px (marcador `logIcons` en x=3, nombre en x=12, valor en x=72: texto o barra de 10 segmentos de 3x5 px cada 4 px y el numero en x=114). video3: "Left/Right: change" y X "Back".
  - La cruceta mueve la seleccion (`MoveJournal`), A o X vuelven al mapa y M lo cierra todo.
  - En el mapa, `PrintMapHint` pinta el boton A (`guiButtons` 1,0) y "Quests" en la fila de X.
- Con el mapa abierto, `update()` sale justo después del game over: solo corren el mapa, el log, video4 y los LEDs. La cruceta va a `WorldMap:Move` antes que la tienda.

## 3. Estado de menús y prioridad de entrada

Los flags están en GameController: `isInventoryOpen`, `isPlayerSheetOpen`, `isSubStatsOpen`, `showSubStatsSelector`, `isFilteredInventoryOpen` (+`filteredInventoryFromCombat`), `isOptionMenuOpen`, `isRecipesMenuOpen`, `isSkillTreeOpen`, `isSkillConfirmationOpen`, `isEquipModeActive`, y en `gameState`: `waitingForInput`, `waitingForDecision`, `combatMenuActive`.

**Orden en `update()`** (importa para `ButtonDown`): `ToggleMap` (y, si está abierto, el mapa y `return`) → `HandleTraderInput` → `HandleChapterProgression` → `HandleButtonZ` → `HandleButtonX` → Toggles (S, A, D) → skill tree → combate (`HandleCombatInput` también lee Z) → render.

**Cadena de Z en `HandleButtonZ`**: opciones > recetas > inventario sin confirmar (abre opciones) > sub-stats > mejora de stat > inventario filtrado > ficha (abre el inventario filtrado de ese slot).

**Cadena de X en `HandleButtonX`**: recetas → inventario; opciones → cierra; sub-stats → ficha; filtrado → ficha o menú de combate; inventario → quita la confirmación y, si no había, lo cierra; ficha → la cierra; skill tree → lo cierra, salvo con la ventana de aprender o el modo equipar abiertos (X los cancela a ellos, en `HandleSkillConfirmation` y `HandleEquipModeInput`). Regla: X siempre cierra o vuelve atrás si no está reservada para otra cosa.

**DPad (`eventChannel1`)**, en orden: título > tienda > equip mode > skill tree > recetas > opciones > elegir objetivo > decisión > menú de combate > ficha o inventario. Cada rama hace `return`.

**Combate y Z del mismo tick**: al empezar `update()`, `combatInputBlocked = IsAnyMenuOpen()`. Si había un menú abierto, Z y X eran de ese menú y `HandleCombatInput` no los lee (así, usar un ítem desde el inventario no dispara también un ataque).

### Reglas para un menú nuevo
1. **Un flag** `isXOpen` y su índice de selección. Al abrirlo, cierra los menús hermanos, como hacen los Toggle.
2. **Z**: añade una rama en `HandleButtonZ` en la posición de prioridad correcta, con `return` al final.
3. **X**: añade una rama en `HandleButtonX` que deje el estado como estaba antes de abrir.
4. **DPad**: añade una rama en `eventChannel1` antes de las genéricas, con clamp de índices.
5. **Render**: añade una rama en la cadena de render de `update()`, y excluye el menú del `if` que pinta el fondo si es de pantalla completa.
6. **Bloqueos**: añade el flag a `IsAnyMenuOpen()` (o a `IsAdventureInputBlocked()` si no es un menú de pantalla). Esa guarda la usan `HandleChapterProgression`, `HandleDecisionInput`, la cruceta de decisiones y el combate. Si no, Z avanzará también el diálogo.
7. **Mismo tick**: si el menú se abre con Z, protege contra la confirmación en ese mismo tick (flag `JustOpened`, o mejor un `zPressed` consumible; ver `rg-luau`).
8. **Prueba in-game**: abrir, navegar por los bordes, confirmar, cancelar, y abrir con otros menús ya abiertos y en combate.

### Selectores: resumen
| Uso | Sheet (col, fila) | Offset respecto al contenido |
|---|---|---|
| Cursor del inventario | `guiSelectors` (0,0); confirmado (1,0) | celda en `(x-1)*13`, sin offset |
| Slot de equipo | `guiSelectors` (0|1, 1) | -2,-2 |
| Stat | `guiSelectors` (0, 2) | -1,0 |
| Skill: cursor, físico, mágico | `guiSelectors` (0|1|3, 3) | -2,-2 respecto al icono |
| Opción, decisión, receta | `logIcons` 5 o 4 | icono a la izquierda del texto |
| Barra de sub-stats | `guiOptionSelector` (0,0) | en (105,33) |
