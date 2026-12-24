"""Puts the game's own sounds and music under a film.
filmmix.py film.mp4 names.txt out.mp4 song barAt [moods]
names.txt: seconds, tab, name. barAt: film second that should be the start of a song's part, "second:bar".
moods: "0 calm,1.5 fight,9 low,13.2 boss" low = music steps back until the next word."""
import json, re, subprocess, sys
import numpy as np
import render
from dsp import SR
from words import LENT, WORDS

LOUD, AIR, MUSIC = 0.66, 0.75, 0.75 * 1.25  # as in Controllers/Sound.luau
CLIMB = [1, 9 / 8, 5 / 4, 4 / 3, 3 / 2, 5 / 3, 15 / 8, 2]
LAYERS = {"calm": {"calm": 1}, "fight": {"calm": 0.75, "fight": 1}, "boss": {"calm": 0.5, "fight": 1, "boss": 1}}
words = {w: n for n, line in WORDS.items() for w in line.split()}
entries = render.names()

def find(name):  # the same way as Controllers/Sound.luau
    if name in entries: return name, 1, 1
    if name in LENT: return LENT[name][0], LENT[name][1].get("pitch", 1), LENT[name][1].get("volume", 1)
    m = re.match(r"^(\w+)\.([A-Za-z]+)\d*\.?([A-Za-z]*)", name)
    same = m and (words.get(name) or words.get(m[2].lower()))
    if same:
        own = 0
        for ch in m[1]: own = (own * 31 + ord(ch)) % 997
        return same, (0.86 + 0.28 * own / 996) * (0.8 if m[3] == "big" else 1), 1
    return words.get(name), 1, 0.55

def length(film):
    return float(subprocess.run(["ffprobe", "-v", "error", "-show_entries", "format=duration", "-of", "csv=p=0", film], capture_output=True, text=True).stdout)

def mix(rows, long, song, bar, moods, place, seed=3):
    r = np.random.default_rng(seed)
    n = int(long * SR)
    fx, music, air = np.zeros((n + SR * 6, 2)), np.zeros((n, 2)), np.zeros((n, 2))
    last, climbs = {}, {}
    for t, name in rows:
        name, _, times = name.partition("*")  # "ground.fire*1.5" = that much louder
        real, pitch, vol = find(name)
        vol *= float(times or 1)
        if not real: print("NO SOUND FOR", name); continue
        e = entries[real]; play = e["play"]
        since = t - last.get(name, -9); last[name] = t
        if play.get("climb"):
            climbs[name] = min(climbs.get(name, 0) + 1, 8) if since < 0.6 else 1; pitch *= CLIMB[climbs[name] - 1]
        elif not play.get("tune"): pitch *= 1 + r.uniform(-0.05, 0.05)
        x = np.load(f"out/takes/{real}.{r.integers(e['takes'])}.npy").astype(float)
        i = int(t * SR)
        if play.get("long"):
            m = n - i; at = (np.arange(m) * pitch) % (len(x) - 1); x = np.interp(at, np.arange(len(x)), x)
            env = np.minimum(1, np.arange(m) / SR / 0.6) * np.minimum(1, (m - np.arange(m)) / SR / 1.2); x = x * env
        else: x = np.interp(np.arange(0, len(x), pitch), np.arange(len(x)), x)
        x = x[: len(fx) - i] * LOUD * vol * play.get("volume", 1)
        pan = r.uniform(-0.22, 0.22) if not play.get("long") else 0
        fx[i : i + len(x), 0] += x * np.sqrt((1 - pan) / 2) * 1.3
        fx[i : i + len(x), 1] += x * np.sqrt((1 + pan) / 2) * 1.3
    grid = 200; m = int(long * grid)
    goal, low, k, mood, quiet = {}, np.ones(m), 0, "calm", False
    g = {l: np.zeros(m) for l in ("calm", "fight", "boss")}; level = {l: 0.0 for l in g}; duck = 1.0
    for i in range(m):
        t = i / grid
        while k < len(moods) and moods[k][0] <= t:
            if moods[k][1] == "low": quiet = True
            else: mood, quiet = moods[k][1], False
            k += 1
        for l in g:
            level[l] += np.clip(LAYERS[mood].get(l, 0) - level[l], -1 / grid / 0.9, 1 / grid / 0.9); g[l][i] = level[l]
        duck += ((0.55 if quiet else 1) - duck) * (1 - np.exp(-(14 if quiet else 2.5) / grid)); low[i] = duck
    at0 = int((bar[1] * bar[2] - bar[0]) * SR)
    for l in g:
        x = np.load(f"out/music/{song}.{l}.npy").astype(float)
        env = np.interp(np.arange(n), np.arange(m) * SR / grid, g[l] * low)
        music += x[(np.arange(n) + at0) % len(x)] * env[:, None] * 0.5 * MUSIC
    x = np.load(f"out/places/{place}.npy").astype(float); air += x[np.arange(n) % len(x)] * AIR
    total = fx[:n] + music + air
    end = np.minimum(1, (n - np.arange(n)) / SR / 0.8)[:, None]; start = np.minimum(1, np.arange(n) / SR / 0.15)[:, None]
    db = lambda v: 20 * np.log10(np.sqrt((v**2).mean()) + 1e-9)
    print(f"mix {db(total):.1f} dB, sounds {db(fx[:n]):.1f}, music {db(music):.1f}, peak {np.abs(total).max():.2f}, over full scale {(np.abs(total) > 1).mean() * 100:.3f} %")
    print("each second, sounds/music:", " ".join(f"{db(fx[s * SR:(s + 1) * SR]):.0f}/{db(music[s * SR:(s + 1) * SR]):.0f}" for s in range(int(long))))
    return np.tanh(total * 1.05) * end * start

def write(film, y, out):
    raw = (np.clip(y, -1, 1) * 32767).astype("<i2").tobytes()
    subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", film, "-f", "s16le", "-ar", str(SR), "-ac", "2", "-i", "-", "-map", "0:v:0", "-map", "1:a:0", "-c:v", "copy", "-c:a", "aac", "-b:a", "192k", "-movflags", "+faststart", out], input=raw, check=True)

def rows_of(path): return [(float(a), b) for a, b in (l.rstrip("\n").split("\t") for l in open(path) if l.strip())]

if __name__ == "__main__":
    film, names, out, song, at, moods = sys.argv[1:7]
    second, bar = at.split(":")
    moods = [(float(p.split()[0]), p.split()[1]) for p in moods.split(",")]
    y = mix(rows_of(names), length(film), song, (float(second), float(bar), 4 * 60 / 144), moods, "chimewick")
    write(film, y, out)
