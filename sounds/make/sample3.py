"""Two minutes to listen to: the grand themes of the other five areas, each from calm to boss, with new sounds on top."""
import subprocess

import numpy as np

from dsp import SR

total = np.zeros((SR * 150, 2))


def load(name):
    return np.load(f"out/music/{name}.npy").astype(float)


def fade(n, a, b):
    e = np.ones(n)
    i, o = int(a * SR), int(b * SR)
    e[:i], e[n - o :] = np.linspace(0, 1, i), np.linspace(1, 0, o)
    return e[:, None]


def music(at, x, start, length, a=0.05, b=1.2, gain=1.0):
    """1.75 times the loudness of the game: here nothing fights over it."""
    n = int(length * SR)
    i = (np.arange(n) + int(start * SR)) % len(x)
    total[int(at * SR) : int(at * SR) + n] += x[i] * 0.65 * gain * fade(n, a, b)


def play(at, name, vol=1.0, take=0, pitch=1.0):
    x = np.load(f"out/takes/{name}.{take}.npy").astype(float)
    x = np.interp(np.arange(0, len(x), pitch), np.arange(len(x)), x)
    i = int(at * SR)
    total[i : i + len(x)] += (x * 0.7 * vol)[:, None]


# song, seconds in a bar, bars of calm, fight and boss, and the sounds: seconds after the fight or the boss begins
AREAS = [
    ("paperwood2", 3 * 60 / 132, (4, 8, 6), [("fight", 2.6, "any.lunge"), ("fight", 3.0, "paper.cut"), ("fight", 5.6, "paper.skill1"), ("boss", 0.2, "grandmotherCrease.voice"), ("boss", 3.4, "paper.burst")]),
    ("kilnDeep2", 4 * 60 / 126, (3, 6, 5), [("fight", 2.0, "fire.cast"), ("fight", 2.5, "fire.boom"), ("fight", 6.0, "glass.break"), ("boss", 0.2, "kilnjaw.voice"), ("boss", 3.6, "fire.burst")]),
    ("saltstair2", 6 * 60 / 264, (4, 8, 7), [("fight", 2.2, "water.cast"), ("fight", 2.7, "water.splash"), ("fight", 6.0, "porthole.slap"), ("boss", 0.1, "porthole.gong"), ("boss", 4.2, "porthole.burst")]),
    ("kiteReach2", 4 * 60 / 160, (4, 8, 6), [("fight", 2.0, "any.arrow"), ("fight", 2.6, "any.arrow"), ("fight", 6.2, "storm.zap"), ("boss", 0.1, "kiteDuke.voice"), ("boss", 2.8, "storm.rain")]),
    ("mirrorwinter2", 4 * 60 / 92, (2, 4, 5), [("fight", 1.8, "frost.skate"), ("fight", 3.2, "frost.pane"), ("fight", 6.6, "frost.spray"), ("boss", 0.2, "ladyFrostpane.voice"), ("boss", 5.0, "frost.deep"), ("boss", 8.1, "frost.shatter")]),
]
t, marks = 0.0, []
for song, bar, (a, b, c), sounds in AREAS:
    marks.append(f"{int(t) // 60}:{int(t) % 60:02d} {song}")
    music(t, load(song + ".calm"), 0, a * bar + 0.1, a=0.02 if t == 0 else 0.6, b=0.1)
    begin = {"fight": t + a * bar, "boss": t + (a + b) * bar}
    music(begin["fight"], load(song + ".fight"), 0, b * bar + 0.05, b=0.05)
    music(begin["boss"], load(song + ".boss"), (a + b) * bar * 0, c * bar + 1.4, b=1.6)
    play(begin["fight"] - 0.25, "barrier.break", 0.9)
    for part, at, name in sounds:
        play(begin[part] + at, name)
    t = begin["boss"] + c * bar + 0.9
end = t + 1.2
x = np.tanh(total[: int(end * SR)] * 0.95)
sec = x[: len(x) // SR * SR].reshape(-1, SR, 2)
print(f"{end:.0f} s, peak {np.abs(x).max():.2f}, loudness each second:", " ".join(f"{20 * np.log10(np.sqrt((s**2).mean()) + 1e-9):.0f}" for s in sec))
print(marks)
raw = (np.clip(x, -1, 1) * 32767).astype("<i2").tobytes()
subprocess.run(["ffmpeg", "-v", "error", "-y", "-f", "s16le", "-ar", str(SR), "-ac", "2", "-i", "-", "-c:a", "libmp3lame", "-b:a", "128k", "out/listen-third.mp3"], input=raw, check=True)
