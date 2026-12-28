# Draws the hero's face as two pictures: colour with a mask, and what glows.  python face.py out_prefix
import sys, math, numpy as np
from PIL import Image, ImageDraw, ImageFilter
N, K = 1024, 3; M = N * K
def hx(s): s = s.lstrip("#"); return tuple(int(s[i:i + 2], 16) for i in (0, 2, 4))
def px(p): return [((x * .5 + .5) * M, (.5 - y * .5) * M) for x, y in p]
def spline(P, n=24, closed=False):
    P = [np.array(p, float) for p in P]; Q = ([P[-1]] + P + P[:2]) if closed else ([2 * P[0] - P[1]] + P + [2 * P[-1] - P[-2]]); o = []
    for i in range(1, len(Q) - 2):
        a, b, c, d = Q[i - 1:i + 3]
        for t in np.linspace(0, 1, n, endpoint=False): o.append(.5 * (2 * b + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t * t + (3 * b - 3 * c + d - a) * t ** 3))
    if not closed: o.append(P[-1])
    return np.array(o)
def stroke(P, w, n=24):  # a brush line with a width at every point
    L = spline(P, n); t = np.linspace(0, 1, len(L)); W = np.interp(t, np.linspace(0, 1, len(w)), w)[:, None] / 2
    d = np.gradient(L, axis=0); d /= np.maximum(np.linalg.norm(d, axis=1, keepdims=True), 1e-9); s = np.stack([-d[:, 1], d[:, 0]], -1)
    return np.concatenate([L + s * W, (L - s * W)[::-1]])
col = Image.new("RGB", (M, M), hx("#f2b98d")); a = Image.new("L", (M, M), 0); em = Image.new("RGB", (M, M), 0)
dc, da, de = ImageDraw.Draw(col), ImageDraw.Draw(a), ImageDraw.Draw(em)
def fill(P, c, glow=None): q = px(P); dc.polygon(q, fill=hx(c)); da.polygon(q, fill=255); de.polygon(q, fill=hx(glow) if glow else (0, 0, 0))
INK = "#1a0d14"
def eye(k, up=0.0):
    f = lambda P: [(k * x, y) for x, y in P]
    lid = [(.155, -.125), (.27, .035 + up * .3), (.47, .135 + up), (.70, .155 + up)]
    low = [(.735, .06), (.655, -.155), (.47, -.245), (.27, -.215)]
    white = np.concatenate([spline(lid), spline(low)]); w = [(k * x, y) for x, y in white]
    m = Image.new("L", (M, M), 0); ImageDraw.Draw(m).polygon(px(w), fill=255)
    # the eye itself is painted apart and cut out by its lids
    e = Image.new("RGB", (M, M), hx("#fff4e6")); g = Image.new("RGB", (M, M), (92, 88, 96)); d, dg = ImageDraw.Draw(e), ImageDraw.Draw(g)
    y0 = [q for q in px([(0, .16 + up)])][0][1]; y1 = px([(0, -.02)])[0][1]
    for y in range(int(y0), int(y1)):  # shadow of the lid on the white
        t = (y - y0) / (y1 - y0); c = np.array(hx("#b98f9c")) * (1 - t) + np.array(hx("#fff4e6")) * t; d.line([(0, y), (M, y)], fill=tuple(int(v) for v in c))
    cx, cy = k * .425, -.045 + up * .5; rx, ry = .168, .205
    def ell(cx, cy, rx, ry, c, gl=None):
        b = [*px([(cx - rx, cy + ry)])[0], *px([(cx + rx, cy - ry)])[0]]; d.ellipse(b, fill=c if isinstance(c, tuple) else hx(c)); dg.ellipse(b, fill=(hx(gl) if isinstance(gl, str) else gl) if gl else (0, 0, 0))
    ell(cx, cy, rx, ry, "#4a0f08"); n = 46
    for i in range(n):  # from dark red above to bright gold below
        t = i / (n - 1); s = 1 - t * .62; c = np.array(hx("#e2450c")) * (1 - t) + np.array(hx("#ffe246")) * t; ell(cx, cy - ry * .30 * t, (rx - .022) * s, (ry - .022) * s, tuple(int(v) for v in c), tuple(int(v * (.45 + .55 * t)) for v in c))
    ell(cx, cy + .012, .066, .082, "#2b0703"); ell(cx - .072, cy + .085, .05, .056, "#ffffff", "#aaaaaa"); ell(cx + .062, cy - .095, .024, .026, "#fff6d8", "#998866")
    col.paste(e, (0, 0), m); a.paste(255, (0, 0), m); em.paste(g, (0, 0), m)
    fill(f(stroke([(.135, -.15), (.26, .045 + up * .3), (.47, .155 + up), (.72, .175 + up), (.83, .215 + up)], [.035, .062, .078, .085, .008])), INK)
    fill(f(stroke([(.74, .13), (.735, .03), (.66, -.155), (.54, -.232)], [.03, .034, .022, .004])), INK)
    fill(f(stroke([(.30, -.232), (.45, -.262), (.58, -.235)], [.004, .016, .004])), "#7a3a34")
    fill(f(stroke([(.27, .135 + up), (.48, .235 + up), (.70, .262 + up)], [.004, .016, .004])), "#8a4a3c")
eye(1, .012); eye(-1, -.012)
for k, lift in ((1, .03), (-1, -.015)):  # the brows, pulled together
    fill([(k * x, y + lift) for x, y in stroke([(.055, .085), (.17, .185), (.42, .325), (.80, .405)], [.05, .118, .112, .012])], INK)
fill([(k_ * 1, y) for k_, y in stroke([(-.012, .02), (.004, .10)], [.004, .012])], "#a35a48")
fill([(x, y) for x, y in stroke([(.055, .02), (.05, .09)], [.004, .01])], "#a35a48")
fill(stroke([(-.035, -.315), (.012, -.345), (.055, -.325)], [.006, .026, .006]), "#9c5644")  # nose
top = [(-.36, -.435), (-.18, -.492), (.03, -.505), (.24, -.470), (.44, -.372)]; bot = [(.405, -.52), (.27, -.735), (.05, -.825), (-.16, -.775), (-.30, -.61)]
mouth = np.concatenate([spline(top), spline(bot)]); fill(mouth, "#57101a")
m = Image.new("L", (M, M), 0); ImageDraw.Draw(m).polygon(px(mouth), fill=255); t = Image.new("RGB", (M, M), hx("#57101a")); d = ImageDraw.Draw(t)
d.ellipse([*px([(-.19, -.655)])[0], *px([(.31, -.98)])[0]], fill=hx("#e2574c")); d.ellipse([*px([(-.10, -.69)])[0], *px([(.21, -.93)])[0]], fill=hx("#f0786a"))
T = spline(top); d.polygon(px(np.concatenate([T + [0, .05], (T - [0, .105])[::-1]])), fill=hx("#fffaf0"))
for x, z in ((-.24, .035), (.325, .075)): d.polygon(px([(x - .05, -.52), (x + .05, -.52), (x + (.012 if x < 0 else -.012), -.60 - z)]), fill=hx("#fffaf0"))
for x in (-.13, .0, .11, .22): d.line(px([(x, -.49), (x + .003, -.615)]), fill=hx("#d8c3bd"), width=int(M * .0035))
B = spline(bot); d.polygon(px(np.concatenate([B[20:86] - [0, .03], (B[20:86] + [0, 1] * (.052 * np.sin(np.linspace(0, np.pi, 66)) ** .5)[:, None])[::-1]])), fill=hx("#f3e4da"))
col.paste(t, (0, 0), m)
fill(stroke([(-.40, -.405), (-.36, -.438), (-.18, -.496), (.03, -.509), (.24, -.474), (.44, -.374), (.485, -.325)], [.008, .034, .034, .030, .034, .036, .008]), INK)
fill(stroke([(.44, -.372), (.405, -.52), (.27, -.737), (.05, -.828), (-.16, -.778), (-.30, -.612), (-.36, -.437)], [.022, .026, .030, .034, .030, .026, .022]), INK)
fill(stroke([(.50, -.30), (.545, -.37), (.53, -.45)], [.004, .018, .004]), "#9c5644"); fill(stroke([(-.42, -.375), (-.462, -.44), (-.445, -.51)], [.004, .018, .004]), "#9c5644")
fill(stroke([(-.03, -.895), (.05, -.91), (.13, -.89)], [.004, .016, .004]), "#a86250")
col, a, em = col.resize((N, N), Image.LANCZOS), a.resize((N, N), Image.LANCZOS), em.resize((N, N), Image.LANCZOS)
out = sys.argv[1]; np.save(out + ".npy", np.concatenate([np.asarray(col), np.asarray(a)[..., None], np.asarray(em)], -1))
sk = Image.new("RGB", (N, N), hx("#f2b98d")); sk.paste(col, (0, 0), a); sk.resize((640, 640), Image.LANCZOS).save(out + ".jpg", quality=92)
