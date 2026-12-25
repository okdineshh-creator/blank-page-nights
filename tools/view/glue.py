"""Puts a film together that several machines have recorded side by side (loop.luau part=1/3 and so on).

    python3 tools/view/glue.py out/battle 3        reads out/battle.1.json, .frames, .screens, .sounds and so on
"""
import json
import shutil
import sys
from pathlib import Path

name, many = Path(sys.argv[1]), int(sys.argv[2])
parts = [name.with_name(f"{name.name}.{k + 1}") for k in range(many)]


def file(path, end):
    return path.with_name(path.name + end)


count = 0
for end in (".frames", ".screens"):
    with open(file(name, end), "wb") as out:
        for part in parts:
            with open(file(part, end), "rb") as piece:
                shutil.copyfileobj(piece, out)
            if end == ".screens":  # these have no line end after the last picture
                out.write(b"\n")
scene = json.loads(file(parts[0], ".json").read_text())
scene["count"] = sum(json.loads(file(part, ".json").read_text())["count"] for part in parts)
scene["frames"] = name.name + ".frames"
file(name, ".json").write_text(json.dumps(scene))
shutil.copy(file(parts[-1], ".sounds"), file(name, ".sounds"))  # the last machine has heard the whole film
for part in parts:
    for end in (".json", ".frames", ".screens", ".sounds"):
        file(part, end).unlink()
print(f"{name}: {scene['count']} pictures from {many} machines")
