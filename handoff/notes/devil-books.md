# The books of the ten devils

*State: 25 Dec 2026, 09:20 IST. Each of the owner's ten devils brings its own grimoire (approved by the owner). How a book is built: `books.md`.*

**Files:** `src/shared/Looks/Grimoires/`, list: `src/shared/Content/Grimoires.luau`.

## State
| Book | File | Comes with devil | State |
|---|---|---|---|
| Paperweight | paperweight.luau | Deadweight | done, fight test 9 of 9 |
| Overdue | overdue.luau | Halfpast | done, 9 of 9 |
| Crossed Out | crossedOut.luau | Strikethrough | done, 9 of 9 |
| Flyleaf | flyleaf.luau | Quillflock | done, 9 of 9 |
| Spilled Ink | spilledInk.luau | Bottomwell | done, 9 of 9 |
| Cold Read | coldRead.luau | Rimejaw | done, 9 of 9 |
| Lights Out | lightsOut.luau | Snuffwick | done, 9 of 9 |
| Box Set | boxSet.luau | Blockquote | done, 9 of 9 |
| Proofreader | proofreader.luau | Proofglare | done, 9 of 9 |
| Unspoken | unspoken.luau | Lastword | NOT WRITTEN YET, design below |

- A book needs no switch of its own. `Content/Grimoires.luau` adds a book as soon as `src/shared/Content/Ten/<devil>.luau` says `open = true`. Open on the master today: Deadweight and Halfpast, so Paperweight and Overdue are active in the next place file (not in 16.4).
- Checked with both open: type check, `tests/books books <id>`, and the tests rules, devil, ten, odds, unbeatable, forms, loot, tiers, save, shop. All passed.
- The row of Unspoken is already in the list. It stays out until Lastword is open, but `unspoken.luau` must exist before that.
- Worth one more look at small size: Cold Read (splinters), Paperweight at level 0 and 20 (301 and 210 pieces, goal 240), Overdue (rims), Flyleaf (brows at level 15).
- Not seen in the real Studio by anybody yet.

## Rules for all ten
Only black, gray and white. Red only where the owner listed it: Deadweight, Halfpast, Strikethrough, Snuffwick, Proofglare, Lastword (inside the mouth). Every book different, no recolours. No clover, no cross, no rune, no hexagram, no eye in a triangle, nothing from an existing show. Everything an effect makes is gone when it ends.

## Unspoken, the design that is still to be built
Idea: a book that was sewn shut because it talks. Lastword is fans of white paper strips with black windows, a stitched grin, letters flying around. Red only inside the mouth.
- **Cover** black with a white rim, plate from (0.03, -1.2) to (1.5, 1.2). Each cover carries the outer half of one stitched grin: it starts at the spine at y -0.1 and rises to about (1.36, 0.5), with teeth and stitches. From the page side five white threads per side loop over the outer edge (x 1.36 to 1.62): the book is sewn shut.
- **Fan of paper strips** behind the book on four bones (FanF1, FanF2, FanB1, FanB2, strips alternate so the fan ripples). Pivot near (0.3, -0.2), z 0.34 and more, angles -20 to 80 degrees, length 2.6, width 0.42, pale, three black bars on every strip. Strips per side: 3 at level 0, then 4, 5, 6, 7 at levels 5, 10, 15, 20.
- **Mouth** on the spine (bone "Mouth", y about 1.55): upper lip from (-1.15, 0.42) over (0, 0) to (1.15, 0.42), child bone "Jaw" with the lower lip, one blood red oval 1.7 x 0.36 behind it, 6 upper and 5 lower teeth, five upright threads long enough to stay across the open mouth. A thread hangs from the foot of the spine with a needle at its end. Needles stuck into the covers from level 10.
- **Own values** in the films: a = jaw open 0 to 1 (jaw moves 0.35 down), b = spread of the fan in degrees, c = ripple of every second strip.
- **Page scenes**: `sewn` (left: a big grin sewn shut mumbles, the threads pop one after another, it opens red with teeth, letters fly over to the right page and stand in rows, then a needle sews it shut again); `stamp` (letters swirl into one giant letter that slams down with cracks and dust, the two pages half a turn apart); `censored` (black bars cover the words one by one, one word grows legs and runs from the left page to the right one while bars slam down behind it).
- **Corners**: slanted parallel stitches, never crossing. **Signs**: small letters of our own ink script (`Ink.letter`).
- **Habit**: small letters leak out, then the thread pulls tight (cue `tighten`). **Casts**: basic = one big letter spat out, skill 1 = a word of four letters, skill 2 = a shock wave as a ring of letters, appear = a row of stitches tears open, burst = letters fill the sky behind and one giant letter stamps down.
- Best patterns to copy: `proofreader.luau`, `boxSet.luau`, `lightsOut.luau`, `coldRead.luau`. In the film `idle` the value o (open) never goes under 0.64, or the test says that the pages turn away from the player.
- Check: `rojo build default.project.json -o dist/game.rbxl`, `lune run tests/books books unspoken`, `bash tools/check.sh src/shared/Looks/Grimoires`, pictures with `bash tools/look.sh book unspoken sheet 4`.
