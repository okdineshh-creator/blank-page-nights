# World

Draft 1. You own `src/world/**`, `src/shared/Looks/Areas/**`, `client/Controllers/World.luau`, `tools/world/**`. Colours and mood per area are in `STYLE.md` and `DECISIONS.md`; the builder's and player's ideas for each area are in `docs/council/round1_builder.md` and `round1_player.md`.

## The idea
The whole world is one giant open book. Each area is a chapter with its own paper, ink colour, weather and buildings, richer than the last. **Chimewick, area 1, is the town and hub**: a night city built inside the open book, paper rooftops, ink canals, lantern bridges, bells everywhere. Its square stays in full colour; its fight ground starts drained.
From the owner's reference video, as craft only: a bright, compact hub where every destination can be seen from the middle, wide coloured paths lead there, the next goal is a short run away, fight grounds are darker and moodier with a clear threshold between. Never copy that game's town, shops or layout.

## Fixed layout (the server relies on it)
Areas are 1500 studs apart: world x = `(order - 1) * 1500`. Local coordinates, the same everywhere:
- arrive at (0, 3, 70) looking toward -z; the barrier stands at z = 15, 60 wide, 34 high
- fight circles, radius 48, flat, empty, ground at y = 0: (0, -60), (115, -60), (-115, -60), (0, -175)
- nothing solid above y = 0 inside a circle or within 8 studs of its edge. Tall scenery starts beyond that and must not block a camera 26 studs behind the player
- in the hub also leave room for: altar, library door, rebirth bell, three boards, six area gates, all within 90 studs of the arrival point and visible from it

## Colour slots
Every part gets an attribute `Slot`: `ground` `path` `wall` `roof` `trim` `wood` `leaf` `cloth` `water` `light` `rock` `sky2` (12 at most). `Looks/Areas/<id>.luau` returns
```lua
return { slots = { ground = Color3, ... }, sky = { ... lighting values once restored ... }, weather = "snow", ground2 = ... }
```
Drained, the area is a clean manga page: white and cream surfaces, ink edges, one accent left in colour. `World.luau` paints it back: `World.colour(areaId, percent, from: Vector3)` sends a wave of colour out from where the last enemy fell (event `clear` in `INTERFACES.md`). Only on that player's screen, and it never goes back. Parts stream in and out, so paint each part when it appears.

## Building
Write code that builds, one file per area: `src/world/<area>.luau` returns `function(w) ... end`. Make the helper `w` in `src/world/Kit.luau` (box, ball, cyl, wedge, group with a CFrame, repeat along a line or circle, light, sign, water tiles). It must run both in Roblox and in Lune: the build script bakes the finished world into the place file, so it is already there when Studio opens.
Budget per area: 2,500 parts, 40 lights, no unions, no meshes, no uploaded pictures. Small decoration goes in a folder called `Detail` that weak phones drop. Decoration does not collide, cannot be touched and cannot be queried.
Each area needs one landmark you can see from everywhere in it, one thing that moves, and one joke.

## See it without Studio
`lune run tools/world/look chimewick out/world/chimewick.json 100 0 sunset` builds an area in Lune and writes down every part and light of it (its settings are in its first lines). `node tools/world/shoot.js out/world/chimewick.json out/world/chimewick` draws one picture for each camera.

`tools/view/shoot.js` draws any scene in this form: `{ size = {1280,720}, env = { sky = {top, horizon, ground}, sun, sunDir, ambient, fog = {colour, from, to}, shadow = 120 }, world = { { k = "box"|"ball"|"cyl"|"wedge", s = {x,y,z}, p = {cf:GetComponents()}, c = "#hex", m = "smooth"|"neon"|..., a = 1 }, ... }, lights = { { p = {x,y,z}, c, r, power } }, frames = { {} }, cells = { { frame = 0, cam = { p = {..}, l = {..}, f = 60 }, label = "from the square" } } }`. Cylinders stand upright. `node tools/view/shoot.js scene.json out.jpg`. Look at every area drained and restored, from the arrival point, from each circle and from above.
