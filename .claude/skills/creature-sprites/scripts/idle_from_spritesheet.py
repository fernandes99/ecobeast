"""O idle da luta (board-battle/24 e 40) a partir de um zip do PixelLab.

Uso, na raiz do repositório:
python -I .claude/skills/creature-sprites/scripts/idle_from_spritesheet.py <slug> <zip>

O zip pode vir em dois formatos do PixelLab:

- a folha só (`<nome>.png`) com um `<nome>.json` das linhas (board-battle/24);
- as pastas (`<nome>/animations/<animação>/<direção>/frame_NNN.png` e
  `<nome>/rotations/<direção>.png`), com um `metadata.json` (board-battle/40). Aqui, o
  `art-source/<slug>/battle.json` troca a fonte de uma vista, como no
  `battle_sheets.py`: {"idle": {"north": "rotation"}} usa a imagem parada.

O script tira as 5 vistas do idle (south, north, south-east, east e north-east,
board-battle/17) e escreve só o `client/assets/creatures/<slug>/battle/idle.png`, na
célula do `walk.png` que já existe: o desenho fica centrado no pivô do PixelLab, com os
pés na linha dos pés do walk. Serve para quando chega só o idle; com o zip completo, use
o `battle_sheets.py`.
"""
import json
import sys
import zipfile
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))

from battle_sheets import Problem, load_sources, pick  # noqa: E402
from spritekit import read_png_bytes, write_png  # noqa: E402

ROOT = Path(__file__).resolve().parents[4]
DIRECTIONS = ("south", "north", "south-east", "east", "north-east")


def alpha(rows, x, y):
    return rows[y][x * 4 + 3]


def feet_line(width, height, rows, cell):
    """A linha mais baixa com algum pixel, em qualquer célula: a mesma conta do jogo."""
    lines = [y % cell for y in range(height) if any(alpha(rows, x, y) for x in range(width))]
    if not lines:
        raise Problem("o walk.png está vazio")
    return max(lines)


def sheet_frames(archive, meta_name):
    """{direção: [quadros]} da folha única, cada quadro uma lista de linhas de pixels."""
    meta = json.loads(archive.read(meta_name))["spritesheet"]
    source = meta["cell_size"]["width"]
    _, _, sheet = read_png_bytes(archive.read(meta["path"]))
    idle_rows = {
        row["direction"]: row
        for row in meta["rows"]
        if row["type"] == "animation" and "idle" in row.get("animation", "").lower()
    }
    missing = [d for d in DIRECTIONS if d not in idle_rows]
    if missing:
        raise Problem("falta o idle %s" % ", ".join(missing))
    frames_of = {}
    for direction in DIRECTIONS:
        info = idle_rows[direction]
        frames_of[direction] = [
            [sheet[info["row"] * source + y][frame * source * 4:(frame + 1) * source * 4] for y in range(source)]
            for frame in range(info["frame_count"])
        ]
    return source, frames_of


def folder_frames(archive, overrides):
    """{direção: [quadros]} do zip de pastas, com as trocas do battle.json."""
    animations, rotations = load_sources(archive)
    frames_of = {}
    source = None
    for direction in DIRECTIONS:
        frames = []
        for name in pick("idle", direction, animations, rotations, overrides):
            width, height, rows = read_png_bytes(archive.read(name))
            if width != height or (source is not None and width != source):
                raise Problem("%s tem %d × %d, fora do tamanho dos outros quadros" % (name, width, height))
            source = width
            frames.append(rows)
        frames_of[direction] = frames
    return source, frames_of


def build(slug, zip_path):
    archive = zipfile.ZipFile(zip_path)
    sheet_meta = next(
        (n for n in archive.namelist() if n.endswith(".json") and not n.endswith("metadata.json")), None
    )
    if sheet_meta is not None:
        source, frames_of = sheet_frames(archive, sheet_meta)
    else:
        overrides_path = ROOT / "art-source" / slug / "battle.json"
        overrides = json.loads(overrides_path.read_text(encoding="utf-8")) if overrides_path.exists() else {}
        source, frames_of = folder_frames(archive, overrides)

    out = ROOT / "client/assets/creatures" / slug / "battle"
    walk_width, walk_height, walk_rows = read_png_bytes((out / "walk.png").read_bytes())
    cell = walk_height // 3 if walk_height % 3 == 0 and walk_height // 3 <= walk_width else walk_height // 5
    feet = feet_line(walk_width, walk_height, walk_rows, cell)

    bottom = 0
    for frames in frames_of.values():
        for frame in frames:
            for y, line in enumerate(frame):
                if any(line[x * 4 + 3] for x in range(source)):
                    bottom = max(bottom, y)
    left = source // 2 - cell // 2
    top = bottom - feet

    lines = []
    for direction in DIRECTIONS:
        cropped = []
        for index, frame in enumerate(frames_of[direction]):
            cells = []
            for y, line in enumerate(frame):
                inside = top <= y < top + cell
                for x in range(source):
                    if line[x * 4 + 3] and not (inside and left <= x < left + cell):
                        raise Problem("o idle %s, quadro %d, passa da célula de %d" % (direction, index, cell))
                if inside:
                    cells.append(line[left * 4:(left + cell) * 4])
            if top < 0:
                cells = [bytes(cell * 4)] * -top + cells
            cells += [bytes(cell * 4)] * (cell - len(cells))
            cropped.append(cells)
        lines.append(cropped)

    columns = max(len(frames) for frames in lines)
    rows = []
    for frames in lines:
        for y in range(cell):
            rows.append(b"".join(frame[y] for frame in frames) + bytes((columns - len(frames)) * cell * 4))
    write_png(out / "idle.png", cell * columns, cell * len(lines), rows)
    return out / "idle.png", {"cell": cell, "feet": feet, "idle": {d: len(frames_of[d]) for d in DIRECTIONS}}


def main():
    if len(sys.argv) != 3:
        sys.exit(__doc__)
    try:
        path, meta = build(sys.argv[1], sys.argv[2])
    except Problem as problem:
        print("FALHA:", problem)
        sys.exit(1)
    print("idle em", path)
    print(json.dumps(meta))


if __name__ == "__main__":
    main()
