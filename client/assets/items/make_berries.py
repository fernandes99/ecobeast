"""Os ícones das Frutas, de 32x32, no padrão do item-icons (.specs/berries/02-berry-screen.md).

python make_berries.py

Desenha a Amora Silvestre (wild_berry.png) e a Pitanga Doce (sweet_berry.png) pixel a pixel:
o corpo com luz de cima à esquerda, as folhas e o contorno #1E1428.
"""

import math
from pathlib import Path

from PIL import Image

CANVAS = 32
OUTLINE = (0x1E, 0x14, 0x28, 255)
LIGHT = (-0.55, -0.65, 0.52)

BLACKBERRY = [(0x24, 0x10, 0x34), (0x3C, 0x18, 0x52), (0x58, 0x24, 0x72), (0x7A, 0x3A, 0x96), (0xB0, 0x78, 0xD0)]
PITANGA = [(0x8E, 0x14, 0x22), (0xC2, 0x24, 0x2C), (0xE8, 0x46, 0x34), (0xF7, 0x78, 0x4A), (0xFF, 0xC4, 0x9A)]
LEAF = [(0x24, 0x5C, 0x2E), (0x3A, 0x88, 0x3A), (0x62, 0xB3, 0x4A), (0x9A, 0xD8, 0x62)]


def shade(ramp: list, nx: float, ny: float) -> tuple:
    nz = math.sqrt(max(0.0, 1.0 - nx * nx - ny * ny))
    lit = nx * LIGHT[0] + ny * LIGHT[1] + nz * LIGHT[2]
    index = min(len(ramp) - 2, max(0, int((lit + 0.35) * (len(ramp) - 1))))
    return ramp[index] + (255,)


def ball(px, cx: float, cy: float, rx: float, ry: float, ramp: list, shine: bool) -> None:
    for y in range(CANVAS):
        for x in range(CANVAS):
            dx = (x + 0.5 - cx) / rx
            dy = (y + 0.5 - cy) / ry
            if dx * dx + dy * dy <= 1.0:
                px[x, y] = shade(ramp, dx * 0.9, dy * 0.9)
    if shine:
        hx, hy = int(cx - rx * 0.45), int(cy - ry * 0.45)
        px[hx, hy] = ramp[-1] + (255,)


def leaf(px, points: list, ramp: list) -> None:
    xs = [p[0] for p in points]
    ys = [p[1] for p in points]
    for y in range(int(min(ys)), int(max(ys)) + 1):
        for x in range(int(min(xs)), int(max(xs)) + 1):
            if inside(points, x + 0.5, y + 0.5):
                top = (y - min(ys)) / max(1.0, max(ys) - min(ys))
                px[x, y] = ramp[2 if top < 0.45 else 1] + (255,)


def inside(points: list, x: float, y: float) -> bool:
    hit = False
    j = len(points) - 1
    for i, (xi, yi) in enumerate(points):
        xj, yj = points[j]
        if (yi > y) != (yj > y) and x < (xj - xi) * (y - yi) / (yj - yi) + xi:
            hit = not hit
        j = i
    return hit


def outline(image: Image.Image) -> Image.Image:
    px = image.load()
    out = image.copy()
    opx = out.load()
    for y in range(CANVAS):
        for x in range(CANVAS):
            if px[x, y][3]:
                continue
            for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                nx, ny = x + dx, y + dy
                if 0 <= nx < CANVAS and 0 <= ny < CANVAS and px[nx, ny][3]:
                    opx[x, y] = OUTLINE
                    break
    return out


def wild_berry() -> Image.Image:
    image = Image.new("RGBA", (CANVAS, CANVAS))
    px = image.load()
    bx, by, brx, bry = 16.0, 19.0, 8.0, 9.5
    radius = 1.9
    centers = []
    for row in range(7):
        cy = 11.0 + row * 3.3
        shift = 0.0 if row % 2 == 0 else 1.8
        for col in range(-3, 4):
            cx = bx + col * 3.6 + shift
            if ((cx - bx) / brx) ** 2 + ((cy - by) / bry) ** 2 <= 0.9:
                centers.append((cx, cy))
    for y in range(CANVAS):
        for x in range(CANVAS):
            dx = (x + 0.5 - bx) / brx
            dy = (y + 0.5 - by) / bry
            if dx * dx + dy * dy > 1.0:
                continue
            cx, cy = min(centers, key=lambda c: (x + 0.5 - c[0]) ** 2 + (y + 0.5 - c[1]) ** 2)
            lx = (x + 0.5 - cx) / radius
            ly = (y + 0.5 - cy) / radius
            if lx * lx + ly * ly > 1.05:
                px[x, y] = BLACKBERRY[0] + (255,)
                continue
            px[x, y] = shade(BLACKBERRY, 0.65 * lx + 0.35 * dx, 0.65 * ly + 0.35 * dy)
    for cx, cy in centers:
        if (cx - bx) + (cy - by) < 2.0:
            spot = (int(cx - 0.5), int(cy - 0.5))
            if px[spot][3]:
                px[spot] = BLACKBERRY[-1 if (cx - bx) + (cy - by) < -4.0 else -2] + (255,)
    leaf(px, [(16.0, 10.5), (7.5, 7.5), (11.0, 11.5)], LEAF)
    leaf(px, [(16.0, 10.5), (24.5, 7.0), (21.0, 11.5)], LEAF)
    leaf(px, [(14.5, 10.5), (16.0, 6.0), (18.0, 10.5)], LEAF)
    for x, y in ((12, 9), (20, 9)):
        px[x, y] = LEAF[3] + (255,)
    for y in range(3, 7):
        px[16, y] = LEAF[0] + (255,)
    px[17, 3] = LEAF[0] + (255,)
    return outline(image)


def sweet_berry() -> Image.Image:
    image = Image.new("RGBA", (CANVAS, CANVAS))
    px = image.load()
    cx, cy, rx, ry = 16.0, 18.5, 11.0, 8.5
    ribs = [math.radians(a) for a in (-62, -22, 22, 62)]
    for y in range(CANVAS):
        for x in range(CANVAS):
            dx = (x + 0.5 - cx) / rx
            dy = (y + 0.5 - cy) / ry
            if dx * dx + dy * dy > 1.0:
                continue
            px[x, y] = shade(PITANGA, dx * 0.9, dy * 0.9)
    for y in range(CANVAS):
        dy = (y + 0.5 - cy) / ry
        if abs(dy) >= 0.82:
            continue
        half = rx * math.sqrt(1.0 - dy * dy)
        for rib in ribs:
            x = int(cx + half * math.sin(rib))
            color = px[x, y][:3]
            index = max(0, PITANGA.index(color) - 2) if color in PITANGA else 0
            px[x, y] = PITANGA[index] + (255,)
    for x, y in ((9, 15), (9, 16), (10, 14), (11, 13)):
        px[x, y] = PITANGA[-1] + (255,)
    star = set()
    for y in range(4, 16):
        for x in range(6, 27):
            sx = (x + 0.5 - cx) / 7.5
            sy = (y + 0.5 - 10.5) / 3.6
            angle = math.atan2(sy, sx) + math.pi / 2.0
            limit = 0.3 + 0.7 * ((1.0 + math.cos(5.0 * angle)) / 2.0) ** 2
            if math.hypot(sx, sy) < limit:
                star.add((x, y))
                px[x, y] = LEAF[2 if sy < 0.0 else 1] + (255,)
    for x, y in list(star):
        for nx, ny in ((x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)):
            if (nx, ny) not in star and px[nx, ny][3]:
                px[nx, ny] = LEAF[0] + (255,)
    for y in range(5, 10):
        px[16, y] = LEAF[0] + (255,)
    px[17, 5] = LEAF[0] + (255,)
    return outline(image)


def centered(image: Image.Image) -> Image.Image:
    obj = image.crop(image.getbbox())
    canvas = Image.new("RGBA", (CANVAS, CANVAS))
    canvas.alpha_composite(obj, ((CANVAS - obj.width) // 2, (CANVAS - obj.height) // 2))
    return canvas


def main() -> None:
    here = Path(__file__).parent
    centered(wild_berry()).save(here / "wild_berry.png")
    centered(sweet_berry()).save(here / "sweet_berry.png")


if __name__ == "__main__":
    main()
