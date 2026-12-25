"""Puts the trailer's sound together: music (trailermusic.py), the game's own sounds (cutmap.json) and sounds made for the film (trailerfx.py).
trailermix.py parts [names]        plays the parts of the music, four at a time -> out/trailer/<part>.npz
trailermix.py mix out.wav [film.mp4 out.mp4]   everything together, -14 LUFS, peaks under -1 dB"""
import os
import subprocess
import sys
import time
from concurrent.futures import ProcessPoolExecutor

import trailermusic as M
from dsp import _limit
from trailerkit import *

OUT = "out/trailer"
N = 1404
HALL = {  # life, brightness, before it answers, how loud
    "drums": (1.7, 0.45, 0.012, 1.0), "hits": (2.6, 0.4, 0.016, 1.0), "wood": (1.2, 0.6, 0.01, 0.9), "low": (1.2, 0.3, 0.01, 0.6), "strings": (2.2, 0.55, 0.02, 1.0),
    "brass": (2.3, 0.5, 0.022, 1.0), "horns": (2.4, 0.4, 0.02, 0.9), "choir": (3.0, 0.55, 0.026, 1.0), "bells": (3.2, 0.7, 0.02, 1.0), "air": (2.4, 0.7, 0.02, 0.8),
    "rise": (1.6, 0.5, 0.01, 0.8), "iron": (2.0, 0.6, 0.012, 1.0), "ghosts": (3.4, 0.5, 0.03, 1.2), "game": (1.5, 0.5, 0.01, 0.9), "film": (1.9, 0.5, 0.012, 1.0),
}
LEVEL = {  # dB for each row
    "drums": -4.5, "hits": -2.5, "wood": -7.0, "low": -7.5, "strings": -3.5, "brass": -3.0, "horns": -5.0, "choir": -0.5, "bells": -5.5, "air": -6.5, "rise": -7.0, "iron": -4.0, "ghosts": -2.0, "game": 0.0, "film": 0.0,
}
STEPS_BACK = {"strings": 0.62, "brass": 0.5, "horns": 0.25, "choir": 0.6, "low": 0.55, "bells": 0.5, "air": 0.2, "rise": 0.3, "wood": 0.4, "drums": 0.12, "ghosts": 0.5}  # how much each row gives way to a great blow
# how loud the whole orchestra stands, in dB, from beat to beat: (beat, dB); two entries at one beat = a step
ARC = [(0, 0), (1, -1.5), (3, -2.5), (6, -1.5), (8.95, 0), (9, 0.5), (9.33, 0.5), (9.33, -1), (11.5, 1), (11.58, 0), (13.2, 0.5), (14, 0.5), (19.2, 1.5), (19.35, -1.5), (22.9, -1.5), (23, 0), (24.8, 0.5), (24.95, -3.5), (27, -1.5), (29.9, 2), (32, 2.5), (32.9, 1), (33, 0),
       (33.95, 0), (34, -4), (34.95, -1), (35, 2), (36.4, 1.5), (36.5, 0.5), (36.7, -3), (38.3, -1), (38.5, 0.5), (39.6, 0), (39.67, -2), (40.95, 0), (41, 1), (42.7, 0.5), (42.75, -4), (44.95, -2), (45, 0.5), (46, -1.5), (46.95, 0), (47, 1), (49.1, 1), (50, 0.5), (55, 1), (55.2, -1), (56.5, 1),
       (59.9, 1), (59.92, 0), (62.7, 0), (62.75, -3), (64.5, 2), (65, 2), (66.9, 0.5), (67, -0.5), (70.9, -1), (71, 1.5), (71.5, 0), (73.4, 0.5), (73.5, 1.5), (75, 1.5), (76, -5), (80.9, -4), (81, -3), (87.4, 1), (87.5, 1.5), (89.4, 1.5), (90, -2.5), (91.9, 0), (92, 1), (95, 1.5), (97.6, 1),
       (97.67, -1), (101.4, 2), (102, 2.5), (103, 0.5), (103.1, -1.5), (103.17, 2), (104, 1), (106.9, 0), (107, 0), (108.9, 0), (109, 2), (111, 1.5), (112.9, 2), (113, 2.5), (116, 0)]


def play_part(name):
    t0 = time.time()
    tape = M.compose([name], N)
    os.makedirs(OUT, exist_ok=True)
    keep = {}
    for k in tape.rows:
        d, w = tape.rows[k], tape.halls[k]
        on = np.nonzero(np.abs(d).sum(1) > 1e-7)[0]
        if len(on):
            a, b = on[0], on[-1] + 1
            keep[k + ".at"], keep[k + ".dry"], keep[k + ".wet"] = np.array(a), d[a:b], w[a:b]
    np.savez(f"{OUT}/{name}.npz", punch=np.array(tape.punch), **keep)
    return name, len(tape.kept), time.time() - t0


@njit(cache=True)
def _follow(x, up, down):
    out = np.empty(len(x))
    v = 0.0
    for i in range(len(x)):
        v += (x[i] - v) * (up if x[i] > v else down)
        out[i] = v
    return out


def glue(x, over=-12.5, ratio=1.7, up=0.012, down=0.16, soft=6.0):
    """A gentle hand on the fader of the whole orchestra."""
    side = both(x, lambda c: high(c, 90))
    p = _follow((side**2).mean(1), 1 - math.exp(-1 / (up * SR)), 1 - math.exp(-1 / (down * SR)))
    lev = 10 * np.log10(p + 1e-10)
    ex = lev - over
    cut = np.where(ex <= -soft / 2, 0, np.where(ex >= soft / 2, ex, (ex + soft / 2) ** 2 / (2 * soft))) * (1 - 1 / ratio)
    return x * 10 ** (-cut / 20)[:, None], float(cut.max()), float(np.median(cut))


def true_peak(x):
    return max(np.max(np.abs(resample_poly(x[:, s], 4, 1))) for s in range(2))


def whole_loudness(x):
    """LUFS of the whole film, with the gates of the broadcast rule."""
    y = sum(sosfilt(EAR, x[:, s]) ** 2 for s in range(2))
    n, hop = count(0.4), count(0.1)
    c = np.cumsum(np.concatenate([[0], y]))
    p = (c[n::hop][: (len(y) - n) // hop] - c[:-n:hop][: (len(y) - n) // hop]) / n
    lv = -0.691 + 10 * np.log10(p + 1e-12)
    g = p[lv > -70]
    lim = -0.691 + 10 * np.log10(g.mean()) - 10
    return -0.691 + 10 * np.log10(p[lv > max(-70, lim)].mean())


def rows_together(names, extra=()):
    rows, halls, punch = {}, {}, []
    long = count(N / FPS) + SR * 6
    tapes = [np.load(f"{OUT}/{n}.npz") for n in names]
    for z in tapes:
        first = min([float(p[0]) for p in z["punch"]], default=None) if len(z["punch"]) else None
        if first is not None and "hits" in rows:
            i = int(first / FPS * SR)
            for x in (rows["hits"], halls["hits"]):
                m = count(0.015)
                x[i : i + m] *= np.linspace(1, 0.16, m)[:, None]
                x[i + m :] *= 0.16
        for k in z.files:
            if k.endswith(".at"):
                n = k[:-3]
                rows.setdefault(n, np.zeros((long, 2)))
                halls.setdefault(n, np.zeros((long, 2)))
                a = int(z[k])
                d, w = z[n + ".dry"], z[n + ".wet"]
                rows[n][a : a + len(d)] += d
                halls[n][a : a + len(w)] += w
        punch += [tuple(p) for p in z["punch"]] if len(z["punch"]) else []
    for tape in extra:
        for n in tape.rows:
            rows.setdefault(n, np.zeros((long, 2)))
            halls.setdefault(n, np.zeros((long, 2)))
            rows[n] += tape.rows[n]
            halls[n] += tape.halls[n]
        punch += tape.punch
    return rows, halls, punch


def gate(n, pad=0):
    """1 where sound is allowed, 0 in the silences. The hall is cut as well: that is what makes a silence real."""
    g = np.ones(n)
    for a, b, f in SILENT:
        i, j, m = int(a / FPS * SR), int(b / FPS * SR), count(f)
        g[max(0, i - m) : i] = np.minimum(g[max(0, i - m) : i], np.linspace(1, 0, m)[-min(m, i) :] ** 1.5)
        g[i:j] = 0
    return g


def together(names=None, extra=(), only=None, say=True):
    names = [] if names == ["none"] else names or [p.__name__ for p in M.PARTS]
    rows, halls, punch = rows_together(names, extra)
    n = count(N / FPS)
    quiet = gate(n)
    # the hall answers only to what came after the last silence
    t = np.arange(n) / SR
    back = np.zeros(n)
    for at, hard in punch:
        i = int(at / FPS * SR)
        m = min(n - i, count(1.0))
        if m > 0 and i >= 0:
            back[i : i + m] = np.maximum(back[i : i + m], hard * np.exp(-np.arange(m) / SR / 0.17) * np.minimum(1, np.arange(m) / 90))
    # a tiny breath before the great ones: 60 ms in which nearly everything stops
    breath = np.ones(n)
    for at, hard in punch:
        if hard >= 0.8:
            i, m = int(at / FPS * SR), count(0.065 if hard >= 0.98 else 0.045)
            if i > m:
                w = 1 - (0.75 if hard >= 0.98 else 0.5) * np.minimum(1, np.arange(m) / count(0.014))
                breath[i - m : i] = np.minimum(breath[i - m : i], w)
    arc = 10 ** (np.interp(t * FPS / BEAT, [b for b, _ in ARC], [d for _, d in ARC]) / 20)
    total = np.zeros((n, 2))
    shares = {}
    cuts = [0] + sorted({int(b / FPS * SR) for _, b, _ in SILENT if b < N}) + [n]
    for k in rows:
        if only and k not in only:
            continue
        life, bright, pre, loud = HALL[k]
        wet = np.zeros((n, 2))
        for a, b in zip(cuts, cuts[1:]):
            for side in range(2):
                wet[a:b, side] += fftconvolve(halls[k][a:b, side], room_shape(life, bright, 60 + side, pre))[: b - a]
        x = (rows[k][:n] + wet * loud) * 10 ** (LEVEL[k] / 20)
        x = both(x, lambda c: high(c, {"hits": 26, "low": 30, "horns": 28, "drums": 38}.get(k, 90)))
        x *= (1 - STEPS_BACK.get(k, 0) * back)[:, None]
        x *= (quiet * breath * (arc if k not in ("game", "film") else 1))[:, None]
        shares[k] = x
        total += x
    return total, shares


def make_room(music, fx, most=7.0, edges=(150, 600, 2400)):
    """Where an effect speaks, the music steps back, only in the same band and only for that moment."""
    n = len(music)
    f = np.fft.rfftfreq(n, 1 / SR)
    lf = np.log2(np.maximum(f, 1))
    step = [np.clip((lf - math.log2(e)) * 2 + 0.5, 0, 1) for e in edges]  # half an octave of crossing
    masks = [1 - step[0], step[0] - step[1], step[1] - step[2], step[2]]
    M_, F_ = np.fft.rfft(music, axis=0), np.fft.rfft(fx, axis=0)
    out = np.zeros_like(music)
    took = []
    up, down = 1 - math.exp(-1 / (0.006 * SR)), 1 - math.exp(-1 / (0.14 * SR))
    for k, m in enumerate(masks):
        a, b = np.fft.irfft(M_ * m[:, None], n, axis=0), np.fft.irfft(F_ * m[:, None], n, axis=0)
        r = 10 * np.log10((_follow((b**2).mean(1), up, down) + 1e-9) / (_follow((a**2).mean(1), up, down) + 1e-7))
        cut = (most if k else most * 0.4) / (1 + np.exp(-(r + 3) / 2.2))
        out += a * 10 ** (-cut / 20)[:, None]
        took.append(float(np.percentile(cut, 90)))
    return out, took


def hold(fx, music, over=0.0, floor=-15.0, ratio=4.0):
    """The effects may lead for a moment, but the orchestra stays the ground: a hand on their fader, measured against the music."""
    ear = lambda x: (both(x, lambda c: sosfilt(EAR, c)) ** 2).sum(1)
    a = 10 * np.log10(_follow(ear(fx), 1 - math.exp(-1 / (0.02 * SR)), 1 - math.exp(-1 / (0.18 * SR))) + 1e-9)
    b = 10 * np.log10(_follow(ear(music), 1 - math.exp(-1 / (0.03 * SR)), 1 - math.exp(-1 / (0.5 * SR))) + 1e-9)
    ex = np.maximum(0, a - np.maximum(b, floor) - over)
    return fx * 10 ** (-ex * (1 - 1 / ratio) / 20)[:, None], float(np.percentile(ex, 90))


def master(total, goal=-14.0, top=-1.2, want=(-9.2, -4.7, -4.3, -9.6, -17.6)):
    quiet = gate(len(total))
    x = balanced(total, want, 5.0)
    x *= 10 ** ((-15 - whole_loudness(x)) / 20)
    x, most, mid = glue(x)
    for _ in range(4):
        x *= 10 ** ((goal - whole_loudness(x)) / 20)
        x = np.tanh(x / 1.25) * 1.25 if np.abs(x).max() > 1.1 else x
        peak = np.max(np.abs(x), 1)
        lim = 10 ** (top / 20)
        g = _limit(peak, lim, 160, 0.00035) / np.maximum(peak, 1e-9)
        x = np.where(peak[:, None] > 1e-6, x * np.minimum(g, 1)[:, None], x)
    print(f"limiter: at most {-20 * math.log10(max(1e-6, np.min(g))):.1f} dB in the last round, more than 3 dB for {100 * np.mean(g < 0.708):.1f} % of the film")
    tp = true_peak(x)
    if tp > 10 ** (-1 / 20):
        x *= 10 ** (-1.02 / 20) / tp
    return x * quiet[:, None], most, mid


def write(y, wav, film=None, out=None):
    raw = (np.clip(y, -1, 1) * 8388607).astype("<i4")
    b = raw.reshape(-1).view(np.uint8).reshape(-1, 4)[:, :3].tobytes()
    subprocess.run(["ffmpeg", "-v", "error", "-y", "-f", "s24le", "-ar", str(SR), "-ac", "2", "-i", "-", "-ar", "48000", "-c:a", "pcm_s24le", "-map_metadata", "-1", wav], input=b, check=True)
    if film:
        subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", film, "-i", wav, "-map", "0:v:0", "-map", "1:a:0", "-c:v", "copy", "-c:a", "aac", "-b:a", "320k", "-movflags", "+faststart", "-map_metadata", "-1", out], check=True)


if __name__ == "__main__":
    what = sys.argv[1]
    if what == "parts":
        names = sys.argv[2:] or [p.__name__ for p in M.PARTS]
        with ProcessPoolExecutor(4) as pool:
            for n, k, s in pool.map(play_part, sorted(names, key=lambda n: n not in ("ultimates", "fight", "forge", "devil", "lands"))):
                print(f"{n}: {k} different notes, {s:.0f} s")
    else:
        t0 = time.time()
        import trailerfx
        music, _ = together()
        fx = sum(together(["none"], [t])[0] for t in trailerfx.tapes(music))
        fx, held = hold(fx, music)
        parted, took = make_room(music, fx, 4.5)
        y, most, mid = master(parted + fx)
        print(f"{len(y) / SR:.2f} s, {whole_loudness(y):.1f} LUFS, true peak {20 * math.log10(true_peak(y)):.1f} dB, fader at most {most:.1f} dB down, effects held {held:.1f}, music steps back (low to high) {' '.join(f'{v:.1f}' for v in took)} dB, {time.time() - t0:.0f} s")
        np.save(f"{OUT}/master.npy", y.astype(np.float32))
        np.savez(f"{OUT}/two.npz", music=parted.astype(np.float32), fx=fx.astype(np.float32))
        write(y, sys.argv[2], *(sys.argv[3:5] if len(sys.argv) > 4 else ()))
