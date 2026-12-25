"""The bass line under an aura that has grown for minutes: one long deep note and one short one, both on D."""
import numpy as np

from dsp import *
from effects import sound
from parts import *

D1 = 36.71


def string(r, sec, f0, half, tones, knock):
    """A string of steel as long as a street: it is struck, drops onto its note and rings. The high tones, which go out first, are what a phone can play of it."""
    f = f0 * curve([(0, 4.5), (0.012, 2.2, 1), (0.05, 1.0, 1), (sec, 1.0)], sec)
    a = curve([(0, 0), (0.002, 1), (sec * 0.94, 1), (sec, 0)], sec)
    x = sum(sine(f * k, start=0.7 * k) * gain * fall(sec, half / (1 + 0.16 * (k - 1))) for k, gain in enumerate(tones, 1))
    hit = mix(sec, (thump(0.12, 330, 120, 0.02, 0.03, 3), 0.7), (slap(r, 0.05, 1700, 0.005), 0.5), (low(white(r, 0.05), 2600) * fall(0.05, 0.006), 0.4))
    return mix(sec, (bite(x * a * 0.5, 1.6), 1.0), (hit, knock))


@sound("aura.bass", 1.15, -13, 1, most=2, gap=0.1, weight=2, tune=True)
def _(r, i):
    s = 1.15
    return room(string(r, s, D1, 0.28, (1, 0.8, 0.62, 0.5, 0.3, 0.3, 0.12, 0.14), 0.6), 0.8, 0.12, 0.3, 0.012, 9)


@sound("aura.tap", 0.5, -16.5, 1, most=2, gap=0.1, weight=2, tune=True)
def _(r, i):
    s = 0.5
    return room(string(r, s, D1 * 2, 0.1, (1, 0.6, 0.4, 0.25, 0.12), 0.4), 0.6, 0.1, 0.3, 0.012, 9)
