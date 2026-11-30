"""Monta as salas das Arenas com as folhas da ElvGames, todas com a mesma planta.

Uso: python make_arena_rooms.py <saída.sql> [pasta das prévias]

Cada sala é um salão com a parede de tijolos em cima, os estandartes, o tapete do Mestre
entre dois braseiros, as colunas dos lados, o campo de luta no meio, com o emblema e os
orbes nos cantos, e o capacho na porta. Os NPCs ficam para o dono pôr no F2
(.specs/arena-rooms/01-arena-rooms.md). O SQL cria salas novas, sem mexer nas que existem.
"""

import sys
from pathlib import Path

from PIL import Image

HERE = Path(__file__).parent
CELL = 16
WIDTH = 19
HEIGHT = 16
DOOR_X = WIDTH // 2
LAYERS = ["floor", "floor_detail", "wall", "wall_detail"]
PREVIEW_SCALE = 3
ROWS_PER_INSERT = 200

SHEET_PATHS = {
    "fdr_interior": "fdr/fdr_interior.png",
    "fdr_dungeon": "fdr/fdr_dungeon.png",
    "fdr_castle": "fdr/fdr_castle.png",
    "fdr_castle_props": "fdr/fdr_castle_props.png",
    "fd_dungeon": "fd/fd_dungeon.png",
}

# O tapete do Mestre (9 partes) e o capacho da porta, da folha Interior.
RUGS = {"red": ("fdr_interior", 0, 12), "dark": ("fdr_interior", 5, 12), "blue": ("fdr_interior", 10, 12)}
MAT = ("fdr_interior", 0, 15)
BRAZIER = ("fdr_castle_props", 5, 0, 1, 2)
ORBS = {"blue": ("fdr_dungeon", 5, 24, 1, 2), "red": ("fdr_dungeon", 6, 24, 1, 2), "green": ("fdr_dungeon", 7, 24, 1, 2)}

# A parede de cada tema: a folha, a coluna da esquerda das 3 da moldura, as linhas da
# parede (a primeira com o arremate de cima), a linha dos lados e a de baixo; `open_frame`
# na moldura sem o escuro por fora.
THEMES = [
    {
        "name": "Arena de Pedra", "sheet": "fdr_dungeon", "frame": (3, [2, 3], 4, 5),
        "floor": (5, 0), "field": (2, 0), "emblem": (5, 1),
        "banner": ("fdr_dungeon", 3, 12), "pillar": ("fdr_dungeon", 1, 10, 1, 2), "rug": "red", "orb": "blue",
    },
    {
        "name": "Arena de Tijolo", "sheet": "fdr_dungeon", "frame": (19, [2, 3], 4, 5),
        "floor": (21, 0), "field": (18, 0), "emblem": (21, 1),
        "banner": ("fdr_dungeon", 8, 12), "pillar": ("fdr_dungeon", 17, 10, 1, 2), "rug": "dark", "orb": "red",
    },
    {
        "name": "Arena do Castelo", "sheet": "fdr_castle", "frame": (3, [1, 2, 3], 4, 5), "open_frame": True,
        "floor": (1, 0), "field": (7, 0), "emblem": (10, 11),
        "banner": ("fdr_castle", 4, 12), "pillar": ("fdr_castle", 6, 2, 1, 3), "rug": "red", "orb": "green",
    },
    {
        "name": "Arena da Fortaleza", "sheet": "fdr_castle", "frame": (19, [1, 2, 3], 4, 5), "open_frame": True,
        "floor": (17, 0), "field": (23, 0), "emblem": (26, 11),
        "banner": ("fdr_castle", 4, 14), "pillar": ("fdr_castle", 22, 2, 1, 3), "rug": "blue", "orb": "blue",
    },
    {
        "name": "Arena Azul", "sheet": "fd_dungeon", "frame": (0, [1, 2], 3, 4),
        "floor": (4, 22), "field": (12, 22), "emblem": (21, 32),
        "banner": ("fdr_dungeon", 8, 12), "pillar": ("fdr_dungeon", 1, 10, 1, 2), "rug": "blue", "orb": "blue",
    },
    {
        "name": "Arena Rosa", "sheet": "fd_dungeon", "frame": (16, [1, 2], 3, 4),
        "floor": (23, 22), "field": (20, 22), "emblem": (21, 30),
        "banner": ("fdr_dungeon", 3, 12), "pillar": ("fdr_dungeon", 17, 10, 1, 2), "rug": "red", "orb": "red",
    },
    {
        "name": "Arena Lilás", "sheet": "fd_dungeon", "frame": (0, [7, 8], 9, 10),
        "floor": (12, 22), "field": (9, 23), "emblem": (21, 31),
        "banner": ("fdr_dungeon", 8, 12), "pillar": ("fdr_dungeon", 1, 10, 1, 2), "rug": "dark", "orb": "green",
    },
    {
        "name": "Arena Sombria", "sheet": "fd_dungeon", "frame": (16, [7, 8], 9, 10),
        "floor": (20, 23), "field": (17, 23), "emblem": (21, 32),
        "banner": ("fdr_dungeon", 8, 12), "pillar": ("fdr_dungeon", 17, 10, 1, 2), "rug": "dark", "orb": "red",
    },
]


def nine_slice(origin: tuple, dx: int, dy: int, w: int, h: int) -> tuple:
    def part(index: int, size: int) -> int:
        return 0 if index == 0 else 2 if index == size - 1 else 1

    return (origin[0] + part(dx, w), origin[1] + part(dy, h))


def build(theme: dict) -> tuple:
    """Os tiles {(camada, x, y): (folha, col, row)}, os objetos e os bloqueios."""
    sheet = theme["sheet"]
    col0, wall_rows, side_row, bottom_row = theme["frame"]
    walls = len(wall_rows)
    tiles = {}
    blocks = set()

    def frame_col(x: int) -> int:
        return col0 if x == 0 else col0 + 2 if x == WIDTH - 1 else col0 + 1

    for y in range(HEIGHT):
        for x in range(WIDTH):
            door = (x, y) == (DOOR_X, HEIGHT - 1)
            if y < walls:
                tiles[("wall", x, y)] = (sheet, frame_col(x), wall_rows[y])
                blocks.add((x, y))
                continue
            shell = not door and (y == HEIGHT - 1 or x in (0, WIDTH - 1))
            # A moldura do Castelo é vazada por fora: sem chão embaixo, ela não mostra o piso.
            if not (shell and theme.get("open_frame")):
                tiles[("floor", x, y)] = (sheet, *theme["floor"])
            if door:
                continue
            if y == HEIGHT - 1:
                tiles[("wall", x, y)] = (sheet, frame_col(x), bottom_row)
                blocks.add((x, y))
            elif x in (0, WIDTH - 1):
                tiles[("wall", x, y)] = (sheet, frame_col(x), side_row)
                blocks.add((x, y))

    top = walls
    # Os estandartes nas duas últimas linhas da parede.
    banner_sheet, banner_col, banner_row = theme["banner"]
    for x in (3, 6, WIDTH - 7, WIDTH - 4):
        for dy in range(2):
            tiles[("wall_detail", x, top - 2 + dy)] = (banner_sheet, banner_col, banner_row + dy)

    # O tapete do Mestre, 5 por 2, no meio de cima.
    rug_sheet, rug_col, rug_row = RUGS[theme["rug"]]
    for dy in range(2):
        for dx in range(5):
            at = nine_slice((rug_col, rug_row), dx, dy * 2, 5, 3)
            tiles[("floor_detail", DOOR_X - 2 + dx, top + dy)] = (rug_sheet, *at)

    # O campo de luta: as lajes do campo, com o emblema no meio.
    field_left, field_right = 4, WIDTH - 5
    field_top, field_bottom = top + 4, HEIGHT - 4
    for y in range(field_top, field_bottom + 1):
        for x in range(field_left, field_right + 1):
            tiles[("floor", x, y)] = (sheet, *theme["field"])
    tiles[("floor_detail", DOOR_X, (field_top + field_bottom) // 2)] = (sheet, *theme["emblem"])

    # O capacho da porta.
    mat_sheet, mat_col, mat_row = MAT
    for dx in range(3):
        tiles[("floor_detail", DOOR_X - 1 + dx, HEIGHT - 2)] = (mat_sheet, mat_col + dx, mat_row)

    objects = []

    def place(piece: tuple, x: int, y: int) -> None:
        piece_sheet, col, row, w, h = piece
        objects.append((x, y, piece_sheet, col, row, w, h))
        for dx in range(w):
            blocks.add((x + dx, y + h - 1))

    place(BRAZIER, DOOR_X - 4, top - 1)
    place(BRAZIER, DOOR_X + 4, top - 1)
    pillar = theme["pillar"]
    for y in range(top + 2, HEIGHT - 2, 4):
        place(pillar, 2, y - pillar[4] + 1)
        place(pillar, WIDTH - 3, y - pillar[4] + 1)
    orb = ORBS[theme["orb"]]
    for x in (field_left - 1, field_right + 1):
        for y in (field_top, field_bottom):
            place(orb, x, y - 1)
    return tiles, objects, blocks


def sql(rooms: list) -> str:
    lines = ["-- As salas das Arenas: make_arena_rooms.py (.specs/arena-rooms/01-arena-rooms.md)."]
    for theme, (tiles, objects, blocks) in rooms:
        name = theme["name"].replace("'", "''")
        lines.append("DO $$")
        lines.append("DECLARE room INTEGER;")
        lines.append("BEGIN")
        lines.append(
            f'INSERT INTO "ecobeasts"."interiors" ("name", "width", "height", "door_x", "door_y", "updated_at") '
            f"VALUES ('{name}', {WIDTH}, {HEIGHT}, {DOOR_X}, {HEIGHT - 1}, CURRENT_TIMESTAMP) RETURNING \"id\" INTO room;"
        )
        ordered = sorted(tiles.items(), key=lambda item: (LAYERS.index(item[0][0]), item[0][2], item[0][1]))
        rows = [f"(room, '{layer}', {x}, {y}, '{sheet}', {col}, {row})" for (layer, x, y), (sheet, col, row) in ordered]
        for start in range(0, len(rows), ROWS_PER_INSERT):
            lines.append('INSERT INTO "ecobeasts"."interior_tiles" ("interior_id", "layer", "x", "y", "sheet", "col", "row") VALUES')
            lines.append(",\n".join(rows[start:start + ROWS_PER_INSERT]) + ";")
        lines.append('INSERT INTO "ecobeasts"."interior_objects" ("interior_id", "x", "y", "sheet", "col", "row", "width", "height") VALUES')
        lines.append(",\n".join(f"(room, {x}, {y}, '{sheet}', {col}, {row}, {w}, {h})" for x, y, sheet, col, row, w, h in objects) + ";")
        lines.append('INSERT INTO "ecobeasts"."interior_blocks" ("interior_id", "x", "y") VALUES')
        lines.append(",\n".join(f"(room, {x}, {y})" for x, y in sorted(blocks, key=lambda cell: (cell[1], cell[0]))) + ";")
        lines.append("END $$;")
    return "\n".join(lines) + "\n"


def preview(tiles: dict, objects: list) -> Image.Image:
    sheets = {slug: Image.open(HERE / path).convert("RGBA") for slug, path in SHEET_PATHS.items()}
    out = Image.new("RGBA", (WIDTH * CELL, HEIGHT * CELL), (15, 35, 55, 255))

    def piece(sheet: str, col: int, row: int, w: int = 1, h: int = 1) -> Image.Image:
        return sheets[sheet].crop((col * CELL, row * CELL, (col + w) * CELL, (row + h) * CELL))

    for layer in ("floor", "floor_detail"):
        for (name, x, y), (sheet, col, row) in tiles.items():
            if name == layer:
                out.alpha_composite(piece(sheet, col, row), (x * CELL, y * CELL))
    items = []
    for (name, x, y), (sheet, col, row) in tiles.items():
        if name in ("wall", "wall_detail"):
            items.append(((y + 1) * CELL, LAYERS.index(name), piece(sheet, col, row), (x * CELL, y * CELL)))
    for x, y, sheet, col, row, w, h in objects:
        items.append(((y + h) * CELL, 4, piece(sheet, col, row, w, h), (x * CELL, y * CELL)))
    for _foot, _order, image, at in sorted(items, key=lambda item: (item[0], item[1])):
        out.alpha_composite(image, at)
    return out.resize((out.width * PREVIEW_SCALE, out.height * PREVIEW_SCALE), Image.NEAREST)


def main() -> None:
    if len(sys.argv) not in (2, 3):
        sys.exit("Uso: python make_arena_rooms.py <saída.sql> [pasta das prévias]")
    rooms = [(theme, build(theme)) for theme in THEMES]
    Path(sys.argv[1]).write_text(sql(rooms), encoding="utf-8")
    if len(sys.argv) == 3:
        folder = Path(sys.argv[2])
        folder.mkdir(parents=True, exist_ok=True)
        for index, (theme, (tiles, objects, _blocks)) in enumerate(rooms, start=1):
            preview(tiles, objects).save(folder / f"arena_{index}.png")


if __name__ == "__main__":
    main()
