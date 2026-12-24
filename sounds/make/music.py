"""The soundtrack: a melody, harmony and rhythm for every place, written by hand below, played by band.py.
Each place has three loops of the same length that fit on top of each other: calm, fight and boss.
Four notes run through all of it, up a fifth, a step higher and back: the tune of the blank page."""
import json
import os
import sys
import time
from concurrent.futures import ProcessPoolExecutor

from band import *

SONGS = {}


def song(name, **info):
    def keep(fn):
        SONGS[name] = (fn, info)
        return fn

    return keep


# ═════════════ ways to play ═════════════


def bars_of(text):
    return [chord(c) for c in text.replace("|", " ").split()]


def sing(l, voice, notes, v=0.7, gain=1.0, up=0, late=0.0, legato=1.0, **k):
    for at, length, n in notes:
        l.play(voice, at + late, length * legato, n + up, v, gain, **k)


def arp(l, voice, bars, pattern, centre, n, step, v=0.5, gain=1.0, start=0, **k):
    """pattern: which chord note at each step, low to high. None = rest."""
    for b, (_, tones) in enumerate(bars):
        notes = near(tones, centre, n)
        for i, p in enumerate(pattern):
            if p is not None:
                accent = 0.12 if i == 0 else 0
                l.play(voice, (start + b) * l.beats + i * step, step * 1.6, notes[p % n] + 12 * (p // n), v + accent, gain, **k)


def hold(l, voice, bars, centre, n, v=0.5, gain=1.0, start=0, every=1, **k):
    """Long chords. The same harmony in a row is held, not struck again."""
    b = 0
    while b < len(bars):
        m = 1
        while b + m < len(bars) and bars[b + m] == bars[b] and m < 2:
            m += 1
        for i, note_ in enumerate(near(bars[b][1], centre, n)):
            l.play(voice, (start + b) * l.beats, m * l.beats * 0.98, note_, v, gain, pan=(i / max(1, n - 1) - 0.5) * 0.5, **k)
        b += m


def roots(l, voice, bars, rhythm, low_=36, v=0.6, gain=1.0, start=0, **k):
    """rhythm: (beat, length, 0 root / 7 fifth / 12 octave, strength)."""
    for b, (root, tones) in enumerate(bars):
        base = low_ + (root - low_) % 12
        for at, length, up, s in rhythm:
            if up == 7 and (root + 7) % 12 not in tones:
                up = 12
            l.play(voice, (start + b) * l.beats + at, length, base + up, v * s, gain, **k)


def drums(l, drum, pattern, bars, start=0, step=None, gain=1.0, **k):
    """pattern: X strong, x normal, o soft, . nothing. A list of patterns is walked through bar by bar."""
    rows = [pattern] if isinstance(pattern, str) else pattern
    for b in range(bars):
        row = rows[b % len(rows)].replace(" ", "")
        size = step or l.beats / len(row)
        for i, c in enumerate(row):
            if c != ".":
                l.hit(drum, (start + b) * l.beats + i * size, {"X": 1.0, "x": 0.7, "o": 0.4}[c], gain, **k)


def layers(bpm, bars, beats, seed):
    calm, fight, boss = Layer(bpm, bars, beats, seed), Layer(bpm, bars, beats, seed + 1), Layer(bpm, bars, beats, seed + 2)
    # the strings carry the fight: a phone cannot play much of the drums' depth
    fight.trim = {"taiko": 0.6, "dum": 0.55, "deep": 0.6, "bow": 2.3, "tek": 1.7, "shaker": 1.6, "clap": 1.6, "block": 1.7, "anvil": 1.4, "snare": 1.6, "zither": 1.6, "glasses": 1.6}
    boss.trim = {"taiko": 0.6, "growl": 0.7, "timpani": 0.6, "choir": 1.6, "horn": 1.5, "crash": 1.6, "swellcym": 1.6}
    return calm, fight, boss


# ═════════════ 1. Chimewick: a town of bells ═════════════


@song("chimewick", bpm=104)
def chimewick():
    A = "Dm Bb F C Dm Gm A A"
    B = "Dm Bb F C Gm Bb A Dm"
    C = "Bb C Dm Dm Gm C F A"
    bars = bars_of(A + " " + B + " " + C)
    tune = melody(
        """D5:1 A5:1 Bb5:.5 A5:.5 F5:1 | G5:1.5 F5:.5 D5:2 | C5:.5 F5:.5 A5:1 C6:1 A5:1 | G5:3 R:1
        | D5:1 A5:1 Bb5:.5 A5:.5 D6:1 | C6:.5 Bb5:.5 G5:1 D5:1 G5:1 | A5:1.5 G5:.5 E5:1 C#5:1 | E5:3 R:1
        | D5:1 A5:1 Bb5:.5 A5:.5 F5:1 | G5:.5 A5:.5 Bb5:.5 D6:.5 F6:1 D6:1 | C6:1.5 A5:.5 F5:1 A5:1 | G5:2 E5:1 C5:1
        | Bb5:1 D6:1 G5:1 Bb5:1 | A5:.5 Bb5:.5 F5:1 D5:1 F5:1 | E5:1 A5:1 C#6:1 E6:1 | D6:3 R:1
        | F5:.5 D5:.5 F5:.5 Bb5:.5 D6:2 | E6:.5 D6:.5 C6:1 G5:2 | F5:.5 E5:.5 F5:.5 A5:.5 D6:2 | C6:.5 A5:.5 F5:1 D5:2
        | G5:.5 A5:.5 Bb5:1 D6:1 G6:1 | E6:1.5 D6:.5 C6:1 E5:1 | A5:.5 C6:.5 F6:1 C6:1 A5:1 | C#6:1 E6:1 A5:2""",
        4,
    )
    calm, fight, boss = layers(104, 24, 4, 100)
    sing(calm, box, tune, 0.75, 0.9, send=0.4)
    sing(calm, strings, [n for n in tune if n[0] >= 64 or n[1] >= 1.5], 0.35, 0.28, up=-12, send=0.5)
    arp(calm, harp, bars, [0, 2, 3, 4, 3, 2, 1, 2], 57, 5, 0.5, 0.45, 0.42, pan=-0.3, send=0.35)
    hold(calm, pad, bars, 58, 3, 0.4, 0.34, send=0.4)
    roots(calm, deep, bars, [(0, 2, 0, 1), (2, 1.5, 7, 0.7)], 36, 0.55, 0.5, send=0.1)
    for b in range(0, 24, 4):
        calm.play(ring, b * 4, 4, number(["D4", "D4", "D4", "G4", "Bb3", "D4"][b // 4]), 0.4, 0.22, pan=0.4, send=0.6)

    drums(fight, dum, ["X.....x.x.....x.", "X.....x.x...x.x."], 24, gain=0.95)
    drums(fight, tek, ["....x..o....x.o.", "....x..o....x.oo"], 24, gain=0.4, pan=0.2)
    drums(fight, shaker, "x.ox.ox.x.ox.oxo", 24, gain=0.4, pan=-0.35)
    drums(fight, taiko, ["X...............", "................", "X.........x.....", "........x.x.x.xx"], 24, gain=0.6)
    arp(fight, bow, bars, [0, 0, 2, 0, 1, 0, 2, 1, 0, 0, 2, 0, 3, 2, 1, 2], 52, 4, 0.25, 0.6, 0.34, pan=0.12, send=0.2)
    roots(fight, deep, bars, [(0, 0.5, 0, 1), (0.75, 0.5, 0, 0.7), (1.5, 0.5, 12, 0.8), (2, 0.5, 0, 0.9), (2.75, 0.5, 7, 0.7), (3.5, 0.5, 12, 0.8)], 36, 0.8, 0.75, send=0.06)
    for b in range(24):
        if b % 2 == 1:
            fight.play(ring, b * 4 + 2, 1, near(bars[b][1], 74, 1)[0], 0.4, 0.14, pan=-0.5, send=0.4)

    hold(boss, choir, bars, 65, 3, 0.7, 0.42, send=0.5)
    low_line = [(b * 4, 3.8, 36 + (r_ - 36) % 12) for b, (r_, _) in enumerate(bars)]
    sing(boss, horn, low_line, 0.8, 0.55, send=0.35)
    sing(boss, horn, melody("D4:2 A4:2 | Bb4:4 | A4:2 F4:2 | G4:4 | D4:2 A4:2 | Bb4:2 D5:2 | C#5:4 | A4:4 |" * 2 + "Bb4:2 D5:2 | C5:4 | D5:2 A4:2 | F4:4 | G4:2 Bb4:2 | C5:4 | A4:2 C5:2 | C#5:4", 4), 0.7, 0.42, send=0.45, pan=-0.15)
    arp(boss, growl, bars, [0, None, 0, 0, None, 0, None, 0], 38, 1, 0.5, 0.75, 0.5, send=0.1)
    drums(boss, taiko, ["X..x..x.X..x..x.", "X..x..x.X.x.x.xx"], 24, gain=0.8)
    for b in range(0, 24, 4):
        boss.play(ring, b * 4, 4, 38, 0.9, 0.5, send=0.5)
        boss.hit(crash, b * 4, 0.7, 0.32, 0.3, 0.3)
        boss.hit(swellcym, b * 4 + 16 - 2 / boss.beat, 0.7, 0.3, -0.2, 0.3)
    return calm, fight, boss, 2.2, 0.6


# ═════════════ 2. Paperwood: a folded forest ═════════════


@song("paperwood", bpm=100)
def paperwood():
    bars = bars_of("Am F G Am Am F Em Am  Am F G Am Am F Em Am  F G Em Am F G Am E")
    tune = melody(
        """E5:1.5 D5:.5 C5:1 A4:1 | C5:1 D5:.5 C5:.5 A4:2 | G4:.5 A4:.5 B4:1 D5:1 B4:1 | C5:.5 D5:.5 A4:3
        | A4:.5 C5:.5 E5:1 A5:1.5 G5:.5 | E5:1 D5:1 C5:2 | D5:.5 E5:.5 G5:1 E5:1 B4:1 | A4:3 R:1
        | E5:.5 G5:.5 A5:1 G5:.5 E5:.5 D5:1 | C5:.5 D5:.5 F5:1 E5:1 C5:1 | D5:1 G5:1 B5:1 A5:.5 G5:.5 | A5:3 R:1
        | C6:1 B5:.5 A5:.5 E5:1 A5:1 | G5:.5 F5:.5 E5:.5 D5:.5 C5:2 | B4:.5 D5:.5 E5:1 G5:1 D5:1 | E5:1 C5:1 A4:2
        | A4:1 C5:1 F5:1.5 E5:.5 | D5:1 B4:1 G4:2 | B4:1 E5:1 G5:2 | A5:1 E5:1 C5:2
        | F5:.5 E5:.5 C5:1 A4:1 C5:1 | D5:.5 E5:.5 G5:1 D5:1 B4:1 | C5:1 E5:1 A5:1 C6:1 | B5:1.5 G#5:.5 E5:2""",
        4,
    )
    calm, fight, boss = layers(100, 24, 4, 200)
    first, second, third = [n for n in tune if n[0] < 32], [n for n in tune if 32 <= n[0] < 64], [n for n in tune if n[0] >= 64]
    sing(calm, flute, first + third, 0.6, 0.62, send=0.45, pan=0.1)
    sing(calm, zither, second, 0.8, 1.15, send=0.35, pan=-0.1)
    sing(calm, flute, second, 0.3, 0.2, up=-12, send=0.5, pan=0.2)
    sing(calm, zither, third, 0.5, 0.3, up=-12, late=0.02, send=0.3, pan=-0.2)
    arp(calm, zither, bars, [0, None, 2, 3, None, 2, 1, None], 57, 4, 0.5, 0.4, 0.36, pan=-0.35, send=0.3)
    arp(calm, marimba, bars, [None, 1, None, None, 2, None, None, 3], 62, 4, 0.5, 0.4, 0.3, pan=0.4, send=0.3)
    hold(calm, pad, bars, 57, 3, 0.35, 0.3, send=0.4)
    roots(calm, deep, bars, [(0, 1.5, 0, 1), (2.5, 1, 7, 0.7)], 33, 0.5, 0.45, send=0.1)
    drums(calm, block, ["............o...", "......o.....o.o."], 24, gain=0.16, pan=0.5, send=0.35)

    drums(fight, taiko, ["X.....x...x.....", "X.....x...x.x.x."], 24, gain=0.8)
    drums(fight, tek, "..x.x..xx.x.x.xo", 24, gain=0.34, pan=-0.2)
    drums(fight, block, ["x..x..x...x.x...", "x..x..x...x.xx.x"], 24, gain=0.36, pan=0.35, send=0.2)
    drums(fight, shaker, "o.x.o.x.o.x.o.xx", 24, gain=0.4, pan=-0.4)
    arp(fight, bow, bars, [0, 2, 1, 2, 0, 2, 1, 3, 0, 2, 1, 2, 3, 2, 1, 2], 57, 4, 0.25, 0.55, 0.3, pan=-0.12, send=0.2)
    roots(fight, deep, bars, [(0, 0.5, 0, 1), (1.5, 0.5, 0, 0.8), (2.5, 0.5, 7, 0.8), (3, 0.5, 12, 0.8)], 33, 0.85, 0.75, send=0.06)
    for b in range(3, 24, 4):
        for i, n in enumerate(near(bars[b][1], 76, 4)):
            fight.play(zither, b * 4 + 2 + i * 0.25, 0.5, n, 0.8, 0.34, pan=0.3, send=0.3)

    hold(boss, choir, bars, 64, 3, 0.65, 0.4, send=0.5, vowel="o")
    sing(boss, horn, melody("A3:2 E4:2 | F4:4 | D4:2 G4:2 | E4:4 | A3:2 E4:2 | F4:2 C4:2 | B3:2 E4:2 | A3:4 |" * 2 + "F4:2 A4:2 | G4:4 | E4:2 G4:2 | A4:4 | F4:2 C5:2 | B4:4 | A4:2 C5:2 | B4:4", 4), 0.75, 0.5, send=0.4)
    sing(boss, horn, [(b * 4, 3.8, 33 + (r_ - 33) % 12) for b, (r_, _) in enumerate(bars)], 0.75, 0.42, send=0.3)
    arp(boss, growl, bars, [0, 0, None, 0, None, 0, 0, None], 33, 1, 0.5, 0.75, 0.5, send=0.1)
    drums(boss, taiko, ["X.xxX.x.X.xxX.x.", "X.xxX.x.X.xxXxxx"], 24, gain=0.7)
    for b in range(0, 24, 8):
        boss.hit(crash, b * 4, 0.8, 0.32, 0.3, 0.3)
    for b in range(4, 25, 4):
        boss.hit(swellcym, b * 4 - 2 / boss.beat, 0.6, 0.28, -0.2, 0.3)
    return calm, fight, boss, 1.9, 0.55


# ═════════════ 3. Kiln Deep: glass and fire under the hill ═════════════


@song("kilnDeep", bpm=112)
def kiln_deep():
    bars = bars_of("Em F Em Dm Em F Am B  Em F G Dm Am F B Em  Am G F Em Am Dm F B")
    tune = melody(
        """E5:.5 R:.5 B4:.5 E5:.5 G5:.5 E5:.5 F5:1 | F5:.5 R:.5 C5:.5 F5:.5 A5:1 G5:1 | G5:.5 F5:.5 E5:1 B4:1 D5:1 | F5:1.5 E5:.5 D5:2
        | E5:.5 R:.5 B4:.5 E5:.5 G5:.5 B5:.5 E6:1 | C6:.5 A5:.5 F5:1 A5:1 C6:1 | B5:.5 A5:.5 E5:1 C5:1 E5:1 | D#5:1.5 F#5:.5 B5:2
        | E5:1 B5:1 C6:.5 B5:.5 G5:1 | A5:.5 G5:.5 F5:1 C5:2 | D5:.5 G5:.5 B5:1 D6:1 B5:1 | A5:1 F5:1 D5:2
        | C6:1 B5:.5 A5:.5 E5:1 A5:1 | F5:.5 A5:.5 C6:1 F5:2 | F#5:1 B5:1 D#6:1 B5:1 | E5:3 R:1
        | A5:1.5 B5:.5 C6:1 E5:1 | G5:1 B5:1 D5:2 | F5:.5 G5:.5 A5:1 C6:1 A5:1 | G5:1 E5:1 B4:2
        | A4:.5 C5:.5 E5:1 A5:1 C6:1 | D6:1.5 C6:.5 A5:1 F5:1 | C6:1 A5:1 F5:1 A5:1 | B5:1 F#5:1 D#5:2""",
        4,
    )
    calm, fight, boss = layers(112, 24, 4, 300)
    sing(calm, glasses, tune, 0.75, 0.75, send=0.4)
    sing(calm, marimba, tune, 0.5, 0.4, up=-12, send=0.25, pan=0.15)
    arp(calm, marimba, bars, [0, None, 1, 2, None, 1, 3, None], 52, 4, 0.5, 0.45, 0.46, pan=-0.3, send=0.25)
    hold(calm, pad, bars, 55, 3, 0.45, 0.36, send=0.35)
    roots(calm, deep, bars, [(0, 1, 0, 1), (1.5, 0.5, 0, 0.6), (2.5, 1, 7, 0.7)], 28, 0.55, 0.55, send=0.08)
    drums(calm, anvil, ["................", "............o..."], 24, gain=0.09, pan=0.5, send=0.5)

    drums(fight, taiko, ["X..x..x.X..x....", "X..x..x.X..xx.x."], 24, gain=0.85)
    drums(fight, anvil, ["....X.......X...", "....X.......X.o."], 24, gain=0.24, pan=0.3, send=0.2)
    drums(fight, tek, "..o.x.oo..o.x.oo", 24, gain=0.34, pan=-0.2)
    drums(fight, shaker, "xoxoxoxoxoxoxoxo", 24, gain=0.36, pan=-0.4)
    arp(fight, bow, bars, [0, 0, 1, 0, 0, 2, 0, 1, 0, 0, 1, 0, 3, 2, 1, 0], 47, 4, 0.25, 0.7, 0.36, pan=0.1, send=0.15)
    roots(fight, deep, bars, [(0, 0.5, 0, 1), (0.75, 0.4, 0, 0.8), (1.5, 0.5, 0, 0.9), (2.5, 0.5, 12, 0.8), (3, 0.5, 0, 0.8), (3.5, 0.5, 7, 0.8)], 28, 0.9, 0.8, send=0.05)

    hold(boss, choir, bars, 62, 3, 0.75, 0.42, send=0.5, vowel="o")
    sing(boss, horn, melody("E3:3 F3:1 | F3:4 | G3:3 E3:1 | D3:4 | E3:3 F3:1 | A3:4 | C4:2 A3:2 | B3:4 | E3:2 B3:2 | C4:4 | B3:2 G3:2 | A3:4 | E4:2 C4:2 | A3:4 | B3:2 D#4:2 | E4:4 | A3:2 C4:2 | B3:4 | A3:2 F3:2 | E3:4 | A3:2 E4:2 | F4:4 | C4:2 A3:2 | B3:4", 4), 0.85, 0.6, send=0.35)
    arp(boss, growl, bars, [0, 0, 0, None, 0, 0, None, 0], 28, 1, 0.5, 0.85, 0.55, send=0.08)
    drums(boss, taiko, ["X.x.x.X.x.X.x.x.", "X.x.x.X.x.X.xxxx"], 24, gain=0.75)
    drums(boss, anvil, "X.......X.......", 24, gain=0.24, pan=-0.35, send=0.35)
    for b in range(0, 24, 4):
        boss.play(timpani, b * 4, 1, number("E2"), 0.9, 0.6, send=0.25)
        boss.hit(crash, b * 4, 0.7, 0.3, 0.3, 0.3)
        boss.hit(swellcym, b * 4 + 16 - 2 / boss.beat, 0.7, 0.3, -0.2, 0.3)
    return calm, fight, boss, 1.7, 0.4


# ═════════════ 4. Saltstair Harbor: a shanty in six ═════════════


@song("saltstair", bpm=276)
def saltstair():
    A, A2, B = "G G F C G Em D G", "G G F C G Em D G", "C G F C Em C D D"
    bars = bars_of(" ".join([A, A2, B, A2]))
    one = """D5:2 B4:1 D5:2 G5:1 | B5:3 G5:3 | A5:2 F5:1 A5:2 C6:1 | G5:3 E5:3 | D5:2 B4:1 D5:2 G5:1 | B5:2 A5:1 G5:2 E5:1 | F#5:2 E5:1 D5:2 F#5:1 | G5:5 R:1 |"""
    two = """G5:1 A5:1 B5:1 D6:2 B5:1 | G5:3 D5:3 | C6:1 B5:1 A5:1 F5:2 A5:1 | G5:2 E5:1 C5:3 | B4:1 C5:1 D5:1 G5:2 B5:1 | E6:2 D6:1 B5:2 G5:1 | A5:2 F#5:1 D5:2 A5:1 | G5:5 R:1 |"""
    three = """E5:2 G5:1 C6:3 | D6:2 B5:1 G5:3 | A5:2 C6:1 F5:3 | G5:2 E5:1 C5:3 | E5:2 G5:1 B5:3 | C6:2 B5:1 G5:3 | A5:2 B5:1 A5:2 F#5:1 | D5:5 R:1 |"""
    tune = melody(one + two + three + two, 6)
    calm, fight, boss = layers(276, 32, 6, 400)
    half = 96
    sing(calm, pipe, [n for n in tune if n[0] < half], 0.6, 0.42, send=0.4, pan=0.15)
    sing(calm, reeds, [n for n in tune if n[0] >= half], 0.6, 0.62, send=0.25, pan=-0.05)
    sing(calm, pipe, [n for n in tune if n[0] >= 144], 0.55, 0.28, send=0.4, pan=0.3)
    arp(calm, lute, bars, [0, 2, 3, 1, 2, 3], 55, 4, 1, 0.5, 0.5, pan=-0.35, send=0.25)
    arp(calm, reeds, bars, [None, 1, 2, None, 1, 2], 60, 3, 1, 0.35, 0.16, pan=0.35, send=0.2)
    roots(calm, deep, bars, [(0, 2.5, 0, 1), (3, 2.5, 7, 0.8)], 31, 0.55, 0.55, send=0.08)
    hold(calm, pad, bars, 57, 3, 0.3, 0.22, send=0.4)

    drums(fight, dum, ["X..x..", "X..x.x"], 32, gain=1.0)
    drums(fight, clap, ["...x..", "...x.."], 32, gain=0.4, pan=0.2, send=0.25)
    drums(fight, tek, ["..o.oo", "o.o.ox"], 32, gain=0.4, pan=-0.25)
    drums(fight, shaker, "xoxxox", 32, gain=0.38, pan=0.4)
    drums(fight, taiko, ["X.....", "......", "X.....", "...x.x"], 32, gain=0.55)
    arp(fight, bow, bars, [0, 1, 2, 3, 2, 1], 55, 4, 1, 0.65, 0.42, pan=-0.1, send=0.18)
    roots(fight, deep, bars, [(0, 1, 0, 1), (2, 1, 0, 0.6), (3, 1, 7, 0.9), (5, 1, 12, 0.7)], 31, 0.85, 0.75, send=0.05)

    hold(boss, choir, bars, 59, 3, 0.7, 0.44, send=0.45, vowel="o")
    line = "G3:3 D4:3 | G4:6 | F4:3 C4:3 | E4:6 | D4:3 G4:3 | E4:6 | D4:3 F#4:3 | G4:6 |"
    sing(boss, horn, melody(line * 2 + "E4:3 G4:3 | D4:6 | C4:3 F4:3 | E4:6 | G4:3 E4:3 | C4:6 | D4:3 F#4:3 | A4:6 |" + line, 6), 0.8, 0.5, send=0.35)
    arp(boss, growl, bars, [0, None, 0, 0, None, 0], 31, 1, 1, 0.8, 0.5, send=0.08)
    drums(boss, taiko, ["X.xX.x", "X.xXxx"], 32, gain=0.75)
    for b in range(0, 32, 4):
        boss.hit(crash, b * 6, 0.7 if b % 8 == 0 else 0.4, 0.3, 0.3, 0.3)
        boss.hit(swellcym, b * 6 + 24 - 2 / boss.beat, 0.6, 0.28, -0.2, 0.3)
    return calm, fight, boss, 1.6, 0.55


# ═════════════ 5. Kite Reach: high wind ═════════════


@song("kiteReach", bpm=132)
def kite_reach():
    A, A2, B = "Em C G D Em C Am B", "Em C G D Am C D Em", "C D Em G C D B B"
    bars = bars_of(" ".join([A, A2, B, A2]))
    one = "B5:3 E6:1 | E6:2 D6:1 C6:1 | B5:3 D6:1 | A5:3 F#5:1 | G5:2 B5:1 E6:1 | G6:3 E6:1 | C6:1.5 B5:.5 A5:1 E5:1 | F#5:2 D#5:1 B4:1 |"
    two = "E5:.5 F#5:.5 G5:1 B5:2 | C6:1 B5:.5 G5:.5 E5:2 | D5:.5 G5:.5 B5:1 D6:2 | F#6:1 E6:.5 D6:.5 A5:2 | C6:1 E6:1 A5:1 C6:1 | B5:.5 C6:.5 G5:1 E6:2 | D6:1 F#6:1 A5:1 D6:1 | E6:4 |"
    three = "E6:1.5 D6:.5 C6:1 G5:1 | F#5:1 A5:1 D6:2 | G6:1.5 F#6:.5 E6:1 B5:1 | D6:3 B5:1 | C6:1 E6:1 G6:1 E6:1 | F#6:1.5 E6:.5 D6:1 A5:1 | B5:1 D#6:1 F#6:1 D#6:1 | B5:3 R:1 |"
    tune = melody(one + two + three + two, 4)
    calm, fight, boss = layers(132, 32, 4, 500)
    sing(calm, flute, [n for n in tune if n[0] < 96], 0.65, 0.5, send=0.5, pan=0.1)
    sing(calm, strings, [n for n in tune if n[0] >= 32], 0.5, 0.4, up=-12, send=0.45, pan=-0.1)
    sing(calm, pipe, [n for n in tune if n[0] >= 96], 0.55, 0.36, send=0.45, pan=0.15)
    arp(calm, harp, bars, [0, 2, 4, 5, 6, 5, 4, 2], 59, 5, 0.5, 0.5, 0.46, pan=-0.3, send=0.35)
    hold(calm, pad, bars, 59, 3, 0.45, 0.34, send=0.45)
    roots(calm, deep, bars, [(0, 3, 0, 1), (3, 1, 7, 0.6)], 28, 0.5, 0.5, send=0.08)

    drums(fight, taiko, ["X.......x.......", "X.....x.x...x..."], 32, gain=0.8)
    drums(fight, snare, ["....x..o....x.oo", "....x..o..o.x.xo"], 32, gain=0.3, pan=0.1, send=0.2)
    drums(fight, shaker, "x.o.x.o.x.o.x.oo", 32, gain=0.45, pan=-0.4)
    drums(fight, dum, "X..x..x.X..x..x.", 32, gain=0.6)
    arp(fight, bow, bars, [0, 1, 2, 3, 2, 1, 0, 1, 2, 3, 4, 3, 2, 1, 2, 1], 59, 5, 0.25, 0.6, 0.32, pan=0.15, send=0.2)
    roots(fight, deep, bars, [(k * 0.5, 0.4, 12 if k in (3, 7) else 0, 1 if k % 4 == 0 else 0.7) for k in range(8)], 28, 0.85, 0.7, send=0.05)

    hold(boss, choir, bars, 66, 3, 0.7, 0.4, send=0.5)
    line = "E4:3 B4:1 | C5:4 | B4:3 G4:1 | A4:4 |"
    sing(boss, horn, melody(line + "G4:3 B4:1 | E5:4 | C5:2 A4:2 | B4:4 |" + line + "C5:2 E5:2 | G4:4 | A4:2 D5:2 | E5:4 | G4:2 E4:2 | A4:4 | B4:2 E4:2 | D5:4 | E5:2 C5:2 | D5:4 | B4:2 D#5:2 | F#5:4 |" + line + "C5:2 E5:2 | G4:4 | A4:2 D5:2 | E5:4", 4), 0.8, 0.48, send=0.4)
    arp(boss, growl, bars, [0, 0, None, 0, 0, None, 0, 0], 28, 1, 0.5, 0.8, 0.5, send=0.08)
    drums(boss, taiko, ["X..x..X...x.X...", "X..x..X...x.Xxxx"], 32, gain=0.75)
    for b in range(0, 32, 4):
        boss.play(timpani, b * 4, 1, number("E2"), 0.8, 0.5, send=0.25)
        boss.hit(crash, b * 4, 0.7 if b % 8 == 0 else 0.4, 0.3, 0.3, 0.3)
        boss.hit(swellcym, b * 4 + 16 - 2 / boss.beat, 0.6, 0.28, -0.2, 0.3)
    return calm, fight, boss, 2.3, 0.65


# ═════════════ 6. Mirrorwinter: a frozen lake at night ═════════════


@song("mirrorwinter", bpm=88)
def mirrorwinter():
    bars = bars_of("Bm G D A Bm Em F#m F#  Bm G Em A D G F# Bm  G A Bm D G Em F# F#")
    tune = melody(
        """F#5:1 B5:1 C#6:.5 D6:1.5 | B5:2 G5:1 D5:1 | A5:1 D6:1 F#6:1.5 E6:.5 | C#6:3 A5:1
        | B5:1 D6:1 F#6:1 B6:1 | G6:1.5 E6:.5 B5:2 | A5:1 C#6:1 F#5:2 | A#5:1 C#6:1 F#6:2
        | D6:1.5 C#6:.5 B5:1 F#5:1 | G5:1 B5:1 D6:2 | E6:1 G6:1 B5:1 E6:1 | C#6:1.5 B5:.5 A5:2
        | F#5:.5 A5:.5 D6:1 F#6:2 | G6:1 F#6:.5 D6:.5 B5:2 | C#6:1 A#5:1 F#5:1 C#6:1 | B5:4
        | D6:2 B5:1 G5:1 | E6:2 C#6:1 A5:1 | F#6:2 D6:1 B5:1 | A6:1.5 F#6:.5 D6:2
        | B5:1 D6:1 G6:1 F#6:1 | E6:1.5 D6:.5 B5:1 G5:1 | F#5:1 A#5:1 C#6:1 E6:1 | F#6:3 R:1""",
        4,
    )
    calm, fight, boss = layers(88, 24, 4, 600)
    sing(calm, celesta, tune, 0.7, 0.8, send=0.5, pan=0.1)
    sing(calm, flute, [n for n in tune if n[0] >= 64], 0.4, 0.26, up=-12, send=0.6, pan=-0.2)
    hold(calm, choir, bars, 62, 3, 0.4, 0.22, send=0.6, vowel="u")
    hold(calm, pad, bars, 57, 3, 0.4, 0.3, send=0.5)
    arp(calm, harp, bars, [0, 2, 3, 4, 5, 4, 3, 2], 57, 5, 0.5, 0.35, 0.4, pan=-0.3, send=0.45)
    roots(calm, deep, bars, [(0, 3.5, 0, 1)], 30, 0.5, 0.5, send=0.12)
    for b in range(24):
        calm.play(glasses, b * 4 + 3.5, 1, near(bars[b][1], 88, 1)[0], 0.3, 0.14, pan=0.5 if b % 2 else -0.5, send=0.7)

    drums(fight, taiko, ["X.......x..x....", "X.......x..x..xx"], 24, gain=0.85)
    drums(fight, dum, "X..x..X...x.x...", 24, gain=0.6)
    drums(fight, tek, ["..o...x...o...xo", "..o...x...o.o.xo"], 24, gain=0.4, pan=0.2, send=0.3)
    drums(fight, shaker, "xoxoxoxoxoxoxoxo", 24, gain=0.4, pan=-0.4)
    arp(fight, bow, bars, [0, 2, 1, 2, 3, 2, 1, 2, 0, 2, 1, 2, 4, 3, 2, 1], 57, 5, 0.25, 0.55, 0.34, pan=-0.12, send=0.25)
    arp(fight, glasses, bars, [None, 3, None, 4, None, 3, None, 5], 74, 5, 0.5, 0.4, 0.16, pan=0.4, send=0.4)
    roots(fight, deep, bars, [(0, 0.5, 0, 1), (0.75, 0.5, 0, 0.7), (1.5, 0.5, 7, 0.8), (2, 0.5, 0, 0.9), (3, 0.5, 12, 0.8), (3.5, 0.5, 7, 0.7)], 30, 0.85, 0.75, send=0.06)

    hold(boss, choir, bars, 66, 4, 0.8, 0.42, send=0.6)
    sing(boss, horn, melody("B3:2 F#4:2 | G4:4 | F#4:2 D4:2 | E4:4 | B3:2 F#4:2 | G4:2 B4:2 | A4:4 | A#4:4 | B3:2 F#4:2 | G4:4 | E4:2 G4:2 | A4:4 | F#4:2 A4:2 | B4:4 | A#4:2 C#5:2 | B4:4 | G4:2 B4:2 | A4:4 | B4:2 F#4:2 | A4:4 | G4:2 D5:2 | E4:4 | F#4:2 A#4:2 | C#5:4", 4), 0.8, 0.5, send=0.45)
    sing(boss, strings, [(b * 4, 3.9, 42 + (r_ - 42) % 12) for b, (r_, _) in enumerate(bars)], 0.8, 0.5, send=0.35)
    arp(boss, growl, bars, [0, None, 0, None, 0, 0, None, 0], 30, 1, 0.5, 0.8, 0.5, send=0.1)
    drums(boss, taiko, ["X..x..x.X..x..x.", "X..x..x.X.xxX.xx"], 24, gain=0.75)
    for b in range(0, 24, 4):
        boss.play(ring, b * 4, 4, number("B2"), 0.9, 0.42, send=0.6)
        boss.hit(crash, b * 4, 0.6, 0.3, 0.3, 0.4)
        boss.hit(swellcym, b * 4 + 16 - 2 / boss.beat, 0.7, 0.3, -0.2, 0.4)
    return calm, fight, boss, 3.0, 0.85


# ═════════════ the city inside the open book ═════════════


@song("city", bpm=100)
def city():
    A, A2, B = "Fmaj7 Dm7 Gm7 C7 Am7 Dm7 Gm7 C7", "Fmaj7 Dm7 Gm7 C7 Am7 Dm7 C7 F", "Bb Am7 Gm7 F Bb C Dm7 C7"
    bars = bars_of(" ".join([A, A2, B, A2]))
    one = "C5:1 G5:1 A5:1 | F5:2 E5:1 | D5:1 Bb4:1 D5:1 | C5:2 G4:1 | E5:1 G5:1 A5:1 | F5:2 D5:1 | Bb5:1 A5:1 G5:1 | E5:3 |"
    two = "A5:1.5 G5:.5 F5:1 | D5:1 F5:1 A5:1 | G5:1.5 F5:.5 D5:1 | E5:1 C5:1 Bb4:1 | C5:1 E5:1 G5:1 | A5:2 F5:1 | D5:.5 E5:.5 G5:1 Bb5:1 | F5:3 |"
    three = "D6:1.5 C6:.5 Bb5:1 | C6:2 A5:1 | Bb5:1.5 A5:.5 G5:1 | A5:2 F5:1 | D5:1 F5:1 Bb5:1 | G5:1 C6:1 E6:1 | F6:2 D6:1 | C6:1 Bb5:1 G5:1 |"
    tune = melody(one + two + three + two, 3)
    l = Layer(100, 32, 3, 700)
    sing(l, celesta, [n for n in tune if n[0] < 48], 0.6, 0.72, send=0.4, pan=0.1)
    sing(l, flute, [n for n in tune if n[0] >= 48], 0.55, 0.52, send=0.45, pan=-0.08)
    sing(l, box, [n for n in tune if n[0] >= 72], 0.5, 0.4, up=12, send=0.45, pan=0.25)
    arp(l, lute, bars, [None, 1, 2, None, 3, 2], 60, 4, 0.5, 0.4, 0.36, pan=-0.35, send=0.25)
    arp(l, harp, bars, [0, None, 3, None, 4, None], 55, 5, 0.5, 0.4, 0.4, pan=0.3, send=0.35)
    hold(l, strings, bars, 60, 3, 0.3, 0.2, send=0.45)
    hold(l, pad, bars, 55, 3, 0.35, 0.26, send=0.4)
    roots(l, deep, bars, [(0, 1.4, 0, 1), (2, 0.8, 7, 0.55)], 36, 0.6, 0.6, send=0.08)
    drums(l, tek, ["..o.o.", "..o..o"], 32, gain=0.12, pan=0.3, send=0.3)
    drums(l, shaker, "o.xo.x", 32, gain=0.16, pan=-0.3, send=0.2)
    return l, None, None, 2.0, 0.55


# ═════════════ the Endless Library ═════════════


@song("library", bpm=72)
def library():
    bars = bars_of("Dadd9 E Dadd9 E Bm7 A Gmaj7 A")
    l = Layer(72, 8, 4, 800)
    hold(l, choir, bars, 60, 3, 0.45, 0.3, send=0.7, vowel="u")
    hold(l, pad, bars, 54, 4, 0.5, 0.42, send=0.6)
    arp(l, celesta, bars, [0, None, 2, None, 4, None, 3, None], 69, 5, 0.5, 0.45, 0.34, pan=0.3, send=0.6)
    sing(l, box, melody("D5:1 A5:1 B5:.5 A5:1.5 | G#5:2 E5:2 | D5:1 A5:1 B5:.5 D6:1.5 | E6:3 R:1 | D6:1.5 B5:.5 F#5:2 | E5:1 A5:1 C#6:2 | B5:1.5 A5:.5 F#5:2 | E5:3 R:1", 4), 0.6, 0.62, send=0.55)
    roots(l, deep, bars, [(0, 3.5, 0, 1)], 38, 0.45, 0.5, send=0.2)
    return l, None, None, 3.4, 0.7


@song("libraryBright", bpm=92)
def library_bright():
    bars = bars_of("D A Bm G D A G A")
    l = Layer(92, 8, 4, 820)
    sing(l, horn, melody("D4:1 A4:1 B4:.5 A4:1.5 | E5:3 C#5:1 | D5:1.5 C#5:.5 B4:2 | D5:2 B4:2 | D4:1 A4:1 B4:.5 D5:1.5 | E5:2 A4:2 | G4:1 B4:1 D5:2 | C#5:4", 4), 0.8, 0.6, send=0.45)
    hold(l, choir, bars, 66, 4, 0.75, 0.42, send=0.6)
    hold(l, strings, bars, 57, 4, 0.7, 0.36, send=0.4)
    arp(l, harp, bars, [0, 1, 2, 3, 4, 5, 6, 7, 8, 7, 6, 5, 4, 3, 2, 1], 62, 5, 0.25, 0.6, 0.4, pan=-0.3, send=0.45)
    arp(l, celesta, bars, [None, 4, None, 3, None, 5, None, 4], 78, 5, 0.5, 0.5, 0.26, pan=0.4, send=0.5)
    roots(l, deep, bars, [(0, 1.5, 0, 1), (2, 1.5, 12, 0.8)], 38, 0.8, 0.7, send=0.1)
    drums(l, taiko, ["X.......x.......", "X.......x...x.xx"], 8, gain=0.7)
    for b in (0, 4):
        l.hit(crash, b * 4, 0.7, 0.34, 0.3, 0.4)
        l.hit(swellcym, b * 4 + 16 - 2 / l.beat, 0.7, 0.32, -0.2, 0.4)
    return l, None, None, 2.8, 0.8


@song("libraryBurning", bpm=92)
def library_burning():
    bars = bars_of("Dm Bb Gm A Dm F Bb A")
    l = Layer(92, 8, 4, 840)
    sing(l, horn, melody("D3:1 A3:1 Bb3:.5 A3:1.5 | F4:3 D4:1 | Bb3:1.5 A3:.5 G3:2 | C#4:4 | D3:1 A3:1 Bb3:.5 D4:1.5 | C4:2 A3:2 | Bb3:1 D4:1 F4:2 | E4:4", 4), 0.95, 0.72, send=0.4)
    hold(l, choir, bars, 62, 4, 0.8, 0.44, send=0.6, vowel="o")
    arp(l, bow, bars, [0, 0, 1, 0, 2, 0, 1, 0, 0, 0, 1, 0, 3, 2, 1, 0], 50, 4, 0.25, 0.8, 0.4, pan=0.1, send=0.2)
    arp(l, growl, bars, [0, None, 0, 0, None, 0, 0, None], 38, 1, 0.5, 0.85, 0.55, send=0.1)
    drums(l, taiko, ["X..x..x.X..x..x.", "X..x..x.X.x.xxxx"], 8, gain=0.85)
    for b in (0, 4):
        l.play(ring, b * 4, 4, 38, 0.9, 0.5, send=0.5)
        l.hit(crash, b * 4, 0.8, 0.34, 0.3, 0.4)
        l.hit(swellcym, b * 4 + 16 - 2 / l.beat, 0.8, 0.34, -0.2, 0.4)
    return l, None, None, 2.6, 0.45


# ═════════════ making and packing ═════════════

LOUD = {"calm": -21.0, "fight": -18.5, "boss": -18.5}
BALANCE = {"calm": (-20, -5.5, -2.3, -13, -27), "fight": (-15, -4.5, -3.2, -11, -22), "boss": (-15, -4.5, -2.8, -12, -24)}
MARGIN = 0.6  # seconds of the loop repeated before and after it, so a player that is a hair late never hears a gap
FILES = [["city", "chimewick", "library", "libraryBright"], ["paperwood", "kilnDeep"], ["saltstair", "mirrorwinter", "libraryBurning"], ["kiteReach"]]


def make(name):
    fn, info = SONGS[name]
    *parts, life, bright = fn()
    os.makedirs("out/music", exist_ok=True)
    found = {}
    for mood, l in zip(("calm", "fight", "boss"), parts):
        if l is not None:
            show = name in ("libraryBright", "libraryBurning")
            x = l.done(LOUD[mood] + (1.5 if show else 0), life, bright, balance=BALANCE["boss" if show else mood])
            np.save(f"out/music/{name}.{mood}.npy", x.astype(np.float32))
            found[mood] = len(x) / SR
    return name, found


def pack():
    from pack import save

    tracks = {}
    for i, names in enumerate(FILES):
        file = f"bpn-music-{i + 1}"
        parts, at = [np.zeros((count(0.3), 2))], 0.3
        for name in names:
            regions = {}
            for mood in ("calm", "fight", "boss"):
                path = f"out/music/{name}.{mood}.npy"
                if not os.path.exists(path):
                    continue
                x = np.load(path)
                m = count(MARGIN)
                edge = np.linspace(0, 1, count(0.05))[:, None]
                piece = np.concatenate([x[-m:], x, x[:m]])
                piece[: len(edge)] *= edge
                piece[-len(edge) :] *= edge[::-1]
                parts += [piece, np.zeros((count(0.2), 2))]
                regions[mood] = (round(at + MARGIN, 4), round(at + MARGIN + len(x) / SR, 4))
                at += (len(piece) + count(0.2)) / SR
            tracks[name] = {"file": file, "volume": 0.5, "place": not name.startswith("library"), "layers": regions}
        x = np.concatenate(parts)
        print(f"{file}: {len(x) / SR:.0f} s, {save(x, file):.1f} MB, {names}")
        assert len(x) / SR < 415, "Roblox takes at most seven minutes"
    json.dump(tracks, open("out/music.json", "w"), indent=1)


if __name__ == "__main__":
    start = time.time()
    only = sys.argv[1:] or list(SONGS)
    with ProcessPoolExecutor(4) as pool:
        for name, found in pool.map(make, only):
            print(name, {k: round(v, 2) for k, v in found.items()})
    print(f"made in {time.time() - start:.0f} s")
    if not sys.argv[1:]:
        pack()
