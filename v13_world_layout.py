# -*- coding: utf-8 -*-
"""
Single Source of Truth for the Expanded 20x20 Southern California (2161) Open Worldspace
(`WRLD 0x01003400`, `cx, cy in [-10..+9]`, `400` LAND/NAVM cells, `[-40960..+40960]` = 81,920 x 81,920 units).

Used by:
  - `build_cronicas_refugio_13.py` (WRLD, LAND, NAVM, NAVI, persistent doors/markers/actors, scenery)
  - `generate_v13_worldmap_dds.py` (Spanish 2048x2048 BC1 Pip-Boy 2000 World Map)
  - `edition_en/generate_v13_textures_en.py` (English 2048x2048 BC1 Pip-Boy 2000 World Map)
  - `audit_qa_cronicas_refugio_13.py` & `verify_v13_mod.py` (Automated QA & worldspace invariants)
"""

from __future__ import annotations

import math

CELL_MIN: int = -10
CELL_MAX: int = 9  # inclusive -> 20 x 20 = 400 exterior cells
CELL_STRIDE: int = CELL_MAX - CELL_MIN + 1  # 20
TOTAL_EXT_CELLS: int = CELL_STRIDE * CELL_STRIDE  # 400

WORLD_MIN: float = CELL_MIN * 4096.0          # -40960.0
WORLD_MAX: float = (CELL_MAX + 1) * 4096.0    # +40960.0
WORLD_SPAN: float = WORLD_MAX - WORLD_MIN     # 81920.0

MAP_MIN: float = WORLD_MIN
MAP_MAX: float = WORLD_MAX
MAP_SPAN: float = WORLD_SPAN

# Vanilla Fallout 4 16-byte .LOD header (<hhIII = minX, minY, stride, minLvl, maxLvl)
# Aligned to minLvl=4 and covering [-12 .. +19], enclosing all 400 cells [-10 .. +9].
LOD_SETTINGS_TUPLE: tuple[int, int, int, int, int] = (-12, -12, 32, 4, 32)

# Verified collision-free FormID blocks in Vault13Chronicles.esp for the 400-cell grid:
# Cell (0, 0) keeps its legacy FormID 0x01003402 (`V13SouthernCaliforniaSyncCell`).
EXT_CELL_FID_BASE: int = 0x010C0000  # 0x010C0000 .. 0x010C018F
EXT_LAND_FID_BASE: int = 0x010C1000  # 0x010C1000 .. 0x010C118F
EXT_NAVM_FID_BASE: int = 0x010C2000  # 0x010C2000 .. 0x010C218F

# 24x24 Visual Outer Skirt Ring ([-12..+11], 576 total LAND/CELL records, fits LOD_SETTINGS_TUPLE)
SKIRT_CELL_MIN: int = -12
SKIRT_CELL_MAX: int = 11  # inclusive -> 24 x 24 = 576 cells ([-49152 .. +49152])
SKIRT_CELL_STRIDE: int = SKIRT_CELL_MAX - SKIRT_CELL_MIN + 1  # 24
TOTAL_LAND_CELLS: int = SKIRT_CELL_STRIDE * SKIRT_CELL_STRIDE  # 576
BORDER_LIMIT: float = 39200.0
BORDER_REGN_FID: int = 0x010033FE
SKIRT_CELL_FID_BASE: int = 0x010C3000  # 0x010C3000 .. 0x010C323F (skirt subset only)
SKIRT_LAND_FID_BASE: int = 0x010C4000  # 0x010C4000 .. 0x010C423F (skirt subset only)


def _smoothstep(edge0: float, edge1: float, x: float) -> float:
    if x <= edge0:
        return 0.0
    if x >= edge1:
        return 1.0
    t = (x - edge0) / (edge1 - edge0)
    return t * t * (3.0 - 2.0 * t)


def cell_grid_index(cx: int, cy: int) -> int:
    assert CELL_MIN <= cx <= CELL_MAX and CELL_MIN <= cy <= CELL_MAX, f"Out of 20x20 bounds: ({cx}, {cy})"
    return (cy - CELL_MIN) * CELL_STRIDE + (cx - CELL_MIN)


def is_playable_ext_cell(cx: int, cy: int) -> bool:
    return CELL_MIN <= cx <= CELL_MAX and CELL_MIN <= cy <= CELL_MAX


def skirt_grid_index(cx: int, cy: int) -> int:
    assert SKIRT_CELL_MIN <= cx <= SKIRT_CELL_MAX and SKIRT_CELL_MIN <= cy <= SKIRT_CELL_MAX, (
        f"Out of 24x24 skirt bounds: ({cx}, {cy})"
    )
    return (cy - SKIRT_CELL_MIN) * SKIRT_CELL_STRIDE + (cx - SKIRT_CELL_MIN)


def ext_cell_fid(cx: int, cy: int) -> int:
    if cx == 0 and cy == 0:
        return 0x01003402
    return EXT_CELL_FID_BASE + cell_grid_index(cx, cy)


def ext_land_fid(cx: int, cy: int) -> int:
    return EXT_LAND_FID_BASE + cell_grid_index(cx, cy)


def ext_navm_fid(cx: int, cy: int) -> int:
    return EXT_NAVM_FID_BASE + cell_grid_index(cx, cy)


def any_ext_cell_fid(cx: int, cy: int) -> int:
    if is_playable_ext_cell(cx, cy):
        return ext_cell_fid(cx, cy)
    return SKIRT_CELL_FID_BASE + skirt_grid_index(cx, cy)


def any_ext_land_fid(cx: int, cy: int) -> int:
    if is_playable_ext_cell(cx, cy):
        return ext_land_fid(cx, cy)
    return SKIRT_LAND_FID_BASE + skirt_grid_index(cx, cy)


def world_to_cell(wx: float, wy: float) -> tuple[int, int]:
    cx = max(CELL_MIN, min(CELL_MAX, int(math.floor(wx / 4096.0))))
    cy = max(CELL_MIN, min(CELL_MAX, int(math.floor(wy / 4096.0))))
    return cx, cy


def world_to_px(wx: float, wy: float, size: int = 2048) -> tuple[float, float]:
    u = (wx - MAP_MIN) / MAP_SPAN
    v = (MAP_MAX - wy) / MAP_SPAN
    return (u * size, v * size)


def px_to_world(px: float, py: float, size: int = 2048) -> tuple[float, float]:
    wx = MAP_MIN + (px / size) * MAP_SPAN
    wy = MAP_MAX - (py / size) * MAP_SPAN
    return (wx, wy)


def world_to_map_pixel(wx: float, wy: float, size: int = 2048) -> tuple[int, int]:
    px, py = world_to_px(wx, wy, size)
    return max(0, min(size - 1, int(round(px)))), max(0, min(size - 1, int(round(py))))


def coastline_x(wy: float) -> float:
    """
    Pacific Ocean coastline along the western edge of Southern California:
    curves smoothly from X ≈ -38,600 in the Northwest (Monterey/Mariposa coast)
    to X ≈ -25,400 in the Southwest (Santa Monica Bay / LA Boneyard coast).
    Water plane sits at XCLW = -20.0.
    """
    t = max(0.0, min(1.0, (WORLD_MAX - wy) / WORLD_SPAN))
    ripple = 650.0 * math.sin(wy / 5200.0 + 0.6) + 320.0 * math.cos(wy / 2700.0 - 0.3)
    return -38600.0 + 13200.0 * (t ** 1.35) + ripple


# Canonical 1997 Southern California Location Anchors:
# key -> (ax, ay, az, r_flat, r_blend, kind)
# Every az is an exact multiple of 8.0 (Creation Engine VHGT step) and matches the original Z height!
V13_WORLD_ANCHORS: dict[str, tuple[float, float, float, float, float, str]] = {
    # NW Military & Sci-Fi Sector
    "MARIPOSA":         (-31000.0,  31000.0, 280.0, 2600.0, 4600.0, "dungeon"),
    "TARDIS":           (-31500.0,  16500.0, 160.0, 1200.0, 2400.0, "special"),
    "ALIEN_SHIP":       (-20000.0,  19500.0, 160.0, 1400.0, 2600.0, "special"),

    # North-Central Sierra Nevada (Mount Whitney)
    "TEMPORAL_BRIDGE":  (-18000.0,  33500.0, 320.0, 1500.0, 2800.0, "settlement"),
    "VAULT_13":         ( -7000.0,  33000.0, 320.0, 2200.0, 4200.0, "settlement"),

    # NE Arid Plains — Expanded Shady Sands, Raiders, Khans & Vault 15
    "SHADY_SANDS":      (  6500.0,  23500.0, 160.0, 3800.0, 5800.0, "settlement"),
    "RADSCORPION_LAIR": ( 16000.0,  34500.0, 160.0, 1600.0, 3000.0, "hostile"),
    "PETROX_CAMP":      ( 26500.0,  33500.0, 200.0, 2000.0, 3600.0, "hostile"),
    "TOLAN_STRONGHOLD": ( 35000.0,  24500.0, 200.0, 1800.0, 3200.0, "hostile"),
    "DIANA_PASS":       ( 21500.0,  18500.0, 200.0, 1400.0, 2600.0, "settlement"),
    "VAULT_15":         ( 33500.0,  13500.0, 240.0, 2000.0, 3600.0, "dungeon"),

    # Central Valley — Expanded Junktown, Gizmo's District, Skulz, Irwin's Farm, Bob's & Patrick
    "JUNKTOWN":         (  7500.0,   5500.0,  80.0, 4300.0, 6200.0, "settlement"),
    "BOBS_CAR_MART":    ( 20500.0,   5000.0,  80.0, 1500.0, 2800.0, "special"),
    "PATRICK_CELT":     (  5500.0,  -4800.0,  80.0, 1200.0, 2400.0, "special"),
    "GIZMO_DISTRICT":   ( -4000.0,   2000.0,  80.0, 2200.0, 3800.0, "settlement"),
    "KENJI_HIDEOUT":    ( -5500.0,  13000.0,  80.0, 1500.0, 2800.0, "hostile"),
    "IRWIN_FARM":       (-18500.0,   6500.0,  80.0, 1600.0, 3000.0, "hostile"),

    # West-Central Foothills — Lost Hills (Brotherhood of Steel)
    "LOST_HILLS":       (-24500.0,  -7500.0, 120.0, 2600.0, 4600.0, "settlement"),

    # South-Central Merchant Crossroads — Expanded Hub, Missing Caravans & Nuka-Cola Wreck
    "THE_HUB":          ( -3500.0, -13500.0,  80.0, 3800.0, 5800.0, "settlement"),
    "CARAVAN_PASS":     (-15000.0, -18500.0,  96.0, 1600.0, 3000.0, "hostile"),
    "NUKA_TRUCK":       ( 10500.0, -15500.0,  48.0, 1400.0, 2600.0, "special"),

    # Eastern Ruined City Basin — Expanded Necropolis (Bakersfield / Vault 12, Z = 0.0)
    "NECROPOLIS_WATERSHED":   ( 29000.0,  -2000.0,   0.0, 2200.0, 4000.0, "dungeon"),
    "NECROPOLIS_UNDERGROUND": ( 28000.0,  -8000.0,   0.0, 2200.0, 4000.0, "dungeon"),
    "NECROPOLIS_HALL_DEAD":   ( 33500.0,  -7000.0,   0.0, 2200.0, 4000.0, "dungeon"),
    "NECROPOLIS_SEWERS":      ( 25500.0, -11500.0,   0.0, 2200.0, 4000.0, "dungeon"),

    # SW Coastal Ruins — Expanded LA Boneyard (La Catedral, Adytum/Gun Runners/Followers, Mother Deathclaw)
    "CATHEDRAL":        (-19500.0, -31500.0,  40.0, 3200.0, 5200.0, "dungeon"),
    "ADYTUM_BONEYARD":  ( -5600.0, -32200.0,  40.0, 3600.0, 5600.0, "settlement"),
    "MOTHER_DEATHCLAW": (  8500.0, -28000.0,  40.0, 2200.0, 3800.0, "hostile"),

    # SE Radioactive Wasteland — Canonical 1997 Position of The Glow (West Tek) & Godzilla Footprint
    "GODZILLA_FOOTPRINT": ( 20000.0, -33500.0, 160.0, 1600.0, 3000.0, "special"),
    "THE_GLOW":           ( 31500.0, -31500.0, 120.0, 2600.0, 4800.0, "hostile"),
}

# Scenic Roadside Waystation pads (Red Rocket / Drumlin Diner / Caravan Stops) along major highways
EXTRA_HIGHWAY_PLATEAUS: list[tuple[float, float, float, float, float]] = [
    (  -500.0,  28500.0, 240.0, 1200.0, 2400.0),  # Sierra Nevada Pass Red Rocket (between Vault 13 & Shady Sands)
    ( 14000.0,   5200.0,  80.0, 1200.0, 2400.0),  # Central Valley Service Station (between Junktown & Bob's)
    (-22500.0,   1200.0, 120.0, 1200.0, 2400.0),  # Western Highway Drumlin Diner (between Irwin's Farm & Lost Hills)
    (  2800.0, -13500.0,  80.0, 1400.0, 2600.0),  # Hub Old Town East Lockup (Initiate Lorenzo captive shack)
    (  1800.0, -29800.0,  40.0, 1500.0, 2800.0),  # East LA Ruined Suburb (between Adytum & Mother Deathclaw)
    (-26500.0,  23500.0, 240.0, 1200.0, 2200.0),  # 1. NW Mariposa Approach Homestead
    (-14500.0,  25500.0, 440.0, 1200.0, 2200.0),  # 2. High Sierra Prospectors Cabin
    ( 12500.0,  28500.0, 200.0, 1200.0, 2200.0),  # 3. NE Shady-Petrox Ridge Outpost
    ( 28500.0,  27500.0, 256.0, 1200.0, 2200.0),  # 4. Mojave Ridge Ruined Homestead
    (-11500.0,  18500.0, 392.0, 1200.0, 2200.0),  # 5. West Sierra Foothills Diner
    ( 15500.0,  12500.0, 136.0, 1200.0, 2200.0),  # 6. East Junktown-Vault 15 Red Rocket
    (-27500.0,  10500.0, 272.0, 1200.0, 2200.0),  # 7. Coastal Ridge Homestead
    (-12500.0,   -500.0, 128.0, 1200.0, 2200.0),  # 8. Central Crossroads Red Rocket
    ( 13500.0,  -4500.0,  88.0, 1200.0, 2200.0),  # 9. Bakersfield Approach Homestead
    ( 20500.0,  -6500.0,  72.0, 1200.0, 2200.0),  # 10. West Necropolis Super Duper Mart
    (-24500.0, -19500.0, 144.0, 1200.0, 2200.0),  # 11. Coastal Highway Diner (Lost Hills -> Cathedral)
    (-11500.0, -26500.0, 208.0, 1200.0, 2200.0),  # 12. North Boneyard Ridge Cabin
    (  3500.0, -21500.0, 200.0, 1200.0, 2200.0),  # 13. Hub-Adytum Caravan Rest Stop
    ( 17500.0, -21500.0,  96.0, 1200.0, 2200.0),  # 14. SE Desert Red Rocket & Homestead
    ( 29500.0, -20500.0,  96.0, 1200.0, 2200.0),  # 15. South Necropolis Waystation
    ( 14500.0, -33500.0,  96.0, 1200.0, 2200.0),  # 16. Southern Glow Trail Cabin
]

# Micro-plateaus guaranteeing exact flat terrain for objective sites & the 5 Canonical Desert Encounters
EXTRA_MICRO_PLATEAUS: list[tuple[float, float, float, float, float]] = [
    ( 31500.0, -33000.0, 120.0, 1650.0, 2650.0),  # Explanada Sur de El Resplandor / Escotilla West Tek
    ( -5460.0,  12880.0,  80.0, 2050.0, 3050.0),  # Explanada Guarida de los Skulz (Kenji)
    ( 28520.0,   4580.0, 112.0,  420.0, 1200.0),  # Encuentro Desierto 1: Altar Víboras vs Chacales
    (-11460.0, -23480.0, 144.0,  420.0, 1200.0),  # Encuentro Desierto 2: Peregrinos Malachi y Miriam
    (-24460.0,  10540.0, 184.0,  380.0, 1100.0),  # Encuentro Desierto 3A: Ranger Ezequiel
    (-26220.0,  12260.0, 176.0,  420.0, 1150.0),  # Encuentro Desierto 3B: Convoy Esclavista de la Unidad
    (-11560.0,  -5500.0, 112.0,  380.0, 1100.0),  # Encuentro Desierto 4A: Caravana de Trent
    (-13300.0,  -3800.0, 136.0,  320.0,  960.0),  # Encuentro Desierto 4B: Nocturno Emboscador
    (-30760.0,   2500.0,  96.0,  420.0, 1100.0),  # Encuentro Desierto 5: Viejo Pescador del Pacífico y Billy
]

# Combined list of (px, py, pz, r_flat, r_blend) plateaus for heightfield generation
LOCATION_PLATEAUS: list[tuple[float, float, float, float, float]] = [
    (ax, ay, az, rf, rb)
    for k, (ax, ay, az, rf, rb, _kind) in V13_WORLD_ANCHORS.items()
    if not k.startswith("NECROPOLIS_")
] + EXTRA_HIGHWAY_PLATEAUS + EXTRA_MICRO_PLATEAUS

# Bakersfield / Necropolis flat urban basin rectangle (X in [23000..36000], Y in [-14000..+500], Z = 0.0)
NECROPOLIS_BASIN_BOUNDS: tuple[float, float, float, float] = (23000.0, 36000.0, -14000.0, 500.0)
BONEYARD_BASIN_BOUNDS: tuple[float, float, float, float] = (-9800.0, 3900.0, -37000.0, -29000.0)

# Pre-War Highways & Caravan Corridors across 20x20 Southern California (2161)
HIGHWAY_CORRIDORS: list[tuple[float, float, float, float]] = [
    (-18000.0, 33500.0, -7000.0, 33000.0),
    (-7000.0, 33000.0, -500.0, 28500.0),
    (-500.0, 28500.0, 6500.0, 23500.0),
    (6500.0, 23500.0, 21500.0, 18500.0),
    (21500.0, 18500.0, 33500.0, 13500.0),
    (6500.0, 23500.0, 7500.0, 5500.0),
    (7500.0, 5500.0, 20500.0, 5000.0),
    (20500.0, 5000.0, 29000.0, -2000.0),
    (7500.0, 5500.0, 5500.0, -4800.0),
    (5500.0, -4800.0, -3500.0, -13500.0),
    (-3500.0, -13500.0, -5600.0, -32200.0),
    (-5600.0, -32200.0, -19500.0, -31500.0),
    (-31000.0, 31000.0, -22500.0, 1200.0),
    (-22500.0, 1200.0, -24500.0, -7500.0),
    (-24500.0, -7500.0, -19500.0, -31500.0),
    (-24500.0, -7500.0, -3500.0, -13500.0),
    (-3500.0, -13500.0, 10500.0, -15500.0),
    (10500.0, -15500.0, 25500.0, -11500.0),
    (25500.0, -11500.0, 31500.0, -31500.0),
    (-5600.0, -32200.0, 8500.0, -28000.0),
    (8500.0, -28000.0, 20000.0, -33500.0),
]

# 4 Major California Dry Riverbeds / Arroyos (Kern-Owens, Mojave-Amargosa, Salinas-San Joaquin, LA Flood Channel)
ARROYO_WASH_SEGMENTS: list[tuple[float, float, float, float]] = [
    (-3200.0, 37500.0, -1200.0, 24000.0),
    (-1200.0, 24000.0, 1600.0, 12500.0),
    (1600.0, 12500.0, 2400.0, -1500.0),
    (2400.0, -1500.0, 4200.0, -9800.0),
    (18500.0, 26500.0, 14200.0, 16800.0),
    (14200.0, 16800.0, 13800.0, 8200.0),
    (13800.0, 8200.0, 17800.0, -1800.0),
    (-15500.0, 21500.0, -19800.0, 12200.0),
    (-19800.0, 12200.0, -27200.0, 7200.0),
    (-27200.0, 7200.0, -34500.0, 5200.0),
    (9200.0, -21200.0, -4600.0, -23200.0),
    (-4600.0, -23200.0, -16800.0, -24200.0),
    (-16800.0, -24200.0, -32000.0, -25200.0),
]


def _precompute_fast_segments(
    segs: list[tuple[float, float, float, float]], pad: float
) -> list[tuple[float, float, float, float, float, float, float, float, float]]:
    out = []
    for x0, y0, x1, y1 in segs:
        dx = x1 - x0
        dy = y1 - y0
        l2 = max(1.0, dx * dx + dy * dy)
        out.append((
            min(x0, x1) - pad,
            max(x0, x1) + pad,
            min(y0, y1) - pad,
            max(y0, y1) + pad,
            x0,
            y0,
            dx,
            dy,
            1.0 / l2,
        ))
    return out


_HIGHWAY_FAST = _precompute_fast_segments(HIGHWAY_CORRIDORS, 2400.0)
_ARROYO_FAST = _precompute_fast_segments(ARROYO_WASH_SEGMENTS, 1450.0)
_PLATEAUS_FAST: list[tuple[float, float, float, float, float, float, float, float, float, float, float]] = [
    (
        px,
        py,
        pz,
        r_flat,
        r_blend,
        r_flat + 350.0,
        r_blend + 2400.0,
        (r_blend + 2400.0) ** 2,
        r_flat + 120.0,
        r_blend + 850.0,
        (r_blend + 850.0) ** 2,
    )
    for px, py, pz, r_flat, r_blend in LOCATION_PLATEAUS
]


def _fast_seg_dist(
    wx: float,
    wy: float,
    fast_segs: list[tuple[float, float, float, float, float, float, float, float, float]],
    max_r: float,
) -> float:
    best = max_r
    for minx, maxx, miny, maxy, x0, y0, dx, dy, inv_l2 in fast_segs:
        if minx <= wx <= maxx and miny <= wy <= maxy:
            t = ((wx - x0) * dx + (wy - y0) * dy) * inv_l2
            if t < 0.0:
                t = 0.0
            elif t > 1.0:
                t = 1.0
            d = math.hypot(wx - (x0 + t * dx), wy - (y0 + t * dy))
            if d < best:
                best = d
    return best


def highway_proximity(wx: float, wy: float) -> float:
    """Returns [0.0..1.0] weight near pre-war HIGHWAY_CORRIDORS (radius 560 units)."""
    d = _fast_seg_dist(wx, wy, _HIGHWAY_FAST, 560.0)
    return (1.0 - (d / 560.0)) if d < 560.0 else 0.0


def arroyo_proximity(wx: float, wy: float) -> float:
    """Returns [0.0..1.0] weight inside meandering dry riverbeds / arroyos (radius 950 units)."""
    wiggle = 380.0 * math.sin(wx * 0.00041 + wy * 0.00047) + 180.0 * math.cos(wx * 0.00083 - wy * 0.00079)
    d = _fast_seg_dist(wx + wiggle, wy - wiggle * 0.75, _ARROYO_FAST, 950.0)
    return (1.0 - (d / 950.0)) if d < 950.0 else 0.0


def _compute_bridge_crossings() -> list[tuple[float, float, float]]:
    crossings: list[tuple[float, float, float]] = []
    for x1, y1, x2, y2 in HIGHWAY_CORRIDORS:
        for x3, y3, x4, y4 in ARROYO_WASH_SEGMENTS:
            denom = (x1 - x2) * (y3 - y4) - (y1 - y2) * (x3 - x4)
            if abs(denom) < 1e-6:
                continue
            t = ((x1 - x3) * (y3 - y4) - (y1 - y3) * (x3 - x4)) / denom
            u = -((x1 - x2) * (y1 - y3) - (y1 - y2) * (x1 - x3)) / denom
            if 0.0 <= t <= 1.0 and 0.0 <= u <= 1.0:
                cx = x1 + t * (x2 - x1)
                cy = y1 + t * (y2 - y1)
                if any(math.hypot(cx - px, cy - py) < rf + 150.0 for px, py, _pz, rf, _rb in LOCATION_PLATEAUS):
                    continue
                crossings.append((cx, cy, math.atan2(y2 - y1, x2 - x1)))
    return crossings


BRIDGE_CROSSINGS: list[tuple[float, float, float]] = _compute_bridge_crossings()


def anchor_xyz(key: str) -> tuple[float, float, float]:
    ax, ay, az, _, _, _ = V13_WORLD_ANCHORS[key]
    return ax, ay, az


def global_california_height(wx: float, wy: float) -> float:
    """
    Continuous, deterministic 3D elevation function Z(wx, wy) across [-40960..+40960]^2:
      - Pacific Ocean shelf & Channel Islands off the West/SW coast (water level XCLW = -20.0)
      - 6 Californian biomes & dramatic ridged/terraced relief (Sierra Nevada, Mojave mesas,
        Santa Lucia Coast Range, Tehachapi/San Gabriel Transverse Ranges, East Inyo Rim, Glow Rim)
      - Engineered highway mountain passes & crowned roadbed along HIGHWAY_CORRIDORS
      - 4 meandering dry riverbeds (arroyos) staying safely above inland water level
      - Exact flat, zero-tilt plateaus around all settlements, bunkers, craters & encounters
    """
    shore_x = coastline_x(wy)
    if wx < shore_x:
        depth_t = _smoothstep(0.0, 6500.0, shore_x - wx)
        # Channel Islands off Santa Barbara (-36800, -15500) and Catalina (-32200, -33500)
        d_isl1 = math.hypot((wx - (-36800.0)) * 0.75, (wy - (-15500.0)) * 1.25)
        d_isl2 = math.hypot((wx - (-32200.0)) * 0.80, (wy - (-33500.0)) * 1.20)
        isl_boost = 0.0
        if d_isl1 < 2600.0:
            isl_boost = max(isl_boost, 520.0 * (1.0 - _smoothstep(600.0, 2600.0, d_isl1)))
        if d_isl2 < 2400.0:
            isl_boost = max(isl_boost, 480.0 * (1.0 - _smoothstep(550.0, 2400.0, d_isl2)))
        ocean_z = -520.0 * depth_t + isl_boost
        edge_d = max(abs(wx), abs(wy))
        if edge_d > 44800.0:
            t_sk = _smoothstep(44800.0, 49152.0, edge_d)
            ocean_z = ocean_z * (1.0 - t_sk) + (-20.0) * t_sk
        return ocean_z

    coastal_rise = _smoothstep(0.0, 2200.0, wx - shore_x)

    # Smooth IDW regional valley baseline & dual mountain/dune clear skirts around plateaus
    w_sum = 0.0
    z_sum = 0.0
    mtn_clear = 1.0
    dune_clear = 1.0
    for px, py, pz, _rf, _rb, r_m0, r_m1, r_m1_sq, r_d0, r_d1, r_d1_sq in _PLATEAUS_FAST:
        dxp = wx - px
        dyp = wy - py
        d2 = dxp * dxp + dyp * dyp
        w_idw = 1.0 / (d2 + 17640000.0)
        w_sum += w_idw
        z_sum += pz * w_idw
        if d2 < r_m1_sq:
            d = math.sqrt(d2)
            cm = _smoothstep(r_m0, r_m1, d)
            if cm < mtn_clear:
                mtn_clear = cm
            if d2 < r_d1_sq:
                cd = _smoothstep(r_d0, r_d1, d)
                if cd < dune_clear:
                    dune_clear = cd

    nx0, nx1, ny0, ny1 = NECROPOLIS_BASIN_BOUNDS
    dx_nec = 0.0 if nx0 <= wx <= nx1 else (nx0 - wx if wx < nx0 else wx - nx1)
    dy_nec = 0.0 if ny0 <= wy <= ny1 else (ny0 - wy if wy < ny0 else wy - ny1)
    d_nec = math.hypot(dx_nec, dy_nec)
    if d_nec < 3800.0:
        cm_nec = _smoothstep(300.0, 3800.0, d_nec)
        if cm_nec < mtn_clear:
            mtn_clear = cm_nec
        cd_nec = _smoothstep(200.0, 3000.0, d_nec)
        if cd_nec < dune_clear:
            dune_clear = cd_nec

    bx0, bx1, by0, by1 = BONEYARD_BASIN_BOUNDS
    dx_bon = 0.0 if bx0 <= wx <= bx1 else (bx0 - wx if wx < bx0 else wx - bx1)
    dy_bon = 0.0 if by0 <= wy <= by1 else (by0 - wy if wy < by0 else wy - by1)
    d_bon = math.hypot(dx_bon, dy_bon)
    if d_bon < 3600.0:
        cm_bon = _smoothstep(300.0, 3600.0, d_bon)
        if cm_bon < mtn_clear:
            mtn_clear = cm_bon
        cd_bon = _smoothstep(200.0, 2800.0, d_bon)
        if cd_bon < dune_clear:
            dune_clear = cd_bon

    dx_nc = wx - 29500.0
    dy_nc = wy + 6750.0
    w_nec_idw = 2.0 / (dx_nc * dx_nc + dy_nc * dy_nc + 30250000.0)
    w_sum += w_nec_idw
    regional_valley_z = z_sum / w_sum if w_sum > 0.0 else 100.0

    # Organic domain warp + multi-directional isotropic ridge noise (no diagonal waffle patterns)
    ux = wx + 2600.0 * math.sin(wy * 0.00017 + 0.7) + 1350.0 * math.cos(wx * 0.00013 - wy * 0.00021)
    uy = wy + 2500.0 * math.cos(wx * 0.00016 - 0.4) + 1250.0 * math.sin(wx * 0.00023 + wy * 0.00014)
    rn1 = 1.0 - abs(0.55 * math.sin(ux * 0.00028 + uy * 0.00011) + 0.45 * math.cos(ux * 0.00014 - uy * 0.00031))
    rn2 = 1.0 - abs(0.52 * math.sin(ux * 0.00057 - uy * 0.00038 + 1.1) + 0.48 * math.cos(ux * 0.00043 + uy * 0.00061))
    ridge_f = 0.65 * (rn1 * rn1) + 0.35 * (rn2 * rn2)

    # Asymmetric wind-sculpted desert dunes & rolling wasteland swells
    d1 = math.sin(ux * 0.00019 + uy * 0.00015)
    d2 = math.cos(ux * 0.00039 - uy * 0.00033 + 0.6 * d1)
    dunes = (82.0 * d1 + 54.0 * d2) * dune_clear

    # 1. High Sierra Nevada North Wall (granite ridged peaks)
    north_sierra = _smoothstep(27500.0, 39800.0, uy) * (680.0 + 1480.0 * ridge_f) if uy > 27500.0 else 0.0

    # 2. Central Sierra Spine & Tehachapi Divide
    spine_axis_x = -9800.0 + 2800.0 * math.sin(wy * 0.00011)
    spine_dx = abs(ux - spine_axis_x)
    if spine_dx < 7600.0 and wy > -9000.0:
        spine_band = 1.0 - spine_dx / 7600.0
        spine_lat = _smoothstep(-9000.0, 3500.0, wy) * (1.0 - 0.35 * _smoothstep(27000.0, 35000.0, wy))
        sierra_spine = (spine_band * spine_band) * spine_lat * (440.0 + 880.0 * ridge_f)
    else:
        sierra_spine = 0.0

    # 3. NE Mojave & Panamint Terraced Mesas (3 geological strata shelves)
    if wx > 12500.0 and wy > 7500.0:
        ne_mask = _smoothstep(12500.0, 38000.0, ux) * _smoothstep(7500.0, 36500.0, uy)
        mesa_raw = 0.5 + 0.5 * math.sin(ux * 0.00023 - uy * 0.00019 + 0.7 * rn1)
        mesa_scaled = mesa_raw * 3.0
        mesa_step = (math.floor(mesa_scaled) + _smoothstep(0.30, 0.85, mesa_scaled % 1.0)) / 3.0
        ne_mojave = ne_mask * (340.0 + 1160.0 * mesa_step)
    else:
        ne_mojave = 0.0

    # 4. Eastern Inyo / Death Valley Rim
    east_rim = _smoothstep(31000.0, 40200.0, ux) * (380.0 + 680.0 * ridge_f) if ux > 31000.0 else 0.0

    # 5. Coast Range (Santa Lucia / Diablo) & Pacific Sea Bluffs
    coast_dist = wx - shore_x
    coast_bluff = _smoothstep(400.0, 2600.0, coast_dist) * (1.0 - _smoothstep(3800.0, 8200.0, coast_dist)) * (160.0 + 100.0 * rn1)
    if 3000.0 < coast_dist < 18000.0 and wy > -26500.0:
        coast_range_band = _smoothstep(3000.0, 7800.0, coast_dist) * (1.0 - _smoothstep(10500.0, 18000.0, coast_dist))
        coast_range_lat = _smoothstep(-26500.0, -14000.0, wy) * (1.0 - 0.45 * _smoothstep(24000.0, 33000.0, wy))
        coast_range = coast_range_band * coast_range_lat * (320.0 + 620.0 * ridge_f)
    else:
        coast_range = 0.0

    # 6. Transverse Ranges (San Gabriel / San Bernardino Massif separating The Hub & Boneyard)
    trans_axis_y = -22200.0 + 1900.0 * math.sin(wx * 0.00013)
    trans_dy = abs(uy - trans_axis_y)
    if trans_dy < 6200.0 and -23000.0 < wx < 27500.0:
        trans_band = 1.0 - trans_dy / 6200.0
        trans_lon = _smoothstep(-23000.0, -12000.0, wx) * (1.0 - _smoothstep(18000.0, 27500.0, wx))
        transverse_range = (trans_band * trans_band) * trans_lon * (420.0 + 820.0 * ridge_f)
    else:
        transverse_range = 0.0

    # 7. SE Glow Outer Shockwave Rim (at r ~ 7000 so West Tek plateau & apron stay flat)
    glow_dist = math.hypot(ux - 31500.0, uy + 31500.0)
    glow_ring = max(0.0, 1.0 - abs(glow_dist - 7000.0) / 2200.0) * 380.0

    # 8. Southern Coastal & Arid Hills Rim (only south of Boneyard wy < -37600 to frame horizon)
    if wy < -37600.0 and coast_dist > 1200.0:
        south_rim = (
            (1.0 - _smoothstep(-43500.0, -37600.0, wy))
            * _smoothstep(1200.0, 5200.0, coast_dist)
            * (420.0 + 560.0 * ridge_f)
        )
    else:
        south_rim = 0.0

    mountain_relief = (
        north_sierra
        + sierra_spine
        + ne_mojave
        + east_rim
        + coast_bluff
        + coast_range
        + transverse_range
        + glow_ring
        + south_rim
    )

    # Engineered Highway Passes & +20u crowned roadbed subgrade along HIGHWAY_CORRIDORS
    d_hwy = _fast_seg_dist(wx, wy, _HIGHWAY_FAST, 2400.0)
    if d_hwy < 2400.0:
        pass_keep = 0.24 + 0.76 * _smoothstep(420.0, 2400.0, d_hwy)
        mountain_relief *= pass_keep
        road_crown = (1.0 - _smoothstep(180.0, 520.0, d_hwy)) * 20.0
    else:
        road_crown = 0.0

    # Meandering Dry Riverbeds / Arroyos (kept >= +20u inland above ocean plane XCLW = -20.0)
    wiggle = 380.0 * math.sin(wx * 0.00041 + wy * 0.00047) + 180.0 * math.cos(wx * 0.00083 - wy * 0.00079)
    d_arr = _fast_seg_dist(wx + wiggle, wy - wiggle * 0.75, _ARROYO_FAST, 1450.0)
    arroyo_cut = 180.0 * (1.0 - _smoothstep(220.0, 1450.0, d_arr)) if d_arr < 1450.0 else 0.0

    z_raw = regional_valley_z + dunes + mountain_relief * mtn_clear + road_crown * dune_clear
    if arroyo_cut > 0.0:
        z_raw = max(20.0, z_raw - arroyo_cut * dune_clear)
    z = z_raw * coastal_rise

    # Flatten Bakersfield / Necropolis Open-Air Ruined City Basin -> exact Z = 0.0
    if d_nec < 3400.0:
        w_nec = _smoothstep(0.0, 3400.0, d_nec)
        z = z * w_nec

    # Flatten Expanded 7-District Adytum / Boneyard Basin -> exact Z = 40.0
    if d_bon < 2600.0:
        w_bon = _smoothstep(0.0, 2600.0, d_bon)
        z = 40.0 + (z - 40.0) * w_bon

    # Flatten each Settlement / Surface Entrance Plateau LAST with scalloped outer blend skirt
    shore_blend = _smoothstep(0.0, 400.0, wx - shore_x)
    locked_pz: float | None = None
    blend_w_sum = 0.0
    blend_pz_sum = 0.0
    max_inf = 0.0
    for px, py, pz, r_flat, r_blend, _rm0, _rm1, _rm1sq, _rd0, _rd1, _rd1sq in _PLATEAUS_FAST:
        dxp = wx - px
        dyp = wy - py
        r_max_sk = r_blend + 1500.0
        if abs(dxp) < r_max_sk and abs(dyp) < r_max_sk:
            d = math.hypot(dxp, dyp)
            if d <= r_flat:
                locked_pz = pz * shore_blend
                break
            ang = math.atan2(dyp, dxp)
            r_b_eff = r_blend + 650.0 + 420.0 * math.sin(3.0 * ang + px * 0.0007) + 280.0 * math.cos(5.0 * ang - py * 0.0009)
            if d < r_b_eff:
                t_rim = (d - r_flat) / (r_b_eff - r_flat)
                inf = 1.0 - _smoothstep(0.0, 1.0, t_rim)
                if inf > max_inf:
                    max_inf = inf
                w_p = (inf * inf) / (t_rim * t_rim + 1e-6)
                blend_w_sum += w_p
                blend_pz_sum += (pz * shore_blend) * w_p
    if locked_pz is not None:
        z = locked_pz
    elif max_inf > 0.0 and blend_w_sum > 0.0:
        avg_pz = blend_pz_sum / blend_w_sum
        z = avg_pz * max_inf + z * (1.0 - max_inf)
    if d_nec == 0.0:
        z = 0.0
    if d_bon == 0.0:
        z = 40.0

    # Smooth far-skirt transition beyond +-44800 to seal DNAM outer perimeter (+-49152) cleanly
    edge_d = max(abs(wx), abs(wy))
    if edge_d > 44800.0:
        t_sk = _smoothstep(44800.0, 49152.0, edge_d)
        target_sk_z = -20.0 if wx < shore_x else 0.0
        z = z * (1.0 - t_sk) + target_sk_z * t_sk

    return z


def verify_world_layout_invariants() -> None:
    """Asserts world bounds, 8.0-step Z heights, coastline dryness, VHGT deltas across 576 cells, and quest site slopes."""
    for key, (ax, ay, az, r_flat, r_blend, _kind) in V13_WORLD_ANCHORS.items():
        assert abs(az % 8.0) < 1e-6, f"{key} Z={az} is not an exact multiple of 8.0!"
        assert WORLD_MIN + 4200.0 <= ax <= WORLD_MAX - 4200.0, f"{key} X too close to world edge: {ax}"
        assert WORLD_MIN + 4200.0 <= ay <= WORLD_MAX - 4200.0, f"{key} Y too close to world edge: {ay}"
        coast_clear = (ax - r_flat) - coastline_x(ay)
        assert coast_clear >= 1200.0, f"{key} plateau overlaps Pacific coastline (clearance={coast_clear:.1f})"
        sampled_z = global_california_height(ax, ay)
        assert abs(sampled_z - az) < 0.01, f"{key} height mismatch: got {sampled_z}, expected {az}"
        # Also verify flatness at 8 perimeter points on r_flat * 0.95
        for k_ang in range(8):
            ang = k_ang * (math.pi / 4.0)
            tx = ax + (r_flat * 0.95) * math.cos(ang)
            ty = ay + (r_flat * 0.95) * math.sin(ang)
            tz = global_california_height(tx, ty)
            assert abs(tz - az) < 0.01, f"{key} rim point ({tx:.0f},{ty:.0f}) not flat: got {tz}, expected {az}"

    for idx_p, (px, py, pz, _rf, _rb) in enumerate(LOCATION_PLATEAUS):
        sampled_p = global_california_height(px, py)
        assert abs(sampled_p - pz) < 0.01, f"Plateau {idx_p} ({px},{py}) mismatch: got {sampled_p}, expected {pz}"

    # Verify VHGT int8 delta compliance (|dh| <= 120) across all 576 cells (33x33 vertices per cell, including 24x24 skirt)
    min_z = 99999.0
    max_z = -99999.0
    max_dh = 0
    for cy in range(SKIRT_CELL_MIN, SKIRT_CELL_MAX + 1):
        for cx in range(SKIRT_CELL_MIN, SKIRT_CELL_MAX + 1):
            hu = [[0] * 33 for _ in range(33)]
            for r in range(33):
                wy = cy * 4096.0 + r * 128.0
                for c in range(33):
                    wx = cx * 4096.0 + c * 128.0
                    z = global_california_height(wx, wy)
                    if z < min_z:
                        min_z = z
                    if z > max_z:
                        max_z = z
                    hu[r][c] = int(round(z / 8.0))
            for r in range(33):
                if r > 0:
                    dh_r = abs(hu[r][0] - hu[r - 1][0])
                    if dh_r > max_dh:
                        max_dh = dh_r
                for c in range(1, 33):
                    dh_c = abs(hu[r][c] - hu[r][c - 1])
                    if dh_c > max_dh:
                        max_dh = dh_c
    assert max_dh <= 120, f"VHGT int8 delta overflow across 576 cells: {max_dh} > 120"

    # Verify +-49152 outer perimeter seals smoothly to DNAM height (0.0 inland / -20.0 coastal ocean)
    for s in range(-49152, 49153, 1024):
        for bx, by in [(-49152.0, float(s)), (49152.0, float(s)), (float(s), -49152.0), (float(s), 49152.0)]:
            bz = global_california_height(bx, by)
            exp_bz = -20.0 if bx < coastline_x(by) else 0.0
            assert abs(bz - exp_bz) < 0.01, f"Skirt outer seam mismatch at ({bx},{by}): got {bz}, expected {exp_bz}"

    # Verify 6 verify_v13_mod.py objective sites (max slope <= 12 deg, max Z diff <= 110)
    objective_sites = [
        ("El Resplandor / West Tek (Centinela)", 31500.0, -32980.0, 120.0),
        ("Guarida Lejana de los Mutascorpiones", 16000.0, 34500.0, 160.0),
        ("Campamento de Petrox (Secuestro de Tandi)", 26500.0, 33500.0, 200.0),
        ("Nido Industrial de la Madre Sanguinario", 8500.0, -28000.0, 40.0),
        ("Paso Rocoso Sur (Tug y Caravanas Perdidas)", -15000.0, -18500.0, 96.0),
        ("Guarida de la Banda de los Skulz (Kenji)", -5460.0, 12880.0, 80.0),
    ]
    for label, ox, oy, oz in objective_sites:
        max_deg = 0.0
        max_diff = 0.0
        for ix in range(-5, 6):
            for iy in range(-5, 6):
                sx, sy = ox + ix * 280.0, oy + iy * 280.0
                z0 = global_california_height(sx, sy)
                zx = global_california_height(sx + 128.0, sy)
                zy = global_california_height(sx, sy + 128.0)
                deg = math.degrees(math.atan(math.hypot((zx - z0) / 128.0, (zy - z0) / 128.0)))
                if deg > max_deg:
                    max_deg = deg
                diff = abs(z0 - oz)
                if diff > max_diff:
                    max_diff = diff
        assert max_deg <= 12.0 and max_diff <= 110.0, f"Objective site {label} failed: deg={max_deg:.2f}, diff={max_diff:.1f}"

    keys = list(V13_WORLD_ANCHORS.keys())
    min_dist = 1e9
    min_pair = ("", "")
    for i in range(len(keys)):
        for j in range(i + 1, len(keys)):
            k1, k2 = keys[i], keys[j]
            if k1.startswith("NECROPOLIS_") and k2.startswith("NECROPOLIS_"):
                continue
            x1, y1, *_ = V13_WORLD_ANCHORS[k1]
            x2, y2, *_ = V13_WORLD_ANCHORS[k2]
            dist = math.hypot(x1 - x2, y2 - y1)
            if dist < min_dist:
                min_dist = dist
                min_pair = (k1, k2)
            assert dist >= 9500.0, f"Locations {k1} and {k2} are too close: {dist:.1f} < 9500.0 units!"

    gx, gy, _ = anchor_xyz("THE_GLOW")
    assert gx > 25000.0 and gy < -25000.0, f"THE_GLOW must be in canonical SE corner, got ({gx}, {gy})"

    print(
        f"[OK] v13_world_layout verified: {TOTAL_EXT_CELLS} cells ({CELL_STRIDE}x{CELL_STRIDE}, "
        f"[{WORLD_MIN:.0f}..+{WORLD_MAX:.0f}]), {len(V13_WORLD_ANCHORS)} anchors & {len(LOCATION_PLATEAUS)} plateaus flat & dry, "
        f"Z=[{min_z:.1f}..+{max_z:.1f}], max_dh={max_dh}/120, {len(BRIDGE_CROSSINGS)} bridge crossings, "
        f"min clearance = {min_dist:.1f}u ({min_pair[0]} <-> {min_pair[1]})."
    )


if __name__ == "__main__":
    verify_world_layout_invariants()
