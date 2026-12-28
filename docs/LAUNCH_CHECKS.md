# Launch checks

What has to be true before the game goes public. Checked on 25 Dec 2026 against the pages linked below.

**Since 16.5.1 one exception, ordered by the owner:** the accounts in `src/shared/Developer.luau` (the owner and one friend) have the TEST tab and free Robux items in the live game. For everybody else the table below is still true, and `tests/live` checks both.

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

## 4. Settings of the game

All clicks from the first private publish to the opening, in the right order: `PUBLISH-STEPS.md`, next to the place files (`play/` in the repository, `blank-page-nights-play/` in the shared folder).

In Creator Hub, except the avatar type:

- Name, pictures, description and genre: `game-page/ready-to-upload/0-steps.md`. Every file next to it has the name of the field it belongs in.
- 10 players in a server (ordered 25 Dec, it was 20 before).
- Avatar type R15, in Studio: tab **Avatar** (or the menu **File**), **Avatar Settings**, the three dots at the top, **R15 Only**, then publish. If it is forgotten nothing breaks, because robe and cape fit the old kind of body too, but poses look stiffer on it.
- Phones, tablets, computers and consoles are on.
- The whole questionnaire about content is filled in. Fights against monsters without blood, repeated. Paid random items: yes.
- Free private servers. Roblox only allows them once the game is open, so they come right after the yes.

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

Limits for one area, chosen so that a phone with 2 GB of memory can play. Weighed on 25 Dec, 06:02 IST. The tool: `tools/bin/rojo build default.project.json -o dist/game.rbxl && tools/bin/lune run tools/lune/weigh` (3 seconds). A `!` in its table marks what is over.

| | Limit | Chimewick | Paperwood | Kiln Deep | Saltstair | Kite Reach | Mirrorwinter |
|---|---|---|---|---|---|---|---|
| Shapes | 8,000 | 8,150 | 7,626 | 5,489 | 6,764 | 5,683 | 7,673 |
| Shapes on a weak phone | 4,500 | 4,432 | 3,954 | 3,866 | 4,403 | 3,026 | 3,407 |
| Triangles | 300,000 | 173,000 | 124,000 | 78,000 | 114,000 | 94,000 | 125,000 |
| Shapes with a shadow | 2,000 | 1,714 | 1,919 | 1,119 | 1,531 | 864 | 1,540 |
| Lamps | 30 | 34 | 30 | 30 | 26 | 13 | 12 |
| Emitters | 15 | 19 | 10 | 18 | 17 | 7 | 12 |

- Roblox advises at most 500,000 triangles and 500 draw calls on the screen, so triangles are far below. No lamp casts shadows. Areas are 1,500 studs apart and loading reaches 1,024, so only one of them is in memory.
- Slightly over and left as it is: Chimewick by 2 % and four lamps, a few emitters, and about 2,110 glowing pieces, because those letters and rings are what makes the look. Weak phones drop small pieces, lamps and emitters by themselves.
- Twenty players in one place, each with robe, bond armour, book and devil, measured again at 04:22 IST with the new cape: 3,093 parts move in a picture on a normal device, 1,863 on a weak phone. A device that struggles goes down by itself: far figures lose detail first, everybody's own figure and the nearest ones stay complete. The tool: `tools/bin/lune run tools/lune/load 20` or `20 low`.
- Effects have a limit of their own that follows the device: 1,800 pieces at the start, up to 3,000 at 55 or more pictures a second, 1,500 below 45, and 420 to 600 on a weak phone. While a great scene plays and pieces are missing, the oldest small effects leave first. Warnings of enemy attacks always stay.
- The busiest picture of a whole fight with the Overlord, ultimate and boss included, had about 5,500 moving pieces.
- Left on for hours: `tests/hours` farms with the whole game and then opens every page again and again, `tests/guests` lets players come and go, up to 200 were tried. Nothing piles up. One fault was found this way and is gone: beaten enemies of every kind waited out of sight and used more memory with every level. `tools/bin/lune run tests/hours farm 30` plays half an hour in five minutes.
- Not known until section 10 is done: frames per second on a real phone.

## 8. Cheating

Everything a player's device can send goes through one list (`src/shared/Net.luau` and `src/shared/Requests`, 43 messages) and one guard on the server. `tests/hostile` plays a cheater: rubbish of 40 kinds in every message, in the lobby, at a wall, in a fight and after falling; a thousand messages at once; spells from 400 studs away; selling what is not there; training at stations that are not paid for; wearing a look that was not earned; rolling, rebirth and codes twice; messages after leaving. 182 checks, no hole found: no ink, loot, book, beast, luck or power comes out of any of it, and the save stays in order. Damage, loot, forging, training, luck and purchases are all worked out on the server.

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
2. **How it feels (3 minutes).** Stop, press **Play** again and start like a new player: choose a grimoire, win the short first fight, choose a clan, forge the first beast, follow the line to the wall, win two waves, go home, then look at one shop and at Power Level Grinding. Is it always clear what to do next? Does the camera follow well? Is walking and dodging quick enough? Is anything in the way?
3. **On a phone screen (2 minutes).** Above the picture click **Phone** (if the bar is missing: **File**, **Beta Features**, **New Device Simulator**, restart). Take one screenshot in the lobby, one in a fight, one of the open book.
4. **Two players (2 minutes).** At the top left choose **Server & Clients**, two clients, press **Play**. Go to the lobby with both. Does each see the other's robe, grimoire and beast? **End Session** closes everything.

Later, when the game is published and still private, five minutes on a real phone:

5. Open it in the Roblox app, in the menu switch **Performance Stats** on, and play one level with its boss and an ultimate. Good is 30 pictures a second or more. Note the memory too.
6. Leave in the middle of a fight and join again: power, ink and the loot in the bag are still there.
7. There is no TEST tab. With a keyboard, K, J and L do nothing.
8. The sounds play, and one purchase of a pass and of a product arrives once.

## 11. The first day: where to look

In Creator Hub, open the game, then **Analytics**, then **Funnel**. The onboarding chart shows how many new players get to each of these steps: joined, grimoire chosen, first fight, clan, first beast, first barrier, first wave, first boss, first main boss, second area, rebirth. The step with the biggest drop is the first thing to improve. Studio sends nothing to this chart, only the published game does.

Sources: [avatar settings](https://create.roblox.com/docs/studio/avatar-settings), [publish a game](https://create.roblox.com/docs/production/publishing/publish-experiences-and-places), [Kids and Select](https://create.roblox.com/docs/production/publishing/kids-and-select), [paid random items](https://create.roblox.com/docs/production/monetization/paid-random-items), [developer products](https://create.roblox.com/docs/production/monetization/developer-products), [funnel charts](https://create.roblox.com/docs/production/analytics/funnel-events), [passes](https://create.roblox.com/docs/production/monetization/passes), [limits for speed](https://create.roblox.com/docs/performance-optimization/improve), [testing modes in Studio](https://create.roblox.com/docs/studio/testing-modes), [phones in Studio](https://create.roblox.com/docs/studio/device-simulator), [tests on a real phone](https://create.roblox.com/docs/performance-optimization/test-on-hardware).
