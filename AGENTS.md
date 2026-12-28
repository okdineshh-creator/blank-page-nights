# Blank Page Nights: standing instructions for the AI that works here

A finished, LIVE Roblox game in Luau, built with Rojo, tested without Roblox by a pretend machine in Lune. You take it over from another AI. You know nothing about it yet, so read in this order before you change anything:

1. `HANDOFF.md`: what the game is, what is live, where everything lies
2. `handoff/WISHES.md`: what the owner wants, in their own words. **The newest wish wins**
3. `handoff/OPEN.md`: what to do next, in order
4. `docs/LIVE.md`: only when you are about to touch the live game

If a page and the code disagree, the code is right.

## Commands
```bash
bash tools/setup.sh                        # once. On a Mac first: brew install bash coreutils ffmpeg node
export PATH="$PWD/tools/bin:$PATH"         # in every new shell
bash tools/check.sh                        # types, 20 s, ends with "check passed"
bash tools/test.sh "first live"            # some tests. Without names: all 36, 8 to 15 min, ends with "all passed"
rojo build default.project.json -o dist/game.rbxl    # before a single `lune run tests/<name>`
bash tools/files.sh src/server/Systems     # what every file in a folder is for
bash tests/ship.sh v16.6                   # a new place file in play/. Read docs/SHIPPING.md first
```

## Always
- **The live game is real.** Work here in the files. Publish only when the owner has said yes to that version, and only over the game that exists (`docs/LIVE.md`), never as a second game.
- The owner's account holds another game of theirs, "God of Rust". Never open, change or publish it, and never touch its Studio window.
- Everything is original: nothing from a show, another game or another creator. The exact bans are in `docs/STYLE.md`. Never "magic knight", always **ink knight**.
- Devils are secret: never on the game page, in the icon, the shop, public lists or news.
- Ask the owner before you publish, spend Robux, make shop items, change account settings, accept terms in their name, or delete or overwrite their work. Everything else that can be undone: do it and say so.
- No secrets, names, email addresses or files of the owner in the code or in Git. Their devil videos and pictures are never uploaded anywhere.
- The server decides every hit, drop and roll. Every chance shown is the chance rolled. Devil chance in level 1 is exactly 0.
- Numbers live in `src/shared/Config.luau` and `src/shared/Content`, never in the middle of code. After changing one: tests, then `lune run tools/lune/rulespage`.
- What is drawn in a fight reads `Tempo.clock()`, never `os.clock()`.
- Every file starts with `--!strict` and two lines that say what it is for. Plain words, short functions, no dead code.
- `src/shared/Content/Sounds.luau` and `docs/RULES.md` are written by tools, not by hand.
- A change is done when `tools/check.sh` and the tests that touch it pass. Never say "works" about something you did not run. Say what was not tested.

## With the owner
- They are not a programmer. Short, plain sentences, exact clicks, one step at a time. No code in messages, no recaps.
- Work on by yourself. Ask only when it changes their goal, costs Robux, deletes something or goes live.
- After every big change: a few lines, a picture if you can make one, and which file to open.
- Show a still picture of a new creature before you animate it.
- With a new version say: this is the new file, look at the version on the card, press Play.

## Git
- No Git here yet? `git init`, then one first commit of everything as it came, before your first change. That is your way back.
- Small commits with a clear title that says what the game gained. `dist/` and `out/` stay out.
- An old path `/mnt/project-files/...` in a page means this folder: `HANDOFF.md`, section 9.
