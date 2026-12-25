# Grimoires

*State: 25 Dec 2026.*

**Files:** `src/shared/Looks/Grimoires/<id>.luau`, rows in `src/shared/Content/Grimoires.luau`.

- The wishes: small, in front of the character, pages face the viewer, slim polished base, dark serious style like the map, every book handcrafted.
- 18 books: 8 starters (two each of fire, water, air, earth), 7 that drop (Bell Hymnal, Thousand Folds, Molten Ledger, Tide Atlas, Kite Almanac, Frost Psalter, The Blank Book), Hollow Hive (normal SS book of earth), and two that only come with a devil through `withBeast`: Cinderbound (Infernal Overlord), Black Window (Naberius). Deadweight and Halfpast bring their own too, see `docs/TEN.md`.
- One book per devil, approved for each of the ten. Drawn already but without a row, only for later devils: serpentLedger, moonlessVerse, buriedSun.
- Position is worked out from the camera in `Controllers/Pose.luau`: `BOOK = { scale 0.42, far 0.64, at (-3.2, 1.05, -1.9), side 3.7, high 1.4, ahead 1.0, reach 1.4 }`.
- Pictures: `pictures/books/` (pages-face-you, devil-books, starter-books, seven-more-books). Shown to the owner, no reaction yet.

## How a book is made
- `<id>.luau` plus three helpers in `Shared`: `Binding` (covers, leaves, trim), `Ink` (pens, living drawings, corners, signs), `Sketch` (swords, waves, lightning, whirls, eyes, walls). A new book is a cover shape, two or three page scenes and its casts.
- Judge it from the page side at small size first, the cover second. One big clear thing per page with a small story (a ship comes, the sea dragon goes under). Two ovals for a head always look like a duck: use skull, snout, open jaw, fangs, horns.
- Pages are dark, with a dark `shine`, drawings are plain bright lines. Near-white neon drowns the picture.
- Levels show from the page side: corners from 5, small rising signs from 10, new outline at 15, gold or a second colour at 20.
- Never cones (up to seven slices each). Large plates facing the player: no metal, no near-white. Goal: up to about 240 parts at level 20 close up. Measured: 107 to 220, only Black Window (275) and Hollow Hive (303) are above it. Trim those two first if phones struggle.
- No clovers or counted leaves, nothing from an existing show, own ink script instead of runes.
- After changing a look build `dist/game.rbxl` again before using a picture tool, otherwise it draws the old one.

## Test books and ultimates in real fights
Build first, then `lune run tests/books <part> [ids]`:
- `books`: every book in a real fight on a normal and a weak phone, pages face the player (4 to 5 minutes, this is the part `tools/test.sh` runs).
- `blows`: every blow of an ultimate lands on five enemies, the camera comes back in time, effects end (half a minute per beast).
- `onward`: the first blow already ends the round or the whole level.
- `leave`: the player goes home, dies or leaves in the middle of it (5 to 9 minutes per beast, give it a long timeout).
- `crowd`: twenty players with level 20 books and beasts in one place (2.5 minutes).

Good to know:
- It steps 30 pictures a second, so the limit for effects falls to its lowest value: it always measures the worst case.
- **The drawings on the pages are pieces of the aura.** No pieces means an empty dark book. Whatever saves pieces must leave a book whole or leave its drawings out completely, never half.
- Books and beasts of other players get at most half of the limit, nearest first (`share` in `Controllers/Rigs`).
- A book on a card is one painted picture. `moment` in `Binding.new` says which second of its story the card shows.
- Two forms (devils): wait until the change is over before testing the ultimate, it holds the camera too.
- Higher levels are closed for a test player until `rebirths` and `cleared` in the profile say otherwise, and a wild beast may stand in the way of the next wave.
- Accepted: Cinderbound turns a little away while it attacks (0.84 to 0.89 of facing, all others 0.97 and more). That is its own swing.
