"""Reduz os bustos dos NPCs para client/assets/characters/busts/ (npc-busts/01).

Cada busto é uma pasta art-source/busts/<busto>/ com neutral, doubt e happy (png, webp ou jpg).
As 3 são alinhadas pelo meio de baixo, cortadas pelo mesmo retângulo e reduzidas na mesma
escala, num múltiplo do pixel da arte, para a altura ficar perto da do busto da Lupa.

Rode da raiz do repositório: python art-source/busts/make_busts.py [busto ...]
"""

import sys
from pathlib import Path

import numpy as np
from PIL import Image

HERE = Path(__file__).resolve().parent
OUT = HERE.parent.parent / "client" / "assets" / "characters" / "busts"
EXPRESSIONS = ("neutral", "doubt", "happy")
EXTENSIONS = (".png", ".webp", ".jpg", ".jpeg")
TARGET_HEIGHT = 154
ALPHA_CUT = 128
MAX_PIXEL = 16


def find(folder: Path, expression: str) -> Path | None:
    for extension in EXTENSIONS:
        path = folder / f"{expression}{extension}"
        if path.exists():
            return path
    return None


def load(path: Path) -> np.ndarray:
    pixels = np.array(Image.open(path).convert("RGBA"))
    if pixels[..., 3].min() == 255:
        print(f"  aviso: {path.name} não tem fundo transparente")
    pixels[..., 3] = np.where(pixels[..., 3] >= ALPHA_CUT, 255, 0)
    pixels[pixels[..., 3] == 0] = 0
    return pixels


def pixel_size(pixels: np.ndarray) -> int:
    """O maior lado em que as bordas de cor caem quase todas numa mesma coluna (e linha) do grid."""
    rgb = pixels[..., :3].astype(int)
    found = []
    for axis in (1, 0):
        edges = np.abs(np.diff(rgb, axis=axis)).sum(axis=2).sum(axis=1 - axis).astype(float)
        best = 1
        for size in range(2, MAX_PIXEL + 1):
            folded = np.bincount(np.arange(edges.size) % size, weights=edges, minlength=size)
            if folded.max() >= 0.6 * folded.sum():
                best = size
        found.append(best)
    return min(found)


def on_canvas(pixels: np.ndarray, size: tuple[int, int]) -> np.ndarray:
    height, width = size
    canvas = np.zeros((height, width, 4), np.uint8)
    top = height - pixels.shape[0]
    left = (width - pixels.shape[1]) // 2
    canvas[top:, left:left + pixels.shape[1]] = pixels
    return canvas


def make(folder: Path) -> None:
    paths = {expression: find(folder, expression) for expression in EXPRESSIONS}
    if paths["neutral"] is None:
        print(f"{folder.name}: falta o neutral, pulado")
        return
    images = {expression: load(path) for expression, path in paths.items() if path is not None}
    size = (max(p.shape[0] for p in images.values()), max(p.shape[1] for p in images.values()))
    images = {expression: on_canvas(p, size) for expression, p in images.items()}
    filled = np.zeros(size, bool)
    for pixels in images.values():
        filled |= pixels[..., 3] > 0
    ys, xs = np.nonzero(filled)
    grid = pixel_size(images["neutral"])
    height = ys.max() + 1 - ys.min()
    step = grid * max(1, round(height / (grid * TARGET_HEIGHT)))
    # O corte começa no grid da arte, para cada amostra cair no meio de um pixel dela.
    top = ys.min() // grid * grid
    left = xs.min() // grid * grid
    rows = np.arange(top + step // 2, ys.max() + 1, step)
    cols = np.arange(left + step // 2, xs.max() + 1, step)
    out = OUT / folder.name
    out.mkdir(parents=True, exist_ok=True)
    for expression, pixels in images.items():
        reduced = pixels[rows][:, cols]
        Image.fromarray(reduced, "RGBA").save(out / f"{expression}.png")
    missing = [e for e in EXPRESSIONS if e not in images]
    note = f", sem {', '.join(missing)}" if missing else ""
    print(f"{folder.name}: pixel da arte {grid} px, passo {step}, {len(cols)}x{len(rows)}{note}")


def main() -> None:
    wanted = set(sys.argv[1:])
    for folder in sorted(p for p in HERE.iterdir() if p.is_dir()):
        if not wanted or folder.name in wanted:
            make(folder)


if __name__ == "__main__":
    main()
