"""Os símbolos das insígnias das Arenas (.specs/arenas-league/01-badges.md).

Cada símbolo é pixel art de 32x32, claro com contorno escuro, sobre fundo
transparente: o jogo o desenha sobre o círculo da cor da Arena (`BadgeIcon`).

    python client/assets/ui/badges/make_badges.py
"""

import math
from pathlib import Path

from PIL import Image, ImageChops, ImageDraw, ImageFilter

SIZE = 32
OUT = Path(__file__).parent
FILL = (246, 240, 226, 255)
SHADE = (196, 186, 170, 255)
LINE = (27, 21, 48, 255)


def canvas() -> tuple[Image.Image, ImageDraw.ImageDraw]:
    mask = Image.new("L", (SIZE, SIZE), 0)
    return mask, ImageDraw.Draw(mask)


def star(cx: float, cy: float, outer: float, inner: float, points: int, turn: float = -90.0) -> list[tuple[float, float]]:
    out = []
    for index in range(points * 2):
        radius = outer if index % 2 == 0 else inner
        angle = math.radians(turn + index * 180.0 / points)
        out.append((cx + radius * math.cos(angle), cy + radius * math.sin(angle)))
    return out


def fire(draw: ImageDraw.ImageDraw) -> None:
    draw.polygon([(17, 2), (21, 10), (24, 7), (26, 15), (26, 22), (22, 28), (10, 28), (6, 22), (6, 15), (9, 9), (11, 14), (13, 7)], fill=255)
    draw.polygon([(16, 15), (19, 20), (19, 24), (16, 26), (13, 24), (13, 20)], fill=0)


def water(draw: ImageDraw.ImageDraw) -> None:
    draw.polygon([(16, 3), (22, 13), (9, 13)], fill=255)
    draw.ellipse((8, 11, 24, 28), fill=255)


def flora(draw: ImageDraw.ImageDraw) -> None:
    draw.polygon([(26, 4), (27, 14), (22, 23), (13, 27), (7, 26), (6, 19), (10, 11), (18, 6)], fill=255)


def volt(draw: ImageDraw.ImageDraw) -> None:
    draw.polygon([(19, 2), (8, 17), (15, 17), (12, 29), (24, 13), (17, 13), (21, 2)], fill=255)


def earth(draw: ImageDraw.ImageDraw) -> None:
    draw.polygon([(3, 27), (12, 9), (16, 16), (21, 6), (29, 27)], fill=255)


def wind(draw: ImageDraw.ImageDraw) -> None:
    draw.rectangle((4, 10, 20, 12), fill=255)
    draw.ellipse((17, 5, 26, 14), fill=255)
    draw.rectangle((6, 16, 26, 18), fill=255)
    draw.rectangle((4, 22, 17, 24), fill=255)
    draw.ellipse((14, 19, 23, 28), fill=255)


def ice(draw: ImageDraw.ImageDraw) -> None:
    for angle in (90, 30, -30):
        rad = math.radians(angle)
        dx, dy = 12 * math.cos(rad), 12 * math.sin(rad)
        draw.line((16 - dx, 16 - dy, 16 + dx, 16 + dy), fill=255, width=3)
    draw.ellipse((12, 12, 20, 20), fill=255)


def metal(draw: ImageDraw.ImageDraw) -> None:
    draw.polygon(star(16, 16, 13, 10, 8, -90 + 22.5), fill=255)
    draw.ellipse((12, 12, 20, 20), fill=0)


def toxin(draw: ImageDraw.ImageDraw) -> None:
    draw.polygon([(16, 4), (22, 14), (10, 14)], fill=255)
    draw.ellipse((9, 12, 23, 26), fill=255)
    draw.ellipse((22, 20, 28, 26), fill=255)
    draw.ellipse((4, 6, 9, 11), fill=255)


def mind(draw: ImageDraw.ImageDraw) -> None:
    draw.ellipse((3, 9, 29, 23), fill=255)
    draw.ellipse((11, 11, 21, 21), fill=0)
    draw.ellipse((14, 14, 18, 18), fill=255)


def shadow(draw: ImageDraw.ImageDraw) -> None:
    draw.ellipse((4, 4, 28, 28), fill=255)
    draw.ellipse((11, 1, 33, 23), fill=0)


def light(draw: ImageDraw.ImageDraw) -> None:
    draw.polygon(star(16, 16, 14, 8, 8), fill=255)
    draw.ellipse((10, 10, 22, 22), fill=255)


def beast(draw: ImageDraw.ImageDraw) -> None:
    draw.ellipse((9, 15, 23, 27), fill=255)
    for box in ((4, 9, 10, 16), (10, 4, 16, 11), (16, 4, 22, 11), (22, 9, 28, 16)):
        draw.ellipse(box, fill=255)


def arcane(draw: ImageDraw.ImageDraw) -> None:
    draw.polygon(star(16, 16, 14, 5, 4), fill=255)
    draw.polygon(star(16, 16, 9, 4, 4, -45), fill=255)


def arena(draw: ImageDraw.ImageDraw) -> None:
    draw.polygon([(6, 4), (26, 4), (26, 15), (16, 29), (6, 15)], fill=255)
    draw.polygon(star(16, 14, 7, 3, 5), fill=0)


SYMBOLS = {
    "fire": fire,
    "water": water,
    "flora": flora,
    "volt": volt,
    "earth": earth,
    "wind": wind,
    "ice": ice,
    "metal": metal,
    "toxin": toxin,
    "mind": mind,
    "shadow": shadow,
    "light": light,
    "beast": beast,
    "arcane": arcane,
    "arena": arena,
}


def render(shape) -> Image.Image:
    mask, draw = canvas()
    shape(draw)
    mask = mask.point(lambda value: 255 if value >= 128 else 0)
    outline = ImageChops.subtract(mask.filter(ImageFilter.MaxFilter(3)), mask)
    image = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))
    image.paste(LINE, (0, 0), outline)
    image.paste(FILL, (0, 0), mask)
    image.paste(SHADE, (0, 0), ImageChops.subtract(mask, ImageChops.offset(mask, -2, -2)))
    return image


def main() -> None:
    for slug, shape in SYMBOLS.items():
        render(shape).save(OUT / f"{slug}.png")
        print(f"{slug}.png")


if __name__ == "__main__":
    main()
