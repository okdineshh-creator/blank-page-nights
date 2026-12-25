# Screens, signs, lessons

*State: 25 Dec 2026, version 16.4. **Read `docs/UI.md` first**, it is the main page. Style: `docs/STYLE.md`. Here are the details behind it.*

**Files:** `src/client/UI`, `tools/ui`. Not part of it: Boards, Chapters, Daily, Company, Places and `Parts/Posts`, they belong to their subject.

## What the owner said
- Premium dashboard, simple words, everything moves, colourful but clean, nothing that looks AI-made, adaptive on every device. The first version was "static", the first forge "looked documented", the 3D forge "surely betterrr". Boxes read as documents, numbers that stand free in the world do not.
- They could not find shops, skills and the grinding place, so the town has six buttons with words.
- The recommended power with the power icon stands on every barrier, the same icon at the stations, few and clear stations.
- Devils stay secret until owned: `Parts/Secret` draws a dark shape and the word "Devil". The exact chance stays visible (Roblox's rule).

## Where things are
- Power icon: Icon "power" and `Parts/Might` (row, named, word). Easy, Fair, Hard come from `Rules/Power.word`.
- Barrier signs: `Screens/Walls`. `Walls.hang` puts the sign into the free part of the screen, in front of the barrier.
- First fight: Lesson (three slow motion lessons, buttons appear with their lesson), Guide (rest, point), `First.hello` (two eyes, "Now let's get you a beast"), `Link.first`. Aura Walk button: `Screens/Walk`.
- "You fell": RunEnd. Boss out of breath: BossBar "open", words "Strike now".
- Market: Sell, Enhance (`Rules/Forge.starCost`), Skills = Upgrades, Forge, Books. Prices with emblems: `Parts/Price` and Buy.
- Grinding page: Train (four free stations above, four for Robux below), exact finds before buying: Chances "station:<id>". Rebirth offers the 59 Robux pass "keepPower".
- Forge: Forge, ForgeHands, ForgeShelf, ForgeDials (Sure = the rank you get for certain), ForgeLinks, ForgeFlasks, ForgeLevel, ForgeFirst (steps 1 and 2 of the first beast), ForgeRest (three in a row, rest, Hot Forge). Numbers only from `Rules/Mix`. Holding the button = strain 0 to 1, then the server is asked. Nothing is spent before.
- Names the pretend players in the tests press, never rename: loot names, Socket1 to 5, Gold (child "Light" while it is a hold button), Tap, Many, Next, Close, Details, Books, Lucky Ink, Ultra Luck, Devil Ink. The words of the Details page are read by `tests/odds`.

## The real camera, measured in Studio pictures
16 to 17 studs behind the player, 12.3 studs above the ground, looks 21.7 degrees down, field of view 70. So the horizon is at 22% of the screen's height, and everything that hangs higher than about 12 + 0.236 x distance studs is outside the screen. Check every sign of the world with this camera, never with the level cameras "arrive" or "fight" of the look files, those hide the fault.

## How Roblox counts places
AbsolutePosition, InputObject.Position and WorldToScreenPoint count from below Roblox's top bar. ViewportSize, WorldToViewportPoint and GetMouseLocation in the safe area. The camera draws on the whole glass. `Fit.see` and `Fit.touched` translate: on phones with a notch things of the world go on a layer through `Fit.see`, a finger through `Fit.touched`, never plain AbsolutePosition.

## Learned
- `Make.fade` and `Make.glow`: alpha 1 = solid. Only one UIScale per object works, always called "Pop", it grows around the AnchorPoint. ClipsDescendants does not clip turned things. Lines around round frames need `LineJoinMode.Round` (Make does it).
- `State.view` is nil until the save has arrived.
- Never open pages after a loss or during a race through the waves. Shop items without a number stay hidden.
- A sign of the world is as flat as the screen: beside a barrier it has to hang far enough in front that no corner is cut (`before` in Walls). Cards at the top of a run go through Column, the barrier's sign makes room for them.
- No real account name in preview files, they are committed: the pretend player is called PaperTiger04.

## Test, draw and film screens without Studio
Before every run: build `dist/game.rbxl` for tests **and** `rojo build default.project.json -o dist/ui.rbxl` for pictures. Forgetting the second one shows old pictures.
- `bash tools/check.sh src/client/UI` checks the types of the screens in 3 seconds.
- Pictures: `tools/ui/show.sh "<scene> <scene>" phone small tablet desktop studio`, answers in `out/ui`. Scenes: `tools/ui/scenes.luau`, made-up players: `tools/ui/fake/State.luau`. BillboardGuis are not drawn there, so signs have scenes of their own (wallFirst, wallNext, hillRow).
- All pages on four screens, with a search for words that run into words: `tools/ui/allpages.sh` (2 minutes, answers in `out/all`). Harmless: tiny loot names on the map, wrapped shop texts, signs at the edge, tags.
- A finger on the real game: `tools/ui/finger` (drags, taps, notch), `tools/ui/playforge` (forges three times), `tools/ui/walk` (Aura Walk). `lune run tools/ui/finger -- phone`.
- Race through the waves with the real game, reports pages that open or cover something: `lune run tools/ui/race -- phone 40 out/race times=3 tell=yes rush=off`. "The fight screen is hidden" at an ultimate is right.
- How heavy the screens are while somebody plays: `tools/ui/weight.luau`.
- Tests with screens: `tests/first`, `tests/forging`, `tests/stroll`, `tests/yard`, `tests/phone`.
- Films: `tools/ui/forgefilm.py forgeFilm|firstFilm|restFilm out.mp4` (6 minutes), or stills: `out.jpg 5.55 6.9` (at least two times). Whole fight: `tools/battle.sh play=first stills="10 27 31"`. Whole loop: `tools/loop.sh`, needs `bag=`. If a ring stands beside its button in such a film, the film tool forgot `screens.Sim.place(me.PlayerGui)`, the game is right.
- Signs over the real world: `lune run tools/world/look chimewick x.json 100 0 evening`, put own cameras into `cams` of x.json, `node tools/world/shoot.js`, pictures to `out/world`, scenes read them from there.

Seen in Studio (16.1): lessons, "You won", clan, town, first forging, first barrier, first wave, Aura Walk. Not seen: book pages, market, grinding page, boss bar, "You fell", the 28 nights, a phone, a controller, a purchase, and the repairs of 16.5. The longer list is in `docs/UI.md`.
