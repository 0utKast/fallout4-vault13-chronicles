# -*- coding: utf-8 -*-
"""
Phase 4 Free-Exploration POIs, Short Instanced Interiors & Cross-Linked Clue Network
for «Crónicas del Refugio 13 (2161)» (WRLD 0x01003400).

Adds purely organic, quest-free (0 new QUST records) Wasteland exploration across all
6 Southern California regions, 100% Fallout4.esm vanilla (0 DLC / 0 CC / 0 Boston signs)
and 100% savegame-compatible (all records live exclusively in free block 0x01110000..0x0112FFFF):
  - 17 Seamless Open-World Explorable Buildings on solid stepped masonry foundations
    (warehouses, rail freight depots, pharmacy, hardware store, liquor/general stores,
    garage workshop, Pacific coastal canneries & electrical substations)
  - 6 Short Instanced Interiors (CELL 0x01120000..0x01120500) with bidirectional XTEL
    load doors, native cloned NAVMs, child LCTN records & discoverable MapMarkers
  - 10 Enemy/Creature archetypes + Pre-War Protectron & Automated Laser Turrets
  - 10 Lost Suitcases & Prospector Bags (CONT), 12 Themed Safes/Stashes with tiered
    XLOC locks + 8 Named Keys (KEYM), 12 Local Terminals (TERM), 22 Clue Notes (BOOK),
    and 8 new rumor entries woven into existing hub/outpost terminals.
"""

from __future__ import annotations

import math
import struct
import zlib
from typing import Any, Callable, NamedTuple

from v13_civil_engineering import _pitch_angles_along_heading
from v13_world_layout import (
    BONEYARD_BASIN_BOUNDS,
    LOCATION_PLATEAUS,
    NECROPOLIS_BASIN_BOUNDS,
    arroyo_proximity,
    coastline_x,
    global_california_height,
)

# ---------------------------------------------------------------------------
# Reserved Free FormID Blocks (0x01110000 .. 0x0112FFFF)
# ---------------------------------------------------------------------------
PHASE4_KEYM_BASE: int = 0x01110001        # 0x01110001..0x01110008 (8 Named Keys)
PHASE4_BOOK_BASE: int = 0x01110020        # 0x01110020..0x01110035 (22 Clue Notes/Ledgers)
PHASE4_TERM_BASE: int = 0x01110040        # 0x01110040..0x0111004B (12 Local Terminals)
PHASE4_CONT_BASE: int = 0x01110060        # 0x01110060..0x01110075 (10 Suitcases + 12 Safes/Stashes)
PHASE4_NPC_BASE: int = 0x01110080         # 0x01110080..0x01110089 (10 Enemy Archetypes)
PHASE4_FACT_SECURITY: int = 0x01110090    # Custom Pre-War Security Faction (Hostile to Player)
PHASE4_DOOR_BASE: int = 0x01110100        # 0x01110100..0x0111010B (12 Paired XTEL DOOR Types)

PHASE4_PERS_EXT_BASE: int = 0x01111000    # Exterior XTEL doors, XMarkerHeadings, MapMarkers
PHASE4_ACHR_EXT_BASE: int = 0x01112000    # Exterior Hostile ACHRs (0x01112000..0x0111207F)
PHASE4_TEMP_EXT_BASE: int = 0x01113000    # Exterior Building/Clutter/Safe/Suitcase REFRs
PHASE4_INT_CELL_BASE: int = 0x01120000    # 6 Cloned Interior Cells (+0x100 step)
PHASE4_LCTN_BASE: int = 0x01120600        # 6 Child LCTNs (0x01120600..0x01120605)
PHASE4_INT_TEMP_BASE: int = 0x01122000    # Per-cell temp start (+0x2000 step per cell)

# ---------------------------------------------------------------------------
# Vanilla Fallout4.esm Base FormIDs (All < 0x00249F00, 100% Havok-verified)
# ---------------------------------------------------------------------------
STAT_FOUNDATION_PIER: int = 0x0010005C    # workshop_ShackMidFloor01Foundation (-128..128, -224..0)
STAT_BUN_FRAME: int = 0x00022783          # Solid metal bunker door frame
STAT_BUN_WALL_DOOR: int = 0x01001323      # Custom gap-free StatV13BunExtWallExSm01
STAT_BUN_WALL: int = 0x01001325           # Custom gap-free StatV13BunExtWall01
STAT_BUN_CORNER: int = 0x01001326         # Custom gap-free StatV13BunExtCorOut01
STAT_BUN_ROOF: int = 0x01001327           # Custom gap-free StatV13BunExtMid01

STAT_DESK_SUPPORT: int = 0x0001F453       # FederalistDesk01_Prewar (also recognized by QA 4.2)
STAT_GEN_TURBINE: int = 0x000C2E50        # Industrial turbine generator
STAT_METAL_SHELF: int = 0x00017DDA        # MetalShelf02
STAT_PALLET: int = 0x001FE35C             # WrhsWoodPallet01_NoEdit
STAT_CRATE_RED: int = 0x00189828
STAT_CRATE_GREEN: int = 0x00189829
STAT_CRATE_BLUE: int = 0x0018982A
STAT_CRATE_YELLOW: int = 0x00189834
STAT_BARREL_GS01: int = 0x00118EEF
STAT_BARREL_GS02: int = 0x00118EF0
STAT_BARRICADE_MIL: int = 0x0021C948
STAT_BOXCAR_01: int = 0x0005CA0B          # RRBoxcar01
STAT_RR_TRACK_01: int = 0x0002FC49        # RRTrackStr01
STAT_SKULL: int = 0x0018B9CD              # BonesSkullStatic
STAT_RIBS: int = 0x0018B9C9               # BonesRibCagePelvisStatic
STAT_OIL_LAMP: int = 0x0008E7C5           # OilLampOn
STAT_FIRE_BARREL: int = 0x00048281        # MetalBarrel01Fire02_Static
STAT_GROCERY_AISLE: int = 0x000EE3C9      # Shelf_GroceryStore_TwoSided
STAT_GROCERY_WALL: int = 0x00167705       # Shelf_Grocery_OneSided_Broken02
STAT_CLUTTER_SHELF_A: int = 0x001944D0
STAT_CLUTTER_SHELF_B: int = 0x001944D3
STAT_COUNTER_MID: int = 0x00176E41
STAT_CHECKOUT_COUNTER: int = 0x00076A50
STAT_CAFE_TABLE: int = 0x0007D5D3
STAT_MAG_RACK: int = 0x00137A99
STAT_POSTER_GROUP: int = 0x000BF83A
STAT_NUKA_BOTTLE: int = 0x0004835D
STAT_CAR_SEDAN: int = 0x0019B425
STAT_PICKUP_WRECK: int = 0x00181E11

FURN_WORKBENCH_WEAP: int = 0x0017E787     # workbenchWeaponsB
FURN_WORKBENCH_ARMO: int = 0x0012EA9B     # WorkbenchArmorA
FURN_WORKBENCH_CHEM: int = 0x001487C1     # WorkbenchChemistryB
FURN_PATIO_CHAIR: int = 0x00083907
FURN_COT_FRAME: int = 0x0014D092
FURN_COT_MATTRESS: int = 0x0014D090

CONT_CASH_REGISTER: int = 0x00180A15
CONT_TOOLBOX_LOOT: int = 0x00059A9A
CONT_CABINET_GARAGE: int = 0x00049DA0
CONT_ICE_MACHINE: int = 0x00143B1C
CONT_DUFFLE_BONES: int = 0x00064A47
CONT_TRASH_BIN: int = 0x001A6366

LIGH_FIRE_FLICKER: int = 0x0008ADFA
LIGH_FIRE_NONSPEC: int = 0x00101183
LIGH_OMNI_WARM: int = 0x000560DC

SIGN_PHARMACY: int = 0x00107E42           # SignPharmacy01
SIGN_DRUGS: int = 0x00023C09              # SignDrugs01
SIGN_HARDWARE: int = 0x00107E3E           # SignHardware01 (non-Boston)
SIGN_HW_TOOLS: int = 0x00173B1D           # SignHardwareTools
SIGN_LIQUORS: int = 0x00249EAB            # workshop_SignGenLiqours02
SIGN_GARAGE: int = 0x0022BC6F             # SubSignGarage01
SIGN_GIFTSHOP: int = 0x00124112           # Sign_GiftShop
SIGN_OPEN: int = 0x00115BFE               # SignGeneralOpen
SIGN_BANK: int = 0x00023D5D               # SignBank01

# Vanilla Ammo / Chem / Junk Item FIDs for CNTO Loot
ITEM_CAPS: int = 0x0000000F
ITEM_BOBBYPIN: int = 0x0000000A
ITEM_STIMPAK: int = 0x00023736
ITEM_RADAWAY: int = 0x00023742
ITEM_RADX: int = 0x00024057
ITEM_PURIFIED_WATER: int = 0x000366C0
ITEM_NUKA_COLA: int = 0x0004835D
ITEM_NUKA_CHERRY: int = 0x00048360
ITEM_QUANTUM: int = 0x0004835F
ITEM_AMMO_10MM: int = 0x0001F276
ITEM_AMMO_308: int = 0x0001F66B
ITEM_AMMO_SHOTGUN: int = 0x0001F673
ITEM_AMMO_556: int = 0x0001F278
ITEM_AMMO_FUSION_CELL: int = 0x000C1897
ITEM_FUSION_CORE: int = 0x00075FE4
ITEM_AMMO_44: int = 0x0009221C
ITEM_PIPE_PISTOL: int = 0x00024F55
ITEM_10MM_PISTOL: int = 0x00004822
ITEM_COMBAT_SHOTGUN: int = 0x0014831C
ITEM_LASER_PISTOL: int = 0x0009983B
ITEM_MENTATS: int = 0x0003377B
ITEM_MEDX: int = 0x00033779
ITEM_PSYCHO: int = 0x0003377D


class Phase4Ref(NamedTuple):
    fid: int
    base_fid: int
    wx: float
    wy: float
    wz: float
    rx: float
    ry: float
    rz: float
    lock_level: int = 0
    key_fid: int = 0
    scale: float | None = None
    xtel: tuple[int, float, float, float, float, float, float] | None = None
    xmrk: tuple[str, int, int, float, int] | None = None  # (full, fnam_byte, tnam_id, xrds, xlkr_fid)
    is_persistent: bool = False
    is_achr: bool = False
    category: str = "building"  # "building" | "suitcase" | "loot" | "door" | "enemy" | "marker"


class InteriorDoorTarget(NamedTuple):
    cell_fid: int
    src_cell_key: str
    edid: str
    full_es: str
    full_en: str
    lctn_fid: int
    lctn_edid: str
    map_marker_fid: int
    ft_marker_fid: int
    ext_door_fid: int
    int_door_fid: int
    int_door_base: int
    ext_door_base: int
    navm_map: dict[int, int]
    orig_door_rfid: int
    int_door_pos: tuple[float, float, float, float, float, float]
    int_arrive_pos: tuple[float, float, float, float]  # x, y, z, rz
    ext_pos: tuple[float, float, float, float]          # wx, wy, wz, rz
    ext_kind: str  # "cellar" | "bunker" | "brick_store" | "warehouse" | "bank"
    ext_sign: int | None
    map_icon: int
    strip_ref_fids: set[int]
    strip_base_fids: set[int]


# ---------------------------------------------------------------------------
# Key Definitions (KEYM 0x01110001..0x01110008)
# ---------------------------------------------------------------------------
KEYM_DEFS: list[tuple[int, str, str, str]] = [
    (0x01110001, "KeyV13RailMasterKey", "Llave Maestra del Southern Pacific", "Southern Pacific Master Key"),
    (0x01110002, "KeyV13BankVaultManagerKey", "Llave de Dirección del California Savings Bank", "California Savings Manager Key"),
    (0x01110003, "KeyV13RexallBackroomKey", "Llave de Botica de Bakersfield Rexall", "Bakersfield Rexall Pharmacy Key"),
    (0x01110004, "KeyV13PacificFreightKey", "Llave de Carga de Pacific Freight Co.", "Pacific Freight Office Key"),
    (0x01110005, "KeyV13GridSubstationKey", "Llave de Mantenimiento de Subestación", "Substation Maintenance Key"),
    (0x01110006, "KeyV13WhitneyCellarKey", "Llave del Sótano de Tormenta Whitney", "Whitney Storm Cellar Key"),
    (0x01110007, "KeyV13GoldenStateHwKey", "Llave de Trastienda de Golden State Hardware", "Golden State Hardware Key"),
    (0x01110008, "KeyV13SunsetStorageKey", "Llave de Oficina de Sunset Caravan Storage", "Sunset Caravan Storage Key"),
]


# ---------------------------------------------------------------------------
# Dossier / Handwritten Clue Notes (BOOK 0x01110020..0x01110035)
# ---------------------------------------------------------------------------
BOOK_DEFS: list[tuple[int, str, str, str, str, str]] = [
    (
        0x01110020,
        "BookV13ClueConductorLog",
        "Cuaderno del Revisor del Southern Pacific",
        "Southern Pacific Conductor's Ledger",
        "LIBRO DE RUTA — TREN DE MERCANCÍAS SP-419 (OCTUBRE DE 2077)\r\n\r\n"
        "«Antes de que los vagones descarrilaran al sur de Bakersfield, el pagador de la compañía dejó la recaudación de emergencia en las cajas fuertes del Muelle Ferroviario del Cruce Central y en la Estación de Carga del Paso Norte.\r\n\r\n"
        "Guardo la Llave Maestra del Southern Pacific junto a este cuaderno en mi maleta: abre todas nuestras oficinas de estación.»",
        "ROUTE LOGBOOK — SOUTHERN PACIFIC FREIGHT SP-419 (OCTOBER 2077)\r\n\r\n"
        "\"Before our boxcars derailed south of Bakersfield, the company paymaster locked our emergency payroll inside the safes at the Central Crossing Rail Dock and the Northern Pass Freight Depot.\r\n\r\n"
        "I keep the Southern Pacific Master Key right beside this ledger in my suitcase: it opens every station office we ran.\"",
    ),
    (
        0x01110021,
        "BookV13ClueBankCourierMemo",
        "Memorándum Urgente del Gerente Vance (Banco California)",
        "Urgent Memo from Manager Vance (California Bank)",
        "CALIFORNIA SAVINGS & TRUST — SUCURSAL DEL BONEYARD (22 DE OCTUBRE DE 2077)\r\n\r\n"
        "«Estimado enlace de caudales: debido a los apagones en Los Ángeles he sellado personalmente los fondos federales de respaldo dentro de la oficina y la cámara principal de nuestra sucursal al suroeste del Boneyard.\r\n\r\n"
        "No intente forzar la bóveda sin autorización: lleve consigo la Llave de Dirección incluida en esta valija. La combinación de emergencia queda igualmente anulada con mi copia física.»",
        "CALIFORNIA SAVINGS & TRUST — BONEYARD BRANCH (OCTOBER 22, 2077)\r\n\r\n"
        "\"Dear Treasury Courier: Due to rolling blackouts across Los Angeles I have personally sealed our emergency reserve funds inside the manager's office and vault at our southwest Boneyard branch.\r\n\r\n"
        "Do not attempt to drill the locks: bring the Bank Manager Key stored in this case. Emergency combinations are bypassed by my physical key.\"",
    ),
    (
        0x01110022,
        "BookV13CluePharmacyDelivery",
        "Albarán de Suministros Médicos — Bakersfield Rexall",
        "Medical Supply Waybill — Bakersfield Rexall",
        "DISTRIBUIDORA MÉDICA DEL VALLE — ENTREGA URGENTE (2077)\r\n\r\n"
        "«Cargamento completo de Estimulantes, RadAway y calmantes prebélicos depositado en la trastienda de la Farmacia Central Bakersfield Rexall (al sur de la vieja Bakersfield / Necrópolis).\r\n\r\n"
        "Se adjunta copia de la Llave de Botica de Bakersfield Rexall. Asimismo dejamos un pequeño lote farmacéutico en la Farmacia Rural de Sierra Baja para los viajeros de paso.»",
        "VALLEY MEDICAL DISTRIBUTORS — PRIORITY WAYBILL (2077)\r\n\r\n"
        "\"Full shipment of Stimpaks, RadAway and pre-war chems locked inside the stockroom at Bakersfield Rexall Pharmacy (just south of old Bakersfield / Necropolis).\r\n\r\n"
        "Copy of the Bakersfield Rexall Pharmacy Key enclosed. We also left a smaller medical stock at the Lower Sierra Rural Pharmacy for highway travelers.\"",
    ),
    (
        0x01110023,
        "BookV13CluePacificFreightNote",
        "Manifiesto Portuario de Pacific Freight Co.",
        "Harbor Manifest — Pacific Freight Co.",
        "PACIFIC FREIGHT CO. — DIVISION MARÍTIMA DE CALIFORNIA\r\n\r\n"
        "«Las cajas de munición de repuesto y las chapas de nómina de los estibadores han subido a la oficina del piso superior de nuestro Gran Almacén Logístico junto a los acantilados del noroeste.\r\n\r\n"
        "Aviso a capataces: la conservera de Bahía Monterrey Sur y el almacén portuario al oeste de Lost Hills también conservan provisiones selladas.»",
        "PACIFIC FREIGHT CO. — CALIFORNIA MARITIME DIVISION\r\n\r\n"
        "\"Spare ammunition crates and dockworker payroll have been hauled up to the upper-floor office inside our Pacific Freight Logistics Warehouse by the northwestern cliffs.\r\n\r\n"
        "Foremen notice: both the South Monterey Bay Cannery and the cliffside coastal warehouse west of Lost Hills still hold sealed supplies.\"",
    ),
    (
        0x01110024,
        "BookV13ClueSubstationOrder",
        "Orden Técnica de Desvío — Red Eléctrica del Sur",
        "Technical Reroute Order — Southern Power Grid",
        "COMPANIA ELÉCTRICA DEL SUR DE CALIFORNIA — MANTENIMIENTO DE EMERGENCIA\r\n\r\n"
        "«El último envío de Núcleos de Fusión de repuesto y células energéticas quedó dividido entre dos instalaciones: el Depósito Auxiliar del Noroeste (en la ruta hacia Mariposa) y la Subestación Energética al norte de West Tek / El Resplandor.\r\n\r\n"
        "La Llave de Mantenimiento incluida en este maletín abre ambas cajas de seguridad de ingeniería.»",
        "SOUTHERN CALIFORNIA POWER & LIGHT — EMERGENCY MAINTENANCE\r\n\r\n"
        "\"Our final shipment of spare Fusion Cores and energy cells was split between two stations: the Northwest Supply Depot (on the Mariposa road) and the Southern Grid Substation north of West Tek / The Glow.\r\n\r\n"
        "The Substation Maintenance Key in this case unlocks the engineering safes at both sites.\"",
    ),
    (
        0x01110025,
        "BookV13ClueWhitneyCellarLetter",
        "Carta de la Familia Miller (Sótano de Whitney)",
        "Letter from the Miller Family (Whitney Storm Cellar)",
        "A QUIEN ENCUENTRE NUESTRO REFUGIO — SIERRA ALTA (2077)\r\n\r\n"
        "«Si los bosques vuelven a arder, bajad por la trampilla oculta de nuestro Sótano de Tormenta al suroeste de la vieja montaña, o seguid el camino hacia el refugio de hormigón que mi cuñado excavó en las mesetas del Mojave.\r\n\r\n"
        "Dejamos las provisiones, el dinero en caja fuerte y la llave del sótano en nuestra mochila de montaña por si no lográbamos regresar a tiempo.»",
        "TO WHOEVER FINDS OUR SHELTER — HIGH SIERRA (2077)\r\n\r\n"
        "\"If the skies burn again, climb down the hatch of our Storm Cellar southwest of the ridge, or follow the road east to the concrete bunker my brother-in-law built in the Mojave mesas.\r\n\r\n"
        "We kept emergency rations, cash in the floor safe and the cellar key packed in our mountain case in case we couldn't make it back.\"",
    ),
    (
        0x01110026,
        "BookV13ClueHardwareCatalog",
        "Nota de Inventario de Golden State Hardware",
        "Inventory Note from Golden State Hardware",
        "FERRETERÍA GOLDEN STATE HARDWARE — VALLE CENTRAL\r\n\r\n"
        "«Hemos reforzado las estanterías con pólvora, horquillas y munición del calibre .308 en la ferretería al norte de Junktown. Si el taller se llena de carroñeros, la Llave de Trastienda abre la caja fuerte junto al banco de armero.\r\n\r\n"
        "Para reparaciones de vehículos, nuestro socio del Garaje y Talleres de la Ruta Este guarda piezas y munición junto al puente.»",
        "GOLDEN STATE HARDWARE — CENTRAL VALLEY BRANCH\r\n\r\n"
        "\"We stocked the shelves with primers, bobby pins and .308 rounds at the hardware shop north of Junktown. If scavengers break in, the Backroom Key unlocks the safe next to the gun workbench.\r\n\r\n"
        "For heavy repairs, our partner at the Eastern Route Garage & Auto Shop keeps tools and ammo stacked out east.\"",
    ),
    (
        0x01110027,
        "BookV13ClueSunsetStorage",
        "Cuaderno de Carga de Sunset Caravan Storage",
        "Sunset Caravan Storage — Dock Ledger",
        "DEPÓSITO MAYORISTA SUNSET CARAVAN STORAGE (MESETA DEL MOJAVE)\r\n\r\n"
        "«¡Maldición! Nos han acorralado saqueadores de las mesetas y tuvimos que huir dejando atrás la oficina de nuestro gran almacén al este de Shady Sands.\r\n\r\n"
        "Quien encuentre esta maleta y la Llave de Oficina podrá recuperar las chapas y armas del piso superior... si sobrevive a los mutascorpiones y bandidos que rondan los pasillos.»",
        "SUNSET CARAVAN STORAGE WHOLESALE DEPOT (MOJAVE MESAS)\r\n\r\n"
        "\"Damn raiders drove our crew out of the wholesale warehouse east of Shady Sands before we could clear the upper office.\r\n\r\n"
        "Anyone finding this case and the Office Key can claim the caps and weapons upstairs—assuming they get past the radscorpions and thugs inside.\"",
    ),
    (
        0x01110028,
        "BookV13ClueBoneyardScout",
        "Nota Manuscrita de Carroñero del Boneyard",
        "Scavenger's Crumpled Note (Boneyard Route)",
        "DIARIO DE RUTA — CORREDOR SUR\r\n\r\n"
        "«Tres sitios que todavía no ha limpiado nadie en el sur: la vieja Licorería de la Meseta Central (repleta de botellas y cajas bajo el mostrador), el Bazar del Corredor Norte encima de Adytum y la Nave de Desguace al este del Boneyard.\r\n\r\n"
        "Mucho ojo con la nave del este: una cuadrilla de saqueadores armados ha montado allí su trinchera.»",
        "SOUTHERN ROAD JOURNAL\r\n\r\n"
        "\"Three spots down south nobody has picked clean yet: the old Liquor Store on the central plateau (bottles and a counter stash), the Northern Corridor Bazaar above Adytum, and the Scrapyard Warehouse on the east side of the Boneyard.\r\n\r\n"
        "Watch your step at that east warehouse—armed scavengers dug in behind the loading bay.\"",
    ),
    (
        0x01110029,
        "BookV13ClueMojaveDrifter",
        "Apuntes de un Prospector del Sureste",
        "Southeastern Prospector's Field Notes",
        "NOTAS DEL SURESTE — RUTAS DE BAKERSFIELD Y EL RESPLANDOR\r\n\r\n"
        "«Quien busque suministros sin entrar en los cráteres del centro tiene tres buenas paradas: los almacenes de las minas al este de las mesetas, el almacén del sur de Bakersfield y el puesto eléctrico al norte de West Tek.\r\n\r\n"
        "Lleva munición de sobra: los viejos robots prebélicos de esa subestación eléctrica aún disparan primero y preguntan después.»",
        "SOUTHEASTERN TRAIL NOTES — BAKERSFIELD & GLOW ROAD\r\n\r\n"
        "\"If you want salvage without diving straight into the center craters, check three spots: the Mojave Mining Supply Hall, the South Bakersfield Warehouse, and the Power Substation north of West Tek.\r\n\r\n"
        "Pack extra ammo: the pre-war robots guarding that substation still shoot first and ask questions never.\"",
    ),
    (
        0x0111002A,
        "BookV13ClueRaiderBossNorth",
        "Órdenes de Saqueo del Jefe Bandido del Valle",
        "Valley Raider Boss — Looting Orders",
        "ORDEN DEL JEFE DE BANDA (ALMACÉN AGROINDUSTRIAL)\r\n\r\n"
        "«Idiota quien pierda el tiempo buscando en los silos vacíos: el verdadero botín está en dos sitios. Primero, nuestra caja fuerte bajo la mesa del capataz aquí mismo.\r\n\r\n"
        "Segundo, mandad dos exploradores al oeste hacia la costa para asaltar el gran almacén de Pacific Freight Co., y vigilad por si un revisor dejó las llaves del ferrocarril cerca del tren descarrilado.»",
        "GANG BOSS ORDERS (AGRO-INDUSTRIAL WAREHOUSE)\r\n\r\n"
        "\"Stop wasting time kicking empty barrels—the real haul is in two places. First, the floor safe right under the foreman's desk in here.\r\n\r\n"
        "Second, send two scouts west toward the coast to crack Pacific Freight Co., and keep an eye out near the derailed train for the railmaster's luggage.\"",
    ),
    (
        0x0111002B,
        "BookV13ClueRaiderBossCoast",
        "Mapa Anotado del Saqueador Costero",
        "Annotated Map of the Coastal Marauder",
        "ANOTACIONES DE INCURSIÓN COSTERA (PACIFIC FREIGHT)\r\n\r\n"
        "«Las cajas fuertes de arriba están cargadas de chapas y cajas de munición prebélicas, pero esa cerradura avanzada nos está retrasando.\r\n\r\n"
        "Un pescador juraba haber visto el maletín del encargado portuario abandonado en el mirador rocoso más al norte sobre el acantilado. Id a por la llave antes de que suba la marea.»",
        "COASTAL RAIDING NOTES (PACIFIC FREIGHT)\r\n\r\n"
        "\"Those safes upstairs are packed with pre-war caps and ammo crates, but the advanced lock is slowing us down.\r\n\r\n"
        "A fisherman swore he spotted the harbor master's suitcase left on the rocky cliff overlook further north. Grab that key before someone else does.\"",
    ),
    (
        0x0111002C,
        "BookV13ClueRaiderBossSunset",
        "Lista de Alijos del Capitán de Sunset Storage",
        "Stash List of Sunset Storage Raider Boss",
        "CUENTA DE BOTÍN — DEPÓSITO SUNSET STORAGE\r\n\r\n"
        "«¡Por fin entramos en el depósito mayorista al este de Shady Sands! Hemos apilado las cajas en las pasarelas, pero la caja fuerte del despacho sigue cerrada.\r\n\r\n"
        "Mañana mandaremos una partida al sur hacia la Nave de Suministros Mineros del Mojave y al viejo Refugio Familiar enterrado más al este.»",
        "LOOT TALLY — SUNSET CARAVAN STORAGE\r\n\r\n"
        "\"We finally broke into the wholesale warehouse east of Shady Sands! Crates are stacked up on the catwalks, though the office safe is still sealed.\r\n\r\n"
        "Tomorrow we hit the Mojave Mining Supply Hall south of here and that buried family bunker further east.\"",
    ),
    (
        0x0111002D,
        "BookV13ClueBankInsideNote",
        "Acta del Guardián Nocturno de California Savings",
        "Night Watchman's Log — California Savings Bank",
        "REGISTRO DE SEGURIDAD — CALIFORNIA SAVINGS & TRUST\r\n\r\n"
        "«23 de octubre, 09:42 h. Las sirenas están sonando sobre Los Ángeles. El Protectrón de guardia se ha quedado patrullando el vestíbulo con instrucciones letales de proteger la cámara acorazada.\r\n\r\n"
        "El gerente Vance huyó hacia el norte bajo los viaductos llevando su maletín con la Llave de Dirección. Que alguien conserve estas cajas fuertes a salvo.»",
        "SECURITY LOG — CALIFORNIA SAVINGS & TRUST\r\n\r\n"
        "\"October 23, 09:42. Air-raid sirens are wailing over Los Angeles. The lobby Protectron has switched to lethal perimeter lock guarding the bank vault.\r\n\r\n"
        "Manager Vance fled north under the elevated highway carrying his leather briefcase with the Bank Manager Key. God help us all.\"",
    ),
    (
        0x0111002E,
        "BookV13ClueCellarJournal",
        "Diario del Sótano de Tormenta de Whitney",
        "Whitney Storm Cellar Journal",
        "DIARIO DEL SÓTANO — INVIERNO DE 2077\r\n\r\n"
        "«El aire fuera arde y la radio solo emite estática. Hemos atrancado la trampilla del Sótano de Tormenta con comida en conserva y todas nuestras reservas en la caja fuerte.\r\n\r\n"
        "Si nos fallan los pulmones antes de que despeje la ceniza, quien baje por la escalerilla puede quedarse todo cuanto necesite para cruzar la Sierra.»",
        "CELLAR DIARY — WINTER 2077\r\n\r\n"
        "\"The air outside is burning and the radio plays nothing but static. We bolted the Storm Cellar hatch with canned rations and locked our savings in the floor safe.\r\n\r\n"
        "If our lungs give out before the ash clears, whoever climbs down this ladder is welcome to everything they need to cross the Sierra.\"",
    ),
    (
        0x0111002F,
        "BookV13ClueMojaveBunkerJournal",
        "Bitácora del Búnker Subterráneo del Mojave",
        "Mojave Underground Shelter Logbook",
        "REFUGIO FAMILIAR DEL MOJAVE — REGISTRO TÉCNICO (2078)\r\n\r\n"
        "«Este pequeño búnker de hormigón ha resistido las réplicas sísmicas mucho mejor que las ruinas del norte. Si buscas munición o medicinas adicionales, registra las mesas del fondo.\r\n\r\n"
        "También escondimos suministros en el depósito ferroviario del cañón árido al oeste.»",
        "MOJAVE FAMILY BUNKER — TECHNICAL LOG (2078)\r\n\r\n"
        "\"This reinforced concrete shelter rode out the aftershocks far better than the wooden shacks up north. Search the rear workbenches for spare ammo and chems.\r\n\r\n"
        "We also stashed extra crates inside the Arid Canyon Rail Depot to the west.\"",
    ),
    (
        0x01110030,
        "BookV13ClueRailStationDoc",
        "Albarán de Carga del Cruce Central",
        "Central Crossing Rail Dock Waybill",
        "SOUTHERN PACIFIC RAILROAD — MUELLE DEL CRUCE CENTRAL\r\n\r\n"
        "«Último tren en dirección este detenido a mitad del desierto con ocho vagones cargados de suministros de Vault-Tec y correo postal.\r\n\r\n"
        "Quien tenga la llave maestra del revisor puede abrir sin ganzúas las cajas de caudales tanto aquí como en el Paso Norte y el Cañón Árido.»",
        "SOUTHERN PACIFIC RAILROAD — CENTRAL CROSSING DOCK\r\n\r\n"
        "\"Final eastbound freight halted mid-desert with eight cars loaded with pre-war cargo and postal bags.\r\n\r\n"
        "Anyone holding the conductor's master key can open the payroll safes here, at Northern Pass and at Arid Canyon Depot without needing a lockpick.\"",
    ),
    (
        0x01110031,
        "BookV13ClueCanneryLog",
        "Libro de Lonja — Conservera Bahía Monterrey Sur",
        "Port Ledger — South Monterey Bay Cannery",
        "CONSERVERA Y ALMACÉN PORTUARIO DE MONTERREY SUR\r\n\r\n"
        "«Desde el muelle sobre el Pacífico enviábamos conservas y agua hacia el interior antes de que los cangrejos gigantes —Mirelurks— tomaran las rocas bajas.\r\n\r\n"
        "Nuestra caja fuerte del escritorio guarda la recaudación de la temporada y botiquines secos.»",
        "SOUTH MONTEREY BAY CANNERY & HARBOR DEPOT\r\n\r\n"
        "\"From this Pacific dock we shipped canned rations and purified water inland before those armored Mirelurks claimed the tide flats.\r\n\r\n"
        "Our office floor safe still holds the season's payroll and dry medkits.\"",
    ),
    (
        0x01110032,
        "BookV13ClueGarageLedger",
        "Hoja de Taller del Garaje de la Ruta Este",
        "Workshop Sheet — Eastern Route Garage",
        "TALLER MECÁNICO DE LA RUTA ESTE — PARTES DE REPARACIÓN\r\n\r\n"
        "«Tenemos el banco de armas y el de armaduras calibrados dentro de la nave por si algún viajero necesita ajustar su equipo camino de Bakersfield.\r\n\r\n"
        "Queda una caja de herramientas y munición cerrada en la esquina, además de recambios en la Ferretería Golden State al noroeste.»",
        "EASTERN ROUTE AUTO SHOP & GARAGE — SERVICE SHEET\r\n\r\n"
        "\"Both our weapon and armor workbenches inside are still serviceable if any traveler needs tune-ups on the road to Bakersfield.\r\n\r\n"
        "We kept a locked ammo & tool stash in the back corner, alongside spare stock over at Golden State Hardware to the northwest.\"",
    ),
    (
        0x01110033,
        "BookV13ClueSubstationLog",
        "Registro de Cargas de la Subestación del Sureste",
        "Load Log — Southeastern Power Substation",
        "SUBESTACIÓN ELÉCTRICA DEL SURESTE — TURBINA #04\r\n\r\n"
        "«Un Núcleo de Fusión de grado militar sigue insertado en la reserva del cofre blindado junto al terminal. Los sistemas automatizados de torreta láser protegen la plataforma exterior.\r\n\r\n"
        "La llave de ingeniería debería encontrarse en la maleta de contratista olvidada al noroeste.»",
        "SOUTHEASTERN POWER SUBSTATION — TURBINE #04\r\n\r\n"
        "\"A military-grade Fusion Core remains sealed inside the armored strongbox next to the desk. Automated laser defense units still guard the perimeter.\r\n\r\n"
        "The maintenance key was last packed inside a contractor's suitcase along the northwest road.\"",
    ),
    (
        0x01110034,
        "BookV13ClueScrapyardMemo",
        "Lista de Chatarra del Este del Boneyard",
        "Scrapyard Tally — East Boneyard",
        "NAVE DE DESGUACE DEL ESTE DEL BONEYARD\r\n\r\n"
        "«Nuestra banda controla ahora este almacén y cobra peaje a quien cruce desde Adytum hacia el este.\r\n\r\n"
        "Por las noches se oyen chispas en la subestación al noreste y dicen que el viejo banco del oeste aún tiene intactas sus cajas de seguridad.»",
        "EAST BONEYARD SCRAPYARD WAREHOUSE\r\n\r\n"
        "\"Our crew controls this warehouse now and collects toll from anyone heading east out of Adytum.\r\n\r\n"
        "At night you can see sparks from the substation to the northeast, and word is the old bank to the west still has sealed deposit boxes.\"",
    ),
    (
        0x01110035,
        "BookV13ClueLiquorBazaarMemo",
        "Recibo de Licorería y Bazar del Sur",
        "Southern Supply & Liquor Store Receipt",
        "ULTRAMARINOS Y LICORERÍA DE LA RUTA SUR\r\n\r\n"
        "«Quedan botellas de Nuka-Cola Quantum, chapas en las máquinas registradoras y medicina de campaña bajo llave en el almacén trasero.\r\n\r\n"
        "Si bajas hacia El Eje o Adytum, detente también en el Bazar del Corredor Norte.»",
        "SOUTHERN ROUTE LIQUOR & PROVISIONS\r\n\r\n"
        "\"Bottles of Nuka-Cola Quantum, pre-war cash in the registers and field chems remain locked in the backroom safe.\r\n\r\n"
        "If you're traveling between The Hub and Adytum, check the Northern Corridor Bazaar too.\"",
    ),
]


# ---------------------------------------------------------------------------
# Local Building Terminals (TERM 0x01110040..0x0111004B, script_name=None)
# ---------------------------------------------------------------------------
TERM_DEFS: list[tuple[int, str, str, str, str, str, list[tuple[str, str, str, str]]]] = [
    (
        0x01110040,
        "TermV13POINorthRailDepot",
        "Terminal Ferroviario — Estación de Carga del Paso Norte",
        "Freight Terminal — Northern Pass Rail Depot",
        "SOUTHERN PACIFIC RAILROAD — ESTACIÓN DEL PASO NORTE (2077)\r\nSeleccione archivo de carga:",
        "SOUTHERN PACIFIC RAILROAD — NORTHERN PASS DEPOT (2077)\r\nSelect freight log:",
        [
            (
                "1. Manifiesto de Caudales y Conexion con el Tren Descarrilado",
                "1. Payroll Manifest & Derailed Freight Connection",
                "REGISTRO DE DESPACHO — ESTACIÓN DEL PASO NORTE\r\n\r\n"
                "«Nuestro último tren mixto partió hacia el sur por el Valle Central con cajas de suministros de Vault-Tec y los fondos de estación.\r\n\r\n"
                "Si la caja fuerte de esta oficina sigue bloqueada, busca la Llave Maestra en la maleta del revisor junto a los vagones volcados del desierto o utiliza ganzúa.»",
                "DISPATCH RECORD — NORTHERN PASS STATION\r\n\r\n"
                "\"Our final mixed freight departed south through the Central Valley carrying pre-war crates and station payroll.\r\n\r\n"
                "If this office floor safe is locked, look for the Master Key in the conductor's suitcase beside the derailed train cars down south, or pick the lock.\"",
            ),
            (
                "2. Paradas Ferroviarias Hermanas",
                "2. Sister Rail Depots Along the Line",
                "PUNTOS DE CARGA ACTIVOS ANTES DEL IMPACTO:\r\n"
                "- Estación de Carga del Paso Norte (aquí)\r\n"
                "- Almacén Ferroviario del Cañón Árido (Mojave oeste)\r\n"
                "- Muelle Ferroviario del Cruce Central (sur del Valle Central)",
                "ACTIVE FREIGHT STOPS BEFORE THE IMPACT:\r\n"
                "- Northern Pass Rail Depot (here)\r\n"
                "- Arid Canyon Rail Warehouse (west Mojave)\r\n"
                "- Central Crossing Rail Dock (south Central Valley)",
            ),
        ],
    ),
    (
        0x01110041,
        "TermV13POICentralRailDock",
        "Terminal Logístico — Muelle Ferroviario del Cruce Central",
        "Logistics Terminal — Central Crossing Rail Dock",
        "SOUTHERN PACIFIC RAILROAD — MUELLE DEL CRUCE CENTRAL\r\nRegistros de vagones y cajas fuertes:",
        "SOUTHERN PACIFIC RAILROAD — CENTRAL CROSSING RAIL DOCK\r\nBoxcar and safe records:",
        [
            (
                "1. Inventario de Cajas Fuertes y Llave Maestra",
                "1. Safe Inventory & Master Key Note",
                "«La caja de caudales del muelle contiene la paga trimestral en chapas y munición de escolta. Abre igualmente con la Llave Maestra del Southern Pacific abandonada cerca del tren descarrilado al sureste.»",
                "\"The dock safe holds the quarterly cap payroll and guard ammunition. It also opens with the Southern Pacific Master Key left near the derailed freight train to the southeast.\"",
            ),
            (
                "2. Rumores de Comercio Cercano",
                "2. Nearby Trade Rumors",
                "«Al norte de este cruce, rumbo a Junktown, sigue en pie la ferretería Golden State Hardware, y hacia el suroeste sobrevive una vieja licorería en la meseta central.»",
                "\"North of this junction on the road toward Junktown stands Golden State Hardware, and southwest sits an intact pre-war liquor store on the central plateau.\"",
            ),
        ],
    ),
    (
        0x01110042,
        "TermV13POIValleyAgroWarehouse",
        "Terminal del Capataz — Almacén Agroindustrial del Valle",
        "Foreman's Terminal — North Valley Agro Warehouse",
        "COOPERATIVA AGROINDUSTRIAL DE CALIFORNIA — OFICINA NORTE\r\nRegistros:",
        "CALIFORNIA AGRO-INDUSTRIAL CO-OP — NORTH OFFICE\r\nRecords:",
        [
            (
                "1. Nota de Cierre de Emergencia",
                "1. Emergency Lockup Note",
                "«Hemos guardado las chapas de caja y piezas de repuesto en la caja fuerte junto a la mesa. El banco de armas del rincón queda listo para defender los graneros.»",
                "\"Cash and spare supplies are locked inside the floor safe next to the desk. The corner weapons workbench remains operational for anyone defending the barns.\"",
            ),
            (
                "2. Ruta Hacia la Costa de Pacific Freight",
                "2. Road West Toward Pacific Freight Co.",
                "«Nuestros camiones solían llevar grano directamente al oeste hasta el gran almacén de Pacific Freight Co. junto a los acantilados del Pacífico.»",
                "\"Our trucks hauled grain due west straight to the Pacific Freight Co. logistics warehouse overlooking the ocean cliffs.\"",
            ),
        ],
    ),
    (
        0x01110043,
        "TermV13POIGoldenStateHardware",
        "Terminal de Inventario — Ferretería Golden State Hardware",
        "Inventory Terminal — Golden State Hardware",
        "FERRETERÍA GOLDEN STATE HARDWARE — JUNKTOWN NORTE\r\nControl de almacén:",
        "GOLDEN STATE HARDWARE — NORTH JUNKTOWN ROAD\r\nStock control:",
        [
            (
                "1. Alijo en Trastienda y Armería",
                "1. Backroom Stash & Workbench Note",
                "«Toda la munición de rifle .308, cajas de herramientas y chapas están guardadas en la caja fuerte de este comercio. Usa nuestra llave de trastienda o fuerza la cerradura.»",
                "\"All .308 rifle ammo, toolboxes and reserve caps are secured in our store floor safe. Use the backroom key from our traveling salesman's suitcase down the road or pick the lock.\"",
            ),
            (
                "2. Conexión con el Garaje de la Ruta Este",
                "2. Connection to Eastern Route Garage",
                "«Si necesitas banco de armaduras o combustible de taller, visita el Garaje Mecánico de la Ruta Este en la carretera hacia Bakersfield.»",
                "\"If you also need an armor workbench or heavy salvage, stop by the Eastern Route Garage on the Bakersfield road.\"",
            ),
        ],
    ),
    (
        0x01110044,
        "TermV13POIPowerSubstationSE",
        "Terminal de Telemetría — Subestación del Sureste",
        "Telemetry Terminal — Southeastern Power Substation",
        "RED ELÉCTRICA DEL SUR DE CALIFORNIA — SUBESTACIÓN SE\r\nEstado de sistemas:",
        "SOUTHERN CALIFORNIA POWER GRID — SE SUBSTATION\r\nSystem status:",
        [
            (
                "1. Reserva de Núcleo de Fusión y Defensas",
                "1. Fusion Core Reserve & Automated Defenses",
                "«Estado de turbina: fuera de línea. Estado del cofre blindado de ingeniería: SELLADO (contiene 1 Núcleo de Fusión intacto y células energéticas). Torretas automatizadas activas.»",
                "\"Turbine status: offline. Armored engineering safe: SEALED (holds 1 intact Fusion Core and fusion cells). Automated laser defenses active.\"",
            ),
            (
                "2. Subestación Gemela del Noroeste",
                "2. Sister Substation in the Northwest",
                "«Nuestra pareja de mantenimiento opera el Depósito Auxiliar del Noroeste en las montañas camino de Mariposa.»",
                "\"Our sister maintenance crew operates the Northwest Supply Depot in the mountains toward Mariposa.\"",
            ),
        ],
    ),
    (
        0x01110045,
        "TermV13POINWDepot",
        "Terminal de Intendencia — Depósito Auxiliar Noroeste",
        "Quartermaster Terminal — Northwest Supply Depot",
        "DEPÓSITO AUXILIAR DE INTENDENCIA NO — SIERRA / MARIPOSA\r\nRegistros:",
        "NORTHWEST SUPPLY DEPOT — SIERRA / MARIPOSA ROAD\r\nRecords:",
        [
            (
                "1. Suministros Energéticos y Munición",
                "1. Energy Stock & Munitions",
                "«Caja fuerte sellada con células de fusión, munición 5.56mm y botiquines de campaña. Se abre con la Llave de Subestación de la maleta accidentada al sur.»",
                "\"Safe sealed with fusion cells, 5.56mm ammo and field medkits. Unlocks with the Substation Key carried in the contractor suitcase down the road.\"",
            ),
            (
                "2. Aviso de Anomalías Costeras",
                "2. Coastal Logistics Warning",
                "«Al oeste hacia la costa el almacén de Pacific Freight Co. permanece cerrado tras los combates con saqueadores.»",
                "\"West toward the ocean, Pacific Freight Co.'s main warehouse remains barricaded by coastal raiders.\"",
            ),
        ],
    ),
    (
        0x01110046,
        "TermV13POICannery",
        "Terminal Portuario — Conservera Bahía Monterrey Sur",
        "Harbor Terminal — South Monterey Bay Cannery",
        "CONSERVERA PESQUERA DE BAHÍA MONTERREY SUR\r\nLibro de muelle:",
        "SOUTH MONTEREY BAY CANNERY\r\nDockside ledger:",
        [
            (
                "1. Cierre del Muelle y Peligro Mirelurk",
                "1. Dock Lockup & Mirelurk Threat",
                "«Las criaturas acorazadas de la marea han invadido los acantilados. Todas las raciones de reserva, Rad-X y chapas de la semana han quedado en la caja fuerte del capataz.»",
                "\"Armored tide creatures have overrun the beachhead. Reserve rations, Rad-X and weekly payroll are locked inside the foreman's floor safe.\"",
            ),
        ],
    ),
    (
        0x01110047,
        "TermV13POIMojaveBunker",
        "Terminal del Refugio Familiar del Mojave",
        "Mojave Family Bunker Terminal",
        "SISTEMA AUXILIAR VAULT-BÚNKER PRIVADO #09 (MOJAVE)\r\nRegistros de supervivencia:",
        "PRIVATE CONCRETE BUNKER AUXILIARY SYSTEM #09 (MOJAVE)\r\nSurvival logs:",
        [
            (
                "1. Inventario de Provisiones del Sótano",
                "1. Bunker Provision Inventory",
                "«Todas las estanterías, camas y mesas de trabajo han resistido el paso de décadas. Revisa cada taquilla, armario y esquina antes de salir de nuevo al desierto.»",
                "\"All shelves, cots and workbenches held steady for decades. Check every cabinet, footlocker and table corner before heading back into the desert.\"",
            ),
            (
                "2. Conexión con Sunset Caravan Storage",
                "2. Sunset Caravan Storage Nearby",
                "«Al noroeste de aquí se levanta la gran nave Sunset Caravan Storage, repleta de mercancía intacta pero tomada por saqueadores.»",
                "\"Northwest of here stands the Sunset Caravan Storage warehouse, stocked with intact freight though occupied by raiders.\"",
            ),
        ],
    ),
    (
        0x01110048,
        "TermV13POIRexallPharmacy",
        "Terminal Farmacéutico — Bakersfield Rexall",
        "Pharmacy Terminal — Bakersfield Rexall",
        "FARMACIA CENTRAL BAKERSFIELD REXALL (RECETARIO PREBÉLICO)\r\nRegistros:",
        "BAKERSFIELD REXALL PHARMACY (PRE-WAR DISPENSARY)\r\nLogs:",
        [
            (
                "1. Reservas Médicas de la Farmacia",
                "1. Pharmacy Medical Reserves",
                "«Además de los botiquines de pared y estanterías, la Caja Fuerte Médica de la trastienda conserva Estimulantes, Med-X, RadAway y Mentats. Abre con nuestra Llave de Botica o ganzúa experta.»",
                "\"On top of the wall medkits and shelves, our backroom Medical Safe holds Stimpaks, Med-X, RadAway and Mentats. Opens with our Pharmacy Key or expert lockpicking.\"",
            ),
        ],
    ),
    (
        0x01110049,
        "TermV13POIPacificFreight",
        "Terminal de Logística — Pacific Freight Co.",
        "Logistics Terminal — Pacific Freight Co.",
        "PACIFIC FREIGHT CO. — GRAN ALMACÉN LOGÍSTICO\r\nRegistros de carga:",
        "PACIFIC FREIGHT CO. — LOGISTICS WAREHOUSE\r\nCargo logs:",
        [
            (
                "1. Alijo del Piso Superior y Munición",
                "1. Upper-Floor Stash & Munitions",
                "«La oficina elevada en el tercer nivel guarda nuestro arcón de caudales con chapas, armas y cajas de munición de la empresa. Cuidado con los merodeadores que han ocupado los pasillos inferiores.»",
                "\"The elevated third-floor office houses our corporate strongbox with caps, firearms and ammo crates. Watch for raiders holding the lower catwalks.\"",
            ),
        ],
    ),
    (
        0x0111004A,
        "TermV13POISunsetStorage",
        "Terminal Comercial — Sunset Caravan Storage",
        "Commercial Terminal — Sunset Caravan Storage",
        "SUNSET CARAVAN STORAGE — DEPÓSITO MAYORISTA DEL MOJAVE\r\nRegistros:",
        "SUNSET CARAVAN STORAGE — MOJAVE WHOLESALE DEPOT\r\nRecords:",
        [
            (
                "1. Inventario de Contenedores y Caja del Despacho",
                "1. Container Stock & Upper Office Safe",
                "«Cada planta de esta nave aloja taquillas, armarios industriales y cajas de suministros. La Caja Fuerte Mayorista del despacho superior se abre con la llave de oficina encontrada en las dunas cercanas.»",
                "\"Every floor in this warehouse holds lockers, garage cabinets and supply crates. The Wholesale Safe in the top office opens with the office key lost in the nearby dunes.\"",
            ),
        ],
    ),
    (
        0x0111004B,
        "TermV13POICaliforniaBank",
        "Terminal de Dirección — California Savings & Trust",
        "Manager's Terminal — California Savings & Trust",
        "CALIFORNIA SAVINGS & TRUST — SUCURSAL BONEYARD\r\nSistema de cámara y seguridad:",
        "CALIFORNIA SAVINGS & TRUST — BONEYARD BRANCH\r\nVault & security system:",
        [
            (
                "1. Estado de la Cámara Acorazada y Cajas de Pared",
                "1. Bank Vault & Safety Deposit Boxes",
                "«Todas las compuertas principales de la cámara han quedado abiertas tras el corte de red, pero la Caja Fuerte Maestra del Director y las cajas de seguridad individuales requieren ganzúa o la Llave de Dirección.»",
                "\"The main vault bulkhead has unlocked following the grid failure, though the Manager's Master Safe and private deposit boxes still require lockpicking or Manager Vance's Key.\"",
            ),
            (
                "2. Aviso sobre el Gerente Vance",
                "2. Notice Regarding Manager Vance",
                "«Vance escapó hacia el norte por debajo del viaducto elevado con su valija personal; si no logró sobrevivir al colapso de la autopista, su llave seguirá junto a sus restos.»",
                "\"Vance fled north under the elevated highway overpass with his personal briefcase; if the collapse caught up with him, his key will still lie with his case.\"",
            ),
        ],
    ),
]


# ---------------------------------------------------------------------------
# Clue Additions Appended to 8 Existing Settlement/Outpost Terminals
# ---------------------------------------------------------------------------
EXISTING_TERM_CLUES: dict[int, tuple[int, str, str, str, str]] = {
    0x0100113F: (
        91,
        "4. [EXPLORACIÓN] Nota de Ed: El Sótano Familiar bajo la Sierra Alta",
        "4. [EXPLORATION] Ed's Note: The Storm Cellar Below High Sierra",
        "APUNTE AL MARGEN EN EL TERMINAL DE EXPEDICIÓN DE ED\r\n\r\n"
        "«Por si sigues rumbo al suroeste de las montañas tras cruzar estas galerías: nuestros mapas topográficos marcan un viejo Sótano de Tormenta familiar de preguerra y un depósito auxiliar de intendencia en las laderas occidentales de la sierra, además de una farmacia rural intacta camino del sur. Revisa siempre las maletas abandonadas junto a vehículos y miradores.»",
        "MARGIN NOTE ON ED'S EXPEDITION TERMINAL\r\n\r\n"
        "\"If you swing southwest along the mountain ridges: old pre-war topo charts mark a family Storm Cellar and a Northwest Supply Depot on the western slopes, plus an intact rural pharmacy toward the foothills. Keep your eyes peeled for lost suitcases beside wrecked vehicles and cliffs.\"",
    ),
    0x0100119C: (
        91,
        "4. [EXPLORACIÓN] Avistamientos al Norte: Depósito Ferroviario y Tren Descarrilado",
        "4. [EXPLORATION] Northern Recon: Rail Freight Depot & Derailed Train",
        "INFORME DE EXPLORACIÓN — CAPITÁN SETH (SHADY SANDS)\r\n\r\n"
        "«Nuestras patrullas han visto el viejo Depósito de Carga del Southern Pacific entre las colinas al noroeste, cargado aún de cajas prebélicas. También dicen los arrieros que entre las maletas del tren descarrilado del Valle Central yace la llave maestra de las estaciones ferroviarias.»",
        "RECON REPORT — CAPTAIN SETH (SHADY SANDS)\r\n\r\n"
        "\"Our scouts spotted an intact Southern Pacific Freight Depot up in the pass northwest of here still packed with pre-war crates. Caravan hands also swear the conductor's suitcase by the derailed train in the Central Valley still holds the master key to the rail stations.\"",
    ),
    0x01001199: (
        91,
        "2. [EXPLORACIÓN] Pistas del Mojave: Sunset Storage y Refugio Subterráneo",
        "2. [EXPLORATION] Mojave Leads: Sunset Storage & Desert Bunker",
        "ANOTACIÓN DE CARAVANAS — EXPLORADORA DIANA (PASO ORIENTAL)\r\n\r\n"
        "«Si desvías la ruta hacia el sur y el este del Mojave encontrarás el enorme almacén mayorista Sunset Caravan Storage tomado por bandidos, y más al este un refugio subterráneo de hormigón intacto. Un capataz perdió su maleta con la llave del almacén en las dunas cercanas.»",
        "CARAVAN MEMO — SCOUT DIANA (EASTERN PASS)\r\n\r\n"
        "\"If you veer south and east across the Mojave mesas you'll find the big Sunset Caravan Storage depot overrun by raiders, and an intact underground bunker further east. A warehouse foreman dropped his suitcase with the office key out in the nearby dunes.\"",
    ),
    0x01001197: (
        91,
        "3. [EXPLORACIÓN] Negocios Prebélicos: Golden State Hardware y Almacenes",
        "3. [EXPLORATION] Pre-War Shops: Golden State Hardware & Valley Depots",
        "LIBRO DE PROVEEDORES DE DARKWATER — JUNKTOWN\r\n\r\n"
        "«Al norte de Junktown sobrevive nuestra vieja proveedora de munición y herramientas, Golden State Hardware, y hacia el sureste en la carretera a Bakersfield hay un garaje mecánico completo con bancos de taller. Si buscas provisiones sin depender de nadie, merece la pena registrarlos.»",
        "DARKWATER SUPPLIER LOG — JUNKTOWN\r\n\r\n"
        "\"North of Junktown stands our old supplier of ammo and tools, Golden State Hardware, and southeast along the Bakersfield highway sits a full garage workshop with serviceable benches. Well worth looting if you're traveling light on supplies.\"",
    ),
    0x01001198: (
        91,
        "3. [EXPLORACIÓN] Boletín de Arrieros: Banco del Boneyard, Licorería y Muelle",
        "3. [EXPLORATION] Caravan Bulletin: Boneyard Bank, Liquor Store & Rail Dock",
        "TABLÓN LIBRE DE LOS FAR GO TRADERS — EL EJE\r\n\r\n"
        "«Aviso a buscavidas: quedan intactos una licorería y ultramarinos en la meseta oeste de El Eje, el muelle ferroviario del cruce central al norte, y la antigua sucursal bancaria California Savings & Trust en el suroeste del Boneyard. Su gerente perdió la llave en una maleta bajo los viaductos rotos del norte del Boneyard.»",
        "FAR GO TRADERS FREE BOARD — THE HUB\r\n\r\n"
        "\"Heads up for scavengers: an intact liquor store sits on the plateau northwest of The Hub, the Central Crossing Rail Dock lies north, and California Savings & Trust Bank still stands in the southwest Boneyard. The bank manager dropped his key briefcase under the broken highway viaduct north of the bank.\"",
    ),
    0x0100119A: (
        91,
        "2. [EXPLORACIÓN] Barrido Costero y Subestación Energética de West Tek",
        "2. [EXPLORATION] Coastal Recon & Southern Power Substation",
        "REPORTE DE RECONOCIMIENTO DE LARGO ALCANCE — LOST HILLS\r\n\r\n"
        "«Hacia el oeste en los acantilados costeros operan un almacén portuario y la antigua conservera de Monterrey Sur, y más al norte el enorme depósito logístico Pacific Freight Co. Por otra parte, los sensores térmicos registran actividad robótica en la subestación eléctrica situada justo al norte de El Resplandor.»",
        "LONG-RANGE RECON LOG — LOST HILLS\r\n\r\n"
        "\"West along the Pacific bluffs stand the Cliffside Port Warehouse, the South Monterey Cannery, and further north the huge Pacific Freight Co. logistics depot. Meanwhile, thermal sensors detect active pre-war robots guarding the power substation just north of The Glow.\"",
    ),
    0x01001185: (
        91,
        "3. [EXPLORACIÓN] Edificios de Bakersfield: Farmacia Rexall y Almacén Sur",
        "3. [EXPLORATION] Bakersfield Ruins: Rexall Pharmacy & South Depot",
        "NOTAS DE SAQUEO DE GARRET — LA SALA DE LOS MUERTOS\r\n\r\n"
        "«Al suroeste de nuestra cuenca urbana sigue abierta la Farmacia Central Bakersfield Rexall, abarrotada de medicinas aunque plagada de necrófagos salvajes, y al sur se alza un almacén de suministros de preguerra. Uno de nuestros exploradores vio el maletín del distribuidor médico junto al gran acueducto al oeste de Necrópolis.»",
        "GARRET'S SCAVENGE LOG — HALL OF THE DEAD\r\n\r\n"
        "\"Southwest of our basin sits Bakersfield Rexall Pharmacy, overflowing with chems though packed with feral ghouls, alongside a pre-war supply warehouse to the south. One of our runners spotted a medical distributor's briefcase beside the aqueduct west of Necropolis.\"",
    ),
    0x0100119B: (
        91,
        "3. [EXPLORACIÓN] Almacenes y Cámara del Banco en el Sur del Boneyard",
        "3. [EXPLORATION] Southern Ruins: Bank Vault, Scrapyard & Bazaar",
        "APUNTES DE CAMPO DE LOS CONTRABANDISTAS — ADYTUM\r\n\r\n"
        "«Si vais al oeste de la Catedral tenéis el viejo banco California Savings & Trust (cuya llave maestra de dirección cayó en una maleta bajo los restos del viaducto elevado cercano); al norte de Adytum tenéis el Bazar del Corredor y al sureste la Nave de Desguace tomada por saqueadores.»",
        "GUN RUNNERS FIELD NOTES — ADYTUM\r\n\r\n"
        "\"West toward the Cathedral stands the old California Savings & Trust bank—the manager's key case fell under the broken elevated highway nearby. North of Adytum sits the Corridor Bazaar, and to the southeast a scrapyard warehouse full of scavengers.\"",
    ),
}


# ---------------------------------------------------------------------------
# 10 Hostile Archetypes (NPC_ 0x01110080..0x01110089)
# ---------------------------------------------------------------------------
# (fid, edid, full_es, full_en, shrt_es, shrt_en, tpl_kind, level, hp, inv, outfit, hostile_to)
NPC_DEFS: list[tuple[int, str, str, str, str, str, str, int, float, list[tuple[int, int]], int | None]] = [
    (
        0x01110080, "NPC_V13_POIScavengerRaider",
        "Carroñero de los Almacenes", "Warehouse Scavenger",
        "Carroñero", "Scavenger",
        "raider", 10, 145.0,
        [(ITEM_PIPE_PISTOL, 1), (ITEM_AMMO_10MM, 18), (ITEM_CAPS, 18)],
        0x0009A145,
    ),
    (
        0x01110081, "NPC_V13_POIRaiderForemanValley",
        "Jefe de Banda del Valle", "Valley Gang Boss",
        "Jefe Bandido", "Gang Boss",
        "raider", 14, 210.0,
        [(0x0111002A, 1), (ITEM_10MM_PISTOL, 1), (ITEM_AMMO_10MM, 32), (ITEM_STIMPAK, 2), (ITEM_CAPS, 48)],
        0x01001011,
    ),
    (
        0x01110082, "NPC_V13_POIRaiderCoastBoss",
        "Cabecilla de la Costa", "Coastal Raider Captain",
        "Cabecilla Costero", "Coastal Captain",
        "raider", 15, 225.0,
        [(0x0111002B, 1), (ITEM_COMBAT_SHOTGUN, 1), (ITEM_AMMO_SHOTGUN, 24), (ITEM_STIMPAK, 2), (ITEM_CAPS, 60)],
        0x01001011,
    ),
    (
        0x01110083, "NPC_V13_POIRaiderSunsetBoss",
        "Capitán Saqueador de Sunset", "Sunset Storage Raider Captain",
        "Capitán Saqueador", "Raider Captain",
        "raider", 15, 230.0,
        [(0x0111002C, 1), (ITEM_COMBAT_SHOTGUN, 1), (ITEM_AMMO_SHOTGUN, 24), (ITEM_STIMPAK, 2), (ITEM_CAPS, 65)],
        0x01001011,
    ),
    (
        0x01110084, "NPC_V13_POIFeralGhoulStore",
        "Necrófago Salvaje de Ruinas", "Ruin Feral Ghoul",
        "Necrófago Salvaje", "Feral Ghoul",
        "feralghoul", 10, 140.0,
        [(ITEM_CAPS, 14), (ITEM_RADX, 1)],
        None,
    ),
    (
        0x01110085, "NPC_V13_POIRadroachCellar",
        "Mutaracha de Sótano", "Cellar Radroach",
        "Mutaracha", "Radroach",
        "radroach", 4, 45.0,
        [],
        None,
    ),
    (
        0x01110086, "NPC_V13_POIMoleratTunnel",
        "Rata Topo Excavadora", "Burrowing Mole Rat",
        "Rata Topo", "Mole Rat",
        "molerat", 7, 85.0,
        [],
        None,
    ),
    (
        0x01110087, "NPC_V13_POIRadscorpionLurker",
        "Mutascorpión Acechador", "Lurking Radscorpion",
        "Mutascorpión", "Radscorpion",
        "radscorpion", 13, 185.0,
        [],
        None,
    ),
    (
        0x01110088, "NPC_V13_POISecurityProtectron",
        "Protectrón de Seguridad Prebélico", "Pre-War Security Protectron",
        "Protectrón", "Protectron",
        "protectron", 14, 215.0,
        [(ITEM_AMMO_FUSION_CELL, 24), (ITEM_CAPS, 20)],
        None,
    ),
    (
        0x01110089, "NPC_V13_POISecurityTurret",
        "Torreta Láser de Subestación", "Substation Laser Turret",
        "Torreta Láser", "Laser Turret",
        "turret", 12, 160.0,
        [(ITEM_AMMO_FUSION_CELL, 20)],
        None,
    ),
]


# ---------------------------------------------------------------------------
# 10 Lost Suitcases (0x01110060..69) + 12 Themed Safes/Stashes (0x0111006A..75)
# ---------------------------------------------------------------------------
# (fid, edid, full_es, full_en, tpl_key, modl_override, items)
CONT_DEFS: list[tuple[int, str, str, str, str, str | None, list[tuple[int, int]]]] = [
    # 10 Suitcases / Explorer Bags
    (
        0x01110060, "ContV13POISuitcaseRailTrain",
        "Maleta Perdida del Revisor del Southern Pacific", "Lost Southern Pacific Conductor's Suitcase",
        "cont_suitcase", None,
        [(0x01110001, 1), (0x01110020, 1), (ITEM_CAPS, 160), (ITEM_BOBBYPIN, 6), (ITEM_AMMO_10MM, 24)],
    ),
    (
        0x01110061, "ContV13POISuitcaseBankViaduct",
        "Valija Perdida del Gerente Vance (Banco California)", "Manager Vance's Lost Briefcase (California Bank)",
        "cont_suitcase", None,
        [(0x01110002, 1), (0x01110021, 1), (ITEM_CAPS, 220), (ITEM_STIMPAK, 2), (ITEM_AMMO_44, 18)],
    ),
    (
        0x01110062, "ContV13POISuitcaseAqueductPharm",
        "Maletín de Distribuidor Médico (Acueducto)", "Medical Distributor's Lost Case (Aqueduct)",
        "cont_suitcase", None,
        [(0x01110003, 1), (0x01110022, 1), (ITEM_CAPS, 115), (ITEM_STIMPAK, 3), (ITEM_RADAWAY, 3)],
    ),
    (
        0x01110063, "ContV13POISuitcaseCoastOverlook",
        "Maleta de Encargado Portuario (Mirador Costero)", "Harbor Master's Lost Suitcase (Cliff Overlook)",
        "cont_suitcase", None,
        [(0x01110004, 1), (0x01110023, 1), (ITEM_CAPS, 145), (ITEM_AMMO_SHOTGUN, 20), (ITEM_PURIFIED_WATER, 2)],
    ),
    (
        0x01110064, "ContV13POISuitcaseMariposaRoad",
        "Maletín de Contratista Eléctrico (Ruta de Mariposa)", "Power Contractor's Case (Mariposa Highway)",
        "cont_suitcase", None,
        [(0x01110005, 1), (0x01110024, 1), (ITEM_CAPS, 175), (ITEM_AMMO_FUSION_CELL, 24), (ITEM_RADX, 2)],
    ),
    (
        0x01110065, "ContV13POISuitcaseWhitneyRidge",
        "Maleta de Montaña de la Familia Miller", "Miller Family's Mountain Suitcase",
        "cont_suitcase", None,
        [(0x01110006, 1), (0x01110025, 1), (ITEM_CAPS, 95), (ITEM_STIMPAK, 3), (ITEM_PURIFIED_WATER, 3)],
    ),
    (
        0x01110066, "ContV13POISuitcaseCentralBridge",
        "Maleta de Viajante de Golden State Hardware", "Golden State Hardware Salesman's Suitcase",
        "cont_suitcase", None,
        [(0x01110007, 1), (0x01110026, 1), (ITEM_CAPS, 130), (ITEM_AMMO_308, 20), (ITEM_BOBBYPIN, 8)],
    ),
    (
        0x01110067, "ContV13POISuitcaseMojaveDunes",
        "Maleta de Capataz de Sunset Caravan Storage", "Sunset Caravan Foreman's Lost Suitcase",
        "cont_suitcase", None,
        [(0x01110008, 1), (0x01110027, 1), (ITEM_CAPS, 190), (ITEM_AMMO_556, 30), (ITEM_STIMPAK, 2)],
    ),
    (
        0x01110068, "ContV13POISuitcaseSouthCoast",
        "Maleta de Viajero del Litoral Sur", "Southern Coast Traveler's Suitcase",
        "cont_suitcase", None,
        [(0x01110028, 1), (ITEM_CAPS, 125), (ITEM_NUKA_COLA, 2), (ITEM_AMMO_10MM, 20), (ITEM_STIMPAK, 2)],
    ),
    (
        0x01110069, "ContV13POISuitcaseSEDesert",
        "Bolsa de Prospector Perdido del Sureste", "Lost Southeastern Prospector's Bag",
        "cont_duffle", None,
        [(0x01110029, 1), (ITEM_CAPS, 185), (ITEM_RADAWAY, 2), (ITEM_AMMO_FUSION_CELL, 20), (ITEM_BOBBYPIN, 5)],
    ),
    # 12 Themed Safes & Stashes
    (
        0x0111006A, "ContV13POISafeRailStation",
        "Caja Fuerte de Taquilla — Southern Pacific", "Payroll Safe — Southern Pacific",
        "cont_safefloor", None,
        [(0x01110030, 1), (ITEM_CAPS, 380), (ITEM_AMMO_10MM, 36), (ITEM_AMMO_308, 24), (ITEM_STIMPAK, 3), (ITEM_BOBBYPIN, 6)],
    ),
    (
        0x0111006B, "ContV13POISafeBankVaultMaster",
        "Caja Fuerte Principal de Dirección — California Savings", "Manager's Master Vault Safe — California Savings",
        "cont_safefloor", None,
        [(0x0111002D, 1), (ITEM_CAPS, 650), (ITEM_AMMO_44, 30), (ITEM_AMMO_556, 45), (ITEM_STIMPAK, 4), (ITEM_NUKA_QUANTUM if False else ITEM_QUANTUM, 1)],
    ),
    (
        0x0111006C, "ContV13POISafePharmacyChems",
        "Caja Fuerte de Narcóticos de Farmacia", "Pharmacy Controlled Chems Safe",
        "cont_safefloor", None,
        [(ITEM_CAPS, 210), (ITEM_STIMPAK, 6), (ITEM_RADAWAY, 5), (ITEM_RADX, 4), (ITEM_MEDX, 3), (ITEM_MENTATS, 3)],
    ),
    (
        0x0111006D, "ContV13POISafePacificFreight",
        "Caja Fuerte de Caudales — Pacific Freight Co.", "Corporate Strongbox — Pacific Freight Co.",
        "cont_safefloor", None,
        [(ITEM_CAPS, 440), (ITEM_AMMO_SHOTGUN, 36), (ITEM_AMMO_556, 40), (ITEM_STIMPAK, 3), (ITEM_PURIFIED_WATER, 3)],
    ),
    (
        0x0111006E, "ContV13POISafeSubstationEnergy",
        "Cofre Blindado de Ingeniería — Subestación", "Armored Engineering Safe — Substation",
        "cont_safefloor", None,
        [(0x01110033, 1), (ITEM_FUSION_CORE, 1), (ITEM_AMMO_FUSION_CELL, 60), (ITEM_CAPS, 240), (ITEM_RADX, 3)],
    ),
    (
        0x0111006F, "ContV13POISafeStormCellar",
        "Caja Fuerte de Emergencia del Sótano Whitney", "Whitney Storm Cellar Emergency Safe",
        "cont_safefloor", None,
        [(0x0111002E, 1), (ITEM_CAPS, 265), (ITEM_PURIFIED_WATER, 4), (ITEM_STIMPAK, 4), (ITEM_AMMO_10MM, 32)],
    ),
    (
        0x01110070, "ContV13POISafeHardwareBack",
        "Caja Fuerte de Trastienda — Golden State Hardware", "Backroom Safe — Golden State Hardware",
        "cont_safefloor", None,
        [(ITEM_CAPS, 290), (ITEM_AMMO_308, 36), (ITEM_AMMO_SHOTGUN, 28), (ITEM_BOBBYPIN, 12), (ITEM_STIMPAK, 2)],
    ),
    (
        0x01110071, "ContV13POISafeSunsetStorage",
        "Caja Fuerte Mayorista — Sunset Caravan Storage", "Wholesale Office Safe — Sunset Caravan Storage",
        "cont_safefloor", None,
        [(ITEM_CAPS, 480), (ITEM_AMMO_556, 50), (ITEM_AMMO_10MM, 40), (ITEM_STIMPAK, 4), (ITEM_PSYCHO, 2)],
    ),
    (
        0x01110072, "ContV13POISafeWarehouseForeman",
        "Caja Fuerte de Capataz de Almacén Industrial", "Industrial Warehouse Foreman's Safe",
        "cont_safefloor", None,
        [(0x01110034, 1), (ITEM_CAPS, 310), (ITEM_AMMO_10MM, 30), (ITEM_AMMO_SHOTGUN, 24), (ITEM_STIMPAK, 3)],
    ),
    (
        0x01110073, "ContV13POISafeCoastalCannery",
        "Caja Fuerte de Lonja de Conservera Costera", "Cannery & Harbor Office Safe",
        "cont_safefloor", None,
        [(0x01110031, 1), (ITEM_CAPS, 275), (ITEM_PURIFIED_WATER, 5), (ITEM_RADAWAY, 3), (ITEM_AMMO_10MM, 28)],
    ),
    (
        0x01110074, "ContV13POISafeGarageWorkshop",
        "Arcón Cerrado de Herramientas y Munición del Garaje", "Locked Garage Tool & Ammo Chest",
        "cont_toolbox", None,
        [(0x01110032, 1), (ITEM_CAPS, 220), (ITEM_BOBBYPIN, 10), (ITEM_AMMO_SHOTGUN, 24), (ITEM_STIMPAK, 2)],
    ),
    (
        0x01110075, "ContV13POISafeLiquorBazaar",
        "Caja Fuerte de Mostrador — Ultramarinos y Bazar", "Store Counter Safe — Liquor & Bazaar",
        "cont_safefloor", None,
        [(0x01110035, 1), (ITEM_CAPS, 320), (ITEM_NUKA_CHERRY, 3), (ITEM_QUANTUM, 1), (ITEM_STIMPAK, 2)],
    ),
]


# ---------------------------------------------------------------------------
# 12 Bidirectional XTEL Load Door Base Types (0x01110100..0x0111010B)
# ---------------------------------------------------------------------------
DOOR_PAIR_DEFS: list[tuple[int, int, str, str, str, str, str, str, str, str, str]] = [
    # (ext_dfid, int_dfid, ext_edid, ext_es, ext_en, ext_tpl_key, int_edid, int_es, int_en, int_tpl_key, label)
    (
        0x01110100, 0x01110101,
        "DoorV13CellarWhitneyHatchIn", "Trampilla — Sótano de Tormenta de Whitney", "Hatch — Whitney Storm Cellar", "door_hatch",
        "DoorV13CellarWhitneyLadderOut", "Escalerilla al Exterior — Sierra Alta", "Ladder to Surface — High Sierra", "door_ladder_tall",
        "cellar",
    ),
    (
        0x01110102, 0x01110103,
        "DoorV13MojaveBunkerIn", "Compuerta — Refugio Familiar del Mojave", "Hatch — Mojave Family Bunker", "door_util_load",
        "DoorV13MojaveBunkerOut", "Salida al Yermo — Mesetas del Mojave", "Exit to Wasteland — Mojave Mesas", "door_rv_ladder",
        "bunker",
    ),
    (
        0x01110104, 0x01110105,
        "DoorV13RexallPharmIn", "Farmacia Central «Bakersfield Rexall»", "Bakersfield Rexall Pharmacy", "door_woodwinload",
        "DoorV13RexallPharmOut", "Salida — Afueras de Bakersfield", "Exit — Bakersfield Outskirts", "door_woodwinload",
        "pharm",
    ),
    (
        0x01110106, 0x01110107,
        "DoorV13PacificFreightIn", "Almacén Logístico «Pacific Freight Co.»", "Pacific Freight Co. Warehouse", "door_woodwinload",
        "DoorV13PacificFreightOut", "Salida — Acantilados del Pacífico", "Exit — Pacific Coastal Bluffs", "door_woodwinload",
        "freight",
    ),
    (
        0x01110108, 0x01110109,
        "DoorV13SunsetStorageIn", "Depósito Mayorista «Sunset Caravan Storage»", "Sunset Caravan Storage", "door_woodwinload",
        "DoorV13SunsetStorageOut", "Salida — Ruta del Mojave", "Exit — Mojave Caravan Road", "door_woodwinload",
        "sunset",
    ),
    (
        0x0111010A, 0x0111010B,
        "DoorV13CalBankIn", "Sucursal «California Savings & Trust Bank»", "California Savings & Trust Bank", "door_woodwinload",
        "DoorV13CalBankOut", "Salida — Distrito Suroeste del Boneyard", "Exit — Southwest Boneyard", "door_wood_dbl_load",
        "bank",
    ),
]


# ---------------------------------------------------------------------------
# Helpers & Building / Site Generators
# ---------------------------------------------------------------------------
def _rotate_local_to_world(
    cx: float, cy: float, cz: float, d_rz: float, lx: float, ly: float, lz: float
) -> tuple[float, float, float]:
    cos_d = math.cos(d_rz)
    sin_d = math.sin(d_rz)
    return (cx + lx * cos_d + ly * sin_d, cy - lx * sin_d + ly * cos_d, cz + lz)


def _place_group(
    next_fid: int,
    cx: float,
    cy: float,
    cz: float,
    target_rz: float,
    base_rz: float,
    pieces: list[tuple[Any, ...]],
    category: str = "building",
) -> tuple[int, list[Phase4Ref]]:
    d_rz = target_rz - base_rz
    cos_d = math.cos(d_rz)
    sin_d = math.sin(d_rz)
    two_pi = 2.0 * math.pi
    out: list[Phase4Ref] = []
    fid = next_fid
    for item in pieces:
        base_fid = item[0]
        dx, dy, dz, rx, ry, rz = item[1:7]
        lock_lvl = item[7] if len(item) > 7 else 0
        key_fid = item[8] if len(item) > 8 else 0
        scl = item[9] if len(item) > 9 else None
        wx = cx + dx * cos_d + dy * sin_d
        wy = cy - dx * sin_d + dy * cos_d
        wz = cz + dz
        wrz = (rz + d_rz) % two_pi
        out.append(
            Phase4Ref(
                fid=fid,
                base_fid=base_fid,
                wx=wx,
                wy=wy,
                wz=wz,
                rx=rx,
                ry=ry,
                rz=wrz,
                lock_level=lock_lvl,
                key_fid=key_fid,
                scale=scl,
                category=category,
            )
        )
        fid += 1
    return fid, out


def _open_warehouse_pieces(
    variant: str,
    safe_fid: int,
    safe_lock: int,
    safe_key: int,
    term_fid: int | None,
    book_fid: int | None = None,
) -> list[tuple[Any, ...]]:
    """
    Seamless 512x512 Wicked-grid corrugated metal warehouse + side loading dock & steps.
    Front double doorway opens toward +Y; interior floor sits cleanly at dz = +28.0
    above ground, backed by solid -224u foundation piers so slopes never create gaps.
    """
    pz = 28.0
    pieces: list[tuple[Any, ...]] = [
        # Stepped entry foundation apron (gz+14 step -> gz+28 floor) & full -224u under-piers
        (STAT_FOUNDATION_PIER, -128.0, -128.0, pz - 1.0, 0.0, 0.0, 0.0),
        (STAT_FOUNDATION_PIER,  128.0, -128.0, pz - 1.0, 0.0, 0.0, 0.0),
        (STAT_FOUNDATION_PIER, -128.0,  128.0, pz - 1.0, 0.0, 0.0, 0.0),
        (STAT_FOUNDATION_PIER,  128.0,  128.0, pz - 1.0, 0.0, 0.0, 0.0),
        (STAT_FOUNDATION_PIER,    0.0,  384.0, 14.0,     0.0, 0.0, 0.0),  # Entry step landing (+14u step from ground)
        # Side outdoor loading platform (+28u) on foundation piers
        (STAT_FOUNDATION_PIER,  384.0, -128.0, pz - 1.0, 0.0, 0.0, 0.0),
        (STAT_FOUNDATION_PIER,  384.0,  128.0, pz - 1.0, 0.0, 0.0, 0.0),
        (0x0006DD83,            384.0, -128.0, pz,       0.0, 0.0, 0.0),  # WrhsPlatFloor01
        (0x0006DD83,            384.0,  128.0, pz,       0.0, 0.0, 0.0),  # WrhsPlatFloor01
        # Complete 512x512 Warehouse Shell (aligned 1:1 to Fallout4.esm Wicked Shipping shed)
        (0x00074B0B, -128.0,  127.3, pz,         0.0, 0.0, 4.7124),  # WrhsFloor01EdgeCorIn01 NW
        (0x00074B0B,  128.0,  127.3, pz,         0.0, 0.0, 0.0000),  # WrhsFloor01EdgeCorIn01 NE
        (0x00074B0B, -128.0, -128.7, pz,         0.0, 0.0, 3.1416),  # WrhsFloor01EdgeCorIn01 SW
        (0x00074B0B,  128.0, -128.7, pz,         0.0, 0.0, 1.5708),  # WrhsFloor01EdgeCorIn01 SE
        (0x00089E28, -128.0,  127.3, pz,         0.0, 0.0, 1.5708),  # West Wall N (broken window)
        (0x000884C1, -128.0, -128.7, pz,         0.0, 0.0, 1.5708),  # West Wall S (broken window)
        (0x0007E918,  128.0,  127.3, pz,         0.0, 0.0, 4.7124),  # East Wall N (window)
        (0x0007E913,  128.0, -128.7, pz,         0.0, 0.0, 4.7124),  # East Wall S
        (0x0007E622,    0.0,  128.0, pz + 160.0, 0.0, 0.0, 4.7124),  # Front Double Doorway (+Y)
        (0x0007E621,    0.0, -128.0, pz + 160.0, 0.0, 0.0, 1.5708),  # Rear Closed Gable (-Y)
        (0x000860AE,  160.0,  256.0, pz +  88.0, 0.0, 0.0, 3.1416),  # Open sliding door leaf
        (0x0006E212,    0.0,  128.0, pz + 352.0, 0.0, 0.0, 4.7124),  # Ridge beam N
        (0x0006E212,    0.0, -128.0, pz + 352.0, 0.0, 0.0, 4.7124),  # Ridge beam S
        (0x0008A539, -256.0,  128.0, pz + 256.0, 0.0, 0.0, 1.5708),  # Roof NW
        (0x0008A53A,  256.0,  128.0, pz + 256.0, 0.0, 0.0, 4.7124),  # Roof NE
        (0x0006DD72, -256.0, -128.0, pz + 256.0, 0.0, 0.0, 1.5708),  # Roof SW
        (0x0008A53B,  256.0, -128.0, pz + 256.0, 0.0, 0.0, 4.7124),  # Roof SE
        (0x0006DD5F, -256.0,  128.0, pz + 256.0, 0.0, 0.0, 1.5708),  # Roof edging NW
        (0x0006DD5F,  256.0,  128.0, pz + 256.0, 0.0, 0.0, 4.7124),  # Roof edging NE
        (0x0006DD5F, -256.0, -128.0, pz + 256.0, 0.0, 0.0, 1.5708),  # Roof edging SW
        (0x0006DD5F,  256.0, -128.0, pz + 256.0, 0.0, 0.0, 4.7124),  # Roof edging SE
        # Interior Furnishings, Workbenches, Safes, Desk & Warm Lighting
        (STAT_DESK_SUPPORT,  -150.0, -170.0, pz, 0.0, 0.0, 0.0),     # Foreman's Desk in SW office corner
        (safe_fid,           -150.0,  -85.0, pz, 0.0, 0.0, 0.0, safe_lock, safe_key),
        (STAT_METAL_SHELF,     40.0, -195.0, pz, 0.0, 0.0, 0.0),
        (STAT_PALLET,           0.0,  100.0, pz, 0.0, 0.0, 0.3),
        (STAT_PALLET,         384.0,  140.0, pz, 0.0, 0.0, 0.2),
        (STAT_BARREL_GS01,    395.0, -150.0, pz, 0.0, 0.0, 0.9),
        (CONT_TOOLBOX_LOOT,  -185.0,   20.0, pz, 0.0, 0.0, 1.57),
        (CONT_CABINET_GARAGE, 212.0,   95.0, pz, 0.0, 0.0, 1.5708),
        (STAT_OIL_LAMP,      -148.0, -116.0, pz + 56.5, 0.0, 0.0, 0.0),
        (LIGH_FIRE_FLICKER,  -148.0, -116.0, pz + 76.0, 0.0, 0.0, 0.0),
        (LIGH_FIRE_NONSPEC,     0.0,    0.0, pz + 160.0, 0.0, 0.0, 0.0),
    ]
    if term_fid is not None:
        # Must sit <= 40u from STAT_DESK_SUPPORT at |tz - dz| <= 2.0 (QA 4.2)
        pieces.append((term_fid, -142.0, -170.0, pz, 0.0, 0.0, 1.5708))
    if book_fid is not None:
        # Tabletop BOOK rests at dz + 56.5 (QA 4.2)
        pieces.append((book_fid, -154.0, -214.0, pz + 56.5, 0.0, 0.0, 0.35))

    if variant == "rail_depot":
        pieces.extend([
            (STAT_RR_TRACK_01,     880.0,    0.0,  0.0, 0.0, 0.0, 0.0),
            (STAT_BOXCAR_01,       880.0,    0.0, 30.0, 0.0, 0.0, 0.0),
            (STAT_FOUNDATION_PIER,-430.0,    0.0, -1.0, 0.0, 0.0, 0.0),
            (STAT_CRATE_RED,      -430.0,    0.0,  0.0, 0.0, 0.0, 0.0),
            (FURN_WORKBENCH_WEAP,  165.0, -120.0, pz,   0.0, 0.0, 4.71),
        ])
    elif variant == "cannery":
        pieces.extend([
            (SIGN_OPEN,              0.0,  264.0, pz + 190.0, 0.0, 0.0, 3.1416),
            (STAT_BARREL_GS01,    -185.0,  125.0, pz,         0.0, 0.0, 0.8),
            (STAT_FOUNDATION_PIER,-430.0,   40.0, -1.0,       0.0, 0.0, 0.0),
            (STAT_CRATE_BLUE,     -430.0,   40.0, 0.0,        0.0, 0.0, 0.0),
            (FURN_WORKBENCH_CHEM,  165.0, -120.0, pz,         0.0, 0.0, 4.71),
        ])
    elif variant == "substation":
        pieces.extend([
            (STAT_FOUNDATION_PIER, 690.0,  180.0, -1.0, 0.0, 0.0, 0.0),
            (STAT_FOUNDATION_PIER, 690.0, -180.0, -1.0, 0.0, 0.0, 0.0),
            (STAT_GEN_TURBINE,     690.0,  180.0,  0.0, 0.0, 0.0, 0.0),
            (STAT_GEN_TURBINE,     690.0, -180.0,  0.0, 0.0, 0.0, 3.1416),
            (STAT_BARREL_GS02,    -190.0,  140.0, pz,   0.0, 0.0, 1.2),
            (FURN_WORKBENCH_ARMO,  165.0, -125.0, pz,   0.0, 0.0, 4.71),
        ])
    else:  # standard industrial warehouse
        pieces.extend([
            (FURN_WORKBENCH_WEAP,  165.0, -120.0, pz,   0.0, 0.0, 4.71),
            (STAT_FOUNDATION_PIER,-430.0,  -20.0, -1.0, 0.0, 0.0, 0.0),
            (STAT_CRATE_GREEN,    -430.0,  -20.0, 0.0,  0.0, 0.0, 0.0),
            (CONT_DUFFLE_BONES,   -170.0,  120.0, pz,   0.0, 0.0, 2.1),
        ])
    return pieces


def _open_brick_store_pieces(
    shop_kind: str,
    safe_fid: int,
    safe_lock: int,
    safe_key: int,
    term_fid: int | None,
    book_fid: int | None = None,
) -> list[tuple[Any, ...]]:
    """
    Seamless 4-walled, roofed brick Pre-War storefront shifted symmetrically around (0, 0)
    so the footprint spans X in [-512..+512], Y in [-273..+367], open doorway facing South (-Y),
    resting on solid -224u foundation piers + a +14u entry step pad at (128, -400).
    """
    pz = 28.0
    dx_s = -256.0  # center original [-256.8..+767.9] -> [-512.8..+511.9]
    pieces: list[tuple[Any, ...]] = [
        # Deep concrete/timber piers under every floor tile + South entry step pad
        (STAT_FOUNDATION_PIER, -384.0, -145.0, pz - 1.0, 0.0, 0.0, 0.0),
        (STAT_FOUNDATION_PIER, -128.0, -145.0, pz - 1.0, 0.0, 0.0, 0.0),
        (STAT_FOUNDATION_PIER,  128.0, -145.0, pz - 1.0, 0.0, 0.0, 0.0),
        (STAT_FOUNDATION_PIER,  384.0, -145.0, pz - 1.0, 0.0, 0.0, 0.0),
        (STAT_FOUNDATION_PIER, -384.0,  111.0, pz - 1.0, 0.0, 0.0, 0.0),
        (STAT_FOUNDATION_PIER, -128.0,  111.0, pz - 1.0, 0.0, 0.0, 0.0),
        (STAT_FOUNDATION_PIER,  128.0,  111.0, pz - 1.0, 0.0, 0.0, 0.0),
        (STAT_FOUNDATION_PIER,  384.0,  111.0, pz - 1.0, 0.0, 0.0, 0.0),
        (STAT_FOUNDATION_PIER, -384.0,  280.0, pz - 1.0, 0.0, 0.0, 0.0),
        (STAT_FOUNDATION_PIER, -128.0,  280.0, pz - 1.0, 0.0, 0.0, 0.0),
        (STAT_FOUNDATION_PIER,  127.9, -395.0, 14.0,     0.0, 0.0, 0.0),  # South step apron
        # Ground-floor 4-walled Brick Commercial Kit + Doors + Windows
        (0x00142810, dx_s - 256.8, -273.1, pz - 18.6, 0.0, 0.0, 0.00),
        (0x00083878, dx_s - 128.1, -273.1, pz - 18.6, 0.0, 0.0, 0.00),
        (0x00083878, dx_s + 127.9, -273.1, pz - 18.6, 0.0, 0.0, 0.00),
        (0x0008465D, dx_s + 383.9, -273.1, pz - 18.6, 0.0, 0.0, 0.00),  # Open South Entry Doorway
        (0x00083878, dx_s + 639.9, -273.1, pz - 18.6, 0.0, 0.0, 0.00),
        (0x001C7003, dx_s + 767.9, -273.1, pz - 18.6, 0.0, 0.0, 4.71),
        (0x00083878, dx_s + 767.9, -145.1, pz - 18.6, 0.0, 0.0, 4.71),
        (0x0008387C, dx_s + 767.9,  110.9, pz -  2.6, 0.0, 0.0, 4.71),
        (0x00142810, dx_s + 767.9,  238.9, pz -  2.6, 0.0, 0.0, 3.14),
        (0x0008382B, dx_s + 639.9,  238.9, pz -  2.6, 0.0, 0.0, 3.14),
        (0x0008382B, dx_s + 383.9,  238.9, pz -  2.6, 0.0, 0.0, 3.14),
        (0x00142810, dx_s + 255.2,  366.9, pz -  2.6, 0.0, 0.0, 3.14),
        (0x0008382B, dx_s + 127.2,  366.9, pz -  2.6, 0.0, 0.0, 3.14),
        (0x0008382B, dx_s - 128.8,  366.9, pz -  2.6, 0.0, 0.0, 3.14),
        (0x00142810, dx_s - 256.8,  366.9, pz -  2.6, 0.0, 0.0, 1.57),
        (0x0008382B, dx_s - 256.8,  110.9, pz -  2.6, 0.0, 0.0, 1.57),
        (0x0008382B, dx_s - 256.8, -145.1, pz -  2.6, 0.0, 0.0, 1.57),
        # Concrete Floors
        (0x00057D37, dx_s - 128.1, -145.1, pz -  2.6, 0.0, 0.0, 4.71),
        (0x00057D37, dx_s + 127.9, -145.1, pz -  2.6, 0.0, 0.0, 4.71),
        (0x00057D37, dx_s + 383.9, -145.1, pz -  2.6, 0.0, 0.0, 4.71),
        (0x00057D37, dx_s + 639.9, -145.1, pz -  2.6, 0.0, 0.0, 4.71),
        (0x00057D37, dx_s - 128.1,  110.9, pz -  2.6, 0.0, 0.0, 4.71),
        (0x00057D37, dx_s + 127.9,  110.9, pz -  2.6, 0.0, 0.0, 4.71),
        (0x00057D37, dx_s + 383.9,  110.9, pz -  2.6, 0.0, 0.0, 4.71),
        (0x00057D37, dx_s + 639.9,  110.9, pz -  2.6, 0.0, 0.0, 4.71),
        (0x00057D39, dx_s - 128.1,  366.9, pz -  2.6, 0.0, 0.0, 4.71),
        (0x00057D39, dx_s + 127.9,  366.9, pz -  2.6, 0.0, 0.0, 4.71),
        # Upper Parapet + Ceiling Slabs
        (0x00142810, dx_s - 256.8, -273.1, pz + 237.4, 0.0, 0.0, 0.00),
        (0x0008387C, dx_s - 128.8, -273.1, pz + 237.4, 0.0, 0.0, 0.00),
        (0x000E1D33, dx_s + 127.2, -273.1, pz + 237.4, 0.0, 0.0, 6.28),
        (0x0005507B, dx_s + 367.9, -273.1, pz + 237.4, 0.0, 0.0, 6.28),
        (0x001428CB, dx_s + 607.9, -274.2, pz + 237.4, 0.0, 0.0, 6.28),
        (0x00087206, dx_s + 767.9, -273.1, pz + 237.4, 0.0, 0.0, 0.00),
        (0x000872A2, dx_s + 767.9, -145.1, pz + 253.4, 0.0, 0.0, 4.71),
        (0x00087203, dx_s + 767.9,  238.9, pz + 253.4, 0.0, 0.0, 4.71),
        (0x0008382B, dx_s + 383.9,  238.9, pz + 253.4, 0.0, 0.0, 3.14),
        (0x00142810, dx_s + 255.2,  366.9, pz + 253.4, 0.0, 0.0, 3.14),
        (0x0008382B, dx_s + 127.2,  366.9, pz + 253.4, 0.0, 0.0, 3.14),
        (0x0008382B, dx_s - 128.8,  366.9, pz + 253.4, 0.0, 0.0, 3.14),
        (0x00142810, dx_s - 256.8,  366.9, pz + 253.4, 0.0, 0.0, 1.57),
        (0x0008382B, dx_s - 256.8,  238.9, pz + 253.4, 0.0, 0.0, 1.57),
        (0x000E1D33, dx_s - 256.8,  -17.1, pz + 253.4, 0.0, 0.0, 1.57),
        (0x0008722F, dx_s - 256.8, -145.1, pz + 253.4, 0.0, 0.0, 1.57),
        (0x0007BA8C, dx_s -  62.0,  -89.1, pz + 229.2, 0.0, 0.0, 4.71),
        (0x0007BA8C, dx_s + 575.9,   46.9, pz + 253.4, 0.0, 0.0, 1.57),
        (0x00092ABA, dx_s - 144.1,  190.9, pz + 253.4, 0.0, 0.0, 4.71),
        (0x00092ABB, dx_s + 664.0, -185.2, pz + 253.5, 0.0, 0.0, 1.57),
        # Interior Store Layout (counter, registers, safe, desk, clutter, lighting)
        (STAT_CHECKOUT_COUNTER, dx_s + 704.6, 108.7, pz - 2.8, 0.0, 0.0, 1.58),
        (CONT_CASH_REGISTER,    dx_s + 735.6, 119.9, pz + 75.2, 0.0, 0.0, 2.81),
        (CONT_CASH_REGISTER,    dx_s + 742.0,  86.0, pz + 75.2, 0.0, 0.0, 2.81),
        (STAT_GROCERY_AISLE,    dx_s + 344.3,  -4.1, pz - 2.6, 0.0, 0.0, 1.57),
        (STAT_CLUTTER_SHELF_B,  dx_s + 344.3,  -4.1, pz + 12.0, 0.0, 0.0, 1.57),
        (STAT_GROCERY_WALL,     dx_s - 185.0, 160.0, pz - 2.6, 0.0, 0.0, 0.00),
        (STAT_CLUTTER_SHELF_A,  dx_s - 185.0, 160.0, pz + 12.0, 0.0, 0.0, 0.00),
        (STAT_DESK_SUPPORT,     dx_s -  80.0, 290.0, pz - 2.6, 0.0, 0.0, 0.00),
        (safe_fid,              dx_s +  60.0, 295.0, pz - 2.6, 0.0, 0.0, 0.00, safe_lock, safe_key),
        (STAT_SKULL,            dx_s + 695.0,  20.0, pz - 2.6, 0.0, 0.0, 1.2),
        (STAT_OIL_LAMP,         dx_s + 662.0, 110.0, pz + 75.2, 0.0, 0.0, 5.46),
        (LIGH_FIRE_FLICKER,     dx_s + 662.0, 110.0, pz + 95.0, 0.0, 0.0, 3.89),
        (LIGH_FIRE_NONSPEC,     dx_s + 520.0,  40.0, pz + 145.0, 0.0, 0.0, 0.00),
    ]
    if term_fid is not None:
        pieces.append((term_fid, dx_s - 84.0, 290.0, pz - 2.6, 0.0, 0.0, 4.7124))
    if book_fid is not None:
        pieces.append((book_fid, dx_s - 76.0, 246.0, pz + 53.9, 0.0, 0.0, 0.4))

    if shop_kind == "pharmacy":
        pieces.extend([
            (SIGN_PHARMACY,        dx_s + 383.9, -295.0, pz + 210.0, 0.0, 0.0, 0.00),
            (FURN_WORKBENCH_CHEM,  dx_s + 140.0,  270.0, pz - 2.6,   0.0, 0.0, 3.14),
            (STAT_GROCERY_AISLE,   dx_s +   0.0,    0.0, pz - 2.6,   0.0, 0.0, 0.00),
            (CONT_ICE_MACHINE,     dx_s + 120.0,  310.0, pz - 2.6,   0.0, 0.0, 3.14),
        ])
    elif shop_kind == "hardware":
        pieces.extend([
            (SIGN_HARDWARE,        dx_s + 383.9, -295.0, pz + 235.0, 0.0, 0.0, 0.00),
            (SIGN_HW_TOOLS,        dx_s + 127.9, -295.0, pz + 235.0, 0.0, 0.0, 0.00),
            (FURN_WORKBENCH_WEAP,  dx_s + 150.0,  265.0, pz - 2.6,   0.0, 0.0, 3.14),
            (CONT_TOOLBOX_LOOT,    dx_s +  20.0,  200.0, pz - 2.6,   0.0, 0.0, 0.50),
            (STAT_METAL_SHELF,     dx_s +   0.0,    0.0, pz - 2.6,   0.0, 0.0, 1.57),
        ])
    elif shop_kind == "garage":
        pieces.extend([
            (SIGN_GARAGE,          dx_s + 383.9, -295.0, pz + 235.0, 0.0, 0.0, 0.00),
            (FURN_WORKBENCH_ARMO,  dx_s + 155.0,  270.0, pz - 2.6,   0.0, 0.0, 3.14),
            (FURN_WORKBENCH_WEAP,  dx_s - 160.0,  -95.0, pz - 2.6,   0.0, 0.0, 1.57),
            (CONT_CABINET_GARAGE,  dx_s + 540.0,  198.0, pz - 2.6,   0.0, 0.0, 0.00),
        ])
    elif shop_kind == "liquor":
        pieces.extend([
            (SIGN_LIQUORS,         dx_s + 383.9, -295.0, pz + 235.0, 0.0, 0.0, 0.00),
            (CONT_ICE_MACHINE,     dx_s + 120.0,  310.0, pz - 2.6,   0.0, 0.0, 3.14),
            (STAT_NUKA_BOTTLE,     dx_s + 695.0,   92.0, pz + 75.5,  0.0, 0.0, 0.80),
            (STAT_NUKA_BOTTLE,     dx_s + 708.0,   82.0, pz + 75.5,  0.0, 0.0, 1.60),
            (STAT_MAG_RACK,        dx_s + 627.1,   83.5, pz - 2.6,   0.0, 0.0, 0.00),
        ])
    else:  # "bazaar" general supply store
        pieces.extend([
            (SIGN_GIFTSHOP,        dx_s + 383.9, -295.0, pz + 235.0, 0.0, 0.0, 0.00),
            (CONT_ICE_MACHINE,     dx_s + 120.0,  310.0, pz - 2.6,   0.0, 0.0, 3.14),
            (STAT_MAG_RACK,        dx_s + 627.1,   83.5, pz - 2.6,   0.0, 0.0, 0.00),
            (FURN_PATIO_CHAIR,     dx_s + 550.0,  180.0, pz - 2.6,   0.0, 0.0, 2.20),
        ])
    return pieces


def _ext_instanced_facade_pieces(
    ext_kind: str, sign_fid: int | None
) -> list[tuple[Any, ...]]:
    """Builds the exterior architectural shell around each of the 6 XTEL doors."""
    if ext_kind == "cellar":
        return [
            (STAT_FOUNDATION_PIER,   0.0,    0.0,   0.0, 0.0, 0.0, 0.0),
            (0x0021C948,          -140.0,  120.0,  -1.8, 0.0, 0.0, 0.4),
            (STAT_PALLET,         -190.0, -110.0,   0.0, 0.0, 0.0, 0.4),
            (STAT_FIRE_BARREL,     190.0, -140.0,   0.0, 0.0, 0.0, 0.0),
            (LIGH_FIRE_FLICKER,    190.0, -140.0,  98.0, 0.0, 0.0, 0.0),
        ]
    if ext_kind == "bunker":
        return [
            (STAT_FOUNDATION_PIER,    0.0,   0.0, 0.5, 0.0, 0.0, 0.0),
            (STAT_FOUNDATION_PIER,   64.0, 388.0, 0.5, 0.0, 0.0, 0.0),
            (STAT_BUN_FRAME,          0.0,   0.0, 1.5, 0.0, 0.0, 1.5708),
            (STAT_BUN_WALL_DOOR,     64.0, 132.0, 1.5, 0.0, 0.0, 3.1416),
            (STAT_BUN_WALL,          64.0, 280.0, 1.5, 0.0, 0.0, 3.1416),
            (STAT_BUN_CORNER,      -320.0, 132.0, 1.5, 0.0, 0.0, 4.7124),
            (STAT_BUN_CORNER,       448.0, 132.0, 1.5, 0.0, 0.0, 3.1416),
            (STAT_BUN_WALL,        -320.0, 388.0, 1.5, 0.0, 0.0, 4.7124),
            (STAT_BUN_WALL,         448.0, 388.0, 1.5, 0.0, 0.0, 1.5708),
            (STAT_BUN_CORNER,      -320.0, 644.0, 1.5, 0.0, 0.0, 0.0),
            (STAT_BUN_CORNER,       448.0, 644.0, 1.5, 0.0, 0.0, 1.5708),
            (STAT_BUN_WALL,          64.0, 644.0, 1.5, 0.0, 0.0, 0.0),
            (STAT_BUN_WALL,        -192.0, 644.0, 1.5, 0.0, 0.0, 0.0),
            (STAT_BUN_WALL,         320.0, 644.0, 1.5, 0.0, 0.0, 0.0),
            (STAT_BUN_ROOF,          64.0, 260.0, 1.5, 0.0, 0.0, 0.0),
            (STAT_BUN_ROOF,        -192.0, 260.0, 1.5, 0.0, 0.0, 0.0),
            (STAT_BUN_ROOF,         320.0, 260.0, 1.5, 0.0, 0.0, 0.0),
            (STAT_BUN_ROOF,          64.0, 516.0, 1.5, 0.0, 0.0, 0.0),
            (STAT_BUN_ROOF,        -192.0, 516.0, 1.5, 0.0, 0.0, 0.0),
            (STAT_BUN_ROOF,         320.0, 516.0, 1.5, 0.0, 0.0, 0.0),
            (STAT_FIRE_BARREL,     -220.0, -140.0, 0.0, 0.0, 0.0, 0.0),
            (LIGH_FIRE_FLICKER,    -220.0, -140.0, 98.0, 0.0, 0.0, 0.0),
        ]
    if ext_kind == "bank":
        out = [
            (STAT_FOUNDATION_PIER,   0.0, -190.0, 14.0, 0.0, 0.0, 0.0),
            (0x0001A117,            77.4,   66.0,  0.0, 0.0, 0.0, 0.0),  # BldgBrick4Story6x2FreeComEntA
            (STAT_FIRE_BARREL,    -260.0, -220.0,  0.0, 0.0, 0.0, 0.0),
            (LIGH_FIRE_FLICKER,   -260.0, -220.0, 98.0, 0.0, 0.0, 0.0),
        ]
        if sign_fid is not None:
            out.append((sign_fid, 0.0, -40.0, 260.0, 0.0, 0.0, 0.0))
        return out
    # "pharm" | "freight" | "sunset" -> Sealed exterior brick or garage building behind load door
    pz = 28.0
    if ext_kind == "pharm":
        pieces_p: list[tuple[Any, ...]] = [
            (STAT_FOUNDATION_PIER,   0.0,    0.0, pz - 1.0, 0.0, 0.0, 0.0),
            (STAT_FOUNDATION_PIER,   0.0,  196.0, pz - 1.0, 0.0, 0.0, 0.0),
            (STAT_FOUNDATION_PIER, -60.0, -140.0, 14.0,     0.0, 0.0, 0.0),
            (0x0008465D,             0.0,    0.0, pz - 16.0, 0.0, 0.0, 0.0),  # BldgShellComDoor01
            (0x0000466D,             0.0,  196.0, pz - 16.0, 0.0, 0.0, 0.0),  # BldgMetal2Story1x1ComA
            (STAT_FIRE_BARREL,    -200.0, -180.0, 0.0,       0.0, 0.0, 0.0),
            (LIGH_FIRE_FLICKER,   -200.0, -180.0, 98.0,      0.0, 0.0, 0.0),
        ]
        if sign_fid is not None:
            pieces_p.append((sign_fid, 0.0, -28.0, pz + 200.0, 0.0, 0.0, 0.0))
        return pieces_p
    # "freight" / "sunset" exterior large warehouse block
    pieces_w: list[tuple[Any, ...]] = [
        (STAT_FOUNDATION_PIER, -128.0,    0.0, pz - 1.0, 0.0, 0.0, 0.0),
        (STAT_FOUNDATION_PIER,  128.0,    0.0, pz - 1.0, 0.0, 0.0, 0.0),
        (STAT_FOUNDATION_PIER, -128.0,  256.0, pz - 1.0, 0.0, 0.0, 0.0),
        (STAT_FOUNDATION_PIER,  128.0,  256.0, pz - 1.0, 0.0, 0.0, 0.0),
        (STAT_FOUNDATION_PIER,   68.0, -140.0, 14.0,     0.0, 0.0, 0.0),
        (0x0008382B,           -128.0,    0.0, pz - 16.0, 0.0, 0.0, 0.0),  # BldgShellBrickWall01
        (0x0008465D,            128.0,    0.0, pz - 16.0, 0.0, 0.0, 0.0),  # BldgShellComDoor01
        (0x00004B3B,              0.0,  176.0, pz - 16.0, 0.0, 0.0, 0.0),  # BldgBrickLgWht2Story2x2ComGarageA
        (STAT_FOUNDATION_PIER, -410.0,  160.0, -1.0,     0.0, 0.0, 0.0),
        (STAT_CRATE_RED,       -410.0,  160.0, 0.0,      0.0, 0.0, 0.0),
        (STAT_FIRE_BARREL,      220.0, -130.0, 0.0,      0.0, 0.0, 0.0),
        (LIGH_FIRE_FLICKER,     220.0, -130.0, 98.0,     0.0, 0.0, 0.0),
    ]
    if sign_fid is not None:
        pieces_w.append((sign_fid, 0.0, -28.0, pz + 205.0, 0.0, 0.0, 0.0))
    return pieces_w


def _collect_protected_points() -> tuple[list[tuple[float, float]], list[tuple[float, float]]]:
    """Returns (protected_hub_xy, existing_civil_horizon_xy) for build-time collision checks."""
    from v13_biomes_and_horizon import generate_phase3_horizon_infrastructure
    from v13_civil_engineering import generate_phase2_civil_engineering

    p2_pieces = generate_phase2_civil_engineering()[0]
    p3_pieces = generate_phase3_horizon_infrastructure(phase2_pieces=p2_pieces)[0]
    p23_xy = [(p.wx, p.wy) for p in p2_pieces] + [(p.wx, p.wy) for p in p3_pieces]

    protected_hubs: list[tuple[float, float]] = [
        (-7000.0, 33000.0), (-6400.0, 32940.0), (-18000.0, 33500.0), (6500.0, 23500.0),
        (7500.0, 5500.0), (5950.0, 3650.0), (9150.0, 3650.0), (8980.0, 5750.0), (5750.0, 5850.0), (7550.0, 7450.0),
        (-3500.0, -13500.0), (-3500.0, -11400.0), (-5400.0, -11800.0),
        (-5400.0, -15450.0), (-3500.0, -15750.0), (-1650.0, -13000.0), (-1650.0, -14500.0),
        (2800.0, -13500.0), (21500.0, 18500.0),
        (-24500.0, -7500.0), (-5600.0, -32200.0), (-19500.0, -31500.0), (33500.0, 13500.0),
        (28000.0, -8000.0), (33500.0, -7000.0), (25500.0, -11500.0), (29000.0, -2000.0),
        (31500.0, -31500.0), (31500.0, -33520.0), (20500.0, 5000.0), (5500.0, -4800.0),
        (-31500.0, 16500.0), (-20000.0, 19500.0), (10500.0, -15500.0), (20000.0, -33500.0),
        (28500.0, 4680.0), (-11430.0, -23420.0), (-24420.0, 10580.0), (-11620.0, -5420.0),
        (-30720.0, 2500.0),
    ]
    return protected_hubs, p23_xy


def _refine_building_xy(
    wx0: float,
    wy0: float,
    protected_hubs: list[tuple[float, float]],
    p23_xy: list[tuple[float, float]],
    claimed_xy: list[tuple[float, float]],
) -> tuple[float, float, float]:
    """Finds the flattest collision-free (wx, wy, gz_snap) within +-600u of (wx0, wy0)."""
    nx0, nx1, ny0, ny1 = NECROPOLIS_BASIN_BOUNDS
    bx0, bx1, by0, by1 = BONEYARD_BASIN_BOUNDS
    best: tuple[float, float, float, float] | None = None
    for dx in (0.0, -300.0, 300.0, -600.0, 600.0):
        for dy in (0.0, -300.0, 300.0, -600.0, 600.0):
            tx, ty = wx0 + dx, wy0 + dy
            if not (-36000.0 <= tx <= 36000.0 and -36000.0 <= ty <= 36000.0):
                continue
            if tx < coastline_x(ty) + 1400.0:
                continue
            if arroyo_proximity(tx, ty) > 0.08:
                continue
            if (nx0 - 700.0) <= tx <= (nx1 + 700.0) and (ny0 - 700.0) <= ty <= (ny1 + 700.0):
                continue
            if (bx0 - 700.0) <= tx <= (bx1 + 700.0) and (by0 - 700.0) <= ty <= (by1 + 700.0):
                continue
            if any(math.hypot(tx - hx, ty - hy) < 4750.0 for hx, hy in protected_hubs):
                continue
            if any(math.hypot(tx - px, ty - py) < rf + 1400.0 for px, py, _, rf, _ in LOCATION_PLATEAUS):
                continue
            if any(math.hypot(tx - cx, ty - cy) < 1550.0 for cx, cy in p23_xy):
                continue
            if any(math.hypot(tx - ux, ty - uy) < 2400.0 for ux, uy in claimed_xy):
                continue
            zs = [global_california_height(tx + ox, ty + oy) for ox in (-350.0, 0.0, 350.0) for oy in (-350.0, 0.0, 350.0)]
            if min(zs) < 24.0:
                continue
            slope = max(zs) - min(zs)
            score = slope + 0.02 * math.hypot(dx, dy)
            if best is None or score < best[0]:
                gz = round(global_california_height(tx, ty) / 8.0) * 8.0
                best = (score, tx, ty, gz)
    assert best is not None, f"No clean site near ({wx0}, {wy0})"
    claimed_xy.append((best[1], best[2]))
    return best[1], best[2], best[3]


# ---------------------------------------------------------------------------
# Master Generator: Phase 4 Exterior Refs, Enemy Spawns & Cloned Interiors
# ---------------------------------------------------------------------------
def generate_phase4_exploration_pois() -> tuple[
    list[Phase4Ref],
    list[InteriorDoorTarget],
    list[tuple[float, float, float]],
]:
    """
    Returns (all_exterior_phase4_refs, instanced_interiors, exclusion_zones_xyr).
    """
    protected_hubs, p23_xy = _collect_protected_points()
    claimed_sites: list[tuple[float, float]] = []
    ext_refs: list[Phase4Ref] = []
    excl_zones: list[tuple[float, float, float]] = []

    next_temp_fid = PHASE4_TEMP_EXT_BASE
    next_pers_fid = PHASE4_PERS_EXT_BASE
    next_achr_fid = PHASE4_ACHR_EXT_BASE
    placed_achr_xy: list[tuple[float, float]] = []

    def spawn_ext_defenders(cx: float, cy: float, rz: float, offsets_and_npcs: list[tuple[float, float, int, float]]) -> None:
        nonlocal next_achr_fid
        for lx, ly, npc_fid, facing_rel in offsets_and_npcs:
            wx, wy, _ = _rotate_local_to_world(cx, cy, 0.0, rz, lx, ly, 0.0)
            assert math.hypot(wx - cx, wy - cy) <= 900.0
            assert all(math.hypot(wx - ax, wy - ay) >= 95.0 for ax, ay in placed_achr_xy), (
                f"Overlapping Phase 4 ACHR at ({wx:.0f},{wy:.0f})"
            )
            gz_s = round(global_california_height(wx, wy) / 8.0) * 8.0
            ext_refs.append(
                Phase4Ref(
                    fid=next_achr_fid,
                    base_fid=npc_fid,
                    wx=wx,
                    wy=wy,
                    wz=gz_s + 6.0,
                    rx=0.0,
                    ry=0.0,
                    rz=(rz + facing_rel) % (2.0 * math.pi),
                    is_persistent=True,
                    is_achr=True,
                    category="enemy",
                )
            )
            placed_achr_xy.append((wx, wy))
            next_achr_fid += 1

    # ------------------------------------------------------------------
    # A. 17 Seamless Open-World Explorable Buildings Across All 6 Regions
    # ------------------------------------------------------------------
    # (target_x, target_y, rz, builder_kind, variant, safe_fid, safe_lock, safe_key, term_fid, book_fid, defenders)
    open_building_specs: list[tuple[Any, ...]] = [
        # --- SIERRA_ALPINE ---
        (
            -23000.0, 30000.0, 0.0, "wrhs", "substation",
            0x0111006E, 75, 0x01110005, 0x01110045, None,
            [(0.0, 560.0, 0x01110089, 0.0), (-240.0, 580.0, 0x01110088, 0.2), (240.0, 580.0, 0x01110080, 6.0)],
        ),
        (
            5000.0, 29000.0, 4.7124, "wrhs", "rail_depot",
            0x0111006A, 50, 0x01110001, 0x01110040, None,
            [(-140.0, 560.0, 0x01110080, 0.1), (180.0, 600.0, 0x01110080, 5.9)],
        ),
        (
            2000.0, 20000.0, 0.0, "brick", "pharmacy",
            0x0111006C, 50, 0x01110003, None, 0x01110022,
            [(0.0, -560.0, 0x01110084, 3.14), (240.0, -580.0, 0x01110084, 2.9)],
        ),
        # --- MOJAVE_MESAS ---
        (
            12000.0, 14000.0, 1.5708, "wrhs", "rail_depot",
            0x0111006A, 50, 0x01110001, None, 0x01110030,
            [(0.0, 560.0, 0x01110087, 0.0), (-220.0, 620.0, 0x01110080, 0.3)],
        ),
        (
            19000.0, 10000.0, 3.1416, "wrhs", "warehouse",
            0x01110072, 25, 0, None, None,
            [(-120.0, 560.0, 0x01110087, 0.0), (160.0, 590.0, 0x01110087, 5.8)],
        ),
        # --- CENTRAL_VALLEY ---
        (
            -16000.0, 12000.0, 0.0, "wrhs", "warehouse",
            0x01110072, 50, 0, 0x01110042, None,
            [(-110.0, 560.0, 0x01110081, 0.0), (160.0, 580.0, 0x01110080, 5.9), (-260.0, 610.0, 0x01110080, 0.4)],
        ),
        (
            5000.0, 12000.0, 0.0, "brick", "hardware",
            0x01110070, 50, 0x01110007, 0x01110043, None,
            [(100.0, -560.0, 0x01110080, 3.14), (280.0, -590.0, 0x01110086, 2.8)],
        ),
        (
            -4000.0, -6000.0, 1.5708, "wrhs", "rail_depot",
            0x0111006A, 50, 0x01110001, 0x01110041, None,
            [(0.0, 560.0, 0x01110080, 0.0), (220.0, 600.0, 0x01110086, 6.0)],
        ),
        (
            17000.0, -8000.0, 0.0, "brick", "garage",
            0x01110074, 25, 0, None, 0x01110032,
            [(120.0, -560.0, 0x01110080, 3.14), (-140.0, -590.0, 0x01110086, 3.4)],
        ),
        (
            -11000.0, -14000.0, 0.0, "brick", "liquor",
            0x01110075, 25, 0, None, 0x01110035,
            [(130.0, -560.0, 0x01110084, 3.14), (-110.0, -600.0, 0x01110085, 3.3)],
        ),
        # --- PACIFIC_COAST ---
        (
            -32000.0, 11000.0, 1.5708, "wrhs", "cannery",
            0x01110073, 25, 0, 0x01110046, 0x01110031,
            [(0.0, 560.0, 0x01110085, 0.0), (200.0, 580.0, 0x01110086, 5.9)],
        ),
        (
            -29000.0, -10000.0, 1.5708, "wrhs", "cannery",
            0x01110073, 50, 0, None, None,
            [(-100.0, 560.0, 0x01110080, 0.0), (170.0, 590.0, 0x01110080, 6.1)],
        ),
        # --- NECROPOLIS_SCORCHED ---
        (
            31000.0, -18000.0, 3.1416, "wrhs", "warehouse",
            0x01110072, 50, 0, None, None,
            [(-110.0, 560.0, 0x01110084, 0.0), (150.0, 590.0, 0x01110084, 5.9)],
        ),
        # --- BONEYARD_URBAN ---
        (
            6000.0, -32000.0, 0.0, "wrhs", "warehouse",
            0x01110072, 50, 0, None, 0x01110034,
            [(-110.0, 560.0, 0x01110080, 0.0), (160.0, 580.0, 0x01110080, 6.0)],
        ),
        (
            4000.0, -27000.0, 0.0, "brick", "bazaar",
            0x01110075, 25, 0, None, 0x01110028,
            [(110.0, -560.0, 0x01110084, 3.14), (-130.0, -590.0, 0x01110084, 3.3)],
        ),
        # --- GLOW_RADIATED ---
        (
            24000.0, -23000.0, 3.1416, "wrhs", "substation",
            0x0111006E, 75, 0x01110005, 0x01110044, None,
            [(0.0, 560.0, 0x01110089, 0.0), (-230.0, 580.0, 0x01110088, 0.1), (230.0, 580.0, 0x01110087, 6.0)],
        ),
        (
            33000.0, -21000.0, 3.1416, "brick", "hardware",
            0x01110070, 50, 0x01110007, None, None,
            [(120.0, -560.0, 0x01110087, 3.14), (-130.0, -590.0, 0x01110084, 3.3)],
        ),
    ]

    for (tx, ty, b_rz, b_kind, var_name, sfid, slck, skey, tfid, bfid, defs) in open_building_specs:
        wx, wy, gz = _refine_building_xy(tx, ty, protected_hubs, p23_xy, claimed_sites)
        if b_kind == "wrhs":
            pieces = _open_warehouse_pieces(var_name, sfid, slck, skey, tfid, bfid)
        else:
            pieces = _open_brick_store_pieces(var_name, sfid, slck, skey, tfid, bfid)
        next_temp_fid, b_refs = _place_group(next_temp_fid, wx, wy, gz, b_rz, 0.0, pieces, category="building")
        if var_name == "rail_depot":
            for idx_br, br in enumerate(b_refs):
                if br.base_fid in (STAT_RR_TRACK_01, STAT_BOXCAR_01):
                    ux_r = math.sin(br.rz)
                    uy_r = math.cos(br.rz)
                    zr0 = global_california_height(br.wx - 500.0 * ux_r, br.wy - 500.0 * uy_r)
                    zr1 = global_california_height(br.wx + 500.0 * ux_r, br.wy + 500.0 * uy_r)
                    zrc = global_california_height(br.wx, br.wy)
                    slp_r = max(-0.08, min(0.08, (zr1 - zr0) / 1000.0))
                    rx_r, ry_r = _pitch_angles_along_heading(ux_r, uy_r, slp_r)
                    wz_trk = max(zr0, zr1, zrc) + 16.0
                    new_wz = wz_trk if br.base_fid == STAT_RR_TRACK_01 else (wz_trk + 2.0)
                    b_refs[idx_br] = br._replace(wz=new_wz, rx=rx_r, ry=ry_r)
        ext_refs.extend(b_refs)
        spawn_ext_defenders(wx, wy, b_rz, defs)
        excl_zones.append((wx, wy, 1050.0))

    # ------------------------------------------------------------------
    # B. 6 Short Instanced Interiors (CELL 0x01120000..0x01120500)
    # ------------------------------------------------------------------
    instanced_specs: list[tuple[Any, ...]] = [
        # (target_x, target_y, rz, cell_key, edid, full_es, full_en, lctn_edid,
        #  navm_map, orig_door_rfid, int_door_pos, int_arrive_pos, ext_door_off, ext_arr_off,
        #  ext_kind, ext_sign, map_icon, strip_refs, strip_bases, defenders)
        (
            -19000.0, 27000.0, 0.0, "jahani",
            "V13POIWhitneyStormCellar",
            "Sótano de Tormenta de Whitney", "Whitney Storm Cellar",
            "V13LctnWhitneyCellar",
            {0x000A3743: 0x011200FF}, 0x000A3701,
            (-207.17, 249.75, -1.64, 0.30, 0.0, 0.0), (-145.0, 180.0, -5.0, 3.1416),
            (0.0, 0.0, 0.0, 0.0), (140.0, -10.0, 12.0, 1.5708),
            "cellar", None, 0x0003,
            {0x000A3701, 0x000A413B}, {0x00143AD1},
            [(220.0, -240.0, 0x01110085, 0.0), (-240.0, -260.0, 0x01110085, 0.3)],
        ),
        (
            29000.0, 11000.0, 0.0, "barney",
            "V13POIMojaveSurvivalBunker",
            "Refugio Subterráneo del Mojave", "Mojave Underground Bunker",
            "V13LctnMojaveBunker",
            {0x000CFB66: 0x011201FF}, 0x00123E25,
            (219.12, -343.20, 354.40, 0.0, 0.0, 6.1328), (192.0, -320.0, 128.0, 3.1416),
            (0.0, 0.0, 1.5, 0.0), (0.0, -240.0, 6.0, 3.1416),
            "bunker", None, 0x0011,
            {
                0x00123E25, 0x00124408, 0x00152A5D, 0x00183E29, 0x002301D0,
                0x000C3CFE, 0x000C3CF8, 0x00185CB6, 0x000D2C85, 0x0020638F,
                0x001580A0, 0x0015809F, 0x0015809E, 0x00158034, 0x002049FA,
                0x00158074, 0x00158073, 0x00206394, 0x000C8BED, 0x000C8BEC,
                0x000C8BEE, 0x000C8BEF,
            },
            {0x00061894, 0x00028A4B, 0x001914C2, 0x001914C9, 0x001914DB, 0x0001D549, 0x0001D1A6, 0x0001D184, 0x0010693F, 0x0010693C, 0x000E4610},
            [(220.0, -260.0, 0x01110087, 3.14), (-220.0, -280.0, 0x01110080, 3.0)],
        ),
        (
            25000.0, -18000.0, 0.0, "lexpharm",
            "V13POIBakersfieldRexall",
            "Farmacia Central «Bakersfield Rexall»", "Bakersfield Rexall Pharmacy",
            "V13LctnBakersfieldRexall",
            {0x001AD13A: 0x011202FF}, 0x001AD12E,
            (386.78, 257.20, -880.0, 0.0, 0.0, 1.5708), (275.0, 257.0, -880.0, 4.7124),
            (-60.0, -16.0, 28.0, 0.0), (-60.0, -200.0, 14.0, 3.1416),
            "pharm", SIGN_PHARMACY, 0x0013,
            {0x001AD12E}, set(),
            [(-220.0, -340.0, 0x01110084, 3.14), (210.0, -360.0, 0x01110084, 2.9)],
        ),
        (
            -27000.0, 29000.0, 0.0, "gnwrhs2",
            "V13POIPacificFreight",
            "Almacén Logístico «Pacific Freight Co.»", "Pacific Freight Co. Warehouse",
            "V13LctnPacificFreight",
            {0x000CB60F: 0x011203FF}, 0x00022912,
            (1024.0, -128.0, 0.0, 0.0, 0.0, 4.7124), (1145.0, -128.0, 4.0, 1.5708),
            (68.0, -16.0, 28.0, 0.0), (68.0, -200.0, 14.0, 3.1416),
            "freight", SIGN_HARDWARE, 0x0017,
            {0x00022912, 0x0018E96D, 0x0018E96C, 0x0018E96B, 0x0018E968, 0x0018E964, 0x000E1AE3, 0x000E1ADF, 0x000E1ADE, 0x0018E96E, 0x0018E96A, 0x0018E965, 0x000E1AF3, 0x000E1AF2},
            set(),
            [(-200.0, -280.0, 0x01110080, 3.14), (210.0, -300.0, 0x01110080, 3.0)],
        ),
        (
            16000.0, 17000.0, 0.0, "gnwrhs3",
            "V13POISunsetCaravanStorage",
            "Depósito Mayorista «Sunset Caravan Storage»", "Sunset Caravan Storage",
            "V13LctnSunsetStorage",
            {0x00022974: 0x011204FF}, 0x00022975,
            (1280.0, 64.0, 0.0, 0.0, 0.0, 4.7124), (1400.0, 64.0, 4.0, 1.5708),
            (68.0, -16.0, 28.0, 0.0), (68.0, -200.0, 14.0, 3.1416),
            "sunset", SIGN_GIFTSHOP, 0x0017,
            {0x00022975, 0x000E1AF0, 0x000E1AEC, 0x000E1AE8, 0x0018E970, 0x0018E972, 0x0018E976, 0x0018E978, 0x0018E979, 0x0018E971, 0x0018E977, 0x0018E97D},
            set(),
            [(-220.0, -280.0, 0x01110080, 3.14), (210.0, -300.0, 0x01110087, 3.0)],
        ),
        (
            -17000.0, -35800.0, 0.0, "fensbank",
            "V13POICaliforniaSavingsBank",
            "Banco «California Savings & Trust»", "California Savings & Trust Bank",
            "V13LctnCaliforniaBank",
            {0x000C8099: 0x011205FE, 0x001B4A40: 0x011205FF}, 0x001AFDBD,
            (2048.0, 896.0, -478.87, 0.0, 0.0, 0.7854), (1940.0, 790.0, -478.0, 3.9270),
            (0.0, -4.0, 28.0, 0.0), (0.0, -240.0, 14.0, 3.1416),
            "bank", SIGN_BANK, 0x0013,
            {0x001AFDBD, 0x001B4A1E, 0x000C821B, 0x002489C8, 0x001AFE22, 0x001AFE1F},
            set(),
            [(-210.0, -350.0, 0x01110084, 3.14), (210.0, -360.0, 0x01110084, 3.0)],
        ),
    ]

    instanced_targets: list[InteriorDoorTarget] = []
    for idx_i, spec in enumerate(instanced_specs):
        (
            tx, ty, b_rz, c_key, edid, full_es, full_en, l_edid,
            nv_map, orig_dr, i_dpos, i_apos, e_doff, e_aoff,
            e_kind, e_sign, m_icon, s_refs, s_bases, defs
        ) = spec
        wx, wy, gz = _refine_building_xy(tx, ty, protected_hubs, p23_xy, claimed_sites)

        # Build exterior facade pieces
        f_pieces = _ext_instanced_facade_pieces(e_kind, e_sign)
        next_temp_fid, f_refs = _place_group(next_temp_fid, wx, wy, gz, b_rz, 0.0, f_pieces, category="building")
        ext_refs.extend(f_refs)
        spawn_ext_defenders(wx, wy, b_rz, defs)
        excl_zones.append((wx, wy, 1050.0))

        # Persistent Door, FT Marker & Discoverable MapMarker
        ext_door_base, int_door_base = DOOR_PAIR_DEFS[idx_i][0], DOOR_PAIR_DEFS[idx_i][1]
        ext_door_fid = PHASE4_PERS_EXT_BASE + idx_i * 4
        ft_marker_fid = PHASE4_PERS_EXT_BASE + idx_i * 4 + 1
        mm_fid = PHASE4_PERS_EXT_BASE + idx_i * 4 + 2
        cell_fid = PHASE4_INT_CELL_BASE + idx_i * 0x100
        int_door_fid = cell_fid + 1
        lctn_fid = PHASE4_LCTN_BASE + idx_i

        dx_w, dy_w, dz_w = _rotate_local_to_world(wx, wy, gz, b_rz, e_doff[0], e_doff[1], e_doff[2])
        ax_w, ay_w, az_w = _rotate_local_to_world(wx, wy, gz, b_rz, e_aoff[0], e_aoff[1], e_aoff[2])

        ext_refs.append(
            Phase4Ref(
                fid=ext_door_fid,
                base_fid=ext_door_base,
                wx=dx_w,
                wy=dy_w,
                wz=dz_w,
                rx=0.0,
                ry=0.0,
                rz=(b_rz + e_doff[3]) % (2.0 * math.pi),
                xtel=(int_door_fid, i_apos[0], i_apos[1], i_apos[2], 0.0, 0.0, i_apos[3]),
                is_persistent=True,
                category="door",
            )
        )
        ext_refs.append(
            Phase4Ref(
                fid=ft_marker_fid,
                base_fid=0x00000034,
                wx=ax_w,
                wy=ay_w,
                wz=az_w,
                rx=0.0,
                ry=0.0,
                rz=(b_rz + e_aoff[3]) % (2.0 * math.pi),
                is_persistent=True,
                category="marker",
            )
        )
        ext_refs.append(
            Phase4Ref(
                fid=mm_fid,
                base_fid=0x00000010,
                wx=wx,
                wy=wy,
                wz=gz + 120.0,
                rx=0.0,
                ry=0.0,
                rz=0.0,
                xmrk=(full_es, 0x00, m_icon, 1800.0, ft_marker_fid),
                is_persistent=True,
                category="marker",
            )
        )

        instanced_targets.append(
            InteriorDoorTarget(
                cell_fid=cell_fid,
                src_cell_key=c_key,
                edid=edid,
                full_es=full_es,
                full_en=full_en,
                lctn_fid=lctn_fid,
                lctn_edid=l_edid,
                map_marker_fid=mm_fid,
                ft_marker_fid=ft_marker_fid,
                ext_door_fid=ext_door_fid,
                int_door_fid=int_door_fid,
                int_door_base=int_door_base,
                ext_door_base=ext_door_base,
                navm_map=nv_map,
                orig_door_rfid=orig_dr,
                int_door_pos=i_dpos,
                int_arrive_pos=i_apos,
                ext_pos=(ax_w, ay_w, az_w, (b_rz + e_aoff[3]) % (2.0 * math.pi)),
                ext_kind=e_kind,
                ext_sign=e_sign,
                map_icon=m_icon,
                strip_ref_fids=s_refs,
                strip_base_fids=s_bases,
            )
        )

    # ------------------------------------------------------------------
    # C. 10 Lost Suitcases & Prospector Bags (CONT 0x01110060..0x01110069)
    # ------------------------------------------------------------------
    suitcase_placements: list[tuple[int, float, float, float]] = [
        (0x01110060,  10350.0,  -8850.0, 0.7),   # Beside derailed Southern Pacific train
        (0x01110061, -13200.0, -28750.0, 1.4),   # North of collapsed Boneyard HW viaduct
        (0x01110062,  21200.0,  -1250.0, 2.2),   # North of Necropolis Aqueduct
        (0x01110063, -34200.0,  17500.0, 0.5),   # Pacific Coast cliff overlook
        (0x01110064, -24900.0,  27100.0, 3.1),   # Roadside wreck on Mariposa highway
        (0x01110065, -12200.0,  31200.0, 1.9),   # High Sierra pine ridge
        (0x01110066,  -7200.0,  -1800.0, 4.1),   # Central Valley approach
        (0x01110067,  21500.0,  14500.0, 2.8),   # Mojave dunes north of Depot
        (0x01110068, -23800.0, -24200.0, 0.9),   # South Pacific coast road
        (0x01110069,  18600.0, -14250.0, 5.2),   # Southeastern trail toward Glow
    ]
    for sc_fid, sx, sy, srz in suitcase_placements:
        # Nudge slightly if right inside a plateau/building or P23 mesh
        best_sc: tuple[float, float, float] | None = None
        for odx in (0.0, 140.0, -140.0, 280.0, -280.0, 420.0, -420.0):
            for ody in (0.0, 140.0, -140.0, 280.0, -280.0, 420.0, -420.0):
                tx, ty = sx + odx, sy + ody
                px_c, py_c = tx + 46.0, ty - 32.0
                if tx < coastline_x(ty) + 450.0:
                    continue
                if any(
                    math.hypot(tx - px, ty - py) < 420.0 or math.hypot(px_c - px, py_c - py) < 420.0
                    for px, py in p23_xy
                ):
                    continue
                if any(
                    math.hypot(tx - bx, ty - by) < br or math.hypot(px_c - bx, py_c - by) < br
                    for bx, by, br in excl_zones
                ):
                    continue
                if round(global_california_height(tx, ty)) < 16.0:
                    continue
                best_sc = (tx, ty, global_california_height(tx, ty))
                break
            if best_sc is not None:
                break
        assert best_sc is not None, f"Suitcase 0x{sc_fid:08X} blocked near ({sx},{sy})"
        tx, ty, tz = best_sc
        ext_refs.append(
            Phase4Ref(
                fid=next_temp_fid,
                base_fid=sc_fid,
                wx=tx,
                wy=ty,
                wz=tz,
                rx=0.0,
                ry=0.0,
                rz=srz,
                category="suitcase",
            )
        )
        next_temp_fid += 1
        # Companion weathered wooden crate / skeleton prop beside the suitcase (easy to spot)
        ext_refs.append(
            Phase4Ref(
                fid=next_temp_fid,
                base_fid=STAT_SKULL if (sc_fid % 2 == 1) else STAT_PALLET,
                wx=tx + 46.0,
                wy=ty - 32.0,
                wz=global_california_height(tx + 46.0, ty - 32.0),
                rx=0.0,
                ry=0.0,
                rz=(srz + 1.1) % (2.0 * math.pi),
                category="suitcase",
            )
        )
        next_temp_fid += 1
        excl_zones.append((tx, ty, 320.0))

    return ext_refs, instanced_targets, excl_zones


# ---------------------------------------------------------------------------
# Record Builders for Custom Phase 4 KEYM / FACT / DOOR / Protectron / Turret
# ---------------------------------------------------------------------------
def build_phase4_keym_records(
    tpl_keym_raw: bytes,
    pack_zstr: Callable[[str, str], bytes],
    pack_sub: Callable[[str, bytes], bytes],
    pack_record: Callable[..., bytes],
) -> bytes:
    """Clones keym_raw (0x0023E372) cleanly for our 8 custom Phase 4 KEYM records."""
    recs = bytearray()
    for kfid, kedid, kfull_es, _kfull_en in KEYM_DEFS:
        subs = bytearray()
        subs.extend(pack_zstr("EDID", kedid))
        sp = 0
        while sp + 6 <= len(tpl_keym_raw):
            st = tpl_keym_raw[sp : sp + 4].decode("ascii", "ignore")
            ss = struct.unpack_from("<H", tpl_keym_raw, sp + 4)[0]
            if st in ("EDID", "PTRN"):
                pass
            elif st == "FULL":
                subs.extend(pack_zstr("FULL", kfull_es))
            else:
                subs.extend(tpl_keym_raw[sp : sp + 6 + ss])
            sp += 6 + ss
        recs.extend(pack_record("KEYM", kfid, bytes(subs)))
    return bytes(recs)


def build_phase4_security_faction(
    pack_zstr: Callable[[str, str], bytes],
    pack_sub: Callable[[str, bytes], bytes],
    pack_record: Callable[..., bytes],
) -> bytes:
    """Builds FACT 0x01110090 (Pre-War Security Robots, Enemy to PlayerFaction 0x0001C21C)."""
    subs = (
        pack_zstr("EDID", "FactionV13POISecurityHostile")
        + pack_sub("XNAM", struct.pack("<IiI", 0x0001C21C, 0, 1))  # Enemy to PlayerFaction
        + pack_sub("XNAM", struct.pack("<IiI", 0x0001CBED, 0, 1))  # Enemy to RaiderFaction
        + pack_sub("DATA", struct.pack("<I", 0x00000004))           # Track Crime/Hidden
        + pack_sub("CRVA", bytes(20))
        + pack_sub("VENV", bytes(12))
    )
    return pack_record("FACT", PHASE4_FACT_SECURITY, subs)


def build_phase4_interior_pers_records(
    tgt: InteriorDoorTarget,
    pack_sub: Callable[[str, bytes], bytes],
    pack_record: Callable[..., bytes],
) -> bytes:
    """
    Populates persistent door (XTEL), arrival XMarker, themed safes (XLOC+KEYM),
    local clue terminal/notes, and interior enemies/creatures seated accurately on the
    cell's cloned NAVM heights.
    """
    pers = bytearray()
    ix, iy, iz, irx, iry, irz = tgt.int_door_pos
    ex, ey, ez, erz = tgt.ext_pos

    # 1. Persistent Return Door (+0x01)
    pers.extend(
        pack_record(
            "REFR",
            tgt.int_door_fid,
            pack_sub("NAME", struct.pack("<I", tgt.int_door_base))
            + pack_sub("XTEL", struct.pack("<I6fII", tgt.ext_door_fid, ex, ey, ez, 0.0, 0.0, erz, 0, 0))
            + pack_sub("DATA", struct.pack("<6f", ix, iy, iz, irx, iry, irz)),
            flags=0x00000400,
        )
    )

    next_ref = tgt.cell_fid + 0x10
    if tgt.src_cell_key == "jahani":
        # Whitney Storm Cellar: Storm Cellar Safe (Key 0x01110006 or Adv 50) + 3 cellar radroaches
        pers.extend(
            pack_record(
                "REFR", next_ref,
                pack_sub("NAME", struct.pack("<I", 0x0111006F))
                + pack_sub("XLOC", struct.pack("<B3xI8x", 50, 0x01110006))
                + pack_sub("DATA", struct.pack("<6f", -80.0, -240.0, -5.0, 0.0, 0.0, 0.0)),
                flags=0x00000400,
            )
        )
        next_ref += 1
        for ax, ay, az, arz in [(-120.0, -60.0, -2.0, 0.5), (-40.0, 20.0, -2.0, 2.1), (10.0, -140.0, -2.0, 4.2)]:
            pers.extend(
                pack_record(
                    "ACHR", next_ref,
                    pack_sub("NAME", struct.pack("<I", 0x01110085))
                    + pack_sub("DATA", struct.pack("<6f", ax, ay, az, 0.0, 0.0, arz)),
                    flags=0x00000400,
                )
            )
            next_ref += 1

    elif tgt.src_cell_key == "barney":
        # Mojave Underground Bunker: Terminal + Clues + Stash Crate + 2 Molerats inside
        pers.extend(
            pack_record(
                "REFR", next_ref,
                pack_sub("NAME", struct.pack("<I", 0x01110047))
                + pack_sub("DATA", struct.pack("<6f", -322.0, -1011.5, 0.0, 0.0, 0.0, 2.9916)),
                flags=0x00000400,
            )
        )
        next_ref += 1
        pers.extend(
            pack_record(
                "REFR", next_ref,
                pack_sub("NAME", struct.pack("<I", 0x01110072))
                + pack_sub("XLOC", struct.pack("<B3xI8x", 50, 0))
                + pack_sub("DATA", struct.pack("<6f", -610.0, -720.0, 0.0, 0.0, 0.0, 1.5)),
                flags=0x00000400,
            )
        )
        next_ref += 1
        pers.extend(
            pack_record(
                "REFR", next_ref,
                pack_sub("NAME", struct.pack("<I", 0x0111002F))
                + pack_sub("DATA", struct.pack("<6f", -300.0, -1005.0, 56.5, 0.0, 0.0, 0.4)),
                flags=0x00000400,
            )
        )
        next_ref += 1
        for ax, ay, az, arz in [(-240.0, -680.0, 0.0, 1.2), (-520.0, -480.0, 0.0, 3.8), (-640.0, -180.0, 0.0, 0.9)]:
            pers.extend(
                pack_record(
                    "ACHR", next_ref,
                    pack_sub("NAME", struct.pack("<I", 0x01110086))
                    + pack_sub("DATA", struct.pack("<6f", ax, ay, az, 0.0, 0.0, arz)),
                    flags=0x00000400,
                )
            )
            next_ref += 1

    elif tgt.src_cell_key == "lexpharm":
        # Bakersfield Rexall Pharmacy: Pharmacy Chems Safe (Key 0x01110003 or Exp 75) + Terminal + 4 Feral Ghouls
        pers.extend(
            pack_record(
                "REFR", next_ref,
                pack_sub("NAME", struct.pack("<I", 0x0111006C))
                + pack_sub("XLOC", struct.pack("<B3xI8x", 75, 0x01110003))
                + pack_sub("DATA", struct.pack("<6f", -140.0, -240.0, -885.9, 0.0, 0.0, 1.57)),
                flags=0x00000400,
            )
        )
        next_ref += 1
        pers.extend(
            pack_record(
                "REFR", next_ref,
                pack_sub("NAME", struct.pack("<I", 0x01110048))
                + pack_sub("DATA", struct.pack("<6f", -63.0, -216.0, -807.9, 0.0, 0.0, 4.71)),
                flags=0x00000400,
            )
        )
        next_ref += 1
        for ax, ay, az, arz in [(40.0, 140.0, -894.0, 0.8), (110.0, -80.0, -894.0, 2.2), (180.0, -220.0, -894.0, 4.4), (-180.0, 210.0, -894.0, 5.1)]:
            pers.extend(
                pack_record(
                    "ACHR", next_ref,
                    pack_sub("NAME", struct.pack("<I", 0x01110084))
                    + pack_sub("DATA", struct.pack("<6f", ax, ay, az, 0.0, 0.0, arz)),
                    flags=0x00000400,
                )
            )
            next_ref += 1

    elif tgt.src_cell_key == "gnwrhs2":
        # Pacific Freight Co.: Upper-office Safe (Key 0x01110004 or Adv 50) + Terminal + 5 Coastal Raiders (1 Boss)
        pers.extend(
            pack_record(
                "REFR", next_ref,
                pack_sub("NAME", struct.pack("<I", 0x0111006D))
                + pack_sub("XLOC", struct.pack("<B3xI8x", 50, 0x01110004))
                + pack_sub("DATA", struct.pack("<6f", 1210.0, -560.0, 512.0, 0.0, 0.0, 0.0)),
                flags=0x00000400,
            )
        )
        next_ref += 1
        pers.extend(
            pack_record(
                "REFR", next_ref,
                pack_sub("NAME", struct.pack("<I", 0x01110049))
                + pack_sub("DATA", struct.pack("<6f", 1094.0, -504.0, 512.0, 0.0, 0.0, 3.14)),
                flags=0x00000400,
            )
        )
        next_ref += 1
        for npc_i, ax, ay, az, arz in [
            (0x01110080, 1730.0, -460.0,   0.5, 4.7),
            (0x01110080, 1480.0,  220.0,   0.5, 3.9),
            (0x01110080, 1280.0, -600.0, 258.0, 1.2),
            (0x01110080, 1120.0, -120.0, 256.0, 0.4),
            (0x01110082, 1180.0, -545.0, 512.0, 0.0),  # Coastal Captain Boss with note 0x0111002B
        ]:
            pers.extend(
                pack_record(
                    "ACHR", next_ref,
                    pack_sub("NAME", struct.pack("<I", npc_i))
                    + pack_sub("DATA", struct.pack("<6f", ax, ay, az, 0.0, 0.0, arz)),
                    flags=0x00000400,
                )
            )
            next_ref += 1

    elif tgt.src_cell_key == "gnwrhs3":
        # Sunset Caravan Storage: Office Safe (Key 0x01110008 or Adv 50) + Terminal + 4 Raiders (1 Boss) + 1 Radscorpion
        pers.extend(
            pack_record(
                "REFR", next_ref,
                pack_sub("NAME", struct.pack("<I", 0x01110071))
                + pack_sub("XLOC", struct.pack("<B3xI8x", 50, 0x01110008))
                + pack_sub("DATA", struct.pack("<6f", 2420.0, 60.0, 512.0, 0.0, 0.0, 1.57)),
                flags=0x00000400,
            )
        )
        next_ref += 1
        pers.extend(
            pack_record(
                "REFR", next_ref,
                pack_sub("NAME", struct.pack("<I", 0x0111004A))
                + pack_sub("DATA", struct.pack("<6f", 2522.0, 94.0, 512.0, 0.0, 0.0, 5.0)),
                flags=0x00000400,
            )
        )
        next_ref += 1
        for npc_i, ax, ay, az, arz in [
            (0x01110087, 2180.0,  120.0,   0.5, 4.7),
            (0x01110080, 2405.0, -345.0,   0.5, 2.4),
            (0x01110080, 1870.0,   68.0, 256.0, 5.5),
            (0x01110080, 1825.0, -160.0, 256.0, 0.3),
            (0x01110083, 2099.0, -435.0, 512.0, 0.8),  # Sunset Raider Captain with note 0x0111002C
        ]:
            pers.extend(
                pack_record(
                    "ACHR", next_ref,
                    pack_sub("NAME", struct.pack("<I", npc_i))
                    + pack_sub("DATA", struct.pack("<6f", ax, ay, az, 0.0, 0.0, arz)),
                    flags=0x00000400,
                )
            )
            next_ref += 1

    elif tgt.src_cell_key == "fensbank":
        # California Savings Bank: Manager's Master Vault Safe (Key 0x01110002 or Exp 75) + Terminal + Security Protectron & 3 Ghouls
        pers.extend(
            pack_record(
                "REFR", next_ref,
                pack_sub("NAME", struct.pack("<I", 0x0111006B))
                + pack_sub("XLOC", struct.pack("<B3xI8x", 75, 0x01110002))
                + pack_sub("DATA", struct.pack("<6f", 1680.0, -490.0, -512.0, 0.0, 0.0, 0.0)),
                flags=0x00000400,
            )
        )
        next_ref += 1
        pers.extend(
            pack_record(
                "REFR", next_ref,
                pack_sub("NAME", struct.pack("<I", 0x0111004B))
                + pack_sub("DATA", struct.pack("<6f", 1530.0, 420.0, -478.0, 0.0, 0.0, 3.14)),
                flags=0x00000400,
            )
        )
        next_ref += 1
        for npc_i, ax, ay, az, arz in [
            (0x01110088, 1740.0,  460.0, -510.0, 1.57),  # Pre-War Security Protectron
            (0x01110084, 1460.0,  220.0, -510.0, 0.40),
            (0x01110084, 1920.0,  220.0, -510.0, 4.90),
            (0x01110084, 1660.0, -140.0, -512.0, 0.00),
        ]:
            pers.extend(
                pack_record(
                    "ACHR", next_ref,
                    pack_sub("NAME", struct.pack("<I", npc_i))
                    + pack_sub("DATA", struct.pack("<6f", ax, ay, az, 0.0, 0.0, arz)),
                    flags=0x00000400,
                )
            )
            next_ref += 1

    return bytes(pers)


# ---------------------------------------------------------------------------
# English Translation Dictionary Generator (1:1 Parity with EN ESP Builder)
# ---------------------------------------------------------------------------
def get_phase4_en_translations() -> dict[str, str]:
    tr: dict[str, str] = {}
    for _kfid, _ked, kes, ken in KEYM_DEFS:
        tr[kes] = ken
    for _bfid, _bed, bes, ben, des_es, des_en in BOOK_DEFS:
        tr[bes] = ben
        tr[des_es] = des_en
    for _tfid, _ted, tes, ten, hes, hen, entries in TERM_DEFS:
        tr[tes] = ten
        tr[hes] = hen
        for it_es, it_en, un_es, un_en in entries:
            tr[it_es] = it_en
            tr[un_es] = un_en
    for _tfid, (_id, it_es, it_en, un_es, un_en) in EXISTING_TERM_CLUES.items():
        tr[it_es] = it_en
        tr[un_es] = un_en
    for _nfid, _ned, fes, fen, ses, sen, *_rest in NPC_DEFS:
        tr[fes] = fen
        tr[ses] = sen
    for _cfid, _ced, ces, cen, *_rest in CONT_DEFS:
        tr[ces] = cen
    for _ed, _id, _eed, e_es, e_en, _et, _ied, i_es, i_en, _it, _lbl in DOOR_PAIR_DEFS:
        tr[e_es] = e_en
        tr[i_es] = i_en
    # Interior Cells, LCTNs, and MapMarkers share identical display names -> map ES -> EN
    tr["Sótano de Tormenta de Whitney"] = "Whitney Storm Cellar"
    tr["Refugio Subterráneo del Mojave"] = "Mojave Underground Bunker"
    tr["Farmacia Central «Bakersfield Rexall»"] = "Bakersfield Rexall Pharmacy"
    tr["Almacén Logístico «Pacific Freight Co.»"] = "Pacific Freight Co. Warehouse"
    tr["Depósito Mayorista «Sunset Caravan Storage»"] = "Sunset Caravan Storage"
    tr["Banco «California Savings & Trust»"] = "California Savings & Trust Bank"
    return tr


# ---------------------------------------------------------------------------
# Self-Test / Invariant Verification
# ---------------------------------------------------------------------------
def verify_phase4_exploration_pois() -> None:
    ext_refs, interiors, excl = generate_phase4_exploration_pois()
    buildings = [r for r in ext_refs if r.category == "building"]
    suitcases = [r for r in ext_refs if r.category == "suitcase" and 0x01110060 <= r.base_fid <= 0x01110069]
    doors = [r for r in ext_refs if r.category == "door"]
    markers = [r for r in ext_refs if r.category == "marker" and r.xmrk is not None]
    enemies = [r for r in ext_refs if r.is_achr]

    assert len(buildings) >= 200, f"Too few building structural/furnishing pieces: {len(buildings)}"
    assert len(interiors) == 6, f"Expected 6 short instanced interiors, got {len(interiors)}"
    assert len(doors) == 6 and len(markers) == 6, f"Expected 6 XTEL doors & 6 MapMarkers"
    assert len(suitcases) == 10, f"Expected 10 lost suitcases, got {len(suitcases)}"
    assert len(enemies) >= 40, f"Expected >= 40 exterior defenders, got {len(enemies)}"
    assert len(KEYM_DEFS) == 8 and len(BOOK_DEFS) == 22 and len(TERM_DEFS) == 12
    assert len(EXISTING_TERM_CLUES) == 8

    # Verify no sideways door_woodp_load remains in DOOR_PAIR_DEFS
    for _ed, _id, _eed, _ees, _een, e_tpl, _ied, _ies, _ien, i_tpl, lbl in DOOR_PAIR_DEFS:
        assert e_tpl != "door_woodp_load" and i_tpl != "door_woodp_load", (
            f"Rotated door_woodp_load must not be used on {lbl}"
        )

    # Verify all exterior desk terminals, tabletop books & oil lamps comply with support & clearance rules
    desk_xy_z = [(r.wx, r.wy, r.wz) for r in ext_refs if r.base_fid == STAT_DESK_SUPPORT]
    counter_xy_z = [(r.wx, r.wy, r.wz) for r in ext_refs if r.base_fid == STAT_CHECKOUT_COUNTER]
    term_fids_set = {t[0] for t in TERM_DEFS}
    book_fids_set = {b[0] for b in BOOK_DEFS}
    ext_terms = [r for r in ext_refs if r.base_fid in term_fids_set]
    for r in ext_refs:
        if r.base_fid in term_fids_set:
            assert any(math.hypot(r.wx - dx, r.wy - dy) <= 40.0 and abs(r.wz - dz) <= 2.0 for dx, dy, dz in desk_xy_z), (
                f"Exterior terminal 0x{r.base_fid:08X} lacks desk support!"
            )
        elif r.base_fid in book_fids_set:
            assert any(math.hypot(r.wx - dx, r.wy - dy) <= 50.0 and abs(r.wz - (dz + 56.5)) <= 3.0 for dx, dy, dz in desk_xy_z), (
                f"Exterior book 0x{r.base_fid:08X} lacks desk+56.5 support!"
            )
        elif r.base_fid == STAT_OIL_LAMP:
            assert all(math.hypot(r.wx - tr.wx, r.wy - tr.wy) >= 38.0 for tr in ext_terms), (
                f"Exterior oil lamp at ({r.wx:.1f}, {r.wy:.1f}) is too close to a terminal!"
            )
            on_desk = any(math.hypot(r.wx - dx, r.wy - dy) <= 62.0 and abs(r.wz - (dz + 56.5)) <= 2.0 for dx, dy, dz in desk_xy_z)
            on_counter = any(math.hypot(r.wx - cx, r.wy - cy) <= 62.0 and abs(r.wz - (cz + 78.0)) <= 2.0 for cx, cy, cz in counter_xy_z)
            assert on_desk or on_counter, (
                f"Exterior oil lamp at ({r.wx:.1f}, {r.wy:.1f}, {r.wz:.1f}) lacks furniture support!"
            )

    # Verify EN translation dictionary completeness & FormID uniqueness
    en_tr = get_phase4_en_translations()
    assert all(k and v for k, v in en_tr.items()), "Empty key/val in EN translations"
    used_fids = [r.fid for r in ext_refs]
    assert len(used_fids) == len(set(used_fids)), "Duplicate Phase 4 exterior FormIDs!"
    print(
        f"[OK] v13_exploration_pois verified: 17 open buildings + 6 instanced interiors "
        f"({len(buildings)} structural/furnishing pieces), {len(suitcases)} suitcases/bags, "
        f"{len(KEYM_DEFS)} keys, {len(TERM_DEFS)} new terminals + {len(EXISTING_TERM_CLUES)} hub terminal clues, "
        f"{len(BOOK_DEFS)} notes, {len(enemies)} exterior defenders, {len(excl)} exclusion zones."
    )


if __name__ == "__main__":
    verify_phase4_exploration_pois()
