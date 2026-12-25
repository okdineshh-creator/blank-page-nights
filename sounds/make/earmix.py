"""The sound of the real game under its film, exactly as Roblox would mix it: every Sound that played, cut from the
uploaded files at its region, speed and loudness, at its place seen from the camera.
earmix.py film.ears [from] [to] out.wav | film.mp4 out.mp4"""
import json, os, subprocess, sys, wave
import numpy as np

SR = 44100
from dsp import UPLOAD

UP = UPLOAD + "/"
cache = {}


def region(file, a, b):
    if file not in cache:
        raw = subprocess.run(["ffmpeg", "-v", "error", "-i", UP + file + ".ogg", "-f", "f32le", "-ac", "2", "-ar", str(SR), "-"], capture_output=True, check=True).stdout
        cache[file] = (np.frombuffer(raw, np.float32).reshape(-1, 2), SR)
    x, sr = cache[file]
    return x[int(a * sr) : int(b * sr)], sr


def curve(d, near, far):  # RollOffMode.InverseTapered: 1/d close by, a square fall to nothing at the far end
    d = np.maximum(d, near)
    return np.minimum(near / d, np.clip((far - d) / (far - near), 0, 1) ** 2)


def mix(path, start=0.0, end=None):
    data = json.load(open(path))
    frames, plays, fps = data["frames"], data["plays"], data["fps"]
    t = np.array([f["t"] for f in frames])
    end = end or t[-1]
    n = int((end - start) * SR)
    fx, song = np.zeros((n + SR, 2), np.float32), np.zeros((n + SR, 2), np.float32)
    seen = {}
    for i, f in enumerate(frames):
        for row in f["on"]:
            seen.setdefault(row[0], []).append((i, row))
    stats = {}
    for k, p in enumerate(plays, 1):
        rows = seen.get(k)
        if not rows:
            continue
        x, sr = region(p["file"], p["from"], p["to"])
        speed = p["speed"] * sr / SR
        long = len(x) / speed / SR
        first, last = p["t"], (t[rows[-1][0]] + 1 / fps if p["loop"] else min(p["t"] + long, t[rows[-1][0]] + 1 / fps + 0.02))
        if last <= start or first >= end:
            continue
        # gain for left and right in every picture
        at, g = [], []
        for i, row in rows:
            v = row[1]
            l = r = v
            if len(row) > 2:
                f = frames[i]
                way = np.array(row[2:5]) - np.array(f["at"])
                d = float(np.linalg.norm(way))
                v *= float(curve(d, p["near"], p["far"]))
                pan = 0.75 * float(np.dot(way, f["right"])) / max(d, 0.5) * min(1, d / p["near"])
                l, r = v * np.sqrt((1 - pan) / 2) * 1.414, v * np.sqrt((1 + pan) / 2) * 1.414
            at.append(t[i]); g.append((l, r))
        g = np.array(g)
        a, b = max(first, start), min(last, end)
        m = int((b - a) * SR)
        if m <= 8:
            continue
        when = a + np.arange(m) / SR
        pos = (when - first) * SR * speed
        pos = pos % (len(x) - 1) if p["loop"] else np.minimum(pos, len(x) - 1.001)
        j = pos.astype(np.int64)
        w = (pos - j)[:, None].astype(np.float32)
        y = x[j] * (1 - w) + x[np.minimum(j + 1, len(x) - 1)] * w
        if y.shape[1] == 1:
            y = np.repeat(y, 2, 1)
        gain = np.stack([np.interp(when, at, g[:, 0]), np.interp(when, at, g[:, 1])], 1).astype(np.float32)
        y = y * gain
        i0 = int((a - start) * SR)
        (song if p["file"].startswith("bpn-music") else fx)[i0 : i0 + m] += y
        name = p.get("name", p["file"])
        s = stats.setdefault(name, [0, 0.0])
        s[0] += 1
        s[1] = max(s[1], float(np.abs(y).max()))
    return fx[:n], song[:n], stats


def db(x):
    return 20 * np.log10(np.sqrt(np.mean(np.square(x, dtype=np.float64))) + 1e-9)


if __name__ == "__main__":
    a = sys.argv[1:]
    film = a[1] if a[1].endswith(".mp4") else None
    start, end = (float(a[3]) if len(a) > 3 else 0.0, float(a[4]) if len(a) > 4 else None) if film else (float(a[1]), float(a[2]))
    out = a[2] if film else a[3]
    fx, song, stats = mix(a[0], start, end)
    n = len(fx)
    y = fx + song
    print(f"whole {db(y):.1f} dB, effects and places {db(fx):.1f}, music {db(song):.1f}, peak {np.abs(y).max():.2f}, over full scale {(np.abs(y) > 1).mean() * 100:.2f} %")
    print("each second effects/music:", " ".join(f"{db(fx[s * SR:(s + 1) * SR]):.0f}/{db(song[s * SR:(s + 1) * SR]):.0f}" for s in range(n // SR)))
    print("most played:", ", ".join(f"{k} {v[0]}" for k, v in sorted(stats.items(), key=lambda q: -q[1][0])[:30]))
    print("loudest:", ", ".join(f"{k} {v[1]:.2f}" for k, v in sorted(stats.items(), key=lambda q: -q[1][1])[:16]))
    y = np.where(np.abs(y) < 0.8, y, np.sign(y) * (0.8 + 0.2 * np.tanh((np.abs(y) - 0.8) / 0.2)))
    k = min(n, int(0.05 * SR)); y[:k] *= np.linspace(0, 1, k)[:, None]
    k = min(n, int(0.8 * SR)); y[-k:] *= np.linspace(1, 0, k)[:, None]
    wav = out if out.endswith(".wav") else "/tmp/ear.wav"
    with wave.open(wav, "wb") as w:
        w.setnchannels(2); w.setsampwidth(2); w.setframerate(SR)
        w.writeframes((np.clip(y, -1, 1) * 32767).astype("<i2").tobytes())
    if film:
        subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", film, "-i", wav, "-map", "0:v:0", "-map", "1:a:0", "-c:v", "copy", "-c:a", "aac", "-b:a", "192k", "-movflags", "+faststart", out], check=True)
    print(out)
