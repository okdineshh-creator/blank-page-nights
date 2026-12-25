# The ten devils: brief, state, how they are built, and every design and move in words

Written so that somebody who cannot open the chat, the pictures or the videos can go on. The 30 videos are the person's own and never go
into this repository or into the game. They lie on the person's Mac in `Desktop/All animations (DEVIL)`, named `NN Name 1 Kid.mp4`,
`NN Name 2 Adult.mp4`, `NN Name 3 Ultimate.mp4`. If you can reach the Mac, look at them (contact sheets with ffmpeg) before you build.

## 1. State (25 Dec 2026, 09:00 IST)

| | Devil | State |
|---|---|---|
| 01 | Deadweight | finished, `open = true`, in the game since version 16 |
| 02 | Halfpast | finished, `open = true`, on the master, comes with the next place file |
| 03 | Strikethrough | **on the shared folder, `open = false`.** Done: Kid and Adult with every clip, change, content row (blows of the ultimate at 6.9 and 8.0, at 2.0 only light, flash and shake), drawing helpers in `Looks/Ten/Strikethrough.luau`. Written but never drawn or tested: `Fx/Ten/strikethrough.luau` with fight, basic and special. **Missing:** in that file `.ultimate` (scene with camera and `foes`, pattern `Fx/Ten/halfpast.luau`; the clip already has its times), `.linger`, `.wild1` to `.wild3`; then pictures, `tests/ten`, `tools/beast.sh`, sound test, sheet; then take `unfinished` out of its row and set `open = true`. Corrects section 5: the Adult does carry the greatsword while walking, blade behind its back; the Kid's sword circles it all the time; left and right there are the viewer's. |
| 04 to 10 | Quillflock, Bottomwell, Rimejaw, Snuffwick, Blockquote, Proofglare, Lastword | studied in words (section 5), no code yet. Their sounds are already in the game |

Nothing of the ten has been seen in the real Roblox Studio yet, only in our own preview pictures and the simulator. Say so in reports and
ask for Studio screenshots. Open question to the person (asked 25 Dec 08:22 IST, no answer yet): whether Deadweight's red chest sun and
black hole should be changed before players see him, because they are close to a character of another work.

## 2. The person's brief, in their words

> You are building the Devil-rank companions for my Roblox game in Roblox Studio. The folder I added has 30 videos showing how they move and
> fight. Rebuild those animations and effects in my game. Start now with devil 01. You don't need to ask me anything that is answered below.
>
> WHAT THE FILES ARE: Ten devils, three videos each, numbered in build order:
> 1 Kid = small form that hovers behind the player
> 2 Adult = towering form: transform, stance, walk, attack, signature attack
> 3 Ultimate = the adult's biggest attack, with its own camera shots
> The devil and the move are named bottom left in each video.
>
> WHY: The videos are your guide for poses, timing, effects and camera. Don't upload them or play them in the game. Looks come from the kid
> and adult designs already in this project, so don't redesign them. Movement comes from the videos.
>
> WHERE EACH PART GOES (seconds in the video, give or take 0.2)
> Kid: 0-3.2 idle loop | 3.2-6 trick, on summon and now and then while idle | 6-end follow loop while the player moves
> Adult: 0-1.3 kid turns into adult | 1.3-3.1 stance loop | 3.1-5.3 walk loop | 5.3-7.4 attack | 7.4-end signature
> Ultimate: the whole video. Only the player who uses it gets the camera shots.
> 01 Deadweight is longer. Kid: 0-4, 4-7.1, 7.1-9.7. Adult: 0-1.5, 1.5-3.7, 3.7-6.3, 6.3-8.4, 8.4-13.
>
> THE TEN DEVILS (numbers = seconds of the big moments: put shake and flash there, and damage where an enemy is hit)
> 01 Deadweight, gravity. Aura: orbiting rubble. Red: eyes, cracks, body marks. Trick: heavy pebble. Attack: heavy claw 6.9. Signature: gravity
> crush 10.5, 11.6. Ultimate: Dead centre 8.6. Lifts a black hole overhead, the floor is torn up into it, it closes its hand and everything bursts out.
> 02 Halfpast, time. Aura: broken clock. Red: second hand, brooch. Trick: stopped fall. Attack: clock hand 5.8, 6.5. Signature: six-arm time
> freeze 8.5, 10.2. Ultimate: The long minute 3.7, 7.6, 9.0. Giant dial on the floor, twelve clock hands fall and stick, then the dial breaks.
> 03 Strikethrough, sword. Aura: floating sword. Red: line over the eyes, cuts. Trick: three cuts. Attack: greatsword slash 5.8. Signature:
> strike out 8.5, 9.7. Ultimate: Final edit 2.0, 6.9, 8.0. Swords stand in the floor, cuts cross the whole screen, one last line goes through everything.
> 04 Quillflock, ravens. Aura: drifting feathers. No red. Trick: burst of feathers. Attack: talons and quills 5.6, 5.9, 6.4. Signature: raven
> swarm 10.2. Ultimate: Black flock 7.1. The flock becomes one giant raven in front of a white moon, then bursts into feathers.
> 05 Bottomwell, ink. Aura: rising ink. No red. Trick: into the puddle. Attack: coil whip 5.8, 6.1, 6.6. Signature: abyss spikes 8.8, 9.8.
> Ultimate: No bottom 6.8, 7.5. The floor turns to ink, eyes look up from below, a ring of spikes closes in and bursts.
> 06 Rimejaw, ice. Aura: frost shards. No red. Trick: breakfast. Attack: hammer slam 5.9, 6.6. Signature: black ice eruption 8.6, 10.1.
> Ultimate: Hard winter 5.6, 6.2, 7.4. Blizzard, then two jaws of ice bite shut and shatter.
> 07 Snuffwick, black fire. Aura: black embers. Red: the ember on its wick. Trick: the wick goes out. Attack: staff and bell 5.8, 6.2, 6.8.
> Signature: black fire vortex 10.1. Ultimate: Last light 4.4, 6.8, 7.6. All light goes out, the ember walks through the enemies, a giant bell
> drops over them, cracks and bursts.
> 08 Blockquote, space. Aura: floating cubes. No red. Trick: over there. Attack: flying fists 5.8, 6.2, 6.7. Signature: severance 8.9, 10.1.
> Ultimate: Cut from the page 6.6, 8.1, 8.7. Frames a piece of the world, cuts it into tiles, presses it into one small box, bursts into cubes.
> 09 Proofglare, eyes. Aura: watching eyes. Red: irises. Trick: caught you looking. Attack: stare 5.9, 6.6. Signature: binding curse 10.1.
> Ultimate: Every eye 7.0. Third eye opens, the sky fills with eyes, ribbons bind the enemies, the whole screen blinks shut and opens on the blast.
> 10 Lastword, words. Aura: whispered letters. Red: inside the mouth. Trick: a word gets out. Attack: one word 5.8, 6.2. Signature: word
> shockwave 9.7, 10.0. Ultimate: The last word 1.6, 4.8, 7.5. Mouth stitches tear, letters fill the sky, it screams, all letters join into one
> giant letter that stamps down, the mouth is sewn shut again.
>
> HOW TO WORK
> 1. One devil at a time, 01 to 10. For each: kid, adult, ultimate.
> 2. If you can't play video, use ffmpeg to put about 12 stills per video on one contact sheet, more around the big moments. Only open the
> devil you are working on, to save tokens.
> 3. Match the poses on the devil's own joints, then add the effects, then the ultimate's camera.
> 4. Use the companion, input and damage code my game already has. Don't build a second system beside it.
> 5. Test in Play mode, compare screenshots with the stills, fix what is off, then go on.
> 6. After each devil, tell me in max 4 lines what works and what is next. Then carry on without waiting for me.
>
> RULES
> - Only black, gray and white. Red only where listed.
> - Blocky R6 proportions, like the designs.
> - Every aura and attack looks different. No recolors of another devil.
> - Keep the short freeze, black-and-white flash and speed lines on big hits. They are part of the style.
> - Ultimates get the most effort.
> - Clean up every effect when it ends so the game doesn't lag.
> - Leave out what is only for the video: gray room, gray dummies, the running figure, the text and the black bars.
>
> DON'T WORRY ABOUT: Small gaps. Pick what looks closest to the video, keep going, and mention it in your report. Only stop and ask me before
> you delete or overwrite my work, spend Robux, or publish.

And above it: "Please follow them strictly. If you want to improvise, have any suggestions, or have any questions, ask me before proceeding.
[...] Everything should be seamless, not just adding these videos. Their background should be dynamic. It should react to the enemies and
everything like that."

What that means here: the surroundings of an attack are real effects in the arena that follow the real enemies (where they stand, when they
are hit, thrown or die, how many there are). Never a painted picture behind the devil. Other rules that hold for every devil: not in level 1,
unbeatable, secret from players and the public (never on the game page, icon or shop pictures), its own book, nothing copied from other works.

## 3. How a devil is put together

Ids: deadweight halfpast strikethrough quillflock bottomwell rimejaw snuffwick blockquote proofglare lastword. All files belong to `ten` in
tools/owners.txt. Copy Halfpast, it is the cleanest pattern.

| File | What |
|---|---|
| `src/shared/Content/Ten/<id>.luau` | the content row: rank DEVIL, `open`, basic, special, ultimate, `depth` (the scene's length and blows) |
| `src/shared/Looks/Kids/<id>.luau` | the Kid: clips idle, happy, walk (= follow), turn, back, trick. `s.info.change`, `s.info.floats`, `s.info.size` |
| `src/shared/Looks/Beasts/<id>.luau` | the Adult: clips idle, rise, appear, fold, walk, attack, special, ultimate, hurt, fall, happy, roar |
| `src/shared/Looks/Ten/<Name>.luau` | what both bodies share: the head, the arm, the wing, the weapon |
| `src/client/Fx/Ten/<id>.luau` | the moves: `<id>.fight .basic .special .ultimate .linger .wild1..3` |
| `src/client/Fx/Devils/<id>.luau` | Kid into Adult and back, made with the shared `Fx/Ten/Turn.luau` |

- **Drawing kit**: `Looks/Ten/init.luau` (Ten.*: paint, thorn, disc, eye, lids, brow, grin, maw, cap, lock, wing, move, on, beat, `aim` = say where
  an arm points instead of angles, and the aura pieces), `Looks/Ten/Halfpast.luau` (a fan of blades as a wing: `Half.wing`, `Half.fan`),
  `Looks/Devil.luau`. Feet at y 0, front is -z, the viewer's left is the model's right (x > 0). docs/LOOKS.md and docs/KIT.md explain the rest.
- **Effect kit**: `Fx/Ten/Tenfx.luau` (X.*: rings, orbs, slabs, craters, pull, shock, crescents, speed lines, lens, chips, film camera, `stop` =
  freeze a real enemy, `wait`, `aside` = whoever stands between the camera and the devil steps aside, `veil` and `floor` = grey room).
- **Real enemies move with the effect** through `foes = function(t, c, at, foe) -> CFrame?` in an entry. Leave kind "barrier" and helpers of a
  boss still climbing out alone. `foe.rig:freeze(seconds, shake)` freezes one.
- **Blows**: a basic with several blows into one enemy: `count`, `gap`, `same = true`. In a special the times before the blow are given
  relative to "hit" (`after = -0.4`), because in a speed run the blow lands 0.35 s after the start at the latest.
- **Cues**: sound, shake, flash, stop, impact (black-and-white frame, 0.04 to 0.12 s), lines, haze, ground, `{ t, "still", seconds, strength }` =
  colours drain away. Never "split" for the ten, no tint, never `os.clock()` in anything drawn in a fight (use the seconds given or Tempo.clock()).
- **Ultimate**: row `depth = { level = 7, open = 0, hit, hold, safe, blows = { { at, share }, ... }, realm = false }`; the entry's
  `scene = { beast, camera, dim, cut = true }`. The picture is letterboxed, only 76 % of its height is seen: stand about 1.3 times as far away as
  the video's camera. A black devil needs a grey room behind it (`X.veil(..., 4C4D58)` and `X.floor`, dim about 0.25), a black one swallows it.
- **Every Adult needs a "roar" clip** with the cue `{ 0.56, "roar" }`, and nothing of its aura before face and chest from 0 to 1.8 s of it (the
  forge scene films it there).
- **Limits**: Adult about 500 parts, Kid about 350, effects on weak phones 420 to 600.
- **Traps**: a ring's radius is its outer one; large white neon burns out; light grey turns pink in the evening arena unless it is neon or lit by
  the aura's own light; "smooth" black turns brown in the sun, use neon black; no `s:trail` on something that jumps; the same sound name is not
  played again while it still rings; heavy effects must begin over three or four pictures instead of one.

**Pictures and tests**: `tools/change.sh <id> <times>` (the change), `tools/duel/duel.sh <id> chimewick "<parts>" <times>` (a move against enemies in
the arena), `tools/check.sh`, `lune run tests/ten <id>`, `tools/beast.sh <id> quick` (real fights on strong and weak devices, needs `open = true`),
`bash tools/test.sh ten forms devil bond`. When all pass: `open = true`, `tools/put.sh ten`.

**What every video has in common**: the change (Adult 0 to 1.3): the Kid is pulled into a ball, a shell of black petals with white edges closes round
it, a white ring and a wall of light run out over the floor (red ring for devils with red), it opens and the Adult stands there in smoke. It is
one shared function, `Fx/Ten/Turn.luau` with `red = true or false` and small own parts per devil. Big hits: about 0.05 s of an inverted
black-and-white frame with speed lines, then a white burst.

## 4. The two finished ones

- **01 Deadweight**: its files are the truth. Later polish: let the slabs of the crush and of second 6.5 of the ultimate begin over three or four
  pictures (slowest picture on weak phones).
- **02 Halfpast**: its files are the truth. Silver hair, monocle with a clock, striped waistcoat, wings of clock hands before a dial. Trick: gears fall,
  it snaps, they hang still. Attack: two blows with a giant clock hand into the same enemy. Signature: six arms, claps, everything stands still,
  it walks behind them, time goes on and the blows land at once. Ultimate: dial of light on the floor, twelve pale hands fall and stick, colours
  drain, it walks through the frozen enemies, the hands turn once more, the dial breaks.

## 5. The others: design and moves

Left and right are the viewer's. "Body" = the Adult from floor to head top. Seconds are those of the videos (Kid / Adult / Ultimate each have
their own clock). "Inverted" = the short black-and-white frame. Colours: black, greys, white; white edges glow. All ten share: a pale,
rounded block as head (about 1.6 wide where the body is 2.3 wide), black block body, block arms and legs, hands with four long claws, black
flames with white edges behind head and shoulders, a few small ones drifting up.

### 03 Strikethrough, the sword (element of its book: air)

**Design.** Black slanted angry brows above a white blindfold with grey edges; a double red neon line lies across the blindfold. On the Adult the
red line goes on as a long tapering spear of light, about two head widths to the left, short to the right. Adult mouth: black zigzag teeth on a
white strip; Kid: a small frown with one white fang and a small grey nose. Three slanted black strokes on the left cheek. Black shiny hair: fringe of
five to six scallops, long thin strands beside the face, a topknot, the Adult also a long tail of hair down its back. Black kimono; a grey-white
diagonal line over the chest from the right side of the neck to the left waist, crossed by a red slash from upper left to lower right; belt of two
to three pale bands with a small knot. Upper sleeves black with a white-edged cap, forearms wrapped in six white ribs that widen towards the wrist,
black hands with dark grey conical claws. Adult legs: black pleated trousers, rounded knee plate with a white edge, six-sided blue-grey shin plate,
pale foot wrap, black sandal. **Back: a fan of straight swords** round both shoulders, each about 0.6 wide (body = 6), dark blade, grey bevel along
one side, white glowing edge along the other side and the slanted tip. Adult angles up from the side and lengths, each side: 84 degrees 4.5, 61 5.0,
35 4.8, 9 4.1, -20 3.3, -46 2.8, -70 3.0, short ones between near the shoulder; Kid six to seven per side from 75 to -45. **Greatsword** in the
Adult's right hand: 5 long, 0.75 wide, grey bevel, white edge below and at the tip, two red cracks across it, small guard. The Kid sits in the
air, legs forward, dark square soles towards the viewer, jagged white trouser hems; a small sword (white guard, black hilt) floats beside it.

**Kid.** Idle: sits, bobs; at 0.6 a thin red cut flashes diagonally; 1.1 raises its right arm; the sword floats round it. Trick, three cuts: 3.5 a dark
bevelled stone block as tall as itself falls from above at the left, 3.7 it stands; 3.9 first white cut from lower left to upper right with speed
lines, 4.05 second one nearly upright, 4.2 third one red; until 4.5 three thin lines stay on the block (white X and a red one); 4.7 white star,
4.9 the block falls apart in six to seven pieces, 5.2 pieces on the ground with white rings, 5.5 sword over its shoulder. Follow: sits flying beside
the player, sword behind it, white motion lines.

**Adult.** Stance: left leg forward, greatsword held low out to its side, the other forearm across the chest with claws up. Walk: no greatsword in the
hand, arms half bent, heavy steps, leaning forward. Attack, one blow at 5.8: 5.4 draws the sword back over its head (wide white crescent with a red
outer edge), 5.6 waits with it behind, left arm before the face, 5.74 crescent up and over, 5.86 inverted (black crescent, red edge), 5.95 white
explosion, 6.05 the enemy thrown up and away, stones, an upright white spindle in the ground, 6.2 to 6.5 sword low on the other side, a trench of slabs with
a thin red line runs on behind the enemy, 6.9 stance. Signature, strike out, blows 8.5 and 9.7: crouches beside the enemies; 8.2 a red line grows from
its eyes through all of them; 8.5 it is on their far side, a dark red after-image stays where it was, 8.6 a white streak through them; 8.8 the after-image
dissolves in red lines, the enemies stand bent and frozen, the red line stays; until 9.65 it slowly puts the sword away with its back to them; 9.72
inverted with a black and red spindle along the line; 9.9 explosion, a long lying spindle (white edge, black body, red core), enemies thrown up,
rings of light on the ground; 10.7 enemies fall among slabs, it stays crouched.

**Ultimate, Final edit, blows 2.0, 6.9, 8.0.** 0 to 1.6 portrait: from slightly left, then straight before the face, greatsword upright at the left, claws lifted
beside the face, white sparks, the red line grows across the whole screen. 1.7 cut to wide: small in the distance, sword raised over its head, tip
glowing red, enemies round it. 2.0 inverted, it rams the sword into the floor, speed lines; 2.3 a ring wall of white light runs out, red cracks on the
floor. 2.6 a red circle on the floor, white stars where swords break out; 3.1 to 3.6 ten to twelve swords, twice as high as an enemy, stand in a ring round the
enemies, white edges glowing. 4.0 to 5.8 the camera is close and swings round it: four to five slashes, each a huge white crescent across the whole screen
with speed lines; every slash leaves a thin straight line, white or red, across the whole screen that stays. 6.0 to 6.8 still: it stands in front,
sword lowered, about ten lines cross the picture, the enemies stand bent and frozen. 6.9 last crescent, white with a red outer edge; 7.0 inverted, all
lines black; 7.2 the lines grow thick (black core, white or red rims) and the picture seems cut along them; 7.5 white and red blades burst out of the middle; 7.8
enemies thrown up, white rings on the floor; 8.0 inverted with red spindles; 8.3 wide: one last line, white, black and red, lies through everything from
edge to edge, slabs fly; 8.7 a red ring and a white ring run out over a torn floor; 9.5 to the end calm portrait: it stands among slabs and swords
stuck in the floor, one forearm lifted beside its face.

Sounds in the game: draw cut slash strike swords cuts line (each as `strikethrough.<word>`).

### 04 Quillflock, the ravens (paper). No red

**Design.** Head: white with two very large black eye patches (tall ovals, each a third of the head wide) that end below in three to four black
spikes; in each patch a white glowing upright ring as the eye. Kid mouth: a tiny black "w" with one long black fang between two white ones; Adult: a wide
row of black jagged stitches. **A raven's skull worn as a hood**: white bone dome, beak pointing down between the eyes, two big round sockets at
the upper corners with a black eye and white pupil under a heavy slanted white brow, small nostrils; two quill nibs on stalks stand up at the outer corners.
**The hood is a mask on a hinge**: it can tip down over the face, then only a huge white bird skull with a long beak down to the chest is seen. Black
shaggy feather hair at the sides and down the back to the hips, its outline glowing white from behind. Black body with five pairs of curved white ribs
on the chest and small vertebrae between them. Forearms and shins: three to four grey bands between two hems of pointed arches; four pale claws on hands and
feet. Adult: a coat of long black feathers from shoulders and hips to the ankles, square knee plates. Wings of broad black feathers with a pale shaft and
a white glowing V at every tip: the Kid has one pair (eight feathers in a fan, sideways), the Adult two (great ones raised, span 1.6 bodies, seven to eight long
feathers with two rows of coverts; small ones at hip height spread downwards). Aura: black feathers and thin quills tumble down round it; three to six ravens
(spindle body, forked tail, two fan wings, tiny white eye) circle over the Adult's head.

**Kid.** Idle: hovers, arms hanging in front, wings beat slowly, tilts its head at 2.6. Trick, burst of feathers: 3.4 folds the wings round itself, 3.8 the
skull falls over its face, it curls up and spins with white motion rings; 4.55 it bursts: gone, about forty feathers in all directions, a white ring on
the ground, speed lines, four to five ravens; 5.0 the ravens circle and gather a little to the right and higher; 5.35 it is back there, still
curled up under the skull; 5.8 shows its face again. Follow: behind the player, wings beating in a V, motion lines.

**Adult.** Stance: legs apart, arms half raised with the claws to the front, wings open, head tilts. Walk: heavy steps, claws swinging in front, wings beating.
Attack, talons and quills, 5.6, 5.9, 6.4: 5.4 turns side-on and crouches; 5.6 claw swipe from upper right to lower left (white crescent); quills like
needles stick in the enemy; 5.9 second swipe, a wide white crescent upwards; 6.1 to 6.3 waits, the wing drawn back; 6.4 inverted: both wings throw a storm of
long black quills down to the lower left; 6.7 the enemy flies up, about twenty-five quills as long as a leg stick slanted in the ground in a white ring; they
sink until 7.3. Signature, raven swarm, blow 10.2: 7.5 crouches under the closed skull behind the enemies; 7.9 screams: two transparent spheres with
white rims grow; from 8.2 about sixty ravens stream out from behind it and fly a wide loop round the enemies with thin white lines of flight; 9.3 the
loop closes; 9.8 a ball of ravens as high as the devil covers the enemies and shrinks; 10.2 inverted; 10.3 white explosion with long rays, 10.4 a dome, the ravens
fly off in all directions like a fountain; 10.7 enemies thrown up, slabs in a crater, ravens past the camera; until 11.3 feathers rain.

**Ultimate, Black flock, blow 7.1.** 0 to 1.3 portrait: skull closed, one eye glowing beside the beak, claws lifted at both sides; the camera goes nearer, it bows
until the beak fills the picture; 1.4 throws its head up and screams, ring, speed lines. 1.7 cut to wide: spheres of sound, white ring, enemies
round it. 2.1 to 3.6 a funnel of ravens and feathers rises round it, wide at the top, thin white rings of wind; the enemies are dragged in and lifted, circling.
4.4 the flock thickens above. 4.8 it is **one giant raven** over the devil: black body, head in profile to the right with one glowing eye, wings of two rows
of grey feathers, before a white full moon with a thin ring round it; until 6.0 it beats its wings, enemies float round it. 6.3 climbs with narrow
wings, small before the moon; 6.6 dives as a black point with upright white lines; 6.8 the camera looks up at it; 7.0 falls beak first, wings folded over it
like a hood; 7.1 inverted, it hits the ground: a black column, black spikes; 7.4 dome, a crater of slabs like black feathers with white cracks; 7.6 ravens
burst out in all directions, enemies are thrown past the camera; until 8.8 feathers everywhere, black cracks like roots; 9.2 to the end portrait among
slabs, wings open, head tilting, a raven settles on its hand.

Sounds: caw feathers talons quills swarm wings moon burst.

### 05 Bottomwell, the ink (ink). No red

**Design.** Long black hair with grey shine falls over the left half of the face and to the shoulders. The visible eye (right): a black almond with an eye of
rings (white ring, black ring, white dot), two ink tears run down to the jaw, thin brow. Kid: a small smile; Adult: a wide mouth of black
jagged teeth, ink dripping over the chin. Two black horns like small antlers, forked into two or three curved prongs, drops hanging from them. **Three
stacked white rings as a collar** up to the mouth, dark drops hang from them. Black robe with a white mark on the chest: a ring with a dot above two drop
loops. The cape over the sleeves and the robe's hem end in a grey line drawn like dripping ink (long and short U waves). Black hands, grey claws. **Ink
bat wings**: six fingers per wing, a small hook at the end of each and two to three floating beads of ink beyond it, skin cut in arches with a white glowing
edge. Adult: larger wings raised, dark knee plates, robe strips to the floor, and **four tentacles** from the back (blue-grey, as thick as an arm), each with a
white leaf-shaped blade with a black slit at its end. It stands in **its puddle**: a black pool with a thick white uneven edge, the Adult's with six to eight small
curved spikes of ink in it. Aura: drops of ink with white rims rise from the puddle.

**Kid.** Idle: hovers over the puddle, sways as if under water. Trick, into the puddle: 3.4 looks down, 3.8 sinks in with a grin, wings flat on the
surface; 4.2 only the puddle is left, with rings; 4.6 it slides a little to the right; 5.0 the Kid shoots up out of a crown splash (black, about eight
points with white edges), arms raised; 5.4 drops fall and draw rings on the floor. Follow: glides behind the player and leaves small puddles.

**Adult.** Stance: upright, forearms before it with hanging claws, the tentacles snake. Walk: glides without steps, the puddle flows along. Attack, coil whip, 5.8, 6.1,
6.6: 5.6 draws in, 5.8 whips with two tentacles from the right (two white crescents), drops with white rims fly; 6.1 from the other side; 6.5 lifts everything overhead;
6.6 inverted, slams down; 6.9 a crown splash as high as the enemy (about ten points with white edges) throws it up; it sinks until 7.3. Signature, abyss
spikes, 8.8 and 9.8: 7.9 a black pool with a white edge grows under the enemies, they sink to the ankles, rings; 8.8 inverted; 9.1 about twenty-five dark
grey ink spikes, slightly curved, shoot out of the pool with small white splashes, higher and higher until 9.7, from the edge to the middle; 9.8 inverted, one giant spike in the
middle; 10.0 white explosion; 10.1 a crown of white-edged points round it, enemies thrown up, drops; 10.7 crown and spikes fall back; 11.1 rings, the pool closes.

**Ultimate, No bottom, 6.8 and 7.5.** 0 to 1.3 portrait: the eye, then the camera glides down the body, 1.4 to the puddle's white edge, which begins to run. 1.7 wide
from above: the pool runs out in white rings under the enemies; 2.1 to 3.0 the whole floor is black with white arcs, they sink to the knees; 3.1 the
devil sinks too, 3.6 it is gone, the enemies are in to the chest; 4.0 black hooks like fins circle between them; 4.4 camera straight from above; 4.8 **two giant eyes
open in the floor below them** (white almonds, ring pupils) and look about until 5.4; 5.6 low, only heads on a flat black floor; 5.9 to 6.6 a ring of about
sixteen giant dark claws grows round them until it fills the picture; 6.8 inverted, they close to a cone with crossed tips; 7.0 white star at its tip, ring; 7.2 it
stands and throbs; 7.5 inverted, it swells and bursts; 7.8 dome of light, a crown of ink; 8.0 to 8.5 double crown splash, the devil rises in the middle of it, enemies fly;
9.2 rings run out; 9.7 to the end portrait: a ball of ink with a white ring floats over its claw, drops hang in the air.

Sounds: puddle rise coil spikes deep ring burst (the ring closes 1.75 s after the start of `ring`).

### 06 Rimejaw, the ice (frost). No red

**Design.** Blue-grey face; a bushy black mane of short thick locks with grey tips; two branching antlers of pale ice (four to five prongs each); a white
snowflake pin in the hair. Heavy slanted pale brows, black cat eyes with lashes, white with an upright slit pupil; a dark snowflake on each cheek. **Jaw mask**: a black
studded band under the nose from which white icicles stand up like lower teeth, more icicles hang below it. When it roars or grins the mouth behind is
open with pointed teeth. Black coat with grey seams, small square white buckles down the middle, a fringe of white icicles at sleeves, hem and boots. Adult: **a collar of
ice scales** in three rows from the neck to the belly and over the shoulders, five to six large ice spikes on each shoulder; its right arm is covered in ice
blades, the left one a black block fist with a grey frame and four ice claws. **Wings**: a jointed grey bar rises from each shoulder, seven to eight long
icicle blades hang from it (longest outside, a white glowing line along each), small spikes stand on top. A ring of ten to fourteen pale ice spikes grows
round the Adult's feet and goes with it. Aura: long double-pointed crystals float round it, small glowing six-armed snowflakes, cold mist at the feet.

**Kid.** Idle: hovers, a hand before its mouth, looks up and down. Trick, breakfast: 3.4 holds up a big three-pointed star of ice with both hands, 3.8 opens its mouth wide,
4.1 bites: splinters, white lines, eyes shut with pleasure; 4.6 leans back and swallows, crumbs on the floor; 5.0 breathes out a cold cloud to the lower right, and
five to six ice spikes grow there in a curved row with a frost star on the floor; 5.8 looks at it, content. Follow: behind the player, crystals trail.

**Adult.** Stance: broad, fists before it. Walk: heavy, swings the ice arm, a thin white ring and spikes with each step. Attack, hammer slam, 5.9 and 6.6: 5.4 turns side-on, the arm
goes up behind it, 5.8 leans up; 5.9 inverted, a black crescent from above: slams it down; 6.1 the enemy is **frozen in a pale crystal** twice its height with a skirt of
about fourteen slanted ice bars, ring wall; 6.6 second blow with the other arm: white explosion, the crystal breaks, 6.9 the enemy flies up and left, splinters, mist.
Signature, black ice eruption, 8.6 and 10.1: 7.9 roars straight up (breath of mist and ice, three rings of sound at 8.2); 8.6 slams both arms on the floor, grey flash; 8.9 ring,
the enemies are lifted; 9.1 about twenty **black ice prisms** shoot out of the ground in a wave away from it, slanted, the farthest three times as high as an enemy;
until 9.7 they stand with the enemies pinned on them, frost lines over the floor; 9.8 white cracks run up through them; 10.1 inverted, all shatter; 10.3 white explosion low over the floor,
10.5 splinters and enemies fly; until 11.3 mist and snow.

**Ultimate, Hard winter, 5.6, 6.2 and 7.4.** 0 to 0.7 portrait with closed eyes, snowflakes; 0.8 opens them; 1.4 to 1.9 draws breath: white lines rush into its mouth from all
sides, light behind the teeth. 2.1 wide: roars, two rings; 2.6 to 3.7 blizzard from its mouth across the arena: white streaks, snow, mist; the enemies turn pale, frost
cracks run over the floor, ice grows on them. 4.0 a half ring of black ice teeth grows round the enemies, 4.4 the lower jaw is complete (about sixteen teeth), above appears the
**upper jaw**, as large, slanted, points down. 5.6 inverted, it bites shut; 6.0 opens; 6.2 inverted, bites again; until 6.9 it stays shut, the teeth interlocked, a ring of
frost. 7.0 the camera is behind the devil, large at the right, white cracks run over the jaws at the left; 7.4 it strikes them with its arm; 7.6 white explosion;
7.8 dome and column of light, a ring of splinters, enemies thrown; 8.5 mist with its shape in it; 9.7 to the end portrait in snow and mist, it grins and breathes out.

Sounds: crunch hammer ice blizzard jaws shatter.

### 07 Snuffwick, the black fire (fire). Red: only the ember on its wick and the light it throws

**Design.** Its hair is **white candle wax**: a dome with a small knob like a candle's top, thick runs of wax hang into the forehead and down both sides, ending in drops. On
top a short black **wick**: normally a tall black flame with a white edge stands on it, when it is out the tip is a glowing red ember. A real candle (white, dripping, black
flame) stands on a small black dish at each upper corner of the head. Eyes: black patches with an upright white flame-shaped pupil, black spikes below them. Kid: small
smile; Adult: a wide grin of pointed teeth. **The chest is a black birdcage**: round rim at the neck like a barrel, wax drops hanging from the rim, thin grey bars,
inside it a white drop-shaped flame with a black mark. Sleeves with a torn white wax cuff, black claws. Adult: long black trousers with peaks at the knees, wax on
the arms and small candles on the shoulders, **a long staff** in its right hand whose top bends over like a street lamp and carries **a black bell**. **Moth wings**, two pairs: black
with a white glowing scalloped edge, grey veins, a large ring eye on each (white dot, grey ring), small white stars; Kid the same, smaller. Aura: black flames with white
edges; the Adult stands in a ring of about fourteen of them, one large flame floats over its left hand, small four-pointed outline sparks drift.

**Kid.** Idle: hovers, wings beat slowly, the flame on the wick leans. Trick, the wick goes out: 3.3 a gust (white wavy lines from the right) blows it back; 3.6 the
flame is out: **the surroundings go dark**, only the red ember, which lights its head red, and a thin thread of white smoke; 3.8 to 5.0 it feels about for the light, looks up; 5.0 sparks;
5.2 the flame jumps back: a white ring in the air and one on the floor, little flames, light again; 5.8 content. Follow: behind the player, flames trail.

**Adult.** Stance: staff upright at its side, the other hand up with the flame over it. Walk: heavy, staff in hand, flames go along. Attack, staff and bell, 5.8, 6.2, 6.8: 5.4 turns side-on, 5.6 the staff
drawn back; 5.8 sweeps staff and bell round (white band at head height), flames on the enemy; 6.2 the other way round; 6.6 lifts the bell high; 6.8 inverted, the bell slams down
on the enemy (black crescent); 6.95 to 7.3 a heap of black fire as high as the enemy, flames run away from it over the floor in rows, white ring, the enemy flies up.
Signature, black fire vortex, blow 10.1: 7.9 knocks the staff on the floor, small ring; 8.1 a ring of black flames, waist high, closes round the enemies; 8.5 to 9.9 flames rise and turn into a whirl twice
as high as the devil with thin white rings, the enemies circle in it; it narrows; 10.1 inverted, black star; 10.3 dome, **a black fireball** with white edges swells to the devil's height, 10.5 bursts into tongues; flames
run outwards over the floor, enemies fly, white streaks fall from above; until 11.3 slabs and embers.

**Ultimate, Last light, 4.4, 6.8 and 7.6.** 0 to 1.0 portrait, 0.8 shuts its eyes; 1.1 the flame goes out, **all light in the arena goes out**, the devil is lit only by the red ember, eyes and chest
flame glow white; 1.4 reaches past the camera. 2.1 dark: the enemies as black shapes, the ember among them far behind; 2.4 to 4.0 the red light walks through the enemies: seen at the right, 3.1 behind them (the staff draws a thin
red ring), 3.6 close, a hand before its face, 4.0 its fist glows red. 4.4 inverted from above: strikes the floor in their middle; 4.8 a white ring runs out, light is back, black flames in rows from the middle; 5.2 the flames ring the
enemies, moths (white and black) fly up; 5.6 a huge black disc appears above: **the mouth of a giant bell**; until 6.6 it sinks, the enemies are caught in a whirl of flames; 6.8 the bell drops, white streaks along it; 7.0 it hits the ground, ring, dome: a
dark bell with three grey bands, four times as high as the devil, which is seen small beside it; 7.3 to 7.6 white cracks run up it; 7.7 white explosion; 8.0 to 8.5 black fire with white edges, pieces of the bell past the camera, a little red on the floor;
until 9.2 debris rains; 9.5 dark again with the red ember, portrait; 10.6 the flame lights again.

Sounds: out light staff bell vortex dark ember drop crack burst (the last light goes 1.44 s after the start of `dark`).

### 08 Blockquote, space (glass). No red

**Design.** Slate-grey straight bob with a blunt fringe (about nine upright ribs), sides to the jaw. Bored eyes: flat heavy black upper lids, grey iris, upright black
pupil; a thick black upright bar on the right side of the face (the quote bar) and two small black squares on the cheek; mouth a short straight line with one tiny fang.
When it fights: eyes round and wide, mouth a black square with two long white fangs. Black coat with **white glowing edge lines everywhere**: two flat frames as collar,
short grey lines like text on chest and trousers, chest mark = nested squares with a glowing middle, a white glowing upright bar at the right of the chest, small white
squares on the shoulders, two to four white bands round each sleeve, white hem. Adult: big black cubes as shoulders, forearms like blocks with white bands, nested
squares on the knees, coat tails. **Its hands come off and fly.** **Wings of cubes**: about twenty black cubes with white edges per side in four to five rows, smaller towards the
outside. Behind the Adult **three nested square frames** of white light, on one corner, turning slowly against each other. Black flames behind the head stand
like six horns. Aura: three to six black cubes with white edges in different sizes circle round it.

**Kid.** Idle: 0 to 0.6 it stands in a tall white wire box with one hand up, the box goes out; stands still, bored, cubes circle. Trick, over there: 3.4 the wire box again,
3.8 a second one inside it; 4.0 it turns into a stack of small cubes (pale ones for the head, black ones for the body), a second box opens to the right and
the cubes move over **row by row**; 4.6 the figure of cubes is complete there (a few cubes are left behind in the air); 5.0 it is the Kid again, a big thin frame runs out; 5.4 the box
turns; 5.7 a flat frame scans down over it with a white star, the lost cubes come after it. Follow: behind the player, a frame flickers now and then.

**Adult.** Stance: upright, heavy forearms hanging forward, claws open and close, frames turn. Walk is called "Shift" in the video: it does not
step. It stands still in a pose (one claw forward) for about 0.45 s, then it is suddenly one step nearer in the mirrored pose, and so on, the frames jump a little later. Attack, flying fists, 5.8, 6.2, 6.7: 5.4 turns side-on, the frames behind it open one behind the other like a corridor; 5.8 the right
fist flies off into a frame and 5.9 comes out of a wire box beside the enemy; 6.2 the left one from above; 6.5 both hang in the air above; 6.7 both slam down;
6.9 a box of white light, about forty black cubes fly, 7.2 large ones past the camera, ring. Signature, severance, 8.9 and 10.1: 7.9 to 8.6 it draws, line by line, **a white wire box round
every enemy**; 8.7 lifts one hand; 8.9 inverted: a sheet of white light cuts through all boxes at waist height over the whole width; until 10.0 everything stands still,
the upper halves of boxes and enemies a little to the side; 10.1 it closes its fist, inverted; 10.2 white explosion, 10.3 about eighty cubes in all directions, a huge frame runs out past the
camera; 10.7 black square tiles with white edges are left on the floor where they stood.

**Ultimate, Cut from the page, 6.6, 8.1 and 8.7.** 0 to 1.6 portrait: bored; 0.8 throws its arms wide, mouth open; 1.4 claps its two block fists together before its face. 1.7 wide, small. 2.0 **it frames a
piece of the world**: thick white uprights fall at four corners, a white square on the floor, all enemies inside; 2.4 the floor in it breaks into about seven by seven black tiles with white
edges that stand at different heights; 3.3 to 5.3 from above: it moves whole rows of tiles like a puzzle, its hands come out of frames in other places, the enemies are carried along;
5.4 everything lifts off and floats, cubes and enemies; 5.8 to 6.4 the box shrinks round them in steps; 6.6 flash, the picture seems cut into squares, the box turns to
**a solid cube of white light**; 7.0 stands; 7.1 to 7.9 the whole screen falls apart into square tiles that turn and shrink on black; 8.0 back: it stands alone, a big white-edged black cube falls from above; 8.1
inverted, it lands, dust ring; 8.5 stands, taller than the devil; 8.7 inverted with cracks and a black column; 9.0 to 9.4 bursts into about a hundred cubes, a column of light, enemies fly;
9.6 to the end portrait, a small cube floats over its claw, bored again.

Sounds: cube over fist sever frame tiles press burst (the lid closes 1.68 s after the start of `press`).

### 09 Proofglare, the eyes (ink). Red: all irises and their light

**Design.** White smooth bob, parted in the middle, long strands to the chest (Kid) or to the shoulders; two small grey horns, slightly curved, dark at the tip. **Its own
eyes stay shut**: black curved lids with long lashes. An **upright third eye** on the forehead (pointed oval, red iris, black slit, small black rays round it); shut it is a
thin black upright line. Black painted lips (Kid); Adult: mouth of black jagged teeth when it fights. Black robe; chest mark: a wide white eye with a red iris and slit, twelve
white rays round it; small shut eyes in white line on sleeves and trousers (they can open); belt white with a red line; wide sleeves with dark grey inside; white hands with
black claws. Adult: robe to the floor with a slate apron, **a big eye on each shoulder** that looks about, and four thin black tentacles with a white edge and small red
dots. **Fan of eye feathers like a peacock**: grey quills with barbs, at the end of each a black leaf with a white glowing edge and in it an eye with a red iris; Kid about
eighteen in two rows, Adult about twenty-two in two to three rows, a full half circle. Aura: four to six single eyes with long black lashes float round it and look at the enemies.

**Kid.** Idle: hands folded before its chest, 1.6 opens its arms, eyes drift round it. Trick, caught you looking: 3.4 folds its hands, the third eye shuts; 3.7 it gets
dark, about thirty shut eyes (white lids with lashes) appear in the air all round; 4.4 **all open at once** with red irises, a sphere and a white ring, speed lines; 4.6 to 5.5 all look at
the viewer, then left and right; 5.7 they shut, 6.0 gone. Follow: behind the player, it leaves flat eyes on the ground that blink and fade.

**Adult.** Stance: arms half raised, sleeves open, feathers sway, the shoulder eyes look about. Walk: glides, flat eyes open on the floor under it. Attack, stare, 5.9 and 6.6: 5.4 turns side-on, 5.7
covers its face with its sleeves, 5.9 uncovers it: **a thick white ray** (white with red patterns, small rings round it, wider towards the end) from the third eye through the enemy into the ground, white
star on the enemy; it holds until 6.5 while the enemy is pressed down; 6.6 inverted, 6.8 an explosion where it ends: upright white rays, slabs, ring, the enemy flies. Signature, binding curse, blow
10.1: 7.9 folds its hands; **a white circle is drawn on the floor** under the enemies (three rings, a star of lines, small red eyes between them), use our own drawing, no real symbols; 8.6 black
ribbons with white edges come out of the circle, 8.9 wind round every enemy four to five times and hold it; 8.9 behind the devil a huge eye with lashes opens, twice as wide as the devil; until
10.0 tight and still; 10.1 inverted with black, white and red blades out of the middle; 10.3 white explosion, 10.5 the ribbons fly in short crooked pieces, enemies thrown up; 11.2 the great eye shuts, the circle fades.

**Ultimate, Every eye, blow 7.0.** 0 to 1.6 portrait: a white halo ring before its forehead, third eye shut; 1.2 **it opens**, red light on everything, black teeth. 1.7 wide, dark: the whole sky
is full of shut eyes; 2.3 to 3.0 they open one after the other, from the middle outwards (about sixty, red irises, they look at the enemies), more lie flat on the floor. 3.4 the devil rises into the air; 3.8 thin rays, white and red, go
from many eyes to the enemies; 4.2 ribbons shoot out of the circle on the floor, 4.6 to 6.4 bind each enemy and lift it a little (legs of ribbon to the ground); 5.4 behind the devil a giant eye opens, five times its height, red light; 6.4 **the whole
screen blinks**: black lids close from above and below, 6.5 to 6.9 black; 6.95 inverted, the lids open on the blast; 7.2 white explosion out of the middle, ribbons and rays in all directions; 7.4 a red disc on the floor; 7.6 to 8.8 slabs and
crooked pieces of ribbon fly and fall, the eyes watch, the giant eye stays; 9.0 to the end the camera comes near, it floats, the sky's eyes shut; 10.0 hands folded, the third eye looks into the camera.

Sounds: blink caught stare ribbon bind open sky shut burst (the ribbons are tight 1.46 s after the start of `bind`).

### 10 Lastword, the words (sound). Red: only inside its mouth, and the glow that falls from it on face and hair

**Design.** Hair made of **ribbons of printed paper**: white strips with black lines and dashes like rows of print, wild, a few stand up in front, one wide strip falls slanted over the
forehead. Black eye patches, pointed towards the nose, white upright oval eyes that glow. **Mouth: a wide curved black line sewn shut** with about eight upright stitches; open (Adult
when it fights): red glow, black jagged teeth, torn threads. **Two horns like gramophone trumpets**: black funnels with a white glowing rim, dark inside, one at each side of the head (Kid
one each, Adult two each, large). Black coat, white shirt front with a zigzag edge and rows of black dashes like text; white paper collar in two layers; small signs of our own ink
script on coat and sleeves (white strokes); torn paper cuffs with print; dark trousers with rows of grey dashes, zigzag white hem. Black claws. **Fan of newspaper pages**: Kid eight, Adult about
fourteen, each a white strip with torn end, black print blocks and a white glowing edge, standing round the shoulders in a full fan; the Adult's two uppermost pages are black with white signs. Aura:
white glowing letters of our own script drift round it; round the Adult they run in chains along its coat.

**Kid.** Idle: one hand before its mouth, giggles, looks away. Trick, a word gets out: 3.4 its cheeks swell, 3.6 eyes shut, angry scribbles (white tangles like stars) pop up left and right of the head; 4.0 to 4.3 more of
them, it shakes; 4.5 a big white letter squeezes out at the corner of its mouth, it presses its hand on it; 5.0 lets go; 5.3 **the letter falls**, as large as the Kid itself, and stamps on the ground at the lower right: white ring wall, speed
lines; 5.6 it breaks into small letters that hop away; 5.8 hand before its mouth again. Follow: behind the player, letters trail.

**Adult.** Stance: one claw hand before its mouth, the other low, letters circle. Walk: heavy, a thin ring with each step, grins. Attack, one word, 5.8 and 6.2: 5.4 turns side-on, 5.7 breathes in, trumpets turn to the
front; 5.85 opens its mouth: red light, **a big sign of nested white lines** in a ring flies out of it with about twenty white streaks; 6.0 it catches the enemy; 6.2 inverted; 6.4 the sign, twice as high as the enemy, stands stamped in a crater of slabs, the enemy
flies up and left, ring; until 6.9 it stands and shines, 7.1 it breaks into a hundred small letters. Signature, word shockwave, 9.7 and 10.0: 7.5 scribbles above the enemies; 8.0 hand at its mouth; 8.4 tears the hand away, red glow; 8.6 to 9.5 breathes in: letters fly
into its mouth, the enemies are dragged towards it, bent; 9.7 screams: white rays out of its mouth, ring wall; 9.9 **upright rings of letters** (two white lines with signs between them) round its head grow towards the viewer; 10.0 inverted; 10.2 to 10.9 three such rings run out one after
the other, up to three times its height, the enemies are thrown over the camera; 11.0 letters fall to the ground, black cracks in the floor.

**Ultimate, The last word, 1.6, 4.8 and 7.5.** 0 to 1.5 portrait: the stitches tear one after another with white sparks (0.2, 0.8, 1.2), red light comes through, 1.6 **the mouth tears open**, inverted glow, ring; 1.8 to 2.3 red
light on everything, teeth, the trumpets at both sides, letters fly out. 2.4 cut to wide and dark, enemies left and right; 2.6 to 4.0 letters climb out of its mouth in two spirals and **fill the sky** as rings lying above it, they also lie on the floor; the enemies stagger. 4.2 low
behind the enemies, it leans back; 4.8 screams: rays, speed lines; 5.0 to 6.2 rings of letters run out from it, letters stick to the enemies and cover them; 6.3 a flash low on the floor, letters are torn loose from everywhere; 6.6 they rush together above it; 6.8 **one giant sign**, twice as high as the
devil, a mask-like symmetrical figure of white lines (our own drawing) hangs over it; 7.0 sharp and still, the enemies bow; 7.4 it falls, streaks above it; 7.5 inverted; 7.7 white explosion, columns of light; 8.0 to 8.5 dome, rings of letters on the
floor, slabs, enemies fly; 8.6 to 9.3 the sign lies burnt into the crater and glows, letters rain; 9.5 portrait, red mouth open; 10.0 a needle of light sews: **stitch by stitch the mouth is shut again**; 10.6 it lays a claw before its mouth.

Sounds: whisper word shock rip scream letters stamp sew.

## 6. If something is unclear

Look at the video of that second. Small gaps: take what looks closest to the video and say it in the report. New ideas: ask the person first. Changes to
the design: never.
