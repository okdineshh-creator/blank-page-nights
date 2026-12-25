"""Is every take exactly where Sounds.luau says?  compare.py <project> <file>   decodes upload/<file>.ogg and lays the takes over it."""
import re
import subprocess
import sys

import numpy as np

from dsp import UPLOAD

SR = 44100
file = sys.argv[2]
raw = subprocess.run(["ffmpeg", "-v", "error", "-i", f"{UPLOAD}/{file}.ogg", "-f", "s16le", "-ac", "1", "-ar", str(SR), "-"], capture_output=True).stdout
x = np.frombuffer(raw, "<i2").astype(float) / 32768
bad, n, most = [], 0, 0
for line in open(f"{sys.argv[1]}/src/shared/Content/Sounds.luau"):
    m = re.match(r'\s*(?:\["([\w.]+)"\]|(\w+)) = \{ file = "' + file + r'", cuts = \{ (.*?) \} \}?', line)
    if not m or "-- pieces of" in line:  # those are borrowed
        continue
    name = m[1] or m[2]
    for i, (a, b) in enumerate(re.findall(r"\{ ([\d.]+), ([\d.]+) \}", line)):
        a, b = float(a), float(b)
        t = np.load(f"out/takes/{name}.{i}.npy").astype(float)
        begin = int(round(a * SR)) - 100
        y = x[begin : begin + len(t) + 200]
        size = 1 << int(np.ceil(np.log2(len(y) + len(t))))
        c = np.fft.irfft(np.fft.rfft(y, size) * np.conj(np.fft.rfft(t, size)), size)[:201]
        k = int(np.argmax(c))
        fit = c[k] / np.sqrt((y[k : k + len(t)] ** 2).sum() * (t**2).sum() + 1e-12)
        n, most = n + 1, max(most, abs(k - 100))
        if fit < 0.97 or abs(k - 100) > 45 or b * SR > len(x):
            bad.append((name, i, round(fit, 3), k - 100))
print(f"{file}: {len(x) / SR:.2f} s, peak {abs(x).max():.2f}, {n} takes compared, at most {most / SR * 1000:.1f} ms off, wrong: {bad}")
