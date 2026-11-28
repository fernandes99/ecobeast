"""Clod: as folhas idle.png e walk.png. Uso: python sprites.py <pasta das prévias>

Com 0,40 m, ele tem 10 pixels de altura pela regra do mapa (creature-scale): 8 de desenho
e o contorno marrom-escuro por fora. A toupeira redonda de pelo marrom, com a máscara
creme, o focinho de estrela rosa, a pedrinha cinza no alto da cabeça e as garras creme
das patas da frente.
"""
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[5]
sys.path.insert(0, str(ROOT / ".claude/skills/creature-sprites/scripts"))

from spritekit import build, recolored, rig  # noqa: E402

PALETTE = {
    "o": (56, 26, 18),     # contorno
    "B": (150, 78, 46),    # pelo
    "L": (194, 122, 74),   # pelo na luz
    "b": (100, 50, 28),    # pelo na sombra
    "C": (222, 176, 128),  # máscara creme
    "e": (30, 12, 10),     # olho
    "n": (236, 116, 128),  # focinho de estrela
    "G": (156, 146, 136),  # pedra na luz
    "g": (104, 96, 92),    # pedra
    "W": (242, 222, 192),  # garra
    "w": (186, 156, 124),  # garra na sombra
}
OUTLINE = {"*": "o"}

TOP = 23
HEAD_FRONT = [
    "...gGg....",
    ".BBLLLLBB.",
    "BBeLLLLeBB",
    "BCCCnnCCCB",
    "bBCCCCCCBb",
    ".bBBBBBBb.",
]
HEAD_LOWER = [
    "..gGg.....",
    ".BBLLLLBB.",
    "BBBLLeLLeB",
    "BBBLCCCCnn",
    "bBBBCCCCC.",
    ".bbBBBBBb.",
]
HEADS = {
    "front": (HEAD_FRONT, 11, TOP),
    "lower": (HEAD_LOWER, 12, TOP),
    "side": ([
        "..gGg.....",
        ".BLLLLB...",
        "BLLLLLLBe.",
        "BBBBBBBCCn",
        "bBBBBBBCC.",
        ".bbbbbbb..",
    ], 10, TOP),
    "upper": (recolored(HEAD_LOWER, "Cen", "BBB"), 12, TOP),
    "back": (recolored(HEAD_FRONT, "Cen", "BBB"), 11, TOP),
}
BODIES = {}

LEGS_Y = 29
IDLE_HEAD = (0, 0, 1, 0)
WALK_HEAD = (1, 0, 0, 1, 0, 0)
FOOT_REACH = (1, 0, -1, -1, 0, 1)
FOOT_LIFT = (0, 0, 0, 0, 1, 1)
CLAW = ["BB", "WW"]
FOOT = ["b", "w"]
HAND_LEFT = ["bBB", "WwW"]
HAND_RIGHT = ["BBb", "WwW"]
LEGS = {
    "front": [(9, 0, HAND_LEFT, 0), (19, 3, HAND_RIGHT, 0)],
    "back": [(12, 0, FOOT, 0), (17, 3, FOOT, 0)],
    "side": [(12, 3, FOOT, 1), (16, 0, CLAW, 1), (11, 0, FOOT, 1), (17, 3, CLAW, 1)],
    "lower": [(13, 3, FOOT, 1), (17, 0, CLAW, 1), (20, 3, CLAW, 1)],
    "upper": [(19, 3, FOOT, 1), (13, 0, CLAW, 1), (16, 3, CLAW, 1)],
}

if __name__ == "__main__":
    build(
        Path(__file__).parent,
        sys.argv[1],
        PALETTE,
        rig(HEADS, BODIES, LEGS, LEGS_Y, idle_head=IDLE_HEAD, idle_body=(0, 0, 0, 0), walk_head=WALK_HEAD, walk_body=(0, 0, 0, 0, 0, 0), foot_reach=FOOT_REACH, foot_lift=FOOT_LIFT),
        outline=OUTLINE,
    )
