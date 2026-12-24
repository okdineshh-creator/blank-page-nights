# World look

The look of Blank Page Nights: a painted storybook, warm stone and timber in clear daylight, cool violet-blue shadows, a vivid sky, banners and gold. The world is a giant open book. Areas are its chapters, and a wiped place is a clean white page that gets its colour back wave by wave.

Every number here is a **starting point**. They were chosen with a preview tool and Roblox's documentation, and none has been seen in Studio yet.

## Try it in Studio

1. Open the place. Paste all of `LightSwitcher.luau` into the Command Bar (View > Command Bar) and press Enter. The place now has the day light. Change `START` at the top to `"sunset"` or `"night"` to see the others.
2. In our game the switch is built in. Press Play, then press **L** to walk through day, sunset, night and "each area's own light". Setting the attribute `Light` on Workspace does the same for everybody.
3. In any other place, put `LightSwitcher.luau` and `AmbientAir.luau` in two LocalScripts in StarterPlayer > StarterPlayerScripts. Do not add them to our game: it already does this.
4. If you add terrain, paste `TerrainColours.luau` into the Command Bar once.

## The three presets

Day is the baseline. The square always has it. Each area then picks a preset and changes a few numbers. Colours are red, green, blue from 0 to 255.

**Lighting**

| Property | Day | Sunset | Night |
|---|---|---|---|
| ClockTime | 15.5 (15:30) | 14.4 (14:24) | 2.4 (02:24) |
| GeographicLatitude | 44 | 51 | 32 |
| Brightness | 2.6 | 2.3 | 1.7 |
| ExposureCompensation | 0 | 0 | 0 |
| Ambient | 62, 64, 86 | 90, 76, 110 | 62, 66, 104 |
| OutdoorAmbient | 92, 100, 132 | 122, 116, 150 | 92, 102, 152 |
| ColorShift_Top | 58, 40, 18 | 100, 56, 15 | 26, 38, 72 |
| ColorShift_Bottom | 16, 20, 40 | 36, 24, 56 | 20, 22, 46 |
| ShadowSoftness | 0.12 | 0.15 | 0.25 |
| EnvironmentDiffuseScale | 0.45 | 0.55 | 0.5 |
| EnvironmentSpecularScale | 0.35 | 0.45 | 0.5 |

**Atmosphere**

| Property | Day | Sunset | Night |
|---|---|---|---|
| Density | 0.33 | 0.36 | 0.36 |
| Offset | 0.12 | 0.06 | 0.12 |
| Haze | 1.5 | 2.6 | 2 |
| Glare | 0.25 | 0.3 | 0 |
| Color | 196, 206, 218 | 217, 163, 140 | 118, 134, 192 |
| Decay | 140, 154, 180 | 112, 82, 124 | 52, 60, 116 |

**ColorCorrectionEffect**

| Property | Day | Sunset | Night |
|---|---|---|---|
| Brightness | 0 | 0 | 0 |
| Contrast | 0.12 | 0.12 | 0.1 |
| Saturation | 0.02 | 0.04 | 0.04 |
| TintColor | 255, 248, 236 | 255, 240, 226 | 238, 242, 255 |

**BloomEffect**

| Property | Day | Sunset | Night |
|---|---|---|---|
| Intensity | 0.3 | 0.4 | 0.42 |
| Size | 24 | 24 | 24 |
| Threshold | 1.8 | 1.6 | 1.6 |

**SunRaysEffect**

| Property | Day | Sunset | Night |
|---|---|---|---|
| Intensity | 0.09 | 0.12 | 0 |
| Spread | 0.75 | 0.9 | 0.5 |

**DepthOfFieldEffect**

| Property | Day | Sunset | Night |
|---|---|---|---|
| FarIntensity | 0.08 | 0.1 | 0.1 |
| NearIntensity | 0 | 0 | 0 |
| FocusDistance | 60 | 60 | 60 |
| InFocusRadius | 340 | 320 | 300 |

**Sky**

| Property | Day | Sunset | Night |
|---|---|---|---|
| StarCount | 0 | 0 | 5000 |
| SunAngularSize | 13 | 18 | 13 |
| MoonAngularSize | 9 | 9 | 15 |

**Clouds (inside Terrain)**

| Property | Day | Sunset | Night |
|---|---|---|---|
| Cover | 0.62 | 0.62 | 0.5 |
| Density | 0.5 | 0.55 | 0.35 |
| Color | 244, 238, 230 | 240, 184, 150 | 127, 140, 196 |

Same for all three: `LightingStyle` Realistic, `PrioritizeLightingQuality` on, `GlobalShadows` on.

**What to look for first**

- Shadows should look blue-violet, not black. Too dark: raise `OutdoorAmbient`. Too grey: raise the blue in it.
- White walls should not glow. If they do, lower `Brightness` to 2 or raise the bloom `Threshold`.
- Street lamps should make small warm pools. A Roblox lamp is at full strength for most of its range, so ours stay near `Brightness` 0.3 and `Range` 20. At 1 they burn cream walls out to white.
- Neon looks about half again as bright as its colour, so paint it about a third darker than you want to see it.
- Mountains should fade to pale blue. Too foggy: lower `Density` by 0.04 at a time.
- The light should come over your left shoulder when you face the barrier. The game checks this and corrects the clock itself.
- Depth of field only blurs what is more than about 350 studs away. If it looks odd, set `FarIntensity` to 0.

## Ground colours for terrain

Our world is made of parts, so nothing here is needed today. Use it if we add meadows or rivers made of terrain.

| Material | Colour | Use it for |
|---|---|---|
| Grass | 132, 168, 82 | open meadow |
| LeafyGrass | 112, 150, 72 | shade under trees |
| Ground | 156, 118, 84 | tracks, village edges |
| Mud | 116, 90, 72 | river banks |
| Sand | 232, 208, 162 | beach, dry paths |
| Sandstone | 214, 176, 128 | warm low cliffs |
| Limestone | 226, 214, 188 | sun-bleached cliffs, the best match for our stone |
| Salt | 240, 234, 226 | blank page ground |
| Rock | 164, 154, 152 | big cliffs |
| Slate | 124, 126, 150 | far cliffs, cool |
| Basalt | 76, 72, 96 | Kiln Deep |
| CrackedLava | 236, 108, 52 | molten glass |
| Cobblestone | 190, 174, 152 | town squares |
| Pavement | 208, 192, 166 | roads |
| Brick | 190, 108, 82 | terracotta yards |
| Concrete | 198, 190, 182 | plain foundations |
| Asphalt | 98, 96, 114 | avoid, it reads as modern |
| WoodPlanks | 168, 122, 82 | docks, decks |
| Snow | 240, 244, 255 | peaks |
| Ice | 180, 216, 242 | frozen lake |
| Glacier | 152, 198, 238 | ice cliffs |

Water: colour 64, 150, 206, transparency 0.35, reflectance 0.4, wave size 0.12, wave speed 8. Grass: `Decoration` on, `GrassLength` 0.35, so it reads as one soft surface. Wind: `Workspace.GlobalWind` 8, 0, 3.

## Rules for every part

- SmoothPlastic only. No brick, wood or grass textures: grain is what makes a place look like default Roblox. Colour and shape do the work.
- Neon only for real light: lanterns, magic, molten glass. Windows are glass by day and lit after sunset.
- Warm base, one or two strong accents, gold for edges. Dark lines are plum brown (43, 36, 51), never black.
- Big shapes first. A building must be readable from 300 studs by its outline alone.
- Shadows only from big parts. Small trim, flowers and ground patterns cast none.

## Building and prop checklist

Our own three steps of wealth. Each area is richer than the one before.

### Humble: Chimewick, Paperwood

- [ ] Houses 2 to 3 floors, cream plaster, dark timber frame with crossed beams, upper floor leaning out
- [ ] Roof is an open book laid face down, mostly terracotta, a few in teal, blue or ochre
- [ ] Round window in the gable, small bell or chimney on some houses
- [ ] Beaten earth and pale cobbles, stone bridges over blue ink canals
- [ ] Round soft trees, one very old tree as tall as a church, tufts of grass that lean with the wind
- [ ] Clutter: quill lamps in ink pots, market stalls, paper boats, stacks of books
- [ ] Cloth banners in red and blue with one gold sign
- [ ] Landmark: the Great Bell (Chimewick), the great folded crane (Paperwood)

### Prosperous: Kiln Deep, Saltstair Harbor

- [ ] Buildings 3 to 5 floors in dressed stone, arches over every door, metal bands
- [ ] Domes, chimneys and glass roofs in Kiln Deep. Tall gabled merchant houses in Saltstair
- [ ] Fitted paving with coloured inlay, wide stairs, carved rails
- [ ] Big moving things: glass poured from a crucible, ships hanging on chains
- [ ] Clutter: glass lamps, crates, ropes, sails, brass pipes
- [ ] Longer banners, two gold signs on each
- [ ] Landmark: the Great Kiln, the Hanging Fleet

### Grand: Kite Reach, Mirrorwinter, The Last Page

- [ ] Spires of 80 studs and more, white stone with blue or violet slate, gold tips
- [ ] Arched bridges high in the air, stained glass, long flights of steps
- [ ] Floors like jewellery: star and circle patterns in two tones with gold lines
- [ ] Everything tall has a flag, a kite or a light that moves
- [ ] Clutter: statues, telescopes, floating books, crystal lamps
- [ ] Landmark: the Storm Kite, the palace under the ice, and the palace of The Last Page, which can be seen from every area

## Life in the air, and what a phone gets

| | Normal | Slow phone |
|---|---|---|
| Page scraps (small parts, moved together) | 18 | 4 |
| Seeds alive at once | up to 60 | up to 14 |
| Ink motes alive at once | up to 60 | up to 14 |
| Motes around ruins and shrines | on | off |
| Lanterns that flicker | nearest 12 | lamps off |
| Bloom, sun rays, depth of field | on | off |
| Small trim and flowers | on | hidden |

It is all made on each player's own screen around their own camera, so 20 players cost no more than one. The game counts frames and moves a slow phone to the right-hand column after about 15 seconds. The player can also choose it in the settings.

## What scripts can and cannot set

Checked against Roblox's documentation on 24 December 2026.

- `Lighting.Technology` is [deprecated and cannot be set by scripts](https://create.roblox.com/docs/reference/engine/classes/Lighting). `LightingStyle` (Realistic or Soft) and `PrioritizeLightingQuality` replaced it, and scripts can set both.
- `ShadowSoftness` only works with LightingStyle Realistic. It goes from 0 to 1.
- Fog settings are ignored once an [Atmosphere](https://create.roblox.com/docs/reference/engine/classes/Atmosphere) exists. `Glare` needs `Haze` above 0, `Decay` needs both.
- `SunRaysEffect.Spread` must stay [between 0 and 1](https://create.roblox.com/docs/reference/engine/classes/SunRaysEffect). `Sky.SunAngularSize` is [held between 0 and 60](https://create.roblox.com/docs/reference/engine/classes/Sky).
- [Clouds](https://create.roblox.com/docs/environment/clouds) only show when they are inside Terrain. `Cover` goes from 0 to 1.
- Scripts set terrain colours with [`Terrain:SetMaterialColor`](https://create.roblox.com/docs/reference/engine/classes/Terrain), not with `MaterialColors`. Air and Water have no colour there.
- `Decoration` (moving grass) is documented as something scripts can set, but older reports say it did nothing from a script. If the grass does not appear, tick it on Terrain by hand.
- `ClockTime` is not kept in a saved file. The place file stores `TimeOfDay`, which is the same clock written as text.
- Roblox gives no published limit for particles. The limits above are ours.
