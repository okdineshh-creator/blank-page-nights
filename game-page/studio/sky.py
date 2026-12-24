# The game's own sky (tools/world/view.src.js) in numpy. D: directions in Roblox's axes, any shape (..., 3)
import numpy as np
def hx(s):
    s = s.lstrip("#"); c = np.array([int(s[i:i + 2], 16) / 255 for i in (0, 2, 4)]); return np.where(c <= 0.04045, c / 12.92, ((c + 0.055) / 1.055) ** 2.4)
def ss(a, b, x): t = np.clip((x - a) / (b - a), 0, 1); return t * t * (3 - 2 * t)
def h21(qx, qy):
    x, y, z = [np.mod(v * .1031, 1) for v in (qx, qy, qx)]; d = x * (y + 33.33) + y * (z + 33.33) + z * (x + 33.33); return np.mod((x + d + y + d) * (z + d), 1)
def n2(x, y):
    i, j = np.floor(x), np.floor(y); f, e = x - i, y - j; f = f * f * (3 - 2 * f); e = e * e * (3 - 2 * e)
    return (h21(i, j) * (1 - f) + h21(i + 1, j) * f) * (1 - e) + (h21(i, j + 1) * (1 - f) + h21(i + 1, j + 1) * f) * e
def fbm(x, y):
    a, s = .5, 0
    for _ in range(6): s = s + a * n2(x, y); x, y = x * 2.03 + 17.1, y * 2.03 + 17.1; a *= .5
    return s
def colour(D, e):
    D = np.asarray(D, np.float64); h = D[..., 1]; mix = lambda a, b, t: a + (b - a) * t[..., None]
    top, mid, low, under = [hx(e[k]) for k in ("top", "mid", "low")] + [hx(e.get("under") or e["low"])]
    k = np.where((h > 0)[..., None], mix(low, mix(mid, top, ss(.12, .75, h)), ss(0, .24, h)), mix(low, under, np.clip(-h * 6, 0, 1)))
    sn = np.array(e.get("sunDir") or [.4, .5, -.5], float); sn /= np.linalg.norm(sn); sd = np.maximum(D @ sn, 0); sc = hx(e.get("sun", "#ffe2b8"))
    k = k + sc * (e.get("glow", .6) * (sd ** 8 * .35 + sd ** 64 * .5))[..., None]
    cover = e.get("cover", 0)
    if e.get("stars"):
        g = np.floor(D * 190); q = np.mod(g * .1031, 1); d = (q * (q[..., [1, 2, 0]] + 33.33)).sum(-1); q = q + d[..., None]; r = np.mod((q[..., 0] + q[..., 1]) * q[..., 2], 1)
        o = np.mod(D * 190, 1) - .5; s = (r > 1 - .012 * e["stars"]) * ss(.42, 0, np.linalg.norm(o, axis=-1)) * ss(.05, .35, h); k = k + np.array([1, .96, .88]) * (s * 1.4)[..., None]
    if cover > 0:
        hh = np.maximum(h, .015); qx, qy = D[..., 0] / (hh + .16) * 1.25, D[..., 2] / (hh + .16) * 1.25; w = fbm(qx * .7, qy * .7); f = fbm(qx + w * .8, qy + w * .8)
        c = ss(1 - cover, 1 - cover + .26, f) * ss(.015, .14, h) * (h > .015); f2 = fbm(qx + sn[0] * .16 + w * .8, qy + sn[2] * .16 + w * .8)
        lit = np.clip(.62 + (f - f2) * 3.2, 0, 1) * (1 - .45 * ss(.5, .95, f)); shade, cl = hx(e.get("shade") or e["mid"]), hx(e.get("cloud", "#ffffff"))
        k = mix(k, mix(np.broadcast_to(shade, k.shape), np.broadcast_to(cl, k.shape), lit) + sc * (sd ** 6 * .3)[..., None], c * .94)
    z = e.get("sunSize", .035)
    if z and e.get("disc", 1): k = mix(k, np.broadcast_to(sc * 1.5, k.shape), ss(np.cos(z), np.cos(z * .93), sd))
    return k
