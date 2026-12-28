# The new main thumbnail (28 December 2026)

There are two versions. The newest one has a real devil from the game, because the person answered the first one with "Use a better devil." They approved it on 28 December, 23:50 IST, and it is `ready-to-upload/thumbnail-1.png`.

The painted faces are made once before anything else: `python new/face.py new/tex/face` and `python new/dface.py new/tex/devil` (the `.npy` files are not in the repository, because they are big and come out the same every time).

## Version 2: hero against the Infernal Overlord

1. `d5.json` holds the choices (his head, his hand, horns, crown, fire). `python new/dev.py new/d5.json` works out the poses and writes `dev.json`.
2. `new/draft.sh new/d5.json` gives a draft with the logo (`new/sk/s_logo.jpg`) and the comparison with big games at phone size (`new/sk/small.jpg`), about 40 seconds.
3. `new/full.sh dev2 64 .03 new/dev.json`, then the logo as below.

| File | What it does |
|---|---|
| `dev.py` | builds the scene, turns his head and hand towards the viewer |
| `devil.py` | his head, hair, horns, crown, jaw spikes and claw, drawn finer than the game's blocks but after the same design; the body is the game's |
| `dface.py` | paints his face: `python new/dface.py new/tex/devil` |
| `finish.py` | has the red fire (`kind: "hell"`), dark smoke behind him (`gloom`) and light from the eyes (`flares`) |

What made him look weak at first, so it does not come back: a round head with a flat snout and slits looks like a lizard, claws that point straight at the camera cannot be read, and an ogre without a mouth is no devil. Check face, horns and claws at 200 pixels before showing a picture.

## Version 1: hero against the ice ogre

Hero with a burning fist, the ice ogre Frostmaul at the size it has in a fight, the Hearthbook between them.
Made with the real models of version 17.1. My own: the hero's head, hair and gloves (in the game every player brings their own avatar), fire, ice flames, light and sky.
Slightly changed on the ogre for a clear face: the metal of the skull is darker, the eyes are a little larger.

Needs everything that is described in `studio/README.md` (Blender through bpy, the poser, the fonts). All of this lives in `~/gp/new`.

1. `v.json` holds the choices (where the head is, where it looks, where the book is). `python new/main.py new/v.json` works out the poses and writes `main.json`.
2. Quick look: `SPP=12 NOISE=.12 J=1 python new/sketch.py new/main.json new/sk/m1.jpg 1280 720 1 s` (about 30 seconds). One part only: `new/crop.py`.
3. Full size: `new/full.sh main1 64 .03`, gives `new/out/main1.png` without the logo.
4. Logo: `node new/logo/logo.cjs new/logo/a.png a`, then `python3 new/logo/put.py picture.png new/logo/a.png out.png .515 .735 .335`.
5. Next to the big games and at phone size: `new/small.py`.

| File | What it does |
|---|---|
| `hero.py` | head, hair, glove, pages, ice splinters and the better materials, runs inside `cyc.py` |
| `face.py` | draws the face |
| `solve.py` | finds joint angles from places in the picture |
| `finish.py` | sky, fire, ice flames, glow, outline, colours |
| `s1, s6, s7, s8.py` | older scenes, `main.py` takes the hero's pose, lamps and fire lines from them |
