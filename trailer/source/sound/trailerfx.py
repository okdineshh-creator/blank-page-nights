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
        j = int(at / FPS * SR) + i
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
        if h["kind"] != "play" or name in ("hush", "hush.long") or h["shot"] in ("hook", "forge") or name.startswith("ground."):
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


DEVILS = [("deadweight", 972, "growl", 0.9), ("halfpast", 990, "strike", 0.9), ("strikethrough", 1002, "draw", 1.0), ("quillflock", 1014, "caw", 1.0), ("bottomwell", 1023, "growl", 0.95),
          ("rimejaw", 1032, "crunch", 1.0), ("snuffwick", 1038, "staff", 1.0), ("blockquote", 1041, "sever", 1.0), ("proofglare", 1044, "blink", 1.0), ("lastword", 1047, "stamp", 1.0)]


def film_sounds(tape, music):
    f = Foley(tape, "film", music)
    tape.foley = f
    r = f.r
    # ── the hook, almost standing still: everything is there, only four times as slow
    f.loop("fire.crackle", 0, 110, 0.5, 0.55, 0.05, 0.1, top=5000)
    f.loop("wind.long", 0, 110, 0.5, 0.6, 0.05, 0.1, swell=(0.6, 1.2))
    for at, g, p, w in ((3, 1.0, 0.4, -0.4), (38, 0.9, 0.36, 0.4), (73, 1.0, 0.42, -0.2)):
        f("duskwyrm.wings", at, g, p, pan=w, send=0.4, top=4200)
    f("duskwyrm.growl", 22, 0.75, 0.5, pan=0.35, send=0.5)
    f("reborn.quill", 8, 0.6, 0.85, send=0.4, till=60)
    for at, w in ((16, -0.7), (42, 0.6), (64, -0.3), (84, 0.5)):
        f("paper.flap", at, 0.5, 0.45, pan=w, send=0.4)
    f("crackbell.fall", 30, 0.9, 0.42, send=0.4, till=110)
    f("any.chain", 58, 0.6, 0.5, pan=-0.4, send=0.5, till=110)
    f("any.bell.big", 0, 0.75, 0.5, send=0.6)
    for at, g in ((76, 0.4), (86, 0.5), (95, 0.6), (101, 0.75), (105, 0.9)):
        f("clock.tick", at, g, 0.7, send=0.5)
    snaps(f, 108, 4, 0.9)
    f("any.crash", 108, 0.9, 0.8, till=140, fade=0.4)
    # ── six books
    for i, at in enumerate((112, 119, 125, 130, 135)):
        u = i / 4
        f("book.flip", at, 0.85, 0.9 + 0.5 * u, pan=-0.5 if i % 2 else 0.5, till=at + 9, cut=200)
        f("dial.tick", at, 0.75, 0.8 + 0.6 * u, send=0.15)
        f("me.cape", at, 0.4, 1.0 + 0.4 * u, pan=0.5 if i % 2 else -0.5, till=at + 8, cut=200)
    f("book.open", 139, 1.1, 0.92, send=0.35)
    f("rank.draw", 139, 0.7, 1.0, send=0.4, till=160)
    # ── four spells: the hand pulls the air in, the element strikes
    for k, (at, a, b, p) in enumerate(((168, "fire.burst", "fire.boom", 0.85), (186, "wind.burst", "storm.burst", 0.8), (204, "storm.zap", "storm.thunder", 0.9), (222, "paper.burst", "paper.cut", 0.85))):
        air(f, at, 0.42, 260, 6500, 900, 0.72, 0.5, -0.7 if k % 2 else 0.7, 0.7 if k % 2 else -0.7)
        f(a, at, 1.15, p, hit=True, till=at + 24, send=0.25)
        f(b, at, 0.9, p, hit=True, till=at + 22, send=0.3)
        f("hit.big", at, 0.7, 0.9 + 0.03 * k, till=at + 16)
        f("hit.land", at + 3, 0.5, 0.9 + 0.05 * k, pan=(-1) ** k * 0.4, till=at + 14)
    # ── the forge
    f("emblem.link", 231, 0.8, 0.9, send=0.3)
    for at, g, p in ((234, 1.15, 0.95), (244, 1.0, 1.08), (252, 1.0, 0.88)):
        f("forge.sizzle", at, g, p, send=0.25, till=at + 28)
        f("emblem.set" if at > 240 else "emblem.melt", at, 0.85, 0.9, send=0.3, till=at + 26)
    f.loop("forge.heat", 231, 359, 0.55, 0.9, 0.1, 0.02, swell=(0.5, 1.4))
    f("forge.bellows", 262, 1.3, 0.9, hit=True, send=0.25, till=280)
    f("forge.raise", 268, 0.7, 1.0, till=277)
    for i, at in enumerate((276, 288)):
        air(f, at - 1, 0.3, 500, 4200, 300, 0.8, 0.5, 0.5, -0.1)
        f("forge.hit", at, 1.2 + 0.15 * i, 0.93 - 0.08 * i, hit=True, send=0.35, till=at + 26)
        f("forge.hot", at, 0.7, 1.0 - 0.05 * i, hit=True, till=at + 20)
        f("any.clang", at, 0.75, 0.72 - 0.08 * i, hit=True, send=0.4, till=at + 30)
    f("forge.perfect", 288, 0.85, 1.0, send=0.4, till=322)
    f("forge.climb", 299, 1.15, 1.3, send=0.3, till=345)
    f.loop("forge.strain", 299, 359, 0.9, 0.92, 0.3, 0.01, swell=(0.5, 1.5))
    f.loop("forge.boil", 299, 359, 0.6, 0.9, 0.3, 0.01, swell=(0.5, 1.3))
    f("forge.groan", 312, 1.2, 0.85, hit=True, send=0.35)
    f("forge.steam", 323, 1.1, 0.95, hit=True, pan=-0.3)
    f("forge.groan", 330, 1.3, 0.72, hit=True, send=0.35)
    for at in (306, 314, 320, 327, 333, 339, 343, 349, 352, 355, 357):
        f("forge.rivet", at, 0.7, float(r.uniform(0.85, 1.2)), pan=float(r.uniform(-0.7, 0.7)))
    for at, p, g in ((335, 1.05, 1.0), (347, 0.85, 1.25), (353, 0.75, 1.0)):
        f("forge.crack", at, g, p, hit=True, send=0.3)
    f("glass.break", 347, 0.6, 0.7)
    # ── the burst, and what comes out of it
    f("burst.S", 384, 1.15, 0.92, hit=True, send=0.35)
    f("forge.break", 384, 1.0, 0.8, hit=True)
    f("any.crash", 384, 1.0, 0.66, hit=True, send=0.3)
    f("barrier.crack", 387, 1.2, 0.7, hit=True, send=0.35)
    f("deadweight.tear", 388, 0.9, 1.0, send=0.35, till=408)
    for at, p in ((396, 0.95), (402, 0.8)):
        f("deadweight.claw", at, 1.3, p, hit=True, send=0.3, till=at + 16)
        f("earth.crack", at, 0.9, p, hit=True, send=0.3)
        f("paper.cut", at, 0.7, 0.6, hit=True, pan=0.4 if at > 400 else -0.4)
    f("deadweight.rubble", 397, 0.8, 0.9, till=410)
    f("ultimate.eye", 411, 1.1, 0.6, hit=True, send=0.6, till=421)
    f("proofglare.blink", 411, 0.9, 0.6, hit=True, send=0.4)
    f("any.boom", 411, 1.3, 0.8, hit=True, send=0.4)
    f("deadweight.growl", 408, 1.5, 0.7, send=0.4, till=420, fade=0.02)
    f("deadweight.burst", 420, 1.35, 0.9, hit=True, send=0.35, till=440)
    f("barrier.break", 420, 1.1, 0.8, hit=True, send=0.3)
    f("earth.burst", 420, 1.0, 0.7, hit=True)
    for i in range(6):
        f("deadweight.pebble", 422 + i * 2.2, 0.6, float(r.uniform(0.8, 1.2)), pan=float(r.uniform(-0.9, 0.9)))
    f("deadweight.crush.big", 432, 1.2, 0.95, hit=True, send=0.35)
    f("devil.wings", 432, 1.2, 0.85, hit=True, send=0.35)
    f("deadweight.roar", 437, 2.4, 0.86, send=0.5, till=466)
    f("devil.doom", 438, 0.7, 0.9, hit=True, send=0.4, till=466)
    # ── ultimates
    f("hollowstag.cry", 517, 0.9, 0.9, send=0.6, till=541)
    f.loop("frost.aurora", 514, 541, 0.7, 1.0, 0.1, 0.05, send=0.5)
    f("archdrake.roar", 476, 1.0, 0.9, send=0.35, till=493)
    f("colossus.roar", 552, 1.1, 0.85, send=0.35, till=566)
    f("colossus.grind", 552, 0.8, 0.85, till=564)
    for at, name, g, p in ((462, "water.slam", 1.2, 0.8), (462, "drownlight.flood", 0.8, 0.95), (492, "fire.boom", 1.3, 0.66), (492, "archdrake.flare", 1.0, 0.8), (510, "fire.burst", 0.9, 0.8), (540, "frost.shatter", 1.25, 0.8), (540, "glass.break", 0.9, 0.7),
                           (564, "earth.burst", 1.2, 0.72), (564, "colossus.fist", 1.0, 0.85), (582, "earth.burst", 1.3, 0.62), (582, "any.slam", 1.0, 0.7)):
        f(name, at, g, p, hit=True, till=after_cut(at) + 12, fade=0.35, send=0.25, cut=50)
        f("ink.splat", at, 0.7, 0.8, till=at + 14, cut=100)
        air(f, at, 0.36, 400, 5200, 260, 0.85, 0.4, float(r.uniform(-0.9, 0.9)), 0.0)
    # ── three lands, the wave, the wall
    for k, (c, own, p) in enumerate(((590, "paper.burst", 0.85), (608, "wind.burst", 0.9), (626, "frost.shatter", 0.9))):
        f("race.wind", c, 0.5, 1.0 + 0.06 * k, till=c + 18, fade=0.1)
        f("hit.big", c + 10, 0.9, 1.0 + 0.04 * k, till=c + 24)
        f("launch", c + 10, 0.6, 0.95, till=c + 24)
        f("barrier.break", c + 16, 1.25, 0.95 + 0.04 * k, hit=True, till=c + 40, send=0.3)
        f(own, c + 16, 0.95, p, hit=True, till=c + 38, send=0.35, cut=60)
    f("race.wind", 644, 0.7, 1.1, till=662, fade=0.1)
    f("hit.big", 648, 0.95, 1.1, till=662)
    f("launch", 648, 0.6, 1.05, till=662)
    f("barrier.break", 660, 1.25, 1.08, hit=True, till=680, send=0.25)
    # ── three bosses
    f("kilnjaw.roar", 663, 1.0, 0.9, send=0.35, till=681)
    air(f, 677, 0.6, 180, 3600, 200, 0.85, 0.8, -0.8, 0.0, body=0.8)
    for at, name, g, p in ((678, "kilnjaw.spire", 1.2, 0.8), (678, "any.clang", 0.8, 0.5), (696, "ladyFrostpane.icebreak", 1.25, 0.9), (714, "kiteDuke.crash", 1.3, 0.9)):
        f(name, at, g, p, hit=True, till=at + 20, fade=0.35, send=0.25, cut=45)
    f.loop("frost.aurora", 681, 700, 0.6, 0.9, 0.08, 0.08)
    f("kiteDuke.fall", 702, 0.8, 1.0, till=715)
    # ── training: the bell, and the numbers climb
    f("any.bell.big", 719, 0.9, 1.0, hit=True, send=0.5, till=756)
    f("any.bell.big", 738, 1.1, 1.12, hit=True, send=0.5, till=764)
    f("train.hit", 719, 1.0, 1.0, hit=True)
    f("train.hit", 738, 1.1, 0.9, hit=True)
    climb = [1, 9 / 8, 5 / 4, 3 / 2, 5 / 3, 2, 9 / 4, 5 / 2]
    for i in range(6):
        f("train.pop", 723 + i * 2.5, 0.75, climb[i], pan=-0.3 + 0.12 * i, send=0.25)
    for i in range(8):
        f("train.pop", 740 + i * 1.6, 0.85, climb[i] * 1.0, pan=0.3 - 0.1 * i, send=0.25)
    f("aura.full", 742, 0.7, 1.0, send=0.4, till=764)
    # ── the pages close to a bud, nothing, golden wings
    for i in range(11):
        u = i / 10
        at = 754 + 19 * (1 - (1 - u) ** 1.6)
        f("book.flip" if i % 2 else "paper.flap", at, 0.6 + 0.35 * u, 0.8 + 0.6 * u, pan=(0.8 - 0.7 * u) * (-1) ** i, till=774, cut=150)
    f("any.breath", 756, 0.9, 0.8, send=0.3, till=774, fade=0.02)
    f("book.shut", 772, 1.0, 0.9, hit=True, till=774, fade=0.01)
    f("reborn.quill", 780, 1.1, 1.0, hit=True, send=0.4)
    f("burst.S", 780, 0.7, 1.15, hit=True, send=0.3, till=804, fade=0.4)
    f("rank.draw", 780, 0.7, 1.1, send=0.4, till=804)
    f("devil.wings", 781, 0.7, 1.35, hit=True, send=0.35, till=804)
    for i in range(7):
        f("paper.flap", 781 + i * 2.6, 0.55, 1.0 + 0.05 * i, pan=(-1) ** i * (0.2 + 0.1 * i), send=0.3)
    # ── four clans side by side: every step lands together
    f("stroll.on", 804, 0.7, 0.9, send=0.5, till=834)
    for i, at in enumerate((804, 816, 828, 840)):
        f("stroll.step", at, 1.2, 0.85, hit=True, send=0.4, pan=-0.25 if i % 2 else 0.25)
        f("stroll.step", at + 0.6, 0.9, 0.75, hit=True, send=0.4, pan=0.5 if i % 2 else -0.5)
        f("gatewarden.step", at + 0.3, 0.8, 0.9, hit=True, send=0.35, till=at + 12)
        f("aura.step", at, 0.55, 0.8, hit=True, send=0.4, till=at + 12)
        f("book.flip", at + 6, 0.6, 0.85 + 0.05 * i, pan=0.6 if i % 2 else -0.6, send=0.3)
        f("me.cape", at + 4, 0.55, 0.6, pan=-0.5 if i % 2 else 0.5, send=0.3)
    f("emberHound.growl", 810, 0.6, 0.9, pan=-0.6, send=0.35, till=848)
    f("duskwyrm.breath", 822, 0.6, 0.8, pan=0.6, send=0.35, till=848)
    f("crackbell.fall", 832, 0.9, 1.0, send=0.3, till=852)
    # ── the bell lands
    air(f, 851, 0.5, 200, 2600, 120, 0.9, 0.9, 0.0, 0.0, body=0.9)
    f("crackbell.bell.big", 852, 1.2, 0.85, hit=True, send=0.5, till=898)
    f("any.crash", 852, 1.0, 0.6, hit=True, send=0.3)
    f("earth.burst", 852, 0.9, 0.7, hit=True)
    f("duskwyrm.growl", 858, 1.2, 0.85, send=0.4, till=883)
    f("storm.static", 862, 0.5, 0.9, till=883)
    for at, g, p in ((882, 1.2, 0.75), (894, 1.3, 0.62)):
        f("duskwyrm.claw", at, g, p, hit=True, send=0.3)
        f("storm.zap", at, 1.0, p + 0.1, hit=True, send=0.3)
        f("storm.thunder", at, 1.0, p, hit=True, send=0.4)
        f("any.clang", at, 0.8, p * 0.7, hit=True, send=0.4)
    f("glass.break", 894, 0.7, 0.6, hit=True)
    snaps(f, 896, 4, 1.0)
    # ── the devil heard you: mouths without words
    f("lastword.whisper", 913, 2.2, 0.85, pan=-0.6, send=0.9, till=972)
    f("lastword.whisper", 928, 2.0, 1.0, pan=0.7, send=0.9, till=972)
    f("lastword.whisper", 944, 2.2, 0.72, pan=-0.1, send=0.9, till=972)
    f("devil.doom", 924, 0.6, 0.7, send=0.7, till=974)
    f("any.breath", 958, 0.9, 0.7, send=0.5, till=972)
    for i, (who, at, word, p) in enumerate(DEVILS):
        end = DEVILS[i + 1][1] if i < 9 else 1050
        f("ultimate.eye", at, 0.42 + 0.02 * i, 0.8 + 0.07 * i, send=0.4, till=end + 6, cut=90)
        f("proofglare.blink", at, 0.7, 0.8 + 0.05 * i, hit=True, send=0.3, till=end + 4)
        f(f"{who}.{word}", at, 1.15, p, hit=word not in ("growl", "draw"), send=0.35, till=end + 8, fade=0.2, pan=(-1) ** i * 0.25, cut=60)
    # all ten look at you, all ten answer
    for i, (who, *_ ) in enumerate(DEVILS):
        f(f"{who}.cry", 1050, 0.5, 0.9, pan=-0.9 + 0.2 * i, send=0.4, till=1072, fade=0.01)
        f(f"{who}.roar", 1051, 0.36, 0.85, pan=0.9 - 0.2 * i, send=0.4, till=1072, fade=0.01)
    f("lastword.scream", 1050, 0.6, 0.85, send=0.4, till=1072, fade=0.01)
    f("any.breath", 1076, 1.2, 0.75, till=1081)
    # ── the fight before the castle
    f("deadweight.laugh", 1080, 1.4, 0.88, send=0.35, till=1106)
    f("deadweight.growl", 1084, 0.9, 0.7, send=0.3, till=1106)
    f("devil.wings", 1104, 1.1, 0.85, hit=True, send=0.35)
    f("devil.wingbeat", 1104, 1.1, 0.7, hit=True, send=0.3)
    f("devil.wingbeat", 1120, 1.0, 0.75, hit=True, send=0.3)
    f("deadweight.burst", 1104, 1.0, 0.9, hit=True, till=1140)
    f("deadweight.roar", 1109, 1.35, 0.9, send=0.45, till=1140)
    snaps(f, 1137, 3, 1.0)
    f("deadweight.crush.big", 1140, 1.3, 0.95, hit=True, send=0.35)
    f("any.crash", 1140, 0.9, 0.7, hit=True)
    f("storm.thunder", 1140, 0.9, 0.7, hit=True, send=0.4)
    f("earth.burst", 1158, 1.2, 0.65, hit=True, send=0.3)
    f("glass.break", 1158, 0.8, 0.8, hit=True, pan=-0.5)
    f("glass.break", 1160, 0.6, 0.95, hit=True, pan=0.6)
    f("deadweight.rubble", 1160, 1.0, 0.85, till=1190)
    f("deadweight.orb", 1172, 0.9, 1.6, send=0.25, till=1218, fade=0.01)
    f.loop("storm.static", 1172, 1218, 0.7, 0.85, 0.2, 0.01, swell=(0.5, 1.5))
    f("deadweight.growl", 1174, 1.0, 0.8, send=0.3, till=1218)
    f("deadweight.roar", 1192, 1.1, 0.95, send=0.4, till=1218, fade=0.01)
    for at in (1180, 1187, 1193, 1198, 1203, 1207, 1210, 1213, 1215):
        f("earth.crack", at, 0.5 + (at - 1180) / 90, float(r.uniform(0.8, 1.2)), pan=float(r.uniform(-0.6, 0.6)), till=1218, fade=0.01)
    snaps(f, 1217, 2, 1.1)
    # ── the name
    f("any.bell.big", 1224, 1.0, 0.5, hit=True, send=0.6)
    f("lastword.stamp", 1224, 1.2, 0.6, hit=True, send=0.4)
    f("any.crash", 1224, 1.0, 0.55, hit=True, send=0.4)
    f("storm.thunder", 1226, 0.9, 0.55, send=0.5)
    f("deadweight.rubble", 1227, 0.7, 0.7, till=1275, fade=0.8)
    f("library.star", 1238, 0.8, 0.9, send=0.6)
    f("forge.star", 1238, 0.8, 0.8, send=0.6)
    f("forge.hot", 1238, 0.8, 0.9, send=0.4)
    f("forge.hit", 1238, 1.3, 0.9, hit=True, send=0.6)
    f("any.clang", 1238, 0.9, 0.9, hit=True, send=0.6)
    f("ultimate.eye", 1284, 0.9, 0.6, send=0.5, cut=60)
    f("proofglare.open", 1282, 1.0, 0.7, send=0.4)
    f("deadweight.growl", 1285, 1.0, 0.62, send=0.4, till=1309)
    # ── through the eye into the name
    f("lastword.stamp", 1308, 1.2, 0.7, hit=True, send=0.4)
    f("any.crash", 1308, 1.0, 0.6, hit=True, send=0.4)
    f("storm.thunder", 1309, 0.8, 0.6, send=0.5)
    f("library.star", 1332, 1.0, 1.0, hit=True, send=0.5)
    f("ui.tick", 1332, 1.0, 1.0, hit=True)
    f("win.captain", 1356, 0.9, 1.0, send=0.5, till=1392)
    f("forge.hit", 1356, 1.2, 0.8, hit=True, send=0.5)


def lens():
    return [(c["n"], c["end"], c.get("way", "out")) for c in LIST if c.get("kind") == "zoom"]


def round_(x, turns, start=0.0):
    """The sound runs around the head."""
    x = x if x.ndim == 1 else x.mean(1)
    w = np.sin(np.linspace(0, turns * TAU, len(x)) + start) * 0.5 + 0.5
    return np.stack([x * np.cos(w * math.pi / 2), x * np.sin(w * math.pi / 2)], 1) * 1.2


def moves(f):
    """Every transition of the film has its own sound. They are found by the words of the cut list, so they move with it."""
    r = f.r
    n_ = 0
    for c in LIST:
        if c.get("kind") != "move":
            continue
        a, b, cut, w = c["n"], c["end"], c.get("cut", c["n"]), c["what"]
        sec = (b - a) / FPS
        n_ += 1
        if "torn in two" in w:
            f("library.rip", a, 1.4, 0.9, till=b + 8)
            f("paper.cut", cut, 1.0, 0.6, hit=True, pan=-0.5)
            f("paper.cut", cut + 1, 1.0, 0.75, hit=True, pan=0.5)
        elif "falls into the book" in w:
            for i in range(8):
                f("book.flip", a + i * (cut - a) / 8, 0.6 + 0.07 * i, 0.9 + 0.09 * i, pan=(-1) ** i * (0.9 - 0.11 * i), till=cut + 2, cut=150)
            f("any.boom", cut, 0.9, 0.8, hit=True, send=0.3)
        elif "heat haze" in w:
            f("fire.crackle", a, 1.1, 1.3, till=b + 4)
            f.plan.append((a, "haze", round_(zoom(r, sec, "in", 1, 0.8), 0.5, -1.2), 1.0, 0, 0.2))
            f("fire.burst", cut, 0.9, 1.1, hit=True, till=b + 8)
        elif "whirlwind twists" in w:
            x = whoosh(r, sec + 0.25, 300, 5200, 500, 0.55, body=0.5)
            f.plan.append((a, "whirl", round_(x, 3), 1.4, 0, 0.25))
            f("storm.howl", a, 0.7, 1.3, till=b + 6)
        elif "lightning splits" in w:
            f("storm.zap", cut, 1.5, 1.1, hit=True, send=0.3)
            f("storm.thunder", cut, 1.0, 1.0, hit=True, send=0.4, till=b + 14)
            f("glass.break", cut, 0.6, 1.2, hit=True)
        elif "burns away" in w:
            f("fire.crackle", a, 1.4, 1.1, till=b + 4)
            f("any.crumple", a + 2, 1.0, 0.9, till=b + 4)
            f("forge.sizzle", cut - 3, 0.8, 1.3, till=b + 6)
        elif "shock wave" in w:
            f.plan.append((a, "shock", zoom(r, sec + 0.2, "out", 1, 0.8), 1.7, 0, 0.35))
            f("boss.wave", a, 1.2, 0.9, hit=True, send=0.3)
            f("any.boom.big", a, 1.0, 0.8, hit=True, send=0.3)
        elif "water runs" in w:
            f("water.splash", a, 1.2, 0.8, till=b + 6, top=3500)
            f("any.bubble", cut - 2, 0.8, 0.9, till=b + 10)
            f("water.trickle", cut, 1.0, 1.1, till=b + 12)
        elif "frost grows" in w:
            f("forge.steam", a, 0.7, 1.3, till=cut)
            for i in range(9):
                f("frost.crack", a + i * (b - a) / 9, 0.5 + 0.06 * i, 0.9 + 0.09 * i, pan=(-1) ** i * 0.7, till=b + 6)
            f("frost.grow", a, 1.3, 1.2, till=b + 6)
        elif "bursts into shards" in w:
            f("frost.shatter", cut, 1.3, 1.0, hit=True, send=0.3)
            f("glass.break", cut + 1, 1.0, 0.9, pan=-0.8)
            f("glass.break", cut + 3, 1.0, 1.1, pan=0.8)
            air(f, cut + 3, 0.4, 500, 7500, 900, 0.5, 0.9, 0.0, 0.0)
        elif "into the sky" in w:
            f.plan.append((a, "sky", zoom(r, (cut - a) / FPS + 0.12, "in", 1, 1.0), 1.5, 0, 0.3))
            air(f, cut + 2, 0.5, 6500, 900, 220, 0.2, 1.1, 0.7, -0.5, body=0.7)
        elif "barrier" in w:
            air(f, cut, 0.34, 260, 7000, 380, 0.5, 1.3, -0.9 if n_ % 2 else 0.9, 0.9 if n_ % 2 else -0.9, body=0.6)
            f("barrier.hit", cut - 2, 0.7, 1.2, pan=0.3)
        elif "whip pan" in w:
            air(f, cut, 0.27, 500, 8500, 500, 0.5, 1.6, -1, 1, body=0.2)
        elif "through the hammer" in w:
            f("any.bell", cut, 1.0, 0.5, hit=True, send=0.5, till=b + 16)
            f("any.clang", cut - 2, 1.0, 0.7, hit=True, send=0.4)
        elif "blades" in w:
            for i in range(5):
                f("strikethrough.slash", a + 1 + i * 1.8, 1.0, 1.0 + 0.1 * i, hit=True, pan=(-0.8, 0.6, -0.3, 0.8, 0.0)[i], till=b + 6)
                f("paper.cut", a + 1 + i * 1.8, 0.7, 1.0 + 0.12 * i, pan=(0.8, -0.6, 0.3, -0.8, 0.0)[i])
        elif "page of the book" in w:
            f("book.flip", a + 1, 1.5, 0.55, pan=0.6, send=0.3)
            f("paper.flap", a + 2, 1.1, 0.6, pan=0.1, send=0.3)
            air(f, cut, 0.4, 300, 3800, 260, 0.5, 0.9, 0.9, -0.9)
        elif "golden light" in w:
            f("rank.draw", a, 1.2, 1.2, send=0.5, till=b + 14)
            f("library.star", cut - 2, 0.9, 1.3, send=0.6)
            f.plan.append((a, "gold", zoom(r, sec, "in", 1, 1.2), 0.8, 0, 0.4))
        elif "cape" in w:
            f("me.cape", a, 1.6, 0.55, pan=-0.6, send=0.3)
            f("me.cloth", a + 3, 1.2, 0.6, pan=0.5, send=0.3)
            air(f, cut, 0.5, 160, 2200, 160, 0.5, 1.1, -0.9, 0.9, body=0.8)
        elif "rolls over" in w:
            x = whoosh(r, sec + 0.2, 200, 4200, 240, 0.5, body=0.7)
            f.plan.append((a, "roll", round_(x, 1), 1.5, 0, 0.25))
        elif "eye of the moon" in w:
            f("any.breath", a, 1.1, 0.7, send=0.4, till=cut)
            f("lastword.whisper", a, 1.2, 1.4, send=0.6, till=cut)
        else:
            air(f, cut, max(0.3, sec), 200, 5200, 400, 0.5, 1.1, -0.9, 0.9)
            print("transition without its own sound:", w)
    return n_


def zooms(tape):
    f = tape.foley
    marks = lens()
    for a, b, way in marks:
        sec = max(0.25, (b - a) / FPS)
        x = zoom(f.r, sec, way, 1.0, 0.3 if a < 60 else 0.5 if sec > 1.2 else 0.9)
        f.plan.append((a, "zoom", x, 1.5, 0, 0.25))
    n = moves(f)
    print(len(marks), "zooms,", n, "transitions")
    known = [p[0] for p in f.plan]
    for n in BLOWS:  # a blow nobody has sounded yet still gets one
        if not any(abs(n - k) < 5 for k in known):
            f("hit.big", n, 1.0, 0.9, hit=True)
            f("hit.land.big", n, 0.9, 0.9, hit=True)
            print("new blow at", n)


def tapes(music=None):
    a = Tape(MAP["frames"], 7)
    game_sounds(a, music)
    a.foley.finish()
    b = Tape(MAP["frames"], 11)
    film_sounds(b, music)
    zooms(b)
    b.foley.finish()
    return [a, b]
