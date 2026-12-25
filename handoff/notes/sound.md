# Sound and music

*State: 25 Dec 2026, version 16.4. **Read `sounds/README.md` first**, it is the main page. Here are the details behind it. The cloud can only measure, only somebody in Studio can listen.*

**Files:** `src/shared/Content/Sounds.luau`, `src/client/Controllers/{Sound,Screen}.luau`, `src/client/Fx/Common/**`, `src/client/Fx/Spells/**` (not water), `sounds/make` (recipes and tools), `sounds/upload` (the eleven finished files).

## Uploaded files
- All sounds and music are our own, no samples, no licences. The owner asked for no other game's sounds.
- All **eleven** files (bpn-effects-1 to 7, bpn-places, bpn-music-5, 6, 7) are on the owner's Roblox account, Roblox loads all of them, their numbers stand in `Sounds.files`, since version 16.4. The files in `sounds/upload` are closed: **never change or pack them again**, all times point into them (`sounds/make/uploaded.json`).
- Audio must belong to the account or group that owns the game: published under a group, the files would have to be uploaded again there. Free: 100 files in 30 days, 2,000 with an ID-verified account.
- For another account: `python3 sounds/make/fill.py <project> "bpn-effects-1=123 ..."` writes new numbers (only if all eleven are right), `sounds/sound-check.txt` checks them in Studio, by hand: `sounds/HOW_TO_UPLOAD.md`. While a file loads or when it was refused, Roblox's own plain sounds stand in (PLAIN in `Controllers/Sound.luau`, Output says which).

## Playing
- `Sound.play(name, { at, pitch, volume, seconds })`, `at` may be a function that is followed. Cue in an effect: `{ time or "hit"/"each"/"last", "sound", "name" }`. A cue has no pitch: give the sound a second name in LENT instead.
- At once: 14 sounds, 8 on Light, heard up to 220 studs away. The old music goes on until the new one has loaded.
- Names: "<creature>.<word>", or a plain word from `Sounds.words`. `python3 sounds/make/names.py <project>` lists names nobody knows (7 are always listed and harmless: blade, burst., forge., hush, hush.long, step., world.).
- Sounds that go on: `{ seconds = n }` for fire.crackle, forge.heat/simmer/boil/strain, ground.<element>, seal.hum, <devil>.aura, stroll.hum. Asked for again at the same place in time they simply go on, without a dip.
- `Sound.stop(name)`, `Sound.level(name, volume, pitch?)`, `Sound.duck`, `Sound.hush(seconds)` = real silence. Cue `{ t, "sound", "hush" }` = 0.22 s of silence before a great blow, "hush.long" 0.42 s.
- `Sound.slow(speed)` slows the music and lets the hall ring (aura walk 0.85), `Sound.lesson()` for the slow motion lesson, both go back by themselves. `Sound.song()` = song and its beat, `Sound.ago(name)`.
- Forge: forge.sizzle, simmer, boil, strain, groan, steam, rivet, climb (2.0 s), climbShort (1.0 s), cool, burst.F to burst.SS, burst.devil. Rebirth: reborn.scene (5.2 s), reborn.quill. First devils and gargoyle, imp: "<id>.cry/roar/growl/kid", devil.turn (1.6 s) then devil.risen, devil.back, bond.marks/wings/armour/full.
- Tier beasts, Hivecrown and others borrow voices at another pitch (BORROWED, LENT in `sounds/make/words.py`).

## Effects for all
- `Feel.at(id, place, color)` plays a shared effect with its sound: hit, slam, launch, finish, levelUp, touch, forge.hit, forge.F to forge.SS, forge.devil. The swarm is `Fx/Common/blot.luau`.
- `S.hit(c, i)` finds who is struck by blow i. Real particles: `Fx/Common/Soft.luau` (`S.soft`). `S.glyph` and `S.letter` = our own ink script, never real runes. `S.cracks` has a `thin` option.
- Great moments look serious with glow, not flat shapes: `S.flare`, `S.flood`, `S.wave` with an edge. No thick rings with black borders. At most 2 flashes a second.

## What sounds and shows by itself
Files `Fx/Common/Heard.luau` (sound that starts by itself), `Feel.luau` (effects), `gates.luau` (barriers, bosses), `Bass.luau`.
- Barriers: cracks at 0.67, 0.34 and 0.1 of the round's health, the burst 0.35 s after the last enemy. Each crack plays once, from the second on also barrier.strain.
- Bosses: `Heard.pass` lets the wind of rings and sweeping arms move with them, loudest when they reach the player. Big single blows get boss.rise. boss.open is the bright sign that a boss is out of breath. New phase: short stop, boss.break, one second later boss.rage and the boss's own voice, deeper and louder.
- Blows of the twelve bosses: each has layered sounds of its own, rows `_blow(...)` in `sounds/make/words.py`, names "<boss>.<word>" (Grandmother Crease: "crease."). Layers use blow.slam, blow.thud, blow.stab, blow.wind, blow.wave, because a second any.slam in the same moment is not played. Aim at the blow: about -8 to -10 dB for the great ones, -12 to -15 for rows of small ones. `attacks.luau <boss,boss> [low]` lists every sound against its blow ("!!" = not played), `rows.luau` and `weigh.py` measure the loudness.
- A cue with a negative `after` is the way up to a blow. `pack.py` keeps its run-up whole; a sound that is only played on the blow loses it (`Sounds.late`). A borrowed row says itself what it leaves out (`skip`).
- Aura Walk: stroll.on, stroll.step, stroll.hum, music at 0.85. Roblox's own footsteps of other players are at 0.3, and 0 while they walk like that.
- Lesson of the first fight: `Camera.luau` calls `Sound.lesson()` while `Tempo.rate` is below 1: slow.in, slow.out, one deep breath, heartbeat.
- Grinding aura: `Bass.at(place, step 1 to 4, ...)` plays the bassline on the beat of the running song (aura.tap, aura.bass, aura.full, aura.step). train.pop = one note for each jumping number, several run up the scale; train.hop = tick on the stone. Asked the owner "right, stronger or softer?", no answer yet.
- Speed run: Heard sets `Sound.fast` and `Screen.fast` while `Run.race` is on, one bowl per wave (race.wave), race.wind, boss song from the 4th wave on.
- Also: voices, footsteps, music by round, winning, clock, loot, landing, going home, a beast that follows you home.
- Tests: `tests/phone`, `tests/forms`, `tests/race`, and in `sounds/make` (*.luau): fight, `boss <level> <mid|captain> <seconds per phase>`, stroll, race, bass, goeson, events, `ten with|without <ids>`. Run them after a build; they print every sound asked for, what was not played and unknown names.

## Making a sound
Everything lies in `sounds/make` (Python with numpy, numba, scipy; ffmpeg).
- **Without a new recording, and that is the way for everything after the upload:** LENT in `words.py` gives a new name to pieces of a sound we have, with its own pitch, loudness and `chain` (many at once come as a run up the scale). `"like": True` also takes over how the lent sound is played. `also` plays other sounds with it, each with its own pitch and volume. BORROWED gives a whole creature the voices of others.
- A new recording needs a **new file** bpn-effects-8 (`pack.py` still writes new names into effects-7, change that first) and a new upload to the owner's account.
- `render.py` makes sounds (recipes in effects.py, creatures.py, monsters.py, devils.py, tenfold.py, aura.py, ice.py, tide.py, dark.py, anvil.py ...), `epic.py` and `epic2.py` the songs, `places.py` the background life of the lands. `pack.py <project>` cuts everything into the long files and writes `Content/Sounds.luau`.
- A name that stands in LENT and also has its own recipe plays the borrowed sound as "old.<name>" until its own file is uploaded (key `spare`).
- Sounds that go round: the filters must see them three times in a row (ROUND in `render.py`), or there is a tick at every turn. SEAM in `pack.py` moves the turning points inside a closed file.
- `onset.py <project>` finds sounds whose blow comes late, WHOLE in it names sounds that must keep their run-up. `compare.py <project> <file>` checks every piece against its recipe, `freeze.py Sounds.luau <file>` closes a file.
- Style: serious and epic, war drums, bronze bowls, choir, no chimes. Music sits 5 to 9 dB under the fighting.

## Sound under a film
- `scoremix.py list.txt - film.mp4 out.mp4 [place]`, the list has second, tab, sound name. It also knows music with a start second, silence, `duck` with an own level, and `gain` for the whole. Finished examples: overlord-, naberius-, beelzebub- and ultimates-film-mix.txt. Aim: about -14 LUFS, real silence of 0.2 s before the greatest blow, the strongest bar of the song on it.
- The sound of the real game under its own film: `tools/battle.sh` writes down every sound that plays, `tools/view/sound.py` lays them under the film (`docs/SETUP.md`, chapter 5).

## Sounds of the owner's ten devils
- Each has its own sounds, none shared between two devils, all in bpn-effects-7. Names "<id>.<word>". All have kid, cry, growl, roar, step (only for devils that really walk), aura (quiet, goes round for the Kid), transform and risen (`Controllers/Forms.luau` plays them).
- deadweight: rubble pebble claw pull crush crush.big hole tear shut burst orb laugh. halfpast: tick tock stop hand freeze dial stick strike break. strikethrough: draw cut slash strike swords cuts line. quillflock: caw feathers talons quills swarm wings moon burst. bottomwell: puddle rise coil spikes deep ring burst. rimejaw: crunch hammer ice blizzard jaws shatter. snuffwick: out light staff bell vortex dark ember drop crack burst. blockquote: cube over fist sever frame tiles press burst. proofglare: blink caught stare ribbon bind open sky shut burst. lastword: whisper word shock rip scream letters stamp sew.
- Every hit starts on its first millisecond: put the cue exactly on the blow. Run-ups, start them earlier: pull 2.0 s, press 1.7, ring 1.75, bind 1.5, dark 1.45, rip 0.75, letters 2.5, moon 1.9. Long ones: hole 4.3 s, tear 4.3, orb 3.4, laugh 2.0.
- For Halfpast: cue `{ t, "sound", "time.stop" }` lets the music run down like a held record and silences wind, fires and every hum within 0.4 s, `{ t, "sound", "time.go" }` lets all run on (by itself after 8 s). For the ultimate, not for the ordinary freeze.
- Test for one devil: `sounds/make/devil.luau <id> [other]` lists every sound of all attacks and the ultimate with time, length and end, and marks what was not played. Example of all cues with times: `sounds/make/ten-mix.txt`.
- When a scene needs other lengths, add LENT rows in `words.py`, no new recording.
