# Bosses, knights and small enemies

*State: 25 Dec 2026. How bosses attack: `fights-and-runs.md`. How to build any creature: `docs/LOOKS.md`, `docs/KIT.md`.*

**Files:** `src/shared/Looks/{Knights,Bosses}`, `src/client/Fx/{Knights,Bosses}`.

- What the owner said: they love Ringer's animation (heavy body, clear wind-up, one big finish) and want fighting pushed further: chained attacks, heavier hits, big finishers, enemies that react when they are launched. The serious dark look is approved.
- Two bosses and three knights for each land, all our own, no devils among them:

| Land | Middle boss, main boss | Knights | Small enemy |
|---|---|---|---|
| Chimewick | Dob, Crackbell | Ringer, Chorister, Belfry Guard | blot |
| Paperwood | Edgewise, Grandmother Crease | Snipper, Plane Thrower, Box Knight | crumple, "Scrunch" |
| Kiln Deep | Puff Cullet, Kilnjaw | Stoker, Bottler, Furnace Guard | cinder, "Clinker" |
| Saltstair | Chain Sal, Tidewright | Deckhand, Net Caster, Diver Guard | brine, "Brine" |
| Kite Reach | Weathervane Rook, Kite Duke | Wind Runner, Spool Caster, Mill Guard | gust, "Stray Kite" |
| Mirrorwinter | Rime Skater, Lady Frostpane | Snow Fencer, Aurora Caster, Glacier Guard | rime, "Shiver" |

- Small enemies: looks in `Looks/Knights`, effects `<id>.come/.attack/.pop` in `Fx/Knights/swarm.luau`, rows in `Content/Swarm.luau`.
- Effects are made of shared pieces in `src/client/Fx/Bosses/Parts`: `blow.luau` (cuts, craters, shards, bolts, rings, by kind of magic), `sea.luau` (waves, jets), `blaze.luau` (fire). Use them for new attacks, then all hits keep the same weight.
- Colours: Rigs corrects every material for Studio's light by itself. Never brighten stone, metal or cloth by hand. All 30 were checked in that light and in fights in all six lands.
- A level starts with `Config.World.colour` percent of its colour (80). The film tools draw 100 percent. To film the start of a level: `lune run tools/world/look <land> out/world/<land>.json 80 0 sunset 20 0.1`, then `KEEP=1 tools/battle.sh level=1`.
- Traps: neon burns out to flat yellow in Studio, so only small eyes, gems and lines. Small rings above a head read as a halo. Flat discs and fans on the floor and big glowing balls look cheap. The game's red danger zone lies above anything drawn lower than 0.4 studs.
- Pictures of an enemy: `tools/look.sh knight <id>`, `tools/look.sh boss <id>`. In its own land: `handoff/extra/foes-picture-tools/README.md`.
- Heaviest models: Tidewright 351 parts, Grandmother Crease and Crackbell 313. Small enemies have 12 to 15, 10 on weak phones.
- None of the enemies has been looked at closely in the real Studio since version 4, only in our own preview.
