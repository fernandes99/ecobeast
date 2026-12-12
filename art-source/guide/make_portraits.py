"""Reduz os bustos da Lupa para client/assets/characters/lupa/ (tutorial/01).

Cada pixel da arte do bust_neutra tem 4 px; a saída usa 1 pixel a cada 8 px (2 pixels da arte),
mostrada a 2 pixels de tela por pixel. As outras expressões foram desenhadas em outra escala:
SCALE e ANCHOR (o canto de cima à esquerda dos óculos, achado casando essa região com a do
bust_neutra) põem o rosto de todas no mesmo lugar, para o busto não pular ao trocar.

Rode da raiz do repositório: python art-source/guide/make_portraits.py
"""

from pathlib import Path

import numpy as np
from PIL import Image

HERE = Path(__file__).resolve().parent
OUT = HERE.parent.parent / "client" / "assets" / "characters" / "lupa"
STEP = 8
ALPHA_CUT = 128

# (fonte, saída, quanto a fonte cresce para o rosto ficar do tamanho do bust_neutra, canto dos óculos na fonte)
BUSTS = [
    ("bust_neutra", "neutral", 1.00, (540, 330)),
    ("bust_animada", "happy", 0.98, (528, 315)),
    ("bust_explicando", "explaining", 1.10, (529, 296)),
    ("bust_curiosa", "curious", 1.00, (511, 336)),
    ("bust_surpresa", "surprised", 1.07, (579, 321)),
]
REF_ANCHOR = np.array(BUSTS[0][3], float)


def load(name: str) -> np.ndarray:
    pixels = np.array(Image.open(HERE / f"{name}.webp").convert("RGBA"))
    pixels[..., 3] = np.where(pixels[..., 3] >= ALPHA_CUT, 255, 0)
    pixels[pixels[..., 3] == 0] = 0
    return pixels


def to_ref(point: np.ndarray, scale: float, anchor: tuple[int, int]) -> np.ndarray:
    return REF_ANCHOR + (point - np.array(anchor, float)) * scale


def bounds(busts: list) -> tuple[float, float, float, float]:
    left, top, right, bottom = np.inf, np.inf, -np.inf, np.inf
    for pixels, _, scale, anchor in busts:
        ys, xs = np.nonzero(pixels[..., 3])
        lo = to_ref(np.array([xs.min(), ys.min()], float), scale, anchor)
        hi = to_ref(np.array([xs.max() + 1, ys.max() + 1], float), scale, anchor)
        edge = to_ref(np.array([0, pixels.shape[0]], float), scale, anchor)
        left, top, right = min(left, lo[0]), min(top, lo[1]), max(right, hi[0])
        # A base é a beira de baixo mais alta, para nenhum busto terminar antes dela.
        bottom = min(bottom, edge[1] - 1)
    return left, top, right, bottom


def reduce(pixels: np.ndarray, scale: float, anchor: tuple[int, int], origin: np.ndarray, size: tuple[int, int]) -> Image.Image:
    width, height = size
    ref_x = origin[0] + (np.arange(width) + 0.5) * STEP
    ref_y = origin[1] + (np.arange(height) + 0.5) * STEP
    src_x = np.floor(anchor[0] + (ref_x - REF_ANCHOR[0]) / scale).astype(int)
    src_y = np.floor(anchor[1] + (ref_y - REF_ANCHOR[1]) / scale).astype(int)
    inside_x = (src_x >= 0) & (src_x < pixels.shape[1])
    inside_y = (src_y >= 0) & (src_y < pixels.shape[0])
    out = pixels[np.clip(src_y, 0, pixels.shape[0] - 1)][:, np.clip(src_x, 0, pixels.shape[1] - 1)].copy()
    out[~inside_y, :] = 0
    out[:, ~inside_x] = 0
    return Image.fromarray(out, "RGBA")


def main() -> None:
    busts = [(load(src), out, scale, anchor) for src, out, scale, anchor in BUSTS]
    left, top, right, bottom = bounds(busts)
    width = int(np.ceil((right - left) / STEP))
    height = int(np.floor((bottom - top) / STEP))
    origin = np.array([left, bottom - height * STEP])
    OUT.mkdir(parents=True, exist_ok=True)
    for pixels, out, scale, anchor in busts:
        reduce(pixels, scale, anchor, origin, (width, height)).save(OUT / f"{out}.png", optimize=True)
        print(f"{out}.png {width}x{height}")


if __name__ == "__main__":
    main()
