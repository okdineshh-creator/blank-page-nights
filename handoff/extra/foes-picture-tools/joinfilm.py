"""Joins beasts to one film: each one close (entrance and victory), then its ultimate in the real game. One song under all.

    python3 ~/foes/joinfilm.py out.mp4 "id|Name|Tier|colour|name of the ultimate" ...
Needs /tmp/beastfilm/p/<id>.mp4 (close shots, 1.4 s + 1.6 s) and ~/bpn/out/f_<id>.mp4 with its .sounds (tools/battle.sh).
"""
import json, re, subprocess, sys, tempfile
from pathlib import Path

CLOSE, HAPPY, FROM, FIGHT = 3.0, 1.4, 1.0, 3.4  # seconds: the close part, when its second shot begins, the piece of the fight
TAIL, SONG = 0.35, -7.5  # how long a sound may ring on into the next part, how far the song stays below the blows (dB)
BOLD, SEMI = "/usr/share/fonts/opentype/inter/InterDisplay-Bold.otf", "/usr/share/fonts/opentype/inter/Inter-SemiBold.otf"
GAME = Path.home() / "bpn"
out, jobs = sys.argv[1], [j.split("|") for j in sys.argv[2:]]
tmp = Path(tempfile.mkdtemp())
sounds = (GAME / "src/shared/Content/Sounds.luau").read_text()

def run(*a):
    subprocess.run([str(x) for x in a], check=True)

def named(name):
    """file, first piece, pitch and loudness of one of the game's sounds"""
    m = re.search(r'\["' + re.escape(name) + r'"\] = \{ file = "([^"]+)", cuts = \{ \{ ([\d.]+), ([\d.]+) \}(.*)', sounds)
    if not m:
        return None
    word = lambda k, d: float((re.search(k + r" = ([\d.]+)", m[4]) or [0, d])[1])
    return m[1], float(m[2]), float(m[3]), word("pitch", 1), word("volume", 1)

def close(id):
    """the sounds of the two close shots, from the cues of the beast's own animations"""
    look, rows = (GAME / f"src/shared/Looks/Beasts/{id}.luau").read_text(), []
    for clip, start, end in ("appear", 0, HAPPY), ("happy", HAPPY, CLOSE):
        body = look[look.index(f'clip("{clip}"'):]
        cues = re.search(r"cues = \{ (\{.*?\}) \}", body)
        for t, word in re.findall(r'\{ ([\d.]+), "([\w.]+)" \}', cues[1] if cues else ""):
            got = named(f"{id}.{word}") or named(word) or named("foe.step" if word in ("land", "step") else "")
            if got and float(t) < end - start:
                rows.append({"n": len(rows), "t": start + float(t), "file": got[0], "from": got[1], "to": got[2], "speed": got[3], "loud": 0.5 * got[4], "pan": 0, "loop": False})
    return rows

def sound(name, rows, began, length):
    path = tmp / f"{name}.sounds"
    path.write_text("\n".join(json.dumps(r) for r in [{"began": began, "length": length}, *rows]) + "\n")
    return subprocess.Popen(["python3", str(GAME / "tools/view/sound.py"), str(path), str(tmp / f"{name}.wav")])

def text(font, words, size, color, up):
    return f"drawtext=fontfile={font}:text='{words}':fontsize={size}:fontcolor={color}:x=44:y=h-{up}:shadowcolor=black@0.9:shadowx=2:shadowy=2"

def picture(name, source, start, length, look):
    return subprocess.Popen(["ffmpeg", "-y", "-v", "error", "-ss", str(start), "-i", str(source), "-t", str(length), "-an", "-vf", look,
        "-c:v", "libx264", "-preset", "medium", "-crf", "24", "-pix_fmt", "yuv420p", "-r", "24", str(tmp / f"{name}.mp4")])

work, parts, at = [], [], 0.0
whole = (CLOSE + FIGHT) * len(jobs)
for i, (id, name, tier, color, ultimate) in enumerate(jobs):
    clip = GAME / f"out/f_{id}"
    head, *rows = [json.loads(l) for l in Path(f"{clip}.sounds").read_text().splitlines() if l]
    songs = {r["n"] for r in rows if str(r.get("file", "")).startswith("bpn-music")}
    if i == 0:
        work.append(sound("song", [r for r in rows if r["n"] in songs], head["began"], whole))
    work += [sound(f"c{i}", close(id), 0, CLOSE + TAIL), sound(f"f{i}", [r for r in rows if r["n"] not in songs], head["began"] + FROM, FIGHT + TAIL)]
    fade = f",fade=t=out:st={FIGHT - 0.5}:d=0.5" if i == len(jobs) - 1 else ""
    work.append(picture(f"c{i}", f"/tmp/beastfilm/p/{id}.mp4", 0, CLOSE, text(BOLD, name, 46, "white", 114) + "," + text(SEMI, tier, 27, color, 62)))
    work.append(picture(f"f{i}", f"{clip}.mp4", FROM, FIGHT, text(BOLD, ultimate, 34, "white", 98) + "," + text(SEMI, "Ultimate", 24, color, 58) + fade))
    parts += [(f"c{i}", at, CLOSE), (f"f{i}", at + CLOSE, FIGHT)]
    at += CLOSE + FIGHT
assert all(p.wait() == 0 for p in work), "one part failed"

(tmp / "list.txt").write_text("".join(f"file '{tmp}/{n}.mp4'\n" for n, _, _ in parts))
run("ffmpeg", "-y", "-v", "error", "-f", "concat", "-safe", "0", "-i", tmp / "list.txt", "-c", "copy", tmp / "v.mp4")
inputs, graph = ["-i", tmp / "song.wav"], f"[0:a]volume={SONG}dB,afade=t=in:d=0.15,afade=t=out:st={whole - 1.2}:d=1.2[s];"
for k, (name, start, length) in enumerate(parts):
    inputs += ["-i", tmp / f"{name}.wav"]
    quiet = "volume=-4dB," if name[0] == "c" else ""
    graph += f"[{k + 1}:a]{quiet}afade=t=in:d=0.02,afade=t=out:st={length}:d={TAIL},adelay={round(start * 1000)}:all=1[p{k}];"
graph += "[s]" + "".join(f"[p{k}]" for k in range(len(parts))) + f"amix=inputs={len(parts) + 1}:normalize=0:duration=first,atrim=0:{whole}[m]"
run("ffmpeg", "-y", "-v", "error", *inputs, "-filter_complex", graph, "-map", "[m]", tmp / "mix.wav")
told = subprocess.run(["ffmpeg", "-hide_banner", "-i", str(tmp / "mix.wav"), "-af", "ebur128", "-f", "null", "-"], check=True, capture_output=True).stderr.decode()
loud = float(re.findall(r"I:\s+(-?[\d.]+) LUFS", told)[-1])
run("ffmpeg", "-y", "-v", "error", "-i", tmp / "v.mp4", "-i", tmp / "mix.wav", "-map", "0:v", "-map", "1:a", "-c:v", "copy",
    "-af", f"volume={-14.5 - loud:.2f}dB,alimiter=limit=0.84:attack=2:release=60:level=disabled", "-ar", "48000", "-c:a", "aac", "-b:a", "192k", "-shortest", "-movflags", "+faststart", out)
print(out, f"{whole:.1f} s, mix was {loud} LUFS")
