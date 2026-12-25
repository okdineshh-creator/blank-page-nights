"""Everything in the trailer that is not music: the sounds the game itself makes in these scenes (cutmap.json, picture by picture),
and hands of our own on the great moments. Game sounds come out of the same closed files the game plays."""
import json
import os

from filmmix import entries, find
from onset import moments
from trailerkit import *
from words import LENT

MAP = json.load(open(os.environ.get("CUTMAP", "/root/trailer/cutmap.json")))
RAW = MAP
LIST = json.load(open(os.path.join(os.path.dirname(os.environ.get("CUTMAP", "/root/trailer/cutmap.json")), "cues.json")))["cues"]
if MAP["frames"] == 1608:  # the first cut, before the rebirth and the clans came in
    new = lambda n: n if n < 1089 else n + 66 if n < 1170 else n + 72
    MAP = {"frames": 1776, "cues": [[new(c[0]), *c[1:]] for c in MAP["cues"]], "heard": [{**h, "n": new(h["n"])} for h in MAP["heard"] if not 1089 <= h["n"] < 1118]}
BLOWS = [c[0] for c in MAP["cues"] if c[1] == "blow"]
CUTS = sorted({c[0] for c in MAP["cues"] if c[1] == "cut"} | {MAP["frames"]})


def after_cut(p):
    return next((c for c in CUTS if c > p + 0.5), MAP["frames"])


BANDS = (60, 150, 400, 1000, 2500, 6000, 15000)
DEAF = np.array([-9, -3, 0, 0, 0, -2.0])  # small speakers: depth counts less
EARS = np.array([-4, -1, 0, 1.5, 3.5, 3.0])  # how strongly each band counts for loudness


def bands(x, n):
    """How loud a piece of sound is in six bands, in dB."""
    if x.ndim == 1:
        x = x[:, None] * np.array([0.85, 0.85])
    p = (np.abs(np.fft.rfft(x[:n], n, axis=0)) ** 2).sum(1)
    f = np.fft.rfftfreq(n, 1 / SR)
    return np.array([10 * math.log10(p[(f >= a) & (f < b)].sum() + 1e-9) for a, b in zip(BANDS, BANDS[1:])])


class Foley:
    """Lays named sounds onto the tape. Nobody here can listen, so every sound finds its own loudness:
    gain 1 = it stands 2 dB over the music in the band where it is heard best, 0.5 = 4 dB under it.
    Sounds that begin together share the room: a blow made of six sounds is not six times as strong."""

    LONG = count(0.3)
    STANDS = 2.0

    def __init__(self, tape, row="film", music=None):
        self.t, self.row, self.r, self.music = tape, row, tape.r, music
        self.before = {}
        self.said = []  # (picture, name, sound): for the check
        self.plan = []  # (picture, name, sound, gain, pan, send): laid down by finish()
        rng = np.random.default_rng(1)
        pink = rng.normal(size=self.LONG)
        P = np.fft.rfft(pink) / np.sqrt(np.maximum(np.fft.rfftfreq(self.LONG, 1 / SR), 30))
        pink = np.fft.irfft(P, self.LONG)
        self.floor = bands(pink / pink.std() * 0.055, self.LONG)  # quieter than this the music does not count

    def fit(self, x, at, gain):
        """Turns a sound up or down until it can be heard as much as it should."""
        if self.music is None or not len(x):
            return gain
        m = x if x.ndim == 1 else x.mean(1)
        hop = count(0.03)
        e = np.add.reduceat(m**2, np.arange(0, len(m), hop))
        w = np.convolve(e, np.ones(10), "full")[9:] if len(e) >= 10 else e
        i = int(np.argmax(w[: count(1.2) // hop])) * hop
        j = int((at + self.t.shift) / FPS * SR) + i
        me = bands(x[i:], self.LONG)
        behind = self.music[max(0, j) : max(0, j) + self.LONG]
        them = np.maximum(bands(behind, self.LONG) if len(behind) else self.floor, self.floor)
        best = np.max(np.where(me > me.max() - 20, me - them + DEAF, -99))
        whole = 10 * math.log10((10 ** ((me + EARS) / 10)).sum() / (10 ** ((them + EARS) / 10)).sum())
        wish = self.STANDS + 20 * math.log10(max(gain, 0.05))
        up = float(np.clip(min(wish - best, wish - 3.0 - whole), -20, 18))  # heard in one band, but never louder than the whole orchestra
        return 10 ** (up / 20)

    def finish(self):
        at = np.array([p[0] for p in self.plan])
        e = np.array([p[3] ** 2 for p in self.plan])
        for k, (a, name, x, gain, pan, send) in enumerate(self.plan):
            near_ = np.abs(at - a) < 3.5
            share = math.sqrt(min(1.0, 1.9 * e[near_].max() / e[near_].sum()))
            g = self.fit(x, a, gain) * share
            self.said.append((a, name, x * g))
            self.t.put(self.row, x, a, g, pan, send)

    def raw(self, name, pitch=1.0, peak=False):
        """The sound with all its layers, as the game would play it. Returns it and the second of its loudest beginning."""
        real, p0, v0 = find(name)
        if not real:
            print("NO SOUND FOR", name)
            return np.zeros(10), 0
        lent = LENT.get(name, (None, {}))[1]
        e = entries[real]
        k = int(self.r.integers(e["takes"]))
        if e["takes"] > 1 and k == self.before.get(real):
            k = (k + 1) % e["takes"]
        self.before[real] = k
        x = piece(real, k).astype(float)
        way = moments(real, e["takes"])[k][0]
        s0 = lent.get("skip", 0)
        if s0:
            x, way = x[int(s0 * SR) :].copy(), max(0, way - s0)
            x[:60] *= np.linspace(0, 1, 60)
        p = p0 * pitch
        y = np.interp(np.arange(0, len(x), p), np.arange(len(x)), x) * v0 * e["play"].get("volume", 1)
        for a in lent.get("also", []):
            z, _ = self.raw(a["name"], a.get("pitch", 1) * pitch)
            z = z * a.get("volume", 1)
            i = int(a.get("at", 0) / pitch * SR)
            if i + len(z) > len(y):
                y = np.concatenate([y, np.zeros(i + len(z) - len(y))])
            y[i : i + len(z)] += z
        return y, way / p

    def __call__(self, name, at, gain=1.0, pitch=1.0, pan=0.0, hit=False, early=0.0, till=None, fade=0.12, send=0.2, cut=None, top=None, row=None):
        """at: picture. hit: its blow lies there, not its beginning. early: seconds of it that are already over when we cut in. till: picture where it ends."""
        x, way = self.raw(name, pitch)
        if hit and way > 0.012:
            at = at - way * FPS
        if early > 0:
            x = x[int(early * SR) :].copy()
            m = min(len(x), count(0.012))
            x[:m] *= np.linspace(0, 1, m)
        if till is not None:
            n = max(10, int((till - at) / FPS * SR))
            if len(x) > n:
                x = x[:n].copy()
                m = min(n, count(fade))
                x[-m:] *= np.linspace(1, 0, m) ** 1.5
        if top:
            x = low(x, top)
        if cut:
            x = high(x, cut)
        self.plan.append((at, name, x, gain, pan, send))

    def loop(self, name, at, till, gain=1.0, pitch=1.0, rise=0.2, fall_=0.3, pan=0.0, send=0.15, swell=None, top=None):
        x, _ = self.raw(name, pitch)
        n = int((till - at) / FPS * SR)
        m = min(len(x) // 4, count(0.15))
        y = x[: len(x) - m].copy()
        y[:m] = y[:m] * np.sqrt(np.linspace(0, 1, m)) + x[-m:] * np.sqrt(np.linspace(1, 0, m))
        y = y[np.arange(n) % len(y)]
        a = curve([(0, 0), (min(rise, n / SR * 0.45), 1), (max(rise, n / SR - fall_), 1), (n / SR, 0)], n / SR)[:n]
        if swell:
            a = a * np.linspace(swell[0], swell[1], len(a))
        y = y[: len(a)] * a
        y = low(y, top) if top else y
        k = len(y) // 2
        gain = self.fit(y[k : k + count(0.6)], at + k / SR * FPS, gain)
        self.said.append((at + k / SR * FPS, name, y[k:] * gain))
        self.t.put(self.row, y, at, gain, pan, send)


SMALL = {"step": 0.3, "knock": 0.35, "tap": 0.3, "tick": 0.0, "page": 0.4, "flap": 0.5, "puff": 0.4, "me.cape": 0.35, "creak": 0.45, "breath": 0.4, "snip": 0.3, "clank": 0.45, "bubbles": 0.4, "drip": 0.4, "chains": 0.5,
         "splash": 0.6, "stomp": 0.7, "whoosh": 0.6, "kite": 0.5, "howl": 0.8, "crumple": 0.5, "jump": 0.0, "land": 0.8, "bite": 0.7, "snap": 0.0, "shards": 0.7, "strike": 0.5, "hit": 0.75, "growl": 0.6, "roar": 0.5}
LOUDER = {"any.boom.big": 0.8, "hit.land.big": 0.8, "barrier.break": 1.25, "earth.crack": 0.7, "bigbell": 0.9}


def game_sounds(tape, music):
    """What the game's own code asks for in every scene."""
    f = Foley(tape, "game", music)
    tape.foley = f
    seen = {}
    for h in MAP["heard"]:
        name, n, early, speed = h["name"], h["n"], h["early"], h["speed"]
        if h["kind"] != "play" or name in ("hush", "hush.long") or h["shot"] in ("hook",) or name.startswith("ground."):
            continue
        if early > 0.36 or (early > 0.12 and name in SMALL):
            continue
        big = name not in SMALL
        g = SMALL.get(name, LOUDER.get(name, 1.0)) * h["volume"]
        if h["shot"].startswith("c_"):
            continue  # the wheel has its own hands
        if g <= 0:
            continue
        last = seen.get(name, [])
        close = [p for p in last if abs(p - n) < (3 if name in SMALL else 2)]
        if len(close) >= (2 if name == "hit" else 1):
            continue
        seen.setdefault(name, []).append(n)
        if early <= 0.05:  # a blow that is a picture or two beside the film's blow moves onto it
            near_ = [b for b in BLOWS if abs(b - n) <= (4 if h["shot"].startswith("f_") else 3)]
            if near_ and name not in SMALL:
                n = min(near_, key=lambda b: abs(b - n))
            early = 0
        slow = max(0.4, min(1.0, speed)) ** 0.6 if speed < 0.8 else 1.0
        end = after_cut(n)
        f(name, n, (0.75 if big else 0.4) * g, slow * h["pitch"], pan=float(tape.r.uniform(-0.25, 0.25)) if not big else 0.0, early=early, till=end + (9 if big else 4), fade=0.28 if big else 0.1, cut=55)


def snaps(f, at, n, gain=0.9):
    """Pictures of ink: paper, snap, splat, snap."""
    for i in range(n):
        f(("paper.cut", "library.snap", "ink.splat", "paper.cut")[i % 4], at + i, gain * (0.9 + 0.1 * i), 0.9 + 0.12 * i, pan=(-0.4, 0.4, 0, -0.2)[i % 4], till=at + n + 5, cut=120)


def air(f, at, sec, first, top, last, peak=0.5, gain=0.6, pan0=-0.8, pan1=0.8, body=0.4):
    """Something passes the camera."""
    x = whoosh(f.r, sec, first, top, last, peak, body=body)
    w = np.linspace(pan0, pan1, len(x)) * 0.5 + 0.5
    x = np.stack([x * np.cos(w * math.pi / 2), x * np.sin(w * math.pi / 2)], 1)
    at = at - peak * sec * FPS
    f.plan.append((at, "air", x, gain, 0, 0.2))


DEVILS = [("deadweight", 1332, "growl", 0.9), ("halfpast", 1350, "strike", 0.9), ("strikethrough", 1362, "draw", 1.0), ("quillflock", 1374, "caw", 1.0), ("bottomwell", 1383, "growl", 0.95),
          ("rimejaw", 1392, "crunch", 1.0), ("snuffwick", 1398, "staff", 1.0), ("blockquote", 1404, "sever", 1.0), ("proofglare", 1410, "blink", 1.0), ("lastword", 1416, "stamp", 1.0)]


def film_sounds(tape, music):
    f = Foley(tape, "film", music)
    tape.foley = f
    r = f.r
    # ── the hook, almost standing still: everything is there, only four times as slow
    f.loop("fire.crackle", 0, 134, 0.5, 0.55, 0.05, 0.1, top=5000)
    f.loop("wind.long", 0, 134, 0.5, 0.6, 0.05, 0.1, swell=(0.6, 1.2))
    for at, g, p, w in ((3, 1.0, 0.4, -0.4), (44, 0.9, 0.36, 0.4), (88, 1.0, 0.42, -0.2)):
        f("duskwyrm.wings", at, g, p, pan=w, send=0.4, top=4200)
    f("duskwyrm.growl", 24, 0.75, 0.5, pan=0.35, send=0.5)
    f("reborn.quill", 14, 0.55, 0.85, send=0.4, till=70)
    for at, w in ((20, -0.7), (52, 0.6), (79, -0.3), (104, 0.5)):
        f("paper.flap", at, 0.5, 0.45, pan=w, send=0.4)
    f("crackbell.fall", 40, 0.9, 0.36, send=0.4, till=134)
    f("any.chain", 70, 0.6, 0.5, pan=-0.4, send=0.5, till=134)
    f("any.bell.big", 0, 0.75, 0.5, send=0.6)
    for at, g in ((96, 0.4), (108, 0.5), (118, 0.6), (125, 0.75), (129, 0.9)):
        f("clock.tick", at, g, 0.7, send=0.5)
    # ── it tears
    f("library.rip", 132, 1.1, 0.9, hit=False, till=150)
    snaps(f, 132, 4, 0.9)
    f("any.crash", 132, 0.9, 0.8, till=165, fade=0.4)
    # ── the wheel of books
    wheel = [136, 143, 149, 154, 159, 163, 167, 171, 174, 177, 180, 183, 186, 189]
    for i, at in enumerate(wheel):
        u = i / 13
        f("book.flip", at, 0.8, 0.9 + 0.5 * u, pan=-0.5 if i % 2 else 0.5, till=at + 9, cut=200)
        f("dial.tick", at, 0.75, 0.8 + 0.6 * u, send=0.15)
        f("me.cape", at, 0.4, 1.0 + 0.4 * u, pan=0.5 if i % 2 else -0.5, till=at + 8, cut=200)
    f("book.open", 192, 1.1, 0.92, send=0.35)
    f("rank.draw", 192, 0.7, 1.0, send=0.4, till=216)
    air(f, 192, 0.7, 300, 5200, 700, 0.35, 0.5)
    # ── spells: the hand goes up, a pull of air; the blow itself is the game's
    for k in range(6):
        cut = 207 + 18 * k
        air(f, cut + 9, 0.42, 260, 6500, 900, 0.72, 0.55, -0.7 if k % 2 else 0.7, 0.7 if k % 2 else -0.7)
        f("hit.big", cut + 9, 0.55, 0.9 + 0.03 * k, till=cut + 22)
    for i in range(6):
        f("hit.land", 207 + 18 * i + 12, 0.5, 0.9 + 0.05 * i, pan=(-1) ** i * 0.4, till=207 + 18 * i + 24)
    # ── the forge
    f("emblem.link", 315, 0.8, 0.9, send=0.3)
    f("emblem.melt", 318, 0.8, 0.95, till=345)
    f("forge.sizzle", 318, 1.15, 0.95, send=0.25, till=350)
    f("emblem.set", 328, 0.9, 0.85, send=0.3)
    f("forge.sizzle", 328, 1.0, 1.08, send=0.25, till=350)
    f("forge.sizzle", 336, 1.0, 0.88, send=0.25, till=360)
    f.loop("forge.heat", 315, 467, 0.55, 0.9, 0.1, 0.02, swell=(0.5, 1.4))
    f("forge.bellows", 346, 1.2, 0.9, hit=True, send=0.25, till=366)
    f("forge.raise", 352, 0.7, 1.0, till=361)
    for i, at in enumerate((360, 372, 384)):
        air(f, at - 1, 0.3, 500, 4200, 300, 0.8, 0.5, 0.5, -0.1)
        f("forge.hit", at, 1.15 + 0.1 * i, 0.95 - 0.06 * i, hit=True, send=0.35, till=at + 26)
        f("forge.hot", at, 0.7, 1.0 - 0.05 * i, hit=True, till=at + 20)
        f("any.clang", at, 0.7, 0.75 - 0.07 * i, hit=True, send=0.4, till=at + 30)
    f("forge.perfect", 384, 0.85, 1.0, send=0.4, till=420)
    f("forge.climb", 395, 1.15, 1.22, send=0.3, till=446)
    f.loop("forge.strain", 395, 467, 0.9, 0.92, 0.3, 0.01, swell=(0.5, 1.5))
    f.loop("forge.boil", 395, 467, 0.6, 0.9, 0.3, 0.01, swell=(0.5, 1.3))
    f("forge.groan", 417, 1.2, 0.85, hit=True, send=0.35)
    f("forge.steam", 427, 1.0, 0.95, hit=True, pan=-0.3)
    f("forge.groan", 438, 1.3, 0.72, hit=True, send=0.35)
    f("forge.steam", 440, 0.8, 1.15, hit=True, pan=0.4)
    for at in (404, 411, 420, 429, 434, 441, 447, 451, 456, 459, 462, 464):
        f("forge.rivet", at, 0.7, float(r.uniform(0.85, 1.2)), pan=float(r.uniform(-0.7, 0.7)))
    for at, p, g in ((443, 1.05, 1.0), (455, 0.85, 1.25), (461, 0.75, 1.0)):
        f("forge.crack", at, g, p, hit=True, send=0.3)
    f("glass.break", 455, 0.6, 0.7)
    # ── silence, then the burst
    f("burst.S", 492, 1.15, 0.92, hit=True, send=0.35)
    f("forge.break", 492, 1.0, 0.8, hit=True)
    f("deadweight.burst", 492, 1.2, 0.9, hit=True, send=0.35)
    f("deadweight.crush.big", 494, 0.9, 0.85, hit=True, send=0.3)
    f("any.crash", 492, 1.0, 0.66, hit=True, send=0.3)
    f("deadweight.crush", 512, 1.0, 0.85, hit=True)
    f("deadweight.roar", 529, 2.2, 0.85, send=0.45, till=556)
    f("deadweight.growl", 508, 1.0, 0.75, send=0.3, till=532)
    f("deadweight.rubble", 496, 0.8, 0.85, till=530)
    # ── ultimates: what the game plays, and more weight on every picture of ink
    for at, name, g, p in ((552, "gatewarden.fist", 1.1, 0.85), (570, "shardtail.prism", 1.0, 0.9), (570, "glass.break", 0.9, 0.8), (582, "water.slam", 1.2, 0.8), (582, "drownlight.flood", 0.8, 0.95),
                           (600, "veilstalker.claw", 1.2, 0.85), (618, "hellmaw.bite", 1.2, 0.85), (624, "fire.boom", 1.2, 0.75), (660, "frost.shatter", 1.25, 0.8), (690, "fire.boom", 1.3, 0.66), (690, "archdrake.flare", 1.0, 0.8),
                           (708, "fire.burst", 0.9, 0.8), (726, "earth.burst", 1.2, 0.72), (744, "earth.burst", 1.3, 0.62), (780, "duskwyrm.claw", 1.2, 0.7), (798, "duskwyrm.claw", 1.1, 0.85)):
        f(name, at, g, p, hit=True, till=after_cut(at) + 12, fade=0.35, send=0.25, cut=50)
        f("ink.splat", at, 0.7, 0.8, till=at + 14, cut=100)
        air(f, at, 0.36, 400, 5200, 260, 0.85, 0.4, float(r.uniform(-0.9, 0.9)), 0.0)
    f("hollowstag.cry", 636, 0.9, 0.9, send=0.6, till=662)
    f.loop("frost.aurora", 632, 662, 0.7, 1.0, 0.1, 0.05, send=0.5)
    f("archdrake.roar", 674, 1.0, 0.9, send=0.35, till=692)
    f("colossus.roar", 713, 0.9, 0.85, send=0.35, till=728)
    f("duskwyrm.dusk", 754, 1.1, 0.8, send=0.5, till=786)
    f("duskwyrm.roar", 781, 1.0, 0.85, send=0.45, till=812)
    # ── six lands: a rush past the camera, the wave, the wall
    walls = ("any.bell", "paper.burst", "fire.boom", "water.splash", "storm.thunder", "frost.shatter")
    for k in range(6):
        c = 806 + 18 * k
        air(f, c + 3, 0.7, 200, 4800, 420, 0.4, 0.65, 0.9 if k % 2 else -0.9, -0.9 if k % 2 else 0.9, body=0.6)
        f("race.wind", c, 0.4, 1.0 + 0.05 * k, till=c + 18, fade=0.1)
        f("hit.big", c + 10, 0.85, 1.0, till=c + 24)
        f("launch", c + 10, 0.6, 0.95, till=c + 24)
        f("barrier.break", c + 16, 1.25, 0.95 + 0.03 * k, hit=True, till=c + 40, send=0.3)
        f(walls[k], c + 16, 0.95, 0.85, hit=True, till=c + 38, send=0.35, cut=60)
    # ── bosses
    f("kilnjaw.roar", 915, 0.9, 0.9, send=0.35, till=934)
    air(f, 929, 0.6, 180, 3600, 200, 0.85, 0.8, -0.8, 0.0, body=0.8)
    for at, name, g, p in ((930, "kilnjaw.spire", 1.1, 0.8), (930, "any.clang", 0.8, 0.5), (948, "tidewright.tide", 1.3, 0.9), (966, "kiteDuke.crash", 1.25, 0.9), (984, "ladyFrostpane.icebreak", 1.2, 0.9), (988, "ladyFrostpane.icebreak", 0.9, 1.15), (1002, "crease.burst", 1.3, 0.85)):
        f(name, at, g, p, hit=True, till=after_cut(at) + 14, fade=0.35, send=0.25, cut=45)
    f("any.horn", 953, 0.6, 0.8, send=0.5, till=966)
    f.loop("frost.aurora", 969, 989, 0.5, 0.9, 0.08, 0.08)
    f("crease.unfold", 991, 0.9, 0.9, till=1004)
    snaps(f, 1009, 2, 0.9)
    # ── speed run
    for i, at in enumerate((1014, 1032, 1050)):
        f("hit.big", at, 0.9, 1.0 + 0.06 * i, till=at + 14)
        f("launch", at, 0.6, 1.0 + 0.06 * i, till=at + 12)
    for i, at in enumerate((1023, 1041, 1050)):
        f("barrier.break", at, 1.25, 1.0 + 0.05 * i, hit=True, till=at + 20, send=0.25)
        air(f, at + 1, 0.42, 300, 6200, 500, 0.5, 0.65, -0.9 if i % 2 else 0.9, 0.9 if i % 2 else -0.9)
    f("race.wind", 1011, 0.7, 1.1, till=1056, fade=0.1)
    # ── training: the bell, and the numbers climb
    f("any.bell.big", 1055, 0.9, 1.0, hit=True, send=0.5, till=1092)
    f("any.bell.big", 1074, 1.1, 1.12, hit=True, send=0.5, till=1100)
    f("train.hit", 1055, 1.0, 1.0, hit=True)
    f("train.hit", 1074, 1.1, 0.9, hit=True)
    climb = [1, 9 / 8, 5 / 4, 3 / 2, 5 / 3, 2, 9 / 4, 5 / 2]
    for i in range(6):
        f("train.pop", 1059 + i * 2.5, 0.75, climb[i], pan=-0.3 + 0.12 * i, send=0.25)
    for i in range(8):
        f("train.pop", 1076 + i * 1.6, 0.85, climb[i] * 1.0, pan=0.3 - 0.1 * i, send=0.25)
    f("aura.full", 1078, 0.7, 1.0, send=0.4, till=1100)
    # ── the pages close to a bud, nothing, golden wings
    for i in range(11):
        u = i / 10
        at = 1090 + 19 * (1 - (1 - u) ** 1.6)
        f("book.flip" if i % 2 else "paper.flap", at, 0.6 + 0.35 * u, 0.8 + 0.6 * u, pan=(0.8 - 0.7 * u) * (-1) ** i, till=1110, cut=150)
    f("any.breath", 1092, 0.9, 0.8, send=0.3, till=1110, fade=0.02)
    f("book.shut", 1108, 1.0, 0.9, hit=True, till=1110, fade=0.01)
    f("reborn.quill", 1116, 1.1, 1.0, hit=True, send=0.4)
    f("burst.S", 1116, 0.7, 1.15, hit=True, send=0.3, till=1140, fade=0.4)
    f("rank.draw", 1116, 0.7, 1.1, send=0.4, till=1140)
    f("devil.wings", 1117, 0.7, 1.35, hit=True, send=0.35, till=1140)
    for i in range(7):
        f("paper.flap", 1117 + i * 2.6, 0.55, 1.0 + 0.05 * i, pan=(-1) ** i * (0.2 + 0.1 * i), send=0.3)
    # ── four clans side by side: every step lands together
    f("stroll.on", 1140, 0.7, 0.9, send=0.5, till=1170)
    for i, at in enumerate((1140, 1152, 1164, 1176)):
        f("stroll.step", at, 1.2, 0.85, hit=True, send=0.4, pan=-0.25 if i % 2 else 0.25)
        f("stroll.step", at + 0.6, 0.9, 0.75, hit=True, send=0.4, pan=0.5 if i % 2 else -0.5)
        f("gatewarden.step", at + 0.3, 0.8, 0.9, hit=True, send=0.35, till=at + 12)
        f("aura.step", at, 0.55, 0.8, hit=True, send=0.4, till=at + 12)
        f("book.flip", at + 6, 0.6, 0.85 + 0.05 * i, pan=0.6 if i % 2 else -0.6, send=0.3)
        f("me.cape", at + 4, 0.55, 0.6, pan=-0.5 if i % 2 else 0.5, send=0.3)
    f("emberHound.growl", 1146, 0.6, 0.9, pan=-0.6, send=0.35, till=1184)
    f("duskwyrm.breath", 1158, 0.6, 0.8, pan=0.6, send=0.35, till=1184)
    f("crackbell.fall", 1168, 0.9, 1.0, send=0.3, till=1188)
    # ── the bell lands
    air(f, 1187, 0.5, 200, 2600, 120, 0.9, 0.9, 0.0, 0.0, body=0.9)
    f("crackbell.bell.big", 1188, 1.2, 0.85, hit=True, send=0.5, till=1234)
    f("any.crash", 1188, 1.0, 0.6, hit=True, send=0.3)
    f("earth.burst", 1188, 0.9, 0.7, hit=True)
    f("duskwyrm.growl", 1194, 1.2, 0.85, send=0.4, till=1219)
    f("storm.static", 1198, 0.5, 0.9, till=1219)
    for at, g, p in ((1218, 1.2, 0.75), (1230, 1.3, 0.62)):
        f("duskwyrm.claw", at, g, p, hit=True, send=0.3)
        f("storm.zap", at, 1.0, p + 0.1, hit=True, send=0.3)
        f("storm.thunder", at, 1.0, p, hit=True, send=0.4)
        f("any.clang", at, 0.8, p * 0.7, hit=True, send=0.4)
    f("glass.break", 1230, 0.7, 0.6, hit=True)
    snaps(f, 1232, 4, 1.0)
    # ── the devil heard you: mouths without words
    f("lastword.whisper", 1262, 2.2, 0.85, pan=-0.6, send=0.9)
    f("lastword.whisper", 1279, 2.0, 1.0, pan=0.7, send=0.9)
    f("lastword.whisper", 1298, 2.2, 0.72, pan=-0.1, send=0.9)
    f("devil.doom", 1272, 0.6, 0.7, send=0.7, till=1334)
    f("any.breath", 1318, 0.9, 0.7, send=0.5, till=1332)
    for i, (who, at, word, p) in enumerate(DEVILS):
        end = DEVILS[i + 1][1] if i < 9 else 1422
        f("ultimate.eye", at, 0.42 + 0.02 * i, 0.8 + 0.07 * i, send=0.4, till=end + 6, cut=90)
        f("proofglare.blink", at, 0.7, 0.8 + 0.05 * i, hit=True, send=0.3, till=end + 4)
        f(f"{who}.{word}", at, 1.15, p, hit=word not in ("growl", "draw"), send=0.35, till=end + 8, fade=0.2, pan=(-1) ** i * 0.25, cut=60)
    # all ten look at you, all ten answer
    for i, (who, *_ ) in enumerate(DEVILS):
        f(f"{who}.cry", 1422, 0.5, 0.9, pan=-0.9 + 0.2 * i, send=0.4, till=1444, fade=0.01)
        f(f"{who}.roar", 1423, 0.36, 0.85, pan=0.9 - 0.2 * i, send=0.4, till=1444, fade=0.01)
    f("lastword.scream", 1422, 0.6, 0.85, send=0.4, till=1444, fade=0.01)
    f("any.breath", 1448, 1.2, 0.75, till=1453)
    # ── the fight before the castle
    f("deadweight.laugh", 1452, 1.4, 0.88, send=0.35, till=1478)
    f("deadweight.growl", 1456, 0.9, 0.7, send=0.3, till=1478)
    f("devil.wings", 1476, 1.1, 0.85, hit=True, send=0.35)
    f("devil.wingbeat", 1476, 1.1, 0.7, hit=True, send=0.3)
    f("devil.wingbeat", 1492, 1.0, 0.75, hit=True, send=0.3)
    f("deadweight.burst", 1476, 1.0, 0.9, hit=True, till=1512)
    f("deadweight.roar", 1481, 1.35, 0.9, send=0.45, till=1512)
    snaps(f, 1509, 3, 1.0)
    f("deadweight.crush.big", 1512, 1.3, 0.95, hit=True, send=0.35)
    f("any.crash", 1512, 0.9, 0.7, hit=True)
    f("storm.thunder", 1512, 0.9, 0.7, hit=True, send=0.4)
    f("earth.burst", 1530, 1.2, 0.65, hit=True, send=0.3)
    f("glass.break", 1530, 0.8, 0.8, hit=True, pan=-0.5)
    f("glass.break", 1532, 0.6, 0.95, hit=True, pan=0.6)
    f("deadweight.rubble", 1532, 1.0, 0.85, till=1562)
    f("deadweight.orb", 1544, 0.9, 1.6, send=0.25, till=1590, fade=0.01)
    f.loop("storm.static", 1544, 1590, 0.7, 0.85, 0.2, 0.01, swell=(0.5, 1.5))
    f("deadweight.growl", 1546, 1.0, 0.8, send=0.3, till=1590)
    f("deadweight.roar", 1564, 1.1, 0.95, send=0.4, till=1590, fade=0.01)
    for at in (1552, 1559, 1565, 1570, 1575, 1579, 1582, 1585, 1587):
        f("earth.crack", at, 0.5 + (at - 1552) / 90, float(r.uniform(0.8, 1.2)), pan=float(r.uniform(-0.6, 0.6)), till=1590, fade=0.01)
    snaps(f, 1589, 2, 1.1)
    # ── the name
    f("any.bell.big", 1596, 1.0, 0.5, hit=True, send=0.6)
    f("lastword.stamp", 1596, 1.2, 0.6, hit=True, send=0.4)
    f("any.crash", 1596, 1.0, 0.55, hit=True, send=0.4)
    f("storm.thunder", 1598, 0.9, 0.55, send=0.5)
    f("deadweight.rubble", 1599, 0.7, 0.7, till=1647, fade=0.8)
    f("library.star", 1610, 0.8, 0.9, send=0.6)
    f("forge.star", 1610, 0.8, 0.8, send=0.6)
    f("forge.hot", 1610, 0.8, 0.9, send=0.4)
    f("forge.hit", 1610, 1.3, 0.9, hit=True, send=0.6)
    f("any.clang", 1610, 0.9, 0.9, hit=True, send=0.6)
    f("ultimate.eye", 1656, 0.9, 0.6, send=0.5, cut=60)
    f("proofglare.open", 1654, 1.0, 0.7, send=0.4)
    f("deadweight.growl", 1657, 1.0, 0.62, send=0.4, till=1681)
    # ── through the eye into the name
    f("lastword.stamp", 1680, 1.2, 0.7, hit=True, send=0.4)
    f("any.crash", 1680, 1.0, 0.6, hit=True, send=0.4)
    f("storm.thunder", 1681, 0.8, 0.6, send=0.5)
    f("library.star", 1704, 1.0, 1.0, hit=True, send=0.5)
    f("ui.tick", 1704, 1.0, 1.0, hit=True)
    f("win.captain", 1728, 0.9, 1.0, send=0.5, till=1764)
    f("forge.hit", 1728, 1.2, 0.8, hit=True, send=0.5)


def lens():
    """Where the camera zooms: from the cut list, or measured out of the camera plans of all shots."""
    told = [c for c in LIST if c.get("kind") == "zoom"]
    if told:
        return [(c["n"], c["end"], c.get("way", "out"), 1.0) for c in told]
    found, plans = [], os.path.join(os.path.dirname(os.environ.get("CUTMAP", "/root/trailer/cutmap.json")), "specs")
    later = lambda n: n if RAW["frames"] != 1608 or n < 1089 else n + 66 if n < 1170 else n + 72
    for seg in RAW["segs"]:
        path = f"{plans}/{seg['shot']}.json"
        if seg["ink"] or not os.path.exists(path) or 1089 <= seg["at"] < 1118:
            continue
        keys = json.load(open(path)).get("cam", {}).get("keys") or []
        if len(keys) < 2 or "f" not in keys[0]:
            continue
        kn, kf = [k["n"] for k in keys], [k.get("f", 50) for k in keys]
        w = np.log2(np.tan(np.radians(np.interp(seg["f"], kn, kf)) / 2))
        a = 0
        while a < len(w) - 1:
            up = np.sign(w[a + 1] - w[a])
            b = a + 1
            while b < len(w) - 1 and np.sign(w[b + 1] - w[b]) == up:
                b += 1
            if abs(w[b] - w[a]) > 0.22 and b - a >= 5:
                found.append((later(seg["at"] + a), later(seg["at"] + a) + b - a, "out" if up > 0 else "in", float(min(1.3, 0.6 + abs(w[b] - w[a])))))
            a = b
    return found


def zooms(tape, music):
    f = Foley(tape, "film", music)
    marks = lens() + [(104, 132, "out", 1.2)] + [(1657, 1680, "in", 1.3)] * (not any(1650 < z[0] < 1680 for z in lens()))
    for a, b, way, strong in marks:
        sec = max(0.28, (b - a) / FPS)
        slow = 0.3 if a < 132 else 0.6 if 1089 <= a < 1187 or sec > 1.2 else 1.0
        x = zoom(f.r, sec, way, 1.0, slow)
        f.plan.append((a, "zoom", x, 1.25 * strong, 0, 0.25))
    print("zooms:", " ".join(f"{a}-{b}{'<' if w == 'out' else '>'}" for a, b, w, _ in marks))
    # special transitions of the cut list
    for c in LIST:
        if c.get("kind") == "move":
            air(f, c["n"], 0.6, 200, 5200, 400, 0.5, 1.0, -0.9, 0.9, body=0.6)
    # a blow nobody has sounded yet still gets one
    known = [p[0] for p in tape.foley.plan]
    for n in BLOWS:
        if not any(abs(n - k) < 5 for k in known):
            f("hit.big", n, 1.0, 0.9, hit=True)
            f("hit.land.big", n, 0.9, 0.9, hit=True)
            print("new blow at", n)
    f.finish()


def tapes(music=None):
    a = Tape(MAP["frames"], 7)
    game_sounds(a, music)
    a.foley.finish()
    b = Tape(MAP["frames"], 11)
    film_sounds(b, music)
    zooms(b, music)
    b.foley.finish()
    return [a, b]
