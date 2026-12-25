"""How heavy every attack of a boss sounds in the moment it lands.
Reads the lists of attacks.luau, cuts the pieces out of the uploaded files as the game does and mixes them.
weigh.py /tmp/rows.json list.txt ...   (rows.luau writes the first, attacks.luau prints the lists)      loud: the loudest tenth of a second of the blow, low: the same below 150 Hz (dB)"""
import json
import re
import sys

import numpy as np
from scipy.signal import butter, sosfilt

from earmix import SR, region

data = json.load(open(sys.argv[1]))
rows, words, late = data["rows"], data["words"], data["late"]
deep = butter(4, 150, "low", fs=SR, output="sos")


def find(name):  # as in Controllers/Sound.luau: the row, the pitch
    if name in rows:
        return name, 1.0
    m = re.match(r"(\w+)\.([a-zA-Z]+)\d*\.?([a-zA-Z]*)", name)
    same = m and (words.get(name) or words.get(m[2].lower()))
    if same:
        own = 0
        for c in m[1]:
            own = (own * 31 + ord(c)) % 997
        return same, (0.86 + 0.28 * own / 996) * (0.8 if m[3] == "big" else 1)
    return words.get(name), 1.0


def pieces(name, at, pitch=1.0, volume=1.0):
    real, own = find(name)
    if not real:
        print("NO SOUND FOR", name)
        return
    e = rows[real]
    a, b = e["cuts"][0]
    skip = late.get(name) or late.get(real) or [0]
    speed = pitch * own * e.get("pitch", 1)
    yield at, e["file"], a + skip[0], b, speed, volume * e.get("volume", 1)
    for more in e.get("also", []):
        yield from pieces(more["name"], at + more["at"], pitch * more.get("pitch", 1), volume * more.get("volume", 1))


def mix(sounds, start, end):
    y = np.zeros(int((end - start) * SR) + SR * 6)
    for name, t in sounds:
        for at, file, a, b, speed, volume in pieces(name, t):
            x, _ = region(file, a, b)
            x = x.mean(1)
            n = int(len(x) / speed)
            x = np.interp(np.arange(n) * speed, np.arange(len(x)), x) * volume
            i = int((at - start) * SR)
            if i < 0:
                x, i = x[-i:], 0
            x = x[: len(y) - i]
            y[i : i + len(x)] += x
    return y[: int((end - start) * SR)]


def db(x):
    w = SR // 10
    n = len(x) // (w // 2) - 1
    return 20 * np.log10(max(np.sqrt(np.mean(x[k * (w // 2) : k * (w // 2) + w] ** 2)) for k in range(max(1, n))) + 1e-9)


def weigh(sounds, at):
    y = mix(sounds, at - 0.5, at + 0.7)
    low = sosfilt(deep, y)
    part = slice(int(0.45 * SR), int(1.2 * SR))
    return db(y[part]), db(low[part]), db(y[: int(0.4 * SR)])


if __name__ == "__main__":
    for ref in ("any.slam", "any.boom.big", "any.crash", "any.boom", "any.stomp"):
        a, b, _ = weigh([(ref, 0.0)], 0.0)
        print(f"{ref:<16} loud {a:5.1f}  low {b:5.1f}")
    boss = ""
    for path in sys.argv[2:]:
        for line in open(path):
            if line.startswith("######"):
                boss = line.split()[1]
                print("##", boss)
            elif " blow " in line and "|" in line or " blow " in line and " s, " in line:
                head, text = line.split(": ", 1)
                if re.search(r"#[2-9]/", head):
                    continue
                sounds = []
                for one in text.split(" | "):
                    m = re.match(r"(!!)?([+-][\d.]+) (\S+) \(", one)
                    if m and not m[1]:
                        name = m[3]
                        sounds.append((boss + name if name.startswith(".") else name, float(m[2])))
                    elif m:
                        sounds.append((None, float(m[2]), m[3]))
                silent = [s for s in sounds if s[0] is None]
                sounds = [s for s in sounds if s[0]]
                for name, t in list(sounds):  # the list names the layers of a sound as well: mix() adds them by itself
                    for more in rows.get(name, {}).get("also", []):
                        same = [s for s in sounds if s[0] == more["name"] and abs(s[1] - t - more["at"]) < 0.08]
                        if same:
                            sounds.remove(same[0])
                blows = sorted({round(t, 1) for _, t in sounds if t > -0.1})
                keep = []
                for t in blows:
                    if not keep or t - keep[-1] > 0.45:
                        keep.append(t)
                if not keep or keep[0] > 0.2:
                    keep.insert(0, 0.0)
                out = []
                for t in keep[:6]:
                    a, b, before = weigh(sounds, t)
                    out.append(f"{t:+.1f}: {a:4.0f}/{b:4.0f}")
                print(f"  {head.split()[0]:<10} {head.split()[1]:<7} " + "   ".join(out) + ("   SILENT " + ", ".join(f"{s[2]} {s[1]:+.1f}" for s in silent) if silent else ""))
