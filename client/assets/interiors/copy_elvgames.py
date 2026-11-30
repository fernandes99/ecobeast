"""Copia as folhas de interior dos pacotes da ElvGames para as salas, sem mudar os pixels.

Uso: python copy_elvgames.py <pasta ElvGames do pacote>

Traz as folhas de dentro de casa, de masmorra, de castelo, de caverna, de laboratório, de
ferreiro e de sonho do Fantasy Dreamland Reborn (`fdr/`) e do Fantasy Dreamland (`fd/`)
(.specs/arena-rooms/01-arena-rooms.md). As de fora (cidade, vila, floresta, Halloween e
Natal) e os quadros de animação ficam de fora.
"""

import shutil
import sys
from pathlib import Path

HERE = Path(__file__).parent
REBORN = "Fantasy Dreamland Reborn/Tilesets"
CLASSIC = "Fantasy Dreamland/Tilesets"

# slug -> (arquivo no pacote, destino)
SHEETS = {
    "fdr_interior": (f"{REBORN}/Interior/Sprites/FDR_Interior.png", "fdr/fdr_interior.png"),
    "fdr_dungeon": (f"{REBORN}/Dungeon/Sprites/FDR_Dungeon.png", "fdr/fdr_dungeon.png"),
    "fdr_castle": (f"{REBORN}/Castle/Sprites/FDR_Castle_Tiles.png", "fdr/fdr_castle.png"),
    "fdr_castle_props": (f"{REBORN}/Castle/Sprites/FDR_Castle_Props.png", "fdr/fdr_castle_props.png"),
    "fdr_lab": (f"{REBORN}/Laboratory/Sprites/FDR_Laboratory_Tiles.png", "fdr/fdr_lab.png"),
    "fdr_blacksmith": (f"{REBORN}/Blacksmith Workshop/Sprites/FDR_Blacksmith.png", "fdr/fdr_blacksmith.png"),
    "fdr_caves": (f"{REBORN}/Caves/Sprites/FDR_Caves.png", "fdr/fdr_caves.png"),
    "fd_interior": (f"{CLASSIC}/Interior/u_fd_interior.png", "fd/fd_interior.png"),
    "fd_dungeon": (f"{CLASSIC}/Dungeon/FD_Dungeon.png", "fd/fd_dungeon.png"),
    "fd_dungeon_doors": (f"{CLASSIC}/Dungeon/FD_Dungeon_Doors.png", "fd/fd_dungeon_doors.png"),
    "fd_castle": (f"{CLASSIC}/Castle/FD_Castle.png", "fd/fd_castle.png"),
    "fd_caves": (f"{CLASSIC}/Caves/FD_Caves.png", "fd/fd_caves.png"),
    "fd_dreams": (f"{CLASSIC}/Dreams/FD_Dreams.png", "fd/fd_dreams.png"),
    "fd_dreams_doors": (f"{CLASSIC}/Dreams/FD_Dreams_Doors.png", "fd/fd_dreams_doors.png"),
}


def main() -> None:
    if len(sys.argv) != 2:
        sys.exit("Uso: python copy_elvgames.py <pasta ElvGames do pacote>")
    root = Path(sys.argv[1])
    for source, target in SHEETS.values():
        out = HERE / target
        out.parent.mkdir(exist_ok=True)
        shutil.copyfile(root / source, out)
        print(target)


if __name__ == "__main__":
    main()
