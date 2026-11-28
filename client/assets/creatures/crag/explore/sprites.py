"""Crag: as folhas idle.png e walk.png. Uso: python sprites.py <pasta das prévias>

Com 1,00 m, ele tem 19 pixels de altura pela regra do mapa (creature-scale): 17 de desenho
e o contorno por fora, marrom no pelo e cinza-escuro na pedra. A toupeira corcunda e
emburrada, com a máscara creme, o focinho de estrela rosa, as pedras nos ombros e as patas
da frente cobertas de pedra rachada, com a lava brilhando nas rachaduras e as garras creme.
"""
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[5]
sys.path.insert(0, str(ROOT / ".claude/skills/creature-sprites/scripts"))

from spritekit import build, recolored, rig  # noqa: E402

PALETTE = {
    "o": (52, 26, 18),     # contorno do pelo
    "k": (44, 40, 42),     # contorno da pedra
    "B": (150, 78, 46),    # pelo
    "L": (194, 122, 74),   # pelo na luz
    "b": (100, 50, 28),    # pelo na sombra
    "C": (222, 176, 128),  # máscara creme
    "c": (178, 132, 94),   # creme na sombra
    "e": (30, 12, 10),     # olho
    "n": (236, 116, 128),  # focinho de estrela
    "S": (170, 162, 152),  # pedra na luz
    "s": (122, 114, 108),  # pedra
    "d": (82, 76, 74),     # pedra na sombra
    "l": (240, 132, 36),   # lava
    "Y": (255, 214, 96),   # lava clara
    "W": (236, 220, 196),  # garra
    "V": (176, 156, 132),  # garra na sombra
}
OUTLINE = {"*": "o", "S": "k", "s": "k", "d": "k", "l": "k", "Y": "k"}

HEAD_FRONT = [
    ".b.BLLB.b.",
    "BBBLLLLBBB",
    "BLbBLLBbLB",
    "BCeCLLCeCB",
    "BCCCnnCCCB",
    ".cCnnnnCc.",
    "..cCnnCc..",
]
HEAD_SIDE = [
    "BBB.....",
    "BLLBB...",
    "BLLLLB..",
    "BBLbeCC.",
    "BBBCCCCn",
    "bBCCCCnn",
    ".bbCCCn.",
]
BODY_FRONT = [
    "....sSSs..sSSs....",
    "...sSSdSssSdSSs...",
    "..BsssBBBBBBsssB..",
    ".BBBBBBBBBBBBBBBB.",
    "BBLBBBBBBBBBBBBLBB",
    "BBBBBB......BBBBBB",
    "bBBBBB......BBBBBb",
    "..................",
    "..................",
    "..................",
    ".....bCCCCCCb.....",
    ".....bbccccbb.....",
    "......bbbbbb......",
]
BODY_SIDE = [
    "...sSSsSSs....",
    "..sSdSSSdSs...",
    ".sSSSSSSSSSs..",
    ".BssSSdSSssBB.",
    "BBBBssssBBBBBB",
    "BLBBBBBBBBBBBB",
    "BBBBBBBBBBBBBB",
    "bBBBBBBBBBBBBB",
    "bbBBBBBBBBBBBb",
    "bbBBBBBBBBBBBb",
    ".bbBBBBBBBBbb.",
    "..bbbbbbbbbb..",
]
HEADS = {
    "front": (HEAD_FRONT, 11, 17),
    "lower": (HEAD_FRONT, 13, 17),
    "side": (HEAD_SIDE, 18, 18),
    "upper": (recolored(HEAD_FRONT, "Ccen", "BbBB"), 13, 17),
    "back": (recolored(HEAD_FRONT, "Ccen", "BbBB"), 11, 17),
}
BODIES = {
    "front": (BODY_FRONT, 7, 14),
    "lower": (BODY_FRONT, 8, 14),
    "side": (BODY_SIDE, 7, 14),
    "upper": (recolored(BODY_FRONT, "Cc", "Bb"), 8, 14),
    "back": (recolored(BODY_FRONT, "Cc", "Bb"), 7, 14),
}
ARM_LEFT = [
    "sSSs..",
    "sSSSs.",
    "sSlSSs",
    "dSlSSs",
    "sSSlSs",
    "sSSlds",
    "dsSSsd",
    ".dssd.",
    "WVWVW.",
    "W.W.W.",
]
ARM_RIGHT = [row[::-1] for row in ARM_LEFT]
ARM_SIDE = [
    ".sSSs.",
    "sSlSSs",
    "sSSlSs",
    "dSSSlS",
    "sSlSSs",
    "dsSSsd",
    ".dssd.",
    "..sdd.",
    "..WVWW",
    "...W.W",
]
ARM_FAR = recolored(ARM_SIDE, "SsWl", "sdVd")
HIND = [".....", "...", "...", "...", "...", "bBB", "bBB", "bBb", "bbb", "VWW"]
LEGS = {
    "front": [(6, 0, ARM_LEFT, 0), (20, 3, ARM_RIGHT, 0)],
    "back": [(6, 0, ARM_LEFT, 0), (20, 3, ARM_RIGHT, 0)],
    "side": [(19, 3, ARM_FAR, 1), (8, 0, HIND, 1), (12, 3, HIND, 1), (17, 0, ARM_SIDE, 1)],
    "lower": [(8, 0, ARM_LEFT, 0.5), (21, 3, ARM_RIGHT, 0.5)],
    "upper": [(8, 0, ARM_LEFT, 0.5), (21, 3, ARM_RIGHT, 0.5)],
}
GLOW = [["l"], ["Y"], ["l"], ["l"]]
GLOWS = {"front": (16, 15), "lower": (17, 15), "side": (12, 15), "upper": (17, 15), "back": (16, 15)}
TRAITS = [{"frames": GLOW, "at": GLOWS, "follows": "body", "walk": (0, 1, 2, 3, 1, 2)}]

if __name__ == "__main__":
    build(Path(__file__).parent, sys.argv[1], PALETTE, rig(HEADS, BODIES, LEGS, 21, TRAITS), outline=OUTLINE)
