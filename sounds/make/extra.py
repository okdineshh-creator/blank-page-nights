"""Sounds other files asked for later."""
from effects import LIST, horns, sound  # noqa: F401
from parts import *


@sound("any.dark", 1.1, -20, 1)
def _(r, i):
    s = 1.1
    hush = band(white(r, s), curve([(0, 3200), (s, 180, 1)], s, log=True), 1.1) * curve([(0, 0), (0.12, 1), (s, 0, 1)], s)
    return room(mix(s, (hush, 1), (sine(curve([(0, 220), (s, 73, 1)], s, log=True)) * curve([(0, 0), (0.2, 0.6), (s, 0)], s), 0.7), (turned(bell(r, note("D4"), 0.8, 0.9, 0.2)), 0.3)), 1.2, 0.34, 0.3)


@sound("any.snuff", 0.34, -22, 2)
def _(r, i):
    s = 0.34
    puff = band(white(r, s), curve([(0, 900), (0.06, 1700 + 200 * i), (s, 500)], s, log=True), 0.9) * curve([(0, 0), (0.035, 1), (s, 0, 3)], s)
    return mix(s, (puff, 1), (sizzle(r, s, 160) * fall(s, 0.06), 0.4, 0.06), (thump(0.14, 210, 110, 0.012, 0.014, 2), 0.4))


@sound("any.cough", 0.5, -18, 3, most=3)
def _(r, i):
    s = 0.5
    chuff = band(white(r, s), curve([(0, 1900 + 200 * i), (0.1, 700), (s, 260)], s, log=True), 0.8) * curve([(0, 0), (0.012, 1), (0.1, 0.45, 1), (s, 0, 2)], s)
    return room(mix(s, (chuff, 1.2), (thump(0.34, 230 - 12 * i, 78, 0.03, 0.05, 3), 1), (clank(r, 520, 0.2, 0.09, 0.4), 0.18), (crackle(r, s, 60) * fall(s, 0.12), 0.4)), 0.5, 0.18, 0.4)


@sound("any.scuttle", 0.62, -22, 2)
def _(r, i):
    s = 0.62
    feet = [(wood(r, 420 + 190 * ((k * 7) % 5) / 4 + 40 * i, 0.08, 0.035, 0.8), 0.6 + 0.4 * (k % 2), 0.05 * k + r.uniform(-0.008, 0.008) + 0.01) for k in range(11)]
    return mix(s, *feet, (gravel(r, s, 60) * curve([(0, 0.6), (s, 0)], s), 0.35))


@sound("any.roll", 1.0, -18, 1)
def _(r, i):
    s = 1.0
    turn = 0.55 + 0.45 * np.sin(2 * np.pi * np.cumsum(curve([(0, 9), (s, 4)], s)) / SR)
    rumble = low(tinted(r, s, 4), curve([(0, 420), (s, 190)], s, log=True)) * turn
    return mix(s, (rumble * curve([(0, 0), (0.08, 1), (s, 0, 1)], s), 3), (gravel(r, s, 40) * curve([(0, 1), (s, 0)], s), 0.5), *[(wood(r, 190 + 20 * (k % 3), 0.12, 0.05, 0.5), 0.45 * (1 - k / 7), 0.1 + 0.13 * k) for k in range(6)])


@sound("glass.cool", 1.5, -23, 1)
def _(r, i):
    s = 1.5
    ticks = scatter(r, s, curve([(0, 30), (s, 3)], s), lambda r, _: tick(r, r.uniform(2400, 5200), 0.0014, 0.02))
    pings = [(glass(r, f, 0.7, 0.5, 0.3), 0.35, t) for f, t in ((2093, 0.12), (2637, 0.43), (3136, 0.66), (2349, 1.02))]
    return room(mix(s, (ticks, 1), *pings, (sizzle(r, s, 90) * fall(s, 0.35), 0.4)), 1.0, 0.3, 0.8)


@sound("any.boil", 0.9, -20, 1)
def _(r, i):
    s = 0.9
    return room(mix(s, (bubbles(r, s, curve([(0, 14), (0.3, 34), (s, 8)], s), 170, 760), 1), (sizzle(r, s, 120) * curve([(0, 1), (s, 0.1)], s), 0.4), (low(tinted(r, s, 4), 260) * curve([(0, 0), (0.2, 1), (s, 0)], s), 1.1)), 0.5, 0.16, 0.5)


@sound("ui.hold", 2.0, -26, 1, most=1)
def _(r, i):
    s = 2.0
    climb = sine(curve([(0, 220), (s, 587, -1)], s, log=True)) + 0.35 * sine(curve([(0, 440), (s, 1174, -1)], s, log=True))
    trill = 1 + 0.35 * np.sin(2 * np.pi * np.cumsum(curve([(0, 5), (s, 19)], s)) / SR)
    return mix(s, (climb * trill * curve([(0, 0), (0.2, 0.4), (s - 0.05, 1), (s, 0)], s), 0.6), (band(white(r, s), curve([(0, 700), (s, 4200)], s, log=True), 1.2) * curve([(0, 0), (s - 0.05, 0.7), (s, 0)], s), 0.7))


@sound("ui.step", 0.55, -22, 1)
def _(r, i):
    s = 0.55
    return room(mix(s, (flap(r, 0.12, 1100), 0.5), (bar(r, note("A5"), s, 0.6, 0.06), 0.7, 0.04), (bar(r, note("E6"), s, 0.7, 0.06), 0.6, 0.13)), 0.6, 0.22, 0.7)


@sound("ui.perfect", 0.8, -18, 1, weight=3)
def _(r, i):
    s = 0.8
    return room(mix(s, (slice_(r, 0.3, 2600, 9000, 0.5), 0.9), (bar(r, note("A6"), s, 0.9, 0.12), 0.45, 0.06), (bar(r, note("E7"), s, 0.8, 0.1), 0.35, 0.1), (turned(whoosh(r, 0.4, 500, 2600, 1200, 0.3, 1.1, 0.3)), 0.4, 0.05), (thump(0.3, 240, 92, 0.03, 0.04, 3), 0.5)), 0.9, 0.3, 0.8)


@sound("ui.pay", 0.75, -20, 1, most=1)
def _(r, i):
    s = 0.75
    scale = ["D5", "E5", "F#5", "A5", "B5", "D6", "E6", "F#6", "A6", "B6"]
    run = [(bar(r, note(n), 0.2, 0.22, 0.1), 0.35 + 0.03 * k, 0.05 * k) for k, n in enumerate(scale)]
    tap = [(drop(r, 420 + 45 * k, 0.07, 1.6, 0.014), 0.4, 0.05 * k + 0.01) for k in range(10)]
    return room(mix(s, *run, *tap, (bar(r, note("D6"), 0.3, 0.5, 0.08), 0.5, 0.5), (thump(0.2, 210, 98, 0.02, 0.03, 3), 0.5, 0.5)), 0.5, 0.18, 0.7)


@sound("ui.drop", 0.22, -22, 2, climb=True, gap=0.04)
def _(r, i):
    return mix(0.22, (drop(r, 390 + 25 * i, 0.12, 1.8, 0.026), 1), (bar(r, note("D5"), 0.22, 0.2, 0.05), 0.4), (slap(r, 0.05, 1500, 0.004), 0.4))


@sound("ui.spark", 0.24, -23, 2, climb=True, gap=0.04)
def _(r, i):
    return mix(0.24, (bar(r, note("A5"), 0.24, 0.3, 0.12), 0.8), (bar(r, note("A6"), 0.18, 0.2, 0.1), 0.35, 0.01), (tick(r, 5200 + 300 * i, 0.001, 0.02), 0.4))


@sound("ui.level", 0.7, -21, 1, weight=2)
def _(r, i):
    s = 0.7
    return room(mix(s, *[(bar(r, note(n), s, 0.7, 0.1), 0.55, 0.075 * k) for k, n in enumerate(["A5", "D6", "F#6", "A6"])], (flap(r, 0.12, 1000), 0.35)), 0.8, 0.25, 0.8)


@sound("ui.spell", 1.9, -17, 1, weight=5)
def _(r, i):
    s = 1.9
    pages = [(flap(r, 0.09, 900 + 110 * k), 0.4, 0.045 * k) for k in range(8)]
    rise = [(bar(r, note(n), 1.0, 0.9, 0.09), 0.42, 0.3 + 0.06 * k) for k, n in enumerate(["D5", "F#5", "A5", "D6", "F#6", "A6"])]
    chord = (chords(r, 1.2, ["D4", "A4", "D5", "F#5", "A5"], bell, 0.012, life=1.6, hard=0.25), 0.55, 0.68)
    return room(mix(s, *pages, (whoosh(r, 0.6, 400, 3000, 1400, 0.7, 1.0, 0.35), 0.45), *rise, chord, (thump(0.5, 180, 73, 0.04, 0.09, 3), 0.7, 0.68), (icing(r, 1.1, 40, 8200), 0.25, 0.7)), 1.4, 0.3, 0.7)


@sound("ui.reborn", 3.6, -13.5, 1, most=1, weight=9)
def _(r, i):
    s = 3.6
    sweep = band(white(r, 0.6), curve([(0, 700), (0.35, 5200), (0.6, 2600)], 0.6, log=True), 0.9) * curve([(0, 0), (0.42, 1, -1), (0.6, 0, 2)], 0.6)
    chord = chords(r, 2.6, ["D2", "D3", "A3", "D4", "F#4", "A4", "E5"], bell, 0.02, life=3.2, hard=0.22)
    warm = sum(saw(note(n) * d, 2.6) for n in ("D3", "A3", "F#4") for d in (0.997, 1.003)) / 6
    warm = low(warm, curve([(0, 500), (0.5, 2100), (2.6, 500)], 2.6, log=True)) * curve([(0, 0), (0.12, 1), (2.6, 0, 1)], 2.6)
    return room(mix(s, (sweep, 1.1), (rustle(r, 0.6, 900) * curve([(0, 0), (0.4, 1), (0.6, 0)], 0.6), 0.6), (chord, 1.0, 0.98), (warm, 0.8, 0.98), (thump(1.0, 150, 49, 0.06, 0.2, 3.5), 1.0, 0.98), (icing(r, 2.0, 30, 7800), 0.2, 1.05)), 2.2, 0.32, 0.6, 0.014, 5)


@sound("foe.step", 0.16, -29, 3, most=3, gap=0.07)
def _(r, i):
    s = 0.16
    return mix(s, (thump(s, 170 + 12 * i, 84, 0.012, 0.014, 2), 0.9), (slap(r, s, 1100 + 140 * i, 0.005), 0.8), (rustle(r, s, 160) * fall(s, 0.02), 0.35))


@sound("any.slam", 0.7, -13, 2, weight=2)
def _(r, i):
    s = 0.7
    return room(mix(s, (thump(s, 190 - 14 * i, 52, 0.045, 0.09, 3.6), 1.3), (slap(r, 0.12, 900, 0.012), 1.2), (stone(r, 0.4, 1.8, 0.8), 0.6), (gravel(r, s, 70) * curve([(0, 1), (s, 0, 1)], s), 0.5, 0.05), (low(white(r, s), curve([(0, 1800), (s, 200)], s, log=True)) * fall(s, 0.07), 0.7)), 0.7, 0.2, 0.35)


@sound("any.cymbal", 1.3, -18, 1, most=2)
def _(r, i):
    s = 1.3
    ring = modes(s, np.array([1, 1.34, 1.79, 2.21, 2.68, 3.3, 3.91, 4.6, 5.4, 6.3]) * 1130, np.linspace(1.2, 0.5, 10), np.linspace(0.5, 1, 10), r)
    return mix(s, (high(white(r, s), 3400) * fall(s, 0.16), 0.9), (ring, 0.5), (tick(r, 2600, 0.002, 0.03), 0.8))


# ═════════════ the life of a town, for things that move in the world ═════════════


@sound("life.hammer", 0.8, -22, 3, most=2)
def _(r, i):
    s = 0.8
    return room(mix(s, (clank(r, 1480 - 70 * i, s, 0.7, 0.9), 0.8), (thump(0.16, 260, 130, 0.01, 0.016, 2), 0.7), (tick(r, 3800, 0.0015, 0.03), 0.8), (clank(r, 1500, 0.4, 0.2, 0.6), 0.2, 0.17)), 0.7, 0.28, 0.5)


@sound("life.bird", 0.6, -25, 5, most=2)
def _(r, i):
    s = 0.6
    calls = [[(0, 3100, 4300, 0.07), (0.1, 3500, 4700, 0.07), (0.2, 4300, 3300, 0.12)], [(0, 2600, 3500, 0.14), (0.19, 3500, 2500, 0.18)], [(0.06 * k, 4100 + 160 * (k % 2), 4500, 0.04) for k in range(7)], [(0, 2100, 2500, 0.2), (0.27, 2100, 1700, 0.24)], [(0, 3300, 5000, 0.05), (0.07, 5000, 3300, 0.05), (0.2, 3300, 5000, 0.05), (0.27, 5000, 3300, 0.05)]][i]
    out = [(sine(curve([(0, a), (d, b)], d, log=True)) * curve([(0, 0), (d * 0.3, 1), (d, 0)], d), 0.8, t) for t, a, b, d in calls]
    return room(mix(s, *out), 0.8, 0.3, 0.8)


@sound("life.flutter", 0.7, -24, 2, most=2)
def _(r, i):
    s = 0.7
    return mix(s, *[(flap(r, 0.07, 1300 + 60 * (k % 3)), 0.8 * (1 - 0.06 * k), 0.052 * k + 0.004 * i * k) for k in range(12)])


@sound("life.creak", 0.9, -24, 3, most=2)
def _(r, i):
    s = 0.9
    slow = np.cumsum(curve([(0, 26 + 5 * i), (0.4, 44), (s, 18)], s)) / SR
    grain = (np.diff(np.floor(slow), prepend=0) > 0).astype(float)
    body = modes(0.05, np.array([1, 1.9, 2.7, 4.2]) * (430 + 60 * i), [0.05, 0.04, 0.03, 0.02], [1, 0.8, 0.6, 0.4], r)
    return room(np.convolve(grain, body)[: count(s)] * curve([(0, 0), (0.15, 1), (0.6, 0.7), (s, 0)], s), 0.5, 0.2, 0.5)


@sound("life.chime", 2.2, -26, 3, most=2)
def _(r, i):
    s = 2.2
    tones = [["A5", "D6", "E6", "B5"], ["F#6", "E6", "A5", "D6"], ["B5", "A6", "F#6", "D6"]][i]
    return room(mix(s, *[(bar(r, note(n), 1.6, 1.8, 0.03), r.uniform(0.3, 0.6), 0.02 + 0.17 * k + r.uniform(0, 0.12)) for k, n in enumerate(tones)]), 1.4, 0.35, 0.8)


@sound("life.flag", 0.5, -26, 3, most=2)
def _(r, i):
    s = 0.5
    return mix(s, (flap(r, 0.2, 520 + 40 * i), 1), (flap(r, 0.16, 700), 0.6, 0.17), (band(white(r, s), 900, 0.8) * curve([(0, 0), (0.12, 1), (s, 0, 1)], s), 0.4))


@sound("life.murmur", 2.4, -25, 2, most=2)
def _(r, i):
    s = 2.4
    talk = []
    for k in range(9):
        p, at, d = r.uniform(120, 290), r.uniform(0, 1.8), r.uniform(0.25, 0.55)
        talk.append((throat(r, curve([(0, p), (d * 0.4, p * r.uniform(1.0, 1.25)), (d, p * r.uniform(0.75, 0.95))], d, log=True), d, str(r.choice(["ao", "ea", "ou", "ia"])), 1.0, 0.15, 0.3, 0.012) * curve([(0, 0), (0.05, 1), (d, 0)], d), r.uniform(0.3, 0.8), at))
    return room(mix(s, *talk), 1.2, 0.45, 0.3)


@sound("life.door", 0.8, -23, 1)
def _(r, i):
    s = 0.8
    return room(mix(s, (wood(r, 240, 0.2, 0.07, 0.7), 0.6), (clank(r, 1100, 0.2, 0.06, 0.5), 0.25), (wood(r, 130, 0.4, 0.12, 0.6), 0.9, 0.34), (thump(0.3, 160, 80, 0.02, 0.03, 3), 0.7, 0.34)), 0.8, 0.25, 0.4)


@sound("life.cat", 0.7, -25, 2, most=1)
def _(r, i):
    s = 0.7
    return throat(r, curve([(0, 520), (0.2, 780 + 60 * i), (s, 560)], s, log=True), s, "iaou", 0.7, 0.05, 0.12, 0.01) * curve([(0, 0), (0.08, 1), (0.45, 0.8), (s, 0)], s)


# ═════════════ winning, arriving, and being in trouble ═════════════


@sound("win.wave", 1.3, -18, 1, weight=4)
def _(r, i):
    s = 1.3
    notes = [("A4", 0), ("D5", 0.09), ("F#5", 0.18), ("A5", 0.3)]
    return room(mix(s, *[(pluck(r, note(n), 1.0, 1.2, 0.7), 0.6, t) for n, t in notes], *[(bar(r, note(n) * 2, 0.9, 0.9, 0.1), 0.3, t + 0.01) for n, t in notes], (thump(0.3, 200, 92, 0.03, 0.05, 3), 0.6), (thump(0.3, 200, 92, 0.03, 0.05, 3), 0.7, 0.3)), 1.1, 0.27, 0.7)


@sound("win.boss", 2.6, -15, 1, weight=7)
def _(r, i):
    s = 2.6
    return room(mix(s, (horns(r, 0.3, ["D4", "A4"], 0.03, 1.1), 0.7), (horns(r, 0.3, ["D4", "A4"], 0.03, 1.1), 0.7, 0.24), (horns(r, 1.8, ["D3", "A3", "F#4", "D5"], 0.05, 1.3), 1.0, 0.48), (chords(r, 1.9, ["D5", "F#5", "A5", "D6"], bar, 0.03, life=1.6), 0.35, 0.5), (thump(0.7, 170, 61, 0.05, 0.14, 3.5), 1, 0.48), (high(white(r, 1.4), 4200) * fall(1.4, 0.2), 0.35, 0.48)), 1.8, 0.3, 0.6, 0.014, 5)


@sound("win.captain", 4.4, -13, 1, weight=9)
def _(r, i):
    s = 4.4
    line = [(["D4", "A4"], 0, 0.2), (["D4", "A4"], 0.2, 0.2), (["D4", "A4"], 0.4, 0.2), (["F#4", "D5"], 0.6, 0.5), (["E4", "C#5"], 1.12, 0.26), (["A4", "E5"], 1.4, 0.26)]
    blows = [(horns(r, d + 0.12, names, 0.03, 1.2), 0.75, at) for names, at, d in line]
    drums = [(thump(0.5, 180, 66, 0.045, 0.1, 3.5), 0.8, at) for at in (0, 0.2, 0.4, 0.6, 1.12, 1.4)]
    last = [(horns(r, 2.5, ["D3", "A3", "D4", "F#4", "A4", "D5"], 0.06, 1.3), 1.1, 1.7), (chords(r, 2.5, ["D5", "A5", "D6", "F#6"], bell, 0.02, life=2.4, hard=0.2), 0.4, 1.7), (thump(1.0, 170, 52, 0.05, 0.2, 4), 1.2, 1.7), (high(white(r, 2.0), 3800) * fall(2.0, 0.3), 0.4, 1.7)]
    return room(mix(s, *blows, *drums, *last), 2.2, 0.3, 0.6, 0.016, 6)


@sound("win.beast", 2.6, -16, 1, weight=8)
def _(r, i):
    s = 2.6
    harp = [(pluck(r, note(n), 1.4, 1.6, 0.6), 0.45, 0.06 * k) for k, n in enumerate(["D3", "A3", "D4", "E4", "F#4", "A4", "D5", "E5", "F#5", "A5", "D6"])]
    glow = (chords(r, 1.8, ["D4", "A4", "E5", "F#5"], bell, 0.02, life=2.0, hard=0.15), 0.5, 0.72)
    return room(mix(s, *harp, glow, (whoosh(r, 0.9, 300, 2600, 1500, 0.8, 1.0, 0.4), 0.4), (icing(r, 1.6, 30, 7600), 0.25, 0.75), (thump(0.6, 160, 73, 0.05, 0.1, 3), 0.7, 0.72)), 1.7, 0.32, 0.7)


@sound("place.enter", 2.4, -19, 1, weight=5)
def _(r, i):
    s = 2.4
    wind = whoosh(r, 1.4, 260, 1700, 700, 0.6, 0.8, 0.4)
    pages = [(flap(r, 0.12, 800 + 120 * k), 0.35, 0.1 + 0.07 * k) for k in range(6)]
    return room(mix(s, (wind, 0.6), *pages, (chords(r, 1.8, ["D3", "A3", "D4", "E4", "A4"], bell, 0.05, life=2.2, hard=0.18), 0.6, 0.5), (bar(r, note("F#5"), 1.4, 1.4, 0.05), 0.3, 0.85)), 1.9, 0.36, 0.5)


@sound("me.heart", 0.6, -20, 1, most=1)
def _(r, i):
    s = 0.6
    return mix(s, (thump(0.24, 105, 62, 0.03, 0.04, 4), 1), (thump(0.24, 118, 70, 0.03, 0.04, 4), 0.75, 0.2))


@sound("foe.rally", 1.3, -18, 2, most=1, weight=3)
def _(r, i):
    s = 1.3
    crowd = []
    for k in range(9):
        p, at = r.uniform(180, 460), r.uniform(0, 0.16)
        crowd.append((throat(r, curve([(0, p * 0.8), (0.2, p * 1.2, 1), (0.8, p)], 0.8, log=True), 0.8, "ea" if k % 2 else "oa", r.uniform(0.7, 1.1), 0.25, 0.25, 0.02) * curve([(0, 0), (0.05, 1), (0.5, 0.8), (0.8, 0)], 0.8), r.uniform(0.4, 0.8), at))
    drums = [(thump(0.3, 190, 84, 0.03, 0.05, 3), 0.7, 0.18 * k) for k in range(4)]
    return room(mix(s, *crowd, *drums), 0.9, 0.3, 0.4)
