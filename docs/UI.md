# The screens

*Rewritten 25 Dec 2026, 09:20 IST, for the state after version 16.4. It replaces the plan of the first day. Colours, shapes and words: [STYLE.md](STYLE.md). What a run is, and every event: [RUN.md](RUN.md). Programs and tests: [SETUP.md](SETUP.md).*

## What the owner wants from the screens
- Premium and clean, simple words, everything moves, colour without losing the spark, nothing that looks machine made. It has to fit every phone, tablet and computer.
- Things that stand free in the world, not documents. The first forge was refused because it "looked documented". The 3D forge with numbers floating around it was liked.
- Shops, skills and the grinding place must be found at once: six buttons with words in the town, large signs over the places.
- The recommended power with the burning stone on every barrier, the same stone wherever power appears.
- Devils stay secret until a player owns one: a dark shape and the word "Devil", but always with the exact chance.
- Never: a page that opens by itself in a race through the waves or after a loss, fake sales, a countdown that presses, a hidden close button, an item without a product ID, a chance that is not the one the server rolls with.

## Find a file
`bash tools/files.sh src/client/UI` prints what every file is for. The way a player goes:

| Moment | Files in `UI/Screens` |
|---|---|
| Choose magic, first fight, clan | `Start`, `Choice`, `Lesson` (three slow motion lessons), `RoundCard` ("You won"), `Guide` (the line at the top and what it points at) |
| Town | `Hud` (six buttons), `Deck` (clan, power, level), `Places` (signs), `Prompts` (walk up and press), `Walk` (Aura Walk), `Company` (friends), `Daily` (28 nights) |
| Forge | `Forge` opens it, `ForgeHands` carries emblems, `ForgeShelf`, `ForgeLinks`, `ForgeDials` (luck, ranks, factor), `ForgeFlasks` (inks), `ForgeLevel`, `ForgeFirst` (the very first beast), `ForgeRest` (three in a row, then rest) |
| Run | `Fight` (buttons), `Bars`, `BossBar`, `Walls` (sign on a barrier), `Gate` (choice after a wave), `RoundCard`, `Satchel` (bag), `Race`, `Chapters`, `RunEnd` ("You fell", "Home safe"), `Tags` (names) |
| Book | `Menu` knows every page and its tab. `Home`, `Map`, `Sell`, `Enhance`, `Upgrades` (skills), `ForgeBook`, `Grimoire`, `Spells`, `Altar`, `Vessel`, `Beasts`, `Train` (stations), `Allies`, `Shop`, `Boards`, `Collection`, `Settings`, `Rebirth`, `Chances` (every chance behind a Details button) |

`UI/Parts` holds what they share. `Fit` measures the screen, `Make`, `Plate`, `Page`, `Button`, `Icon` draw, `Motion` moves, `Link` is the only door to the rest of the game, `Might` draws power, `Ready` knows what is worth a gold mark, `Words`, `Secret`, `Tier`, `Piece`, `Price` and `Posts` make sure that a thing looks and reads the same everywhere.

## How it works
- `UI.start()` builds every layer in `ALWAYS` (init.luau). When the window or the device changes, all of it is built again, so a screen never repairs its own sizes.
- **Every size is in units.** One unit is one pixel on a phone that is 375 high. `Fit.at` and `Fit.px` turn units into pixels, `Fit.pick(phone, tablet, desktop)` picks. A low window on a computer (the owner's Studio is one) has only about 510 units from top to bottom.
- **Screens read `State` and `Run` and press `Actions`.** No screen touches a remote or works out a price or a chance; those come from `Rules`. `State.view` is nil until the save has arrived.
- In a run everything at the top goes through `Column`: each message gets a row, the next one stands below it. A new card joins with `Column.join` and leaves with `Column.leave`, then nothing lies over anything.
- Colours, fonts, layers and times only from `Theme`. Movement only through `Motion`, because it knows who asked for less of it.

## Add something
- **A page of the book:** a file in `Screens`, one line in `PAGES` in `Menu.luau`, a scene in `tools/ui/scenes.luau`.
- **A layer that is always there:** a file with `build(clean, api)` that returns its ScreenGui, its name in `ALWAYS`.
- **A picture:** `Icon.luau` draws all of them from frames. There are no uploaded pictures.

## Traps
- Roblox counts places in two ways. `AbsolutePosition`, `InputObject.Position` and `WorldToScreenPoint` count from below Roblox's own top bar, `ViewportSize` and `WorldToViewportPoint` from the edge of the safe area. Use `Fit.see(layer, place)` for a thing of the world and `Fit.touched(layer, input)` for a finger, or it is wrong on phones with a notch.
- **The real camera** (measured in Studio): 16 to 17 studs behind the player, 12.3 above the ground, looking 21.7 degrees down, field of view 70. The horizon is at 22 % of the height, so a sign that hangs higher than about 12 + 0.236 x distance is outside the screen.
- A sign in the world is as flat as the screen. Beside a barrier it has to hang so far in front that the barrier cuts none of its corners (`before` in `Walls`).
- Only one UIScale works on a thing. Ours is always called "Pop".
- Round lines need round joints, or they get square corners in Studio. `Make` does it.
- `ClipsDescendants` does not clip what is turned.
- These names are pressed by the players of the tests, so keep them: `Socket1` to `Socket5`, the names of loot, `Gold`, `Tap`, `Many`, `Next`, `Close`, `Details`, `Books`, `Lucky Ink`, `Ultra Luck`, `Devil Ink`, `LevelDown`, `LevelUp`, "Go home", "Forge". `tests/odds` reads the words of the Details page.
- No name of a real account in a preview picture.

## Check it without Studio
Build first, pictures read `dist/ui.rbxl` and tests `dist/game.rbxl`: `rojo build default.project.json -o dist/game.rbxl`, then `cp dist/game.rbxl dist/ui.rbxl`.

| I want to | Command |
|---|---|
| see screens | `tools/ui/show.sh "town wave gateWeak" phone small tablet desktop studio`, pictures in `out/ui` |
| see every page on four screens and find words that run into words | `tools/ui/allpages.sh` (2 minutes) |
| play a race through the waves and hear what gets in the way | `lune run tools/ui/race -- phone 40 out/race times=3 tell=yes rush=off` (`rush=off` stops at every barrier) |
| put real fingers on the forge | `lune run tools/ui/finger -- phone hands`, then `fire` instead of `hands` |
| forge three times with the real server | `lune run tools/ui/playforge` |
| see the start of a new player, picture by picture | `lune run tools/ui/start -- phone 2.5 out/start/phone` |
| know how much of the screens changes in each frame | `lune run tools/ui/weight -- phone 14` |
| run the tests with screens in them | `tools/test.sh "first forging stroll yard phone odds"` |

The previews do not draw signs of the world (BillboardGui). For those there are scenes of their own: `wallFirst`, `wallNext`, `wallBoss`, `hillRow`, over pictures of the real map in `out/world`.

## Seen in the real Studio, and what is open
- Seen on 25 December in version 16.1 on a Mac: choice, the three lessons, "You won", clan, town, the whole first forging, first barrier, first wave, card after it, Aura Walk. No red line, 16 to 31 pictures a second in the lessons.
- Repaired after that and not seen in Studio again: the sign hangs clear of the barrier, is small in a fight and leaves room for the cards; "Too strong" says how much power is needed; the four keys no longer lie on the health bar; words of the lessons higher; own name clear of the sign.
- Never seen in Studio: the book pages, market, shop, grinding page and signs of the hill, boss bar with "Strike now", "You fell", 28 nights, a real phone or tablet, a controller, a real purchase.
- The words of the screens exist only in English.

## Open since 25 Dec, 09:40 IST
- The band with a boss's name (RoundCard, `boss`) lies over the health panel and the buttons for 2.1 s on phones and low windows. Plan: a layer behind the HUD, its lower edge above the health panel of Deck, 104 instead of 128 units high when the window has less than 560 units, the words left of a phone's buttons, and `Guide.rest("boss", true)` while it stands there.
- Pictures of the book pages, the market and the forge from the real Studio are still missing.
- Studio's own picture tool leaves out every sign that is always on top (training stations, walk-up places, the closing ring), devforum thread 4736693. In the game they are there.
- `previews/screens` shows all screens on three sheets.
