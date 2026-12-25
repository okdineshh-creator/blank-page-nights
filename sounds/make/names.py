"""Every sound name used anywhere in the client, and whether the list or the words know it."""
import re, sys, glob, os
root = sys.argv[1]
text = open(f"{root}/src/shared/Content/Sounds.luau").read()
lst = set(re.findall(r'^\t{1,2}\["([^"]+)"\] = \{ (?:file = "[^"]+", )?cuts', text, re.M)) | set(re.findall(r'^\t{1,2}(\w+) = \{ (?:file = "[^"]+", )?cuts', text, re.M))
wordpart = text.split("words = {")[1].split("music = {")[0]
words = set(re.findall(r'^\t\t(\w+) = "', wordpart, re.M)) | set(re.findall(r'^\t\t\["([^"]+)"\] = "', wordpart, re.M))
used = {}
for p in glob.glob(f"{root}/src/client/**/*.luau", recursive=True):
    s = open(p).read()
    for pat in (r'"sound",\s*"([^"]+)"', r'Sound\.play\(\s*"([^"]+)"', r'[sS]ound\(\s*"([^"]+)"', r'sound\s*=\s*"([^"]+)"', r':play\("(\w+\.\w+[^"]*)"'):
        for n in re.findall(pat, s):
            used.setdefault(n, set()).add(os.path.relpath(p, f"{root}/src/client"))
missing = {}
for n, where in sorted(used.items()):
    m = re.match(r"^(\w+)\.([A-Za-z]+)\d*\.?([A-Za-z]*)$", n)
    ok = n in lst or n in ("hush", "hush.long", "time.stop", "time.go") or (m and m.group(2).lower() in words)
    if not ok:
        missing[n] = where
print(len(lst), "in the list,", len(words), "words,", len(used), "names used,", len(missing), "unknown")
for n, w in missing.items():
    print("  ", n, sorted(w))
voices = sorted(n for n in used if re.search(r"\.(cry|roar|voice|end|call|shout|hurt)", n))
print("voices already used:", voices)
