# Build, test and ship from a plain clone

Everything needed is in the repository. No shared folder, no account and no internet are needed to build and test. Written 25 Dec 2026 for whoever continues on another account.

## Once
`bash tools/setup.sh` looks at every program, fetches what is missing and says when all is well. Every command runs from the top folder of the clone, with `export PATH="$PWD/tools/bin:$PATH"`. What each program and each tool is for: [SETUP.md](SETUP.md).

## Every version
1. Raise `Config.Version` in `src/shared/Config.luau`.
2. `bash tools/check.sh` checks types and style. The last line must be `check passed`.
3. `bash tools/test.sh` builds the game and plays 36 tests, 6 to 8 minutes with four cores. Only some: `bash tools/test.sh first phone`. Logs are in `out/tests`. Three more tests stand beside it: `bash tools/test.sh moments odds unbeatable`.
4. The game as it is after publishing, with the map arriving late. Not beside step 3, because both use the same file:
   `rojo build default.project.json -o dist/game.rbxl && lune run tools/world/bake dist/game.rbxl && lune run tools/world/late`
5. `bash tests/ship.sh v17` makes the place file with the finished map inside. In a plain clone it lands in `play/`.
6. `bash tests/shipcheck.sh first live race bosses phone` runs on a copy of the finished file. Check that it ends with `all passed`. Logs stay in the printed folder under `out/`. To test an exact file, use `PLACE_FILE=play/BlankPageNights-v16.6.rbxl bash tests/shipcheck.sh rejoin returning`. Use a new version name for each build, since shipping preserves existing files.
7. Open the file in Roblox Studio. The card at the bottom must show the new version. Press Play, then **TEST > Check the whole game**, about 5 minutes. Red or yellow lines in Output are real problems.
8. Publish: `PUBLISH-STEPS.md` in the play folder has every click. A newer file goes over the same game with **File > Publish As > Overwrite**. Plain Publish would make a second game. Opening the game to players is the owner's decision.

## What no test on this machine can see
- Frames per second, Roblox's own light, real phones, real saving and real payments.
- Roblox's strictness in some places. Example: ground plots must begin and end on a multiple of 4 studs. `src/world/Land.luau` checks that now.

## Rules that cost time when forgotten
- The tests load `dist/game.rbxl`. Build before running a single test by hand (`lune run tests/first`).
- A new file of the game needs no list, Rojo takes whole folders. But two modules with one name (`Ten.luau` and `Ten/init.luau`) load the old one, so delete the old file.
- When power numbers change, raise the fixed power of the pretend player in `tests/phone.luau`, `tests/crowd.luau` and `tools/world/late.luau`.
- Everything drawn in a fight reads `Tempo.clock()`, never `os.clock()`, else the slow motion lessons tear apart.
- How a run works: `docs/RUN.md`. All numbers: `docs/RULES.md`, written from the data with `lune run tools/lune/rulespage` after a build. Who built what: `docs/OWNERSHIP.md`. The owner's wishes: `docs/SPEC_FROM_OWNER.md` and `docs/DECISIONS.md`.
