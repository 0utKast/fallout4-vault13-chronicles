# Engineering Status & Roadmap / Estado del Proyecto y Hoja de Ruta (`v2.0.0` Overhaul)

> **Transparency First / Transparencia Total:** This document details **everything implemented, voiced, localized (EN + ES), and QA-verified across Phase 1 (`Chapter 1: The Water Chip`), Phase 2 (`Chapter 2: The Mutant Army & The Master`), and Phase 3 (`v2.0.0 Massive World, Horizon LOD, Civil Infrastructure & Free-Exploration Overhaul`)**.

---

## 🇺🇸 English — What Is Done vs. What Remains To Be Done

### ✅ Phase 1 — COMPLETED & PLAYABLE NOW (`v0.9.0` — *Chapter 1: The Water Chip*)

1. **Commonwealth Bridge & Hub Interiors (`2287 ↔ 2161`)**
   - [x] **Vault-Tec Mnemosyne Historical Archive (`CELL 0x01002000`)**: Bunker northwest of Vault 111 / Sanctuary Hills with Neural Simulation Mainframe, Memory Pod, and Trophy/Relic Display Hall allowing unrestricted two-way travel between 2287 Commonwealth and December 5, 2161 Southern California while retaining all unlocked classic gear.
   - [x] **Vault 13 Operations & Overseer Command (`CELL 0x01002100`) + Entrance Cavern (`CELL 0x01002200`)**: Overseer Jacoren's canonical Water Chip briefing (150-day reserve), Security Officer Lyle, Systems Engineer Calvin, Supervisor Cindy, Technician Theresa, Medical Officer (vendor), Guard Ed, the skeleton of Scout Ed in the rat-infested entrance cave (*"Ed's dead"*), Theresa's *"Leave the Vault"* rebel faction subplot, and the water-rationing theft investigation.

2. **Custom Southern California Worldspace (`WRLD 0x01003400`) & 1:1 Pip-Boy Map**
   - [x] **400 Custom Exterior `LAND` Cells (`20×20` grid, `81,920 × 81,920` units)**: Pacific coastline, Sierra Nevada mountain passes, Central Valley highways, Mojave wasteland, leveled settlement plateaus, and `11` custom 3D monuments & structures (`MasterThrone`, Cathedral, Lost Hills, Mariposa, Shady Sands walls, etc.).
   - [x] **Custom `2048×2048` BC1 Pip-Boy Tactical Map (`V13CaliforniaWorldMap_d.dds`)**: Separate localized **English** and **Spanish** world maps calibrated 1:1 with `MNAM` bounds, `32` discoverable `MapMarkers`, live player Pip-Boy cursor, quest objective markers, and fast travel.

3. **Dedicated 2161 Radio Station — *The Hub Radio (84.5 kHz)* (`V13RadioQuestScript.psc`)**
   - [x] **24 Original Atomic-Age Songs + Voiced DJ News Broadcasts**: Automatically activates upon entering 2161 Southern California, suppresses anachronistic 2287 Commonwealth radio stations while in 2161, and restores your exact 2287 radio configuration upon returning to the Commonwealth.

4. **Classic Simultaneous Party Companions (4 of 4 Complete)**
   - [x] **Ian (Shady Sands)**: Hired for 100 caps or Speech check; armed with his classic **Colt 6520 10mm Pistol** and leather jacket; full tactical command menu (follow distance, commando mode, ammo/supply sharing, inventory, wait, dismiss).
   - [x] **Desert Ranger Tycho (Junktown)**: Recruited with his **Combat Shotgun** and **Desert Ranger Armor**; full tactical command menu.
   - [x] **Dogmeat 2161 / Albóndiga**: Distinct **Raider Dog** breed with reinforced leather harness and collar (never confused with Fallout 4's German Shepherd); travels simultaneously alongside Ian and Tycho across exterior and interior cells.

5. **Main Campaign Acts I & II + Multi-Path Town Side Quests**
   - [x] **Shady Sands & Northern Khans**: Emperor Radscorpion hunt & Dr. Razlo's antidote for Jarvis; rescuing **Diana & Gwen** from Warden Tolan; **Rescuing Tandi (`QUST 0x01018000`) via all 4 classic 1997 paths** (1. Speech/Intimidation with dynamic reactivity if Garl Death-Hand was already killed in Vault 15, 2. 500-cap ransom with full Aradesh reimbursement, 3. Direct combat against Lt. Petrox, 4. Stealth lockpicking of the rear cell latch).
   - [x] **Act I — Vault 15 Buried Ruins (`CELL 0x01002500`)**: Subterranean exploration, boss fight against **Garl Death-Hand**, discovering the rockslide crushing Vault 15's water computer, and recovering the Hydrological Holotape pointing to Vault 12 in Necropolis.
   - [x] **Junktown (`V13SideQuestJunktown` & `V13SideQuestJunktownSyndicate`)**: Stopping Gizmo's hitman **Kenji** to protect Mayor **Killian Darkwater** & **Captain Lars**; confronting crime boss **Gizmo & Izo** (3 ways to secure Gizmo's voice confession: dialogue trap, stealth bug planting, or combat); **Neal & Vinnie's Skulz gang** at the Skum Pitt (3 ways to recover Neal's wife's urn); and **Doc Morbid's Clinic** + clandestine *Bob's Iguana Bits* cooler investigation.
   - [x] **The Hub (`V13SideQuestHub` & `V13SideQuestHubSyndicate`)**: Liberating **Irwin's Farm** from Krag's raiders (rewarding the iconic **.223 Pistol — "That Gun"**), meeting **Harold** & **Butch Harris**; **Water Master Martha Rastello** (emergency water caravan contract to Vault 13: +100 days vs strategic security risk); **Missing Caravans** (Deathclaw canyon & dying Super Mutant **Tug**'s holodisk); and **The Hub Underground** (**Sheriff Justin Greene** vs **Decker & Kane** via undercover infiltration, blackmail, or combat).
   - [x] **Act II — Necropolis, Underground, Watershed & Vault 12 (`CELL 0x01002900`, `0x01002A00`)**: **Set** & **Garret** in the Hall of the Dead; peaceful **Underground Ghouls** & **Ezekiel**; repairing the **Great Water Pump** (earning the *Necropolis Hydrological Pact* so Bakersfield's ghouls don't die of thirst); confronting Super Mutants **Harry, Barry & Sally** + freeing the Ghoul Prisoner at the Watershed (bluff, science, intimidation, or combat); extracting the **Vault 12 Water Chip**; and restoring Vault 13's Purification Plant.
   - [x] **Playable Frontier Exterior Quests**: **Lost Hills Exterior & The Glow Crater (`V13SideQuestGlow`)** (**Cabbot**, **Paladin Talus**, Sgt. Dennis Allen's holodisk & **Wattz 2000 Laser Rifle**) and **L.A. Boneyard Exterior (`V13SideQuestBoneyard`)** (**Gabriel**'s Gun Runners, **Smitty**, **Nicole** & the Deathclaw Mother nest).

6. **All 6 Classic 1997 Special Encounters (6/6 Complete)**
   - [x] **1. Unusual 1960s British Police Box (TARDIS)** → Working **Pip-Boy Motion Sensor** highlighting nearby hostiles.
   - [x] **2. Overturned Nuka-Cola Truck** → Luck-scaled bottlecap fortune (`1000 + Luck × 976`).
   - [x] **3. Crashed Area 51 Flying Saucer** → **Alien Blaster** & custom 3D **Elvis ("The King") Velvet Painting**.
   - [x] **4. Giant Godzilla Footprint** → Crushed stealth traveler, **RobCo Stealth Boy 3001** & paleontology terminal.
   - [x] **5. Bob's Pre-Owned Car Mart** → Desert Corvega lot & legendary **Red Ryder LE BB Gun**.
   - [x] **6. Patrick the Celt** → Voiced campfire dialogue wheel, traditional Gaelic ballad *Ballad of Na Fianna*, Gaelic Medallion & **+1 Permanent Charisma**.

7. **Dual Standalone Localization (EN + ES) & 25-Check Automated Binary QA**
   - [x] `46,659` custom `.esp` records (`HEDR v1.00`), `26` quests, `57` compiled Papyrus scripts, `1,372` Lip-Sync `.fuz` clips (`1,421` `.fuz` in `Main.ba2`), `64` 4-option dialogue wheels (`SCEN`), `5` merchant factions, custom 3D `.nif`/`.dds` assets, and **`24/24` (ES) + `25/25` (EN) QA checks passed with `0` warnings and `0` errors**.

---

### ✅ Phase 2 — COMPLETED IN `v1.0.0` (*Chapter 2: The Mutant Army, The Master & Exile*)

- [x] **1. Act III Expansion — Multi-Level Lost Hills Bunker & ZAX 1.2 Inside The Glow**:
  - Multi-level Brotherhood of Steel bunker (`0x01002B00`) with full voiced dialogue wheels for **High Elder John Maxson**, **Head Paladin Rhombus**, **Head Scribe Vree** (delivering the canonical **Super Mutant Autopsy Holodisk** proving 100% FEV gamete sterility), **Mathia**, and **Honor of Steel** (**Knight Kyle**, **Quartermaster Michael**, **Initiate Lorenzo** for T-51b Power Armor).
  - Subterranean West Tek Research Facility at **The Glow** featuring interactive philosophical/scientific dialogue, chess challenge, and security overrides with supercomputer **ZAX 1.2** (`V13ZAX12Voice`).
- [x] **2. Classic Companion #4 — *Katja* (Followers of the Apocalypse)**:
  - Full recruitment, voiced dialogue, `.45` SMG / stealth / lockpicking loadout, and simultaneous 4-companion squad integration for **Katja** at the L.A. Boneyard Library alongside **Nicole** and **Talius** (*Followers' Spy* questline).
- [x] **3. Act IV Expansion — Adytum Civil War, Forge of Adytum & Mariposa Military Base**:
  - Multi-faction questlines in **Adytum**: **Jon Zimmerman**, **Caleb's Regulators** vs. **Razor's Blades** & **Gabriel's Gun Runners**, **Smitty**'s *Winchester P94 Turbo Plasma Rifle* calibration, and **Miles**'s *Hardened T-51b Power Armor* chemical treatment.
  - Full multi-path **Mariposa Military Base (`CELL 0x01002C00`)**: Children of the Cathedral purple robe disguise, forcefield emitter hacking/disablement (Repair / Science / Explosives / Unity Radio), Nightkin patrols, voiced confrontation with **The Lieutenant ("Lou")**, and interactive **180-second FEV Control Computer self-destruct escape sequence**.
- [x] **4. Act V Expansion (1997 Free Order) — The Cathedral, The Master's 3 Canonical Endings, Mutant Invasions & Exile Epilogue**:
  - Complete **Cathedral & Vault of the Future (`CELL 0x01002D00`)**: **Sister Laura** ("Red Rose"), **Father Lasher**, **High Priest Morpheus**, and psychic prisoner **Gideon** granting the **Psychic Nullifier** to survive the Corridor of Revulsion.
  - Full implementation of **all 3 canonical 1997 victory paths against The Master (Richard Grey)** with alternating Tri-Voice synthesis (`V13TheMasterTriVoice`): **Vree's Autopsy proof**, **Military Showdown**, or **Sublevel IV 240s Nuclear Sabotage**.
  - **Dynamic 1997 Mutant Invasion Calendar & 5 Wasteland Encounters**, plus the **Playable May 10, 2162 Exile Epilogue** outside Vault 13 with **Overseer Jacoren** (*"You're a hero... and you have to leave."*) and **Theresa & Lyle**'s Arroyo Camp.

### ✅ Phase 3 — COMPLETED IN `v2.0.0` (*World, Horizon LOD, Civil Infrastructure & Free-Exploration Overhaul — `15–25+ Hours`*)

- [x] **1. 6 Regional California Biomes & 4-Level 3D Terrain LOD Pyramid (`598` Cells Total)**:
  - Expanded Southern California (`WRLD 0x01003400`) into a `24×24` exterior topographic grid (**`576` exterior `LAND` cells** framing the `400` playable California cells) + **`22` interior cells**, across **6 biomes** (*Sierra Alpine*, *Mojave Mesas*, *Pacific Coast*, *Central Valley*, *Necropolis Scorched*, *Glow Radiated*), generating **`85` `.BTR` LOD meshes** in `Main.ba2` and **`170` `DXT5 .DDS` normal/diffuse atlases** in `Textures.ba2` + mountain skyline framing.
- [x] **2. Pre-War Civil Engineering & Horizon Landmarks**:
  - Added **`21` cracked-asphalt 3D highway corridors** with overhead highway gantries & California non-Boston billboards, **`6` bridges**, **`4` collapsed double-deck freeway viaducts** in El Boneyard, **L.A. concrete flood channels & steel water aqueducts**, **`3` wind-animated high-voltage transmission tower lines** with catenary wires (`68` spline segments), and the abandoned **Southern Pacific Railway** with wooden trestle & **8-car derailed freight wreck**.
- [x] **3. Expanded 5-District Junktown, Shady Sands Relics & Dynamic 3D Destruction Ruins**:
  - Rebuilt **Junktown across 5 spacious districts** (`>= 1800u` spatial separation) with armored 3D patrol guards; added Shady Sands' **GECK Relic Case, Exodus Wall Map, Vault 15 Blueprint & Founding Stele**; added dynamic 3D smoking ruins swap for **Mariposa** (`V13MariposaRuins.nif`) and **The Cathedral** (`V13CathedralRuins.nif`), canonical Mariposa self-destruct terminal, and sealed Vault 13 Exile blast door.
- [x] **4. 23 New Free-Exploration POIs (`38` MapMarkers), Interconnected Clues & Default Free Exploration Mode**:
  - Built **`17` open-world structures** + **`6` new short interior dungeons** (`426` `NAVM` navmeshes total), populated with **`49` new defenders**, **`22` cross-linked clue notes**, **`12` local terminals + `8` town rumor entries**, **`10` lost suitcases**, **`12` locked safes**, and **`8` physical keys**. Enabled **Free Exploration Mode by default** (pausing the 1997 invasion timer when in 2287; toggleable at terminals) and integrated 100% of `v1.0.1–v1.0.6` fixes.
- [x] **5. Binary Scale & Automated QA (`v2.0.0`)**:
  - **`54,441` custom `.esp` records** (`56,495` items, `HEDR v1.00`), **`49,356` placed 3D constructions (`REFR`)**, **`427` placed NPCs/creatures (`ACHR`) across `137` `NPC_` archetypes**, **`29` quests**, **`60` compiled Papyrus scripts**, **`78` dialogue wheels**, **`1,563+` lip-synced `.fuz` lines (`1,611` `.fuz` in `Main.ba2`)**, **`45` `.nif` meshes**, **`49` materials**, **`221` `.dds` textures**, passed `29/29` (ES) + `30/30` (EN) QA + `3,731/3,731` `verify_v13_mod.py` (`0` errors, `0` warnings).

---
---

## 🇪🇸 Español — Qué Está Hecho y Qué Queda por Hacer

### ✅ Fase 1 — COMPLETADO Y 100% JUGABLE AHORA (`v0.9.0` — *Capítulo 1: El Chip de Agua*)

1. **Puente Temporal desde la Commonwealth e Interiores Base (`2287 ↔ 2161`)**
   - [x] **Archivo Histórico Mnemosyne de Vault-Tec (`CELL 0x01002000`)**: Búnker al noroeste del Refugio 111 / Sanctuary Hills con terminal neuronal, cápsula de memoria y Sala de Trofeos/Reliquias que permite viajar libremente de ida y vuelta entre 2287 y el 5 de diciembre de 2161 conservando todo el armamento clásico desbloqueado.
   - [x] **Refugio 13 (`CELL 0x01002100`) y Cueva de Salida (`CELL 0x01002200`)**: Despacho del Supervisor **Jacoren** (encargo secreto con 150 días de agua), Oficial **Lyle**, Ingeniero **Calvin**, Supervisora **Cindy**, Técnica **Theresa**, Oficial Médico (comerciante), esqueleto del explorador **Ed** en la caverna (*«Ed está muerto»*), subtrama rebelde de **Theresa** y robo de raciones de agua.

2. **Mundo Exterior Propio «Sur de California (2161)» (`WRLD 0x01003400`) Seguible 1:1 en el Pip-Boy**
   - [x] **400 Celdas Exteriores `LAND` (`20×20`, `81.920 × 81.920` unidades)**: Costa del Pacífico, pasos de Sierra Nevada, Valle Central, desierto del Mojave, mesetas niveladas y `11` monumentos y estructuras 3D propias (*Trono del Maestro*, Catedral, Lost Hills, Mariposa, Shady Sands, etc.).
   - [x] **Mapa Táctico `2048×2048` BC1 en el Pip-Boy (`V13CaliforniaWorldMap_d.dds`)**: Versiones independientes en **español** e **inglés** calibradas 1:1 con el terreno real, `32` `MapMarkers` descubribles, cursor del jugador en vivo, marcadores de misión y viaje rápido.

3. **Emisora Propia de 2161 — *Radio El Eje (84.5 kHz)* (`V13RadioQuestScript.psc`)**
   - [x] **24 Canciones de la Era Atómica + Boletines Doblados**: Sintonización automática al entrar en 2161, silenciamiento limpio de las emisoras de 2287 mientras estás en Nueva California y restauración exacta al regresar a la Commonwealth.

4. **Compañeros Clásicos Reclutables en Escuadrón Simultáneo (4 de 4 Completados)**
   - [x] **Ian (Shady Sands)**: Contratable por 100 chapas o persuasión, con su **Pistola Colt 6520 de 10 mm** y menú táctico completo.
   - [x] **Ranger Tycho (Junktown)**: Equipado con **Escopeta de Combate** y uniforme de **Ranger del Desierto**, con menú táctico completo.
   - [x] **Albóndiga 2161 (Dogmeat)**: Raza de **Perro de Presa** con arnés de cuero y collar reforzado (diferenciado del Pastor Alemán de Fallout 4), pudiendo viajar con **Ian, Tycho y Albóndiga a la vez** por exteriores e interiores.

5. **Campaña Principal del Capítulo 1 (Actos I y II) + Tramas Secundarias Multi-Vía**
   - [x] **Shady Sands y los Khans**: Caza del Mutascorpión Emperador y antídoto del Dr. Razlo para Jarvis; rescate de **Diana y Gwen** frente a Tolan; **Rescate de Tandi (`QUST 0x01018000`) con las 4 vías clásicas de 1997** (persuasión/intimidación reactiva a la muerte de Garl, rescate de 500 chapas reembolsables, combate directo contra Petrox o sigilo y ganzúa por la parte trasera).
   - [x] **Acto I — Ruinas Sepultadas del Refugio 15 (`CELL 0x01002500`)**: Combate contra **Garl Mano Muerta**, derrumbe sísmico de la sala de mando y Holocinta Hidrológica hacia el Refugio 12.
   - [x] **Junktown / Ciudad Chatarra**: Sicario **Kenji**, Alcalde **Killian Darkwater** y **Capitán Lars**; **Gizmo e Izo** en el Casino (3 vías para obtener la confesión grabada); **Neal y Los Cráneos (Vinnie)** en *La Espumadera* (3 vías para recuperar la urna); y **Doc Morbid** + el secreto frigorífico de *Bob's Iguana Bits*.
   - [x] **El Eje / The Hub**: **Granja de Irwin** y recompensa de la mítica **Pistola del .223 («Esa Arma»)**, **Harold** y **Butch Harris**; **Martha Rastello** y los Mercaderes del Agua (contrato de caravana al Refugio 13); **Caravanas Desaparecidas** (Sanguinario y el supermutante moribundo **Tug**); y el **Submundo de El Eje** (**Sheriff Justin Greene** frente a **Decker y Kane**).
   - [x] **Acto II — Necrópolis, Subterráneos, La Cuenca y el Refugio 12**: **Set** y **Garret**; **Subterráneos** y **Ezequiel**; reparación de la **Gran Bomba de Agua** (*Pacto Hidrológico de Necrópolis* para salvar de la sed a los necrófagos); confrontación con **Harry, Barry y Sally** + liberación del Prisionero Necrófago; extracción del **Chip de Agua** en el Refugio 12 y reparación de la planta purificadora del Refugio 13.
   - [x] **Misiones Exteriores de Frontera Ya Operativas**: **Exterior de Lost Hills y El Resplandor (`V13SideQuestGlow`)** (**Cabbot**, **Paladín Talus**, holodisco de Dennis Allen y **Rifle Láser Wattz 2000**) y **Exterior de El Boneyard / Adytum (`V13SideQuestBoneyard`)** (**Gabriel**, **Smitty**, **Nicole** y nido de la Madre Sanguinario).

6. **Los 6 Encuentros Especiales Clásicos de 1997 (6/6 Completados)**
   - [x] **1. Cabina Policial Británica (TARDIS)** → **Sensor de Movimiento** funcional para el Pip-Boy.
   - [x] **2. Camión de Nuka-Cola Volcado** → Alijo de chapas escalado por Suerte (`1000 + Luck × 976`).
   - [x] **3. Platillo Volante Estrellado del Área 51** → **Bláster Alienígena** y **Cuadro de Terciopelo de Elvis («El Rey»)**.
   - [x] **4. La Huella Gigante de Godzilla** → Viajero aplastado, **RobCo Stealth Boy 3001** y terminal paleontológico.
   - [x] **5. El Concesionario de Coches Usados de Bob** → Lote de Corvegas y la legendaria **Red Ryder LE BB Gun**.
   - [x] **6. Patrick el Celta** → Conversación doblada junto a la hoguera, balada gaélica *Na Fianna*, Medallón Gaélico y **+1 Carisma permanente**.

7. **Doble Edición Autónoma (ES + EN) y Auditoría Automatizada de 25 Checks**
   - [x] `46.659` registros propios (`HEDR v1.00`), `26` misiones, `57` scripts Papyrus compilados, `1.372` clips Lip-Sync `.fuz` (`1.421` `.fuz` en `Main.ba2`), `64` ruedas de diálogo (`SCEN`), `5` facciones de comerciantes y **`24/24` (ES) + `25/25` (EN) comprobaciones QA superadas (`0` advertencias, `0` errores)**.

---

### ✅ Fase 2 — COMPLETADO EN `v1.0.0` (*Capítulo 2: El Ejército Mutante, El Maestro y el Exilio*)

- [x] **1. Expansión del Acto III — Interior Multinivel de Lost Hills e Interior de El Resplandor (`ZAX 1.2`)**:
  - Búnker multinivel de la Hermandad del Acero con diálogos completos para **John Maxson**, **Rhombus**, **Mathia**, la **Escriba Jefe Vree** (**Holocinta de Autopsia de Supermutantes**) y **Honor de Acero** (**Caballero Kyle**, **Intendente Michael**, **Iniciado Lorenzo** y Servoarmadura T-51b), además del interior subterráneo de West Tek con la supercomputadora **ZAX 1.2**.
- [x] **2. Cuarta Compañera Clásica — *Katja* (Seguidores del Apocalipsis)**:
  - Reclutamiento completo, diálogos doblados y menú táctico para **Katja** en la Biblioteca de El Boneyard junto a **Nicole** y **Talius** (*El Espía de los Seguidores*), completando el cuarteto clásico (*Ian, Tycho, Katja y Albóndiga*).
- [x] **3. Expansión del Acto IV — Conflicto Civil de Adytum, Forja de Adytum e Infiltración en Mariposa**:
  - Trama de **Jon Zimmerman**, los **Reguladores de Caleb** frente a **Los Espadas de Razor** y **Gabriel**, mejora a **Rifle de Plasma Turbo Winchester P94** con **Smitty** y endurecimiento químico de T-51b con **Miles**.
  - Infiltración multi-vía en **Mariposa** (túnica púrpura de la Catedral, desactivación de campos de fuerza, patrullas de Nocturnos, enfrentamiento doblado con **El Teniente «Lou»** y secuencia de autodestrucción en 180 s).
- [x] **4. Expansión del Acto V (Orden Libre 1997) — La Catedral, El Maestro, Invasiones y Epílogo del Exilio**:
  - Infiltración ante **Hermana Laura** («Rosa Roja»), **Padre Lasher** y **Morpheus**, obtención del **Anulador Psíquico** con **Gideon** para cruzar el Pasillo de la Revulsión.
  - Las **3 vías canónicas frente al Maestro** con síntesis multivoz (`V13TheMasterTriVoice`): **Holocinta de Vree**, **Combate Militar** u **Ojiva Nuclear de 240 s**.
  - **Calendario cronológico de Invasiones Mutantes (1997) y 5 Encuentros del Yermo**, más el **Epílogo Jugable del Exilio (10 de mayo de 2162)** con **Jacoren** (*«Eres un héroe... y tienes que marcharte»*) y el campamento de Arroyo (**Theresa** y **Lyle**).

### ✅ Fase 3 — COMPLETADO EN `v2.0.0` (*Gran Expansión de Mundo, Horizonte LOD, Ingeniería Civil y Exploración Libre — `15–25+ Horas`*)

- [x] **1. 6 Biomas Regionales de California y Pirámide Terrain LOD 3D (`598` Celdas Totales)**:
  - Ampliación de «Sur de California (`WRLD 0x01003400`)» a una malla topográfica **`24×24` (`576` celdas exteriores `LAND` rodeando las `400` jugables) + `22` interiores**, diferenciada en **6 biomas regionales**, con **`85` mallas `.BTR` en `Main.ba2`** y **`170` atlas `.DDS` `DXT5` en `Textures.ba2`**.
- [x] **2. Ingeniería Civil Prebélica e Hitos de Horizonte**:
  - **`21` corredores de autopistas 3D** con pórticos y cartelería californiana no-Boston, **`6` puentes**, **`4` viaductos colapsados de doble piso**, **canales de hormigón de L.A. y acueductos metálicos**, **`3` líneas eléctricas de alta tensión animadas** con catenarias y el ferrocarril **Southern Pacific** con puente de caballetes y tren descarrilado de 8 vagones.
- [x] **3. Nuevo Junktown en 5 Distritos, Reliquias y Ruinas 3D Dinámicas**:
  - Reconstrucción de **Junktown en 5 distritos amplios** con guardias acorazados 3D; nuevas reliquias en Shady Sands (vitrina del GECK, mapa del Éxodo, plano del Refugio 15 y estela); y transformación exterior dinámica de **Mariposa** y **La Catedral** en ruinas 3D humeantes tras su destrucción, junto a la terminal canónica de autodestrucción y la compuerta sellada del Refugio 13.
- [x] **4. 23 Nuevos POIs (`38` Marcadores), Red de Pistas y Modo Exploración Libre por Defecto**:
  - **`17` edificios abiertos + `6` interiores breves** (`426` NavMeshes), **`49` defensores**, **`22` notas**, **`12` terminales locales + `8` rumores**, **`10` maletas**, **`12` cajas fuertes** y **`8` llaves**. **Modo Exploración Libre activado por defecto** (pausa las invasiones en 2287) e integra todos los arreglos de `v1.0.1–v1.0.6`.
- [x] **5. Escala Binaria y QA Automatizado (`v2.0.0`)**:
  - **`54.441` registros propios en ESP** (`56.495` entradas totales, `HEDR v1.00`), **`49.356` construcciones 3D (`REFR`)**, **`427` NPCs colocados (`137` arquetipos)**, **`29` misiones**, **`60` scripts Papyrus**, **`78` ruedas de diálogo**, **`1.563+` líneas `.fuz` (`1.611` en `Main.ba2`)**, **`45` `.nif`**, **`49` materiales**, **`221` texturas `.dds`**, verificados con `29/29` (ES) + `30/30` (EN) + `3.731/3.731` en `verify_v13_mod.py` (`0` errores).
