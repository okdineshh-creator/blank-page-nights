# Renders a posed scene of the game (poster.luau) with Blender's Cycles.
#   python cyc.py name out.npz width height samples [key=value ...]
import bpy, json, math, sys, os, time, numpy as np
HOME = os.path.expanduser("~")
name, out, W, H, SPP = sys.argv[1], sys.argv[2], int(sys.argv[3]), int(sys.argv[4]), int(sys.argv[5])
opt = dict(a.split("=", 1) for a in sys.argv[6:])
T0 = time.time()
spec = json.load(open(f"{HOME}/gp/specs/{name}.json"))
S = json.load(open(f"{HOME}/gp/out/{name}.scene.json"))
R = spec.get("render", {})
frame = S["frames"][0] if isinstance(S["frames"], list) else S["frames"]["1"]
world = json.load(open(f"{HOME}/bpn/out/world/{spec['area']}.json")) if spec.get("area") and not R.get("noworld") else None

C = np.array([[1, 0, 0], [0, 0, -1], [0, 1, 0]], float)  # Roblox to Blender
def lin(c): c = np.asarray(c, float); return np.where(c <= 0.04045, c / 12.92, ((c + 0.055) / 1.055) ** 2.4)
def hx(s): s = s.lstrip("#"); return lin([int(s[i:i + 2], 16) / 255 for i in (0, 2, 4)])
def conv(p): return C @ np.asarray(p, float)

for b in (bpy.data.objects, bpy.data.meshes, bpy.data.materials, bpy.data.lights, bpy.data.cameras):
    for x in list(b): b.remove(x)
sc = bpy.context.scene

# ───────── shapes ─────────
FACES = [(a, s) for a in range(3) for s in (-1, 1)]
bs, bf = [], []
for a, s in FACES:
    t1, t2 = [i for i in range(3) if i != a]
    for u, v in ((-1, -1), (1, -1), (1, 1), (-1, 1)):
        q = [0, 0, 0]; q[a] = s; q[t1] = u; q[t2] = v
        bs.append(q); bf.append([1 if i == a else 0 for i in range(3)])
bs, bf = np.array(bs, float), np.array(bf, float)
bn = bs * bf
def find(a, s, want):
    f = FACES.index((a, s))
    for k in range(4):
        i = f * 4 + k
        if all(bs[i][x] == y for x, y in want.items()): return i
bp = [[f * 4 + k for k in range(4)] for f in range(6)]
for c in range(3):
    a, b = [i for i in range(3) if i != c]
    for sa in (-1, 1):
        for sb in (-1, 1):
            bp.append([find(a, sa, {b: sb, c: -1}), find(a, sa, {b: sb, c: 1}), find(b, sb, {a: sa, c: 1}), find(b, sb, {a: sa, c: -1})])
for x in (-1, 1):
    for y in (-1, 1):
        for z in (-1, 1): bp.append([find(0, x, {1: y, 2: z}), find(1, y, {0: x, 2: z}), find(2, z, {0: x, 1: y})])
def outward(v, polys):
    r = []
    for p in polys:
        q = v[p]; n = np.cross(q[1] - q[0], q[2] - q[0]); r.append(p if n @ q.mean(0) >= 0 else p[::-1])
    return r
bp = outward(bs * (1 - 0.2 * (1 - bf)), bp)

def sphere(n, m):
    v = []
    for j in range(m + 1):
        t = math.pi * j / m
        for i in range(n): a = 2 * math.pi * i / n; v.append([math.sin(t) * math.cos(a), math.cos(t), math.sin(t) * math.sin(a)])
    p = [[j * n + i, j * n + (i + 1) % n, (j + 1) * n + (i + 1) % n, (j + 1) * n + i] for j in range(m) for i in range(n)]
    v = np.array(v); return v * 0.5, v.copy(), outward(v, p)
def cylinder(n):
    v, nn, p = [], [], []
    for y in (-1, 1):
        for i in range(n): a = 2 * math.pi * i / n; v.append([math.cos(a), y, math.sin(a)]); nn.append([math.cos(a), 0, math.sin(a)])
    for y in (-1, 1):
        for i in range(n): a = 2 * math.pi * i / n; v.append([math.cos(a), y, math.sin(a)]); nn.append([0, y, 0])
    p = [[i, (i + 1) % n, n + (i + 1) % n, n + i] for i in range(n)] + [list(range(2 * n, 3 * n)), list(range(3 * n, 4 * n))]
    v = np.array(v, float); return v * 0.5, np.array(nn, float), outward(v, p)
def cone(n):
    v, nn, p = [], [], []
    for i in range(n): a = 2 * math.pi * i / n; v.append([math.cos(a), 0, math.sin(a)]); nn.append([math.cos(a), 0.6, math.sin(a)])
    for i in range(n): a = 2 * math.pi * (i + .5) / n; v.append([0, 1, 0]); nn.append([math.cos(a), 0.6, math.sin(a)])
    p = [[i, (i + 1) % n, n + i] for i in range(n)]
    return np.array(v, float), np.array(nn, float), p
def flat(tris):
    v, nn, p = [], [], []
    mid = np.array([q for t in tris for q in t], float).mean(0)
    for t in tris:
        q = np.array(t, float); n = np.cross(q[1] - q[0], q[2] - q[0]); n /= np.linalg.norm(n)
        if n @ (q.mean(0) - mid) < 0: q = q[::-1]; n = -n
        k = len(v); v += list(q); nn += [n] * len(q); p.append(list(range(k, k + len(q))))
    return np.array(v), np.array(nn), p
a, b, c, d, e, f = [-.5, -.5, -.5], [.5, -.5, -.5], [.5, -.5, .5], [-.5, -.5, .5], [-.5, .5, .5], [.5, .5, .5]
WEDGE = flat([[a, b, c, d], [d, c, f, e], [a, e, f, b], [a, d, e], [b, f, c]])
t = [.5, .5, -.5]
CORNER = flat([[a, b, c, d], [a, t, b], [b, t, c], [a, d, t], [d, c, t]])
PROTO = {"ball": sphere(int(R.get("round", 36)), 22), "cyl": cylinder(36), "wedge": WEDGE, "corner": CORNER, "cone": cone(32), "ballw": sphere(20, 12), "cylw": cylinder(28)}

groups = {}
def add(key, kind, size, rot, pos, col, alpha, soft):
    groups.setdefault(key, {}).setdefault(kind, []).append((size, rot, pos, col, alpha, soft))

LIVE = {"slate": "stone", "stone": "stone"}
lights, clouds, ribs, rings, sheets, neonlights = [], [], [], [], [], []
hide = set(R.get("hide", []))
boost = R.get("neon", 5.0)
skip = lambda x: False
if R.get("extra"): exec(compile(open(os.path.expanduser(R["extra"])).read(), R["extra"], "exec"), globals())  # shapes of our own: see new/hero.py
for x in frame["fx"]:
    k = x["k"]
    if skip(x): continue
    if k == "light": lights.append(x)
    elif k == "par": clouds.append(x)
    elif k == "rib": ribs.append(x)
    elif k == "ring": rings.append(x)
    elif k == "sheet": sheets.append(x)
    else:
        p = x["p"]; m = remat(x, x.get("m") or "neon") if "remat" in globals() else x.get("m") or "neon"
        live = ("body" if x.get("o") else "fx")
        if min(x["s"]) <= 0: continue
        if k == "ball" and x["a"] < .7 and m == "smooth": m = "puff"
        add((live, m, x["a"] < 0.985), k, x["s"], p[3:12], p[0:3], hx(x["c"]), x["a"], 0.045 * R.get("size", 1))
KIND = ["box", "ballw", "cylw", "wedge", "corner"]
if world:
    cam = np.array(frame["cam"]["p"]); gone = R.get("clear", [])  # [x, z, radius, height]: what stood in front of the camera
    _c = frame["cam"]; _e, _l = np.array(_c["p"], float), np.array(_c["l"], float); _f = (_l - _e) / np.linalg.norm(_l - _e); _r = np.cross(_f, [0, 1, 0]); _r /= np.linalg.norm(_r); _u = np.cross(_r, _f); _t = math.tan(math.radians(_c["f"]) / 2)
    bare = [(np.array(S["base"][3:12], float).reshape(3, 3) @ np.array([b[0], 0, b[1]], float) + np.array(S["base"][:3], float), b[2], b[3]) for b in R.get("bare", [])]  # [x, z, radius, height] in the picture's own measures: nothing small stands there
    open_ = R.get("open", [])  # [x0, y0, x1, y1, from this distance]: a part of the picture (0 to 1, from the top left) without far things
    for s in world["shapes"]:
        q = s[8:11]
        if any((q[0] - b[0][0]) ** 2 + (q[2] - b[0][2]) ** 2 < b[1] ** 2 and -1.5 < q[1] < b[2] and max(s[5:8]) < 14 for b in bare): continue
        if open_ and s[1] not in ("neon",):
            d_ = np.array(q) - _e; z_ = d_ @ _f
            if z_ > 1:
                sx, sy = .5 + (d_ @ _r) / z_ / _t / (W / H) / 2, .5 - (d_ @ _u) / z_ / _t / 2
                if any(z_ > o[4] and o[0] < sx < o[2] and o[1] < sy < o[3] for o in open_): continue
        if any((q[0] - g[0]) ** 2 + (q[2] - g[1]) ** 2 < g[2] ** 2 and q[1] + s[6] / 2 > g[3] for g in gone): continue
        add(("world", s[1], s[2] < 0.985), KIND[s[0]], s[5:8], s[11:20], q, hx(s[3]), s[2], 0.09)

def make(objname, kinds, mat):
    P, N, COL, LOC, UV, loops, starts, nv, nl = [], [], [], [], [], [], [], 0, 0
    for kind, rows in kinds.items():
        n = len(rows)
        size = np.array([r[0] for r in rows], float); rot = np.array([r[1] for r in rows], float).reshape(n, 3, 3); pos = np.array([r[2] for r in rows], float)
        col = np.array([np.append(r[3], r[4]) for r in rows], float); soft = np.array([r[5] for r in rows], float)
        if kind == "box":
            bev = np.minimum(size.min(1) * 0.16, soft)
            v = bs[None] * (size[:, None] / 2 - bev[:, None, None] * (1 - bf[None])); nn = np.repeat(bn[None], n, 0); polys = bp
        else:
            pv, pn, polys = PROTO[kind]
            v = pv[None] * size[:, None]; nn = pn[None] / size[:, None]; nn = nn / np.linalg.norm(nn, axis=2, keepdims=True)
        m = v.shape[1]
        seed = np.mod(pos @ np.array([.137, .371, .213]), 1)[:, None, None]
        LOC.append((v + seed * np.array([41.0, 17.0, 29.0])).reshape(-1, 3))
        # flat pattern coordinates: from above for floors, along the side for walls
        up = np.abs(nn[..., 1]) > 0.96
        tx, tz = nn[..., 2], -nn[..., 0]; L = np.maximum(np.hypot(tx, tz), 1e-6); tx, tz = tx / L, tz / L
        side_u = v[..., 0] * tx + v[..., 2] * tz
        bx, by, bz = nn[..., 1] * tz, nn[..., 2] * tx - nn[..., 0] * tz, -nn[..., 1] * tx
        side_v = v[..., 0] * bx + v[..., 1] * by + v[..., 2] * bz
        uv = np.stack([np.where(up, v[..., 0], side_u), np.where(up, v[..., 2], side_v)], -1) + seed * np.array([41.0, 0.0])
        UV.append(uv.reshape(-1, 2))
        wv = np.einsum("nij,nkj->nki", rot, v) + pos[:, None]; wn = np.einsum("nij,nkj->nki", rot, nn)
        P.append((wv @ C.T).reshape(-1, 3)); N.append((wn @ C.T).reshape(-1, 3)); COL.append(np.repeat(col[:, None], m, 1).reshape(-1, 4))
        fl = np.concatenate([np.array(p) for p in polys]); lens = np.array([len(p) for p in polys])
        off = (np.arange(n) * m)[:, None]
        loops.append((fl[None] + off + nv).reshape(-1)); st = np.concatenate([[0], np.cumsum(lens)[:-1]])
        starts.append((st[None] + (np.arange(n) * len(fl))[:, None] + nl).reshape(-1))
        nv += n * m; nl += n * len(fl)
    return mesh_of(objname, np.concatenate(P), np.concatenate(loops), np.concatenate(starts), mat, np.concatenate(N), np.concatenate(COL), np.concatenate(LOC), np.concatenate(UV))
def mesh_of(objname, P, loops, starts, mat, N=None, COL=None, LOC=None, UV=None, G=None):
    me = bpy.data.meshes.new(objname)
    me.vertices.add(len(P)); me.vertices.foreach_set("co", P.astype(np.float32).ravel())
    me.loops.add(len(loops)); me.loops.foreach_set("vertex_index", loops.astype(np.int32))
    me.polygons.add(len(starts)); me.polygons.foreach_set("loop_start", starts.astype(np.int32))
    me.polygons.foreach_set("use_smooth", np.ones(len(starts), bool))
    me.update(calc_edges=True)
    def attr(nm, ty, field, data):
        a = me.attributes.new(nm, ty, "POINT"); a.data.foreach_set(field, data.astype(np.float32).ravel())
    if COL is not None: attr("Col", "FLOAT_COLOR", "color", COL)
    if LOC is not None: attr("loc", "FLOAT_VECTOR", "vector", LOC)
    if UV is not None: attr("pat", "FLOAT2", "vector", UV)
    if G is not None: attr("how", "FLOAT_VECTOR", "vector", G)
    if N is not None: attr("custom_normal", "FLOAT_VECTOR", "vector", N)
    ob = bpy.data.objects.new(objname, me); me.materials.append(mat); sc.collection.objects.link(ob)
    return ob

# ───────── materials ─────────
env = dict(world["env"] if world else {}); env.update(R.get("env", {}))
if R.get("sunAt"):
    env["sunDir"] = env["lightDir"] = list(np.array(S["base"][3:12], float).reshape(3, 3) @ (np.array(R["sunAt"], float) / np.linalg.norm(R["sunAt"])))
HAZE = (hx(R.get("fog", env["fog"][0])) * R.get("foglight", 1.0), env["fog"][1] * R.get("haze", 1.0), R.get("hazefrom", 0.0), R.get("hazemost", .97)) if env.get("fog") else None
class Nodes:
    def __init__(s, name):
        s.m = bpy.data.materials.new(name); s.m.use_nodes = True; s.t = s.m.node_tree; s.t.nodes.clear()
        s.out = s.t.nodes.new("ShaderNodeOutputMaterial")
    def n(s, kind, inputs=None, **props):
        x = s.t.nodes.new("ShaderNode" + kind)
        for k, v in props.items(): setattr(x, k, v)
        for k, v in (inputs or {}).items(): s.put(x.inputs[k], v)
        return x
    def put(s, sock, v):
        if hasattr(v, "is_output"): s.t.links.new(v, sock)
        else:
            try: sock.default_value = v
            except Exception: sock.default_value = (*v, 1.0)
    def math(s, op, a, b=0.0, c=None):
        x = s.t.nodes.new("ShaderNodeMath"); x.operation = op; s.put(x.inputs[0], a); s.put(x.inputs[1], b)
        if c is not None: s.put(x.inputs[2], c)
        return x.outputs[0]
    def mix(s, f, a, b):
        x = s.t.nodes.new("ShaderNodeMix"); x.data_type = "RGBA"; i = [q for q in x.inputs if q.enabled]; s.put(i[0], f); s.put(i[1], a); s.put(i[2], b)
        return [q for q in x.outputs if q.enabled][0]
    def ramp(s, f, lo, hi, a=0.0, b=1.0):
        x = s.n("MapRange", {"Value": f, "From Min": lo, "From Max": hi, "To Min": a, "To Max": b}); x.interpolation_type = "SMOOTHSTEP"; return x.outputs[0]
SURF = {  # roughness, metal, bump strength, pattern
    "smooth": (.5, 0, .12, "fine"), "slate": (.85, 0, .9, "slate"), "limestone": (.85, 0, .7, "stone"), "stone": (.85, 0, .7, "stone"), "rock": (.92, 0, 1, "rock"), "basalt": (.7, 0, .9, "rock"),
    "granite": (.55, 0, .3, "grain"), "marble": (.3, 0, .05, "marble"), "cobble": (.85, 0, 1, "cobble"), "pebble": (.85, 0, 1, "pebble"), "brick": (.9, 0, .8, "brick"), "blocks": (.9, 0, .8, "blocks"), "darkblocks": (.9, 0, .8, "blocks"), "pavement": (.85, 0, .7, "pave"),
    "planks": (.7, 0, .7, "planks"), "wood": (.65, 0, .5, "wood"), "shingle": (.75, 0, .9, "shingle"), "clay": (.8, 0, .8, "shingle"), "plaster": (.9, 0, .2, "stone"), "concrete": (.9, 0, .2, "stone"),
    "metal": (.32, .85, .25, "brush"), "steel": (.34, .85, .25, "brush"), "foil": (.18, .95, .12, "brush"), "rust": (.65, .5, .6, "rust"), "fabric": (.95, 0, .35, "weave"), "cloth": (.95, 0, .35, "weave"), "leather": (.6, 0, .4, "grain"),
    "grass": (1, 0, .6, "grain"), "leaf": (.9, 0, .8, "pebble"), "ground": (1, 0, .8, "rock"), "mud": (.7, 0, .7, "rock"), "sand": (1, 0, .3, "grain"), "snow": (.8, 0, .4, "stone"), "glacier": (.15, 0, .5, "rock"),
    "ice": (.08, 0, .3, "rock"), "glass": (.05, 0, .02, "fine"), "gloss": (.08, .3, 0, "fine"), "lava": (.8, 0, 1, "lava"),
}
def hazed(s, end, where, mat):
    e = HAZE
    if not e or where == "fx": return end
    d = s.n("CameraData").outputs["View Distance"]; lp = s.n("LightPath").outputs["Is Camera Ray"]
    f = s.math("MULTIPLY", s.math("SUBTRACT", 1.0, s.math("EXPONENT", s.math("MULTIPLY", s.math("MAXIMUM", s.math("SUBTRACT", d, e[2]), 0.0), -e[1]))), lp)
    if where == "world" and mat in ("neon", "flat"): f = s.math("MULTIPLY", f, R.get("neonhaze", .3))
    return s.n("MixShader", {0: s.math("MINIMUM", f, e[3]), 1: end, 2: s.n("Emission", {"Color": (*e[0], 1), "Strength": 1.0}).outputs[0]}).outputs[0]
def surface(where, mat, clear):
    key = f"{where}.{mat}.{int(clear)}"
    if key in bpy.data.materials: return bpy.data.materials[key]
    s = Nodes(key); at = s.n("Attribute", attribute_name="Col"); col, alpha = at.outputs["Color"], at.outputs["Alpha"]
    if mat in ("neon", "flat"):
        k = R.get("worldneon", 1.6) if where == "world" else (boost if mat == "neon" else 1.2)
        em = s.n("Emission", {"Color": col, "Strength": k})
        end = em.outputs[0]
        if where == "body" and mat == "neon":  # a lamp keeps its colour where it is looked at and lights what is around it
            lp = s.n("LightPath"); em.inputs["Strength"].default_value = 1
            s.put(em.inputs["Strength"], s.math("ADD", s.math("MULTIPLY", lp.outputs["Is Camera Ray"], R.get("look", 2.2) - boost), boost))
        if clear: end = s.n("MixShader", {0: alpha, 1: s.n("BsdfTransparent").outputs[0], 2: end}).outputs[0]
        s.put(s.out.inputs["Surface"], hazed(s, end, where, mat)); return s.m
    if mat == "puff":  # smoke made of balls: no dice are thrown for its transparency, so it has no grain
        nz = s.n("SeparateXYZ", {0: s.n("NewGeometry").outputs["Normal"]}).outputs[2]; edge = s.math("SUBTRACT", 1.0, s.n("LayerWeight", {"Blend": .5}).outputs["Facing"]); a = s.math("MULTIPLY", alpha, s.math("POWER", s.ramp(edge, .12, 1.0), 1.4))
        keep = s.math("SUBTRACT", 1.0, a); lit = s.math("MULTIPLY", a, s.math("ADD", .55, s.math("MULTIPLY", nz, .35)))
        s.put(s.out.inputs["Surface"], s.n("AddShader", {0: s.n("Emission", {"Color": col, "Strength": lit}).outputs[0], 1: s.n("BsdfTransparent", {"Color": s.n("CombineColor", {0: keep, 1: keep, 2: keep}).outputs[0]}).outputs[0]}).outputs[0]); return s.m
    if mat == "field":
        fr = s.n("LayerWeight", {"Blend": .35}); f = s.math("MULTIPLY", s.math("ADD", s.math("MULTIPLY", s.math("POWER", fr.outputs["Facing"], 1.8), .95), .06), alpha)
        s.put(s.out.inputs["Surface"], s.n("MixShader", {0: f, 1: s.n("BsdfTransparent").outputs[0], 2: s.n("Emission", {"Color": col, "Strength": 2.2}).outputs[0]}).outputs[0]); return s.m
    rough, metal, bumpy, pat = SURF.get(mat, SURF["smooth"])
    loc, uv = s.n("Attribute", attribute_name="loc").outputs["Vector"], s.n("Attribute", attribute_name="pat").outputs["Vector"]
    def noise(scale, detail=4, vec=None, rough_=.55, stretch=None):
        v = vec if vec is not None else loc
        if stretch: v = s.n("Mapping", {"Vector": v, "Scale": stretch}).outputs[0]
        return s.n("TexNoise", {"Vector": v, "Scale": scale, "Detail": detail, "Roughness": rough_}).outputs[0]
    tone, height = None, None
    big = noise(.22, 3)
    if pat == "fine": tone = s.ramp(noise(1.6, 4), .25, .75, .93, 1.05); height = noise(9, 3)
    elif pat in ("stone", "slate"):
        a = noise(.9 if pat == "stone" else 1.1, 7, stretch=None if pat == "stone" else (.6, 1.6, .6)); pits = s.ramp(noise(3.2, 2), .60, .72)
        tone = s.math("SUBTRACT", s.math("ADD", s.ramp(a, .25, .75, .74, 1.16), s.ramp(big, .3, .7, -.1, .1)), s.math("MULTIPLY", pits, .16)); height = s.math("SUBTRACT", a, s.math("MULTIPLY", pits, .25))
    elif pat == "rock":
        a = noise(.42, 9, rough_=.62); tone = s.ramp(a, .25, .75, .62, 1.2); height = s.math("MULTIPLY", a, 2.2)
    elif pat == "grain": a = noise(7, 3); tone = s.ramp(a, .2, .8, .78, 1.16); height = a
    elif pat == "marble": a = noise(.5, 6); tone = s.ramp(a, .3, .7, .85, 1.05); height = a
    elif pat in ("cobble", "pebble", "lava"):
        sc_ = .62 if pat == "cobble" else 1.5 if pat == "pebble" else .3
        v1 = s.n("TexVoronoi", {"Vector": uv, "Scale": sc_}, feature="DISTANCE_TO_EDGE"); v2 = s.n("TexVoronoi", {"Vector": uv, "Scale": sc_}); g = s.ramp(v1.outputs[0], .01, .13)
        r = s.n("SeparateColor", {0: v2.outputs["Color"]}).outputs[0]
        tone = s.math("MULTIPLY", s.math("ADD", s.math("MULTIPLY", g, .55), .42), s.math("ADD", s.math("MULTIPLY", r, .32), .8)); tone = s.math("MULTIPLY", tone, s.ramp(noise(2, 5), .25, .75, .86, 1.12)); height = s.math("ADD", s.math("MULTIPLY", g, 1.2), s.math("MULTIPLY", noise(3, 4), .3))
    elif pat in ("brick", "blocks", "pave", "shingle"):
        w_, h_ = {"brick": (2, 1), "blocks": (4.2, 2.1), "pave": (3.1, 3.1), "shingle": (1.5, 1.25)}[pat]
        br = s.n("TexBrick", {"Vector": uv, "Color1": (.75, .75, .75, 1), "Color2": (1.12, 1.12, 1.12, 1), "Mortar": (.5, .5, .5, 1), "Scale": 1.0, "Mortar Size": .05 if pat != "pave" else .07, "Mortar Smooth": .4, "Brick Width": w_, "Row Height": h_}, offset=.5)
        tone = s.math("MULTIPLY", s.n("SeparateColor", {0: br.outputs[0]}).outputs[0], s.ramp(noise(1.6, 5), .25, .75, .84, 1.14)); height = s.math("ADD", s.math("SUBTRACT", 1.0, br.outputs["Fac"] if "Fac" in br.outputs else br.outputs[1]), s.math("MULTIPLY", noise(3, 4), .35))
    elif pat in ("planks", "wood"):
        gr = noise(1.4, 6, uv, .6, (4.0, .35, 1)); tone = s.ramp(gr, .25, .75, .68, 1.18); height = gr
        if pat == "planks":
            br = s.n("TexBrick", {"Vector": uv, "Color1": (.8, .8, .8, 1), "Color2": (1.1, 1.1, 1.1, 1), "Mortar": (.35, .35, .35, 1), "Scale": 1, "Mortar Size": .04, "Brick Width": 1.15, "Row Height": 60}, offset=0)
            tone = s.math("MULTIPLY", tone, s.n("SeparateColor", {0: br.outputs[0]}).outputs[0]); height = s.math("ADD", height, s.math("SUBTRACT", 1.0, br.outputs[1]))
    elif pat in ("brush", "rust"):
        a = noise(2.2, 5); tone = s.ramp(a, .25, .75, .82, 1.12); height = noise(4, 3, stretch=(.4, 6, .4)) if pat == "brush" else a
    elif pat == "weave":
        wv = s.n("TexWave", {"Vector": loc, "Scale": 5.0, "Distortion": 1.5, "Detail": 1}); a = noise(1.1, 5); tone = s.ramp(a, .25, .75, .84, 1.1); height = s.math("ADD", s.math("MULTIPLY", wv.outputs[1], .25), a)
    if where == "world" and pat != "fine": tone = s.math("MULTIPLY", tone, s.ramp(noise(.05, 3, s.n("NewGeometry").outputs["Position"]), .3, .7, .82, 1.12))
    hsv = s.n("HueSaturation", {"Color": col, "Value": tone}); base = hsv.outputs[0]
    bsdf = s.n("BsdfPrincipled", {"Base Color": base, "Roughness": rough, "Metallic": metal})
    if bumpy: s.put(bsdf.inputs["Normal"], s.n("Bump", {"Height": height, "Strength": min(1, bumpy), "Distance": .12 if where == "world" else .05 * R.get("size", 1)}).outputs[0])
    if mat in ("fabric", "cloth"):
        bsdf.inputs["Sheen Weight"].default_value = .4; bsdf.inputs["Sheen Roughness"].default_value = .4
    if mat in ("ice", "glacier"):
        bsdf.inputs["Coat Weight"].default_value = .6; bsdf.inputs["Subsurface Weight"].default_value = .0; bsdf.inputs["Emission Strength"].default_value = .12; s.put(bsdf.inputs["Emission Color"], col)
    end = bsdf.outputs[0]
    if mat == "glass":
        gl = s.n("BsdfGlossy", {"Color": (1, 1, 1, 1), "Roughness": .03}); fr = s.n("Fresnel", {"IOR": 1.45}); body = s.n("MixShader", {0: s.math("MULTIPLY", alpha, .8), 1: s.n("BsdfTransparent").outputs[0], 2: end}).outputs[0]
        end = s.n("MixShader", {0: fr.outputs[0], 1: body, 2: gl.outputs[0]}).outputs[0]
    elif clear: end = s.n("MixShader", {0: alpha, 1: s.n("BsdfTransparent").outputs[0], 2: end}).outputs[0]
    s.put(s.out.inputs["Surface"], hazed(s, end, where, mat))
    return s.m
for (where, mat, clear), kinds in groups.items():
    ob = make(f"{where} {mat} {clear}", kinds, (paint(where, mat, clear) if "paint" in globals() else None) or surface(where, mat, clear))
    ob.pass_index = {"world": 0, "body": 1, "fx": 2}[where]
    if where == "fx" and mat in ("neon", "flat", "field"): ob.visible_shadow = False

# ───────── the ground ─────────
if world and world.get("land"):
    L = world["land"]; nx, nz = L["nx"], L["nz"]; h = np.array(L["h"], float).reshape(nz, nx)
    X, Z = np.meshgrid(L["x0"] + (np.arange(nx) + .5) * 4, L["z0"] + (np.arange(nz) + .5) * 4)
    gy, gx = np.gradient(h, 4.0); steep = 1 / np.sqrt(1 + gx ** 2 + gy ** 2)
    ids = np.where(steep < .66, np.array(L["side"]).reshape(nz, nx), np.array(L["id"]).reshape(nz, nx))
    pal = np.ones((64, 3)); items = L["pal"].items() if isinstance(L["pal"], dict) else enumerate(L["pal"])
    for i, p in items:
        if p: pal[int(i)] = hx(p[1])
    V = np.stack([X, h, Z], -1).reshape(-1, 3); cols = np.append(pal[ids.reshape(-1)], np.ones((nx * nz, 1)), 1)
    i, j = np.meshgrid(np.arange(nx - 1), np.arange(nz - 1)); a = (j * nx + i).reshape(-1)
    loops = np.stack([a, a + nx, a + nx + 1, a + 1], -1).reshape(-1)
    mesh_of("land", V @ C.T, loops, np.arange(len(a)) * 4, surface("world", "ground", False), None, cols, V, V[:, [0, 2]])
    if L.get("water"):
        s = Nodes("water"); ge = s.n("NewGeometry"); bu = s.n("Bump", {"Height": s.n("TexNoise", {"Vector": ge.outputs["Position"], "Scale": .5, "Detail": 5}).outputs[0], "Strength": .5, "Distance": .5})
        bs_ = s.n("BsdfPrincipled", {"Base Color": (*hx(L["water"]["c"]) * .5, 1), "Roughness": .06, "Normal": bu.outputs[0]}); s.put(s.out.inputs["Surface"], bs_.outputs[0])
        x0, z0, x1, z1, y = L["x0"], L["z0"], L["x0"] + nx * 4, L["z0"] + nz * 4, L["water"]["y"]
        mesh_of("sea", np.array([[x0, y, z0], [x0, y, z1], [x1, y, z1], [x1, y, z0]]) @ C.T, np.arange(4), np.array([0]), s.m)
if R.get("floor"):  # a plain floor for pictures without a place
    s = Nodes("floor"); bs_ = s.n("BsdfPrincipled", {"Base Color": (*hx(R["floor"]), 1), "Roughness": R.get("floorRough", .5)}); s.put(s.out.inputs["Surface"], bs_.outputs[0])
    b = np.array(S["base"][0:3]); mesh_of("floor", (np.array([[-900, 0, -900], [-900, 0, 900], [900, 0, 900], [900, 0, -900.]]) + b) @ C.T, np.arange(4), np.array([0]), s.m)

# ───────── fire, smoke, sparks, ribbons ─────────
TILE, TILES = 256, ["fire", "smoke", "spark", "glow", "core", "ring", "flat"]
def atlas():
    f = "/tmp/bl/atlas.npy"
    if os.path.exists(f): return np.load(f)
    def h2(x, y): v = np.sin(x * 127.1 + y * 311.7) * 43758.5453; return v - np.floor(v)
    def vn(x, y):
        i, j = np.floor(x), np.floor(y); f, e = x - i, y - j; f = f * f * (3 - 2 * f); e = e * e * (3 - 2 * e)
        return (h2(i, j) * (1 - f) + h2(i + 1, j) * f) * (1 - e) + (h2(i, j + 1) * (1 - f) + h2(i + 1, j + 1) * f) * e
    def fb(x, y): return vn(x, y) * .5 + vn(x * 2.1 + 5, y * 2.1) * .27 + vn(x * 4.3, y * 4.3 + 9) * .15 + vn(x * 8.7 + 2, y * 8.7) * .08
    def sm(a, b, x): t = np.clip((x - a) / (b - a), 0, 1); return t * t * (3 - 2 * t)
    g = (np.arange(TILE) + .5) / TILE * 2 - 1; x, y = np.meshgrid(g, g); r = np.hypot(x, y); o = []
    for nm in TILES:
        v = np.ones_like(x)
        if nm == "fire": w = fb(x * 2.2 + 3, y * 1.7 - 2); q = np.hypot(x * (1.15 + .55 * np.maximum(0, y)), y * .95 + .06); a = sm(1.0, .18, q + (w - .45) * .95) * sm(1, .84, r); v = .72 + .5 * w
        elif nm == "smoke": w = fb(x * 2.6 + 7, y * 2.6 + 1); a = sm(.98, .2, r + (w - .45) * .8) * sm(1, .86, r); v = .62 + .7 * fb(x * 3.1 - 4, y * 3.1 + 8)
        elif nm == "spark": st = np.maximum(0, 1 - abs(x) * 9 - abs(y) * 1.15) + np.maximum(0, 1 - abs(y) * 9 - abs(x) * 1.15); a = np.minimum(1, sm(.34, .04, r) + st * .8 + .25 * np.maximum(0, 1 - r) ** 3)
        elif nm == "glow": a = np.maximum(0, 1 - r) ** 1.35
        elif nm == "core": w = fb(x * 3.4, y * 3.4 + 4); a = sm(.96, .5, r + (w - .45) * .6); v = .45 + .95 * fb(x * 4.2 + 9, y * 4.2)
        elif nm == "ring": a = np.maximum(0, 1 - abs(r - .78) / .2) ** 1.6
        else: a = np.ones_like(x)
        o.append(np.stack([np.clip(v * 200 / 255, 0, 1) ** 2.2, np.clip(a, 0, 1)], -1))
    o = np.concatenate(o, 1); np.save(f, o); return o
def scatter():
    B_ = np.array(S["base"], float); M_, P_ = B_[3:12].reshape(3, 3), B_[:3]
    for k, x in enumerate(R.get("sparks", [])):
        g = np.random.default_rng(x.get("seed", 5) + k); n = x["n"]; t = g.random(n) ** x.get("pow", 1.0); a, b = np.array(x["at"], float), np.array(x.get("to", x["at"]), float); rows = []
        for i in range(n):
            p = a + (b - a) * t[i] + g.normal(size=3) * x.get("spread", 1) * (x.get("start", 1) + (1 - x.get("start", 1)) * t[i]); w = x["size"] * (.45 + .9 * g.random()) * (1 + (x.get("grow", 1) - 1) * t[i]); c = x["c"][int(g.integers(len(x["c"])))]
            c = [int(c[j:j + 2], 16) / 255 for j in (1, 3, 5)]; p = M_ @ p + P_; rows += [*p, w, x.get("long", 0), g.uniform(-180, 180) if x.get("turn", True) else 0, *c, x.get("a", .9) * (1 - x.get("fade", 0) * t[i])]
        clouds.append({"k": "par", "t": x["t"], "g": x.get("add", 1), "b": x.get("b", 2.5), "q": rows})
scatter()
cam = frame["cam"]; eye, to = np.array(cam["p"], float), np.array(cam["l"], float)
F = to - eye; F /= np.linalg.norm(F); Rt = np.cross(F, [0, 1, 0]); Rt /= np.linalg.norm(Rt); Up = np.cross(Rt, F)
def soft():
    V, UVs, COLs, G = [], [], [], []
    def quad(p, tile, v0, v1, c0, c1, how):
        i = TILES.index(tile); e = .5 / (TILE * len(TILES)); u0, u1 = i / len(TILES) + e, (i + 1) / len(TILES) - e
        V.extend(p); UVs.extend([(u0, v0), (u1, v0), (u1, v1), (u0, v1)]); COLs.extend([c0, c0, c1, c1]); G.extend([how] * 4)
    for x in clouds:
        step = 13 if x.get("fly") else 10; q = np.array(x["q"], float).reshape(-1, step)
        for r in q:
            w, s = r[3] / 2, r[4]; wide = w / (1 + s * .6) if s >= 0 else w * (1 - s); tall = w * (1 + s) if s >= 0 else w / (1 - s * 1.4)
            p = r[:3]; depth = (p - eye) @ F
            if depth < .7: continue
            rr, uu = Rt, Up
            if x.get("fly"): uu = r[10:13]; rr = np.cross(uu, eye - p); rr = rr / (np.linalg.norm(rr) or 1)
            elif r[5]: a = math.radians(r[5]); rr, uu = Rt * math.cos(a) + Up * math.sin(a), Up * math.cos(a) - Rt * math.sin(a)
            c = np.append(lin(r[6:9]), r[9] * min(1, (depth - .7) / 3)); p = p - F * x.get("z", 0)
            quad([p - rr * wide - uu * tall, p + rr * wide - uu * tall, p + rr * wide + uu * tall, p - rr * wide + uu * tall], x["t"], 0, 1, c, c, (x["g"], x["b"], x.get("l", 0)))
    for x in ribs:
        P = np.array(x["q"], float); n = 14; t = np.linspace(0, 1, n + 1)[:, None]; m = 1 - t
        pts = P[0] * m ** 3 + 3 * P[1] * m * m * t + 3 * P[2] * m * t * t + P[3] * t ** 3; d = np.gradient(pts, axis=0); side = np.cross(d, eye - pts); side /= np.maximum(np.linalg.norm(side, axis=1, keepdims=True), 1e-6)
        side *= (x["w"][0] + (x["w"][1] - x["w"][0]) * t) / 2; cs, fs = np.array(x["c"], float), np.array(x["f"], float)
        cc = np.stack([np.interp(t[:, 0], cs[:, 0], cs[:, k]) for k in (1, 2, 3)], -1); aa = np.interp(t[:, 0], fs[:, 0], fs[:, 1]); cc = np.append(lin(cc), aa[:, None], 1)
        for i in range(n): quad([pts[i] - side[i], pts[i] + side[i], pts[i + 1] + side[i + 1], pts[i + 1] - side[i + 1]], x["t"], i / n, (i + 1) / n, cc[i], cc[i + 1], (x["g"], x["b"], 0))
    if not V: return
    A = atlas(); im = bpy.data.images.new("atlas", A.shape[1], A.shape[0], alpha=True, float_buffer=True); im.colorspace_settings.name = "Non-Color"
    px = np.zeros((*A.shape[:2], 4), np.float32); px[..., :3] = A[..., :1]; px[..., 3] = A[..., 1]; im.pixels.foreach_set(px.ravel()); im.alpha_mode = "CHANNEL_PACKED"
    s = Nodes("soft"); at = s.n("Attribute", attribute_name="Col"); how = s.n("SeparateXYZ", {0: s.n("Attribute", attribute_name="how").outputs["Vector"]})
    tx = s.n("TexImage", {"Vector": s.n("Attribute", attribute_name="pat").outputs["Vector"]}, image=im, extension="EXTEND")
    a = s.math("MULTIPLY", at.outputs["Alpha"], tx.outputs["Alpha"])
    bright = s.math("MULTIPLY", s.math("MULTIPLY", s.n("SeparateColor", {0: tx.outputs["Color"]}).outputs[0], 1.6 * R.get("fire", 1.0)), s.math("MULTIPLY", how.outputs[1], a))
    em = s.n("Emission", {"Color": at.outputs["Color"], "Strength": bright})
    keep = s.math("SUBTRACT", 1.0, s.math("MULTIPLY", a, s.math("SUBTRACT", 1.0, how.outputs[0]))); tr = s.n("BsdfTransparent", {"Color": s.n("CombineColor", {0: keep, 1: keep, 2: keep}).outputs[0]})
    s.put(s.out.inputs["Surface"], s.n("AddShader", {0: em.outputs[0], 1: tr.outputs[0]}).outputs[0])
    V_ = np.array(V); n = len(V_)
    ob = mesh_of("soft", V_ @ C.T, np.arange(n), np.arange(0, n, 4), s.m, None, np.array(COLs), None, np.array(UVs), np.array(G, float)); ob.visible_shadow = False; ob.pass_index = 2
    ob.visible_diffuse = R.get("firelight", True); ob.visible_glossy = True
soft()
if rings:
    P, lo, st, col, nv = [], [], [], [], 0
    for x in rings:
        arc = x.get("arc", 360) or 360; n = max(6, int(72 * arc / 360)); a = np.linspace(-arc / 2, arc / 2, n + 1) * math.pi / 180; p = np.array(x["p"], float); M = p[3:12].reshape(3, 3)
        ring = lambda r: np.stack([np.sin(a) * r, np.zeros(n + 1), -np.cos(a) * r], -1) @ M.T + p[:3]
        P += [ring(x["r"] * max(x["i"], 1e-4)), ring(x["r"])]; i = np.arange(n); lo.append(np.stack([nv + i, nv + i + 1, nv + n + 1 + i + 1, nv + n + 1 + i], -1).reshape(-1)); st.append(np.arange(n) * 4 + sum(map(len, st)) * 4); nv += 2 * (n + 1); col.append(np.repeat(np.append(hx(x["c"]), x["a"])[None], 2 * (n + 1), 0))
    ob = mesh_of("rings", np.concatenate(P) @ C.T, np.concatenate(lo), np.concatenate(st), surface("fx", "flat", True), None, np.concatenate(col)); ob.visible_shadow = False; ob.pass_index = 2

# ───────── light ─────────
def lamp(kind, nm, at, color, power, size=1, look=None, spread=None):
    d = bpy.data.lights.new(nm, kind); d.color = color; d.energy = power
    if kind == "AREA": d.shape = "DISK"; d.size = size; d.spread = spread or math.pi
    elif kind == "SUN": d.angle = size
    else: d.shadow_soft_size = size
    o = bpy.data.objects.new(nm, d); sc.collection.objects.link(o); o.location = at
    if look is not None:
        import mathutils
        o.rotation_euler = (mathutils.Vector(look) - mathutils.Vector(at)).to_track_quat("-Z", "Y").to_euler()
    o.visible_camera = False
    return o
base = np.array(S["base"], float); BM, BP = base[3:12].reshape(3, 3), base[:3]
def here(p): return conv(BM @ np.array(p, float) + BP)  # from the measures of the spec into Blender
if env.get("lightDir") and R.get("sun", 1):
    d = np.array(R.get("sunFrom") and (BM @ np.array(R["sunFrom"], float)) or env["lightDir"], float); d /= np.linalg.norm(d)
    lamp("SUN", "sun", conv(d * 100), hx(env.get("light", "#ffffff")), env.get("sunPower", 3) * R.get("sun", 1), .02, look=(0, 0, 0))
for l in R.get("lamps", []):  # {at, to, c, power, size}
    lamp("AREA", "key", here(l["at"]), hx(l["c"]), l["power"], l.get("size", 6), look=here(l["to"]), spread=math.radians(l.get("spread", 180)))
for l in R.get("points", []): lamp("POINT", "point", here(l["at"]), hx(l["c"]), l["power"], l.get("size", 1))
for x in lights: lamp("POINT", "fx", conv(x["p"]), hx(x["c"]), x["power"] * x["r"] ** 2 * R.get("fxlight", 6), .6)
if world:
    near = sorted(world.get("lights", []), key=lambda l: np.linalg.norm(np.array(l["p"]) - eye))[:14]
    for l in near: lamp("POINT", "street", conv(l["p"]), hx(l["c"]), l["power"] * l["r"] ** 2 * R.get("street", 1.2), .5)
if R.get("extra"): build()
import importlib.util
sp = importlib.util.spec_from_file_location("sky", f"{HOME}/gp/sky.py"); sky = importlib.util.module_from_spec(sp); sp.loader.exec_module(sky)
wd = bpy.data.worlds.new("w"); sc.world = wd; wd.use_nodes = True; nt = wd.node_tree; bg = nt.nodes.get("Background") or nt.nodes.new("ShaderNodeBackground")
if env.get("top"):
    n = 256; el = (np.arange(n) + .5) / n * math.pi - math.pi / 2; az = (np.arange(2 * n) + .5) / (2 * n) * 2 * math.pi - math.pi
    A, E = np.meshgrid(az, el); D = np.stack([np.cos(E) * np.cos(A), np.cos(E) * np.sin(A), np.sin(E)], -1)  # Blender's directions
    rgb = sky.colour(D @ C, env)  # back into Roblox's
    im = bpy.data.images.new("sky", 2 * n, n, float_buffer=True); im.colorspace_settings.name = "Non-Color"; px = np.ones((n, 2 * n, 4), np.float32); px[..., :3] = rgb[:, ::-1]; im.pixels.foreach_set(px.ravel())
    tx = nt.nodes.new("ShaderNodeTexEnvironment"); tx.image = im; co = nt.nodes.new("ShaderNodeTexCoord"); mp = nt.nodes.new("ShaderNodeMapping"); mp.inputs["Rotation"].default_value = (0, 0, math.radians(R.get("skyturn", 0)))
    nt.links.new(co.outputs["Generated"], mp.inputs[0]); nt.links.new(mp.outputs[0], tx.inputs[0]); nt.links.new(tx.outputs[0], bg.inputs[0])
    bg.inputs[1].default_value = R.get("ambient", 0.8)
else: bg.inputs[0].default_value = (*hx(R.get("back", "#222033")), 1); bg.inputs[1].default_value = R.get("ambient", 0.8)

# ───────── camera ─────────
import mathutils
cd = bpy.data.cameras.new("c"); co_ = bpy.data.objects.new("c", cd); sc.collection.objects.link(co_); sc.camera = co_
cd.sensor_fit = "VERTICAL"; cd.angle = math.radians(cam["f"]); cd.clip_start = .1; cd.clip_end = 9000
m = np.eye(4); r_ = math.radians(cam.get("roll", 0)); Rr, Uu = Rt * math.cos(r_) + Up * math.sin(r_), Up * math.cos(r_) - Rt * math.sin(r_)
m[:3, 0], m[:3, 1], m[:3, 2], m[:3, 3] = conv(Rr), conv(Uu), conv(-F), conv(eye); co_.matrix_world = mathutils.Matrix(m.tolist())
if R.get("fstop"):
    cd.dof.use_dof = True; cd.dof.aperture_fstop = R["fstop"]; cd.dof.focus_distance = float((BM @ np.array(R["focus"], float) + BP - eye) @ F); cd.lens_unit = "MILLIMETERS"

# ───────── draw ─────────
sc.render.engine = "CYCLES"; cy = sc.cycles; cy.device = "CPU"; cy.samples = SPP; cy.use_adaptive_sampling = True; cy.adaptive_threshold = float(opt.get("noise", .02)); cy.use_denoising = True; cy.denoiser = "OPENIMAGEDENOISE"
cy.max_bounces = 5; cy.diffuse_bounces = 2; cy.glossy_bounces = 2; cy.transmission_bounces = 3; cy.transparent_max_bounces = 160; cy.min_transparent_bounces = 64; cy.sample_clamp_indirect = 4; cy.sample_clamp_direct = 0; cy.caustics_reflective = cy.caustics_refractive = False; cy.use_light_tree = True
sc.render.resolution_x, sc.render.resolution_y, sc.render.resolution_percentage = W, H, 100; sc.render.film_transparent = True; sc.render.threads_mode = "FIXED"; sc.render.threads = int(opt.get("threads", 4)); sc.render.use_persistent_data = False
vl = sc.view_layers[0]; vl.use_pass_z = True; vl.use_pass_object_index = True
sc.view_settings.view_transform = "Standard"
st = sc.render.image_settings
try: st.media_type = "MULTI_LAYER_IMAGE"
except Exception as e: pass
st.file_format = "OPEN_EXR_MULTILAYER"; st.color_depth = "16"; st.exr_codec = "ZIP"
if R.get("border"):  # only a part of the picture (0 to 1, from the top left), for a closer look
    b_ = R["border"]; sc.render.use_border, sc.render.use_crop_to_border = True, False; sc.render.border_min_x, sc.render.border_max_x, sc.render.border_min_y, sc.render.border_max_y = b_[0], b_[2], 1 - b_[3], 1 - b_[1]
sc.render.filepath = out; T1 = time.time()
print(f"built in {T1 - T0:.1f}s, {len(bpy.data.objects)} objects")
bpy.ops.render.render(write_still=True)
print(f"rendered in {time.time() - T1:.1f}s -> {out}")
