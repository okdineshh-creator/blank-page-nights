# What is open

*State: 29 December 2026, 00:00 IST. The game is live on version 0.18.2. Whoever finishes something here deletes its line.*

## 1. First: make the live game safe (small, important)
| # | What | Who | State |
|---|---|---|---|
| 1 | **Players per server = 10.** It was 50 when last read | the owner's screen, clicks in `docs/LIVE.md` | ordered on 25 Dec, still 50 on 28 Dec. Studio has no field for it any more, only the Creator Hub |
| 2 | **Data Sharing off** (Roblox may train its AI with the game), in the Experience Settings or the Creator Hub | the owner's screen | not done |
| 3 | **Does saving work in the live game?** Join, pick a book, play to the first forge, leave, wait a minute, join again: everything must still be there. No error about DataStore in the live log | the owner or their friend plays, two minutes | never checked |
| 4 | **37 donation items** in the Creator Hub, names and prices in `docs/DONATIONS.md`. The owner said yes on 28 Dec. Without them nobody sees the donate button. No new version is needed | needs the owner's sign-in at Roblox | not made yet |
| 5 | Play it once on a real phone: buttons, words, speed | the owner | never done |
| 6 | A real donation of 5 Robux: does Roblox's window open, does the name stand on the donators board? | a player, or the owner | possible once the items exist |
| 7 | A gift to a player who is offline: does it wait for them? | the owner | tested only on the pretend machine |

## 2. Builds that wait

None. 16.6, 17.0, 17.1 and 18.0 are all inside the live 0.18.2. The history of the ChatGPT builds is in [LOCAL.md](LOCAL.md). Small flaw: when the owner opens GIFT before choosing a grimoire, the page lies over the choice (only the owner, only on a new save).

## 3. The game page
- Thumbnails 2 to 5, the promotional text and the alt texts are ready in `game-page/ready-to-upload`, `0-steps.md` has the clicks. Icon and thumbnail 1 are uploaded.
- Avatar type **R15 Only** (Studio, Avatar Settings, then publish). If it is forgotten nothing breaks, poses look stiffer on the old body.
- Free private servers: Creator Hub, Audience, Advanced Settings.
- 26 shop items: only the owner makes them (`play/CREATOR-HUB-ITEMS.md` has every name, text and price). Their numbers go into `src/shared/Content/ShopIds.luau`, then a new version. An item with number 0 stays hidden.
- All ages instead of 16+: conditions in `docs/LAUNCH_CHECKS.md`, section 5.

## 4. The owner's ten devils
01 Deadweight and 02 Halfpast are finished. 03 Strikethrough: both models, the change, the numbers and half of its effects are in the code, switched off; what is missing stands in its row in `docs/TEN.md`. 04 to 10 are described second by second in `docs/TEN.md`, and their sounds are ready. One at a time, at most four lines of report after each. No redesign: ask before you improvise. Nine of their ten books are finished, the tenth (Unspoken, for Lastword) is built but not tested: `handoff/extra/drafts`, design in `handoff/notes/devil-books.md`.

## 5. First content update
- 14 more beasts, two for each rank F to S, approved. Give the two of one rank different elements, and think of a way to hold luck down on purpose, or good players can never forge the low ones again.
- Areas 7 and 8 (Sleeping Giant, The Last Page) stand sealed in the world. Only names and bosses are decided.
- Lost Chapters for rebirth 35 and 40 are drafts.
- Check the 0.17.1 dusk stone in Roblox on a phone as the waves restore the scenery.
- Three older devils were drawn as books only: Astaroth, Lilith, Adramelech.

## 6. Known faults and limits
- The town draws 700 to 1,000 objects in Studio, the goal for weak phones is 500.
- One pause of 1.2 seconds in the first fight was seen once in Studio (16.4). Cause unknown.
- Walls show plain stone in the published game on purpose, because Roblox's wall pictures failed there: `handoff/notes/published-vs-studio.md`.

## 7. Never seen in the real Studio or on a phone
Bosses with the new rows of attacks, Aura Walk in motion, book pages, market, shop, boss bar, "You fell", the 28 nights, leaderboards with real players, a real purchase, a real phone or tablet, a controller. A Studio test should start there: `handoff/notes/studio-tests.md`, and **TEST > Check the whole game**.

## 8. Finished, but switched off
- Up to four players in one run (`Config.Flags.joinRuns`): no screen yet, no test with real players.
- Farming past Roblox's 20 idle minutes (`autoRejoin`): it works around a limit of Roblox, so it stays off. Pay for the time away takes its place.
- Wall pictures: `Flags.set("blocks", true)` once Roblox has repaired them.

## 9. The trailer
Third cut finished, 48.6 seconds, `blank-page-nights-trailer-v3.mp4`, with the owner. They have not said what they think of it. Nothing was uploaded. Open: a second film for the Roblox page, without devils, recorded in the real game, because Roblox takes only real gameplay there.

## 10. Questions to the owner without an answer
In `handoff/WISHES.md`, section 14. Do not ask them all at once.
