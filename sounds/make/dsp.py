"""Small sound workshop: everything in the game's audio is made from these pieces, no recordings and no samples.
Needs numpy, scipy and numba. All sounds are float arrays at 44,100 samples a second."""
import json
import math
import os
import subprocess

import numpy as np
try:
    from numba import njit
except ModuleNotFoundError as exc:
    if exc.name != "numba":
        raise

    def njit(*, cache):
        """A local preview can run the same filters in Python without the compiler."""
        return lambda function: function
from scipy.signal import fftconvolve, resample_poly, sosfilt

SR = 44100
TAU = 2 * math.pi
HERE = os.path.dirname(os.path.abspath(__file__))
UPLOAD = next((p for p in (os.path.join(HERE, "..", "upload"), os.path.join(HERE, "upload")) if os.path.isdir(p)), os.path.join(HERE, "upload"))
_files, _done = {}, {}


def piece(name, i):
    """Take number i of a sound: as render.py left it in out/takes, otherwise cut out of the closed file it is in. None if it is nowhere."""
    fresh = f"out/takes/{name}.{i}.npy"
    if os.path.exists(fresh):
        return np.load(fresh)
    if not _done:
        _done.update(json.load(open(os.path.join(HERE, "uploaded.json"))))
    for file in reversed(_done["effects"]):
        cuts = _done["effects"][file].get(name, [])
        if i < len(cuts):
            if file not in _files:
                raw = subprocess.run(["ffmpeg", "-v", "error", "-i", f"{UPLOAD}/{file}.ogg", "-f", "f32le", "-ac", "1", "-ar", str(SR), "-"], capture_output=True, check=True).stdout
                _files[file] = np.frombuffer(raw, np.float32)
            return _files[file][int(round(cuts[i][0] * SR)) : int(round(cuts[i][1] * SR))]
    return None


def count(sec):
    return max(1, int(round(sec * SR)))


def clock(sec):
    return np.arange(count(sec)) / SR


def curve(points, sec, log=False):
    """Line through (time, value) or (time, value, bend). bend > 0 rushes first and eases out, < 0 the other way."""
    n = count(sec)
    out = np.empty(n)
    values = [(p[0], math.log(max(p[1], 1e-6)) if log else p[1], p[2] if len(p) > 2 else 0) for p in points]
    first, last = values[0], values[-1]
    out[:] = last[1]
    out[: min(n, count(first[0]) if first[0] > 0 else 0)] = first[1]
    for (t0, v0, _), (t1, v1, bend) in zip(values, values[1:]):
        a, b = int(t0 * SR), min(n, int(t1 * SR))
        if b <= a:
            continue
        x = np.arange(b - a) / max(1, int(t1 * SR) - a)
        if abs(bend) > 1e-3:
            x = (1 - np.exp(-bend * x)) / (1 - math.exp(-bend))
        out[a:b] = v0 + (v1 - v0) * x
    return np.exp(out) if log else out


def fall(sec, half):
    """Dies away: down to a half every `half` seconds."""
    return 0.5 ** (clock(sec) / half)


# ───────────── noise and tones ─────────────


def white(r, sec):
    return r.uniform(-1, 1, count(sec))


def tinted(r, sec, slope):
    """Noise that loses `slope` dB an octave: 3 = pink, 6 = brown."""
    n = count(sec)
    spec = np.fft.rfft(r.normal(0, 1, n))
    f = np.maximum(np.fft.rfftfreq(n, 1 / SR), 30)
    x = np.fft.irfft(spec * f ** (-slope / 6.02), n)
    return x / (np.max(np.abs(x)) + 1e-9)


def drift(r, sec, rate):
    """Slow random movement between -1 and 1, about `rate` turns a second."""
    n = count(sec)
    k = max(4, int(sec * rate) + 4)
    knots = r.uniform(-1, 1, k)
    x = np.linspace(0, k - 3.001, n)
    i = x.astype(int)
    f = x - i
    a, b, c, d = knots[i], knots[i + 1], knots[i + 2], knots[np.minimum(i + 3, k - 1)]
    return b + 0.5 * f * (c - a + f * (2 * a - 5 * b + 4 * c - d + f * (3 * (b - c) + d - a)))


def phase(freq, sec=None):
    f = np.full(count(sec), float(freq)) if np.isscalar(freq) else freq
    return TAU * np.cumsum(f) / SR


def sine(freq, sec=None, start=0.0):
    return np.sin(phase(freq, sec) + start)


@njit(cache=True)
def _saw(freq, p, sr, width):
    out = np.empty(len(freq))
    for i in range(len(freq)):
        dt = freq[i] / sr
        v = 2 * p - 1
        if p < dt:
            x = p / dt
            v -= x + x - x * x - 1
        elif p > 1 - dt:
            x = (p - 1) / dt
            v -= x * x + x + x + 1
        if width > 0:
            q = p + width
            if q >= 1:
                q -= 1
            w = 2 * q - 1
            if q < dt:
                x = q / dt
                w -= x + x - x * x - 1
            elif q > 1 - dt:
                x = (q - 1) / dt
                w -= x * x + x + x + 1
            v = v - w
        out[i] = v
        p += dt
        if p >= 1:
            p -= 1
    return out


def saw(freq, sec=None, start=0.0):
    f = np.full(count(sec), float(freq)) if np.isscalar(freq) else np.asarray(freq, float)
    return _saw(f, start, SR, 0.0)


def pulse(freq, sec=None, width=0.5, start=0.0):
    f = np.full(count(sec), float(freq)) if np.isscalar(freq) else np.asarray(freq, float)
    return _saw(f, start, SR, width) * 0.7


@njit(cache=True)
def _modes(n, f, d, a, ph, sr):
    out = np.zeros(n)
    for m in range(len(f)):
        if f[m] >= sr * 0.46 or a[m] == 0:
            continue
        w = 2 * math.pi * f[m] / sr
        k = math.exp(-6.9078 / (d[m] * sr))
        cr, ci = k * math.cos(w), k * math.sin(w)
        x, y = a[m] * math.cos(ph[m]), a[m] * math.sin(ph[m])
        for i in range(n):
            out[i] += y
            x, y = x * cr - y * ci, x * ci + y * cr
            if (x * x + y * y) < 1e-12:
                break
    return out


def modes(sec, freqs, lives, amps, r=None):
    """A struck thing: every partial rings and dies on its own. lives = seconds until it is silent (-60 dB)."""
    f = np.asarray(freqs, float)
    ph = r.uniform(0, TAU, len(f)) if r is not None else np.zeros(len(f))
    return _modes(count(sec), f, np.broadcast_to(np.asarray(lives, float), f.shape).copy(), np.broadcast_to(np.asarray(amps, float), f.shape).copy(), ph, SR)


@njit(cache=True)
def _pluck(n, noise, period, keep, bright, sr):
    size = int(period) + 2
    line = np.zeros(size)
    m = int(period)
    for i in range(m):
        line[i] = noise[i]
    frac = period - m
    out = np.empty(n)
    w = m
    last = 0.0
    for i in range(n):
        r0 = (w - m) % size
        r1 = (w - m - 1) % size
        v = line[r0] * (1 - frac) + line[r1] * frac
        low = bright * v + (1 - bright) * last
        last = low
        out[i] = v
        line[w % size] = low * keep
        w += 1
    return out


def pluck(r, freq, sec, life=2.0, bright=0.6, pick=0.18):
    """A plucked string. life = seconds until silent, bright 0.2 to 0.95, pick = where along the string."""
    period = SR / freq - (1 - bright) / max(bright, 1e-3) * 0.5
    m = int(period) + 2
    x = r.uniform(-1, 1, m)
    k = max(1, int(m * pick))
    x = x - np.roll(x, k)
    soft = np.convolve(np.concatenate([x, x]), np.ones(3) / 3, "same")[m // 2 : m // 2 + m]
    x = bright * x + (1 - bright) * soft
    x -= x.mean()
    keep = 10 ** (-3 * (1 / freq) / life)
    y = high(_pluck(count(sec), x, max(2.0, period), keep, bright, SR), freq * 0.5)
    return y / (np.max(np.abs(y)) + 1e-9)


# ───────────── shaping ─────────────


@njit(cache=True)
def _svf(x, g, k, mode):
    out = np.empty(len(x))
    s1 = s2 = 0.0
    for i in range(len(x)):
        a1 = 1 / (1 + g[i] * (g[i] + k[i]))
        a2 = g[i] * a1
        a3 = g[i] * a2
        v3 = x[i] - s2
        v1 = a1 * s1 + a2 * v3
        v2 = s2 + a2 * s1 + a3 * v3
        s1, s2 = 2 * v1 - s1, 2 * v2 - s2
        if mode == 0:
            out[i] = v2
        elif mode == 1:
            out[i] = x[i] - k[i] * v1 - v2
        else:
            out[i] = k[i] * v1
    return out


def sift(x, freq, q=0.707, kind="low"):
    """Filter whose cutoff may move. kind: low, high, band."""
    f = np.broadcast_to(np.asarray(freq, float), x.shape)
    g = np.tan(math.pi * np.clip(f, 12, SR * 0.45) / SR)
    k = 1 / np.broadcast_to(np.asarray(q, float), x.shape)
    return _svf(np.asarray(x, float), g.copy(), k.copy(), {"low": 0, "high": 1, "band": 2}[kind])


def low(x, f, q=0.707):
    return sift(x, f, q, "low")


def high(x, f, q=0.707):
    return sift(x, f, q, "high")


def band(x, f, q=1.0):
    return sift(x, f, q, "band")


def bite(x, amount):
    """Warm overdrive, done at three times the rate so nothing folds back."""
    if len(x) < 64:
        return np.tanh(x * amount) / math.tanh(amount)
    up = resample_poly(x, 3, 1)
    return resample_poly(np.tanh(up * amount) / math.tanh(amount), 1, 3)[: len(x)]


def edges(x, start=0.001, end=0.01):
    a, b = min(len(x), count(start)), min(len(x), count(end))
    x = x.copy()
    x[:a] *= np.linspace(0, 1, a)
    x[len(x) - b :] *= np.linspace(1, 0, b) ** 1.5
    return x


def mix(sec, *parts):
    """parts: (sound, gain) or (sound, gain, start in seconds)."""
    out = np.zeros(count(sec))
    for p in parts:
        x, gain = p[0], p[1]
        at = int((p[2] if len(p) > 2 else 0) * SR)
        if at < 0:
            x, at = x[-at:], 0
        m = min(len(x), len(out) - at)
        if m > 0:
            out[at : at + m] += x[:m] * gain
    return out


def turned(x):
    return x[::-1].copy()


def fit(x, sec):
    n = count(sec)
    return x[:n] if len(x) >= n else np.concatenate([x, np.zeros(n - len(x))])


# ───────────── rooms ─────────────

_rooms = {}


def room_shape(life, bright, seed, pre):
    key = (round(life, 3), round(bright, 3), seed, round(pre, 4))
    if key not in _rooms:
        r = np.random.default_rng(seed)
        sec = life * 1.05
        t = clock(sec)
        out = np.zeros(count(sec))
        for f0, f1, share in ((60, 400, 0.9), (400, 2000, 1.0), (2000, 6500, 0.25 + 0.75 * bright), (6500, 15000, 0.05 + 0.5 * bright)):
            x = r.normal(0, 1, len(t))
            x = high(low(x, f1), f0)
            here = life * (1 if f0 < 2000 else 0.35 + 0.5 * bright)
            out += x * share * 10 ** (-3 * t / here)
        for _ in range(9):
            out[int(r.uniform(0.002, 0.045) * SR)] += r.choice([-1, 1]) * r.uniform(2, 7)
        out[: count(0.004)] *= np.linspace(0, 1, count(0.004))
        out /= math.sqrt(np.sum(out**2))
        _rooms[key] = np.concatenate([np.zeros(count(pre)), out]) if pre > 0 else out
    return _rooms[key]


def room(x, life=0.5, wet=0.2, bright=0.5, pre=0.006, seed=1, sec=None):
    """Puts a sound into a room. sec = how long the result may be (default: as long as the sound)."""
    y = fit(x, sec) if sec else x
    tail = fftconvolve(y, room_shape(life, bright, seed, pre))[: len(y)]
    return y * (1 - wet * 0.3) + tail * wet


# ───────────── levels ─────────────


def _biquad(b0, b1, b2, a0, a1, a2):
    return np.array([[b0 / a0, b1 / a0, b2 / a0, 1, a1 / a0, a2 / a0]])


def _ear():
    k = math.tan(math.pi * 1681.974450955533 / SR)
    q, vh = 0.7071752369554196, 10 ** (3.999843853973347 / 20)
    vb = vh**0.4996667741545416
    a0 = 1 + k / q + k * k
    shelf = _biquad(vh + vb * k / q + k * k, 2 * (k * k - vh), vh - vb * k / q + k * k, a0, 2 * (k * k - 1), 1 - k / q + k * k)
    k = math.tan(math.pi * 38.13547087602444 / SR)
    q = 0.5003270373238773
    a0 = 1 + k / q + k * k
    cut = np.array([[1, -2, 1, 1, 2 * (k * k - 1) / a0, (1 - k / q + k * k) / a0]])
    return np.vstack([shelf, cut])


EAR = _ear()


def loudness(x, window=0.2):
    """Loudest moment as the ear hears it, in LUFS."""
    y = sosfilt(EAR, np.concatenate([x, np.zeros(count(window))])) ** 2
    n = count(window)
    c = np.cumsum(np.concatenate([[0], y]))
    return -0.691 + 10 * math.log10(max(1e-12, np.max(c[n:] - c[:-n]) / n))


@njit(cache=True)
def _limit(x, top, look, back):
    n = len(x)
    out = np.empty(n)
    g = 1.0
    need = np.ones(n)
    for i in range(n):
        a = abs(x[i])
        need[i] = top / a if a > top else 1.0
    for i in range(n):
        m = 1.0
        for j in range(i, min(n, i + look)):
            if need[j] < m:
                m = need[j]
        if m < g:
            g += (m - g) * 0.12
            if g > need[i]:
                g = need[i]
        else:
            g += (m - g) * back
        out[i] = x[i] * g
    return out


def limit(x, top=0.89):
    return _limit(np.asarray(x, float), top, 90, 0.0006)


def level(x, loud, top=0.89):
    """Brings a sound to a loudness and keeps its peaks under the top."""
    x = high(x, 28)
    for _ in range(3):
        x = x * 10 ** ((loud - loudness(x)) / 20)
        x = limit(x, top)
    return x


def phone(x):
    """What is left of it on a small phone speaker."""
    return high(high(x, 380), 380)


def carry(x, most=6.5):
    """Small speakers cannot play deep tones, but the ear hears a deep tone in its overtones. Adds just enough of them."""
    for _ in range(6):
        if loudness(x) - loudness(phone(x)) <= most:
            break
        deep = low(x, 300)
        deep = deep / (np.max(np.abs(deep)) + 1e-9)
        over = high(low(np.tanh(deep * 5), 2400), 420)
        x = x + over * np.max(np.abs(x)) * 0.16
    return x


def note(name):
    """'A4' = 440. Sharps with #, flats with b."""
    step = {"C": 0, "D": 2, "E": 4, "F": 5, "G": 7, "A": 9, "B": 11}[name[0]]
    i = 1
    while name[i] in "#b":
        step += 1 if name[i] == "#" else -1
        i += 1
    return 440.0 * 2 ** ((step - 9) / 12 + int(name[i:]) - 4)
