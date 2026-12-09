"""O Andando do Domador a partir do Parado de cada peça (.specs/tamer-looks/10-walk.md).

python walk_from_idle.py <zip> [<slug>[<sufixo>] ...] [--map <png>]

O zip é o do corpo do PixelLab com a animação Walking (Idle/rotations e Idle/animations/Walking/<direção>/,
8 quadros de 44 por direção). O corpo do andar vai para bodies/<corpo>/walk.png, e cada idle<sufixo>.png de
adulto em parts/ ganha o walk<sufixo>.png, sem tocar no idle nem no run. Com slugs, só essas peças (e não o corpo).

Cada quadro do corpo, e a pose parada, viram um mapa de partes: tronco, quadril, braço, mão, perna e pé, com
frente e trás, e cada pixel de um membro guarda o passo a partir do ombro ou do quadril (anatomy). A peça é
medida sobre o mapa do Parado (measure): o quanto cobre de cada parte. O tipo sai da medida (kind_of): a de
cabeça (rosto, cabelo, chapéu, capuz) segue a cabeça de cada quadro; a de cima e o vestido levam o desenho do
Parado no tronco; a calça, o calçado e as mangas repetem a cobertura medida em cada quadro, nos tons da peça.
Com --map, grava a figura do mapa de partes do Parado e dos 40 quadros, com a legenda.
"""
import io
import statistics
import sys
import zipfile
from pathlib import Path

from PIL import Image, ImageDraw

import from_pixellab as fp

C = fp.CELL
WALK = "Walking"
LEG_REACH = 4
CROTCH = 2
RAISED = 3
HAND = 2
WALK_FRAMES = 8
SIDE_ROWS = (1, 2, 3)
COVER = 0.5
HEAD_ONLY = 0.3
NEAR_X = 4
NEAR_Y = 2

COLORS = {
    "torso": (214, 69, 65), "hip": (150, 60, 140),
    "arm_front": (70, 200, 110), "hand_front": (250, 215, 80),
    "arm_back": (35, 120, 65), "hand_back": (190, 150, 40),
    "leg_front": (70, 140, 235), "leg_back": (40, 75, 160),
    "foot_front": (245, 150, 60), "foot_back": (170, 95, 35),
}
NAMES = {
    "torso": "tronco", "hip": "quadril", "arm_front": "braço da frente", "hand_front": "mão da frente",
    "arm_back": "braço de trás", "hand_back": "mão de trás", "leg_front": "perna da frente",
    "leg_back": "perna de trás", "foot_front": "pé da frente", "foot_back": "pé de trás",
}


def groups_of(points, diagonal=False):
    near = [(i, j) for i in (-1, 0, 1) for j in (-1, 0, 1) if i or j] if diagonal else [(1, 0), (-1, 0), (0, 1), (0, -1)]
    seen, groups = set(), []
    for start in points:
        if start in seen:
            continue
        group, todo = [], [start]
        seen.add(start)
        while todo:
            x, y = todo.pop()
            group.append((x, y))
            for i, j in near:
                n = (x + i, y + j)
                if n in points and n not in seen:
                    seen.add(n)
                    todo.append(n)
        groups.append(group)
    return groups


def steps(group, seeds):
    dist = {p: 0 for p in seeds}
    frontier = list(seeds)
    while frontier:
        following = []
        for x, y in frontier:
            for i in (-1, 0, 1):
                for j in (-1, 0, 1):
                    n = (x + i, y + j)
                    if n in group and n not in dist:
                        dist[n] = dist[(x, y)] + 1
                        following.append(n)
        frontier = following
    return dist


def hip_of(pose):
    rows = [y for y in range(C) for x in range(C) if pose.getpixel((x, y))[:3] in fp.UNDERWEAR]
    return min(rows) if rows else fp.WAIST_ROW


def clean_body(frame):
    """A cueca é só o maior pedaço dela: a sombra da mão ou do pé lida como cueca volta à cinza-chave."""
    out = frame.copy()
    spots = {(x, y) for y in range(C) for x in range(C) if out.getpixel((x, y))[:3] in fp.UNDERWEAR}
    for group in sorted(groups_of(spots, True), key=len, reverse=True)[1:]:
        for p in group:
            out.putpixel(p, (80, 80, 80, 255) if out.getpixel(p)[:3] == fp.UNDERWEAR[0] else (130, 130, 130, 255))
    return out


def label(frame, neck, hip, facing):
    """Tronco, braços, pernas e pés de um quadro. A cueca é sempre corpo, e o braço sai do corte abaixo do
    ombro que separa mais pedaços."""
    px = frame.load()
    region = {(x, y) for y in range(neck + 1, C) for x in range(C) if px[x, y][3] and px[x, y][:3] != fp.OUTLINE}
    briefs = {p for p in region if px[p][:3] in fp.UNDERWEAR}

    def split(cut):
        body, candidates = ([list(briefs)] if briefs else []), []
        for group in groups_of({p for p in region if p[1] >= cut and p not in briefs}):
            above = any((x, y + 1) in briefs for x, y in group)
            (body if above or max(y for _, y in group) >= hip + LEG_REACH else candidates).append(group)
        return body, [g for g in candidates if len(g) >= 2], [g for g in candidates if len(g) < 2]

    def score(cut):
        arms = split(cut)[1]
        return len(arms), sum(map(len, arms)), -cut

    cut = max(range(neck + 3, neck + 8), key=score)
    body, arms, crumbs = split(cut)
    if arms and not any(y < hip for group in body for _, y in group):
        torso = max(arms, key=lambda g: sum(x for x, _ in g) / len(g) * facing)
        arms.remove(torso)
        body.append(torso)
    lab = {}
    for group in body:
        for p in group:
            lab[p] = "body"
    for index, group in enumerate(arms):
        for p in group:
            lab[p] = index
    for group in crumbs:
        for x, y in group:
            near = [lab[n] for n in ((x + i, y + j) for i in (-1, 0, 1) for j in (-1, 0, 1)) if lab.get(n, "body") != "body"]
            lab[(x, y)] = near[0] if near else "body"
    for y in range(cut - 1, neck, -1):
        row = [x for x in range(C) if (x, y) in region]
        for x in row:
            if (x, y + 1) in lab:
                lab[(x, y)] = lab[(x, y + 1)]
        for x in row:
            if (x, y) not in lab:
                near = sorted(((abs(x2 - x), lab[(x2, y)]) for x2 in row if (x2, y) in lab), key=lambda t: t[0])
                lab[(x, y)] = near[0][1] if near else "body"
    final = {}
    for p, value in lab.items():
        final[p] = ("torso" if p[1] < hip else "leg") if value == "body" else ("arm", value)
    legs = {p for p, value in final.items() if value == "leg"}
    below = legs
    for gap in range(CROTCH, CROTCH + 6):
        below = {p for p in legs if p[1] >= hip + gap}
        if len(groups_of(below)) >= 2:
            break
    lowest = max((y for _, y in below), default=0)
    for group in groups_of(below):
        bottom = max(y for _, y in group)
        if lowest - bottom >= RAISED and bottom - min(y for _, y in group) < RAISED:
            continue
        for x, y in group:
            if y > bottom - fp.FEET_ROWS:
                final[(x, y)] = "foot"
    return final


def anatomy(frame, neck, hip, facing):
    """{pixel: (parte, passo, comprimento do membro)}; a mão são os HAND últimos passos do braço, e a frente
    é o membro mais claro."""
    px = frame.load()
    light = lambda group: sum(px[p][0] for p in group) / len(group)
    base = label(frame, neck, hip, facing)
    out = {p: ("torso", 0, 0) for p, value in base.items() if value == "torso"}
    arms = groups_of({p for p, value in base.items() if isinstance(value, tuple)}, True)
    arms.sort(key=light, reverse=True)
    for index, group in enumerate(arms):
        side = "front" if index == 0 else "back"
        top = min(y for _, y in group)
        dist = steps(set(group), [p for p in group if p[1] == top])
        far = max(dist.values())
        for p, d in dist.items():
            hand = d > far - HAND if far >= HAND + 1 else d == far and far > 0
            out[p] = ("hand_" if hand else "arm_") + side, d, far
    legs_all = {p for p, value in base.items() if value in ("leg", "foot")}
    below = {p for p in legs_all if p[1] >= hip + CROTCH}
    for gap in range(CROTCH, CROTCH + 6):
        split = {p for p in legs_all if p[1] >= hip + gap}
        if len(groups_of(split)) >= 2:
            below = split
            break
    for p in legs_all - below:
        out[p] = ("hip", 0, 0)
    legs = groups_of(below)
    legs.sort(key=light, reverse=True)
    for index, group in enumerate(legs):
        side = "front" if index == 0 else "back"
        top = min(y for _, y in group)
        dist = steps(set(group), [p for p in group if p[1] == top])
        far = max(dist.values())
        for p, d in dist.items():
            out[p] = ("foot_" if base[p] == "foot" else "leg_") + side, d, far
    return out


def is_part(part, *bases):
    return part.split("_")[0] in bases


def covered(piece, p):
    return piece.getpixel(p)[3] > 0


def limbs_of(amap, bases):
    limbs = {}
    for p, (part, d, far) in amap.items():
        if is_part(part, *bases):
            limbs.setdefault(part.split("_")[-1], []).append((p, d, far))
    return [pts for pts in limbs.values() if max(f for _, _, f in pts) >= 2]


def share(piece, amap, bases):
    """Quanto do membro, do ombro ou do quadril até a ponta, a peça cobre (de 0 a 1, na mediana)."""
    ratios = []
    for pts in limbs_of(amap, bases):
        far = max(f for _, _, f in pts)
        hit = [d for p, d, _ in pts if covered(piece, p)]
        ratios.append((max(hit) + 1) / (far + 1) if hit else 0.0)
    return statistics.median(ratios) if ratios else 0.0


def share_low(piece, amap):
    """Quanto da perna, a partir do pé, a peça cobre (o calçado)."""
    ratios = []
    for pts in limbs_of(amap, ("leg", "foot")):
        far = max(f for _, _, f in pts)
        hit = [d for p, d, _ in pts if covered(piece, p)]
        ratios.append((far - min(hit) + 1) / (far + 1) if hit else 0.0)
    return statistics.median(ratios) if ratios else 0.0


def measure(poses, maps):
    """O que a peça cobre no Parado, na mediana das 5 direções."""
    m = {key: [] for key in ("arm", "leg", "leg_low", "torso", "hip", "hand", "foot", "hip_rows")}
    for piece, amap in zip(poses, maps):
        m["arm"].append(share(piece, amap, ("arm", "hand")))
        m["leg"].append(share(piece, amap, ("leg", "foot")))
        m["leg_low"].append(share_low(piece, amap))
        for part in ("torso", "hip", "hand", "foot"):
            pts = [p for p, value in amap.items() if is_part(value[0], part)]
            if pts:
                m[part].append(sum(covered(piece, p) for p in pts) / len(pts))
        hips = [p[1] for p, value in amap.items() if value[0] == "hip"]
        hit = [p[1] for p, value in amap.items() if value[0] == "hip" and covered(piece, p)]
        m["hip_rows"].append(max(hit) - min(hips) + 1 if hit else 0)
    return {key: round(statistics.median(values), 2) if values else 0.0 for key, values in m.items()}


def kind_of(m):
    if m["torso"] >= COVER and m["leg"] >= COVER:
        return "dress"
    if m["torso"] >= COVER:
        return "top"
    if m["hip"] >= COVER:
        return "bottom"
    if m["foot"] >= COVER:
        return "feet"
    if max(m["torso"], m["arm"], m["leg"]) < HEAD_ONLY:
        return "head"
    raise SystemExit(f"peça sem tipo: {m}")


def cloth_tones(poses):
    """Cada cinza do corpo no tom da peça, um degrau por vez a partir do tom mais usado nela."""
    counts = {}
    for image in poses:
        for p in image.get_flattened_data():
            if p[3] and p[:3] != fp.OUTLINE and p[0] == p[1] == p[2]:
                counts[p[0]] = counts.get(p[0], 0) + 1
    used = sorted(counts, reverse=True)
    main = used.index(max(counts, key=counts.get))
    at = lambda i: used[max(0, min(len(used) - 1, main + i))]
    return {250: at(-1), 230: at(0), 180: at(0), 130: at(1), 80: at(2), 40: at(3),
            fp.UNDERWEAR[1]: at(1), fp.UNDERWEAR[0]: at(2)}


def gray(value):
    return value, value, value, 255


def nearest(design, x, y, fallback):
    """O pixel de pano do desenho mais perto, para a parte do corpo que o andar mostra e a pose não."""
    mp = design.load()
    if mp[x, y][3]:
        return mp[x, y]
    near = [(abs(x2 - x) + 2 * abs(y2 - y), (x2, y2)) for y2 in range(y - NEAR_Y, y + NEAR_Y + 1)
            for x2 in range(x - NEAR_X, x + NEAR_X + 1)
            if 0 <= x2 < C and 0 <= y2 < C and mp[x2, y2][3] and mp[x2, y2][:3] != fp.OUTLINE]
    return mp[min(near)[1]] if near else fallback


def outlined(out, body, amap, bases, outside=False):
    """O contorno do corpo em volta do pano (das partes em bases, ou de todas), que o pano não traz; com outside, também
    fora do corpo, onde a saia passa da perna."""
    bp = body.load()
    for (x, y), (part, _, _) in amap.items():
        if not out.getpixel((x, y))[3] or bases and not is_part(part, *bases):
            continue
        for i in (-1, 0, 1):
            for j in (-1, 0, 1):
                n = (x + i, y + j)
                if 0 <= n[0] < C and 0 <= n[1] < C and not out.getpixel(n)[3] \
                        and (outside and not bp[n][3] or bp[n][3] and bp[n][:3] == fp.OUTLINE) and not is_part(amap.get(n, ("",))[0], "arm", "hand"):
                    out.putpixel(n, fp.OUTLINE + (255,))


def walk_frame(kind, body, amap, design, tones, m):
    """Um quadro de uma peça de roupa: o tronco com o desenho do Parado (a de cima), os membros cobertos
    na medida do Parado, nos tons da peça."""
    bp = body.load()
    out = Image.new("RGBA", (C, C))
    hip_top = min((y for (x, y), value in amap.items() if value[0] == "hip"), default=C)
    order = sorted(set(tones.values()), reverse=True)
    tone = lambda p: tones.get(bp[p][:3], tones.get(bp[p][0], tones[230]))
    for (x, y), (part, d, far) in amap.items():
        base = part.split("_")[0]
        k = (d + 1) / (far + 1) if far else 1.0
        cloth = gray(tone((x, y)))
        if base == "torso" and m["torso"] >= COVER:
            out.putpixel((x, y), nearest(design, x, y, cloth) if design else cloth)
        elif base == "hip" and m["hip"] >= COVER and (kind == "bottom" or y - hip_top < m["hip_rows"]):
            out.putpixel((x, y), nearest(design, x, y, cloth) if design else cloth)
        elif base == "arm" and k <= m["arm"] + 0.01:
            out.putpixel((x, y), cloth)
        elif base == "hand" and m["hand"] >= COVER:
            out.putpixel((x, y), cloth)
        elif kind == "feet":
            if base == "foot" and m["foot"] >= COVER or base in ("leg", "foot") and (far - d + 1) / (far + 1) <= m["leg_low"] + 0.01:
                out.putpixel((x, y), cloth)
        elif base == "leg" and k <= m["leg"] + 0.01:
            t = tone((x, y))
            hem = (d + 2) / (far + 1) > m["leg"] + 0.01 or is_part(amap.get((x, y + 1), ("",))[0], "foot")
            if kind == "bottom" and hem:
                t = order[min(order.index(t) + 1, len(order) - 1)]
            out.putpixel((x, y), gray(t))
    if kind in ("bottom", "feet"):
        outlined(out, body, amap, None)
    return out


def dress_frame(body, amap, design, tones):
    """O vestido: o desenho do Parado preso ao corpo, sem cobrir o braço que passa na frente; o tronco
    que o andar mostra a mais e a perna que sai da saia acima da barra ficam no pano."""
    bp, mp = body.load(), design.load()
    out = Image.new("RGBA", (C, C))
    hip_top = min((y for (x, y), value in amap.items() if value[0] == "hip"), default=C)
    hem = max((y for y in range(C) for x in range(C) if mp[x, y][3]), default=0)
    tone = lambda p: tones.get(bp[p][:3], tones.get(bp[p][0], tones[230]))
    for y in range(C):
        for x in range(C):
            part = amap.get((x, y), ("",))[0]
            if not mp[x, y][3] or is_part(part, "arm", "hand") or not part and y < hip_top:
                continue
            out.putpixel((x, y), mp[x, y])
    for (x, y), (part, _, _) in amap.items():
        if out.getpixel((x, y))[3]:
            continue
        if part in ("torso", "hip"):
            out.putpixel((x, y), nearest(design, x, y, gray(tone((x, y)))))
        elif is_part(part, "leg", "foot") and y < hem:
            out.putpixel((x, y), gray(tone((x, y))))
    outlined(out, body, amap, ("leg", "foot"), True)
    return out


def open_walk(archive):
    rows = []
    for direction in fp.DIRECTIONS:
        folder = f"Idle/animations/{WALK}/{direction}/"
        names = sorted(name for name in archive.namelist() if name.startswith(folder) and name.endswith(".png"))
        if len(names) != WALK_FRAMES:
            raise SystemExit(f"o zip não tem os {WALK_FRAMES} quadros do {WALK} em {direction}")
        frames = []
        for name in names:
            image = Image.open(io.BytesIO(archive.read(name))).convert("RGBA")
            padded = Image.new("RGBA", (C, C))
            padded.alpha_composite(image, ((C - image.width) // 2, (C - image.height) // 2))
            frames.append(padded)
        rows.append(frames)
    return rows


class Walk:
    """O corpo do andar, os deslocamentos da cabeça e os mapas de partes do Parado e de cada quadro."""

    def __init__(self, archive):
        pose = fp.open_layer(archive, "Idle/rotations")
        self.drop = C - max(image.getbbox()[3] for image in pose)
        still, key_of = fp.convert(pose, True)
        raw = open_walk(archive)
        self.offsets = [[fp.head_offset(p, frame) for frame in frames] for p, frames in zip(pose, raw)]
        self.frames = [[clean_body(f) for f in fp.convert(frames, True, key_of, [fp.WAIST_ROW + dy for _, dy in row])[0]]
                       for frames, row in zip(raw, self.offsets)]
        self.walk_drop = C - max(frame.getbbox()[3] for frames in raw for frame in frames)
        hips = [hip_of(p) for p in still]
        facing = [1 if row in SIDE_ROWS else 0 for row in range(len(fp.DIRECTIONS))]
        self.still_maps = [anatomy(p, fp.HEAD_END, h, f) for p, h, f in zip(still, hips, facing)]
        self.maps = [[anatomy(frame, fp.HEAD_END + dy, h + dy, f) for frame, (_, dy) in zip(frames, row)]
                     for frames, row, h, f in zip(self.frames, self.offsets, hips, facing)]
        self.still = still

    def poses_of(self, sheet):
        return [fp.shifted(sheet.crop((0, row * C, C, row * C + C)), 0, -self.drop) for row in range(len(fp.DIRECTIONS))]

    def dress(self, poses):
        m = measure(poses, self.still_maps)
        kind = kind_of(m)
        if kind == "head":
            return kind, [[fp.shifted(p, dx, dy) for dx, dy in row] for p, row in zip(poses, self.offsets)]
        tones = cloth_tones(poses)
        rows = []
        for r, (p, row) in enumerate(zip(poses, self.offsets)):
            frames = []
            for c, (dx, dy) in enumerate(row):
                design = fp.shifted(p, dx, dy)
                body, amap = self.frames[r][c], self.maps[r][c]
                if kind == "dress":
                    frames.append(dress_frame(body, amap, design, tones))
                else:
                    frames.append(walk_frame(kind, body, amap, design if kind == "top" else None, tones, m))
            rows.append(frames)
        return kind, rows

    def save(self, rows, path):
        fp.frames_sheet(rows, self.walk_drop).save(path)
        print("gravado", path.relative_to(fp.HERE))

    def map_figure(self, path):
        scale, gap = 6, 12
        legend = 34 * len(COLORS) // 2 + 20
        out = Image.new("RGB", ((C * (WALK_FRAMES + 1) + gap) * scale, C * len(fp.DIRECTIONS) * scale + legend), (40, 40, 48))
        for r in range(len(fp.DIRECTIONS)):
            cells = [(self.still[r], self.still_maps[r], 0)]
            cells += [(self.frames[r][c], self.maps[r][c], (c + 1) * C + gap) for c in range(WALK_FRAMES)]
            for image, amap, left in cells:
                cell = Image.new("RGB", (C, C), (40, 40, 48))
                cell.paste(image, (0, 0), image)
                for p, (part, _, _) in amap.items():
                    cell.putpixel(p, COLORS[part])
                out.paste(cell.resize((C * scale, C * scale), Image.NEAREST), (left * scale, r * C * scale))
        draw = ImageDraw.Draw(out)
        top = C * len(fp.DIRECTIONS) * scale + 10
        for index, (part, color) in enumerate(COLORS.items()):
            x, y = 20 + (index % 5) * 300, top + (index // 5) * 34
            draw.rectangle((x, y, x + 24, y + 24), fill=color)
            draw.text((x + 34, y + 6), NAMES[part], fill=(235, 235, 235))
        out.save(path)
        print("gravado", path)


def sheets(slugs):
    """As folhas idle<sufixo>.png de adulto das peças pedidas, ou de todas."""
    folders = [fp.HERE / "parts" / slug for slug in slugs] if slugs else sorted((fp.HERE / "parts").iterdir())
    for folder in folders:
        for sheet in sorted(folder.glob("idle*.png")):
            yield folder, sheet.stem[len("idle"):]


def main():
    args = sys.argv[1:]
    figure = fp.option(args, "--map")
    if not args:
        raise SystemExit(__doc__)
    walk = Walk(zipfile.ZipFile(args[0]))
    if figure:
        walk.map_figure(Path(figure))
    slugs = args[1:]
    if not slugs:
        for body in fp.BODIES:
            walk.save(walk.frames, fp.HERE / "bodies" / body / "walk.png")
    for folder, suffix in sheets(slugs):
        poses = walk.poses_of(Image.open(folder / f"idle{suffix}.png").convert("RGBA"))
        kind, rows = walk.dress(poses)
        print(folder.name + suffix, kind)
        walk.save(rows, folder / f"walk{suffix}.png")


if __name__ == "__main__":
    main()
