#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
Lightweight Optional Compatibility Patch Builder & Verifier for:
  Vault 13 Chronicles / Crónicas del Refugio 13  <->  America Rising 2

Builds a zero-slot ESL-flagged (.esp, TES4 flag 0x00000200 / ESPFE) optional patch
that relocates the Commonwealth exterior Vault-Tec Mnemosyne Historical Archive
bunker from (-87350.0, 80750.0, 7280.0) [WSW of Vault 111, overlapping AR2's
Vault 111 Government Facility] to an unobstructed, dry, navmeshed hillside
clearing NW of Vault 111 at (-95400.0, 94300.0, 7650.0):
  Delta: (dX = -8050.0, dY = +13550.0, dZ = +370.0)

Strictly leaves ALL Main Files & main release archives untouched.
Outputs FOMOD-ready package to:
  release_nexus/Vault13Chronicles_AR2_EntrancePatch_v2.0.0.zip

Usage:
  python build_optional_ar2_patch.py                 # Build & run full QA locally
  python build_optional_ar2_patch.py --publish-nexus # Upload Optional File to Nexus Mods #111327
"""

from __future__ import annotations

import argparse
import os
import shutil
import struct
import subprocess
import sys
import xml.etree.ElementTree as ET
import zipfile
import zlib

THIS_DIR = os.path.dirname(os.path.abspath(__file__))
REPO_ROOT = os.path.dirname(THIS_DIR)
if THIS_DIR not in sys.path:
    sys.path.insert(0, THIS_DIR)
if REPO_ROOT not in sys.path:
    sys.path.insert(0, REPO_ROOT)

import build_cronicas_refugio_13 as es_builder  # noqa: E402
import pas_to_pex  # noqa: E402

DX = -8050.0
DY = 13550.0
DZ = 370.0

PATCH_VERSION = "2.0.0"
PATCH_ESP_NAME = "Vault13Chronicles_AR2_Patch.esp"
PATCH_BA2_NAME = "Vault13Chronicles_AR2_Patch - Main.ba2"
PATCH_ZIP_NAME = f"Vault13Chronicles_AR2_EntrancePatch_v{PATCH_VERSION}.zip"

WORK_DIR = os.path.join(THIS_DIR, "optional_ar2_patch")
RELEASE_DIR = os.path.join(THIS_DIR, "release_nexus")
PATCH_ZIP_PATH = os.path.join(RELEASE_DIR, PATCH_ZIP_NAME)

MAIN_PROTECTED_FILES = (
    os.path.join(THIS_DIR, "release_out", "Vault13Chronicles.esp"),
    os.path.join(THIS_DIR, "edition_en", "release_out", "Vault13Chronicles.esp"),
    os.path.join(RELEASE_DIR, "Vault13Chronicles_EN_v2.0.0.zip"),
    os.path.join(RELEASE_DIR, "CronicasDelRefugio13_ES_v2.0.0.zip"),
    os.path.join(RELEASE_DIR, "Vault13Chronicles_EN_v1.0.6.zip"),
    os.path.join(RELEASE_DIR, "CronicasDelRefugio13_ES_v1.0.6.zip"),
)

EDITIONS = {
    "en": {
        "src_esp": os.path.join(THIS_DIR, "edition_en", "release_out", "Vault13Chronicles.esp"),
        "src_psc_dir": os.path.join(THIS_DIR, "edition_en", "papyrus_src"),
        "patch_psc_dir": os.path.join(WORK_DIR, "psc_en"),
        "patch_pex_dir": os.path.join(WORK_DIR, "pex_en"),
        "build_dir": os.path.join(WORK_DIR, "build_en"),
        "snam": (
            "Optional ESPFE compatibility patch for Vault 13 Chronicles (English Edition) "
            "& America Rising 2: relocates the Mnemosyne Archive exterior entrance NW of "
            "Vault 111 (-95400, 94300, 7650)."
        ),
    },
    "es": {
        "src_esp": os.path.join(THIS_DIR, "release_out", "Vault13Chronicles.esp"),
        "src_psc_dir": os.path.join(THIS_DIR, "papyrus_src"),
        "patch_psc_dir": os.path.join(WORK_DIR, "psc_es"),
        "patch_pex_dir": os.path.join(WORK_DIR, "pex_es"),
        "build_dir": os.path.join(WORK_DIR, "build_es"),
        "snam": (
            "Parche opcional ESPFE de compatibilidad entre Cronicas del Refugio 13 (Edicion "
            "Espanola) y America Rising 2: reubica la entrada exterior del Archivo Mnemosyne "
            "al NO del Refugio 111 (-95400, 94300, 7650)."
        ),
    },
}

README_AR2_PATCH = """===============================================================================
VAULT 13 CHRONICLES / CRONICAS DEL REFUGIO 13
Optional America Rising 2 Entrance Relocation Patch (v2.0.0)
===============================================================================

[ENGLISH]
What does this optional patch do?
---------------------------------
It relocates the Commonwealth exterior entrance of the Vault-Tec Mnemosyne
Historical Archive bunker from the clearing WSW of Vault 111 (-87350, 80750)
to a clean, dry, navmeshed hillside clearing NW of Vault 111 (-95400, 94300).
This prevents any overlap with America Rising 2's Vault 111 Government
Facility entrance.

Key Technical Notes:
- Lightweight ESPFE (.esp flagged ESL / 0x00000200): consumes ZERO regular
  plugin slots (FE:xxx) and requires ONLY Fallout4.esm + Vault13Chronicles.esp
  (no America Rising 2 master dependency required).
- Universal Compatibility: HEDR v1.00 + BTDX v1 (GNRL) BA2 archive, compatible
  with both Fallout 4 1.10.163 (Pre-Next-Gen / GOG) and 1.10.980+ (Next-Gen / AE).
- Safe for BOTH new games and ongoing v2.0.0+ saves (existing saves auto-shift
  the exterior bunker on load).

Installation:
- Vortex / Mod Organizer 2 (Recommended): Install this archive normally; the
  built-in FOMOD installer will let you pick English Edition or Spanish Edition.
  Load Vault13Chronicles_AR2_Patch.esp AFTER Vault13Chronicles.esp.
- Manual: Copy Vault13Chronicles_AR2_Patch.esp and
  Vault13Chronicles_AR2_Patch - Main.ba2 from either the English\\ or Spanish\\
  folder matching your installed edition into Fallout 4\\Data\\ and enable it.

-------------------------------------------------------------------------------

[ESPANOL]
Que hace este parche opcional?
------------------------------
Reubica la entrada exterior en la Commonwealth del Archivo Historico Mnemosyne
de Vault-Tec desde el claro al OSO del Refugio 111 (-87350, 80750) a una loma
despejada, seca y con navmesh al noroeste del Refugio 111 (-95400, 94300),
eliminando el solapamiento con America Rising 2 (Vault 111 Government Facility).

Notas tecnicas:
- ESPFE ligero (.esp con flag ESL / 0x00000200): ocupa 0 ranuras de plugin
  normales (FE:xxx) y solo requiere Fallout4.esm + Vault13Chronicles.esp (no
  depende de America Rising 2 como maestro).
- Compatibilidad universal: cabecera HEDR v1.00 y archivo BA2 BTDX v1 (GNRL),
  valido tanto para Fallout 4 1.10.163 (Pre-Next-Gen / GOG) como 1.10.980+.
- Compatible tanto con partidas nuevas como con partidas en curso v2.0.0+
  (reubica automaticamente las piezas exteriores al cargar).

Instalacion:
- Vortex / Mod Organizer 2 (Recomendado): Instala el .zip normalmente; el
  instalador FOMOD te permitira elegir Edicion Inglesa o Edicion Espanola.
  Coloca Vault13Chronicles_AR2_Patch.esp DESPUES de Vault13Chronicles.esp.
- Manual: Copia Vault13Chronicles_AR2_Patch.esp y
  Vault13Chronicles_AR2_Patch - Main.ba2 desde la carpeta English\\ o Spanish\\
  segun tu edicion a Fallout 4\\Data\\ y activa el plugin.

License / Licencia: MIT License & 100% Open Modding Permissions (OutKast).
"""

RELOCATE_FN_PAPYRUS = """Function RelocateMnemosyneExteriorForAR2Patch()
    ObjectReference extDoor = Game.GetFormFromFile(0x00003005, "Vault13Chronicles.esp") as ObjectReference
    if extDoor != None && (Math.Abs(extDoor.GetPositionX() - (-96792.0)) > 15.0 || Math.Abs(extDoor.GetPositionY() - 94044.0) > 15.0)
        if extDoor.Is3DLoaded()
            extDoor.DisableNoWait()
        endif
        extDoor.SetPosition(-96792.0, 94044.0, 7650.0)
        extDoor.SetAngle(0.0, 0.0, 90.0)
        if extDoor.IsDisabled()
            extDoor.EnableNoWait()
        endif
    endif
    ObjectReference extFT = Game.GetFormFromFile(0x00003007, "Vault13Chronicles.esp") as ObjectReference
    if extFT != None && (Math.Abs(extFT.GetPositionX() - (-95050.0)) > 15.0 || Math.Abs(extFT.GetPositionY() - 94300.0) > 15.0)
        extFT.SetPosition(-95050.0, 94300.0, 7610.0)
        extFT.SetAngle(0.0, 0.0, 90.0)
    endif
    ObjectReference newMapMarker = Game.GetFormFromFile(0x00003009, "Vault13Chronicles.esp") as ObjectReference
    if newMapMarker != None && (Math.Abs(newMapMarker.GetPositionX() - (-95400.0)) > 15.0 || Math.Abs(newMapMarker.GetPositionY() - 94300.0) > 15.0)
        newMapMarker.SetPosition(-95400.0, 94300.0, 7673.0)
        newMapMarker.SetAngle(0.0, 0.0, 0.0)
    endif
    ObjectReference portalMarker = Game.GetFormFromFile(0x0000300A, "Vault13Chronicles.esp") as ObjectReference
    if portalMarker != None && portalMarker.GetPositionY() < 88000.0
        portalMarker.SetPosition(-95850.0, 93850.0, 7650.0)
        portalMarker.SetAngle(0.0, 0.0, 0.0)
    endif
    int rIdx = 0
    while rIdx <= 92
        int rFid = 0x00003200 + rIdx
        ObjectReference pRef = Game.GetFormFromFile(rFid, "Vault13Chronicles.esp") as ObjectReference
        if pRef != None && pRef.GetPositionY() < 88000.0
            if pRef.Is3DLoaded()
                pRef.DisableNoWait()
            endif
            pRef.SetPosition(pRef.GetPositionX() - 8050.0, pRef.GetPositionY() + 13550.0, pRef.GetPositionZ() + 370.0)
            if rFid != 0x0000321D && rFid != 0x0000321E && pRef.IsDisabled()
                pRef.EnableNoWait()
            endif
        endif
        rIdx += 1
    endwhile
EndFunction

"""


def snapshot_protected_files() -> dict[str, tuple[int, int]]:
    snap: dict[str, tuple[int, int]] = {}
    for path in MAIN_PROTECTED_FILES:
        if not os.path.isfile(path):
            raise FileNotFoundError(f"Expected main release artifact missing: {path}")
        st = os.stat(path)
        snap[path] = (st.st_size, st.st_mtime_ns)
    return snap


def verify_protected_files_unchanged(before: dict[str, tuple[int, int]]) -> None:
    for path, (sz, mtime_ns) in before.items():
        st = os.stat(path)
        if st.st_size != sz or st.st_mtime_ns != mtime_ns:
            raise RuntimeError(
                f"MAIN FILE VIOLATION: {path} changed during optional patch build!"
            )


def _unpack_record_payload(raw_rec: bytes) -> tuple[str, int, int, int, int, bytes]:
    rt = raw_rec[:4].decode("ascii")
    sz, flg, fid, _vc, fver, v2 = struct.unpack_from("<IIIIHH", raw_rec, 4)
    pay = raw_rec[24 : 24 + sz]
    if flg & 0x00040000:
        pay = zlib.decompress(pay[4:])
    return rt, fid, flg, fver, v2, pay


def _iter_subrecords(pay: bytes) -> list[tuple[bytes, bytes]]:
    subs: list[tuple[bytes, bytes]] = []
    pos = 0
    next_sz32: int | None = None
    while pos + 6 <= len(pay):
        st = pay[pos : pos + 4]
        ss = struct.unpack_from("<H", pay, pos + 4)[0]
        if next_sz32 is not None:
            ss = next_sz32
            next_sz32 = None
        if st == b"XXXX":
            next_sz32 = struct.unpack_from("<I", pay, pos + 6)[0]
            pos += 6 + ss
            continue
        subs.append((st, pay[pos + 6 : pos + 6 + ss]))
        pos += 6 + ss
    if pos != len(pay):
        raise ValueError(f"Subrecord walk mismatch: pos={pos} len={len(pay)}")
    return subs


def _pack_subrecords(subs: list[tuple[bytes, bytes]]) -> bytes:
    out = bytearray()
    for st, sv in subs:
        out.extend(es_builder.pack_sub(st.decode("ascii"), sv))
    return bytes(out)


def _shift_refr_subrecord(
    raw_rec: bytes,
    target_sub: bytes,
    dx: float,
    dy: float,
    dz: float,
) -> bytes:
    rt, fid, flg, fver, v2, pay = _unpack_record_payload(raw_rec)
    assert rt == "REFR"
    subs = _iter_subrecords(pay)
    new_subs: list[tuple[bytes, bytes]] = []
    shifted = False
    for st, sv in subs:
        if st == target_sub:
            if target_sub == b"XTEL":
                if len(sv) != 36:
                    raise ValueError(f"REFR 0x{fid:08X} XTEL unexpected len {len(sv)}")
                dest, x, y, z, rx, ry, rz, f1, f2 = struct.unpack("<I6fII", sv)
                sv = struct.pack("<I6fII", dest, x + dx, y + dy, z + dz, rx, ry, rz, f1, f2)
                shifted = True
            elif target_sub == b"DATA":
                if len(sv) != 24:
                    raise ValueError(f"REFR 0x{fid:08X} DATA unexpected len {len(sv)}")
                x, y, z, rx, ry, rz = struct.unpack("<6f", sv)
                sv = struct.pack("<6f", x + dx, y + dy, z + dz, rx, ry, rz)
                shifted = True
            else:
                raise ValueError(f"Unsupported target subrecord: {target_sub!r}")
        new_subs.append((st, sv))
    if not shifted:
        raise RuntimeError(f"REFR 0x{fid:08X} missing subrecord {target_sub!r}")
    return es_builder.pack_record(
        "REFR",
        fid,
        _pack_subrecords(new_subs),
        flags=flg & ~0x00040000,
        fver=fver,
        v2=v2,
    )


def _count_esp_items(buf: bytes, s: int, e: int) -> int:
    cnt = 0
    q = s
    while q < e:
        rt_b = buf[q : q + 4]
        sz_b = struct.unpack_from("<I", buf, q + 4)[0]
        cnt += 1
        if rt_b == b"GRUP":
            cnt += _count_esp_items(buf, q + 24, q + sz_b)
            q += sz_b
        else:
            q += 24 + sz_b
    return cnt


def _extract_source_records(src_esp_path: str) -> tuple[bytes, bytes, bytes, bytes, list[bytes]]:
    with open(src_esp_path, "rb") as f:
        buf = f.read()

    cell_2000_raw: bytes | None = None
    refr_2001_raw: bytes | None = None
    wrld_3c_raw: bytes | None = None
    cell_18aa2_raw: bytes | None = None
    enabled_18aa2_raw: list[bytes] = []

    def walk(s: int, e: int, cur_grup8_cell: int | None = None) -> None:
        nonlocal cell_2000_raw, refr_2001_raw, wrld_3c_raw, cell_18aa2_raw
        q = s
        while q < e:
            rt = buf[q : q + 4]
            sz = struct.unpack_from("<I", buf, q + 4)[0]
            if rt == b"TES4":
                q += 24 + sz
                continue
            if rt == b"GRUP":
                gt = struct.unpack_from("<I", buf, q + 12)[0]
                lb = struct.unpack_from("<I", buf, q + 8)[0]
                if gt == 0 and buf[q + 8 : q + 12] not in (b"CELL", b"WRLD"):
                    q += sz
                    continue
                walk(q + 24, q + sz, lb if gt == 8 else cur_grup8_cell)
                q += sz
            else:
                fid = struct.unpack_from("<I", buf, q + 12)[0]
                flg = struct.unpack_from("<I", buf, q + 8)[0]
                raw = buf[q : q + 24 + sz]
                if rt == b"CELL" and fid == 0x01002000:
                    cell_2000_raw = raw
                elif rt == b"REFR" and fid == 0x01002001:
                    refr_2001_raw = raw
                elif rt == b"WRLD" and fid == 0x0000003C:
                    wrld_3c_raw = raw
                elif rt == b"CELL" and fid == 0x00018AA2:
                    cell_18aa2_raw = raw
                elif rt == b"REFR" and cur_grup8_cell == 0x00018AA2:
                    if not (flg & 0x0800):
                        enabled_18aa2_raw.append(raw)
                q += 24 + sz

    walk(0, len(buf))
    if cell_2000_raw is None or refr_2001_raw is None or wrld_3c_raw is None or cell_18aa2_raw is None:
        raise RuntimeError(f"Failed to locate required base records in {src_esp_path}")
    if len(enabled_18aa2_raw) != 97:
        raise RuntimeError(
            f"Expected 97 enabled REFRs in 0x00018AA2 in {src_esp_path}, found {len(enabled_18aa2_raw)}"
        )
    return cell_2000_raw, refr_2001_raw, wrld_3c_raw, cell_18aa2_raw, enabled_18aa2_raw


def build_patch_esp(edition_key: str, cfg: dict[str, str]) -> str:
    cell_2000_raw, refr_2001_raw, wrld_3c_raw, cell_18aa2_raw, enabled_18aa2_raw = (
        _extract_source_records(cfg["src_esp"])
    )

    patched_2001 = _shift_refr_subrecord(refr_2001_raw, b"XTEL", DX, DY, DZ)
    patched_18aa2_refs = bytearray()
    for raw_r in enabled_18aa2_raw:
        patched_18aa2_refs.extend(_shift_refr_subrecord(raw_r, b"DATA", DX, DY, DZ))

    # CELL 0x01002000 hierarchy: GRUP "CELL" (0) -> Block 2 (2) -> Sub-Block 9 (3) -> CELL + GRUP 6 -> GRUP 8 -> REFR 0x01002001
    c_g8 = b"GRUP" + struct.pack("<IIIII", 24 + len(patched_2001), 0x01002000, 8, 0, 0) + patched_2001
    c_g6 = b"GRUP" + struct.pack("<IIIII", 24 + len(c_g8), 0x01002000, 6, 0, 0) + c_g8
    cell_2000_block = cell_2000_raw + c_g6
    c_sub = b"GRUP" + struct.pack("<IIIII", 24 + len(cell_2000_block), 9, 3, 0, 0) + cell_2000_block
    c_blk = b"GRUP" + struct.pack("<IIIII", 24 + len(c_sub), 2, 2, 0, 0) + c_sub
    grup_cell = es_builder.pack_grup_top(b"CELL", c_blk)

    # WRLD 0x0000003C hierarchy: GRUP "WRLD" (0) -> WRLD + GRUP 1 -> CELL 0x00018AA2 + GRUP 6 -> GRUP 8 -> 97 REFRs
    w_g8 = (
        b"GRUP"
        + struct.pack("<IIIII", 24 + len(patched_18aa2_refs), 0x00018AA2, 8, 0, 0)
        + bytes(patched_18aa2_refs)
    )
    w_g6 = b"GRUP" + struct.pack("<IIIII", 24 + len(w_g8), 0x00018AA2, 6, 0, 0) + w_g8
    w_g1_body = cell_18aa2_raw + w_g6
    w_g1 = b"GRUP" + struct.pack("<IIIII", 24 + len(w_g1_body), 0x0000003C, 1, 0, 0) + w_g1_body
    grup_wrld = es_builder.pack_grup_top(b"WRLD", wrld_3c_raw + w_g1)

    all_grups = grup_cell + grup_wrld
    total_items = _count_esp_items(all_grups, 0, len(all_grups))

    # ESPFE header: extension .esp + TES4 flags = 0x00000200 (ESL Light Plugin flag ONLY)
    tes4_subs = (
        es_builder.pack_sub("HEDR", struct.pack("<fII", 1.0, total_items, 0x00000800))
        + es_builder.pack_zstr("CNAM", "OutKast & Antigravity")
        + es_builder.pack_zstr("SNAM", cfg["snam"])
        + es_builder.pack_zstr("MAST", "Fallout4.esm")
        + es_builder.pack_sub("DATA", struct.pack("<Q", 0))
        + es_builder.pack_zstr("MAST", "Vault13Chronicles.esp")
        + es_builder.pack_sub("DATA", struct.pack("<Q", 0))
    )
    tes4_rec = es_builder.pack_record("TES4", 0, tes4_subs, flags=0x00000200)

    os.makedirs(cfg["build_dir"], exist_ok=True)
    dst_esp = os.path.join(cfg["build_dir"], PATCH_ESP_NAME)
    with open(dst_esp, "wb") as wf:
        wf.write(tes4_rec + all_grups)
    print(f"[ESP {edition_key.upper()}] Built {dst_esp} ({os.path.getsize(dst_esp):,} bytes, {total_items} items)")
    return dst_esp


def build_patch_ba2(edition_key: str, cfg: dict[str, str]) -> str:
    src_psc = os.path.join(cfg["src_psc_dir"], "V13Act1QuestScript.psc")
    with open(src_psc, "r", encoding="utf-8") as rf:
        text = rf.read()

    exact_replacements = [
        (
            "extDoorSync.SetPosition(-88742.0, 80494.0, 7280.0)",
            "extDoorSync.SetPosition(-96792.0, 94044.0, 7650.0)",
        ),
        (
            "extDoor.SetPosition(-88742.0, 80494.0, 7280.0)",
            "extDoor.SetPosition(-96792.0, 94044.0, 7650.0)",
        ),
        (
            "extFT.SetPosition(-87000.0, 80750.0, 7240.0)",
            "extFT.SetPosition(-95050.0, 94300.0, 7610.0)",
        ),
        (
            "newMapMarker.SetPosition(-87350.0, 80750.0, 7303.0)",
            "newMapMarker.SetPosition(-95400.0, 94300.0, 7673.0)",
        ),
        (
            "extDoorCheck.GetPositionX() < -88760.0 || extDoorCheck.GetPositionX() > -88720.0 || extDoorCheck.GetPositionY() < 80470.0 || extDoorCheck.GetPositionY() > 80520.0",
            "extDoorCheck.GetPositionX() < -96810.0 || extDoorCheck.GetPositionX() > -96770.0 || extDoorCheck.GetPositionY() < 94020.0 || extDoorCheck.GetPositionY() > 94070.0",
        ),
    ]
    for old_s, new_s in exact_replacements:
        cnt = text.count(old_s)
        if cnt != 1:
            raise RuntimeError(
                f"Expected exact 1 occurrence of {old_s!r} in {src_psc}, found {cnt}"
            )
        text = text.replace(old_s, new_s)

    anchor = "Function EnableMnemosyneAndVault13()\n"
    if anchor not in text:
        anchor = "Function EnableMnemosyneAndVault13()\r\n"
    if text.count(anchor) != 1:
        raise RuntimeError(f"Could not uniquely locate {anchor!r} in {src_psc}")
    text = text.replace(
        anchor,
        RELOCATE_FN_PAPYRUS + anchor + "    RelocateMnemosyneExteriorForAR2Patch()\n",
    )

    os.makedirs(cfg["patch_psc_dir"], exist_ok=True)
    os.makedirs(cfg["patch_pex_dir"], exist_ok=True)
    dst_psc = os.path.join(cfg["patch_psc_dir"], "V13Act1QuestScript.psc")
    with open(dst_psc, "w", encoding="utf-8", newline="\n") as wf:
        wf.write(text)

    base_scripts = os.path.join(es_builder.FO4_DATA_DIR, "Scripts", "Source", "Base")
    import_dirs = f"{cfg['patch_psc_dir']};{base_scripts};{cfg['src_psc_dir']}"
    pas_to_pex.compile_psc_dir_to_pex(
        cfg["patch_psc_dir"],
        cfg["patch_pex_dir"],
        import_dirs,
        es_builder.PAPYRUS_COMPILER,
    )

    dst_pex = os.path.join(cfg["patch_pex_dir"], "V13Act1QuestScript.pex")
    if not os.path.isfile(dst_pex):
        raise FileNotFoundError(f"PapyrusCompiler did not emit {dst_pex}")

    dst_ba2 = os.path.join(cfg["build_dir"], PATCH_BA2_NAME)
    es_builder.build_ba2_archive(dst_ba2, {"scripts\\v13act1questscript.pex": dst_pex})
    print(f"[BA2 {edition_key.upper()}] Built {dst_ba2} ({os.path.getsize(dst_ba2):,} bytes)")
    return dst_ba2


def package_fomod_zip(built_paths: dict[str, tuple[str, str]]) -> str:
    os.makedirs(WORK_DIR, exist_ok=True)
    os.makedirs(RELEASE_DIR, exist_ok=True)

    info_xml = (
        "<fomod>\n"
        "  <Name>Vault 13 Chronicles - America Rising 2 Entrance Relocation Patch</Name>\n"
        "  <Author>OutKast</Author>\n"
        f"  <Version>{PATCH_VERSION}</Version>\n"
        "  <Description>Lightweight zero-slot (ESPFE) optional compatibility patch moving the Vault-Tec Mnemosyne Historical Archive exterior entrance NW of Vault 111 (-95400, 94300, 7650) to eliminate overlap with America Rising 2.</Description>\n"
        "  <Website>https://www.nexusmods.com/fallout4/mods/111327</Website>\n"
        "</fomod>\n"
    )

    module_xml = (
        '<?xml version="1.0" encoding="utf-8"?>\n'
        '<config xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xsi:noNamespaceSchemaLocation="http://qconsulting.ca/fo3/ModConfig5.0.xsd">\n'
        "  <moduleName>Vault 13 Chronicles - America Rising 2 Entrance Relocation Patch</moduleName>\n"
        '  <installSteps order="Explicit">\n'
        '    <installStep name="Select Your Installed Language Edition / Selecciona tu Edicion">\n'
        '      <optionalFileGroups order="Explicit">\n'
        '        <group name="Language Edition / Edicion de Idioma" type="SelectExactlyOne">\n'
        '          <plugins order="Explicit">\n'
        '            <plugin name="English Edition">\n'
        "              <description>Installs the zero-slot (ESPFE) America Rising 2 entrance relocation patch matching Vault 13 Chronicles (English Edition).</description>\n"
        "              <files>\n"
        '                <folder source="English" destination="" priority="0" />\n'
        '                <file source="README_AR2_PATCH.txt" destination="README_AR2_PATCH.txt" priority="0" />\n'
        "              </files>\n"
        "              <typeDescriptor>\n"
        '                <type name="Recommended" />\n'
        "              </typeDescriptor>\n"
        "            </plugin>\n"
        '            <plugin name="Spanish Edition (Edicion en Espanol)">\n'
        "              <description>Instala el parche ligero sin ranuras (ESPFE) que reubica la entrada para compatibilidad con America Rising 2 (Edicion en Espanol).</description>\n"
        "              <files>\n"
        '                <folder source="Spanish" destination="" priority="0" />\n'
        '                <file source="README_AR2_PATCH.txt" destination="README_AR2_PATCH.txt" priority="0" />\n'
        "              </files>\n"
        "              <typeDescriptor>\n"
        '                <type name="Optional" />\n'
        "              </typeDescriptor>\n"
        "            </plugin>\n"
        "          </plugins>\n"
        "        </group>\n"
        "      </optionalFileGroups>\n"
        "    </installStep>\n"
        "  </installSteps>\n"
        "</config>\n"
    )

    fomod_dir = os.path.join(WORK_DIR, "fomod")
    os.makedirs(fomod_dir, exist_ok=True)
    info_path = os.path.join(fomod_dir, "info.xml")
    module_path = os.path.join(fomod_dir, "ModuleConfig.xml")
    readme_path = os.path.join(WORK_DIR, "README_AR2_PATCH.txt")

    with open(info_path, "w", encoding="utf-8", newline="\n") as wf:
        wf.write(info_xml)
    with open(module_path, "w", encoding="utf-8", newline="\n") as wf:
        wf.write(module_xml)
    with open(readme_path, "w", encoding="utf-8", newline="\n") as wf:
        wf.write(README_AR2_PATCH)

    if os.path.exists(PATCH_ZIP_PATH):
        os.remove(PATCH_ZIP_PATH)

    with zipfile.ZipFile(PATCH_ZIP_PATH, "w", compression=zipfile.ZIP_DEFLATED, compresslevel=9) as zf:
        zf.write(info_path, "fomod/info.xml")
        zf.write(module_path, "fomod/ModuleConfig.xml")
        zf.write(readme_path, "README_AR2_PATCH.txt")
        for folder, ed_key in (("English", "en"), ("Spanish", "es")):
            esp_path, ba2_path = built_paths[ed_key]
            zf.write(esp_path, f"{folder}/{PATCH_ESP_NAME}")
            zf.write(ba2_path, f"{folder}/{PATCH_BA2_NAME}")

    print(f"[ZIP] Packaged {PATCH_ZIP_PATH} ({os.path.getsize(PATCH_ZIP_PATH):,} bytes)")
    return PATCH_ZIP_PATH


def verify_patch_esp_binary(esp_bytes: bytes, src_esp_path: str, label: str) -> None:
    rt, fid, flg, _fv, _v2, pay = _unpack_record_payload(esp_bytes)
    assert rt == "TES4" and fid == 0, f"{label}: invalid TES4"
    assert flg == 0x00000200, f"{label}: TES4 flags=0x{flg:08X} != 0x00000200 (ESPFE)"
    subs = _iter_subrecords(pay)
    hedr = next(sv for st, sv in subs if st == b"HEDR")
    ver, rec_cnt, next_id = struct.unpack("<fII", hedr)
    assert abs(ver - 1.0) < 1e-6, f"{label}: HEDR version {ver} != 1.0"
    masts = [sv[:-1].decode("utf-8") for st, sv in subs if st == b"MAST"]
    assert masts == ["Fallout4.esm", "Vault13Chronicles.esp"], f"{label}: bad MAST {masts}"

    # Verify item count
    sz_tes4 = struct.unpack_from("<I", esp_bytes, 4)[0]
    body_start = 24 + sz_tes4
    counted = _count_esp_items(esp_bytes, body_start, len(esp_bytes))
    assert rec_cnt == counted, f"{label}: HEDR item count {rec_cnt} != {counted}"

    # Load expected unshifted coords from source ESP
    _c2000, src_2001_raw, _w3c, _c18aa2, src_18aa2_list = _extract_source_records(src_esp_path)
    src_2001_xtel = next(
        struct.unpack("<I6fII", sv)
        for st, sv in _iter_subrecords(_unpack_record_payload(src_2001_raw)[5])
        if st == b"XTEL"
    )
    src_2001_data = next(
        struct.unpack("<6f", sv)
        for st, sv in _iter_subrecords(_unpack_record_payload(src_2001_raw)[5])
        if st == b"DATA"
    )
    src_18aa2_data: dict[int, tuple[float, ...]] = {}
    for rraw in src_18aa2_list:
        _, rfid, _, _, _, rpay = _unpack_record_payload(rraw)
        dval = next(struct.unpack("<6f", sv) for st, sv in _iter_subrecords(rpay) if st == b"DATA")
        src_18aa2_data[rfid] = dval

    patch_refrs: dict[int, tuple[bytes, int]] = {}

    def walk_patch(s: int, e: int) -> None:
        q = s
        while q < e:
            prt = esp_bytes[q : q + 4]
            psz = struct.unpack_from("<I", esp_bytes, q + 4)[0]
            if prt == b"GRUP":
                walk_patch(q + 24, q + psz)
                q += psz
            else:
                pfid = struct.unpack_from("<I", esp_bytes, q + 12)[0]
                master_idx = (pfid >> 24) & 0xFF
                assert master_idx in (0, 1), f"{label}: FormID 0x{pfid:08X} outside master 0x00/0x01"
                if prt == b"REFR":
                    patch_refrs[pfid] = (esp_bytes[q : q + 24 + psz], struct.unpack_from("<I", esp_bytes, q + 8)[0])
                q += 24 + psz

    walk_patch(body_start, len(esp_bytes))
    assert 0x01002001 in patch_refrs, f"{label}: missing 0x01002001"
    assert len(patch_refrs) == 98, f"{label}: expected 98 REFRs (1 + 97), got {len(patch_refrs)}"

    # Verify 0x01002001 XTEL shifted & DATA untouched
    _, _, _, _, _, p2001_pay = _unpack_record_payload(patch_refrs[0x01002001][0])
    p2001_subs = _iter_subrecords(p2001_pay)
    p2001_xtel = next(struct.unpack("<I6fII", sv) for st, sv in p2001_subs if st == b"XTEL")
    p2001_data = next(struct.unpack("<6f", sv) for st, sv in p2001_subs if st == b"DATA")
    assert abs(p2001_xtel[1] - (src_2001_xtel[1] + DX)) < 1e-4 and abs(p2001_xtel[1] - (-96664.0)) < 1e-4
    assert abs(p2001_xtel[2] - (src_2001_xtel[2] + DY)) < 1e-4 and abs(p2001_xtel[2] - 94044.0) < 1e-4
    assert abs(p2001_xtel[3] - (src_2001_xtel[3] + DZ)) < 1e-4 and abs(p2001_xtel[3] - 7650.0) < 1e-4
    for a, b in zip(p2001_data, src_2001_data):
        assert abs(a - b) < 1e-5, f"{label}: 0x01002001 DATA changed unexpectedly!"

    # Verify all 97 exterior REFRs shifted by exact DX, DY, DZ
    for rfid, orig_d in src_18aa2_data.items():
        assert rfid in patch_refrs, f"{label}: missing 0x{rfid:08X}"
        rraw, rflg = patch_refrs[rfid]
        assert not (rflg & 0x0800), f"{label}: 0x{rfid:08X} unexpectedly disabled"
        _, _, _, _, _, rpay = _unpack_record_payload(rraw)
        rsubs = _iter_subrecords(rpay)
        nd = next(struct.unpack("<6f", sv) for st, sv in rsubs if st == b"DATA")
        assert abs(nd[0] - (orig_d[0] + DX)) < 1e-3, f"{label}: 0x{rfid:08X} X mismatch"
        assert abs(nd[1] - (orig_d[1] + DY)) < 1e-3, f"{label}: 0x{rfid:08X} Y mismatch"
        assert abs(nd[2] - (orig_d[2] + DZ)) < 1e-3, f"{label}: 0x{rfid:08X} Z mismatch"
        if rfid == 0x01003005:
            assert abs(nd[0] - (-96792.0)) < 1e-3 and abs(nd[1] - 94044.0) < 1e-3 and abs(nd[2] - 7650.0) < 1e-3
            xt = next(struct.unpack("<I6fII", sv) for st, sv in rsubs if st == b"XTEL")
            assert abs(xt[1] - 192.0) < 1e-4 and abs(xt[2] - (-320.0)) < 1e-4 and abs(xt[3] - 128.0) < 1e-4

    print(f"  [QA ESP {label}] PASS: TES4 0x0200 ESPFE, HEDR 1.0, MAST clean, 1 XTEL + 97 DATA verified!")


def verify_patch_ba2_binary(ba2_bytes: bytes, label: str) -> None:
    magic, ver, kind, count, name_tbl_ofs = struct.unpack_from("<4sI4sIQ", ba2_bytes, 0)
    assert magic == b"BTDX", f"{label}: bad BA2 magic {magic!r}"
    assert ver == 1, f"{label}: BA2 version {ver} != 1"
    assert kind == b"GNRL", f"{label}: BA2 kind {kind!r} != GNRL"
    assert count == 1, f"{label}: expected 1 BA2 file, got {count}"

    _nh, _ext, _dh, _unk, offset, packed_sz, unpacked_sz, _pad = struct.unpack_from(
        "<I4sIIQIII", ba2_bytes, 24
    )
    name_len = struct.unpack_from("<H", ba2_bytes, name_tbl_ofs)[0]
    entry_name = ba2_bytes[name_tbl_ofs + 2 : name_tbl_ofs + 2 + name_len].decode("utf-8")
    assert entry_name.lower() == "scripts\\v13act1questscript.pex", f"{label}: unexpected BA2 entry {entry_name}"

    raw_pex = (
        zlib.decompress(ba2_bytes[offset : offset + packed_sz])
        if packed_sz > 0
        else ba2_bytes[offset : offset + unpacked_sz]
    )
    for forbidden in (b"[SALTO DIRECTO", b"[DIRECT JUMP"):
        assert forbidden not in raw_pex, f"{label}: forbidden debug marker {forbidden!r}"

    # Verify Papyrus PEX bytecode float constants & relocation function
    assert b"RelocateMnemosyneExteriorForAR2Patch" in raw_pex, f"{label}: missing relocation fn in PEX"
    for new_val in (96792.0, 94044.0, 95400.0, 94300.0):
        assert struct.pack("<f", new_val) in raw_pex, f"{label}: missing new float {new_val} in PEX"
    for old_val in (88742.0, 80494.0, 87350.0, 88760.0):
        assert struct.pack("<f", old_val) not in raw_pex, f"{label}: stale old float {old_val} in PEX!"

    print(f"  [QA BA2 {label}] PASS: BTDX GNRL v1, 1 PEX entry, new coordinates active & 0 stale coords!")


def verify_optional_zip(zip_path: str) -> None:
    assert os.path.isfile(zip_path), f"Missing zip: {zip_path}"
    zip_sz = os.path.getsize(zip_path)
    assert zip_sz < 250 * 1024, f"Optional zip too large: {zip_sz} bytes"

    expected_entries = {
        "fomod/info.xml",
        "fomod/ModuleConfig.xml",
        "README_AR2_PATCH.txt",
        f"English/{PATCH_ESP_NAME}",
        f"English/{PATCH_BA2_NAME}",
        f"Spanish/{PATCH_ESP_NAME}",
        f"Spanish/{PATCH_BA2_NAME}",
    }
    with zipfile.ZipFile(zip_path, "r") as zf:
        bad = zf.testzip()
        assert bad is None, f"Corrupt ZIP entry: {bad}"
        actual = set(zf.namelist())
        assert actual == expected_entries, f"Unexpected ZIP entries: {sorted(actual)}"

        # Parse both FOMOD XML files
        ET.fromstring(zf.read("fomod/info.xml").decode("utf-8"))
        ET.fromstring(zf.read("fomod/ModuleConfig.xml").decode("utf-8"))

        # Verify packaged binaries directly from the ZIP
        verify_patch_esp_binary(zf.read(f"English/{PATCH_ESP_NAME}"), EDITIONS["en"]["src_esp"], "EN")
        verify_patch_ba2_binary(zf.read(f"English/{PATCH_BA2_NAME}"), "EN")
        verify_patch_esp_binary(zf.read(f"Spanish/{PATCH_ESP_NAME}"), EDITIONS["es"]["src_esp"], "ES")
        verify_patch_ba2_binary(zf.read(f"Spanish/{PATCH_BA2_NAME}"), "ES")

    print(f"[QA ZIP] ALL CHECKS PASSED: {zip_path} ({zip_sz / 1024:.1f} KB, 7/7 entries verified)")


def publish_optional_patch_to_nexus() -> None:
    import publish_nexus_update as pnu

    if not os.path.isfile(PATCH_ZIP_PATH):
        raise FileNotFoundError(f"Build optional zip first: {PATCH_ZIP_PATH}")

    verify_optional_zip(PATCH_ZIP_PATH)
    api_key = pnu.load_nexus_api_key()
    mod_uid = str(pnu.MOD_REGISTRY["vault_13_chronicles"]["mod_uid"])
    upload_id = pnu.upload_archive_multipart(api_key, PATCH_ZIP_PATH)
    file_id = pnu.create_new_mod_file(
        api_key=api_key,
        mod_uid=mod_uid,
        upload_id=upload_id,
        display_name="America Rising 2 - Entrance Patch (EN - ES)",
        version=PATCH_VERSION,
        description=(
            "Optional lightweight zero-slot (ESPFE) patch for players running America Rising 2 - "
            "Legacy of the Enclave. Relocates the Vault-Tec Mnemosyne Historical Archive exterior "
            "bunker to an unobstructed NW clearing (-95400, 94300, 7650) with FOMOD selector for "
            "English and Spanish editions. Compiled against v2.0.0; 1.10.163 + Next-Gen/AE."
        ),
        category="optional",
        primary_mod_manager_download=False,
        allow_mod_manager_download=True,
        show_requirements_pop_up=False,
        update_mod_version=False,
    )
    print(f"[Nexus] Published Optional File ID={file_id} on mod_uid={mod_uid}")


def main() -> None:
    parser = argparse.ArgumentParser(
        description="Build & verify optional America Rising 2 entrance relocation patch for Vault 13 Chronicles"
    )
    parser.add_argument(
        "--publish-nexus",
        action="store_true",
        help="Upload the optional patch ZIP to Nexus Mods (#111327) under Optional Files (ONLY after explicit user approval).",
    )
    args = parser.parse_args()

    if args.publish_nexus:
        publish_optional_patch_to_nexus()
        return

    before_snap = snapshot_protected_files()

    if os.path.exists(WORK_DIR):
        shutil.rmtree(WORK_DIR)
    os.makedirs(WORK_DIR, exist_ok=True)

    built_paths: dict[str, tuple[str, str]] = {}
    for ed_key, cfg in EDITIONS.items():
        esp_path = build_patch_esp(ed_key, cfg)
        ba2_path = build_patch_ba2(ed_key, cfg)
        built_paths[ed_key] = (esp_path, ba2_path)

    zip_path = package_fomod_zip(built_paths)
    verify_optional_zip(zip_path)
    verify_protected_files_unchanged(before_snap)
    print(f"[PROTECT] PASS: All {len(before_snap)} main release files/archives remain 100% untouched.")


if __name__ == "__main__":
    main()
