"""O som do alerta do Ecobeast hostil (.specs/hostile-creatures/04-hostile-sounds.md).

O "fuiip!" que o dono escolheu: um estalo de ruído e um assobio que sobe rápido, como
um susto, no mesmo chip de videogame antigo dos sons dos Ecobeasts
(art-source/calls/make_calls.py): pulsos, triângulo de 16 degraus, ruído de registrador,
4 amostras por passo e 64 degraus de volume.

    python -I client/assets/sounds/ui/make_alert_sound.py

Gera `alert.wav` ao lado deste arquivo: mono, 44.100 Hz, 16 bits. Só usa a biblioteca
padrão do Python, e rodar de novo dá o mesmo arquivo.
"""

from __future__ import annotations

import math
import os
import wave
from array import array

RATE = 44100
HOLD = 4
LEVELS = 64
PEAK = 0.9
HERE = os.path.dirname(os.path.abspath(__file__))


def pulse(phase: float, duty: float) -> float:
    return 1.0 if phase % 1.0 < duty else -1.0


def triangle(phase: float) -> float:
    return round((1.0 - 4.0 * abs(phase % 1.0 - 0.5)) * 7.5) / 7.5


def step(value: float) -> float:
    return round(value * LEVELS) / LEVELS


def tone(start_hz: float, end_hz: float, seconds: float, volume: float, duty: float, decay: float, shape: str = "pulse") -> list[float]:
    count = int(RATE * seconds)
    samples = []
    phase = 0.0
    held = 0.0
    for index in range(count):
        progress = index / count
        phase += start_hz * (end_hz / start_hz) ** progress / RATE
        if index % HOLD == 0:
            envelope = min(1.0, index / RATE / 0.003) * math.exp(-decay * progress)
            value = triangle(phase) if shape == "triangle" else pulse(phase, duty)
            held = step(value * envelope * volume)
        samples.append(held)
    return samples


def noise(seconds: float, volume: float, decay: float) -> list[float]:
    count = int(RATE * seconds)
    register = 0x7FFF
    samples = []
    held = 0.0
    for index in range(count):
        if index % HOLD == 0:
            bit = (register ^ (register >> 1)) & 1
            register = (register >> 1) | (bit << 14)
            sign = 1.0 if register & 1 else -1.0
            held = step(sign * volume * math.exp(-decay * index / count))
        samples.append(held)
    return samples


def mix(base: list[float], extra: list[float], seconds: float) -> None:
    start = int(RATE * seconds)
    needed = start + len(extra)
    if needed > len(base):
        base.extend([0.0] * (needed - len(base)))
    for index, value in enumerate(extra):
        base[start + index] += value


def build() -> array:
    samples: list[float] = []
    mix(samples, noise(0.03, 0.30, 12.0), 0.0)
    mix(samples, tone(520.0, 2100.0, 0.16, 0.32, 0.5, 1.5), 0.01)
    mix(samples, tone(260.0, 1050.0, 0.16, 0.18, 0.5, 1.5, "triangle"), 0.01)
    mix(samples, tone(2100.0, 2100.0, 0.20, 0.22, 0.25, 7.0), 0.17)
    gain = min(1.0, PEAK / max(abs(value) for value in samples))
    return array("h", (int(max(-1.0, min(1.0, value * gain)) * 32767) for value in samples))


def main() -> None:
    path = os.path.join(HERE, "alert.wav")
    with wave.open(path, "wb") as out:
        out.setnchannels(1)
        out.setsampwidth(2)
        out.setframerate(RATE)
        out.writeframes(build().tobytes())
    print(f"Gravei {path}")


if __name__ == "__main__":
    main()
