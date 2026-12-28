# From an empty machine to a running game

For whoever starts with a fresh copy of this repository and nothing else. All of it was tried on 25 December 2026 in an empty folder of a bare Linux container, with our shared folder and all our own programs hidden.

## 1. Once

```bash
bash tools/setup.sh                       # looks at every part, fetches what is missing, tries each one
export PATH="$PWD/tools/bin:$PATH"        # in every new shell, for the commands that begin with lune or rojo
```

| Program | Version | For |
|---|---|---|
| [Lune](https://github.com/lune-org/lune) | 0.11.2 | runs Luau files without Roblox: every test and every picture |
| [Rojo](https://github.com/rojo-rbx/rojo) | 7.8.1 | turns `src/` into a place file |
| [luau-lsp](https://github.com/JohnnyMorganz/luau-lsp) with `roblox.d.luau` | 1.71.0 | the type check |
| [StyLua](https://github.com/JohnnyMorganz/StyLua), [Selene](https://github.com/Kampfkarren/selene) | 2.7.0, 0.33.0 | formatting and lint, only when you want them |
| ffmpeg, Python 3 with numpy and Pillow, Node 18 or newer, Chromium through [Playwright](https://playwright.dev) | | pictures, films and sounds. The game and its tests do without |

The first five ship as Linux programs (x86_64). Setup on Apple silicon downloads the Mac programs into `tools/bin` and keeps the Linux versions in Git. Downloads use github.com, registry.npmjs.org and cdn.playwright.dev.

On an Apple silicon Mac, run these before setup. The path line also goes at the start of each new terminal session in the game folder. It selects Homebrew Bash and the GNU tools used by the picture scripts.

```bash
brew install bash ffmpeg node coreutils
export PATH="$PWD/tools/bin:/opt/homebrew/opt/coreutils/libexec/gnubin:/opt/homebrew/bin:$PATH"
```

Use `TEST_JOBS=4 bash tools/test.sh` to leave room for other work. The suite also runs in Apple's Bash 3.2 in batches.

Is this copy healthy? `tools/check.sh` has to end with `check passed`, and `tools/test.sh` with `all passed`.

*27 Dec: a test that plays the published game (`IsStudio = false`) and uses the test shortcuts (`Cheats.run`) has to start its server with `owner = <the player's id>`, because in the live game only the owner may use them.*

## 2. Every day

| I want to | Command | Takes | Where the answer is |
|---|---|---|---|
| check all types | `tools/check.sh`, or `tools/check.sh src/client/UI` for one folder | 20 s | last line. `LocalUnused` and other lint lines are only hints |
| run every test | `tools/test.sh` | 7 to 12 min on 4 cores | last line, details in `out/tests/<name>.log` |
| run some tests | `tools/test.sh "phone save"` | 10 s to 8 min | the same |
| run one test with its words on the screen | `rojo build default.project.json -o dist/game.rbxl`, then `lune run tests/phone` | | on the screen |
| check one beast or devil in every way | `tools/beast.sh deadweight`, a first look with `quick` behind it | 7 to 10 min, 3 min | last line, details in `out/beast/<id>` |
| see a model from four sides | `tools/look.sh knight ringer` (also `beast`, `boss`, `book`) | 10 s | `out/` |
| see what the game builds from it | `tools/ingame.sh models knights/ringer beasts/puddle` | 20 s | `out/ingame.jpg` |
| see an effect or an ultimate | `tools/ingame.sh fx water.skill1`, `tools/ingame.sh stage puddle.ultimate film` | 20 s to 3 min | `out/ingame.jpg`, `.mp4` |
| see a screen of the game | `tools/ui/show.sh "wave boss" phone desktop`. All scenes: `tools/ui/scenes.luau` | 30 s | `out/ui` |
| see a place | `mkdir -p out/world`, `lune run tools/world/look chimewick out/world/chimewick.json 100 0 sunset`, then `node tools/world/shoot.js out/world/chimewick.json out/world/chimewick` | 1 min | `out/world/chimewick`, one picture for each camera |
| see the real game being played | `tools/battle.sh stills="2 5 9"`, a film with `seconds=40` | 2 min, 30 min for a film of a minute | `out/battle.jpg`, `.mp4` |
| see the first ten minutes of a new player who decides alone | `tools/battle.sh play=first seconds=645 stills="100 118 136 154"`, any moments up to 640 | 16 min | `out/battle.jpg`, the story with its times is printed |
| write the rules page again | build, then `lune run tools/lune/rulespage` | 5 s | `docs/RULES.md`, after every change of a number |
| pack a version for Studio | `bash tests/ship.sh v17`, but first read 3 | 15 s | `play/` |

Every tool explains its settings in the first lines of its file. More commands: the last chapter of [KIT.md](KIT.md).

## 3. A new version for Studio

Every step is in [SHIPPING.md](SHIPPING.md): version number, type check, tests, the game with its map arriving late, `bash tests/ship.sh v17`, the tests in the finished file, Studio, publishing. In a copy of the repository the place file lands in `play/`.

A place that was only built, without `ship.sh`, has no lands in it: the server builds them at the start, which takes a moment.

## 4. The test machine

`tools/lune/sim.luau` is a pretend Roblox. It runs the built place with its real server and its real phone side, with its own clock, players, data store, shop and messages. An hour of play takes minutes.

```lua
local Harness = require("./harness")
local check, done = Harness.checks("my test")
local sim = Harness.server({ quiet = true })              -- a server that has just started
local me = sim:join("Tester", 101)                        -- somebody joins
local get = Harness.client(sim, me)                       -- and has a phone: get("RunView") is a controller of the game
sim:run(5)                                                -- five seconds pass
local People = sim:need("ServerScriptService/Server/Systems/People")
check("the player is there", People.get(me) ~= nil)
done()
```

- It knows no physics, no real light and no real speed. What only Studio or a phone can show: pictures a second, how light and materials look, touch, and red lines from Roblox's own services.
- A test reads `dist/game.rbxl`. Forget to build, and you test the game of yesterday. `tools/test.sh` and `tools/beast.sh` build by themselves.
- `bash tools/test.sh "rejoin returning"` checks the first forge across two servers and book grants on old saves. Both tests use simulated data. A live save still needs an in-game visit.
- `os.clock()` inside the game is the pretend clock. To measure how long something takes, time it from the test file.
- `tests/live` proves that everything made for testing is gone outside Studio. A new shortcut has to be added there.

## 5. Films and pictures

The game's own client code runs on the test machine, `tools/lune/shots.luau` writes down every part, light and drawing, and a page with three.js draws it in Chromium. So a picture is close to the game, but it is not Roblox's renderer. `tools/view/sound.py` lays the game's own sounds from `sounds/upload` under a film at the moments the game played them.

- After a change in `tools/world/view.src.js`, `tools/view/*.add.js` or `tools/duel/stage.add.js`: `tools/view/film.sh build` and `tools/duel/build.sh`. They fetch three.js and esbuild into `tools/node_modules` the first time.
- Never more than three browsers at once on 15 GB of memory. The scripts keep to it, two scripts beside each other do not.
- Look at stills first (`stills="2 5 9"`). A film of a minute takes half an hour.

## 6. Traps that cost us time

- Never change a shell script while it runs. Bash reads it as it goes.
- Do not build while tests are starting, they all read the same file. For something beside a running suite, take a second copy of the repository.
- Two files with one name, one of them left over from an older state, load the old one. `git status` has to be clean before you wonder.
- Bodies of players have `AnimationConstraint` joints since May 2026, not `Motor6D`: use `Controllers/Joints.luau`, never look for a joint yourself. More in [KIT.md](KIT.md).
- What is drawn in a fight takes its time from `Tempo.clock()`, not from `os.clock()`, or it ignores the slow motion.
- In the published game the map arrives after the scripts. Never look for a part once at the start.
- A number that changes in the game changes in `docs/RULES.md` only when somebody writes the page again.

## 7. Working together

Work in the repository and save with git: small commits, a clear message, tests before every push. While the game was built, sixteen sessions shared one folder. `tools/get.sh`, `tools/put.sh`, `tools/sync.py`, `tools/owners.txt` and [OWNERSHIP.md](OWNERSHIP.md) are from that time. Nobody needs them in a copy of the repository, but the table in OWNERSHIP.md still says well which files belong together. If several sessions work at once, give each its own branch and its own part of that table.

## 8. Where to read on

| Page | What it is |
|---|---|
| [RUN.md](RUN.md) | how a run works, from the first second to the rebirth. Wins over every older page |
| [RULES.md](RULES.md) | every number and every name, written by the game itself |
| [STYLE.md](STYLE.md) | colours, shapes, what is never allowed. Read it before you draw anything |
| [LOOKS.md](LOOKS.md), then [KIT.md](KIT.md) | how to build a creature, a book, an effect, a devil with two forms |
| [INTERFACES.md](INTERFACES.md) | who calls whom, events of a fight, what a controller offers |
| [TEN.md](TEN.md) | the ten devils: look and moves of each one, and which are finished |
| [SHIPPING.md](SHIPPING.md), [LAUNCH_CHECKS.md](LAUNCH_CHECKS.md) | how a version goes out, and everything before and after opening the game, with sources |
| [UI.md](UI.md), [WORLD.md](WORLD.md), [CORE.md](CORE.md) | the first plans of these parts. The idea still holds, numbers and lists are older |
| [DECISIONS.md](DECISIONS.md), `council/`, `old/` | how the game was decided on the first evening. History |
