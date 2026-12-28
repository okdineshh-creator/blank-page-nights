# The hero's own head, hair and burning fist. Runs inside cyc.py (R["extra"] names this file) and uses its names.
# skip(x) says which of the game's pieces stay out, build() puts the new ones in.
HERO = R.get("hero", {}); THING = S["things"][HERO.get("thing", 1) - 1]
def fr(a): a = np.array(a, float); return a[3:12].reshape(3, 3), a[:3]
HM, HP = fr(THING["bones"]["Head"]); WM, WP = fr(THING["bones"]["WristR"]); K1 = THING["scale"]
def skip(x):
    if not x.get("o") or "p" not in x: return False
    p, c = np.array(x["p"][:3]), x["c"].lower()
    if HERO.get("ogre") and c == "#66fff4" and not x.get("seen") and np.linalg.norm(p - np.array(S["things"][HERO["ogre"] - 1]["bones"]["Head"][:3])) < 1.03 * S["things"][HERO["ogre"] - 1]["scale"]: x["s"] = [v * w for v, w in zip(x["s"], HERO.get("eyesize", [1.2, 1.45, 1.1]))]; x["seen"] = 1; o_ = S["things"][HERO["ogre"] - 1]; x["p"] = list(p + fr(o_["bones"]["Head"])[0] @ np.array(HERO.get("eyemove", [0, -.03, -.10]), float) * o_["scale"]) + list(x["p"][3:])
    if HERO.get("ogre") and HERO.get("skull") and c == "#959ac5" and np.linalg.norm(p - np.array(S["things"][HERO["ogre"] - 1]["bones"]["Head"][:3])) < .3 * S["things"][HERO["ogre"] - 1]["scale"]: x["c"] = HERO["skull"]
    if np.linalg.norm(p - HP) < 1.1 * K1 and c in ("#f2c79e", "#3a2a22", "#1b1830"): return True
    if HERO.get("ogre") and c == "#66fff4" and not x.get("seen") and np.linalg.norm(p - np.array(S["things"][HERO["ogre"] - 1]["bones"]["Chest"][:3])) < 1.6 * S["things"][HERO["ogre"] - 1]["scale"]: x["c"], x["gem"] = "#60b8e0", 1
    if HERO.get("ogre") and c == "#daf8ff" and x["k"] == "corner" and not x.get("seen") and "Jaw" in S["things"][HERO["ogre"] - 1]["bones"]:  # the tusks stand a little outside the jaw, so their sides do not cut each other
        o_ = S["things"][HERO["ogre"] - 1]; Mj, Pj = fr(o_["bones"]["Jaw"]); q_ = Mj.T @ (p - Pj) / o_["scale"]
        if np.linalg.norm(q_ - [np.sign(q_[0]) * .47, .12, -.41]) < .12: x["seen"] = 1; x["p"] = list(p + Mj @ np.array([np.sign(q_[0]) * .055, .02, -.03]) * o_["scale"]) + list(x["p"][3:])
    if HERO.get("fist") and np.linalg.norm(p - WP) < .3 * K1 and c == "#f2c79e": return True
    if HERO.get("glove") and c == "#f2c79e" and np.linalg.norm(p - HP) > 1.1 * K1: x["c"] = "#2a1d5a"  # the other hand wears the same glove
    return False
A3 = np.array([.63, .62, .60]) * HERO.get("size", 1.2) * K1  # half the head: wide, high, deep
OFF = np.array(HERO.get("off", [0, .17, 0]), float) * K1
def wld(p, M=HM, P=HP, scale=A3, off=OFF): return ((np.asarray(p, float) * scale + off) @ M.T + P) @ C.T  # head measures to Blender
def grid(nu, nv, closed=True, base=0):
    i, j = np.meshgrid(np.arange(nu if closed else nu - 1), np.arange(nv - 1)); a = j * nu + i; b = j * nu + (i + 1) % nu
    return (np.stack([a, b, b + nu, a + nu], -1).reshape(-1, 4) + base)
def sgn(v, e): return np.sign(v) * np.abs(v) ** e
def skull(grow=1.0, nu=128, nv=72, n=3.3, m=3.6):
    t = np.linspace(-1, 1, nv); y = np.sin(t * math.pi / 2) ; y = np.sign(y) * np.abs(y) ** .9; r = (1 - np.abs(y) ** m) ** (1 / m); u = np.linspace(0, 2 * math.pi, nu, endpoint=False)
    X = sgn(np.cos(u), 2 / n)[None] * r[:, None]; Z = sgn(np.sin(u), 2 / n)[None] * r[:, None]; Y = np.repeat(y[:, None], nu, 1)
    low = np.clip((-.05 - Y) / .95, 0, 1); X = X * (1 - .17 * low ** 1.5); Z = np.where(Z < 0, Z * (1 - .05 * low), Z * (1 - .22 * low))
    return np.stack([X, Y, Z], -1).reshape(-1, 3) * grow, grid(nu, nv)
def shell(nm, P, F, mat, **k):
    F = np.asarray(F); return mesh_of(nm, P, F.reshape(-1), np.arange(len(F)) * F.shape[1], mat, **k)

# ───── skin and face ─────
def skin_mat(nm, tex=None):
    s = Nodes(nm); base = (*hx(HERO.get("skin", "#f0b487")), 1); col = base; glow = None
    if tex:
        T = np.load(tex); n = T.shape[0]
        def img(name, rgb, a=None):
            im = bpy.data.images.new(name, n, n, alpha=True, float_buffer=True); im.colorspace_settings.name = "Non-Color"; px = np.ones((n, n, 4), np.float32); px[..., :3] = lin(rgb[::-1] / 255.0)
            if a is not None: px[..., 3] = a[::-1] / 255.0
            im.pixels.foreach_set(px.ravel()); im.alpha_mode = "CHANNEL_PACKED"; return im
        uv = s.n("Attribute", attribute_name="pat").outputs["Vector"]
        t1 = s.n("TexImage", {"Vector": uv}, image=img("face", T[..., :3], T[..., 3]), extension="CLIP"); t2 = s.n("TexImage", {"Vector": uv}, image=img("faceglow", T[..., 4:7]), extension="CLIP")
        col = s.mix(t1.outputs["Alpha"], base, t1.outputs["Color"]); glow = t2.outputs["Color"]
    b = s.n("BsdfPrincipled", {"Base Color": col, "Roughness": .42, "Subsurface Weight": .12, "Subsurface Radius": (.25, .09, .05), "Subsurface Scale": .3, "Coat Weight": .15, "Coat Roughness": .3})
    if glow is not None: s.put(b.inputs["Emission Color"], glow); b.inputs["Emission Strength"].default_value = HERO.get("eyes", 1.6)
    s.put(s.out.inputs["Surface"], b.outputs[0]); return s.m
def head():
    P, F = skull(); front = P[:, 2] < -.35
    uv = np.where(front[:, None], P[:, :2] * [-.5, .5] + .5, 9.0)  # the head looks along -z, so its right is the left side of the picture
    ob = shell("hero head", wld(P), F, skin_mat("skin face", f"{HOME}/gp/new/tex/face.npy"), UV=uv); ob.pass_index = 3

# ───── hair ─────
rng = np.random.default_rng(HERO.get("seed", 11)); HV, HF, HC, HL, HN = [], [], [], [], 0
def onto(d, grow=1.0):  # the place on the skull in this direction
    d = np.asarray(d, float); return d / (np.sum(np.abs(d) ** 3.4)) ** (1 / 3.4) * grow
def clump(root, tip, wide, thick=.42, lift=.45, bend=None, t0=0.0, sharp=.85, hue=None, belly=.28, up=None, cool=0.0):
    global HN
    n, m = 22, 18; p0 = onto(root, .93); nrm = np.asarray(root, float) / np.linalg.norm(root); p3 = np.asarray(tip, float); L = np.linalg.norm(p3 - p0)
    p1 = p0 + nrm * L * lift; p2 = p3 - (p3 - p1) * .42 + (np.asarray(bend, float) if bend is not None else 0); t = np.linspace(0, 1, n)[:, None]; q = 1 - t
    X = p0 * q ** 3 + 3 * p1 * q * q * t + 3 * p2 * q * t * t + p3 * t ** 3; D = np.gradient(X, axis=0); D /= np.linalg.norm(D, axis=1, keepdims=True)
    hint = X / np.linalg.norm(X, axis=1, keepdims=True) if up is None else np.repeat(np.asarray(up, float)[None], n, 0)
    side = np.cross(D, hint); side /= np.maximum(np.linalg.norm(side, axis=1, keepdims=True), 1e-6); out_ = np.cross(side, D)
    tt = t[:, 0]; w = np.where(tt < belly, .62 + .38 * np.sin(tt / belly * math.pi / 2), np.maximum(1 - (tt - belly) / (1 - belly), 0) ** sharp) * wide / 2; w = np.maximum(w, .004)
    a = np.arange(m) / m * 2 * math.pi; ca, sa = np.cos(a), np.sin(a)
    # a lens with a ridge along its back and shallow furrows, like carved hair
    prof = np.sign(sa) * np.abs(sa) ** 1.35 * np.where(sa > 0, 1.0, .55) * (1 + .10 * np.cos(a * 6 + rng.uniform(0, 6)))
    V = X[:, None] + side[:, None] * (ca[None, :, None] * w[:, None, None]) + out_[:, None] * (prof[None, :, None] * w[:, None, None] * thick * 2 * .62)
    HV.append(V.reshape(-1, 3)); HF.append(grid(m, n, True, HN)); tone = rng.uniform(.82, 1.18) if hue is None else hue
    HC.append(np.repeat(np.stack([tt, np.full(n, tone), np.full(n, cool), np.ones(n)], -1)[:, None], m, 1).reshape(-1, 4)); HL.append(np.stack([np.repeat(ca[None], n, 0) * w[:, None] / max(wide, 1e-6), np.repeat(tt[:, None], m, 1) * L, np.full((n, m), rng.uniform(0, 50))], -1).reshape(-1, 3)); HN += n * m
def hair_mat():
    s = Nodes("hair"); at = s.n("SeparateColor", {0: s.n("Attribute", attribute_name="Col").outputs["Color"]}); loc = s.n("Attribute", attribute_name="loc").outputs["Vector"]
    dark, mid, tip = [(*hx(c), 1) for c in HERO.get("hair", ["#08070f", "#1b1633", "#ff7a1c"])]
    strands = s.n("TexNoise", {"Vector": s.n("Mapping", {"Vector": loc, "Scale": (16.0, .9, 1.0)}).outputs[0], "Scale": 1.0, "Detail": 3}).outputs[0]
    c = s.mix(s.ramp(at.outputs[0], .05, .75), dark, mid); c = s.mix(s.math("MULTIPLY", s.math("MULTIPLY", s.ramp(at.outputs[0], HERO.get("tipfrom", .66), 1.0), HERO.get("tips", .85)), s.math("SUBTRACT", 1.0, at.outputs[2])), c, tip)
    c = s.n("HueSaturation", {"Color": c, "Value": s.math("MULTIPLY", at.outputs[1], s.ramp(strands, .3, .7, .72, 1.3))}).outputs[0]
    b = s.n("BsdfPrincipled", {"Base Color": c, "Roughness": s.ramp(strands, .3, .7, .30, .46), "Specular IOR Level": HERO.get("hairshine", .5), "Specular Tint": (*hx(HERO.get("hairtint", "#8a5cff")), 1), "Coat Weight": 0.0})
    s.put(b.inputs["Normal"], s.n("Bump", {"Height": strands, "Strength": .35, "Distance": .03}).outputs[0])
    s.put(b.inputs["Emission Color"], tip); s.put(b.inputs["Emission Strength"], s.math("MULTIPLY", s.math("MULTIPLY", s.math("POWER", s.ramp(at.outputs[0], HERO.get("tipfrom", .66), 1.0), 1.6), HERO.get("tipglow", .55)), s.math("SUBTRACT", 1.0, at.outputs[2])))
    s.put(s.out.inputs["Surface"], b.outputs[0]); return s.m
def hair():
    W = np.array(HERO.get("wind", [-.42, .20, .10]), float); j = lambda v=.06: rng.uniform(-v, v, 3)
    # what lies on the skull under everything
    P, F = skull(1.045); f = P[F].mean(1); ang = np.abs(f[:, 0]); keep = np.where(f[:, 2] < -.55, f[:, 1] > .74 - .42 * np.clip(ang - .45, 0, 1), np.where(f[:, 2] < .1, f[:, 1] > -.02 + .45 * np.clip((-f[:, 2] - .1) / .45, 0, 1), f[:, 1] > -.62))
    C0 = np.tile([.0, .8, 0, 1.0], (len(P), 1)); ob = shell("hero cap", wld(P), F[keep], hair_mat(), COL=C0, LOC=P * [3, 1, 3]); ob.pass_index = 3
    # the fringe falls from one parting to both sides
    for x, tip, w, ln in [(.40, (.60, .13, -1.26), .40, .5), (.52, (.92, -.10, -1.16), .46, .5), (.66, (1.12, -.52, -.96), .42, .45),
                          (.26, (.10, -.06, -1.36), .50, .55), (.14, (-.30, .13, -1.36), .50, .6), (.02, (-.64, .02, -1.30), .56, .6), (-.16, (-.98, -.16, -1.16), .56, .55), (-.40, (-1.20, -.56, -.94), .48, .5)]:
        clump((x, .98, -.50), np.array(tip) + j(.03), w, .40, ln, bend=(0, .22, -.12), belly=.42, cool=HERO.get("fringecool", .8))
    for x, tip, w in [(.32, (.36, .26, -1.33), .20), (.08, (-.12, .22, -1.38), .22), (-.05, (-.50, .24, -1.33), .22), (.46, (.78, .22, -1.22), .2)]: clump((x, .98, -.52), np.array(tip) + j(.03), w, .42, .55, bend=(0, .2, -.12), belly=.4, cool=HERO.get("fringecool", .8))
    # above the forehead: blades of different size that go up and with the wind
    for x, tip, w in [(.86, (1.62, 1.10, -.62), .60), (.62, (1.30, 1.78, -.72), .74), (.30, (.70, 1.98, -.86), .62), (.02, (.10, 2.42, -.66), .86), (-.34, (-.62, 2.02, -.80), .66), (-.60, (-1.36, 2.02, -.60), .84), (-.86, (-1.78, 1.22, -.58), .66)]:
        clump((x, 1.0, -.66), np.array(tip) + W * .9 + j(.08), w, .48, .34, bend=(0, .02, -.16), belly=.30, sharp=.95)
    for x, tip, w in [(.74, (1.52, 1.52, -.1), .62), (.44, (1.08, 2.26, -.12), .76), (.10, (.36, 2.60, -.10), .70), (-.26, (-.50, 2.70, -.05), .80), (-.62, (-1.42, 2.12, -.05), .74), (-.86, (-1.92, 1.52, .0), .62)]:
        clump((x, 1.0, -.18), np.array(tip) + W + j(.10), w, .46, .40, belly=.30, sharp=.95)
    for x, tip, w in [(.7, (1.45, 1.4, .8), .62), (.25, (.6, 2.1, 1.0), .7), (-.2, (-.55, 2.2, 1.05), .7), (-.65, (-1.5, 1.65, .9), .66)]: clump((x, .9, .6), np.array(tip) + W + j(.10), w, .46, .42)
    # the sides
    for k in (1, -1):
        w0 = W * (.5 if k > 0 else 1.0)
        for r, tip, w in [((1, .55, -.42), (1.72, .78, -.42), .52), ((1, .30, -.12), (1.78, .30, -.10), .52), ((1, .62, .20), (1.86, 1.02, .30), .56), ((1, .05, .25), (1.66, -.18, .30), .5), ((1, .40, .62), (1.66, .60, .85), .54), ((.9, -.15, .75), (1.42, -.52, .82), .48)]:
            clump((k * r[0], r[1], r[2]), np.array([k * tip[0], tip[1], tip[2]]) + w0 * .8 + j(.07), w, .44, .34)
        clump((k * 1.0, .42, -.66), (k * 1.04, -.72, -.84), .34, .42, .16, belly=.4, cool=.8); clump((k * 1.0, .30, -.46), (k * 1.10, -.56, -.55), .32, .42, .16, belly=.4, cool=.8)
    for x in (-.7, -.25, .25, .7):
        clump((x, .35, 1), np.array([x * 1.6, .35, 1.85]) + W + j(.1), .6, .44); clump((x, -.25, 1), np.array([x * 1.5, -.65, 1.55]) + W * .5 + j(.1), .52, .44)
    # thin ones that break the outline
    for _ in range(HERO.get("thin", 16)):
        a = rng.uniform(-1, 1); r = np.array([a, rng.uniform(.55, 1.0), rng.uniform(-.75, .5)]); d = r / np.linalg.norm(r); d = d + W * .7 + np.array([a * .35, .25, 0]); clump(r, onto(r) + d * rng.uniform(.55, .95), rng.uniform(.14, .24), .5, .4)
    P = np.concatenate(HV); ob = shell("hero hair", wld(P), np.concatenate(HF), bpy.data.materials["hair"], COL=np.concatenate(HC), LOC=np.concatenate(HL)); ob.pass_index = 3

# ───── the right hand as a fist: the arm points along -y, the back of the hand along -z ─────
def lump(c, s, n=5.0, rot=None, nu=40, nv=22):  # a box with round edges
    v = np.linspace(-math.pi / 2, math.pi / 2, nv); u = np.linspace(0, 2 * math.pi, nu, endpoint=False); e = 2 / n
    P = np.stack([sgn(np.cos(v), e)[:, None] * sgn(np.cos(u), e)[None], np.repeat(sgn(np.sin(v), e)[:, None], nu, 1), sgn(np.cos(v), e)[:, None] * sgn(np.sin(u), e)[None]], -1).reshape(-1, 3) * np.array(s) / 2
    if rot: a = [math.radians(q) for q in rot]; ca, sa = np.cos(a), np.sin(a); Rx = np.array([[1, 0, 0], [0, ca[0], -sa[0]], [0, sa[0], ca[0]]]); Ry = np.array([[ca[1], 0, sa[1]], [0, 1, 0], [-sa[1], 0, ca[1]]]); Rz = np.array([[ca[2], -sa[2], 0], [sa[2], ca[2], 0], [0, 0, 1]]); P = P @ (Ry @ Rx @ Rz).T
    return P + np.array(c), grid(nu, nv)
def glove_mat():  # a dark leather glove; fire shines out between the fingers
    s = Nodes("glove"); loc = s.n("Attribute", attribute_name="loc").outputs["Vector"]; y = s.n("SeparateXYZ", {0: loc}).outputs[1]; h_ = HERO.get("hot", 1.0); size = K1
    ao = s.n("AmbientOcclusion", {"Distance": .20}, samples=8, only_local=True).outputs["AO"]; nz = s.n("TexNoise", {"Vector": loc, "Scale": 5.0, "Detail": 5}).outputs[0]; fine = s.n("TexNoise", {"Vector": loc, "Scale": 26.0, "Detail": 3}).outputs[0]
    heat = s.math("MULTIPLY", s.ramp(ao, .62, .20), s.ramp(y, .10, -.30)); rim = edge_of(s, .035 * size)
    c = s.mix(s.ramp(nz, .3, .7), (*hx(HERO.get("glove", ["#1d1440", "#33246e", "#8f7bf0"])[0]), 1), (*hx(HERO.get("glove", ["#1d1440", "#33246e", "#8f7bf0"])[1]), 1)); c = s.mix(s.math("MULTIPLY", rim, .75), c, (*hx(HERO.get("glove", ["#1d1440", "#33246e", "#8f7bf0"])[2]), 1)); c = s.mix(heat, c, (*hx("#ff5208"), 1))
    b = s.n("BsdfPrincipled", {"Base Color": c, "Roughness": s.ramp(nz, .3, .7, .36, .54), "Specular IOR Level": .55, "Coat Weight": .15, "Coat Roughness": .3})
    s.put(b.inputs["Normal"], s.n("Bump", {"Height": s.math("ADD", s.math("MULTIPLY", nz, .7), s.math("MULTIPLY", fine, .3)), "Strength": .30, "Distance": .03}).outputs[0])
    s.put(b.inputs["Emission Color"], s.mix(s.ramp(heat, .35, 1.0), (*hx("#ff3404"), 1), (*hx("#ffc23c"), 1))); s.put(b.inputs["Emission Strength"], s.math("MULTIPLY", s.math("POWER", heat, 1.2), 5.0 * h_)); s.put(s.out.inputs["Surface"], b.outputs[0]); return s.m
def hot_mat():  # skin that glows from within: between the fingers and over the knuckles
    s = Nodes("skin hot"); loc = s.n("Attribute", attribute_name="loc").outputs["Vector"]; y = s.n("SeparateXYZ", {0: loc}).outputs[1]; h_ = HERO.get("hot", 1.0)
    ao = s.n("AmbientOcclusion", {"Distance": .22}, samples=8, only_local=True).outputs["AO"]; along = s.ramp(y, -.10, -.75); nz = s.n("TexNoise", {"Vector": loc, "Scale": 3.2, "Detail": 4}).outputs[0]
    crease = s.math("MULTIPLY", s.ramp(ao, .60, .22), s.ramp(y, .05, -.35)); veil = s.math("MULTIPLY", along, s.ramp(nz, .42, .70)); heat = s.math("MINIMUM", s.math("ADD", crease, s.math("MULTIPLY", veil, .42)), 1.0)
    c = s.mix(s.math("MULTIPLY", along, .45), (*hx(HERO.get("fistskin", "#ffcb92")), 1), (*hx("#ff9436"), 1)); c = s.mix(heat, c, (*hx("#ff5208"), 1))
    b = s.n("BsdfPrincipled", {"Base Color": c, "Roughness": .42, "Subsurface Weight": .12, "Subsurface Radius": (.25, .09, .05), "Subsurface Scale": .3, "Coat Weight": .15, "Coat Roughness": .3})
    s.put(b.inputs["Emission Color"], s.mix(s.ramp(heat, .45, 1.0), (*hx("#ff2a00"), 1), (*hx("#ff7c12"), 1))); s.put(b.inputs["Emission Strength"], s.math("MULTIPLY", s.math("POWER", heat, 1.3), 2.0 * h_)); s.put(s.out.inputs["Surface"], b.outputs[0]); return s.m
def fist():
    k = HERO.get("fistsize", 1.0); P, F, n = [], [], 0; q_ = HERO.get("blocky", 1.0); parts = [((0, -.34, -.02), (1.06, .70, .92), 5 + 2 * q_)]
    for i in range(4):
        x = (i - 1.5) * .268; h = [.0, .035, .02, -.03][i]
        parts += [((x, -.66 - h, -.06), (.262, .46, .80), 4.2 + 2.6 * q_), ((x, -.70 - h * .5, .30), (.255, .40, .50), 4.2 + 2.6 * q_)]
    parts += [((.10, -.86, .40), (.74, .30, .30), 3.6 + 2.6 * q_, (0, 0, 10)), ((.50, -.52, .30), (.30, .56, .40), 3.6 + 2.6 * q_)]
    for q in parts:
        p, f = lump(*q[:3], rot=q[3] if len(q) > 3 else None); P.append(p * k); F.append(f + n); n += len(p)
    P = np.concatenate(P) * K1; ob = shell("hero fist", (P @ WM.T + WP) @ C.T, np.concatenate(F), glove_mat() if HERO.get("glove") else hot_mat() if HERO.get("hot", 1.0) else skin_mat("skin plain"), LOC=P / K1); ob.pass_index = 4
# ───── better stuff for the shapes of the game ─────
NEW = {"#60b8e0": "xice", "#daf8ff": "xrim", "#40365a": "xfur", "#17172c": "xfur", "#959ac5": "xsilver", "#ffc45c": "xgold"}
def remat(x, m):
    if x.get("gem"): return "xgem"
    if not x.get("o") or m in ("neon", "flat", "field", "puff"): return m
    c = x["c"].lower()
    if HERO.get("ogre") and c == "#60b8e0":
        o = S["things"][HERO["ogre"] - 1]
        if np.linalg.norm(np.array(x["p"][:3]) - np.array(o["bones"]["Head"][:3])) < 1.45 * o["scale"] and x["k"] in ("wedge",): return "xbrow"
    if c == HERO.get("skull"): return "xfur"
    if c in NEW: return NEW[c]
    if m == "smooth" and np.linalg.norm(np.array(x["p"][:3]) - HP) < 4.5 * K1 and max(hx(c)) < .12: return "xcloth"
    return m
def edge_of(s, r=.10):  # bright where a surface bends: the worn edge of a block
    d = s.n("VectorMath", {0: s.n("Bevel", {"Radius": r}, samples=6).outputs[0], 1: s.n("NewGeometry").outputs["Normal"]}, operation="DOT_PRODUCT").outputs["Value"]
    return s.ramp(d, .995, .90)
def paint(where, mat, clear):
    if mat not in ("xice", "xbrow", "xshard", "xgem", "xrim", "xfur", "xsilver", "xgold", "xcloth"): return None
    if mat in bpy.data.materials: return bpy.data.materials[mat]
    s = Nodes(mat); col = s.n("Attribute", attribute_name="Col").outputs["Color"]; loc = s.n("Attribute", attribute_name="loc").outputs["Vector"]; size = R.get("size", 1)
    noise = lambda sc_, d=4, st=None, ro=.55: s.n("TexNoise", {"Vector": s.n("Mapping", {"Vector": loc, "Scale": st}).outputs[0] if st else loc, "Scale": sc_, "Detail": d, "Roughness": ro}).outputs[0]
    face = s.n("LayerWeight", {"Blend": .5}).outputs["Facing"]
    if mat == "xrim":
        a = noise(1.2, 4); b = s.n("BsdfPrincipled", {"Base Color": s.mix(s.ramp(face, .10, .85), (*hx("#e6f2ff"), 1), (*hx("#7dbdf2"), 1)), "Roughness": .30, "Coat Weight": .5, "Coat Roughness": .1, "Emission Color": (*hx("#8fd0ff"), 1), "Emission Strength": .05}); s.put(b.inputs["Normal"], s.n("Bump", {"Height": a, "Strength": .2, "Distance": .05 * size}).outputs[0])
    elif mat in ("xice", "xbrow", "xshard", "xgem"):
        deep, clear_, white = [(*hx(c), 1) for c in {"xice": ("#0c4fc0", "#35c6ff", "#eafdff"), "xbrow": ("#0a2f86", "#1f86d8", "#9fe6ff"), "xshard": ("#4fb4ff", "#b4f3ff", "#ffffff"), "xgem": ("#16b4e0", "#7af4ff", "#ffffff")}[mat]]
        warp = s.n("VectorMath", {0: loc, 1: s.n("VectorMath", {0: s.n("TexNoise", {"Vector": loc, "Scale": 1.4, "Detail": 3}).outputs["Color"], 3: .55}, operation="SCALE").outputs[0]}, operation="ADD").outputs[0]
        crack = lambda sc_, w: s.ramp(s.n("TexVoronoi", {"Vector": warp, "Scale": sc_}, feature="DISTANCE_TO_EDGE").outputs[0], w, 0.0)
        c = s.mix(s.ramp(face, .10, .85), deep, clear_); c = s.mix(s.ramp(noise(.9, 5), .42, .72, 0, .7), c, clear_)
        lines = s.math("MAXIMUM", s.math("MULTIPLY", crack(.75, .035), .85), s.math("MULTIPLY", crack(1.9, .022), .45)); rim = edge_of(s, .13 * size)
        up = s.n("SeparateXYZ", {0: s.n("NewGeometry").outputs["Normal"]}).outputs[2]; frost = s.math("MULTIPLY", s.ramp(s.math("ADD", up, s.math("MULTIPLY", noise(1.8, 6), .7)), .75, 1.25), .75)
        c = s.mix(s.math("MINIMUM", s.math("ADD", s.math("MAXIMUM", lines, rim), frost), 1.0), c, white)
        b = s.n("BsdfPrincipled", {"Base Color": c, "Roughness": s.ramp(noise(2.4, 4), .3, .7, .45, .6) if mat == "xbrow" else s.ramp(noise(2.4, 4), .3, .7, .08, .32), "Specular IOR Level": .25 if mat == "xbrow" else .8, "Coat Weight": 0.0 if mat == "xbrow" else .7, "Coat Roughness": .06})
        s.put(b.inputs["Normal"], s.n("Bump", {"Height": s.math("ADD", noise(1.3, 6), s.math("MULTIPLY", lines, -.35)), "Strength": .55, "Distance": .09 * size}).outputs[0])
        s.put(b.inputs["Emission Color"], s.mix(s.math("MAXIMUM", lines, rim), deep, clear_)); s.put(b.inputs["Emission Strength"], s.math("ADD", {"xice": HERO.get("iceglow", .32), "xbrow": .08, "xshard": 1.5, "xgem": 1.1}[mat], s.math("MULTIPLY", s.math("MAXIMUM", lines, rim), .5)))
    elif mat == "xfur":
        hairs = noise(1.0, 5, (13.0, 2.2, 13.0), .6); tufts = noise(2.6, 3); h_ = s.math("ADD", s.math("MULTIPLY", hairs, .7), s.math("MULTIPLY", tufts, .6))
        c = s.n("HueSaturation", {"Color": col, "Saturation": 1.15, "Value": s.math("MULTIPLY", HERO.get("fur", 1.7), s.ramp(h_, .4, .9, .55, 1.35))}).outputs[0]
        b = s.n("BsdfPrincipled", {"Base Color": c, "Roughness": .62, "Sheen Weight": .9, "Sheen Roughness": .35, "Sheen Tint": (*hx("#a79bff"), 1)})
        s.put(b.inputs["Normal"], s.n("Bump", {"Height": h_, "Strength": .85, "Distance": .07 * size}).outputs[0])
    elif mat == "xsilver":
        a = noise(1.6, 6); rim = edge_of(s, .08 * size); c = s.mix(rim, s.n("HueSaturation", {"Color": col, "Value": s.ramp(a, .3, .7, .75, 1.15)}).outputs[0], (*hx("#eef0ff"), 1))
        b = s.n("BsdfPrincipled", {"Base Color": c, "Roughness": s.ramp(a, .3, .7, .26, .5), "Metallic": .55}); s.put(b.inputs["Normal"], s.n("Bump", {"Height": a, "Strength": .4, "Distance": .05 * size}).outputs[0])
    elif mat == "xgold":
        a = noise(3.0, 4); rim = edge_of(s, .035); b = s.n("BsdfPrincipled", {"Base Color": s.mix(rim, col, (*hx("#fff0b8"), 1)), "Roughness": s.ramp(a, .3, .7, .22, .38), "Metallic": .72})
        b.inputs["Emission Color"].default_value = (*hx("#ffb02e"), 1); b.inputs["Emission Strength"].default_value = .10
    else:  # the robe
        a = noise(1.2, 5); w = noise(1.0, 2, (60.0, 60.0, 60.0)); c = s.n("HueSaturation", {"Color": col, "Saturation": 1.25, "Value": s.math("MULTIPLY", HERO.get("cloth", 1.9), s.ramp(a, .25, .75, .8, 1.15))}).outputs[0]
        b = s.n("BsdfPrincipled", {"Base Color": c, "Roughness": .78, "Sheen Weight": .7, "Sheen Roughness": .4, "Sheen Tint": (*hx("#8f86ff"), 1)}); s.put(b.inputs["Normal"], s.n("Bump", {"Height": s.math("ADD", a, s.math("MULTIPLY", w, .15)), "Strength": .4, "Distance": .03}).outputs[0])
    s.put(s.out.inputs["Surface"], b.outputs[0]); return s.m
def breath():  # cold light between the ogre's jaws
    o = S["things"][HERO["ogre"] - 1]; M, P = fr(o["bones"]["Head"]); k = o["scale"]; b = HERO["breath"]
    p, f = lump(b.get("at", [0, -.42, -.78]), b.get("size", [.92, .20, .50]), 2.6); s = Nodes("breath"); g = s.n("LayerWeight", {"Blend": .5}).outputs["Facing"]
    s.put(s.out.inputs["Surface"], s.n("Emission", {"Color": s.mix(g, (*hx("#c8fffb"), 1), (*hx("#22c8ff"), 1)), "Strength": b.get("power", 2.4)}).outputs[0])
    ob = shell("breath", (p * k @ M.T + P) @ C.T, f, s.m); ob.pass_index = 1; ob.visible_shadow = False
def page(at, rot, size=(.8, 1.05), bend=.35, seed=0):  # a loose page of the book: curved, inked, its edge still glowing
    n, m = 22, 28; a, b = np.meshgrid(np.linspace(-1, 1, n), np.linspace(-1, 1, m)); th = a * bend * 1.2 + b * bend * .5
    P = np.stack([np.sin(a * bend * 1.6) / max(bend * 1.6, 1e-3) * size[0] / 2, b * size[1] / 2, (1 - np.cos(a * bend * 1.6)) / max(bend * 1.6, 1e-3) * size[0] / 2 + .10 * np.sin(b * 2.4 + seed)], -1).reshape(-1, 3)
    q = [math.radians(v) for v in rot]; c, s_ = np.cos(q), np.sin(q); M = np.array([[c[1], 0, s_[1]], [0, 1, 0], [-s_[1], 0, c[1]]]) @ np.array([[1, 0, 0], [0, c[0], -s_[0]], [0, s_[0], c[0]]]) @ np.array([[c[2], -s_[2], 0], [s_[2], c[2], 0], [0, 0, 1]])
    P = (P @ M.T + np.array(at, float)) @ BM.T + BP; F = grid(n, m, False)[: (n - 1) * (m - 1)]
    i, j = np.meshgrid(np.arange(n - 1), np.arange(m - 1)); k = j * n + i; F = np.stack([k, k + 1, k + n + 1, k + n], -1).reshape(-1, 4)
    if "page" in bpy.data.materials: mt = bpy.data.materials["page"]
    else:
        s = Nodes("page"); uv = s.n("Attribute", attribute_name="pat").outputs["Vector"]; x = s.n("SeparateXYZ", {0: uv}); ax, ay = s.math("ABSOLUTE", x.outputs[0]), s.math("ABSOLUTE", x.outputs[1]); sd = x.outputs[2]
        nz = s.n("TexNoise", {"Vector": s.n("Attribute", attribute_name="loc").outputs["Vector"], "Scale": 2.6, "Detail": 5}).outputs[0]; e = s.math("SUBTRACT", s.math("MAXIMUM", ax, ay), s.math("MULTIPLY", s.math("SUBTRACT", nz, .5), .75))
        # drawn lines: strokes across the page, no letters
        row = s.math("FRACT", s.math("MULTIPLY", x.outputs[1], 4.5)); ink = s.math("MULTIPLY", s.math("MULTIPLY", s.ramp(s.math("ABSOLUTE", s.math("SUBTRACT", row, .5)), .17, .10), s.ramp(ax, .72, .66)), s.ramp(s.n("TexNoise", {"Vector": s.n("Mapping", {"Vector": s.n("Attribute", attribute_name="loc").outputs["Vector"], "Scale": (5.5, .9, 1)}).outputs[0], "Scale": 1.6, "Detail": 1}).outputs[0], .40, .46))
        c = s.mix(s.math("MULTIPLY", ink, .85), (*hx("#fff0cf"), 1), (*hx("#3a2036"), 1)); c = s.mix(s.ramp(e, .80, .93), c, (*hx("#2a0e08"), 1)); glow = s.math("MULTIPLY", s.ramp(e, .84, .95), 1.0)
        d = s.n("BsdfDiffuse", {"Color": c}).outputs[0]; tr = s.n("BsdfTranslucent", {"Color": c}).outputs[0]; b_ = s.n("MixShader", {0: .45, 1: d, 2: tr}).outputs[0]
        b_ = s.n("AddShader", {0: b_, 1: s.n("Emission", {"Color": s.mix(glow, (*hx("#ffd9a0"), 1), (*hx("#ff6a14"), 1)), "Strength": s.math("ADD", .16, s.math("MULTIPLY", glow, 5.0))}).outputs[0]}).outputs[0]
        s.put(s.out.inputs["Surface"], s.n("MixShader", {0: s.ramp(e, .985, .995), 1: b_, 2: s.n("BsdfTransparent").outputs[0]}).outputs[0]); mt = s.m
    ab = np.stack([a, b, np.full_like(a, seed)], -1).reshape(-1, 3); me = mesh_of(f"page{seed}", P @ C.T, F.reshape(-1), np.arange(len(F)) * 4, mt, LOC=ab * [1, 1.3, 1] + [seed * 3.7, seed * 1.9, 0]); at_ = me.data.attributes.new("pat", "FLOAT_VECTOR", "POINT"); at_.data.foreach_set("vector", ab.astype(np.float32).ravel()); me.pass_index = 5
def shard(at, size, seed, stretch=1.7):  # a splinter of ice
    g = np.random.default_rng(seed); n = 6; a = np.sort(g.uniform(0, 2 * math.pi, n)) ; a = np.linspace(0, 2 * math.pi, n, endpoint=False) + g.uniform(-.35, .35, n); r = g.uniform(.6, 1.0, n); y = g.uniform(-.25, .25, n); ring = np.stack([np.cos(a) * r, y, np.sin(a) * r], -1); V = np.concatenate([ring, [[g.uniform(-.2, .2), stretch, g.uniform(-.2, .2)], [g.uniform(-.2, .2), -stretch * g.uniform(.5, .9), g.uniform(-.2, .2)]]]) * size / 2
    q = g.normal(size=(3, 3)); q, _ = np.linalg.qr(q); V = V @ q.T; T = []
    for i in range(n): T += [[i, (i + 1) % n, n], [(i + 1) % n, i, n + 1]]
    P = V[np.array(T)].reshape(-1, 3); N_ = np.cross(P[1::3] - P[::3], P[2::3] - P[::3]); N_ /= np.linalg.norm(N_, axis=1, keepdims=True); mid = P.reshape(-1, 3, 3).mean(1); flip = np.sign((N_ * mid).sum(1)); N_ = N_ * flip[:, None]
    W_ = (P + np.array(at, float)) @ BM.T + BP; nn = np.repeat(N_, 3, 0) @ BM.T; k = len(P)
    ob = mesh_of(f"shard{seed}", W_ @ C.T, np.arange(k), np.arange(0, k, 3), paint("body", "xshard", False), N=nn @ C.T, COL=np.tile([*hx("#60b8e0"), 1.0], (k, 1)), LOC=P * 1.6 + seed); ob.pass_index = 6
def build():
    head(); hair()
    if HERO.get("fist"): fist()
    if HERO.get("breath"): breath()
    for i, p in enumerate(HERO.get("pages", [])): page(*p[:2], **(p[2] if len(p) > 2 else {}), seed=i + 1)
    for i, p in enumerate(HERO.get("shards", [])): shard(p[0], p[1], p[2] if len(p) > 2 else i + 1, *(p[3:4]))
