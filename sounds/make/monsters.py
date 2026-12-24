"""The eight beasts of the stone world, F to SS: Ember Hound (its chain), Tollwing, Cairnhorn, Shardtail, Drownlight,
Hollow Stag, Gatewarden, Duskwyrm. Each has cry, roar, growl, step and the sounds of its own attacks."""
import numpy as np

from devils import arc, deep, feather, fiend, hiss, shing
from dsp import *
from effects import horns, sound
from fires import tear
from ice import ice
from loop import choir, crash, drum, strings
from parts import *
from tide import under

TAU = 2 * np.pi


def voices(name, cry, roar_, growl, loud=(-16.5, -11.5, -20.5), life=1.6):
    """cry, roar_, growl: (seconds, function(r, i, seconds, loudness curve))."""
    for word, (sec, make), level_, takes, play in (
        ("cry", cry, loud[0], 2, {"most": 1, "weight": 3}),
        ("roar", roar_, loud[1], 1, {"most": 1, "weight": 7}),
        ("growl", growl, loud[2], 2, {"most": 1}),
    ):

        def one(r, i, sec=sec, make=make, word=word):
            a = arc(sec, 0.06 if word == "roar" else 0.12, 0.6)
            return room(make(r, i, sec, a), life * (1.3 if word == "roar" else 0.8), 0.31 if word == "roar" else 0.24, 0.45, 0.016, 5 + i)

        sound(f"{name}.{word}", sec, level_, takes, **play)(one)


# ═════════════ Ember Hound: a broken chain ═════════════


@sound("emberhound.chain", 0.9, -19.5, 2, most=1)
def _(r, i):
    s = 0.9
    links = [(clank(r, r.uniform(520, 1150), 0.22, 0.07, 0.9), r.uniform(0.3, 0.7), 0.05 + 0.062 * k + r.uniform(0, 0.03)) for k in range(11)]
    return room(mix(s, *links, (gravel(r, s, 45, 0.05, 0.2) * curve([(0, 1), (s, 0)], s), 0.5), (band(white(r, s), 2100, 2) * curve([(0, 0), (0.1, 1), (s, 0)], s), 0.25)), 0.7, 0.22, 0.5)


# ═════════════ Tollwing: a bat with a cracked bell for a body ═════════════


def cracked(r, freq, sec, life=2.2, hard=0.6):
    """A bell with a crack in it: two notes that fight, and an edge that rattles."""
    x = bell(r, freq, sec, life, hard) + 0.75 * bell(r, freq * 1.068, sec, life * 0.7, hard * 0.5)
    return x + 0.45 * band(white(r, sec), 2300, 3) * fall(sec, 0.13) * (0.5 + 0.5 * np.sign(np.sin(TAU * 43 * clock(sec))))


def shriek(r, sec, top, a):
    f = curve([(0, top * 0.66), (0.07, top, 1), (sec * 0.6, top * 0.93), (sec, top * 0.55)], sec, log=True) * (1 + 0.025 * np.sin(TAU * 31 * clock(sec)))
    return (throat(r, f, sec, "iei", 0.85, 0.9, 0.5, 0.01) + 0.6 * throat(r, f * 0.5, sec, "ea", 1.3, 1, 0.4) + 0.4 * band(white(r, sec), f * 3, 6)) * a


voices("tollwing",
       (1.1, lambda r, i, s, a: mix(s, (shriek(r, s, 880 + 90 * i, a), 0.8), (cracked(r, 146.8, s, 1.4, 0.3), 0.5, 0.02))),
       (2.6, lambda r, i, s, a: mix(s, (shriek(r, 1.9, 740, arc(1.9, 0.05, 0.6)), 0.8), (cracked(r, 98, s, 3.0, 0.8), 1.0), (fiend(r, 2.0, [(0, 82), (0.3, 123), (2.0, 55)], arc(2.0, 0.08, 0.5), 1.7, "aea", 1, 0.5, 1.414), 0.7))),
       (1.1, lambda r, i, s, a: mix(s, (fiend(r, s, [(0, 98 + 8 * i), (0.5, 87), (s, 78)], a, 1.5, "ueu", 1, 0.5, 1.414), 1), (bell(r, 196, s, 0.9, 0.1), 0.25))))


@sound("tollwing.step", 0.3, -25, 2, most=2)
def _(r, i):
    return mix(0.3, (flap(r, 0.2, 520 + 60 * i), 0.9), (bell(r, 392, 0.3, 0.3, 0.1), 0.18), (slap(r, 0.05, 1500, 0.005), 0.4))


@sound("tollwing.wings", 1.0, -18, 2, most=1)
def _(r, i):
    s = 1.0
    beats = [(whoosh(r, 0.34, 150, 780 + 60 * i, 260, 0.35, 0.9, 0.15, 0.9), 1.0 - 0.1 * k, 0.02 + 0.3 * k) for k in range(3)]
    return room(mix(s, *beats, *[(flap(r, 0.16, 430), 0.5, 0.06 + 0.3 * k) for k in range(3)], (cracked(r, 196, s, 0.8, 0.1), 0.22)), 0.7, 0.2, 0.4)


@sound("tollwing.toll", 2.6, -12.5, 2, most=1, weight=5)
def _(r, i):
    """One blow on the cracked bell."""
    s = 2.6
    return room(mix(s, (cracked(r, 110 * (1 + 0.06 * i), s, 3.4, 1.0), 0.8), (cracked(r, 233 * (1 + 0.06 * i), s, 2.2, 1.0), 0.6), (thump(0.5, 190, 46, 0.03, 0.1, 4), 0.7), (slap(r, 0.1, 1300, 0.01), 0.9), (deep(r, s, fall(s, 0.4), 130), 0.35)), 2.2, 0.3, 0.45, 0.016, 6)


@sound("tollwing.screech", 1.3, -14, 2, most=1, weight=3)
def _(r, i):
    s = 1.3
    a = curve([(0, 0), (0.04, 1), (0.9, 0.85), (s, 0)], s) * (0.62 + 0.38 * np.sin(TAU * 23 * clock(s)))
    return room(mix(s, (shriek(r, s, 1046 + 80 * i, a), 1), (whoosh(r, s, 700, 2900, 1500, 0.3, 1.2, 0.3), 0.6), (cracked(r, 233, s, 0.9, 0.2), 0.3)), 1.2, 0.27, 0.6)


@sound("tollwing.ring", 1.5, -14.5, 2, most=1, weight=3)
def _(r, i):
    """A circle of sound that runs outward."""
    s = 1.5
    t = clock(s)
    wave = band(white(r, s), curve([(0, 2600), (s, 320)], s, log=True), 2.2) * curve([(0, 1), (s, 0, 1)], s) * (0.6 + 0.4 * np.sin(TAU * curve([(0, 26), (s, 9)], s) * t))
    return room(mix(s, (cracked(r, 130.8 * (1 + 0.12 * i), s, 1.8, 0.7), 0.9), (wave, 1.2), (thump(0.4, 170, 50, 0.03, 0.08, 3.6), 0.9)), 1.6, 0.3, 0.5)


@sound("tollwing.knell", 4.4, -10.5, 1, most=1, weight=9)
def _(r, i):
    """Three tolls that come closer, a held breath, then the sky is a bell. Hits at 1.2 s."""
    s, hit = 4.4, 1.2
    near = [(cracked(r, 98, 1.0, 1.0, 0.4) * 0.5, 0.5 + 0.2 * k, at) for k, at in enumerate((0, 0.4, 0.76))]
    big = [(cracked(r, 65.4, s - hit, 5.0, 1.2), 1.2, hit), (cracked(r, 130.8, s - hit, 3.0, 0.8), 0.6, hit), (boom(r, s - hit, 170, 32, 0.34, 4.4, 5200), 1.2, hit), (shriek(r, 1.6, 830, arc(1.6, 0.04, 0.5)), 0.45, hit)]
    return room(mix(s, *near, (turned(dust(r, 0.44, 5000, 500, 0.12)), 0.5, hit - 0.44), *big, (choir(r, 3.0, ["C3", "Db3", "G3"], "oa", 0.04, 1.3), 0.6, hit)), 2.8, 0.33, 0.45, 0.02, 10)


# ═════════════ Cairnhorn: a ram of black stone ═════════════


def hoof(r, k, hard=1.0):
    return mix(0.34, (thump(0.26, 190 - 12 * (k % 3), 60, 0.024, 0.04, 4), 0.8), (slap(r, 0.08, 780, 0.012, 0.8), 0.9), (stone(r, 0.24, 0.9 * hard), 0.8), (gravel(r, 0.3, 34, 0.05, 0.2), 0.4))


def bellow(r, s, a, base, size=1.8):
    """A ram as big as a cart: nasal, broken by its own breath."""
    f = curve([(0, base * 0.85), (0.12, base * 1.2, 1), (s * 0.55, base), (s, base * 0.66)], s, log=True)
    shake = 0.68 + 0.32 * np.sign(np.sin(TAU * 9.5 * clock(s))) * curve([(0, 0), (0.25, 1), (s, 1)], s)
    return fiend(r, s, [(0, base * 0.85), (0.12, base * 1.2, 1), (s * 0.55, base), (s, base * 0.66)], a * shake, size, "aeae", 1.0, 0.45, 1.335) + 0.5 * band(saw(f), 1150, 5) * a * shake


voices("cairnhorn",
       (1.3, lambda r, i, s, a: mix(s, (bellow(r, s, a, 104 + 8 * i, 1.6), 1), (gravel(r, s, 40, 0.06, 0.25) * a, 0.5))),
       (2.7, lambda r, i, s, a: mix(s, (bellow(r, s, a, 73, 2.1), 1), (stone(r, 1.0, 3.0), 0.8), (gravel(r, s, curve([(0, 110), (s, 6, 1)], s), 0.1, 0.6) * a, 0.7), (deep(r, s, a), 1))),
       (1.2, lambda r, i, s, a: mix(s, (fiend(r, s, [(0, 65 + 5 * i), (0.5, 58), (s, 52)], a, 2.0, "uou", 1, 0.6, 1.335), 1), (gravel(r, s, 60, 0.05, 0.3) * a, 0.7))))


@sound("cairnhorn.step", 0.34, -22, 3, most=3)
def _(r, i):
    return hoof(r, i)


@sound("cairnhorn.charge", 1.7, -14, 1, most=1, weight=4)
def _(r, i):
    s = 1.7
    at, feet, k = 0.0, [], 0
    while at < 1.35:
        feet.append((hoof(r, k, 1.2), 0.5 + 0.38 * at / 1.35, at))
        at += (0.17 - 0.075 * at / 1.35) * (0.62 if k % 2 else 1.3)
        k += 1
    rush = curve([(0, 0), (1.4, 1, -1), (s, 0)], s)
    return room(mix(s, *feet, (low(tinted(r, s, 4), curve([(0, 120), (1.4, 320), (s, 160)], s)) * rush, 2.0), (gravel(r, s, 120, 0.06, 0.4) * rush, 0.8)), 0.8, 0.2, 0.35)


@sound("cairnhorn.ram", 1.5, -11.5, 2, most=1, weight=6)
def _(r, i):
    """Forehead first."""
    s = 1.5
    return room(mix(s, (boom(r, s, 210 - 14 * i, 38, 0.17, 4.8, 4200), 1.2), (stone(r, 0.9, 3.4), 1.1), (snap(r, 0.4, 900, 1.6), 0.8), (gravel(r, s, curve([(0, 130), (s, 4, 1)], s), 0.15, 0.9) * fall(s, 0.35), 0.8)), 1.2, 0.26, 0.38, 0.014, 5)


@sound("cairnhorn.stones", 1.9, -13, 1, most=1, weight=5)
def _(r, i):
    """Five standing stones shoot out of the ground, one behind the other."""
    s = 1.9
    up = []
    for k in range(5):
        up += [(whoosh(r, 0.2, 140, 620, 300, 0.7, 0.9, 0.1, 0.9), 0.5, 0.22 * k), (boom(r, 0.7, 180 - 12 * k, 42, 0.1, 4.2, 2600), 0.75 + 0.07 * k, 0.12 + 0.22 * k), (stone(r, 0.5, 1.8 + 0.3 * k), 0.8, 0.12 + 0.22 * k)]
    return room(mix(s, *up, (gravel(r, s, 90, 0.08, 0.6) * curve([(0, 0.3), (1.0, 1), (s, 0)], s), 0.7)), 1.2, 0.24, 0.36)


@sound("cairnhorn.quake", 4.4, -10, 1, most=1, weight=9)
def _(r, i):
    """It rears up, and the whole hill comes down with it. Hits at 1.0 s."""
    s, hit = 4.4, 1.0
    n = s - hit
    return room(mix(s, (bellow(r, 0.95, arc(0.95, 0.35, 0.8), 87, 1.7), 0.2), (rising(r, 0.95, 50, 150, 0.4), 0.25), (boom(r, n, 180, 27, 0.44, 5, 5200), 1.4, hit), (stone(r, 1.6, 5.0), 1.1, hit), (snap(r, 0.6, 620, 2.2), 0.8, hit),
                    *[(boom(r, 1.0, 130, 38, 0.16, 3.6, 2200), 0.5 - 0.07 * k, hit + at) for k, at in enumerate((0.42, 0.8, 1.3, 1.9))], (gravel(r, n, curve([(0, 220), (1.0, 120), (n, 5, 1)], n), 0.2, 1.4) * fall(n, 0.9), 1.0, hit), (deep(r, n, fall(n, 0.9), 80), 1.6, hit)), 2.4, 0.28, 0.35, 0.02, 9)


# ═════════════ Shardtail: a giant scorpion of glass ═════════════


def feet_of_glass(r, sec, rate, a):
    return scatter(r, sec, rate, lambda r, _: glass(r, r.uniform(1500, 3400), 0.09, 0.05, 0.9) * r.uniform(0.3, 1)) * a


def grate(r, sec, a, freq):
    """Glass dragged over glass."""
    f = freq * (1 + 0.16 * drift(r, sec, 11))
    return (band(saw(f), f * 2, 4) + 0.7 * band(white(r, sec), f * 3.1, 7) + 0.4 * sine(f * 2.76)) * a * (0.55 + 0.45 * np.sin(TAU * 37 * clock(sec)))


voices("shardtail",
       (1.0, lambda r, i, s, a: mix(s, (grate(r, s, a, 620 + 70 * i), 0.7), (fiend(r, s, [(0, 156), (0.2, 233), (s, 110)], a, 1.3, "iea", 1, 0.6, 1.414), 0.8), (feet_of_glass(r, s, 40, a), 0.4))),
       (2.6, lambda r, i, s, a: mix(s, (grate(r, s, a, 440), 0.6), (fiend(r, s, [(0, 73), (0.3, 131), (1.4, 104), (s, 52)], a, 1.8, "aeia", 1, 0.55, 1.414), 1), (shards(r, s, curve([(0, 70), (s, 6)], s)), 0.5), (deep(r, s, a), 0.8))),
       (1.2, lambda r, i, s, a: mix(s, (scatter(r, s, 34, lambda r, _: wood(r, r.uniform(700, 1300), 0.05, 0.018, 1)) * a, 0.9), (fiend(r, s, [(0, 92), (s, 73)], a, 1.6, "ieu", 1, 0.6, 1.414), 0.6), (hiss(r, s, a, 3600), 0.4))),
       life=1.3)


@sound("shardtail.step", 0.26, -24, 3, most=3)
def _(r, i):
    return mix(0.26, *[(glass(r, 1500 + 420 * k + 90 * i, 0.12, 0.05, 0.9), 0.6, 0.035 * k) for k in range(3)], (thump(0.16, 150, 62, 0.02, 0.03, 2.6), 0.6))


@sound("shardtail.skitter", 1.2, -19, 2, most=1)
def _(r, i):
    s = 1.2
    a = curve([(0, 0), (0.1, 1), (0.9, 0.9), (s, 0)], s)
    return room(mix(s, (feet_of_glass(r, s, 34, a), 1), (scatter(r, s, 26, lambda r, _: thump(0.08, 200, 80, 0.015, 0.016, 2.6)) * a, 0.7), (gravel(r, s, 40, 0.04, 0.16) * a, 0.4)), 0.6, 0.18, 0.5)


@sound("shardtail.claw", 0.6, -15, 2, most=2, weight=2)
def _(r, i):
    s = 0.6
    return room(mix(s, (whoosh(r, 0.2, 900, 3800, 1600, 0.6, 1.2, 0.3), 0.6), (snap(r, 0.3, 1500 + 120 * i, 0.9), 1, 0.11), (glass(r, 980 + 80 * i, 0.45, 0.24, 1), 0.7, 0.11), (thump(0.3, 240, 74, 0.02, 0.04, 4), 0.8, 0.11), (shards(r, 0.4, 50), 0.4, 0.13)), 0.6, 0.2, 0.55)


@sound("shardtail.sting", 1.0, -13.5, 2, most=1, weight=4)
def _(r, i):
    """The tail comes down: a spear of glass."""
    s = 1.0
    return room(mix(s, (whoosh(r, 0.28, 400, 3600, 5200, 0.9, 1.2, 0.3), 0.9), (shing(r, 1320 + 110 * i, 0.7), 0.7, 0.2), (boom(r, 0.7, 230, 52, 0.09, 4.4, 5200), 1, 0.24), (shatter(r, 0.7, 0.9), 0.7, 0.25)), 0.9, 0.24, 0.55)


@sound("shardtail.shards", 1.2, -15, 2, most=1, weight=3)
def _(r, i):
    """A volley: five long splinters and what they break."""
    s = 1.2
    shots = [(whoosh(r, 0.2, 1500, 5200, 2600, 0.4, 1.4, 0.4), 0.7, 0.07 * k) for k in range(6)]
    return room(mix(s, *shots, *[(glass(r, 1350 * (1 + 0.13 * k), 0.4, 0.2, 1), 0.5, 0.16 + 0.07 * k) for k in range(6)], (shards(r, 0.9, curve([(0, 90), (0.9, 8)], 0.9)), 0.6, 0.2)), 0.9, 0.24, 0.65)


@sound("shardtail.prism", 4.2, -10.5, 1, most=1, weight=9)
def _(r, i):
    """All light goes into the tail, and comes back as a thousand blades. Hits at 1.3 s."""
    s, hit = 4.2, 1.3
    n = s - hit
    tones = [(sine(note(x), hit) * curve([(0, 0), (hit, 1, -1.5)], hit), 0.14, 0) for x in ("D5", "Ab5", "D6", "F6", "Ab6")]
    rain = shards(r, n, curve([(0, 160), (0.6, 80), (n, 4, 1)], n), 1300, 7800, 0.35)
    return room(mix(s, *tones, (grate(r, hit, curve([(0, 0), (hit, 1, -1)], hit), 520), 0.35), (icing(r, hit, curve([(0, 10), (hit, 120)], hit), 5600), 0.6), (boom(r, n, 200, 34, 0.3, 4.4, 8000), 1.2, hit), (shatter(r, 2.2, 2.4), 1.0, hit), (rain, 0.7, hit + 0.06),
                    (choir(r, n, ["D3", "Ab3", "D4", "F4"], "ia", 0.05, 1.1), 0.6, hit), (shing(r, 880, 1.6, 0.8), 0.5, hit)), 2.4, 0.32, 0.6, 0.018, 8)


# ═════════════ Drownlight: a hunter from the deep that swims through the air ═════════════


def whale(r, s, a, base, size=2.2):
    f = curve([(0, base * 0.8), (s * 0.3, base * 1.35), (s * 0.6, base * 1.1), (s, base * 0.6)], s, log=True) * (1 + 0.012 * np.sin(TAU * 4.3 * clock(s)))
    return (throat(r, f, s, "uoau", size, 0.45, 0.2, 0.01) + 0.55 * sine(f * 2) + 0.4 * band(saw(f), 780, 4) + 0.5 * throat(r, f * 1.498, s, "uou", size * 0.7, 0.3, 0.2)) * a


voices("drownlight",
       (1.6, lambda r, i, s, a: mix(s, (whale(r, s, a, 139 + 12 * i), 1), (bubbles(r, s, 40, 220, 900) * a, 0.5))),
       (3.0, lambda r, i, s, a: mix(s, (whale(r, s, a, 73, 2.6), 0.8), (fiend(r, s, [(0, 49), (0.4, 82), (1.6, 69), (s, 35)], a, 2.5, "uoau", 0.9, 0.4, 1.26), 0.9), (surge(r, s, a), 0.5), (bubbles(r, s, 90, 160, 900) * a, 0.6), (deep(r, s, a), 1.2))),
       (1.4, lambda r, i, s, a: mix(s, (fiend(r, s, [(0, 55 + 4 * i), (0.6, 65), (s, 46)], a, 2.3, "uou", 0.8, 0.5, 1.26), 1), (bubbles(r, s, 60, 140, 600) * a, 0.7))),
       life=2.0)


@sound("drownlight.step", 0.5, -25.5, 2, most=2)
def _(r, i):
    return whoosh(r, 0.5, 160, 520 + 50 * i, 240, 0.4, 1.0, 0.08, 0.9) + 0.4 * bubbles(r, 0.5, 36, 240, 900) * curve([(0, 0), (0.2, 1), (0.5, 0)], 0.5)


@sound("drownlight.lure", 2.4, -18, 1, most=1, weight=2)
def _(r, i):
    """The little light that you should not look at."""
    s = 2.4
    t = clock(s)
    a = curve([(0, 0), (0.5, 1), (1.7, 0.8), (s, 0)], s)
    x = sum(g * np.sin(TAU * f * t + 1.2 * np.sin(TAU * q * t)) for f, g, q in ((587.3, 1, 0.8), (592.0, 0.8, 0.5), (880.0, 0.6, 1.1), (1244.5, 0.4, 0.7), (1760.0, 0.2, 1.7)))
    return room(mix(s, (x * a, 0.3), (whale(r, s, a, 65), 0.25), (bubbles(r, s, 22, 600, 1800) * a, 0.3)), 2.6, 0.42, 0.6, 0.02, 7)


@sound("drownlight.sonar", 1.5, -16.5, 2, most=1, weight=2)
def _(r, i):
    s = 1.5
    f = curve([(0, 1180 + 90 * i), (0.05, 1020), (s, 930)], s, log=True)
    ping = sine(f) * curve([(0, 0), (0.004, 1), (0.12, 0.5, 1), (s, 0, 1.5)], s)
    return room(mix(s, (ping, 0.8), (ping * 0.5, 0.5, 0.42), (thump(0.4, 170, 58, 0.03, 0.09, 2.4), 0.8), (bubbles(r, s, 24, 300, 1100), 0.25)), 2.6, 0.45, 0.5, 0.05, 8)


@sound("drownlight.jaws", 1.1, -12.5, 2, most=1, weight=5)
def _(r, i):
    """Teeth as long as swords close under water."""
    s = 1.1
    teeth = [(clank(r, 620 + 90 * k, 0.2, 0.05, 1), 0.3, 0.2 + 0.012 * k) for k in range(5)]
    return room(mix(s, (whoosh(r, 0.3, 120, 700, 300, 0.7, 0.9, 0.1, 0.9), 0.9), (snap(r, 0.4, 760 + 50 * i, 1.6), 1, 0.2), (boom(r, 0.8, 210, 42, 0.11, 4.4, 2600), 1.1, 0.2), *teeth, (splash(r, 0.8, 1.6), 0.8, 0.22), (bubbles(r, 0.8, 90, 160, 900), 0.5, 0.25)), 1.0, 0.24, 0.42)


@sound("drownlight.dive", 1.6, -14.5, 1, most=1, weight=3)
def _(r, i):
    s = 1.6
    return room(mix(s, (whoosh(r, 0.8, 140, 1200, 240, 0.4, 0.8, 0.2, 0.9), 1.0), (splash(r, 1.1, 2.2), 1.0, 0.44), (boom(r, 1.0, 170, 40, 0.15, 3.8, 2200), 0.9, 0.44), (bubbles(r, 1.0, curve([(0, 160), (1.0, 12)], 1.0), 160, 1000), 0.8, 0.5)), 1.2, 0.26, 0.45)


@sound("drownlight.flood", 4.8, -10, 1, most=1, weight=9)
def _(r, i):
    """The light goes out. Then the sea stands above you. Hits at 1.4 s."""
    s, hit = 4.8, 1.4
    n = s - hit
    lure = sine(587.3, 1.0) * curve([(0, 0), (0.2, 1), (0.8, 0.9), (0.84, 0), (1.0, 0)], 1.0)
    wall = curve([(0, 0), (1.35, 1, -1.6), (hit, 1)], hit)
    return room(mix(s, (lure, 0.25), (whale(r, 1.3, arc(1.3, 0.4, 0.8), 58, 2.6), 0.6), (surge(r, hit, wall, 0.7), 0.7), (deep(r, hit, wall, 90), 1.4), (boom(r, n, 180, 28, 0.42, 4.8, 5200), 1.3, hit), (splash(r, 2.6, 4.0), 1.2, hit), (surge(r, n, curve([(0, 1), (1.0, 0.8), (n, 0, 1)], n), 1.4), 1.1, hit),
                    (bubbles(r, n, curve([(0, 220), (n, 12, 1)], n), 140, 1300), 0.7, hit + 0.1), (choir(r, n, ["C#3", "G#3", "E4"], "ou", 0.08, 1.3), 0.5, hit)), 2.6, 0.3, 0.45, 0.02, 9)


# ═════════════ Hollow Stag: bone, frost and ghost light ═════════════


def bugle(r, s, a, base=233):
    """A stag in the last night of autumn: a groan that breaks into a whistle."""
    f = curve([(0, base * 0.5), (0.16, base * 0.62), (0.32, base * 1.5, 1), (s * 0.6, base * 1.68), (s, base * 0.7)], s, log=True)
    pipe = (sine(f * 2) * 0.5 + sine(f * 4) * 0.2 + band(white(r, s), f * 2, 9) * 1.4) * curve([(0, 0), (0.3, 0.1), (0.4, 1), (s, 0.6)], s)
    return (throat(r, f, s, "uoau", 1.6, 0.6, 0.5, 0.012) + pipe * 0.7) * a


def ghosts(r, sec, a, names=("D4", "F4", "A4"), n=5):
    out = np.zeros(count(sec))
    for _ in range(n):
        f = note(names[r.integers(0, len(names))]) * r.uniform(0.985, 1.015)
        out += throat(r, curve([(0, f * 0.9), (sec * r.uniform(0.3, 0.6), f), (sec, f * 0.8)], sec, log=True), sec, "uou", 1.05, 0, 0.7, 0.02) * swell_(sec, r.uniform(0.25, 0.7))
    return out / n * 2 * a


voices("hollowstag",
       (1.7, lambda r, i, s, a: mix(s, (bugle(r, s, a, 220 + 20 * i), 1), (ghosts(r, s, a, n=3), 0.4), (icing(r, s, 26, 6200), 0.2))),
       (3.2, lambda r, i, s, a: mix(s, (bugle(r, s, a, 165), 0.8), (fiend(r, s, [(0, 55), (0.4, 98), (1.6, 82), (s, 41)], a, 2.1, "uoao", 0.8, 0.6, 1.189), 0.8), (ghosts(r, s, a), 0.6), (gale(r, s, 520) * a, 0.5), (deep(r, s, a), 0.9))),
       (1.4, lambda r, i, s, a: mix(s, (fiend(r, s, [(0, 73 + 5 * i), (0.6, 82), (s, 58)], a, 1.9, "uo", 0.7, 0.9, 1.189), 1), (scatter(r, s, 16, lambda r, _: wood(r, r.uniform(420, 900), 0.06, 0.03, 0.9)) * a, 0.5))),
       life=2.4)


@sound("hollowstag.step", 0.36, -23.5, 3, most=3)
def _(r, i):
    return mix(0.36, (thump(0.2, 150 - 8 * i, 58, 0.02, 0.035, 3), 0.8), (band(white(r, 0.2), 2300, 1.4) * fall(0.2, 0.03), 0.8), (ice(r, 1250 + 160 * i, 0.32, 0.25), 0.3, 0.01))


@sound("hollowstag.gallop", 1.7, -16, 1, most=1, weight=3)
def _(r, i):
    s = 1.7
    feet = []
    for k in range(4):
        for m, d in enumerate((0, 0.09, 0.2)):
            feet += [(thump(0.22, 185 - 10 * m, 62, 0.022, 0.035, 3.8), 0.6, 0.38 * k + d), (slap(r, 0.06, 860, 0.01, 0.8), 0.8, 0.38 * k + d), (band(white(r, 0.16), 2500, 1.3) * fall(0.16, 0.025), 0.6, 0.38 * k + d + 0.005)]
    return room(mix(s, *feet, (gale(r, s, 640) * swell_(s, 0.5), 0.4), (icing(r, s, 30, 6400), 0.25)), 1.1, 0.24, 0.5)


@sound("hollowstag.breath", 1.4, -20, 2, most=1)
def _(r, i):
    s = 1.4
    a = curve([(0, 0), (0.35, 1, -0.5), (s, 0, 1)], s)
    return room(mix(s, (band(white(r, s), curve([(0, 480), (0.4, 1150 + 100 * i), (s, 420)], s, log=True), 1.1) * a, 1.4), (ghosts(r, s, a, n=3), 0.5), (icing(r, s, 40, 6600) * a, 0.3)), 1.8, 0.34, 0.5)


@sound("hollowstag.antler", 1.4, -14.5, 2, most=1, weight=3)
def _(r, i):
    """Branches of ice grow out of the ground and snap at you."""
    s = 1.4
    grow = [(snap(r, 0.2, 1700 + 160 * k, 0.5), 0.4 + 0.06 * k, 0.06 * k + r.uniform(0, 0.02)) for k in range(8)]
    return room(mix(s, *grow, (icing(r, 0.9, curve([(0, 40), (0.5, 160), (0.9, 10)], 0.9), 5200), 0.7), (ice(r, 523 + 40 * i, 1.0, 0.9), 0.5, 0.46), (snap(r, 0.4, 1150, 1.4), 1, 0.48), (boom(r, 0.8, 200, 50, 0.1, 4, 3200), 0.9, 0.48), (shards(r, 0.7, 60), 0.5, 0.5)), 1.4, 0.28, 0.6)


@sound("hollowstag.ghosts", 2.6, -15.5, 1, most=1, weight=3)
def _(r, i):
    s = 2.6
    a = curve([(0, 0), (0.3, 1), (1.8, 0.9), (s, 0)], s)
    rush = [(whoosh(r, 0.8, 300, 1500 + 200 * k, 500, 0.5, 1.2, 0.3), 0.5, 0.35 * k) for k in range(5)]
    return room(mix(s, (ghosts(r, s, a, ("D4", "F4", "A4", "E5"), 7), 1), *rush, (choir(r, s, ["D3", "F3"], "uo", 0.4, 1.2), 0.4)), 2.8, 0.4, 0.55, 0.02, 9)


@sound("hollowstag.winter", 5.0, -10.5, 1, most=1, weight=9)
def _(r, i):
    """Everything holds its breath. Then the night freezes solid. Hits at 1.5 s."""
    s, hit = 5.0, 1.5
    n = s - hit
    up = curve([(0, 0), (1.35, 1, -1.2), (1.42, 0), (hit, 0)], hit)
    return room(mix(s, (bugle(r, 1.4, arc(1.4, 0.3, 0.85), 196), 0.7), (gale(r, hit, 700, 3, 2.0) * up, 0.8), (icing(r, hit, curve([(0, 10), (hit, 150)], hit), 5600) * up, 0.6), (boom(r, n, 190, 31, 0.36, 4.6, 7000), 1.2, hit), (shatter(r, 2.2, 2.2), 0.8, hit), (ice(r, 293.7, n, 2.6), 0.7, hit), (ice(r, 440, n, 2.2), 0.5, hit + 0.03),
                    (choir(r, n, ["D3", "A3", "D4", "F4"], "oa", 0.06, 1.15), 0.9, hit), (ghosts(r, n, curve([(0, 1), (n, 0)], n), ("D4", "F4", "A4", "D5"), 6), 0.6, hit), (gale(r, n, 600) * curve([(0, 1), (n, 0, 1)], n), 0.5, hit)), 2.9, 0.34, 0.6, 0.02, 11)


# ═════════════ Gatewarden: one of the great stone guardians, awake ═════════════


def grinding(r, sec, a, freq=95):
    """A block as big as a house turns on another one."""
    rough = np.clip(0.55 + 0.6 * drift(r, sec, 26) + 0.4 * drift(r, sec, 70), 0, 1.7)
    return (low(tinted(r, sec, 3), 420) * 2.4 + band(white(r, sec), 760, 1.2) * 0.9 + band(saw(np.full(count(sec), freq) * (1 + 0.1 * drift(r, sec, 6))), 260, 2) * 0.8) * rough * a


voices("gatewarden",
       (1.9, lambda r, i, s, a: mix(s, (fiend(r, s, [(0, 41 + 3 * i), (0.5, 55), (s, 37)], a, 2.6, "oaou", 1, 0.3, 1.498), 1), (grinding(r, s, a), 0.6), (thunder(r, s, 0.4) * 0.5, 0.6, 0.2))),
       (3.6, lambda r, i, s, a: mix(s, (fiend(r, s, [(0, 37), (0.5, 62), (2.0, 55), (s, 29)], a, 2.8, "oaoau", 1, 0.35, 1.498), 1.1), (horns(r, 2.6, ["D2", "A2"], 0.2, 1.0), 0.8, 0.05), (grinding(r, s, a, 73), 0.5), (thunder(r, 3.2, 1.0), 0.9, 0.12), (deep(r, s, a, 90), 1.4))),
       (1.8, lambda r, i, s, a: mix(s, (grinding(r, s, a, 82 + 6 * i), 1), (fiend(r, s, [(0, 41), (s, 35)], a, 2.6, "uo", 1, 0.3, 1.498), 0.7))),
       loud=(-15.5, -10.5, -19.5), life=2.2)


@sound("gatewarden.step", 0.9, -15.5, 3, most=2, weight=2)
def _(r, i):
    s = 0.9
    return room(mix(s, (boom(r, s, 165 - 9 * i, 36, 0.12, 4.6, 2600), 1.0), (slap(r, 0.12, 620, 0.02, 0.7), 1.0), (stone(r, 0.6, 2.6), 1.0), (gravel(r, s, curve([(0, 80), (s, 4)], s), 0.08, 0.5) * fall(s, 0.25), 0.5)), 0.9, 0.22, 0.3)


@sound("gatewarden.grind", 1.6, -18, 2, most=1, weight=2)
def _(r, i):
    s = 1.6
    return room(mix(s, (grinding(r, s, curve([(0, 0), (0.12, 1), (1.2, 0.8), (s, 0)], s), 88 + 9 * i), 1), (stone(r, 0.4, 1.6), 0.6, 1.15), (thump(0.4, 120, 44, 0.03, 0.09, 3), 0.8, 1.15)), 1.0, 0.24, 0.35)


@sound("gatewarden.fist", 2.0, -11, 2, most=1, weight=7)
def _(r, i):
    s = 2.0
    n = s - 0.3
    return room(mix(s, (whoosh(r, 0.4, 90, 480, 220, 0.8, 0.8, 0.1, 1), 1.0), (boom(r, n, 180 - 12 * i, 30, 0.27, 5, 4200), 1.4, 0.3), (stone(r, 1.0, 4.4), 1.0, 0.3), (snap(r, 0.4, 700, 1.8), 0.6, 0.3), (gravel(r, n, curve([(0, 170), (n, 4, 1)], n), 0.2, 1.2) * fall(n, 0.45), 0.9, 0.3), (zap(r, 0.5, 3600, 400) * 0.6, 0.5, 0.32)), 1.5, 0.26, 0.36, 0.016, 6)


@sound("gatewarden.bolt", 2.2, -11.5, 2, most=2, weight=6)
def _(r, i):
    s = 2.2
    return room(mix(s, (zap(r, 0.26, 1400, 5200, curve([(0, 0), (0.2, 0.7), (0.26, 0)], 0.26)), 0.4), (zap(r, 0.5, 6200, 500), 0.9, 0.24), (thunder(r, 1.9, 1.3), 1.2, 0.24), (boom(r, 1.4, 190 + 12 * i, 38, 0.16, 4.2, 5200), 0.8, 0.24)), 1.8, 0.28, 0.45, 0.02, 7)


@sound("gatewarden.gate", 5.4, -9.8, 1, most=1, weight=10)
def _(r, i):
    """Chains run, a gate as high as the sky opens, and the storm behind it walks out. Hits at 1.6 s."""
    s, hit = 5.4, 1.6
    n = s - hit
    chain = scatter(r, 1.5, curve([(0, 18), (1.5, 34)], 1.5), lambda r, _: clank(r, r.uniform(240, 560), 0.22, 0.08, 0.9))
    rolls = [(thunder(r, 2.2, 0.9), 0.6 - 0.12 * k, hit + at) for k, at in enumerate((0.7, 1.4))]
    return room(mix(s, (chain, 0.55), (grinding(r, hit, curve([(0, 0), (0.3, 0.7), (1.5, 1), (hit, 0.2)], hit), 62), 0.9), (rising(r, 1.5, 37, 110, 0.5), 0.6), (boom(r, n, 170, 26, 0.46, 5, 6200), 1.4, hit), (thunder(r, 3.2, 1.4), 1.2, hit), (stone(r, 1.4, 4.6), 0.8, hit), (zap(r, 1.2, 6800, 500), 0.6, hit), *rolls,
                    (horns(r, 3.2, ["D2", "A2", "D3", "F3"], 0.05, 1.25), 0.9, hit), (choir(r, 3.4, ["D3", "A3", "D4"], "oa", 0.06, 1.25), 0.7, hit)), 2.8, 0.31, 0.42, 0.02, 12)


# ═════════════ Duskwyrm: a dragon of ink ═════════════


voices("duskwyrm",
       (1.9, lambda r, i, s, a: mix(s, (fiend(r, s, [(0, 58), (0.35, 98 + 7 * i, 1), (1.1, 82), (s, 46)], a, 2.2, "oaeo", 1, 0.45, 1.498), 1), (roar(r, s, 240, 1.4, a), 0.5), (blob(r, 0.5, 320, 80, 1.4), 0.5, 0.05))),
       (4.2, lambda r, i, s, a: mix(s, (fiend(r, s, [(0, 44), (0.35, 87, 1), (1.6, 78), (2.8, 58), (s, 28)], a, 2.6, "oaeaou", 1, 0.5, 1.498), 1.1), (throat(r, curve([(0, 220), (0.4, 392, 1), (1.8, 349), (s, 130)], s, log=True), s, "aeao", 1.5, 1, 0.6, 0.015) * a, 0.4), (roar(r, s, 210, 1.6, a), 0.7),
                                    (bubbles(r, s, 70, 120, 520) * a, 0.4), (deep(r, s, a, 85), 1.5))),
       (1.8, lambda r, i, s, a: mix(s, (fiend(r, s, [(0, 46 + 4 * i), (0.8, 52), (s, 38)], a, 2.5, "uou", 1, 0.6, 1.498), 1), (bubbles(r, s, 50, 110, 420) * a, 0.5), (deep(r, s, a), 0.8))),
       loud=(-15, -9.8, -19.5), life=2.4)


@sound("duskwyrm.step", 0.7, -17, 3, most=2, weight=2)
def _(r, i):
    s = 0.7
    return room(mix(s, (boom(r, s, 145 - 8 * i, 38, 0.11, 4, 1700), 1.1), (stone(r, 0.4, 1.4), 0.4), (blob(r, 0.3, 360, 90, 1.2), 0.6, 0.02), *[(clank(r, 760 + 120 * k, 0.12, 0.03, 0.8), 0.16, 0.02 + 0.02 * k) for k in range(3)]), 0.7, 0.2, 0.35)


@sound("duskwyrm.wings", 1.8, -13, 2, most=1, weight=4)
def _(r, i):
    """Two beats, each one a gust."""
    s = 1.8
    beat = lambda k: mix(0.9, (whoosh(r, 0.8, 70, 460 + 50 * i, 140, 0.3, 0.8, 0.12, 1), 1.3), (flap(r, 0.4, 210), 0.9, 0.12), (thump(0.5, 100, 36, 0.05, 0.12, 2.6), 0.9, 0.14), (feather(r, 0.7, curve([(0, 0), (0.12, 1), (0.7, 0)], 0.7), 1.8), 0.4, 0.05))
    return room(mix(s, (beat(0), 1), (beat(1), 0.85, 0.82)), 1.2, 0.22, 0.35)


@sound("duskwyrm.breath", 2.8, -11.5, 1, most=1, weight=7)
def _(r, i):
    """A flood of ink out of its mouth, 1.8 s long."""
    s = 2.8
    a = curve([(0, 0), (0.18, 0.25), (0.24, 1), (2.0, 0.9), (s, 0, 1)], s)
    pour = low(tinted(r, s, 2), curve([(0, 300), (0.3, 1500), (2.0, 1100), (s, 260)], s, log=True), 0.8) * 3 * (0.75 + 0.4 * drift(r, s, 12))
    return room(mix(s, (pour * a, 1.0), (roar(r, s, 190, 1.5, a), 0.8), (bubbles(r, s, 200, 130, 800) * a, 0.9), (fiend(r, s, [(0, 41), (0.3, 58), (2.0, 52), (s, 36)], a, 2.6, "oao", 1, 0.6, 1.498), 0.5), (splash(r, 1.4, 2.4), 0.5, 0.4), (deep(r, s, a, 90), 1.2)), 1.7, 0.25, 0.4, 0.016, 7)


@sound("duskwyrm.claw", 1.2, -12.5, 2, most=1, weight=5)
def _(r, i):
    s = 1.2
    cuts = [(tear(r, 0.4, 0.8 + 0.1 * k), 0.7, 0.16 + 0.06 * k) for k in range(3)]
    return room(mix(s, (whoosh(r, 0.34, 140, 900, 380, 0.7, 0.9, 0.2, 0.9), 1), *cuts, (boom(r, 0.9, 190 - 10 * i, 40, 0.13, 4.4, 3000), 1.1, 0.2), (stone(r, 0.6, 2.0), 0.5, 0.2), (splash(r, 0.6, 1.4), 0.4, 0.22)), 1.1, 0.24, 0.42)


@sound("duskwyrm.tail", 1.6, -12, 1, most=1, weight=5)
def _(r, i):
    s = 1.6
    return room(mix(s, (whoosh(r, 0.7, 80, 620, 260, 0.75, 0.8, 0.15, 1), 1.3), (boom(r, 1.0, 170, 34, 0.18, 4.6, 3200), 1.2, 0.54), (stone(r, 0.8, 3.2), 0.8, 0.54), (gravel(r, 1.0, curve([(0, 130), (1.0, 5)], 1.0), 0.12, 0.8) * fall(1.0, 0.3), 0.8, 0.55)), 1.2, 0.24, 0.36)


@sound("duskwyrm.dusk", 6.0, -9.5, 1, most=1, weight=10)
def _(r, i):
    """The light is drunk up, one heartbeat of night, then the sky falls as ink. Hits at 1.8 s."""
    s, hit = 6.0, 1.8
    n = s - hit
    drink = curve([(0, 0), (1.5, 1, -1.4), (1.6, 0), (hit, 0)], hit)
    beats = [(thump(0.34, 88, 40, 0.035, 0.09, 2.2), 0.7 + 0.12 * k, at) for k, at in enumerate((0.1, 0.62, 1.02, 1.32))]
    return room(mix(s, *beats, (turned(dust(r, 1.6, 4600, 240, 0.4)), 0.7), (band(tinted(r, hit, 3), curve([(0, 900), (hit, 120)], hit, log=True), 0.9) * drink, 1.8), (strings(r, hit, ["D2", "Eb2", "A2"], drink, 900), 0.6), (boom(r, n, 165, 24, 0.52, 5.2, 7000), 1.5, hit), (blob(r, 0.8, 420, 50, 1.6), 0.9, hit),
                    (fiend(r, 3.4, [(0, 41), (0.4, 82, 1), (1.8, 69), (3.4, 28)], arc(3.4, 0.06, 0.5), 2.7, "oaeaou", 1, 0.5, 1.498), 0.9, hit + 0.04), (splash(r, 2.6, 4.2), 0.7, hit + 0.05), (choir(r, n, ["D2", "A2", "D3", "F3", "Ab3"], "oa", 0.05, 1.35), 0.9, hit), (horns(r, 3.2, ["D2", "Ab2", "D3"], 0.05, 1.2), 0.7, hit),
                    (bubbles(r, n, curve([(0, 160), (n, 10, 1)], n), 110, 700), 0.6, hit + 0.1), (deep(r, n, fall(n, 1.2), 80), 1.6, hit)), 3.0, 0.32, 0.42, 0.022, 13)
