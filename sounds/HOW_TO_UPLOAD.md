# Sounds and music: how to put them into the game

Seven files, all made for this game in code. No samples, no other game's sounds, no sound library, so there is nothing to license.

## What to do in Roblox Studio

1. If the game is playing, press **Stop**.
2. Open the **Asset Manager** and press **Import**. Pick all seven `.ogg` files at once and keep their names.
   Use the account (or group) that will own the published game. A game may only play audio of its own owner.
3. Wait until every file has a green check mark. Roblox checks new audio first, so this can take a few minutes.
4. Double-click each of the seven files in the Asset Manager. A Sound with its name appears in Workspace.
5. Open `sound-check.txt`, copy the whole line, paste it into the **command bar** and press Enter.
   The Output window says OK, MISSING or NOT READY for each file, and prints one line with all seven numbers.
6. Send that line to Claude. The numbers then go into the game's code, so every later version has its sound and nobody has to insert anything again.

Without step 4 and 5 it also works: right-click each file, **Copy Asset ID**, and send the seven numbers in the order below.

Until the numbers are in the code, the game plays any Sound in Workspace that has the right name. So after step 4 you can press Play and hear it.

Uploading is free. Roblox allows 100 audio uploads in 30 days, or 2,000 with an ID-verified account.

## What is in the files

| File | Length | What it holds |
|---|---|---|
| `bpn-effects-1` | 2:44 | hits, combos, launch, slam, finishing blow, barrier, boss arrival, level-ups, ink and pages, all ten magics |
| `bpn-effects-2` | 4:45 | voices of 12 bosses, knights and 9 beasts, footsteps on five grounds, the book, buttons and screens, the library, winning, town life |
| `bpn-places` | 3:12 | background life: hub, Chimewick, Paperwood, Kiln Deep, Saltstair, Kite Reach, Mirrorwinter |
| `bpn-music-1` | 4:40 | hub, Chimewick (calm, fight, boss), the Endless Library |
| `bpn-music-2` | 5:36 | Paperwood and Kiln Deep (calm, fight, boss) |
| `bpn-music-3` | 5:53 | Saltstair and Mirrorwinter (calm, fight, boss), the library's burning wing |
| `bpn-music-4` | 2:59 | Kite Reach (calm, fight, boss) |

## For whoever changes a sound

The recipes are in `make/`. `render.py` makes the sounds, `music.py` the songs, `places.py` the background life, and `pack.py <project folder>` writes the files and `src/shared/Content/Sounds.luau`. Once files are uploaded, do not pack them again: their timings are in the code. New sounds go into a new file.
