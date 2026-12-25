"""One forging, from the first emblem to the beast: the screens of tools/ui on the real forge of tools/library.

    python3 tools/ui/forgefilm.py forgeFilm out/ui/forge.jpg 0.9 2.6 6.2 ...     a sheet of these seconds
    python3 tools/ui/forgefilm.py firstFilm out/ui/first.mp4                     the film, with the game's own sounds (about 6 minutes)

Scenes.forgeFilm (a usual forging) and Scenes.firstFilm (the very first one) in tools/ui/scenes.luau are what the player does. Every call it makes to the forge is written down, the
library's own tool draws the same calls in 3D, and the screens are laid over its pictures, frame by frame.
"""
import json
import os
import shutil
import subprocess
import sys
from pathlib import Path

os.chdir(Path(__file__).resolve().parents[2])
OUT = Path("out/ui")
WIDE, HIGH = 1280, 720
# what lies in the bowls and what comes out of the fire
STORIES = {
    "forgeFilm": {"forge": "usual", "luck": "ultra", "sure": "S", "lean": "fire", "loot": ["feather", "feather", "gem", "feather", "frostTear"],
                  "items": [{"kind": "beast", "id": "gatewarden", "rank": "S", "isNew": True, "star": 0, "factor": 1.1}], "taps": 0.3},
    # the forge rests: only pictures, nothing comes out of it
    "restFilm": {"forge": "usual", "luck": "none", "sure": "F", "lean": "air", "loot": ["feather", "feather", "gem"],
                 "items": [{"kind": "beast", "id": "emberhound", "rank": "F", "isNew": True, "star": 0, "factor": 1.1}], "taps": 0.3},
    "firstFilm": {"forge": "first", "lean": "fire", "loot": ["scrap"] * 4,
                  "items": [{"kind": "beast", "id": "emberhound", "rank": "F", "isNew": True, "star": 0, "factor": 1.1}], "taps": 0.7, "opens": [1.6, 2.6], "again": False},
}


def run(*what, quiet=True):
    done = subprocess.run([str(w) for w in what], capture_output=quiet, text=True)
    if done.returncode:
        sys.exit(f"{what[0]} failed: {done.stdout}{done.stderr}"[-2000:])
    return done.stdout


def draw(jobs):
    """Several pictures or films at the same time."""
    going = [subprocess.Popen([str(w) for w in job], stdout=subprocess.DEVNULL) for job in jobs]
    if any(p.wait() for p in going):
        sys.exit("a picture could not be drawn")


def play(screens, story, shots=None):
    """Lets the library's tool do what the player did, and returns its scene."""
    plan = STORIES[story] | {
        "source": "forge", "short": True, "bright": True, "device": "mouse", "size": [WIDE, HIGH], "labels": False, "columns": 1,
        "calls": [[max(0.01, c[0]), *[v for v in c[1:] if v is not None]] for c in screens["notes"]["calls"]],
    }
    if shots:
        plan["shots"] = [{"at": t} for t in shots]
    else:
        plan |= {"fps": 30, "to": 60, "hold": 3.4, "wipe": True, "sounds": str(OUT / "forge-heard.txt")}
    (OUT / "forge-plan.json").write_text(json.dumps(plan))
    print(run("tools/bin/lune", "run", "tools/library/play", "--", OUT / "forge-plan.json", OUT / "forge-scene.json").strip())
    return json.loads((OUT / "forge-scene.json").read_text())


def sheet(screens, story, target, times):
    scene = play(screens, story, times)
    jobs = []
    for i, cell in enumerate(scene["cells"]):
        name = OUT / f"forge-shot{i}"
        (name.with_suffix(".json")).write_text(json.dumps(scene | {"cells": [cell | {"label": ""}]}))
        jobs.append(["node", "tools/library/shoot.js", name.with_suffix(".json"), name.with_suffix(".jpg")])
    for i in range(0, len(jobs), 4):
        draw(jobs[i : i + 4])
    pictures = []
    for i, t in enumerate(times):
        frame = min(int(t * 30), len(screens["frames"]) - 1)
        one = OUT / f"forge-over{i}.json"
        one.write_text(json.dumps(screens | {"frames": [screens["frames"][frame]], "backs": [str(OUT / f"forge-shot{i}.jpg")], "notes": None}))
        pictures += [one, one.with_suffix(".jpg")]
    run("node", "tools/ui/shoot.js", *pictures)
    rows = (len(times) + 1) // 2
    run("ffmpeg", "-y", "-v", "error", *[w for p in pictures[1::2] for w in ("-i", p)], "-filter_complex",
        "".join(f"[{i}]scale={WIDE}:{HIGH}[a{i}];" for i in range(len(times))) + "".join(f"[a{i}]" for i in range(len(times)))
        + f"xstack=inputs={len(times)}:layout=" + "|".join(f"{(i % 2) * WIDE}_{(i // 2) * HIGH}" for i in range(len(times))) + ":fill=black", "-q:v", "3", target)
    print(f"{target}: {len(times)} pictures in {rows} rows")


def film(screens, story, target):
    scene = play(screens, story)
    over = len(screens["frames"])
    solid, backs, silent, heard = OUT / "forge-3d.mp4", OUT / "forge3d", OUT / "forge-silent.mp4", OUT / "forge-heard.txt"
    # a long scene does not fit into one browser, so four of them draw a quarter each
    parts, each = [OUT / f"forge-part{i}.json" for i in range(4)], -(-len(scene["frames"]) // 4)
    for i, part in enumerate(parts):
        part.write_text(json.dumps(scene | {"frames": scene["frames"][i * each : (i + 1) * each]}))
    draw([["node", "tools/library/shoot.js", part, part.with_suffix(".mp4"), 1] for part in parts])
    (OUT / "forge-parts.txt").write_text("".join(f"file '{part.with_suffix('.mp4').name}'\n" for part in parts))
    run("ffmpeg", "-y", "-v", "error", "-f", "concat", "-i", OUT / "forge-parts.txt", "-c", "copy", solid)
    shutil.rmtree(backs, ignore_errors=True)
    backs.mkdir()
    run("ffmpeg", "-y", "-v", "error", "-i", solid, "-frames:v", over, "-q:v", "2", backs / "%04d.jpg")
    drawn = screens | {"backs": [str(backs / f"{i + 1:04d}.jpg") for i in range(over)], "notes": None}
    (OUT / "forge-over.json").write_text(json.dumps(drawn))
    run("node", "tools/ui/shoot.js", OUT / "forge-over.json", OUT / "forge-over.mp4")
    # the screens leave when the fire is lit; from there on the show is alone
    run("ffmpeg", "-y", "-v", "error", "-i", OUT / "forge-over.mp4", "-i", solid, "-filter_complex",
        f"[0:v]scale={WIDE}:{HIGH},setsar=1[a];[1:v]trim=start_frame={over},setpts=PTS-STARTPTS,scale={WIDE}:{HIGH},setsar=1[b];[a][b]concat=n=2:v=1[v]",
        "-map", "[v]", "-c:v", "libx264", "-pix_fmt", "yuv420p", "-crf", "19", silent)
    with heard.open("a") as file:  # what the screens play, under what the solid forge plays
        for t, name, volume, pitch in screens["notes"]["sounds"]:
            file.write(f"{max(0, t):.3f}\t{name}\t{volume or 1}\t{pitch or 1}\n")
    print(run("python3", "tools/library/mix.py", heard, silent, target).strip())
    print(f"{target}: {len(scene['frames']) / 30:.1f} s")


def main(story, target, *times):
    OUT.mkdir(parents=True, exist_ok=True)
    run("tools/bin/rojo", "build", "default.project.json", "-o", "dist/library.rbxl")
    shutil.copy("dist/library.rbxl", "dist/ui.rbxl")
    print(run("tools/bin/lune", "run", "tools/ui/stage", story, "film", OUT / f"{story}.json", "film").strip())
    screens = json.loads((OUT / f"{story}.json").read_text())
    if times:
        sheet(screens, story, target, [float(t) for t in times])
    else:
        film(screens, story, target)


main(*sys.argv[1:])
