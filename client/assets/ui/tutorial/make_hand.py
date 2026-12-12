"""Desenha a mãozinha do tutorial (tutorial/03): uma luva branca de 24 x 24 apontando para cima.

Rode da pasta client/: python assets/ui/tutorial/make_hand.py
"""

from PIL import Image

OUT = "assets/ui/tutorial/hand.png"
SIZE = 24
COLORS = {
    "o": (27, 31, 43, 255),
    "w": (255, 255, 255, 255),
    "s": (196, 208, 228, 255),
    "c": (240, 196, 76, 255),
    "d": (186, 140, 46, 255),
}
FINGERS = [
    "........oooo............",
    ".......owwwwo...........",
    ".......owwwwo...........",
    ".......owwwwo...........",
    ".......owwwso...........",
    ".......owwwso...........",
    ".......owwwsooo.........",
    ".......owwwsowwooo......",
    ".......owwwsowsowwoo....",
    "...ooo.owwwsowsowsowo...",
]
# A palma: a coluna do contorno da esquerda e da direita e quantas colunas de sombra.
PALM = [(2, 20, 1), (2, 20, 1), (2, 20, 1), (3, 20, 1), (3, 20, 1), (4, 20, 2), (4, 19, 1), (5, 19, 2), (5, 18, 2), (6, 18, 2)]
CUFF = [(6, 18), (6, 18), (6, 18)]


def row(left: int, right: int, fill: str, shade: str, shades: int) -> str:
    inner = right - left - 1
    return "." * left + "o" + fill * (inner - shades) + shade * shades + "o" + "." * (SIZE - 1 - right)


def rows() -> list[str]:
    lines = list(FINGERS)
    for left, right, shades in PALM:
        lines.append(row(left, right, "w", "s", shades))
    # O vinco entre o polegar e a palma.
    lines[10] = lines[10][:6] + "s" + lines[10][7:]
    for left, right in CUFF:
        lines.append(row(left, right, "c", "d", 2))
    lines.append("." * 6 + "o" * 13 + "." * 5)
    return lines


def main() -> None:
    lines = rows()
    assert len(lines) == SIZE and all(len(line) == SIZE for line in lines), [len(line) for line in lines]
    image = Image.new("RGBA", (SIZE, SIZE))
    for y, line in enumerate(lines):
        for x, char in enumerate(line):
            if char in COLORS:
                image.putpixel((x, y), COLORS[char])
    image.save(OUT)
    print("ok")


if __name__ == "__main__":
    main()
