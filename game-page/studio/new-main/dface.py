# Draws the Infernal Overlord's face as two pictures: colour with a mask, and what glows.  python dface.py out_prefix
# His own marks from the game: ash skin, a black burn round the eyes, a crack with fire behind it, a mouth full of teeth and fire.
import sys, numpy as np
src = open("/root/gp/new/face.py").read(); exec(src.split("col = Image.new")[0])
SKIN, INK = "#c2aca8", "#12070c"
col = Image.new("RGB", (M, M), hx(SKIN)); em = Image.new("RGB", (M, M), 0); dc, de = ImageDraw.Draw(col), ImageDraw.Draw(em)
def fill(P, c, glow=None): q = px(P); dc.polygon(q, fill=hx(c)); de.polygon(q, fill=hx(glow) if glow else (0, 0, 0))
def soft(shapes, c, blur, a=1.0):  # painted shadow with a soft edge
    global col, dc
    m = Image.new("L", (M, M), 0); d = ImageDraw.Draw(m)
    for P in shapes: d.polygon(px(P), fill=int(255 * a))
    m = m.resize((M // 4, M // 4)).filter(ImageFilter.GaussianBlur(blur * M / 4)).resize((M, M), Image.BICUBIC); col.paste(Image.new("RGB", (M, M), hx(c)), (0, 0), m); dc = ImageDraw.Draw(col)
two = lambda P: [[(k * x, y) for x, y in P] for k in (1, -1)]
# ───── the form of the face: a proud, bony man's face, not a muzzle ─────
soft(two([(.66, 1.1), (1.2, 1.1), (1.2, -1.1), (.46, -1.1), (.74, -.66), (.86, -.2), (.80, .4)]), "#5a3f50", .055, .9)          # it turns away at the sides
soft(two([(.99, .00), (.74, -.13), (.60, -.30), (.70, -.62), (.90, -.56)]), "#6a4a58", .026, .95)                                # hollow cheeks
soft(two([(.58, -.10), (.74, -.055), (.94, .055), (.96, .00), (.76, -.13), (.62, -.17)]), "#efe0d8", .014, .85)                   # the bone above them catches light
soft([[(-.40, -.86), (0, -.90), (.40, -.86), (.42, -1.1), (-.42, -1.1)]], "#84626a", .03, .75)
soft([[(-.16, -.93), (.16, -.93), (.12, -1.02), (-.12, -1.02)]], "#d8c2ba", .018, .7)
soft([[(-.5, .52), (.5, .52), (.30, .95), (-.30, .95)]], "#dcc8c0", .06, .5)
# ───── the burn, torn at its lower edge ─────
BURN = [(.045, .02), (.060, .17), (.10, .30), (.24, .42), (.44, .62), (.74, .78), (1.15, .95), (1.15, .06), (1.0, .10), (.95, -.02), (.88, .055), (.80, -.09), (.72, .00), (.63, -.17), (.55, -.05), (.45, -.19), (.36, -.07), (.27, -.13), (.20, -.035), (.13, -.07), (.09, .00)]
for q in two(BURN): fill(q, INK)
# ───── eyes that burn, no pupil: only the heat looks at you ─────
y_, x_ = np.mgrid[0:M, 0:M].astype(np.float32); x_ = (x_ / M - .5) * 2; y_ = (.5 - y_ / M) * 2
def ramp(v, stops): xs = [s[0] for s in stops]; cs = np.array([hx(s[1]) for s in stops], np.float32); return np.stack([np.interp(v, xs, cs[:, i]) for i in range(3)], -1)
def paste(mask, rgb, glow):
    global col, em, dc, de
    b = mask.getbbox(); m = mask.crop(b); s = (slice(b[1], b[3]), slice(b[0], b[2])); col.paste(Image.fromarray(np.clip(rgb(s), 0, 255).astype(np.uint8)), b[:2], m); em.paste(Image.fromarray(np.clip(glow(s), 0, 255).astype(np.uint8)), b[:2], m); dc, de = ImageDraw.Draw(col), ImageDraw.Draw(em)
def eye(k):
    up = [(.115, .035), (.27, .105), (.45, .215), (.63, .345), (.83, .52)]; low = [(.755, .265), (.64, .075), (.49, -.045), (.33, -.065), (.205, -.025)]
    P = np.concatenate([spline(up), spline(low)]); P[:, 0] *= k; m = Image.new("L", (M, M), 0); ImageDraw.Draw(m).polygon(px(P), fill=255)
    cx, cy, an = k * .425, .085, np.radians(35) * k; ca, sa = np.cos(an), np.sin(an)
    def heat(s): u, v = x_[s] - cx, y_[s] - cy; return np.hypot((u * ca + v * sa) / .40, (-u * sa + v * ca) / .165)
    C1 = [(0, "#fffbe0"), (.26, "#ffe88c"), (.46, "#ffab28"), (.68, "#ff4412"), (.95, "#cc0f0a"), (1.4, "#7a0508")]; paste(m, lambda s: ramp(heat(s), C1), lambda s: ramp(heat(s), [(0, "#ffffff"), (.30, "#ffe682"), (.50, "#ff9420"), (.74, "#ff3008"), (1.2, "#8a0406")]))
    # a narrow dark slit in the heat, so that he looks at you
    sl = Image.new("L", (M, M), 0); t = np.linspace(0, 2 * np.pi, 80); w, h = .030, .125; Q = np.stack([np.sign(np.cos(t)) * np.abs(np.cos(t)) ** 1.6 * w, np.sin(t) * h], -1); r = np.radians(-14) * k; Q = Q @ np.array([[np.cos(r), np.sin(r)], [-np.sin(r), np.cos(r)]]) + [k * .405, .068]
    ImageDraw.Draw(sl).polygon(px(Q), fill=255); sl = Image.fromarray(np.minimum(np.asarray(sl), np.asarray(m))); paste(sl, lambda s: ramp(heat(s) * 0, [(0, "#2a0204"), (1, "#2a0204")]), lambda s: ramp(heat(s) * 0, [(0, "#000000"), (1, "#000000")]))
    f = lambda L: [(k * x, y) for x, y in L]
    fill(f(stroke([(.075, .02), (.26, .125), (.45, .245), (.63, .375), (.92, .60)], [.03, .070, .080, .065, .004])), "#0a0306")          # the heavy lid
    fill(f(stroke([(.83, .51), (.765, .25), (.645, .055), (.49, -.070), (.33, -.090), (.19, -.045)], [.004, .022, .026, .026, .022, .004])), "#0a0306")
    fill(f(stroke([(.77, .10), (.66, -.02), (.53, -.115), (.40, -.140)], [.004, .018, .018, .004])), "#c3180c", "#b01408")                 # light on the lower lid
eye(1); eye(-1)
# ───── a straight nose with a hard edge, the wings pulled up ─────
soft([[(-.040, .30), (.045, .30), (.060, .0), (.055, -.16), (-.045, -.16), (-.050, .0)]], "#f0e2da", .010, .95)
soft([[(.050, .22), (.085, .02), (.135, -.13), (.075, -.17), (.055, -.05)]], "#73505c", .012, .95)
soft([[(-.055, .22), (-.085, .02), (-.125, -.13), (-.075, -.17), (-.058, -.05)]], "#a58a8c", .012, .8)
fill(stroke([(-.125, -.120), (-.085, -.172), (-.035, -.166), (0, -.196), (.040, -.166), (.090, -.172), (.130, -.120)], [.006, .030, .022, .030, .022, .034, .006]), "#2a0f16")
for q in two([(.030, .14), (.045, .28), (.105, .42)]): fill(stroke(q, [.004, .026, .004]), "#4c303c")
for q in two([(.150, -.095), (.30, -.165), (.44, -.215)]): fill(stroke(q, [.004, .026, .004]), "#5e3c48")
# ───── the grin, one corner higher than the other, full of teeth and fire ─────
top = [(-.70, -.235), (-.55, -.355), (-.34, -.385), (-.14, -.345), (0, -.360), (.15, -.340), (.35, -.365), (.57, -.310), (.74, -.150)]
bot = [(.70, -.330), (.55, -.610), (.29, -.775), (0, -.815), (-.29, -.785), (-.53, -.640), (-.66, -.400)]
T, Bt = spline(top, 40), spline(bot, 40); mouth = np.concatenate([T, Bt]); m = Image.new("L", (M, M), 0); ImageDraw.Draw(m).polygon(px(mouth), fill=255); hot = lambda s: np.hypot((x_[s] - .02) / .66, (y_[s] + .58) / .23)
paste(m, lambda s: ramp(hot(s), [(0, "#fff0a0"), (.25, "#ffb52e"), (.55, "#ff4a0e"), (.85, "#8c0d08"), (1.15, "#2a0508")]), lambda s: ramp(hot(s), [(0, "#ffd070"), (.3, "#ff8a1c"), (.6, "#d83206"), (.9, "#3a0402"), (1.1, "#000000")]))
def at(L, x): i = np.argsort(L[:, 0]); return float(np.interp(x, L[i, 0], L[i, 1]))
teeth = Image.new("L", (M, M), 0); dt = ImageDraw.Draw(teeth); col0, em0 = col.copy(), em.copy()
def tooth(x, y, w, h, lean=0.0):  # root in the middle at x, y; h below zero hangs down
    t = np.linspace(0, 1, 12); half = w / 2 * (1 - t ** 1.35); cx = x + lean * t ** 1.4; Y = y + h * t; L_, R_ = np.stack([cx - half, Y], -1), np.stack([cx + half, Y], -1)
    dc.polygon(px(np.concatenate([L_ + [-.010, 0], (R_ + [.010, 0])[::-1]]) + [0, np.sign(h) * .010]), fill=hx("#1c0608"))
    de.polygon(px(np.concatenate([L_, R_[::-1]])), fill=(0, 0, 0)); dc.polygon(px(np.concatenate([L_, R_[::-1]])), fill=hx("#fff6e6")); mid = np.stack([cx + half * .10, Y], -1); dc.polygon(px(np.concatenate([mid, R_[::-1]])), fill=hx("#dcbcaa"))
    r = t < .30; dc.polygon(px(np.concatenate([L_[r], R_[r][::-1]])), fill=hx("#c39a90")); dt.polygon(px(np.concatenate([L_, R_[::-1]])), fill=255)
for x, w, h in ((-.585, .11, .14), (-.475, .13, .19), (-.335, .165, .37), (-.185, .135, .19), (-.060, .115, .16), (.055, .115, .16), (.185, .135, .20), (.340, .170, .39), (.485, .135, .20), (.605, .12, .15)): tooth(x, at(T, x) + .02, w, -h, -.015 * np.sign(x))
for x, w, h in ((-.52, .11, .13), (-.415, .13, .23), (-.255, .135, .16), (-.120, .125, .14), (.010, .12, .13), (.140, .125, .15), (.265, .135, .17), (.430, .135, .25), (.55, .11, .14)): tooth(x, at(Bt, x) - .02, w, h, .012 * np.sign(x))
col0.paste(col, (0, 0), m); em0.paste(em, (0, 0), m); col, em = col0, em0; dc, de = ImageDraw.Draw(col), ImageDraw.Draw(em)
fill(stroke([(-.80, -.115), (-.70, -.235), (-.55, -.362), (-.34, -.393), (-.14, -.353), (0, -.368), (.15, -.348), (.35, -.373), (.57, -.317), (.74, -.150), (.83, -.020)], [.004, .042, .046, .042, .038, .042, .038, .042, .046, .042, .004], 40), INK)
fill(stroke([(.74, -.150), (.70, -.330), (.55, -.617), (.29, -.783), (0, -.823), (-.29, -.793), (-.53, -.647), (-.66, -.400), (-.70, -.235)], [.03, .032, .038, .042, .044, .042, .038, .032, .03], 40), INK)
for P, w in (([(.80, -.30), (.84, -.42), (.80, -.56)], .022), ([(.36, -.855), (.44, -.93), (.42, -1.0)], .020)):
    for q in two(P): fill(stroke(q, [.004, w, .003]), INK)
fill(stroke([(-.17, -.885), (0, -.915), (.17, -.885)], [.004, .022, .004]), "#5e3c48")
# ───── the crack from his brow through one eye to the jaw, fire behind it ─────
for P in ([(-.26, 1.02), (-.32, .84), (-.26, .70), (-.36, .56), (-.37, .42)], [(-.50, -.17), (-.58, -.23), (-.55, -.29), (-.62, -.33)], [(-.62, -.70), (-.56, -.80), (-.64, -.89), (-.58, -1.0)]):
    fill(stroke(P, [.07, .085, .07, .075, .03][:len(P)], 3), "#3a0a0c"); fill(stroke(P, [.03, .042, .03, .034, .01][:len(P)], 3), "#ff7a22", "#ff5a10")
col, em = col.resize((N, N), Image.LANCZOS), em.resize((N, N), Image.LANCZOS)
# the edge of the picture runs out into the skin
g = np.minimum(1 - np.abs(np.linspace(-1, 1, N))[None], 1 - np.abs(np.linspace(-1, 1, N))[:, None]); a = np.full((N, N), 255, np.uint8)
out = sys.argv[1]; np.save(out + ".npy", np.concatenate([np.asarray(col), a[..., None], np.asarray(em)], -1)); col.resize((700, 700), Image.LANCZOS).save(out + ".jpg", quality=92)
