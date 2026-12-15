"""Compositor das músicas da luta (.specs/battle-intro/02-battle-music.md).

As três músicas são composições originais deste projeto, em estilo retrô de
videogame de bolso: progressões de acordes e ritmos comuns do gênero, sem
melodia de jogo nenhum. Este script é a partitura: mude as notas, o andamento
ou os volumes aqui e rode de novo.

    python client/assets/music/compose.py

Gera, ao lado deste arquivo, battle_wild.ogg, battle_tamer.ogg, battle_arena.ogg
(a luta da Arena, battle-intro/04), victory.ogg,
explore.ogg (a música de fundo de Explorar zona, battle-intro/03) e as 6 das
áreas das ilhas (area-music/04): town_1.ogg e town_2.ogg (Cidade), calm_1.ogg e
calm_2.ogg (Campo) e danger_1.ogg e danger_2.ogg (Perigo), e as 15 de
area-music/05 (breeze e still_lake, as bem calmas, market, harbor, forest, cave,
dunes, snowfall, festival, night_waltz, ruins, road, volcano, swamp e tropical),
e as 20 de area-music/06 (de dawn a bounce, cada uma com o seu jeito),
que tocam inteiras, sem loop, e terminam numa cadência para a próxima da lista
entrar, e a opening.ogg, a música calma da abertura do Hub (hub-start/07), em
loop e tocada baixinha, e a hub_1.ogg e a hub_2.ogg, as do Hub e das telas de menu
(hub-start/24), que também tocam inteiras, sem loop.
Só usa a biblioteca padrão do Python e o ffmpeg (com libvorbis) no PATH. Rodar
de novo dá os mesmos arquivos.

Cada música de luta começa com uma abertura que toca uma vez só, as batidas
fortes ("tun tun tun") e uma subida que entra na música; depois, o loop volta
para o fim da abertura. O ponto de volta vai para o `loop_offset` do `.import`.

Quatro canais, como os videogames de bolso:
- pulso 1: a melodia, numa onda quadrada;
- pulso 2: os acordes em arpejo, numa onda quadrada mais fina e mais baixa;
- triangular: o baixo;
- ruído: a percussão (bumbo, caixa e chimbal).
"""

from __future__ import annotations

import math
import os
import subprocess
import sys
import tempfile
import wave
from array import array
from dataclasses import dataclass, field

RATE = 44100
HERE = os.path.dirname(os.path.abspath(__file__))
# O pico depois de normalizar: abaixo de 1 para não distorcer.
PEAK = 0.89
# Notas: dó a si, com sustenido; a oitava 4 tem o lá de 440 Hz.
NOTE_NAMES = ["C", "C#", "D", "D#", "E", "F", "F#", "G", "G#", "A", "A#", "B"]
CHORDS = {
    "C": ["C", "E", "G"],
    "D": ["D", "F#", "A"],
    "Dm": ["D", "F", "A"],
    "E": ["E", "G#", "B"],
    "Em": ["E", "G", "B"],
    "F": ["F", "A", "C"],
    "F#m": ["F#", "A", "C#"],
    "G": ["G", "B", "D"],
    "A": ["A", "C#", "E"],
    "Am": ["A", "C", "E"],
    "Bm": ["B", "D", "F#"],
    "B": ["B", "D#", "F#"],
    "Bb": ["A#", "D", "F"],
    "Cm": ["C", "D#", "G"],
    "Eb": ["D#", "G", "A#"],
    "Gm": ["G", "A#", "D"],
    "Ab": ["G#", "C", "D#"],
    "Fm": ["F", "G#", "C"],
    "F#": ["F#", "A#", "C#"],
    "Bdim": ["B", "D", "F"],
    "C#": ["C#", "F", "G#"],
    "C#m": ["C#", "E", "G#"],
    "G#": ["G#", "C", "D#"],
    "G#m": ["G#", "B", "D#"],
    "A#m": ["A#", "C#", "F"],
    "D#m": ["D#", "F#", "A#"],
    "Adim": ["A", "C", "D#"],
    "F#dim": ["F#", "A", "C"],
    "Bb7": ["A#", "D", "F", "G#"],
    "B7": ["B", "D#", "F#", "A"],
    "C7": ["C", "E", "G", "A#"],
    "D7": ["D", "F#", "A", "C"],
    "G7": ["G", "B", "D", "F"],
}


def notes(text: str) -> list[tuple[str, int]]:
    """"E5:4 R:2" -> [("E5", 4), ("R", 2)]: a nota e as semicolcheias."""
    return [(note, int(length)) for note, length in (item.split(":") for item in text.split())]


def frequency(note: str) -> float:
    """"A4" -> 440.0. O último caractere é a oitava."""
    name, octave = note[:-1], int(note[-1])
    semitone = NOTE_NAMES.index(name) + (octave + 1) * 12
    return 440.0 * 2.0 ** ((semitone - 69) / 12.0)


@dataclass
class IntroBar:
    """Um compasso da abertura: batidas de acorde, uma melodia e a percussão."""

    # (semicolcheia de início, duração, notas): a mais grave vai no baixo, as
    # outras nas quadradas, e cada batida tem bumbo.
    stabs: list[tuple[int, int, list[str]]]
    melody: list[tuple[str, int]]
    # Como em DRUM_PATTERNS, mais "r", uma caixa curta para o rufar.
    drums: str


@dataclass
class Song:
    name: str
    bpm: float
    # Cada compasso: os acordes, em partes iguais (1, 2 ou 4), e a melodia em
    # (nota, semicolcheias), somando 16. "R" é pausa.
    bars: list[tuple[list[str], list[tuple[str, int]]]]
    loop: bool
    melody_duty: float = 0.5
    bass_octave: int = 2
    harmony_octave: int = 4
    drums: str = "wild"
    # Tempo de sobra no fim, para a última nota soar (só sem loop).
    tail: float = 0.0
    volumes: dict[str, float] = field(default_factory=dict)
    # A abertura, tocada uma vez antes dos compassos que repetem.
    intro: list[IntroBar] = field(default_factory=list)
    # De quantas em quantas semicolcheias soam o arpejo e o baixo.
    arp_step: int = 1
    bass_step: int = 2
    # Semicolcheias por compasso: 16 no 4/4, 12 no 3/4 e no 6/8.
    meter: int = 16
    # Quanto as semicolcheias pares atrasam, de 0 (reto) a 0,5 (balanço forte).
    swing: float = 0.0
    melody_wave: str = "pulse"
    # "up" (arpejo subindo), "updown", "pad" (o acorde sustentado) ou "waltz"
    # (o acorde nos tempos 2 e 3), "alberti" (1-5-3-5) ou "offbeat" (o acorde
    # nos contratempos, o "um-pá").
    arp_style: str = "up"
    # "octave" (fundamental e oitava), "root", "fifth" (fundamental e quinta),
    # "walk" (1-3-5-3) ou "drone" (uma nota longa por acorde).
    bass_style: str = "octave"
    # (atraso em segundos, quanto volta): o eco por cima da música inteira.
    echo: tuple[float, float] | None = None
    # O pico depois de normalizar: mais baixo deixa a música mais calma.
    peak: float = PEAK
    # A melodia balançando, em semitons (0 desliga).
    vibrato: float = 0.0
    # A melodia repetida no segundo pulso, esses semitons abaixo (0 desliga).
    double: int = 0


# --- Partituras ----------------------------------------------------------------

def wild_battle() -> Song:
    """Contra selvagem: animada, em ré maior, 150 batidas por minuto."""
    section_a = [
        (["D"], [("A4", 2), ("D5", 2), ("F#5", 4), ("E5", 2), ("D5", 2), ("E5", 4)]),
        (["Bm"], [("F#5", 4), ("D5", 2), ("B4", 2), ("D5", 4), ("F#5", 4)]),
        (["G"], [("G5", 6), ("F#5", 2), ("E5", 4), ("D5", 4)]),
        (["A"], [("E5", 8), ("C#5", 4), ("A4", 4)]),
        (["D"], [("A4", 2), ("D5", 2), ("F#5", 4), ("A5", 4), ("F#5", 2), ("A5", 2)]),
        (["Bm"], [("B5", 6), ("A5", 2), ("F#5", 4), ("D5", 4)]),
        (["G", "A"], [("G5", 4), ("B5", 4), ("A5", 4), ("C#6", 4)]),
    ]
    section_b = [
        (["G"], [("B4", 4), ("D5", 4), ("G5", 6), ("F#5", 2)]),
        (["A"], [("E5", 4), ("C#5", 4), ("A4", 8)]),
        (["F#m"], [("C#5", 4), ("F#5", 4), ("A5", 4), ("F#5", 4)]),
        (["Bm"], [("B5", 8), ("A5", 4), ("F#5", 4)]),
        (["G"], [("G5", 4), ("F#5", 2), ("E5", 2), ("D5", 4), ("B4", 4)]),
        (["A"], [("C#5", 4), ("E5", 4), ("A5", 8)]),
        (["Em"], [("G5", 4), ("F#5", 2), ("E5", 2), ("B4", 4), ("E5", 4)]),
        (["A"], [("E5", 4), ("F#5", 4), ("G5", 4), ("C#5", 4)]),
    ]
    resolve = (["D"], [("D6", 8), ("A5", 4), ("F#5", 4)])
    # O último compasso fica no lá, que puxa de volta para o ré do começo.
    back_to_start = (["A"], [("A5", 8), ("G5", 4), ("E5", 4)])
    bars = section_a + [resolve] + section_b + section_a + [back_to_start]
    # Três batidas de ré e uma subida que cai no lá do começo da melodia.
    intro = [IntroBar(
        stabs=[(0, 3, ["D2", "D4", "A4"]), (4, 3, ["D2", "D4", "A4"]), (8, 3, ["D2", "D4", "A4"])],
        melody=[("D5", 3), ("R", 1), ("D5", 3), ("R", 1), ("D5", 3), ("R", 1),
                ("F#4", 1), ("G4", 1), ("A4", 1), ("C#5", 1)],
        drums="............rrrr",
    )]
    return Song("battle_wild", 150, bars, loop=True, melody_duty=0.5, drums="wild", intro=intro)


def tamer_battle() -> Song:
    """Contra Domador: mais rápida e tensa, em lá menor, 168 batidas por minuto."""
    section_a = [
        (["Am"], [("A4", 2), ("A4", 2), ("C5", 2), ("E5", 2), ("A5", 4), ("G5", 2), ("E5", 2)]),
        (["Am"], [("F5", 2), ("E5", 2), ("D5", 2), ("C5", 2), ("E5", 8)]),
        (["F"], [("F5", 2), ("F5", 2), ("A5", 2), ("C6", 2), ("A5", 4), ("F5", 4)]),
        (["G"], [("G5", 2), ("G5", 2), ("B5", 2), ("D6", 2), ("B5", 4), ("G5", 4)]),
        (["Am"], [("A5", 2), ("E5", 2), ("A5", 2), ("C6", 2), ("B5", 4), ("A5", 4)]),
        (["Am"], [("G5", 2), ("A5", 2), ("B5", 2), ("C6", 2), ("E6", 8)]),
        (["F"], [("D6", 4), ("C6", 2), ("A5", 2), ("F5", 4), ("A5", 4)]),
        # O mi maior, com o sol sustenido, puxa de volta para o lá menor.
        (["E"], [("G#5", 4), ("B5", 4), ("E6", 6), ("D6", 2)]),
    ]
    section_b = [
        (["Dm"], [("D5", 4), ("F5", 4), ("A5", 6), ("G5", 2)]),
        (["Am"], [("E5", 4), ("C5", 4), ("A4", 8)]),
        (["Dm"], [("D5", 2), ("E5", 2), ("F5", 2), ("A5", 2), ("D6", 6), ("C6", 2)]),
        (["E"], [("B5", 4), ("G#5", 4), ("E5", 8)]),
        (["F"], [("C6", 4), ("A5", 2), ("F5", 2), ("C6", 4), ("D6", 4)]),
        (["G"], [("B5", 4), ("G5", 2), ("D5", 2), ("B5", 4), ("D6", 4)]),
        (["E"], [("E6", 4), ("D6", 2), ("B5", 2), ("G#5", 4), ("B5", 4)]),
        (["E"], [("E5", 2), ("G#5", 2), ("B5", 2), ("D6", 2), ("E6", 8)]),
    ]
    bars = section_a + section_b + section_a
    # Três batidas de lá, fora do tempo, e uma descida cromática até o lá do começo.
    intro = [IntroBar(
        stabs=[(0, 2, ["A1", "A4", "E5"]), (3, 2, ["A1", "A4", "E5"]), (6, 2, ["A1", "A4", "E5"])],
        melody=[("A5", 2), ("R", 1), ("A5", 2), ("R", 1), ("A5", 2),
                ("E5", 1), ("D#5", 1), ("D5", 1), ("C#5", 1), ("C5", 1), ("B4", 1), ("A#4", 1), ("G#4", 1)],
        drums="............rrrr",
    )]
    return Song("battle_tamer", 168, bars, loop=True, melody_duty=0.25, drums="tamer", intro=intro)


def arena_battle() -> Song:
    """Arena: épica, em mi menor, 160 batidas por minuto, com a subida a sol maior no meio."""
    section_a = [
        (["Em"], notes("E5:2 E5:2 B5:4 A5:2 G5:2 F#5:4")),
        (["C"], notes("G5:4 E5:2 C5:2 E5:4 G5:4")),
        (["D"], notes("F#5:2 F#5:2 A5:4 D6:4 C6:2 A5:2")),
        (["B"], notes("B5:8 D#5:4 F#5:4")),
        (["Em"], notes("E5:2 G5:2 B5:4 E6:4 D6:2 B5:2")),
        (["C"], notes("C6:4 B5:2 A5:2 G5:4 E5:4")),
        (["Am", "B"], notes("A5:4 C6:4 B5:4 D#6:4")),
        (["Em"], notes("E6:8 B5:4 G5:4")),
    ]
    section_b = [
        (["G"], notes("D5:4 G5:4 B5:6 A5:2")),
        (["D"], notes("A5:4 F#5:4 D5:8")),
        (["C"], notes("E5:2 G5:2 C6:4 E6:4 D6:2 C6:2")),
        (["G"], notes("D6:8 B5:4 G5:4")),
        (["Am"], notes("C6:4 A5:2 E5:2 A5:4 C6:4")),
        (["Em"], notes("B5:4 G5:2 E5:2 G5:4 B5:4")),
        (["C", "D"], notes("C6:4 E6:4 D6:4 F#6:4")),
        # O si maior puxa de volta para o mi menor do começo.
        (["B"], notes("F#6:4 D#6:4 B5:4 F#5:4")),
    ]
    bars = section_a + section_b + section_a
    # Quatro batidas de mi e dó, e o si que desce até o ré sustenido antes do mi.
    stab_em = ["E2", "E4", "B4"]
    intro = [
        IntroBar(
            stabs=[(0, 3, stab_em), (4, 3, stab_em), (8, 3, stab_em), (12, 3, ["C2", "C4", "G4"])],
            melody=notes("E5:3 R:1 E5:3 R:1 E5:3 R:1 G5:3 R:1"),
            drums="................",
        ),
        IntroBar(
            stabs=[(0, 6, ["B1", "B3", "F#4"]), (8, 6, ["B1", "D#4", "F#4"])],
            melody=notes("F#5:6 R:2 B5:1 A5:1 G5:1 F#5:1 G5:1 F#5:1 E5:1 D#5:1"),
            drums="........rrrrrrrr",
        ),
    ]
    return Song("battle_arena", 160, bars, loop=True, melody_duty=0.5, drums="arena", intro=intro)


def explore() -> Song:
    """O mapa de Explorar zona: calma e de aventura, em sol maior, 120 batidas por minuto."""
    section_a = [
        (["G"], [("B4", 4), ("D5", 4), ("G5", 6), ("F#5", 2)]),
        (["D"], [("A5", 4), ("F#5", 4), ("D5", 8)]),
        (["Em"], [("E5", 4), ("G5", 4), ("B5", 4), ("A5", 4)]),
        (["C"], [("G5", 8), ("E5", 4), ("C5", 4)]),
        (["G"], [("B4", 4), ("D5", 4), ("G5", 4), ("B5", 4)]),
        (["D"], [("A5", 6), ("G5", 2), ("F#5", 4), ("D5", 4)]),
        (["C"], [("E5", 4), ("G5", 4), ("C6", 4), ("B5", 4)]),
    ]
    rest = (["D"], [("A5", 12), ("R", 4)])
    section_b = [
        (["Em"], [("G5", 4), ("F#5", 4), ("E5", 4), ("B4", 4)]),
        (["C"], [("C5", 4), ("E5", 4), ("G5", 8)]),
        (["G"], [("D5", 4), ("G5", 4), ("B5", 6), ("A5", 2)]),
        (["D"], [("F#5", 8), ("A5", 4), ("D6", 4)]),
        (["Em"], [("E6", 6), ("D6", 2), ("B5", 4), ("G5", 4)]),
        (["C"], [("C6", 6), ("B5", 2), ("G5", 4), ("E5", 4)]),
        (["Am"], [("A5", 4), ("C6", 4), ("E6", 4), ("D6", 4)]),
        (["D"], [("D6", 8), ("C6", 4), ("A5", 4)]),
    ]
    # O último compasso desce pelo ré até o si do começo.
    back_to_start = (["D"], [("A5", 8), ("F#5", 4), ("D5", 4)])
    bars = section_a + [rest] + section_b + section_a + [back_to_start]
    return Song(
        "explore", 120, bars, loop=True, melody_duty=0.25, drums="explore",
        volumes={"melody": 0.26, "kick": 0.35, "snare": 0.14, "hat": 0.05},
    )


def victory() -> Song:
    """O toque de vitória: uma fanfarra curta em dó maior."""
    bars = [
        (["C"], [("G4", 2), ("C5", 2), ("E5", 2), ("G5", 2), ("C6", 6), ("G5", 2)]),
        (["F", "G", "C", "C"], [("A5", 2), ("C6", 2), ("B5", 2), ("D6", 2), ("C6", 8)]),
    ]
    return Song("victory", 132, bars, loop=False, melody_duty=0.5, drums="none", tail=0.6)


# --- Músicas das áreas (area-music/04) ------------------------------------------

def town_1() -> Song:
    """Cidade 1: um passeio alegre em fá maior, 112 batidas por minuto."""
    section_a = [
        (["F"], [("C5", 2), ("F5", 2), ("A5", 4), ("G5", 2), ("F5", 2), ("G5", 4)]),
        (["C"], [("E5", 4), ("G5", 4), ("C6", 6), ("A#5", 2)]),
        (["Dm"], [("A5", 4), ("F5", 2), ("D5", 2), ("F5", 4), ("A5", 4)]),
        (["Bb"], [("A#5", 6), ("A5", 2), ("G5", 4), ("F5", 4)]),
        (["F"], [("C5", 2), ("F5", 2), ("A5", 4), ("C6", 4), ("A5", 4)]),
        (["Gm"], [("A#5", 4), ("G5", 4), ("D5", 4), ("G5", 4)]),
        (["C"], [("E5", 4), ("F5", 2), ("G5", 2), ("A5", 4), ("A#5", 4)]),
    ]
    rest = (["F"], [("A5", 8), ("R", 8)])
    lead_in = (["C"], [("G5", 8), ("A5", 4), ("A#5", 4)])
    section_b = [
        (["Bb"], [("D6", 4), ("C6", 2), ("A#5", 2), ("A5", 4), ("F5", 4)]),
        (["F"], [("C6", 4), ("A5", 4), ("F5", 8)]),
        (["Gm"], [("A#5", 4), ("D6", 4), ("G5", 4), ("A#5", 4)]),
        (["C"], [("C6", 8), ("E5", 4), ("G5", 4)]),
        (["Dm"], [("F5", 4), ("A5", 4), ("D6", 6), ("C6", 2)]),
        (["Am"], [("C6", 4), ("A5", 4), ("E5", 8)]),
        (["Bb"], [("D6", 4), ("A#5", 4), ("G5", 4), ("A#5", 4)]),
        (["C"], [("C6", 6), ("A#5", 2), ("A5", 4), ("G5", 4)]),
    ]
    ending = [
        (["Bb", "C"], [("A#5", 4), ("A5", 4), ("G5", 4), ("E5", 4)]),
        (["F"], [("F5", 12), ("R", 4)]),
    ]
    bars = section_a + [rest] + section_a + [lead_in] + section_b + section_a + [rest] + ending
    return Song(
        "town_1", 112, bars, loop=False, melody_duty=0.25, drums="town", tail=1.2,
        volumes={"melody": 0.27, "kick": 0.32, "snare": 0.12, "hat": 0.05},
    )


def town_2() -> Song:
    """Cidade 2: saltitante, em ré maior, 104 batidas por minuto."""
    section_a = [
        (["D"], [("F#5", 2), ("A5", 2), ("F#5", 2), ("D5", 2), ("E5", 4), ("F#5", 4)]),
        (["G"], [("G5", 2), ("B5", 2), ("G5", 2), ("D5", 2), ("B4", 8)]),
        (["A"], [("A4", 2), ("C#5", 2), ("E5", 2), ("A5", 2), ("G5", 4), ("E5", 4)]),
        (["D"], [("F#5", 6), ("E5", 2), ("D5", 8)]),
        (["Bm"], [("D5", 2), ("F#5", 2), ("B5", 4), ("A5", 2), ("F#5", 2), ("D5", 4)]),
        (["G"], [("B4", 4), ("D5", 4), ("G5", 4), ("B5", 4)]),
        (["Em", "A"], [("G5", 4), ("F#5", 2), ("E5", 2), ("C#5", 4), ("E5", 4)]),
        (["D"], [("D5", 8), ("R", 8)]),
    ]
    section_b = [
        (["G"], [("B5", 4), ("A5", 2), ("G5", 2), ("D5", 8)]),
        (["D"], [("A5", 4), ("F#5", 2), ("D5", 2), ("A4", 8)]),
        (["Em"], [("E5", 2), ("G5", 2), ("B5", 4), ("A5", 2), ("G5", 2), ("E5", 4)]),
        (["A"], [("C#5", 4), ("E5", 4), ("A5", 8)]),
        (["G"], [("B5", 2), ("A5", 2), ("G5", 2), ("B5", 2), ("D6", 8)]),
        (["D"], [("A5", 2), ("F#5", 2), ("D5", 2), ("F#5", 2), ("A5", 8)]),
        (["Em", "A"], [("G5", 4), ("B5", 4), ("A5", 4), ("C#6", 4)]),
        (["D"], [("D6", 8), ("R", 8)]),
    ]
    ending = [
        (["G", "A"], [("B5", 4), ("A5", 4), ("G5", 4), ("C#5", 4)]),
        (["D"], [("D5", 12), ("R", 4)]),
    ]
    bars = section_a + section_b + section_a + section_b + ending
    return Song(
        "town_2", 104, bars, loop=False, melody_duty=0.125, drums="town", tail=1.2,
        volumes={"melody": 0.30, "kick": 0.30, "snare": 0.11, "hat": 0.05},
    )


def calm_1() -> Song:
    """Campo 1: lenta e aberta, em dó maior, 76 batidas por minuto."""
    section_a = [
        (["C"], [("E5", 8), ("G5", 8)]),
        (["F"], [("A5", 12), ("G5", 4)]),
        (["Am"], [("E5", 8), ("C5", 8)]),
        (["G"], [("D5", 12), ("R", 4)]),
        (["C"], [("E5", 4), ("G5", 4), ("C6", 8)]),
        (["Em"], [("B5", 8), ("G5", 8)]),
        (["F"], [("A5", 8), ("C6", 4), ("A5", 4)]),
        (["G"], [("G5", 16)]),
    ]
    section_b = [
        (["Am"], [("C6", 8), ("B5", 4), ("A5", 4)]),
        (["F"], [("A5", 8), ("F5", 8)]),
        (["C"], [("G5", 8), ("E5", 4), ("G5", 4)]),
        (["G"], [("D5", 16)]),
        (["Am"], [("E5", 4), ("A5", 4), ("C6", 8)]),
        (["Em"], [("B5", 8), ("G5", 4), ("E5", 4)]),
        (["F"], [("F5", 8), ("A5", 8)]),
        (["G"], [("G5", 8), ("B5", 8)]),
    ]
    ending = [
        (["F"], [("A5", 8), ("G5", 8)]),
        (["C"], [("C6", 16)]),
    ]
    bars = section_a + section_b + section_a + ending
    return Song(
        "calm_1", 76, bars, loop=False, melody_duty=0.25, drums="calm", tail=1.6,
        arp_step=2, bass_step=4,
        volumes={"melody": 0.24, "harmony": 0.09, "kick": 0.22, "hat": 0.03},
    )


def calm_2() -> Song:
    """Campo 2: modal, em ré dórico, 84 batidas por minuto."""
    section_a = [
        (["Dm"], [("A4", 4), ("D5", 4), ("F5", 8)]),
        (["G"], [("G5", 8), ("B4", 4), ("D5", 4)]),
        (["Dm"], [("F5", 4), ("E5", 4), ("D5", 8)]),
        (["C"], [("E5", 8), ("G5", 8)]),
        (["Dm"], [("A5", 8), ("F5", 4), ("D5", 4)]),
        (["G"], [("B5", 8), ("G5", 8)]),
        (["Am"], [("C6", 8), ("A5", 4), ("E5", 4)]),
        (["Dm"], [("D5", 12), ("R", 4)]),
    ]
    section_b = [
        (["C"], [("G5", 4), ("E5", 4), ("C5", 8)]),
        (["G"], [("D5", 4), ("G5", 4), ("B5", 8)]),
        (["Dm"], [("A5", 6), ("G5", 2), ("F5", 8)]),
        (["Am"], [("E5", 8), ("C5", 8)]),
        (["C"], [("G5", 8), ("C6", 8)]),
        (["G"], [("B5", 6), ("A5", 2), ("G5", 8)]),
        (["Am"], [("A5", 4), ("C6", 4), ("E6", 8)]),
        (["Dm"], [("D6", 16)]),
    ]
    ending = [
        (["Am"], [("E5", 8), ("C5", 8)]),
        (["Dm"], [("D5", 16)]),
    ]
    bars = section_a + section_b + section_a + ending
    return Song(
        "calm_2", 84, bars, loop=False, melody_duty=0.125, drums="none", tail=1.6,
        arp_step=2, bass_step=4,
        volumes={"melody": 0.26, "harmony": 0.09},
    )


def danger_1() -> Song:
    """Perigo 1: tensa, em mi menor, 138 batidas por minuto."""
    section_a = [
        (["Em"], [("E5", 2), ("R", 2), ("E5", 2), ("G5", 2), ("B5", 4), ("A5", 2), ("G5", 2)]),
        (["Em"], [("F#5", 4), ("E5", 4), ("B4", 8)]),
        (["C"], [("C5", 2), ("R", 2), ("C5", 2), ("E5", 2), ("G5", 4), ("F#5", 2), ("E5", 2)]),
        (["B"], [("D#5", 4), ("F#5", 4), ("B5", 8)]),
        (["Em"], [("E5", 2), ("G5", 2), ("B5", 2), ("E6", 2), ("D6", 4), ("B5", 4)]),
        (["Am"], [("C6", 4), ("B5", 2), ("A5", 2), ("E5", 8)]),
        (["C", "D"], [("G5", 4), ("F#5", 2), ("E5", 2), ("F#5", 4), ("A5", 4)]),
        (["B"], [("B5", 8), ("R", 8)]),
    ]
    section_b = [
        (["Am"], [("A4", 4), ("C5", 4), ("E5", 4), ("A5", 4)]),
        (["Em"], [("G5", 4), ("E5", 4), ("B4", 8)]),
        (["Am"], [("C5", 4), ("E5", 4), ("A5", 4), ("C6", 4)]),
        (["B"], [("B5", 8), ("F#5", 4), ("D#5", 4)]),
        (["C"], [("E5", 4), ("G5", 4), ("C6", 6), ("B5", 2)]),
        (["D"], [("A5", 4), ("F#5", 4), ("D5", 8)]),
        (["Am", "B"], [("C6", 4), ("A5", 4), ("B5", 4), ("D#6", 4)]),
        (["B"], [("B5", 8), ("R", 8)]),
    ]
    ending = [
        (["Am", "B"], [("C6", 4), ("B5", 4), ("A5", 4), ("D#5", 4)]),
        (["Em"], [("E5", 12), ("R", 4)]),
    ]
    bars = section_a + section_b + section_a + section_b + section_a + ending
    return Song(
        "danger_1", 138, bars, loop=False, melody_duty=0.25, drums="danger", tail=1.0,
        volumes={"melody": 0.27, "kick": 0.45, "snare": 0.17, "hat": 0.06},
    )


def danger_2() -> Song:
    """Perigo 2: sombria, em sol menor, 128 batidas por minuto."""
    section_a = [
        (["Gm"], [("G4", 2), ("A#4", 2), ("D5", 2), ("G5", 2), ("F5", 2), ("D5", 2), ("A#4", 4)]),
        (["Eb"], [("D#5", 4), ("G5", 4), ("A#5", 4), ("G5", 4)]),
        (["F"], [("F5", 2), ("A5", 2), ("C6", 4), ("A5", 4), ("F5", 4)]),
        (["D"], [("F#5", 4), ("A5", 4), ("D6", 8)]),
        (["Gm"], [("G5", 2), ("A#5", 2), ("G5", 2), ("D5", 2), ("G5", 4), ("A#5", 4)]),
        (["Cm"], [("C6", 4), ("D#5", 4), ("G5", 4), ("C6", 4)]),
        (["Eb", "D"], [("A#5", 4), ("G5", 2), ("D#5", 2), ("F#5", 4), ("A5", 4)]),
        (["Gm"], [("G5", 8), ("R", 8)]),
    ]
    section_b = [
        (["Cm"], [("D#5", 4), ("G5", 4), ("C6", 8)]),
        (["Gm"], [("A#5", 4), ("G5", 4), ("D5", 8)]),
        (["Eb"], [("G5", 4), ("A#5", 4), ("D#6", 8)]),
        (["F"], [("D6", 4), ("C6", 4), ("A5", 8)]),
        (["Cm"], [("C6", 2), ("D#6", 2), ("C6", 2), ("G5", 2), ("D#5", 4), ("G5", 4)]),
        (["D"], [("F#5", 2), ("A5", 2), ("D6", 4), ("C6", 4), ("A5", 4)]),
        (["Eb", "D"], [("A#5", 4), ("G5", 4), ("A5", 4), ("F#5", 4)]),
        (["D"], [("D5", 8), ("R", 8)]),
    ]
    ending = [
        (["Cm", "D"], [("D#5", 4), ("D5", 4), ("C5", 4), ("F#4", 4)]),
        (["Gm"], [("G4", 12), ("R", 4)]),
    ]
    bars = section_a + section_b + section_a + section_b + ending
    return Song(
        "danger_2", 128, bars, loop=False, melody_duty=0.5, drums="danger2", tail=1.0,
        bass_octave=1,
        volumes={"melody": 0.22, "kick": 0.48, "snare": 0.16, "hat": 0.06},
    )


# --- Mais músicas das áreas (area-music/05) -------------------------------------

def breeze() -> Song:
    """Brisa: bem calma, em sol maior, 66 batidas por minuto, com a melodia na triangular."""
    a = [
        (["G"], notes("D5:8 B4:8")),
        (["Em"], notes("E5:8 G5:8")),
        (["C"], notes("G5:12 E5:4")),
        (["D"], notes("F#5:8 A5:8")),
        (["G"], notes("B5:8 A5:4 G5:4")),
        (["Em"], notes("E5:16")),
        (["C"], notes("C5:8 E5:8")),
        (["D"], notes("D5:16")),
    ]
    b = [
        (["C"], notes("E5:8 G5:8")),
        (["G"], notes("D5:8 B4:8")),
        (["Am"], notes("C5:8 E5:8")),
        (["D"], notes("F#5:12 R:4")),
        (["C"], notes("G5:8 E5:4 C5:4")),
        (["G"], notes("B4:8 D5:8")),
        (["Am"], notes("A4:8 C5:4 E5:4")),
        (["D"], notes("D5:16")),
    ]
    ending = [(["C"], notes("E5:8 D5:8")), (["G"], notes("G4:16"))]
    return Song(
        "breeze", 66, a + b + a[:4] + ending, loop=False, drums="none", tail=3.0, peak=0.5,
        melody_wave="triangle", arp_style="pad", bass_style="drone", echo=(0.45, 0.3),
        volumes={"melody": 0.55, "harmony": 0.05, "bass": 0.26},
    )


def still_lake() -> Song:
    """Lago: bem calma, em fá maior, 60 batidas por minuto, notas soltas e eco."""
    a = [
        (["F"], notes("A5:8 C6:8")),
        (["Dm"], notes("A5:12 R:4")),
        (["Bb"], notes("F5:8 G5:8")),
        (["C"], notes("E5:16")),
        (["F"], notes("C5:8 F5:8")),
        (["Am"], notes("E5:8 C5:8")),
        (["Bb"], notes("D5:8 F5:8")),
        (["C"], notes("G5:16")),
    ]
    b = [
        (["Dm"], notes("D6:8 C6:8")),
        (["Bb"], notes("A5:16")),
        (["F"], notes("C6:8 A5:4 F5:4")),
        (["C"], notes("G5:16")),
        (["Dm"], notes("F5:8 A5:8")),
        (["Bb"], notes("G5:8 F5:8")),
    ]
    ending = [(["C"], notes("E5:8 G5:8")), (["F"], notes("F5:16"))]
    return Song(
        "still_lake", 60, a + b + ending, loop=False, melody_duty=0.125, drums="none", tail=4.0, peak=0.45,
        arp_step=4, bass_style="drone", echo=(0.6, 0.4),
        volumes={"melody": 0.18, "harmony": 0.07, "bass": 0.24},
    )


def market() -> Song:
    """Feira: com balanço, em dó maior, 120 batidas por minuto."""
    a = [
        (["C"], notes("E5:2 G5:2 C6:4 B5:2 A5:2 G5:4")),
        (["F"], notes("A5:2 C6:2 A5:2 F5:2 A5:8")),
        (["G"], notes("B5:2 D6:2 B5:2 G5:2 F5:4 D5:4")),
        (["C"], notes("E5:4 G5:4 C5:8")),
        (["Am"], notes("A5:2 B5:2 C6:2 E6:2 D6:4 C6:4")),
        (["F"], notes("C6:4 A5:4 F5:8")),
        (["D7"], notes("F#5:2 A5:2 C6:2 A5:2 F#5:4 D5:4")),
        (["G"], notes("G5:8 R:8")),
    ]
    b = [
        (["F"], notes("F5:4 A5:4 C6:4 A5:4")),
        (["C"], notes("G5:4 E5:4 C5:8")),
        (["F"], notes("A5:2 G5:2 F5:2 A5:2 C6:8")),
        (["G"], notes("B5:4 D6:4 G5:8")),
        (["Em"], notes("G5:4 B5:4 E6:4 D6:4")),
        (["Am"], notes("C6:4 A5:4 E5:8")),
        (["D7"], notes("D6:2 C6:2 A5:2 F#5:2 D5:8")),
        (["G7"], notes("G5:2 A5:2 B5:2 D6:2 F6:8")),
    ]
    ending = [(["F", "G"], notes("A5:4 F5:4 B5:4 D6:4")), (["C"], notes("C6:12 R:4"))]
    return Song(
        "market", 120, a + b + a + b + ending, loop=False, melody_duty=0.25, drums="shuffle", tail=1.2,
        swing=0.33, arp_style="updown", bass_style="fifth",
        volumes={"melody": 0.27, "kick": 0.34, "snare": 0.13, "hat": 0.06},
    )


def harbor() -> Song:
    """Porto: uma cantiga de marujo em 6/8, em ré menor."""
    a = [
        (["Dm"], notes("A4:2 D5:4 D5:2 E5:2 F5:2")),
        (["Dm"], notes("A5:6 F5:6")),
        (["C"], notes("G4:2 C5:4 C5:2 D5:2 E5:2")),
        (["C"], notes("G5:6 E5:6")),
        (["Dm"], notes("A4:2 D5:4 D5:2 E5:2 F5:2")),
        (["Bb"], notes("A5:4 G5:2 F5:4 D5:2")),
        (["A"], notes("E5:2 F5:2 E5:2 C#5:6")),
        (["Dm"], notes("D5:6 R:6")),
    ]
    b = [
        (["F"], notes("C5:2 F5:4 F5:2 G5:2 A5:2")),
        (["C"], notes("G5:4 E5:2 C5:6")),
        (["Dm"], notes("D5:2 F5:4 A5:2 G5:2 F5:2")),
        (["A"], notes("E5:6 A4:6")),
        (["Bb"], notes("D5:2 F5:4 A#5:2 A5:2 G5:2")),
        (["F"], notes("A5:4 F5:2 C5:6")),
        (["Gm", "A"], notes("D5:2 G5:2 A#5:2 A5:2 G5:2 E5:2")),
        (["Dm"], notes("D5:6 R:6")),
    ]
    ending = [(["Bb", "A"], notes("F5:2 E5:2 D5:2 C#5:6")), (["Dm"], notes("D5:12"))]
    return Song(
        "harbor", 140, a + b + a + b + a + b + ending, loop=False, melody_duty=0.5, drums="shanty", tail=1.2,
        meter=12, arp_step=2, bass_step=6, bass_style="root",
        volumes={"melody": 0.24, "kick": 0.36, "snare": 0.12},
    )


def forest() -> Song:
    """Bosque: misteriosa, em mi dórico, 92 batidas por minuto."""
    a = [
        (["Em"], notes("B4:4 E5:4 F#5:4 G5:4")),
        (["A"], notes("A5:8 F#5:4 E5:4")),
        (["Em"], notes("G5:4 F#5:2 E5:2 B4:8")),
        (["D"], notes("D5:4 F#5:4 A5:8")),
        (["Em"], notes("B5:4 A5:4 G5:4 E5:4")),
        (["A"], notes("C#6:8 A5:8")),
        (["C"], notes("G5:4 E5:4 C5:4 E5:4")),
        (["B"], notes("D#5:8 F#5:8")),
    ]
    b = [
        (["G"], notes("D5:4 G5:4 B5:8")),
        (["D"], notes("A5:4 F#5:4 D5:8")),
        (["Em"], notes("E5:4 G5:4 B5:4 E6:4")),
        (["Bm"], notes("D6:8 B5:8")),
        (["C"], notes("C6:4 B5:4 G5:4 E5:4")),
        (["A"], notes("C#6:4 A5:4 E5:8")),
        (["Em"], notes("G5:4 F#5:4 E5:4 D5:4")),
        (["B"], notes("D#5:16")),
    ]
    ending = [(["C", "B"], notes("E5:4 G5:4 F#5:4 D#5:4")), (["Em"], notes("E5:16"))]
    return Song(
        "forest", 92, a + b + a + ending, loop=False, melody_duty=0.125, drums="forest", tail=1.8,
        arp_style="updown", bass_style="root", echo=(0.25, 0.2),
        volumes={"melody": 0.32, "harmony": 0.09, "kick": 0.3, "hat": 0.05},
    )


def cave() -> Song:
    """Caverna: escura e lenta, em lá menor grave, com eco longo."""
    a = [
        (["Am"], notes("A4:8 C5:8")),
        (["Am"], notes("B4:8 E4:8")),
        (["F"], notes("F4:8 A4:4 C5:4")),
        (["E"], notes("G#4:16")),
        (["Am"], notes("E5:8 D5:4 C5:4")),
        (["Dm"], notes("D5:8 F5:8")),
        (["E"], notes("E5:8 B4:8")),
        (["Am"], notes("A4:16")),
    ]
    b = [
        (["Dm"], notes("F4:8 A4:8")),
        (["Am"], notes("C5:8 E5:8")),
        (["Bdim"], notes("D5:8 F5:4 D5:4")),
        (["E"], notes("G#4:8 B4:8")),
        (["F"], notes("A4:8 C5:8")),
        (["Dm"], notes("D5:12 C5:4")),
        (["E"], notes("B4:8 G#4:8")),
        (["E"], notes("E4:16")),
    ]
    ending = [(["Dm", "E"], notes("F4:8 G#4:8")), (["Am"], notes("A4:16"))]
    return Song(
        "cave", 72, a + b + a[:4] + ending, loop=False, melody_duty=0.5, drums="cave", tail=3.5,
        harmony_octave=3, bass_octave=1, arp_style="pad", bass_style="drone", echo=(0.5, 0.45),
        volumes={"melody": 0.24, "harmony": 0.05, "bass": 0.32, "kick": 0.4},
    )


def dunes() -> Song:
    """Dunas: em mi frígio maior, 100 batidas por minuto."""
    a = [
        (["E"], notes("E5:2 F5:2 G#5:4 F5:2 E5:2 F5:4")),
        (["E"], notes("G#5:2 A5:2 B5:4 A5:2 G#5:2 F5:4")),
        (["F"], notes("A5:4 G#5:2 F5:2 E5:8")),
        (["E"], notes("F5:2 E5:2 D5:2 C5:2 B4:8")),
        (["Am"], notes("C5:2 E5:2 A5:4 G#5:2 A5:2 B5:4")),
        (["Dm"], notes("D6:4 C6:2 B5:2 A5:8")),
        (["F"], notes("C6:2 B5:2 A5:2 G#5:2 A5:4 F5:4")),
        (["E"], notes("E5:8 R:8")),
    ]
    b = [
        (["Am"], notes("A5:4 B5:4 C6:8")),
        (["G"], notes("B5:4 A5:4 G5:8")),
        (["F"], notes("A5:2 G5:2 F5:2 E5:2 F5:8")),
        (["E"], notes("G#5:4 B5:4 E6:8")),
        (["Dm"], notes("F5:2 G#5:2 A5:2 B5:2 D6:8")),
        (["Am"], notes("C6:4 B5:2 A5:2 E5:8")),
        (["F"], notes("F5:4 E5:2 F5:2 G#5:4 A5:4")),
        (["E"], notes("E5:16")),
    ]
    ending = [(["F", "E"], notes("F5:4 E5:4 D5:4 G#4:4")), (["E"], notes("E5:12 R:4"))]
    return Song(
        "dunes", 100, a + b + a + b[:4] + ending, loop=False, melody_duty=0.25, drums="desert", tail=1.2,
        arp_style="updown", bass_style="fifth",
        volumes={"melody": 0.27, "kick": 0.36, "snare": 0.12, "hat": 0.05},
    )


def snowfall() -> Song:
    """Neve: uma caixinha de música aguda, em fá lídio, 88 batidas por minuto."""
    a = [
        (["F"], notes("C6:4 F6:4 E6:4 C6:4")),
        (["G"], notes("D6:4 B5:4 G5:8")),
        (["F"], notes("A5:4 C6:4 F6:8")),
        (["C"], notes("E6:4 D6:4 C6:8")),
        (["Dm"], notes("F6:4 E6:4 D6:4 A5:4")),
        (["G"], notes("B5:4 D6:4 G6:8")),
        (["Bb"], notes("F6:4 D6:4 A#5:4 D6:4")),
        (["C"], notes("C6:16")),
    ]
    b = [
        (["Am"], notes("E6:4 C6:4 A5:8")),
        (["G"], notes("D6:4 B5:4 G5:8")),
        (["F"], notes("C6:4 A5:4 F5:8")),
        (["C"], notes("G5:4 C6:4 E6:8")),
        (["Dm"], notes("D6:4 F6:4 A6:8")),
        (["G"], notes("G6:4 E6:4 D6:8")),
        (["Bb"], notes("D6:4 C6:4 A#5:8")),
        (["C"], notes("C6:8 E6:8")),
    ]
    ending = [(["Bb", "C"], notes("D6:4 C6:4 A#5:4 G5:4")), (["F"], notes("F5:16"))]
    return Song(
        "snowfall", 88, a + b + a + ending, loop=False, melody_duty=0.125, drums="snow", tail=2.0,
        harmony_octave=5, arp_step=2, bass_step=8, bass_style="root", echo=(0.3, 0.25),
        volumes={"melody": 0.22, "harmony": 0.07, "bass": 0.28, "hat": 0.04},
    )


def festival() -> Song:
    """Festa: uma polca rápida, em sol maior, 152 batidas por minuto."""
    a = [
        (["G"], notes("D5:2 G5:2 B5:2 G5:2 D6:4 B5:4")),
        (["D"], notes("C6:2 B5:2 A5:2 F#5:2 A5:8")),
        (["D"], notes("F#5:2 A5:2 D6:2 A5:2 C6:4 A5:4")),
        (["G"], notes("B5:2 A5:2 G5:2 D5:2 G5:8")),
        (["C"], notes("E5:2 G5:2 C6:2 G5:2 E6:4 C6:4")),
        (["G"], notes("D6:2 B5:2 G5:2 B5:2 D6:8")),
        (["D"], notes("A5:2 B5:2 C6:2 A5:2 F#5:4 D5:4")),
        (["G"], notes("G5:4 B5:4 G5:8")),
    ]
    b = [
        (["C"], notes("E6:4 E6:2 D6:2 C6:4 G5:4")),
        (["G"], notes("D6:4 D6:2 C6:2 B5:4 G5:4")),
        (["D"], notes("C6:4 C6:2 B5:2 A5:4 F#5:4")),
        (["G"], notes("B5:2 C6:2 D6:2 B5:2 G5:8")),
        (["C"], notes("G5:2 C6:2 E6:2 C6:2 G6:8")),
        (["G"], notes("D6:2 B5:2 G5:2 D6:2 B5:8")),
        (["D"], notes("A5:2 D6:2 F#6:2 D6:2 A5:4 C6:4")),
        (["G"], notes("B5:4 D6:4 G6:8")),
    ]
    ending = [(["D", "G"], notes("A5:4 F#5:4 G5:4 D5:4")), (["G"], notes("G5:4 R:12"))]
    return Song(
        "festival", 152, a + b + a + b + a + ending, loop=False, melody_duty=0.5, drums="polka", tail=0.8,
        arp_step=2, bass_step=4, bass_style="fifth",
        volumes={"melody": 0.24, "kick": 0.38, "snare": 0.14},
    )


def night_waltz() -> Song:
    """Valsa da noite: em 3/4, em si menor, 96 batidas por minuto."""
    a = [
        (["Bm"], notes("F#5:8 D5:4")),
        (["Bm"], notes("B5:8 A5:4")),
        (["Em"], notes("G5:8 E5:4")),
        (["F#"], notes("F#5:12")),
        (["Bm"], notes("D5:4 F#5:4 B5:4")),
        (["G"], notes("D6:8 B5:4")),
        (["Em"], notes("B5:4 G5:4 E5:4")),
        (["F#"], notes("F#5:12")),
    ]
    b = [
        (["G"], notes("B5:8 D6:4")),
        (["D"], notes("A5:8 F#5:4")),
        (["Em"], notes("G5:4 B5:4 E6:4")),
        (["Bm"], notes("D6:8 B5:4")),
        (["G"], notes("B5:4 D6:4 G6:4")),
        (["D"], notes("F#6:8 D6:4")),
        (["Em"], notes("E6:4 D6:4 C#6:4")),
        (["F#"], notes("A#5:12")),
    ]
    ending = [(["Em"], notes("G5:4 F#5:4 E5:4")), (["F#"], notes("C#5:12")), (["Bm"], notes("B4:12"))]
    return Song(
        "night_waltz", 96, a + b + a + b + ending, loop=False, melody_duty=0.25, drums="waltz", tail=1.6,
        meter=12, arp_style="waltz", bass_step=12, bass_style="root",
        volumes={"melody": 0.28, "harmony": 0.08, "kick": 0.26, "hat": 0.04},
    )


def ruins() -> Song:
    """Ruínas: antiga, em ré menor, sobre um bordão grave."""
    a = [
        (["Dm"], notes("D5:4 E5:4 F5:8")),
        (["C"], notes("E5:4 D5:4 C5:8")),
        (["Bb"], notes("D5:8 F5:4 A#5:4")),
        (["A"], notes("A5:12 R:4")),
        (["Dm"], notes("F5:4 A5:4 D6:8")),
        (["C"], notes("C6:4 A#5:4 G5:8")),
        (["Gm"], notes("A#5:4 A5:4 G5:4 F5:4")),
        (["A"], notes("E5:16")),
    ]
    b = [
        (["Bb"], notes("F5:8 A#5:8")),
        (["F"], notes("A5:8 C6:8")),
        (["Gm"], notes("G5:4 A#5:4 D6:8")),
        (["Dm"], notes("A5:8 F5:8")),
        (["Bb"], notes("A#5:4 C6:4 D6:8")),
        (["C"], notes("E6:8 C6:8")),
        (["Gm"], notes("D6:4 A#5:4 G5:4 A#5:4")),
        (["A"], notes("A5:16")),
    ]
    ending = [(["Gm", "A"], notes("A#5:4 A5:4 G5:4 E5:4")), (["Dm"], notes("D5:16"))]
    return Song(
        "ruins", 80, a + b + a[:6] + ending, loop=False, melody_duty=0.25, drums="ruins", tail=2.5,
        bass_octave=1, arp_style="pad", bass_style="drone", echo=(0.35, 0.3),
        volumes={"melody": 0.28, "harmony": 0.05, "bass": 0.3, "kick": 0.34, "snare": 0.1},
    )


def road() -> Song:
    """Estrada: uma marcha de aventura, em si bemol maior, 116 batidas por minuto."""
    a = [
        (["Bb"], notes("F5:4 A#5:4 D6:6 C6:2")),
        (["F"], notes("C6:4 A5:4 F5:8")),
        (["Gm"], notes("G5:2 A5:2 A#5:4 D6:4 A#5:4")),
        (["Eb"], notes("D#6:8 D6:4 C6:4")),
        (["Bb"], notes("D6:4 F6:4 D6:4 A#5:4")),
        (["Cm"], notes("C6:4 D#6:4 G6:8")),
        (["F"], notes("F6:4 D#6:4 D6:4 C6:4")),
        (["Bb"], notes("A#5:8 R:8")),
    ]
    b = [
        (["Eb"], notes("G5:4 A#5:4 D#6:8")),
        (["Bb"], notes("F5:4 A#5:4 D6:8")),
        (["Cm"], notes("D#6:4 D6:4 C6:4 G5:4")),
        (["F"], notes("A5:4 C6:4 F6:8")),
        (["Gm"], notes("D6:4 A#5:4 G5:8")),
        (["Dm"], notes("F5:4 A5:4 D6:8")),
        (["Eb", "F"], notes("D#6:4 C6:4 C6:4 A5:4")),
        (["Bb"], notes("A#5:16")),
    ]
    ending = [(["Eb", "F"], notes("D#6:4 D6:4 C6:4 A5:4")), (["Bb"], notes("A#5:12 R:4"))]
    return Song(
        "road", 116, a + b + a + b + ending, loop=False, melody_duty=0.5, drums="march", tail=1.2,
        volumes={"melody": 0.22, "kick": 0.4, "snare": 0.16, "hat": 0.05},
    )


def volcano() -> Song:
    """Vulcão: tensa e rápida, em dó menor, 152 batidas por minuto."""
    a = [
        (["Cm"], notes("C5:2 D#5:2 G5:2 D#5:2 C6:4 G5:4")),
        (["Cm"], notes("A#5:2 G5:2 D#5:2 G5:2 C5:8")),
        (["Ab"], notes("C5:2 D#5:2 G#5:2 D#5:2 C6:4 G#5:4")),
        (["G"], notes("B5:2 G5:2 D5:2 G5:2 B4:8")),
        (["Cm"], notes("G5:2 C6:2 D#6:2 C6:2 G6:4 D#6:4")),
        (["Fm"], notes("F6:4 D#6:2 D6:2 C6:4 G#5:4")),
        (["Ab", "G"], notes("D#6:2 C6:2 G#5:2 C6:2 B5:4 D6:4")),
        (["Cm"], notes("C6:8 R:8")),
    ]
    b = [
        (["Fm"], notes("G#5:4 C6:4 F6:8")),
        (["Cm"], notes("D#6:4 C6:4 G5:8")),
        (["Bb"], notes("D6:4 A#5:4 F5:8")),
        (["Eb"], notes("D#5:4 G5:4 A#5:8")),
        (["Ab"], notes("C6:2 D#6:2 C6:2 G#5:2 C6:8")),
        (["G"], notes("B5:2 D6:2 B5:2 G5:2 D6:8")),
        (["Ab", "G"], notes("G#5:4 G5:4 F5:4 D5:4")),
        (["G"], notes("B4:8 R:8")),
    ]
    ending = [(["Ab", "G"], notes("D#6:4 D6:4 C6:4 B5:4")), (["Cm"], notes("C6:12 R:4"))]
    return Song(
        "volcano", 152, a + b + a + b + a + ending, loop=False, melody_duty=0.25, drums="volcano", tail=1.0,
        arp_style="updown", bass_style="root", bass_octave=1,
        volumes={"melody": 0.25, "bass": 0.4, "kick": 0.5, "snare": 0.18, "hat": 0.06},
    )


def swamp() -> Song:
    """Pântano: sinistra e cromática, em mi menor, 96 batidas por minuto."""
    a = [
        (["Em"], notes("E5:2 R:2 D#5:2 E5:2 G5:4 F#5:2 F5:2")),
        (["Em"], notes("E5:4 B4:4 C5:2 B4:2 A#4:4")),
        (["F"], notes("F5:2 R:2 E5:2 F5:2 A5:4 G#5:2 G5:2")),
        (["B7"], notes("F#5:4 D#5:4 B4:8")),
        (["Am"], notes("A4:2 C5:2 E5:2 D#5:2 E5:4 C5:4")),
        (["Em"], notes("B4:2 E5:2 G5:2 F#5:2 G5:4 E5:4")),
        (["F"], notes("A5:2 G#5:2 G5:2 F#5:2 F5:4 D#5:4")),
        (["B7"], notes("B4:8 R:8")),
    ]
    b = [
        (["C"], notes("G5:4 E5:4 C5:4 D#5:4")),
        (["B7"], notes("F#5:4 A5:4 D#6:8")),
        (["Am"], notes("C6:2 B5:2 A#5:2 A5:2 E5:8")),
        (["Em"], notes("G5:2 F#5:2 F5:2 E5:2 B4:8")),
        (["C"], notes("E5:4 G5:4 C6:4 B5:4")),
        (["F"], notes("A5:4 C6:4 F5:8")),
        (["Bdim"], notes("D5:4 F5:4 G#5:4 B5:4")),
        (["B7"], notes("A5:4 F#5:4 D#5:8")),
    ]
    ending = [(["F", "B7"], notes("F5:4 E5:4 D#5:4 F#5:4")), (["Em"], notes("E5:12 R:4"))]
    return Song(
        "swamp", 96, a + b + a + ending, loop=False, melody_duty=0.125, drums="swamp", tail=1.6,
        harmony_octave=3, bass_octave=1, arp_style="updown", bass_style="fifth", echo=(0.18, 0.25),
        volumes={"melody": 0.3, "harmony": 0.09, "kick": 0.34, "snare": 0.1, "hat": 0.05},
    )


def tropical() -> Song:
    """Ilha tropical: sincopada, em fá maior, 108 batidas por minuto."""
    a = [
        (["F"], notes("A5:3 C6:3 A5:2 F5:3 G5:3 A5:2")),
        (["C"], notes("G5:3 E5:3 C5:2 E5:8")),
        (["F"], notes("F5:3 A5:3 C6:2 D6:3 C6:3 A5:2")),
        (["C7"], notes("A#5:3 G5:3 E5:2 C5:8")),
        (["Bb"], notes("D6:3 C6:3 A#5:2 A5:3 G5:3 F5:2")),
        (["F"], notes("A5:3 F5:3 C5:2 F5:8")),
        (["Gm", "C7"], notes("G5:3 A#5:3 D6:2 C6:3 A#5:3 G5:2")),
        (["F"], notes("F5:8 R:8")),
    ]
    b = [
        (["Bb"], notes("F5:2 A#5:2 D6:4 C6:2 A#5:2 A5:4")),
        (["F"], notes("C6:3 A5:3 F5:2 A5:8")),
        (["Gm"], notes("A#5:2 D6:2 G6:4 F6:2 D6:2 A#5:4")),
        (["C7"], notes("C6:3 G5:3 E5:2 G5:8")),
        (["Dm"], notes("D6:3 A5:3 F5:2 A5:3 D6:3 F6:2")),
        (["Bb"], notes("D6:8 A#5:8")),
        (["C7"], notes("E6:3 C6:3 A#5:2 G5:8")),
        (["F"], notes("F5:8 R:8")),
    ]
    ending = [(["Bb", "C7"], notes("D6:3 C6:3 A#5:2 G5:3 E5:3 C5:2")), (["F"], notes("F5:12 R:4"))]
    return Song(
        "tropical", 108, a + b + a + b[:6] + ending, loop=False, melody_duty=0.25, drums="calypso", tail=1.2,
        arp_style="updown", bass_style="fifth",
        volumes={"melody": 0.27, "kick": 0.32, "snare": 0.12, "hat": 0.06},
    )


# --- Mais 20 músicas das áreas (area-music/06) ----------------------------------

def dawn() -> Song:
    """Amanhecer: calma, em mi maior, 72 batidas por minuto, a triangular sobre o Alberti."""
    a = [
        (["E"], notes("B4:4 E5:4 G#5:8")),
        (["B"], notes("F#5:8 D#5:8")),
        (["C#m"], notes("E5:4 G#5:4 C#6:8")),
        (["A"], notes("B5:12 A5:4")),
        (["E"], notes("G#5:8 B5:8")),
        (["G#m"], notes("B5:4 D#6:4 B5:8")),
        (["A"], notes("C#6:8 B5:4 A5:4")),
        (["B"], notes("F#5:16")),
    ]
    b = [
        (["A"], notes("E5:8 A5:8")),
        (["E"], notes("G#5:8 E5:8")),
        (["C#m"], notes("C#6:8 B5:4 G#5:4")),
        (["B"], notes("F#5:12 R:4")),
        (["A"], notes("A5:4 C#6:4 E6:8")),
        (["B"], notes("D#6:8 B5:8")),
    ]
    ending = [(["A", "B"], notes("C#6:8 D#6:8")), (["E"], notes("E6:16"))]
    return Song(
        "dawn", 72, a + b + a + ending, loop=False, drums="none", tail=3.0, peak=0.55,
        melody_wave="triangle", arp_style="alberti", arp_step=2, bass_style="drone", echo=(0.4, 0.25),
        volumes={"melody": 0.52, "harmony": 0.06, "bass": 0.26},
    )


def rain() -> Song:
    """Chuva: em lá menor, 88 batidas por minuto, o arpejo agudo como gotas."""
    a = [
        (["Am"], notes("E5:6 D5:2 C5:4 B4:4")),
        (["F"], notes("A4:8 C5:8")),
        (["C"], notes("G4:4 C5:4 E5:4 G5:4")),
        (["G"], notes("F5:6 E5:2 D5:8")),
        (["Am"], notes("C5:4 E5:4 A5:6 G5:2")),
        (["Em"], notes("G5:4 E5:4 B4:8")),
        (["F"], notes("C5:4 F5:4 A5:4 G5:4")),
        (["E"], notes("G#5:12 R:4")),
    ]
    b = [
        (["Dm"], notes("F5:4 A5:4 D6:8")),
        (["Am"], notes("C6:6 B5:2 A5:8")),
        (["G"], notes("B5:4 G5:4 D5:8")),
        (["C"], notes("E5:4 G5:4 C6:8")),
        (["F"], notes("A5:6 G5:2 F5:4 E5:4")),
        (["Dm"], notes("D5:4 F5:4 A5:8")),
        (["E"], notes("B5:4 G#5:4 E5:8")),
        (["E"], notes("E5:16")),
    ]
    ending = [(["F", "E"], notes("A5:4 G#5:4 F5:4 E5:4")), (["Am"], notes("A4:16"))]
    return Song(
        "rain", 88, a + b + a + ending, loop=False, melody_duty=0.25, drums="rain", tail=2.5,
        harmony_octave=5, arp_style="updown", bass_style="root", bass_step=4, echo=(0.34, 0.35),
        volumes={"melody": 0.26, "harmony": 0.06, "bass": 0.3, "hat": 0.05},
    )


def meadow() -> Song:
    """Campina: uma giga em 6/8, em ré maior."""
    a = [
        (["D"], notes("F#5:2 A5:2 F#5:2 D5:4 F#5:2")),
        (["G"], notes("G5:2 B5:2 G5:2 D5:6")),
        (["D"], notes("A5:4 F#5:2 A5:4 D6:2")),
        (["A"], notes("C#6:4 B5:2 A5:6")),
        (["D"], notes("F#5:2 A5:2 D6:2 C#6:2 B5:2 A5:2")),
        (["G"], notes("B5:4 G5:2 E5:4 G5:2")),
        (["A"], notes("E5:2 F#5:2 G5:2 A5:2 C#5:2 E5:2")),
        (["D"], notes("D5:6 R:6")),
    ]
    b = [
        (["G"], notes("D6:4 B5:2 G5:4 B5:2")),
        (["D"], notes("A5:4 F#5:2 D5:6")),
        (["Em"], notes("E5:2 G5:2 B5:2 E6:4 D6:2")),
        (["A"], notes("C#6:6 A5:6")),
        (["Bm"], notes("B5:2 D6:2 F#6:2 E6:2 D6:2 B5:2")),
        (["G"], notes("D6:4 B5:2 G5:6")),
        (["A"], notes("A5:2 G5:2 F#5:2 E5:2 C#5:2 A4:2")),
        (["D"], notes("D5:6 R:6")),
    ]
    ending = [(["G", "A"], notes("B5:2 A5:2 G5:2 E5:2 C#5:2 A4:2")), (["D"], notes("D5:12"))]
    return Song(
        "meadow", 112, a + b + a + b + a + ending, loop=False, melody_duty=0.25, drums="jig", tail=1.2,
        meter=12, arp_step=2, bass_step=6, bass_style="fifth",
        volumes={"melody": 0.27, "kick": 0.3, "hat": 0.05},
    )


def castle() -> Song:
    """Castelo: nobre, em mi bemol maior, 100 batidas por minuto, a melodia dobrada como metais."""
    a = [
        (["Eb"], notes("A#4:4 D#5:4 G5:6 D#5:2")),
        (["Ab"], notes("G#5:4 C6:4 D#6:8")),
        (["Bb"], notes("D6:4 A#5:2 F5:2 A#5:4 D6:4")),
        (["Eb"], notes("D#6:12 R:4")),
        (["Cm"], notes("G5:4 C6:2 D#6:2 C6:4 G5:4")),
        (["Ab"], notes("G#5:4 F5:4 C5:8")),
        (["Fm", "Bb7"], notes("C6:4 G#5:4 D6:4 F6:4")),
        (["Eb"], notes("D#6:8 A#5:8")),
    ]
    b = [
        (["Ab"], notes("C6:4 D#6:4 G#6:8")),
        (["Eb"], notes("G6:4 D#6:4 A#5:8")),
        (["Fm"], notes("G#5:4 C6:4 F6:8")),
        (["Bb"], notes("F6:4 D6:4 A#5:8")),
        (["Gm"], notes("A#5:4 D6:4 G6:4 F6:4")),
        (["Cm"], notes("D#6:4 C6:4 G5:8")),
        (["Ab", "Bb7"], notes("G#5:4 C6:4 D6:4 F6:4")),
        (["Eb"], notes("G6:16")),
    ]
    ending = [(["Ab", "Bb7"], notes("D#6:4 C6:4 D6:4 F6:4")), (["Eb"], notes("D#6:12 R:4"))]
    return Song(
        "castle", 100, a + b + a + b[:4] + ending, loop=False, melody_duty=0.5, drums="royal", tail=1.6,
        double=12, arp_style="pad", bass_style="octave",
        volumes={"melody": 0.22, "double": 0.1, "harmony": 0.06, "kick": 0.38, "snare": 0.15},
    )


def lullaby() -> Song:
    """Cantiga de ninar: bem calma, em 3/4, em si bemol maior, 72 batidas por minuto."""
    a = [
        (["Bb"], notes("F5:8 D5:4")),
        (["Eb"], notes("D#5:8 G5:4")),
        (["Bb"], notes("F5:4 D5:4 A#4:4")),
        (["F"], notes("C5:12")),
        (["Bb"], notes("D5:8 F5:4")),
        (["Gm"], notes("A#5:8 G5:4")),
        (["F"], notes("G5:8 A5:4")),
        (["Bb"], notes("A#5:12")),
    ]
    b = [
        (["Gm"], notes("D6:8 A#5:4")),
        (["Dm"], notes("A5:8 F5:4")),
        (["Eb"], notes("G5:8 A#5:4")),
        (["F"], notes("A5:12")),
        (["Gm"], notes("A#5:4 A5:4 G5:4")),
        (["Eb"], notes("G5:8 D#5:4")),
        (["F"], notes("C5:4 D5:4 D#5:4")),
        (["F"], notes("F5:12")),
    ]
    ending = [(["Eb"], notes("G5:8 F5:4")), (["F"], notes("C5:12")), (["Bb"], notes("A#4:12"))]
    return Song(
        "lullaby", 72, a + b + a + ending, loop=False, drums="none", tail=3.0, peak=0.5,
        meter=12, melody_wave="triangle", arp_style="waltz", bass_step=12, bass_style="root", echo=(0.45, 0.3),
        volumes={"melody": 0.55, "harmony": 0.05, "bass": 0.26},
    )


def mine() -> Song:
    """Mina: em fá sustenido menor, 112 batidas por minuto, o tambor das picaretas."""
    a = [
        (["F#m"], notes("F#5:2 R:2 F#5:2 A5:2 C#6:4 A5:4")),
        (["E"], notes("G#5:2 R:2 G#5:2 B5:2 E5:8")),
        (["D"], notes("F#5:2 A5:2 D6:2 A5:2 F#5:4 D5:4")),
        (["C#"], notes("C#5:4 F5:4 G#5:8")),
        (["F#m"], notes("A5:2 C#6:2 F#6:4 E6:2 C#6:2 A5:4")),
        (["Bm"], notes("B5:4 D6:4 F#5:8")),
        (["D", "C#"], notes("A5:4 F#5:4 F5:4 G#5:4")),
        (["F#m"], notes("F#5:8 R:8")),
    ]
    b = [
        (["D"], notes("D6:4 C#6:4 A5:8")),
        (["A"], notes("C#6:4 E6:4 A5:8")),
        (["Bm"], notes("B5:2 C#6:2 D6:2 F#6:2 E6:4 D6:4")),
        (["C#"], notes("C#6:4 G#5:4 F5:8")),
        (["D"], notes("A5:2 B5:2 A5:2 F#5:2 D5:8")),
        (["E"], notes("E5:2 F#5:2 G#5:2 B5:2 E6:8")),
        (["Bm", "C#"], notes("D6:4 B5:4 C#6:4 G#5:4")),
        (["C#"], notes("F5:8 R:8")),
    ]
    ending = [(["Bm", "C#"], notes("D6:4 C#6:4 B5:4 F5:4")), (["F#m"], notes("F#5:12 R:4"))]
    return Song(
        "mine", 112, a + b + a + b + ending, loop=False, melody_duty=0.25, drums="mine", tail=1.2,
        arp_style="alberti", bass_style="walk", bass_octave=1,
        volumes={"melody": 0.26, "harmony": 0.08, "bass": 0.4, "kick": 0.4, "snare": 0.12, "tom": 0.3},
    )


def sky() -> Song:
    """Céu: aguda e aberta, em lá lídio, 104 batidas por minuto."""
    a = [
        (["A"], notes("E5:4 A5:4 C#6:4 D#6:4")),
        (["B"], notes("E6:8 D#6:4 B5:4")),
        (["A"], notes("C#6:4 B5:4 A5:4 E5:4")),
        (["B"], notes("F#5:12 R:4")),
        (["F#m"], notes("A5:4 C#6:4 F#6:8")),
        (["B"], notes("F#6:4 D#6:4 B5:8")),
        (["C#m"], notes("G#5:4 B5:4 E6:4 C#6:4")),
        (["B"], notes("D#6:16")),
    ]
    b = [
        (["E"], notes("E6:4 B5:4 G#5:8")),
        (["A"], notes("A5:4 C#6:4 E6:8")),
        (["B"], notes("D#6:4 F#6:4 B6:8")),
        (["A"], notes("A6:8 E6:8")),
        (["F#m"], notes("F#6:4 C#6:4 A5:8")),
        (["B"], notes("B5:4 D#6:4 F#6:8")),
        (["E"], notes("G#6:8 E6:8")),
        (["B"], notes("D#6:16")),
    ]
    ending = [(["B"], notes("B5:8 D#6:8")), (["A"], notes("A5:16"))]
    return Song(
        "sky", 104, a + b + a + b[:4] + ending, loop=False, melody_duty=0.125, drums="sky", tail=2.0,
        harmony_octave=5, bass_style="octave", echo=(0.29, 0.2),
        volumes={"melody": 0.3, "harmony": 0.05, "bass": 0.3, "kick": 0.26, "hat": 0.04},
    )


def deep_sea() -> Song:
    """Fundo do mar: grave e lenta, em dó sustenido menor, a triangular com vibrato."""
    a = [
        (["C#m"], notes("G#4:8 C#5:8")),
        (["A"], notes("E5:12 C#5:4")),
        (["E"], notes("B4:8 G#4:8")),
        (["G#"], notes("C5:16")),
        (["C#m"], notes("E5:8 G#5:8")),
        (["F#m"], notes("A5:8 F#5:8")),
        (["A"], notes("E5:8 C#5:4 E5:4")),
        (["G#"], notes("D#5:16")),
    ]
    b = [
        (["A"], notes("C#5:8 E5:8")),
        (["E"], notes("G#5:8 B5:8")),
        (["F#m"], notes("A5:12 G#5:4")),
        (["C#m"], notes("E5:16")),
    ]
    ending = [(["F#m", "G#"], notes("F#5:8 D#5:8")), (["C#m"], notes("C#5:16"))]
    return Song(
        "deep_sea", 64, a + b + a + ending, loop=False, drums="deep", tail=4.0, peak=0.7,
        melody_wave="triangle", vibrato=0.25, harmony_octave=3, bass_octave=1,
        arp_style="pad", bass_style="drone", echo=(0.55, 0.45),
        volumes={"melody": 0.5, "harmony": 0.05, "bass": 0.32, "kick": 0.3, "hat": 0.03},
    )


def chase() -> Song:
    """Perseguição: rápida, em fá menor, 176 batidas por minuto, o baixo batendo sem parar."""
    a = [
        (["Fm"], notes("C5:2 F5:2 G#5:2 C6:2 A#5:2 G#5:2 G5:2 F5:2")),
        (["C#"], notes("G#5:4 F5:4 C#5:8")),
        (["Eb"], notes("G5:2 A#5:2 D#6:2 A#5:2 G5:2 D#5:2 G5:4")),
        (["C"], notes("E5:4 G5:4 C6:8")),
        (["Fm"], notes("F5:2 G#5:2 C6:2 F6:2 D#6:4 C6:4")),
        (["A#m"], notes("C#6:4 A#5:2 F5:2 A#5:4 C#6:4")),
        (["C#", "C"], notes("C6:4 G#5:4 G5:4 E5:4")),
        (["Fm"], notes("F5:8 R:8")),
    ]
    b = [
        (["C#"], notes("F5:4 G#5:4 C#6:8")),
        (["Eb"], notes("D#6:4 A#5:4 G5:8")),
        (["Fm"], notes("G#5:2 C6:2 F6:2 C6:2 G#5:4 C6:4")),
        (["C"], notes("E6:8 C6:4 G5:4")),
        (["A#m"], notes("A#5:2 C#6:2 F6:2 C#6:2 A#5:8")),
        (["Fm"], notes("C6:2 F6:2 G#6:2 F6:2 C6:8")),
        (["C#", "Eb"], notes("C#6:4 C6:4 A#5:4 G5:4")),
        (["C"], notes("E5:2 G5:2 A#5:2 C6:2 E6:8")),
    ]
    ending = [(["C#", "C"], notes("F6:4 D#6:4 C#6:4 E6:4")), (["Fm"], notes("F6:4 R:12"))]
    return Song(
        "chase", 176, a + b + a + b + a + b + ending, loop=False, melody_duty=0.5, drums="chase", tail=0.8,
        bass_style="root", bass_step=1,
        volumes={"melody": 0.24, "bass": 0.3, "kick": 0.45, "snare": 0.17, "hat": 0.06},
    )


def campfire() -> Song:
    """Fogueira: com balanço, em sol maior, 84 batidas por minuto, o arpejo de violão."""
    a = [
        (["G"], notes("D5:4 G5:2 A5:2 B5:6 A5:2")),
        (["C"], notes("G5:4 E5:4 C5:8")),
        (["G"], notes("B4:2 D5:2 G5:4 B5:4 D6:4")),
        (["D"], notes("C6:4 B5:2 A5:2 F#5:8")),
        (["Em"], notes("G5:4 B5:4 E6:4 D6:4")),
        (["C"], notes("C6:4 B5:2 A5:2 G5:4 E5:4")),
        (["D"], notes("F#5:4 A5:4 D6:4 C6:4")),
        (["G"], notes("B5:12 R:4")),
    ]
    b = [
        (["Am"], notes("A5:4 C6:4 E6:6 D6:2")),
        (["Em"], notes("B5:4 G5:4 E5:8")),
        (["C"], notes("E5:2 G5:2 C6:4 E6:4 C6:4")),
        (["G"], notes("D6:6 B5:2 G5:8")),
        (["Am"], notes("C6:4 A5:4 E5:4 A5:4")),
        (["D"], notes("F#5:4 A5:4 C6:4 F#5:4")),
        (["C", "D"], notes("E5:4 G5:4 F#5:4 A5:4")),
        (["G"], notes("G5:12 R:4")),
    ]
    ending = [(["C", "D"], notes("E6:4 D6:4 C6:4 A5:4")), (["G"], notes("G5:12 R:4"))]
    return Song(
        "campfire", 84, a + b + a + ending, loop=False, melody_duty=0.5, drums="campfire", tail=1.8,
        swing=0.25, vibrato=0.12, harmony_octave=3, arp_style="alberti", arp_step=2, bass_style="root", bass_step=8,
        volumes={"melody": 0.22, "harmony": 0.11, "bass": 0.3, "kick": 0.26, "snare": 0.08, "hat": 0.04},
    )


def temple() -> Song:
    """Templo: pentatônica, em lá menor, 76 batidas por minuto, o tambor e o bordão."""
    a = [
        (["Am"], notes("E5:4 G5:4 A5:8")),
        (["Am"], notes("C6:4 A5:4 G5:8")),
        (["G"], notes("D5:4 E5:4 G5:8")),
        (["Em"], notes("E5:16")),
        (["Am"], notes("A5:4 C6:4 D6:8")),
        (["G"], notes("E6:4 D6:4 C6:8")),
        (["Dm"], notes("D6:8 A5:4 G5:4")),
        (["Am"], notes("A5:16")),
    ]
    b = [
        (["Dm"], notes("D5:8 E5:4 G5:4")),
        (["Am"], notes("A5:8 G5:4 E5:4")),
        (["G"], notes("D5:4 G5:4 A5:4 C6:4")),
        (["Em"], notes("D6:8 E6:8")),
        (["Dm"], notes("D6:4 C6:4 A5:8")),
        (["Em"], notes("G5:4 E5:4 D5:8")),
        (["Dm", "Em"], notes("C5:4 D5:4 E5:8")),
        (["Am"], notes("A4:16")),
    ]
    ending = [(["Dm"], notes("D5:8 C5:8")), (["Am"], notes("A4:16"))]
    return Song(
        "temple", 76, a + b + a + ending, loop=False, melody_duty=0.25, drums="temple", tail=3.0,
        vibrato=0.15, harmony_octave=3, bass_octave=1, arp_style="pad", bass_style="drone", echo=(0.4, 0.35),
        volumes={"melody": 0.26, "harmony": 0.05, "bass": 0.3, "kick": 0.36, "tom": 0.34},
    )


def carnival() -> Song:
    """Parque: cromática, em dó maior, 138 batidas por minuto, com o um-pá nos contratempos."""
    a = [
        (["C"], notes("E5:2 D#5:2 E5:2 G5:2 C6:4 G5:4")),
        (["G7"], notes("F5:2 E5:2 F5:2 B5:2 D6:4 B5:4")),
        (["G7"], notes("A5:2 G#5:2 A5:2 D6:2 C6:2 B5:2 A5:2 G5:2")),
        (["C"], notes("E5:4 G5:4 C5:8")),
        (["F"], notes("A5:2 G#5:2 A5:2 C6:2 F6:4 C6:4")),
        (["C"], notes("G5:2 F#5:2 G5:2 C6:2 E6:4 C6:4")),
        (["D7"], notes("F#5:2 A5:2 C6:2 D6:2 F#6:4 D6:4")),
        (["G7"], notes("G6:8 R:8")),
    ]
    b = [
        (["Am"], notes("C6:4 B5:2 A5:2 E5:4 A5:4")),
        (["F"], notes("C6:4 A5:2 F5:2 C5:8")),
        (["C"], notes("G5:2 A5:2 G5:2 E5:2 C6:8")),
        (["G7"], notes("B5:2 A5:2 G5:2 F5:2 D5:8")),
        (["Am"], notes("A5:2 B5:2 C6:2 D6:2 E6:4 C6:4")),
        (["D7"], notes("D6:2 C6:2 A5:2 F#5:2 A5:8")),
        (["F", "G7"], notes("A5:4 C6:4 B5:4 D6:4")),
        (["C"], notes("C6:8 G5:8")),
    ]
    ending = [
        (["F", "G7"], notes("A5:2 G#5:2 A5:2 C6:2 B5:2 A#5:2 B5:2 D6:2")),
        (["C"], notes("C6:4 G5:4 C5:4 R:4")),
    ]
    return Song(
        "carnival", 138, a + b + a + b + a + ending, loop=False, melody_duty=0.25, drums="carnival", tail=1.0,
        arp_style="offbeat", bass_style="fifth", bass_step=4,
        volumes={"melody": 0.26, "harmony": 0.08, "kick": 0.36, "hat": 0.06},
    )


def haunted() -> Song:
    """Mansão assombrada: em 3/4, em sol menor, 108 batidas por minuto, cromática e com vibrato."""
    a = [
        (["Gm"], notes("D5:4 C#5:4 D5:4")),
        (["Gm"], notes("A#5:8 A5:4")),
        (["Cm"], notes("G5:4 F#5:4 G5:4")),
        (["D7"], notes("D6:12")),
        (["Gm"], notes("G5:4 A#5:4 D6:4")),
        (["Eb"], notes("D#6:8 D6:4")),
        (["Adim"], notes("C6:4 A5:4 F#5:4")),
        (["D7"], notes("A5:12")),
    ]
    b = [
        (["Cm"], notes("D#5:4 G5:4 C6:4")),
        (["Gm"], notes("A#5:4 A5:4 G5:4")),
        (["F#dim"], notes("F#5:4 A5:4 C6:4")),
        (["Gm"], notes("D6:12")),
        (["Eb"], notes("G6:4 F#6:4 G6:4")),
        (["Cm"], notes("D#6:8 C6:4")),
        (["D7"], notes("F#6:4 D#6:4 C6:4")),
        (["D7"], notes("A5:12")),
    ]
    ending = [(["Cm"], notes("D#5:4 D5:4 C5:4")), (["D7"], notes("F#4:12")), (["Gm"], notes("G4:12"))]
    return Song(
        "haunted", 108, a + b + a + b + a + ending, loop=False, melody_wave="triangle", drums="haunt", tail=2.5,
        meter=12, vibrato=0.35, harmony_octave=3, arp_style="waltz", bass_step=12, bass_style="root",
        bass_octave=1, echo=(0.22, 0.3),
        volumes={"melody": 0.5, "harmony": 0.08, "bass": 0.34, "kick": 0.3, "hat": 0.04},
    )


def sunset() -> Song:
    """Pôr do sol: com balanço, em ré bemol maior, 80 batidas por minuto, o baixo andando."""
    a = [
        (["C#"], notes("F5:4 G#5:4 C#6:6 A#5:2")),
        (["A#m"], notes("C#6:4 A#5:4 F5:8")),
        (["F#"], notes("A#5:4 C#6:4 F6:6 D#6:2")),
        (["G#"], notes("C6:12 R:4")),
        (["C#"], notes("G#5:4 F5:4 C#5:4 F5:4")),
        (["Fm"], notes("G#5:8 C6:8")),
        (["F#", "G#"], notes("A#5:4 C#6:4 C6:4 D#6:4")),
        (["C#"], notes("C#6:12 R:4")),
    ]
    b = [
        (["D#m"], notes("F#5:4 A#5:4 D#6:8")),
        (["G#"], notes("C6:4 D#6:4 G#5:8")),
        (["A#m"], notes("A#5:4 C#6:4 F6:4 C#6:4")),
        (["F#"], notes("F6:8 D#6:4 C#6:4")),
        (["D#m"], notes("D#6:4 C#6:4 A#5:8")),
        (["G#"], notes("G#5:4 A#5:4 C6:8")),
    ]
    ending = [(["F#", "G#"], notes("A#5:4 F#5:4 G#5:4 C6:4")), (["C#"], notes("C#6:16"))]
    return Song(
        "sunset", 80, a + b + a + ending, loop=False, melody_duty=0.25, drums="sunset", tail=2.0,
        swing=0.2, vibrato=0.1, arp_step=2, bass_style="walk", bass_step=4, echo=(0.37, 0.2),
        volumes={"melody": 0.27, "harmony": 0.08, "bass": 0.32, "kick": 0.28, "snare": 0.09, "hat": 0.04},
    )


def journey() -> Song:
    """Jornada: heroica, em lá maior, 132 batidas por minuto, galopando."""
    a = [
        (["A"], notes("E5:4 A5:4 C#6:6 B5:2")),
        (["E"], notes("B5:4 G#5:4 E5:8")),
        (["F#m"], notes("F#5:2 A5:2 C#6:4 F#6:4 E6:4")),
        (["D"], notes("D6:8 A5:8")),
        (["A"], notes("C#6:4 E6:4 A6:6 G#6:2")),
        (["E"], notes("F#6:4 E6:4 B5:8")),
        (["D", "E"], notes("A5:4 D6:4 B5:4 E6:4")),
        (["A"], notes("C#6:8 R:8")),
    ]
    b = [
        (["D"], notes("F#5:4 A5:4 D6:8")),
        (["A"], notes("C#6:4 A5:4 E5:8")),
        (["Bm"], notes("D6:4 C#6:4 B5:4 F#5:4")),
        (["E"], notes("G#5:4 B5:4 E6:8")),
        (["F#m"], notes("C#6:4 F#6:4 E6:4 C#6:4")),
        (["C#m"], notes("E6:4 C#6:4 G#5:8")),
        (["D", "E"], notes("F#5:4 A5:4 G#5:4 B5:4")),
        (["E"], notes("E6:16")),
    ]
    ending = [(["D", "E"], notes("F#6:4 E6:4 D6:4 B5:4")), (["A"], notes("A5:12 R:4"))]
    return Song(
        "journey", 132, a + b + a + b + a + ending, loop=False, melody_duty=0.5, drums="gallop", tail=1.2,
        double=12,
        volumes={"melody": 0.2, "double": 0.09, "kick": 0.36, "snare": 0.15},
    )


def jungle() -> Song:
    """Selva: em sol menor, 112 batidas por minuto, com os tambores na frente."""
    a = [
        (["Gm"], notes("G5:2 R:2 A#5:2 C6:2 D6:4 A#5:4")),
        (["F"], notes("C6:2 R:2 A5:2 F5:2 G5:8")),
        (["Gm"], notes("D6:2 F6:2 D6:2 C6:2 A#5:4 G5:4")),
        (["F"], notes("A5:4 C6:4 F5:8")),
        (["Eb"], notes("G5:2 A#5:2 D#6:4 D6:2 C6:2 A#5:4")),
        (["F"], notes("C6:4 A5:4 F5:4 A5:4")),
        (["Cm", "D"], notes("C6:4 A#5:4 A5:4 F#5:4")),
        (["Gm"], notes("G5:8 R:8")),
    ]
    b = [
        (["Cm"], notes("C6:4 D#6:4 G6:8")),
        (["Gm"], notes("F6:4 D6:4 A#5:8")),
        (["Eb"], notes("D#6:2 F6:2 G6:2 F6:2 D#6:4 C6:4")),
        (["F"], notes("D6:4 C6:4 A5:8")),
        (["Gm"], notes("A#5:2 C6:2 D6:2 F6:2 G6:8")),
        (["Eb"], notes("F6:4 D#6:4 C6:8")),
        (["Cm", "D"], notes("D#6:4 C6:4 A5:4 F#5:4")),
        (["D"], notes("D6:8 R:8")),
    ]
    ending = [(["Cm", "D"], notes("C6:4 A#5:4 A5:4 F#5:4")), (["Gm"], notes("G5:12 R:4"))]
    return Song(
        "jungle", 112, a + b + a + b + ending, loop=False, melody_duty=0.125, drums="jungle", tail=1.2,
        bass_style="fifth", bass_octave=1, arp_step=2,
        volumes={"melody": 0.3, "harmony": 0.07, "bass": 0.36, "kick": 0.42, "snare": 0.12, "tom": 0.42},
    )


def river() -> Song:
    """Rio: em dó maior, 100 batidas por minuto, o Alberti correndo em semicolcheias."""
    a = [
        (["C"], notes("E5:8 G5:8")),
        (["G"], notes("D5:8 B4:8")),
        (["Am"], notes("C5:4 E5:4 A5:8")),
        (["Em"], notes("G5:12 R:4")),
        (["F"], notes("A5:8 C6:8")),
        (["C"], notes("G5:8 E5:4 C5:4")),
        (["Dm"], notes("D5:4 F5:4 A5:4 C6:4")),
        (["G"], notes("B5:16")),
    ]
    b = [
        (["F"], notes("C6:8 A5:8")),
        (["G"], notes("B5:8 D6:8")),
        (["Em"], notes("G5:8 B5:4 E6:4")),
        (["Am"], notes("C6:12 R:4")),
        (["F"], notes("A5:4 C6:4 F6:8")),
        (["C"], notes("E6:8 C6:8")),
        (["Dm", "G"], notes("D6:8 B5:8")),
        (["C"], notes("C6:16")),
    ]
    ending = [(["F", "G"], notes("A5:8 B5:8")), (["C"], notes("C6:16"))]
    return Song(
        "river", 100, a + b + a + b[:4] + ending, loop=False, melody_duty=0.25, drums="river", tail=2.0,
        arp_style="alberti", bass_style="root", bass_step=4,
        volumes={"melody": 0.28, "harmony": 0.1, "bass": 0.3, "kick": 0.26, "hat": 0.04},
    )


def workshop() -> Song:
    """Oficina: em ré menor, 126 batidas por minuto, a melodia em engrenagem e o chimbal de relógio."""
    a = [
        (["Dm"], notes("D5:1 F5:1 A5:1 D6:1 A5:1 F5:1 D5:2 E5:2 F5:2 A5:4")),
        (["C"], notes("C5:1 E5:1 G5:1 C6:1 G5:1 E5:1 C5:2 D5:2 E5:2 G5:4")),
        (["Bb"], notes("A#4:1 D5:1 F5:1 A#5:1 F5:1 D5:1 A#4:2 C5:2 D5:2 F5:4")),
        (["A"], notes("A4:2 C#5:2 E5:2 A5:2 G5:2 E5:2 C#5:4")),
        (["Dm"], notes("F5:1 A5:1 D6:1 F6:1 D6:1 A5:1 F5:2 G5:2 A5:2 D6:4")),
        (["Gm"], notes("G5:1 A#5:1 D6:1 G6:1 D6:1 A#5:1 G5:2 A5:2 A#5:2 D6:4")),
        (["Bb", "A"], notes("F6:2 D6:2 A#5:2 F5:2 E5:2 C#5:2 A4:4")),
        (["Dm"], notes("D5:8 R:8")),
    ]
    b = [
        (["F"], notes("A5:2 C6:2 F6:4 E6:2 C6:2 A5:4")),
        (["C"], notes("G5:2 C6:2 E6:4 D6:2 C6:2 G5:4")),
        (["Dm"], notes("F5:2 A5:2 D6:4 C6:2 A5:2 F5:4")),
        (["A"], notes("E5:2 A5:2 C#6:4 E6:8")),
        (["Bb"], notes("D6:2 C6:2 A#5:2 A5:2 A#5:2 C6:2 D6:4")),
        (["Gm"], notes("A#5:2 A5:2 G5:2 F5:2 G5:2 A5:2 A#5:4")),
        (["A"], notes("C#6:2 E6:2 A6:4 G6:2 E6:2 C#6:4")),
        (["A"], notes("A5:8 R:8")),
    ]
    ending = [(["Bb", "A"], notes("D6:2 C6:2 A#5:2 A5:2 G5:2 E5:2 C#5:4")), (["Dm"], notes("D5:4 R:12"))]
    return Song(
        "workshop", 126, a + b + a + b + ending, loop=False, melody_duty=0.125, drums="workshop", tail=1.0,
        harmony_octave=3, arp_style="alberti", bass_style="walk", bass_step=2,
        volumes={"melody": 0.3, "harmony": 0.08, "bass": 0.32, "kick": 0.34, "snare": 0.1, "hat": 0.05},
    )


def starry_night() -> Song:
    """Noite estrelada: em lá bemol maior, 76 batidas por minuto, o arpejo cintilando lá em cima."""
    a = [
        (["G#"], notes("C5:4 D#5:4 G#5:8")),
        (["Fm"], notes("G#5:4 C6:4 F5:8")),
        (["C#"], notes("F5:4 G#5:4 C#6:8")),
        (["Eb"], notes("A#5:12 R:4")),
        (["G#"], notes("D#6:8 C6:8")),
        (["Cm"], notes("D#6:4 C6:4 G5:8")),
        (["C#", "Eb"], notes("F5:8 G5:8")),
        (["G#"], notes("G#5:16")),
    ]
    b = [
        (["C#"], notes("C#6:8 F6:8")),
        (["A#m"], notes("F6:4 C#6:4 A#5:8")),
        (["Fm"], notes("C6:8 G#5:8")),
        (["Eb"], notes("G5:8 A#5:8")),
    ]
    ending = [(["C#", "Eb"], notes("F5:8 G5:8")), (["G#"], notes("G#5:16"))]
    return Song(
        "starry_night", 76, a + b + a + ending, loop=False, melody_duty=0.25, drums="none", tail=3.0, peak=0.6,
        vibrato=0.15, harmony_octave=5, bass_style="root", bass_step=8, echo=(0.5, 0.3),
        volumes={"melody": 0.26, "harmony": 0.05, "bass": 0.3},
    )


def bounce() -> Song:
    """Brincadeira: saltitante, em si maior, 144 batidas por minuto, as notas soltas."""
    a = [
        (["B"], notes("F#5:2 R:2 B5:2 R:2 D#6:2 R:2 B5:4")),
        (["E"], notes("G#5:2 R:2 B5:2 R:2 E6:2 R:2 B5:4")),
        (["F#"], notes("A#5:2 C#6:2 F#6:2 C#6:2 A#5:4 F#5:4")),
        (["B"], notes("B5:4 D#6:4 B5:8")),
        (["G#m"], notes("D#6:2 R:2 B5:2 R:2 G#5:2 R:2 B5:4")),
        (["C#m"], notes("E6:2 R:2 C#6:2 R:2 G#5:2 R:2 C#6:4")),
        (["F#"], notes("C#6:2 D#6:2 E6:2 F#6:2 A#5:4 C#6:4")),
        (["B"], notes("B5:8 R:8")),
    ]
    b = [
        (["E"], notes("B5:4 E6:4 G#6:8")),
        (["B"], notes("F#6:4 D#6:4 B5:8")),
        (["C#m"], notes("C#6:2 E6:2 G#6:2 E6:2 C#6:8")),
        (["F#"], notes("A#5:2 C#6:2 F#6:2 C#6:2 A#5:8")),
        (["D#m"], notes("F#6:4 D#6:4 A#5:8")),
        (["G#m"], notes("G#5:2 B5:2 D#6:2 G#6:2 F#6:8")),
        (["E", "F#"], notes("E6:4 D#6:4 C#6:4 A#5:4")),
        (["B"], notes("B5:8 R:8")),
    ]
    ending = [(["E", "F#"], notes("G#5:2 B5:2 E6:2 G#6:2 F#6:4 A#5:4")), (["B"], notes("B5:4 R:12"))]
    return Song(
        "bounce", 144, a + b + a + b + a + ending, loop=False, melody_duty=0.25, drums="bounce", tail=1.0,
        arp_style="updown", arp_step=2, bass_style="octave",
        volumes={"melody": 0.27, "harmony": 0.08, "kick": 0.36, "snare": 0.13, "hat": 0.06},
    )


def opening() -> Song:
    """Abertura: calma e com cara de começo de viagem, em ré maior, 72 batidas por minuto."""
    a = [
        (["D"], notes("F#5:4 A5:4 D6:8")),
        (["Bm"], notes("C#6:4 B5:4 F#5:8")),
        (["G"], notes("G5:4 B5:4 D6:4 B5:4")),
        (["A"], notes("A5:12 R:4")),
        (["D"], notes("F#5:4 A5:4 D6:4 E6:4")),
        (["F#m"], notes("C#6:8 A5:8")),
        (["G"], notes("B5:4 A5:4 G5:4 F#5:4")),
        (["A"], notes("E5:16")),
    ]
    b = [
        (["Bm"], notes("D6:8 C#6:4 B5:4")),
        (["G"], notes("B5:8 G5:8")),
        (["D"], notes("A5:4 F#5:4 A5:4 D6:4")),
        (["A"], notes("C#6:12 R:4")),
        (["G"], notes("B5:4 D6:4 G6:8")),
        (["A"], notes("F#6:4 E6:4 C#6:8")),
        (["D"], notes("D6:16")),
        (["D"], notes("R:16")),
    ]
    return Song(
        "opening", 72, a + b, loop=True, drums="none", peak=0.5,
        melody_wave="triangle", arp_style="updown", arp_step=2, bass_style="drone", echo=(0.42, 0.3),
        volumes={"melody": 0.5, "harmony": 0.06, "bass": 0.24},
    )


def hub_1() -> Song:
    """Hub 1: em casa, ensolarada, em fá maior, 96 batidas por minuto, com um balanço leve."""
    a = [
        (["F"], notes("C5:2 F5:2 A5:4 G5:2 F5:2 A5:4")),
        (["Dm"], notes("F5:4 D5:4 E5:2 F5:2 A5:4")),
        (["Bb"], notes("D6:4 C6:2 A#5:2 A5:4 F5:4")),
        (["C"], notes("G5:6 A5:2 G5:8")),
        (["F"], notes("C5:2 F5:2 A5:4 C6:4 A5:4")),
        (["Am"], notes("E6:4 C6:2 A5:2 C6:8")),
        (["Bb", "C"], notes("D6:2 C6:2 A#5:2 A5:2 G5:4 E5:4")),
        (["F"], notes("F5:12 R:4")),
    ]
    b = [
        (["Bb"], notes("D5:2 F5:2 A#5:4 D6:4 A#5:4")),
        (["F"], notes("C6:6 A5:2 F5:8")),
        (["Gm"], notes("G5:2 A#5:2 D6:4 C6:2 A#5:2 G5:4")),
        (["C7"], notes("E5:4 G5:4 A#5:4 G5:4")),
        (["Am"], notes("A5:2 C6:2 E6:4 D6:2 C6:2 A5:4")),
        (["Dm"], notes("F5:4 A5:4 D6:8")),
        (["Gm", "C7"], notes("A#5:4 A5:2 G5:2 E5:4 C5:4")),
        (["F"], notes("F5:8 A5:4 C6:4")),
    ]
    ending = [(["Bb", "C7"], notes("D6:2 C6:2 A#5:2 G5:2 E5:4 G5:4")), (["F"], notes("F5:12 R:4"))]
    return Song(
        "hub_1", 96, a + b + a + b[:7] + ending, loop=False, melody_duty=0.25, drums="town", tail=1.5,
        swing=0.12, arp_style="updown", arp_step=2, bass_style="fifth", echo=(0.3, 0.18), peak=0.75,
        volumes={"melody": 0.26, "harmony": 0.09, "bass": 0.3, "kick": 0.3, "snare": 0.1, "hat": 0.05},
    )


def hub_2() -> Song:
    """Hub 2: tarde tranquila, em sol maior, 88 batidas por minuto, melodia fina como sino."""
    a = [
        (["G"], notes("D5:4 G5:2 A5:2 B5:4 D6:4")),
        (["Em"], notes("E6:4 D6:2 B5:2 G5:8")),
        (["C"], notes("E5:2 G5:2 C6:4 B5:2 A5:2 G5:4")),
        (["D"], notes("A5:12 R:4")),
        (["G"], notes("D5:4 G5:2 A5:2 B5:4 G5:4")),
        (["Bm"], notes("F#5:4 B5:4 D6:4 F#6:4")),
        (["C", "D"], notes("E6:4 D6:2 C6:2 B5:4 A5:4")),
        (["G"], notes("G5:12 R:4")),
    ]
    b = [
        (["C"], notes("C6:4 E6:4 G6:4 E6:4")),
        (["G"], notes("D6:6 B5:2 G5:8")),
        (["Am"], notes("A5:2 C6:2 E6:4 D6:2 C6:2 A5:4")),
        (["D"], notes("F#5:4 A5:4 D6:8")),
        (["Em"], notes("B5:2 E6:2 G6:4 F#6:2 E6:2 B5:4")),
        (["Bm"], notes("D6:4 F#6:4 D6:4 B5:4")),
        (["C", "D7"], notes("C6:4 B5:2 A5:2 F#5:4 D5:4")),
        (["G"], notes("G5:8 B5:4 D6:4")),
    ]
    ending = [(["C", "D7"], notes("E6:2 D6:2 C6:2 A5:2 F#5:4 A5:4")), (["G"], notes("G5:12 R:4"))]
    return Song(
        "hub_2", 88, a + b + a + b[:7] + ending, loop=False, melody_duty=0.125, drums="explore", tail=1.5,
        swing=0.1, arp_style="updown", arp_step=2, bass_style="octave", echo=(0.34, 0.2), peak=0.75,
        volumes={"melody": 0.28, "harmony": 0.08, "bass": 0.28, "kick": 0.28, "snare": 0.09, "hat": 0.05},
    )


# --- Síntese -------------------------------------------------------------------

class Track:
    """Um buffer da música inteira. Com loop, o que passa do fim volta ao ponto
    de volta (`loop_start`, o fim da abertura), como o Godot vai tocar."""

    def __init__(self, length: int, loop: bool, loop_start: int = 0) -> None:
        self.data = array("f", [0.0]) * length
        self.length = length
        self.loop = loop
        self.loop_start = loop_start

    def add(self, start: int, samples: list[float]) -> None:
        span = self.length - self.loop_start
        for offset, value in enumerate(samples):
            index = start + offset
            if index >= self.length:
                if not self.loop:
                    return
                index = self.loop_start + (index - self.length) % span
            self.data[index] += value


def envelope(count: int, gate: int, attack: float = 0.004, decay: float = 0.08,
             sustain: float = 0.7, release: float = 0.04) -> list[float]:
    """Ataque curto, queda até o nível de sustentação e soltura depois do `gate`."""
    attack_n = max(1, int(attack * RATE))
    decay_n = max(1, int(decay * RATE))
    release_n = max(1, int(release * RATE))
    levels = []
    for i in range(count):
        if i < attack_n:
            level = i / attack_n
        elif i < attack_n + decay_n:
            level = 1.0 - (1.0 - sustain) * (i - attack_n) / decay_n
        else:
            level = sustain
        if i >= gate:
            level *= max(0.0, 1.0 - (i - gate) / release_n)
        levels.append(level)
    return levels


def pulse(freq: float, gate: int, duty: float, volume: float) -> list[float]:
    count = gate + int(0.04 * RATE)
    env = envelope(count, gate)
    step = freq / RATE
    return [volume * env[i] * (1.0 if (i * step) % 1.0 < duty else -1.0) for i in range(count)]


def triangle(freq: float, gate: int, volume: float) -> list[float]:
    """Triangular em 16 degraus, como a dos videogames antigos."""
    count = gate + int(0.03 * RATE)
    env = envelope(count, gate, decay=0.02, sustain=0.9, release=0.03)
    step = freq / RATE
    out = []
    for i in range(count):
        phase = (i * step) % 1.0
        value = 4.0 * phase - 1.0 if phase < 0.5 else 3.0 - 4.0 * phase
        value = round(value * 7.5) / 7.5
        out.append(volume * env[i] * value)
    return out


def noise(seconds: float, volume: float, period: int, seed: int = 1) -> list[float]:
    """Ruído de um registrador de 15 bits; `period` é de quantas em quantas amostras ele muda."""
    count = int(seconds * RATE)
    register = 0x4000 + seed
    value = 1.0
    out = []
    for i in range(count):
        if i % period == 0:
            bit = (register ^ (register >> 1)) & 1
            register = (register >> 1) | (bit << 14)
            value = 1.0 if register & 1 else -1.0
        out.append(volume * value * (1.0 - i / count) ** 2)
    return out


def kick(volume: float) -> list[float]:
    """Um tom que cai rápido de 160 Hz para 45 Hz."""
    count = int(0.12 * RATE)
    out = []
    phase = 0.0
    for i in range(count):
        t = i / count
        freq = 45.0 + 115.0 * (1.0 - t) ** 3
        phase += freq / RATE
        out.append(volume * (1.0 - t) * math.sin(2.0 * math.pi * phase))
    return out


def tom(volume: float) -> list[float]:
    """Um tom que cai de 220 Hz para 110 Hz, mais agudo e mais longo que o bumbo."""
    count = int(0.16 * RATE)
    out = []
    phase = 0.0
    for i in range(count):
        t = i / count
        phase += (110.0 + 110.0 * (1.0 - t) ** 2) / RATE
        out.append(volume * (1.0 - t) ** 1.5 * math.sin(2.0 * math.pi * phase))
    return out


def vibrato_wave(freq: float, gate: int, wave: str, duty: float, volume: float, depth: float) -> list[float]:
    """A melodia com vibrato de 5,5 Hz, que entra depois de 0,12 s."""
    count = gate + int(0.04 * RATE)
    if wave == "triangle":
        env = envelope(count, gate, decay=0.02, sustain=0.9, release=0.03)
    else:
        env = envelope(count, gate)
    delay = int(0.12 * RATE)
    phase = 0.0
    out = []
    for i in range(count):
        bend = depth * math.sin(2.0 * math.pi * 5.5 * (i - delay) / RATE) if i > delay else 0.0
        phase = (phase + freq * 2.0 ** (bend / 12.0) / RATE) % 1.0
        if wave == "triangle":
            value = 4.0 * phase - 1.0 if phase < 0.5 else 3.0 - 4.0 * phase
            value = round(value * 7.5) / 7.5
        else:
            value = 1.0 if phase < duty else -1.0
        out.append(volume * env[i] * value)
    return out


DRUM_PATTERNS = {
    # Por semicolcheia de um compasso: "k" bumbo, "s" caixa, "h" chimbal, "." nada.
    "wild": "k.h.s.h.k.h.s.hh",
    "tamer": "k.hhs.hkk.hhs.hh",
    "arena": "k..ks..hk.k.s.hs",
    "explore": "k...h...s...h...",
    "town": "k...h.s.k...h.s.",
    "calm": "k.......h.......",
    "danger": "k..hs..hk.khs..h",
    "danger2": "k.k.s..hk.k.s.h.",
    "shuffle": "k..hs.h.k.hhs.h.",
    "shanty": "k.....s.....",
    "forest": "k.......k..h....",
    "cave": "k...............",
    "desert": "k..k..s.k..k..s.",
    "snow": "........h.......",
    "polka": "k...s...k...s.s.",
    "waltz": "k...h...h...",
    "ruins": "k.......k...s...",
    "march": "k...s.s.k...s.ss",
    "volcano": "kk..s..kk.k.s...",
    "swamp": "k..h..h.k.s.h..h",
    "calypso": "k..sk.s.k..sk.s.",
    # area-music/06: "t" tambor e "o" chimbal aberto.
    "rain": "....h..h..h...h.",
    "jig": "k.h.h.k.h.h.",
    "royal": "k...s...k.k.s...",
    "mine": "k.t.s.t.k.tts.t.",
    "sky": "k.......k.h.....",
    "deep": "k.......h.......",
    "chase": "kh.hskh.khkhsk.h",
    "campfire": "k.....h.s.....h.",
    "temple": "k.......t.......",
    "carnival": "k...h...k...h.h.",
    "haunt": "k.......h...",
    "sunset": "k...h...k.s.h...",
    "gallop": "k.kks.kkk.kks.kk",
    "jungle": "k..t..t.k.t.t.s.",
    "river": "k.......h...h...",
    "workshop": "khhhshhhkhhhshhh",
    "bounce": "k.os.k.sk.os.kos",
    "none": "................",
}


def play_drums(track: Track, pattern: str, bar_start: int, step, volumes: dict[str, float], seed: int) -> None:
    for at, hit in enumerate(pattern):
        start = bar_start + step(at)
        if hit == "k":
            track.add(start, kick(volumes["kick"]))
        elif hit == "s":
            track.add(start, noise(0.12, volumes["snare"], period=2, seed=seed))
        elif hit == "r":
            # O rufar cresce até a música entrar.
            track.add(start, noise(0.06, volumes["snare"] * (0.6 + 0.15 * (at % 4)), period=2, seed=seed + at))
        elif hit == "h":
            track.add(start, noise(0.03, volumes["hat"], period=1, seed=at))
        elif hit == "o":
            track.add(start, noise(0.14, volumes["hat"] * 0.8, period=1, seed=at))
        elif hit == "t":
            track.add(start, tom(volumes["tom"]))


def render(song: Song) -> tuple[array, int]:
    """A música e o ponto de volta do loop, em amostras (o fim da abertura)."""
    sixteenth = 60.0 / song.bpm / 4.0
    bar_samples = round(song.meter * sixteenth * RATE)
    intro = len(song.intro) * bar_samples
    music = intro + len(song.bars) * bar_samples
    total = music if song.loop else music + int(song.tail * RATE)
    volumes = {"melody": 0.30, "harmony": 0.10, "bass": 0.34, "kick": 0.55, "snare": 0.22, "hat": 0.07, "stab": 0.16,
               "double": 0.12, "tom": 0.36}
    volumes.update(song.volumes)
    track = Track(total, song.loop, intro)
    step = lambda count: round(count * sixteenth * RATE)  # noqa: E731
    # O começo de uma semicolcheia, com o balanço nas pares.
    beat_at = lambda count: round((count + (song.swing if count % 2 == 1 else 0.0)) * sixteenth * RATE)  # noqa: E731

    def play_melody(melody: list[tuple[str, int]], bar_start: int, where: str) -> None:
        # Cada nota soa 90% da duração, para respirar entre elas.
        position = 0
        for note, length in melody:
            if note != "R":
                gate = int(step(length) * 0.9)
                if song.vibrato:
                    sound = vibrato_wave(frequency(note), gate, song.melody_wave, song.melody_duty, volumes["melody"], song.vibrato)
                elif song.melody_wave == "triangle":
                    sound = triangle(frequency(note), gate, volumes["melody"])
                else:
                    sound = pulse(frequency(note), gate, song.melody_duty, volumes["melody"])
                track.add(bar_start + beat_at(position), sound)
                if song.double:
                    lower = frequency(note) * 2.0 ** (-song.double / 12.0)
                    track.add(bar_start + beat_at(position), pulse(lower, gate, 0.25, volumes["double"]))
            position += length
        if position != song.meter:
            raise ValueError(f"{song.name}: {where} tem {position} semicolcheias")

    for index, bar in enumerate(song.intro):
        bar_start = index * bar_samples
        play_melody(bar.melody, bar_start, f"o compasso {index + 1} da abertura")
        for start, length, notes in bar.stabs:
            gate = int(step(length) * 0.9)
            at = bar_start + step(start)
            track.add(at, triangle(frequency(notes[0]), gate, volumes["bass"] * 1.2))
            for note in notes[1:]:
                track.add(at, pulse(frequency(note), gate, 0.5, volumes["stab"]))
            track.add(at, kick(volumes["kick"]))
        play_drums(track, bar.drums, bar_start, step, volumes, seed=index)

    for index, (chords, melody) in enumerate(song.bars):
        bar_start = intro + index * bar_samples
        play_melody(melody, bar_start, f"o compasso {index + 1}")

        # Acordes: arpejo em semicolcheias; baixo em colcheias, fundamental e oitava.
        span = song.meter // len(chords)
        for part, chord in enumerate(chords):
            tones = CHORDS[chord]
            first = part * span
            if song.arp_style == "pad":
                gate = int(step(span) * 0.95)
                for tone in tones[:3]:
                    track.add(bar_start + beat_at(first), pulse(frequency(f"{tone}{song.harmony_octave}"), gate, 0.25, volumes["harmony"]))
            elif song.arp_style == "waltz":
                for beat in (4, 8):
                    for tone in tones[:3]:
                        track.add(bar_start + beat_at(first + beat), pulse(frequency(f"{tone}{song.harmony_octave}"), int(step(3) * 0.9), 0.125, volumes["harmony"]))
            elif song.arp_style == "offbeat":
                for beat in range(2, span, 4):
                    for tone in tones[:3]:
                        track.add(bar_start + beat_at(first + beat), pulse(frequency(f"{tone}{song.harmony_octave}"), int(step(1.5)), 0.25, volumes["harmony"]))
            else:
                order = list(range(len(tones)))
                if song.arp_style == "updown":
                    order += list(range(len(tones) - 2, 0, -1))
                elif song.arp_style == "alberti":
                    order = [0, 2, 1, 2]
                for sixteen in range(0, span, song.arp_step):
                    tone = tones[order[(sixteen // song.arp_step) % len(order)]]
                    gate = int(step(song.arp_step) * 0.8)
                    track.add(bar_start + beat_at(first + sixteen), pulse(frequency(f"{tone}{song.harmony_octave}"), gate, 0.125, volumes["harmony"]))
            if song.bass_style == "drone":
                track.add(bar_start + beat_at(first), triangle(frequency(f"{tones[0]}{song.bass_octave}"), int(step(span) * 0.95), volumes["bass"]))
                continue
            for eighth in range(span // song.bass_step):
                if song.bass_style == "root":
                    note = f"{tones[0]}{song.bass_octave}"
                elif song.bass_style == "fifth":
                    note = f"{tones[2] if eighth % 2 else tones[0]}{song.bass_octave}"
                elif song.bass_style == "walk":
                    note = f"{tones[(0, 1, 2, 1)[eighth % 4]]}{song.bass_octave}"
                else:
                    note = f"{tones[0]}{song.bass_octave + (eighth % 2)}"
                gate = int(step(song.bass_step) * 0.85)
                track.add(bar_start + beat_at(first + eighth * song.bass_step), triangle(frequency(note), gate, volumes["bass"]))

        play_drums(track, DRUM_PATTERNS[song.drums], bar_start, beat_at, volumes, seed=index)
    if song.echo:
        add_echo(track.data, int(song.echo[0] * RATE), song.echo[1])
    return track.data, intro


def add_echo(samples: array, delay: int, feedback: float) -> None:
    """O som volta `delay` amostras depois, cada vez mais fraco."""
    for index in range(delay, len(samples)):
        samples[index] += samples[index - delay] * feedback


def normalize(samples: array, peak: float = PEAK) -> array:
    loudest = max(abs(value) for value in samples) or 1.0
    gain = peak / loudest
    return array("f", (value * gain for value in samples))


def write_ogg(song: Song, samples: array) -> str:
    pcm = array("h", (int(max(-1.0, min(1.0, value)) * 32767) for value in samples))
    target = os.path.join(HERE, f"{song.name}.ogg")
    with tempfile.TemporaryDirectory() as folder:
        source = os.path.join(folder, f"{song.name}.wav")
        with wave.open(source, "wb") as file:
            file.setnchannels(1)
            file.setsampwidth(2)
            file.setframerate(RATE)
            file.writeframes(pcm.tobytes())
        # bitexact: o mesmo .ogg a cada vez, sem número de série sorteado.
        subprocess.run(
            ["ffmpeg", "-loglevel", "error", "-y", "-i", source,
             "-c:a", "libvorbis", "-q:a", "6",
             "-fflags", "+bitexact", "-flags:a", "+bitexact", target],
            check=True,
        )
    return target


def set_loop_offset(song: Song, loop_start: int) -> None:
    """Põe o ponto de volta no `.import` que o Godot criou, se ele já existir."""
    path = os.path.join(HERE, f"{song.name}.ogg.import")
    if not os.path.exists(path):
        print(f"  abra o editor do Godot e rode de novo: falta {os.path.basename(path)}")
        return
    with open(path, encoding="utf-8") as file:
        lines = file.read().splitlines()
    # O mesmo formato que o Godot escreve: "1.6", e não "1.600000".
    offset = "loop_offset=" + f"{loop_start / RATE:.6f}".rstrip("0").rstrip(".")
    lines = [offset if line.startswith("loop_offset=") else line for line in lines]
    with open(path, "w", encoding="utf-8", newline="\n") as file:
        file.write("\n".join(lines) + "\n")


def main() -> None:
    songs = (wild_battle(), tamer_battle(), arena_battle(), victory(), explore(),
             town_1(), town_2(), calm_1(), calm_2(), danger_1(), danger_2(),
             breeze(), still_lake(), market(), harbor(), forest(), cave(), dunes(), snowfall(),
             festival(), night_waltz(), ruins(), road(), volcano(), swamp(), tropical(), opening(),
             hub_1(), hub_2(),
             dawn(), rain(), meadow(), castle(), lullaby(), mine(), sky(), deep_sea(), chase(), campfire(),
             temple(), carnival(), haunted(), sunset(), journey(), jungle(), river(), workshop(),
             starry_night(), bounce())
    # Com nomes na linha de comando, só essas: python compose.py breeze cave
    wanted = set(sys.argv[1:])
    for song in songs:
        if wanted and song.name not in wanted:
            continue
        samples, loop_start = render(song)
        path = write_ogg(song, normalize(samples, song.peak))
        if song.loop:
            set_loop_offset(song, loop_start)
        intro = f", abertura de {loop_start / RATE:.2f} s" if loop_start else ""
        print(f"{os.path.basename(path)}: {len(samples) / RATE:.1f} s{intro}")


if __name__ == "__main__":
    main()
