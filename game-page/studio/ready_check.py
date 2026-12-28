# ready_check.py [--zip] : checks the folder ready-to-upload against the approved pictures, Roblox's limits and our word list.
# With --zip it first packs the folder again. Needs only Python and pillow. Wait ten seconds after writing files, the shared folder is slow.
import os, io, re, sys, time, zipfile
from PIL import Image, ImageChops
G = os.path.dirname(os.path.dirname(os.path.abspath(__file__))) + "/"
D, Z = G + "ready-to-upload/", G + "blank-page-nights-game-page.zip"
# the file in the folder -> the approved picture it must be equal to
approved = {"icon.png": "icon-1-ember-hound", "thumbnail-1.png": "thumbnail-1-new-main", "thumbnail-2.png": "thumbnail-2-the-boss",
            "thumbnail-3.png": "thumbnail-3-the-four", "thumbnail-4.png": "thumbnail-4-the-leap", "thumbnail-5.png": "thumbnail-5-the-aurora"}
names = ["0-steps.md", "icon.png", "name.txt", "promotional-text.txt", "description.txt", *[f"thumbnail-{i}.png" for i in range(1, 6)], "alt-text.txt"]
if "--zip" in sys.argv:
    buf = io.BytesIO()
    with zipfile.ZipFile(buf, "w") as z:
        for n in names:
            i = zipfile.ZipInfo("blank-page-nights-game-page/" + n, date_time=time.localtime()[:6]); i.external_attr = 0o644 << 16
            i.compress_type = zipfile.ZIP_STORED if n.endswith(".png") else zipfile.ZIP_DEFLATED; z.writestr(i, open(D + n, "rb").read())
    open(Z, "wb").write(buf.getvalue()); print("zip written,", os.path.getsize(Z), "bytes"); time.sleep(12)
bad = 0
def ok(c, t):
    global bad
    bad += not c; print(("ok  " if c else "BAD ") + t)
z = zipfile.ZipFile(Z); ok(z.testzip() is None, "zip opens, every file whole")
inz = {os.path.basename(n): z.read(n) for n in z.namelist()}
ok(sorted(inz) == sorted(names), f"zip holds {len(inz)} files"); ok(sorted(os.listdir(D)) == sorted(names), "folder holds the same files")
def load(f):
    m = Image.open(f); m.load(); return m
for n in names:
    b = open(D + n, "rb").read(); ok(b == inz[n], f"{n}: folder and zip identical, {len(b) // 1024} KB")
    if n in approved:
        a, g = load(io.BytesIO(b)), load(G + approved[n] + ".png"); want = (1024, 1024) if n == "icon.png" else (1920, 1080)
        ok(a.format == "PNG" and a.mode == "RGB" and a.size == want and len(b) < 3_000_000, f"{n}: {a.size} {a.mode}, under 3 MB")
        ok(a.size == g.size and a.mode == g.mode and ImageChops.difference(a, g).getbbox() is None, f"{n}: same pixels as the approved {approved[n]}")
T = lambda n: inz[n].decode("utf-8")
page, d = open(G + "page-text.md", encoding="utf-8").read(), T("description.txt"); first = d.split("\n")[0]
ok(len(d) <= 1000 and len(first) <= 160, f"description {len(d)} characters, first paragraph {len(first)}")
ok(d == open(G + "description.txt", encoding="utf-8").read().rstrip("\n") and d in page, "description the same in all three places")
ok(T("name.txt") == "Blank Page Nights: Forge a Beast", f"name: {T('name.txt')!r}")
ok(not re.search(r"\s$", d) and not re.search(r"\s$", T("promotional-text.txt")), f"no empty line at the end, promotional text: {T('promotional-text.txt')!r}")
words = "".join(T(n) for n in names if not n.endswith(".png")).lower()
for w in ("devil", "demon", "overlord", "naberius", "cinderbound", "black window", "blackwindow", "clover", "asta", "kid ", "!", "magic knight", "black sun", "robux"):
    ok(w not in words, f"texts do not contain {w!r}")
used = set(re.findall(r"`([a-z0-9-]+\.(?:png|txt))`", T("0-steps.md")))
ok(used <= set(names) and {"icon.png", "thumbnail-1.png", "name.txt", "description.txt", "alt-text.txt"} <= used, f"files named in the steps exist: {sorted(used)}")
for line in T("alt-text.txt").split("\n"):
    if line and not line.startswith("Thumbnail "): ok(line in page, "alt text matches: " + line[:60])
print("ALL GOOD" if not bad else f"{bad} PROBLEMS"); sys.exit(bool(bad))
