"""Lays the game's own sounds under a film of the summon, cut out of the very files that are uploaded to Roblox.
  python3 tools/library/mix.py list.txt film.mp4 out.mp4 [folder with the .ogg files]
list.txt comes from tools/library/play (plan key "sounds"). One event per line, fields parted by tabs:
  second  name  [volume] [pitch] [seconds]      a sound; seconds only for the ones that go on
  second  level:name  volume  [pitch]           Sound.level
  second  stop:name                             Sound.stop
  second  hush  seconds                         Sound.hush
  second  duck  seconds                         Sound.duck
  second  music:name                            Sound.music
Volumes and fades are the ones of src/client/Controllers/Sound.luau."""
import os
import re
import subprocess
import sys

import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
SR, GRID, FADE = 44100, 200, 0.9
LOUD, SONG = 0.66, 0.75 * 1.25
CLIMB = [1, 9 / 8, 5 / 4, 4 / 3, 3 / 2, 5 / 3, 15 / 8, 2]

text = open(f"{ROOT}/src/shared/Content/Sounds.luau").read()
sounds, songs, words, late = {}, {}, {}, {}
for m in re.finditer(r'^\s*(?:\["([\w.]+)"\]|(\w+)) = \{ file = "([\w-]+)", cuts = \{ (.*?) \} \}?(.*)$', text, re.M):
    more = m[5]
    sounds[m[1] or m[2]] = {
        "file": m[3], "cuts": [(float(a), float(b)) for a, b in re.findall(r"\{ ([\d.]+), ([\d.]+) \}", "{ " + m[4].lstrip("{ ") + " }" if not m[4].startswith("{") else m[4] + " }")],
        "volume": float((re.search(r"volume = ([\d.]+)", more) or [0, 1])[1]), "long": "long = true" in more, "climb": "climb = true" in more, "tune": "tune = true" in more,
    }
for m in re.finditer(r'^\s*(\w+) = \{ file = "(bpn-music-\d+)", volume = ([\d.]+), place = \w+, layers = \{ (.*?) \} \}?', text, re.M):
    songs[m[1]] = {"file": m[2], "volume": float(m[3]), "layers": {k: (float(a), float(b)) for k, a, b in re.findall(r"(\w+) = \{ ([\d.]+), ([\d.]+) \}", m[4] + " }")}}
part = text[text.index("\twords = {"):]
for m in re.finditer(r'^\s*(?:\["([\w.]+)"\]|(\w+)) = "([\w.]+)",$', part[: part.index("\n\t}")], re.M):
    words[m[1] or m[2]] = m[3]
if "\tlate = {" in text:
    part = text[text.index("\tlate = {"):]
    for m in re.finditer(r'^\s*(?:\["([\w.]+)"\]|(\w+)) = \{ ([\d., ]+) \},$', part[: part.index("\n\t}")], re.M):
        late[m[1] or m[2]] = [float(v) for v in m[3].split(",") if v.strip()]


def find(name):  # the same way as Sound.find in the game
    if name in sounds:
        return name, 1, 1
    m = re.match(r"^(\w+)\.([A-Za-z]+)\d*\.?([A-Za-z]*)", name)
    same = m and (words.get(name) or words.get(m[2].lower()))
    if same:
        own = 0
        for ch in m[1]:
            own = (own * 31 + ord(ch)) % 997
        return same, (0.86 + 0.28 * own / 996) * (0.8 if m[3] == "big" else 1), 1
    return words.get(name), 1, 0.55


files = {}


def cut(folder, file, a, b, channels):
    if file not in files:
        raw = subprocess.run(["ffmpeg", "-v", "error", "-i", f"{folder}/{file}.ogg", "-f", "f32le", "-ac", str(channels), "-ar", str(SR), "-"], capture_output=True, check=True).stdout
        x = np.frombuffer(raw, "<f4")
        files[file] = x if channels == 1 else x.reshape(-1, channels)
    return files[file][int(a * SR) : int(b * SR)].astype(float)


def rows_of(path):
    out = []
    for line in open(path):
        f = line.rstrip("\n").split("\t")
        if len(f) >= 2 and f[0].strip():
            out.append((float(f[0]), f[1].strip(), [float(v) if re.fullmatch(r"-?[\d.]+", v) else v for v in f[2:] if v != ""]))
    return sorted(out, key=lambda a: a[0])


def run_after(goal, rate, start):
    out, v, k = np.empty(len(goal)), start, 1 - np.exp(-rate / GRID)
    for i, g in enumerate(goal):
        v += (g - v) * k
        out[i] = v
    return out


def mix(rows, long, folder, seed=5):
    r = np.random.default_rng(seed)
    n, m = int(long * SR), int(long * GRID) + 2
    fx, music = np.zeros((n + SR * 8, 2)), np.zeros((n, 2))
    hushes = [(t, a[0]) for t, k, a in rows if k == "hush"]
    ducks = [(t, a[0]) for t, k, a in rows if k == "duck"]
    last, climbs, before, missing = {}, {}, {}, set()
    for t, name, a in rows:
        if t < 0 or t >= long or name in ("hush", "duck", "end") or name.startswith(("level:", "stop:", "music:")):
            continue
        real, pitch, vol = find(name)
        if not real or real not in sounds:
            missing.add(name)
            continue
        e = sounds[real]
        vol *= (a[0] if len(a) > 0 else 1) * e["volume"]
        pitch *= a[1] if len(a) > 1 else 1
        since = t - last.get(name, -9)
        last[name] = t
        if e["climb"]:
            climbs[name] = min(climbs.get(name, 0) + 1, 8) if since < 0.6 else 1
            pitch *= CLIMB[climbs[name] - 1]
        elif not e["tune"]:
            pitch *= 1 + r.uniform(-0.05, 0.05)
        take = r.integers(len(e["cuts"]))
        if len(e["cuts"]) > 1 and take == before.get(name):
            take = (take + 1) % len(e["cuts"])
        before[name] = take
        begin, finish = e["cuts"][take]
        if real == name and name in late:
            begin += late[name][take] if take < len(late[name]) else 0
        x = cut(folder, e["file"], begin, finish, 1)
        stop = min([h for h, _ in hushes if h > t] + [s for s, k, _ in rows if k == "stop:" + name and s > t] + [long + 7])
        i = int(t * SR)
        if e["long"]:
            over = min(t + (a[2] if len(a) > 2 else long), long)
            until = min(stop, over)
            steps = int((until - t) * GRID) + 2
            told = [(s, v) for s, k, v in rows if k == "level:" + name and s < until and not any(h < s for h, _ in hushes if h > t)]
            at = t + np.arange(steps) / GRID
            loud, high = np.ones(steps), np.ones(steps)
            old = [v for s, v in told if s <= t and s > max([h for h, _ in hushes if h <= t] + [-1])]
            first = old[-1] if old else [1]
            loud[:], high[:] = first[0], first[1] if len(first) > 1 else 1
            for s, v in told:
                if s > t:
                    loud[at >= s] = v[0]
                    high[at >= s] = v[1] if len(v) > 1 else 1
            loud, high = run_after(loud, 12, loud[0]), run_after(high, 12, high[0])
            fine = np.arange(int((until - t) * SR)) / SR * GRID
            where = np.cumsum(np.interp(fine, np.arange(steps), high) * pitch) % (len(x) - 1)
            env = np.interp(fine, np.arange(steps), loud) * np.clip((over - t - fine / GRID) / FADE, 0, 1)
            x = np.interp(where, np.arange(len(x)), x) * env
        else:
            x = np.interp(np.arange(0, len(x), pitch), np.arange(len(x)), x)
            x = x[: max(0, int((stop - t) * SR))]
        if stop < long and len(x) > 200 and t + len(x) / SR > stop - 0.01:
            x[-200:] *= np.linspace(1, 0, 200)
        x = x[: len(fx) - i] * LOUD * vol
        pan = 0 if e["long"] else r.uniform(-0.12, 0.12)
        fx[i : i + len(x), 0] += x * np.sqrt((1 - pan) / 2) * 1.3
        fx[i : i + len(x), 1] += x * np.sqrt((1 + pan) / 2) * 1.3
    quiet, still, q, s = np.ones(m), np.ones(m), 1.0, 1.0
    for i in range(m):
        t = i / GRID
        goal = 0.55 if any(a <= t < a + b for a, b in ducks) else 1
        q += (goal - q) * (1 - np.exp(-(14 if goal < q else 2.5) / GRID))
        s = max(0, s - 40 / GRID) if any(a <= t < a + b for a, b in hushes) else min(1, s + 1.6 / GRID)
        quiet[i], still[i] = q, s
    told = [(t, k[6:]) for t, k, _ in rows if k.startswith("music:")]
    for song in {k for _, k in told}:
        if song not in songs:
            if song not in ("nil", "none"):
                missing.add("music:" + song)
            continue
        x = cut(folder, songs[song]["file"], *songs[song]["layers"]["calm"], 2)
        g, v = np.zeros(m), 0.0
        for i in range(m):
            on = [z for z in told if z[0] <= i / GRID]
            v += np.clip((1 if on and on[-1][1] == song else 0) - v, -1 / GRID / FADE, 1 / GRID / FADE)
            g[i] = v
        env = np.interp(np.arange(n) / SR * GRID, np.arange(m), g * quiet * still)
        music += x[np.arange(n) % len(x)] * env[:, None] * songs[song]["volume"] * SONG
    total = fx[:n] + music
    db = lambda v: 20 * np.log10(np.sqrt((v**2).mean()) + 1e-9)
    print(f"mix {db(total):.1f} dB, sounds {db(fx[:n]):.1f}, music {db(music):.1f}, peak {np.abs(total).max():.2f}, over full scale {(np.abs(total) > 1).mean() * 100:.3f} %")
    print("each second, sounds/music:", " ".join(f"{db(fx[k * SR:(k + 1) * SR]):.0f}/{db(music[k * SR:(k + 1) * SR]):.0f}" for k in range(int(long))))
    if missing:
        print("NO SOUND FOR", ", ".join(sorted(missing)))
    end = np.minimum(1, (n - np.arange(n)) / SR / 0.5)[:, None]
    return np.tanh(total * 1.05) * end


if __name__ == "__main__":
    listing, film, out = sys.argv[1:4]
    folder = sys.argv[4] if len(sys.argv) > 4 else f"{ROOT}/sounds/upload"
    long = float(subprocess.run(["ffprobe", "-v", "error", "-show_entries", "format=duration", "-of", "csv=p=0", film], capture_output=True, text=True, check=True).stdout)
    y = mix(rows_of(listing), long, folder)
    raw = (np.clip(y, -1, 1) * 32767).astype("<i2").tobytes()
    subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", film, "-f", "s16le", "-ar", str(SR), "-ac", "2", "-i", "-", "-map", "0:v:0", "-map", "1:a:0", "-c:v", "copy", "-c:a", "aac", "-b:a", "192k", "-movflags", "+faststart", "-map_metadata", "-1", out], input=raw, check=True)
