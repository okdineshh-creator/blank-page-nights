"""Forging by hand: heavy glowing emblems, five sockets round a crucible, bronze dials, coals and bellows, and a seal
hammer as big as a door. spare: the older sound that plays while the file with these is not uploaded."""
import numpy as np

from devils import arc, deep, fiend, hiss, shing
from dsp import *
from effects import horns, sound
from fires import endless
from loop import choir, crash, drum, strings
from noble import bowl
from parts import *

TAU = 2 * np.pi


def teeth(r, at, first, last, dull=1.0):
    """A bronze wheel runs over its catch: one small tooth at each time."""
    out = []
    for k, t in enumerate(at):
        f = first + (last - first) * k / max(1, len(at) - 1)
        out.append((mix(0.06, (wood(r, f, 0.05, 0.014, 0.5), 1), (clank(r, f * 1.9, 0.06, 0.018, 0.35), 0.4 * dull), (tick(r, 3800, 0.0007), 0.35 * dull)), 0.55 + 0.45 * k / len(at), t))
    return out


# ═════════════ emblems ═════════════


@sound("emblem.lift", 0.32, -24, 3, most=2, spare="loot.take")
def _(r, i):
    """A seal of stone and bronze leaves the shelf."""
    s = 0.32
    return room(mix(s, (stone(r, 0.16, 0.5 + 0.1 * i, 0.7), 0.5), (shing(r, 1180 + 110 * i, 0.3, 0.13), 0.3, 0.01), (whoosh(r, 0.24, 420, 1700, 1000, 0.5, 1.0, 0.3), 0.45, 0.02), (thump(0.1, 230, 120, 0.012, 0.014, 2), 0.5)), 0.4, 0.16, 0.5)


@sound("emblem.near", 0.36, -26, 1, most=1, gap=0.12, spare="ui.near")
def _(r, i):
    """The socket pulls at it."""
    s = 0.36
    f = curve([(0, 104), (0.3, 156), (s, 160)], s, log=True)
    x = sine(f) + 0.7 * sine(f * 2.0) + 0.5 * sine(f * 3.01) + 0.25 * sine(f * 5.02)
    a = curve([(0, 0), (0.2, 1, -0.5), (s, 0, 1)], s)
    return mix(s, (bite(x, 1.4) * a, 0.6), (band(white(r, s), f * 9, 6) * a, 0.7), (sizzle(r, s, 60) * a, 0.2))


@sound("emblem.set", 0.95, -17.5, 3, most=3, weight=2, tune=True, spare="library.gate")
def _(r, i):
    """It falls into its socket, and the fire under it answers."""
    s = 0.95
    flame = curve([(0, 0), (0.06, 1), (0.8, 0, 2)], 0.8)
    return room(mix(s, (thump(0.38, 235 - 10 * i, 60, 0.03, 0.06, 4.4), 1.15), (clank(r, 294, 0.7, 0.3, 1.1), 0.6), (stone(r, 0.34, 1.6 + 0.2 * i), 0.75), (roar(r, 0.8, 320, 1.6, flame), 0.75, 0.03), (crackle(r, 0.8, 70) * flame, 0.35, 0.03),
                    (bowl(r, note("D4"), 0.9, 1.0, 0.05), 0.42, 0.012), (sizzle(r, 0.5, curve([(0, 260), (0.5, 10, 1)], 0.5)), 0.28, 0.02)), 0.8, 0.21, 0.45, 0.01, 3 + i)


@sound("emblem.back", 0.52, -22, 2, most=2, spare="ui.close")
def _(r, i):
    s = 0.52
    return room(mix(s, (turned(clank(r, 294, 0.2, 0.07, 0.4)), 0.5), (stone(r, 0.2, 0.9, 0.8), 0.55, 0.19), (whoosh(r, 0.32, 260, 1500, 620, 0.45, 1.0, 0.25), 0.6, 0.12), (shing(r, 1080 + 90 * i, 0.3, 0.13), 0.24, 0.2)), 0.5, 0.18, 0.45)


@sound("emblem.no", 0.36, -21, 1, most=1, gap=0.15, spare="ui.no")
def _(r, i):
    """Too few pieces: stone against stone, twice."""
    s = 0.36
    knock = lambda k: mix(0.2, (thump(0.18, 190 - 34 * k, 84 - 12 * k, 0.018, 0.026, 3.4), 1), (stone(r, 0.18, 1.1 + 0.4 * k, 0.6), 0.8))
    return room(mix(s, (knock(0), 0.9), (knock(1), 1, 0.125)), 0.3, 0.14, 0.3)


@sound("emblem.link", 0.95, -19, 2, most=3, weight=2, climb=True, spare="loot.take")
def _(r, i):
    """Two of a kind side by side: light runs across from one to the other and stays."""
    s = 0.95
    run = curve([(0, 0), (0.14, 1, -1), (0.2, 0.35), (s, 0, 1)], s)
    return room(mix(s, (whoosh(r, 0.3, 340, 3000, 1400, 0.55, 1.0, 0.35, 0.7), 0.7), (sizzle(r, s, 300) * run, 0.55), (bowl(r, note("A4"), 0.8, 1.3, 0.12), 0.75, 0.13), (bowl(r, note("D5"), 0.8, 1.1, 0.06), 0.4, 0.15), (thump(0.22, 210, 82, 0.02, 0.035, 3.4), 0.7, 0.13),
                    (roar(r, s, 400, 1.6, run), 0.35)), 0.9, 0.24, 0.5, 0.01, 2 + i)


@sound("emblem.ring", 1.85, -14.5, 1, most=1, weight=5, spare="forge.power")
def _(r, i):
    """Five of five. The ring closes and the whole forge wakes up."""
    s = 1.85
    up = curve([(0, 0), (0.1, 1), (0.9, 0.6), (s, 0, 1)], s)
    return room(mix(s, (drum(1.0, 50, 0.17), 1.2), (thump(0.4, 240, 60, 0.03, 0.07, 4.4), 0.6), (clank(r, 220, 1.2, 0.8, 0.8), 0.4), (roar(r, s, 210, 1.6, up), 1.0), (crackle(r, s, 80) * up, 0.4), (choir(r, 1.75, ["D3", "A3", "D4", "F4"], "oa", 0.16, 1.2), 0.8, 0.03),
                    (bowl(r, note("D4"), 1.7, 1.9, 0.1), 0.5, 0.01), (strings(r, 1.7, ["D2", "A2", "D3"], curve([(0, 0), (0.2, 1), (1.7, 0, 1)], 1.7), 1300), 0.5), (drum(0.7, 46, 0.12), 0.8, 0.34)), 1.5, 0.27, 0.42, 0.014, 4)


@sound("emblem.melt", 0.46, -20.5, 4, most=5, gap=0.03, spare="library.pour")
def _(r, i):
    """Bronze goes soft and runs."""
    s = 0.46
    a = curve([(0, 0.2), (0.08, 1), (s, 0, 1.5)], s)
    return room(mix(s, (sizzle(r, s, 420) * a, 0.7), (blob(r, 0.3, 380 - 30 * i, 84, 1.6), 0.9, 0.05), (blob(r, 0.2, 520 + 40 * i, 140, 1.4), 0.45, 0.2), (roar(r, s, 460, 1.7, a), 0.6), (high(white(r, s), 3200) * a, 0.16)), 0.4, 0.17, 0.4)


# ═════════════ dials ═════════════


@sound("dial.fly", 0.36, -25, 3, most=3)
def _(r, i):
    s = 0.36
    return mix(s, (whoosh(r, 0.34, 520, 2900 + 200 * i, 1500, 0.6, 1.1, 0.35, 0.5), 1), (sizzle(r, s, 90) * curve([(0, 0), (0.2, 1), (s, 0)], s), 0.4), (shing(r, 1560 + 90 * i, 0.3, 0.12), 0.14, 0.04))


@sound("dial.up", 0.62, -21.5, 2, most=3, gap=0.08, spare="ui.step")
def _(r, i):
    """The wheel runs up and falls into its catch at 0.36 s."""
    s = 0.62
    at = 0.36 * np.linspace(0, 1, 11)[:-1] ** 1.25
    return room(mix(s, *teeth(r, at, 820, 1420), (whoosh(r, 0.36, 240, 1100, 800, 0.85, 1.1, 0.15), 0.3), (clank(r, 590, 0.26, 0.09, 0.8), 0.7, 0.36), (thump(0.16, 230, 105, 0.015, 0.022, 3), 0.8, 0.36), (bowl(r, note("A4"), 0.26, 0.5, 0.05), 0.4, 0.365)), 0.4, 0.16, 0.5)


@sound("dial.down", 0.5, -23.5, 2, most=2, gap=0.08, spare="ui.close")
def _(r, i):
    s = 0.5
    at = 0.3 * np.linspace(0, 1, 8)[:-1] ** 0.8
    return room(mix(s, *teeth(r, at, 1180, 620, 0.7), (clank(r, 350, 0.2, 0.05, 0.5), 0.5, 0.3), (thump(0.18, 180, 78, 0.018, 0.026, 3), 0.9, 0.3)), 0.35, 0.14, 0.35)


@sound("dial.tick", 0.055, -27, 4, most=3, gap=0.035)
def _(r, i):
    return mix(0.055, (wood(r, 980 + 60 * i, 0.05, 0.012, 0.5), 1), (clank(r, 1900 + 90 * i, 0.05, 0.014, 0.3), 0.35), (tick(r, 3800, 0.0007), 0.3))


# ═════════════ the fire ═════════════


@sound("forge.light", 1.2, -14.5, 1, most=1, weight=5, tune=True, spare="forge.rise")
def _(r, i):
    """The held button: the fire climbs and is at its highest when it ends."""
    s = 1.2
    up = curve([(0, 0.12), (0.12, 0.3), (s, 1, -1.5)], s)
    f = curve([(0, 73.4), (s, 146.8, -0.8)], s, log=True)
    tone = bite(saw(f) * 0.5 + saw(f * 1.5) * 0.35 + saw(f * 2.005) * 0.3, 1.2)
    beats = [(drum(0.5, 54 + 3 * k, 0.09), 0.5 + 0.15 * k, at) for k, at in enumerate((0.0, 0.42, 0.72, 0.92, 1.06))]
    return room(mix(s, *beats, (roar(r, s, 250, 1.7, up), 1.3), (crackle(r, s, 110) * up, 0.5), (low(tone, curve([(0, 300), (s, 2200, -1)], s, log=True), 0.9) * up, 0.4), (band(white(r, s), curve([(0, 380), (s, 2600, -1)], s, log=True), 1.1) * up, 0.9),
                    (choir(r, 1.2, ["D3", "A3"], "uoa", 0.9, 1.2) * up, 0.7), (slap(r, 0.1, 1900, 0.01), 0.4)), 0.8, 0.18, 0.45)


@sound("forge.let", 0.55, -21, 1, most=1, spare="ui.close")
def _(r, i):
    s = 0.55
    a = curve([(0, 1), (0.1, 0.8), (s, 0, 1.4)], s)
    return room(mix(s, (roar(r, s, 260, 1.4, a), 1), (whoosh(r, 0.5, 1500, 1500, 200, 0.05, 0.9, 0.2), 0.7), (thump(0.4, 120, 46, 0.05, 0.07, 2.6), 0.7), (crackle(r, s, 50) * a, 0.3)), 0.5, 0.17, 0.35)


@sound("forge.black", 1.15, -14, 1, most=1, weight=5, spare="library.dark")
def _(r, i):
    """The ink takes the light."""
    s, hit = 1.15, 0.3
    n = s - hit
    return room(mix(s, (turned(dust(r, hit, 4400, 260, 0.09)), 0.8), (turned(roar(r, hit, 260, 1.5, fall(hit, 0.12))), 0.5), (boom(r, n, 130, 32, 0.2, 3.8, 1500), 1.25, hit), (blob(r, 0.5, 260, 52, 1.8), 0.8, hit), (blob(r, 0.36, 330, 70, 1.6), 0.5, hit + 0.12),
                    (low(white(r, n), curve([(0, 1900), (n, 130)], n, log=True), 0.8) * fall(n, 0.16), 0.7, hit), (deep(r, n, fall(n, 0.35), 90), 1.3, hit)), 1.4, 0.25, 0.3, 0.014, 6)


@sound("forge.heat", 4.0, -21.5, 1, most=1, weight=3, long=True, spare="fire.crackle")
def _(r, i):
    """White coals under a stone hood."""
    s = 4.5
    hood = low(tinted(r, s, 4), 150) * (0.8 + 0.3 * drift(r, s, 2))
    hot = band(white(r, s), 2700 * (1 + 0.12 * drift(r, s, 2)), 3) * (0.7 + 0.3 * drift(r, s, 5))
    return endless(mix(s, (roar(r, s, 210, 1.5, 0.8 + 0.2 * drift(r, s, 1.6)), 1.0), (hood, 1.2), (crackle(r, s, 70), 0.8), (hot, 0.16), (sizzle(r, s, 70), 0.4)))


@sound("forge.bellows", 0.85, -17, 3, most=2, weight=3, spare="library.pour")
def _(r, i):
    """Leather and wood push, and the coals answer."""
    s = 0.85
    push = curve([(0, 0), (0.16, 1), (0.42, 0.5), (s, 0, 1)], s)
    answer = curve([(0, 0), (0.12, 0.2), (0.32, 1), (s, 0, 1.2)], s)
    return room(mix(s, (wood(r, 172 - 9 * i, 0.3, 0.1, 0.4), 0.6), (wood(r, 236 + 14 * i, 0.16, 0.05, 0.5), 0.35, 0.05), (band(white(r, s), curve([(0, 260), (0.18, 820 + 60 * i), (s, 300)], s, log=True), 0.9) * push, 1.7), (roar(r, s, 270, 1.7, answer), 1.1), (crackle(r, s, 120) * answer, 0.5),
                    (thump(0.3, 130, 58, 0.04, 0.06, 2.6), 0.7), (sizzle(r, s, 160) * answer, 0.25)), 0.7, 0.18, 0.42, 0.01, 2 + i)


@sound("forge.hot", 0.95, -18, 1, most=1, weight=4, tune=True, spare="ui.ready")
def _(r, i):
    """The iron begins to sing: now."""
    s = 0.95
    swell = curve([(0, 0), (0.12, 1, -0.6), (s, 0, 1)], s)
    song = sum(g * sine(np.full(count(s), f)) for f, g in ((587.3, 1), (880.0, 0.7), (1174.7, 0.45), (1763.0, 0.2))) * (0.85 + 0.15 * sine(np.full(count(s), 6.3)))
    return room(mix(s, (song * swell, 0.35), (bowl(r, note("D5"), s, 1.3, 0.15), 0.7, 0.02), (shing(r, 1170, 0.9, 0.5), 0.3), (roar(r, s, 380, 1.6, swell), 0.45), (thump(0.24, 220, 90, 0.02, 0.04, 3.2), 0.6), (sizzle(r, s, 140) * swell, 0.3)), 1.1, 0.26, 0.6)


@sound("forge.over", 0.85, -18, 1, most=1, weight=3, spare="ui.no")
def _(r, i):
    """Too hot: it spits and growls."""
    s = 0.85
    a = curve([(0, 0), (0.05, 1), (0.5, 0.7), (s, 0, 1)], s) * (0.6 + 0.4 * np.sign(np.sin(TAU * 9 * clock(s))) * 0.5 + 0.2)
    return room(mix(s, (sizzle(r, s, 700) * a, 0.8), (crackle(r, s, 190) * a, 0.7), (roar(r, s, 300, 2.0, a), 1.1), (bite(saw(curve([(0, 98), (s, 82)], s)) + saw(curve([(0, 103.8), (s, 86)], s)), 1.4) * a, 0.22), (thump(0.3, 180, 60, 0.03, 0.05, 3.6), 0.7)), 0.6, 0.18, 0.45)


# ═════════════ the hammer ═════════════


@sound("forge.raise", 0.85, -18.5, 2, most=1, weight=3, spare="library.chain")
def _(r, i):
    """A block of iron goes up on its chains."""
    s = 0.85
    links = [(mix(0.2, (clank(r, 520 + 34 * k + r.uniform(-20, 20), 0.18, 0.05, 0.9), 1), (thump(0.1, 200, 100, 0.012, 0.014, 2.6), 0.5)), 0.5 + 0.05 * k, 0.085 * k + r.uniform(0, 0.012)) for k in range(8)]
    creak = band(tinted(r, s, 2), curve([(0, 210), (s, 420 + 30 * i)], s, log=True), 8) * (0.5 + 0.5 * np.clip(low(white(r, s), 60) * 9, -1, 1)) * curve([(0, 0), (0.2, 1), (0.7, 0.9), (s, 0)], s)
    return room(mix(s, *links, (creak, 1.5), (low(tinted(r, s, 4), curve([(0, 90), (s, 210)], s)) * curve([(0, 0), (0.6, 1), (s, 0)], s), 1.3)), 0.9, 0.22, 0.42, 0.012, 3 + i)


@sound("forge.drop", 0.36, -17.5, 2, most=1, weight=3, tune=True, spare="library.leap")
def _(r, i):
    """It lets go. The blow comes at the end."""
    s = 0.36
    return mix(s, (whoosh(r, s, 120, 780 + 60 * i, 520, 0.92, 0.8, 0.15, 1.0, 0.2), 1.3), (whoosh(r, s, 420, 2100, 1500, 0.94, 1.1, 0.3), 0.35), (clank(r, 640, 0.14, 0.04, 0.6), 0.4))


def strike(r, i, s, iron, weight):
    """What all good blows share: iron, the floor under it, and sparks."""
    sparks = curve([(0, 420 * weight), (0.12, 160 * weight, 1), (s, 5, 2)], s)
    return [(clank(r, iron, min(s, 1.5), 0.5 + 0.7 * weight, 1.3), 0.85), (clank(r, iron * 2.51, 0.6, 0.35, 0.7), 0.35), (thump(0.5, 250, 54, 0.032, 0.08 + 0.04 * weight, 4.6), 1.25), (slap(r, 0.12, 1500, 0.012), 1.1), (stone(r, 0.5, 2.6), 0.5), (sizzle(r, s, sparks), 0.55), (tick(r, 3000, 0.003, 0.04), 0.9)]


@sound("forge.perfect", 1.85, -11.5, 3, most=2, gap=0.08, weight=7, spare="forge.hit")
def _(r, i):
    """Right on the beat, right in the middle: iron, a bell inside the iron, and the hall sings back."""
    s = 1.85
    top = [["D4", "A4", "D5"], ["E4", "A4", "E5"], ["F4", "A4", "F5"]][i]
    return room(mix(s, *strike(r, i, s, [587, 659, 698][i], 1.0), (boom(r, 1.2, 190, 36, 0.17, 4.6, 4200), 1.0), (chords(r, 1.7, top, bell, 0.0, life=2.0, hard=0.3), 0.55), (choir(r, 1.5, ["D3", "A3", ["D4", "E4", "F4"][i]], "a", 0.04, 1.15), 0.75, 0.01), (roar(r, 1.0, 330, 1.8, curve([(0, 0), (0.05, 1), (1.0, 0, 2)], 1.0)), 0.7),
                    (crash(r, 0.8, 0.14), 0.3), (horns(r, 1.0, ["D3", "A3"], 0.02, 1.0), 0.45)), 1.7, 0.27, 0.5, 0.014, 5 + i)


@sound("forge.good", 1.2, -14, 3, most=2, gap=0.08, weight=6, spare="forge.hit")
def _(r, i):
    s = 1.2
    return room(mix(s, *strike(r, i, s, [545, 582, 506][i], 0.55), (bowl(r, note("D4"), 1.1, 1.2, 0.0), 0.3), (roar(r, 0.6, 330, 1.6, curve([(0, 0), (0.04, 1), (0.6, 0, 2)], 0.6)), 0.5)), 1.0, 0.22, 0.45, 0.012, 5 + i)


@sound("forge.weak", 0.7, -18, 2, most=2, gap=0.08, weight=4, spare="skill.up")
def _(r, i):
    """Too soft, too late: it only shakes the mould."""
    s = 0.7
    return room(mix(s, (thump(0.4, 210 - 12 * i, 74, 0.03, 0.045, 4.6), 0.9), (slap(r, 0.14, 820, 0.02, 0.8), 1.6), (clank(r, 330 + 30 * i, 0.3, 0.05, 0.5), 0.9), (wood(r, 150, 0.3, 0.08, 0.5), 0.5), (stone(r, 0.3, 1.8, 0.6), 0.5, 0.01), (gravel(r, 0.5, 24, 0.05, 0.2), 0.25, 0.06)), 0.5, 0.17, 0.32)


@sound("forge.miss", 0.62, -19, 2, most=1, gap=0.1, weight=4, spare="ui.no")
def _(r, i):
    """It slides off the edge."""
    s = 0.62
    skid = band(white(r, 0.3), curve([(0, 2600), (0.3, 1100 + 120 * i)], 0.3, log=True), 5) * curve([(0, 0.3), (0.05, 1), (0.3, 0, 1)], 0.3) * (0.6 + 0.4 * np.sign(np.sin(TAU * 41 * clock(0.3))))
    return room(mix(s, (thump(0.2, 190, 90, 0.018, 0.026, 3), 0.8), (skid, 1.6, 0.01), (clank(r, 410 + 40 * i, 0.3, 0.09, 0.7), 0.5, 0.24), (clank(r, 370, 0.24, 0.07, 0.6), 0.35, 0.34), (stone(r, 0.2, 1.2), 0.5, 0.25)), 0.5, 0.17, 0.4)


@sound("forge.glow", 0.95, -19.5, 1, most=3, gap=0.05, weight=2, climb=True, spare="ui.spark")
def _(r, i):
    """The mould shines a little more."""
    s = 0.95
    a = curve([(0, 0), (0.1, 1), (s, 0, 1.4)], s)
    return room(mix(s, (bowl(r, note("D4"), s, 1.4, 0.15), 0.9), (bowl(r, note("A4"), s, 1.1, 0.05), 0.4, 0.03), (roar(r, s, 420, 1.5, a), 0.4), (band(white(r, s), 1700, 2) * a, 0.2), (thump(0.2, 200, 98, 0.018, 0.03, 2.8), 0.5)), 1.0, 0.25, 0.5)


@sound("forge.crack", 0.75, -16, 3, most=3, gap=0.05, weight=4, spare="library.crack")
def _(r, i):
    """A crack runs through the iron, and light comes out of it."""
    s = 0.75
    light = curve([(0, 0), (0.1, 1), (s, 0, 1)], s)
    return room(mix(s, (snap(r, s, 860 + 110 * i, 1.5), 1.2), (stone(r, 0.4, 1.7 + 0.3 * i, 1.2), 0.8), (clank(r, 262 + 20 * i, 0.5, 0.2, 0.6), 0.45), (thump(0.3, 210, 66, 0.025, 0.05, 4), 0.8), (roar(r, s, 520, 2.0, light), 0.6, 0.02), (gravel(r, 0.6, curve([(0, 90), (0.6, 6)], 0.6), 0.05, 0.3), 0.4, 0.03)), 0.8, 0.22, 0.45, 0.01, 2 + i)


@sound("forge.break", 2.1, -10.5, 1, most=1, weight=9, spare="library.burst")
def _(r, i):
    """Cracks from all sides, then the mould flies apart. The blow is at 0.25 s."""
    s, hit = 2.1, 0.25
    n = s - hit
    run = [(snap(r, 0.2, 700 + 260 * k, 1.0), 0.45 + 0.12 * k, 0.055 * k) for k in range(4)]
    return room(mix(s, *run, (turned(dust(r, hit, 5200, 500, 0.07)), 0.7), (boom(r, n, 220, 32, 0.26, 4.8, 6200), 1.3, hit), (clank(r, 196, 1.6, 1.5, 1.0), 0.5, hit), (shatter(r, n, 1.7), 0.45, hit), (stone(r, 0.9, 3.4, 1.2), 0.8, hit), (gravel(r, n, curve([(0, 170), (0.5, 60), (n, 4, 1)], n), 0.12, 0.9), 0.5, hit),
                    (choir(r, n, ["D3", "A3", "D4", "F4", "A4"], "a", 0.05, 1.15), 1.0, hit), (horns(r, 1.4, ["D3", "A3", "D4"], 0.02, 1.2), 0.6, hit), (roar(r, n, 260, 2.0, curve([(0, 0), (0.04, 1), (n, 0, 1.4)], n)), 1.0, hit), (chords(r, n, ["D4", "A4", "D5"], bell, 0.0, life=2.2, hard=0.2), 0.4, hit), (deep(r, n, fall(n, 0.6), 80), 1.4, hit)), 2.2, 0.28, 0.45, 0.018, 9)


# ═════════════ the four beats: it melts, it glows, it strains, it opens ═════════════


def boiling(r, s, rate, low_, high_):
    """Fat slow bubbles in something as heavy as honey."""
    return scatter(r, s, rate, lambda r, _: blob(r, r.uniform(0.09, 0.2), r.uniform(low_, high_), r.uniform(low_, high_) * 1.9, r.uniform(0.6, 1.5)) * r.uniform(0.25, 1))


@sound("forge.sizzle", 1.65, -16.5, 3, most=5, gap=0.04, weight=3, spare="library.pour")
def _(r, i):
    """Cold bronze falls into white metal."""
    s = 1.65
    a = curve([(0, 0.3), (0.03, 1), (0.5, 0.42), (s, 0, 1)], s) * (0.72 + 0.5 * np.clip(drift(r, s, 34), -0.8, 1.2))
    fry = high(white(r, s), 2300) * 0.3 + band(white(r, s), curve([(0, 6400), (0.2, 4300 - 260 * i), (s, 2700)], s, log=True), 1.3) * 0.55
    return room(mix(s, (blob(r, 0.36, 400 - 24 * i, 62, 1.9), 0.95), (thump(0.3, 210, 58, 0.028, 0.05, 3.6), 0.8), (splash(r, 0.5, 1.2), 0.5), (fry * a, 0.85), (sizzle(r, s, curve([(0, 1300), (0.35, 520), (s, 40, 1)], s)) * a, 0.85), (crackle(r, s, curve([(0, 220), (s, 24, 1)], s)) * a, 0.55),
                    (boiling(r, s, curve([(0, 34), (s, 7, 1)], s), 110, 260) * curve([(0, 1), (0.5, 0.75), (s, 0.2)], s), 0.6, 0.06), (roar(r, s, 330, 1.7, curve([(0, 0), (0.06, 1), (0.8, 0.2), (s, 0)], s)), 0.55)), 0.7, 0.17, 0.5, 0.01, 2 + i)


@sound("forge.simmer", 4.0, -25, 1, most=1, weight=2, long=True, spare="fire.crackle")
def _(r, i):
    s = 4.5
    return endless(mix(s, (boiling(r, s, 9, 150, 330), 0.7), (bubbles(r, s, 16, 240, 700), 0.35), (roar(r, s, 230, 1.2, 0.7 + 0.2 * drift(r, s, 2)), 0.6), (crackle(r, s, 30), 0.7), (sizzle(r, s, 46), 0.45)))


@sound("forge.boil", 4.0, -18.5, 1, most=1, weight=3, long=True, spare="fire.crackle")
def _(r, i):
    """The same, thick and hot."""
    s = 4.5
    spit = band(white(r, s), 3900 * (1 + 0.15 * drift(r, s, 3)), 1.6) * np.clip(0.45 + 0.6 * drift(r, s, 11), 0.05, 1.4)
    return endless(mix(s, (boiling(r, s, 30, 78, 230), 1.25), (boiling(r, s, 14, 180, 420), 0.5), (roar(r, s, 200, 1.6, 0.85 + 0.25 * drift(r, s, 2.4)), 1.1), (crackle(r, s, 125), 1.0), (sizzle(r, s, 190), 0.6), (spit, 0.2), (low(tinted(r, s, 4), 120), 0.9)))


def groaning(r, s, points, tones, life=0.09):
    """Stone or iron that is pushed too hard: it sticks, slips, sticks again. points: how often a second."""
    slip = np.diff(np.floor(np.cumsum(curve(points, s) * (1 + 0.25 * drift(r, s, 14))) / SR), prepend=0)
    tones = np.array(tones, float)
    body = modes(0.3, tones * r.uniform(0.98, 1.02, len(tones)), life * (tones[0] / tones) ** 0.35, np.linspace(1, 0.45, len(tones)), r)
    hits = (slip > 0) * r.uniform(0.55, 1.0, len(slip))
    return np.convolve(hits, body)[: count(s)]


@sound("forge.strain", 4.0, -20, 1, most=1, weight=4, long=True, spare="seal.hum")
def _(r, i):
    """Something very big pushes from inside, without a pause."""
    s = 4.5
    t = clock(s)
    beat = 0.62 + 0.38 * np.maximum(0, np.sin(TAU * 4 * t)) ** 2
    tone = sum(g * saw(np.full(count(s), f)) for f, g in ((55.0, 1), (58.25, 0.8), (82.5, 0.5), (110.25, 0.35)))
    return endless(mix(s, (low(tinted(r, s, 5), 105) * beat, 1.7), (low(bite(tone, 1.3), 420 * (1 + 0.3 * drift(r, s, 1.5)), 1.2) * beat, 0.4), (groaning(r, s, [(0, 26), (2.2, 34), (s, 26)], [92, 139, 214, 331, 498, 760, 1130]), 0.6), (band(white(r, s), 2900, 1.2) * (0.6 + 0.4 * drift(r, s, 6)), 0.5), (gravel(r, s, 16, 0.05, 0.25), 0.8)))


@sound("forge.groan", 1.35, -18, 4, most=2, gap=0.12, weight=3, spare="gate.rise")
def _(r, i):
    """The great stones of the hearth move against each other."""
    s = 1.35
    a = curve([(0, 0), (0.18, 1), (0.85, 0.8), (s, 0, 1)], s)
    way = [[(0, 16), (0.7, 44), (s, 20)], [(0, 38), (0.5, 22), (s, 50)], [(0, 24), (s, 60)], [(0, 52), (0.8, 18), (s, 14)]][i]
    size = [1.0, 0.86, 1.14, 0.94][i]
    return room(mix(s, (groaning(r, s, way, np.array([88, 131, 207, 318, 476, 690, 1040, 1530]) * size, 0.12) * a, 1.0), (band(white(r, s), curve([(0, 1300 * size), (0.7, 2300 * size), (s, 1200 * size)], s, log=True), 1.6) * a * np.clip(0.4 + 0.7 * drift(r, s, 38), 0, 1.5), 0.55), (band(tinted(r, s, 3), curve([(0, 170 * size), (0.7, 300 * size), (s, 190 * size)], s, log=True), 5) * a, 1.6), (low(tinted(r, s, 4), 110) * a, 1.0),
                    (gravel(r, s, curve([(0, 10), (0.6, 46), (s, 4)], s), 0.06, 0.35), 1.0), (clank(r, 236 * size, 0.6, 0.16, 0.3), 0.18, 0.55)), 1.1, 0.24, 0.35, 0.012, 3 + i)


@sound("forge.steam", 0.95, -20, 4, most=3, gap=0.06, weight=2, spare="library.pour")
def _(r, i):
    """A white jet shoots out of a crack."""
    s = 0.95
    a = curve([(0, 0), (0.012, 1), (0.22 + 0.05 * i, 0.72), (s, 0, 1.6)], s) * (0.9 + 0.2 * drift(r, s, 40))
    f = [5200, 4500, 6000, 3900][i]
    air = band(white(r, s), curve([(0, f), (0.25, f * 1.15), (s, f * 0.62)], s, log=True), 1.1) + 0.45 * high(white(r, s), 6800) + 0.6 * band(white(r, s), 1500, 0.8)
    edge = sine(curve([(0, f * 0.34), (0.2, f * 0.46), (s, f * 0.32)], s, log=True) * (1 + 0.01 * drift(r, s, 30))) * curve([(0, 0), (0.1, 1), (0.4, 0.3), (s, 0)], s)
    return room(mix(s, (air * a, 1), (edge, 0.045), (thump(0.12, 260, 120, 0.012, 0.016, 2.6), 0.5), (tick(r, 2600, 0.002, 0.03), 0.6)), 0.6, 0.16, 0.6, 0.01, 2 + i)


@sound("forge.rivet", 0.5, -19, 3, most=3, gap=0.06, weight=2, spare="loot.drop")
def _(r, i):
    """A bolt cannot hold any longer and flies through the hall."""
    s = 0.5
    f = [1240, 1010, 1430][i]
    fly = sine(curve([(0, f * 1.9), (0.3, f * 1.1), (s, f * 0.9)], s, log=True)) * curve([(0, 0), (0.02, 1), (0.34, 0, 1)], s)
    return room(mix(s, (clank(r, f, 0.4, 0.14, 1.4), 0.8), (thump(0.16, 300, 110, 0.014, 0.022, 4), 0.9), (tick(r, 3200, 0.002, 0.03), 0.9), (fly, 0.1, 0.02), (band(white(r, 0.3), 5000, 1.2) * fall(0.3, 0.06), 0.5, 0.01), (clank(r, f * 0.8, 0.14, 0.05, 0.7), 0.35, 0.33)), 0.9, 0.24, 0.55, 0.012, 4 + i)


def climbing(r, s):
    """Everything goes up at once: the ground, the iron, the air. It ends at its loudest."""
    up = curve([(0, 0.05), (s * 0.5, 0.3), (s, 1, -1.6)], s)
    f = curve([(0, 73.4), (s * 0.6, 110, -0.4), (s, 293.7, -1.2)], s, log=True)
    turn = np.cumsum(curve([(0, 6), (s, 26, -1)], s)) / SR
    shake_ = 0.6 + 0.4 * np.sin(TAU * turn)
    pack = saw(f) * 0.5 + saw(f * 1.0595) * 0.4 + saw(f * 1.5) * 0.35 + saw(f * 2.007) * 0.25
    n, gap, at = 0, s * 0.2, 0.0
    beats = []
    while at < s - 0.03:
        beats.append((drum(0.4, 50 + 26 * at / s, 0.06), 0.35 + 0.75 * at / s, at))
        at, n = at + max(0.045, gap), n + 1
        gap *= 0.8
    return room(mix(s, *beats, (low(bite(pack, 1.3), curve([(0, 260), (s, 5200, -1.2)], s, log=True), 1.0) * up * shake_, 0.62), (band(white(r, s), curve([(0, 420), (s, 7200, -1)], s, log=True), 0.8) * up, 2.6), (low(tinted(r, s, 4), curve([(0, 90), (s, 260)], s)) * up, 0.8),
                    (groaning(r, s, [(0, 20), (s, 120)], [96, 143, 231, 352, 520]) * up, 0.5), (roar(r, s, 260, 1.8, up), 0.65), (sizzle(r, s, curve([(0, 60), (s, 900)], s)) * up, 0.8), (choir(r, s, ["D3", "Eb3", "A3"], "ua", s * 0.8, 1.2) * up, 0.7)), 0.5, 0.12, 0.5)


@sound("forge.climb", 2.0, -12.5, 1, most=1, weight=8, tune=True, spare="forge.rise")
def _(r, i):
    return climbing(r, 2.0)


@sound("forge.climbShort", 1.0, -12.5, 1, most=1, weight=8, tune=True, spare="library.tug")
def _(r, i):
    return climbing(r, 1.0)


@sound("forge.cool", 2.7, -24, 1, most=1, weight=2, spare="fire.crackle")
def _(r, i):
    """It is quiet again. Iron ticks as it cools."""
    s = 2.7
    ticks = scatter(r, s, curve([(0, 13), (1.0, 6), (s, 1)], s), lambda r, _: clank(r, r.uniform(1300, 2900), 0.12, 0.04, 0.5) * r.uniform(0.2, 0.9))
    air = band(white(r, s), curve([(0, 4200), (s, 2300)], s, log=True), 1.2) * curve([(0, 0.8), (0.9, 0.25), (s, 0)], s)
    return room(mix(s, (ticks, 0.7), (air, 0.4), (crackle(r, s, curve([(0, 40), (s, 5)], s)), 0.55), (sizzle(r, s, curve([(0, 90), (s, 4)], s)), 0.4), (roar(r, s, 190, 1.1, curve([(0, 0.6), (s, 0)], s)), 0.4)), 1.2, 0.26, 0.5)


RANKS = ["F", "E", "D", "C", "B", "A", "S", "SS"]
LONG = [1.3, 1.5, 1.75, 2.0, 2.4, 2.9, 3.5, 4.4]
LOUDER = [-13.4, -12.9, -12.4, -11.9, -11.4, -10.9, -10.3, -9.7]


def opening(r, k, s):
    """The same blow for every rank. Each rank adds something under it, around it and behind it."""
    big = k / 7
    parts = [
        (boom(r, s, 190 + 30 * big, 46 - 15 * big, 0.12 + 0.2 * big, 4.6, 3200 + 3800 * big), 1.0),
        (slap(r, 0.14, 900, 0.016, 0.7), 1.6),
        (snap(r, 0.4, 1900 - 500 * big, 1.0 + big), 0.75),
        (thump(0.5, 260, 56 - 10 * big, 0.034, 0.08 + 0.05 * big, 5.0), 1.0),
        (high(white(r, 0.5), 1500) * (0.75 * fall(0.5, 0.01) + 0.25 * fall(0.5, 0.05 + 0.05 * big)), 2.0),
        (band(white(r, s), curve([(0, 4200), (s, 1100)], s, log=True), 0.8) * fall(s, 0.1 + 0.16 * big), 1.5),
    ]
    if k >= 1:
        parts += [(clank(r, 262 - 9 * k, min(s, 1.6), 0.3 + 0.5 * big, 1.6), 0.4 + 0.14 * big), (crackle(r, s, curve([(0, 260 + 200 * big), (s * 0.5, 40), (s, 3, 1)], s)), 0.7)]
    if k >= 2:
        parts += [(stone(r, 0.8, 2.6 + big), 0.7), (gravel(r, s, curve([(0, 90 + 90 * big), (s * 0.4, 40), (s, 3, 1)], s), 0.1, 0.8), 0.45, 0.02)]
    if k >= 3:
        parts += [(roar(r, s, 230, 1.7 + 0.5 * big, curve([(0, 0), (0.04, 1), (s * 0.35, 0.5), (s, 0, 1)], s)), 0.6 + 0.4 * big), (sizzle(r, s, curve([(0, 900), (s * 0.3, 220), (s, 6)], s)), 0.9)]
    if k >= 4:
        parts += [(drum(1.0, 42, 0.18), 0.8, 0.0), (deep(r, s, fall(s, 0.3 + 0.35 * big), 78), 1.5), (chords(r, s, ["D3", "A3"], bell, 0.0, life=2.0 + big, hard=0.15), 0.3)]
    if k >= 5:
        parts += [(choir(r, s, ["D3", "A3", "D4", "F4"], "a", 0.05, 1.25), 0.75), (horns(r, min(s, 1.5), ["D2", "A2", "D3"], 0.02, 1.0), 0.5), (crash(r, 1.4, 0.24), 0.55)]
    if k >= 6:
        parts += [(boom(r, s - 0.3, 150, 28, 0.36, 4.6, 2600), 0.55, 0.3), (shatter(r, s, 1.9), 0.6, 0.02), (strings(r, s, ["D2", "A2", "D3", "A3"], curve([(0, 0), (0.1, 1), (s * 0.5, 0.6), (s, 0)], s), 1500), 0.5)]
    if k >= 7:
        parts += [(boom(r, s - 0.62, 130, 25, 0.5, 4.8, 2200), 0.6, 0.62), (choir(r, s - 0.3, ["A3", "D4", "F4", "A4", "D5"], "oa", 0.2, 1.1), 0.6, 0.3), (chords(r, s, ["D4", "A4", "D5"], bell, 0.0, life=3.0, hard=0.2), 0.3, 0.04), (rustle(r, s, curve([(0, 60), (1.0, 260), (s, 20)], s), 0.9), 0.2)]
    return room(mix(s, *parts), 0.7 + 2.3 * big, 0.17 + 0.15 * big, 0.4, 0.012 + 0.01 * big, 3 + k)


for k, rank in enumerate(RANKS):

    @sound(f"burst.{rank}", LONG[k], LOUDER[k], 1, most=1, weight=8 + k // 4, spare="any.boom" if k < 4 else "any.boom.big")
    def _(r, i, k=k):
        return opening(r, k, LONG[k])


@sound("burst.devil", 4.8, -9.8, 1, most=1, weight=10, spare="any.boom.big")
def _(r, i):
    """What comes out now was not made. It was let in."""
    s = 4.8
    a = arc(s - 0.2, 0.07, 0.45)
    return room(mix(s, (opening(r, 7, s), 0.8), (fiend(r, s - 0.2, [(0, 39), (0.4, 74, 1), (1.7, 62), (s - 0.2, 27)], a, 2.6, "oaoeu", 1.0, 0.45, 1.414), 0.8, 0.14), (choir(r, s, ["D2", "Eb2", "A2", "Eb3"], "ou", 0.1, 1.5), 0.8), (hiss(r, 1.6, arc(1.6, 0.1, 0.4)), 0.25, 0.3)), 3.0, 0.3, 0.38, 0.02, 11)


# ═════════════ the first rebirth: ink runs out, blank pages close around you, and you stand there new ═════════════


@sound("reborn.scene", 5.2, -12.5, 1, most=2, weight=10, tune=True, spare="ui.reborn")
def _(r, i):
    """0.35 pages rise and circle, 1.7 they close, 2.1 it bursts open, 2.2 the robe is painted again, 3.2 it fades."""
    s, at = 5.2, 2.1
    breath = band(white(r, 0.75), curve([(0, 380), (0.6, 1500), (0.75, 1100)], 0.75, log=True), 1.5) * curve([(0, 0), (0.55, 1, -0.6), (0.75, 0)], 0.75)
    low_ = low(tinted(r, 2.0, 4), 130) * curve([(0, 0), (0.4, 0.7), (1.6, 1), (1.78, 0.12), (2.0, 0)], 2.0)
    wet = scatter(r, 1.3, curve([(0, 22), (0.6, 12), (1.3, 2)], 1.3), lambda r, _: blob(r, r.uniform(0.1, 0.2), r.uniform(320, 620), r.uniform(120, 190), 1.4) * r.uniform(0.3, 1))
    turn = np.cumsum(curve([(0, 1.3), (1.35, 6.5, -0.6)], 1.45)) / SR
    circle = 0.45 + 0.55 * np.maximum(0, np.sin(TAU * turn)) ** 1.5
    up = curve([(0, 0), (0.25, 0.45), (1.25, 1), (1.45, 0.1)], 1.45)
    pages = rustle(r, 1.45, curve([(0, 90), (1.3, 620)], 1.45)) * up * circle
    wind = band(white(r, 1.45), curve([(0, 420), (1.35, 2100)], 1.45, log=True) * (0.8 + 0.4 * circle), 1.4) * up * circle
    closing = groaning(r, 0.42, [(0, 60), (0.36, 130), (0.42, 40)], [610, 930, 1420, 2100, 3050], 0.02) * curve([(0, 0.4), (0.3, 1), (0.42, 0)], 0.42)
    crease = rustle(r, 0.42, curve([(0, 420), (0.42, 60)], 0.42)) * curve([(0, 1), (0.42, 0.05)], 0.42)
    drawn = choir(r, 2.05, ["D3", "A3"], "u", 1.4, 1.2) * curve([(0, 0), (1.5, 1), (1.8, 0.25), (2.05, 0)], 2.05)
    out = s - at
    flying = rustle(r, 2.4, curve([(0, 1500), (0.5, 520), (2.4, 12, 1)], 2.4)) * curve([(0, 1), (0.8, 0.5), (2.4, 0, 1)], 2.4)
    gold = ["D3", "A3", "D4", "F#4", "A4"]
    warm = strings(r, out, gold, curve([(0, 0), (0.12, 1), (1.2, 0.75), (out, 0, 1)], out), 2700)
    paint = stroke(r, 1.0, 700, 2600, 0.9) + 0.7 * band(white(r, 1.0), curve([(0, 900), (0.55, 3400), (1.0, 1500)], 1.0, log=True), 1.6) * curve([(0, 0), (0.12, 1), (0.8, 0.8), (1.0, 0)], 1.0) * (0.7 + 0.5 * drift(r, 1.0, 60))
    shine = chords(r, 2.2, ["D5", "F#5", "A5", "D6"], bell, 0.16, life=2.2, hard=0.12)
    return room(mix(s, (breath, 0.9), (low_, 1.4), (wet, 0.55, 0.02), (drawn, 0.55), (pages, 1.15, 0.35), (wind, 1.25, 0.35), (closing, 0.55, 1.66), (crease, 0.55, 1.66),
                    (boom(r, 2.4, 180, 34, 0.3, 4.2, 6200), 1.25, at), (slap(r, 0.14, 1100, 0.014, 0.8), 1.0, at), (thump(0.8, 170, 49, 0.05, 0.16, 3.8), 0.9, at), (flying, 1.1, at), (horns(r, 2.6, gold, 0.03, 1.2), 0.95, at + 0.02), (choir(r, out, ["D4", "F#4", "A4", "D5"], "oa", 0.12, 1.1), 0.95, at), (warm, 0.8, at),
                    (crash(r, 1.8, 0.35), 0.4, at), (paint, 0.6, at + 0.1), (shine, 0.3, 3.0)), 1.9, 0.27, 0.55, 0.014, 6)


@sound("reborn.quill", 0.75, -17, 2, most=4, gap=0.05, weight=6, climb=True, spare="emblem.set")
def _(r, i):
    """A golden quill snaps open behind your back."""
    s = 0.75
    f = note("D5") * (1 if i == 0 else 1.002)
    fan = scatter(r, 0.14, curve([(0, 220), (0.14, 90)], 0.14), lambda r, _: slap(r, 0.05, r.uniform(2200, 5200), 0.004, 1.2) * r.uniform(0.4, 1))
    return room(mix(s, (whoosh(r, 0.22, 900, 4200, 2600, 0.6), 0.55), (fan, 0.9, 0.02), (slap(r, 0.1, 2400, 0.006, 1.0), 1.0, 0.1), (bar(r, f, 0.6, 0.5, 0.35), 0.75, 0.1), (shing(r, f * 2, 0.5, 0.22), 0.4, 0.1), (thump(0.2, 260, 120, 0.014, 0.025, 2.5), 0.45, 0.1)), 1.0, 0.24, 0.6, 0.012, 4 + i)
