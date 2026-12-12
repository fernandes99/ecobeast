"""Corta os efeitos do PVFX Foundry usados nas marcas do chão em tiras horizontais.

Rode dentro desta pasta: python -I exportar_marcas.py
Grava client/assets/effects/ground/<marca>.png, já na ordem em que toca, e mostra a tabela que vai no GroundEffects.FX.
"""
import json
import os
import sys

from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))
PACK = os.path.join(HERE, "foundry-1.3")
OUT = os.path.join(HERE, "..", "..", "client", "assets", "effects", "ground")


def ping_pong(first, last):
    order = list(range(first, last + 1))
    return order + order[-2:0:-1]


MARKS = {
    "fire": ("fire/ground-flames", {}),
    "feathers": ("wind/updraft", {}),
    "whirlwind": ("wind/whirlwind", {}),
    "thorns": ("nature/thorn-wall", {"order": ping_pong(8, 14), "ms": 110, "scale": 0.45}),
    "electric_tide": ("lightning/storm-field", {"scale": 0.65}),
    "mud": ("nature/mud-splash", {"order": ping_pong(10, 16), "ms": 120}),
    "frost": ("status/frozen-chill", {"floor": 26}),
    "toxic_pool": ("nature/poison-cloud", {}),
    "quicksand": ("nature/quicksand", {"scale": 0.6}),
    "garden": ("ambient/magic-motes:venom", {}),
    "puddle": ("movement/water-surface-ripples", {}),
}


def parts(img):
    w, h = img.size
    px = img.load()
    seen = set()
    for y in range(h):
        for x in range(w):
            if px[x, y][3] == 0 or (x, y) in seen:
                continue
            stack, part = [(x, y)], []
            seen.add((x, y))
            while stack:
                cx, cy = stack.pop()
                part.append((cx, cy))
                for dx in (-1, 0, 1):
                    for dy in (-1, 0, 1):
                        nx, ny = cx + dx, cy + dy
                        if 0 <= nx < w and 0 <= ny < h and (nx, ny) not in seen and px[nx, ny][3]:
                            seen.add((nx, ny))
                            stack.append((nx, ny))
            yield part


# A Geada (pedido do dono): some cada mancha que encosta no chão (os cristais), ficam os flocos.
def without_floor(img, floor):
    out = img.copy()
    opx = out.load()
    for part in parts(img):
        if any(y >= floor for _, y in part):
            for x, y in part:
                opx[x, y] = (0, 0, 0, 0)
    return out


# Reduz pela cor que mais aparece em cada bloco, sem misturar: o pixel continua do tamanho do jogo.
def shrink(img, k):
    w, h = img.size
    nw, nh = max(1, round(w * k)), max(1, round(h * k))
    px = img.load()
    out = Image.new("RGBA", (nw, nh))
    opx = out.load()
    for y in range(nh):
        y0 = int(y * h / nh)
        y1 = max(y0 + 1, int((y + 1) * h / nh))
        for x in range(nw):
            x0 = int(x * w / nw)
            x1 = max(x0 + 1, int((x + 1) * w / nw))
            counts, filled, total = {}, 0, 0
            for sy in range(y0, y1):
                for sx in range(x0, x1):
                    total += 1
                    c = px[sx, sy]
                    if c[3]:
                        filled += 1
                        counts[c] = counts.get(c, 0) + (2 if c[3] == 255 else 1)
            if counts and filled * 2 >= total:
                opx[x, y] = max(counts, key=counts.get)
    return out


def frames_of(key):
    eid, _, variant = key.partition(":")
    base = os.path.join(PACK, "effects", eid, *(["variants", variant] if variant else []), "lit", "grid")
    manifest = json.load(open(os.path.join(base, "manifest.json"), encoding="utf-8"))
    sheet = Image.open(os.path.join(base, "sprite-sheet.png")).convert("RGBA")
    frames = []
    for frame in manifest["frames"]:
        s = frame["sheet"]
        frames.append(sheet.crop((s["x"], s["y"], s["x"] + s["width"], s["y"] + s["height"])))
    return frames


def main():
    pack = json.load(open(os.path.join(PACK, "pack.json"), encoding="utf-8"))
    by_id = {e["id"]: e for e in pack["effects"]}
    os.makedirs(OUT, exist_ok=True)
    for slug, (key, edit) in MARKS.items():
        effect = by_id[key.split(":")[0]]
        frames = frames_of(key)
        if len({f.size for f in frames}) != 1:
            sys.exit(f"{key}: quadros de tamanhos diferentes")
        px, py = effect["pivot"]
        if "floor" in edit:
            frames = [without_floor(f, edit["floor"]) for f in frames]
        if "order" in edit:
            frames = [frames[i] for i in edit["order"]]
        if "scale" in edit:
            frames = [shrink(f, edit["scale"]) for f in frames]
            px, py = round(px * edit["scale"]), round(py * edit["scale"])
        w, h = frames[0].size
        strip = Image.new("RGBA", (w * len(frames), h))
        for i, f in enumerate(frames):
            strip.alpha_composite(f, (i * w, 0))
        strip.save(os.path.join(OUT, slug + ".png"), optimize=True)
        ms = edit.get("ms", effect["frame_ms"])
        print(f'"{slug}": {{"size": Vector2i({w}, {h}), "pivot": Vector2({px}, {py}), "ms": {ms}}},  # {key}, {len(frames)} quadros')


if __name__ == "__main__":
    main()
