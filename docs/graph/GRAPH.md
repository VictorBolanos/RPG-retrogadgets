# GRAPH - mapa compacto del proyecto (generado por tools/build_graph.py; no editar a mano)

Lee esto al empezar en vez de abrir archivos enteros. Funciones con linea y llamadas: `FUNCTIONS.md`
(busca con grep). Eventos, saltos y flags de cada capitulo: `CHAPTERS.md`. JSON: `graph.json`.
Historia y spoilers: solo en `docs/WORLD.md`.

## Archivos

| Archivo | Lineas | Funciones | require |
|---|---|---|---|
| `GameController.lua` | 3818 | 134 | Utils.lua, Player.lua, Skill.lua, Enemy.lua, Chapters.lua, CombatSystem.lua, BD.lua, Trader.lua, Stash.lua, Cartridge.lua, Lang.lua, WorldMap.lua, Sound.lua, Minigame.lua, Craft.lua, MinigameUI.lua, FishLogUI.lua, EndingUI.lua, MgDraw.lua |
| `Scripts/Carts/Cart1/C1Chapters.lua` | 11919 | 0 |  |
| `Scripts/Carts/Cart1/C1Data.lua` | 4248 | 0 |  |
| `Scripts/Carts/Cart1/C1Lang.lua` | 2510 | 0 |  |
| `Scripts/Carts/Cart1/C1Main.lua` | 344 | 3 | C1Data.lua, C1Chapters.lua, C1Lang.lua, C1Map.lua |
| `Scripts/Carts/Cart1/C1Map.lua` | 299 | 0 |  |
| `Scripts/Core/Bounty.lua` | 106 | 7 | BD.lua, Lang.lua, Sound.lua |
| `Scripts/Core/Cartridge.lua` | 153 | 11 | BD.lua, Chapters.lua, Lang.lua, WorldMap.lua, Sound.lua, C1Main.lua |
| `Scripts/Core/Chapters.lua` | 1134 | 40 | Enemy.lua, BD.lua, Lang.lua, WorldMap.lua, Sound.lua |
| `Scripts/Core/CombatSystem.lua` | 600 | 18 | Lang.lua, Sound.lua, Skill.lua |
| `Scripts/Core/Craft.lua` | 267 | 17 | Lang.lua, Sound.lua |
| `Scripts/Core/Enemy.lua` | 601 | 21 | BD.lua, Lang.lua, Sound.lua, CombatSystem.lua |
| `Scripts/Core/Lang.lua` | 622 | 10 |  |
| `Scripts/Core/Loot.lua` | 227 | 16 | BD.lua, Lang.lua, Sound.lua |
| `Scripts/Core/Minigame.lua` | 461 | 23 | BD.lua, Lang.lua, Sound.lua, Trader.lua, TavernGames.lua, Loot.lua, Bounty.lua, Craft.lua |
| `Scripts/Core/Player.lua` | 1080 | 50 | Utils.lua, BD.lua, Lang.lua, Sound.lua, CombatSystem.lua |
| `Scripts/Core/Skill.lua` | 349 | 15 | BD.lua, Lang.lua, CombatSystem.lua |
| `Scripts/Core/Sound.lua` | 379 | 23 |  |
| `Scripts/Core/Stash.lua` | 94 | 7 | BD.lua, Lang.lua |
| `Scripts/Core/TavernGames.lua` | 638 | 38 | BD.lua, Lang.lua, Sound.lua, Trader.lua |
| `Scripts/Core/Trader.lua` | 227 | 15 | BD.lua, Lang.lua |
| `Scripts/Core/WorldMap.lua` | 241 | 17 |  |
| `Scripts/Data/BD.lua` | 29 | 1 |  |
| `Scripts/UI/BountyUI.lua` | 88 | 2 | BD.lua, Lang.lua, Bounty.lua, MgDraw.lua |
| `Scripts/UI/CraftUI.lua` | 247 | 14 | BD.lua, Lang.lua, Craft.lua, MgDraw.lua |
| `Scripts/UI/EndingUI.lua` | 201 | 8 | Lang.lua, BD.lua, MgDraw.lua |
| `Scripts/UI/FishLogUI.lua` | 63 | 3 | BD.lua, Lang.lua, MgDraw.lua |
| `Scripts/UI/LootUI.lua` | 154 | 8 | BD.lua, Lang.lua, Loot.lua, MgDraw.lua |
| `Scripts/UI/MgDraw.lua` | 146 | 9 | Lang.lua |
| `Scripts/UI/MinigameUI.lua` | 277 | 12 | BD.lua, Lang.lua, Minigame.lua, MgDraw.lua, TavernUI.lua, TavernGames.lua, LootUI.lua, BountyUI.lua, CraftUI.lua |
| `Scripts/UI/TavernUI.lua` | 274 | 13 | Lang.lua, TavernGames.lua, MgDraw.lua |
| `Scripts/UI/Utils.lua` | 1997 | 63 | BD.lua, Skill.lua, Lang.lua, Sound.lua, CombatSystem.lua |

## update() (GameController): orden de llamadas

UpdateSound > UpdateLanguage > UpdateCartridge > UpdateChapterCard > UpdatePlayerHitTimer > Utils:UpdateVfx > HandleTitleScreen > LogController > UpdateLeds > HandleGameOver > HandleEnding > HandleMinigame > DrawEquippedSkills > Minigame:WantsZ > ToggleMap > HandleMapScreen > IsAnyMenuOpen > HandleTraderInput > IsFullScreenMenuOpen > DrawBackground > DrawNpcScene > HandleChapterProgression > HandleButtonZ > HandleButtonX > TogglePlayerSheet > ToggleInventory > ToggleSkillTree > HandleSkillTreeInput > HandleSkillConfirmation > HandleEquipModeInput > Utils:PrintSkillTree > Skill:GetSkillData > Utils:PrintSkillConfirmation > Skill:GetCost > HandleCombatInput > UpdateCombatAnimation > Utils:PrintCombatScreen > Utils:PrintTargetSelection > Utils:PrintDecisionOptions > Utils:PrintContinueHint > Utils:DrawVfx > Chapters:GetHazard > Utils:PrintPlayerConstants > Utils:PrintDodge > DrawTraderScreen > Utils:PrintRecipes > Utils:PrintInventory > Utils:PrintSubStats > Utils:PrintPlayerSheet


## Cartucho Cart1

Tablas de `Scripts/Carts/Cart1/C1Data.lua` (linea):
weapons :7 (33), armor :57 (63), consumables :145 (45), misc :203 (62), cons_recipes :290 (18), weapon_recipes :326 (22), armor_recipes :374 (32), misc_recipes :443 (11), ingredientGroups :466 (0), recipeLists :471 (4), skills :491 (25), enemies :1023 (84), forge :3612 (0), npcs :3647 (22), sets :4100 (0), gems :4113 (0), gemColors :4124 (0), fishing :4137 (0), loot :4169 (0), bounties :4213 (0)

Enemigos `id nombre lvl hp sprite([hN:]col,fila) [jefe]` (hN = hoja N, `sheet`):

1 Weak rat L1 12hp (0,0); 2 Rat L2 16hp (0,0); 3 Alpha Rat L4 36hp (0,0); 4 Sewer bat L1 10hp (0,1); 5 Green slime L2 20hp (0,2); 6 Giant roach L3 14hp (0,3); 7 Plague rat L2 14hp (0,0); 8 Sewer spider L2 13hp (2,3); 9 Stray dog L3 20hp (2,0); 10 Rabid dog L4 22hp (2,0); 11 Skeleton L4 26hp (2,1); 12 Bone knight L6 55hp (4,1); 13 Grave rat L3 14hp (0,0); 14 Crypt bat L4 14hp (0,1); 15 Tomb spider L4 18hp (2,3); 16 Skeleton guard L5 34hp (2,1); 17 Bone knight L6 40hp (4,1); 18 Mist wolf L6 26hp (6,0); 19 Bog wisp L6 18hp (6,1); 20 Unwound thief L6 28hp (6,2); 21 Unwound digger L6 32hp (6,2); 22 Sallow L7 52hp (8,0) [jefe]; 23 Rotting oak L8 70hp (10,0) [jefe]; 24 Rotting oak L8 50hp (10,0) [jefe]; 25 Iron mole L8 34hp (12,0); 26 Gas crawler L8 26hp (12,1); 27 Foreman Grist L10 62hp (12,2) [jefe]; 28 Sir Harrow L11 90hp (14,0) [jefe]; 29 Sir Harrow L11 60hp (14,0) [jefe]; 30 Brass hound L10 38hp (4,0); 31 Guild guard L10 44hp (8,1) [jefe]; 32 Guild sergeant L11 54hp (8,1); 33 Slag crawler L10 34hp (10,1); 34 River leech L10 30hp (2,2); 35 Iron automaton L11 50hp (4,2) [jefe]; 36 Warden Coyle L12 80hp (8,1) [jefe]; 37 Brass Mourner L13 110hp (8,2) [jefe]; 38 Brass Mourner L13 75hp (8,2) [jefe]; 39 Salt crab L12 44hp (14,1) [jefe]; 40 Smuggler L12 46hp (10,2); 41 Cutthroat L13 50hp (10,2); 42 Drowned sailor L13 52hp (14,2); 43 Bosun Krell L13 90hp (10,2) [jefe]; 44 Salt wraith L13 38hp (6,1); 45 Captain Marrow L15 140hp (4,3) [jefe]; 46 Captain Marrow L15 95hp (4,3) [jefe]; 47 Barrow wight L14 58hp (6,3); 48 Carrion crow L14 40hp (8,3); 49 Order knight L15 72hp (10,3) [jefe]; 50 Bog crawler L14 54hp (12,1); 51 Corpse light L14 36hp (6,1); 52 Unwound sapper L14 50hp (6,2); 53 Overseer Dask L15 115hp (6,2) [jefe]; 54 Dame Isolde L17 175hp (12,3) [jefe]; 55 Dame Isolde L17 120hp (12,3) [jefe]; 56 Order ghost L16 60hp (14,3); 57 Ghost archer L16 46hp (14,3); 58 Gargoyle L17 80hp (h2:0,0) [jefe]; 59 Unwound breaker L16 62hp (6,2); 60 Unwound bolter L16 48hp (10,2); 61 Cistern leech L16 50hp (2,2); 62 Breaker Vosk L17 135hp (8,1) [jefe]; 63 Bronze Lion L19 210hp (h2:2,0) [jefe]; 64 Bronze Lion L19 140hp (h2:2,0) [jefe]; 65 Living gear L18 64hp (h2:4,0); 66 Spire warden L19 95hp (4,2) [jefe]; 67 Rime crow L18 50hp (8,3); 68 Unwound sentry L19 72hp (6,2); 69 Unwound winder L19 60hp (10,2); 70 Bell wraith L19 66hp (6,3); 71 Iron Governor L20 180hp (4,2) [jefe]; 72 Captain Sorrel L21 250hp (h2:6,0) [jefe]; 73 Captain Sorrel L21 165hp (h2:6,0) [jefe]; 74 Frost wolf L21 82hp (6,0); 75 Frozen knight L22 100hp (14,3) [jefe]; 76 Ice golem L23 190hp (h2:8,0) [jefe]; 77 Salamander L22 88hp (h2:10,0); 78 Ember wisp L22 64hp (6,1); 79 Unwound stoker L22 92hp (6,2); 80 Obsidian Smith L24 240hp (h2:12,0) [jefe]; 82 Brass Colossus L26 320hp (h2:14,0) [jefe]; 83 Brass Colossus L26 230hp (h2:14,0) [jefe]; 84 Vell L25 140hp (h2:0,1) [jefe]; 85 Cinder hound L23 70hp (4,0)

NPCs: scavenger=Scavenger (0,0) oro 60; tinker=Tinker (2,0) oro 120; briar=Briar (4,0) oro 90; maud=Maud (6,0) oro 140; dunstan=Dunstan (8,0) oro 0; pell=Pell (10,0) oro 160; corra=Corra (12,0) oro 200; nessa=Nessa (14,0) oro 180; brann=Brann (0,1) oro 220; hobb=Hobb (2,1) oro 0; tilda=Tilda (4,1) oro 200; hale=Hale (6,1) oro 240; marten=Marten (8,1) oro 0; wenna=Wenna (10,1) oro 220; gage=Gage (12,1) oro 260; brannoc=Brannoc (14,1) oro 0; mirren=Mirren (0,2) oro 240; oswin=Oswin (2,2) oro 300; quill=Quill (4,2) oro 0; hesk=Hesk (6,2) oro 260; yrsa=Yrsa (8,2) oro 300; brask=Brask (10,2) oro 340

Items: 203 (sprites en Items.png por `spr`; lista completa en el archivo).

Mapas (`Scripts/Carts/Cart1/C1Map.lua`): 
- `world` (Ashmoor Vale, mapWorld col 0): cogwick>town, ironhollow>mines, whisperwood>wood, gearford>city, barrowfield>barrow, saltmere>harbor, lionsgate>keep, clockspire>spire, north>north
- `town` (Cogwick, mapWorld col 1): plaza, market, tavern, alleys, churchyard, under>under
- `under` (Under Cogwick, mapUnder col 0): drain, storeroom, crack, camp, ratden, tunnel, catacombs, galleries, tomb
- `north` (The Shattered North, mapUnder col 1): frostpass, rimecaves, mirrorlake, steamvents, obsidian, emberfields, cinder
- `wood` (Whisperwood, mapWild col 0): woodedge, woodhut, bellgrove, hermit, mire, maskcamp, heartwood
- `mines` (Ironhollow Mines, mapWild col 1): gate, hollow, gasgallery, shaft, rubble, smelter, lair
- `city` (Gearford, mapCity col 0): ford, kettle, forgerow, clocktower, slagpits, sluice, guildhall, workshop
- `harbor` (Saltmere, mapCity col 1): saltgate, anchor, tideclock, docks, saltflats, lighthouse, caves, ship
- `barrow` (Barrow Fields, mapBarrow col 0): gallows, thornby, lantern, chapel, fields, peatbog, digsite, kingsbarrow, lastbarrow
- `keep` (Lionsgate Keep, mapBarrow col 1): ridge, hollin, bailey, barracks, armory, ramparts, cistern, captainhall, liongate
- `spire` (The Clockspire, mapSpire col 0): frostroad, tickhollow, oswinshop, pendulum, spiregate, gearworks, archive, bellchamber, clockface

Capitulos (`Scripts/Carts/Cart1/C1Chapters.lua`, grafo en CHAPTERS.md):
- **0 Awakening** :23, 32 eventos, fases: Sewers/sewersBG; hubs: -; peligros: -; misiones: -; finales: 30->cap1:0, 40->cap1:60
- **1 The Surface** :365, 115 eventos, fases: City/cityBG, Catacombs/catacombsBG; hubs: plaza=3, market=10, tavern=20, alleys=30, churchyard=50, tunnel=60, catacombs=70, galleries=80, tomb=90; peligros: -; misiones: Aldric's rest(know_seal/aldric_rest), The reeve's bounty(bounty/bounty_paid), The tinker's ore(tinker_job/tinker_done); finales: 252->cap2:3, 250->cap2:0
- **2 Whisperwood** :1456, 121 eventos, fases: Forest/forestBG; hubs: woodedge=3, woodhut=6, bellgrove=20, hermit=35, mire=55, maskcamp=65; peligros: mire=poison; misiones: The lost woodcutter(odo_quest/odo_done), Moonmoss(moss_quest/moss_done), The fallen bells(grove_clear/bell_gift); finales: 251->cap1:3, 250->cap3:0
- **3 Ironhollow** :2483, 109 eventos, fases: Mines/minesBG; hubs: gate=3, hollow=6, gasgallery=30, shaft=50, smelter=70, rubble=92; peligros: gasgallery=poison, smelter=dark; misiones: Trapped in the gas(maud_quest/maud_done), Dunstan's pick(dunstan_quest/dunstan_done), The blackiron key(met_camp/harrow_seal); finales: 250->cap4:0
- **4 Gearford** :3423, 142 eventos, fases: Gearford/foundryBG; hubs: ford=3, kettle=10, forgerow=20, clocktower=30, sluice=40, slagpits=50, guildhall=60; peligros: slagpits=heat, sluice=cold, workshop=dark; misiones: The lost apprentice(nim_quest/nim_done), Slag coal(slag_quest/corra_done), The Ford Clock(clock_quest/clock_fixed), The Guild's secret(ford_arrived/knows_vell); finales: 250->cap5:0
- **5 Saltmere** :4631, 156 eventos, fases: Saltmere/harborBG; hubs: saltgate=3, anchor=10, docks=20, tideclock=30, saltflats=40, lighthouse=50, caves=60; peligros: saltflats=heat, lighthouse=dark, caves=cold; misiones: Hobb's tally(hobb_rod/tally_done), Nessa's brother(tam_quest/tam_done), Crab shells(crab_quest/brann_done), The dark lighthouse(light_quest/lighthouse_lit), The Grey Gull(salt_arrived/seals_saved); finales: 250->cap6:0
- **6 Barrow Fields** :5940, 142 eventos, fases: Barrow Fields/barrowBG; hubs: gallows=3, lantern=10, thornby=20, chapel=30, fields=50, peatbog=60, digsite=70, kingsbarrow=80; peligros: peatbog=poison, kingsbarrow=dark; misiones: The open barrows(fields_arrived/knows_self), Restless names(names_quest/names_done), Bog iron(iron_quest/hale_done), The night watch(watch_quest/watch_paid), Isolde's seal(knows_isolde/isolde_peace); finales: 250->cap7:0
- **7 Lionsgate Keep** :7143, 158 eventos, fases: Lionsgate Keep/keepBG; hubs: ridge=3, hollin=10, bailey=20, barracks=30, armory=40, ramparts=50, cistern=60, captainhall=70; peligros: ramparts=cold, cistern=dark; misiones: Lionsgate(keep_arrived/keep_done), The captain's memory(mem_quest/captain_memory), Brannoc's trials(trials_quest/trials_done), Wenna's boy(tobin_quest/tobin_paid), The cold forge(forge_quest/gage_done); finales: 250->cap8:0
- **8 The Clockspire** :8443, 165 eventos, fases: The Clockspire/spireBG; hubs: frostroad=3, tickhollow=10, oswinshop=40, pendulum=50, spiregate=20, gearworks=30, archive=60, bellchamber=70; peligros: pendulum=cold, gearworks=heat, bellchamber=dark; misiones: The Clockspire(spire_arrived/spire_done), Wind the spire(spire_quest/spire_wound), Frozen pilgrims(pilgrims_quest/pilgrims_done), Oswin's cogs(cog_quest/oswin_done), Lisette's music box(box_quest/quill_done); finales: 250->cap9:0
- **9 The Shattered North** :9835, 290 eventos, fases: The Shattered North/northBG; hubs: frostpass=4, rimecaves=20, mirrorlake=30, steamvents=40, obsidian=60, emberfields=70; peligros: frostpass=cold, rimecaves=dark, mirrorlake=cold, obsidian=heat, emberfields=poison; misiones: Mount Cinder(north_arrived/colossus_down), Hesk's wolves(wolf_quest/hesk_done), The last march(march_quest/march_rest), Brask's hammer(hammer_quest/brask_done), Vell's trail(trail_quest/vell_trail); finales: 353->capNone:0, 355->capNone:0, 420->capNone:0
