"""As peças da barra de abas em pixel art (.specs/hub-start/17-pixel-tab-bar.md).

Lê o template "Cozy Fantasy" do PixelLab em source/ e grava em
client/assets/ui/pixel_hud/ o painel sem o enfeite, o enfeite, o botão e a vaga
limpos.
"""
from pathlib import Path

from PIL import Image

HERE = Path(__file__).parent
SOURCE = HERE / "source"
CLIENT = HERE.parent.parent / "client"
OUT = CLIENT / "assets/ui/pixel_hud"
ORNAMENT_WIDTH = 36
ORNAMENT_HEIGHT = 20


def load(name):
    image = Image.open(SOURCE / f"{name}.png").convert("RGBA")
    return image.crop(image.getbbox())


def rebuilt(image, margins, column, row, center):
    """A peça no mesmo tamanho, com as bordas de uma faixa de 1 px e o miolo de `center`."""
    left, top, right, bottom = margins
    width, height = image.size
    out = image.copy()
    inner = (width - left - right, height - top - bottom)
    out.paste(image.crop((column, 0, column + 1, top)).resize((inner[0], top), Image.NEAREST), (left, 0))
    out.paste(image.crop((column, height - bottom, column + 1, height)).resize((inner[0], bottom), Image.NEAREST), (left, height - bottom))
    out.paste(image.crop((0, row, left, row + 1)).resize((left, inner[1]), Image.NEAREST), (0, top))
    out.paste(image.crop((width - right, row, width, row + 1)).resize((right, inner[1]), Image.NEAREST), (width - right, top))
    patch = image.crop(center)
    fill = Image.new("RGBA", inner)
    for y in range(0, inner[1], patch.height):
        for x in range(0, inner[0], patch.width):
            fill.paste(patch, (x, y))
    out.paste(fill, (left, top))
    return out


def main():
    OUT.mkdir(parents=True, exist_ok=True)
    panel = load("Panel")
    rebuilt(panel, (18, 20, 18, 18), 30, 40, (18, 20, panel.width - 18, panel.height - 18)).save(OUT / "panel.png")
    x = panel.width // 2 - ORNAMENT_WIDTH // 2
    panel.crop((x, 0, x + ORNAMENT_WIDTH, ORNAMENT_HEIGHT)).save(OUT / "ornament.png")
    rebuilt(load("Button"), (10, 9, 10, 11), 40, 16, (40, 9, 41, 22)).save(OUT / "button.png")
    rebuilt(load("Icon_button"), (6, 7, 6, 6), 16, 20, (20, 19, 21, 20)).save(OUT / "slot.png")
    print("ok", OUT)


if __name__ == "__main__":
    main()
