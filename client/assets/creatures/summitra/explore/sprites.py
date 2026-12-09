"""Summitra: as folhas idle.png e walk.png. Uso: python sprites.py <pasta das prévias>

Com 1,40 m, ela tem 25 pixels de altura pela regra do mapa (creature-scale): 23 de desenho
e o contorno escuro por fora. A cabra adulta de olhos violeta e queixo erguido, com os
chifres longos em arco, a juba e a barba creme, a gola dourada com a gema lilás, as faixas
douradas nas patas e as pedras do anel flutuando em volta, com o brilho lilás.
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
    "V": (170, 90, 200),   # gema e olho violeta
    "e": (84, 44, 52),     # pupila
    "n": (204, 122, 120),  # focinho
    "E": (196, 120, 100),  # orelha por dentro
    "G": (226, 178, 84),   # ouro
    "g": (170, 120, 56),   # ouro na sombra
    "k": (72, 40, 40),     # casco
    "S": (176, 126, 140),  # pedra na luz
    "s": (120, 72, 96),    # pedra
}
OUTLINE = {"*": "K", "S": "q"}

HEAD_FRONT = [
    "..hhHH.....HHhh..",
    ".hH..HH...HH..Hh.",
    "hH....HTmTH....Hh",
    "H....TTTmTTT....H",
    "H.EETTTTTTTTTEE.H",
    ".hEETTVeTeVTTEEh.",
    "....TTTTTTTTT....",
    ".....tTTCTTt.....",
    "......tCnCt......",
    ".......cCc.......",
]
HEAD_SIDE = [
    "...hhHHHh....",
    ".hHH....HH...",
    "hH...TTmTH...",
    "H...TTTTTT...",
    "H..ETTTTTTT..",
    ".hEETTTTVeT..",
    "..EE.TTTTTTC.",
    ".....tTTTCCCn",
    "......tCCCc..",
    ".......cCc...",
]
HEAD_LOWER = [
    "..hhHH...HHh...",
    ".hH..HH.HH..H..",
    "hH...TTmTT...H.",
    "H...TTTmTTT..H.",
    "H.EETTTTTTTTE..",
    ".hEETTVeTTVeT..",
    "....TTTTTTTTTC.",
    ".....tTTTTCCCn.",
    "......tCCCCc...",
    ".......cCc.....",
]
HEADS = {
    "front": (HEAD_FRONT, 8, 8),
    "lower": (HEAD_LOWER, 10, 8),
    "side": (HEAD_SIDE, 12, 8),
    "upper": (recolored(HEAD_LOWER, "CcVenm", "TtTTTT"), 10, 8),
    "back": (recolored(HEAD_FRONT, "CcVenm", "TtTTTT"), 8, 8),
}
BODY_FRONT = [
    "...CCCCCCC...",
    "..CGGGVGGGC..",
    ".BCgCCCCCgCB.",
    "BbBCCCCCCCBbB",
    "bBBBcCCCcBBBb",
    "bBBBBcCcBBBBb",
    ".bBBBBBBBBBb.",
]
BODY_SIDE = [
    "............CCCC....",
    "..........GGCCCC....",
    ".TTTBBBBBBBBGVGCCC..",
    "TTBBBsBBBBBBBGCCCCC.",
    "BBBBBBBBsBBBBBCCCc..",
    "bBBBBBBBBBBBBBBcc...",
    ".bbbbbbbbbbbbbbb....",
]
BODY_LOWER = [
    "...........CCC....",
    ".........GGCCCC...",
    ".TTBBBBBBBGVGCCC..",
    "TBBBsBBBBBBGCCCCC.",
    "BBBBBBBsBBBBCCCc..",
    "bBBBBBBBBBBBBcc...",
    ".bbbbbbbbbbbbb....",
]
BODIES = {
    "front": (BODY_FRONT, 10, 18),
    "lower": (BODY_LOWER, 6, 18),
    "side": (BODY_SIDE, 4, 18),
    "upper": (recolored(BODY_LOWER, "CcVG", "BbBB"), 6, 18),
    "back": (recolored(BODY_FRONT, "CcVGg", "BbBBb"), 10, 18),
}
TAIL = [["CC.", "Ct.", ".t."], ["CC.", "Ct.", ".t."], [".CC", "Ct.", ".t."], ["CC.", "Ct.", ".t."]]
TAILS = {"lower": (3, 17), "side": (1, 17), "upper": (3, 17), "back": (15, 19)}
NEAR = ["BB", "Bs", "BB", "GG", "bB", "CC", "kk"]
FAR = ["b", "b", "b", "g", "b", "c", "k"]
LEGS = {
    "front": [(12, 0, NEAR, 0), (18, 3, NEAR, 0)],
    "back": [(12, 0, NEAR, 0), (18, 3, NEAR, 0)],
    "side": [(8, 3, FAR, 1), (19, 0, FAR, 1), (6, 0, NEAR, 1), (17, 3, NEAR, 1)],
    "lower": [(9, 3, FAR, 0.5), (18, 0, FAR, 0.5), (7, 0, NEAR, 0.5), (16, 3, NEAR, 0.5)],
    "upper": [(9, 3, FAR, 0.5), (18, 0, FAR, 0.5), (7, 0, NEAR, 0.5), (16, 3, NEAR, 0.5)],
}
STONE = ["Ss", "ss"]
SMALL = ["s"]
BOB = [STONE, ["..", *STONE], ["..", *STONE], STONE]
BOB_LATE = [BOB[2], BOB[3], BOB[0], BOB[1]]
BIT = [SMALL, [".", *SMALL], [".", *SMALL], SMALL]
BIT_LATE = [BIT[2], BIT[3], BIT[0], BIT[1]]
STONE_A = {"front": (3, 10), "lower": (5, 10), "side": (7, 10), "upper": (5, 10), "back": (3, 10)}
STONE_B = {"front": (27, 10), "lower": (27, 11), "side": (27, 10), "upper": (27, 11), "back": (27, 10)}
STONE_C = {"front": (4, 16), "lower": (3, 15), "side": (4, 15), "upper": (3, 15), "back": (4, 16)}
STONE_D = {"front": (27, 16), "lower": (28, 17), "side": (28, 16), "upper": (28, 17), "back": (27, 16)}
TRAITS = [
    {"frames": TAIL, "at": TAILS, "behind": ("lower", "side", "upper")},
    {"frames": BOB, "at": STONE_A, "walk": (0, 1, 2, 3, 0, 1)},
    {"frames": BOB_LATE, "at": STONE_B, "walk": (0, 1, 2, 3, 0, 1)},
    {"frames": BIT_LATE, "at": STONE_C, "walk": (0, 1, 2, 3, 0, 1)},
    {"frames": BIT, "at": STONE_D, "walk": (0, 1, 2, 3, 0, 1)},
]

if __name__ == "__main__":
    build(
        Path(__file__).parent,
        sys.argv[1],
        PALETTE,
        rig(HEADS, BODIES, LEGS, 24, TRAITS, idle_head=(0, 0, 1, 0), idle_body=(0, 0, 0, 0), walk_head=(1, 0, 0, 1, 0, 0), walk_body=(0, 0, 0, 0, 0, 0)),
        outline=OUTLINE,
    )
