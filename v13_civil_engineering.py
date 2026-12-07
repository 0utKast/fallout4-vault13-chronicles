# -*- coding: utf-8 -*-
"""
Phase 2 Civil Engineering Generator for Crónicas del Refugio 13 (Southern California 2161).

Builds deterministic, 100% Fallout4.esm vanilla Havok-solid infrastructure across WRLD 0x01003400
without altering `global_california_height` or any existing v1.0.x persistent FormIDs:
  1. 6 Pre-War concrete/steel bridges spanning the dry riverbeds (`BRIDGE_CROSSINGS`)
     — including 2 war-damaged spans repaired with caravan timber planks and NavMesh decks/ramps.
  2. 4 Iconic collapsed double-deck elevated freeway viaducts (`HWDouble*` + walkable `HWGlowingSea*`
     slabs) framing El Boneyard, La Catedral, The Hub East, and Bakersfield/Necropolis.
  3. Los Angeles concrete flood-control channels (`RWRivSStr*` + `FootBridge01_Prewar` + culverts)
     and elevated municipal steel water aqueducts (`IndBgPipe1Way*` on `DamConcretePylon01` piers).
  4. Segmented 3D cracked-asphalt Pre-War highway network (`RuralRoad*`, guardrails, roadside
     concrete rubble chunks, and overhead highway gantries) along all 21 `HIGHWAY_CORRIDORS`.
"""

from __future__ import annotations

import math
from typing import NamedTuple

from v13_world_layout import (
    ARROYO_WASH_SEGMENTS,
    BONEYARD_BASIN_BOUNDS,
    BRIDGE_CROSSINGS,
    HIGHWAY_CORRIDORS,
    LOCATION_PLATEAUS,
    NECROPOLIS_BASIN_BOUNDS,
    coastline_x,
    global_california_height,
)

CIV_REF_FID_BASE: int = 0x010F0000

# Vanilla Fallout4.esm FormIDs (all verified Havok bhkNPCollisionObject & zero DLC/CC deps)
STAT_RURAL_ROAD_STRAIGHTS: tuple[int, ...] = (
    0x000217F8,  # RuralRoad1Way01
    0x000219A6,  # RuralRoad1Way02
    0x00021D94,  # RuralRoad1Way03
    0x00021D93,  # RuralRoad1Way04
)
STAT_RURAL_ROAD_END_PLUS: int = 0x000217FB   # RuralRoadEnd01  (OBND X in [0..484])
STAT_RURAL_ROAD_END_MINUS: int = 0x000217F9  # RuralRoadEnd02  (OBND X in [-529..0])
STAT_ROAD_CHUNKS: tuple[int, ...] = (
    0x0001F511,  # RoadChunk01
    0x0001F510,  # RoadChunk02
    0x0001F518,  # RoadChunk03
    0x0001F52A,  # RoadChunk05
    0x00024957,  # concreteroadrubble01
    0x0002495D,  # concreteroadrubble02
)
STAT_GRAIL_STR: int = 0x00021C2B             # GRailStr01
STAT_GRAIL_END_MINUS: int = 0x00021C24       # GRailEnd01Haz
STAT_GRAIL_END_PLUS: int = 0x00021C26        # GRailEnd02Haz
STAT_JERSEY_BARRIERS: tuple[int, ...] = (0x00001E02, 0x00001E03, 0x00001E04)
STAT_GANTRY_LG01: int = 0x000A8C79           # HighwaySignPostLG01
STAT_GANTRY_LG02: int = 0x000A8C7E           # HighwaySignPostLG02

STAT_BRIDGE_END_MINUS: int = 0x000EB24C      # RoadStrBridgeEnd01
STAT_BRIDGE_END_PLUS: int = 0x000EB255       # RoadStrBridgeEnd02
STAT_BRIDGE_MID_01: int = 0x000EB243         # RoadStrBridgeMid01
STAT_BRIDGE_MID_02: int = 0x000EB262         # RoadStrBridgeMid02
STAT_BRIDGE_MID_END_01: int = 0x000EB25E     # RoadStrBridgeMidEnd01 (broken -X half)
STAT_BRIDGE_MID_END_02: int = 0x000EB260     # RoadStrBridgeMidEnd02 (broken +X half)
STAT_BRIDGE_PIER: int = 0x000EB258           # RoadBridgeFreeSupport01
STAT_BRIDGE_PIER_BASE: int = 0x000EB259      # RoadBridgeFreeSupportBase01
STAT_SHACK_BRIDGE_PLANK: int = 0x00082550    # ShackBridgeFree02 (611u along local Y)

STAT_HW_ENDCAP_L03: int = 0x0007485A         # HWDoubleEndCapL03
STAT_HW_ENDCAP_R02: int = 0x0007485B         # HWDoubleEndCapR02
STAT_HW_STR_01: int = 0x00051E9E             # HWDoubleStr01
STAT_HW_STR_DAMAGED: int = 0x0006F97E        # HWDoubleStr01Damaged01
STAT_HW_CHUNK_BOTH: int = 0x00074868         # HWDoubleChunkBoth01
STAT_HW_GS_01: int = 0x000EB33E              # HWGlowingSea01 (large collapsed freeway ramp)
STAT_HW_GS_02: int = 0x000ED8A1              # HWGlowingSea02
STAT_HW_GS_03: int = 0x000EE023              # HWGlowingSea03
STAT_HW_GS_CHUNKS: tuple[int, ...] = (0x000EE027, 0x000EE028, 0x000EE029)

STAT_RIV_WALL_STR: int = 0x00004C2E          # RWRivSStr01 (512u along Y, water face -X)
STAT_RIV_WALL_STAIRS: int = 0x00004C3B       # RWRivSStr01StairsOpenL
STAT_CONCRETE_SLAB: int = 0x00067A4B         # Concrete channel bed foundation slab
STAT_FOOTBRIDGE_PREWAR: int = 0x000E452A     # FootBridge01_Prewar (1572u along local Y)
STAT_CULVERT_SAND: int = 0x001DF4BD          # EmbankmentCulvert_Large01_Sand
STAT_CULVERT_DAMAGED: int = 0x00107993       # EmbankmentCulvert_LargeDamaged01

STAT_PIPE_STRAIGHTS: tuple[int, ...] = (0x000245CB, 0x000245CC, 0x000245CD)
STAT_PIPE_BROKEN: int = 0x000245CF           # IndBgPipe1WayBroken01
STAT_PIPE_HOLE: int = 0x000245D1             # IndBgPipe1WayHole01
STAT_DAM_PYLON: int = 0x0004AC80             # DamConcretePylon01

STAT_FIRE_BARREL: int = 0x00048281
STAT_WRECK_BUS: int = 0x002041B7
STAT_WRECK_SEDAN: int = 0x0019B425
STAT_WRECK_CAR: int = 0x00183EAF


class CivilPiece(NamedTuple):
    base_fid: int
    wx: float
    wy: float
    wz: float
    rx: float
    ry: float
    rz: float
    scale: float | None
    category: str  # "bridge" | "road" | "viaduct" | "canal" | "aqueduct"


class BridgeNavSpec(NamedTuple):
    cx: float
    cy: float
    rz: float
    half_len: float
    ramp_len: float
    z_deck: float
    z_minus_outer: float
    z_plus_outer: float
    z_minus_deck: float | None = None
    z_plus_deck: float | None = None


# Map geometry exports for Pip-Boy DDS cartography (ES + EN)
CANAL_B_LINE: tuple[float, float, float, float] = (-14576.0, -33800.0, -11504.0, -33800.0)
AQUEDUCT_1_LINE: tuple[float, float, float, float] = (18600.0, -1880.0, 25563.2, -1880.0)
AQUEDUCT_2_LINE: tuple[float, float, float, float] = (-1800.0, -16650.0, 1886.4, -16650.0)


def _heading_to_ce_rz(theta: float) -> float:
    return (-theta) % (2.0 * math.pi)


def _pitch_and_roll_angles(ux: float, uy: float, s_long: float, s_cross: float = 0.0) -> tuple[float, float]:
    """
    Creation Engine intrinsic Euler order M = Mx(rx) @ My(ry) @ Mz(rz):
    computes world pitch/roll (rx, ry) along unit heading (ux, uy) so
    dz/dlx = s_long and dz/dly = s_cross (left +ly minus right -ly).
    """
    return math.atan(-s_long * uy - s_cross * ux), math.atan(s_long * ux - s_cross * uy)


def _pitch_angles_along_heading(ux: float, uy: float, s_long: float) -> tuple[float, float]:
    return _pitch_and_roll_angles(ux, uy, s_long, 0.0)


def _local_to_world_xy(cx: float, cy: float, rz: float, lx: float, ly: float) -> tuple[float, float]:
    c_r = math.cos(rz)
    s_r = math.sin(rz)
    return cx + lx * c_r + ly * s_r, cy - lx * s_r + ly * c_r


def _rotated_aabb(
    cx: float,
    cy: float,
    rz: float,
    dx0: float,
    dx1: float,
    dy0: float,
    dy1: float,
) -> tuple[float, float, float, float]:
    xs: list[float] = []
    ys: list[float] = []
    for lx in (dx0, dx1):
        for ly in (dy0, dy1):
            wx, wy = _local_to_world_xy(cx, cy, rz, lx, ly)
            xs.append(wx)
            ys.append(wy)
    return min(xs), max(xs), min(ys), max(ys)


def _arroyo_thalweg_point(bx: float, by: float) -> tuple[float, float]:
    """Fixed-point inversion of the meandering arroyo centerline used by `global_california_height`."""
    wx, wy = bx, by
    for _ in range(5):
        wig = 380.0 * math.sin(wx * 0.00041 + wy * 0.00047) + 180.0 * math.cos(wx * 0.00083 - wy * 0.00079)
        wx = bx - wig
        wy = by + 0.75 * wig
    return wx, wy


def _arroyo_y_near_bridge3(x_val: float) -> float:
    if x_val >= -4600.0:
        t = (x_val - 9200.0) / (-4600.0 - 9200.0)
        return -21200.0 + t * (-23200.0 - (-21200.0))
    t = (x_val - (-4600.0)) / (-16800.0 - (-4600.0))
    return -23200.0 + t * (-24200.0 - (-23200.0))


def _dist_point_to_seg(px: float, py: float, x0: float, y0: float, x1: float, y1: float) -> float:
    dx, dy = x1 - x0, y1 - y0
    l2 = max(1.0, dx * dx + dy * dy)
    t = max(0.0, min(1.0, ((px - x0) * dx + (py - y0) * dy) / l2))
    return math.hypot(px - (x0 + t * dx), py - (y0 + t * dy))


def _add_ramped_road_tile(
    pieces: list[CivilPiece],
    base_fid: int,
    x0: float,
    y0: float,
    x1: float,
    y1: float,
    z0: float,
    z1: float,
    ux: float,
    uy: float,
    rz: float,
    category: str = "road",
    s_cross: float = 0.0,
) -> None:
    span = max(1.0, math.hypot(x1 - x0, y1 - y0))
    s_long = (z1 - z0) / span
    rx, ry = _pitch_and_roll_angles(ux, uy, s_long, s_cross)
    pieces.append(CivilPiece(base_fid, 0.5 * (x0 + x1), 0.5 * (y0 + y1), 0.5 * (z0 + z1), rx, ry, rz, None, category))


def _banked_road_elevation_limits(
    wx: float,
    wy: float,
    ux: float,
    uy: float,
    min_center_clear: float = 14.0,
    min_edge_clear: float = 6.0,
    max_skirt_drop: float = 52.0,
) -> tuple[float, float, float, float]:
    """
    Samples (left +350, center, right -350) heights at (wx, wy) and computes
    a clamped cross-slope `s_cross` plus [z_min, z_max] centerline bounds so
    the asphalt clears terrain and the -56u berm skirt stays embedded (`<= ground - 4u`).
    """
    zm = global_california_height(wx, wy)
    zl = global_california_height(wx - 350.0 * uy, wy + 350.0 * ux)
    zr = global_california_height(wx + 350.0 * uy, wy - 350.0 * ux)
    s_cross = max(-0.14, min(0.14, (zl - zr) / 700.0))
    z_min = max(zm + min_center_clear, zl + min_edge_clear - 350.0 * s_cross, zr + min_edge_clear + 350.0 * s_cross)
    z_max = min(zm + max_skirt_drop, zl + max_skirt_drop - 350.0 * s_cross, zr + max_skirt_drop + 350.0 * s_cross)
    return z_min, max(z_min, z_max), s_cross, zm


def _emit_bridge_network(
    pieces: list[CivilPiece],
    bridge_specs: list[BridgeNavSpec],
    navm_cuts: list[tuple[float, float, float, float]],
    excl_zones: list[tuple[float, float, float]],
    road_block_boxes: list[tuple[float, float, float, float]],
) -> tuple[float, float]:
    """Builds all 6 bridges across arroyos with ramps, piers, caravan timber repairs, and NAVM cuts."""
    bridge3_center = (-4553.4, -22880.4)
    for idx, (bx, by, th) in enumerate(BRIDGE_CROSSINGS):
        ux, uy = math.cos(th), math.sin(th)
        rz = _heading_to_ce_rz(th)

        # Bridge 0 (Vault 13 -> Shady Sands pass) shifts -768u west to center over the arroyo
        # and grades gently from the high -X rim down toward the flat +X Shady Sands terrace.
        if idx == 0:
            cx = bx - 768.0 * ux - 200.0 * (-uy)
            cy = by - 768.0 * uy - 200.0 * ux
            half_len = 1024.0
            ramp_len = 1024.0
            zm_min, zm_max, _sc_m, zm = _banked_road_elevation_limits(
                cx - half_len * ux, cy - half_len * uy, ux, uy, min_center_clear=4.0, min_edge_clear=2.0, max_skirt_drop=50.0
            )
            zp_min, zp_max, _sc_p, zp = _banked_road_elevation_limits(
                cx + half_len * ux, cy + half_len * uy, ux, uy, min_center_clear=18.0, min_edge_clear=8.0, max_skirt_drop=50.0
            )
            z_m_deck = min(zm_max, max(zm + 4.0, zm_min))
            z_p_deck = min(zp_max, max(266.0, zp_min))
            z_deck = 0.5 * (z_m_deck + z_p_deck)
            is_four_span = False
            is_caravan_repaired = False
        else:
            best_s = 0.0
            best_z = 99999.0
            for s_off in range(-1600, 1601, 64):
                z_s = global_california_height(bx + s_off * ux, by + s_off * uy)
                if z_s < best_z:
                    best_z = z_s
                    best_s = float(s_off)
            # Align B1/B3 abutments just past convex ridge knuckles so ramps stay above ground
            if idx == 1:
                best_s += 384.0
            elif idx == 3:
                best_s += 448.0
            cx = bx + best_s * ux
            cy = by + best_s * uy

            if idx == 3:
                bridge3_center = (cx, cy)

            is_four_span = idx in (1, 5)
            is_caravan_repaired = idx in (2, 4)
            half_len = 2048.0 if is_four_span else 1536.0
            ramp_len = 1024.0

            zm_min, zm_max, _sc_m, zm = _banked_road_elevation_limits(
                cx - half_len * ux, cy - half_len * uy, ux, uy, min_center_clear=14.0, min_edge_clear=6.0, max_skirt_drop=52.0
            )
            zp_min, zp_max, _sc_p, zp = _banked_road_elevation_limits(
                cx + half_len * ux, cy + half_len * uy, ux, uy, min_center_clear=14.0, min_edge_clear=6.0, max_skirt_drop=52.0
            )
            z_bed = global_california_height(cx, cy)
            # Keep each abutment's skirt embedded below its bank while guaranteeing >= z_bed + 74u deck clearance
            z_m_deck = min(zm_max, max(zm + 20.0, zm_min))
            z_p_deck = min(zp_max, max(zp + 20.0, zp_min))
            req_mid = z_bed + 74.0
            cur_mid = 0.5 * (z_m_deck + z_p_deck)
            if cur_mid < req_mid:
                lift = req_mid - cur_mid
                z_m_deck = min(zm_max, z_m_deck + lift)
                z_p_deck = min(zp_max, z_p_deck + lift)
                cur_mid = 0.5 * (z_m_deck + z_p_deck)
                if cur_mid < req_mid:
                    rem = 2.0 * (req_mid - cur_mid)
                    if (zm_max - z_m_deck) >= (zp_max - z_p_deck):
                        z_m_deck = min(zm_max, z_m_deck + rem)
                    else:
                        z_p_deck = min(zp_max, z_p_deck + rem)
            z_deck = 0.5 * (z_m_deck + z_p_deck)

        s_bridge = (z_p_deck - z_m_deck) / (2.0 * half_len)
        rx_b, ry_b = _pitch_angles_along_heading(ux, uy, s_bridge)
        z_bridge_center = z_deck - 30.0

        def _deck_z(lx_pos: float) -> float:
            return z_deck + s_bridge * lx_pos

        # Abutments at -X and +X ends
        ax_m, ay_m = _local_to_world_xy(cx, cy, rz, -half_len + 512.0, 0.0)
        ax_p, ay_p = _local_to_world_xy(cx, cy, rz, half_len - 512.0, 0.0)
        pieces.append(
            CivilPiece(STAT_BRIDGE_END_MINUS, ax_m, ay_m, _deck_z(-half_len + 512.0) - 30.0, rx_b, ry_b, rz, None, "bridge")
        )
        pieces.append(
            CivilPiece(STAT_BRIDGE_END_PLUS, ax_p, ay_p, _deck_z(half_len - 512.0) - 30.0, rx_b, ry_b, rz, None, "bridge")
        )

        if idx == 0:
            pier_offsets = (0.0,)
        elif is_four_span:
            for j, lx_m in enumerate((-512.0, 512.0)):
                mx, my = _local_to_world_xy(cx, cy, rz, lx_m, 0.0)
                mid_fid = STAT_BRIDGE_MID_01 if j == 0 else STAT_BRIDGE_MID_02
                pieces.append(CivilPiece(mid_fid, mx, my, _deck_z(lx_m) - 30.0, rx_b, ry_b, rz, None, "bridge"))
            pier_offsets = (-1024.0, 0.0, 1024.0)
        elif is_caravan_repaired:
            m1x, m1y = _local_to_world_xy(cx, cy, rz, -256.0, 0.0)
            m2x, m2y = _local_to_world_xy(cx, cy, rz, 256.0, 0.0)
            pieces.append(CivilPiece(STAT_BRIDGE_MID_END_01, m1x, m1y, _deck_z(-256.0) - 30.0, rx_b, ry_b, rz, None, "bridge"))
            pieces.append(CivilPiece(STAT_BRIDGE_MID_END_02, m2x, m2y, _deck_z(256.0) - 30.0, rx_b, ry_b, rz, None, "bridge"))
            rz_plank = (rz + math.pi / 2.0) % (2.0 * math.pi)
            for ly_pl in (-92.0, 92.0):
                px_w, py_w = _local_to_world_xy(cx, cy, rz, 0.0, ly_pl)
                pieces.append(
                    CivilPiece(STAT_SHACK_BRIDGE_PLANK, px_w, py_w, z_bridge_center + 32.0, rx_b, ry_b, rz_plank, None, "bridge")
                )
            for lx_fb in (-1580.0, 1580.0):
                fbx, fby = _local_to_world_xy(cx, cy, rz, lx_fb, -340.0)
                fbz = global_california_height(fbx, fby)
                pieces.append(CivilPiece(STAT_FIRE_BARREL, fbx, fby, fbz, 0.0, 0.0, 0.0, None, "bridge"))
            pier_offsets = (-512.0, 512.0)
        else:
            pieces.append(CivilPiece(STAT_BRIDGE_MID_01, cx, cy, z_bridge_center, rx_b, ry_b, rz, None, "bridge"))
            pier_offsets = (-512.0, 512.0)

        for lx_p in pier_offsets:
            px_p, py_p = _local_to_world_xy(cx, cy, rz, lx_p, 0.0)
            pz_bed = global_california_height(px_p, py_p)
            pieces.append(CivilPiece(STAT_BRIDGE_PIER, px_p, py_p, _deck_z(lx_p) - 430.0, 0.0, 0.0, rz, None, "bridge"))
            pieces.append(CivilPiece(STAT_BRIDGE_PIER_BASE, px_p, py_p, pz_bed - 24.0, 0.0, 0.0, rz, None, "bridge"))

        if idx == 0:
            # -X abutment connects via banked RuralRoadEnd02 apron into the rising hillside
            xm_in, ym_in = _local_to_world_xy(cx, cy, rz, -half_len, 0.0)
            zt_m0 = global_california_height(xm_in - 450.0 * ux, ym_in - 450.0 * uy)
            zt_ml = global_california_height(xm_in - 450.0 * ux - 350.0 * uy, ym_in - 450.0 * uy + 350.0 * ux)
            zt_mr = global_california_height(xm_in - 450.0 * ux + 350.0 * uy, ym_in - 450.0 * uy - 350.0 * ux)
            sc_m0 = 0.5 * max(-0.08, min(0.08, (zt_ml - zt_mr) / 700.0))
            z_tip_m0 = min(zt_m0 - 8.0, min(zt_ml - 350.0 * sc_m0, zt_mr + 350.0 * sc_m0) + 28.0)
            s_end_m0 = max(-0.08, min(0.14, (z_m_deck - z_tip_m0) / 450.0))
            rx_em0, ry_em0 = _pitch_and_roll_angles(ux, uy, s_end_m0, sc_m0)
            pieces.append(CivilPiece(STAT_RURAL_ROAD_END_MINUS, xm_in, ym_in, z_m_deck, rx_em0, ry_em0, rz, None, "bridge"))

            # +X gets a 1024u sloped road ramp + guardrails + RuralRoadEnd01 down to Shady Sands terrace
            xp_in, yp_in = _local_to_world_xy(cx, cy, rz, half_len, 0.0)
            xp_out, yp_out = _local_to_world_xy(cx, cy, rz, half_len + ramp_len, 0.0)
            zo_min, zo_max, sc_o, zo_c = _banked_road_elevation_limits(
                xp_out, yp_out, ux, uy, min_center_clear=14.0, min_edge_clear=6.0, max_skirt_drop=50.0
            )
            z_plus_outer = min(zo_max, max(zo_c + 18.0, zo_min))
            sc_ramp0 = 0.5 * sc_o
            _add_ramped_road_tile(
                pieces, STAT_RURAL_ROAD_STRAIGHTS[0], xp_in, yp_in, xp_out, yp_out, z_p_deck, z_plus_outer, ux, uy, rz, "bridge", s_cross=sc_ramp0
            )
            zt_p0 = global_california_height(xp_out + 450.0 * ux, yp_out + 450.0 * uy) - 12.0
            s_end_p0 = max(-0.14, min(0.08, (zt_p0 - z_plus_outer) / 450.0))
            rx_ep0, ry_ep0 = _pitch_and_roll_angles(ux, uy, s_end_p0, sc_o)
            pieces.append(CivilPiece(STAT_RURAL_ROAD_END_PLUS, xp_out, yp_out, z_plus_outer, rx_ep0, ry_ep0, rz, None, "bridge"))

            s_rmp_p0 = (z_plus_outer - z_p_deck) / ramp_len
            rx_rp0, ry_rp0 = _pitch_and_roll_angles(ux, uy, s_rmp_p0, sc_ramp0)
            z_rp0_mid = 0.5 * (z_p_deck + z_plus_outer) - 24.0
            for ly_gr, gr_flip in ((-356.0, 0.0), (356.0, math.pi)):
                gr_rz = (rz + gr_flip) % (2.0 * math.pi)
                gxp, gyp = _local_to_world_xy(cx, cy, rz, half_len + 512.0, ly_gr)
                pieces.append(CivilPiece(STAT_GRAIL_STR, gxp, gyp, z_rp0_mid + ly_gr * sc_ramp0, rx_rp0, ry_rp0, gr_rz, None, "bridge"))

            bridge_specs.append(BridgeNavSpec(cx, cy, rz, half_len, ramp_len, z_deck, zm, z_plus_outer, z_m_deck, z_p_deck))
            excl_zones.append((cx, cy, half_len + 950.0))
            road_block_boxes.append(_rotated_aabb(cx, cy, rz, -half_len - 450.0, half_len + ramp_len + 450.0, -640.0, 640.0))
        else:
            # Concrete approach ramps (1024u) at -X and +X connecting ground to bridge ends with 2D banking
            xm_out, ym_out = _local_to_world_xy(cx, cy, rz, -half_len - ramp_len, 0.0)
            xm_in, ym_in = _local_to_world_xy(cx, cy, rz, -half_len, 0.0)
            zmo_min, zmo_max, sc_mo, zmo_c = _banked_road_elevation_limits(
                xm_out, ym_out, ux, uy, min_center_clear=14.0, min_edge_clear=6.0, max_skirt_drop=50.0
            )
            zm_mid_r = global_california_height(cx - (half_len + 512.0) * ux, cy - (half_len + 512.0) * uy)
            z_minus_outer = min(zmo_max, max(zmo_c + 20.0, zmo_min, 2.0 * (zm_mid_r + 6.0) - z_m_deck))
            sc_ramp_m = 0.5 * sc_mo
            _add_ramped_road_tile(
                pieces, STAT_RURAL_ROAD_STRAIGHTS[0], xm_out, ym_out, xm_in, ym_in, z_minus_outer, z_m_deck, ux, uy, rz, "bridge", s_cross=sc_ramp_m
            )
            z_tip_m = global_california_height(xm_out - 450.0 * ux, ym_out - 450.0 * uy) - 14.0
            zt_ml = global_california_height(xm_out - 450.0 * ux - 350.0 * uy, ym_out - 450.0 * uy + 350.0 * ux)
            zt_mr = global_california_height(xm_out - 450.0 * ux + 350.0 * uy, ym_out - 450.0 * uy - 350.0 * ux)
            sc_em = 0.5 * (sc_mo + max(-0.14, min(0.14, (zt_ml - zt_mr) / 700.0)))
            s_end_m = max(-0.08, min(0.22, (z_minus_outer - z_tip_m) / 450.0))
            rx_em, ry_em = _pitch_and_roll_angles(ux, uy, s_end_m, sc_em)
            pieces.append(CivilPiece(STAT_RURAL_ROAD_END_MINUS, xm_out, ym_out, z_minus_outer, rx_em, ry_em, rz, None, "bridge"))

            xp_in, yp_in = _local_to_world_xy(cx, cy, rz, half_len, 0.0)
            xp_out, yp_out = _local_to_world_xy(cx, cy, rz, half_len + ramp_len, 0.0)
            zpo_min, zpo_max, sc_po, zpo_c = _banked_road_elevation_limits(
                xp_out, yp_out, ux, uy, min_center_clear=14.0, min_edge_clear=6.0, max_skirt_drop=50.0
            )
            zp_mid_r = global_california_height(cx + (half_len + 512.0) * ux, cy + (half_len + 512.0) * uy)
            z_plus_outer = min(zpo_max, max(zpo_c + 20.0, zpo_min, 2.0 * (zp_mid_r + 6.0) - z_p_deck))
            sc_ramp_p = 0.5 * sc_po
            _add_ramped_road_tile(
                pieces, STAT_RURAL_ROAD_STRAIGHTS[0], xp_in, yp_in, xp_out, yp_out, z_p_deck, z_plus_outer, ux, uy, rz, "bridge", s_cross=sc_ramp_p
            )
            z_tip_p = global_california_height(xp_out + 450.0 * ux, yp_out + 450.0 * uy) - 14.0
            zt_pl = global_california_height(xp_out + 450.0 * ux - 350.0 * uy, yp_out + 450.0 * uy + 350.0 * ux)
            zt_pr = global_california_height(xp_out + 450.0 * ux + 350.0 * uy, yp_out + 450.0 * uy - 350.0 * ux)
            sc_ep = 0.5 * (sc_po + max(-0.14, min(0.14, (zt_pl - zt_pr) / 700.0)))
            s_end_p = max(-0.22, min(0.08, (z_tip_p - z_plus_outer) / 450.0))
            rx_ep, ry_ep = _pitch_and_roll_angles(ux, uy, s_end_p, sc_ep)
            pieces.append(CivilPiece(STAT_RURAL_ROAD_END_PLUS, xp_out, yp_out, z_plus_outer, rx_ep, ry_ep, rz, None, "bridge"))

            # Guardrails along both bridge ramps (|ly| = 356)
            s_rmp_m = (z_m_deck - z_minus_outer) / ramp_len
            rx_rm, ry_rm = _pitch_and_roll_angles(ux, uy, s_rmp_m, sc_ramp_m)
            z_rm_mid = 0.5 * (z_minus_outer + z_m_deck) - 24.0
            s_rmp_p = (z_plus_outer - z_p_deck) / ramp_len
            rx_rp, ry_rp = _pitch_and_roll_angles(ux, uy, s_rmp_p, sc_ramp_p)
            z_rp_mid = 0.5 * (z_p_deck + z_plus_outer) - 24.0
            for ly_gr, gr_flip in ((-356.0, 0.0), (356.0, math.pi)):
                gr_rz = (rz + gr_flip) % (2.0 * math.pi)
                gxm, gym = _local_to_world_xy(cx, cy, rz, -half_len - 512.0, ly_gr)
                gxp, gyp = _local_to_world_xy(cx, cy, rz, half_len + 512.0, ly_gr)
                pieces.append(CivilPiece(STAT_GRAIL_STR, gxm, gym, z_rm_mid + ly_gr * sc_ramp_m, rx_rm, ry_rm, gr_rz, None, "bridge"))
                pieces.append(CivilPiece(STAT_GRAIL_STR, gxp, gyp, z_rp_mid + ly_gr * sc_ramp_p, rx_rp, ry_rp, gr_rz, None, "bridge"))

            bridge_specs.append(
                BridgeNavSpec(cx, cy, rz, half_len, ramp_len, z_deck, z_minus_outer, z_plus_outer, z_m_deck, z_p_deck)
            )
            excl_zones.append((cx, cy, half_len + 1450.0))
            road_block_boxes.append(_rotated_aabb(cx, cy, rz, -half_len - ramp_len - 450.0, half_len + ramp_len + 450.0, -680.0, 680.0))

    return bridge3_center


def _emit_viaducts(
    pieces: list[CivilPiece],
    navm_cuts: list[tuple[float, float, float, float]],
    excl_zones: list[tuple[float, float, float]],
    road_block_boxes: list[tuple[float, float, float, float]],
) -> None:
    """Builds the 4 collapsed double-deck elevated freeway viaducts (HWDouble* + HWGlowingSea*)."""
    # 1. El Boneyard - Santa Monica Freeway (-13500.0, -30400.0), theta = 0.0
    c1x, c1y, th1 = -13500.0, -30400.0, 0.0
    rz1 = _heading_to_ce_rz(th1)
    z1 = global_california_height(c1x, c1y) + 1060.0
    for fid_hw, lx_hw in ((STAT_HW_ENDCAP_L03, -1536.0), (STAT_HW_STR_01, 0.0), (STAT_HW_ENDCAP_R02, 1536.0)):
        px, py = _local_to_world_xy(c1x, c1y, rz1, lx_hw, 0.0)
        pieces.append(CivilPiece(fid_hw, px, py, z1, 0.0, 0.0, rz1, None, "viaduct"))
        navm_cuts.append(_rotated_aabb(px, py, rz1, -240.0, 240.0, -240.0, 240.0))
    gx1, gy1 = _local_to_world_xy(c1x, c1y, rz1, -250.0, 0.0)
    pieces.append(CivilPiece(STAT_GANTRY_LG02, gx1, gy1, z1 + 36.0, 0.0, 0.0, (rz1 + math.pi / 2.0) % (2.0 * math.pi), None, "viaduct"))
    bx1, by1 = _local_to_world_xy(c1x, c1y, rz1, 300.0, -280.0)
    pieces.append(CivilPiece(STAT_WRECK_BUS, bx1, by1, z1 + 138.0, 0.0, 0.0, 0.12, None, "viaduct"))
    sx1, sy1 = _local_to_world_xy(c1x, c1y, rz1, -550.0, 260.0)
    pieces.append(CivilPiece(STAT_WRECK_SEDAN, sx1, sy1, z1 + 138.0, 0.0, 0.0, 3.38, None, "viaduct"))
    slab1_x, slab1_y = _local_to_world_xy(c1x, c1y, rz1, 2350.0, 0.0)
    pieces.append(CivilPiece(STAT_HW_GS_03, slab1_x, slab1_y, global_california_height(slab1_x, slab1_y) - 28.0, 0.05, 0.02, rz1, None, "viaduct"))
    for ch_i, (ch_lx, ch_ly) in enumerate(((1850.0, -210.0), (2020.0, 220.0), (2150.0, -40.0))):
        chx, chy = _local_to_world_xy(c1x, c1y, rz1, ch_lx, ch_ly)
        pieces.append(CivilPiece(STAT_HW_GS_CHUNKS[ch_i], chx, chy, global_california_height(chx, chy) - 6.0, 0.08, -0.05, ch_i * 1.1, None, "viaduct"))
    excl_zones.append((c1x + 500.0, c1y, 3200.0))
    road_block_boxes.append(_rotated_aabb(c1x, c1y, rz1, -3500.0, 3600.0, -1600.0, 1600.0))

    # 2. North of La Catedral Coastline - Pacific Coast Highway CA-1 (-19600.0, -25400.0), theta = -1.365
    c2x, c2y, th2 = -19600.0, -25400.0, -1.365
    rz2 = _heading_to_ce_rz(th2)
    z2 = global_california_height(c2x, c2y) + 980.0
    for fid_hw, lx_hw in ((STAT_HW_ENDCAP_L03, -1024.0), (STAT_HW_ENDCAP_R02, 1024.0)):
        px, py = _local_to_world_xy(c2x, c2y, rz2, lx_hw, 0.0)
        pieces.append(CivilPiece(fid_hw, px, py, z2, 0.0, 0.0, rz2, None, "viaduct"))
        navm_cuts.append(_rotated_aabb(px, py, rz2, -240.0, 240.0, -240.0, 240.0))
    pieces.append(CivilPiece(STAT_GANTRY_LG01, c2x, c2y, z2 + 52.0, 0.0, 0.0, (rz2 + math.pi / 2.0) % (2.0 * math.pi), None, "viaduct"))
    s2a_x, s2a_y = _local_to_world_xy(c2x, c2y, rz2, 2600.0, 0.0)
    pieces.append(CivilPiece(STAT_HW_GS_02, s2a_x, s2a_y, global_california_height(s2a_x, s2a_y) - 28.0, 0.03, -0.06, rz2, None, "viaduct"))
    s2b_x, s2b_y = _local_to_world_xy(c2x, c2y, rz2, -2600.0, 0.0)
    pieces.append(CivilPiece(STAT_HW_GS_03, s2b_x, s2b_y, global_california_height(s2b_x, s2b_y) - 32.0, -0.04, 0.05, rz2, None, "viaduct"))
    excl_zones.append((c2x, c2y, 3800.0))
    road_block_boxes.append(_rotated_aabb(c2x, c2y, rz2, -3800.0, 4200.0, -1600.0, 1600.0))

    # 3. East of The Hub - Mercantile Freeway CA-99 (8200.0, -11900.0), theta = -0.141
    c3x, c3y, th3 = 8200.0, -11900.0, -0.141
    rz3 = _heading_to_ce_rz(th3)
    z3 = global_california_height(c3x, c3y) + 1040.0
    for fid_hw, lx_hw in ((STAT_HW_ENDCAP_L03, -1536.0), (STAT_HW_STR_DAMAGED, 0.0), (STAT_HW_ENDCAP_R02, 1536.0)):
        px, py = _local_to_world_xy(c3x, c3y, rz3, lx_hw, 0.0)
        pieces.append(CivilPiece(fid_hw, px, py, z3, 0.0, 0.0, rz3, None, "viaduct"))
        navm_cuts.append(_rotated_aabb(px, py, rz3, -240.0, 240.0, -240.0, 240.0))
    gx3, gy3 = _local_to_world_xy(c3x, c3y, rz3, -200.0, 0.0)
    pieces.append(CivilPiece(STAT_GANTRY_LG02, gx3, gy3, z3 + 36.0, 0.0, 0.0, (rz3 + math.pi / 2.0) % (2.0 * math.pi), None, "viaduct"))
    s3_x, s3_y = _local_to_world_xy(c3x, c3y, rz3, 4200.0, 0.0)
    pieces.append(CivilPiece(STAT_HW_GS_01, s3_x, s3_y, global_california_height(s3_x, s3_y) - 26.0, 0.04, 0.06, (rz3 + math.pi) % (2.0 * math.pi), None, "viaduct"))
    for ch_i, (ch_lx, ch_ly) in enumerate(((2150.0, -180.0), (2550.0, 190.0))):
        chx, chy = _local_to_world_xy(c3x, c3y, rz3, ch_lx, ch_ly)
        pieces.append(CivilPiece(STAT_HW_GS_CHUNKS[ch_i], chx, chy, global_california_height(chx, chy) - 6.0, 0.07, 0.04, ch_i * 1.6, None, "viaduct"))
    excl_zones.append((c3x + 1200.0, c3y - 180.0, 4200.0))
    road_block_boxes.append(_rotated_aabb(c3x, c3y, rz3, -3400.0, 6800.0, -1600.0, 1600.0))

    # 4. NW Bakersfield / Necropolis Approach - CA-58 (25400.0, 2200.0), theta = -0.69
    c4x, c4y, th4 = 25400.0, 2200.0, -0.69
    rz4 = _heading_to_ce_rz(th4)
    z4 = global_california_height(c4x, c4y) + 960.0
    for fid_hw, lx_hw in ((STAT_HW_ENDCAP_L03, -1024.0), (STAT_HW_CHUNK_BOTH, 512.0)):
        px, py = _local_to_world_xy(c4x, c4y, rz4, lx_hw, 0.0)
        pieces.append(CivilPiece(fid_hw, px, py, z4, 0.0, 0.0, rz4, None, "viaduct"))
        navm_cuts.append(_rotated_aabb(px, py, rz4, -240.0, 240.0, -240.0, 240.0))
    s4_x, s4_y = _local_to_world_xy(c4x, c4y, rz4, 2100.0, 0.0)
    pieces.append(CivilPiece(STAT_HW_GS_03, s4_x, s4_y, global_california_height(s4_x, s4_y) - 24.0, -0.05, 0.04, rz4, None, "viaduct"))
    for ch_i, (ch_lx, ch_ly) in enumerate(((1420.0, -140.0), (1680.0, 160.0), (1860.0, -30.0))):
        chx, chy = _local_to_world_xy(c4x, c4y, rz4, ch_lx, ch_ly)
        pieces.append(CivilPiece(STAT_HW_GS_CHUNKS[ch_i], chx, chy, global_california_height(chx, chy) - 6.0, 0.06, -0.05, ch_i * 0.9, None, "viaduct"))
    excl_zones.append((c4x + 300.0, c4y - 200.0, 3200.0))
    road_block_boxes.append(_rotated_aabb(c4x, c4y, rz4, -3000.0, 3500.0, -1600.0, 1600.0))


def _emit_canals_and_aqueducts(
    pieces: list[CivilPiece],
    navm_cuts: list[tuple[float, float, float, float]],
    excl_zones: list[tuple[float, float, float]],
    road_block_boxes: list[tuple[float, float, float, float]],
    bridge3_center: tuple[float, float],
) -> None:
    """Builds the L.A. flood-control channels (Bridge 3 wash & SW Boneyard) and the 2 steel water aqueducts."""
    # ------------------------------------------------------------------
    # A. Arroyo concrete flood channel flanking Bridge 3 (leaves |s| < 480u clear under Bridge 3!)
    # ------------------------------------------------------------------
    b3x, b3y = bridge3_center
    p_w = _arroyo_thalweg_point(b3x - 2000.0, _arroyo_y_near_bridge3(b3x - 2000.0))
    p_e = _arroyo_thalweg_point(b3x + 2000.0, _arroyo_y_near_bridge3(b3x + 2000.0))
    th_a = math.atan2(p_e[1] - p_w[1], p_e[0] - p_w[0])
    ux_a, uy_a = math.cos(th_a), math.sin(th_a)
    rz_a = _heading_to_ce_rz(th_a)
    # RWRivSStr01 runs 512u along local Y, with -X facing the channel.
    # For channel along +X (theta_a): North wall needs -X facing South -> rz = rz_a + 3*pi/2;
    # South wall needs -X facing North -> rz = rz_a + pi/2.
    rz_north_a = (rz_a + 1.5 * math.pi) % (2.0 * math.pi)
    rz_south_a = (rz_a + 0.5 * math.pi) % (2.0 * math.pi)

    for s_off in (-1480.0, -968.0, 968.0, 1480.0):
        # Concrete channel bed slabs
        for ly_sb in (-128.0, 128.0):
            sbx, sby = _local_to_world_xy(b3x, b3y, rz_a, s_off, ly_sb)
            sbz = global_california_height(sbx, sby) - 2.0
            pieces.append(CivilPiece(STAT_CONCRETE_SLAB, sbx, sby, sbz, 0.0, 0.0, rz_a, None, "canal"))
        nwx, nwy = _local_to_world_xy(b3x, b3y, rz_a, s_off, 360.0)
        swx, swy = _local_to_world_xy(b3x, b3y, rz_a, s_off, -360.0)
        z_wall_n = global_california_height(nwx, nwy) - 130.0
        z_wall_s = global_california_height(swx, swy) - 130.0
        n_fid = STAT_RIV_WALL_STAIRS if abs(s_off) < 1100.0 else STAT_RIV_WALL_STR
        pieces.append(CivilPiece(n_fid, nwx, nwy, z_wall_n, 0.0, 0.0, rz_north_a, None, "canal"))
        pieces.append(CivilPiece(STAT_RIV_WALL_STR, swx, swy, z_wall_s, 0.0, 0.0, rz_south_a, None, "canal"))
        navm_cuts.append(_rotated_aabb(nwx, nwy, rz_a, -256.0, 256.0, -200.0, 260.0))
        navm_cuts.append(_rotated_aabb(swx, swy, rz_a, -256.0, 256.0, -260.0, 200.0))

    car_cx, car_cy = _local_to_world_xy(b3x, b3y, rz_a, -1220.0, -40.0)
    pieces.append(CivilPiece(STAT_WRECK_CAR, car_cx, car_cy, global_california_height(car_cx, car_cy) + 2.0, 0.04, -0.03, rz_a + 0.5, None, "canal"))
    for c_s, c_fid, c_rot in ((-1850.0, STAT_CULVERT_SAND, rz_south_a), (1850.0, STAT_CULVERT_DAMAGED, rz_north_a)):
        cx_c, cy_c = _local_to_world_xy(b3x, b3y, rz_a, c_s, 0.0)
        pieces.append(CivilPiece(c_fid, cx_c, cy_c, global_california_height(cx_c, cy_c) - 36.0, 0.0, 0.0, c_rot, None, "canal"))
        navm_cuts.append(_rotated_aabb(cx_c, cy_c, rz_a, -620.0, 620.0, -420.0, 420.0))
    excl_zones.append((b3x - 1350.0 * ux_a, b3y - 1350.0 * uy_a, 950.0))
    excl_zones.append((b3x + 1350.0 * ux_a, b3y + 1350.0 * uy_a, 950.0))

    # ------------------------------------------------------------------
    # B. L.A. River Dry Urban Concrete Channel SW of Boneyard (X in [-14576..-11504], Y = -33800.0)
    # ------------------------------------------------------------------
    cb_y = -33800.0
    z_dike_base = -52.0
    for m_idx in range(6):
        wx_m = -14320.0 + m_idx * 512.0
        for dy_sb in (-128.0, 128.0):
            pieces.append(CivilPiece(STAT_CONCRETE_SLAB, wx_m, cb_y + dy_sb, global_california_height(wx_m, cb_y + dy_sb) + 3.0, 0.0, 0.0, 0.0, None, "canal"))
        # Back-to-back trapezoidal dikes along crests y=-33140 (North) & y=-34460 (South)
        inner_fid = STAT_RIV_WALL_STAIRS if m_idx in (2, 4) else STAT_RIV_WALL_STR
        # North levee inner (faces South -Y: rz = 3*pi/2) & outer back-to-back (faces North +Y: rz = pi/2)
        pieces.append(CivilPiece(inner_fid, wx_m, -33340.0, z_dike_base, 0.0, 0.0, 1.5 * math.pi, None, "canal"))
        pieces.append(CivilPiece(STAT_RIV_WALL_STR, wx_m, -32940.0, z_dike_base, 0.0, 0.0, 0.5 * math.pi, None, "canal"))
        # South levee inner (faces North +Y: rz = pi/2) & outer back-to-back (faces South -Y: rz = 3*pi/2)
        pieces.append(CivilPiece(inner_fid, wx_m, -34260.0, z_dike_base, 0.0, 0.0, 0.5 * math.pi, None, "canal"))
        pieces.append(CivilPiece(STAT_RIV_WALL_STR, wx_m, -34660.0, z_dike_base, 0.0, 0.0, 1.5 * math.pi, None, "canal"))
    navm_cuts.append((-14580.0, -11500.0, -33480.0, -32800.0))
    navm_cuts.append((-14580.0, -11500.0, -34800.0, -34120.0))
    pieces.append(CivilPiece(STAT_FOOTBRIDGE_PREWAR, -13040.0, cb_y, 226.0, 0.0, 0.0, 0.0, None, "canal"))
    pieces.append(CivilPiece(STAT_CULVERT_DAMAGED, -14850.0, cb_y, 24.0, 0.0, 0.0, 0.5 * math.pi, None, "canal"))
    navm_cuts.append((-15450.0, -14400.0, cb_y - 480.0, cb_y + 480.0))
    excl_zones.append((-13040.0, cb_y, 2400.0))
    road_block_boxes.append((-15500.0, -11200.0, -35000.0, -32600.0))

    # ------------------------------------------------------------------
    # C. 2 Elevated Steel Municipal Water Aqueducts (Necropolis Watershed & Hub Water Merchants)
    # ------------------------------------------------------------------
    aqueduct_defs = [
        # (start_x, start_y, n_pipes, broken_indices, pylon_step)
        (18600.0, -1880.0, 17, {6, 13}, 3),   # Bakersfield -> Necropolis Watershed (6963u)
        (-1800.0, -16650.0, 9, {5}, 3),       # South Hub Water Merchants Pipeline (3686u)
    ]
    pipe_scale = 1.60
    pipe_len = 256.0 * pipe_scale  # 409.6u along local -Y -> rz = 3*pi/2 for heading East
    rz_pipe_east = (-0.5 * math.pi) % (2.0 * math.pi)
    for ax0, ay0, n_pipes, broken_set, pylon_step in aqueduct_defs:
        pieces.append(CivilPiece(STAT_CULVERT_SAND, ax0 - 180.0, ay0, global_california_height(ax0 - 180.0, ay0) - 36.0, 0.0, 0.0, 1.5 * math.pi, None, "aqueduct"))
        navm_cuts.append((ax0 - 520.0, ax0 + 180.0, ay0 - 380.0, ay0 + 380.0))
        for k in range(n_pipes):
            px0 = ax0 + k * pipe_len
            px1 = px0 + pipe_len
            z0 = global_california_height(px0, ay0) + 210.0
            z1 = global_california_height(px1, ay0) + 210.0
            s_p = (z1 - z0) / pipe_len
            rx_p, ry_p = _pitch_angles_along_heading(1.0, 0.0, s_p)
            if k in broken_set:
                p_fid = STAT_PIPE_BROKEN if (k % 2 == 0) else STAT_PIPE_HOLE
            else:
                p_fid = STAT_PIPE_STRAIGHTS[k % len(STAT_PIPE_STRAIGHTS)]
            pieces.append(CivilPiece(p_fid, px0, ay0, z0, rx_p, ry_p, rz_pipe_east, pipe_scale, "aqueduct"))
            if k % pylon_step == 0 or k == n_pipes - 1:
                pz_g = global_california_height(px0, ay0)
                pieces.append(CivilPiece(STAT_DAM_PYLON, px0, ay0, pz_g - 50.0, 0.0, 0.0, 0.0, None, "aqueduct"))
                navm_cuts.append((px0 - 140.0, px0 + 140.0, ay0 - 320.0, ay0 + 320.0))
        mid_ax = ax0 + 0.5 * n_pipes * pipe_len
        excl_zones.append((mid_ax, ay0, 0.5 * n_pipes * pipe_len + 450.0))
        road_block_boxes.append((ax0 - 600.0, ax0 + n_pipes * pipe_len + 500.0, ay0 - 620.0, ay0 + 620.0))


def _in_aabb(wx: float, wy: float, boxes: list[tuple[float, float, float, float]]) -> bool:
    return any(x0 <= wx <= x1 and y0 <= wy <= y1 for x0, x1, y0, y1 in boxes)


def _emit_highways(
    pieces: list[CivilPiece],
    navm_cuts: list[tuple[float, float, float, float]],
    excl_zones: list[tuple[float, float, float]],
    road_block_boxes: list[tuple[float, float, float, float]],
    actor_xy: list[tuple[float, float]],
) -> None:
    """
    Lays cracked-asphalt RuralRoad* segments with guardrails, overhead gantries,
    and sand-buried concrete rubble chunks across all 21 HIGHWAY_CORRIDORS.
    """
    nx0, nx1, ny0, ny1 = NECROPOLIS_BASIN_BOUNDS
    bx0, bx1, by0, by1 = BONEYARD_BASIN_BOUNDS
    sunset_pts = ((-7150.0, 32500.0), (-7550.0, 32200.0), (-7950.0, 31900.0))
    tile_step = 1024.0
    gantry_placed_coords: list[tuple[float, float]] = []

    def tile_valid(mx: float, my: float, ux: float, uy: float) -> bool:
        if mx < coastline_x(my) + 700.0:
            return False
        if (nx0 - 400.0) <= mx <= (nx1 + 400.0) and (ny0 - 400.0) <= my <= (ny1 + 400.0):
            return False
        if (bx0 - 300.0) <= mx <= (bx1 + 300.0) and (by0 - 300.0) <= my <= (by1 + 300.0):
            return False
        if _in_aabb(mx, my, road_block_boxes):
            return False
        if any(math.hypot(mx - ez_x, my - ez_y) < ez_r for ez_x, ez_y, ez_r in excl_zones):
            return False
        if any(math.hypot(mx - px, my - py) < (rf + 450.0) for px, py, _, rf, _ in LOCATION_PLATEAUS):
            return False
        if any(math.hypot(mx - sx, my - sy) < 950.0 for sx, sy in sunset_pts):
            return False
        if any(math.hypot(mx - ax, my - ay) < 550.0 for ax, ay in actor_xy):
            return False
        zb = global_california_height(mx - 512.0 * ux, my - 512.0 * uy)
        zm = global_california_height(mx, my)
        zf = global_california_height(mx + 512.0 * ux, my + 512.0 * uy)
        if abs(zf - zb) / tile_step > 0.16:
            return False
        if abs(zf + zb - 2.0 * zm) > 36.0:
            return False
        return True

    for corr_idx, (x0, y0, x1, y1) in enumerate(HIGHWAY_CORRIDORS):
        seg_len = math.hypot(x1 - x0, y1 - y0)
        if seg_len < 3600.0:
            continue
        ux = (x1 - x0) / seg_len
        uy = (y1 - y0) / seg_len
        th = math.atan2(y1 - y0, x1 - x0)
        rz = _heading_to_ce_rz(th)

        usable_start = 1200.0
        usable_end = seg_len - 1200.0
        n_steps = int((usable_end - usable_start) // tile_step)
        if n_steps < 2:
            continue

        # Organic rhythm: 3..6 asphalt tiles alternating with 2 sand-buried gap tiles
        asphalt_mask: list[bool] = []
        rhythm_pos: list[bool] = []
        valid_mask: list[bool] = []
        for s_idx in range(n_steps):
            s_mid = usable_start + (s_idx + 0.5) * tile_step
            mx, my = x0 + s_mid * ux, y0 + s_mid * uy
            cycle_len = 7 if (corr_idx % 2 == 0) else 6
            in_asphalt = (s_idx % cycle_len) < (cycle_len - 2)
            rhythm_pos.append(in_asphalt)
            v_ok = tile_valid(mx, my, ux, uy)
            valid_mask.append(v_ok)
            asphalt_mask.append(in_asphalt and v_ok)

        # Group contiguous asphalt runs of length >= 2; place rubble chunks on sand-covered rhythm gaps
        runs: list[tuple[int, int]] = []
        i = 0
        while i < n_steps:
            if asphalt_mask[i]:
                j = i
                while j < n_steps and asphalt_mask[j]:
                    j += 1
                if (j - i) >= 2:
                    runs.append((i, j))
                else:
                    asphalt_mask[i] = False
                i = j
            else:
                i += 1

        # Emit sand-buried road chunks on natural eroded gaps between asphalt runs (still outside plateaus/actors!)
        for s_idx in range(n_steps):
            if not asphalt_mask[s_idx] and not rhythm_pos[s_idx] and valid_mask[s_idx]:
                s_mid = usable_start + (s_idx + 0.5) * tile_step
                for c_k in (0, 1):
                    if (s_idx + c_k) % 2 == 0 or c_k == 0:
                        lat = (-160.0 if c_k == 0 else 190.0) * math.sin(s_idx * 1.7 + corr_idx)
                        lon = -220.0 + c_k * 460.0
                        cx_c = x0 + (s_mid + lon) * ux - lat * uy
                        cy_c = y0 + (s_mid + lon) * uy + lat * ux
                        cz_c = global_california_height(cx_c, cy_c) + 2.0
                        chk_fid = STAT_ROAD_CHUNKS[(corr_idx + s_idx + c_k) % len(STAT_ROAD_CHUNKS)]
                        pieces.append(CivilPiece(chk_fid, cx_c, cy_c, cz_c, 0.03 * math.sin(s_idx), 0.02 * math.cos(s_idx), (rz + c_k * 0.4) % (2.0 * math.pi), None, "road"))

        for r_start, r_end in runs:
            k_len = r_end - r_start
            # Exact joint heights H[0..k_len] with 2D cross-banking & skirt-depth cap
            # so consecutive tiles have 0.00u step seams and berm skirts never hang in air.
            h_joints: list[float] = []
            h_mid_min: list[float] = []
            h_mid_max: list[float] = []
            s_cross_joints: list[float] = []
            for j in range(k_len + 1):
                sj = usable_start + (r_start + j) * tile_step
                jx, jy = x0 + sj * ux, y0 + sj * uy
                z_min_j, z_max_j, sc_j, zm_j = _banked_road_elevation_limits(
                    jx, jy, ux, uy, min_center_clear=14.0, min_edge_clear=6.0, max_skirt_drop=46.0
                )
                h_mid_min.append(z_min_j)
                h_mid_max.append(z_max_j)
                h_joints.append(min(z_max_j, max(z_min_j, zm_j + 20.0)))
                s_cross_joints.append(sc_j)

            # Mild interior Laplacian pass clamped within [h_mid_min, h_mid_max]
            for _ in range(2):
                new_h = list(h_joints)
                for j in range(1, k_len):
                    sm = 0.5 * h_joints[j] + 0.25 * (h_joints[j - 1] + h_joints[j + 1])
                    new_h[j] = min(h_mid_max[j], max(h_mid_min[j], sm))
                h_joints = new_h

            # Clamp tile midpoints against local terrain hollows so -56u berm edges never overhang
            for idx_t in range(k_len):
                s_mid = usable_start + (r_start + idx_t + 0.5) * tile_step
                mx_m, my_m = x0 + s_mid * ux, y0 + s_mid * uy
                zm_m, zm_m_max, sc_m_mid, _ = _banked_road_elevation_limits(
                    mx_m, my_m, ux, uy, min_center_clear=12.0, min_edge_clear=4.0, max_skirt_drop=46.0
                )
                z_mid_cur = 0.5 * (h_joints[idx_t] + h_joints[idx_t + 1])
                if z_mid_cur > zm_m_max:
                    excess = z_mid_cur - zm_m_max
                    h_joints[idx_t] = max(h_mid_min[idx_t] - 6.0, h_joints[idx_t] - excess)
                    h_joints[idx_t + 1] = max(h_mid_min[idx_t + 1] - 6.0, h_joints[idx_t + 1] - excess)

            for idx_t in range(k_len):
                s0 = usable_start + (r_start + idx_t) * tile_step
                s1 = s0 + tile_step
                ax0, ay0 = x0 + s0 * ux, y0 + s0 * uy
                ax1, ay1 = x0 + s1 * ux, y0 + s1 * uy
                mx_t, my_t = 0.5 * (ax0 + ax1), 0.5 * (ay0 + ay1)
                _z_t_min, _z_t_max, sc_t_mid, _ = _banked_road_elevation_limits(
                    mx_t, my_t, ux, uy, min_center_clear=12.0, min_edge_clear=4.0, max_skirt_drop=50.0
                )
                sc_t = 0.5 * sc_t_mid + 0.25 * (s_cross_joints[idx_t] + s_cross_joints[idx_t + 1])
                t_fid = STAT_RURAL_ROAD_STRAIGHTS[(corr_idx + r_start + idx_t) % len(STAT_RURAL_ROAD_STRAIGHTS)]
                _add_ramped_road_tile(
                    pieces, t_fid, ax0, ay0, ax1, ay1, h_joints[idx_t], h_joints[idx_t + 1], ux, uy, rz, "road", s_cross=sc_t
                )

                z_mid_t = 0.5 * (h_joints[idx_t] + h_joints[idx_t + 1])
                z_left700 = global_california_height(mx_t - 700.0 * uy, my_t + 700.0 * ux)
                z_right700 = global_california_height(mx_t + 700.0 * uy, my_t - 700.0 * ux)
                s_t = (h_joints[idx_t + 1] - h_joints[idx_t]) / tile_step
                rx_t, ry_t = _pitch_and_roll_angles(ux, uy, s_t, sc_t)
                for drop, ly_gr, flip_r in (
                    (z_mid_t - 350.0 * sc_t - z_right700, -356.0, 0.0),
                    (z_mid_t + 350.0 * sc_t - z_left700, 356.0, math.pi),
                ):
                    if drop >= 24.0:
                        gx_w, gy_w = _local_to_world_xy(mx_t, my_t, rz, 0.0, ly_gr)
                        gr_rz = (rz + flip_r) % (2.0 * math.pi)
                        pieces.append(CivilPiece(STAT_GRAIL_STR, gx_w, gy_w, z_mid_t + ly_gr * sc_t - 24.0, rx_t, ry_t, gr_rz, None, "road"))
                        if idx_t == 0:
                            e1x, e1y = _local_to_world_xy(mx_t, my_t, rz, -512.0 if flip_r == 0.0 else 512.0, ly_gr)
                            pieces.append(
                                CivilPiece(STAT_GRAIL_END_MINUS, e1x, e1y, h_joints[0] + ly_gr * sc_t - 24.0, rx_t, ry_t, gr_rz, None, "road")
                            )
                        if idx_t == k_len - 1:
                            e2x, e2y = _local_to_world_xy(mx_t, my_t, rz, 512.0 if flip_r == 0.0 else -512.0, ly_gr)
                            pieces.append(
                                CivilPiece(STAT_GRAIL_END_PLUS, e2x, e2y, h_joints[k_len] + ly_gr * sc_t - 24.0, rx_t, ry_t, gr_rz, None, "road")
                            )

            # End caps at joint 0 (-X) and joint K (+X), banked to terrain and dipping cleanly below sand
            jx0 = x0 + (usable_start + r_start * tile_step) * ux
            jy0 = y0 + (usable_start + r_start * tile_step) * uy
            zt0_c = global_california_height(jx0 - 450.0 * ux, jy0 - 450.0 * uy)
            zt0_l = global_california_height(jx0 - 450.0 * ux - 350.0 * uy, jy0 - 450.0 * uy + 350.0 * ux)
            zt0_r = global_california_height(jx0 - 450.0 * ux + 350.0 * uy, jy0 - 450.0 * uy - 350.0 * ux)
            sc_e0 = 0.5 * (s_cross_joints[0] + max(-0.14, min(0.14, (zt0_l - zt0_r) / 700.0)))
            zt0 = min(zt0_c - 10.0, min(zt0_l - 350.0 * sc_e0, zt0_r + 350.0 * sc_e0) + 42.0)
            s_e0 = max(-0.08, min(0.14, (h_joints[0] - zt0) / 450.0))
            rx_e0, ry_e0 = _pitch_and_roll_angles(ux, uy, s_e0, sc_e0)
            pieces.append(CivilPiece(STAT_RURAL_ROAD_END_MINUS, jx0, jy0, h_joints[0], rx_e0, ry_e0, rz, None, "road"))

            jxK = x0 + (usable_start + r_end * tile_step) * ux
            jyK = y0 + (usable_start + r_end * tile_step) * uy
            ztK_c = global_california_height(jxK + 450.0 * ux, jyK + 450.0 * uy)
            ztK_l = global_california_height(jxK + 450.0 * ux - 350.0 * uy, jyK + 450.0 * uy + 350.0 * ux)
            ztK_r = global_california_height(jxK + 450.0 * ux + 350.0 * uy, jyK + 450.0 * uy - 350.0 * ux)
            sc_eK = 0.5 * (s_cross_joints[k_len] + max(-0.14, min(0.14, (ztK_l - ztK_r) / 700.0)))
            ztK = min(ztK_c - 10.0, min(ztK_l - 350.0 * sc_eK, ztK_r + 350.0 * sc_eK) + 42.0)
            s_eK = max(-0.14, min(0.08, (ztK - h_joints[k_len]) / 450.0))
            rx_eK, ry_eK = _pitch_and_roll_angles(ux, uy, s_eK, sc_eK)
            pieces.append(CivilPiece(STAT_RURAL_ROAD_END_PLUS, jxK, jyK, h_joints[k_len], rx_eK, ry_eK, rz, None, "road"))

            # Overhead pre-war highway gantries on major runs (>= 3 tiles, spaced >= 7500u apart)
            if k_len >= 3 and len(gantry_placed_coords) < 12 and corr_idx in (1, 2, 3, 5, 6, 8, 9, 10, 12, 14, 15, 19):
                g_j = k_len // 2
                sg = usable_start + (r_start + g_j) * tile_step
                gx_g, gy_g = x0 + sg * ux, y0 + sg * uy
                if all(math.hypot(gx_g - ox, gy_g - oy) > 7500.0 for ox, oy in gantry_placed_coords):
                    rz_gantry = (rz + 0.5 * math.pi) % (2.0 * math.pi)
                    pieces.append(CivilPiece(STAT_GANTRY_LG02, gx_g, gy_g, h_joints[g_j] + 4.0, 0.0, 0.0, rz_gantry, None, "road"))
                    # Cut NAVM only on the two outer support legs (+-720..+-845 along gantry X)
                    navm_cuts.append(_rotated_aabb(gx_g, gy_g, rz, -80.0, 80.0, -850.0, -710.0))
                    navm_cuts.append(_rotated_aabb(gx_g, gy_g, rz, -80.0, 80.0, 710.0, 850.0))
                    gantry_placed_coords.append((gx_g, gy_g))


def generate_phase2_civil_engineering(
    actor_xy_list: list[tuple[float, float]] | None = None,
) -> tuple[
    list[CivilPiece],
    list[BridgeNavSpec],
    list[tuple[float, float, float, float]],
    list[tuple[float, float, float]],
]:
    """
    Generates all Phase 2 civil engineering assets for WRLD 0x01003400:
      returns (pieces, bridge_nav_specs, navm_cut_boxes, exclusion_zones)
    """
    actor_xy = list(actor_xy_list) if actor_xy_list is not None else []
    pieces: list[CivilPiece] = []
    bridge_specs: list[BridgeNavSpec] = []
    navm_cuts: list[tuple[float, float, float, float]] = []
    excl_zones: list[tuple[float, float, float]] = []
    road_block_boxes: list[tuple[float, float, float, float]] = [
        (-6500.0, -4500.0, 30900.0, 32700.0),   # Northern Pass Red Rocket station
        (4300.0, 10700.0, 2500.0, 8600.0),      # Expanded 5-district Junktown perimeter
        (4800.0, 6200.0, -5500.0, -4100.0),     # Patrick the Celt camp
        (8900.0, 10900.0, -29200.0, -27100.0),  # East Boneyard BldgBrick4Story6x2FreeComEntA
    ]

    bridge3_center = _emit_bridge_network(pieces, bridge_specs, navm_cuts, excl_zones, road_block_boxes)
    _emit_viaducts(pieces, navm_cuts, excl_zones, road_block_boxes)
    _emit_canals_and_aqueducts(pieces, navm_cuts, excl_zones, road_block_boxes, bridge3_center)
    _emit_highways(pieces, navm_cuts, excl_zones, road_block_boxes, actor_xy)

    return pieces, bridge_specs, navm_cuts, excl_zones


def eval_bridge_nav_height(
    wx: float,
    wy: float,
    default_z: float,
    bridge_specs: list[BridgeNavSpec],
) -> float:
    """
    Returns bridge deck/ramp Z across all 4 corners of central deck quads (`|ly| <= 456` so every
    quad centered in `|ly| <= 272` stays level at `z_deck`), ramping back to `default_z` at both toes.
    """
    for bs in bridge_specs:
        dx = wx - bs.cx
        dy = wy - bs.cy
        if abs(dx) > (bs.half_len + bs.ramp_len + 550.0) and abs(dy) > (bs.half_len + bs.ramp_len + 550.0):
            continue
        c_r = math.cos(bs.rz)
        s_r = math.sin(bs.rz)
        lx = dx * c_r - dy * s_r
        ly = dx * s_r + dy * c_r
        z_m = bs.z_minus_deck if bs.z_minus_deck is not None else bs.z_deck
        z_p = bs.z_plus_deck if bs.z_plus_deck is not None else bs.z_deck
        if abs(ly) <= 456.0:
            alx = abs(lx)
            if alx <= bs.half_len:
                u = (lx + bs.half_len) / (2.0 * bs.half_len)
                return max(default_z, z_m * (1.0 - u) + z_p * u)
            if alx <= bs.half_len + bs.ramp_len:
                z_edge = z_m if lx < 0.0 else z_p
                t = (alx - bs.half_len) / bs.ramp_len
                z_ramp = z_edge * (1.0 - t) + default_z * t
                return max(default_z, z_ramp)
    return default_z


def is_bridge_side_nav_cut(
    qxc: float,
    qyc: float,
    bridge_specs: list[BridgeNavSpec],
) -> bool:
    """
    Cuts the 1-2 quad cliff buffer immediately outside elevated bridge parapets
    (`|lx| < half_len - 320` and `272 < |ly| < 640`) using exact oriented bridge coordinates
    so central bridge lanes (`|ly| <= 272`) stay 100% connected across all 6 bridges while
    arroyo-bed NPCs never try to path sideways up sheer bridge piers/parapets.
    """
    for bs in bridge_specs:
        dx = qxc - bs.cx
        dy = qyc - bs.cy
        if abs(dx) > (bs.half_len + 700.0) and abs(dy) > (bs.half_len + 700.0):
            continue
        c_r = math.cos(bs.rz)
        s_r = math.sin(bs.rz)
        lx = dx * c_r - dy * s_r
        ly = dx * s_r + dy * c_r
        if abs(lx) < (bs.half_len - 320.0) and 272.0 < abs(ly) < 640.0:
            return True
    return False


def verify_civil_engineering() -> None:
    from collections import deque

    pieces, bridge_specs, navm_cuts, excl_zones = generate_phase2_civil_engineering()
    counts: dict[str, int] = {}
    for p in pieces:
        counts[p.category] = counts.get(p.category, 0) + 1
        assert -40800.0 <= p.wx <= 40800.0 and -40800.0 <= p.wy <= 40800.0, (
            f"Out of playable world bounds: {p}"
        )

    assert len(bridge_specs) == 6, f"Expected 6 BridgeNavSpecs, got {len(bridge_specs)}"
    assert counts.get("bridge", 0) >= 60
    assert counts.get("road", 0) >= 80
    assert counts.get("viaduct", 0) >= 24
    assert counts.get("canal", 0) >= 40
    assert counts.get("aqueduct", 0) >= 35

    # Verify NAVM deck heights & 4-connected 256u grid walkability across all 6 bridges
    for i, bs in enumerate(bridge_specs):
        terr_c = global_california_height(bs.cx, bs.cy)
        nav_c = eval_bridge_nav_height(bs.cx, bs.cy, terr_c, bridge_specs)
        assert nav_c >= terr_c + 28.0, f"Bridge {i} center NAVM not raised: nav={nav_c}, terr={terr_c}"

        c_r = math.cos(bs.rz)
        s_r = math.sin(bs.rz)
        gx0 = int(math.floor((bs.cx - bs.half_len - bs.ramp_len - 800.0) / 256.0))
        gx1 = int(math.floor((bs.cx + bs.half_len + bs.ramp_len + 800.0) / 256.0))
        gy0 = int(math.floor((bs.cy - bs.half_len - bs.ramp_len - 800.0) / 256.0))
        gy1 = int(math.floor((bs.cy + bs.half_len + bs.ramp_len + 800.0) / 256.0))
        walkable: set[tuple[int, int]] = set()
        for gy in range(gy0, gy1 + 1):
            for gx in range(gx0, gx1 + 1):
                qxc = (gx + 0.5) * 256.0
                qyc = (gy + 0.5) * 256.0
                iqx0, iqx1 = gx * 256.0 + 32.0, (gx + 1) * 256.0 - 32.0
                iqy0, iqy1 = gy * 256.0 + 32.0, (gy + 1) * 256.0 - 32.0
                if is_bridge_side_nav_cut(qxc, qyc, bridge_specs):
                    continue
                if any(iqx1 > bx0 and iqx0 < bx1 and iqy1 > by0 and iqy0 < by1 for bx0, bx1, by0, by1 in navm_cuts):
                    continue
                walkable.add((gx, gy))
        sx_w, sy_w = _local_to_world_xy(bs.cx, bs.cy, bs.rz, -bs.half_len - bs.ramp_len - 200.0, 0.0)
        gx_w, gy_w = _local_to_world_xy(bs.cx, bs.cy, bs.rz, bs.half_len + bs.ramp_len + 200.0, 0.0)
        start_q = (int(math.floor(sx_w / 256.0)), int(math.floor(sy_w / 256.0)))
        goal_q = (int(math.floor(gx_w / 256.0)), int(math.floor(gy_w / 256.0)))
        assert start_q in walkable and goal_q in walkable, f"Bridge {i} approach blocked!"
        q = deque([start_q])
        seen = {start_q}
        while q:
            cur = q.popleft()
            if cur == goal_q:
                break
            for dgx, dgy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                nb = (cur[0] + dgx, cur[1] + dgy)
                if nb in walkable and nb not in seen:
                    qxc = (nb[0] + 0.5) * 256.0
                    qyc = (nb[1] + 0.5) * 256.0
                    dx, dy = qxc - bs.cx, qyc - bs.cy
                    lx = dx * c_r - dy * s_r
                    ly = dx * s_r + dy * c_r
                    if abs(lx) < (bs.half_len - 320.0) and abs(ly) > 272.0:
                        continue
                    seen.add(nb)
                    q.append(nb)
        assert goal_q in seen, f"Bridge {i} central lane NAVM disconnected across span!"

    # Verify Vault 13 exit Sunset corridor has 0 pieces
    for p in pieces:
        if math.hypot(p.wx - (-7550.0), p.wy - 32200.0) < 700.0:
            raise AssertionError(f"Phase 2 piece encroaches Sunset exit corridor: {p}")

    print(
        f"[OK] v13_civil_engineering verified: {len(pieces)} pieces "
        f"(bridge={counts['bridge']}, road={counts['road']}, viaduct={counts['viaduct']}, "
        f"canal={counts['canal']}, aqueduct={counts['aqueduct']}), "
        f"{len(bridge_specs)} NAVM bridges, {len(navm_cuts)} cut boxes, {len(excl_zones)} exclusion zones."
    )


if __name__ == "__main__":
    verify_civil_engineering()
