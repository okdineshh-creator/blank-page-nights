#!/usr/bin/env python3
"""Keeps your copy and the shared master in step. Used by tools/get.sh and tools/put.sh, many people work on the master at once.

.base/ in your copy remembers every file as it was on the master when you last fetched or shared it. So the tool can tell who
changed a file: only the master (you get theirs), only you (yours stays), or both (the two changes are put together, and if
they touch the same lines you are told). A file never goes back to an older state because of a date.
"""
import hashlib
import json
import os
import shutil
import subprocess
import sys
from pathlib import Path

MASTER = Path(os.environ.get("BPN_MASTER", "/mnt/project-files/blank-page-nights"))
LEAVE = {"out", "dist", "sourcemap.json", ".base", "__pycache__", ".git", "node_modules"}
BIG = 2_000_000


def digest(data):
    return hashlib.sha1(data).hexdigest()


def walk(folder, at=""):
    with os.scandir(folder) as rows:
        for row in rows:
            if row.name in LEAVE:
                continue
            path = f"{at}{row.name}"
            if row.is_dir():
                yield from walk(row.path, path + "/")
            elif row.is_file():
                info = row.stat()
                yield path, info.st_mtime_ns, info.st_size


class Base:
    def __init__(self, home):
        self.home = Path(home)
        self.folder = self.home / ".base"
        self.index = self.folder / "index.json"
        self.rows = json.loads(self.index.read_text()) if self.index.exists() else {}
        self.fresh = not self.rows

    def note(self, path, data, when, size):
        self.rows[path] = {"m": when, "s": size, "h": digest(data)}
        copy = self.folder / "files" / path
        if len(data) < BIG:
            copy.parent.mkdir(parents=True, exist_ok=True)
            copy.write_bytes(data)

    def close(self):
        self.folder.mkdir(parents=True, exist_ok=True)
        part = self.index.with_suffix(".part")
        part.write_text(json.dumps(self.rows))
        part.replace(self.index)


def merged(mine, base, theirs):
    """Both changes in one text, or None if they touch the same lines."""
    if not base.exists() or b"\0" in theirs:
        return None
    spot = base.parent / (base.name + ".theirs")
    spot.write_bytes(theirs)
    try:
        done = subprocess.run(["git", "merge-file", "-p", str(mine), str(base), str(spot)], capture_output=True)
        return done.stdout if done.returncode == 0 else None
    except OSError:
        return None
    finally:
        spot.unlink()


def dropped(base, there):
    """Files that somebody has taken off the master leave your copy as well, into .base/dropped. Otherwise they would live on
    in every place you build. One that you have changed stays, and you are told."""
    if len(there) < 0.8 * len(base.rows):
        return [], []  # the shared folder is not all there at the moment
    began = min((f.stat().st_mtime for f in (base.folder / "files").rglob("*") if f.is_file()), default=0)
    old = [p for p in base.rows if p not in there and (base.home / p).is_file()]
    old += [p for p, when, _ in walk(base.home) if p not in there and p not in base.rows and when / 1e9 < began and p.endswith(".luau") and p.split("/")[0] in ("src", "tests")]
    away, kept = [], []
    for path in old:
        mine, row = base.home / path, base.rows.get(path)
        if (MASTER / path).exists():
            continue
        if row and digest(mine.read_bytes()) != row["h"]:
            kept.append(path)
            continue
        spot = base.folder / "dropped" / path
        spot.parent.mkdir(parents=True, exist_ok=True)
        shutil.move(mine, spot)
        away.append(path)
    return away, kept


def get(home):
    base = Base(home)
    took, both, clash, unsure, there_now = 0, [], [], [], set()
    for path, when, size in walk(MASTER):
        there_now.add(path)
        mine, row = base.home / path, base.rows.get(path)
        same = row and row["m"] == when and row["s"] == size  # the master has not changed since the last time
        if same and mine.exists():
            continue
        there = mine.read_bytes() if mine.exists() else None
        if row is None and there is not None and size > 1_000_000 and len(there) == size:
            theirs = there  # programs and sounds, fetched by the older tool: no need to read them all again
        else:
            theirs = (MASTER / path).read_bytes()
        if there == theirs:
            pass
        elif there is None or (row and digest(there) == row["h"]):
            take(mine, theirs, when)
            took += 1
        elif row is None:  # first time with this tool: only the dates can tell
            if when > mine.stat().st_mtime_ns:
                keep = base.folder / "replaced" / path
                keep.parent.mkdir(parents=True, exist_ok=True)
                shutil.copy2(mine, keep)
                take(mine, theirs, when)
                took += 1
            else:
                unsure.append(path)
        else:
            text = merged(mine, base.folder / "files" / path, theirs)
            if text is None:
                spot = base.folder / "theirs" / path
                spot.parent.mkdir(parents=True, exist_ok=True)
                spot.write_bytes(theirs)
                clash.append(path)
                continue
            mine.write_bytes(text)
            both.append(path)
        base.note(path, theirs, when, size)
    away, kept = dropped(base, there_now) if not base.fresh else ([], [])
    base.close()
    if away:
        print("taken off the master by their owners, now in .base/dropped: " + ", ".join(away))
    if kept:
        print("somebody took these off the master, but you have changed them, so they are still here: " + ", ".join(kept))
    for path in both:
        print(f"merged, you and somebody else changed it, please look once: {path}")
    for path in clash:
        print(f"CONFLICT, yours was kept: {path}   theirs is .base/theirs/{path}. Bring both together, then: tools/put.sh solved {path}")
    if unsure:
        print("different from the master and yours has the newer date, make sure it is not an old copy: " + ", ".join(unsure[:20]))
    print(f"{took} files fetched to {home}")


def take(mine, data, when):
    mine.parent.mkdir(parents=True, exist_ok=True)
    mine.write_bytes(data)
    if mine.suffix == ".sh" or "bin" in mine.parts:
        mine.chmod(0o755)
    os.utime(mine, ns=(when, when))


def owned(home, owner):
    lines = dict(line.split(": ", 1) for line in (home / "tools/owners.txt").read_text().splitlines() if ": " in line and not line.startswith("#"))
    if owner not in lines:
        sys.exit(f"unknown owner '{owner}'. Known: {' '.join(lines)}")
    words = lines[owner].split()
    skip = tuple(w[1:] for w in words if w.startswith("!"))
    for word in words:
        spot = home / word
        if word.startswith("!") or not spot.exists():
            continue
        files = [spot] if spot.is_file() else sorted(p for p in spot.rglob("*") if p.is_file())
        for file in files:
            path = file.relative_to(home).as_posix()
            if not path.startswith(skip) and not LEAVE & set(file.relative_to(home).parts):
                yield path


def put(home, owner):
    base = Base(home)
    if base.fresh:
        sys.exit("run tools/get.sh first, it notes what is on the master now")
    sent, stopped, gone = 0, [], []
    began = min((f.stat().st_mtime for f in (base.folder / "files").rglob("*") if f.is_file()), default=0)  # your first get
    for path in dict.fromkeys(owned(home, owner)):
        mine, target, row = (home / path).read_bytes(), MASTER / path, base.rows.get(path)
        if row and digest(mine) == row["h"]:
            continue  # not changed here, so whatever is on the master is right
        theirs = target.read_bytes() if target.exists() else None
        if theirs is not None and theirs != mine and (row is None or digest(theirs) != row["h"]):
            stopped.append(path)
            continue
        if theirs is None and (row or (home / path).stat().st_mtime < began):
            gone.append(path)  # it was there once, or it is left over from an older copy: its owner took it away
            continue
        if theirs != mine:
            target.parent.mkdir(parents=True, exist_ok=True)
            target.write_bytes(mine)
            if target.suffix == ".sh":
                target.chmod(0o755)
            sent += 1
        info = target.stat()
        base.note(path, mine, info.st_mtime_ns, info.st_size)
    base.close()
    print(f"{sent} files copied back for {owner}")
    if gone:
        print("left out, somebody deleted them on the master. If one is new after all, rename it or tell the owner of the kit: " + ", ".join(gone))
    if stopped:
        sys.exit("NOT copied, somebody changed them on the master after your last tools/get.sh. Run it (it brings both changes together), test, then put again: " + ", ".join(stopped))


def solved(home, path):
    """After a conflict: theirs is known and worked in, yours may go to the master."""
    base, target = Base(home), MASTER / path
    info = target.stat()
    base.note(path, target.read_bytes(), info.st_mtime_ns, info.st_size)
    base.close()
    print(f"{path}: yours goes to the master with the next put")


if __name__ == "__main__":
    if not MASTER.is_dir():
        sys.exit("There is no shared master folder here, so there is nothing to fetch or to put back: work in the repository and save with git. See docs/SETUP.md")
    what, home = sys.argv[1], Path(sys.argv[2])
    if what == "get":
        get(home)
    elif sys.argv[3] == "solved":
        solved(home, sys.argv[4])
    else:
        put(home, sys.argv[3])
