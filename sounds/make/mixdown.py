"""Plays the sound log of a test fight the way the game would, so the whole mix can be measured and heard before any upload.
mixdown.py log.tsv out.ogg [start] [length]"""
import json
import os
import re
import subprocess
import sys

import numpy as np

import render
from dsp import SR, high, loudness, phone
from words import WORDS

LOUD, AIR, MUSIC, FADE = 0.7, 0.75, 0.75, 0.9
CLIMB = [1, 9 / 8, 5 / 4, 4 / 3, 3 / 2, 5 / 3, 15 / 8, 2]
LAYERS = {"calm": {"calm": 1}, "fight": {"calm": 0.75, "fight": 1}, "boss": {"calm": 0.5, "fight": 1, "boss": 1}}


def main(log, out, start=0.0, length=60.0):
    r = np.random.default_rng(3)
    entries = render.names()
    words = {w: n for n, line in WORDS.items() for w in line.split()}
    n = int(length * SR)
    fx, music, air = np.zeros((n + SR * 4, 2)), np.zeros((n, 2)), np.zeros((n, 2))
    last, climbs, moods, played = {}, {}, [], 0
    for line in open(log):
        p = line.rstrip("\n").split("\t")
        t = float(p[0]) - start
        if p[1] == "#music":
            moods.append((t, p[2], p[3]))
            continue
        if not 0 <= t < length:
            continue
        name, vol, pitch, step, heavy, far = p[1], float(p[2]), float(p[3]), int(float(p[4])), p[5] == "true", float(p[6])
        real = name
        if name not in entries:
            m = re.match(r"^(\w+)\.([A-Za-z]+)\d*\.?([A-Za-z]*)$", name)
            if m and m[2].lower() in words:
                own = 0
                for ch in m[1]:
                    own = (own * 31 + ord(ch)) % 997
                real, pitch = words[m[2].lower()], pitch * (0.86 + 0.28 * own / 996) * (0.8 if m[3] == "big" else 1)
            elif name in words:
                real, vol = words[name], vol * 0.55
            else:
                print("unknown", name)
                continue
        e = entries[real]
        since = t - last.get(name, -9)
        last[name] = t
        if e["play"].get("climb"):
            climbs[name] = min(climbs.get(name, 0) + 1, 8) if since < 0.6 else 1
            pitch *= CLIMB[climbs[name] - 1]
        elif not e["play"].get("tune"):
            pitch *= 1 + r.uniform(-0.06, 0.06)
        if heavy or step == 3:
            pitch *= 0.75 if e["play"].get("tune") else 0.86
            vol *= 1.25
        elif step == 2:
            pitch *= 9 / 8
            vol *= 1.1
        x = np.load(f"out/takes/{real}.{r.integers(e['takes'])}.npy").astype(float)
        x = np.interp(np.arange(0, len(x), pitch), np.arange(len(x)), x)
        fall = 1.0 if far <= 34 else min(34 / far, max(0, (220 - far) / 186))
        i = int(t * SR)
        x = x[: len(fx) - i] * LOUD * vol * e["play"].get("volume", 1) * fall
        pan = r.uniform(-0.3, 0.3) if far > 1 else 0
        fx[i : i + len(x), 0] += x * np.sqrt((1 - pan) / 2) * 1.2
        fx[i : i + len(x), 1] += x * np.sqrt((1 + pan) / 2) * 1.2
        played += 1
    # music: which place, which mood, second by second
    tracks = json.load(open("out/music.json"))
    newer = {"city": "city2", "chimewick": "chimewick2"} if os.path.exists("music5.json") else {}
    grid = 100
    gains, home, mood, now = {}, None, "calm", None
    level = {}
    events = sorted(moods)
    k = 0
    begun = {}
    for i in range(int(length * grid)):
        t = i / grid
        while k < len(events) and events[k][0] <= t:
            _, name, m = events[k]
            k += 1
            if name == "nil":
                now, mood = home, homemood
            else:
                m = "calm" if m == "nil" else m
                if tracks.get(name, {}).get("place"):
                    home, homemood = name, m
                    if now and not tracks[now]["place"]:
                        continue
                now, mood = name, m
            begun.setdefault(now, t)
        for name in list(level) + [now]:
            if name is None:
                continue
            level.setdefault(name, {l: 0.0 for l in tracks[name]["layers"]})
            for l in level[name]:
                goal = LAYERS[mood].get(l, 0) if name == now else 0
                level[name][l] += np.clip(goal - level[name][l], -1 / grid / FADE, 1 / grid / FADE)
                gains.setdefault((name, l), np.zeros(int(length * grid)))[i] = level[name][l]
    for (name, l), g in gains.items():
        if g.max() <= 0:
            continue
        x = np.load(f"out/music/{newer.get(name, name)}.{l}.npy").astype(float)
        i0 = int(begun[name] * SR)
        idx = (np.arange(n) - i0) % len(x)
        env = np.interp(np.arange(n), np.arange(len(g)) * SR / grid, g)
        music += x[idx] * env[:, None] * tracks[name]["volume"] * MUSIC
    if home:
        x = np.load(f"out/places/{home}.npy").astype(float)
        air += x[np.arange(n) % len(x)] * AIR
    fx = fx[:n]
    total = fx + music + air
    db = lambda v: 20 * np.log10(np.sqrt((v**2).mean()) + 1e-9)
    print(f"{played} sounds. Whole mix {db(total):.1f} dB, sounds {db(fx):.1f}, music {db(music):.1f}, background {db(air):.1f}, highest peak {np.abs(total).max():.2f}, share over full scale {(np.abs(total) > 1).mean() * 100:.3f} %")
    sec = total[: n // SR * SR].reshape(-1, SR, 2)
    print("loudness each second:", " ".join(f"{db(s):.0f}" for s in sec))
    np.save("out/mix.npy", total.astype(np.float32))
    y = np.tanh(total * 0.9)
    raw = (np.clip(y, -1, 1) * 32767).astype("<i2").tobytes()
    subprocess.run(["ffmpeg", "-v", "error", "-y", "-f", "s16le", "-ar", str(SR), "-ac", "2", "-i", "-", "-c:a", "libmp3lame" if out.endswith("mp3") else "libvorbis", "-q:a", "4", out], input=raw, check=True)


if __name__ == "__main__":
    a = sys.argv
    main(a[1], a[2], float(a[3]) if len(a) > 3 else 0, float(a[4]) if len(a) > 4 else 60)
