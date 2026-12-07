# -*- coding: utf-8 -*-
"""
Phase 3 Horizon Landmarks & Regional Biome Differentiation for Crónicas del Refugio 13 (2161).

Builds deterministic, 100% Fallout4.esm vanilla Havok-solid horizon landmarks and per-biome
geology/botanical palettes across WRLD 0x01003400 without altering terrain heights or any
v1.0.x / Phase 2 FormIDs (all new references allocated in free block 0x01100000+):
  1. Three long-range high-voltage electrical transmission corridors with wind-animated BNDS
     catenary spline cables (`BlackWireTowerSpline01_Wind` / `BlackWireSpline01_Wind`).
  2. Southern Pacific abandoned railway corridor with Arroyo railroad trestle (`RRTrackStrBridge*`),
     switching depot & water tower, and an 8-car pre-war derailed freight train wreck.
  3. Curated non-Boston pre-war roadside billboards (with verified MSWP XMSP swaps) and
     overhead highway sign gantries (`HighwaySignPostLG01/LG02` + `HighwaySign01..04`).
  4. Regional biome differentiation across all 6 Southern California regions (Sierra Alpine,
     Mojave Mesas, Pacific Coast, Central Valley, Necropolis Scorched, Glow Radiated +
     Boneyard Urban sub-biome) plus ~36 macro coastal sea stacks & granite/crater cliff outcrops.
"""

from __future__ import annotations

import math
import os
import struct
import zlib
from typing import NamedTuple

from v13_civil_engineering import (
    STAT_GANTRY_LG02,
    _heading_to_ce_rz,
    _local_to_world_xy,
    _pitch_angles_along_heading,
    _rotated_aabb,
)
from v13_world_layout import (
    BONEYARD_BASIN_BOUNDS,
    HIGHWAY_CORRIDORS,
    LOCATION_PLATEAUS,
    NECROPOLIS_BASIN_BOUNDS,
    arroyo_proximity,
    coastline_x,
    global_california_height,
    highway_proximity,
)

HORIZON_REF_FID_BASE: int = 0x01100000

# ---------------------------------------------------------------------------
# Verified Vanilla Fallout4.esm FormIDs (100% Havok-verified / 0 DLC / 0 CC)
# ---------------------------------------------------------------------------
STAT_CONCRETE_PIER: int = 0x0010005C          # workshop_ShackMidFloor01Foundation (256x256x224 pier)
STAT_ELEC_TOWER: int = 0x00029BB3             # ElectricalTower
STAT_ELEC_TOWER_GS01: int = 0x000F041B        # ElectricalTowerGS01
STAT_ELEC_TOWER_GS02: int = 0x000F041A        # ElectricalTowerGS02 (tilted)
STAT_ELEC_TOWER_GS03: int = 0x000F0419        # ElectricalTowerGS03 (fallen)
STAT_ELEC_TOWER_GS04: int = 0x000F0D61        # ElectricalTowerGS04 (collapsed ruins)
STAT_ELEC_TOWER_SMALL: int = 0x0002CC4B       # ElectricalTowerSmall
BNDS_TOWER_SPLINE: int = 0x00240C27           # BlackWireTowerSpline01_Wind
BNDS_WIRE_SPLINE: int = 0x00240C24            # BlackWireSpline01_Wind

STAT_RR_TRACK_STRAIGHTS: tuple[int, ...] = (
    0x0002FC49,  # RRTrackStr01
    0x0002FC94,  # RRTrackStr02
    0x0002FCD5,  # RRTrackStr03
)
STAT_RR_END_DAMAGED_01: int = 0x000AC66A      # RRTrackEndDamaged01
STAT_RR_END_DAMAGED_02: int = 0x000AC66D      # RRTrackEndDamaged02
STAT_RR_TRACK_BROKEN: tuple[int, ...] = (
    0x000AC69C,  # RRTrackBroken01
    0x000AC6A3,  # RRTrackBroken02
    0x000AC6A5,  # RRTrackBroken03
    0x000AC6A6,  # RRTrackBroken04
)
STAT_RR_BRIDGE_END_01: int = 0x0004863A       # RRTrackStrBridgeEnd01
STAT_RR_BRIDGE_END_02: int = 0x0004EB85       # RRTrackStrBridgeEnd02
STAT_RR_BRIDGE_MID_01: int = 0x0004862D       # RRTrackStrBridgeMid01
STAT_RR_BRIDGE_MID_02: int = 0x0004EB84       # RRTrackStrBridgeMid02 (integrated pier)
STAT_RR_SWITCH_TOWER: int = 0x0004D214        # RRBldSwitchingTower01
STAT_RR_WATER_TOWER: int = 0x00050C2C         # RRWaterTower01

STAT_TRAIN_ENGINE: int = 0x001D8835           # TrainEngine01
STAT_RR_BOXCAR_01: int = 0x0005CA0B           # RRBoxcar01
STAT_RR_BOXCAR_02: int = 0x00068D69           # RRBoxcar02
STAT_RR_BOXCAR_DOOR: int = 0x0008EB6E         # RRBoxcarDoor01Static
STAT_RR_FLATCAR_01: int = 0x0005CA10          # RRFlatCar01
STAT_RR_FLATCAR_02: int = 0x0005FAC4          # RRFlatCar02
STAT_CRATE_RED: int = 0x00189828              # ShippingCrate02Red
STAT_CRATE_GREEN: int = 0x00189829            # ShippingCrate01Green
STAT_CRATE_BLUE: int = 0x0018982A             # ShippingCrate01Blue
STAT_CRATE_ORANGE: int = 0x0018982C           # ShippingCrate01Orange
STAT_CRATE_YELLOW: int = 0x00189834           # ShippingCrate02Yellow

STAT_BILLBOARD_01: int = 0x00021D8D           # Billboard01
STAT_BILLBOARD_02: int = 0x00021D90           # Billboard02
STAT_BILLBOARD_PREWAR: int = 0x000E2895       # BillboardPreWar01 (does NOT accept BillboardSignDefault01 MSWP)
STAT_GANTRY_LG01: int = 0x000A8C79            # HighwaySignPostLG01
STAT_HW_SIGN_01: int = 0x000A8C77             # HighwaySign01
STAT_HW_SIGN_03: int = 0x000A8C9E             # HighwaySign03
STAT_HW_SIGN_04: int = 0x000A8CA0             # HighwaySign04

# Strictly California-lore-consistent Fallout Material Swaps (0 Boston/Massachusetts signage)
MSWP_VAULT_TEC: int = 0x00080170              # BillboardPrepareforfuture
MSWP_RED_ROCKET_1: int = 0x00080171           # BillboardRedRocket
MSWP_RED_ROCKET_2: int = 0x001E22D7           # BillboardRedRocket02
MSWP_RED_ROCKET_4: int = 0x0001A482           # BillboardRedRocket04
MSWP_NUKA_3: int = 0x0001A47E                 # BillboardNukaCola03
MSWP_NUKA_4: int = 0x00063A19                 # BillboardNukaCola04
MSWP_NUKA_5: int = 0x001C5F41                 # BillboardNukaCola05
MSWP_NUKA_6: int = 0x001C5F44                 # BillboardNukaCola06
MSWP_NUKA_7: int = 0x001C5F42                 # BillboardNukaCola07
MSWP_PICKRUP: int = 0x002307AE                # BillboardPickRUp
MSWP_LONE_WANDERER: int = 0x002307AC          # BillboardLoneWanderer
MSWP_CHERRY_BOMB: int = 0x002307AF            # BillboardCherryBomb
MSWP_SUPER_DUPER: int = 0x0001A469            # BillboardSuperDuperMart
MSWP_MASS_FUSION: int = 0x0001A478            # BillboardMassFusion
MSWP_MR_HANDY: int = 0x0006288E               # BillboardMrHandy
MSWP_UNSTOPPABLES: int = 0x0001A45B           # BillboardTheUnstoppables01

# Macro geological cliffs (strictly closed 3D meshes or deep-bottom-only >=235u underground skirts)
STAT_SEASTACK_01: int = 0x000B483E            # SeaStackCoast01
STAT_SEASTACK_02: int = 0x000B4840            # SeaStackCoast02
STAT_SEASTACK_03: int = 0x000B4842            # SeaStackCoast03
STAT_CLIFF_GS_L01: int = 0x000FDB9A           # RockGSL01 (0 open edges)
STAT_CLIFF_GS_CRATER_01: int = 0x000F2E14     # RockCliffGSCrater01
STAT_CLIFF_GS_CRATER_02: int = 0x000F2E16     # RockCliffGSCrater02
STAT_CLIFF_GS_02: int = 0x000F472B            # RockCliffGS02


class HorizonPiece(NamedTuple):
    base_fid: int
    wx: float
    wy: float
    wz: float
    rx: float
    ry: float
    rz: float
    scale: float | None
    xmsp_fid: int | None
    xbsd_bytes: bytes | None
    is_full_lod: bool
    category: str  # "powerline" | "railway" | "billboard" | "gantry" | "biome_cliff"


POWERLINE_CORRIDORS: list[list[tuple[float, float]]] = [
    # P1: Owens Gorge / Sierra -> Shady Sands West -> West outside Junktown -> Bakersfield / Necropolis
    [
        (-4000.0, 33800.0), (0.0, 30600.0), (1800.0, 22400.0), (2600.0, 14600.0),
        (2400.0, 8600.0), (9800.0, 800.0), (16400.0, -2800.0), (21200.0, -3600.0),
    ],
    # P2: Trans-Tehachapi -> North Boneyard / La Catedral
    [
        (19200.0, -15800.0), (11200.0, -17800.0), (5800.0, -23400.0),
        (-1000.0, -28200.0), (-8800.0, -27600.0), (-15400.0, -27600.0),
    ],
    # P3: Western Military Corridor Mariposa -> Coast Range -> Lost Hills
    [
        (-27200.0, 27200.0), (-25200.0, 19800.0), (-23200.0, 13400.0),
        (-21800.0, 4800.0), (-20200.0, -1600.0), (-19800.0, -7800.0),
    ],
]

RAILWAY_POLYLINE: list[tuple[float, float]] = [
    (-16800.0, 3600.0),
    (-8800.0, 1200.0),
    (-1600.0, -5200.0),
    (1400.0, -9600.0),
    (11600.0, -9400.0),
    (21400.0, -9400.0),
]

RAILWAY_TRESTLE_CENTER: tuple[float, float] = (5900.0, -9512.0)
DERAILED_TRAIN_CENTER: tuple[float, float] = (10800.0, -9400.0)


# ---------------------------------------------------------------------------
# 6 California Regional Biomes + Boneyard Urban Sub-Biome Palettes
# (Strictly closed 3D boulder meshes + arid post-nuclear flora; 0 lush greens, 0 white marble, 0 open-skirt piles)
# ---------------------------------------------------------------------------
_BIOME_PALETTES: dict[str, tuple[tuple[int, ...], tuple[int, ...], tuple[int, ...], tuple[int, ...]]] = {
    "SIERRA_ALPINE": (
        (0x000A73F3, 0x000A73F4, 0x000A7201, 0x000A7202, 0x000A7203, 0x000A7204), # Closed granite lichen boulders
        (0x0013384D, 0x0013384E, 0x00133850, 0x00188845),                         # Mountain brambles & dead scrub
        (0x00038599, 0x000A7206, 0x000393CD, 0x00049532),                         # High Sierra blasted pines/trunks
        (0x000299B3, 0x0002A620, 0x000516A3, 0x00032464),                         # Mountain dead logs & stumps
    ),
    "MOJAVE_MESAS": (
        (0x0003B2E0, 0x0004CEC6),                                                 # Closed desert & cavern rock boulders
        (0x0018BA4F, 0x0018BA50, 0x0018BA51, 0x00133856, 0x00133857, 0x0013384F), # Mojave Creosote scrub
        (0x0006FA34, 0x000713E3, 0x000713E2, 0x000713E1),                         # Twisted Joshua-silhouette trees
        (0x0018B9CD, 0x0018B9C9, 0x0005325E),                                     # Sun-bleached bones & dead branches
    ),
    "PACIFIC_COAST": (
        (0x0009770D, 0x0009770C, 0x0009770E, 0x00097715, 0x00097714, 0x00097713, 0x000AEFAD, 0x000AEFAE, 0x000B7F45),  # Closed coastal wet/dry boulders & rocks
        (0x00133848, 0x00133849, 0x0013384A, 0x0013384B),                         # Beach bluff dry grasses
        (0x00039BF1, 0x000531BC, 0x000A7404),                                     # Wind-sheared blasted coastal trees
        (0x000ADEAF, 0x000AF0DE, 0x000AF0D0, 0x000ADEC3, 0x000ADEB6),             # Bleached Pacific driftwood
    ),
    "CENTRAL_VALLEY": (
        (0x000969CA, 0x0002BDDB, 0x0002F79B),                                     # Closed alluvial boulders
        (0x00195CC6, 0x00195CC5, 0x00133869, 0x0018C341, 0x0018C342, 0x0018C343, 0x0018C344, 0x0018C345, 0x0018C350),  # Foothills chaparral & dry grass
        (0x0004D93B, 0x000531AE, 0x000531B3, 0x0003E08D),                         # Leafless blasted valley trees
        (0x000C3884, 0x001FE35C, 0x0002B8DB, 0x00032936),                         # Valley caravan/farm debris
    ),
    "NECROPOLIS_SCORCHED": (
        (0x000FDB9A, 0x0003B2E0, 0x0004CEC6),                                     # Closed volcanic/scorched rocks
        (0x001CCDA0, 0x0013C37A, 0x0013C37B, 0x00133853, 0x00133855),             # Charred roots & dead scorched shrubs
        (0x00121551, 0x00121550, 0x0012154F, 0x0012154D, 0x0012154E),             # Scorched upright trunks & stumps
        (0x00121553, 0x0012154C, 0x001CCDA1, 0x001CCDA2, 0x0013C37C),             # Fallen burnt timber
    ),
    "BONEYARD_URBAN": (
        (0x000969CA, 0x0002BDDB, 0x0002F79B),                                     # Closed urban perimeter rocks
        (0x000F40EA, 0x000F40ED, 0x00048287, 0x00133854, 0x00133858),             # Dead suburban privet hedges & dry scrub
        (0x001236B4, 0x001236B5, 0x001236B6),                                     # Blast-shattered urban trunks
        (0x000FABD3, 0x001FE35C, 0x001236AE, 0x001236B2),                         # Concrete & timber wreckage
    ),
    "GLOW_RADIATED": (
        (0x0020A6F2, 0x0020A6F3, 0x0020A6F4),                                     # Glowing Sea closed boulders
        (0x000F40EF, 0x000F40F1, 0x000F40F3),                                     # Irradiated ash shrubs
        (0x000F35CC, 0x000F4791),                                                 # Skeletal GS trunks
        (0x000F2543, 0x000F290C, 0x000F290F, 0x000F35C8, 0x000F2541),             # GS petrified logs & stumps
    ),
}
_VALLEY_WASH_SHRUBS: tuple[int, ...] = (0x00133851, 0x00133852, 0x00195CC6, 0x00133854)


def classify_california_biome(wx: float, wy: float) -> str:
    if wx < coastline_x(wy) + 11000.0 and wy > -25500.0:
        return "PACIFIC_COAST"
    if wy > 18500.0 and wx <= 10500.0:
        return "SIERRA_ALPINE"
    if wy > 7500.0 and wx > 10500.0:
        return "MOJAVE_MESAS"
    if wx > 21500.0 and -18500.0 <= wy <= 7500.0:
        return "NECROPOLIS_SCORCHED"
    if wx > 14000.0 and wy < -18500.0:
        return "GLOW_RADIATED"
    if wy < -22500.0 and wx <= 14000.0:
        return "BONEYARD_URBAN"
    return "CENTRAL_VALLEY"


def get_biome_palette(wx: float, wy: float) -> tuple[tuple[int, ...], tuple[int, ...], tuple[int, ...], tuple[int, ...]]:
    biome = classify_california_biome(wx, wy)
    rocks, shrubs, trees, debris = _BIOME_PALETTES[biome]
    if biome == "CENTRAL_VALLEY" and arroyo_proximity(wx, wy) > 0.25:
        shrubs = _VALLEY_WASH_SHRUBS
    return rocks, shrubs, trees, debris


PRIMARY_CALIFORNIA_REGIONS: tuple[str, ...] = (
    "SIERRA_ALPINE",
    "MOJAVE_MESAS",
    "PACIFIC_COAST",
    "CENTRAL_VALLEY",
    "NECROPOLIS_SCORCHED",
    "GLOW_RADIATED",
)

_BOSTON_FORBIDDEN_TOKENS: tuple[str, ...] = (
    "boston",
    "jamaica",
    "milton",
    "bunkerhill",
    "fenway",
    "diamond",
    "goodneighbor",
    "commonwealth",
    "malden",
    "natick",
    "concord",
    "lexington",
    "salem",
    "quincy",
    "cambridge",
    "charlestown",
    "medford",
    "revere",
    "nahant",
    "gloucester",
)


def get_phase3_category_fids() -> dict[str, set[int]]:
    """Returns canonical base FormID sets for Phase 3 audit and verification."""
    return {
        "towers": {
            STAT_ELEC_TOWER,
            STAT_ELEC_TOWER_GS01,
            STAT_ELEC_TOWER_GS02,
            STAT_ELEC_TOWER_GS03,
            STAT_ELEC_TOWER_GS04,
            STAT_ELEC_TOWER_SMALL,
        },
        "wires": {BNDS_TOWER_SPLINE, BNDS_WIRE_SPLINE},
        "rails": (
            set(STAT_RR_TRACK_STRAIGHTS)
            | set(STAT_RR_TRACK_BROKEN)
            | {
                STAT_RR_END_DAMAGED_01,
                STAT_RR_END_DAMAGED_02,
                STAT_RR_BRIDGE_END_01,
                STAT_RR_BRIDGE_END_02,
                STAT_RR_BRIDGE_MID_01,
                STAT_RR_BRIDGE_MID_02,
                STAT_RR_SWITCH_TOWER,
                STAT_RR_WATER_TOWER,
            }
        ),
        "train": {
            STAT_TRAIN_ENGINE,
            STAT_RR_BOXCAR_01,
            STAT_RR_BOXCAR_02,
            STAT_RR_BOXCAR_DOOR,
            STAT_RR_FLATCAR_01,
            STAT_RR_FLATCAR_02,
            STAT_CRATE_RED,
            STAT_CRATE_GREEN,
            STAT_CRATE_BLUE,
            STAT_CRATE_ORANGE,
            STAT_CRATE_YELLOW,
        },
        "signs": {
            STAT_BILLBOARD_01,
            STAT_BILLBOARD_02,
            STAT_BILLBOARD_PREWAR,
            STAT_GANTRY_LG01,
            STAT_GANTRY_LG02,
            STAT_HW_SIGN_01,
            STAT_HW_SIGN_03,
            STAT_HW_SIGN_04,
        },
        "cliffs": {
            STAT_SEASTACK_01,
            STAT_SEASTACK_02,
            STAT_SEASTACK_03,
            STAT_CLIFF_GS_L01,
            STAT_CLIFF_GS_CRATER_01,
            STAT_CLIFF_GS_CRATER_02,
            STAT_CLIFF_GS_02,
        },
    }


def get_primary_region_exclusive_fids() -> dict[str, set[int]]:
    """Returns rock/flora FormIDs exclusive to each of the 6 primary California regions."""
    region_all: dict[str, set[int]] = {}
    for reg in PRIMARY_CALIFORNIA_REGIONS:
        fids: set[int] = set()
        for tup in _BIOME_PALETTES[reg]:
            fids.update(tup)
        if reg == "CENTRAL_VALLEY":
            fids.update(_VALLEY_WASH_SHRUBS)
        region_all[reg] = fids
    out: dict[str, set[int]] = {}
    for reg in PRIMARY_CALIFORNIA_REGIONS:
        others: set[int] = set()
        for other_reg in PRIMARY_CALIFORNIA_REGIONS:
            if other_reg != reg:
                others.update(region_all[other_reg])
        out[reg] = region_all[reg] - others
    return out


def find_forbidden_boston_mswps(esm_path: str, mswp_fids: set[int]) -> list[tuple[int, str, str]]:
    """Scans MSWP GRUP in Fallout4.esm and flags any referenced vanilla swap with Boston/Mass naming."""
    targets = {fid for fid in mswp_fids if 0 < fid < 0x01000000}
    if not targets or not esm_path or not os.path.isfile(esm_path):
        return []
    with open(esm_path, "rb") as fp:
        data = fp.read()
    pos = 24 + struct.unpack_from("<I", data, 4)[0]
    flagged: list[tuple[int, str, str]] = []
    while pos + 24 <= len(data):
        if data[pos : pos + 4] == b"GRUP":
            gsz = struct.unpack_from("<I", data, pos + 4)[0]
            if data[pos + 8 : pos + 12] == b"MSWP":
                q = pos + 24
                end_g = pos + gsz
                while q + 24 <= end_g:
                    rt = data[q : q + 4]
                    if rt == b"GRUP":
                        q += struct.unpack_from("<I", data, q + 4)[0]
                        continue
                    sz, fl, fid = struct.unpack_from("<III", data, q + 4)
                    if fid in targets:
                        raw = data[q + 24 : q + 24 + sz]
                        if fl & 0x40000:
                            raw = zlib.decompress(raw[4:])
                        i = 0
                        edid = ""
                        snams: list[str] = []
                        while i + 6 <= len(raw):
                            st = raw[i : i + 4].decode("latin1")
                            ssz = struct.unpack_from("<H", raw, i + 4)[0]
                            i += 6
                            sv = raw[i : i + ssz]
                            i += ssz
                            if st == "EDID":
                                edid = sv.split(b"\x00")[0].decode("latin1", "ignore")
                            elif st == "SNAM":
                                snams.append(sv.split(b"\x00")[0].decode("latin1", "ignore"))
                        joined = f"{edid} {' '.join(snams)}".lower()
                        if any(tok in joined for tok in _BOSTON_FORBIDDEN_TOKENS):
                            flagged.append((fid, edid, ";".join(snams)))
                    q += 24 + sz
                break
            pos += gsz
        else:
            pos += 24 + struct.unpack_from("<I", data, pos + 4)[0]
    return flagged


def _heading_to_ce_rz_y_forward(theta: float) -> float:
    return (math.pi / 2.0 - theta) % (2.0 * math.pi)


def _local_to_world_xyz(
    cx: float,
    cy: float,
    cz: float,
    rz: float,
    lx: float,
    ly: float,
    lz: float,
) -> tuple[float, float, float]:
    wx, wy = _local_to_world_xy(cx, cy, rz, lx, ly)
    return wx, wy, cz + lz


def _pack_xbsd(x0: float, y0: float, z0: float, x1: float, y1: float, z1: float, slack: float, thickness: float) -> bytes:
    return struct.pack(
        "<5fI",
        slack,
        thickness,
        0.5 * (x1 - x0),
        0.5 * (y1 - y0),
        0.5 * (z1 - z0),
        0,
    )


def _is_clear_static(
    wx: float,
    wy: float,
    actor_xy: list[tuple[float, float]],
    min_actor: float = 540.0,
    plat_pad: float = 240.0,
    basin_pad: float = 300.0,
) -> bool:
    if max(abs(wx), abs(wy)) > 38400.0 or wx < coastline_x(wy) + 250.0:
        return False
    if math.hypot(wx - (-7150.0), wy - 32400.0) < 1200.0:
        return False
    nx0, nx1, ny0, ny1 = NECROPOLIS_BASIN_BOUNDS
    if (nx0 - basin_pad) <= wx <= (nx1 + basin_pad) and (ny0 - basin_pad) <= wy <= (ny1 + basin_pad):
        return False
    bx0, bx1, by0, by1 = BONEYARD_BASIN_BOUNDS
    if (bx0 - basin_pad) <= wx <= (bx1 + basin_pad) and (by0 - basin_pad) <= wy <= (by1 + basin_pad):
        return False
    for px, py, _pz, rf, _rb in LOCATION_PLATEAUS:
        if math.hypot(wx - px, wy - py) < rf + plat_pad:
            return False
    for ax, ay in actor_xy:
        if math.hypot(wx - ax, wy - ay) < min_actor:
            return False
    return True


def _dist_to_phase2_ground(wx: float, wy: float, z_eval: float, p2_pieces: list) -> float:
    best = 99999.0
    for p in p2_pieces:
        if p.category in ("viaduct", "bridge", "road", "canal", "aqueduct") or abs(p.wz - z_eval) < 350.0:
            d = math.hypot(wx - p.wx, wy - p.wy)
            if d < best:
                best = d
    return best


def _dist_to_heavy_phase2(wx: float, wy: float, p2_pieces: list) -> float:
    best = 99999.0
    for p in p2_pieces:
        if p.category in ("viaduct", "bridge", "canal", "aqueduct") or p.base_fid == STAT_GANTRY_LG02:
            d = math.hypot(wx - p.wx, wy - p.wy)
            if d < best:
                best = d
    return best


def _emit_powerlines(
    pieces: list[HorizonPiece],
    navm_cuts: list[tuple[float, float, float, float]],
    excl_zones: list[tuple[float, float, float]],
) -> None:
    """Emits the 3 high-voltage transmission corridors with wind-animated catenary BNDS splines."""
    big_exit_ins = ((-1080.0, 95.0, 3666.0), (1095.0, 95.0, 3666.0), (-1080.0, 95.0, 2894.0), (1095.0, 95.0, 2894.0))
    big_entry_ins = ((-1080.0, -85.0, 3666.0), (1095.0, -85.0, 3666.0), (-1080.0, -85.0, 2894.0), (1095.0, -85.0, 2894.0))
    small_ins = ((-370.0, -435.0, 1730.0), (372.0, -435.0, 1730.0), (-130.0, -420.0, 1480.0), (130.0, -420.0, 1480.0))

    big_legs = ((-494.0, -494.0), (494.0, -494.0), (-494.0, 494.0), (494.0, 494.0))
    small_legs = ((-229.0, -352.0), (229.0, -352.0), (-229.0, 302.0), (229.0, 302.0))

    for c_idx, pts in enumerate(POWERLINE_CORRIDORS):
        is_small = (c_idx == 2)
        legs = small_legs if is_small else big_legs
        tower_poses: list[tuple[float, float, float, float]] = []
        n_pts = len(pts)
        for i, (tx, ty) in enumerate(pts):
            if i == 0:
                dx, dy = pts[1][0] - tx, pts[1][1] - ty
            elif i == n_pts - 1:
                dx, dy = tx - pts[-2][0], ty - pts[-2][1]
            else:
                dx = pts[i + 1][0] - pts[i - 1][0]
                dy = pts[i + 1][1] - pts[i - 1][1]
            th = math.atan2(dy, dx)
            rz = _heading_to_ce_rz_y_forward(th)
            gc = global_california_height(tx, ty)
            g_legs = [
                global_california_height(*_local_to_world_xy(tx, ty, rz, lx, ly))
                for lx, ly in legs
            ]
            tz = max([gc] + g_legs) - (12.0 if is_small else 18.0)

            if is_small:
                base_fid = STAT_ELEC_TOWER_SMALL
                cut_r = 280.0
            elif c_idx == 0 and i == n_pts - 1:
                base_fid = STAT_ELEC_TOWER_GS02
                cut_r = 420.0
            elif (c_idx + i) % 2 == 1:
                base_fid = STAT_ELEC_TOWER_GS01
                cut_r = 420.0
            else:
                base_fid = STAT_ELEC_TOWER
                cut_r = 420.0

            pieces.append(HorizonPiece(base_fid, tx, ty, tz, 0.0, 0.0, rz, None, None, None, True, "powerline"))
            for (lx, ly), g_leg in zip(legs, g_legs):
                if (tz - g_leg) > 10.0:
                    lx_w, ly_w = _local_to_world_xy(tx, ty, rz, lx, ly)
                    pz = tz + 4.0
                    for _step_p in range(6):
                        pieces.append(
                            HorizonPiece(STAT_CONCRETE_PIER, lx_w, ly_w, pz, 0.0, 0.0, rz, None, None, None, False, "powerline")
                        )
                        if pz - 224.0 <= g_leg - 32.0:
                            break
                        pz -= 216.0
            navm_cuts.append((tx - cut_r, tx + cut_r, ty - cut_r, ty + cut_r))
            excl_zones.append((tx, ty, 750.0))
            tower_poses.append((tx, ty, tz, rz))

        for i in range(len(tower_poses) - 1):
            t0x, t0y, t0z, t0rz = tower_poses[i]
            t1x, t1y, t1z, t1rz = tower_poses[i + 1]
            ex_list = small_ins if is_small else big_exit_ins
            en_list = small_ins if is_small else big_entry_ins
            spline_fid = BNDS_WIRE_SPLINE if is_small else BNDS_TOWER_SPLINE
            slack, thick = (0.065, 8.0) if is_small else (0.068, 12.0)
            for (lx0, ly0, lz0), (lx1, ly1, lz1) in zip(ex_list, en_list):
                wx0, wy0, wz0 = _local_to_world_xyz(t0x, t0y, t0z, t0rz, lx0, ly0, lz0)
                wx1, wy1, wz1 = _local_to_world_xyz(t1x, t1y, t1z, t1rz, lx1, ly1, lz1)
                xbsd = _pack_xbsd(wx0, wy0, wz0, wx1, wy1, wz1, slack, thick)
                pieces.append(
                    HorizonPiece(
                        spline_fid,
                        0.5 * (wx0 + wx1),
                        0.5 * (wy0 + wy1),
                        0.5 * (wz0 + wz1),
                        0.0,
                        0.0,
                        0.0,
                        None,
                        None,
                        xbsd,
                        True,
                        "powerline",
                    )
                )

    # Collapsed terminal towers well clear of upright towers, highways, and Necropolis/Boneyard buildings
    for cfid, cx, cy, crz in (
        (STAT_ELEC_TOWER_GS03, 21600.0, -9800.0, 0.0),
        (STAT_ELEC_TOWER_GS04, -18800.0, -27200.0, 1.57),
    ):
        cz = global_california_height(cx, cy) - 28.0
        pieces.append(HorizonPiece(cfid, cx, cy, cz, 0.0, 0.0, crz, None, None, None, False, "powerline"))
        navm_cuts.append((cx - 420.0, cx + 420.0, cy - 420.0, cy + 420.0))
        excl_zones.append((cx, cy, 850.0))


def _emit_railway_and_train(
    pieces: list[HorizonPiece],
    navm_cuts: list[tuple[float, float, float, float]],
    excl_zones: list[tuple[float, float, float]],
    actor_xy: list[tuple[float, float]],
    p2_pieces: list,
) -> list[tuple[float, float]]:
    """Emits Southern Pacific railway, Arroyo trestle, depot/water tower, and derailed 8-car freight wreck."""
    rail_points: list[tuple[float, float]] = []

    # 1. Arroyo Railroad Trestle centered on Segment 3 at (5900.0, -9512.0)
    x3_0, y3_0 = RAILWAY_POLYLINE[3]
    x3_1, y3_1 = RAILWAY_POLYLINE[4]
    th_tr = math.atan2(y3_1 - y3_0, x3_1 - x3_0)
    ux_tr, uy_tr = math.cos(th_tr), math.sin(th_tr)
    rz_tr = _heading_to_ce_rz_y_forward(th_tr)
    cx_tr, cy_tr = RAILWAY_TRESTLE_CENTER

    zm_tr = global_california_height(cx_tr - 1024.0 * ux_tr, cy_tr - 1024.0 * uy_tr)
    zp_tr = global_california_height(cx_tr + 1024.0 * ux_tr, cy_tr + 1024.0 * uy_tr)
    z_bed_tr = global_california_height(cx_tr, cy_tr)
    z_trestle = max(zm_tr, zp_tr, z_bed_tr + 92.0) + 18.0

    for mod_fid, s_off in (
        (STAT_RR_BRIDGE_END_01, -1024.0),
        (STAT_RR_BRIDGE_MID_01, -512.0),
        (STAT_RR_BRIDGE_MID_02, 0.0),
        (STAT_RR_BRIDGE_MID_01, 512.0),
        (STAT_RR_BRIDGE_END_02, 1024.0),
    ):
        px, py = cx_tr + s_off * ux_tr, cy_tr + s_off * uy_tr
        pieces.append(HorizonPiece(mod_fid, px, py, z_trestle, 0.0, 0.0, rz_tr, None, None, None, False, "railway"))
        excl_zones.append((px, py, 560.0))
        rail_points.append((px, py))

    # Integrated stone pier cut on Mid02 (0.0)
    navm_cuts.append((cx_tr - 210.0, cx_tr + 210.0, cy_tr - 210.0, cy_tr + 210.0))

    # Trestle approach ramps at -1792.0u and +1792.0u
    for sign_r in (-1.0, 1.0):
        s_mid = sign_r * 1792.0
        s_out = sign_r * 2304.0
        rmx, rmy = cx_tr + s_mid * ux_tr, cy_tr + s_mid * uy_tr
        rox, roy = cx_tr + s_out * ux_tr, cy_tr + s_out * uy_tr
        z_out = global_california_height(rox, roy) + 18.0
        slope = (z_trestle - z_out) / 1024.0 if sign_r < 0 else (z_out - z_trestle) / 1024.0
        rx_r, ry_r = _pitch_angles_along_heading(ux_tr, uy_tr, slope)
        wz_r = 0.5 * (z_out + z_trestle)
        pieces.append(HorizonPiece(STAT_RR_TRACK_STRAIGHTS[0], rmx, rmy, wz_r, rx_r, ry_r, rz_tr, None, None, None, False, "railway"))
        excl_zones.append((rmx, rmy, 560.0))
        rail_points.append((rmx, rmy))

    # 2. Continuous RRTrackStr01..03 across the 5 railway segments (skipping trestle, Phase 2 road crossings & derailment gap)
    for seg_idx in range(len(RAILWAY_POLYLINE) - 1):
        ax, ay = RAILWAY_POLYLINE[seg_idx]
        bx, by = RAILWAY_POLYLINE[seg_idx + 1]
        seg_len = math.hypot(bx - ax, by - ay)
        ux, uy = (bx - ax) / seg_len, (by - ay) / seg_len
        th = math.atan2(uy, ux)
        rz = _heading_to_ce_rz_y_forward(th)

        n_tiles = max(1, int(round(seg_len / 1024.0)))
        step = seg_len / float(n_tiles)
        prev_kept = False
        prev_was_trestle = False
        prev_xy = (ax, ay)

        for ti in range(n_tiles):
            s_c = (ti + 0.5) * step
            wx = ax + s_c * ux
            wy = ay + s_c * uy
            gz_c = global_california_height(wx, wy)
            near_trestle = (seg_idx == 3 and math.hypot(wx - cx_tr, wy - cy_tr) < 2304.0)
            in_wreck_gap = (9300.0 <= wx <= 13200.0 and wy < -8800.0)
            near_p2 = _dist_to_phase2_ground(wx, wy, gz_c, p2_pieces) < 520.0
            near_actor = any(math.hypot(wx - ax_e, wy - ay_e) < 480.0 for ax_e, ay_e in actor_xy)

            if near_trestle:
                prev_kept = False
                prev_was_trestle = True
                prev_xy = (wx, wy)
                continue

            if in_wreck_gap or near_p2 or near_actor:
                if prev_kept and not prev_was_trestle:
                    # Cap the forward end facing into the break/road crossing
                    cx_e, cy_e = prev_xy[0] + 512.0 * ux, prev_xy[1] + 512.0 * uy
                    cz_e = global_california_height(cx_e, cy_e) + 12.0
                    rz_end = (rz + math.pi) % (2.0 * math.pi)
                    pieces.append(HorizonPiece(STAT_RR_END_DAMAGED_01, cx_e, cy_e, cz_e, 0.0, 0.0, rz_end, None, None, None, False, "railway"))
                prev_kept = False
                prev_was_trestle = False
                prev_xy = (wx, wy)
                continue

            if ti > 0 and not prev_kept and not prev_was_trestle:
                cx_s, cy_s = wx - 512.0 * ux, wy - 512.0 * uy
                cz_s = global_california_height(cx_s, cy_s) + 12.0
                pieces.append(HorizonPiece(STAT_RR_END_DAMAGED_02, cx_s, cy_s, cz_s, 0.0, 0.0, rz, None, None, None, False, "railway"))

            z0 = global_california_height(wx - 512.0 * ux, wy - 512.0 * uy)
            z1 = global_california_height(wx + 512.0 * ux, wy + 512.0 * uy)
            slope = max(-0.08, min(0.08, (z1 - z0) / 1024.0))
            rx, ry = _pitch_angles_along_heading(ux, uy, slope)
            wz = max(z0, z1, gz_c) + 16.0
            t_fid = STAT_RR_TRACK_STRAIGHTS[(seg_idx * 5 + ti) % len(STAT_RR_TRACK_STRAIGHTS)]
            pieces.append(HorizonPiece(t_fid, wx, wy, wz, rx, ry, rz, None, None, None, False, "railway"))
            excl_zones.append((wx, wy, 480.0))
            rail_points.append((wx, wy))
            prev_kept = True
            prev_was_trestle = False
            prev_xy = (wx, wy)

    # 3. Switching Tower & Railroad Water Tower near vertex (-1600.0, -5200.0), offset NE clear of rails
    x1, y1 = RAILWAY_POLYLINE[1]
    x2, y2 = RAILWAY_POLYLINE[2]
    d2_len = math.hypot(x2 - x1, y2 - y1)
    ux1, uy1 = (x2 - x1) / d2_len, (y2 - y1) / d2_len
    nx1, ny1 = -uy1, ux1  # Left / NE normal
    rz1 = _heading_to_ce_rz_y_forward(math.atan2(uy1, ux1))

    sw_x = x2 + 580.0 * nx1 - 180.0 * ux1
    sw_y = y2 + 580.0 * ny1 - 180.0 * uy1
    wt_x = x2 + 580.0 * nx1 + 360.0 * ux1
    wt_y = y2 + 580.0 * ny1 + 360.0 * uy1
    pieces.append(HorizonPiece(STAT_RR_SWITCH_TOWER, sw_x, sw_y, global_california_height(sw_x, sw_y) + 4.0, 0.0, 0.0, rz1, None, None, None, True, "railway"))
    pieces.append(HorizonPiece(STAT_RR_WATER_TOWER, wt_x, wt_y, global_california_height(wt_x, wt_y) + 4.0, 0.0, 0.0, rz1, None, None, None, True, "railway"))
    for dx_d, dy_d in ((sw_x, sw_y), (wt_x, wt_y)):
        navm_cuts.append((dx_d - 280.0, dx_d + 280.0, dy_d - 280.0, dy_d + 280.0))
        excl_zones.append((dx_d, dy_d, 850.0))

    # 4. Pre-War Derailed 8-Car Freight Train Wreck around (10800.0, -9400.0) -> intact eastbound tail on Seg 4
    # Broken twisted rails inside explosion gap [9600..11100]
    for br_i, (br_x, br_y, br_rz) in enumerate([
        (9850.0, -9380.0, 1.35),
        (10250.0, -9440.0, 1.82),
        (10680.0, -9390.0, 1.22),
        (11080.0, -9460.0, 2.05),
    ]):
        pieces.append(
            HorizonPiece(
                STAT_RR_TRACK_BROKEN[br_i % len(STAT_RR_TRACK_BROKEN)],
                br_x, br_y, global_california_height(br_x, br_y) + 12.0,
                0.08 * math.sin(br_i), -0.06, br_rz, None, None, None, False, "railway",
            )
        )

    # Locomotive TrainEngine01 driven off-rail into the desert dirt (Full LOD landmark)
    eng_x, eng_y = 9550.0, -9180.0
    pieces.append(
        HorizonPiece(STAT_TRAIN_ENGINE, eng_x, eng_y, global_california_height(eng_x, eng_y) - 14.0, 0.06, -0.08, 4.42, None, None, None, True, "railway")
    )
    navm_cuts.append(_rotated_aabb(eng_x, eng_y, 4.42, -170.0, 170.0, -720.0, 810.0))
    excl_zones.append((eng_x, eng_y, 1100.0))

    # Boxcar #1 jack-knifed off rails + fallen door & cargo crates
    bx1_x, bx1_y = 10720.0, -9240.0
    pieces.append(
        HorizonPiece(STAT_RR_BOXCAR_01, bx1_x, bx1_y, global_california_height(bx1_x, bx1_y) - 8.0, -0.05, 0.09, 5.08, None, None, None, False, "railway")
    )
    navm_cuts.append(_rotated_aabb(bx1_x, bx1_y, 5.08, -140.0, 140.0, -580.0, 580.0))
    excl_zones.append((bx1_x, bx1_y, 1100.0))

    door_x, door_y = 10760.0, -9010.0
    pieces.append(HorizonPiece(STAT_RR_BOXCAR_DOOR, door_x, door_y, global_california_height(door_x, door_y) + 109.0, 0.04, 1.55, 0.65, None, None, None, False, "railway"))
    cr1_x, cr1_y = 10880.0, -8580.0
    pieces.append(HorizonPiece(STAT_CRATE_ORANGE, cr1_x, cr1_y, global_california_height(cr1_x, cr1_y), 0.04, -0.05, 0.85, None, None, None, False, "railway"))
    cr2_x, cr2_y = 11420.0, -8860.0
    pieces.append(HorizonPiece(STAT_CRATE_YELLOW, cr2_x, cr2_y, global_california_height(cr2_x, cr2_y), 0.12, 0.06, 2.15, None, None, None, False, "railway"))

    # Flatcar #1 tilted off-track
    fl1_x, fl1_y = 11680.0, -9540.0
    pieces.append(
        HorizonPiece(STAT_RR_FLATCAR_02, fl1_x, fl1_y, global_california_height(fl1_x, fl1_y) - 6.0, 0.14, -0.04, 4.48, None, None, None, False, "railway")
    )
    navm_cuts.append(_rotated_aabb(fl1_x, fl1_y, 4.48, -135.0, 135.0, -580.0, 580.0))
    excl_zones.append((fl1_x, fl1_y, 1100.0))

    # Boxcar #2 overturned on its side as desert tactical cover
    bx2_x, bx2_y = 12550.0, -9120.0
    pieces.append(
        HorizonPiece(STAT_RR_BOXCAR_02, bx2_x, bx2_y, global_california_height(bx2_x, bx2_y) + 104.0, 0.03, 1.50, 4.82, None, None, None, False, "railway")
    )
    navm_cuts.append(_rotated_aabb(bx2_x, bx2_y, 4.82, -190.0, 190.0, -580.0, 580.0))
    excl_zones.append((bx2_x, bx2_y, 1100.0))

    # Re-railed Eastern Tail on Segment 4 (theta = 0.0 -> rz_east = pi/2)
    rz_east = math.pi / 2.0
    fl2_z = global_california_height(14200.0, -9400.0) + 18.0
    pieces.append(HorizonPiece(STAT_RR_FLATCAR_01, 14200.0, -9400.0, fl2_z, 0.0, 0.0, rz_east, None, None, None, False, "railway"))
    pieces.append(HorizonPiece(STAT_CRATE_BLUE, 13950.0, -9400.0, fl2_z + 82.0, 0.0, 0.0, rz_east, None, None, None, False, "railway"))
    pieces.append(HorizonPiece(STAT_CRATE_RED, 14450.0, -9400.0, fl2_z + 82.0, 0.0, 0.0, rz_east, None, None, None, False, "railway"))
    navm_cuts.append(_rotated_aabb(14200.0, -9400.0, rz_east, -135.0, 135.0, -580.0, 580.0))
    excl_zones.append((14200.0, -9400.0, 1100.0))

    bx3_z = global_california_height(15450.0, -9400.0) + 18.0
    pieces.append(HorizonPiece(STAT_RR_BOXCAR_01, 15450.0, -9400.0, bx3_z, 0.0, 0.0, rz_east, None, None, None, False, "railway"))
    pieces.append(HorizonPiece(STAT_RR_BOXCAR_DOOR, 15450.0, -9400.0, bx3_z, 0.0, 0.0, rz_east, None, None, None, False, "railway"))
    pieces.append(HorizonPiece(STAT_RR_BOXCAR_DOOR, 15450.0, -9400.0, bx3_z, 0.0, 0.0, (rz_east + math.pi) % (2.0 * math.pi), None, None, None, False, "railway"))
    navm_cuts.append(_rotated_aabb(15450.0, -9400.0, rz_east, -140.0, 140.0, -580.0, 580.0))
    excl_zones.append((15450.0, -9400.0, 1100.0))

    fl3_z = global_california_height(16680.0, -9400.0) + 18.0
    pieces.append(HorizonPiece(STAT_RR_FLATCAR_01, 16680.0, -9400.0, fl3_z, 0.0, 0.0, rz_east, None, None, None, False, "railway"))
    pieces.append(HorizonPiece(STAT_CRATE_GREEN, 16680.0, -9400.0, fl3_z + 82.0, 0.0, 0.0, rz_east, None, None, None, False, "railway"))
    navm_cuts.append(_rotated_aabb(16680.0, -9400.0, rz_east, -135.0, 135.0, -580.0, 580.0))
    excl_zones.append((16680.0, -9400.0, 1100.0))

    return rail_points


def _emit_billboards_and_gantries(
    pieces: list[HorizonPiece],
    navm_cuts: list[tuple[float, float, float, float]],
    excl_zones: list[tuple[float, float, float]],
    actor_xy: list[tuple[float, float]],
    p2_pieces: list,
    rail_points: list[tuple[float, float]],
) -> None:
    """Attaches green highway signs to existing LG02 gantries, adds 10 LG01 gantries & >= 18 billboards."""
    # 1. Attach 2 green highway signs to every existing Phase 2 HighwaySignPostLG02 (0x000A8C7E)
    for p2 in p2_pieces:
        if p2.base_fid == STAT_GANTRY_LG02:
            for sign_fid, lx_s in ((STAT_HW_SIGN_01, -416.0), (STAT_HW_SIGN_04, 416.0)):
                sx, sy, sz = _local_to_world_xyz(p2.wx, p2.wy, p2.wz, p2.rz, lx_s, 24.0, 600.0)
                pieces.append(
                    HorizonPiece(sign_fid, sx, sy, sz, p2.rx, p2.ry, p2.rz, None, None, None, False, "gantry")
                )

    placed_gantries: list[tuple[float, float]] = [(p2.wx, p2.wy) for p2 in p2_pieces if p2.base_fid == STAT_GANTRY_LG02]
    all_hor_xy: list[tuple[float, float]] = [(hp.wx, hp.wy) for hp in pieces]

    # 2. Place 10 single-arm HighwaySignPostLG01 (0x000A8C79) + HighwaySign03 (0x000A8C9E) along major highways
    gantry_corridor_indices = (1, 3, 4, 5, 8, 9, 10, 13, 15, 17, 18, 20)
    gantries_added = 0
    for c_idx in gantry_corridor_indices:
        if gantries_added >= 10:
            break
        sx0, sy0, sx1, sy1 = HIGHWAY_CORRIDORS[c_idx]
        L = math.hypot(sx1 - sx0, sy1 - sy0)
        ux, uy = (sx1 - sx0) / L, (sy1 - sy0) / L
        nx, ny = -uy, ux
        rz_road = _heading_to_ce_rz(math.atan2(uy, ux))
        rz_gantry = (rz_road + math.pi / 2.0) % (2.0 * math.pi)
        for frac in (0.35, 0.65, 0.50):
            gx = sx0 + (sx1 - sx0) * frac - 430.0 * nx
            gy = sy0 + (sy1 - sy0) * frac - 430.0 * ny
            if not _is_clear_static(gx, gy, actor_xy, min_actor=650.0, plat_pad=380.0):
                continue
            gz = global_california_height(gx, gy) + 4.0
            if _dist_to_phase2_ground(gx, gy, gz, p2_pieces) < 480.0:
                continue
            if any(math.hypot(gx - pgx, gy - pgy) < 3000.0 for pgx, pgy in placed_gantries):
                continue
            if any(math.hypot(gx - rx, gy - ry) < 600.0 for rx, ry in rail_points):
                continue
            if any(math.hypot(gx - hx, gy - hy) < 550.0 for hx, hy in all_hor_xy):
                continue
            pieces.append(HorizonPiece(STAT_GANTRY_LG01, gx, gy, gz, 0.0, 0.0, rz_gantry, None, None, None, False, "gantry"))
            sx_m, sy_m, sz_m = _local_to_world_xyz(gx, gy, gz, rz_gantry, 112.0, -32.0, 672.0)
            pieces.append(
                HorizonPiece(STAT_HW_SIGN_03, sx_m, sy_m, sz_m, 0.0, 0.0, (rz_gantry + math.pi) % (2.0 * math.pi), None, None, None, False, "gantry")
            )
            navm_cuts.append((gx - 120.0, gx + 120.0, gy - 120.0, gy + 120.0))
            excl_zones.append((gx, gy, 320.0))
            placed_gantries.append((gx, gy))
            all_hor_xy.append((gx, gy))
            gantries_added += 1
            break

    # 3. Curated Pre-War Roadside Billboards (>= 18, Full LOD, thematic per corridor)
    corridor_swaps: list[tuple[int, float, int, int | None]] = [
        (0,  0.45, STAT_BILLBOARD_01,     MSWP_VAULT_TEC),
        (1,  0.62, STAT_BILLBOARD_02,     MSWP_RED_ROCKET_1),
        (2,  0.48, STAT_BILLBOARD_PREWAR, None),
        (3,  0.42, STAT_BILLBOARD_01,     MSWP_LONE_WANDERER),
        (4,  0.55, STAT_BILLBOARD_02,     MSWP_VAULT_TEC),
        (5,  0.34, STAT_BILLBOARD_01,     MSWP_NUKA_3),
        (5,  0.68, STAT_BILLBOARD_02,     MSWP_SUPER_DUPER),
        (6,  0.46, STAT_BILLBOARD_01,     MSWP_PICKRUP),
        (7,  0.52, STAT_BILLBOARD_02,     MSWP_CHERRY_BOMB),
        (8,  0.50, STAT_BILLBOARD_01,     MSWP_MR_HANDY),
        (9,  0.38, STAT_BILLBOARD_02,     MSWP_RED_ROCKET_2),
        (10, 0.44, STAT_BILLBOARD_01,     MSWP_NUKA_4),
        (10, 0.72, STAT_BILLBOARD_PREWAR, None),
        (11, 0.50, STAT_BILLBOARD_02,     MSWP_UNSTOPPABLES),
        (12, 0.28, STAT_BILLBOARD_01,     MSWP_RED_ROCKET_4),
        (12, 0.48, STAT_BILLBOARD_02,     MSWP_CHERRY_BOMB),
        (12, 0.66, STAT_BILLBOARD_02,     MSWP_LONE_WANDERER),
        (13, 0.50, STAT_BILLBOARD_01,     MSWP_RED_ROCKET_1),
        (14, 0.35, STAT_BILLBOARD_01,     MSWP_MASS_FUSION),
        (14, 0.70, STAT_BILLBOARD_02,     MSWP_SUPER_DUPER),
        (15, 0.52, STAT_BILLBOARD_01,     MSWP_PICKRUP),
        (16, 0.26, STAT_BILLBOARD_02,     MSWP_VAULT_TEC),
        (16, 0.48, STAT_BILLBOARD_02,     MSWP_NUKA_5),
        (17, 0.50, STAT_BILLBOARD_01,     MSWP_NUKA_6),
        (18, 0.24, STAT_BILLBOARD_01,     MSWP_UNSTOPPABLES),
        (18, 0.42, STAT_BILLBOARD_02,     MSWP_MASS_FUSION),
        (18, 0.74, STAT_BILLBOARD_01,     MSWP_MR_HANDY),
        (19, 0.48, STAT_BILLBOARD_02,     MSWP_NUKA_7),
        (20, 0.52, STAT_BILLBOARD_01,     MSWP_NUKA_3),
    ]
    placed_bbs: list[tuple[float, float]] = []
    for idx_b, (c_idx, frac, bb_fid, mswp_fid) in enumerate(corridor_swaps):
        sx0, sy0, sx1, sy1 = HIGHWAY_CORRIDORS[c_idx]
        L = math.hypot(sx1 - sx0, sy1 - sy0)
        ux, uy = (sx1 - sx0) / L, (sy1 - sy0) / L
        nx, ny = -uy, ux
        th = math.atan2(uy, ux)
        side = 1.0 if (idx_b % 2 == 0) else -1.0

        chosen_bb: tuple[float, float, float, float] | None = None
        for frac_off in (0.0, -0.14, 0.14, -0.24, 0.24):
            frac_try = frac + frac_off
            if not (0.12 <= frac_try <= 0.88):
                continue
            for side_try in (side, -side):
                bx_t = sx0 + (sx1 - sx0) * frac_try + side_try * 1380.0 * nx
                by_t = sy0 + (sy1 - sy0) * frac_try + side_try * 1380.0 * ny
                if not _is_clear_static(bx_t, by_t, actor_xy, min_actor=750.0, plat_pad=900.0, basin_pad=1200.0):
                    continue
                if _dist_to_heavy_phase2(bx_t, by_t, p2_pieces) < 2100.0:
                    continue
                gz_t = global_california_height(bx_t, by_t)
                if _dist_to_phase2_ground(bx_t, by_t, gz_t, p2_pieces) < 1050.0:
                    continue
                if any(math.hypot(bx_t - rx, by_t - ry) < 900.0 for rx, ry in rail_points):
                    continue
                if any(math.hypot(bx_t - hx, by_t - hy) < 950.0 for hx, hy in all_hor_xy):
                    continue
                if any(math.hypot(bx_t - pbx, by_t - pby) < 1600.0 for pbx, pby in placed_bbs):
                    continue
                chosen_bb = (bx_t, by_t, gz_t, side_try)
                break
            if chosen_bb is not None:
                break

        if chosen_bb is None:
            continue

        bx, by, gz, side = chosen_bb
        # Billboard front (+Y / -Y) angled ~25 deg toward road travelers
        yaw_face = (_heading_to_ce_rz_y_forward(th) + (0.44 if side > 0 else math.pi - 0.44)) % (2.0 * math.pi)
        lx0, ly0 = _local_to_world_xy(bx, by, yaw_face, -720.0, 0.0)
        lx1, ly1 = _local_to_world_xy(bx, by, yaw_face, 720.0, 0.0)
        gz_min = min(gz, global_california_height(lx0, ly0), global_california_height(lx1, ly1))
        z_off = 760.0 if bb_fid == STAT_BILLBOARD_01 else 1290.0
        pieces.append(
            HorizonPiece(bb_fid, bx, by, gz_min + z_off, 0.0, 0.0, yaw_face, None, mswp_fid, None, True, "billboard")
        )
        navm_cuts.append((bx - 210.0, bx + 210.0, by - 210.0, by + 210.0))
        excl_zones.append((bx, by, 580.0))
        placed_bbs.append((bx, by))
        all_hor_xy.append((bx, by))


def _emit_biome_cliffs(
    pieces: list[HorizonPiece],
    navm_cuts: list[tuple[float, float, float, float]],
    excl_zones: list[tuple[float, float, float]],
    actor_xy: list[tuple[float, float]],
    p2_pieces: list,
    rail_points: list[tuple[float, float]],
) -> None:
    """Places ~36 Havok-solid closed/deep-skirt macro cliffs & sea stacks grounded via 4-corner min height."""
    candidates: list[tuple[int, float, float, float, float]] = [
        # 1. Pacific Coast Sea Stacks & Coastal Headland Stacks (8)
        (STAT_SEASTACK_01, coastline_x(27000.0) + 280.0, 27000.0, 0.35, 1.00),
        (STAT_SEASTACK_02, coastline_x(19500.0) + 320.0, 19500.0, 1.40, 1.00),
        (STAT_SEASTACK_03, coastline_x(11500.0) + 260.0, 11500.0, 2.55, 1.00),
        (STAT_SEASTACK_01, coastline_x(-2000.0) + 310.0, -2000.0, 4.10, 1.00),
        (STAT_SEASTACK_02, coastline_x(-12500.0) + 290.0, -12500.0, 0.85, 1.00),
        (STAT_SEASTACK_03, coastline_x(-22000.0) + 340.0, -22000.0, 3.25, 1.00),
        (STAT_SEASTACK_01, coastline_x(23500.0) + 1850.0, 23500.0, 1.57, 0.85),
        (STAT_SEASTACK_02, coastline_x(-8500.0) + 1950.0, -8500.0, 4.71, 0.85),
        # 2. High Sierra Alpine Outcrops (7, closed RockGSL01 & deep-skirt RockCliffGS*)
        (STAT_CLIFF_GS_L01, -23500.0, 36800.0, 0.70, 1.25),
        (STAT_CLIFF_GS_02, -13800.0, 36600.0, 2.20, 0.90),
        (STAT_CLIFF_GS_CRATER_01, -4800.0, 37200.0, 4.05, 0.85),
        (STAT_CLIFF_GS_L01, 4200.0, 36800.0, 5.15, 1.25),
        (STAT_CLIFF_GS_02, -10800.0, 22200.0, 1.25, 0.85),
        (STAT_CLIFF_GS_L01, -11200.0, 10200.0, 3.60, 1.20),
        (STAT_CLIFF_GS_02, -9600.0, -1800.0, 5.40, 0.85),
        # 3. Mojave & Panamint Mesa Outcrops (7)
        (STAT_CLIFF_GS_CRATER_01, 12200.0, 37000.0, 1.05, 0.85),
        (STAT_CLIFF_GS_CRATER_02, 21500.0, 36500.0, 2.85, 0.90),
        (STAT_CLIFF_GS_02, 33800.0, 33500.0, 4.30, 0.90),
        (STAT_CLIFF_GS_L01, 29500.0, 19800.0, 0.55, 1.25),
        (STAT_CLIFF_GS_02, 26500.0, 10500.0, 3.85, 0.90),
        (STAT_CLIFF_GS_CRATER_01, 17200.0, 25500.0, 1.95, 0.85),
        (STAT_CLIFF_GS_L01, 14800.0, 9200.0, 5.70, 1.20),
        # 4. Bakersfield / Necropolis Scorched Outer Outcrops (6)
        (STAT_CLIFF_GS_CRATER_01, 21500.0, 2200.0, 1.35, 0.90),
        (STAT_CLIFF_GS_02, 23200.0, 2600.0, 4.45, 0.90),
        (STAT_CLIFF_GS_CRATER_02, 36900.0, -3500.0, 2.15, 0.90),
        (STAT_CLIFF_GS_02, 36900.0, -11500.0, 5.20, 0.90),
        (STAT_CLIFF_GS_CRATER_01, 26800.0, -16200.0, 0.75, 0.90),
        (STAT_CLIFF_GS_02, 34200.0, -15800.0, 3.30, 0.90),
        # 5. The Glow Vitrified Crater Rim Outcrops (8)
        (STAT_CLIFF_GS_CRATER_01, 25400.0, -25800.0, 0.90, 0.85),
        (STAT_CLIFF_GS_CRATER_02, 36800.0, -25600.0, 2.40, 0.85),
        (STAT_CLIFF_GS_02, 37600.0, -31500.0, 4.00, 0.95),
        (STAT_CLIFF_GS_CRATER_01, 24200.0, -31200.0, 5.45, 0.85),
        (STAT_CLIFF_GS_CRATER_02, 26500.0, -37200.0, 1.65, 0.85),
        (STAT_CLIFF_GS_02, 36500.0, -37200.0, 3.10, 0.95),
        (STAT_CLIFF_GS_CRATER_01, 31500.0, -24800.0, 4.85, 0.85),
        (STAT_CLIFF_GS_02, 23200.0, -21200.0, 0.45, 0.95),
    ]
    all_existing_xy = [(hp.wx, hp.wy) for hp in pieces]
    for fid, cx, cy, rz, scl in candidates:
        if max(abs(cx), abs(cy)) > 38400.0:
            continue
        if highway_proximity(cx, cy) > 0.01 or arroyo_proximity(cx, cy) > 0.25:
            continue
        if not _is_clear_static(cx, cy, actor_xy, min_actor=900.0, plat_pad=550.0):
            continue
        gz = global_california_height(cx, cy)
        r_chk = 700.0 * scl
        corners_gz = [gz] + [
            global_california_height(*_local_to_world_xy(cx, cy, rz, ox, oy))
            for ox, oy in ((-r_chk, -r_chk), (r_chk, -r_chk), (-r_chk, r_chk), (r_chk, r_chk))
        ]
        min_corner_gz = min(corners_gz)
        if max(corners_gz) - min_corner_gz > 520.0:
            continue
        if _dist_to_phase2_ground(cx, cy, gz, p2_pieces) < 850.0:
            continue
        if any(math.hypot(cx - rx, cy - ry) < 850.0 for rx, ry in rail_points):
            continue
        if any(math.hypot(cx - hx, cy - hy) < 950.0 for hx, hy in all_existing_xy):
            continue
        sink = 140.0 if fid == STAT_CLIFF_GS_L01 else 120.0
        pieces.append(
            HorizonPiece(fid, cx, cy, min_corner_gz - sink * scl, 0.0, 0.0, rz, None if scl == 1.0 else scl, None, None, True, "biome_cliff")
        )
        cut_half = 680.0 * scl
        navm_cuts.append((cx - cut_half, cx + cut_half, cy - cut_half, cy + cut_half))
        excl_zones.append((cx, cy, 900.0 * scl))
        all_existing_xy.append((cx, cy))


def generate_phase3_horizon_infrastructure(
    actor_xy_list: list[tuple[float, float]] | None = None,
    phase2_pieces: list | None = None,
) -> tuple[list[HorizonPiece], list[tuple[float, float, float, float]], list[tuple[float, float, float]]]:
    """
    Generates all Phase 3 horizon landmarks and regional biome geological outcrops for WRLD 0x01003400:
      returns (pieces, navm_cut_boxes, exclusion_zones)
    """
    actor_xy = list(actor_xy_list) if actor_xy_list is not None else []
    p2 = list(phase2_pieces) if phase2_pieces is not None else []
    pieces: list[HorizonPiece] = []
    navm_cuts: list[tuple[float, float, float, float]] = []
    excl_zones: list[tuple[float, float, float]] = []

    _emit_powerlines(pieces, navm_cuts, excl_zones)
    rail_points = _emit_railway_and_train(pieces, navm_cuts, excl_zones, actor_xy, p2)
    _emit_billboards_and_gantries(pieces, navm_cuts, excl_zones, actor_xy, p2, rail_points)
    _emit_biome_cliffs(pieces, navm_cuts, excl_zones, actor_xy, p2, rail_points)

    return pieces, navm_cuts, excl_zones


def verify_biomes_and_horizon() -> None:
    from v13_civil_engineering import generate_phase2_civil_engineering

    p2_pieces, _, _, _ = generate_phase2_civil_engineering()
    pieces, navm_cuts, excl_zones = generate_phase3_horizon_infrastructure(None, p2_pieces)
    counts: dict[str, int] = {}
    for p in pieces:
        counts[p.category] = counts.get(p.category, 0) + 1
        assert -39200.0 <= p.wx <= 39200.0 and -39200.0 <= p.wy <= 39200.0, f"Out of playable border bounds: {p}"
        if math.hypot(p.wx - (-7550.0), p.wy - 32200.0) < 700.0:
            raise AssertionError(f"Phase 3 piece encroaches Sunset exit corridor: {p}")

    assert counts.get("powerline", 0) >= 85, f"Insufficient powerline pieces: {counts}"
    assert counts.get("railway", 0) >= 55, f"Insufficient railway pieces: {counts}"
    assert counts.get("billboard", 0) >= 18, f"Insufficient billboards: {counts}"
    assert counts.get("gantry", 0) >= 24, f"Insufficient gantries/signs: {counts}"
    assert counts.get("biome_cliff", 0) >= 24, f"Insufficient biome cliffs: {counts}"
    for p in pieces:
        if p.category == "billboard":
            d_heavy = _dist_to_heavy_phase2(p.wx, p.wy, p2_pieces)
            assert d_heavy >= 2100.0, f"Billboard too close ({d_heavy:.1f}u) to heavy Phase 2 structure: {p}"

    # Verify all 7 biome/sub-biome regions resolve to distinct rock+shrub palettes
    biome_samples = [
        ("PACIFIC_COAST", (-29500.0, 5000.0)),
        ("SIERRA_ALPINE", (-5000.0, 29000.0)),
        ("MOJAVE_MESAS", (22000.0, 22000.0)),
        ("CENTRAL_VALLEY", (1000.0, 1000.0)),
        ("NECROPOLIS_SCORCHED", (27000.0, -5000.0)),
        ("BONEYARD_URBAN", (-6000.0, -32000.0)),
        ("GLOW_RADIATED", (28000.0, -28000.0)),
    ]
    seen_palettes: set[tuple[tuple[int, ...], tuple[int, ...]]] = set()
    for expected_b, (bx, by) in biome_samples:
        got_b = classify_california_biome(bx, by)
        assert got_b == expected_b, f"Biome mismatch at ({bx},{by}): expected {expected_b}, got {got_b}"
        r_pal, s_pal, _t_pal, _d_pal = get_biome_palette(bx, by)
        assert (r_pal, s_pal) not in seen_palettes, f"Duplicate biome palette for {expected_b}"
        seen_palettes.add((r_pal, s_pal))

    print(
        f"[OK] v13_biomes_and_horizon verified: {len(pieces)} pieces "
        f"(powerline={counts['powerline']}, railway={counts['railway']}, billboard={counts['billboard']}, "
        f"gantry={counts['gantry']}, biome_cliff={counts['biome_cliff']}), "
        f"7 disjoint regional biome palettes, {len(navm_cuts)} cut boxes, {len(excl_zones)} exclusion zones."
    )


if __name__ == "__main__":
    verify_biomes_and_horizon()
