# How to make a creature, a book or an effect

Style rules are in `STYLE.md`. Finished examples to copy the quality of: `Looks/Beasts/puddle` with `Fx/Beasts/puddle`, `Looks/Grimoires/tideAtlas`. What the kit learned since: `KIT.md`.

## One file, one creature
`src/shared/Looks/<Knights|Bosses|Beasts|Grimoires>/<content id>.luau`
```lua
--!strict
-- Ringer: a small bell knight with a hand bell bigger than his head.
local Kit = require(script.Parent.Parent.Parent.Kit)
local Aura = Kit.Aura

return function(s: Kit.Builder)
	s:palette({ skin = "F0C9A0", coat = "5A3E8E", trim = "E2B04A", dark = "2A2536" })
	s:bone("Hips", "Root", { 0, 1.5, 0 })           -- name, parent, place from the parent, turn
	s:bone("Chest", "Hips", { 0, 0.6, 0 })
	s:soft("Chest", { 1.4, 1.1, 0.9 }, { 0, 0.5, 0 }, "coat")
	s:mirror(function(side, L)                      -- left (-1, "L") and right (1, "R")
		s:bone("Arm" .. L, "Chest", { side * 0.85, 0.9, 0 })
		s:tube("Arm" .. L, { { 0, 0, 0 }, { side * 0.2, -0.9, 0 } }, 0.42, 0.34, "coat")
	end)
	s:eyes("Head", { 0.36, 0.1, -0.78 }, { 0.3, 0.42 }, "5A3E8E")
	s:socket("Hand", "ArmR", { 0.2, -1, 0 })
	s:clip("idle", { length = 2, loop = true, waves = { { "Chest", "y", 0.05, 2 } } })
	s:clip("attack", { length = 1, hit = 0.6, keys = { ArmR = { { 0, 0, 0, 0 }, { 0.35, 150, 0, 0, e = "out" }, { 0.6, -40, 0, 0, e = "in" }, { 1, 0, 0, 0 } } } })
	s:aura(Aura.ring({ radius = 1.6, color = Color3.fromHex("F5C542") }))
end
```
Space: studs, feet at y = 0, facing -z, right is +x, turns in degrees. Heights: light and caster knights 5.5, heavy 7, mid boss 11, captain 15, beast at your side 5 to 6 (it grows to about 24 in its ultimate).

### Shapes
| Call | Notes |
|---|---|
| `s:box(bone, {x,y,z}, at, colour, opts)` | plain block |
| `s:soft(bone, {x,y,z}, at, colour, cut)` | block with its edges cut off, three parts. Use it instead of box for bodies |
| `s:ball(bone, {x,y,z}, at, colour, opts)` | any oval. Long thin ones make horns, claws, ears, petals, flames |
| `s:cyl(bone, d, h, at, colour, opts)` | upright round post |
| `s:wedge(bone, {x,y,z}, at, colour, opts)` | ramp, tall at the back |
| `s:cone(bone, radius, height, at, colour, opts)` | point along +y, base at `at`: horns, teeth, icicles |
| `s:tri(bone, a, b, c, thick, colour, opts)` | flat triangle through three points: sails, wings, petals |
| `s:curve(bone, { {x, y, z, thick}, ... }, n, colour or list, opts)` | smooth bend of `n` ovals: horns, necks, tails, arms. Prefer it over `tube` for anything that bends |
| `s:mask(bone, {x,y,z}, at, { glow, drop })` | the plain mask with two lit eyes a wiped knight wears. Give the real face `on = "full"` |
| `s:tube(bone, points, d0, d1, colour)` | rounded limb, horn or tail through points |
| `s:stack(bone, {{d,h},...}, at, colour)` | bells, hats, skirts from slices, bottom to top |
| `s:eyes(bone, at, {w,h}, iris, { tilt, brow, turn })` | blinking eyes with moods open, angry, happy, hurt |
| `s:chain(name, parent, count, at, step)` + `s:sway(bones, { stiff, lift, wind, hang })` | cloaks, tails, ribbons, hair that trail by themselves |

`opts`: `rot = {x,y,z}`, `mat` (smooth metal foil cloth wood stone sand ice glass neon field), `a` (1 solid), `d` (detail: 1 always, 2 medium, 3 full only), `face` (`"open|angry"`: only with these faces), `on` (`"drained"` or `"full"`; for beasts `"small"` or `"big"`: only at your side, or only in the ultimate form), `shadow`, `line = false`.
Colours are palette names or six letter hex. The drained (paper and ink) version is made for you; `s:drained({ coat = "..." })` overrides it.
Budget, parts at detail 1 / all: knight 55 / 110, boss 90 / 190, beast 70 / 140, book 40 / 90 (130 at cover tier 4). A wave has 5 to 8 knights on screen, so mark trim as `d = 2` or `d = 3`.
Books: the file is `return function(s, tier)`, tier 0 to 4 for book levels 1, 5, 10, 15, 20.

### Clips every model needs
| Kind | Clips |
|---|---|
| Knight | `idle` `walk` (loops), `attack` (with `hit`), `hurt`, `fall`, `spawn`, `cheer` (as an ally) |
| Boss | `idle` `walk`, `attack1` to `attack4` (with `hit`, match `Content.boss[id].attacks[n].clip`), `intro`, `roar` (new phase), `fall` |
| Beast | `idle` `walk`, `attack` `special` `ultimate` (with `hit`), `appear`, `hurt`, `fall`, `happy` |
| Book | `idle` (loop), `basic` `skill1` `skill2` `burst` (with `hit`), `open` (ultimate), `appear` |

Keys: `{ time, rx, ry, rz, x =, y =, z =, e = "out" }`, `e` = how it arrives: `lin in out smooth back snap fall hold`. A clip only moves the bones it names, so legs keep walking under an arm attack. Waves: `{ bone, "ry", amount, period, phase }`. `faces = { { 0, "angry" }, { 0.8, "open" } }`, `cues = { { 0.3, "step" } }`. The game stretches a clip so `hit` lands exactly with the real hit.
Every move needs three beats: gather (30 to 50% of the time), strike (fast, `e = "in"` or `"snap"`), settle. No two creatures may share an attack motion.

### Aura
`s:aura(function(d, t, c) ... end)` draws every frame around the model. `c.root` is the ground under it, `c.bone(name)` and `c.socket(name)` places in the world, `c.power` 0 to 1, `c.low` weak phone, `c.clip("attack")` seconds into that clip or nil, `c.big` true in the ultimate form. Ready-made pieces: `Aura.ring`, `Aura.motes`, `Aura.flame`, `Aura.orbit`, `Aura.glow`. Each creature needs something of its own on top.

## Drawing (`d`) for auras and effects
Nothing is created or cleaned up: each frame, say what should be visible at time `t`.
`d:ball(at, size, colour, alpha, mat)` `d:box(...)` `d:post(at, width, height, ...)` `d:cone(at, radius, height, colour, alpha)` `d:ring(at, radius, width, colour, alpha, arc)` `d:disc(at, radius, colour, alpha, arc)` `d:light(at, colour, range, power)` `d:beam(a, b, width, colour, alpha)` `d:path(points, w0, w1, colour, a0, a1)` `d:zap(a, b, width, colour, alpha, seed)` `d:wall(at, radius, height, colour, alpha, arc)` `d:sparks(at, t, { n, color, speed, ... })` `d:motes(...)` `d:glyph(at, radius, colour, alpha, t, open, sides)`.
`at` is a Vector3 or CFrame, colours are Color3, alpha 1 is solid, default material is glowing neon. Rings lie flat and their arc is centred on the front. `Kit.Ease` has `at`, `outQuad`, `back`, `bump`, `pop`, `rand`. `d:sheet(at, width, height, { bottom, ..., top }, alpha)` a flat painted sheet whose front has a gradient. Stay under 120 pieces on screen at once for a spell, 350 for an ultimate.

## Ultimates grow with rarity
The rarer the beast, the longer, bigger and more layered its ultimate. `Kit/Depth` holds the numbers, the server times the damage with them, the kit does the rest from the rarity in `Content.beast`. Never write your own timing.

| Rarity | First blow | Player is back | Camera | Own world | Blows | Ground stays marked |
|---|---|---|---|---|---|---|
| Common | 0.8 s | 1.5 s | stays with the player | no | 1 | 2.5 s, 10 studs |
| Uncommon | 0.9 s | 1.7 s | stays with the player | no | 1 | 3 s, 12 studs |
| Rare | 2.2 s | 3.4 s | yes | yes | 1 | 5 s, 16 studs |
| Epic | 2.5 s | 3.9 s | yes | yes | 2 | 6 s, burns, 18 studs |
| Legendary | 2.8 s | 4.5 s | yes | yes | 3 | 8 s, burns, 20 studs |
| Mythic | 3.0 s | 5.0 s | yes | yes | 3 | 10 s, burns, 22 studs |

Your effect has a clock of its own: `hit` is the moment of the first blow on it, `length` its end. Pick what suits the drawing (a deep one: `hit = 2`, `length = 3.2`), the kit stretches the part before the blow to fit the table.

**Shallow (common, uncommon): quick, small, readable.** Crouch, one move, one burst. `scene = { beast = fn }` and no `camera`. The kit adds a half-second flash from the book.
```lua
Hound["emberHound.ultimate"] = { hit = 0.65, length = 1.35, draw = leap,
	cues = { { 0, "sound", "fire.cast" }, { "hit", "sound", "fire.burst" }, { "hit", "shake", 0.35 }, { "hit", "tint", 0.3, "FF9A3D" } },
	scene = { beast = function(t, c) return cframe, 1.6 end } }
```
**Deep (rare and up): a scene in layers.** Telegraph (cracks, shadow, light under the ground), main strike, ring of force, late blast, and what stays on the ground.
```lua
Beast["x.ultimate"] = { hit = 2, length = 3.2, draw = fn, cues = { ... },
	scene = { beast = fn, camera = function(t, c) return eye, look, fieldOfView, roll end,
		dim = function(t) return 0.3 end, tint = function(t) return Color3, 0.4 end,
		realm = { sky = { "FFE9A8", "FF9470", "34246B" }, floor = { "1F4E96", "2F6BB8" }, rim = "F2FCFF", things = function(d, t, c) end } } }
```
- **`realm`, the beast's own world.** Painted paper rolls down around the fight, ink runs over the floor, and at the end the real place is painted back. Every deep ultimate has one, no two look alike, and the beast lives in it: a sea, a forge, a storm. `sky` from the horizon up, `floor` ground colour then brush strokes, `rim` the edge of the ink. `things` draws what stands on the horizon: three to eight big shapes (a sun, towers, clouds) that move. `Kit.Realm.round`, `cloud` and `edge(c.realm, angle, up, inside)` put them on the sky; let them rise with `c.realm.sky` (0 to 1). Only the caster sees it, so `draw` must still make sense in the real place (`if not c.realm then`).
- **Aftermath.** Without a word from you the kit draws a mark for the element: scorched and burning ground, puddles, frost, a crater, ash. For your own: `after = function(d, t, c, depth) end`, `t` in seconds after the first blow, for `depth.after` seconds. Build with `Kit.After.stain`, `cracks`, `flames`, `smoke`, `floor(c)`, `fade(t, depth.after)`, or call `Kit.After.draw(d, t, c, depth)` and add to it.
- **Later blows.** The kit draws a ring for the second and a gathering late blast for the third at the times in `Depth`. Set `blows = { 0, 0.5, 1.2 }` only if your `draw` or `after` draws them all itself.
- **Cues** `{ when, kind, value, colour }`. When: seconds on your clock, `"hit"`, `"each"` or `"last"`. Kinds: `sound`, `shake` 0 to 1, `split` (colour fringes), `flash`, `burst`, `vignette` 0 to 1 with a colour, `tint` 0 to 1 with a colour, `haze` 0 to 1 (hot air). Shallow ones use a faint tint and a small shake. Keep vignette, haze and split for the deep ones.
- **Silhouette first.** One moment where the whole beast stands dark or bright against its own sky, then the strike. The camera never sits behind the book or the player when the blow lands.
- **See it:** `tools/ingame.sh stage puddle.ultimate 0.3 0.9 1.5 2.2 2.6` gives stills in `out/ingame.jpg` (seconds after the tap), `tools/ingame.sh stage puddle.ultimate film` a film in `out/ingame.mp4`. `Fx/Beasts/puddle.luau` is the sample for a deep one.

## See it without Studio
```
tools/look.sh knight ringer              -> out/ringer.jpg      four sides, drained version, key moments of every clip
tools/look.sh knight ringer attack       -> out/ringer-attack.jpg   eight frames of one clip
tools/look.sh knight ringer attack.mp4   -> a film of it
tools/look.sh fx water.skill1            -> frames of an effect
```
Look at the picture after every change. If it reads as "a stack of blocks", it is not finished: change the outline first, then colour blocking, then detail.
