"""As lajes hexagonais do campo de luta das salas de Arena (.specs/arena-field/01-room-field.md).

Uso: python make_arena_field.py <saída.sql> [pasta das prévias]

Para cada tema do make_arena_rooms.py, grava slabs/<slug>.png: 5 quadros de 36×33, o
primeiro a junta (o hexágono 2 px maior, na cor do campo escurecida) e os outros 4 as lajes
de 32×29, deslocadas 2 px, com a luz nas arestas de cima, a sombra nas de baixo e as pintas
das outras cores do tile do campo. O SQL dá a cada sala o campo de 5×5 centrado no campo
de lajes da planta, e as prévias mostram a sala com o campo.
"""

import random
import sys
from collections import Counter
from pathlib import Path

from PIL import Image

import make_arena_rooms as rooms

HERE = Path(__file__).parent
SLUGS = ["stone", "brick", "castle", "fortress", "blue", "pink", "lilac", "dark"]
HEX_W, HEX_H = 32, 29
STEP_X, STEP_Y, ROW_SHIFT = 32, 21, 16
CORNERS = [(16, 0), (32, 8), (32, 21), (16, 29), (0, 21), (0, 8)]
GROW = 2
CELL_W, CELL_H = HEX_W + GROW * 2, HEX_H + GROW * 2
VARIANTS = [1.0, 0.95, 1.05, 0.98]
SPECKLES = 12
COLUMNS, ROWS = 5, 5


def inside(px: float, py: float) -> bool:
    """O centro do pixel dentro do hexágono de CORNERS (lados verticais em x 0 e 32)."""
    if px < 0 or px > HEX_W:
        return False
    slope = 8 / 16
    dx = abs(px - 16)
    return dx * slope <= py <= HEX_H - dx * slope


def hex_mask() -> set:
    return {(x, y) for y in range(HEX_H) for x in range(HEX_W) if inside(x + 0.5, y + 0.5)}


def grown(mask: set) -> set:
    out = set(mask)
    for _ in range(GROW):
        out |= {(x + dx, y + dy) for x, y in out for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1))}
    return out


def shade(color: tuple, k: float) -> tuple:
    return tuple(max(0, min(255, round(v * k))) for v in color[:3]) + (255,)


def field_tile(theme: dict) -> Image.Image:
    sheet = Image.open(HERE / rooms.SHEET_PATHS[theme["sheet"]]).convert("RGBA")
    col, row = theme["field"]
    return sheet.crop((col * 16, row * 16, col * 16 + 16, row * 16 + 16))


def slab_sheet(theme: dict, seed: int) -> Image.Image:
    tile = field_tile(theme)
    colors = [c for c, _ in Counter(p for p in tile.get_flattened_data() if p[3] == 255).most_common(5)]
    base = colors[0]
    others = colors[1:] or [shade(base, 0.85)]
    mask = hex_mask()
    out = Image.new("RGBA", (CELL_W * (len(VARIANTS) + 1), CELL_H))
    for x, y in grown(mask):
        out.putpixel((x + GROW, y + GROW), shade(base, 0.4))
    rnd = random.Random(seed)
    for index, k in enumerate(VARIANTS, start=1):
        tone = shade(base, k)
        left = CELL_W * index + GROW
        for x, y in mask:
            above, below = (x, y - 1) not in mask, (x, y + 1) not in mask
            side = (x - 1, y) not in mask or (x + 1, y) not in mask
            color = shade(tone, 1.22) if above else shade(tone, 0.72) if below else shade(tone, 0.85) if side and x > 16 else tone
            out.putpixel((left + x, GROW + y), color)
        inner = [(x, y) for x, y in mask if all((x + dx, y + dy) in mask for dx in (-2, 2) for dy in (-2, 2))]
        for x, y in rnd.sample(inner, SPECKLES):
            out.putpixel((left + x, GROW + y), shade(rnd.choice(others), k))
    return out


def board_size() -> tuple:
    return COLUMNS * STEP_X + ROW_SHIFT, (ROWS - 1) * STEP_Y + HEX_H


def field_origin(theme: dict) -> tuple:
    """O canto do tabuleiro, centrado no campo de lajes da planta (os quadrados 4 a 14)."""
    top = len(theme["frame"][1])
    field_top, field_bottom = top + 4, rooms.HEIGHT - 4
    width, height = board_size()
    x = (4 * 16 + (rooms.WIDTH - 4) * 16) // 2 - width // 2
    y = round((field_top + field_bottom + 1) * 16 / 2 - height / 2)
    rug_bottom, mat_top = (top + 2) * 16, (rooms.HEIGHT - 2) * 16
    assert rug_bottom <= y and y + height <= mat_top, theme["name"]
    assert 4 * 16 <= x and x + width <= (rooms.WIDTH - 4) * 16, theme["name"]
    return x, y


def cell_origin(column: int, row: int, origin: tuple) -> tuple:
    return origin[0] + column * STEP_X + (ROW_SHIFT if row % 2 else 0), origin[1] + row * STEP_Y


def variant(column: int, row: int) -> int:
    """A mesma conta do BoardView: a laje de cada hexágono pela posição."""
    return (column * 7 + row * 13) % len(VARIANTS)


def preview(theme: dict, slabs: Image.Image) -> Image.Image:
    tiles, objects, _ = rooms.build(theme)
    room = rooms.preview(tiles, objects)
    room = room.resize((room.width // rooms.PREVIEW_SCALE, room.height // rooms.PREVIEW_SCALE), Image.NEAREST)
    origin = field_origin(theme)
    joint = slabs.crop((0, 0, CELL_W, CELL_H))
    cells = [(c, r) for r in range(ROWS) for c in range(COLUMNS)]
    for column, row in cells:
        x, y = cell_origin(column, row, origin)
        room.alpha_composite(joint, (x - GROW, y - GROW))
    for column, row in cells:
        x, y = cell_origin(column, row, origin)
        left = CELL_W * (variant(column, row) + 1)
        room.alpha_composite(slabs.crop((left, 0, left + CELL_W, CELL_H)), (x - GROW, y - GROW))
    return room.resize((room.width * 3, room.height * 3), Image.NEAREST)


def sql() -> str:
    lines = [
        "-- O campo de luta das 8 salas de Arena: make_arena_field.py (.specs/arena-field/01-room-field.md).",
        "-- Cada sala é achada pelo tile do campo no meio dela, e não pelo nome, que o dono troca no F2.",
    ]
    for theme, slug in zip(rooms.THEMES, SLUGS):
        x, y = field_origin(theme)
        col, row = theme["field"]
        middle = (len(theme["frame"][1]) + 4 + rooms.HEIGHT - 4) // 2
        lines.append(
            f'UPDATE "ecobeasts"."interiors" i SET "field_columns" = {COLUMNS}, "field_rows" = {ROWS}, '
            f"\"field_x\" = {x}, \"field_y\" = {y}, \"field_slab\" = '{slug}' "
            f'WHERE i."width" = {rooms.WIDTH} AND i."height" = {rooms.HEIGHT} AND EXISTS ('
            f'SELECT 1 FROM "ecobeasts"."interior_tiles" t WHERE t."interior_id" = i."id" '
            f"AND t.\"layer\" = 'floor' AND t.\"x\" = {rooms.DOOR_X} AND t.\"y\" = {middle} "
            f"AND t.\"sheet\" = '{theme['sheet']}' AND t.\"col\" = {col} AND t.\"row\" = {row});"
        )
    return "\n".join(lines) + "\n"


def main() -> None:
    if len(sys.argv) not in (2, 3):
        sys.exit("Uso: python make_arena_field.py <saída.sql> [pasta das prévias]")
    folder = HERE / "slabs"
    folder.mkdir(exist_ok=True)
    previews = Path(sys.argv[2]) if len(sys.argv) == 3 else None
    if previews:
        previews.mkdir(parents=True, exist_ok=True)
    for index, (theme, slug) in enumerate(zip(rooms.THEMES, SLUGS)):
        slabs = slab_sheet(theme, index)
        slabs.save(folder / f"{slug}.png")
        if previews:
            preview(theme, slabs).save(previews / f"field_{slug}.png")
    Path(sys.argv[1]).write_text(sql(), encoding="utf-8")


if __name__ == "__main__":
    main()
