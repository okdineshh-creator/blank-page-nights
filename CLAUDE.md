# Blank Page Nights

A Roblox game in Luau, built with Rojo, tested without Roblox by a pretend machine in Lune. **New here? Read `HANDOFF.md` first**, then `handoff/WISHES.md` (what the owner wants, the newest wish wins) and `handoff/OPEN.md` (what to do next).

## Commands
```bash
bash tools/setup.sh                        # once
export PATH="$PWD/tools/bin:$PATH"
bash tools/check.sh                        # types, 20 s, ends with "check passed"
bash tools/test.sh "first phone"           # some tests. Without names: all 36, 8 to 15 min
rojo build default.project.json -o dist/game.rbxl    # before a single `lune run tests/<name>`
bash tools/files.sh src/server/Systems     # what every file in a folder is for
bash tests/ship.sh v17                     # a new place file in play/, first read docs/SHIPPING.md
```

## Always
- Everything original: nothing from a show, another game or another creator.
- Devils are secret: never on the game page, in the icon, the shop or public lists.
- Ask the owner before you open the game to players, spend Robux, make shop items, accept terms in their name, or delete or overwrite their work. Everything else that can be undone: do it and say so.
- No secrets, names, email addresses or files of the owner in Git. Their devil videos and pictures are never uploaded anywhere.
- The server decides every hit, drop and roll. Every chance shown is the chance rolled. Devil chance in level 1 is exactly 0.
- Numbers live in `src/shared/Config.luau` and `src/shared/Content`, never in the middle of code. After changing one: tests, then `lune run tools/lune/rulespage`.
- What is drawn in a fight reads `Tempo.clock()`, never `os.clock()`.
- Every file starts with `--!strict` and two lines that say what it is for. Plain words, short functions, no dead code.
- `src/shared/Content/Sounds.luau` and `docs/RULES.md` are written by tools, not by hand.

## With the owner
- Short, plain sentences. After every big change a few lines, a picture or a film, and which file to open. No recaps, no talk about long chats.
- Show a still picture of a new creature before you animate it.
- With a new version say: this is the new file, look at the version on the card, press Play.

## Git
- Own branch for each session, small commits, a clear title that says what the game gained. Bring it into the default branch when check and tests pass.
- Films, place files other than the newest in `play/`, `dist/` and `out/` stay out.
- An old path `/mnt/project-files/...` in a page means this repository: `HANDOFF.md`, section 9.
