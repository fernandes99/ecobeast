"""Gera o som do arremesso da Fruta (.specs/berries/02-berry-screen.md), por síntese, com as
peças do element_skills.py: um assobio curto que sobe e desce com o arco e o "nhac" de quem
come. Tudo sai daqui: sem gravação de terceiros.

Uso, na raiz do repositório: python -I art-source/sounds/berry.py
Escreve client/assets/sounds/capture/berry_throw.wav (44,1 kHz, mono, 16 bits).
"""
import random
import sys
import zlib
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import element_skills as kit  # noqa: E402

from element_skills import add, band, decay, noise, ping, shape, silence, tone  # noqa: E402

kit.OUT_DIR = Path(__file__).resolve().parents[2] / "client/assets/sounds/capture"


def berry_throw(rng):
    """Os 0,5 s do voo num assobio em arco, e o "nhac" em dois estalos úmidos na chegada."""
    length = 0.85
    mix = silence(length)
    arc = tone(0.5, [(0.0, 900.0), (0.22, 1500.0), (0.5, 1000.0)], (1.0, 0.25))
    add(mix, shape(arc, [(0.0, 0.0), (0.06, 0.4), (0.4, 0.35), (0.5, 0.0)]), 0.0, 0.35)
    add(mix, shape(band(noise(rng, 0.5), 2600.0, 1.2), [(0.0, 0.0), (0.2, 0.3), (0.5, 0.0)]), 0.0, 0.25)
    for at, freq in ((0.52, 520.0), (0.64, 440.0)):
        add(mix, decay(band(noise(rng, 0.08), 1400.0, 2.0), 0.05, 0.002), at, 0.9)
        add(mix, ping(freq, 0.06, ((1.0, 1.0), (2.2, 0.3))), at, 0.5)
    return mix, 1.0


def main():
    mix, drive = berry_throw(random.Random(zlib.crc32(b"berry_throw")))
    kit.write("berry_throw", mix, drive)


if __name__ == "__main__":
    main()
