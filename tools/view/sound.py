"""The sound of a film of the game, made from the game's own sounds.

    python3 tools/view/sound.py out/part1.sounds out/part1.wav

tools/lune/loop.luau writes the .sounds file next to every film: the first line says when the film begins and how long
it is, then comes one line for each start of a sound (file, piece of it, speed, loudness, side) and one for each change of
a sound that goes on. The pieces are cut from sounds/upload.
For local effects without those files, record with effects=recipes and add --recipes to the command above.
Generated takes stay in out/effect-preview. Use a fresh cache after changing the sound recipes.
"""
import json
import os
import re
import subprocess
import sys
from pathlib import Path

import numpy as np

RATE = 44100
FILES = Path(__file__).resolve().parents[2] / "sounds" / "upload"
FADE = 0.012  # seconds, so that no cut clicks
LOUD = -16  # LUFS, the usual loudness of a film on the web

opened = {}


def piece(name, start, end):
    """One piece of an uploaded file as stereo numbers from -1 to 1."""
    if name not in opened:
        raw = subprocess.run(
            ["ffmpeg", "-v", "error", "-i", str(FILES / f"{name}.ogg"), "-f", "s16le", "-ac", "2", "-ar", str(RATE), "-"],
            check=True, capture_output=True,
        ).stdout
        opened[name] = np.frombuffer(raw, np.int16).reshape(-1, 2)
    cut = opened[name][int(start * RATE) : int(end * RATE)].astype(np.float32) / 32768
    n = min(int(FADE * RATE), len(cut) // 2)
    if n:
        slope = np.linspace(0, 1, n, dtype=np.float32)[:, None]
        cut[-n:] *= slope[::-1]
    return cut


def local_effects():
    """Use only the original effect recipes from this checkout. Never fetch or repack an uploaded file."""
    make = FILES.parent / "make"
    sys.path.insert(0, str(make))
    import render
    from dsp import SR

    assert SR == RATE
    catalog = json.loads((make / "uploaded.json").read_text())["effects"]
    cache = Path("out/effect-preview").resolve()
    cache.mkdir(parents=True, exist_ok=True)
    cuts = {}
    for file, entries in catalog.items():
        for name, takes in entries.items():
            for i, (begin, end) in enumerate(takes):
                cuts.setdefault(file, []).append((begin, end, name, i))

    def synth(file, start, end):
        if file not in cuts:
            return np.zeros((1, 2), np.float32)
        length = max(1, round((end - start) * RATE))
        for begin, stop, name, index in cuts.get(file, []):
            if start < begin - 0.002 or end > stop + 0.002:
                continue
            here = Path.cwd()
            try:
                os.chdir(cache)
                take = cache / "out" / "takes" / f"{name}.{index}.npy"
                if not take.exists():
                    if name not in render.names() or render.one((name, index))[2] is None:
                        break
                offset = max(0, round((start - begin) * RATE))
                mono = np.load(take)[offset:offset + length]
            finally:
                os.chdir(here)
            opened[file] = True
            return np.repeat(mono[:, None], 2, axis=1)
        print(f"Skipped unmapped region {file} {start:.3f}", file=sys.stderr)
        return np.zeros((length, 2), np.float32)

    return synth


def faster(sound, speed):
    if abs(speed - 1) < 0.004 or len(sound) < 2:
        return sound
    at = np.arange(0, len(sound) - 1, speed)
    low = at.astype(int)
    part = (at - low)[:, None].astype(np.float32)
    return sound[low] * (1 - part) + sound[low + 1] * part


def aside(sound, pan):
    """A sound from the left (-1) or the right (1): it moves over, and a little stays on the other ear."""
    if not pan:
        return sound
    both = sound.mean(axis=1, keepdims=True)
    side = np.array([1 - max(0, pan) * 0.75, 1 + min(0, pan) * 0.75], np.float32)
    return both * side


def main(source, target):
    lines = [json.loads(line) for line in Path(source).read_text().splitlines() if line]
    head, rows = lines[0], lines[1:]
    began, length = head["began"], head["length"]
    mix = np.zeros((int(length * RATE) + 1, 2), np.float32)

    def lay(sound, at):
        first = int(round(at * RATE))
        if first < 0:
            sound, first = sound[-first:], 0
        n = min(len(sound), len(mix) - first)
        if n > 0:
            mix[first : first + n] += sound[:n]

    changes, tapes = {}, {}
    for row in rows:
        if "speeds" in row:  # a tape that somebody holds back: [[when, how fast], ...]
            tapes[row["n"]] = row["speeds"]
        elif "file" not in row:
            changes.setdefault(row["n"], []).append((row["t"] - began, row["loud"]))
    for row in rows:
        if "file" not in row:
            continue
        at = row["t"] - began
        if at > length:
            continue
        if not row["loop"]:
            if at + (row["to"] - row["from"]) / row["speed"] > 0 and row["loud"] > 0.002:
                lay(aside(faster(piece(row["file"], row["from"], row["to"]), row["speed"]), row["pan"]) * row["loud"], at)
            continue
        steps = [(at, row["loud"])] + changes.get(row["n"], [])
        if max(loud for _, loud in steps) < 0.002:
            continue
        one = aside(faster(piece(row["file"], row["from"], row["to"]), row["speed"]), row["pan"])
        first, last = max(0, int(at * RATE)), len(mix)
        when = np.arange(first, last) / RATE
        loud = np.interp(when, [t for t, _ in steps], [v for _, v in steps]).astype(np.float32)[:, None]
        spot = (np.arange(first, last) - int(at * RATE)) % len(one)
        if row["n"] in tapes:
            when_, fast = zip(*tapes[row["n"]])
            way = np.cumsum(np.interp(when, [t - began for t in when_], fast))
            spot = way.astype(int) % len(one)
            part = (way % 1)[:, None].astype(np.float32)
            mix[first:last] += (one[spot] * (1 - part) + one[(spot + 1) % len(one)] * part) * loud
            continue
        mix[first:last] += one[spot] * loud
    raw = mix.astype("<f4").tobytes()
    given = ["-f", "f32le", "-ac", "2", "-ar", str(RATE), "-i", "-"]
    told = subprocess.run(["ffmpeg", "-hide_banner", *given, "-af", "ebur128", "-f", "null", "-"], input=raw, check=True, capture_output=True).stderr.decode()
    loud = float(re.findall(r"I:\s+(-?[\d.]+) LUFS", told)[-1])
    # one step louder or quieter for all of it, so that quiet moments stay quiet; only the peaks are held down
    tame = f"volume={LOUD - loud:.2f}dB,alimiter=limit=0.84:attack=2:release=60:level=disabled"
    subprocess.run(["ffmpeg", "-y", "-v", "error", *given, "-af", tame, "-ar", "48000", target], input=raw, check=True)
    print(f"{target}: {length:.1f} s, {sum('file' in r for r in rows)} sounds from {len(opened)} files")


if "--recipes" in sys.argv[3:]:
    piece = local_effects()

main(sys.argv[1], sys.argv[2])
