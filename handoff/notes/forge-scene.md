# The forge and the Endless Library: the scenes of what a player gets

*State: 25 Dec 2026. The rules behind it: `forge-and-loot.md`. The pages around it: `screens.md`.*

**Files:** `src/client/Library`, `tools/library`.

- One scene for everything a player gets. Vessel of torn pages = ally knights only. Altar = grimoires. Forge = beasts F to SS, forged grimoires, and devils (own long scene, they bring their book). The server decides before it starts (`Library.Result` at the top of `init.luau`). Skip always works. "Reduced flashes" and weak phones get a calmer version.

## The 3D forge
The wishes: it must not look like a document, emblems are dragged in, live dials, interactive and rewarding, "use 3D and animation should be crispy, sound effect should be nice, sizzling, cooking, pressure, and boom, it's done. Do not actually use these words". So the words sizzle, cook, pressure and boom never appear on screen.
- Order: lay in, heat, strike, pressure (letters climb F to SS), total silence, burst, card.
- `Forge.luau` = clock, camera, hammer, pressure. `Hearth.luau` = bowls and the piece under the finger. `Handle.luau` = the calls of the screens while it is open (`Library.forge(ready)`). `Library.holds()` = the forge is open, `Library.busy()` = a show runs. Light, camera and keys belong to the scene in both cases.
- "Forge another" shows only when the server sends `result.again`.
- The first forge is a lesson: `Reveal.first = true` starts it. Four bowls. Steps 1 and 2 (drag, hold) are in the screens, 3 "Strike it" and 4 "Tap to open" here. Nothing goes on by itself, a drawn hand shows where to tap.

## Devils in it
- A row in `Library/Ranks.luau`. Overlord, Naberius: `DEVILS`, drawn in `Devil.luau`.
- The ten: table `TEN` in `Ranks.luau`, one file each in `Library/Ten` (great eye, hands, small eyes, torn floor, backdrop, things in the air, own sounds). `look.ink` = everything around it loses its colour, red only for deadweight, halfpast, strikethrough, snuffwick, proofglare, lastword. The great eyes are our idea out of the owner's list, picture `pictures/library/ten-devils-eyes.jpg`, shown to them, no answer yet.
- Deadweight and Halfpast are finished in it (`pictures/library/deadweight-in-the-forge.jpg`, `halfpast-in-the-forge.jpg` beside it). For each of the other eight: put its file on `open` in a play plan, look at it (normal, `studio`, `low`, `calm`), run "ten devils <id>" and "real <id>" (the server brings it).
- A devil enters with its own clip "roar" (cue at 0.56 = the beat), else "appear". Nothing of its aura may cover face and chest until 1.8 s of it. Auras need the camera (`Zoom.eye`), or the light covers the body. Around ink devils nothing glows brighter than 0.44, light, blast and drops stay behind them, and the white overlay is only 0.3. Weak phones have no lamps: more sun there.

## Light in Studio
Worked out in `Canvas.luau` (shine = neon, paint = the rest, Lamp, lighting). Turn numbers there and nowhere else. `studio: true` in a play plan draws that look. Seen in the real Studio (14.2): right, no red line, 37 pictures a second, longest pause 69 ms.

## Check without Studio
- `tools/library/test.sh` runs all 31 groups (6 minutes, four at a time), or single ones by name. "real" goes through the server code.
- Pictures and films: `lune run tools/library/play plan.json scene.json`, then `node tools/library/shoot.js`. How a plan is written: top of `play.luau`, examples in `handoff/extra/library-plans`. `mix.py` lays the game's sounds under the film.
- In Studio: K plays a sample (the newest of the ten devils first), J the long version a player sees once.

## Learned
- A beast higher than 13.5 studs is made smaller (`reach` in `Wins.luau`). Dark monsters need a darker hall (`grim` in `Show.luau`).
- Colour tables given to particles must be the same table every frame. No pieces of size zero. Pale neon burns out unless it is a thin line. Round frames need `LineJoinMode.Round`.
- Beside a notch `Camera.ViewportSize` is too small: measure only with `Overlay.size()`.
- After a phone was in a pocket the first frame is minutes long: always limit it.

Untested: real phones, notch, sound by ear, the ten devils in the real Studio.
