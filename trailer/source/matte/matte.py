#!/usr/bin/env python3
"""Cuts the devils out of the plain grey backdrop of the person's clip.
matte.py src.mp4 out-dir start end   ->  out-dir/0001.png (colour, straight) + a_0001.png (how solid) + g_0001.png (light that spills around it)
The backdrop is a smooth ramp, so it can be worked out for every picture; whatever differs from it, or is closed in by an outline, is the figure."""
import sys, os, subprocess, numpy as np, cv2
from concurrent.futures import ProcessPoolExecutor
SRC, OUT, A, B = sys.argv[1], sys.argv[2], float(sys.argv[3]), float(sys.argv[4])
W, H = 2036, 1016
LIGHT = float(os.environ.get("LIGHT", "30"))
def ramp(I, old=None):
    """smooth surface of 2nd order in x and 3rd in y through the backdrop, for each colour"""
    s = 8
    S = cv2.resize(I, (W // s, H // s), interpolation=cv2.INTER_AREA).astype(np.float32)
    h, w = S.shape[:2]
    y, x = np.mgrid[0:h, 0:w].astype(np.float32); x = x / w * 2 - 1; y = y / h * 2 - 1
    T = np.stack([np.ones_like(x), x, y, x * x, x * y, y * y, y * y * y, x * x * y], -1).reshape(-1, 8)
    P = S.reshape(-1, 3)
    g = np.abs(cv2.Laplacian(S, cv2.CV_32F, ksize=3)).max(-1).reshape(-1)
    sat = (P.max(1) - P.min(1))
    # the backdrop is a cool grey: dark above, lighter below. first guess from that, then only what lies on the surface counts
    base = 33 + (y.reshape(-1) + 1) / 2 * 60
    ok = (g < 2.5) & (np.abs(P.mean(1) - base) < 26)
    c = None
    for i in range(7):
        if ok.sum() < 60: break
        c, *_ = np.linalg.lstsq(T[ok], P[ok], rcond=None)
        d = np.abs(P - T @ c).max(1)
        ok = (d < max(2.6, 9 - i * 1.4)) & (g < 4)
    if c is None: return old
    Y, X = np.mgrid[0:H, 0:W].astype(np.float32); X = X / W * 2 - 1; Y = Y / H * 2 - 1
    full = np.empty((H, W, 3), np.float32)
    TT = [np.float32(1), X, Y, X * X, X * Y, Y * Y, Y * Y * Y, X * X * Y]
    for k in range(3):
        a = np.zeros((H, W), np.float32)
        for t, q in zip(TT, c[:, k]): a += t * np.float32(q)
        full[..., k] = a
    return full
def one(job):
    n, raw = job
    I = np.frombuffer(raw, np.uint8).reshape(H, W, 3)
    F = I.astype(np.float32)
    bg = ramp(I)
    soft = cv2.bilateralFilter(I, 7, 14, 5).astype(np.float32)
    d = soft - bg
    far = np.abs(d).max(-1)
    # where the backdrop shows: close to the surface, reached from the edge of the picture or a large calm patch
    calm = (far < 7).astype(np.uint8)
    glow = ((d.min(-1) > -3) & (d.max(-1) < 60)).astype(np.uint8)        # soft light over the backdrop
    k3 = cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (3, 3)); k7 = cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (7, 7))
    calm = cv2.morphologyEx(calm, cv2.MORPH_OPEN, k3)
    cnt, lab, st, _ = cv2.connectedComponentsWithStats(calm, connectivity=4)
    edge = np.unique(np.concatenate([lab[0], lab[-1], lab[:, 0], lab[:, -1]]))
    keep = np.zeros(cnt, bool)
    keep[edge] = True; keep[0] = False
    small = far < 4
    for i in range(1, cnt):
        if keep[i]:
            if st[i, 4] < 1500: keep[i] = False
        elif st[i, 4] > 2500:
            m = lab == i
            if small[m].mean() > .75: keep[i] = True
    out = keep[lab].astype(np.uint8)
    # light and dust over the backdrop belong to it too: walk from the calm parts through everything smooth that is not darker
    f1 = cv2.GaussianBlur(F, (0, 0), 1.0)
    gx = np.abs(cv2.Sobel(f1, cv2.CV_32F, 1, 0, ksize=3)).max(-1) + np.abs(cv2.Sobel(f1, cv2.CV_32F, 0, 1, ksize=3)).max(-1)
    walk = ((d.min(-1) > -7) & (gx < LIGHT)).astype(np.uint8) | out
    cnt, lab, st, _ = cv2.connectedComponentsWithStats(walk, connectivity=4)
    hit = np.unique(lab[out > 0]); good = np.zeros(cnt, bool); good[hit] = True; good[0] = False
    out = good[lab].astype(np.uint8)
    out = cv2.morphologyEx(out, cv2.MORPH_CLOSE, k3)
    fig = 1 - out
    fig = cv2.morphologyEx(fig.astype(np.uint8), cv2.MORPH_OPEN, k3)
    # crumbs of noise go, stones stay
    cnt, lab, st, _ = cv2.connectedComponentsWithStats(fig, connectivity=8)
    good = st[:, 4] > 40; good[0] = False
    fig = good[lab].astype(np.float32)
    guide = cv2.cvtColor(I, cv2.COLOR_RGB2GRAY).astype(np.float32) / 255
    a = gf(guide, fig, 5, 1e-4)
    a = np.clip((a - .08) / .84, 0, 1)
    # light that lies over the backdrop is added to the new one
    spill = np.clip(F - bg, 0, 255) * (1 - a)[..., None]
    # clean colour at the edge: take the backdrop out of half covered dots
    aa = np.maximum(a, .12)[..., None]
    col = np.clip((F - bg * (1 - a)[..., None]) / aa, 0, 255)
    cv2.imwrite(f"{OUT}/c_{n:04d}.png", col[..., ::-1].astype(np.uint8), [cv2.IMWRITE_PNG_COMPRESSION, 1])
    cv2.imwrite(f"{OUT}/a_{n:04d}.png", (a * 255).astype(np.uint8), [cv2.IMWRITE_PNG_COMPRESSION, 1])
    cv2.imwrite(f"{OUT}/g_{n:04d}.png", np.clip(spill, 0, 255)[..., ::-1].astype(np.uint8), [cv2.IMWRITE_PNG_COMPRESSION, 1])
    return n, float(a.mean())
def gf(I, p, r, eps):
    k = (2 * r + 1, 2 * r + 1); b = lambda x: cv2.blur(x, k)
    mI, mp = b(I), b(p); v = b(I * I) - mI * mI; cov = b(I * p) - mI * mp
    A = cov / (v + eps); B = mp - A * mI
    return b(A) * I + b(B)
if __name__ == "__main__":
    os.makedirs(OUT, exist_ok=True)
    raw = subprocess.run(["ffmpeg", "-v", "error", "-ss", str(A), "-to", str(B), "-i", SRC, "-f", "rawvideo", "-pix_fmt", "rgb24", "-"], stdout=subprocess.PIPE).stdout
    N = len(raw) // (W * H * 3)
    cv2.setNumThreads(1)
    with ProcessPoolExecutor(4) as ex:
        for n, m in ex.map(one, ((i, raw[i * W * H * 3:(i + 1) * W * H * 3]) for i in range(N)), chunksize=2):
            pass
    print(N, "pictures in", OUT)
