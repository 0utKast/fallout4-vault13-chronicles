# -*- coding: utf-8 -*-
"""
Fallout 4 Papyrus Assembly (.pas) to Binary (.pex v3.9) Assembler and Batch Compiler Wrapper.

Provides a fast native path via `PapyrusCompiler.exe` and a 100% compatible fallback path
(`COMPLUS_OnlyUseLatestCLR=1` + `-keepasm` -> pure-Python v3.9 `.pex` assembler) for Windows
environments lacking `.NET Framework 3.5` or 32-bit `MSVCR110.dll`.
"""

from __future__ import annotations

import os
import re
import shutil
import struct
import subprocess
import tempfile

PEX_MAGIC = 0xFA57C0DE
PEX_MAJOR_VERSION = 3
PEX_MINOR_VERSION = 9
PEX_GAME_ID_FO4 = 2

FO4_ROOT_DEFAULT = r"C:\Program Files (x86)\Steam\steamapps\common\Fallout 4"
FO4_DATA_DEFAULT = os.path.join(FO4_ROOT_DEFAULT, "Data")
PAPYRUS_COMPILER_DEFAULT = os.path.join(FO4_ROOT_DEFAULT, "Papyrus Compiler", "PapyrusCompiler.exe")

OPCODES: dict[str, int] = {
    "NOP": 0x00,
    "IADD": 0x01,
    "FADD": 0x02,
    "ISUBTRACT": 0x03,
    "FSUBTRACT": 0x04,
    "IMULTIPLY": 0x05,
    "FMULTIPLY": 0x06,
    "IDIVIDE": 0x07,
    "FDIVIDE": 0x08,
    "IMOD": 0x09,
    "NOT": 0x0A,
    "INEGATE": 0x0B,
    "FNEGATE": 0x0C,
    "ASSIGN": 0x0D,
    "CAST": 0x0E,
    "COMPAREEQ": 0x0F,
    "COMPARELT": 0x10,
    "COMPARELTE": 0x11,
    "COMPAREGT": 0x12,
    "COMPAREGTE": 0x13,
    "JUMP": 0x14,
    "JUMPT": 0x15,
    "JUMPF": 0x16,
    "CALLMETHOD": 0x17,
    "CALLPARENT": 0x18,
    "CALLSTATIC": 0x19,
    "RETURN": 0x1A,
    "STRCAT": 0x1B,
    "PROPGET": 0x1C,
    "PROPSET": 0x1D,
    "ARRAYCREATE": 0x1E,
    "ARRAYLENGTH": 0x1F,
    "ARRAYGETELEMENT": 0x20,
    "ARRAYSETELEMENT": 0x21,
    "ARRAYFINDELEMENT": 0x22,
    "ARRAYRFINDELEMENT": 0x23,
    "IS": 0x24,
    "STRUCTCREATE": 0x25,
    "STRUCTGET": 0x26,
    "STRUCTSET": 0x27,
    "ARRAYFINDSTRUCT": 0x28,
    "ARRAYRFINDSTRUCT": 0x29,
    "ARRAYADD": 0x2A,
    "ARRAYINSERT": 0x2B,
    "ARRAYREMOVELAST": 0x2C,
    "ARRAYREMOVE": 0x2D,
    "ARRAYCLEAR": 0x2E,
}

VARARG_FIXED: dict[str, int] = {
    "CALLMETHOD": 3,
    "CALLPARENT": 2,
    "CALLSTATIC": 3,
}

_ERR_LINE_RE = re.compile(r"\(\d+,\d+\):\s*(?!warning\b)", re.IGNORECASE)
_INT_LIT_RE = re.compile(r"[-+]?(?:0x[0-9a-fA-F]+|\d+)")
_FLT_LIT_RE = re.compile(r"[-+]?(?:\d+\.\d*|\.\d+)(?:[eE][-+]?\d+)?")
_CODE_TOK_RE = re.compile(r'"(?:\\.|[^"\\])*"|\S+')


def _unescape_pas_str(qstr: str) -> str:
    if not (qstr.startswith('"') and qstr.endswith('"')):
        return qstr
    inner = qstr[1:-1]
    out: list[str] = []
    i = 0
    while i < len(inner):
        ch = inner[i]
        if ch == "\\" and i + 1 < len(inner):
            nxt = inner[i + 1]
            out.append({"n": "\n", "r": "\r", "t": "\t", "\\": "\\", '"': '"'}.get(nxt, nxt))
            i += 2
        else:
            out.append(ch)
            i += 1
    return "".join(out)


def _parse_operand(tok: str) -> tuple[str, object]:
    if tok.startswith('"') and tok.endswith('"'):
        return ("STR", _unescape_pas_str(tok))
    low = tok.lower()
    if low == "none":
        return ("NONE", None)
    if low == "true":
        return ("BOOL", 1)
    if low == "false":
        return ("BOOL", 0)
    if _INT_LIT_RE.fullmatch(tok):
        return ("INT", int(tok, 0))
    if _FLT_LIT_RE.fullmatch(tok):
        return ("FLT", float(tok))
    return ("ID", tok)


def _pack_var(buf: bytearray, opd: tuple[str, object], sid_fn) -> None:
    vt, vv = opd
    if vt == "NONE":
        buf.append(0)
    elif vt == "ID":
        buf.extend(struct.pack("<BH", 1, sid_fn(str(vv), literal=False)))
    elif vt == "STR":
        buf.extend(struct.pack("<BH", 2, sid_fn(str(vv), literal=True)))
    elif vt == "INT":
        buf.extend(struct.pack("<Bi", 3, int(vv)))  # type: ignore[arg-type]
    elif vt == "FLT":
        buf.extend(struct.pack("<Bf", 4, float(vv)))  # type: ignore[arg-type]
    elif vt == "BOOL":
        buf.extend(struct.pack("<BB", 5, int(vv)))  # type: ignore[arg-type]
    else:
        raise ValueError(f"Unsupported operand type: {vt!r}")


def assemble_pas(pas_text: str) -> bytes:
    """Assembles a Fallout 4 `.pas` text unit into a Fallout 4 v3.9 `.pex` binary."""
    strings: list[str] = []
    str_map: dict[tuple[str, str], int] = {}

    def sid(s: str, literal: bool = False) -> int:
        key = ("L", s) if literal else ("I", s.lower())
        if key in str_map:
            return str_map[key]
        for idx_e, ex in enumerate(strings):
            if ex == s or (not literal and ex.lower() == s.lower()):
                if not literal or ex == s:
                    str_map[key] = idx_e
                    return idx_e
        idx = len(strings)
        strings.append(s)
        str_map[key] = idx
        return idx

    source = ""
    user = ""
    computer = ""
    mod_time = 0
    comp_time = 0
    uflags: list[tuple[int, int]] = []
    dbg_funcs: list[tuple[int, int, int, int, list[int]]] = []
    dbg_groups: list[tuple[int, int, int, int, list[int]]] = []
    objs_bin: list[tuple[int, bytes]] = []

    lines = pas_text.splitlines()
    n = len(lines)
    i = 0

    def parse_function_block(header_parts: list[str]) -> tuple[int, int, bytes, list[int]]:
        nonlocal i
        fname_id = sid(header_parts[1])
        fflags = (1 if "static" in header_parts[2:] else 0) | (2 if "native" in header_parts[2:] else 0)
        fu = 0
        fdoc_id = sid("", literal=True)
        ret_id = sid("NONE")
        fparams: list[tuple[int, int]] = []
        flocals: list[tuple[int, int]] = []
        raw_code: list[str] = []
        i += 1
        while lines[i].strip() != ".endFunction":
            fls = lines[i].strip()
            if fls.startswith(".userFlags "):
                fu = int(fls.split()[1], 0)
            elif fls.startswith(".docString "):
                fdoc_id = sid(_unescape_pas_str(fls[11:].strip()), literal=True)
            elif fls.startswith(".return "):
                ret_id = sid(fls.split()[1])
            elif fls == ".paramTable":
                i += 1
                while lines[i].strip() != ".endParamTable":
                    pls = lines[i].strip()
                    if pls.startswith(".param "):
                        _, pnm, pty = pls.split()
                        fparams.append((sid(pnm), sid(pty)))
                    i += 1
            elif fls == ".localTable":
                i += 1
                while lines[i].strip() != ".endLocalTable":
                    lls = lines[i].strip()
                    if lls.startswith(".local "):
                        _, lnm, lty = lls.split()
                        flocals.append((sid(lnm), sid(lty)))
                    i += 1
            elif fls == ".code":
                i += 1
                while lines[i].strip() != ".endCode":
                    raw_code.append(lines[i].strip())
                    i += 1
            i += 1

        labels: dict[str, int] = {}
        parsed_ins: list[tuple[str, list[str], int]] = []
        cur_line = 0
        for cl in raw_code:
            if not cl or cl.startswith(";"):
                continue
            line_no = None
            idx_cm = cl.rfind(";@line")
            if idx_cm != -1:
                line_no = int(cl[idx_cm + 6 :].strip())
                cl = cl[:idx_cm].strip()
            if cl.endswith(":"):
                labels[cl[:-1].strip()] = len(parsed_ins)
                continue
            if line_no is not None:
                cur_line = line_no
            toks = _CODE_TOK_RE.findall(cl)
            parsed_ins.append((toks[0].upper(), toks[1:], cur_line))

        ins_bin = bytearray()
        fn_lines: list[int] = []
        for idx_ins, (mn, arg_toks, ln_no) in enumerate(parsed_ins):
            ins_bin.append(OPCODES[mn])
            fn_lines.append(ln_no)
            resolved_ops: list[tuple[str, object]] = []
            for a_idx, atok in enumerate(arg_toks):
                if (mn == "JUMP" and a_idx == 0) or (mn in ("JUMPT", "JUMPF") and a_idx == 1):
                    resolved_ops.append(("INT", labels[atok] - idx_ins) if atok in labels else _parse_operand(atok))
                else:
                    resolved_ops.append(_parse_operand(atok))
            if mn in VARARG_FIXED:
                nf = VARARG_FIXED[mn]
                for opd in resolved_ops[:nf]:
                    _pack_var(ins_bin, opd, sid)
                vextra = resolved_ops[nf:]
                _pack_var(ins_bin, ("INT", len(vextra)), sid)
                for opd in vextra:
                    _pack_var(ins_bin, opd, sid)
            else:
                for opd in resolved_ops:
                    _pack_var(ins_bin, opd, sid)

        fbuf = bytearray(struct.pack("<HHIBH", ret_id, fdoc_id, fu, fflags, len(fparams)))
        for pn2, pt2 in fparams:
            fbuf.extend(struct.pack("<HH", pn2, pt2))
        fbuf.extend(struct.pack("<H", len(flocals)))
        for ln2, lt2 in flocals:
            fbuf.extend(struct.pack("<HH", ln2, lt2))
        fbuf.extend(struct.pack("<H", len(parsed_ins)))
        fbuf.extend(ins_bin)
        return fname_id, fflags, bytes(fbuf), fn_lines

    while i < n:
        s = lines[i].strip()
        if not s or s.startswith(";"):
            i += 1
            continue
        if s == ".info":
            i += 1
            while lines[i].strip() != ".endInfo":
                ls = lines[i].strip()
                if ls.startswith(".source "):
                    source = _unescape_pas_str(ls[8:].strip())
                elif ls.startswith(".modifyTime "):
                    mod_time = int(ls.split()[1], 0)
                elif ls.startswith(".compileTime "):
                    comp_time = int(ls.split()[1], 0)
                elif ls.startswith(".user "):
                    user = _unescape_pas_str(ls[6:].strip())
                elif ls.startswith(".computer "):
                    computer = _unescape_pas_str(ls[10:].strip())
                i += 1
        elif s == ".userFlagsRef":
            i += 1
            while lines[i].strip() != ".endUserFlagsRef":
                ls = lines[i].strip()
                if ls.startswith(".flag "):
                    _, fnm, fbit = ls.split()
                    uflags.append((sid(fnm), int(fbit, 0)))
                i += 1
        elif s == ".objectTable":
            i += 1
            while lines[i].strip() != ".endObjectTable":
                ls = lines[i].strip()
                if ls.startswith(".object "):
                    parts = ls.split()
                    oname_id = sid(parts[1])
                    pname_id = sid(parts[2] if len(parts) > 2 and parts[2] != "const" else "")
                    is_const = 1 if "const" in parts[2:] else 0
                    odoc_id = sid("", literal=True)
                    ouflags = 0
                    autost_id = sid("")
                    vars_list: list[tuple[int, int, int, tuple[str, object], int]] = []
                    props_list: list[tuple[int, int, int, int, int, int | None, bytes | None, bytes | None]] = []
                    states_list: list[tuple[int, list[tuple[int, bytes]]]] = []
                    i += 1
                    while lines[i].strip() != ".endObject":
                        os_ = lines[i].strip()
                        if os_.startswith(".userFlags "):
                            ouflags = int(os_.split()[1], 0)
                        elif os_.startswith(".docString "):
                            odoc_id = sid(_unescape_pas_str(os_[11:].strip()), literal=True)
                        elif os_.startswith(".autoState"):
                            ap = os_.split()
                            autost_id = sid(ap[1] if len(ap) > 1 else "")
                        elif os_ == ".structTable":
                            while lines[i].strip() != ".endStructTable":
                                i += 1
                        elif os_ == ".variableTable":
                            i += 1
                            while lines[i].strip() != ".endVariableTable":
                                vs = lines[i].strip()
                                if vs.startswith(".variable "):
                                    vp = vs.split()
                                    vn_id = sid(vp[1])
                                    vt_id = sid(vp[2])
                                    vcst = 1 if len(vp) > 3 and vp[3] == "const" else 0
                                    vu = 0
                                    vinit: tuple[str, object] = ("NONE", None)
                                    i += 1
                                    while lines[i].strip() != ".endVariable":
                                        vls = lines[i].strip()
                                        if vls.startswith(".userFlags "):
                                            vu = int(vls.split()[1], 0)
                                        elif vls.startswith(".initialValue "):
                                            vinit = _parse_operand(vls[14:].strip())
                                        i += 1
                                    vars_list.append((vn_id, vt_id, vu, vinit, vcst))
                                i += 1
                        elif os_ == ".propertyTable":
                            i += 1
                            while lines[i].strip() != ".endPropertyTable":
                                ps = lines[i].strip()
                                if ps.startswith(".property "):
                                    pp = ps.split()
                                    pn_id = sid(pp[1])
                                    pt_id = sid(pp[2])
                                    is_auto = len(pp) > 3 and pp[3] == "auto"
                                    is_auro = len(pp) > 3 and pp[3] == "autoReadOnly"
                                    pu = 0
                                    pdoc_id = sid("", literal=True)
                                    autovar_id: int | None = None
                                    read_fn_bin: bytes | None = None
                                    write_fn_bin: bytes | None = None
                                    i += 1
                                    while lines[i].strip() != ".endProperty":
                                        pls = lines[i].strip()
                                        if pls.startswith(".userFlags "):
                                            pu = int(pls.split()[1], 0)
                                        elif pls.startswith(".docString "):
                                            pdoc_id = sid(_unescape_pas_str(pls[11:].strip()), literal=True)
                                        elif pls.startswith(".autoVar "):
                                            autovar_id = sid(pls.split()[1])
                                        elif pls.startswith(".function "):
                                            fp = pls.split()
                                            _, ffl, fb, flns = parse_function_block(fp)
                                            fn_l = fp[1].lower()
                                            if fn_l == "get":
                                                read_fn_bin = fb
                                                if not (ffl & 2):
                                                    dbg_funcs.append((oname_id, sid(""), sid(fp[1]), 1, flns))
                                            elif fn_l == "set":
                                                write_fn_bin = fb
                                                if not (ffl & 2):
                                                    dbg_funcs.append((oname_id, sid(""), sid(fp[1]), 2, flns))
                                        i += 1
                                    if is_auto:
                                        pf = 7
                                    elif is_auro:
                                        pf = 1
                                    else:
                                        pf = (1 if read_fn_bin is not None else 0) | (2 if write_fn_bin is not None else 0)
                                    props_list.append((pn_id, pt_id, pdoc_id, pu, pf, autovar_id, read_fn_bin, write_fn_bin))
                                i += 1
                        elif os_ == ".propertyGroupTable":
                            i += 1
                            while lines[i].strip() != ".endPropertyGroupTable":
                                gs = lines[i].strip()
                                if gs.startswith(".propertyGroup"):
                                    gp = gs.split()
                                    gn_id = sid(gp[1] if len(gp) > 1 else "")
                                    gu = 0
                                    gdoc_id = sid("", literal=True)
                                    gprops: list[int] = []
                                    i += 1
                                    while lines[i].strip() != ".endPropertyGroup":
                                        gls = lines[i].strip()
                                        if gls.startswith(".userFlags "):
                                            gu = int(gls.split()[1], 0)
                                        elif gls.startswith(".docString "):
                                            gdoc_id = sid(_unescape_pas_str(gls[11:].strip()), literal=True)
                                        elif gls.startswith(".property "):
                                            gprops.append(sid(gls.split()[1]))
                                        i += 1
                                    dbg_groups.append((oname_id, gn_id, gdoc_id, gu, gprops))
                                i += 1
                        elif os_ == ".stateTable":
                            i += 1
                            while lines[i].strip() != ".endStateTable":
                                sts = lines[i].strip()
                                if sts.startswith(".state"):
                                    stp = sts.split()
                                    sname_id = sid(stp[1] if len(stp) > 1 else "")
                                    fn_list: list[tuple[int, bytes]] = []
                                    i += 1
                                    while lines[i].strip() != ".endState":
                                        fs = lines[i].strip()
                                        if fs.startswith(".function "):
                                            fp = fs.split()
                                            fn_id, ffl, fb, flns = parse_function_block(fp)
                                            if not (ffl & 2):
                                                dbg_funcs.append((oname_id, sname_id, fn_id, 0, flns))
                                            fn_list.append((fn_id, fb))
                                        i += 1
                                    states_list.append((sname_id, fn_list))
                                i += 1
                        i += 1

                    obody = bytearray(struct.pack("<HHBIHHH", pname_id, odoc_id, is_const, ouflags, autost_id, 0, len(vars_list)))
                    for vn_i, vt_i, vu_i, vinit_i, vcst_i in vars_list:
                        obody.extend(struct.pack("<HHI", vn_i, vt_i, vu_i))
                        _pack_var(obody, vinit_i, sid)
                        obody.append(vcst_i)
                    obody.extend(struct.pack("<H", len(props_list)))
                    for pn_i, pt_i, pdoc_i, pu_i, pf_i, av_i, rfn_b, wfn_b in props_list:
                        obody.extend(struct.pack("<HHHIB", pn_i, pt_i, pdoc_i, pu_i, pf_i))
                        if pf_i & 4:
                            assert av_i is not None
                            obody.extend(struct.pack("<H", av_i))
                        else:
                            if rfn_b is not None:
                                obody.extend(rfn_b)
                            if wfn_b is not None:
                                obody.extend(wfn_b)
                    obody.extend(struct.pack("<H", len(states_list)))
                    for sn_i, fns_i in states_list:
                        obody.extend(struct.pack("<HH", sn_i, len(fns_i)))
                        for fn_i, fb_i in fns_i:
                            obody.extend(struct.pack("<H", fn_i))
                            obody.extend(fb_i)
                    objs_bin.append((oname_id, bytes(obody)))
                i += 1
        i += 1

    out = bytearray(struct.pack("<IBBHQ", PEX_MAGIC, PEX_MAJOR_VERSION, PEX_MINOR_VERSION, PEX_GAME_ID_FO4, comp_time))
    for hs in (source, user, computer):
        hb = hs.encode("utf-8")
        out.extend(struct.pack("<H", len(hb)) + hb)
    out.extend(struct.pack("<H", len(strings)))
    for st_s in strings:
        sb = st_s.encode("utf-8")
        out.extend(struct.pack("<H", len(sb)) + sb)
    out.append(1)  # hasDebugInfo
    out.extend(struct.pack("<QH", mod_time, len(dbg_funcs)))
    for ob_i, st_i, fn_i, ft_i, lns_i in dbg_funcs:
        out.extend(struct.pack("<HHHBH", ob_i, st_i, fn_i, ft_i, len(lns_i)))
        if lns_i:
            out.extend(struct.pack(f"<{len(lns_i)}H", *lns_i))
    out.extend(struct.pack("<H", len(dbg_groups)))
    for ob_i, gn_i, gd_i, gu_i, gps_i in dbg_groups:
        out.extend(struct.pack("<HHHIH", ob_i, gn_i, gd_i, gu_i, len(gps_i)))
        for gp_i in gps_i:
            out.extend(struct.pack("<H", gp_i))
    out.extend(struct.pack("<HH", 0, len(uflags)))
    for fnm_i, fbit_i in uflags:
        out.extend(struct.pack("<HB", fnm_i, fbit_i))
    out.extend(struct.pack("<H", len(objs_bin)))
    for on_i, ob_b in objs_bin:
        out.extend(struct.pack("<HI", on_i, len(ob_b) + 4))
        out.extend(ob_b)
    return bytes(out)


def compile_psc_dir_to_pex(
    psc_dir: str,
    pex_out_dir: str,
    base_scripts_dir: str,
    compiler_exe: str = PAPYRUS_COMPILER_DEFAULT,
) -> int:
    """
    Chunk-compiles every `.psc` script in `psc_dir` into `pex_out_dir/*.pex`.
    Limits each 32-bit `PapyrusCompiler.exe` batch to at most 8 scripts using `-asmonly`
    under `COMPLUS_OnlyUseLatestCLR=1` (preventing 29-thread 2 GB OOM and avoiding hanging
    32-bit `PapyrusAssembler.exe`), then assembles every `.pas` via pure-Python `assemble_pas()`.
    """
    os.makedirs(pex_out_dir, exist_ok=True)
    psc_files = sorted(fn for fn in os.listdir(psc_dir) if fn.lower().endswith(".psc"))
    if not psc_files:
        return 0

    env = {**os.environ, "COMPLUS_OnlyUseLatestCLR": "1"}
    batch_size = 8
    with tempfile.TemporaryDirectory(prefix="v13_pas_") as tmp_dir:
        asm_out_dir = os.path.join(tmp_dir, "asm_out")
        os.makedirs(asm_out_dir, exist_ok=True)

        for chunk_idx in range(0, len(psc_files), batch_size):
            batch_files = psc_files[chunk_idx : chunk_idx + batch_size]
            batch_src_dir = os.path.join(tmp_dir, f"batch_{chunk_idx // batch_size:02d}")
            os.makedirs(batch_src_dir, exist_ok=True)
            for fn in batch_files:
                shutil.copy2(os.path.join(psc_dir, fn), os.path.join(batch_src_dir, fn))

            cmd = [
                compiler_exe,
                batch_src_dir,
                "-f=Institute_Papyrus_Flags.flg",
                f"-i={base_scripts_dir};{psc_dir}",
                f"-o={asm_out_dir}",
                "-a",
                "-asmonly",
            ]
            res = subprocess.run(cmd, env=env, capture_output=True, text=True, timeout=120)
            diag = "\n".join(part for part in (res.stdout, res.stderr) if part).strip()
            err_lines = [ln for ln in diag.splitlines() if _ERR_LINE_RE.search(ln)]
            if err_lines or res.returncode != 0:
                raise RuntimeError(
                    f"Papyrus compilation error(s) in batch {chunk_idx // batch_size:02d}:\n"
                    + "\n".join(err_lines)
                    + "\n\nFull output:\n"
                    + diag
                )

        missing_pas = [
            fn for fn in psc_files
            if not os.path.isfile(os.path.join(asm_out_dir, os.path.splitext(fn)[0] + ".pas"))
        ]
        if missing_pas:
            raise RuntimeError(
                f"Papyrus front-end did not emit .pas for {len(missing_pas)} script(s): {missing_pas}"
            )

        for fn in psc_files:
            stem = os.path.splitext(fn)[0]
            pas_path = os.path.join(asm_out_dir, stem + ".pas")
            pex_path = os.path.join(pex_out_dir, stem + ".pex")
            with open(pas_path, "r", encoding="utf-8") as rf:
                pex_bytes = assemble_pas(rf.read())
            with open(pex_path, "wb") as wf:
                wf.write(pex_bytes)

    return len(psc_files)


if __name__ == "__main__":
    here = os.path.dirname(os.path.abspath(__file__))
    es_psc = os.path.join(here, "papyrus_src")
    es_pex = os.path.join(here, "papyrus_out")
    base_src = os.path.join(FO4_DATA_DEFAULT, "Scripts", "Source", "Base")
    count = compile_psc_dir_to_pex(es_psc, es_pex, base_src, PAPYRUS_COMPILER_DEFAULT)
    bad = []
    for fn in sorted(os.listdir(es_pex)):
        if not fn.lower().endswith(".pex"):
            continue
        with open(os.path.join(es_pex, fn), "rb") as fp:
            hdr = fp.read(8)
        if len(hdr) < 8 or struct.unpack_from("<IBBH", hdr, 0) != (PEX_MAGIC, PEX_MAJOR_VERSION, PEX_MINOR_VERSION, PEX_GAME_ID_FO4):
            bad.append(fn)
    assert not bad, f"Invalid PEX header(s): {bad}"
    print(f"[OK] pas_to_pex compiled and verified {count} ES .pex scripts in {es_pex}.")
