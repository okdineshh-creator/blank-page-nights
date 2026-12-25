"""Writes src/shared/Content/Sounds.luau: every sound, and where it is in the uploaded files.
uploaded.json holds the timings of the files that are already online. They must never change, so those files are not
packed again. Sounds that are not in there go into a new file.   render.py first, then pack.py <project folder>"""
import glob
import json
import os
import subprocess
import sys
import zlib

import numpy as np

import render
from dsp import SR, UPLOAD, count, fit, level
from onset import late
from parts import bar
from words import BORROWED, LENT, WORDS

GAP = 0.14  # silence between two pieces
LONGEST = 415  # seconds in one file
HEAD = 1.0  # the file starts with one clean tock at 0.5 s: the Studio check uses it to measure the timing


DONE = json.load(open("uploaded.json"))
NEW = "bpn-effects-4"
NEXT = "bpn-effects-8"  # where a new recording goes: 1 to 7 are closed. It has to be uploaded, and stands in Sounds.files without a number until then
# Where three of the older endless sounds go round: two points of their closed file at which the wave is the same.
# At their own ends it jumps a little, and that was a faint tick every four seconds.
SEAM = {"seal.hum": (38.774, 42.7195), "devil.aura": (345.4427, 349.3524), "forge.boil": (241.4472, 245.05)}
AIR_SEAM = {"chimewick": (28.5035, 53.5276)}  # the same for the background of a place
SERIOUS = "bpn-effects-5"  # the voices that were made a second time, see grim.py


def pack(names, file):
    """All takes of these sounds behind each other in a new file, and where each one is."""
    parts = [np.zeros(count(0.5)), fit(level(bar(np.random.default_rng(1), 1318.5, 0.3, 0.3, 0.6), -16), HEAD - 0.5)]
    at = HEAD
    cuts = {}
    for name in names:
        cuts[name] = []
        for i in range(render.names()[name]["takes"]):
            x = np.load(f"out/takes/{name}.{i}.npy")
            if render.names()[name]["play"].get("long"):  # goes round and round: its own ends stand on both sides, so the file format keeps them clean
                lap = count(0.1)
                parts += [x[-lap:], x, x[:lap], np.zeros(count(GAP))]
                cuts[name].append((round(at + lap / SR, 4), round(at + (lap + len(x)) / SR, 4)))
                at += (len(x) + 2 * lap + count(GAP)) / SR
                continue
            parts += [x, np.zeros(count(GAP))]
            cuts[name].append((round(at, 3), round(at + len(x) / SR + 0.02, 3)))
            at += (len(x) + count(GAP)) / SR
    assert at < LONGEST, f"{file} has {at:.0f} s: Roblox takes 7 minutes at most"
    print(f"{file}: {at:.0f} s, {save(np.concatenate(parts), file):.1f} MB, {len(cuts)} sounds")
    return cuts


def save(x, name):
    """x: samples or samples x 2. Vorbis keeps the timing to the sample, MP3 would shift it."""
    os.makedirs(UPLOAD, exist_ok=True)
    two = 1 if x.ndim == 1 else 2
    raw = (np.clip(x, -1, 1) * 32767).astype("<i2").tobytes()
    subprocess.run(
        ["ffmpeg", "-v", "error", "-y", "-f", "s16le", "-ar", str(SR), "-ac", str(two), "-i", "-", "-c:a", "libvorbis", "-q:a", "7", "-map_metadata", "-1", f"{UPLOAD}/{name}.ogg"],
        input=raw, check=True,
    )
    return os.path.getsize(f"{UPLOAD}/{name}.ogg") / 1e6


def sec4(a):
    return f"{a:.4f}".rstrip("0").rstrip(".")


def lua(value):
    if isinstance(value, bool):
        return "true" if value else "false"
    if isinstance(value, list):
        return "{ " + ", ".join(map(lua, value)) + " }"
    if isinstance(value, dict):
        return "{ " + ", ".join(f"{key(k)} = {lua(v)}" for k, v in value.items()) + " }"
    return f"{value:g}" if isinstance(value, (int, float)) else f'"{value}"'


KEYWORDS = "and break do else elseif end false for function if in local nil not or repeat return then true until while".split()


def key(name):
    return name if name.isidentifier() and name not in KEYWORDS else f'["{name}"]'


def main(project):
    cuts, home, sounds = {}, {}, dict(render.names())

    def put(file, some):
        for name, where in some.items():
            if name in cuts:  # made a second time: the first one stays as its stand-in
                old = f"old.{name}"
                cuts[old], home[old] = cuts[name], home[name]
                sounds[old] = sounds[name]
                sounds[name] = sounds[name] | {"play": sounds[name]["play"] | {"spare": old}}
            cuts[name], home[name] = where, file

    for file, some in DONE["effects"].items():
        put(file, some)
    if SERIOUS not in DONE["effects"]:
        from grim import AGAIN

        new = [name for name in render.names() if name not in cuts and name not in AGAIN]
        if new:
            put(NEW, pack(new, NEW))
        put(SERIOUS, pack(AGAIN, SERIOUS))
    else:
        new = [name for name in render.names() if name not in cuts]
        if new:
            put(NEXT, pack(new, NEXT))
    cuts |= {name: [where] for name, where in SEAM.items()}
    tracks, places = DONE["music"], DONE["places"] | AIR_SEAM
    for name, t in (json.load(open("music67.json")) if os.path.exists("music67.json") else {}).items():
        old = tracks[name]
        if old["file"] != t["file"]:  # the song that is there now plays while the new file is not uploaded
            tracks[name] = t | {"spare": {"file": old["file"], "layers": old["layers"]}}
    files = sorted(set(home.values())) + ["bpn-places"] + sorted({f["file"] for t in tracks.values() for f in (t, t.get("spare", t))})
    rows = {file: [] for file in sorted(set(home.values()))}
    own = [name for name in LENT if name in sounds]  # it has its own recording now: the borrowed one plays until the file is uploaded
    for name in own:
        sounds[name] = sounds[name] | {"play": sounds[name]["play"] | {"spare": f"old.{name}"}}
    lent = {f"old.{name}" if name in own else name: what for name, what in LENT.items()}
    for name, e in sounds.items():
        list_ = ", ".join(f"{{ {sec4(a)}, {sec4(b)} }}" if name in SEAM else f"{{ {a:g}, {b:g} }}" for a, b in cuts[name])
        extra = "".join(f", {k} = {lua(v)}" for k, v in e["play"].items())
        rows[home[name]].append(f"\t{key(name)} = {{ file = \"{home[name]}\", cuts = {{ {list_} }}{extra} }},")
    for name, (other, play) in lent.items():
        if play.pop("like", False):  # played the way the lent sound is played, only higher or lower
            same = sounds[other]["play"]
            play = same | play | {"volume": round(play["volume"] * same.get("volume", 1), 3), "pitch": round(play["pitch"] * same.get("pitch", 1), 3)}
            play = {k: v for k, v in play.items() if not (k == "volume" and v == 1) and not (k == "pitch" and v == 1)}
        skip = play.pop("skip", 0)  # seconds that are left out at the start of every piece
        list_ = ", ".join(f"{{ {sec4(a)}, {sec4(b)} }}" if other in SEAM else f"{{ {a + skip:g}, {b:g} }}" for a, b in cuts[other])
        extra = "".join(f", {k} = {lua(v)}" for k, v in play.items())
        rows[home[other]].append(f"\t{key(name)} = {{ file = \"{home[other]}\", cuts = {{ {list_} }}{extra} }}, -- pieces of {other}")
    part = {file: file.removeprefix("bpn-").replace("-", "") for file in rows}  # bpn-effects-1 is the table effects1
    tables = "\n".join(f"local {part[file]}: Rows = {{\n{chr(10).join(some)}\n}}" for file, some in rows.items())
    words = [f"\t\t{key(w)} = \"{name}\"," for name, line in WORDS.items() for w in line.split()]
    slow = {name: skip for name, (_, skip, _, _) in late(project)[0].items() if name not in LENT}  # a lent one says itself what it leaves out
    slow |= {name: slow[other] for name, (other, _) in LENT.items() if other in slow and name.split(".")[0] in BORROWED}
    skips = [f"\t\t{key(name)} = {{ {', '.join(f'{v:g}' for v in skip)} }}," for name, skip in sorted(slow.items())]
    known = set(cuts)
    assert not [n for n in WORDS if n not in known], [n for n in WORDS if n not in known]
    assert len(words) == len({w.split()[0] for w in words}), "a word stands twice"
    songs = []
    def regions(t):
        return ", ".join(f"{k} = {{ {sec4(a)}, {sec4(b)} }}" for k, (a, b) in t["layers"].items())

    for name, t in tracks.items():
        spare = f", spare = {{ file = \"{t['spare']['file']}\", layers = {{ {regions(t['spare'])} }} }}" if "spare" in t else ""
        songs.append(f"\t\t{key(name)} = {{ file = \"{t['file']}\", volume = {t['volume']:g}, place = {lua(t['place'])}, layers = {{ {regions(t)} }}{spare} }},")
    air = [f"\t\t{key(name)} = {{ {sec4(a)}, {sec4(b)} }}," for name, (a, b) in places.items()]
    text = f"""--!strict
-- Every sound and song by name. All of them are our own, made in code by sounds/*.py, which also writes this file:
-- change the recipes there, not the numbers here. How to upload the files: sounds/HOW_TO_UPLOAD.md.

export type Entry = {{
	file: string,
	cuts: {{ {{ number }} }}, -- where it is in the file, from and to in seconds. More than one = pick any
	volume: number?,
	most: number?, -- this many at the same time, usually 4
	weight: number?, -- important sounds push out light ones when it gets crowded, usually 1
	gap: number?, -- not again within this many seconds, usually 0.03
	climb: boolean?, -- fast repeats walk up the scale
	chain: number?, -- many at once come one after the other, `gap` apart. No more than this many seconds may be waiting
	pitch: number?, -- its own pitch, usually 1
	long: boolean?, -- made to go round and round, see `seconds` in Sound.play
	tune: boolean?, -- a clean note, so its pitch does not wander
	reach: number?, -- heard this many times further than others
	spare: string?, -- the sound that plays while the file above is not uploaded
	also: {{ {{ at: number, name: string, pitch: number?, volume: number? }} }}?, -- and these with it, `at` seconds later
}}
export type Track = {{
	file: string, volume: number,
	place: boolean, -- the music of a place. Anything else is a show, and the place's music comes back after it
	layers: {{ [string]: {{ number }} }}, -- calm, fight and boss: same length, they play on top of each other
	spare: {{ file: string, layers: {{ [string]: {{ number }} }} }}?, -- plays while the file above is not uploaded
}}
type Rows = {{ [string]: Entry }}

-- One table for each uploaded file: a single one with every sound is too much for the type checker.
{tables}

local list: Rows = {{}}
for _, rows in {{ {", ".join(part.values())} }} do
	for name, row in rows do
		list[name] = row
	end
end

return {{
	-- The asset id of each uploaded file, like "rbxassetid://123". While one is empty the game looks for a Sound with
	-- that name in Workspace or SoundService.
	files = {{
{chr(10).join(f'		["{f}"] = "",' for f in files)}
	}} :: {{ [string]: string }},

	list = list,

	-- These begin with a run-up, but are only played on the moment of a blow: seconds to leave out, for each cut.
	late = {{
{chr(10).join(skips)}
	}} :: {{ [string]: {{ number }} }},

	-- Creatures may call a sound "<their id>.<word>", their animations just "<word>". These are the words.
	-- Each creature gets its own pitch.
	words = {{
{chr(10).join(words)}
	}} :: {{ [string]: string }},

	music = {{
{chr(10).join(songs)}
	}} :: {{ [string]: Track }},

	-- The life in the background of each place: birds, wind, water, far bells. From and to in "bpn-places".
	air = {{
{chr(10).join(air)}
	}} :: {{ [string]: {{ number }} }},
}}
"""
    path = os.path.join(project, "src/shared/Content/Sounds.luau")
    old = open(path).read() if os.path.exists(path) else ""
    for f in files:  # ids that were already filled in stay
        marker = f'["{f}"] = "'
        if marker in old:
            keep = old.split(marker)[1].split('"')[0]
            text = text.replace(f'["{f}"] = ""', f'["{f}"] = "{keep}"')
    open(path, "w").write(text)
    print("wrote", path, len(text), "bytes")


if __name__ == "__main__":
    main(sys.argv[1])
