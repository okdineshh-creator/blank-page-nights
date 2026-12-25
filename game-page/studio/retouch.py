# retouch.py in.png out.png x,y,rx,ry ... : paints a small thing out of a calm area (a drop in the sky) with what is around it
import sys
import numpy as np
from PIL import Image
im = np.asarray(Image.open(sys.argv[1]).convert("RGB")).copy()
for a in sys.argv[3:]:
    x, y, rx, ry = map(float, a.split(",")); m = 34; x0, x1, y0, y1 = max(0, int(x - rx - m)), min(im.shape[1], int(x + rx + m)), max(0, int(y - ry - m)), min(im.shape[0], int(y + ry + m)); c = im[y0:y1, x0:x1].astype(np.float32); hh, ww = c.shape[:2]
    yy, xx = np.mgrid[y0:y1, x0:x1]; r = np.hypot((xx - x) / rx, (yy - y) / ry); hole = r < 1; ring = (r > 1.12) & (r < 2.2); V = lambda u, v: np.stack([np.ones_like(u), u, v, u * u, v * v, u * v], -1)
    u, v = (xx - x) / 40, (yy - y) / 40; A = V(u[ring], v[ring]); B = c[ring]; ok = np.ones(len(A), bool)
    for _ in range(6): k, *_ = np.linalg.lstsq(A[ok], B[ok], rcond=None); off = np.abs(B - A @ k).max(1); ok = off <= max(3.0, 2 * np.median(off))  # what is not sky does not count
    fill = V(u.ravel(), v.ravel()) @ k; fill = fill.reshape(hh, ww, 3)
    g = np.random.default_rng(3).normal(size=(hh, ww, 1)) * .8; w = np.clip((1.14 - r) / .14, 0, 1)[..., None]; im[y0:y1, x0:x1] = np.clip(c * (1 - w) + (fill + g) * w + .5, 0, 255).astype(np.uint8)
Image.fromarray(im).save(sys.argv[2])
