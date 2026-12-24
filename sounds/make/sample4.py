"""Two minutes to listen to: the small devil becomes the great one, a devil fight, five areas with their bosses, the forge."""
import subprocess

import numpy as np

from dsp import SR

total = np.zeros((SR * 200, 2))


def load(name):
    return np.load(f"out/music/{name}.npy").astype(float)


def fade(n, a, b):
    e = np.ones(n)
    i, o = int(a * SR), int(b * SR)
    e[:i], e[n - o :] = np.linspace(0, 1, i), np.linspace(1, 0, o)
    return e[:, None]


def music(at, x, start, length, a=0.05, b=1.2, gain=1.0):
    n = int(length * SR)
    i = (np.arange(n) + int(start * SR)) % len(x)
    total[int(at * SR) : int(at * SR) + n] += x[i] * 0.65 * gain * fade(n, a, b)


def play(at, name, vol=1.0, take=0, pitch=1.0, times=1):
    x = np.tile(np.load(f"out/takes/{name}.{take}.npy").astype(float), times)
    x = np.interp(np.arange(0, len(x), pitch), np.arange(len(x)), x)
    i = int(at * SR)
    total[i : i + len(x)] += (x * 0.7 * vol)[:, None]


marks = []


def mark(at, text):
    marks.append(f"{int(at) // 60}:{int(at) % 60:02d} {text}")


# ── the devil behind you ──
mark(0, "the small devil behind you, then the great one")
music(0, load("city2.calm"), 0, 8.2, a=1.5, b=1.5, gain=0.45)
play(0.2, "devil.aura", 2.2, times=2)
play(1.2, "overlord.kid", 2.4)
play(4.2, "beelzebub.kid", 2.0, 1)
play(6.4, "devil.turn")
play(8.0, "devil.risen")
play(8.3, "overlord.roar", 0.9)
bar = 4 * 60 / 160
t = 8.0 + 2 * bar
music(t, load("kiteReach2.boss"), 0, 13 * bar + 1.2, a=0.4, b=1.6)
for at, name in ((1.0, "beelzebub.swarm"), (2.9, "beelzebub.burst"), (5.0, "adramelech.fan"), (6.0, "adramelech.flare"), (8.2, "lilith.night"), (10.4, "lilith.claw"), (11.2, "astaroth.strike"), (12.0, "andras.blades"),
                 (13.6, "mammon.coin"), (14.8, "naamah.chord"), (17.0, "overlord.boom")):
    play(t + at, name, 0.9)
t += 13 * bar + 0.8

# ── five areas ──
AREAS = [
    ("paperwood2", 3 * 60 / 132, (4, 6), [("fight", 2.6, "paper.cut"), ("fight", 3.4, "foe.rally"), ("boss", 0.2, "grandmotherCrease.voice"), ("boss", 3.6, "paper.burst")]),
    ("kilnDeep2", 4 * 60 / 126, (4, 4), [("fight", 2.0, "fire.cast"), ("fight", 2.5, "fire.boom"), ("fight", 4.6, "glass.break"), ("boss", 0.2, "kilnjaw.voice"), ("boss", 3.6, "fire.burst")]),
    ("saltstair2", 6 * 60 / 264, (4, 6), [("fight", 2.2, "water.cast"), ("fight", 2.7, "water.splash"), ("boss", 0.2, "tidewright.voice"), ("boss", 3.6, "water.burst")]),
    ("mirrorwinter2", 4 * 60 / 92, (2, 4), [("fight", 1.8, "frost.skate"), ("fight", 3.2, "frost.pane"), ("boss", 0.2, "ladyFrostpane.voice"), ("boss", 4.0, "frost.deep"), ("boss", 6.3, "frost.shatter")]),
]
for song, bar, (b, c), sounds in AREAS:
    mark(t, song[:-1])
    begin = {"fight": t, "boss": t + b * bar}
    music(begin["fight"], load(song + ".fight"), 0, b * bar + 0.05, a=0.3, b=0.05)
    music(begin["boss"], load(song + ".boss"), 0, c * bar + 1.4, b=1.6)
    for part, at, name in sounds:
        play(begin[part] + at, name)
    t = begin["boss"] + c * bar + 0.7

# ── won, and home ──
mark(t, "an area is free, loot, selling, the forge to SS, level up")
play(t, "win.captain")
music(t + 4.6, load("city2.calm"), 0, 17.5, a=2.0, b=3.0, gain=0.8)
for at, name, vol in ((5.4, "loot.drop", 1.4), (6.0, "loot.fine", 1), (7.4, "loot.best", 1), (9.6, "sell.all", 1), (11.6, "forge.start", 1), (12.9, "forge.hit", 1), (13.7, "forge.hit", 1), (14.5, "forge.hit", 1), (14.9, "forge.rise", 1),
                      (16.6, "forge.SS", 1), (19.9, "level.up", 1)):
    play(t + at, name, vol)
end = t + 23.0
x = np.tanh(total[: int(end * SR)] * 0.95)
sec = x[: len(x) // SR * SR].reshape(-1, SR, 2)
print(f"{end:.0f} s, peak {np.abs(x).max():.2f}, loudness each second:", " ".join(f"{20 * np.log10(np.sqrt((s**2).mean()) + 1e-9):.0f}" for s in sec))
print(marks)
raw = (np.clip(x, -1, 1) * 32767).astype("<i2").tobytes()
subprocess.run(["ffmpeg", "-v", "error", "-y", "-f", "s16le", "-ar", str(SR), "-ac", "2", "-i", "-", "-c:a", "libmp3lame", "-b:a", "160k", "out/listen.mp3"], input=raw, check=True)
