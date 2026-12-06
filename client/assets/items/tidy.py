"""Acabamento de um ícone de 32x32 gerado no PixelLab (.specs/item-icons/04-pixellab.md).

python tidy.py <ícone 32x32> <slug>

Centra o objeto na tela e pinta de #1E1428 os pixels quase pretos da borda, para todos os ícones
terem o mesmo contorno.
"""

import sys
from pathlib import Path

import numpy as np
from PIL import Image

CANVAS = 32
OUTLINE = (0x1E, 0x14, 0x28)
DARK = 40


def tidy(image: Image.Image) -> Image.Image:
    obj = image.convert("RGBA")
    obj = obj.crop(obj.getbbox())
    canvas = Image.new("RGBA", (CANVAS, CANVAS))
    canvas.alpha_composite(obj, ((CANVAS - obj.width) // 2, (CANVAS - obj.height) // 2))
    pixels = np.array(canvas)
    opaque = pixels[..., 3] > 0
    around = np.pad(opaque, 1)
    inner = around[:-2, 1:-1] & around[2:, 1:-1] & around[1:-1, :-2] & around[1:-1, 2:]
    light = pixels[..., :3] @ [0.3, 0.59, 0.11]
    pixels[opaque & ~inner & (light < DARK), :3] = OUTLINE
    return Image.fromarray(pixels)


def main() -> None:
    tidy(Image.open(sys.argv[1])).save(Path(__file__).parent / f"{sys.argv[2]}.png")


if __name__ == "__main__":
    main()
