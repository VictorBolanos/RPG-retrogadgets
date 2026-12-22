# El mundo de Brass & Bone (cartucho 1)

> La geografía está en el mapa (`Scripts/Carts/Cart1/C1Map.lua`). La trama es el plan de los 3 actos: los capítulos 0 y 1 ya están escritos y el resto es el guion que seguir. **Contiene todos los spoilers.**

## Geografía

### Ashmoor Vale (mapa `world`)

Es un valle de turba y latón, con chimeneas al este y viejos túmulos al norte.

| Lugar | id | Qué es |
|---|---|---|
| Cogwick | `cogwick` | Pueblo relojero en el centro del valle. Tiene zoom (`town`). |
| Ironhollow Mines | `ironhollow` | Minas de hierro del noroeste, medio abandonadas. |
| Whisperwood | `whisperwood` | Bosque del suroeste, de niebla y voces. |
| Gearford | `gearford` | Ciudad fundición, en el vado del río. |
| Barrow Fields | `barrowfield` | Campo de túmulos al noreste. |
| Saltmere | `saltmere` | Puerto salinero del sureste. |
| Lionsgate Keep | `lionsgate` | Fortaleza en el risco del noreste. **Secreta**: sale con `reveal`. |
| The Clockspire | `clockspire` | Torre reloj en la cima del norte. **Secreta**: sale con `reveal`. |
| The Shattered North | `north` | El paso de las montañas del norte. Tiene zoom (`north`). **Secreto**: sale con `reveal`. |

### Cogwick (mapa `town`)

Plaza (con el gran reloj), mercado, taberna del Rusty Cog, callejones, cementerio y la bajada al subsuelo (zoom `under`).

### Under Cogwick (mapa `under`)

Hay dos zonas:
- **Las alcantarillas del capítulo 0**, al oeste: desagüe, almacén, túnel roto, campamento de chatarreros y nido de ratas.
- **El túnel viejo, las catacumbas, las galerías y la tumba de Aldric** (capítulo 1), al este.

### The Shattered North (mapa `north`)

Más allá de las montañas. Al oeste, hielo: Frostfang Pass (la entrada), Rimeglass Caves y Mirror Lake. En medio, Steam Vents, donde el hielo y el fuego se tocan. Al este, el volcán: Obsidian Forge, Ember Fields y **Mount Cinder** (secreto), el lugar del final.

## Trasfondo (lo que el jugador descubre poco a poco)

- **El Gran Mecanismo.** Hace siglos, la Orden del León y el Engranaje (caballeros de Lionsgate y relojeros de Gearford) construyó The Clockspire. Su maquinaria mueve todos los relojes del valle, y su tictac mantiene dormidos a los muertos de Ashmoor. Lo alimenta el **Corazón de Ceniza**, un motor de latón metido en las entrañas de Mount Cinder.
- **Los sellos.** Cada caballero de la Orden se enterró con un sello de hierro con un león y un engranaje. El sello ata su alma al Mecanismo: mientras el reloj de su pueblo hace tictac, duerme. Si se roba el sello, el caballero despierta furioso y el reloj del pueblo se para a medianoche.
- **Vell, la Relojera.** Fue la maestra relojera de The Clockspire y la expulsaron por intentar **dar cuerda hacia atrás** al Mecanismo para devolverle la vida a su hija muerta. Es la mujer encapuchada de la taberna de Cogwick. Sus agentes, los **Sin Cuerda** (the Unwound: ladrones de tumbas con máscaras de latón), roban los sellos: con los siete puede invertir el Corazón de Ceniza, y entonces todos los muertos del valle se levantarán a la vez.
- **El protagonista.** Fue el último capitán de Lionsgate. Su sello fue el **primero** que robó Vell, como prueba: así lo despertó en las alcantarillas, sin memoria (capítulo 0). No es un superviviente, es un **renacido**. Pistas que se pueden sembrar: los esqueletos dudan a veces ante él, el chatarrero tararea la canción de la Orden y el sello de Aldric "está frío" al tocarlo.
- **Personajes que vuelven:**
  - el chatarrero, comerciante en cada capítulo, que sabe más de lo que dice (fue escudero en Lionsgate);
  - el tinker de Cogwick, que repara relojes;
  - el cura, que sabe calmar a los muertos;
  - Vell, que aparece y se va sin dejarse atrapar hasta el final.

## Actos y capítulos

Cada capítulo tiene un lugar principal (los eventos van en `places`) y, al final, revela (`reveal`) los lugares del siguiente.

### Acto 1: Cogwick. Escrito.

| Cap. | Título | Lugares | Qué pasa | Revela al final |
|---|---|---|---|---|
| 0 | Awakening | Alcantarillas (`drain` … `ratden`) | Despiertas sin memoria, conoces al chatarrero y matas a la rata alfa. | — |
| 1 | The Surface | Cogwick y catacumbas | El reloj parado, el sello de Aldric y su descanso (o su derrota). Final: llega un mensajero (los relojes de Gearford y Saltmere también se han parado) y aparece una máscara de latón con huellas hacia Whisperwood. | `gearford`, `saltmere`, `whisperwood` |

### Acto 2: el valle. Seguir a los Sin Cuerda.

| Cap. | Título | Lugar | Qué pasa | Enemigos nuevos | Revela |
|---|---|---|---|---|---|
| 2 | Whisperwood (**escrito**) | mapa `wood` (zoom de `whisperwood`) | El campamento de los Sin Cuerda en el bosque de las voces. Briar, la herbolaria, te explica qué son los sellos. Sallow, el jefe del campamento, al verte dice "otro de los suyos". Ver [Capítulo 2](#capítulo-2-whisperwood-escrito). | Lobo de niebla, fuego fatuo, ladrón y sepulturero Sin Cuerda, Sallow, roble podrido (jefe) | `ironhollow` |
| 3 | Ironhollow (**escrito**) | `ironhollow` (mapa `mines`) | En las minas, los Sin Cuerda obligan a los mineros a sacar hierro de ceniza para la llave de Vell. Hay que liberar a los mineros, y en el fondo está la tumba de un caballero ya despierto. | Topos de hierro, capataz Sin Cuerda, caballero minero (jefe) | `barrowfield` |
| 4 | Gearford (**escrito**) | mapa `city` (zoom de `gearford`) | En la ciudad fundición, el gremio de relojeros esconde el taller de Vell. Se descubre el Gran Mecanismo, que Vell es la encapuchada y qué quiere hacer con los sellos. | Autómatas de fundición, guardia del gremio | — (Saltmere ya está revelado) |
| 5 | Saltmere (**escrito**) | mapa `harbor` (zoom de `saltmere`) | Los sellos salen del valle en barco, hacia el norte. Hay que asaltar el barco de contrabando: se recuperan dos sellos, pero Vell ya tiene cinco. Ver [Capítulo 5](#capítulo-5-saltmere-escrito). | Cangrejos de sal, contrabandistas, el contramaestre Krell, el capitán ahogado (jefe) | — |
| 6 | Barrow Fields (**escrito**) | mapa `barrow` (zoom de `barrowfield`) | Los túmulos de la Orden: todas las tumbas están abiertas. La última lleva **tu nombre** y está vacía. Giro del acto 2: eres un renacido. El chatarrero lo confiesa: te reconoció en las alcantarillas. | Tumularios, caballeros de la Orden | `lionsgate` |

### Capítulo 2: Whisperwood (escrito)

- **El bosque.** Creció sobre los soldados rasos de la Orden, enterrados sin sello: por eso susurra. Briar, una herbolaria anciana, cuelga campanas de latón que los acallan. Los Sin Cuerda han cortado las campanas, y la niebla toma forma de lobo.
- **Lugares** (mapa `wood`, fondo `C1ForestBG.png`): linde (`woodedge`), cabaña del leñador (`woodhut`, el chatarrero comercia y alquila manta), claro de campanas (`bellgrove`), claro de Briar (`hermit`, tienda de hierbas), ciénaga (`mire`), campamento enmascarado (`maskcamp`, junto a un león de piedra) y corazón del bosque (`heartwood`, sin vuelta atrás).
- **Dame Wren**, caballera de la Orden (escudo con un pájaro), duerme bajo el gran roble. Sallow le ha arrancado el sello y el roble se ha podrido. Al devolverle el sello, su fantasma dice "te esperábamos".
- **Pistas sobre el protagonista** (nunca claras): conoce la marcha de la Orden que tararea el chatarrero, la niebla se aparta para él, Briar nota sus manos "frías como piedra", Sallow le llama "otro de los suyos" y Wren "te esperábamos". La nota del ahogado de la ciénaga: "Siete sellos. El primero ya camina".
- **Vell** se nombra solo por la inicial, en la carta de Sallow: "Todos los sellos a Ironhollow. El capataz forjará la llave. -V".
- **Misiones secundarias** (`questStart`/`questDone`):
  - *The lost woodcutter*: el chatarrero cuenta que Odo no ha vuelto; está escondido en un roble hueco del claro de campanas; de vuelta en la cabaña te da su hacha.
  - *Moonmoss*: Briar pide 3 musgos lunares (2 se recogen en la ciénaga y 1 sale donde mueren los fuegos fatuos); da pociones.
  - *Las campanas*: colgarlas (tirada de DEX) hace que Briar te regale la **Whisper bell**, y con ella el final del roble es sin combate.
- **Final.** En el corazón, Sallow está atrapado por las raíces: salvarlo (`spared_sallow`, tirada de FUE) o coger el sello. Luego el roble: devolver el sello con la campana (paz, `wren_peace`), sin ella (jefe a medias, 50 HP) o luchar (jefe entero, 70 HP). Acaba en el claro de Briar y revela `ironhollow`.

### Capítulo 3: Ironhollow (escrito)

- **Las minas.** Los Sin Cuerda obligan a los mineros a sacar hierro negro para la llave de Vell. Grist, el capataz, tiene la fundición atrancada y las lámparas cortadas.
- **Lugares** (mapa `mines`, fondo `C1MinesBG.png`): entrada (`gate`), campamento (`hollow`: Maud comercia y alquila litera, Dunstan forja hasta +2, o +3 al acabar su misión), galería de gas (`gasgallery`, peligro `poison`), pozo viejo (`shaft`), fundición (`smelter`, peligro `dark`), sala de escombros (`rubble`) y guarida (`lair`).
- **Maud** es la hermana de Tobb, atrapado en la galería con cinco mineros. **Dunstan**, herrero, pide 4 de mineral negro del pozo y a cambio forja con acero (+3).
- **Respirador** (tag FILTER): lo vende Maud; sin él, la galería envenena. **Casco minero** (tag LIGHT): se fabrica con lingotes negros y hace falta en la fundición.
- **Sir Harrow**, el caballero minero, no deja de preguntar por sus once hombres. Jefe de dos fases con pista propia (`bosses.harrow`). Tres salidas según flags: paz (hablarle, con el pico de Dunstan), a medias (60 HP) o entero (90 HP).
- **Misiones:** *Trapped in the gas* (Tobb, revela el conducto de la fundición), *Dunstan's pick* y *The blackiron key*.
- **Final.** Harrow da el **sello**; una línea de tiza en la pared: "Barrow Fields next. -V". Revela `barrowfield`. `nextChapter = 4` no existe aún, así que sale "To be continued...".

### Capítulo 4: Gearford (escrito)

Nivel esperado del jugador: 10–12 al entrar, 12–13 al salir. 130 eventos (`CHAPTER_4` en `C1Chapters.lua`; el grafo y los flags están en su cabecera).

- **La ciudad.** Gearford, la ciudad fundición, vive en el vado del río. Sus relojes se pararon a medianoche, como el de Cogwick. Los relojeros del gremio (la otra mitad de la Orden del León y el Engranaje) dicen que es "mantenimiento", pero han cerrado su sala y han llenado las calles de perros de latón. Bajo la sala del gremio está el **taller de Vell**. Lo esconde el gremio por miedo y por deuda, porque Vell fue su maestra.
- **Lo que se descubre (`knows_vell`).**
  - La encapuchada de la taberna de Cogwick es Vell.
  - En su diario está el Gran Mecanismo: la torre, el Corazón de Ceniza y los relojes que duermen a los muertos.
  - Quiere los siete sellos para dar cuerda hacia atrás y devolverle la vida a su hija, **Lisette**.
  - En el taller, Vell ha construido una autómata con la cara de Lisette: **la Doliente de latón** (*Brass Mourner*). Es la guardiana del taller y el jefe final del capítulo.
- **Lugares** (mapa nuevo `city`, zoom de `gearford`, en la hoja nueva `C1MapCity.png`; fondo nuevo `C1FoundryBG.png`):

  | id | Lugar | Qué hay | Hub | Peligro |
  |---|---|---|---|---|
  | `ford` | The Ford (puerta y puente) | Llegada, peaje y el chatarrero (tienda) | sí | — |
  | `kettle` | The Copper Kettle (posada) | Pell, el posadero: tienda (comida, pociones, Fur cloak y Frost charm) y cama. Misión del aprendiz | sí | — |
  | `forgerow` | Forge Row (calle de herreros) | Maestra Corra: forja hasta +3 y misión del carbón de escoria | sí | — |
  | `clocktower` | Ford Clock (torre del reloj parado) | Misión del reloj | sí | — |
  | `slagpits` | Slag Pits (escoriales) | Explorar, carbón de escoria, autómatas | sí | `heat` (COOL) |
  | `sluice` | The Sluice (esclusas bajo la ciudad) | El aprendiz perdido, explorar y la entrada trasera del gremio | sí | `cold` (WARM) |
  | `guildhall` | Guild Hall (sala del gremio) | Guardias, el Alcaide Coyle (jefe intermedio), los libros del gremio | sí | — |
  | `workshop` | Vell's Workshop (taller) | Diario de Vell, la Doliente (jefe) y el final. Sin vuelta atrás | no | `dark` en todo el taller (LIGHT: Lantern o el casco de minero del capítulo 3) |

- **NPC.** Pell (nuevo, posadero), la maestra Corra (nueva, herrera) y el chatarrero (vuelve, como en cada capítulo). El tinker de Cogwick solo aparece si está `tinker_done`, y reutiliza su sprite.
- **Misiones secundarias:**
  - *The lost apprentice*. A Nim, el aprendiz de Pell, se lo llevaron a las esclusas. Al rescatarlo (combate con sanguijuelas del río) te enseña la **puerta trasera del gremio**, una forma de entrar sin el alcaide. Recompensa: oro, EXP y Guild coat.
  - *Slag coal*. Corra pide 3 Slag coal de los escoriales (con calor). Recompensa: el Welder's mask (un casco con COOL), EXP y la confianza de Corra (`corra_trust`: forja hasta +3).
  - *The Ford Clock*. Hay que llevar 3 Brass gear (los sueltan los autómatas) y superar una tirada de INT para arreglar el reloj. Si está `tinker_done`, los trucos del tinker ayudan (INT 11 en vez de 13). Fallar cuesta 4 HP y se puede reintentar. "Look closer" deja una pista sobre Lisette. Recompensa: la **Winding key** (clave para el final en paz) y EXP.
- **Entrar al gremio (tres caminos):**
  1. Con la carta del tinker (`tinker_done`): pasas sin combate.
  2. Por la puerta trasera de las esclusas (`nim_saved`): sorteas al alcaide.
  3. Por la puerta principal: el alcaide Coyle es jefe intermedio. Llama guardias y se cura una vez.
  - Dentro, en los libros del gremio, una tirada de INT da `guild_books`: el gremio paga a "V." la deuda de su maestra en silencio.
  - En el sótano, un sargento y un perro de latón guardan la puerta del taller (`cellar_clear`, revela `workshop`).
- **El taller y el final:**
  - Todo el taller está a oscuras. En el banco, el diario de Vell (INT 10) da `read_journal`, aunque falle la tirada. `knows_vell` se pone en el final, al verla en la barcaza.
  - La Doliente tiene tres salidas:
    1. **Paz** (con la Winding key y `read_journal`): le das cuerda hasta que se para y te deja una caja de música (Brass locket). Sin combate y con `mourner_peace`.
    2. **A medias** (con la Winding key, pero sin el diario): lucha contra la Doliente debilitada.
    3. **Entera**: dos fases (en la segunda invoca perros de latón) y golpe cargado.
  - Después Vell aparece en la orilla, en una barcaza cargada de sellos: "El reloj de Saltmere es el siguiente". Se va río abajo. El protagonista no puede alcanzarla.
  - Si arreglaste el reloj, el Reloj del Vado da la una mientras Vell se va.
  - `chapter_end` con `nextChapter = 5` (todavía no existe: "To be continued..."). Revela `saltmere`.
- **Flags heredados que cambian cosas:**
  - `tinker_done`: la carta del gremio y ayuda en el reloj.
  - `harrow_peace` o `dunstan_done`: Corra conoce a Dunstan y forja +3 desde el principio.
  - `miners_freed`: en el vado, un minero de Ironhollow te reconoce y te regala pociones.
  - `spared_sallow`: Sallow, arrepentido, aparece en las esclusas y avisa de la trampa de la escalera trasera (AGI 9 en vez de 12).
  - `blessed`: Pell te da la cama gratis.
- **Enemigos nuevos** (ids 30–38, nivel 10–13; sprites en las celdas libres de `C1Enemies.png`):
  - 30 Brass hound: perro autómata, inmune a sangrado y veneno, con parálisis.
  - 31 Guild guard: escudo.
  - 32 Guild sergeant: el guardia con tinte.
  - 33 Slag crawler: quemadura, en los escoriales.
  - 34 River leech: sangrado, en las esclusas.
  - 35 Iron automaton: golpe cargado y Brass gear.
  - 36 Warden Coyle: jefe intermedio con refuerzos y curación. Comparte sprite con el guardia, con un tinte propio.
  - 37 Brass Mourner: jefe, 2 fases.
  - 38 Brass Mourner a medias: el mismo sprite.
  - Son 6 sprites nuevos.
- **Ítems nuevos:**
  - Misiones: Brass gear, Slag coal y Winding key.
  - Equipo:
    - Welder's mask (cabeza, COOL y 3 DEF; recompensa de Corra o 70 en su tienda).
    - Guild coat (cuerpo, 4 DEF y 2 MDEF; recompensa de Pell).
    - Piston hammer (dos manos, 7 DMG; lo vende Corra).
    - Brass locket (accesorio, 3 INT y 3 MDEF; solo en el final en paz).
  - Recetas: Brass gear (1 Copper ingot y 1 Iron ingot), Piston hammer, Welder's mask y Guild coat.
- **Música** (solo pistas que ya existen):
  - Lugares: ford y forgerow → Town; kettle → Tavern; clocktower → Camp; slagpits → Smelter; sluice → Sewers; guildhall → Crypt; workshop → Heart.
  - Jefes: Coyle → `boss`; la Doliente → Harrow.
- **Ids de eventos:**
  - 0–9: vado (llegada, peaje, chatarrero, minero).
  - 10–19: posada.
  - 20–29: Forge Row.
  - 30–39: reloj.
  - 40–49: esclusas.
  - 50–59: escoriales.
  - 60–79: gremio.
  - 80–98: taller.
  - 99: fin.
  - 100–139: combates.
  - 160–179: tiendas, forja y descanso.
  - 180–189: explorar.

### Capítulo 5: Saltmere (escrito)

Nivel esperado del jugador: 12–13 al entrar, 14–15 al salir. Unos 140 eventos (`CHAPTER_5` en `C1Chapters.lua`; el grafo y los flags están en su cabecera).

- **El puerto.** Saltmere vive de la sal y del mar. Su Reloj de Mareas, en el malecón, se paró a medianoche y le falta la campana. Bajo el reloj dormía el sello del **almirante Marrow**, de la Orden. Los Sin Cuerda se lo llevaron, y Marrow despertó ahogado y furioso. Ahora manda en el **Grey Gull**, el barco de contrabando de Krell que lleva los sellos de Vell al norte. Vell ya zarpó en un barco rápido con cinco sellos; en el Gull quedan dos.
- **Lugares** (mapa nuevo `harbor`, zoom de `saltmere`, en la columna 1 de `C1MapCity.png`; fondo nuevo `C1HarborBG.png`, el muelle al atardecer con el faro y el Gull):

  | id | Lugar | Qué hay | Hub | Peligro |
  |---|---|---|---|---|
  | `saltgate` | Salt Gate (puerta) | Llegada y el chatarrero (tienda) | sí | — |
  | `anchor` | The Drowned Anchor (posada) | Nessa: tienda (aceite, Lantern, Fur cloak, Frost charm, comida), cama y la misión de su hermano | sí | — |
  | `tideclock` | Tide Clock (reloj de mareas) | La placa de Marrow (INT) y la cripta con la Tide bell | sí | — |
  | `docks` | The Docks (muelles) | Brann (astillero: tienda y forja), el viejo Hobb (bote) y el muelle de Krell | sí | — |
  | `saltflats` | Salt Flats (salinas) | Cangrejos, la choza del salinero y explorar | sí | `heat` (COOL) |
  | `lighthouse` | Lighthouse (faro) | Espectros de sal y la lámpara | sí | `dark` (LIGHT) |
  | `caves` | Sea Caves (cuevas) | Tam, la cadena del ancla y explorar | sí | `cold` (WARM) |
  | `ship` | The Grey Gull (secreto) | Bodega, camarote de Marrow y el final. Sin vuelta atrás | no | — |

- **NPC.** Nessa (nueva, posadera), Brann (nuevo, carpintero de ribera y herrero), Hobb (nuevo, viejo contrabandista, padre de Nessa y de Tam) y el chatarrero.
- **Misiones secundarias:**
  - *Nessa's brother*. Tam espió el barco y lo tienen atado en las cuevas heladas (combate). Al rescatarlo te cuenta lo de la **cadena del ancla** (`chain_found`). Nessa da el Sapphire necklace, oro y EXP. Hobb, agradecido, rema gratis y cuenta la historia de Marrow.
  - *Crab shells*. Brann pide 3 Crab shell de las salinas (con calor). Da la Crabshell mail (cuerpo, 5 DEF y 1 MDEF) y su confianza (`brann_trust`: forja hasta +3). Con `corra_trust` del capítulo 4, Brann forja +3 desde el principio.
  - *The dark lighthouse*. Hay que limpiar la escalera de espectros (a oscuras) y llevar 2 Lamp oil. Da el Spyglass y EXP, revela el Gull en el mapa y Hobb ya puede remar hasta él.
- **Subir al Gull (tres caminos, sin vuelta atrás):**
  1. Por el muelle de Krell: el contramaestre Krell es jefe intermedio (se cura y llama refuerzos). Su lancha es ruidosa: en cubierta te esperan dos contrabandistas, pero la bodega está libre.
  2. En el bote de Hobb (con el faro encendido): gratis si salvaste a Tam o por 50 de oro.
  3. Por la cadena del ancla (`chain_found`, AGI 12; fallar cuesta 10 HP y se reintenta).
  - Por el bote o la cadena, en la bodega hay que abrir la caja en silencio (DES 11); fallar despierta a un degollador.
  - En la bodega: un sello y el manifiesto de Vell ("Cinco al norte en el barco rápido. Dos con el capitán").
- **El final.** Marrow, en el camarote, tiene tres salidas:
  1. **Paz** (Tide bell y `knows_marrow`, de la placa del reloj o de Hobb): tocas la campana, lo llamas por su nombre y se hunde en paz. Te deja su sable (Marrow's blade) y su sello (`marrow_peace`).
  2. **A medias** (con la campana, sin saber su nombre): lucha contra Marrow debilitado (95 HP).
  3. **Entero** (140 HP): golpe cargado (Undertow), llama marinos ahogados y segunda fase.
  - Los dos sellos (`seals_saved`). Las cartas de Marrow marcan rumbo norte. Si hubo paz, el Reloj de Mareas da la una. Si salvaste a Tam, Hobb y Tam vienen a buscarte.
  - `chapter_end` con `nextChapter = 6`: lleva a Barrow Fields.
- **Enemigos nuevos** (ids 39–46, nivel 12–15): Salt crab (escudo; suelta Crab shell), Smuggler (sangrado), Cutthroat (veneno, tinte), Drowned sailor (congelación), Bosun Krell (jefe intermedio, tinte), Salt wraith (el fuego fatuo con tinte; confusión), Captain Marrow (jefe, 2 fases) y Marrow a medias. Son 4 sprites nuevos: cangrejo, contrabandista, ahogado y Marrow.
- **Ítems nuevos:** Harpoon (una mano, 5 DMG y 1 DEX; Brann o receta), Marrow's blade (6 DMG y 2 AGI; solo en paz), Crabshell mail, Spyglass (accesorio, 2 DEX y 1 INT), Salted fish, Crab shell, Lamp oil, Tide bell y Order seal.
- **Música** (solo pistas que ya existen): anchor → Tavern; tideclock → Camp; saltflats → Mire; lighthouse → Crypt; caves → Sewers; ship → Heart; el resto, Town (la del fondo). Jefes: Krell → `boss`; Marrow → Harrow.
- **Ids de eventos:** 0–9 puerta, 10–19 y 160–172 posada, 20–29 y 140–164 y 191–195 muelles, 30–39 reloj, 40–45 salinas, 50–59 y 121–124 faro, 60–69 cuevas, 70–98 y 130 barco, 99 fin, 101–110 combates y 180–181 explorar.

### Capítulo 6: Barrow Fields (escrito)

Nivel esperado del jugador: 14–15 al entrar, 16–17 al salir. 138 eventos (`CHAPTER_6` en `C1Chapters.lua`; el grafo y los flags están en su cabecera).

- **El páramo.** Los túmulos de la Orden se abrieron todos en una sola noche: fueron los Sin Cuerda (Unwound). El **capataz Dask** cava hacia el King's Barrow para llevarse el sello de **Dame Isolde**, la Mariscal; sin él, "la puerta del norte sigue cerrada". Bajo el King's Barrow hay una tumba más nueva y vacía con el nombre del jugador: **el jugador es el último capitán de Lionsgate, renacido**. El chatarrero confiesa que fue su escudero y revela Lionsgate Keep.
- **Lugares** (mapa nuevo `barrow`, zoom de `barrowfield`, en la columna 0 de `C1MapBarrow.png`; fondo `C1BarrowBG.png` y fondos de interior por lugar con `backgrounds` del capítulo):

  | id | Lugar | Qué hay | Hub | Peligro |
  |---|---|---|---|---|
  | `gallows` | Gallows Cross (horca) | Llegada, el chatarrero (tienda) y el tablón de recompensas | sí | — |
  | `thornby` | Thornby (aldea) | Hale (herrero: tienda, forja y engarce) y la ronda nocturna | sí | — |
  | `lantern` | The Last Lantern (posada, `lanternBG`) | Tilda: tienda, cama y juegos de taberna (cartas, Veintiuna, Farkle y dardos) | sí | — |
  | `chapel` | Lion Chapel (capilla, `chapelBG`) | Marten, el rollo de la Orden (INT 13) y la oración | sí | — |
  | `fields` | The Barrows (túmulos) | Explorar y un túmulo sellado (ganzúas) | sí | — |
  | `peatbog` | Peat Bog (turbera) | Fuegos fatuos, hierro de turbera y el cuerpo del mensajero | sí | `poison` (FILTER) |
  | `digsite` | Unwound Dig (excavación) | La trinchera, la tienda de Dask y su cofre | sí | — |
  | `kingsbarrow` | King's Barrow (`barrowInBG`) | La sala funeraria y Dame Isolde. Sin vuelta atrás desde dentro | sí | `dark` (LIGHT) |
  | `lastbarrow` | The Last Barrow (secreto, `barrowInBG`) | La tumba vacía y el final | no | — |

- **NPC.** Tilda (nueva, posadera), Hale (nuevo, herrero de Thornby), Marten (nuevo, guardián de la capilla) y el chatarrero.
- **Misiones secundarias:**
  - *The night watch*. Tilda pide guardar la empalizada de Thornby una noche: tres oleadas de combate. Da la Watch lantern (accesorio, LIGHT), 60 de oro y EXP.
  - *Bog iron*. Hale pide 3 Bog iron de la turbera (con gas). Forja la Wightbane (una mano, 6 DMG y 2 STR) y da su confianza (`hale_trust`: forja hasta +3). Con `brann_trust` o `corra_trust`, Hale forja +3 desde el principio.
  - *Restless names*. Marten pide 3 Bronze plate de los caballeros caídos. Da el Lion tabard y EXP.
- **La excavación.** A la tienda de Dask se llega por la trinchera (combate), con ayuda de Sallow (si le perdonaste en el capítulo 2) o colándose (DES 12; fallar despierta a un zapador). Dask es jefe intermedio (se cura, llama zapadores y golpe cargado "Cave-in"). Suelta el Marshal's seal y la página del libro de cuentas (`knows_isolde`).
- **El final.** Dame Isolde, en la sala funeraria del King's Barrow, tiene tres salidas:
  1. **Paz** (Marshal's seal y `knows_isolde`, del rollo de la capilla o del libro de Dask): le devuelves el sello y la llamas por su nombre. Te deja su yelmo (Marshal's helm) (`isolde_peace`).
  2. **A medias** (con el sello, sin saber su nombre): lucha contra Isolde debilitada (120 HP).
  3. **Entera** (175 HP, desenvainando): golpe cargado, llama caballeros de la Orden y segunda fase (`isolde_fought`).
  - Después, el último túmulo: la tumba vacía (`knows_self`), la confesión del chatarrero (`squire_told`) y Lionsgate revelada en el mapa. Si hubo paz, sus caballeros vuelven a sus tumbas y el páramo se calla.
  - `chapter_end` con `nextChapter = 7`.
- **Enemigos nuevos** (ids 47–55, nivel 14–17): Barrow wight (congelación), Carrion crow (sangrado), Order knight (escudo), Bog crawler (veneno, el reptador con tinte), Corpse light (quemadura, el fuego fatuo con tinte), Unwound sapper (quemadura, el ladrón Sin Cuerda con tinte), Overseer Dask (jefe intermedio, tinte dorado), Dame Isolde (jefa, 2 fases) e Isolde a medias. Son 4 sprites nuevos: aparecido, cuervo, caballero e Isolde.
- **Ítems nuevos:** Wightbane, Order longsword (dos manos, 8 DMG y 1 DEF; Hale o receta con el Anvil), Barrow mail (cuerpo, 6 DEF), Lion tabard (5 DEF, 2 MDEF y 1 VIT), Marshal's helm (cabeza, 4 DEF, 1 MDEF y 1 STR; solo en paz), Watch lantern (accesorio, LIGHT, 1 VIT y 1 DEF), Barley bread, Peat tea, Lion's draught (poción: quita todos los estados y 25 HP; receta con el Mortar), Bronze plate, Grave dust, Bog iron, Ledger page y Marshal's seal.
- **Minijuegos:** tablón "Moor wardens" en la horca, engarce con Hale, cofre del túmulo sellado (`barrow_chest`) y de Dask (`dig_chest`), y los juegos de la posada (los de cartas y dados con un parroquiano de banca; los dardos contra Tilda).
- **Música** (solo pistas que ya existen): gallows y thornby → Town; lantern → Tavern; chapel y lastbarrow → Hermit; fields → Crypt (también la del fondo); peatbog → Mire; digsite → Camp; kingsbarrow → Heart. Jefes: Dask → `boss`; Isolde → Harrow.
- **Ids de eventos:** 0–7 y 210 horca; 20–29, 139–164 y 211 Thornby; 40–46 ronda nocturna; 10–19, 165–173, 200, 212 y 215–217 posada; 30–39 y 150–158 capilla; 50–54, 180 y 214 túmulos; 60–66 y 181 turbera; 70–79, 120–123 y 213 excavación; 80–93, 130 y 182 King's Barrow; 94–98, 131–132 y 99 el último túmulo; 104–110 y 121 combates.

### Capítulo 7: Lionsgate Keep (escrito)

Nivel esperado del jugador: 16–17 al entrar, 18–19 al salir. 155 eventos (`CHAPTER_7` en `C1Chapters.lua`; el grafo y los flags están en su cabecera).

- **La fortaleza.** Los fantasmas de la Orden siguen guardando Lionsgate y no reconocen a su capitán. El **rompedor Vosk** y sus Sin Cuerda cavan un túnel bajo la muralla interior para robar la **Lion key**, la única llave del Clockspire. Tres recuerdos (el estandarte, las cartas y el juramento) le devuelven al jugador su nombre en la silla del capitán. El **León de Bronce** guarda la puerta norte: con el escudo y el recuerdo se tumba (paz); si no, pelea. El chatarrero, su antiguo escudero, señala el camino a la torre.
- **Lugares** (mapa nuevo `keep`, zoom de `lionsgate`, en la columna 1 de `C1MapBarrow.png`; fondo `C1KeepBG.png` e interiores por lugar con `backgrounds` del capítulo):

  | id | Lugar | Qué hay | Hub | Peligro |
  |---|---|---|---|---|
  | `ridge` | Ridge Road | Llegada, el chatarrero (tienda) y el tablón de recompensas | sí | — |
  | `hollin` | Hollin's Hut (`lanternBG`) | Wenna: tienda, cama, su hijo Tobin y juegos de taberna (cartas, Veintiuna, Farkle y dardos) | sí | — |
  | `bailey` | Outer Bailey (patio) | La puerta interior, la brecha de Vosk, su cofre y explorar | sí | — |
  | `barracks` | Barracks (`cryptBG`) | Brannoc, el instructor fantasma, y sus tres pruebas | sí | — |
  | `armory` | Armory (`workshopBG`) | Gage: tienda, forja y engarce | sí | — |
  | `ramparts` | Ramparts (murallas) | La torre del faro (el estandarte), un cofre y explorar | sí | `cold` (WARM) |
  | `cistern` | The Cistern (`caveBG`) | Tobin, el nicho de las cartas y la escalera de la poterna | sí | `dark` (LIGHT) |
  | `captainhall` | Captain's Hall (`hallBG`) | El escudo, la silla del capitán y el paso a la puerta | sí | — |
  | `liongate` | The Lion Gate (secreto) | El León de Bronce y el final | no | — |

- **NPC.** Wenna (nueva, la de la cabaña), Gage (nuevo, armero fantasma), Brannoc (nuevo, instructor fantasma) y el chatarrero.
- **Misiones:**
  - *Lionsgate* (la principal) y *The captain's memory*: los tres recuerdos (`mem_banner`, `mem_letters`, `mem_oath` → `captain_memory`).
  - *Brannoc's trials*: acero (combate), piedad (perdonar; ser cruel la falla con `trial_cruel`) y juramento (recordar las palabras). Da la Warden plate.
  - *Wenna's boy*: rescatar a Tobin en la cisterna. Da las Ridge boots, 70 de oro y la poterna (`postern_known`).
  - *The cold forge*: llevarle 2 Steel ingot a Gage. Da su confianza (`gage_trust`: forja hasta +3). Con `hale_trust`, `brann_trust` o `corra_trust`, la tiene desde el principio.
- **Tres formas de entrar al salón:** la puerta interior (con las pruebas hechas), el túnel de Vosk (tras vencerlo) o la escalera de la poterna de la cisterna.
- **El final.** El León de Bronce, en la puerta norte:
  1. **Paz** (Lion shield y `captain_memory`): alzas el escudo y se tumba (`lion_peace`).
  2. **A medias** (con el escudo, sin el recuerdo): lucha contra el león a media fuerza.
  3. **Entera** (desenvainando): el león completo, con golpe cargado "Pounce" (`lion_fought`).
  - Después: la Lion key y el Lion's fang, el chatarrero señala el Clockspire (revelado en el mapa) y `chapter_end` con `nextChapter = 8`. Con las pruebas hechas, los caballeros te curan antes del combate. Si Isolde quedó en paz en el capítulo 6, se la recuerda en la silla del capitán.
- **Enemigos nuevos** (ids 56–64, nivel 16–19): Order ghost, Ghost archer (tinte), Gargoyle, Unwound breaker y Unwound bolter (tintes), Cistern leech (tinte), Breaker Vosk (jefe intermedio: carga "Battering ram" y llama rompedores) y el Bronze Lion (jefe) con su versión a media fuerza. Sprites nuevos: fantasma, gárgola y león (estos dos en la segunda hoja, `C1Enemies2.png`).
- **Ítems nuevos:** Lion's fang (una mano, 7 DMG, 1 STR y 1 AGI), Keep halberd (dos manos, 9 DMG), Warden plate (cuerpo, 7 DEF y 1 VIT), Ghost cloak (accesorio, WARM y 2 MDEF), Lion shield (accesorio, 3 DEF, 1 MDEF y 1 VIT), Ridge boots, Mutton stew, Goat cheese, Spirit tonic (40 de maná y quita la congelación), Stone shard y Lion key. Además, cuatro botas nuevas repartidas por las tiendas: Fur boots, Sealskin boots, Brass sabatons y Warden sabatons.
- **Minijuegos:** tablón en Ridge Road, engarce con Gage, cofres de Vosk y de la torre de la muralla, y los juegos de la cabaña (cartas, Veintiuna y dados con un parroquiano de banca; los dardos contra Wenna).
- **Música** (solo pistas que ya existen): ridge → Town; hollin → Tavern; bailey → Camp; barracks → Hermit; armory → Smelter; ramparts → Mines; cistern → Sewers; captainhall → Crypt; liongate → Heart. Jefes: Vosk → `boss`; el León → Harrow.

### Capítulo 8: The Clockspire (escrito)

Nivel esperado del jugador: 18–19 al entrar, 20–21 al salir. 160 eventos (`CHAPTER_8` en `C1Chapters.lua`; el grafo y los flags están en su cabecera).

- **La torre.** El Mecanismo está parado: los relojes del valle marcan las doce y los muertos se inquietan. Vell ha subido con los siete sellos. Tres **reguladores** (en el puente, los engranajes y el campanario) hay que darles cuerda para que la torre vuelva a latir; el tictac debilita a los Sin Cuerda. El **Iron Governor** atasca los engranajes y la **capitana Sorrel** guarda la esfera.
- **Lugares** (mapa nuevo `spire`, zoom de `clockspire`, en `C1MapSpire.png`; fondo `C1SpireBG.png` e interiores por lugar):

  | id | Lugar | Qué hay | Hub | Peligro |
  |---|---|---|---|---|
  | `frostroad` | Frost Road | Llegada, el chatarrero y explorar | sí | — |
  | `tickhollow` | Tickhollow (`lanternBG`) | Mirren: tienda, cama, los peregrinos, tablón y juegos de taberna | sí | — |
  | `oswinshop` | Oswin's Clocks (`workshopBG`) | Oswin: tienda, forja, engarce y las piezas | sí | — |
  | `pendulum` | Pendulum Bridge | El primer regulador, un cofre y explorar | sí | `cold` (WARM) |
  | `spiregate` | Spire Gate | La puerta del león (Lion key) y explorar | sí | — |
  | `gearworks` | Gearworks (`gearsBG`) | El Iron Governor, el segundo regulador y explorar | sí | `heat` (COOL) |
  | `archive` | The Archive (`guildBG`) | Quill y las notas de Vell | sí | — |
  | `bellchamber` | Bell Chamber (`gearsBG`) | El tercer regulador, la caja de música, un cofre y la escalera | sí | `dark` (LIGHT) |
  | `clockface` | The Clockface (secreto) | Vell, Sorrel y el final | no | — |

- **Misiones:** *The Clockspire* (principal), *Wind the spire* (los tres reguladores), *Frozen pilgrims* (3 fichas para Mirren: Hearth charm), *Oswin's cogs* (3 piezas: Clockhand y `oswin_trust`) y *Lisette's music box* (la caja para Quill: Vell's lens).
- **El final.** En la esfera, Vell escapa al norte con los sellos. Con la torre en marcha (los tres reguladores), Sorrel pelea a media fuerza; si no, entera. Con la caja de música y la historia de Lisette, Vell duda (`vell_doubt`, para el capítulo 9). Después se revela el norte y `chapter_end` con `nextChapter = 9`.
- **Música** (solo pistas que ya existen): frostroad → Town; tickhollow → Tavern; oswinshop → Hermit; pendulum → Mines (también la del fondo); spiregate → Camp; gearworks → Smelter; archive → Crypt; bellchamber → Gas; clockface → Heart. Jefes: Governor → `boss`; Sorrel → Harrow.

### Acto 3: el norte. El final.

| Cap. | Título | Lugar | Qué pasa | Enemigos nuevos | Revela |
|---|---|---|---|---|---|
| 7 | Lionsgate Keep (escrito) | `lionsgate` | Tu antigua fortaleza. Los fantasmas de tus caballeros te ponen a prueba, y en la sala del capitán está tu escudo. Si recuperas el recuerdo, la habilidad o el objeto de capitán te ayuda en el final. | Fantasmas de la Orden, el León de Bronce (jefe) | `clockspire` |
| 8 | The Clockspire (escrito) | `clockspire` | La torre del Mecanismo, ya parado a medias. Vell está ahí, pero escapa al norte con los sellos y el capitán de los Sin Cuerda te corta el paso. Desde arriba se ve el humo de Mount Cinder. | Engranajes vivos, el capitán Sin Cuerda (jefe) | `north` |
| 9 | The Shattered North (escrito) | mapa `north`: `frostpass`, `rimecaves`, `mirrorlake`, `steamvents`, `obsidian`, `emberfields` y `cinder` | Capítulo final y el más largo. Se cruza el hielo (paso, cuevas y lago helado) y luego el fuego (fumarolas, forja de obsidiana y campos de brasa). En la Forja, Vell funde la llave con los sellos. En Mount Cinder, el Corazón de Ceniza: Vell intenta darle cuerda hacia atrás. Combate final (Vell y su autómata) y decisión. | Lobos de escarcha, gólem de hielo, salamandras, herrero de obsidiana (jefe), Vell y el Coloso de latón (jefe final) | `cinder` (a mitad de capítulo) |

El juego tiene **10 capítulos, del 0 al 9** (decisión del usuario, 2026-12-22): el antiguo capítulo 10 (Mount Cinder) va dentro del 9.

### Finales (escrito, capítulo 9)

En la sala del Corazón de Ceniza (evento 136), tras vencer al Coloso, se elige. Cada final es un `chapter_end` con `ending` y `endingKind`, seguido de un epílogo que recorre el valle región a región según los flags de toda la partida, y la pantalla de créditos (`EndingUI`).

1. **Malo, "Ashen Dawn" (Alba de ceniza).** *Abatirla*: Vell, al morir, gira la llave al revés. Los muertos de Ashmoor despiertan; tu sello atasca el Corazón a medias y el sol se queda quieto al alba. Tú no vuelves a levantarte.
2. **Normal, "The Stopped Clocks" (Relojes parados).** *Romper el Corazón*: los relojes se paran para siempre y los muertos se quedan, ni dormidos ni furiosos. Vell se pierde en la oscuridad y a ti se te acaba la cuerda poco a poco.
3. **Bueno, "The Turning" (La Vuelta).** *Perdonarla*: Vell suelta la llave, Lisette se despide, el Corazón gira hacia delante, los siete caballeros descansan y Vell te devuelve tu sello. Tú vives.

Reglas:

- *Perdonarla* solo sale con `vell_heard` (`vell_doubt` del capítulo 8, tocar la caja de música o enseñar el dibujo de Lisette).
- Además necesita **5 de 17 flags de piedad**: `wren_peace`, `harrow_peace`, `miners_freed`, `mourner_peace`, `nim_saved`, `tam_saved`, `marrow_peace`, `isolde_peace`, `tobin_saved`, `lion_peace`, `pilgrims_done`, `spared_sallow`, `blessed`, `captain_memory`, `trial_mercy`, `march_rest` y `vell_trail`. Si no llegan, Vell te rechaza una vez (`forgive_failed`) y vuelves a la decisión.
- **Aliados** (`march_rest`, `spared_sallow`, `squire_told`, `hesk_done`): cada uno aparece en el Monte Ceniza; con 2 o más, el Coloso pelea debilitado.
- Con `vell_heard`, Vell no pelea; sin él, lucha junto al Coloso.
- El epílogo no tiene decisiones (el guardado se queda en la 136) y el Monte Ceniza no tiene peligro de zona.

### Flags que conviene arrastrar

- Del capítulo 1: `blessed` (cura), `tinker_done` (el tinker te ayuda en Gearford) y `has_seal` / Aldric en paz (un caballero aliado en Lionsgate).
- Del capítulo 2: `spared_sallow` (Sallow vuelve como aliado), `wren_peace` (Wren descansó sin combate), `knows_seals` y `tent_done` (leyó la carta de Vell).
- `miners_freed` (cap. 3), `knows_vell` (cap. 4), `seals_saved` (cap. 5), `knows_self` (cap. 6), `captain_memory` (cap. 7) y `vell_doubt` (cap. 8).

## Reglas para la historia

- Cada evento está en un lugar: `places = {id = {eventos...}}` en el capítulo, o `place` en la fase. Al llegar a un lugar nuevo, el log dice "New place".
- Un evento con `reveal = "id"` (o `{"id", ...}`) revela lugares sin visitarlos.
- Un lugar `secret` no sale como "?" junto a uno visitado: solo sale con `reveal` o al visitarlo.
