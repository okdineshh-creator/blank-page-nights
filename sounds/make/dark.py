"""The night the library goes dark: every sound of the devil beast's own scene."""
from effects import horns, sound
from fires import tear
from loop import choir, crash
from parts import *


@sound("library.dark", 1.6, -16.5, 1, most=1, weight=6)
def _(r, i):
    s = 1.6
    a = curve([(0, 0), (0.05, 1), (1.0, 0.6), (s, 0, 1)], s)
    hum = sum(saw(note(n) * curve([(0, 1), (1.3, 0.42, 1), (s, 0.4)], s, log=True), start=r.uniform(0, 1)) for n in ("D3", "A3", "Eb4"))
    air = band(white(r, s), curve([(0, 2600), (1.2, 180)], s, log=True), 1.2)
    return room(mix(s, (low(hum, curve([(0, 1900), (1.2, 170)], s, log=True), 0.9) * a, 0.5), (air * a, 0.7), (thump(0.9, 130, 36, 0.12, 0.25, 3), 0.8)), 1.6, 0.3, 0.3)


@sound("library.out", 0.42, -19, 2, most=4, gap=0.02)
def _(r, i):
    s = 0.42
    puff = band(white(r, s), curve([(0, 1500), (0.2, 260)], s, log=True), 1.0) * fall(s, 0.05)
    return room(mix(s, (thump(0.22, 210, 84, 0.03, 0.05, 2.4), 0.9), (puff, 1.1), (glass(r, 640 + 40 * i, s, 0.24, 0.2), 0.3), (sizzle(r, 0.3, curve([(0, 160), (0.3, 5, 2)], 0.3)), 0.25, 0.02)), 1.0, 0.3, 0.35)


@sound("library.heart", 0.9, -13.5, 1, most=1, weight=6)
def _(r, i):
    s = 0.9
    one = lambda top, bottom: mix(0.5, (thump(0.5, top, bottom, 0.05, 0.13, 3.4), 1), (low(tinted(r, 0.5, 5), 170) * fall(0.5, 0.09), 1.3), (slap(r, 0.5, 430, 0.022, 0.7), 1.7), (thump(0.2, 420, 130, 0.02, 0.035, 4), 0.5))
    return room(mix(s, (one(118, 41), 1.1), (one(138, 50), 0.72, 0.21)), 1.5, 0.28, 0.2, 0.02, 5)


@sound("library.eyes", 1.0, -17, 1, most=2, weight=4)
def _(r, i):
    s = 1.0
    peel = band(white(r, s), curve([(0, 700), (0.35, 2700), (s, 1200)], s, log=True), 1.6) * np.clip(low(white(r, s), 60) * 9, 0, 1) * curve([(0, 0), (0.12, 1), (0.6, 0.3), (s, 0)], s)
    wet = [(blob(r, 0.2, r.uniform(420, 760), r.uniform(150, 230), 1.0), r.uniform(0.4, 0.8), 0.05 + 0.06 * k) for k in range(5)]
    glow = sum(sine(note(n) * (1 + 0.004 * drift(r, s, 4))) for n in ("D5", "Eb5", "A5")) * curve([(0, 0), (0.3, 0), (0.55, 1), (s, 0, 1)], s)
    return room(mix(s, (peel, 1.0), *wet, (glow, 0.1), (low(tinted(r, s, 5), 120) * curve([(0, 0), (0.4, 1), (s, 0)], s), 1.0)), 0.9, 0.2, 0.5)


@sound("library.crush", 0.5, -14, 1, most=1, weight=5)
def _(r, i):
    s = 0.5
    a = curve([(0, 0.02), (0.34, 1, -2.4), (0.36, 0), (s, 0)], s)
    suck = band(white(r, s), curve([(0, 300), (0.36, 5200, -1)], s, log=True), 1.1) * a
    squeeze = zap(r, 0.36, 300, 3000) * curve([(0, 0), (0.33, 1, -1), (0.36, 0)], 0.36)
    return mix(s, (suck, 1.6), (squeeze, 0.35), (turned(shatter(r, 0.36, 1.0)), 0.7), (tick(r, 3200, 0.002), 1.0, 0.36), (thump(0.13, 260, 70, 0.02, 0.03, 4), 1.0, 0.36))


@sound("library.tear", 0.95, -12.5, 1, most=1, weight=7)
def _(r, i):
    s = 0.95
    return room(mix(s, (snap(r, 0.6, 900, 2.0), 0.9), (tear(r, 0.75, 0.62), 1.4), (tear(r, 0.6, 1.1), 0.6, 0.06), (whoosh(r, 0.8, 110, 620, 150, 0.3, 0.8, 0.05, 1.0), 1.0), (thump(0.6, 160, 44, 0.05, 0.12, 4), 1.0)), 1.5, 0.28, 0.45)


@sound("library.grip", 0.6, -14.5, 2, most=2, weight=5)
def _(r, i):
    s = 0.6
    claws = [(mix(0.2, (wood(r, 300 + 30 * k, 0.2, 0.05, 1.3), 0.7), (tick(r, 1900 + 200 * k, 0.003, 0.04), 0.8), (stone(r, 0.18, 0.7, 1.2), 0.6)), 0.8, 0.028 * k + r.uniform(0, 0.008)) for k in range(4)]
    return room(mix(s, *claws, (thump(0.3, 190, 60, 0.03, 0.06, 4), 1.0), (tear(r, 0.35, 0.7) * fall(0.35, 0.12), 0.7, 0.05)), 0.9, 0.22, 0.4)


@sound("library.rip", 1.3, -12, 1, most=1, weight=7)
def _(r, i):
    s = 1.3
    a = curve([(0, 0), (0.1, 0.7), (0.8, 1), (1.05, 0.5), (s, 0)], s)
    groan = band(tinted(r, s, 3), curve([(0, 90), (0.9, 210), (s, 150)], s), 2.2) * (0.5 + 0.7 * drift(r, s, 16)) * 6
    return room(mix(s, (tear(r, 1.1, 0.5), 1.4), (tear(r, 0.9, 0.85), 0.8, 0.12), (groan * a, 1.0), (low(tinted(r, s, 5), 110) * a, 1.8), (gravel(r, 1.1, 60, 0.2, 0.9), 0.4, 0.1), (throat(r, curve([(0, 48), (0.9, 74), (s, 60)], s), s, "uo", 2.2, 1.0, 0.5) * a, 0.6)), 1.5, 0.26, 0.4)


@sound("library.leap", 1.0, -13, 1, most=1, weight=6)
def _(r, i):
    s = 1.0
    a = curve([(0, 0), (0.3, 1, -1), (s, 0, 1.4)], s)
    return room(mix(s, (whoosh(r, 0.95, 90, 760, 130, 0.42, 0.8, 0.12, 1.1), 1.5), (roar(r, s, 280, 1.5, a), 0.9), (thump(0.4, 170, 52, 0.04, 0.07, 4), 0.9), (rustle(r, s, 700, 0.8) * a, 0.6), (low(tinted(r, s, 5), 130) * a, 1.2)), 1.0, 0.22, 0.4)


@sound("library.slam", 2.4, -9.8, 1, most=1, weight=9)
def _(r, i):
    s = 2.4
    boards = [(wood(r, f, 0.5, 0.1, 1.4), 0.7, at) for f, at in ((150, 0.01), (210, 0.05), (118, 0.09), (260, 0.16))]
    pages = [(flap(r, 0.16, r.uniform(500, 1300)), r.uniform(0.25, 0.6), 0.12 + r.uniform(0, 0.9)) for _ in range(18)]
    return room(mix(s, (boom(r, s, 170, 31, 0.32, 4.8, 3400), 1.3), (stone(r, 1.0, 3.6, 1.2), 0.8), *boards, (gravel(r, 1.8, curve([(0, 130), (1.8, 4, 2)], 1.8)), 0.6, 0.06), *pages, (low(tinted(r, s, 5), 70) * fall(s, 0.5), 1.8)), 2.2, 0.28, 0.35, 0.018, 5)


@sound("library.devil", 5.4, -10.2, 1, most=1, weight=10, tune=True)
def _(r, i):
    s = 5.4
    # D minor, a step up into the dark, and home on a chord as wide as the hall
    falls = [(0.0, 0.62, ["D2", "D3", "F3", "A3"]), (0.62, 0.62, ["Eb2", "Eb3", "G3", "Bb3"]), (1.24, 0.5, ["C2", "C3", "Eb3", "G3"]), (1.74, 3.5, ["D2", "D3", "A3", "D4", "F4", "A4"])]
    parts = []
    for at, long, names in falls:
        last = long > 1
        parts += [
            (horns(r, long + (0 if last else 0.12), names, 0.04, 1.35), 1.7 if last else 1.5, at),
            (choir(r, long + 0.25, [n for n in names if n[-1] in "34"] + (["D5"] if last else []), "oa", 0.12, 1.2), 0.85, at),
            (boom(r, 1.2, 165, 38, 0.2, 4.2, 3000), 1.0 if last else 0.75, at),
            (bell(r, note(names[0]), 3.0 if last else 1.0, 3.4, 0.55), 0.5, at),
        ]
    parts += [(thump(0.3, 150, 58, 0.03, 0.06, 4), 0.3 + 0.08 * k, 1.2 + 0.085 * k) for k in range(6)]
    parts += [(crash(r, 2.6, 0.5), 0.45, 1.74), (roar(r, 3.4, 230, 1.5, curve([(0, 0), (0.08, 1), (3.4, 0, 1.5)], 3.4)), 0.45, 1.74), (throat(r, curve([(0, 44), (0.4, 62), (2.4, 40)], 2.4), 2.4, "ou", 2.4, 1.0, 0.4) * curve([(0, 0), (0.2, 1), (2.4, 0, 1)], 2.4), 0.4, 2.2)]
    return room(mix(s, *parts), 2.9, 0.36, 0.45, 0.02, 11)


@sound("library.drop", 0.9, -13.5, 1, most=1, weight=6)
def _(r, i):
    s = 0.9
    links = [(clank(r, r.uniform(620, 1500), 0.4, 0.22, 0.8), r.uniform(0.2, 0.42), 0.015 + 0.05 * k + r.uniform(0, 0.03)) for k in range(9)]
    return room(mix(s, (thump(0.5, 190, 58, 0.035, 0.08, 4), 1.1), (wood(r, 170, 0.4, 0.09, 1.2), 0.8), (rustle(r, 0.5, 380, 0.8) * fall(0.5, 0.12), 0.6), *links), 1.2, 0.26, 0.5)


@sound("library.chain", 0.75, -13, 2, most=3, weight=6)
def _(r, i):
    s = 0.75
    flying = [(clank(r, r.uniform(1100, 2900), 0.25, 0.12, 0.7), r.uniform(0.15, 0.35), 0.05 + r.uniform(0, 0.4)) for _ in range(9)]
    return room(mix(s, (clank(r, 520 + 70 * i, s, 0.5, 1.3), 0.9), (snap(r, 0.4, 2300, 1.0), 0.9), (thump(0.25, 260, 84, 0.02, 0.04, 4), 0.8), (bar(r, 1240 + 160 * i, 0.6, 0.35, 0.8), 0.25), *flying), 1.1, 0.26, 0.6)


@sound("library.stamp", 0.5, -12.5, 1, most=2, weight=6)
def _(r, i):
    s = 0.5
    return room(mix(s, (thump(0.4, 240, 56, 0.025, 0.07, 4.6), 1.2), (slap(r, 0.3, 1100, 0.014, 0.6), 2.4), (wood(r, 330, 0.3, 0.07, 1.3), 1.0), (clank(r, 420, 0.4, 0.22, 0.6), 0.3), (blob(r, 0.16, 460, 170, 0.8), 0.35, 0.02)), 0.8, 0.22, 0.4)
