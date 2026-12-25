# Devils

*State: 25 Dec 2026, 09:00 IST. The ten devils of the owner have their own page with everything in words: `docs/TEN.md` (their brief word for word, state, files, tools, tests, and for 03 to 10 the look and every move with its seconds). Read it before touching one of them. Sounds: `sound.md`.*

## What the owner wants
- Two separately built models for each devil: a Kid floating behind the player and a monstrous Adult for the whole fight, with an automatic, cinematic change. Never one model resized, no shared animations.
- A devil must read as a devil at first glance: upright, horned, armoured, menacing. Never an insect or an animal. Show a still picture **before** building animations: a finished insect devil was thrown out.
- The film of the Infernal Overlord is the quality bar ("you overcooked, that's so crazy"). Every devil gets its own kind of ultimate, nothing repeated.
- **Secret.** Devil films and pictures are for the owner only, never for players or the public: not on the game page, not in the shop pictures, not in lists. The trailer teaser is the one exception the owner asked for ("The devil heard you").
- A devil is unbeatable, "like wearing a trophy". Impossible in level 1, whatever somebody pays.
- Look: blocky Roblox body, black with pale raised markings, segmented horns, big wings edged in light, no overexposed lights.

## In the game
- Infernal Overlord (hellfire) and Naberius (windows into the night, six windows shut round the enemies). Tested with 22 enemies, on a full and a weak phone, with 20 players at once, leaving and falling in the middle of a change.
- 01 Deadweight since version 16, 02 Halfpast since 16.5. 03 Strikethrough is being built. 04 to 10 are described, no code. Their books: `devil-books.md`.
- None of the ten has been seen in the real Studio.

## Files of a devil
- `src/shared/Looks/Beasts/<id>.luau` (Adult), `Looks/Kids/<id>.luau` (Kid, sets `s.info.change`), `src/client/Fx/Beasts/<id>.luau` (attacks, scene, field that stays), `src/client/Fx/Devils/<id>.luau` (change and back; the Overlord uses the shared one).
- One row with `rank = "DEVIL"` in `Content/Devils.luau`, **before** the Overlord's row (tests take the last one). Its grimoire needs a row with `withBeast = "<id>"` at the same time, or the loot test stops.
- The ten live in folders of their own (`Content/Ten`, `Looks/Ten`, `Fx/Ten`, `Library/Ten`) and load by themselves. Switch: `open` in `Content/Ten/<id>.luau`. A devil that is not tested stays `false`. Shared change `Fx/Ten/Turn.luau`, effect kit `Fx/Ten/Tenfx.luau`, drawing kit `Looks/Ten/init.luau`.
- Helpers: `Looks/Devil.luau` (lay, bar, horn, wing, halo, gloom, rocks, slabs, window ...), `Looks/Beasts/Shared/Grim.luau`, `Fx/Beasts/Steps.luau`, `Grimfx.luau`.
- Made for the ten in shared code: entry hook `foes` (real enemies move with an effect), attack flag `same = true` (all blows into one enemy), cue `{ t, "still", seconds, strength }` (colours drain away), `scene.cut = true` (the camera jumps back at the end), `corner` in `Kit/Sheet`, `force` on an attack.

## Learned
- The Painter draws at most 1,800 pieces (3,000 on fast machines, 420 to 600 on weak phones) and leaves out the rest: one moment of an effect should stay under about 1,200.
- In the real game `c.hits` has one line per struck enemy, so `S.hit(c, 2)` is not the second blow. Count blows from `c.hit + (i - 1) * gap` and places from `c.spots`.
- "dark" bands must be about 1.7 to 3 times wider than they should look, near black. A black giant needs something lit behind it: a grey room, a black one swallows it. White, lime and pale neon burn out: about C9C9D2 and 0.05 to 0.09 studs thin. Light grey turns pink in the evening arena unless it is neon.
- The game's scene has black bars above and below: the camera stands 1.3 times as far as in the owner's videos. Heavy effects must start over three or four pictures.
- A camera behind the player starts about 2.3 s into the change: nothing big may stand behind the Adult then. No light trail on anything that vanishes or jumps, it draws streaks.
- Never `os.clock()` in a fight. Never the cue "split" (colour split) for the ten. Every Adult needs a "roar" clip, the forge scene films it.
- "boom.big" and "land.big" are no sounds, use `any.boom.big`, `hit.land.big`.

## Check and film
- `tools/beast.sh <id>` (7 to 10 minutes, `quick` behind it 3) plays every test: fight with 22 enemies, 20 players at once, falling during the change, pieces per attack, and that nothing stays behind.
- `tools/change.sh <id> film`, `tools/duel/duel.sh <id> chimewick "<timeline>"`.
- After each of the ten the owner wants a report of at most four lines: what works and what is next. Then go on without waiting.

## Waiting for an answer of the owner
Deadweight's red chest sun and black hole come close to a known anime character. Asked on 25 Dec, 08:22 IST, whether to change them before players see him.
