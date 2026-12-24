"""Footsteps, the book, the small voices of the knights and a voice for every boss."""
from effects import LIST, sound  # noqa: F401
from parts import *


def steps(name, make, loud=-27):
    sound("step." + name, 0.2, loud, 4, most=2, gap=0.09)(make)


steps("stone", lambda r, i: mix(0.2, (thump(0.2, 190 + 14 * i, 92, 0.012, 0.014, 2), 0.7), (slap(r, 0.2, 1700 + 160 * i, 0.006), 1.1), (gravel(r, 0.2, 30), 0.3)))
steps("wood", lambda r, i: mix(0.2, (wood(r, 210 + 16 * i, 0.2, 0.09, 0.5), 1), (thump(0.2, 150, 84, 0.012, 0.016, 2), 0.5), (slap(r, 0.2, 900, 0.006), 0.7)))
steps("leaf", lambda r, i: mix(0.2, (rustle(r, 0.2, 700, 0.9) * fall(0.2, 0.04), 1), (thump(0.2, 140, 80, 0.012, 0.014, 2), 0.35), (band(white(r, 0.2), 2300, 0.8) * fall(0.2, 0.022), 0.4)))
steps("snow", lambda r, i: mix(0.2, (scatter(r, 0.2, curve([(0, 900), (0.2, 100)], 0.2), lambda r, _: slap(r, 0.01, r.uniform(900, 3200), 0.0012)) * fall(0.2, 0.05), 1), (low(white(r, 0.2), 700) * fall(0.2, 0.02), 0.6)))
steps("grass", lambda r, i: mix(0.2, (band(white(r, 0.2), 2900 + 200 * i, 0.7) * curve([(0, 0), (0.02, 1), (0.2, 0, 3)], 0.2), 0.8), (thump(0.2, 130, 76, 0.012, 0.015, 2), 0.5)))


@sound("book.flip", 0.26, -25, 5, most=3, gap=0.05)
def _(r, i):
    s = 0.26
    f = [1000, 1150, 900, 1250, 1070][i]
    return mix(s, (band(white(r, s), curve([(0, f), (0.1, f * 2.9), (s, f * 1.5)], s, log=True), 1.0) * curve([(0, 0), (0.09, 1), (s, 0, 2)], s), 1), (flap(r, 0.09, f), 0.6, 0.1), (rustle(r, s, 260) * fall(s, 0.08), 0.6))


@sound("book.open", 0.9, -20, 1)
def _(r, i):
    s = 0.9
    pages = [(flap(r, 0.1, 900 + 90 * k), 0.45, 0.16 + 0.055 * k) for k in range(8)]
    return room(mix(s, (thump(0.3, 170, 88, 0.02, 0.03), 0.8), (wood(r, 190, 0.2, 0.09), 0.4), *pages, (bar(r, note("A5"), 0.6, 0.8, 0.04), 0.25, 0.3), (bar(r, note("D6"), 0.5, 0.8, 0.04), 0.25, 0.38)), 0.8, 0.26, 0.7)


@sound("book.close", 0.4, -21, 1)
def _(r, i):
    s = 0.4
    return mix(s, (flap(r, 0.14, 700), 0.7), (thump(0.25, 190, 84, 0.02, 0.03, 3), 1, 0.09), (slap(r, 0.1, 900, 0.008), 1, 0.09))


@sound("guide.step", 0.3, -25, 1, climb=True)
def _(r, i):
    return mix(0.3, (bar(r, note("D6"), 0.3, 0.4, 0.06), 0.8), (drop(r, 700, 0.1, 1.5, 0.02), 0.3))


@sound("guide.done", 0.9, -20, 1)
def _(r, i):
    s = 0.9
    return room(mix(s, *[(bar(r, note(n), s, 0.9, 0.08), 0.6, 0.08 * k) for k, n in enumerate(["D5", "A5", "B5", "D6"])]), 0.9, 0.28, 0.8)


# ═════════════ voices ═════════════


def speak(r, sec, size, rough, breath, *parts, shake=0.012):
    """parts: (start, length, pitches, vowels). Nobody says a real word, but you hear the mood."""
    out = np.zeros(count(sec))
    for at, length, pitches, vowels in parts:
        steps_ = np.linspace(0, length, len(pitches))
        x = throat(r, curve(list(zip(steps_, pitches)), length, log=True), length, vowels, size, rough, breath, shake)
        x = x * curve([(0, 0), (min(0.025, length * 0.2), 1, 1), (length * 0.55, 0.8), (length, 0, 1)], length)
        out += mix(sec, (x, 1, at))
    return out / (np.max(np.abs(out)) + 1e-9)


@sound("foe.shout", 0.36, -20, 6, most=2, gap=0.22)
def _(r, i):
    lines = [((0, 0.13, (230, 300), "ua"), (0.13, 0.2, (320, 210), "a")), ((0, 0.26, (280, 360, 220), "ea"),), ((0, 0.12, (250, 250), "o"), (0.15, 0.18, (330, 230), "oa")),
             ((0, 0.3, (200, 330, 260), "ua"),), ((0, 0.1, (300, 280), "a"), (0.12, 0.1, (300, 280), "a"), (0.24, 0.11, (380, 300), "a")), ((0, 0.24, (340, 260), "ie"),)]
    return speak(r, 0.36, 0.82, 0.3, 0.3, *lines[i])


@sound("foe.hurt", 0.24, -21, 5, most=2, gap=0.16)
def _(r, i):
    lines = [(0, 0.18, (340, 210), "ao"), (0, 0.16, (290, 400, 300), "ea"), (0, 0.2, (380, 230), "au"), (0, 0.15, (310, 260), "o"), (0, 0.19, (420, 250), "eo")]
    return speak(r, 0.24, 0.8, 0.35, 0.35, lines[i])


@sound("foe.end", 0.7, -20.5, 4, most=2, gap=0.12)
def _(r, i):
    lines = [((0, 0.55, (400, 330, 150), "ao"),), ((0, 0.18, (320, 380), "a"), (0.2, 0.42, (380, 140), "au")), ((0, 0.6, (300, 430, 180), "eao"),), ((0, 0.5, (460, 190), "io"),)]
    return speak(r, 0.7, 0.85, 0.25, 0.35, *lines[i], shake=0.03)


def boss(name, size, rough, breath, hello, goodbye, extra, shake=0.012, life=1.0):
    """hello when it lands or grows angry, goodbye when it falls. extra(r, seconds) = what its body is made of."""
    for word, (sec, *parts), loud in ((".voice", hello, -14.5), (".end", goodbye, -15)):

        def make(r, i, sec=sec, parts=parts):
            return room(speak(r, sec, size, rough, breath, *parts, shake=shake) + extra(r, sec), life, 0.28, 0.45, 0.012, 4)

        sound(name + word, sec, loud, 1, most=1, weight=6)(make)


boss("dob", 1.15, 0.4, 0.25, (1.1, (0, 0.16, (165, 220), "o"), (0.2, 0.16, (165, 230), "o"), (0.42, 0.5, (220, 294, 165), "oa")), (1.3, (0, 0.3, (247, 196), "ua"), (0.32, 0.8, (196, 98), "ou")),
     lambda r, s: mix(s, *[(thump(0.3, 190, 82, 0.02, 0.05, 3), 0.7, t) for t in (0, 0.2, 0.42)]))
boss("crackbell", 1.6, 0.9, 0.3, (1.7, (0, 0.4, (98, 131), "oa"), (0.42, 1.1, (147, 196, 92), "aeo")), (2.0, (0, 1.7, (196, 147, 55), "aou")),
     lambda r, s: bell(r, 146.8, s, 2.4, 0.7) * 0.5 + bell(r, 155.6, s, 2.0, 0.2) * 0.3, life=1.6)
boss("edgewise", 0.85, 0.2, 0.8, (1.0, (0, 0.14, (262, 247), "e"), (0.17, 0.14, (277, 262), "e"), (0.34, 0.5, (330, 247, 208), "ie")), (1.2, (0, 0.9, (415, 233, 156), "ieo")),
     lambda r, s: mix(s, (slice_(r, 0.3, 1800, 8800, 0.2), 0.5, 0.05), (rustle(r, s, 200), 0.3)))
boss("grandmotherCrease", 1.05, 0.55, 0.5, (1.6, (0, 0.3, (196, 220), "u"), (0.36, 0.3, (220, 247), "o"), (0.72, 0.7, (262, 294, 175), "ea")), (1.8, (0, 1.5, (247, 220, 131), "aou")),
     lambda r, s: (rustle(r, s, 420) * swell_(s) * 0.7 + modes(s, [310, 480, 730], [0.5, 0.3, 0.2], [0.2, 0.15, 0.1], r)), shake=0.035, life=1.3)
boss("puffCullet", 1.2, 0.3, 0.6, (1.1, (0, 0.5, (147, 262, 247), "uo"), (0.52, 0.45, (262, 175), "ou")), (1.3, (0, 1.1, (330, 220, 110), "ou")),
     lambda r, s: bubbles(r, s, 30, 340, 1000) * 0.5 + glass(r, 698, s, 0.8, 0.1) * 0.25)
boss("kilnjaw", 1.9, 1, 0.5, (1.8, (0, 0.5, (73, 98), "oa"), (0.5, 1.1, (110, 131, 62), "aoo")), (2.0, (0, 1.8, (123, 82, 46), "aou")),
     lambda r, s: roar(r, s, 230, 1.2, swell_(s)) * 0.7 + crackle(r, s, 70) * 0.4, life=1.5)
boss("chainSal", 1.25, 0.7, 0.35, (1.4, (0, 0.17, (147, 165), "a"), (0.2, 0.17, (147, 165), "a"), (0.4, 0.17, (147, 165), "a"), (0.62, 0.6, (196, 220, 123), "ea")), (1.4, (0, 1.2, (220, 165, 92), "ao")),
     lambda r, s: scatter(r, s, 26, lambda r, _: clank(r, r.uniform(1100, 2200), 0.16, 0.14, 0.6) * 0.35))
boss("tidewright", 1.6, 0.35, 0.3, (1.9, (0, 0.6, (98, 110), "uo"), (0.62, 1.1, (123, 147, 82), "oao")), (2.2, (0, 1.9, (147, 98, 55), "aou")),
     lambda r, s: surge(r, s, swell_(s, 0.6)) * 0.6 + sum(throat(r, np.full(count(s), note(n)), s, "o", 1.4, 0, 0.1) for n in ("D3", "A3")) * swell_(s) * 0.12, life=2.0)
boss("weathervaneRook", 0.75, 1, 0.5, (1.0, (0, 0.24, (494, 587, 440), "ae"), (0.3, 0.24, (494, 622, 440), "ae"), (0.6, 0.36, (554, 659, 370), "ae")), (1.2, (0, 1.0, (659, 440, 262), "aeo")),
     lambda r, s: sine(curve([(0, 1500), (s * 0.5, 1850), (s, 1420)], s) * (1 + 0.01 * drift(r, s, 20))) * swell_(s) * 0.1 + whoosh(r, s, 500, 2100, 800) * 0.3)
boss("kiteDuke", 1.05, 0.15, 0.25, (1.2, (0, 0.14, (220, 262), "a"), (0.18, 0.14, (247, 294), "a"), (0.38, 0.7, (330, 392, 262), "aea")), (1.6, (0, 1.4, (392, 294, 165), "aou")),
     lambda r, s: whoosh(r, s, 400, 2300, 900, 0.5) * 0.45 + mix(s, (pluck(r, 196, 0.8, 1, 0.9, 0.08), 0.35, 0.36)), life=1.4)
boss("rimeSkater", 0.8, 0.05, 0.3, (1.0, (0, 0.13, (392, 440), "e"), (0.15, 0.13, (440, 494), "e"), (0.32, 0.55, (494, 740, 587), "ui")), (1.2, (0, 1.0, (740, 494, 294), "iu")),
     lambda r, s: band(white(r, s), 3800, 1.4) * swell_(s, 0.5) * 0.25 + icing(r, s, 40) * 0.4)
boss("ladyFrostpane", 0.95, 0.03, 0.2, (2.0, (0, 0.8, (440, 523, 494), "ua"), (0.75, 1.1, (587, 698, 440), "au")), (2.2, (0, 1.9, (698, 466, 294), "aou")),
     lambda r, s: modes(s, np.array([1, 1.5, 2.02, 3]) * 880, 1.8, [0.2, 0.15, 0.12, 0.08], r) + icing(r, s, 50) * 0.35, shake=0.02, life=2.2)
