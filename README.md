# Fallout 4 — Vault 13 Chronicles / Crónicas del Refugio 13 (2161)
### Standalone Recreation of *Fallout 1 (1997)* Inside Fallout 4 — Custom Southern California Worldspace, 1:1 Pip-Boy Map, Radio, Classic Companions & Multi-Path Quests (English & Spanish Editions)

[![License: MIT & Open Permissions](https://img.shields.io/badge/License-MIT%20%28100%25%20Open%20Permissions%29-brightgreen.svg)](LICENSE)
[![Nexus Mods](https://img.shields.io/badge/Nexus%20Mods-Fallout%204%20%23111327-da8e35.svg)](https://www.nexusmods.com/fallout4/mods/111327)
[![Official Trailer](https://img.shields.io/badge/YouTube-Official%20Trailer-ff0000.svg)](https://youtu.be/f4HKP1jbSHs)
[![Fallout 4 Compatibility](https://img.shields.io/badge/Fallout%204-1.10.163%20%2B%20Next--Gen%2FAE%20%28HEDR%201.0%20%2F%20BA2%20v1%29-blue.svg)](#universal-compatibility)
[![Zero Dependencies](https://img.shields.io/badge/Requirements-Base%20Fallout4.esm%20Only%20%280%20CC%20%2F%200%20DLC%20%2F%200%20F4SE%29-orange.svg)](#universal-compatibility)
[![Release Status](https://img.shields.io/badge/v2.0.3-World%2C%20LOD%20%26%20CK%2FxEdit%20Clean%20%2830%2F30%20QA%20Passed%29-success.svg)](ROADMAP.md)

![Vault 13 Chronicles v2.0 Header Banner](NEXUS_MEDIA_PACK/01_CABECERAS_MOD_NEXUS/00_HEADER_NEXUS_1920x1080_EN_v2.jpg)

> **🌍 Language Navigation & Direct Downloads / Navegación y Descarga Directa:**
> - 🎬 **[Watch Showcase Trailer on YouTube / Ver Tráiler en YouTube (`youtu.be/f4HKP1jbSHs`)](https://youtu.be/f4HKP1jbSHs)** *(plus new 4K60 v2.0 bilingual masters in [`KIT_CAMTASIA_TRAILER_V2_EN/`](KIT_CAMTASIA_TRAILER_V2_EN/) & [`KIT_CAMTASIA_TRAILER_V2_ES/`](KIT_CAMTASIA_TRAILER_V2_ES/))*
> - 🧡 **[Nexus Mods Unified Page (EN & ES Main Files + AR2 Patch — `#111327`)](https://www.nexusmods.com/fallout4/mods/111327)** · 🌐 **[Portal — videotutoriales.com](https://videotutoriales.com/)**
> - 🇺🇸 **[English Documentation (Features, v2.0 Overhaul, Pip-Boy Worldspace, Status & Installation)](#english-documentation)**
> - 🇪🇸 **[Documentación en Español (Novedades v2.0, Aportaciones Clave, Estado Actual e Instalación)](#documentación-en-español)**
> - 📦 **[Download Complete Playable `.zip` Packages (EN & ES) — `v2.0.3`](https://github.com/0utKast/fallout4-vault13-chronicles/releases)**
>   - 🇺🇸 `Vault13Chronicles_EN_v2.0.3.zip` *(100% Pure English Edition — Save-compatible with `v2.0.0`–`v2.0.2`)*
>   - 🇪🇸 `CronicasDelRefugio13_ES_v2.0.3.zip` *(Edición 100% en Español — Compatible con partidas `v2.0.0`–`v2.0.2`)*
>   - 🧩 `Vault13Chronicles_AR2_EntrancePatch_v2.0.0.zip` *(Optional zero-slot ESPFE patch for America Rising 2)*
> - 🗺️ **[Detailed Engineering Roadmap (`ROADMAP.md`)](ROADMAP.md)** · 📜 **[1997 Lore Bible (`CANON_FALLOUT_1_1997.md`)](CANON_FALLOUT_1_1997.md)** · ⚖️ **[Credits & Open Permissions (`CREDITS.md`)](CREDITS.md)**

---

<a name="english-documentation"></a>
# 🇺🇸 English Documentation

## 1. Overview
**Vault 13 Chronicles (2161)** is a **100% standalone, dependency-free recreation of Interplay's *Fallout: A Post Nuclear Role Playing Game (1997)* built directly inside the Fallout 4 engine**.

Discover the **Vault-Tec Mnemosyne Historical Archive** in the Commonwealth (northwest of Vault 111 / Sanctuary Hills) and step through the **Temporal Bridge** back to **December 5, 2161** as the original **Vault Dweller**—with just **150 days of water** remaining for Vault 13. Travel freely across a custom-engineered **Southern California open worldspace**, navigate directly on your **Pip-Boy 3000 tactical world map**, tune in to **The Hub Radio (84.5 kHz)**, recruit all **4 classic squad companions** (**Ian**, **Desert Ranger Tycho**, **Katja**, and **Dogmeat**), resolve branching 1997 free-order RPG quests from **The Water Chip** through **Mariposa Military Base**, **The Cathedral**, and **May 10, 2162 Exile**, and return to 2287 Commonwealth whenever you wish with every classic weapon and relic you unlock.

---

## 2. Key Technical & Gameplay Contributions

| Pillar | What Makes *Vault 13 Chronicles* Unique |
| :--- | :--- |
| 🗺️ **Custom Open Worldspace, 6 Biomes & 3D Terrain LOD (`v2.0.0`)** | Engineered **`598` total cells (`576` exterior `LAND` cells in a `24×24` frame around the `400` playable `20×20` California cells + `22` interior dungeons, `426` `NAVM`s)** sculpted across **6 California biomes** with an **85-mesh `.BTR` + 170-atlas `.DDS` 3D Terrain LOD pyramid**, paired 1:1 with a **custom `2048×2048` BC1 Pip-Boy World Map** (`38` discoverable `MapMarkers`, live cursor, quest markers & fast travel). |
| 🛣️ **Pre-War Civil Engineering, 5-District Junktown & Dynamic Ruins (`v2.0.0`)** | Traverse **21 cracked-asphalt 3D highway corridors** with overhead gantries & California billboards, **6 bridges**, **4 collapsed L.A. viaducts**, concrete flood channels & steel aqueducts, **3 wind-animated high-voltage power lines**, and the abandoned **Southern Pacific Railway** (trestle & 8-car wreck) — plus a rebuilt **5-district Junktown** with armored 3D guards, Shady Sands relics, and **dynamic smoking 3D ruins** for Mariposa & The Cathedral! |
| 🧭 **23 Free-Exploration POIs & Free Exploration Mode Default (`v2.0.0`)** | Uncover **17 open-world POIs + 6 new short interiors** tied together by **22 clue notes, 12 local terminals + 8 town rumors, 10 suitcases, 12 safes, and 8 keys** alongside **49,356 placed 3D constructions** and **427 placed NPCs (`137` archetypes)** (`15–25+ hours` total). **Free Exploration Mode is ENABLED by default** (pausing the 1997 invasion timer when in 2287). |
| 📻 **Dedicated 2161 Radio Station (*The Hub Radio 84.5 kHz*)** | Features **41 original atomic-age songs**, **18 commercial jingles**, and **8 serialized radio dramas** interleaved with **110 reactive voiced DJ news broadcasts** reacting dynamically to the events of 2161. Era-aware scripting (`V13RadioQuestScript.psc`) automatically tunes in upon entering 2161, suppresses anachronistic 2287 Commonwealth stations while in California, and restores your exact 2287 radio settings when you return! |
| 🤝 **All 4 Simultaneous Classic Squad Companions** | Recruit **Ian** (Shady Sands, Colt 6520 10mm Pistol), **Desert Ranger Tycho** (Junktown, Combat Shotgun & Ranger gear), **Katja** (The Boneyard, `.45` SMG & lockpicks), and **Dogmeat 2161** (distinct Raider Dog breed & leather harness)—and **travel with all four simultaneously** across exterior wasteland and interior dungeons using dedicated tactical command menus. |
| 🎭 **True 1997 Multi-Path Free-Order Campaign & 6 Special Encounters** | Full **5-Act Campaign** (`29` quests, all `6` Classic Special Encounters) honorably following *Fallout 1*'s free-order endgame (`1997` canon): **Tandi** (4 paths), **Gizmo** (3 ways), **Necropolis Watershed**, **Lost Hills** & **ZAX 1.2** chess/lore, **Honor of Steel**, **Adytum Civil War & Forge**, **Followers' Spy**, **Mariposa**, **The Cathedral** (3 Master victory paths incl. Vree's Autopsy & Tri-Voice), **May 10, 2162 Exile**, plus **dynamic Mutant Invasion calendar** & **5 Desert Encounters**. |
| 🎙️ **Two 100% Standalone Voiced Editions (EN + ES)** | Every asset is localized natively in two separate builds: **`1,563+` Lip-Sync `.fuz` dialogue clips** (`1,611` `.fuz` files packaged in `Main.ba2`), localized `2048×2048` Pip-Boy maps, localized 3D world signs & lockers, `78` 4-option dialogue wheels (`SCEN`), and `3,742` translated public-release plugin subrecords. |
| 🛠️ **Programmatic Binary Compiler & 30-Check Automated QA** | Built reproducibly from Python (`build_cronicas_refugio_13.py`: `54,441` custom `.esp` records [`56,495` total entries], `29` quests, `60` Papyrus `.psc`/`.pex` state machines, `45` `.nif`, `49` materials, `221` `.dds` textures) and verified by `audit_qa_cronicas_refugio_13.py` (**`29/29` ES & `30/30` EN checks passed, `0` warnings, `0` errors**) + `verify_v13_mod.py` (`3,731/3,731` passed). |

### Custom `2048×2048` Calibrated Pip-Boy Tactical Maps (English & Spanish Editions)
| 🇺🇸 English Pip-Boy Tactical Map (`edition_en/`) | 🇪🇸 Spanish Pip-Boy Tactical Map (`assets/`) |
| :---: | :---: |
| ![English Southern California 2161 Pip-Boy Map](edition_en/assets/textures/interface/pip-boy/V13CaliforniaWorldMap_preview.png) | ![Spanish Southern California 2161 Pip-Boy Map](assets/textures/interface/pip-boy/V13CaliforniaWorldMap_preview.png) |

---

## 3. Complete `v2.0.0` Scope: Chapters 1 & 2 + World & Exploration Overhaul (100% Implemented & QA Verified)

We believe in **100% engineering transparency** for players and fellow modders. Below is the exact breakdown of everything **completed, voiced (EN + ES), QA-verified (`29/29` ES, `30/30` EN, `3,731/3,731` `verify_v13_mod.py`), and playable in `v2.0.0`** (`15–25+ hours`, `54,441` records, `49,356` placed 3D constructions, `598` cells, `427` placed NPCs):

| Module / Region | Status | Details |
| :--- | :---: | :--- |
| **Prologue & Mnemosyne Temporal Bridge (`2287 ↔ 2161`)** | ✅ **100% Done** | Bunker NW of Vault 111, Memory Pod, Relic Hall & unrestricted two-way travel keeping all classic loot. |
| **Vault 13 Hub & Internal Subplots (`CELL 0x01002100`, `0x01002200`)** | ✅ **100% Done** | Overseer Jacoren, Lyle, Calvin, Cindy, Medical Officer, Scout Ed's corpse, Theresa's rebel faction & water theft investigation. |
| **Southern California Open Worldspace & Pip-Boy Map (`WRLD 0x01003400`)** | ✅ **100% Done (`v2.0`)** | `576` exterior `LAND` cells (`24×24` framing `400` playable cells), `6` biomes, `85` `.BTR` + `170` `.DDS` Terrain LOD, `38` `MapMarkers`, EN & ES `2048×2048` Pip-Boy maps & civil engineering (highways, bridges, viaducts, L.A. canals, power lines, Southern Pacific railway). |
| **23 Free-Exploration POIs & 5-District Junktown (`v2.0`)** | ✅ **100% Done (`v2.0`)** | `17` seamless open buildings + `6` new short interiors (`22` total interior cells, `426` `NAVM`), cross-linked clues/safes/suitcases/keys, rebuilt **5-district Junktown**, Shady Sands relics, dynamic 3D ruins (Mariposa/Cathedral) & Free Exploration Mode ON by default. |
| **The Hub Radio (`84.5 kHz`)** | ✅ **100% Done** | `41` atomic-age songs, `18` jingles & `8` radio dramas + `110` reactive voiced DJ broadcasts (EN & ES) + automatic 2161/2287 radio switching. |
| **Shady Sands, Northern Khans & Act I: Vault 15 Ruins** | ✅ **100% Done** | Aradesh, Razlo's Radscorpion antidote for Jarvis, Diana & Gwen, **4-way Tandi Rescue**, Garl Death-Hand & Vault 15 rockslide holotape. |
| **Junktown (Killian, Gizmo, The Skulz & Doc Morbid)** | ✅ **100% Done** | Hitman Kenji, 3-way Gizmo taped confession, Neal's urn & Vinnie's Skulz, Doc Morbid's clinic & *Iguana Bob* cooler secret. |
| **The Hub (Irwin's Farm, Water Merchants, Caravans & Decker)** | ✅ **100% Done** | **.223 Pistol ("That Gun")**, Harold, Butch Harris, Martha Rastello's water caravan contract, Missing Caravans Deathclaw & Tug, Sheriff Greene vs. Decker & Kane. |
| **Act II: Necropolis, Underground, Watershed & Vault 12 Finale** | ✅ **100% Done** | Set & Garret, Underground ghouls & Ezekiel, Great Water Pump moral pact, Super Mutants **Harry, Barry & Sally** + Ghoul Prisoner, **Vault 12 Water Chip** extraction & Vault 13 restoration! |
| **Frontier & Boneyard Quests (The Glow, Honor of Steel, Adytum, Followers)** | ✅ **100% Done** | Cabbot, Paladin Talus & Sgt. Allen's holodisk (**Wattz 2000**); **Honor of Steel** (Knight Kyle, Michael, Rhombus, Lorenzo, **T-51b**); **Adytum Civil War** (Zimmerman/Regulators vs. Razor/Blades & Gun Runners); **Forge of Adytum** (Miles & Smitty: **Winchester P94 Turbo** & **Hardened T-51b**); **Followers' Spy** (Nicole, Talius & Heather). |
| **All 4 Classic Companions: *Ian*, *Tycho*, *Katja* & *Dogmeat 2161*** | ✅ **100% Done** | Simultaneous 4-companion squad travel with authentic loadouts and tactical command menus. |
| **All 6 Classic Special Encounters + 5 Desert Encounters & Invasions** | ✅ **100% Done** | TARDIS (+ Motion Sensor), Area 51 UFO (+ Alien Blaster & Elvis Painting), Nuka-Cola Truck, Giant Footprint, Bob's Car Mart (+ Red Ryder LE), Patrick the Celt (+1 CHR), **5 Wasteland Encounters** & **1997 Mutant Invasion calendar**. |
| **Act III Interior: Multi-Level Lost Hills & Subterranean West Tek (`ZAX 1.2`)** | ✅ **100% Done** | 4-level Brotherhood Bunker with John Maxson, Rhombus, **Head Scribe Vree's Autopsy Holodisk**, plus full subterranean West Tek facility featuring interactive **ZAX 1.2** chess & FEV lore dialogue. |
| **Act IV: Mariposa Military Base & The Lieutenant ("Lou")** | ✅ **100% Done** | Multi-path infiltration (Cathedral purple robe disguise, patrol radio/science/explosives forcefield emitters, Nightkin, voiced **Lieutenant** showdown & 180s Vats self-destruct escape). |
| **Act V: The Cathedral, The Master (3 Paths) & May 10, 2162 Exile** | ✅ **100% Done** | **Sister Laura** ("Red Rose"), **Father Lasher**, **Morpheus**, **Gideon** & **Psychic Nullifier**, **3 canonical Master victory paths** with Tri-Voice synthesis (`V13TheMasterTriVoice`: Vree's Autopsy proof, Combat, or Sublevel IV 240s Nuke) & playable **May 10, 2162 Exile** + Arroyo Camp. |

*(See [`ROADMAP.md`](ROADMAP.md) and [`INFORME_CAPITULO_1_HOJA_DE_RUTA.md`](INFORME_CAPITULO_1_HOJA_DE_RUTA.md) for FormID-level checklists).*

---

## 4. In-Game Screenshot Showcase (`1920×1080`)

| Vault 13 Overseer Jacoren Briefing | 4-Way RPG Choice: Rescuing Tandi |
| :---: | :---: |
| ![Overseer Jacoren Briefing](NEXUS_MEDIA_PACK/02_20_CAPTURAS_GALERIA_1920x1080/03_Overseer_Jacoren_Water_Chip_Briefing.jpg) | ![Rescuing Tandi 4 Ways](NEXUS_MEDIA_PACK/02_20_CAPTURAS_GALERIA_1920x1080/08_Rescuing_Tandi_4_Way_RPG_Choices.jpg) |
| **Junktown: Confronting Crime Boss Gizmo & Izo** | **Necropolis Watershed: Super Mutant Harry** |
| ![Junktown Gizmo Casino](NEXUS_MEDIA_PACK/02_20_CAPTURAS_GALERIA_1920x1080/11_Junktown_Crime_Boss_Gizmo_Casino.jpg) | ![Necropolis Super Mutant Harry](NEXUS_MEDIA_PACK/02_20_CAPTURAS_GALERIA_1920x1080/19_Necropolis_Watershed_Super_Mutant_Harry.jpg) |
| **Special Encounter: Area 51 Crashed UFO & Elvis** | **Special Encounter: 1960s TARDIS & Motion Sensor** |
| ![Area 51 Crashed UFO](NEXUS_MEDIA_PACK/02_20_CAPTURAS_GALERIA_1920x1080/14_Special_Encounter_Area51_Crashed_UFO.jpg) | ![1960s TARDIS Box](NEXUS_MEDIA_PACK/02_20_CAPTURAS_GALERIA_1920x1080/15_Special_Encounter_1960s_TARDIS_Box.jpg) |

*(Browse all 20 full-resolution screenshots in [`NEXUS_MEDIA_PACK/02_20_CAPTURAS_GALERIA_1920x1080/`](NEXUS_MEDIA_PACK/02_20_CAPTURAS_GALERIA_1920x1080/)).*

---

<a name="universal-compatibility"></a>
## 5. Universal Compatibility & Open Modding Stance
- **Natively Compatible Out-of-the-Box With:**
  - **Fallout 4 `1.10.163`** *(Pre-Next-Gen / GOG / Downgraded)*
  - **Fallout 4 `1.10.980+`** *(Next-Gen / Anniversary Edition)*
- **Binary Engineering Standards:**
  - Plugin Header: **`HEDR v1.00`** with 100% of custom FormIDs allocated at `>= 0x01000800`.
  - Archives: **`BTDX Version 1`** (`GNRL v1` & `DX10 v1` — never `v7/v8`, so no backport patchers are needed on `1.10.163`).
- **Zero Lock-In:** Requires **only `Fallout4.esm`**. **Zero** Creation Club content, **zero** DLCs, **zero** F4SE/DLLs, and **zero** third-party mod dependencies (plus optional zero-slot ESPFE compatibility patch for *America Rising 2*). Released under **100% Open Permissions (MIT)**.

---

## 6. Installation & How to Start In-Game

> [!IMPORTANT]
> **Save Compatibility Notice (`v0.9.x` / `v1.0.x` → `v2.0.3`; `v2.0.0`–`v2.0.2` → `v2.0.3` Safe):** `v2.0.3` is a **100% save-compatible Creation Kit (CKPE) & xEdit structural cleanup for `v2.0.0`, `v2.0.1`, and `v2.0.2` saves** (zero FormID shifts — `54,438 / 54,438` parity; canonical `NAVM`/`NAVI (cy, cx)`, `NAVI -> CELL -> WRLD -> QUST -> LCTN` `GRUP` order, `LCTN LCSR` for all 38 California `MapMarkers`, all 54 CK-required persistent base types, `PACK`/`NPC_`/`DIAL` fixes; `0` errors/warnings/unused/light hints in `FO4Dump -check`; plus all `v2.0.1` & `v2.0.2` fixes). The `v2.0.x` branch expands the exterior worldspace to `576` cells (`24×24`) + `22` interiors, rebuilds Junktown into 5 spacious districts, adjusts terrain plateaus, and adds extensive civil infrastructure & 23 POIs whose persistent transforms Fallout 4 bakes into `.fos` savegames, so it is **NOT compatible with existing `v0.9.x` or `v1.0.x` savegames**. Players finishing an ongoing earlier campaign can keep using **`v1.0.6` or `v0.9.3` in Nexus Mods "Old Files" (`#111327`)**.

1. **Download Your Preferred Standalone Edition** from **[Nexus Mods (`#111327`)](https://www.nexusmods.com/fallout4/mods/111327)** or **[GitHub Releases](https://github.com/0utKast/fallout4-vault13-chronicles/releases)**:
   - **English Edition:** `Vault13Chronicles_EN_v2.0.3.zip`
   - **Spanish Edition:** `CronicasDelRefugio13_ES_v2.0.3.zip`
   - **Optional America Rising 2 Compatibility Patch:** `Vault13Chronicles_AR2_EntrancePatch_v2.0.0.zip`
2. **Install via Mod Manager or Manually:**
   - **Vortex / Mod Organizer 2 (Recommended):** Install the `.zip` archive directly and enable `Vault13Chronicles.esp`.
   - **Manual:** Extract `Vault13Chronicles.esp`, `Vault13Chronicles - Main.ba2`, and `Vault13Chronicles - Textures.ba2` into your `Fallout 4\Data` directory and enable `*Vault13Chronicles.esp`.
3. **Start Your Journey:**
   - Load any clean save without prior Vault 13 Chronicles history (or start a new game). Your Pip-Boy automatically marks the **Vault-Tec Mnemosyne Historical Archive** bunker in the Commonwealth (northwest of Vault 111 / Sanctuary Hills).
   - Enter the bunker and activate the **Neural Simulation Mainframe** beside the Memory Pod to cross into **Vault 13 (December 5, 2161)**.

---

## 7. Architecture, Repository Layout & Reproducible Build Pipeline

```mermaid
flowchart LR
    subgraph GEN["Procedural Asset & Map Generators"]
        WM["generate_v13_worldmap_dds.py\n• 2048x2048 BC1 Pip-Boy Map\n• Shared 3D Heightfield (400 LAND)"]
        JT["generate_v13_junktown_3d_assets.py\n• Custom NIF Meshes & Signs\n• Monuments, Master Throne & Lockers"]
        EN_TEX["edition_en/generate_v13_textures_en.py\n• Localized English DDS Maps & Signs"]
    end

    subgraph COMP["Binary Plugin & Archive Builders"]
        PSC["papyrus_src/*.psc (60 ES)\nedition_en/papyrus_src/*.psc (60 EN)"]
        BLD_ES["build_cronicas_refugio_13.py\n54,441 .esp Records (HEDR 1.0)\n+ BTDX v1 .ba2 + 85 BTR / 170 DDS LOD"]
        BLD_EN["edition_en/build_cronicas_refugio_13_en.py\n+ translations_en.json (3,742 subrecords)"]
    end

    subgraph QA["30-Check Automated Binary QA"]
        AUD["audit_qa_cronicas_refugio_13.py\n• Cross-FormID vs Fallout4.esm\n• QUST <-> PEX 1:1 Sync\n• FUZ Lip-Sync + LAND Z + 3D LOD"]
    end

    WM --> BLD_ES
    JT --> BLD_ES
    PSC --> BLD_ES
    EN_TEX --> BLD_EN
    BLD_ES --> BLD_EN
    BLD_ES --> AUD
    BLD_EN --> AUD
```

### Repository Structure
- [`build_cronicas_refugio_13.py`](build_cronicas_refugio_13.py) — Primary binary `.esp` (`54,441` custom records [`56,495` total items]) and `.ba2` (`v1`) compiler for the Spanish base build.
- [`generate_v13_worldmap_dds.py`](generate_v13_worldmap_dds.py), [`v13_biomes_and_horizon.py`](v13_biomes_and_horizon.py) & [`v13_terrain_lod.py`](v13_terrain_lod.py) — Generates the `2048×2048` BC1 Pip-Boy tactical map, `576` exterior `LAND` cells across 6 California biomes, and `85` `.BTR` + `170` `.DDS` 3D Terrain LOD assets.
- [`v13_civil_engineering.py`](v13_civil_engineering.py) & [`v13_exploration_pois.py`](v13_exploration_pois.py) — Constructs 21 3D highway corridors, bridges, L.A. viaducts/canals, high-voltage power lines, Southern Pacific railway, and all 23 Free-Exploration POIs (`17` open + `6` new interiors).
- [`generate_v13_junktown_3d_assets.py`](generate_v13_junktown_3d_assets.py), [`generate_v13_monuments_3d.py`](generate_v13_monuments_3d.py) & [`v13_opt_helpers.py`](v13_opt_helpers.py) — Procedural 3D `.nif` mesh, `.bgsm` material, and `BC1` mipmapped `.dds` texture generators (`45` `.nif`, `49` `.bgsm`/`.bgem`, `221` `.dds` textures across the build).
- [`papyrus_src/`](papyrus_src/) & [`papyrus_out/`](papyrus_out/) — All `60` Papyrus quest, companion, radio, creature AI, weapon effect, and terminal state-machine scripts (`.psc` & compiled `.pex`).
- [`edition_en/`](edition_en/) — Complete standalone English localization pipeline (`translations_en.json`, `generate_v13_textures_en.py`, `sync_papyrus_en.py`, `synthesize_voices_and_radio_en.py`, `build_cronicas_refugio_13_en.py`, `papyrus_src/`, and `build_out/`).
- [`audit_qa_cronicas_refugio_13.py`](audit_qa_cronicas_refugio_13.py) & [`verify_v13_mod.py`](verify_v13_mod.py) — 6-module (`29/29` ES, `30/30` EN) + 6-layer (`3,731/3,731`) binary integrity, quest/Papyrus sync, `.fuz` Lip-Sync, terrain Z-alignment, LOD, and `.ba2` asset chain audit suite.
- [`radio_music/`](radio_music/) — Original vintage atomic-age soundtrack tracks for *The Hub Radio / Radio El Eje (84.5 kHz)*.
- [`CANON_FALLOUT_1_1997.md`](CANON_FALLOUT_1_1997.md), [`ROADMAP.md`](ROADMAP.md), [`INFORME_CAPITULO_1_HOJA_DE_RUTA.md`](INFORME_CAPITULO_1_HOJA_DE_RUTA.md) — Historical 1997 canon bible and engineering roadmaps.
- [`NEXUS_MEDIA_PACK/`](NEXUS_MEDIA_PACK/) — Official `v2.0` banners (`1920×1080` & `1400×400`), `12` v2.0 showcase captures, and `20` full-HD campaign screenshots.

### Running the Automated QA Suite
```powershell
# Audit Spanish build (29/29 checks)
python audit_qa_cronicas_refugio_13.py

# Audit English build including full localization verification (30/30 checks)
python audit_qa_cronicas_refugio_13.py --en
```

---
---

<a name="documentación-en-español"></a>
# 🇪🇸 Documentación en Español

![Cabecera Crónicas del Refugio 13 v2.0](NEXUS_MEDIA_PACK/01_CABECERAS_MOD_NEXUS/00_HEADER_NEXUS_1920x1080_ES_v2.jpg)

## 1. Descripción General
**Crónicas del Refugio 13 (2161) — Versión 2.0.0** es una **recreación autónoma y sin dependencias externas de 15–25+ horas del mítico *Fallout: A Post Nuclear Role Playing Game (1997)* construida íntegramente dentro del motor de Fallout 4**.

Adéntrate en el **Archivo Histórico Mnemosyne de Vault-Tec** en la Commonwealth (al noroeste del Refugio 111 / Sanctuary Hills) y cruza el **Puente Temporal** hasta el **5 de diciembre de 2161** en la piel del **Morador del Refugio** original, cuando el Chip Controlador de Agua acaba de quemarse y solo quedan **150 días de reservas potables**. Recorre libremente un **mundo exterior de elaboración propia (Sur de California 2161)** perfectamente seguible desde el **mapa táctico de tu Pip-Boy**, sintoniza **Radio El Eje (84.5 kHz)**, viaja acompañado por los **4 compañeros clásicos simultáneos** (**Ian**, **el Ranger Tycho**, **Katja** y **Albóndiga**), resuelve toda la campaña original de 1997 en **orden libre** hasta el **Exilio del 10 de mayo de 2162** y regresa a la Commonwealth de 2287 cuando quieras conservando todas las armas y reliquias clásicas desbloqueadas.

---

## 2. Aportaciones Clave e Innovaciones Técnicas del Proyecto

1. **🗺️ Mundo Exterior Propio («Sur de California 2161»), 6 Biomas y Terrain LOD 3D (`WRLD 0x01003400`):**
   - **598 celdas totales (`576` celdas exteriores de terreno `LAND` en malla `24×24` rodeando las `400` celdas jugables + `22` interiores)** repartidas en **6 biomas californianos reales** y apoyadas por **85 mallas `.BTR` + 170 atlas `.DDS` de Terrain LOD 3D**, más **49.356 construcciones 3D colocadas**, **21 corredores de autopistas 3D**, pórticos y cartelería californiana no-Boston, **6 puentes**, **4 viaductos colapsados de L.A.**, canales fluviales, acueductos, **3 tendidos de alta tensión**, el ferrocarril **Southern Pacific** (con tren descarrilado de 8 vagones), un **nuevo Junktown en 5 distritos** y ruinas 3D dinámicas para Mariposa y La Catedral.
   - **Mapa Táctico `2048×2048` BC1 integrado en el Pip-Boy (`V13CaliforniaWorldMap_d.dds`)** proyectado 1:1 sobre las coordenadas reales del mundo (EN y ES), **`38` marcadores de mapa descubribles** y **23 nuevos POIs de exploración libre** (17 abiertos + 6 nuevos interiores) con **Modo Exploración Libre activo por defecto** (pausa las invasiones en 2287).
2. **📻 Emisora Propia de 2161 — *Radio El Eje / The Hub Radio (84.5 kHz)* (`V13RadioQuestScript.psc`):**
   - Incluye **41 canciones originales de estética años 40/50 de la era atómica**, **18 cuñas publicitarias**, **8 radionovelas** y **110 boletines informativos reactivos doblados** (en español en la edición ES y en inglés en la edición EN) que narran las consecuencias de tus actos en Nueva California en 2161.
   - **Conmutación temporal inteligente:** Al cruzar a 2161 sintoniza la radio de Nueva California y silencia las emisoras anacrónicas de 2287 (Diamond City Radio, Radio Libertad, etc.), restaurando automáticamente tu configuración original al volver a la Commonwealth.
3. **🤝 Escuadrón con los 4 Compañeros Clásicos Simultáneos (*Ian*, *Ranger Tycho*, *Katja* y *Albóndiga 2161*):**
   - Recluta a **Ian** en Shady Sands (con su clásica **Colt 6520 de 10 mm**), al **Ranger del Desierto Tycho** en Junktown (con su **Escopeta de Combate** y armadura de Ranger), a **Katja** en El Boneyard (con su subfusil del `.45`, cuchillos y ganzúas) y a **Albóndiga 2161** (con su aspecto clásico de Perro de Presa y arnés de cuero con correas, distinto del Pastor Alemán de Fallout 4).
   - **Viaja con los cuatro a la vez** tanto por el desierto de California como por todos los interiores del mod, gestionándolos mediante menús tácticos propios.
4. **🎭 Campaña Completa en Orden Libre (1997), Invasiones Dinámicas y Misiones Multi-Vía:**
   - **Capítulo 1 (El Chip de Agua):** Rescate de **Tandi** por 4 vías, Refugio 15, **Gizmo** por 3 vías, **Neal y Los Cráneos**, **Doc Morbid**, **Granja de Irwin** (**Pistola del .223**), **Mercaderes del Agua**, **Caravanas Desaparecidas**, **Sheriff Greene frente a Decker**, y **Necrópolis / Cuenca / Refugio 12** (**Gran Bomba de Agua**, **Harry, Barry y Sally**).
   - **Capítulo 2 (El Ejército Mutante, El Maestro y el Exilio):** Interior multinivel de **Lost Hills** (John Maxson, Rhombus, **Holocinta de Autopsia de Vree**), complejo subterráneo de **El Resplandor / West Tek** (**ZAX 1.2** interactivo), **Honor de Acero (T-51b)**, **Guerra Civil y Forja de Adytum** (**Winchester P94 Turbo** y **T-51b Endurecida**), **Espía de los Seguidores** (**Nicole**, **Talius**, **Heather**), **Mariposa** (túnica púrpura, campos de fuerza, **El Teniente «Lou»** y autodestrucción), **La Catedral** (**Hermana Laura**, **Padre Lasher**, **Morpheus**, **Gideon**, **Anulador Psíquico** y las **3 vías frente al Maestro** con síntesis multivoz `V13TheMasterTriVoice`), **Epílogo jugable del Exilio (10 de mayo de 2162)**, **calendario cronológico de invasiones supermutantes** y **5 Encuentros del Yermo**.
5. **🛸 Los 6 Encuentros Especiales Míticos de *Fallout 1* (6 de 6 Implementados):**
   - **Cabina Policial Británica TARDIS** (otorga un **Sensor de Movimiento** funcional para el Pip-Boy), **OVNI Estrellado del Área 51** (**Bláster Alienígena** + **Cuadro 3D en Terciopelo de Elvis «El Rey»**), **Camión de Nuka-Cola Volcado** (`1000 + Suerte × 976` chapas), **La Huella Gigante de Godzilla** (**RobCo Stealth Boy 3001**), **Concesionario de Coches de Bob** (**Red Ryder LE BB Gun**) y **Patrick el Celta** (rueda de diálogo doblada junto a la hoguera, balada gaélica *Na Fianna* y **+1 Carisma permanente**).
6. **🛠️ Ingeniería Binaria Reproducible, Doblaje Lip-Sync Completo y Auditoría QA Automatizada:**
   - Dos ediciones autónomas 100% independientes (Español e Inglés) con **`1.563+` clips de voz Lip-Sync `.fuz`** referenciados (`1.611` `.fuz` y `2.050` archivos en `Main.ba2`), `54.441` registros propios en `Vault13Chronicles.esp` (`56.495` entradas totales), `427` NPCs colocados (`137` arquetipos), `29` misiones, `60` scripts Papyrus compilados, `78` ruedas de diálogo interactivas (`SCEN`), `45` modelos 3D `.nif`, `49` materiales `.bgsm/.bgem` y `221` texturas `.dds`, verificados al 100% por `audit_qa_cronicas_refugio_13.py` (**`29/29` ES y `30/30` EN con `0` errores**) + `verify_v13_mod.py` (`3.731/3.731`).

---

## 3. Alcance Completo en `v2.0.0` (*Capítulos 1 y 2 + Gran Expansión del Mundo y Exploración*)

Todo el arco histórico de *Fallout 1 (1997)* y la expansión de mundo abierto v2.0 (`15–25+ horas`) están implementados, doblados y verificados sin elementos pendientes:

### ✅ COMPLETADO Y 100% JUGABLE EN `v2.0.0` (*Capítulos 1, 2 y Expansión de Mundo*)
- **Prólogo y Puente Temporal (`2287 ↔ 2161`)**: Búnker del Archivo Mnemosyne al noroeste del Refugio 111 con viaje libre de ida y vuelta, Sala de Reliquias y Modo Exploración Libre activado por defecto (pausa el calendario de invasiones de 1997 al jugar en la Commonwealth).
- **Refugio 13 completo**: Supervisor Jacoren, residentes doblados, cueva de salida con el cadáver de Ed, rebelión interna de Theresa, robo de agua y sellado exterior en el Exilio.
- **Mundo exterior «Sur de California (2161)» expandido (`598` celdas totales)**: `576` celdas exteriores (`24×24` envolviendo `400` jugables) en `6` biomas, pirámide Terrain LOD 3D (`85` `.BTR` + `170` `.DDS`), ingeniería civil prebélica (21 autopistas 3D, pórticos/carteles californianos, 6 puentes, 4 viaductos, canales de L.A., acueductos, 3 líneas eléctricas, ferrocarril Southern Pacific y tren descarrilado), **Junktown reconstruido en 5 distritos**, reliquias en Shady Sands, mapa táctico `2048×2048` en el Pip-Boy (ES y EN), **`38` marcadores** y **23 nuevos POIs de exploración libre** (`17` edificios abiertos + `6` interiores breves en `22` totales).
- **Radio El Eje (`84.5 kHz`) completa**: `41` canciones, `18` cuñas publicitarias, `8` radionovelas y `110` boletines reactivos doblados en español e inglés.
- **Actos I y II completos**: Shady Sands, Refugio 15 (Garl Mano Muerta), Junktown (Killian, Kenji, Gizmo, Skulz, Doc Morbid), El Eje (Irwin, Harold, Butch, Mercaderes del Agua, Caravanas Desaparecidas, Greene vs. Decker), Necrópolis (Set, Subterráneos, Gran Bomba de Agua, Harry/Barry/Sally, Refugio 12) y restauración del Refugio 13.
- **Acto III completo (Interior de Lost Hills e Interior de El Resplandor / West Tek)**: Búnker multinivel de la Hermandad (**John Maxson**, **Rhombus**, **Escriba Jefe Vree** con su **Holocinta de Autopsia**, **Caballero Kyle**, **Michael**, **Lorenzo** y T-51b) + complejo subterráneo de **West Tek** con **ZAX 1.2** interactivo y partida de ajedrez.
- **Misiones de El Boneyard y Cuarto Compañero (*Katja*)**: Guerra civil en Adytum (**Jon Zimmerman**, **Caleb** vs. **Razor**, **Gabriel**), Forja de Adytum (**Miles** y **Smitty**: **Winchester P94 Turbo** y **T-51b Endurecida**), Espía de los Seguidores (**Nicole**, **Talius**, **Heather**) y reclutamiento de **Katja** para viajar con los 4 compañeros clásicos a la vez.
- **Actos IV y V en Orden Libre (Mariposa, La Catedral, El Maestro y Exilio 2162)**: Infiltración en **Mariposa** (túnica púrpura, campos de fuerza, Nocturnos, **El Teniente «Lou»** y autodestrucción en 180 s); infiltración en **La Catedral** (**Hermana Laura**, **Padre Lasher**, **Morpheus**, **Gideon** y **Anulador Psíquico**); las **3 vías canónicas frente al Maestro** con voz triple (`V13TheMasterTriVoice`) —Autopsia de Vree, combate directo u ojiva nuclear en 240 s—; **Epílogo del Exilio (10 de mayo de 2162)** junto a Jacoren y campamento de Arroyo (**Theresa** y **Lyle**).
- **Los 6 Encuentros Especiales (6/6), 5 Encuentros del Yermo e Invasiones Mutantes (1997)** con doble edición autónoma (ES + EN) auditada con `0` errores y `0` advertencias.

---

## 4. Compatibilidad Universal (`1.10.163` + Next-Gen/AE) e Instalación

> [!IMPORTANT]
> **Aviso sobre partidas guardadas (`v0.9.x` / `v1.0.x` → `v2.0.3`; actualización desde `v2.0.0`–`v2.0.2` segura):** `v2.0.3` es una **limpieza estructural para Creation Kit (CKPE) y xEdit 100% compatible con partidas de `v2.0.0`, `v2.0.1` y `v2.0.2`** (cero cambios de FormID — paridad `54.438 / 54.438`; orden `(cy, cx)` en `NAVM`/`NAVI`, orden `NAVI -> CELL -> WRLD -> QUST -> LCTN`, `LCTN LCSR` en los 38 `MapMarkers` de California, 54 bases persistentes exigidas por CK, arreglos en `PACK`/`NPC_`/`DIAL`; `0` errores/advertencias/avisos de luz en `FO4Dump -check`; incluye `v2.0.1` y `v2.0.2`). La rama `v2.0.x` amplía el mundo exterior a `576` celdas (`24×24`) + `22` interiores, reconstruye Junktown en 5 distritos, reajusta mesetas topográficas e incorpora extensas infraestructuras y 23 POIs cuyas coordenadas quedan grabadas en los archivos `.fos`, por lo que **NO es compatible para continuar partidas ya empezadas de `v0.9.x` ni de `v1.0.x`**. Si estás acabando una campaña anterior, **tanto `v1.0.6` como `v0.9.3` siguen disponibles en «Old Files» de Nexus Mods (`#111327`)**.

- **Compatibilidad Nativa Universal:** Funciona directamente y sin parches tanto en **Fallout 4 `1.10.163` (Pre-Next-Gen / GOG / Downgraded)** como en **`1.10.980+` (Next-Gen / Anniversary Edition)** gracias a su cabecera **`HEDR v1.00`** (`FormIDs >= 0x800`) y archivos **`.ba2` Versión 1** (`GNRL v1` y `DX10 v1`).
- **Cero Dependencias y Política Abierta:** Solo requiere `Fallout4.esm` (**0** Creation Club, **0** DLCs, **0** F4SE y **0** mods externos). Incluye parche opcional ligero (ESPFE) para **America Rising 2**. Publicado bajo **Permisos 100% Abiertos (Licencia MIT)**, rechazando cualquier sistema de bloqueo o privatización del *modding*.
- **Instalación Rápida:**
  1. Descarga la edición que prefieras desde **[Nexus Mods (`#111327`)](https://www.nexusmods.com/fallout4/mods/111327)** o **[GitHub Releases](https://github.com/0utKast/fallout4-vault13-chronicles/releases)** (`CronicasDelRefugio13_ES_v2.0.3.zip` en español o `Vault13Chronicles_EN_v2.0.3.zip` en inglés) — y mira el **[Tráiler en YouTube](https://youtu.be/f4HKP1jbSHs)**.
  2. Instálalo con **Vortex / Mod Organizer 2** o extrae `Vault13Chronicles.esp`, `Vault13Chronicles - Main.ba2` y `Vault13Chronicles - Textures.ba2` en `Fallout 4\Data` y activa `Vault13Chronicles.esp`.
  3. Carga una partida limpia tras salir del Refugio 111 y dirígete al marcador del **Archivo Histórico Mnemosyne de Vault-Tec** (al noroeste del Refugio 111) para viajar al **Refugio 13 (5 de diciembre de 2161)**.

---

## 📜 Credits & License / Créditos y Licencia
- **Author / Autor:** **OutKast (`0utKast`)** — [GitHub Profile](https://github.com/0utKast)
- **License / Licencia:** **[MIT License & 100% Open Modding Permissions](LICENSE)** — Free to use, study, modify, translate, and redistribute with attribution. See **[`CREDITS.md`](CREDITS.md)** for complete acknowledgments to **Interplay Productions** (*Fallout*, 1997) and **Bethesda Game Studios** (*Fallout 4*).
