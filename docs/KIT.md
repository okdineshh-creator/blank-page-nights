# The kit: everything added since LOOKS.md was written

LOOKS.md shows how to start a creature or an effect. This page lists what the shared kit can do beyond that, and what it learned the hard way. All of it runs in the game and in the preview tools with the same code.

## Models (`s:` in a look file)
| Call | What for |
|---|---|
| `s:trail(bone, from, to, colour)` | A ribbon behind a blade, claw or tail during a strike. `from` and `to` are the two ends of its edge on that bone. Shows by itself when the bone is fast enough, also in `look.sh knight ringer attack!` |
| `s:patch(bone, size, at, rot, dir, look, colour, opts, lift)` | A flat shape lying on a rounded body: cheeks, scales, spots. `dir` = which way from the middle of the ball it sits on, `look` = its width and height, `lift` = how far it stands out |
| `s:sideEyes(bone, size, at, dir, look, iris, opts)` | Eyes on the two sides of an animal's head, on the surface of a ball |
| `Kit.Legs.plant(s, legs, clip, paths)` and `Legs.pace(...)` | Feet that stay on the ground while the body moves. For four legs and for heavy steps |

- **A cone costs up to seven parts in a model** (it is built from wedges). For flat teeth and spikes use two wedges back to back. In effects (`d:cone`) a cone is one single piece and cheap.
- A clip may start anywhere: the kit blends from whatever the body was doing.
- **Idling is alive without you.** The kit adds breathing, looking around, shifting weight and small hops to every `idle`. Give `idle` its own character, not its life. `rig:watch(place)` tells a body where to look, `false` = nowhere, `nil` = decide for itself. `s.info.gaze = 0.3` in the look file makes a body look around less, 0 = never.
- Sweeps go from the attacker's left to their right unless the clip says otherwise, so the drawn slash and the arm agree.

## Surfaces
A piece of a model may be `mat = "stone"`, `"marble"`, `"brick"`, `"wood"`, `"cloth"`, `"leather"`, `"metal"`, `"rust"`, `"foil"` (polished), `"sand"`, `"ice"`, `"glass"`, `"neon"` or `"field"`. They are real Roblox materials in the game, and the pictures show their patterns too. Without `mat` a piece is smooth.

## Cloth, robes and the player's own body
- `s:cloth(name, bone, o)` hangs a flowing cloth on a bone: capes, cloaks, banners, ribbons. It feels its weight, the wind, the run and the legs in front of it, and lies in folds. It returns `cells[row][column]` (bones, so marks and hems can hang on them) and `sizes[row]`. `weight` and `drag` belong together: both higher = it settles faster, only `drag` higher = it flies higher. 54 and 2.8 is heavy wool. `ropes = 1, cols = 1` is the cheap one for bodies far away.
- `rig.pose:blow(push)` is a gust: a spell going off, a landing. `Kit.Cloth.wind(at, t)` is the breeze everybody stands in.
- `s:drive(fn)` moves bones from other bones, `pose:chase(name, want, dt, stiff, damp)` is a spring with a memory. The skirt and the sleeves of the robe use both.
- **The robe** is `Looks/Robes/robe.luau`: `robe(s, { clan, rank, fine, body })`. Ten ranks, one per row of `Config.Ranks`. `Looks/Robes/marks.luau` has the four clan marks. `Controllers/Robes.luau` puts it on every player whose attribute `Robe` is not false. The avatar's own limbs hold the bones, so it fits every body and every animation. You and the two nearest players wear the fine one (about 160 pieces, up to 250 at the top rank), the rest a light one of 14 to 20.
- `Robes.of(player)` is the figure of somebody's robe, `Robes.blow(player, push)` a gust for it.
- `Kit.Standin(accent, { clan, rank, fine, bare })` is the player in pictures and films. It wears the robe by itself.
- In `Rigs.build`: `worn = function(rig)` runs before every move and may fill `rig.pose.held[bone] = CFrame`, `loose = true` throws the parts away in the end instead of keeping them for the next one.

## Fighting weight
- The kit gives every blow a short stop, a shove, dust and, for heavy ones, a throw into the air. The server decides which: `hit.lift` (how heavy the blow was, 1 to 4), `hit.stagger` (a boss off balance), `miss.perfect` (a dodge at the last moment), `phase` (a boss changes).
- `Kit.Feel.power(attack, heavy, since)` is how hard a blow should feel, 1 to 4. `Feel.blow(power, height, boss)` turns that into stop, knock, throw and camera shake. Use them instead of inventing numbers.
- Rig methods for it: `rig:launch(dir, height, time, rest, flips)`, `rig:freeze(seconds, shake)`, `rig:shove(dir, power)`, `rig:flash(colour)`. Also `rig:has(clip)`, `rig:show(on)`, `rig:resize(scale)`, and `rig.height` in studs.

## Effects
- An entry may have `move(t, c) -> CFrame` for attacks that carry the attacker along: a leap, a charge. `c.home` is where it started, `c.target()` where the target stands now.
- `["<beast>.fight"]` is an optional move for the time between attacks: circling, hopping, swimming.
- `draw(d, t, c)`. Floor warnings of enemies are drawn by the kit from the attack's shape. Do not draw your own.
- `c.enemy` = cast by an enemy, `c.arena` = the circle of the fight, `c.step` 1 to 3 and `c.heavy` = which blow of the three-beat basic attack this is.
- Cues: time, then what, then how much. When: seconds, `"hit"`, `"each"` (every landing of an attack with several), `"last"`. What: `sound shake split flash vignette tint haze ground`, and for heavy moments `stop slow impact lines`. `flash` takes a colour name of the element (`main light deep glow`). `burst` and `number` do nothing here, the server's own hit events make the sparks and numbers.
- **Shapes inside each other hide each other.** Neon pieces are solid light: a white core inside an orange flame is invisible. Push the inner one toward the camera: `at + (d.eye - at).Unit * size`. `Kit.After.near(d, at)` gives that direction.
- `d.eye` is the true place of the camera, also for models on cards. `d.low` is the light version: other players' books and beasts use it too. Halve the count of small pieces when it is set.
- `Kit.Water` has a tongue, a crown, a wave, a swell, a whirl, a drill, bubbles and splashes. `tongue` and `crown` take `{ deep, main, light, foam }`, so lava and ink work as well.

## What stays on the ground (`Kit.After`)
| Piece | Notes |
|---|---|
| `After.stain(d, floor, r, colour, a, seed, n, mat, rim, wide)` | A blot that spreads and dries up from the edge. Keep it opaque: overlapping blobs then read as one shape. `rim` = a glowing edge |
| `After.cracks`, `After.flames`, `After.flame`, `After.smoke` | Cracks that grow, flames that lick and hop, one single flame, rising smoke |
| `After.draw(d, t, c, depth)` | The finished mark for the element. All ten kinds of magic have their own |
| `After.blow(d, t, c, number, r)` | The later blows of a deep ultimate. The third is the element's own: fire column, geyser, ice spears, rock pillars, whirlwind, lightning, bell, tower of pages, crystals, ink jet |

`tools/ingame.sh fx deep fire.burst` shows an effect with its full mark and all its blows. A mark has its own sound cue, `"ground"`.

## Ultimates in the game
- `Kit.Depth` has every time and every share of the damage by rarity. The server uses the same file.
- `Rigs.spectacle(place)` keeps everybody else out of the picture while the scene runs. Stage calls it for you.
- `scene.tint` colours the whole picture, `scene.dim` darkens the world, `scene.realm` paints the beast's own world.
- If the player is taken to another place during a scene, the camera cuts. It never flies through houses.

## See it
| Command | Shows |
|---|---|
| `tools/look.sh knight ringer attack!` | The blow itself in eight frames, with its trail |
| `tools/play.sh amberhorn.special` | Beast, clip and effect together |
| `tools/ingame.sh fx water.skill1 '!dob.attack1'` | Effects through the game's own player, `!` = cast by an enemy |
| `tools/ingame.sh stage puddle.ultimate film` | An ultimate through the player's camera |
| `tools/ingame.sh crowd film` | Everybody standing around: do they look alive? |
| `tools/ingame.sh robe all 1,6,10 front,back,run,dash,cast` | The robe: clans, ranks, views. `fine=1` is what others look like from afar |
| `tools/ingame.sh party 4,6,8,10 film` | Four players, one of each clan, on the finished square. First `lune run tools/world/look chimewick out/world/evening.json 100 0 sunset` |
| `tools/ingame.sh many` | How long a frame takes with 24 knights |
| `tools/fight.sh stills="2 5 9 12"` | **The real game**: server, phone and screens with a test player. Without `stills` it makes a film |

A film of the real game takes about seven minutes for 20 seconds, stills about one minute. `KEEP=1` uses the last build again. The settings are at the top of `tools/lune/fight.luau`.
