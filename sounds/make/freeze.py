"""After files were posted for upload: freeze.py <Sounds.luau>  writes their timings into uploaded.json. They are never packed again."""
import json
import re
import sys

done = json.load(open("uploaded.json"))
for line in open(sys.argv[1]):
    m = re.match(r'\s*(?:\["([\w.]+)"\]|(\w+)) = \{ file = "(bpn-effects-\d+)", cuts = \{ (.*?) \} \}?', line)
    if m and m[3] not in ("bpn-effects-1", "bpn-effects-2"):
        cuts = [[float(a), float(b)] for a, b in re.findall(r"\{ ([\d.]+), ([\d.]+) \}", line)]
        done["effects"].setdefault(m[3], {})[m[1] or m[2]] = cuts
for new in ("music5.json", "music67.json"):
    for name, t in json.load(open(new)).items():
        old = done["music"][name]
        if old["file"] != t["file"]:
            done["music"][name] = t | {"spare": {"file": old["file"], "layers": old["layers"]}}
json.dump(done, open("uploaded.json", "w"))
print({f: len(s) for f, s in done["effects"].items()}, {n: t["file"] for n, t in done["music"].items()})
