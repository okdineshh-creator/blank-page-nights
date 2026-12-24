"""The grander music: a new theme for the lobby and a new one for the first area. Same four notes, bigger hall.
Strings, horns, voices and great drums instead of the music box. Goes into its own file, bpn-music-5."""
from music import *

# ═════════════ more instruments ═════════════


def fiddle(r, f, sec, v):
    """One player alone, with bow, body and a singing vibrato."""
    rel = 0.2
    s = sec + rel
    t = clock(s)
    p = f * vibrato(s, 5.5, 0.0062, 0.2) * (1 - 0.016 * np.exp(-t / 0.04)) * (1 + 0.0012 * drift(r, s, 6))
    x = saw(p, start=r.uniform(0, 1))
    y = low(x, 850) * 0.4 + band(x, 290, 2.4) * 0.7 + band(x, 470, 2.8) * 0.8 + band(x, 1080, 2.0) * 0.5 + band(x, 2600, 1.4) * 0.38
    rosin = band(white(r, s), 3100, 0.7) * (0.04 + 0.22 * np.exp(-t / 0.03))
    return (low(y, 3300 + 2600 * v) * 0.62 + rosin * 0.16) * shape(sec, 0.085, rel, 0.92) * (1 + 0.09 * np.sin(TAU * 5.5 * t) * np.clip((t - 0.2) / 0.3, 0, 1))


def brass(r, f, sec, v):
    """Trumpets and trombones together: the harder they blow, the brighter."""
    rel = 0.16
    s = sec + rel
    a = shape(sec, 0.035, rel, 0.78)
    x = ensemble(r, f, s, 5, 5, 5.0, 0.0025)
    cut = np.clip(f * 1.8 + (700 + 4300 * v) * a**1.7, 120, 11000)
    return both(x, lambda c: warm(low(c, cut, 0.75), 1250, 0.3)) * a[:, None] * 0.42


def shout(r, f, sec, v):
    """A crowd of voices: ha!"""
    d = min(0.42, sec + 0.12)
    x = ensemble(r, f, d, 7, 13, 5.0, 0.004)
    a = curve([(0, 0), (0.018, 1), (d * 0.45, 0.62), (d, 0, 1.4)], d)

    def mouth(c):
        y = low(c, 480, 0.7) * 0.4
        for p, g, q in zip((760, 1220, 2600), (1.0, 0.6, 0.28), (3.5, 5, 6)):
            y = y + band(c, p, q) * g * 1.6
        return y + band(white(r, d), 2400, 0.6) * 0.16 * fall(d, 0.05)

    return both(x, mouth) * a[:, None] * 0.5


def great(r, v):
    """The biggest drum in the hall."""
    s = 1.8
    skin = modes(s, np.array([1, 1.59, 2.14, 2.65]) * 52, [1.3, 0.6, 0.4, 0.25], [1, 0.45, 0.3, 0.2], r)
    return bite(fit(thump(1.1, 150, 50, 0.04, 0.2, 2.6), s) * 0.9 + skin * 0.55 + slap(r, s, 900, 0.01) * 0.9 * v, 1.3) * 0.95


def run_(l, voice, start, notes, step, v, gain, **k):
    """A quick line of notes."""
    for i, n in enumerate(notes.split()):
        l.play(voice, start + i * step, step * 1.1, number(n), min(1, v * (0.75 + 0.35 * i / 8)), gain, **k)


# ═════════════ the lobby: the city of the open book ═════════════


@song("city2", bpm=76)
def city2():
    bars = bars_of("Dm Am Bb F Gm Dm Asus A  Bb C Am Dm Bb C F A  Gm Dm Bb F Gm Bb Asus A")
    first = melody(
        """D4:1.5 A4:.5 Bb4:1 A4:1 | C5:1.5 B4:.5 A4:2 | D5:1.5 C5:.5 Bb4:1 F4:1 | A4:3 R:1
        | Bb4:1.5 A4:.5 G4:1 D5:1 | F5:1.5 E5:.5 D5:2 | E5:1 D5:1 A4:2 | C#5:3 R:1""",
        4,
    )
    second = melody(
        """D5:1 F5:1 Bb5:1.5 A5:.5 | G5:2 E5:1 G5:1 | E5:1 A5:1 C6:1.5 B5:.5 | A5:3 F5:1
        | D5:1 F5:1 Bb5:1 D6:1 | C6:1.5 Bb5:.5 G5:1 E5:1 | F5:1 A5:1 C6:2 | C#6:1 B5:.5 A5:.5 E5:2""",
        4,
    )
    third = melody(
        """D5:1.5 G5:.5 Bb5:1 A5:1 | F5:2 D5:2 | Bb4:1 D5:1 F5:1.5 G5:.5 | A5:3 R:1
        | G5:1 Bb5:1 D6:1.5 C6:.5 | Bb5:1 F5:1 D5:2 | E5:1 A5:1 D6:2 | C#6:2 A5:1 E5:1""",
        4,
    )
    move = lambda notes, by: [(a + by, n, k) for a, n, k in notes]
    second, third = move(second, 32), move(third, 64)
    l = Layer(76, 24, 4, 900)
    l.trim = {"harp": 1.25, "fiddle": 1.15}

    # one violin alone in the great hall
    sing(l, fiddle, first, 0.6, 0.5, send=0.6, pan=-0.12)
    arp(l, harp, bars[:8], [0, 2, 3, 4, 5, 4, 3, 2], 55, 6, 0.5, 0.45, 0.34, pan=0.3, send=0.45)
    hold(l, choir, bars[4:8], 62, 3, 0.35, 0.22, start=4, send=0.7, vowel="u")
    # the whole city stands up
    sing(l, strings, second, 0.8, 0.95, send=0.45, attack=0.09, pan=-0.1)
    sing(l, strings, second, 0.6, 0.45, up=12, send=0.5, attack=0.12, pan=0.2)
    sing(l, horn, second, 0.85, 0.95, up=-12, send=0.45, pan=0.15)
    hold(l, choir, bars[8:16], 65, 4, 0.75, 0.55, start=8, send=0.65)
    arp(l, harp, bars[8:16], [0, 1, 2, 3, 4, 5, 6, 7, 6, 5, 4, 3, 2, 3, 4, 5], 60, 6, 0.25, 0.55, 0.42, start=8, pan=0.35, send=0.45)
    drums(l, great, ["X.......x.......", "X.......x.....xx"], 8, start=8, gain=0.62, send=0.3)
    for b in range(8, 16):
        l.play(timpani, b * 4, 2, 36 + (bars[b][0] - 36) % 12, 0.6, 0.3, send=0.3)
    # quiet again: a flute over the roofs, the horns far away
    sing(l, flute, third, 0.6, 0.55, send=0.6, pan=0.1)
    sing(l, fiddle, [n for n in third if n[1] >= 1.5], 0.45, 0.3, up=-12, send=0.6, pan=-0.3)
    sing(l, horn, move(melody("G3:4 | A3:4 | Bb3:2 D4:2 | C4:4 | D4:4 | F4:2 D4:2 | E4:4 | E4:4", 4), 64), 0.4, 0.3, send=0.7, pan=-0.35)
    arp(l, harp, bars[16:], [0, None, 2, 3, None, 4, 3, None], 57, 6, 0.5, 0.42, 0.4, start=16, pan=0.3, send=0.5)
    # the floor under all of it
    hold(l, strings, bars[:8], 53, 3, 0.4, 0.22, send=0.45, attack=0.5)
    hold(l, strings, bars[8:16], 53, 4, 0.6, 0.5, start=8, send=0.45, attack=0.3)
    hold(l, strings, bars[16:], 53, 3, 0.42, 0.28, start=16, send=0.45, attack=0.5)
    hold(l, pad, bars, 50, 3, 0.4, 0.32, send=0.4)
    roots(l, deep, bars, [(0, 3, 0, 1), (3, 1, 7, 0.45)], 36, 0.5, 0.5, send=0.12)
    for b in (0, 8, 16):
        l.play(ring, b * 4, 4, 38 if b == 8 else 50, 0.5, 0.3, pan=0.3, send=0.7)
    for b in (8, 16):
        l.hit(swellcym, b * 4 - 2 / l.beat, 0.5, 0.26, -0.2, 0.4)
    l.hit(crash, 32, 0.6, 0.3, 0.25, 0.45)
    l.hit(great, 64, 0.5, 0.4, 0, 0.4)
    return l, None, None, 3.4, 0.6


# ═════════════ the first area: at the broken gate ═════════════


@song("chimewick2", bpm=144)
def chimewick2():
    bars = bars_of("Dm Dm Bb C Dm Dm Gm A  Dm Dm Bb C F C Gm A  Bb C Am Dm Gm C F A  Dm Bb Gm A Dm Bb Gm A")
    n = len(bars)
    hero = melody(
        """D5:1 A5:1.5 Bb5:.5 A5:1 | F5:1 E5:.5 F5:.5 D5:2 | D5:1 F5:1.5 G5:.5 F5:1 | G5:1.5 F5:.5 E5:1 C5:1
        | D5:1 A5:1.5 Bb5:.5 A5:1 | D6:1.5 C6:.5 A5:2 | Bb5:1 A5:.5 Bb5:.5 D6:1 G5:1 | A5:2.5 E5:.5 C#5:.5 E5:.5
        | D5:1 A5:1.5 Bb5:.5 A5:1 | F5:.5 G5:.5 A5:1 D6:2 | F6:1 D6:1 Bb5:1.5 D6:.5 | C6:1.5 D6:.5 E6:2
        | F6:1.5 E6:.5 C6:1 A5:1 | G5:1 C6:1 E6:1 C6:1 | D6:1.5 Bb5:.5 G5:1 Bb5:1 | A5:1 C#6:1 E6:2
        | D6:3 C6:.5 Bb5:.5 | C6:2 G5:2 | C6:3 B5:.5 A5:.5 | A5:2 F5:1 D5:1
        | Bb5:3 A5:.5 G5:.5 | G5:1 A5:1 Bb5:1 C6:1 | A5:1 C6:1 F6:2 | E6:3 C#6:1
        | D5:.5 D5:.5 F5:.5 D5:.5 A5:1 F5:1 | D5:.5 D5:.5 F5:.5 D5:.5 Bb5:1 F5:1 | D5:.5 D5:.5 G5:.5 D5:.5 Bb5:1 G5:1 | E5:.5 E5:.5 A5:.5 E5:.5 C#6:1 A5:1
        | D6:.5 D6:.5 A5:.5 D6:.5 F6:1 D6:1 | D6:.5 D6:.5 Bb5:.5 D6:.5 F6:1 D6:1 | D6:.5 C6:.5 Bb5:.5 A5:.5 G5:.5 A5:.5 Bb5:.5 D6:.5 | C#6:1 E6:1 A5:2""",
        4,
    )
    still = melody(
        """D5:1 A5:3 | F5:2 D5:2 | D5:1 F5:3 | G5:2 E5:2 | D5:1 A5:3 | D6:2 A5:2 | Bb5:2 G5:2 | A5:4
        | D5:1 A5:3 | A5:2 D6:2 | D6:2 Bb5:2 | C6:2 G5:2 | F5:2 A5:2 | G5:2 C6:2 | Bb5:2 G5:2 | A5:4
        | D6:4 | C6:2 G5:2 | C6:3 A5:1 | A5:2 F5:2 | Bb5:3 G5:1 | G5:2 C6:2 | A5:2 C6:2 | C#6:4
        | D5:1 A5:1 R:2 | R:4 | D5:1 Bb5:1 R:2 | R:4 | D5:1 A5:1 R:2 | R:4 | D5:1 Bb5:1 R:2 | A5:4""",
        4,
    )
    calm, fight, boss = layers(144, n, 4, 920)
    calm.trim = {"zither": 1.2}
    fight.trim |= {"great": 0.7, "strings": 1.2, "horn": 1.2, "snare": 1.3}
    boss.trim |= {"great": 0.42, "growl": 0.8, "brass": 1.1, "shout": 1.3, "choir": 1.8}

    # ── calm: mist before the gate ──
    sing(calm, flute, [k for k in still if k[0] < 64], 0.55, 0.46, send=0.6, pan=0.08)
    sing(calm, fiddle, [k for k in still if k[0] >= 64], 0.6, 0.55, send=0.6, pan=-0.1)
    arp(calm, zither, bars, [0, None, 2, None, 3, None, 2, 1], 57, 5, 0.5, 0.5, 0.5, pan=-0.35, send=0.4)
    arp(calm, harp, bars, [None, None, None, 4, None, None, 5, None], 62, 6, 0.5, 0.4, 0.34, pan=0.4, send=0.5)
    hold(calm, strings, bars, 53, 3, 0.4, 0.34, send=0.5, attack=0.5)
    hold(calm, choir, bars[16:24], 62, 3, 0.4, 0.26, start=16, send=0.7, vowel="u")
    hold(calm, pad, bars, 50, 3, 0.4, 0.32, send=0.4)
    roots(calm, deep, bars, [(0, 3, 0, 1)], 36, 0.5, 0.5, send=0.12)
    drums(calm, great, ["X...............", "................", "x.....x.........", "................"], n, gain=0.42, send=0.35)
    for b in range(0, n, 8):
        calm.play(ring, b * 4, 6, 50, 0.45, 0.28, pan=0.35, send=0.7)

    # ── fight: run ──
    drums(fight, dum, ["X..X..X...X..x..", "X..X..X...X.x.x."], n, gain=0.8)
    drums(fight, snare, ["....X.......X...", "....X.......X..o"], n, gain=0.5, pan=0.08, send=0.2)
    drums(fight, clap, "....x.......x...", n, gain=0.22, pan=-0.1, send=0.3)
    drums(fight, shaker, "x.oxx.oxx.oxx.ox", n, gain=0.36, pan=-0.4)
    drums(fight, great, ["X.........x.....", "X...............", "X.........x.....", "X.....x...x.x.x."], n, gain=0.5, send=0.2)
    arp(fight, bow, bars, [0, 0, 2, 0, 1, 0, 2, 0, 0, 0, 2, 0, 3, 0, 2, 1], 50, 4, 0.25, 0.62, 0.36, pan=0.2, send=0.18)
    arp(fight, bow, bars[8:24], [0, None, 2, 0, 1, None, 2, 1, 0, None, 2, 0, 3, None, 2, 1], 62, 4, 0.25, 0.5, 0.2, start=8, pan=-0.35, send=0.22)
    sing(fight, strings, hero, 0.8, 0.5, send=0.35, attack=0.045, pan=-0.12)
    sing(fight, strings, [k for k in hero if 32 <= k[0] < 96], 0.6, 0.22, up=12, send=0.4, attack=0.06, pan=0.25)
    sing(fight, horn, hero, 0.85, 0.52, up=-12, send=0.35, pan=0.12)
    roots(fight, deep, bars, [(0, 0.5, 0, 1), (0.75, 0.5, 0, 0.75), (1.5, 0.5, 0, 0.9), (2.5, 0.5, 0, 0.9), (3, 0.5, 12, 0.7), (3.5, 0.5, 7, 0.8)], 36, 0.85, 0.78, send=0.05)
    for b in range(0, n, 8):
        fight.hit(crash, b * 4, 0.8, 0.34, 0.3, 0.3)
        fight.hit(swellcym, b * 4 + 32 - 2 / fight.beat, 0.7, 0.3, -0.2, 0.3)
        for i in range(8):  # the drums run up to the next part
            fight.hit(snare, b * 4 + 30 + i * 0.25, 0.35 + 0.08 * i, 0.4, 0.1, 0.2)
    run_(fight, strings, 30, "A4 B4 C#5 D5 E5 F5 G5 A5", 0.25, 0.8, 0.3, send=0.35, attack=0.02, pan=0.2)
    run_(fight, strings, 94, "A4 B4 C#5 D5 E5 F5 G5 A5", 0.25, 0.8, 0.3, send=0.35, attack=0.02, pan=0.2)

    # ── boss: the gate looks back ──
    hold(boss, choir, bars, 65, 4, 0.8, 0.42, send=0.5, vowel="o")
    hold(boss, choir, bars[16:], 72, 3, 0.75, 0.3, start=16, send=0.55)
    for b in range(n):
        tones = near(bars[b][1], 64, 3)
        for at, strong in ((0, 1), (1.5, 0.75), (3, 0.85)) if b % 2 == 0 else ((0, 0.9), (2.5, 0.8)):
            for i, k in enumerate(tones):
                boss.play(shout, b * 4 + at, 0.4, k, strong, 0.26, pan=(i - 1) * 0.35, send=0.4)
    arp(boss, growl, bars, [0, None, 0, 0, None, 0, 0, None], 38, 1, 0.5, 0.85, 0.55, send=0.08)
    sing(boss, brass, [(b * 4, 3.6, 36 + (r_ - 36) % 12) for b, (r_, _) in enumerate(bars)], 0.8, 0.42, send=0.3)
    calls = "R:4 | R:4 | R:4 | G4:.5 G4:.5 C5:1 E5:2 | R:4 | R:4 | R:4 | A4:.5 A4:.5 C#5:1 E5:2"
    high_ = "F5:2 D5:2 | E5:2 G5:2 | E5:2 C5:2 | F5:2 A5:2 | D5:2 G5:2 | E5:2 C5:2 | F5:1 A5:1 C6:2 | A5:1 E5:1 C#6:2"
    last = "A4:4 | Bb4:4 | D5:4 | C#5:4 | D5:4 | F5:4 | G5:4 | E5:1 A5:1 C#6:2"
    sing(boss, brass, melody(" | ".join([calls, calls, high_, last]), 4), 0.85, 0.42, send=0.4, pan=-0.15)
    drums(boss, great, ["X..x..X...X..x..", "X..x..X...X.x.xx"], n, gain=0.7, send=0.15)
    drums(boss, taiko, ["x.xxX.xxx.xxX.xx", "x.xxX.xxx.xxXxXX"], n, gain=0.42, pan=0.15)
    for b in range(0, n, 4):
        boss.play(ring, b * 4, 4, 38, 0.9, 0.42, send=0.5)
        boss.play(timpani, b * 4, 1, 36 + (bars[b][0] - 36) % 12, 0.9, 0.5, send=0.25)
        boss.hit(crash, b * 4, 0.7, 0.3, -0.3, 0.3)
        boss.hit(swellcym, b * 4 + 16 - 2 / boss.beat, 0.7, 0.28, 0.2, 0.3)
    return calm, fight, boss, 2.6, 0.55


NAMES = {"city2": "city", "chimewick2": "chimewick"}  # whose place they take. The old ones stay as spares


def pack5():
    from pack import save

    parts, at, tracks = [np.zeros((count(0.3), 2))], 0.3, {}
    for name, place in NAMES.items():
        regions = {}
        for mood in ("calm", "fight", "boss"):
            path = f"out/music/{name}.{mood}.npy"
            if os.path.exists(path):
                x = np.load(path)
                m = count(MARGIN)
                edge = np.linspace(0, 1, count(0.05))[:, None]
                piece = np.concatenate([x[-m:], x, x[:m]])
                piece[: len(edge)] *= edge
                piece[-len(edge) :] *= edge[::-1]
                parts += [piece, np.zeros((count(0.2), 2))]
                regions[mood] = (round(at + MARGIN, 4), round(at + MARGIN + len(x) / SR, 4))
                at += (len(piece) + count(0.2)) / SR
        tracks[place] = {"file": "bpn-music-5", "volume": 0.5, "place": True, "layers": regions}
    x = np.concatenate(parts)
    print(f"bpn-music-5: {len(x) / SR:.0f} s, {save(x, 'bpn-music-5'):.1f} MB")
    assert len(x) / SR < 415, "Roblox takes at most seven minutes"
    json.dump(tracks, open("music5.json", "w"), indent=1)


if __name__ == "__main__":
    start = time.time()
    with ProcessPoolExecutor(4) as pool:
        for name, found in pool.map(make, sys.argv[1:] or list(NAMES)):
            print(name, {k: round(v, 2) for k, v in found.items()})
    pack5()
    print(f"made in {time.time() - start:.0f} s")
