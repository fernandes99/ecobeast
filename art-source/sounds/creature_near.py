"""Gera o barulho dos Ecobeasts por perto (creature-sounds/04): o chão de cada
bioma e o rosnado, três variações de cada, iguais às prévias que o dono aprovou.

Tudo sai daqui, por síntese, sem gravação de terceiros, e rodar de novo dá os
mesmos sons.

Uso, na raiz do repositório: python -I art-source/sounds/creature_near.py
Escreve client/assets/sounds/creature_near/<tipo>_<n>.ogg (44,1 kHz, mono).
Precisa do numpy e do ffmpeg.
"""
import subprocess
import tempfile
import wave
from pathlib import Path

import numpy as np

RATE = 44100
OUT = Path(__file__).resolve().parents[2] / "client/assets/sounds/creature_near"
rng = np.random.default_rng(4242)


def filt(x, curve):
    n = len(x)
    f = np.fft.rfftfreq(n, 1.0 / RATE)
    return np.fft.irfft(np.fft.rfft(x) * curve(np.maximum(f, 1.0)), n)


def band(lo, hi, order=2):
    return lambda f: 1 / np.sqrt(1 + (lo / f) ** (2 * order)) / np.sqrt(1 + (f / hi) ** (2 * order))


def peaks(*items):
    return lambda f: sum(g * np.exp(-0.5 * ((f - c) / w) ** 2) for c, w, g in items) + 0.02


def unit(x):
    return x / (np.max(np.abs(x)) + 1e-9)


def secs(s):
    return int(s * RATE)


def smooth_noise(n, hz):
    """Uma curva aleatória lenta, de 0 a 1, para dar textura ao volume."""
    k = max(2, int(n * hz / RATE))
    return np.clip(np.interp(np.arange(n), np.linspace(0, n, k), rng.random(k)), 0, 1)


def stroke(length, lo, hi, crackle, crackle_band, texture_hz=45):
    """Uma passada pelo mato: chiado com textura e estalinhos de folha."""
    n = secs(length)
    t = np.linspace(0, 1, n)
    env = np.sin(np.pi * t ** rng.uniform(0.6, 1.0)) ** 2
    hiss = unit(filt(rng.standard_normal(n), band(lo, hi))) * (0.35 + 0.65 * smooth_noise(n, texture_hz))
    ticks = np.zeros(n)
    for at in rng.integers(0, n, int(crackle * length)):
        size = secs(rng.uniform(0.0008, 0.003))
        end = min(n, at + size)
        ticks[at:end] += rng.standard_normal(end - at) * np.hanning(end - at) * rng.exponential(1.0)
    ticks = unit(filt(ticks, band(*crackle_band))) if crackle else ticks
    return env * (0.7 * hiss + 0.6 * ticks)


def place(total, parts):
    out = np.zeros(secs(total))
    for at, sound in parts:
        start = secs(at)
        end = min(len(out), start + len(sound))
        out[start:end] += sound[: end - start]
    return out


def grass():
    parts, at = [], 0.0
    for _ in range(rng.integers(2, 4)):
        length = rng.uniform(0.22, 0.4)
        parts.append((at, stroke(length, 1800, 7000, 260, (2500, 8000)) * rng.uniform(0.6, 1.0)))
        at += length * rng.uniform(0.45, 0.75)
    return place(at + 0.5, parts)


def bush():
    parts, at = [], 0.0
    for _ in range(rng.integers(2, 4)):
        length = rng.uniform(0.25, 0.45)
        parts.append((at, stroke(length, 900, 5000, 520, (1500, 6000), 30) * rng.uniform(0.6, 1.0)))
        at += length * rng.uniform(0.5, 0.8)
    snap_at = rng.uniform(0.1, at)
    n = secs(0.12)
    t = np.arange(n) / RATE
    snap = unit(filt(rng.standard_normal(n) * np.exp(-t / 0.006), peaks((1300, 250, 1.0), (3100, 500, 0.6))))
    parts.append((snap_at, snap * 0.9))
    return place(at + 0.5, parts)


def gravel():
    total = rng.uniform(0.7, 1.0)
    out = np.zeros(secs(total + 0.4))
    count = rng.integers(9, 16)
    times = np.sort(rng.uniform(0, total, count) ** 1.3 / total ** 0.3)
    for index, at in enumerate(times):
        n = secs(0.06)
        t = np.arange(n) / RATE
        freq = rng.uniform(1800, 4800)
        ring = np.sin(2 * np.pi * freq * t) * np.exp(-t / rng.uniform(0.004, 0.012))
        knock = rng.standard_normal(n) * np.exp(-t / 0.002)
        stone = (0.8 * ring + 0.5 * knock) * rng.uniform(0.4, 1.0) * (1 - 0.5 * index / count)
        start = secs(at)
        out[start:start + n] += stone[: len(out) - start]
    roll = unit(filt(rng.standard_normal(len(out)), band(400, 2500))) * place(total + 0.4, [(0, np.hanning(secs(total)))])
    return out + 0.15 * roll


def sand():
    parts, at = [], 0.0
    for _ in range(rng.integers(2, 3)):
        length = rng.uniform(0.4, 0.6)
        parts.append((at, stroke(length, 3000, 11000, 1400, (4000, 12000), 80) * rng.uniform(0.6, 1.0)))
        at += length * rng.uniform(0.6, 0.85)
    return place(at + 0.5, parts)


def snow():
    out_parts, at = [], 0.0
    for _ in range(3):
        n = secs(rng.uniform(0.16, 0.24))
        t = np.linspace(0, 1, n)
        env = np.minimum(1, t / 0.15) * np.exp(-t * 3.5)
        grains = np.zeros(n)
        for g in rng.integers(0, n, int(n / RATE * 900)):
            size = secs(rng.uniform(0.0005, 0.002))
            end = min(n, g + size)
            grains[g:end] += rng.standard_normal(end - g) * rng.exponential(1.0)
        crunch = unit(filt(grains, band(700, 3500)))
        out_parts.append((at, crunch * env * rng.uniform(0.7, 1.0)))
        at += rng.uniform(0.28, 0.36)
    return place(at + 0.5, out_parts)


def bubble(freq, length, gain):
    n = secs(length)
    t = np.arange(n) / RATE
    f = freq * (1 + 0.8 * t / length)
    return np.sin(2 * np.pi * np.cumsum(f) / RATE) * np.exp(-t / (length / 3)) * gain


def splash():
    total = rng.uniform(0.7, 0.9)
    n = secs(total + 0.4)
    t = np.arange(n) / RATE
    body = unit(filt(rng.standard_normal(n), band(500, 5000))) * np.minimum(1, t / 0.01) * np.exp(-t / 0.12)
    parts = [(0, body)]
    for _ in range(rng.integers(5, 9)):
        parts.append((rng.uniform(0.02, total), bubble(rng.uniform(500, 1300), rng.uniform(0.03, 0.07), rng.uniform(0.2, 0.5))))
    drip = stroke(0.35, 2500, 8000, 300, (3000, 9000))
    parts.append((rng.uniform(0.15, 0.3), drip * 0.4))
    return place(total + 0.4, parts)


def deep():
    total = 1.0
    parts = []
    for _ in range(rng.integers(6, 11)):
        parts.append((rng.uniform(0, total), bubble(rng.uniform(180, 520), rng.uniform(0.05, 0.12), rng.uniform(0.3, 0.9))))
    out = place(total + 0.4, parts)
    return filt(out, band(120, 2500))


def growl(base, length, rough):
    n = secs(length)
    t = np.arange(n) / RATE
    shape = np.interp(t / length, [0, 0.2, 0.6, 1], [0.9, 1.12, 1.0, 0.78])
    jitter = 1 + 0.06 * (smooth_noise(n, 25) - 0.5)
    f0 = base * shape * jitter
    phase = np.cumsum(f0) / RATE
    source = np.zeros(n)
    for k in range(1, 40):
        if base * k > 4000:
            break
        source += np.sin(2 * np.pi * k * phase) / k ** 1.1
    source += 0.5 * np.sin(np.pi * phase)
    flutter = 1 + rough * np.sin(2 * np.pi * np.cumsum(rng.uniform(24, 34) * jitter) / RATE)
    flutter *= 0.6 + 0.4 * smooth_noise(n, 18)
    voice = unit(filt(source * flutter, peaks((420, 120, 1.0), (850, 180, 0.7), (2400, 400, 0.25))))
    breath = unit(filt(rng.standard_normal(n), band(300, 2200))) * 0.3
    env = np.minimum(1, t / 0.09) * np.minimum(1, (length - t) / 0.25) ** 1.5
    return np.tanh(2.2 * (voice + breath) * env) / np.tanh(2.2)


def grr():
    kind = rng.integers(3)
    if kind == 0:
        sound = growl(rng.uniform(70, 80), rng.uniform(1.0, 1.3), 0.7)
    elif kind == 1:
        sound = growl(rng.uniform(95, 115), rng.uniform(0.6, 0.8), 0.55)
    else:
        sound = np.concatenate([growl(rng.uniform(85, 95), 0.35, 0.6), np.zeros(secs(0.08)), growl(rng.uniform(80, 90), 0.6, 0.7)])
    return np.concatenate([sound, np.zeros(secs(0.3))])


def even(x, level=0.13):
    loud = np.abs(x) > 0.02 * np.max(np.abs(x))
    x = x / np.sqrt(np.mean(x[loud] ** 2)) * level
    return np.tanh(x * 1.4) / 1.4


def trim(x):
    loud = np.nonzero(np.abs(x) > 0.002)[0]
    return x[: loud[-1] + secs(0.05)] if len(loud) else x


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
    print(f"{name}.ogg: {len(samples) / RATE:.2f} s")


def main():
    # A ordem é a das prévias: a mesma semente só dá os mesmos sons nela.
    kinds = {
        "grass": grass,
        "bush": bush,
        "gravel": gravel,
        "sand": sand,
        "snow": snow,
        "splash": splash,
        "bubbles": deep,
        "growl": grr,
    }
    for kind, make in kinds.items():
        for index in range(1, 4):
            write_ogg(f"{kind}_{index}", trim(even(make())))


if __name__ == "__main__":
    main()
