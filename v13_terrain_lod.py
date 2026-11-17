# -*- coding: utf-8 -*-
"""
Native Fallout 4 Terrain LOD Pyramid (.BTR + .DDS + _msn.DDS) Generator
for Crónicas del Refugio 13 (WRLD 0x01003400 — V13SouthernCaliforniaWorld).

Builds and caches the 4-level quadtree terrain LOD pyramid matching
LODSettings\\V13SouthernCaliforniaWorld.LOD (-12, -12, stride=32, minLvl=4, maxLvl=32):
  - 85 Havok/Creation Engine BTR meshes (NIF 20.2.0.7, uver=12, uver2=130, 6 blocks)
  - 85 diffuse DXT5 DDS atlases (128x128, 8 mipmaps, dxgi_fmt=77)
  - 85 model-space normal _msn.DDS atlases (DXT5, XZY normal convention: R=nx, G=nz, B=ny)
"""

from __future__ import annotations

import math
import os
import struct
import sys
import time
from pathlib import Path

import numpy as np

from v13_world_layout import (
    arroyo_proximity,
    coastline_x,
    global_california_height,
    highway_proximity,
)

WORLD_NAME: str = "V13SouthernCaliforniaWorld"
LOD_MIN_CELL_X: int = -12
LOD_MIN_CELL_Y: int = -12
LOD_STRIDE: int = 32
LOD_LEVELS: tuple[int, ...] = (4, 8, 16, 32)
GRID_VERTS_PER_SIDE: int = 33  # 32x32 quads per BTR chunk (1089 verts, 2048 tris)
TEX_SIZE: int = 128
TEX_MIPS: int = 8

THIS_DIR = Path(__file__).resolve().parent
TERRAIN_LOD_CACHE_DIR = THIS_DIR / "assets" / "terrain_lod"

_BTR_NODE0_BYTES = bytes.fromhex(
    "0000000000000000ffffffff0e000000"
    "000000000000000000000000"
    "0000803f0000000000000000"
    "000000000000803f00000000"
    "00000000000000000000803f"
    "0000803fffffffff"
    "0100000001000000"
    "0400000001000000"
)
_BTR_SHADER_BYTES = bytes.fromhex(
    "120000000200000000000000ffffffff00104080030000000000000000000000"
    "0000803f0000803f030000000000000000000000000000000000803f02000000"
    "000000000000803f00000000000000000000803f0000803f0000803f0000803f"
    "00000000ffff7f7f000000000000803f0000a040"
    "000080bf000080bf000080bf000080bf000080bf000080bf"
)
_BTR_VERTEX_DESC = bytes.fromhex("0302000000300000")
_BTR_FOOTER_BYTES = bytes.fromhex("0100000000000000")

# Master sample grids over [-49152, +81920] (32x32 cells = 131072x131072 world units)
_LOD_X0: float = float(LOD_MIN_CELL_X * 4096)
_LOD_Y0: float = float(LOD_MIN_CELL_Y * 4096)
_LOD_SPAN: float = float(LOD_STRIDE * 4096)


def iter_lod_chunks() -> list[tuple[int, int, int]]:
    """Returns all 85 (level, cx, cy) chunks matching LODSettings."""
    out: list[tuple[int, int, int]] = []
    for lvl in LOD_LEVELS:
        for cx in range(LOD_MIN_CELL_X, LOD_MIN_CELL_X + LOD_STRIDE, lvl):
            for cy in range(LOD_MIN_CELL_Y, LOD_MIN_CELL_Y + LOD_STRIDE, lvl):
                out.append((lvl, cx, cy))
    return out


def _biome_tint_rgb(wx: float, wy: float, z: float, coast_x: float) -> tuple[float, float, float]:
    """Computes macro regional ground color matching each California biome."""
    if wx < coast_x:
        # Deep Pacific to coastal shelf gradient
        shelf = max(0.0, min(1.0, (coast_x - wx) / 6000.0))
        r = 56.0 - 18.0 * shelf
        g = 76.0 - 20.0 * shelf
        b = 88.0 - 16.0 * shelf
        return r, g, b

    if wx < coast_x + 11000.0 and wy > -25500.0:
        # PACIFIC_COAST: sandy/scrub bluffs
        r, g, b = 134.0, 120.0, 96.0
    elif wy > 18500.0 and wx <= 10500.0:
        # SIERRA_ALPINE: granite grey-olive mountain slopes
        t_el = max(0.0, min(1.0, (z - 250.0) / 1400.0))
        r = 104.0 + 34.0 * t_el
        g = 108.0 + 28.0 * t_el
        b = 92.0 + 36.0 * t_el
    elif wy > 7500.0 and wx > 10500.0:
        # MOJAVE_MESAS: iron ochre desert & red rock
        r, g, b = 152.0, 114.0, 80.0
    elif wx > 21500.0 and -18500.0 <= wy <= 7500.0:
        # NECROPOLIS_SCORCHED: ash & cracked baked earth
        r, g, b = 112.0, 98.0, 82.0
    elif wx > 14000.0 and wy < -18500.0:
        # GLOW_RADIATED: sulfur crater green-ochre ash
        r, g, b = 102.0, 108.0, 74.0
    elif wy < -22500.0 and wx <= 14000.0:
        # BONEYARD_URBAN: shattered concrete & soot grey
        r, g, b = 106.0, 102.0, 96.0
    else:
        # CENTRAL_VALLEY: sunbaked tan silt
        r, g, b = 140.0, 120.0, 92.0

    # Altitude highlight on ridges
    el_boost = max(-10.0, min(22.0, (z - 120.0) * 0.015))
    return min(230.0, max(25.0, r + el_boost)), min(225.0, max(25.0, g + el_boost * 0.9)), min(220.0, max(25.0, b + el_boost * 0.8))


def _sample_master_grids() -> tuple[np.ndarray, np.ndarray, np.ndarray, np.ndarray]:
    """
    Evaluates height grid (257x257) for exact BTR geometry and master 513x513
    height/albedo grids over [-49152..+81920] for vectorized texture mip slicing.
    """
    # 513x513 grid -> step = 256 world units -> bilinear upsample to 1025x1025 (128u/px at L4)
    n5 = 513
    step5 = _LOD_SPAN / float(n5 - 1)  # 256.0
    z5 = np.zeros((n5, n5), dtype=np.float32)
    rgb5 = np.zeros((n5, n5, 3), dtype=np.float32)

    for iy in range(n5):
        wy = _LOD_Y0 + iy * step5
        cx_coast = coastline_x(wy)
        for ix in range(n5):
            wx = _LOD_X0 + ix * step5
            gz = global_california_height(wx, wy)
            # Treat ocean surface smoothly at sea level for distance shading
            z5[iy, ix] = max(0.0, gz) if wx < cx_coast else gz
            r, g, b = _biome_tint_rgb(wx, wy, gz, cx_coast)
            if wx >= cx_coast:
                hp = highway_proximity(wx, wy)
                if hp > 0.35:
                    # Dark asphalt ribbon visible from flight
                    blend = min(1.0, (hp - 0.35) / 0.55)
                    r = r * (1.0 - 0.42 * blend) + 54.0 * (0.42 * blend)
                    g = g * (1.0 - 0.42 * blend) + 52.0 * (0.42 * blend)
                    b = b * (1.0 - 0.42 * blend) + 50.0 * (0.42 * blend)
                else:
                    ap = arroyo_proximity(wx, wy)
                    if ap > 0.25:
                        abl = min(1.0, (ap - 0.25) / 0.65)
                        r = r * (1.0 - 0.25 * abl) + 92.0 * (0.25 * abl)
                        g = g * (1.0 - 0.25 * abl) + 96.0 * (0.25 * abl)
                        b = b * (1.0 - 0.25 * abl) + 74.0 * (0.25 * abl)
            rgb5[iy, ix, 0] = r
            rgb5[iy, ix, 1] = g
            rgb5[iy, ix, 2] = b

    # BTR vertices live on exact 257x257 stride-2 subgrid of z5 (512u step), preserving true underwater gz too
    z_vert = np.zeros((257, 257), dtype=np.float32)
    for iy in range(257):
        wy = _LOD_Y0 + iy * 512.0
        for ix in range(257):
            wx = _LOD_X0 + ix * 512.0
            z_vert[iy, ix] = global_california_height(wx, wy)

    # Upsample 513 -> 1025 cleanly using linear interpolation along Y then X
    idx_even = np.arange(513) * 2
    idx_odd = np.arange(512) * 2 + 1

    def _upsample_2x(arr: np.ndarray) -> np.ndarray:
        shape_rest = arr.shape[2:]
        tmp = np.empty((1025, 513, *shape_rest), dtype=np.float32)
        tmp[idx_even] = arr
        tmp[idx_odd] = 0.5 * (arr[:-1] + arr[1:])
        out = np.empty((1025, 1025, *shape_rest), dtype=np.float32)
        out[:, idx_even] = tmp
        out[:, idx_odd] = 0.5 * (tmp[:, :-1] + tmp[:, 1:])
        return out

    z1025 = _upsample_2x(z5)
    rgb1025 = _upsample_2x(rgb5)

    # Compute 1024x1024 model-space normal map in Fallout 4 XZY channel layout: R=nx, G=nz, B=ny
    # World spacing per pixel of 1025x1025 is 128.0 units
    dh_dx = (z1025[:1024, 1:] - z1025[:1024, :1024]) / 128.0
    dh_dy = (z1025[1:, :1024] - z1025[:1024, :1024]) / 128.0
    nx = -dh_dx
    ny = -dh_dy
    nz = np.ones_like(nx)
    inv_len = 1.0 / np.sqrt(nx * nx + ny * ny + nz * nz)
    msn1024 = np.empty((1024, 1024, 3), dtype=np.float32)
    msn1024[:, :, 0] = (nx * inv_len * 0.5 + 0.5) * 255.0
    msn1024[:, :, 1] = (nz * inv_len * 0.5 + 0.5) * 255.0
    msn1024[:, :, 2] = (ny * inv_len * 0.5 + 0.5) * 255.0

    # Pixel centers (1024x1024) from midpoint of corners in rgb1025
    rgb1024 = 0.25 * (
        rgb1025[:1024, :1024]
        + rgb1025[:1024, 1:]
        + rgb1025[1:, :1024]
        + rgb1025[1:, 1:]
    )
    return z_vert, rgb1024, msn1024, z5


def _encode_dxt5_blocks(img_u8: np.ndarray) -> bytes:
    """Fast vectorized DXT5 block encoder for opaque RGB textures (16B/4x4 block)."""
    h, w, _ = img_u8.shape
    pad_h = (-h) % 4
    pad_w = (-w) % 4
    if pad_h or pad_w:
        img_u8 = np.pad(img_u8, ((0, pad_h), (0, pad_w), (0, 0)), mode="edge")
    ph, pw, _ = img_u8.shape
    bw, bh = pw // 4, ph // 4
    # Reshape to (bh, bw, 16, 3) float32
    blocks = img_u8.reshape(bh, 4, bw, 4, 3).transpose(0, 2, 1, 3, 4).reshape(-1, 16, 3).astype(np.float32)

    lum = blocks[:, :, 0] * 0.299 + blocks[:, :, 1] * 0.587 + blocks[:, :, 2] * 0.114
    i_min = np.argmin(lum, axis=1)
    i_max = np.argmax(lum, axis=1)
    idx_ar = np.arange(blocks.shape[0])
    rgb_max = blocks[idx_ar, i_max]
    rgb_min = blocks[idx_ar, i_min]

    def _to_565(rgb: np.ndarray) -> tuple[np.ndarray, np.ndarray]:
        r5 = np.clip(np.rint(rgb[:, 0] * (31.0 / 255.0)), 0, 31).astype(np.uint16)
        g6 = np.clip(np.rint(rgb[:, 1] * (63.0 / 255.0)), 0, 63).astype(np.uint16)
        b5 = np.clip(np.rint(rgb[:, 2] * (31.0 / 255.0)), 0, 31).astype(np.uint16)
        c16 = (r5 << 11) | (g6 << 5) | b5
        q_rgb = np.stack(
            [
                r5.astype(np.float32) * (255.0 / 31.0),
                g6.astype(np.float32) * (255.0 / 63.0),
                b5.astype(np.float32) * (255.0 / 31.0),
            ],
            axis=1,
        )
        return c16, q_rgb

    c0, q0 = _to_565(rgb_max)
    c1, q1 = _to_565(rgb_min)

    # Force 4-color DXT5 mode (c0 > c1); when flat block (c0 == c1), all codes = 0
    swap = c0 < c1
    if np.any(swap):
        c0_s = np.where(swap, c1, c0)
        c1_s = np.where(swap, c0, c1)
        q0_s = np.where(swap[:, None], q1, q0)
        q1_s = np.where(swap[:, None], q0, q1)
        c0, c1, q0, q1 = c0_s, c1_s, q0_s, q1_s

    pal = np.stack(
        [
            q0,
            q1,
            (2.0 * q0 + q1) * (1.0 / 3.0),
            (q0 + 2.0 * q1) * (1.0 / 3.0),
        ],
        axis=1,
    )  # (N, 4, 3)

    diffs = blocks[:, :, None, :] - pal[:, None, :, :]
    dist2 = np.sum(diffs * diffs, axis=3)  # (N, 16, 4)
    codes = np.argmin(dist2, axis=2).astype(np.uint32)
    codes[c0 == c1] = 0

    shifts = (np.arange(16, dtype=np.uint32) * 2)[None, :]
    bits = np.bitwise_or.reduce(codes << shifts, axis=1)

    n_blk = blocks.shape[0]
    out = np.empty((n_blk, 4), dtype=np.uint32)
    out[:, 0] = 0x0000FFFF  # Opaque alpha0=255, alpha1=255, all alpha indices=0
    out[:, 1] = 0x00000000
    out[:, 2] = c0.astype(np.uint32) | (c1.astype(np.uint32) << 16)
    out[:, 3] = bits
    return out.astype("<u4").tobytes()


def _build_dxt5_dds_bytes(tile_rgb_f32: np.ndarray) -> bytes:
    """Packs a 128x128 RGB float32 array into a full 8-mip DXT5 .DDS file."""
    h, w, _ = tile_rgb_f32.shape
    hdr = bytearray(128)
    hdr[0:4] = b"DDS "
    struct.pack_into(
        "<7I",
        hdr,
        4,
        124,
        0x000A1007,  # CAPS | HEIGHT | WIDTH | PIXELFORMAT | MIPMAPCOUNT | LINEARSIZE
        h,
        w,
        ((w + 3) // 4) * ((h + 3) // 4) * 16,
        0,
        TEX_MIPS,
    )
    struct.pack_into("<2I4s5I", hdr, 76, 32, 0x00000004, b"DXT5", 0, 0, 0, 0, 0)
    struct.pack_into("<I", hdr, 108, 0x00401008)  # COMPLEX | TEXTURE | MIPMAP

    parts: list[bytes] = [bytes(hdr)]
    cur = tile_rgb_f32
    for _m in range(TEX_MIPS):
        u8 = np.clip(np.rint(cur), 0.0, 255.0).astype(np.uint8)
        parts.append(_encode_dxt5_blocks(u8))
        ch, cw, _ = cur.shape
        if ch > 1 and cw > 1:
            cur = 0.25 * (
                cur[0::2, 0::2]
                + cur[0::2, 1::2]
                + cur[1::2, 0::2]
                + cur[1::2, 1::2]
            )
    return b"".join(parts)


def _build_btr_bytes(level: int, cx: int, cy: int, z_vert_master: np.ndarray) -> bytes:
    """Packs a 6-block Havok-compatible Fallout 4 .BTR terrain LOD NIF chunk."""
    # Extract 33x33 vertex Z grid for (level, cx, cy) from master 257x257 grid
    gx0 = (cx - LOD_MIN_CELL_X) * 8
    gy0 = (cy - LOD_MIN_CELL_Y) * 8
    step_v = (level * 8) // 32  # 1 at L4, 2 at L8, 4 at L16, 8 at L32
    sub_z = z_vert_master[
        gy0 : gy0 + 32 * step_v + 1 : step_v,
        gx0 : gx0 + 32 * step_v + 1 : step_v,
    ]
    z_min = float(np.min(sub_z))
    z_max = float(np.max(sub_z))
    z_mid = 0.5 * (z_min + z_max)
    half_z_s = 0.5 * (z_max - z_min) / float(level)
    radius_s = math.sqrt(2048.0 * 2048.0 * 2.0 + half_z_s * half_z_s) + 64.0

    # Block 1: BSTriShape
    nverts = GRID_VERTS_PER_SIDE * GRID_VERTS_PER_SIDE
    ntris = 32 * 32 * 2
    dsize = nverts * 12 + ntris * 6

    ix = np.arange(GRID_VERTS_PER_SIDE, dtype=np.float32)
    lx = ix * 128.0
    ly = ix * 128.0
    lx_g, ly_g = np.meshgrid(lx, ly)
    verts_f16 = np.empty((GRID_VERTS_PER_SIDE, GRID_VERTS_PER_SIDE, 6), dtype="<f2")
    verts_f16[:, :, 0] = lx_g
    verts_f16[:, :, 1] = ly_g
    verts_f16[:, :, 2] = (sub_z / float(level)).astype("<f2")
    verts_f16[:, :, 3] = 0.0
    verts_f16[:, :, 4] = lx_g * (1.0 / 4096.0)
    verts_f16[:, :, 5] = 1.0 - ly_g * (1.0 / 4096.0)

    iy_q, ix_q = np.meshgrid(np.arange(32, dtype=np.uint16), np.arange(32, dtype=np.uint16), indexing="ij")
    v00 = iy_q * GRID_VERTS_PER_SIDE + ix_q
    v10 = v00 + 1
    v01 = v00 + GRID_VERTS_PER_SIDE
    v11 = v01 + 1
    tris = np.empty((32, 32, 2, 3), dtype="<u2")
    tris[:, :, 0, 0] = v00
    tris[:, :, 0, 1] = v10
    tris[:, :, 0, 2] = v11
    tris[:, :, 1, 0] = v00
    tris[:, :, 1, 1] = v11
    tris[:, :, 1, 2] = v01

    b1 = bytearray()
    b1.extend(struct.pack("<IIiI", 1, 0, -1, 14))
    b1.extend(struct.pack("<3f", 0.0, 0.0, 0.0))
    b1.extend(struct.pack("<9f", 1.0, 0.0, 0.0, 0.0, 1.0, 0.0, 0.0, 0.0, 1.0))
    b1.extend(struct.pack("<fi", float(level), -1))
    b1.extend(struct.pack("<4f", 2048.0, 2048.0, z_mid / float(level), radius_s))
    b1.extend(struct.pack("<iii", -1, 2, -1))
    b1.extend(_BTR_VERTEX_DESC)
    b1.extend(struct.pack("<IHI", ntris, nverts, dsize))
    b1.extend(verts_f16.tobytes())
    b1.extend(tris.tobytes())

    # Block 3: BSShaderTextureSet
    diff_path = f"Data\\Textures\\Terrain\\{WORLD_NAME}\\{WORLD_NAME}.{level}.{cx}.{cy}.DDS".encode("ascii")
    norm_path = f"Data\\Textures\\Terrain\\{WORLD_NAME}\\{WORLD_NAME}.{level}.{cx}.{cy}_msn.DDS".encode("ascii")
    b3 = bytearray(struct.pack("<I", 10))
    b3.extend(struct.pack("<I", len(diff_path)) + diff_path)
    b3.extend(struct.pack("<I", len(norm_path)) + norm_path)
    b3.extend(b"\x00\x00\x00\x00" * 8)

    # Block 4 & 5: BSMultiBound & BSMultiBoundAABB
    b4 = struct.pack("<I", 5)
    half_xy = 2048.0 * float(level)
    half_z = max(64.0, 0.5 * (z_max - z_min) + 32.0)
    b5 = struct.pack("<6f", half_xy, half_xy, z_mid, half_xy, half_xy, half_z)

    blocks = [_BTR_NODE0_BYTES, bytes(b1), _BTR_SHADER_BYTES, bytes(b3), b4, b5]

    # NIF Header
    btypes = [
        b"BSMultiBoundNode",
        b"BSTriShape",
        b"BSLightingShaderProperty",
        b"BSShaderTextureSet",
        b"BSMultiBound",
        b"BSMultiBoundAABB",
    ]
    strs = [b"chunk", b"Land", b""]
    hdr = bytearray()
    hdr.extend(b"Gamebryo File Format, Version 20.2.0.7\n")
    hdr.extend(struct.pack("<IBIII", 0x14020007, 1, 12, 6, 130))
    hdr.extend(b"\x01\x00" * 4)
    hdr.extend(struct.pack("<H", len(btypes)))
    for bt in btypes:
        hdr.extend(struct.pack("<I", len(bt)) + bt)
    for bi in range(6):
        hdr.extend(struct.pack("<H", bi))
    for blk in blocks:
        hdr.extend(struct.pack("<I", len(blk)))
    hdr.extend(struct.pack("<II", len(strs), 5))
    for s in strs:
        hdr.extend(struct.pack("<I", len(s)) + s)
    hdr.extend(struct.pack("<I", 0))

    return bytes(hdr) + b"".join(blocks) + _BTR_FOOTER_BYTES


def _expected_lod_paths(cache_dir: Path) -> tuple[dict[str, str], dict[str, str]]:
    mesh_map: dict[str, str] = {}
    tex_map: dict[str, str] = {}
    for lvl, cx, cy in iter_lod_chunks():
        btr_name = f"{WORLD_NAME}.{lvl}.{cx}.{cy}.BTR"
        diff_name = f"{WORLD_NAME}.{lvl}.{cx}.{cy}.DDS"
        norm_name = f"{WORLD_NAME}.{lvl}.{cx}.{cy}_msn.DDS"
        mesh_map[f"meshes\\terrain\\{WORLD_NAME.lower()}\\{btr_name.lower()}"] = str(cache_dir / "meshes" / btr_name)
        tex_map[f"Textures\\Terrain\\{WORLD_NAME}\\{diff_name}"] = str(cache_dir / "textures" / diff_name)
        tex_map[f"Textures\\Terrain\\{WORLD_NAME}\\{norm_name}"] = str(cache_dir / "textures" / norm_name)
    return mesh_map, tex_map


def ensure_terrain_lod_assets(force_regen: bool = False) -> tuple[dict[str, str], dict[str, str]]:
    """
    Ensures all 85 .BTR meshes and 170 .DDS/.msn textures exist in assets/terrain_lod/.
    Returns (ba2_mesh_map, ba2_tex_map) with BA2 relative keys -> local disk paths.
    """
    mesh_map, tex_map = _expected_lod_paths(TERRAIN_LOD_CACHE_DIR)
    if not force_regen:
        all_paths = list(mesh_map.values()) + list(tex_map.values())
        if all(os.path.isfile(p) for p in all_paths):
            return mesh_map, tex_map

    t0 = time.perf_counter()
    mesh_dir = TERRAIN_LOD_CACHE_DIR / "meshes"
    tex_dir = TERRAIN_LOD_CACHE_DIR / "textures"
    mesh_dir.mkdir(parents=True, exist_ok=True)
    tex_dir.mkdir(parents=True, exist_ok=True)

    z_vert_master, rgb1024, msn1024, _z5 = _sample_master_grids()

    # Build L4/L8/L16/L32 mip pyramids of master 1024x1024 albedo & normal images
    # Note: world py increases South -> North, while DDS row 0 is North (v=0) -> row H-1 is South (v=1).
    rgb_img = rgb1024[::-1, :, :]
    msn_img = msn1024[::-1, :, :]
    rgb_by_lvl: dict[int, np.ndarray] = {4: rgb_img}
    msn_by_lvl: dict[int, np.ndarray] = {4: msn_img}
    for prev_l, next_l in ((4, 8), (8, 16), (16, 32)):
        rp = rgb_by_lvl[prev_l]
        mp = msn_by_lvl[prev_l]
        rgb_by_lvl[next_l] = 0.25 * (rp[0::2, 0::2] + rp[0::2, 1::2] + rp[1::2, 0::2] + rp[1::2, 1::2])
        msn_by_lvl[next_l] = 0.25 * (mp[0::2, 0::2] + mp[0::2, 1::2] + mp[1::2, 0::2] + mp[1::2, 1::2])

    for lvl, cx, cy in iter_lod_chunks():
        btr_path = mesh_dir / f"{WORLD_NAME}.{lvl}.{cx}.{cy}.BTR"
        btr_path.write_bytes(_build_btr_bytes(lvl, cx, cy, z_vert_master))

        # Tile index in [0..dim-1]
        tx = (cx - LOD_MIN_CELL_X) // lvl
        ty = (cy - LOD_MIN_CELL_Y) // lvl
        dim = LOD_STRIDE // lvl
        row_top = (dim - 1 - ty) * TEX_SIZE
        col_left = tx * TEX_SIZE

        diff_tile = rgb_by_lvl[lvl][row_top : row_top + TEX_SIZE, col_left : col_left + TEX_SIZE]
        norm_tile = msn_by_lvl[lvl][row_top : row_top + TEX_SIZE, col_left : col_left + TEX_SIZE]

        (tex_dir / f"{WORLD_NAME}.{lvl}.{cx}.{cy}.DDS").write_bytes(_build_dxt5_dds_bytes(diff_tile))
        (tex_dir / f"{WORLD_NAME}.{lvl}.{cx}.{cy}_msn.DDS").write_bytes(_build_dxt5_dds_bytes(norm_tile))

    dt = time.perf_counter() - t0
    print(f"[Terrain LOD] Generated 85 .BTR meshes + 170 DXT5 .DDS/_msn textures in {dt:.2f}s -> {TERRAIN_LOD_CACHE_DIR}")
    return mesh_map, tex_map


def verify_terrain_lod() -> None:
    force = "--regen-lod" in sys.argv
    mesh_map, tex_map = ensure_terrain_lod_assets(force_regen=force)
    assert len(mesh_map) == 85, f"Expected 85 .btr meshes, got {len(mesh_map)}"
    assert len(tex_map) == 170, f"Expected 170 .dds textures, got {len(tex_map)}"

    # Binary integrity check across sample L4 & L32 BTR + DDS files
    for key in (
        f"meshes\\terrain\\{WORLD_NAME.lower()}\\{WORLD_NAME.lower()}.4.-12.-12.btr",
        f"meshes\\terrain\\{WORLD_NAME.lower()}\\{WORLD_NAME.lower()}.32.-12.-12.btr",
    ):
        raw = Path(mesh_map[key]).read_bytes()
        assert raw.startswith(b"Gamebryo File Format, Version 20.2.0.7\n")
        assert b"BSMultiBoundNode" in raw and b"BSTriShape" in raw and b"V13SouthernCaliforniaWorld" in raw

    for tkey in (
        f"Textures\\Terrain\\{WORLD_NAME}\\{WORLD_NAME}.4.-12.-12.DDS",
        f"Textures\\Terrain\\{WORLD_NAME}\\{WORLD_NAME}.32.-12.-12_msn.DDS",
    ):
        traw = Path(tex_map[tkey]).read_bytes()
        assert traw[:4] == b"DDS " and traw[84:88] == b"DXT5"
        h, w = struct.unpack_from("<II", traw, 12)
        mips = struct.unpack_from("<I", traw, 28)[0]
        assert (h, w, mips) == (128, 128, 8)
        assert len(traw) == 128 + 21872

    print(f"[OK] v13_terrain_lod verified: {len(mesh_map)} BTRs, {len(tex_map)} DXT5 DDS (128x128, 8 mips, 22000B each).")


if __name__ == "__main__":
    verify_terrain_lod()
