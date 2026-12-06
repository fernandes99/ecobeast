"""Os ícones dos itens equipáveis, de 32x32, no padrão do item-icons (.specs/held-items/02-held-screen.md).

python make_held_items.py

Desenha a Fita do Aprendiz (apprentice_ribbon.png), um laço com duas pontas, e a
Seiva Restauradora (restoring_sap.png), uma gota de seiva com uma folha.
Usa as peças do make_berries.py.
"""

import math
from pathlib import Path

from PIL import Image

from make_berries import CANVAS, LEAF, centered, leaf, outline, shade

RIBBON = [(0x14, 0x3C, 0x6E), (0x1F, 0x5C, 0xA8), (0x2F, 0x82, 0xD8), (0x5C, 0xAE, 0xF0), (0xB8, 0xE2, 0xFF)]
GOLD = [(0x7A, 0x4E, 0x10), (0xB0, 0x78, 0x1A), (0xE0, 0xB8, 0x4A), (0xF5, 0xDA, 0x7E), (0xFF, 0xF4, 0xC8)]
SAP = [(0x7A, 0x34, 0x08), (0xB4, 0x5A, 0x0E), (0xE2, 0x8A, 0x1C), (0xF6, 0xB8, 0x48), (0xFF, 0xE8, 0xA8)]


def fill(px, test, ramp: list, cx: float, cy: float, rx: float, ry: float) -> None:
    for y in range(CANVAS):
        for x in range(CANVAS):
            if test(x + 0.5, y + 0.5):
                px[x, y] = shade(ramp, (x + 0.5 - cx) / rx * 0.9, (y + 0.5 - cy) / ry * 0.9)


def apprentice_ribbon() -> Image.Image:
    image = Image.new("RGBA", (CANVAS, CANVAS))
    px = image.load()
    for side in (-1, 1):
        tail = [(16 + side * 1.5, 15.0), (16 + side * 7.5, 27.5), (16 + side * 4.5, 26.0), (16 + side * 3.0, 29.0), (16 + side * 0.5, 16.0)]
        leaf(px, tail, [RIBBON[0], RIBBON[1], RIBBON[2], RIBBON[3]])
    for side in (-1, 1):
        cx, cy, rx, ry = 16 + side * 7.0, 11.5, 7.0, 5.5

        def loop(x: float, y: float, cx: float = cx, cy: float = cy, rx: float = rx, ry: float = ry) -> bool:
            dx, dy = (x - cx) / rx, (y - cy) / ry
            return dx * dx + dy * dy <= 1.0

        fill(px, loop, RIBBON, cx, cy, rx, ry)
        for y in range(CANVAS):
            for x in range(CANVAS):
                dx, dy = (x + 0.5 - cx) / (rx - 3.0), (y + 0.5 - cy) / (ry - 2.6)
                if dx * dx + dy * dy <= 1.0 and side * (x + 0.5 - cx) > -1.5:
                    px[x, y] = RIBBON[0] + (255,)

    def knot(x: float, y: float) -> bool:
        return math.hypot((x - 16.0) / 3.6, (y - 12.0) / 4.2) <= 1.0

    fill(px, knot, GOLD, 16.0, 12.0, 3.6, 4.2)
    px[15, 10] = GOLD[-1] + (255,)
    return outline(image)


def restoring_sap() -> Image.Image:
    image = Image.new("RGBA", (CANVAS, CANVAS))
    px = image.load()
    cx, cy, radius = 16.0, 19.5, 8.0

    def drop(x: float, y: float) -> bool:
        top = cy - radius * 2.0
        if math.hypot(x - cx, y - cy) <= radius:
            return True
        if top <= y <= cy:
            return abs(x - cx) <= radius * 0.92 * ((y - top) / (cy - top)) ** 1.15
        return False

    fill(px, drop, SAP, cx, cy, radius, radius * 1.4)
    for x, y in ((12, 16), (12, 17), (13, 15), (13, 18)):
        px[x, y] = SAP[-1] + (255,)
    px[19, 24] = SAP[3] + (255,)
    leaf(px, [(18.0, 6.5), (26.5, 3.0), (23.5, 8.5)], LEAF)
    for x in range(19, 24):
        px[x, 6 - (x - 19) // 2] = LEAF[0] + (255,)
    return outline(image)


def main() -> None:
    here = Path(__file__).parent
    centered(apprentice_ribbon()).save(here / "apprentice_ribbon.png")
    centered(restoring_sap()).save(here / "restoring_sap.png")


if __name__ == "__main__":
    main()
