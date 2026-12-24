"""Every sound effect of the game by name. sound(name, seconds, loudness, takes): takes are variations, one is picked
at random each time. gap, most, weight, climb and tune are for Controllers/Sound."""
from parts import *

LIST = {}


def sound(name, sec, loud=-20, takes=1, **play):
    def keep(make):
        LIST[name] = {"sec": sec, "loud": loud, "takes": takes, "play": play, "make": make}
        return make

    return keep


# ═════════════ the fight ═════════════


@sound("hit", 0.26, -18, 4, most=4, gap=0.035)
def _(r, i):
    s = 0.26
    f = [1, 1.12, 0.92, 1.05][i]
    x = mix(s, (thump(s, 330 * f, 105 * f, 0.02, 0.026, 3), 0.9), (slap(r, s, 1750 * f, 0.011, 0.7), 1.5), (tick(r, 3600, 0.0012), 0.9))
    return room(x + blob(r, s, 760 * f, 210, 0.5) * 0.28, 0.25, 0.16, 0.5, 0.004, i + 2)


@sound("hit.big", 0.7, -13.5, 3, most=2, weight=3)
def _(r, i):
    s = 0.7
    x = mix(s, (thump(s, 360, 58, 0.035, 0.075, 4), 1.1), (slap(r, s, 1250, 0.024, 0.6), 2.0), (snap(r, s, 1500, 0.7), 0.6), (dust(r, s, 5200, 420, 0.05), 0.5), (tick(r, 3000, 0.002), 1))
    return room(x + scatter(r, s, curve([(0, 60), (s, 4)], s), lambda r, _: blob(r, 0.09, r.uniform(500, 1100), 260, 0.4)) * 0.16, 0.6, 0.26, 0.45, 0.01, i + 2)


@sound("heavy", 0.5, -15, 2, most=2, weight=2, gap=0.08)
def _(r, i):
    s = 0.5
    return room(mix(s, (thump(s, 260 - 30 * i, 52, 0.05, 0.085, 4.5), 1), (low(slap(r, s, 620, 0.03, 0.6), 1800), 1.6), (whoosh(r, 0.22, 900, 300, 120, 0.1, 0.8), 0.3)), 0.4, 0.2, 0.3)


@sound("hit.land", 0.34, -21, 3, most=3)
def _(r, i):
    s = 0.34
    return mix(s, (thump(s, 170 - 12 * i, 70, 0.025, 0.035, 3), 1), (dust(r, s, 2600, 420, 0.045), 0.8), (rustle(r, s, 240, 0.7) * fall(s, 0.06), 0.5), (stone(r, s, 0.5), 0.25))


@sound("hit.land.big", 0.8, -15, 2, most=2, weight=2)
def _(r, i):
    s = 0.8
    x = mix(s, (thump(s, 210, 46, 0.045, 0.1, 4), 1.1), (stone(r, s, 2.4), 0.8), (dust(r, s, 3600, 260, 0.1), 0.9), (gravel(r, s, curve([(0, 70), (s, 5, 2)], s)) * fall(s, 0.2), 0.5))
    return room(x, 0.7, 0.24, 0.35, 0.012, i + 4)


@sound("launch", 0.55, -16.5, 2, most=2, weight=2)
def _(r, i):
    s = 0.55
    t = curve([(0, 140), (0.34, 620 + 60 * i, -0.6), (s, 760)], s, log=True)
    tone = bite(sine(t) * curve([(0, 1), (0.3, 0.45), (s, 0)], s), 2.2)
    return room(mix(s, (thump(0.3, 300, 80, 0.02, 0.04, 4), 1), (slap(r, s, 1500, 0.013), 1.4), (whoosh(r, 0.5, 260, 2900, 1700, 0.5, 1.1, 0.4), 0.8, 0.02), (tone, 0.35)), 0.4, 0.2)


@sound("slam", 1.05, -12, 2, most=2, weight=4)
def _(r, i):
    s = 1.05
    x = mix(s, (boom(r, s, 210, 42, 0.13, 4, 4600), 1), (stone(r, s, 3.2), 0.9), (snap(r, s, 900, 1.3), 0.5), (gravel(r, s, curve([(0, 130), (0.2, 90), (s, 6, 2)], s), 0.15, 0.8) * fall(s, 0.26), 0.7))
    return room(x, 0.9, 0.25, 0.35, 0.014, i + 6)


@sound("finish", 0.85, -14.5, 1, most=1, weight=6)
def _(r, i):
    s = 0.85
    suck = turned(dust(r, 0.14, 5200, 800, 0.035))
    hang = modes(s, np.array([1, 1.335, 2.0, 2.67, 4.02, 5.33]) * 587, [0.9, 0.8, 0.7, 0.5, 0.4, 0.3], [0.4, 0.5, 0.6, 0.4, 0.3, 0.2], r) * curve([(0, 0), (0.14, 1, 1), (s, 0.5)], s)
    x = mix(s, (suck, 0.35), (slice_(r, 0.3, 1500, 9000, 0.5), 1.0, 0.12), (slice_(r, 0.34, 2200, 11000, 0.6), 1.0, 0.24), (thump(0.4, 420, 70, 0.02, 0.05, 4), 0.8, 0.12), (hang, 0.35, 0.1), (rising(r, 0.6, 110, 230, 0.8), 0.35, 0.22))
    return room(x, 1.2, 0.35, 0.8)


@sound("finish.burst", 1.9, -10.5, 1, most=1, weight=9)
def _(r, i):
    s = 1.9
    ring = chords(r, s, ["D4", "A4", "D5", "F#5", "A5"], bell, 0.012, life=2.2, hard=0.2)
    x = mix(s, (boom(r, s, 260, 38, 0.22, 4, 9000), 1.1), (shards(r, s, curve([(0, 90), (0.5, 30), (s, 3)], s), 1800, 7000, 0.3), 0.45), (ring, 0.32, 0.01), (whoosh(r, 1.0, 3200, 900, 180, 0.08, 0.7), 0.7))
    return room(x, 1.8, 0.3, 0.6, 0.015, 9)


@sound("dash", 0.3, -22, 3, most=2)
def _(r, i):
    return whoosh(r, 0.3, 700, 2700 + 300 * i, 900, 0.28, 1.1, 0.45, 0.35, 0.3) + rustle(r, 0.3, 160) * curve([(0, 0.4), (0.1, 0.5), (0.3, 0)], 0.3)


@sound("spawn", 0.62, -23, 2, most=3)
def _(r, i):
    s = 0.62
    up = scatter(r, s, curve([(0, 16), (0.35, 60), (0.42, 0)], s), lambda r, k: drop(r, 220 * (1 + 3 * k) * r.uniform(0.85, 1.2), 0.1, 1.7, 0.02))
    return room(mix(s, (up, 0.7), (whoosh(r, 0.45, 240, 1100, 700, 0.75, 1.2, 0.1), 0.5), (blob(r, 0.2, 380, 900, 0.2), 0.5, 0.36), (tick(r, 2500, 0.002), 0.5, 0.37)), 0.4, 0.2)


@sound("fall", 0.6, -21.5, 2, most=3)
def _(r, i):
    s = 0.6
    down = sine(curve([(0, 520), (0.4, 130, 1), (s, 90)], s, log=True)) * curve([(0, 0), (0.03, 1), (0.42, 0, 1)], s)
    return room(mix(s, (bite(down, 2), 0.4), (rustle(r, s, curve([(0, 420), (0.35, 120), (s, 10)], s), 0.8), 0.9), (thump(0.25, 150, 62, 0.02, 0.03), 0.7, 0.34), (dust(r, 0.25, 1800, 300, 0.04), 0.6, 0.34)), 0.4, 0.18)


@sound("poof", 0.45, -23, 3, most=3)
def _(r, i):
    s = 0.45
    puff = low(white(r, s), curve([(0, 700), (0.06, 1900, 1), (s, 260, 1)], s, log=True), 0.8) * curve([(0, 0), (0.03, 1), (s, 0, 3)], s)
    return mix(s, (puff, 1), (rustle(r, s, 120, 1.2) * fall(s, 0.12), 0.7), (drop(r, 700 + 90 * i, 0.1, 1.6), 0.25, 0.03))


# ═════════════ barriers and bosses ═════════════


def pane(r, sec, freq, life=0.5):
    """The barrier is a thick page of glass."""
    return modes(sec, freq * np.array([1, 1.58, 2.24, 2.92, 4.11, 5.4]) * r.uniform(0.99, 1.01, 6), life / np.arange(1, 7) ** 0.4, [1, 0.8, 0.6, 0.5, 0.3, 0.2], r)


@sound("barrier.hit", 0.45, -19, 3, most=3)
def _(r, i):
    s = 0.45
    return room(mix(s, (pane(r, s, 330 + 26 * i, 0.34), 0.7), (thump(s, 260, 110, 0.02, 0.03), 0.7), (slap(r, s, 2600, 0.006), 0.8)), 0.5, 0.25, 0.6)


@sound("barrier.crack", 1.0, -14.5, 2, most=2, weight=3)
def _(r, i):
    s = 1.0
    x = mix(s, (snap(r, s, 1900, 1.4), 1), (pane(r, s, 270, 0.9), 0.6), (icing(r, s, curve([(0, 60), (0.3, 110), (s, 6, 1)], s), 5200), 0.7), (thump(s, 230, 70, 0.03, 0.06, 4), 0.9), (shards(r, s, curve([(0, 40), (s, 4)], s)), 0.35))
    return room(x, 0.8, 0.25, 0.7, 0.01, i + 3)


@sound("barrier.break", 2.4, -10.5, 1, most=1, weight=9)
def _(r, i):
    s = 2.4
    late = shards(r, s, curve([(0, 0), (0.25, 60), (1.2, 40), (s, 0)], s), 1300, 6500, 0.35)
    x = mix(s, (shatter(r, s, 2.2), 1), (boom(r, s, 230, 38, 0.24, 4), 1), (pane(r, s, 196, 1.8), 0.6), (late, 0.7), (snap(r, s, 1300, 1.6), 0.8), (chords(r, s, ["D5", "G5", "A5", "D6"], bar, 0.05, life=1.6), 0.22, 0.25))
    return room(x, 1.9, 0.3, 0.75, 0.016, 5)


@sound("boss.fall", 0.62, -17, 1, most=1, weight=4)
def _(r, i):
    s = 0.62
    f = curve([(0, 1500), (s, 260, -0.8)], s, log=True)
    a = curve([(0, 0.05), (s * 0.97, 1, -1.8), (s, 0)], s)
    return (sine(f) * 0.35 + band(white(r, s), f * 1.6, 2.2) * 1.3 + low(tinted(r, s, 3), 300) * 2) * a


@sound("boss.land", 1.8, -10, 2, most=1, weight=8)
def _(r, i):
    s = 1.8
    x = mix(s, (boom(r, s, 190 - 20 * i, 34, 0.26, 4.5, 3800), 1.2), (stone(r, s, 4), 1), (snap(r, s, 700, 1.8), 0.7), (gravel(r, s, curve([(0, 150), (0.4, 80), (s, 4, 1)], s), 0.2, 1.2) * fall(s, 0.45), 0.8), (low(tinted(r, s, 4), 120) * fall(s, 0.5), 2))
    return room(x, 1.7, 0.28, 0.3, 0.018, 7 + i)


# ═════════════ rewards and the player ═════════════


@sound("ink.get", 0.24, -24, 2, climb=True, most=5, gap=0.02)
def _(r, i):
    s = 0.24
    return mix(s, (drop(r, 523, 0.2, 1.5, 0.045), 0.8), (bar(r, 1046.5, s, 0.4, 0.1), 0.35, 0.012), (blob(r, 0.08, 900, 400, 0.5), 0.2))


@sound("coin.get", 0.4, -24, 1, climb=True, most=5, gap=0.02)
def _(r, i):
    s = 0.4
    return mix(s, (modes(s, np.array([1, 1.47, 2.09, 2.83]) * 1318, [0.5, 0.45, 0.3, 0.2], [1, 0.7, 0.4, 0.2], r), 1), (tick(r, 5200, 0.001), 0.5), (modes(s, np.array([1, 1.47]) * 1975, [0.4, 0.3], [0.7, 0.4], r), 1, 0.05))


@sound("page.drop", 0.5, -24, 2)
def _(r, i):
    s = 0.5
    return mix(s, *[(flap(r, 0.13, 1100 - 60 * k), 0.8 - 0.12 * k, 0.09 * k) for k in range(5)])


@sound("page.get", 0.6, -22, 1, climb=True)
def _(r, i):
    s = 0.6
    return room(mix(s, (flap(r, 0.15, 1300), 0.7), (slice_(r, 0.12, 2200, 6500, 0.1), 0.4, 0.03), (bar(r, 783.99, 0.5, 0.8), 0.6, 0.07), (bar(r, 1174.7, 0.45, 0.7), 0.5, 0.12)), 0.5, 0.2)


@sound("level.up", 1.7, -16, 1, most=1, weight=6)
def _(r, i):
    s = 1.7
    x = np.zeros(count(s))
    for k, name in enumerate(["D4", "A4", "D5", "F#5", "A5", "D6"]):
        x += mix(s, (pluck(r, note(name), s, 1.8, 0.75), 0.5, 0.07 * k), (bar(r, note(name) * 2, s, 1.1, 0.15), 0.4, 0.07 * k + 0.01))
    x += mix(s, (whoosh(r, 0.7, 400, 4200, 2600, 0.7, 0.9, 0.5), 0.35), (chords(r, 1.2, ["D5", "A5", "D6"], bell, 0, life=1.4, hard=0.1), 0.3, 0.42), (shards(r, 1.2, 26, 3200, 8000, 0.4), 0.3, 0.42))
    return room(x, 1.4, 0.3, 0.8)


def horns(r, sec, names, start=0.05, bright=1.0):
    """A small brass choir: the brighter the louder."""
    out = np.zeros(count(sec))
    a = curve([(0, 0), (start, 1, 1), (sec * 0.55, 0.8), (sec, 0, 1.5)], sec)
    for name in names:
        f = note(name) * (1 + 0.004 * np.sin(TAU * 5.2 * clock(sec)) * np.minimum(1, clock(sec) / 0.4))
        for k in range(3):
            out += low(saw(f * (1 + (k - 1) * 0.0035), start=r.uniform(0, 1)), (380 + 2600 * a**1.6 * bright), 0.9)
    return out / (len(names) * 2) * a


@sound("rank.draw", 1.0, -19, 1, most=1, weight=5)
def _(r, i):
    s = 1.0
    turn = 1 + 0.35 * np.sin(TAU * 2.6 * clock(s))
    scratch = band(white(r, s), 2400 * turn, 1.6) * (0.5 + 0.5 * np.clip(low(white(r, s), 140) * 8, -1, 1)) * curve([(0, 0), (0.06, 1), (0.85, 0.9), (s, 0)], s)
    return room(mix(s, (scratch, 1.2), (rising(r, 0.95, 146.8, 587, 0.7), 0.35), (shards(r, s, curve([(0, 4), (s, 60)], s), 2600, 8200, 0.25), 0.4)), 0.8, 0.25, 0.8)


@sound("rank.up", 2.8, -12, 1, most=1, weight=9)
def _(r, i):
    s = 2.8
    x = mix(s, (horns(r, 0.32, ["D4", "A4", "D5"]), 0.9), (horns(r, 2.1, ["D4", "F#4", "A4", "D5", "F#5"], 0.04, 1.2), 1.2, 0.22), (horns(r, 2.1, ["D3", "A3"], 0.04), 0.6, 0.22), (thump(0.7, 180, 73, 0.05, 0.12, 3), 0.9, 0.22), (chords(r, 2.3, ["D5", "A5", "D6", "F#6"], bell, 0.03, life=2.4, hard=0.15), 0.28, 0.24), (shards(r, 2.2, curve([(0, 60), (2.2, 6)], 2.2), 3000, 8800, 0.45), 0.4, 0.24))
    return room(x, 2.0, 0.32, 0.7, 0.02, 3)


@sound("hurt", 0.34, -17, 3, most=2, weight=3)
def _(r, i):
    s = 0.34
    return mix(s, (thump(s, 280 - 20 * i, 84, 0.03, 0.04, 4), 1), (low(slap(r, s, 900, 0.016, 0.7), 2600), 1.8), (pulse(curve([(0, 330), (s, 208, 2)], s, log=True), width=0.4) * fall(s, 0.045), 0.18), (rustle(r, s, 260, 0.8) * fall(s, 0.05), 0.5))


@sound("down", 1.7, -15.5, 1, most=1, weight=6)
def _(r, i):
    s = 1.7
    x = np.zeros(count(s))
    for k, name in enumerate(["D4", "Bb3", "G3", "C#3"]):
        x += mix(s, (pluck(r, note(name), s, 1.4, 0.4), 0.7, 0.13 * k), (low(saw(note(name), 1.0), 600) * fall(1.0, 0.18), 0.25, 0.13 * k))
    return room(x + mix(s, (thump(0.6, 130, 44, 0.05, 0.1, 3), 1, 0.52), (rustle(r, 1.1, curve([(0, 160), (1.1, 10)], 1.1), 0.7), 0.5, 0.4)), 1.4, 0.32, 0.3)


@sound("up", 1.3, -16.5, 1, most=1, weight=5)
def _(r, i):
    s = 1.3
    x = np.zeros(count(s))
    for k, name in enumerate(["D3", "A3", "D4", "E4", "A4", "D5", "E5", "A5"]):
        x += mix(s, (pluck(r, note(name), s, 1.5, 0.7), 0.5, 0.05 * k))
    return room(x + mix(s, (whoosh(r, 0.8, 300, 2600, 1800, 0.6, 1.0, 0.3), 0.5), (throat(r, curve([(0, 220), (0.8, 440)], 0.8), 0.8, "ua", 1.0, 0, 0.3) * curve([(0, 0), (0.4, 1), (0.8, 0)], 0.8), 0.25, 0.1)), 1.2, 0.3, 0.6)


@sound("heal", 0.9, -21, 1)
def _(r, i):
    s = 0.9
    return room(mix(s, (bar(r, note("A5"), s, 1.0, 0.08), 0.7), (bar(r, note("D6"), s, 1.0, 0.08), 0.7, 0.11), (bubbles(r, 0.5, 26, 900, 2200), 0.2), (sine(note("D4"), s) * curve([(0, 0), (0.15, 1), (s, 0)], s), 0.25)), 1.0, 0.3, 0.7)


# ═════════════ fire ═════════════


@sound("fire.cast", 0.42, -20, 3, most=3)
def _(r, i):
    s = 0.42
    match = band(white(r, s), curve([(0, 5200), (0.05, 3400), (s, 900, 1)], s, log=True), 0.9) * curve([(0, 0), (0.012, 1), (s, 0, 4)], s)
    return mix(s, (match, 1.6), (thump(s, 230 + 20 * i, 88, 0.04, 0.05, 2.5), 0.7), (roar(r, s, 260, 1, curve([(0, 0), (0.06, 1), (s, 0, 2)], s)), 0.5), (crackle(r, s, 70), 0.5))


@sound("fire.skill1", 1.0, -16, 1, weight=2)
def _(r, i):
    s = 1.0
    return room(mix(s, (whoosh(r, 0.5, 200, 900, 300, 0.4, 0.8, 0.2, 0.9), 1.0), (roar(r, s, 300, 1.2, curve([(0, 0), (0.16, 1, 1), (s, 0, 1.6)], s)), 0.9), (thump(0.5, 170, 58, 0.05, 0.09, 3.5), 0.8, 0.1), (crackle(r, s, 110), 0.7)), 0.6, 0.18, 0.4)


@sound("fire.boom", 1.0, -13, 2, most=2, weight=3)
def _(r, i):
    s = 1.0
    return room(mix(s, (boom(r, s, 220, 44, 0.12, 3.5, 6500), 1), (roar(r, s, 340, 1.2, curve([(0, 0), (0.05, 1), (s, 0, 2.6)], s)), 0.8), (crackle(r, s, curve([(0, 180), (s, 20)], s)), 0.8)), 0.8, 0.2, 0.4, 0.01, 3 + i)


@sound("fire.skill2", 1.35, -15, 1, weight=2)
def _(r, i):
    s = 1.35
    a = curve([(0, 0), (0.12, 0.8, 1), (0.8, 1), (s, 0, 1)], s)
    return room(mix(s, (roar(r, s, 380, 1.4, a, 13), 1), (whoosh(r, s, 260, 1500, 420, 0.55, 0.9, 0.25), 0.7), (crackle(r, s, 160), 0.7)), 0.6, 0.18, 0.4)


@sound("fire.charge", 1.15, -17, 1, most=1, weight=4)
def _(r, i):
    s = 1.15
    return mix(s, (rising(r, s, 98, 392, 0.8), 0.6), (roar(r, s, 300, 1.3, curve([(0, 0.05), (1.1, 1, -2), (s, 0)], s), 16), 0.9), (crackle(r, s, curve([(0, 20), (s, 220, -1)], s)), 0.6))


@sound("fire.burst", 2.4, -10, 1, most=1, weight=8)
def _(r, i):
    s = 2.4
    cry = throat(r, curve([(0, 880), (0.2, 1320, 1), (1.0, 700, 1)], 1.0), 1.0, "ia", 0.7, 0.25, 0.35) * curve([(0, 0), (0.05, 1), (1.0, 0, 1)], 1.0)
    return room(mix(s, (boom(r, s, 260, 36, 0.26, 4.5, 8000), 1.2), (roar(r, s, 420, 1.5, curve([(0, 0), (0.06, 1), (0.8, 0.7), (s, 0, 1.5)], s), 12), 1), (crackle(r, s, curve([(0, 260), (s, 15)], s)), 0.9), (cry, 0.22, 0.04)), 1.6, 0.25, 0.45, 0.015, 4)


# ═════════════ air ═════════════


@sound("air.cast", 0.36, -21, 3, most=3)
def _(r, i):
    s = 0.36
    return mix(s, (whoosh(r, s, 800, 3800 + 250 * i, 1500, 0.3, 1.6, 0.5, 0.2), 1), (whistle(r, 0.3, 1500, 2500 + 200 * i, 1900, 0.3, 0.7), 0.16), (tick(r, 4000, 0.002), 0.3, 0.09))


@sound("air.skill1", 0.95, -17, 1, weight=2)
def _(r, i):
    s = 0.95
    blade = 0.45 + 0.55 * np.sin(TAU * 15 * clock(s)) ** 2
    return room(mix(s, (whoosh(r, s, 700, 2700, 1000, 0.35, 1.5, 0.4) * blade, 1), (whistle(r, s, 1100, 1900, 1300, 0.4, 0.5) * blade, 0.2), (slice_(r, 0.2, 2000, 6500, 0.15), 0.5)), 0.6, 0.2, 0.7)


@sound("air.skill2", 1.45, -15.5, 1, weight=2)
def _(r, i):
    s = 1.45
    a = curve([(0, 0), (0.25, 1, 1), (1.0, 0.9), (s, 0, 1)], s)
    return room(mix(s, (gale(r, s, 700, 3.1, 1.9, 2.6) * a, 1.4), (whistle(r, s, 700, 1250, 820, 0.5, 0.6) * (0.6 + 0.4 * np.sin(TAU * 3.1 * clock(s))), 0.25), (low(tinted(r, s, 4), 200) * a, 1.5)), 0.9, 0.22, 0.6)


@sound("air.charge", 1.15, -17, 1, most=1, weight=4)
def _(r, i):
    s = 1.15
    a = curve([(0, 0.04), (1.1, 1, -2.2), (s, 0)], s)
    return mix(s, (gale(r, s, 800, 4.2, 1.8, 2.4) * a, 1.5), (rising(r, s, 196, 784, 0.8), 0.35), (whistle(r, s, 700, 2100, 2100, 0.95, 0.4), 0.2))


@sound("air.burst", 2.3, -11, 1, most=1, weight=8)
def _(r, i):
    s = 2.3
    a = curve([(0, 0), (0.05, 1), (0.9, 0.7), (s, 0, 1.4)], s)
    choir = sum(whistle(r, 1.8, note(n) * 0.96, note(n), note(n) * 0.98, 0.2, 0.3) for n in ("D5", "A5", "E6"))
    return room(mix(s, (boom(r, s, 200, 44, 0.16, 3, 11000), 0.9), (gale(r, s, 900, 2.4, 1.7, 1.8) * a, 1.5), (whoosh(r, 1.1, 5000, 2200, 400, 0.05, 0.8, 0.6), 0.9), (choir, 0.12, 0.08)), 1.8, 0.28, 0.7, 0.015, 5)


# ═════════════ earth ═════════════


@sound("earth.cast", 0.4, -20, 3, most=3)
def _(r, i):
    s = 0.4
    return mix(s, (stone(r, s, 0.8 + 0.15 * i), 1), (stone(r, 0.3, 0.45), 0.5, 0.05), (gravel(r, s, curve([(0, 80), (s, 10)], s)), 0.5), (thump(s, 170, 74, 0.03, 0.04, 3), 0.6), (whoosh(r, 0.3, 300, 900, 400, 0.3, 0.9, 0.1), 0.3, 0.04))


@sound("earth.skill1", 1.1, -15, 1, weight=2)
def _(r, i):
    s = 1.1
    row = [(stone(r, 0.5, 1.5 + 0.3 * k), 0.65 + 0.09 * k, 0.11 * k) for k in range(6)] + [(thump(0.4, 170, 60 - 3 * k, 0.03, 0.05, 3.5), 0.4 + 0.08 * k, 0.11 * k) for k in range(6)]
    return room(mix(s, *row, (gravel(r, s, 90), 0.6), (low(tinted(r, s, 4), 170) * curve([(0, 0), (0.6, 1), (s, 0)], s), 1.6)), 0.6, 0.2, 0.35)


@sound("earth.crack", 0.7, -16, 2, most=3)
def _(r, i):
    s = 0.7
    return room(mix(s, (snap(r, s, 620 + 60 * i, 1.7), 1), (stone(r, s, 1.6), 0.7), (gravel(r, s, curve([(0, 110), (s, 6, 1)], s)), 0.6), (thump(s, 150, 58, 0.03, 0.05, 3.5), 0.6)), 0.5, 0.2, 0.35)


@sound("earth.skill2", 1.3, -15, 1, weight=2)
def _(r, i):
    s = 1.3
    a = curve([(0, 0), (0.2, 1), (0.9, 0.9), (s, 0, 1)], s)
    grind = band(tinted(r, s, 3), 240 * (1 + 0.5 * drift(r, s, 11)), 1.4) * (0.6 + 0.5 * drift(r, s, 28)) * 4
    return room(mix(s, (bite(grind * a, 2), 1), (gravel(r, s, 130, 0.15, 0.9) * a, 0.8), (low(tinted(r, s, 4), 130) * a, 2), (stone(r, 0.8, 3), 0.8, 0.5)), 0.7, 0.2, 0.3)


@sound("earth.thud", 0.75, -14, 2, most=3, weight=2)
def _(r, i):
    s = 0.75
    return room(mix(s, (thump(s, 190 - 15 * i, 48, 0.04, 0.09, 4), 1.1), (stone(r, s, 2.6), 1), (dust(r, s, 2600, 240, 0.08), 0.6), (gravel(r, s, curve([(0, 70), (s, 4, 2)], s)), 0.5)), 0.6, 0.2, 0.3, 0.01, i + 2)


@sound("earth.charge", 1.15, -17, 1, most=1, weight=4)
def _(r, i):
    s = 1.15
    a = curve([(0, 0.05), (1.1, 1, -2), (s, 0)], s)
    return mix(s, (low(tinted(r, s, 3), 240) * a * (0.7 + 0.4 * drift(r, s, 18)), 3), (gravel(r, s, curve([(0, 20), (s, 240, -1)], s)) * a, 1.2), (rising(r, s, 55, 165, 0.7), 0.6))


@sound("earth.burst", 2.6, -10, 1, most=1, weight=8)
def _(r, i):
    s = 2.6
    rocks = scatter(r, s, curve([(0, 30), (0.5, 26), (1.6, 8), (s, 0)], s), lambda r, _: stone(r, 0.6, r.uniform(0.6, 2.8)))
    return room(mix(s, (boom(r, s, 170, 33, 0.3, 4.5, 3600), 1.2), (snap(r, s, 520, 2.4), 1), (rocks, 0.6), (gravel(r, s, curve([(0, 190), (0.8, 90), (s, 4)], s), 0.15, 0.9), 0.8), (low(tinted(r, s, 4), 110) * fall(s, 0.6), 2.4)), 1.5, 0.24, 0.3, 0.018, 6)


# ═════════════ sound ═════════════


@sound("sound.cast", 0.62, -20, 3, most=4, tune=True)
def _(r, i):
    s = 0.62
    f = note(["D5", "A4", "F5"][i])
    return room(mix(s, (bell(r, f, s, 1.1, 0.4), 0.8), (pluck(r, f / 4, s, 0.7, 0.4), 0.5), (thump(0.2, 220, 110, 0.02, 0.025), 0.35)), 0.7, 0.24, 0.6)


@sound("sound.skill1", 1.2, -15.5, 1, weight=2, tune=True)
def _(r, i):
    s = 1.2
    beat = 0.45 + 0.55 * np.abs(np.sin(TAU * 4 * clock(s)))
    deep = bite(sine(note("D2"), s) * fall(s, 0.3), 3) * beat
    return room(mix(s, (chords(r, s, ["D4", "A4", "D5", "F5"], bell, 0.02, life=1.6, hard=0.3), 0.5), (deep, 0.9), (whoosh(r, 0.8, 300, 1300, 500, 0.4, 1.6, 0.1) * fit(beat, 0.8), 0.6)), 1.0, 0.28, 0.6)


@sound("sound.skill2", 1.3, -15.5, 1, weight=2, tune=True)
def _(r, i):
    s = 1.3
    row = [(bell(r, note(n), 0.9, 1.1, 0.4), 0.5, 0.1 * k) for k, n in enumerate(["D4", "F4", "A4", "D5", "F5"])]
    return room(mix(s, *row, (low(saw(note("D2"), s) + saw(note("D2") * 1.006, s), 700) * curve([(0, 0), (0.1, 1), (s, 0, 1)], s), 0.4)), 1.0, 0.28, 0.6)


@sound("sound.scale", 0.45, -20, 1, climb=True, most=5, tune=True)
def _(r, i):
    s = 0.45
    return room(mix(s, (bell(r, note("D5"), s, 0.9, 0.4), 0.8), (bar(r, note("D6"), s, 0.6), 0.3)), 0.6, 0.22, 0.6)


@sound("sound.charge", 1.15, -17, 1, most=1, weight=4)
def _(r, i):
    s = 1.15
    back = turned(chords(r, s, ["D4", "F4", "A4", "D5"], bell, 0, life=1.5, hard=0))
    return mix(s, (back, 0.7), (rising(r, s, 73.4, 293.7, 0.7), 0.5))


@sound("sound.burst", 2.8, -10, 1, most=1, weight=8)
def _(r, i):
    s = 2.8
    return room(mix(s, (bell(r, note("D3"), s, 4.5, 0.9), 1.1), (bell(r, note("A3"), s, 3.5, 0.4), 0.5, 0.03), (bell(r, note("D5"), s, 2.5, 0.3), 0.35, 0.06), (boom(r, s, 180, 36.7, 0.28, 4, 3000), 0.9), (whoosh(r, 1.2, 2200, 700, 160, 0.06, 1.4), 0.5)), 2.2, 0.32, 0.6, 0.02, 8)


# ═════════════ paper ═════════════


@sound("paper.cast", 0.32, -21, 3, most=3)
def _(r, i):
    s = 0.32
    return mix(s, (flap(r, 0.1, 1400 + 120 * i), 0.6), (slice_(r, 0.26, 1700, 6500 + 500 * i, 0.12), 0.9, 0.03), (rustle(r, s, 160) * fall(s, 0.09), 0.5))


@sound("paper.skill1", 0.95, -17, 1, weight=2)
def _(r, i):
    s = 0.95
    birds = [(flap(r, 0.12, r.uniform(800, 1700)), r.uniform(0.4, 0.9), 0.048 * k + r.uniform(0, 0.02)) for k in range(16)]
    return room(mix(s, *birds, (whoosh(r, s, 500, 2100, 900, 0.4, 1.1, 0.3), 0.6), (rustle(r, s, 300) * curve([(0, 0.2), (0.4, 1), (s, 0)], s), 0.6)), 0.4, 0.16, 0.6)


@sound("paper.flap", 0.2, -23, 4, most=4)
def _(r, i):
    return mix(0.2, (flap(r, 0.18, [900, 1050, 1200, 980][i]), 1))


@sound("paper.skill2", 1.1, -16, 1, weight=2)
def _(r, i):
    s = 1.1
    folds = [(mix(0.2, (slap(r, 0.2, 1500 - 160 * k, 0.012), 1.8), (thump(0.2, 230 - 20 * k, 92, 0.02, 0.028), 0.7), (rustle(r, 0.2, 500) * fall(0.2, 0.05), 0.9)), 0.7 + 0.12 * k, [0, 0.14, 0.27, 0.39, 0.52][k]) for k in range(5)]
    return room(mix(s, *folds, (whoosh(r, 0.6, 400, 1500, 500, 0.5, 1.0, 0.2), 0.5, 0.4)), 0.4, 0.18, 0.5)


@sound("paper.cut", 0.42, -17, 3, most=3)
def _(r, i):
    s = 0.42
    return room(mix(s, (slice_(r, 0.32, 1900, 8800 + 700 * i, 0.3), 1.2), (tick(r, 3500, 0.002), 0.8, 0.05), (rustle(r, s, 220, 1.2) * fall(s, 0.1), 0.6, 0.04)), 0.4, 0.18, 0.8)


@sound("paper.charge", 1.15, -17.5, 1, most=1, weight=4)
def _(r, i):
    s = 1.15
    a = curve([(0, 0.05), (1.1, 1, -2), (s, 0)], s)
    beat = 0.4 + 0.6 * np.abs(np.sin(np.cumsum(curve([(0, 7), (s, 24)], s)) * math.pi / SR))
    return mix(s, (rustle(r, s, curve([(0, 150), (s, 900, -1)], s)) * a, 1.2), (band(white(r, s), curve([(0, 600), (s, 2600)], s, log=True), 1.2) * a * beat, 1.6), (rising(r, s, 130.8, 523, 0.6), 0.3))


@sound("paper.burst", 2.2, -11, 1, most=1, weight=8)
def _(r, i):
    s = 2.2
    pages = [(flap(r, 0.15, r.uniform(600, 1700)), r.uniform(0.3, 0.9), 0.08 + r.uniform(0, 1.5) ** 1.3) for _ in range(42)]
    tear = band(white(r, 0.7), curve([(0, 900), (0.7, 3800)], 0.7, log=True), 1.0) * (np.clip(low(white(r, 0.7), 70) * 12, 0, 1)) * curve([(0, 1), (0.7, 0, 1)], 0.7)
    return room(mix(s, (boom(r, s, 230, 46, 0.14, 3.5, 7000), 0.9), (slice_(r, 0.5, 1200, 9500, 0.45), 1.4), (tear, 1.6, 0.03), *pages, (rustle(r, s, curve([(0, 700), (s, 30)], s)), 0.7)), 1.2, 0.22, 0.6, 0.012, 7)


# ═════════════ glass ═════════════


@sound("glass.cast", 0.5, -20.5, 3, most=3)
def _(r, i):
    s = 0.5
    f = [1174.7, 1396.9, 1046.5][i]
    return room(mix(s, (glass(r, f, s, 0.55), 0.9), (glass(r, f * 1.498, 0.45, 0.4, 0.2), 0.4, 0.03), (whoosh(r, 0.26, 1200, 4200, 2200, 0.3, 1.3, 0.4, 0.1), 0.5)), 0.6, 0.22, 0.8)


@sound("glass.skill1", 1.0, -16.5, 1, weight=2)
def _(r, i):
    s = 1.0
    pour = low(tinted(r, s, 2), curve([(0, 500), (0.5, 1200), (s, 600)], s, log=True), 2.5) * curve([(0, 0), (0.1, 1), (s, 0, 1)], s)
    return room(mix(s, (pour, 1.6), (shards(r, s, curve([(0, 14), (0.5, 70), (s, 8)], s), 1400, 6500, 0.35), 0.8), (whoosh(r, 0.6, 400, 1900, 900, 0.4, 1.0, 0.2), 0.7), (glass(r, 659, 0.9, 0.9), 0.35, 0.1)), 0.7, 0.22, 0.75)


@sound("glass.break", 0.8, -14.5, 3, most=3, weight=2)
def _(r, i):
    s = 0.8
    return room(mix(s, (shatter(r, s, 0.9 + 0.25 * i), 1), (thump(0.3, 260, 100, 0.02, 0.03, 3), 0.5)), 0.6, 0.2, 0.85, 0.008, i + 3)


@sound("glass.skill2", 1.2, -17, 1, weight=2)
def _(r, i):
    s = 1.2
    rub = sum(sine(f * (1 + 0.002 * drift(r, s, 5)), None) * g for f, g in ((np.full(count(s), 698.5), 1), (np.full(count(s), 1047.0), 0.5), (np.full(count(s), 1398.0), 0.35)))
    rub *= curve([(0, 0), (0.45, 1, -1), (0.9, 0.8), (s, 0, 1)], s) * (0.8 + 0.2 * np.sin(TAU * 6.5 * clock(s)))
    return room(mix(s, (rub, 0.45), (bubbles(r, s, 16, 380, 1100), 0.6), (glass(r, 1398, 0.7, 0.7), 0.4, 0.5), (whoosh(r, s, 300, 1100, 500, 0.6, 1.2, 0.1), 0.4)), 0.9, 0.3, 0.8)


@sound("glass.bubble", 0.36, -21, 3, most=4)
def _(r, i):
    s = 0.36
    f = [620, 740, 830][i]
    return room(mix(s, (drop(r, f, 0.13, 1.7, 0.03), 1), (glass(r, f * 2.1, s, 0.35, 0.2), 0.5, 0.02)), 0.4, 0.2, 0.8)


@sound("glass.charge", 1.15, -17.5, 1, most=1, weight=4)
def _(r, i):
    s = 1.15
    a = curve([(0, 0.03), (1.1, 1, -2), (s, 0)], s)
    rub = sum(sine(note(n) * (1 + 0.0025 * drift(r, s, 6))) * g for n, g in (("D5", 1), ("A5", 0.7), ("D6", 0.6), ("F6", 0.4)))
    return room(mix(s, (rub * a, 0.35), (rising(r, s, 146.8, 587, 0.8), 0.35), (icing(r, s, curve([(0, 10), (s, 130)], s), 7000) * a, 0.6)), 0.6, 0.2, 0.9)


@sound("glass.burst", 2.4, -11, 1, most=1, weight=8)
def _(r, i):
    s = 2.4
    late = shards(r, s, curve([(0, 0), (0.2, 90), (1.3, 40), (s, 0)], s), 1600, 7800, 0.4)
    return room(mix(s, (shatter(r, s, 2.4), 1.2), (boom(r, s, 230, 44, 0.16, 3.5, 5200), 0.9), (late, 0.8), (chords(r, s, ["D5", "A5", "D6", "F6"], glass, 0.02, life=2.0), 0.35, 0.02)), 1.8, 0.28, 0.85, 0.015, 8)


# ═════════════ storm ═════════════


@sound("storm.cast", 0.36, -20, 3, most=3)
def _(r, i):
    s = 0.36
    return mix(s, (zap(r, 0.26, 5600 + 500 * i, 520), 0.8), (sizzle(r, s, 220) * fall(s, 0.09), 0.6), (thump(s, 260, 100, 0.02, 0.026, 3), 0.5), (tick(r, 3500, 0.002), 1))


@sound("storm.skill1", 0.95, -15.5, 1, weight=2)
def _(r, i):
    s = 0.95
    return room(mix(s, *[(zap(r, 0.3, 6500 - 500 * k, 380), 0.7, 0.13 * k) for k in range(5)], (sizzle(r, s, 260), 0.5), (thump(0.5, 200, 60, 0.03, 0.08, 4), 0.8, 0.02)), 0.6, 0.18, 0.6)


@sound("storm.zap", 0.32, -18, 4, most=4)
def _(r, i):
    s = 0.32
    return mix(s, (zap(r, 0.24, [6800, 5600, 7600, 6100][i], 300), 1), (slap(r, s, 2600, 0.007, 0.6), 1.5), (thump(s, 300, 90, 0.015, 0.03, 3.5), 0.6))


@sound("storm.skill2", 1.35, -15, 1, weight=2)
def _(r, i):
    s = 1.35
    a = curve([(0, 0), (0.15, 1), (0.95, 0.9), (s, 0, 1)], s)
    return room(mix(s, (zap(r, s, 2400, 700, a, 500), 0.6), (sizzle(r, s, 300) * a, 0.6), (low(tinted(r, s, 3), 260) * a * (0.6 + 0.5 * drift(r, s, 12)), 3)), 0.8, 0.2, 0.5)


@sound("storm.thunder", 1.9, -11.5, 2, most=2, weight=4)
def _(r, i):
    return room(thunder(r, 1.9, 1.0 + 0.3 * i), 1.6, 0.25, 0.4, 0.02, 5 + i)


@sound("storm.charge", 1.15, -17, 1, most=1, weight=4)
def _(r, i):
    s = 1.15
    a = curve([(0, 0.05), (1.1, 1, -2), (s, 0)], s)
    return mix(s, (zap(r, s, 700, 3200, a, 300), 0.5), (sizzle(r, s, curve([(0, 40), (s, 420, -1)], s)) * a, 0.7), (rising(r, s, 82.4, 329.6, 1.2), 0.6))


@sound("storm.burst", 2.7, -9.5, 1, most=1, weight=8)
def _(r, i):
    s = 2.7
    return room(mix(s, (thunder(r, s, 1.6), 1.2), (boom(r, s, 220, 36, 0.26, 4.5, 9000), 0.9), *[(zap(r, 0.35, 8000 - 700 * k, 260), 0.6, 0.12 + 0.17 * k) for k in range(4)]), 2.0, 0.26, 0.45, 0.02, 9)


# ═════════════ frost ═════════════


@sound("frost.cast", 0.5, -21, 3, most=3)
def _(r, i):
    s = 0.5
    breath = band(white(r, s), curve([(0, 2600), (0.12, 5200), (s, 3600)], s, log=True), 1.0) * curve([(0, 0), (0.04, 1), (s, 0, 3.5)], s)
    f = [2093, 2489, 1865][i]
    return room(mix(s, (breath, 1.2), (modes(s, np.array([1, 1.41, 1.89, 2.61]) * f, [0.5, 0.4, 0.3, 0.2], [0.8, 0.6, 0.4, 0.3], r), 0.4), (icing(r, s, curve([(0, 90), (s, 10)], s)), 0.6)), 0.7, 0.24, 0.9)


@sound("frost.skill1", 1.0, -16, 1, weight=2)
def _(r, i):
    s = 1.0
    row = [(mix(0.4, (snap(r, 0.4, 2100 + 150 * k, 0.7), 0.7), (modes(0.4, np.array([1, 1.52, 2.3]) * (1300 + 130 * k), [0.4, 0.3, 0.2], [1, 0.6, 0.4], r), 0.5)), 0.7, 0.1 * k) for k in range(6)]
    return room(mix(s, *row, (icing(r, s, 120), 0.7), (whoosh(r, 0.8, 900, 3800, 2000, 0.4, 1.0, 0.5), 0.5), (thump(0.4, 200, 78, 0.03, 0.05, 3), 0.5)), 0.7, 0.22, 0.9)


@sound("frost.grow", 0.8, -19, 2, most=3)
def _(r, i):
    s = 0.8
    return room(mix(s, (icing(r, s, curve([(0, 40), (0.6, 260, -1), (s, 0)], s), 7600), 1), (modes(s, np.array([1, 1.34, 1.79]) * 1568, [0.8, 0.7, 0.5], [0.3, 0.3, 0.2], r) * curve([(0, 0), (0.6, 1), (s, 0.4)], s), 0.4)), 0.6, 0.22, 0.95)


@sound("frost.skill2", 1.25, -16, 1, weight=2)
def _(r, i):
    s = 1.25
    a = curve([(0, 0), (0.25, 1), (0.85, 0.9), (s, 0, 1)], s)
    return room(mix(s, (gale(r, s, 1500, 1.7, 1.5, 3.5) * a, 1.2), (icing(r, s, 140, 8000) * a, 0.8), (modes(s, np.array([1, 1.5, 2.02, 2.99]) * 1245, [1.2, 1, 0.8, 0.6], [0.4, 0.3, 0.3, 0.2], r), 0.3, 0.1)), 1.0, 0.28, 0.95)


@sound("frost.crack", 0.6, -15, 3, most=3, weight=2)
def _(r, i):
    s = 0.6
    return room(mix(s, (snap(r, s, 1700 + 200 * i, 1.1), 1), (shards(r, s, curve([(0, 90), (s, 6, 2)], s), 2300, 8400, 0.16), 0.6), (thump(0.3, 240, 86, 0.02, 0.03, 3.5), 0.6)), 0.5, 0.2, 0.9, 0.007, i + 2)


@sound("frost.charge", 1.15, -17.5, 1, most=1, weight=4)
def _(r, i):
    s = 1.15
    a = curve([(0, 0.04), (1.1, 1, -2), (s, 0)], s)
    return room(mix(s, (icing(r, s, curve([(0, 30), (s, 380, -1)], s), 8200) * a, 1), (band(white(r, s), curve([(0, 1300), (s, 5200)], s, log=True), 2.2) * a, 1.3), (rising(r, s, 220, 880, 0.7), 0.3)), 0.6, 0.2, 0.95)


@sound("frost.burst", 2.4, -11, 1, most=1, weight=8)
def _(r, i):
    s = 2.4
    late = shards(r, s, curve([(0, 0), (0.25, 80), (1.2, 36), (s, 0)], s), 2100, 8800, 0.35)
    return room(mix(s, (snap(r, s, 1300, 2.0), 1.4), (shatter(r, s, 1.7), 0.8), (boom(r, s, 210, 40, 0.18, 4, 9000), 0.9), (late, 0.7), (modes(s, np.array([1, 1.5, 2, 2.67, 4]) * 587.3, [2.4, 2.1, 1.8, 1.3, 1], [0.6, 0.5, 0.5, 0.4, 0.3], r), 0.4)), 2.0, 0.32, 0.95, 0.015, 6)


# ═════════════ ink ═════════════


@sound("ink.cast", 0.36, -20.5, 3, most=3)
def _(r, i):
    s = 0.36
    return mix(s, (blob(r, 0.22, 720 + 70 * i, 190, 0.8), 0.9), (stroke(r, 0.28, 800, 2600, 0.5), 0.5, 0.02), (thump(s, 200, 88, 0.03, 0.03, 2.5), 0.5))


@sound("ink.skill1", 1.0, -15.5, 1, weight=2)
def _(r, i):
    s = 1.0
    return room(mix(s, (stroke(r, 0.6, 500, 1900, 1.0), 0.9), (blob(r, 0.4, 560, 82, 1.2), 1.1, 0.3), (thump(0.5, 180, 55, 0.04, 0.08, 4), 0.8, 0.3), (bubbles(r, 0.7, curve([(0, 60), (0.7, 10)], 0.7), 180, 900), 0.6, 0.32)), 0.7, 0.22, 0.4)


@sound("ink.splat", 0.42, -17.5, 4, most=4)
def _(r, i):
    s = 0.42
    f = [1, 0.86, 1.15, 0.94][i]
    drops = scatter(r, s, curve([(0, 60), (s, 6)], s), lambda r, _: blob(r, 0.07, r.uniform(700, 1500), 420, 0.3))
    return mix(s, (blob(r, 0.3, 620 * f, 105 * f, 1.3), 1), (slap(r, s, 1050 * f, 0.014, 0.7), 1.4), (drops, 0.35), (thump(s, 210 * f, 70, 0.03, 0.04, 3), 0.7))


@sound("ink.skill2", 1.2, -16, 1, weight=2)
def _(r, i):
    s = 1.2
    return room(mix(s, (stroke(r, 1.1, 420, 2400, 1.2), 1.2), (whoosh(r, 1.0, 180, 900, 300, 0.5, 0.9, 0.1, 0.9), 0.7), (blob(r, 0.35, 420, 70, 1), 0.9, 0.72)), 0.7, 0.22, 0.4)


@sound("ink.stroke", 0.55, -18, 3, most=3)
def _(r, i):
    s = 0.55
    return room(mix(s, (stroke(r, 0.48, 700 + 80 * i, 2500, 0.8), 1), (blob(r, 0.16, 500, 200, 0.6), 0.4, 0.3)), 0.4, 0.16, 0.5)


@sound("ink.charge", 1.15, -17, 1, most=1, weight=4)
def _(r, i):
    s = 1.15
    a = curve([(0, 0.05), (1.1, 1, -2), (s, 0)], s)
    return mix(s, (bubbles(r, s, curve([(0, 20), (s, 190, -1)], s), 150, 900) * a, 1.3), (low(tinted(r, s, 2), curve([(0, 200), (s, 1300)], s, log=True), 3.0) * a, 2), (rising(r, s, 61.7, 246.9, 0.7), 0.6))


@sound("ink.burst", 2.5, -10.5, 1, most=1, weight=8)
def _(r, i):
    s = 2.5
    splats = [(blob(r, 0.3, r.uniform(400, 900), r.uniform(70, 160), 1.2), r.uniform(0.3, 0.8), 0.1 + r.uniform(0, 1.3)) for _ in range(12)]
    hum = sum(throat(r, np.full(count(1.8), note(n)), 1.8, "ou", 1.1, 0, 0.25, 0.006) for n in ("D3", "A3", "D4")) * curve([(0, 0), (0.3, 1), (1.8, 0, 1)], 1.8)
    return room(mix(s, (boom(r, s, 190, 35, 0.28, 4.5, 3600), 1.1), (blob(r, 0.7, 700, 48, 1.6), 1.2), (surge(r, s, curve([(0, 0), (0.1, 1), (s, 0, 2)], s), 0.7), 0.7), *splats, (hum, 0.16, 0.1)), 1.8, 0.28, 0.4, 0.018, 7)


# ═════════════ water ═════════════


@sound("water.cast", 0.4, -20.5, 3, most=3)
def _(r, i):
    s = 0.4
    return mix(s, (splash(r, 0.34, 0.45), 0.6), (drop(r, 420 + 70 * i, 0.16, 2.1, 0.035), 0.9), (drop(r, 700 + 90 * i, 0.12, 1.8, 0.025), 0.5, 0.06), (whoosh(r, 0.25, 600, 1900, 900, 0.3, 1.2, 0.2), 0.35))


@sound("water.skill1", 1.05, -16, 1, weight=2)
def _(r, i):
    s = 1.05
    return room(mix(s, (surge(r, s, curve([(0, 0), (0.25, 1, 1), (s, 0, 1.5)], s)), 1), (splash(r, 0.8, 1.3), 0.9, 0.14), (bubbles(r, s, 70), 0.6), (thump(0.4, 180, 62, 0.04, 0.06, 3), 0.6, 0.14)), 0.6, 0.2, 0.55)


@sound("water.skill2", 1.3, -16, 1, weight=2)
def _(r, i):
    s = 1.3
    turn = 0.7 + 0.3 * np.sin(TAU * 2.8 * clock(s))
    return room(mix(s, (surge(r, s, curve([(0, 0), (0.3, 1), (0.9, 0.9), (s, 0)], s)) * turn, 1.2), (bubbles(r, s, 90, 240, 1700), 0.8), (whoosh(r, s, 260, 1000, 380, 0.5, 1.3, 0.1), 0.5)), 0.7, 0.22, 0.55)


@sound("water.splash", 0.6, -17.5, 3, most=3)
def _(r, i):
    return room(mix(0.6, (splash(r, 0.6, 0.8 + 0.25 * i), 1), (thump(0.3, 220, 86, 0.03, 0.035, 2.5), 0.5)), 0.4, 0.18, 0.6)


@sound("water.wave", 1.6, -14.5, 1, most=2, weight=3)
def _(r, i):
    s = 1.6
    return room(mix(s, (surge(r, s, curve([(0, 0), (0.6, 1, -1), (s, 0, 1.4)], s), 1.4), 1.3), (splash(r, 0.9, 2), 0.9, 0.55), (low(tinted(r, s, 4), 170) * curve([(0, 0), (0.6, 1), (s, 0)], s), 1.8)), 0.9, 0.22, 0.5)


@sound("water.slam", 1.2, -12.5, 1, most=2, weight=4)
def _(r, i):
    s = 1.2
    return room(mix(s, (boom(r, s, 200, 42, 0.13, 4, 4200), 0.9), (splash(r, 1.1, 2.4), 1.3), (surge(r, s, curve([(0, 0), (0.1, 1), (s, 0, 2)], s)), 0.6)), 0.9, 0.22, 0.5)


@sound("water.charge", 1.15, -17, 1, most=1, weight=4)
def _(r, i):
    s = 1.15
    a = curve([(0, 0.05), (1.1, 1, -2), (s, 0)], s)
    return mix(s, (bubbles(r, s, curve([(0, 25), (s, 260, -1)], s), 260, 1800) * a, 1.2), (surge(r, s, a, 1.2), 0.8), (rising(r, s, 110, 440, 0.6), 0.35))


@sound("water.burst", 2.5, -10.5, 1, most=1, weight=8)
def _(r, i):
    s = 2.5
    song = throat(r, curve([(0, 220), (0.5, 330, 1), (1.5, 180, 1)], 1.5), 1.5, "uo", 1.3, 0, 0.1, 0.02) * curve([(0, 0), (0.2, 1), (1.5, 0, 1)], 1.5)
    return room(mix(s, (boom(r, s, 190, 36, 0.26, 4, 4200), 1), (surge(r, s, curve([(0, 0), (0.12, 1), (1.2, 0.7), (s, 0, 1)], s), 1.6), 1.3), (splash(r, 1.6, 2.6), 1.2), (song, 0.2, 0.1)), 1.7, 0.26, 0.5, 0.015, 5)
