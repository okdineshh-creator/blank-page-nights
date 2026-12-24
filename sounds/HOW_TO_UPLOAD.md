# Sounds and music: how to put them into the game

Nine files, all made for this game in code. No samples, no other game's sounds, no sound library, so there is nothing to license.

**Have you uploaded the first seven already?** Then only `bpn-effects-3` and `bpn-music-5` are missing (`bpn-sounds-extra.zip`). The first seven have not changed.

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
| `bpn-effects-1` | 2:43 | hits, combos, launch, slam, finishing blow, barrier, boss arrival, level-ups, ink and pages, all ten magics |
| `bpn-effects-2` | 4:44 | voices of 12 bosses, knights and 9 beasts, footsteps on five grounds, the book, buttons and screens, the library, winning, town life |
| `bpn-effects-3` | 2:48 | loot by rank, bag and chest, selling, the forge from F to SS, training, the 25-second clock, going home, falling, rebirth unlocks, Ember Hound, Infernal Overlord, the devil beast's scene, burning ground |
| `bpn-places` | 3:12 | background life: lobby, Chimewick, Paperwood, Kiln Deep, Saltstair, Kite Reach, Mirrorwinter |
| `bpn-music-1` | 4:39 | the Endless Library, and first versions of lobby and Chimewick that play while `bpn-music-5` is missing |
| `bpn-music-2` | 5:35 | Paperwood and Kiln Deep (calm, fight, boss) |
| `bpn-music-3` | 5:52 | Saltstair and Mirrorwinter (calm, fight, boss), the library's burning wing |
| `bpn-music-4` | 2:59 | Kite Reach (calm, fight, boss) |
| `bpn-music-5` | 4:01 | the grand themes of the lobby and of Chimewick (calm, fight, boss) |

If a file is missing, the game still runs. Only the sounds in it are silent.

## For whoever changes a sound

The recipes are in `make/`. `render.py` makes the sounds, `music.py` and `epic.py` the songs, `places.py` the background life, and `pack.py <project folder>` writes the files and `src/shared/Content/Sounds.luau`. Once files are uploaded, do not pack them again: their timings are in the code. New sounds go into a new file by themselves, and `freeze.py` closes it once it has been handed out.
