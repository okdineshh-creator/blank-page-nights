"""The life of each place: wind, water, birds, far-off work. One quiet loop for each, without a seam."""
import json
import os
from concurrent.futures import ProcessPoolExecutor

from band import *

SEC = 26.0
PLACES = {}


def place(fn):
    PLACES[fn.__name__.replace("_", "")] = fn
    return fn


def bed():
    return Layer(60, int(SEC), 1, 900)  # one beat is one second


def wash(l, x, gain, pan=0.0, send=0.1):
    """A long texture whose end melts into its beginning."""
    over = len(x) - l.n
    y = x[: l.n].copy()
    ramp = np.linspace(0, 1, over)
    y[:over] = y[:over] * np.sqrt(ramp) + x[l.n :] * np.sqrt(1 - ramp)
    l.put(y, 0, gain, pan, send, 0)


def air(l, make, gain, send=0.1):
    """The same kind of texture, made twice: left and right."""
    for pan in (-0.85, 0.85):
        wash(l, make(l.r, SEC + 3), gain, pan, send)


def now_and_then(l, n, make, gain, send=0.5, first=0.0):
    """n far-off events, spread out unevenly."""
    for i in range(n):
        at = first + (i + l.r.uniform(0.1, 0.9)) * SEC / n
        l.put(make(l.r, i), at, gain * l.r.uniform(0.5, 1), l.r.uniform(-0.8, 0.8), send, 0)


def breeze(r, s, base=420, rate=0.16, q=0.9, high_=0.2):
    f = base * 2 ** (0.8 * drift(r, s, rate * 2))
    return (low(tinted(r, s, 3), f, q) * 2.4 + band(white(r, s), f * 4, 1) * high_) * (0.65 + 0.35 * drift(r, s, rate * 3))


def lapping(r, s, every=3.1, bright=1.0):
    t = clock(s)
    roll = np.clip(np.sin(TAU * t / every + 0.9 * drift(r, s, 0.3)), -0.4, 1) * 0.5 + 0.45
    return (low(tinted(r, s, 2), 700 * bright * (0.6 + roll), 0.8) * 1.6 + band(white(r, s), 2300 * bright, 0.7) * 0.35 * roll) * roll


def crickets(r, s, f=4300):
    t = clock(s)
    chirp = np.clip(np.sin(TAU * 27 * t), 0, 1) * (np.sin(TAU * 1.35 * t + 1.1 * drift(r, s, 0.6)) > 0.25)
    return sine(f * (1 + 0.004 * drift(r, s, 2))) * low(chirp.astype(float), 120)


def tweet(r, i, base=2300):
    n = int(r.integers(2, 5))
    parts = []
    for k in range(n):
        d = r.uniform(0.06, 0.14)
        a, b = base * r.uniform(0.85, 1.3), base * r.uniform(0.85, 1.5)
        parts.append((sine(curve([(0, a), (d, b)], d, log=True)) * np.sin(np.linspace(0, math.pi, count(d))) ** 1.5, 0.5, 0.15 * k))
    return mix(0.8, *parts)


def gull(r, i):
    parts = []
    for k in range(int(r.integers(2, 5))):
        d = r.uniform(0.28, 0.42)
        p = curve([(0, 900), (0.07, 1350, 1), (d, 760, 1)], d, log=True) * r.uniform(0.94, 1.06)
        parts.append((throat(r, p, d, "ea", 0.72, 0.5, 0.25, 0.01) * swell_(d), 0.7, 0.42 * k))
    return low(mix(2.2, *parts), 3000)


def murmur(r, s):
    """People somewhere: many half voices, no words."""
    x = np.zeros(count(s))
    for _ in range(26):
        d = r.uniform(0.5, 1.4)
        p = r.uniform(105, 230)
        v = throat(r, curve([(0, p), (d * 0.4, p * r.uniform(0.9, 1.3)), (d, p * 0.85)], d, log=True), d, "".join(r.choice(list("aoue"), 4)), r.uniform(0.9, 1.2), 0.1, 0.2)
        k = int(r.uniform(0, len(x) - len(v)))
        x[k : k + len(v)] += v * swell_(d, 0.4) * r.uniform(0.3, 1)
    return low(x, 850)


@place
def city():
    l = bed()
    air(l, lambda r, s: breeze(r, s, 330, 0.12, 0.8, 0.1), 0.3)
    air(l, lambda r, s: lapping(r, s, 3.4, 0.9), 0.16)
    air(l, murmur, 0.16, 0.5)
    air(l, lambda r, s: crickets(r, s, r.uniform(3900, 4700)), 0.014)
    now_and_then(l, 3, lambda r, i: bell(r, note(["D4", "A3", "F4"][i]), 3.4, 3.4, 0.1), 0.1, 0.9)
    now_and_then(l, 5, lambda r, i: flap(r, 0.18, 700), 0.08)
    now_and_then(l, 6, lambda r, i: wood(r, r.uniform(240, 420), 0.3, 0.1), 0.05, 0.7)
    return l


@place
def chimewick():
    l = bed()
    air(l, lambda r, s: breeze(r, s, 430, 0.15), 0.34)
    for k in range(26):
        l.put(wood(l.r, 1500 if k % 2 else 1250, 0.1, 0.03, 0.5), k, 0.045, 0.45, 0.4, 0)
    now_and_then(l, 7, lambda r, i: bell(r, note(["D5", "A4", "F5", "D5", "E5", "A5", "C5"][i]), 2.6, 2.6, 0.15), 0.1, 0.9)
    now_and_then(l, 2, lambda r, i: bell(r, note(["D3", "A3"][i]), 4, 4.5, 0.2), 0.16, 0.9, 2)
    now_and_then(l, 6, lambda r, i: tweet(r, i, 2500), 0.05, 0.6)
    now_and_then(l, 5, lambda r, i: clank(r, r.uniform(700, 1100), 0.6, 0.25, 0.2), 0.03, 0.8)
    return l


@place
def paperwood():
    l = bed()
    air(l, lambda r, s: breeze(r, s, 520, 0.18), 0.3)
    air(l, lambda r, s: rustle(r, s, 90, 0.8) * (0.55 + 0.45 * drift(r, s, 0.5)), 0.4)
    air(l, lambda r, s: crickets(r, s, r.uniform(3500, 5200)), 0.012)
    now_and_then(l, 11, lambda r, i: tweet(r, i, r.uniform(1700, 3200)), 0.08, 0.6)
    now_and_then(l, 5, lambda r, i: mix(0.7, *[(flap(r, 0.12, 900), 0.7, 0.1 * k) for k in range(5)]), 0.12)
    now_and_then(l, 4, lambda r, i: snap(r, 0.3, 900, 0.8), 0.05, 0.7)
    return l


@place
def kiln_Deep():
    l = bed()
    air(l, lambda r, s: roar(r, s, 170, 0.6, 0.5 * np.ones(count(s)), 2.5), 0.5)
    air(l, lambda r, s: crackle(r, s, 9), 0.5)
    air(l, lambda r, s: low(bubbles(r, s, 6, 120, 420), 900), 0.28, 0.4)
    now_and_then(l, 5, lambda r, i: mix(1.4, *[(clank(r, 980 + 40 * i, 0.7, 0.4, 0.5), 0.6, 0.42 * k) for k in range(3)]), 0.05, 0.9)
    now_and_then(l, 4, lambda r, i: high(white(r, 1.2), 1800) * swell_(1.2, 0.15), 0.04, 0.6)
    now_and_then(l, 3, lambda r, i: stone(r, 0.8, 2.5), 0.12, 0.9)
    return l


@place
def saltstair():
    l = bed()
    air(l, lambda r, s: lapping(r, s, 5.2, 1.3), 0.62)
    air(l, lambda r, s: breeze(r, s, 600, 0.14), 0.18)
    now_and_then(l, 5, gull, 0.085, 0.7)
    now_and_then(l, 6, lambda r, i: band(saw(curve([(0, 92), (0.7, 130), (1.1, 86)], 1.1) * (1 + 0.05 * drift(r, 1.1, 14))), 620, 3) * swell_(1.1), 0.13, 0.4)
    now_and_then(l, 5, lambda r, i: wood(r, r.uniform(150, 230), 0.4, 0.14), 0.12, 0.4)
    now_and_then(l, 2, lambda r, i: bell(r, note("G4"), 2.2, 2.2, 0.2), 0.05, 0.8)
    return l


@place
def kite_Reach():
    l = bed()
    air(l, lambda r, s: breeze(r, s, 760, 0.3, 1.4, 0.35), 0.52)
    air(l, lambda r, s: band(tinted(r, s, 1), 1500 * 2 ** (0.5 * drift(r, s, 0.5)), 7) * (0.5 + 0.5 * drift(r, s, 0.4)), 0.3, 0.3)
    now_and_then(l, 8, lambda r, i: mix(1.1, *[(flap(r, 0.09, 600), 0.8, 0.075 * k) for k in range(11)]) * swell_(1.1, 0.4), 0.2)
    now_and_then(l, 4, lambda r, i: tweet(r, i, 1900), 0.05, 0.8)
    now_and_then(l, 2, lambda r, i: low(thunder(r, 3.0, 0.3), 260), 0.12, 0.7)
    return l


@place
def mirrorwinter():
    l = bed()
    air(l, lambda r, s: breeze(r, s, 900, 0.2, 2.2, 0.3), 0.32)
    air(l, lambda r, s: band(tinted(r, s, 1), 2300 * 2 ** (0.35 * drift(r, s, 0.3)), 11) * (0.5 + 0.5 * drift(r, s, 0.3)), 0.2, 0.6)
    now_and_then(l, 9, lambda r, i: modes(1.6, np.array([1, 1.5, 2.01]) * note(["B5", "F#6", "D6", "A6", "E6", "C#6", "B6", "D6", "F#6"][i]), 1.5, [0.5, 0.3, 0.2], r), 0.05, 0.9)
    now_and_then(l, 3, lambda r, i: sine(curve([(0, 420), (0.25, 120, 2), (0.9, 90)], 0.9, log=True)) * fall(0.9, 0.12), 0.16, 0.9)  # the lake settling
    now_and_then(l, 6, lambda r, i: icing(r, 0.5, 60), 0.07, 0.7)
    return l


def make(name):
    l = PLACES[name]()
    x = l.done(-27, 2.2, 0.6)
    os.makedirs("out/places", exist_ok=True)
    np.save(f"out/places/{name}.npy", x.astype(np.float32))
    return name, len(x) / SR, float(np.abs(x).max())


if __name__ == "__main__":
    from music import MARGIN
    from pack import save

    with ProcessPoolExecutor(4) as pool:
        for row in pool.map(make, PLACES):
            print(*row)
    parts, at, found = [np.zeros((count(0.3), 2))], 0.3, {}
    for name in PLACES:
        x = np.load(f"out/places/{name}.npy") * 1.6
        m = count(MARGIN)
        parts += [x[-m:], x, x[:m], np.zeros((count(0.2), 2))]
        found[name] = (round(at + MARGIN, 4), round(at + MARGIN + len(x) / SR, 4))
        at += (len(x) + 2 * m + count(0.2)) / SR
    print(f"bpn-places: {at:.0f} s, {save(np.concatenate(parts), 'bpn-places'):.1f} MB")
    json.dump(found, open("out/places.json", "w"))
