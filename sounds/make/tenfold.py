"""The ten devils of 25 December, each with its own material. One word for every great moment of its attacks.
Deadweight sinks, Halfpast ticks, Strikethrough cuts, Quillflock caws, Bottomwell drowns, Rimejaw crunches,
Snuffwick goes out, Blockquote clicks into place, Proofglare stares, Lastword speaks."""
import numpy as np

from devils import deep, feather, fiend, shing, singer
from dsp import *
from effects import horns, sound
from fires import endless, tear
from ice import chirp, cloth, ice
from loop import choir, crash, drum
from monsters import cracked, ghosts, grinding, shriek, voices
from noble import GLOW, KID, kid
from parts import *

TAU = 2 * np.pi


def gone(sec, half=0.5, start=0.004):
    """There at once, then it fades."""
    return curve([(0, 0), (start, 1), (sec * half, 0.55, 1), (sec, 0, 1)], sec)


def many(r, times, make, gain=1.0):
    """make(k) at every one of the times."""
    return [(make(k), gain * r.uniform(0.75, 1), t) for k, t in enumerate(times)]


# ═════════════ Deadweight: gravity ═════════════


def sink(r, sec, top, bottom, a, bend=1.0):
    """A tone that falls and falls, with the weight of a building behind it."""
    f = curve([(0, top), (sec, bottom, bend)], sec, log=True) * (1 + 0.01 * drift(r, sec, 7))
    return (sine(f) * 0.9 + low(saw(f * 2), f * 7, 0.9) * 0.5 + low(saw(f * 3.01), f * 9, 0.9) * 0.28) * a


def suck(r, sec, first, last):
    """Everything flies towards one point, and there it stops."""
    a = curve([(0, 0), (sec * 0.97, 1, -2.4), (sec, 0)], sec)
    f = curve([(0, first), (sec, last, -1.4)], sec, log=True)
    return (band(white(r, sec), f, 1.4) * 1.5 + low(tinted(r, sec, 3), f * 0.6) * 1.2) * a


kid("deadweight", lambda r, i: gravel(r, KID, 24, 0.1, 0.45) * GLOW + 0.5 * sink(r, KID, 130, 48, GLOW), 110, size=1.6, rough=0.9, fifth=1.414, vowels="oau")
voices("deadweight",
       (1.5, lambda r, i, s, a: mix(s, (fiend(r, s, [(0, 74 + 5 * i), (0.4, 62), (s, 36)], a, 2.3, "aou", 1, 0.3, 1.414), 1), (sink(r, s, 150, 30, a), 0.5), (gravel(r, s, 40, 0.1, 0.6) * a, 0.35))),
       (3.4, lambda r, i, s, a: mix(s, (fiend(r, s, [(0, 58), (0.25, 98, 1), (1.4, 66), (s, 27, 1)], a, 2.6, "oaou", 1, 0.35, 1.414), 1.2), (sink(r, s, 210, 22, a), 0.7), (boom(r, 1.8, 170, 25, 0.3, 4.6, 2600), 0.8),
                                    (gravel(r, s, 90, 0.1, 1.2) * a, 0.6), (choir(r, 3.1, ["D2", "Ab2", "D3"], "ou", 0.4, 1.4), 0.45, 0.1))),
       (1.2, lambda r, i, s, a: mix(s, (fiend(r, s, [(0, 52 + 4 * i), (s, 37)], a, 2.4, "ou", 1, 0.4, 1.414), 1), (stone(r, 0.5, 2.4, 0.4), 0.3, 0.3))))


@sound("deadweight.rubble", 1.8, -22, 2, most=1)
def _(r, i):
    s = 1.8
    a = swell_(s, 0.4)
    return room(mix(s, (gravel(r, s, 16, 0.3, 1.4) * a, 1), (sink(r, s, 66, 58, a), 0.4), *many(r, np.sort(r.uniform(0.1, 1.4, 4)), lambda k: stone(r, 0.3, r.uniform(0.8, 2), 0.6), 0.5)), 0.9, 0.24, 0.3)


@sound("deadweight.pebble", 1.1, -14.5, 2, most=2, weight=3)
def _(r, i):
    """A stone as small as a thumb hits the floor like a falling house."""
    s = 1.1
    return room(mix(s, (stone(r, 0.12, 0.22, 1.2), 0.6), (thump(1.0, 150, 27 + 2 * i, 0.06, 0.2, 4.4), 1.3, 0.012), (slap(r, 0.3, 700, 0.03, 0.6), 1.2, 0.012), (snap(r, 0.4, 900, 1.6), 0.6, 0.03), (gravel(r, 0.9, 75, 0.06, 0.35) * gone(0.9), 0.6, 0.08)), 1.0, 0.24, 0.3)


@sound("deadweight.claw", 1.3, -13, 2, most=2, weight=4)
def _(r, i):
    """Five fingers go through stone as if it were bread."""
    s = 1.3
    rake = [(band(white(r, 0.42), 620 * 1.17**k, 2.4) * gone(0.42), 0.8, 0.012 * k) for k in range(5)]
    return room(mix(s, *rake, (tear(r, 0.6, 0.6), 0.7), (boom(r, 1.2, 150, 27, 0.15, 4.4, 2600), 1.0), (stone(r, 0.6, 3.2, 1), 0.9), (sink(r, 0.9, 190 - 20 * i, 30, gone(0.9)), 0.6), (gravel(r, 1.1, 85, 0.08, 0.7) * gone(1.1), 0.55, 0.06)), 0.9, 0.22, 0.35)


@sound("deadweight.pull", 2.08, -15, 1, most=1, weight=5)
def _(r, i):
    """The air, the dust and the floor lean towards its hand. Then nothing moves."""
    s = 2.08
    a = curve([(0, 0), (0.05, 0.12), (2.02, 1, -1.8), (s, 0)], s)
    return mix(s, (suck(r, s, 160, 1500), 1), (sink(r, s, 27, 66, a, -1), 1.1), (gravel(r, s, curve([(0, 8), (s, 150, -1)], s), 0.08, 0.5) * a, 0.7), (choir(r, s, ["D3", "Ab3"], "u", 1.2, 1.2) * a, 0.6))


@sound("deadweight.crush", 2.2, -10.5, 2, most=2, weight=8)
def _(r, i):
    """All that hung in the air comes down at once, and is flat."""
    s = 2.2
    rocks = many(r, np.sort(r.uniform(0.0, 0.2, 5)), lambda k: stone(r, 0.7, r.uniform(2, 4.5), 1), 0.8)
    return room(mix(s, (boom(r, s, 210, 22, 0.3, 5, 3600), 1.2), (sink(r, 1.5, 260, 20, gone(1.5)), 0.9), *rocks, (slap(r, 0.4, 420, 0.05, 0.5), 1.2), (snap(r, 0.6, 700, 2.2), 0.7, 0.02), (gravel(r, 1.8, 120, 0.06, 0.8) * gone(1.8), 0.6, 0.12)), 1.6, 0.27, 0.3)


@sound("deadweight.hole", 4.7, -13.4, 1, most=1, weight=7)
def _(r, i):
    """A hole in the world, as large as a room. It turns, it hums, and it is hungry, until a hand closes around it at 4.32."""
    s = 4.7
    a = curve([(0, 0), (0.4, 0.42), (4.26, 1, -1), (4.33, 0), (s, 0)], s)
    turn = 0.6 + 0.4 * np.sin(TAU * np.cumsum(curve([(0, 0.8), (s, 5.5, -1)], s)) / SR)
    hum = sine(np.full(count(s), 36.7)) + sine(np.full(count(s), 38.2)) + 0.6 * low(saw(np.full(count(s), 73.4)), 330) + 0.5 * low(saw(np.full(count(s), 103.8)), 420)
    return room(mix(s, (hum * a, 0.8), (gale(r, s, 260, 0.9, 1.9, 1.6) * a * turn, 1.4), (choir(r, s, ["D2", "Ab2", "D3", "Eb3"], "ou", 2.2, 1.4) * a, 0.8), (gravel(r, s, curve([(0, 4), (s, 120, -1)], s), 0.1, 0.9) * a, 0.6), (band(white(r, s), curve([(0, 300), (s, 2400, -1)], s, log=True), 2.2) * a * turn, 0.5)), 2.0, 0.3, 0.3)


@sound("deadweight.orb", 3.4, -17, 1, most=1, weight=4)
def _(r, i):
    """A black spark lights up between two fingers and begins to weigh more than the street."""
    s = 3.4
    a = curve([(0, 0), (0.03, 0.5), (0.4, 0.3), (3.3, 1, -1), (s, 0.2)], s)
    beat = 0.65 + 0.35 * np.sin(TAU * np.cumsum(curve([(0, 1.4), (s, 7, -1)], s)) / SR)
    hum = low(saw(curve([(0, 55), (s, 36.7)], s, log=True)), 420) + 0.7 * sine(curve([(0, 110), (s, 73.4)], s, log=True)) + 0.4 * sine(curve([(0, 155.6), (s, 103.8)], s, log=True))
    return room(mix(s, (hum * a * beat, 1), (chirp(r, 0.5, 2600, 90, 0.09), 0.5), (band(white(r, s), curve([(0, 420), (s, 1500, -1)], s, log=True), 3) * a * beat, 0.5), (choir(r, s, ["D3", "Ab3"], "u", 2.6, 1.3) * a, 0.6)), 1.8, 0.3, 0.3)


@sound("deadweight.laugh", 2.0, -15.5, 1, most=1, weight=5)
def _(r, i):
    """It laughs, and even that falls down."""
    s = 2.0
    out = []
    for k, t in enumerate((0.0, 0.24, 0.48, 0.74, 1.04)):
        d, p = 0.26 + 0.05 * k, 104 * 0.86**k
        out.append((fiend(r, d, [(0, p * 1.18), (d, p * 0.78)], curve([(0, 0), (0.02, 1), (d, 0, 1)], d), 2.0, "ao", 0.95, 0.5, 1.414), 1, t))
    return room(mix(s, *out, (sink(r, s, 90, 28, swell_(s, 0.3)), 0.35), (gravel(r, s, 22, 0.1, 0.5) * swell_(s, 0.5), 0.3)), 1.8, 0.3, 0.35)


@sound("deadweight.tear", 4.3, -13, 1, most=1, weight=6)
def _(r, i):
    """The floor comes off in plates and flies up."""
    s = 4.3
    a = curve([(0, 0), (0.02, 0.8), (3.7, 1), (s, 0, 1)], s)
    slabs = many(r, np.sort(3.9 * r.uniform(0, 1, 22) ** 0.85), lambda k: mix(0.6, (stone(r, 0.6, r.uniform(1.5, 4), 1), 1), (snap(r, 0.4, r.uniform(500, 1100), 1.8), 0.8)), 0.8)
    return room(mix(s, *slabs, (grinding(r, s, a, 70), 0.7), (tear(r, 1.4, 0.45), 0.6), (tear(r, 1.6, 0.5), 0.6, 1.9), (gravel(r, s, 110, 0.1, 0.9) * a, 0.6), (sink(r, s, 34, 74, a, -1), 0.7), (deep(r, s, a, 130), 1.2)), 1.4, 0.25, 0.3)


@sound("deadweight.shut", 0.9, -12.6, 1, most=1, weight=6)
def _(r, i):
    """The hand closes around it."""
    s = 0.9
    return mix(s, (thump(s, 130, 24, 0.05, 0.12, 4.6), 1.3), (slap(r, 0.2, 520, 0.02, 0.7), 1.3), (stone(r, 0.4, 4, 0.6), 0.7), (gravel(r, 0.5, 60, 0.05, 0.3) * gone(0.5), 0.4, 0.04)) * curve([(0, 1), (0.45, 1), (s, 0, 1)], s)


@sound("deadweight.burst", 3.8, -10, 1, most=1, weight=10)
def _(r, i):
    """Everything it has swallowed comes back out, and a third of a second later the street it stood on follows."""
    s = 3.8
    rocks = many(r, np.sort(0.02 + 1.6 * r.uniform(0, 1, 16) ** 2), lambda k: stone(r, 0.5, r.uniform(0.8, 4), 1), 0.7)
    return room(mix(s, (boom(r, s, 230, 24, 0.4, 5, 6200), 1.3), (boom(r, 2.6, 180, 21, 0.3, 5, 3000), 1.0, 0.35), (slap(r, 0.4, 380, 0.05, 0.5), 1.0, 0.35), (thunder(r, 3.4, 0.9), 0.8), *rocks, (whoosh(r, 1.2, 300, 3200, 260, 0.08, 0.8, 0.3, 1), 0.9), (horns(r, 2.8, ["D2", "A2", "D3"], 0.03, 1.1), 0.7), (choir(r, 3.4, ["D3", "Ab3", "D4"], "ao", 0.05, 1.2), 0.5), (gravel(r, 3.2, 120, 0.06, 0.6) * gone(3.2), 0.6, 0.1)), 2.4, 0.3, 0.35)


# ═════════════ Halfpast: time ═════════════


def tock(r, freq, size=1.0):
    """One beat of a clockwork as tall as a man."""
    return mix(0.2, (wood(r, freq, 0.12, 0.02 * size, 0.8), 1), (clank(r, freq * 2.3, 0.2, 0.05 * size, 0.5), 0.5), (tick(r, 3600, 0.0009), 0.6))


def clockwork(r, sec, rate, first=640, second=480, size=1.0, sag=None):
    """Tick, tock, at a speed that may change. sag: how deep the beats sound, as a curve."""
    beat = np.cumsum(np.full(count(sec), float(rate)) if np.isscalar(rate) else rate) / SR
    out = np.zeros(count(sec))
    for n in range(int(beat[-1]) + 1):
        k = int(np.searchsorted(beat, n))
        if k >= len(out):
            break
        g = tock(r, (first if n % 2 == 0 else second) * (1 if sag is None else sag[k]), size)
        m = min(len(g), len(out) - k)
        out[k : k + m] += g[:m]
    return out


def ha(r, sec, beats, pitch, size=1.6, vowel="a", fifth=1.498):
    """A laugh that keeps perfect time."""
    out = []
    for k, t in enumerate(beats):
        d = 0.2
        out.append((fiend(r, d, [(0, pitch * 1.12), (d, pitch * 0.86)], curve([(0, 0), (0.02, 1), (d, 0, 1)], d), size, "h" and vowel + "o", 0.6, 0.6, fifth), 1 - 0.09 * k, t))
    return mix(sec, *out)


kid("halfpast", lambda r, i: clockwork(r, KID, 5, 980, 760, 0.6) * 0.8, 165, vowels="eao", rough=0.5, fifth=1.498)
voices("halfpast",
       (1.4, lambda r, i, s, a: mix(s, (ha(r, s, (0.02, 0.27, 0.52, 0.77), 116 + 8 * i), 1), (clockwork(r, s, 4, 700, 520), 0.4))),
       (3.1, lambda r, i, s, a: mix(s, (fiend(r, s, [(0, 58), (0.3, 104, 1), (1.7, 98), (s, 49, 1)], a, 2.0, "oaeo", 0.9, 0.3, 1.498) * np.where((clock(s) > 1.1) & (clock(s) < 1.75) & (np.floor(clock(s) * 16) % 2 == 1), 0.08, 1), 1.2),
                                    (bell(r, 98, s, 3.0, 0.9), 0.7), (clockwork(r, s, curve([(0, 22), (1.6, 5), (s, 3)], s), 560, 420, 1.4), 0.6), (choir(r, 2.9, ["D3", "A3", "E4"], "oa", 0.3, 1.1), 0.4, 0.1))),
       (1.1, lambda r, i, s, a: mix(s, (fiend(r, s, [(0, 70 + 6 * i), (0.5, 82), (s, 62)], a, 1.8, "eua", 0.8, 0.4, 1.498), 1), (clockwork(r, s, 8, 620, 460), 0.3))))


@sound("halfpast.tick", 0.2, -21, 3, most=2)
def _(r, i):
    return room(tock(r, 760 + 30 * i, 1.3), 0.4, 0.2, 0.5)


@sound("halfpast.tock", 0.24, -20.5, 3, most=2)
def _(r, i):
    return room(mix(0.24, (tock(r, 520 + 20 * i, 1.8), 1), (thump(0.2, 150, 70, 0.02, 0.03), 0.4)), 0.4, 0.2, 0.4)


@sound("halfpast.stop", 1.3, -15.5, 1, most=1, weight=4)
def _(r, i):
    """The clockwork runs down like a record under a finger, and one last beat stays in the air."""
    s = 1.3
    run = curve([(0, 26), (0.75, 1.6, 1.2), (0.8, 0), (s, 0)], s)
    sag = curve([(0, 1.25), (0.8, 0.45, 1), (s, 0.4)], s, log=True)
    hum = low(saw(curve([(0, 196), (0.85, 31, 1.6), (s, 28)], s, log=True)), 900) * curve([(0, 0.9), (0.8, 0.7), (0.95, 0)], s)
    return room(mix(s, (clockwork(r, s, run, 760, 560, 1.4, sag), 1), (hum, 0.5), (bell(r, 73.4, 0.6, 1.4, 0.3), 0.6, 0.7)), 1.2, 0.26, 0.4)


@sound("halfpast.hand", 1.0, -13.5, 2, most=2, weight=4)
def _(r, i):
    """A clock hand as long as a lance sweeps round once."""
    s = 1.0
    return room(mix(s, (slice_(r, 0.4, 900, 6200, 0.5), 1.1), (shing(r, 587 + 74 * i, 0.9, 0.6), 0.9), (clank(r, 330, 0.7, 0.3, 1), 0.5), (thump(0.4, 260, 58, 0.03, 0.07, 3.6), 0.9), (tock(r, 520, 2), 0.8, 0.02)), 1.1, 0.24, 0.5)


@sound("halfpast.freeze", 2.1, -12.4, 1, most=1, weight=7)
def _(r, i):
    """Six arms stretch out and the second does not end: the same moment again and again, slower, then still."""
    s = 2.1
    beat = np.cumsum(curve([(0, 24), (1.5, 5, 1), (s, 3)], s)) / SR
    gate = np.clip(1.4 - 2.2 * (beat % 1), 0, 1) ** 0.7
    held = choir(r, s, ["D3", "A3", "D4", "E4", "A4"], "a", 0.01, 1.0) * gate
    return room(mix(s, (bell(r, 146.8, s, 2.4, 1.0), 0.9), (held * curve([(0, 1), (1.6, 0.6), (s, 0)], s), 1.0), (boom(r, 1.0, 190, 34, 0.14, 4, 4200), 0.9), (glass(r, 587, 1.6, 1.4, 0.8), 0.35), (clockwork(r, s, curve([(0, 24), (1.5, 5, 1), (s, 3)], s), 900, 680, 1), 0.6)), 1.8, 0.3, 0.55)


@sound("halfpast.dial", 2.8, -14, 1, most=1, weight=5)
def _(r, i):
    """A dial as large as the square turns under everybody's feet, notch after notch."""
    s = 2.8
    a = curve([(0, 0), (0.08, 1), (2.3, 1), (s, 0)], s)
    notch = [(mix(0.5, (clank(r, 196 * (1 + 0.012 * k), 0.5, 0.2, 1), 0.8), (thump(0.3, 170, 48, 0.03, 0.06, 3.6), 1), (tock(r, 420, 2.4), 0.9)), 0.8, 0.02 + 0.225 * k) for k in range(12)]
    return room(mix(s, *notch, (grinding(r, s, a, 58), 0.45), (bell(r, 65.4, s, 3, 0.2), 0.6)), 1.4, 0.26, 0.4)


@sound("halfpast.stick", 0.85, -13.5, 3, most=4, gap=0.04, weight=3)
def _(r, i):
    """A clock hand falls from the sky and stands in the floor."""
    s = 0.85
    return room(mix(s, (whistle(r, 0.09, 2400, 1700, 900, 0.4, 0.6), 0.4), (thump(0.5, 230, 44, 0.03, 0.08, 4), 1.1, 0.05), (clank(r, 262 + 34 * i, 0.75, 0.42, 1), 0.7, 0.05), (stone(r, 0.3, 1.8, 1), 0.8, 0.05), (gravel(r, 0.5, 60, 0.05, 0.25) * gone(0.5), 0.4, 0.09)), 0.9, 0.22, 0.45)


@sound("halfpast.strike", 3.6, -10.8, 1, most=1, weight=9)
def _(r, i):
    """The hour strikes, once, for everybody at the same time."""
    s = 3.6
    return room(mix(s, (bell(r, 65.4, s, 4.2, 1.2), 1.1), (bell(r, 98, s, 3.4, 0.8), 0.7), (bell(r, 196, s, 2.2, 0.8), 0.35), (boom(r, 1.6, 190, 30, 0.24, 4.4, 3600), 1.0), (choir(r, 3.3, ["D3", "A3", "D4"], "oa", 0.04, 1.2), 0.45), (drum(1.2, 44, 0.2), 0.8)), 2.8, 0.34, 0.4)


@sound("halfpast.break", 2.6, -11, 1, most=1, weight=8)
def _(r, i):
    """The dial breaks: glass first, then every wheel and spring it had."""
    s = 2.6
    wheels = many(r, np.sort(0.03 + 1.9 * r.uniform(0, 1, 26) ** 1.6), lambda k: clank(r, r.uniform(420, 2100), 0.35, 0.12, 0.7), 0.42)
    springs = many(r, (0.12, 0.31, 0.62), lambda k: pluck(r, (92, 138, 78)[k], 0.8, 0.5, 0.9) * (1 + 0.5 * np.sin(TAU * 13 * clock(0.8))), 0.5)
    return room(mix(s, (shatter(r, 1.8, 1.3), 0.9), (boom(r, 1.6, 200, 33, 0.2, 4.4, 5200), 1.1), *wheels, *springs, (bell(r, 82.4, 1.6, 1.0, 1), 0.5)), 1.5, 0.26, 0.55)


# ═════════════ Strikethrough: the sword ═════════════


def stab(r, freq=420, size=1.0):
    """A blade goes into stone and stays there, still singing."""
    return mix(0.6, (thump(0.3, 240, 60 / size, 0.02, 0.05, 3.6), 1), (stone(r, 0.25, 1.1 * size, 1.1), 0.8), (shing(r, freq, 0.6, 0.3), 0.55), (tick(r, 3800, 0.001), 0.8))


kid("strikethrough", lambda r, i: shing(r, 1318 - 140 * i, KID, 0.6) * 0.35 + 0.9 * band(white(r, KID), 900, 1.1) * GLOW, 123, vowels="uou", rough=0.35, fifth=1.335)
voices("strikethrough",
       (1.3, lambda r, i, s, a: mix(s, (fiend(r, s, [(0, 78 + 6 * i), (0.3, 92), (s, 66)], a, 1.7, "ouo", 0.55, 0.8, 1.335), 1), (shing(r, 660, s, 0.8), 0.5, 0.05), (band(white(r, s), 1100, 1.2) * a, 0.5))),
       (2.9, lambda r, i, s, a: mix(s, (fiend(r, s, [(0, 62), (0.22, 116, 1), (1.6, 104), (s, 55, 1)], a, 1.9, "oaoa", 0.85, 0.45, 1.335), 1.2), *many(r, (0.0, 0.16, 0.34, 0.6), lambda k: shing(r, (523, 698, 784, 1047)[k], 1.2, 0.7), 0.45),
                                    (boom(r, 1.3, 180, 34, 0.18, 4.4, 4600), 0.8), (choir(r, 2.7, ["D3", "G3", "D4"], "o", 0.3, 1.1), 0.4, 0.1))),
       (1.1, lambda r, i, s, a: mix(s, (fiend(r, s, [(0, 64 + 5 * i), (s, 56)], a, 1.8, "uo", 0.7, 0.8, 1.335), 1), (shing(r, 1175, 0.8, 0.3), 0.15, 0.2))))


@sound("strikethrough.draw", 1.0, -16.5, 2, most=1, weight=3)
def _(r, i):
    """Steel leaves the sheath, slowly enough to be a warning."""
    s = 1.0
    f = curve([(0, 1300), (0.42, 3600, 1), (s, 3300)], s, log=True)
    scrape = band(white(r, s), f, 5) * curve([(0, 0), (0.06, 0.7), (0.4, 1), (0.5, 0.05), (s, 0)], s) * (0.75 + 0.25 * np.sin(TAU * 88 * clock(s)))
    return room(mix(s, (scrape, 1.3), (shing(r, 880 + 60 * i, 0.62, 0.6), 0.8, 0.38), (cloth(r, 0.4, gone(0.4)), 0.3)), 1.2, 0.26, 0.6)


@sound("strikethrough.cut", 0.45, -15, 4, most=5, gap=0.03)
def _(r, i):
    """So thin that the pain comes later."""
    s = 0.45
    k = (1, 1.19, 0.89, 1.33)[i]
    return room(mix(s, (slice_(r, 0.16, 2300 * k, 8600, 0.3), 1.2), (shing(r, 1175 * k, 0.4, 0.14), 0.6), (thump(0.14, 260, 110, 0.012, 0.02, 3), 0.5), (tick(r, 5200, 0.001), 1)), 0.6, 0.2, 0.7)


@sound("strikethrough.slash", 1.4, -12.6, 2, most=2, weight=5)
def _(r, i):
    """The great blade: first the air opens, then the floor."""
    s = 1.4
    return room(mix(s, (slice_(r, 0.5, 700, 6800, 0.5), 1.2), (shing(r, 392 + 49 * i, 1.3, 0.9), 0.9), (boom(r, 1.0, 210, 36, 0.13, 4.2, 4200), 0.9), (tear(r, 0.5, 1.1), 0.5, 0.03), (stone(r, 0.4, 2.2, 1), 0.6, 0.05)), 1.3, 0.25, 0.55)


@sound("strikethrough.strike", 2.1, -11.4, 1, most=1, weight=7)
def _(r, i):
    """A straight line is drawn through somebody, and he is no longer in the text."""
    s = 2.1
    f = curve([(0, 5200), (0.55, 900, 1)], 0.55, log=True)
    line = (band(white(r, 0.55), f, 3) * 1.8 + sine(f * 0.5) * 0.4) * curve([(0, 0), (0.005, 1), (0.45, 0.9), (0.55, 0)], 0.55)
    return room(mix(s, (line, 1.1), (boom(r, 1.6, 200, 30, 0.22, 4.6, 4600), 1.1), (shing(r, 294, 1.9, 1.3), 0.7), (shing(r, 880, 1.4, 0.6), 0.4, 0.02), (choir(r, 1.8, ["D3", "G3", "C4"], "a", 0.01, 1.1), 0.4), (tear(r, 0.8, 0.9), 0.4)), 1.7, 0.28, 0.5)


@sound("strikethrough.swords", 2.3, -13, 1, most=1, weight=5)
def _(r, i):
    """Swords rain into the floor and stand in a circle."""
    s = 2.3
    return room(mix(s, *many(r, np.cumsum(np.linspace(0.24, 0.1, 11)) - 0.23, lambda k: stab(r, (392, 440, 523, 587, 659, 784)[k % 6], 1.2), 0.8), (deep(r, s, swell_(s, 0.5), 140), 0.8)), 1.4, 0.27, 0.5)


@sound("strikethrough.cuts", 2.3, -12.8, 1, most=1, weight=5)
def _(r, i):
    """The whole picture is crossed out, faster and faster."""
    s = 2.3
    return room(mix(s, *many(r, 1.95 * np.linspace(0, 1, 19) ** 0.72, lambda k: mix(0.3, (slice_(r, 0.18, r.uniform(1500, 3000), r.uniform(6000, 9000), 0.35), 1), (shing(r, 660 * 2 ** (r.integers(0, 9) / 12), 0.3, 0.12), 0.5), (thump(0.12, 250, 95, 0.012, 0.02, 3), 0.5)), 0.9)), 1.0, 0.24, 0.6)


@sound("strikethrough.line", 3.4, -10, 1, most=1, weight=10)
def _(r, i):
    """The last line. The world is quiet for as long as steel needs, and then it falls apart in two halves."""
    s = 3.4
    ring = shing(r, 523, s, 2.4) + 0.7 * shing(r, 784, s, 1.9) + 0.4 * shing(r, 1175, 2.4, 1.2).sum() * 0
    return room(mix(s, (slice_(r, 0.32, 1200, 9000, 0.5), 1.3), (ring, 0.6), (boom(r, s, 230, 25, 0.36, 5, 6000), 1.3, 0.05), (thunder(r, 2.6, 0.6), 0.5, 0.06), (choir(r, 3.1, ["D3", "A3", "D4", "G4"], "a", 0.02, 1.1), 0.5, 0.05), (horns(r, 2.6, ["D2", "A2"], 0.02, 1), 0.5, 0.05), (stone(r, 0.8, 4, 1), 0.7, 0.4), (stone(r, 0.8, 3, 1), 0.6, 0.62)), 2.4, 0.3, 0.5)


# ═════════════ Quillflock: ravens ═════════════


def caw(r, sec, pitch, size=0.9):
    f = curve([(0, pitch * 0.85), (0.04, pitch * 1.08, 1), (sec * 0.6, pitch), (sec, pitch * 0.7)], sec, log=True) * (1 + 0.05 * drift(r, sec, 40))
    a = curve([(0, 0), (0.015, 1), (sec * 0.7, 0.8), (sec, 0, 1)], sec)
    rasp = 0.6 + 0.4 * np.sign(np.sin(TAU * np.cumsum(64 + 12 * drift(r, sec, 12)) / SR))
    return (throat(r, f, sec, "ae", size, 1.0, 0.9, 0.0) * rasp + 0.4 * band(white(r, sec), 1900 / size, 1.6) * rasp) * a


def rattle(r, sec, rate=27, freq=900):
    """What ravens say to each other when nobody should hear it."""
    return mix(sec, *[(wood(r, freq * (1 + 0.02 * (k % 3)), 0.05, 0.01, 0.7), 0.8, k / rate) for k in range(int(sec * rate) - 1)])


def flock(r, sec, a, rate=9, wings_=22):
    birds = scatter(r, sec, rate, lambda r, _: caw(r, r.uniform(0.18, 0.4), r.uniform(330, 620), r.uniform(0.75, 1.1)) * r.uniform(0.2, 1))
    beats = scatter(r, sec, wings_, lambda r, _: flap(r, r.uniform(0.09, 0.2), r.uniform(500, 1200)))
    return (birds * 0.7 + beats * 0.8 + feather(r, sec, np.ones(count(sec)), 0.8) * 0.4) * a


kid("quillflock", lambda r, i: rattle(r, KID, 24 + 4 * i, 1100) * GLOW + 0.5 * mix(KID, (caw(r, 0.25, 640, 0.7), 1, 0.7)), 220, vowels="aea", size=0.95, rough=0.8, fifth=1.189)
voices("quillflock",
       (1.2, lambda r, i, s, a: mix(s, (caw(r, 0.42, 430 + 40 * i, 1.0), 1), (caw(r, 0.55, 380 + 30 * i, 1.1), 0.9, 0.5), (fiend(r, s, [(0, 98), (s, 73)], a, 1.6, "ae", 1, 0.5, 1.189), 0.5), (feather(r, s, a), 0.4))),
       (3.0, lambda r, i, s, a: mix(s, (caw(r, 1.7, 236, 1.7), 1.1), (fiend(r, s, [(0, 58), (0.25, 92, 1), (1.5, 82), (s, 46, 1)], a, 2.0, "oaea", 1, 0.5, 1.189), 1), (flock(r, s, a, 12, 26), 0.6), (boom(r, 1.4, 170, 34, 0.2, 4.2, 3200), 0.7))),
       (1.1, lambda r, i, s, a: mix(s, (rattle(r, s, 22 + 5 * i, 620) * a, 0.8), (fiend(r, s, [(0, 78), (s, 62)], a, 1.7, "ea", 1, 0.5, 1.189), 0.9))))


@sound("quillflock.caw", 0.6, -17, 4, most=3, gap=0.08)
def _(r, i):
    return room(caw(r, 0.6 if i % 2 else 0.42, (420, 470, 372, 520)[i], (1, 0.9, 1.1, 0.8)[i]), 1.3, 0.3, 0.4)


@sound("quillflock.feathers", 1.5, -17.5, 2, most=2)
def _(r, i):
    """It shakes itself, and the air is full of feathers."""
    s = 1.5
    return room(mix(s, *many(r, (0, 0.09, 0.19, 0.3), lambda k: flap(r, 0.18, 820 - 90 * k), 0.8), (feather(r, s, gone(s)), 1), (rustle(r, s, 180, 0.7) * gone(s), 0.4)), 0.8, 0.2, 0.4)


@sound("quillflock.talons", 1.0, -13.5, 2, most=2, weight=4)
def _(r, i):
    s = 1.0
    return room(mix(s, *many(r, (0, 0.05, 0.1), lambda k: slice_(r, 0.26, 1100 + 250 * k, 5200, 0.2), 1.0), (tear(r, 0.45, 1.2), 0.6), (thump(0.4, 240, 56, 0.03, 0.07, 3.8), 1.0), (flap(r, 0.3, 520), 0.8), (caw(r, 0.4, 420 + 50 * i, 1.0), 0.4, 0.14), (feather(r, 0.9, gone(0.9)), 0.4, 0.08)), 0.8, 0.2, 0.45)


@sound("quillflock.quills", 1.1, -14.5, 2, most=2, weight=3)
def _(r, i):
    """A volley of quills. Each one stands in the wood before the next has left."""
    s = 1.1
    return room(mix(s, *many(r, np.sort(0.55 * r.uniform(0, 1, 9)), lambda k: mix(0.3, (whoosh(r, 0.1, 1500, 5200, 2600, 0.5, 1.8, 0.5, 0.1), 0.8), (wood(r, r.uniform(520, 900), 0.12, 0.03, 1), 0.9, 0.08), (tick(r, 4200, 0.001), 0.7, 0.08)), 0.9), (whoosh(r, 0.5, 400, 2600, 900, 0.3, 1, 0.3), 0.5)), 0.7, 0.2, 0.5)


@sound("quillflock.swarm", 3.6, -13, 1, most=1, weight=6)
def _(r, i):
    """The flock turns round its prey."""
    s = 3.6
    a = curve([(0, 0), (0.25, 1), (2.9, 1), (s, 0)], s)
    return room(mix(s, (flock(r, s, a, 15, 46), 1.1), (gale(r, s, 420, 1.5, 1.7, 1.5) * a, 0.8), (deep(r, s, a, 150), 0.7)), 1.1, 0.24, 0.4)


@sound("quillflock.wings", 1.4, -13.5, 2, most=2, weight=4)
def _(r, i):
    """One beat of wings as wide as the street."""
    s = 1.4
    return room(mix(s, (flap(r, 0.5, 340 + 30 * i), 1.2), (whoosh(r, 1.0, 160, 900, 200, 0.18, 0.8, 0.15, 1.2), 1.1), (thump(0.5, 130, 40, 0.05, 0.1, 3), 0.8), (feather(r, 1.3, gone(1.3), 1.4), 0.6, 0.04)), 1.0, 0.24, 0.3)


@sound("quillflock.moon", 4.2, -14, 1, most=1, weight=7)
def _(r, i):
    """All of them are one bird now, and it stands before the moon. For a moment nothing is in a hurry."""
    s = 4.2
    a = curve([(0, 0), (0.8, 0.8), (3.6, 1), (s, 0.5)], s)
    heart = [(thump(0.4, 96, 40, 0.04, 0.09, 3), 0.9, t) for t in (0.5, 0.78, 1.9, 2.18, 3.2, 3.44)]
    return room(mix(s, (ghosts(r, s, a, ("D4", "Eb4", "A4"), 6), 0.9), (choir(r, s, ["D2", "A2", "Eb3"], "ou", 1.4, 1.4) * a, 0.8), (gale(r, s, 210, 0.4, 1.4, 1.4) * a, 0.7), *heart, (caw(r, 0.9, 250, 1.5), 0.6, 1.3), (flap(r, 0.5, 300), 0.6, 2.7)), 3.0, 0.4, 0.3)


@sound("quillflock.burst", 3.0, -10.4, 1, most=1, weight=9)
def _(r, i):
    s = 3.0
    return room(mix(s, (boom(r, s, 200, 30, 0.26, 4.8, 5200), 1.2), (caw(r, 1.1, 262, 1.7), 0.8), (flock(r, s, gone(s), 26, 70), 0.9), (whoosh(r, 1.1, 260, 2600, 300, 0.1, 0.8, 0.3, 1), 0.9), (feather(r, 2.8, gone(2.8)), 0.7, 0.1), (choir(r, 2.6, ["D3", "Eb3", "A3"], "a", 0.02, 1.2), 0.4)), 1.8, 0.28, 0.4)


# ═════════════ Bottomwell: ink ═════════════


def drowned(r, x, sec, top=900):
    """A voice at the bottom of a well full of ink: the mouth opens and closes, bubbles rise out of it."""
    mouth = np.clip(0.55 + 0.7 * drift(r, sec, 9) + 0.35 * drift(r, sec, 23), 0.1, 1.5)
    return low(x, top * mouth, 1.8) * 1.4 + bubbles(r, sec, 30, 130, 620) * 0.45


kid("bottomwell", lambda r, i: bubbles(r, KID, 20, 240, 900) * GLOW * 1.4, 139, vowels="uou", size=1.3, rough=0.6, fifth=1.26)
voices("bottomwell",
       (1.6, lambda r, i, s, a: mix(s, (drowned(r, fiend(r, s, [(0, 56 + 5 * i), (0.6, 74), (s, 46)], a, 2.1, "uoau", 0.9, 0.3, 1.26), s, 1000), 1.2), (blob(r, 0.4, 420, 80, 1.3), 0.4))),
       (3.2, lambda r, i, s, a: mix(s, (drowned(r, fiend(r, s, [(0, 38), (0.45, 74, 1), (1.7, 66), (s, 30, 1)], a, 2.5, "uoaou", 1, 0.35, 1.26), s, 1700), 1.5), (surge(r, s, a, 1), 0.7), (boom(r, 1.6, 150, 28, 0.26, 4.4, 2200), 0.8), (choir(r, 2.9, ["C2", "E2", "C3"], "u", 0.4, 1.4), 0.5, 0.1))),
       (1.2, lambda r, i, s, a: mix(s, (drowned(r, fiend(r, s, [(0, 48 + 4 * i), (s, 40)], a, 2.2, "uo", 1, 0.4, 1.26), s, 760), 1.3))))


@sound("bottomwell.puddle", 1.1, -16.5, 2, most=2)
def _(r, i):
    """It steps into a puddle that is far too shallow, and is gone."""
    s = 1.1
    return room(mix(s, (blob(r, 0.34, 560 - 70 * i, 70, 1.4), 1), (splash(r, 0.6, 1.2), 0.5), (bubbles(r, 0.9, curve([(0, 60), (0.9, 6)], 0.9), 180, 900), 0.8, 0.15), (blob(r, 0.2, 380, 110, 0.8), 0.5, 0.42)), 0.9, 0.24, 0.3)


@sound("bottomwell.rise", 1.3, -16.5, 1, most=1, weight=3)
def _(r, i):
    """Ink climbs out of the floor in threads."""
    s = 1.3
    a = curve([(0, 0), (1.15, 1, -1), (s, 0)], s)
    f = curve([(0, 44), (s, 118, -1)], s, log=True)
    return room(mix(s, (low(saw(f), f * 6, 1.4) * a, 0.7), (bubbles(r, s, curve([(0, 14), (s, 90)], s), 160, 1300) * a, 1), (surge(r, s, a, 0.8), 0.7), (stroke(r, s, 300, 1500, 1.2) * a, 0.5)), 0.9, 0.24, 0.3)


@sound("bottomwell.coil", 1.1, -13.5, 3, most=3, weight=4)
def _(r, i):
    """An arm of ink cracks like a whip and is heavy as a rope of lead."""
    s = 1.1
    return room(mix(s, (slap(r, 0.3, 1250 + 200 * i, 0.012, 0.7), 2.0), (blob(r, 0.36, 720 - 80 * i, 66, 1.5), 1.2), (thump(0.5, 210, 46, 0.035, 0.09, 4), 1.1), (splash(r, 0.7, 1.4), 0.6, 0.02), (whoosh(r, 0.5, 900, 1800, 240, 0.05, 1.2, 0.2), 0.7), (bubbles(r, 0.8, 30, 200, 900) * gone(0.8), 0.5, 0.2)), 0.9, 0.22, 0.35)


@sound("bottomwell.spikes", 1.8, -12.2, 2, most=2, weight=6)
def _(r, i):
    """Spikes shoot out of the black, one row behind the other."""
    s = 1.8
    out = many(r, 0.72 * np.linspace(0, 1, 10) ** 0.85, lambda k: mix(0.5, (blob(r, 0.26, r.uniform(500, 900), 90, 1.2), 0.9), (slice_(r, 0.16, 900, 4200, 0.2), 0.7), (thump(0.3, 230, 60, 0.025, 0.05, 3.6), 1)), 0.85)
    return room(mix(s, *out, (boom(r, 1.2, 180, 32, 0.16, 4.2, 2600), 0.8), (splash(r, 1.4, 1.8), 0.6)), 1.2, 0.25, 0.35)


@sound("bottomwell.deep", 4.4, -15, 1, most=1, weight=6)
def _(r, i):
    """There is no floor any more. Something down there opens its eyes, one pair after the other."""
    s = 4.4
    a = curve([(0, 0), (0.4, 0.8), (3.8, 1), (s, 0.4)], s)
    song = throat(r, curve([(0, 62), (1.3, 87), (2.4, 73), (3.4, 98), (s, 65)], s, log=True), s, "uouou", 2.4, 0.2, 0.2, 0.01)
    eyes = many(r, (1.0, 1.55, 1.95, 2.3, 2.55, 2.8, 2.95, 3.1, 3.25), lambda k: mix(0.3, (blob(r, 0.14, 900, 260, 0.6), 0.6), (drop(r, 640 + 60 * k, 0.12, 1.5, 0.03), 0.6)), 0.6)
    return room(mix(s, (low(song, 1200) * a, 0.9), (low(tinted(r, s, 4), 170) * a, 2.0), (bubbles(r, s, 12, 120, 620) * a, 0.8), *eyes, (choir(r, s, ["C2", "Gb2", "C3"], "u", 2.0, 1.5) * a, 0.6)), 2.8, 0.4, 0.2)


@sound("bottomwell.ring", 1.9, -13.5, 1, most=1, weight=6)
def _(r, i):
    """A ring of teeth closes, from all sides at once."""
    s = 1.9
    at = 1.6 * np.linspace(0, 1, 15) ** 0.7
    return room(mix(s, *many(r, at, lambda k: mix(0.3, (blob(r, 0.2, 460 + 40 * k, 100, 1), 0.8), (slice_(r, 0.12, 1000 + 60 * k, 4600, 0.2), 0.6), (thump(0.2, 220, 70, 0.02, 0.035, 3.4), 0.8)), 0.8), (suck(r, 1.75, 180, 1700), 0.9), (sink(r, 1.75, 36, 92, curve([(0, 0), (1.7, 1, -1.5), (1.75, 0)], 1.75), -1), 0.8)), 0.9, 0.22, 0.35)


@sound("bottomwell.burst", 3.0, -10.4, 1, most=1, weight=9)
def _(r, i):
    """The well throws everything out again."""
    s = 3.0
    rain = many(r, np.sort(0.25 + 2.2 * r.uniform(0, 1, 20) ** 1.3), lambda k: blob(r, r.uniform(0.1, 0.22), r.uniform(420, 900), r.uniform(110, 220), 0.9), 0.4)
    return room(mix(s, (boom(r, s, 190, 27, 0.32, 4.8, 3600), 1.3), (splash(r, 1.8, 3.0), 1.2), (blob(r, 0.7, 380, 40, 1.6), 1.0), (surge(r, 2.6, gone(2.6), 1.2), 0.9), *rain, (choir(r, 2.6, ["C3", "E3", "Gb3"], "o", 0.02, 1.3), 0.4)), 1.8, 0.28, 0.3)


# ═════════════ Rimejaw: ice ═════════════


def crunching(r, times, size=1.0):
    return many(r, times, lambda k: mix(0.22, (snap(r, 0.2, r.uniform(1500, 2900) / size, 0.7 * size), 1), (ice(r, r.uniform(420, 900) / size, 0.2, 0.06), 0.6), (gravel(r, 0.18, 130, 0.03, 0.14) * gone(0.18), 0.8)), 0.9)


kid("rimejaw", lambda r, i: mix(KID, *crunching(r, (0.3, 0.52, 0.78))) * 0.5 + 0.4 * icing(r, KID, 20, 6000) * GLOW, 117, size=1.5, rough=1.0, vowels="oau", fifth=1.335)
voices("rimejaw",
       (1.4, lambda r, i, s, a: mix(s, (fiend(r, s, [(0, 74 + 6 * i), (0.35, 98), (s, 58)], a, 1.9, "oau", 1, 0.6, 1.335), 1), (icing(r, s, 34, 6400) * a, 0.4), (mix(s, *crunching(r, (0.75, 0.98))), 0.4))),
       (3.2, lambda r, i, s, a: mix(s, (fiend(r, s, [(0, 48), (0.3, 96, 1), (1.6, 84), (s, 40, 1)], a, 2.3, "oaao", 1, 0.5, 1.335), 1.2), (ice(r, 98, s, 2.6), 0.5), (gale(r, s, 520, 0.7, 1.4, 2) * a, 0.6), (boom(r, 1.5, 170, 30, 0.24, 4.4, 3600), 0.8), (icing(r, s, 60, 7000) * a, 0.4), (horns(r, 2.6, ["D2", "A2"], 0.1, 0.9), 0.4))),
       (1.2, lambda r, i, s, a: mix(s, (fiend(r, s, [(0, 58 + 4 * i), (s, 47)], a, 2.1, "ou", 1, 0.6, 1.335), 1), (mix(s, *crunching(r, (0.2, 0.31, 0.42, 0.53, 0.64), 0.8)), 0.3))))


@sound("rimejaw.crunch", 1.1, -16.5, 2, most=1)
def _(r, i):
    """Breakfast: an icicle, eaten whole."""
    s = 1.1
    return room(mix(s, *crunching(r, (0, 0.2 + 0.02 * i, 0.39, 0.6, 0.76)), (throat(r, curve([(0, 105), (0.3, 131), (0.5, 98)], 0.5), 0.5, "u", 1.6, 0.6, 0.2) * swell_(0.5, 0.3), 0.35, 0.55)), 0.5, 0.18, 0.5)


@sound("rimejaw.hammer", 1.8, -11.4, 2, most=2, weight=7)
def _(r, i):
    """A hammer of old ice comes down."""
    s = 1.8
    return room(mix(s, (boom(r, 1.6, 200, 28, 0.2, 4.8, 4200), 1.2), (ice(r, 110 - 12 * i, 1.6, 1.4), 0.9), (snap(r, 0.6, 1300, 2.0), 0.9), (shatter(r, 1.2, 1.0), 0.5, 0.03), (stone(r, 0.6, 3.6, 1), 0.8), (icing(r, 1.4, 60, 6800) * gone(1.4), 0.5, 0.12)), 1.4, 0.26, 0.5)


@sound("rimejaw.ice", 2.2, -12, 1, most=1, weight=6)
def _(r, i):
    """Black ice breaks out of the floor in a line, each tooth higher than the last."""
    s = 2.2
    teeth_ = many(r, 0.95 * np.linspace(0, 1, 9) ** 0.8, lambda k: mix(0.7, (chirp(r, 0.4, 5200, 220 + 45 * k, 0.05), 0.5), (ice(r, 165 + 28 * k, 0.6, 0.4), 0.7), (thump(0.4, 220, 52, 0.03, 0.07, 3.8), 1), (snap(r, 0.2, 1900, 0.9), 0.7)), 0.85)
    return room(mix(s, *teeth_, (icing(r, s, 90, 7200) * gone(s), 0.6), (deep(r, s, gone(s), 140), 1)), 1.4, 0.26, 0.55)


@sound("rimejaw.blizzard", 4.6, -15.5, 1, most=1, weight=5)
def _(r, i):
    s = 4.6
    a = curve([(0, 0), (0.7, 1), (3.9, 1), (s, 0)], s)
    howl = whistle(r, s, 620, 980, 540, 0.45, 0.8) * (0.6 + 0.4 * drift(r, s, 1.4))
    return room(mix(s, (gale(r, s, 640, 0.55, 1.6, 1.6) * a, 1.1), (howl * a, 0.35), (band(white(r, s), 3800 * (1 + 0.25 * drift(r, s, 2)), 1.0) * a, 0.4), (icing(r, s, 40, 7000) * a, 0.4), (low(tinted(r, s, 4), 180) * a, 1.5)), 1.6, 0.26, 0.5)


@sound("rimejaw.jaws", 1.7, -10.8, 1, most=1, weight=8)
def _(r, i):
    """Two jaws of ice, each as large as a gate, bite shut."""
    s = 1.7
    fangs = many(r, np.sort(r.uniform(0, 0.16, 12)), lambda k: mix(0.3, (snap(r, 0.25, r.uniform(1100, 2300), 1.2), 1), (ice(r, r.uniform(300, 700), 0.3, 0.12), 0.5)), 0.7)
    return room(mix(s, *fangs, (boom(r, 1.5, 230, 29, 0.17, 5, 5200), 1.3), (ice(r, 73.4, 1.6, 1.8), 1.0), (stone(r, 0.5, 4, 1), 0.8, 0.05), (thump(0.6, 190, 40, 0.04, 0.12, 4.6), 0.8, 0.075)), 1.3, 0.25, 0.5)


@sound("rimejaw.shatter", 3.0, -10.8, 1, most=1, weight=8)
def _(r, i):
    s = 3.0
    return room(mix(s, (shatter(r, 2.6, 1.7), 1.2), (boom(r, 1.8, 210, 30, 0.24, 4.6, 6200), 1.0), (shards(r, 2.8, curve([(0, 130), (2.8, 8)], 2.8), 1400, 6800, 0.2), 0.7), (ice(r, 131, 2.2, 1.6), 0.5), (gravel(r, 2.4, 80, 0.05, 0.3) * gone(2.4), 0.5, 0.15), (choir(r, 2.6, ["D3", "G3", "D4"], "a", 0.02, 1.1), 0.35)), 1.9, 0.28, 0.6)


# ═════════════ Snuffwick: black fire ═════════════


def puff(r, sec=0.5, top=3400):
    """A flame between two wet fingers."""
    return mix(sec, (band(white(r, 0.09), 520, 0.8) * fall(0.09, 0.012), 1.6), (tick(r, 2600, 0.002), 0.8), (high(white(r, sec), top) * curve([(0, 0), (0.02, 1), (sec, 0, 1.5)], sec), 0.35), (band(white(r, sec), 900, 1) * curve([(0, 0), (0.06, 0.6), (sec, 0, 1)], sec), 0.5))


def blackfire(r, sec, a, base=190):
    """Fire with nothing bright in it: only the draught, the weight and now and then a crack."""
    return low(roar(r, sec, base, 0.5, a, 7), 2600) * 1.2 + crackle(r, sec, 14, 0.6) * a * 0.5


kid("snuffwick", lambda r, i: blackfire(r, KID, GLOW, 260) * 0.7 + 0.4 * mix(KID, (puff(r, 0.4), 1, 0.65)), 262, vowels="uou", rough=0.15, size=0.9, fifth=1.189)
voices("snuffwick",
       (1.6, lambda r, i, s, a: mix(s, (singer(r, [(0, 220 - 24 * i), (0.4, 262 - 24 * i), (0.9, 247 - 24 * i), (s, 165)], s, "uou") * a, 0.8), (fiend(r, s, [(0, 82), (s, 62)], a, 1.8, "uo", 0.5, 0.5, 1.189), 0.5), (blackfire(r, s, a), 0.6))),
       (3.2, lambda r, i, s, a: mix(s, (fiend(r, s, [(0, 55), (0.35, 87, 1), (1.6, 78), (s, 41, 1)], a, 2.1, "uoao", 0.9, 0.45, 1.189), 1.1), (blackfire(r, s, a, 230), 1.1), (cracked(r, 73.4, s, 3, 0.8), 0.6), (choir(r, 3.0, ["C3", "Eb3", "G3"], "ou", 0.4, 1.2), 0.5, 0.1), (boom(r, 1.4, 160, 30, 0.22, 4.2, 2400), 0.6))),
       (1.2, lambda r, i, s, a: mix(s, (fiend(r, s, [(0, 70 + 5 * i), (s, 55)], a, 1.9, "uou", 0.7, 0.5, 1.189), 0.9), (blackfire(r, s, a), 0.6))))


@sound("snuffwick.out", 0.8, -18, 3, most=3)
def _(r, i):
    """The wick goes out. It takes the warmth of the room with it."""
    s = 0.8
    return room(mix(s, (puff(r, 0.7, 3000 + 400 * i), 1), (thump(0.3, 150, 60, 0.03, 0.05, 2), 0.35)), 0.9, 0.25, 0.4)


@sound("snuffwick.light", 0.9, -17, 2, most=2)
def _(r, i):
    s = 0.9
    a = curve([(0, 0), (0.03, 1), (0.3, 0.7), (s, 0, 1)], s)
    return room(mix(s, (band(white(r, 0.12), 2600, 1.2) * fall(0.12, 0.02), 0.9), (blackfire(r, s, a, 300), 1.2), (whoosh(r, 0.5, 200, 1200 + 200 * i, 400, 0.15, 0.9, 0.2, 0.9), 0.7)), 0.8, 0.22, 0.4)


@sound("snuffwick.staff", 0.9, -14.5, 2, most=2, weight=3)
def _(r, i):
    s = 0.9
    return room(mix(s, (whoosh(r, 0.4, 380, 1700, 500, 0.12, 1, 0.25, 0.8), 1), (wood(r, 210 + 24 * i, 0.4, 0.09, 1), 0.9), (thump(0.4, 200, 58, 0.03, 0.06, 3.4), 0.9), (bell(r, 392, 0.8, 0.5, 0.4), 0.25, 0.03), (blackfire(r, 0.8, gone(0.8), 260), 0.5)), 0.9, 0.23, 0.4)


@sound("snuffwick.bell", 2.6, -13.4, 2, most=2, weight=4)
def _(r, i):
    """The little bell on the staff has a voice like a cathedral under the ground."""
    s = 2.6
    return room(mix(s, (cracked(r, 146.8 - 16 * i, s, 2.4, 0.9), 1), (bell(r, 73.4, s, 2.6, 0.2), 0.6), (thump(0.5, 190, 52, 0.03, 0.08, 3.6), 0.7), (blackfire(r, 1.6, gone(1.6)), 0.4)), 2.4, 0.34, 0.35)


@sound("snuffwick.vortex", 3.2, -12, 1, most=1, weight=7)
def _(r, i):
    """Black flames wind themselves up into a tower."""
    s = 3.2
    a = curve([(0, 0), (0.12, 1), (2.5, 1), (s, 0)], s)
    turn = 0.62 + 0.38 * np.sin(TAU * np.cumsum(curve([(0, 1.6), (s, 6, -1)], s)) / SR)
    return room(mix(s, (blackfire(r, s, a * turn, 260), 1.5), (gale(r, s, 330, 1.8, 1.8, 1.5) * a, 0.9), (choir(r, s, ["C3", "Eb3", "Gb3"], "o", 0.5, 1.2) * a, 0.45), (sink(r, s, 40, 82, a, -1), 0.6), (boom(r, 1.0, 170, 34, 0.14, 4, 2600), 0.7)), 1.4, 0.25, 0.35)


@sound("snuffwick.dark", 2.6, -14.5, 1, most=1, weight=6)
def _(r, i):
    """One light after the other goes out, nearer each time. The last one is yours."""
    s = 2.6
    return room(mix(s, *many(r, (0, 0.34, 0.62, 0.86, 1.06, 1.22, 1.34), lambda k: puff(r, 0.4, 2600 + 200 * k), 0.7), (thump(0.9, 120, 27, 0.08, 0.24, 3.6), 1.2, 1.44), (ghosts(r, 1.2, swell_(1.2, 0.3), ("C4", "Eb4", "G4"), 5), 0.5, 1.4), (low(tinted(r, s, 4), 150) * swell_(s, 0.6), 1.4)), 2.0, 0.34, 0.3)


@sound("snuffwick.ember", 0.7, -16.5, 3, most=4, gap=0.05)
def _(r, i):
    """The ember takes one step. Where it was, something hisses."""
    s = 0.7
    return room(mix(s, (thump(0.3, 160 + 14 * i, 48, 0.03, 0.06, 3.2), 1), (sizzle(r, 0.6, curve([(0, 420), (0.6, 30)], 0.6)), 0.7, 0.02), (crackle(r, 0.6, 50, 0.8) * gone(0.6), 0.7), (band(white(r, 0.2), 700, 1) * fall(0.2, 0.03), 0.6)), 0.7, 0.22, 0.4)


@sound("snuffwick.drop", 2.4, -10.8, 1, most=1, weight=8)
def _(r, i):
    """A bell as large as a house falls over them, and it is night."""
    s = 2.4
    return room(mix(s, (bell(r, 55, s, 3.4, 1.2), 1.1), (cracked(r, 87.3, s, 2, 1), 0.6), (boom(r, 1.8, 200, 27, 0.26, 4.8, 3600), 1.2), (clank(r, 233, 0.9, 0.5, 1), 0.5), (stone(r, 0.7, 4, 1), 0.8), (gravel(r, 1.6, 70, 0.08, 0.5) * gone(1.6), 0.4, 0.08)), 2.2, 0.32, 0.35)


@sound("snuffwick.crack", 1.2, -12.6, 1, most=1, weight=5)
def _(r, i):
    """Red light in a crack that runs once round the bell."""
    s = 1.2
    return room(mix(s, (snap(r, 0.7, 900, 3), 1.2), (snap(r, 0.6, 1500, 2.4), 0.9, 0.18), (snap(r, 0.5, 1900, 2), 0.8, 0.4), (cracked(r, 110, s, 0.7, 1), 0.8), (tear(r, 0.8, 0.8), 0.5, 0.05), (thump(0.4, 190, 52, 0.03, 0.08, 4), 0.7)), 1.1, 0.24, 0.45)


@sound("snuffwick.burst", 3.4, -10, 1, most=1, weight=10)
def _(r, i):
    """The bell breaks, and all the light it had swallowed is black."""
    s = 3.4
    iron = many(r, np.sort(0.04 + 1.7 * r.uniform(0, 1, 12) ** 1.6), lambda k: clank(r, r.uniform(160, 700), 0.6, 0.3, 0.9), 0.5)
    return room(mix(s, (boom(r, s, 220, 26, 0.36, 5, 5200), 1.3), (roar(r, 2.8, 240, 1.0, gone(2.8)), 1.1), *iron, (bell(r, 73.4, 2.4, 1.6, 1), 0.6), (choir(r, 3.1, ["C3", "Eb3", "G3", "C4"], "ao", 0.03, 1.2), 0.5), (whoosh(r, 1.2, 240, 2400, 260, 0.08, 0.8, 0.3, 1), 0.8)), 2.2, 0.3, 0.4)


# ═════════════ Blockquote: space ═════════════


def cube(r, freq=760, size=1.0):
    """One block is set down where it belongs. Nothing about it is soft."""
    return mix(0.16, (wood(r, freq / size, 0.14, 0.018 * size, 1), 1), (stone(r, 0.12, 0.35 * size, 1), 0.7), (tick(r, 4200, 0.0009), 0.7), (thump(0.1, 260 / size, 130 / size, 0.01, 0.018, 3), 0.6))


GRID = (523, 587, 698, 784, 880, 1047)


def said(r, sec, times, pitch, vowel="o", size=1.7):
    """Words without any melody."""
    return mix(sec, *[(fiend(r, 0.24, [(0, pitch), (0.24, pitch)], curve([(0, 0), (0.012, 1), (0.2, 0.9), (0.24, 0)], 0.24), size, vowel, 0.4, 0.15, 1.498, 0), 1, t) for t in times])


kid("blockquote", lambda r, i: mix(KID, *[(cube(r, GRID[(k * 2 + i) % 6], 0.8), 0.8, 0.25 * k) for k in range(5)]), 131, vowels="o", size=1.3, rough=0.2, fifth=1.498)
voices("blockquote",
       (1.2, lambda r, i, s, a: mix(s, (said(r, s, (0.02, 0.32, 0.62), 98 + 12 * i), 1), (mix(s, *[(cube(r, GRID[k], 1), 0.6, 0.3 * k) for k in range(3)]), 0.5))),
       (3.1, lambda r, i, s, a: mix(s, *[(fiend(r, d, [(0, f), (d, f)], curve([(0, 0), (0.015, 1), (d - 0.02, 0.92), (d, 0)], d), 2.3, "oa", 0.8, 0.3, 1.498, 0), 1.1, t) for f, t, d in ((55, 0, 0.5), (82.4, 0.5, 0.75), (73.4, 1.25, 0.75), (55, 2.0, 1.0))],
                                    (boom(r, 1.3, 180, 33, 0.2, 4.4, 3600), 0.8), *many(r, 0.125 * np.arange(20), lambda k: cube(r, GRID[k % 6], 1.8), 0.4), (choir(r, 2.9, ["D3", "A3"], "o", 0.02, 1.2), 0.4))),
       (1.0, lambda r, i, s, a: mix(s, (said(r, s, (0.0, 0.25, 0.5), 65 + 6 * i, "u", 2.0), 1))))


@sound("blockquote.cube", 0.26, -17.5, 5, most=6, gap=0.02)
def _(r, i):
    return room(mix(0.26, (cube(r, GRID[i], 1.2), 1)), 0.35, 0.18, 0.5)


@sound("blockquote.over", 1.0, -15.5, 1, most=1, weight=3)
def _(r, i):
    """Here it comes apart. There it is put together. Nobody saw the way between."""
    s = 1.0
    gone_ = [(cube(r, GRID[5 - k], 0.9), 0.8, 0.045 * k) for k in range(6)]
    back = [(cube(r, GRID[k], 1.1), 0.9, 0.52 + 0.045 * k) for k in range(6)]
    return room(mix(s, *gone_, *back, (suck(r, 0.3, 400, 2400), 0.6), (thump(0.25, 210, 72, 0.02, 0.05, 3), 0.8, 0.79)), 0.6, 0.2, 0.5)


@sound("blockquote.fist", 1.0, -13, 3, most=3, weight=4)
def _(r, i):
    """A fist without an arm arrives."""
    s = 1.0
    return room(mix(s, (boom(r, 0.9, 210 + 20 * i, 38, 0.11, 4.2, 3200), 1.1), (cube(r, 330, 2.6), 1), (stone(r, 0.5, 2.8, 1), 0.9), *[(cube(r, GRID[r.integers(0, 6)], 1.2), 0.5, 0.0625 * (k + 1)) for k in range(6)]), 0.6, 0.18, 0.4)


@sound("blockquote.sever", 2.2, -11.4, 1, most=1, weight=7)
def _(r, i):
    """The upper half of the world is moved a little to the left."""
    s = 2.2
    hum = low(saw(np.where(clock(s) < 0.06, 110.0, 103.8)) + saw(np.full(count(s), 55.0)), 700) * gone(s)
    echo = [(mix(0.3, (slice_(r, 0.2, 1600, 6800, 0.4), 1), (cube(r, 440, 1.8), 0.8)), 0.7**k, 0.125 * k) for k in range(1, 8)]
    return room(mix(s, (slice_(r, 0.3, 1000, 8200, 0.6), 1.2), (boom(r, 1.5, 200, 30, 0.2, 4.6, 4200), 1.1), (hum, 0.6), *echo, (grinding(r, 0.7, gone(0.7), 60), 0.5, 0.06), (glass(r, 262, 1.4, 1.2, 0.6), 0.3)), 0.8, 0.2, 0.5)


@sound("blockquote.frame", 1.4, -15.5, 1, most=1, weight=3)
def _(r, i):
    """Four strokes with a ruler, and a corner at the end of each."""
    s = 1.4
    out = []
    for k, f in enumerate((294, 392, 440, 587)):
        line = (band(white(r, 0.26), 2100, 2.4) + 0.6 * sine(np.full(count(0.26), float(f))) + 0.35 * sine(np.full(count(0.26), f * 2.0))) * curve([(0, 0), (0.01, 0.8), (0.25, 1), (0.26, 0)], 0.26)
        out += [(line, 0.6, 0.3 * k), (cube(r, f * 1.5, 1.4), 1, 0.3 * k + 0.26)]
    return room(mix(s, *out), 0.6, 0.2, 0.55)


@sound("blockquote.tiles", 2.2, -12.8, 1, most=1, weight=5)
def _(r, i):
    """Ground, air and enemies are cut into squares, and every square slips by a finger."""
    s = 2.2
    cuts = many(r, 0.09 * np.arange(20), lambda k: mix(0.3, (slice_(r, 0.08, 2400, 7600, 0.3), 0.7), (cube(r, GRID[(k * 5) % 6], 1.8), 0.9), (thump(0.2, 200, 70, 0.02, 0.04, 3.4), 0.6)), 0.85)
    return room(mix(s, *cuts, *many(r, (0.36, 0.72, 1.08, 1.44, 1.8), lambda k: mix(0.3, (grinding(r, 0.16, gone(0.16), 80), 1), (stone(r, 0.3, 2.6, 1), 0.8)), 0.7)), 0.7, 0.2, 0.5)


@sound("blockquote.press", 2.0, -13, 1, most=1, weight=6)
def _(r, i):
    """All of it is pressed into a box that fits in one hand. The lid closes."""
    s = 2.0
    a = curve([(0, 0), (0.1, 0.5), (1.6, 1, -1), (1.66, 0)], s)
    at = 1.6 * (1 - (1 - np.linspace(0, 1, 26)) ** 1.9)
    return room(mix(s, (grinding(r, s, a, 74), 0.9), (sink(r, 1.66, 40, 132, a[: count(1.66)], -1), 0.9), *many(r, at, lambda k: cube(r, 500 + 28 * k, 1.5 - 0.03 * k), 0.6), (suck(r, 1.62, 200, 2600), 0.6), (cube(r, 392, 2.4), 1.4, 1.68), (thump(0.3, 240, 60, 0.02, 0.06, 4), 1.2, 1.68)), 0.6, 0.18, 0.45)


@sound("blockquote.burst", 3.0, -10.4, 1, most=1, weight=9)
def _(r, i):
    """The box opens."""
    s = 3.0
    rain = many(r, np.sort(0.03 + 2.4 * r.uniform(0, 1, 46) ** 1.7), lambda k: cube(r, GRID[r.integers(0, 6)] * r.choice([0.5, 1, 1]), r.uniform(0.9, 2)), 0.5)
    return room(mix(s, (boom(r, s, 220, 28, 0.3, 5, 5600), 1.3), *rain, (stone(r, 0.8, 4, 1), 0.7), (shatter(r, 1.4, 1.2), 0.4), (horns(r, 2.4, ["D2", "A2", "D3"], 0.02, 1), 0.5), (choir(r, 2.6, ["D3", "A3", "D4"], "o", 0.02, 1.2), 0.4)), 1.4, 0.25, 0.45)


# ═════════════ Proofglare: eyes ═════════════


def lid(r, size=1.0):
    """An eye as large as a hand opens or closes."""
    return mix(0.2, (blob(r, 0.12, 520 / size, 190 / size, 0.9), 0.8), (slap(r, 0.1, 1300 / size, 0.006, 0.8), 0.9), (tick(r, 3000, 0.0012), 0.5))


def gaze(r, sec, names, a):
    """Being looked at, as a sound: tones that lie too close together."""
    out = np.zeros(count(sec))
    for n in names:
        f = note(n)
        for d in (0.994, 1.0, 1.009):
            out += sine(np.full(count(sec), f * d), start=r.uniform(0, 1)) + 0.35 * sine(np.full(count(sec), f * d * 2), start=r.uniform(0, 1))
    return out / (3 * len(names)) * a


kid("proofglare", lambda r, i: gaze(r, KID, ("A5", "Bb5"), GLOW) * 0.5 + mix(KID, (lid(r), 0.8, 0.25), (lid(r), 0.7, 0.8)), 247, vowels="iui", rough=0.1, size=0.9, fifth=1.189)
voices("proofglare",
       (1.7, lambda r, i, s, a: mix(s, (singer(r, [(0, 330 - 36 * i), (0.35, 392 - 36 * i), (0.8, 370 - 36 * i), (s, 247)], s, "uiu") * a, 0.9), (gaze(r, s, ("E5", "F5"), a), 0.3), (fiend(r, s, [(0, 82), (s, 73)], a, 1.6, "u", 0.3, 0.4, 1.189), 0.4), (lid(r, 1.4), 0.5))),
       (3.2, lambda r, i, s, a: mix(s, (singer(r, [(0, 247), (0.25, 466, 1), (1.6, 440), (s, 233, 1)], s, "uaea") * a, 0.9), (fiend(r, s, [(0, 55), (0.3, 87, 1), (1.6, 82), (s, 44, 1)], a, 2.0, "oae", 0.9, 0.4, 1.189), 1), (gaze(r, s, ("E5", "F5", "Bb5"), a), 0.35), (boom(r, 1.4, 170, 34, 0.2, 4.2, 3200), 0.7), (choir(r, 3.0, ["E3", "F3", "Bb3"], "a", 0.2, 1.1), 0.5))),
       (1.2, lambda r, i, s, a: mix(s, (fiend(r, s, [(0, 78 + 5 * i), (s, 70)], a, 1.6, "ui", 0.4, 0.7, 1.189), 1), (gaze(r, s, ("E5", "F5"), a), 0.12))))


@sound("proofglare.blink", 0.24, -20, 4, most=5, gap=0.03)
def _(r, i):
    return room(lid(r, (1, 1.2, 0.85, 1.4)[i]), 0.4, 0.2, 0.4)


@sound("proofglare.caught", 1.3, -16, 1, most=1, weight=3)
def _(r, i):
    """You looked. It looked first."""
    s = 1.3
    return room(mix(s, (lid(r, 1.5), 1), (gaze(r, 0.9, ("E5", "F5", "B5"), gone(0.9)), 0.7, 0.02), *[(thump(0.3, 110, 46, 0.03, 0.06, 3), 0.9, t) for t in (0.3, 0.5, 0.86, 1.04)], (singer(r, [(0, 247), (0.25, 494), (0.6, 466)], 0.6, "ui") * swell_(0.6, 0.4), 0.4, 0.05)), 1.4, 0.3, 0.4)


@sound("proofglare.stare", 1.7, -13.2, 2, most=2, weight=5)
def _(r, i):
    """The gaze as a beam. It does not burn. It knows."""
    s = 1.7
    a = curve([(0, 0), (0.008, 1), (1.1, 0.9), (s, 0, 1)], s)
    return room(mix(s, (gaze(r, s, ("E4", "F4", "Bb4", "E5"), a), 1), (singer(r, [(0, 330), (s, 311)], s, "i") * a, 0.5), (low(saw(np.full(count(s), 82.4 - 5 * i)), 900) * a * (0.7 + 0.3 * np.sin(TAU * 17 * clock(s))), 0.7), (boom(r, 0.9, 190, 40, 0.1, 4, 4200), 0.9), (band(white(r, s), 3200, 3) * a, 0.3)), 1.3, 0.26, 0.5)


@sound("proofglare.ribbon", 1.0, -15.8, 3, most=4, gap=0.06)
def _(r, i):
    """Silk, with a will of its own."""
    s = 1.0
    return room(mix(s, (cloth(r, 0.9, swell_(0.9, 0.35)), 1), (whistle(r, 0.7, 700 + 90 * i, 1500 + 120 * i, 900, 0.5, 0.9), 0.35), (whoosh(r, 0.7, 500, 2300, 800, 0.4, 1.2, 0.3, 0.3), 0.8), (slap(r, 0.08, 2100, 0.005), 0.6, 0.62)), 0.8, 0.22, 0.5)


@sound("proofglare.bind", 2.0, -13, 1, most=1, weight=6)
def _(r, i):
    """The ribbons are round everybody, and now they pull."""
    s = 2.0
    pull = curve([(0, 24), (1.4, 82, 1), (s, 86)], s) * (1 + 0.25 * drift(r, s, 11))
    a = curve([(0, 0), (0.05, 0.7), (1.45, 1), (1.6, 0.2), (s, 0)], s)
    return room(mix(s, *many(r, (0, 0.16, 0.31, 0.45), lambda k: mix(0.5, (cloth(r, 0.5, gone(0.5)), 0.8), (slap(r, 0.1, 1700, 0.008), 1.2), (thump(0.2, 210, 80, 0.02, 0.035, 3.2), 0.9)), 0.8), (band(saw(pull), curve([(0, 520), (1.5, 1600), (s, 1600)], s, log=True), 3) * a, 0.7), (choir(r, s, ["E3", "F3", "Bb3", "E4"], "a", 1.0, 1.1) * a, 0.9), (thump(0.5, 190, 46, 0.03, 0.1, 4), 1, 1.46), (slap(r, 0.2, 900, 0.02), 1, 1.46)), 1.2, 0.25, 0.4)


@sound("proofglare.open", 1.8, -13.6, 1, most=1, weight=5)
def _(r, i):
    """The third eye opens. The other two were only polite."""
    s = 1.8
    a = curve([(0, 0), (0.7, 1, -0.6), (s, 0, 1)], s)
    return room(mix(s, (lid(r, 2.6), 1), (lid(r, 2.0), 0.7, 0.13), (gaze(r, s, ("E3", "B3", "F4", "Bb4"), a), 0.8), (bell(r, 82.4, s, 2.0, 0.4), 0.6), (singer(r, [(0, 165), (0.8, 330), (s, 311)], s, "ua") * a, 0.5), (sink(r, s, 36, 64, a, -1), 0.6)), 2.0, 0.34, 0.4)


@sound("proofglare.sky", 4.2, -14, 1, most=1, weight=7)
def _(r, i):
    """First one, then ten, then the whole sky."""
    s = 4.2
    a = curve([(0, 0), (3.7, 1, -0.8), (s, 0.6)], s)
    eyes = many(r, 3.8 * np.linspace(0, 1, 34) ** 0.6, lambda k: lid(r, r.uniform(0.7, 1.9)), 0.6)
    return room(mix(s, *eyes, (gaze(r, s, ("E4", "F4", "Bb4", "B4", "E5"), a), 0.9), (ghosts(r, s, a, ("E4", "F4", "Bb4"), 7), 0.8), (choir(r, s, ["E2", "B2", "F3"], "ua", 2.6, 1.3) * a, 0.7), *[(thump(0.4, 100, 40, 0.04, 0.09, 3), 0.8, t) for t in (0.4, 0.66, 1.5, 1.74, 2.4, 2.62, 3.1, 3.3, 3.62, 3.8)]), 2.4, 0.36, 0.4)


@sound("proofglare.shut", 0.8, -12.4, 1, most=1, weight=7)
def _(r, i):
    """The sky blinks."""
    s = 0.8
    return mix(s, (lid(r, 4), 1.3), (thump(s, 170, 30, 0.05, 0.13, 4.6), 1.3), (slap(r, 0.3, 460, 0.04, 0.6), 1.4), (blob(r, 0.4, 260, 46, 1.2), 0.9)) * curve([(0, 1), (0.4, 1), (s, 0, 1)], s)


@sound("proofglare.burst", 3.2, -10, 1, most=1, weight=10)
def _(r, i):
    s = 3.2
    a = gone(s)
    return room(mix(s, (boom(r, s, 220, 28, 0.32, 5, 6000), 1.3), (singer(r, [(0, 466), (0.6, 440), (s, 220, 1)], s, "aeu") * a, 0.7), (gaze(r, s, ("E4", "F4", "Bb4", "E5"), a), 0.5), (choir(r, 3.0, ["E3", "Bb3", "E4", "F4"], "a", 0.02, 1.1), 0.7), (shards(r, 2.2, curve([(0, 90), (2.2, 6)], 2.2), 1600, 6200, 0.2), 0.4), (thunder(r, 2.6, 0.5), 0.5), (horns(r, 2.4, ["E2", "B2"], 0.02, 1), 0.4)), 2.2, 0.3, 0.45)


# ═════════════ Lastword: words ═════════════


def whispers(r, sec, rate, a, size=1.0):
    """Many mouths, no voice. Almost a language."""
    def one(r, _):
        d = r.uniform(0.07, 0.17)
        v = [VOWELS[k] for k in r.choice(list("aoeui"), 2)]
        x = white(r, d)
        t = np.linspace(0, 1, count(d))
        y = sum(band(x, (v[0][j] * (1 - t) + v[1][j] * t) * 1.15 / size, 6) * g for j, g in ((0, 0.8), (1, 1), (2, 0.8)))
        y = y + (high(white(r, d), 4200) * fall(d, 0.02) * 0.7 if r.uniform() < 0.45 else 0)
        return y * curve([(0, 0), (0.02, 1), (d, 0, 1)], d) * r.uniform(0.3, 1)

    return scatter(r, sec, rate, one) * a


def word(r, sec, pitch, vowels, size=1.6, rough=0.8):
    """One word, said like a blow."""
    a = curve([(0, 0), (0.008, 1), (sec * 0.55, 0.85), (sec, 0, 1)], sec)
    return fiend(r, sec, [(0, pitch * 1.25), (0.06, pitch), (sec, pitch * 0.72)], a, size, vowels, rough, 0.45, 1.414) + band(white(r, sec), 2600, 1.2) * fall(sec, 0.018) * 1.4


def stitch(r, freq):
    """A thread under tension, and the skin it goes through."""
    return mix(0.24, (pluck(r, freq, 0.22, 0.09, 0.9), 0.8), (band(white(r, 0.1), 2400, 2) * curve([(0, 0), (0.06, 1), (0.1, 0)], 0.1), 0.8), (tick(r, 3600, 0.001), 0.7, 0.09))


kid("lastword", lambda r, i: whispers(r, KID, 16, GLOW, 0.9) * 1.3, 196, vowels="uiu", size=1.0, rough=0.5, fifth=1.414)
voices("lastword",
       (1.4, lambda r, i, s, a: mix(s, *[(low(word(r, 0.2, 175 + 20 * i - 9 * k, "ui", 1.1, 0.6), 1500), 0.9, 0.02 + 0.19 * k) for k in range(5)], (whispers(r, s, 22, a), 0.7), (stitch(r, 392), 0.4, 1.0))),
       (3.3, lambda r, i, s, a: mix(s, (fiend(r, s, [(0, 62), (0.25, 110, 1), (1.6, 98), (s, 46, 1)], a, 1.9, "oaeia", 1, 0.5, 1.414), 1.1), (shriek(r, 2.4, 620, arc_(2.4)), 0.45, 0.1), (whispers(r, s, 60, a), 0.8), (boom(r, 1.4, 180, 32, 0.22, 4.4, 4200), 0.8), (choir(r, 3.0, ["D3", "Ab3", "D4"], "ae", 0.2, 1.1), 0.45))),
       (1.2, lambda r, i, s, a: mix(s, (low(fiend(r, s, [(0, 82 + 6 * i), (0.5, 98), (s, 70)], a, 1.5, "uiu", 0.9, 0.5, 1.414), 1100), 1.1), (whispers(r, s, 18, a), 0.4))))


def arc_(sec):
    return curve([(0, 0), (0.06, 1), (sec * 0.6, 0.9), (sec, 0, 1)], sec)


@sound("lastword.whisper", 1.9, -20, 2, most=1)
def _(r, i):
    s = 1.9
    return room(whispers(r, s, 26, swell_(s, 0.4), 0.9 + 0.2 * i), 1.6, 0.34, 0.5)


@sound("lastword.word", 0.95, -13, 4, most=2, weight=5)
def _(r, i):
    """No, down, out, end. Nobody can say which word it was, only that it hit."""
    s = 0.95
    return room(mix(s, (word(r, 0.42, (92, 104, 82, 98)[i], ("ou", "au", "ea", "oe")[i]), 1.2), (boom(r, 0.8, 190, 40, 0.1, 4, 3200), 0.8), (rustle(r, 0.7, 260, 0.9) * gone(0.7), 0.4, 0.03)), 1.2, 0.27, 0.45)


@sound("lastword.shock", 2.2, -11.2, 1, most=1, weight=7)
def _(r, i):
    """The word goes out in rings and is said again by every wall."""
    s = 2.2
    rings = [(low(word(r, 0.5, 82, "oa", 1.8), 4200 / (1 + 0.8 * k)), 0.72**k, 0.17 * k) for k in range(7)]
    return room(mix(s, *rings, (boom(r, 1.6, 210, 30, 0.22, 4.6, 4600), 1.1), (whispers(r, s, 70, gone(s)), 0.6), (whoosh(r, 1.0, 260, 2200, 300, 0.1, 0.8, 0.3, 1), 0.7)), 1.8, 0.3, 0.45)


@sound("lastword.rip", 1.4, -14.4, 1, most=1, weight=5)
def _(r, i):
    """Seven stitches give way, one after the other."""
    s = 1.4
    return room(mix(s, *many(r, (0, 0.2, 0.36, 0.5, 0.62, 0.72, 0.8), lambda k: mix(0.3, (stitch(r, 330 + 46 * k), 1), (snap(r, 0.2, 1700, 0.6), 0.8), (thump(0.12, 210, 90, 0.015, 0.02, 3), 0.5)), 0.9), (cloth(r, 1.2, swell_(1.2, 0.7)), 0.5), (tear(r, 0.5, 1.2), 0.7, 0.82)), 0.7, 0.2, 0.5)


@sound("lastword.scream", 3.4, -10.4, 1, most=1, weight=9)
def _(r, i):
    """What it was not allowed to say."""
    s = 3.4
    a = curve([(0, 0), (0.05, 1), (2.5, 1), (s, 0, 1)], s)
    f = curve([(0, 380), (0.2, 660, 1), (1.6, 720), (2.6, 640), (s, 300)], s, log=True) * (1 + 0.03 * np.sin(TAU * 23 * clock(s)) + 0.03 * drift(r, s, 14))
    return room(mix(s, (throat(r, f, s, "aeia", 0.95, 0.9, 0.6, 0.0) * a, 0.8), (throat(r, f * 0.501, s, "aea", 1.3, 1, 0.5, 0.0) * a, 0.7), (fiend(r, s, [(0, 73), (0.3, 110, 1), (2.4, 98), (s, 52)], a, 1.9, "oae", 1, 0.5, 1.414), 0.9), (whispers(r, s, 90, a), 0.7), (deep(r, s, a, 140), 0.9), (choir(r, s, ["D3", "Ab3", "D4", "Eb4"], "a", 0.1, 1.1) * a, 0.5)), 1.8, 0.3, 0.45)


@sound("lastword.letters", 2.8, -15, 1, most=1, weight=5)
def _(r, i):
    """Letters fill the sky, written by many hurried hands."""
    s = 2.8
    a = curve([(0, 0), (0.15, 0.6), (2.5, 1), (s, 0)], s)
    pens = many(r, 2.55 * np.linspace(0, 1, 24) ** 0.7, lambda k: stroke(r, r.uniform(0.07, 0.2), r.uniform(700, 1500), r.uniform(1700, 4200), 0.4), 0.8)
    return room(mix(s, *pens, (whispers(r, s, curve([(0, 10), (s, 90)], s), a), 1.0), (choir(r, s, ["D3", "Ab3"], "ue", 1.8, 1.2) * a, 0.5), (sink(r, s, 34, 69, a, -1), 0.5)), 1.4, 0.28, 0.5)


@sound("lastword.stamp", 2.9, -10, 1, most=1, weight=10)
def _(r, i):
    """One letter, as large as the square, is printed on the ground. Everybody was standing on the ground."""
    s = 2.9
    return room(mix(s, (boom(r, s, 230, 24, 0.34, 5, 5200), 1.4), (stone(r, 0.8, 4.5, 1), 0.9), (slap(r, 0.4, 620, 0.04, 0.6), 1.4), (blob(r, 0.6, 420, 44, 1.4), 0.9, 0.01), (drum(1.2, 42, 0.22), 0.9), (word(r, 0.6, 65, "oa", 2.1), 0.6, 0.02), (rustle(r, 1.6, 300, 0.8) * gone(1.6), 0.4, 0.05), (horns(r, 2.3, ["D2", "A2", "D3"], 0.02, 1), 0.5), (gravel(r, 1.8, 70, 0.06, 0.4) * gone(1.8), 0.4, 0.1)), 2.0, 0.28, 0.4)


@sound("lastword.sew", 1.5, -17, 1, most=1, weight=3)
def _(r, i):
    """The mouth is closed again, with neat small stitches and a knot."""
    s = 1.5
    return room(mix(s, *many(r, (0, 0.2, 0.4, 0.6, 0.8, 1.0), lambda k: stitch(r, 294 + 37 * k), 0.9), (thump(0.2, 190, 80, 0.02, 0.03, 3), 0.9, 1.22), (pluck(r, 147, 0.26, 0.1, 0.9), 0.8, 1.22), (low(throat(r, curve([(0, 131), (1.1, 98)], 1.1), 1.1, "u", 1.4, 0.4, 0.3), 700) * swell_(1.1, 0.3), 0.35, 0.05)), 0.6, 0.2, 0.5)


# ═════════════ What is around them all the time ═════════════
# The small one floats behind its player for hours: its aura is quiet, goes round and round and has no seam.
ROUND = 4.0


def rounds(s, *parts):
    """s seconds that go round and round: what still rings at the end rings on at the beginning."""
    y = mix(2 * s, *parts)
    return y[: count(s)] + y[count(s) :][: count(s)]


def air(sec, *tones):
    """Tones that end where they began. (frequency in quarters of a hertz, gain, breaths a round)"""
    t = clock(sec)
    return sum(g * np.sin(TAU * f * t + k) * (0.65 + 0.35 * np.sin(TAU * q / sec * t + 2.1 * k)) for k, (f, g, q) in enumerate(tones))


def comes(s, at, wide=1.6):
    """Swells once in every round and is silent for the rest: nobody can bear a tone that never ends."""
    return np.clip(np.cos(np.clip((clock(s) - at + s / 2) % s - s / 2, -wide / 2, wide / 2) * np.pi / wide), 0, 1) ** 1.5


def aura(name, wet=(1.2, 0.3, 0.3), loud=-28):
    def made(make):
        def recipe(r, i):
            one = make(r, ROUND)
            return np.roll(room(np.tile(one, 3), *wet)[2 * len(one) :], count(0.06))  # nothing begins exactly on the seam

        return sound(f"{name}.aura", ROUND, loud, 1, most=1, long=True)(recipe)

    return made


@aura("deadweight")
def _(r, s):
    """The ground leans towards it. Small stones roll the wrong way."""
    pebbles = many(r, np.sort(r.uniform(0, s, 5)), lambda k: stone(r, 0.24, r.uniform(0.3, 1.1), 0.5), 1.1)
    return rounds(s, (air(s, (36.0, 1, 1), (54.25, 0.8, 2), (72.5, 0.45, 1), (102.75, 0.2, 3)), 0.16), (endless(low(tinted(r, s + 0.5, 4), 190)), 0.6), (endless(gravel(r, s + 0.5, 9, 0.1, 0.4)), 1.1), *pebbles)


@aura("halfpast", (1.0, 0.24, 0.5), -31)
def _(r, s):
    """A clock that is always a little late. The sixth beat has to be waited for."""
    beats = [(tock(r, 640 if k % 2 == 0 else 480, 0.7), 1.0 if k % 2 == 0 else 0.85, 0.5 * k + (0.14 if k == 5 else 0)) for k in range(8)]
    teeth = [(tick(r, 5200, 0.0008), 0.2, 0.125 * k) for k in range(32) if k not in (21, 22)]
    return rounds(s, *beats, *teeth, (air(s, (110.0, 0.8, 1), (164.75, 0.5, 2), (1318.5, 0.12, 1), (1975.5, 0.08, 3)), 0.07))


@aura("strikethrough", (1.6, 0.32, 0.7), -30)
def _(r, s):
    """Blades that hang in the air and sing when they pass each other."""
    passing = [(shing(r, f, 1.4, 0.5) * curve([(0, 0), (0.35, 1), (1.4, 0, 1)], 1.4), 0.5, t) for f, t in ((1480, 0.7), (1760, 2.6))]
    return rounds(s, (air(s, (1174.75, 0.10, 1), (1181.25, 0.10, 2), (2637.0, 0.03, 1)) * comes(s, 0.9, 2.2), 0.5), (air(s, (1318.5, 0.09, 1), (1325.0, 0.09, 2)) * comes(s, 2.9, 1.8), 0.5), (air(s, (73.5, 0.2, 1), (110.25, 0.12, 2)), 0.5), (endless(band(white(r, s + 0.5), 5200, 3)) * (0.6 + 0.4 * np.sin(TAU * 0.25 * clock(s))), 0.25), *passing)


@aura("quillflock", (0.9, 0.24, 0.4))
def _(r, s):
    """Something large settles its feathers. Far behind it a raven answers."""
    folds = [(feather(r, 0.5, swell_(0.5, 0.35)), g, t) for t, g in ((0.2, 0.7), (0.55, 0.5), (1.9, 0.8), (3.05, 0.6))]
    return rounds(s, *folds, (endless(low(tinted(r, s + 0.5, 3), 420)), 0.25), (low(rattle(r, 0.5, 24, 760) * swell_(0.5, 0.3), 1500), 0.5, 1.25), (low(caw(r, 0.34, 430, 1.0), 900), 0.42, 2.7), (air(s, (82.5, 0.8, 1), (98.0, 0.5, 2)), 0.07))


@aura("bottomwell", (2.4, 0.42, 0.25))
def _(r, s):
    """Drops that fall for a long time, into something that swallows."""
    drips = [(drop(r, f, 0.14, 1.7, 0.03), g, t) for f, g, t in ((620, 1.0, 0.3), (470, 0.85, 1.15), (780, 0.8, 1.36), (540, 1.0, 2.5), (410, 0.9, 3.4))]
    return rounds(s, *drips, (endless(bubbles(r, s + 0.5, 7, 150, 520)), 0.9), (endless(low(tinted(r, s + 0.5, 4), 240) * (0.7 + 0.3 * drift(r, s + 0.5, 0.8))), 0.45), (air(s, (49.0, 1, 1), (61.75, 0.6, 2), (98.0, 0.3, 1)), 0.12))


@aura("rimejaw", (1.0, 0.24, 0.65))
def _(r, s):
    """Frost grows over everything near it, and now and then it grinds its teeth."""
    return rounds(s, (endless(icing(r, s + 0.5, 17, 6600)), 1.0), (endless(gale(r, s + 0.5, 620, 0.6, 1.4, 2)), 0.45), *[(p[0], 0.5 * p[1], p[2]) for p in crunching(r, (1.35, 1.5, 3.3), 0.9)], (air(s, (73.5, 1, 1), (98.0, 0.7, 2), (147.0, 0.35, 1), (1174.75, 0.12, 3)), 0.09))


@aura("snuffwick", (1.3, 0.3, 0.3))
def _(r, s):
    """A flame with no light in it. Now and then a wick goes out somewhere."""
    x = s + 0.5
    flame = blackfire(r, x, 0.62 + 0.38 * np.clip(drift(r, x, 5), -1, 1), 230)
    return rounds(s, (endless(flame), 0.9), (puff(r, 0.5, 3000), 0.5, 1.2), (puff(r, 0.5, 3600), 0.4, 3.1), (air(s, (65.5, 1, 1), (78.0, 0.6, 2), (98.0, 0.45, 1)), 0.09))


@aura("blockquote", (0.5, 0.18, 0.5))
def _(r, s):
    """Blocks move from here to there. It counts them."""
    places_ = ((0.0, 0), (0.5, 3), (0.75, 1), (1.5, 4), (1.625, 2), (2.25, 5), (3.0, 0), (3.125, 3), (3.5, 1))
    steps = [(cube(r, GRID[k] * 0.75, 1.1), 0.9, t) for t, k in places_]
    hold = np.repeat(np.array([1, 0.55, 0.85, 0.35, 1, 0.7, 0.45, 0.8]), count(0.5))[: count(s)]
    hum = air(s, (55.0, 1, 0), (82.5, 0.6, 0), (110.0, 0.35, 0), (220.0, 0.1, 0)) * low(np.tile(hold, 3), 40)[count(s) : 2 * count(s)]
    return rounds(s, *steps, (hum, 0.12))


@aura("proofglare", (1.8, 0.34, 0.5), -30)
def _(r, s):
    """Many eyes, and you hear when they blink."""
    lids = [(lid(r, z), g, t) for z, g, t in ((0.8, 0.6, 0.6), (0.7, 0.45, 0.72), (1.1, 0.55, 2.35), (0.75, 0.4, 3.4))]
    return rounds(s, *lids, (air(s, (440.0, 0.16, 1), (443.25, 0.16, 2), (466.25, 0.13, 1), (469.0, 0.13, 3), (659.25, 0.05, 2)) * comes(s, 1.6, 2.6), 0.6), (air(s, (55.0, 0.16, 1), (58.25, 0.12, 1)), 0.6), (endless(band(white(r, s + 0.5), 900, 2)), 0.12))


@aura("lastword", (1.2, 0.28, 0.5))
def _(r, s):
    """It is never quite silent. If you listen, it stops at the word you need."""
    x = s + 0.5
    a = curve([(0, 0.8), (1.6, 1), (2.5, 0.9), (2.62, 0.05), (3.1, 0.05), (3.3, 0.8), (x, 0.8)], x)
    return rounds(s, (endless(whispers(r, x, 15, a, 1.0)), 1.6), (stitch(r, 392), 0.45, 2.75), (air(s, (87.25, 0.8, 1), (123.5, 0.5, 2)), 0.05))


# The great one walks beside its player for the whole fight. One step of each, light enough to be heard a thousand times.


def tread(name, make):
    @sound(f"{name}.step", 0.42, -18.5, 2, most=2, gap=0.08)
    def _(r, i):
        return room(mix(0.42, (thump(0.36, 150 - 12 * i, 44, 0.03, 0.05, 3), 0.8), *make(r, i)), 0.5, 0.18, 0.35)


tread("deadweight", lambda r, i: [(boom(r, 0.4, 140, 30, 0.07, 4, 1500), 0.9), (stone(r, 0.3, 3.4, 0.7), 0.7), (gravel(r, 0.36, 60, 0.1, 0.4) * gone(0.36), 0.6, 0.03)])
tread("halfpast", lambda r, i: [(wood(r, 300 + 40 * i, 0.2, 0.03, 1), 0.7), (tock(r, 640 - 160 * i, 0.8), 0.7, 0.07)])
tread("strikethrough", lambda r, i: [(clank(r, 1250 + 160 * i, 0.3, 0.16, 0.8), 0.22, 0.04), (slice_(r, 0.12, 2200, 5200, 0.3), 0.3, 0.02), (stone(r, 0.2, 1.4, 0.8), 0.6)])
tread("quillflock", lambda r, i: [(feather(r, 0.34, swell_(0.34, 0.3)), 0.8), (snap(r, 0.12, 2300 + 300 * i, 0.5), 0.35, 0.01), (snap(r, 0.12, 2700, 0.4), 0.3, 0.035)])
tread("bottomwell", lambda r, i: [(blob(r, 0.26, 420 - 60 * i, 80, 1.2), 0.9), (splash(r, 0.3, 0.7), 0.5, 0.01), (drop(r, 520, 0.1, 1.6, 0.02), 0.25, 0.24)])
tread("rimejaw", lambda r, i: [(p[0], 0.7 * p[1], p[2]) for p in crunching(r, (0, 0.05), 1.3)] + [(stone(r, 0.3, 2.6, 0.9), 0.5)])
tread("snuffwick", lambda r, i: [(sizzle(r, 0.34, curve([(0, 260), (0.34, 20)], 0.34)), 0.5, 0.02), (band(white(r, 0.3), 620, 1) * fall(0.3, 0.05), 0.5), (wood(r, 190 + 20 * i, 0.2, 0.04, 0.7), 0.4)])
tread("blockquote", lambda r, i: [(cube(r, GRID[i * 2] * 0.6, 1.9), 1.0), (cube(r, GRID[3 + i], 1.0), 0.4, 0.125)])
tread("proofglare", lambda r, i: [(cloth(r, 0.36, swell_(0.36, 0.3)), 0.8), (lid(r, 1.0), 0.28, 0.12), (stone(r, 0.2, 1.8, 0.4), 0.45)])
tread("lastword", lambda r, i: [(rustle(r, 0.3, 130, 0.8) * gone(0.3), 0.6), (whispers(r, 0.34, 14, gone(0.34)), 0.35, 0.06), (stone(r, 0.2, 1.6, 0.5), 0.5)])
