"""O som de sucesso da escolha do primeiro Ecobeast (.specs/hub-start/06-starter-island.md).

Um jingle curto de chip de videogame antigo: uma subida rápida, o acorde final
segurado com a voz de baixo e um brilho que se apaga.

    python client/assets/sounds/ui/make_success_sound.py

Gera `success.wav` ao lado deste arquivo: mono, 22.050 Hz, 16 bits. Só usa a
biblioteca padrão do Python, e rodar de novo dá o mesmo arquivo.
"""

from __future__ import annotations

import math
import os
import wave
from array import array

RATE = 22050
HERE = os.path.dirname(os.path.abspath(__file__))
VOLUME = 0.30
ATTACK_SECONDS = 0.004
# Sol, dó, mi e sol subindo, e o dó de cima segurado.
RUN = [(392.0, 0.07), (523.25, 0.07), (659.25, 0.07), (783.99, 0.07)]
FINAL = (1046.5, 0.55)
# A voz de baixo do acorde final: o dó, duas oitavas abaixo.
BASS = [(261.63, 0.55)]
BASS_VOLUME = 0.55
SHIMMER = [(2093.0, 0.05), (1568.0, 0.05), (1318.5, 0.05)] * 3
SHIMMER_VOLUME = 0.30


def pulse(phase: float, duty: float) -> float:
    return 1.0 if phase % 1.0 < duty else -1.0


def triangle(phase: float) -> float:
    return 4.0 * abs(phase % 1.0 - 0.5) - 1.0


def note(hz: float, seconds: float, volume: float, duty: float, decay: float, wave_shape: str = "pulse") -> list[float]:
    count = int(RATE * seconds)
    samples = []
    for index in range(count):
        time = index / RATE
        envelope = min(1.0, time / ATTACK_SECONDS) * math.exp(-decay * index / count)
        value = triangle(hz * time) if wave_shape == "triangle" else pulse(hz * time, duty)
        samples.append(value * envelope * volume)
    return samples


def mix(base: list[float], extra: list[float], start: int) -> None:
    needed = start + len(extra)
    if needed > len(base):
        base.extend([0.0] * (needed - len(base)))
    for index, value in enumerate(extra):
        base[start + index] += value


def build() -> array:
    samples: list[float] = []
    for hz, seconds in RUN:
        samples += note(hz, seconds, VOLUME, 0.5, 1.5)
    final_start = len(samples)
    samples += note(FINAL[0], FINAL[1], VOLUME, 0.5, 2.2)
    for hz, seconds in BASS:
        mix(samples, note(hz, seconds, VOLUME * BASS_VOLUME, 0.5, 1.8, "triangle"), final_start)
    shimmer: list[float] = []
    for index, (hz, seconds) in enumerate(SHIMMER):
        fade = 1.0 - index / len(SHIMMER)
        shimmer += note(hz, seconds, VOLUME * SHIMMER_VOLUME * fade, 0.25, 3.0)
    mix(samples, shimmer, final_start + int(RATE * 0.12))
    return array("h", (int(max(-1.0, min(1.0, value)) * 32767) for value in samples))


def main() -> None:
    path = os.path.join(HERE, "success.wav")
    with wave.open(path, "wb") as out:
        out.setnchannels(1)
        out.setsampwidth(2)
        out.setframerate(RATE)
        out.writeframes(build().tobytes())
    print(f"Gravei {path}")


if __name__ == "__main__":
    main()
