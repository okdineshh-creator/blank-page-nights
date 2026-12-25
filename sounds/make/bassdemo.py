"""The bass line of the grinding aura as the game plays it (Fx/Common/Bass.luau), under the town's song: a list for scoremix.py.
bassdemo.py list.txt [first bar] [bars] [bar where step 1 begins, step 2, step 3, step 4]"""
import re
import sys

from words import LENT

BEAT = 60 / 76
BAR = 4 * BEAT
code = open("/root/bpn/src/client/Fx/Common/Bass.luau").read()
ROOTS = [int(v) for v in re.search(r"ROOTS = \{([^}]*)\}", code).group(1).split(",")]
LINES = [[tuple(map(float, h)) for h in re.findall(r"\{ ([\d.]+), ([\d.]+) \}", line)] for line in re.search(r"LINES = \{\n(.*?)\n\}", code, re.S).group(1).split("\n")]
LOUD = [float(v) for v in re.search(r"LOUD = \{([^}]*)\}", code).group(1).split(",")]
HARD, RING = (float(re.search(rf"{k} = ([\d.]+)", code).group(1)) for k in ("HARD", "RING"))


def layered(name, t, vol=1.0, pitch=1.0):
    """A row with `also` is several sounds."""
    other, play = LENT[name]
    out = [(t, name, vol, pitch)]
    return out + [(t + m["at"], m["name"], vol * m.get("volume", 1), pitch * m.get("pitch", 1)) for m in play.get("also", [])]


def main(path, first=4, bars=20, *starts):
    first, bars = int(first), int(bars)
    starts = [int(s) for s in starts] or [2, 5, 8, 12]
    rows = [(0, "music:city", "calm", first * BAR, "now")]
    step_at = lambda bar: sum(bar >= s for s in starts)
    for k, s in enumerate(starts):
        rows += layered("aura.full", s * BAR - 1) if k == 3 else layered("aura.step", s * BAR - 0.52)
    for bar in range(starts[0], bars):
        step = step_at(bar)
        root, then = (ROOTS[(first + bar + k) % len(ROOTS)] for k in (0, 1))
        for i, (beat, hard) in enumerate(LINES[step - 1]):
            if not (i == 0 and bar in starts):
                rows.append((bar * BAR + beat * BEAT, "aura.bass" if hard >= HARD else "aura.tap", LOUD[step - 1] * hard, 2 ** (root / 12)))
        for g in range(int(BAR * 40)):
            t = g / 40
            beat = t / BEAT
            blow = [h for h in LINES[step - 1] if h[0] <= beat][-1]
            hit = blow[1] * 2.718 ** (-(beat - blow[0]) * BEAT / RING)
            note = then if step >= 3 and beat >= 3.5 else root
            rows.append((bar * BAR + t, "level:aura.hum", LOUD[step - 1] * (1 - 0.85 * hit), 2 ** (note / 12)))
    rows.append((starts[0] * BAR, "aura.hum", 1, 1, (bars - starts[0]) * BAR))
    rows.append((bars * BAR, "end"))
    with open(path, "w") as f:
        for row in sorted(rows, key=lambda r: r[0]):
            f.write("\t".join(f"{v:.4f}" if isinstance(v, float) else str(v) for v in row) + "\n")


main(*sys.argv[1:])
