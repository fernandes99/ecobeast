"""Os ícones dos 15 Elementos em alta, 96x96, com o anel na cor do Elemento mais escura (.specs/element-icons/04-hd-icons.md).

python make_icons.py

Lê as imagens do dono em source/: row_16.webp, com os 15 lado a lado (o Inseto repetido no fim), e
large_4.webp, com a Luz, o Instinto, o Arcano e o Inseto maiores, que valem no lugar dos da fileira.
Cada círculo é recortado, tem o anel quase preto de fora trocado pela cor do Elemento vezes DARKEN e
é reduzido pelo Lanczos para <slug>/icon_hd.png. Depois, importe no Godot e confira os mipmaps ligados.
"""

import sys
from pathlib import Path

import numpy as np
from PIL import Image

HERE = Path(__file__).parent
sys.path.insert(0, str(HERE.parents[1] / "items"))
import from_sheet  # noqa: E402

SIZE = 96
DARKEN = 0.55
ROW = ["fire", "water", "flora", "volt", "earth", "wind", "ice", "metal", "toxin", "mind", "shadow"]
LARGE = ["light", "instinct", "arcane", "insect"]
# elements.color_hex do catálogo; mude junto com o banco.
COLORS = {
    "fire": "F2603C", "water": "3A8FE0", "flora": "4CB050", "volt": "F5C518", "earth": "B07A43",
    "wind": "7CC9B8", "ice": "6FCDEB", "metal": "8C99A6", "toxin": "9B4FC9", "mind": "E86AA8",
    "shadow": "4A3F6B", "light": "F7E7A6", "instinct": "B08B6E", "arcane": "6C5CE7", "insect": "96B32E",
}
RING = {"row_16.webp": 0.17, "large_4.webp": 0.06}
DARK_FROM, DARK_TO = 55, 20


def recolor_ring(rgb: np.ndarray, mask: np.ndarray, ring: float, color: np.ndarray) -> np.ndarray:
    h, w = mask.shape
    yy, xx = np.mgrid[:h, :w]
    radius = (w + h) / 4
    inward = radius - np.hypot(xx - (w - 1) / 2, yy - (h - 1) / 2)
    luminance = rgb @ [0.299, 0.587, 0.114]
    weight = np.clip((DARK_FROM - luminance) / (DARK_FROM - DARK_TO), 0, 1) * (inward < ring * radius) * mask
    return rgb * (1 - weight[..., None]) + color * DARKEN * weight[..., None]


def icons(source: str, slugs: list[str]) -> dict[str, Image.Image]:
    rgba = np.asarray(Image.open(HERE / "source" / source).convert("RGBA")).astype(float)
    mask = from_sheet.opaque_mask(rgba)
    out = {}
    for (x0, x1, y0, y1), slug in zip(from_sheet.boxes(mask), slugs):
        color = np.array([int(COLORS[slug][i:i + 2], 16) for i in (0, 2, 4)], float)
        part = mask[y0:y1, x0:x1]
        rgb = recolor_ring(rgba[y0:y1, x0:x1, :3], part, RING[source], color)
        h, w = part.shape
        side = max(w, h)
        square = np.zeros((side, side, 4))
        ox, oy = (side - w) // 2, (side - h) // 2
        square[oy:oy + h, ox:ox + w, :3] = rgb
        square[oy:oy + h, ox:ox + w, 3] = part * 255
        out[slug] = Image.fromarray(square.astype(np.uint8), "RGBA").resize((SIZE, SIZE), Image.LANCZOS)
    return out


def main() -> None:
    made = icons("row_16.webp", ROW) | icons("large_4.webp", LARGE)
    assert sorted(made) == sorted(COLORS), sorted(made)
    for slug, icon in made.items():
        icon.save(HERE / slug / "icon_hd.png", optimize=True)
        print(slug, icon.size)


if __name__ == "__main__":
    main()
