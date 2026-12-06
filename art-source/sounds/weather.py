"""Gera os sons do tempo (weather/05): um loop de 20 s por tempo e os dois trovões.

O ruído é colorido pela FFT, que é circular, então o fim de cada loop emenda no
começo sem corte. Tudo sai daqui, sem gravação de terceiros, e rodar de novo dá
os mesmos sons.

Uso, na raiz do repositório: python -I art-source/sounds/weather.py
Escreve client/assets/sounds/weather/<slug>.ogg (44,1 kHz, mono). Precisa do
numpy e do ffmpeg.
"""
import subprocess
import tempfile
import wave
from pathlib import Path

import numpy as np

RATE = 44100
SECONDS = 20.0
N = int(RATE * SECONDS)
FREQS = np.fft.rfftfreq(N, 1.0 / RATE)
LOOP_RMS = 0.12
THUNDER_PEAK = 0.9
SEED = 2026

OUT = Path(__file__).resolve().parents[2] / "client/assets/sounds/weather"


def shape(noise, curve):
    return np.fft.irfft(np.fft.rfft(noise) * curve(FREQS), N)


def log_band(center, width):
    def curve(f):
        f = np.maximum(f, 1.0)
        return np.exp(-0.5 * (np.log2(f / center) / width) ** 2)
    return curve


def narrow(center, hz):
    return lambda f: np.exp(-0.5 * ((f - center) / hz) ** 2)


def unit(x):
    return x / np.max(np.abs(x))


def periodic_lfo(rng, cycles, t):
    """Uma curva lenta de 0 a 1 que dá um número inteiro de voltas no loop."""
    out = np.zeros_like(t)
    for c in cycles:
        out += np.sin(2 * np.pi * c * t / SECONDS + rng.uniform(0, 2 * np.pi)) / c ** 0.6
    out -= out.min()
    return out / out.max()


def drops(rng, per_second, freq_range, decay_range, gain):
    out = np.zeros(N)
    for _ in range(int(per_second * SECONDS)):
        start = rng.integers(N)
        decay = rng.uniform(*decay_range)
        length = int(decay * 6 * RATE)
        t = np.arange(length) / RATE
        freq = rng.uniform(*freq_range) * (1 - 0.3 * t / t[-1])
        tone = np.sin(2 * np.pi * np.cumsum(freq) / RATE)
        click = rng.uniform(-1, 1, length) * np.exp(-t / 0.0015)
        drop = (0.7 * tone + 0.5 * click) * np.exp(-t / decay) * rng.exponential(gain)
        out[(start + np.arange(length)) % N] += drop
    return out


def grains(rng, per_second, density):
    """Estalos curtinhos de areia, mais densos onde a rajada aperta."""
    out = np.zeros(N)
    count = int(per_second * SECONDS)
    starts = rng.integers(N, size=count)
    keep = rng.random(count) < density[starts]
    for start in starts[keep]:
        length = int(rng.uniform(0.001, 0.004) * RATE)
        out[(start + np.arange(length)) % N] += rng.standard_normal(length) * np.hanning(length) * rng.exponential(1.0)
    return unit(shape(out, log_band(4200, 0.7)))


def rain(rng, heavy):
    t = np.arange(N) / RATE
    hiss = unit(shape(rng.standard_normal(N), log_band(1700 if heavy else 2600, 1.3 if heavy else 1.0)))
    swell = 0.85 + 0.15 * periodic_lfo(rng, [1, 2, 3], t)
    body = unit(shape(rng.standard_normal(N), log_band(220, 0.9)))
    patter = unit(drops(rng, 120 if heavy else 45, (1800, 5200), (0.004, 0.012), 1.0))
    if heavy:
        return 0.55 * hiss * swell + 0.35 * body + 0.22 * patter
    return 0.45 * hiss * swell + 0.15 * body + 0.32 * patter


def wind(rng, whistle, center=260, gust_cycles=(1, 2, 3, 5, 8), floor=0.45):
    t = np.arange(N) / RATE
    gust = periodic_lfo(rng, list(gust_cycles), t) ** 1.4
    low = unit(shape(rng.standard_normal(N), log_band(center, 1.0)))
    high = unit(shape(rng.standard_normal(N), log_band(center * 3.5, 0.8)))
    out = (floor + (1 - floor) * gust) * (0.7 * low + 0.6 * gust * high)
    tones = np.zeros(N)
    for rank, (freq, width) in enumerate([(620, 9), (760, 8), (930, 7), (1150, 7), (1380, 6)]):
        band = unit(shape(rng.standard_normal(N), narrow(freq, width)))
        tones += band * np.clip((gust - rank * 0.17) / 0.25, 0, 1) * 0.5
    return out + whistle * tones, gust


def cicadas(rng):
    t = np.arange(N) / RATE
    out = np.zeros(N)
    for center, buzz, cycles, gain in [(4600, 92, [2, 3], 1.0), (3700, 71, [1, 4], 0.6)]:
        band = unit(shape(rng.standard_normal(N), log_band(center, 0.18)))
        pulse = (0.5 + 0.5 * np.sin(2 * np.pi * buzz * t)) ** 2
        call = np.clip(periodic_lfo(rng, cycles, t) * 1.6 - 0.4, 0, 1)
        out += gain * band * pulse * call
    return out + 0.15 * unit(shape(rng.standard_normal(N), log_band(5000, 0.6)))


def fog(rng):
    t = np.arange(N) / RATE
    drone = unit(shape(rng.standard_normal(N), log_band(240, 0.45)))
    swell = 0.55 + 0.45 * periodic_lfo(rng, [1, 2], t)
    air = unit(shape(rng.standard_normal(N), log_band(700, 0.8)))
    return drone * swell + 0.15 * air * swell


def thunder(rng, close):
    length = int((6.0 if close else 7.0) * RATE)
    t = np.arange(length) / RATE
    brown = np.cumsum(rng.standard_normal(length))
    brown -= np.convolve(brown, np.ones(4001) / 4001, mode="same")
    freqs = np.fft.rfftfreq(length, 1.0 / RATE)
    low = np.fft.irfft(np.fft.rfft(brown) * np.exp(-0.5 * (freqs / (160 if close else 95)) ** 2), length)
    low = low / np.sqrt(np.mean(low ** 2)) * 0.35
    rolls = np.zeros(length)
    for _ in range(7 if close else 4):
        at = rng.uniform(0.1, 3.0)
        rolls += rng.uniform(0.4, 1.0) * np.exp(-0.5 * ((t - at) / rng.uniform(0.15, 0.5)) ** 2)
    attack = 0.02 if close else 0.5
    env = np.minimum(1.0, t / attack) * np.exp(-t / (1.6 if close else 2.2)) * (0.55 + rolls)
    out = low * env
    if close:
        crack = rng.standard_normal(length)
        crack = np.fft.irfft(np.fft.rfft(crack) * np.clip((freqs - 600) / 2000, 0, 1) * np.exp(-freqs / 9000), length)
        out += 0.6 * unit(crack) * np.exp(-t / 0.09) + 0.25 * unit(crack) * np.exp(-t / 0.5) * (rng.random(length) < 0.3)
    fade = np.minimum(1.0, (length - np.arange(length)) / (0.5 * RATE))
    return unit(out * fade) * THUNDER_PEAK


def loop(x):
    x = x / np.sqrt(np.mean(x ** 2)) * LOOP_RMS
    return np.tanh(x * 1.5) / 1.5


def write_ogg(name, samples):
    pcm = (np.clip(samples, -1, 1) * 32767).astype("<i2").tobytes()
    OUT.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory() as folder:
        source = Path(folder) / f"{name}.wav"
        with wave.open(str(source), "wb") as file:
            file.setnchannels(1)
            file.setsampwidth(2)
            file.setframerate(RATE)
            file.writeframes(pcm)
        # bitexact: o mesmo .ogg a cada vez, sem número de série sorteado.
        subprocess.run(
            ["ffmpeg", "-loglevel", "error", "-y", "-i", str(source),
             "-c:a", "libvorbis", "-q:a", "5",
             "-fflags", "+bitexact", "-flags:a", "+bitexact", str(OUT / f"{name}.ogg")],
            check=True,
        )
    print(f"{name}.ogg: {len(samples) / RATE:.1f} s")


def main():
    sounds = {
        "cloudy": lambda rng: shape(wind(rng, 0.0, center=200, gust_cycles=(1, 2, 3), floor=0.6)[0], log_band(300, 1.4)),
        "sunny": cicadas,
        "rain": lambda rng: rain(rng, False),
        "storm": lambda rng: rain(rng, True) + 0.35 * wind(rng, 0.0)[0],
        "snow": lambda rng: shape(wind(rng, 0.0, center=160, gust_cycles=(1, 2, 3), floor=0.5)[0], log_band(200, 1.0)),
        "fog": fog,
        "gale": lambda rng: wind(rng, 0.9)[0],
        "sandstorm": lambda rng: sandstorm(rng),
    }
    for index, (slug, make) in enumerate(sounds.items()):
        write_ogg(slug, loop(make(np.random.default_rng(SEED + index))))
    write_ogg("thunder_close", thunder(np.random.default_rng(SEED + 100), True))
    write_ogg("thunder_far", thunder(np.random.default_rng(SEED + 101), False))


def sandstorm(rng):
    sound, gust = wind(rng, 0.35)
    return sound + 0.45 * grains(rng, 900, 0.25 + 0.75 * gust)


if __name__ == "__main__":
    main()
