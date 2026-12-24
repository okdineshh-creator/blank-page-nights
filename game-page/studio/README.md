# The picture studio

Makes the icon and the thumbnails out of the game's own models, clips, effects and maps, rendered in Blender on the processor.

**Set up once** (about 3 minutes)
1. Working copy of the game in `~/bpn` (`bash tools/get.sh`), with `tools/bin` from the shared folder.
2. This folder as `~/gp`, with empty folders `specs` and `out` in it. `poster_part.luau` goes to `~/bpn/tools/lune/`.
3. Python 3.13 in `/tmp/bl/venv` with `bpy numpy pillow OpenEXR scipy fonttools`.
4. The maps as files: `~/bpn/out/world/<area>.json`, `<area>.sunset.json`, `<area>.night.json` (the world thread's export tool writes them).
5. `./build.sh` after every fetch of the game.

**Make a picture**
- `scenes.py` holds all scenes: which model, which clip at which second, where it stands, camera, lamps. `python3 scenes.py` writes them out.
- `NOISE=.15 J=3 ./try.sh 640 360 8 1 call boss ranks`: small tests side by side, about 20 seconds each.
- `./final.sh 1920 1080 36 4 call`: full size into `out/final`. Icons: `./final.sh 1024 1024 48 4 i_hound`.
- `board.py` makes the overview with phone sizes.

**Files:** `poster_part.luau` poses the models with the real client code, `cyc.py` renders, `grade.py` finishes (glow, colours, letters), `sky.py` is the game's sky.

**Keep out:** devils in any form, the horned statue in Kiln Deep (view at turn 180), the open Blank Book, anything from other games or series.
