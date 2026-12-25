#!/usr/bin/env python3
"""sheet.py out.jpg columns width folder [folder...]  : pictures of the folders on one sheet, with their numbers"""
import sys, glob, os
from PIL import Image, ImageDraw
out, cols, w = sys.argv[1], int(sys.argv[2]), int(sys.argv[3])
files = [f for d in sys.argv[4:] for f in (sorted(glob.glob(d + "/*.jpg")) if os.path.isdir(d) else [d])]
ims = []
for f in files:
    i = Image.open(f).convert("RGB"); i.draft("RGB", (w, w)); i = i.resize((w, round(w * i.height / i.width)))
    ImageDraw.Draw(i).text((6, 4), os.path.basename(os.path.dirname(f)) + " " + os.path.basename(f)[:-4], fill=(255, 255, 0)); ims.append(i)
h = ims[0].height; rows = (len(ims) + cols - 1) // cols
s = Image.new("RGB", (w * cols, h * rows))
for k, i in enumerate(ims): s.paste(i, ((k % cols) * w, (k // cols) * h))
s.save(out, quality=88)
