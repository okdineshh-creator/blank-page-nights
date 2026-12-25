# Sound: how it works, how to change it, what is open

For whoever goes on with the sound and music of Blank Page Nights. State: 25 December 2026, 09:15 IST. All tools here were tried in an empty copy of the repository.

## 1. State

- Every sound and song is our own, made in code by the recipes in `make/`. No samples, no licences, nothing from another game. Keep it that way: the owner asked for it.
- Eleven files are on the owner's Roblox account, and their numbers stand in `Sounds.files` in `src/shared/Content/Sounds.luau`. Version 16.4 is the first version with them. In Studio they are heard and give no red line.
- **The files in `upload/` are closed.** All times in the game point into them. Never pack or change them again (`bpn-effects-1` to `7`, `bpn-places`, `bpn-music-5`, `6`, `7`). `bpn-music-1` to `4` and the zip files are old and not used.
- They belong to the account that uploaded them. If the game is ever published under a group or another account, they have to be uploaded again there: [HOW_TO_UPLOAD.md](HOW_TO_UPLOAD.md), then `python3 sounds/make/fill.py . "bpn-effects-1=123 bpn-effects-2=456 ..."`.
- `Sounds.luau` has 185,000 characters. Roblox takes 200,000 in one script. Before it gets near, move `Sounds.words` or the music into a file of its own.

What the owner said about sound: "Add more sound effects", "sound effect should be nice, sizzling, cooking, pressure, and boom", "swarm soundeffects", bass and aura after minutes of grinding "to show off", "visuals first, then crazy sound" for the trailer. The style we settled on is serious and epic: war drums, bronze bowls, choir, no chimes. Music lies 5 to 9 dB under the fight.

## 2. Which file does what

| File | What it does |
|---|---|
| `src/shared/Content/Sounds.luau` | every name, its file and times, loudness, layers. **Written by `make/pack.py`**, never by hand, except the numbers |
| `src/client/Controllers/Sound.luau` | plays them: 14 at once (8 on the Light setting), heard to 220 studs, music, silence, slow motion |
| `src/client/Controllers/Screen.luau` | shake, flash, slow, speed lines, and the Light and Flashes switches |
| `src/client/Fx/Common/Heard.luau` | everything that sounds by itself: voices, steps, rounds, bosses, loot, going home |
| `src/client/Fx/Common/Feel.luau`, `gates.luau`, `Bass.luau` | effects that start by themselves, walls and boss phases, the bassline of the grinding aura |
| `src/client/Fx/Spells`, `Fx/Common`, `Fx/Bond.luau` | the spells of all elements and the shared effects |
| `sounds/make/words.py` | the words, and all sounds that are built out of other sounds. This is the file you will change most |

## 3. Playing a sound

- In an effect a sound is a cue: `{ 0.4, "sound", "any.slam" }`, or on a blow `{ "hit", "sound", "dob.boom" }`, also `"each"`, `"first"`, `"last"`, with `after = -0.5` for the way up to a blow. In code: `Sound.play("any.slam", { at = place, volume = 1, pitch = 1 })`, where `at` may be a function that is followed.
- A name is a row of `Sounds.list` ("dob.boom"), or `<anybody>.<word>` with a word from `Sounds.words`: "kiteDuke.gather" plays the sound of the word `gather`, a little higher or lower for each creature.
- A cue has no pitch and no loudness. If you need another one, give the sound a second name (chapter 4).
- Every blow sounds on its first millisecond. Put the cue exactly on the blow, and start run-ups earlier.
- Two sounds with the same name in the same moment: only the first one plays.
- Special names, for the player whose blow it is: `hush` (0.22 s of real silence before a great blow), `hush.long` (0.42 s), `time.stop` (the music runs down like a held record, everything that hums goes silent) and `time.go`.
- Sounds that go on (`seconds = 4`): `ground.<element>`, `seal.hum`, `<devil>.aura`, `forge.heat`, `forge.simmer`, `forge.boil`, `forge.strain`. Asked for again in time they simply go on.
- While a file is still loading, or if Roblox refuses it, a plain built-in sound stands in, and Output names the file.

## 4. A new or a stronger sound, without a new recording

1. Add a row to `make/words.py`, for example
   `_blow("dob.boom.big", "any.boom.big", 0.85, 1.15, 2, 7, [("blow.slam", 0, 0.7, 0.8), ("any.cymbal", 0, 0.8, 0.6)])`:
   name, recording, pitch, loudness, how many at once, importance, layers (sound, seconds later, pitch, loudness). `skip=0.2` leaves out a run-up.
2. `cd sounds/make && python3 pack.py ../..` writes `Sounds.luau` again and keeps the asset numbers. Needs `pip install numpy scipy numba` and ffmpeg.
3. `python3 names.py ../..` lists names that nobody knows. Five are always there and harmless: blade, burst., forge., step., world.
4. Type check, build, then the test that fits (chapter 6).

Nobody here can listen, only measure. `weigh.py` says how loud a blow is: about -8 to -10 dB for great ones, -12 to -15 for rows of small ones, with weight below 150 Hz.

## 5. A new recording

Only if chapter 4 is not enough, because the owner has to upload a file for it. Write a recipe (see `effects.py`, `devils.py`, `tenfold.py`), `python3 render.py <name>`, then `pack.py`: it goes into a new file, `bpn-effects-8`. Until that file has a number, give the row a `spare` name that plays instead. Then `freeze.py`, `onset.py save`, and the new file into `sound-check.txt`. Files are at most 7 minutes long.

## 6. Tests

From the main folder, after `rojo build default.project.json -o dist/game.rbxl && lune run tools/world/bake dist/game.rbxl`. Each takes 20 to 80 s and prints what was asked for, what was not played and unknown names.

| Command | Answers |
|---|---|
| `lune run sounds/make/devil halfpast` | one devil: every sound of all attacks and the ultimate, against its blows |
| `lune run sounds/make/attacks dob,crackbell [low]` | every attack of a boss by itself. `!!` = was not played |
| `lune run sounds/make/rows`, then in `sounds/make` `python3 weigh.py /tmp/rows.json list.txt` | how heavy these attacks sound (list.txt = what `attacks` printed) |
| `lune run sounds/make/boss 3 captain 12 full log` | a whole boss fight, level 1 to 6, `mid` or `captain`, seconds for each phase |
| `lune run sounds/make/fight 1 full fire` | a normal fight, minutes, `full` or `light`, element |
| `lune run sounds/make/race`, `stroll`, `grind`, `clock`, `events`, `goeson time`, `ten with halfpast` | speed run, aura walk, grinding aura and its numbers, stopped time, walls and loot, endless sounds, borrowed names |
| `lune run sounds/make/numbers <file.rbxl>` | do all asset numbers stand in a packed place file |

## 7. The owner's ten devils

Each has its own sounds, none shared, already uploaded. Their effects put the cues on the frames, see `docs/TEN.md`. All have `kid`, `cry`, `growl`, `roar`, `aura`, `transform` (fits the 1.25 s change) and `risen`.

| Devil | Its words | State |
|---|---|---|
| deadweight | rubble pebble claw pull crush crush.big hole tear shut burst orb laugh | done, tested |
| halfpast | tick tock stop hand freeze dial stick strike break | done, tested |
| strikethrough | draw cut slash strike swords cuts line | sounds ready |
| quillflock | caw feathers talons quills swarm wings moon burst | sounds ready |
| bottomwell | puddle rise coil spikes deep ring burst | sounds ready |
| rimejaw | crunch hammer ice blizzard jaws shatter | sounds ready |
| snuffwick | out light staff bell vortex dark ember drop crack burst | sounds ready |
| blockquote | cube over fist sever frame tiles press burst | sounds ready |
| proofglare | blink caught stare ribbon bind open sky shut burst | sounds ready |
| lastword | whisper word shock rip scream letters stamp sew | sounds ready |

Seconds from the beginning to the peak, so start them earlier: pull 2.0, press 1.7, ring 1.75, bind 1.5, dark 1.45, rip 0.75, letters 2.5, moon 1.9. Long ones: hole 4.3, tear 4.3, orb 3.4, laugh 2.0. `make/ten-mix.txt` shows them all with times.

## 8. Sound under a film

`scoremix.py list.txt - film.mp4 out.mp4` lays sounds and songs under a film: each line is second, tab, name. The first lines of the file explain it, `*-film-mix.txt` are finished examples. Aim at -14 LUFS, a breath of silence before the greatest blow, and the strongest bar of the song on it. For a film of the real game see `docs/SETUP.md`, chapter 5.

## 9. Open

1. The owner has not said yet whether the bass of the grinding aura is right, stronger or softer. It is one number: `volume` of `aura.bass` in `words.py`.
2. Bosses, grinding aura and the two devils were heard by nobody in Studio yet. Listen there first: wall burst, first boss at half health, five minutes on the hill.
3. The other eight devils need their cues when their effects are built. Run `devil <id>` on each.
