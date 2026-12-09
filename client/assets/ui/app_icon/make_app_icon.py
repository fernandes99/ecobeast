"""Gera os ícones do app (visual-theme 06) a partir da arte do dono.

Rode da pasta client/: python assets/ui/app_icon/make_app_icon.py
"""

from PIL import Image, ImageFilter

SOURCE = "../art-source/app-icon/icon_v1.webp"
DIR = "assets/ui/app_icon/"
# A arte vem com a moldura redonda e os cantos pretos; o recorte fica só com o desenho.
CROP_INSET = 72
ADAPTIVE = 432
# No ícone adaptável do Android só o miolo aparece; a arte ocupa ~76% e o resto é ela desfocada.
ADAPTIVE_ART = 330


def main() -> None:
    source = Image.open(SOURCE).convert("RGB")
    side = source.width
    art = source.crop((CROP_INSET, CROP_INSET, side - CROP_INSET, side - CROP_INSET))
    art.resize((1024, 1024), Image.LANCZOS).save(DIR + "icon.png", optimize=True)
    art.resize((192, 192), Image.LANCZOS).save(DIR + "icon_192.png", optimize=True)
    background = art.resize((ADAPTIVE, ADAPTIVE), Image.LANCZOS).filter(ImageFilter.GaussianBlur(18))
    background.save(DIR + "adaptive_background.png", optimize=True)
    foreground = Image.new("RGBA", (ADAPTIVE, ADAPTIVE))
    offset = (ADAPTIVE - ADAPTIVE_ART) // 2
    foreground.paste(art.resize((ADAPTIVE_ART, ADAPTIVE_ART), Image.LANCZOS), (offset, offset))
    foreground.save(DIR + "adaptive_foreground.png", optimize=True)
    print("ok")


if __name__ == "__main__":
    main()
