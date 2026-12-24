# Style guide: Ink and Gold

One page. Every thread follows it. Values live in `src/shared/Theme.luau` and `src/shared/Content/Elements.luau`; use the names, never type a colour by hand.

## The idea
A premium storybook drawn in ink. Dark ink plates, aged parchment, thin gold trim, and one strong glow colour for whatever magic is on screen. A wiped place is a clean manga page: white with black ink edges, never grey. Colour is the reward, so spend it on purpose.

The world around it is a painted storybook in clear daylight: warm stone and timber, cool violet-blue shadows, a vivid sky, cloth banners and gold. (New on 24 December, from the person's own art direction. It replaces the night city.)

## Colours
| Name | Hex | Use |
|---|---|---|
| Ink | `#14121A` | main plates, outlines, dark edges |
| Night | `#262133` | raised plates, pressed buttons |
| Parchment | `#F3E9D2` | cards, reading surfaces |
| Old page | `#D9C7A0` | parchment edges, disabled |
| Page white | `#FBF8F0` | wiped world, wiped knights |
| Gold | `#E2B04A` | trim, numbers that matter, the one main button |
| Pale gold | `#FFE3A0` | shine on gold, text on ink that must pop |
| Text on ink / on parchment | `#F6EEDC` / `#2A2230` | |
| Danger | `#FF5A3C` | floor warnings, the word Hard. Nothing else |

Magic (main / light / deep): fire `#FF7A1A #FFD27A #A8320A`, water `#1FA2FF #A6E6FF #0B4A9E`, air `#7FE3C4 #E3FFF4 #1F7F74`, earth `#9CBF3B #E3F29A #5B4A22`, sound `#F5C542 #FFF0B3 #8A5A12`, paper `#FFF1D0 #FFFFFF #C8324B`, glass `#FF5FA8 #FFE0F0 #8A1D6B`, storm `#9B6BFF #E0D0FF #3A1E8A`, frost `#9FE8FF #F2FDFF #3C7FB8`, ink `#5A43B8 #FFE08A #0B0910`.

Rarity: Common `#B9B2A3`, Uncommon `#6CC24A`, Rare `#3E9BFF`, Epic `#A95CFF`, Legendary `#FFB627`, Mythic `#FF4F81` with a moving shine. Always write the word too.

## World
Every number (light presets, haze, clouds, ground colours) and the building checklist are in [WORLD_LOOK.md](/mnt/project-files/world-look/WORLD_LOOK.md). In code: `src/shared/Looks/Areas/Light.luau`.
- **Clear day is the baseline** and the square always has it. Sunset and night are presets: the attribute `Light` on Workspace switches them, each area picks one and changes a few numbers. Look files use `light`, `square` and `life`.
- Base colours: cream walls, brown timber `#6E4A34`, terracotta book roofs with a few in teal, blue and ochre, meadow greens, blue ink canals `#2F86CC`, gold `#F2BE4E`. Shadows are violet-blue. Dark lines are plum brown, never black.
- Flat painted colour on SmoothPlastic, no gritty textures. Big outlines first: a building reads from 300 studs by its shape alone.
- Three steps of wealth: humble (Chimewick, Paperwood), prosperous (Kiln Deep, Saltstair Harbor), grand (Kite Reach, Mirrorwinter, The Last Page). Each area is richer than the one before.
- Page scraps, seeds and ink motes drift in the air. Lanterns flicker after sunset.
- Wiped places stay clean white manga pages in any light.
- Our own places and signs only: no clovers, no town, tier or crest from any show.
- Effects must read in daylight: a dark edge or a deep colour under every pale glow, and Neon only for the bright core.
- World owns the Lighting children named `WorldAtmosphere`, `WorldBloomEffect`, `WorldColorCorrectionEffect` and so on. Effects add their own objects and never change those.

## Type
- **Grenze Gotisch** for names only: areas, bosses, reveals, big titles. 28 px or larger.
- **Oswald** for buttons, labels and every number.
- **Builder Sans** for the few full sentences.
- Five words at most on a goal or button. Numbers from 10,000 become 12.4K. No exclamation marks except boss lines.

## Interface
- Ink plates, 4 px corners, one 1.5 px gold hairline set 5 px inside the edge, a small gold diamond on two opposite corners. No pills, no soft purple gradients, no drop-shadow cards.
- One gold button per screen. Everything else is ink with parchment text.
- Thumb sizes: 64 px or more. Right thumb: cast 92, ultimate 76, dodge 70, others 64. Never more than six buttons. Left half is for walking.
- Motion: tap 0.08 s, quick 0.15 s, normal 0.25 s with a small overshoot, big 0.45 s, 0.3 s of build-up before any reveal. Numbers roll up. Nothing just appears.
- Sizes in scale, with limits. Check small phone, tablet and desktop every time.

## Models
- **Shape first.** Filled in solid black, you can still tell who it is. One idea each: a bell coat, cheeks full of glass, a whale in a ball of water.
- Not blocky: mix rounded heads, ellipsoids, cylinders and wedges. No plain cube bigger than a hand is ever left bare. Bevel with wedges, break long edges with trim.
- At most five colours and one glow. Dark base, mid tone, light accent. Glow (Neon) on under one part in ten.
- Ink lines: thin dark seams where shapes meet. One ink outline around the whole group on Full effects.
- Eyes always. Wiped knights wear a mask with two lit eyes. Restored knights have full anime faces: tall iris, two highlights, heavy upper lash, strong brows.
- Cloth and hair hang on chains of bones so they trail and settle.
- Heights in studs: player 5, light and caster knights 5.5, heavy 7, mid boss 11, captain 15, beast at your side 5 to 6 (large, strongly coloured, always on screen on the left side, never under the thumb), beast in its ultimate about 24.

| Part limits | Full | Light |
|---|---|---|
| Knight | 110 | 55 |
| Boss | 190 | 90 |
| Beast | 140 | 70 |
| Grimoire | 90 | 40 |

## Animation
- Nothing is ever still. Idle has breathing plus one habit that belongs to that character.
- Every attack: wind-up you can read, fast strike, slow settle. Floor warning at least 0.8 s before it lands, 1.2 s in area 1.
- Every knight, beast and book has its own idle, move and attack. Only the flinch and the fall are shared. The beaten burst into paper scraps, never blood.
- Books: covers lead, pages follow, the ribbon arrives last.

## Effects and sound
- Fire pops, water splashes, air slices, earth cracks, sound ripples, paper flutters, glass shatters, storm forks, frost snaps, ink blots.
- A hit is: white blink 0.06 s, splash in the magic's colour, one growing number, short sound. Moving magic leaves a tapered trail.
- Colour-split (three offset copies in red, green, blue) only on ultimates, boss falls and barrier breaks. At most two big flashes a second, none when Flashes is off (use a soft dim instead). No name tag may cover a reveal.
- Light effects setting: drop trims, trails to half, no outline, no lights, other players' effects first. Never drop warnings, health bars, the book opening or the beast.
- Every sound has a picture to match, because many play on mute. Shift pitch by up to 6% each time. At most 14 sounds at once, 8 on Light.

## Never
Names, crests, outfits, creatures or poses from an existing anime or game. Banned outright: black bull, clover or counted leaves on a book, briar and blue rose, mirror doubles, purple orca, red lion, silver eagle, green mantis, coral peacock, a small black horned bird, "magic knight" in any title. Say **ink knight**.
