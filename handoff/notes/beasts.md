# Beasts

*State: 25 Dec 2026. Devils have their own page. Chances and forging: `forge-and-loot.md`. How to build one: `docs/LOOKS.md`, `docs/KIT.md`.*

The wish: fierce monsters, every rank with its own ultimate, nothing repeated, less show for low ranks and more for high ones. The old cute animals are enemies only.

## Eight from the forge, F to SS, and a ninth
| Rank | id | Name | Ultimate | Blows, seconds after the press |
|---|---|---|---|---|
| F | emberhound | Ember Hound | Gatefall, 1.5 s | 0.95 |
| E | tollwing | Tollwing | Midnight, 1.7 s | 0.9 |
| D | cairnhorn | Cairnhorn | The Old Circle, 3.4 s | 1.3 stomp, 2.2 |
| C | shardtail | Shardtail | The Last Window, 3.4 s | 2.2 |
| B | drownlight | Drownlight | Under the Lamp, 3.9 s | 2.5, 3.05 |
| A | hollowstag | Hollow Stag | The Last Winter, 3.9 s | 2.5, 3.05 |
| S | gatewarden | Gatewarden | Nobody Passes, 4.5 s | 1.5 gate rises, 2.8, 3.3, 3.9 |
| SS | duskwyrm | Duskwyrm | The First Night, 5 s | 1.7 eclipse, 3.0, 3.5, 4.2 |

Hivecrown is the second SS beast. It was built as the devil Beelzebub, and the owner threw that out ("green mosquito"), so it became a normal beast.

- Look `src/shared/Looks/Beasts/<id>.luau`, effects `src/client/Fx/Beasts/<id>.luau`, shared helpers `Fx/Beasts/Grimfx.luau` (ways to hunt, teeth, breaking ground, standing stones), row in `Content/Devils.luau` with `open = true`.
- `scene.page = function(d, cf, x, out, t, c)` in an effect: the beast draws its own picture on the page that stops in front of the camera (`Kit/Cutscene.luau`).
- Attacks with several blows: `G.lands(c, i)` gives time and place of blow i. `c.hits` has one line for every struck enemy, so its number is not the number of blows.
- Pieces, measured with 22 enemies: at most 1,165 (Hollow Stag) and 1,157 (Gatewarden), on weak phones at most 303. The limit never falls below 1,500 and 420, so all of them stay complete.
- Open, only if there is time: Gatewarden could be about 15 percent bigger. The wings of Duskwyrm are hard to see in its opening.

## Eight that follow you home after a boss
The owner's list, word for word in `../WISHES.md`: Common 60%: Ash Imp, Cinder Hound. Uncommon 25%: Bone Crawler, Gloom Bat. Rare 11%: Hellmaw Serpent, Veilstalker. Legendary 4%: Infernal Colossus, Crimson Archfiend Drake. Auras grey, green, purple, gold.

Our numbers, told to the owner:
- It happens after boss fights, in addition to the forge. Luck and Robux do not change it. A second copy makes the beast stronger.
- One follows at all in 6% of the middle bosses and 14% of the main bosses. The first main boss a player ever beats always brings one.
- Strength (share of power) .28, .4, .58, .8, so between the forged ranks, a Legendary like an S.
- After one has followed, the next needs 10 minutes (`rest`, saved as `followAt`), because a speed run beats hundreds of bosses an hour.
- Pace (`tests/grind`): 1.8 an hour against 46 forged ones, half of the players have a Legendary after 9 hours, the best beast stays a forged one.

**Files:** one row each in `src/shared/Content/Tiers/<id>.luau` with `open`. **Never close one again after a release**, saves would lose it. Live switch: flag `follow`. Rules `Rules/Tiers`, server `Systems/Tiers`, phone `Controllers/Follow`, test `tests/tiers`. `Loot.grade(id, owned)` gives name and colours of every beast (tier, rank or devil). A tier beast has a rank letter in its save only for old code, never show it.

**The moment** (`Controllers/Follow`): beside the player, not where the boss fell, because the camera turns to the next barrier. Light in the tier's colour, the beast climbs out, runs along, flies into the grimoire, 4.5 seconds in all. The times at the top of the file, the sounds (COMES in `Fx/Common/Heard.luau`) and the card (`UI/Screens/Moment.luau`) belong together. Picture: `tools/loop.sh play=loot level=1 step=4 times=9 follow=archdrake stills="8.3 9.1"`.

**The idea of each one** (never repeat one of these):
- Ash Imp = burnt matches, its tail is a match (Quick Scratch, Spark Handful, The Whole Box).
- Cinder Hound = lean charcoal dog whose paws burn (Scorch Nip, Burning Trail, Dead Heat).
- Bone Crawler = skeleton carrying a castle wall (Skull Butt, Rib Cage, The Old Bones).
- Gloom Bat = torn wings, turns the lights off (Wing Rake, Blackout, Nightfall).
- Veilstalker = tall thin antlered hunter whose face is behind a veil of strips. Out of the Mist, One Long Step, ultimate No Way Back: a wood, three blinks of an eye, each time it is nearer, then nobody, then the blow from behind.
- Hellmaw Serpent = armoured snake with lava veins. Ultimate The Open Jaw: the enemies stand inside a jaw that shuts.
- Infernal Colossus = horned titan of rock and chained iron, every step shakes the ground. Ultimate The Mountain Roars.
- Crimson Archfiend Drake = winged dragon-devil, crown of horns, burning wings. Ultimate The Red Sky: a red sun falls.

Ids of the four big ones: `veilstalker`, `hellmaw`, `colossus`, `archdrake`. Ultimate damage of the two Rare ones is 20. With 22 `tests/deep` fails, because a Rare may not beat the forged rank above it. Largest moment about 1,250 pieces on a full machine, still readable on a weak phone.

Shared pieces in `Looks/Beasts/Shared`: Tier (aura by tier), Spot (keeps a place in the world inside an aura), Stick. In `Fx/Beasts`: Tierfx (cuts drawn towards the eye).

## Learned
- A tail, chain or thorn hanging between the legs looks wrong from the front and invites jokes. Look at every beast from the front at knee height. All 19 were looked at on 25 Dec, four were fixed.
- Things between a side camera and the action hide it: trees, pillars and walls only on the far side.
- A claw mark that opens must be black inside with a thin glowing edge, or it looks like a laser.
- Full sunlight washes light stone, bone and leather out. Judge colours in the sun, where the player's beast stands. Granite, cloth and lava turn white first: `Paint.body` makes their colours 2.3 to 3.3 times as strong, so choose them very dark (Bone Crawler's wall is 474C51 and looks mid grey).

## Pictures and films
- Still: `TAG=x WHO="id:right:back:turn:scale:clip:seconds:0;..." MAN=no CAM="eye>look>fov" tools/duel/portrait.sh`
- Fight film: `TAG=x tools/duel/duel.sh <id> chimewick "fight:1.4,basic,fight:0.5,special,fight:0.8,ultimate,rest:2.4"`, about 5 minutes. With seconds behind it only stills.
- Everything about one beast at once: `tools/beast.sh <id>`.
- None of them has been looked at closely in the real Studio.
