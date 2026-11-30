"""O Domador a partir do zip de paperdoll do PixelLab (.specs/tamer-looks/07-pixellab-wardrobe.md).

python from_pixellab.py <zip> [--body <zip>] [--run <zip>] [--run-part <lugar>=<zip>[#<item>] ...] <lugar>=<slug> ...

Lê o zip sem extrair: o corpo (layers/poses/base) vai para bodies/male e bodies/female, e cada lugar
do layers/paperdoll.json (top, hair) para parts/<slug>. Grava idle.png (4 quadros) e run.png
(6 quadros), em quadros de 48x48 e nas 5 linhas do jogo, com as cores trocadas pelas cinzas-chave.
Com --body, o corpo vem das rotações de outro zip (Idle/rotations), posto no meio do quadro de 48.
O lugar face não vem do PixelLab: são os olhos desenhados aqui (EYES), na cor do contorno.
Com --run, o Correndo vem da animação Running do zip (Idle/animations/Running/<direção>/frame_*.png,
em quadros de 44, postos no meio do de 48): o cabelo e o rosto seguem a cabeça de cada quadro, achada
pela pose parada (Idle/rotations), e a camiseta também, cortada no contorno do corpo do quadro, com a
pele do tronco que sobra pintada no tom da camiseta. Sem --run, o Correndo sobe e desce a pose parada.
Com --run-part top=<zip>, a peça do lugar vem pronta do PixelLab, feita sobre a mesma corrida: a folha
de items/ do zip (8 quadros de 44 por linha, uma linha por direção, na ordem S SE E NE N NW W SW);
com #<item>, a folha cujo nome tem o texto (o zip pode trazer várias peças). A parte de baixo (bottom),
que não vem no paperdoll, ganha o Parado desenhado aqui: o quadril e as pernas da pose parada pintados
nos tons da peça, até o tornozelo (FEET_ROWS de pé ficam de pele). O calçado (feet) ganha o Parado
nas SHOE_ROWS últimas linhas do corpo, e o chapéu (headwear) o do quadro HEADWEAR_FRAME da corrida,
levado de volta pela cabeça, respirando inteiro com ela; o vestido (dress), o quadro da corrida com mais vestido
e as pernas mais juntas, levado de volta pela cabeça, com os buracos dos braços tapados (dress_pose); com --rigid, o Correndo do chapéu também é esse
quadro seguindo a cabeça, para quando o PixelLab erra a peça em alguns quadros da corrida. Com --only <slug>,..., só essas peças são
gravadas (nem o corpo), para não regravar o que o dono editou no F6.

Com --layer <lugar>=<zip>, o lugar vem de um zip avulso do PixelLab, só com as rotações (-Rotations-, 8
quadros de 48 numa linha), feito sobre o mesmo corpo, no lugar da camada do paperdoll; no Correndo, ele
segue a cabeça como o cabelo.

python from_pixellab.py --short <cabelo>=<chapéu> grava o idle_short.png e o run_short.png do cabelo (o que
o jogo usa sob o chapéu com hair_cut "top"), cortados quadro a quadro pelas folhas do chapéu em parts/;
com --slope N, o corte fora do chapéu desce N linhas por coluna (o cabelo comprido pede mais que CUT_SLOPE).
Com um chapéu que não é o DEFAULT_SHORT_HAT, as folhas são idle_short_<chapéu>.png e run_short_<chapéu>.png,
que o jogo prefere sob esse chapéu.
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
## Os outros rostos, sobre os olhos de EYES (o Rosto 1 é o eyes()): os olhos de 2 colunas com o brilho
## no alto da de dentro e os fechados de risada (um ^), com a bochecha embaixo do olho.
FACES = {"face_2": "bright", "face_3": "laugh", "face_old": "old", "face_old_stache": "old_stache",
         "face_iris": "iris", "face_lashes": "lashes", "face_angry": "angry", "face_wink": "wink", "face_glasses": "glasses"}
LIGHT = (0xFA, 0xF3, 0xE8)
BLUSH = (0xD1, 0x9D, 0xA7)
## O rosto de velho (tamer-looks/08): a sobrancelha e o bigode nas cinzas-chave, que viram a cor do
## rosto; as rugas e o nariz meio transparentes, para escurecer qualquer pele.
BROW = (180, 180, 180)
BROW_SHADE = (80, 80, 80)
STACHE = (230, 230, 230)
STACHE_SHADE = (130, 130, 130)
WRINKLE = (0x6A, 0x36, 0x24, 110)
NOSE = (0x8A, 0x40, 0x28, 120)
## Os rostos da tamer-looks/09 (drawn_face): os olhos coloridos, o Bravo, a Piscadinha e os Óculos.
DRAWN = {"iris", "lashes", "angry", "wink", "glasses"}
MOUTH = (0x6A, 0x36, 0x24, 150)
LENS = (0xE8, 0xF4, 0xFF, 70)
GLINT = (0xFF, 0xFF, 0xFF, 210)
TONGUE = (0xD8, 0x6A, 0x6A)
KEY_130 = (130, 130, 130)
KEY_40 = (40, 40, 40)
## O Parado respira como o de antes: em cada quadro, quanto descem a cabeça (até o pescoço,
## HEAD_END) e o tronco (até a cintura, TORSO_END); as pernas ficam. Todas as camadas são
## cortadas nas mesmas linhas, para continuarem encaixadas.
HEAD_END = 23
TORSO_END = 29
IDLE_STEPS = [(0, 0), (1, 1), (2, 1), (0, 0)]
RUN_RISE = [0, 1, 1, 0, 1, 1]
## As linhas da cabeça da pose parada (sem o pescoço), que acham a cabeça em cada quadro da corrida.
HEAD_ROWS = range(9, 23)
HEAD_SEARCH = 8
SHEET_DIRECTIONS = ["south", "south-east", "east", "north-east", "north", "north-west", "west", "south-west"]
RUN_CELL = 44
FEET_ROWS = 2
SHOE_ROWS = 3
DRESS_LEGS = 4
## O quadro da corrida que dá a pose parada do chapéu, levado de volta pelo deslocamento da cabeça.
HEADWEAR_FRAME = 0
## Fora do chapéu, o corte do cabelo desce tantas linhas por coluna, para não sair reto como uma asa.
CUT_SLOPE = 1
## O chapéu cujo corte é o _short de todos; um chapéu que fica noutra altura ganha o seu, _short_<slug>.
DEFAULT_SHORT_HAT = "cap"
SPECK = 3
SPECK_GAP = 4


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


def is_skin(image, x, y):
    if not (0 <= x < CELL and 0 <= y < CELL):
        return False
    pixel = image.getpixel((x, y))
    return pixel[3] > 0 and pixel[:3] != OUTLINE and pixel[0] == pixel[1] == pixel[2]


def face_images(slug, bodies):
    """O rosto escolhido (FACES) sobre cada pose parada: os olhos de EYES redesenhados e a bochecha."""
    kind = FACES[slug]
    images = []
    for index, (body, row) in enumerate(zip(bodies, EYES)):
        image = Image.new("RGBA", (CELL, CELL))

        def put(x, y, color):
            if is_skin(body, x, y):
                image.putpixel((x, y), color if len(color) == 4 else color + (255,))

        center = sum(x for x, _ in row) / len(row) if row else 0
        if kind in DRAWN:
            if row:
                drawn_face(put, kind, index, row)
            images.append(image)
            continue
        if kind.startswith("old"):
            if row:
                old_face(put, row, center, kind == "old_stache")
            images.append(image)
            continue
        for x, top in row:
            if len(row) > 1:
                inward = 1 if x < center else -1
            else:
                inward = -1 if is_skin(body, x - 1, top) else 1
            if kind == "laugh":
                for dx, dy in ((0, 1), (-1, 2), (1, 2)):
                    put(x + dx, top + dy, OUTLINE)
            else:
                for y in range(top, top + EYE_HEIGHT):
                    put(x, y, OUTLINE)
                    if kind == "bright":
                        put(x + inward, y, LIGHT if y == top else OUTLINE)
            for dx in (0, -inward):
                put(x + dx, top + EYE_HEIGHT, BLUSH)
        images.append(image)
    return images


def old_face(put, row, center, stache):
    """O velho: o olho caído de 2 pixels sob a sobrancelha grossa, as rugas, o nariz e, com stache, o bigode."""
    for x, top in row:
        inward = (1 if x < center else -1) if len(row) > 1 else -1
        out = -inward
        put(x, top + 1, OUTLINE)
        put(x, top + 2, OUTLINE)
        for dx in (0, inward, out):
            put(x + dx, top, BROW)
        put(x + out, top + 1, BROW_SHADE)
        put(x + out, top + 2, WRINKLE)
        put(x, top + 3, WRINKLE)
    xs = [x for x, _ in row]
    top = row[0][1]
    left, right = (min(xs) - 1, max(xs) + 1) if len(row) > 1 else (xs[0] - 4, xs[0] + 1)
    for y, a, b in ((top - 4, left + 1, right - 1), (top - 2, left, right)):
        for x in range(a, b + 1):
            put(x, y, WRINKLE)
    side = len(row) == 1
    front = len(row) > 1 and row[0][1] == row[1][1]
    mid = xs[0] + 1 if side else round(center)
    if front:
        nose = [(mid - 1, top + 2), (mid, top + 2)]
    elif side:
        nose = [(mid, top + 1), (mid, top + 2)]
    else:
        nose = [(mid + 1, top + 2), (mid + 2, top + 2)]
    for x, y in nose:
        put(x, y, NOSE)
    if not stache:
        return
    y = top + 3
    if front:
        span, shade, mouth = (mid - 3, mid + 2), [mid - 3, mid + 2, mid - 1, mid], [mid - 1, mid]
    elif side:
        span, shade, mouth = (mid - 2, mid + 1), [mid - 2, mid], [mid]
    else:
        span, shade, mouth = (mid - 1, mid + 4), [mid - 1, mid + 1, mid + 2], [mid + 1, mid + 2]
    for yy in (y, y + 1):
        for x in range(span[0], span[1] + 1):
            put(x, yy, STACHE)
    for x in shade:
        put(x, y + 1, STACHE_SHADE)
    for x in mouth:
        put(x, y + 2, WRINKLE)


def drawn_face(put, kind, view, eyes):
    """Os rostos da tamer-looks/09 sobre os olhos de EYES; view é a linha (0 Frente, 2 Lado)."""
    center = sum(x for x, _ in eyes) / len(eyes)
    front, side = view == 0, view == 2
    for i, (x, top) in enumerate(eyes):
        inward = (1 if x < center else -1) if len(eyes) > 1 else -1
        out = -inward
        if kind == "iris":
            for y in range(top, top + 3):
                put(x, y, OUTLINE)
            put(x + inward, top, LIGHT)
            put(x + inward, top + 1, BROW)
            put(x + inward, top + 2, BROW_SHADE)
            put(x + inward, top - 1, OUTLINE)
            put(x, top - 1, OUTLINE)
        elif kind == "lashes":
            put(x, top, OUTLINE)
            put(x + out, top, OUTLINE)
            put(x, top + 1, BROW)
            put(x, top + 2, BROW_SHADE)
            put(x + inward, top + 1, LIGHT)
            put(x + inward, top + 2, KEY_130)
        elif kind == "angry":
            put(x, top + 1, OUTLINE)
            put(x, top + 2, OUTLINE)
            put(x + out, top - 2, BROW_SHADE)
            put(x, top - 2, BROW_SHADE)
            put(x, top - 1, KEY_40)
            put(x + inward, top - 1, KEY_40)
            put(x + inward, top, KEY_40)
        elif kind == "wink":
            if i == len(eyes) - 1 and len(eyes) > 1:
                put(x + out, top, OUTLINE)
                put(x, top + 1, OUTLINE)
                put(x + out, top + 2, OUTLINE)
            else:
                for y in range(top, top + 3):
                    put(x, y, OUTLINE)
                put(x + inward, top, LIGHT)
            for dx in (0, out):
                put(x + dx, top + 3, BLUSH)
    if kind == "glasses":
        glasses(put, eyes, front, side)
        for x, top in eyes:
            x -= 1 if side else 0
            put(x, top + 1, OUTLINE)
            put(x, top + 2, OUTLINE)
    top = eyes[0][1]
    mid = eyes[0][0] + 1 if side else round(center)
    mouth = [mid - 1, mid] if front else [mid] if side else [mid + 1, mid + 2]
    y = top + 4
    if kind == "angry":
        for x in mouth:
            put(x, y, MOUTH)
        put(mouth[0] - 1, y + 1 if front else y, MOUTH)
        if front:
            put(mouth[-1] + 1, y + 1, MOUTH)
    elif kind == "wink":
        for x in ([mouth[0] - 1, mouth[0]] if side else range(mouth[0] - 1, mouth[-1] + 2)):
            put(x, y, OUTLINE)
        for x in mouth:
            put(x, y + 1, TONGUE)
    else:
        for x in mouth:
            put(x, y, MOUTH)


def lens(put, left, right, top, glint):
    """Um aro de cantos redondos com as laterais em left e right e a lente clara por dentro."""
    for x in range(left + 1, right):
        put(x, top - 1, BROW_SHADE)
        put(x, top + 3, BROW_SHADE)
        for dy in range(3):
            put(x, top + dy, LENS)
    for dy in range(3):
        put(left, top + dy, BROW_SHADE)
        put(right, top + dy, BROW_SHADE)
    if glint:
        put(left + 1, top, GLINT)


def glasses(put, eyes, front, side):
    if side:
        x, top = eyes[0]
        for dy in range(-1, 4):
            put(x + 1, top + dy, BROW_SHADE)
        for dy in range(3):
            put(x, top + dy, LENS)
        for arm in range(x - 5, x + 1):
            put(arm, top - 1, BROW_SHADE)
        return
    (a, near_top), (b, far_top) = sorted(eyes)
    lens(put, a - 2, a + 2, near_top, True)
    if front:
        lens(put, b - 2, b + 2, far_top, True)
        for x in range(a + 3, b - 2):
            put(x, near_top, BROW_SHADE)
    else:
        lens(put, a + 2, b + 2, far_top, False)
        for x in range(a - 7, a - 2):
            put(x, near_top, BROW_SHADE)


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


def convert(images, is_body, key_of=None, waists=None):
    """As imagens nas cinzas-chave; devolve também a regra dos tons, para os quadros da corrida."""
    def underwear(pixel, y, waist=WAIST_ROW):
        return is_body and y >= waist and OUTLINE_MAX < brightness(pixel[:3]) <= UNDERWEAR_MAX

    def outline(pixel):
        return brightness(pixel[:3]) <= OUTLINE_MAX

    if key_of is None:
        key_of = tones(images, lambda pixel, y: outline(pixel) or underwear(pixel, y))
    result = []
    for index, image in enumerate(images):
        waist = waists[index] if waists else WAIST_ROW
        out = Image.new("RGBA", image.size)
        for y in range(image.height):
            for x in range(image.width):
                pixel = image.getpixel((x, y))
                if pixel[3] < 128:
                    continue
                if outline(pixel):
                    color = OUTLINE
                elif underwear(pixel, y, waist):
                    color = UNDERWEAR[0] if brightness(pixel[:3]) <= UNDERWEAR_SPLIT else UNDERWEAR[1]
                else:
                    gray = key_of(round(brightness(pixel[:3])))
                    color = (gray, gray, gray)
                out.putpixel((x, y), color + (255,))
        result.append(out)
    return result, key_of


def shifted(image, dx, dy):
    out = Image.new("RGBA", image.size)
    out.paste(image, (dx, dy), image)
    return out


def head_offset(pose, frame):
    """O deslocamento que leva a cabeça da pose parada à do quadro, pelo brilho de cada pixel."""
    points = [(x, y, brightness(pose.getpixel((x, y))[:3])) for y in HEAD_ROWS for x in range(CELL) if pose.getpixel((x, y))[3]]
    best = None
    for dy in range(-HEAD_SEARCH, HEAD_SEARCH + 1):
        for dx in range(-HEAD_SEARCH, HEAD_SEARCH + 1):
            error = 0
            for x, y, level in points:
                at = (x + dx, y + dy)
                pixel = frame.getpixel(at) if 0 <= at[0] < CELL and 0 <= at[1] < CELL else (0, 0, 0, 0)
                error += abs(brightness(pixel[:3]) - level) if pixel[3] else 255
            if best is None or error < best[0]:
                best = (error, dx, dy)
    return best[1], best[2]


def shirt_frame(shirt, body, dx, dy):
    """A camiseta da pose parada no quadro: deslocada com a cabeça, cortada no contorno do corpo, e a
    pele do tronco que sobra pintada no tom da camiseta (o claro, o médio e o escuro dela), só na
    largura que a camiseta tem em cada linha e até o fim da cueca."""
    moved = shifted(shirt, dx, dy)
    out = Image.new("RGBA", (CELL, CELL))
    for y in range(CELL):
        for x in range(CELL):
            if moved.getpixel((x, y))[3] and body.getpixel((x, y))[3]:
                out.putpixel((x, y), moved.getpixel((x, y)))
    counts = {}
    for pixel in (shirt.getpixel((x, y)) for y in range(CELL) for x in range(CELL)):
        if pixel[3] and pixel[:3] != OUTLINE:
            counts[pixel[0]] = counts.get(pixel[0], 0) + 1
    if not counts:
        return out
    main = max(counts, key=counts.get)
    darker = sorted((gray for gray in counts if gray < main), reverse=True)
    shades = {250: main, 230: main, 180: darker[0] if darker else main}
    for gray in (130, 80, 40):
        shades[gray] = darker[-1] if darker else main
    left, top, right, bottom = shirt.getbbox()
    briefs = [y for y in range(CELL) for x in range(CELL) if body.getpixel((x, y))[:3] in UNDERWEAR]
    last = min(bottom + dy, max(briefs) + 1) if briefs else bottom + dy
    for y in range(top + dy, last):
        # A largura da camiseta nessa linha da pose: o braço que sai dela fica de pele.
        row = [x for x in range(CELL) if shirt.getpixel((x, min(bottom - 1, y - dy)))[3]]
        if not row:
            continue
        for x in range(min(row) + dx - 1, max(row) + dx + 2):
            if not (0 <= x < CELL and 0 <= y < CELL) or out.getpixel((x, y))[3]:
                continue
            pixel = body.getpixel((x, y))
            if pixel[3] and pixel[0] == pixel[1] == pixel[2] and pixel[0] in shades:
                gray = shades[pixel[0]]
                out.putpixel((x, y), (gray, gray, gray, 255))
    return out


def shades_of(frames, lightest=False):
    """Os tons da peça: o mais usado, para a pele clara, e os mais escuros, para a sombra."""
    counts = {}
    for frame in frames:
        for y in range(CELL):
            for x in range(CELL):
                pixel = frame.getpixel((x, y))
                if pixel[3] and pixel[0] == pixel[1] == pixel[2] and pixel[0] in KEYS:
                    counts[pixel[0]] = counts.get(pixel[0], 0) + 1
    main = max(counts, key=counts.get)
    darker = sorted((gray for gray in counts if gray < main), reverse=True) or [main]
    return {250: main, 230: main, 180: main, 130: darker[0], 80: darker[-1], 40: darker[-1],
            UNDERWEAR[1]: main, UNDERWEAR[0]: darker[0]}


def bottom_pose(body, shades):
    """A parte de baixo na pose parada: o quadril na largura da cueca (a mão ao lado fica de fora) e,
    abaixo dela, os trechos das pernas que tocam a linha de cima, até o tornozelo."""
    out = Image.new("RGBA", (CELL, CELL))
    opaque = lambda x, y: body.getpixel((x, y))[3] > 0
    briefs = {}
    for y in range(CELL):
        row = [x for x in range(CELL) if body.getpixel((x, y))[:3] in UNDERWEAR]
        if row:
            briefs[y] = (min(row) - 1, max(row) + 1)
    if not briefs:
        return out
    last = body.getbbox()[3] - 1 - FEET_ROWS
    taken = {}
    for y in range(min(briefs), last + 1):
        if y in briefs:
            left, right = briefs[y]
            taken[y] = [x for x in range(left, right + 1) if opaque(x, y)]
            continue
        above = set(taken.get(y - 1, []))
        runs, run = [], []
        for x in range(CELL + 1):
            if x < CELL and opaque(x, y):
                run.append(x)
            elif run:
                runs.append(run)
                run = []
        taken[y] = [x for run in runs if above & set(range(run[0] - 1, run[-1] + 2)) for x in run]
    for y, xs in taken.items():
        for x in xs:
            pixel = body.getpixel((x, y))[:3]
            if pixel == OUTLINE:
                out.putpixel((x, y), OUTLINE + (255,))
            elif pixel in shades:
                gray = shades[pixel]
                out.putpixel((x, y), (gray, gray, gray, 255))
            elif pixel[0] == pixel[1] == pixel[2] and pixel[0] in shades:
                gray = shades[pixel[0]]
                out.putpixel((x, y), (gray, gray, gray, 255))
    return out


def feet_pose(body, frames):
    """O calçado na pose parada: as SHOE_ROWS últimas linhas do corpo (o pé), cada tom da pele no tom
    da peça mais perto, e o mais claro do pé no mais claro da peça (o tom mais usado é a lateral)."""
    out = Image.new("RGBA", (CELL, CELL))
    bottom = body.getbbox()[3]
    rows = range(bottom - SHOE_ROWS, bottom)
    used = {pixel[0] for frame in frames for pixel in frame.getdata() if pixel[3] and pixel[:3] != OUTLINE}
    foot = [body.getpixel((x, y))[0] for y in rows for x in range(CELL) if body.getpixel((x, y))[3] and body.getpixel((x, y))[:3] != OUTLINE]
    if not used or not foot:
        return out
    shades = {gray: min(used, key=lambda key: abs(key - gray)) for gray in KEYS}
    shades[max(foot)] = max(used)
    for y in rows:
        for x in range(CELL):
            pixel = body.getpixel((x, y))
            if not pixel[3]:
                continue
            if pixel[:3] == OUTLINE:
                out.putpixel((x, y), OUTLINE + (255,))
            elif pixel[0] == pixel[1] == pixel[2] and pixel[0] in shades:
                gray = shades[pixel[0]]
                out.putpixel((x, y), (gray, gray, gray, 255))
    return out


def dress_pose(dress_frames, offsets, body_frames, pose):
    """O vestido na pose parada, tirado da própria corrida: o quadro com mais vestido à mostra e as pernas
    mais juntas (DRESS_LEGS pixels de vestido valem 1 pixel a menos de largura das pernas abaixo da
    cintura), levado de volta pela cabeça; os buracos onde o braço passava na frente, sobre o corpo parado,
    ganham a cor do pixel de vestido mais perto na mesma linha, sem contar o contorno, e a cueca do corpo
    parado que ficaria à mostra, a do pixel de vestido mais perto."""
    def score(index):
        frame, (_, dy) = body_frames[index], offsets[index]
        xs = [x for y in range(WAIST_ROW + dy, CELL) for x in range(CELL) if frame.getpixel((x, y))[3]]
        width = max(xs) - min(xs) if xs else CELL
        count = sum(1 for pixel in dress_frames[index].getdata() if pixel[3])
        return count - DRESS_LEGS * width
    best = max(range(len(dress_frames)), key=score)
    dx, dy = offsets[best]
    out = shifted(dress_frames[best], -dx, -dy)
    for y in range(CELL):
        row = [(x, out.getpixel((x, y))) for x in range(CELL) if out.getpixel((x, y))[3]]
        if not row:
            continue
        cloth = [(x, pixel) for x, pixel in row if pixel[:3] != OUTLINE]
        for x in range(row[0][0], row[-1][0] + 1):
            if cloth and not out.getpixel((x, y))[3] and pose.getpixel((x, y))[3]:
                out.putpixel((x, y), min(cloth, key=lambda item: abs(item[0] - x))[1])
    cloth = [(x, y, out.getpixel((x, y))) for y in range(CELL) for x in range(CELL)
             if out.getpixel((x, y))[3] and out.getpixel((x, y))[:3] != OUTLINE]
    if cloth:
        for y in range(CELL):
            for x in range(CELL):
                if pose.getpixel((x, y))[:3] in UNDERWEAR and not out.getpixel((x, y))[3]:
                    near = min(cloth, key=lambda item: abs(item[0] - x) + abs(item[1] - y) * 2)
                    out.putpixel((x, y), near[2])
    return out


def breathe(image, head, torso, rigid=False):
    if rigid:
        return shifted(image, 0, head)
    out = Image.new("RGBA", image.size)
    out.alpha_composite(image.crop((0, TORSO_END + 1, CELL, CELL)), (0, TORSO_END + 1))
    out.alpha_composite(image.crop((0, HEAD_END + 1, CELL, TORSO_END + 1)), (0, HEAD_END + 1 + torso))
    out.alpha_composite(image.crop((0, 0, CELL, HEAD_END + 1)), (0, head))
    return out


def idle_sheet(images, drop, rigid=False):
    out = Image.new("RGBA", (CELL * len(IDLE_STEPS), CELL * len(DIRECTIONS)))
    for row, image in enumerate(images):
        for column, (head, torso) in enumerate(IDLE_STEPS):
            out.alpha_composite(breathe(image, head, torso, rigid), (column * CELL, row * CELL + drop))
    return out


def run_sheet(images, drop):
    out = Image.new("RGBA", (CELL * len(RUN_RISE), CELL * len(DIRECTIONS)))
    for row, image in enumerate(images):
        for column, rise in enumerate(RUN_RISE):
            out.alpha_composite(image, (column * CELL, row * CELL + drop - rise))
    return out


def fitted(frame, dy):
    """O quadro descido dy dentro da própria célula: o que passaria da borda de baixo (a sola do PixelLab,
    1 pixel abaixo do pé do corpo) vai para a última linha, em vez de vazar no quadro da linha de baixo."""
    out = Image.new("RGBA", (CELL, CELL))
    out.alpha_composite(frame, (0, dy))
    for y in range(CELL - dy, CELL):
        for x in range(CELL):
            pixel = frame.getpixel((x, y))
            if pixel[3]:
                out.putpixel((x, CELL - 1), pixel)
    return out


def frames_sheet(rows, drop):
    out = Image.new("RGBA", (CELL * len(rows[0]), CELL * len(DIRECTIONS)))
    for row, frames in enumerate(rows):
        for column, frame in enumerate(frames):
            out.alpha_composite(fitted(frame, drop), (column * CELL, row * CELL))
    return out


def save(images, folder, drop, run=None, run_drop=0, rigid=False):
    folder.mkdir(parents=True, exist_ok=True)
    idle_sheet(images, drop, rigid).save(folder / "idle.png")
    if run is None:
        run_sheet(images, drop).save(folder / "run.png")
    else:
        frames_sheet(run, run_drop).save(folder / "run.png")
    print("gravado", folder.relative_to(HERE))


def open_run_part(value):
    """As camadas de uma peça feita no PixelLab sobre a corrida, nas 5 linhas do jogo."""
    path, _, item = value.partition("#")
    with zipfile.ZipFile(path) as archive:
        name = next(name for name in archive.namelist() if name.startswith("items/") and name.endswith(".png") and item in name)
        sheet = Image.open(io.BytesIO(archive.read(name))).convert("RGBA")
    rows = []
    for direction in DIRECTIONS:
        row = SHEET_DIRECTIONS.index(direction)
        frames = []
        for column in range(sheet.width // RUN_CELL):
            cell = sheet.crop((column * RUN_CELL, row * RUN_CELL, (column + 1) * RUN_CELL, (row + 1) * RUN_CELL))
            padded = Image.new("RGBA", (CELL, CELL))
            padded.alpha_composite(cell, ((CELL - RUN_CELL) // 2, (CELL - RUN_CELL) // 2))
            frames.append(without_specks(padded, isolated=True))
        rows.append(frames)
    return rows


def open_rotations(path, keep_specks=False):
    """Uma peça avulsa do PixelLab (o zip de uma rotação só, -Rotations-, 8 quadros de 48 numa linha,
    na ordem S SE E NE N NW W SW), nas 5 linhas do jogo; com keep_specks, sem tirar os pixels soltos
    (os fios de um cabelo ralo)."""
    with zipfile.ZipFile(path) as archive:
        name = next(name for name in archive.namelist() if "-Rotations-" in name and name.endswith(".png"))
        sheet = Image.open(io.BytesIO(archive.read(name))).convert("RGBA")
    cells = [sheet.crop((SHEET_DIRECTIONS.index(d) * CELL, 0, (SHEET_DIRECTIONS.index(d) + 1) * CELL, CELL)) for d in DIRECTIONS]
    return cells if keep_specks else [without_specks(cell) for cell in cells]


def without_specks(image, isolated=False):
    """Sem os pixels soltos que o PixelLab deixa longe da peça: os grupos de até SPECK pixels; com
    isolated, os pixels a até SPECK_GAP um do outro contam como um grupo só, e só os grupos assim de até
    SPECK pixels saem (os pedaços de roupa entre os braços, na corrida, ficam)."""
    reach = SPECK_GAP if isolated else 1
    out = image.copy()
    seen = set()
    for start in ((x, y) for y in range(image.height) for x in range(image.width)):
        if start in seen or not image.getpixel(start)[3]:
            continue
        group, todo = [], [start]
        seen.add(start)
        while todo:
            x, y = todo.pop()
            group.append((x, y))
            for dx in range(-reach, reach + 1):
                for dy in range(-reach, reach + 1):
                    near = (x + dx, y + dy)
                    if near not in seen and 0 <= near[0] < image.width and 0 <= near[1] < image.height and image.getpixel(near)[3]:
                        seen.add(near)
                        todo.append(near)
        if len(group) <= SPECK:
            for pixel in group:
                out.putpixel(pixel, (0, 0, 0, 0))
    return out


def open_run(archive):
    rows = []
    for direction in DIRECTIONS:
        folder = f"Idle/animations/Running/{direction}/"
        names = sorted(name for name in archive.namelist() if name.startswith(folder) and name.endswith(".png"))
        frames = []
        for name in names:
            image = Image.open(io.BytesIO(archive.read(name))).convert("RGBA")
            padded = Image.new("RGBA", (CELL, CELL))
            padded.alpha_composite(image, ((CELL - image.width) // 2, (CELL - image.height) // 2))
            frames.append(padded)
        rows.append(frames)
    return open_layer(archive, "Idle/rotations"), rows


def main():
    args = sys.argv[1:]
    if not args:
        sys.exit(__doc__)
    if args[0] == "--short":
        hair_slug, hat_slug = args[1].split("=", 1)
        slope = option(args, "--slope")
        short_hair(hair_slug, hat_slug, CUT_SLOPE if slope is None else int(slope))
        return
    body_zip = option(args, "--body")
    run_zip = option(args, "--run")
    only = option(args, "--only")
    keep_specks = "--keep-specks" in args
    if keep_specks:
        args.remove("--keep-specks")
    rigid = "--rigid" in args
    if rigid:
        args.remove("--rigid")
    only = None if only is None else set(only.split(","))
    run_parts = {}
    while "--run-part" in args:
        slot, path = option(args, "--run-part").split("=", 1)
        run_parts[slot] = path
    loose = {}
    while "--layer" in args:
        slot, path = option(args, "--layer").split("=", 1)
        loose[slot] = path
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
        converted, body_tones = convert(body, True)
        run = None
        run_drop = 0
        if run_zip is not None:
            with zipfile.ZipFile(run_zip) as other:
                poses, raw = open_run(other)
            offsets = [[head_offset(pose, frame) for frame in frames] for pose, frames in zip(poses, raw)]
            run = [convert(frames, True, body_tones, [WAIST_ROW + dy for _, dy in row])[0] for frames, row in zip(raw, offsets)]
            run_drop = CELL - max(frame.getbbox()[3] for frames in raw for frame in frames)
        for slug in BODIES:
            if only is None:
                save(converted, HERE / "bodies" / slug, drop, run, run_drop)
        layers = {}
        layer_tones = {}
        for name, path in loose.items():
            layers[name], layer_tones[name] = convert(open_rotations(path, keep_specks), False)
        for slot in doll["slots"]:
            if slot["name"] in loose:
                continue
            if slot["name"] in targets:
                layers[slot["name"]], layer_tones[slot["name"]] = convert(open_layer(archive, f"layers/layers/{slot['variants'][0]['folder']}/base"), False)
            else:
                print("sem destino para o lugar", slot["name"])
        if "face" in targets:
            layers["face"] = face_images(targets["face"], converted) if targets["face"] in FACES else eyes()
        run_only = {}
        for name, value in run_parts.items():
            if name not in layers and name in targets:
                frames = open_run_part(value)
                flat, part_tones = convert([frame for row in frames for frame in row], False)
                width = len(frames[0])
                converted_rows = [flat[at:at + width] for at in range(0, len(flat), width)]
                run_only[name] = converted_rows
                if name == "headwear":
                    if run is None:
                        sys.exit("o chapéu precisa do --run, que acha a cabeça em cada quadro")
                    layers[name] = [shifted(row[HEADWEAR_FRAME], -offset[HEADWEAR_FRAME][0], -offset[HEADWEAR_FRAME][1])
                                    for row, offset in zip(converted_rows, offsets)]
                elif name == "feet":
                    layers[name] = [feet_pose(pose, flat) for pose in converted]
                elif name == "dress":
                    if run is None:
                        sys.exit("o vestido precisa do --run, que acha a cabeça e as pernas em cada quadro")
                    layers[name] = [dress_pose(row, offset, frames, pose)
                                    for row, offset, frames, pose in zip(converted_rows, offsets, run, converted)]
                else:
                    shades = shades_of(flat)
                    layers[name] = [bottom_pose(pose, shades) for pose in converted]
                layer_tones[name] = part_tones
        for name, images in layers.items():
            if only is not None and targets[name] not in only:
                continue
            part_run = None
            if run is not None and name == "headwear" and rigid:
                part_run = [[shifted(image, dx, dy) for dx, dy in row] for image, row in zip(images, offsets)]
            elif run is not None and name in run_only:
                part_run = run_only[name]
            elif run is not None and name in run_parts and name in loose:
                # O Parado avulso e a corrida do item têm tons próprios: a corrida fica igual à do item sozinho.
                frames = open_run_part(run_parts[name])
                flat, _ = convert([frame for row in frames for frame in row], False)
                part_run = [flat[at:at + len(frames[0])] for at in range(0, len(flat), len(frames[0]))]
            elif run is not None and name in run_parts:
                part_run = [convert(frames, False, layer_tones[name])[0] for frames in open_run_part(run_parts[name])]
            elif run is not None:
                part_run = []
                for image, frames, row in zip(images, run, offsets):
                    if name == "top":
                        part_run.append([shirt_frame(image, frame, dx, dy) for frame, (dx, dy) in zip(frames, row)])
                    else:
                        part_run.append([shifted(image, dx, dy) for dx, dy in row])
            save(images, HERE / "parts" / targets[name], drop, part_run, run_drop, name == "headwear")


def cut_under_hat(hair, hat, slope=CUT_SLOPE):
    """O cabelo de um quadro sem o que fica acima da linha de baixo do chapéu: em cada coluna do chapéu,
    a linha dele mais baixa; nas de fora, a da ponta mais perto, descendo CUT_SLOPE por coluna. O alto que
    sobra à mostra vira contorno."""
    out = hair.copy()
    bottoms = {}
    for x in range(CELL):
        rows = [y for y in range(CELL) if hat.getpixel((x, y))[3]]
        if rows:
            bottoms[x] = max(rows)
    if not bottoms:
        return out
    left, right = min(bottoms), max(bottoms)
    for x in range(CELL):
        if x in bottoms:
            cut = bottoms[x]
        elif x < left:
            cut = bottoms[left] + (left - x) * slope
        elif x > right:
            cut = bottoms[right] + (x - right) * slope
        else:
            continue
        cut = min(cut, CELL - 1)
        for y in range(cut + 1):
            out.putpixel((x, y), (0, 0, 0, 0))
        below = cut + 1
        if below < CELL and out.getpixel((x, below))[3] and hair.getpixel((x, cut))[3] and not hat.getpixel((x, cut))[3]:
            out.putpixel((x, below), OUTLINE + (255,))
    return out


def short_hair(hair_slug, hat_slug, slope=CUT_SLOPE):
    """As folhas _short do cabelo, cortadas quadro a quadro pelo chapéu já gravado em parts/: as do
    DEFAULT_SHORT_HAT valem para todo chapéu sem corte próprio; as dos outros levam o slug dele."""
    suffix = "_short" if hat_slug == DEFAULT_SHORT_HAT else f"_short_{hat_slug}"
    for anim in ("idle", "run"):
        hair = Image.open(HERE / "parts" / hair_slug / f"{anim}.png").convert("RGBA")
        hat = Image.open(HERE / "parts" / hat_slug / f"{anim}.png").convert("RGBA")
        out = Image.new("RGBA", hair.size)
        for top in range(0, hair.height, CELL):
            for left in range(0, hair.width, CELL):
                box = (left, top, left + CELL, top + CELL)
                out.alpha_composite(cut_under_hat(hair.crop(box), hat.crop(box), slope), (left, top))
        out.save(HERE / "parts" / hair_slug / f"{anim}{suffix}.png")
    print("gravado", f"parts/{hair_slug}/*{suffix}.png")


def option(args, name):
    if name not in args:
        return None
    at = args.index(name)
    value = args[at + 1]
    del args[at:at + 2]
    return value


if __name__ == "__main__":
    main()
