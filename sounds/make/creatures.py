"""Beasts, bosses, knights, the screens and the Endless Library."""
from effects import LIST, horns, pane, sound  # noqa: F401
from parts import *

# ═════════════ words any creature may use: "<name>.<word>" ═════════════


@sound("any.clang", 0.8, -16, 3, most=3)
def _(r, i):
    s = 0.8
    return room(mix(s, (clank(r, [410, 468, 372][i], s, 0.8), 1), (thump(s, 240, 96, 0.02, 0.03, 3), 0.5)), 0.7, 0.22, 0.6, 0.01, i + 2)


@sound("any.crash", 1.1, -13, 2, most=2, weight=3)
def _(r, i):
    s = 1.1
    return room(mix(s, (clank(r, 230 + 30 * i, s, 1.0), 0.8), (clank(r, 610, s, 0.5), 0.4, 0.04), (boom(r, s, 200, 46, 0.12, 4, 5000), 0.9), (gravel(r, s, curve([(0, 90), (s, 5, 1)], s)), 0.4)), 0.8, 0.22, 0.45)


@sound("any.heave", 0.6, -20, 2)
def _(r, i):
    s = 0.6
    a = curve([(0, 0), (0.12, 1), (0.4, 0.5), (s, 0)], s)
    grunt = throat(r, curve([(0, 105 + 14 * i), (0.15, 150), (s, 88)], s), s, "oa", 1.35, 0.5, 0.4) * a
    return mix(s, (grunt, 0.9), (whoosh(r, s, 180, 620, 280, 0.6, 0.9, 0.05, 0.9), 0.6))


@sound("any.shut", 0.4, -17, 2)
def _(r, i):
    s = 0.4
    return room(mix(s, (thump(s, 210, 84, 0.02, 0.035, 3), 1), (wood(r, 236 + 30 * i, s, 0.14), 0.7), (slap(r, s, 1300, 0.01), 1.3)), 0.35, 0.18, 0.4)


@sound("any.slide", 0.7, -20, 2)
def _(r, i):
    s = 0.7
    a = curve([(0, 0), (0.08, 1), (0.5, 0.8), (s, 0)], s)
    x = band(tinted(r, s, 2), curve([(0, 500), (0.4, 900 + 120 * i), (s, 600)], s), 1.2) * (0.6 + 0.5 * drift(r, s, 40)) * 3
    return mix(s, (x * a, 1), (gravel(r, s, 60) * a, 0.5), (low(tinted(r, s, 3), 220) * a, 1))


@sound("any.breath", 0.8, -22, 2)
def _(r, i):
    s = 0.8
    a = curve([(0, 0), (0.3, 1, -0.5), (s, 0, 1.2)], s)
    return (band(white(r, s), curve([(0, 700), (0.3, 1500 + 200 * i), (s, 600)], s, log=True), 1.1) * 1.4 + band(white(r, s), 420, 1.5)) * a


@sound("any.note", 0.7, -19, 3, tune=True)
def _(r, i):
    s = 0.7
    f = note(["A4", "D5", "F5"][i])
    return room(mix(s, (bell(r, f, s, 1.3, 0.2), 0.7), (sine(f, s) * curve([(0, 0), (0.05, 1), (s, 0, 1)], s), 0.4)), 0.8, 0.28, 0.6)


@sound("any.tap", 0.18, -23, 3, most=4)
def _(r, i):
    s = 0.18
    return mix(s, (wood(r, [520, 600, 455][i], s, 0.07), 1), (thump(s, 200, 110, 0.015, 0.016), 0.4))


@sound("any.bell", 1.5, -16, 2, tune=True, weight=2)
def _(r, i):
    s = 1.5
    return room(bell(r, note(["D4", "A3"][i]), s, 2.6, 0.7), 1.3, 0.26, 0.55)


@sound("any.bell.big", 2.6, -11.5, 1, tune=True, most=1, weight=5)
def _(r, i):
    s = 2.6
    return room(mix(s, (bell(r, note("D3"), s, 4.6, 1.0), 1), (thump(1.0, 160, 52, 0.05, 0.18, 4), 0.7)), 2.0, 0.3, 0.5, 0.018, 4)


@sound("any.fall", 0.75, -18, 1)
def _(r, i):
    s = 0.75
    f = curve([(0, 1150), (s, 240, -0.7)], s, log=True)
    a = curve([(0, 0), (s * 0.96, 1, -1.5), (s, 0)], s)
    return (sine(f) * 0.4 + band(white(r, s), f * 1.7, 2) * 1.2 + low(tinted(r, s, 3), 280) * 1.4) * a


@sound("any.swing", 0.55, -18, 3)
def _(r, i):
    return whoosh(r, 0.55, 170, 820 + 110 * i, 260, 0.42, 1.0, 0.12, 0.9, 0.2, 2.6)


@sound("any.boom", 0.9, -13.5, 2, most=2, weight=3)
def _(r, i):
    s = 0.9
    skin = modes(s, np.array([1, 1.59, 2.14, 2.3, 2.65, 2.92]) * (92 - 8 * i), [0.7, 0.4, 0.3, 0.28, 0.2, 0.18], [1, 0.6, 0.5, 0.4, 0.3, 0.3], r)
    return room(mix(s, (thump(s, 240, 74, 0.03, 0.11, 4), 1), (skin, 0.8), (slap(r, s, 1100, 0.01), 1.6)), 0.9, 0.24, 0.4)


@sound("any.boom.big", 1.6, -10.5, 1, most=1, weight=6)
def _(r, i):
    s = 1.6
    skin = modes(s, np.array([1, 1.59, 2.14, 2.3, 2.65, 2.92]) * 62, [1.3, 0.8, 0.6, 0.5, 0.4, 0.3], [1, 0.6, 0.5, 0.4, 0.3, 0.3], r)
    return room(mix(s, (boom(r, s, 220, 40, 0.2, 4.5, 4200), 1), (skin, 0.9), (slap(r, s, 900, 0.016), 1.6)), 1.5, 0.28, 0.35, 0.016, 5)


@sound("any.jump", 0.38, -20, 2)
def _(r, i):
    s = 0.38
    f = curve([(0, 190 + 30 * i), (0.2, 560, 1), (s, 640)], s, log=True)
    return mix(s, (bite(sine(f), 2) * fall(s, 0.08), 0.8), (whoosh(r, 0.34, 300, 1500, 900, 0.4, 1.0, 0.2), 0.7), (thump(0.2, 180, 90, 0.02, 0.02), 0.5))


@sound("any.stick", 0.24, -19, 3, most=4)
def _(r, i):
    s = 0.24
    return room(mix(s, (wood(r, [780, 660, 890][i], s, 0.1, 0.9), 1), (slap(r, s, 2700, 0.003), 1)), 0.3, 0.16, 0.5)


@sound("any.throw", 0.42, -20.5, 3)
def _(r, i):
    s = 0.42
    return mix(s, (whoosh(r, 0.4, 420, 1700 + 200 * i, 700, 0.35, 1.0, 0.25, 0.5), 1), (flap(r, 0.12, 700), 0.4))


@sound("any.snip", 0.26, -19, 3, most=3)
def _(r, i):
    s = 0.26
    blade = modes(s, np.array([1, 1.53, 2.2, 3.1]) * (2350 + 180 * i), [0.2, 0.16, 0.1, 0.07], [1, 0.7, 0.5, 0.3], r)
    return mix(s, (blade, 0.4), (slice_(r, 0.12, 2600, 7600, 0.1), 0.8), (tick(r, 3600, 0.0015), 1.2, 0.07), (blade, 0.5, 0.07))


@sound("any.crumple", 0.8, -18, 2)
def _(r, i):
    s = 0.8
    a = np.clip(0.4 + 0.8 * drift(r, s, 11), 0, 1.2) * curve([(0, 0.6), (0.3, 1), (s, 0, 1)], s)
    return mix(s, (rustle(r, s, 900) * a, 1.4), (band(white(r, s), 1700, 0.8) * a * 0.5, 1), (low(tinted(r, s, 3), 380) * a, 0.7))


@sound("any.chain", 0.8, -17, 2)
def _(r, i):
    s = 0.8
    links = scatter(r, s, curve([(0, 40), (0.3, 55), (s, 8)], s), lambda r, _: clank(r, r.uniform(1100, 2300), 0.18, 0.16, 0.6) * 0.5)
    return room(mix(s, (links, 1), (clank(r, 640 + 60 * i, s, 0.4), 0.4)), 0.4, 0.16, 0.6)


@sound("any.steam", 0.9, -18, 2)
def _(r, i):
    s = 0.9
    a = curve([(0, 0), (0.04, 1), (0.5, 0.6), (s, 0, 1)], s)
    pipe = (sine(1180 + 90 * i, s) + 0.5 * sine((1180 + 90 * i) * 1.26, s)) * curve([(0, 0), (0.1, 1), (0.6, 0.7), (s, 0)], s)
    return room(mix(s, (high(white(r, s), 2100) * a, 1), (band(white(r, s), 900, 1) * a, 1), (pipe, 0.16)), 0.5, 0.18, 0.6)


@sound("any.twang", 0.7, -18, 3)
def _(r, i):
    s = 0.7
    f = [146.8, 196, 174.6][i]
    return room(mix(s, (pluck(r, f, s, 1.2, 0.9, 0.08), 1), (pluck(r, f * 2.01, s, 0.8, 0.85, 0.12), 0.5), (slap(r, 0.05, 2600, 0.003), 0.6)), 0.5, 0.18, 0.6)


@sound("any.wind", 1.2, -18.5, 2)
def _(r, i):
    s = 1.2
    return gale(r, s, 620 + 90 * i, 1.1, 1.7, 2.2) * curve([(0, 0), (0.4, 1), (s, 0, 1)], s)


@sound("any.star", 0.9, -21, 2)
def _(r, i):
    s = 0.9
    row = [(bar(r, note(n), s, 0.9, 0.05), 0.6, 0.05 * k) for k, n in enumerate(["D6", "A6", "F#6", "D7"] if i == 0 else ["A5", "E6", "D6", "A6"])]
    return room(mix(s, *row, (shards(r, s, 24, 3800, 9000, 0.3), 0.3)), 1.0, 0.3, 0.9)


@sound("any.bite", 0.5, -15.5, 2, weight=2)
def _(r, i):
    s = 0.5
    return room(mix(s, (snap(r, s, 1100, 0.8), 1), (thump(s, 260, 70, 0.025, 0.05, 4), 1), (clank(r, 520 + 60 * i, s, 0.25), 0.4)), 0.4, 0.18, 0.4)


@sound("any.dig", 0.6, -19.5, 2)
def _(r, i):
    s = 0.6
    return mix(s, (gravel(r, s, curve([(0, 130), (0.3, 80), (s, 6)], s), 0.15, 0.7), 1), (dust(r, s, 1900, 360, 0.12), 0.8), (thump(0.2, 150, 72, 0.02, 0.025), 0.5))


@sound("any.bloom", 1.2, -19, 1)
def _(r, i):
    s = 1.2
    row = [(bar(r, note(n), s, 1.0, 0.06), 0.5, 0.09 * k) for k, n in enumerate(["D5", "F#5", "A5", "B5", "D6", "F#6"])]
    grow = band(tinted(r, s, 2), curve([(0, 300), (0.7, 1400)], s, log=True), 1.4) * curve([(0, 0), (0.5, 1), (s, 0)], s)
    return room(mix(s, *row, (grow, 0.7), (rustle(r, s, 130, 0.7), 0.4)), 1.0, 0.28, 0.7)


@sound("any.song", 1.6, -18.5, 1)
def _(r, i):
    s = 1.6
    f = curve([(0, 262), (0.5, 440, 1), (0.9, 392), (s, 220, 1)], s, log=True)
    return room(throat(r, f, s, "uou", 1.3, 0, 0.1, 0.018) * curve([(0, 0), (0.25, 1), (1.1, 0.8), (s, 0)], s), 1.6, 0.4, 0.4)


@sound("any.roar", 1.5, -13.5, 1, most=1, weight=5)
def _(r, i):
    s = 1.5
    a = curve([(0, 0), (0.12, 1), (0.8, 0.85), (s, 0, 1)], s)
    x = throat(r, curve([(0, 96), (0.3, 142, 1), (s, 62, 1)], s), s, "aoo", 1.7, 1, 0.5, 0.01) * a
    return room(mix(s, (x, 1), (low(tinted(r, s, 3), 300) * a, 1.2)), 1.2, 0.25, 0.4, 0.014, 5)


@sound("any.cry", 0.7, -17.5, 2, most=2)
def _(r, i):
    s = 0.7
    f = curve([(0, 420 + 60 * i), (0.15, 760, 1), (s, 380, 1)], s, log=True)
    return room(throat(r, f, s, "ea", 0.9, 0.25, 0.2) * curve([(0, 0), (0.05, 1), (s, 0, 1)], s), 0.7, 0.24, 0.5)


@sound("any.scream", 1.4, -13, 1, most=1, weight=5)
def _(r, i):
    s = 1.4
    a = curve([(0, 0), (0.06, 1), (0.8, 0.8), (s, 0, 1)], s)
    f = curve([(0, 330), (0.25, 620, 1), (0.9, 540), (s, 250)], s, log=True)
    return room(mix(s, (throat(r, f, s, "eia", 1.0, 1, 0.5, 0.02) * a, 1), (clank(r, 480, s, 1.4), 0.3), (high(white(r, s), 3000) * a, 0.25)), 1.4, 0.3, 0.6, 0.014, 6)


@sound("any.horn", 1.3, -15.5, 1, tune=True, weight=3)
def _(r, i):
    s = 1.3
    return room(horns(r, s, ["D3", "A3", "D4"], 0.1, 1.1), 1.6, 0.34, 0.45)


@sound("any.charge", 1.0, -18, 1, weight=2)
def _(r, i):
    return rising(r, 1.0, 82, 330, 0.9)


@sound("any.stomp", 0.5, -16, 2, most=3)
def _(r, i):
    s = 0.5
    return room(mix(s, (thump(s, 170 - 14 * i, 52, 0.03, 0.07, 4), 1), (stone(r, s, 1.8), 0.6), (dust(r, s, 1700, 260, 0.06), 0.6)), 0.5, 0.2, 0.3)


@sound("any.bubble", 0.5, -20.5, 3, most=4)
def _(r, i):
    s = 0.5
    return room(mix(s, *[(drop(r, 330 * 1.32**k * r.uniform(0.9, 1.1), 0.13, 1.9, 0.026), 0.8, 0.055 * k) for k in range(4 + i)]), 0.4, 0.18, 0.6)


@sound("any.mirror", 1.1, -18, 1)
def _(r, i):
    s = 1.1
    back = turned(chords(r, 0.5, ["A5", "E6", "B6"], glass, 0, life=0.7))
    return room(mix(s, (back, 0.6), (chords(r, 0.6, ["A5", "E6", "B6"], glass, 0.01, life=0.9), 0.6, 0.48), (shards(r, s, 20, 3000, 8000), 0.3)), 1.2, 0.34, 0.95)


# ═════════════ a voice for every beast ═════════════
# .cry when it arrives or strikes, .roar for its ultimate


def voice(name, cry, roar_):
    """cry and roar_: (seconds, pitch line, vowels, size, rough, breath, shake, extra(r, s) or None)"""
    for word, spec, loud, weight in ((".cry", cry, -17.5, 3), (".roar", roar_, -12, 7)):
        sec, line, vowels, size, rough, breath, shake, extra = spec

        def make(r, i, sec=sec, line=line, vowels=vowels, size=size, rough=rough, breath=breath, shake=shake, extra=extra, big=word == ".roar"):
            a = curve([(0, 0), (min(0.09, sec * 0.12), 1, 1), (sec * 0.6, 0.85), (sec, 0, 1)], sec)
            x = throat(r, curve(line, sec, log=True), sec, vowels, size, rough, breath, shake) * a
            x = x / (np.max(np.abs(x)) + 1e-9)
            if extra:
                x = x + extra(r, sec)
            return room(x, 1.6 if big else 0.8, 0.32 if big else 0.24, 0.45, 0.016 if big else 0.008, 5)

        sound(name + word, sec, loud, 1, most=1, weight=weight)(make)


# an elk of roots and amber: a long bugle that breaks upwards
voice(
    "amberhorn",
    (1.0, [(0, 196), (0.25, 392, 1), (0.6, 523, 1), (1.0, 294, 1)], "uoe", 1.25, 0.25, 0.3, 0.012, None),
    (2.2, [(0, 147), (0.4, 294, 1), (1.1, 588, 1), (1.6, 523), (2.2, 196, 1)], "uoae", 1.5, 0.45, 0.35, 0.014, lambda r, s: (low(tinted(r, s, 4), 150) * swell_(s) * 0.8 + gravel(r, s, 40) * 0.25)),
)
# a crab with a furnace: clacks, a cough of steam, a kettle about to go
voice(
    "smokestack",
    (0.8, [(0, 118), (0.2, 165, 1), (0.8, 92, 1)], "oa", 1.2, 0.8, 0.5, 0.01, lambda r, s: mix(s, *[(wood(r, 640 + 60 * k, 0.2, 0.06, 1.0), 0.6, 0.07 * k) for k in range(5)])),
    (2.0, [(0, 82), (0.5, 131, 1), (1.4, 147), (2.0, 73, 1)], "oao", 1.6, 1, 0.6, 0.008, lambda r, s: (high(white(r, s), 2400) * swell_(s, 0.5) * 0.3 + sine(1320 * (1 + 0.004 * drift(r, s, 12))) * swell_(s, 0.7) * 0.12 + roar(r, s, 260, 1, swell_(s)) * 0.5)),
)
# a deer with eight candles: soft, warm, a little choir of flames
voice(
    "candlehorn",
    (0.9, [(0, 330), (0.3, 494, 1), (0.9, 370, 1)], "ea", 1.0, 0.12, 0.25, 0.014, lambda r, s: crackle(r, s, 40) * 0.3),
    (2.2, [(0, 220), (0.6, 440, 1), (1.4, 659, 1), (2.2, 330, 1)], "uae", 1.2, 0.25, 0.3, 0.014, lambda r, s: (roar(r, s, 300, 1, swell_(s, 0.5)) * 0.5 + crackle(r, s, 90) * 0.4)),
)
# a small whale in a bubble: gliding song
voice(
    "puddle",
    (0.9, [(0, 392), (0.35, 740, 1), (0.9, 523, 1)], "uiu", 1.0, 0, 0.06, 0.02, lambda r, s: bubbles(r, s, 26, 500, 1700) * 0.4),
    (2.4, [(0, 131), (0.7, 262, 1), (1.3, 220), (1.8, 392, 1), (2.4, 165, 1)], "uoua", 1.7, 0.08, 0.12, 0.022, lambda r, s: (bubbles(r, s, 60, 220, 1300) * 0.4 + surge(r, s, swell_(s, 0.6)) * 0.4)),
)
# an octopus in a brass helmet: gurgles that ring in the metal
voice(
    "porthole",
    (0.8, [(0, 175), (0.2, 262, 1), (0.45, 175), (0.8, 220)], "uou", 1.2, 0.35, 0.1, 0.05, lambda r, s: bubbles(r, s, 55, 260, 900) * 0.6 + clank(r, 330, s, 0.5, 0.1) * 0.2),
    (2.2, [(0, 87), (0.5, 147, 1), (1.0, 98), (1.5, 165), (2.2, 73)], "uouo", 1.8, 0.6, 0.15, 0.05, lambda r, s: (bubbles(r, s, 90, 160, 800) * 0.6 + bell(r, 147, s, 2.4, 0.3) * 0.25 + surge(r, s, swell_(s, 0.5)) * 0.5)),
)
# half kite, half fish: a whistling, sliding call
voice(
    "ribbonray",
    (0.9, [(0, 587), (0.3, 988, 1), (0.6, 784), (0.9, 1175, 1)], "iu", 0.8, 0, 0.35, 0.018, lambda r, s: whoosh(r, s, 700, 2600, 1200, 0.4, 1.2, 0.3) * 0.35),
    (2.1, [(0, 294), (0.6, 587, 1), (1.2, 440), (1.7, 880, 1), (2.1, 587)], "uiai", 1.0, 0.05, 0.4, 0.02, lambda r, s: gale(r, s, 800, 1.6, 1.8, 2) * swell_(s, 0.5) * 0.7),
)
# a storm that remembers: an elephant's trumpet over thunder
voice(
    "stormtrunk",
    (1.1, [(0, 262), (0.2, 415, 1), (0.7, 494), (1.1, 330, 1)], "ae", 1.3, 0.9, 0.3, 0.03, lambda r, s: sizzle(r, s, 90) * 0.4),
    (2.5, [(0, 165), (0.4, 330, 1), (1.2, 440, 1), (1.7, 392), (2.5, 131, 1)], "oaeo", 1.7, 1, 0.4, 0.03, lambda r, s: thunder(r, s, 0.8) * 0.8),
)
# a black swan on its own lake: two clear, cold notes
voice(
    "stillwing",
    (1.1, [(0, 440), (0.35, 466), (0.42, 622, 1), (1.1, 587)], "oa", 0.95, 0.06, 0.15, 0.012, lambda r, s: icing(r, s, 40) * 0.3),
    (2.6, [(0, 294), (0.8, 311), (0.95, 466, 1), (1.8, 587, 1), (2.6, 392, 1)], "uoau", 1.25, 0.12, 0.2, 0.012, lambda r, s: (modes(s, np.array([1, 1.5, 2.02, 3]) * 587, 2.4, [0.3, 0.25, 0.2, 0.12], r) + icing(r, s, 60) * 0.4)),
)
# hangs from nothing: clicks, then a hiss with teeth in it
voice(
    "droptooth",
    (0.8, [(0, 830), (0.12, 1245, 1), (0.8, 622, 1)], "ie", 0.75, 0.7, 0.6, 0.03, lambda r, s: mix(s, *[(tick(r, 3200, 0.002, 0.03), 1.2, 0.045 * k) for k in range(7)])),
    (2.1, [(0, 208), (0.25, 622, 1), (1.0, 494), (2.1, 156, 1)], "aeo", 1.2, 1, 0.6, 0.03, lambda r, s: (snap(r, s, 1500, 2) * 0.8 + icing(r, s, curve([(0, 40), (1.2, 140), (s, 10)], s)) * 0.5)),
)

# ═════════════ screens ═════════════


@sound("ui.tap", 0.09, -26, 2, most=2, gap=0.04)
def _(r, i):
    return mix(0.09, (wood(r, 980 + 70 * i, 0.09, 0.035, 0.4), 1), (rustle(r, 0.09, 120) * fall(0.09, 0.012), 0.5))


@sound("ui.near", 0.3, -26, 1)
def _(r, i):
    return mix(0.3, (bar(r, note("D6"), 0.3, 0.35, 0.05), 0.7), (bar(r, note("A6"), 0.24, 0.3, 0.05), 0.5, 0.05))


@sound("ui.open", 0.45, -22, 1)
def _(r, i):
    s = 0.45
    return room(mix(s, (flap(r, 0.2, 760), 0.9), (whoosh(r, 0.36, 400, 1700, 900, 0.4, 1.0, 0.3), 0.5), (wood(r, 330, 0.2, 0.08), 0.35, 0.02)), 0.35, 0.16, 0.5)


@sound("ui.close", 0.34, -23, 1)
def _(r, i):
    s = 0.34
    return mix(s, (flap(r, 0.16, 620), 0.8), (thump(0.2, 180, 92, 0.02, 0.022), 0.6, 0.09), (wood(r, 260, 0.2, 0.07), 0.5, 0.09))


@sound("ui.turn", 0.3, -23, 3)
def _(r, i):
    s = 0.3
    return mix(s, (band(white(r, s), curve([(0, 1100), (0.16, 3300 + 200 * i), (s, 1500)], s, log=True), 1.0) * curve([(0, 0), (0.14, 1), (s, 0, 1)], s), 1.2), (rustle(r, s, 300) * curve([(0, 0.2), (0.15, 1), (s, 0)], s), 0.7), (flap(r, 0.1, 1200), 0.4, 0.16))


@sound("ui.page", 0.5, -21, 1)
def _(r, i):
    s = 0.5
    return room(mix(s, (flap(r, 0.18, 900), 0.8), (rustle(r, s, 260) * curve([(0, 0.3), (0.2, 1), (s, 0)], s), 0.6), (bar(r, note("A5"), 0.4, 0.5, 0.04), 0.3, 0.1)), 0.5, 0.2, 0.6)


@sound("ui.take", 0.7, -19, 1)
def _(r, i):
    s = 0.7
    return room(mix(s, (thump(0.3, 220, 98, 0.03, 0.05, 3), 0.8), (slap(r, 0.1, 1500, 0.01), 0.9), (bar(r, note("D5"), s, 0.9, 0.1), 0.6, 0.03), (bar(r, note("A5"), s, 0.9, 0.1), 0.6, 0.08), (bar(r, note("D6"), s, 0.9, 0.1), 0.5, 0.13)), 0.7, 0.24, 0.7)


@sound("ui.slash", 0.55, -18, 1)
def _(r, i):
    s = 0.55
    return room(mix(s, (slice_(r, 0.32, 1300, 7600, 0.3), 1), (stroke(r, 0.4, 800, 2600, 0.5), 0.6), (thump(0.3, 240, 86, 0.02, 0.04, 3), 0.6, 0.08)), 0.6, 0.22, 0.7)


@sound("ui.good", 0.6, -21, 1)
def _(r, i):
    s = 0.6
    return room(mix(s, (bar(r, note("A5"), s, 0.7, 0.08), 0.7), (bar(r, note("D6"), s, 0.8, 0.08), 0.8, 0.09)), 0.6, 0.22, 0.7)


@sound("ui.no", 0.34, -21, 1)
def _(r, i):
    s = 0.34
    return mix(s, (pluck(r, note("Eb3"), 0.3, 0.4, 0.35), 0.8), (pluck(r, note("D3"), 0.24, 0.4, 0.35), 0.9, 0.09), (wood(r, 210, 0.2, 0.06), 0.4))


@sound("ui.note", 0.45, -23, 1)
def _(r, i):
    return room(mix(0.45, (bar(r, note("F#5"), 0.45, 0.6, 0.08), 0.8), (flap(r, 0.1, 1300), 0.3)), 0.5, 0.2, 0.7)


@sound("ui.unlock", 1.1, -18, 1, weight=3)
def _(r, i):
    s = 1.1
    return room(mix(s, (clank(r, 900, 0.3, 0.12, 0.8), 0.4), (wood(r, 300, 0.2, 0.08), 0.6, 0.05), *[(bar(r, note(n), s, 1.0, 0.08), 0.55, 0.12 + 0.07 * k) for k, n in enumerate(["D5", "A5", "D6", "F#6"])], (shards(r, s, 20, 3200, 8600), 0.25)), 1.0, 0.28, 0.8)


@sound("ui.ready", 0.4, -24, 1, most=2, tune=True)
def _(r, i):
    return room(mix(0.4, (bar(r, note("E6"), 0.4, 0.5, 0.05), 0.8), (drop(r, 640, 0.12, 1.6, 0.03), 0.4)), 0.5, 0.2, 0.8)


@sound("ui.ultimateReady", 1.2, -18, 1, weight=3, tune=True)
def _(r, i):
    s = 1.2
    return room(mix(s, (turned(chords(r, 0.4, ["D5", "A5"], bar, 0, life=0.6)), 0.4), (chords(r, 0.85, ["D4", "A4", "D5", "A5", "D6"], bell, 0.015, life=1.2, hard=0.2), 0.5, 0.36), (thump(0.5, 170, 73, 0.04, 0.09, 3), 0.8, 0.36)), 1.0, 0.28, 0.6)


@sound("ui.wave", 0.9, -17, 1, weight=3)
def _(r, i):
    s = 0.9
    return room(mix(s, (thump(0.5, 200, 73, 0.04, 0.09, 3.5), 1), (thump(0.5, 220, 82, 0.04, 0.09, 3.5), 1, 0.16), (slap(r, 0.1, 1100, 0.01), 1), (slap(r, 0.1, 1200, 0.01), 1, 0.16), (horns(r, 0.6, ["D3", "A3"], 0.05, 0.8), 0.7, 0.16)), 0.8, 0.22, 0.4)


@sound("ui.boss", 1.8, -13.5, 1, weight=6)
def _(r, i):
    s = 1.8
    return room(mix(s, (thump(0.9, 170, 55, 0.05, 0.16, 4), 1), (horns(r, 1.6, ["D3", "Ab3", "D4"], 0.07, 1.0), 1.1, 0.04), (bell(r, note("D3"), 1.6, 2.4, 0.4), 0.4, 0.04), (low(tinted(r, s, 4), 140) * fall(s, 0.4), 1.4)), 1.6, 0.28, 0.4, 0.016, 4)


@sound("ui.captain", 2.6, -11.5, 1, most=1, weight=8)
def _(r, i):
    s = 2.6
    hits = [(thump(0.9, 180, 52, 0.05, 0.16, 4), 1, 0.34 * k) for k in range(3)]
    return room(mix(s, *hits, (horns(r, 0.36, ["D3", "A3"], 0.04), 0.8), (horns(r, 0.36, ["D3", "Bb3"], 0.04), 0.9, 0.34), (horns(r, 1.8, ["D2", "D3", "Ab3", "D4", "F4"], 0.06, 1.2), 1.3, 0.68), (bell(r, note("D3"), 1.9, 3, 0.6), 0.5, 0.68)), 2.0, 0.3, 0.4, 0.018, 6)


# ═════════════ the Endless Library ═════════════


@sound("library.enter", 1.6, -18, 1, weight=4)
def _(r, i):
    s = 1.6
    return room(mix(s, (whoosh(r, 1.3, 140, 640, 260, 0.5, 0.9, 0.1, 0.8), 0.8), (chords(r, 1.2, ["D4", "A4", "E5"], bell, 0.12, life=1.8, hard=0.05), 0.4, 0.3), (rustle(r, s, 60, 0.8), 0.4)), 2.0, 0.42, 0.5, 0.02, 4)


@sound("library.page", 0.4, -21, 4, most=4)
def _(r, i):
    return room(mix(0.4, (flap(r, 0.17, [820, 960, 1100, 880][i]), 0.9), (rustle(r, 0.3, 300) * fall(0.3, 0.08), 0.6)), 0.7, 0.22, 0.6)


@sound("library.pour", 0.5, -19, 2, most=4, tune=True)
def _(r, i):
    s = 0.5
    line = low(tinted(r, s, 2), curve([(0, 500), (s, 1500)], s, log=True), 4) * curve([(0, 0), (0.04, 1), (s, 0, 1)], s)
    return room(mix(s, (line, 1.4), *[(drop(r, 300 * 1.14**k, 0.12, 1.7, 0.03), 0.7, 0.035 * k) for k in range(7)]), 0.6, 0.2, 0.5)


@sound("library.flare", 0.6, -21, 2)
def _(r, i):
    s = 0.6
    return room(mix(s, (whoosh(r, 0.5, 700, 4200, 2200, 0.3, 1.0, 0.4, 0.1), 0.7), (shards(r, s, curve([(0, 60), (s, 6)], s), 3000, 8800, 0.3), 0.5)), 0.8, 0.26, 0.9)


@sound("library.chime", 0.9, -19, 1, most=6, tune=True)
def _(r, i):
    s = 0.9
    return room(mix(s, (bar(r, note("D5"), s, 1.3, 0.12), 0.9), (bar(r, note("D6"), s, 0.8, 0.05), 0.3), (sine(note("D4"), s) * fall(s, 0.12), 0.3)), 1.2, 0.3, 0.8)


@sound("library.stopper", 0.5, -18, 1)
def _(r, i):
    s = 0.5
    return room(mix(s, (drop(r, 260, 0.12, 2.6, 0.03), 0.9), (glass(r, 1480, s, 0.4), 0.6, 0.05), (wood(r, 420, 0.2, 0.05), 0.6)), 0.6, 0.22, 0.7)


@sound("library.hush", 1.1, -18, 1, most=1, weight=6)
def _(r, i):
    s = 1.1
    a = curve([(0, 0.02), (0.98, 1, -2.4), (1.0, 0)], s)
    x = band(white(r, s), curve([(0, 300), (1.0, 3600, -1)], s, log=True), 1.2) * a * 1.4 + low(tinted(r, s, 3), 400) * a * 1.4
    return mix(s, (x, 1), (turned(chords(r, 1.0, ["D4", "A4", "D5"], bell, 0, life=1.6, hard=0)), 0.35))


@sound("library.snap", 0.7, -14, 1, weight=5)
def _(r, i):
    s = 0.7
    return room(mix(s, (snap(r, s, 2300, 0.9), 1.1), (thump(0.4, 280, 70, 0.02, 0.05, 4), 0.9), (glass(r, 1760, s, 0.5), 0.4)), 1.4, 0.34, 0.8)


@sound("library.split", 1.5, -13, 1, weight=5)
def _(r, i):
    s = 1.5
    tear = band(white(r, 0.9), curve([(0, 700), (0.9, 4200)], 0.9, log=True), 1.0) * np.clip(low(white(r, 0.9), 80) * 11, 0, 1) * curve([(0, 1), (0.9, 0, 1)], 0.9)
    return room(mix(s, (tear, 1.8), (boom(r, s, 170, 38, 0.18, 4, 3200), 0.9), (whoosh(r, 1.1, 300, 2400, 500, 0.3, 0.9, 0.3), 0.6)), 1.8, 0.3, 0.5, 0.016, 4)


@sound("library.tug", 0.5, -17, 1, tune=True)
def _(r, i):
    s = 0.5
    return room(mix(s, (thump(s, 170, 70, 0.04, 0.07, 4), 0.9), (low(saw(curve([(0, 98), (0.2, 123), (s, 98)], s, log=True)), 900, 2) * swell_(s), 0.4), (whoosh(r, 0.4, 260, 900, 400, 0.5, 1.2, 0.1), 0.5)), 0.8, 0.24, 0.4)


@sound("library.up", 1.3, -16, 1, weight=4)
def _(r, i):
    s = 1.3
    return room(mix(s, *[(pluck(r, note(n), 1.0, 1.4, 0.75), 0.5, 0.05 * k) for k, n in enumerate(["D4", "F#4", "A4", "B4", "D5", "F#5", "A5", "B5", "D6"])], (whoosh(r, 1.1, 300, 3400, 2400, 0.7, 0.9, 0.4), 0.6)), 1.6, 0.34, 0.8)


@sound("library.down", 1.4, -15, 1, weight=4)
def _(r, i):
    s = 1.4
    f = curve([(0, 392), (1.1, 73, 0.4), (s, 65)], s, log=True)
    return room(mix(s, (low(saw(f) + saw(f * 1.01, start=0.5), f * 5, 1.1) * curve([(0, 0), (0.1, 1), (s, 0)], s), 0.5), (roar(r, s, 240, 1, swell_(s, 0.7)), 0.8), (crackle(r, s, 70), 0.6), (whoosh(r, 1.2, 1800, 500, 140, 0.2, 0.8), 0.5)), 1.6, 0.28, 0.35)


@sound("library.gate", 0.9, -14.5, 1, weight=5, tune=True, most=3)
def _(r, i):
    s = 0.9
    return room(mix(s, (thump(s, 200, 55, 0.05, 0.12, 4), 1), (bell(r, note("D4"), s, 1.4, 0.3), 0.4), (whoosh(r, 0.6, 1400, 500, 180, 0.08, 0.8), 0.6), (stone(r, s, 3), 0.5)), 1.4, 0.3, 0.45)


@sound("library.land", 1.0, -13, 1, weight=5)
def _(r, i):
    s = 1.0
    return room(mix(s, (boom(r, s, 200, 44, 0.14, 4, 4200), 1), (stone(r, s, 2.8), 0.7), (rustle(r, s, 300, 0.8) * fall(s, 0.2), 0.7)), 1.4, 0.28, 0.4)


@sound("library.crack", 0.7, -15.5, 1, tune=True, most=3)
def _(r, i):
    s = 0.7
    return room(mix(s, (snap(r, s, 1500, 1.2), 1), (glass(r, 880, s, 0.6), 0.5), (thump(0.3, 220, 80, 0.02, 0.04, 3.5), 0.6)), 1.0, 0.26, 0.7)


@sound("library.burst", 2.6, -10.5, 1, most=1, weight=9)
def _(r, i):
    s = 2.6
    ring = chords(r, s, ["D4", "A4", "D5", "F#5", "A5", "D6"], bell, 0.02, life=2.8, hard=0.2)
    pages = [(flap(r, 0.15, r.uniform(700, 1700)), r.uniform(0.3, 0.7), 0.15 + r.uniform(0, 1.4)) for _ in range(26)]
    return room(mix(s, (boom(r, s, 240, 37, 0.24, 4, 9000), 1.1), (ring, 0.35), (shards(r, s, curve([(0, 90), (s, 6)], s), 2600, 8800, 0.45), 0.5), *pages), 2.4, 0.34, 0.7, 0.02, 7)


@sound("library.rise", 1.6, -17, 1, most=1, weight=5)
def _(r, i):
    s = 1.6
    return mix(s, (rising(r, 1.55, 73.4, 587, 0.9), 0.8), (shards(r, s, curve([(0, 4), (s, 90, -1)], s), 2600, 9000, 0.3), 0.5), (rustle(r, s, curve([(0, 60), (s, 500, -1)], s)), 0.4))


@sound("library.colour", 1.3, -17, 1, weight=4)
def _(r, i):
    s = 1.3
    return room(mix(s, (whoosh(r, 1.0, 400, 3000, 1500, 0.35, 0.9, 0.4), 0.8), (blob(r, 0.3, 700, 160, 0.8), 0.5), (chords(r, 1.2, ["D5", "F#5", "A5", "E6"], bar, 0.04, life=1.4, hard=0.05), 0.45, 0.08)), 1.6, 0.34, 0.8)


@sound("library.name", 0.7, -13.5, 1, weight=6)
def _(r, i):
    s = 0.7
    return room(mix(s, (thump(s, 300, 66, 0.025, 0.06, 4.5), 1.1), (slap(r, s, 1200, 0.014, 0.6), 1.8), (wood(r, 200, s, 0.14), 0.6), (blob(r, 0.2, 500, 180, 0.8), 0.4, 0.02)), 0.9, 0.26, 0.45)


@sound("library.line", 0.5, -23, 1)
def _(r, i):
    s = 0.5
    return band(white(r, s), curve([(0, 1800), (s, 3200)], s), 1.4) * (0.5 + 0.5 * np.clip(low(white(r, s), 130) * 8, -1, 1)) * curve([(0, 0), (0.04, 1), (0.4, 0.8), (s, 0)], s)


@sound("library.star", 0.6, -20, 1, most=6, climb=True)
def _(r, i):
    s = 0.6
    return room(mix(s, (bar(r, note("D6"), s, 0.9, 0.12), 0.9), (glass(r, note("D6") * 1.5, 0.5, 0.4, 0.2), 0.3, 0.01), (tick(r, 4200, 0.0015), 0.5)), 0.9, 0.28, 0.85)


def sting(name, sec, loud, notes, tail, brass=None, low_=None, sparkle=0):
    """What the page sounds like when it shows you how lucky you were."""

    def make(r, i):
        gap = 0.075
        parts = [(bar(r, note(n), sec, 1.4, 0.1), 0.55, gap * k) for k, n in enumerate(notes)] + [(pluck(r, note(n) / 2, sec, 1.4, 0.7), 0.35, gap * k) for k, n in enumerate(notes)]
        at = gap * (len(notes) - 1)
        if brass:
            parts += [(horns(r, sec - at - 0.02, brass, 0.05, 1.2), 1.4, at), (thump(0.8, 190, 62, 0.05, 0.14, 4), 0.9, at)]
        if low_:
            parts.append((bell(r, note(low_), sec - at, 3.2, 0.5), 0.5, at))
        if sparkle:
            parts.append((shards(r, sec - at, curve([(0, sparkle), (sec - at, 4)], sec - at), 3000, 9000, 0.5), 0.45, at))
        return room(mix(sec, *parts), tail, 0.34, 0.75, 0.015, 6)

    sound("library." + name, sec, loud, 1, most=1, weight=9, tune=True)(make)


sting("common", 1.0, -19, ["D5", "A5"], 0.8)
sting("uncommon", 1.3, -18, ["D5", "F#5", "A5"], 1.0)
sting("rare", 1.8, -16, ["D5", "F#5", "A5", "D6"], 1.4, low_="D4", sparkle=20)
sting("epic", 2.4, -13.5, ["D5", "A5", "B5", "F#6", "A6"], 1.8, ["D3", "A3", "D4", "F#4"], "D4", 40)
sting("legendary", 3.2, -11.5, ["D5", "F#5", "A5", "D6", "F#6", "A6"], 2.3, ["D3", "A3", "D4", "F#4", "A4"], "D3", 70)
sting("mythic", 4.0, -10.5, ["D5", "E5", "A5", "B5", "E6", "A6", "B6", "E7"], 2.8, ["D2", "D3", "A3", "E4", "A4", "D5"], "D3", 110)
