# The Infernal Overlord as the picture shows him. First everything of hero.py, then what is his. Runs inside cyc.py.
# From the game: his body, spikes, crown and wings (new surfaces). Drawn anew after the game's own design, as finely as the hero is:
# face, hair, horns and the claw that reaches out of the picture.
exec(compile(open(os.path.expanduser("~/gp/new/hero.py")).read(), "hero.py", "exec"), globals())
LORD = S["things"][HERO["lord"] - 1]; LK = LORD["scale"]; (LM, LP), (CM, CP), (GM, GP) = [fr(LORD["bones"][b]) for b in ("Head", "Chest", "HandL")]
BOOK = np.array(S["things"][1]["bones"]["Root"][:3], float); DV = HERO.get("devil", {})
DSC, DOFF = np.array(DV.get("head", [1.20, 1.30, 1.10])) * LK, np.array(DV.get("headoff", [0, 1.14, 0])) * LK
dw = lambda p: ((np.asarray(p, float) * DSC + DOFF) @ LM.T + LP) @ C.T       # head measures (-1 to 1) to Blender
dl = lambda p, M=LM, P=LP: ((np.asarray(p, float) * LK) @ M.T + P) @ C.T      # the game's own measures on a bone to Blender
skip_hero, remat_hero, paint_hero, build_hero = skip, remat, paint, build
SOOT, IRON, BONE, SKIN_, FOLD, GOLD_, NIGHT_, ASH_ = "#2c2530", "#5e505c", "#e2d5c8", "#1f171f", "#3a262f", "#b8904e", "#120d13", "#cdbdb2"
HAIRS = ("#a81a2c", "#6c0f20", "#cf3b38")
def skip(x):
    p = x.get("p")
    if not x.get("o"):  # the game's own ground, rings and soft flames round him stay out, the fire is drawn afterwards; the book keeps its flame
        return p is None or np.linalg.norm(np.array(p[:3]) - BOOK) > 1.6 or x.get("c", "").lower() in ("#5e505e", "#b9a9b4")   # its grey smoke would be a smudge on the sun
    c = x["c"].lower(); p = np.array(p[:3]); h = LM.T @ (p - LP) / LK; g = GM.T @ (p - GP) / LK
    b = CM.T @ (p - CP) / LK
    if c in (SOOT, SKIN_, FOLD, "#ff4326") and b[2] > 1.27 and np.linalg.norm(b) < 26 and (DV.get("wings", 0) == 0 or (DV.get("wings") == 1 and b[0] > 0)): return True   # the wings stand outside this picture and would only cut through it
    if (c == BONE and b[0] > 2.4 and b[1] < 1.2) or (c == IRON and x["k"] == "wedge" and 1.4 < b[0] < 3 and b[1] < -1): return True     # his other arm hangs under the logo, plain and dark
    if c == BONE and DV.get("ribs", 0) == 0 and b[2] < -.5 and abs(b[0]) < 2.7 and np.linalg.norm(b) < 7: return True     # his ribs lie under the logo, what is left of them beside it is only clutter
    if c == BONE and abs(b[0]) > 2.4 and b[1] > 3.6: return True     # the upper shoulder spikes would run across his horns
    if DV.get("crown", 1) and c in (GOLD_, "#ff4326") and h[1] > 2.2 and np.hypot(h[0], h[2]) < 2.3 and not (c != GOLD_ and x["k"] == "wedge"): return True
    if np.linalg.norm(h) < 9:
        if c in HAIRS: return True
        if c == ASH_ and abs(h[0]) < 1.0: return True
        if c == NIGHT_ and np.linalg.norm(h - [0, 1, -1]) < 1.5: return True
        if c == BONE and h[2] < -1.0 and 0 < h[1] < 1.0 and abs(h[0]) < .95: return True
        if c in ("#ff4326", "#ffe0a0") and abs(h[0]) < 1.0 and h[1] < 2.2 and h[2] < -.9 and h[1] > 0: return True
        if c in (SOOT, "#ff4326") and h[1] > 1.1 and h[1] < 5.8 and .75 < abs(h[0]) < 3.6 and h[2] < .85: return True     # the horns
    if DV.get("claw", 1) and c in (IRON, NIGHT_) and np.linalg.norm(g - [0, -.8, -.4]) < 1.55: return True
    return skip_hero(x)
def dskull(grow=1.0, nu=144, nv=84, n=4.6, m=4.6):
    t = np.linspace(-1, 1, nv); y = np.sin(t * math.pi / 2); y = np.sign(y) * np.abs(y) ** .9; r = (1 - np.abs(y) ** m) ** (1 / m); u = np.linspace(0, 2 * math.pi, nu, endpoint=False)
    X = sgn(np.cos(u), 2 / n)[None] * r[:, None]; Z = sgn(np.sin(u), 2 / n)[None] * r[:, None]; Y = np.repeat(y[:, None], nu, 1); low = np.clip((-.15 - Y) / .85, 0, 1); X = X * (1 - DV.get('jaw', .24) * low ** 1.3) * (1 + .05 * np.exp(-((Y + .02) / .28) ** 2)); Z = np.where(Z < 0, Z * (1 + .05 * low), Z * (1 - .3 * low))
    return np.stack([X, Y, Z], -1).reshape(-1, 3) * grow, grid(nu, nv)
def dface():
    P, F = dskull(); front = P[:, 2] < -.30; uv = np.where(front[:, None], P[:, :2] * [-.5, .5] * DV.get("facesize", [1.0, 1.0]) + .5, 9.0)
    keep = {k: HERO.get(k) for k in ("skin", "eyes")}; HERO["skin"], HERO["eyes"] = "#6d5160", DV.get("eyes", 3.2)
    ob = shell("devil head", dw(P), F, skin_mat("devil skin", f"{HOME}/gp/new/tex/devil.npy"), UV=uv); ob.pass_index = 7
    for k, v in keep.items():
        if v is None: HERO.pop(k, None)
        else: HERO[k] = v
# ───── hair like old blood, long, its ends still burning ─────
def dhair():
    global HV, HF, HC, HL, HN, rng
    HV, HF, HC, HL, HN = [], [], [], [], 0; rng = np.random.default_rng(DV.get("seed", 5)); j = lambda v=.06: rng.uniform(-v, v, 3); W = np.array(DV.get("wind", [.5, .25, .2]), float)
    old = {k: HERO.get(k) for k in ("hair", "hairtint", "tips", "tipglow", "tipfrom", "hairshine")}
    HERO.update(hair=DV.get("hair", ["#2a030c", "#8e0a1c", "#ff5a1a"]), hairtint="#ff7a6a", tips=.9, tipglow=DV.get("tipglow", .9), tipfrom=.70, hairshine=.6)
    mt = bpy.data.materials.get("hair");  mt and setattr(mt, "name", "hero hair mat"); mat = hair_mat(); mat.name = "devil hair"
    P, F = dskull(1.05); f = P[F].mean(1); keep = np.where(f[:, 2] < -.55, f[:, 1] > .84 - .30 * np.clip(np.abs(f[:, 0]) - .5, 0, 1), np.where(f[:, 2] < .1, f[:, 1] > .1, f[:, 1] > -.7))
    ob = shell("devil cap", dw(P), F[keep], mat, COL=np.tile([.0, .8, 0, 1.0], (len(P), 1)), LOC=P * [3, 1, 3]); ob.pass_index = 7
    # over the brow: one lock down the middle, the others part to both sides
    for x, tip, w, ln in [(.16, (.46, .52, -1.42), .50, .6), (-.20, (-.50, .54, -1.42), .50, .6), (.42, (.98, .40, -1.34), .56, .6), (-.46, (-1.02, .42, -1.34), .56, .6), (.70, (1.34, -.10, -1.16), .54, .55), (-.72, (-1.36, -.10, -1.16), .54, .55), (-.02, (.02, .22, -1.44), .46, .62)]:
        clump((x, .98, -.50), np.array(tip) + j(.02), w, .46, ln, bend=(0, .26, -.12), belly=.42, cool=.9)
    # both sides fall down before the shoulders
    for k in (1, -1):
        for r, tip, w, ln, cool in [((.96, .62, -.52), (1.52, -1.35, -1.35), .74, .34, 0), ((1.0, .50, -.25), (2.05, -1.0, -1.0), .74, .38, 0), ((1.0, .35, .05), (2.35, -.35, -.40), .74, .40, 0), ((.98, .30, -.62), (1.18, -1.50, -1.30), .58, .26, 0), ((1.0, .62, .3), (2.45, .38, .10), .76, .44, 0), ((.9, .1, .6), (1.95, -1.9, -.2), .8, .32, 0), ((1.0, .8, .0), (2.10, 1.02, -.15), .66, .44, 0)]:
            clump((k * r[0], r[1], r[2]), np.array([k * tip[0], tip[1], tip[2]]) + W * .25 + j(.05), w, .46, ln, belly=.36, cool=cool)
    # on top, thrown back by the heat like flames
    for x, tip, w in [(.80, (1.75, 1.62, -.1), .74), (.45, (1.05, 2.05, .1), .84), (.05, (.20, 2.20, .1), .86), (-.40, (-.85, 2.10, .1), .84), (-.80, (-1.60, 1.70, -.1), .74)]:
        clump((x, 1.0, -.30), np.array(tip) + W * .5 + j(.07), w, .50, .40, belly=.34)
    for x, tip, w in [(.6, (1.35, 1.7, .9), .74), (.0, (.10, 2.0, 1.0), .8), (-.6, (-1.25, 1.75, .9), .74)]: clump((x, 1.0, .3), np.array(tip) + W * .5 + j(.07), w, .5, .4)
    for _ in range(7):
        a = rng.uniform(-1, 1); r = np.array([a, rng.uniform(.3, .9), rng.uniform(-.6, .5)]); d = r / np.linalg.norm(r); clump(r, onto(r) + (d + np.array([a * .5, -.1, 0])) * rng.uniform(.45, .75), rng.uniform(.26, .36), .5, .4)
    ob = shell("devil hair", dw(np.concatenate(HV)), np.concatenate(HF), mat, COL=np.concatenate(HC), LOC=np.concatenate(HL)); ob.pass_index = 7
    for k, v in old.items():
        if v is None: HERO.pop(k, None)
        else: HERO[k] = v
    mat.name = "devil hair"; h = bpy.data.materials.get("hero hair mat"); h and setattr(h, "name", "hair")
# ───── horns in heavy segments, fire in every second seam, the point molten ─────
def crspline(P, n=160):
    P = [np.array(p, float) for p in P]; Q = [2 * P[0] - P[1]] + P + [2 * P[-1] - P[-2]]; o = []
    for i in range(1, len(Q) - 2):
        a, b, c, d = Q[i - 1:i + 3]
        for t in np.linspace(0, 1, n // (len(P) - 1), endpoint=False): o.append(.5 * (2 * b + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t * t + (3 * b - 3 * c + d - a) * t ** 3))
    return np.array(o + [P[-1]])
def tube(path, segs, square=3.4, m=28, step=.13, power=1.0, start=0.0):  # path rows x, y, z, thickness; the colour channels say where on it: along, inside a segment, which one
    L = crspline(path, 260); s = np.concatenate([[0], np.cumsum(np.linalg.norm(np.diff(L[:, :3], axis=0), axis=1))]); t = s / s[-1]; X, d = L[:, :3], np.maximum(L[:, 3], .002) / 2
    T = np.gradient(X, axis=0); T /= np.linalg.norm(T, axis=1, keepdims=True); up = np.array([0, 0, -1.0]); A = np.cross(T, up); A /= np.linalg.norm(A, axis=1, keepdims=True); B = np.cross(A, T)
    q = t * segs; k = np.floor(q); f = q - k; ridge = np.where(k < segs - 1, 1 + step * (.55 - f) + step * .5 * np.exp(-((f - .06) / .05) ** 2) - step * 1.7 * np.exp(-(np.minimum(f, 1 - f) / .035) ** 2), 1.0)
    a = np.arange(m) / m * 2 * math.pi; e = 2 / square; ca, sa = sgn(np.cos(a), e), sgn(np.sin(a), e)
    V = X[:, None] + (A[:, None] * ca[None, :, None] + B[:, None] * sa[None, :, None]) * (d * ridge)[:, None, None]; n = len(X)
    seam = np.exp(-(np.minimum(f, 1 - f) / .05) ** 2) * (np.round(q) % 2 == 0) * (np.round(q) > 0) * (np.round(q) < segs - .5)
    col = np.repeat(np.stack([t, seam, (k * .37) % 1, np.ones(n)], -1)[:, None], m, 1).reshape(-1, 4); loc = np.stack([np.repeat(ca[None], n, 0) * d[:, None], np.repeat(s[:, None], m, 1), np.repeat(sa[None], n, 0) * d[:, None]], -1).reshape(-1, 3)
    return V.reshape(-1, 3), grid(m, n), col, loc
def horn_mat(nm="devil horn", tip=.80, base=("#0f0b14", "#3a3145", "#a796c8")):
    s = Nodes(nm); at = s.n("SeparateColor", {0: s.n("Attribute", attribute_name="Col").outputs["Color"]}); loc = s.n("Attribute", attribute_name="loc").outputs["Vector"]; t, seam = at.outputs[0], at.outputs[1]
    nz = s.n("TexNoise", {"Vector": s.n("Mapping", {"Vector": loc, "Scale": (5.0, 1.0, 5.0)}).outputs[0], "Scale": 1.6, "Detail": 6}).outputs[0]; rim = edge_of(s, .05 * LK); hot = s.ramp(t, tip, 1.0); glow = s.math("MAXIMUM", s.math("MULTIPLY", seam, DV.get("seams", 1.0)), hot)
    c = s.mix(s.ramp(nz, .3, .72), (*hx(base[0]), 1), (*hx(base[1]), 1)); c = s.mix(s.math("MULTIPLY", rim, .8), c, (*hx(base[2]), 1)); c = s.mix(glow, c, (*hx("#ff3a10"), 1))
    b = s.n("BsdfPrincipled", {"Base Color": c, "Roughness": s.ramp(nz, .3, .7, .34, .55), "Specular IOR Level": .6, "Coat Weight": .25, "Coat Roughness": .25}); s.put(b.inputs["Normal"], s.n("Bump", {"Height": nz, "Strength": .5, "Distance": .05 * LK}).outputs[0])
    s.put(b.inputs["Emission Color"], s.mix(s.ramp(glow, .25, 1.0), (*hx("#ff1e06"), 1), (*hx("#ffb340"), 1))); s.put(b.inputs["Emission Strength"], s.math("MULTIPLY", s.math("POWER", glow, 1.3), DV.get("hornglow", 3.4))); s.put(s.out.inputs["Surface"], b.outputs[0]); return s.m
def dhorns():
    H_ = DV.get("horn", [[.85, 1.62, .1, 1.10], [1.95, 1.78, .12, 1.02], [2.72, 2.60, -.02, .86], [2.62, 3.72, -.42, .62], [1.98, 4.62, -.95, .30], [1.60, 4.98, -1.2, .02]]); mat = horn_mat()
    for k in (1, -1):
        V, F, col, loc = tube([[k * p[0], *p[1:]] for p in H_], DV.get("segs", 10)); ob = shell(f"horn{k}", dl(V), F, mat, COL=col, LOC=loc + k * 7); ob.pass_index = 7
    for k in (1, -1):  # the ears, longer than a man's
        V, F, col, loc = tube([[k * 1.05, 1.02, .0, .60], [k * 1.55, 1.16, .16, .52], [k * 2.10, 1.42, .42, .26], [k * 2.45, 1.62, .62, .01]], 1, 2.2, 20, 0); s_ = V.reshape(-1, 20, 3)
        ob = shell(f"ear{k}", dl(V), F, bpy.data.materials["devil skin"], UV=np.full((len(V), 2), 9.0)); ob.pass_index = 7
# ───── the edge of his brows and the two spikes that grow out of his jaw, as in the game ─────
def dspikes():
    soot, bone = paint("body", "xsoot", False), paint("body", "xbone", False)
    for k in (1, -1):
        for nm, P, mt, c, sq in (("brow", DV.get("brow", [[.09, .075, -.98, .10], [.30, .235, -1.06, .19], [.58, .470, -1.08, .17], [.86, .770, -.98, .11], [1.08, 1.06, -.90, .01]]), soot, SOOT, 2.6), ("tusk", DV.get("tusk", [[.80, -.98, -.66, .30], [.97, -.62, -.90, .30], [1.02, -.22, -1.02, .20], [.95, .12, -1.10, .01]]), bone, BONE, 2.8)):
            if not P: continue
            V, F, col, loc = tube([[k * p[0], *p[1:]] for p in P], 1, sq, 20, 0); ob = shell(f"{nm}{k}", dw(V), F, mt, COL=col if nm == "tusk" else np.tile([*hx(c), 1.0], (len(V), 1)), LOC=loc * 1.6 + k * 3); ob.pass_index = 7
# ───── the broken crown: what is left of it hangs over his head in pieces, hot where it broke ─────
def dcrown():
    q = DV.get("ring", {}); R0, y0, tall, tilt = q.get("r", 1.36), q.get("y", 2.62), q.get("tall", 1.7), q.get("tilt", [-14, 0, 6]); gold = paint("body", "xgold", False); E_ = lambda a: rot3([math.radians(v) for v in a])
    s = Nodes("ember"); g = s.n("LayerWeight", {"Blend": .5}).outputs["Facing"]; b = s.n("BsdfPrincipled", {"Base Color": (*hx("#a80408"), 1), "Roughness": .32, "Specular IOR Level": .5}); s.put(b.inputs["Emission Color"], s.mix(g, (*hx("#ff3208"), 1), (*hx("#c00404"), 1))); b.inputs["Emission Strength"].default_value = q.get("gem", .9); s.put(s.out.inputs["Surface"], b.outputs[0])
    for i, (ph, half, h_, lift, lean) in enumerate(q.get("parts", [(4, 27, 1.0, .0, 0), (62, 21, .66, .10, 8), (-56, 21, .70, -.06, -6), (118, 24, .85, .08, 6), (-118, 24, .85, .0, -8)])):
        n = 61; u = np.linspace(-1, 1, n); a = np.radians(ph + u * half); top = .40 + tall * h_ * np.maximum(1 - np.abs(u) / .92, 0) ** 1.55 + .10 * np.exp(-((np.abs(u) - .97) / .06) ** 2); thick = .17
        rows = []
        for yy, rr in ((np.full(n, -.02), 1.0), (np.full(n, .05), 1.08), (np.full(n, .16), 1.0), (np.full(n, .33), 1.0), (np.full(n, .40), 1.08), (np.maximum(top * .5 + .2, .40), .75), (top, .14)): rows.append((yy, R0 + thick * rr))
        for yy, rr in ((top, .10), (np.maximum(top * .5 + .2, .40), .55), (np.full(n, .33), .8), (np.full(n, -.02), .8)): rows.append((yy, R0 - thick * rr))
        P = np.stack([np.stack([np.sin(a) * r_, y_, -np.cos(a) * r_], -1) for y_, r_ in rows]); m = len(rows); c0 = np.array([math.sin(math.radians(ph)) * R0, 0, -math.cos(math.radians(ph)) * R0]); P = (P - c0) @ E_([-10, 0, lean]).T + c0 + [0, lift, 0]
        F = []
        for r_ in range(m):
            k0, k1 = r_ * n, ((r_ + 1) % m) * n; F += [[k0 + j, k0 + j + 1, k1 + j + 1, k1 + j] for j in range(n - 1)]
        P = P.reshape(-1, 3) @ E_(tilt).T + [0, y0, .1]; ob = shell(f"crown{i}", dl(P), F, gold, COL=np.tile([*hx("#c98a2c"), 1.0], (len(P), 1)), LOC=P * 1.4); ob.pass_index = 7
        for j in (0, n - 1):  # the broken ends still glow
            e = P.reshape(m, n, 3)[:, j]; me = shell(f"end{i}{j}", dl(np.concatenate([e, [e.mean(0)]])), [[r_, (r_ + 1) % m, m, m] for r_ in range(m)], s.m); me.pass_index = 7
        w, hh = .20 * (.7 + .5 * h_), .30 * (.7 + .5 * h_); f_ = np.array([math.sin(math.radians(ph)), 0, -math.cos(math.radians(ph))]); sd = np.array([-f_[2], 0, f_[0]]); o = f_ * (R0 + thick * .95) + [0, .62 + .10 * h_, 0]
        G_ = np.array([o + sd * w, o + [0, hh, 0], o - sd * w, o - np.array([0, hh, 0]), o + f_ * .16]); G_ = (G_ - c0) @ E_([-10, 0, lean]).T + c0 + [0, lift, 0]; G_ = G_ @ E_(tilt).T + [0, y0, .1]; T_ = [G_[[0, 1, 4]], G_[[1, 2, 4]], G_[[2, 3, 4]], G_[[3, 0, 4]]]; P2 = np.concatenate(T_); ob = mesh_of(f"gem{i}", dl(P2), np.arange(12), np.arange(0, 12, 3), s.m); ob.pass_index = 7
def rot3(q): c, s_ = np.cos(q), np.sin(q); return np.array([[c[1], 0, s_[1]], [0, 1, 0], [-s_[1], 0, c[1]]]) @ np.array([[1, 0, 0], [0, c[0], -s_[0]], [0, s_[0], c[0]]]) @ np.array([[c[2], -s_[2], 0], [s_[2], c[2], 0], [0, 0, 1]])
# ───── the claw: three fingers and a thumb like the game's, each in joints, bent for the grip ─────
def dclaw():
    q = DV.get("hand", {}); D_ = np.array(q.get("dir", [.22, .88, -.42]), float); D_ /= np.linalg.norm(D_); Q_ = np.array(q.get("palm", [.10, -.30, -.95]), float); Q_ -= D_ * (Q_ @ D_); Q_ /= np.linalg.norm(Q_); G_ = np.stack([np.cross(-D_, -Q_), -D_, -Q_], -1); G_ = BM @ G_; mat = horn_mat("devil claw", tip=q.get("tip", .72), base=q.get("nail", ("#241a2c", "#6a5a74", "#e6dcff"))); plate = paint("body", "xsoot", False); V_, F_, n = [], [], 0; k_ = q.get("size", 1.0)
    def put(p, f): nonlocal n; V_.append(p); F_.append(f + n); n += len(p)
    p, f = lump((0, -.42, .0), q.get("palmsize", (1.80, 1.15, .95)), 7); put(p, f)
    def turn(v, ax, d): d = math.radians(d); return v * math.cos(d) + np.cross(ax, v) * math.sin(d) + ax * (ax @ v) * (1 - math.cos(d))
    S_ = q.get("side", -1); claws, kn = [], []
    for i, (x, y, z, spread, curl0, curl, l1, l2, l3, w) in enumerate(q.get("fingers", [(-.60, -.92, -.10, -17, 18, 34, .74, .62, 1.15, .52), (0.0, -.98, -.10, 0, 14, 32, .84, .68, 1.30, .56), (.60, -.92, -.10, 17, 18, 34, .74, .62, 1.15, .52), (-.92, -.30, -.30, -62, 30, 26, .60, .50, .98, .52)])):
        d = turn(np.array([0, -1.0, 0]), np.array([0, 0, 1.0]), spread); ax = np.cross(d, np.array([0, 0, -1.0])); ax /= np.linalg.norm(ax); d = turn(d, ax, curl0); a = np.array([x, y, z])
        for l, wd in ((l1, w), (l2, w * .90)):
            b = a + d * l; m = (a + b) / 2; Y = -d; Z = np.cross(ax, Y); R_ = np.stack([np.cross(Y, Z), Y, Z], -1); p, f = lump((0, 0, 0), (wd, l * 1.12, wd * .95), 6); put(p @ R_.T + m, f); out_ = np.cross(d, ax) * -1; out_ = out_ if out_[2] > 0 else -out_; kn.append([[*(a + d * l * .16 + out_ * wd * .30), wd * .62], [*(a + d * l * .02 + out_ * wd * .72), wd * .36], [*(a - d * l * .20 + out_ * wd * 1.12), .01]]); a = b; d = turn(d, ax, curl)
        c0, d0 = a - d * .10, d; pts = [[*c0, w * .84]]
        for t_ in (.30, .58, .82, 1.0): d0 = turn(d0, ax, 9); c0 = c0 + d0 * l3 * .27; pts.append([*c0, w * [.70, .46, .22, .01][len(pts) - 1]])
        claws.append(pts)
    M_ = np.array([S_ * -1, 1, 1.0]) * k_; P = np.concatenate(V_) * M_; F = np.concatenate(F_); ob = shell("devil hand", dl(P, G_, GP), F, plate, LOC=P, COL=np.tile([*hx(IRON), 1.0], (len(P), 1))); ob.pass_index = 8
    if q.get("spikes", 0):
        bone = paint("body", "xbone", False)
        for i, pts in enumerate(kn): V, F, col, loc = tube(pts, 1, 2.8, 16, 0); ob = shell(f"knuckle{i}", dl(V * M_, G_, GP), F, bone, COL=np.tile([*hx(BONE), 1.0], (len(V), 1)), LOC=loc * 1.6 + i); ob.pass_index = 8
    for i, pts in enumerate(claws): V, F, col, loc = tube(pts, 1, 2.6, 24, 0); ob = shell(f"claw{i}", dl(V * M_, G_, GP), F, mat, COL=col, LOC=loc + i * 3); ob.pass_index = 8
# ───── better stuff for what comes from the game ─────
def remat(x, m):
    if x.get("o") and m not in ("flat", "field", "puff"):
        c = x["c"].lower()
        if np.linalg.norm(np.array(x["p"][:3]) - CP) < 22 * LK:
            if m == "neon": return m
            if c == SOOT: return "xsoot"
            if c == IRON: return "xiron"
            if c == BONE: return "xbone"
            if c in (SKIN_, FOLD): return "xwing"
            if c == GOLD_: return "xgold"
    return remat_hero(x, m)
def paint(where, mat, clear):
    if mat not in ("xsoot", "xiron", "xbone", "xwing"): return paint_hero(where, mat, clear)
    if mat in bpy.data.materials: return bpy.data.materials[mat]
    s = Nodes(mat); col = s.n("Attribute", attribute_name="Col").outputs["Color"]; loc = s.n("Attribute", attribute_name="loc").outputs["Vector"]; C3 = lambda h: (*hx(h), 1)
    noise = lambda sc_, d=4, st=None, ro=.55: s.n("TexNoise", {"Vector": s.n("Mapping", {"Vector": loc, "Scale": st}).outputs[0] if st else loc, "Scale": sc_, "Detail": d, "Roughness": ro}).outputs[0]
    if mat in ("xsoot", "xiron"):  # burnt stone; in a few cracks it still glows
        warp = s.n("VectorMath", {0: loc, 1: s.n("VectorMath", {0: s.n("TexNoise", {"Vector": loc, "Scale": 1.1, "Detail": 3}).outputs["Color"], 3: .6}, operation="SCALE").outputs[0]}, operation="ADD").outputs[0]
        cell = s.n("TexVoronoi", {"Vector": warp, "Scale": .62}, feature="DISTANCE_TO_EDGE").outputs[0]; wide, thin = s.ramp(cell, .075, .0), s.ramp(cell, .026, .0); where_ = s.ramp(noise(.55, 2), .52, .66); a = noise(1.5, 6); rim = edge_of(s, .075 * LK)
        dark, mid, light = [C3(h) for h in (("#0b0910", "#2c2439", "#8d7cc0") if mat == "xsoot" else ("#1a1622", "#4c4260", "#b9a9e6"))]
        c = s.mix(s.ramp(a, .32, .72), dark, mid); c = s.mix(s.math("MULTIPLY", rim, .70), c, light); c = s.mix(s.math("MULTIPLY", wide, .8), c, C3("#050307")); heat = s.math("MULTIPLY", thin, where_); c = s.mix(heat, c, C3("#ff3a10"))
        b = s.n("BsdfPrincipled", {"Base Color": c, "Roughness": s.ramp(a, .3, .7, .36, .62), "Specular IOR Level": .6, "Metallic": .0 if mat == "xsoot" else .35, "Coat Weight": .15, "Coat Roughness": .3})
        s.put(b.inputs["Normal"], s.n("Bump", {"Height": s.math("SUBTRACT", a, s.math("MULTIPLY", wide, .8)), "Strength": .6, "Distance": .08 * LK}).outputs[0])
        s.put(b.inputs["Emission Color"], s.mix(heat, C3("#ff2206"), C3("#ff9a2e"))); s.put(b.inputs["Emission Strength"], s.math("MULTIPLY", heat, DV.get("cracks", 3.0)))
    elif mat == "xbone":
        a = noise(1.4, 5, (1.0, 1.0, .35)); ao = s.n("AmbientOcclusion", {"Distance": .5 * LK}, samples=6).outputs["AO"]; rim = edge_of(s, .05 * LK)
        c = s.mix(s.ramp(ao, .15, .75), C3(DV.get("bone", ["#6a4036", "#c2a892"])[0]), C3(DV.get("bone", ["#6a4036", "#c2a892"])[1])); c = s.mix(s.math("MULTIPLY", s.ramp(a, .45, .75), .45), c, C3("#b48a74")); c = s.mix(s.math("MULTIPLY", rim, .6), c, C3("#f0dcc8"))
        b = s.n("BsdfPrincipled", {"Base Color": c, "Roughness": .42, "Subsurface Weight": .08, "Subsurface Scale": .3, "Coat Weight": .3, "Coat Roughness": .2, "Emission Color": C3("#ff9a5a"), "Emission Strength": .05}); s.put(b.inputs["Normal"], s.n("Bump", {"Height": a, "Strength": .4, "Distance": .05 * LK}).outputs[0])
    else:  # the skin of his wings: the light behind it shows through, dark red, with veins
        warp = s.n("VectorMath", {0: loc, 1: s.n("VectorMath", {0: s.n("TexNoise", {"Vector": loc, "Scale": .5, "Detail": 3}).outputs["Color"], 3: 1.2}, operation="SCALE").outputs[0]}, operation="ADD").outputs[0]
        cell = s.n("TexVoronoi", {"Vector": s.n("Mapping", {"Vector": warp, "Scale": (1.0, .45, .45)}).outputs[0], "Scale": .55}, feature="DISTANCE_TO_EDGE").outputs[0]; vein = s.ramp(cell, .06, .0); a = noise(.6, 5)
        c = s.mix(s.ramp(a, .3, .7), C3("#1b0812"), C3("#43101e")); t = s.mix(s.ramp(a, .3, .7), C3("#7a0e1a"), C3("#e23a22")); t = s.mix(s.math("MULTIPLY", vein, .8), t, C3("#2a040a"))
        d = s.n("BsdfPrincipled", {"Base Color": c, "Roughness": .5, "Sheen Weight": .3, "Sheen Tint": C3("#ff6a7a")}); s.put(d.inputs["Normal"], s.n("Bump", {"Height": s.math("ADD", a, vein), "Strength": .5, "Distance": .08 * LK}).outputs[0])
        b = s.n("MixShader", {0: DV.get("thin", .5), 1: d.outputs[0], 2: s.n("BsdfTranslucent", {"Color": t}).outputs[0]})
    s.put(s.out.inputs["Surface"], b.outputs[0]); return s.m
def build():
    build_hero(); dface(); dhair(); dhorns(); dspikes()
    if DV.get("crown", 1): dcrown()
    if DV.get("claw", 1): dclaw()
