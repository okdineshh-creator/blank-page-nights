"""The proud walk as the game plays it: the town's song at 0.85 of its speed in a great hall, breath, steps and hum."""
import subprocess
import sys

import numpy as np

import scoremix
from dsp import SR

SPEED, STEP = 0.85, 0.62
start, walk, end = 4.0, 22.0, 27.0


def song(rows, long):
    return scoremix.mix(rows, long)


def main(out):
    lines = [(start, "stroll.on", 1, 1), (start + 0.2, "any.dark", 0.9, 0.6), (start + 0.1, "stroll.hum", 1, SPEED, walk - start)]
    lines += [(start + 0.5 + k * STEP, "stroll.step", 1, 1) for k in range(int((walk - start) / STEP))]
    lines += [(start + 0.5 + k * STEP, "me.cloth", 1, 1) for k in range(0, int((walk - start) / STEP), 2)]
    lines += [(k * 0.36, "step.stone", 1, 1) for k in range(1, 11)] + [(walk + 0.4 + k * 0.36, "step.stone", 1, 1) for k in range(12)]
    lines.append((end, "end"))
    open("/tmp/walk.txt", "w").write("\n".join("\t".join(map(str, l)) for l in sorted(lines)) + "\n")
    open("/tmp/walkm.txt", "w").write(f"0\tmusic:city\tcalm\t25.26\tnow\n{end}\tend\n")
    for k in ("walk", "walkm"):
        subprocess.run([sys.executable, "scoremix.py", f"/tmp/{k}.txt", f"/tmp/{k}.wav"], check=True, capture_output=True)
    read = lambda f: np.frombuffer(subprocess.run(["ffmpeg", "-v", "error", "-i", f, "-f", "f32le", "-ar", str(SR), "-ac", "2", "-"], capture_output=True, check=True).stdout, np.float32).reshape(-1, 2).astype(float)
    fx, music = read("/tmp/walk.wav"), read("/tmp/walkm.wav")
    n = len(fx)
    t = np.arange(n) / SR
    speed, v = np.ones(n), 1.0
    for i in range(0, n, 256):  # as in the game, it runs after its goal
        v += ((SPEED if start < t[i] < walk else 1.0) - v) * (1 - np.exp(-256 / SR * 5))
        speed[i:i + 256] = v
    at = np.cumsum(speed)
    tape = np.stack([np.interp(at, np.arange(n), music[:, c]) for c in (0, 1)], 1)
    deep = np.clip((1 - speed) / 0.15, 0, 1)[:, None]
    r = np.random.default_rng(3)
    tail = int(2.4 * SR)
    hall = np.stack([np.fft.irfft(np.fft.rfft(tape[:, c], n + tail) * np.fft.rfft(r.normal(0, 1, tail) * 10 ** (-3 * np.arange(tail) / tail), n + tail))[:n] for c in (0, 1)], 1)
    hall *= np.sqrt((tape ** 2).mean() / (hall ** 2).mean()) * 0.32
    q = np.fft.rfftfreq(n, 1 / SR)
    shelf = 10 ** ((4 / (1 + (q / 400) ** 2) - 5 / (1 + (4000 / np.maximum(q, 1)) ** 2)) / 20)
    dark = np.stack([np.fft.irfft(np.fft.rfft(tape[:, c]) * shelf, n) for c in (0, 1)], 1)
    x = tape * (1 - deep) + (dark + hall) * deep + fx
    x *= 10 ** (5 / 20)
    x = np.tanh(x)
    subprocess.run(["ffmpeg", "-v", "error", "-y", "-f", "f32le", "-ar", str(SR), "-ac", "2", "-i", "-", "-b:a", "192k", out], input=x.astype(np.float32).tobytes(), check=True)
    print("ok", out)


main(sys.argv[1])
