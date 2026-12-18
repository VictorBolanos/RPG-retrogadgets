---
name: rg-content
description: Data schemas and balance formulas for this Retro Gadgets RPG (BD.lua) - items and the effectTags mini-language, recipes, enemies, skills (active/passive trees), status effects, combat damage/hit/initiative, player and enemy sub-stats, EXP curve and level rewards, hunger/sleep. Use when adding or balancing items, enemies, skills, recipes or status effects.
---

# Contenido: BD, effectTags y fórmulas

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
- **`spr = {col, fila}`** apunta a `itemSprites.png`. La fila debe seguir la categoría (ver `rg-sprites`).
- **`name` es la clave** de todo: inventario, recetas y recompensas. Debe ser único, con mayúsculas exactas y solo ASCII.
- **Equipar.** `openFilteredInventoryForEquipment` filtra por el tipo y subtipo **del slot**: las manos solo aceptan `weapon/oneHanded`. ⚠ `twoHanded` (Greatsword) no se puede equipar en ninguna mano.

### Gramática de effectTags (una tag por elemento de la tabla)
**Equipamiento** (`Player:processEquipEffects`). Formato: `"N STAT"`, donde STAT es uno de:
`STR AGI DEX INT VIT DMG MATK DEF MDEF SPEED DODGE HIT CRIT HEALTHR MANAR MAXHEALTH MAXMANA`.
Las tags no reconocidas, como `"Ranged"`, se muestran como texto pero no tienen efecto.

**Consumibles** (`Player:useItem`):

| Tag | Efecto |
|---|---|
| `"N HP"` | `plusHealth(N)` |
| `"N MANA"` | ⚠ Llama a `plusMana`, que **no existe** y revienta el juego. Hay que implementar `Player:plusMana`. |
| `"N HUNG"` | Hambre + N, con tope en 100. |
| `"N SLEEP"` | Sueño + N, con tope en 100. |
| `"CLEANSE poison"` | Quita ese debuff. |
| `"CLEANSE ALL"` | Quita todos los debuffs. |
| `"APPLY regen 4"` | Añade N turnos del buff. |

⚠ **Nunca** juntes varias tags en un solo string (`"1 HP, 2 HUNG"`): cada elemento se busca con `match` y la mezcla da resultados erróneos. Usa siempre `{"1 HP", "2 HUNG"}`.

## Recetas (`BD.cons_recipes`, `BD.weapon_recipes`, `BD.armor_recipes`)
```lua
{ name = "Health Potion Recipe", ingredients = {"1 Glass jar", "1 Red herb"}, type = "potion", description = "..." }
```
- **Resultado**: es el `name` quitando `" Recipe"`, y **debe existir** como ítem.
- **Ingredientes**: formato `"N Nombre exacto"`, 2 o 3 por receta. La UI solo dibuja plantillas para 2 y 3 ingredientes.
- **Descubrimiento**: las descubre `Player:discoverRecipes`, y se ejecutan con `Player:executeRecipe`.

## Enemigos (`BD.enemies`; el `id` es el que se usa en el evento `combat`)
```lua
{ id = 1, name = "Weak rat", spriteRow = 0, level = 1,
  health = 15, maxHealth = 15, mana = 10, maxMana = 10,
  stats = { strength = 2, agility = 2, dexterity = 0, intelligence = 0, vitality = 1 },
  expReward = 8, goldReward = 5, itemDrops = {}, aiPattern = "basic_physical" }
```
- **`aiPattern`**: `basic_physical`, `balanced` o `smart_aggressive` (ver `Enemy:DecideAction`).
- **`spriteRow`** es la fila de `enemySprites.png` (16×16, frames 0 y 1). Las variantes de una especie pueden compartir fila y diferenciarse con un **tinte**, pero ahora `PrintCombatScreen` usa siempre `color.white`. Se podría añadir un campo `tint`.
- **`itemDrops`**: ver `Enemy:GetDrops` para el formato y la probabilidad antes de añadir drops.
- **Datos sin usar**: `BD.tier*_enemies` y `BD.bosses` tienen otro esquema y nada los lee. Si se migran, pásalos a este formato.

## Skills (`BD.skills`)
```lua
{ id = 1, name = "Power Strike", tree = "physical", treeColumn = 0, gridRow = 0,
  spriteX = 0, spriteY = 0, type = "active", manaCost = 5,
  description = "Powerful physical blow", requiredLevel = 1, requiredSkill = nil,
  damageMultiplier = 1.5, damageType = "physical", applyDebuff = nil }
-- pasiva: type = "passive", manaCost = 0, statBonus = { attack = 10 }
```
- **Árboles**: `tree` es `physical` (columna 0) o `magic` (columna 2). Cada `gridRow` debe ser único dentro de su árbol.
- **Orden de los ids**: la navegación arriba y abajo hace `id ± 1`, así que **los ids de un árbol deben ser consecutivos**. Además, la navegación horizontal salta a los ids 4 y 1, que están hardcodeados.
- **Descripción**: como mucho unos 45 caracteres (3 líneas de 15).
- **`applyDebuff`**: debe ser un estado que exista en `CombatSystem.StatusEffects`. ⚠ `"stun"` no existe.
- **Aprender**: la UI aprende la skill sin pasar por `Skill:LearnSkill`, así que las pasivas no aplican `statBonus`.
- **Usar en combate**: todavía no se puede. `CombatSystem:ExecutePlayerAction` ya admite `{type="skill", skillId=…}`; falta añadir la opción al menú de combate o leer `ScreenButton0/1`.

## Estados (`CombatSystem.StatusEffects`)
Cada estado es `{ type = "buff"|"debuff", sprite = {col, fila}, name, description, activeColor, grayColor }`, y su efecto está programado a mano en:
- `Player:updateSubStats` / `Enemy:updateSubStats`: los modificadores de stats.
- `Update(De)Buffs`: el daño por turno.
- `CanAct`: los turnos perdidos.
- `ExecutePlayerAction` y `Enemy:Attack`: los multiplicadores de daño.

| Buff | Efecto | Debuff | Efecto |
|---|---|---|---|
| regen | +8 HP por turno | bleeding | -5% de la vida máxima por turno |
| shield | -40% de daño recibido | poison | -8 HP por turno |
| strength | +40% ATK | burn | -12 HP por turno, -30% DEF |
| haste | +30% Dodge, +15% Crit | freeze | pierde el turno y recibe +40% de daño |
| focus | +50% Hit, +30% MATK | paralyze | 50% de perder el turno |
| berserk | +60% ATK, -40% DEF | confusion | 40% de golpearse a sí mismo |

**Un estado nuevo** necesita:
1. La entrada en `StatusEffects`.
2. El icono en `statusIcons.png`.
3. Añadirlo a las listas `buffNames`/`debuffNames` en `Utils:DrawPlayerStatusBar`. La barra solo tiene **6 huecos por tipo**: un séptimo necesita rediseñar el HUD.
4. Su lógica en los sitios de arriba.

El valor 999 de turnos significa permanente.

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
| hungerDecay, sleepDecay | 0.25·STR + 0.25·AGI. No se usan: el decaimiento real es de 1 fijo por turno. |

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
- **Ataque del jugador**: max(1, atk - def). Se multiplica por 0.6 si el enemigo tiene shield y por 1.4 si tiene freeze; luego se redondea hacia abajo. El jugador **siempre acierta** (no hay tirada de hit ni de crit en el ataque básico).
- **Ataque del enemigo** (`Enemy:Attack`): probabilidad de acierto = 75 + hit - dodge, limitada a 10–95.
- **Skills** (`Skill:UseSkill`): atk o matk × `damageMultiplier`, menos la defensa correspondiente, con posible crítico.
- **Al final de cada turno**: hambre -1 y sueño -1. Con hambre por debajo de 25 se pierde 1 HP; con hambre 0, 3 HP. Con sueño 0 el jugador se desmaya: pierde el 10% de la EXP y el sueño vuelve a 50.

**Progresión**
- EXP para el siguiente nivel: `floor(10 · 1.425^(nivel-1))`, con nivel máximo 20.
- Cada nivel da +2 puntos de stat y +1 punto de skill; cada 5 niveles, +2 extra.
- Los stats tienen tope en 99.
- Inventario: 24 tipos de ítem y 99 por pila.

## Checklist al añadir contenido
- [ ] **Nombres**: únicos, en ASCII y escritos igual en todas partes (búscalos con grep).
- [ ] **Sprites**: el sprite existe en la celda indicada (`rgsprite.py info`) y la fila corresponde a la categoría.
- [ ] **effectTags**: una por elemento y con gramática válida.
- [ ] **Balance**: compara el contenido nuevo con sus vecinos del mismo tier. Para un enemigo, calcula sus sub-stats y el daño esperado contra un jugador de nivel 1 a 3 (stats base iniciales en `Player:new`).
- [ ] **Referencias**: si el contenido aparece en un capítulo, el id o nombre usado allí coincide.
