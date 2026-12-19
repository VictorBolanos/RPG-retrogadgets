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

## 2. Mapa de pantallas

### video1 (`VideoChip0`, 128×64): pantalla principal
Prioridad de render en `update()`: el fondo solo se pinta si no hay menú abierto. Después van el combate, `PrintPlayerConstants` (oculto con el skill tree) y, encima, **un solo** menú según los flags: recetas > inventario filtrado > inventario > sub-stats > ficha.

**HUD siempre visible (`guiPlayerConstants`, celda 0,0)**
- Números en `gameFontAlter1`, a y=56, alineados a la derecha en x=12 (HP), x=38 (MP), x=90 (hambre) y x=116 (sueño).
- Barra de estados en y=1:
  - Buffs en x = 5, 14, 23, 32, 41, 50.
  - Debuffs en x = 70, 79, 88, 97, 106, 115.
  - Los inactivos se tiñen de gris. Los turnos van en `gameFontAlter1` en (+5,+4); con 999 el estado es permanente y no se pinta el número.

**Inventario (`guiInventory`)**
- **Rejilla**: 5 columnas por 4 filas visibles, en celdas de 13 px. El ítem va en `(2 + col*13, 2 + fila*13)`.
- **Cantidad**: en `gameFontAlter1`, en pos + (6,4) si es menor que 10, o en pos + (2,4).
- **Selector**: `guiSelectors`, celda (frame, 0), en `((x-1)*13, (y-1)*13)`. El frame 0 es el cursor y el 1 el ítem confirmado. Los índices `selectedItemIndex` son `vec2` **desde 1**, de columna y fila.
- **Detalle del ítem activo** en `gameFontAlter1`: nombre en (68,8), descripción en (68,24) (son las effectTags unidas por ", ", o la description si no hay tags) y precio en (68,40). Ojo: la descripción no lleva `maxWidth`, así que el texto largo se sale por la derecha. Usa `maxWidth = 15`.
- **Orden de los ítems**: por `spr[2]*10 + spr[1]`.
  - ⚠ Es incorrecto si una fila tiene más de 10 columnas: comida (fila 6, columnas 4–17) y misc (fila 7, hasta 26) se intercalan.
  - El arreglo es `*32` (el ancho del sheet en celdas).
  - Hay que cambiarlo en **tres** sitios a la vez: `Utils:PrintInventory`, `GetConfirmedItem` y `buildFilteredItemsList`. Si no, el ítem pintado y el seleccionado dejan de coincidir.
- **Filtros**: `PrintInventory(player, type, subType, sel, conf, isFiltered, equipSlot)`. Con `equipSlot` y algo equipado, pone el pseudo-ítem "UNEQUIP" primero (icono `guiIcons` 6,0, desplazado +1,+1).
- **Límites**: 24 slots y 99 por pila, pero solo se ven 20 (5×4). No hay scroll, así que los ítems 21 a 24 son inaccesibles. Si se añade scroll, sigue el patrón de recetas: `scrollOffset` en filas.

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
- Plantilla `"    +     ="` (o con 3 ingredientes) en x=11. Los ingredientes avanzan 24 px.
- Disponibilidad: `guiIcons` (0 o 1, 2) en (+4,+6), y la cantidad en `gameFontAlter1Shadow` si es mayor que 1.
- El resultado se obtiene quitando `" Recipe"` del nombre de la receta.

**Skill tree (`guiSkillList`; tapa el HUD)**
- **Icono**: `(3 + col*12, 3 + fila*12)`. **Cursor y marco**: `(1 + col*12, 1 + fila*12)`. Filas visibles 0–4, con `gridRow - scroll`.
- **Columnas**: `treeColumn` 0 es el árbol físico y 2 el mágico. La 1, la 3 y la 4 están libres en el fondo.
- **Estado del icono**: aprendida → marco `guiSelectors` (1 físico, 3 mágico; fila 3). No aprendible → tinte `color.gray`. Cursor → (0,3).
- **Info**: nombre en (66,8) en `gameFontAlter1`. Puntos de skill en (114 o 110, 0). Maná en (114 o 110, 16), solo en activas. Descripción en (66,24) en `gameFont` con maxWidth=15.
- **Confirmación**: `guiExtraWindow` (0,1) en (16,16), con el texto en (40,22) y los botones Z y X (`guiButtons` 4 y 5) en (44,34) y (72,34).

**Combate (encima del fondo)**
- Enemigo de 16×16 en (56,10): columna = `enemyAnimFrame` (0/1), fila = `enemy.spriteRow`.
- Corazón (`guiIcons` 0,0) en (52,30) y HP en `gameFont` en (60,30).
- Debajo, estados del enemigo: etiqueta "Buffs:" o "Debuffs:" más iconos cada 10 px, desde y=38. ⚠ Con varios estados se solapa con el HUD (y=56).

### video2 (`VideoChip1`): log
- 32 px de alto. Las entradas se pintan de abajo arriba con `Utils:PrintLogEntries`; el scroll se controla con `buttonLogUp` y `buttonLogDown` (mantenidos, 1 px por tick).
- **Entrada**: `Utils:AddLogEntry(log, logIcons, iconX, 0, texto)`. Los iconos son: 0 combate o aviso, 1 info o diálogo, 3 pregunta o capítulo.
- ⚠ **Desajuste de altura**: la altura se calcula como `ceil(#txt/28) * 8`, pero `Tprint` pinta a 7 px por línea, parte por palabras (puede salir una línea más) y, con icono, el texto se desplaza +12 px, así que caben menos caracteres por línea.
  - El arreglo correcto es calcular la altura con el mismo algoritmo de partido que `Tprint`, con ancho `28 - 3` si hay icono, y 7 px por línea.
  - Extrae `formatTextWithWordWrap` a `Utils:WrapText` para reutilizarlo.

### video3 (`VideoChip2`): opciones, decisiones y menú de combate
- `Utils:ShowOptions(chip, options, sel)` y `Utils:PrintDecisionOptions(options, sel)` son la misma lista: en `(2, 2 + (i-1)*8)`, icono `logIcons` 5 si está seleccionada o 4 si no, y texto +12 px.
- **Caben unas 4 o 5 opciones** a 8 px. Con más, hace falta scroll.
- **Tamaño del chip**: no está documentado en el código. Compruébalo con `video3.Width` y `video3.Height` antes de diseñar.
- Cada opción es `{text = "...", action = "..."}` o `{text, nextEvent}` en las decisiones.

### video4 (`VideoChip3`): skills equipadas
- Iconos en (4,4) y (30,4). Cursor del modo equipar: `guiSelectors` (0,3) en (2,2) o (28,2).
- Probablemente se ve a través de ScreenButton0/1 (pantallas de 16×16 por `Offset`). Comprueba los offsets en el gadget antes de mover nada.

## 3. Estado de menús y prioridad de entrada

Los flags están en GameController: `isInventoryOpen`, `isPlayerSheetOpen`, `isSubStatsOpen`, `showSubStatsSelector`, `isFilteredInventoryOpen` (+`filteredInventoryFromCombat`), `isOptionMenuOpen`, `isRecipesMenuOpen`, `isSkillTreeOpen`, `isSkillConfirmationOpen`, `isEquipModeActive`, y en `gameState`: `waitingForInput`, `waitingForDecision`, `combatMenuActive`.

**Orden en `update()`** (importa para `ButtonDown`): `HandleChapterProgression` → `HandleButtonZ` → `HandleButtonX` → Toggles (S, A, D) → skill tree → combate (`HandleCombatInput` también lee Z) → render.

**Cadena de Z en `HandleButtonZ`**: opciones > recetas > inventario sin confirmar (abre opciones) > sub-stats > mejora de stat > inventario filtrado > ficha (abre el inventario filtrado de ese slot).

**Cadena de X en `HandleButtonX`**: recetas → inventario; opciones → cierra; sub-stats → ficha; filtrado → ficha o menú de combate; inventario → quita la confirmación.

**DPad (`eventChannel1`)**, en orden: equip mode > skill tree > recetas > opciones > decisión > menú de combate > ficha o inventario. Cada rama hace `return`.

### Reglas para un menú nuevo
1. **Un flag** `isXOpen` y su índice de selección. Al abrirlo, cierra los menús hermanos, como hacen los Toggle.
2. **Z**: añade una rama en `HandleButtonZ` en la posición de prioridad correcta, con `return` al final.
3. **X**: añade una rama en `HandleButtonX` que deje el estado como estaba antes de abrir.
4. **DPad**: añade una rama en `eventChannel1` antes de las genéricas, con clamp de índices.
5. **Render**: añade una rama en la cadena de render de `update()`, y excluye el menú del `if` que pinta el fondo si es de pantalla completa.
6. **Bloqueos**: añade el flag a las guardas de `HandleChapterProgression` y `HandleDecisionInput`. Si no, Z avanzará también el diálogo.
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
