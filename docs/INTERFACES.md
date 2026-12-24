# How the pieces talk to each other

Read `OWNERSHIP.md` first, then only the page for your job: `RUN.md` and `CORE.md` (rules and server), `LOOKS.md` and `KIT.md` (creatures, books, effects), `WORLD.md`, `UI.md`. **`RUN.md` is newer and wins where the two differ**, above all for the fight events and for levels.

## Folders
| Path | In Roblox | What |
|---|---|---|
| `src/shared/Content` | ReplicatedStorage.Shared.Content | what exists and every number: `Content.area/knight/boss/beast/book/spells/clan/element/attack[id]`, lists `Content.areas/openAreas/beasts/books/clans`, `Content.spellsOf(bookId)` |
| `src/shared/Rules` | Shared.Rules | formulas: `Power.of(profile)`, `Power.word(power, recommended)`, `Rounds.get(area, number)`, `Economy.*`, `Odds.*`, `Goals.next(profile)` |
| `src/shared/Looks` | Shared.Looks | how things look, one file each, loaded only on phones and in tools |
| `src/shared/Kit` | Shared.Kit | model builder, animation, drawing |
| `src/shared/{Theme,Config,Net,Types}` | Shared | colours and fonts, pace numbers, messages, type shapes |
| `src/server` | ServerScriptService.Server | all decisions |
| `src/client/Controllers` | StarterPlayerScripts.Client.Controllers | state, input, camera, stage, sound |
| `src/client/UI` | Client.UI | screens. Never touches a remote |
| `src/client/Fx` | Client.Fx | one effect per attack id |
| `src/world` | ServerStorage.WorldBuild | code that builds the areas |

Ids are lowerCamel and never shown. Names are shown.

## Rules everybody follows
1. The server decides every hit, coin and drop. Phones draw and send button presses.
2. Something missing must still work. No look file: the generic body appears. No effect file: a tinted default plays. No sound: silence. So any thread can finish in any order.
3. Every fight is private to its run. Never freeze, move or endanger anyone else.
4. Phones first: 812 x 375 landscape, one thumb each side.
5. Two settings always apply: `effects` (light or full) and `flashes` (on or off). Off means no full-screen flash at all, use a soft dim instead.
6. Colours, fonts and tween times come from `Theme`, never typed in place.

## Client modules (core writes them; anyone may call them)
```lua
local State = require(Controllers.State)
State.view                      -- Types.View: everything saved plus power, health, xpNeed, rank, goal ... nil until loaded
State.on("ink", fn(view, old))  -- key of the View that changed, or "*" for any. Returns a function that disconnects
State.ready(fn)                 -- runs once the first View is here

local Actions = require(Controllers.Actions)   -- every request, checked again on the server
Actions.chooseElement(id)  .chooseClan(id)  .enterArea(id)  .leave()  .cast(slot, enemyId?)  .dodge()  .setAuto(on)
Actions.equipBook(id)  .equipBeast(id)  .equipAlly(slot, knightId?)  .upgradeBook()  .rollBook(times)  .openVessel()
Actions.rebirth()  .claimOffline()  .redeem(text)  .setting(name, value)
-- slot: "basic" "skill1" "skill2" "special" "ultimate"

local Run = require(Controllers.RunView)       -- the fight you are in
Run.area          -- area id or nil
Run.phase         -- "none" "barrier" "fight" "rest" "down"
Run.round         -- { number, kind, loop, recommended, word, boss?, beast?, enraged? }
Run.me            -- { hp, max }
Run.enemies[id]   -- Foe: { id, kind = "knight"|"boss"|"beast", content = "ringer", name, pos, face, hp, max, boss = bool, rig }
Run.boss          -- the Foe whose bar belongs at the top, or nil
Run.cool[slot]    -- { ready = os.clock time, length = seconds }
Run.auto          -- bool
Run.on(event, fn(e))            -- events below. Returns a function that disconnects
```

## Fight events (`Run.on`)
The server sends them in order; `RunView` adds `e.foe` and `e.pos` (Vector3).

| Event | Fields | When |
|---|---|---|
| `enter` | area | you arrived in an area |
| `leave` | | back to the square |
| `barrier` | hp, max, crack (0 to 3) | the barrier was hit. crack 3 = it broke, the area opens |
| `round` | number, kind (`wave mid captain wild`), loop, recommended, word, boss?, beast?, enraged? | a round starts |
| `spawn` | list of { id, kind, content, x, z, face, hp, max } | enemies appear |
| `warn` | id, attack, x, z, face, tx, tz, hitAt (server time), spots? ({ {x, z}, ... } for rain, flood and chain) | an enemy starts an attack. Draw the floor warning until `hitAt` |
| `cast` | by (user id), attack, x, z, face, tx, tz, target?, hitAt | you, your beast or a friend starts an attack |
| `hit` | id, n (damage), hp, big, attack, by, stun? | an enemy was hurt |
| `die` | id, by, last (bool), x, z | an enemy fell |
| `phase` | id, n | a boss changes phase |
| `hurt` | n, hp, max, attack? | you were hurt |
| `heal` | hp, max | |
| `down` / `up` | seconds / hp | you fell / you are up again |
| `clear` | number, kind, ink, xp, torn?, colour (0 to 100), x, z (where the last one fell) | round won |
| `captain` | boss, first, book? | a captain fell. book = id if it dropped |
| `wild` | beast, first, torn | a wild beast was beaten |
| `auto` | on, loop | auto-farm changed or moved |

## Attacks
Shapes and fields are at the top of `Types.luau`. `warn` is the time from start to first hit. Effects and clips are found by the attack's `fx` and `clip` (default: the attack id and `"attack"`). Bosses use clips `attack1` to `attack4`; beasts `attack`, `special`, `ultimate`; books `basic`, `skill1`, `skill2`, `burst`.

## Effects
```lua
-- src/client/Fx/Spells/water.luau
return {
	["water.basic"] = {
		length = 0.5,                       -- seconds on screen, or function(c) -> seconds
		draw = function(d, t, c) end,       -- called every frame, t = seconds since the start
		cues = { { 0, "sound", "water.cast" }, { "hit", "shake", 0.2 } },   -- "hit" = when it lands
	},
}
```
`d` is `Kit.Draw` (list in `LOOKS.md`). A default effect in the element's colour plays for any attack that has no file yet, so the game never waits for one.

`c` has:
| Field | Meaning |
|---|---|
| `attack` | the data of the attack |
| `color` | the element: main, light, deep, glow (Color3) |
| `from` | live CFrame of the hand, book or mouth it leaves from |
| `socket(name)`, `bone(name)` | live places on the attacker's own model, or `from` when there is none |
| `root` | the caster on the ground, facing -z |
| `to` | Vector3 on the ground it is aimed at, `target()` = live place of the target |
| `hit` | seconds until it lands |
| `hits`, `spots` | list of `{ t, at, big }` and of Vector3 for attacks that land more than once |
| `seed` `power` `mine` `low` `calm` | same number for everyone, 0 to 1, cast by this player, weak phone, flashes off |

Cues: `sound name`, `shake 0 to 1`, `flash color`, `split 0 to 1` (chromatic), `burst` (hit sparks at the target), `number`. Files in `Fx/Common` use the same shape.

### Ultimates
A beast's ultimate entry also has a `scene`. Stage runs the shared part (bars, book opens, pages, the beast's name) and then plays yours:
```lua
["amberhorn.ultimate"] = { length = 3.2, hit = 2, draw = draw, cues = cues, scene = {
	beast = function(t, c) return CFrame, scale end,          -- where the big beast stands. nil = hidden
	camera = function(t, c) return eye, look, fov, roll end,  -- Vector3, Vector3, degrees, degrees
	dim = function(t, c) return 0 end,                        -- 0 to 1, how dark the world gets
} }
```
`t` starts when the beast bursts out of the book. `hit` is when the damage lands in your time; Stage changes the speed so it matches the server. The beast plays its `ultimate` clip on the same clock.
How long the whole scene is depends on the beast's rarity: the table is in `LOOKS.md`, the numbers in `Kit/Depth`. Write a deep one with `hit = 2` and `length` about 3.2 on your own clock, the kit fits it to the table. A tap after 0.4 jumps to just before the hit. Auto uses the short version in waves (`cast.short`): the beast leaps out and hits at 0.35, the camera never moves. Other players see the beast full size in the world, without the camera.
A book's `burst` with no beast: hit at 1.15, camera back at 1.9. Same `scene`, only `camera` and `dim`.

## Controllers others may call
```lua
Fx.play(id, c)                          -- core calls it for every cast and warn
Sound.play(name, { at = Vector3?, pitch = 1, volume = 1 })   Sound.music(name, mood)   Sound.duck(seconds)
Screen.shake(power)  Screen.flash(color, alpha)  Screen.split(power)  Screen.slow(seconds)  Screen.number(...)   -- all obey the settings
Rigs.spawn(kind, contentId, { at = CFrame, detail = 1..3, tier = 0..4, colour = 0..1, scale = 1 }) -> rig   -- kind: Knights Bosses Beasts Grimoires
Rigs.build(sheet, { at, detail, parent, colour, scale }) -> rig           -- the same from any finished Kit sheet
rig:move(cf)  rig:play(clip, { speed })  rig:stop(clip)  rig:bone(name)  rig:socket(name)  rig:colour(0..1)  rig:flash(color)  rig:shove(dir, power)  rig:mood(face)  rig:Destroy()
Rigs.show(kind, contentId, viewportFrame, { tier, colour, clip }) -> rig  -- the same model inside a screen, for cards
Stage.ultimate(cast, info)              -- the cutscene. Stage.busy() is true while it holds the camera, Stage.release() gives it back
UI.toast(text, tone)  UI.open(screen)  UI.close()  UI.hud(visible)  UI.bars(on)   -- bars = cutscene bands
```

## Summon show **(may change)**
`Reveal` carries what was won, already saved: `{ source = "vessel"|"altar"|"starter"|"captain", items = { { kind = "beast"|"ally"|"book", id, isNew, star, feed } }, aspect = "bright"|"burning", pity }`. The show can never change the result. It always has Skip, and a short version after the first time.
