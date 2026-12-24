"""Sounds of the diving octopus Porthole, of Old Dolour, the cracked war bell, and of burning ground."""
import numpy as np

from dsp import *
from effects import sound
from parts import *
from fires import endless

TAU = 2 * np.pi


def brass(r, sec, freq, life, bright=0.6):
    """A thick, hollow helmet of brass: low, a little dull, and it beats against itself."""
    f = freq * np.array([1, 1.012, 1.63, 2.21, 2.24, 3.05, 4.12, 5.31])
    return modes(sec, f * r.uniform(0.995, 1.005, 8), life / np.arange(1, 9) ** 0.55, np.array([1, 0.8, 0.7, 0.55, 0.4, 0.35, 0.22, 0.15]) * bright ** (np.arange(8) * 0.35), r)


def under(x, sec, r, top=900):
    """The same sound heard through water: dull, and it sways."""
    return low(low(x, top * (1 + 0.35 * drift(r, sec, 2.2))), top * 1.6) * (0.85 + 0.15 * np.sin(TAU * 3.1 * clock(sec)))


@sound("porthole.roll", 1.5, -17, 2, most=1, weight=3, spare="any.roll")
def _(r, i):
    s = 1.5
    speed = curve([(0, 3.4), (0.7, 4.6 + 0.5 * i), (s, 2.4)], s)
    turn = 0.5 + 0.5 * np.sin(TAU * np.cumsum(speed) / SR)
    a = curve([(0, 0), (0.12, 1), (1.05, 0.9), (s, 0)], s)
    rumble = low(tinted(r, s, 4), 210) * (0.45 + 0.55 * turn)
    ring = band(brass(r, s, 128, 2.6), 420, 0.6) * (0.35 + 0.65 * turn**3)
    knocks = [(mix(0.3, (brass(r, 0.3, 150 + 9 * (k % 3), 0.2), 0.6), (thump(0.2, 170, 60, 0.02, 0.04), 0.7)), 0.55, 0.16 + 0.24 * k) for k in range(5)]
    return room(mix(s, (rumble * a, 3.4), (ring * a, 0.4), (gravel(r, s, 90, 0.1, 0.35) * a * (0.3 + 0.7 * turn), 0.7), *knocks), 0.6, 0.2, 0.35)


@sound("porthole.clonk", 0.8, -15.5, 3, most=2, weight=3, spare="any.clang")
def _(r, i):
    s = 0.8
    return room(mix(s, (brass(r, s, 176 + 17 * i, 0.7, 0.7), 0.9), (thump(0.3, 210, 58, 0.03, 0.06, 3), 1), (stone(r, 0.4, 1.4), 0.6), (slap(r, 0.1, 1500, 0.006), 0.5), (drop(r, 260, 0.2, 1.7, 0.04), 0.3, 0.12)), 0.7, 0.24, 0.4)


@sound("porthole.hop", 0.55, -20, 2, spare="any.jump")
def _(r, i):
    s = 0.55
    wet = blob(r, 0.24, 520 + 60 * i, 170, 1.3)
    return room(mix(s, (wet, 1), (whoosh(r, 0.4, 260, 900, 420, 0.4, 1.1, 0.12, 0.7), 0.5, 0.04), (brass(r, 0.4, 240, 0.12, 0.5), 0.25, 0.05), (bubbles(r, 0.4, 40, 300, 900), 0.4, 0.1)), 0.35, 0.16, 0.5)


@sound("porthole.slap", 0.8, -13.5, 3, most=2, weight=4, spare="water.slam")
def _(r, i):
    s = 0.8
    return room(mix(s, (slap(r, 0.2, 900 - 90 * i, 0.028, 0.7), 1.5), (thump(0.4, 190, 48, 0.035, 0.09, 4), 1.1), (splash(r, 0.7, 1.6), 0.9, 0.012), (blob(r, 0.3, 420, 110, 1.4), 0.6, 0.03), (stone(r, 0.5, 1.2), 0.4)), 0.8, 0.22, 0.45)


@sound("porthole.whirl", 2.2, -15.5, 1, most=1, weight=4, spare="water.wave")
def _(r, i):
    s = 2.2
    spin = np.cumsum(curve([(0, 1.2), (1.2, 3.6), (s, 1.6)], s)) / SR
    a = curve([(0, 0), (0.45, 1, 1), (1.6, 0.9), (s, 0)], s)
    left = 0.6 + 0.4 * np.sin(TAU * spin)
    hollow = band(white(r, s), 260 * 2 ** (1.1 * np.sin(TAU * spin)), 3.2) * a
    return room(mix(s, (surge(r, s, a, 1.1) * left, 1.2), (hollow, 1.5), (bubbles(r, s, 120, 200, 1300) * left * a, 0.8), (low(tinted(r, s, 4), 120) * a, 1.6), (throat(r, curve([(0, 90), (1.1, 150), (s, 70)], s), s, "uou", 1.6, 0.1, 0.1) * a, 0.18)), 0.9, 0.24, 0.45)


@sound("porthole.pull", 0.75, -17, 2, most=2, weight=2, spare="any.breath")
def _(r, i):
    s = 0.75
    f = curve([(0, 240), (0.5, 1500 + 200 * i, 1.6), (s, 1900)], s, log=True)
    a = curve([(0, 0), (0.46, 1, 2), (0.52, 0.1), (s, 0)], s)
    return room(mix(s, (band(white(r, s), f, 3.0) * a, 2.4), (bubbles(r, s, curve([(0, 20), (0.5, 190, 1), (s, 0)], s), 260, 1500), 0.8), (drop(r, 300, 0.2, 2.6, 0.04), 0.9, 0.5), (thump(0.2, 130, 60, 0.02, 0.03), 0.6, 0.5)), 0.4, 0.18, 0.5)


@sound("porthole.spout", 1.6, -13.5, 1, most=2, weight=5, spare="water.slam")
def _(r, i):
    s = 1.6
    a = curve([(0, 0), (0.05, 1), (0.8, 0.75), (s, 0, 1)], s)
    return room(mix(s, (boom(r, s, 180, 40, 0.16, 4, 3600), 1), (surge(r, s, a, 1.7), 1.4), (band(white(r, s), curve([(0, 900), (0.3, 3200), (s, 1300)], s, log=True), 0.8) * a, 0.7), (splash(r, 0.9, 2.2), 0.9, 0.62), (bubbles(r, s, 60, 200, 900), 0.4)), 1.0, 0.24, 0.5)


@sound("porthole.lid", 2.4, -12, 1, most=1, weight=7, spare="any.boom.big")
def _(r, i):
    """Darkness: the giant helmet comes down over you. The blow is outside, the ringing inside."""
    s = 2.4
    inside = under(brass(r, s, 74, 2.4, 0.8), s, r, 620)
    breath = band(white(r, s), 300, 1.2) * curve([(0, 0), (0.5, 0), (0.9, 0.5), (1.5, 0.1), (2, 0.45), (s, 0)], s)
    return room(mix(s, (boom(r, s, 150, 33, 0.24, 4.5, 2600), 1.2), (inside, 1.4), (stone(r, 0.8, 3), 0.8), (brass(r, 1.2, 163, 0.8, 0.6), 0.35), (breath, 0.25)), 1.9, 0.34, 0.25, 0.02, 9)


@sound("porthole.squeak", 0.5, -21, 3, most=2, spare="any.slide")
def _(r, i):
    s = 0.5
    f = curve([(0, 620 + 80 * i), (0.18, 980 + 130 * i, 0.5), (0.34, 860), (s, 1240)], s, log=True) * (1 + 0.05 * drift(r, s, 28))
    a = curve([(0, 0), (0.05, 1), (0.2, 0.55), (0.32, 1), (s, 0)], s) * (0.6 + 0.4 * np.sin(TAU * 41 * clock(s)))
    return room(mix(s, (band(saw(f), f * 2, 1.4) * a, 0.8), (sine(f) * a, 0.4), (band(white(r, s), f * 3, 4) * a, 0.5)), 0.3, 0.16, 0.6)


@sound("porthole.gong", 4.2, -11.5, 1, most=1, weight=8, spare="any.bell.big")
def _(r, i):
    """The strike is soft, then the brass opens up, all of it heard under water."""
    s = 4.2
    f = 58 * np.array([1, 1.51, 1.98, 2.44, 2.93, 3.61, 4.27, 5.16, 6.04, 7.3, 8.9])
    body = modes(s, f * r.uniform(0.997, 1.003, 11), 3.6 / np.arange(1, 12) ** 0.35, 1 / np.arange(1, 12) ** 0.55, r)
    late = modes(s, f[4:] * 1.007, 2.2, 0.5 * np.ones(7), r) * curve([(0, 0), (0.45, 1, 1), (s, 0.1)], s)
    return room(mix(s, (under(body + 0.6 * late, s, r, 1250), 1.3), (thump(0.8, 120, 40, 0.05, 0.2, 3), 0.9), (bubbles(r, s, curve([(0, 90), (1.2, 30), (s, 6)], s), 180, 900), 0.5)), 2.6, 0.34, 0.35, 0.02, 11)


@sound("porthole.burst", 2.8, -10.5, 1, most=1, weight=8, spare="water.burst")
def _(r, i):
    s = 2.8
    a = curve([(0, 0), (0.06, 1), (1.3, 0.8), (s, 0, 1)], s)
    return room(mix(s, (boom(r, s, 200, 34, 0.28, 4.5, 4400), 1.1), (surge(r, s, a, 1.8), 1.5), (splash(r, 1.6, 3), 1.1, 0.03), (splash(r, 1.2, 2), 0.8, 0.7), (brass(r, s, 92, 1.4), 0.4), (low(tinted(r, s, 4), 110) * a, 2.2), (bubbles(r, s, curve([(0, 20), (1.4, 120), (s, 30)], s), 220, 1400), 0.5)), 1.8, 0.26, 0.45, 0.016, 6)


@sound("porthole.tide", 2.6, -14.5, 1, most=1, weight=5, spare="water.wave")
def _(r, i):
    s = 2.6
    a = curve([(0, 0), (2.1, 1, 1.4), (s, 0)], s)
    return room(mix(s, (surge(r, s, a, 1.2), 1.2), (low(tinted(r, s, 4), curve([(0, 70), (s, 230)], s)) * a, 2.6), (bubbles(r, s, curve([(0, 10), (2.1, 150, 1), (s, 40)], s), 240, 1500), 0.6), (rising(r, s, 46, 118, 0.5) * a, 0.4)), 1.2, 0.26, 0.4)


@sound("hit.burn", 0.42, -25, 3, most=2, gap=0.08, spare="any.snuff")
def _(r, i):
    s = 0.42
    a = curve([(0, 0), (0.03, 1), (s, 0, 1.5)], s)
    return mix(s, (band(white(r, s), 3600 - 500 * i, 0.9) * a, 0.8), (crackle(r, s, 60, 1.1) * a, 1), (low(tinted(r, s, 3), 420) * a, 1.2))


@sound("world.dolour", 8.5, -17.5, 1, most=1, weight=2, reach=5, spare="any.bell.big")
def _(r, i):
    """Old Dolour, the cracked war bell: it hardly rings any more. It groans, buzzes at the crack and beats for a long time."""
    s = 8.5
    f = 98.0 * np.array([0.5, 0.503, 1, 1.009, 1.19, 1.497, 2.0, 2.013, 2.52, 3.01, 4.03])
    body = modes(s, f, np.array([8, 7.4, 5.5, 5, 4, 2.6, 2.2, 2, 1.2, 0.8, 0.5]), np.array([1, 0.9, 0.9, 0.7, 0.6, 0.35, 0.45, 0.35, 0.2, 0.18, 0.1]), r)
    crack = bite(sine(np.full(count(s), 98.0)) + 0.6 * sine(np.full(count(s), 117.1)), 9) * curve([(0, 0), (0.02, 1), (0.9, 0.35), (2.6, 0)], s)
    beam = band(saw(curve([(0, 31), (0.9, 24), (1.8, 38), (s, 30)], s) * (1 + 0.25 * drift(r, s, 9))), 520, 2.5) * curve([(0, 0), (0.25, 0.7), (1.2, 0.3), (2.2, 0)], s)
    blow = mix(s, (thump(1.4, 110, 38, 0.06, 0.3, 3), 0.9), (stone(r, 0.6, 2), 0.2))
    return room(mix(s, (body, 1.2), (low(crack, 1500), 0.22), (beam, 0.12), (blow, 0.8)), 4.2, 0.42, 0.25, 0.03, 13)


@sound("seal.hum", 4.0, -25.5, 1, most=1, long=True)
def _(r, i):
    """The great seals: a low chord that never moves, with light creeping over glass above it."""
    s = 4.5
    t = clock(s)
    x = np.zeros(count(s))
    for k, (f, g) in enumerate([(73.42, 1), (73.9, 0.8), (110.0, 0.7), (146.83, 0.5), (147.6, 0.4), (220.0, 0.6), (293.66, 0.55), (440.0, 0.35), (587.33, 0.22)]):
        x += g * np.sin(TAU * f * t + r.uniform(0, TAU)) * (0.8 + 0.2 * np.sin(TAU * (0.5 + 0.25 * (k % 3)) * t + r.uniform(0, TAU)))
    glow = sum(np.sin(TAU * f * t + r.uniform(0, TAU)) * np.maximum(0, np.sin(TAU * q * t + r.uniform(0, TAU))) ** 3 for f, q in ((1174.7, 0.75), (1760.0, 0.5), (2349.3, 1.0), (1318.5, 0.25)))
    return endless(mix(s, (x, 0.5), (glow, 0.11), (band(white(r, s), 640 * (1 + 0.3 * drift(r, s, 1.5)), 2), 0.12)))
