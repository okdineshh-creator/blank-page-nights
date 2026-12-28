"""Reads the trailer's own cut list (tools/trailer.py) without drawing anything: which picture of which shot stands at which picture of the film,
and where the game's own sounds (ear/*.ear.json) fall on the film. python3 cutmap.py -> cutmap.json"""
import json, os, re, sys, glob, subprocess
T = os.path.dirname(os.path.abspath(__file__))
src = open("/home/claude/trailer/tools/trailer3.py").read()
top = src[: min(src.index(m) for m in ("# ================================================================= the end card", "# ================================================================= drawing one picture") if m in src)]
top = re.sub(r"^import sys; .*$", "", top, count=1, flags=re.M).replace("from cutlib import *", "").replace("from concurrent.futures import ProcessPoolExecutor", "")
names = json.load(open(T + "/forge_names.json"))
class G:  # the forge pictures that exist, as names
    @staticmethod
    def glob(p): return [f"{n:04d}.jpg" for n in names]
env = {"ROOT": "/home/claude/trailer/", "glob": G, "os": os, "json": json, "F": "", "math": __import__("math"), "np": __import__("numpy")}
exec(compile(top[top.index('P=[]; C=[]'):], "cut", "exec"), env)
P, C = env["P"], env["C"]
segs = []
for n, q in enumerate(P):
    s = q.get("shot") if not q.get("black") else "black"
    if segs and segs[-1]["shot"] == s and q["i"] == segs[-1]["last"] + 1:
        segs[-1]["f"].append(q.get("f", q["i"])); segs[-1]["last"] = q["i"]
    else:
        segs.append({"shot": s, "at": n, "f": [q.get("f", q["i"])], "last": q["i"], "ink": bool(q.get("ink"))})
found = []
for g in segs:
    p = f"{T}/ear/{g['shot']}.ear.json"
    g["n"] = len(g["f"])
    if g["ink"] or not os.path.exists(p):
        continue
    d = json.load(open(p)); times = d["times"]; f = g["f"]
    def story(x):  # story time at picture x of the shot
        i = max(0, min(len(times) - 1, int(x))); j = min(len(times) - 1, i + 1)
        return times[i] + (times[j] - times[i]) * (x - i)
    first, last = f[0], f[-1]
    for h in d["heard"]:
        # the first picture of the film that shows this moment
        t = h["t"]
        if t > story(last) + 0.02: continue
        n = next((k for k, x in enumerate(f) if story(x) >= t - 1e-6), None)
        if n is None: continue
        early = 0
        if n == 0:
            early = story(first) - t
        x = f[n]; speed = (story(min(len(times) - 1, x + 1)) - story(max(0, x - 1))) * 15 if len(times) > 1 else 1
        found.append(dict(n=g["at"] + n, shot=g["shot"], early=round(early, 3), speed=round(speed, 3), kind=h["kind"], name=h["name"], volume=h["volume"], pitch=h["pitch"], seconds=h.get("seconds")))
json.dump(dict(frames=len(P), cues=[list(c) for c in C], segs=[{k: v for k, v in g.items() if k != "last"} for g in segs], heard=found), open(T + "/cutmap.json", "w"))
print(len(P), "pictures", len(segs), "pieces", len(found), "sounds of the game")
if len(sys.argv) > 1:
    for h in found:
        if h["early"] < 0.35: print("%5d %6.2f %-14s %-24s early %.2f speed %.2f v%.2f p%.2f %s" % (h["n"], h["n"] / 12, h["shot"], h["name"], h["early"], h["speed"], h["volume"], h["pitch"], h["seconds"] or ""))
