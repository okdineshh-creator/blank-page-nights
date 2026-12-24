# The overview for the person: every picture big and at phone size. board.py out.jpg "Heading" file|label|note ...
import sys
from PIL import Image, ImageDraw, ImageFont
F = "/root/gp/oswald700.ttf"; B = "/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf"
import os, subprocess
if not os.path.exists(B): B = subprocess.run(["fc-match", "-f", "%{file}", "Inter"], capture_output=True, text=True).stdout
out, head, rows = sys.argv[1], sys.argv[2], [a.split("|") for a in sys.argv[3:]]
ink, pale, gold = (20, 18, 26), (246, 238, 220), (226, 176, 74)
W, pad = 1960, 40; bw = 1280; sm = [480, 240]
def fnt(p, s): return ImageFont.truetype(p, s)
def rounded(im, r):
    m = Image.new("L", (im.width * 2, im.height * 2), 0); ImageDraw.Draw(m).rounded_rectangle([0, 0, m.width - 1, m.height - 1], r * 2, fill=255); return im, m.resize(im.size, Image.LANCZOS)
hs = []
for f, l, n in rows:
    im = Image.open(f); hs.append(round(bw * im.height / im.width) if im.width != im.height else 640)
H = 120 + sum(h + 92 for h in hs) + 10; s = Image.new("RGB", (W, H), ink); d = ImageDraw.Draw(s); d.text((pad, 34), head, font=fnt(F, 46), fill=pale); y = 120
for (f, l, n), h in zip(rows, hs):
    im = Image.open(f).convert("RGB"); d.text((pad, y), l, font=fnt(F, 34), fill=gold); w0 = d.textlength(l, font=fnt(F, 34)); d.text((pad + w0 + 18, y + 11), n, font=fnt(B, 21), fill=pale); y += 54
    if im.width != im.height:
        s.paste(im.resize((bw, h), Image.LANCZOS), (pad, y)); x = pad + bw + 60; yy = y
        for w, t in zip(sm, ("on a phone, game page", "on a phone, Home row")):
            k = im.resize((w, round(w * im.height / im.width)), Image.LANCZOS); k, m = rounded(k, 14); s.paste(k, (x, yy), m); d.text((x, yy + k.height + 8), t, font=fnt(B, 19), fill=(170, 160, 150)); yy += k.height + 60
    else:
        x = pad
        for w, t in ((640, "full"), (300, "phone, sharp screen"), (150, "150 px"), (72, "72 px")):
            k = im.resize((w, w), Image.LANCZOS); k, m = rounded(k, max(8, w // 9)); s.paste(k, (x, y), m); d.text((x, y + w + 8) if w < 640 else (-900, 0), t, font=fnt(B, 19), fill=(170, 160, 150)); x += w + 60
    y += h + 38
s.save(out, quality=90); print(out, s.size, os.path.getsize(out) // 1024, "KB")
