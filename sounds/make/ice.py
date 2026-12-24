"""Sounds of the two storm bosses, the Kite Duke and the Weathervane Rook, and of the ice fighters of Mirrorwinter."""
import numpy as np

from dsp import *
from effects import sound
from parts import *

TAU = 2 * np.pi


def ice(r, freq, sec, life=1.0, dull=1.0):
    """A thick pane of ice: lower and drier than glass, and its high notes die first."""
    f = freq * np.array([1, 1.58, 2.24, 2.92, 3.64, 4.7, 5.9, 7.4])
    k = np.arange(1, 9)
    return modes(sec, f * r.uniform(0.985, 1.015, 8), life / k ** (0.9 * dull), 1 / k ** 0.45, r)


def chirp(r, sec, top, bottom, half):
    """What a frozen lake does when it cracks: the high notes run ahead of the low ones."""
    f = bottom + (top - bottom) * np.exp(-clock(sec) / 0.035)
    return sine(f) * fall(sec, half)


@sound("any.tighten", 0.95, -19.5, 2, most=2, weight=2, spare="any.twang")
def _(r, i):
    """Strings pulled until they creak."""
    s = 0.95
    a = curve([(0, 0), (0.1, 0.5), (0.8, 1, 1.4), (s, 0)], s)
    pull = curve([(0, 26), (0.8, 74 + 8 * i, 1.3), (s, 78)], s) * (1 + 0.3 * drift(r, s, 11))
    creak = band(saw(pull), curve([(0, 620), (0.85, 1700)], s, log=True), 3.2)
    f = curve([(0, 128), (0.82, 330 + 30 * i, 1.4), (s, 336)], s, log=True) * (1 + 0.012 * np.sin(TAU * 31 * clock(s)))
    sing = low(saw(f) + 0.7 * saw(f * 1.498), f * 5)
    return room(mix(s, (creak * a, 0.55), (sing * a**2, 0.16), (rustle(r, s, 40, 1.2) * a, 0.3), (tick(r, 2600), 0.7, 0.83)), 0.5, 0.2, 0.5)


@sound("any.stab", 0.62, -15.5, 4, most=5, weight=3, spare="any.stick")
def _(r, i):
    """A long needle comes down and stands in the ground, still shaking."""
    s = 0.62
    shake = sine(np.full(count(0.5), 208.0 + 21 * i)) * (0.5 + 0.5 * np.sin(TAU * 27 * clock(0.5))) * fall(0.5, 0.1)
    return room(mix(s, (whoosh(r, 0.13, 1200, 5200, 2600, 0.7, 1.5, 0.25, 0.3), 0.9), (thump(0.24, 260, 62, 0.018, 0.045, 4), 1.1, 0.085), (clank(r, 1650 + 140 * i, 0.4, 0.16, 1.2), 0.5, 0.085), (stone(r, 0.35, 0.8), 0.7, 0.088), (slap(r, 0.06, 3400, 0.005), 0.8, 0.085), (shake, 0.32, 0.1)), 0.45, 0.17, 0.6)


@sound("storm.rain", 3.4, -13.5, 1, most=1, weight=6, spare="water.wave")
def _(r, i):
    """A wall of rain that walks: the front hits, then it pours, then it passes."""
    s = 3.4
    a = curve([(0, 0), (0.07, 1), (0.5, 0.82), (2.3, 0.9), (s, 0, 1.3)], s)
    hiss = high(low(white(r, s), 7800), 1100) * (0.82 + 0.18 * drift(r, s, 7))
    drops = scatter(r, s, 420, lambda r, x: tick(r, r.uniform(1500, 5200), 0.003, 0.02) * r.uniform(0.2, 1))
    depth = low(tinted(r, s, 4), 130)
    return room(mix(s, (hiss * a, 0.55), (drops * a, 0.8), (depth * a, 3.0), (gale(r, s, 420, 1.5, 0.7) * a, 0.7), (thunder(r, 2.4, 1.2), 0.8, 0.03), (boom(r, 1.2, 140, 38, 0.16, 4, 3000), 0.8)), 1.4, 0.26, 0.5, 0.012, 5)


@sound("any.arrow", 0.95, -14.5, 3, most=4, weight=3, spare="any.stick")
def _(r, i):
    """An iron arrow as long as a man: it hums through the air and rings where it stands."""
    s = 0.95
    hum = sine(np.full(count(0.7), 262.0 + 24 * i)) * (0.45 + 0.55 * np.sin(TAU * 23 * clock(0.7))) * fall(0.7, 0.14)
    return room(mix(s, (whoosh(r, 0.24, 700, 3600, 1700, 0.75, 1.3, 0.3, 0.5), 1), (whistle(r, 0.24, 900, 2100, 1500, 0.7, 0.5), 0.25), (clank(r, 470 + 38 * i, 0.7, 0.4, 1.1), 0.8, 0.185), (thump(0.3, 200, 52, 0.025, 0.07, 4), 1.1, 0.185), (stone(r, 0.5, 1.6), 0.9, 0.19), (hum, 0.35, 0.21)), 0.8, 0.22, 0.5)


@sound("any.lock", 0.6, -17.5, 2, most=2, weight=2, spare="any.clang")
def _(r, i):
    """Iron teeth run over a catch, then it locks."""
    s = 0.6
    teeth = [(mix(0.06, (clank(r, 1500 + 90 * k, 0.06, 0.03, 1), 0.7), (tick(r, 3200), 0.6)), 0.4 + 0.05 * k, 0.02 + 0.3 * (1 - (1 - k / 6) ** 1.6)) for k in range(6)]
    return room(mix(s, *teeth, (clank(r, 392 + 30 * i, 0.3, 0.14, 1.2), 1, 0.34), (thump(0.2, 230, 74, 0.02, 0.04, 3), 1, 0.34), (stone(r, 0.25, 1), 0.5, 0.345)), 0.5, 0.2, 0.5)


@sound("any.wheel", 1.9, -16.5, 2, most=2, weight=3, spare="any.swing")
def _(r, i):
    """A big iron vane gets going and will not stop."""
    s = 1.9
    speed = curve([(0, 1.2), (1.1, 6.2 + 0.6 * i, 1.4), (s, 5)], s)
    p = np.cumsum(speed) / SR
    turn = 0.5 + 0.5 * np.sin(TAU * p)
    a = curve([(0, 0), (0.15, 0.7), (1.2, 1), (s, 0, 1)], s)
    air = band(white(r, s), 380 * 2 ** (1.5 * turn), 1.3) * (0.25 + 0.75 * turn**2)
    axle = band(saw(speed * 11 * (1 + 0.1 * drift(r, s, 13))), 1250 * 2 ** (0.4 * turn), 4) * (1 - turn)
    teeth = []
    for k in range(int(p[-1] * 4)):
        at = float(np.searchsorted(p, k / 4)) / SR
        if at < s - 0.12:
            teeth.append((clank(r, 700 + 60 * (k % 4), 0.1, 0.045, 0.8), 0.22 + 0.12 * (k % 4 == 0), at))
    return room(mix(s, (air * a, 1.5), (axle * a, 0.3), (low(tinted(r, s, 4), 170) * a * (0.5 + 0.5 * turn), 1.8), *teeth), 0.7, 0.22, 0.45)


@sound("frost.skate", 1.15, -18.5, 3, most=2, weight=2, spare="any.slide")
def _(r, i):
    """A blade that leans into the ice."""
    s = 1.15
    a = curve([(0, 0), (0.06, 1), (0.45, 0.7), (0.8, 0.95), (s, 0, 1)], s) * (0.86 + 0.14 * drift(r, s, 26))
    cut = band(white(r, s), curve([(0, 3000), (0.5, 5600 + 300 * i), (s, 3400)], s, log=True), 1.5)
    ice_ = band(white(r, s), curve([(0, 620), (0.5, 980), (s, 560)], s, log=True), 3.5)
    return room(mix(s, (cut * a, 1), (ice_ * a, 0.8), (icing(r, s, 26) * a, 0.6), (chirp(r, 0.3, 4200, 560, 0.05), 0.22, 0.02), (low(tinted(r, s, 3), 240) * a, 1.1)), 0.9, 0.24, 0.7)


@sound("frost.spray", 0.95, -18.5, 3, most=3, weight=2, spare="frost.crack")
def _(r, i):
    """Powder snow thrown from an edge."""
    s = 0.95
    a = curve([(0, 0), (0.05, 1), (0.3, 0.6), (s, 0, 1.4)], s)
    return room(mix(s, (high(low(white(r, s), curve([(0, 7000), (s, 2600)], s, log=True)), 900) * a, 0.7), (low(tinted(r, s, 3), 420) * a, 1.6), (icing(r, s, curve([(0, 120), (s, 14)], s)), 0.8, 0.03), (whoosh(r, 0.4, 500, 2400, 900, 0.3, 1, 0.3, 0.6), 0.7)), 0.7, 0.2, 0.7)


@sound("frost.aurora", 2.3, -18, 2, most=2, weight=3, spare="glass.cast")
def _(r, i):
    """Cold light let down like cloth."""
    s = 2.3
    t = clock(s)
    a = curve([(0, 0), (0.5, 1, 1), (1.5, 0.75), (s, 0)], s)
    x = np.zeros(count(s))
    for k, f in enumerate((739.99, 1108.73, 1479.98, 1661.22, 2217.46, 2959.96)):
        x += np.sin(TAU * f * 2 ** (i * 2 / 12) * t + r.uniform(0, TAU)) * np.maximum(0, np.sin(TAU * r.uniform(0.7, 1.7) * t + r.uniform(0, TAU))) ** 2 / (1 + 0.35 * k)
    voice = throat(r, curve([(0, 370), (s, 352)], s), s, "uo", 0.8, 0.02, 0.5)
    fold = band(white(r, s), 1500 * 2 ** (0.9 * np.sin(TAU * 0.8 * t)), 2.4)
    return room(mix(s, (x * a, 0.4), (voice * a, 0.25), (fold * a, 0.5), (icing(r, s, 18) * a, 0.6)), 2.0, 0.4, 0.75, 0.02, 8)


@sound("frost.slam", 1.7, -12, 2, most=2, weight=6, spare="earth.burst")
def _(r, i):
    """A glacier puts its fist down."""
    s = 1.7
    return room(mix(s, (boom(r, s, 170 - 14 * i, 35, 0.2, 4.2, 3600), 1.2), (stone(r, 0.9, 2.6), 1), (ice(r, 190 + 16 * i, 1.4, 0.7), 0.6), (snap(r, 0.2, 1500, 1.8), 0.8, 0.02), (snap(r, 0.2, 1150, 1.4), 0.6, 0.14), (shatter(r, 1.1, 1.3), 0.7, 0.03), (chirp(r, 0.6, 5200, 300, 0.12), 0.25, 0.05), (icing(r, 1.3, curve([(0, 90), (1.3, 6)], 1.3)), 0.6, 0.15)), 1.4, 0.26, 0.55, 0.012, 7)


@sound("frost.pane", 1.3, -14.5, 3, most=4, weight=4, spare="glass.break")
def _(r, i):
    """A pane of ice as high as a door lands on its edge and stays."""
    s = 1.3
    return room(mix(s, (whoosh(r, 0.14, 500, 1900, 900, 0.8, 1.2, 0.2, 0.7), 0.7), (ice(r, 330 + 47 * i, s - 0.1, 0.9, 0.8), 0.9, 0.1), (thump(0.3, 190, 55, 0.025, 0.07, 3.5), 1, 0.1), (snap(r, 0.12, 2100, 1), 0.7, 0.1), (stone(r, 0.4, 1.1), 0.5, 0.105), (icing(r, 0.8, 24), 0.5, 0.16)), 1.2, 0.27, 0.65, 0.01, 6)


@sound("frost.shatter", 3.0, -11.5, 1, most=1, weight=8, spare="glass.burst")
def _(r, i):
    """A whole hall of ice comes apart."""
    s = 3.0
    falls = [(shatter(r, 1.2, 1.6 - 0.2 * k), 0.95 - 0.13 * k, 0.02 + 0.17 * k * (1 + 0.2 * k)) for k in range(4)]
    return room(mix(s, (boom(r, s, 190, 36, 0.22, 4.4, 5200), 1.1), (ice(r, 118, 2.4, 1.6), 0.8), (ice(r, 233, 2, 1), 0.5, 0.03), *falls, (shards(r, 2.6, curve([(0, 210), (0.6, 90), (2.6, 5)], 2.6), 1500, 7200, 0.26), 0.8, 0.05), (stone(r, 1, 2.6), 0.8), (chirp(r, 0.9, 6000, 240, 0.2), 0.25, 0.02)), 2.2, 0.32, 0.65, 0.014, 9)


@sound("frost.deep", 2.9, -14.5, 1, most=1, weight=6, spare="frost.grow")
def _(r, i):
    """The air itself goes hard: cracks run faster and faster, then nothing moves."""
    s = 2.9
    stop = 2.3
    a = curve([(0, 0), (stop - 0.02, 1, 1.5), (stop + 0.02, 0), (s, 0)], s)
    runs = [(snap(r, 0.12, 1300 + 1500 * k / 13, 0.6 + 0.06 * k), 0.3 + 0.045 * k, stop * (1 - (1 - (k + 1) / 14) ** 1.7) - 0.05) for k in range(13)]
    return room(mix(s, (icing(r, s, curve([(0, 12), (stop, 210, 1.4), (s, 0)], s)) * np.clip(a * 1.6, 0, 1), 0.8), (rising(r, s, 58, 232, 0.7) * a, 0.7), (low(tinted(r, s, 4), curve([(0, 90), (stop, 300), (s, 90)], s)) * a, 1.8), (band(white(r, s), curve([(0, 900), (stop, 4200), (s, 4200)], s, log=True), 2) * a, 0.6), *runs, (ice(r, 1244.5, s - stop, 0.7, 0.7), 0.35, stop), (thump(0.4, 150, 45, 0.03, 0.09, 3), 0.9, stop)), 1.9, 0.32, 0.7, 0.016, 10)


@sound("any.lunge", 0.5, -18, 3, most=3, weight=2, spare="paper.cut")
def _(r, i):
    """One long, thin blade: steel sings, air parts."""
    s = 0.5
    f = 2350 + 160 * i
    steel = modes(s, f * np.array([1, 1.52, 2.07, 2.71]), np.array([0.32, 0.22, 0.15, 0.1]), np.array([1, 0.7, 0.5, 0.3]), r) * curve([(0, 0), (0.05, 1), (s, 0.6)], s)
    return room(mix(s, (slice_(r, 0.26, 2400, 7600, 0.4), 1), (steel, 0.3, 0.02), (whoosh(r, 0.24, 600, 2300, 1000, 0.5, 1.2, 0.2, 0.6), 0.7)), 0.5, 0.2, 0.75)


def cloth(r, sec, a, weight=1.0):
    """Heavy cloth: no hiss, soft folds that follow each other."""
    folds = scatter(r, sec, 150, lambda r, _: band(white(r, 0.03), r.uniform(500, 2400) / weight, 1.1) * fall(0.03, r.uniform(0.003, 0.009)) * r.uniform(0.2, 1))
    return (folds * 1.1 + band(white(r, sec), 760 / weight, 0.7) * 0.8 + low(tinted(r, sec, 3), 300) * 1.3) * a


@sound("me.cloth", 0.34, -33, 6, most=2)
def _(r, i):
    """The robe at every second step."""
    s = 0.34
    return cloth(r, s, curve([(0, 0), (0.09 + 0.02 * (i % 3), 1, 1), (s, 0, 1.4)], s), 0.9 + 0.08 * (i % 3))


@sound("me.cape", 0.62, -23, 3, most=2, spare="life.flag")
def _(r, i):
    """The cape falls after you when you land."""
    s = 0.62
    a = curve([(0, 0), (0.03, 1, 1), (0.16, 0.35), (0.27, 0.75), (s, 0, 1.3)], s)
    snap_ = curve([(0, 0), (0.008, 1), (0.05, 0, 2)], s)
    return room(mix(s, (cloth(r, s, a, 1.25), 1), (band(white(r, s), 1300 - 120 * i, 0.9) * snap_, 0.9), (thump(0.24, 150, 60, 0.02, 0.05, 2), 0.7), (dust(r, 0.3, 1500, 300, 0.05), 0.5, 0.02)), 0.35, 0.13, 0.35)
