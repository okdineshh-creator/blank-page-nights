# What is open

*State: 25 December 2026, 10:00 IST. Newest place file: version 16.5. At 09:36 the first account had 6% of its usage left and stopped its side work: unfinished pieces are in `handoff/extra/drafts`. Whoever finishes something here deletes its line in the same commit.*

## 1. Bring the game out
The owner said "Yes to publishing" on 25 December, 08:31 IST, and at 09:36: "publish the game live with suitable thumbnail, logo, and things like that. First publish it and make it ready to play." Version 16.5 is on the owner's Roblox account since 09:49, still private: https://www.roblox.com/games/94205355160193 . **Every new version is published over this game, never as a second one.** The first account goes on with the steps below, so ask the owner how far it got. The way: test in Studio, publish privately, check the real game, **tell the owner before it opens to everybody**. Every click is in `play/PUBLISH-STEPS.md`, facts and sources in `docs/LAUNCH_CHECKS.md`.

| Step | State |
|---|---|
| Sounds on the owner's Roblox account | done, eleven files, in the game since 16.4. Step 2 of PUBLISH-STEPS is finished |
| Test the newest version in Studio (`handoff/notes/studio-tests.md`) | 16.4: start to first boss are good, 44 to 60 pictures a second, all sounds heard, no red or yellow line; standing still and blind circling lose against the boss, leaving the red marks in time wins after a minute; the training hill runs at 47 to 60. Still to do: the aura after 5 minutes, casting arms, Aura Walk, **Check the whole game**, level 2, small screens, a short look at 16.5 |
| First private publish with pictures and texts from `game-page/ready-to-upload` (step 3 of PUBLISH-STEPS: R15 Only, publish as a new game, private) | published private with its title, 09:49 IST. Icon, thumbnail, genre and description were being filled in at 09:55. Roblox's switch "Data Sharing" (it may train its AI with the game) is on by default: off, unless the owner wants it |
| 26 shop items in the Creator Hub (`play/CREATOR-HUB-ITEMS.md`), then their numbers into `src/shared/Content/ShopIds.luau`, then a new version | only the owner can make them, and only after the first private publish. An item with number 0 stays hidden |
| Check the private game: walls, saving, leaving in a fight, no TEST tab, K, J and L do nothing | not done |
| Open it | the owner's button. On the first day only players from 16 on with a checked age, and trusted friends |
| Afterwards: free private servers on, watch the first players | not done |

## 2. The trailer
Finished: `blank-page-nights-trailer.mp4`, 46.8 seconds with sound, posted at 09:56 IST with all notes of the owner in it. It lies in `Blank-Page-Nights-handoff.zip` under `3 films/trailer`. The owner has not said yet what they think of it, and the sound was measured, not listened to. The film is one list, `trailer/source/tools/trailer2.py`, with its transitions in `trans.py`; how to change it stands in `trailer/STATE.md`. That needs its pictures: `Blank-Page-Nights-trailer-parts.zip`, from the owner. Open: a second film for the Roblox page without devils, recorded in the real game.

## 3. The owner's ten devils
01 Deadweight and 02 Halfpast are finished. 03 Strikethrough: both models, the change, the numbers and half of its effects are in the code, switched off; what is missing stands in its row in `docs/TEN.md`. 04 to 10 are described second by second in `docs/TEN.md`, and their sounds are ready. One at a time, four lines of report after each. Nine of their ten books are finished, the tenth (Unspoken, for Lastword) is built but not tested: `handoff/extra/drafts`, design in `handoff/notes/devil-books.md`.

## 4. First update after launch
- 14 more beasts, two for each rank F to S, approved. Give the two of one rank different elements, and think of a way to hold luck down on purpose, or good players can never forge the low ones again.
- Areas 7 and 8 (Sleeping Giant, The Last Page) stand sealed in the world. Only names and bosses are decided. The Sleeping Giant was offered to the owner as the land after the first rebirth.
- Lost Chapters for rebirth 35 and 40 are drafts.
- A wiped land as dark grey stone at dusk instead of white paper, so that the colour comes back wave by wave (`handoff/notes/world.md`).
- Three older devils were drawn as books only: Astaroth, Lilith, Adramelech.

## 5. Known faults and limits
- Mended in the code, but not in 16.5, so **version 16.6 is the next file to make**: words on the stairs of the training hill cut by the steps, words in front of the stations turned by a quarter, the collar over a slim avatar's face, two devils without their books. The page for the owner is written: `handoff/extra/drafts/LOAD-v16.6.md`.
- The town draws 700 to 1,000 objects in Studio, the goal for weak phones is 500.
- One pause of 1.2 seconds in the first fight was seen once in Studio (16.4). Cause unknown.
- Walls show plain stone in the published game on purpose, because Roblox's wall pictures failed there: `handoff/notes/published-vs-studio.md`.

## 6. Never seen in the real Studio or on a phone
Bosses with the new rows of attacks, Aura Walk in motion, book pages, market, shop, boss bar, "You fell", the 28 nights, leaderboards with real players, two players on one server, a real purchase, saving over two servers, a real phone or tablet, a controller. The first Studio test of a new session should start there.

## 7. Finished, but switched off
- Up to four players in one run (`Config.Flags.joinRuns`): no screen yet, no test with real players.
- Farming past Roblox's 20 idle minutes (`autoRejoin`): it works around a limit of Roblox, so it stays off. Pay for the time away takes its place.
- Wall pictures: `Flags.set("blocks", true)` once Roblox has repaired them.

## 8. Questions to the owner without an answer
In `handoff/WISHES.md`, section 14.
