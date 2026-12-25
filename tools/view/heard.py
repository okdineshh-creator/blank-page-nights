"""Turns the moments of a short preview into the list of sounds that tools/view/sound.py mixes.

    python3 tools/view/heard.py out/aura-sounds.json out/aura.sounds 13.4 city 1.1:12.6:0.85

The first file is a list of { t, name, volume } as tools/lune/ingame.luau writes it. Then come the target, the length of the
film in seconds, the music of a place (Content/Sounds, "none" for no music) and when the tape is held back: from:to:speed.
"""
import json
import math
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
TEXT = (ROOT / "src/shared/Content/Sounds.luau").read_text()
LOUD, MUSIC, AIR = 0.66, 0.75, 0.75  # as in Controllers/Sound


def number(row, key, usual):
    found = re.search(r"\b" + key + r" = (-?[\d.]+)", row)
    return float(found.group(1)) if found else usual


def entry(name):
    found = re.search(r"^\t(?:\[\"" + re.escape(name) + r"\"\]|" + re.escape(name) + r") = \{(.*)\},", TEXT, re.M)
    if not found:
        raise SystemExit(f"no sound called {name}")
    row, _, also = found.group(1).partition("also = ")
    cuts = [(float(a), float(b)) for a, b in re.findall(r"\{ ([\d.]+), ([\d.]+) \}", row)]
    more = [(float(at), other, number(rest, "pitch", 1), number(rest, "volume", 1)) for at, other, rest in re.findall(r"\{ at = ([\d.]+), name = \"([^\"]+)\"([^}]*)\}", also)]
    return {
        "file": re.search(r"file = \"([^\"]+)\"", row).group(1), "cuts": cuts, "pitch": number(row, "pitch", 1), "volume": number(row, "volume", 1),
        "long": "long = true" in row, "tune": "tune = true" in row, "also": more,
    }


def main(source, target, length, place, held):
    length = float(length)
    a, b, slow = (float(x) for x in held.split(":"))

    def tape(t):  # the speed of the tape, as Sound.slow lets it glide
        if t < a:
            return 1.0
        down = slow + (1 - slow) * math.exp(-5 * (min(t, b + 0.35) - a))
        return down if t <= b + 0.35 else 1 + (down - 1) * math.exp(-5 * (t - b - 0.35))

    rows, turns = [], {}

    def start(t, name, pitch, volume, till=None):
        one = entry(name)
        k = turns[name] = turns.get(name, -1) + 1
        cut = one["cuts"][k % len(one["cuts"])]
        speed = one["pitch"] * pitch * (tape(t) if one["tune"] else 1)
        rows.append({
            "t": round(t, 3), "n": len(rows) + 1, "file": one["file"], "from": cut[0], "to": cut[1], "speed": round(speed, 4),
            "loud": 0 if one["long"] else round(LOUD * one["volume"] * volume, 4), "pan": 0, "loop": one["long"],
        })
        if one["long"]:
            n, top = len(rows), LOUD * one["volume"] * volume
            rows.append({"t": round(t + 1.2, 3), "n": n, "loud": round(top, 4)})
            rows.append({"t": round(till, 3), "n": n, "loud": round(top, 4)})
            rows.append({"t": round(till + 1, 3), "n": n, "loud": 0})
        for at, other, higher, louder in one["also"]:
            start(t + at, other, pitch * higher, volume * louder)

    for row in json.loads(Path(source).read_text()):
        start(row["t"], row["name"], 1, row["volume"], b)
    if place != "none":
        found = re.search(r"^\t\t" + place + r" = \{ file = \"([^\"]+)\", volume = ([\d.]+).*?calm = \{ ([\d.]+), ([\d.]+) \}", TEXT, re.M)
        n = len(rows) + 1
        rows.append({"t": 0, "n": n, "file": found.group(1), "from": float(found.group(3)), "to": float(found.group(4)), "speed": 1, "loud": round(float(found.group(2)) * MUSIC, 4), "pan": 0, "loop": True})
        rows.append({"t": 0, "n": n, "speeds": [[round(i / 20, 2), round(tape(i / 20), 4)] for i in range(int(length * 20) + 2)]})
        air = re.search(r"^\t\t" + place + r" = \{ ([\d.]+), ([\d.]+) \}", TEXT, re.M)
        if air:
            rows.append({"t": 0, "n": n + 1, "file": "bpn-places", "from": float(air.group(1)), "to": float(air.group(2)), "speed": 1, "loud": AIR, "pan": 0, "loop": True})
    head = {"began": 0, "length": length}
    Path(target).write_text("\n".join(json.dumps(row) for row in [head, *rows]))
    print(f"{target}: {len(rows)} lines")


main(*sys.argv[1:])
