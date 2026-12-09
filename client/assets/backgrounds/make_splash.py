"""Monta a splash.png (visual-theme 05): a cena do dono com o logo no céu.

Rode da pasta client/: python assets/backgrounds/make_splash.py
A barra e o texto não entram na imagem: o Godot os desenha por cima.
"""

from PIL import Image, ImageDraw, ImageFilter

WIDTH, HEIGHT = 1080, 1920
SCENE = "../art-source/splash/scene.webp"
LOGO = "assets/ui/logo.png"
OUT = "assets/backgrounds/splash.png"
# Num celular 20:9 sobram 864 px de largura no meio; o logo cabe com folga.
LOGO_WIDTH = 0.78
LOGO_CENTER_Y = 330
SHADOW = (0, 15, 36)
SHADOW_ALPHA = 0.5
SHADOW_DROP = 16
FOOT_TOP = 1560
FOOT_ALPHA = 110


def main() -> None:
    image = Image.open(SCENE).convert("RGBA").resize((WIDTH, HEIGHT), Image.LANCZOS)
    logo = Image.open(LOGO).convert("RGBA")
    logo_w = int(WIDTH * LOGO_WIDTH)
    logo_h = round(logo.height * logo_w / logo.width)
    logo = logo.resize((logo_w, logo_h), Image.LANCZOS)
    left = (WIDTH - logo_w) // 2
    top = LOGO_CENTER_Y - logo_h // 2

    shadow = Image.new("RGBA", (WIDTH, HEIGHT))
    silhouette = Image.new("RGBA", logo.size, SHADOW + (0,))
    silhouette.putalpha(logo.getchannel("A").point(lambda a: int(a * SHADOW_ALPHA)))
    shadow.paste(silhouette, (left, top + SHADOW_DROP), silhouette)
    image = Image.alpha_composite(image, shadow.filter(ImageFilter.GaussianBlur(12)))
    image.alpha_composite(logo, (left, top))

    foot = Image.new("RGBA", (WIDTH, HEIGHT))
    draw = ImageDraw.Draw(foot)
    for y in range(FOOT_TOP, HEIGHT):
        t = (y - FOOT_TOP) / (HEIGHT - FOOT_TOP)
        draw.line([(0, y), (WIDTH, y)], fill=SHADOW + (int(FOOT_ALPHA * t**1.4),))
    image = Image.alpha_composite(image, foot)

    image.convert("RGB").save(OUT, optimize=True)
    print(OUT, image.size)


if __name__ == "__main__":
    main()
