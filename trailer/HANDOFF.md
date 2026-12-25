# The trailer of Blank Page Nights: state and how to go on

Last change: 25 Dec 2026, 09:00 IST, by the thread "Make the game trailer".

## What the person wants (their words)
- 07:40 IST: "The whole trailer should start in slow-mo, then go into full crazy camera action and a full showcase of the whole game. The hook should come in right at the start ... Work on the visuals first, then add sound effects all over. Let's make this trailer crazy. I'm also adding one video. Maybe you can change the background and work with it."
- 07:34 IST: "add these things also in trailer the devil heard you as a teaser type", "with crazy sound effects" (picture: library/ten-devils-eyes.jpg).
- 08:35 IST: "Please don't force anything in the trailer. Everything should feel natural and fully complement the game's features, scenes, and literally everything else about the game".
- 08:51 IST about sneak-peek.mp4: "yooo that was so good". Keep that style.

## Rules
- Two films: this one for YouTube, TikTok and Discord (with the devil teaser). The Roblox page needs a second one without devils, recorded in the real game, because Roblox only takes real gameplay there (at most 60 s, 1920x1080, under 100 MB, 16:9).
- Nothing is uploaded or published by us. Everything is our own, except the person's own clip `hf_20261225_000533_...mp4` (Deadweight, kid against adult), which only appears in the teaser.
- Never in the film: other devils than the eyes and that clip, Overlord, Naberius and their books, the horned statue in Kiln Deep (`clear` in the plans takes it out), the open Blank Book, the letters SS (above all not beside the Duskwyrm's eclipse; never call it a black sun), the "Skip" button.
- Duskwyrm, Archfiend Drake, Hollow Stag and Colossus follow the player home after a boss. From the forge come only the ranked beasts, so the Gatewarden (S) breaks out of it.

## Order of the film (1920x1080, 30 pictures a second, 150 beats a minute = 12 pictures a beat, about 52 s)
1. Hook in slow motion, 130 pictures: shot `hook`, then 4 pictures of ink (black, white, red).
2. "Choose your grimoire": `c_00` to `c_14` (6 6 5 5 4 4 4 3 3 3 3 3 3 3 17), then spells `s_fire s_water s_frost s_storm s_sound s_glass`, 18 each.
3. "Forge your beast": `forge` 40-52, 130-142, 236-248, strikes at 293, 338 and 390, letters 424-501, strain 534-563, silence 564-582, burst 582, the Gatewarden stands 598-644.
4. "Unleash it": `u_gatewarden` 56-68, `u_shardtail` 36-60, `u_drownlight` 56-68, `u_veilstalker` 46-58, `u_hellmaw` 36-54 and 70-76, `u_hollowstag` 28-42 and 58-80, `u_archdrake` 36-50 and 56-78, `u_colossus` 40-54 and 60-82, `u_duskwyrm` 26-50 and 60-84.
5. "Six lands": `f_chimewick f_paperwood f_kilnDeep f_saltstair f_kiteReach f_mirrorwinter`, 16 each. "Twelve bosses": `b_kilnjaw b_tide b_duke b_frost b_crease`, about 19 each.
6. "Break every barrier": `run`; training; `aura`; then `payoff` (the bell lands, the Duskwyrm breaks it).
7. Black, "The devil heard you", the ten eyes (`eye_<devil>` from picture 57, faster and faster), all ten at once, silence, then the person's clip cut out and set in front of our castle at night, "They are coming", white flash.
8. Title "Blank Page Nights / Forge a Beast".

## Where things are
- `source/` = tools, plans (specs), words, barriers, cut-out scripts. `pictures/<shot>.tar` = finished pictures in full size, named by picture number.
- They expect to live in `/home/claude/trailer` (tools, specs, matte, walls, words, out/final/<shot>/0000.jpg) beside a working copy of the game in `/home/claude/bpn16` (tools/get.sh), with `tools/director.luau` copied to `bpn16/tools/lune/`.
- Lands: in the working copy `lune run tools/world/look <area> out/world/<area>[_night].json 100 4 <sunset|night> 20 0.1` (also with 0 instead of 4 = barriers whole, then `tools/walls.py`).

## How to draw
1. A plan in `tools/plan_*.py` writes `specs/<shot>.json` (helpers in `shotlib.py`, all keys are explained at the top of `director.luau`, `cams.mjs` and `film.cjs`).
2. `tools/run.sh <shot>` plays it through the real game code on its own slow-motion clock and works out the camera. `NOSIM=1` = only the camera.
3. `tools/peek.sh <shot> 0,10,20` = small pictures on one sheet. `tools/final.sh <shot> from to 1920 1080` = full size (about 2 s a picture with one browser); `tools/queue.sh out/queue.txt` works through a list, two of them side by side.
4. Forge and eyes come from the game's own film tool: `tools/forge_all.sh`, `tools/eyes.py`, `tools/eyes_all.sh`, drawn by `tools/forge.cjs`.
5. Devils: `matte/matte.py clip out start end` cuts them out, `matte/comp.py` sets them in front of a background.
6. Words: `tools/words.py`, then `node tools/words.cjs words/list.json`.
7. Cutting: `tools/cutlib.py` (colours, ink pictures, words, bars, encoder), example `tools/peek_film.py`; the whole film is `tools/trailer.py`.

## What is missing
See the last lines of `STATE.md` beside this file; it is written new at every step.
