"""Lays our sounds along a list of moments, the way Controllers/Sound.luau would play them, with levels and silence.
scoremix.py list.txt out.mp3 [film.mp4 out.mp4 [place]]      place: the background life under it, like chimewick
Each line, fields parted by tabs:
  second  name  [volume] [pitch] [seconds]      a sound; seconds only for the ones that go on
  second  level:name  volume  [pitch]           Sound.level
  second  stop:name                             Sound.stop
  second  hush  seconds                         Sound.hush
  second  duck  seconds [level]                 Sound.duck. level: how much of the music is left (0.55 in the game)
  second  music:name  [mood] [start] [now]      Sound.music. start: second of the song at the beginning of the film, so that a
                                                bar falls on a blow, a new one counts from there on. now: it is there at once, for the blow after a silence
  0       gain  factor                          louder or softer as a whole, to meet -14 LUFS
  second  end                                   how long the whole thing is, if there is no film"""
import subprocess
import sys

import numpy as np

from dsp import SR
from filmmix import AIR, CLIMB, LAYERS, LOUD, MUSIC, entries, find, length

GRID = 200  # steps a second for everything that changes slowly
FADE = 0.9


def rows_of(path):
    out = []
    for line in open(path):
        f = line.rstrip("\n").split("\t")
        if len(f) >= 2 and f[0].strip():
            out.append((float(f[0]), f[1].strip(), [float(v) if v.replace(".", "", 1).lstrip("-").isdigit() else v for v in f[2:] if v != ""]))
    return sorted(out, key=lambda a: a[0])


def near(goal, rate, start):
    """A value that runs after its goal, as in the game's frame loop."""
    out, v, k = np.empty(len(goal)), start, 1 - np.exp(-rate / GRID)
    for i, g in enumerate(goal):
        v += (g - v) * k
        out[i] = v
    return out


def mix(rows, long, seed=5, place=None):
    r = np.random.default_rng(seed)
    n, m = int(long * SR), int(long * GRID) + 2
    fx, music = np.zeros((n + SR * 8, 2)), np.zeros((n, 2))
    hushes = [(t, a[0]) for t, name, a in rows if name == "hush"]
    ducks = [(t, a[0], a[1] if len(a) > 1 else 0.55) for t, name, a in rows if name == "duck"]
    last, climbs, before, busy = {}, {}, {}, {}
    for t, name, a in rows:
        if name in ("hush", "duck", "end", "gain") or name.startswith(("level:", "stop:", "music:")):
            continue
        real, pitch, vol = find(name)
        if not real:
            print("NO SOUND FOR", name)
            continue
        vol *= a[0] if len(a) > 0 else 1
        pitch *= a[1] if len(a) > 1 else 1
        e = entries[real]
        play = e["play"]
        since = t - last.get(name, -9)
        last[name] = t
        if play.get("climb"):
            climbs[name] = min(climbs.get(name, 0) + 1, 8) if since < 0.6 else 1
            pitch *= CLIMB[climbs[name] - 1]
        elif not play.get("tune"):
            pitch *= 1 + r.uniform(-0.05, 0.05)
        take = r.integers(e["takes"])
        if e["takes"] > 1 and take == before.get(name):
            take = (take + 1) % e["takes"]
        before[name] = take
        x = np.load(f"out/takes/{real}.{take}.npy").astype(float)
        cut = min([h for h, _ in hushes if h > t] + [s for s, k, _ in rows if k == "stop:" + name and s > t] + [long + 7])
        i = int(t * SR)
        if play.get("most") and not play.get("long"):  # as in the game: no more than this many of one name at once
            ends = [b for b in busy.get(name, []) if b > t]
            busy[name] = ends
            if len(ends) >= play["most"]:
                continue
            ends.append(min(cut, t + len(x) / SR / pitch))
        if play.get("long"):
            stop = min(cut, t + (a[2] if len(a) > 2 else long), long)
            steps = int((stop - t) * GRID) + 2
            told = [(s, v) for s, k, v in rows if k == "level:" + name and s < stop and not any(h < s for h, _ in hushes if h > t)]
            at = t + np.arange(steps) / GRID
            loud, high = np.ones(steps), np.ones(steps)
            old = [v for s, v in told if s <= t and s > max([h for h, _ in hushes if h <= t] + [-1])]
            first = old[-1] if old else [1]
            loud[:], high[:] = first[0], first[1] if len(first) > 1 else 1
            for s, v in told:
                if s > t:
                    loud[at >= s] = v[0]
                    high[at >= s] = v[1] if len(v) > 1 else 1
            loud, high = near(loud, 12, loud[0]), near(high, 12, high[0])
            size = int((stop - t) * SR)
            fine = np.arange(size) / SR * GRID
            speed = np.interp(fine, np.arange(steps), high) * pitch
            where = np.cumsum(speed) % (len(x) - 1)
            end = min(t + (a[2] if len(a) > 2 else long), long)
            env = np.interp(fine, np.arange(steps), loud) * np.clip((end - t - np.arange(size) / SR) / FADE, 0, 1)
            x = np.interp(where, np.arange(len(x)), x) * env
        else:
            x = np.interp(np.arange(0, len(x), pitch), np.arange(len(x)), x)
            x = x[: max(0, int((cut - t) * SR))]
        if cut < long and len(x) > 200 and t + len(x) / SR > cut - 0.01:
            x[-200:] *= np.linspace(1, 0, 200)
        x = x[: len(fx) - i] * LOUD * vol * play.get("volume", 1)
        pan = r.uniform(-0.2, 0.2) if not play.get("long") and e["loud"] < -13 else 0
        fx[i : i + len(x), 0] += x * np.sqrt((1 - pan) / 2) * 1.3
        fx[i : i + len(x), 1] += x * np.sqrt((1 + pan) / 2) * 1.3
    songs = [(t, k[6:], (a[0] if a else "calm")) for t, k, a in rows if k.startswith("music:")]
    starts = [(t, k[6:], a[1]) for t, k, a in rows if k.startswith("music:") and len(a) > 1 and a[1] != "now"]
    at_once = [t for t, k, a in rows if k.startswith("music:") and "now" in a]
    now = np.arange(m) / GRID
    quiet, still, q, s = np.ones(m), np.ones(m), 1.0, 1.0
    for i, t in enumerate(now):
        if any(t - 1 / GRID < b <= t for b in at_once):
            q = s = 1
        goal = min([c for a, b, c in ducks if a <= t < a + b] + [1])
        q += (goal - q) * (1 - np.exp(-(14 if goal < q else 2.5) / GRID))
        s = max(0, s - 40 / GRID) if any(a <= t < a + b for a, b in hushes) else min(1, s + 1.6 / GRID)
        quiet[i], still[i] = q, s
    for song in {k for _, k, _ in songs}:
        for layer in ("calm", "fight", "boss"):
            try:
                x = np.load(f"out/music/{song}.{layer}.npy").astype(float)
            except FileNotFoundError:
                continue
            g, v = np.zeros(m), 0.0
            for i, t in enumerate(now):
                on = [z for z in songs if z[0] <= t]
                goal = LAYERS[on[-1][2]].get(layer, 0) if on and on[-1][1] == song else 0
                v = goal if any(t - 1 / GRID < b <= t for b in at_once) else v + np.clip(goal - v, -1 / GRID / FADE, 1 / GRID / FADE)
                g[i] = v
            if g.any():
                env = np.interp(np.arange(n) / SR * GRID, np.arange(m), g * quiet * still)
                shift = np.zeros(n, dtype=np.int64)
                for t, k, start in starts:
                    if k == song:
                        shift[0 if shift.max() == 0 and t < 0.01 else int(t * SR) :] = int(start * SR)
                music += x[(np.arange(n) + shift) % len(x)] * env[:, None] * 0.5 * MUSIC
    for _, name, a in rows:
        if name == "gain":
            fx, music = fx * a[0], music * a[0]
    total = fx[:n] + music
    if place:
        x = np.load(f"out/places/{place}.npy").astype(float)
        total += x[np.arange(n) % len(x)] * AIR * np.interp(np.arange(n) / SR * GRID, np.arange(m), still)[:, None]
    db = lambda v: 20 * np.log10(np.sqrt((v**2).mean()) + 1e-9)
    print(f"mix {db(total):.1f} dB, sounds {db(fx[:n]):.1f}, music {db(music):.1f}, peak {np.abs(total).max():.2f}, over full scale {(np.abs(total) > 1).mean() * 100:.3f} %")
    print("each second, sounds/music:", " ".join(f"{db(fx[k * SR:(k + 1) * SR]):.0f}/{db(music[k * SR:(k + 1) * SR]):.0f}" for k in range(int(long))))
    end = np.minimum(1, (n - np.arange(n)) / SR / 0.8)[:, None]
    return np.tanh(total * 1.05) * end


def write(y, out, film=None):
    raw = (np.clip(y, -1, 1) * 32767).astype("<i2").tobytes()
    sound = ["-f", "s16le", "-ar", str(SR), "-ac", "2", "-i", "-"]
    if film:
        cmd = ["-i", film] + sound + ["-map", "0:v:0", "-map", "1:a:0", "-c:v", "copy", "-c:a", "aac", "-b:a", "192k", "-movflags", "+faststart"]
    else:
        cmd = sound + ["-c:a", "libmp3lame", "-b:a", "192k"]
    subprocess.run(["ffmpeg", "-v", "error", "-y"] + cmd + ["-map_metadata", "-1", out], input=raw, check=True)


if __name__ == "__main__":
    rows = rows_of(sys.argv[1])
    film = sys.argv[3] if len(sys.argv) > 4 else None
    ends = [t for t, k, _ in rows if k == "end"]
    y = mix(rows, length(film) if film else ends[0], place=sys.argv[5] if len(sys.argv) > 5 else None)
    write(y, sys.argv[4] if film else sys.argv[2], film)
