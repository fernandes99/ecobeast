"""Ingot: as folhas idle.png e walk.png. Uso: python sprites.py <pasta das prévias>

Com 1,60 m, ele tem 28 pixels de altura pela regra do mapa (creature-scale): 26 de desenho
e o contorno por fora, marrom no pelo e grafite no metal. A toupeira grande e corcunda, de
olhar bravo e vermelho, com a máscara creme, o focinho de estrela rosa, as placas de metal
sobrepostas nas costas e nos ombros e as patas da frente em brocas de metal, com um brilho
que corre pelas placas.
"""
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[5]
sys.path.insert(0, str(ROOT / ".claude/skills/creature-sprites/scripts"))

from spritekit import build, mirrored, recolored, rig  # noqa: E402

PALETTE = {
    "o": (50, 26, 18),     # contorno do pelo
    "k": (34, 36, 44),     # contorno do metal
    "B": (140, 74, 44),    # pelo
    "L": (184, 114, 70),   # pelo na luz
    "b": (94, 48, 28),     # pelo na sombra
    "C": (222, 176, 128),  # máscara creme
    "c": (176, 130, 92),   # creme na sombra
    "e": (30, 12, 10),     # olho
    "r": (222, 64, 40),    # olho vermelho
    "n": (236, 116, 128),  # focinho de estrela
    "H": (246, 248, 252),  # brilho do metal
    "M": (204, 208, 216),  # metal na luz
    "m": (146, 150, 160),  # metal
    "q": (88, 92, 104),    # metal na sombra
    "W": (236, 220, 196),  # garra
    "V": (176, 156, 132),  # garra na sombra
}
OUTLINE = {"*": "o", "H": "k", "M": "k", "m": "k", "q": "k"}

HEAD_FRONT = [
    "..b.BLLB.b..",
    ".BBBLLLLBBB.",
    "BBLLLLLLLLBB",
    "BLbbBLLBbbLB",
    "BCreCLLCerCB",
    "BCCCCnnCCCCB",
    ".CCCnnnnCCC.",
    ".cCCCnnCCCc.",
    "..ccCCCCcc..",
]
HEAD_SIDE = [
    "BBB.......",
    "BLLBB.....",
    "BLLLLBB...",
    "BLLLLLLB..",
    "BBLbbrLCC.",
    "BBBBBCCCCn",
    "bBBBCCCCnn",
    "bbBCCCCCn.",
    ".bbcCCCc..",
]
BODY_FRONT = mirrored([
    "......qqmmmm",
    "....qqmMMMMM",
    "...qmMHMMMMM",
    "..qqmmmmmmmm",
    "..BqmMMMMMMM",
    ".BqmMHMMMMMM",
    ".Bqqmmmmmmmm",
    "BBBqmMMMMMMM",
    "BBBqmMMMMMMM",
    "BBBBqqqqmmmm",
    "BLBBBBBBqqqq",
    "BBBBBB......",
    "bBBBBB......",
    "bBBBBB......",
    "bbBBBBBBCCCC",
    ".bbBBBBBCCCC",
    "..bbBBBBcccc",
    "....bbbbbbbb",
])
BODY_SIDE = [
    "........qqmmmq......",
    "......qmMMMMMMmq....",
    "....qmMHMMMMMMMMq...",
    "...qqmmmmmmmmmmmmq..",
    "..qmMMMMMMMMMMMMmq..",
    ".qmMHMMMMMMMMMMmqB..",
    ".qqmmmmmmmmmmmqqBB..",
    "BqmMMMMMMMMMMqBBBBB.",
    "BBqqqqqqqqqqqBBBBBB.",
    "BLBBBBBBBBBBBBBBBBB.",
    "BBBBBBBBBBBBBBBBBBB.",
    "BBBBBBBBBBBBBBBBBBB.",
    "BBBBBBBBBBBBBBBBBBB.",
    "bBBBBBBBBBBBBBBBBBB.",
    "bBBBBBBBBBBBBBBBBBb.",
    "bbBBBBBBBBBBBBBBBbb.",
    ".bBBBBBBBBBBBBBBBbb.",
    ".bbBBBBBBBBBBBBBbb..",
    "..bbBBBBBBBBBBBbb...",
    "...bbbbbbbbbbbbb....",
]
BACK_HEAD = recolored(HEAD_FRONT, "Ccenr", "BbBBB")
BACK_BODY = recolored(BODY_FRONT, "Cc", "Bb")
HEADS = {
    "front": (HEAD_FRONT, 10, 13),
    "lower": (HEAD_FRONT, 12, 13),
    "side": (HEAD_SIDE, 19, 12),
    "upper": (BACK_HEAD, 12, 13),
    "back": (BACK_HEAD, 10, 13),
}
BODIES = {
    "front": (BODY_FRONT, 4, 5),
    "lower": (BODY_FRONT, 4, 5),
    "side": (BODY_SIDE, 3, 5),
    "upper": (BACK_BODY, 4, 5),
    "back": (BACK_BODY, 4, 5),
}
DRILL_LEFT = [
    "BBBB...",
    "BBBBb..",
    "bBBBBb.",
    "qmMMMmq",
    "qmMHMmq",
    "qmMHMmq",
    ".qmHMq.",
    ".qmHMq.",
    ".qmHMq.",
    "..qHq..",
    "..qMq..",
    "..qmq..",
    "...q...",
]
DRILL_RIGHT = [row[::-1] for row in DRILL_LEFT]
DRILL_SIDE = [
    ".BBBB..",
    "BBBBBb.",
    "bBBBBb.",
    "qmMMMmq",
    "qmMHMmq",
    ".qmHMmq",
    ".qmMHMq",
    "..qmHMq",
    "..qmHq.",
    "...qMq.",
    "...qmq.",
    "....qq.",
    "....q..",
]
DRILL_FAR = recolored(DRILL_SIDE, "MHBm", "mMbq")
HIND = [".", ".", ".", ".", ".", ".", ".", "bBBb", "bBBb", "bBBb", "bBBb", "bbbb", "VWVW"]
LEGS = {
    "front": [(1, 0, DRILL_LEFT, 0), (24, 3, DRILL_RIGHT, 0)],
    "back": [(1, 0, DRILL_LEFT, 0), (24, 3, DRILL_RIGHT, 0)],
    "side": [(22, 3, DRILL_FAR, 1), (5, 0, HIND, 1), (10, 3, HIND, 1), (19, 0, DRILL_SIDE, 1)],
    "lower": [(2, 0, DRILL_LEFT, 0.5), (24, 3, DRILL_RIGHT, 0.5)],
    "upper": [(2, 0, DRILL_LEFT, 0.5), (24, 3, DRILL_RIGHT, 0.5)],
}
SHINE = [["H.."], [".H."], ["..H"], ["M.."]]
SHINES = {"front": (10, 7), "lower": (10, 7), "side": (9, 7), "upper": (10, 7), "back": (10, 7)}
TRAITS = [{"frames": SHINE, "at": SHINES, "follows": "body", "walk": (0, 1, 2, 3, 0, 1)}]

if __name__ == "__main__":
    build(Path(__file__).parent, sys.argv[1], PALETTE, rig(HEADS, BODIES, LEGS, 18, TRAITS), outline=OUTLINE)
