---
name: rg-sprites
description: Create, edit and review pixel-art sprites for this Retro Gadgets RPG using tools/rgsprite.py (text spec <-> PNG, previews, cell occupancy, safe placement into sheets). Includes the catalogue of every sprite sheet (cell size, which cells are used and what they mean) and the house style (Resurrect 64 palette). Use whenever a sprite, icon, enemy, item graphic, GUI background or font glyph is added or changed.
---

# Sprites: flujo de trabajo, catálogo y estilo

## Herramienta: `tools/rgsprite.py`
Solo usa la stdlib, sin PIL. Lánzala siempre con `python -I tools/rgsprite.py ...` desde la raíz del proyecto.

| Comando | Uso |
|---|---|
| `info PNG --cell WxH` | Muestra los colores y un mapa de celdas ocupadas (`#`) y libres (`.`). **Ejecútalo antes de elegir una celda.** |
| `preview PNG -o OUT.png --scale N [--cell WxH]` | Amplía la imagen con rejilla magenta y un damero detrás de la transparencia. Abre la salida con Read para **verla**. |
| `extract PNG --cell WxH --at X,Y [--count N] [--palette P] [-o SPEC]` | Pasa celdas a texto. Con `--palette`, reutiliza las claves de esa paleta. |
| `render SPEC -o OUT.png [--palette P]` | Pasa de texto a PNG; los frames quedan uno al lado de otro. |
| `place SHEET SPRITE.png --cell WxH --at X,Y -o OUT.png [--force]` | Pega el sprite en el sheet. **Se niega a pisar celdas ocupadas** si no pasas `--force`. |
| `check SPEC [--palette P]` | Valida tamaños, caracteres desconocidos y colores. |
| `palette PNG... [-o OUT]` | Saca la paleta usada por varios PNG. |

### Formato `.spr`
```
palette:
  . = transparent
  0 = #2e222f    # contorno
  h = #f79617
frame: idle0
........
...00...
..0hh0..
frame: idle1
...
```
- Cada clave es **un solo carácter**. Todo lo que sigue al color en esa línea es comentario.
- Con `--palette tools/palettes/resurrect64.pal` puedes omitir el bloque `palette:` y usar sus claves directamente.
- Todos los frames deben medir lo mismo.

### Proceso para crear un sprite
1. `info` del sheet destino con su tamaño de celda, para elegir una celda **libre** que encaje con la convención de filas (ver catálogo).
2. `extract` de 1 o 2 sprites vecinos del mismo tipo, como referencia de tamaño, contorno y paleta.
3. Escribe el `.spr` en un directorio temporal (`$TEMP/rgwork/`) usando las claves de `resurrect64.pal`.
4. `render`, luego `preview --scale 8`, y **mira la imagen con Read**. Corrige y repite hasta que se lea bien a 1×.
5. `place` sobre una **copia** (`-o $TEMP/rgwork/sheet_new.png`), y `preview` del sheet entero para ver que encaja con los vecinos.
6. Solo con el OK del usuario, copia el resultado a su carpeta de `Img/`. **No hay que reimportar nada a mano**: `rgsync` lo sube al gadget (lo hace `watch` solo, o `tools\rgsync.cmd push`). Después el usuario guarda el gadget en el archivo y lo vuelve a sacar.
   - Un PNG nuevo en `Img/...` **crea** su hoja en el gadget, con el mismo nombre y en la misma carpeta. Apunta **antes** su celda en `grids.json` (por ejemplo `"miHoja.png": "8x8"`); si no lo haces, hereda la de otra hoja. El código la pinta con `rom.User.SpriteSheets["Img/Carpeta/miHoja.png"]` (ruta sin `/` inicial). El nombre no puede repetir el de otra hoja aunque esté en otra carpeta.
   - Para cambiar la celda de una hoja que ya existe, edita `grids.json` (`watch` la sube) o usa `tools\rgsync.cmd grid NOMBRE.png 8x8`. Si cambias la celda, cambian los índices `col, fila` con los que el código pinta esa hoja: revisa sus `DrawSprite`.
   - El lienzo de una hoja siempre es de **256×64**. Un PNG más pequeño se coloca arriba a la izquierda, y uno más grande no se puede subir.
   - La celda que usa `DrawSprite(pos, hoja, col, fila)` es el `gridSize` de la hoja **en el gadget**, no la de este catálogo. Su copia está en `grids.json`, y `tools\rgsync.cmd status` la muestra (`[celda 8x8]`).
   - Los colores nuevos ocupan huecos libres de la paleta de la hoja (256 entradas). La alfa es binaria: <128 es transparente.
7. Referencia el sprite en datos: `spr = {col, fila}` en `BD`, `spriteRow` y `spriteCol` en enemigos, `spriteX`/`spriteY` en skills, y `sprite = {c, f}` en `StatusEffects`.

## Estilo de la casa
- **Paleta Resurrect 64** (`tools/palettes/resurrect64.pal`).
  - Los ítems, el enemigo y los iconos ya la usan.
  - Los colores "MS Paint" (`#ed1c24`, `#22b14c`, `#00a2e8`, `#a349a4`, `#ff7f27`, etc.) aparecen solo en selectores y placeholders. No los uses en sprites nuevos.
- **Contorno** oscuro `#2e222f` (clave `0`) en enemigos y NPCs. Nada de antialiasing ni de semitransparencias.
- **Ítems sin contorno negro** (orden del usuario, 2026-12-22): el tono más oscuro de un ítem es su propia sombra (`#3e3546` o el oscuro de su material), nunca `#2e222f`. Así ganan 2 px de detalle: el ítem **llena la celda de 8×8**. El fondo del inventario es negro puro, así que los ítems oscuros (hierro, cuero negro) necesitan tonos algo más claros para leerse.
- **Luz** desde arriba a la izquierda: un brillo de 1 px con un tono claro y la sombra abajo a la derecha.
- **Ítems de 8×8**: llenan la celda, pero el inventario pinta la cantidad encima, en la esquina inferior derecha: no pongas ahí el detalle que identifica el ítem.
- **Enemigos de 16×16**: 2 frames de idle en la misma fila. Mira a la izquierda (hacia el jugador) y no dejes más de 1 px de diferencia de silueta entre frames.
- **Iconos de estado de 8×8**: deben leerse aún teñidos de gris, porque el estado inactivo se pinta gris. Necesitan una silueta clara.
- **Fuentes**: rejilla de 5×8 (32 celdas por fila, 160 px de ancho) ordenada por ASCII (celda = `byte%32`, `floor(byte/32)`). El glifo ocupa unos **4×7** px y el texto avanza 4 px por carácter y 7 px por línea.
  - Si añades un glifo, hazlo en **las 5 variantes** de fuente.

## Catálogo de sheets (`Img/`, todos de 256×64 RGBA salvo que se indique)

Carpetas comunes (consola): `Img/Fonts` (fuentes), `Img/GUI` (`gui*` salvo `guiIcons`), `Img/Icons` (`statusIcons`, `logIcons`, `guiIcons`), `Img/Effects` (`vfxSprites`) y `Img/Debug`. Del cartucho 1: `Img/Carts/Cart1/Sprites/` (`C1Items`, `C1Skills`, `C1Enemies`, `C1Npcs`), `Img/Carts/Cart1/Maps/` (`C1Map*`, `C1MapIcons`) y los fondos `C1*BG` con su `C1*BG2` en `Img/Carts/Cart1/Backgrounds/Outdoor/` (exteriores) o `Backgrounds/Indoor/` (interiores), que el código lee por `BD.sheets` (ver `C1Main.lua`). Títulos: `Img/Titles` (`C1Title.png`, logo de 70×28 con celda 70x28, que también es la pegatina del cartucho). Pegatinas de la consola: `Img/Stickers` (`ConsoleSticker.png`, logo VOLTEX RPG SYSTEM de 102×12 con celda 102x12: letras de 10 px con borde y 2 px de margen para que el rayo sobresalga; se pinta en la pantalla sin cartucho). **Logos y pegatinas:** fondo transparente y un borde de 1 px de `0` alrededor de todo, para que se lean sobre cualquier color.

**Hoja nueva y colores.** rgsync crea una hoja nueva copiando la paleta de otra, y solo caben unos 230 colores. Si `push` dice "la imagen tiene mas de 256 colores", fusiona los colores casi iguales (diferencia máxima 1 por canal) en un temporal antes de copiarla. Las hojas pintadas con Resurrect 64 no tienen este problema.

| Sheet | Celda | Contenido y convención |
|---|---|---|
| `C1Items.png` | 8×8 | **La fila es la categoría** y coincide con `spr={col,fila}` de BD. Fila 0: armas cuerpo a cuerpo (11). Fila 1: a distancia y bastones (4). Fila 2: cabeza (5). Fila 3: cuerpo (5). Fila 4: pies (4). Fila 5: accesorios (15; la 10 es la Whisper bell, y 11–14 los de los peligros de zona: Fur cloak, Frost charm, Lantern y Reed mask). Fila 6: pociones (0–3) y comida (14). Fila 7: materiales y misc (27; la 26 es el Moonmoss). 89 de 256 celdas usadas. |
| `C1Enemies.png` | 16×16 | **Una especie por pareja de columnas** (frames 0 y 1), en la celda `spriteCol`, `spriteRow` del enemigo. Cols 0–1: rata (fila 0), murciélago (1), babosa (2) y cucaracha (3). Cols 2–3: perro (fila 0), esqueleto (1) y araña (3). Cols 4–5: Bone knight, el jefe del capítulo 1 (fila 1: esqueleto con yelmo de penacho rojo, escudo azul y espada; sin tinte). Capítulo 2: cols 6–7 lobo de niebla (fila 0), fuego fatuo (1) y ladrón Sin Cuerda (2; el sepulturero es el mismo con tinte); cols 8–9 fila 0 Sallow; cols 10–11 fila 0 el roble podrido (jefe). Capítulos 3 y 4: perro autómata (cols 4–5 fila 0), sanguijuela (cols 2–3 fila 2), autómata de fundición (cols 4–5 fila 2) y el resto en las cols 8–15. **Libres** (comprobado sobre la hoja): fila 1 cols 14–15, fila 2 cols 10–11 y 14–15, y la fila 3 de la col 4 a la 15. Todo enemigo lleva **contorno oscuro** (`#2e222f`) para leerse sobre los fondos (la rata lo tiene desde 2026-12-21). Las variantes usan `tint`, así que pinta la especie en colores medios para que el tinte se note. Fondo de prueba: `C1SewersBG.png` (ladrillo verde musgo y canal turquesa), así que evita siluetas verde oscuro. Los pies van en la fila 14–15 de la celda: el sprite se pinta en y=33 y el suelo de los fondos está en y≈47. |
| `C1Skills.png` | 9×9 | Iconos de skill, indexados por `spriteX`/`spriteY` en `BD.skills`. Una fila por árbol, columnas 0–3: fila 0 físico, 1 rogue, 2 mágico, 3 control, 4 supervivencia. La columna 4 es la definitiva de cada árbol (nivel 15). La celda (0,5) tiene una muestra de paleta. |
| `statusIcons.png` | 8×8 | Fila 0, buffs: regen, shield, strength, haste, focus, berserk (0–5). Fila 1, debuffs: bleeding, poison, burn, freeze, paralyze, confusion (0–5). Fila 2, peligros de zona (`Chapters.HAZARDS`, icono en la barra de estado): frio, calor, oscuridad y gas (0–3). Un estado nuevo necesita su icono aquí, más una entrada en `StatusEffects` y en las listas de `DrawPlayerStatusBar`. |
| `guiIcons.png` | 8×8 | Fila 0: (0) corazón, (5) "+" de mejorar stat, (6) desequipar, (7–8) usados en pruebas de recetas. Fila 1: iconos por defecto de los slots de equipo (0 mano izquierda, 1 cabeza, 2 mano derecha, 3 accesorio, 4 cuerpo, 5 pies). Fila 2: (0) check verde y (1) cruz roja (ingredientes, herramienta y misiones), (2) moneda de los precios (`Utils:PrintPrice`). |
| `logIcons.png` | 8×8 | (0) aviso o combate, (1) info o diálogo, (2) sin uso claro, (3) pregunta o capítulo, (4) opción no seleccionada, (5) opción seleccionada, (6) mapa (lugar nuevo o revelado). |
| `C1MapWorld.png` | 128×64 | Arte de los mapas `world` (col 0, Ashmoor Vale) y `town` (col 1, Cogwick) de `C1Map.lua`. Los nodos se pintan encima en sus x, y: el arte deja sitio libre alrededor de cada uno. |
| `C1MapUnder.png` | 128×64 | Col 0: mapa `under` (Under Cogwick). Col 1: mapa `north` (The Shattered North: nieve al oeste, volcán al este, con claros de ceniza bajo los lugares del lado del fuego). Hoja llena: un mapa nuevo necesita otra hoja. |
| `C1MapIcons.png` | 8×8 | Fila 0, iconos de lugar (`icon` del nodo): 0 pueblo, 1 mina, 2 bosque, 3 fundición, 4 puerto, 5 túmulo, 6 castillo, 7 torre, 8 reloj, 9 mercado, 10 taberna, 11 callejones, 12 lápida, 13 trampilla, 14 desagüe, 15 caja, 16 grieta, 17 campamento, 18 rata, 19 huesos, 20 calavera, 21 lanzas, 22 ataúd, 23 pico helado, 24 cueva de hielo, 25 lago helado, 26 fumarolas, 27 yunque de obsidiana, 28 lava, 29 volcán. Fila 1: 0 "?", 1 marcador del jugador, 2–3 niebla de nubes y 4 su borde, 5–6 niebla oscura y 7 su borde (`fog = "cloud"` o `"dark"`). Fila 2: más iconos de lugar, `icon` 32–63 (celda `icon-32`): 32 linde, 33 cabaña, 34 campanas, 35 claro de hierbas, 36 ciénaga, 37 campamento enmascarado, 38 corazón del bosque. `Utils` pinta el icono N en la fila 0 si N<32 y en la 2 si 32≤N<64. |
| `guiButtons.png` | 12×12 | Fila 0: cruceta y botones; (4) es Z y (5) es X. |
| `guiSelectors.png` | 14×14 | Fila 0: cursor del inventario (0 rojo seleccionado, 1 verde confirmado). Fila 1: selector de slot de equipo. Fila 2: selector de stat (pequeño). Fila 3: skills (0 cursor blanco, 1 físico aprendido, 3 mágico aprendido; hay más colores libres). |
| `guiOptionSelector.png` | sheet completo | Barra roja de selección de sub-stats, pintada en (105,33). |
| `guiExtraWindow.png` | 96×32 | Ventana de confirmación; se pinta la celda **(0,1)** en (16,16). |
| `guiInventory`, `guiPlayerSheet`, `guiPlayerConstants`, `guiExtraStats`, `guiSkillList` | 128×64 en la celda (0,0) | Fondos de pantalla completos con las etiquetas ya dibujadas. Las coordenadas de los datos que van encima están en la skill `rg-ui`. |
| `C1MapWild.png` | 128×64 | Col 0: mapa `wood` (Whisperwood, zoom del bosque). Libre la col 1 (cabe un mapa más de 128×64). |
| `C1ForestBG.png` | 128×64 | Fondo del bosque (capítulo 2, fase Forest): niebla, pinos y una campana de latón en una rama; las franjas del HUD van oscuras. 3 fotogramas: luciérnagas y halo de la campana. Celda (0,0). |
| `C1SewersBG.png` | 128×64 | Fondo de las alcantarillas (capítulo 0): ladrillo con musgo, colector con cascada, canal y pasarela. 3 fotogramas: cascada, ondas, gotas, farolillos y ojos de rata. |
| `C1CityBG.png` | 128×64 | Fondo de la ciudad (capítulo 1, fase City). 3 fotogramas: estrellas que titilan, farola y ventanas. |
| `C1CatacombsBG.png` | 128×64 | Fondo de las catacumbas y del túnel de entrada (capítulo 1, fase Catacombs). 3 fotogramas: las 4 velas parpadean. |
| `vfxSprites.png` | 16×16 | Efectos de skill (`vfx` en `BD.skills`, tabla `VFX` en Utils), **4 frames seguidos** por efecto. Fila 0: slash (cols 0–3), smash (4–7), stab (8–11). Fila 1: fire (0–3), bolt (4–7), ice (8–11), fog (12–15). Fila 2: aura (0–3), heal (4–7), hex (8–11) y blood (12–15). Fila 3: ember (0–3), venom (4–7), frost (8–11) y spark (12–15): los golpes de las armas elementales, hechos con el slash de la fila 0 recoloreado y partículas del elemento. **Libres**: fila 0 cols 12–15. Las skills los tiñen con `vfxTint`: un efecto nuevo que se vaya a teñir debe pintarse en tonos claros para que el tinte se note. |
| `gameFont*.png` | 5×8 ASCII | `gameFont` blanca, `Alter1` amarilla (números), `Alter1Shadow` amarilla con sombra, `Alter2` roja, `Alter3` verde. |
| `debugSpr.png` | — | Marca de depuración. |
| `C1Npcs.png` | 16×16 | NPCs de `BD.npcs`, 2 frames de idle por pareja de columnas (como los enemigos). Cols 0–1 fila 0: chatarrero (capucha morada, farol a la izquierda que parpadea entre frames, mochila a la derecha). Cols 2–3 fila 0: tinker (`BD.npcs.tinker`, comerciante del mercado del capítulo 1). Cols 4–5 fila 0: Briar (`BD.npcs.briar`, herbolaria del capítulo 2: anciana con farol de campanitas). Libre el resto. Mira de frente o a la izquierda; contorno `0`. |
| `guiTrader.png` | 128×64 | Celda 0: pantalla de la tienda (pestañas, rejilla 5×3, pie con moneda, panel con toldo rojo y blanco, marco del retrato y monedas). Celda 1: placas transparentes del NPC en escena, en y=13..23: tu oro (x 0..28, moneda en x=3), el nombre (x 30..97, puntos amarillos en las esquinas) y el oro del NPC (x 99..127, moneda en x=102). Coordenadas en `rg-ui`. |

Revisa la ocupación real con `info` antes de fiarte de esta tabla: el usuario puede haber cambiado los sheets.

**Fondos animados:** cada fondo tiene **3 fotogramas de 128×64**. Las hojas del juego son siempre de 256×64 (2 celdas), así que cada `C1*BG.png` lleva los fotogramas 0 y 1, y el fotograma 2 va en la celda 0 de su propia `C1*BG2.png` (por ejemplo `C1ForestBG2.png`; la celda 1 queda vacía), todas con celda `128x64`. Cada fondo tiene sus dos hojas: no se mezclan fondos en una hoja. En `C1Main.lua`, cada entrada de `sheets.backgrounds` es la lista `{{hoja, col}, ...}` y `sheets.backgroundFrameTime` (0,25 s) marca el ritmo; `DrawBackgroundSprite` (GameController) pinta el que toca (una hoja suelta sigue valiendo como fondo fijo). El fotograma 0 es el fondo base; el 1 y el 2 solo cambian detalles (llamas, luces, partículas), nunca la composición. Además de los de la tabla: minas (farol y cristales que brillan) y fundición (fuego de la fragua por columnas, chispas que suben y aguja del manómetro). Un fondo nuevo trae sus 3 fotogramas: dos en `C1XxxBG.png` y el tercero en `C1XxxBG2.png`. Las alcantarillas (`C1SewersBG`) son muro de ladrillo con musgo, boca del colector con cascada, canal y pasarela; animan cascada, ondas, gotas de las tuberías, farolillos y ojos de rata.

## Texto en sprites (idiomas)

- **Fuentes:** ñ en la celda (1,0) y Ñ en la (2,0), en las 5 fuentes. Si cambias una fuente, consérvalas.
- **Hojas GUI con etiquetas** (`guiInventory`, `guiSkillList`, `guiPlayerSheet` y `guiExtraStats`): la columna 1 es la versión en castellano de la 0.
- Si cambias una etiqueta, cámbiala en las dos columnas. Se pinta con la fuente `gameFont` en modo proporcional: cada letra ocupa su ancho más 1 px.

## Herramientas opcionales
Si el usuario instala **Aseprite** (de pago), existen servidores MCP que lo controlan, como `diivi/aseprite-mcp` y `willibrandon/pixel-mcp`. No son necesarios: el flujo con `.spr` y `preview` cubre la creación y la revisión.

## Celdas ocupadas por el capítulo 3

- `C1Enemies.png`: columnas 12-15 (topo, reptador, Grist, Harrow). `C1Npcs.png`: columnas 6-9 (Maud, Dunstan). Iconos de mapa 39-44 (`C1MapIcons.png`). Mapa `mines` en la columna 1 de `C1MapWild.png`. Fondo `C1MinesBG.png` (128x64).

## Celdas ocupadas por el capítulo 4

- `C1Enemies.png`: Brass hound (4,0), Guild guard / sargento / Coyle (8,1, con tintes), Slag crawler (10,1), River leech (2,2), Iron automaton (4,2) y Brass Mourner (8,2), cada uno con su frame 1 a la derecha. Siguen libres: fila 3 cols 4–11, fila 2 cols 10–11 y lo que `info` marque.
- `C1Npcs.png`: Pell (10,0) y Corra (12,0).
- `C1Items.png`: Piston hammer (12,0), Welder's mask (6,2), Guild coat (5,3), Brass locket (16,5), Winding key (17,5), Brass gear (30,7) y Slag coal (31,7).
- `C1Items.png`, herramientas de las recetas (fila 5): Mortar (26,5), Cooking pot (27,5), Anvil (28,5), Sewing kit (29,5) y Jeweler's kit (30,5).
- `C1MapIcons.png`: iconos de lugar 45–52 (fila 2, cols 13–20): vado, posada, forjas, reloj, escoriales, esclusas, gremio y taller.
- `C1MapCity.png` (128x64, nueva): col 0 el mapa `city` (Gearford); col 1 el mapa `harbor` (capítulo 5). `C1MapWild.png` col 1: mapa `mines`. Fondo `C1FoundryBG.png` (128x64, `foundryBG`).

## Celdas ocupadas por el capítulo 5

- `C1Enemies.png`: Salt crab (14,1), Smuggler / Cutthroat / Krell (10,2, con tintes), Drowned sailor (14,2) y Captain Marrow (4,3), cada uno con su frame 1 a la derecha. El Salt wraith reutiliza el fuego fatuo (6,1) con tinte. Siguen libres: fila 3 cols 6–11 y lo que `info` marque.
- `C1Npcs.png`: Nessa (14,0), Brann (0,1) y Hobb (2,1).
- `C1Items.png`: Harpoon (13,0), Marrow's blade (14,0), Crabshell mail (6,3), Spyglass (18,5), Crab shell (19,5), Lamp oil (20,5), Tide bell (21,5) y Salted fish (18,6). El Order seal reutiliza el sello de Harrow (29,7).
- `C1Items.png`, minijuego de pesca: Eel (19,6), Sea pearl (22,5) y Old boot (23,5). Las cartas y la barra de pesca no usan hojas: se pintan con rectangulos en `MinigameUI.lua`.
- `C1MapIcons.png`: iconos de lugar 53–60 (fila 2, cols 21–28): puerta, posada, reloj de mareas, ancla, salinas, faro, cueva y barco.
- `C1MapCity.png` pasa a 256x64 (col 1: `harbor`). Fondo `C1HarborBG.png` + `C1HarborBG2.png` (128x64, `harborBG`).

## Celdas ocupadas por el capítulo 6

- `C1Enemies.png`: Barrow wight (6,3), Carrion crow (8,3), Order knight (10,3) y Dame Isolde (12,3), cada uno con su frame 1 a la derecha. Reutilizan sprite con tinte: Bog crawler (12,1), Corpse light (6,1), Unwound sapper y Overseer Dask (6,2). Siguen libres: fila 3 cols 14–15 y lo que `info` marque.
- `C1Npcs.png`: Tilda (4,1), Hale (6,1) y Marten (8,1). Libres desde la col 10 de la fila 1.
- `C1Items.png`: Wightbane (15,0), Order longsword (16,0), Marshal's helm (7,2), Barrow mail (7,3), Lion tabard (8,3), Watch lantern (31,5), Bronze plate (4,1), Grave dust (5,1), Bog iron (6,1), Ledger page (7,1), Barley bread (8,1), Peat tea (9,1) y Lion's draught (10,1). El Marshal's seal reutiliza el sello (29,7).
- `C1MapIcons.png`: iconos de lugar 61–69: 61–63 en la fila 2 (cols 29–31: horca, Thornby y posada) y 64–69 en la fila 3 (cols 0–5: capilla, tumulos, turbera, excavacion, King's Barrow y ultimo tumulo). La fila sale de `1 + icono / 32` (`MapIconRow` en Utils).
- `C1MapBarrow.png` (256x64, celda 128x64, nueva): col 0 el mapa `barrow`; col 1 el mapa `keep` (capítulo 7).
- Fondos (128x64, con su `BG2`): `C1BarrowBG.png` (`barrowBG`, el paramo), `C1LanternBG.png` (posada), `C1ChapelBG.png` (capilla) y `C1BarrowInBG.png` (interior de los tumulos).
- Fondos de interiores de los capitulos 1, 4 y 5 (128x64, con su `BG2`): `C1CogBG`, `C1CryptBG`, `C1GuildBG`, `C1WorkshopBG`, `C1KettleBG`, `C1AnchorBG`, `C1CaveBG`, `C1LighthouseBG` y `C1ShipBG`. Los engranajes de los fondos llevan dientes regulares (mismo ancho y paso), dibujados a mano.

## Celdas ocupadas por el capítulo 7

- `C1Enemies.png`: Order ghost (14,3) con su frame 1 en (15,3); el Ghost archer es el mismo con tinte. La hoja ya no cabe en 256x64 y `rgsync` no cambia el tamaño de una hoja que existe, así que los enemigos nuevos van en **`C1Enemies2.png`** (256x64, celda 16x16, `BD.sheets.enemies2`): el enemigo lleva `sheet = 2` y `spriteCol`/`spriteRow` cuentan en esa hoja. Ahí están el Gargoyle (0,0) y el Bronze Lion (2,0), cada uno con su frame 1 a la derecha. Libre el resto de la hoja. Reutilizan sprite con tinte: Unwound breaker (6,2), Unwound bolter (10,2), Cistern leech (2,2) y Breaker Vosk (8,1).
- `C1Npcs.png`: Wenna (10,1), Gage (12,1) y Brannoc (14,1). La fila 1 está llena; la fila 2 está libre.
- `C1Items.png`: Lion's fang (17,0), Keep halberd (18,0), Ghost cloak (11,1), Lion shield (12,1), Stone shard (13,1), Lion key (14,1), Mutton stew (15,1), Goat cheese (16,1), Spirit tonic (17,1), Warden plate (9,3) y Ridge boots (4,4).
- `C1Items.png`, botas nuevas (fila 4): Fur boots (5,4), Sealskin boots (6,4), Brass sabatons (7,4) y Warden sabatons (8,4).
- `C1MapIcons.png`: iconos de lugar 70–78 en la fila 3 (cols 6–14: Ridge Road, cabaña, patio, barracones, armería, murallas, cisterna, salón y puerta del león).
- Fondos (128x64, con su `BG2`): `C1KeepBG.png` (`keepBG`, la fortaleza) y `C1HallBG.png` (`hallBG`, el gran salón). La cabaña, los barracones, la armería y la cisterna reutilizan interiores anteriores.
- Todos los ítems hechos por la IA (capítulos 2 a 7) se redibujaron el 2026-12-22 sin contorno negro y llenando la celda.

## Celdas de los sets y las armas elementales (2026-12-22)

- `C1Items.png`, fila 0: Ember sword (21,0), Viper knife (22,0), Rime axe (23,0), Spark mace (24,0), Barbed spear (25,0) y Hex rod (26,0). Las cols 19 y 20 se reservan para el capítulo 8.
- `C1Items.png`, cascos (fila 2): Fur hood (8,2), Sealskin hood (9,2), Brass helm (10,2) y Warden helm (11,2). Pecheras (fila 3): Fur coat (10,3), Sealskin vest (11,3) y Brass cuirass (12,3).
- `vfxSprites.png`: hex (8–11,2), blood (12–15,2), ember (0–3,3), venom (4–7,3), frost (8–11,3) y spark (12–15,3).

## Celdas ocupadas por el capítulo 8

- `C1Enemies2.png`: Living gear (4,0) y la capitana Sorrel (6,0), cada uno con su frame 1 a la derecha. Libre desde la col 8 de la fila 0 y las filas 1-3. Reutilizan sprite con tinte: Spire warden e Iron Governor (4,2 de `C1Enemies.png`), Rime crow (8,3), Unwound sentry (6,2), Unwound winder (10,2) y Bell wraith (6,3).
- `C1Npcs.png`, fila 2: Mirren (0,2), Oswin (2,2) y Quill (4,2). Libre desde la col 6.
- `C1Items.png`: Clockhand (19,0), Winder's maul (20,0), Vell's lens (18,1), Pilgrim bread (19,1), Hot cider (20,1), Spire cog (21,1), Pilgrim token (22,1), Music box (23,1), Hearth charm (24,1) y Clockwork mail (13,3).
- `C1MapIcons.png`: iconos de lugar 79-87 en la fila 3 (cols 15-23: camino helado, Tickhollow, taller, puente, puerta, engranajes, archivo, campanario y esfera).
- Mapa `spire` en la columna 0 de `C1MapSpire.png` (256x64, celda 128x64; la col 1 está libre).
- Fondos (128x64, con su `BG2`): `C1SpireBG.png` (`spireBG`, la torre sobre la nieve, las agujas del reloj avanzan por frame) y `C1GearsBG.png` (`gearsBG`, engranajes que giran un tercio de diente por frame, así el bucle no salta).

## Celdas ocupadas por el capítulo 9

- `C1Enemies2.png`: Ice golem (8,0), Salamander (10,0), Obsidian Smith (12,0), Brass Colossus (14,0) y Vell (0,1), cada uno con su frame 1 a la derecha. Libre desde la col 2 de la fila 1 y las filas 2-3. Reutilizan sprite con tinte: Frost wolf y Ember wisp (col 6 de `C1Enemies.png`), Frozen knight (14,3), Unwound stoker y Cinder hound.
- `C1Npcs.png`, fila 2: Hesk (6,2), Yrsa (8,2) y Brask (10,2). Libre desde la col 12.
- `C1Items.png`: Ashbrand (27,0), Obsidian glaive (28,0), Wolfskin mantle (25,1), Order sigil (26,1), Vent egg (27,1), Ember salve (28,1), Frost pelt (29,1), Order badge (30,1), Rimeglass heart (31,1), Brask's hammer (12,2), Child's drawing (13,2), Salamander scale (14,2), Cinder helm (14,3), Cinder plate (15,3), Cinder greaves (16,3), Ice char (9,4), Glass perch (10,4) y Lake king (11,4).
- Fondos (128x64, con su `BG2`): `Backgrounds/Outdoor/C1NorthBG.png` (`northBG`, aurora, hielo y el volcán humeando) y `Backgrounds/Indoor/C1HeartBG.png` (`heartBG`, el Corazón de latón colgado de cadenas sobre la lava).
