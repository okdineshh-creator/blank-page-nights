# World look

The look of Blank Page Nights: a serious, epic anime fantasy. Dark laid stone, slate roofs, iron and aged gold, deep greens, a low golden evening sun with long shadows and haze. Strong colour belongs to magic, banners and light. A wiped place is a clean white page with ink lines and gets its colour back wave by wave. All places, emblems and letters are our own.

The numbers below are the ones the game uses. They were worked out from Studio's own light formulas and compared with one Studio picture of version 9. **The light since version 11 and the wall blocks have not been seen in Studio yet**, so treat them as very good starting points.

## Try it in Studio

1. Open the newest place file, check the version in the window title, press **Play**.
2. Open the **TEST** tab on the left edge. **Light A, B and C** are three versions of the evening: A is ours, B has a lower sun and longer shadows, C is cooler and darker. Tell us which one you like.
3. The **L** key walks through day, evening, sunset, night and each place's own light. The attribute `Light` on Workspace does the same for everybody.
4. In another place file: paste all of `LightSwitcher.luau` into the Command Bar and press Enter. `START` at the top picks the light. For playing, put `LightSwitcher.luau` and `AmbientAir.luau` into two LocalScripts in StarterPlayer > StarterPlayerScripts. Do not add them to our game, it has all this built in.
5. `TerrainColours.luau` shows the ground of one place while you edit.

## The four lights

Evening is the light of the lobby. Every other place takes one of the four and changes a few numbers (next section). Colours are red, green, blue from 0 to 255.

**Lighting**

| Property | Evening | Day | Sunset | Night |
|---|---|---|---|---|
| ClockTime | 15.7 (15:42) | 15.5 (15:30) | 14.4 (14:24) | 2.4 (02:24) |
| GeographicLatitude | 52 | 44 | 51 | 32 |
| Brightness | 4.2 | 4.6 | 3.8 | 10 |
| ExposureCompensation | -0.5 | -0.5 | -0.5 | -0.5 |
| Ambient | 58, 56, 86 | 70, 72, 106 | 74, 62, 94 | 70, 80, 132 |
| OutdoorAmbient | 86, 94, 140 | 106, 118, 164 | 108, 96, 148 | 112, 132, 200 |
| ColorShift_Top | 255, 190, 116 | 255, 220, 168 | 255, 170, 96 | 184, 204, 255 |
| ColorShift_Bottom | 0, 0, 0 | 0, 0, 0 | 0, 0, 0 | 0, 0, 0 |
| ShadowSoftness | 0.15 | 0.15 | 0.15 | 0.25 |
| EnvironmentDiffuseScale | 0.25 | 0.35 | 0.3 | 0.5 |
| EnvironmentSpecularScale | 0.4 | 0.4 | 0.4 | 0.5 |

**Atmosphere**

| Property | Evening | Day | Sunset | Night |
|---|---|---|---|---|
| Density | 0.26 | 0.26 | 0.3 | 0.3 |
| Offset | 0.25 | 0.2 | 0.25 | 0.12 |
| Haze | 2.25 | 2.15 | 2.4 | 2.3 |
| Glare | 0.6 | 0.3 | 0.6 | 0.2 |
| Color | 255, 180, 172 | 255, 228, 216 | 244, 160, 160 | 255, 255, 255 |
| Decay | 184, 136, 120 | 184, 168, 160 | 168, 112, 112 | 255, 255, 255 |

**ColorCorrectionEffect**

| Property | Evening | Day | Sunset | Night |
|---|---|---|---|---|
| Brightness | 0 | 0 | 0 | 0.02 |
| Contrast | 0.08 | 0.08 | 0.08 | 0.08 |
| Saturation | 0.06 | 0.06 | 0.06 | 0.04 |
| TintColor | 255, 249, 240 | 255, 252, 244 | 255, 246, 238 | 238, 242, 255 |

**BloomEffect**

| Property | Evening | Day | Sunset | Night |
|---|---|---|---|---|
| Intensity | 0.22 | 0.2 | 0.26 | 0.3 |
| Size | 24 | 24 | 24 | 24 |
| Threshold | 1.4 | 1.6 | 1.4 | 1.4 |

**SunRaysEffect**

| Property | Evening | Day | Sunset | Night |
|---|---|---|---|---|
| Intensity | 0.1 | 0.06 | 0.1 | 0 |
| Spread | 0.9 | 0.75 | 0.9 | 0.5 |

**DepthOfFieldEffect**

| Property | Evening | Day | Sunset | Night |
|---|---|---|---|---|
| FarIntensity | 0.08 | 0.08 | 0.1 | 0.1 |
| NearIntensity | 0 | 0 | 0 | 0 |
| FocusDistance | 60 | 60 | 60 | 60 |
| InFocusRadius | 340 | 340 | 320 | 300 |

**Sky**

| Property | Evening | Day | Sunset | Night |
|---|---|---|---|---|
| StarCount | 0 | 0 | 0 | 5000 |
| SunAngularSize | 17 | 13 | 18 | 13 |
| MoonAngularSize | 9 | 9 | 9 | 15 |

**Clouds (inside Terrain)**

| Property | Evening | Day | Sunset | Night |
|---|---|---|---|---|
| Cover | 0.55 | 0.55 | 0.6 | 0.5 |
| Density | 0.45 | 0.45 | 0.5 | 0.35 |
| Color | 255, 220, 196 | 255, 244, 232 | 255, 196, 172 | 168, 180, 224 |

Same for all: `LightingStyle` Realistic, `PrioritizeLightingQuality` on, `GlobalShadows` on.

## How each place changes its light

| Place | Starts from | Sun strength | Mood |
|---|---|---|---|
| Vigil Hold, the lobby | Evening | 4.2 | low gold sun, violet horizon |
| Chimewick, the war fields | Sunset | 3.8 | burning dusk, warning marks stay readable |
| Paperwood | Evening | 4.0 | green haze, gold light shafts |
| Kiln Deep | Evening | 3.6 | red smoke, glowing cracks |
| Saltstair Harbor | Evening | 3.5 | sea haze, teal shade |
| Kite Reach | Evening | 3.8 | storm violet, heavy clouds |
| Mirrorwinter | Evening | 3.4 | cold blue shade, rose sky |

The exact changes are the `light = { ... }` part of `src/shared/Looks/Areas/<place>.luau`.

## How Studio's light really works

This is why earlier versions looked different in Studio than in our pictures. The new pictures follow these rules.

- **The sun is white at every hour.** Only a bright, strong colour in `ColorShift_Top` makes it golden. A dull colour does nothing. `ColorShift_Bottom` does nothing in the Realistic style.
- **Sun strength does not change between 6:30 and 17:30.** After 17:30 the sun is nearly gone. That is why our "evening" is 15:42 on the clock with a high latitude: the sun stands low but still shines.
- **Materials swallow light.** Of a part's colour, Slate keeps about 70 percent, Wood 78, WoodPlanks 66, Concrete 66, Marble 60, Brick 62, RoofShingles 49, Rock and Basalt 36, Grass 40, LeafyGrass 21. The game paints parts brighter to give part of it back (`Paint.of`).
- **Neon is about 13 times the fourth power of its colour**, so most neon burns out to flat yellow or white. `Paint.glow` turns that round, so a glowing thing is seen in the colour it was given.
- **A lamp is at full strength for 70 percent of its range.** Ours are a third as bright as planned (`Paint.lamp`).
- **Haze under 2 does almost nothing.** From 2.2 it paints the sky up from the horizon. Density works to the fourth power: 0.33 takes a tenth of what is 100 studs away.
- **Terrain is drawn 2 studs above the height you fill**, and Rock, Slate, Basalt, Cobblestone, Ice and CrackedLava are roughened by up to one stud more. This is what buried our paving in version 9. The land now lies lower (`Land.walk`).

## Your rendering list

| You asked for | In our game | Real or stand-in |
|---|---|---|
| Procedural noise | the hills, cliffs and valleys are made from three layers of noise | real |
| Normal mapping | in every Roblox material, and in the big wall blocks | real |
| Roughness map | the same | real |
| Ambient occlusion | Roblox switches it on by itself from graphics quality 8 or 9. Games cannot switch it. We add dark footings under walls | real on strong devices, plus a stand-in |
| Soft shadows | `ShadowSoftness` 0.15, sun and lamps | real |
| Ray tracing | Roblox has none. Real shadows and sun rays do the work | not possible |
| Subsurface scattering | light flecks that move under the big trees, layers of see-through ice, glowing hearts behind cracked rock | stand-in |
| Planar reflection | in Mirrorwinter the gate is built a second time, upside down, under clear ice. Water mirrors the sky | stand-in |
| Water caustics | a net of light lines moves over basins and the walls beside them | stand-in |
| Volumetric fog | `Atmosphere`, low drifting mist and see-through light shafts | stand-in |
| Emissive bloom | Neon with `BloomEffect` | real |
| ACES tone mapping | Roblox has its own film curve that cannot be changed. `ColorCorrectionEffect` adds contrast and warmth | stand-in |

## Stone, wood and roofs

We use Roblox's own materials, so nothing has to be uploaded.

- **Castle walls:** two MaterialVariants, "Wall Blocks" (over Limestone) and "Dark Wall Blocks" (over Slate). They show Roblox's own brick pictures three times as large: colour 9920482813, relief 9438453152, roughness 9438453413, 24 studs per tile. Roblox lists these numbers for its materials in [its documentation](https://create.roblox.com/docs/parts/materials). Studio always shows them. In the published game the walls start with plain Limestone and Slate, see below.
- **Single stones, arches, trims, statues:** Limestone and Slate. **Footings:** Cobblestone.
- **Roofs:** RoofShingles in blue-grey slate. **Timber:** Wood and WoodPlanks. **Fittings:** Metal in aged gold, CorrodedMetal.
- **Neon** only for magic, fire, seals, letters and lit windows.

To change the blocks: select the variant in MaterialService and change `StudsPerTile`. Larger numbers make larger blocks.

**Why players see plain stone first:** for such a variant Roblox makes a pack of the pictures when you publish. Since 23 December 2026 this [fails for many games](https://devforum.roblox.com/t/pbr-textures-fail-to-load-in-game-and-texturepack-uploads-return-http-429/5045469), and then the walls turn black or bare. Studio does not show the mistake, it only writes "Failed to upload TexturePack" in red. Plain stone always works. Once the pack is there, the server can switch the blocks on for everybody with the attribute `Blocks` on Workspace, without a new version.

## Ground colours

A terrain colour belongs to a material in the whole place file. So the game sets them for the place you are in, and lets them soak in from white paper as waves are cleared. `TerrainColours.luau` has all of them.

| Material | Where | Why |
|---|---|---|
| Grass, LeafyGrass | lobby meadow, Paperwood, Kite Reach | smooth, muted green, short moving blades |
| Rock, Slate, Basalt | cliffs | rough edges, dark and heavy |
| Limestone, Cobblestone | paths, harbour | pale, so the way is easy to see |
| Ground, Mud | tracks, forest floor | smooth, never above the paving |
| Snow, Ice, Glacier | Mirrorwinter | snow is smooth, ice is not |
| Salt, Sand | Saltstair | smooth |
| CrackedLava | Kiln Deep | only in the deep cracks |

Water: colour 47, 86, 97, transparency 0.35, reflectance 0.45, wave size 0.12, wave speed 7. Grass length 0.18.

## Building rules

- Big shapes first. A building must be readable from 300 studs by its outline.
- Every wall has a dark footing, a wall face, a pale trim line and a top. Walls lean in a little, towers have a pointed slate roof.
- Everything old is broken somewhere: a missing arch stone, a leaning column, a crack with light in it.
- Our emblem is the nib of a pen between eight ink drops. Our letters are the ink script in `Stone.glyph`. No real runes, no occult or religious signs, nothing from other games or anime.
- Four fight circles of 48 studs radius in every place, flat, with nothing solid in them and 8 studs of free space around them.
- Only big parts throw shadows. A piece shorter than 2.6 studs is decoration and is left out on weak phones.

| | Lobby and Chimewick | Paperwood | Kiln Deep | Saltstair | Kite Reach | Mirrorwinter |
|---|---|---|---|---|---|---|
| Landmark | the keep, the great bell, the sword as long as a street | the nailed book, three stone owls | the heart of fire, iron soldiers | the leviathan's bones, the drowned tower | the fortress in the sky, the war kite | the closed hand of ice |
| Magic light | gold | green | orange | teal | violet | ice blue |
| Clutter | shop stalls, lamps, banners | loose pages, lanterns | crucibles, chains | ropes, nets, sails | kites, flags | frozen soldiers, arrows |

The story behind each landmark is in `HISTORY.md`.

## Life in the air, and what a phone gets

| | Normal | Weak phone |
|---|---|---|
| Page scraps | 12 | 3 |
| Seeds and motes alive at once | up to 60 of each | up to 14 of each |
| People | all | every third |
| Things that move | far away too | only near you |
| Lamps, bloom, sun rays, distance blur | on | off |
| Small decoration | on | left out |

It is all made on each player's own screen, so 20 players cost no more than one. The game counts frames and moves a slow phone to the right-hand column after about 15 seconds. Players can also choose it in the settings.

Limits we keep per place: 8,000 parts (4,500 on weak phones), 300,000 triangles, 2,000 shadows, 250 see-through parts, 30 lamps, 15 to 20 particle emitters. `lune run tools/lune/weigh` checks them. These limits are ours, Roblox publishes none.

## What scripts can and cannot set

Checked against Roblox's documentation on 24 and 25 December 2026.

- `Lighting.Technology` is [deprecated and cannot be set by scripts](https://create.roblox.com/docs/reference/engine/classes/Lighting). `LightingStyle` and `PrioritizeLightingQuality` replaced it. The place file sets all three.
- The pictures of a [MaterialVariant](https://create.roblox.com/docs/reference/engine/classes/MaterialVariant) can only be set in the place file or by hand. Scripts can change `StudsPerTile` and `MaterialPattern`.
- Fog settings are ignored once an [Atmosphere](https://create.roblox.com/docs/reference/engine/classes/Atmosphere) exists. `Glare` needs `Haze` above 0, `Decay` needs both.
- `SunRaysEffect.Spread` must stay [between 0 and 1](https://create.roblox.com/docs/reference/engine/classes/SunRaysEffect). `Sky.SunAngularSize` is [held between 0 and 60](https://create.roblox.com/docs/reference/engine/classes/Sky).
- [Clouds](https://create.roblox.com/docs/environment/clouds) only show when they are inside Terrain.
- Scripts set terrain colours with [`Terrain:SetMaterialColor`](https://create.roblox.com/docs/reference/engine/classes/Terrain). Air and Water have no colour there.
- `ClockTime` is not kept in a saved file. The place file stores `TimeOfDay`, the same clock written as text.
