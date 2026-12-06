"""Um ícone de 16x16 da folha do dono para o padrão de 32x32 pelo Scale2x (.specs/item-icons/03-same-pixel.md).

python scale2x.py <ícone 16x16 ou 32x32 dobrado> <slug>

Um ícone de 32x32 com os pixels dobrados volta primeiro a 16x16. O Scale2x dobra cada pixel olhando os
vizinhos e arredonda as diagonais, então o ícone fica com o pixel do mesmo tamanho dos outros.
"""

import sys
from pathlib import Path

from PIL import Image


def scale2x(image: Image.Image) -> Image.Image:
    width, height = image.size
    source = image.load()
    out = Image.new("RGBA", (width * 2, height * 2))
    target = out.load()

    def at(x: int, y: int) -> tuple:
        return source[min(max(x, 0), width - 1), min(max(y, 0), height - 1)]

    for y in range(height):
        for x in range(width):
            p, a, b, c, d = at(x, y), at(x, y - 1), at(x + 1, y), at(x - 1, y), at(x, y + 1)
            target[2 * x, 2 * y] = a if c == a and c != d and a != b else p
            target[2 * x + 1, 2 * y] = b if a == b and a != c and b != d else p
            target[2 * x, 2 * y + 1] = c if d == c and d != b and c != a else p
            target[2 * x + 1, 2 * y + 1] = d if b == d and b != a and d != c else p
    return out


def main() -> None:
    image = Image.open(sys.argv[1]).convert("RGBA")
    if image.size == (32, 32):
        image = image.resize((16, 16), Image.NEAREST)
    scale2x(image).save(Path(__file__).parent / f"{sys.argv[2]}.png")


if __name__ == "__main__":
    main()
