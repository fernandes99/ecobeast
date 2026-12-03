"""Recorta as peças da HUD das pranchas do PixelLab (hub-start/10).

As pranchas saem do create_ui_asset em art-source/hud/ui_tool/; cada peça é
cortada pela caixa que o PixelLab deu e aparada no alfa. A bolinha de aviso
sai marrom da prancha e é pintada de vermelho aqui. Os ícones são os
candidatos escolhidos do gerador de objetos do PixelLab (ICONS), os de 32 px
em art-source/hud/icons32/ e a moeda e a engrenagem em icons16/; a aba
Ecobeasts usa a Esfera de Vínculo dos itens. A barra cheia é desenhada aqui.

    python client/assets/ui/hud/make_hud.py
"""

from pathlib import Path

from PIL import Image

HERE = Path(__file__).resolve().parent
SOURCE = HERE.parents[3] / "art-source" / "hud"

PIECES = {
    "hud_topo": {
        "avatar_frame": (5, 5, 42, 42),
        "name_plate": (53, 5, 114, 34),
        "xp_slot": (53, 45, 82, 16),
        "coin_pill": (5, 67, 70, 24),
        "square_button": (81, 63, 30, 30),
        "day_pill": (117, 67, 58, 22),
        "shortcut_button": (183, 57, 38, 40),
        "dot": (226, 57, 18, 18),
    },
    "hud_botoes": {
        "button_green": (5, 5, 122, 46),
        "button_wood": (129, 5, 122, 46),
        "label_plate": (5, 63, 70, 36),
        "hp_slot": (81, 69, 70, 16),
        "level_pill": (203, 73, 30, 16),
    },
    "hud_abas": {
        "tab": (5, 5, 56, 46),
        "tab_active": (69, 1, 60, 52),
        "tab_bar": (5, 67, 246, 30),
    },
}

ICONS = {
    "explore": "icons32/0.png",
    "battle": "icons32/12.png",
    "tab_shop": "icons32/19.png",
    "tab_refuge": "icons32/28.png",
    "tab_home": "icons32/40.png",
    "tab_bag": "icons32/47.png",
    "quests": "icons32/54.png",
    "coin": "icons16/coin.png",
    "gear": "icons16/gear.png",
}

# A bolinha: do marrom da prancha para os tons de vermelho do guia de estilo, pelo brilho.
RED = [(0x7C, 0x20, 0x30), (0xB8, 0x34, 0x38), (0xE8, 0x50, 0x4C), (0xF8, 0x80, 0x6C)]

# A barra cheia de XP: 3 linhas de azul, a de cima clara.
XP_FILL = [(0x7C, 0xB4, 0xF8), (0x4A, 0x8E, 0xE8), (0x4A, 0x8E, 0xE8), (0x2E, 0x66, 0xC0)]


def trimmed(image: Image.Image, box: tuple[int, int, int, int]) -> Image.Image:
    x, y, w, h = box
    piece = image.crop((x, y, x + w, y + h))
    return piece.crop(piece.getbbox())


def reddened(image: Image.Image) -> Image.Image:
    pixels = [image.getpixel((x, y)) for y in range(image.height) for x in range(image.width)]
    pixels = [p for p in pixels if p[3] > 0]
    shades = sorted({sum(p[:3]) for p in pixels})
    out = image.copy()
    data = out.load()
    for y in range(out.height):
        for x in range(out.width):
            p = data[x, y]
            if p[3] == 0:
                continue
            rank = shades.index(sum(p[:3])) * len(RED) // len(shades)
            data[x, y] = RED[rank] + (p[3],)
    return out


def xp_fill() -> Image.Image:
    image = Image.new("RGBA", (4, len(XP_FILL)))
    for y, color in enumerate(XP_FILL):
        for x in range(4):
            image.putpixel((x, y), color + (255,))
    return image


def main() -> None:
    for sheet, pieces in PIECES.items():
        image = Image.open(SOURCE / "ui_tool" / f"{sheet}.png").convert("RGBA")
        for name, box in pieces.items():
            piece = trimmed(image, box)
            if name == "dot":
                piece = reddened(piece)
            piece.save(HERE / f"{name}.png")
    for name, source in ICONS.items():
        Image.open(SOURCE / source).convert("RGBA").save(HERE / f"icon_{name}.png")
    Image.open(HERE.parents[1] / "items" / "bond_sphere.png").convert("RGBA").save(HERE / "icon_tab_team.png")
    xp_fill().save(HERE / "xp_fill.png")


if __name__ == "__main__":
    main()
