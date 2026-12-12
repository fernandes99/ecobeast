"""Desenha as decorações novas da more-zones (.specs/more-zones/).

Uso: python -I make_zones.py   (precisa do Pillow; roda de dentro de assets/terrain)

Cada tipo é uma linha de decorations/decorations.png, da 79 em diante, na ordem da
tabela do README da more-zones, com 4 variantes no traço de make_nature.py. Rodar de
novo regrava só essas linhas.
"""

import os
import random
import sys

from PIL import Image

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

from make_nature import BASE, CELL, Cell, path, shade_index  # noqa: E402

FIRST_ROW = 79

STEM = [(92, 76, 62), (176, 160, 136), (212, 200, 176), (236, 228, 208), (250, 246, 232)]
GILLS = [(92, 70, 56), (150, 124, 100), (186, 160, 130)]
CAPS = {
    "red": [(86, 18, 26), (140, 30, 36), (190, 46, 46), (222, 76, 64), (244, 120, 96)],
    "brown": [(56, 34, 22), (96, 62, 38), (134, 92, 58), (170, 124, 80), (204, 160, 108)],
    "cream": [(96, 72, 44), (160, 126, 82), (200, 166, 112), (226, 198, 146), (244, 224, 180)],
}
SPOT = [(214, 206, 190), (250, 248, 238)]


def stem(cell, x, top, bottom, width, ring):
    for y in range(top, bottom + 1):
        from_bottom = bottom - y
        w = width + (4 if from_bottom <= 1 else 2 if from_bottom <= 3 else 1 if from_bottom <= 5 else 0)
        if ring and top + 2 <= y <= top + 3:
            w = width + 4
        x0 = x - w // 2
        for k in range(w):
            if k == 0 or k == w - 1 or (ring and y == top + 3) or from_bottom == 0:
                color = STEM[0]
            else:
                n = (k + 0.5) / w * 2 - 1
                color = STEM[1 + shade_index(n, 0.1, 4, x0 + k, y)]
            cell.put(x0 + k, y, color)


def cap(cell, cx, cy, rx, ry, palette, spots):
    owner = set()
    for y in range(int(cy - ry) - 1, int(cy + 3)):
        for x in range(int(cx - rx) - 1, int(cx + rx) + 2):
            dy = (y + 0.5 - cy) / ry
            if dy > 0.0:
                dy = (y + 0.5 - cy) / 3.0
            if ((x + 0.5 - cx) / rx) ** 2 + dy * dy <= 1.0:
                owner.add((x, y))
    gills_top = int(cy)
    for (x, y) in owner:
        edge = any((x + a, y + b) not in owner for a, b in ((1, 0), (-1, 0), (0, 1), (0, -1)))
        if edge:
            cell.put(x, y, palette[0])
        elif y > gills_top:
            n = abs(x + 0.5 - cx) / rx
            cell.put(x, y, GILLS[0] if (x % 2 == 0 and n < 0.8) else GILLS[1 if n > 0.5 else 2])
        else:
            nx = (x + 0.5 - cx) / rx
            ny = (y + 0.5 - cy) / ry
            cell.put(x, y, palette[1 + shade_index(nx, ny, 4, x, y)])
    for x in range(int(cx - rx) + 1, int(cx + rx)):
        if (x, gills_top) in owner and cell.pixels.get((x, gills_top)) != palette[0]:
            cell.put(x, gills_top, palette[1])
    rng = cell.rng
    placed = []
    for _ in range(spots * 6):
        if len(placed) >= spots:
            break
        sx = cx + rng.uniform(-rx * 0.75, rx * 0.75)
        sy = cy - rng.uniform(1.5, ry * 0.85)
        r = rng.choice([1.0, 1.5, 1.5, 2.0])
        if not (((sx - cx) / rx) ** 2 + ((sy - cy) / ry) ** 2 <= 0.7):
            continue
        if any((sx - px) ** 2 + (sy - py) ** 2 < (r + pr + 2) ** 2 for px, py, pr in placed):
            continue
        placed.append((sx, sy, r))
        for y in range(int(sy - r) - 1, int(sy + r) + 2):
            for x in range(int(sx - r) - 1, int(sx + r) + 2):
                if (x + 0.5 - sx) ** 2 + (y + 0.5 - sy) ** 2 <= r * r and (x, y) in owner and cell.pixels.get((x, y)) != palette[0]:
                    cell.put(x, y, SPOT[1] if (x + 0.5 - sx) + (y + 0.5 - sy) < 0 else SPOT[0])


def mushroom(cell, x, height, rx, palette, spots, lean=0, ring=False):
    base = BASE[1]
    ry = rx * (0.72 if spots else 0.6)
    cy = base - height + ry
    stem(cell, x, int(cy) + 1, base, max(5, round(rx * 0.5)), ring)
    cap(cell, x, cy, rx, ry, palette, spots)


def giant_mushroom(cell, variant):
    rng = cell.rng
    if variant == 0:
        mushroom(cell, 24, rng.randint(44, 48), rng.uniform(17, 19), CAPS["red"], 7, ring=True)
        return (15, 3)
    if variant == 1:
        mushroom(cell, 36, 24, 9, CAPS["brown"], 0, lean=1)
        mushroom(cell, 21, rng.randint(42, 46), rng.uniform(15, 17), CAPS["brown"], 0, lean=-1)
        return (19, 3)
    if variant == 2:
        mushroom(cell, 12, 26, 9.5, CAPS["cream"], 0)
        mushroom(cell, 27, rng.randint(40, 44), rng.uniform(14, 16), CAPS["cream"], 0, lean=1)
        return (19, 3)
    mushroom(cell, 31, rng.randint(43, 46), rng.uniform(15, 16.5), CAPS["red"], 6, ring=True)
    mushroom(cell, 13, 22, 8, CAPS["red"], 2, lean=-1)
    return (19, 3)


KINDS = [giant_mushroom]


def main():
    file = path("decorations", "decorations.png")
    sheet = Image.open(file).convert("RGBA")
    needed = (FIRST_ROW + len(KINDS)) * CELL[1]
    grown = Image.new("RGBA", (sheet.width, max(needed, sheet.height)), (0, 0, 0, 0))
    grown.paste(sheet.crop((0, 0, sheet.width, FIRST_ROW * CELL[1])), (0, 0))
    for row, kind in enumerate(KINDS):
        for variant in range(4):
            cell = Cell(random.Random(f"{kind.__name__}:{variant}"))
            shadow = kind(cell, variant)
            grown.paste(cell.image(shadow), (variant * CELL[0], (FIRST_ROW + row) * CELL[1]))
    grown.save(file)


if __name__ == "__main__":
    main()
    print("ok")
