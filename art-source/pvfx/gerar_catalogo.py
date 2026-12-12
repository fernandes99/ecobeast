"""Gera catalogo-dados.js a partir do pacote PVFX Foundry em foundry-1.3/.

Uso: python -I gerar_catalogo.py  (de dentro de art-source/pvfx)
"""
import json
import os
import sys

ROOT = os.path.dirname(os.path.abspath(__file__))
PACK = "foundry-1.3"


def load(rel):
    with open(os.path.join(ROOT, rel), encoding="utf-8") as f:
        return json.load(f)


def must_exist(rel):
    if not os.path.isfile(os.path.join(ROOT, rel)):
        sys.exit(f"faltando: {rel}")
    return rel


def grid_info(manifest_rel):
    m = load(manifest_rel)
    frames = m["frames"]
    y0 = frames[0]["sheet"]["y"]
    cols = sum(1 for f in frames if f["sheet"]["y"] == y0)
    durs = {(f["duration"]["numerator_ms"], f["duration"]["denominator"]) for f in frames}
    if len(durs) != 1:
        sys.exit(f"duração variável em {manifest_rel}")
    num, den = durs.pop()
    empty = [i for i, f in enumerate(frames) if not f.get("visible_bounds")]
    return {"cols": cols, "ms": round(num / den, 3), "empty": empty, "n": len(frames)}


def tiered(base_dir, artifacts):
    out = {}
    for tier, layouts in artifacts.items():
        out[tier] = {
            "sheet": must_exist(f"{base_dir}/{layouts['grid']['sheet']}"),
            "manifest": must_exist(f"{base_dir}/{layouts['grid']['manifest']}"),
            "packed": must_exist(f"{base_dir}/{layouts['packed']['sheet']}"),
            "packed_manifest": must_exist(f"{base_dir}/{layouts['packed']['manifest']}"),
        }
    return out


def modern_entry(e, base_dir, release):
    tiers = tiered(base_dir, e["artifacts"])
    info = grid_info(tiers["lit"]["manifest"])
    if info["n"] != e["frames"]:
        sys.exit(f"frames divergentes em {e['id']}")
    variants = []
    for vname, v in (e.get("variants") or {}).items():
        variants.append({"name": vname, "palette": v["palette"], "tiers": tiered(base_dir, v["artifacts"])})
    return {
        "id": e["id"],
        "key": f"{release}:{e['id']}",
        "release": release,
        "family": e["category"],
        "name": e["name"],
        "desc": e["description"],
        "tags": e.get("tags", []),
        "size": e["size"],
        "pivot": e["pivot"],
        "frames": e["frames"],
        "ms": e["frame_ms"],
        "loop": bool(e["loop"]),
        "impact_ms": e.get("impact_ms"),
        "cols": info["cols"],
        "empty": info["empty"],
        "tiers": tiers,
        "variants": variants,
    }


def legacy010_entry(e, base_dir):
    art = e["artifacts"]
    tiers = {"lit": {
        "sheet": must_exist(f"{base_dir}/{art['grid']['sheet']}"),
        "manifest": must_exist(f"{base_dir}/{art['grid']['manifest']}"),
        "packed": must_exist(f"{base_dir}/{art['packed']['sheet']}"),
        "packed_manifest": must_exist(f"{base_dir}/{art['packed']['manifest']}"),
    }}
    info = grid_info(tiers["lit"]["manifest"])
    fd = e["frame_duration"]
    return {
        "id": e["id"],
        "key": f"0.10.0:{e['id']}",
        "release": "0.10.0",
        "family": e["category"],
        "name": e["display_name"],
        "desc": e.get("use_case", ""),
        "tags": e.get("tags", []),
        "size": e["source_size"],
        "pivot": e["pivot"],
        "frames": e["frames"],
        "ms": round(fd["numerator_ms"] / fd["denominator"], 3),
        "loop": e["loop"] == "loop",
        "impact_ms": None,
        "markers": [{"name": m["name"], "frame": m["frame"]} for m in e.get("markers", [])],
        "cols": info["cols"],
        "empty": info["empty"],
        "tiers": tiers,
        "variants": [],
    }


def main():
    pack = load(f"{PACK}/pack.json")
    effects = [modern_entry(e, PACK, pack["version"]) for e in pack["effects"]]

    legacy = []
    for ver in ("1.2.0", "1.0.0"):
        base = f"{PACK}/legacy/{ver}"
        for e in load(f"{base}/pack.json")["effects"]:
            legacy.append(modern_entry(e, base, ver))
    base010 = f"{PACK}/legacy/0.10.0"
    legacy += [legacy010_entry(e, base010) for e in load(f"{base010}/pack.json")["effects"]]

    current = {e["id"]: e for e in effects}
    for old in legacy:
        if old["id"] in current:
            current[old["id"]].setdefault("older", []).append(old["key"])
            old["newer"] = current[old["id"]]["key"]

    data = {
        "version": pack["version"],
        "tiers": pack["tiers"],
        "effects": effects,
        "legacy": legacy,
    }
    out = os.path.join(ROOT, "catalogo-dados.js")
    with open(out, "w", encoding="utf-8") as f:
        f.write("window.PVFX = ")
        json.dump(data, f, ensure_ascii=False, separators=(",", ":"))
        f.write(";\n")
    nvar = sum(len(e["variants"]) for e in effects + legacy)
    print(f"{len(effects)} efeitos, {len(legacy)} legados, {nvar} variantes -> {out}")


if __name__ == "__main__":
    main()
