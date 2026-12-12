"""Gera o som das Técnicas da board-battle/18 e /20 a /22 e /25 a /27 e /29 a /32 e /36 a /39 e /51 (board-battle/19 a /22, /25 a /27, /29 a /32, /36 a /39 e /51, e starter-skills/06 e /07), por síntese:
ruído em filtros, tons com a altura mudando e saturação leve. Cada som dura mais
ou menos o efeito da Técnica, porque os dois começam juntos; o impacto fica com o
som de dano. Tudo sai daqui: sem gravação de terceiros.

Uso, na raiz do repositório: python -I art-source/sounds/element_skills.py [slugs]
Escreve client/assets/sounds/skills/<slug>.wav (44,1 kHz, mono, 16 bits).
"""
import math
import random
import struct
import sys
import wave
import zlib
from pathlib import Path

RATE = 44100
PEAK = 0.7
## A cada quantas amostras o filtro recalcula o centro, quando ele muda.
FILTER_STEP = 16
OUT_DIR = Path(__file__).resolve().parents[2] / "client/assets/sounds/skills"

C5, E5, G5, C6 = 523.25, 659.26, 783.99, 1046.5
G4, B4, D5, G5_ = 392.0, 493.88, 587.33, 783.99
PENTATONIC = [1046.5, 1174.7, 1318.5, 1568.0, 1760.0, 2093.0, 2349.3, 2637.0]


# --- peças -----------------------------------------------------------------


def count_of(seconds):
    return int(seconds * RATE)


def curve(points, t):
    """Valor em t de uma linha por pontos (tempo, valor); um número vale para todo t."""
    if not isinstance(points, (list, tuple)):
        return points
    if t <= points[0][0]:
        return points[0][1]
    for (t0, v0), (t1, v1) in zip(points, points[1:]):
        if t <= t1:
            return v0 + (v1 - v0) * (t - t0) / (t1 - t0)
    return points[-1][1]


def noise(rng, seconds):
    return [rng.uniform(-1.0, 1.0) for _ in range(count_of(seconds))]


def _biquad(samples, freq, q, kind):
    out = []
    x1 = x2 = y1 = y2 = 0.0
    b0 = b1 = b2 = a1 = a2 = 0.0
    for index, x in enumerate(samples):
        if index % FILTER_STEP == 0:
            f = min(curve(freq, index / RATE), RATE * 0.45)
            w = 2.0 * math.pi * f / RATE
            alpha = math.sin(w) / (2.0 * q)
            cos_w = math.cos(w)
            a0 = 1.0 + alpha
            if kind == "band":
                b0, b1, b2 = alpha / a0, 0.0, -alpha / a0
            elif kind == "low":
                b0 = b2 = (1.0 - cos_w) / 2.0 / a0
                b1 = (1.0 - cos_w) / a0
            else:
                b0 = b2 = (1.0 + cos_w) / 2.0 / a0
                b1 = -(1.0 + cos_w) / a0
            a1, a2 = -2.0 * cos_w / a0, (1.0 - alpha) / a0
        y = b0 * x + b1 * x1 + b2 * x2 - a1 * y1 - a2 * y2
        x2, x1 = x1, x
        y2, y1 = y1, y
        out.append(y)
    return out


def band(samples, freq, q=1.0):
    """Passa-banda (receita RBJ, pico de 0 dB); o centro pode ser uma linha por pontos."""
    return _biquad(samples, freq, q, "band")


def low(samples, freq, q=0.707):
    return _biquad(samples, freq, q, "low")


def high(samples, freq, q=0.707):
    return _biquad(samples, freq, q, "high")


def tone(seconds, freq, harmonics=(1.0,), vibrato=(0.0, 0.0)):
    """Soma de harmônicos com a altura numa linha por pontos e um vibrato (Hz, fração)."""
    out = []
    phase = 0.0
    for index in range(count_of(seconds)):
        t = index / RATE
        f = curve(freq, t) * (1.0 + vibrato[1] * math.sin(2.0 * math.pi * vibrato[0] * t))
        phase += f / RATE
        out.append(sum(weight * math.sin(2.0 * math.pi * phase * (k + 1)) for k, weight in enumerate(harmonics)))
    return out


def shape(samples, points):
    """Multiplica pelo envelope de uma linha por pontos (tempo, volume)."""
    return [value * curve(points, index / RATE) for index, value in enumerate(samples)]


def decay(samples, seconds, attack=0.003):
    """Envelope de batida: sobe em `attack` e cai pela metade a cada `seconds` / 4."""
    out = []
    for index, value in enumerate(samples):
        t = index / RATE
        rise = min(1.0, t / attack) if attack > 0 else 1.0
        out.append(value * rise * math.exp(-t * 2.8 / seconds))
    return out


def flutter(rng, samples, speed, depth):
    """Volume que treme ao acaso (um ruído lento), para água e fogo não soarem parados."""
    out = []
    level = 0.0
    pull = speed / RATE
    for value in samples:
        level += (rng.uniform(-1.0, 1.0) - level) * pull
        out.append(value * (1.0 - depth + depth * (0.5 + 1.6 * level)))
    return out


def ping(freq, seconds, partials=((1.0, 1.0), (2.0, 0.3))):
    """Uma batida de sino ou cristal: parciais (múltiplo, peso) que somem juntas."""
    out = []
    for index in range(count_of(seconds)):
        t = index / RATE
        out.append(sum(weight * math.sin(2.0 * math.pi * freq * mult * t) for mult, weight in partials))
    return decay(out, seconds, 0.004)


def bubble(f0, seconds):
    """Uma bolha: um tom curto que sobe de altura e some."""
    return decay(tone(seconds, [(0.0, f0), (seconds, f0 * 1.9)]), seconds, 0.002)


def thud(f0, f1, seconds):
    """Um baque grave: um tom que desce e some."""
    return decay(tone(seconds, [(0.0, f0), (seconds, f1)], (1.0, 0.25)), seconds, 0.002)


def click(rng, freq, seconds, q=1.2):
    return decay(band(noise(rng, seconds), freq, q), seconds, 0.001)


def crackles(rng, length, per_second, start=0.0, end=None, weight=1.0, freq=3500.0):
    """Estalinhos de brasa em instantes sorteados."""
    end = length if end is None else end
    mix = [0.0] * count_of(length)
    for _ in range(int(per_second * (end - start))):
        at = rng.uniform(start, end - 0.01)
        add(mix, click(rng, rng.uniform(freq * 0.6, freq * 1.4), 0.006, 0.9), at, weight * rng.uniform(0.3, 1.0))
    return mix


def add(mix, layer, at=0.0, weight=1.0):
    start = count_of(at)
    for index, value in enumerate(layer):
        if start + index >= len(mix):
            break
        mix[start + index] += value * weight
    return mix


def silence(length):
    return [0.0] * count_of(length)


# --- os sons ---------------------------------------------------------------


def mordida_brasa(rng):
    """Mordida de lobo: um rosnado áspero que sobe, o estalo dos dentes se fechando com
    um baque, o rosnado que volta mais baixo e a brasa chiando."""
    length = 0.65
    mix = silence(length)
    growl = growl_voice(rng, 0.26, [(0.0, 95.0), (0.18, 150.0), (0.26, 175.0)])
    add(mix, shape(growl, [(0.0, 0.0), (0.04, 0.7), (0.2, 1.0), (0.26, 0.2)]), 0.0, 0.7)
    add(mix, click(rng, 3200.0, 0.02, 1.5), 0.22, 1.8)
    add(mix, click(rng, 4600.0, 0.015, 1.5), 0.236, 1.2)
    add(mix, thud(170.0, 50.0, 0.15), 0.22, 1.4)
    add(mix, decay(band(noise(rng, 0.09), 1800.0, 0.9), 0.08, 0.001), 0.22, 0.9)
    snarl = growl_voice(rng, 0.3, [(0.0, 130.0), (0.3, 80.0)])
    add(mix, shape(snarl, [(0.0, 0.0), (0.05, 0.6), (0.3, 0.0)]), 0.3, 0.7)
    sizzle = shape(band(noise(rng, 0.38), 4500.0, 1.5), [(0.0, 0.0), (0.03, 1.0), (0.38, 0.0)])
    add(mix, flutter(rng, sizzle, 40.0, 0.6), 0.25, 0.45)
    add(mix, crackles(rng, length, 50.0, 0.25, 0.6), 0.0, 0.7)
    return mix, 2.4


def growl_voice(rng, seconds, pitch):
    """Rosnado: dente de serra com a altura tremendo, volume vibrando (aspereza) e duas
    faixas de garganta, com um ruído rouco por cima."""
    voice = []
    phase = 0.0
    wobble = 0.0
    for index in range(count_of(seconds)):
        t = index / RATE
        wobble = wobble * 0.999 + rng.uniform(-1.0, 1.0) * 0.002
        phase = (phase + curve(pitch, t) * (1.0 + wobble) / RATE) % 1.0
        rasp = 1.0 - 0.55 * (0.5 + 0.5 * math.sin(2.0 * math.pi * 38.0 * t))
        voice.append((2.0 * phase - 1.0) * rasp)
    out = [value * 0.35 for value in voice]
    for freq, q, weight in ((500.0, 2.0, 3.0), (1300.0, 3.0, 1.6)):
        for index, value in enumerate(band(voice, freq, q)):
            out[index] += value * weight
    for index, value in enumerate(band(noise(rng, seconds), 1200.0, 1.2)):
        out[index] += value * 0.9
    return out


def fumaca_densa(rng):
    length = 0.6
    puff = low(noise(rng, length), [(0.0, 400.0), (0.2, 1400.0), (0.6, 500.0)], 0.9)
    mix = shape(puff, [(0.0, 0.0), (0.12, 1.0), (0.35, 0.7), (0.6, 0.0)])
    add(mix, shape(band(noise(rng, length), 900.0, 0.8), [(0.0, 0.0), (0.15, 0.6), (0.6, 0.0)]), 0.0, 0.5)
    return mix, 1.3


def presa_ignea(rng):
    length = 0.7
    mix = silence(length)
    add(mix, shape(band(noise(rng, 0.11), [(0.0, 1200.0), (0.11, 3000.0)], 1.4), [(0.0, 0.0), (0.1, 1.0), (0.11, 0.0)]), 0.0, 0.5)
    add(mix, thud(190.0, 50.0, 0.14), 0.12, 1.1)
    add(mix, click(rng, 3600.0, 0.025), 0.12, 1.5)
    add(mix, ping(1900.0, 0.09, ((1.0, 1.0), (1.39, 0.7))), 0.12, 0.25)
    roar = band(noise(rng, 0.56), 650.0, 0.9)
    roar = [a + b for a, b in zip(roar, low(noise(rng, 0.56), 900.0))]
    roar = shape(roar, [(0.0, 0.0), (0.1, 1.0), (0.3, 0.7), (0.56, 0.0)])
    add(mix, flutter(rng, roar, 25.0, 0.5), 0.14, 0.9)
    add(mix, crackles(rng, length, 60.0, 0.15, 0.6), 0.0, 0.8)
    return mix, 1.8


def chama_espiral(rng):
    length = 0.4
    mix = silence(length)
    add(mix, thud(120.0, 70.0, 0.07), 0.0, 0.6)
    whoosh = shape(band(noise(rng, length), [(0.0, 500.0), (0.3, 2600.0)], 1.2), [(0.0, 0.0), (0.04, 1.0), (0.25, 0.8), (0.4, 0.0)])
    add(mix, whoosh, 0.0, 1.0)
    roar = low(noise(rng, length), 700.0)
    roar = [value * (0.7 + 0.3 * math.sin(2.0 * math.pi * 18.0 * index / RATE)) for index, value in enumerate(roar)]
    add(mix, shape(roar, [(0.0, 0.0), (0.05, 1.0), (0.28, 0.7), (0.4, 0.0)]), 0.0, 0.7)
    add(mix, crackles(rng, length, 50.0, 0.02, 0.34), 0.0, 0.6)
    return mix, 1.6


def couraca_de_cinzas(rng):
    length = 0.9
    mix = silence(length)
    rise = [(0.0, 220.0), (0.6, 440.0)]
    for detune in (1.0, 1.006, 1.5):
        layer = tone(length, [(t, f * detune) for t, f in rise], (1.0, 0.35, 0.12), (12.0, 0.004))
        add(mix, shape(layer, [(0.0, 0.0), (0.1, 0.5), (0.6, 0.8), (0.75, 0.3), (0.9, 0.0)]), 0.0, 0.35)
    add(mix, crackles(rng, length, 30.0, 0.05, 0.7, freq=3000.0), 0.0, 0.5)
    add(mix, ping(1760.0, 0.28, ((1.0, 1.0), (1.5, 0.5), (2.76, 0.2))), 0.62, 0.7)
    return mix, 1.2


def erupcao_solar(rng):
    length = 0.65
    mix = silence(length)
    add(mix, decay(tone(0.45, [(0.0, 90.0), (0.45, 35.0)], (1.0, 0.3)), 0.4, 0.002), 0.0, 1.2)
    add(mix, decay(low(noise(rng, 0.2), 320.0), 0.18), 0.0, 1.4)
    rumble = shape(low(noise(rng, length), [(0.0, 180.0), (0.65, 110.0)], 1.2), [(0.0, 0.0), (0.03, 1.0), (0.5, 0.5), (0.65, 0.0)])
    add(mix, rumble, 0.0, 1.6)
    sizzle = shape(band(noise(rng, 0.6), 3000.0, 1.2), [(0.0, 0.0), (0.04, 1.0), (0.6, 0.0)])
    add(mix, flutter(rng, sizzle, 40.0, 0.6), 0.05, 0.35)
    add(mix, crackles(rng, length, 85.0, 0.05, 0.6, freq=2800.0), 0.0, 1.0)
    return mix, 2.0


def jato_de_mare(rng):
    length = 0.65
    mix = silence(length)
    jet = band(noise(rng, 0.5), [(0.0, 2200.0), (0.4, 3400.0)], 0.9)
    jet = shape(jet, [(0.0, 0.0), (0.02, 1.0), (0.38, 0.8), (0.5, 0.0)])
    add(mix, flutter(rng, jet, 30.0, 0.5), 0.0, 1.0)
    add(mix, decay(band(noise(rng, 0.22), 1500.0, 0.7), 0.2, 0.004), 0.42, 0.9)
    for _ in range(5):
        add(mix, bubble(rng.uniform(1500.0, 2600.0), 0.035), rng.uniform(0.44, 0.6), 0.25)
    return mix, 1.3


def espuma_densa(rng):
    length = 0.6
    mix = silence(length)
    for _ in range(22):
        add(mix, bubble(rng.uniform(500.0, 1400.0), rng.uniform(0.03, 0.06)), rng.uniform(0.0, 0.5), rng.uniform(0.4, 0.9))
    add(mix, shape(band(noise(rng, length), 5000.0, 1.0), [(0.0, 0.0), (0.1, 1.0), (0.6, 0.0)]), 0.0, 0.15)
    return mix, 1.1


def garra_de_mare(rng):
    length = 0.65
    mix = silence(length)
    for at in (0.04, 0.18, 0.32):
        swipe = band(noise(rng, 0.12), [(0.0, 3000.0), (0.12, 900.0)], 2.0)
        add(mix, decay(swipe, 0.12, 0.004), at, 1.0)
        for _ in range(2):
            add(mix, bubble(rng.uniform(1200.0, 2400.0), 0.035), at + rng.uniform(0.05, 0.12), 0.3)
    return mix, 2.5


def casca_fechada(rng):
    length = 0.65
    mix = silence(length)
    rise = low(tone(0.38, [(0.0, 300.0), (0.35, 700.0)], (1.0, 0.4, 0.15)), 1200.0)
    add(mix, shape(rise, [(0.0, 0.0), (0.3, 0.6), (0.38, 0.0)]), 0.0, 0.7)
    add(mix, decay(band(noise(rng, 0.2), 260.0, 8.0), 0.18, 0.002), 0.38, 3.0)
    add(mix, thud(110.0, 70.0, 0.16), 0.38, 1.0)
    add(mix, click(rng, 600.0, 0.03, 4.0), 0.38, 0.8)
    add(mix, ping(520.0, 0.25, ((1.0, 1.0), (2.0, 0.2))), 0.4, 0.25)
    return mix, 1.3


def lamina_d_agua(rng):
    length = 0.6
    mix = silence(length)
    swish = band(noise(rng, 0.22), [(0.0, 6000.0), (0.22, 1200.0)], 3.0)
    add(mix, shape(swish, [(0.0, 0.0), (0.06, 1.0), (0.22, 0.0)]), 0.0, 1.3)
    add(mix, decay(tone(0.12, [(0.0, 2400.0), (0.12, 1600.0)]), 0.1, 0.01), 0.02, 0.15)
    add(mix, decay(band(noise(rng, 0.35), 1800.0, 0.8), 0.3, 0.004), 0.2, 0.8)
    for _ in range(4):
        add(mix, bubble(rng.uniform(1300.0, 2500.0), 0.035), rng.uniform(0.24, 0.5), 0.25)
    return mix, 1.4


def mare_restauradora(rng):
    length = 0.9
    mix = silence(length)
    for index, freq in enumerate((C5, E5, G5, C6)):
        note = decay(tone(0.5, freq, (1.0, 0.3), (5.0, 0.004)), 0.5, 0.005)
        add(mix, note, index * 0.12, 0.5)
    for _ in range(10):
        add(mix, bubble(rng.uniform(1500.0, 3000.0), 0.04), rng.uniform(0.1, 0.75), 0.15)
    add(mix, shape(band(noise(rng, length), 2500.0, 1.0), [(0.0, 0.0), (0.4, 1.0), (0.9, 0.0)]), 0.0, 0.06)
    return mix, 1.0


def torrente(rng):
    length = 0.6
    rush = low(noise(rng, length), [(0.0, 800.0), (0.25, 2500.0), (0.6, 1200.0)], 0.9)
    rush = [a + b * 0.6 for a, b in zip(rush, band(noise(rng, length), 400.0, 0.7))]
    mix = flutter(rng, shape(rush, [(0.0, 0.0), (0.08, 1.0), (0.4, 0.9), (0.6, 0.0)]), 20.0, 0.4)
    add(mix, shape(low(noise(rng, length), 120.0), [(0.0, 0.0), (0.1, 1.0), (0.6, 0.0)]), 0.0, 1.6)
    return mix, 1.6


def muralha_de_coral(rng):
    length = 1.0
    mix = silence(length)
    add(mix, thud(150.0, 90.0, 0.12), 0.0, 0.6)
    for index, freq in enumerate(PENTATONIC[:7]):
        add(mix, ping(freq * 0.85, 0.2, ((1.0, 1.0), (2.76, 0.4))), index * 0.1, 0.45)
        add(mix, click(rng, 5000.0, 0.008), index * 0.1, 0.3)
    add(mix, thud(150.0, 90.0, 0.12), 0.62, 0.5)
    add(mix, shape(band(noise(rng, 0.4), 6000.0, 1.5), [(0.0, 0.0), (0.05, 1.0), (0.4, 0.0)]), 0.6, 0.12)
    return mix, 1.1


def maremoto(rng):
    length = 0.6
    mix = silence(length)
    swell = low(noise(rng, 0.34), [(0.0, 200.0), (0.32, 1800.0)], 1.0)
    add(mix, shape(swell, [(0.0, 0.0), (0.3, 1.0), (0.34, 0.6)]), 0.0, 1.0)
    add(mix, shape(tone(0.4, [(0.0, 60.0), (0.3, 90.0), (0.4, 50.0)]), [(0.0, 0.0), (0.28, 1.0), (0.4, 0.0)]), 0.0, 0.7)
    crash = high(noise(rng, 0.3), 300.0)
    crash = [a + b for a, b in zip(crash, band(noise(rng, 0.3), 1200.0, 0.7))]
    add(mix, flutter(rng, decay(crash, 0.3, 0.005), 30.0, 0.4), 0.3, 1.0)
    return mix, 1.8


def chicote_de_raiz(rng):
    length = 0.6
    mix = silence(length)
    swish = band(noise(rng, 0.26), [(0.0, 500.0), (0.26, 3500.0)], 2.0)
    add(mix, shape(swish, [(0.0, 0.0), (0.24, 1.0), (0.26, 0.0)]), 0.0, 1.8)
    add(mix, decay(noise(rng, 0.004), 0.004, 0.0), 0.26, 1.5)
    add(mix, decay(band(noise(rng, 0.05), 2500.0, 1.0), 0.04, 0.001), 0.26, 1.4)
    add(mix, thud(200.0, 120.0, 0.06), 0.26, 0.4)
    add(mix, shape(band(noise(rng, 0.3), 4000.0, 1.0), [(0.0, 0.5), (0.3, 0.0)]), 0.28, 0.4)
    return mix, 3.0


def esporos_sonolentos(rng):
    length = 0.7
    mix = silence(length)
    add(mix, shape(low(noise(rng, 0.18), 900.0), [(0.0, 0.0), (0.04, 1.0), (0.18, 0.0)]), 0.0, 0.8)
    sleepy = [(0.0, 880.0), (0.6, 440.0)]
    for ratio, weight in ((1.0, 0.45), (2.0 / 3.0, 0.3)):
        layer = tone(length, [(t, f * ratio) for t, f in sleepy], (1.0, 0.15), (5.0, 0.02))
        add(mix, shape(layer, [(0.0, 0.0), (0.08, 0.6), (0.5, 0.5), (0.7, 0.0)]), 0.0, weight)
    add(mix, shape(band(noise(rng, length), 7000.0, 1.5), [(0.0, 0.0), (0.2, 1.0), (0.7, 0.0)]), 0.0, 0.08)
    return mix, 1.0


def seiva_vital(rng):
    length = 0.6
    mix = silence(length)
    for at in (0.0, 0.04, 0.09, 0.13):
        add(mix, decay(band(noise(rng, 0.04), rng.uniform(600.0, 800.0), 8.0), 0.035, 0.002), at, 2.0)
    slurp = tone(0.5, [(0.0, 700.0), (0.3, 250.0), (0.5, 600.0)], (1.0, 0.3), (9.0, 0.03))
    add(mix, shape(slurp, [(0.0, 0.0), (0.06, 0.7), (0.4, 0.7), (0.5, 0.0)]), 0.0, 0.6)
    add(mix, ping(1568.0, 0.15), 0.42, 0.35)
    add(mix, ping(2093.0, 0.15), 0.47, 0.3)
    return mix, 1.3


def folha_navalha(rng):
    length = 0.45
    mix = silence(length)
    for at in (0.0, 0.1, 0.2):
        cut = band(noise(rng, 0.07), [(0.0, 7500.0), (0.07, 3000.0)], 4.0)
        add(mix, decay(cut, 0.07, 0.002), at, 1.6)
    add(mix, shape(band(noise(rng, 0.4), 3500.0, 0.8), [(0.0, 0.0), (0.1, 1.0), (0.4, 0.0)]), 0.0, 0.25)
    return mix, 3.0


def banho_de_sol(rng):
    length = 0.8
    mix = silence(length)
    for index, freq in enumerate((G4, B4, D5, G5_)):
        note = decay(tone(0.5, freq, (1.0, 0.35, 0.12), (4.0, 0.003)), 0.5, 0.02)
        add(mix, note, index * 0.1, 0.45)
    add(mix, ping(2349.3, 0.25), 0.4, 0.2)
    add(mix, ping(3136.0, 0.25), 0.5, 0.15)
    add(mix, shape(band(noise(rng, length), 1200.0, 0.6), [(0.0, 0.0), (0.3, 1.0), (0.8, 0.0)]), 0.0, 0.1)
    return mix, 1.0


def tempestade_de_petalas(rng):
    length = 0.5
    swirl = [(t, 1500.0 + 900.0 * math.sin(2.0 * math.pi * 7.0 * t)) for t in [i / 200.0 for i in range(101)]]
    mix = shape(band(noise(rng, length), swirl, 2.0), [(0.0, 0.0), (0.06, 1.0), (0.35, 0.8), (0.5, 0.0)])
    for _ in range(5):
        add(mix, ping(rng.choice(PENTATONIC[2:]), 0.12), rng.uniform(0.05, 0.38), 0.18)
    return mix, 1.2


def explosao_florida(rng):
    length = 0.6
    mix = silence(length)
    add(mix, thud(160.0, 50.0, 0.25), 0.0, 1.2)
    add(mix, decay(low(noise(rng, 0.15), 1500.0), 0.12, 0.002), 0.0, 1.0)
    for index, freq in enumerate((1046.5, 1318.5, 1568.0, 2093.0, 2637.0)):
        add(mix, ping(freq, 0.2), 0.08 + index * 0.07, 0.3)
    add(mix, decay(band(noise(rng, 0.4), 3000.0, 0.8), 0.35, 0.01), 0.02, 0.3)
    return mix, 1.4


def uivo(rng):
    """Uivo de lobo: uma voz que sobe, segura com vibrato e cai no fim, com cor de "u"
    e um sopro por cima."""
    length = 0.9
    pitch = [(0.0, 300.0), (0.18, 560.0), (0.55, 640.0), (0.9, 420.0)]
    voice = tone(length, pitch, (1.0, 0.45, 0.2, 0.08), (5.5, 0.015))
    mix = [value * 0.4 for value in voice]
    for freq, q, weight in ((380.0, 2.5, 2.0), (900.0, 3.0, 0.8)):
        add(mix, band(voice, freq, q), 0.0, weight)
    add(mix, band(noise(rng, length), [(0.0, 900.0), (0.9, 1400.0)], 1.5), 0.0, 0.35)
    return shape(mix, [(0.0, 0.0), (0.08, 0.7), (0.2, 1.0), (0.65, 0.9), (0.9, 0.0)]), 1.0


def patada(rng):
    """Patada: um zunido curto da pata vindo, um baque pesado e um estalo de impacto."""
    length = 0.45
    mix = silence(length)
    swing = band(noise(rng, 0.1), [(0.0, 600.0), (0.1, 1800.0)], 1.5)
    add(mix, shape(swing, [(0.0, 0.0), (0.09, 1.0), (0.1, 0.0)]), 0.0, 0.8)
    add(mix, thud(140.0, 45.0, 0.2), 0.1, 1.5)
    add(mix, decay(low(noise(rng, 0.12), 900.0), 0.1, 0.001), 0.1, 1.2)
    add(mix, click(rng, 2400.0, 0.02, 1.0), 0.1, 1.0)
    add(mix, crackles(rng, length, 40.0, 0.12, 0.3, freq=2000.0), 0.0, 0.5)
    return mix, 2.2


def olhar_manhoso(rng):
    """Olhar Manhoso: um brilho agudo do olhar, um tom grave e sinuoso que desce e a
    defesa trincando em cacos."""
    length = 0.9
    mix = silence(length)
    add(mix, ping(2637.0, 0.25, ((1.0, 1.0), (1.5, 0.4))), 0.0, 0.5)
    sly = tone(0.6, [(0.0, 330.0), (0.6, 196.0)], (1.0, 0.3), (3.0, 0.03))
    add(mix, shape(sly, [(0.0, 0.0), (0.1, 0.6), (0.45, 0.5), (0.6, 0.0)]), 0.05, 0.6)
    add(mix, click(rng, 3800.0, 0.03, 1.2), 0.45, 1.3)
    for _ in range(7):
        add(mix, ping(rng.uniform(2800.0, 5200.0), 0.08, ((1.0, 1.0), (2.4, 0.3))), rng.uniform(0.46, 0.62), 0.3)
    add(mix, decay(band(noise(rng, 0.2), 5000.0, 1.0), 0.15, 0.002), 0.45, 0.5)
    return mix, 1.3


def lufada_cortante(rng):
    """Lufada Cortante: uma rajada que corta rápido do agudo para o médio, com um
    assobio de lâmina."""
    length = 0.45
    mix = silence(length)
    gust = band(noise(rng, 0.4), [(0.0, 5500.0), (0.4, 1400.0)], 2.5)
    add(mix, shape(gust, [(0.0, 0.0), (0.04, 1.0), (0.2, 0.6), (0.4, 0.0)]), 0.0, 1.4)
    add(mix, shape(tone(0.3, [(0.0, 2200.0), (0.3, 900.0)]), [(0.0, 0.0), (0.03, 1.0), (0.3, 0.0)]), 0.0, 0.25)
    add(mix, shape(low(noise(rng, 0.4), 500.0), [(0.0, 0.0), (0.05, 1.0), (0.4, 0.0)]), 0.0, 0.5)
    return mix, 1.6


def danca_do_vento(rng):
    """Dança do Vento: um vento que gira em volta, com o filtro indo e vindo, e notas leves
    que sobem."""
    length = 0.7
    swirl = [(t, 1300.0 + 700.0 * math.sin(2.0 * math.pi * 5.0 * t)) for t in [i / 200.0 for i in range(141)]]
    mix = shape(band(noise(rng, length), swirl, 2.0), [(0.0, 0.0), (0.1, 1.0), (0.5, 0.8), (0.7, 0.0)])
    for index, freq in enumerate((1318.5, 1568.0, 1760.0, 2093.0)):
        add(mix, ping(freq, 0.18), 0.1 + index * 0.1, 0.22)
    return mix, 2.0


def ciclone(rng):
    """Ciclone: um redemoinho que ronca e gira rápido, com um assobio que sobe."""
    length = 0.7
    spin = [(t, 900.0 + 600.0 * math.sin(2.0 * math.pi * 11.0 * t)) for t in [i / 200.0 for i in range(141)]]
    roar = band(noise(rng, length), spin, 1.5)
    mix = shape(roar, [(0.0, 0.0), (0.08, 1.0), (0.5, 0.9), (0.7, 0.0)])
    add(mix, shape(low(noise(rng, length), 160.0), [(0.0, 0.0), (0.1, 1.0), (0.7, 0.0)]), 0.0, 1.5)
    whistle = tone(length, [(0.0, 700.0), (0.6, 1500.0)], (1.0,), (11.0, 0.03))
    add(mix, shape(whistle, [(0.0, 0.0), (0.15, 0.6), (0.55, 0.6), (0.7, 0.0)]), 0.0, 0.18)
    return mix, 2.6


def lamina_sombria(rng):
    """Lâmina Sombria: um "shing" de lâmina, um corte que desce e um zumbido grave e
    sombrio que pulsa e some."""
    length = 0.5
    mix = silence(length)
    add(mix, ping(3200.0, 0.12, ((1.0, 1.0), (1.47, 0.6), (2.31, 0.3))), 0.0, 0.35)
    cut = band(noise(rng, 0.2), [(0.0, 4500.0), (0.2, 900.0)], 2.5)
    add(mix, shape(cut, [(0.0, 0.0), (0.04, 1.0), (0.2, 0.0)]), 0.02, 1.3)
    add(mix, shape(low(noise(rng, 0.4), 300.0), [(0.0, 0.0), (0.06, 1.0), (0.4, 0.0)]), 0.02, 1.0)
    dark = [a + b for a, b in zip(tone(0.45, 110.0, (1.0, 0.4)), tone(0.45, 116.0, (1.0, 0.4)))]
    add(mix, shape(dark, [(0.0, 0.0), (0.08, 0.5), (0.45, 0.0)]), 0.05, 0.4)
    return mix, 1.7


def pinca_de_aco(rng):
    """Pinça de Aço: um rangido de metal abrindo, o estalo da pinça fechando com um
    tinido e o aperto rangendo."""
    length = 0.7
    mix = silence(length)
    creak = band(noise(rng, 0.25), [(0.0, 900.0), (0.25, 1600.0)], 6.0)
    add(mix, shape(creak, [(0.0, 0.0), (0.05, 1.0), (0.25, 0.6)]), 0.0, 2.0)
    add(mix, ping(900.0, 0.3, ((1.0, 1.0), (1.49, 0.7), (2.33, 0.45))), 0.26, 0.8)
    add(mix, thud(150.0, 60.0, 0.12), 0.26, 1.0)
    add(mix, click(rng, 3000.0, 0.02, 1.2), 0.26, 1.4)
    grind = band(noise(rng, 0.3), 2500.0, 3.0)
    add(mix, flutter(rng, shape(grind, [(0.0, 0.0), (0.05, 1.0), (0.3, 0.0)]), 60.0, 0.7), 0.34, 0.8)
    return mix, 1.8


def garra_de_picareta(rng):
    """Garra de Picareta: três garras de metal raspando, o golpe cravando na pedra e o
    chão se partindo em lascas."""
    length = 0.6
    mix = silence(length)
    for at in (0.0, 0.05, 0.1):
        scrape = band(noise(rng, 0.08), [(0.0, 6000.0), (0.08, 2500.0)], 5.0)
        add(mix, decay(scrape, 0.08, 0.002), at, 1.6)
    add(mix, thud(130.0, 45.0, 0.2), 0.15, 1.4)
    add(mix, click(rng, 1800.0, 0.03, 1.0), 0.15, 1.2)
    add(mix, ping(1800.0, 0.2, ((1.0, 1.0), (2.7, 0.3))), 0.15, 0.3)
    add(mix, crackles(rng, length, 90.0, 0.16, 0.45, freq=1500.0), 0.0, 1.0)
    return mix, 2.0


def beliscao(rng):
    """Beliscão: o estalo seco de uma pinça pequena se fechando duas vezes, com um
    guinchinho."""
    length = 0.4
    mix = silence(length)
    for at in (0.02, 0.14):
        add(mix, click(rng, 2800.0, 0.015, 1.5), at, 1.5)
        add(mix, thud(240.0, 120.0, 0.05), at, 0.5)
    add(mix, decay(tone(0.07, [(0.0, 1200.0), (0.07, 1800.0)]), 0.07, 0.005), 0.15, 0.25)
    return mix, 3.2


def couraca(rng):
    """Couraça: um zumbido metálico que sobe enquanto o corpo endurece e uma batida de
    bigorna no fim."""
    length = 0.65
    mix = silence(length)
    hum = tone(0.36, [(0.0, 200.0), (0.34, 420.0)], (1.0, 0.5, 0.33, 0.25), (14.0, 0.01))
    add(mix, shape(low(hum, 1800.0), [(0.0, 0.0), (0.1, 0.5), (0.34, 0.8), (0.36, 0.0)]), 0.0, 0.6)
    add(mix, ping(600.0, 0.3, ((1.0, 1.0), (2.5, 0.6), (4.0, 0.3))), 0.35, 0.9)
    add(mix, thud(120.0, 60.0, 0.12), 0.35, 1.0)
    add(mix, click(rng, 2500.0, 0.02, 1.0), 0.35, 1.0)
    return mix, 1.5


def geada_silenciosa(rng):
    """Geada Silenciosa: um chiado de gelo bem baixo se espalhando e tinidos de cristal
    leves e soltos."""
    length = 0.5
    mix = shape(band(noise(rng, length), [(0.0, 6000.0), (0.5, 8000.0)], 2.0), [(0.0, 0.0), (0.1, 1.0), (0.5, 0.0)])
    mix = [value * 0.35 for value in mix]
    for _ in range(9):
        add(mix, ping(rng.uniform(3000.0, 6000.0), 0.1, ((1.0, 1.0), (2.76, 0.3))), rng.uniform(0.0, 0.4), rng.uniform(0.15, 0.35))
    return mix, 1.0


def nuvem_de_poeira(rng):
    """Nuvem de Poeira: um sopro seco que levanta e se espalha, com grãos de areia
    chiando."""
    length = 0.6
    puff = low(noise(rng, length), [(0.0, 500.0), (0.2, 2200.0), (0.6, 800.0)], 0.8)
    mix = shape(puff, [(0.0, 0.0), (0.08, 1.0), (0.35, 0.6), (0.6, 0.0)])
    add(mix, crackles(rng, length, 260.0, 0.03, 0.55, weight=0.25, freq=5000.0), 0.0, 1.0)
    add(mix, shape(band(noise(rng, length), 3000.0, 1.0), [(0.0, 0.0), (0.1, 0.5), (0.6, 0.0)]), 0.0, 0.4)
    return mix, 1.5


def floco_cortante(rng):
    """Floco Cortante: um "tsing" de cristal, um corte agudo e rápido e cacos de gelo
    tilintando."""
    length = 0.4
    mix = silence(length)
    add(mix, ping(4200.0, 0.2, ((1.0, 1.0), (1.41, 0.6), (2.76, 0.3))), 0.0, 0.6)
    cut = band(noise(rng, 0.1), [(0.0, 8000.0), (0.1, 4000.0)], 4.0)
    add(mix, decay(cut, 0.1, 0.002), 0.02, 1.5)
    for _ in range(6):
        add(mix, ping(rng.uniform(3500.0, 6500.0), 0.06, ((1.0, 1.0), (2.4, 0.3))), rng.uniform(0.08, 0.25), 0.3)
    return mix, 1.6


def arremesso_de_torrao(rng):
    """Arremesso de Torrão: o zunido do torrão voando, o baque pesado de terra e o
    torrão se desfazendo."""
    length = 0.55
    mix = silence(length)
    throw = band(noise(rng, 0.16), [(0.0, 400.0), (0.16, 1200.0)], 1.5)
    add(mix, shape(throw, [(0.0, 0.0), (0.14, 1.0), (0.16, 0.0)]), 0.0, 0.8)
    add(mix, thud(120.0, 40.0, 0.22), 0.15, 1.5)
    add(mix, decay(low(noise(rng, 0.15), 700.0), 0.12, 0.001), 0.15, 1.3)
    add(mix, crackles(rng, length, 110.0, 0.16, 0.45, freq=900.0), 0.0, 0.9)
    return mix, 2.2


def manto_de_neve(rng):
    """Manto de Neve: neve girando em volta, macia, com sininhos de gelo que descem."""
    length = 0.7
    swirl = [(t, 5000.0 + 1500.0 * math.sin(2.0 * math.pi * 4.0 * t)) for t in [i / 200.0 for i in range(141)]]
    mix = shape(band(noise(rng, length), swirl, 1.8), [(0.0, 0.0), (0.12, 1.0), (0.5, 0.8), (0.7, 0.0)])
    for index, freq in enumerate((2637.0, 2349.3, 2093.0, 1760.0)):
        add(mix, ping(freq, 0.25, ((1.0, 1.0), (2.76, 0.25))), 0.08 + index * 0.11, 0.3)
    add(mix, shape(low(noise(rng, length), 400.0), [(0.0, 0.0), (0.2, 1.0), (0.7, 0.0)]), 0.0, 0.3)
    return mix, 1.2


def eco_mental(rng):
    """Eco Mental: um tom estranho e trêmulo que se repete três vezes, cada vez mais baixo
    e mais longe."""
    length = 0.6
    mix = silence(length)
    voice = tone(0.22, [(0.0, 520.0), (0.11, 780.0), (0.22, 600.0)], (1.0, 0.4, 0.2), (13.0, 0.03))
    ring = [value * math.sin(2.0 * math.pi * 90.0 * index / RATE) for index, value in enumerate(voice)]
    call = shape([a * 0.6 + b * 0.5 for a, b in zip(voice, ring)], [(0.0, 0.0), (0.03, 1.0), (0.18, 0.6), (0.22, 0.0)])
    for index, weight in enumerate((1.0, 0.55, 0.3)):
        add(mix, low(call, 4000.0 - index * 1200.0), index * 0.15, weight)
    add(mix, shape(band(noise(rng, length), 6000.0, 1.5), [(0.0, 0.0), (0.2, 1.0), (0.6, 0.0)]), 0.0, 0.08)
    return mix, 1.3


def garra_de_pedra(rng):
    """Garra de Pedra: um golpe pesado de garra e pedra rangendo e se partindo."""
    length = 0.55
    mix = silence(length)
    swipe = band(noise(rng, 0.16), [(0.0, 2500.0), (0.16, 600.0)], 2.0)
    add(mix, decay(swipe, 0.16, 0.004), 0.0, 1.3)
    add(mix, thud(110.0, 45.0, 0.18), 0.08, 1.3)
    add(mix, crackles(rng, length, 140.0, 0.08, 0.4, freq=1200.0), 0.0, 1.0)
    grind = band(noise(rng, 0.25), 900.0, 3.0)
    add(mix, flutter(rng, shape(grind, [(0.0, 0.0), (0.04, 1.0), (0.25, 0.0)]), 50.0, 0.7), 0.1, 0.8)
    return mix, 2.2


def garra_do_eclipse(rng):
    """Garra do Eclipse: a escuridão puxando o ar para dentro, um risco fundo de garra e
    um zumbido grave e desafinado que fica no ar."""
    length = 0.6
    mix = silence(length)
    pull = band(noise(rng, 0.18), [(0.0, 300.0), (0.18, 1400.0)], 1.2)
    add(mix, shape(pull, [(0.0, 0.0), (0.16, 1.0), (0.18, 0.0)]), 0.0, 0.7)
    for at in (0.16, 0.2):
        slash = band(noise(rng, 0.12), [(0.0, 3500.0), (0.12, 700.0)], 2.5)
        add(mix, decay(slash, 0.12, 0.002), at, 1.3)
    add(mix, thud(95.0, 40.0, 0.2), 0.17, 1.1)
    dark = [a + b for a, b in zip(tone(0.42, 82.0, (1.0, 0.5, 0.25)), tone(0.42, 87.0, (1.0, 0.5, 0.25)))]
    add(mix, shape(low(dark, 900.0), [(0.0, 0.0), (0.06, 0.6), (0.42, 0.0)]), 0.18, 0.5)
    return mix, 1.8


def martelo_de_ferro(rng):
    """Martelo de Ferro: o punho pesado cortando o ar, a pancada de ferro na bigorna,
    que ressoa, e as faíscas estalando."""
    length = 0.6
    mix = silence(length)
    swing = band(noise(rng, 0.12), [(0.0, 300.0), (0.12, 900.0)], 1.2)
    add(mix, shape(swing, [(0.0, 0.0), (0.11, 1.0), (0.12, 0.0)]), 0.0, 0.7)
    add(mix, thud(140.0, 38.0, 0.22), 0.12, 1.6)
    add(mix, click(rng, 2200.0, 0.025, 1.0), 0.12, 1.6)
    add(mix, ping(780.0, 0.45, ((1.0, 1.0), (2.76, 0.6), (5.4, 0.35), (8.9, 0.15))), 0.12, 0.8)
    add(mix, crackles(rng, length, 120.0, 0.13, 0.4, weight=0.8, freq=5500.0), 0.0, 1.0)
    return mix, 2.0


def lanca_de_cristal(rng):
    """Lança de Cristal: o cristal crescendo num brilho que sobe, a ponta furando o ar
    num estalo agudo e a lança se desfazendo em cacos."""
    length = 0.65
    mix = silence(length)
    grow = tone(0.2, [(0.0, 1800.0), (0.2, 3600.0)], (1.0, 0.3), (22.0, 0.01))
    add(mix, shape(grow, [(0.0, 0.0), (0.18, 1.0), (0.2, 0.0)]), 0.0, 0.25)
    add(mix, shape(band(noise(rng, 0.2), [(0.0, 3000.0), (0.2, 7000.0)], 3.0), [(0.0, 0.0), (0.2, 1.0)]), 0.0, 0.6)
    add(mix, decay(band(noise(rng, 0.06), 6500.0, 3.0), 0.06, 0.001), 0.2, 1.6)
    add(mix, ping(3500.0, 0.25, ((1.0, 1.0), (1.41, 0.6), (2.76, 0.3))), 0.2, 0.6)
    for _ in range(9):
        add(mix, ping(rng.uniform(3000.0, 6500.0), 0.07, ((1.0, 1.0), (2.4, 0.3))), rng.uniform(0.32, 0.55), rng.uniform(0.2, 0.4))
    return mix, 1.6


def inverno_mudo(rng):
    """Inverno Mudo: uma rajada gelada que cresce e se corta de repente, deixando um
    brilho fino e o gelo estalando no silêncio."""
    length = 0.7
    mix = silence(length)
    gust = band(noise(rng, 0.3), [(0.0, 900.0), (0.28, 3500.0)], 1.0)
    add(mix, shape(gust, [(0.0, 0.0), (0.26, 1.0), (0.3, 0.0)]), 0.0, 1.0)
    add(mix, shape(low(noise(rng, 0.3), 500.0), [(0.0, 0.0), (0.26, 1.0), (0.3, 0.0)]), 0.0, 0.6)
    hush = shape(tone(0.4, 4186.0, (1.0,), (6.0, 0.004)), [(0.0, 0.0), (0.05, 1.0), (0.4, 0.0)])
    add(mix, hush, 0.3, 0.12)
    for index, at in enumerate((0.32, 0.41, 0.53)):
        add(mix, click(rng, 2500.0 - index * 400.0, 0.03, 2.0), at, 0.9 - index * 0.2)
        add(mix, ping(rng.uniform(3500.0, 5000.0), 0.08, ((1.0, 1.0), (2.76, 0.3))), at, 0.2)
    return mix, 1.5


def grito_congelado(rng):
    """Grito Congelado: um grito fantasma que desce e treme, preso num eco gelado, com o
    gelo chiando por baixo."""
    length = 0.75
    mix = silence(length)
    pitch = [(0.0, 700.0), (0.08, 900.0), (0.45, 420.0)]
    voice = tone(0.45, pitch, (1.0, 0.6, 0.45, 0.3, 0.2), (9.0, 0.05))
    scream = [0.0] * len(voice)
    for freq, q, weight in ((900.0, 3.0, 1.0), (2600.0, 4.0, 0.7)):
        for index, value in enumerate(band(voice, freq, q)):
            scream[index] += value * weight
    for index, value in enumerate(band(noise(rng, 0.45), 2200.0, 1.5)):
        scream[index] += value * 0.4
    scream = shape(scream, [(0.0, 0.0), (0.04, 1.0), (0.3, 0.7), (0.45, 0.0)])
    for index, weight in enumerate((1.0, 0.4, 0.18)):
        add(mix, low(scream, 6000.0 - index * 2000.0), index * 0.13, weight)
    frost = shape(band(noise(rng, length), 7000.0, 2.0), [(0.0, 0.0), (0.15, 1.0), (0.75, 0.0)])
    add(mix, frost, 0.0, 0.25)
    return mix, 1.6


def palavra_guardada(rng):
    """Foco Restaurador (slug palavra_guardada): um sussurro baixinho e um acorde calmo que se abre, nota a nota,
    com um brilho que sobe no fim."""
    length = 0.75
    mix = silence(length)
    whisper = shape(band(noise(rng, 0.22), 2500.0, 1.8), [(0.0, 0.0), (0.06, 1.0), (0.22, 0.0)])
    add(mix, flutter(rng, whisper, 30.0, 0.6), 0.0, 0.35)
    for index, freq in enumerate((C5, E5, G5, C6)):
        note = shape(tone(0.6 - index * 0.08, freq, (1.0, 0.25), (5.0, 0.004)), [(0.0, 0.0), (0.05, 1.0), (0.5 - index * 0.08, 0.0)])
        add(mix, note, 0.12 + index * 0.08, 0.32)
    for index, freq in enumerate(PENTATONIC[3:]):
        add(mix, ping(freq, 0.12, ((1.0, 1.0), (2.0, 0.2))), 0.45 + index * 0.04, 0.15)
    return mix, 1.2


def pena_afiada(rng):
    """Pena Afiada: um "fiu" curto e agudo da pena cortando o ar e um tique seco quando ela
    crava."""
    length = 0.45
    mix = silence(length)
    dart = band(noise(rng, 0.25), [(0.0, 3000.0), (0.25, 7000.0)], 3.0)
    add(mix, shape(dart, [(0.0, 0.0), (0.03, 1.0), (0.18, 0.5), (0.25, 0.0)]), 0.0, 1.3)
    add(mix, shape(tone(0.2, [(0.0, 1800.0), (0.2, 3200.0)]), [(0.0, 0.0), (0.02, 1.0), (0.2, 0.0)]), 0.0, 0.18)
    add(mix, click(rng, 4200.0, 0.06), 0.24, 0.9)
    add(mix, decay(band(noise(rng, 0.15), 1200.0, 1.2), 0.1, 0.002), 0.24, 0.35)
    return mix, 1.6


def vento_a_favor(rng):
    """Vento a Favor: uma brisa que cresce por trás, com o filtro subindo, e três notas leves
    que sobem, o empurrão do vento."""
    length = 0.65
    breeze = band(noise(rng, length), [(0.0, 700.0), (0.45, 2600.0), (0.65, 3200.0)], 1.6)
    mix = shape(breeze, [(0.0, 0.0), (0.2, 1.0), (0.45, 0.8), (0.65, 0.0)])
    add(mix, shape(low(noise(rng, length), 300.0), [(0.0, 0.0), (0.2, 1.0), (0.65, 0.0)]), 0.0, 0.6)
    for index, freq in enumerate((G5, C6, PENTATONIC[4])):
        add(mix, ping(freq, 0.2), 0.18 + index * 0.1, 0.24)
    return mix, 1.8


def rajada_de_penas(rng):
    """Rajada de Penas: quatro "fius" de pena em seguida, cada um um pouco mais agudo, com
    o farfalhar das penas por baixo."""
    length = 0.65
    mix = silence(length)
    for index in range(4):
        start = 1800.0 + index * 400.0
        dart = band(noise(rng, 0.16), [(0.0, start), (0.16, start * 2.2)], 3.0)
        add(mix, shape(dart, [(0.0, 0.0), (0.02, 1.0), (0.16, 0.0)]), index * 0.12, 1.0)
        add(mix, click(rng, 3800.0, 0.04), index * 0.12 + 0.12, 0.45)
    rustle = flutter(rng, band(noise(rng, length), 4500.0, 0.8), 40.0, 0.8)
    add(mix, shape(rustle, [(0.0, 0.0), (0.05, 1.0), (0.5, 0.6), (0.65, 0.0)]), 0.0, 0.3)
    return mix, 1.6


def nuvem_de_penas(rng):
    """Nuvem de Penas: um sopro que espalha as penas e um farfalhar macio que treme e vai
    caindo devagar."""
    length = 0.75
    mix = silence(length)
    puff = band(noise(rng, 0.3), [(0.0, 900.0), (0.3, 2200.0)], 1.2)
    add(mix, shape(puff, [(0.0, 0.0), (0.05, 1.0), (0.3, 0.0)]), 0.0, 0.9)
    rustle = flutter(rng, band(noise(rng, 0.7), [(0.0, 5000.0), (0.7, 2500.0)], 1.0), 24.0, 0.9)
    add(mix, shape(rustle, [(0.0, 0.0), (0.12, 1.0), (0.45, 0.7), (0.7, 0.0)]), 0.05, 0.8)
    for index, freq in enumerate((PENTATONIC[6], PENTATONIC[4], PENTATONIC[2])):
        add(mix, ping(freq, 0.14, ((1.0, 1.0),)), 0.25 + index * 0.13, 0.1)
    return mix, 1.5


def vendaval(rng):
    """Vendaval: uma ventania forte que ronca e cresce, com um uivo de vento que treme e
    desce, e o rumor grave do redemoinho que fica."""
    length = 0.8
    gust = band(noise(rng, length), [(0.0, 600.0), (0.25, 1800.0), (0.8, 900.0)], 1.2)
    mix = shape(gust, [(0.0, 0.0), (0.12, 1.0), (0.55, 0.9), (0.8, 0.0)])
    add(mix, shape(low(noise(rng, length), 140.0), [(0.0, 0.0), (0.15, 1.0), (0.8, 0.0)]), 0.0, 1.6)
    howl = tone(0.65, [(0.0, 900.0), (0.25, 1250.0), (0.65, 700.0)], (1.0, 0.3), (7.0, 0.04))
    add(mix, shape(howl, [(0.0, 0.0), (0.12, 0.7), (0.5, 0.5), (0.65, 0.0)]), 0.05, 0.16)
    return mix, 2.4


def rasante(rng):
    """Rasante: o assobio do mergulho, que desce de altura como quem passa rápido, e o
    tapa pesado das asas abertas no fim."""
    length = 0.55
    mix = silence(length)
    dive = band(noise(rng, 0.35), [(0.0, 4200.0), (0.35, 1200.0)], 2.2)
    add(mix, shape(dive, [(0.0, 0.0), (0.2, 1.0), (0.35, 0.3)]), 0.0, 1.1)
    add(mix, shape(tone(0.32, [(0.0, 1600.0), (0.32, 650.0)]), [(0.0, 0.0), (0.18, 0.8), (0.32, 0.0)]), 0.0, 0.16)
    flap = shape(low(noise(rng, 0.18), 900.0), [(0.0, 0.0), (0.008, 1.0), (0.18, 0.0)])
    add(mix, flap, 0.33, 1.4)
    add(mix, thud(160.0, 70.0, 0.2), 0.33, 0.8)
    return mix, 1.8


def bicada_de_folha(rng):
    """Bicada de Folha: um farfalhar curto das folhas do bico vindo e a bicada seca, de
    madeira, com um baque leve."""
    length = 0.4
    mix = silence(length)
    rustle = flutter(rng, band(noise(rng, 0.18), 3500.0, 1.0), 45.0, 0.8)
    add(mix, shape(rustle, [(0.0, 0.0), (0.04, 1.0), (0.18, 0.0)]), 0.0, 0.8)
    add(mix, click(rng, 1900.0, 0.05, 2.0), 0.16, 1.2)
    add(mix, ping(820.0, 0.08, ((1.0, 1.0), (2.7, 0.4))), 0.16, 0.35)
    add(mix, thud(240.0, 110.0, 0.12), 0.16, 0.6)
    return mix, 1.6


def garra_de_espinho(rng):
    """Garra de Espinho: o ramo de espinhos rangendo, três arranhões rápidos e o estalo dos
    espinhos cravando."""
    length = 0.6
    mix = silence(length)
    creak = shape(tone(0.25, [(0.0, 180.0), (0.25, 140.0)], (1.0, 0.6, 0.4), (23.0, 0.05)), [(0.0, 0.0), (0.05, 1.0), (0.25, 0.0)])
    add(mix, band(creak, 600.0, 1.0), 0.0, 0.5)
    for index in range(3):
        scratch = band(noise(rng, 0.09), [(0.0, 5200.0), (0.09, 2600.0)], 2.0)
        add(mix, shape(scratch, [(0.0, 0.0), (0.01, 1.0), (0.09, 0.0)]), 0.14 + index * 0.08, 1.0)
    add(mix, crackles(rng, 0.25, 60.0, weight=0.7, freq=2800.0), 0.36, 1.0)
    add(mix, thud(200.0, 90.0, 0.14), 0.36, 0.5)
    return mix, 1.7


def asa_semeadora(rng):
    """Asa Semeadora: a batida larga da asa, as sementes chovendo em estalinhos e os
    espinhos brotando do chão num ranger que sobe."""
    length = 0.8
    mix = silence(length)
    wing = band(noise(rng, 0.3), [(0.0, 500.0), (0.15, 1400.0), (0.3, 700.0)], 1.0)
    add(mix, shape(wing, [(0.0, 0.0), (0.08, 1.0), (0.3, 0.0)]), 0.0, 1.2)
    add(mix, crackles(rng, 0.35, 45.0, weight=0.6, freq=4200.0), 0.18, 1.0)
    sprout = shape(tone(0.3, [(0.0, 160.0), (0.3, 330.0)], (1.0, 0.7, 0.5, 0.3), (31.0, 0.04)), [(0.0, 0.0), (0.06, 1.0), (0.3, 0.0)])
    add(mix, band(sprout, 900.0, 0.9), 0.45, 0.7)
    add(mix, thud(150.0, 80.0, 0.18), 0.45, 0.5)
    return mix, 1.6


def zap(seconds, freq, wobble):
    """Zumbido elétrico: um dente de serra áspero com a altura tremendo rápido."""
    return tone(seconds, freq, (1.0, 0.6, 0.45, 0.35, 0.28, 0.22, 0.18), (wobble, 0.06))


def faisca_de_alga(rng):
    """Faísca de Alga: um estalo elétrico curto que chia pelas folhas e uma faísca aguda no
    fim."""
    length = 0.45
    mix = silence(length)
    buzz = shape(zap(0.3, [(0.0, 220.0), (0.3, 330.0)], 37.0), [(0.0, 0.0), (0.01, 1.0), (0.3, 0.0)])
    add(mix, high(buzz, 400.0), 0.0, 0.5)
    add(mix, crackles(rng, 0.3, 90.0, weight=0.8, freq=5000.0), 0.0, 1.0)
    add(mix, shape(band(noise(rng, 0.12), 6500.0, 1.5), [(0.0, 0.0), (0.005, 1.0), (0.12, 0.0)]), 0.0, 0.8)
    add(mix, ping(2600.0, 0.12, ((1.0, 1.0), (2.0, 0.3))), 0.28, 0.25)
    return mix, 1.8


def corrente_viva(rng):
    """Corrente Viva: a água correndo e uma corrente elétrica que zumbe e viaja, subindo de
    altura, com estalos pelo caminho."""
    length = 0.75
    flow = band(noise(rng, length), [(0.0, 700.0), (0.75, 1600.0)], 1.0)
    mix = shape(flutter(rng, flow, 18.0, 0.5), [(0.0, 0.0), (0.08, 1.0), (0.6, 0.8), (0.75, 0.0)])
    buzz = shape(zap(0.65, [(0.0, 150.0), (0.65, 300.0)], 29.0), [(0.0, 0.0), (0.06, 1.0), (0.55, 0.8), (0.65, 0.0)])
    add(mix, high(buzz, 300.0), 0.05, 0.45)
    add(mix, crackles(rng, 0.6, 50.0, weight=0.7, freq=4600.0), 0.08, 1.0)
    return mix, 1.9


def mare_eletrica(rng):
    """Maré Elétrica: uma onda que se espalha baixa e um zumbido elétrico grave que fica na
    água, com estalos esparsos."""
    length = 0.8
    wash = band(noise(rng, length), [(0.0, 400.0), (0.3, 1100.0), (0.8, 600.0)], 0.9)
    mix = shape(wash, [(0.0, 0.0), (0.15, 1.0), (0.5, 0.6), (0.8, 0.0)])
    hum = shape(zap(0.7, 110.0, 13.0), [(0.0, 0.0), (0.15, 1.0), (0.55, 0.7), (0.7, 0.0)])
    add(mix, band(hum, 700.0, 0.8), 0.1, 0.6)
    add(mix, crackles(rng, 0.65, 22.0, weight=0.6, freq=4000.0), 0.12, 1.0)
    return mix, 1.8


def desabamento(rng):
    """Desabamento: a pedra se soltando num estalo, um ronco que cai, as pedras batendo umas
    nas outras e o baque grande no fim."""
    length = 0.85
    mix = silence(length)
    add(mix, click(rng, 1400.0, 0.05, 1.5), 0.0, 1.2)
    rumble = shape(low(noise(rng, 0.7), [(0.0, 300.0), (0.7, 160.0)]), [(0.0, 0.0), (0.1, 1.0), (0.55, 0.8), (0.7, 0.0)])
    add(mix, rumble, 0.03, 1.4)
    for _ in range(9):
        at = rng.uniform(0.12, 0.6)
        add(mix, click(rng, rng.uniform(900.0, 2200.0), 0.04, 1.8), at, rng.uniform(0.5, 1.0))
        add(mix, thud(rng.uniform(180.0, 260.0), 90.0, 0.08), at, 0.4)
    add(mix, thud(130.0, 45.0, 0.25), 0.55, 1.6)
    add(mix, decay(low(noise(rng, 0.2), 700.0), 0.2, 0.002), 0.55, 1.0)
    return mix, 1.8


def abalo_profundo(rng):
    """Abalo Profundo: um ronco grave que vem do fundo e treme cada vez mais forte, o chão
    rachando num estalo seco e o baque que sacode tudo."""
    length = 0.9
    rumble = flutter(rng, low(noise(rng, length), 140.0, 1.2), 14.0, 0.7)
    mix = shape(rumble, [(0.0, 0.0), (0.4, 1.0), (0.6, 1.0), (0.9, 0.0)])
    add(mix, shape(tone(0.6, [(0.0, 42.0), (0.6, 55.0)], (1.0, 0.5)), [(0.0, 0.0), (0.3, 1.0), (0.6, 0.0)]), 0.1, 0.8)
    add(mix, crackles(rng, 0.25, 40.0, weight=0.8, freq=1800.0), 0.38, 1.0)
    add(mix, click(rng, 1100.0, 0.06, 1.2), 0.42, 1.4)
    add(mix, thud(110.0, 35.0, 0.35), 0.42, 1.8)
    return mix, 1.1


def tempestade_de_algas(rng):
    """Tempestade de Algas: a chuva chiando, o zumbido elétrico que cresce e o trovão que
    estala e ronca, com faíscas espalhadas."""
    length = 0.95
    rain = shape(band(noise(rng, length), 5200.0, 0.7), [(0.0, 0.0), (0.1, 1.0), (0.8, 0.8), (0.95, 0.0)])
    mix = flutter(rng, rain, 25.0, 0.4)
    buzz = shape(zap(0.3, [(0.0, 160.0), (0.3, 260.0)], 33.0), [(0.0, 0.0), (0.25, 1.0), (0.3, 0.0)])
    add(mix, high(buzz, 300.0), 0.0, 0.45)
    add(mix, decay(high(noise(rng, 0.12), 2500.0), 0.1, 0.001), 0.28, 1.6)
    thunder = shape(low(noise(rng, 0.6), [(0.0, 900.0), (0.6, 200.0)]), [(0.0, 0.0), (0.02, 1.0), (0.2, 0.7), (0.6, 0.0)])
    add(mix, flutter(rng, thunder, 20.0, 0.6), 0.29, 1.4)
    add(mix, crackles(rng, 0.6, 45.0, weight=0.7, freq=4800.0), 0.3, 1.0)
    return mix, 1.4


def esguicho(rng):
    """Esguicho: um esguicho fino e rápido de água, que chia e sobe de altura, e o respingo
    com gotas no fim."""
    length = 0.5
    mix = silence(length)
    squirt = band(noise(rng, 0.3), [(0.0, 2800.0), (0.3, 4200.0)], 1.6)
    add(mix, flutter(rng, shape(squirt, [(0.0, 0.0), (0.015, 1.0), (0.24, 0.8), (0.3, 0.0)]), 40.0, 0.4), 0.0, 1.0)
    add(mix, decay(band(noise(rng, 0.16), 1700.0, 0.8), 0.14, 0.003), 0.28, 0.9)
    for _ in range(6):
        add(mix, bubble(rng.uniform(1600.0, 2800.0), 0.03), rng.uniform(0.3, 0.45), 0.3)
    return mix, 1.3


def poca_d_agua(rng):
    """Poça d'Água: a água caindo e se espalhando pelo chão num chiado largo, e as gotas
    pingando na poça."""
    length = 0.75
    pour = band(noise(rng, 0.45), [(0.0, 900.0), (0.45, 1800.0)], 0.8)
    mix = shape(flutter(rng, pour, 22.0, 0.5), [(0.0, 0.0), (0.05, 1.0), (0.3, 0.7), (0.45, 0.0)])
    mix += silence(length - 0.45)
    add(mix, decay(low(noise(rng, 0.2), 600.0), 0.18, 0.003), 0.05, 0.9)
    for _ in range(7):
        add(mix, bubble(rng.uniform(900.0, 1900.0), rng.uniform(0.04, 0.07)), rng.uniform(0.25, 0.68), rng.uniform(0.35, 0.7))
    return mix, 1.3


def laco_de_raizes(rng):
    """Laço de Raízes: as raízes brotando num farfalhar de terra, rangendo enquanto se
    enrolam e subindo de altura, e o aperto num estalo de madeira."""
    length = 0.7
    mix = silence(length)
    soil = flutter(rng, band(noise(rng, 0.2), 1200.0, 0.8), 35.0, 0.7)
    add(mix, shape(soil, [(0.0, 0.0), (0.03, 1.0), (0.2, 0.0)]), 0.0, 0.8)
    creak = shape(tone(0.4, [(0.0, 120.0), (0.4, 230.0)], (1.0, 0.7, 0.5, 0.35), (19.0, 0.06)), [(0.0, 0.0), (0.06, 1.0), (0.34, 0.9), (0.4, 0.0)])
    add(mix, band(creak, 700.0, 0.9), 0.1, 0.8)
    rustle = flutter(rng, band(noise(rng, 0.35), 3600.0, 1.0), 45.0, 0.8)
    add(mix, shape(rustle, [(0.0, 0.0), (0.05, 1.0), (0.35, 0.0)]), 0.12, 0.4)
    add(mix, click(rng, 1600.0, 0.05, 2.0), 0.5, 1.3)
    add(mix, thud(190.0, 90.0, 0.14), 0.5, 0.6)
    return mix, 1.7


def brotar(rng):
    """Brotar: um farfalhar macio de folhas abrindo e notas claras que sobem, uma a uma,
    como brotos crescendo."""
    length = 0.75
    rustle = flutter(rng, band(noise(rng, 0.5), 3000.0, 0.9), 35.0, 0.7)
    mix = shape(rustle, [(0.0, 0.0), (0.08, 1.0), (0.5, 0.0)]) + silence(length - 0.5)
    for index, freq in enumerate([PENTATONIC[0], PENTATONIC[2], PENTATONIC[3], PENTATONIC[5]]):
        add(mix, ping(freq, 0.3, ((1.0, 1.0), (2.0, 0.2))), 0.08 + index * 0.11, 0.35)
    return mix, 1.3


def semear_jardim(rng):
    """Semear Jardim: as sementes caindo na terra em batidinhas, a terra se mexendo e um
    acorde claro que se abre, como o jardim brotando."""
    length = 0.85
    mix = silence(length)
    for _ in range(10):
        at = rng.uniform(0.0, 0.3)
        add(mix, click(rng, rng.uniform(1800.0, 3200.0), 0.02, 1.5), at, rng.uniform(0.4, 0.8))
    soil = shape(low(noise(rng, 0.3), 700.0), [(0.0, 0.0), (0.05, 1.0), (0.3, 0.0)])
    add(mix, soil, 0.2, 0.7)
    for index, freq in enumerate([G4, B4, D5, G5_]):
        add(mix, ping(freq, 0.45, ((1.0, 1.0), (2.0, 0.25), (3.0, 0.1))), 0.32 + index * 0.06, 0.3)
    return mix, 1.3


def lama_grudenta(rng):
    """Lama Grudenta: a lama arremessada num chiado molhado, o espalhar pesado no chão e as
    bolhas grossas estourando devagar."""
    length = 0.8
    mix = silence(length)
    throw = band(noise(rng, 0.2), [(0.0, 900.0), (0.2, 1800.0)], 0.9)
    add(mix, shape(throw, [(0.0, 0.0), (0.03, 1.0), (0.2, 0.0)]), 0.0, 0.7)
    splat = decay(low(noise(rng, 0.3), 500.0), 0.28, 0.003)
    add(mix, splat, 0.16, 1.4)
    add(mix, thud(150.0, 60.0, 0.2), 0.16, 0.8)
    for _ in range(9):
        add(mix, bubble(rng.uniform(180.0, 420.0), rng.uniform(0.05, 0.09)), rng.uniform(0.25, 0.7), rng.uniform(0.5, 1.0))
    return mix, 1.6


def areia_movedica(rng):
    """Areia Movediça: a areia escorrendo num chiado que gira e afunda, com grãos batendo e
    a sucção grave no fim."""
    length = 0.85
    pour = band(noise(rng, length), [(0.0, 4200.0), (0.7, 1500.0)], 0.8)
    pour = flutter(rng, pour, 9.0, 0.6)
    mix = shape(pour, [(0.0, 0.0), (0.1, 1.0), (0.6, 0.8), (0.85, 0.0)])
    add(mix, crackles(rng, 0.6, 35.0, weight=0.5, freq=3000.0), 0.05, 1.0)
    suck = shape(tone(0.3, [(0.0, 160.0), (0.3, 55.0)], (1.0, 0.4)), [(0.0, 0.0), (0.08, 1.0), (0.3, 0.0)])
    add(mix, suck, 0.5, 0.9)
    return mix, 1.5


def chao_de_geada(rng):
    """Chão de Geada: o gelo se espalhando pelo chão em estalinhos que correm, um chiado
    frio e notas de cristal no fim."""
    length = 0.75
    hiss = shape(high(noise(rng, length), 5500.0), [(0.0, 0.0), (0.1, 1.0), (0.5, 0.6), (0.75, 0.0)])
    mix = flutter(rng, hiss, 30.0, 0.4)
    add(mix, crackles(rng, 0.5, 80.0, weight=0.8, freq=6000.0), 0.0, 1.0)
    for index, freq in enumerate([2349.3, 3136.0, 2637.0]):
        add(mix, ping(freq, 0.22, ((1.0, 1.0), (2.76, 0.3))), 0.4 + index * 0.07, 0.25)
    return mix, 1.4


def espinho_venenoso(rng):
    """Espinho Venenoso: o espinho furando num estalo seco e o veneno borbulhando e chiando
    em seguida."""
    length = 0.55
    mix = silence(length)
    add(mix, band(noise(rng, 0.06), [(0.0, 5000.0), (0.06, 2500.0)], 2.0), 0.0, 0.8)
    add(mix, click(rng, 2200.0, 0.04, 2.0), 0.05, 1.3)
    add(mix, thud(220.0, 100.0, 0.1), 0.05, 0.6)
    fizz = shape(band(noise(rng, 0.4), 3800.0, 1.2), [(0.0, 0.0), (0.04, 1.0), (0.4, 0.0)])
    add(mix, flutter(rng, fizz, 40.0, 0.6), 0.1, 0.5)
    for _ in range(8):
        add(mix, bubble(rng.uniform(500.0, 1100.0), rng.uniform(0.03, 0.06)), rng.uniform(0.12, 0.45), rng.uniform(0.4, 0.8))
    return mix, 1.5


def poca_toxica(rng):
    """Poça Tóxica: o veneno grosso derramando e se espalhando no chão, e bolhas pesadas
    estourando com um chiado ácido."""
    length = 0.75
    pour = band(noise(rng, 0.42), [(0.0, 600.0), (0.42, 1100.0)], 0.9)
    mix = shape(flutter(rng, pour, 18.0, 0.6), [(0.0, 0.0), (0.05, 1.0), (0.3, 0.6), (0.42, 0.0)])
    mix += silence(length - 0.42)
    add(mix, decay(low(noise(rng, 0.2), 450.0), 0.18, 0.003), 0.05, 0.8)
    fizz = shape(band(noise(rng, 0.45), 4200.0, 1.4), [(0.0, 0.0), (0.06, 1.0), (0.45, 0.0)])
    add(mix, flutter(rng, fizz, 35.0, 0.6), 0.2, 0.35)
    for _ in range(7):
        add(mix, bubble(rng.uniform(320.0, 800.0), rng.uniform(0.05, 0.09)), rng.uniform(0.2, 0.66), rng.uniform(0.45, 0.85))
    return mix, 1.4


def pena_sombria(rng):
    """Pena Sombria: a pena escura cortando o ar num "fiu" mais grave, um zumbido sombrio
    que vai junto e o tique quando ela crava."""
    length = 0.5
    mix = silence(length)
    dart = band(noise(rng, 0.26), [(0.0, 1800.0), (0.26, 4200.0)], 2.5)
    add(mix, shape(dart, [(0.0, 0.0), (0.03, 1.0), (0.18, 0.5), (0.26, 0.0)]), 0.0, 1.3)
    dark = [a + b for a, b in zip(tone(0.3, 140.0, (1.0, 0.4)), tone(0.3, 147.0, (1.0, 0.4)))]
    add(mix, shape(dark, [(0.0, 0.0), (0.05, 0.6), (0.3, 0.0)]), 0.0, 0.35)
    add(mix, click(rng, 3200.0, 0.06), 0.26, 0.9)
    add(mix, decay(band(noise(rng, 0.15), 900.0, 1.2), 0.1, 0.002), 0.26, 0.4)
    return mix, 1.6


def olhar_da_lua(rng):
    """Olhar da Lua: um brilho frio que se acende em notas de vidro, um tom trêmulo e
    estranho que prende e um anel que se abre e some."""
    length = 0.7
    mix = silence(length)
    for index, freq in enumerate((1568.0, 2093.0, 2637.0)):
        add(mix, ping(freq, 0.3, ((1.0, 1.0), (2.76, 0.25))), index * 0.05, 0.3)
    stare = tone(0.45, [(0.0, 660.0), (0.45, 620.0)], (1.0, 0.3, 0.15), (7.0, 0.02))
    add(mix, shape(stare, [(0.0, 0.0), (0.06, 0.7), (0.35, 0.6), (0.45, 0.0)]), 0.08, 0.4)
    ring = band(noise(rng, 0.4), [(0.0, 5000.0), (0.4, 2200.0)], 3.0)
    add(mix, shape(ring, [(0.0, 0.0), (0.05, 1.0), (0.4, 0.0)]), 0.25, 0.35)
    add(mix, shape(tone(0.5, 98.0, (1.0, 0.4)), [(0.0, 0.0), (0.1, 0.5), (0.5, 0.0)]), 0.15, 0.35)
    return mix, 1.4


def voo_silencioso(rng):
    """Voo Silencioso: duas batidas de asa abafadas, quase sem som, e notas escuras e
    baixas que sobem, a coruja se preparando."""
    length = 0.7
    mix = silence(length)
    for at in (0.0, 0.22):
        wing = low(noise(rng, 0.2), [(0.0, 300.0), (0.1, 900.0), (0.2, 300.0)])
        add(mix, shape(wing, [(0.0, 0.0), (0.08, 1.0), (0.2, 0.0)]), at, 0.9)
    for index, freq in enumerate((392.0, 466.2, 587.3)):
        add(mix, low(ping(freq, 0.22), 1600.0), 0.3 + index * 0.1, 0.35)
    add(mix, shape(band(noise(rng, 0.5), 2500.0, 1.0), [(0.0, 0.0), (0.2, 1.0), (0.5, 0.0)]), 0.15, 0.08)
    return mix, 1.6


def eclipse_lunar(rng):
    """Eclipse Lunar: a luz sendo puxada para dentro, um zumbido grave que cresce e
    desafina, e a escuridão estourando num baque fundo com um anel que some."""
    length = 0.8
    mix = silence(length)
    pull = band(noise(rng, 0.3), [(0.0, 3000.0), (0.3, 400.0)], 1.5)
    add(mix, shape(pull, [(0.0, 0.0), (0.25, 1.0), (0.3, 0.0)]), 0.0, 0.7)
    drone = [a + b for a, b in zip(tone(0.6, [(0.0, 70.0), (0.6, 60.0)], (1.0, 0.5, 0.3)), tone(0.6, [(0.0, 74.0), (0.6, 62.0)], (1.0, 0.5, 0.3)))]
    add(mix, shape(low(drone, 800.0), [(0.0, 0.0), (0.28, 1.0), (0.6, 0.0)]), 0.05, 0.7)
    add(mix, thud(110.0, 35.0, 0.3), 0.3, 1.3)
    add(mix, decay(low(noise(rng, 0.3), 500.0), 0.25, 0.002), 0.3, 0.8)
    ring = band(noise(rng, 0.4), [(0.0, 2400.0), (0.4, 900.0)], 2.0)
    add(mix, shape(ring, [(0.0, 0.0), (0.04, 1.0), (0.4, 0.0)]), 0.32, 0.3)
    return mix, 1.0


def bote(rng):
    """Bote: um chiado curto de cobra, o avanço num sopro rápido e as presas fechando num
    estalo seco com um baque."""
    length = 0.45
    mix = silence(length)
    hiss = shape(high(noise(rng, 0.16), 4000.0), [(0.0, 0.0), (0.03, 1.0), (0.12, 0.8), (0.16, 0.0)])
    add(mix, hiss, 0.0, 0.5)
    lunge = band(noise(rng, 0.1), [(0.0, 800.0), (0.1, 2600.0)], 1.5)
    add(mix, shape(lunge, [(0.0, 0.0), (0.06, 1.0), (0.1, 0.0)]), 0.12, 1.0)
    add(mix, click(rng, 3600.0, 0.02, 1.5), 0.21, 1.8)
    add(mix, click(rng, 5000.0, 0.015, 1.5), 0.225, 1.1)
    add(mix, thud(180.0, 60.0, 0.14), 0.21, 1.2)
    return mix, 2.0


def presa_venenosa(rng):
    """Presa Venenosa: as presas cravando num estalo duplo com um baque, e o veneno
    entrando num borbulhar grosso que chia."""
    length = 0.55
    mix = silence(length)
    add(mix, band(noise(rng, 0.05), [(0.0, 2500.0), (0.05, 4500.0)], 2.0), 0.0, 0.6)
    add(mix, click(rng, 3000.0, 0.02, 1.5), 0.05, 1.7)
    add(mix, click(rng, 4400.0, 0.015, 1.5), 0.066, 1.1)
    add(mix, thud(160.0, 55.0, 0.14), 0.05, 1.2)
    fizz = shape(band(noise(rng, 0.38), 3400.0, 1.2), [(0.0, 0.0), (0.04, 1.0), (0.38, 0.0)])
    add(mix, flutter(rng, fizz, 38.0, 0.6), 0.12, 0.45)
    for _ in range(6):
        add(mix, bubble(rng.uniform(380.0, 900.0), rng.uniform(0.04, 0.08)), rng.uniform(0.14, 0.46), rng.uniform(0.4, 0.8))
    return mix, 1.7


def constricao(rng):
    """Constrição: o corpo da cobra deslizando em escamas e se enrolando, o aperto num
    rangido que cresce e o estalo no fim."""
    length = 0.75
    mix = silence(length)
    slide = flutter(rng, band(noise(rng, 0.4), [(0.0, 1600.0), (0.4, 2600.0)], 1.2), 28.0, 0.7)
    add(mix, shape(slide, [(0.0, 0.0), (0.06, 1.0), (0.32, 0.8), (0.4, 0.0)]), 0.0, 0.8)
    squeeze = shape(tone(0.35, [(0.0, 90.0), (0.35, 150.0)], (1.0, 0.7, 0.5, 0.35), (17.0, 0.05)), [(0.0, 0.0), (0.1, 0.8), (0.3, 1.0), (0.35, 0.0)])
    add(mix, band(squeeze, 600.0, 0.9), 0.3, 0.9)
    add(mix, click(rng, 1400.0, 0.05, 2.0), 0.64, 1.2)
    add(mix, thud(150.0, 70.0, 0.1), 0.64, 0.6)
    return mix, 1.7


def cuspe_acido(rng):
    """Cuspe Ácido: um chiado de cobra, o cuspe saindo num sopro molhado e o ácido
    espirrando e chiando no alvo."""
    length = 0.6
    mix = silence(length)
    add(mix, shape(high(noise(rng, 0.12), 4500.0), [(0.0, 0.0), (0.03, 1.0), (0.12, 0.0)]), 0.0, 0.45)
    spit = band(noise(rng, 0.12), [(0.0, 900.0), (0.12, 2400.0)], 1.4)
    add(mix, shape(spit, [(0.0, 0.0), (0.02, 1.0), (0.12, 0.0)]), 0.1, 1.1)
    add(mix, decay(band(noise(rng, 0.12), 1400.0, 1.0), 0.1, 0.002), 0.24, 0.8)
    acid = shape(band(noise(rng, 0.34), 4800.0, 1.4), [(0.0, 0.0), (0.03, 1.0), (0.34, 0.0)])
    add(mix, flutter(rng, acid, 45.0, 0.6), 0.25, 0.55)
    for _ in range(5):
        add(mix, bubble(rng.uniform(700.0, 1400.0), rng.uniform(0.03, 0.05)), rng.uniform(0.28, 0.55), rng.uniform(0.35, 0.6))
    return mix, 1.6


def golpe_de_foice(rng):
    """Golpe de Foice: um "shing" de lâmina, o corte rápido que desce em diagonal e o
    impacto seco com estilhaços."""
    length = 0.5
    mix = silence(length)
    add(mix, ping(3600.0, 0.12, ((1.0, 1.0), (1.47, 0.6), (2.31, 0.3))), 0.0, 0.35)
    cut = band(noise(rng, 0.16), [(0.0, 5200.0), (0.16, 1100.0)], 2.5)
    add(mix, shape(cut, [(0.0, 0.0), (0.03, 1.0), (0.16, 0.0)]), 0.03, 1.4)
    add(mix, click(rng, 2600.0, 0.03, 1.5), 0.17, 1.2)
    add(mix, thud(200.0, 80.0, 0.12), 0.17, 0.8)
    add(mix, crackles(rng, length, 60.0, 0.18, 0.4), 0.0, 0.6)
    return mix, 1.7


def emboscada(rng):
    """Emboscada: um silêncio tenso com folhas mexendo de leve, o bote rápido num sopro
    e duas foices fechando com força."""
    length = 0.6
    mix = silence(length)
    rustle = flutter(rng, band(noise(rng, 0.25), 3200.0, 1.0), 30.0, 0.8)
    add(mix, shape(rustle, [(0.0, 0.0), (0.08, 1.0), (0.25, 0.0)]), 0.0, 0.25)
    lunge = band(noise(rng, 0.1), [(0.0, 700.0), (0.1, 3200.0)], 1.5)
    add(mix, shape(lunge, [(0.0, 0.0), (0.07, 1.0), (0.1, 0.0)]), 0.24, 1.1)
    for at in (0.33, 0.37):
        slash = band(noise(rng, 0.1), [(0.0, 4200.0), (0.1, 900.0)], 2.5)
        add(mix, decay(slash, 0.1, 0.002), at, 1.2)
    add(mix, thud(170.0, 60.0, 0.16), 0.34, 1.2)
    return mix, 1.8


def danca_da_foice(rng):
    """Dança da Foice: as foices afiando uma na outra em dois raspados metálicos, um
    tinido que fica e notas que sobem, o Ataque crescendo."""
    length = 0.75
    mix = silence(length)
    for at in (0.0, 0.18):
        scrape = band(noise(rng, 0.14), [(0.0, 3000.0), (0.14, 6500.0)], 3.0)
        add(mix, shape(scrape, [(0.0, 0.0), (0.04, 1.0), (0.14, 0.0)]), at, 0.9)
        add(mix, ping(4200.0, 0.2, ((1.0, 1.0), (1.47, 0.5))), at + 0.12, 0.25)
    for index, freq in enumerate((784.0, 988.0, 1175.0, 1568.0)):
        add(mix, ping(freq, 0.18), 0.36 + index * 0.08, 0.28)
    return mix, 1.6


def raio_de_sol(rng):
    """Raio de Sol: a luz juntando nas asas num tom que sobe e brilha, o raio saindo num
    zumbido claro e um cintilar que ofusca no fim."""
    length = 0.75
    mix = silence(length)
    for detune in (1.0, 1.5, 2.003):
        charge = tone(0.32, [(0.0, 330.0 * detune), (0.32, 660.0 * detune)], (1.0, 0.3), (9.0, 0.006))
        add(mix, shape(charge, [(0.0, 0.0), (0.25, 0.8), (0.32, 0.0)]), 0.0, 0.3)
    add(mix, shape(high(noise(rng, 0.3), 6000.0), [(0.0, 0.0), (0.28, 0.6), (0.3, 0.0)]), 0.0, 0.3)
    beam = tone(0.3, [(0.0, 880.0), (0.3, 820.0)], (1.0, 0.5, 0.35, 0.2), (31.0, 0.01))
    add(mix, shape(beam, [(0.0, 0.0), (0.01, 1.0), (0.22, 0.7), (0.3, 0.0)]), 0.3, 0.5)
    rush = band(noise(rng, 0.25), [(0.0, 2500.0), (0.25, 5500.0)], 1.2)
    add(mix, shape(rush, [(0.0, 0.0), (0.02, 1.0), (0.25, 0.0)]), 0.3, 0.6)
    for index, freq in enumerate((2093.0, 2637.0, 3136.0, 2637.0, 3520.0)):
        add(mix, ping(freq, 0.16, ((1.0, 1.0), (2.0, 0.2))), 0.5 + index * 0.04, 0.22)
    return mix, 1.5


def lamina_solar(rng):
    """Lâmina Solar: a foice acendendo num tom quente, o "shing" do corte que desce e um
    clarão que tilinta e ofusca."""
    length = 0.6
    mix = silence(length)
    glow = tone(0.18, [(0.0, 523.0), (0.18, 1046.0)], (1.0, 0.4, 0.2))
    add(mix, shape(glow, [(0.0, 0.0), (0.15, 1.0), (0.18, 0.0)]), 0.0, 0.3)
    add(mix, ping(3600.0, 0.14, ((1.0, 1.0), (1.47, 0.6), (2.31, 0.3))), 0.12, 0.35)
    cut = band(noise(rng, 0.16), [(0.0, 5600.0), (0.16, 1200.0)], 2.5)
    add(mix, shape(cut, [(0.0, 0.0), (0.03, 1.0), (0.16, 0.0)]), 0.15, 1.4)
    add(mix, click(rng, 2600.0, 0.03, 1.5), 0.29, 1.1)
    add(mix, thud(200.0, 80.0, 0.12), 0.29, 0.8)
    for index, freq in enumerate((1568.0, 2093.0, 2637.0)):
        add(mix, ping(freq, 0.22), 0.31 + index * 0.03, 0.25)
    add(mix, shape(high(noise(rng, 0.25), 7000.0), [(0.0, 0.0), (0.02, 0.8), (0.25, 0.0)]), 0.31, 0.35)
    return mix, 1.7


def cometa_de_brasa(rng):
    """Cometa de Brasa: o cometa rugindo e chegando cada vez mais forte, a explosão num baque
    com estalos e o chão em chamas crepitando depois."""
    length = 0.85
    mix = silence(length)
    roar = band(noise(rng, 0.4), [(0.0, 400.0), (0.4, 1500.0)], 0.9)
    roar = [a + b for a, b in zip(roar, low(noise(rng, 0.4), 700.0))]
    add(mix, flutter(rng, shape(roar, [(0.0, 0.0), (0.32, 1.0), (0.4, 0.6)]), 22.0, 0.5), 0.0, 0.9)
    add(mix, crackles(rng, 0.4, 40.0, weight=0.6), 0.0, 1.0)
    add(mix, thud(140.0, 40.0, 0.3), 0.38, 1.6)
    add(mix, decay(low(noise(rng, 0.35), 900.0), 0.3, 0.002), 0.38, 1.1)
    add(mix, decay(band(noise(rng, 0.2), 2400.0, 0.9), 0.15, 0.001), 0.38, 0.7)
    burn = shape(band(noise(rng, 0.45), 800.0, 0.8), [(0.0, 0.0), (0.06, 1.0), (0.45, 0.0)])
    add(mix, flutter(rng, burn, 25.0, 0.6), 0.4, 0.5)
    add(mix, crackles(rng, length, 70.0, 0.42, 0.82), 0.0, 0.9)
    return mix, 1.9


def jato_gotejante(rng):
    """Jato Gotejante: um jato de água que chia e sai pingando, gotas caindo pelo caminho e
    o respingo no alvo."""
    length = 0.65
    mix = silence(length)
    jet = band(noise(rng, 0.32), [(0.0, 1800.0), (0.32, 3200.0)], 1.3)
    add(mix, flutter(rng, shape(jet, [(0.0, 0.0), (0.02, 1.0), (0.26, 0.8), (0.32, 0.0)]), 35.0, 0.45), 0.0, 1.0)
    for index in range(6):
        add(mix, bubble(rng.uniform(900.0, 1500.0), rng.uniform(0.035, 0.05)), 0.05 + index * 0.06, 0.55)
    add(mix, decay(band(noise(rng, 0.18), 1500.0, 0.8), 0.15, 0.003), 0.34, 1.0)
    for _ in range(5):
        add(mix, bubble(rng.uniform(1700.0, 2800.0), 0.03), rng.uniform(0.38, 0.58), 0.3)
    return mix, 1.3


def faisca_rastejante(rng):
    """Faísca Rastejante: uma faísca que corre rente ao chão num zumbido que treme e chega
    perto, estalando pelo caminho, e o choque no fim."""
    length = 0.7
    mix = silence(length)
    buzz = shape(zap(0.5, [(0.0, 120.0), (0.5, 240.0)], 23.0), [(0.0, 0.0), (0.04, 0.6), (0.45, 1.0), (0.5, 0.0)])
    add(mix, high(buzz, 300.0), 0.0, 0.5)
    hiss = band(noise(rng, 0.5), [(0.0, 3000.0), (0.5, 6000.0)], 1.4)
    add(mix, flutter(rng, shape(hiss, [(0.0, 0.0), (0.05, 0.5), (0.5, 1.0)]), 45.0, 0.6), 0.0, 0.5)
    add(mix, crackles(rng, 0.5, 70.0, weight=0.8, freq=4800.0), 0.0, 1.0)
    add(mix, click(rng, 5200.0, 0.03, 1.2), 0.5, 1.5)
    add(mix, thud(160.0, 60.0, 0.12), 0.5, 0.8)
    add(mix, shape(band(noise(rng, 0.18), 6500.0, 1.5), [(0.0, 0.0), (0.005, 1.0), (0.18, 0.0)]), 0.5, 0.8)
    add(mix, ping(2600.0, 0.14, ((1.0, 1.0), (2.0, 0.3))), 0.54, 0.22)
    return mix, 1.8


def semente_saltitante(rng):
    """Semente Saltitante: a semente saindo num "plop", três quiques que descem de altura e
    os espinhos brotando do chão num raspado seco."""
    length = 0.65
    mix = silence(length)
    add(mix, band(noise(rng, 0.05), [(0.0, 900.0), (0.05, 2200.0)], 1.5), 0.0, 0.6)
    add(mix, bubble(420.0, 0.06), 0.0, 0.8)
    for index, (at, freq) in enumerate(((0.1, 700.0), (0.2, 600.0), (0.28, 520.0))):
        boing = decay(tone(0.08, [(0.0, freq * 1.4), (0.08, freq)], (1.0, 0.3)), 0.08, 0.002)
        add(mix, boing, at, 0.7 - index * 0.12)
        add(mix, click(rng, 1600.0, 0.015, 1.5), at, 0.8)
    for index in range(3):
        sprout = band(noise(rng, 0.1), [(0.0, 1500.0), (0.1, 4500.0)], 2.0)
        add(mix, shape(sprout, [(0.0, 0.0), (0.06, 1.0), (0.1, 0.0)]), 0.36 + index * 0.06, 0.8)
        add(mix, click(rng, 3000.0, 0.02, 1.5), 0.44 + index * 0.06, 0.7)
    add(mix, thud(150.0, 70.0, 0.1), 0.36, 0.6)
    return mix, 1.7


def cometa_de_polen(rng):
    """Cometa de Pólen: um sopro macio que passa cintilando, o pólen se abrindo num "puf"
    e notas suaves que sobem, o jardim nascendo."""
    length = 0.8
    mix = silence(length)
    breeze = band(noise(rng, 0.35), [(0.0, 900.0), (0.35, 2400.0)], 0.9)
    add(mix, flutter(rng, shape(breeze, [(0.0, 0.0), (0.25, 1.0), (0.35, 0.0)]), 20.0, 0.4), 0.0, 0.8)
    add(mix, shape(high(noise(rng, 0.35), 7000.0), [(0.0, 0.0), (0.3, 0.5), (0.35, 0.0)]), 0.0, 0.35)
    puff = low(noise(rng, 0.2), [(0.0, 2000.0), (0.2, 500.0)], 0.8)
    add(mix, decay(puff, 0.18, 0.004), 0.33, 1.0)
    add(mix, thud(150.0, 90.0, 0.12), 0.33, 0.5)
    for index, freq in enumerate((784.0, 988.0, 1175.0, 1318.5, 1568.0)):
        add(mix, ping(freq, 0.22, ((1.0, 1.0), (2.0, 0.15))), 0.4 + index * 0.07, 0.22)
    return mix, 1.4


def bola_de_lama(rng):
    """Bola de Lama: a bola saindo num sopro grosso, o "splosh" pesado no alvo e a lama
    respingando e borbulhando no chão."""
    length = 0.65
    mix = silence(length)
    throw = band(noise(rng, 0.2), [(0.0, 500.0), (0.2, 1300.0)], 1.2)
    add(mix, shape(throw, [(0.0, 0.0), (0.05, 1.0), (0.2, 0.0)]), 0.0, 0.8)
    add(mix, thud(120.0, 45.0, 0.22), 0.2, 1.5)
    splat = low(noise(rng, 0.2), [(0.0, 1800.0), (0.2, 400.0)], 0.9)
    add(mix, decay(splat, 0.15, 0.002), 0.2, 1.2)
    for _ in range(6):
        add(mix, decay(band(noise(rng, 0.05), rng.uniform(500.0, 1100.0), 1.5), 0.04, 0.002), rng.uniform(0.26, 0.45), rng.uniform(0.4, 0.8))
    for _ in range(5):
        add(mix, bubble(rng.uniform(180.0, 380.0), rng.uniform(0.05, 0.08)), rng.uniform(0.35, 0.58), rng.uniform(0.5, 0.9))
    return mix, 1.8


def estaca_de_gelo(rng):
    """Estaca de Gelo: o gelo estalando ao se formar, a estaca cortando o ar num assobio
    frio e o impacto que estilhaça em cristais."""
    length = 0.65
    mix = silence(length)
    for _ in range(5):
        add(mix, click(rng, rng.uniform(3500.0, 6000.0), 0.012, 2.0), rng.uniform(0.0, 0.12), rng.uniform(0.5, 1.0))
    whistle = band(noise(rng, 0.2), [(0.0, 2400.0), (0.2, 5200.0)], 4.0)
    add(mix, shape(whistle, [(0.0, 0.0), (0.12, 1.0), (0.2, 0.0)]), 0.12, 1.1)
    add(mix, thud(220.0, 90.0, 0.1), 0.32, 1.0)
    add(mix, click(rng, 4200.0, 0.03, 1.2), 0.32, 1.5)
    for _ in range(7):
        add(mix, ping(rng.uniform(2600.0, 5200.0), rng.uniform(0.08, 0.16), ((1.0, 1.0), (2.76, 0.4))), rng.uniform(0.33, 0.5), rng.uniform(0.12, 0.25))
    return mix, 1.7


def dardo_gotejante(rng):
    """Dardo Gotejante: o dardo saindo num silvo fino, o espeto no alvo e o veneno
    pingando e chiando no chão."""
    length = 0.6
    mix = silence(length)
    hiss = band(noise(rng, 0.14), [(0.0, 3000.0), (0.14, 6000.0)], 2.5)
    add(mix, shape(hiss, [(0.0, 0.0), (0.1, 1.0), (0.14, 0.0)]), 0.0, 1.0)
    add(mix, click(rng, 3400.0, 0.02, 1.8), 0.15, 1.6)
    add(mix, thud(200.0, 90.0, 0.08), 0.15, 0.7)
    for index in range(5):
        add(mix, bubble(rng.uniform(600.0, 1000.0), rng.uniform(0.035, 0.06)), 0.2 + index * 0.07, 0.6)
    fizz = shape(band(noise(rng, 0.35), 4200.0, 1.3), [(0.0, 0.0), (0.05, 1.0), (0.35, 0.0)])
    add(mix, flutter(rng, fizz, 40.0, 0.6), 0.22, 0.4)
    return mix, 1.6


def pena_riscante(rng):
    """Pena Riscante: a pena riscando o ar num risco agudo que passa de um lado ao outro,
    um corte leve no alvo e penas soltas flutuando num sopro."""
    length = 0.6
    mix = silence(length)
    streak = band(noise(rng, 0.22), [(0.0, 2000.0), (0.12, 6500.0), (0.22, 3000.0)], 3.0)
    add(mix, shape(streak, [(0.0, 0.0), (0.12, 1.0), (0.22, 0.0)]), 0.0, 1.2)
    add(mix, decay(band(noise(rng, 0.1), [(0.0, 5000.0), (0.1, 1500.0)], 2.0), 0.08, 0.002), 0.2, 1.0)
    add(mix, click(rng, 2800.0, 0.02, 1.5), 0.2, 0.8)
    drift = band(noise(rng, 0.35), 1800.0, 0.8)
    add(mix, flutter(rng, shape(drift, [(0.0, 0.0), (0.1, 1.0), (0.35, 0.0)]), 12.0, 0.6), 0.24, 0.45)
    for _ in range(4):
        add(mix, decay(band(noise(rng, 0.04), rng.uniform(2500.0, 4000.0), 2.0), 0.03, 0.004), rng.uniform(0.28, 0.55), 0.3)
    return mix, 1.5


def pinca_firme(rng):
    """Pinça Firme: as pinças abrindo num estalo de carapaça, fechando com força num baque
    duplo e o aperto que range sem soltar."""
    length = 0.7
    mix = silence(length)
    add(mix, click(rng, 2200.0, 0.03, 2.0), 0.0, 0.8)
    add(mix, click(rng, 1800.0, 0.03, 2.0), 0.05, 0.6)
    lunge = band(noise(rng, 0.1), [(0.0, 700.0), (0.1, 2200.0)], 1.5)
    add(mix, shape(lunge, [(0.0, 0.0), (0.07, 1.0), (0.1, 0.0)]), 0.1, 0.8)
    for at in (0.2, 0.225):
        add(mix, click(rng, 3000.0, 0.025, 1.4), at, 1.6)
        add(mix, thud(170.0, 60.0, 0.14), at, 1.0)
    squeeze = shape(tone(0.4, [(0.0, 110.0), (0.4, 95.0)], (1.0, 0.7, 0.5, 0.35), (21.0, 0.06)), [(0.0, 0.0), (0.08, 1.0), (0.32, 0.8), (0.4, 0.0)])
    add(mix, band(squeeze, 700.0, 1.0), 0.28, 0.8)
    for _ in range(4):
        add(mix, click(rng, rng.uniform(1200.0, 2000.0), 0.02, 2.0), rng.uniform(0.3, 0.62), 0.4)
    return mix, 1.7


def ferroada_paralisante(rng):
    """Ferroada Paralisante: a cauda esticando num rangido de carapaça, o ferrão cravando num
    estalo seco e o veneno estalando como choque, o alvo travando."""
    length = 0.65
    mix = silence(length)
    creak = shape(tone(0.16, [(0.0, 180.0), (0.16, 260.0)], (1.0, 0.6, 0.4), (25.0, 0.05)), [(0.0, 0.0), (0.04, 0.8), (0.16, 0.0)])
    add(mix, band(creak, 900.0, 1.2), 0.0, 0.6)
    whip = band(noise(rng, 0.1), [(0.0, 1500.0), (0.1, 4500.0)], 2.0)
    add(mix, shape(whip, [(0.0, 0.0), (0.08, 1.0), (0.1, 0.0)]), 0.12, 1.0)
    add(mix, click(rng, 4200.0, 0.02, 1.8), 0.22, 1.8)
    add(mix, thud(190.0, 70.0, 0.1), 0.22, 0.9)
    buzz = shape(zap(0.3, [(0.0, 260.0), (0.3, 180.0)], 41.0), [(0.0, 0.0), (0.01, 1.0), (0.3, 0.0)])
    add(mix, high(buzz, 500.0), 0.24, 0.45)
    add(mix, crackles(rng, 0.32, 80.0, weight=0.8, freq=5200.0), 0.24, 1.0)
    for _ in range(3):
        add(mix, bubble(rng.uniform(500.0, 800.0), 0.05), rng.uniform(0.3, 0.55), 0.4)
    return mix, 1.8


def enterrar(rng):
    """Enterrar: a areia escorrendo e chiando enquanto ele afunda, a carapaça assentando
    num baque surdo e um tom grave que fica, a Defesa subindo."""
    length = 0.8
    mix = silence(length)
    sand = band(noise(rng, 0.5), [(0.0, 3500.0), (0.5, 1500.0)], 0.9)
    add(mix, flutter(rng, shape(sand, [(0.0, 0.0), (0.08, 1.0), (0.4, 0.7), (0.5, 0.0)]), 50.0, 0.7), 0.0, 0.8)
    for _ in range(10):
        add(mix, click(rng, rng.uniform(2000.0, 4000.0), 0.008, 1.0), rng.uniform(0.02, 0.45), rng.uniform(0.2, 0.5))
    add(mix, thud(110.0, 45.0, 0.25), 0.42, 1.3)
    add(mix, decay(low(noise(rng, 0.2), 600.0), 0.15, 0.003), 0.42, 0.7)
    hum = tone(0.38, [(0.0, 196.0), (0.38, 220.0)], (1.0, 0.5, 0.25))
    add(mix, shape(hum, [(0.0, 0.0), (0.06, 0.8), (0.3, 0.6), (0.38, 0.0)]), 0.42, 0.35)
    return mix, 1.6


def bote_da_duna(rng):
    """Bote da Duna: um silêncio com areia mexendo de leve, a explosão de areia quando ele
    salta e as pinças acertando com força num ponto só."""
    length = 0.7
    mix = silence(length)
    rustle = flutter(rng, band(noise(rng, 0.25), 2500.0, 1.0), 35.0, 0.8)
    add(mix, shape(rustle, [(0.0, 0.0), (0.1, 1.0), (0.25, 0.0)]), 0.0, 0.25)
    burst = band(noise(rng, 0.22), [(0.0, 600.0), (0.22, 3500.0)], 0.9)
    add(mix, shape(burst, [(0.0, 0.0), (0.03, 1.0), (0.22, 0.0)]), 0.24, 1.1)
    add(mix, thud(130.0, 50.0, 0.15), 0.24, 0.9)
    for _ in range(8):
        add(mix, click(rng, rng.uniform(2500.0, 4500.0), 0.008, 1.0), rng.uniform(0.26, 0.5), rng.uniform(0.2, 0.5))
    add(mix, click(rng, 3000.0, 0.03, 1.4), 0.4, 2.0)
    add(mix, thud(200.0, 60.0, 0.18), 0.4, 1.5)
    add(mix, ping(2400.0, 0.12, ((1.0, 1.0), (1.47, 0.5))), 0.4, 0.2)
    return mix, 1.9


def erva_da_bolsa(rng):
    """Erva da Bolsa: a bolsa abrindo num farfalhar de tecido, um resmungo baixo e as folhas
    girando com notas suaves que sobem, a cura chegando."""
    length = 0.85
    mix = silence(length)
    cloth = flutter(rng, band(noise(rng, 0.18), 1800.0, 0.9), 40.0, 0.7)
    add(mix, shape(cloth, [(0.0, 0.0), (0.04, 1.0), (0.18, 0.0)]), 0.0, 0.7)
    grumble = growl_voice(rng, 0.22, [(0.0, 150.0), (0.11, 130.0), (0.22, 115.0)])
    add(mix, shape(low(grumble, 900.0), [(0.0, 0.0), (0.04, 0.6), (0.18, 0.5), (0.22, 0.0)]), 0.12, 0.45)
    leaves = flutter(rng, band(noise(rng, 0.4), 3200.0, 1.2), 25.0, 0.6)
    add(mix, shape(leaves, [(0.0, 0.0), (0.1, 0.8), (0.4, 0.0)]), 0.32, 0.35)
    for index, freq in enumerate((659.3, 784.0, 988.0, 1318.5)):
        add(mix, ping(freq, 0.25, ((1.0, 1.0), (2.0, 0.15))), 0.36 + index * 0.09, 0.25)
    return mix, 1.4


def atadura_firme(rng):
    """Atadura Firme: o pano desenrolando em voltas rápidas, o puxão que aperta num nó e
    um tom firme que fica, a Defesa subindo."""
    length = 0.75
    mix = silence(length)
    for index in range(4):
        wrap = band(noise(rng, 0.09), [(0.0, 1400.0), (0.09, 2600.0)], 1.3)
        add(mix, shape(wrap, [(0.0, 0.0), (0.05, 1.0), (0.09, 0.0)]), index * 0.08, 0.7)
    tug = band(noise(rng, 0.08), [(0.0, 900.0), (0.08, 400.0)], 1.5)
    add(mix, decay(tug, 0.07, 0.002), 0.35, 1.2)
    add(mix, click(rng, 1600.0, 0.03, 1.5), 0.36, 1.1)
    add(mix, thud(160.0, 90.0, 0.1), 0.36, 0.6)
    for freq in (392.0, 587.3):
        firm = tone(0.35, freq, (1.0, 0.4, 0.2))
        add(mix, shape(firm, [(0.0, 0.0), (0.03, 0.8), (0.25, 0.6), (0.35, 0.0)]), 0.4, 0.2)
    return mix, 1.5


def cochilo(rng):
    """Cochilo: um bocejo que desce, a respiração lenta de quem dorme e notas de caixinha
    de música que caem, o HP voltando."""
    length = 0.95
    mix = silence(length)
    yawn = tone(0.3, [(0.0, 330.0), (0.1, 360.0), (0.3, 200.0)], (1.0, 0.5, 0.3, 0.15))
    add(mix, band(shape(yawn, [(0.0, 0.0), (0.06, 0.8), (0.24, 0.6), (0.3, 0.0)]), 700.0, 0.8), 0.0, 0.7)
    add(mix, shape(band(noise(rng, 0.3), 1200.0, 0.7), [(0.0, 0.0), (0.06, 0.4), (0.3, 0.0)]), 0.0, 0.4)
    for at in (0.32, 0.6):
        breath = band(noise(rng, 0.25), [(0.0, 500.0), (0.12, 900.0), (0.25, 500.0)], 0.8)
        add(mix, shape(breath, [(0.0, 0.0), (0.12, 1.0), (0.25, 0.0)]), at, 0.45)
    for index, freq in enumerate((1568.0, 1318.5, 1175.0, 988.0)):
        add(mix, ping(freq, 0.3, ((1.0, 1.0), (3.0, 0.1))), 0.35 + index * 0.13, 0.25)
    return mix, 1.3


def ninho_de_ervas(rng):
    """Ninho de Ervas: um punhado de ervas jogado em volta, as folhas assentando no chão
    em farfalhos curtos e os brotos abrindo em notas que sobem, a cura ficando ali."""
    length = 0.9
    mix = silence(length)
    toss = band(noise(rng, 0.14), [(0.0, 1400.0), (0.14, 3000.0)], 1.0)
    add(mix, shape(toss, [(0.0, 0.0), (0.05, 1.0), (0.14, 0.0)]), 0.0, 0.7)
    for index in range(5):
        rustle = flutter(rng, band(noise(rng, 0.1), rng.uniform(2400.0, 3800.0), 1.3), 45.0, 0.6)
        add(mix, shape(rustle, [(0.0, 0.0), (0.02, 1.0), (0.1, 0.0)]), 0.12 + index * 0.07, 0.5)
        add(mix, thud(240.0, 140.0, 0.06), 0.13 + index * 0.07, 0.25)
    for index, freq in enumerate((523.3, 659.3, 784.0, 1046.5, 1318.5)):
        add(mix, bubble(freq, 0.09), 0.48 + index * 0.06, 0.25)
        add(mix, ping(freq * 2.0, 0.22, ((1.0, 1.0), (2.0, 0.1))), 0.5 + index * 0.06, 0.15)
    return mix, 1.4


def lampejo(rng):
    """Lampejo: a pedra do casco acende num tom curto, o brilho sai num zumbido rápido
    e estala num clarão que tilinta."""
    length = 0.45
    mix = silence(length)
    spark = tone(0.08, [(0.0, 1046.5), (0.08, 2093.0)], (1.0, 0.3))
    add(mix, shape(spark, [(0.0, 0.0), (0.06, 1.0), (0.08, 0.0)]), 0.0, 0.35)
    zip_ = band(noise(rng, 0.12), [(0.0, 3000.0), (0.12, 6500.0)], 1.5)
    add(mix, shape(zip_, [(0.0, 0.0), (0.02, 1.0), (0.12, 0.0)]), 0.07, 0.7)
    add(mix, click(rng, 5200.0, 0.02, 1.5), 0.19, 1.0)
    for index, freq in enumerate((2637.0, 3520.0, 3136.0)):
        add(mix, ping(freq, 0.2, ((1.0, 1.0), (2.0, 0.2))), 0.19 + index * 0.03, 0.3)
    add(mix, shape(high(noise(rng, 0.2), 7000.0), [(0.0, 0.0), (0.01, 0.8), (0.2, 0.0)]), 0.19, 0.3)
    return mix, 1.6


def casco_prismatico(rng):
    """Casco Prismático: o corpo se recolhendo num baque surdo, o casco acendendo em
    acordes de cristal que sobem e um brilho que vibra e fica, a Defesa Especial subindo."""
    length = 0.95
    mix = silence(length)
    add(mix, shape(band(noise(rng, 0.12), 900.0, 0.8), [(0.0, 0.0), (0.03, 1.0), (0.12, 0.0)]), 0.0, 0.5)
    add(mix, thud(130.0, 70.0, 0.16), 0.08, 1.2)
    for index, freq in enumerate((784.0, 1046.5, 1318.5, 1568.0, 2093.0)):
        add(mix, ping(freq, 0.4, ((1.0, 1.0), (2.76, 0.35), (5.4, 0.12))), 0.2 + index * 0.06, 0.3)
    for detune in (1.0, 1.004, 1.5):
        hum = tone(0.55, 523.3 * detune, (1.0, 0.3), (6.0, 0.004))
        add(mix, shape(hum, [(0.0, 0.0), (0.12, 0.7), (0.4, 0.5), (0.55, 0.0)]), 0.38, 0.17)
    add(mix, shape(high(noise(rng, 0.5), 8000.0), [(0.0, 0.0), (0.1, 0.4), (0.5, 0.0)]), 0.35, 0.3)
    return mix, 1.5


def halo_protetor(rng):
    """Halo Protetor: um sopro de luz que sobe, o halo se fechando em volta do aliado num
    acorde claro que gira (o vibrato) e um sino suave que fica."""
    length = 0.9
    mix = silence(length)
    rise = band(noise(rng, 0.3), [(0.0, 1200.0), (0.3, 5000.0)], 1.2)
    add(mix, shape(rise, [(0.0, 0.0), (0.25, 0.9), (0.3, 0.0)]), 0.0, 0.5)
    for freq in (659.3, 830.6, 987.8):
        chord = tone(0.55, freq, (1.0, 0.25, 0.1), (5.0, 0.008))
        add(mix, shape(chord, [(0.0, 0.0), (0.08, 0.8), (0.4, 0.6), (0.55, 0.0)]), 0.25, 0.2)
    add(mix, ping(1975.5, 0.55, ((1.0, 1.0), (2.0, 0.25), (3.0, 0.08))), 0.28, 0.35)
    add(mix, ping(2637.0, 0.4), 0.36, 0.2)
    return mix, 1.4


def raio_prismatico(rng):
    """Raio Prismático: a luz juntando no casco num tom que sobe em três vozes, o raio de
    arco-íris saindo num zumbido largo que ondula de altura e o clarão estourando com
    notas que descem como cores."""
    length = 0.95
    mix = silence(length)
    for detune in (1.0, 1.26, 1.5):
        charge = tone(0.35, [(0.0, 262.0 * detune), (0.35, 784.0 * detune)], (1.0, 0.35), (11.0, 0.008))
        add(mix, shape(charge, [(0.0, 0.0), (0.3, 0.8), (0.35, 0.0)]), 0.0, 0.25)
    add(mix, shape(high(noise(rng, 0.33), 5500.0), [(0.0, 0.0), (0.3, 0.6), (0.33, 0.0)]), 0.0, 0.3)
    for detune in (1.0, 1.25, 1.5, 2.0):
        beam = tone(0.35, [(0.0, 660.0 * detune), (0.12, 740.0 * detune), (0.24, 620.0 * detune), (0.35, 700.0 * detune)], (1.0, 0.4, 0.2), (27.0, 0.012))
        add(mix, shape(beam, [(0.0, 0.0), (0.01, 1.0), (0.28, 0.6), (0.35, 0.0)]), 0.34, 0.18)
    rush = band(noise(rng, 0.3), [(0.0, 2200.0), (0.3, 6000.0)], 1.0)
    add(mix, shape(rush, [(0.0, 0.0), (0.02, 1.0), (0.3, 0.0)]), 0.34, 0.6)
    add(mix, thud(220.0, 70.0, 0.16), 0.66, 1.0)
    add(mix, click(rng, 3000.0, 0.03, 1.2), 0.66, 1.0)
    for index, freq in enumerate((3520.0, 3136.0, 2637.0, 2349.3, 2093.0, 1760.0)):
        add(mix, ping(freq, 0.18, ((1.0, 1.0), (2.0, 0.2))), 0.67 + index * 0.035, 0.22)
    return mix, 1.7


def po_arcano(rng):
    """Pó Arcano: as asas batendo em dois sopros macios, o pó saindo num chiado fino e
    brilhante e um cintilar estranho, de notas fora da escala, que se espalha."""
    length = 0.8
    mix = silence(length)
    for at in (0.0, 0.11):
        flap = low(noise(rng, 0.1), [(0.0, 300.0), (0.05, 1100.0), (0.1, 300.0)], 0.9)
        add(mix, shape(flap, [(0.0, 0.0), (0.04, 1.0), (0.1, 0.0)]), at, 0.8)
    hiss = flutter(rng, band(noise(rng, 0.45), [(0.0, 4000.0), (0.45, 7000.0)], 1.0), 60.0, 0.7)
    add(mix, shape(hiss, [(0.0, 0.0), (0.06, 1.0), (0.45, 0.0)]), 0.2, 0.55)
    for index in range(9):
        freq = 1046.5 * 2.0 ** (rng.uniform(0.0, 2.0)) * 1.03
        add(mix, ping(freq, 0.16, ((1.0, 1.0), (2.41, 0.3))), 0.24 + index * 0.05 + rng.uniform(0.0, 0.03), 0.22)
    whirr = tone(0.4, [(0.0, 440.0), (0.4, 466.0)], (1.0, 0.5), (7.0, 0.03))
    add(mix, shape(whirr, [(0.0, 0.0), (0.1, 0.4), (0.4, 0.0)]), 0.25, 0.15)
    return mix, 1.4


def olhar_do_veu(rng):
    """Olhar do Véu: um zumbido grave que abre como um olho, duas notas que se afastam
    devagar (o transe) e um tremor que gira e some."""
    length = 1.0
    mix = silence(length)
    drone = tone(length, [(0.0, 110.0), (1.0, 98.0)], (1.0, 0.5, 0.3), (0.8, 0.01))
    add(mix, shape(drone, [(0.0, 0.0), (0.25, 0.8), (0.8, 0.6), (1.0, 0.0)]), 0.0, 0.5)
    for start, end in ((440.0, 415.3), (440.0, 466.2)):
        layer = tone(0.85, [(0.0, start), (0.85, end)], (1.0, 0.2), (5.0, 0.012))
        add(mix, shape(layer, [(0.0, 0.0), (0.2, 0.7), (0.65, 0.5), (0.85, 0.0)]), 0.12, 0.28)
    swirl = band(noise(rng, 0.8), [(0.0, 600.0), (0.4, 2200.0), (0.8, 900.0)], 3.0)
    swirl = [value * (0.6 + 0.4 * math.sin(2.0 * math.pi * 6.0 * index / RATE)) for index, value in enumerate(swirl)]
    add(mix, shape(swirl, [(0.0, 0.0), (0.2, 1.0), (0.8, 0.0)]), 0.15, 0.45)
    add(mix, ping(1760.0, 0.4, ((1.0, 1.0), (2.76, 0.25))), 0.1, 0.18)
    return mix, 1.5


def vortice_do_portal(rng):
    """Vórtice do Portal: o portal abre com um estalo, o ar é sugado num rugido que gira
    cada vez mais rápido e desce, com pedrinhas batendo, e fecha num baque."""
    length = 0.9
    mix = silence(length)
    add(mix, click(rng, 2400.0, 0.03, 1.0), 0.0, 1.0)
    add(mix, ping(880.0, 0.3, ((1.0, 1.0), (1.5, 0.5))), 0.0, 0.25)
    suck = band(noise(rng, 0.75), [(0.0, 2600.0), (0.75, 300.0)], 1.6)
    suck = [value * (0.55 + 0.45 * math.sin(2.0 * math.pi * (6.0 * index / RATE + 9.0 * (index / RATE) ** 2))) for index, value in enumerate(suck)]
    add(mix, shape(suck, [(0.0, 0.0), (0.1, 1.0), (0.6, 0.9), (0.75, 0.0)]), 0.03, 1.0)
    hum = tone(0.75, [(0.0, 220.0), (0.75, 110.0)], (1.0, 0.4, 0.2))
    add(mix, shape(hum, [(0.0, 0.0), (0.15, 0.6), (0.75, 0.0)]), 0.03, 0.35)
    for index in range(6):
        add(mix, click(rng, rng.uniform(900.0, 1800.0), 0.02, 2.0), 0.15 + index * 0.08 + rng.uniform(0.0, 0.03), 0.5)
    add(mix, thud(150.0, 45.0, 0.15), 0.74, 1.0)
    return mix, 1.6


def teleporte(rng):
    """Teleporte: o corpo se desfaz num chiado que sobe e some de repente, um instante de
    silêncio, e reaparece num brilho de notas que descem até assentar."""
    length = 0.9
    mix = silence(length)
    out = band(noise(rng, 0.32), [(0.0, 1500.0), (0.32, 8000.0)], 1.2)
    add(mix, shape(out, [(0.0, 0.0), (0.05, 0.6), (0.3, 1.0), (0.32, 0.0)]), 0.0, 0.7)
    rise = tone(0.32, [(0.0, 523.25), (0.32, 2093.0)], (1.0, 0.3))
    add(mix, shape(rise, [(0.0, 0.0), (0.05, 0.6), (0.32, 0.0)]), 0.0, 0.3)
    add(mix, click(rng, 6000.0, 0.01, 1.0), 0.32, 0.8)
    for index, freq in enumerate((2093.0, 1568.0, 1318.5, 1046.5)):
        add(mix, ping(freq, 0.22, ((1.0, 1.0), (2.0, 0.25))), 0.42 + index * 0.05, 0.3)
    back = band(noise(rng, 0.3), [(0.0, 7000.0), (0.3, 2500.0)], 1.2)
    add(mix, shape(back, [(0.0, 0.0), (0.02, 0.8), (0.3, 0.0)]), 0.42, 0.5)
    add(mix, thud(220.0, 110.0, 0.1), 0.62, 0.4)
    return mix, 1.5


def estilhaco(rng):
    """Estilhaço: o ferro se partindo num estalo metálico, a lasca zunindo no ar e o
    tilintar do metal quente."""
    length = 0.5
    mix = silence(length)
    add(mix, click(rng, 3000.0, 0.03, 1.5), 0.0, 1.4)
    add(mix, ping(1240.0, 0.3, ((1.0, 1.0), (2.76, 0.6), (5.4, 0.3))), 0.0, 0.4)
    whizz = band(noise(rng, 0.2), [(0.0, 2500.0), (0.2, 5500.0)], 2.0)
    add(mix, shape(whizz, [(0.0, 0.0), (0.03, 1.0), (0.2, 0.0)]), 0.04, 0.8)
    add(mix, shape(tone(0.2, [(0.0, 900.0), (0.2, 1400.0)], (1.0, 0.4)), [(0.0, 0.0), (0.04, 0.5), (0.2, 0.0)]), 0.04, 0.2)
    add(mix, crackles(rng, length, 45.0, 0.05, 0.45, 0.6, 4200.0), 0.0, 0.7)
    return mix, 1.8


def jato_de_escoria(rng):
    """Jato de Escória: uma golfada grossa, o jato fervendo num chiado borbulhante e as
    gotas pesadas de escória caindo e chiando."""
    length = 0.75
    mix = silence(length)
    add(mix, thud(140.0, 70.0, 0.12), 0.0, 1.0)
    gush = low(noise(rng, 0.55), [(0.0, 500.0), (0.15, 1600.0), (0.55, 700.0)], 1.0)
    add(mix, flutter(rng, shape(gush, [(0.0, 0.0), (0.06, 1.0), (0.4, 0.7), (0.55, 0.0)]), 30.0, 0.6), 0.02, 1.0)
    for index in range(9):
        add(mix, bubble(rng.uniform(140.0, 300.0), 0.06), 0.05 + index * 0.05, 0.4)
    sizzle = shape(band(noise(rng, 0.45), 5000.0, 1.2), [(0.0, 0.0), (0.05, 1.0), (0.45, 0.0)])
    add(mix, flutter(rng, sizzle, 50.0, 0.6), 0.25, 0.5)
    for at in (0.38, 0.5, 0.6):
        add(mix, thud(110.0, 55.0, 0.08), at, 0.4)
    return mix, 2.0


def tempera(rng):
    """Têmpera: o metal esquentando num zumbido que sobe, a água fria batendo num chiado
    de vapor e o metal pronto tinindo como um sino."""
    length = 1.0
    mix = silence(length)
    heat = tone(0.4, [(0.0, 180.0), (0.4, 320.0)], (1.0, 0.6, 0.4, 0.25))
    add(mix, shape(heat, [(0.0, 0.0), (0.3, 0.7), (0.4, 0.0)]), 0.0, 0.4)
    add(mix, crackles(rng, 0.4, 40.0, 0.0, 0.4, 0.5, 3000.0), 0.0, 0.6)
    add(mix, shape(low(noise(rng, 0.1), 1200.0), [(0.0, 0.0), (0.01, 1.0), (0.1, 0.0)]), 0.38, 1.0)
    steam = band(noise(rng, 0.45), [(0.0, 6000.0), (0.45, 3500.0)], 0.8)
    add(mix, flutter(rng, shape(steam, [(0.0, 0.0), (0.03, 1.0), (0.45, 0.0)]), 40.0, 0.4), 0.4, 0.8)
    add(mix, ping(587.33, 0.5, ((1.0, 1.0), (2.0, 0.4), (2.76, 0.35), (5.4, 0.15))), 0.62, 0.55)
    add(mix, ping(880.0, 0.4, ((1.0, 1.0), (2.76, 0.3))), 0.66, 0.3)
    return mix, 1.6


def metal_fundido(rng):
    """Metal Fundido: a porta da fornalha rangendo, o metal despejado num ronco grosso e
    o chão pegando fogo em labaredas que estalam."""
    length = 0.9
    mix = silence(length)
    creak = tone(0.16, [(0.0, 260.0), (0.16, 180.0)], (1.0, 0.7, 0.5, 0.4, 0.3))
    add(mix, shape(creak, [(0.0, 0.0), (0.03, 0.6), (0.16, 0.0)]), 0.0, 0.4)
    add(mix, click(rng, 2000.0, 0.03, 1.2), 0.15, 0.8)
    pour = low(noise(rng, 0.6), [(0.0, 400.0), (0.2, 900.0), (0.6, 500.0)], 1.1)
    add(mix, flutter(rng, shape(pour, [(0.0, 0.0), (0.08, 1.0), (0.6, 0.0)]), 22.0, 0.5), 0.16, 1.2)
    for index in range(6):
        add(mix, bubble(rng.uniform(90.0, 180.0), 0.08), 0.22 + index * 0.07, 0.5)
    roar = band(noise(rng, 0.5), 700.0, 0.8)
    add(mix, flutter(rng, shape(roar, [(0.0, 0.0), (0.1, 1.0), (0.5, 0.0)]), 25.0, 0.5), 0.4, 0.8)
    add(mix, crackles(rng, length, 70.0, 0.4, 0.85), 0.0, 0.8)
    return mix, 1.9


def guarda_de_ferro(rng):
    """Guarda de Ferro: as placas se fechando em três batidas de metal, a última mais
    forte, e o escudo vibrando num zumbido firme."""
    length = 1.0
    mix = silence(length)
    for index, (at, freq) in enumerate(((0.0, 620.0), (0.12, 540.0), (0.26, 440.0))):
        weight = 0.6 + index * 0.25
        add(mix, click(rng, 2600.0, 0.03, 1.4), at, weight * 1.2)
        add(mix, ping(freq, 0.35, ((1.0, 1.0), (2.76, 0.55), (5.4, 0.25))), at, weight * 0.5)
        add(mix, thud(130.0, 60.0, 0.1), at, weight * 0.6)
    hum = tone(0.65, 220.0, (1.0, 0.5, 0.3), (6.0, 0.006))
    add(mix, shape(hum, [(0.0, 0.0), (0.1, 0.7), (0.5, 0.5), (0.65, 0.0)]), 0.3, 0.35)
    return mix, 1.7


def choque_de_pelo(rng):
    """Choque de Pelo: o pelo esfregando num farfalhar fofo, o esbarrão abafado e a
    estática estalando em faíscas curtas."""
    length = 0.55
    mix = silence(length)
    rub = band(noise(rng, 0.18), [(0.0, 1500.0), (0.18, 3500.0)], 0.9)
    add(mix, flutter(rng, shape(rub, [(0.0, 0.0), (0.08, 1.0), (0.18, 0.0)]), 80.0, 0.7), 0.0, 0.6)
    add(mix, thud(150.0, 70.0, 0.12), 0.16, 1.1)
    add(mix, shape(low(noise(rng, 0.08), 600.0), [(0.0, 0.0), (0.01, 1.0), (0.08, 0.0)]), 0.16, 0.8)
    for index in range(7):
        add(mix, click(rng, rng.uniform(5000.0, 8000.0), 0.01, 1.5), 0.18 + index * 0.04 + rng.uniform(0.0, 0.02), 0.9)
    add(mix, shape(zap(0.2, 180.0, 31.0), [(0.0, 0.0), (0.01, 0.6), (0.2, 0.0)]), 0.18, 0.3)
    return mix, 1.9


def estatica(rng):
    """Estática: o pelo arrepiando num chiado que cresce, um zumbido que carrega e a
    descarga em três estalos secos que se espalham."""
    length = 0.75
    mix = silence(length)
    bristle = band(noise(rng, 0.35), [(0.0, 3000.0), (0.35, 7000.0)], 1.0)
    add(mix, flutter(rng, shape(bristle, [(0.0, 0.0), (0.33, 1.0), (0.35, 0.0)]), 60.0, 0.5), 0.0, 0.5)
    charge = zap(0.35, [(0.0, 90.0), (0.35, 200.0)], 27.0)
    add(mix, high(shape(charge, [(0.0, 0.0), (0.3, 0.8), (0.35, 0.0)]), 250.0), 0.0, 0.35)
    for at in (0.35, 0.42, 0.5):
        add(mix, click(rng, 6000.0, 0.025, 1.0), at, 1.3)
        add(mix, shape(band(noise(rng, 0.12), 4500.0, 1.2), [(0.0, 0.0), (0.004, 1.0), (0.12, 0.0)]), at, 0.6)
    add(mix, crackles(rng, length, 60.0, 0.4, 0.72, 0.7, 6000.0), 0.0, 0.8)
    return mix, 1.9


def investida_faiscante(rng):
    """Investida Faiscante: passos rápidos com faíscas, o zumbido da corrida que sobe e o
    encontrão com um estouro elétrico."""
    length = 0.6
    mix = silence(length)
    for index in range(5):
        at = index * 0.06
        add(mix, thud(120.0, 80.0, 0.04), at, 0.5)
        add(mix, click(rng, 5500.0, 0.01, 1.5), at + 0.01, 0.6)
    run = zap(0.32, [(0.0, 140.0), (0.32, 320.0)], 35.0)
    add(mix, high(shape(run, [(0.0, 0.0), (0.05, 0.5), (0.3, 1.0), (0.32, 0.0)]), 300.0), 0.0, 0.4)
    add(mix, thud(170.0, 50.0, 0.16), 0.32, 1.3)
    add(mix, click(rng, 4000.0, 0.03, 1.0), 0.32, 1.3)
    burst = band(noise(rng, 0.22), 6000.0, 1.0)
    add(mix, shape(burst, [(0.0, 0.0), (0.004, 1.0), (0.22, 0.0)]), 0.32, 0.7)
    add(mix, crackles(rng, length, 70.0, 0.32, 0.55, 0.8, 5500.0), 0.0, 0.8)
    return mix, 2.0


def avalanche_estatica(rng):
    """Avalanche Estática: a cauda de cristal tilintando, a neve despencando num ronco
    que se espalha e faíscas estalando dentro dela, e a geada cristalizando no fim."""
    length = 0.9
    mix = silence(length)
    for index, freq in enumerate((2637.0, 3136.0)):
        add(mix, ping(freq, 0.18, ((1.0, 1.0), (2.41, 0.3))), index * 0.04, 0.3)
    rumble = low(noise(rng, 0.65), [(0.0, 300.0), (0.2, 1200.0), (0.65, 400.0)], 0.9)
    add(mix, flutter(rng, shape(rumble, [(0.0, 0.0), (0.12, 1.0), (0.65, 0.0)]), 15.0, 0.5), 0.08, 1.1)
    powder = high(noise(rng, 0.6), 3000.0)
    add(mix, shape(powder, [(0.0, 0.0), (0.15, 0.6), (0.6, 0.0)]), 0.1, 0.4)
    add(mix, crackles(rng, length, 40.0, 0.15, 0.7, 0.7, 6500.0), 0.0, 0.7)
    for index in range(5):
        add(mix, ping(rng.uniform(3000.0, 4500.0), 0.12, ((1.0, 1.0), (2.0, 0.2))), 0.62 + index * 0.04, 0.15)
    return mix, 1.7


def lingua_acida(rng):
    """Língua Ácida: a boca abrindo num estalo molhado, a língua esticando num chicote
    úmido, o tapa grudento e a gosma chiando."""
    length = 0.55
    mix = silence(length)
    add(mix, bubble(300.0, 0.05), 0.0, 0.6)
    lash = band(noise(rng, 0.13), [(0.0, 800.0), (0.13, 3200.0)], 1.5)
    add(mix, shape(lash, [(0.0, 0.0), (0.1, 1.0), (0.13, 0.0)]), 0.03, 0.7)
    add(mix, click(rng, 1500.0, 0.03, 0.8), 0.16, 1.4)
    add(mix, shape(low(noise(rng, 0.08), 900.0), [(0.0, 0.0), (0.005, 1.0), (0.08, 0.0)]), 0.16, 0.9)
    for index in range(4):
        add(mix, bubble(rng.uniform(250.0, 500.0), 0.04), 0.2 + index * 0.05, 0.4)
    sizzle = shape(band(noise(rng, 0.3), 4500.0, 1.0), [(0.0, 0.0), (0.03, 1.0), (0.3, 0.0)])
    add(mix, flutter(rng, sizzle, 40.0, 0.6), 0.22, 0.45)
    return mix, 1.8


def pele_de_nectar(rng):
    """Pele de Néctar: o néctar grosso escorrendo em glups lentos, um brilho doce em notas
    que sobem e os brotos abrindo num farfalhar."""
    length = 0.9
    mix = silence(length)
    for index, f0 in enumerate((180.0, 150.0, 210.0, 170.0)):
        add(mix, bubble(f0, 0.1), index * 0.1, 0.6)
    goo = low(noise(rng, 0.45), 500.0)
    add(mix, flutter(rng, shape(goo, [(0.0, 0.0), (0.1, 0.8), (0.45, 0.0)]), 10.0, 0.5), 0.0, 0.5)
    for index, freq in enumerate((783.99, 987.77, 1174.7, 1568.0)):
        add(mix, ping(freq, 0.25, ((1.0, 1.0), (2.0, 0.2))), 0.38 + index * 0.07, 0.3)
    rustle = band(noise(rng, 0.3), 3500.0, 0.8)
    add(mix, flutter(rng, shape(rustle, [(0.0, 0.0), (0.05, 0.7), (0.3, 0.0)]), 70.0, 0.7), 0.55, 0.4)
    return mix, 1.5


def abraco_da_flor(rng):
    """Abraço da Flor: as pétalas se fechando num sopro, o aperto num rangido abafado e o
    néctar pingando numa poça que borbulha."""
    length = 0.75
    mix = silence(length)
    close = low(noise(rng, 0.18), [(0.0, 300.0), (0.12, 1300.0), (0.18, 400.0)], 0.9)
    add(mix, shape(close, [(0.0, 0.0), (0.12, 1.0), (0.18, 0.0)]), 0.0, 0.8)
    add(mix, thud(130.0, 60.0, 0.15), 0.16, 1.1)
    squeeze = tone(0.22, [(0.0, 140.0), (0.22, 110.0)], (1.0, 0.7, 0.5, 0.4, 0.3, 0.2))
    add(mix, low(shape(squeeze, [(0.0, 0.0), (0.05, 0.6), (0.22, 0.0)]), 800.0), 0.18, 0.5)
    for at in (0.38, 0.47, 0.54):
        add(mix, bubble(rng.uniform(400.0, 600.0), 0.05), at, 0.5)
    for index in range(6):
        add(mix, bubble(rng.uniform(120.0, 220.0), 0.08), 0.5 + index * 0.035, 0.35)
    return mix, 1.7


def po_cintilante(rng):
    """Pó Cintilante: um bater de asas, o pó voando num chiado brilhante e notas que
    rodam para cima e para baixo, tontas."""
    length = 0.6
    mix = silence(length)
    flap = low(noise(rng, 0.09), [(0.0, 300.0), (0.04, 1200.0), (0.09, 300.0)], 0.9)
    add(mix, shape(flap, [(0.0, 0.0), (0.04, 1.0), (0.09, 0.0)]), 0.0, 0.7)
    hiss = band(noise(rng, 0.4), [(0.0, 5000.0), (0.4, 8000.0)], 1.0)
    add(mix, flutter(rng, shape(hiss, [(0.0, 0.0), (0.05, 1.0), (0.4, 0.0)]), 70.0, 0.7), 0.08, 0.45)
    notes = (1568.0, 2093.0, 1760.0, 2349.3, 1975.5, 1661.2, 2217.5)
    for index, freq in enumerate(notes):
        add(mix, ping(freq, 0.12, ((1.0, 1.0), (2.0, 0.25))), 0.1 + index * 0.055, 0.26)
    wobble = tone(0.4, 900.0, (1.0, 0.3), (9.0, 0.06))
    add(mix, shape(wobble, [(0.0, 0.0), (0.1, 0.4), (0.4, 0.0)]), 0.12, 0.12)
    return mix, 1.5


def po_animador(rng):
    """Pó Animador: um sopro doce, o pó brilhando e notas animadas que sobem num arpejo
    maior até um acorde alegre."""
    length = 0.8
    mix = silence(length)
    puff = band(noise(rng, 0.25), [(0.0, 1500.0), (0.25, 4500.0)], 0.9)
    add(mix, shape(puff, [(0.0, 0.0), (0.08, 0.8), (0.25, 0.0)]), 0.0, 0.5)
    for index, freq in enumerate((C5, E5, G5, C6)):
        add(mix, ping(freq, 0.22, ((1.0, 1.0), (2.0, 0.3), (3.0, 0.1))), 0.08 + index * 0.07, 0.35)
    for freq in (C6, 1318.5, 1568.0):
        chord = tone(0.35, freq, (1.0, 0.2), (6.0, 0.006))
        add(mix, shape(chord, [(0.0, 0.0), (0.03, 0.6), (0.35, 0.0)]), 0.38, 0.15)
    add(mix, shape(high(noise(rng, 0.4), 7000.0), [(0.0, 0.0), (0.05, 0.4), (0.4, 0.0)]), 0.35, 0.3)
    return mix, 1.5


def ovacao(rng):
    """Ovação: uma fanfarra curta que sobe, a festa em palmas de plateia e o confete
    caindo em estalinhos e tilintares."""
    length = 1.0
    mix = silence(length)
    for index, freq in enumerate((G4, C5, E5)):
        horn = tone(0.12, freq, (1.0, 0.7, 0.5, 0.35, 0.2))
        add(mix, low(shape(horn, [(0.0, 0.0), (0.01, 0.8), (0.12, 0.0)]), 3000.0), index * 0.09, 0.4)
    horn = tone(0.4, G5, (1.0, 0.7, 0.5, 0.35, 0.2), (6.0, 0.008))
    add(mix, low(shape(horn, [(0.0, 0.0), (0.02, 0.9), (0.3, 0.6), (0.4, 0.0)]), 3000.0), 0.27, 0.45)
    for _ in range(45):
        at = rng.uniform(0.3, 0.92)
        add(mix, click(rng, rng.uniform(1200.0, 2500.0), 0.02, 1.0), at, rng.uniform(0.3, 0.8))
    for index in range(8):
        add(mix, ping(rng.choice(PENTATONIC) * 1.5, 0.1, ((1.0, 1.0),)), 0.35 + index * 0.07 + rng.uniform(0.0, 0.03), 0.18)
    return mix, 1.5


def mel_grudento(rng):
    """Mel Grudento: o mel derramado num escorrer grosso e lento, glups graves e fios
    grudentos se soltando em estalos molhados."""
    length = 0.8
    mix = silence(length)
    pour = low(noise(rng, 0.55), [(0.0, 300.0), (0.2, 700.0), (0.55, 250.0)], 1.0)
    add(mix, flutter(rng, shape(pour, [(0.0, 0.0), (0.1, 1.0), (0.55, 0.0)]), 8.0, 0.6), 0.0, 0.9)
    for index, f0 in enumerate((110.0, 95.0, 125.0, 100.0)):
        add(mix, bubble(f0, 0.12), 0.05 + index * 0.13, 0.7)
    for index in range(4):
        add(mix, click(rng, rng.uniform(700.0, 1100.0), 0.04, 0.8), 0.45 + index * 0.08, 0.6)
        add(mix, bubble(rng.uniform(350.0, 500.0), 0.04), 0.46 + index * 0.08, 0.3)
    return mix, 1.6


def zumbido(rng):
    """Zumbido: as asas acelerando até um zumbido de abelha grave e áspero que treme e se
    espalha à frente."""
    length = 0.8
    mix = silence(length)
    pitch = [(0.0, 120.0), (0.15, 210.0), (0.65, 225.0), (0.8, 190.0)]
    buzz = tone(length, pitch, (1.0, 0.8, 0.65, 0.5, 0.4, 0.3, 0.25, 0.2), (14.0, 0.02))
    buzz = [value * (0.75 + 0.25 * math.sin(2.0 * math.pi * 11.0 * index / RATE)) for index, value in enumerate(buzz)]
    add(mix, shape(buzz, [(0.0, 0.0), (0.12, 0.8), (0.6, 1.0), (0.8, 0.0)]), 0.0, 0.5)
    add(mix, band(shape(buzz, [(0.0, 0.0), (0.12, 1.0), (0.8, 0.0)]), 1400.0, 2.0), 0.0, 1.2)
    wings = band(noise(rng, length), 2500.0, 1.5)
    add(mix, flutter(rng, shape(wings, [(0.0, 0.0), (0.15, 0.6), (0.8, 0.0)]), 120.0, 0.6), 0.0, 0.35)
    return mix, 2.0


def nuvem_de_polen(rng):
    """Nuvem de Pólen: o pelo sacudindo num farfalhar, a nuvem saindo num sopro macio que
    se espalha, e um espirro de grãozinhos caindo."""
    length = 0.8
    mix = silence(length)
    shake = band(noise(rng, 0.2), 2500.0, 0.9)
    shake = [value * (0.5 + 0.5 * math.sin(2.0 * math.pi * 22.0 * index / RATE)) for index, value in enumerate(shake)]
    add(mix, shape(shake, [(0.0, 0.0), (0.05, 1.0), (0.2, 0.0)]), 0.0, 0.6)
    puff = low(noise(rng, 0.6), [(0.0, 500.0), (0.15, 2200.0), (0.6, 800.0)], 0.8)
    add(mix, shape(puff, [(0.0, 0.0), (0.12, 1.0), (0.6, 0.0)]), 0.15, 0.9)
    add(mix, crackles(rng, length, 50.0, 0.3, 0.78, 0.35, 7000.0), 0.0, 0.7)
    for index, freq in enumerate((1318.5, 1174.7, 987.77)):
        add(mix, ping(freq, 0.18, ((1.0, 1.0), (2.0, 0.2))), 0.3 + index * 0.08, 0.15)
    return mix, 1.4


def chuva_de_mel(rng):
    """Chuva de Mel: o mel lançado num sopro pesado e as gotas grossas caindo em
    respingos graves e grudentos, uma atrás da outra."""
    length = 0.7
    mix = silence(length)
    throw = low(noise(rng, 0.15), [(0.0, 400.0), (0.1, 1300.0), (0.15, 400.0)], 0.9)
    add(mix, shape(throw, [(0.0, 0.0), (0.1, 1.0), (0.15, 0.0)]), 0.0, 0.7)
    for index in range(7):
        at = 0.18 + index * 0.06 + rng.uniform(0.0, 0.02)
        add(mix, thud(rng.uniform(160.0, 220.0), 70.0, 0.07), at, 0.7)
        add(mix, bubble(rng.uniform(180.0, 300.0), 0.06), at + 0.005, 0.5)
        add(mix, click(rng, 900.0, 0.03, 0.8), at, 0.5)
    return mix, 1.8


def redemoinho(rng):
    """Redemoinho: o vento girando num assobio que sobe e desce em ondas, com folhas
    batendo, e fica rodando no chão."""
    length = 0.8
    mix = silence(length)
    whirl = band(noise(rng, length), [(0.0, 500.0), (0.3, 1800.0), (0.8, 1000.0)], 2.2)
    whirl = [value * (0.5 + 0.5 * math.sin(2.0 * math.pi * 7.0 * index / RATE)) for index, value in enumerate(whirl)]
    add(mix, shape(whirl, [(0.0, 0.0), (0.15, 1.0), (0.65, 0.8), (0.8, 0.0)]), 0.0, 1.0)
    whistle = tone(length, [(0.0, 600.0), (0.4, 950.0), (0.8, 700.0)], (1.0,), (7.0, 0.05))
    add(mix, shape(whistle, [(0.0, 0.0), (0.2, 0.3), (0.6, 0.2), (0.8, 0.0)]), 0.0, 0.25)
    add(mix, shape(low(noise(rng, length), 300.0), [(0.0, 0.0), (0.2, 0.8), (0.8, 0.0)]), 0.0, 0.6)
    for index in range(8):
        add(mix, click(rng, rng.uniform(2500.0, 4000.0), 0.015, 1.0), 0.1 + index * 0.08 + rng.uniform(0.0, 0.04), 0.4)
    return mix, 1.5


def mordida_sedenta(rng):
    """Mordida Sedenta: um sopro sombrio, as presas se fechando num estalo seco e a vida
    sendo sugada num gole que desce, com um pulso grave de coração."""
    length = 0.7
    mix = silence(length)
    dark = low(noise(rng, 0.15), [(0.0, 200.0), (0.15, 900.0)], 1.2)
    add(mix, shape(dark, [(0.0, 0.0), (0.13, 1.0), (0.15, 0.0)]), 0.0, 0.7)
    add(mix, click(rng, 3400.0, 0.02, 1.5), 0.15, 1.6)
    add(mix, click(rng, 2200.0, 0.02, 1.5), 0.165, 1.0)
    add(mix, thud(150.0, 45.0, 0.15), 0.15, 1.1)
    drain = band(noise(rng, 0.4), [(0.0, 2500.0), (0.4, 400.0)], 2.5)
    add(mix, shape(drain, [(0.0, 0.0), (0.05, 1.0), (0.4, 0.0)]), 0.22, 0.8)
    pull = tone(0.4, [(0.0, 660.0), (0.4, 220.0)], (1.0, 0.3), (8.0, 0.02))
    add(mix, shape(pull, [(0.0, 0.0), (0.05, 0.5), (0.4, 0.0)]), 0.22, 0.25)
    for at in (0.45, 0.58):
        add(mix, thud(70.0, 45.0, 0.1), at, 0.8)
    return mix, 1.8


def cabecada_zen(rng):
    """Cabeçada Zen: o avanço num sopro curto, os chifres batendo num estalo seco com um
    baque, e um sino calmo que fica soando."""
    length = 0.8
    mix = silence(length)
    rush = band(noise(rng, 0.16), [(0.0, 600.0), (0.16, 2000.0)], 1.4)
    add(mix, shape(rush, [(0.0, 0.0), (0.14, 1.0), (0.16, 0.0)]), 0.0, 0.8)
    add(mix, click(rng, 1900.0, 0.03, 2.5), 0.16, 1.6)
    add(mix, thud(160.0, 60.0, 0.16), 0.16, 1.3)
    add(mix, ping(660.0, 0.6, ((1.0, 1.0), (2.0, 0.35), (2.76, 0.2))), 0.17, 0.5)
    add(mix, ping(990.0, 0.45, ((1.0, 1.0), (2.0, 0.2))), 0.2, 0.25)
    return mix, 1.6


def mantra_firme(rng):
    """Mantra Firme: um canto grave e firme ("om") que cresce, três pedras se encaixando
    em batidas e o escudo fechando num acorde de sino."""
    length = 1.0
    mix = silence(length)
    chant = tone(0.85, 130.0, (1.0, 0.6, 0.45, 0.3, 0.2), (4.5, 0.006))
    chant = [a * 0.4 + b * 2.0 for a, b in zip(chant, band(chant, 450.0, 2.0))]
    add(mix, shape(chant, [(0.0, 0.0), (0.2, 0.7), (0.65, 0.8), (0.85, 0.0)]), 0.0, 0.6)
    for at in (0.2, 0.36, 0.52):
        add(mix, click(rng, rng.uniform(800.0, 1100.0), 0.05, 3.0), at, 1.2)
        add(mix, thud(140.0, 80.0, 0.08), at, 0.5)
    for freq in (523.25, 784.0, 1046.5):
        add(mix, ping(freq, 0.4, ((1.0, 1.0), (2.76, 0.15))), 0.62, 0.25)
    return mix, 1.3


def olhar_teimoso(rng):
    """Olhar Teimoso: um zumbido grave que pesa e desce devagar, uma nota alta e parada que
    não pisca, e uma pressão que aperta no fim."""
    length = 0.85
    mix = silence(length)
    drone = tone(length, [(0.0, 95.0), (0.85, 72.0)], (1.0, 0.5, 0.35), (0.6, 0.01))
    add(mix, shape(drone, [(0.0, 0.0), (0.2, 0.8), (0.65, 1.0), (0.85, 0.0)]), 0.0, 0.6)
    stare = tone(0.7, 880.0, (1.0, 0.15), (3.0, 0.004))
    add(mix, shape(stare, [(0.0, 0.0), (0.15, 0.5), (0.55, 0.5), (0.7, 0.0)]), 0.05, 0.22)
    beat = tone(0.7, 884.0, (1.0,))
    add(mix, shape(beat, [(0.0, 0.0), (0.15, 0.5), (0.55, 0.5), (0.7, 0.0)]), 0.05, 0.18)
    press = low(noise(rng, 0.3), [(0.0, 200.0), (0.3, 600.0)], 1.5)
    add(mix, shape(press, [(0.0, 0.0), (0.25, 1.0), (0.3, 0.0)]), 0.4, 0.5)
    add(mix, thud(90.0, 45.0, 0.2), 0.68, 0.9)
    return mix, 1.4


def aura_serena(rng):
    """Aura Serena: um acorde macio que se abre, um sopro que gira como as pedras em volta
    e sininhos claros que caem devagar."""
    length = 1.0
    mix = silence(length)
    for freq in (C5, E5, G5):
        for detune in (1.0, 1.004):
            pad = tone(0.9, freq * detune, (1.0, 0.25, 0.08), (5.0, 0.003))
            add(mix, shape(pad, [(0.0, 0.0), (0.3, 0.6), (0.7, 0.5), (0.9, 0.0)]), 0.0, 0.16)
    swirl = band(noise(rng, 0.85), [(0.0, 900.0), (0.85, 1800.0)], 2.5)
    swirl = [value * (0.5 + 0.5 * math.sin(2.0 * math.pi * 3.0 * index / RATE)) for index, value in enumerate(swirl)]
    add(mix, shape(swirl, [(0.0, 0.0), (0.25, 1.0), (0.85, 0.0)]), 0.0, 0.25)
    for index, freq in enumerate((PENTATONIC[6], PENTATONIC[4], PENTATONIC[3], PENTATONIC[1])):
        add(mix, ping(freq, 0.35), 0.3 + index * 0.12, 0.18)
    return mix, 1.0


def fagulha(rng):
    """Fagulha: a faísca acendendo num estalinho, um zunido curto e fino voando e meia dúzia
    de estalinhos de brasa."""
    length = 0.45
    mix = silence(length)
    add(mix, click(rng, 4200.0, 0.012, 1.5), 0.0, 0.7)
    fly = band(noise(rng, 0.25), [(0.0, 2600.0), (0.25, 3800.0)], 3.0)
    add(mix, flutter(rng, shape(fly, [(0.0, 0.0), (0.03, 1.0), (0.2, 0.6), (0.25, 0.0)]), 40.0, 0.5), 0.01, 1.2)
    add(mix, crackles(rng, length, 30.0, 0.02, 0.4), 0.0, 0.4)
    return mix, 1.6


def bafo_quente(rng):
    """Bafo Quente: um bafo largo de ar quente ("haaa"), o fogo rugindo baixo dentro dele e
    a brasa estalando."""
    length = 0.7
    mix = silence(length)
    breath = band(noise(rng, 0.55), [(0.0, 700.0), (0.55, 1100.0)], 0.7)
    breath = [a + b * 0.8 for a, b in zip(breath, band(noise(rng, 0.55), 2400.0, 1.5))]
    add(mix, shape(breath, [(0.0, 0.0), (0.06, 1.0), (0.35, 0.8), (0.55, 0.0)]), 0.0, 0.9)
    roar = flutter(rng, low(noise(rng, 0.55), 500.0), 22.0, 0.6)
    add(mix, shape(roar, [(0.0, 0.0), (0.1, 1.0), (0.45, 0.6), (0.55, 0.0)]), 0.05, 1.0)
    add(mix, crackles(rng, length, 55.0, 0.08, 0.65), 0.0, 0.7)
    return mix, 1.7


def borrifo(rng):
    """Borrifo: um borrifo leve e rápido, um chiado fino como de spray, e gotinhas agudas
    pingando."""
    length = 0.45
    mix = silence(length)
    spray = high(noise(rng, 0.18), 3500.0)
    add(mix, shape(spray, [(0.0, 0.0), (0.01, 1.0), (0.12, 0.5), (0.18, 0.0)]), 0.0, 0.8)
    for _ in range(7):
        add(mix, bubble(rng.uniform(2200.0, 3600.0), 0.025), rng.uniform(0.08, 0.35), rng.uniform(0.2, 0.4))
    return mix, 1.2


def estalo_d_agua(rng):
    """Estalo d'Água: a pinça abrindo num rangido curto, fechando num estalo duplo bem seco
    e a água estourando das pontas."""
    length = 0.6
    mix = silence(length)
    open_ = band(noise(rng, 0.1), [(0.0, 1200.0), (0.1, 700.0)], 4.0)
    add(mix, shape(open_, [(0.0, 0.0), (0.06, 1.0), (0.1, 0.0)]), 0.0, 0.7)
    add(mix, click(rng, 3800.0, 0.02, 2.0), 0.13, 2.0)
    add(mix, click(rng, 2400.0, 0.025, 2.0), 0.142, 1.4)
    add(mix, thud(220.0, 90.0, 0.1), 0.13, 0.8)
    burst = decay(band(noise(rng, 0.3), [(0.0, 2600.0), (0.3, 1200.0)], 0.8), 0.25, 0.002)
    add(mix, burst, 0.14, 1.0)
    for _ in range(5):
        add(mix, bubble(rng.uniform(1300.0, 2600.0), 0.035), rng.uniform(0.2, 0.45), 0.3)
    return mix, 2.2


def mare_vazante(rng):
    """Maré Vazante: a água girando e sendo puxada num ralo que desce de altura, e notas
    calmas que sobem com a vida voltando."""
    length = 0.95
    mix = silence(length)
    swirl = band(noise(rng, 0.65), [(t, 900.0 + 500.0 * math.sin(2.0 * math.pi * 5.0 * t) - 400.0 * t) for t in [i / 100.0 for i in range(66)]], 1.5)
    add(mix, flutter(rng, shape(swirl, [(0.0, 0.0), (0.1, 1.0), (0.5, 0.8), (0.65, 0.0)]), 25.0, 0.4), 0.0, 1.0)
    suck = tone(0.5, [(0.0, 700.0), (0.5, 180.0)], (1.0, 0.3), (9.0, 0.02))
    add(mix, shape(suck, [(0.0, 0.0), (0.08, 0.5), (0.5, 0.0)]), 0.1, 0.3)
    for index, freq in enumerate((G4, C5, E5)):
        add(mix, decay(tone(0.35, freq * 2.0, (1.0, 0.2), (5.0, 0.004)), 0.35, 0.01), 0.5 + index * 0.1, 0.3)
    for _ in range(4):
        add(mix, bubble(rng.uniform(800.0, 1500.0), 0.05), rng.uniform(0.1, 0.55), 0.3)
    return mix, 1.3


def ressaca(rng):
    """Ressaca: a onda crescendo rente ao chão, quebrando num estouro de espuma e o baque de
    quem se atirou junto."""
    length = 0.75
    mix = silence(length)
    swell = low(noise(rng, 0.3), [(0.0, 300.0), (0.3, 2000.0)], 1.0)
    add(mix, shape(swell, [(0.0, 0.0), (0.27, 1.0), (0.3, 0.6)]), 0.0, 1.0)
    foam = [a + b for a, b in zip(high(noise(rng, 0.42), 1500.0), band(noise(rng, 0.42), 900.0, 0.7))]
    add(mix, flutter(rng, decay(foam, 0.4, 0.005), 35.0, 0.5), 0.28, 1.0)
    add(mix, thud(130.0, 50.0, 0.2), 0.3, 1.2)
    add(mix, thud(100.0, 45.0, 0.15), 0.5, 0.6)
    return mix, 1.8


def quebra_mar(rng):
    """Quebra-Mar: uma onda gigante subindo num ronco, explodindo nas pedras num estrondo
    grave com um estalo de rocha, e a chuva de espuma caindo."""
    length = 1.0
    mix = silence(length)
    swell = low(noise(rng, 0.38), [(0.0, 150.0), (0.36, 1500.0)], 1.1)
    add(mix, shape(swell, [(0.0, 0.0), (0.34, 1.0), (0.38, 0.7)]), 0.0, 1.0)
    add(mix, shape(tone(0.4, [(0.0, 50.0), (0.36, 85.0)]), [(0.0, 0.0), (0.34, 1.0), (0.4, 0.0)]), 0.0, 0.6)
    add(mix, decay(tone(0.5, [(0.0, 75.0), (0.5, 32.0)], (1.0, 0.3)), 0.45, 0.002), 0.36, 1.4)
    add(mix, click(rng, 1300.0, 0.04, 2.0), 0.36, 1.2)
    crash = [a + b for a, b in zip(high(noise(rng, 0.6), 400.0), band(noise(rng, 0.6), 1100.0, 0.6))]
    add(mix, flutter(rng, decay(crash, 0.55, 0.004), 28.0, 0.4), 0.36, 1.3)
    spray = shape(high(noise(rng, 0.4), 4500.0), [(0.0, 0.0), (0.1, 1.0), (0.4, 0.0)])
    add(mix, flutter(rng, spray, 40.0, 0.6), 0.55, 0.25)
    return mix, 2.0


def cerca_de_espinhos(rng):
    """Cerca de Espinhos: a terra se abrindo num ronco baixo, os galhos rangendo enquanto
    sobem e os espinhos pipocando em estalos agudos."""
    length = 0.85
    mix = silence(length)
    soil = flutter(rng, low(noise(rng, 0.3), 500.0), 30.0, 0.6)
    add(mix, shape(soil, [(0.0, 0.0), (0.05, 1.0), (0.3, 0.0)]), 0.0, 0.9)
    creak = shape(tone(0.45, [(0.0, 140.0), (0.45, 260.0)], (1.0, 0.7, 0.5, 0.35), (23.0, 0.07)), [(0.0, 0.0), (0.06, 1.0), (0.4, 0.8), (0.45, 0.0)])
    add(mix, band(creak, 800.0, 0.9), 0.08, 0.8)
    for _ in range(9):
        add(mix, click(rng, rng.uniform(2600.0, 4200.0), 0.012, 2.0), rng.uniform(0.25, 0.62), rng.uniform(0.6, 1.1))
    add(mix, click(rng, 1500.0, 0.05, 2.0), 0.55, 1.0)
    return mix, 1.7


def mergulho_da_fenix(rng):
    """Mergulho da Fênix: um assobio que desce rasgando o ar, as folhas chiando em volta e
    a pancada no chão com folhas voando."""
    length = 0.75
    mix = silence(length)
    dive = band(noise(rng, 0.35), [(0.0, 4500.0), (0.35, 900.0)], 3.0)
    add(mix, shape(dive, [(0.0, 0.0), (0.25, 1.0), (0.35, 0.0)]), 0.0, 1.2)
    whistle = tone(0.35, [(0.0, 2200.0), (0.35, 700.0)], (1.0, 0.2))
    add(mix, shape(whistle, [(0.0, 0.0), (0.2, 0.5), (0.35, 0.0)]), 0.0, 0.2)
    leaves = flutter(rng, band(noise(rng, 0.6), 3400.0, 1.0), 50.0, 0.8)
    add(mix, shape(leaves, [(0.0, 0.0), (0.15, 0.6), (0.4, 1.0), (0.6, 0.0)]), 0.1, 0.45)
    add(mix, thud(150.0, 45.0, 0.25), 0.35, 1.4)
    add(mix, decay(low(noise(rng, 0.15), 1200.0), 0.12, 0.002), 0.35, 0.9)
    for _ in range(4):
        add(mix, ping(rng.choice(PENTATONIC[3:]), 0.15), rng.uniform(0.38, 0.55), 0.15)
    return mix, 1.6


def fogueira(rng):
    """Fogueira: o fogo pegando num sopro que sobe, a chama ardendo num ronco baixo e a
    lenha estalando sem parar."""
    length = 0.95
    mix = silence(length)
    catch = low(noise(rng, 0.25), [(0.0, 300.0), (0.25, 1800.0)], 1.0)
    add(mix, shape(catch, [(0.0, 0.0), (0.2, 1.0), (0.25, 0.3)]), 0.0, 0.9)
    burn = flutter(rng, low(noise(rng, 0.75), 650.0), 18.0, 0.6)
    add(mix, shape(burn, [(0.0, 0.0), (0.1, 1.0), (0.55, 0.8), (0.75, 0.0)]), 0.15, 1.6)
    add(mix, crackles(rng, length, 45.0, 0.18, 0.9, freq=3000.0), 0.0, 0.5)
    for _ in range(4):
        add(mix, click(rng, rng.uniform(900.0, 1400.0), 0.03, 2.0), rng.uniform(0.3, 0.85), 0.5)
    return mix, 1.6


def charco(rng):
    """Charco: a água batendo no chão num tapa molhado, se espalhando num chiado baixo e
    as bolhas graves da poça."""
    length = 0.8
    mix = silence(length)
    add(mix, decay(band(noise(rng, 0.2), 900.0, 0.7), 0.15, 0.002), 0.0, 1.4)
    add(mix, thud(140.0, 70.0, 0.12), 0.0, 0.8)
    spread = band(noise(rng, 0.45), [(0.0, 1400.0), (0.45, 700.0)], 0.9)
    add(mix, flutter(rng, shape(spread, [(0.0, 0.0), (0.05, 1.0), (0.45, 0.0)]), 25.0, 0.5), 0.06, 0.7)
    for _ in range(8):
        add(mix, bubble(rng.uniform(500.0, 1100.0), rng.uniform(0.05, 0.08)), rng.uniform(0.2, 0.7), rng.uniform(0.4, 0.8))
    return mix, 1.3


def arrancada_flamejante(rng):
    """Arrancada Flamejante: o fogo acendendo num baque curto, o sopro que acelera e passa
    subindo e descendo, como algo correndo rente ao chão, e o rastro em chamas estalando."""
    length = 1.0
    mix = silence(length)
    add(mix, thud(180.0, 70.0, 0.1), 0.0, 0.9)
    add(mix, decay(band(noise(rng, 0.12), 1200.0, 0.8), 0.08, 0.001), 0.0, 0.8)
    rush = band(noise(rng, 0.34), [(0.0, 500.0), (0.2, 2600.0), (0.34, 900.0)], 1.1)
    rush = [a + b for a, b in zip(rush, low(noise(rng, 0.34), [(0.0, 400.0), (0.2, 1400.0), (0.34, 500.0)]))]
    add(mix, flutter(rng, shape(rush, [(0.0, 0.0), (0.18, 1.0), (0.22, 0.9), (0.34, 0.0)]), 24.0, 0.45), 0.02, 1.3)
    burn = flutter(rng, low(noise(rng, 0.7), 700.0), 20.0, 0.6)
    add(mix, shape(burn, [(0.0, 0.0), (0.08, 1.0), (0.3, 0.6), (0.7, 0.0)]), 0.22, 0.9)
    add(mix, crackles(rng, length, 55.0, 0.15, 0.9, weight=0.7, freq=3200.0), 0.0, 0.6)
    return mix, 1.7


SOUNDS = {
    "mordida_brasa": mordida_brasa,
    "fumaca_densa": fumaca_densa,
    "presa_ignea": presa_ignea,
    "chama_espiral": chama_espiral,
    "couraca_de_cinzas": couraca_de_cinzas,
    "erupcao_solar": erupcao_solar,
    "jato_de_mare": jato_de_mare,
    "espuma_densa": espuma_densa,
    "garra_de_mare": garra_de_mare,
    "casca_fechada": casca_fechada,
    "lamina_d_agua": lamina_d_agua,
    "mare_restauradora": mare_restauradora,
    "torrente": torrente,
    "muralha_de_coral": muralha_de_coral,
    "maremoto": maremoto,
    "chicote_de_raiz": chicote_de_raiz,
    "esporos_sonolentos": esporos_sonolentos,
    "seiva_vital": seiva_vital,
    "folha_navalha": folha_navalha,
    "banho_de_sol": banho_de_sol,
    "tempestade_de_petalas": tempestade_de_petalas,
    "explosao_florida": explosao_florida,
    "uivo": uivo,
    "patada": patada,
    "olhar_manhoso": olhar_manhoso,
    "lufada_cortante": lufada_cortante,
    "danca_do_vento": danca_do_vento,
    "ciclone": ciclone,
    "lamina_sombria": lamina_sombria,
    "pinca_de_aco": pinca_de_aco,
    "garra_de_picareta": garra_de_picareta,
    "beliscao": beliscao,
    "couraca": couraca,
    "geada_silenciosa": geada_silenciosa,
    "nuvem_de_poeira": nuvem_de_poeira,
    "floco_cortante": floco_cortante,
    "arremesso_de_torrao": arremesso_de_torrao,
    "manto_de_neve": manto_de_neve,
    "eco_mental": eco_mental,
    "garra_de_pedra": garra_de_pedra,
    "garra_do_eclipse": garra_do_eclipse,
    "martelo_de_ferro": martelo_de_ferro,
    "lanca_de_cristal": lanca_de_cristal,
    "inverno_mudo": inverno_mudo,
    "grito_congelado": grito_congelado,
    "palavra_guardada": palavra_guardada,
    "pena_afiada": pena_afiada,
    "vento_a_favor": vento_a_favor,
    "rajada_de_penas": rajada_de_penas,
    "nuvem_de_penas": nuvem_de_penas,
    "vendaval": vendaval,
    "rasante": rasante,
    "bicada_de_folha": bicada_de_folha,
    "garra_de_espinho": garra_de_espinho,
    "asa_semeadora": asa_semeadora,
    "faisca_de_alga": faisca_de_alga,
    "corrente_viva": corrente_viva,
    "mare_eletrica": mare_eletrica,
    "desabamento": desabamento,
    "abalo_profundo": abalo_profundo,
    "tempestade_de_algas": tempestade_de_algas,
    "esguicho": esguicho,
    "poca_d_agua": poca_d_agua,
    "laco_de_raizes": laco_de_raizes,
    "brotar": brotar,
    "semear_jardim": semear_jardim,
    "lama_grudenta": lama_grudenta,
    "areia_movedica": areia_movedica,
    "chao_de_geada": chao_de_geada,
    "espinho_venenoso": espinho_venenoso,
    "poca_toxica": poca_toxica,
    "pena_sombria": pena_sombria,
    "olhar_da_lua": olhar_da_lua,
    "voo_silencioso": voo_silencioso,
    "eclipse_lunar": eclipse_lunar,
    "bote": bote,
    "presa_venenosa": presa_venenosa,
    "constricao": constricao,
    "cuspe_acido": cuspe_acido,
    "golpe_de_foice": golpe_de_foice,
    "emboscada": emboscada,
    "danca_da_foice": danca_da_foice,
    "raio_de_sol": raio_de_sol,
    "lamina_solar": lamina_solar,
    "cometa_de_brasa": cometa_de_brasa,
    "jato_gotejante": jato_gotejante,
    "faisca_rastejante": faisca_rastejante,
    "semente_saltitante": semente_saltitante,
    "cometa_de_polen": cometa_de_polen,
    "bola_de_lama": bola_de_lama,
    "estaca_de_gelo": estaca_de_gelo,
    "dardo_gotejante": dardo_gotejante,
    "pena_riscante": pena_riscante,
    "pinca_firme": pinca_firme,
    "ferroada_paralisante": ferroada_paralisante,
    "enterrar": enterrar,
    "bote_da_duna": bote_da_duna,
    "erva_da_bolsa": erva_da_bolsa,
    "atadura_firme": atadura_firme,
    "cochilo": cochilo,
    "ninho_de_ervas": ninho_de_ervas,
    "lampejo": lampejo,
    "casco_prismatico": casco_prismatico,
    "halo_protetor": halo_protetor,
    "raio_prismatico": raio_prismatico,
    "po_arcano": po_arcano,
    "olhar_do_veu": olhar_do_veu,
    "vortice_do_portal": vortice_do_portal,
    "teleporte": teleporte,
    "estilhaco": estilhaco,
    "jato_de_escoria": jato_de_escoria,
    "tempera": tempera,
    "metal_fundido": metal_fundido,
    "guarda_de_ferro": guarda_de_ferro,
    "choque_de_pelo": choque_de_pelo,
    "estatica": estatica,
    "investida_faiscante": investida_faiscante,
    "avalanche_estatica": avalanche_estatica,
    "lingua_acida": lingua_acida,
    "pele_de_nectar": pele_de_nectar,
    "abraco_da_flor": abraco_da_flor,
    "po_cintilante": po_cintilante,
    "po_animador": po_animador,
    "ovacao": ovacao,
    "mel_grudento": mel_grudento,
    "zumbido": zumbido,
    "nuvem_de_polen": nuvem_de_polen,
    "chuva_de_mel": chuva_de_mel,
    "redemoinho": redemoinho,
    "mordida_sedenta": mordida_sedenta,
    "cabecada_zen": cabecada_zen,
    "mantra_firme": mantra_firme,
    "olhar_teimoso": olhar_teimoso,
    "aura_serena": aura_serena,
    "fagulha": fagulha,
    "bafo_quente": bafo_quente,
    "borrifo": borrifo,
    "estalo_d_agua": estalo_d_agua,
    "mare_vazante": mare_vazante,
    "ressaca": ressaca,
    "quebra_mar": quebra_mar,
    "cerca_de_espinhos": cerca_de_espinhos,
    "mergulho_da_fenix": mergulho_da_fenix,
    "fogueira": fogueira,
    "charco": charco,
    "arrancada_flamejante": arrancada_flamejante,
}


def write(slug, mix, drive):
    mix = [math.tanh(value * drive) for value in mix]
    # Uma rampa de 3 ms no fim evita o estalo do corte.
    fade = count_of(0.003)
    for index in range(fade):
        mix[-1 - index] *= index / fade
    loudest = max(abs(value) for value in mix) or 1.0
    frames = b"".join(struct.pack("<h", int(value / loudest * PEAK * 32767)) for value in mix)
    out = OUT_DIR / (slug + ".wav")
    out.parent.mkdir(parents=True, exist_ok=True)
    with wave.open(str(out), "wb") as file:
        file.setnchannels(1)
        file.setsampwidth(2)
        file.setframerate(RATE)
        file.writeframes(frames)
    print("ok: %s %.2f s" % (out.name, len(mix) / RATE))


def main():
    only = sys.argv[1:]
    for slug, make in SOUNDS.items():
        if only and slug not in only:
            continue
        mix, drive = make(random.Random(zlib.crc32(slug.encode())))
        write(slug, mix, drive)


if __name__ == "__main__":
    main()
