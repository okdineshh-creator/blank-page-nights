# The kit: everything added since LOOKS.md was written

LOOKS.md shows how to start a creature or an effect. This page lists what the shared kit can do beyond that, and what it learned the hard way. All of it runs in the game and in the preview tools with the same code.

## Models (`s:` in a look file)
| Call | What for |
|---|---|
| `s:trail(bone, from, to, colour)` | A ribbon behind a blade, claw or tail during a strike. `from` and `to` are the two ends of its edge on that bone. Shows by itself when the bone is fast enough, also in `look.sh knight ringer attack!` |
| `s:patch(bone, size, at, rot, dir, look, colour, opts, lift)` | A flat shape lying on a rounded body: cheeks, scales, spots. `dir` = which way from the middle of the ball it sits on, `look` = its width and height, `lift` = how far it stands out |
| `s:sideEyes(bone, size, at, dir, look, iris, opts)` | Eyes on the two sides of an animal's head, on the surface of a ball |
| `s:corner(bone, size, at, colour, opts)` | A real point in one single piece: a square foot, its tip above the corner at +x and -z. Claws, thorns, teeth. `Looks/Ten` has `thorn`, which lays it the right way |
| `Kit.Legs.plant(s, legs, clip, paths)` and `Legs.pace(...)` | Feet that stay on the ground while the body moves. For four legs and for heavy steps |

- **A cone costs up to seven parts in a model** (it is built from wedges). For flat teeth and spikes use two wedges back to back. In effects (`d:cone`) a cone is one single piece and cheap.
- A clip may start anywhere: the kit blends from whatever the body was doing.
- **Idling is alive without you.** The kit adds breathing, looking around, shifting weight and small hops to every `idle`. Give `idle` its own character, not its life. `rig:watch(place)` tells a body where to look, `false` = nowhere, `nil` = decide for itself. `s.info.gaze = 0.3` in the look file makes a body look around less, 0 = never.
- Sweeps go from the attacker's left to their right unless the clip says otherwise, so the drawn slash and the arm agree.

## Surfaces
A piece of a model may be `mat = "stone"`, `"marble"`, `"brick"`, `"wood"`, `"cloth"`, `"leather"`, `"metal"`, `"rust"`, `"foil"` (polished), `"sand"`, `"ice"`, `"glass"`, `"neon"` or `"field"`. They are real Roblox materials in the game, and the pictures show their patterns too. Without `mat` a piece is smooth.

## Cloth, robes and the player's own body
- `s:cloth(name, bone, o)` hangs a flowing cloth on a bone: capes, cloaks, banners, ribbons. Inside it is a net of points that moves in even steps of 1/120 second, so it looks the same on a slow phone and on a fast screen. Over the net lies one smooth surface in folds, made of thin pieces whose edges always meet. It returns `cells[row][column]`, `hem[column]`, `left[row]`, `right[row]` (bones, so seams and marks can hang on them) and `rest` (sizes and places while it hangs still).
  - `rows`, `cols`: how many pieces. 14 by 17 is your own cape, 6 by 9 one nearby. `ropes = 1, cols = 1` is the cheap one for ribbons and bodies far away.
  - `weight` and `drag` belong together: both higher = it settles faster, only `drag` higher = it flies higher. 54 and 2.8 is heavy wool. `firm` = how much it dislikes sharp bends, 9 as usual, 22 a cape.
  - `full = { top, hem }`: how much more cloth there is than width, so how deep the folds are. `core` = a strip in the middle that stays flat for a mark.
  - `legs = { { bone, thick, half } }` are round limbs it lies on, `boards = { { bone, width, length, thickness } }` flat things such as coat tails.
  - `over = other`: it lies on another cloth of the same model and stays above every fold of it, `gap` = how far.
- `s:sew(cloth, row, column, function(bone) ... end)` draws something flat, a clan mark for example, and every shape of it then hangs on the piece it lies on, so it bends with the cloth.
- `rig.pose:blow(push)` is a gust: a spell going off, a landing. `Kit.Cloth.wind(at, t)` is the breeze everybody stands in.
- `s:drive(fn)` moves bones from other bones, `pose:chase(name, want, dt, stiff, damp)` is a spring with a memory. The skirt and the sleeves of the robe use both.
- **The robe** is `Looks/Robes/robe.luau`: `robe(s, { clan, rank, fine, body })`. Ten ranks, one per row of `Config.Ranks`. `Looks/Robes/marks.luau` has the four clan marks. `Controllers/Robes.luau` puts it on every player whose attribute `Robe` is not false. The avatar's own limbs hold the bones, so it fits every body and every animation. You wear the fine one (422 pieces, up to 579 at the top rank), the nearest players one of 180 to 259, everybody else one of about 40.
- `Robes.of(player)` is the figure of somebody's robe, `Robes.blow(player, push)` a gust for it.
- **Avatars of other shapes:** the box around the upper body of many modern avatars reaches up the neck, so never hang anything from its upper edge. `Kit.Avatar.shoulder(body)` says how high the shoulders really are, `body.chin` and `body.arms` come from the joints. In the real Studio a slim avatar's face vanished behind the collar before that (25 Dec). Look at any change of the robe on six shapes: `tools/ingame.sh fit saltHerons 1,6 all back,front`; `tests/cloth` fails when something covers a face.
- `Kit.Standin(accent, { clan, rank, fine, bare })` is the player in pictures and films. It wears the robe by itself.
- In `Rigs.build`: `worn = function(rig)` runs before every move and may fill `rig.pose.held[bone] = CFrame`, `loose = true` throws the parts away in the end instead of keeping them for the next one.

- **The bond** with a beast shows on the player in four stages: burning ink on the arm, half armour, full armour with wings, a crown of horns. `Looks/Robes/bond.luau` draws it over the robe, `Controllers/Marks.luau` puts it on every player whose attribute `Bond` is 1 to 4 (set by `server/Systems/Outfit`).

## A beast with two forms
A devil has a Kid that floats behind the player and an Adult for the whole fight, two models of their own.
- `Kit.Change` is the change itself: light is pulled in, a shell of the element shuts, beats and bursts, the Adult rises. Its look is `info.change = { shell, dark, glow, hot, title }`. The way back is short. `Controllers/Forms.luau` plays it.
- `Stage.scene({ length, view, title, under, color })` is a short scene that is only a camera, for something that happens in the world by itself. It hands back a function that ends it early, or nothing if the camera is busy.
- `Painter.steady = true` while a scene must keep step with its sound: no stop and no slow motion then.
- A giant must not attack from inside the player: `c.start` is where the beast itself stands when an attack begins, `c.root` the player, `c.home` where the beast rests. `Steps.beyond(c, turn, far)` is a free place on the other side of the enemies.

- `Kit.Change` styles: `still = true` = the Kid does not spin into the change. In a devil's effects file `whole = true` = it draws the whole change itself and nothing of `Kit/Change` is added. A Kid with a clip `trick` shows it when it is summoned and now and then while its player stands. `info.size` in a Kid's look = it is drawn larger than it is built.
- Glows of a body (`auras`) get the eye in the model's own measure, so they turn to the camera on small and large bodies alike.

## The aura walk (key V, pad Up, a round button)
- **What it is:** the player walks on slowly with the hands in the pockets of the coat, chest out, chin behind the collar. The ground answers every step in the colour of their grimoire, the cape flows and the beast paces half a step behind. Free for everybody, everywhere. An own attack, a dash or jump, a speed run, auto-farm in a fight, a seat or a defeat ends it. While book and beast fight by themselves it stays on.
- **Who decides:** the player's phone asks (`Requests/Stroll`), the server only writes the attribute `Stroll` on the player, and every phone plays it for everybody it sees. The strength of the aura comes from `leaderstats`: a hundredfold more power is a third more of it, and every rank adds a little.
- `Controllers/Stroll`: `Stroll.toggle()`, `can()`, `on`, `changed(fn(on))`, `is(player)`, `of(player)`, `stop()`. It loads by itself with the robes.
- `Kit/Stroll` holds the movement as plain numbers for every shape of body (`body` = lengths of the limbs). `Stroll.SPEED` and `Stroll.STEP` belong together: change one and the soles slide. `tests/stroll.luau` measures them.
- `Controllers/StrollAura` draws everything: `might` 0 to 1 adds rings, cracks, floating stones, light in the eyes and dark flames one after the other. `plain` is the version for people further away than 55 studs or beyond the nearest five.
- `Pose.calm[player]` is how far somebody is in it, 0 to 1: casting arms wait, the beast slows down.
- See it: `tools/ingame.sh aura film` (all cameras, 13 seconds, 5 minutes to draw), `aura at=3.6,8.6` for stills, with `clan=`, `rank=`, `book=`, `beast=`, `star=`, `power=`, `cut=2` (one camera). `tools/view/heard.py` and `sound.py` put the game's own sounds under it.

## The joints of a player's body
- **Never look for `Motor6D` alone.** Since 27 May 2026 Roblox builds the bodies of players with `AnimationConstraint` instead, and by the end of 2026 every game gets them (devforum.roblox.com/t/4656414, create.roblox.com/docs/reference/engine/classes/AnimationConstraint). A search for `Motor6D` then finds nothing and says nothing.
- `Controllers/Joints.luau` knows both, and the old body with six parts: `Joints.of(character)` gives them by name (`RightShoulder`, `Waist`, `LeftKnee`), `Joints.pose(joint, turn, share)` lays our turn over the animation, `Joints.add(joint, turn)` adds to it. Do it in `RunService.PreSimulation`, after the animation of this frame and before it is drawn.
- Seen in the real Studio on 25 Dec: `RightShoulder` is an `AnimationConstraint` and lies in `RightUpperArm`.
- **Never write `Transform *= turn` yourself.** Roblox lets the animations of a body far away rest for some frames (`Animator.EvaluationThrottled`). Then your own turn of the last frame still stands in the joint, and the limb spins. `Joints.add` always starts from what the animation wrote.

## Neon
Studio shows neon about half again as bright as its colour, so light colours turn white. `Painter` and `Rigs` darken it once with `Paint.glow` for everything that stands in the world. Materials do the opposite: of a colour, cloth keeps a sixth of the light, granite a fifth, slate and metal about 60 %. `Paint.body` gives that back in the same two places, so always choose the colour you want to see. `STRENGTH` above it turns the correction down for everything at once. Give neon pieces their real colour and never darken them yourself. The preview tools brighten neon by the same share, so pictures come out right.

## What bosses can do (`Types.Attack`, `Types.Boss`)
- `turn` = every further ring or star is turned by so many degrees. A ring with an `angle` leaves an opening that wide: the floor shows it as an arc with a green lane, that is the way out.
- `waves` = how often all lines of a star land, `count` = how many lines. The floor shows the lines.
- `hunt` = so many marks one after the other, `gap` seconds apart, each where the player stands by then. `leap` = it jumps to the mark and lands with the blow.
- `rows` in a boss = how it puts its attacks together in each phase, read by `Systems/Bosses`. Numbers and rules belong to the bosses thread, `tests/bosses.luau` checks them.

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
- A cue may carry `after = seconds` behind its name: so long after `"hit"`, `"each"` or `"last"`, negative = before it. Bosses wind up faster in later phases, so tie their cues to the blow, never to seconds from the start.
- `foes = function(t, c, at, foe) -> CFrame?` in an entry lifts, tilts or drags what you see of every enemy while the effect runs. Only the picture moves, the fight knows nothing of it.
- `Kit.Depth`: a beast's own row may bring its own `depth`, and `open = 0` leaves the book's part out.
- `attack.force` says how hard a body takes a blow when the kind of attack alone would say something else, 3 throws it.
- `Content.magic(row)` gives the colours of a book, beast or devil. Use it instead of looking up the element: devils and their books have colours of their own.
- **Shapes inside each other hide each other.** Neon pieces are solid light: a white core inside an orange flame is invisible. Push the inner one toward the camera: `at + (d.eye - at).Unit * size`. `Kit.After.near(d, at)` gives that direction.
- **There is a limit for the pieces of all effects together** (`Painter.limit`, 1,500 to 3,000, on weak phones 420 to 600). It rises while pictures come fast and falls while they come late. A great scene gets its pieces first and old small effects leave for it, so a scene should stay below about 1,500 pieces to look whole everywhere. `Painter.missed` counts pieces that found no room. `tests/pieces.luau` checks it.
- **Finished bodies wait for the next one of their kind**, 8 of a kind and 4,000 pieces in all, 1,500 on weak phones (`Rigs.parked`). Beyond that the one that has waited longest goes. Before 25 Dec, 06:10 IST, there was no limit for all together, and an hour of farming filled the memory with every enemy the player had ever met.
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
| `tools/ingame.sh fx water.skill1 '!dob.attack1' '@bossEnter'` | Effects through the game's own player, `!` = cast by an enemy, `@` = a shared moment from `Fx/Common` |
| `tools/beast.sh deadweight` | Every check of one finished beast or devil at once, 7 to 10 minutes (`quick` behind the id: 3 minutes): errors, every attack against a full wave, home, a fall or a swap in the middle, twenty players, what stays behind (pieces, sounds, sky, light, screens, the player's body), pieces and time per picture on a weak phone. Answers in `out/beast/<id>` |
| `tools/ingame.sh stage puddle.ultimate film` | An ultimate through the player's camera |
| `tools/ingame.sh crowd film` | Everybody standing around: do they look alive? |
| `tools/ingame.sh fit saltHerons 1,6 all back,front,side,game` | The robe on six body shapes, `slim` is like the avatar in our Studio pictures. `fine=1`, `bond=4` as below |
| `tools/ingame.sh robe all 1,6,10 front,back,run,dash,cast` | The robe: clans, ranks, views. `fine=1` is what others look like from afar |
| `tools/ingame.sh cape saltHerons 6 film` | The cape on the test course: stand, walk, run, turn round, dash, stop, jump, spin. `close` = near the camera, numbers instead of `film` = stills at these seconds, `on=1,-11,280` = on the finished map |
| `tools/battle.sh bond=4 rank=7 seconds=37` | A whole fight on the finished map with the screens and the game's own sounds. Without sound files it stays silent |
| `tools/battle.sh play=first seconds=58.5` | The first minute of a new player: grimoire, first fight, clan, forge, first barrier, first wave. It does what `tests/first.luau` does, so change the steps there (`tools/lune/newcomer.luau` only adds the fingers) |
| `lune run tools/lune/loop -- out/x.json play=first seconds=200 stills=events` | Plays a new player's first minutes and takes a picture after every event. After the first wave a pretend player goes on. Then `node tools/duel/shoot.js out/x.json x-w.jpg` and `node tools/view/screens.js out/x.json x-w.jpg x.jpg` |
| `tools/ingame.sh party 4,6,8,10 film` | Four players, one of each clan, on the finished square. First `lune run tools/world/look chimewick out/world/evening.json 100 0 sunset` |
| `tools/ingame.sh many` | How long a frame takes with 24 knights |
| `tools/fight.sh stills="2 5 9 12"` | **The real game**: server, phone and screens with a test player. Without `stills` it makes a film |

A film of the real game takes about seven minutes for 20 seconds, stills about one minute. `tools/battle.sh` records with three machines at once: 5 minutes for a film of one minute, then about 25 minutes for drawing it. The same settings and `seed` give the same film, so a moment can be looked at first with `stills=`. `KEEP=1` uses the last build again. The settings are at the top of `tools/lune/fight.luau`.
