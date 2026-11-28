"""Kidzen: as folhas idle.png e walk.png. Uso: python sprites.py <pasta das prévias>

Com 0,50 m, ele tem 11 pixels de altura pela regra do mapa (creature-scale): 9 de desenho
e o contorno escuro por fora. O cabrito de cabeça grande, com os chifres em botão, as
orelhas caídas para os lados e a marca lilás na testa; uma pedrinha flutua ao lado dele.
"""
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[5]
sys.path.insert(0, str(ROOT / ".claude/skills/creature-sprites/scripts"))

from spritekit import build, recolored, rig  # noqa: E402

PALETTE = {
    "K": (48, 24, 28),     # contorno
    "q": (178, 96, 204),   # brilho lilás em volta da pedra
    "H": (112, 64, 70),    # chifre
    "h": (176, 132, 128),  # chifre na luz
    "T": (216, 168, 144),  # pelo claro
    "t": (176, 124, 100),  # pelo claro na sombra
    "B": (150, 100, 84),   # pelo marrom
    "b": (104, 62, 56),    # pelo marrom na sombra
    "C": (242, 214, 186),  # creme
    "m": (222, 140, 230),  # marca lilás
    "e": (60, 24, 60),     # olho
    "n": (204, 122, 120),  # focinho
    "E": (196, 120, 100),  # orelha por dentro
    "k": (72, 40, 40),     # casco
    "S": (176, 126, 140),  # pedra na luz
    "s": (120, 72, 96),    # pedra
}
OUTLINE = {"*": "K", "S": "q", "s": "q"}

TOP = 22
HEAD_FRONT = [
    ".hHH...HHh.",
    "hH.TTmTT.Hh",
    "H.TTTTTTT.H",
    "EtTeTTTeTtE",
    ".ttTCCCTtt.",
    "...tCnCt...",
]
HEAD_LOWER = [
    ".hHH..HHh.",
    "hH.TTmT.H.",
    "H.TTTTTTT.",
    "EtTTeTTeTT",
    ".ttTTCCCnC",
    "..tttCCC..",
]
HEADS = {
    "front": (HEAD_FRONT, 11, TOP),
    "lower": (HEAD_LOWER, 12, TOP),
    "side": ([
        ".hHHh...",
        "hH.TTm..",
        "H.TTTTT.",
        "EtTTTeTC",
        ".ttTTCCn",
        "..ttCCC.",
    ], 12, TOP),
    "upper": (recolored(HEAD_LOWER, "Cenm", "TTtT"), 12, TOP),
    "back": (recolored(HEAD_FRONT, "Cenm", "TTtT"), 11, TOP),
}
BODIES = {
    "front": (["bBCCCBb"], 13, 28),
    "lower": ([
        "BTBBB..",
        "bBBBCC.",
    ], 11, 27),
    "side": ([
        "BTTTBB..",
        "bBBBBCC.",
    ], 9, 27),
    "upper": ([
        "BTTBB..",
        "bBBBBB.",
    ], 11, 27),
    "back": (["bBBBBBb"], 13, 28),
}
TAIL = [["C", "T"]] * 4
TAILS = {"lower": (10, 26), "side": (8, 26), "upper": (10, 26), "back": (16, 27)}
PEBBLE = [["Ss"], [".", "Ss"], [".", "Ss"], ["Ss"]]
PEBBLES = {"front": (25, 24), "lower": (5, 22), "side": (3, 22), "upper": (25, 24), "back": (6, 24)}

LEGS_Y = 29
IDLE_HEAD = (0, 0, 1, 0)
WALK_HEAD = (1, 0, 0, 1, 0, 0)
FOOT_REACH = (1, 0, -1, -1, 0, 1)
FOOT_LIFT = (0, 0, 0, 0, 1, 1)
NEAR = ["BB", "kk"]
FAR = ["b", "k"]
SLIM = ["B", "k"]
LEGS = {
    "front": [(14, 0, NEAR, 0), (17, 3, NEAR, 0)],
    "back": [(14, 0, NEAR, 0), (17, 3, NEAR, 0)],
    "side": [(11, 3, FAR, 1), (15, 0, FAR, 1), (10, 0, SLIM, 1), (14, 3, SLIM, 1)],
    "lower": [(12, 3, FAR, 1), (11, 0, SLIM, 1), (15, 3, NEAR, 1)],
    "upper": [(16, 3, FAR, 1), (12, 0, SLIM, 1), (15, 3, SLIM, 1)],
}
TRAITS = [
    {"frames": TAIL, "at": TAILS, "behind": ("lower", "side")},
    {"frames": PEBBLE, "at": PEBBLES, "walk": (0, 1, 2, 3, 0, 1)},
]

if __name__ == "__main__":
    build(
        Path(__file__).parent,
        sys.argv[1],
        PALETTE,
        rig(HEADS, BODIES, LEGS, LEGS_Y, TRAITS, idle_head=IDLE_HEAD, idle_body=(0, 0, 0, 0), walk_head=WALK_HEAD, walk_body=(0, 0, 0, 0, 0, 0), foot_reach=FOOT_REACH, foot_lift=FOOT_LIFT),
        outline=OUTLINE,
    )
