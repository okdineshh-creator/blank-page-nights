"""Rewards, screens, victories and the big moments once more: bronze bowls, great strings, a choir and war drums instead of
little chimes. Same names and lengths as before. At the end: the small devil behind you and how it becomes the great one."""
import numpy as np

import creatures
import dark
import effects
import extra
import life
import loop
from devils import arc, deep, feather, fiend, hiss, hoot, shing, swarm
from dsp import *
from effects import LIST, horns, sound
from fires import endless
from grim import AGAIN, again
from loop import choir, crash, drum, strings
from parts import *

TAU = 2 * np.pi


# ═════════════ new instruments for old recipes ═════════════


def bowl(r, freq, sec, life=1.2, hard=0.25):
    """A bronze bowl an octave below the little bar: a soft edge, a slow beat inside, a breath around it."""
    f = freq / 2 if freq > 330 else freq
    x = modes(sec, f * np.array([1, 1.004, 2.0, 2.76, 2.771, 5.4, 8.9]), life * np.array([1.4, 1.3, 1.0, 0.8, 0.75, 0.35, 0.16]), [0.8, 0.6, 0.42, 0.42, 0.3, 0.18, 0.06], r)
    air = band(white(r, sec), f * 2, 16) * curve([(0, 0), (sec * 0.25, 1), (sec, 0, 1)], sec)
    return x * np.minimum(1, clock(sec) / 0.003) + air * 0.9 + fit(slap(r, 0.03, 1700, 0.004), sec) * hard


def zither(r, freq, sec, life=2.0, bright=0.6, pick=0.18):
    """Two long strings side by side on a big wooden body."""
    f = freq / 2 if freq > 200 else freq
    return pluck(r, f, sec, life * 1.2, bright * 0.85, pick) + 0.5 * pluck(r, f * 1.004, sec, life, bright * 0.7, 0.31)


NEW = {"bar": bowl, "pluck": zither}


def worn(module, *names):
    """The same recipes, played on the new instruments."""
    for name in names:
        e, make = LIST[name], LIST[name]["make"]

        def play(r, i, make=make):
            old = {k: getattr(module, k) for k in NEW if hasattr(module, k)}
            for k in old:
                setattr(module, k, NEW[k])
            try:
                return make(r, i)
            finally:
                for k, v in old.items():
                    setattr(module, k, v)

        AGAIN.append(name)
        LIST[name] = e | {"make": play}


worn(effects, "ink.get", "page.get", "down", "sound.scale")
worn(extra, "ui.step", "ui.perfect", "ui.pay", "ui.drop", "ui.spark", "ui.level", "ui.spell")
worn(loop, "loot.drop", "loot.fine", "loot.best", "loot.take", "bag.full", "sell.one", "sell.all", "forge.F", "forge.E", "forge.D", "forge.C",
     "forge.B", "forge.A", "forge.SS", "forge.star", "forge.power", "skill.up", "luck.up", "luck.ultra", "train.gain", "run.home", "bonus.up")
worn(creatures, "any.twang", "any.star", "any.bloom", "ui.near", "ui.page", "ui.take", "ui.good", "ui.no", "ui.note", "ui.unlock", "ui.ready", "library.chime",
     "library.up", "library.star")
worn(life, "book.open", "guide.step", "guide.done")
worn(dark, "library.chain")


# ═════════════ victories ═════════════


def shield(r, sec=0.5, freq=300):
    """A blade struck on a shield."""
    return clank(r, freq, sec, 0.16, 1) * 0.8 + fit(thump(0.3, 190, 68, 0.02, 0.05, 3.4), sec)


def men(r, sec, names, start=0.03):
    """A company of soldiers, one shout on a chord."""
    a = curve([(0, 0), (start, 1), (sec * 0.35, 0.8), (sec, 0, 1.3)], sec)
    out = np.zeros(count(sec))
    for name in names:
        for k in range(3):
            f = note(name) * (1 + (k - 1) * 0.013) * curve([(0, 0.93), (0.07, 1.01), (sec * 0.6, 1), (sec, 0.94)], sec)
            out += throat(r, f, sec, "oa", 1.25 * r.uniform(0.93, 1.07), 0.4, 0.35, 0.006)
    return out / (len(names) * 3) * a


@again("win.wave", 2.0, -16.5, 1, weight=4)
def _(r, i):
    """Shields twice, one shout, a chord that stays in the air."""
    s = 2.0
    hits = [(shield(r, 0.5, 300 + 40 * k), 0.8, at) for k, at in enumerate((0, 0.17))]
    return room(mix(s, *hits, (drum(0.6, 55, 0.12), 0.9), (drum(0.6, 58, 0.12), 0.9, 0.17), (drum(0.9, 49, 0.18), 1.2, 0.42), (men(r, 0.8, ["D3", "A3"]), 1.2, 0.42), (horns(r, 1.4, ["D3", "A3", "D4"], 0.05, 1.1), 0.8, 0.42),
                    (bowl(r, note("D5"), 1.5, 1.8, 0.1), 0.35, 0.44), (crash(r, 1.3, 0.2), 0.22, 0.42)), 1.7, 0.3, 0.5, 0.012, 4)


@again("win.boss", 3.6, -14.5, 1, weight=7)
def _(r, i):
    """Three great blows, then the brass and the whole company."""
    s = 3.6
    blows = [(drum(0.6, 56, 0.13), 1.0, at) for at in (0, 0.26, 0.52)]
    calls = [(horns(r, 0.3, ["D3", "A3"], 0.03, 1.1), 0.8, 0), (horns(r, 0.3, ["F3", "C4"], 0.03, 1.1), 0.85, 0.26), (horns(r, 0.34, ["G3", "D4"], 0.03, 1.15), 0.9, 0.52)]
    last = [(horns(r, 2.6, ["D3", "A3", "D4", "F#4"], 0.06, 1.25), 1.1, 0.86), (men(r, 1.1, ["D3", "A3", "D4"]), 1.1, 0.86), (choir(r, 2.6, ["D4", "F#4", "A4"], "oa", 0.12, 1.0), 0.6, 0.9),
            (boom(r, 2.0, 165, 36, 0.28, 4, 3600), 1.0, 0.86), (bell(r, note("D3"), 2.6, 3.0, 0.4), 0.4, 0.86), (crash(r, 2.0, 0.34), 0.35, 0.86)]
    return room(mix(s, *blows, *calls, *last), 2.2, 0.32, 0.5, 0.016, 6)


@again("win.captain", 5.6, -12.5, 1, weight=9)
def _(r, i):
    """The area is free: a climb of brass, a breath, then everything rings."""
    s, top = 5.6, 2.0
    line = [(["D3", "A3"], 0, 0.3), (["F3", "C4"], 0.32, 0.3), (["G3", "D4"], 0.64, 0.3), (["A3", "E4"], 0.96, 0.3), (["Bb3", "F4"], 1.28, 0.26), (["C4", "G4"], 1.56, 0.3)]
    climb = [(horns(r, d + 0.1, names, 0.03, 1.15), 0.7 + 0.05 * k, at) for k, (names, at, d) in enumerate(line)]
    beats = [(drum(0.5, 60, 0.1), 0.7 + 0.06 * k, at) for k, (_, at, _) in enumerate(line)]
    roll = [(drum(0.2, 82, 0.03), 0.2 + 0.05 * k, 1.56 + 0.05 * k) for k in range(8)]
    final = [(horns(r, 3.4, ["D3", "A3", "D4", "F#4", "A4", "D5"], 0.06, 1.35), 1.2, top), (choir(r, 3.4, ["D4", "F#4", "A4", "D5"], "oa", 0.1, 1.0), 0.8, top), (men(r, 1.3, ["D3", "A3", "D4"]), 1.1, top),
             (boom(r, 3.0, 175, 33, 0.36, 4.4, 5200), 1.2, top), (bell(r, note("D3"), 3.4, 4.2, 0.6), 0.55, top), (crash(r, 2.8, 0.5), 0.45, top), (strings(r, 3.4, ["D3", "A3", "D4", "A4"], curve([(0, 0), (0.08, 1), (3.4, 0, 1)], 3.4)), 0.5, top)]
    return room(mix(s, *climb, *beats, *roll, *final), 2.8, 0.33, 0.55, 0.018, 8)


@again("win.beast", 4.0, -15, 1, weight=8)
def _(r, i):
    """It bows its head to you. Nobody cheers, everybody holds their breath."""
    s = 4.0
    calm = curve([(0, 0), (0.5, 1), (1.2, 0.35), (1.5, 1), (3.0, 0.7), (s, 0, 1)], s)
    breath = fiend(r, 1.5, [(0, 44), (0.5, 62), (1.5, 38)], arc(1.5, 0.35, 0.6), 2.3, "uou", 0.6, 0.5, 1.498)
    return room(mix(s, (strings(r, s, ["D2", "A2", "D3"], calm, 900), 0.6), (breath, 0.6, 0.05), (rising(r, 1.3, 73, 220, 0.5), 0.35, 0.15), (drum(0.9, 46, 0.2), 1.0, 1.42), (bell(r, note("D3"), 2.4, 3.6, 0.35), 0.55, 1.42),
                    (choir(r, 2.5, ["D3", "A3", "E4", "F#4"], "ooa", 0.25, 1.1), 1.0, 1.42), (bowl(r, note("A5"), 2.2, 2.4, 0.05), 0.35, 1.55), (bowl(r, note("D6"), 2.0, 2.2, 0.05), 0.25, 1.85), (deep(r, s, calm), 0.6)), 2.8, 0.36, 0.45, 0.018, 9)


@again("place.enter", 3.6, -18, 1, weight=5)
def _(r, i):
    """A new land: wind over stone, one deep bell, far voices."""
    s = 3.6
    return room(mix(s, (whoosh(r, 2.2, 160, 900, 260, 0.5, 0.8, 0.25, 0.6), 0.9), (feather(r, 1.4, curve([(0, 0), (0.3, 1), (1.4, 0)], 1.4), 1.4), 0.25, 0.1), (bell(r, note("D3") * 0.75, 2.9, 4.2, 0.35), 0.8, 0.6), (drum(0.9, 44, 0.2), 0.7, 0.6),
                    (choir(r, 2.8, ["D3", "A3", "C4"], "oou", 0.6, 1.15), 0.8, 0.7), (strings(r, 2.8, ["D2", "A2"], curve([(0, 0), (0.8, 1), (2.8, 0, 1)], 2.8), 700), 0.6, 0.6)), 2.8, 0.38, 0.4, 0.02, 11)


# ═════════════ you ═════════════


@again("level.up", 2.4, -15.5, 1, most=1, weight=6)
def _(r, i):
    """Power goes up through you: a pull, a blow of light, a chord of voices."""
    s, hit = 2.4, 0.28
    return room(mix(s, (whoosh(r, 0.36, 200, 2600, 3400, 0.9, 0.9, 0.3), 0.8), (rising(r, 0.32, 110, 440, 0.7), 0.4), (boom(r, 1.3, 190, 44, 0.16, 4, 5200), 0.9, hit), (shing(r, 740, 0.9), 0.35, hit), (choir(r, 2.0, ["D4", "A4", "D5"], "oa", 0.07, 0.95), 0.9, hit),
                    (horns(r, 1.5, ["D3", "A3", "D4"], 0.05, 1.2), 0.75, hit), (bowl(r, note("D6"), 1.8, 1.8, 0.05), 0.4, hit), (bowl(r, note("A6"), 1.5, 1.4, 0.05), 0.25, hit + 0.12), (crackle(r, 1.4, 60) * fall(1.4, 0.35), 0.3, hit)), 1.9, 0.33, 0.6, 0.014, 7)


@again("up", 1.8, -16, 1, most=1, weight=5)
def _(r, i):
    """Back on your feet: a breath, the heart, light."""
    s = 1.8
    breath = band(white(r, 0.6), curve([(0, 500), (0.45, 1700), (0.6, 900)], 0.6), 1.1) * curve([(0, 0), (0.42, 1, -0.6), (0.6, 0)], 0.6)
    return room(mix(s, (breath, 0.9), (thump(0.3, 95, 46, 0.03, 0.08, 2.4), 1, 0.12), (thump(0.3, 90, 44, 0.03, 0.08, 2.4), 0.8, 0.3), (boom(r, 1.1, 160, 46, 0.14, 3.6, 3000), 0.8, 0.56), (choir(r, 1.25, ["D3", "A3", "D4", "E4"], "oa", 0.08, 1.05), 1.0, 0.55),
                    (strings(r, 1.2, ["D3", "A3"], curve([(0, 0), (0.1, 1), (1.2, 0, 1)], 1.2), 1500), 0.5, 0.56), (clank(r, 420, 0.3, 0.07, 0.6), 0.25, 0.6)), 1.6, 0.32, 0.5, 0.012, 5)


@again("heal", 1.3, -20.5, 1)
def _(r, i):
    s = 1.3
    a = curve([(0, 0), (0.25, 1), (s, 0, 1)], s)
    return room(mix(s, (choir(r, s, ["D4", "A4"], "uo", 0.2, 0.95), 0.9), (bowl(r, note("D6"), s, 1.4, 0.04), 0.45, 0.06), (whoosh(r, 0.9, 300, 1300, 700, 0.5, 1.2, 0.25), 0.4), (band(white(r, s), 1175, 9) * a, 0.6)), 1.5, 0.34, 0.55)


@again("train.best", 1.9, -16, 1, most=1, weight=4)
def _(r, i):
    s = 1.9
    roll = [(drum(0.2, 74, 0.035), 0.25 + 0.07 * k, 0.045 * k) for k in range(9)]
    return room(mix(s, *roll, (boom(r, 1.3, 170, 42, 0.18, 4, 3600), 1.0, 0.42), (horns(r, 1.3, ["D3", "A3", "D4"], 0.04, 1.2), 0.9, 0.42), (men(r, 0.7, ["D3", "A3"]), 1.1, 0.42), (shield(r, 0.6, 330), 0.5, 0.42), (bowl(r, note("D5"), 1.3, 1.6, 0.1), 0.35, 0.44)), 1.5, 0.29, 0.5, 0.012, 5)


# ═════════════ creatures without a name of their own ═════════════


@again("any.jump", 0.6, -19.5, 3)
def _(r, i):
    """Weight leaves the ground."""
    s = 0.6
    return room(mix(s, (thump(0.3, 150 - 10 * i, 52, 0.03, 0.05, 3.4), 0.9), (stone(r, 0.3, 0.8), 0.4), (whoosh(r, 0.55, 140, 820 + 90 * i, 300, 0.4, 0.9, 0.12, 0.9), 1.1, 0.02), (feather(r, 0.5, curve([(0, 0), (0.08, 1), (0.5, 0)], 0.5), 1.5), 0.4, 0.03)), 0.5, 0.18, 0.4)


@again("any.song", 2.2, -17.5, 1)
def _(r, i):
    """A call across a valley, old and tired."""
    s = 2.2
    f = curve([(0, 104), (0.5, 156, 1), (1.2, 147), (s, 92, 1)], s, log=True)
    a = curve([(0, 0), (0.3, 1), (1.5, 0.8), (s, 0)], s)
    return room(mix(s, (throat(r, f, s, "uoau", 1.9, 0.35, 0.25, 0.01) * a, 1), (throat(r, f * 1.498, s, "uou", 1.5, 0.1, 0.2, 0.012) * a, 0.5), (horns(r, 1.8, ["D3", "A3"], 0.5, 0.5), 0.3, 0.1)), 2.4, 0.4, 0.4, 0.02, 9)


@again("any.roar", 1.9, -13.5, 2, most=1, weight=5)
def _(r, i):
    s = 1.9
    a = arc(s, 0.1, 0.55)
    x = fiend(r, s, [(0, 70), (0.28, 108 + 10 * i, 1), (1.1, 90), (s, 46, 1)], a, 1.9, "aoao", 1.0, 0.5, 1.45)
    return room(mix(s, (x, 1), (roar(r, s, 260, 1.4, a), 0.5), (deep(r, s, a, 150), 1.2), (gravel(r, s, 40, 0.05, 0.2) * a, 0.3)), 1.6, 0.27, 0.42, 0.015, 6)


@again("any.cry", 0.9, -17, 3, most=2)
def _(r, i):
    """Harsh and short, like a big bird of prey."""
    s = 0.9
    f = curve([(0, 330 + 30 * i), (0.08, 510 + 40 * i, 1), (0.4, 450), (s, 270, 1)], s, log=True)
    a = curve([(0, 0), (0.03, 1), (0.45, 0.75), (s, 0, 1)], s) * (0.72 + 0.28 * np.sign(np.sin(TAU * 31 * clock(s))) * curve([(0, 0), (0.2, 1), (s, 1)], s))
    return room(mix(s, (throat(r, f, s, "aea", 1.25, 0.9, 0.5, 0.01) * a, 1), (throat(r, f * 0.5, s, "oa", 1.6, 0.8, 0.4) * a, 0.6)), 1.2, 0.3, 0.5, 0.014, 4)


@again("any.scream", 1.8, -13, 1, most=1, weight=5)
def _(r, i):
    s = 1.8
    a = arc(s, 0.06, 0.55)
    f = curve([(0, 196), (0.22, 392, 1), (1.0, 349), (s, 147)], s, log=True)
    return room(mix(s, (throat(r, f, s, "aeao", 1.3, 1, 0.55, 0.02) * a, 1), (fiend(r, s, [(0, 65), (0.3, 98), (s, 49)], a, 2.0, "oao", 1, 0.4, 1.41), 0.7), (high(white(r, s), 3000) * a, 0.2), (roar(r, s, 340, 1.6, a), 0.4)), 1.9, 0.31, 0.5, 0.016, 6)


@again("any.heave", 0.75, -19, 3)
def _(r, i):
    s = 0.75
    a = curve([(0, 0), (0.1, 1), (0.4, 0.5), (s, 0)], s)
    grunt = throat(r, curve([(0, 82 + 8 * i), (0.14, 117), (s, 66)], s), s, "oa", 1.55, 0.8, 0.5) * a
    return room(mix(s, (grunt, 1.0), (whoosh(r, s, 130, 560, 220, 0.55, 0.9, 0.05, 0.9), 0.7), (clank(r, 300 + 20 * i, 0.3, 0.07, 0.6), 0.2, 0.1)), 0.6, 0.18, 0.4)


@again("any.cough", 0.7, -18, 3, most=3)
def _(r, i):
    """A furnace clears its throat."""
    s = 0.7
    a = curve([(0, 0), (0.015, 1), (0.16, 0.5, 1), (s, 0, 2)], s)
    chuff = band(white(r, s), curve([(0, 1300 + 120 * i), (0.12, 480), (s, 170)], s, log=True), 0.8) * a
    return room(mix(s, (chuff, 1.3), (thump(0.5, 150 - 8 * i, 50, 0.03, 0.08, 3.6), 1.1), (throat(r, curve([(0, 84), (s, 48)], s), s, "oa", 2.1, 1, 0.6) * a, 0.5), (crackle(r, s, 80) * fall(s, 0.16), 0.5)), 0.8, 0.2, 0.4)


@again("porthole.squeak", 0.8, -20, 3, most=2)
def _(r, i):
    """An old hatch under too much weight."""
    s = 0.8
    f = curve([(0, 118 + 12 * i), (0.3, 176 + 15 * i), (0.55, 150), (s, 205)], s, log=True) * (1 + 0.07 * drift(r, s, 24))
    a = curve([(0, 0), (0.08, 1), (0.36, 0.5), (0.5, 1), (s, 0)], s)
    stick = 0.5 + 0.5 * np.sign(np.sin(TAU * np.cumsum(f * 0.22) / SR))
    x = saw(f) * stick
    return room(mix(s, (band(x, 620, 3) * a, 1.2), (band(x, 1480, 5) * a, 0.7), (low(x, 300) * a, 0.6)), 0.9, 0.26, 0.45)


@again("porthole.hop", 0.8, -18.5, 2)
def _(r, i):
    """Tons of iron and water leave the ground and come down."""
    s = 0.8
    return room(mix(s, (whoosh(r, 0.5, 120, 620, 220, 0.4, 0.9, 0.1, 0.9), 0.9), (thump(0.3, 140, 50, 0.03, 0.06, 3.4), 0.8), (thump(0.4, 180, 40, 0.04, 0.1, 4.6), 1.2, 0.36), (clank(r, 190 + 14 * i, 0.4, 0.2, 0.9), 0.5, 0.36), (splash(r, 0.4, 0.8), 0.5, 0.37)), 0.8, 0.22, 0.4)


# ═════════════ the small devil and the great one ═════════════


@sound("devil.turn", 1.6, -14, 1, most=1, weight=8)
def _(r, i):
    """The small one stops smiling. Ink runs backwards into it, its bones grow. Ends in a cut: devil.risen comes right after."""
    s = 1.6
    a = curve([(0, 0), (1.45, 1, -1.6), (1.58, 0.9), (s, 0)], s)
    voice = fiend(r, s, [(0, 175), (0.6, 120), (1.5, 48, -0.6), (s, 46)], a, 1.9, "eao", 0.9, 0.4, 1.41)
    beats = [(thump(0.24, 105, 46, 0.03, 0.07, 2.6), 0.6 + 0.09 * k, at) for k, at in enumerate((0.02, 0.42, 0.74, 0.98, 1.16, 1.3, 1.41))]
    cracks = [(stone(r, 0.24, 0.8 + 0.2 * k), 0.4 + 0.1 * k, at) for k, at in enumerate((0.5, 0.86, 1.08, 1.24, 1.36, 1.46))]
    suck = turned(dust(r, s, 5200, 300, 0.42))
    return room(mix(s, *beats, *cracks, (voice, 0.9), (suck, 0.7), (band(tinted(r, s, 3), curve([(0, 180), (s, 900)], s, log=True), 0.9) * a, 1.6), (rising(r, s, 55, 440, 0.8), 0.4), (crackle(r, s, 90) * a, 0.5)), 0.5, 0.14, 0.5, 0.01, 6)


@sound("devil.risen", 4.2, -10.5, 1, most=1, weight=10)
def _(r, i):
    """The great one stands there. Hits at once."""
    s = 4.2
    a = arc(3.2, 0.08, 0.5)
    voice = fiend(r, 3.2, [(0, 46), (0.25, 78, 1), (1.5, 66), (3.2, 33, 1)], a, 2.5, "oaeao", 1.0, 0.45, 1.41)
    return room(mix(s, (boom(r, 3.6, 170, 29, 0.42, 4.8, 6200), 1.3), (snap(r, 0.5, 800, 1.8), 0.9), (voice, 1.05, 0.06), (choir(r, 3.4, ["D2", "A2", "D3", "F3"], "oa", 0.05, 1.4), 0.7), (horns(r, 2.8, ["D2", "A2", "D3"], 0.05, 1.2), 0.8),
                    (whoosh(r, 1.2, 2600, 700, 120, 0.06, 0.7, 0.2, 0.9), 0.8), (gravel(r, 2.4, curve([(0, 130), (2.4, 4, 1)], 2.4), 0.12, 0.8) * fall(2.4, 0.5), 0.6, 0.05), (crackle(r, 3.4, 110) * fall(3.4, 0.9), 0.5, 0.1), (deep(r, s, fall(s, 0.8), 90), 1.4)), 2.8, 0.3, 0.45, 0.02, 12)


@sound("devil.back", 2.2, -17, 1, most=1, weight=4)
def _(r, i):
    """It folds itself up again, and is not sorry for anything."""
    s = 2.2
    pull = turned(room(boom(r, 1.1, 150, 40, 0.24, 3.4, 3200), 1.0, 0.3, 0.4, 0.01, 3, 1.1))
    chuckle = [(throat(r, curve([(0, 150 - 9 * k), (0.12, 118 - 7 * k)], 0.14), 0.14, "ao", 1.35, 0.9, 0.5) * curve([(0, 0), (0.02, 1), (0.14, 0)], 0.14), 0.75 - 0.1 * k, 1.28 + 0.15 * k) for k in range(5)]
    return room(mix(s, (pull, 0.9), (whoosh(r, 1.1, 260, 900, 2200, 0.85, 0.9, 0.2), 0.6), (blob(r, 0.4, 420, 90, 1.3), 0.8, 1.08), (thump(0.3, 120, 48, 0.03, 0.07, 2.6), 0.8, 1.08), *chuckle), 1.3, 0.28, 0.45, 0.012, 5)


@sound("devil.aura", 4.0, -27, 1, most=1, long=True)
def _(r, i):
    """What burns around the small one: a low breath, embers, something whispering."""
    s = 4.5
    t = clock(s)
    x = sum(g * np.sin(TAU * f * t + r.uniform(0, TAU)) * (0.7 + 0.3 * np.sin(TAU * q * t + r.uniform(0, TAU))) for f, g, q in ((55.0, 1, 0.5), (77.75, 0.8, 0.75), (110.0, 0.7, 0.25), (155.5, 0.6, 0.5), (233.0, 0.35, 1.0)))
    breath = band(white(r, s), 520 * (1 + 0.35 * drift(r, s, 1.4)), 1.4) * (0.55 + 0.45 * np.sin(TAU * 0.5 * t))
    words = band(white(r, s), 2300 * (1 + 0.3 * drift(r, s, 9)), 5) * np.clip(drift(r, s, 8), 0, 1) ** 1.5
    return endless(mix(s, (x, 0.35), (breath, 0.9), (words, 1.2), (crackle(r, s, 42), 0.5)))


def small(r, i, base, fifth=1.41, vowels="eao", size=1.15, rough=0.7):
    """A small devil hums to itself. Not cute: it knows something you do not."""
    s = 1.1
    ways = [[(0, base), (0.3, base * 1.32), (0.7, base * 1.12), (s, base * 0.84)], [(0, base * 1.2), (0.2, base * 0.95), (0.6, base * 1.26), (s, base * 0.75)]]
    a = curve([(0, 0), (0.12, 1), (0.4, 0.45), (0.62, 0.9), (s, 0, 1)], s)
    return fiend(r, s, ways[i % 2], a, size, vowels, rough, 0.45, fifth, 0.012)


def kid(name, extra_, base=170, **how):
    """Its own voice for every small devil: the growl of the great one as a hum, and the noise that belongs to it."""

    @sound(f"{name}.kid", 1.4, -23, 2, most=1, gap=2.0)
    def _(r, i):
        s = 1.4
        return room(mix(s, (small(r, i, base * (1 + 0.06 * i), **how), 1), (extra_(r, i), 0.6, 0.05)), 1.2, 0.32, 0.5, 0.012, 3 + i)


KID = 1.2
GLOW = curve([(0, 0), (0.3, 1), (0.8, 0.6), (KID, 0, 1)], KID)
kid("overlord", lambda r, i: crackle(r, KID, 90) * GLOW + 0.8 * low(white(r, KID), 420) * GLOW, 131, size=1.4, rough=0.9)
kid("beelzebub", lambda r, i: swarm(r, KID, GLOW, 7, 210, 330), 165, fifth=1.335)
kid("naberius", lambda r, i: 0.8 * throat(r, curve([(0, 118), (0.5, 98), (KID, 82)], KID), KID, "o", 1.5, 1, 0.5) * GLOW, 147, vowels="oao", size=1.3, rough=1.0)
kid("adramelech", lambda r, i: shing(r, 1150 + 90 * i, KID, 0.5) * 0.5, 156, fifth=1.498)
kid("lilith", lambda r, i: hoot(r, 0.8, 294 + 20 * i, 1.4) * 0.7, 233, vowels="uou", rough=0.3, fifth=1.189)
kid("astaroth", lambda r, i: hiss(r, KID, GLOW, 5000) * 0.9, 139, vowels="eie", rough=0.6)
kid("naamah", lambda r, i: zither(r, note(["A4", "Bb4"][i]), KID, 1.4, 0.7) * 0.7, 247, vowels="ueu", rough=0.2, fifth=1.189)
kid("andras", lambda r, i: throat(r, curve([(0, 196), (0.35, 311), (KID, 233)], KID, log=True), KID, "uo", 1.3, 0.3, 0.3) * GLOW, 175, vowels="oau", rough=0.8)
kid("mammon", lambda r, i: scatter(r, KID, 13, lambda r, _: clank(r, r.uniform(1500, 2600), 0.25, 0.12, 0.3)) * 0.6, 123, size=1.5, rough=0.8)
kid("imp", lambda r, i: 0.6 * crackle(r, KID, 40) * GLOW, 262, vowels="iei", size=0.95, rough=0.8)
kid("gargoyle", lambda r, i: gravel(r, KID, 40, 0.06, 0.25) * GLOW, 98, size=1.7, rough=1.0)
