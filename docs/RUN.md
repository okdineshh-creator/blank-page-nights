# The run: how the core loop works now

*Owner: core. Last changed 25 Dec 2026, 03:30 UTC, version 0.16.4. Follows the owner's messages up to 25 Dec, 03:21 UTC and wins over older pages. Everything here is in the game.*

## Words
| Word | Meaning |
|---|---|
| **Level** | A place to fight: 1, 2, 3 ... without end. Levels 1 to 6 are the six areas, 7 to 12 the same areas again but stronger (tier 2), and so on. `view.level` is now **the highest level you may enter** |
| **Power** | The one big number. Its trained part `profile.might` starts at `Config.Power.base` (a new player shows 1,000 power) and grows with every fight and with training. Books, beasts, rebirths and your multipliers multiply it |
| **Run** | From entering a level until you go home or fall |

There is **no XP and no character level** any more. Until the screens are changed, `view.xp / view.xpNeed` is filled with "power / power the next level asks for", so the old bar shows something true.

## The start of a new player
1. Choose a grimoire. **At once the first fight** (`Systems/Lessons`, `Config.Opening`). It teaches three things, one at a time, and time nearly stands still for each: attack, dodge, ultimate. About 35 seconds for somebody who presses at once, 50 for somebody who presses nothing (the phone presses after a while, and if there is no phone the server does). It is always won, there is no barrier, no loot, nothing to lose, and it counts for nothing. `view.opening` is true until it is over, `Run.phase` is `"fight"`, the event `round` carries `opening = true`, then `lesson`, `tempo` and at the end `opened`.
2. Choose a clan.
3. **The first beast.** Four common emblems lie in the chest of every new player (`Loot.starter`). The gold line leads to the forge, and the first gate stays closed (`stand` in `Systems/Runs`, `Goals.beastFirst`). Whoever skips the tutorial can go in without a beast.
4. The first barrier.

`tests/first` plays this like a person and prints when the first spell, the first beast and the first broken barrier come. `tests/lessons` plays the first fight with nobody at the buttons. The switch for steps 1 and 3 is `Config.Flags.opening`; tests run without them unless they ask (`Harness.server({ opening = true })`).

## A run
1. Every level is **one straight line**: eight arenas behind each other, a **barrier** before each of them and one behind the last. You arrive in front of the first one. It opens when you walk up to it. Only the first one of a run asks for that.
2. Grimoire and beast **fight by themselves**. Any button you press goes first, and for a moment after it that side leaves the fight to you. Two switches turn it off: settings `bookAuto` and `beastAuto` (`"on"`, `"off"`). Nothing walks or dodges for you: a boss at the recommended power is only won by somebody who dodges.
3. While a wave dies the next barrier cracks, and **it bursts with the last enemy**. Nobody has to hit it. Walk through and the next enemies come. Power, ink and loot lie on the ground.
   - Stay: the same enemies come back after **25 seconds**. Farm as long as you like.
   - Go home at any time between two rounds: the run ends, the bag is safe. In the middle of a fight it is giving up, and the bag is lost.
   - Auto-farm goes home by itself where the next round is too strong (`Config.Auto.need`), trains and comes back.
4. **Three waves, a boss, three waves, the main boss of the level** (eight rounds, `Content/Areas`, `Config.Steps`). The first waves have two enemies, each a real opponent; they get stronger first and more later (`Rules/Rounds`, `Config.Fight.few`). In a level you have beaten a wild beast takes the place of the first boss until it is beaten once. The last barrier leads into **the next level, in the same run, with the same bag**.
5. **Fall: the run is over. The bag is lost, and so are the place in the level and the run bonus.** Power, beasts, books, ink and opened levels stay. Three seconds later you stand in the lobby.
6. **Run bonus:** every new wave in a run adds 4% power gain, ink and loot luck, up to 100%. It is gone when the run ends. That is the reason to push on instead of going home after every wave.

## Enemies have a fixed strength
`Rules/Adapt.times(recommended, power, falls)` multiplies the strength of a round, see docs/RULES.md for the numbers of today. It never makes a round harder: whoever grows feels it. Every barrier shows the recommended power of the round behind it (`Run.walls`), in a colour that says whether you are strong enough.

## The speed run
Whoever has at least `Config.Race.ahead` (4) times the power the next round asks for does not stop at barriers any more (`Rules/Race`, `Runs.races`): it bursts with the last enemy, the player dashes into the next circle, the enemies stand there already, and what a blow has left over goes on to the next enemy. It goes on from level to level, the bag comes along, a full bag stops nobody and no card or page opens. A small clock shows the seconds and the waves. The events `gate` and `round` carry `race = { from, waves, x, z }` as long as it lasts, `raced { waves, seconds, level }` ends it. It ends by itself where a round is a fight again. Whoever does not want it turns "Speed run" off in the settings. Going home in a race keeps the bag.

**With a devil out** a round is always fought with at least that much power (`strength` in `Systems/Runs`), so every open level is won like that. The number everybody sees does not change.

Whoever walks back out through the first gate before any fight is simply in the lobby again.

## Levels and rebirth
- Beating the captain of level n opens level n + 1, but never more than 6 for each rebirth: 6, then 12, then 18.
- Rebirth is ready as soon as level 6 (12, 18 ...) is open. It sets `might` back to its start and nothing else. Ink, books, beasts, allies, loot and levels stay. Owners of the pass `keepPower` keep the power too.
- `Levels.get(n)` in `Rules/Levels.luau` gives `{ n, area, tier, place, base }`; `Levels.top(profile)` the highest open one; `Levels.name(n)` "Kiln Deep II".

## Events on the phone (RunView)
| Event | Fields |
|---|---|
| `enter` | `level, area, tier, x, z, radius, hp, max, auto` |
| `gate` | Between two rounds: `id, x, z, face, level, index, count, kind ("wave" "mid" "captain" "wild"), boss, beast, recommended`, `open` (true: the barrier has burst, walk through; nil: it still stands, walk up to it), `weak` (true: your power is below the recommended one), `back` (server time at which the last enemies return, nil at the first barrier of a run), `stay` (auto-farm goes home here), `bonus, next` (true: it leads to the next level), `shut` (why there is no way on, for example "Rebirth to open Level 7") |
| `barrier` | `id, hp` (a share, 1 = whole, 0 = gone), `max` (1), `crack` (0 to 3): it follows the health of the wave in front of it |
| `round` | as before, plus `level, again` (true: they came back by the clock), `wall` (the barrier that cracks and bursts with these enemies) |
| `clear` | `kind, index, level, ink, power` (gained), `colour, bonus, x, z` |
| `lesson` | The first fight asks for one button: `step ("attack" "dash" "ultimate"), slot, seconds` (after that the phone presses by itself). Without `step` the lesson is over. `Run.lesson` holds it, `Run.learned(slot)` ends it on the press |
| `tempo` | The clock of the fight: `at, lag, rate` (1 usual, 0.2 slow, 0 stands still). See `Controllers/Tempo`: whatever draws the fight reads `Tempo.clock()` instead of `os.clock()` |
| `opened` | The first fight is over |
| `over` | The run has ended: `how ("home" "fell"), level, index, power, ink, seconds, things = { { id, n } }` (kept or lost). `Runs.onOver` may return that list, `recommended` (of the round that was lost) |

`Run.phase` is `"hub" "gate" "fight" "down"`. `Run.gate` holds the last `gate` event between two rounds, else nil. `Run.walls` lists all barriers of the level with the recommended power behind each. `Run.level, Run.index, Run.count, Run.bonus` are always there in a run.

**Actions:** `enterLevel(n)`, `leave()` (go home), `skill(slot)` (buy or raise).

**Skills** (`Rules/Skills.luau`): `view.skills[slot]` is the rank of `basic`, `skill1`, `skill2`, `burst`. `basic` and `burst` start at 1, the two skills at 0 and are bought in the lobby. `Skills.price(profile, slot)`, `Skills.gain(slot, rank)`. No highest rank.

## For threads that add their own part
Put your files in these places and nobody has to edit the other's. The core looks for them by name and works without them.

| What | File | How it is used |
|---|---|---|
| Rules, on server and phone | `src/shared/Rules/<Name>.luau` | `Name.fresh() -> { [key] = value }`: your parts of the save, added to `Blank.new`. `Name.repair(profile)`: puts them right after loading; old saves get the fresh ones first. The phone sees them as `view[key]` |
| Boosts | the same module: `Name.boost(profile, b)` | Runs after clan and allies. Add to `b.damage, b.ink, b.gain` (power from fights and training)`, b.health, b.speed, b.luck, b.torn, b.ultimate`; add to `b.basic, b.skill1, b.skill2, b.burst, b.special, b.beastUltimate` (0.1 = that spell hits 10% harder); multiply `b.might` for lasting power multipliers (`b.might *= 3`), `b.life`, `b.timesInk`, `b.timesGain` |
| Beast strength | `Loot.beastShare(id, owned) -> number` | Used by `Power` instead of the rarity table when it exists |
| Messages from the phone | `src/shared/Requests/<Name>.luau` returns `{ Sell = { args = { "id", "int:1:9999" }, rate = 4, burst = 8 } }` | Same words as in `Net.luau`. On the phone: `Actions.ask("Sell", id, n)` |
| Server | `src/server/Systems/<Name>.luau` with `Name.start()` | Started after all core systems |
| Phone | `src/client/Controllers/<Name>.luau` with `Name.start()` | Started after the core controllers |

Names the core looks for: rules `Loot`, `Forge`, `Yard`, `Chapters`, `Bond`, `Daily`; server `Loot`, `Forge`, `Yard`, `Chapters`, `Bond`, `Forms`, `Daily`; phone `Drops`, `Yard`, `Signs`, `Chapters`, `Halos` and a few more, see `init.client.luau`. Tell core if you need another one.

Server calls (`script.Parent.<X>`), all to be registered in your `start()`:
- `Runs.onKill(fn(person, foe, run))` for every enemy. `foe = { kind ("knight" "boss" "beast"), content, role, boss, captain, x, z, last }`, `run = { level, tier, area, index, kind, recommended, bonus, auto }`.
- `Runs.onStep(fn(person, run, now, x, z))` ten times a second or more, for picking things up.
- `Runs.onWin(fn(person, area, info, won))`, `Runs.onOver(fn(person, how, run))` with `how` = `"home"` or `"fell"`. Bank or empty the bag here. Walking on into the next level calls neither.
- `Runs.bag = { count = fn(person) -> number, full = fn(person) -> boolean }`: set it, the core shows what is at risk and auto-farm goes home when it is full.
- `Runs.say(person, "drop", { ... })` puts your own event into the fight's list, in order with the hits. On the phone: `RunView.on("drop", fn)`.
- `Runs.inLobby(person)` true while no run is on.
- `People.onJoin(fn(person))` after a save has loaded, `View.extra(fn(person, out))` to add worked-out fields to the view.
- `Pay.ink(profile, n)` gives ink, `Pay.spend(person, n) -> boolean` takes it or refuses, `Pay.train(person, waves) -> number` gives the power that so many won waves in the best open level would give. Then `People.changed(person)`.
- `Economy.waveInk(profile)` = ink of one plain wave in the best open level, for prices. `Economy.pace` = plain waves a player wins per second while fighting, for gifts and the bond. Power is earned on the hill above all: a striking player gets there about what the next round asks for, fights bring loot, ink and a smaller share of power. Offline pay is 25%.
- `Link.on(name, fn(player, ...))` and `People.get(player)` as before.

No hard wall: `might` has no upper end, book levels have none, levels have none. Every wave gives a fixed share of its own recommended power, so staying in one place gets slower and slower but never stops.

## Beasts: bond, animals, devils
**Bond.** Every beast has a bond with its owner in four stages: Marked, Half armour, Full armour, United (`Config.Bond`). It grows by 1 for a won wave, 3 for a boss, and by training. **The star of a beast is its stage**: `owned.star` in the save, attribute `BeastStar` and `Bond` on the player, `Pose.info(player).bond`. `Rules/Bond`: `strength(star)` (1, 1.15, 1.35, 1.6, 2), `name(star)`, `progress(owned) -> have, need` (need is nil at the last stage). A new stage sends the event `bond` with `{ beast, stage, name }` in a run, or a message in the lobby. `client/Fx/Bond.play(player, beast, stage)` draws it if the file is there.

**Animals.** The old friendly animals are enemies now. A wave may carry them in `info.beasts` (`Config.Animals` says who lives where). They fight with two of their wild attacks, weaker than usual. In the event `round` their card has `kind = "beast"`, `boss = false`, `small = true`.

**Old saves.** An owned animal turns into the new beast that names it in `was`, else into one of the same rank, never into a devil. Stage and training stay.

**Lists of attacks.** A beast with `chain = { attack, attack, ... }` in `Content/Beasts` goes through that list instead of its `basic`. Each may have any shape and its own `warn`.

**Devils** are the beasts in `Content.grind.Beast.devils`. They count 25 times the book from the first minute. Small enemies near their owner step back (`Config.Fight.dread`). `Systems/Forms` writes the attribute `Form` (`"kid"` or `"adult"`), `Controllers/Forms` shows both bodies, `Runs.holdBeast(person, seconds)` keeps the beast from attacking during a scene.

## Tests
`bash tools/test.sh` builds the place and runs all tests in 6 to 8 minutes, four at a time, `bash tools/test.sh "phone bond"` only those. `tests/live` makes sure that shortcuts for testing (TEST tab, K, J, L, cheats) do nothing outside Studio: a new shortcut needs a line there and in `docs/LAUNCH_CHECKS.md`.
