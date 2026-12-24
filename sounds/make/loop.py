"""Sounds of the loop: loot, bag and chest, selling, the forge, luck, training, the clock, going home, falling, rebirth."""
from effects import LIST, horns, sound  # noqa: F401
from parts import *


def choir(r, sec, names, vowels="oa", start=0.25, size=1.15):
    """Many voices on a chord, no words."""
    a = curve([(0, 0), (start, 1, 0.5), (sec * 0.6, 0.85), (sec, 0, 1.2)], sec)
    out = np.zeros(count(sec))
    for name in names:
        f = note(name)
        for k in range(2):
            pitch = np.full(count(sec), f * (1 + (k - 0.5) * 0.007))
            out += throat(r, pitch, sec, vowels, size * r.uniform(0.92, 1.08), 0.0, 0.1, 0.008)
    return out / (len(names) * 2) * a


def strings(r, sec, names, shape, bright=2200):
    out = np.zeros(count(sec))
    for name in names:
        for k in range(3):
            out += saw(note(name) * (1 + (k - 1) * 0.004), sec, r.uniform(0, 1))
    return low(out / (len(names) * 3), 300 + bright * shape, 0.8) * shape


def drum(sec, deep=52, half=0.16):
    return thump(sec, 175, deep, 0.05, half, 3.8)


def crash(r, sec, half=0.28):
    return high(white(r, sec), 3600) * fall(sec, half)


# ═════════════ loot ═════════════


@sound("loot.drop", 0.42, -23, 4, most=4, gap=0.04)
def _(r, i):
    s = 0.42
    body = [lambda: clank(r, 880, 0.2, 0.12, 0.7), lambda: wood(r, 520, 0.2, 0.09, 0.9), lambda: glass(r, 1250, 0.24, 0.22, 0.6), lambda: stone(r, 0.2, 0.35, 0.9)][i]
    return room(mix(s, (body(), 0.9), (body(), 0.45, 0.13 + 0.01 * i), (body(), 0.2, 0.21 + 0.01 * i), (thump(0.12, 210, 110, 0.012, 0.014, 2), 0.5), (bar(r, note("A5"), 0.3, 0.3, 0.03), 0.16, 0.02)), 0.4, 0.18, 0.6)


@sound("loot.fine", 1.3, -18, 1, most=2, weight=3)
def _(r, i):
    s = 1.3
    run = [(bar(r, note(n), 0.9, 1.0, 0.08), 0.42, 0.055 * k) for k, n in enumerate(["D5", "A5", "D6", "F#6", "A6"])]
    return room(mix(s, *run, (whoosh(r, 0.4, 500, 3200, 1600, 0.4, 1.1, 0.3), 0.35), (thump(0.3, 200, 92, 0.03, 0.05, 3), 0.6, 0.03), (icing(r, 0.9, 30, 8000), 0.2, 0.2)), 1.1, 0.3, 0.8)


@sound("loot.best", 2.6, -14, 1, most=1, weight=7)
def _(r, i):
    s = 2.6
    chord = (chords(r, 2.0, ["D4", "A4", "D5", "F#5", "A5"], bell, 0.014, life=2.4, hard=0.25), 0.7, 0.28)
    glow = strings(r, 2.1, ["D3", "A3", "D4", "F#4"], curve([(0, 0), (0.12, 1), (2.1, 0, 1)], 2.1))
    stars = [(bar(r, note(n), 0.8, 0.9, 0.06), 0.22, 0.45 + 0.11 * k) for k, n in enumerate(["A6", "F#6", "D7", "A6", "E7", "D7", "A7"])]
    return room(mix(s, (turned(crash(r, 0.32, 0.08)), 0.6), (drum(0.9, 49, 0.2), 1.1, 0.28), chord, (glow, 0.7, 0.28), *stars, (crash(r, 1.6, 0.25), 0.3, 0.28)), 1.9, 0.32, 0.7, 0.014, 5)


@sound("loot.take", 0.26, -21, 3, most=3, gap=0.035, climb=True)
def _(r, i):
    s = 0.26
    return mix(s, (pluck(r, note("D5"), s, 0.35, 0.75), 0.55), (bar(r, note("D6"), s, 0.22, 0.1), 0.35, 0.012), (rustle(r, 0.12, 420) * fall(0.12, 0.03), 0.6), (slap(r, 0.05, 1300 + 160 * i, 0.005), 0.6))


@sound("bag.full", 0.85, -19, 1, most=1, gap=2.5, weight=3)
def _(r, i):
    s = 0.85
    pull = np.diff(np.floor(np.cumsum(curve([(0, 40), (0.26, 120), (0.3, 0)], s)) / SR), prepend=0)
    creak = np.convolve((pull > 0).astype(float), modes(0.05, np.array([1, 1.8, 2.9]) * 510, [0.05, 0.03, 0.02], [1, 0.7, 0.4], r))[: count(s)]
    return room(mix(s, (creak, 0.6), (thump(0.3, 180, 98, 0.02, 0.04, 3), 1, 0.28), (wood(r, 210, 0.2, 0.08, 0.6), 0.6, 0.28), (pluck(r, note("A3"), 0.5, 0.6, 0.5), 0.6, 0.29), (thump(0.3, 160, 82, 0.02, 0.05, 3), 0.9, 0.47), (pluck(r, note("F3"), 0.38, 0.7, 0.5), 0.65, 0.47)), 0.5, 0.2, 0.5)


@sound("chest.fill", 1.7, -16.5, 1, most=1, weight=3)
def _(r, i):
    s = 1.7
    things = scatter(r, 1.0, curve([(0, 14), (0.4, 34), (1.0, 6)], 1.0), lambda r, _: [lambda: clank(r, r.uniform(900, 1700), 0.2, 0.12, 0.6), lambda: glass(r, r.uniform(1300, 2300), 0.24, 0.2, 0.5), lambda: wood(r, r.uniform(320, 640), 0.2, 0.07, 0.8), lambda: bar(r, note("A5") * r.choice([1, 1.122, 1.335, 1.498]), 0.25, 0.2, 0.2)][r.integers(0, 4)]() * 0.6)
    lid = mix(0.5, (wood(r, 128, 0.4, 0.13, 0.7), 1), (thump(0.4, 170, 66, 0.03, 0.06, 3.4), 1.1), (clank(r, 720, 0.3, 0.12, 0.6), 0.35, 0.03))
    return room(mix(s, (wood(r, 180, 0.2, 0.08, 0.6), 0.5), (things, 1, 0.12), (rustle(r, 1.0, 240), 0.5, 0.1), (lid, 1.1, 1.2)), 0.7, 0.24, 0.5)


# ═════════════ selling ═════════════


@sound("sell.one", 0.44, -20.5, 2, most=3, gap=0.04, climb=True)
def _(r, i):
    s = 0.44
    return room(mix(s, (bar(r, note("A5"), s, 0.35, 0.3), 0.6), (bar(r, note("E6"), s, 0.35, 0.2), 0.45, 0.055), (drop(r, 420 + 40 * i, 0.12, 1.7, 0.022), 0.7, 0.03), (thump(0.12, 220, 120, 0.012, 0.014, 2), 0.6)), 0.4, 0.18, 0.7)


@sound("sell.all", 1.9, -16.5, 1, most=1, weight=4)
def _(r, i):
    s = 1.9
    scale = ["D5", "E5", "F#5", "A5", "B5", "D6", "E6", "F#6", "A6", "B6", "D7"]
    coins = [(bar(r, note(scale[min(10, k // 2)]) * (1 if k % 2 else 1.498), 0.22, 0.2, 0.25), 0.2 + 0.012 * k, 0.045 * k) for k in range(22)]
    pour = (surge(r, 1.2, curve([(0, 0), (0.2, 0.7), (0.9, 1), (1.2, 0)], 1.2), 0.9), 0.55, 0.02)
    ding = (chords(r, 0.85, ["D6", "A6", "D7"], bar, 0.01, life=1.3, hard=0.2), 0.6, 1.04)
    return room(mix(s, *coins, pour, (bubbles(r, 1.1, 60, 260, 900), 0.5, 0.05), ding, (drum(0.5, 82, 0.07), 0.8, 1.04), (clank(r, 1650, 0.3, 0.2, 0.5), 0.25, 1.04)), 0.9, 0.26, 0.7)


# ═════════════ the forge ═════════════


@sound("forge.start", 1.5, -16, 1, most=1, weight=3)
def _(r, i):
    s = 1.5
    a = curve([(0, 0), (0.3, 0.7), (0.5, 0.35), (0.95, 1, -1), (s, 0, 1)], s)
    return room(mix(s, (whoosh(r, 0.5, 160, 620, 260, 0.55, 0.9, 0.1, 0.9), 0.9), (whoosh(r, 0.6, 160, 760, 260, 0.55, 0.9, 0.1, 0.9), 1.0, 0.45), (roar(r, s, 240, 1.3, a), 1.1), (crackle(r, s, 60) * a, 0.7), (wood(r, 160, 0.3, 0.1, 0.5), 0.4, 0.02)), 0.9, 0.24, 0.45)


@sound("forge.hit", 1.0, -13.5, 3, most=3, gap=0.08, weight=4)
def _(r, i):
    s = 1.0
    f = [640, 700, 585][i]
    return room(mix(s, (clank(r, f, s, 1.1, 1.2), 0.9), (clank(r, f * 2.51, 0.5, 0.35, 0.6), 0.35), (thump(0.4, 240, 62, 0.03, 0.06, 4), 1.2), (tick(r, 3200, 0.003, 0.04), 1), (sizzle(r, 0.7, curve([(0, 240), (0.7, 8, 2)], 0.7)) * fall(0.7, 0.14), 0.55, 0.02)), 0.9, 0.24, 0.55)


@sound("forge.rise", 1.75, -16, 1, most=1, weight=5)
def _(r, i):
    s = 1.75
    a = curve([(0, 0.04), (1.62, 1, -2), (1.66, 0), (s, 0)], s)
    voices = choir(r, s, ["D3", "A3", "D4"], "uoa", 1.4) * a
    return room(mix(s, (rising(r, 1.66, 73.4, 587.3, 0.8), 0.7), (roar(r, s, 300, 1.2, a), 0.6), (voices, 0.9), (icing(r, s, curve([(0, 20), (1.6, 240, -1), (s, 0)], s), 8000) * a, 0.4), *[(drum(0.3, 73, 0.05), 0.25 + 0.06 * k, 0.05 + 0.2 * k - 0.0042 * k * k) for k in range(9)]), 0.6, 0.14, 0.6)


def won(r, s, names, at, big, bell_life=1.6):
    """What every good forging has in common: a blow, a chord of bells, the metal still ringing."""
    return [(drum(min(1.2, s - at), 58, 0.09 + 0.1 * big), 0.7 + 0.4 * big, at), (chords(r, s - at, names, bell, 0.014, life=bell_life, hard=0.25), 0.55, at), (clank(r, 640, min(1.2, s - at), 0.8, 0.8), 0.4, at)]


@sound("forge.F", 0.75, -20, 1, most=2)
def _(r, i):
    s = 0.75
    puff = band(white(r, 0.5), curve([(0, 1500), (0.5, 380)], 0.5, log=True), 0.9) * curve([(0, 0), (0.03, 1), (0.5, 0, 2)], 0.5)
    return room(mix(s, (clank(r, 330, 0.4, 0.14, 0.7), 0.7), (wood(r, 240, 0.2, 0.06, 0.5), 0.5), (puff, 0.8, 0.05), (pluck(r, note("D4"), 0.5, 0.5, 0.4), 0.45, 0.02)), 0.5, 0.18, 0.4)


@sound("forge.E", 0.85, -19.5, 1, most=2)
def _(r, i):
    s = 0.85
    return room(mix(s, (clank(r, 480, 0.5, 0.25, 0.8), 0.6), (thump(0.2, 210, 100, 0.02, 0.03, 3), 0.6), (bar(r, note("D5"), 0.7, 0.6, 0.1), 0.5, 0.05), (sizzle(r, 0.4, 90) * fall(0.4, 0.1), 0.4)), 0.6, 0.2, 0.5)


@sound("forge.D", 1.0, -19, 1, most=2)
def _(r, i):
    s = 1.0
    return room(mix(s, (clank(r, 560, 0.6, 0.35, 0.8), 0.6), (thump(0.25, 210, 92, 0.02, 0.04, 3), 0.7), (bar(r, note("D5"), 0.8, 0.8, 0.1), 0.5, 0.03), (bar(r, note("A5"), 0.8, 0.8, 0.1), 0.5, 0.14), (sizzle(r, 0.5, 120) * fall(0.5, 0.1), 0.4)), 0.7, 0.23, 0.6)


@sound("forge.C", 1.25, -18, 1, most=1, weight=2)
def _(r, i):
    s = 1.25
    return room(mix(s, (clank(r, 640, 0.8, 0.5, 0.9), 0.6), (drum(0.4, 73, 0.07), 0.8), *[(bar(r, note(n), 0.9, 1.0, 0.1), 0.5, 0.03 + 0.1 * k) for k, n in enumerate(["D5", "F#5", "A5"])], (sizzle(r, 0.6, 160) * fall(0.6, 0.12), 0.4)), 0.8, 0.25, 0.65)


@sound("forge.B", 1.7, -16.5, 1, most=1, weight=3)
def _(r, i):
    s = 1.7
    return room(mix(s, *won(r, s, ["D4", "A4", "D5"], 0.02, 0.2), *[(bar(r, note(n), 0.9, 1.0, 0.1), 0.4, 0.05 + 0.09 * k) for k, n in enumerate(["D5", "F#5", "A5", "D6"])], (horns(r, 1.2, ["D3", "A3", "D4"], 0.06, 0.9), 0.7, 0.36), (sizzle(r, 0.8, 200) * fall(0.8, 0.15), 0.4)), 1.0, 0.27, 0.65)


@sound("forge.A", 2.3, -15, 1, most=1, weight=5)
def _(r, i):
    s = 2.3
    return room(mix(s, *won(r, s, ["D4", "A4", "D5", "F#5"], 0.02, 0.5, 2.0), (horns(r, 0.34, ["A3", "D4"], 0.03, 1.1), 0.7, 0.24), (horns(r, 1.7, ["D3", "A3", "D4", "F#4"], 0.05, 1.2), 0.95, 0.5), (drum(0.8, 58, 0.14), 0.9, 0.5), (crash(r, 1.3, 0.2), 0.35, 0.5), *[(bar(r, note(n), 0.9, 1.0, 0.08), 0.3, 0.56 + 0.08 * k) for k, n in enumerate(["A5", "D6", "F#6", "A6"])]), 1.4, 0.29, 0.65)


@sound("forge.S", 3.3, -13, 1, most=1, weight=8)
def _(r, i):
    s = 3.3
    line = [(horns(r, d + 0.1, n, 0.03, 1.25), 0.8, at) for n, at, d in ((["D4", "A4"], 0.42, 0.18), (["D4", "A4"], 0.6, 0.18), (["F#4", "D5"], 0.8, 0.3), (["E4", "C#5"], 1.12, 0.24))]
    end = 1.4
    return room(mix(s, (turned(crash(r, 0.3, 0.07)), 0.5), *won(r, s, ["D4", "A4", "D5", "F#5", "A5"], 0.3, 0.9, 2.6), *line, (horns(r, 1.8, ["D3", "A3", "D4", "F#4", "A4", "D5"], 0.05, 1.35), 1.1, end), (choir(r, 1.9, ["D4", "F#4", "A4"], "oa", 0.12), 0.8, end), (drum(1.0, 49, 0.2), 1.2, end), (crash(r, 1.8, 0.28), 0.45, end), (icing(r, 1.6, 40, 8200), 0.25, end)), 2.0, 0.3, 0.65, 0.015, 6)


@sound("forge.SS", 4.7, -11.5, 1, most=1, weight=9)
def _(r, i):
    s = 4.7
    line = [(horns(r, d + 0.12, n, 0.03, 1.3), 0.85, at) for n, at, d in ((["D4", "A4"], 0.62, 0.2), (["D4", "A4"], 0.82, 0.2), (["F#4", "D5"], 1.02, 0.34), (["G4", "D5"], 1.4, 0.2), (["A4", "E5"], 1.62, 0.34))]
    beats = [(drum(0.4, 62, 0.08), 0.8, at) for at in (0.62, 0.82, 1.02, 1.4, 1.62, 1.75, 1.88)]
    end = 2.0
    bed = strings(r, 2.7, ["D2", "A2", "D3", "F#3", "A3"], curve([(0, 0), (0.08, 1), (1.6, 0.8), (2.7, 0, 1)], 2.7), 2600)
    stars = [(bar(r, note(n), 0.8, 0.9, 0.05), 0.2, end + 0.2 + 0.09 * k) for k, n in enumerate(["D6", "F#6", "A6", "D7", "F#6", "A6", "D7", "F#7", "A6", "D7", "F#7", "A7"])]
    return room(mix(s, (turned(crash(r, 0.45, 0.1)), 0.6), (boom(r, 1.6, 200, 38, 0.24, 4.2, 6000), 1.0, 0.45), (bell(r, note("D3"), 2.4, 3.6, 0.9), 0.6, 0.45), *line, *beats, (horns(r, 2.6, ["D3", "A3", "D4", "F#4", "A4", "D5", "F#5"], 0.05, 1.45), 1.2, end), (choir(r, 2.7, ["D4", "F#4", "A4", "D5"], "oa", 0.1), 1.0, end), (bed, 0.8, end), (boom(r, 1.8, 190, 36, 0.24, 4, 5200), 1.0, end), (crash(r, 2.4, 0.4), 0.5, end), *stars), 2.4, 0.3, 0.65, 0.017, 7)


@sound("forge.devil", 6.2, -10.5, 1, most=1, weight=10)
def _(r, i):
    s = 6.2
    quake = low(tinted(r, 2.4, 5), curve([(0, 70), (2.2, 260), (2.4, 120)], 2.4, log=True)) * curve([(0, 0), (2.15, 1, -1.5), (2.4, 0)], 2.4)
    tolls = [(bell(r, note("D3") * 0.944, 2.2, 3.0, 0.9), 0.7, at) for at in (0.05, 1.1)]
    dark = choir(r, 2.3, ["D3", "F3", "A3", "D4"], "uo", 1.6, 1.4) * curve([(0, 0.2), (2.1, 1, -1), (2.3, 0)], 2.3)
    growl = throat(r, curve([(0, 48), (0.5, 66, 1), (1.6, 58), (2.4, 36, 1)], 2.4, log=True), 2.4, "oaou", 2.3, 0.95, 0.4) * curve([(0, 0), (0.12, 1), (1.7, 0.9), (2.4, 0)], 2.4)
    at = 2.3
    fire = roar(r, 3.2, 200, 1.5, curve([(0, 0), (0.08, 1), (1.6, 0.7), (3.2, 0, 1)], 3.2))
    end = 4.05
    return room(mix(s, *tolls, (quake, 3.0), (dark, 1.0), (crackle(r, 2.4, curve([(0, 20), (2.3, 140)], 2.4)), 0.5), (boom(r, 2.4, 170, 30, 0.34, 5, 6500), 1.5, at), (growl, 1.1, at + 0.06), (fire, 1.1, at), (snap(r, 0.8, 900, 2.2), 0.8, at), (horns(r, 1.7, ["D2", "A2", "D3", "F3"], 0.08, 1.4), 1.0, at + 0.1), (choir(r, 2.1, ["D3", "A3", "D4", "F#4", "A4"], "oa", 0.12, 1.2), 1.1, end), (horns(r, 2.1, ["D3", "A3", "D4", "F#4", "D5"], 0.05, 1.4), 1.2, end), (boom(r, 1.8, 180, 36, 0.22, 4, 5200), 0.9, end), (crash(r, 2.0, 0.35), 0.5, end)), 2.6, 0.3, 0.5, 0.02, 9)


@sound("forge.star", 1.4, -16.5, 1, most=1, weight=4)
def _(r, i):
    s = 1.4
    return room(mix(s, (clank(r, 700, 0.6, 0.5, 1.0), 0.6), (drum(0.5, 73, 0.08), 0.9), (whoosh(r, 0.5, 500, 4200, 2200, 0.7, 1.1, 0.3), 0.5, 0.02), *[(bar(r, note(n), 0.9, 1.1, 0.1), 0.42, 0.24 + 0.05 * k) for k, n in enumerate(["D6", "A6", "D7"])], (chords(r, 1.0, ["D4", "A4", "D5"], bell, 0.01, life=1.4, hard=0.2), 0.4, 0.24)), 1.0, 0.28, 0.75)


@sound("forge.power", 1.2, -17, 1, most=2, weight=3, climb=True)
def _(r, i):
    s = 1.2
    f = curve([(0, 73.4), (0.35, 146.8, 1), (s, 146.8)], s, log=True)
    hum = low(saw(f) + saw(f * 1.006, start=0.4), curve([(0, 300), (0.3, 1900), (s, 260)], s, log=True), 1.1) * curve([(0, 0), (0.28, 1, -1), (s, 0, 1.4)], s)
    return room(mix(s, (hum, 0.6), (clank(r, 640, 0.5, 0.35, 0.9), 0.5, 0.28), (drum(0.5, 62, 0.09), 1, 0.28), (bar(r, note("D5"), 0.8, 0.8, 0.08), 0.45, 0.3), (bar(r, note("A5"), 0.8, 0.9, 0.08), 0.45, 0.38)), 0.8, 0.24, 0.6)


@sound("skill.up", 1.1, -18, 1, most=2, weight=3)
def _(r, i):
    s = 1.1
    return room(mix(s, (flap(r, 0.12, 900), 0.6), (stroke(r, 0.34, 700, 2700, 0.4), 0.7, 0.05), *[(bar(r, note(n), 0.8, 0.8, 0.1), 0.45, 0.3 + 0.07 * k) for k, n in enumerate(["A5", "D6", "F#6"])], (thump(0.3, 200, 92, 0.03, 0.05, 3), 0.6, 0.3), (icing(r, 0.7, 30, 8000), 0.18, 0.32)), 0.8, 0.26, 0.75)


# ═════════════ luck ═════════════


@sound("luck.up", 1.15, -18.5, 1, most=1, weight=2)
def _(r, i):
    s = 1.15
    wheel = [(mix(0.06, (wood(r, 900 + 25 * k, 0.06, 0.03, 0.8), 1)), 0.35 + 0.03 * k, 0.045 * k + 0.0042 * k * k) for k in range(10)]
    return room(mix(s, *wheel, (bar(r, note("F#6"), 0.6, 0.8, 0.1), 0.5, 0.82), (bar(r, note("A5"), 0.6, 0.8, 0.1), 0.4, 0.82), (bar(r, note("D6"), 0.6, 0.8, 0.1), 0.4, 0.74), (icing(r, 0.5, 40, 8400), 0.2, 0.62)), 0.8, 0.27, 0.8)


@sound("luck.ultra", 3.0, -14, 1, most=1, weight=7)
def _(r, i):
    s = 3.0
    wheel = [(wood(r, 760 + 20 * k, 0.06, 0.03, 0.8), 0.2 + 0.014 * k, 0.03 + 1.05 * (k / 24) ** 0.8) for k in range(24)]
    lift = [(bar(r, note(n), 0.3, 0.3, 0.12), 0.25 + 0.02 * k, 0.1 + 0.1 * k) for k, n in enumerate(["D5", "E5", "F#5", "A5", "B5", "D6", "E6", "F#6", "A6", "B6"])]
    at = 1.15
    return room(mix(s, *wheel, *lift, (rising(r, 1.14, 146.8, 587.3, 0.6), 0.35), (chords(r, 1.8, ["D4", "A4", "D5", "F#5", "A5", "D6"], bell, 0.012, life=2.2, hard=0.25), 0.8, at), (choir(r, 1.7, ["D4", "A4", "F#4"], "oa", 0.12), 0.7, at), (drum(0.9, 52, 0.17), 1.1, at), (crash(r, 1.5, 0.26), 0.4, at), *[(bar(r, note(n), 0.7, 0.8, 0.05), 0.24, at + 0.12 + 0.08 * k) for k, n in enumerate(["A6", "D7", "F#7", "A6", "D7", "F#7", "A7"])]), 1.8, 0.31, 0.75, 0.014, 5)


# ═════════════ the training yard ═════════════


@sound("train.start", 1.3, -17, 1, most=2, weight=2)
def _(r, i):
    s = 1.3
    return room(mix(s, (drum(0.4, 73, 0.08), 1), (drum(0.4, 73, 0.08), 1, 0.2), (horns(r, 0.9, ["D3", "A3"], 0.05, 0.9), 0.9, 0.4), (drum(0.6, 58, 0.11), 1.1, 0.4), (clank(r, 520, 0.5, 0.3, 0.7), 0.3, 0.4)), 0.9, 0.26, 0.5)


@sound("train.hit", 0.6, -18.5, 4, most=4, gap=0.05)
def _(r, i):
    s = 0.6
    return room(mix(s, (stone(r, 0.4, 1.6 + 0.2 * i, 0.9), 0.9), (clank(r, [310, 350, 290, 330][i], s, 0.45, 0.8), 0.6), (thump(0.3, 210, 70, 0.025, 0.045, 3.4), 1), (gravel(r, 0.4, curve([(0, 50), (0.4, 4)], 0.4)), 0.35, 0.03)), 0.6, 0.2, 0.45, 0.008, i + 2)


@sound("train.gain", 0.24, -25, 2, most=2, gap=0.06, climb=True)
def _(r, i):
    return mix(0.24, (bar(r, note("D5"), 0.24, 0.25, 0.06), 0.8), (bar(r, note("A5"), 0.2, 0.2, 0.05), 0.3, 0.02), (drop(r, 520 + 30 * i, 0.08, 1.5, 0.014), 0.3))


@sound("train.best", 1.5, -16.5, 1, most=1, weight=4)
def _(r, i):
    s = 1.5
    roll = [(drum(0.2, 82, 0.03), 0.25 + 0.06 * k, 0.045 * k) for k in range(9)]
    return room(mix(s, *roll, (horns(r, 1.0, ["D3", "A3", "D4", "F#4"], 0.04, 1.1), 1, 0.42), (drum(0.7, 58, 0.13), 1.1, 0.42), *[(bar(r, note(n), 0.8, 0.9, 0.1), 0.35, 0.44 + 0.07 * k) for k, n in enumerate(["D5", "A5", "D6"])]), 1.0, 0.27, 0.6)


@sound("unlock.big", 4.4, -12, 1, most=1, weight=9)
def _(r, i):
    s = 4.4
    grind = band(tinted(r, 1.5, 3), curve([(0, 190), (1.5, 420)], 1.5), 1.1) * (0.6 + 0.5 * drift(r, 1.5, 34)) * curve([(0, 0), (0.2, 0.8), (1.35, 1), (1.5, 0)], 1.5) * 3
    cracks = [(snap(r, 0.5, 1100 + 200 * k, 1.4), 0.35 + 0.15 * k, at) for k, at in enumerate((0.42, 0.8, 1.1, 1.32))]
    at = 1.5
    light = strings(r, 2.7, ["D3", "A3", "D4", "F#4", "A4"], curve([(0, 0), (0.5, 1), (1.7, 0.8), (2.7, 0, 1)], 2.7), 2800)
    return room(mix(s, (grind, 1.1), (gravel(r, 1.5, 60), 0.5), *cracks, (boom(r, 2.0, 190, 34, 0.28, 4.4, 6500), 1.3, at), (gravel(r, 1.4, curve([(0, 120), (1.4, 4, 2)], 1.4), 0.15, 1.1), 0.5, at), (horns(r, 2.6, ["D3", "A3", "D4", "F#4", "A4"], 0.25, 1.3), 1.0, at + 0.12), (choir(r, 2.7, ["D4", "F#4", "A4", "D5"], "oa", 0.4), 1.0, at + 0.1), (light, 0.8, at + 0.1), (chords(r, 2.4, ["D5", "A5", "D6", "F#6"], bell, 0.05, life=2.4, hard=0.15), 0.4, at + 0.3), (crash(r, 2.2, 0.4), 0.4, at)), 2.4, 0.32, 0.6, 0.018, 8)


@sound("unlock.use", 1.5, -15, 1, most=2, weight=4)
def _(r, i):
    s = 1.5
    f = curve([(0, 146.8), (0.4, 293.7, 1), (s, 293.7)], s, log=True)
    glow = low(saw(f) + saw(f * 1.5, start=0.3) + saw(f * 1.005, start=0.6), curve([(0, 400), (0.4, 3200), (s, 300)], s, log=True), 1.0) * curve([(0, 0), (0.38, 1, -1), (s, 0, 1.2)], s)
    return room(mix(s, (glow, 0.5), (whoosh(r, 0.7, 260, 3000, 900, 0.55, 1.0, 0.3), 0.8), (drum(0.8, 52, 0.15), 1.1, 0.38), (chords(r, 1.1, ["D4", "A4", "D5"], bell, 0.01, life=1.5, hard=0.25), 0.55, 0.38), (sizzle(r, 0.8, 200) * fall(0.8, 0.18), 0.4, 0.38)), 1.1, 0.27, 0.65)


# ═════════════ the run ═════════════


@sound("gate.rise", 1.7, -15, 1, most=1, weight=5)
def _(r, i):
    s = 1.7
    blocks = [(stone(r, 0.5, 2.6 - 0.18 * k, 1.0), 0.55 + 0.05 * k, 0.1 + 0.15 * k) for k in range(8)]
    hum = low(saw(110, s) + saw(110.7, s) + saw(165, s), curve([(0, 180), (1.3, 1300, -1), (s, 300)], s, log=True), 1.4) * curve([(0, 0), (1.3, 1, -1), (s, 0, 1)], s)
    return room(mix(s, (low(tinted(r, s, 5), 170) * curve([(0, 0), (0.2, 1), (1.3, 0.8), (s, 0)], s), 2.2), *blocks, (gravel(r, s, 46) * curve([(0, 1), (s, 0.1)], s), 0.45), (hum, 0.35), (drum(0.6, 49, 0.12), 1.1, 1.28), (stone(r, 0.4, 3, 1.2), 0.9, 1.28)), 1.0, 0.24, 0.4)


@sound("clock.tick", 0.2, -21.5, 2, most=1, weight=2)
def _(r, i):
    s = 0.2
    return room(mix(s, (wood(r, [980, 760][i], s, 0.07, 1.0), 1), (tick(r, 2600, 0.0018, 0.03), 0.8), (thump(0.1, 240, 140, 0.01, 0.012, 2), 0.5)), 0.4, 0.16, 0.5)


@sound("clock.last", 0.9, -17, 1, most=1, weight=4)
def _(r, i):
    s = 0.9
    return room(mix(s, (wood(r, 980, 0.2, 0.08, 1.0), 0.8), (bell(r, note("A4"), s, 1.1, 0.8), 0.8), (thump(0.3, 190, 82, 0.03, 0.05, 3), 0.6)), 0.8, 0.25, 0.6)


@sound("foes.back", 1.7, -15, 1, most=1, weight=5)
def _(r, i):
    s = 1.7
    f = curve([(0, 98), (0.16, 146.8, 1), (1.1, 146.8), (1.3, 138)], 1.3, log=True)
    a = curve([(0, 0), (0.08, 1), (0.95, 0.8), (1.3, 0)], 1.3)
    horn = low(saw(f) + saw(f * 1.006, start=0.3) + saw(f * 0.5, start=0.5) * 0.8, 260 + 1500 * a, 1.3) * a
    return room(mix(s, (bite(horn * 0.7, 2.4), 1.0), (blob(r, 0.5, 520, 60, 1.4), 0.9, 0.05), (bubbles(r, 0.9, curve([(0, 90), (0.9, 8)], 0.9), 160, 800), 0.6, 0.06), (drum(0.6, 58, 0.11), 1.0, 0.05), (drum(0.5, 62, 0.09), 0.8, 0.62), (drum(0.5, 62, 0.09), 0.9, 0.8)), 1.3, 0.28, 0.4)


@sound("run.home", 2.3, -16.5, 1, most=1, weight=5)
def _(r, i):
    s = 2.3
    pages = [(flap(r, 0.11, 1250 - 70 * k), 0.4, 0.055 * k) for k in range(9)]
    warm = strings(r, 1.8, ["D3", "A3", "D4", "F#4"], curve([(0, 0), (0.3, 1), (1.8, 0, 1)], 1.8), 1700)
    return room(mix(s, *pages, (whoosh(r, 1.1, 300, 2300, 700, 0.45, 0.9, 0.3), 0.7), (warm, 0.8, 0.45), *[(pluck(r, note(n), 1.2, 1.5, 0.6), 0.45, 0.45 + 0.1 * k) for k, n in enumerate(["D4", "A4", "D5", "F#5"])], (chords(r, 1.4, ["D5", "A5"], bar, 0.1, life=1.4), 0.3, 0.86), (thump(0.5, 160, 73, 0.05, 0.1, 3), 0.6, 0.45)), 1.4, 0.3, 0.6)


@sound("run.fell", 3.0, -14.5, 1, most=1, weight=8)
def _(r, i):
    s = 3.0
    sink = strings(r, 2.6, ["D3", "F3", "A3"], curve([(0, 0), (0.15, 1), (1.3, 0.6), (2.6, 0, 1)], 2.6), 1500)
    bend = curve([(0, 1), (0.6, 1), (2.6, 0.84, -1)], 2.6)
    low_ = bite(low(saw(73.4 * bend) + saw(73.9 * bend, start=0.4), 420, 1.1), 1.5) * curve([(0, 0), (0.1, 1), (2.6, 0, 1)], 2.6)
    things = scatter(r, 1.3, curve([(0, 26), (1.3, 3)], 1.3), lambda r, _: [lambda: clank(r, r.uniform(700, 1500), 0.3, 0.16, 0.6), lambda: wood(r, r.uniform(300, 600), 0.2, 0.08, 0.8), lambda: glass(r, r.uniform(1000, 1900), 0.3, 0.26, 0.5)][r.integers(0, 3)]() * 0.5)
    return room(mix(s, (boom(r, 1.6, 150, 32, 0.24, 4, 2600), 1.1), (bell(r, note("D3") * 0.944, 2.6, 3.4, 0.6), 0.55, 0.02), (sink, 0.6, 0.05), (low_, 0.5, 0.05), (things, 0.5, 0.22), (rustle(r, 1.2, 160), 0.4, 0.3)), 2.0, 0.34, 0.35, 0.018, 7)


@sound("run.next", 2.6, -14, 1, most=1, weight=7)
def _(r, i):
    s = 2.6
    open_ = band(tinted(r, 0.9, 3), curve([(0, 260), (0.9, 700)], 0.9), 1.0) * (0.6 + 0.5 * drift(r, 0.9, 30)) * curve([(0, 0), (0.15, 1), (0.9, 0)], 0.9) * 3
    calls = [(horns(r, 0.24, ["D3", "A3"], 0.03, 1.1), 0.75, 0.3), (horns(r, 0.24, ["D3", "A3"], 0.03, 1.1), 0.75, 0.5), (horns(r, 0.4, ["G3", "D4"], 0.03, 1.15), 0.85, 0.7), (horns(r, 1.6, ["A3", "E4", "A4"], 0.05, 1.3), 1.05, 1.02)]
    return room(mix(s, (open_, 0.7), *calls, *[(drum(0.5, 62, 0.1), 0.8 + 0.1 * k, at) for k, at in enumerate((0.3, 0.5, 0.7, 1.02))], (whoosh(r, 1.2, 240, 2600, 900, 0.7, 0.9, 0.3), 0.6, 0.2), (crash(r, 1.4, 0.24), 0.35, 1.02), (strings(r, 1.5, ["A2", "E3", "A3"], curve([(0, 0), (0.1, 1), (1.5, 0, 1)], 1.5)), 0.6, 1.02)), 1.8, 0.3, 0.55, 0.015, 5)


@sound("bonus.up", 0.6, -20, 1, most=1, weight=2)
def _(r, i):
    s = 0.6
    return room(mix(s, (pluck(r, note("A4"), 0.4, 0.5, 0.7), 0.5), (pluck(r, note("D5"), 0.5, 0.6, 0.7), 0.55, 0.08), (bar(r, note("A5"), 0.45, 0.5, 0.08), 0.4, 0.15), (bar(r, note("D6"), 0.4, 0.5, 0.06), 0.3, 0.19)), 0.6, 0.22, 0.7)
