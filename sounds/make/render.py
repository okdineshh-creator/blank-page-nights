"""Makes every effect, in parallel, and keeps each take as a numpy file."""
import os
import sys
import time
import zlib
from concurrent.futures import ProcessPoolExecutor

import numpy as np

import dsp
from onset import EARLY, onset


def names():
    import creatures  # noqa: F401
    import effects
    import extra  # noqa: F401
    import life  # noqa: F401
    import fires  # noqa: F401
    import dark  # noqa: F401
    import loop  # noqa: F401
    import tide  # noqa: F401
    import ice  # noqa: F401
    import devils  # noqa: F401
    import grim  # noqa: F401
    import noble  # noqa: F401
    import monsters  # noqa: F401
    import anvil  # noqa: F401
    import tenfold  # noqa: F401
    import aura  # noqa: F401

    return effects.LIST


HITS = {"forge.climb": 2.0, "reborn.scene": 2.1, "forge.break": 0.25, "tollwing.knell": 1.2, "cairnhorn.quake": 1.0, "shardtail.prism": 1.3, "drownlight.flood": 1.4, "hollowstag.winter": 1.5, "gatewarden.gate": 1.6, "duskwyrm.dusk": 1.8, "gatewarden.fist": 0.3}

SHARP = set("""gatewarden.gate gatewarden.fist gatewarden.bolt drownlight.flood drownlight.jaws shardtail.prism shardtail.sting shardtail.claw
tollwing.knell tollwing.screech cairnhorn.quake cairnhorn.stones hollowstag.antler hollowstag.ghosts hollowstag.winter emberhound.flare
duskwyrm.dusk duskwyrm.breath duskwyrm.claw duskwyrm.tail""".split())


# The older ones that go round and round are in closed files and stay as they are.
ROUND = {f"{who}.aura" for who in ("deadweight", "halfpast", "strikethrough", "quillflock", "bottomwell", "rimejaw", "snuffwick", "blockquote", "proofglare", "lastword")}


def one(job):
    name, i = job
    e = names()[name]
    r = np.random.default_rng(zlib.crc32(f"{name}/{i}".encode()))
    x = dsp.fit(np.asarray(e["make"](r, i), float), e["sec"])
    if not np.all(np.isfinite(x)) or np.max(np.abs(x)) < 1e-6:
        return name, i, None
    if e["loud"] >= -12.5 and e["sec"] > 1.5:  # big sounds hit first and then get out of the way
        hit = HITS.get(name, 0)
        x = x * dsp.curve([(0, 1), (hit + 0.2, 0.95), (hit + 0.8, 0.5, 1), (e["sec"], 0.12)], e["sec"])
    if name in SHARP:  # it is played on the moment of a blow, so it begins there
        start = HITS.get(name) or onset(x)[0]
        x = x[int(max(0, start - EARLY) * dsp.SR) :]
    if name in ROUND:  # it follows itself, so the filters see it three times in a row and the middle one is kept
        x = dsp.level(dsp.carry(np.tile(x, 3)), e["loud"])[len(x) : 2 * len(x)]
    else:
        x = dsp.level(dsp.carry(x), e["loud"])
    if not e["play"].get("long"):  # those have to fit their own beginning
        x = dsp.edges(x, 0.0006, min(0.03, len(x) / dsp.SR * 0.12))
    os.makedirs("out/takes", exist_ok=True)
    np.save(f"out/takes/{name}.{i}.npy", x.astype(np.float32))
    return name, i, (dsp.loudness(x), float(np.max(np.abs(x))), dsp.loudness(dsp.phone(x)), len(x) / dsp.SR)


def main(only):
    start = time.time()
    jobs = [(n, i) for n, e in names().items() for i in range(e["takes"]) if not only or any(n.startswith(o) for o in only)]
    with ProcessPoolExecutor(int(os.environ.get("JOBS", "4"))) as pool:
        rows = list(pool.map(one, jobs, chunksize=2))
    bad = [r[:2] for r in rows if r[2] is None]
    total = sum(r[2][3] for r in rows if r[2])
    print(f"{len(rows)} takes of {len({r[0] for r in rows})} sounds, {total:.0f} s of audio, made in {time.time() - start:.0f} s, failed: {bad}")
    for name, i, m in rows:
        if m:
            off = m[0] - names()[name]["loud"]
            if abs(off) > 1 or m[2] < m[0] - 9:
                print(f"  {name}.{i}: loud {m[0]:.1f} (wanted {names()[name]['loud']}), peak {m[1]:.2f}, on a phone {m[2]:.1f}")


if __name__ == "__main__":
    main(sys.argv[1:])
