"""O Domador a partir do zip de paperdoll do PixelLab (.specs/tamer-looks/07-pixellab-wardrobe.md).

python from_pixellab.py <zip> [--body <zip>] <lugar>=<slug> [<lugar>=<slug> ...]

Lê o zip sem extrair: o corpo (layers/poses/base) vai para bodies/male e bodies/female, e cada lugar
do layers/paperdoll.json (top, hair) para parts/<slug>. Grava idle.png (4 quadros) e run.png
(6 quadros), em quadros de 48x48 e nas 5 linhas do jogo, com as cores trocadas pelas cinzas-chave.
Com --body, o corpo vem das rotações de outro zip (Idle/rotations), posto no meio do quadro de 48.
O lugar face não vem do PixelLab: são os olhos desenhados aqui (EYES), na cor do contorno.
"""

import io
import json
import sys
import zipfile
from pathlib import Path

from PIL import Image

HERE = Path(__file__).resolve().parent
CELL = 48
DIRECTIONS = ["south", "south-east", "east", "north-east", "north"]
BODIES = ["male", "female"]
KEYS = [250, 230, 180, 130, 80, 40]
OUTLINE = (0x2F, 0x25, 0x22)
OUTLINE_MAX = 12
UNDERWEAR = [(0x2E, 0x37, 0x52), (0x3F, 0x4A, 0x6B)]
UNDERWEAR_SPLIT = 100
UNDERWEAR_MAX = 140
WAIST_ROW = 29
## Os olhos de cada linha, no quadro de 48 do PixelLab: o pixel de cima de cada faixa de 3.
EYES = [
    [(20, 18), (26, 18)],
    [(24, 18), (28, 17)],
    [(27, 17)],
    [],
    [],
]
EYE_HEIGHT = 3
## O Parado respira como o de antes: em cada quadro, quanto descem a cabeça (até o pescoço,
## HEAD_END) e o tronco (até a cintura, TORSO_END); as pernas ficam. Todas as camadas são
## cortadas nas mesmas linhas, para continuarem encaixadas.
HEAD_END = 23
TORSO_END = 29
IDLE_STEPS = [(0, 0), (1, 1), (2, 1), (0, 0)]
RUN_RISE = [0, 1, 1, 0, 1, 1]


def brightness(rgb):
    return sum(rgb) / 3


def open_layer(archive, folder):
    images = []
    for direction in DIRECTIONS:
        image = Image.open(io.BytesIO(archive.read(f"{folder}/{direction}.png"))).convert("RGBA")
        if image.size != (CELL, CELL):
            padded = Image.new("RGBA", (CELL, CELL))
            padded.alpha_composite(image, ((CELL - image.width) // 2, (CELL - image.height) // 2))
            image = padded
        images.append(image)
    return images


def eyes():
    images = []
    for row in EYES:
        image = Image.new("RGBA", (CELL, CELL))
        for x, top in row:
            for y in range(top, top + EYE_HEIGHT):
                image.putpixel((x, y), OUTLINE + (255,))
        images.append(image)
    return images


def tones(images, skip):
    """Os brilhos de cada cor da camada, agrupados em até 6 tons (do mais claro ao mais escuro)."""
    weights = {}
    for image in images:
        for y in range(image.height):
            for x in range(image.width):
                pixel = image.getpixel((x, y))
                if pixel[3] >= 128 and not skip(pixel, y):
                    level = round(brightness(pixel[:3]))
                    weights[level] = weights.get(level, 0) + 1
    levels = sorted(weights, reverse=True)
    count = min(len(KEYS), len(levels))
    if count == 0:
        return lambda level: KEYS[0]
    centers = [levels[round(i * (len(levels) - 1) / max(1, count - 1))] for i in range(count)]
    for _ in range(30):
        groups = [[] for _ in centers]
        for level in levels:
            groups[min(range(count), key=lambda i: abs(centers[i] - level))].append(level)
        centers = [sum(l * weights[l] for l in g) / sum(weights[l] for l in g) if g else c for g, c in zip(groups, centers)]
    order = sorted(range(count), key=lambda i: -centers[i])
    rank = {i: order.index(i) for i in range(count)}

    def key_of(level):
        nearest = min(range(count), key=lambda i: abs(centers[i] - level))
        return KEYS[round(rank[nearest] * (len(KEYS) - 1) / max(1, count - 1))]

    return key_of


def convert(images, is_body):
    def underwear(pixel, y):
        return is_body and y >= WAIST_ROW and OUTLINE_MAX < brightness(pixel[:3]) <= UNDERWEAR_MAX

    def outline(pixel):
        return brightness(pixel[:3]) <= OUTLINE_MAX

    key_of = tones(images, lambda pixel, y: outline(pixel) or underwear(pixel, y))
    result = []
    for image in images:
        out = Image.new("RGBA", image.size)
        for y in range(image.height):
            for x in range(image.width):
                pixel = image.getpixel((x, y))
                if pixel[3] < 128:
                    continue
                if outline(pixel):
                    color = OUTLINE
                elif underwear(pixel, y):
                    color = UNDERWEAR[0] if brightness(pixel[:3]) <= UNDERWEAR_SPLIT else UNDERWEAR[1]
                else:
                    gray = key_of(round(brightness(pixel[:3])))
                    color = (gray, gray, gray)
                out.putpixel((x, y), color + (255,))
        result.append(out)
    return result


def breathe(image, head, torso):
    out = Image.new("RGBA", image.size)
    out.alpha_composite(image.crop((0, TORSO_END + 1, CELL, CELL)), (0, TORSO_END + 1))
    out.alpha_composite(image.crop((0, HEAD_END + 1, CELL, TORSO_END + 1)), (0, HEAD_END + 1 + torso))
    out.alpha_composite(image.crop((0, 0, CELL, HEAD_END + 1)), (0, head))
    return out


def idle_sheet(images, drop):
    out = Image.new("RGBA", (CELL * len(IDLE_STEPS), CELL * len(DIRECTIONS)))
    for row, image in enumerate(images):
        for column, (head, torso) in enumerate(IDLE_STEPS):
            out.alpha_composite(breathe(image, head, torso), (column * CELL, row * CELL + drop))
    return out


def run_sheet(images, drop):
    out = Image.new("RGBA", (CELL * len(RUN_RISE), CELL * len(DIRECTIONS)))
    for row, image in enumerate(images):
        for column, rise in enumerate(RUN_RISE):
            out.alpha_composite(image, (column * CELL, row * CELL + drop - rise))
    return out


def save(images, folder, drop):
    folder.mkdir(parents=True, exist_ok=True)
    idle_sheet(images, drop).save(folder / "idle.png")
    run_sheet(images, drop).save(folder / "run.png")
    print("gravado", folder.relative_to(HERE))


def main():
    args = sys.argv[1:]
    if not args:
        sys.exit(__doc__)
    body_zip = None
    if "--body" in args:
        at = args.index("--body")
        body_zip = args[at + 1]
        del args[at:at + 2]
    targets = dict(arg.split("=", 1) for arg in args[1:])
    with zipfile.ZipFile(args[0]) as archive:
        doll = json.loads(archive.read("layers/paperdoll.json"))
        if doll["size"]["width"] != CELL or doll["size"]["height"] != CELL:
            sys.exit(f"o quadro do zip é {doll['size']}, e o script espera {CELL}x{CELL}")
        if body_zip is None:
            body = open_layer(archive, "layers/poses/base")
        else:
            with zipfile.ZipFile(body_zip) as other:
                body = open_layer(other, "Idle/rotations")
        drop = CELL - max(image.getbbox()[3] for image in body)
        converted = convert(body, True)
        for slug in BODIES:
            save(converted, HERE / "bodies" / slug, drop)
        for slot in doll["slots"]:
            slug = targets.get(slot["name"])
            if slug is None:
                print("sem destino para o lugar", slot["name"])
                continue
            layer = open_layer(archive, f"layers/layers/{slot['variants'][0]['folder']}/base")
            save(convert(layer, False), HERE / "parts" / slug, drop)
        if "face" in targets:
            save(eyes(), HERE / "parts" / targets["face"], drop)


if __name__ == "__main__":
    main()
