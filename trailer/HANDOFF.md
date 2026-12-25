# The trailer of Blank Page Nights: state and how to go on

> **Newest (25 Dec, 10:00 IST): the film is finished as cut 2, `blank-page-nights-trailer.mp4`, 46.8 s with sound. Read STATE.md first. Where this file says trailer.py, 1608 pictures or 53.6 s, it means the older first cut; the final list is `source/tools/trailer2.py`, the transitions `source/tools/trans.py`.**

Last change: 25 Dec 2026, 09:23 IST, by the thread "Make the game trailer".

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

## Order of the film (1920x1080, 30 pictures a second, 150 beats a minute = 12 pictures a beat, 53.6 s)
The film is one list: `source/tools/trailer.py`. `source/cues.txt` (and .json) says picture by picture what happens; it is written from that list and the sound is laid from it.
1. Hook in slow motion, pictures 0 to 131: the bell falls towards the player. Then 4 pictures of ink.
2. "Choose your grimoire" 136: fifteen grimoires faster and faster, then six great spells (fire, whirlwind, ice, lightning, bell, paper cranes).
3. "Forge your beast" 315: emblems, bellows, three hammer blows, the letters climb, total silence 467 to 491, burst 492, the Gatewarden.
4. "Unleash it" 546: nine ultimates, every one with the game's own black and white picture on a beat.
5. "Six lands" 806, "Twelve bosses" 914 (five of them).
6. "Break every barrier" 1011, "Train harder" 1055 with the aura walk, then back to the hook 1118: the bell lands, the Duskwyrm bites.
7. Black, "The devil heard you" 1188, ten eyes 1260, all ten 1350, then the person's clip in front of our castle 1380, "They are coming" 1472, silence.
8. Title 1524: "Blank Page Nights", "Forge a Beast". At 1584 the moon turns out to be an eye. Black at the end, so the film can loop.

## Where things are
- `source/` = tools, plans (specs), words, barriers, cut-out scripts. `pictures/<shot>.tar` = finished pictures in full size, named by picture number.
- They expect to live in `/home/claude/trailer` (tools, specs, matte, walls, words, out/final/<shot>/0000.jpg) beside a working copy of the game in `/home/claude/bpn16` (tools/get.sh), with `tools/director.luau` copied to `bpn16/tools/lune/`.
- The training hill of version 16 needs a newer working copy (`/home/claude/bpn17`, director in `source/bpn17/director.luau`, start it with `tools/run17.sh`).
- Lands: in the working copy `lune run tools/world/look <area> out/world/<area>[_night].json 100 4 <sunset|night> 20 0.1` (also with 0 instead of 4 = barriers whole, then `tools/walls.py`).

## How to draw
1. A plan in `tools/plan_*.py` writes `specs/<shot>.json` (helpers in `shotlib.py`, all keys are explained at the top of `director.luau`, `cams.mjs` and `film.cjs`).
2. `tools/run.sh <shot>` plays it through the real game code on its own slow-motion clock and works out the camera. `NOSIM=1` = only the camera.
3. `tools/peek.sh <shot> 0,10,20` = small pictures on one sheet. `tools/final.sh <shot> from to 1920 1080` = full size (about 2 s a picture with one browser); `tools/queue.sh out/queue.txt` works through a list, two of them side by side.
4. Forge and eyes come from the game's own film tool: `tools/forge_all.sh`, `tools/eyes.py`, `tools/eyes_all.sh`, drawn by `tools/forge.cjs`.
5. Devils: `matte/matte.py clip out start end` cuts them out, `tools/devils.py face|wings|clash|fists` sets them in front of our castle at night. `tools/wick.py` draws Snuffwick's eye round, `tools/night.py` makes the picture with all ten eyes and the title night whose moon opens.
6. Words: `tools/words.py`, then `node tools/words.cjs words/list.json`.
7. Cutting: `tools/cutlib.py` (colours, ink pictures, words, bars, encoder), example `tools/peek_film.py`; the whole film is `tools/trailer.py` (`stills`, `cues`, `film`; the top of the file explains it).
8. `tools/flicker.py film.mp4` looks for flashes that come too fast. `tools/save.sh` copies everything here.

## What is missing
See the last lines of `STATE.md` beside this file; it is written new at every step.
