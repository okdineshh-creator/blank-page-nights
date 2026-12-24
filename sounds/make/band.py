"""The instruments of the soundtrack, all made from scratch, and a small sequencer that wraps every tail round the loop."""
import re

from parts import *

# ═════════════ reading music ═════════════

CHORDS = {"": (0, 4, 7), "m": (0, 3, 7), "7": (0, 4, 7, 10), "m7": (0, 3, 7, 10), "maj7": (0, 4, 7, 11), "sus": (0, 5, 7), "dim": (0, 3, 6), "add9": (0, 4, 7, 14), "5": (0, 7)}
STEPS = {"C": 0, "D": 2, "E": 4, "F": 5, "G": 7, "A": 9, "B": 11}


def number(name):
    """'A4' = 69."""
    step, i = STEPS[name[0]], 1
    while i < len(name) and name[i] in "#b":
        step += 1 if name[i] == "#" else -1
        i += 1
    return step + 12 * (int(name[i:]) + 1)


def hertz(n):
    return 440 * 2 ** ((n - 69) / 12)


def chord(name):
    """'F#m7' -> root as a number 0 to 11, and all its notes 0 to 11."""
    m = re.match(r"^([A-G][#b]?)(.*)$", name)
    root = number(m.group(1) + "0") % 12
    return root, [(root + k) % 12 for k in CHORDS[m.group(2)]]


def melody(text, beats):
    """'D5:1 A5:.5 R:.5 | ...' -> (start, length, note). Every bar must be full."""
    out, at = [], 0.0
    for i, bar_ in enumerate(b for b in text.replace("\n", " ").split("|") if b.strip()):
        total = 0.0
        for token in bar_.split():
            name, length = token.split(":")
            if name != "R":
                out.append((at + total, float(length), number(name)))
            total += float(length)
        assert abs(total - beats) < 1e-6, f"bar {i + 1} has {total} beats: {bar_}"
        at += beats
    return out


def near(tones, centre, n):
    """The n chord notes closest to a height, low to high."""
    all_ = [k for k in range(24, 108) if k % 12 in tones]
    return sorted(sorted(all_, key=lambda k: (abs(k - centre), k))[:n])


# ═════════════ instruments: f(r, hertz, seconds, strength) ═════════════


def shape(sec, attack, release, hold=1.0, sink=0.0):
    a = curve([(0, 0), (attack, 1, 1.5), (max(attack + 0.01, sec), hold)], sec + release)
    n = count(sec)
    tail = len(a) - n
    a[n:] = a[n - 1] * np.linspace(1, 0, tail) ** 1.7
    return a


def warm(x, f, gain=0.6, q=1.2):
    return x + band(x, f, q) * gain


def box(r, f, sec, v):
    """Music box."""
    s = 2.4
    x = modes(s, np.array([1, 2.0, 3.01, 5.42, 8.9]) * f, np.array([2.2, 1.2, 0.8, 0.35, 0.18]) * (660 / f) ** 0.4, [1, 0.12, 0.22 * v, 0.13 * v, 0.05], r)
    return x * 0.5 + fit(slap(r, 0.03, 3200, 0.002), s) * 0.08 * v


def celesta(r, f, sec, v):
    s = 2.8
    x = modes(s, np.array([1, 1.003, 2.0, 4.01, 6.2]) * f, np.array([2.6, 2.4, 1.1, 0.6, 0.25]), [0.8, 0.4, 0.3, 0.14 * v, 0.06 * v], r)
    return x * 0.5 + fit(low(slap(r, 0.03, 1800, 0.003), 3000), s) * 0.1


def harp(r, f, sec, v):
    s = 2.2
    x = pluck(r, f, s, 2.6 * (330 / f) ** 0.35, 0.35 + 0.3 * v, 0.32)
    return warm(low(x, 900 + 4200 * v), 240, 0.5) * edges(np.ones(count(s)), 0.001, 0.4)


def lute(r, f, sec, v):
    s = min(1.8, sec + 0.9)
    x = pluck(r, f, s, 1.5 * (330 / f) ** 0.3, 0.6 + 0.3 * v, 0.14)
    return warm(warm(low(x, 5200), 210, 0.6), 430, 0.35) * edges(np.ones(count(s)), 0.001, 0.3)


def zither(r, f, sec, v):
    """Bright silk string with a tiny bend into the note."""
    s = 1.9
    x = pluck(r, f, s, 1.7 * (440 / f) ** 0.3, 0.72 + 0.22 * v, 0.07)
    y = np.interp(np.arange(len(x)) + 14 * np.exp(-np.arange(len(x)) / 1500), np.arange(len(x)), x)
    return warm(y, 620, 0.5) * edges(np.ones(count(s)), 0.001, 0.4)


def marimba(r, f, sec, v):
    s = 1.0
    x = modes(s, np.array([1, 3.93, 9.2]) * f, np.array([0.85, 0.26, 0.09]) * (330 / f) ** 0.5, [1, 0.25 * v, 0.08 * v], r)
    return x * 0.8 + fit(slap(r, 0.03, 900, 0.004), s) * 0.35 * v


def glasses(r, f, sec, v):
    """Struck glass bars."""
    s = 1.6
    x = modes(s, np.array([1, 2.32, 4.25, 6.63]) * f, np.array([1.4, 0.7, 0.35, 0.2]) * (520 / f) ** 0.4, [1, 0.35 * v, 0.2 * v, 0.1 * v], r)
    return x * 0.7 + fit(slap(r, 0.03, 2600, 0.002), s) * 0.25 * v


def ring(r, f, sec, v):
    return bell(r, f, 3.2, 3.4, 0.2 * v) * 0.6


def vibrato(sec, rate, depth, late=0.25):
    t = clock(sec)
    return 1 + depth * np.sin(TAU * rate * t) * np.clip((t - late) / 0.3, 0, 1)


def flute(r, f, sec, v):
    rel = 0.16
    s = sec + rel
    p = f * vibrato(s, 5.1, 0.0055) * (1 - 0.018 * np.exp(-clock(s) / 0.03)) * (1 + 0.0015 * drift(r, s, 6))
    ph = phase(p)
    x = np.sin(ph) + 0.32 * np.sin(2 * ph) * (0.7 + 0.3 * v) + 0.12 * np.sin(3 * ph) + 0.04 * np.sin(4 * ph)
    air = band(white(r, s), p * 1.02, 6) * 0.9 + high(white(r, s), 3600) * 0.05
    return (x * 0.55 + air * (0.3 + 0.5 * np.exp(-clock(s) / 0.05))) * shape(sec, 0.055, rel, 0.85) * (1 + 0.08 * np.sin(TAU * 5.1 * clock(s)))


def pipe(r, f, sec, v):
    """Tin whistle: brighter, quicker, with a little flick into the note."""
    rel = 0.07
    s = sec + rel
    p = f * vibrato(s, 5.8, 0.006, 0.3) * (1 + 0.09 * np.exp(-clock(s) / 0.012))
    ph = phase(p)
    x = np.sin(ph) + 0.42 * np.sin(2 * ph) + 0.2 * np.sin(3 * ph) + 0.07 * np.sin(4 * ph)
    return (x * 0.5 + band(white(r, s), p * 1.01, 8) * 0.55) * shape(sec, 0.025, rel, 0.9)


def ensemble(r, f, s, voices, spread, rate=5.4, depth=0.004):
    """Many players of one note, each slightly off. Returns left and right."""
    out = np.zeros((count(s), 2))
    for k in range(voices):
        off = 2 ** (r.normal(0, spread) / 1200)
        p = f * off * (1 + depth * np.sin(TAU * (rate + r.uniform(-0.6, 0.6)) * clock(s) + r.uniform(0, 6.28)) * np.clip(clock(s) / 0.5, 0, 1))
        x = saw(p, start=r.uniform(0, 1))
        w = k / max(1, voices - 1)
        out[:, 0] += x * math.cos(w * math.pi / 2)
        out[:, 1] += x * math.sin(w * math.pi / 2)
    return out / math.sqrt(voices)


def both(x, fn):
    return np.stack([fn(x[:, 0]), fn(x[:, 1])], 1)


def strings(r, f, sec, v, attack=0.16):
    rel = 0.35
    x = ensemble(r, f, sec + rel, 6, 7)
    tone = lambda c: warm(warm(low(c, min(9000, 1100 + 2600 * v + f * 1.2), 0.6), 480, 0.35), 1500, 0.25)
    return both(x, tone) * shape(sec, attack, rel, 0.92)[:, None] * 0.34


def bow(r, f, sec, v):
    """One short stroke of the string section."""
    d = 0.2 + 0.1 * (220 / f) ** 0.5
    x = ensemble(r, f, d, 5, 6, depth=0)
    cut = curve([(0, 700), (0.02, 2600 + 3400 * v, 1), (d, 700, 1)], d, log=True)
    a = curve([(0, 0), (0.012, 1), (d * 0.5, 0.5), (d, 0, 1)], d)
    scratch = band(white(r, d), 2600, 0.8) * fall(d, 0.012) * 0.5
    return (both(x, lambda c: low(c, cut, 0.8)) * 0.45 + scratch[:, None] * 0.3 * v) * a[:, None]


def choir(r, f, sec, v, vowel="a"):
    rel = 0.6
    s = sec + rel
    x = ensemble(r, f, s, 6, 9, 5.0, 0.006)
    peaks = VOWELS[vowel]

    def mouth(c):
        y = low(c, 520, 0.7) * 0.45
        for p, g, q in zip(peaks, (1.0, 0.55, 0.22), (4, 6, 8)):
            y = y + band(c, p, q) * g * 1.5
        return y + band(white(r, s), 3000, 0.7) * 0.02

    return both(x, mouth) * shape(sec, 0.28, rel, 0.95)[:, None] * 0.4


def horn(r, f, sec, v):
    rel = 0.25
    s = sec + rel
    a = shape(sec, 0.07, rel, 0.75)
    x = np.zeros((count(s), 2))
    for k in range(3):
        p = f * (1 + (k - 1) * 0.0028) * vibrato(s, 4.9, 0.003, 0.4) * (1 - 0.012 * np.exp(-clock(s) / 0.04))
        y = low(saw(p, start=r.uniform(0, 1)), np.clip(f * 1.5 + (500 + 2600 * v) * a**1.5, 100, 9000), 0.8)
        x[:, 0] += y * (0.7 - 0.2 * k)
        x[:, 1] += y * (0.3 + 0.2 * k)
    return x * a[:, None] * 0.42


def reeds(r, f, sec, v):
    """Squeeze box: three reeds that do not quite agree."""
    rel = 0.06
    s = sec + rel
    x = np.zeros((count(s), 2))
    for k, off in enumerate((-0.0032, 0, 0.0035)):
        y = low(pulse(f * (1 + off) * np.ones(count(s)), width=0.34, start=r.uniform(0, 1)), 2600 + 1800 * v, 0.7)
        x[:, 0] += y * (0.6 - 0.2 * k)
        x[:, 1] += y * (0.2 + 0.2 * k)
    return warm(x[:, 0], 900, 0.4)[:, None] * np.array([1, 0]) * shape(sec, 0.03, rel, 0.9)[:, None] * 0.5 + warm(x[:, 1], 900, 0.4)[:, None] * np.array([0, 1]) * shape(sec, 0.03, rel, 0.9)[:, None] * 0.5


def pad(r, f, sec, v):
    rel = 1.2
    s = sec + rel
    x = ensemble(r, f, s, 4, 9, 0.7, 0.003)
    cut = 420 + 700 * v + 260 * np.sin(TAU * 0.13 * clock(s) + r.uniform(0, 6))
    return both(x, lambda c: low(low(c, cut, 0.8), 2400)) * shape(sec, 0.6, rel, 0.95)[:, None] * 0.42


def deep(r, f, sec, v):
    """Plucked bass."""
    s = min(1.6, sec + 0.3)
    x = pluck(r, f, s, 1.3, 0.3 + 0.2 * v, 0.25) * 0.7 + sine(f, s) * fall(s, 0.35) * 0.6
    return bite(low(x, 1400) * edges(np.ones(count(s)), 0.003, 0.15), 1.6)


def growl(r, f, sec, v):
    """Low strings and a hint of brass, for danger."""
    rel = 0.12
    s = sec + rel
    x = saw(f * vibrato(s, 5, 0.002), start=0.2) + saw(f * 1.006 * np.ones(count(s)), start=0.6) + 0.5 * saw(f * 0.5 * np.ones(count(s)))
    a = shape(sec, 0.02, rel, 0.7)
    return bite(low(x, 260 + (700 + 1500 * v) * a, 1.1) * a * 0.4, 1.8)


# ── drums: f(r, strength) ──


def taiko(r, v, size=1.0):
    s = 1.0
    f = 78 / size
    skin = modes(s, np.array([1, 1.59, 2.14, 2.65, 3.16]) * f, np.array([0.8, 0.4, 0.3, 0.2, 0.15]) * size**0.5, [1, 0.5, 0.35, 0.25, 0.15], r)
    return bite(fit(thump(0.8, 210 / size, f, 0.03, 0.12, 3), s) * 0.9 + skin * 0.6 + slap(r, s, 1300, 0.007) * 1.2 * v, 1.3) * 0.9


def dum(r, v):
    s = 0.5
    return fit(thump(0.4, 190, 92, 0.02, 0.06, 2.4), s) + low(slap(r, s, 700, 0.012), 1600) * 0.9 * v


def tek(r, v):
    s = 0.22
    return modes(s, np.array([1, 1.51, 2.3, 3.4]) * 410, [0.12, 0.09, 0.06, 0.04], [0.8, 0.7, 0.5, 0.3], r) * 0.6 + slap(r, s, 2300, 0.008, 0.7) * 1.3 * v


def shaker(r, v):
    s = 0.1
    return high(white(r, s), 5200) * curve([(0, 0), (0.022, 1), (s, 0, 2)], s) * 0.5 * v


def clap(r, v):
    s = 0.24
    x = sum(fit(np.concatenate([np.zeros(count(d)), band(white(r, 0.18), 1500, 1.1) * fall(0.18, 0.016)]), s) for d in (0.0005, 0.009, 0.02))
    return x * 1.2 * v


def block(r, v, f=880):
    return wood(r, f, 0.2, 0.09, 0.5) * v


def anvil(r, v, f=1250):
    return clank(r, f, 0.9, 0.55, 0.7) * 0.5 * v


def snare(r, v):
    s = 0.3
    return modes(s, [188, 332], [0.12, 0.08], [0.7, 0.5], r) + band(white(r, s), 3200, 0.5) * fall(s, 0.045) * 1.4 * v


def swellcym(r, v, sec=2.0):
    x = high(white(r, sec), 2600) * 0.5 + band(white(r, sec), 5200, 0.8)
    return x * curve([(0, 0), (sec * 0.97, 1, -2.4), (sec, 0)], sec) * 0.5 * v


def crash(r, v):
    s = 2.4
    f = r.uniform(2100, 9500, 40)
    x = modes(s, f, r.uniform(0.5, 2.2, 40), r.uniform(0.1, 0.5, 40), r) * 0.25 + high(white(r, s), 3800) * fall(s, 0.28) * 0.6
    return x * 0.6 * v


def timpani(r, f, sec, v):
    s = 1.3
    x = modes(s, np.array([1, 1.5, 1.99, 2.44, 2.9]) * f, [1.2, 0.9, 0.6, 0.4, 0.3], [1, 0.7, 0.4, 0.25, 0.15], r)
    return bite(x * 0.7 + fit(thump(0.4, f * 1.8, f, 0.02, 0.05), s) * 0.6 + slap(r, s, 700, 0.008) * v, 1.4)


# ═════════════ the sequencer ═════════════

BANDS = (30, 60, 250, 2000, 8000, 18000)


def balanced(x, wanted, most=8.0):
    """Turns the five bands up or down, softly, until they stand as wanted."""
    f = np.fft.rfftfreq(len(x), 1 / SR)
    spec = np.fft.rfft(x, axis=0)
    middle = [math.sqrt(a * b) for a, b in zip(BANDS, BANDS[1:])]
    turn = np.zeros(5)
    for _ in range(4):
        gain = 10 ** (np.interp(np.log(np.maximum(f, 1)), np.log(middle), turn) / 20)
        power = (np.abs(spec) ** 2).sum(1) * gain**2
        have = np.array([10 * math.log10(power[(f >= a) & (f < b)].sum() / power.sum() + 1e-9) for a, b in zip(BANDS, BANDS[1:])])
        turn = np.clip(turn + (np.array(wanted) - have) * 0.8, -most, most)
    gain = 10 ** (np.interp(np.log(np.maximum(f, 1)), np.log(middle), turn) / 20)
    return np.fft.irfft(spec * gain[:, None], len(x), axis=0)



class Layer:
    """A loop. Whatever rings past the end comes back at the start, so it repeats without a seam."""

    def __init__(self, bpm, bars, beats, seed):
        self.beat = 60 / bpm
        self.beats, self.bars = beats, bars
        self.n = count(bars * beats * self.beat)
        self.dry, self.wet = np.zeros((self.n, 2)), np.zeros((self.n, 2))
        self.r = np.random.default_rng(seed)
        self.kept = {}
        self.trim = {}  # loudness of whole instruments, by name

    def put(self, x, at, gain=1.0, pan=0.0, send=0.25, loose=0.004):
        """at in beats, pan -1 to 1."""
        i = int(round((at * self.beat + self.r.normal(0, loose)) * SR)) % self.n
        if x.ndim == 1:
            a = (pan + 1) * math.pi / 4
            x = x[:, None] * np.array([math.cos(a), math.sin(a)]) * 1.2
        elif pan:
            x = x * np.array([min(1, 1 - pan), min(1, 1 + pan)])
        while len(x):
            m = min(len(x), self.n - i)
            self.dry[i : i + m] += x[:m] * gain
            self.wet[i : i + m] += x[:m] * gain * send
            x, i = x[m:], 0

    def play(self, voice, at, length, n, v=0.7, gain=1.0, pan=0.0, send=0.25, loose=0.006, **more):
        """One note. The same note is made in up to three versions and then reused."""
        sec = round(length * self.beat, 3)
        v = float(np.clip(v + self.r.normal(0, 0.05), 0.15, 1))
        key = (voice.__name__, n, sec, round(v * 5), int(self.r.integers(0, 3)), tuple(more.items()))
        if key not in self.kept:
            self.kept[key] = voice(self.r, hertz(n), sec, round(v * 5) / 5, **more)
        self.put(self.kept[key], at, gain * (0.55 + 0.45 * v) * self.trim.get(voice.__name__, 1), pan, send, loose)

    def hit(self, drum, at, v=0.8, gain=1.0, pan=0.0, send=0.15, loose=0.003, **more):
        key = (drum.__name__, round(v * 4), int(self.r.integers(0, 4)), tuple(more.items()))
        if key not in self.kept:
            self.kept[key] = drum(self.r, max(0.25, round(v * 4) / 4), **more)
        self.put(self.kept[key], at, gain * v * float(self.r.uniform(0.9, 1.1)) * self.trim.get(drum.__name__, 1), pan, send, loose)

    def done(self, loud, life=2.0, bright=0.5, top=0.8, balance=None):
        """Adds the hall (round the loop, too), evens out the tone and brings the loop to its loudness.
        balance: how strong each part of BANDS should be, in dB of the whole."""
        out = self.dry.copy()
        for side in range(2):
            h = np.zeros(self.n)
            shape_ = room_shape(life, bright, 40 + side, 0.018)
            for k in range(0, len(shape_), self.n):
                part = shape_[k : k + self.n]
                h[: len(part)] += part
            out[:, side] += np.fft.irfft(np.fft.rfft(self.wet[:, side]) * np.fft.rfft(h), self.n)
        if balance:
            out = balanced(out, balance)
        out = np.concatenate([out[-SR:], out])  # a run-up, so filters are settled where the loop begins
        out = both(out, lambda c: high(c, 32))
        mono = out.mean(1)
        blocks = [loudness(mono[i : i + 3 * SR], 3.0 if len(mono) > 3 * SR else 0.4) for i in range(0, len(mono) - 3 * SR, SR)]
        out *= 10 ** ((loud - np.median(blocks)) / 20)
        peak = np.max(np.abs(out), 1)
        g = _limit(peak, top, 90, 0.0002) / np.maximum(peak, 1e-9)
        out = np.where(peak[:, None] > 1e-6, out * np.minimum(g, 1)[:, None], out)
        return out[SR:]


from dsp import _limit  # noqa: E402
