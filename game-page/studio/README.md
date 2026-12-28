# The picture studio

Makes the icon and the thumbnails out of the game's own models, clips, effects and maps, rendered in Blender on the processor. The main thumbnail since 28 December has its own tools in [new-main](new-main/README.md): two big faces, drawn finer than the game's blocks.

**Set up once** (about 3 minutes)
1. Working copy of the game in `~/bpn` (`bash tools/get.sh`), with `tools/bin` from the shared folder.
2. This folder as `~/gp`, with empty folders `specs` and `out` in it. `poster_part.luau` goes to `~/bpn/tools/lune/`.
3. Python 3.13 in `/tmp/bl/venv` with `bpy numpy pillow OpenEXR scipy fonttools`.
4. After every fetch of the game: `./build.sh` (models, books, clips), then `./maps.sh` (the places, 20 seconds). The maps come with the colours of the palette, the light of `light.json` and broken walls between the circles, because a whole wall stands in the picture like a pane of glass.

**Make a picture**
- `scenes.py` holds all scenes: which model, which clip at which second, where it stands, camera, lamps. `python3 scenes.py` writes them out.
- `NOISE=.15 J=3 ./try.sh 640 360 8 1 call boss ranks`: small tests side by side, about 20 seconds each.
- `./final.sh 1920 1080 36 4 call`: full size into `out/final`. Icons: `./final.sh 1024 1024 48 4 i_hound`.
- `retouch.py in.png out.png x,y,rx,ry` paints a small thing out of a calm area. In picture 1 a dark drop hangs in the sky at `663,342,11,21` and half a blue sign stands at the left edge at `4,820,16,20`. Raise the contrast afterwards and look for a trace.
- `board.py` makes the overview with phone sizes.
- `pack.sh` writes the seven finished pictures under their final names and checks size and weight.
- `ready_check.py --zip` packs the folder `ready-to-upload` again and checks it: sizes, the approved pictures, texts and forbidden words. Run it after every change there.
- Rendering needs all processor cores: a full-size thumbnail takes 2 to 4 minutes on four cores, an icon half a minute to one and a half.

**Files:** `poster_part.luau` poses the models with the real client code, `cyc.py` renders, `grade.py` finishes (glow, colours, letters), `sky.py` is the game's sky.

**Sizes:** no beast is taller than in a fight (tables FIGHT and TALL in `scenes.py`, the same numbers as TALL and WIDE in `src/client/Controllers/Pose.luau`; the Duskwyrm 17.8 studs, the Drownlight 13.8). No book is larger than 0.64. To make a beast fill the picture, `closer()` moves it towards the camera instead of making it bigger.

**Chance:** creatures look around by themselves. `"seed"` in a scene fixes it, another number gives another pose.

**After a new version of the game** compare the models in the pictures with the new ones. On 25 Dec the books had got dark pages and three of five pictures were out of date.

**Colour of the lands:** a land starts with 80 percent of its colour (`Config.World.colour`) and wins bring back the rest. The pictures show 100. Compared on 25 Dec: no visible difference. The northern lights in Mirrorwinter were marked `colourLast` and stayed grey until 100, since 06:17 IST they are `colourFirst`. To compare again: `lune run tools/world/look <area> out.json 80 4 sunset`.

**Two small changes to the models**, both in `build.sh` and both told to the thread that owns the model: Old Kilnjaw's round chest lumps are broken slag, and the thorn under the Duskwyrm's chest is left out, because from the front it hangs between the legs like a round knob.

**No letters in the pictures.** "F C A SS" was tried: "A" next to "SS" reads as a rude word, and a big "SS" beside a dark sun with rays can be taken for a hate symbol.

**Keep out:** devils in any form (the one exception is the new main thumbnail, which the person asked for on 28 December), the horned statue in Kiln Deep (view at turn 180), the open Blank Book, anything from other games or series.
