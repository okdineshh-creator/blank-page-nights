# Cut 3 (25 Dec, current)
Film: blank-page-nights-trailer-v3.mp4 (48.6 s). Logo: logo/. Cut list: source/tools/trailer3.py. Sound: source/sound/cut3/mix3.py.
Waiting for the person's opinion. Nothing uploaded. Everything below is about cut 2.

# Trailer, state on 25 Dec 2026, 10:00 IST

**Finished and posted: `blank-page-nights-trailer.mp4`** (cut 2, 1404 pictures = 46.8 s, 30 a second, 1920x1080, with sound). Picture alone: `trailer-2-silent.mp4`. Sound alone: `sound/trailer-sound-46s.wav`, made by the thread "Build sound and hit effects" from `source/cues.json`. `trailer-silent.mp4` is the old first cut, `trailer-2-with-sound.mp4` an earlier copy with a title that stands still. Waiting for the person's opinion. Nobody has listened to the sound yet, it was only measured.

New sound under the same picture:

    ffmpeg -i trailer-2-silent.mp4 -i sound/trailer-sound-46s.wav -map 0:v -map 1:a -c:v copy -c:a aac -b:a 320k -movflags +faststart blank-page-nights-trailer.mp4

## What the person asked for (25 Dec, 09:35 IST) and where it is
- No repeats: 5 quick grimoires instead of 14, 4 spells, 2 hammer blows, 4 ultimates with ink in their own colours, 3 lands, 3 bosses, no shot twice.
- A devil instead of the purple knight in the forge: Deadweight, pictures 384 to 461 (`pictures/dead.tar`, plan `source/specs/dead_plan.json`).
- Own transition for every change of scene: `source/tools/trans.py`, 22 in the film (the flight through a barrier three times, all others once).
- Logo, "Play now on Roblox", "On any device" at the end, reached through the eye of the moon: `card()` in `source/tools/trailer2.py`.
- Zoom sound on every widening view: 18 entries of kind "zoom" in `source/cues.json`.

## How to change something
1. Unpack `pictures/*.tar` into `/home/claude/trailer/out/final/`, `source/` into `/home/claude/trailer/`.
2. The whole film is one list in `tools/trailer2.py`. `stills out.jpg 0,30,70-90` draws single pictures, `cues out.txt` the list for the sound, `film out.mp4 18` everything (70 seconds).
3. Check: `tools/flicker.py film.mp4` (never more than 3 flashes a second), `tools/look.py film.mp4 sheet.jpg 9 13` (one sheet of the film, names pictures that stand still).

## Still open
- A second cut for the Roblox page without devils, recorded in the real game (Roblox takes only real gameplay there, up to 60 s, under 100 MB).
- Nothing was uploaded anywhere.
