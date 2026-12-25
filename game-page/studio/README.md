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
- `retouch.py in.png out.png x,y,rx,ry` paints a small thing out of a calm area. In picture 1 a dark drop hangs in the sky at 665,331,11,21.
- `board.py` makes the overview with phone sizes.
- `pack.sh` writes the seven finished pictures under their final names and checks size and weight.
- Rendering needs all processor cores: a full-size thumbnail takes about 4 minutes on four cores, an icon half a minute to one and a half.

**Files:** `poster_part.luau` poses the models with the real client code, `cyc.py` renders, `grade.py` finishes (glow, colours, letters), `sky.py` is the game's sky.

**Sizes:** beasts stand in the pictures at the height they have in a fight (table FIGHT in `scenes.py`, 8 studs at F to 20 at SS). To make one fill the picture, `closer()` moves it towards the camera instead of making it bigger.

**No letters in the pictures.** "F C A SS" was tried: "A" next to "SS" reads as a rude word, and a big "SS" beside a dark sun with rays can be taken for a hate symbol.

**Keep out:** devils in any form, the horned statue in Kiln Deep (view at turn 180), the open Blank Book, anything from other games or series.
