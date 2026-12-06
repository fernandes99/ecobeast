"""Gera os sons da captura pela Semente (.specs/capture/04-capture-sounds.md), por síntese,
com as peças do element_skills.py: a Semente caindo e afundando, as raízes crescendo, o
Ecobeast tentando se soltar, as raízes quebrando e a flor abrindo. Cada som dura o trecho
da animação em que toca (a CaptureRoots). Tudo sai daqui: sem gravação de terceiros.

Uso, na raiz do repositório: python -I art-source/sounds/capture.py [nomes]
Escreve client/assets/sounds/capture/<nome>.wav (44,1 kHz, mono, 16 bits).
"""
import random
import sys
import zlib
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import element_skills as kit  # noqa: E402

from element_skills import add, band, count_of, decay, high, low, noise, ping, shape, silence, thud, tone  # noqa: E402

kit.OUT_DIR = Path(__file__).resolve().parents[2] / "client/assets/sounds/capture"


def creak(rng, seconds, rate, freq, q=6.0):
    """Madeira rangendo: estalinhos seguidos, cada um um tom curto que some, num ritmo
    que pode mudar (uma linha por pontos de batidas por segundo)."""
    mix = silence(seconds)
    t = 0.0
    while t < seconds - 0.01:
        f = kit.curve(freq, t) * rng.uniform(0.92, 1.08)
        add(mix, decay(band(noise(rng, 0.012), f, q), 0.008, 0.0005), t, rng.uniform(0.6, 1.0))
        t += 1.0 / kit.curve(rate, t) * rng.uniform(0.8, 1.2)
    return mix


def rustle(rng, seconds, points, freq=3200.0):
    """Folhas e terra mexendo: ruído claro com o volume tremendo."""
    return shape(kit.flutter(rng, band(noise(rng, seconds), freq, 0.7), 40.0, 0.8), points)


def crumbs(rng, seconds, count, start, end, weight=1.0):
    """Torrões de terra caindo: batidinhas graves e abafadas em instantes sorteados."""
    mix = silence(seconds)
    for _ in range(count):
        at = rng.uniform(start, end)
        grain = decay(low(noise(rng, 0.03), rng.uniform(500.0, 1200.0)), 0.025, 0.001)
        add(mix, grain, at, weight * rng.uniform(0.4, 1.0))
    return mix


def seed(rng):
    """A Semente cai num assobio que desce, bate no chão num "toc" de madeira e afunda
    na terra (os 0,45 s da queda, a pausa e os 0,25 s do afundar)."""
    length = 1.0
    mix = silence(length)
    fall = tone(0.45, [(0.0, 1800.0), (0.45, 700.0)], (1.0, 0.2))
    add(mix, shape(fall, [(0.0, 0.0), (0.1, 0.35), (0.42, 0.5), (0.45, 0.0)]), 0.0, 0.5)
    add(mix, ping(620.0, 0.12, ((1.0, 1.0), (2.7, 0.4))), 0.45, 0.9)
    add(mix, thud(180.0, 90.0, 0.1), 0.45, 0.8)
    add(mix, shape(low(noise(rng, 0.3), 900.0), [(0.0, 0.0), (0.05, 1.0), (0.3, 0.0)]), 0.6, 0.9)
    add(mix, thud(140.0, 60.0, 0.2), 0.62, 0.6)
    add(mix, crumbs(rng, length, 8, 0.82, 0.97), 0.0, 0.8)
    return mix, 1.6


def roots(rng):
    """As raízes rompem a terra num baque abafado e sobem rangendo, com as folhas
    farfalhando (os 0,9 s do crescer)."""
    length = 1.1
    mix = silence(length)
    add(mix, thud(110.0, 45.0, 0.35), 0.0, 1.2)
    add(mix, decay(low(noise(rng, 0.25), 700.0), 0.2, 0.004), 0.0, 1.0)
    add(mix, crumbs(rng, length, 14, 0.0, 0.4), 0.0, 1.0)
    grow = creak(rng, 0.9, [(0.0, 18.0), (0.9, 55.0)], [(0.0, 380.0), (0.9, 900.0)])
    add(mix, shape(grow, [(0.0, 0.0), (0.1, 1.0), (0.75, 0.8), (0.9, 0.0)]), 0.05, 0.9)
    add(mix, rustle(rng, 0.8, [(0.0, 0.0), (0.4, 1.0), (0.8, 0.0)]), 0.25, 0.35)
    return mix, 1.5


def struggle(rng):
    """O Ecobeast se debate: as raízes rangem esticadas e as folhas chacoalham no ritmo
    do tremor (5 idas e voltas em 0,55 s)."""
    length = 0.65
    mix = silence(length)
    tension = creak(rng, 0.55, 70.0, [(0.0, 520.0), (0.3, 760.0), (0.55, 600.0)], 9.0)
    add(mix, shape(tension, [(0.0, 0.0), (0.05, 1.0), (0.5, 0.8), (0.55, 0.0)]), 0.0, 0.8)
    for index in range(5):
        at = index * 0.1
        add(mix, decay(band(noise(rng, 0.07), 2600.0, 0.8), 0.06, 0.004), at, 0.55)
        add(mix, thud(130.0, 80.0, 0.05), at + 0.05, 0.35)
    add(mix, crumbs(rng, length, 5, 0.05, 0.55), 0.0, 0.6)
    return mix, 1.6


def snap(rng):
    """As raízes quebram: dois estalos secos de galho, a madeira lascando e os pedaços
    caindo na terra (os 0,55 s do quebrar)."""
    length = 0.8
    mix = silence(length)
    for at, weight in ((0.0, 1.6), (0.07, 1.2)):
        add(mix, decay(noise(rng, 0.004), 0.004, 0.0), at, weight)
        add(mix, decay(band(noise(rng, 0.06), 1800.0, 1.2), 0.05, 0.001), at, weight)
        add(mix, thud(240.0, 120.0, 0.06), at, 0.5 * weight)
    splinter = creak(rng, 0.25, 160.0, [(0.0, 2400.0), (0.25, 1400.0)], 4.0)
    add(mix, shape(splinter, [(0.0, 1.0), (0.25, 0.0)]), 0.08, 0.6)
    whoosh = high(noise(rng, 0.3), [(0.0, 2500.0), (0.3, 800.0)])
    add(mix, shape(whoosh, [(0.0, 0.0), (0.05, 1.0), (0.3, 0.0)]), 0.05, 0.25)
    add(mix, crumbs(rng, length, 12, 0.25, 0.7), 0.0, 1.0)
    return mix, 2.2


def bloom(rng):
    """A flor abre: um "pop" de folha e notas suaves que sobem num acorde maior, com
    um brilho no fim (o clarear das raízes e a flor)."""
    length = 1.1
    mix = silence(length)
    add(mix, decay(tone(0.06, [(0.0, 300.0), (0.06, 900.0)]), 0.05, 0.002), 0.0, 0.7)
    for index, freq in enumerate((kit.G4, kit.B4, kit.D5, kit.G5_)):
        note = decay(tone(0.6, freq, (1.0, 0.3, 0.1), (5.0, 0.004)), 0.6, 0.015)
        add(mix, note, 0.12 + index * 0.09, 0.42)
    add(mix, ping(2349.3, 0.3), 0.5, 0.2)
    add(mix, ping(3136.0, 0.3), 0.6, 0.16)
    add(mix, rustle(rng, 0.3, [(0.0, 0.0), (0.05, 1.0), (0.3, 0.0)], 4200.0), 0.0, 0.2)
    return mix, 1.0


SOUNDS = {
    "seed": seed,
    "roots": roots,
    "struggle": struggle,
    "snap": snap,
    "bloom": bloom,
}


def main():
    only = sys.argv[1:]
    for name, make in SOUNDS.items():
        if only and name not in only:
            continue
        mix, drive = make(random.Random(zlib.crc32(("capture_" + name).encode())))
        kit.write(name, mix, drive)


if __name__ == "__main__":
    main()
