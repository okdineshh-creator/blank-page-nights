# The core: server and phone side

*Rewritten 25 Dec 2026 for version 0.16.4. It replaces the plan that stood here on the first day. What a run is and every event: [RUN.md](RUN.md). Every number: [RULES.md](RULES.md). Build, test, publish: [SHIPPING.md](SHIPPING.md).*

## Find a file
Every file begins with two lines that say what it is for. `bash tools/files.sh src/server/Systems` prints them for a folder, `bash tools/files.sh` for the whole code. Read those before opening files.

## Who does what
| Part | Files | In short |
|---|---|---|
| Start | `src/server/init.server.luau` | Starts every system, says which function answers which message of a phone, runs the clock: 20 steps a second for all fights, 10 pictures a second to the phones |
| Messages | `src/shared/Net.luau`, `src/shared/Requests/*`, `Systems/Link`, `Systems/Guard` | The only place with remotes. Every message has its argument types, ranges and a limit of how often, and Guard drops the rest. A new message is one line in Net or a file in Requests |
| Save | `Systems/Profiles`, `Systems/Blank`, `Rules/Parts` | One server holds a save at a time. A save that cannot be read is never replaced by a new one. `Blank` repairs old saves, so a new field needs a default there or in the `fresh()` of its own rules file |
| Player | `Systems/People`, `Systems/View` | `People.get(player)` = save, worked-out numbers and this visit. After touching a save always `People.changed(person)`. `View` sends the phone what changed |
| Run | `Systems/Runs` | Which level, which round, barriers, 25 seconds, going home, falling, auto-farm, speed run |
| Fight | `Systems/Fight` | Plain numbers without parts and remotes. Enemies walk, warn, hit; books and beasts cast; damage only comes from here |
| Boss | `Systems/Bosses`, rows of attacks in `Content/Areas`, `Config.Boss` | Rows of attacks for every phase |
| First fight | `Systems/Lessons`, `Config.Opening`, phone: `Controllers/Tempo` | Slow motion lessons, always won |
| Pay | `Systems/Pay`, `Rules/Economy`, `Config.Pay` | The only way to give or take ink and power |
| Robux | `Systems/Shop`, `Rules/Shop`, `Content/Shop`, `Content/ShopIds` | A payment is written into the save together with what it gives, so nothing is lost or given twice. Number 0 in ShopIds hides an item |
| Donations and boards | `Systems/Donations`, `Rules/Donate`, `Config.Donate`; `Systems/Boards`, `Rules/Turns`, `Config.Boards` | See `docs/DONATIONS.md`. Payments come in through `Shop.also`, so there is one place that takes money |
| Off switches | `Systems/Flags`, `Config.Flags` | Turn a part off in the running game from Studio's command bar: `require(game.ServerScriptService.Server.Systems.Flags).set("name", false)` |
| Phone | `Controllers/State`, `Actions`, `RunView`, `Input`, `Camera`, `Pose`, `Gate`, `Guide` | State = what the server says about me, Actions = everything I may ask for, RunView = my fight. Screens only read State and RunView and only press Actions |
| Trying out | `Controllers/Tester`, `Controllers/Checkup`, `Systems/Cheats` | The TEST tab. Exists only in Studio, `tests/live` makes sure of that |

## How a fight works
- **One private run for each player**, drawn only on their phone. Twenty people can fight in the same circle without seeing each other's enemies.
- **What was drawn is what hurts.** The server works out the shape of an attack once, sends it as a warning, and tests the hit against the same shape (`Rules/Shapes`). A player is tested at the place they had when the hit landed, minus their delay.
- **A phone only sends "button pressed"** and maybe the enemy it tapped. Cooldown, target, reach, damage and drops are the server's.
- **Power decides everything.** Damage and health come from the one power number (`Rules/Power`). A round has a recommended power, and a fight at exactly that power lasts the seconds in `Config.Fight`.
- **Enemies have a fixed strength** (`Rules/Adapt`). They never grow with the player.
- **The ground.** A level is one straight line towards -z: start at z 42, first barrier at 15, eight circles of radius 48 from z -60 to -865, 115 studs apart (`Rules/Path`). World x and z = `area.origin` plus these.
- **The fight has its own clock** on the phone, because the lessons slow it down. Whatever draws the fight reads `Tempo.clock()`.

## How to add
- **A number:** `src/shared/Config.luau` or the content file. Never in the middle of code. Then run the tests, a bot plays the pace.
- **An enemy, a beast, a grimoire, a devil:** content row, look file, effect file, all with the same id. See [LOOKS.md](LOOKS.md) and [TEN.md](TEN.md). Something missing gets a plain stand-in, so the game never breaks on it.
- **A system:** server file in `Systems` with `start()`, rules file with `fresh`, `repair` and `boost`, phone file in `Controllers` with `start()`. The table in RUN.md says what the core looks for by name.

## Rules that must stay
1. The server decides every hit, drop, coin and roll. Every chance on a screen is the number the server rolls with (`tests/odds`).
2. A devil's chance is exactly 0 in level 1, on every way. Only bought Devil Ink raises it anywhere. No pity, no guarantee.
3. Nothing bought is lost or given twice (`tests/shop`), nothing saved is lost (`tests/save`, `tests/shutdown`).
4. A phone may send anything at any moment (`tests/hostile`).
5. Playing yourself always pays better than waiting: whoever strikes in time at a station gets up to three times as much as somebody who only stands there (`tests/yard`), and only somebody who dodges wins a boss at the recommended power (`tests/bosses`).

## Open in this part
- Never seen in the real Studio yet: a boss with the new rows, the casting arms on newer avatars, 5 minutes on the training hill, two real players on one server, a real purchase, a real save over two servers.
- Up to four players in one run are prepared in `Runs` (`Config.Flags.joinRuns`), but off: no screen and no test with real players.
- Auto-farm past Roblox's 20 idle minutes is prepared in `Systems/Stay`, but off, because it works around a limit of Roblox. Offline pay takes over.
- The town draws 683 objects in Studio, the goal is 500 for weak phones.
- A boss can leave the picture while the player dodges, above all on phones, where one thumb walks and the other casts. Idea for the first update: an arrow at the edge of the screen that points to him, or a camera that turns softly towards him when nobody has touched it for two seconds (`Controllers/Camera`). Try it in Studio before it goes to players, a camera that turns by itself also turns the way somebody runs.

## The first ten minutes of a new player (pretend player, version 0.16.4)
| Minute | What happens |
|---|---|
| 0:03 to 0:30 | first fight with three lessons, always won |
| 0:35 to 1:01 | clan, four emblems into the forge, the first beast |
| 1:07 to 1:15 | first barrier, first wave won. The next one says "Too strong" |
| 1:30 to 3:00 | first wave once more, home, the beast trains: power 1,600 to 3,000 |
| 4:04 to 5:05 | second run: waves 2 and 3 at 5,000 power |
| 6:20 to 9:00 | third run: first boss beaten at 7:53, waves 5 and 6, home with a bag of 26 |
| 10:00 | power 17,800, the next run goes to the main boss. Level 2 asks for 22,000 |
