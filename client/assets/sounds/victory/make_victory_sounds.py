"""Os sons da tela de vitória (.specs/board-battle/48-victory-screen.md, etapa 2).

No mesmo chip de videogame antigo do success.wav:

- coin_tick.wav: o tilintar curto de cada passo da contagem das moedas (o jogo sobe o tom);
- coin_total.wav: as duas notas da moeda com brilho, quando a contagem termina;
- xp_tick.wav: o bipe suave de cada passo da barra de XP (o jogo sobe o tom);
- level_up.wav: o arpejo e o acorde de quando um Ecobeast sobe de nível;
- coin_pop.wav: o tilintar da moedinha que sobe quando o último Ecobeast cai (board-battle/52).

    python client/assets/sounds/victory/make_victory_sounds.py

Gera os 5 arquivos ao lado deste: mono, 22.050 Hz, 16 bits. Só usa a biblioteca
padrão do Python, e rodar de novo dá os mesmos arquivos.
"""

from __future__ import annotations

import math
import os
import wave
from array import array

RATE = 22050
HERE = os.path.dirname(os.path.abspath(__file__))
VOLUME = 0.30
ATTACK_SECONDS = 0.003

# Si e mi agudos, as duas notas clássicas de pegar uma moeda.
COIN_TICK = (1975.5, 0.06)
COIN_TICK_VOLUME = 0.21
COIN_TOTAL = [(1975.5, 0.07), (2637.0, 0.42)]
COIN_SHIMMER = [(3951.0, 0.04), (3520.0, 0.04)] * 4
COIN_SHIMMER_VOLUME = 0.25
# Mi, sol sustenido, si e mi agudo, bem rápidos, segurando o último.
COIN_POP = [(1318.5, 0.04), (1661.2, 0.04), (1975.5, 0.04), (2637.0, 0.26)]
COIN_POP_VOLUME = 0.9
XP_TICK = (659.25, 0.05)
XP_TICK_VOLUME = 0.22
# Mi maior subindo (mi, sol sustenido, si, mi) e o acorde segurado com o baixo.
LEVEL_RUN = [(659.25, 0.06), (830.61, 0.06), (987.77, 0.06), (1318.5, 0.06)]
LEVEL_CHORD = [(1318.5, 0.6), (1661.2, 0.6), (1975.5, 0.6)]
LEVEL_CHORD_VOLUME = 0.45
LEVEL_BASS = (329.63, 0.6)
LEVEL_BASS_VOLUME = 0.5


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


def coin_tick() -> list[float]:
    return note(COIN_TICK[0], COIN_TICK[1], COIN_TICK_VOLUME, 0.25, 4.0)


def coin_total() -> list[float]:
    samples: list[float] = []
    for hz, seconds in COIN_TOTAL:
        samples += note(hz, seconds, VOLUME, 0.25, 3.0)
    shimmer: list[float] = []
    for index, (hz, seconds) in enumerate(COIN_SHIMMER):
        fade = 1.0 - index / len(COIN_SHIMMER)
        shimmer += note(hz, seconds, VOLUME * COIN_SHIMMER_VOLUME * fade, 0.125, 3.0)
    mix(samples, shimmer, int(RATE * COIN_TOTAL[0][1]))
    return samples


def coin_pop() -> list[float]:
    samples: list[float] = []
    for hz, seconds in COIN_POP:
        samples += note(hz, seconds, VOLUME * COIN_POP_VOLUME, 0.25, 3.0)
    return samples


def xp_tick() -> list[float]:
    return note(XP_TICK[0], XP_TICK[1], XP_TICK_VOLUME, 0.5, 3.0, "triangle")


def level_up() -> list[float]:
    samples: list[float] = []
    for hz, seconds in LEVEL_RUN:
        samples += note(hz, seconds, VOLUME, 0.5, 1.5)
    start = len(samples)
    for hz, seconds in LEVEL_CHORD:
        mix(samples, note(hz, seconds, VOLUME * LEVEL_CHORD_VOLUME, 0.5, 2.4), start)
    mix(samples, note(LEVEL_BASS[0], LEVEL_BASS[1], VOLUME * LEVEL_BASS_VOLUME, 0.5, 2.0, "triangle"), start)
    return samples


def write(name: str, samples: list[float], folder: str = HERE) -> str:
    path = os.path.join(folder, name)
    data = array("h", (int(max(-1.0, min(1.0, value)) * 32767) for value in samples))
    with wave.open(path, "wb") as out:
        out.setnchannels(1)
        out.setsampwidth(2)
        out.setframerate(RATE)
        out.writeframes(data.tobytes())
    return path


SOUNDS = {
    "coin_tick.wav": coin_tick,
    "coin_total.wav": coin_total,
    "xp_tick.wav": xp_tick,
    "level_up.wav": level_up,
    "coin_pop.wav": coin_pop,
}


def main() -> None:
    for name, build in SOUNDS.items():
        print(f"Gravei {write(name, build())}")


if __name__ == "__main__":
    main()
