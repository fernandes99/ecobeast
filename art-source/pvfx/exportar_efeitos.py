"""Corta os efeitos do PVFX Foundry usados na luta em tiras horizontais.

Rode dentro desta pasta: python -I exportar_efeitos.py
Grava os estados em client/assets/effects/status/<estado>.png (tabela no CreatureAura.FX) e as
Técnicas em client/assets/effects/skills/<técnica>.png (tabela no SkillFx.FX).
"""
import json
import os
import sys

from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))
PACK = os.path.join(HERE, "foundry-1.3")
EFFECTS = os.path.join(HERE, "..", "..", "client", "assets", "effects")

STATES = {
    "burn": ("telegraphs/enrage-flare", {}),
    "poison": ("status/poisoned", {}),
    "paralysis": ("status/electrified", {"ramp": "yellow"}),
    "sleep": ("status/sleep", {}),
    "freeze": ("status/frozen-chill", {}),
    "confusion": ("status/confused", {}),
    "fear": ("shadow/doom-mark", {}),
    "trapped": ("nature/vine-snare", {"snare": 8, "ms": 70}),
    "dazed": ("status/stun-stars", {}),
    "soaked": ("status/soaked", {}),
    "invigorated": ("ambient/magic-motes:venom", {}),
    "protect": ("scifi/energy-shield", {}),
    "calm": ("emotes/music-notes", {}),
}
## Técnica: [efeito, edições]; `pivot` troca o pivô do pacote pelo ponto que fica no alvo.
SKILLS = {
    "arranhao": ("melee/shadow-claw", {"ramp": "brown"}),
    "rugido_feroz": ("telegraphs/danger-exclamation", {"pivot": [24, 40]}),
    "investida_veloz": ("melee/spear-thrust", {"ramp": "brown", "pivot": [58, 16]}),
    "olhar_manhoso": ("telegraphs/lock-on-reticle", {"ramp": "brown"}),
    "olhar_manhoso_user": ("telegraphs/attack-glint", {"ramp": "brown"}),
    "beliscao": ("melee/dagger-slash", {"ramp": "brown"}),
    "couraca": ("status/petrified", {"element": "#8C99A6"}),
    "espinho_venenoso": ("projectiles/arcane-bolt-impact", {"element": "#9B4FC9", "strong": True}),
    "nuvem_de_poeira": ("smoke/smoke-bomb", {"element": "#B07A43"}),
    "vento_a_favor": ("status/haste", {"element": "#7CC9B8"}),
    "eco_mental": ("wind/shock-cone", {"element": "#E86AA8", "pivot": [64, 34]}),
    "lamina_sombria": ("shadow/blood-slash", {"element": "#4A3F6B", "strong": True}),
    "garra_de_espinho": ("nature/vine-snare", {}),
    "espuma_densa": ("smoke/dust-puff", {"element": "#3A8FE0"}),
    "seiva_vital": ("shadow/soul-drain", {"element": "#4CB050", "strong": True, "pivot": [78, 24]}),
    "mare_restauradora": ("movement/water-dive-splash", {"element": "#3A8FE0", "ms": 70, "layers": [
        ("ui/loot-beam", 3, 20, 5), ("movement/water-dive-splash", 0, 0, 0)]}),
    "palavra_guardada": ("holy/purify", {"element": "#E86AA8"}),
    "tempestade_de_petalas": ("nature/leaf-storm", {"pivot": [17, 27]}),
    "brotar": ("nature/bloom-heal", {}),
    "fogueira": ("explosions/fire-nova", {}),
    "fumaca_densa": ("smoke/soot-burst", {"pivot": [32, 29]}),
    "bafo_quente_user": ("fire/fire-breath", {}),
    "bafo_quente": ("fire/incinerate", {"ms": 70, "layers": [("fire/incinerate", 0, 6, 2)]}),
    "presa_ignea": ("melee/dagger-slash", {"ms": 60, "layers": [
        ("melee/dagger-slash", 0, 0, 0, {"element": "#F2603C", "strong": True}),
        ("melee/dagger-slash", 0, 0, 0, {"element": "#F2603C", "strong": True, "flip": True}),
        ("shadow/blood-nova", 3, 0, 0, {"element": "#F2603C", "bright": True})]}),
    "uivo": ("status/power-up-aura", {"ramp": "brown"}),
    "cochilo_user": ("status/sleep", {"ramp": "brown", "ms": 70, "layers": [("status/sleep", 0, 14, 4)]}),
    "cochilo": ("holy/regen-aura", {"ramp": "brown", "ms": 70, "layers": [("holy/regen-aura", 0, 16, 4)]}),
    "garra_do_eclipse": ("melee/shadow-claw", {"ms": 60, "layers": [
        ("melee/shadow-claw", 0, 0, 0, {"element": "#4A3F6B", "bright": True}),
        ("shadow/shadow-burst", 4, 0, 0, {"element": "#4A3F6B", "bright": True})]}),
    "halo_protetor": ("holy/shield-bubble", {"ms": 75, "layers": [
        ("holy/shield-bubble", 0, 20, 6, {"element": "#F7E7A6", "strong": True, "fade_in": 3})]}),
    "geada_silenciosa": ("holy/angel-feathers", {"element": "#6FCDEB"}),
    "golpe_de_foice": ("melee/scythe-reap", {"element": "#96B32E", "strong": True}),
    "desabamento": ("nature/rockfall", {"ms": 60, "layers": [("nature/rockfall", 0, 24, 6)]}),
    "laco_de_raizes": ("shadow/shadow-tendrils", {"element": "#4CB050", "strong": True}),
    "voo_silencioso": ("shadow/shadow-cast", {"ms": 70, "layers": [("shadow/shadow-cast", 0, 0, 0, {"element": "#4A3F6B", "bright": True})]}),
    "cabecada_zen_user": ("impacts/magic-hit", {"element": "#E86AA8", "strong": True}),
    "cabecada_zen": ("impacts/crit-hit", {"ms": 70, "layers": [("impacts/crit-hit", 0, 0, 0, {"element": "#E86AA8", "bright": True})]}),
    "casca_fechada": ("water/bubble-shield", {"ms": 75, "layers": [("water/bubble-shield", 0, 20, 6, {"fade_in": 3})]}),
    "casco_prismatico": ("holy/barrier-block", {"ms": 60, "layers": [
        ("holy/barrier-block", 0, 0, 0, {"pivot": [20, 30], "element": "#F7E7A6", "strong": True})]}),
    "danca_da_foice": ("melee/spin-slash", {"ms": 60, "layers": [
        ("melee/spin-slash", 0, 0, 0, {"element": "#96B32E", "strong": True}),
        ("melee/spin-slash", 5, 0, 0, {"element": "#96B32E", "strong": True, "flip": True})]}),
    "emboscada": ("melee/quickdraw-slash", {"element": "#96B32E", "strong": True}),
    "garra_de_pedra": ("melee/shadow-claw", {"ms": 55, "layers": [
        ("melee/shadow-claw", 0, 0, 0, {"element": "#B07A43", "bright": True}),
        ("impacts/rock-shatter", 3, 0, 0, {"pivot": [30, 28]})]}),
    "estalo_d_agua": ("melee/dagger-slash", {"ms": 60, "layers": [
        ("melee/dagger-slash", 0, 0, 0, {"element": "#3A8FE0", "strong": True}),
        ("melee/dagger-slash", 0, 0, 0, {"element": "#3A8FE0", "strong": True, "flip": True}),
        ("water/bubble-burst", 3, 0, 0)]}),
    "arrancada_flamejante_dash": ("fire/fire-dash", {}),
}
YELLOW = [(0.0, (60, 30, 5)), (0.25, (150, 90, 10)), (0.5, (235, 180, 25)), (0.65, (255, 225, 60)),
          (0.85, (255, 245, 160)), (1.0, (255, 255, 235))]
## O marrom do Instinto (pedido do dono), igual no Arranhão e na Investida Veloz.
BROWN = [(0.0, (30, 16, 8)), (0.2, (70, 40, 20)), (0.4, (115, 72, 38)), (0.6, (165, 112, 62)),
         (0.8, (212, 168, 112)), (1.0, (248, 232, 200))]
RAMPS = {"yellow": YELLOW, "brown": BROWN}


# A rampa da cor do Elemento no catálogo: escura nas sombras, a cor nos tons médios e clara no brilho.
# `strong` segura a cor nos claros, para efeitos finos que viram quase branco; `bright` clareia as sombras.
def element_ramp(hex_color, strong=False, bright=False):
    c = tuple(int(hex_color[i:i + 2], 16) for i in (1, 3, 5))
    dark = lambda k: tuple(round(v * k) for v in c)
    light = lambda k: tuple(round(v + (255 - v) * k) for v in c)
    if bright:
        return [(0.0, dark(0.45)), (0.25, dark(0.75)), (0.5, c), (0.85, light(0.3)), (1.0, light(0.75))]
    if strong:
        return [(0.0, dark(0.15)), (0.25, dark(0.5)), (0.5, c), (0.85, light(0.25)), (1.0, light(0.7))]
    return [(0.0, dark(0.15)), (0.25, dark(0.5)), (0.5, c), (0.7, light(0.35)), (0.85, light(0.65)), (1.0, light(0.9))]


def ramp(stops, lightness):
    for (a, ca), (b, cb) in zip(stops, stops[1:]):
        if lightness <= b:
            t = (lightness - a) / (b - a)
            return tuple(round(ca[i] + (cb[i] - ca[i]) * t) for i in range(3))
    return stops[-1][1]


# Cada pixel ganha a cor da rampa pela claridade dele, mantendo o alfa.
def recolor(img, stops):
    px = img.load()
    for y in range(img.height):
        for x in range(img.width):
            r, g, b, a = px[x, y]
            if a:
                px[x, y] = (*ramp(stops, (max(r, g, b) + min(r, g, b)) / 510), a)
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


# Junta efeitos num quadro só, alinhados pelo pivô. Cada camada: (efeito, quadro em que começa,
# quantos quadros dura, 0 para todos, e em quantos quadros some no fim); a que dura mais que o efeito repete.
# Um quinto item opcional muda a camada: skip (pula quadros do começo), flip (vira de cabeça para baixo),
# pivot, fade_in (em quantos quadros aparece) e element, strong e bright (a cor só dessa camada).
def layered(layers, by_id):
    parts = []
    for key, start, length, fade, *rest in layers:
        opts = rest[0] if rest else {}
        frames = frames_of(key)[opts.get("skip", 0):]
        pivot = list(opts.get("pivot", by_id[key.split(":")[0]]["pivot"]))
        if opts.get("flip"):
            frames = [f.transpose(Image.FLIP_TOP_BOTTOM) for f in frames]
            pivot[1] = frames[0].height - pivot[1]
        if opts.get("element"):
            stops = element_ramp(opts["element"], opts.get("strong", False), opts.get("bright", False))
            frames = [recolor(f.copy(), stops) for f in frames]
        parts.append((frames, pivot, start, length or len(frames), fade, opts.get("fade_in", 0)))
    left = max(pivot[0] for _, pivot, *_ in parts)
    top = max(pivot[1] for _, pivot, *_ in parts)
    right = max(frames[0].width - pivot[0] for frames, pivot, *_ in parts)
    bottom = max(frames[0].height - pivot[1] for frames, pivot, *_ in parts)
    out = []
    for i in range(max(part[2] + part[3] for part in parts)):
        canvas = Image.new("RGBA", (left + right, top + bottom), (0, 0, 0, 0))
        for frames, pivot, start, length, fade, fade_in in parts:
            k = i - start
            if k < 0 or k >= length:
                continue
            frame = frames[k % len(frames)]
            alpha = 1.0
            if fade and k >= length - fade:
                alpha = (length - k) / (fade + 1)
            if fade_in and k < fade_in:
                alpha = min(alpha, (k + 1) / (fade_in + 1))
            if alpha < 1.0:
                frame = frame.copy()
                frame.putalpha(frame.getchannel("A").point(lambda v, m=alpha: round(v * m)))
            canvas.alpha_composite(frame, (left - pivot[0], top - pivot[1]))
        out.append(canvas)
    return out, [left, top]


def save(frames, path):
    w, h = frames[0].size
    strip = Image.new("RGBA", (w * len(frames), h))
    for i, f in enumerate(frames):
        strip.alpha_composite(f, (i * w, 0))
    strip.save(path, optimize=True)


def export(table, folder, by_id):
    os.makedirs(folder, exist_ok=True)
    for slug, (key, edit) in table.items():
        effect = by_id[key.split(":")[0]]
        frames = frames_of(key)
        if edit.get("layers"):
            frames, pivot = layered(edit["layers"], by_id)
            edit = {**edit, "pivot": edit.get("pivot", pivot)}
        if len({f.size for f in frames}) != 1:
            sys.exit(f"{key}: quadros de tamanhos diferentes")
        intro = 0
        if edit.get("ramp"):
            frames = [recolor(f.copy(), RAMPS[edit["ramp"]]) for f in frames]
        if edit.get("element"):
            stops = element_ramp(edit["element"], edit.get("strong", False))
            frames = [recolor(f.copy(), stops) for f in frames]
        if edit.get("snare"):
            intro = edit["snare"]
            frames = frames[:intro] + snare_loop(frames[intro - 1])
        save(frames, os.path.join(folder, slug + ".png"))
        w, h = frames[0].size
        ms = edit.get("ms", effect["frame_ms"])
        px, py = edit.get("pivot", effect["pivot"])
        print(f'"{slug}": [{key}] {w}x{h} pivô ({px}, {py}), {len(frames)} quadros de {ms} ms, intro {intro}')


def main():
    pack = json.load(open(os.path.join(PACK, "pack.json"), encoding="utf-8"))
    by_id = {e["id"]: e for e in pack["effects"]}
    export(STATES, os.path.join(EFFECTS, "status"), by_id)
    export(SKILLS, os.path.join(EFFECTS, "skills"), by_id)


if __name__ == "__main__":
    main()
