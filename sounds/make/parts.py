"""The materials every effect is built from: blows, wind, fire, stone, glass, ice, paper, water, ink, sparks, bells, voices."""
from dsp import *


def scatter(r, sec, rate, grain, shape=None, start=0.0, spread=1.0):
    """Many small events at random times. rate = events a second, or a curve of them. grain(r, share) -> sound."""
    out = np.zeros(count(sec))
    if np.isscalar(rate):
        rate = np.full(len(out), float(rate))
    chance = np.cumsum(rate) / SR
    total = chance[-1]
    k = 0.0
    while True:
        k += r.exponential(1.0)
        if k >= total:
            return out
        i = int(np.searchsorted(chance, k))
        g = grain(r, i / len(out)) * r.uniform(1 - 0.7 * spread, 1)
        m = min(len(g), len(out) - i)
        out[i : i + m] += g[:m] * (1 if shape is None else shape[i])


# ───────────── blows ─────────────


def thump(sec, top, bottom, drop=0.035, half=0.05, dirt=2.5, start=0.0):
    """The body of a blow: a tone that falls fast. dirt adds the overtones a phone can still play."""
    t = clock(sec)
    f = bottom + (top - bottom) * np.exp(-t / drop)
    x = sine(f) * fall(sec, half) * np.minimum(1, t / 0.0015)
    return bite(x, dirt) * fall(sec, half * 3)


def slap(r, sec, freq, half=0.012, q=0.9):
    return band(white(r, sec), freq, q) * fall(sec, half)


def tick(r, freq, half=0.0015, sec=0.02):
    return high(white(r, sec), freq) * fall(sec, half)


def dust(r, sec, start, end, half):
    """Loose stuff settling: noise that gets duller."""
    return low(white(r, sec), curve([(0, start), (sec, end, 3)], sec, log=True), 0.6) * fall(sec, half)


# ───────────── wind ─────────────


def whoosh(r, sec, first, top, last, peak=0.45, q=1.3, air=0.25, body=0.4, flutter=0.2, quick=2.0):
    """Something passing: the noise brightens towards the peak and darkens after it."""
    at = peak * sec
    f = curve([(0, first), (at, top, -1.2), (sec, last, 1.8)], sec, log=True)
    x = band(white(r, sec), f, q) * 1.6
    x += low(tinted(r, sec, 3), f * 0.5, 0.7) * body * 2
    x += high(white(r, sec), np.minimum(f * 2, 9000), 0.7) * air * 0.5
    a = curve([(0, 0), (at, 1, -quick), (sec, 0, quick)], sec)
    return x * a * (1 + flutter * drift(r, sec, 22))


def whistle(r, sec, first, top, last, peak=0.4, breath=0.4):
    f = curve([(0, first), (peak * sec, top, 1), (sec, last, 1)], sec, log=True) * (1 + 0.006 * drift(r, sec, 9))
    a = curve([(0, 0), (peak * sec, 1), (sec, 0, 1.5)], sec)
    return (sine(f) + 0.18 * sine(f * 2) + band(white(r, sec), f, 14) * breath * 4) * a


def gale(r, sec, base, rate=2.2, depth=1.6, q=2.0):
    """Wind that turns round and round."""
    turn = np.sin(TAU * rate * clock(sec) - 1.2)
    f = base * depth**turn
    x = band(tinted(r, sec, 2), f, q) + 0.5 * band(white(r, sec), f * 2.7, 3) + 0.35 * low(tinted(r, sec, 5), 260)
    return x * (0.72 + 0.28 * turn)


# ───────────── fire ─────────────


def crackle(r, sec, rate, bright=1.0):
    def pop(r, _):
        f = r.uniform(900, 4200) * bright
        n = r.uniform(0.003, 0.012)
        x = modes(0.03, [f, f * 1.73], [n * 4, n * 2.5], [1, 0.6], r) + tick(r, 2500 * bright, 0.0012, 0.03) * 1.4
        return x * min(1.6, 0.18 * r.pareto(1.6) + 0.15)

    return scatter(r, sec, rate, pop)


def roar(r, sec, base, bright, shape, wild=9):
    """Burning gas: deep tumbling noise with a hissing edge."""
    lump = 0.65 + 0.5 * drift(r, sec, wild) + 0.18 * drift(r, sec, wild * 4)
    x = low(tinted(r, sec, 4), base * (1 + 0.4 * drift(r, sec, wild)), 1.1) * 3.2
    x += band(tinted(r, sec, 2), base * 4 * (1 + 0.3 * drift(r, sec, wild)), 0.8) * 0.9
    x += high(white(r, sec), 3200) * 0.09 * bright
    return bite(x * np.maximum(lump, 0.1) * shape, 1.6)


# ───────────── stone, glass, ice, metal, wood ─────────────


def stone(r, sec, size=1.0, hard=1.0):
    """One stone knock. size 0.2 = pebble, 3 = boulder."""
    f = np.array([1, 1.62, 2.31, 3.17, 4.4, 5.9]) * r.uniform(0.93, 1.07, 6) * 210 / size**0.75
    x = modes(sec, f, np.array([0.16, 0.11, 0.09, 0.07, 0.05, 0.035]) * size**0.5, [1, 0.8, 0.7, 0.45, 0.35, 0.25], r)
    return x + slap(r, sec, min(5200, 2300 / size**0.4), 0.004 * size**0.4) * 1.5 * hard


def gravel(r, sec, rate, small=0.12, large=0.5):
    return scatter(r, sec, rate, lambda r, _: stone(r, 0.12, r.uniform(small, large)) * 0.5)


GLASS = np.array([1, 2.32, 4.25, 6.63, 9.38])
BAR = np.array([1, 2.756, 5.404, 8.933])


def glass(r, freq, sec, life=0.6, hard=0.5):
    x = modes(sec, GLASS * freq * r.uniform(0.997, 1.003, 5), life / GLASS**0.75, [1, 0.55, 0.4, 0.25, 0.14], r)
    return x + tick(r, 5000, 0.0008, min(sec, 0.02) if sec > 0.02 else sec).sum() * 0 + fit(tick(r, 5000, 0.001), sec) * hard


def bar(r, freq, sec, life=1.2, hard=0.25):
    """A small metal bar: glockenspiel, music box."""
    x = modes(sec, BAR * freq, life / BAR**0.9, [1, 0.3, 0.14, 0.06], r)
    return x + fit(slap(r, 0.02, 4200, 0.002), sec) * hard


def shards(r, sec, rate, bottom=1800, top=7500, life=0.22):
    def one(r, _):
        f = bottom * (top / bottom) ** r.uniform(0, 1)
        return modes(0.3, np.array([1, 1.58, 2.41]) * f, life * r.uniform(0.3, 1), [1, 0.6, 0.35], r) * r.uniform(0.15, 0.6) + fit(tick(r, 5200, 0.0007), 0.3) * 0.4

    return scatter(r, sec, rate, one)


def shatter(r, sec, size=1.0):
    """A pane breaking: a crack, a burst of splinters, pieces that keep falling."""
    n = curve([(0, 420), (0.05, 260, 1), (sec, 6, 3)], sec)
    x = shards(r, sec, n * size, 1500 / size**0.5, 8200, 0.2 * size**0.3) * fall(sec, 0.16 * size)
    x += slap(r, sec, 3100, 0.014, 0.6) * 2.2 + slap(r, sec, 1150 / size**0.5, 0.02, 1.0) * 1.8
    return x + high(white(r, sec), 5600) * fall(sec, 0.05 * size) * 0.4


def icing(r, sec, rate, top=6800):
    """Ice growing: tiny cracks, higher and higher."""
    def one(r, share):
        f = (2200 + (top - 2200) * share) * r.uniform(0.8, 1.25)
        return modes(0.09, np.array([1, 1.47, 2.09]) * f, [0.05, 0.03, 0.02], [1, 0.7, 0.4], r) * r.uniform(0.1, 0.7) + fit(tick(r, 4200, 0.0006), 0.09) * 0.7

    return scatter(r, sec, rate, one)


def snap(r, sec, freq, size=1.0):
    """A dry crack that runs: three or four breaks right after each other."""
    x = np.zeros(count(sec))
    at = 0.0
    for i in range(4):
        g = slap(r, 0.12, freq * r.uniform(0.7, 1.4), 0.004 * size, 0.8) * 2 + modes(0.12, freq * np.array([0.4, 0.93, 1.71]) * r.uniform(0.9, 1.1, 3), [0.05 * size, 0.04, 0.02], [0.9, 0.7, 0.4], r)
        k = int(at * SR)
        m = min(len(g), len(x) - k)
        if m > 0:
            x[k : k + m] += g[:m] * 0.72**i
        at += r.uniform(0.008, 0.045) * size
    return x


BELL = np.array([0.5, 1, 1.183, 1.506, 2, 2.514, 2.662, 3.011, 4.166, 5.433, 6.796])
BELL_LOUD = np.array([0.55, 0.9, 0.7, 0.4, 1, 0.42, 0.4, 0.38, 0.3, 0.2, 0.12])


def bell(r, freq, sec, life=2.5, hard=0.5):
    """A cast bell. Each partial is doubled a hair apart, so it breathes."""
    lives = life / BELL**0.85
    beat = r.uniform(0.0006, 0.0022, len(BELL))
    x = modes(sec, BELL * freq * (1 - beat), lives, BELL_LOUD, r) + modes(sec, BELL * freq * (1 + beat), lives, BELL_LOUD * 0.6, r)
    return x * 0.6 + fit(slap(r, 0.05, min(5200, freq * 5), 0.005), sec) * hard


def clank(r, freq, sec, life=0.5, hard=1.0):
    """Metal on metal: crooked partials."""
    f = freq * np.array([1, 1.41, 1.93, 2.57, 3.34, 4.21, 5.68]) * r.uniform(0.97, 1.03, 7)
    return modes(sec, f, life / np.arange(1, 8) ** 0.5, [0.8, 1, 0.8, 0.8, 0.6, 0.45, 0.3], r) + fit(slap(r, 0.05, 3600, 0.004), sec) * hard


def wood(r, freq, sec, life=0.12, hard=0.6):
    f = freq * np.array([1, 2.42, 3.9, 5.7]) * r.uniform(0.98, 1.02, 4)
    return modes(sec, f, life / np.array([1, 1.7, 2.6, 3.6]), [1, 0.5, 0.3, 0.16], r) + fit(slap(r, 0.04, 2100, 0.003), sec) * hard


# ───────────── paper ─────────────


def rustle(r, sec, rate, bright=1.0):
    """Paper moving: thousands of tiny folds."""
    def fold(r, _):
        k = r.uniform(0.001, 0.005)
        return band(white(r, 0.014), r.uniform(1500, 6500) * bright, 1.4) * fall(0.014, k) * r.uniform(0.2, 1.0) ** 2 * 2

    return scatter(r, sec, rate, fold)


def flap(r, sec=0.16, freq=900):
    """One beat of a big page."""
    a = curve([(0, 0), (0.012, 1, 1), (sec, 0, 4)], sec)
    x = band(white(r, sec), curve([(0, freq * 2.4), (sec, freq * 0.7, 3)], sec, log=True), 0.9) * 1.6 + low(tinted(r, sec, 3), 420) * 1.2
    return x * a + rustle(r, sec, 260) * a * 0.7


def slice_(r, sec, first=1800, last=8200, edge=0.35):
    """A clean cut: noise racing up, a thread of steel in it."""
    f = curve([(0, first), (sec, last, 1.5)], sec, log=True)
    a = curve([(0, 0), (sec * 0.22, 1, -1), (sec, 0, 3)], sec)
    x = band(white(r, sec), f, 1.6) * 2 + high(white(r, sec), 6000) * 0.35
    return (x + sine(f * 0.62) * edge * 0.7 + sine(f * 0.93) * edge * 0.5) * a


# ───────────── water and ink ─────────────


def drop(r, freq, sec=0.12, rise=1.9, half=0.022):
    """One bubble: a note that slides up as it closes."""
    t = clock(sec)
    f = freq * (1 + (rise - 1) * (1 - np.exp(-t / (sec * 0.35))))
    return sine(f) * fall(sec, half) * np.minimum(1, t / 0.002)


def bubbles(r, sec, rate, bottom=260, top=1500):
    return scatter(r, sec, rate, lambda r, _: drop(r, bottom * (top / bottom) ** r.uniform(0, 1), r.uniform(0.05, 0.14), r.uniform(1.3, 2.4), r.uniform(0.01, 0.028)) * r.uniform(0.3, 1))


def splash(r, sec, size=1.0):
    a = curve([(0, 0), (0.006, 1), (sec, 0, 4.5)], sec)
    f = curve([(0, 5200 / size**0.5), (0.08, 2100 / size**0.5, 2), (sec, 700 / size**0.5, 2)], sec, log=True)
    x = band(white(r, sec), f, 0.7) * 2.2 * a + high(white(r, sec), 4600) * a**2 * 0.4
    return x + bubbles(r, sec, curve([(0, 90), (0.1, 140), (sec, 12, 2)], sec) * size**0.5, 320 / size**0.5, 1900) * 0.55 * (0.35 + 0.65 * a)


def surge(r, sec, shape, bright=1.0):
    """Moving water: a wave rolling in."""
    f = curve([(0, 320), (sec * 0.5, 1100 * bright, 1), (sec, 420, 1)], sec, log=True)
    x = low(tinted(r, sec, 2), f, 0.8) * 3 + band(white(r, sec), f * 2.8, 0.8) * 0.8
    return (x * (0.75 + 0.35 * drift(r, sec, 7)) + bubbles(r, sec, 45) * 0.5) * shape


def blob(r, sec=0.2, first=640, last=130, wet=1.0):
    """Ink hitting something: a fat, wet, falling note."""
    f = curve([(0, first), (sec, last, 4)], sec, log=True)
    x = sine(f) * fall(sec, sec * 0.18) + 0.5 * sine(f * 1.5) * fall(sec, sec * 0.1)
    mouth = low(white(r, sec), curve([(0, 3800), (sec * 0.35, 520, 2), (sec, 260)], sec, log=True), 3.2) * fall(sec, sec * 0.13)
    return bite(x, 1.8) + mouth * wet


def stroke(r, sec, first=900, last=2300, wet=0.5):
    """A big brush dragged over paper: bristles and a wet edge."""
    a = curve([(0, 0), (sec * 0.15, 1, 1), (sec * 0.75, 0.75), (sec, 0, 2)], sec)
    hair = 0.55 + 0.45 * np.clip(low(white(r, sec), 90) * 9, -1, 1)
    f = curve([(0, first), (sec, last, 1)], sec, log=True)
    x = band(white(r, sec), f, 0.9) * 1.8 * hair + low(tinted(r, sec, 3), f * 0.35, 1.6) * 1.6 * wet
    return x * a


# ───────────── sparks ─────────────


@njit(cache=True)
def _jumps(n, chance, picks):
    out = np.empty(n)
    v, k = 1.0, 0
    for i in range(n):
        if picks[i] < chance[i]:
            k += 1
            v = picks[(i * 7 + k * 131) % n]
        out[i] = v
    return out


def zap(r, sec, first=5200, last=420, shape=None, rate=900):
    """Electricity: a buzz whose pitch and strength jump about."""
    n = count(sec)
    jump = _jumps(n, np.full(n, rate / SR), r.uniform(0, 1, n))
    f = curve([(0, first), (sec, last, 3)], sec, log=True) * (0.55 + 0.9 * jump)
    a = curve([(0, 1), (sec, 0, 2.2)], sec) if shape is None else shape
    x = pulse(np.clip(f, 60, 9000), width=0.3) * 0.7 + saw(np.full(n, 118.0) * (1 + 0.5 * (jump > 0.6))) * 0.5
    x = bite(x * (0.25 + 0.75 * (jump > 0.35)), 2.0)
    return (high(x, 420) * 0.8 + high(white(r, sec), 4200) * (jump > 0.5) * 0.7) * a


def sizzle(r, sec, rate):
    return scatter(r, sec, rate, lambda r, _: high(white(r, 0.012), r.uniform(2500, 7000)) * fall(0.012, r.uniform(0.0008, 0.003)) * r.uniform(0.2, 1.2))


def thunder(r, sec, near=1.0):
    """The tear, the crash, the long roll."""
    tear = scatter(r, sec, curve([(0, 700), (0.09, 500), (0.3, 30, 2), (sec, 0)], sec), lambda r, _: slap(r, 0.05, r.uniform(700, 4200), r.uniform(0.002, 0.009), 0.7)) * near
    lump = np.clip(0.55 + 0.75 * drift(r, sec, 8) + 0.3 * drift(r, sec, 21), 0.05, 1.6)
    roll = low(tinted(r, sec, 3), curve([(0, 2600), (0.25, 700, 2), (sec, 130, 1)], sec, log=True), 0.8) * 4 * lump
    a = curve([(0, 0), (0.03, 0.9), (0.14, 1), (sec, 0, 2.5)], sec)
    return bite(tear * 0.9 + roll * a + fit(thump(min(sec, 0.9), 150, 36, 0.05, 0.16, 3), sec) * 0.9, 1.7)


# ───────────── big things ─────────────


def boom(r, sec, top=170, bottom=36, half=0.17, dirt=3.2, start=5200):
    """An explosion's body: a deep fall, a wall of noise closing up behind it."""
    x = fit(thump(sec, top, bottom, 0.07, half, dirt), sec) * 1.1
    x += low(white(r, sec), curve([(0, start), (0.12, 1300, 2), (sec, 150, 2)], sec, log=True), 0.8) * fall(sec, half * 0.75) * 1.5
    return bite(x + slap(r, sec, 1500, 0.012, 0.6) * 1.6, 1.5)


def rising(r, sec, first=90, last=620, bright=1.0):
    """Tension: a note and a wind that climb and stop dead."""
    a = curve([(0, 0.02), (sec * 0.96, 1, -2.6), (sec, 0.0)], sec)
    f = curve([(0, first), (sec, last, -1.2)], sec, log=True)
    beat = curve([(0, 7), (sec, 26, -1)], sec)
    pump = 0.7 + 0.3 * np.sin(TAU * np.cumsum(beat) / SR)
    x = low(saw(f) + saw(f * 1.007, start=0.4) + 0.6 * saw(f * 1.498), f * 6 * bright, 1.0) * 0.4
    return (x * pump + band(white(r, sec), f * 7 * bright, 1.6) * 1.1) * a


def chords(r, sec, names, voice, gap=0.0, **kind):
    x = np.zeros(count(sec))
    for i, name in enumerate(names):
        g = voice(r, note(name), sec - gap * i, **kind)
        k = int(gap * i * SR)
        x[k : k + len(g)] += g[: len(x) - k]
    return x


def swell_(sec, peak=0.3):
    return curve([(0, 0), (sec * peak, 1), (sec, 0, 1)], sec)


# ───────────── voices ─────────────

VOWELS = {"a": (760, 1220, 2600), "o": (460, 860, 2450), "u": (320, 720, 2300), "e": (520, 1850, 2600), "i": (300, 2250, 3050)}


def throat(r, pitch, sec, vowels="ao", size=1.0, rough=0.3, breath=0.2, shake=0.012):
    """A made-up animal. pitch = curve in Hz, size makes the mouth bigger, rough adds a growl."""
    n = count(sec)
    f = pitch * (1 + shake * np.sin(TAU * 5.6 * clock(sec)) + 0.02 * rough * drift(r, sec, 60) + 0.01 * drift(r, sec, 9))
    x = saw(f) * 0.8 + saw(f * 0.5, start=0.3) * rough * 0.7 + saw(f * 1.004, start=0.7) * 0.5
    growl = 1 - rough * 0.55 * (0.5 + 0.5 * np.sin(TAU * np.cumsum(f * 0.25 * (1 + 0.15 * drift(r, sec, 30))) / SR))
    x = x * growl + white(r, sec) * breath
    steps = np.linspace(0, sec, len(vowels)) if len(vowels) > 1 else [0]
    out = low(x, 420 / size, 0.8) * 0.5
    for i, gain in ((0, 1.0), (1, 0.75), (2, 0.4)):
        if len(vowels) > 1:
            centre = curve([(steps[k], VOWELS[v][i] / size) for k, v in enumerate(vowels)], sec, log=True)
        else:
            centre = np.full(n, VOWELS[vowels][i] / size)
        out += band(x, centre, 5 + 2 * i) * gain * 1.6
    return bite(out, 1.2 + rough * 1.8)
