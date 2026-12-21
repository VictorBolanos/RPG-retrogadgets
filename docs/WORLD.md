# El mundo de Brass & Bone (cartucho 1)

> **Borrador.** La geografía ya está en el mapa (`Scripts/Carts/Cart1/C1Map.lua`). La trama de los 3 actos se cerrará en el paso 5 (plan de actos y adaptación del capítulo 1). Contiene spoilers.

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

## Actos (borrador)

1. **Acto 1, Cogwick.** Las alcantarillas, el pueblo y las catacumbas (capítulos 0 y 1). Alguien ha robado el sello de la tumba de Aldric y los relojes del valle empiezan a pararse.
2. **Acto 2, el valle.** Whisperwood, Ironhollow, Gearford, Saltmere y Barrow Fields: se sigue el rastro de los ladrones de sellos y de los relojes parados. Cada lugar se revela con `reveal` cuando la historia lo nombra.
3. **Acto 3, Lionsgate Keep, The Clockspire y The Shattered North.** Se revelan al final del acto 2. El acto cruza el hielo del norte y acaba en el corazón de Mount Cinder: el motor que mueve los relojes del valle se alimenta del volcán. Giro: el protagonista es un renacido (lo que despertó en el desagüe no era del todo un superviviente).

## Reglas para la historia

- Cada evento está en un lugar: `places = {id = {eventos...}}` en el capítulo, o `place` en la fase. Al llegar a un lugar nuevo, el log dice "New place".
- Un evento con `reveal = "id"` (o `{"id", ...}`) revela lugares sin visitarlos.
- Un lugar `secret` no sale como "?" junto a uno visitado: solo sale con `reveal` o al visitarlo.
