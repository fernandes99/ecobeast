"""Desenha as decorações novas da more-zones (.specs/more-zones/).

Uso: python -I make_zones.py                          grava os tipos aprovados
     python -I make_zones.py --preview <pasta> [N]   só as prévias (a rodada N, ou todas)

Cada tipo é uma linha de decorations/decorations.png, da 79 em diante, na ordem da
tabela do README da more-zones, com 4 variantes no traço de make_nature.py. Rodar de
novo regrava só essas linhas.
"""

import os
import random
import sys

import json
import math
import re

from PIL import Image, ImageDraw

HERE_ZONES = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE_ZONES)

import make_sea as sea  # noqa: E402
from make_sea import BX, BY, under  # noqa: E402
from make_nature import BARK, BASE, BIRCH_BARK, CELL, DRY_BARK, GRASS, ROCK, SNOW as SNOW_TONES, STONE, Cell, tree, trunk, blades, blob, facet_rock, path, shade_index  # noqa: E402

FIRST_ROW = 79

MUSHROOM_STEM = [(92, 76, 62), (176, 160, 136), (212, 200, 176), (236, 228, 208), (250, 246, 232)]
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
                color = MUSHROOM_STEM[0]
            else:
                n = (k + 0.5) / w * 2 - 1
                color = MUSHROOM_STEM[1 + shade_index(n, 0.1, 4, x0 + k, y)]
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



TREE_LEAVES = [(15, 58, 32), (23, 80, 42), (34, 106, 49), (50, 132, 58), (74, 160, 68), (109, 187, 80), (154, 214, 99)]
BLOSSOM = [(96, 40, 66), (146, 66, 100), (184, 96, 130), (214, 128, 160), (234, 164, 190), (246, 196, 214), (255, 228, 238)]
RED_FRUIT = [(92, 16, 22), (198, 42, 40), (246, 112, 92), (255, 196, 176)]
YELLOW_FRUIT = [(122, 82, 18), (226, 176, 36), (252, 222, 96), (255, 248, 200)]
CATTAIL = [(66, 38, 22), (110, 66, 36), (150, 98, 56)]
REEDS = [(38, 78, 36), (58, 108, 46), (92, 140, 58), (138, 168, 80)]
PLUME = [(150, 128, 92), (196, 178, 136), (226, 214, 180)]
MUD = [(58, 40, 28), (92, 66, 44), (120, 90, 60), (146, 114, 80)]
MUD_WATER = [(48, 70, 76), (72, 102, 104), (104, 138, 136), (176, 206, 200)]


def tree_cell(cell, variant):
    sheet = Image.open(path("decorations", "decorations.png")).convert("RGBA")
    tile = sheet.crop((variant * CELL[0], 0, (variant + 1) * CELL[0], CELL[1])).load()
    for y in range(CELL[1]):
        for x in range(CELL[0]):
            r, g, b, a = tile[x, y]
            if a == 255:
                cell.put(x, y, (r, g, b))
    return tile


def leaf_spots(cell):
    leaves = set(TREE_LEAVES[1:])
    return sorted(
        (x, y) for (x, y), color in cell.pixels.items()
        if color in leaves and all(cell.pixels.get((x + a, y + b)) in leaves for a in (-1, 0, 1, 2) for b in (-1, 0, 1, 2))
    )


def fruit(cell, x, y, colors):
    cell.put(x, y, colors[2])
    cell.put(x + 1, y, colors[1])
    cell.put(x, y + 1, colors[1])
    cell.put(x + 1, y + 1, colors[0])
    if cell.rng.random() < 0.5:
        cell.put(x, y, colors[3])


def fruited_tree(cell, variant, colors):
    tree_cell(cell, variant)
    spots = leaf_spots(cell)
    rng = cell.rng
    placed = []
    for _ in range(80):
        if len(placed) >= rng.randint(7, 9):
            break
        x, y = rng.choice(spots)
        if all(abs(x - px) + abs(y - py) >= 5 for px, py in placed):
            placed.append((x, y))
            fruit(cell, x, y, colors)
    return (14, 3)


def red_fruit_tree(cell, variant):
    return fruited_tree(cell, variant, RED_FRUIT)


def yellow_fruit_tree(cell, variant):
    return fruited_tree(cell, variant, YELLOW_FRUIT)


def pink_blossom_tree(cell, variant):
    tree_cell(cell, variant)
    swap = dict(zip(TREE_LEAVES, BLOSSOM))
    for spot, color in list(cell.pixels.items()):
        if color in swap:
            cell.pixels[spot] = swap[color]
    spots = sorted(spot for spot, color in cell.pixels.items() if color in BLOSSOM[3:])
    for _ in range(14):
        x, y = cell.rng.choice(spots)
        cell.put(x, y, (255, 250, 250))
    return (14, 3)


def fallen_fruit(cell, variant):
    rng = cell.rng
    palettes = [[RED_FRUIT], [YELLOW_FRUIT], [RED_FRUIT, YELLOW_FRUIT], [RED_FRUIT, RED_FRUIT, YELLOW_FRUIT]][variant]
    placed = []
    for _ in range(40):
        if len(placed) >= rng.randint(3, 4):
            break
        x = BASE[0] + rng.randint(-7, 6)
        y = BASE[1] - rng.randint(0, 4)
        if all(abs(x - px) >= 3 or abs(y - py) >= 3 for px, py in placed):
            placed.append((x, y))
    for x, y in sorted(placed, key=lambda spot: spot[1]):
        colors = rng.choice(palettes)
        cell.put(x - 1, y, colors[0])
        cell.put(x + 2, y, colors[0])
        for dx in range(2):
            cell.put(x + dx, y - 1, colors[0])
            cell.put(x + dx, y + 1, colors[0])
        fruit(cell, x, y, colors)
        cell.put(x + 1, y - 2, MUSHROOM_STEM[0])
    return (9, 2)


def cattail(cell, variant):
    rng = cell.rng
    blades(cell, GRASS, rng.randint(5, 7), (10, 16), 6, lean=4)
    xs = []
    for _ in range(rng.randint(3, 4) if variant != 3 else 5):
        x = BASE[0] + rng.randint(-6, 6)
        if all(abs(x - other) >= 3 for other in xs):
            xs.append(x)
    for x in xs:
        height = rng.randint(20, 28)
        top = BASE[1] - height
        for y in range(top, BASE[1] + 1):
            cell.put(x, y, MUSHROOM_STEM[0] if y > top + 8 else MUSHROOM_STEM[1])
        spike = top + 3
        for y in range(spike, spike + 6):
            edge = y in (spike, spike + 5)
            cell.put(x - 1, y, CATTAIL[0] if edge else CATTAIL[2])
            cell.put(x, y, CATTAIL[0] if edge else CATTAIL[1])
            cell.put(x + 1, y, CATTAIL[0])
        cell.put(x, top, MUSHROOM_STEM[1])
    blades(cell, GRASS[1:], rng.randint(3, 4), (6, 10), 7, lean=3)
    return (8, 2)


def reeds(cell, variant):
    plumes = variant >= 2

    def head(top):
        if plumes and cell.rng.random() < 0.6:
            x, y = top
            for k, color in enumerate((PLUME[2], PLUME[1], PLUME[1], PLUME[0])):
                cell.put(x + (k % 2), y - k, color)

    blades(cell, REEDS, cell.rng.randint(13, 17), (13, 22), 6, lean=3, heads=head)
    return (8, 2)


def ellipse_spots(cx, cy, rx, ry):
    return {
        (x, y)
        for y in range(int(cy - ry) - 1, int(cy + ry) + 2)
        for x in range(int(cx - rx) - 1, int(cx + rx) + 2)
        if ((x + 0.5 - cx) / rx) ** 2 + ((y + 0.5 - cy) / ry) ** 2 <= 1.0
    }


def mud_puddle(cell, variant):
    rng = cell.rng
    rx = [13, 11, 15, 12][variant]
    mud = ellipse_spots(BASE[0], BASE[1] - 4, rx, rx * 0.42)
    mud |= ellipse_spots(BASE[0] + rng.choice([-6, 6]), BASE[1] - 3, rx * 0.55, rx * 0.3)
    water = ellipse_spots(BASE[0] + rng.randint(-1, 1), BASE[1] - 4, rx - 4, (rx - 4) * 0.4)
    for (x, y) in mud:
        edge = any((x + a, y + b) not in mud for a, b in ((1, 0), (-1, 0), (0, 1), (0, -1)))
        cell.put(x, y, MUD[0] if edge else MUD[2 if (x + y) % 5 else 3] if (x, y - 1) in mud and (x, y - 2) not in mud else MUD[1 if (x * 3 + y) % 7 else 2])
    for (x, y) in water:
        top = (x, y - 1) not in water
        cell.put(x, y, MUD_WATER[0] if top else MUD_WATER[1 if (x + y) % 6 else 2])
    wy = BASE[1] - 4
    for x in range(BASE[0] - rx // 3, BASE[0] - rx // 3 + 4):
        if (x, wy) in water:
            cell.put(x, wy, MUD_WATER[3])
    return None




MOSS = [(14, 46, 28), (24, 70, 36), (38, 94, 44), (56, 118, 52), (82, 142, 62), (116, 168, 80)]
HEATHER_LEAVES = [(16, 44, 30), (28, 66, 40), (44, 88, 50), (66, 110, 60)]
HEATHER = [(84, 40, 104), (130, 72, 156), (176, 112, 200), (214, 162, 230)]
HEATHER_PINK = [(110, 40, 84), (168, 76, 130), (212, 120, 170), (240, 176, 210)]
DIRT = [(48, 32, 22), (86, 60, 40), (116, 84, 56), (146, 110, 74), (176, 140, 98)]
HOLE = [(14, 10, 8), (30, 22, 16)]
DAMP_STONE = [(30, 38, 38), (56, 66, 64), (76, 88, 84), (98, 110, 104), (120, 132, 124), (146, 156, 146)]


def moss_carpet(cell, variant):
    rng = cell.rng
    width = [28, 22, 32, 25][variant]
    circles = []
    for _ in range(rng.randint(6, 8)):
        r = rng.uniform(4.0, 6.5)
        circles.append((BASE[0] + rng.uniform(-width / 2 + r, width / 2 - r), BASE[1] - 4 + rng.uniform(-3, 2), r))
    owner = {}
    for index, (cx, cy, r) in enumerate(circles):
        for y in range(int(cy - r * 0.7) - 1, int(cy + r * 0.7) + 2):
            for x in range(int(cx - r) - 1, int(cx + r) + 2):
                if ((x + 0.5 - cx) / r) ** 2 + ((y + 0.5 - cy) / (r * 0.7)) ** 2 <= 1.0:
                    best = owner.get((x, y))
                    if best is None or circles[best][1] < cy:
                        owner[(x, y)] = index
    for (x, y), index in owner.items():
        cx, cy, r = circles[index]
        above = owner.get((x, y - 1))
        if any((x + a, y + b) not in owner for a, b in ((1, 0), (-1, 0), (0, 1), (0, -1))):
            cell.put(x, y, MOSS[0])
        elif above is not None and above != index and circles[above][1] < cy:
            cell.put(x, y, MOSS[1])
        else:
            cell.put(x, y, MOSS[1 + shade_index((x + 0.5 - cx) / r, (y + 0.5 - cy) / (r * 0.7), 5, x, y)])
    inside = sorted(spot for spot in owner if cell.pixels[spot] != MOSS[0])
    for _ in range(rng.randint(5, 8)):
        x, y = rng.choice(inside)
        if cell.pixels.get((x, y - 1)) is not None:
            cell.put(x, y, MOSS[5])
    return (width // 2, 2)


def mossy_boulder(cell, variant):
    rng = cell.rng
    width = rng.randint(22, 27)
    shape = facet_rock(cell, DAMP_STONE, width, rng.randint(15, 19), cracks=2)
    top = {}
    for (x, y) in shape:
        top[x] = min(top.get(x, y), y)
    depth = {x: rng.randint(3, 6) for x in top}
    for x in sorted(top):
        if rng.random() < 0.15:
            depth[x] += rng.randint(2, 4)
        for k in range(depth[x]):
            y = top[x] + k
            if (x, y) not in shape:
                continue
            edge = any((x + a, y + b) not in shape for a, b in ((1, 0), (-1, 0), (0, -1)))
            if edge:
                cell.put(x, y, MOSS[0])
            elif k == depth[x] - 1:
                cell.put(x, y, MOSS[1])
            else:
                nx = (x + 0.5 - BASE[0]) / (width / 2)
                cell.put(x, y, MOSS[2 + shade_index(nx * 0.8, -0.8 + k * 0.2, 4, x, y)])
    return (width // 2 + 1, 3)


def heather(cell, variant):
    rng = cell.rng
    flowers = HEATHER_PINK if variant == 3 else HEATHER
    width = rng.randint(19, 24)
    circles = []
    for _ in range(rng.randint(4, 5)):
        r = rng.uniform(5.0, 6.5)
        circles.append((BASE[0] + rng.uniform(-width * 0.25, width * 0.25), BASE[1] - r - rng.uniform(0, 2), r))
    owner = blob(cell, circles, HEATHER_LEAVES)
    inside = sorted(spot for spot in owner if cell.pixels[spot] != HEATHER_LEAVES[0])
    low = max(y for _, y in inside)
    for x, y in inside:
        height = (low - y) / max(1, low - min(yy for _, yy in inside))
        if rng.random() < 0.1 + height * 0.55:
            cell.put(x, y, flowers[1 + min(2, int(rng.random() * 2 + height * 1.5))])
    for x, y in sorted(owner):
        if (x, y - 1) not in owner and rng.random() < 0.45:
            spike = rng.randint(1, 3)
            for k in range(1, spike + 1):
                cell.put(x, y - k, flowers[3] if k == spike else flowers[2])
    return (width // 2, 2)


def dirt_dome(cell, cx, cy, rx, ry, clods=0):
    spots = ellipse_spots(cx, cy, rx, ry)
    spots = {(x, y) for x, y in spots if y <= cy + 1}
    for (x, y) in spots:
        if any((x + a, y + b) not in spots for a, b in ((1, 0), (-1, 0), (0, -1))) or y == int(cy + 1):
            cell.put(x, y, DIRT[0])
        else:
            cell.put(x, y, DIRT[1 + shade_index((x + 0.5 - cx) / rx, (y + 0.5 - cy) / ry, 4, x, y)])
    inside = sorted(spot for spot in spots if cell.pixels[spot] != DIRT[0])
    for _ in range(clods):
        x, y = cell.rng.choice(inside)
        cell.put(x, y, DIRT[4])
        cell.put(x + 1, y + 1, DIRT[1])
    return spots


HILL_GRASS = [(58, 62, 26), (96, 104, 40), (124, 134, 52), (146, 156, 62), (168, 172, 74), (190, 188, 90), (212, 206, 116)]
DEN_DIRT = [(44, 28, 18), (78, 52, 34), (104, 72, 46), (130, 94, 62), (156, 118, 80), (182, 146, 104)]
DEN_HOLE = [(10, 6, 4), (22, 14, 10), (36, 24, 16)]
DEN_STONE = [(52, 52, 50), (98, 96, 90), (138, 136, 128), (178, 176, 166)]
ROOT = [(52, 34, 22), (86, 60, 38)]


class BigCell(Cell):
    """Uma tela maior que a célula de decoração, para as peças soltas."""

    def __init__(self, rng, size):
        super().__init__(rng)
        self.size = size

    def put(self, x, y, color):
        if 0 <= x < self.size[0] and 0 <= y < self.size[1]:
            self.pixels[(x, y)] = color

    def image(self, shadow=None):
        out = Image.new("RGBA", self.size, (0, 0, 0, 0))
        data = out.load()
        for (x, y), color in self.pixels.items():
            data[x, y] = tuple(color) + (255,)
        return out


def ell(cx, cy, rx, ry, wobble=0.0, seed=0):
    out = set()
    for y in range(int(cy - ry) - 2, int(cy + ry) + 3):
        for x in range(int(cx - rx) - 2, int(cx + rx) + 3):
            a = math.atan2(y + 0.5 - cy, x + 0.5 - cx)
            k = 1.0 + wobble * (math.sin(a * 3 + seed) * 0.6 + math.sin(a * 5 + seed * 2) * 0.4)
            if ((x + 0.5 - cx) / (rx * k)) ** 2 + ((y + 0.5 - cy) / (ry * k)) ** 2 <= 1.0:
                out.add((x, y))
    return out


def spoil(cell, cx, cy, rx, ry, stones=0):
    rng = cell.rng
    area = ell(cx, cy, rx, ry, 0.18, rng.random() * 6)
    for (x, y) in area:
        edge = any((x + a, y + b) not in area for a, b in ((1, 0), (-1, 0), (0, 1), (0, -1)))
        if edge:
            if rng.random() < 0.6:
                cell.put(x, y, DEN_DIRT[2])
            continue
        n = ((x * 7 + y * 13) % 11) / 11
        cell.put(x, y, DEN_DIRT[3] if n < 0.45 else DEN_DIRT[4] if n < 0.7 else DEN_DIRT[2])
    inside = sorted(area)
    for _ in range(len(inside) // 10):
        x, y = rng.choice(inside)
        cell.put(x, y, DEN_DIRT[5])
        cell.put(x + 1, y + 1, DEN_DIRT[1])
    for _ in range(stones):
        x, y = rng.choice(inside)
        r = rng.choice([1, 1, 2])
        for dx in range(-r, r + 1):
            cell.put(x + dx, y, DEN_STONE[1] if dx < r else DEN_STONE[0])
            cell.put(x + dx, y - 1, DEN_STONE[2] if dx < 0 else DEN_STONE[1])
        cell.put(x - r + 1, y - 1, DEN_STONE[3])
        cell.put(x + r + 1, y, DEN_STONE[0])


def pit(cell, cx, cy, rx, stones=0, roots=0):
    """O buraco no chão: a terra cavada em volta, a parede de trás à vista e o fundo escuro."""
    rng = cell.rng
    ry = rx * 0.55
    spoil(cell, cx, cy + ry * 0.5, rx * 1.75, ry * 1.9, stones)
    holeset = ell(cx, cy, rx, ry, 0.08, rng.random() * 6)
    depth = ry * 1.1
    floor = ell(cx, cy + depth, rx, ry)
    rim = {(x + a, y + b) for x, y in holeset for a, b in ((1, 0), (-1, 0), (0, -1), (0, 1))} - holeset
    for (x, y) in rim:
        cell.put(x, y, DEN_DIRT[1] if y < cy else DEN_DIRT[5] if (x + y) % 3 else DEN_DIRT[4])
    top = {}
    for x, y in holeset:
        top[x] = min(top.get(x, y), y)
    for (x, y) in holeset:
        if (x, y) in floor:
            d = ((x + 0.5 - cx) / rx) ** 2 + ((y + 0.5 - cy - depth * 0.5) / ry) ** 2
            cell.put(x, y, DEN_HOLE[0] if d < 0.7 else DEN_HOLE[1])
        else:
            k = y - top[x]
            side = (x + 0.5 - cx) / rx
            wall = [DEN_DIRT[3], DEN_DIRT[2], DEN_DIRT[1], DEN_HOLE[2]]
            index = min(3, int(k * 4 / max(2.0, depth)) + (1 if side > 0.45 else 0))
            cell.put(x, y, wall[index])
    for _ in range(roots):
        x = round(cx + rng.uniform(-rx * 0.6, rx * 0.6))
        y = top.get(x)
        if y is not None:
            for k in range(rng.randint(2, max(3, int(depth)))):
                cell.put(x + (k // 3), y + k, ROOT[k % 2])
    hang = [HILL_GRASS[4], HILL_GRASS[3], HILL_GRASS[3], HILL_GRASS[2], HILL_GRASS[2], HILL_GRASS[1]]
    for x in sorted(top):
        if rng.random() > 0.75:
            continue
        side = abs(x + 0.5 - cx) / rx
        length = max(2, round(rng.uniform(2.0, depth * 1.0) * (1.0 - side * 0.5)))
        y0 = top[x] - 1
        cell.put(x, y0 - 1, HILL_GRASS[4])
        drift = rng.choice([-1, 0, 0, 1])
        for k in range(length + 1):
            px = x + (drift if k > length // 2 else 0)
            cell.put(px, y0 + k, hang[min(len(hang) - 1, k * len(hang) // (length + 1))])
    for _ in range(int(rx * 2)):
        x = round(cx + rng.uniform(-rx * 1.5, rx * 1.5))
        y = min((yy for xx, yy in rim if xx == x), default=None)
        if y is not None and rng.random() < 0.6:
            cell.put(x, y - 1, HILL_GRASS[4])
            cell.put(x + 1, y - 2, HILL_GRASS[3])


TUFT = [(44, 76, 30), (78, 118, 40), (116, 158, 50), (144, 188, 60), (178, 214, 92)]
MOUND = [(54, 26, 22), (104, 58, 44), (140, 84, 60), (176, 118, 82), (206, 152, 108), (226, 186, 128)]
MOUND_HOLE = [(40, 18, 16), (58, 26, 22)]
SAND = [(150, 104, 60), (196, 146, 80), (222, 186, 120)]


def mound_den(cell, cx, base, w, h, stones=0):
    """A toca do exemplo do dono: o monte de terra em cone, claro à esquerda e escuro à
    direita, a boca em arco, o chão claro espalhado na frente e o tufo de grama no alto."""
    rng = cell.rng
    top = base - h
    shape = {}
    for y in range(round(top), base + 1):
        t = (y - top) / h
        half = w / 2 * max(0.28, t ** 0.55)
        wob = rng.choice([0, 0, 0, 1])
        for x in range(round(cx - half) - wob, round(cx + half) + 1):
            shape[(x, y)] = (x + 0.5 - cx) / max(half, 1)
    for (x, y), nx in shape.items():
        edge = any((x + a, y + b) not in shape for a, b in ((1, 0), (-1, 0), (0, -1)))
        if edge:
            cell.put(x, y, MOUND[0])
            continue
        n = nx + 0.18 * math.sin(x * 1.3 + y * 0.9)
        tone = MOUND[5] if n < -0.6 else MOUND[4] if n < -0.1 else MOUND[3] if n < 0.35 else MOUND[2] if n < 0.7 else MOUND[1]
        speck = random.Random(x * 1009 + y * 917).random()
        if n < -0.1 and speck < 0.07:
            tone = SAND[2]
        if n > 0.3 and speck < 0.09:
            tone = MOUND[1]
        cell.put(x, y, tone)
    aw, ah = w * 0.22, h * 0.5
    ax = cx + w * 0.02
    arch = set()
    for y in range(round(base - ah), base + 1):
        for x in range(round(ax - aw), round(ax + aw) + 1):
            cy = base - ah + aw * 0.9
            if y >= cy or ((x + 0.5 - ax) / aw) ** 2 + ((y + 0.5 - cy) / (aw * 0.9)) ** 2 <= 1.0:
                arch.add((x, y))
    for (x, y) in arch:
        cell.put(x, y, MOUND_HOLE[0] if ((x + 0.5 - ax) / aw) ** 2 < 0.6 else MOUND_HOLE[1])
    for (x, y) in arch:
        if (x, y - 1) not in arch:
            cell.put(x, y - 1, MOUND[0])
            if (x + 0.5 - ax) < 0:
                cell.put(x - 1, y - 2, SAND[2])
        if (x - 1, y) not in arch:
            cell.put(x - 1, y, MOUND[0])
            cell.put(x - 2, y, SAND[2] if y < base - ah * 0.4 else MOUND[4])
        if (x + 1, y) not in arch:
            cell.put(x + 1, y, MOUND[0])
    lip_y = base
    for x in range(round(ax - aw) - 1, round(ax + aw) + 2):
        cell.put(x, lip_y, SAND[1])
        cell.put(x, lip_y - 1, SAND[0] if (x % 3) else SAND[1])
    for x in range(round(ax - aw * 0.8), round(ax + aw * 0.8) + 1):
        cell.put(x, lip_y + 1, SAND[1] if x % 4 else SAND[2])
    for x in range(round(ax - aw * 0.4), round(ax + aw * 0.5) + 1):
        cell.put(x, lip_y + 2, SAND[0])
    for x in range(round(ax - aw) + 1, round(ax + aw)):
        if rng.random() < 0.35:
            cell.put(x, lip_y - 2, SAND[0])
    for _ in range(stones):
        x = round(cx + rng.uniform(-w * 0.45, w * 0.45))
        if abs(x - ax) > aw + 2:
            cell.put(x, base, DEN_STONE[1])
            cell.put(x + 1, base, DEN_STONE[0])
            cell.put(x, base - 1, DEN_STONE[2])
    cap_h = h * 0.3
    circles = []
    for k in range(5):
        r = rng.uniform(w * 0.08, w * 0.11) + 1
        circles.append((cx + (k - 2) * w * 0.075 + rng.uniform(-1, 1), top + cap_h * (0.35 + 0.3 * (abs(k - 2) / 2)) + rng.uniform(-1, 1), r))
    circles.append((cx - w * 0.03, top + cap_h * 0.15, w * 0.1 + 1))
    cap = set()
    for (gx, gy, r) in circles:
        cap |= ell(gx, gy, r, r * 0.75)
    blades = set()
    for x in sorted({x for x, _ in cap}):
        ytop = min(y for xx, y in cap if xx == x)
        if rng.random() < 0.6:
            lean = rng.choice([-1, 0, 1])
            n = rng.randint(2, max(3, int(h * 0.12)))
            for k in range(1, n + 1):
                blades.add((x + (lean if k > n // 2 else 0), ytop - k))
        ybot = max(y for xx, y in cap if xx == x)
        if rng.random() < 0.55:
            for k in range(1, rng.randint(2, max(3, int(h * 0.1)))):
                blades.add((x, ybot + k))
    grass = cap | blades
    for (x, y) in grass:
        edge = any((x + a, y + b2) not in grass for a, b2 in ((1, 0), (-1, 0), (0, 1), (0, -1)))
        nx = (x + 0.5 - cx) / (w * 0.3)
        if edge:
            tone = TUFT[0]
        elif nx < -0.3:
            tone = TUFT[4] if random.Random(x * 31 + y * 7).random() < 0.6 else TUFT[3]
        elif nx < 0.3:
            tone = TUFT[3] if random.Random(x * 17 + y * 13).random() < 0.75 else TUFT[2]
        else:
            tone = TUFT[2] if random.Random(x * 11 + y * 29).random() < 0.7 else TUFT[1]
        cell.put(x, y, tone)
    for _ in range(2):
        x, y = rng.choice(sorted(cap))
        if cell.pixels.get((x, y)) not in (TUFT[0],):
            cell.put(x, y, SAND[2])
            cell.put(x + 1, y, SAND[2])



def burrow(cell, variant):
    rng = cell.rng
    if variant == 3:
        pit(cell, BASE[0] - 9, BASE[1] - 6, 3.5)
        pit(cell, BASE[0] + 8, BASE[1] - 4, 4.0)
        return None
    pit(cell, BASE[0], BASE[1] - 8 + variant, [4.5, 6.5, 8.0][variant], stones=variant, roots=variant // 2)
    return None


def burrow_mound(cell, variant):
    w, h = [(20, 13), (24, 16), (30, 21), (34, 24)][variant]
    mound_den(cell, BASE[0], BASE[1] - 2, w, h, stones=variant)
    return (w // 2, 2)


def big_prop(draw, seed, *args):
    cell = BigCell(random.Random(seed), (100, 92))
    draw(cell, *args)
    image = cell.image()
    out = Image.new("RGBA", image.size, (0, 0, 0, 0))
    ImageDraw.Draw(out).ellipse((10, 64, 90, 90), fill=(12, 26, 18, 60))
    out.alpha_composite(image)
    return out


def big_burrow(seed):
    rng = random.Random(f"big_burrow:{seed}")
    return big_prop(pit, f"big_burrow:{seed}", 50, 66, rng.uniform(15.5, 18.0), 7, 4)


def big_burrow_mound(seed):
    rng = random.Random(f"big_burrow_mound:{seed}")
    return big_prop(mound_den, f"big_burrow_mound:{seed}", 50, 84, rng.randint(64, 72), rng.randint(46, 52), 6)


CRYSTAL = [(30, 56, 84), (58, 112, 146), (98, 168, 196), (150, 214, 230), (214, 244, 250), (250, 255, 255)]
AMETHYST = [(52, 30, 76), (98, 62, 140), (146, 108, 192), (194, 160, 228), (232, 214, 250), (252, 246, 255)]
CRACK = [(14, 16, 22), (28, 32, 40)]
BROWN_STONE = [(47, 39, 34), (76, 64, 56), (98, 84, 74), (124, 108, 94), (152, 135, 116), (184, 167, 145)]
EGG = [(150, 136, 108), (214, 206, 184), (240, 236, 222), (255, 254, 248)]
BLUE_EGG = [(96, 128, 136), (164, 200, 206), (198, 226, 230), (236, 250, 252)]
FEATHER_WHITE = [(98, 104, 110), (176, 182, 186), (220, 224, 226), (248, 250, 250)]
FEATHER_GREY = [(52, 56, 62), (100, 106, 114), (138, 144, 152), (182, 188, 194)]
FEATHER_BROWN = [(54, 36, 24), (108, 76, 48), (150, 112, 74), (196, 160, 112)]


def shard(cell, bx, by, height, width, lean, palette):
    ax, ay = math.sin(lean), -math.cos(lean)
    px, py = -ay, ax
    inside = {}
    for y in range(int(by - height) - 2, int(by) + 2):
        for x in range(int(bx - height) - 2, int(bx + height) + 2):
            dx, dy = x + 0.5 - bx, y + 0.5 - by
            v = dx * ax + dy * ay
            u = dx * px + dy * py
            if v < -1 or v > height:
                continue
            half = width / 2 if v < height * 0.7 else width / 2 * (height - v) / (height * 0.3)
            if abs(u) <= half:
                inside[(x, y)] = (u / max(half, 0.5), v / height)
    for (x, y), (u, v) in inside.items():
        if any((x + a, y + b) not in inside for a, b in ((1, 0), (-1, 0), (0, -1))):
            cell.put(x, y, palette[0])
        elif v > 0.7:
            cell.put(x, y, palette[5] if u < 0 else palette[3])
        elif u < -0.35:
            cell.put(x, y, palette[4])
        elif u < 0.3:
            cell.put(x, y, palette[3] if v > 0.25 else palette[2])
        else:
            cell.put(x, y, palette[2] if v > 0.3 else palette[1])
    return inside


def sparkle(cell, x, y, color):
    cell.put(x, y, color)
    for a, b in ((1, 0), (-1, 0), (0, 1), (0, -1)):
        cell.put(x + a, y + b, color)


def crystal(cell, variant):
    rng = cell.rng
    palette = AMETHYST if variant == 3 else CRYSTAL
    shards = [
        [(0, 21, 6, 0.0), (-6, 14, 5, -0.45), (6, 11, 5, 0.5)],
        [(0, 30, 8, 0.05), (-8, 21, 6, -0.4), (9, 18, 6, 0.45), (-13, 11, 5, -0.8), (14, 10, 4, 0.85)],
        [(-8, 12, 5, -0.2), (-3, 8, 4, 0.35), (9, 10, 5, 0.25)],
        [(1, 25, 7, -0.05), (-7, 17, 6, -0.5), (8, 15, 5, 0.4), (3, 8, 4, 0.9)],
    ][variant]
    cell.glow = (palette[3], 15 + variant * 2, 7)
    base_y = BASE[1] - 3
    if variant != 2:
        facet_rock(cell, STONE[:5], 18 + variant * 3, 7, cracks=1)
    order = sorted(shards, key=lambda s: -s[1])
    for dx, height, width, lean in order:
        shard(cell, BASE[0] + dx, base_y - (2 if variant != 2 else 0), height, width, lean, palette)
    if variant != 2:
        for k in range(3):
            x = BASE[0] + (k - 1) * 7 + rng.randint(-1, 1)
            cell.put(x, BASE[1] - 1, STONE[2])
            cell.put(x + 1, BASE[1] - 1, STONE[1])
    if variant == 2:
        for x in range(BASE[0] - 11, BASE[0] - 2):
            cell.put(x, base_y + 1, CRACK[0])
        for x in range(BASE[0] + 5, BASE[0] + 12):
            cell.put(x, base_y + 1, CRACK[0])
    tips = sorted(shards, key=lambda s: -s[1])[: 2 if variant == 1 else 1]
    for dx, height, width, lean in tips:
        sparkle(cell, round(BASE[0] + dx + math.sin(lean) * height * 0.8) - 2, round(base_y - math.cos(lean) * height * 0.8), palette[5])
    return None


def ground_crack(cell, variant):
    rng = cell.rng
    length = [24, 36, 30, 42][variant]
    deep = [3.0, 4.5, 4.0, 5.0][variant]
    gap = {}
    x0 = BASE[0] - length // 2
    y = BASE[1] - 10 + rng.randint(-1, 1)
    for i in range(length):
        t = i / (length - 1)
        w = max(1, round(deep * math.sin(t * math.pi) ** 0.7 + rng.uniform(-0.6, 0.6)))
        if rng.random() < 0.3:
            y += rng.choice([-1, 1])
        gap[x0 + i] = (y, w)
    branches = []
    if variant in (2, 3):
        bx = x0 + length // 2 + rng.randint(-4, 4)
        by, bw = gap[bx]
        side = 1 if variant == 2 else -1
        for k in range(1, 11):
            branches.append((bx + side * (k // 2), by + bw + k - 1, 2 if k < 6 else 1))
    def column(x, y, w):
        cell.put(x, y - 1, STONE[0])
        wall = min(2, w - 1)
        for k in range(w):
            if k < wall:
                cell.put(x, y + k, STONE[2] if k == 0 else STONE[1])
            else:
                cell.put(x, y + k, CRACK[0] if k < w - 1 or w < 3 else CRACK[1])
        cell.put(x, y + w, STONE[6])
        cell.put(x, y + w + 1, STONE[4])
    for x, (y, w) in gap.items():
        column(x, y, w)
    for x, y, w in branches:
        column(x, y, w + 1)
    for _ in range(variant + 2):
        x = rng.choice(list(gap))
        y, w = gap[x]
        px, py = x + rng.randint(-3, 3), y + w + rng.randint(3, 5)
        for dx, c in ((0, STONE[3]), (1, STONE[2]), (2, STONE[0])):
            cell.put(px + dx, py, c)
        cell.put(px, py - 1, STONE[5])
        cell.put(px + 1, py - 1, STONE[4])
    return None


def egg(cell, x, y, palette):
    for dx, dy in ((0, 0), (1, 0), (0, -1), (1, -1), (0, -2), (1, -2), (-1, -1), (2, -1)):
        cell.put(x + dx, y + dy, palette[2])
    cell.put(x + 1, y, palette[1])
    cell.put(x + 2, y - 1, palette[1])
    cell.put(x, y - 2, palette[3])
    cell.put(x - 1, y - 1, palette[3])
    cell.put(x + 1, y - 1, palette[0] if (x + y) % 2 else palette[2])
    for dx, dy in ((-1, 0), (2, 0), (-2, -1), (3, -1), (-1, -2), (2, -2), (0, -3), (1, -3), (0, 1), (1, 1)):
        if (x + dx, y + dy) not in cell.pixels or cell.pixels[(x + dx, y + dy)] not in palette:
            cell.put(x + dx, y + dy, palette[0])


def rock_nest(cell, variant):
    rng = cell.rng
    rx, ry = [12, 11, 11, 14][variant], [5.5, 5.0, 5.0, 6.5][variant]
    cx, cy = BASE[0], BASE[1] - 6
    if variant == 1:
        facet_rock(cell, BROWN_STONE, 30, 10, cracks=1)
        cy -= 8
    outer = ell(cx, cy, rx, ry)
    for (x, y) in list(outer):
        if y >= cy:
            for k in range(1, 4):
                outer.add((x, y + k))
    inner = ell(cx, cy - 1, rx * 0.62, ry * 0.5)
    for (x, y) in outer:
        cell.put(x, y, BARK[1] if y > cy + 1 else BARK[2])
    for (x, y) in inner:
        cell.put(x, y, BARK[0] if y < cy - 1 else (64, 44, 30))
    twig_colors = [BARK[2], BARK[3], DRY_BARK[2], DRY_BARK[3], BARK[1]]
    ring = sorted(outer - inner)
    for _ in range(int(rx * 7)):
        x, y = rng.choice(ring)
        a = rng.uniform(-0.5, 0.5) + (0 if rng.random() < 0.7 else math.pi / 2)
        n = rng.randint(3, 6)
        color = rng.choice(twig_colors)
        for k in range(n):
            px, py = round(x + math.cos(a) * k), round(y + math.sin(a) * k * 0.5)
            if (px, py) not in inner:
                cell.put(px, py, color)
    for (x, y) in outer:
        if any((x + a, y + b) not in outer for a, b in ((1, 0), (-1, 0), (0, 1))) and y >= cy - 1:
            cell.put(x, y, BARK[0])
    for _ in range(5):
        x = cx + rng.choice([-1, 1]) * rng.randint(round(rx) - 2, round(rx))
        y = cy + rng.randint(-2, 1)
        d = 1 if x > cx else -1
        for k in range(rng.randint(2, 4)):
            cell.put(x + d * k, y - (k // 2), DRY_BARK[2] if k else BARK[1])
    eggs = [[(-4, 0), (1, 0)], [(-5, 0), (-1, -1), (3, 0)], [], [(-6, 0), (-2, -1), (2, 0), (5, -1)]][variant]
    palette = BLUE_EGG if variant == 3 else EGG
    for ex, ey in eggs:
        egg(cell, cx + ex, cy + ey, palette)
    if variant == 2:
        feather(cell, cx - 4, cy, cx + 9, cy - 4, FEATHER_WHITE, 2.2, barred=False)
    return None


def feather(cell, x0, y0, x1, y1, palette, wide, barred):
    length = math.hypot(x1 - x0, y1 - y0)
    ax, ay = (x1 - x0) / length, (y1 - y0) / length
    inside = {}
    for y in range(int(min(y0, y1)) - 4, int(max(y0, y1)) + 5):
        for x in range(int(min(x0, x1)) - 4, int(max(x0, x1)) + 5):
            dx, dy = x + 0.5 - x0, y + 0.5 - y0
            t = (dx * ax + dy * ay) / length
            d = -dx * ay + dy * ax
            if not 0.0 <= t <= 1.0:
                continue
            w = wide * math.sin(math.pi * min(1.0, t * 1.15)) ** 0.6 if t > 0.12 else 0.0
            if abs(d) <= max(w, 0.5):
                inside[(x, y)] = (t, d)
    for (x, y), (t, d) in inside.items():
        edge = any((x + a, y + b) not in inside for a, b in ((1, 0), (-1, 0), (0, 1), (0, -1)))
        if abs(d) < 0.55:
            color = palette[3]
        elif edge:
            color = palette[0]
        elif barred and int(t * length) % 3 == 0:
            color = palette[1]
        else:
            color = palette[2] if d < 0 else palette[1]
        cell.put(x, y, color)


def fallen_feathers(cell, variant):
    rng = cell.rng
    cx, cy = BASE[0], BASE[1] - 4
    sets = [
        [(-7, 1, 7, -3, FEATHER_WHITE, 2.6, False)],
        [(-13, 0, 0, -4, FEATHER_BROWN, 2.6, True), (1, 3, 13, 0, FEATHER_WHITE, 2.3, False)],
        [(-14, -1, -5, 2, FEATHER_GREY, 2.0, False), (-3, -4, 6, -6, FEATHER_GREY, 2.0, False), (2, 3, 12, 1, FEATHER_WHITE, 2.0, False)],
        [(-11, 3, 11, -4, FEATHER_BROWN, 3.2, True)],
    ][variant]
    for x0, y0, x1, y1, palette, wide, barred in sets:
        feather(cell, cx + x0, cy + y0, cx + x1, cy + y1, palette, wide, barred)
    for _ in range(variant):
        x, y = cx + rng.randint(-8, 8), cy + rng.randint(2, 4)
        cell.put(x, y, FEATHER_WHITE[3])
        cell.put(x + 1, y, FEATHER_WHITE[2])
    return None


def render(cell, shadow):
    image = cell.image(shadow)
    glow = getattr(cell, "glow", None)
    if not glow:
        return image
    color, rx, ry = glow
    layer = Image.new("RGBA", image.size, (0, 0, 0, 0))
    data = layer.load()
    cx, cy = BASE[0], BASE[1] - 4
    for y in range(image.height):
        for x in range(image.width):
            d = ((x + 0.5 - cx) / rx) ** 2 + ((y + 0.5 - cy) / ry) ** 2
            if d < 1.0:
                data[x, y] = tuple(color) + (int(70 * (1.0 - d)),)
    layer.alpha_composite(image)
    return layer


BONE = [(96, 84, 68), (168, 156, 134), (212, 202, 180), (240, 234, 218)]
DUNE = [(168, 124, 72), (195, 152, 94), (222, 186, 122), (240, 215, 156)]
SNOW_BIRCH_LEAVES = [(22, 52, 44), (40, 80, 62), (62, 108, 78), (92, 136, 94), (130, 164, 118), (170, 194, 150)]


def stroke(points, width):
    body = set()
    for (x0, y0), (x1, y1) in zip(points, points[1:]):
        n = max(1, int(max(abs(x1 - x0), abs(y1 - y0)) * 2))
        for k in range(n + 1):
            x, y = x0 + (x1 - x0) * k / n, y0 + (y1 - y0) * k / n
            for dx in range(width):
                for dy in range(width):
                    body.add((round(x - width / 2 + dx), round(y - width / 2 + dy)))
    return body


def paint_bone(cell, body, palette=BONE):
    for (x, y) in body:
        if (x, y - 1) not in body or (x - 1, y) not in body:
            cell.put(x, y, palette[3])
        elif (x, y + 1) not in body:
            cell.put(x, y, palette[1])
        else:
            cell.put(x, y, palette[2])
    for (x, y) in body:
        for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            if (x + dx, y + dy) not in body and (x + dx, y + dy) not in cell.pixels:
                cell.put(x + dx, y + dy, palette[0])


def sand_heap(cell, cx, cy, rx, ry):
    heap = ell(cx, cy, rx, ry)
    for (x, y) in heap:
        top = (x, y - 1) not in heap
        cell.put(x, y, DUNE[3] if top else DUNE[2] if y < cy else DUNE[1])
    for (x, y) in heap:
        if (x, y + 1) not in heap and (x + 1, y) in heap:
            cell.put(x, y + 1, DUNE[0])


def ribcage(cell, variant):
    count, height = [(4, 17), (5, 23), (5, 19), (4, 20)][variant]
    spread = 8 if count == 4 else 7
    x0 = max(9, BASE[0] - (count - 1) * spread // 2 - 4)
    spine_y = BASE[1] - 5
    ribs = []
    for i in range(count):
        h = height * (1.0 - 0.12 * abs(i - (count - 1) * 0.3))
        if variant == 2 and i >= count - 2:
            h *= 0.5
        ribs.append((x0 + i * spread, h))

    def rib(x, h, dx, dy):
        return stroke([(x + dx + 6 * (k / 6) ** 2, spine_y + dy - h * (k / 6) ** 0.85) for k in range(7)], 2)

    for x, h in ribs:
        body = stroke([(x - 4 + 6 * (k / 6) ** 2, spine_y - 2 - h * 0.85 * (k / 6) ** 0.85) for k in range(7)], 1)
        for (px, py) in body:
            cell.put(px, py, BONE[1])
            if (px - 1, py) not in body:
                cell.put(px - 1, py, BONE[0])
    for x, h in ribs:
        paint_bone(cell, rib(x, h, 0, 0))
    spine = stroke([(x0 - 5, spine_y + 1), (x0 + count * spread, spine_y - 1)], 3)
    paint_bone(cell, spine)
    for i in range(count + 1):
        cell.put(x0 - 4 + i * 4, spine_y - 1, BONE[0])
    sand_heap(cell, x0 - 4, spine_y + 1, 4.5, 3)
    sand_heap(cell, x0 + count * spread // 2 + 2, spine_y + 3, 10, 2.5)
    if variant == 3:
        skull(cell, BASE[0] + 9, BASE[1] + 1, 1)
    return (15, 2)


def skull(cell, x, y, size):
    w, h = 6 + size * 2, 4 + size
    body = set(ell(x, y - h / 2, w / 2, h / 2)) | set(ell(x + w * 0.45, y - h * 0.35, w * 0.3, h * 0.3))
    paint_bone(cell, body)
    cell.put(round(x - 1), round(y - h / 2), (40, 32, 26))
    cell.put(round(x), round(y - h / 2), (40, 32, 26))
    cell.put(round(x + w * 0.55), round(y - h * 0.3), BONE[0])
    for k in range(3):
        cell.put(round(x - w / 2 - 1 - k), round(y - h + k * 0) - k // 2, BONE[3] if k < 2 else BONE[2])
        cell.put(round(x - w / 2 - 1 - k), round(y - h + 1) - k // 2, BONE[0])


def bone(cell, x0, y0, x1, y1):
    body = stroke([(x0, y0), (x1, y1)], 2)
    for x, y in ((x0, y0), (x1, y1)):
        body |= ell(x - 0.5, y - 1.5, 1.6, 1.6) | ell(x - 0.5, y + 1.0, 1.6, 1.6)
    paint_bone(cell, body)


def bones(cell, variant):
    rng = cell.rng
    cx, cy = BASE[0], BASE[1] - 5
    if variant == 0:
        bone(cell, cx - 8, cy + 1, cx + 8, cy - 3)
    elif variant == 1:
        bone(cell, cx - 7, cy - 2, cx + 6, cy + 2)
        bone(cell, cx - 5, cy + 3, cx + 7, cy - 3)
    elif variant == 2:
        bone(cell, cx - 10, cy, cx - 2, cy - 2)
        bone(cell, cx + 2, cy + 2, cx + 9, cy + 1)
        for k in range(3):
            v = ell(cx - 3 + k * 4, cy - 5 + k % 2, 1.6, 1.2)
            paint_bone(cell, v)
    else:
        skull(cell, cx - 2, cy + 2, 2)
        bone(cell, cx + 5, cy + 3, cx + 13, cy + 1)
    sand_heap(cell, cx + rng.randint(-6, 6), cy + 4, 4, 1.5)
    return None


def snow_cap(cell, body, rng, depth=2):
    for (x, y) in sorted(body):
        if (x, y - 1) in body:
            continue
        cell.put(x, y - 1, SNOW_TONES[2])
        if rng.random() < 0.55:
            cell.put(x, y - 2, SNOW_TONES[2] if rng.random() < 0.6 else SNOW_TONES[1])
        for k in range(depth):
            if (x, y + k) in body and rng.random() < 0.85 - k * 0.3:
                cell.put(x, y + k, SNOW_TONES[2] if k == 0 else SNOW_TONES[1])


def snow_birch(cell, variant):
    rng = cell.rng
    if variant < 2:
        tree(cell, SNOW_BIRCH_LEAVES, BIRCH_BARK, rng.randint(42, 47), rng.randint(17, 20), 6, 3, rng.randint(12, 15), bark_marks=True)
        canopy = {p for p, c in cell.pixels.items() if c in SNOW_BIRCH_LEAVES}
        lit = {p for p in canopy if SNOW_BIRCH_LEAVES.index(cell.pixels[p]) >= 4}
        snow_cap(cell, canopy, rng, depth=3)
        for p in lit:
            if rng.random() < 0.7:
                cell.put(*p, SNOW_TONES[2] if rng.random() < 0.7 else SNOW_TONES[1])
        for _ in range(16):
            x, y = rng.choice(sorted(canopy))
            cell.put(x, y, SNOW_TONES[2])
    else:
        height = rng.randint(40, 46)
        top = BASE[1] - height
        trunk(cell, BASE[0] - 1, top + 4, BASE[1], 3, BIRCH_BARK)
        for y in range(top + 6, BASE[1], 3):
            if rng.random() < 0.8:
                cell.put(BASE[0] - 1 + rng.randrange(3), y, BIRCH_BARK[0])
        twigs = set()
        for k in range(5 if variant == 2 else 7):
            y = top + 6 + k * (height - 18) // 8
            side = -1 if k % 2 == 0 else 1
            length = rng.randint(7, 11) - k // 3
            pts = [(BASE[0] + side, y), (BASE[0] + side * length * 0.45, y - length * 0.6), (BASE[0] + side * length * 0.7, y - length * 1.2)]
            body = stroke(pts, 1)
            twigs |= body
            for (x, yy) in body:
                cell.put(x, yy, (92, 84, 76))
            sx, sy = round(pts[1][0]), round(pts[1][1])
            for (x, yy) in stroke([(sx, sy), (sx + side * 3, sy - 4)], 1):
                cell.put(x, yy, (92, 84, 76))
                twigs.add((x, yy))
        for x in range(BASE[0] - 1, BASE[0] + 2):
            twigs.add((x, top + 4))
        snow_cap(cell, twigs, rng, depth=1)
    drift = ell(BASE[0], BASE[1] - 1, 7, 2)
    for (x, y) in drift:
        if (x, y) not in cell.pixels or y >= BASE[1] - 1:
            cell.put(x, y, SNOW_TONES[2] if (x, y - 1) not in drift else SNOW_TONES[1])
    return (8, 2)


CORAL_PINK = [(120, 36, 70), (196, 70, 110), (238, 120, 150), (255, 186, 200)]
CORAL_ORANGE = [(130, 56, 24), (214, 110, 50), (246, 162, 86), (255, 214, 150)]
CORAL_YELLOW = [(120, 100, 30), (196, 170, 60), (232, 210, 104), (252, 240, 170)]
CORAL_PURPLE = [(70, 40, 110), (124, 78, 170), (170, 124, 210), (214, 180, 240)]
CORAL_TEAL = [(20, 90, 96), (40, 146, 140), (90, 196, 176), (170, 236, 214)]
DEEP_RED = [(70, 18, 34), (124, 34, 52), (170, 60, 70), (214, 110, 110)]
DEEP_VIOLET = [(40, 24, 70), (74, 48, 120), (110, 80, 160), (156, 126, 200)]
FISH = [(40, 40, 50), (240, 170, 50), (255, 230, 140)]
PAD = [(16, 56, 30), (34, 96, 44), (58, 134, 58), (96, 172, 74), (150, 206, 104)]
PAD_RIM = [(120, 44, 40), (176, 74, 56)]
LOTUS = [(150, 60, 100), (226, 120, 160), (250, 190, 214), (255, 238, 244)]
WHITE_LOTUS = [(150, 160, 170), (220, 226, 230), (250, 252, 252)]
POLLEN = (250, 214, 70)


def coral_branch(cell, x, y, height, palette, rng, alpha, depth):
    tips = []

    def grow(px, py, length, angle, level):
        for k in range(length):
            qx, qy = round(px + math.sin(angle) * k), round(py - math.cos(angle) * k)
            cell.put(qx, qy, under(palette[1] if k < length - 1 else palette[3], alpha, depth))
            cell.put(qx + 1, qy, under(palette[2], alpha, depth))
        ex, ey = px + math.sin(angle) * length, py - math.cos(angle) * length
        if level < 2:
            for turn in (-0.55, 0.5):
                grow(ex, ey, max(2, length - 2 + rng.randint(-1, 1)), angle + turn + rng.uniform(-0.2, 0.2), level + 1)
        else:
            tips.append((round(ex), round(ey)))

    grow(x, y, max(3, height // 3), rng.uniform(-0.15, 0.15), 0)
    for tx, ty in tips:
        cell.put(tx, ty, under(palette[3], min(255, alpha + 40), depth * 0.6))


def brain_coral(cell, cx, cy, rx, palette, alpha, depth):
    ry = rx * 0.6
    def tone(x, y, edge):
        if edge:
            return under(palette[0], alpha, depth)
        groove = math.sin((x - cx) * 1.3 + math.sin((y - cy) * 1.1) * 2.2)
        light = (y - cy) < -ry * 0.2
        return under(palette[3] if groove > 0.5 and light else palette[2] if groove > -0.2 else palette[1], alpha, depth)
    sea.ellipse(cell, cx, cy, rx, ry, tone)


def fan_coral(cell, cx, cy, width, height, palette, alpha, depth):
    for k in range(-width, width + 1):
        top = cy - height * math.cos(k / width * 1.2)
        for y in range(round(top), cy + 1):
            mesh = (k + y) % 2 == 0 or y == round(top)
            if mesh:
                cell.put(cx + k, y, under(palette[3] if y == round(top) else palette[2], alpha, depth))
            elif (k * 3 + y) % 5 == 0:
                cell.put(cx + k, y, under(palette[1], alpha, depth))
    for y in range(cy - 2, cy + 1):
        cell.put(cx, y, under(palette[0], alpha, depth))


def tube_coral(cell, cx, cy, palette, rng, alpha, depth):
    for k in range(rng.randint(3, 5)):
        x = cx + k * 2 - 4
        h = rng.randint(3, 6)
        for y in range(cy - h, cy + 1):
            cell.put(x, y, under(palette[2], alpha, depth))
        cell.put(x, cy - h - 1, under(palette[0], alpha, depth))
        cell.put(x, cy - h, under(palette[3], alpha, depth))


def fish(cell, x, y, facing):
    rows = [" ##.#", "####.", " ##.#"]
    for dy, row in enumerate(rows):
        for dx, ch in enumerate(row):
            if ch == "#":
                px = x + (dx if facing < 0 else 4 - dx)
                color = FISH[2] if dy == 0 and dx in (1, 2) else FISH[1]
                cell.put(px, y + dy - 1, under(color, 235, 0.1))
    cell.put(x + (0 if facing < 0 else 4), y, under(FISH[0], 235, 0.1))


def coral(cell, variant):
    rng = cell.rng
    alpha, depth = 225, 0.12
    bed = ell(BX, BY - 4, 15, 4.5)
    for (x, y) in bed:
        if rng.random() < 0.45:
            cell.put(x, y, under((222, 206, 156), 150, 0.2))
    if variant == 0:
        coral_branch(cell, BX - 5, BY - 3, 20, CORAL_PINK, rng, alpha, depth)
        coral_branch(cell, BX + 7, BY - 2, 15, CORAL_PINK, rng, alpha, depth)
        tube_coral(cell, BX - 11, BY - 1, CORAL_YELLOW, rng, alpha, depth)
    elif variant == 1:
        brain_coral(cell, BX - 4, BY - 6, 9, CORAL_YELLOW, alpha, depth)
        coral_branch(cell, BX + 9, BY - 2, 16, CORAL_ORANGE, rng, alpha, depth)
    elif variant == 2:
        fan_coral(cell, BX - 2, BY - 3, 9, 15, CORAL_PURPLE, alpha, depth)
        tube_coral(cell, BX + 10, BY - 1, CORAL_TEAL, rng, alpha, depth)
        brain_coral(cell, BX - 13, BY - 3, 4.5, CORAL_PINK, alpha, depth)
    else:
        coral_branch(cell, BX - 7, BY - 3, 18, CORAL_ORANGE, rng, alpha, depth)
        brain_coral(cell, BX + 7, BY - 4, 7, CORAL_TEAL, alpha, depth)
        fish(cell, BX - 3, BY - 22, 1)
        fish(cell, BX + 7, BY - 18, -1)
        fish(cell, BX + 2, BY - 25, 1)
    sea.ripple(cell, BX, BY - 4, 17, 5)
    return None


def deep_coral(cell, variant):
    rng = cell.rng
    alpha, depth = 205, 0.3
    palette = [DEEP_RED, DEEP_VIOLET, DEEP_VIOLET, DEEP_RED][variant]
    if variant == 0:
        coral_branch(cell, BX - 7, BY - 2, 27, palette, rng, alpha, depth)
        coral_branch(cell, BX + 8, BY - 2, 21, palette, rng, alpha, depth)
    elif variant == 1:
        for k, (dx, w) in enumerate(((-7, 9), (6, 11), (-1, 8))):
            y = BY - 7 - k * 7
            def tone(x, yy, edge, y=y):
                return under(palette[0] if edge else palette[3] if yy < y else palette[2], alpha, depth)
            for yy in range(y + 2, BY - 1):
                cell.put(BX + dx, yy, under(palette[1], alpha - 20, depth))
                cell.put(BX + dx + 1, yy, under(palette[0], alpha - 20, depth))
            sea.ellipse(cell, BX + dx, y, w, 2.6, tone)
    elif variant == 2:
        fan_coral(cell, BX, BY - 3, 14, 24, palette, alpha, depth)
        brain_coral(cell, BX + 14, BY - 3, 5, DEEP_RED, alpha, depth)
    else:
        brain_coral(cell, BX - 5, BY - 8, 13, palette, alpha, depth)
        coral_branch(cell, BX + 13, BY - 2, 19, DEEP_VIOLET, rng, alpha, depth)
    for _ in range(4):
        x, y = BX + rng.randint(-14, 14), BY - rng.randint(18, 34)
        cell.put(x, y, (200, 230, 240, 110))
    sea.ripple(cell, BX, BY - 4, 18, 5)
    return None


def pad(cell, cx, cy, rx, giant=False):
    ry = rx * (0.5 if giant else 0.55)
    notch = math.atan2(1, 0.7)

    def tone(x, y, edge):
        dx, dy = (x + 0.5 - cx) / rx, (y + 0.5 - cy) / ry
        a = math.atan2(dy, dx)
        if not giant and abs(a - notch) < 0.28 and dx * dx + dy * dy > 0.04:
            return None
        if edge:
            if giant:
                return PAD_RIM[1] if y > cy else PAD[4]
            return PAD[0]
        if giant and dx * dx + dy * dy > 0.72:
            return PAD[1] if y <= cy else PAD[2]
        vein = abs(math.sin(a * (8 if giant else 5))) < 0.16
        light = dy < -0.25 and dx < 0.3
        return PAD[2] if vein else PAD[4] if light and (x + y) % 3 else PAD[3]

    shape = sea.ellipse(cell, cx, cy, rx, ry, tone)
    if giant:
        for (x, y) in shape:
            if (x, y + 1) not in shape and y > cy:
                cell.put(x, y + 1, PAD_RIM[0])
    return shape


def lotus(cell, x, y, palette):
    for dx, dy, k in ((-2, 0, 1), (2, 0, 1), (-1, -1, 2), (1, -1, 2), (0, -2, 2), (-1, 0, 2), (1, 0, 2), (0, -1, 3), (0, 0, 3), (-3, 1, 0), (3, 1, 0), (-2, 1, 1), (2, 1, 1), (0, 1, 1)):
        cell.put(x + dx, y + dy, palette[min(k, len(palette) - 1)])
    if palette is LOTUS:
        cell.put(x, y - 1, POLLEN)


def lily_pad(cell, variant):
    rng = cell.rng
    if variant == 0:
        pad(cell, BX - 5, BY - 6, 6)
        pad(cell, BX + 6, BY - 3, 5)
    elif variant == 1:
        pad(cell, BX - 7, BY - 8, 5)
        pad(cell, BX + 5, BY - 7, 6)
        pad(cell, BX - 1, BY - 2, 5)
        lotus(cell, BX + 6, BY - 9, LOTUS)
    elif variant == 2:
        pad(cell, BX + 1, BY - 6, 13, giant=True)
        pad(cell, BX - 14, BY - 1, 4)
    else:
        pad(cell, BX - 4, BY - 5, 7)
        pad(cell, BX + 8, BY - 8, 4)
        lotus(cell, BX - 6, BY - 7, WHITE_LOTUS)
    sea.ripple(cell, BX, BY - 4, 15, 5)
    return None


for kind in (coral, deep_coral, lily_pad):
    kind.cell_class = sea.SeaCell


WOOD = [(34, 22, 16), (62, 42, 28), (90, 62, 42), (118, 86, 58), (146, 110, 76), (176, 138, 98), (206, 172, 128)]
WET_WOOD = [(26, 20, 16), (44, 34, 26), (62, 50, 38), (80, 66, 50)]
WRECK_ALGAE = [(34, 70, 44), (58, 102, 56), (92, 136, 70)]
BARNACLE_DOT = [(150, 144, 130), (222, 216, 200)]
CLOTH = [(112, 100, 84), (168, 156, 132), (208, 198, 172), (236, 230, 212)]
ROPE = [(96, 78, 50), (150, 126, 84), (190, 168, 120)]
IRON = [(30, 30, 34), (62, 60, 62), (96, 90, 86)]
HOLE_DARK = [(14, 10, 8), (28, 20, 14)]
BRASS = [(110, 78, 30), (196, 150, 60), (240, 208, 120)]
SAND = [(160, 136, 104), (200, 180, 144), (226, 212, 180), (244, 236, 214)]


def sand_bank(cell, cx, cy, rx, ry, seed=0):
    bank = ell(cx, cy, rx, ry, 0.15, seed)
    covered = {(x, y - 1) for (x, y) in bank if (x, y - 1) not in bank and cell.pixels.get((x, y - 1), SAND[0]) not in SAND}
    for (x, y) in bank:
        top = (x, y - 1) not in bank
        cell.put(x, y, SAND[3] if top else SAND[2] if (x * 7 + y * 3) % 9 else SAND[1])
    for (x, y) in covered:
        cell.put(x, y, WET_WOOD[0])
        cell.put(x, y + 1, SAND[1])
    for (x, y) in bank:
        if (x, y + 1) not in bank and (x - 1, y) in bank:
            cell.put(x, y, SAND[1])
    return bank


def plank(cell, x0, y0, x1, y1, width=3, nails=True, broken=True):
    rng = cell.rng
    length = math.hypot(x1 - x0, y1 - y0)
    ax, ay = (x1 - x0) / length, (y1 - y0) / length
    body = {}
    for y in range(int(min(y0, y1)) - width - 2, int(max(y0, y1)) + width + 3):
        for x in range(int(min(x0, x1)) - width - 2, int(max(x0, x1)) + width + 3):
            dx, dy = x + 0.5 - x0, y + 0.5 - y0
            t = dx * ax + dy * ay
            d = -dx * ay + dy * ax
            end = length - (abs(math.sin(d * 2.7 + length)) * 2.5 if broken else 0)
            if 0 <= t <= end and abs(d) <= width / 2:
                body[(x, y)] = (t, d)
    for (x, y), (t, d) in body.items():
        edge = any((x + a, y + b) not in body for a, b in ((1, 0), (-1, 0), (0, 1), (0, -1)))
        if edge:
            cell.put(x, y, WOOD[0])
        elif d < -width / 2 + 1.2:
            cell.put(x, y, WOOD[5])
        else:
            grain = int(t * 0.7 + d * 2) % 5 == 0
            cell.put(x, y, WOOD[3] if grain else WOOD[4])
    if nails:
        for t in (2.5, length - 4):
            x, y = round(x0 + ax * t), round(y0 + ay * t)
            if (x, y) in body:
                cell.put(x, y, IRON[1])
    return body


def wreck_plank(cell, variant):
    rng = cell.rng
    cx, cy = BASE[0], BASE[1] - 5
    if variant == 0:
        plank(cell, cx - 12, cy + 2, cx + 11, cy - 2, 4)
    elif variant == 1:
        plank(cell, cx - 13, cy - 3, cx + 8, cy + 1, 4)
        plank(cell, cx - 6, cy + 4, cx + 13, cy - 1, 3)
    elif variant == 2:
        plank(cell, cx - 12, cy + 3, cx + 2, cy - 5, 3)
        plank(cell, cx - 2, cy + 3, cx + 13, cy + 1, 4)
        plank(cell, cx + 2, cy - 5, cx + 10, cy - 7, 3, nails=False)
    else:
        for k in range(3):
            plank(cell, cx - 12 + k, cy - 4 + k * 4, cx + 10 + k, cy - 4 + k * 4, 4, nails=k != 1, broken=k != 0)
        for x in range(cx - 10, cx + 12, 9):
            for y in range(cy - 5, cy + 7):
                cell.put(x, y, WOOD[1] if y % 4 else WOOD[2])
    sand_bank(cell, cx + rng.randint(-8, 8), cy + 5, 6, 2, rng.random())
    return (13, 2)


def crate_box(cell, cx, bottom, w, h, depth, broken=False, lid_off=False):
    rng = cell.rng
    left, right = cx - w // 2, cx + w // 2
    top = bottom - h
    for y in range(top, bottom + 1):
        for x in range(left, right + 1):
            frame = x in (left, left + 1, right - 1, right) or y in (top, top + 1, bottom - 1, bottom)
            slat = (y - top) % 4 == 0
            color = WOOD[2] if frame else WOOD[3] if slat else WOOD[4]
            if x in (left, right) or y == bottom:
                color = WOOD[0]
            cell.put(x, y, color)
    for k in range(-1, 2, 2):
        for i in range(w - 4):
            x = left + 2 + i
            y = top + 2 + round(i * (h - 4) / (w - 4)) if k > 0 else bottom - 2 - round(i * (h - 4) / (w - 4))
            if k > 0:
                cell.put(x, y, WOOD[2])
    for y in range(top - depth, top):
        f = (y - (top - depth)) / depth
        for x in range(left + round((1 - f) * 2), right + 1 - round((1 - f) * 2) + 2):
            if lid_off:
                inner = x not in (left + round((1 - f) * 2), right + 1 - round((1 - f) * 2) + 1) and y != top - depth
                cell.put(x, y, HOLE_DARK[1] if inner else WOOD[1])
            else:
                cell.put(x, y, WOOD[6] if (x - left) % 4 else WOOD[5])
        cell.put(left + round((1 - f) * 2) - 1, y, WOOD[0])
        cell.put(right + 2 - round((1 - f) * 2) + 1, y, WOOD[0])
    for x in range(left, right + 3):
        cell.put(x, top - depth - 1, WOOD[0])
    if broken:
        for k in range(5):
            x = right - 3 + rng.randint(-1, 1)
            cell.put(x, top + 3 + k, HOLE_DARK[0])
            cell.put(x - 1, top + 4 + k, HOLE_DARK[1])
        cell.put(right - 2, top + 2, WOOD[6])


def wreck_crate(cell, variant):
    cx, b = BASE[0], BASE[1] - 1
    if variant == 0:
        crate_box(cell, cx, b, 16, 12, 5)
    elif variant == 1:
        crate_box(cell, cx - 1, b, 18, 13, 6, broken=True)
        plank(cell, cx + 6, b - 1, cx + 16, b - 4, 3)
    elif variant == 2:
        crate_box(cell, cx - 5, b, 14, 11, 5)
        crate_box(cell, cx + 7, b + 1, 12, 9, 4, lid_off=True)
    else:
        crate_box(cell, cx, b, 16, 12, 5, lid_off=True)
        sand_bank(cell, cx - 4, b - 1, 11, 3, 1.0)
    return (10, 2)


def barrel_upright(cell, cx, bottom, w, h, lid=True):
    top = bottom - h
    body = set()
    for y in range(top, bottom + 1):
        t = (y - top) / h
        half = w / 2 * (0.86 + 0.14 * math.sin(t * math.pi))
        for x in range(round(cx - half), round(cx + half) + 1):
            body.add((x, y))
    for (x, y) in body:
        nx = (x + 0.5 - cx) / (w / 2)
        if (x - 1, y) not in body or (x + 1, y) not in body or (x, y + 1) not in body:
            color = WOOD[0]
        else:
            color = WOOD[5] if nx < -0.45 else WOOD[4] if nx < 0.1 else WOOD[3] if nx < 0.55 else WOOD[2]
            if round((x - cx) * 1.2) % 3 == 0 and abs(nx) < 0.8:
                color = WOOD[2] if nx > -0.45 else WOOD[4]
        t = (y - top) / h
        if abs(t - 0.2) < 0.06 or abs(t - 0.8) < 0.06:
            color = IRON[2] if nx < -0.3 else IRON[1]
        cell.put(x, y, color)
    rx, ry = w / 2 * 0.86, max(2.0, w * 0.2)
    cap = ell(cx, top, rx, ry)
    for (x, y) in cap:
        edge = any((x + a, y + b) not in cap for a, b in ((1, 0), (-1, 0), (0, -1), (0, 1)))
        if lid:
            cell.put(x, y, WOOD[0] if edge else WOOD[6] if (x - cx) < 0 else WOOD[5])
        else:
            cell.put(x, y, WOOD[0] if edge else HOLE_DARK[1] if (x, y - 1) in cap else WOOD[3])


def barrel_lying(cell, cx, bottom, length, r):
    cy = bottom - r
    left, right = cx - length / 2, cx + length / 2
    cap_rx = max(2.0, r * 0.5)
    body = {}
    for y in range(round(cy - r) - 1, round(cy + r) + 2):
        for x in range(round(left) - 3, round(right) + 3):
            t = (x + 0.5 - left) / length
            half = r * (0.8 + 0.2 * math.sin(max(0.0, min(1.0, t)) * math.pi))
            ny = (y + 0.5 - cy) / half if half else 2
            if abs(ny) > 1:
                continue
            bend = cap_rx * math.sqrt(1 - ny * ny)
            if left - bend * 0.6 <= x + 0.5 <= right:
                body[(x, y)] = (t, ny, bend)
    for (x, y), (t, ny, bend) in body.items():
        if any((x + a, y + b) not in body for a, b in ((0, -1), (0, 1), (-1, 0))):
            color = WOOD[0]
        else:
            color = WOOD[5] if ny < -0.45 else WOOD[4] if ny < 0.1 else WOOD[3] if ny < 0.6 else WOOD[2]
            if round(ny * r * 1.2) % 3 == 0 and abs(ny) < 0.8:
                color = WOOD[2] if ny > -0.45 else WOOD[4]
            for hoop in (0.18, 0.82):
                hx = left + hoop * length - bend * 0.6
                if abs(x + 0.5 - hx) < 1.0:
                    color = IRON[2] if ny < -0.3 else IRON[1]
        cell.put(x, y, color)
    half = r * 0.8
    end = ell(right, cy, cap_rx, half)
    for (x, y) in end:
        edge = any((x + a, y + b) not in end for a, b in ((1, 0), (-1, 0), (0, -1), (0, 1)))
        dx, dy = (x + 0.5 - right) / cap_rx, (y + 0.5 - cy) / half
        ring = math.hypot(dx, dy)
        if edge:
            color = WOOD[0]
        elif ring > 0.7:
            color = IRON[2] if dy < 0 else IRON[1]
        else:
            color = WOOD[5] if dy < -0.2 else WOOD[4] if (y % 2) else WOOD[3]
        cell.put(x, y, color)
    cell.put(round(right), round(cy), WOOD[1])


def barrel(cell, variant):
    cx, b = BASE[0], BASE[1] - 1
    if variant == 0:
        barrel_upright(cell, cx, b, 12, 15)
    elif variant == 1:
        barrel_lying(cell, cx - 1, b, 18, 6)
    elif variant == 2:
        barrel_upright(cell, cx - 5, b, 11, 13, lid=False)
        barrel_lying(cell, cx + 6, b + 1, 13, 5)
    else:
        barrel_upright(cell, cx, b, 12, 15)
        sand_bank(cell, cx + 1, b - 1, 10, 4, 2.0)
    return (8, 2)


def cloth(cell, points, tears=0):
    rng = cell.rng
    xs = [p[0] for p in points]
    ys = [p[1] for p in points]
    body = set()
    for y in range(int(min(ys)) - 1, int(max(ys)) + 2):
        for x in range(int(min(xs)) - 1, int(max(xs)) + 2):
            inside = False
            j = len(points) - 1
            for i in range(len(points)):
                xi, yi = points[i]
                xj, yj = points[j]
                if (yi > y + 0.5) != (yj > y + 0.5) and x + 0.5 < (xj - xi) * (y + 0.5 - yi) / (yj - yi) + xi:
                    inside = not inside
                j = i
            if inside:
                body.add((x, y))
    for _ in range(tears):
        x, y = rng.choice(sorted(body))
        for k in range(rng.randint(2, 4)):
            body.discard((x + k // 2, y + k))
    for (x, y) in body:
        edge = any((x + a, y + b) not in body for a, b in ((1, 0), (-1, 0), (0, 1), (0, -1)))
        fold = math.sin(x * 0.9 + y * 0.35)
        cell.put(x, y, CLOTH[0] if edge else CLOTH[3] if fold > 0.55 else CLOTH[2] if fold > -0.3 else CLOTH[1])
    return body


def pole(cell, x0, y0, x1, y1, width, palette=WOOD, splinter=True):
    body = stroke([(x0, y0), (x1, y1)], width)
    length = math.hypot(x1 - x0, y1 - y0)
    ax, ay = (x1 - x0) / length, (y1 - y0) / length
    for (x, y) in body:
        d = -(x + 0.5 - x0) * ay + (y + 0.5 - y0) * ax
        edge = any((x + a, y + b) not in body for a, b in ((1, 0), (-1, 0), (0, 1), (0, -1)))
        cell.put(x, y, palette[0] if edge else palette[5] if d < -width * 0.2 else palette[4] if d < width * 0.2 else palette[3])
    if splinter:
        for k in range(-width // 2, width // 2 + 1):
            px, py = round(x1 - ay * k), round(y1 + ax * k)
            for j in range(1 + (k * 7) % 3):
                cell.put(px + round(ax * j), py + round(ay * j), palette[6 if j else 5])
    return body


def rope_coil(cell, cx, cy, rx):
    for k in range(3):
        ring = ell(cx, cy - k, rx - k, (rx - k) * 0.5)
        for (x, y) in ring:
            edge = any((x + a, y + b) not in ring for a, b in ((1, 0), (-1, 0), (0, 1), (0, -1)))
            if edge:
                cell.put(x, y, ROPE[0] if y > cy - k else ROPE[2])
    for (x, y) in ell(cx, cy - 2, rx - 3, (rx - 3) * 0.45):
        cell.put(x, y, ROPE[0])


def broken_mast(cell, variant):
    cx, cy = BASE[0], BASE[1] - 4
    if variant == 0:
        pole(cell, cx - 16, cy + 2, cx + 14, cy - 4, 4)
    elif variant == 1:
        cloth(cell, [(cx - 12, cy - 6), (cx + 2, cy - 9), (cx + 8, cy + 1), (cx - 4, cy + 4), (cx - 14, cy + 1)], tears=2)
        pole(cell, cx - 17, cy - 1, cx + 15, cy - 6, 4)
    elif variant == 2:
        pole(cell, cx - 15, cy + 3, cx + 8, cy - 2, 4)
        rope_coil(cell, cx + 10, cy + 3, 6)
    else:
        pole(cell, cx - 14, cy, cx + 12, cy + 2, 3)
        pole(cell, cx - 4, cy - 8, cx + 2, cy + 3, 2, splinter=False)
        cloth(cell, [(cx + 2, cy - 2), (cx + 15, cy - 4), (cx + 14, cy + 4), (cx + 4, cy + 3)], tears=1)
    return (14, 2)


class Hull:
    def __init__(self, length, height):
        self.L = length
        self.H = height

    def gunwale(self, x):
        t = x / self.L
        return -(self.H + 16 * max(0.0, t - 0.35) ** 2.2 * 2.2 + 9 * max(0.0, 0.14 - t) / 0.14)

    def keel(self, x):
        t = x / self.L
        return -24 * max(0.0, (t - 0.7) / 0.3) ** 1.7 - 5 * max(0.0, (0.06 - t) / 0.06)

    def deck(self, x):
        t = x / self.L
        return 10 * max(0.0, 1 - max(0.0, (t - 0.75) / 0.25) ** 1.5)

    def classify(self, x, y):
        if x < 0:
            return None
        g = self.gunwale(min(x, self.L))
        bow = self.L - 0.55 * (y - self.gunwale(self.L))
        if x > bow:
            return None
        if g <= y <= self.keel(min(x, self.L)):
            return "hull"
        if g - self.deck(min(x, self.L)) <= y < g:
            return "deck"
        return None


def draw_hull(cell, hull, to_local, holes, ports, cut=None, ground=None):
    rng = cell.rng
    kinds = {}
    w, h = cell.size
    for y in range(h):
        for x in range(w):
            if ground and y > ground(x):
                continue
            lx, ly = to_local(x + 0.5, y + 0.5)
            if cut and lx < cut(ly):
                continue
            kind = hull.classify(lx, ly)
            if kind:
                kinds[(x, y)] = (kind, lx, ly)
    for (x, y), (kind, lx, ly) in kinds.items():
        if kind == "deck":
            d = hull.gunwale(min(lx, hull.L)) - ly
            color = WOOD[5] if int(d) % 3 else WOOD[4]
            if int(lx) % 23 == 0:
                color = WOOD[3]
        else:
            depth = ly - hull.gunwale(min(lx, hull.L))
            strake = int(depth // 5)
            seam = depth % 5 < 1
            base = 5 - min(3, strake // 2)
            color = WOOD[max(1, base - 2)] if seam else WOOD[base] if strake % 2 else WOOD[base - 1]
            if depth < 2.5:
                color = WOOD[6]
            if not seam and (int(lx) + strake * 11) % 31 == 0:
                color = WOOD[max(1, base - 2)]
            low = hull.keel(min(lx, hull.L)) - ly
            if low < 9:
                color = WET_WOOD[min(3, int(low // 3))]
                if rng.random() < 0.12:
                    color = BARNACLE_DOT[rng.randrange(2)]
                elif low < 5 and rng.random() < 0.3:
                    color = WRECK_ALGAE[rng.randrange(3)]
        cell.put(x, y, color)
    for (x, y), (kind, lx, ly) in kinds.items():
        for hx, hy, rx, ry in holes:
            dx, dy = (lx - hx) / rx, (ly - hy) / ry
            a = math.atan2(dy, dx)
            r = 1.0 + 0.22 * math.sin(a * 7 + hx) + 0.12 * math.sin(a * 13)
            if kind == "hull" and dx * dx + dy * dy < r * r:
                inner = dx * dx + dy * dy < (r * 0.82) ** 2
                rib = int(lx) % 8 < 2
                if inner:
                    cell.put(x, y, WOOD[3] if rib and dy > -0.6 else HOLE_DARK[0] if dy < 0.2 else HOLE_DARK[1])
                else:
                    cell.put(x, y, WOOD[6] if dy < 0 else WOOD[1])
        for px, py, pr in ports:
            d = math.hypot(lx - px, ly - py)
            if kind == "hull" and d < pr:
                cell.put(x, y, BRASS[2] if d > pr - 1.2 and ly < py else BRASS[1] if d > pr - 1.2 else (32, 44, 52) if ly > py - pr * 0.3 else (110, 150, 160))
    for (x, y) in kinds:
        if any((x + a, y + b) not in kinds for a, b in ((1, 0), (-1, 0), (0, 1), (0, -1))):
            cell.put(x, y, WOOD[0])
    for (x, y), (kind, lx, ly) in kinds.items():
        if kind == "hull" and abs(ly - hull.gunwale(min(lx, hull.L))) < 0.8 and (x, y - 1) in kinds:
            cell.put(x, y, WOOD[0])
    return kinds


def beach_contact(cell, kinds, rng, ground):
    bottom = {}
    for (x, y) in kinds:
        bottom[x] = max(bottom.get(x, y), y)
    for x, y in bottom.items():
        cell.put(x, y, WET_WOOD[0])
        if y - 1 >= 0 and (x, y - 1) in kinds and rng.random() < 0.6:
            cell.put(x, y - 1, WET_WOOD[1])
    xs = sorted(bottom)
    for _ in range(max(3, len(xs) // 14)):
        x = rng.choice(xs)
        y = bottom[x]
        w = rng.randint(3, 6)
        for k in range(-w, w + 1):
            h = round((1 - abs(k) / (w + 1)) * 2.2)
            for j in range(h):
                cell.put(x + k, y - j, SAND[3] if j == h - 1 else SAND[2])
            if h:
                cell.put(x + k, y + 1, SAND[1])
    for _ in range(max(4, len(xs) // 9)):
        x = rng.choice(xs)
        y = bottom[x] + rng.randint(0, 3)
        for k in range(rng.randint(2, 4)):
            cell.put(x + (k // 2) * rng.choice([-1, 1]), y - k, WRECK_ALGAE[min(2, k)])
    for _ in range(3):
        x = rng.choice(xs) + rng.randint(-4, 4)
        y = bottom.get(x, ground(x)) + rng.randint(2, 6)
        cell.put(x, y, (236, 214, 196))
        cell.put(x + 1, y, (214, 170, 150))
        cell.put(x, y - 1, (248, 236, 224))
    x = rng.choice(xs[len(xs) // 2:])
    y = bottom[x] + 5
    for dx, dy in ((0, 0), (-1, 0), (1, 0), (0, -1), (-2, 1), (2, 1), (0, 1), (-1, 2), (1, 2)):
        cell.put(x + dx, y + dy, (226, 120, 70) if (dx, dy) != (0, 0) else (244, 170, 110))


def hull_shadow(image, box):
    out = Image.new("RGBA", image.size, (0, 0, 0, 0))
    draw = ImageDraw.Draw(out)
    x0, y0, x1, y1 = box
    draw.ellipse((x0, y0, x1, y1), fill=(40, 30, 20, 46))
    draw.ellipse((x0 + 10, y0 + 3, x1 - 14, y1 - 2), fill=(40, 30, 20, 70))
    out.alpha_composite(image)
    return out


def wreck_hull(seed):
    variant = seed % 2
    rng = random.Random(f"wreck_hull:{variant}")
    if variant == 0:
        cell = BigCell(rng, (184, 112))
        hull = Hull(150, 30)
        ox, oy = 14, 104
        tilt = math.radians(-5)

        def to_local(x, y):
            dx, dy = x - ox, y - oy
            return dx * math.cos(-tilt) - dy * math.sin(-tilt), dx * math.sin(-tilt) + dy * math.cos(-tilt)

        def to_canvas(lx, ly):
            return ox + lx * math.cos(tilt) - ly * math.sin(tilt), oy + lx * math.sin(tilt) + ly * math.cos(tilt)

        cloth(cell, [to_canvas(62, -62), to_canvas(96, -70), to_canvas(98, -44), to_canvas(78, -38), to_canvas(60, -46)], tears=4)
        mx0, my0 = to_canvas(86, -38)
        pole(cell, round(mx0), round(my0), round(mx0) - 26, round(my0) - 44, 4)
        yx0, yy0 = to_canvas(60, -64)
        pole(cell, round(yx0), round(yy0), round(yx0) + 38, round(yy0) - 4, 2, splinter=False)
        ground_a = lambda x: 99 + round(1.5 * math.sin(x * 0.21) + math.sin(x * 0.53))
        kinds = draw_hull(cell, hull, to_local, holes=[(70, -14, 15, 8)], ports=[(22, -24, 3.2), (34, -22, 3.2)], ground=ground_a)
        for k in range(26):
            lx = 104 + k * 1.6
            px, py = to_canvas(lx, -38 - (lx - 104) * 0.05 + 6 * math.sin(k / 26 * math.pi))
            cell.put(round(px), round(py), ROPE[1])
        for x0, y0 in ((16, -44), (40, -46)):
            px, py = to_canvas(x0, y0)
            for k in range(5):
                cell.put(round(px), round(py) - k, WOOD[5] if k else WOOD[1])
        beach_contact(cell, kinds, rng, ground_a)
        shadow_box = (6, 90, 178, 110)
    else:
        cell = BigCell(rng, (170, 128))
        hull = Hull(150, 30)
        ox, oy = 22, 132
        tilt = math.radians(-27)

        def to_local(x, y):
            dx, dy = x - ox, y - oy
            return dx * math.cos(-tilt) - dy * math.sin(-tilt) + 40, dx * math.sin(-tilt) + dy * math.cos(-tilt)

        def plank_end(ly):
            return 62 + [6, 1, 8, 3, 9, 2, 5, 7][int((ly + 40) // 5) % 8]

        ground_b = lambda x: 112 + round(1.5 * math.sin(x * 0.27) + math.sin(x * 0.61))
        kinds = draw_hull(cell, hull, to_local, holes=[(104, -16, 9, 6)], ports=[(88, -26, 3.0)], cut=lambda ly: 52, ground=ground_b)
        inside = {p for p, (kind, lx, ly) in kinds.items() if lx < plank_end(ly)}
        for (x, y) in inside:
            kind, lx, ly = kinds[(x, y)]
            rib = int(lx) % 7 < 2 and kind == "hull"
            depth = hull.keel(lx) - ly
            if rib:
                color = WOOD[4] if int(lx) % 7 == 0 else WOOD[2]
            elif kind == "deck":
                color = WOOD[2] if int(hull.gunwale(lx) - ly) % 3 else WOOD[1]
            else:
                color = HOLE_DARK[1] if depth < 12 else HOLE_DARK[0]
            cell.put(x, y, color)
        for (x, y), (kind, lx, ly) in kinds.items():
            if (x, y) not in inside and lx < plank_end(ly) + 1.5:
                cell.put(x, y, WOOD[6])
        for (x, y) in inside:
            if any((x + a, y + b) not in kinds for a, b in ((1, 0), (-1, 0), (0, -1))):
                cell.put(x, y, WOOD[0])
        c, s_ = math.cos(tilt), math.sin(tilt)
        bx, by = ox + (152 - 40) * c - (-46) * s_, oy + (152 - 40) * s_ + (-46) * c
        pole(cell, round(bx) - 2, round(by) + 4, round(bx) + 16, round(by) - 4, 3)
        beach_contact(cell, kinds, rng, ground_b)
        shadow_box = (22, 102, 166, 124)
    return hull_shadow(cell.image(), shadow_box)


sys.path.insert(0, os.path.join(HERE_ZONES, "..", "props"))
import make_giant_rocks as giant  # noqa: E402

SEA_STONE = [(22, 28, 36), (42, 50, 60), (60, 70, 80), (80, 90, 100), (102, 112, 120), (126, 136, 142), (152, 160, 164), (182, 188, 188)]
DEEP_WATER = (30, 84, 150)
GUANO = [(214, 214, 204), (240, 240, 232)]


def sea_finish(r, guano=6):
    inside = r.inside()
    tops = [p for p in inside if r.top_of[p] < 0.12]
    for _ in range(guano):
        if not tops:
            break
        x, y = r.rng.choice(tops)
        for dx, dy in ((0, 0), (1, 0), (0, 1), (-1, 1), (1, 1), (0, 2)):
            if (x + dx, y + dy) in r.owner and r.pixels[(x + dx, y + dy)] not in (r.palette[0],) and r.rng.random() < 0.8:
                r.pixels[(x + dx, y + dy)] = GUANO[r.rng.randrange(2)]
    foot = r._foot()
    for (x, y) in inside:
        low = foot[x] - y
        if 8 <= low < 15:
            roll = r.rng.random()
            if roll < 0.35:
                r.pixels[(x, y)] = WRECK_ALGAE[r.rng.randrange(3)]
            elif roll < 0.5:
                r.pixels[(x, y)] = BARNACLE_DOT[r.rng.randrange(2)]


def submerge(img, depth=10):
    data = img.load()
    w, h = img.size
    foot = max(y for y in range(h) for x in range(w) if data[x, y][3] == 255)
    rng = random.Random(w * 31 + h)
    phase = rng.uniform(0, 6)

    def waterline(x):
        return foot - depth + round(1.4 * math.sin(x * 0.23 + phase) + 0.8 * math.sin(x * 0.61 + phase * 2))

    for y in range(h):
        for x in range(w):
            r, g, b, a = data[x, y]
            if a == 0:
                continue
            if a < 255:
                data[x, y] = (0, 0, 0, 0)
                continue
            line = waterline(x)
            if y > line:
                t = min(1.0, (y - line) / depth)
                mix = 0.4 + 0.45 * t
                data[x, y] = (round(r * (1 - mix) + DEEP_WATER[0] * mix), round(g * (1 - mix) + DEEP_WATER[1] * mix), round(b * (1 - mix) + DEEP_WATER[2] * mix), round(255 - 110 * t))
    edge = [x for x in range(w) if any(0 <= y < h and data[x, y][3] >= 140 for y in range(waterline(x) - 1, waterline(x) + 3))]
    for x in edge:
        line = waterline(x)
        if rng.random() < 0.7:
            data[x, line + 1] = (238, 250, 255, 235)
        if rng.random() < 0.35 and line + 2 < h:
            data[x, line + 2] = (214, 240, 252, 160)
        if rng.random() < 0.2:
            data[x, line] = (238, 250, 255, 220)
    if edge:
        left, right = min(edge), max(edge)
        for side, x0 in ((-1, left), (1, right)):
            for k in range(rng.randint(3, 6)):
                x = x0 + side * (k + 1)
                if 0 <= x < w and rng.random() < 0.7:
                    data[x, waterline(x0) + 1 + k // 3] = (226, 244, 252, 190)
        cx, rx = (left + right) / 2, (right - left) / 2 + 6
        for k in range(120):
            a = math.pi * k / 120
            x, y = round(cx + rx * math.cos(a)), round(foot - depth + 3 + 4 * math.sin(a))
            if 0 <= x < w and 0 <= y < h and data[x, y][3] < 120 and rng.random() < 0.45:
                data[x, y] = (214, 240, 252, 130)
    return img


def sea_column(seed, with_block=False):
    r = giant.Rock((110, 150), SEA_STONE, f"sea_column:{seed}")
    lean = r.rng.randint(-4, 4)
    r.chunk([(34, 140), (32, 84), (36, 40), (44 + lean, 16), (56 + lean, 12), (66, 30), (70, 86), (72, 140)], depth=0.3, stretch=(1.0, 0.12))
    r.chunk([(70, 142), (72, 106), (80, 92), (90, 98), (94, 142)], depth=0.4, stretch=(1.0, 0.25))
    r.chunk([(20, 144), (22, 128), (34, 120), (44, 128), (42, 144)], depth=0.5)
    r.render()
    sea_finish(r, 7)
    img, block = r.image()
    return (submerge(img), [block]) if with_block else submerge(img)


def sea_arch(seed, with_block=False):
    r = giant.Rock((150, 116), SEA_STONE, f"sea_arch:{seed}")
    outer = [(75 + 52 * math.cos(a), 74 - 54 * math.sin(a)) for a in [math.pi * k / 16 for k in range(16, -1, -1)]]
    inner = [(75 + 30 * math.cos(a), 80 - 34 * math.sin(a)) for a in [math.pi * k / 16 for k in range(17)]]
    r.chunk(outer + inner, depth=0.45, stretch=(0.5, 1.0), facets=9)
    r.chunk([(18, 110), (20, 66), (32, 54), (46, 60), (48, 110)], depth=0.4, stretch=(1.0, 0.25))
    r.chunk([(102, 110), (102, 62), (116, 52), (130, 64), (132, 110)], depth=0.4, stretch=(1.0, 0.25))
    r.chunk([(46, 114), (50, 104), (60, 102), (66, 110), (64, 114)], depth=0.6)
    r.render()
    sea_finish(r, 6)
    img, blocks = r.image(bases=[(18, 48), (102, 132)])
    return (submerge(img), blocks) if with_block else submerge(img)


def sea_boulders(seed, with_block=False):
    r = giant.Rock((150, 100), SEA_STONE, f"sea_boulders:{seed}")
    rng = r.rng
    for cx, cy, rx, ry in ((48, 70, 26, 26), (92, 64, 30, 32), (122, 82, 18, 16), (66, 90, 18, 12), (24, 88, 14, 10)):
        pts = [(cx + rx * math.cos(a) * rng.uniform(0.9, 1.05), cy - ry * math.sin(a) * rng.uniform(0.9, 1.05)) for a in [math.pi * 2 * k / 12 for k in range(12)]]
        r.chunk([(x, min(y, 96)) for x, y in pts], depth=0.55, stretch=(1.0, 0.6))
    r.render()
    sea_finish(r, 5)
    img, block = r.image()
    return (submerge(img), [block]) if with_block else submerge(img)


def dirt_mound(cell, variant):
    rng = cell.rng
    count = [1, 1, 2, 3][variant]
    for k in range(count):
        rx = rng.uniform(7.0, 9.0) if k == 0 else rng.uniform(4.0, 5.5)
        dx = 0 if k == 0 else (-1 if k == 1 else 1) * rng.randint(8, 11)
        dirt_dome(cell, BASE[0] + dx, BASE[1] - 1 - k % 2, rx, rx * 0.85, clods=3)
    for _ in range(rng.randint(3, 5)):
        x = BASE[0] + rng.randint(-12, 12)
        y = BASE[1] - rng.randint(-1, 1)
        if (x, y) not in cell.pixels:
            cell.put(x, y, DIRT[2])
    return (8, 2)


## As prévias (more-zones/02): os tipos ainda em aprovação e as receitas propostas.

NEW_RADIUS = {
    "red_fruit_tree": 15.0, "yellow_fruit_tree": 15.0, "pink_blossom_tree": 15.0, "fallen_fruit": 6.0,
    "cattail": 7.0, "reeds": 7.0, "mud_puddle": 13.0,
    "moss_carpet": 12.0, "mossy_boulder": 14.0, "heather": 10.0, "burrow": 10.0, "burrow_mound": 12.0, "crystal": 11.0, "ground_crack": 16.0, "rock_nest": 13.0, "fallen_feathers": 9.0, "ribcage": 16.0, "bones": 9.0, "snow_birch": 9.0, "coral": 11.0, "deep_coral": 13.0, "lily_pad": 10.0, "wreck_plank": 11.0, "wreck_crate": 9.0, "barrel": 8.0, "broken_mast": 13.0, "dirt_mound": 8.0,
}
ROUNDS = [
    {
        "name": "Planície",
        "kinds": [red_fruit_tree, yellow_fruit_tree, pink_blossom_tree, fallen_fruit, cattail, reeds, mud_puddle],
        "zones": [
            ("temperate_orchard", "temperate", "Pomar silvestre", [
                ["red_fruit_tree", 0.45, 1, 1], ["yellow_fruit_tree", 0.3, 1, 1], ["pink_blossom_tree", 0.2, 1, 1],
                ["tree", 0.15, 1, 1], ["fallen_fruit", 0.5, 1, 2], ["flowers", 0.3, 1, 2], ["tuft", 0.6, 2, 4],
            ]),
            ("temperate_marsh", "temperate", "Brejo", [
                ["mud_puddle", 0.35, 1, 1], ["cattail", 0.7, 1, 3], ["reeds", 0.6, 1, 2],
                ["tall_grass", 0.4, 1, 2], ["tuft", 0.4, 1, 3],
            ]),
        ],
    },
    {
        "name": "Boreal e Colina",
        "kinds": [moss_carpet, mossy_boulder, heather, burrow, burrow_mound, dirt_mound],
        "zones": [
            ("boreal_moss", "boreal", "Musgal", [
                ["mossy_boulder", 0.55, 1, 1], ["pine", 0.35, 1, 1], ["moss_carpet", 0.8, 1, 3],
                ["mossy_rock", 0.3, 1, 1], ["fern", 0.5, 1, 2], ["mushrooms", 0.15, 1, 1],
            ]),
            ("hill_heather", "hill", "Urzal", [
                ["heather", 0.9, 2, 4], ["rock", 0.15, 1, 1], ["dry_tuft", 0.5, 1, 3], ["pebbles", 0.2, 1, 1],
            ]),
            ("hill_burrows", "hill", "Tocas", {(0, 0): big_burrow, (1, 1): big_burrow_mound}, [
                ["burrow_mound", 0.35, 1, 1], ["burrow", 0.6, 1, 2], ["dirt_mound", 0.4, 1, 2], ["dry_tuft", 0.6, 1, 3],
                ["pebbles", 0.3, 1, 2], ["dry_shrub", 0.2, 1, 1],
            ]),
        ],
    },
    {
        "name": "Pedra e Montanha",
        "kinds": [crystal, ground_crack, rock_nest, fallen_feathers],
        "zones": [
            ("stone_crystals", "stone", "Cristais", [
                ["crystal", 0.65, 1, 2], ["boulder", 0.3, 1, 1], ["rock_pile", 0.25, 1, 1], ["spire", 0.15, 1, 1],
                ["slab", 0.15, 1, 1],
            ]),
            ("stone_cracks", "stone", "Fendas", [
                ["ground_crack", 0.8, 1, 2], ["rock_pile", 0.35, 1, 1], ["slab", 0.3, 1, 1], ["boulder", 0.2, 1, 1],
                ["moss", 0.2, 1, 1],
            ]),
            ("mountain_nests", "mountain", "Ninhal", [
                ["rock_nest", 0.7, 1, 1], ["fallen_feathers", 0.75, 1, 3], ["brown_rock", 0.45, 1, 2], ["dry_branch", 0.35, 1, 1],
                ["slab", 0.2, 1, 1], ["moss", 0.15, 1, 1],
            ]),
        ],
    },
    {
        "name": "Deserto e Neve",
        "kinds": [ribcage, bones, snow_birch],
        "zones": [
            ("desert_bones", "desert", "Ossada", [
                ["ribcage", 0.4, 1, 1], ["bones", 0.7, 1, 2], ["sand_rock", 0.2, 1, 1], ["dry_tuft", 0.4, 1, 2],
                ["bleached_branch", 0.25, 1, 1], ["pebbles", 0.2, 1, 1],
            ]),
            ("snow_birches", "snow", "Bétulas nevadas", [
                ["snow_birch", 0.9, 2, 4], ["snow_bush", 0.2, 1, 1], ["snow_tuft", 0.4, 1, 2], ["frozen_branch", 0.15, 1, 1],
                ["snow_rock", 0.1, 1, 1],
            ]),
        ],
    },
    {
        "name": "Água",
        "kinds": [coral, deep_coral, lily_pad],
        "zones": [
            ("wshallow_reef", "wshallow", "Recife", [
                ["coral", 1.0, 1, 3], ["algae_patch", 0.2, 1, 1], ["seagrass", 0.15, 1, 1], ["sea_rock", 0.06, 1, 1],
            ]),
            ("wdeep_reef", "wdeep", "Recife fundo", [
                ["deep_coral", 0.7, 1, 1], ["kelp", 0.1, 1, 1],
            ]),
            ("wshallow_lilies", "wshallow_lake", "Nenúfares", [
                ["lily_pad", 0.8, 1, 2], ["seagrass", 0.2, 1, 1],
            ]),
        ],
    },
    {
        "name": "Naufrágio",
        "kinds": [wreck_plank, wreck_crate, barrel, broken_mast],
        "zones": [
            ("beach_wreck", "beach", "Naufrágio", {(0, 1): wreck_hull}, [
                ["wreck_plank", 0.7, 1, 2], ["wreck_crate", 0.35, 1, 1], ["barrel", 0.35, 1, 1], ["broken_mast", 0.2, 1, 1],
                ["driftwood", 0.25, 1, 1], ["shells", 0.4, 1, 2], ["dune_grass", 0.2, 1, 1],
            ]),
        ],
    },
    {
        "name": "Pedras do mar",
        "kinds": [],
        "big": [("coluna alta", sea_column, [0, 1]), ("arco", sea_arch, [0]), ("grupo de pedras", sea_boulders, [0])],
        "zones": [
            ("wdeep_rocks", "wdeep", "Rochedo da Água profunda", {(0, 0): sea_column, (1, 1): sea_arch, (0, 2): sea_boulders}, [
                ["sea_stack", 0.25, 1, 1], ["sea_rock", 0.25, 1, 1], ["kelp", 0.05, 1, 1],
            ]),
        ],
    },
]
HEX_CORNERS = [(32, 0), (64, 16), (64, 42), (32, 58), (0, 42), (0, 16)]
STEP = (64, 42)
SIDE = 26
SURFACE_CENTER = (32, 29)
SCENE_HEXES = [(0, 0), (1, 0), (-1, 1), (0, 1), (1, 1), (0, 2), (1, 2)]
COMMON_HEX = (3, 1)
LOW_KINDS = {"wreck_plank", "coral", "deep_coral", "lily_pad", "mud_puddle", "moss_carpet", "dirt_mound", "burrow", "ground_crack", "fallen_feathers", "bones"}


def game_tables():
    text = open(path("..", "..", "ui", "components", "hex_decorations.gd"), encoding="utf-8").read()

    def table(name):
        block = text[text.index(f"const {name}"):]
        block = block[block.index("{"):block.index("\n}") + 2]
        return json.loads(re.sub(r",\s*}", "}", re.sub(r"\s*#[^\n]*", "", block)))

    return table("KIND_ROWS"), table("KIND_RADIUS"), table("RECIPES")


def kind_cells(kind):
    cells = []
    for variant in range(4):
        cell = getattr(kind, "cell_class", Cell)(random.Random(f"{getattr(kind, 'seed', kind.__name__)}:{variant}"))
        cells.append(render(cell, kind(cell, variant)))
    return cells


SURFACE_OF = {"wshallow_lake": "wshallow"}


def surface(biome):
    return Image.open(path("surfaces", f"{SURFACE_OF.get(biome, biome)}.png")).convert("RGBA")


def big_sheet(entry, out):
    tamer = Image.open(path("..", "tamer", "bodies", "male", "idle.png")).convert("RGBA").crop((0, 0, 48, 48))
    ground = surface(entry["zones"][0][1])
    pieces = [(name, fn(seed)) for name, fn, seeds in entry["big"] for seed in seeds]
    width = sum(image.width + 56 for _, image in pieces) + 8
    height = max(image.height for _, image in pieces) + 30
    sheet = Image.new("RGBA", (width, height), (40, 40, 40, 255))
    x = 4
    for name, image in pieces:
        back = ground.crop((x % 300, 0, x % 300 + image.width + 52, height - 16))
        back.alpha_composite(image, (0, back.height - image.height - 2))
        back.alpha_composite(tamer, (back.width - 50, back.height - 50))
        sheet.paste(back, (x, 0))
        ImageDraw.Draw(sheet).text((x + 2, height - 14), name, fill=(255, 255, 255))
        x += back.width + 4
    sheet.resize((sheet.width * 3, sheet.height * 3), Image.NEAREST).save(out)


def round_sheet(entry, out):
    scale = 4
    biome_of = {}
    for zone in reversed(entry["zones"]):
        biome, recipe = zone[1], zone[-1]
        for item in recipe:
            biome_of[item[0]] = biome
    width = (CELL[0] * 4 + 3 * 4) * scale
    rows = []
    for kind in entry["kinds"]:
        ground = surface(biome_of.get(kind.__name__, entry["zones"][0][1]))
        row = Image.new("RGBA", (width, (CELL[1] + 4) * scale + 30), (40, 40, 40, 255))
        for variant, image in enumerate(kind_cells(kind)):
            back = ground.crop((variant * 61 % 400, 37 * variant % 400, variant * 61 % 400 + CELL[0], 37 * variant % 400 + CELL[1]))
            back.alpha_composite(image)
            row.paste(back.resize((CELL[0] * scale, CELL[1] * scale), Image.NEAREST), (variant * (CELL[0] + 4) * scale, 0))
        ImageDraw.Draw(row).text((8, (CELL[1] + 4) * scale + 6), kind.__name__, fill=(255, 255, 255))
        rows.append(row)
    sheet = Image.new("RGBA", (width, sum(row.height for row in rows)), (40, 40, 40, 255))
    y = 0
    for row in rows:
        sheet.paste(row, (0, y))
        y += row.height
    sheet.save(out)


def is_free(spot, radius, taken):
    x, y = spot
    if abs(x) / 2 + abs(y) > 22 or (x * x + y * y) ** 0.5 < radius:
        return False
    return all(((x - ox) ** 2 + (y - oy) ** 2) ** 0.5 >= max(radius, other) for (ox, oy), other in taken)


def scatter(recipe, radius, rng):
    placed = []
    for kind, chance, low, high in recipe:
        if rng.random() >= chance:
            continue
        for _ in range(rng.randint(low, high)):
            for _ in range(8):
                spot = (rng.randint(-24, 24), rng.randint(-20, 20))
                if is_free(spot, radius[kind], [(p[1], radius[p[0]]) for p in placed]):
                    placed.append((kind, spot, rng.randrange(4), rng.random() < 0.5))
                    break
    return placed


def zone_scene(entry, zone, out):
    slug, biome, name, *rest = zone
    props, recipe = (rest[0], rest[1]) if len(rest) == 2 else ({}, rest[0])
    rows, radius, recipes = game_tables()
    radius = {**radius, **NEW_RADIUS}
    sheet = Image.open(path("decorations", "decorations.png")).convert("RGBA")
    new_cells = {kind.__name__: kind_cells(kind) for kind in entry["kinds"]}

    def art(kind, variant):
        if kind in new_cells:
            return new_cells[kind][variant]
        row = rows[kind]
        return sheet.crop((variant * CELL[0], row * CELL[1], (variant + 1) * CELL[0], (row + 1) * CELL[1]))

    ground = surface(biome)
    side = Image.open(path("surfaces", "side.png")).convert("RGBA")
    hexes = [(q, r, recipe) for q, r in SCENE_HEXES] + [(COMMON_HEX[0], COMMON_HEX[1], recipes[biome])]
    tallest = max([props[p](p[0] + p[1]).height for p in props] or [0])
    margin = (84, 60 + max(0, tallest - 80))
    size = (5 * STEP[0] + margin[0] + 20, 3 * STEP[1] + 58 + SIDE + margin[1] + 12)
    scene = Image.new("RGBA", size, (52, 52, 52, 255))
    mask_top = Image.new("L", (64, 58), 0)
    ImageDraw.Draw(mask_top).polygon(HEX_CORNERS, fill=255)
    mask_side = Image.new("L", (64, 58 + SIDE), 0)
    ImageDraw.Draw(mask_side).polygon([(0, 42), (32, 58), (64, 42), (64, 42 + SIDE), (32, 58 + SIDE), (0, 42 + SIDE)], fill=255)
    for r in range(3):
        row_hexes = [h for h in hexes if h[1] == r]
        for q, _, hex_recipe in row_hexes:
            ox = margin[0] + q * STEP[0] + (r % 2) * (STEP[0] // 2)
            oy = margin[1] + r * STEP[1]
            wall = Image.new("RGBA", (64, 58 + SIDE), (0, 0, 0, 0))
            wall.paste(side.crop((ox % 448, 0, ox % 448 + 64, 64)).resize((64, 58 + SIDE)), (0, 0))
            scene.paste(wall, (ox, oy), mask_side)
            top = ground.crop((ox % 448, oy % 454, ox % 448 + 64, oy % 454 + 58))
            scene.paste(top, (ox, oy), mask_top)
        for q, _, hex_recipe in row_hexes:
            ox = margin[0] + q * STEP[0] + (r % 2) * (STEP[0] // 2)
            oy = margin[1] + r * STEP[1]
            if (q, r) in props and hex_recipe is recipe:
                image = props[(q, r)](q + r)
                scene.alpha_composite(image, (ox + SURFACE_CENTER[0] - image.width // 2, oy + SURFACE_CENTER[1] + 22 - image.height))
                continue
            rng = random.Random(f"{slug}:{q}:{r}")
            placed = scatter(hex_recipe, radius, rng)
            placed.sort(key=lambda p: (p[0] not in LOW_KINDS, p[1][1]))
            for kind, (dx, dy), variant, flipped in placed:
                image = art(kind, variant)
                if flipped:
                    image = image.transpose(Image.FLIP_LEFT_RIGHT)
                scene.alpha_composite(image, (ox + SURFACE_CENTER[0] + dx - BASE[0], oy + SURFACE_CENTER[1] + dy - BASE[1]))
    draw = ImageDraw.Draw(scene)
    draw.text((12, 8), f"{name} ({slug})", fill=(255, 255, 255))
    draw.text((margin[0] + COMMON_HEX[0] * STEP[0] + STEP[0] // 2, 8), "Comum", fill=(200, 200, 200))
    scene.resize((scene.width * 3, scene.height * 3), Image.NEAREST).save(out)


def preview(folder, only=None):
    os.makedirs(folder, exist_ok=True)
    for number, entry in enumerate(ROUNDS, start=1):
        if only and number != only:
            continue
        if entry["kinds"]:
            round_sheet(entry, os.path.join(folder, f"rodada{number}_tipos.png"))
        if entry.get("big"):
            big_sheet(entry, os.path.join(folder, f"rodada{number}_pecas.png"))
        for zone in entry["zones"]:
            zone_scene(entry, zone, os.path.join(folder, f"rodada{number}_{zone[0]}.png"))


# o nome da prévia aprovada, para a semente e o desenho não mudarem com o nome novo
for kind, old in ((red_fruit_tree, "fruit_tree"), (pink_blossom_tree, "blossom_tree"), (rock_nest, "nest"), (fallen_feathers, "feathers"), (wreck_crate, "crate")):
    kind.seed = old

KINDS = [
    giant_mushroom, red_fruit_tree, yellow_fruit_tree, pink_blossom_tree, fallen_fruit, cattail, reeds, mud_puddle,
    moss_carpet, mossy_boulder, heather, burrow, burrow_mound, dirt_mound, crystal, ground_crack, rock_nest, fallen_feathers,
    ribcage, bones, snow_birch, coral, deep_coral, lily_pad, wreck_plank, wreck_crate, barrel, broken_mast,
]


PROPS = [
    ("wreck_hull", [lambda: wreck_hull(0), lambda: wreck_hull(1)]),
    ("big_burrow", [lambda: big_burrow(0)]),
    ("big_burrow_mound", [lambda: big_burrow_mound(2)]),
    ("sea_column", [lambda: sea_column(0, True), lambda: sea_column(1, True)]),
    ("sea_arch", [lambda: sea_arch(0, True)]),
    ("sea_boulders", [lambda: sea_boulders(0, True)]),
]


def write_props():
    for slug, variants in PROPS:
        folder = os.path.join(HERE_ZONES, "..", "props", slug)
        os.makedirs(folder, exist_ok=True)
        for number, draw in enumerate(variants, start=1):
            art = draw()
            if isinstance(art, tuple):
                art, blocks = art
                print(slug, number, art.size, blocks)
            art.save(os.path.join(folder, f"{number}.png"))


def main():
    write_props()
    file = path("decorations", "decorations.png")
    sheet = Image.open(file).convert("RGBA")
    needed = (FIRST_ROW + len(KINDS)) * CELL[1]
    grown = Image.new("RGBA", (sheet.width, max(needed, sheet.height)), (0, 0, 0, 0))
    grown.paste(sheet.crop((0, 0, sheet.width, FIRST_ROW * CELL[1])), (0, 0))
    for row, kind in enumerate(KINDS):
        for variant in range(4):
            cell = getattr(kind, "cell_class", Cell)(random.Random(f"{getattr(kind, 'seed', kind.__name__)}:{variant}"))
            shadow = kind(cell, variant)
            grown.paste(render(cell, shadow), (variant * CELL[0], (FIRST_ROW + row) * CELL[1]))
    grown.save(file)


if __name__ == "__main__":
    if len(sys.argv) > 2 and sys.argv[1] == "--preview":
        preview(sys.argv[2], int(sys.argv[3]) if len(sys.argv) > 3 else None)
    else:
        main()
    print("ok")
