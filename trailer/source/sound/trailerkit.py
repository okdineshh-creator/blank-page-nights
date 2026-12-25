"""Instruments and the long tape for the trailer's own music: great horns, drum rows, hits, risers, whispers. Nothing recorded, no samples.
Times on the tape are pictures of the film (30 a second), 12 pictures are one beat at 150 beats a minute."""
from epic2 import *

FPS = 30
BEAT = 12


# ═════════════ sounds only a trailer needs ═════════════


def speak(x, most=6.0):
    """Gives a deep sound the overtones by which a small speaker, and the ear, still knows how deep it is."""
    for _ in range(7):
        m = x.mean(1)
        if loudness(m) - loudness(phone(m)) <= most:
            break
        d = low(m, 260)
        d = d / (np.max(np.abs(d)) + 1e-9)
        over = high(low(np.tanh(d * 5) + 0.35 * np.tanh(d * 14), 2600), 380)
        x = x + (over * np.max(np.abs(m)) * 0.14)[:, None]
    return x


def braam(r, f, sec, v):
    """The great horn: a wall of low brass that opens like a gate."""
    rel = 0.55
    s = sec + rel
    t = clock(s)
    a = curve([(0, 0), (0.028, 1, 1), (sec * 0.4, 0.82), (sec, 0.5), (s, 0, 1.4)], s)
    scoop = 1 - 0.055 * np.exp(-t / 0.045)
    x = np.zeros((count(s), 2))
    for k, g in ((0.5, 0.8), (1, 1.0), (1.4983, 0.42), (2, 0.75), (3, 0.3), (4, 0.24)):
        x += ensemble(r, f * k * scoop, s, 4, 8, 4.2, 0.002) * g
    cut = 130 + (420 + 4200 * v) * a**2.2 * (1 + 0.12 * np.sin(TAU * 5.3 * t))
    rasp = 1 + 0.3 * v * np.sin(TAU * 27 * t + 1.1 * np.sin(TAU * 3.1 * t)) * a

    def horn_(c):
        y = low(low(c, cut, 1.0), 5200)
        y = np.tanh(y * (1.1 + 1.9 * v) * rasp) * 0.75
        return y + band(y, 430, 1.1) * 0.55 + band(y, 1180, 1.6) * 0.4

    y = both(x, horn_) * a[:, None]
    under = np.sin(phase(f * 0.5 * scoop * (1 + 0.5 * np.exp(-t / 0.05)))) * a
    return y * 0.42 + under[:, None] * 0.34


def blast(r, v, sec=3.2, deep=33.0, top=150.0, metal=0.5, dirt=1.0):
    """One hit that ends a sentence: pressure, body, crack, iron and dust."""
    t = clock(sec)
    f = deep + (top - deep) * np.exp(-t / 0.055)
    sub = np.sin(phase(f)) * curve([(0, 0), (0.004, 1), (0.16, 0.92), (sec * 0.45, 0.32, 1.6), (sec, 0, 1.4)], sec)
    body = fit(thump(0.9, 420, 72, 0.028, 0.11, 3.6), sec) + fit(thump(0.6, 900, 145, 0.012, 0.05, 3.0), sec) * 0.55
    crack = band(white(r, sec), 2300, 0.5) * np.exp(-t / 0.013) * 1.5 + high(white(r, sec), 5200) * np.exp(-t / 0.03) * 0.4
    iron = modes(sec, np.array([1, 1.47, 2.09, 2.56, 3.39, 4.08, 5.21]) * r.uniform(150, 176), np.array([1.5, 1.2, 0.9, 0.8, 0.5, 0.4, 0.3]), [0.6, 0.8, 1, 0.7, 0.6, 0.4, 0.3], r)
    fog = low(white(r, sec), 240 + 2600 * np.exp(-t / 0.2)) * curve([(0, 0), (0.01, 1), (0.35, 0.36, 1.5), (sec, 0, 2)], sec)
    grit = scatter(r, sec, 60 * dirt * np.exp(-3.2 * t / sec) + 0.01, lambda q, _: stone(q, 0.12, q.uniform(0.2, 0.7), 0.8), np.exp(-2.2 * t / sec)) if dirt > 0 else 0
    left = np.tanh((sub * 0.95 + body * 0.9 + crack * 0.6 * v) * 1.5) * 0.72 + iron * 0.13 * metal + fog * 0.5
    x = np.stack([left + (grit * 0.24 if dirt > 0 else 0), left], 1)
    side = low(white(r, sec), 900) * np.exp(-t / 0.3) * 0.12
    x[:, 0] += side
    x[:, 1] += -side + (np.roll(grit, 900) * 0.24 if dirt > 0 else 0)
    return speak(x, 5.5) * (0.6 + 0.4 * v)


def row(r, v, size=1.0, men=6):
    """A row of drummers who are nearly together."""
    s = 1.15
    x = np.zeros((count(s), 2))
    for k in range(men):
        d = fit(np.concatenate([np.zeros(count(abs(r.normal(0, 0.0055)))), taiko(r, v, size * r.uniform(0.84, 1.22))]), s)
        w = (k + 0.5) / men
        x[:, 0] += d * math.cos(w * math.pi / 2)
        x[:, 1] += d * math.sin(w * math.pi / 2)
    y = x / math.sqrt(men) * 0.95
    t = clock(s)
    for side in range(2):
        y[:, side] += band(white(r, s), 1150, 0.6) * np.exp(-t / 0.028) * 0.62 * v + band(white(r, s), 3100, 0.7) * np.exp(-t / 0.011) * 0.6 * v
    return speak(y, 7.5)


def rims(r, v, men=5):
    """The same drummers on the wooden edge."""
    s = 0.3
    x = np.zeros((count(s), 2))
    for k in range(men):
        d = fit(np.concatenate([np.zeros(count(abs(r.normal(0, 0.004)))), wood(r, r.uniform(640, 980), 0.2, 0.05, 0.95) + slap(r, 0.2, 2700, 0.006) * 0.7]), s)
        w = (k + 0.5) / men
        x[:, 0] += d * math.cos(w * math.pi / 2)
        x[:, 1] += d * math.sin(w * math.pi / 2)
    return x / math.sqrt(men) * v


def riser(r, sec, first=180, last=7600, tone=True, bend=-2.2):
    """Something comes closer: air, a climbing tone and a flutter that gets faster. Stops dead at its end."""
    t = clock(sec)
    u = t / sec
    f = first * (last / first) ** (u**1.35)
    a = curve([(0, 0), (sec * 0.985, 1, bend), (sec, 0.0)], sec)
    air = band(white(r, sec), f, 1.1) * 1.2 + high(white(r, sec), np.minimum(9000, f * 1.6)) * 0.35 * u
    flutter = 1 - 0.55 * (0.5 + 0.5 * np.cos(phase(3.5 + 17 * u**2))) * np.clip(u * 1.6, 0, 1)
    x = np.stack([air, band(white(r, sec), f * 1.06, 1.1) * 1.2 + high(white(r, sec), np.minimum(9000, f * 1.6)) * 0.35 * u], 1)
    if tone:
        for k, g in ((1, 0.5), (1.5, 0.34), (2, 0.3), (3, 0.16)):
            p = 73.4 * k * 2 ** (2.0 * u**1.5)
            x += ensemble(r, p, sec, 4, 10, 6, 0.003) * g * (0.35 + 0.65 * u)[:, None] * 0.55
        x = both(x, lambda c: low(c, 500 + 9000 * u**1.6, 0.8))
    return x * (a * flutter)[:, None] * 0.6


def falling(r, sec, top=1500, bottom=38):
    """The ground goes away: a tone and its air sink for a while."""
    t = clock(sec)
    u = t / sec
    f = top * (bottom / top) ** (u**0.55)
    a = curve([(0, 0), (0.01, 1), (sec * 0.5, 0.7), (sec, 0, 1.2)], sec)
    x = np.sin(phase(f)) * 0.7 + low(saw(f * 1.004 * np.ones(count(sec))), 200 + f * 2) * 0.35
    air = band(white(r, sec), np.maximum(120, f * 2.2), 1.2) * 0.8
    return bite((x + air) * a, 1.5) * 0.6


def heart(r, v, far=0.22):
    """Two beats of a great heart."""
    s = 0.95
    one = fit(thump(0.5, 96, 43, 0.035, 0.1, 2.0), s) + low(slap(r, s, 260, 0.02), 520) * 0.5
    two = fit(np.concatenate([np.zeros(count(far)), thump(0.45, 84, 47, 0.03, 0.075, 1.8) * 0.72]), s)
    return bite(one + two, 1.7) * v


def suck(r, sec, hard=1.0):
    """The air is drawn away: a hit turned round."""
    x = blast(r, 0.8, sec, dirt=0).mean(1)
    x = low(x, 3800) + band(white(r, sec), 1400, 0.6) * fall(sec, sec * 0.16) * 0.5
    return turned(x) * curve([(0, 0.0), (sec * 0.98, 1, -1.8), (sec, 0)], sec) * 0.8 * hard


def whispers(r, sec, dens=9.0, men=9):
    """Many mouths close to the ear, no words: breath, hiss and clicks of tongues that wander from side to side."""
    x = np.zeros((count(sec), 2))
    for k in range(men):
        at = r.uniform(0, 0.25)
        while at < sec - 0.1:
            d = r.uniform(0.07, 0.24)
            n0 = count(at)
            seg = white(r, d)
            kind = r.integers(0, 4)
            if kind == 0:
                y = band(seg, r.uniform(4200, 7200), 1.8) * 1.1
            elif kind == 1:
                y = band(seg, r.uniform(1900, 3300), 2.4) + band(seg, r.uniform(700, 1200), 3) * 0.7
            else:
                f1 = np.linspace(r.uniform(380, 800), r.uniform(380, 800), len(seg))
                f2 = np.linspace(r.uniform(1100, 2300), r.uniform(1100, 2300), len(seg))
                y = band(seg, f1, 5) * 1.1 + band(seg, f2, 6) * 0.9 + high(seg, 3600) * 0.08
            y = y * curve([(0, 0), (d * r.uniform(0.1, 0.5), 1), (d, 0, 1.4)], d)
            w = 0.5 + 0.5 * math.sin(k * 2.4 + at * r.uniform(1.5, 3.0))
            e = min(len(x), n0 + len(y))
            x[n0:e, 0] += y[: e - n0] * math.cos(w * math.pi / 2)
            x[n0:e, 1] += y[: e - n0] * math.sin(w * math.pi / 2)
            at += d * r.uniform(0.75, 1.25) + r.exponential(men / dens / 9)
    return x / math.sqrt(men) * 0.9


def cluster(r, sec, centre=74, wide=9, climb=3.0, vowel="a"):
    """Voices that stand far too close together and climb: fear."""
    x = np.zeros((count(sec) + count(0.6), 2))
    u = clock(sec + 0.6) / sec
    for k in range(wide):
        n = centre + (k - wide / 2) * 0.93 + r.normal(0, 0.15)
        y = choir(r, hertz(n) * 2 ** (climb / 12 * np.clip(u, 0, 1) ** 2 * r.uniform(0.6, 1.3)), sec, 0.7, vowel=vowel)
        x[: len(y)] += y[: len(x)]
    return x / math.sqrt(wide) * 0.8


def shiver(r, f, sec, v):
    """Strings that tremble on one note."""
    rel = 0.2
    s = sec + rel
    t = clock(s)
    x = ensemble(r, f, s, 7, 9, 6, 0.005)
    x = both(x, lambda c: warm(high(low(c, 2400 + 5200 * v, 0.7), 260), 2600, 0.5))
    wob = np.stack([0.62 + 0.38 * np.sin(phase(12.5 + 1.5 * np.sin(TAU * 0.7 * t)) + p) for p in (0, 1.3)], 1)
    return x * wob * shape(sec, 0.06, rel, 0.95)[:, None] * 0.34


def gong(r, f, sec, v):
    """A bronze bowl as large as a house: it blooms after the stroke."""
    s = 5.0
    k = np.array([1, 1.004, 1.52, 2.03, 2.74, 3.51, 4.29, 5.4, 6.7])
    x = modes(s, k * f, np.array([3.8, 3.6, 2.8, 2.4, 1.7, 1.3, 0.9, 0.7, 0.5]), [1, 0.8, 0.6, 0.7, 0.45, 0.35 * v, 0.3 * v, 0.2 * v, 0.14 * v], r)
    bloom = band(white(r, s), 2600, 0.7) * curve([(0, 0), (0.35, 1, -1), (s, 0, 3)], s) * 0.12 * v
    return x * 0.4 + bloom + fit(low(slap(r, 0.2, 500, 0.02), 900), s) * 0.5


def stutter(x, step, n, down=0.9):
    """The first moment of a sound again and again."""
    m = count(step)
    y = [x[:m] * np.linspace(1, 0.2, m)[(...,) + (None,) * (x.ndim - 1)] * down**k for k in range(n)]
    return np.concatenate(y)


# ═════════════ the tape ═════════════


# real silence: first picture, last picture (nothing may sound), fade in seconds before it
SILENT = [(359, 384, 0.012), (775, 780, 0.012), (900, 912, 0.012), (1072, 1076, 0.02), (1219, 1224, 0.008), (1392, 1404, 0.05)]


class Tape:
    """Everything that is heard, in named rows, from the first picture to the last. No loop."""

    def __init__(self, pictures, seed=150):
        self.p = pictures
        self.n = count(pictures / FPS)
        self.long = self.n + SR * 6
        self.r = np.random.default_rng(seed)
        self.rows, self.halls, self.kept, self.trim = {}, {}, {}, {}
        self.punch = []  # (picture, how hard): everything else steps back for a moment
        self.edits = None  # [(from beat, to beat, new beat)]: the pieces of a part that are used, and where they lie in the film
        self.warp = None  # [(beat, new beat)]: a part that is stretched instead
        self.blows = []  # great blows wait here: each one takes the floor away from the one before

    def row(self, name):
        if name not in self.rows:
            self.rows[name] = np.zeros((self.long, 2), np.float32)
            self.halls[name] = np.zeros((self.long, 2), np.float32)
        return self.rows[name], self.halls[name]

    def where(self, at):
        """Picture in the score -> (picture in the film or None, how many pictures until this piece is cut)."""
        if self.warp:
            return float(np.interp(at / 12, [a for a, _ in self.warp], [b for _, b in self.warp])) * 12, 1e9
        if self.edits is None:
            return at, 1e9
        for a, e, new in self.edits:
            if a - 0.004 <= at / 12 < e - 0.004:
                return at + (new - a) * 12, e * 12 - at
        return None, 0

    def put(self, name, x, at, gain=1.0, pan=0.0, send=0.2):
        """at = picture of the score where the sound begins. What runs up to something is laid by its end."""
        if name == "rise":
            long = len(x) / SR * FPS
            end, _ = self.where(at + long - 0.6)
            if end is None:
                return
            at = end + 0.6 - long
        else:
            at, _ = self.where(at)
            if at is None:
                return
        self.lay(name, x, at, gain, pan, send)

    def lay(self, name, x, at, gain=1.0, pan=0.0, send=0.2):
        """at = picture of the film."""
        dry, wet = self.row(name)
        i = int(round(at / FPS * SR))
        if x.ndim == 1:
            a = (pan + 1) * math.pi / 4
            x = x[:, None] * np.array([math.cos(a), math.sin(a)]) * 1.2
        elif pan:
            x = x * np.array([min(1, 1 - pan), min(1, 1 + pan)])
        if i < 0:
            x, i = x[-i:], 0
        end = next((int(a / FPS * SR) for a, _, _ in SILENT if a > at + 0.01), self.long)  # what began before a silence never comes back after it
        if i + len(x) > end:
            x = x[: max(0, end - i)].copy()
            m = min(len(x), 700)
            x[len(x) - m :] *= np.linspace(1, 0, m)[:, None] ** 1.5
        if len(x):
            dry[i : i + len(x)] += (x * gain).astype(np.float32)
            wet[i : i + len(x)] += (x * gain * send).astype(np.float32)

    def play(self, name, voice, at, length, n, v=0.8, gain=1.0, pan=0.0, send=0.3, loose=0.004, **more):
        """One note: at and length in pictures, n = number of the note."""
        new, room = self.where(at)
        if new is None:
            return
        if self.warp:
            length = self.where(at + length)[0] - new
        length = min(length, room + 1.0)
        sec = round(max(length, 1.5) / FPS, 3)
        v = float(np.clip(v, 0.1, 1))
        key = (voice.__name__, n, sec, round(v * 6), int(self.r.integers(0, 3)), tuple(more.items()))
        if key not in self.kept:
            self.kept[key] = voice(self.r, hertz(n), sec, round(v * 6) / 6, **more)
        self.lay(name, self.kept[key], new + self.r.normal(0, loose) * FPS, gain * (0.5 + 0.5 * v) * self.trim.get(voice.__name__, 1), pan, send)

    def hit(self, name, drum, at, v=0.8, gain=1.0, pan=0.0, send=0.2, loose=0.0015, **more):
        new, _ = self.where(at)
        if new is None:
            return
        key = (drum.__name__, round(v * 5), int(self.r.integers(0, 4)), tuple(more.items()))
        if key not in self.kept:
            self.kept[key] = drum(self.r, max(0.2, round(v * 5) / 5), **more)
        self.lay(name, self.kept[key], new + self.r.normal(0, loose) * FPS, gain * v * float(self.r.uniform(0.94, 1.06)) * self.trim.get(drum.__name__, 1), pan, send)

    def blow(self, x, at, gain, send, hard):
        at, _ = self.where(at)
        if at is not None:
            self.blows.append((at, x, gain, send))
            self.punch.append((at, hard))

    def settle(self, name="hits", left=0.16, near_=2.5):
        """Lays the great blows down in time: from the next one on, only a rest of the last one is heard, so the depth never piles up."""
        all_ = sorted(self.blows, key=lambda b: b[0])
        for k, (at, x, gain, send) in enumerate(all_):
            after = next((b[0] for b in all_[k + 1 :] if b[0] > at + near_), None)
            if after is not None:
                i = int((after - at) / FPS * SR)
                if i < len(x):
                    x = x.copy()
                    m = min(count(0.015), len(x) - i)
                    x[i : i + m] *= np.linspace(1, left, m)[:, None]
                    x[i + m :] *= left
            self.lay(name, x, at, gain, 0, send)
        self.blows = []


def zoom(r, sec, way="out", strong=1.0, slow=1.0):
    """The lens moves. "out": the view tears open, from one point in the middle to the whole width, and the ground falls away.
    "in": everything is pulled into one point and climbs. slow under 1 = slow motion: deeper and thicker."""
    n = count(sec + 0.35)
    t = np.arange(n) / SR
    u = np.clip(t / sec, 0, 1)
    s = u * u * (3 - 2 * u)  # the camera's own curve
    v = np.sin(np.pi * u) ** 0.8  # how fast it is moving
    tail = np.exp(-np.maximum(0, t - sec) / 0.09)
    k = 0.55 + 0.45 * slow
    lo, hi = 46 * k, 250 * k
    f = hi * (lo / hi) ** s if way == "out" else lo * (hi / lo) ** (s**1.4)
    body = np.zeros(n)
    for m, g in ((1, 1.0), (1.5, 0.5), (2.01, 0.55), (3.02, 0.3), (4.98, 0.16)):
        body += g * np.sin(phase(f * m) + r.uniform(0, 6))
    body = np.tanh(body * 1.5) * 0.5
    wob = 1 + 0.35 * np.sin(phase(np.interp(u, [0, 1], [7, 19] if way == "in" else [19, 6]) * (0.6 + 0.4 * slow)))
    body *= wob
    out = np.zeros((n, 2))
    fc = (5200 * k) * (260 / 5200) ** s if way == "out" else (260) * (6800 * k / 260) ** (s**1.3)
    for side in range(2):
        z = np.zeros(n)
        hiss = r.normal(size=n)
        for q, g in ((1.0, 1.0), (1.8, 0.6), (0.5, 0.7)):  # three moving bands: air, edge, chest
            z += g * _moving(hiss, np.clip(fc * q, 60, 15000), 0.35)
        out[:, side] = z / (np.abs(z).max() + 1e-9)
    env = (0.25 + 0.75 * v) * (np.minimum(1, u / 0.12) if way == "out" else np.clip(u * 1.2, 0, 1) ** 1.3) * tail
    if way == "in":
        env *= np.where(t > sec, np.exp(-np.maximum(0, t - sec) / 0.03), 1)
    width = s if way == "out" else 1 - s
    mid = out.mean(1) * 0.75 + body
    wide = (out[:, 0] - out[:, 1]) * 0.7
    x = np.stack([mid + wide * width * 1.3, mid - wide * width * 1.3], 1) * env[:, None] * strong
    if way == "out":  # the ground falls away at the end
        m = count(0.7)
        drop = np.sin(phase(36 + 60 * np.exp(-np.arange(m) / SR / 0.09))) * np.exp(-np.arange(m) / SR / 0.22) * 0.7 * strong
        i = max(0, count(sec * 0.55))
        L = min(m, n - i)
        x[i : i + L] += drop[:L, None]
    return x * 0.6


@njit(cache=True)
def _moving(x, fc, q):
    """A band that travels: state variable filter with a moving centre."""
    lo = bp = 0.0
    out = np.empty(len(x))
    for i in range(len(x)):
        g = math.tan(math.pi * min(fc[i], 18000.0) / 44100.0)
        h = (x[i] - (2 * q + g) * bp - lo) / (1 + 2 * q * g + g * g)
        b = g * h + bp
        bp = g * h + b
        l = g * b + lo
        lo = g * b + l
        out[i] = b * 2 * q
    return out
