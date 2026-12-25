"""Does every blow of the film really sound on its picture? Offset (ms) of the strongest rise near each blow, and how much louder it gets."""
import os, sys, json
sys.path.insert(0, "/root/snd"); os.chdir("/root/snd")
from trailerkit import *
y = np.load("out/trailer/master.npy").astype(float)
c = json.load(open(sys.argv[1] if len(sys.argv) > 1 else "/root/trailer/cues.json"))
old = c.get("frames", c.get("pictures", 1608)) == 1608 or max(q["n"] for q in c["cues"]) < 1650
new = (lambda n: n if n < 1118 else n + 66 if n < 1170 else n + 72) if old else (lambda n: n)
hop = 220
e = (y ** 2).sum(1); e = np.add.reduceat(e, np.arange(0, len(e), hop)); lv = 10 * np.log10(e / hop + 1e-7)
out = []
for q in c["cues"]:
    if q["kind"] != "blow": continue
    n = new(q["n"]); k = int(n / 30 * SR / hop); best = (-99, 0)
    for d in range(-14, 15):
        i = k + d
        if 8 < i < len(lv) - 8:
            r = lv[i : i + 6].mean() - lv[i - 6 : i].mean()
            if r > best[0]: best = (r, d)
    out.append((n, best[1] * hop / SR * 1000, best[0], q.get("text", q.get("what", ""))[:28]))
bad = [o for o in out if abs(o[1]) > 25 or o[2] < 3]
print(len(out), "blows; on their picture (within 25 ms) and at least 3 dB up:", len(out) - len(bad))
for o in bad: print("  picture %d: %+.0f ms, %+.1f dB  %s" % o)
