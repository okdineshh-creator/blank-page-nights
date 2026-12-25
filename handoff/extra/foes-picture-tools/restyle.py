# restyle.py <Knights|Bosses> <id> new_model.luau  : swaps the model part of a look file, keeps clips and aura
import sys, re, os, shutil
kind, i, new = sys.argv[1:4]
p = os.path.expanduser(f"~/bpn/src/shared/Looks/{kind}/{i}.luau")
old_dir = os.path.expanduser("~/foes/old"); os.makedirs(old_dir, exist_ok=True)
keep = f"{old_dir}/{i}.luau"
if not os.path.exists(keep): shutil.copy(p, keep)
t = open(keep).read()
# the clip part starts at the first "s:clip(" line, going back over comments and locals to the marker
m = re.search(r"\n[^\n]*(─+ clips ─+|-- clips|-- ─+ moves)[^\n]*\n", t)
if m: start = m.start() + 1
else:
    first = t.index("s:clip(")
    start = t.rfind("\n\n", 0, first) + 1
head = open(new).read()
open(p, "w").write(head.rstrip() + "\n\n" + t[start:].lstrip("\n"))
print(i, "lines", len(open(p).read().splitlines()))
