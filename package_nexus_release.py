#!/usr/bin/env python3
# -*- coding: utf-8 -*-
r"""
Packages the Vortex / Mod Organizer 2 ready-to-upload Nexus Mods & GitHub release archives
for 'Vault 13 Chronicles / Crónicas del Refugio 13' (EN + ES) in:
  c:\proyectos_python\Mods_Fallout\cronicas_refugio_13\release_nexus\
"""

import os
import zipfile

THIS_DIR = os.path.dirname(os.path.abspath(__file__))
ES_BUILD_DIR = os.path.join(THIS_DIR, "release_out")
EN_BUILD_DIR = os.path.join(THIS_DIR, "edition_en", "release_out")
RELEASE_DIR = os.path.join(THIS_DIR, "release_nexus")

MOD_FILES = (
    "Vault13Chronicles.esp",
    "Vault13Chronicles - Main.ba2",
    "Vault13Chronicles - Textures.ba2",
)

README_EN = """===============================================================================
VAULT 13 CHRONICLES (2161) - v2.0.3 CK/xEdit Structural Cleanup (EN)
15-25+ Hour Recreation of Classic Fallout 1 (1997) Inside Fallout 4
===============================================================================

1. WHAT'S NEW IN VERSION 2.0.3 & FULL CAMPAIGN SCOPE
----------------------------------------------------
v2.0.3 CK/xEdit CLEANUP (100% SAVE-COMPATIBLE WITH v2.0.0 - v2.0.2 SAVES):
- Full Creation Kit (CKPE) Structural Pass (ZERO FormID shifts!):
  Matched Fallout4.esm NAVM NVNM & NAVI NVMI (cy, cx) order (eliminating 1,570
  pathfinding/assertion lines); reordered top-level GRUPs to canonical
  NAVI -> CELL -> WRLD -> QUST -> LCTN (clearing 401 forced-ref / worldspace
  errors); promoted all 54 CK-required persistent base types (XMarkerHeading,
  interior decals, puddles & pond water) to GRUP 8 (clearing 532 warnings);
  populated LCTN LCSR for all 38 California MapMarkers; converted Act I/II
  bark topics to Misc/Idle and conditioned INFO 0x0100407F; added SpeedMult=100
  on Ian, Tycho & Katja; fixed PACK 0x01001054 CTDA ref (0x01FFFFFF -> 0) and
  PACK 0x01001058 combat override flag; cleared Unique on 9 multi-instance
  NPC templates; and re-bucketed boundary REFR 0x010B0399 into cell (-1, 0).

v2.0.2 STRUCTURAL CLEANUP (INCLUDED):
- Full Creation Kit & xEdit Structural Cleanup (ZERO FormID shifts!):
  Reordered subrecords to canonical Fallout4.esm layout across QUST, TERM,
  INFO, WEAP, ACTI, and WRLD; stripped raw 4-byte localized string residues
  (STAT/ACTI/LIGH/MGEF/ARMO) and unresolved DLC06 Door Links/MNAM entries from
  cloned Vault 12 NAVM (0x01002AFF); added missing TES4 INCC, STAT DNAM, and
  FACT VENV; restored PACK PKDT Type (0x12) & PSDT Month (0x00); symmetrized
  V13TugPacifistFaction reactions; added missing NAVM 0x01002740 to NAVI and
  fixed NAVI (cx, cy) coordinate order; made all exterior/skirt CELL EDIDs
  CK-unique; promoted XMarker refs (0x0000003B) to Persistent GRUP 8; populated
  California LCTN LCEC cell lists; and clamped light XRDS deltas so effective
  radii stay >= 20.0. Cleared 6,088 xDump findings down to 0 errors, 0 warnings,
  and 0 hints (only vanilla-parity xEdit 4.1.5s NPC_ NAM7 notices remain).

v2.0.1 HOTFIX (INCLUDED):
- Lost Hills Level 2 Power Armor Workshop: Removed leftover rubble piles
  overlapping the T-51b frame and centered the T-51b inside its Power Armor
  Station so entering/exiting never clips or traps the player (applies live to
  existing v2.0.0 saves when the armor is still at its original spot).
- Mariposa & Cathedral Companion Evacuation: Automatically evacuates ALL active
  companions (vanilla, external mod companions, and the 4 classic companions)
  out of Mariposa Military Base and The Cathedral upon detonation/collapse,
  healing bleedout states so nobody is left trapped in sealed interiors. Also
  retroactively rescues stranded followers on load/location change in v2.0.0.
- Free-Order Vault 13 Seal & Water Chip Safeguards: Prevents Vault 13's Exile
  door seal from triggering prematurely while Act II (Water Chip) is still
  incomplete (and ensures Act II Water Chip progress/items obtained during
  free-order exploration are preserved instead of reset before Act I finishes).

Vault 13 Chronicles is a 100% standalone, dependency-free recreation of the
classic 1997 Fallout (Acts I-V & May 10, 2162 Exile) inside Fallout 4, offering
15-25+ hours of multi-path RPG gameplay, quests, companions, and exploration:

- MAJOR v2.0.0 EXPANSIONS:
  * 6 Regional California Biomes & 4-Level 3D Terrain LOD Pyramid: Sculpted
    across 598 cells (576 exterior LAND cells in a 24x24 grid framing the
    400 playable 20x20 California cells + 22 interiors), powered by 85 .BTR
    horizon meshes and 170 DXT5 normal/diffuse atlases for sweeping vistas.
  * Pre-War Civil Engineering & Horizon Landmarks: 21 cracked-asphalt 3D
    highway corridors with gantries and California non-Boston billboards, 6
    bridges, 4 collapsed double-deck freeway viaducts, L.A. flood channels &
    steel aqueducts, 3 wind-animated high-voltage transmission lines, plus
    Southern Pacific abandoned railway tracks with trestle & 8-car wreck.
  * Rebuilt 5-District Junktown, Relics & Dynamic 3D Ruins: Spacious 5-district
    Junktown with armored 3D patrol guards, Shady Sands GECK relic case /
    Exodus map / Vault 15 blueprint, dynamic 3D smoking ruins for Mariposa and
    The Cathedral upon destruction, canonical Mariposa self-destruct terminal &
    Vault 13 door seal.
  * 23 New Free-Exploration POIs & Default Free Exploration Mode: 17 seamless
    open-world buildings + 6 new short interior dungeons (38 discoverable
    MapMarkers total), cross-linked clue network (22 clue notes, 12 local
    terminals + 8 hub rumors, 10 lost suitcases, 12 locked safes, 8 keys).
    Free Exploration Mode is ENABLED by default (pausing the 1997 invasion
    clock when playing in 2287 and toggleable on Vault 13 / Overseer terminals).

- CORE 5-ACT STORY, COMPANIONS & WORLD METRICS (v2.0.0):
  * Scale: 54,441 custom ESP records, 49,356 placed 3D constructions, 598 cells,
    427 placed NPCs across 137 archetypes, 29 multi-path quests, 78 4-option
    dialogue wheels, 60 Papyrus scripts, 1,563 lip-synced .fuz dialogue lines
    (1,611 .fuz in Main.ba2), 45 custom 3D .nif meshes, 49 materials, and 221
    .dds textures (including 2048x2048 calibrated 1:1 Pip-Boy World Map).
  * 4 Simultaneous Classic Companions: Ian (Colt 6520), Desert Ranger Tycho,
    Katja (Followers), and Dogmeat (2161 Raider Dog) with 1.0x scaling,
    Survival bleedout-lock immunity, auto-recovery & instant revival (E / A).
  * The Hub Radio (84.5 kHz): 41 original atomic-age songs, 18 vintage jingles,
    8 radio dramas & 110 reactive voiced DJ news broadcasts.
  * All 6 Classic 1997 Special Encounters: TARDIS (Pip-Boy Motion Sensor), Area
    51 UFO (Alien Blaster & Elvis Painting), Nuka-Cola Truck, Godzilla
    Footprint (Stealth Boy 3001), Bob's Car Mart (Red Ryder LE), and Patrick
    the Celt (voiced ballad & +1 Permanent Charisma).

2. UNIVERSAL COMPATIBILITY & SAVE NOTICE
-----------------------------------------
- Fallout 4 Base Game ONLY (Fallout4.esm). ZERO Creation Club, ZERO DLCs, ZERO
  F4SE, and ZERO external requirements.
- Native compatibility with BOTH Fallout 4 1.10.163 (Pre-Next-Gen / GOG) AND
  1.10.980+ (Next-Gen / Anniversary Edition): HEDR v1.00 header & BTDX v1 BA2
  archives (GNRL v1 & DX10 v1).
- IMPORTANT — SAVE COMPATIBILITY: v2.0.3 is 100% safe to update over existing
  v2.0.0, v2.0.1, and v2.0.2 saves (zero FormID shifts). Because the v2.0.x
  branch expands the exterior grid to 576 cells (24x24) with 22 interiors,
  rebuilds Junktown into 5 spacious districts, and adjusts terrain plateaus
  (which Fallout 4 bakes into .fos savegames), v2.0.x CANNOT continue
  mid-playthrough from v0.9.x or v1.0.x saves. Start v2.0.3 on a clean
  Fallout 4 save (without prior v0.9.x/v1.0.x history). Both v1.0.6 and v0.9.3
  (EN & ES) remain downloadable in Nexus Mods "Old Files" so ongoing runs can
  finish safely.

3. INSTALLATION (VORTEX / MOD ORGANIZER 2 OR MANUAL)
-----------------------------------------------------
Install via Vortex or Mod Organizer 2 (recommended), or extract all three plugin
files directly into your Fallout 4\\Data folder:
  - Vault13Chronicles.esp
  - Vault13Chronicles - Main.ba2
  - Vault13Chronicles - Textures.ba2
Enable Vault13Chronicles.esp. Load a clean save after leaving Vault 111; the
starting quest marks the Vault-Tec Mnemosyne Historical Archive bunker
northwest of Vault 111 / Sanctuary Hills.

4. OPEN PERMISSIONS & CREDITS (MIT LICENSE)
--------------------------------------------
Author: 0utKast (https://github.com/0utKast/fallout4-vault13-chronicles)
Portal: https://videotutoriales.com/
Base Engine & Assets: Bethesda Game Studios (Fallout4.esm)
1997 Lore Inspiration: Interplay Productions (Tim Cain, Leonard Boyarsky,
Jason Anderson, Chris Taylor, Mark O'Green, Scott Campbell & original team).
No original 1997 Fallout files are included. 100% Free & Open Permissions.
===============================================================================
"""

README_ES = """===============================================================================
CRÓNICAS DEL REFUGIO 13 (2161) - v2.0.3 Limpieza Estructural CK/xEdit (ES)
Recreación Autónoma de 15-25+ Horas de Fallout 1 (1997) en Fallout 4
===============================================================================

1. NOVEDADES DE LA VERSIÓN 2.0.3 Y ALCANCE COMPLETO
----------------------------------------------------
LIMPIEZA CK/xEdit v2.0.3 (100% COMPATIBLE CON PARTIDAS v2.0.0 - v2.0.2):
- Pase estructural completo para Creation Kit (CKPE) (CERO cambios de FormID):
  Alineado el orden (cy, cx) en NAVM NVNM y NAVI NVMI idéntico a Fallout4.esm
  (elimina 1.570 líneas de pathfinding/aserciones); reordenados los GRUPs de
  nivel superior a NAVI -> CELL -> WRLD -> QUST -> LCTN (corrige 401 errores de
  forced ref/worldspace); promovidos los 54 tipos base persistentes exigidos
  por CK (XMarkerHeading, decals/charcos/agua interior) a GRUP 8 (532 avisos);
  poblados LCTN LCSR para los 38 MapMarkers de California; tópicos bark de los
  Actos I/II convertidos a Misc/Idle e INFO 0x0100407F condicionado; añadido
  SpeedMult=100 en Ian, Tycho y Katja; corregidos CTDA ref de PACK 0x01001054
  (0x01FFFFFF -> 0) e Interrupt Override de PACK 0x01001058; retirado Unique
  de 9 NPCs multi-instancia; y reubicada REFR 0x010B0399 en la celda (-1, 0).

LIMPIEZA ESTRUCTURAL v2.0.2 (INCLUIDA):
- Limpieza estructural completa para Creation Kit y xEdit (CERO cambios de FormID):
  Reordenados subregistros al esquema canónico de Fallout4.esm en QUST, TERM,
  INFO, WEAP, ACTI y WRLD; eliminados restos lstring de 4 bytes sin usar
  (STAT/ACTI/LIGH/MGEF/ARMO) y enlaces/MNAM DLC06 sin resolver en NAVM
  0x01002AFF; añadidos TES4 INCC, STAT DNAM y FACT VENV; restaurados PACK PKDT
  Type (0x12) y PSDT Month (0x00); simetrizadas las relaciones de facción de
  V13TugPacifistFaction; registrado NAVM 0x01002740 en NAVI y corregido el
  orden (cx, cy); EDIDs únicos para Creation Kit en todas las celdas exteriores
  y de faldón; XMarkers (0x0000003B) promovidos a GRUP 8 persistente; listas
  LCEC pobladas en las ubicaciones LCTN de California; y ajustados deltas XRDS
  de luces para radio efectivo >= 20.0. De 6.088 hallazgos en xDump a 0 errores,
  0 advertencias y 0 avisos de luz (solo avisos NAM7 de esquema xEdit 4.1.5s
  iguales que en Fallout4.esm).

HOTFIX v2.0.1 (INCLUIDO):
- Taller de Servoarmadura de Lost Hills (Nivel 2): Retirados los escombros
  heredados que atravesaban la T-51b y centrada la armadura dentro de su
  estación para evitar atascos al entrar o salir (se aplica en vivo a partidas
  de v2.0.0 si la armadura sigue en su ubicación original).
- Evacuación de compañeros en Mariposa y La Catedral: Evacúa automáticamente a
  TODOS los compañeros activos (vanilla, mods externos y los 4 clásicos) fuera
  de Mariposa y La Catedral al detonar o derrumbarse la instalación, curando
  estados de abatimiento para evitar que queden atrapados en interiores
  sellados. También rescata compañeros ya atrapados al cargar o cambiar de
  zona en partidas v2.0.0.
- Protección del sellado del Refugio 13 y progreso del Chip de Agua: Evita que
  el sellado de la compuerta del Exilio se active de forma prematura si el Acto
  II (Chip de Agua) sigue pendiente, y conserva el progreso/objetos del Chip de
  Agua obtenidos explorando por libre antes de cerrar el Acto I.

Crónicas del Refugio 13 es una recreación 100% autónoma y sin dependencias de
Fallout 1 (1997) en Fallout 4 (Actos I-V y Exilio del 10 de mayo de 2162), con
entre 15 y más de 25 horas de campaña RPG multi-vía y exploración libre:

- GRANDES EXPANSIONES DE v2.0.0:
  * 6 Biomas Regionales de California y Pirámide Terrain LOD 3D: 598 celdas
    totales (576 celdas exteriores LAND 24x24 envolviendo las 400 jugables 20x20
    + 22 interiores), con 85 mallas .BTR y 170 atlas .DDS para horizontes largos.
  * Ingeniería Civil Prebélica e Hitos de Horizonte: 21 corredores de
    autopistas 3D con pórticos y cartelería californiana no-Boston, 6 puentes,
    4 viaductos colapsados de doble piso, canales fluviales de L.A. y acueductos,
    3 líneas eléctricas de alta tensión animadas por el viento y ferrocarril
    abandonado Southern Pacific con caballete y tren descarrilado de 8 vagones.
  * Junktown en 5 Distritos, Reliquias y Ruinas 3D Dinámicas: Nuevo diseño
    espacioso de Junktown con guardias patrulla acorazados 3D, reliquia del GECK
    y planos en Shady Sands, transformación exterior dinámica de Mariposa y La
    Catedral en ruinas 3D humeantes tras su destrucción, terminal canónica de
    autodestrucción y compuerta sellada del Refugio 13.
  * 23 Nuevos POIs de Exploración Libre y Modo Exploración por Defecto: 17
    edificios abiertos sin pantalla de carga + 6 nuevos interiores breves (38
    marcadores descubribles en el Pip-Boy), red interconectada de pistas (22
    notas, 12 terminales locales + 8 rumores, 10 maletas, 12 cajas fuertes, 8
    llaves). Modo Exploración Libre ACTIVADO por defecto (pausa el reloj de
    invasiones de 1997 mientras estés en 2287 y es conmutable en terminales).

- CIFRAS VERIFICADAS Y CONTENIDO COMPLETO (v2.0.0):
  * Escala: 54.441 registros propios en ESP, 49.356 construcciones 3D colocadas,
    598 celdas, 427 NPCs colocados en 137 arquetipos, 29 misiones multi-vía,
    78 ruedas de diálogo (4 opciones), 60 scripts Papyrus, 1.563 líneas con
    Lip-Sync (.fuz, 1.611 .fuz en Main.ba2), 45 mallas .nif, 49 materiales y
    221 texturas .dds (incluyendo mapa del Pip-Boy 2048x2048 calibrado 1:1).
  * 4 Compañeros Clásicos Simultáneos: Ian (Colt 6520), Ranger Tycho, Katja y
    Albóndiga (2161) con escalado 1.0x, inmunidad al bloqueo en Supervivencia,
    autorrecuperación y reanimación inmediata (E / A).
  * Radio El Eje (84.5 kHz): 41 canciones originales de la era atómica, 18
    cuñas, 8 radionovelas y 110 boletines informativos reactivos doblados.
  * Los 6 Encuentros Especiales Clásicos de 1997 (TARDIS + Sensor de Movimiento,
    OVNI Área 51 + Bláster y Elvis, Camión de Nuka-Cola, Huella de Godzilla,
    Concesionario de Bob + Red Ryder LE y Patrick el Celta +1 Carisma).

2. COMPATIBILIDAD UNIVERSAL Y AVISO SOBRE PARTIDAS GUARDADAS
-------------------------------------------------------------
- Requiere EXCLUSIVAMENTE Fallout 4 base (Fallout4.esm). CERO Creation Club,
  CERO DLCs, CERO F4SE y CERO dependencias externas.
- Nativa en AMBAS generaciones: Fallout 4 1.10.163 (GOG / Pre-Next-Gen) y
  1.10.980+ (Next-Gen / AE) — cabecera HEDR v1.00 y BA2 BTDX v1 (GNRL/DX10 v1).
- IMPORTANTE — COMPATIBILIDAD DE PARTIDAS: v2.0.3 es 100% compatible para
  actualizar partidas guardadas de v2.0.0, v2.0.1 y v2.0.2 (cero cambios de
  FormID). Al ampliar el mundo exterior a 576 celdas (24x24) con 22
  interiores, reconstruir Junktown en 5 distritos y reajustar mesetas
  topográficas (coordenadas que Fallout 4 hornea en .fos), la rama v2.0.x NO
  es compatible para continuar guardados previos de v0.9.x ni v1.0.x. Inicia
  v2.0.3 desde una partida limpia sin historial de v0.9.x/v1.0.x. Las versiones
  v1.0.6 y v0.9.3 (ES y EN) siguen disponibles en «Old Files» de Nexus Mods
  para que puedas finalizar campañas en curso sin perder progreso.

3. INSTALACIÓN (VORTEX / MOD ORGANIZER 2 O MANUAL)
---------------------------------------------------
Instálalo con Vortex o Mod Organizer 2 (recomendado), o copia estos tres
archivos dentro de tu carpeta Fallout 4\\Data:
  - Vault13Chronicles.esp
  - Vault13Chronicles - Main.ba2
  - Vault13Chronicles - Textures.ba2
Activa Vault13Chronicles.esp. Carga cualquier partida limpia tras salir del
Refugio 111; se marcará automáticamente el Archivo Histórico Mnemosyne de
Vault-Tec, al noroeste del Refugio 111 / Sanctuary Hills.

4. PERMISOS 100% ABIERTOS Y CRÉDITOS (LICENCIA MIT)
---------------------------------------------------
Autor: 0utKast (https://github.com/0utKast/fallout4-vault13-chronicles)
Portal: https://videotutoriales.com/
Motor y Activos Base: Bethesda Game Studios (Fallout4.esm)
Inspiración y Lore 1997: Interplay Productions (Tim Cain, Leonard Boyarsky,
Jason Anderson, Chris Taylor, Mark O'Green, Scott Campbell y equipo original).
No se redistribuye ningún archivo del juego de 1997. Permisos 100% Abiertos.
===============================================================================
"""


def build_zip(src_dir: str, zip_path: str, readme_name: str, readme_body: str) -> None:
    esp_path = os.path.join(src_dir, "Vault13Chronicles.esp")
    if not os.path.exists(esp_path):
        raise FileNotFoundError(
            f"Missing public release ESP: {esp_path}. Run build scripts with --public-release first."
        )
    with open(esp_path, "rb") as ef:
        esp_bytes = ef.read()
    for forbidden_marker in (b"[SALTO DIRECTO", b"[DIRECT JUMP"):
        if forbidden_marker in esp_bytes:
            raise RuntimeError(
                f"ABORTED: Public release {esp_path} still contains QA debug jump marker {forbidden_marker!r}!"
            )
    os.makedirs(os.path.dirname(zip_path), exist_ok=True)
    with zipfile.ZipFile(zip_path, "w", compression=zipfile.ZIP_DEFLATED, compresslevel=6) as zf:
        for fn in MOD_FILES:
            full_p = os.path.join(src_dir, fn)
            if not os.path.exists(full_p):
                raise FileNotFoundError(f"Missing build file: {full_p}")
            zf.write(full_p, arcname=fn)
        zf.writestr(readme_name, readme_body)
    sz_mb = os.path.getsize(zip_path) / (1024 * 1024)
    print(f"[OK] Packaged {zip_path} ({sz_mb:.2f} MB)")


def main() -> None:
    en_zip = os.path.join(RELEASE_DIR, "Vault13Chronicles_EN_v2.0.3.zip")
    es_zip = os.path.join(RELEASE_DIR, "CronicasDelRefugio13_ES_v2.0.3.zip")
    build_zip(EN_BUILD_DIR, en_zip, "README_EN.txt", README_EN)
    build_zip(ES_BUILD_DIR, es_zip, "LEEME_ES.txt", README_ES)


if __name__ == "__main__":
    main()
