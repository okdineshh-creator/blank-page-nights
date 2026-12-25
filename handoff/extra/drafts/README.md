# Unfinished pieces, saved where they stood

On 25 December 2026, 09:36 IST, the first account had almost no usage left and stopped its side work. Nothing here is in the game.

| File | What it is | How to go on |
|---|---|---|
| `unspoken/unspoken.luau`, `unspoken/Binding.luau` | the tenth devil book, for Lastword: built and drawn, its attacks not checked yet. `Binding.luau` is the shared binding with what this book needs | copy both to `src/shared/Looks/Grimoires/` and `src/shared/Looks/Grimoires/Shared/` (compare `Binding.luau` with the one there first), then the tests in `../../notes/books.md`. Design: `../../notes/devil-books.md` |
| `signs-below-strip.patch` | signs of the world step aside for the strip at the top (Places, Hud, Guide) | `git apply --check`, then look at the scenes on phone and desktop |
| `robe-front-cloth.patch` | a try: the front of the robe as real cloth instead of stiff boards. Types pass, not looked at on other bodies | only with time: `tests/cloth`, then `tools/ingame.sh fit saltHerons 1,6 all back,front` |
| `LOAD-v16.6.md` | the page for the owner that goes with version 16.6, already written | raise `Config.Version`, run the tests, `bash tests/ship.sh v16.6`, then put this text into `play/LOAD-INTO-STUDIO.md` |
