# The kit, the body of the player, films

*State: 25 Dec 2026, version 16.4. How to build with it: `docs/LOOKS.md`, then `docs/KIT.md`. Machine and commands: `docs/SETUP.md`.*

**Files:** `src/shared/Kit`, `src/shared/{Types,Theme}.luau`, `src/client/Controllers/{Rigs,Painter,Stage,Robes,Marks,Forms,Joints,Stroll,StrollAura}`, `src/client/Fx/init.luau`, `Looks/Robes`.

- Models, clips, auras and effects are data drawn by one shared kit. The game and the preview tools run the same code, so a preview picture is close to the game.
- **Cape:** real cloth made of thin parts, `tests/cloth.luau`. The wish: "It should move smoothly like cloth, not like a blocky cloth". A bending mesh needs an extra permission in published games and cannot be tested here.
- **Glow:** `Paint.glow` darkens neon once for everything in the world, `Paint.body` gives back the light that cloth, stone and metal swallow in Studio. Never correct by hand as well. If models look washed out in Studio, turn down `STRENGTH` in `Looks/Areas/Paint.luau` (1 = all, 0 = off).
- **Limits:** effects: `Painter.limit`, 1,500 to 3,000 pieces, weak phones 420 to 600, the scene of an ultimate first (`tests/pieces`). Finished bodies that wait for reuse: 4,000 pieces, weak phones 1,500. Before that rule memory rose for hours of farming.
- **Camera:** Roblox takes the direction from the CFrame it finds, so Stage must forget its old view when no scene is left (`usual = nil`). Test: `lune run tests/books camera`.
- **Left on for hours:** `lune run tests/hours farm 30` and `tests/guests` count everything before and after.
- **Ultimates:** depth comes from the beast's rarity (`Kit/Depth`). Rare and up get a camera scene and the arena turns into the beast's own world. Epic and up burn the ground.
- **Difficulty words:** the wave card and the boss bar say Easy, Fair or Hard (`Rules/Power.word`).

## Body joints: important for everything that moves a player's body
Since 27 May 2026 Roblox builds players' bodies with `AnimationConstraint` instead of `Motor6D` (devforum.roblox.com/t/4656414), for every game by the end of 2026. Code that looks for Motor6D finds nothing and gives no error. Use `Controllers/Joints.luau`, it knows both kinds and the old blocky body.
**Trap:** never write `Transform *= turn` every frame. Roblox rests the animations of bodies far away (`Animator.EvaluationThrottled`), then the turn piles up and the limb spins. `Joints.add` is safe.

## Aura Walk (key V)
- The wish: "the character only walks with his hands tucked inside or pocket like so that it looks bad ass".
- Our readings, told to the owner: free for everybody, switched on and off with V, pad Up or a round button. It stays on while book and beast fight by themselves. An own attack, dash, jump, speed run, auto-farm in a fight, a seat or a defeat ends it. The glow grows with power and rank.
- Files: `Kit/Stroll` (movement in numbers), `Controllers/Stroll` (who walks, keys), `Controllers/StrollAura` (looks), `Looks/Robes/pockets`, `Requests/Stroll`, server `Systems/Forms` (attribute `Stroll`), `UI/Screens/Walk` (round button), `tests/stroll.luau`.
- To look at in Studio: press V in the lobby. Hands hidden in the pockets, soles on the ground, cape flowing, footprints glowing, then attack: the walk has to end at once. Cast a spell while standing: the right arm has to go up. Nobody has seen the walk in the real Studio yet.

## Check a new beast or devil
`tools/beast.sh <id>` (7 minutes, `quick` 3), answers in `out/beast/<id>`, tests in `tests/beast`: fight with 22 enemies, 20 players at once, falling during the change, pieces per attack, and `after.luau` = nothing stays behind (sky, light, sounds, screens, body, pieces). "no pieces were lost" can fail on a slow cloud machine, anything else red is real.

## Film the real game without Studio
- `tools/battle.sh` = a whole fight on the finished map with screens and the game's own sounds. `play=first seconds=58.5` films a new player's first minute. Recording takes 5 minutes for one minute of film, drawing about 25 more. `stills="2 5 9"` takes 1 to 3 minutes: always look at stills first.
- One effect alone: `tools/ingame.sh fx fire.skill1 '@bossEnter'`.
- Real screens over the real town: make a 3D film with `tools/duel/film.sh`, cut it into jpg files, add their paths as `backs` (one per picture) to the json that `tools/ui/stage` writes, then `node tools/ui/shoot.js that.json film.mp4`. Example scenes: `handoff/extra/daily-film`.
