"""Os ícones dos 15 Elementos em pixel art de 40x40 (.specs/element-icons/01-icons.md).

python make_icons.py

Lê as imagens do dono em source/: row_16.webp, com os 15 lado a lado (o Inseto repetido no fim), e
large_4.webp, com a Luz, o Instinto, o Arcano e o Inseto maiores, que valem no lugar dos da fileira.
Cada círculo é reduzido pela própria altura até 40 px, com cada pixel novo pegando a cor que mais
cobre a área dele (o reduce do from_sheet.py), e vai centrado numa tela de 40x40 em <slug>/icon.png.
"""

import sys
from pathlib import Path

import numpy as np
from PIL import Image

HERE = Path(__file__).parent
sys.path.insert(0, str(HERE.parents[1] / "items"))
import from_sheet  # noqa: E402

SIZE = 40
ROW = ["fire", "water", "flora", "volt", "earth", "wind", "ice", "metal", "toxin", "mind", "shadow"]
LARGE = ["light", "instinct", "arcane", "insect"]


def icons(source: str, slugs: list[str]) -> dict[str, Image.Image]:
    rgba = np.asarray(Image.open(HERE / "source" / source).convert("RGBA")).astype(float)
    mask = from_sheet.opaque_mask(rgba)
    found = from_sheet.boxes(mask)
    out = {}
    for (x0, x1, y0, y1), slug in zip(found, slugs):
        out[slug] = from_sheet.reduce(rgba[y0:y1, x0:x1, :3], mask[y0:y1, x0:x1], (y1 - y0) / SIZE)
    return out


def main() -> None:
    made = icons("row_16.webp", ROW) | icons("large_4.webp", LARGE)
    for slug, icon in made.items():
        assert icon.width <= SIZE and icon.height <= SIZE, f"{slug}: {icon.size}"
        canvas = Image.new("RGBA", (SIZE, SIZE))
        canvas.alpha_composite(icon, ((SIZE - icon.width) // 2, (SIZE - icon.height) // 2))
        (HERE / slug).mkdir(exist_ok=True)
        canvas.save(HERE / slug / "icon.png", optimize=True)
        print(slug, icon.size)


if __name__ == "__main__":
    main()
