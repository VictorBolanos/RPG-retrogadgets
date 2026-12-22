---
name: rg-content
description: Data schemas and balance formulas for this Retro Gadgets RPG (cartridge data, e.g. Scripts/Carts/Cart1/C1Data.lua, loaded into BD) - items and the effectTags mini-language, recipes, enemies, skills (active/passive trees), status effects, combat damage/hit/initiative, player and enemy sub-stats, EXP curve and level rewards, hunger/sleep. Use when adding or balancing items, enemies, skills, recipes or status effects.
---

# Contenido: BD, effectTags y fórmulas

**Dónde están los datos.** Son del cartucho: los del cartucho 1 están en `Scripts/Carts/Cart1/C1Data.lua` (tabla `C1Data`). Al meter el cartucho, `BD:Fill` los copia en `BD` (`Scripts/Data/BD.lua`, registro común), así que en el código se leen siempre como `BD.weapons`, `BD.skills`… y solo dentro de funciones. En esta skill, `BD.x` quiere decir "la tabla `x` de los datos del cartucho".

## Ítems (`BD.weapons`, `BD.armor`, `BD.consumables`, `BD.misc`)
```lua
{ name = "Sword", type = "weapon", subType = "oneHanded",
  effectTags = {"3 DMG"}, price = 100, description = "A basic sword.", spr = {3, 0} }
```
- **`type`**: `weapon`, `armor`, `consumable` o `misc`.
- **`subType`**:
  - Armas: `oneHanded` o `twoHanded`.
  - Armaduras: `head`, `body`, `feet` o `accesory` (con una sola s).
  - Consumibles: `potion` o `food`.
  - Misc: `""`.
- **`spr = {col, fila}`** apunta a `C1Items.png` (`BD.sheets.items`). La fila debe seguir la categoría (ver `rg-sprites`).
- **`name` es la clave** de todo: inventario, recetas y recompensas. Debe ser único, con mayúsculas exactas y solo ASCII.
- **Equipar.** `openFilteredInventoryForEquipment` filtra por el tipo y subtipo **del slot**. Un arma `twoHanded` (Greatsword) ocupa una mano y vacia la otra (`Player:equipItem`).
- **Forja (`BD.forge`).** `levels = {{count = 1, gold = 20}, {count = 2, gold = 40}, {count = 3, gold = 60}}` (unidades del material y oro de cada nivel), `materials = {iron = "Iron ingot", steel = "Steel ingot", leather = "Leather", cloth = "Linen", wood = "Wood"}`, `items = {Katana = "steel", ...}` (material de cada pieza) y `default = "iron"`. `Chapters:ForgeCost(nombre, nivel)` da `{item, count, gold}`. Una pieza nueva de acero, cuero, lino o madera hay que apuntarla en `items`. Cada nivel da +1 DMG a un arma o +1 DEF a una armadura de cabeza, cuerpo o pies; los accesorios no se forjan (`Player:CanForge`). El nivel va aparte, por nombre de ítem (`player.forge[nombre]`, se guarda en `data.forge`): no hay ítems nuevos, y todas las copias de un ítem comparten nivel. `processEquipEffects` suma el bonus (`Player:ForgeBonus`), y `SetForgeLevel` quita y vuelve a poner los efectos de las copias equipadas. En pantalla se ve como "Sword +2" (`Utils:ItemLabel`) y con el bonus al final de los efectos (`Utils:ItemEffects`). Lo abre el evento `forge` (ver `rg-dialogue`).
- **Ítems contra peligros de zona** (accesorios, fila 5 de `C1Items.png`): Fur cloak (`WARM`, `1 DEF`, (11,5)), Frost charm (`COOL`, `1 MDEF`, (12,5)), Lantern (`LIGHT`, (13,5); lo vende el chatarrero) y Reed mask (`FILTER`, (14,5); la vende Briar).

### Gramática de effectTags (una tag por elemento de la tabla)
**Equipamiento** (`Player:processEquipEffects`). Formato: `"N STAT"`, donde STAT es uno de:
`STR AGI DEX INT VIT DMG MATK DEF MDEF SPEED DODGE HIT CRIT HEALTHR MANAR MAXHEALTH MAXMANA`.
Las tags no reconocidas, como `"Ranged"`, se muestran como texto pero no tienen efecto.
**Tags de proteccion** (sin numero): `WARM`, `COOL`, `LIGHT` y `FILTER` protegen de los peligros de zona (`Chapters.HAZARDS`) mientras el ítem esta equipado (`Player:HasTag`, coincidencia exacta). Su traduccion va en `tagWords` de `Lang.lua`.
**Resistencias** (sin numero, `Player:StatusResist`): `"RESIST estado"` divide a la mitad la probabilidad de ese estado negativo y `"IMMUNE estado"` la deja en 0. Cuentan las del equipo y las de los sets.
**Armas elementales** (`CombatSystem:WeaponOnHit`): `"N% estado"` (por ejemplo `"15% burn"`) en un arma da un N% de causar el estado en cada ataque basico; los turnos, el efecto de golpe y el de estallido salen de `CombatSystem.WEAPON_ELEMENTS`. Porcentajes de la casa: 20 para veneno y sangrado, 15 para quemadura y confusion, 12 para paralisis y 10 para hielo (el que mas pega).
**Sets** (`set = "id"` en el ítem): `BD.sets[id] = {name, pieces = {casco, pechera, botas}, bonus = {[2] = {tags}, [3] = {tags}}}`. Los niveles se acumulan: con 3 piezas valen las tags del 2 y las del 3.

**Consumibles** (`Player:useItem`):

| Tag | Efecto |
|---|---|
| `"N HP"` | `plusHealth(N)` |
| `"N MANA"` | `plusMana(N)`, con tope en `maxMana` |
| `"N HUNG"` | Comida + N (`player.hunger`, 100 = lleno, 0 = hambriento), con tope en 100. En la ficha sale como "N FOOD" / "N COMIDA". |
| `"N SLEEP"` | Sueño + N, con tope en 100. |
| `"CLEANSE poison"` | Quita ese debuff. |
| `"CLEANSE ALL"` | Quita todos los debuffs. |
| `"APPLY regen 4"` | Añade N turnos del buff. |

⚠ **Nunca** juntes varias tags en un solo string (`"1 HP, 2 HUNG"`): cada elemento se busca con `match` y la mezcla da resultados erróneos. Usa siempre `{"1 HP", "2 HUNG"}`.

## Recetas (`BD.cons_recipes`, `BD.weapon_recipes`, `BD.armor_recipes`, `BD.misc_recipes`)
```lua
{ name = "Health Potion Recipe", ingredients = {"1 Glass jar", "1 Red herb"}, type = "potion", description = "..." }
```
- **Resultado**: es el `name` quitando `" Recipe"`, y **debe existir** como ítem.
- **Ingredientes**: formato `"N Nombre exacto"`, de 1 a 3 por receta. La UI tiene plantilla para 1, 2 y 3 ingredientes.
- **Listas**: `BD.recipeLists` junta las cuatro listas. `Player:discoverRecipes` y el guardado la recorren, así que una lista nueva **solo** hay que añadirla ahí.
- **Herramienta (`tool`)**: nombre de un ítem misc `subType = "tool"` que hay que llevar (no se gasta; `Player:hasTool`, y `executeRecipe` falla con "Tool needed: %s"). Pociones: Mortar; café y sopas: Cooking pot; colgantes y collares: Jeweler's kit; cuero, lino y Guild coat: Sewing kit; armas, metal, lingotes y Brass gear: Anvil; los batidos y la madera, sin herramienta. La receta guardada va por nombre, así que el campo llega solo a las partidas viejas.
- **Fundición (`misc_recipes`)**: 2 minerales dan 1 lingote (cobre, hierro, plata y oro), 1 lingote de hierro y 1 mineral de hierro dan 1 de acero, y 3 palos dan 1 madera.
- **Descubrimiento**: las descubre `Player:discoverRecipes`, y se ejecutan con `Player:executeRecipe`.

## Enemigos (`BD.enemies`; el `id` es el que se usa en el evento `combat`)
```lua
{ id = 1, name = "Weak rat", spriteRow = 0, level = 1,
  health = 15, maxHealth = 15, mana = 10, maxMana = 10,
  stats = { strength = 2, agility = 2, dexterity = 0, intelligence = 0, vitality = 1 },
  expReward = 8, goldReward = 5, itemDrops = {}, aiPattern = "basic_physical" }
```
- **`aiPattern`**: `basic_physical`, `balanced` o `smart_aggressive` (ver `Enemy:DecideAction`).
- **`spriteRow` y `spriteCol`** dan la celda del frame 0 en `C1Enemies.png` (`BD.sheets.enemies`, 16×16); el frame 1 es `spriteCol + 1`, y `spriteCol` vale 0 si no se pone.
  - **`sheet = 2`** dibuja el enemigo desde `C1Enemies2.png` (`BD.sheets.enemies2`), y entonces `spriteCol`/`spriteRow` cuentan en esa hoja. Sin `sheet`, la primera hoja. Lo leen `Enemy:new`, `Utils` (combate) y `BountyUI`.
  - Ocupación: col 0 → rata, murciélago, babosa, cucaracha (filas 0–3); col 2 → perro (fila 0), esqueleto (1) y araña (3).
  - Las variantes de una especie comparten celda y se distinguen con **`tint = {r,g,b}`** (Alpha Rat rojiza, Plague rat verdosa, Rabid dog verdoso, Grave rat gris, Crypt bat pálido, Tomb spider color hueso, Skeleton guard azulado).
- **Campos opcionales**: `attackName` (texto del log, por defecto "Attack"), `magicName`, `onHit = {status, chance, duration}` (estado al golpear, por ejemplo veneno), `immunity = {...}` e `initialBuffs = {...}` (permanentes, 999).
- **Ids actuales**: 1 Weak rat, 2 Rat, 3 Alpha Rat, 4 Sewer bat, 5 Green slime, 6 Giant roach, 7 Plague rat, 8 Sewer spider (evento 105).
  - **Capítulo 1**: 9 Stray dog (lvl 3; eventos 100 y 101), 10 Rabid dog (lvl 4, confusión; 101 y 104), 11 Skeleton (lvl 4, inmune a sangrado y veneno; 102, 103 y 104), 12 Bone knight (lvl 6, jefe con sprite propio en (4,1): shield inicial y congelación; 105), 13 Grave rat (lvl 3, veneno; 106), 14 Crypt bat (lvl 4, sangrado; 107), 15 Tomb spider (lvl 4, veneno; 104), 16 Skeleton guard (lvl 5, 34 HP; 108) y 17 Bone knight debilitado (mismo sprite, 40 HP, sin escudo ni congelación; 109, cuando el jugador le enseña el sello).
  - **Capítulo 2** (jugador esperado de nivel 5–6; sprites propios en `C1Enemies.png`): 18 Mist wolf (lvl 6, (6,0), congela 10%, inmune a sangrado y veneno; 100 y 101), 19 Bog wisp (lvl 6, (6,1), confusión 25%, inmune a sangrado y veneno; 102), 20 Unwound thief (lvl 6, (6,2), sangrado; 103 y 104), 21 Unwound digger (lvl 6, mismo sprite con `tint` de tierra, parálisis; 103), 22 Sallow (lvl 7, 52 HP, (8,0), `smart_aggressive`, sangrado; 104), 23 Rotting oak (lvl 8, 70 HP, jefe, (10,0), veneno; 105) y 24 Rotting oak a medias (50 HP, sin veneno; 106, cuando le devuelves el sello sin la campana).
- **Grupos**: el evento `combat` admite `enemyIds = {2, 4}` (hasta 3 caben en pantalla) o `enemyId = N`. Las recompensas de EXP, oro y drops se suman.
- **Habilidades de jefe (`abilities`, opcional).** Ver la cabecera "Habilidades de jefe" de `Enemy.lua`. Todas son opcionales y `uses` limita las veces:
  - `heal = {below, amount, uses, text}`: se cura `amount` (fraccion de la vida maxima) al bajar de `below`.
  - `summon = {id, chance, uses, max, text}`: llama a un refuerzo si hay hueco (3 enemigos como mucho). Los invocados (`summoned`) no dan EXP, oro ni drops, y actuan desde la ronda siguiente.
  - `charge = {chance, power, name, text}`: avisa un turno (`text`) y al siguiente golpea con `power` × daño y el nombre `name`.
  - `buff = {status, turns, chance}`: se pone un buff de `StatusEffects` si no lo tiene.
  - `phase2 = {below, text, buffs, ai, summon}`: una vez, al bajar de `below`; es una accion gratis (avisa, buffs permanentes, cambia la IA y puede invocar).
  - Orden en `Enemy:DecideAbility`: golpe cargado pendiente, fase 2, curacion, refuerzos, buff, cargar; si no, la IA normal. Las usan Sallow (22), Rotting oak (23) y el oak a medias (24).
- **`itemDrops`**: ver `Enemy:GetDrops` para el formato y la probabilidad antes de añadir drops.
- **Ítems del capítulo 2**: Whisper bell (accesorio, `3 MDEF`, `2 VIT`, (10,5); regalo de Briar por colgar las campanas) y Moonmoss (misc, (26,7); se entrega a Briar en la misión del musgo lunar).

## Skills (`BD.skills`)
```lua
{ id = 1, name = "Power Strike", tree = "physical", treeColumn = 0, gridRow = 0,
  spriteX = 0, spriteY = 0, type = "active", manaCost = 5,
  description = "Powerful physical blow", requiredLevel = 1, requiredSkill = nil,
  damageMultiplier = 1.5, damageType = "physical", applyDebuff = nil }
-- pasiva: type = "passive", manaCost = 0, statBonus = { attack = 10 }
```
- **Árboles** (`tree`, `treeColumn`): `physical` 0, `rogue` 1, `magic` 2, `control` 3, `survival` 4. Cada `gridRow` debe ser único dentro de su árbol. Patrón: fila 0 nivel 1, fila 1 pasiva nivel 4, fila 3 nivel 7, fila 2 nivel 10 y fila 4 la definitiva, de nivel 15, que requiere la de la fila 2 (ids 21–25: Titan Smash, Assassinate, Meteor, Time Stop, Rebirth). Las 5 filas visibles del árbol están llenas: una skill más necesita scroll.
  - **physical** (1–3, 8): daño físico, sangrado y Battle Cry.
  - **rogue** (9–12): Backstab (crítico +40), Light Feet (+6 dodge, +3 speed), Mug (roba oro), Venom Blade (veneno seguro).
  - **magic** (4–7): daño mágico, parálisis y quemadura.
  - **control** (13–16): Frost Bolt (congela 35%), Mana Flow (+4 manaRegen), Mind Fog (confusión a todos, sin daño), Dispel (quita buffs, incluidos los permanentes, y puede paralizar).
  - **survival** (17–20): First Aid (cura 35%), Iron Gut (perk), Second Wind (limpia debuffs + regen), Forager (perk).
- **Coste** (`skillCost`) y nivel (`requiredLevel`), por `gridRow`: fila 0 cuesta 1 (nivel 1), fila 1 cuesta 2 (nivel 4), fila 3 cuesta 3 (nivel 7), fila 2 cuesta 4 (nivel 10) y la definitiva (fila 4) cuesta 6 (nivel 15). Cada árbol completo cuesta 16 y los 5, 80. El jugador empieza con 2 puntos y gana 1 por nivel: unos 21 a nivel 20, así que da para un árbol entero y algo de otro. Hay que elegir. Lo usan `Skill:GetCost`, `CanLearnSkill`, `LearnSkill`, el gris del árbol, el "Cost: N pts" del panel (66,56) y la ventana "Learn for N pts?".
- **Campos opcionales de activas**: `target` (nil, `"all"`, `"self"`), `applyDebuff` + `debuffChance` (+ `debuffDuration` para cambiar los turnos de `DEBUFF_DURATIONS`), `applyBuff` + `buffDuration`, `bonusCrit` (% extra de crítico), `stealGold` (roba `floor(goldReward/2)`, una vez por enemigo, sin restar del botín), `dispel`, `healPercent` (% de la vida máxima) y `cleanse` (quita todos los debuffs propios).
- **Efecto en pantalla** (`vfx`, `vfxTint`): `vfx` es el nombre de un efecto de la tabla `VFX` de Utils (`Img/Effects/vfxSprites.png`): `slash`, `smash`, `stab`, `fire`, `bolt`, `ice` y `fog` se pintan sobre cada enemigo golpeado; `aura` y `heal`, en la franja propia encima del HUD (skills `target = "self"`). `vfxTint = {r,g,b}` tiñe el efecto (sin él, blanco = colores originales). Sin `vfx`, `SpawnSkillVfx` elige uno: `self` → `heal` si cura o `aura`; físico → `slash`; mágico → `fire`; el resto → `fog`.
  - Asignados: slash (1 Power Strike, 3 Spinning Slash), smash (21 Titan Smash), stab (9 Backstab; 11 Mug amarillo, 12 Venom Blade verde, 22 Assassinate rojo), fire (4 Fireball, 7 Flame Wave, 23 Meteor), bolt (6 Lightning Bolt), ice (13 Frost Bolt, 24 Time Stop), fog (15 Mind Fog, 16 Dispel), heal (17 First Aid) y aura (8 Battle Cry naranja, 19 Second Wind verde, 25 Rebirth amarillo).
  - Los tintes son de Resurrect 64: naranja `245,125,74`, amarillo `249,194,43`, verde `145,219,105` y rojo `232,59,59`.
  - Una skill activa nueva debe llevar `vfx`. Si es propia y cura, la etiqueta muestra `+N` en verde; si da un buff, su icono y nombre.
  - Una activa sin `damageMultiplier` y con objetivo enemigo tira el acierto igual y aplica solo sus efectos (`Skill:ApplySkillEffectOnly`).
- **Pasivas**: `statBonus` (se suma a `equipmentStatBonuss`), `statPercent = {attack = 15}` (porcentaje sobre el ataque o el `mAttack` base, antes de los buffs; lo suma `Player:PassivePercent` en `updateSubStats`: Brute Force y Sharp Mind) o `perk`, que se programa a mano y se consulta con `player:HasPerk("...")`. Perks: `iron_gut` (hambre y sueño bajan una ronda de cada dos, en `ApplyHungerSleepDecay`) y `forager` (los `"N HP"` de consumibles curan ×1.5, en `useItem`).
- **Navegación**: el DPad busca por `treeColumn` y `gridRow` (`FindSkillAt` / `FindNeighbourTreeColumn` en GameController), así que los ids pueden ir en cualquier orden.
- **Descripción**: como mucho unos 45 caracteres (3 líneas de 15).
- **`applyDebuff`**: debe ser un estado que exista en `CombatSystem.StatusEffects` (no hay `"stun"`; Lightning Bolt usa `paralyze`).
- **Requisitos**: `Skill:CanLearnSkill` exige toda la cadena de `requiredSkill` y la primera skill del árbol (`gridRow` 0), además del nivel y los puntos. El árbol pinta en gris con la misma función. Al cargar partida, una skill guardada sin sus previas se descarta y devuelve sus puntos.
- **Aprender**: la UI usa `Skill:CanLearnSkill` (si falla, explica el motivo en el log) y `Skill:LearnSkill`, que aplica el `statBonus` de las pasivas. Las pasivas no se equipan.
- **Usar en combate**: las activas equipadas salen en el menú de combate (`BuildCombatOptions`) y ScreenButton0/1 las lanzan (`UseCombatSkill`). Sin maná suficiente no se gasta el turno.
- **`target`**: `nil` = un enemigo (con varios vivos, se elige con la cruceta), `"all"` = todos los enemigos vivos, `"self"` = solo el lanzador (buffs).
- **Otros campos**: `debuffChance` (0–100, probabilidad de `applyDebuff`; por defecto siempre), `applyBuff` + `buffDuration` (buff al lanzador; el turno en que se lanza ya descuenta 1).

## NPCs y comerciantes (`BD.npcs`)
```lua
BD.npcs = { scavenger = { name = "Scavenger", spriteCol = 0, spriteRow = 0, gold = 60, sellRate = 0.25,
    stock = {{item = "Health Potion", price = 15, fixed = true, qty = 2}, {item = "Bread", price = 5, fixed = true, qty = 2},
             {item = "Katana", price = 40}, {item = "Lantern", price = 30, weight = 15}, ...} } }
```
- **Clave** (`scavenger`): es el id que usan los eventos (`npc = "..."`, `trader = "..."`).
- **Comerciantes**: `scavenger` (caps. 0 y 2), `tinker` (cap. 1), `briar` (cap. 2), `maud` y `dunstan` (cap. 3; Dunstan solo forja, `stock = {}`), `pell` y `corra` (cap. 4). El catálogo de cada uno está en `C1Data.lua`.
- **Sprite**: `spriteCol`/`spriteRow` en `Img/Carts/Cart1/Sprites/C1Npcs.png` (`BD.sheets.npcs`, 16×16); el frame 1 es `spriteCol + 1`.
- **`stock` es el catálogo** (pool), al precio indicado (no al `price` de BD). Los nombres deben existir en BD. Cada entrada:
  - `fixed = true`: siempre en el escaparate, con sus unidades (`qty`). **Cada comerciante tiene exactamente 2** (orden del usuario, 2026-12-22): los posaderos, poción y su comida (el chatarrero, 2 Health Potion y 2 Bread); los herreros, sus lingotes; y quien vende algo imprescindible lo lleva fijo (Reed mask de Briar, Respirator y Lantern de Maud, Welder's mask y Brass gear de Corra, Lamp oil de Nessa, Spire cog de Oswin).
  - El resto del catálogo es el fondo aleatorio: salen entre `Trader.MIN_RANDOM` y `MAX_RANDOM` (4-6) por peso. Cada catálogo tiene al menos 6 entradas no fijas. El equipo de protección de los peligros va con `weight = 15` para que salga más.
  - `weight` (10 por defecto): probabilidad de salir en el escaparate.
  - `qty`: unidades por reposición. Por defecto, 1 armas y armaduras, 3 consumibles y 4 el resto (los consumibles fijos llevan `qty = 2`).
- **Escaparate** (`Trader:GetShop`): vive en `gameState.shops[id] = {at, ch, v, items = {nombre = unidades}}` y se guarda con la partida. Se repone al abrir la tienda solo si han pasado `Trader.RESTOCK_SECONDS` (600, **10 minutos de juego**) desde la última vez. `gameState.clock` cuenta los segundos jugados (GameController, en `update()`), y se guarda como `data.clock`. Ni cambiar de capítulo (o volver a uno anterior), ni descansar, ni entrar y salir reponen. Un escaparate sin `v = Trader.SHOP_VERSION` (guardados viejos) se repone al abrirlo. Lo agotado sigue en la lista, oscuro y con aspa; comprarlo da "%s is sold out.".
- **Venta del jugador** (`Trader:GetSellPrice`): `max(1, floor(price * sellRate))`, pero nunca igual o más que lo que el NPC cobra por ese ítem (si está en su catálogo). Los ítems con `price` 0 no los compra. Lo equipado no sale (no está en el inventario). Lo que vendes no pasa a su escaparate.
- **Oro**: el NPC empieza con `gold`, gana lo que le compras y paga lo que le vendes; no puede pagar más de lo que tiene. El actual vive en `gameState.npcGold[id]` y se guarda con la partida. Al reponer, si tiene menos de su `gold` inicial, recupera la mitad de ese inicial (sin pasarse).

## Estados (`CombatSystem.StatusEffects`)
Cada estado es `{ type = "buff"|"debuff", sprite = {col, fila}, name, description, activeColor, grayColor }`, y su efecto está programado a mano en:
- `Player:updateSubStats` / `Enemy:updateSubStats`: los modificadores de stats.
- `Update(De)Buffs`: el daño por turno.
- `CanAct`: los turnos perdidos.
- **Duración:** los estados de daño (bleeding, poison, burn) y los buffs bajan un turno al final de cada ronda. Los que quitan turnos (`CombatSystem.TURN_STATUSES`: freeze, paralyze y confusion) bajan cuando el afectado va a actuar: freeze y paralyze en `CanAct`, y confusion al actuar (`ConsumeTurn`). Así, un freeze de 1 turno siempre cuesta un turno, aunque el afectado ya hubiera actuado en esa ronda.
- **Freeze** no se acumula (se queda el más largo). Quien acaba de perder un turno por freeze no puede volver a congelarse en esa misma ronda (`thawed`, que se borra al final de la ronda; el log dice "%s is still thawing"). Así nadie queda bloqueado en cadena.
- Al ganar o huir, el jugador pierde freeze, paralyze y confusion (`ClearTurnStatuses`). Los estados de daño siguen.
- `ExecutePlayerAction` y `Enemy:Attack`: los multiplicadores de daño.

| Buff | Efecto | Debuff | Efecto |
|---|---|---|---|
| regen | +10% de la vida máxima por turno (mín. 3) | bleeding | -6% de la vida máxima por turno (mín. 1) |
| shield | -40% de daño recibido | poison | -8% de la vida máxima por turno (mín. 2) |
| strength | +40% ATK | burn | -10% de la vida máxima por turno (mín. 3), -30% DEF |
| haste | +30% Dodge, +15% Crit | freeze | pierde el turno y recibe +40% de daño |
| focus | +50% Hit, +30% MATK | paralyze | 50% de perder el turno |
| berserk | +60% ATK, -40% DEF | confusion | 40% de golpearse a sí mismo |

**Un estado nuevo** necesita:
1. La entrada en `StatusEffects`.
2. El icono en `statusIcons.png`.
3. Añadirlo a las listas `buffNames`/`debuffNames` en `Utils:DrawPlayerStatusBar`. La barra solo tiene **6 huecos por tipo**: un séptimo necesita rediseñar el HUD.
4. Su lógica en los sitios de arriba.

El valor 999 de turnos significa permanente y no se descuenta. El daño por turno sale de `CombatSystem:DotDamage`, que usan el jugador y los enemigos.

## Fórmulas

**Sub-stats del jugador** (`Player:updateSubStats`; equip = `equipmentStatBonuss`)

| Sub-stat | Fórmula |
|---|---|
| attack | STR + 0.5·AGI + equip |
| mAttack | INT + 0.5·DEX + equip |
| defense | VIT + equip |
| mDefense | VIT + 0.5·INT + equip |
| speed | AGI + 0.5·DEX |
| dodge | 0.5·AGI + 0.5·DEX |
| hit | DEX |
| crit | 0.5·STR + 0.5·DEX |
| healthRegen | 0.5·VIT |
| manaRegen | 0.5·INT |
| hungerDecay, sleepDecay | 0.25·STR + 0.25·AGI (+ equipo). Probabilidad (×4 %, tope 60 %) de que la comida o el sueño no bajen ese turno (`ApplyHungerSleepDecay`). |

**Sub-stats del enemigo** (`Enemy:updateSubStats`; son otras fórmulas)

| Sub-stat | Fórmula |
|---|---|
| attack | 2·STR |
| mAttack | 2·INT |
| defense | floor(1.5·VIT + 0.5·STR) |
| mDefense | floor(1.5·VIT + 0.5·INT) |
| speed | AGI |
| dodge | min(80, 0.8·AGI) |
| hit | min(80, 0.8·DEX) |
| crit | min(25, 0.25·DEX) |

**Combate** (`CombatSystem:ExecuteTurn`)
- **Iniciativa**: speed + random(0..10). El jugador gana los empates.
- **Mitigación** (`CombatSystem:Mitigate`): daño = max(1, atk² / (atk + def)). La defensa reduce en proporción y nunca anula el golpe (con atk = def, la mitad). La usan el ataque básico, `Enemy:Attack` (físico y mágico) y las skills. Sustituye a la vieja resta atk - def, que dejaba a los enemigos en 1 de daño a mitad de juego y a los jefes finales casi inmortales.
- **Ataque del jugador**: `Mitigate(atk, def)`. Se multiplica por 0.6 si el enemigo tiene shield y por 1.4 si tiene freeze; luego se redondea hacia abajo. El jugador **siempre acierta**, y puede hacer crítico (x2) con probabilidad `crit`.
- **Ataque del enemigo** (`Enemy:Attack`): probabilidad de acierto = 75 + hit - dodge, limitada a 10–95.
- **Skills** (`Skill:UseSkill`): `Mitigate(atk o matk × damageMultiplier, defensa correspondiente)`, con posible crítico.
- **Defend**: el jugador recibe la mitad de daño de los enemigos durante esa ronda (también de los que actúan antes que él) y gana `max(2, floor(maxMana·0.1))` de maná.
- **Flee**: probabilidad = 50 + 5·(speed del jugador − speed media de los enemigos vivos), limitada a 10–90 (`CombatSystem:FleeChance`). Solo sale en el menú si el evento tiene `onFlee`; los jefes no lo llevan. Si falla, se pierde el turno.
- **Regeneración de maná**: al final de cada ronda, `max(1, floor(manaRegen/2))`.
- **Regeneración de vida fuera de combate**: en cada evento, `max(1, floor(healthRegen/2))`, solo con hambre ≥ 25.
- **Al final de cada turno**: comida -1 y sueño -1 (salvo que lo salve `hungerDecay` / `sleepDecay`). Con hambre por debajo de 25 se pierde 1 HP; con hambre 0, 3 HP. Con sueño 0 el jugador se desmaya: pierde el 10% de la EXP y el sueño vuelve a 50.

**Progresión**
- EXP para el siguiente nivel: `floor(6 · nivel² + 28)`, con nivel máximo 20 (acumulada: nivel 5 ≈ 290, nivel 10 ≈ 1950, nivel 20 ≈ 15300).
- **Nivel esperado al empezar cada capítulo** (0 a 9): 1, 3, 5, 7, 9, 11, 12, 14, 15 y 17; el final llega cerca de 19. Las EXP de enemigos, misiones y recompensas están afinadas para eso: si cambias recompensas, comprueba que no se sale de la curva. Los enemigos se calibraron con la mitigación para que un combate normal cueste un 30–40% de la vida al nivel esperado y un jefe entre el 50% y más del 100% (sin contar skills, Defend ni pociones).
- Cada nivel da +2 puntos de stat y +1 punto de skill; cada 5 niveles, +2 de stat extra. La partida empieza con 2 puntos de skill.
- Cada nivel también da +5 de vida máxima y +3 de maná máximo, y cura del todo (`Player:addExp`, que devuelve los niveles subidos).
- Los stats tienen tope en 99.
- Inventario: 30 tipos de ítem (`Player.MAX_SLOTS`) y 99 por pila.

## Idiomas

- Los nombres, descripciones y ataques van en inglés en los datos.
- Su versión en castellano va en `CNLang.lua`: nombres ≤15 caracteres, y la tienda corta a 14.
- Las effectTags se traducen palabra a palabra con `Lang:Tags` (la tabla `tagWords` de `Lang.lua`). Si añades una palabra nueva a una tag, añádela también allí.

## Checklist al añadir contenido
- [ ] **Nombres**: únicos, en ASCII y escritos igual en todas partes (búscalos con grep).
- [ ] **Sprites**: el sprite existe en la celda indicada (`rgsprite.py info`) y la fila corresponde a la categoría.
- [ ] **effectTags**: una por elemento y con gramática válida.
- [ ] **Balance**: compara el contenido nuevo con sus vecinos del mismo tier. Para un enemigo, calcula sus sub-stats y el daño esperado contra un jugador de nivel 1 a 3 (stats base iniciales en `Player:new`).
- [ ] **Referencias**: si el contenido aparece en un capítulo, el id o nombre usado allí coincide.

## Añadidos del capítulo 3

- Enemigos 25-29: Iron mole, Gas crawler, Foreman Grist (invoca al 21, carga, fase 2 `strength`), Sir Harrow (90 HP, cura, carga, fase 2 invoca al 25) y Sir Harrow a medias (60 HP).
- Ítems: Pickaxe, Miner's helm (LIGHT), Respirator (FILTER), Blackiron ore/ingot y Harrow's seal, con recetas. NPCs `maud` (tienda) y `dunstan`.
- Estados válidos de buff: regen, shield, strength, haste, focus, berserk.

## Añadidos del capítulo 4

- Enemigos 30-38 (nivel 10-13): Brass hound (parálisis, inmune a sangrado y veneno), Guild guard (buff shield), Guild sergeant (tinte, sangrado), Slag crawler (quemadura), River leech (sangrado), Iron automaton (carga, suelta Brass gear), Warden Coyle (jefe: cura una vez, llama al 31 dos veces), Brass Mourner (jefa, 110 HP: carga y fase 2 que invoca al 30) y Brass Mourner a medias (75 HP).
- Ítems: Piston hammer (dos manos, 7 DMG), Welder's mask (cabeza, 3 DEF y COOL), Guild coat (cuerpo, 4 DEF y 2 MDEF), Brass locket (accesorio, 3 INT y 3 MDEF), Brass gear, Slag coal y Winding key, con recetas (Brass gear: 1 Copper ingot y 1 Iron ingot).
- NPCs `pell` (posadero: pociones, comida, Fur cloak y Frost charm) y `corra` (herrera: Piston hammer, Welder's mask, lingotes y Brass gear).

## Añadidos de los minijuegos (2026-12-22)

- **Recetas:** `yield` (unidades que da, 1 por defecto; `Player:hasRoomFor` comprueba el hueco). Las recetas con `tool` Anvil, Mortar o Sewing kit abren el minijuego de artesania (`Craft.lua`): perfecto o bueno da +1 unidad en pociones y comida, perfecto da +1 en materiales y un nivel de forja gratis (hasta +3) en armas y armaduras.
- **Gemas** (`BD.gems = {Ruby = "2 STR", ...}`): una por arma o armadura, en `player.gems[item] = gema` (`data.gems`). `Player:GemTag` suma su tag a los del ítem.
- **Pesca** (`BD.fishing`): `spots = {{id, name, fish = {3 especies}, junk = {{"Item", peso}}}}` y `fish[nombre] = {weight, size = {min, max} cm, speed, rest = {a, b}}`. El record va en `gameState.fishLog` (`data.fish`).
- **Botin** (`BD.loot[id] = {gold = {min, max}, rolls = N, always = {{"Item", n}}, items = {{item, weight, qty = {min, max}}}}`) para cofres (`Loot.lua`). Ganzua: ítem misc `Lockpick` (receta Anvil, `yield = 3`).
- **Recompensas** (`BD.bounties[tablon] = {title, list = {{id, enemy = nombre, count, gold, exp}}}`): cuenta las muertes por nombre (`gameState.kills`, `data.kills`) desde que se acepta (`gameState.bounties[id]`, -1 = cobrada).

## Añadidos del capítulo 7 (Lionsgate Keep)

- **Botas** (`feet`): Fur boots (2 DEF, WARM; Maud), Sealskin boots (2 DEF, 2 AGI; Brann), Brass sabatons (4 DEF; Corra), Warden sabatons (5 DEF, 1 VIT; Gage) y Ridge boots (3 DEF, 1 AGI; recompensa de una misión del capítulo 7). En `BD.forge.items`, las Warden sabatons van con acero y las de piel y foca con cuero.
- Enemigos con sprite propio en la segunda hoja (`sheet = 2`): Gargoyle y Bronze Lion (dos entradas, la segunda a media fuerza). Con tinte: Ghost archer, Unwound breaker, Unwound bolter, Cistern leech y Breaker Vosk (jefe con carga).
- NPCs `wenna` (posadera de la cabaña), `gage` (armero: forja y engarce) y `brannoc` (instructor, sin tienda).

## Sets de armadura y armas elementales (2026-12-22)

| Set | Piezas (tienda) | 2 piezas | 3 piezas |
|---|---|---|---|
| `fur` (Fur set) | Fur hood (2 DEF, WARM), Fur coat (4 DEF, WARM, RESIST freeze), Fur boots (Maud) | RESIST freeze | IMMUNE freeze, 2 VIT |
| `sealskin` | Sealskin hood (2 DEF, 1 AGI, RESIST poison), Sealskin vest (3 DEF, 2 AGI, RESIST poison), Sealskin boots (Brann) | 3 DODGE | IMMUNE poison, FILTER, 2 SPEED |
| `brass` | Brass helm (3 DEF, RESIST burn), Brass cuirass (6 DEF, RESIST burn), Brass sabatons (Corra) | COOL | IMMUNE burn, 2 STR |
| `warden` | Warden helm (4 DEF, 1 MDEF, RESIST confusion; Gage), Warden plate (recompensa), Warden sabatons (Gage) | RESIST paralyze, 2 MDEF | IMMUNE paralyze, IMMUNE confusion, LIGHT, 1 STR |
| `cinder` | Cinder helm (5 DEF, 1 MDEF; Brask), Cinder plate (9 DEF, 1 VIT; cofre de la forja), Cinder greaves (5 DEF, 1 AGI; Brask o receta) | COOL, 1 STR | IMMUNE burn, RESIST freeze, 2 VIT |

Armas elementales: Viper knife (3 DMG, 1 DEX, 20% poison; Briar), Ember sword (6 DMG, 15% burn; Corra), Barbed spear (6 DMG, 1 DEX, 20% bleeding; Brann), Hex rod (3 DMG, 3 INT, 15% confusion; Hale), Spark mace (8 DMG, 12% paralyze; Gage) y Rime axe (dos manos, 10 DMG, 10% freeze; capitulo 8). Forja: las de metal con acero y la Hex rod con madera.

## Añadidos del capítulo 8 (The Clockspire)

- Armas: Clockhand (una mano, 8 DMG, 2 DEX; recompensa de Oswin) y Winder's maul (dos manos, 11 DMG, 1 STR; Oswin o receta con el Anvil: 3 Steel ingot y 2 Spire cog). Armadura: Clockwork mail (cuerpo, 8 DEF, 1 AGI, RESIST bleeding). Accesorios: Vell's lens (LIGHT, 2 INT) y Hearth charm (WARM, 1 VIT, RESIST freeze). Comida: Pilgrim bread y Hot cider (CLEANSE freeze; receta con la Cooking pot). Misc: Spire cog, Pilgrim token y Music box. Forja: Clockhand, Winder's maul y Clockwork mail con acero.
- Enemigos (ids 65-73, nivel 18-20): Living gear y Captain Sorrel con sprite propio (`sheet = 2`); con tinte Spire warden, Rime crow, Unwound sentry, Unwound winder, Bell wraith e Iron Governor (jefe: llama engranajes vivos y carga "Gear crush"). Sorrel tiene una entrada a media fuerza (73) para cuando la torre ya late (`spire_wound`).
- NPCs `mirren` (posadera), `oswin` (relojero: tienda, forja y engarce) y `quill` (escribano autómata, sin tienda). Tablón `spire`, botines `spire_chest` y `bell_chest`.

## Añadidos del capítulo 9 (The Shattered North)

- Armas: Ashbrand (una mano, 11 DMG, 10% burn, 2 STR; recompensa de Brask, arma elemental) y Obsidian glaive (dos manos, 13 DMG, 1 STR, 1 DEX; Brask). Accesorios: Wolfskin mantle (WARM, 2 AGI; recompensa de Hesk) y Order sigil (2 STR, 2 VIT, RESIST paralyze; recompensa). Set `cinder` (tabla de sets).
- Consumibles: Vent egg (comida, 20 HP, 35 HUNG, CLEANSE freeze) y Ember salve (poción, 35 HP, CLEANSE burn; receta con el Mortar). Peces del sitio `icehole`: Ice char, Glass perch y Lake king. Materiales y objetos de misión: Frost pelt, Order badge, Rimeglass heart, Brask's hammer, Child's drawing y Salamander scale.
- Enemigos (ids 74-85, nivel 21-26; **el 81 no existe**, la búsqueda va por `id`): Ice golem, Salamander, Obsidian Smith, Brass Colossus (82 a toda fuerza, 83 debilitado) y Vell (84) con sprite propio (`sheet = 2`); con tinte Frost wolf, Frozen knight, Ember wisp, Unwound stoker y Cinder hound (85, lo invoca el Coloso).
- NPCs `hesk` (trampero: tienda y cama), `yrsa` (baños: tienda, cama y dardos) y `brask` (herrero manco: tienda, forja y engarce). Tablón `north`, botines `rime_chest` y `forge_chest`.
