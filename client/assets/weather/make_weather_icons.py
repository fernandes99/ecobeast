"""Gera os 9 ícones do tempo (.specs/weather/02-sky-layers.md).

Uso: python -I make_weather_icons.py   (precisa do Pillow; grava ao lado deste arquivo)

16×16, com o contorno escuro do tema, no acabamento dos ícones das partes do dia
(assets/ui/day_phases/make_day_phase_icons.py): clear, cloudy, sunny, rain, storm, snow,
fog, gale e sandstorm.
"""

import math
import os

from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))
SIZE = 16
OUTLINE = (10, 26, 43, 255)
SUN = [(242, 179, 61, 255), (255, 214, 102, 255), (255, 240, 180, 255)]
SKY = [(13, 120, 210, 255), (60, 170, 240, 255), (150, 215, 255, 255)]
CLOUD = [(170, 186, 206, 255), (222, 232, 244, 255), (255, 255, 255, 255)]
GRAY = [(96, 108, 128, 255), (140, 152, 172, 255), (182, 192, 208, 255)]
DARK = [(58, 64, 84, 255), (86, 94, 118, 255), (120, 128, 152, 255)]
DROP = (90, 170, 255, 255)
BOLT = (255, 214, 72, 255)
FLAKE = (235, 248, 255, 255)
MIST = [(150, 162, 180, 255), (196, 206, 220, 255)]
WIND = [(92, 190, 170, 255), (150, 230, 210, 255)]
SAND = [(196, 150, 84, 255), (232, 196, 128, 255)]
WHITE = (255, 255, 255, 255)


def blank() -> Image.Image:
    return Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))


def put(img: Image.Image, x: int, y: int, color: tuple) -> None:
    if 0 <= x < SIZE and 0 <= y < SIZE:
        img.putpixel((x, y), color)


def disc(img: Image.Image, cx: float, cy: float, r: float, shades: list) -> None:
    for y in range(SIZE):
        for x in range(SIZE):
            d = math.hypot(x + 0.5 - cx, y + 0.5 - cy)
            if d <= r:
                light = (x + 0.5 - cx) * -0.6 + (y + 0.5 - cy) * -0.8
                index = 2 if light > r * 0.45 else (1 if light > -r * 0.3 else 0)
                img.putpixel((x, y), shades[index])


def cloud(img: Image.Image, shades: list, top: float = 0.0) -> None:
    for cx, cy, r in ((5.5, 8.5 + top, 3.2), (9.0, 6.5 + top, 4.0), (12.0, 9.0 + top, 2.8)):
        disc(img, cx, cy, r, shades)
    for x in range(3, 14):
        for y in range(int(9 + top), int(12 + top)):
            put(img, x, y, shades[0] if y == int(11 + top) else shades[1])


def outline(img: Image.Image) -> None:
    src = img.copy()
    for y in range(SIZE):
        for x in range(SIZE):
            if src.getpixel((x, y))[3]:
                continue
            for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                nx, ny = x + dx, y + dy
                if 0 <= nx < SIZE and 0 <= ny < SIZE and src.getpixel((nx, ny))[3] and src.getpixel((nx, ny)) != OUTLINE:
                    img.putpixel((x, y), OUTLINE)
                    break


def clear() -> Image.Image:
    img = blank()
    disc(img, 8, 8, 6, SKY)
    for x, y in ((10, 5), (9, 5), (11, 5), (10, 4), (10, 6), (5, 10)):
        put(img, x, y, WHITE)
    outline(img)
    return img


def cloudy() -> Image.Image:
    img = blank()
    cloud(img, CLOUD, -1.0)
    outline(img)
    return img


def sunny() -> Image.Image:
    img = blank()
    for k in range(8):
        a = k * math.pi / 4
        for dist in (5.5, 6.5):
            put(img, int(round(7.5 + math.cos(a) * dist)), int(round(7.5 + math.sin(a) * dist)), SUN[1])
    disc(img, 8, 8, 4, SUN)
    outline(img)
    return img


def rain() -> Image.Image:
    img = blank()
    cloud(img, GRAY, -3.0)
    for x, y in ((4, 11), (3, 13), (8, 11), (7, 13), (12, 11), (11, 13)):
        put(img, x, y, DROP)
    outline(img)
    return img


def storm() -> Image.Image:
    img = blank()
    cloud(img, DARK, -3.0)
    for x, y in ((9, 9), (8, 10), (7, 11), (8, 11), (9, 11), (8, 12), (7, 13), (6, 14)):
        put(img, x, y, BOLT)
    for x, y in ((4, 11), (12, 11), (11, 13)):
        put(img, x, y, DROP)
    outline(img)
    return img


def snow() -> Image.Image:
    img = blank()
    for i in range(-5, 6):
        put(img, 8 + i, 8, FLAKE)
        put(img, 8, 8 + i, FLAKE)
    for i in range(-4, 5):
        if abs(i) in (3, 4):
            put(img, 8 + i, 8 + i, FLAKE)
            put(img, 8 + i, 8 - i, FLAKE)
    for x, y in ((6, 3), (10, 3), (6, 13), (10, 13), (3, 6), (3, 10), (13, 6), (13, 10)):
        put(img, x, y, FLAKE)
    outline(img)
    return img


def fog() -> Image.Image:
    img = blank()
    for row, (y, start, end) in enumerate(((4, 2, 12), (8, 4, 14), (12, 1, 11))):
        for x in range(start, end):
            dy = 1 if (x // 3) % 2 else 0
            put(img, x, y + dy, MIST[row % 2])
            put(img, x, y + dy + 1, MIST[0])
    outline(img)
    return img


def gale() -> Image.Image:
    img = blank()
    for x in range(1, 11):
        put(img, x, 5, WIND[1])
    for x, y in ((11, 4), (12, 3), (11, 2), (10, 2)):
        put(img, x, y, WIND[1])
    for x in range(3, 14):
        put(img, x, 9, WIND[0])
    for x, y in ((14, 8), (14, 7), (13, 6)):
        put(img, x, y, WIND[0])
    for x in range(1, 9):
        put(img, x, 13, WIND[1])
    for x, y in ((9, 14), (10, 13), (10, 12)):
        put(img, x, y, WIND[1])
    outline(img)
    return img


def sandstorm() -> Image.Image:
    img = blank()
    for y, start, end, shade in ((3, 4, 14, 1), (6, 1, 11, 0), (9, 5, 15, 1), (12, 2, 12, 0)):
        for x in range(start, end):
            put(img, x, y, SAND[shade])
            put(img, x, y + 1, SAND[0])
    for x, y in ((2, 3), (13, 6), (2, 10), (14, 12)):
        put(img, x, y, SAND[1])
    outline(img)
    return img


ICONS = {
    "clear": clear,
    "cloudy": cloudy,
    "sunny": sunny,
    "rain": rain,
    "storm": storm,
    "snow": snow,
    "fog": fog,
    "gale": gale,
    "sandstorm": sandstorm,
}

if __name__ == "__main__":
    for slug, make in ICONS.items():
        make().save(os.path.join(HERE, f"{slug}.png"))
    sheet = Image.new("RGBA", (SIZE * len(ICONS) * 4 + 4 * len(ICONS), SIZE * 4), (18, 32, 52, 255))
    for i, slug in enumerate(ICONS):
        sheet.paste(Image.open(os.path.join(HERE, f"{slug}.png")).resize((SIZE * 4, SIZE * 4), Image.NEAREST), (i * (SIZE * 4 + 4), 0))
    preview = os.environ.get("WEATHER_ICONS_PREVIEW")
    if preview:
        sheet.save(preview)
