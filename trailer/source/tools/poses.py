#!/usr/bin/env python3
"""poses.py name kind id scale "clip:t0:t1" ... : a sheet with eight moments of every clip, from the side and from the front"""
import sys, json, subprocess, os
T = "/home/claude/trailer"; name, kind, id_, scale = sys.argv[1:5]; clips = sys.argv[5:]
env = dict(os.environ, PATH="/home/claude/bpn16/tools/bin:" + os.environ["PATH"])
n = 8; out = f"{T}/out/poses_{name}"; subprocess.run(["rm", "-rf", out]); os.makedirs(out)
for k, c in enumerate(clips):
    clip, a, b = c.split(":"); a, b = float(a), float(b); dt = (b - a) / (n - 1)
    h = float(os.environ.get("H", 18)) * float(scale)
    big = kind == "Beasts"
    keys = []
    for i in range(n):
        keys.append({"n": i, "cut": True, "l": [0, h * .5, 0], "o": [float(os.environ.get("A", 205)) , h * 1.55, h * .1], "f": 50})
    spec = {"area": "chimewick", "turn": 180, "frames": n, "fps": 30, "lead": 1.2, "speed": [[0, dt * 30]],
      "things": [{"kind": kind, "id": id_, "at": [0, 0, 0], "turn": 0, "scale": float(scale), "big": big, "colour": 1, "play": [[-a if a > 0 else -0.0001, clip]]}],
      "cam": {"keys": keys}, "shutter": 0.0001}
    s = f"p_{name}_{clip}"; json.dump(spec, open(f"{T}/specs/{s}.json", "w"))
    r = subprocess.run(["lune", "run", "tools/lune/director", "--", f"{T}/specs/{s}.json", f"{T}/shots/{s}"], cwd="/home/claude/bpn16", env=env, capture_output=True, text=True)
    if k == 0 or "rror" in r.stdout: print(r.stdout[-600:], r.stderr[-300:])
    subprocess.run(["node", f"{T}/tools/cams.mjs", f"{T}/specs/{s}.json", f"{T}/shots/{s}"], check=True)
    subprocess.run(["node", f"{T}/tools/film.cjs", s, f"{out}/{k}_{clip}", "480", "270"], check=True, stdout=subprocess.DEVNULL)
subprocess.run(["python3", f"{T}/tools/sheet.py", f"{T}/out/poses_{name}.jpg", str(n), "300"] + sorted(f"{out}/{d}" for d in os.listdir(out)))
