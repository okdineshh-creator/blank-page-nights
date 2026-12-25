# The world: places, terrain, light, the straight line, arrows

*State: 25 Dec 2026, version 16.4. Why the published game can look different from Studio: `published-vs-studio.md`.*

**Files:** `src/world` (Kit = builder, Realm, Stone, Relic, Wild, Stalls = shared pieces, one file per place, `Lands/` = terrain), `src/shared/Looks/Areas` (light, Paint, life, people, Seals = barriers, Ways = arrows, Sight), `src/client/Controllers/World.luau`, `tools/world` (bake, play, late, walk, look, viewer, paste). `Grinding.luau` belongs to `training.md`.

- **The serious dark stone look with evening light is approved and loved. It is the style for everything.** The owner's rendering list is in `../WISHES.md`. All values for the owner: `world-look/WORLD_LOOK.md`, made by `lune run tools/world/paste out/look`. The story of every landmark: `world-look/HISTORY.md`.
- Seen in the real Studio (14.2, 15, 16): light, stone blocks and ground match our previews. If the owner picks Light B or C (TEST tab), make it the preset `evening` in `Light.luau`.

## The line of a level (all six lands, local places)
- Eight arenas of radius 48, one for each round, at x 0 and z = 55 - 115 * i (-60 to -865). Arena 4 is the first boss, arena 8 the main boss. `RINGS` in `src/shared/Content/init.luau`. Nine barriers: number 1 at z 15, 2 to 8 in the middle between two arenas, 9 at z -916 (way to the next level). `Rules/Path.luau` works them out. Models `Barrier`, `Barrier2` to `Barrier9`.
- Big landmarks stand in niches beside the line, `Realm.niche(1 to 4)`, the greatest one at the end of the valley. Nothing solid inside an arena or within 8 studs of its edge.
- A barrier bursts by itself when the server sends hp 0 for it (`Looks/Areas/Seals.luau`). The glass swells 0.1 s and flies on into the next arena. It fades in three steps, because every change of a part costs time.
- From the start the last arena is 1,000 studs off, so `StreamingTargetRadius` is 1280.
- **Walk test:** `lune run tools/world/walk [place ...]` sends a walker over every stud, once with all barriers shut and once with all open. It must end with "nobody falls, nobody gets stuck". Run it after every change to walls, shops, stairs or edges.
- Edges: invisible walls 60 studs high are written in `Realm.marks` (all places) and in `chimewick.luau` (the square) with `w:fence`. Behind the last barrier a stop stands 20 studs back: never closer, because in the speed run players dash 14 studs through that barrier.
- In front of the first barrier every still, upright piece at least 3 studs thick is solid (rule `firm` in `src/world/init.luau`). In the arenas the pillars stay hollow on purpose: Roblox's camera jumps closer when a solid thing stands between it and the player.
- Start place: an invisible SpawnLocation at (0, 70) in the square, in the always loaded model `Floor`. Without one a joining player can appear in the middle of the world, which lies behind the first barrier.
- Sleeping Giant (7) has a gate that says "Still sealed", The Last Page (8) has none. Levels are only made from open areas, so the server cannot send anybody there.

## Gold arrows
`Controllers/Guide.luau` draws them. In the square they follow `Looks/Areas/Ways.luau`: the world builder writes down everything that stands in the way as text (StringValue "Ways" in `Floor`), the phone takes the shortest way around shops and walls. In a level they show the whole way through the gap to the next arena. Colour FFA61F with a wide dark edge, because the paving is pale. The marker over the goal hops close to the ground in front of a barrier, because the sign with the power hangs above it. The owner wants them to lie properly on the ground.

## Studio facts (checked against pictures)
- Terrain of all six places is in the place file. Edges of a plot (`Lands/`, x0 to z1) must be multiples of 4, else the server cannot read it, thinks it is missing and stops with red lines. `tests/land` catches that now.
- Terrain is drawn 2 studs above the filled height. Rock, Slate, Basalt, Cobblestone, Ice, CrackedLava get up to a stud rougher. Paving at about 0, ground a little under it.
- The sun is white at every hour. Only a saturated ColorShift_Top makes it golden. Low sun = clock before 17:30 with a high latitude.
- Neon light = 13.3 x colour^4: always `Paint.glow`. Materials swallow light: `Paint.of` (table SHARE) and `Paint.body` give it back, never brighten by hand as well. Lamps: `Paint.lamp`.
- Screens (ViewportFrame): light = Ambient squared + LightColor squared x angle, at most 1. No glow, no shadow.
- Haze under 2 does nothing. Density works to the fourth power.
- Wall blocks: palette material `blocks` or `darkblocks`, two MaterialVariants from `bake.luau`, 24 studs per tile, upright pieces wider than 3.5 studs.

## Rules
- Only simple parts, terrain and Roblox materials: no uploads, unions or meshes. Colours by slot. `keep` never fades when a page is wiped, `trim`, `wood`, `water` turn to ink. A new player's land starts at 80 percent colour (`Config.World.colour`).
- The scenery follows slow motion (`Tempo.rate` in `World.luau`).
- Every changed property of a part costs frame time: fade in two or three steps, not in every picture.
- Houses in the square vanish while they stand between camera and player (`Sight.luau`, attribute `House`). Nobody else may set `LocalTransparencyModifier` on those parts or turn the camera there.
- Townspeople fade away within 14 studs of the camera (`makeRoom` in `Folk.luau`), else one of them fills the picture.
- Weak phones: `setWeak` in `World.luau` hides small pieces, 1,000 per picture. The pieces of a barrier belong to `Seals.luau` alone, else broken barriers hang in the air again. Run `tools/world/late` after every change there.
- Limits per place: `lune run tools/lune/weigh` after a bake (8,000 parts, 4,500 on weak phones, our own soft limits). The square has 10,551 and 5,351 with the hill, the others 7,478 to 10,308.
- Nothing may read as a cross, ankh, rune, clover or a place from an existing show. A post with one bar near its top reads as a cross: hang the bar on one side (`Relic.anchor`).
- After changing `tools/world/view.src.js`: rebuild `view.js` with esbuild, run `tools/view/film.sh build`.
- Checks: `tools/check.sh`, bake, `tools/world/play` and `late` (0 errors), `walk`, `tests/land`.

**Idea for the first update, not before launch:** a wiped land as dark grey stone at dusk instead of white paper (`Paint.PAPER`, `Paint.blank`), then `Config.World.colour` back to 30, so that colour returns wave by wave.
