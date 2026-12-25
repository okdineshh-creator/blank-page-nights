"""Sounds that are played on the moment of a blow, but whose own blow comes later, because they begin with a run-up.
onset.py <project>   lists them. pack.py writes them into Sounds.late, and the game then leaves the run-up out."""
import collections
import glob
import json
import os
import re
import sys

import numpy as np

from dsp import SR, piece

EARLY = 0.012  # the sound begins this long before its blow
WHOLE = {"library.crush"}  # the Library needs the run-up of these: a breath in, then the snap


def onset(x):
    """(seconds until it is nearly as loud as it gets, seconds until the loudest moment)"""
    w = SR // 100
    e = np.sqrt(np.convolve(x.astype(float) ** 2, np.ones(w) / w, "same"))[:: w // 2]
    return int(np.argmax(e > e.max() * 0.6)) * (w // 2) / SR, int(np.argmax(e)) * (w // 2) / SR


def moments(name, n):
    """onset() of every take. Those of the closed files stand in onsets.json (onset.py save writes it), so that it is the same without out/takes."""
    if not os.path.exists(f"out/takes/{name}.0.npy") and os.path.exists("onsets.json"):
        saved = json.load(open("onsets.json")).get(name)
        if saved and len(saved) == n:
            return saved
    return [onset(x) for x in takes(name, n)]


def takes(name, n):
    return [x for x in (piece(name, i) for i in range(n)) if x is not None]


def finder():
    import render
    from words import WORDS

    words = {w: n for n, line in WORDS.items() for w in line.split()}
    entries = render.names()

    def find(name):
        if name in entries:
            return name
        m = re.match(r"^(\w+)\.([A-Za-z]+)\d*\.?([A-Za-z]*)", name)
        return (m and (words.get(name) or words.get(m[2].lower()))) or words.get(name)

    return find, entries


def played(project):
    """name -> the moments it is played at, in all effect files"""
    found = collections.defaultdict(set)
    for p in sorted(glob.glob(f"{project}/src/client/Fx/**/*.luau", recursive=True)):
        for when, name, before in re.findall(r'\{\s*("?[\w. +*/()-]+"?)\s*,\s*"sound"\s*,\s*"([^"]+)"(?:\s*,\s*after\s*=\s*(-))?', open(p).read()):
            found[name].add((os.path.basename(p)[:-5], ("before the " if before else "") + when.strip('"')))  # the way up to a blow is not the blow
    return found


def late(project, least=0.06):
    """name -> seconds to leave out at the start of every take. Only names that are always played on a blow."""
    find, entries = finder()
    out, both = {}, {}
    for name, where in played(project).items():
        real = find(name)
        if not real or real in WHOLE or not any(w in ("hit", "each", "last", "first") for _, w in where):
            continue
        n = entries[real]["takes"]
        when = moments(real, n)
        if len(when) < n:
            continue
        skip = [round(max(0, a - EARLY), 3) for a, _ in when]
        if max(skip) < least or entries[real]["play"].get("long"):
            continue
        only = all(w in ("hit", "each", "last", "first") or w.isupper() for _, w in where)  # DOWN, SHOCK and so on are blows too
        (out if only else both)[name] = (real, skip, sorted(where), max(b for _, b in when))
    return out, both


if __name__ == "__main__":
    if sys.argv[1] == "save":
        _, all_ = finder()
        got = {name: moments(name, e["takes"]) for name, e in all_.items()}
        json.dump({k: [[round(a, 6), round(b, 6)] for a, b in v] for k, v in got.items() if v}, open("onsets.json", "w"))
        sys.exit(print(len(got), "recordings"))
    out, both = late(sys.argv[1])
    for title, some in (("left out by the game", out), ("ALSO PLAYED AT OTHER TIMES, stays as it is", both)):
        print(len(some), title)
        for name, (real, skip, where, top) in sorted(some.items(), key=lambda a: -max(a[1][1])):
            print(f"  {max(skip):.2f} s (loudest {top:.2f})  {name}" + (f" = {real}" if real != name else "") + "   " + ", ".join(f"{a}:{b}" for a, b in where)[:120])
