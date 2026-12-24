# Core loop (server and client wiring)

You own the server, `init.client.luau`, `State`, `Actions`, `RunView`, `Input`, `Camera`, `Pose` (the avatar's casting arms), Net, Config, Rules, Content and tests. The data is written and passes 1,067 checks (`lune run tests/rules`). Decisions behind it: `DECISIONS.md`.

## How a fight works
- **One run per player.** A `Run` has members (up to 4, only the owner until `Flags.joinRuns` is on), an area, a round number, enemies, a state. Everything for a run is sent only to its members.
- **Enemies are plain tables**, no parts, moved 10 times a second: walk toward the nearest member until inside `reach`, wait for a cooldown, start an attack (`warn` event), stand still until it lands, hit whoever is still inside the drawn shape. Give 0.15 s of mercy and test the place the player had when the hit landed minus their lag.
- **What was drawn is what hurts.** Compute the shape once at `warn` time, send it, test against the same shape.
- **Damage.** Player attack: `attack.damage x bookPower` per hit (beast attacks use `beastShare x` the same book power, so a beast adds its share of power per second). Enemy attack: `attack.damage x recommended x healthPerPower x enemyDamage`.
- **Enemy health.** Round health = `recommended x Rounds.seconds(info) x efficiency`, shared out by each knight's `health` weight. Find `efficiency` with the bot so a fight at equal power lasts the seconds in `Config.Fight`.
- **Cast.** The phone sends slot and maybe a tapped enemy. The server checks cooldown (minus `boosts.speed`), picks the target (tapped, else nearest in reach, captains first), computes hits and times, sends `cast` and `hit`. Allow 10% early for lag.
- **Ultimate.** Slot `ultimate` = the beast's ultimate, or the book's `burst` with no beast. Enemies in the run hold still for the cutscene (4 s), the caster is safe for 4.5 s, damage lands at `hitAt` (2.8 s after the tap, 1.15 s for a book's burst, 0.35 s for the short version). Other runs never notice.
- **Dodge.** 0.35 s of safety every 2 s. The phone moves the body, the server only grants the safety.
- **Rounds.** Barrier first (state `barrier`, only once ever per area, 12 s of damage, 4 crack stages), then `Rounds.get(area, n)` forever, 2 s apart. After a captain falls, if `area.wild` has a beast this player never beat, insert `Rounds.wild`. In loops 2 and up the last mid-boss slot is a wild beast, taking turns through `area.wild`.
- **Losing** costs nothing: `down` for 3 s, same round again, full health.
- **Auto** casts every slot when ready, keeps the ultimate for bosses, never dodges, walks the avatar near the enemies (client moves it), goes back one loop after two losses in a row.
- **Snapshots.** `Net.pack` to the members on the unreliable `Snap`, 10 a second, skipped when nothing moved.
- **Ground.** Local coordinates are the same in every area: arrive at z = 70 looking toward -z, barrier at z = 15, ring 1 at (0, -60) radius 48, others at (115, -60), (-115, -60), (0, -175). Pick a ring no other run in the server is using. World x = `area.origin.x + local x`.

## Systems to write
Guard (types, ranges and rate limits straight from `Net.Requests`), Profiles, State (send only what changed), Runs, Combat, Enemies, Beasts, Books (altar, equip, upgrade), Library (vessel), Rebirth, Auto, Offline (starts the second you leave), Boards, Codes (list on the server only), Friends, Presence (what others wear), World (teleport, stream before moving), Cheats (Studio only), SelfTest (green or red per system on the first Play in Studio).

## Reuse from the old game
`docs/old/ProfileService.old.txt` has a saving module worth adapting: `UpdateAsync` with a lock `{ id, at }`, a failed load is never replaced by a fresh profile, kick when another server holds the save, separate Studio store, memory fallback, retries, `BindToClose`. `docs/old/` also has Net, Odds, Parties and Boards. Treat them as reading material; bring over what fits and rename everything.

## Testing without Roblox
`tools/lune/sim.luau` runs the built place with its own clock and stand-ins for services, remotes and data stores.
```lua
local sim = Sim.new("dist/game.rbxl")
sim:start("ServerScriptService/Server")          -- runs init.server
local p = sim:join("Tester", 101)                -- a player joins
sim.taps[1] = function(player, remote, ...) end  -- see everything the server sends
sim:run(60)                                      -- one minute passes
sim.storeDown = true                             -- the data store fails
```
Write a bot that plays by hand-like rules (reacts in 0.25 s, dodges 70% of warnings) and one that only uses auto, then tune `Config` until `Config.Milestones` pass.
