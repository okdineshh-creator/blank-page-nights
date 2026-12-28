"""mix3.py : sound of cut 3. The score's parts are laid on the new cut's beats, the older hands keep their places (moved with their scenes),
and new ones are added: a whoosh on every cut, the new slow scenes and the new logo. python3 mix3.py parts | mix out.wav"""
import os, sys, time, math
os.environ["CUTMAP"] = os.path.dirname(os.path.abspath(__file__)) + "/cutmap.json"
from concurrent.futures import ProcessPoolExecutor
import numpy as np
import trailerkit, trailermusic as M, trailermix as X, trailerfx as F
N = X.N = 1458
trailerkit.SILENT[:] = [(491, 516, 0.012), (955, 960, 0.012), (1080, 1092, 0.012), (1222, 1230, 0.02), (1338, 1355, 0.008), (1446, 1458, 0.05)]
M.PARTS[:] = [p for p in M.PARTS if p.__name__ != "dash"]
M.CUTS.clear()
M.CUTS.update({"wheel": [(9.3, 15.6, 10)], "spells": [(18, 24, 16), (22, 29.8, 22)], "forge": [(26.35, 29.5, 30.35), (30.5, 35, 33.5), (36, 40.9, 38)],
    "beast": [(32, 38.5, 43)], "giant": [(46, 48.3, 56.2)], "ultimates": [(48.5, 49.5, 49.5), (56, 57.49, 50.5), (57.5, 59, 52), (59, 59.33, 53.5), (52.69, 54.99, 53.69), (55, 56, 56), (60.5, 62, 58), (62, 62.68, 59.5)],
    "lands": [(67.1, 76.1, 59.5)], "bosses": [(76.1, 82.5, 68.5)], "train": [(87.9, 90.74, 74.9)], "rebirth": [(90.75, 95, 77.75)], "clans": [(95, 98.67, 82)], "payoff": [(93.5, 97.8, 85.67)],
    "words_": [(76.1, 81.9, 91.1)], "eyes": [(81, 84.5, 96), (85.5, 89.3, 98)], "fight": [(115, 120, 102.5), (122.67, 126.9, 107.5)], "title": [(127, 132, 113)], "outro": [(140, 145.5, 116)]})
X.ARC[:] = [(0, 0), (1, -1.5), (3, -2.5), (6, -1.5), (9, 0), (10, -3), (16, -1), (22, 0.5), (26, 1), (30.2, 1.5), (30.4, -1.5), (33.9, -1.5), (34, 0), (40.9, 2), (43.9, 1), (44, 0), (45, -4), (46, 2), (49.4, 0.5), (49.5, 0.5),
    (50.6, -2), (52, 1), (59, 1), (59.5, 0.5), (68, 1), (74.9, 0), (77.7, -3), (79.5, 2), (82, -0.5), (85.6, 1.5), (90, 1.5), (91, -5), (95.9, -4), (96, -3), (102.4, 1.5), (102.5, -2.5), (107, 1), (112, -1), (113, 2.5), (116, 0), (121.5, 0)]
# ── the older hands move with their scenes
def move(p):
    for a, b, d in ((-99, 110, 0), (229, 590, 132), (717, 1048, 180), (1048, 1137, 150), (1170, 1222, 118)):
        if a <= p < b: return d
    return None
OLD = {"on": False}
_call, _loop, _after = F.Foley.__call__, F.Foley.loop, F.after_cut
def call(f, name, at, *a, **k):
    if not OLD["on"]: return _call(f, name, at, *a, **k)
    d = move(at)
    if d is None: return
    a = list(a); names = ("gain", "pitch", "pan", "hit", "early", "till"); k.update(zip(names, a))
    if k.get("till") is not None: k["till"] += d
    return _call(f, name, at + d, **k)
def loop(f, name, at, till, *a, **k):
    if not OLD["on"]: return _loop(f, name, at, till, *a, **k)
    d = move(at)
    if d is None: return
    return _loop(f, name, at + d, till + d, *a, **k)
def after(p):
    if not OLD["on"]: return _after(p)
    d = move(p) or 0
    return _after(p + d) - d
F.Foley.__call__, F.Foley.loop, F.after_cut = call, loop, after
F.DEVILS[:] = [("deadweight", 972, "growl", 0.9), ("halfpast", 990, "strike", 0.9), ("bottomwell", 1002, "growl", 0.95), ("rimejaw", 1011, "crunch", 1.0)]
_film = F.film_sounds
def film_sounds(tape, music):
    OLD["on"] = True
    _film(tape, music)
    OLD["on"] = False
    f = tape.foley; plan = []
    for p in f.plan:
        if p[1] == "air":
            d = move(p[0])
            if d is None: continue
            p = (p[0] + d,) + p[1:]
        plan.append(p)
    f.plan[:] = plan; r = f.r
    # ── whooshes: every cut gets one, turning from side to side; the ones that carry a transition have their own
    moves = [c["n"] + (c["cut"] - c["n"]) for c in F.LIST if c["kind"] == "move" and "cut" in c]
    last, side = -99, 1
    for c in F.LIST:
        n = c["n"]
        if c["kind"] != "cut" or n < 112 or n - last < 9 or c["what"].startswith(("black", "eye of", "four pictures", "end card", "forge", "all ten")) or any(abs(n - m) < 8 for m in moves):
            continue
        last, side = n, -side
        sec, top = [(0.55, 5200), (0.45, 7000), (0.7, 3600)][int(r.integers(3))]
        F.air(f, n, sec, 220, top, 380, 0.55, 0.85, -0.85 * side, 0.85 * side, body=0.55)
    # ── six, now four books, slowly turning
    f.loop("fire.crackle", 120, 262, 0.35, 0.8, 0.3, 0.2)
    for i, at in enumerate((121, 144, 168, 192)):
        f("book.flip", at, 0.85, 0.85 + 0.15 * i, pan=(-1) ** i * 0.45, cut=150)
        f("me.cape", at + 2, 0.5, 0.8, pan=(-1) ** (i + 1) * 0.5, send=0.3)
        f("reborn.quill", at + 9, 0.35, 0.9 + 0.1 * i, send=0.4, till=at + 30)
    f("book.open", 196, 1.1, 0.85, send=0.45)
    f("rank.draw", 200, 0.7, 0.9, send=0.5, till=240)
    f("library.star", 232, 0.7, 0.9, send=0.6)
    # ── two spells in slow motion: the pull, then the blow
    for k, (at, a, b, p) in enumerate(((288, "fire.burst", "fire.boom", 0.8), (336, "storm.zap", "storm.thunder", 0.85))):
        F.air(f, at - 1, 0.8, 160, 6000, 300, 0.85, 0.9, -0.8 if k else 0.8, 0.8 if k else -0.8, body=0.7)
        f(a, at, 1.25, p, hit=True, till=at + 40, send=0.35)
        f(b, at, 1.0, p, hit=True, till=at + 36, send=0.4)
        f("hit.big", at, 0.9, 0.85, till=at + 24)
        f("hit.land", at + 4, 0.6, 0.9, pan=(-1) ** k * 0.4, till=at + 20)
    # ── three lands and two bosses
    for i, a in enumerate((714, 750, 786)):
        f.loop("wind.long", a, a + 36, 0.55, 0.8 + 0.1 * i, 0.15, 0.15)
        f("hit.big", a + 18, 0.8, 0.85, till=a + 34)
        f("barrier.break", a + 33, 0.95, 0.9 + 0.05 * i, hit=True, send=0.3, till=a + 52)
    f("forge.hit", 852, 1.3, 0.62, hit=True, send=0.45)
    f("any.clang", 852, 1.0, 0.6, hit=True, send=0.45)
    f("frost.grow", 866, 0.8, 0.9, till=888)
    f("frost.shatter", 888, 1.1, 0.8, hit=True, send=0.4)
    # ── the logo
    F.air(f, 1356, 0.9, 160, 8000, 300, 0.95, 1.2, -0.6, 0.6, body=0.8)
    f("any.bell.big", 1356, 1.1, 0.5, hit=True, send=0.6)
    f("lastword.stamp", 1356, 1.3, 0.6, hit=True, send=0.45)
    f("any.crash", 1356, 1.1, 0.55, hit=True, send=0.45)
    f("storm.thunder", 1358, 0.9, 0.55, send=0.5)
    F.air(f, 1380, 0.45, 260, 6500, 500, 0.6, 0.8, 0.8, -0.2)
    f("library.star", 1382, 0.9, 1.0, hit=True, send=0.55)
    f("forge.hit", 1381, 1.1, 0.8, hit=True, send=0.5)
F.film_sounds = film_sounds
if __name__ == "__main__":
    what = sys.argv[1]
    if what == "parts":
        names = [p.__name__ for p in M.PARTS]
        with ProcessPoolExecutor(3) as pool:
            for n, k, s in pool.map(X.play_part, names): print(f"{n}:{s:.0f}s", end=" ", flush=True)
    else:
        t0 = time.time()
        music, _ = X.together()
        fx = sum(X.together(["none"], [t])[0] for t in F.tapes(music))
        fx, held = X.hold(fx, music, over=1.5)
        parted, took = X.make_room(music, fx, 4.5)
        y, most, mid = X.master(parted + fx)
        print(f"{len(y)/X.SR:.2f} s, {X.whole_loudness(y):.1f} LUFS, true peak {20*math.log10(X.true_peak(y)):.1f} dB, effects held {held:.1f}, {time.time()-t0:.0f} s")
        X.write(y, sys.argv[2])
