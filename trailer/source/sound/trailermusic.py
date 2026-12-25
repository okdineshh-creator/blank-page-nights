"""The trailer's own music, written on its cuts: 117 beats, 150 a minute, D minor. The tune is the game's: up a fifth, a step higher and back.
Beats are the film's beats (12 pictures each), so a note at 57.5 lies exactly under the sun that hits the ground at beat 57.5.
The film was cut again after the music was written: CUTS says which beats of a part are used and where they lie now."""
from trailerkit import *

T = None  # the tape
B = BEAT


def tone(row, voice, at, length, n, v=0.8, gain=1.0, **k):
    T.play(row, voice, at * B, length * B, number(n) if isinstance(n, str) else n, v, gain, **k)


def line(row, voice, text, at, v=0.8, gain=1.0, up=0, legato=0.96, grow=0.0, **k):
    """'D4:1 A4:.5 R:1' from a beat on."""
    notes = [t.split(":") for t in text.split()]
    whole = sum(float(b) for _, b in notes)
    pos = 0.0
    for n, d in notes:
        d = float(d)
        if n != "R":
            tone(row, voice, at + pos, d * legato, number(n) + up, min(1, v + grow * pos / whole), gain, **k)
        pos += d


def stack(row, voice, at, length, name, centre, n, v=0.8, gain=1.0, wide=0.7, **k):
    """A whole chord."""
    notes = near(chord(name)[1], centre, n)
    for i, m in enumerate(notes):
        T.play(row, voice, at * B, length * B, m, v, gain, pan=(i / max(1, n - 1) - 0.5) * wide, **k)


def beat_row(row, drum, at, text, gain=1.0, step=0.25, grow=(1, 1), **k):
    """X great, x normal, o soft, . nothing: one sign for each sixteenth from a beat on."""
    text = text.replace(" ", "")
    for i, c in enumerate(text):
        if c != ".":
            g = grow[0] + (grow[1] - grow[0]) * i / max(1, len(text) - 1)
            T.hit(row, drum, (at + i * step) * B, min(1, {"X": 1.0, "x": 0.72, "o": 0.45}[c] * (0.5 + 0.5 * g)), gain * g, **k)


def saw_away(voice, at, till, name, centre, pattern, step=0.25, v=(0.6, 0.9), gain=0.5, row="strings", n=4, **k):
    """The restless figure of the strings: pattern of chord notes, again and again."""
    notes = near(chord(name)[1], centre, n)
    m = int(round((till - at) / step))
    for i in range(m):
        p = pattern[i % len(pattern)]
        if p is None:
            continue
        x = i / max(1, m - 1)
        s = v[0] + (v[1] - v[0]) * x + (0.12 if i % len(pattern) == 0 else 0)
        T.play(row, voice, (at + i * step) * B, step * B * 1.2, notes[p % n] + 12 * (p // n), min(1, s), gain, pan=0.25 if i % 2 else -0.25, send=0.22, **k)


def strike(at, v=1.0, size="full", deep=33.0, hush_=True):
    """A great blow of the whole orchestra's drums."""
    x = {"small": 1.1, "half": 1.9, "full": 3.0, "huge": 4.6}[size]
    key = ("blast", size, round(deep), int(T.r.integers(0, 2)))
    if key not in T.kept:
        T.kept[key] = blast(T.r, 1.0, x, deep, 150 if size != "huge" else 175, {"small": 0.25, "half": 0.4, "full": 0.55, "huge": 0.7}[size])
    T.blow(T.kept[key], at * B, v * {"small": 0.5, "half": 0.72, "full": 0.95, "huge": 1.15}[size], {"small": 0.12, "half": 0.18, "full": 0.25, "huge": 0.3}[size], v * {"small": 0.35, "half": 0.6, "full": 0.85, "huge": 1.0}[size])
    if size != "small":
        T.hit("drums", row, at * B, 1.0, 0.8 * v, size=1.15)
        T.hit("drums", great, at * B, 1.0, 0.75 * v)
    if size in ("full", "huge"):
        T.hit("air", crash, at * B, 1.0, 0.55 * v, pan=0.3, send=0.35)
        T.hit("air", crash, at * B + 0.3, 0.8, 0.4 * v, pan=-0.35, send=0.35)


# ═════════════ 1. the hook: the world stands almost still ═════════════


def hook():
    x = blast(T.r, 1.0, 4.4, 30, 120, 0.9, 0)
    slow = np.stack([np.interp(np.arange(0, len(x), 0.55), np.arange(len(x)), x[:, s]) for s in range(2)], 1)
    T.put("hits", both(slow, lambda c: low(c, 2600)), 0, 1.0, send=0.4)
    tone("bells", gong, 0, 6, "D2", 1.0, 0.9, send=0.6)
    tone("bells", gong, 0.02, 6, "A2", 0.6, 0.35, send=0.7)
    # the floor: cellos and basses that breathe
    for n, g in (("D1", 0.55), ("D2", 0.7), ("A2", 0.5)):
        tone("strings", strings, 0.0, 10.9, n, 0.35, g, attack=0.9, send=0.45)
    tone("choir", choir, 1.0, 4.9, "D3", 0.4, 0.4, vowel="u", send=0.8)
    tone("choir", choir, 6.0, 4.95, "D3", 0.6, 0.5, vowel="o", send=0.8)
    tone("choir", choir, 6.0, 4.95, "A3", 0.6, 0.42, vowel="o", send=0.8, pan=0.3)
    # the tune, far away and very slow: D, A, B flat, A
    for n, at, d in (("D4", 1.2, 2.0), ("A4", 3.2, 2.0), ("Bb4", 5.2, 1.9), ("A4", 7.1, 3.8)):
        tone("brass", horn, at, d, n, 0.55, 0.85, send=0.85)
        tone("choir", choir, at, d, n, 0.5, 0.5, vowel="u", send=0.9)
        tone("strings", fiddle, at, d, number(n) + 12, 0.4, 0.13, send=0.9, pan=-0.3)
    # the heart gets faster
    for at, v in ((2.6, 0.55), (5.1, 0.65), (7.2, 0.8), (8.7, 0.9), (9.8, 1.0)):
        T.hit("hits", heart, at * B, v, 0.9, send=0.25)
    # what falls comes closer
    T.put("rise", riser(T.r, 6.0 * B / FPS, 90, 4200, True, -3.4), 5.0 * B, 0.85, send=0.25)
    T.put("rise", riser(T.r, 2.0 * B / FPS, 300, 9000, False, -2.0), 9.0 * B, 0.5, send=0.15)
    beat_row("drums", row, 8.5, "....o...x.xX"[2:], 0.5, 0.25, (0.5, 1.0))
    tone("strings", shiver, 7.1, 3.85, "D6", 0.5, 0.16, send=0.5)
    tone("strings", shiver, 8.5, 2.45, "Eb6", 0.6, 0.18, send=0.5)
    # it tears
    strike(11, 1.0, "full", 34)
    tone("horns", braam, 11, 1.3, "D2", 1.0, 0.75, send=0.4)
    stack("choir", shout, 11, 0.8, "Dm", 64, 4, 1.0, 0.5, send=0.5)


# ═════════════ 2. choose your grimoire: a wheel that runs faster and faster ═════════════

WHEEL = [112, 119, 125, 130, 135]


def wheel():
    for i, (p, n) in enumerate(zip(WHEEL, "D4 F4 A4 C5 E5".split())):
        u = i / 4
        T.hit("wood", rims, p, 0.6 + 0.4 * u, 0.8, send=0.2)
        T.hit("drums", row, p, 0.45 + 0.4 * u, 0.5, size=0.9)
        for d, g in ((0, 0.62), (-12, 0.6)):
            T.play("strings", bow, p, 5, number(n) + d, 0.65 + 0.35 * u, g, send=0.25)
        T.play("brass", brass, p, 3, number(n) - 12, 0.45 + 0.4 * u, 0.34 + 0.2 * u, send=0.3)
    beat_row("drums", snare, 10.5, "oooxxxxXXXXXXXXXX", 0.32, 0.0625, (0.4, 1.0), pan=0.1)
    T.put("rise", riser(T.r, 2.2 * B / FPS, 200, 8500, True, -2.2), 9.38 * B, 0.6, send=0.15)
    # this one is yours: one bright breath, then we fall into it
    at = 139 / 12
    strike(at, 0.62, "half", 40)
    stack("choir", choir, at, 1.4, "Bb", 65, 4, 0.8, 0.55, send=0.8)
    stack("strings", strings, at, 1.4, "Bb", 62, 4, 0.8, 0.5, attack=0.04, send=0.6)
    tone("low", deep, at, 1.4, "Bb1", 0.9, 0.8)
    for i, n in enumerate("Bb3 D4 F4 C5 D5 F5 Bb5 C6 D6 F6".split()):
        tone("bells", harp, at + i * 0.09, 1, n, 0.7, 0.5, pan=-0.5 + i * 0.1, send=0.6)
    strike(13.25, 0.55, "small", 44)
    beat_row("drums", row, 13.25, "oxX", 0.62, 0.25, (0.7, 1.0))
    T.put("rise", riser(T.r, 0.8 * B / FPS, 300, 8000, True, -2.0), 13.2 * B, 0.5, send=0.15)


# ═════════════ 3. six spells: a pulse of three ═════════════


def spells():
    chords = ["Dm", "Bb", "F", "C", "Gm", "A"]
    tune = ["A4:1 D5:.5", "F5:1 D5:.5", "A5:1 F5:.5", "G5:1 E5:.5", "Bb5:.75 A5:.25 G5:.5", "A5:.5 C#6:.75"]
    for k, (c, t) in enumerate(zip(chords, tune)):
        at = 18 + 1.5 * k
        u = k / 5
        strike(at, 0.72 + 0.16 * u, "half", 38)
        line("brass", brass, t, at, 0.75 + 0.2 * u, 0.62, up=-12, send=0.35)
        line("brass", horn, t, at, 0.8 + 0.2 * u, 0.7, up=-12, send=0.4)
        line("strings", strings, t, at, 0.8 + 0.2 * u, 0.62, attack=0.03, send=0.4)
        saw_away(bow, at, at + 1.5, c, 57, [0, 2, 1, 3, 2, 1], 0.25, (0.6, 0.85), 0.52)
        saw_away(bow, at, at + 1.5, c, 45, [0, 0, 1, 0, 0, 2], 0.25, (0.7, 0.95), 0.6)
        root = 38 + (chord(c)[0] - 2) % 12
        root -= 12 if root > 45 else 0
        for i, s in ((0, 1.0), (0.5, 0.7), (1.0, 0.8)):
            tone("low", growl, at + i, 0.42, root, s, 0.5)
        stack("choir", choir, at, 1.4, c, 62, 3, 0.7 + 0.3 * u, 0.36 + 0.2 * u, send=0.6)
        beat_row("drums", row, at, ". . x . x x" if k % 2 == 0 else ". . x x x X", 0.55)
        beat_row("wood", rims, at, "x . x x . x", 0.34)
        beat_row("wood", shaker, at, "x o x o x o", 0.4, pan=0.4)
    for k in (0, 2, 4):
        tone("horns", braam, 18 + 1.5 * k, 1.25, ["D2", None, "F2", None, "G1"][k], 0.8, 0.42, send=0.35)


# ═════════════ 4. the forge: iron, pressure, nothing, and then everything ═════════════


def forge():
    strike(26.5, 0.6, "half", 36)
    for at, v in ((26.5, 0.9), (27.33, 0.7), (28.0, 0.9)):
        T.hit("drums", row, at * B, v, 0.7, size=1.3)
        tone("strings", bow, at, 0.3, "D3", 0.9, 0.7)
        tone("strings", bow, at, 0.3, "D2", 0.9, 0.7)
    tone("strings", strings, 26.4, 3.5, "D2", 0.5, 0.45, attack=0.4)
    # the machine starts
    saw_away(growl, 28.0, 32.9, "D5", 38, [0, 0, 0, 0], 0.5, (0.4, 0.95), 0.55, "low")
    saw_away(bow, 28.5, 32.9, "Dm", 50, [0, 0, 1, 0, 0, 2, 0, 1], 0.25, (0.45, 0.9), 0.5)
    beat_row("wood", rims, 28.5, "o.o.o.o. x.x. x.x. x.xx x...", 0.4, 0.25, (0.6, 1.0))
    for at, v in ((30, 0.78), (31, 0.88), (32, 1.0)):
        strike(at, v, "half" if at < 32 else "full", 36)
        for f, g in ((620, 0.5), (1250, 0.55), (1880, 0.3)):
            T.put("iron", anvil(T.r, 1.0, f), at * B, g * v, pan=0.1, send=0.4)
        stack("brass", brass, at, 0.4, "Dm", 53 + 3 * (at - 30), 3, v, 0.42, send=0.35)
    tone("horns", braam, 32, 1.0, "D2", 1.0, 0.7, send=0.4)
    # it groans: everything climbs by half steps, beat by beat
    for i, n in enumerate("D5 Eb5 E5 F5 F#5 G5".split()):
        at = 33 + i
        v = 0.45 + 0.09 * i
        tone("strings", shiver, at, 1.02, n, v, 0.3 + 0.04 * i, send=0.35)
        tone("strings", shiver, at, 1.02, number(n) - 12, v, 0.3 + 0.04 * i, send=0.35, pan=0.3)
        tone("strings", strings, at, 1.0, number(n) - 24, v, 0.4 + 0.04 * i, attack=0.05)
        tone("brass", brass, at, 0.98, number(n) - 24, v * 0.9, 0.2 + 0.06 * i, send=0.3)
        tone("choir", choir, at, 1.0, number(n) - 12, v, 0.16 + 0.07 * i, vowel="o" if i < 3 else "a", send=0.6)
    for at, step, m in ((33, 0.5, 4), (35, 0.25, 8), (37, 0.125, 8), (38, 0.0625, 14)):
        for i in range(m):
            u = (at + i * step - 33) / 5.9
            T.hit("drums", row, (at + i * step) * B, 0.35 + 0.55 * u, 0.32 + 0.3 * u * (1 if step > 0.1 else 0.55), size=1.0 - 0.25 * u, men=6)
    beat_row("low", growl_hit, 33, "X.x.X.x.X.x.X.xxXxxxXxx", 0.42, 0.25, (0.6, 1.0))
    T.put("rise", riser(T.r, 5.92 * B / FPS, 110, 9000, True, -2.8), 33.0 * B, 1.0, send=0.2)
    T.hit("air", swellcym, 34.4 * B, 1.0, 0.5, sec=round(4.5 * B / FPS, 2))
    # dead silence from 38.92 to 41, set in finish()
    strike(41, 1.0, "huge", 29)
    tone("horns", braam, 41, 2.6, "D1", 1.0, 0.95, send=0.45)
    tone("horns", braam, 41, 2.6, "D2", 1.0, 0.6, send=0.45)
    for at, c, d in ((41, "Dm", 1.5), (42.5, "Bb", 1.0), (43.5, "C", 1.0), (44.5, "A", 1.0)):
        stack("choir", choir, at, d, c, 67, 5, 1.0, 0.62, send=0.7)
        stack("choir", choir, at, d, c, 53, 3, 1.0, 0.5, send=0.6, vowel="o")
        stack("brass", brass, at, d, c, 58, 4, 0.9, 0.42, send=0.4)
        stack("strings", strings, at, d, c, 74, 4, 0.95, 0.42, attack=0.03, send=0.45)
        tone("low", growl, at, d, 26 + (chord(c)[0] - 2) % 12, 0.9, 0.6)
    line("brass", horn, "D4:1 A4:1 Bb4:1 A4:.75 C#5:.75", 41, 1.0, 1.05, send=0.5)
    line("strings", strings, "D5:1 A5:1 Bb5:1 A5:.75 C#6:.75", 41, 0.95, 0.6, attack=0.03, send=0.5)
    strike(44.17, 0.7, "half", 36)
    beat_row("drums", row, 42, "x...X...x.x.....", 0.7)
    beat_row("drums", row, 45, "xxXX", 0.72, 0.25, (0.8, 1.0))
    beat_row("wood", rims, 41.5, "..o.o.o.o.o.x.x.xx", 0.4)


def growl_hit(r, v):
    """Low strings, one bite."""
    return growl(r, hertz(38), 0.16, v)


# ═════════════ 5. unleash it: nine ultimates ═════════════


def full(at, till, c, tune=None, v=0.95, drums_="X.x.xx", figure=(0, 2, 1, 3, 2, 1), choir_=0.55, brassy=0.5, high_=0, oct_=0):
    """The whole orchestra from one blow to the next."""
    d = till - at
    root = 38 + (chord(c)[0] - 2) % 12
    root -= 12 if root > 45 else 0
    if tune:
        line("brass", horn, tune, at, v, 0.95, up=-12, send=0.42)
        line("brass", brass, tune, at, v * 0.95, 0.5, up=-12, send=0.35)
        line("strings", strings, tune, at, v, 0.62, attack=0.03, send=0.42)
        line("choir", choir, tune, at, v, 0.36, send=0.65)
        if high_:
            line("strings", strings, tune, at, v, high_, up=12, attack=0.04, send=0.5)
    saw_away(bow, at, till, c, 57, list(figure), 0.25, (0.7, 0.9), 0.5)
    saw_away(bow, at, till, c, 45, [0, 0, 1, 0, 0, 2], 0.25, (0.75, 0.95), 0.6)
    stack("choir", choir, at, d * 0.97, c, 60, 4, v, choir_, send=0.6)
    stack("brass", brass, at, min(d * 0.95, 0.9), c, 55, 3, v, brassy, send=0.35)
    k = 0.0
    while k < d - 0.1:
        tone("low", growl, at + k, min(0.45, d - k), root, 0.95 if k == 0 else 0.7, 0.55)
        k += 0.5
    n = int(round(d / 0.25))
    beat_row("drums", row, at, ("." + (drums_ * 4)[1:n])[:n], 0.58)
    beat_row("wood", rims, at, ("xoxxox" * 5)[:n], 0.32)
    beat_row("wood", shaker, at, ("xoxoxo" * 5)[:n], 0.4, pan=0.4)


def ultimates():
    strike(46, 0.95, "full", 33)
    tone("horns", braam, 46, 1.2, "D2", 1.0, 0.6, send=0.35)
    full(46, 47.5, "Dm", "A4:.5 D5:.5 E5:.5")
    strike(47.5, 0.85, "half", 38)
    full(47.5, 48.5, "F", "F5:1")
    strike(48.5, 0.9, "half", 36)
    full(48.5, 50, "Bb", "F5:1 D5:.5")
    strike(50, 0.92, "full", 35)
    tone("horns", braam, 50, 1.2, "C2", 0.9, 0.5, send=0.35)
    full(50, 51.5, "C", "E5:1 G5:.5")
    strike(51.5, 0.9, "full", 40)
    full(51.5, 52, "C", "G5:.5", drums_="X.")
    strike(52, 0.95, "full", 32)
    full(52, 52.67, "Dm", "A5:.67", drums_="X.x", high_=0.3)
    # winter: everything holds its breath, only glass and very high strings
    for n, g in (("D6", 0.3), ("A5", 0.34), ("F6", 0.22)):
        tone("strings", shiver, 52.7, 2.25, n, 0.7, g, send=0.6)
    for i, n in enumerate("D6 F6 A6 G6 F6 D6 C6 D6 F6 A6 D7 A6".split()):
        tone("bells", glasses, 52.75 + i * 0.1875, 0.5, n, 0.55 + 0.02 * i, 0.26, pan=-0.5 + (i * 0.37) % 1, send=0.75)
    tone("choir", choir, 52.8, 2.1, "D4", 0.45, 0.4, vowel="u", send=0.9)
    tone("choir", choir, 52.8, 2.1, "G4", 0.45, 0.36, vowel="u", send=0.9)
    tone("bells", gong, 53.92, 3, "G2", 0.7, 0.45, send=0.7)
    T.hit("hits", heart, 53.0 * B, 0.7, 0.8)
    T.put("rise", riser(T.r, 1.2 * B / FPS, 500, 9500, False, -1.6), 53.75 * B, 0.62, send=0.2)
    strike(55, 0.95, "full", 37)
    stack("choir", shout, 55, 0.8, "A", 66, 4, 1.0, 0.55, send=0.5)
    stack("choir", choir, 55, 1.0, "A", 66, 4, 0.9, 0.5, send=0.7)
    stack("strings", strings, 55, 1.0, "A", 76, 4, 0.9, 0.45, attack=0.02, send=0.5)
    stack("brass", brass, 55, 0.9, "A", 57, 4, 0.95, 0.5, send=0.4)
    tone("low", growl, 55, 1.0, "A1", 0.9, 0.6)
    for i, n in enumerate("E6 C#6 A5 E5 C#5 A4".split()):
        tone("bells", glasses, 55.02 + i * 0.09, 0.5, n, 0.8, 0.3, pan=0.5 - i * 0.2, send=0.6)
    # the sun rises: one long pull upwards
    tone("strings", shiver, 56, 1.4, "A4", 0.7, 0.42)
    tone("strings", shiver, 56, 1.4, "C#5", 0.7, 0.36, pan=0.3)
    tone("strings", shiver, 56.7, 0.7, "E5", 0.9, 0.4, pan=-0.3)
    tone("low", growl, 56, 1.4, "A1", 0.8, 0.5)
    for i in range(11):
        T.hit("drums", row, (56 + i * 0.125) * B, 0.35 + 0.055 * i, 0.34, size=1.2 - i * 0.04)
    line("brass", brass, "A3:.5 C#4:.5 E4:.4", 56, 0.6, 0.55, grow=0.4)
    T.put("rise", riser(T.r, 1.4 * B / FPS, 160, 9000, True, -2.0), 56.0 * B, 0.8, send=0.15)
    # the tune of the blank page, as large as it gets: one note for each blow
    for at, till, c, t, n in ((57.5, 59, "Dm", "D5:1.25 E5:.25", "D2"), (59, 60.5, "F", "A5:1.25 G5:.25", "F2"), (60.5, 62, "Bb", "Bb5:1.25 C6:.25", "Bb1"), (62, 62.67, "A", "A5:.67", "A1")):
        strike(at, 1.0 if at != 59 else 0.85, "full", 31)
        full(at, till, c, t, 1.0, "X.x.xx" if at != 60.5 else "X.xxxX", choir_=0.7, brassy=0.62, high_=0.34)
        tone("horns", braam, at, min(1.3, till - at), n, 1.0, 0.5, send=0.4)
    # the moon goes dark: the orchestra is gone, only the hall and a heart
    tone("choir", choir, 62.8, 2.1, "D3", 0.6, 0.6, vowel="u", send=0.9)
    tone("choir", choir, 62.8, 2.1, "Eb3", 0.5, 0.34, vowel="u", send=0.9)
    tone("bells", gong, 62.72, 3, "D2", 0.9, 0.6, send=0.7)
    for at, v in ((63.0, 0.9), (64.0, 1.0)):
        T.hit("hits", heart, at * B, v, 1.0)
    tone("strings", shiver, 63.4, 1.45, "Ab5", 0.7, 0.24, send=0.5)
    T.put("rise", suck(T.r, 1.35 * B / FPS), 63.6 * B, 0.8, send=0.2)
    strike(65, 1.0, "huge", 28)
    tone("horns", braam, 65, 1.4, "D1", 1.0, 0.85, send=0.45)
    full(65, 66.5, "Dm", "D5:.75 F5:.75", 1.0, "X.x.xX", choir_=0.75, brassy=0.66, high_=0.36)
    stack("choir", shout, 65, 0.8, "Dm", 64, 4, 1.0, 0.5, send=0.5)
    strike(66.5, 0.9, "full", 34)
    full(66.5, 67.17, "C", "E5:.67", 1.0, "Xxx", choir_=0.7, brassy=0.6)


# ═════════════ the devil out of the forge ═════════════


def beast():
    strike(32, 1.0, "huge", 27)
    tone("horns", braam, 32, 0.95, "D1", 1.0, 1.0, send=0.45)
    T.put("choir", cluster(T.r, 0.55, 74, 8, -14), 32 * B, 0.7, send=0.7)
    # claws in the crack: iron and low strings, no tune, no light
    for at, n, v in ((33, "Eb2", 0.85), (33.5, "D2", 0.95)):
        strike(at, v, "half", 34)
        for up in (0, 12, 13, 24):
            tone("strings", bow, at, 0.42, number(n) + up, 1.0, 0.75, send=0.35)
        tone("horns", braam, at, 0.42, n, 0.9, 0.6, send=0.3)
    beat_row("drums", row, 33.5, ".xxX", 0.5, 0.125, (0.7, 1.0), size=1.25)
    # two eyes: a heart, nothing else
    for at, v in ((34.0, 0.9), (34.5, 1.0)):
        T.hit("hits", heart, at * B, v, 1.1, send=0.3)
    tone("strings", shiver, 34.0, 0.95, "Eb6", 0.6, 0.2, send=0.6)
    tone("strings", shiver, 34.0, 0.95, "D6", 0.6, 0.2, send=0.6, pan=0.4)
    T.put("rise", suck(T.r, 0.95 * B / FPS), 34.03 * B, 0.95, send=0.2)
    # it breaks out
    strike(35, 1.0, "huge", 29)
    stack("choir", shout, 35, 0.8, "Dm", 66, 5, 1.0, 0.65, send=0.5)
    full(35, 36, "Dm", "D5:.5 F5:.5", 1.0, "X.xxxX", (0, 1, 2, 3, 2, 1), 0.7, 0.62, 0.3)
    strike(36, 1.0, "full", 31)
    full(36, 36.5, "Bb", "Bb5:.5", 1.0, "X.", (0, 1, 2, 3), 0.7, 0.62, 0.3)
    # it roars: the orchestra bends under it
    strike(36.5, 1.0, "huge", 26)
    tone("horns", braam, 36.5, 1.9, "D1", 1.0, 1.0, send=0.45)
    tone("horns", braam, 36.5, 1.9, "Ab1", 1.0, 0.7, send=0.45)
    T.put("choir", cluster(T.r, 1.9 * B / FPS, 62, 8, 6), 36.5 * B, 0.5, send=0.6)
    for i in range(14):
        T.hit("drums", row, (36.75 + i * 0.125) * B, 0.5 + 0.035 * i, 0.4, size=1.3)


def giant():
    """Rock stands up."""
    for i, n in enumerate("A1 Bb1 C2 C#2".split()):
        tone("horns", braam, 46 + i * 0.25, 0.25, n, 0.7 + 0.1 * i, 0.55, send=0.3)
        tone("brass", brass, 46 + i * 0.25, 0.24, number(n) + 12, 0.7 + 0.1 * i, 0.55, send=0.3)
        tone("strings", bow, 46 + i * 0.25, 0.24, number(n) + 24, 0.8, 0.6)
    for i in range(16):
        T.hit("drums", row, (46 + i / 16) * B, 0.3 + 0.045 * i, 0.34, size=1.3 - 0.02 * i)
    T.put("rise", riser(T.r, 0.97 * B / FPS, 140, 8000, True, -1.6), 46 * B, 0.7, send=0.15)


def dash():
    """Wave, wall, on."""
    for at, d, c, t in ((54, 1.0, "Bb", "D6:.75 C6:.25"), (55, 0.17, "A", "E6:.17")):
        strike(at, 0.9, "full" if at == 54 else "half", 36)
        full(at, at + d, c, t, 1.0, "X.xx", choir_=0.6, brassy=0.6, high_=0.3)
    beat_row("wood", snare, 54, "xooxooxooxooxxxx", 0.26, 0.0625, (0.7, 1.0))
    T.put("rise", riser(T.r, 1.25 * B / FPS, 160, 7000, True, -2.0), 55.2 * B, 0.7, send=0.15)


# ═════════════ 6. six lands: the tune flies ═════════════


def lands():
    legs = [("F", "F5:1.5"), ("C", "G5:1 E5:.5"), ("Dm", "A5:1.5"), ("Bb", "Bb5:1 A5:.5"), ("C", "C6:1 D6:.5"), ("A", "E6:1.5")]
    stack("strings", strings, 67.2, 0.78, "F", 60, 3, 0.7, 0.5, attack=0.1)
    line("strings", strings, "C5:.4 D5:.4", 67.2, 0.8, 0.7, attack=0.03)
    line("brass", horn, "C4:.4 D4:.4", 67.2, 0.8, 0.8)
    for k, (c, t) in enumerate(legs):
        at = 68 + 1.5 * k
        u = k / 5
        root = 38 + (chord(c)[0] - 2) % 12
        root -= 12 if root > 45 else 0
        line("strings", strings, t, at, 0.95, 0.85, attack=0.05, send=0.5, legato=1.02)
        line("strings", strings, t, at, 0.9, 0.7, up=-12, attack=0.05, send=0.5, legato=1.02)
        line("brass", horn, t, at, 0.95, 0.95, up=-12, send=0.5, legato=1.0)
        line("choir", choir, t, at, 0.9, 0.5 + 0.15 * u, send=0.75, legato=1.05)
        stack("choir", choir, at, 1.5, c, 60, 3, 0.8, 0.42, send=0.7)
        stack("strings", strings, at, 1.5, c, 57, 3, 0.8, 0.4, attack=0.06)
        saw_away(harp, at, at + 1.5, c, 67, [0, 1, 2, 3, 4, 5, 6, 7, 6, 5, 4, 3], 0.125, (0.55, 0.75), 0.36, "bells")
        saw_away(bow, at, at + 1.5, c, 52, [0, 2, 1, 2, 0, 2], 0.25, (0.6, 0.8), 0.42)
        tone("low", growl, at, 0.45, root, 0.9, 0.55)
        tone("low", growl, at + 0.5, 0.95, root, 0.8, 0.5)
        # hoofbeats: the wave is struck, the wall bursts
        T.hit("drums", row, at * B, 0.75, 0.6)
        strike(at + 0.5, 0.62 + 0.12 * u, "half", 40)
        beat_row("drums", row, at + 0.75, "o.xx"[: 3 if k < 5 else 4], 0.42)
        beat_row("wood", shaker, at, "xoxoxo", 0.42, pan=-0.4)
    T.put("rise", riser(T.r, 1.6 * B / FPS, 180, 7000, True, -2.2), 75.9 * B, 0.65, send=0.15)
    beat_row("drums", row, 76.25, "xxXxX", 0.55, 0.25, (0.8, 1.0), size=1.3)


# ═════════════ 7. twelve bosses: heavy, half as fast, one step too close ═════════════


def bosses():
    legs = [(77.5, 79, "Dm", "D1"), (79, 80.5, "Eb", "Eb1"), (80.5, 82, "Bbm", "Bb0"), (82, 83.5, "C", "C1"), (83.5, 84.1, "A", "A0")]
    saw_away(growl, 76.2, 77.5, "D5", 38, [0, 0, 0], 0.25, (0.5, 0.95), 0.5, "low")
    for i, (at, till, c, n) in enumerate(legs):
        strike(at, 0.95, "full", 30)
        tone("horns", braam, at, till - at - 0.12, n, 1.0, 0.95, send=0.4)
        tone("horns", braam, at, till - at - 0.12, number(n) + 12, 1.0, 0.62, send=0.4)
        stack("choir", shout, at, 0.7, c, 62, 4, 1.0, 0.6, send=0.5)
        stack("choir", choir, at, till - at, c, 55, 4, 0.9, 0.42, vowel="o", send=0.6)
        m = int(round((till - at) / 0.25))
        cell = [0, 0, 1, 0, 3, 1] if i % 2 == 0 else [0, 1, 0, 3, 1, 0]
        base = number(n) + 24
        base -= 12 if base > 45 else 0
        for j in range(m):
            T.play("strings", bow, (at + j * 0.25) * B, 3.4, base + cell[j % 6], 0.85, 0.72, pan=0.25 if j % 2 else -0.25, send=0.2)
            T.play("strings", bow, (at + j * 0.25) * B, 3.4, base + 12 + cell[j % 6], 0.8, 0.5, pan=-0.25 if j % 2 else 0.25, send=0.2)
        beat_row("drums", row, at + 0.75, ("x.x" if i != 3 else "xxX")[: max(0, m - 3)], 0.62, size=1.25)
        beat_row("wood", rims, at, "..x.x."[:m], 0.36)
    strike(82.33, 0.5, "small", 44)


# ═════════════ 8. break every barrier, train harder, be reborn, walk together ═════════════


def run():
    beats = [84.5, 85.25, 86.0, 86.75, 87.5]
    chords = ["Dm", "F", "Gm", "Bb", "C"]
    T.put("rise", riser(T.r, 3.6 * B / FPS, 250, 9500, True, -2.0), 84.3 * B, 0.62, send=0.12)
    for i, (at, c) in enumerate(zip(beats, chords)):
        d = 0.75 if i < 4 else 0.42
        u = i / 4
        strike(at, 0.72 + 0.2 * u, "half", 38)
        stack("brass", brass, at, d * 0.8, c, 60 + 2 * i, 4, 0.95, 0.55, send=0.35)
        stack("choir", shout, at, 0.6, c, 64 + 2 * i, 3, 1.0, 0.45, send=0.45)
        stack("choir", choir, at, d, c, 64 + 2 * i, 3, 0.9, 0.36, send=0.6)
        root = 38 + (chord(c)[0] - 2) % 12
        root -= 12 if root > 45 else 0
        for j in range(int(d / 0.25)):
            tone("low", growl, at + j * 0.25, 0.22, root, 0.95 if j == 0 else 0.7, 0.55)
        saw_away(bow, at, at + d, c, 69, [0, 1, 2, 3, 4, 5], 0.125, (0.7, 0.95), 0.44)
        saw_away(bow, at, at + d, c, 50, [0, 0, 1], 0.25, (0.8, 0.95), 0.55)
    line("brass", horn, "D4:.75 A4:.75 Bb4:.75 D5:.75 E5:.42", 84.5, 1.0, 1.0, send=0.4)
    line("strings", strings, "D5:.75 A5:.75 Bb5:.75 D6:.75 E6:.42", 84.5, 0.95, 0.6, attack=0.02, send=0.4)
    beat_row("wood", snare, 84.25, "xoo" * 9 + "xx", 0.26, 0.125, (0.6, 1.0))
    beat_row("wood", shaker, 84.25, "xoxoxoxoxoxoxo", 0.45, 0.25, pan=0.4)


def train():
    """The bell answers in major, the gold runs up the scale."""
    for at, v in ((87.92, 0.9), (89.5, 1.0)):
        strike(at, v, "full", 32)
        stack("choir", choir, at, 1.45 if at < 89 else 1.2, "D", 66, 4, 0.9, 0.42, send=0.8)
        stack("strings", strings, at, 1.45 if at < 89 else 1.2, "D", 62, 4, 0.9, 0.42, attack=0.02, send=0.5)
        stack("brass", brass, at, 0.8, "D", 57, 3, 0.9, 0.42, send=0.4)
        tone("bells", ring, at, 3, "D4", 1.0, 0.6, send=0.7)
        tone("bells", ring, at, 3, "D5", 0.9, 0.36, send=0.7, pan=0.2)
        tone("low", growl, at, 1.2, "D2", 0.8, 0.5)
    scale = "D5 E5 F#5 A5 B5 D6 E6 F#6 A6 B6 D7".split()
    for i, n in enumerate(scale[:10]):
        tone("bells", glasses, 88.25 + i * 0.125, 0.4, n, 0.7, 0.34, pan=-0.4 + 0.08 * i, send=0.5)
    for i, n in enumerate(scale):
        tone("bells", glasses, 89.7 + i * 0.09, 0.4, n, 0.8, 0.36, pan=0.4 - 0.08 * i, send=0.5)
    beat_row("drums", row, 88.5, "x.xX", 0.5)
    beat_row("wood", clap, 88.67, "..x...x.", 0.4, 0.25)
    beat_row("wood", rims, 88, "o.x.o.x.o.x", 0.3)


def rebirth():
    """The pages close to a bud, nothing, and then golden wings."""
    # everything is drawn inwards: harp and glass run together, the choir breathes in
    run = "D6 A5 F#5 D5 E6 B5 A5 F#5 F#6 D6 B5 A5 A6 F#6 E6 D6 B6 A6 F#6 E6 D7 B6 A6 F#6".split()
    for i, n in enumerate(run):
        at = 90.78 + 1.68 * (1 - (1 - i / len(run)) ** 1.7)
        tone("bells", harp, at, 0.6, n, 0.45 + 0.02 * i, 0.34, pan=0.8 * math.cos(i * 1.3) * (1 - i / 26), send=0.5)
        if i % 2 == 0:
            tone("bells", glasses, at, 0.4, n, 0.4 + 0.02 * i, 0.2, pan=-0.8 * math.cos(i * 1.3) * (1 - i / 26), send=0.5)
    for n, g in (("D4", 0.5), ("A4", 0.45), ("D5", 0.4), ("F#5", 0.34)):
        tone("choir", choir, 90.8, 1.7, n, 0.5, g, vowel="u", send=0.7)
    tone("strings", shiver, 90.8, 1.7, "A5", 0.6, 0.26, send=0.5)
    tone("strings", shiver, 90.8, 1.7, "D6", 0.6, 0.22, send=0.5, pan=0.3)
    T.put("rise", suck(T.r, 1.72 * B / FPS), 90.78 * B, 0.95, send=0.2)
    T.put("rise", riser(T.r, 1.72 * B / FPS, 400, 9800, True, -2.2), 90.78 * B, 0.6, send=0.15)
    beat_row("drums", row, 91.5, "ooxxxxXX", 0.4, 0.125, (0.5, 1.0))
    # and open: the brightest chord of the film
    strike(93, 0.95, "huge", 36)
    for at, c, d in ((93, "Bb", 1.0), (94, "C", 0.98)):
        stack("choir", choir, at, d, c, 67, 5, 1.0, 0.62, send=0.75)
        stack("choir", choir, at, d, c, 55, 3, 0.9, 0.42, send=0.6)
        stack("strings", strings, at, d, c, 74, 5, 0.95, 0.46, attack=0.02, send=0.5)
        stack("brass", brass, at, d * 0.9, c, 58, 4, 0.9, 0.46, send=0.4)
        tone("low", growl, at, d, 26 + (chord(c)[0] - 2) % 12, 0.85, 0.55)
        saw_away(harp, at, at + d, c, 72, [0, 1, 2, 3, 4, 5, 6, 7], 0.125, (0.7, 0.8), 0.42, "bells")
        saw_away(bow, at, at + d, c, 57, [0, 2, 1, 3], 0.25, (0.7, 0.9), 0.45)
    line("brass", horn, "D4:.5 F4:.5 G4:.5 E4:.5", 93, 1.0, 1.0, send=0.5)
    line("strings", strings, "D6:.5 F6:.5 G6:.5 E6:.5", 93, 0.95, 0.5, attack=0.03, send=0.5)
    line("strings", strings, "D5:.5 F5:.5 G5:.5 E5:.5", 93, 0.95, 0.6, attack=0.03, send=0.5)
    for i, n in enumerate("Bb5 D6 F6 Bb6 D7".split()):
        tone("bells", ring, 93 + i * 0.08, 3, n, 0.9, 0.36, pan=-0.5 + 0.25 * i, send=0.8)
    beat_row("drums", row, 93.5, "x.xxxX", 0.55, 0.25, (0.8, 1.0))
    beat_row("wood", shaker, 93, "xoxoxoxo", 0.4, pan=0.4)
    T.put("rise", suck(T.r, 0.9 * B / FPS), 94.1 * B, 0.6, send=0.2)


def bass(n, at, d, gain=1.15, slide=None):
    """One note of the deep walk: half growl, half ground."""
    f = hertz(number(n))
    t = clock(d * B / FPS + 0.25)
    way = np.ones(len(t)) if slide is None else 2 ** (slide / 12 * np.clip(t / (d * B / FPS), 0, 1) ** 3)
    x = np.sin(phase(f * way * (1 + 0.6 * np.exp(-t / 0.018)))) * edges(np.ones(len(t)), 0.003, 0.2)
    x = np.tanh(x * 2.8) * 0.5 + np.sin(phase(f * 0.5 * way)) * edges(np.ones(len(t)), 0.003, 0.2) * 0.5
    T.put("low", low(x, 1100), at * B, gain, send=0.05)


def clans():
    """Four clans, side by side: half as fast, deep and lazy, one step on every beat."""
    for at, v in ((95, 1.0), (96, 0.8), (97, 0.95), (98, 0.85)):
        strike(at, 0.72 * v, "half", 33)
        T.hit("drums", great, at * B, 1.0, 0.6 * v)
        T.hit("drums", row, at * B, 0.9, 0.55 * v, size=1.35)
    for n, at, d, s in (("D2", 95, 0.62, None), ("D2", 95.67, 0.2, None), ("F2", 96, 0.5, None), ("G2", 96.67, 0.3, None), ("D2", 97, 0.62, None), ("C2", 97.67, 0.25, None), ("Bb1", 98, 0.5, None), ("A1", 98.5, 0.42, 5)):
        bass(n, at, d, 1.15, s)
    for at in (95.5, 96.5, 97.5):
        T.hit("wood", clap, at * B, 1.0, 0.55, send=0.5)
        T.hit("wood", rims, at * B, 0.9, 0.4, send=0.3)
    for i in range(12):
        T.hit("wood", shaker, (95 + i / 3) * B, 0.85 if i % 3 == 0 else 0.45, 0.42, pan=0.35 if i % 2 else -0.35)
    line("brass", horn, "D3:.9 A3:.9 Bb3:.9 A3:.75", 95, 0.75, 0.95, send=0.55)
    line("brass", brass, "D3:.9 A3:.9 Bb3:.9 A3:.75", 95, 0.55, 0.42, send=0.45)
    line("choir", choir, "D4:.95 A4:.95 Bb4:.95 A4:.8", 95, 0.6, 0.5, vowel="o", send=0.8)
    tone("choir", choir, 95, 3.7, "D3", 0.6, 0.5, vowel="u", send=0.8)
    tone("strings", strings, 95, 3.7, "D3", 0.5, 0.36, attack=0.05, send=0.4)
    for i, n in enumerate("D5 F5 A5 E5 D5 F5 Bb5 A5 D5 F5 A5 G5".split()):
        tone("bells", harp, 95.33 + i * 0.29, 0.5, n, 0.5, 0.3, pan=-0.5 + (i * 0.37) % 1, send=0.6)
    # something falls from the sky
    T.put("rise", riser(T.r, 1.3 * B / FPS, 160, 6500, True, -2.2), 97.65 * B, 0.7, send=0.2)
    T.put("rise", suck(T.r, 0.9 * B / FPS), 98.05 * B, 0.7, send=0.2)


# ═════════════ 9. the bell lands, the wyrm bites ═════════════


def payoff():
    strike(93.5, 1.0, "huge", 29)
    tone("horns", braam, 93.5, 1.8, "Bb0", 1.0, 0.9, send=0.45)
    tone("horns", braam, 93.5, 1.8, "Bb1", 1.0, 0.6, send=0.45)
    for f, g in ((110, 0.5), (146.8, 0.55), (220, 0.3)):
        T.put("bells", bell(T.r, f, 4.5, 3.8, 0.9), 93.5 * B, g, send=0.6)
    stack("choir", choir, 93.5, 1.4, "Bb", 62, 4, 0.9, 0.5, send=0.7)
    stack("strings", shiver, 94.0, 1.9, "Bb", 70, 3, 0.8, 0.34)
    for i in range(16):
        T.hit("drums", row, (94 + i * 0.125) * B, 0.3 + 0.04 * i, 0.3 + 0.012 * i, size=1.15 - 0.02 * i)
    line("brass", brass, "D3:.5 F3:.5 A3:.5 C#4:.42", 94.0, 0.6, 0.62, grow=0.4)
    T.put("rise", riser(T.r, 1.9 * B / FPS, 200, 9500, True, -1.8), 94.0 * B, 0.8, send=0.15)
    strike(96, 1.0, "huge", 28)
    tone("horns", braam, 96, 0.9, "D1", 1.0, 1.0, send=0.4)
    stack("choir", shout, 96, 0.8, "Dm", 66, 5, 1.0, 0.7, send=0.5)
    stack("choir", choir, 96, 1.0, "Dm", 69, 4, 1.0, 0.55, send=0.6)
    stack("brass", brass, 96, 0.9, "Dm", 60, 5, 1.0, 0.55, send=0.4)
    stack("strings", strings, 96, 0.95, "Dm", 76, 4, 1.0, 0.5, attack=0.02)
    beat_row("drums", row, 96.25, "xxX", 0.75)
    strike(97, 1.0, "full", 33)
    for n in ("D2", "D3", "D4", "D5"):
        tone("brass", brass, 97, 0.35, n, 1.0, 0.6, send=0.4)
        tone("strings", bow, 97, 0.4, n, 1.0, 0.9)
    stack("choir", shout, 97, 0.5, "D5", 62, 3, 1.0, 0.6)


# ═════════════ 10. the devil heard you ═════════════

EYES = [81, 82.5, 83.5, 84.5, 85.25, 86, 86.5, 86.75, 87, 87.25]


def words_():
    # nothing. then a floor that hums wrong and mouths without words
    t = clock(4.8 * B / FPS + 0.3)
    a = curve([(0, 0), (0.7, 1, -1), (2.0, 0.9), (len(t) / SR, 0)], len(t) / SR)
    x = np.sin(TAU * 36.7 * t) * 0.7 + np.sin(TAU * 38.9 * t) * 0.6 + np.tanh(2 * np.sin(TAU * 73.4 * t) + np.sin(TAU * 77.8 * t)) * 0.16
    T.put("low", x * a, 76 * B, 0.7, send=0.3)
    T.put("ghosts", whispers(T.r, 2.25, 10, 10), 76 * B, 0.62, send=0.8)
    T.put("ghosts", turned(whispers(T.r, 1.4, 14, 8).mean(1)), 78.6 * B, 0.4, pan=-0.6, send=1.0)
    tone("strings", shiver, 77.3, 3.5, "D6", 0.35, 0.1, send=0.8)
    tone("strings", shiver, 78.3, 2.5, "Eb6", 0.35, 0.1, send=0.8, pan=0.4)
    for at, v in ((76.5, 0.8), (78.25, 0.85), (79.75, 0.95)):
        T.hit("hits", heart, at * B, v, 1.0, send=0.35)


def eyes():
    # one eye after the other, always a half step higher
    for i, at in enumerate(EYES):
        d = (EYES + [87.5])[i + 1] - at
        n = 38 + i
        u = i / 9
        strike(at, 0.62 + 0.03 * i, "half" if i < 5 else "small", 34 + i)
        for up, g in ((0, 0.8), (12, 0.75), (13, 0.5), (24, 0.5), (25, 0.36)):
            T.play("strings", bow, at * B, 6, n + up, 0.9, g * 0.9, pan=0.3 if up % 12 else -0.2, send=0.5)
        T.play("brass", brass, at * B, d * B * 0.7, n, 0.6 + 0.35 * u, 0.5, send=0.5)
        T.play("strings", shiver, at * B, d * B, n + 36, 0.4 + 0.5 * u, 0.1 + 0.16 * u, send=0.6)
        T.play("strings", shiver, at * B, d * B, n + 37, 0.4 + 0.5 * u, 0.08 + 0.14 * u, send=0.6, pan=0.4)
        if i < 5:
            T.hit("hits", heart, (at + d * 0.5) * B, 0.6, 0.6)
    T.put("rise", riser(T.r, 6.0 * B / FPS, 100, 9500, True, -3.0), 81.5 * B, 0.8, send=0.25)
    # all ten
    strike(87.5, 1.0, "huge", 27)
    tone("horns", braam, 87.5, 1.75, "D1", 1.0, 0.95, send=0.4)
    tone("horns", braam, 87.5, 1.75, "Ab1", 1.0, 0.7, send=0.4)
    T.put("choir", cluster(T.r, 1.8 * B / FPS, 74, 9, 5), 87.5 * B, 0.8, send=0.6)
    T.put("choir", cluster(T.r, 1.8 * B / FPS, 57, 6, -3, "o"), 87.5 * B, 0.6, send=0.6)
    for n, g in (("D6", 0.3), ("Eb6", 0.3), ("A6", 0.2), ("Bb6", 0.2)):
        tone("strings", shiver, 87.5, 1.82, n, 1.0, g, send=0.4)
    beat_row("drums", row, 88, "x.x.x.", 0.6, 0.25, (0.7, 1.0), size=1.2)


# ═════════════ 11. the fight before the castle ═════════════


def fight():
    for at, v in ((115, 0.9), (115.67, 0.95), (116.33, 1.0)):
        T.hit("hits", heart, at * B, v, 1.1)
    tone("strings", shiver, 115, 1.95, "Eb5", 0.7, 0.3)
    tone("strings", shiver, 115, 1.95, "D5", 0.7, 0.3, pan=0.4)
    tone("low", growl, 115, 1.9, "D2", 0.6, 0.5)
    T.put("rise", riser(T.r, 1.95 * B / FPS, 120, 8800, True, -2.0), 115 * B, 0.85, send=0.15)
    for i in range(12):
        T.hit("drums", row, (115.5 + i * 0.125) * B, 0.3 + 0.05 * i, 0.3, size=1.2)
    # the wings
    strike(117, 1.0, "huge", 28)
    tone("horns", braam, 117, 1.5, "D1", 1.0, 1.0, send=0.4)
    tone("horns", braam, 117, 1.5, "D2", 1.0, 0.6, send=0.4)
    tone("horns", braam, 118.5, 1.2, "Eb1", 1.0, 0.95, send=0.4)
    tone("horns", braam, 118.5, 1.2, "Eb2", 1.0, 0.6, send=0.4)
    for at, till, c, t in ((117, 118.5, "Dm", "D5:.75 F5:.75"), (118.5, 119.75, "Eb", "G5:.75 Bb5:.5")):
        full(at, till, c, t, 1.0, "X.xxxX", (0, 1, 2, 3, 2, 1), 0.72, 0.6, 0.3)
    strike(118.5, 0.85, "full", 32)
    # fist against fist: the tune once more, in blood
    strike(120, 1.0, "huge", 27)
    stack("choir", shout, 120, 0.8, "Dm", 66, 5, 1.0, 0.65, send=0.5)
    tone("horns", braam, 120, 1.35, "D1", 1.0, 1.0, send=0.4)
    full(120, 121.5, "Dm", "D5:.75 A5:.75", 1.0, "X.xxxX", (0, 1, 2, 3, 2, 1), 0.72, 0.62, 0.36)
    strike(121.5, 1.0, "full", 30)
    full(121.5, 122.67, "Bb", "Bb5:.75 A5:.42", 1.0, "X.xxX", (0, 1, 2, 3, 2, 1), 0.72, 0.62, 0.36)
    tone("horns", braam, 121.5, 1.1, "Bb0", 1.0, 0.9, send=0.4)
    # they press: nobody gives way, and it climbs and climbs
    steps = [("Gm", 122.67, 124.0), ("A", 124.0, 125.25), ("Bb", 125.25, 126.42)]
    for k, (c, at, till) in enumerate(steps):
        d = till - at
        stack("choir", choir, at, d, c, 64 + 3 * k, 5, 0.85 + 0.07 * k, 0.5 + 0.1 * k, send=0.6)
        stack("brass", brass, at, d, c, 57 + 3 * k, 4, 0.75 + 0.12 * k, 0.45 + 0.1 * k, send=0.35)
        stack("strings", shiver, at, d, c, 76 + 3 * k, 3, 0.8 + 0.1 * k, 0.3 + 0.05 * k, send=0.4)
        saw_away(bow, at, till, c, 57 + 3 * k, [0, 1, 2, 3, 2, 1], 0.125, (0.7, 0.95), 0.4)
        saw_away(growl, at, till, "D5", 38, [0, 0, 0, 0], 0.25, (0.7, 0.95), 0.5, "low")
    for at, till, step, g in ((122.67, 124, 0.25, 0.5), (124, 125.25, 0.125, 0.42), (125.25, 126.42, 0.0625, 0.3)):
        m = int(round((till - at) / step))
        for i in range(m):
            u = (at + i * step - 122.67) / 3.75
            T.hit("drums", row, (at + i * step) * B, 0.45 + 0.5 * u, g * (0.7 + 0.5 * u), size=1.2 - 0.3 * u)
    strike(122.67, 0.8, "half", 34)
    strike(124.0, 0.8, "half", 36)
    strike(125.25, 0.9, "half", 38)
    T.put("rise", riser(T.r, 3.75 * B / FPS, 110, 9800, True, -2.4), 122.67 * B, 1.0, send=0.15)
    T.put("choir", cluster(T.r, 2.4 * B / FPS, 70, 8, 7), 124.0 * B, 0.55, send=0.5)
    T.hit("air", swellcym, 123.6 * B, 1.0, 0.5, sec=round(2.8 * B / FPS, 2))


# ═════════════ 12. the name ═════════════


def title():
    strike(127, 1.0, "huge", 26)
    strike(127.01, 0.6, "huge", 34)
    tone("horns", braam, 127, 3.6, "D1", 1.0, 1.05, send=0.5)
    tone("horns", braam, 127, 3.2, "D2", 1.0, 0.7, send=0.5)
    tone("bells", gong, 127, 8, "D2", 1.0, 1.0, send=0.7)
    for f, g in ((73.4, 0.5), (146.8, 0.5), (220.2, 0.32), (293.7, 0.3)):
        T.put("bells", bell(T.r, f, 5.0, 4.4, 0.8), 127 * B, g, send=0.7)
    stack("choir", choir, 127, 5.4, "D5", 62, 4, 1.0, 0.6, send=0.8)
    stack("choir", shout, 127, 0.9, "D5", 62, 4, 1.0, 0.6, send=0.6)
    stack("brass", brass, 127, 1.1, "D5", 55, 4, 1.0, 0.55, send=0.5)
    stack("strings", strings, 127, 5.2, "D5", 62, 4, 0.9, 0.5, attack=0.03, send=0.6)
    tone("low", growl, 127, 3.6, "D2", 0.8, 0.45, send=0.2)
    # "Forge a Beast" in gold: the four notes, for the first time alone and in the light
    strike(128.17, 0.55, "half", 42)
    for f, g in ((587, 0.6), (1174, 0.6), (1760, 0.4)):  # the hammer of the forge, once
        T.put("iron", anvil(T.r, 1.0, f), 128.17 * B, g, pan=0.1, send=0.6)
    for n, at, d in (("D5", 128.17, 0.9), ("A5", 129.0, 0.95), ("Bb5", 130.0, 0.95), ("A5", 131.0, 1.9)):
        tone("bells", ring, at, 3, n, 1.0, 0.62, send=0.8)
        tone("bells", celesta, at, 2, number(n) + 12, 0.8, 0.3, send=0.8, pan=0.2)
        tone("brass", horn, at, d, number(n) - 12, 0.8, 0.85, send=0.6)
        tone("strings", strings, at, d, n, 0.75, 0.5, attack=0.04, send=0.6)
        tone("choir", choir, at, d, n, 0.7, 0.34, send=0.8)
    tone("choir", choir, 128.17, 3.9, "F4", 0.8, 0.42, send=0.8)
    tone("strings", strings, 128.17, 3.9, "F4", 0.8, 0.42, attack=0.1, send=0.6)
    # the moon looks back
    strike(132, 0.85, "full", 30)
    T.put("hits", falling(T.r, 0.5, 420, 34), 132 * B, 0.7, send=0.2)
    tone("strings", bow, 132, 0.5, "Eb3", 1.0, 0.9, send=0.5)
    tone("strings", bow, 132, 0.5, "D3", 1.0, 0.9, send=0.5)
    tone("strings", shiver, 132, 1.3, "Eb6", 0.7, 0.2, send=0.6)
    T.put("ghosts", whispers(T.r, 0.55, 18, 9), 132.05 * B, 0.5, send=0.7)


# ═════════════ 13. the name once more, and where to play it ═════════════


def outro():
    """Out of the eye into the name: the tune at last closes on its first note."""
    strike(140, 1.0, "huge", 28)
    tone("horns", braam, 140, 1.7, "D1", 1.0, 0.95, send=0.45)
    stack("choir", shout, 140, 0.8, "Dm", 64, 4, 1.0, 0.5, send=0.5)
    for at, till, c, t in ((140, 142, "Dm", "D5:1 A5:1"), (142, 143, "Bb", "Bb5:1"), (143, 144, "C", "C6:.5 E6:.5")):
        full(at, till, c, t, 1.0, "X.x.xx", choir_=0.7, brassy=0.6, high_=0.34)
    strike(142, 0.85, "full", 34)
    strike(143, 0.7, "half", 38)
    beat_row("drums", row, 143, "xxxxXXXX", 0.45, 0.125, (0.6, 1.0))
    T.put("rise", riser(T.r, 1.9 * B / FPS, 200, 9000, True, -2.0), 142.05 * B, 0.7, send=0.15)
    # home: D major, everything rings
    strike(144, 1.0, "huge", 27)
    tone("horns", braam, 144, 2.2, "D1", 1.0, 0.8, send=0.5)
    for row_, voice, c, n, g in (("choir", choir, 66, 5, 0.65), ("strings", strings, 74, 5, 0.5), ("brass", brass, 57, 4, 0.5), ("strings", strings, 54, 3, 0.5)):
        stack(row_, voice, 144, 2.6, "D", c, n, 1.0, g, send=0.6)
    for i, n in enumerate("D5 F#5 A5 D6 F#6 A6 D7".split()):
        tone("bells", ring, 144 + i * 0.07, 4, n, 0.95, 0.4, pan=-0.6 + 0.2 * i, send=0.8)
    for f, g in ((587, 0.6), (1174, 0.6), (1760, 0.4)):
        T.put("iron", anvil(T.r, 1.0, f), 144 * B, g, pan=0.1, send=0.6)
    T.hit("hits", heart, 146.0 * B, 1.0, 1.0)


PARTS = [hook, wheel, spells, forge, beast, ultimates, giant, lands, dash, bosses, train, rebirth, clans, payoff, words_, eyes, fight, title, outro]
WARP = {"hook": [(0, 0), (7, 5), (11, 9), (12, 10)]}
CUTS = {  # which beats of the score are used, and on which beat of the film they lie; parts that are missing here were written on the film's own beats
    "spells": [(18, 19.5, 14), (19.5, 21, 15.5), (22.5, 24, 17), (25.5, 26.35, 18.5)],
    "forge": [(26.35, 29.5, 19.35), (30.5, 35, 22.5), (36, 40.9, 27)],
    "ultimates": [(48.5, 49.5, 38.5), (56, 57.49, 39.5), (57.5, 59, 41), (59, 59.33, 42.5), (52.69, 54.99, 42.69), (55, 56, 45), (60.5, 62, 47), (62, 62.68, 48.5)],
    "lands": [(67.1, 68, 49.1), (68, 69.5, 50), (71, 72.5, 51.5), (74, 75, 53)],
    "bosses": [(76.1, 77.5, 55.1), (77.5, 79, 56.5), (79, 80.5, 58), (80.5, 80.92, 59.5)],
    "train": [(87.9, 90.74, 59.9)],
    "rebirth": [(90.75, 95, 62.75)],
    "clans": [(95, 99, 67)],
    "payoff": [(93.5, 97.6, 71)],
    "fight": [(115, 126.9, 90)],
    "title": [(127, 134, 102)],
    "outro": [(140, 148, 109)],
}


def compose(only=None, pictures=1404):
    """Plays the parts onto a new tape."""
    global T
    T = Tape(pictures, 150)
    for i, part in enumerate(PARTS):
        if only is None or part.__name__ in only:
            T.r = np.random.default_rng(1500 + i)
            T.edits, T.warp = CUTS.get(part.__name__), WARP.get(part.__name__)
            part()
            T.settle()
    return T
