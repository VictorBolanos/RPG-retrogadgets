# GRAPH - mapa compacto del proyecto (generado por tools/build_graph.py; no editar a mano)

Lee esto al empezar en vez de abrir archivos enteros. Funciones con linea y llamadas: `FUNCTIONS.md`
(busca con grep). Eventos, saltos y flags de cada capitulo: `CHAPTERS.md`. JSON: `graph.json`.
Historia y spoilers: solo en `docs/WORLD.md`.

## Archivos

| Archivo | Lineas | Funciones | require |
|---|---|---|---|
| `GameController.lua` | 3313 | 114 | Utils.lua, Player.lua, Skill.lua, Enemy.lua, Chapters.lua, CombatSystem.lua, BD.lua, Trader.lua, Cartridge.lua, Lang.lua, WorldMap.lua, Sound.lua, Minigame.lua, Craft.lua, MinigameUI.lua, FishLogUI.lua |
| `Scripts/Carts/Cart1/C1Chapters.lua` | 5527 | 0 |  |
| `Scripts/Carts/Cart1/C1Data.lua` | 2625 | 0 |  |
| `Scripts/Carts/Cart1/C1Lang.lua` | 1318 | 0 |  |
| `Scripts/Carts/Cart1/C1Main.lua` | 182 | 2 | C1Data.lua, C1Chapters.lua, C1Lang.lua, C1Map.lua |
| `Scripts/Carts/Cart1/C1Map.lua` | 216 | 0 |  |
| `Scripts/Core/Bounty.lua` | 95 | 7 | BD.lua, Lang.lua, Sound.lua |
| `Scripts/Core/Cartridge.lua` | 153 | 11 | BD.lua, Chapters.lua, Lang.lua, WorldMap.lua, Sound.lua, C1Main.lua |
| `Scripts/Core/Chapters.lua` | 1019 | 38 | Enemy.lua, BD.lua, Lang.lua, WorldMap.lua, Sound.lua |
| `Scripts/Core/CombatSystem.lua` | 508 | 15 | Lang.lua, Sound.lua, Skill.lua |
| `Scripts/Core/Craft.lua` | 267 | 17 | Lang.lua, Sound.lua |
| `Scripts/Core/Enemy.lua` | 594 | 22 | BD.lua, Lang.lua, Sound.lua, CombatSystem.lua |
| `Scripts/Core/Lang.lua` | 546 | 10 |  |
| `Scripts/Core/Loot.lua` | 227 | 16 | BD.lua, Lang.lua, Sound.lua |
| `Scripts/Core/Minigame.lua` | 465 | 24 | BD.lua, Lang.lua, Sound.lua, Trader.lua, TavernGames.lua, Loot.lua, Bounty.lua, Craft.lua |
| `Scripts/Core/Player.lua` | 929 | 46 | Utils.lua, BD.lua, Lang.lua, Sound.lua, CombatSystem.lua |
| `Scripts/Core/Skill.lua` | 348 | 16 | BD.lua, Lang.lua, CombatSystem.lua |
| `Scripts/Core/Sound.lua` | 379 | 23 |  |
| `Scripts/Core/TavernGames.lua` | 286 | 20 | BD.lua, Lang.lua, Sound.lua, Trader.lua |
| `Scripts/Core/Trader.lua` | 221 | 15 | BD.lua, Lang.lua |
| `Scripts/Core/WorldMap.lua` | 241 | 17 |  |
| `Scripts/Data/BD.lua` | 29 | 1 |  |
| `Scripts/UI/BountyUI.lua` | 71 | 2 | BD.lua, Lang.lua, Bounty.lua, MgDraw.lua |
| `Scripts/UI/CraftUI.lua` | 247 | 14 | BD.lua, Lang.lua, Craft.lua, MgDraw.lua |
| `Scripts/UI/FishLogUI.lua` | 63 | 3 | BD.lua, Lang.lua, MgDraw.lua |
| `Scripts/UI/LootUI.lua` | 146 | 8 | BD.lua, Lang.lua, Loot.lua, MgDraw.lua |
| `Scripts/UI/MgDraw.lua` | 141 | 9 | Lang.lua |
| `Scripts/UI/MinigameUI.lua` | 265 | 12 | BD.lua, Lang.lua, Minigame.lua, MgDraw.lua, TavernUI.lua, LootUI.lua, BountyUI.lua, CraftUI.lua |
| `Scripts/UI/TavernUI.lua` | 152 | 9 | Lang.lua, TavernGames.lua, MgDraw.lua |
| `Scripts/UI/Utils.lua` | 1699 | 53 | BD.lua, Skill.lua, Lang.lua, Sound.lua, CombatSystem.lua |

## update() (GameController): orden de llamadas

UpdateSound > UpdateLanguage > UpdateCartridge > UpdateChapterCard > UpdatePlayerHitTimer > Utils:UpdateVfx > HandleTitleScreen > LogController > UpdateLeds > HandleGameOver > HandleMinigame > DrawEquippedSkills > Minigame:WantsZ > ToggleMap > HandleMapScreen > IsAnyMenuOpen > HandleTraderInput > IsFullScreenMenuOpen > DrawBackground > DrawNpcScene > HandleChapterProgression > HandleButtonZ > HandleButtonX > TogglePlayerSheet > ToggleInventory > ToggleSkillTree > HandleSkillTreeInput > HandleSkillConfirmation > HandleEquipModeInput > Utils:PrintSkillTree > Skill:GetSkillData > Utils:PrintSkillConfirmation > Skill:GetCost > HandleCombatInput > UpdateCombatAnimation > Utils:PrintCombatScreen > Utils:PrintTargetSelection > Utils:PrintDecisionOptions > Utils:PrintContinueHint > Utils:DrawVfx > Chapters:GetHazard > Utils:PrintPlayerConstants > DrawTraderScreen > Utils:PrintRecipes > Utils:PrintInventory > Utils:PrintSubStats > Utils:PrintPlayerSheet


## Cartucho Cart1

Tablas de `Scripts/Carts/Cart1/C1Data.lua` (linea):
weapons :7 (19), armor :38 (36), consumables :94 (32), misc :134 (46), cons_recipes :201 (14), weapon_recipes :229 (18), armor_recipes :269 (32), misc_recipes :338 (11), recipeLists :358 (4), skills :378 (25), enemies :908 (46), forge :2312 (0), npcs :2338 (10), gems :2552 (0), fishing :2565 (0), loot :2591 (0), bounties :2610 (0)

Enemigos `id nombre lvl hp sprite(col,fila) [jefe]`:

1 Weak rat L1 12hp (0,0); 2 Rat L2 18hp (0,0); 3 Alpha Rat L4 40hp (0,0); 4 Sewer bat L1 10hp (0,1); 5 Green slime L2 20hp (0,2); 6 Giant roach L3 14hp (0,3); 7 Plague rat L2 14hp (0,0); 8 Sewer spider L2 13hp (2,3); 9 Stray dog L3 20hp (2,0); 10 Rabid dog L4 22hp (2,0); 11 Skeleton L4 26hp (2,1); 12 Bone knight L6 55hp (4,1); 13 Grave rat L3 14hp (0,0); 14 Crypt bat L4 14hp (0,1); 15 Tomb spider L4 18hp (2,3); 16 Skeleton guard L5 34hp (2,1); 17 Bone knight L6 40hp (4,1); 18 Mist wolf L6 26hp (6,0); 19 Bog wisp L6 18hp (6,1); 20 Unwound thief L6 28hp (6,2); 21 Unwound digger L6 32hp (6,2); 22 Sallow L7 52hp (8,0) [jefe]; 23 Rotting oak L8 70hp (10,0) [jefe]; 24 Rotting oak L8 50hp (10,0) [jefe]; 25 Iron mole L8 34hp (12,0); 26 Gas crawler L8 26hp (12,1); 27 Foreman Grist L10 62hp (12,2) [jefe]; 28 Sir Harrow L11 90hp (14,0) [jefe]; 29 Sir Harrow L11 60hp (14,0) [jefe]; 30 Brass hound L10 38hp (4,0); 31 Guild guard L10 44hp (8,1) [jefe]; 32 Guild sergeant L11 54hp (8,1); 33 Slag crawler L10 34hp (10,1); 34 River leech L10 30hp (2,2); 35 Iron automaton L11 50hp (4,2) [jefe]; 36 Warden Coyle L12 80hp (8,1) [jefe]; 37 Brass Mourner L13 110hp (8,2) [jefe]; 38 Brass Mourner L13 75hp (8,2) [jefe]; 39 Salt crab L12 44hp (14,1) [jefe]; 40 Smuggler L12 46hp (10,2); 41 Cutthroat L13 50hp (10,2); 42 Drowned sailor L13 52hp (14,2); 43 Bosun Krell L13 90hp (10,2) [jefe]; 44 Salt wraith L13 38hp (6,1); 45 Captain Marrow L15 140hp (4,3) [jefe]; 46 Captain Marrow L15 95hp (4,3) [jefe]

NPCs: scavenger=Scavenger (0,0) oro 60; tinker=Tinker (2,0) oro 120; briar=Briar (4,0) oro 90; maud=Maud (6,0) oro 140; dunstan=Dunstan (8,0) oro 0; pell=Pell (10,0) oro 160; corra=Corra (12,0) oro 200; nessa=Nessa (14,0) oro 180; brann=Brann (0,1) oro 220; hobb=Hobb (2,1) oro 0

Items: 133 (sprites en Items.png por `spr`; lista completa en el archivo).

Mapas (`Scripts/Carts/Cart1/C1Map.lua`): 
- `world` (Ashmoor Vale, mapWorld col 0): cogwick>town, ironhollow>mines, whisperwood>wood, gearford>city, barrowfield, saltmere>harbor, lionsgate, clockspire, north>north
- `town` (Cogwick, mapWorld col 1): plaza, market, tavern, alleys, churchyard, under>under
- `under` (Under Cogwick, mapUnder col 0): drain, storeroom, crack, camp, ratden, tunnel, catacombs, galleries, tomb
- `north` (The Shattered North, mapUnder col 1): frostpass, rimecaves, mirrorlake, steamvents, obsidian, emberfields, cinder
- `wood` (Whisperwood, mapWild col 0): woodedge, woodhut, bellgrove, hermit, mire, maskcamp, heartwood
- `mines` (Ironhollow Mines, mapWild col 1): gate, hollow, gasgallery, shaft, rubble, smelter, lair
- `city` (Gearford, mapCity col 0): ford, kettle, forgerow, clocktower, slagpits, sluice, guildhall, workshop
- `harbor` (Saltmere, mapCity col 1): saltgate, anchor, tideclock, docks, saltflats, lighthouse, caves, ship

Capitulos (`Scripts/Carts/Cart1/C1Chapters.lua`, grafo en CHAPTERS.md):
- **0 Awakening** :23, 32 eventos, fases: Sewers/sewersBG; hubs: -; peligros: -; misiones: -; finales: 30->cap1:0, 40->cap1:60
- **1 The Surface** :365, 102 eventos, fases: City/cityBG, Catacombs/catacombsBG; hubs: plaza=3, market=10, tavern=20, alleys=30, churchyard=50, tunnel=60, catacombs=70, galleries=80, tomb=90; peligros: -; misiones: -; finales: 69->cap2:0
- **2 Whisperwood** :1296, 117 eventos, fases: Forest/forestBG; hubs: woodedge=3, woodhut=6, bellgrove=20, hermit=35, mire=55, maskcamp=65; peligros: mire=poison; misiones: The lost woodcutter(odo_quest/odo_done), Moonmoss(moss_quest/moss_done), The fallen bells(grove_clear/bell_gift); finales: 99->cap3:0
- **3 Ironhollow** :2280, 106 eventos, fases: Mines/minesBG; hubs: gate=3, hollow=6, gasgallery=30, shaft=50, smelter=70, rubble=92; peligros: gasgallery=poison, smelter=dark; misiones: Trapped in the gas(maud_quest/maud_done), Dunstan's pick(dunstan_quest/dunstan_done), The blackiron key(met_camp/harrow_seal); finales: 99->cap4:0
- **4 Gearford** :3187, 136 eventos, fases: Gearford/foundryBG; hubs: ford=3, kettle=10, forgerow=20, clocktower=30, sluice=40, slagpits=50, guildhall=60; peligros: slagpits=heat, sluice=cold, workshop=dark; misiones: The lost apprentice(nim_quest/nim_done), Slag coal(slag_quest/corra_done), The Ford Clock(clock_quest/clock_fixed), The Guild's secret(ford_arrived/knows_vell); finales: 99->cap5:0
- **5 Saltmere** :4328, 151 eventos, fases: Saltmere/harborBG; hubs: saltgate=3, anchor=10, docks=20, tideclock=30, saltflats=40, lighthouse=50, caves=60; peligros: saltflats=heat, lighthouse=dark, caves=cold; misiones: Hobb's tally(hobb_rod/tally_done), Nessa's brother(tam_quest/tam_done), Crab shells(crab_quest/brann_done), The dark lighthouse(light_quest/lighthouse_lit), The Grey Gull(salt_arrived/seals_saved); finales: 99->cap6:0
