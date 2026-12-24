"""The devils that fight beside you: a voice for each and the sounds of what it does. All of them deep and serious.
Based on old folklore: the lord of flies, the gate hound, the sun chancellor, the queen of the night, the duke of vipers,
the singer with the bronze harp, the owl-headed rider, the hoarder of gold, an imp, a gargoyle. And the bond with you."""
import numpy as np

from dsp import *
from effects import sound
from fires import tear
from loop import choir
from parts import *

TAU = 2 * np.pi


def fiend(r, sec, points, a, size=2.0, vowels="oaou", rough=1.0, breath=0.35, fifth=1.5, shake=0.004):
    """One mouth with three throats. fifth: how far the second lies above the first, which gives each devil its colour."""
    f = curve(points, sec, log=True)
    return (
        throat(r, f, sec, vowels, size, rough, breath, shake)
        + 0.75 * throat(r, f * fifth, sec, vowels, size * 0.78, rough * 0.8, breath * 0.8, shake * 1.5)
        + 0.4 * throat(r, f * 2.98, sec, vowels, size * 0.56, rough * 0.6, breath * 0.7, shake * 2)
    ) * a


def arc(sec, up=0.15, hold=0.6, level_=0.9, bend=1.0):
    return curve([(0, 0), (up, 1), (sec * hold, level_), (sec, 0, bend)], sec)


def deep(r, sec, a, top=120):
    return low(tinted(r, sec, 4), top) * a


# ═════════════ Beelzebub, lord of flies ═════════════


def swarm(r, sec, a, n=16, first=150, last=262):
    """Flies that come close and turn away."""
    out = np.zeros(count(sec))
    for _ in range(n):
        f = r.uniform(first, last) * (1 + 0.11 * drift(r, sec, 1.6) + 0.04 * drift(r, sec, 9))
        close = np.clip(0.45 + 0.9 * drift(r, sec, r.uniform(0.8, 2.6)), 0.04, 1.4) ** 2
        s = saw(f, start=r.uniform(0, 1))
        out += (band(s, f * r.uniform(3.2, 6.5), 1.3) * 1.2 + low(s, 900) * 0.3) * close
    return out / np.sqrt(n) * a


@sound("beelzebub.cry", 1.7, -16, 2, most=1, weight=4)
def _(r, i):
    s = 1.7
    a = arc(s, 0.25, 0.6)
    voice = fiend(r, s, [(0, 50), (0.6, 63 + 4 * i), (s, 44)], a, 2.2, "uou", 1.0, 0.3, 1.414)
    hum = 0.72 + 0.28 * sine(np.full(count(s), 172.0 + 9 * i))
    return room(mix(s, (voice * hum, 1), (swarm(r, s, a, 12), 0.5), (deep(r, s, a), 1.2)), 1.3, 0.28, 0.35)


@sound("beelzebub.roar", 3.2, -11, 1, most=1, weight=9)
def _(r, i):
    s = 3.2
    a = curve([(0, 0), (0.12, 1), (1.9, 0.95), (s, 0, 1)], s)
    voice = fiend(r, s, [(0, 48), (0.35, 80, 1), (1.6, 70), (s, 38, 1)], a, 2.4, "oaeo", 1.0, 0.4, 1.414)
    hum = 0.62 + 0.38 * sine(curve([(0, 150), (0.5, 212), (s, 160)], s))
    return room(mix(s, (voice * hum, 1.2), (swarm(r, s, curve([(0, 0.1), (0.7, 1), (2.2, 1), (s, 0)], s), 26, 140, 290), 0.95), (boom(r, 1.7, 150, 31, 0.28, 4.4, 3000), 0.75), (choir(r, 3.0, ["C3", "Gb3", "A3"], "uo", 0.35, 1.45), 0.3, 0.1), (deep(r, s, a), 1.3)), 2.2, 0.3, 0.35, 0.02, 9)


@sound("beelzebub.growl", 1.2, -20, 2, most=1, gap=0.6)
def _(r, i):
    s = 1.2
    a = arc(s, 0.15, 0.7, 0.8)
    return mix(s, (fiend(r, s, [(0, 46 + 4 * i), (0.5, 58 + 4 * i), (s, 42)], a, 2.1, "uou", 1.0, 0.4, 1.414) * (0.6 + 0.4 * sine(np.full(count(s), 181.0))), 1), (swarm(r, s, a, 8), 0.4))


@sound("beelzebub.swarm", 3.2, -15.5, 1, most=2, weight=4)
def _(r, i):
    s = 3.2
    a = curve([(0, 0), (0.35, 1), (2.3, 0.95), (s, 0, 1)], s)
    return room(mix(s, (swarm(r, s, a, 34, 138, 300), 1.5), (band(white(r, s), 1150 * (1 + 0.4 * drift(r, s, 3)), 1.2) * a, 0.35), (rustle(r, s, 420, 1.2) * a, 0.4), (deep(r, s, a, 160), 1.1)), 0.9, 0.18, 0.5)


@sound("beelzebub.buzz", 0.62, -18.5, 4, most=5)
def _(r, i):
    """A handful of flies shoots past, and bites."""
    s = 0.62
    f = curve([(0, 205 + 16 * i), (0.26, 292 + 18 * i), (0.36, 214), (s, 150)], s, log=True) * (1 + 0.05 * drift(r, s, 24))
    a = curve([(0, 0), (0.05, 0.6), (0.27, 1), (0.42, 0.35), (s, 0)], s)
    x = sum(band(saw(f * k, start=0.2 * n), f * k * 4.2, 1.2) for n, k in enumerate((1, 1.07, 0.93)))
    return room(mix(s, (x * a, 0.8), (whoosh(r, 0.4, 500, 1900, 700, 0.6, 1.2, 0.2, 0.5), 0.6), (snap(r, 0.05, 1900, 0.6), 0.5, 0.28), (thump(0.16, 210, 80, 0.015, 0.03, 3), 0.7, 0.28)), 0.35, 0.14, 0.5)


@sound("beelzebub.rot", 1.7, -16.5, 2, most=2, weight=3)
def _(r, i):
    """What was alive a moment ago sinks in on itself."""
    s = 1.7
    a = curve([(0, 0), (0.12, 1), (0.9, 0.7), (s, 0, 1)], s)
    blobs = [(blob(r, r.uniform(0.14, 0.3), r.uniform(240, 460), r.uniform(70, 130), 1.4), r.uniform(0.3, 0.8), 0.08 + 0.15 * k + r.uniform(0, 0.05)) for k in range(8)]
    fizz = scatter(r, s, curve([(0, 40), (0.4, 260), (s, 30)], s), lambda r, _: high(white(r, 0.012), r.uniform(1800, 4600)) * fall(0.012, r.uniform(0.001, 0.004)) * r.uniform(0.2, 1))
    return room(mix(s, *blobs, (fizz * a, 0.6), (low(tinted(r, s, 3), curve([(0, 700), (s, 190)], s, log=True)) * a, 1.7), (swarm(r, s, a, 6), 0.3)), 0.7, 0.2, 0.3)


@sound("beelzebub.wings", 1.5, -14.5, 1, most=1, weight=4)
def _(r, i):
    """Glass wings as long as a ship begin to beat until the beats become a tone."""
    s = 1.5
    f = curve([(0, 9), (0.55, 36, 1), (1.0, 62), (s, 66)], s, log=True)
    a = curve([(0, 0), (0.08, 0.8), (0.8, 1), (s, 0, 1)], s)
    beat = 0.5 + 0.5 * np.sin(TAU * np.cumsum(f) / SR)
    return room(mix(s, (band(white(r, s), 820, 0.8) * beat**3 * a, 1.6), (low(saw(f), 520) * a, 0.7), (band(saw(f * 2.01), 1500, 1.5) * a * beat, 0.35), (shards(r, s, 26, 2600, 6400, 0.05) * a, 0.35), (deep(r, s, a * beat), 2)), 0.9, 0.22, 0.45)


@sound("beelzebub.burst", 2.9, -10.5, 1, most=1, weight=8)
def _(r, i):
    s = 2.9
    a = curve([(0, 0), (0.05, 1), (1.1, 0.8), (s, 0, 1)], s)
    return room(mix(s, (boom(r, s, 185, 33, 0.26, 4.6, 4200), 1.1), (swarm(r, s, a, 38, 150, 340), 1.5), (tear(r, 0.7, 0.8), 0.6), (rustle(r, s, 900, 1.1) * a, 0.5), (whoosh(r, 0.9, 240, 2600, 500, 0.2, 0.9, 0.3, 0.9), 0.9), (deep(r, s, a), 1.8)), 1.7, 0.27, 0.42, 0.016, 6)


# ═════════════ Naberius, the hound of the gate, three heads in iron ═════════════


def jaw(r, sec, pitch, size):
    f = curve([(0, pitch * 0.8), (0.04, pitch * 1.5, 1), (0.12, pitch * 1.3), (sec, pitch * 0.62, 1)], sec, log=True)
    a = curve([(0, 0), (0.01, 1), (0.14, 0.85), (min(sec, 0.34), 0, 1), (sec, 0)], sec)
    return (throat(r, f, sec, "oaeo", size, 0.95, 0.5, 0.0) + 0.6 * throat(r, f * 0.5, sec, "oao", size * 1.3, 1.0, 0.4, 0.0)) * a


HEADS = ((118, 1.55), (98, 1.8), (138, 1.4))


@sound("naberius.cry", 1.3, -16.5, 2, most=1, weight=3)
def _(r, i):
    s = 1.3
    heads = [(jaw(r, 0.5, p * (1 + 0.06 * i), z), 0.9, 0.24 * k) for k, (p, z) in enumerate(HEADS)]
    return room(mix(s, *heads, (clank(r, 210, 0.7, 0.3, 0.6), 0.16, 0.02)), 1.1, 0.26, 0.4)


@sound("naberius.roar", 3.0, -11.5, 1, most=1, weight=8)
def _(r, i):
    s = 3.0
    heads = []
    for k, (p, z) in enumerate(HEADS):
        n = 2.5 - 0.1 * k
        heads.append((fiend(r, n, [(0, p * 0.5), (0.3, p * 0.92, 1), (1.4, p * 0.8), (n, p * 0.42, 1)], arc(n, 0.12, 0.62), z * 1.3, "oaeo", 1.0, 0.4, 1.335), 0.7, 0.19 * k))
    return room(mix(s, *heads, (boom(r, 1.5, 160, 33, 0.24, 4.4, 3000), 0.7), (clank(r, 147, 2.0, 1.1, 0.7), 0.22, 0.02), (gravel(r, 1.6, 34, 0.1, 0.4), 0.3, 0.3)), 2.0, 0.29, 0.4, 0.018, 8)


@sound("naberius.growl", 1.2, -20.5, 2, most=1, gap=0.6)
def _(r, i):
    s = 1.2
    return mix(s, *[(throat(r, curve([(0, p * 0.52), (0.5, p * 0.6), (s, p * 0.48)], s), s, "uoe", z * 1.2, 1.0, 0.45, 0.0) * arc(s, 0.16 + 0.1 * k, 0.7, 0.8), 0.7) for k, (p, z) in enumerate(HEADS[i:] + HEADS[:i])])


@sound("naberius.bark", 1.0, -13, 2, most=2, weight=4)
def _(r, i):
    s = 1.0
    order = (HEADS, HEADS[::-1])[i]
    return room(mix(s, *[(jaw(r, 0.42, p * 1.12, z), 1, 0.2 * k) for k, (p, z) in enumerate(order)], *[(thump(0.3, 190, 55, 0.025, 0.06, 4), 0.7, 0.2 * k + 0.015) for k in range(3)]), 0.8, 0.22, 0.42)


@sound("naberius.bite", 0.62, -14, 3, most=3, weight=3)
def _(r, i):
    """Jaws of iron close."""
    s = 0.62
    return room(mix(s, (jaw(r, 0.2, 130 + 9 * i, 1.4), 0.5), (clank(r, [318, 352, 291][i], 0.45, 0.17, 1.3), 1, 0.1), (clank(r, [702, 655, 760][i], 0.3, 0.08, 1.2), 0.6, 0.112), (thump(0.24, 230, 60, 0.02, 0.05, 4), 1.1, 0.1), (snap(r, 0.08, 1500, 1.2), 0.7, 0.1)), 0.6, 0.2, 0.45)


@sound("naberius.howl", 3.1, -14, 1, most=1, weight=5)
def _(r, i):
    s = 3.1
    parts = []
    for k, (f, z) in enumerate(((196, 1.35), (233, 1.2), (147, 1.6))):
        n = s - 0.22 * k
        p = curve([(0, f * 0.62), (0.45, f, 1), (1.5, f * 1.03), (2.2, f * 0.97), (n, f * 0.6, 1)], n, log=True)
        parts.append((throat(r, p, n, "uouu", z, 0.35, 0.25, 0.012) * curve([(0, 0), (0.3, 0.9), (1.7, 1), (n, 0, 1)], n), 0.8, 0.22 * k))
    return room(mix(s, *parts, (deep(r, s, arc(s, 0.4, 0.6)), 0.8)), 2.8, 0.42, 0.35, 0.03, 11)


# ═════════════ Adramelech, chancellor of the sun ═════════════


def shing(r, freq, sec, life=0.35):
    """A long blade leaves its sheath."""
    f = freq * np.array([1, 1.503, 2.11, 2.74, 3.42])
    up = curve([(0, 0), (0.05, 1), (sec, 0.5)], sec)
    return (modes(sec, f, life / np.arange(1, 6) ** 0.5, 1 / np.arange(1, 6) ** 0.6, r) + 0.7 * band(white(r, sec), curve([(0, freq * 1.6), (0.12, freq * 3.2), (sec, freq * 2.6)], sec, log=True), 3) * fall(sec, 0.07)) * up


@sound("adramelech.cry", 1.8, -16, 2, most=1, weight=4)
def _(r, i):
    s = 1.8
    a = arc(s, 0.22, 0.62)
    return room(mix(s, (fiend(r, s, [(0, 62), (0.5, 82 + 5 * i), (1.2, 78), (s, 58)], a, 1.8, "oao", 0.75, 0.25, 1.498), 1), (choir(r, 1.7, ["D3", "A3"], "oa", 0.3, 1.2), 0.45, 0.05), (roar(r, s, 230, 1.3, a), 0.4), (shing(r, 880, 0.9), 0.16, 0.12)), 1.8, 0.34, 0.45)


@sound("adramelech.roar", 3.3, -11, 1, most=1, weight=9)
def _(r, i):
    s = 3.3
    a = curve([(0, 0), (0.16, 1), (2.0, 0.95), (s, 0, 1)], s)
    return room(mix(s, (fiend(r, s, [(0, 60), (0.4, 98, 1), (1.7, 88), (s, 50, 1)], a, 1.9, "oaao", 0.85, 0.3, 1.498), 1.1), (choir(r, 3.1, ["D3", "A3", "D4", "F4"], "aa", 0.25, 1.1), 0.5, 0.08), (roar(r, s, 260, 1.8, a), 0.9), *[(shing(r, 740 * 2 ** (k * 3 / 12), 1.0), 0.13, 0.1 + 0.09 * k) for k in range(6)], (boom(r, 1.6, 165, 34, 0.26, 4.4, 3600), 0.7)), 2.4, 0.32, 0.5, 0.02, 9)


@sound("adramelech.growl", 1.2, -20.5, 2, most=1, gap=0.6)
def _(r, i):
    s = 1.2
    a = arc(s, 0.16, 0.7, 0.8)
    return mix(s, (fiend(r, s, [(0, 60 + 4 * i), (0.5, 70 + 4 * i), (s, 54)], a, 1.8, "uou", 0.9, 0.35, 1.498), 1), (roar(r, s, 240, 1.0, a), 0.4))


@sound("adramelech.fan", 1.7, -14, 2, most=1, weight=4)
def _(r, i):
    """Nine burning blades open like the tail of a proud bird, one after another."""
    s = 1.7
    out = []
    for k in range(9):
        at = 0.02 + 0.92 * (1 - (1 - k / 9) ** 1.35)
        out += [(shing(r, (620 + 14 * i) * 2 ** ((0, 2, 3, 5, 7, 8, 10, 12, 14)[k] / 12), 0.7), 0.42, at), (roar(r, 0.4, 420, 1.6, curve([(0, 0), (0.04, 1), (0.4, 0, 2)], 0.4)), 0.35, at)]
    return room(mix(s, *out, (whoosh(r, 1.2, 220, 1500, 700, 0.75, 0.9, 0.2, 0.8), 0.6)), 1.3, 0.27, 0.6)


@sound("adramelech.blade", 0.75, -15, 4, most=4, weight=3)
def _(r, i):
    s = 0.75
    return room(mix(s, (whoosh(r, 0.24, 420, 2600, 1000, 0.6, 1.1, 0.25, 0.7), 1), (shing(r, 700 + 60 * i, 0.6, 0.25), 0.4, 0.08), (thump(0.3, 210, 56, 0.025, 0.07, 4), 1, 0.12), (roar(r, 0.55, 420, 1.7, curve([(0, 0), (0.03, 1), (0.55, 0, 2)], 0.55)), 0.9, 0.12), (crackle(r, 0.5, 120) * fall(0.5, 0.14), 0.4, 0.14)), 0.7, 0.2, 0.55)


@sound("adramelech.sun", 3.2, -14.5, 1, most=1, weight=5)
def _(r, i):
    """He gathers a sun over his hand. It stops dead at 3.0 s."""
    s, stop = 3.2, 3.0
    a = curve([(0, 0), (stop - 0.02, 1, 1.3), (stop + 0.02, 0), (s, 0)], s)
    t = clock(s)
    shine = sum(np.sin(TAU * f * t + r.uniform(0, TAU)) * np.maximum(0, np.sin(TAU * q * t)) ** 2 for f, q in ((587.3, 3), (880, 4.5), (1174.7, 6), (1760, 8)))
    return room(mix(s, (rising(r, stop, 55, 440, 0.8), 0.6), (roar(r, s, curve([(0, 150), (stop, 420), (s, 420)], s), 1.6, a), 1), (shine * a**2, 0.1), (choir(r, 3.0, ["D3", "A3", "E4"], "ua", 2.6, 1.1), 0.5), (deep(r, s, a), 1.6)), 1.8, 0.28, 0.5, 0.016, 8)


@sound("adramelech.flare", 3.2, -11, 1, most=1, weight=9)
def _(r, i):
    s = 3.2
    a = curve([(0, 0), (0.04, 1), (1.2, 0.75), (s, 0, 1)], s)
    return room(mix(s, (boom(r, s, 200, 33, 0.32, 5, 6200), 1.2), (roar(r, s, 330, 2.0, a), 1.2), (choir(r, 2.8, ["D3", "A3", "D4", "F#4"], "aa", 0.06, 1.05), 0.55), *[(shing(r, 990 * 2 ** (k * 4 / 12), 1.2, 0.5), 0.14, 0.03 * k) for k in range(5)], (crackle(r, s, 130) * a, 0.6), (deep(r, s, a), 1.6)), 2.4, 0.3, 0.55, 0.014, 9)


# ═════════════ Lilith, queen of the night ═════════════


def feather(r, sec, a, weight=1.0):
    """Many soft feathers: air without an edge."""
    folds = scatter(r, sec, 260, lambda r, _: band(white(r, 0.05), r.uniform(420, 2100) / weight, 1.0) * fall(0.05, r.uniform(0.005, 0.016)) * r.uniform(0.1, 1))
    return (folds * 0.9 + band(white(r, sec), 620 / weight * (1 + 0.3 * drift(r, sec, 5)), 0.8) * 0.9) * a


def hoot(r, sec, freq, size=2.1):
    """An owl as tall as a tower: a hollow note with hardly any overtones."""
    f = curve([(0, freq * 0.86), (0.07, freq), (sec * 0.7, freq * 0.985), (sec, freq * 0.88)], sec) * (1 + 0.006 * np.sin(TAU * 6 * clock(sec)))
    a = curve([(0, 0), (0.09, 1), (sec * 0.65, 0.85), (sec, 0, 1)], sec)
    return (sine(f) + 0.45 * sine(2 * f) + 0.3 * sine(3 * f) + 0.16 * sine(5 * f) + 0.5 * band(white(r, sec), f * 2.5, 4) + 0.35 * throat(r, f, sec, "u", size, 0.1, 0.2, 0.004)) * a


@sound("lilith.cry", 2.0, -17, 2, most=1, weight=3)
def _(r, i):
    s = 2.0
    f = 185 - 14 * i
    whisper = band(white(r, s), 2300 * (1 + 0.3 * drift(r, s, 4)), 2.2) * np.clip(drift(r, s, 6), 0, 1)
    return room(mix(s, (hoot(r, 0.34, f), 0.7), (hoot(r, 1.0, f * 0.94), 1, 0.48), (whisper, 0.3), (feather(r, s, arc(s, 0.6, 0.6), 1.3), 0.25)), 2.6, 0.42, 0.35, 0.03, 12)


@sound("lilith.roar", 3.0, -11.5, 1, most=1, weight=8)
def _(r, i):
    s = 3.0
    a = curve([(0, 0), (0.1, 1), (1.5, 0.9), (s, 0, 1)], s)
    f = curve([(0, 520), (0.16, 1180, 1), (0.9, 990), (1.9, 700), (s, 420, 1)], s, log=True) * (1 + 0.05 * drift(r, s, 45))
    screech = (band(saw(f) + saw(f * 1.013, start=0.3), f * 2.2, 1.0) + band(white(r, s), f * 2, 2.5) * 1.6) * curve([(0, 0), (0.05, 1), (1.3, 0.7), (2.0, 0, 1), (s, 0)], s)
    return room(mix(s, (screech, 0.42), (fiend(r, s, [(0, 58), (0.3, 92, 1), (1.6, 80), (s, 48, 1)], a, 2.0, "oauo", 0.8, 0.45, 1.189), 1), (feather(r, s, a, 1.2), 0.7), (choir(r, 2.8, ["B2", "D3", "A#3"], "uu", 0.5, 1.3), 0.4, 0.1), (boom(r, 1.5, 140, 32, 0.24, 4, 2400), 0.6)), 2.6, 0.36, 0.4, 0.022, 12)


@sound("lilith.growl", 1.2, -21, 2, most=1, gap=0.6)
def _(r, i):
    s = 1.2
    a = arc(s, 0.2, 0.7, 0.8)
    purr = 0.5 + 0.5 * np.sin(TAU * np.cumsum(24 + 3 * drift(r, s, 5)) / SR)
    return mix(s, (throat(r, curve([(0, 88 + 6 * i), (0.6, 99 + 6 * i), (s, 82)], s), s, "uou", 1.6, 0.5, 0.6, 0.0) * a * (0.35 + 0.65 * purr), 1), (feather(r, s, a, 1.4), 0.3))


@sound("lilith.hoot", 1.3, -17.5, 2, most=2, weight=2)
def _(r, i):
    s = 1.3
    return room(hoot(r, s, 165 + 22 * i), 2.4, 0.4, 0.3, 0.03, 12)


@sound("lilith.feathers", 2.3, -15.5, 2, most=2, weight=3)
def _(r, i):
    """A storm of dark feathers. Each has an edge."""
    s = 2.3
    a = curve([(0, 0), (0.4, 1), (1.5, 0.9), (s, 0, 1)], s)
    turn = 0.6 + 0.4 * np.sin(TAU * np.cumsum(curve([(0, 1.5), (1.2, 3.4), (s, 2)], s)) / SR)
    cuts = [(slice_(r, 0.2, 1500, 5200, 0.3), r.uniform(0.25, 0.5), 0.35 + 0.17 * k + r.uniform(0, 0.08)) for k in range(9)]
    return room(mix(s, (feather(r, s, a * turn, 0.85), 1.5), (gale(r, s, 360, 2.4, 1.0) * a, 0.8), *cuts, (deep(r, s, a * turn), 1.3)), 0.9, 0.2, 0.45)


@sound("lilith.night", 2.8, -13.5, 1, most=1, weight=6)
def _(r, i):
    """The light goes out: everything is drawn inward, one low beat, then a dark that hums."""
    s = 2.8
    draw_in = band(white(r, 0.9), curve([(0, 3200), (0.9, 260)], 0.9, log=True), 1.2) * curve([(0, 0), (0.82, 1, 1.6), (0.9, 0)], 0.9)
    f = curve([(0, 73.4), (s, 69.3)], s)
    hum = sum(sine(f * k, start=0.1 * k) / k**0.8 for k in (1, 1.5, 2, 2.38, 4, 4.76, 7.14)) * curve([(0, 0), (0.9, 0), (1.3, 1), (2.0, 0.8), (s, 0)], s)
    return room(mix(s, (draw_in, 1.1), (boom(r, 1.8, 120, 29, 0.34, 4, 1300), 1.2, 0.88), (hum, 0.35), (choir(r, 1.8, ["B2", "D3", "F3"], "uu", 0.4, 1.4), 0.6, 0.95), (hoot(r, 0.8, 139), 0.25, 1.5)), 2.8, 0.38, 0.25, 0.024, 13)


@sound("lilith.wings", 1.4, -16, 2, most=2, weight=3)
def _(r, i):
    """Wings as wide as a house, and almost no sound."""
    s = 1.4
    beat = curve([(0, 0), (0.16, 1), (0.42, 0.12), (0.62, 0.9), (0.95, 0.1), (s, 0)], s)
    return room(mix(s, (feather(r, s, beat, 1.5 - 0.1 * i), 1.4), (whoosh(r, 0.6, 90, 420, 160, 0.3, 0.8, 0.1, 1), 1.1), (whoosh(r, 0.6, 85, 380, 150, 0.35, 0.8, 0.1, 1), 1, 0.44), (deep(r, s, beat, 95), 2.4)), 0.9, 0.2, 0.3)


@sound("lilith.claw", 0.9, -14.5, 2, most=2, weight=3)
def _(r, i):
    s = 0.9
    rips = [(slice_(r, 0.26, 1300 - 120 * k, 5200, 0.5), 0.8 - 0.12 * k, 0.045 * k) for k in range(3)]
    return room(mix(s, *rips, (tear(r, 0.4, 0.75), 0.6, 0.04), (thump(0.34, 180, 48, 0.03, 0.08, 4), 1, 0.05), (feather(r, 0.7, curve([(0, 0), (0.08, 1), (0.7, 0)], 0.7)), 0.6, 0.1)), 1.0, 0.24, 0.45)


# ═════════════ Astaroth, duke of vipers ═════════════


def hiss(r, sec, a, freq=4200):
    f = freq * (1 + 0.12 * drift(r, sec, 7))
    return (band(white(r, sec), f, 1.1) + 0.5 * band(white(r, sec), f * 1.7, 2)) * a * (0.85 + 0.15 * drift(r, sec, 34))


def scales(r, sec, a, rate=150):
    """Hard scales over stone."""
    return (scatter(r, sec, rate, lambda r, _: band(white(r, 0.02), r.uniform(900, 3800), 2) * fall(0.02, r.uniform(0.001, 0.004)) * r.uniform(0.2, 1)) + 0.7 * band(white(r, sec), 1250, 1.2) * (0.6 + 0.4 * drift(r, sec, 14))) * a


@sound("astaroth.cry", 1.6, -16.5, 2, most=1, weight=3)
def _(r, i):
    s = 1.6
    a = arc(s, 0.25, 0.6)
    return room(mix(s, (hiss(r, s, curve([(0, 0), (0.2, 1), (0.8, 0.5), (s, 0)], s), 3600 + 300 * i), 0.5), (fiend(r, s, [(0, 58), (0.6, 70 + 4 * i), (s, 47)], a, 1.9, "eoe", 0.9, 0.5, 1.26), 0.9), (scales(r, s, a, 60), 0.25)), 1.2, 0.26, 0.45)


@sound("astaroth.roar", 3.0, -11.5, 1, most=1, weight=8)
def _(r, i):
    s = 3.0
    a = curve([(0, 0), (0.14, 1), (1.8, 0.9), (s, 0, 1)], s)
    return room(mix(s, (fiend(r, s, [(0, 52), (0.35, 88, 1), (1.6, 76), (s, 42, 1)], a, 2.0, "eaeo", 1.0, 0.55, 1.26), 1.1), (hiss(r, s, curve([(0, 0), (0.1, 1), (1.4, 0.8), (s, 0, 1)], s), 3300), 0.75), (hiss(r, s, curve([(0, 0), (0.9, 0), (1.1, 0.8), (s, 0)], s), 4700), 0.4), (scales(r, s, a, 170), 0.4), (boom(r, 1.5, 150, 32, 0.24, 4.3, 2800), 0.7)), 2.0, 0.28, 0.42, 0.018, 9)


@sound("astaroth.growl", 1.2, -20.5, 2, most=1, gap=0.6)
def _(r, i):
    s = 1.2
    a = arc(s, 0.18, 0.7, 0.8)
    rattle = (0.5 + 0.5 * np.sin(TAU * np.cumsum(curve([(0, 15), (0.7, 27), (s, 18)], s)) / SR)) ** 3
    return mix(s, (throat(r, np.full(count(s), 60.0 + 5 * i), s, "eoe", 1.8, 1.0, 0.5, 0.0) * a, 0.8), (band(white(r, s), 3300, 1.5) * rattle * a, 0.7))


@sound("astaroth.hiss", 1.2, -18.5, 3, most=3)
def _(r, i):
    s = 1.2
    return room(mix(s, (hiss(r, s, curve([(0, 0), (0.07, 1), (0.5, 0.55), (0.75, 0.8), (s, 0, 1)], s), [3400, 4200, 3800][i]), 1), (scales(r, s, arc(s), 45), 0.3)), 0.7, 0.18, 0.55)


@sound("astaroth.strike", 0.62, -14.5, 3, most=4, weight=3)
def _(r, i):
    s = 0.62
    return room(mix(s, (hiss(r, 0.14, curve([(0, 0), (0.11, 1), (0.14, 0)], 0.14), 3900), 0.8), (whoosh(r, 0.16, 500, 3400, 1700, 0.8, 1.3, 0.3, 0.5), 0.8), (wood(r, 520 + 50 * i, 0.12, 0.03, 1.3), 0.9, 0.12), (thump(0.24, 230, 64, 0.02, 0.05, 4), 1.1, 0.12), (blob(r, 0.16, 460, 140, 1.2), 0.5, 0.14), (scales(r, 0.4, fall(0.4, 0.1), 200), 0.5, 0.13)), 0.5, 0.18, 0.5)


@sound("astaroth.venom", 1.5, -15.5, 2, most=2, weight=3)
def _(r, i):
    """Spit, and the stone begins to smoke."""
    s = 1.5
    burn = scatter(r, s, curve([(0, 0), (0.2, 420), (0.7, 200), (s, 20)], s), lambda r, _: high(white(r, 0.014), r.uniform(1600, 5200)) * fall(0.014, r.uniform(0.001, 0.005)) * r.uniform(0.2, 1))
    a = curve([(0, 0), (0.17, 0), (0.22, 1), (0.9, 0.5), (s, 0)], s)
    return room(mix(s, (whoosh(r, 0.2, 700, 2600, 1300, 0.7, 1.2, 0.3, 0.4), 0.8), (splash(r, 0.6, 0.9), 0.7, 0.17), (slap(r, 0.08, 1100, 0.012), 0.9, 0.17), (burn, 0.8), (band(white(r, s), 2500 + 300 * i, 0.9) * a, 0.6), (bubbles(r, 1.2, 70, 220, 800), 0.6, 0.25)), 0.7, 0.2, 0.5)


@sound("astaroth.coil", 1.7, -17, 2, most=2, weight=2)
def _(r, i):
    s = 1.7
    a = curve([(0, 0), (0.3, 0.9), (1.1, 1), (s, 0)], s) * (0.7 + 0.3 * np.sin(TAU * np.cumsum(curve([(0, 1.2), (s, 2.2 + 0.3 * i)], s)) / SR))
    return room(mix(s, (scales(r, s, a, 260), 1), (stone(r, 0.4, 0.8), 0.25, 0.5), (deep(r, s, a, 150), 1.5), (gravel(r, s, 30, 0.08, 0.25), 0.3)), 0.6, 0.18, 0.45)


@sound("astaroth.nest", 2.8, -14, 1, most=1, weight=5)
def _(r, i):
    """The floor is full of vipers, and all of them have noticed you."""
    s = 2.8
    out = []
    for k in range(9):
        n = r.uniform(0.7, 1.3)
        out.append((hiss(r, n, curve([(0, 0), (0.1, 1), (n * 0.5, 0.6), (n, 0)], n), r.uniform(2700, 5200)), r.uniform(0.35, 0.7), r.uniform(0, s - n)))
    a = arc(s, 0.4, 0.75)
    return room(mix(s, *out, (scales(r, s, a, 380), 0.8), (deep(r, s, a, 140), 1.6)), 0.9, 0.2, 0.5)


# ═════════════ Naamah, the singer ═════════════


def bronze(r, freq, sec, life=1.6, hard=0.6):
    """A string of bronze on a frame of horn: plucked, with a bell inside."""
    return pluck(r, freq, sec, life, 0.75 * hard, 0.12) * 0.9 + 0.35 * modes(sec, freq * np.array([2.003, 3.02, 4.07, 5.4]), life * np.array([0.5, 0.35, 0.22, 0.15]), np.array([0.6, 0.45, 0.3, 0.2]), r)


def singer(r, points, sec, vowels="oa", size=0.95):
    f = curve(points, sec, log=True)
    f = f * (1 + 0.011 * np.clip(clock(sec) / 0.5, 0, 1) * np.sin(TAU * 5.4 * clock(sec)))
    return throat(r, f, sec, vowels, size, 0.0, 0.08, 0.0) + 0.45 * throat(r, f * 0.5, sec, vowels, size * 1.5, 0.1, 0.1, 0.0)


@sound("naamah.cry", 2.3, -17, 2, most=1, weight=3)
def _(r, i):
    """Three notes, and nobody who heard them slept well."""
    s = 2.3
    k = 2 ** (-2 * i / 12)
    line = singer(r, [(0, 440 * k), (0.5, 440 * k), (0.58, 466.2 * k), (1.1, 466.2 * k), (1.2, 349.2 * k), (s, 349.2 * k)], s, "uoau") * curve([(0, 0), (0.12, 0.8), (0.9, 1), (1.6, 0.8), (s, 0, 1)], s)
    return room(mix(s, (line, 0.9), (bronze(r, 110 * k, 2.0), 0.35), (bronze(r, 174.6 * k, 1.4), 0.25, 1.12)), 2.8, 0.42, 0.45, 0.03, 10)


@sound("naamah.roar", 2.9, -12, 1, most=1, weight=8)
def _(r, i):
    s = 2.9
    a = curve([(0, 0), (0.06, 1), (1.5, 0.9), (s, 0, 1)], s)
    scream = sum(singer(r, [(0, f * 0.9), (0.12, f, 1), (1.6, f * 1.02), (s, f * 0.8, 1)], s, "aea", 0.9) for f in (466.2, 493.9, 698.5, 740)) * a
    return room(mix(s, (scream, 0.42), (choir(r, 2.7, ["A2", "Bb2", "E3"], "oa", 0.12, 1.4), 0.7), *[(bronze(r, f, 2.4, 2.0, 1), 0.4) for f in (55, 82.4, 116.5)], (boom(r, 1.4, 150, 34, 0.22, 4.2, 3000), 0.6)), 2.8, 0.36, 0.5, 0.02, 10)


@sound("naamah.growl", 1.3, -21, 2, most=1, gap=0.6)
def _(r, i):
    s = 1.3
    a = arc(s, 0.25, 0.7, 0.85)
    return room(mix(s, (throat(r, np.full(count(s), 146.8 - 8 * i), s, "uuo", 1.5, 0.15, 0.15, 0.006) * a, 1), (throat(r, np.full(count(s), 155.6 - 8 * i), s, "uuo", 1.5, 0.15, 0.15, 0.006) * a, 0.6)), 1.6, 0.3, 0.35)


@sound("naamah.harp", 1.8, -16, 2, most=2, weight=3)
def _(r, i):
    """A run over bronze strings. The scale has a crooked step in it."""
    s = 1.8
    steps = (0, 1, 4, 5, 7, 8, 11, 12, 13, 16)
    order = steps if i == 0 else steps[::-1]
    return room(mix(s, *[(bronze(r, 146.8 * 2 ** (n / 12), 1.1, 1.1, 0.8), 0.45, 0.062 * k) for k, n in enumerate(order)], (bronze(r, 73.4, 1.2, 1.6, 1), 0.6, 0.62)), 1.8, 0.32, 0.55)


@sound("naamah.string", 1.0, -15, 4, most=4, weight=3)
def _(r, i):
    """One string, pulled so hard that the air is cut."""
    s = 1.0
    f = (110, 116.5, 146.8, 98)[i]
    return room(mix(s, (bronze(r, f, s, 0.9, 1), 1), (bronze(r, f * 2.005, 0.8, 0.5, 1), 0.5), (slice_(r, 0.2, 2200, 6800, 0.4), 0.5), (thump(0.24, 190, 58, 0.02, 0.05, 4), 0.8), (tick(r, 3300), 0.7)), 1.0, 0.24, 0.55)


@sound("naamah.wail", 3.3, -13.5, 1, most=1, weight=5)
def _(r, i):
    s = 3.3
    a = curve([(0, 0), (0.35, 0.8), (1.4, 1), (2.3, 0.85), (s, 0, 1)], s)
    top = singer(r, [(0, 440), (0.7, 466.2), (1.2, 587.3), (1.9, 698.5), (2.3, 659.3), (s, 466.2)], s, "uoaau") * a
    under_ = singer(r, [(0, 293.7), (0.7, 293.7), (1.2, 349.2), (1.9, 466.2), (2.3, 440), (s, 293.7)], s, "uoaau", 1.05) * a
    return room(mix(s, (top, 0.8), (under_, 0.6), (choir(r, 3.2, ["D3", "A3"], "uo", 0.8, 1.3), 0.5), (gale(r, s, 520, 1.6, 0.6) * a, 0.3)), 3.2, 0.44, 0.5, 0.03, 10)


@sound("naamah.chord", 2.6, -12.5, 2, most=2, weight=6)
def _(r, i):
    s = 2.6
    notes = ((73.4, 110, 155.6, 220, 311.1), (65.4, 98, 138.6, 207.7, 277.2))[i]
    return room(mix(s, *[(bronze(r, f, 2.4, 1.8, 1), 0.55, 0.006 * k) for k, f in enumerate(notes)], (boom(r, 1.4, 150, 36, 0.2, 4.2, 3400), 0.9), (choir(r, 1.8, ["D3", "Eb3", "A3"], "aa", 0.03, 1.2), 0.45), (slap(r, 0.1, 2100, 0.01), 0.7)), 2.2, 0.32, 0.5, 0.014, 10)


# ═════════════ Andras, the owl-headed rider on the black wolf ═════════════


def paw(r, k):
    return mix(0.3, (thump(0.3, 165 - 9 * (k % 3), 58, 0.022, 0.045, 3.2), 1), (stone(r, 0.24, 0.7), 0.5), (dust(r, 0.2, 1400, 350, 0.03), 0.4))


@sound("andras.cry", 1.7, -16.5, 2, most=1, weight=3)
def _(r, i):
    s = 1.7
    f = curve([(0, 66 + 5 * i), (0.5, 84 + 5 * i), (s, 60)], s)
    return room(mix(s, (hoot(r, 0.5, 220 - 12 * i, 1.7), 0.6), (throat(r, f, s, "uoeo", 1.6, 1.0, 0.45, 0.0) * arc(s, 0.5, 0.7), 0.9), (shing(r, 1100, 0.6), 0.12, 0.9)), 1.5, 0.3, 0.4)


@sound("andras.roar", 3.0, -11.5, 1, most=1, weight=8)
def _(r, i):
    s = 3.0
    a = curve([(0, 0), (0.12, 1), (1.7, 0.9), (s, 0, 1)], s)
    f = curve([(0, 150), (0.4, 262, 1), (1.5, 277), (s, 165, 1)], s, log=True)
    return room(mix(s, (fiend(r, s, [(0, 58), (0.3, 96, 1), (1.6, 82), (s, 46, 1)], a, 1.8, "oaeo", 1.0, 0.45, 1.335), 1), (throat(r, f, s, "uoau", 1.25, 0.3, 0.25, 0.013) * a, 0.55), (gale(r, s, 460, 2.6, 1.2) * a, 0.7), *[(shing(r, 830 * 2 ** (k * 5 / 12), 0.9), 0.14, 0.2 + 0.12 * k) for k in range(3)], (boom(r, 1.4, 155, 34, 0.22, 4.2, 2800), 0.6)), 2.0, 0.3, 0.45, 0.018, 8)


@sound("andras.growl", 1.2, -20.5, 2, most=1, gap=0.6)
def _(r, i):
    s = 1.2
    return mix(s, (throat(r, curve([(0, 68 + 6 * i), (0.4, 80 + 6 * i), (s, 62)], s), s, "uoe", 1.5, 1.0, 0.5, 0.0) * arc(s, 0.15, 0.7, 0.8), 1))


@sound("andras.howl", 2.9, -14, 1, most=1, weight=5)
def _(r, i):
    s = 2.9
    f = curve([(0, 138), (0.5, 247, 1), (1.5, 262), (2.1, 247), (s, 156, 1)], s, log=True)
    a = curve([(0, 0), (0.3, 0.9), (1.8, 1), (s, 0, 1)], s)
    return room(mix(s, (throat(r, f, s, "uouu", 1.25, 0.25, 0.25, 0.012) * a, 1), (throat(r, f * 0.5, s, "uou", 1.7, 0.6, 0.3, 0.008) * a, 0.5), (gale(r, s, 420, 1.4, 0.6) * a, 0.3)), 3.0, 0.42, 0.4, 0.03, 11)


@sound("andras.gallop", 2.1, -15, 1, most=1, weight=3)
def _(r, i):
    """The wolf comes: four beats and a breath."""
    s = 2.1
    steps = []
    for lap in range(4):
        for k, at in enumerate((0.0, 0.085, 0.19, 0.275)):
            steps.append((paw(r, k + lap), (0.55, 0.75, 0.9, 1)[lap] * (1 if k in (0, 2) else 0.8), 0.02 + 0.48 * lap + at + r.uniform(0, 0.008)))
    breath = throat(r, np.full(count(s), 92.0), s, "eoe", 1.4, 0.8, 1.0, 0.0) * (0.5 + 0.5 * np.sin(TAU * 2.08 * clock(s) + 3.6)) ** 2
    return room(mix(s, *steps, (breath, 0.25), (gravel(r, s, 26, 0.08, 0.3), 0.3)), 0.6, 0.18, 0.4)


@sound("andras.blade", 0.95, -14, 3, most=3, weight=4)
def _(r, i):
    """A sword as long as the wolf."""
    s = 0.95
    return room(mix(s, (whoosh(r, 0.36, 180, 1900 + 160 * i, 420, 0.55, 0.9, 0.2, 0.9), 1.3), (slice_(r, 0.28, 1500, 6200, 0.4), 0.7, 0.08), (shing(r, 560 + 45 * i, 0.8, 0.45), 0.3, 0.12), (thump(0.4, 170, 46, 0.03, 0.09, 4), 1, 0.2), (gale(r, 0.8, 500, 3, 1) * curve([(0, 0), (0.2, 1), (0.8, 0)], 0.8), 0.5)), 0.9, 0.23, 0.5)


@sound("andras.blades", 1.8, -13, 1, most=1, weight=5)
def _(r, i):
    s = 1.8
    cuts = []
    for k in range(8):
        at = 0.04 + 1.05 * (1 - (1 - k / 8) ** 1.4)
        cuts += [(slice_(r, 0.24, 1300 + 90 * k, 5600 + 250 * k, 0.4), 0.6, at), (shing(r, 520 * 2 ** (((0, 7, 3, 10, 5, 12, 8, 15)[k]) / 12), 0.6, 0.3), 0.25, at + 0.02), (thump(0.2, 190, 62, 0.02, 0.04, 4), 0.55, at + 0.05)]
    return room(mix(s, *cuts, (gale(r, s, 560, 3, 1.2) * arc(s, 0.2, 0.6), 0.8)), 1.0, 0.23, 0.55)


# ═════════════ Mammon, who counts ═════════════


def coin(r, freq=1900, sec=0.22, life=0.09):
    return modes(sec, freq * np.array([1, 1.42, 1.93, 2.58, 3.17]) * r.uniform(0.99, 1.01, 5), life * np.array([1, 0.8, 0.6, 0.45, 0.35]), np.array([0.9, 1, 0.7, 0.5, 0.35]), r)


def avalanche(r, sec, rate, bottom=950, top=2900):
    return scatter(r, sec, rate, lambda r, _: coin(r, bottom * (top / bottom) ** r.uniform(0, 1), 0.16, r.uniform(0.03, 0.09)) * r.uniform(0.15, 0.7))


@sound("mammon.cry", 1.9, -16, 2, most=1, weight=4)
def _(r, i):
    """He laughs like a full chest being dragged."""
    s = 1.9
    laugh = np.zeros(count(s))
    for k, at in enumerate((0.05, 0.36, 0.64, 0.9, 1.14)):
        n = 0.26
        x = fiend(r, n, [(0, 84 - 5 * k), (0.08, 78 - 5 * k), (n, 56 - 3 * k)], curve([(0, 0), (0.03, 1), (n, 0, 1)], n), 2.1, "ao", 0.9, 0.35, 1.26)
        j = count(at)
        laugh[j : j + len(x)] += x[: len(laugh) - j] * (1 - 0.1 * k)
    return room(mix(s, (laugh, 1), (avalanche(r, s, 9 + 5 * i), 0.3), (deep(r, s, arc(s)), 0.7)), 1.3, 0.28, 0.4)


@sound("mammon.roar", 3.0, -11.5, 1, most=1, weight=8)
def _(r, i):
    s = 3.0
    a = curve([(0, 0), (0.16, 1), (1.9, 0.95), (s, 0, 1)], s)
    return room(mix(s, (fiend(r, s, [(0, 46), (0.4, 74, 1), (1.7, 66), (s, 38, 1)], a, 2.5, "oaou", 1.0, 0.35, 1.26), 1.2), (avalanche(r, s, curve([(0, 10), (0.6, 60), (s, 8)], s)), 0.4), (modes(s, 98 * np.array([1, 1.51, 2.02, 2.76, 3.4]), np.array([2.4, 1.8, 1.4, 0.9, 0.6]), np.array([1, 0.8, 0.6, 0.4, 0.25]), r), 0.35, 0.02), (boom(r, 1.7, 145, 30, 0.28, 4.4, 2800), 0.8), (deep(r, s, a), 1.2)), 2.1, 0.29, 0.4, 0.02, 9)


@sound("mammon.growl", 1.2, -20.5, 2, most=1, gap=0.6)
def _(r, i):
    s = 1.2
    a = arc(s, 0.15, 0.7, 0.8)
    return mix(s, (fiend(r, s, [(0, 48 + 4 * i), (0.5, 56 + 4 * i), (s, 42)], a, 2.3, "uou", 1.0, 0.4, 1.26), 1), (avalanche(r, s, 8), 0.2))


@sound("mammon.coins", 2.8, -13.5, 1, most=1, weight=5)
def _(r, i):
    """A hill of gold gives way."""
    s = 2.8
    a = curve([(0, 0), (0.5, 1), (1.6, 0.9), (s, 0, 1)], s)
    return room(mix(s, (avalanche(r, s, curve([(0, 20), (0.7, 330), (1.8, 240), (s, 16)], s), 800, 3000), 0.9), (avalanche(r, s, curve([(0, 4), (0.9, 30), (s, 2)], s), 330, 700), 0.8), (gravel(r, s, 60, 0.2, 0.7) * a, 0.5), (deep(r, s, a, 190), 2.2)), 1.0, 0.2, 0.5)


@sound("mammon.coin", 1.6, -13, 2, most=2, weight=5)
def _(r, i):
    """One coin, as big as a gate, lands on its edge and falls over."""
    s = 1.6
    f = 196 - 18 * i
    disk = modes(1.5, f * np.array([1, 1.73, 2.33, 3.12, 3.9, 5.1]), np.array([1.0, 0.8, 0.7, 0.45, 0.3, 0.2]), np.array([1, 0.9, 0.7, 0.55, 0.4, 0.3]), r)
    wobble = curve([(0, 1), (0.3, 0.75), (1.5, 0.6)], 1.5) * (0.65 + 0.35 * np.sin(TAU * np.cumsum(curve([(0, 5), (1.5, 19, 1.5)], 1.5)) / SR))
    return room(mix(s, (disk * wobble, 0.9), (thump(0.5, 150, 40, 0.035, 0.11, 4), 1.2), (stone(r, 0.6, 2.2), 0.8), (slap(r, 0.08, 1800, 0.008), 0.7)), 1.2, 0.25, 0.5)


@sound("mammon.melt", 2.4, -14.5, 1, most=1, weight=4)
def _(r, i):
    """Gold that runs: thick, slow, and very hot."""
    s = 2.4
    a = curve([(0, 0), (0.3, 1), (1.7, 0.9), (s, 0)], s)
    glugs = [(blob(r, r.uniform(0.2, 0.36), r.uniform(190, 330), r.uniform(60, 100), 1.3), r.uniform(0.5, 0.9), 0.1 + 0.2 * k + r.uniform(0, 0.08)) for k in range(10)]
    return room(mix(s, *glugs, (roar(r, s, 210, 1.1, a), 0.9), (sizzle(r, s, 150) * a, 0.5), (low(tinted(r, s, 3), 380 * (1 + 0.3 * drift(r, s, 4))) * a, 1.6), (modes(s, np.array([392.0, 587.3]), np.array([1.6, 1.2]), np.array([0.6, 0.4]), r), 0.12, 0.1)), 0.9, 0.22, 0.4)


@sound("mammon.gold", 3.6, -11.5, 1, most=1, weight=8)
def _(r, i):
    s = 3.6
    f = 82.4 * np.array([1, 1.48, 2.0, 2.41, 2.97, 3.58, 4.21, 5.3, 6.4, 7.7])
    body = modes(s, f * r.uniform(0.998, 1.002, 10), 3.2 / np.arange(1, 11) ** 0.4, 1 / np.arange(1, 11) ** 0.5, r)
    late = modes(s, f[4:] * 1.006, 1.9, 0.45 * np.ones(6), r) * curve([(0, 0), (0.4, 1, 1), (s, 0.1)], s)
    return room(mix(s, (body + 0.7 * late, 1.1), (boom(r, 1.6, 150, 36, 0.24, 4.3, 3400), 1), (avalanche(r, 2.4, curve([(0, 130), (2.4, 4)], 2.4)), 0.4, 0.05), (choir(r, 2.6, ["E2", "B2", "G3"], "oo", 0.1, 1.4), 0.4)), 2.8, 0.32, 0.5, 0.018, 10)


# ═════════════ An imp and a gargoyle ═════════════


@sound("imp.cry", 0.95, -18.5, 3, most=2, gap=0.2)
def _(r, i):
    """A dry little laugh out of a throat that is too big for it."""
    s = 0.95
    ha = [(throat(r, curve([(0, (300 - 22 * k) * (1 + 0.07 * i)), (0.03, (360 - 22 * k) * (1 + 0.07 * i)), (0.13, 210)], 0.13, log=True), 0.13, "ea", 0.85, 0.8, 0.5, 0.0) * curve([(0, 0), (0.012, 1), (0.13, 0, 1)], 0.13), 1 - 0.1 * k, 0.03 + 0.135 * k) for k in range(5 + i % 2)]
    return room(mix(s, *ha), 0.8, 0.24, 0.5)


@sound("imp.roar", 1.5, -14.5, 1, most=1, weight=4)
def _(r, i):
    s = 1.5
    a = curve([(0, 0), (0.05, 1), (0.8, 0.8), (s, 0, 1)], s)
    f = curve([(0, 260), (0.12, 520, 1), (0.8, 430), (s, 230, 1)], s, log=True)
    return room(mix(s, (throat(r, f, s, "eaeo", 0.9, 0.85, 0.5, 0.0) * a, 0.8), (throat(r, f * 0.25, s, "oao", 1.9, 1.0, 0.4, 0.0) * a, 0.9), (crackle(r, s, 60) * a, 0.4)), 1.2, 0.26, 0.45)


@sound("imp.growl", 0.8, -21, 2, most=1, gap=0.5)
def _(r, i):
    s = 0.8
    return mix(s, (throat(r, curve([(0, 128 + 12 * i), (0.3, 150 + 12 * i), (s, 116)], s), s, "eoe", 1.05, 1.0, 0.5, 0.0) * arc(s, 0.1, 0.65, 0.8), 1))


@sound("imp.dart", 0.5, -18, 3, most=4)
def _(r, i):
    s = 0.5
    return room(mix(s, (whoosh(r, 0.26, 600, 3100, 900, 0.5, 1.2, 0.3, 0.5), 1), (flap(r, 0.09, 700), 0.5), (flap(r, 0.09, 760), 0.5, 0.07), (snap(r, 0.05, 1700 + 200 * i, 0.7), 0.6, 0.2), (thump(0.18, 230, 82, 0.015, 0.03, 3), 0.8, 0.2)), 0.4, 0.16, 0.5)


@sound("imp.spit", 0.7, -17, 2, most=3, weight=2)
def _(r, i):
    s = 0.7
    a = curve([(0, 0), (0.1, 0), (0.14, 1), (s, 0, 2)], s)
    return room(mix(s, (slap(r, 0.08, 1300 + 200 * i, 0.01), 0.7), (roar(r, s, 460, 1.6, a), 1), (crackle(r, s, 110) * a, 0.6), (thump(0.2, 220, 76, 0.02, 0.04, 3), 0.7, 0.1)), 0.5, 0.18, 0.5)


@sound("gargoyle.cry", 1.4, -17, 2, most=1, weight=3)
def _(r, i):
    s = 1.4
    a = arc(s, 0.2, 0.62)
    grind = band(saw(curve([(0, 23), (0.6, 34 + 3 * i), (s, 20)], s) * (1 + 0.3 * drift(r, s, 12))), 720, 1.6) * a
    return room(mix(s, (throat(r, curve([(0, 70), (0.5, 88 + 6 * i), (s, 62)], s), s, "oeo", 1.7, 1.0, 0.4, 0.0) * a, 0.9), (grind, 0.6), (gravel(r, s, 24, 0.1, 0.3), 0.4)), 1.0, 0.25, 0.35)


@sound("gargoyle.roar", 2.4, -12.5, 1, most=1, weight=6)
def _(r, i):
    s = 2.4
    a = curve([(0, 0), (0.12, 1), (1.4, 0.9), (s, 0, 1)], s)
    grind = band(saw(curve([(0, 24), (0.4, 52), (s, 22)], s) * (1 + 0.3 * drift(r, s, 14))), 860, 1.4) * a
    return room(mix(s, (fiend(r, s, [(0, 54), (0.3, 90, 1), (1.3, 78), (s, 46, 1)], a, 1.8, "oaeo", 1.0, 0.4, 1.335), 1), (grind, 0.7), (stone(r, 0.9, 2.4), 0.8), (gravel(r, s, curve([(0, 90), (s, 12)], s), 0.1, 0.5), 0.6), (boom(r, 1.2, 150, 38, 0.18, 4, 2600), 0.6)), 1.6, 0.27, 0.4, 0.016, 7)


@sound("gargoyle.growl", 1.1, -21, 2, most=1, gap=0.6)
def _(r, i):
    s = 1.1
    a = arc(s, 0.15, 0.7, 0.8)
    return mix(s, (throat(r, np.full(count(s), 72.0 + 7 * i), s, "oeo", 1.6, 1.0, 0.4, 0.0) * a, 0.8), (band(saw(np.full(count(s), 27.0 + 3 * i)), 640, 1.8) * a, 0.5))


@sound("gargoyle.wake", 2.2, -13.5, 1, most=1, weight=5)
def _(r, i):
    """It sat on that roof for three hundred years."""
    s = 2.2
    cracks = [(snap(r, 0.2, 700 + 90 * k, 1.4), 0.4 + 0.08 * k, 0.05 + 1.05 * (1 - (1 - k / 7) ** 1.5)) for k in range(7)]
    return room(mix(s, *cracks, (gravel(r, s, curve([(0, 12), (1.1, 90), (s, 10)], s), 0.1, 0.6), 0.7), (stone(r, 1.0, 2.8), 1.1, 1.12), (boom(r, 1.0, 150, 40, 0.16, 4, 2600), 0.8, 1.12), (dust(r, 0.9, 2600, 300, 0.2), 0.5, 1.14), (throat(r, curve([(0, 58), (0.5, 82), (0.9, 60)], 0.9), 0.9, "oeo", 1.7, 1.0, 0.4, 0.0) * arc(0.9, 0.1), 0.8, 1.25)), 1.2, 0.25, 0.4, 0.014, 6)


# ═════════════ For every devil ═════════════


@sound("devil.doom", 2.8, -10.5, 2, most=1, weight=8)
def _(r, i):
    """Horns as long as ships and one drum. For the moment before."""
    s = 2.8
    a = curve([(0, 0), (0.05, 1), (0.9, 0.8), (s, 0, 1.2)], s)
    x = np.zeros(count(s))
    for f in (36.7, 55.0, 73.4, 110.0) if i == 0 else (34.6, 51.9, 69.3, 98.0):
        for k in range(3):
            x += saw(np.full(count(s), f * (1 + (k - 1) * 0.004)), start=0.31 * k) * (55 / f) ** 0.35
    horn = bite(low(x * 0.25, curve([(0, 300), (0.09, 2100), (0.8, 900), (s, 240)], s, log=True), 0.9), 2.0) * a
    return room(mix(s, (horn, 1), (boom(r, s, 150, 31, 0.32, 4.6, 3000), 1), (choir(r, 2.4, ["D2", "A2", "D3"] if i == 0 else ["Db2", "Ab2", "E3"], "oo", 0.06, 1.5), 0.45), (deep(r, s, a), 1)), 2.6, 0.32, 0.4, 0.02, 12)


@sound("devil.choir", 4.0, -13.5, 1, most=1, weight=6)
def _(r, i):
    """Dark men's voices rise and stay."""
    s = 4.0
    a = curve([(0, 0), (1.3, 1, 0.8), (2.9, 0.95), (s, 0, 1)], s)
    x = np.zeros(count(s))
    for name, gain in (("D2", 1), ("A2", 0.9), ("D3", 0.9), ("F3", 0.8), ("A3", 0.6), ("Bb3", 0.35)):
        f = note(name)
        for k in range(3):
            x += gain * throat(r, np.full(count(s), f * (1 + (k - 1) * 0.006)), s, "uooa", 1.35 * r.uniform(0.93, 1.07), 0.0, 0.08, 0.007)
    return room(mix(s, (x * a, 0.24), (deep(r, s, a), 0.6)), 3.6, 0.42, 0.4, 0.03, 13)


@sound("devil.plate", 0.7, -14.5, 5, most=5, weight=3)
def _(r, i):
    """One plate of black armour locks on."""
    s = 0.7
    f = (262, 294, 233, 311, 277)[i]
    return room(mix(s, (clank(r, f, 0.6, 0.24, 1.2), 1, 0.05), (clank(r, f * 2.31, 0.35, 0.1, 1.1), 0.45, 0.062), (thump(0.3, 200, 54, 0.025, 0.06, 4), 1.1, 0.05), (stone(r, 0.3, 1), 0.4, 0.052), (whoosh(r, 0.09, 500, 1800, 900, 0.8, 1.1, 0.2, 0.6), 0.6), (tick(r, 2900), 0.6, 0.16), (clank(r, 1480 + 60 * i, 0.1, 0.03, 1), 0.3, 0.16)), 0.8, 0.23, 0.5)


@sound("devil.wings", 1.6, -13.5, 2, most=2, weight=4)
def _(r, i):
    """Wings of old leather open like sails."""
    s = 1.6
    crack_ = curve([(0, 0), (0.012, 1), (0.09, 0.1), (s, 0)], s)
    a = curve([(0, 0), (0.14, 0.5), (0.3, 1), (0.6, 0.35), (0.85, 0.7), (s, 0)], s)
    creak = band(saw(curve([(0, 40), (0.3, 88), (s, 50)], s) * (1 + 0.3 * drift(r, s, 15))), 900, 2.4) * curve([(0, 0), (0.06, 1), (0.32, 0)] + [(s, 0)], s)
    return room(mix(s, (creak, 0.45), (band(white(r, s), 520 - 40 * i, 0.7) * a, 1.3), (fit(np.concatenate([np.zeros(count(0.28)), (band(white(r, s), 1500, 0.7) * crack_)]), s), 1.4), (thump(0.5, 150, 42, 0.04, 0.11, 3.6), 1.1, 0.28), (whoosh(r, 0.8, 110, 640, 200, 0.4, 0.8, 0.1, 1), 1, 0.25), (deep(r, s, a), 1.6)), 1.0, 0.23, 0.4)


@sound("devil.wingbeat", 0.7, -18, 3, most=2, weight=2)
def _(r, i):
    s = 0.7
    a = curve([(0, 0), (0.12, 1), (0.36, 0.2), (s, 0)], s)
    return room(mix(s, (whoosh(r, 0.6, 100, 520 + 40 * i, 150, 0.3, 0.8, 0.1, 1), 1.2), (band(white(r, s), 760, 0.7) * a**2, 0.7), (thump(0.24, 130, 50, 0.03, 0.05, 2.4), 0.6, 0.08), (deep(r, s, a), 1.4)), 0.6, 0.18, 0.35)


@sound("devil.step", 0.6, -18.5, 4, most=3, gap=0.05)
def _(r, i):
    """A hoof under a lot of iron."""
    s = 0.6
    return room(mix(s, (thump(0.36, 150 - 8 * i, 42, 0.03, 0.08, 3.6), 1.1), (stone(r, 0.4, 1.5), 1.1), (clank(r, 520 + 40 * i, 0.2, 0.05, 0.8), 0.35, 0.02), (slap(r, 0.06, 1500, 0.006), 0.7), (gravel(r, 0.4, 40, 0.06, 0.2), 0.5, 0.04)), 0.6, 0.18, 0.45)


# ═════════════ The bond between you and your devil ═════════════


@sound("bond.marks", 1.8, -15, 1, most=1, weight=5)
def _(r, i):
    """The first marks burn themselves into your skin. Your heart answers."""
    s = 1.8
    a = curve([(0, 0), (0.1, 1), (0.8, 0.6), (s, 0)], s)
    beat = [(thump(0.3, 92, 44, 0.03, 0.08, 2), 1.3, at) for at in (0.0, 0.2, 0.9, 1.1)]
    ink_ = stroke(r, 0.9, 700, 2600, 0.4)
    return room(mix(s, *beat, (sizzle(r, s, 170) * a, 0.6), (ink_, 0.6, 0.12), (choir(r, 1.7, ["D3", "A3"], "uo", 0.5, 1.3), 0.4), (roar(r, s, 260, 1.2, a), 0.35)), 1.6, 0.3, 0.45)


@sound("bond.wings", 2.2, -12.5, 1, most=1, weight=6)
def _(r, i):
    """Wings of ink break out."""
    s = 2.2
    return room(mix(s, (rising(r, 0.5, 80, 260, 0.6), 0.5), (tear(r, 0.5, 0.7), 0.8, 0.36), (whoosh(r, 0.9, 120, 900, 240, 0.35, 0.8, 0.15, 1), 1.2, 0.42), (boom(r, 1.4, 155, 37, 0.2, 4.2, 2800), 0.9, 0.48), (whoosh(r, 0.7, 100, 560, 160, 0.35, 0.8, 0.1, 1), 0.9, 1.1), (choir(r, 1.7, ["D3", "A3", "F4"], "oa", 0.1, 1.2), 0.5, 0.48), (feather(r, 1.4, curve([(0, 0), (0.1, 1), (1.4, 0)], 1.4), 1.2), 0.6, 0.5)), 1.9, 0.3, 0.45, 0.016, 8)


@sound("bond.armour", 2.4, -12, 1, most=1, weight=6)
def _(r, i):
    """Black plates close over you, one after another, the last one over the heart."""
    s = 2.4
    plates = [(clank(r, 250 * 2 ** ((0, 3, 5, 7, 10, 12)[k] / 12), 0.6, 0.24, 1.1), 0.5 + 0.06 * k, 0.08 + 0.17 * k) for k in range(6)]
    blows = [(thump(0.24, 200, 58, 0.02, 0.05, 4), 0.55 + 0.05 * k, 0.08 + 0.17 * k) for k in range(6)]
    return room(mix(s, *plates, *blows, (boom(r, 1.3, 160, 36, 0.2, 4.4, 3400), 1.1, 1.2), (clank(r, 147, 1.1, 0.7, 1), 0.7, 1.2), (choir(r, 1.2, ["D3", "A3", "D4"], "aa", 0.05, 1.2), 0.6, 1.2)), 1.8, 0.29, 0.5, 0.016, 8)


@sound("bond.full", 5.0, -11.5, 1, most=1, weight=10)
def _(r, i):
    """You and the devil become one: a long breath in, silence, then everything."""
    s, hit = 5.0, 1.75
    a = curve([(0, 0), (hit, 0), (hit + 0.04, 1), (3.4, 0.8), (s, 0, 1)], s)
    beat = [(thump(0.3, 92, 44, 0.03, 0.08, 2), 0.8 + 0.1 * k, at) for k, at in enumerate((0.1, 0.55, 0.92, 1.2, 1.4))]
    voice = fiend(r, 2.6, [(0, 50), (0.3, 86, 1), (1.4, 74), (2.6, 40, 1)], arc(2.6, 0.1, 0.6), 2.2, "oaeo", 0.95, 0.4, 1.498)
    return room(mix(s, *beat, (rising(r, 1.6, 46, 330, 0.7), 0.7), (choir(r, 1.6, ["D3", "A3"], "uo", 1.3, 1.3), 0.4), (boom(r, 3, 175, 31, 0.36, 5, 5200), 1.3, hit), (choir(r, 3.2, ["D3", "F3", "A3", "D4", "F4"], "aao", 0.05, 1.1), 0.75, hit), (voice, 0.8, hit + 0.05), (roar(r, s, 280, 1.6, a), 0.7), (tear(r, 0.8, 0.7), 0.6, hit), *[(clank(r, 220 * 2 ** (k * 5 / 12), 0.9, 0.5, 1), 0.3, hit + 0.1 * k) for k in range(5)], (deep(r, s, a), 1.6)), 2.8, 0.31, 0.45, 0.018, 13)
