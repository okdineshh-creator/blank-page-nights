"""Ember Hound and Infernal Overlord: their voices and the sounds of their attacks. And sounds that may go on for long."""
from effects import LIST, horns, sound  # noqa: F401
from loop import choir, crash, drum
from parts import *


def bark(r, sec, pitch, size=0.95):
    f = curve([(0, pitch * 0.8), (0.035, pitch * 1.6, 1), (0.09, pitch * 1.35), (sec, pitch * 0.7, 1)], sec, log=True)
    a = curve([(0, 0), (0.008, 1), (0.1, 0.8), (min(sec, 0.2), 0, 1), (sec, 0)], sec)
    return throat(r, f, sec, "oae", size, 0.75, 0.5, 0.0) * a


def tear(r, sec, bright=1.0):
    """Thick paper ripped apart."""
    grain = 0.25 + 0.75 * np.clip(low(white(r, sec), 170) * 7, 0, 1)
    return (band(white(r, sec), curve([(0, 1500 * bright), (sec, 3600 * bright)], sec, log=True), 0.9) * 1.6 + rustle(r, sec, 700, bright)) * grain * curve([(0, 0), (sec * 0.1, 1), (sec * 0.8, 0.8), (sec, 0)], sec)


# ═════════════ Ember Hound ═════════════


@sound("emberhound.cry", 0.8, -18, 2, most=2, gap=0.3)
def _(r, i):
    s = 0.8
    return room(mix(s, (bark(r, 0.3, 250 + 24 * i), 1), (bark(r, 0.34, 236 + 24 * i), 0.9, 0.27), (crackle(r, s, 50) * fall(s, 0.3), 0.35)), 0.7, 0.22, 0.5)


@sound("emberhound.roar", 2.1, -13.5, 1, most=1, weight=5)
def _(r, i):
    s = 2.1
    f = curve([(0, 190), (0.28, 430, 1), (0.9, 520), (1.5, 440), (s, 250, 1)], s, log=True)
    a = curve([(0, 0), (0.12, 0.9), (1.3, 1), (s, 0, 1)], s)
    howl = throat(r, f, s, "uoau", 1.05, 0.25, 0.2, 0.016) + 0.6 * throat(r, f * 0.5, s, "oao", 1.3, 0.7, 0.3, 0.01)
    return room(mix(s, (howl * a, 1), (roar(r, s, 330, 1.4, a), 0.7), (crackle(r, s, 70) * a, 0.6), (thump(0.5, 170, 66, 0.05, 0.1, 3), 0.7)), 1.5, 0.32, 0.5, 0.014, 4)


@sound("emberhound.growl", 1.1, -21, 2, most=1, gap=0.6)
def _(r, i):
    s = 1.1
    f = curve([(0, 74 + 6 * i), (0.4, 92 + 6 * i), (s, 70)], s)
    a = curve([(0, 0), (0.15, 1), (0.8, 0.8), (s, 0)], s)
    return mix(s, (throat(r, f, s, "uoe", 1.1, 1.0, 0.45, 0.0) * a, 1), (crackle(r, s, 30) * a, 0.4))


@sound("emberhound.run", 0.66, -20.5, 2, most=2)
def _(r, i):
    s = 0.66
    at = [0.0, 0.07, 0.2, 0.27, 0.4, 0.47]
    paws = [(mix(0.14, (thump(0.14, 200 - 8 * (k % 3), 92, 0.012, 0.018, 2.6), 1), (stone(r, 0.12, 0.35), 0.35)), 0.8 if k % 2 else 1, t + r.uniform(0, 0.01)) for k, t in enumerate(at)]
    return mix(s, *paws, (crackle(r, s, 90), 0.5), (sizzle(r, s, 70), 0.3))


@sound("emberhound.bite", 0.44, -16.5, 3, most=3)
def _(r, i):
    s = 0.44
    return room(mix(s, (wood(r, [610, 690, 560][i], 0.14, 0.05, 1.2), 1), (wood(r, 1040, 0.1, 0.03, 0.8), 0.5, 0.012), (thump(0.2, 230, 88, 0.02, 0.03, 3), 0.9), (roar(r, s, 480, 1.4, curve([(0, 0), (0.03, 1), (s, 0, 3)], s)), 0.7, 0.01), (sizzle(r, 0.4, curve([(0, 260), (0.4, 10, 2)], 0.4)), 0.4, 0.01)), 0.5, 0.18, 0.5)


@sound("emberhound.bark", 0.62, -14.5, 3, most=3, gap=0.05, weight=3)
def _(r, i):
    s = 0.62
    return room(mix(s, (bark(r, 0.3, [262, 292, 246][i]), 1.1), (thump(0.4, 210, 62, 0.03, 0.06, 3.6), 0.9, 0.02), (roar(r, s, 420, 1.5, curve([(0, 0), (0.03, 1), (s, 0, 3)], s)), 0.9, 0.02), (crackle(r, s, 110) * fall(s, 0.16), 0.5, 0.03)), 0.7, 0.22, 0.5)


@sound("emberhound.flare", 0.7, -17, 1, most=1, weight=2)
def _(r, i):
    s = 0.7
    a = curve([(0, 0), (0.3, 1, -1), (s, 0, 1.6)], s)
    return room(mix(s, (whoosh(r, 0.6, 260, 2400, 900, 0.5, 0.9, 0.3, 0.7), 0.8), (roar(r, s, 460, 1.6, a), 1), (crackle(r, s, 130) * a, 0.7), (tick(r, 2600, 0.002, 0.03), 0.6)), 0.6, 0.2, 0.55)


@sound("emberhound.leap", 0.8, -15.5, 1, most=1, weight=3)
def _(r, i):
    s = 0.8
    a = curve([(0, 0), (0.3, 1, -1), (s, 0, 1)], s)
    return room(mix(s, (thump(0.24, 200, 82, 0.02, 0.035, 3), 0.7), (whoosh(r, 0.75, 190, 1700, 420, 0.45, 0.8, 0.2, 0.9), 1.1), (roar(r, s, 380, 1.5, a), 0.9), (throat(r, curve([(0, 210), (0.3, 330), (s, 240)], s, log=True), s, "oa", 1.0, 0.8, 0.5) * a, 0.35)), 0.7, 0.2, 0.45)


# ═════════════ Infernal Overlord ═════════════


def beast_of_fire(r, sec, points, a, vowels="oaou"):
    """Three throats, the lowest as big as a house."""
    f = curve(points, sec, log=True)
    return (throat(r, f, sec, vowels, 2.4, 1.0, 0.4, 0.004) + 0.8 * throat(r, f * 1.5, sec, vowels, 1.8, 0.8, 0.3, 0.006) + 0.5 * throat(r, f * 3.02, sec, vowels, 1.3, 0.6, 0.25, 0.01)) * a


@sound("overlord.cry", 1.7, -15, 1, most=1, weight=4)
def _(r, i):
    s = 1.7
    a = curve([(0, 0), (0.2, 1), (1.1, 0.8), (s, 0, 1)], s)
    return room(mix(s, (beast_of_fire(r, s, [(0, 46), (0.5, 60), (s, 40)], a, "uou"), 1), (crackle(r, s, 60) * a, 0.5), (low(tinted(r, s, 5), 130) * a, 1.4)), 1.4, 0.3, 0.35)


@sound("overlord.roar", 3.4, -10.5, 1, most=1, weight=9)
def _(r, i):
    s = 3.4
    a = curve([(0, 0), (0.14, 1), (2.0, 0.95), (s, 0, 1)], s)
    dark = choir(r, 3.0, ["D3", "F3", "A3"], "oa", 0.3, 1.4)
    return room(mix(s, (beast_of_fire(r, s, [(0, 52), (0.4, 84, 1), (1.6, 74), (s, 40, 1)], a), 1.2), (roar(r, s, 210, 1.6, a), 1.0), (boom(r, 1.8, 160, 31, 0.3, 4.6, 3600), 0.8), (dark, 0.45, 0.1), (snap(r, 0.8, 700, 2.4), 0.5, 0.05), (crackle(r, s, 120) * a, 0.6)), 2.4, 0.3, 0.4, 0.02, 9)


@sound("overlord.glide", 0.8, -17, 2, most=2)
def _(r, i):
    s = 0.8
    a = curve([(0, 0), (0.12, 1), (0.5, 0.8), (s, 0)], s)
    drag = band(tinted(r, s, 3), curve([(0, 210), (0.4, 330 + 40 * i), (s, 200)], s), 1.0) * (0.5 + 0.6 * drift(r, s, 30)) * 4
    return room(mix(s, (drag * a, 1), (gravel(r, s, 70, 0.3, 1.2) * a, 0.7), (low(tinted(r, s, 5), 120) * a, 1.6), (crackle(r, s, 50) * a, 0.4), (thump(0.4, 150, 52, 0.04, 0.08, 3.6), 0.9)), 0.8, 0.22, 0.35)


@sound("overlord.claw", 1.1, -13, 2, most=2, weight=4)
def _(r, i):
    s = 1.1
    cuts = []
    for k in range(3):
        at = 0.055 * k
        cuts += [(slice_(r, 0.4, 700 + 90 * i, 3600, 0.2), 1.0, at), (tear(r, 0.5, 0.75 + 0.1 * k), 0.8, at + 0.02)]
    return room(mix(s, *cuts, (whoosh(r, 0.6, 130, 700, 200, 0.35, 0.9, 0.05, 1.0), 1.1), (thump(0.6, 170, 48, 0.045, 0.1, 4.2), 1.1, 0.12), (roar(r, 0.8, 330, 1.4, curve([(0, 0), (0.06, 1), (0.8, 0, 2)], 0.8)), 0.7, 0.12), (crackle(r, 0.8, 120) * fall(0.8, 0.2), 0.5, 0.15)), 0.9, 0.22, 0.45)


@sound("overlord.breath", 1.0, -15.5, 1, most=1, weight=4)
def _(r, i):
    s = 1.0
    a = curve([(0, 0.02), (0.88, 1, -1.8), (0.93, 0), (s, 0)], s)
    air = band(white(r, s), curve([(0, 220), (0.9, 1500, -1), (s, 1500)], s, log=True), 1.3) * 1.6 + band(tinted(r, s, 2), curve([(0, 90), (0.9, 420), (s, 420)], s, log=True), 1.6) * 2.4
    return room(mix(s, (air * a, 1.2), (turned(roar(r, s, 300, 1.6, turned(a))), 0.9), (throat(r, curve([(0, 44), (s, 66)], s), s, "uo", 2.3, 0.9, 0.6) * a, 0.7), (icing(r, s, curve([(0, 0), (0.9, 180, -1), (s, 0)], s), 8600) * a, 0.35)), 0.5, 0.12, 0.45)


@sound("overlord.crown", 1.1, -13.5, 1, most=1, weight=4)
def _(r, i):
    s = 1.1
    stabs = [(mix(0.5, (clank(r, 300 + 34 * k, 0.5, 0.4, 0.9), 0.6), (slice_(r, 0.16, 1500, 6200, 0.4), 0.6), (stone(r, 0.3, 2.0, 1.1), 0.7), (thump(0.3, 190, 60, 0.03, 0.05, 3.8), 0.9)), 0.75 + 0.05 * k, 0.075 * k) for k in range(6)]
    return room(mix(s, *stabs, (gravel(r, s, curve([(0, 90), (s, 6, 1)], s)), 0.5)), 0.9, 0.24, 0.5)


@sound("overlord.slam", 1.7, -11.5, 1, most=1, weight=6)
def _(r, i):
    s = 1.7
    return room(mix(s, (boom(r, s, 180, 36, 0.2, 4.6, 3800), 1.2), (clank(r, 210, 1.4, 1.4, 0.9), 0.55), (clank(r, 330, 1.0, 0.8, 0.6), 0.35, 0.02), (stone(r, 0.6, 3.2, 1.2), 0.8), (gravel(r, 1.4, curve([(0, 110), (1.4, 5, 2)], 1.4)), 0.5, 0.05)), 1.4, 0.26, 0.4, 0.015, 5)


@sound("overlord.burn", 1.0, -17, 1, most=1, weight=3)
def _(r, i):
    s = 1.0
    a = curve([(0, 0), (0.6, 1, -1), (s, 0, 1)], s)
    return room(mix(s, (sizzle(r, s, curve([(0, 60), (0.6, 620, -1), (s, 60)], s)) * a, 1.2), (tear(r, s, 0.8) * a, 0.35), (roar(r, s, 420, 1.6, a), 0.7), (crackle(r, s, 90), 0.6), (turned(slap(r, 0.4, 1200, 0.08)), 0.5, 0.2)), 0.7, 0.2, 0.5)


@sound("overlord.hand", 1.2, -11.5, 2, most=2, weight=6)
def _(r, i):
    s = 1.2
    return room(mix(s, (boom(r, s, 190 - 16 * i, 38 - 3 * i, 0.16, 4.4, 3000), 1.2), (stone(r, 0.6, 3.4, 1.1), 0.9), (stone(r, 0.5, 2.2, 1), 0.5, 0.03), (gravel(r, s, curve([(0, 130), (s, 5, 2)], s), 0.15, 0.9), 0.6, 0.02), (sizzle(r, 0.8, 200) * fall(0.8, 0.2), 0.3, 0.03)), 1.1, 0.24, 0.35, 0.012, 4)


@sound("overlord.rumble", 1.5, -13.5, 1, most=1, weight=5)
def _(r, i):
    s = 1.5
    a = curve([(0, 0.03), (1.25, 1, -1.8), (1.29, 0), (s, 0)], s)
    shake_ = low(tinted(r, s, 5), curve([(0, 60), (1.25, 240)], s, log=True)) * (0.7 + 0.4 * drift(r, s, 26)) * 3
    return mix(s, (shake_ * a, 1.4), (rising(r, 1.29, 36.7, 146.8, 1.4), 0.7), (gravel(r, s, curve([(0, 10), (1.2, 150)], s), 0.2, 0.9) * a, 0.6), (crackle(r, s, curve([(0, 10), (1.2, 160)], s)) * a, 0.6))


@sound("overlord.boom", 4.0, -8.8, 1, most=2, weight=10)
def _(r, i):
    s = 4.0
    pillar = roar(r, s, 190, 1.8, curve([(0, 0), (0.05, 1), (1.6, 0.8), (s, 0, 1)], s))
    scream = band(white(r, 1.6), curve([(0, 900), (0.12, 3800, 1), (1.6, 700)], 1.6, log=True), 1.1) * curve([(0, 0), (0.03, 1), (1.6, 0, 1.5)], 1.6)
    return room(mix(s, (boom(r, s, 230, 28, 0.42, 5.2, 9000), 1.5), (boom(r, 2.4, 120, 34, 0.3, 4, 2400), 0.8, 0.09), (pillar, 1.5), (scream, 0.7), (snap(r, 1.0, 800, 2.6), 1.0), (choir(r, 3.2, ["D3", "F3", "A3", "D4"], "a", 0.1, 1.3), 0.35, 0.05), (bell(r, note("D3") * 0.944, 3.4, 4.4, 0.8), 0.4), (crackle(r, s, curve([(0, 260), (s, 30)], s)), 0.6), (gravel(r, 3.0, curve([(0, 0), (0.4, 70), (3.0, 4)], 3.0), 0.2, 1.3), 0.5, 0.2)), 2.8, 0.28, 0.45, 0.022, 9)


@sound("overlord.blast", 3.0, -9.5, 1, most=1, weight=9)
def _(r, i):
    s = 3.0
    return room(mix(s, (turned(crash(r, 0.24, 0.05)), 0.5), (boom(r, 2.7, 250, 33, 0.3, 5, 9000), 1.4, 0.0), (roar(r, 2.6, 260, 1.8, curve([(0, 0), (0.04, 1), (1.0, 0.6), (2.6, 0, 1)], 2.6)), 1.3), (shatter(r, 1.4, 1.8), 0.5, 0.02), (crackle(r, 2.8, curve([(0, 300), (2.8, 20)], 2.8)), 0.7), (clank(r, 260, 1.4, 1.2, 0.8), 0.4)), 2.2, 0.28, 0.5, 0.018, 7)


@sound("overlord.wave", 2.2, -13, 1, most=1, weight=6)
def _(r, i):
    s = 2.2
    a = curve([(0, 0), (0.22, 1), (0.9, 0.7), (s, 0, 1)], s)
    f = curve([(0, 420), (0.25, 1500, 1), (s, 220, 1)], s, log=True)
    return room(mix(s, (band(white(r, s), f, 0.8) * a, 1.6), (roar(r, s, 260, 1.6, a), 1.2), (low(tinted(r, s, 5), 150) * a, 1.8), (crackle(r, s, 160) * a, 0.7), (whoosh(r, 0.9, 180, 1300, 300, 0.25, 0.8, 0.1, 1), 0.7)), 1.3, 0.24, 0.45)


@sound("overlord.write", 0.7, -16.5, 1, most=1, weight=4)
def _(r, i):
    s = 0.7
    marks = [(stroke(r, 0.2, 1100 + 500 * k, 2600 + 700 * k, 0.2), 1.0, 0.13 * k) for k in range(3)]
    steel = band(white(r, s), curve([(0, 2600), (0.45, 5200), (s, 4200)], s, log=True), 9) * curve([(0, 0), (0.05, 1), (0.42, 0.9), (0.5, 0), (s, 0)], s) * 2
    return room(mix(s, *marks, (steel, 0.7), (roar(r, s, 520, 1.6, curve([(0, 0), (0.1, 0.7), (0.45, 1), (s, 0)], s)), 0.7), (thump(0.3, 180, 66, 0.03, 0.05, 3.4), 0.7, 0.45)), 0.9, 0.26, 0.6)


# ═════════════ sounds that go on: the end fits the start, so they may repeat for as long as somebody needs ═════════════


def endless(x, lap=0.5):
    """x is `lap` seconds longer than wanted: its tail fades into its own beginning."""
    n = count(lap)
    up = np.linspace(0, 1, n)
    y = x[:-n].copy()
    y[:n] = y[:n] * np.sqrt(up) + x[-n:] * np.sqrt(1 - up)
    return y


@sound("fire.crackle", 4.0, -22, 1, most=2, long=True)
def _(r, i):
    s = 4.5
    body = roar(r, s, 260, 1.2, 0.8 + 0.2 * drift(r, s, 2))
    return endless(mix(s, (body, 0.8), (crackle(r, s, 46), 1.0), (sizzle(r, s, 40), 0.4)))


@sound("storm.static", 4.0, -24, 1, most=2, long=True)
def _(r, i):
    s = 4.5
    arcs = scatter(r, s, 3.2, lambda r, _: zap(r, 0.16, r.uniform(2600, 6500), 500) * r.uniform(0.3, 1))
    return endless(mix(s, (arcs, 0.7), (sizzle(r, s, 60), 0.6), (low(tinted(r, s, 3), 180), 0.6)))


@sound("frost.hush", 4.0, -25, 1, most=2, long=True)
def _(r, i):
    s = 4.5
    air = band(tinted(r, s, 2), 1300 * (1 + 0.25 * drift(r, s, 1.2)), 1.2) * (0.8 + 0.2 * drift(r, s, 1.5))
    return endless(mix(s, (air, 1.4), (icing(r, s, 9, 7600), 0.8)))


@sound("water.trickle", 4.0, -24, 1, most=2, long=True)
def _(r, i):
    s = 4.5
    return endless(mix(s, (bubbles(r, s, 26, 380, 1700), 0.9), (band(tinted(r, s, 2), 1500 * (1 + 0.2 * drift(r, s, 3)), 0.8), 0.7)))


@sound("wind.long", 4.0, -24, 1, most=2, long=True)
def _(r, i):
    s = 4.5
    return endless(gale(r, s, 620, 0.5, 1.4, 1.4))
