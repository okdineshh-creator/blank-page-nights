"""A minute and a half to listen to: the new lobby, the first area from calm to boss, the forge and the devil's scene."""
import subprocess
import numpy as np
from dsp import SR
total = np.zeros((SR * 130, 2))
def load(name): return np.load(f"out/music/{name}.npy").astype(float)
def fade(n, a, b):
    e = np.ones(n); i, o = int(a * SR), int(b * SR)
    e[:i] = np.linspace(0, 1, i); e[n - o:] = np.linspace(1, 0, o); return e[:, None]
def music(at, x, start, length, gain=0.5 * 0.75, a=0.6, b=1.4):
    gain *= 1.75  # a little louder than in the game, so it is pleasant to listen to alone
    n = int(length * SR); i = (np.arange(n) + int(start * SR)) % len(x)
    total[int(at * SR): int(at * SR) + n] += x[i] * gain * fade(n, a, b)
def play(at, name, pitch=1.0, vol=1.0, take=0):
    x = np.load(f"out/takes/{name}.{take}.npy").astype(float)
    x = np.interp(np.arange(0, len(x), pitch), np.arange(len(x)), x)
    i = int(at * SR); total[i: i + len(x)] += (x * 0.7 * vol)[:, None]
music(0, load("city2.calm"), 19, 27)
t = 26
calm, fight, boss = load("chimewick2.calm"), load("chimewick2.fight"), load("chimewick2.boss")
bar = 4 * 60 / 144
music(t, calm, 0, 4 * bar + 1, b=1)
music(t + 4 * bar, calm, 4 * bar, 28 * bar, 0.5 * 0.75 * 0.65, 0.5, 1.5)
music(t + 4 * bar, fight, 4 * bar, 28 * bar, a=0.05, b=1.5)
music(t + 16 * bar, boss, 16 * bar, 16 * bar, a=0.3, b=1.5)
play(t + 4 * bar - 0.2, "barrier.break")
t += 32 * bar + 0.4
for at, name in ((0, "loot.drop"), (0.9, "loot.fine"), (2.0, "loot.best"), (4.6, "forge.start"), (5.9, "forge.hit"), (6.5, "forge.hit"), (7.1, "forge.hit"), (7.7, "forge.SS")): play(t + at, name)
t += 13
play(t, "library.dark")
for i in range(6): play(t + 0.12 * i, "library.out", 1 - 0.08 * i)
for at in (1.5, 2.15, 2.7, 3.15): play(t + at, "library.heart")
for at, name in ((3.4, "library.eyes"), (4.3, "library.crush"), (4.7, "library.tear"), (5.3, "library.grip"), (5.7, "library.rip"), (6.7, "library.leap"), (7.2, "library.slam"), (8.1, "overlord.roar"), (10.6, "library.devil")): play(t + at, name)
end = t + 16.4
x = np.tanh(total[: int(end * SR)] * 0.95)
sec = x[: len(x) // SR * SR].reshape(-1, SR, 2)
print(f"{end:.0f} s, peak {np.abs(x).max():.2f}, loudness each second:", " ".join(f"{20 * np.log10(np.sqrt((s ** 2).mean()) + 1e-9):.0f}" for s in sec))
raw = (np.clip(x, -1, 1) * 32767).astype("<i2").tobytes()
subprocess.run(["ffmpeg", "-v", "error", "-y", "-f", "s16le", "-ar", str(SR), "-ac", "2", "-i", "-", "-c:a", "libmp3lame", "-b:a", "128k", "out/listen-second.mp3"], input=raw, check=True)
