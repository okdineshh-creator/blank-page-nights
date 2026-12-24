import sys
from PIL import Image, ImageDraw
out, cols, w = sys.argv[1], int(sys.argv[2]), int(sys.argv[3]); fs = sys.argv[4:]
ims = [Image.open(f).convert("RGB") for f in fs]; ims = [i.resize((w, round(i.height * w / i.width)), Image.LANCZOS) for i in ims]
rows = [ims[i:i + cols] for i in range(0, len(ims), cols)]; H = sum(max(i.height for i in r) for r in rows); s = Image.new("RGB", (w * cols, H)); y = 0; k = 0
for r in rows:
    for c, i in enumerate(r): s.paste(i, (c * w, y)); ImageDraw.Draw(s).text((c * w + 6, y + 4), fs[k].split("/")[-1].split(".")[0], fill=(255, 255, 0)); k += 1
    y += max(i.height for i in r)
s.save(out, quality=88); print(out, s.size)
