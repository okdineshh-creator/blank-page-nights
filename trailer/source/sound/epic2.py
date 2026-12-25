"""The grander music for the other five places. Same orchestra as epic.py and the same four notes: up a fifth, a step
higher and back. Goes into bpn-music-6 and bpn-music-7, together with the three songs of the summoning library."""
from epic import *


def organ(r, f, sec, v):
    """The pipes of a frozen cathedral."""
    rel = 0.35
    s = sec + rel
    t = clock(s)
    x = np.zeros((len(t), 2))
    for k, g in ((0.5, 0.5), (1, 1), (2, 0.75), (3, 0.3), (4, 0.42), (6, 0.16), (8, 0.2)):
        if f * k < 7000:
            for side in range(2):
                x[:, side] += g * np.sin(TAU * f * k * (1 + (side - 0.5) * 0.0016) * t + r.uniform(0, TAU))
    chiff = band(white(r, s), min(6000, f * 4), 1.2) * 0.25 * np.exp(-t / 0.03)
    return (x * 0.2 + chiff[:, None]) * shape(sec, 0.05, rel, 0.95)[:, None] * (0.7 + 0.3 * v)


def beats_of(notes, first, last):
    return [n for n in notes if first <= n[0] < last]


def ends(l, bars, beats, every, loud=1.0):
    """Cymbals and drums that lead from one part to the next."""
    for b in range(0, bars, every):
        l.hit(crash, b * beats, 0.8, 0.34 * loud, 0.3, 0.3)
        l.hit(swellcym, (b + every) * beats - 2 / l.beat, 0.7, 0.3 * loud, -0.2, 0.3)


def stabs(l, bars, beats, hits, centre=64, gain=0.26):
    """The crowd shouts the chord. hits: for each bar in turn (beat, strength)."""
    for b, (_, tones) in enumerate(bars):
        for at, strong in hits[b % len(hits)]:
            for i, k in enumerate(near(tones, centre, 3)):
                l.play(shout, b * beats + at, 0.4 * beats / 4, k, strong, gain, pan=(i - 1) * 0.35, send=0.4)


FIGHT = {"great": 0.7, "strings": 1.2, "horn": 1.2, "snare": 1.3}
BOSS = {"great": 0.45, "growl": 0.8, "brass": 1.5, "shout": 1.7, "choir": 1.45}  # the brass carries the tune, the choir stands behind it


# ═════════════ the Paperwood: a forest that remembers every word ═════════════


@song("paperwood2", bpm=132)
def paperwood2():
    bars = bars_of("Em Em C D Em G Am B  Em Em C D G D C B  C D G Em Am D B B  Em C Am Em Am Em F#dim B")
    n = len(bars)
    tune = melody(
        """E4:1 B4:2 | C5:1 B4:2 | E5:1.5 D5:.5 C5:1 | D5:2 A4:1 | G4:1 B4:1 E5:1 | D5:2 B4:1 | C5:1 E5:1 A4:1 | B4:2 D#5:1
        | E5:1 B5:2 | C6:1 B5:2 | G5:1.5 A5:.5 G5:1 | F#5:2 D5:1 | B5:1.5 A5:.5 G5:1 | A5:2 F#5:1 | E5:1 G5:1 C6:1 | B5:3
        | E6:2 D6:1 | C6:1 A5:1 F#5:1 | D6:2 B5:1 | G5:1 B5:1 E6:1 | C6:1.5 B5:.5 A5:1 | F#5:1 A5:1 D6:1 | B5:2 F#5:1 | D#5:1 F#5:1 B5:1
        | E5:1 B5:2 | C6:1 G5:2 | A5:1 E5:1 C5:1 | B4:1 E5:1 G5:1 | A5:1 C6:1 E6:1 | G6:1 E6:1 B5:1 | C6:1 A5:1 F#5:1 | B5:3""",
        3,
    )
    calm, fight, boss = layers(132, n, 3, 930)
    calm.trim = {"zither": 1.1, "harp": 1.15}
    fight.trim |= FIGHT
    boss.trim |= BOSS
    # calm: light between the trunks, one flute, one violin that answers
    sing(calm, flute, beats_of(tune, 0, 24), 0.55, 0.5, up=12, send=0.65, pan=0.1)
    sing(calm, fiddle, beats_of(tune, 24, 48), 0.55, 0.5, up=-12, send=0.6, pan=-0.12)
    sing(calm, flute, beats_of(tune, 48, 72), 0.5, 0.42, send=0.65, pan=0.1)
    sing(calm, fiddle, beats_of(tune, 72, 96), 0.55, 0.46, send=0.6, pan=-0.12)
    arp(calm, harp, bars, [0, 2, 4, 5, 4, 2], 57, 6, 0.5, 0.45, 0.42, pan=0.35, send=0.5)
    arp(calm, zither, bars, [None, None, None, 3, None, 4], 64, 5, 0.5, 0.35, 0.3, pan=-0.45, send=0.55)
    hold(calm, strings, bars, 54, 3, 0.4, 0.3, send=0.5, attack=0.5)
    hold(calm, choir, bars[16:24], 64, 3, 0.4, 0.3, start=16, send=0.75, vowel="u")
    hold(calm, pad, bars, 52, 3, 0.4, 0.3, send=0.4)
    roots(calm, deep, bars, [(0, 2.4, 0, 1)], 28, 0.5, 0.5, send=0.12)
    drums(calm, great, ["X.....", "......", "....x.", "......"], n, gain=0.36, send=0.4)
    # fight: a hunt between the trees, three against two
    drums(fight, dum, ["X..x..X..x..", "X...x...x.x."], n, gain=0.85)
    drums(fight, snare, ["......X.....", "....x...X..o"], n, gain=0.42, pan=0.08, send=0.22)
    drums(fight, shaker, "x.oxo.x.oxo.", n, gain=0.36, pan=-0.4)
    drums(fight, tek, ["..o..x..o..x", "..o.x.o.x.o."], n, gain=0.3, pan=0.35)
    drums(fight, great, ["X...........", "........x...", "X...........", "....x...x.x."], n, gain=0.5, send=0.2)
    arp(fight, bow, bars, [0, 0, 2, 0, 0, 2, 1, 0, 2, 0, 3, 2], 52, 4, 0.25, 0.62, 0.36, pan=0.2, send=0.18)
    arp(fight, bow, bars[8:24], [0, None, 2, 1, None, 2, 3, None, 2, 1, None, 0], 64, 4, 0.25, 0.5, 0.2, start=8, pan=-0.35, send=0.22)
    sing(fight, strings, tune, 0.8, 0.52, send=0.35, attack=0.045, pan=-0.12)
    sing(fight, strings, beats_of(tune, 0, 24), 0.7, 0.34, up=12, send=0.4, attack=0.05, pan=0.2)
    sing(fight, horn, beats_of(tune, 24, 96), 0.85, 0.52, up=-12, send=0.35, pan=0.12)
    roots(fight, deep, bars, [(0, 0.6, 0, 1), (0.75, 0.6, 0, 0.7), (1.5, 0.6, 0, 0.95), (2.25, 0.6, 7, 0.8)], 28, 0.85, 0.78, send=0.05)
    ends(fight, n, 3, 8)
    run_(fight, strings, 45, "B4 C#5 D#5 E5 F#5 G5 A5 B5 C6 B5 A5 F#5", 0.25, 0.8, 0.3, send=0.35, attack=0.02, pan=0.2)
    run_(fight, strings, 93, "B4 C#5 D#5 E5 F#5 G5 A5 B5 A5 F#5 D#5 B4", 0.25, 0.8, 0.3, send=0.35, attack=0.02, pan=0.2)
    # boss: the oldest tree wakes
    hold(boss, choir, bars, 64, 4, 0.8, 0.42, send=0.5, vowel="o")
    hold(boss, choir, bars[16:], 71, 3, 0.75, 0.3, start=16, send=0.55)
    stabs(boss, bars, 3, [((0, 1), (1.5, 0.85)), ((0, 0.9), (1, 0.7), (2, 0.8))])
    arp(boss, growl, bars, [0, None, 0, 0, None, 0], 40, 1, 0.5, 0.85, 0.55, send=0.08)
    sing(boss, brass, [(b * 3, 2.7, 40 + (r_ - 40) % 12) for b, (r_, _) in enumerate(bars)], 0.8, 0.4, send=0.3)
    line = """B4:3 | E5:3 | G5:3 | F#5:3 | G5:3 | B5:3 | A5:3 | F#5:3 | B4:3 | E5:3 | G5:3 | A5:3 | B5:3 | A5:3 | G5:3 | F#5:1 A5:1 B5:1
        | C6:3 | A5:3 | B5:3 | G5:3 | E5:3 | F#5:3 | F#5:3 | D#5:1 F#5:1 B5:1 | E5:3 | E5:3 | C5:3 | B4:3 | E5:3 | G5:3 | A5:3 | F#5:1 A5:1 D#6:1"""
    sing(boss, brass, melody(line, 3), 0.8, 0.36, up=-12, send=0.4, pan=-0.15)
    drums(boss, great, ["X.....X...x.", "X...x...X.xx"], n, gain=0.7, send=0.15)
    drums(boss, taiko, ["x.xX.xx.xX.x", "x.xxX.xxXxXX"], n, gain=0.42, pan=0.15)
    for b in range(0, n, 4):
        boss.play(ring, b * 3, 4, 40, 0.9, 0.42, send=0.5)
        boss.play(timpani, b * 3, 1, 40 + (bars[b][0] - 40) % 12 - 0, 0.9, 0.5, send=0.25)
    ends(boss, n, 3, 8, 0.9)
    return calm, fight, boss, 2.8, 0.5


# ═════════════ the Kiln Deep: the furnace under the mountain ═════════════


@song("kilnDeep2", bpm=126)
def kiln_deep2():
    bars = bars_of("Cm Cm Ab Db Cm Fm G G  Cm Cm Ab Db Ab Bb Cm G  Fm Cm Db Cm Ab Bb G G")
    n = len(bars)
    tune = melody(
        """C5:1 G5:1.5 Ab5:.5 G5:1 | Eb5:1.5 D5:.5 C5:2 | C5:.5 Eb5:.5 Ab5:2 G5:1 | F5:1.5 Eb5:.5 Db5:2
        | G5:1 C6:1.5 D6:.5 C6:1 | Ab5:1 F5:1 C6:1 Ab5:1 | B5:2 G5:1 D5:1 | G5:3 R:1
        | C6:1 G5:1.5 Ab5:.5 G5:1 | Eb6:1.5 D6:.5 C6:2 | C6:1 Ab5:1 Eb5:1 Ab5:1 | F5:1 Ab5:1 Db6:2
        | C6:1 Eb6:1.5 Db6:.5 C6:1 | Bb5:1 D6:1 F6:2 | Eb6:1.5 D6:.5 C6:1 G5:1 | B5:1 D6:1 G5:2
        | Ab5:2 C6:2 | G5:1.5 F5:.5 Eb5:1 G5:1 | F5:1 Ab5:1 Db6:1.5 C6:.5 | C6:3 G5:1
        | C6:1 Eb6:1 Ab5:2 | D6:1 F6:1 Bb5:2 | B5:1 D6:1 G6:2 | F6:1 D6:1 B5:1 G5:1""",
        4,
    )
    slow = melody(
        """C4:1 G4:3 | Eb4:4 | C4:1 Ab4:3 | F4:2 Db4:2 | G4:1 C5:3 | Ab4:2 F4:2 | B4:4 | G4:4
        | C5:1 G4:3 | Eb5:2 C5:2 | C5:2 Ab4:2 | F4:2 Db5:2 | C5:4 | Bb4:2 D5:2 | Eb5:2 C5:2 | B4:4
        | Ab4:4 | G4:2 Eb4:2 | F4:2 Ab4:2 | G4:4 | C5:2 Ab4:2 | D5:2 Bb4:2 | B4:2 D5:2 | G4:4""",
        4,
    )
    calm, fight, boss = layers(126, n, 4, 940)
    calm.trim = {"anvil": 1.0}
    fight.trim |= FIGHT | {"anvil": 1.2}
    boss.trim |= BOSS
    # calm: a horn far below, machines that breathe, one hammer
    sing(calm, horn, beats_of(slow, 0, 32), 0.5, 0.46, send=0.7, pan=-0.2)
    sing(calm, fiddle, beats_of(slow, 32, 64), 0.6, 0.52, send=0.6, pan=0.1)
    sing(calm, horn, beats_of(slow, 64, 96), 0.55, 0.42, send=0.7, pan=-0.2)
    arp(calm, bow, bars, [0, None, 0, None, 1, None, 0, None], 43, 3, 0.5, 0.45, 0.2, pan=0.3, send=0.35)
    arp(calm, harp, bars, [None, None, 2, None, None, 4, None, 3], 58, 5, 0.5, 0.4, 0.34, pan=0.4, send=0.55)
    hold(calm, strings, bars, 51, 3, 0.4, 0.34, send=0.5, attack=0.6)
    hold(calm, pad, bars, 48, 3, 0.4, 0.32, send=0.4)
    hold(calm, choir, bars[16:], 58, 3, 0.4, 0.3, start=16, send=0.75, vowel="u")
    roots(calm, deep, bars, [(0, 1.5, 0, 1), (2.5, 1, 0, 0.6)], 24, 0.5, 0.55, send=0.12)
    drums(calm, anvil, ["................", "........o.......", "................", "........o...o..."], n, gain=0.11, pan=0.45, send=0.8)
    drums(calm, great, ["X...............", "..........x....."], n, gain=0.4, send=0.35)
    # fight: the hammers fall
    drums(fight, dum, ["X.....X.X.....x.", "X.....X.X..x..x."], n, gain=0.85)
    drums(fight, anvil, ["....X.......X...", "....X.......X.o."], n, gain=0.24, pan=0.3, send=0.25)
    drums(fight, snare, ["....X.......X...", "....X.......X.xx"], n, gain=0.42, pan=-0.05, send=0.2)
    drums(fight, tek, "..o.x.oo..o.x.oo", n, gain=0.32, pan=-0.3)
    drums(fight, shaker, "xoxoxoxoxoxoxoxo", n, gain=0.32, pan=-0.4)
    drums(fight, great, ["X.......x.......", "X.....x...x.x.x."], n, gain=0.52, send=0.2)
    arp(fight, bow, bars, [0, 0, 1, 0, 0, 2, 0, 1, 0, 0, 1, 0, 3, 2, 1, 0], 48, 4, 0.25, 0.68, 0.36, pan=0.15, send=0.16)
    sing(fight, strings, tune, 0.8, 0.52, send=0.35, attack=0.045, pan=-0.12)
    sing(fight, horn, tune, 0.85, 0.54, up=-12, send=0.35, pan=0.12)
    sing(fight, strings, beats_of(tune, 32, 64), 0.6, 0.2, up=12, send=0.4, attack=0.06, pan=0.25)
    roots(fight, deep, bars, [(0, 0.5, 0, 1), (0.75, 0.4, 0, 0.8), (1.5, 0.5, 0, 0.9), (2.5, 0.5, 12, 0.8), (3, 0.5, 0, 0.8), (3.5, 0.5, 7, 0.8)], 24, 0.9, 0.8, send=0.05)
    ends(fight, n, 4, 8)
    run_(fight, strings, 30, "G4 Ab4 B4 C5 D5 F5 G5 B5", 0.25, 0.8, 0.3, send=0.35, attack=0.02, pan=0.2)
    run_(fight, strings, 94, "G5 F5 D5 B4 G4 B4 D5 G5", 0.25, 0.8, 0.3, send=0.35, attack=0.02, pan=0.2)
    # boss: something in the fire stands up
    hold(boss, choir, bars, 63, 4, 0.85, 0.44, send=0.5, vowel="a")
    stabs(boss, bars, 4, [((0, 1), (0.75, 0.7), (1.5, 0.9)), ((0, 0.9), (2.5, 0.8), (3, 0.9))], 63, 0.28)
    arp(boss, growl, bars, [0, 0, 0, None, 0, 0, None, 0], 36, 1, 0.5, 0.9, 0.58, send=0.08)
    sing(boss, brass, [(b * 4, 3.6, 36 + (r_ - 36) % 12) for b, (r_, _) in enumerate(bars)], 0.85, 0.44, send=0.3)
    calls = "R:2 C5:1 Db5:1 | C5:4 | R:2 Eb5:1 C5:1 | Db5:3 F5:1 | G5:2 Eb5:2 | F5:2 C5:2 | D5:2 G5:2 | B4:.5 B4:.5 D5:1 G5:2"
    more = "R:2 C5:1 Db5:1 | C5:2 G5:2 | Ab5:2 Eb5:2 | F5:4 | Ab5:2 C6:2 | Bb5:2 F5:2 | G5:2 Eb5:2 | D5:.5 D5:.5 G5:1 B5:2"
    last = "C6:4 | G5:4 | Ab5:4 | G5:4 | Ab5:2 C6:2 | Bb5:2 D6:2 | D6:4 | B5:1 D6:1 G5:2"
    sing(boss, brass, melody(" | ".join([calls, more, last]), 4), 0.88, 0.42, send=0.4, pan=-0.15)
    drums(boss, great, ["X.....X.X.....x.", "X..x..X.X.x.x.xx"], n, gain=0.75, send=0.15)
    drums(boss, taiko, ["X.xxx.X.x.X.xxx.", "X.xxx.X.x.X.XxXX"], n, gain=0.42, pan=0.15)
    drums(boss, anvil, "X.......X.......", n, gain=0.24, pan=-0.35, send=0.4)
    for b in range(0, n, 4):
        boss.play(timpani, b * 4, 1, 36 + (bars[b][0] - 36) % 12, 0.9, 0.55, send=0.25)
        boss.play(ring, b * 4, 4, 36, 0.9, 0.36, send=0.5)
    ends(boss, n, 4, 8, 0.9)
    return calm, fight, boss, 2.2, 0.42


# ═════════════ the Saltstair: a kingdom under the tide ═════════════


@song("saltstair2", bpm=264)
def saltstair2():
    bars = bars_of("Bm Bm G A Bm D Em F#  Bm Bm G A D A G F#  G A D Bm Em G F# F#  Bm G D A Em Bm F# F#")
    n = len(bars)
    tune = melody(
        """B4:1 F#5:2 G5:1 F#5:2 | D5:2 C#5:1 B4:3 | B4:1 D5:2 G5:1 F#5:2 | E5:3 C#5:3 | F#5:1 B5:2 C#6:1 B5:2 | A5:2 F#5:1 D5:3 | G5:2 F#5:1 E5:2 G5:1 | F#5:5 R:1
        | B5:1 F#5:2 G5:1 F#5:2 | D6:2 C#6:1 B5:3 | B5:2 A5:1 G5:2 B5:1 | A5:3 E5:3 | F#5:2 A5:1 D6:3 | C#6:2 B5:1 A5:3 | B5:2 G5:1 D5:2 G5:1 | F#5:3 A#5:3
        | D6:3 B5:3 | C#6:3 A5:2 C#6:1 | D6:2 E6:1 F#6:3 | F#6:2 D6:1 B5:3 | G5:2 B5:1 E6:3 | D6:2 B5:1 G5:3 | F#5:2 A#5:1 C#6:3 | E6:2 D6:1 C#6:3
        | B5:2 F#5:1 D5:2 F#5:1 | G5:2 B5:1 D6:3 | F#6:2 E6:1 D6:3 | C#6:2 A5:1 E5:3 | E5:2 G5:1 B5:3 | D6:2 C#6:1 B5:3 | A#5:2 C#6:1 F#6:3 | F#5:2 G5:1 F#5:3""",
        6,
    )
    calm, fight, boss = layers(264, n, 6, 950)
    calm.trim = {"harp": 1.2}
    fight.trim |= FIGHT
    boss.trim |= BOSS
    # calm: waves of harp, a violin on the cliff
    sing(calm, fiddle, beats_of(tune, 0, 48), 0.55, 0.5, send=0.6, pan=-0.1)
    sing(calm, flute, beats_of(tune, 48, 96), 0.5, 0.42, send=0.65, pan=0.12)
    sing(calm, fiddle, beats_of(tune, 96, 144), 0.6, 0.46, up=-12, send=0.6, pan=-0.1)
    sing(calm, flute, beats_of(tune, 144, 192), 0.5, 0.4, send=0.65, pan=0.12)
    arp(calm, harp, bars, [0, 1, 2, 3, 4, 5], 54, 7, 1, 0.45, 0.44, pan=0.3, send=0.5)
    arp(calm, lute, bars, [None, 3, None, 2, None, 1], 57, 5, 1, 0.35, 0.26, pan=-0.4, send=0.45)
    hold(calm, strings, bars, 54, 3, 0.4, 0.32, send=0.5, attack=0.6)
    hold(calm, choir, bars[16:24], 62, 3, 0.4, 0.32, start=16, send=0.75, vowel="u")
    hold(calm, pad, bars, 50, 3, 0.4, 0.3, send=0.4)
    roots(calm, deep, bars, [(0, 5, 0, 1)], 35, 0.5, 0.5, send=0.12)
    drums(calm, great, ["X.....", "......", "...x..", "......"], n, gain=0.38, send=0.4)
    # fight: all hands, the sea comes in
    drums(fight, dum, ["X..x.x", "X..X.x"], n, gain=0.95)
    drums(fight, snare, ["...X..", "...X.o"], n, gain=0.42, pan=0.08, send=0.22)
    drums(fight, clap, "...x..", n, gain=0.26, pan=-0.15, send=0.3)
    drums(fight, tek, ["..o.oo", "o.o.ox"], n, gain=0.34, pan=-0.25)
    drums(fight, shaker, "xoxxox", n, gain=0.36, pan=0.4)
    drums(fight, great, ["X.....", "...x..", "X.....", "x..x.x"], n, gain=0.5, send=0.2)
    arp(fight, bow, bars, [0, 2, 1, 3, 1, 2], 52, 4, 1, 0.65, 0.4, pan=0.2, send=0.18)
    arp(fight, bow, bars[8:], [0, 0, 1, 1, 2, 2, 3, 3, 2, 2, 1, 1], 64, 4, 0.5, 0.48, 0.18, start=8, pan=-0.35, send=0.22)
    sing(fight, strings, tune, 0.8, 0.52, send=0.35, attack=0.045, pan=-0.12)
    sing(fight, horn, tune, 0.85, 0.54, up=-12, send=0.35, pan=0.12)
    sing(fight, strings, beats_of(tune, 0, 96), 0.6, 0.22, up=12, send=0.4, attack=0.06, pan=0.25)
    roots(fight, deep, bars, [(0, 1, 0, 1), (2, 1, 0, 0.65), (3, 1, 7, 0.9), (5, 1, 12, 0.7)], 35, 0.85, 0.76, send=0.05)
    ends(fight, n, 6, 8)
    run_(fight, strings, 90, "F#4 G#4 A#4 B4 C#5 E5 F#5 G5 F#5 E5 C#5 A#4", 0.5, 0.8, 0.28, send=0.35, attack=0.02, pan=0.2)
    run_(fight, strings, 186, "F#4 A#4 C#5 E5 F#5 A#5 C#6 A#5 F#5 E5 C#5 A#4", 0.5, 0.8, 0.28, send=0.35, attack=0.02, pan=0.2)
    # boss: the tide has a face
    hold(boss, choir, bars, 62, 4, 0.8, 0.44, send=0.5, vowel="o")
    hold(boss, choir, bars[16:], 71, 3, 0.75, 0.3, start=16, send=0.55)
    stabs(boss, bars, 6, [((0, 1), (3, 0.85)), ((0, 0.9), (2, 0.65), (3, 0.9), (5, 0.7))], 62)
    arp(boss, growl, bars, [0, None, 0, 0, None, 0], 35, 1, 1, 0.85, 0.55, send=0.08)
    sing(boss, brass, [(b * 6, 5.4, 35 + (r_ - 35) % 12) for b, (r_, _) in enumerate(bars)], 0.8, 0.42, send=0.3)
    line = """F#4:6 | B4:6 | D5:6 | C#5:6 | D5:6 | F#5:6 | E5:6 | C#5:3 A#4:3 | F#5:6 | D5:6 | B4:6 | E5:6 | F#5:6 | E5:6 | D5:6 | C#5:3 F#5:3
        | G5:6 | A5:6 | F#5:6 | D5:6 | E5:6 | D5:6 | C#5:6 | A#4:3 C#5:3 | F#5:6 | G5:6 | A5:6 | E5:6 | G5:6 | F#5:6 | C#5:3 E5:3 | F#5:3 A#5:3"""
    sing(boss, brass, melody(line, 6), 0.8, 0.38, send=0.4, pan=-0.15)
    drums(boss, great, ["X..x..", "X.xX.x"], n, gain=0.72, send=0.15)
    drums(boss, taiko, ["X.xXxx", "X.xXXX"], n, gain=0.42, pan=0.15)
    for b in range(0, n, 4):
        boss.play(timpani, b * 6, 2, 35 + (bars[b][0] - 35) % 12, 0.9, 0.5, send=0.25)
        boss.play(ring, b * 6, 8, 47, 0.85, 0.36, send=0.55)
    ends(boss, n, 6, 8, 0.9)
    return calm, fight, boss, 3.0, 0.5


# ═════════════ the Kite Reach: the last tower above the clouds ═════════════


@song("kiteReach2", bpm=160)
def kite_reach2():
    bars = bars_of("Am F C G Am F Dm E  F G Am C F G E E  Dm F C G Dm Am F G  Am F Dm E")
    n = len(bars)
    tune = melody(
        """A4:1 E5:2 F5:1 | E5:1 C5:1 A4:2 | G4:1 C5:1 E5:2 | D5:3 B4:1 | A4:1 E5:2 F5:1 | A5:2 G5:1 F5:1 | F5:1 D5:1 A5:2 | G#5:3 E5:1
        | C6:2 A5:1 C6:1 | B5:1.5 A5:.5 G5:2 | A5:1 C6:1 E6:2 | G6:1.5 F6:.5 E6:2 | C6:1 A5:1 F5:1 A5:1 | B5:1 D6:1 G5:2 | B5:2 E6:2 | D6:1 B5:1 G#5:2
        | F6:2 D6:1 A5:1 | C6:3 A5:1 | E6:2 C6:1 G5:1 | B5:2 D6:2 | F6:1.5 E6:.5 D6:1 A5:1 | E6:1 C6:1 A5:2 | A5:1 C6:1 F6:2 | D6:1 G6:1 B5:2
        | A5:1 E6:2 F6:1 | E6:1 C6:1 A5:2 | D6:1 F6:1 A5:2 | G#5:1 B5:1 E6:2""",
        4,
    )
    calm, fight, boss = layers(160, n, 4, 960)
    calm.trim = {"harp": 1.2}
    fight.trim |= FIGHT
    boss.trim |= BOSS
    # calm: nothing but height
    sing(calm, flute, beats_of(tune, 0, 32), 0.55, 0.5, up=12, send=0.7, pan=0.08)
    sing(calm, fiddle, beats_of(tune, 32, 64), 0.55, 0.48, send=0.6, pan=-0.1)
    sing(calm, flute, beats_of(tune, 64, 96), 0.5, 0.42, send=0.7, pan=0.08)
    sing(calm, fiddle, beats_of(tune, 96, 112), 0.55, 0.46, send=0.6, pan=-0.1)
    arp(calm, harp, bars, [0, 2, 4, 3, 5, 4, 3, 2], 60, 6, 0.5, 0.42, 0.4, pan=0.35, send=0.5)
    hold(calm, strings, bars, 69, 2, 0.35, 0.2, send=0.6, attack=0.7)
    hold(calm, strings, bars, 53, 3, 0.4, 0.28, send=0.5, attack=0.5)
    hold(calm, choir, bars[16:24], 65, 3, 0.4, 0.32, start=16, send=0.75, vowel="u")
    hold(calm, pad, bars, 52, 3, 0.4, 0.3, send=0.4)
    roots(calm, deep, bars, [(0, 3.4, 0, 1)], 33, 0.5, 0.48, send=0.12)
    drums(calm, great, ["X...............", "................", "................", "........x......."], n, gain=0.36, send=0.4)
    # fight: riding the storm
    drums(fight, dum, ["X..x..X...X..x..", "X..x..X...X.x.x."], n, gain=0.8)
    drums(fight, snare, ["X.ooX.ooX.ooX.oo", "X.ooX.ooX.xxXoxx"], n, gain=0.32, pan=0.08, send=0.2)
    drums(fight, clap, "....x.......x...", n, gain=0.24, pan=-0.1, send=0.3)
    drums(fight, shaker, "x.oxx.oxx.oxx.ox", n, gain=0.32, pan=-0.4)
    drums(fight, great, ["X...............", "........x.......", "X...............", "X.....x...x.x.x."], n, gain=0.5, send=0.2)
    arp(fight, bow, bars, [0, 2, 1, 2, 0, 2, 3, 2], 57, 4, 0.5, 0.65, 0.42, pan=0.2, send=0.18)
    arp(fight, bow, bars, [0, 0, 0, 0, 1, 1, 0, 0], 45, 3, 0.5, 0.6, 0.28, pan=-0.2, send=0.14)
    sing(fight, strings, tune, 0.8, 0.52, send=0.35, attack=0.045, pan=-0.12)
    sing(fight, strings, beats_of(tune, 0, 32), 0.65, 0.3, up=12, send=0.4, attack=0.05, pan=0.25)
    sing(fight, horn, tune, 0.85, 0.52, up=-12, send=0.35, pan=0.12)
    roots(fight, deep, bars, [(0, 0.5, 0, 1), (1, 0.5, 0, 0.7), (1.5, 0.5, 0, 0.9), (2.5, 0.5, 0, 0.9), (3, 0.5, 12, 0.7), (3.5, 0.5, 7, 0.8)], 33, 0.85, 0.76, send=0.05)
    for b in (0, 8, 16, 24):
        fight.hit(crash, b * 4, 0.8, 0.34, 0.3, 0.3)
        fight.hit(swellcym, (b * 4 - 2 / fight.beat) % (n * 4), 0.7, 0.3, -0.2, 0.3)
    run_(fight, strings, 30, "E5 F#5 G#5 A5 B5 C6 D6 E6", 0.25, 0.8, 0.3, send=0.35, attack=0.02, pan=0.2)
    run_(fight, strings, 62, "E6 D6 B5 G#5 E5 G#5 B5 D6", 0.25, 0.8, 0.3, send=0.35, attack=0.02, pan=0.2)
    run_(fight, strings, 110, "E5 F#5 G#5 A5 B5 C6 D6 E6", 0.25, 0.8, 0.3, send=0.35, attack=0.02, pan=0.2)
    # boss: lightning with a crown
    hold(boss, choir, bars, 64, 4, 0.8, 0.42, send=0.5, vowel="a")
    hold(boss, choir, bars[8:], 72, 3, 0.75, 0.28, start=8, send=0.55)
    stabs(boss, bars, 4, [((0, 1), (1.5, 0.75), (3, 0.85)), ((0, 0.9), (2.5, 0.8))])
    arp(boss, growl, bars, [0, None, 0, 0, None, 0, 0, None], 33, 1, 0.5, 0.85, 0.55, send=0.08)
    sing(boss, brass, [(b * 4, 3.6, 33 + (r_ - 33) % 12) for b, (r_, _) in enumerate(bars)], 0.8, 0.42, send=0.3)
    line = """R:4 | R:4 | E5:1 G5:1 C6:2 | B5:1 G5:1 D5:2 | R:4 | R:4 | F5:1 A5:1 D5:2 | E5:.5 E5:.5 G#5:1 B5:2
        | A5:2 C6:2 | B5:2 D5:2 | C6:2 A5:2 | G5:2 E5:2 | F5:2 A5:2 | G5:2 B5:2 | G#5:2 B5:2 | E5:1 G#5:1 B5:2
        | A5:4 | A5:4 | G5:4 | G5:4 | F5:4 | E5:4 | F5:2 A5:2 | B5:2 G5:2 | A5:2 E5:2 | F5:2 C5:2 | D5:2 F5:2 | G#5:1 E5:1 B5:2"""
    sing(boss, brass, melody(line, 4), 0.85, 0.42, send=0.4, pan=-0.15)
    drums(boss, great, ["X..x..X...X..x..", "X..x..X...X.x.xx"], n, gain=0.7, send=0.15)
    drums(boss, taiko, ["x.xxX.xxx.xxX.xx", "x.xxX.xxx.xxXxXX"], n, gain=0.4, pan=0.15)
    for b in range(0, n, 4):
        boss.play(timpani, b * 4, 1, 33 + (bars[b][0] - 33) % 12, 0.9, 0.5, send=0.25)
        boss.play(ring, b * 4, 4, 45, 0.85, 0.36, send=0.55)
        boss.hit(crash, b * 4, 0.7, 0.3, -0.3, 0.3)
    return calm, fight, boss, 2.8, 0.58


# ═════════════ Mirrorwinter: a cathedral of ice ═════════════


@song("mirrorwinter2", bpm=92)
def mirrorwinter2():
    bars = bars_of("F#m D Bm C# F#m A E C#  D E F#m A Bm D C#sus C#")
    n = len(bars)
    tune = melody(
        """F#5:1 C#6:2 D6:1 | C#6:1 A5:1 F#5:2 | D5:1 F#5:1 B5:2 | G#5:1.5 F#5:.5 E#5:2 | F#5:1 C#6:2 D6:1 | E6:2 C#6:1 A5:1 | B5:1.5 A5:.5 G#5:2 | G#5:3 C#5:1
        | A5:1 F#5:1 D6:2 | B5:1 G#5:1 E6:2 | C#6:1 F#6:2 E6:1 | E6:1 C#6:1 A5:2 | D6:1.5 C#6:.5 B5:1 F#5:1 | F#5:1 A5:1 D6:2 | C#6:2 F#5:1 G#5:1 | G#5:2 E#5:2""",
        4,
    )
    calm, fight, boss = layers(92, n, 4, 970)
    calm.trim = {"glasses": 0.8, "harp": 1.15}
    fight.trim |= FIGHT
    boss.trim |= BOSS | {"organ": 1.2}
    # calm: breath on the glass
    sing(calm, fiddle, beats_of(tune, 0, 32), 0.55, 0.5, up=-12, send=0.7, pan=-0.1)
    sing(calm, flute, beats_of(tune, 32, 64), 0.5, 0.44, send=0.75, pan=0.1)
    arp(calm, glasses, bars, [0, None, 2, None, 4, None, 3, None], 66, 5, 0.5, 0.35, 0.24, pan=0.35, send=0.7)
    arp(calm, harp, bars, [None, 1, None, 3, None, 5, None, 4], 60, 6, 0.5, 0.4, 0.34, pan=-0.35, send=0.6)
    hold(calm, choir, bars, 61, 3, 0.4, 0.34, send=0.8, vowel="u")
    hold(calm, strings, bars, 54, 3, 0.4, 0.3, send=0.6, attack=0.7)
    hold(calm, pad, bars, 49, 3, 0.4, 0.3, send=0.5)
    roots(calm, deep, bars, [(0, 3.6, 0, 1)], 30, 0.5, 0.5, send=0.15)
    drums(calm, great, ["X...............", "................"], n, gain=0.4, send=0.5)
    for b in range(0, n, 4):
        calm.play(ring, b * 4, 6, 54, 0.4, 0.26, pan=0.3, send=0.8)
    # fight: slow giants, quick blades
    drums(fight, great, ["X.........x.....", "X.....x...x.x..."], n, gain=0.62, send=0.3)
    drums(fight, snare, ["........X.......", "........X.....oo"], n, gain=0.6, pan=0.05, send=0.4)
    drums(fight, dum, ["X..x....X.....x.", "X..x....X..x..x."], n, gain=0.7)
    drums(fight, shaker, "xoxxxoxxxoxxxoxx", n, gain=0.34, pan=-0.4)
    drums(fight, tek, "..o...o...o...ox", n, gain=0.3, pan=0.35)
    arp(fight, bow, bars, [0, 1, 2, 1, 3, 1, 2, 1, 0, 1, 2, 1, 3, 2, 1, 2], 54, 4, 0.25, 0.62, 0.4, pan=0.2, send=0.2)
    arp(fight, bow, bars[8:], [3, 2, 1, 2, 3, 2, 1, 2, 3, 2, 1, 2, 3, 2, 1, 0], 66, 4, 0.25, 0.48, 0.2, start=8, pan=-0.35, send=0.25)
    sing(fight, strings, tune, 0.8, 0.54, send=0.4, attack=0.05, pan=-0.12)
    sing(fight, horn, tune, 0.85, 0.54, up=-12, send=0.4, pan=0.12)
    sing(fight, glasses, tune, 0.7, 0.24, up=12, send=0.5, pan=0.3)
    roots(fight, deep, bars, [(0, 1, 0, 1), (1.5, 0.5, 0, 0.8), (2, 1, 0, 0.9), (3.5, 0.5, 7, 0.8)], 30, 0.9, 0.78, send=0.06)
    ends(fight, n, 4, 8)
    run_(fight, strings, 30, "C#5 D#5 E#5 F#5 G#5 A5 B5 C#6", 0.25, 0.8, 0.28, send=0.35, attack=0.02, pan=0.2)
    run_(fight, strings, 62, "C#6 B5 G#5 E#5 C#5 E#5 G#5 B5", 0.25, 0.8, 0.28, send=0.35, attack=0.02, pan=0.2)
    # boss: the organ of ice
    hold(boss, organ, bars, 61, 4, 0.8, 0.5, send=0.5)
    roots(boss, organ, bars, [(0, 3.7, 0, 1)], 30, 0.9, 0.6, send=0.35)
    hold(boss, choir, bars, 66, 4, 0.8, 0.42, send=0.6, vowel="a")
    stabs(boss, bars, 4, [((0, 1), (2.5, 0.8)), ((0, 0.9), (1.5, 0.7), (3, 0.85))], 66, 0.24)
    arp(boss, growl, bars, [0, None, None, 0, 0, None, 0, None], 30, 1, 0.5, 0.85, 0.5, send=0.08)
    line = """C#5:4 | D5:2 A5:2 | B5:2 F#5:2 | G#5:2 E#5:2 | A5:2 C#6:2 | C#6:2 E5:2 | B5:2 G#5:2 | C#6:1 G#5:1 E#5:2
        | F#5:2 A5:2 | G#5:2 B5:2 | A5:2 C#6:2 | E6:2 C#6:2 | B5:2 D6:2 | A5:2 F#5:2 | F#5:2 G#5:2 | E#5:1 G#5:1 C#6:2"""
    sing(boss, brass, melody(line, 4), 0.85, 0.42, up=-12, send=0.45, pan=-0.15)
    drums(boss, great, ["X.....X.X.......", "X.....X.X...x.xx"], n, gain=0.75, send=0.25)
    drums(boss, taiko, ["X.xxx.X.xxX.x.x.", "X.xxx.X.xxX.xxXX"], n, gain=0.42, pan=0.15)
    for b in range(0, n, 2):
        boss.play(timpani, b * 4, 2, 30 + (bars[b][0] - 30) % 12, 0.9, 0.5, send=0.3)
    for b in range(0, n, 4):
        boss.play(ring, b * 4, 6, 42, 0.9, 0.4, send=0.6)
    ends(boss, n, 4, 8, 0.9)
    return calm, fight, boss, 3.6, 0.6


# ═════════════ into files ═════════════

FILES2 = {
    "bpn-music-6": ["paperwood2", "kilnDeep2", "library", "libraryBright", "libraryBurning"],
    "bpn-music-7": ["saltstair2", "kiteReach2", "mirrorwinter2"],
}


def pack67():
    from pack import save

    tracks = {}
    for file, names in FILES2.items():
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
            place = name.removesuffix("2")
            tracks[place] = {"file": file, "volume": 0.5, "place": not name.startswith("library"), "layers": regions}
        x = np.concatenate(parts)
        print(f"{file}: {len(x) / SR:.0f} s, {save(x, file):.1f} MB, {names}")
        assert len(x) / SR < 415, "Roblox takes at most seven minutes"
    json.dump(tracks, open("music67.json", "w"), indent=1)


if __name__ == "__main__":
    start = time.time()
    names = sys.argv[1:] or [n for f in FILES2.values() for n in f if n.endswith("2")]
    with ProcessPoolExecutor(4) as pool:
        for name, found in pool.map(make, names):
            print(name, {k: round(v, 2) for k, v in found.items()}, f"{time.time() - start:.0f} s", flush=True)
    if not sys.argv[1:]:
        pack67()
