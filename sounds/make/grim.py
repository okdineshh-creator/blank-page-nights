"""The voices once more, for the serious world: men in heavy armour, bosses you would rather not meet, beasts with a chest.
Same names as in life.py, creatures.py, effects.py and fires.py. The older ones play while bpn-effects-5 is missing."""
import numpy as np

from devils import arc, deep, feather, fiend, hiss, shing
from dsp import *
from effects import sound
from life import speak
from loop import choir
from parts import *

TAU = 2 * np.pi
AGAIN = []


def again(name, *a, **k):
    AGAIN.append(name)
    return sound(name, *a, **k)


# ═════════════ the fight ═════════════


@again("hurt", 0.42, -17, 3, most=2, weight=3)
def _(r, i):
    """It goes through the armour and takes your breath."""
    s = 0.42
    breath = throat(r, curve([(0, 150 - 8 * i), (0.05, 128), (0.2, 88)], 0.2), 0.2, "ua", 1.3, 0.5, 0.9, 0.0) * curve([(0, 0), (0.01, 1), (0.2, 0, 1)], 0.2)
    return room(mix(s, (thump(0.36, 230 - 16 * i, 56, 0.03, 0.06, 4.4), 1.2), (slap(r, 0.12, 760, 0.018, 0.7), 1.4), (clank(r, 330 + 24 * i, 0.3, 0.08, 1), 0.4, 0.004), (breath, 0.5, 0.04)), 0.4, 0.16, 0.4)


@again("launch", 0.7, -16, 3, most=2, weight=2)
def _(r, i):
    """An uppercut: the ground lets go."""
    s = 0.7
    return room(mix(s, (thump(0.4, 210, 50, 0.03, 0.08, 4.6), 1.2), (slap(r, 0.12, 1150 - 80 * i, 0.012), 1.2), (stone(r, 0.4, 1.2), 0.6), (whoosh(r, 0.6, 170, 1900 + 120 * i, 640, 0.35, 0.9, 0.25, 0.9), 1.1, 0.03), (gravel(r, 0.6, 46, 0.06, 0.25), 0.45, 0.05)), 0.6, 0.2, 0.42)


@again("fall", 0.95, -20.5, 4, most=3)
def _(r, i):
    """A man in full armour goes down."""
    s = 0.95
    parts = [(clank(r, (280, 340, 252, 310)[(k + i) % 4] * (1 + 0.1 * k), 0.35, 0.09, 1), 0.55 - 0.1 * k, (0.02, 0.17, 0.31, 0.41)[k] + r.uniform(0, 0.02)) for k in range(4)]
    return room(mix(s, *parts, (thump(0.4, 160, 46, 0.03, 0.08, 3.6), 1.1, 0.015), (thump(0.26, 170, 56, 0.02, 0.04, 3), 0.6, 0.165), (dust(r, 0.6, 1700, 260, 0.1), 0.6, 0.04), (gravel(r, 0.6, 30, 0.05, 0.16), 0.3, 0.1)), 0.7, 0.2, 0.4)


@again("poof", 0.85, -21, 3, most=3)
def _(r, i):
    """What is left turns to ash and glowing dust."""
    s = 0.85
    a = curve([(0, 0), (0.05, 1), (0.3, 0.55), (s, 0, 1)], s)
    return room(mix(s, (whoosh(r, 0.7, 150, 900 - 70 * i, 230, 0.2, 0.8, 0.2, 1), 1.1), (low(white(r, s), curve([(0, 1500), (s, 300)], s, log=True), 0.7) * a, 0.6), (crackle(r, s, 70) * a, 0.55), (thump(0.4, 110, 42, 0.05, 0.09, 2.4), 0.7)), 0.8, 0.24, 0.35)


@again("spawn", 1.0, -21, 3, most=3)
def _(r, i):
    """Something stands up out of the ink, and it is wearing iron."""
    s = 1.0
    up = curve([(0, 0), (0.55, 1, 1.2), (0.7, 0.3), (s, 0)], s)
    return room(mix(s, (low(tinted(r, s, 3), curve([(0, 160), (0.6, 620), (s, 260)], s, log=True)) * up, 1.8), (whoosh(r, 0.75, 110, 760, 260, 0.75, 0.9, 0.1, 1), 0.8), (blob(r, 0.3, 300, 90, 1.2), 0.5, 0.05), (clank(r, 290 + 30 * i, 0.3, 0.08, 0.9), 0.5, 0.6), (clank(r, 410 + 25 * i, 0.2, 0.05, 0.8), 0.3, 0.71), (thump(0.3, 150, 52, 0.025, 0.05, 3), 0.8, 0.6)), 0.7, 0.22, 0.35)


# ═════════════ knights ═════════════


def helmet(r, x, freq=560):
    """The voice stays inside the iron for a moment."""
    s = len(x) / SR
    return x + 0.55 * band(x, freq, 7) + 0.4 * band(x, freq * 2.3, 8) + 0.12 * high(x, 2600)


@again("foe.shout", 0.55, -19.5, 6, most=2, gap=0.22)
def _(r, i):
    lines = [((0, 0.42, (131, 156, 98), "aao"),), ((0, 0.13, (110, 117), "u"), (0.15, 0.36, (147, 165, 104), "a")), ((0, 0.4, (104, 139, 87), "oa"),),
             ((0, 0.46, (123, 147, 131, 82), "eao"),), ((0, 0.15, (117, 110), "o"), (0.2, 0.32, (139, 147, 92), "oa")), ((0, 0.36, (156, 131, 87), "ea"),)]
    return room(helmet(r, speak(r, 0.55, 1.35 + 0.05 * (i % 3), 0.62, 0.45, *lines[i]), 520 + 40 * (i % 3)), 0.6, 0.2, 0.4)


@again("foe.hurt", 0.36, -20.5, 6, most=2, gap=0.16)
def _(r, i):
    lines = [(0, 0.24, (139, 87), "ua"), (0, 0.2, (117, 131, 82), "o"), (0, 0.26, (147, 92), "ao"), (0, 0.18, (110, 78), "u"), (0, 0.24, (131, 98), "eo"), (0, 0.22, (123, 73), "oa")]
    return room(mix(0.36, (helmet(r, speak(r, 0.36, 1.35, 0.6, 0.6, lines[i])), 0.8), (clank(r, 380 + 31 * i, 0.16, 0.035, 0.8), 0.2)), 0.4, 0.16, 0.4)


@again("foe.end", 1.15, -19.5, 5, most=2, gap=0.12)
def _(r, i):
    lines = [((0, 0.85, (131, 110, 58), "ao"),), ((0, 0.2, (117, 123), "u"), (0.24, 0.8, (123, 98, 52), "aou")), ((0, 0.95, (110, 139, 65), "eao"),), ((0, 0.7, (147, 73), "oa"),), ((0, 1.0, (104, 98, 49), "ou"),)]
    voice = helmet(r, speak(r, 1.15, 1.4, 0.55, 0.6, *lines[i], shake=0.02))
    return room(mix(1.15, (voice, 0.85), (clank(r, 300 + 22 * i, 0.4, 0.1, 0.9), 0.3, 0.55), (thump(0.4, 150, 48, 0.03, 0.07, 3), 0.7, 0.55)), 0.9, 0.24, 0.38)


@again("foe.rally", 2.1, -16, 2, most=1, weight=3)
def _(r, i):
    """Forty men answer one drum."""
    s = 2.1
    crowd = []
    for k in range(15):
        p, at, n = r.uniform(88, 185), r.uniform(0.32, 0.5), 1.15
        x = throat(r, curve([(0, p * 0.82), (0.2, p * 1.18, 1), (0.8, p), (n, p * 0.72)], n, log=True), n, "oa" if k % 3 else "ua", r.uniform(1.15, 1.5), 0.45, 0.35, 0.014)
        crowd.append((x * curve([(0, 0), (0.06, 1), (0.7, 0.85), (n, 0)], n), r.uniform(0.35, 0.6), at))
    drums = [(thump(0.5, 130, 46, 0.04, 0.12, 3.4), g, at) for at, g in ((0, 1), (0.17, 0.7), (0.34, 1.2))]
    shields = [(clank(r, r.uniform(210, 360), 0.4, 0.1, 1), 0.28, 0.34 + r.uniform(0, 0.03)) for _ in range(4)]
    return room(mix(s, *crowd, *drums, *shields), 1.8, 0.34, 0.38, 0.018, 7)


# ═════════════ bosses ═════════════


def lord(name, hello, goodbye, size, vowels, rough, breath, fifth, body, life=1.6, shake=0.004):
    """hello and goodbye: (seconds, [pitch line]). body(r, seconds, loudness curve) = what it is made of."""
    for word, (sec, line), loud in ((".voice", hello, -13.5), (".end", goodbye, -14)):

        def make(r, i, sec=sec, line=line, last=word == ".end"):
            a = curve([(0, 0), (0.1, 1), (sec * (0.4 if last else 0.62), 0.9), (sec, 0, 1)], sec)
            x = fiend(r, sec, line, a, size, vowels[::-1] if last else vowels, rough, breath, fifth, shake)
            return room(mix(sec, (x / (np.max(np.abs(x)) + 1e-9), 0.8), (body(r, sec, a), 1), (deep(r, sec, a), 0.5)), life, 0.3, 0.4, 0.016, 6)

        again(name + word, sec, loud, 1, most=1, weight=6)(make)


def war_drum(r, at, gain=1.0):
    return (thump(0.7, 125, 42, 0.045, 0.16, 3.6), gain, at)


lord("dob", (1.9, [(0, 73), (0.4, 98, 1), (1.2, 92), (1.9, 58)]), (2.2, [(0, 110), (0.8, 82), (2.2, 41)]), 1.5, "oaao", 0.85, 0.45, 1.498,
     lambda r, s, a: mix(s, war_drum(r, 0, 0.7), war_drum(r, 0.24, 0.6), war_drum(r, 0.48, 0.85), *[(slap(r, 0.2, 900, 0.03), 1.1, at) for at in (0, 0.24, 0.48)], (roar(r, s, 420, 1.5, a), 0.5)))
lord("crackbell", (2.1, [(0, 62), (0.5, 87, 1), (1.4, 78), (2.1, 49)]), (2.6, [(0, 98), (0.9, 73), (2.6, 37)]), 2.1, "oaeo", 0.95, 0.35, 1.414,
     lambda r, s, a: bell(r, 73.4, s, 3.0, 0.5) * 0.7 + bell(r, 77.8, s, 2.4, 0.3) * 0.45, 2.6)
lord("edgewise", (1.5, [(0, 117), (0.3, 131), (0.9, 110), (1.5, 87)]), (2.0, [(0, 165), (0.7, 110), (2.0, 62)]), 1.25, "ieoe", 0.45, 1.3, 1.26,
     lambda r, s, a: mix(s, (slice_(r, 0.4, 1300, 6400, 0.3), 0.6, 0.02), (slice_(r, 0.3, 1700, 7400, 0.3), 0.5, 0.45), (rustle(r, s, 260) * a, 0.35)), 1.3)
lord("grandmotherCrease", (2.0, [(0, 147), (0.5, 175, 1), (1.3, 156), (2.0, 104)]), (2.4, [(0, 196), (0.8, 147), (2.4, 69)]), 1.2, "uoea", 0.75, 0.8, 1.189,
     lambda r, s, a: rustle(r, s, 520, 0.8) * a * 0.7 + band(saw(curve([(0, 28), (s, 40)], s) * (1 + 0.3 * drift(r, s, 11))), 880, 2) * a * 0.25, 1.8, 0.02)
lord("puffCullet", (1.9, [(0, 82), (0.5, 104, 1), (1.3, 98), (1.9, 65)]), (2.2, [(0, 123), (0.8, 82), (2.2, 46)]), 1.75, "uoua", 0.55, 0.9, 1.335,
     lambda r, s, a: roar(r, s, 220, 1.2, a) * 0.6 + modes(s, np.array([174.6, 263, 392, 588]), np.array([1.8, 1.3, 0.9, 0.6]), np.array([0.5, 0.4, 0.25, 0.15]), r) * 0.5)
lord("kilnjaw", (2.3, [(0, 41), (0.5, 62, 1), (1.5, 55), (2.3, 33)]), (2.7, [(0, 73), (0.9, 49), (2.7, 28)]), 2.6, "oaou", 1.0, 0.4, 1.498,
     lambda r, s, a: roar(r, s, 200, 1.4, a) * 0.9 + crackle(r, s, 80) * a * 0.45 + mix(s, (clank(r, 92, 1.4, 0.8, 0.8), 0.4, 0.05)), 2.0)
lord("chainSal", (1.8, [(0, 87), (0.35, 123, 1), (1.1, 110), (1.8, 69)]), (2.1, [(0, 139), (0.7, 92), (2.1, 46)]), 1.6, "aeao", 0.95, 0.45, 1.335,
     lambda r, s, a: scatter(r, s, curve([(0, 40), (0.6, 24), (s, 8)], s), lambda r, _: clank(r, r.uniform(420, 1300), 0.2, 0.09, 0.9) * 0.45))
lord("tidewright", (2.4, [(0, 55), (0.6, 78, 1), (1.6, 69), (2.4, 44)]), (2.8, [(0, 87), (1.0, 62), (2.8, 33)]), 2.2, "uoao", 0.65, 0.4, 1.498,
     lambda r, s, a: surge(r, s, a, 1.1) * 0.9 + choir(r, s, ["D3", "A3"], "uo", 0.4, 1.35) * 0.5, 2.4)
lord("weathervaneRook", (1.6, [(0, 156), (0.25, 220, 1), (0.9, 196), (1.6, 123)]), (2.0, [(0, 262), (0.6, 175), (2.0, 82)]), 1.2, "aeae", 1.0, 0.7, 1.26,
     lambda r, s, a: band(saw(curve([(0, 310), (s * 0.4, 415), (s, 262)], s) * (1 + 0.05 * drift(r, s, 40))), 2100, 3) * a * 0.3 + gale(r, s, 520, 2, 1) * a * 0.6)
lord("kiteDuke", (2.0, [(0, 98), (0.5, 139, 1), (1.3, 131), (2.0, 82)]), (2.4, [(0, 165), (0.9, 110), (2.4, 55)]), 1.5, "oaea", 0.5, 0.35, 1.498,
     lambda r, s, a: thunder(r, s, 0.7) * 0.8 + mix(s, (pluck(r, 73.4, 1.6, 1.8, 0.9, 0.08), 0.6, 0.1)) + gale(r, s, 480, 2.2, 1) * a * 0.4, 2.0)
lord("rimeSkater", (1.7, [(0, 175), (0.4, 220, 1), (1.0, 208), (1.7, 147)]), (2.1, [(0, 262), (0.8, 185), (2.1, 98)]), 1.15, "ueoe", 0.3, 0.9, 1.26,
     lambda r, s, a: band(white(r, s), curve([(0, 2600), (0.5, 4600), (s, 3000)], s, log=True), 1.6) * a * 0.4 + icing(r, s, 40) * 0.4)
lord("ladyFrostpane", (2.4, [(0, 196), (0.6, 247, 1), (1.6, 233), (2.4, 175)]), (3.0, [(0, 311), (1.0, 233), (3.0, 110)]), 1.12, "uoau", 0.12, 0.4, 1.189,
     lambda r, s, a: modes(s, np.array([1, 1.5, 2.02, 3]) * 440, 2.2, [0.25, 0.2, 0.15, 0.1], r) + icing(r, s, 46) * 0.35 + choir(r, s, ["F#3", "C#4"], "uu", 0.5, 1.2) * 0.45, 3.0, 0.008)


# ═════════════ beasts of the wild ═════════════


def beast(name, cry, roar_, size, vowels, rough, breath, fifth, body, life=1.4, shake=0.008):
    for word, (sec, line), loud, weight in ((".cry", cry, -16.5, 3), (".roar", roar_, -11.5, 7)):

        def make(r, i, sec=sec, line=line, big=word == ".roar"):
            a = curve([(0, 0), (min(0.12, sec * 0.12), 1), (sec * 0.6, 0.9), (sec, 0, 1)], sec)
            x = fiend(r, sec, line, a, size * (1.12 if big else 1), vowels, rough, breath, fifth, shake)
            extra = ((boom(r, 1.3, 150, 34, 0.2, 4.2, 2600), 0.6),) if big else ()
            return room(mix(sec, (x / (np.max(np.abs(x)) + 1e-9), 0.8), (body(r, sec, a), 1), (deep(r, sec, a), 0.6 if big else 0.3), *extra), life * (1.4 if big else 1), 0.32 if big else 0.26, 0.4, 0.016, 7)

        again(name + word, sec, loud, 1, most=1, weight=weight)(make)


beast("amberhorn", (1.4, [(0, 87), (0.35, 175, 1), (0.8, 233, 1), (1.4, 123, 1)]), (2.6, [(0, 65), (0.45, 131, 1), (1.3, 247, 1), (1.8, 220), (2.6, 82, 1)]), 1.8, "uoae", 0.55, 0.35, 1.498,
      lambda r, s, a: gravel(r, s, 34) * 0.35 + band(saw(curve([(0, 24), (s, 34)], s) * (1 + 0.3 * drift(r, s, 11))), 640, 2) * a * 0.35, 1.8)
beast("smokestack", (1.1, [(0, 58), (0.25, 87, 1), (1.1, 46, 1)]), (2.4, [(0, 44), (0.5, 73, 1), (1.6, 65), (2.4, 36, 1)]), 2.2, "oao", 1.0, 0.5, 1.414,
      lambda r, s, a: roar(r, s, 230, 1.3, a) * 0.8 + mix(s, *[(clank(r, 240 + 30 * k, 0.24, 0.06, 1), 0.4, 0.08 * k) for k in range(4)]))
beast("candlehorn", (1.4, [(0, 131), (0.4, 196, 1), (1.4, 147, 1)]), (2.6, [(0, 98), (0.6, 196, 1), (1.6, 262, 1), (2.6, 131, 1)]), 1.55, "uoae", 0.4, 0.4, 1.189,
      lambda r, s, a: roar(r, s, 270, 1.1, a) * 0.5 + choir(r, s, ["A3", "E4"], "ua", 0.4, 1.2) * 0.45 + crackle(r, s, 60) * a * 0.35, 2.0)
beast("puddle", (1.5, [(0, 98), (0.5, 196, 1), (1.5, 131, 1)]), (2.9, [(0, 55), (0.8, 110, 1), (1.6, 92), (2.2, 165, 1), (2.9, 62, 1)]), 2.2, "uoua", 0.35, 0.2, 1.498,
      lambda r, s, a: surge(r, s, a, 1.0) * 0.6 + bubbles(r, s, 34, 160, 700) * 0.35, 2.6, 0.014)
beast("porthole", (1.2, [(0, 65), (0.3, 98, 1), (0.7, 69), (1.2, 82)]), (2.6, [(0, 44), (0.6, 78, 1), (1.2, 55), (1.8, 87), (2.6, 37)]), 2.1, "uouo", 0.8, 0.3, 1.26,
      lambda r, s, a: bubbles(r, s, 60, 140, 600) * 0.5 + bell(r, 87, s, 2.4, 0.3) * 0.35 + surge(r, s, a) * 0.4, 2.0, 0.02)
beast("ribbonray", (1.3, [(0, 196), (0.4, 330, 1), (0.8, 262), (1.3, 392, 1)]), (2.5, [(0, 131), (0.7, 262, 1), (1.4, 220), (2.0, 370, 1), (2.5, 233)]), 1.3, "uiao", 0.35, 0.8, 1.335,
      lambda r, s, a: gale(r, s, 560, 2, 1.4) * a * 0.9 + whoosh(r, s, 260, 1500, 500, 0.4, 0.9, 0.2, 0.9) * 0.5, 1.8)
beast("stormtrunk", (1.5, [(0, 110), (0.25, 208, 1), (0.9, 233), (1.5, 131, 1)]), (2.9, [(0, 73), (0.4, 165, 1), (1.3, 220, 1), (1.9, 196), (2.9, 58, 1)]), 2.0, "oaeo", 1.0, 0.45, 1.26,
      lambda r, s, a: thunder(r, s, 0.9) * 0.9 + sizzle(r, s, 60) * a * 0.3, 2.0, 0.018)
beast("stillwing", (1.6, [(0, 196), (0.5, 208), (0.6, 294, 1), (1.6, 262)]), (2.9, [(0, 131), (0.9, 139), (1.05, 233, 1), (2.0, 294, 1), (2.9, 175, 1)]), 1.4, "oaua", 0.35, 0.45, 1.189,
      lambda r, s, a: modes(s, np.array([1, 1.5, 2.02, 3]) * 294, 2.4, [0.3, 0.25, 0.2, 0.12], r) + icing(r, s, 40) * 0.35 + feather(r, s, a, 1.2) * 0.3, 2.6)
beast("droptooth", (1.0, [(0, 233), (0.14, 349, 1), (1.0, 165, 1)]), (2.4, [(0, 87), (0.25, 262, 1), (1.1, 208), (2.4, 65, 1)]), 1.35, "aeo", 1.0, 0.7, 1.414,
      lambda r, s, a: hiss(r, s, a, 3000) * 0.4 + icing(r, s, curve([(0, 40), (s * 0.5, 100), (s, 10)], s)) * 0.4 + mix(s, (snap(r, 0.3, 900, 2), 0.7)))


# ═════════════ the Ember Hound, grown up ═════════════


def bay(r, sec, pitch, size=1.55):
    f = curve([(0, pitch * 0.8), (0.04, pitch * 1.55, 1), (0.12, pitch * 1.3), (sec, pitch * 0.62, 1)], sec, log=True)
    a = curve([(0, 0), (0.01, 1), (0.13, 0.85), (min(sec, 0.32), 0, 1), (sec, 0)], sec)
    return (throat(r, f, sec, "oae", size, 0.9, 0.5, 0.0) + 0.6 * throat(r, f * 0.5, sec, "oao", size * 1.3, 1.0, 0.4, 0.0)) * a


@again("emberhound.cry", 1.1, -17, 2, most=2, gap=0.3)
def _(r, i):
    s = 1.1
    return room(mix(s, (bay(r, 0.42, 138 + 12 * i), 1), (bay(r, 0.46, 124 + 12 * i), 0.95, 0.34), (roar(r, s, 250, 1.2, arc(s)), 0.35), (crackle(r, s, 60) * fall(s, 0.4), 0.4)), 1.0, 0.25, 0.42)


@again("emberhound.roar", 2.7, -12, 1, most=1, weight=6)
def _(r, i):
    s = 2.7
    a = curve([(0, 0), (0.12, 1), (1.6, 0.95), (s, 0, 1)], s)
    f = curve([(0, 110), (0.35, 220, 1), (1.1, 262), (1.8, 233), (s, 131, 1)], s, log=True)
    return room(mix(s, (fiend(r, s, [(0, 58), (0.3, 98, 1), (1.4, 87), (s, 49, 1)], a, 1.8, "oaeo", 1.0, 0.45, 1.335), 1), (throat(r, f, s, "uoau", 1.3, 0.4, 0.25, 0.012) * a, 0.6), (roar(r, s, 260, 1.7, a), 0.9), (crackle(r, s, 110) * a, 0.6), (boom(r, 1.3, 160, 35, 0.2, 4.4, 3200), 0.6)), 1.9, 0.3, 0.42, 0.016, 7)


@again("emberhound.growl", 1.2, -20, 2, most=1, gap=0.6)
def _(r, i):
    s = 1.2
    a = arc(s, 0.15, 0.7, 0.8)
    return mix(s, (throat(r, curve([(0, 52 + 5 * i), (0.4, 65 + 5 * i), (s, 49)], s), s, "uoe", 1.7, 1.0, 0.5, 0.0) * a, 1), (roar(r, s, 200, 0.9, a), 0.35), (crackle(r, s, 40) * a, 0.4))


@again("emberhound.bark", 0.8, -13.5, 3, most=3, gap=0.05, weight=3)
def _(r, i):
    s = 0.8
    return room(mix(s, (bay(r, 0.44, (147, 165, 131)[i]), 1.1), (thump(0.4, 190, 52, 0.03, 0.08, 4), 1, 0.02), (roar(r, s, 330, 1.7, curve([(0, 0), (0.03, 1), (s, 0, 2)], s)), 1, 0.02), (crackle(r, s, 120) * fall(s, 0.2), 0.5, 0.03)), 0.9, 0.23, 0.45)


@again("emberhound.run", 0.7, -19, 2, most=2)
def _(r, i):
    s = 0.7
    paws = [(mix(0.2, (thump(0.2, 170 - 8 * (k % 3), 60, 0.018, 0.035, 3), 1), (stone(r, 0.16, 0.6), 0.45), (roar(r, 0.2, 420, 1.4, fall(0.2, 0.05)), 0.35)), 0.8 if k % 2 else 1, t + r.uniform(0, 0.01)) for k, t in enumerate((0.0, 0.08, 0.22, 0.3, 0.44, 0.52))]
    return room(mix(s, *paws, (crackle(r, s, 80), 0.4)), 0.4, 0.14, 0.4)
