"""Recorta os ícones da HUD da folha do dono (hub-start/12) para client/assets/ui/hud_icons/.

Desde a hub-start/13, lê a mesma folha em 1536 × 1024 (`atlas.png`, tirada do protótipo do
Figma), no lugar da `sheet.webp` de 1125 × 750.

Cada ícone é o pedaço conectado do alfa que passa pelo ponto dado, junto com os pedaços que ficam
inteiros dentro da caixa dele (o lacre do pergaminho). Rode na raiz do repositório.
"""

import sys
from collections import deque
from pathlib import Path

import numpy as np
from PIL import Image

ICONS = {
    "gear": (116, 75),
    "scroll": (273, 75),
    "map": (430, 340),
    "chest": (744, 75),
    "coin": (116, 212),
    "swords": (881, 335),
    "tab_shop": (409, 701),
    "tab_refuge": (1137, 209),
    "tab_home": (257, 705),
    "tab_team": (429, 468),
    "tab_bag": (583, 78),
    "phase_morning": (249, 582),
    "phase_afternoon": (95, 580),
    "phase_dusk": (415, 580),
    "phase_night": (577, 580),
}
ALPHA_MIN = 12


def components(mask: np.ndarray) -> np.ndarray:
    labels = np.zeros(mask.shape, int)
    height, width = mask.shape
    count = 0
    for y, x in zip(*np.nonzero(mask)):
        if labels[y, x]:
            continue
        count += 1
        labels[y, x] = count
        queue = deque([(y, x)])
        while queue:
            cy, cx = queue.popleft()
            for ny in (cy - 1, cy, cy + 1):
                for nx in (cx - 1, cx, cx + 1):
                    if 0 <= ny < height and 0 <= nx < width and mask[ny, nx] and not labels[ny, nx]:
                        labels[ny, nx] = count
                        queue.append((ny, nx))
    return labels


def main() -> int:
    root = Path(__file__).resolve().parents[2]
    pixels = np.array(Image.open(Path(__file__).with_name("atlas.png")).convert("RGBA"))
    labels = components(pixels[:, :, 3] > ALPHA_MIN)
    out = root / "client" / "assets" / "ui" / "hud_icons"
    out.mkdir(parents=True, exist_ok=True)
    for name, (x, y) in ICONS.items():
        label = labels[y, x]
        ys, xs = np.nonzero(labels == label)
        y0, y1, x0, x1 = ys.min(), ys.max() + 1, xs.min(), xs.max() + 1
        box = labels[y0:y1, x0:x1]
        keep = box == label
        for other in np.unique(box):
            if other and other != label:
                oy, ox = np.nonzero(labels == other)
                if oy.min() >= y0 and oy.max() < y1 and ox.min() >= x0 and ox.max() < x1:
                    keep |= box == other
        crop = pixels[y0:y1, x0:x1].copy()
        crop[~keep] = 0
        Image.fromarray(crop).save(out / f"{name}.png")
        print(name, crop.shape[1], "x", crop.shape[0])
    return 0


if __name__ == "__main__":
    sys.exit(main())
