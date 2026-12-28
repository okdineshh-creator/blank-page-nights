# Finishes the new main picture: background, fire round the fist, cold mist, glow, colours, outline, logo.
#   python finish.py name in.exr out.png [logo=0]
import sys, os, json, math, time, numpy as np, OpenEXR
from scipy import ndimage as nd
from scipy.spatial import cKDTree
from PIL import Image
T0 = time.time(); name, src, dst = sys.argv[1:4]; opt = dict(a.split("=", 1) for a in sys.argv[4:])
spec = json.load(open(f"/root/gp/specs/{name}.json")); S = json.load(open(f"/root/gp/out/{name}.scene.json")); F_ = spec.get("finish", {}); cam = S["frames"][0]["cam"]
f = OpenEXR.File(src, separate_channels=True); ch = {k: c.pixels for part in f.parts for k, c in part.channels.items()}
def get(*ends):
    for e in ends:
        for k in ch:
            if k.endswith(e): return ch[k].astype(np.float32)
rgb = np.stack([get("Combined." + c) for c in "RGB"], -1); A = np.clip(get("Combined.A"), 0, 1); Z = get("Depth.Z", "Depth.V"); IDX = get("IndexOB.X", "Object Index.X")
H, W = A.shape; u = H / 1080; asp = W / H
X, Y = np.meshgrid((np.arange(W) + .5) / W * asp, (np.arange(H) + .5) / H)  # one unit = the height of the picture
def lin(c): c = np.asarray(c, float); return np.where(c <= .04045, c / 12.92, ((c + .055) / 1.055) ** 2.4)
def hx(s): s = s.lstrip("#"); return lin([int(s[i:i + 2], 16) / 255 for i in (0, 2, 4)])
def sm(a, b, x): t = np.clip((x - a) / (b - a), 0, 1); return t * t * (3 - 2 * t)
def h2(i, j, s): v = np.sin(i * 127.1 + j * 311.7 + s * 74.7) * 43758.5453; return v - np.floor(v)
def vn(x, y, s=0):
    i, j = np.floor(x), np.floor(y); a, b = x - i, y - j; a = a * a * a * (a * (a * 6 - 15) + 10); b = b * b * b * (b * (b * 6 - 15) + 10)
    return (h2(i, j, s) * (1 - a) + h2(i + 1, j, s) * a) * (1 - b) + (h2(i, j + 1, s) * (1 - a) + h2(i + 1, j + 1, s) * a) * b
def fb(x, y, s=0, o=4, g=.5):
    r, a, t = 0, 1, 0
    for k in range(o): r = r + a * vn(x * 2 ** k * 1.03 ** k, y * 2 ** k * 1.03 ** k, s + k * 13); t += a; a *= g
    return r / t
def ramp(v, stops):  # [(value, colour, strength)]
    xs = [q[0] for q in stops]; cs = np.array([hx(q[1]) * q[2] for q in stops]); return np.stack([np.interp(v, xs, cs[:, i]) for i in range(3)], -1)
def small(fn, q):  # soft things are drawn at a fraction of the size
    global X, Y; X0, Y0 = X, Y; w, h = max(2, W // q), max(2, H // q); X, Y = np.meshgrid((np.arange(w) + .5) / w * asp, (np.arange(h) + .5) / h); r = fn(); X, Y = X0, Y0
    if r.ndim == 2: r = r[..., None]
    return np.stack([np.asarray(Image.fromarray(r[..., i].astype(np.float32)).resize((W, H), Image.BICUBIC)) for i in range(r.shape[-1])], -1)
def blur(a, s):
    if s < 4: return np.stack([nd.gaussian_filter(a[..., i], s) for i in range(a.shape[-1])], -1)
    k = int(min(16, max(2, s // 2.5))); w, h = max(2, W // k), max(2, H // k)
    return np.stack([np.asarray(Image.fromarray(nd.gaussian_filter(np.asarray(Image.fromarray(a[..., i].astype(np.float32)).resize((w, h), Image.BOX)), s * w / W)).resize((W, H), Image.BICUBIC)) for i in range(a.shape[-1])], -1)

# ───── behind everything ─────
cx, cy = F_.get("sun", [.50, .30]); cx *= asp
def sky():
    dx, dy = X - cx, (Y - cy) * 1.12; d = np.hypot(dx, dy); a = np.arctan2(dy, dx)
    c = ramp(d + (fb(X * 1.6, Y * 1.6, 3) - .5) * .22, F_.get("sky", [(0, "#fff6c4", 2.6), (.13, "#ffdf6a", 2.0), (.30, "#ffa326", 1.45), (.50, "#ff6a1c", 1.05), (.70, "#e0325a", .72), (.92, "#7a1f9a", .46), (1.25, "#2b1172", .32)]))
    r1 = vn(a * 7.0 + 40, 0 * a, 5) * .6 + vn(a * 17.0 + 90, 0 * a, 9) * .4; ray = sm(.50, .60, r1) * sm(.05, .35, d); c = c * (1 + .42 * ray[..., None]) + ray[..., None] * hx("#ffb63a") * .10
    cl = fb(X * 2.1 + 1.7 * fb(X * 2.2, Y * 2.2, 21), Y * 3.0 + 1.4, 17, 5); k = sm(.46, .74, cl) * sm(.18, .75, d); warm = ramp(d, [(0, "#ffe9a0", 1.5), (.4, "#ff8b3a", .9), (.75, "#a5359c", .5), (1.2, "#3a1a8a", .4)]); return c * (1 - k[..., None] * .72) + warm * k[..., None] * .72
back = small(sky, 3)
# thin lines that run out of the light, as in a drawn attack
dx, dy = X - cx, Y - cy; d = np.hypot(dx, dy); a = np.arctan2(dy, dx); ln = vn(a * 92 + 300, 0 * a, 2); lw = sm(.88, .95, ln) * sm(.34 + .25 * vn(a * 92 + 300, 0 * a, 8), .95, d); back = back + lw[..., None] * hx("#ffe2a0") * .40 if F_.get("lines") is None else back * (1 + F_["lines"] * lw[..., None])
def gloom(m):  # the air goes dark behind a devil, as in the game: black smoke that rolls, its edges lit red
    def f():
        n = fb(X * 2.6 + 1.3 * fb(X * 2.0, Y * 2.0, m.get("seed", 5) + 9), Y * 2.6, m.get("seed", 5), 5); q = np.hypot((X - m["x"] * asp) / m["rx"], (Y - m["y"]) / m["ry"]) + (n - .5) * m.get("rough", .9); k = sm(1.12, .62, q); e = np.exp(-((q - .92) / .16) ** 2)
        c = ramp(n, [(.25, m.get("dark", "#0c0418"), .5), (.60, m.get("mid", "#3a0f4c"), .55), (.80, m.get("light", "#8a1a5c"), .6)]) + e[..., None] * hx(m.get("edge", "#ff2a4a")) * m.get("lit", .55); return np.concatenate([c, k[..., None]], -1)
    r = small(f, 2); return r[..., :3], np.clip(r[..., 3:], 0, 1) * m.get("a", .9)
for m in F_.get("gloom", []): c_, k_ = gloom(m); back = back * (1 - k_) + c_ * k_
img = rgb + back * (1 - A[..., None])

# ───── a dark line round the figures ─────
if F_.get("line", .8):
    solid = (A > .5) & ((IDX == 1) | (IDX > 2.5)); z = np.where(solid, Z, 60.0); lz = np.log(z); s_ = max(1, round(1.4 * u)); e = np.maximum(nd.maximum_filter(lz, 2 * s_ + 1) - lz, 0); edge = sm(.07, .20, e) * solid; edge = nd.gaussian_filter(edge.astype(np.float32), .7 * u); img = img * (1 - F_.get("line", .8) * edge[..., None]) + hx("#120a26") * (F_.get("line", .8) * edge[..., None]) * .5
# ───── fire that follows drawn lines ─────
def spline(P, n=160):
    P = [np.array(p, float) for p in P]; Q = [2 * P[0] - P[1]] + P + [2 * P[-1] - P[-2]]; o = []; m = max(4, n // (len(P) - 1))
    for i in range(1, len(Q) - 2):
        p0, p1, p2, p3 = Q[i - 1:i + 3]
        for t in np.linspace(0, 1, m, endpoint=False): o.append(.5 * (2 * p1 + (p2 - p0) * t + (2 * p0 - 5 * p1 + 4 * p2 - p3) * t * t + (3 * p1 - 3 * p2 + p3 - p0) * t ** 3))
    return np.array(o + [P[-1]])
def flame(path, w, seed=0, rough=1.0, tail=1.0, streak=1.0):  # how hot it is at every place, 0 to about 1.2
    L = spline([(x * asp, y) for x, y in path], 1200); pad = w * 1.7; x0, y0 = L.min(0) - pad; x1, y1 = L.max(0) + pad
    i0, i1, j0, j1 = max(0, int(x0 / asp * W)), min(W, int(x1 / asp * W) + 1), max(0, int(y0 * H)), min(H, int(y1 * H) + 1); out = np.zeros((H, W), np.float32)
    if i1 <= i0 or j1 <= j0: return out
    x, y = X[j0:j1, i0:i1], Y[j0:j1, i0:i1]; ln_ = np.concatenate([[0], np.cumsum(np.hypot(*np.diff(L, axis=0).T))]); T = np.gradient(L, axis=0); T /= np.linalg.norm(T, axis=1, keepdims=True)
    # the place is moved about by noise first, so the edges lick
    q = 5.5 / max(w, .02) * .16; wx, wy = fb(x * q + seed, y * q, seed, 3) - .5, fb(x * q, y * q + 7 + seed, seed + 5, 3) - .5; k = w * .85 * rough
    dist, n = cKDTree(L).query(np.stack([x + wx * k * 1.5, y + wy * k * 1.5], -1).reshape(-1, 2), distance_upper_bound=pad * 1.3, workers=4); bad = n >= len(L); n = np.where(bad, 0, n); p = np.stack([x, y], -1).reshape(-1, 2) - L[n]
    s = (ln_[n] / ln_[-1]).reshape(x.shape); v = (p[:, 0] * T[n, 1] - p[:, 1] * T[n, 0]).reshape(x.shape); dist = np.where(bad, 9, dist).reshape(x.shape)
    wide = w * np.where(s < .22, np.sqrt(np.clip(s / .22, 0, 1)) * .35 + .65, (1 - (np.clip(s, .22, 1) - .22) / .78) ** (.72 * tail)); al = s * ln_[-1]
    body = 1 - dist / np.maximum(wide, 1e-4); st = fb(v / w * 2.3 + seed, al / w * .75, seed + 31, 4, .55); lick = fb(v / w * 1.1, al / w * 1.2 - seed, seed + 47, 3)
    r = body * 1.05 + (st - .5) * .95 * streak * (.35 + s) + (lick - .5) * .5 - s * .30; out[j0:j1, i0:i1] = np.clip(r, 0, 1.3) * (body > -.6); return out
def burn(heat, kind="fire"):
    if kind == "fire": c = ramp(heat, [(0, "#5a0a02", .5), (.10, "#b01a04", 1.0), (.22, "#ff3a08", 1.7), (.40, "#ff7a10", 2.3), (.58, "#ffb524", 2.9), (.78, "#ffe678", 3.8), (1.0, "#fffbe2", 5.0)])
    elif kind == "hell": c = ramp(heat, [(0, "#14000a", .5), (.09, "#5c0014", .9), (.22, "#c8060e", 1.4), (.40, "#ff2408", 1.9), (.60, "#ff6212", 2.4), (.80, "#ffae3c", 3.2), (1.05, "#fff0b8", 4.4)])
    else: c = ramp(heat, [(0, "#0a2a8a", .4), (.12, "#1a62e0", .8), (.30, "#3fc4ff", 1.4), (.55, "#a2f2ff", 2.2), (.85, "#ffffff", 3.2)])
    return c, sm(.03, .16, heat)
fist = nd.gaussian_filter((np.abs(IDX - 4) < .5).astype(np.float32), 1.2 * u)
for lay in F_.get("fire", []):  # {z, over, kind, power, tongues: [[path, width, seed, options]]}
    heat = np.zeros((H, W), np.float32)
    for t in lay["tongues"]: heat = np.maximum(heat, flame(t[0], t[1], t[2], **(t[3] if len(t) > 3 else {})))
    c, a = burn(heat * lay.get("hot", 1.0), lay.get("kind", "fire")); hide = np.where(Z < lay.get("z", 0), 0.0, 1.0); hide = nd.gaussian_filter(hide.astype(np.float32), 1.0 * u)
    if "fist" in lay: hide = hide * (1 - fist * (1 - lay["fist"]))
    a = a * hide * lay.get("a", 1.0); img = img * (1 - a[..., None] * lay.get("cover", .92)) + c * a[..., None] * lay.get("power", 1.0)

for m in F_.get("lights", []):  # {x, y, r, c, a, z}: soft light over what lies behind z
    d_ = np.hypot(X - m["x"] * asp, Y - m["y"]) / m["r"]; g_ = np.exp(-d_ * d_ * 2.2) * m["a"] * np.where(Z > m.get("z", 0), 1.0, m.get("near", 1.0)); img = img + hx(m["c"]) * g_[..., None]
# ───── sparks and snow in the air ─────
def bits(n, box, sizes, colours, seed, z=None, dirn=None, stretch=3.0, power=3.0):
    global img
    g = np.random.default_rng(seed)
    for i in range(n):
        x, y = g.uniform(box[0], box[2]) * asp, g.uniform(box[1], box[3]); r = sizes[0] * (sizes[1] / sizes[0]) ** g.random() * .5; R_ = r * (stretch + 1.5); j0, j1, i0, i1 = max(0, int((y - R_) * H)), min(H, int((y + R_) * H) + 2), max(0, int((x - R_) * H)), min(W, int((x + R_) * H) + 2)
        if j1 <= j0 or i1 <= i0 or any(q[0] < x / asp < q[2] and q[1] < y < q[3] for q in F_.get("clear", [])): continue
        dx, dy = X[j0:j1, i0:i1] - x, Y[j0:j1, i0:i1] - y; an = math.atan2(y - cy, x - cx) + g.normal() * .3 if dirn is None else dirn + g.normal() * .35; p, q = dx * math.cos(an) + dy * math.sin(an), -dx * math.sin(an) + dy * math.cos(an)
        k = np.exp(-((p / (r * stretch)) ** 2 + (q / r) ** 2) * 1.6) * g.uniform(.5, 1); k = k * (1.0 if z is None else (Z[j0:j1, i0:i1] > z)); img[j0:j1, i0:i1] += k[..., None] * hx(colours[int(g.integers(len(colours)))]) * power
for b in F_.get("bits", []): bits(**b)

for m in F_.get("flares", []):  # {x, y, r, len, dir, c, a}: light that shoots out of an eye
    dx_, dy_ = X - m["x"] * asp, Y - m["y"]; an = math.radians(m.get("dir", 0)); p_, q_ = dx_ * math.cos(an) + dy_ * math.sin(an), -dx_ * math.sin(an) + dy_ * math.cos(an); r_ = m["r"]; ln_ = np.where(p_ * m.get("side", 0) < 0, .3, 1.0) * m.get("len", 4 * r_)
    g_ = np.exp(-(dx_ ** 2 + dy_ ** 2) / r_ ** 2 * 1.4) * .55 + np.exp(-np.abs(p_) / (ln_ * .36)) * np.exp(-(q_ / (r_ * .16 * np.maximum(1 - np.abs(p_) / ln_, .02))) ** 2) * (np.abs(p_) < ln_) * 1.6
    img = img + hx(m["c"]) * (g_ * m.get("a", 1.0))[..., None]
# ───── lamp glow, film curve, colours ─────
img = np.maximum(img, 0) * F_.get("exposure", 1.0); hot = np.maximum(img - F_.get("threshold", 1.05), 0); hot = hot / (1 + hot * .14); gl = F_.get("glow", .42)
img = img + gl * (blur(hot, 4 * u) * .45 + blur(hot, 14 * u) * .5 + blur(hot, 46 * u) * .5 + blur(hot, 130 * u) * .4)
for ids, sat_, gain in F_.get("tones", []):  # [[pass numbers], how much colour stays, how bright]
    m = nd.gaussian_filter(np.isin(np.round(IDX), ids).astype(np.float32), .8 * u)[..., None]; g_ = (img @ np.array([.25, .65, .10]))[..., None]; img = img * (1 - m) + (g_ + (img - g_) * sat_) * gain * m
w = 4.2; L = np.maximum(img.max(-1, keepdims=True), 1e-6); c1 = L * (1 + L / w ** 2) / (1 + L) * 1.24; keep = img / L; hm = np.clip((L - 1.6) / 7, 0, 1) * .8; one = (keep * (1 - hm) + hm) * np.minimum(c1, 1); per = np.minimum(img * (1 + img / w ** 2) / (1 + img) * 1.24, 1); k = F_.get("perchannel", .35); o = one * (1 - k) + per * k
s = np.where(o <= .0031308, o * 12.92, 1.055 * np.maximum(o, 1e-9) ** (1 / 2.4) - .055); s = np.clip((s - .44) * F_.get("contrast", 1.24) + .44, 0, 1); l = (s @ np.array([.3, .59, .11]))[..., None]; s = np.clip(l + (s - l) * F_.get("sat", 1.28), 0, 1)
v = np.hypot(X / asp - .5, (Y - .48) * .85); s = s * (1 - F_.get("vignette", .34) * sm(.36, .78, v))[..., None] + hx("#1a0b3a") * (F_.get("vignette", .34) * sm(.36, .78, v))[..., None] * .35
s = s * (1 - F_.get("foot", .30) * sm(.86, 1.0, Y))[..., None]
s = np.clip(s + F_.get("sharp", .5) * (s - np.stack([nd.gaussian_filter(s[..., i], 1.4 * u) for i in range(3)], -1)), 0, 1)
Image.fromarray((s * 255 + .5).astype(np.uint8)).save(dst); print(dst, W, H, f"{time.time() - T0:.1f}s")
