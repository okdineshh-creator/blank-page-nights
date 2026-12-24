# Launch checks

What has to be true before the game goes public. Checked on 25 Dec 2026 against the pages linked below.

## 1. Nothing for testing works in the live game

| Shortcut | Where | Why it cannot work outside Studio |
|---|---|---|
| Every cheat, server side | `server/Systems/Cheats`, remote `Cheat` | `Link.start` does not make the remote, and `init.server` does not listen to it. Without a remote a player has nothing to send. |
| TEST tab | `Controllers/Tester` | `Tester.start` ends at once. |
| K and J, sample summons | `client/Library` | The keys are only connected in Studio. The scene gives nothing, it is only a picture. |
| L, other light | `Controllers/World` | Only connected in Studio. |
| Items without a number are free | `server/Systems/Shop` | Live they are not for sale at all. |
| Saves and leaderboards | `Systems/Profiles`, `Systems/Boards` | Studio writes to stores that end in `_studio`, so test power never reaches the real boards. |

Test: `tools/bin/lune run tests/live`. It plays the game once as Studio, where every shortcut has to work, and once as the live game, where none may. A new shortcut needs a line in the table and in that test.

By hand, once the game is published and still private: join from the Roblox app, look for the TEST tab, press K, J and L. Nothing may happen.

## 2. All tests pass on the build that goes out

`bash tools/test.sh` builds the place and runs everything. It has to end with `all passed`.

## 3. Shop

- Every item has its number in `Content/ShopIds`. The list to copy from is `CREATOR-HUB-ITEMS.md` in the play folder.
- Auto-farm on, hands off: after 20 minutes Roblox disconnects the player. Join again and the pay for the time away is shown. (Moving idle players to a fresh server exists but is switched off, flag `autoRejoin`.)
- One test purchase of a pass and of a product in the private game: it arrives once, and it is still there after a rejoin.
- Items that touch chances show their exact chances before anybody pays, and are hidden where they are not allowed.

## 4. Settings of the game in Creator Hub

- 20 players in a server.
- Avatar type R15.
- Phones, tablets, computers and consoles are on.
- The whole questionnaire about content is filled in. Fights against monsters without blood, repeated. Paid random items: yes.

## 5. Who can play on the first day

A new game first opens for age-checked players from 16 on, and for trusted friends. The account needs to be in good standing, at least 2 days old and age-checked.

To open it for everybody, Roblox also asks for:

- 2-step verification and an age check of the owner (with an ID from 18 on),
- the whole questionnaire with a rating of Minimal, Mild or Moderate,
- 1,000 Robux once, paid back later, or Roblox Plus or Premium for two months in a row,
- 100 plays by engaged, age-checked players from 16 on within 60 days.

So the first visitors matter: friends and testers from 16 on who play for a while.

## 6. The yes

Only the owner of the project says yes to going public.

## 7. Speed

Limits for one area, chosen so that a phone with 2 GB of memory can play. Weighed on 25 Dec, 02:55 IST. The tool: `tools/bin/rojo build default.project.json -o dist/game.rbxl && tools/bin/lune run tools/lune/weigh` (3 seconds). A `!` in its table marks what is over.

| | Limit | Chimewick | Paperwood | Kiln Deep | Saltstair | Kite Reach | Mirrorwinter |
|---|---|---|---|---|---|---|---|
| Shapes | 8,000 | 8,080 | 6,952 | 5,050 | 6,249 | 4,120 | 6,794 |
| Shapes on a weak phone | 4,500 | 4,631 | 3,758 | 3,254 | 4,093 | 2,603 | 3,140 |
| Triangles | 300,000 | 184,000 | 114,000 | 73,000 | 102,000 | 80,000 | 118,000 |
| Shapes with a shadow | 2,000 | 1,871 | 1,875 | 988 | 1,522 | 851 | 1,453 |
| Lamps | 30 | 30 | 29 | 30 | 26 | 11 | 11 |
| Emitters | 15 | 18 | 10 | 18 | 17 | 5 | 12 |

- Roblox advises at most 500,000 triangles and 500 draw calls on the screen, so triangles are far below. No lamp casts shadows. Areas are 1,500 studs apart and loading reaches 1,024, so only one of them is in memory.
- Slightly over and left as it is: Chimewick by 1 to 3 %, a few emitters, and about 2,150 glowing pieces, because those letters and rings are what makes the look. Weak phones drop small pieces, lamps and emitters by themselves.
- Twenty players in one place, each with robe, bond armour, book and devil, measured again at 04:22 IST with the new cape: 3,093 parts move in a picture on a normal device, 1,863 on a weak phone. A device that struggles goes down by itself: far figures lose detail first, everybody's own figure and the nearest ones stay complete. The tool: `tools/bin/lune run tools/lune/load 20` or `20 low`.
- The busiest picture of a whole fight with the Overlord, ultimate and boss included, had about 5,500 moving pieces.
- Not known until section 10 is done: frames per second on a real phone.

## 8. Cheating

Everything a player's device can send goes through one list (`src/shared/Requests`, 38 messages) and one guard on the server. `tests/hostile` plays a cheater: rubbish of 40 kinds in every message, in the lobby, at a wall, in a fight and after falling; a thousand messages at once; spells from 400 studs away; selling what is not there; rolling, rebirth and codes twice; messages after leaving. 164 checks, no hole found: no ink, loot, book, beast, luck or power comes out of any of it, and the save stays in order. Damage, loot, forging, training, luck and purchases are all worked out on the server.

Known, and left as it is:

- Roblox lets every player move his own figure, so a cheater can run fast or jump to a place. Fights are private, spells only count inside the circle of the fight, and nobody is paid more for being somewhere.
- A program can tap for a player. That is wanted: the game has auto-farm for everybody, and taps have a highest speed on the server.
- Closing the game in the middle of a fight keeps the bag, because a lost connection must never cost loot. Pressing Leave in a fight loses it.

## 9. Saves

- `tests/save`: leaving in the middle of a run, joining again, two servers at once (the second one waits until the first has let go), a server that crashed, and stores that answer late or not at all.
- `tests/shutdown`: a server with twenty people in fights closes while the store is slow. All twenty are saved within the time Roblox gives, and every bag arrives exactly once.
- About 2,300 broken saves (wrong kinds of values in every field, endless numbers, fields that are missing) and saves of versions 1, 2 and 3 all load, can fight and are written again as the newest version. One fault was found this way and is gone: a save with a huge number of rebirths froze the whole server.

## 10. Ten minutes in Studio

Only these things cannot be tested without Studio or a phone. Do them with the newest file in the play folder.

1. **The game checks itself (3 minutes).** Press **Play**, click **TEST** on the left edge, then **Check the whole game (2 min)**. Hands off until a page says "Check finished". Take a screenshot of that page. It shows the pictures per second, the work for the graphics chip and every error.
2. **How it feels (3 minutes).** Stop, press **Play** again, choose a grimoire and a clan, follow the line, win two waves, go home. Does the camera follow well? Is walking and dodging quick enough? Is anything in the way?
3. **On a phone screen (2 minutes).** Above the picture click **Phone** (if the bar is missing: **File**, **Beta Features**, **New Device Simulator**, restart). Take one screenshot in the lobby, one in a fight, one of the open book.
4. **Two players (2 minutes).** At the top left choose **Server & Clients**, two clients, press **Play**. Go to the lobby with both. Does each see the other's robe, grimoire and beast? **End Session** closes everything.

Later, when the game is published and still private, five minutes on a real phone:

5. Open it in the Roblox app, in the menu switch **Performance Stats** on, and play one fight with a devil. Good is 30 pictures a second or more. Note the memory too.
6. Leave in the middle of a fight and join again: power, ink and the loot in the bag are still there.
7. There is no TEST tab. With a keyboard, K, J and L do nothing.
8. The sounds play, and one purchase of a pass and of a product arrives once.

Sources: [publish a game](https://create.roblox.com/docs/production/publishing/publish-experiences-and-places), [Kids and Select](https://create.roblox.com/docs/production/publishing/kids-and-select), [paid random items](https://create.roblox.com/docs/production/monetization/paid-random-items), [developer products](https://create.roblox.com/docs/production/monetization/developer-products), [passes](https://create.roblox.com/docs/production/monetization/passes), [limits for speed](https://create.roblox.com/docs/performance-optimization/improve), [testing modes in Studio](https://create.roblox.com/docs/studio/testing-modes), [phones in Studio](https://create.roblox.com/docs/studio/device-simulator), [tests on a real phone](https://create.roblox.com/docs/performance-optimization/test-on-hardware).
