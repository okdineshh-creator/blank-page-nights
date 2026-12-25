# Sounds and music: how to put them into the game

Ten files, all made for this game in code. No samples, no other game's sounds, no sound library, so there is nothing to license.

**Which files do you need?**

| What you have uploaded so far | Upload now |
|---|---|
| Nothing | all ten, `bpn-sounds.zip` |
| The nine files from 25 December, 02:00 (with `bpn-effects-4` and `bpn-music-7`) | only `bpn-effects-6.ogg` |
| The first set from 25 December, 01:00 (without `bpn-effects-4`) | the five in `bpn-sounds-extra.zip` |

Files you have already uploaded have not changed and stay valid. `bpn-music-1` to `bpn-music-4` are no longer needed. If they are uploaded, they do no harm.

## What to do in Roblox Studio

1. If the game is playing, press **Stop**.
2. Open the **Asset Manager** and press **Import**. Pick all the `.ogg` files at once and keep their names.
   Use the account (or group) that will own the published game. A game may only play audio of its own owner.
3. Wait until every file has a green check mark. Roblox checks new audio first, so this can take a few minutes.
4. Double-click each file in the Asset Manager. A Sound with its name appears in Workspace.
5. Open `sound-check.txt`, copy the whole line, paste it into the **command bar** and press Enter.
   The Output window says OK, MISSING or NOT READY for each file, and prints one line with all the numbers.
6. Send that line to Claude. The numbers then go into the game's code, so every later version has its sound and nobody has to insert anything again.

Without step 4 and 5 it also works: right-click each file, **Copy Asset ID**, and send the numbers in the order below.

Until the numbers are in the code, the game plays any Sound in Workspace that has the right name. So after step 4 you can press Play and hear it.

Uploading is free. Roblox allows 100 audio uploads in 30 days, or 2,000 with an ID-verified account.

## What is in the files

| File | Length | What it holds |
|---|---|---|
| `bpn-effects-1` | 2:44 | hits, combos, slam, finishing blow, barrier, boss arrival, all ten magics |
| `bpn-effects-2` | 4:45 | footsteps on five grounds, the book, buttons and screens, the library, town life |
| `bpn-effects-3` | 2:49 | bag and chest, the forge, training, the 25-second clock, falling, rebirth unlocks, Ember Hound, Infernal Overlord, the devil's scene, burning ground |
| `bpn-effects-4` | 6:24 | the new devils: voices, attacks, bond stages, the small devil and its change into the great one. Also storm and ice bosses, Porthole, the war bell, the sealed walls, your robe |
| `bpn-effects-5` | 4:19 | the serious versions: voices of 12 bosses, knights and wild beasts, victories, rewards, forge ranks, buttons |
| `bpn-effects-6` | 5:01 | the scene of the first rebirth, the 3D forge: emblems, dials, fire, bellows, hammer, pressure, the burst for every rank from F to SS and devil. Also your eight beasts: Ember Hound, Tollwing, Cairnhorn, Shardtail, Drownlight, Hollow Stag, Gatewarden, Duskwyrm |
| `bpn-places` | 3:12 | background life: lobby, Chimewick, Paperwood, Kiln Deep, Saltstair, Kite Reach, Mirrorwinter |
| `bpn-music-5` | 4:02 | lobby and Chimewick (calm, fight, boss) |
| `bpn-music-6` | 5:49 | Paperwood and Kiln Deep (calm, fight, boss), the Endless Library |
| `bpn-music-7` | 6:35 | Saltstair, Kite Reach and Mirrorwinter (calm, fight, boss) |

One more file since 25 December, 07:55: `bpn-effects-7` (6:51), the voices and blows of your ten devils. It is finished and lies in the folder `upload`, not in the zip. It may go up together with the others or later; until then the game plays similar sounds from the files above.

If a file is missing, the game still runs. Older sounds of ours or Roblox's own plain sounds stand in for it, and Output names the file.

## Then listen: what nobody has tested yet

Everything was measured on a test machine. Nobody has heard or seen it in Studio or on a phone. Three minutes are enough, in this order:

1. **Loudness.** Play one level with its boss. Too loud or too quiet? Open Settings, move **Music** and **Sounds** until it feels right and send Claude the two numbers. They become the standard for everybody.
2. **Steps.** Walk a little. You should hear one kind of footstep, not Roblox's own on top.
3. **The big blow.** Use an ultimate of a strong beast. Just before its greatest blow the world falls silent for a moment.
4. **The forge.** Forge once by hand. The fire and the pressure should grow with what your hands do, and end in the burst.
5. **Weak phones.** In Settings choose **Effects: Light** and switch **Bright flashes** off, then fight once more. No white flash, and everything still easy to read.
6. **Later, on a real phone.** How many pictures per second in a big fight, once with Full and once with Light? Does the first hit after joining have its sound?

If Output shows a line that begins with "The sound file", send it to Claude: it names a file that Roblox refused.

## For whoever changes a sound

The recipes are in `make/`. `render.py` makes the sounds, `music.py`, `epic.py` and `epic2.py` the songs, `places.py` the background life, and `pack.py <project folder>` writes the files and `src/shared/Content/Sounds.luau`. All files listed above are closed: their timings are in the code and in `make/uploaded.json`, so they are never packed again. New sounds go into the next file, `bpn-effects-7`, by themselves. `freeze.py` closes a file once it has been handed out.
