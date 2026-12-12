"""Corta os efeitos do PVFX Foundry usados nos estados da luta em tiras horizontais.

Rode dentro desta pasta: python -I exportar_estados.py
Grava client/assets/effects/status/<estado>.png e mostra a tabela que vai no CreatureAura.FX.
"""
import json
import os
import sys

from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))
PACK = os.path.join(HERE, "foundry-1.3")
OUT = os.path.join(HERE, "..", "..", "client", "assets", "effects", "status")

STATES = {
    "burn": ("telegraphs/enrage-flare", {}),
    "poison": ("status/poisoned", {}),
    "paralysis": ("status/electrified", {"yellow": True}),
    "sleep": ("status/sleep", {}),
    "freeze": ("status/frozen-chill", {}),
    "confusion": ("status/confused", {}),
    "fear": ("shadow/doom-mark", {}),
    "trapped": ("nature/vine-snare", {"snare": 8, "ms": 70}),
    "dazed": ("status/stun-stars", {}),
    "soaked": ("status/soaked", {}),
    "sprouting": ("ambient/magic-motes:venom", {}),
    "protect": ("scifi/energy-shield", {}),
    "calm": ("emotes/music-notes", {}),
}
YELLOW = [(0.0, (60, 30, 5)), (0.25, (150, 90, 10)), (0.5, (235, 180, 25)), (0.65, (255, 225, 60)),
          (0.85, (255, 245, 160)), (1.0, (255, 255, 235))]


def ramp(lightness):
    for (a, ca), (b, cb) in zip(YELLOW, YELLOW[1:]):
        if lightness <= b:
            t = (lightness - a) / (b - a)
            return tuple(round(ca[i] + (cb[i] - ca[i]) * t) for i in range(3))
    return YELLOW[-1][1]


def to_yellow(img):
    px = img.load()
    for y in range(img.height):
        for x in range(img.width):
            r, g, b, a = px[x, y]
            if a:
                px[x, y] = (*ramp((max(r, g, b) + min(r, g, b)) / 510), a)
    return img


# Some com os pedacinhos soltos (os torrões que voam), para o quadro parado não ter nada no ar.
def clean(img, min_area=20):
    w, h = img.size
    px = img.load()
    out = img.copy()
    opx = out.load()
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
                for nx, ny in ((cx + 1, cy), (cx - 1, cy), (cx, cy + 1), (cx, cy - 1)):
                    if 0 <= nx < w and 0 <= ny < h and (nx, ny) not in seen and px[nx, ny][3]:
                        seen.add((nx, ny))
                        stack.append((nx, ny))
            if len(part) < min_area:
                for cx, cy in part:
                    opx[cx, cy] = (0, 0, 0, 0)
    return out


def shifted(img, dx):
    out = Image.new("RGBA", img.size)
    if dx >= 0:
        out.alpha_composite(img, (dx, 0))
    else:
        out.alpha_composite(img.crop((-dx, 0, img.width, img.height)), (0, 0))
    return out


def shimmer(img, band_y, band=5):
    out = img.copy()
    px = out.load()
    for y in range(max(0, band_y), min(img.height, band_y + band)):
        k = 0.7 * (1 - abs(y - band_y - band / 2) / (band / 2 + 1))
        for x in range(img.width):
            r, g, b, a = px[x, y]
            if a and g > r and g > b:
                px[x, y] = (round(r + (230 - r) * k), round(g + (255 - g) * k), round(b + (140 - b) * k), a)
    return out


# O Preso (pedido do dono): as vinhas param presas e, de tempos em tempos, apertam com um brilho que sobe.
def snare_loop(held):
    base = clean(held)
    _, top, _, bottom = base.getbbox()
    steps = 7
    loop = [base] * 12
    for i in range(steps):
        band_y = round(bottom - 4 - (bottom - top) * i / (steps - 1))
        loop.append(shifted(shimmer(base, band_y), (1, -1)[i % 2] if i < steps - 1 else 0))
    return loop + [base] * 3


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
    for slug, (key, edit) in STATES.items():
        effect = by_id[key.split(":")[0]]
        frames = frames_of(key)
        if len({f.size for f in frames}) != 1:
            sys.exit(f"{key}: quadros de tamanhos diferentes")
        intro = 0
        if edit.get("yellow"):
            frames = [to_yellow(f.copy()) for f in frames]
        if edit.get("snare"):
            intro = edit["snare"]
            frames = frames[:intro] + snare_loop(frames[intro - 1])
        w, h = frames[0].size
        strip = Image.new("RGBA", (w * len(frames), h))
        for i, f in enumerate(frames):
            strip.alpha_composite(f, (i * w, 0))
        strip.save(os.path.join(OUT, slug + ".png"), optimize=True)
        ms = edit.get("ms", effect["frame_ms"])
        px, py = effect["pivot"]
        print(f'"{slug}": [{key}] {w}x{h} pivô ({px}, {py}), {len(frames)} quadros de {ms} ms, intro {intro}')


if __name__ == "__main__":
    main()
