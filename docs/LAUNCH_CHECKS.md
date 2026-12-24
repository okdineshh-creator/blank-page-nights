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
- Auto-farm on, hands off for 19 minutes in the private game: the player lands in a fresh server and farming goes on. If it does not, turn it off with the flag `autoRejoin` (see Systems/Flags); offline pay still takes over.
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

Sources: [publish a game](https://create.roblox.com/docs/production/publishing/publish-experiences-and-places), [Kids and Select](https://create.roblox.com/docs/production/publishing/kids-and-select), [paid random items](https://create.roblox.com/docs/production/monetization/paid-random-items), [developer products](https://create.roblox.com/docs/production/monetization/developer-products), [passes](https://create.roblox.com/docs/production/monetization/passes).
