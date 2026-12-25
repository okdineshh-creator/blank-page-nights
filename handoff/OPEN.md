# What is open

*State: 25 December 2026, 09:20 IST. Newest place file: version 16.5. Whoever finishes something here deletes its line in the same commit.*

## 1. Bring the game out
The owner said "Yes to publishing" on 25 December, 08:31 IST. The way: test in Studio, publish privately, check the real game, **tell the owner before it opens to everybody**. Every click is in `play/PUBLISH-STEPS.md`, facts and sources in `docs/LAUNCH_CHECKS.md`.

| Step | State |
|---|---|
| Sounds on the owner's Roblox account | done, eleven files, in the game since 16.4. Step 2 of PUBLISH-STEPS is finished |
| Test the newest version in Studio (`handoff/notes/studio-tests.md`) | 16.4: start to first boss are good, 44 to 60 pictures a second, all sounds heard, no red or yellow line; standing still and blind circling lose against the boss, leaving the red marks in time wins after a minute; the training hill runs at 47 to 60. Still to do: the aura after 5 minutes, casting arms, Aura Walk, **Check the whole game**, level 2, small screens, a short look at 16.5 |
| First private publish with pictures and texts from `game-page/ready-to-upload` (step 3 of PUBLISH-STEPS: R15 Only, publish as a new game, private) | not done, this is the next step |
| 26 shop items in the Creator Hub (`play/CREATOR-HUB-ITEMS.md`), then their numbers into `src/shared/Content/ShopIds.luau`, then a new version | only the owner can make them, and only after the first private publish. An item with number 0 stays hidden |
| Check the private game: walls, saving, leaving in a fight, no TEST tab, K, J and L do nothing | not done |
| Open it | the owner's button. On the first day only players from 16 on with a checked age, and trusted friends |
| Afterwards: free private servers on, watch the first players | not done |

## 2. The trailer
Done: the sneak peek (the owner likes it), the shots, and the whole film as one list, 53.6 seconds and 165 cuts (`trailer/source/tools/trailer.py`). The last pictures, the silent cut, then music and effects are being made on the first account; `trailer/STATE.md` says how far it got. Open after that: a second film for the Roblox page without devils, recorded in the real game.

## 3. The owner's ten devils
01 Deadweight and 02 Halfpast are finished. 03 Strikethrough is begun. 04 to 10 are described second by second in `docs/TEN.md`, and their sounds are ready. One at a time, four lines of report after each. Nine of their ten books are finished, the tenth (Unspoken, for Lastword) is designed: `handoff/notes/devil-books.md`.

## 4. First update after launch
- 14 more beasts, two for each rank F to S, approved. Give the two of one rank different elements, and think of a way to hold luck down on purpose, or good players can never forge the low ones again.
- Areas 7 and 8 (Sleeping Giant, The Last Page) stand sealed in the world. Only names and bosses are decided. The Sleeping Giant was offered to the owner as the land after the first rebirth.
- Lost Chapters for rebirth 35 and 40 are drafts.
- A wiped land as dark grey stone at dusk instead of white paper, so that the colour comes back wave by wave (`handoff/notes/world.md`).
- Three older devils were drawn as books only: Astaroth, Lilith, Adramelech.

## 5. Known faults and limits
- Training hill, seen in Studio with 16.4, to be mended for 16.6: the words on the stairs are cut by the edges of the steps (`src/world/Grinding.luau`, `Row01` needs about 1.55 instead of 0.75), and the words on the plates in front of the stations are turned by 90 degrees (`Stands.luau`, function `write`).
- Whoever gets Deadweight or Halfpast in 16.5 gets them without their books. The code here has both books and hands a missing one over at the next join, so the next version mends it.
- The town draws 700 to 1,000 objects in Studio, the goal for weak phones is 500.
- One pause of 1.2 seconds in the first fight was seen once in Studio (16.4). Cause unknown.
- Walls show plain stone in the published game on purpose, because Roblox's wall pictures failed there: `handoff/notes/published-vs-studio.md`.
- Some links in `play/PUBLISH-STEPS.md` and `play/LOAD-INTO-STUDIO.md` point to a folder of the first account. The same files are in this repository.

## 6. Never seen in the real Studio or on a phone
Bosses with the new rows of attacks, Aura Walk in motion, book pages, market, shop, boss bar, "You fell", the 28 nights, leaderboards with real players, two players on one server, a real purchase, saving over two servers, a real phone or tablet, a controller. The first Studio test of a new session should start there.

## 7. Finished, but switched off
- Up to four players in one run (`Config.Flags.joinRuns`): no screen yet, no test with real players.
- Farming past Roblox's 20 idle minutes (`autoRejoin`): it works around a limit of Roblox, so it stays off. Pay for the time away takes its place.
- Wall pictures: `Flags.set("blocks", true)` once Roblox has repaired them.

## 8. Questions to the owner without an answer
In `handoff/WISHES.md`, section 14.
