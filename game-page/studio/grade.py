# Finishes a render: sky, haze, glow, colours. python grade.py name in.exr out.png [key=value ...]
import sys, os, json, math, numpy as np, OpenEXR, importlib.util
from scipy import ndimage as nd
from PIL import Image
HOME = os.path.expanduser("~"); name, src, dst = sys.argv[1:4]; opt = dict(a.split("=", 1) for a in sys.argv[4:])
spec = json.load(open(f"{HOME}/gp/specs/{name}.json")); S = json.load(open(f"{HOME}/gp/out/{name}.scene.json")); R = spec.get("render", {}); G = spec.get("grade", {})
frame = S["frames"][0]; cam = frame["cam"]
sp = importlib.util.spec_from_file_location("sky", f"{HOME}/gp/sky.py"); sky = importlib.util.module_from_spec(sp); sp.loader.exec_module(sky)
f = OpenEXR.File(src, separate_channels=True); ch = {}
for part in f.parts:
    for k, c in part.channels.items(): ch[k] = c.pixels
if opt.get("list"): print(list(ch)); sys.exit()
def get(suffix): 
    for k in ch:
        if k.endswith(suffix): return ch[k].astype(np.float32)
rgb = np.stack([get("Combined." + c) for c in "RGB"], -1); A = np.clip(get("Combined.A"), 0, 1); Z = get("Depth.Z") if get("Depth.Z") is not None else get("Depth.V"); IDX = get("IndexOB.X") if get("IndexOB.X") is not None else get("Object Index.X")
H, W = A.shape
world = json.load(open(f"{HOME}/bpn/out/world/{spec['area']}.json")) if spec.get("area") else None
env = dict(world["env"] if world else {}); env.update(R.get("env", {})); env.update(G.get("sky", {}))
if R.get("sunAt"): env["sunDir"] = env["lightDir"] = list(np.array(S["base"][3:12], float).reshape(3, 3) @ (np.array(R["sunAt"], float) / np.linalg.norm(R["sunAt"])))
eye, to = np.array(cam["p"], float), np.array(cam["l"], float); F = to - eye; F /= np.linalg.norm(F); Rt = np.cross(F, [0, 1, 0]); Rt /= np.linalg.norm(Rt); Up = np.cross(Rt, F)
r_ = math.radians(cam.get("roll", 0)); Rr, Uu = Rt * math.cos(r_) + Up * math.sin(r_), Up * math.cos(r_) - Rt * math.sin(r_)
tan = math.tan(math.radians(cam["f"]) / 2); x = (np.arange(W) + .5) / W * 2 - 1; y = 1 - (np.arange(H) + .5) / H * 2; X, Y = np.meshgrid(x * tan * W / H, y * tan)
D = F + X[..., None] * Rr + Y[..., None] * Uu; D /= np.linalg.norm(D, axis=-1, keepdims=True)
# haze in the air
if env.get("fog") and G.get("oldhaze"):
    fc, fd = sky.hx(G.get("fog", env["fog"][0])), env["fog"][1] * G.get("haze", 1.0)
    fz = 1 - np.exp(-(np.where(Z < 5000, Z, 0) * fd) ** G.get("hazepow", 1.0)); fz = fz * (IDX != 2) if IDX is not None else fz; rgb = rgb * (1 - fz[..., None]) + fc * (fz * A)[..., None] * G.get("hazelight", 1.0)
back = sky.colour(D, env) if env.get("top") else np.broadcast_to(sky.hx(R.get("back", "#222033")), rgb.shape)
back = back * G.get("skylight", 1.0)
img = rgb + back * (1 - A[..., None])
def blur(a, s): 
    if s < 6: return np.stack([nd.gaussian_filter(a[..., i], s) for i in range(3)], -1)
    k = int(min(8, s // 3)); small = a[:H // k * k, :W // k * k].reshape(H // k, k, W // k, k, 3).mean((1, 3)); b = np.stack([nd.gaussian_filter(small[..., i], s / k) for i in range(3)], -1)
    return np.stack([np.asarray(Image.fromarray(b[..., i].astype(np.float32)).resize((W, H), Image.BICUBIC)) for i in range(3)], -1)
u = H / 1080
img = np.maximum(img, 0) * G.get("exposure", 1.0)
# glow of what is brighter than white
hot = np.maximum(img - G.get("threshold", 1.0), 0); hot = hot / (1 + hot * .12)
gl = G.get("glow", .5); img = img + gl * (blur(hot, 5 * u) * .5 + blur(hot, 18 * u) * .55 + blur(hot, 60 * u) * .6 + blur(hot, 170 * u) * .5)
def place(p):  # a place in the scene to a share of the picture
    v = (np.array(S["base"][3:12], float).reshape(3, 3) @ np.array(p, float) + np.array(S["base"][:3], float)) - eye; z = v @ F
    return .5 + v @ Rr / z / tan / (W / H) / 2, .5 - v @ Uu / z / tan / 2
for m in G.get("rays", []):  # light that streams away from one point: {at or x y, a, reach, c}
    cx, cy = place(m["at"]) if "at" in m else (m["x"], m["y"]); q = 4; small = np.stack([np.asarray(Image.fromarray(img[..., i].astype(np.float32)).resize((W // q, H // q), Image.BOX)) for i in range(3)], -1)
    hh, ww = small.shape[:2]; d = np.hypot((np.arange(ww) / ww - cx)[None] * W / H, (np.arange(hh) / hh - cy)[:, None]); src_ = np.minimum(np.maximum(small - m.get("from", .55), 0), 2.5) * np.exp(-(d / m.get("core", .33)) ** 2)[..., None]
    acc = np.zeros_like(src_); n = 40; yy, xx = np.mgrid[0:hh, 0:ww].astype(np.float32)
    for k in range(n):
        z_ = 1 - m.get("reach", .6) * k / n; acc += np.stack([nd.map_coordinates(src_[..., i], [cy * hh + (yy - cy * hh) * z_, cx * ww + (xx - cx * ww) * z_], order=1, mode="constant") for i in range(3)], -1) * (1 - k / n)
    acc *= 2.0 / n; ray = np.stack([np.asarray(Image.fromarray(acc[..., i].astype(np.float32)).resize((W, H), Image.BICUBIC)) for i in range(3)], -1); img = img + np.maximum(ray, 0) * m.get("a", 1.0) * (sky.hx(m["c"]) if "c" in m else 1.0)
for m in G.get("lights", []):  # soft light painted behind or over: {x, y, r, c, a} in shares of the picture
    d = np.hypot((np.arange(W) / W - m["x"])[None] * W / H, (np.arange(H) / H - m["y"])[:, None]) / m["r"]; g = np.exp(-d * d * 2.2) * m["a"]
    if m.get("behind"): g = g * np.where((IDX == 1) | (IDX == 2), 1 - A if False else 0.0, 1.0) if IDX is not None else g
    img = img + sky.hx(m["c"]) * g[..., None]
# film curve: soft shoulder, colours stay strong
w = G.get("white", 4.0); L = np.maximum(img.max(-1, keepdims=True), 1e-6); c1 = L * (1 + L / w ** 2) / (1 + L) * (1 + 1 / 1.0) * .62; keep = img / L; hotmix = np.clip((L - 1.2) / 6, 0, 1) * .75
out = (keep * (1 - hotmix) + hotmix) * np.minimum(c1, 1.0)
per = img * (1 + img / w ** 2) / (1 + img) * 1.24; k = G.get("perchannel", .5); out = out * (1 - k) + np.minimum(per, 1) * k
s = np.where(out <= .0031308, out * 12.92, 1.055 * np.maximum(out, 1e-9) ** (1 / 2.4) - .055)
con = G.get("contrast", 1.22); s = (s - .42) * con + .42; s = np.clip(s, 0, 1)
l = (s @ np.array([.3, .59, .11]))[..., None]; s = np.clip(l + (s - l) * G.get("sat", 1.3), 0, 1)
sh, hi = np.array(G.get("shadows", [0, 0, 0])), np.array(G.get("highlights", [0, 0, 0])); s = np.clip(s + sh * (1 - l) ** 2 + hi * l ** 2, 0, 1)
vg = G.get("vignette", .28); d = np.hypot((np.arange(W) / W - .5)[None] * 1.0, (np.arange(H) / H - .5)[:, None] * .9); s = s * (1 - vg * np.clip((d - .28) / .45, 0, 1) ** 1.6)[..., None]
sharp = G.get("sharp", .45); s = np.clip(s + sharp * (s - np.stack([nd.gaussian_filter(s[..., i], 1.3 * u) for i in range(3)], -1)), 0, 1)
im = Image.fromarray((s * 255 + .5).astype(np.uint8))
def spot(p):  # a place in the scene to a place in the picture
    v = (np.array(S["base"][3:12], float).reshape(3, 3) @ np.array(p, float) + np.array(S["base"][:3], float)) - eye; z = v @ F
    return W * (.5 + v @ Rr / z / tan / (W / H) / 2), H * (.5 - v @ Uu / z / tan / 2)
if G.get("text"):
    from PIL import ImageDraw, ImageFont, ImageFilter
    for t in G["text"]:
        px, py = spot(t["at"]) if "at" in t else (t["x"] * W, t["y"] * H); size = int(t["size"] * H); font = ImageFont.truetype(f"{HOME}/gp/{t.get('font', 'grenze900')}.ttf", size); k = 2 if H < 1500 else 1
        font = ImageFont.truetype(f"{HOME}/gp/{t.get('font', 'grenze900')}.ttf", size * k); big = (W * k, H * k)
        m = Image.new("L", big, 0); e = Image.new("L", big, 0); st = int(size * k * t.get("edge", .07)); box = ImageDraw.Draw(m).textbbox((0, 0), t["t"], font=font); org = (px * k - (box[0] + box[2]) / 2, py * k - (box[1] + box[3]) / 2)
        ImageDraw.Draw(m).text(org, t["t"], font=font, fill=255); ImageDraw.Draw(e).text(org, t["t"], font=font, fill=255, stroke_width=st, stroke_fill=255)
        m, e = m.resize((W, H), Image.LANCZOS), e.resize((W, H), Image.LANCZOS)
        a = np.asarray(im, np.float32) / 255; M, E = np.asarray(m, np.float32)[..., None] / 255, np.asarray(e, np.float32)[..., None] / 255
        def soft(mask, r): return np.asarray(Image.fromarray((mask[..., 0] * 255).astype(np.uint8)).resize((W // 4, H // 4)).filter(ImageFilter.GaussianBlur(r / 4)).resize((W, H), Image.BICUBIC), np.float32)[..., None] / 255
        g = np.array([int(t.get("glow", "#ffb347")[i:i + 2], 16) / 255 for i in (1, 3, 5)]); a = a * (1 - .55 * soft(E, size * .16)); a = 1 - (1 - a) * (1 - g * np.clip(soft(M, size * .3) * t.get("power", .9), 0, 1))
        ys = np.clip((np.arange(H) - (org[1] + box[1]) / k) / max(1, (box[3] - box[1]) / k), 0, 1)[:, None, None]; c0, c1 = [np.array([int(c[i:i + 2], 16) / 255 for i in (1, 3, 5)]) for c in t.get("c", ["#fff6cf", "#ffb52e"])]
        a = a * (1 - E) + E * np.array([.07, .03, .09]); a = a * (1 - M) + M * (c0 * (1 - ys) + c1 * ys); im = Image.fromarray((np.clip(a, 0, 1) * 255 + .5).astype(np.uint8))
im.save(dst, quality=94)
print(dst, W, H)
