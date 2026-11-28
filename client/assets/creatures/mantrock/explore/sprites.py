"""Mantrock: as folhas idle.png e walk.png. Uso: python sprites.py <pasta das prévias>

Com 0,90 m, ele tem 17 pixels de altura pela regra do mapa (creature-scale): 15 de desenho
e o contorno escuro por fora. A cabra jovem de patas finas, com os chifres curvados para
trás, as orelhas caídas, a gola de pelo creme, as pedras grudadas nas patas e duas pedras
flutuando em volta da cabeça, com o brilho lilás.
"""
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[5]
sys.path.insert(0, str(ROOT / ".claude/skills/creature-sprites/scripts"))

from spritekit import build, recolored, rig  # noqa: E402

PALETTE = {
    "K": (48, 24, 28),     # contorno
    "q": (178, 96, 204),   # brilho lilás em volta das pedras
    "H": (112, 64, 70),    # chifre
    "h": (176, 132, 128),  # chifre na luz
    "T": (216, 168, 144),  # pelo claro
    "t": (176, 124, 100),  # pelo claro na sombra
    "B": (150, 100, 84),   # pelo marrom
    "b": (104, 62, 56),    # pelo marrom na sombra
    "C": (242, 214, 186),  # creme
    "c": (214, 178, 150),  # creme na sombra
    "m": (222, 140, 230),  # marca lilás
    "V": (170, 90, 200),   # olho violeta
    "e": (60, 24, 60),     # pupila
    "n": (204, 122, 120),  # focinho
    "E": (196, 120, 100),  # orelha por dentro
    "k": (72, 40, 40),     # casco
    "S": (176, 126, 140),  # pedra na luz
    "s": (120, 72, 96),    # pedra
}
OUTLINE = {"*": "K", "S": "q"}

HEAD_FRONT = [
    "..hH.....Hh..",
    ".hHH.....HHh.",
    ".HH.TTmTT.HH.",
    "EEETTTmTTTEEE",
    ".EETVeTeVTEE.",
    "...tTTCTTt...",
    "....tCnCt....",
    ".....cCc.....",
]
HEAD_LOWER = [
    "..hH....Hh..",
    ".hHH....HHh.",
    ".HH.TTmT.H..",
    "EEETTTmTTTE.",
    ".EETTVeTVeT.",
    "...tTTTTCCC.",
    "....tTCCCn..",
    "......cCc...",
]
HEADS = {
    "front": (HEAD_FRONT, 10, 16),
    "lower": (HEAD_LOWER, 12, 16),
    "side": ([
        ".hHHh.....",
        "hH..HH....",
        "H..TTTm...",
        "..ETTTTT..",
        ".EETTTVeT.",
        ".E..TTTTCC",
        "....tTTCCn",
        ".....cCc..",
    ], 15, 16),
    "upper": (recolored(HEAD_LOWER, "CcVenm", "TtTtTT"), 12, 16),
    "back": (recolored(HEAD_FRONT, "CcVenm", "TtTtTT"), 10, 16),
}
BODY_FRONT = [
    "..CCCCC..",
    ".BCCCCCB.",
    "BbCCCCCbB",
    "bB.cCc.Bb",
]
BODY_LOWER = [
    ".......CCC..",
    ".TBBBBCCCCC.",
    "TBBsBBBCCCc.",
    "bBBBBBBBcc..",
    ".bbbbbbbb...",
]
BODY_SIDE = [
    "..........CCC.",
    ".TTBBBBBBCCCCC",
    "TBBBBsBBBBCCCc",
    "bBBBBBBBBBBcc.",
    ".bbbbbbbbbbb..",
]
BODIES = {
    "front": (BODY_FRONT, 12, 22),
    "lower": (BODY_LOWER, 7, 21),
    "side": (BODY_SIDE, 5, 21),
    "upper": (recolored(BODY_LOWER, "Cc", "Bb"), 7, 21),
    "back": (recolored(BODY_FRONT, "Cc", "Bb"), 12, 22),
}
TAIL = [["CT", ".t"], ["CT", ".t"], [".CT", "..t"], ["CT", ".t"]]
TAILS = {"lower": (5, 20), "side": (3, 20), "upper": (5, 20), "back": (15, 21)}
NEAR = ["BB", "Bs", "BB", "bB", "CC", "kk"]
FAR = ["b", "b", "b", "b", "c", "k"]
LEGS = {
    "front": [(13, 0, NEAR, 0), (17, 3, NEAR, 0)],
    "back": [(13, 0, NEAR, 0), (17, 3, NEAR, 0)],
    "side": [(9, 3, FAR, 1), (17, 0, FAR, 1), (7, 0, NEAR, 1), (15, 3, NEAR, 1)],
    "lower": [(11, 3, FAR, 0.5), (16, 0, FAR, 0.5), (8, 0, NEAR, 0.5), (14, 3, NEAR, 0.5)],
    "upper": [(11, 3, FAR, 0.5), (16, 0, FAR, 0.5), (8, 0, NEAR, 0.5), (14, 3, NEAR, 0.5)],
}
STONE = ["Ss", "ss"]
BOB = [STONE, ["..", *STONE], ["..", *STONE], STONE]
BOB_LATE = [BOB[2], BOB[3], BOB[0], BOB[1]]
STONE_A = {"front": (7, 22), "lower": (8, 16), "side": (10, 16), "upper": (8, 16), "back": (7, 22)}
STONE_B = {"front": (24, 21), "lower": (26, 18), "side": (27, 19), "upper": (26, 18), "back": (24, 21)}
TRAITS = [
    {"frames": TAIL, "at": TAILS, "behind": ("lower", "side", "upper")},
    {"frames": BOB, "at": STONE_A, "walk": (0, 1, 2, 3, 0, 1)},
    {"frames": BOB_LATE, "at": STONE_B, "walk": (0, 1, 2, 3, 0, 1)},
]

if __name__ == "__main__":
    build(
        Path(__file__).parent,
        sys.argv[1],
        PALETTE,
        rig(HEADS, BODIES, LEGS, 25, TRAITS, idle_head=(0, 0, 1, 0), idle_body=(0, 0, 0, 0), walk_head=(1, 0, 0, 1, 0, 0), walk_body=(0, 0, 0, 0, 0, 0)),
        outline=OUTLINE,
    )
