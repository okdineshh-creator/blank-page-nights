--!strict
-- Every sound and song by name. All of them are our own, made in code by sounds/*.py, which also writes this file:
-- change the recipes there, not the numbers here. How to upload the files: sounds/HOW_TO_UPLOAD.md.

export type Entry = {
	file: string,
	cuts: { { number } }, -- where it is in the file, from and to in seconds. More than one = pick any
	volume: number?,
	most: number?, -- this many at the same time, usually 4
	weight: number?, -- important sounds push out light ones when it gets crowded, usually 1
	gap: number?, -- not again within this many seconds, usually 0.03
	climb: boolean?, -- fast repeats walk up the scale
	chain: number?, -- many at once come one after the other, `gap` apart. No more than this many seconds may be waiting
	pitch: number?, -- its own pitch, usually 1
	long: boolean?, -- made to go round and round, see `seconds` in Sound.play
	tune: boolean?, -- a clean note, so its pitch does not wander
	reach: number?, -- heard this many times further than others
	spare: string?, -- the sound that plays while the file above is not uploaded
	also: { { at: number, name: string, pitch: number?, volume: number? } }?, -- and these with it, `at` seconds later
}
export type Track = {
	file: string, volume: number,
	place: boolean, -- the music of a place. Anything else is a show, and the place's music comes back after it
	layers: { [string]: { number } }, -- calm, fight and boss: same length, they play on top of each other
	spare: { file: string, layers: { [string]: { number } } }?, -- plays while the file above is not uploaded
}
type Rows = { [string]: Entry }

-- One table for each uploaded file: a single one with every sound is too much for the type checker.
local effects1: Rows = {
	hit = { file = "bpn-effects-1", cuts = { { 1, 1.28 }, { 1.4, 1.68 }, { 1.8, 2.08 }, { 2.2, 2.48 } }, most = 4, gap = 0.035 },
	["hit.big"] = { file = "bpn-effects-1", cuts = { { 2.6, 3.32 }, { 3.44, 4.16 }, { 4.28, 5 } }, most = 2, weight = 3 },
	heavy = { file = "bpn-effects-1", cuts = { { 5.12, 5.64 }, { 5.76, 6.28 } }, most = 2, weight = 2, gap = 0.08 },
	["hit.land"] = { file = "bpn-effects-1", cuts = { { 6.4, 6.76 }, { 6.88, 7.24 }, { 7.36, 7.72 } }, most = 3 },
	["hit.land.big"] = { file = "bpn-effects-1", cuts = { { 7.84, 8.66 }, { 8.78, 9.6 } }, most = 2, weight = 2 },
	slam = { file = "bpn-effects-1", cuts = { { 11.1, 12.17 }, { 12.29, 13.36 } }, most = 2, weight = 4 },
	finish = { file = "bpn-effects-1", cuts = { { 13.48, 14.35 } }, most = 1, weight = 6 },
	["finish.burst"] = { file = "bpn-effects-1", cuts = { { 14.47, 16.39 } }, most = 1, weight = 9 },
	dash = { file = "bpn-effects-1", cuts = { { 16.51, 16.83 }, { 16.95, 17.27 }, { 17.39, 17.71 } }, most = 2 },
	["barrier.hit"] = { file = "bpn-effects-1", cuts = { { 22.6, 23.07 }, { 23.19, 23.66 }, { 23.78, 24.25 } }, most = 3 },
	["barrier.crack"] = { file = "bpn-effects-1", cuts = { { 24.37, 25.39 }, { 25.51, 26.53 } }, most = 2, weight = 3 },
	["barrier.break"] = { file = "bpn-effects-1", cuts = { { 26.65, 29.07 } }, most = 1, weight = 9 },
	["boss.fall"] = { file = "bpn-effects-1", cuts = { { 29.19, 29.83 } }, most = 1, weight = 4 },
	["boss.land"] = { file = "bpn-effects-1", cuts = { { 29.95, 31.77 }, { 31.89, 33.71 } }, most = 1, weight = 8 },
	["coin.get"] = { file = "bpn-effects-1", cuts = { { 34.59, 35.01 } }, climb = true, most = 5, gap = 0.02 },
	["page.drop"] = { file = "bpn-effects-1", cuts = { { 35.13, 35.65 }, { 35.77, 36.29 } } },
	["rank.draw"] = { file = "bpn-effects-1", cuts = { { 38.99, 40.01 } }, most = 1, weight = 5 },
	["rank.up"] = { file = "bpn-effects-1", cuts = { { 40.13, 42.95 } }, most = 1, weight = 9 },
	["fire.cast"] = { file = "bpn-effects-1", cuts = { { 48.83, 49.27 }, { 49.39, 49.83 }, { 49.95, 50.39 } }, most = 3 },
	["fire.skill1"] = { file = "bpn-effects-1", cuts = { { 50.51, 51.53 } }, weight = 2 },
	["fire.boom"] = { file = "bpn-effects-1", cuts = { { 51.65, 52.67 }, { 52.79, 53.81 } }, most = 2, weight = 3 },
	["fire.skill2"] = { file = "bpn-effects-1", cuts = { { 53.93, 55.3 } }, weight = 2 },
	["fire.charge"] = { file = "bpn-effects-1", cuts = { { 55.42, 56.59 } }, most = 1, weight = 4 },
	["fire.burst"] = { file = "bpn-effects-1", cuts = { { 56.71, 59.13 } }, most = 1, weight = 8 },
	["air.cast"] = { file = "bpn-effects-1", cuts = { { 59.25, 59.63 }, { 59.75, 60.13 }, { 60.25, 60.63 } }, most = 3 },
	["air.skill1"] = { file = "bpn-effects-1", cuts = { { 60.75, 61.72 } }, weight = 2 },
	["air.skill2"] = { file = "bpn-effects-1", cuts = { { 61.84, 63.31 } }, weight = 2 },
	["air.charge"] = { file = "bpn-effects-1", cuts = { { 63.43, 64.6 } }, most = 1, weight = 4 },
	["air.burst"] = { file = "bpn-effects-1", cuts = { { 64.72, 67.04 } }, most = 1, weight = 8 },
	["earth.cast"] = { file = "bpn-effects-1", cuts = { { 67.16, 67.58 }, { 67.7, 68.12 }, { 68.24, 68.66 } }, most = 3 },
	["earth.skill1"] = { file = "bpn-effects-1", cuts = { { 68.78, 69.9 } }, weight = 2 },
	["earth.crack"] = { file = "bpn-effects-1", cuts = { { 70.02, 70.74 }, { 70.86, 71.58 } }, most = 3 },
	["earth.skill2"] = { file = "bpn-effects-1", cuts = { { 71.7, 73.02 } }, weight = 2 },
	["earth.thud"] = { file = "bpn-effects-1", cuts = { { 73.14, 73.91 }, { 74.03, 74.8 } }, most = 3, weight = 2 },
	["earth.charge"] = { file = "bpn-effects-1", cuts = { { 74.92, 76.09 } }, most = 1, weight = 4 },
	["earth.burst"] = { file = "bpn-effects-1", cuts = { { 76.21, 78.83 } }, most = 1, weight = 8 },
	["sound.cast"] = { file = "bpn-effects-1", cuts = { { 78.95, 79.59 }, { 79.71, 80.35 }, { 80.47, 81.11 } }, most = 4, tune = true },
	["sound.skill1"] = { file = "bpn-effects-1", cuts = { { 81.23, 82.45 } }, weight = 2, tune = true },
	["sound.skill2"] = { file = "bpn-effects-1", cuts = { { 82.57, 83.89 } }, weight = 2, tune = true },
	["sound.charge"] = { file = "bpn-effects-1", cuts = { { 84.6, 85.77 } }, most = 1, weight = 4 },
	["sound.burst"] = { file = "bpn-effects-1", cuts = { { 85.89, 88.71 } }, most = 1, weight = 8 },
	["paper.cast"] = { file = "bpn-effects-1", cuts = { { 88.83, 89.17 }, { 89.29, 89.63 }, { 89.75, 90.09 } }, most = 3 },
	["paper.skill1"] = { file = "bpn-effects-1", cuts = { { 90.21, 91.18 } }, weight = 2 },
	["paper.flap"] = { file = "bpn-effects-1", cuts = { { 91.3, 91.52 }, { 91.64, 91.86 }, { 91.98, 92.2 }, { 92.32, 92.54 } }, most = 4 },
	["paper.skill2"] = { file = "bpn-effects-1", cuts = { { 92.66, 93.78 } }, weight = 2 },
	["paper.cut"] = { file = "bpn-effects-1", cuts = { { 93.9, 94.34 }, { 94.46, 94.9 }, { 95.02, 95.46 } }, most = 3 },
	["paper.charge"] = { file = "bpn-effects-1", cuts = { { 95.58, 96.75 } }, most = 1, weight = 4 },
	["paper.burst"] = { file = "bpn-effects-1", cuts = { { 96.87, 99.09 } }, most = 1, weight = 8 },
	["glass.cast"] = { file = "bpn-effects-1", cuts = { { 99.21, 99.73 }, { 99.85, 100.37 }, { 100.49, 101.01 } }, most = 3 },
	["glass.skill1"] = { file = "bpn-effects-1", cuts = { { 101.13, 102.15 } }, weight = 2 },
	["glass.break"] = { file = "bpn-effects-1", cuts = { { 102.27, 103.09 }, { 103.21, 104.03 }, { 104.15, 104.97 } }, most = 3, weight = 2 },
	["glass.skill2"] = { file = "bpn-effects-1", cuts = { { 105.09, 106.31 } }, weight = 2 },
	["glass.bubble"] = { file = "bpn-effects-1", cuts = { { 106.43, 106.81 }, { 106.93, 107.31 }, { 107.43, 107.81 } }, most = 4 },
	["glass.charge"] = { file = "bpn-effects-1", cuts = { { 107.93, 109.1 } }, most = 1, weight = 4 },
	["glass.burst"] = { file = "bpn-effects-1", cuts = { { 109.22, 111.64 } }, most = 1, weight = 8 },
	["storm.cast"] = { file = "bpn-effects-1", cuts = { { 111.76, 112.14 }, { 112.26, 112.64 }, { 112.76, 113.14 } }, most = 3 },
	["storm.skill1"] = { file = "bpn-effects-1", cuts = { { 113.26, 114.23 } }, weight = 2 },
	["storm.zap"] = { file = "bpn-effects-1", cuts = { { 114.35, 114.69 }, { 114.81, 115.15 }, { 115.27, 115.61 }, { 115.73, 116.07 } }, most = 4 },
	["storm.skill2"] = { file = "bpn-effects-1", cuts = { { 116.19, 117.56 } }, weight = 2 },
	["storm.thunder"] = { file = "bpn-effects-1", cuts = { { 117.68, 119.6 }, { 119.72, 121.64 } }, most = 2, weight = 4 },
	["storm.charge"] = { file = "bpn-effects-1", cuts = { { 121.76, 122.93 } }, most = 1, weight = 4 },
	["storm.burst"] = { file = "bpn-effects-1", cuts = { { 123.05, 125.77 } }, most = 1, weight = 8 },
	["frost.cast"] = { file = "bpn-effects-1", cuts = { { 125.89, 126.41 }, { 126.53, 127.05 }, { 127.17, 127.69 } }, most = 3 },
	["frost.skill1"] = { file = "bpn-effects-1", cuts = { { 127.81, 128.83 } }, weight = 2 },
	["frost.grow"] = { file = "bpn-effects-1", cuts = { { 128.95, 129.77 }, { 129.89, 130.71 } }, most = 3 },
	["frost.skill2"] = { file = "bpn-effects-1", cuts = { { 130.83, 132.1 } }, weight = 2 },
	["frost.crack"] = { file = "bpn-effects-1", cuts = { { 132.22, 132.84 }, { 132.96, 133.58 }, { 133.7, 134.32 } }, most = 3, weight = 2 },
	["frost.charge"] = { file = "bpn-effects-1", cuts = { { 134.44, 135.61 } }, most = 1, weight = 4 },
	["frost.burst"] = { file = "bpn-effects-1", cuts = { { 135.73, 138.15 } }, most = 1, weight = 8 },
	["ink.cast"] = { file = "bpn-effects-1", cuts = { { 138.27, 138.65 }, { 138.77, 139.15 }, { 139.27, 139.65 } }, most = 3 },
	["ink.skill1"] = { file = "bpn-effects-1", cuts = { { 139.77, 140.79 } }, weight = 2 },
	["ink.splat"] = { file = "bpn-effects-1", cuts = { { 140.91, 141.35 }, { 141.47, 141.91 }, { 142.03, 142.47 }, { 142.59, 143.03 } }, most = 4 },
	["ink.skill2"] = { file = "bpn-effects-1", cuts = { { 143.15, 144.37 } }, weight = 2 },
	["ink.stroke"] = { file = "bpn-effects-1", cuts = { { 144.49, 145.06 }, { 145.18, 145.75 }, { 145.87, 146.44 } }, most = 3 },
	["ink.charge"] = { file = "bpn-effects-1", cuts = { { 146.56, 147.73 } }, most = 1, weight = 4 },
	["ink.burst"] = { file = "bpn-effects-1", cuts = { { 147.85, 150.37 } }, most = 1, weight = 8 },
	["water.cast"] = { file = "bpn-effects-1", cuts = { { 150.49, 150.91 }, { 151.03, 151.45 }, { 151.57, 151.99 } }, most = 3 },
	["water.skill1"] = { file = "bpn-effects-1", cuts = { { 152.11, 153.18 } }, weight = 2 },
	["water.skill2"] = { file = "bpn-effects-1", cuts = { { 153.3, 154.62 } }, weight = 2 },
	["water.splash"] = { file = "bpn-effects-1", cuts = { { 154.74, 155.36 }, { 155.48, 156.1 }, { 156.22, 156.84 } }, most = 3 },
	["water.wave"] = { file = "bpn-effects-1", cuts = { { 156.96, 158.58 } }, most = 2, weight = 3 },
	["water.slam"] = { file = "bpn-effects-1", cuts = { { 158.7, 159.92 } }, most = 2, weight = 4 },
	["water.charge"] = { file = "bpn-effects-1", cuts = { { 160.04, 161.21 } }, most = 1, weight = 4 },
	["water.burst"] = { file = "bpn-effects-1", cuts = { { 161.33, 163.85 } }, most = 1, weight = 8 },
	["old.launch"] = { file = "bpn-effects-1", cuts = { { 9.72, 10.29 }, { 10.41, 10.98 } }, most = 2, weight = 2 },
	["old.spawn"] = { file = "bpn-effects-1", cuts = { { 17.83, 18.47 }, { 18.59, 19.23 } }, most = 3 },
	["old.fall"] = { file = "bpn-effects-1", cuts = { { 19.35, 19.97 }, { 20.09, 20.71 } }, most = 3 },
	["old.poof"] = { file = "bpn-effects-1", cuts = { { 20.83, 21.3 }, { 21.42, 21.89 }, { 22.01, 22.48 } }, most = 3 },
	["old.ink.get"] = { file = "bpn-effects-1", cuts = { { 33.83, 34.09 }, { 34.21, 34.47 } }, climb = true, most = 5, gap = 0.02 },
	["old.page.get"] = { file = "bpn-effects-1", cuts = { { 36.41, 37.03 } }, climb = true },
	["old.level.up"] = { file = "bpn-effects-1", cuts = { { 37.15, 38.87 } }, most = 1, weight = 6 },
	["old.hurt"] = { file = "bpn-effects-1", cuts = { { 43.07, 43.43 }, { 43.55, 43.91 }, { 44.03, 44.39 } }, most = 2, weight = 3 },
	["old.down"] = { file = "bpn-effects-1", cuts = { { 44.51, 46.23 } }, most = 1, weight = 6 },
	["old.up"] = { file = "bpn-effects-1", cuts = { { 46.35, 47.67 } }, most = 1, weight = 5 },
	["old.heal"] = { file = "bpn-effects-1", cuts = { { 47.79, 48.71 } } },
	["old.sound.scale"] = { file = "bpn-effects-1", cuts = { { 84.01, 84.48 } }, climb = true, most = 5, tune = true },
	["blot.wet"] = { file = "bpn-effects-1", cuts = { { 140.91, 141.35 }, { 141.47, 141.91 }, { 142.03, 142.47 }, { 142.59, 143.03 } }, pitch = 1.3, volume = 0.6, most = 2, gap = 0.13 }, -- pieces of ink.splat
	["blot.pop"] = { file = "bpn-effects-1", cuts = { { 106.43, 106.81 }, { 106.93, 107.31 }, { 107.43, 107.81 } }, volume = 1.15, climb = true, most = 5, gap = 0.066, chain = 0.5, weight = 2 }, -- pieces of glass.bubble
	["train.hop"] = { file = "bpn-effects-1", cuts = { { 34.59, 35.01 } }, pitch = 1.5, volume = 0.35, most = 2, gap = 0.09 }, -- pieces of coin.get
	["blow.thud"] = { file = "bpn-effects-1", cuts = { { 73.14, 73.91 }, { 74.03, 74.8 } }, pitch = 1, volume = 1, most = 5, weight = 2 }, -- pieces of earth.thud
	["blow.wave"] = { file = "bpn-effects-1", cuts = { { 157.46, 158.58 } }, pitch = 0.8, volume = 1, most = 3, weight = 2 }, -- pieces of water.wave
	["edgewise.cut"] = { file = "bpn-effects-1", cuts = { { 93.93, 94.34 }, { 94.49, 94.9 }, { 95.05, 95.46 } }, pitch = 0.8, volume = 1.6, most = 5, weight = 4, also = { { at = 0, name = "blow.stab", pitch = 1.1, volume = 0.85 } } }, -- pieces of paper.cut
	["edgewise.cut.big"] = { file = "bpn-effects-1", cuts = { { 96.87, 99.09 } }, pitch = 0.8, volume = 1, most = 2, weight = 7, also = { { at = 0, name = "blow.slam", pitch = 0.8, volume = 0.8 } } }, -- pieces of paper.burst
	["edgewise.page"] = { file = "bpn-effects-1", cuts = { { 92.79, 93.78 } }, pitch = 0.8, volume = 1.2, most = 3, weight = 4, also = { { at = 0, name = "blow.wind", pitch = 1, volume = 0.9 } } }, -- pieces of paper.skill2
	["crease.unfold"] = { file = "bpn-effects-1", cuts = { { 92.79, 93.78 } }, pitch = 0.72, volume = 1.5, most = 3, weight = 5, also = { { at = 0, name = "blow.slam", pitch = 0.85, volume = 0.9 }, { at = 0, name = "any.crumple", pitch = 0.7, volume = 1 } } }, -- pieces of paper.skill2
	["crease.slam"] = { file = "bpn-effects-1", cuts = { { 96.87, 99.09 } }, pitch = 0.8, volume = 0.9, most = 3, weight = 5, also = { { at = 0, name = "any.crash", pitch = 0.75, volume = 0.7 } } }, -- pieces of paper.burst
	["crease.burst"] = { file = "bpn-effects-1", cuts = { { 96.87, 99.09 } }, pitch = 1.2, volume = 0.75, most = 5, weight = 3, also = { { at = 0, name = "any.stomp", pitch = 1, volume = 0.9 } } }, -- pieces of paper.burst
	["puffCullet.burst"] = { file = "bpn-effects-1", cuts = { { 102.27, 103.09 }, { 103.21, 104.03 }, { 104.15, 104.97 } }, pitch = 0.8, volume = 1.3, most = 5, weight = 4, also = { { at = 0, name = "any.stomp", pitch = 1, volume = 1 }, { at = 0, name = "any.bubble", pitch = 0.6, volume = 1.2 } } }, -- pieces of glass.break
	["puffCullet.pop"] = { file = "bpn-effects-1", cuts = { { 109.22, 111.64 } }, pitch = 0.8, volume = 1.05, most = 2, weight = 6, also = { { at = 0, name = "glass.bubble", pitch = 0.5, volume = 1.6 } } }, -- pieces of glass.burst
	["kilnjaw.spire"] = { file = "bpn-effects-1", cuts = { { 102.27, 103.09 }, { 103.21, 104.03 }, { 104.15, 104.97 } }, pitch = 0.7, volume = 1.3, most = 5, weight = 4, also = { { at = 0, name = "blow.thud", pitch = 1.1, volume = 0.8 } } }, -- pieces of glass.break
	["kilnjaw.river"] = { file = "bpn-effects-1", cuts = { { 54.028, 55.3 } }, pitch = 0.85, volume = 1.2, most = 2, weight = 5, also = { { at = 0, name = "fire.boom", pitch = 0.8, volume = 0.9 } } }, -- pieces of fire.skill2
	["tidewright.tide"] = { file = "bpn-effects-1", cuts = { { 161.33, 163.85 } }, pitch = 0.8, volume = 1.2, most = 1, weight = 9, also = { { at = 0, name = "any.boom.big", pitch = 0.8, volume = 1 }, { at = 0.02, name = "water.slam", pitch = 0.7, volume = 1 }, { at = 0.15, name = "blow.wave", pitch = 0.9, volume = 1 } } }, -- pieces of water.burst
	["tidewright.rise"] = { file = "bpn-effects-1", cuts = { { 160.04, 161.21 } }, pitch = 1.17, volume = 1.5, most = 3, weight = 3, also = { { at = 0, name = "any.charge", pitch = 1.2, volume = 0.8 } } }, -- pieces of water.charge
	["tidewright.stir"] = { file = "bpn-effects-1", cuts = { { 153.45, 154.62 } }, pitch = 0.75, volume = 1.5, most = 2, weight = 4, also = { { at = 0, name = "porthole.whirl", pitch = 0.8, volume = 0.7 } } }, -- pieces of water.skill2
	["tidewright.wave"] = { file = "bpn-effects-1", cuts = { { 158.7, 159.92 } }, pitch = 0.8, volume = 1, most = 3, weight = 5, also = { { at = 0, name = "any.stomp", pitch = 0.8, volume = 0.8 }, { at = 0, name = "blow.wave", pitch = 1, volume = 0.8 } } }, -- pieces of water.slam
	["weathervaneRook.gust"] = { file = "bpn-effects-1", cuts = { { 64.72, 67.04 } }, pitch = 1.1, volume = 0.85, most = 2, weight = 5 }, -- pieces of air.burst
	["kiteDuke.bolt"] = { file = "bpn-effects-1", cuts = { { 114.35, 114.69 }, { 114.81, 115.15 }, { 115.27, 115.61 }, { 115.73, 116.07 } }, pitch = 0.85, volume = 1.5, most = 6, weight = 3, also = { { at = 0, name = "any.stomp", pitch = 1.1, volume = 0.8 } } }, -- pieces of storm.zap
	["rimeSkater.icicle"] = { file = "bpn-effects-1", cuts = { { 132.22, 132.84 }, { 132.96, 133.58 }, { 133.7, 134.32 } }, pitch = 0.9, volume = 1.3, most = 4, weight = 4, also = { { at = 0, name = "any.stomp", pitch = 1, volume = 0.8 } } }, -- pieces of frost.crack
	["old.strikethrough.cut"] = { file = "bpn-effects-1", cuts = { { 93.9, 94.34 }, { 94.46, 94.9 }, { 95.02, 95.46 } }, most = 3, pitch = 0.9 }, -- pieces of paper.cut
	["old.quillflock.burst"] = { file = "bpn-effects-1", cuts = { { 64.72, 67.04 } }, most = 1, weight = 8, pitch = 0.8 }, -- pieces of air.burst
	["old.bottomwell.rise"] = { file = "bpn-effects-1", cuts = { { 146.56, 147.73 } }, most = 1, weight = 4, pitch = 0.8 }, -- pieces of ink.charge
	["old.bottomwell.spikes"] = { file = "bpn-effects-1", cuts = { { 143.15, 144.37 } }, weight = 2, pitch = 0.75 }, -- pieces of ink.skill2
	["old.bottomwell.burst"] = { file = "bpn-effects-1", cuts = { { 147.85, 150.37 } }, most = 1, weight = 8, pitch = 0.7 }, -- pieces of ink.burst
	["old.rimejaw.crunch"] = { file = "bpn-effects-1", cuts = { { 132.22, 132.84 }, { 132.96, 133.58 }, { 133.7, 134.32 } }, most = 3, weight = 2, pitch = 0.8 }, -- pieces of frost.crack
	["old.rimejaw.ice"] = { file = "bpn-effects-1", cuts = { { 135.73, 138.15 } }, most = 1, weight = 8, pitch = 0.85 }, -- pieces of frost.burst
	["old.snuffwick.light"] = { file = "bpn-effects-1", cuts = { { 48.83, 49.27 }, { 49.39, 49.83 }, { 49.95, 50.39 } }, most = 3, pitch = 0.8 }, -- pieces of fire.cast
	["old.snuffwick.burst"] = { file = "bpn-effects-1", cuts = { { 56.71, 59.13 } }, most = 1, weight = 8, pitch = 0.75 }, -- pieces of fire.burst
	["old.blockquote.tiles"] = { file = "bpn-effects-1", cuts = { { 70.02, 70.74 }, { 70.86, 71.58 } }, most = 3, pitch = 1.1 }, -- pieces of earth.crack
	["old.blockquote.burst"] = { file = "bpn-effects-1", cuts = { { 109.22, 111.64 } }, most = 1, weight = 8, pitch = 0.7 }, -- pieces of glass.burst
	["old.lastword.shock"] = { file = "bpn-effects-1", cuts = { { 85.89, 88.71 } }, most = 1, weight = 8, pitch = 0.8 }, -- pieces of sound.burst
}
local effects2: Rows = {
	["any.clang"] = { file = "bpn-effects-2", cuts = { { 1, 1.82 }, { 1.94, 2.76 }, { 2.88, 3.7 } }, most = 3 },
	["any.crash"] = { file = "bpn-effects-2", cuts = { { 3.82, 4.94 }, { 5.06, 6.18 } }, most = 2, weight = 3 },
	["any.shut"] = { file = "bpn-effects-2", cuts = { { 7.78, 8.2 }, { 8.32, 8.74 } } },
	["any.slide"] = { file = "bpn-effects-2", cuts = { { 8.86, 9.58 }, { 9.7, 10.42 } } },
	["any.breath"] = { file = "bpn-effects-2", cuts = { { 10.54, 11.36 }, { 11.48, 12.3 } } },
	["any.note"] = { file = "bpn-effects-2", cuts = { { 12.42, 13.14 }, { 13.26, 13.98 }, { 14.1, 14.82 } }, tune = true },
	["any.tap"] = { file = "bpn-effects-2", cuts = { { 14.94, 15.14 }, { 15.26, 15.46 }, { 15.58, 15.78 } }, most = 4 },
	["any.bell"] = { file = "bpn-effects-2", cuts = { { 15.9, 17.42 }, { 17.54, 19.06 } }, tune = true, weight = 2 },
	["any.bell.big"] = { file = "bpn-effects-2", cuts = { { 19.18, 21.8 } }, tune = true, most = 1, weight = 5 },
	["any.fall"] = { file = "bpn-effects-2", cuts = { { 21.92, 22.69 } } },
	["any.swing"] = { file = "bpn-effects-2", cuts = { { 22.81, 23.38 }, { 23.5, 24.07 }, { 24.19, 24.76 } } },
	["any.boom"] = { file = "bpn-effects-2", cuts = { { 24.88, 25.8 }, { 25.92, 26.84 } }, most = 2, weight = 3 },
	["any.boom.big"] = { file = "bpn-effects-2", cuts = { { 26.96, 28.58 } }, most = 1, weight = 6 },
	["any.stick"] = { file = "bpn-effects-2", cuts = { { 29.74, 30 }, { 30.12, 30.38 }, { 30.5, 30.76 } }, most = 4 },
	["any.throw"] = { file = "bpn-effects-2", cuts = { { 30.88, 31.32 }, { 31.44, 31.88 }, { 32, 32.44 } } },
	["any.snip"] = { file = "bpn-effects-2", cuts = { { 32.56, 32.84 }, { 32.96, 33.24 }, { 33.36, 33.64 } }, most = 3 },
	["any.crumple"] = { file = "bpn-effects-2", cuts = { { 33.76, 34.58 }, { 34.7, 35.52 } } },
	["any.chain"] = { file = "bpn-effects-2", cuts = { { 35.64, 36.46 }, { 36.58, 37.4 } } },
	["any.steam"] = { file = "bpn-effects-2", cuts = { { 37.52, 38.44 }, { 38.56, 39.48 } } },
	["any.wind"] = { file = "bpn-effects-2", cuts = { { 42.12, 43.34 }, { 43.46, 44.68 } } },
	["any.bite"] = { file = "bpn-effects-2", cuts = { { 46.88, 47.4 }, { 47.52, 48.04 } }, weight = 2 },
	["any.dig"] = { file = "bpn-effects-2", cuts = { { 48.16, 48.78 }, { 48.9, 49.52 } } },
	["any.horn"] = { file = "bpn-effects-2", cuts = { { 57.58, 58.9 } }, tune = true, weight = 3 },
	["any.charge"] = { file = "bpn-effects-2", cuts = { { 59.02, 60.04 } }, weight = 2 },
	["any.stomp"] = { file = "bpn-effects-2", cuts = { { 60.16, 60.68 }, { 60.8, 61.32 } }, most = 3 },
	["any.bubble"] = { file = "bpn-effects-2", cuts = { { 61.44, 61.96 }, { 62.08, 62.6 }, { 62.72, 63.24 } }, most = 4 },
	["any.mirror"] = { file = "bpn-effects-2", cuts = { { 63.36, 64.48 } } },
	["ui.tap"] = { file = "bpn-effects-2", cuts = { { 95.72, 95.83 }, { 95.95, 96.06 } }, most = 2, gap = 0.04 },
	["ui.open"] = { file = "bpn-effects-2", cuts = { { 96.62, 97.09 } } },
	["ui.close"] = { file = "bpn-effects-2", cuts = { { 97.21, 97.57 } } },
	["ui.turn"] = { file = "bpn-effects-2", cuts = { { 97.69, 98.01 }, { 98.13, 98.45 }, { 98.57, 98.89 } } },
	["ui.slash"] = { file = "bpn-effects-2", cuts = { { 100.49, 101.06 } } },
	["ui.ultimateReady"] = { file = "bpn-effects-2", cuts = { { 104.77, 105.99 } }, weight = 3, tune = true },
	["ui.wave"] = { file = "bpn-effects-2", cuts = { { 106.11, 107.03 } }, weight = 3 },
	["ui.boss"] = { file = "bpn-effects-2", cuts = { { 107.15, 108.97 } }, weight = 6 },
	["ui.captain"] = { file = "bpn-effects-2", cuts = { { 109.09, 111.71 } }, most = 1, weight = 8 },
	["library.enter"] = { file = "bpn-effects-2", cuts = { { 111.83, 113.45 } }, weight = 4 },
	["library.page"] = { file = "bpn-effects-2", cuts = { { 113.57, 113.99 }, { 114.11, 114.53 }, { 114.65, 115.07 }, { 115.19, 115.61 } }, most = 4 },
	["library.pour"] = { file = "bpn-effects-2", cuts = { { 115.73, 116.25 }, { 116.37, 116.89 } }, most = 4, tune = true },
	["library.flare"] = { file = "bpn-effects-2", cuts = { { 117.01, 117.63 }, { 117.75, 118.37 } } },
	["library.stopper"] = { file = "bpn-effects-2", cuts = { { 119.53, 120.05 } } },
	["library.hush"] = { file = "bpn-effects-2", cuts = { { 120.17, 121.29 } }, most = 1, weight = 6 },
	["library.snap"] = { file = "bpn-effects-2", cuts = { { 121.41, 122.13 } }, weight = 5 },
	["library.split"] = { file = "bpn-effects-2", cuts = { { 122.25, 123.77 } }, weight = 5 },
	["library.tug"] = { file = "bpn-effects-2", cuts = { { 123.89, 124.41 } }, tune = true },
	["library.down"] = { file = "bpn-effects-2", cuts = { { 125.97, 127.39 } }, weight = 4 },
	["library.gate"] = { file = "bpn-effects-2", cuts = { { 127.51, 128.43 } }, weight = 5, tune = true, most = 3 },
	["library.land"] = { file = "bpn-effects-2", cuts = { { 128.55, 129.57 } }, weight = 5 },
	["library.crack"] = { file = "bpn-effects-2", cuts = { { 129.69, 130.41 } }, tune = true, most = 3 },
	["library.burst"] = { file = "bpn-effects-2", cuts = { { 130.53, 133.15 } }, most = 1, weight = 9 },
	["library.rise"] = { file = "bpn-effects-2", cuts = { { 133.27, 134.89 } }, most = 1, weight = 5 },
	["library.colour"] = { file = "bpn-effects-2", cuts = { { 135.01, 136.33 } }, weight = 4 },
	["library.name"] = { file = "bpn-effects-2", cuts = { { 136.45, 137.17 } }, weight = 6 },
	["library.line"] = { file = "bpn-effects-2", cuts = { { 137.29, 137.81 } } },
	["library.common"] = { file = "bpn-effects-2", cuts = { { 138.67, 139.69 } }, most = 1, weight = 9, tune = true },
	["library.uncommon"] = { file = "bpn-effects-2", cuts = { { 139.81, 141.13 } }, most = 1, weight = 9, tune = true },
	["library.rare"] = { file = "bpn-effects-2", cuts = { { 141.25, 143.07 } }, most = 1, weight = 9, tune = true },
	["library.epic"] = { file = "bpn-effects-2", cuts = { { 143.19, 145.61 } }, most = 1, weight = 9, tune = true },
	["library.legendary"] = { file = "bpn-effects-2", cuts = { { 145.73, 148.95 } }, most = 1, weight = 9, tune = true },
	["library.mythic"] = { file = "bpn-effects-2", cuts = { { 149.07, 153.09 } }, most = 1, weight = 9, tune = true },
	["any.dark"] = { file = "bpn-effects-2", cuts = { { 153.21, 154.33 } } },
	["any.snuff"] = { file = "bpn-effects-2", cuts = { { 154.45, 154.81 }, { 154.93, 155.29 } } },
	["any.scuttle"] = { file = "bpn-effects-2", cuts = { { 157.33, 157.97 }, { 158.09, 158.73 } } },
	["any.roll"] = { file = "bpn-effects-2", cuts = { { 158.85, 159.87 } } },
	["glass.cool"] = { file = "bpn-effects-2", cuts = { { 159.99, 161.51 } } },
	["any.boil"] = { file = "bpn-effects-2", cuts = { { 161.63, 162.55 } } },
	["ui.hold"] = { file = "bpn-effects-2", cuts = { { 162.67, 164.69 } }, most = 1 },
	["ui.reborn"] = { file = "bpn-effects-2", cuts = { { 171.69, 175.31 } }, most = 1, weight = 9 },
	["foe.step"] = { file = "bpn-effects-2", cuts = { { 175.43, 175.61 }, { 175.73, 175.91 }, { 176.03, 176.21 } }, most = 3, gap = 0.07 },
	["any.slam"] = { file = "bpn-effects-2", cuts = { { 176.33, 177.05 }, { 177.17, 177.89 } }, weight = 2 },
	["any.cymbal"] = { file = "bpn-effects-2", cuts = { { 178.01, 179.33 } }, most = 2 },
	["life.hammer"] = { file = "bpn-effects-2", cuts = { { 179.45, 180.27 }, { 180.39, 181.21 }, { 181.33, 182.15 } }, most = 2 },
	["life.bird"] = { file = "bpn-effects-2", cuts = { { 182.27, 182.89 }, { 183.01, 183.63 }, { 183.75, 184.37 }, { 184.49, 185.11 }, { 185.23, 185.85 } }, most = 2 },
	["life.flutter"] = { file = "bpn-effects-2", cuts = { { 185.97, 186.69 }, { 186.81, 187.53 } }, most = 2 },
	["life.creak"] = { file = "bpn-effects-2", cuts = { { 187.65, 188.57 }, { 188.69, 189.61 }, { 189.73, 190.65 } }, most = 2 },
	["life.chime"] = { file = "bpn-effects-2", cuts = { { 190.77, 192.99 }, { 193.11, 195.33 }, { 195.45, 197.67 } }, most = 2 },
	["life.flag"] = { file = "bpn-effects-2", cuts = { { 197.79, 198.31 }, { 198.43, 198.95 }, { 199.07, 199.59 } }, most = 2 },
	["life.murmur"] = { file = "bpn-effects-2", cuts = { { 199.71, 202.13 }, { 202.25, 204.67 } }, most = 2 },
	["life.door"] = { file = "bpn-effects-2", cuts = { { 204.79, 205.61 } } },
	["life.cat"] = { file = "bpn-effects-2", cuts = { { 205.73, 206.45 }, { 206.57, 207.29 } }, most = 1 },
	["me.heart"] = { file = "bpn-effects-2", cuts = { { 221.41, 222.03 } }, most = 1 },
	["step.stone"] = { file = "bpn-effects-2", cuts = { { 225.03, 225.25 }, { 225.37, 225.59 }, { 225.71, 225.93 }, { 226.05, 226.27 } }, most = 2, gap = 0.09 },
	["step.wood"] = { file = "bpn-effects-2", cuts = { { 226.39, 226.61 }, { 226.73, 226.95 }, { 227.07, 227.29 }, { 227.41, 227.63 } }, most = 2, gap = 0.09 },
	["step.leaf"] = { file = "bpn-effects-2", cuts = { { 227.75, 227.97 }, { 228.09, 228.31 }, { 228.43, 228.65 }, { 228.77, 228.99 } }, most = 2, gap = 0.09 },
	["step.snow"] = { file = "bpn-effects-2", cuts = { { 229.11, 229.33 }, { 229.45, 229.67 }, { 229.79, 230.01 }, { 230.13, 230.35 } }, most = 2, gap = 0.09 },
	["step.grass"] = { file = "bpn-effects-2", cuts = { { 230.47, 230.69 }, { 230.81, 231.03 }, { 231.15, 231.37 }, { 231.49, 231.71 } }, most = 2, gap = 0.09 },
	["book.flip"] = { file = "bpn-effects-2", cuts = { { 231.83, 232.11 }, { 232.23, 232.51 }, { 232.63, 232.91 }, { 233.03, 233.31 }, { 233.43, 233.71 } }, most = 3, gap = 0.05 },
	["book.close"] = { file = "bpn-effects-2", cuts = { { 234.87, 235.29 } } },
	["old.any.heave"] = { file = "bpn-effects-2", cuts = { { 6.3, 6.92 }, { 7.04, 7.66 } } },
	["old.any.jump"] = { file = "bpn-effects-2", cuts = { { 28.7, 29.1 }, { 29.22, 29.62 } } },
	["old.any.twang"] = { file = "bpn-effects-2", cuts = { { 39.6, 40.32 }, { 40.44, 41.16 }, { 41.28, 42 } } },
	["old.any.star"] = { file = "bpn-effects-2", cuts = { { 44.8, 45.72 }, { 45.84, 46.76 } } },
	["old.any.bloom"] = { file = "bpn-effects-2", cuts = { { 49.64, 50.86 } } },
	["old.any.song"] = { file = "bpn-effects-2", cuts = { { 50.98, 52.6 } } },
	["old.any.roar"] = { file = "bpn-effects-2", cuts = { { 52.72, 54.24 } }, most = 1, weight = 5 },
	["old.any.cry"] = { file = "bpn-effects-2", cuts = { { 54.36, 55.08 }, { 55.2, 55.92 } }, most = 2 },
	["old.any.scream"] = { file = "bpn-effects-2", cuts = { { 56.04, 57.46 } }, most = 1, weight = 5 },
	["old.amberhorn.cry"] = { file = "bpn-effects-2", cuts = { { 64.6, 65.62 } }, most = 1, weight = 3 },
	["old.amberhorn.roar"] = { file = "bpn-effects-2", cuts = { { 65.74, 67.96 } }, most = 1, weight = 7 },
	["old.smokestack.cry"] = { file = "bpn-effects-2", cuts = { { 68.08, 68.9 } }, most = 1, weight = 3 },
	["old.smokestack.roar"] = { file = "bpn-effects-2", cuts = { { 69.02, 71.04 } }, most = 1, weight = 7 },
	["old.candlehorn.cry"] = { file = "bpn-effects-2", cuts = { { 71.16, 72.08 } }, most = 1, weight = 3 },
	["old.candlehorn.roar"] = { file = "bpn-effects-2", cuts = { { 72.2, 74.42 } }, most = 1, weight = 7 },
	["old.puddle.cry"] = { file = "bpn-effects-2", cuts = { { 74.54, 75.46 } }, most = 1, weight = 3 },
	["old.puddle.roar"] = { file = "bpn-effects-2", cuts = { { 75.58, 78 } }, most = 1, weight = 7 },
	["old.porthole.cry"] = { file = "bpn-effects-2", cuts = { { 78.12, 78.94 } }, most = 1, weight = 3 },
	["old.porthole.roar"] = { file = "bpn-effects-2", cuts = { { 79.06, 81.28 } }, most = 1, weight = 7 },
	["old.ribbonray.cry"] = { file = "bpn-effects-2", cuts = { { 81.4, 82.32 } }, most = 1, weight = 3 },
	["old.ribbonray.roar"] = { file = "bpn-effects-2", cuts = { { 82.44, 84.56 } }, most = 1, weight = 7 },
	["old.stormtrunk.cry"] = { file = "bpn-effects-2", cuts = { { 84.68, 85.8 } }, most = 1, weight = 3 },
	["old.stormtrunk.roar"] = { file = "bpn-effects-2", cuts = { { 85.92, 88.44 } }, most = 1, weight = 7 },
	["old.stillwing.cry"] = { file = "bpn-effects-2", cuts = { { 88.56, 89.68 } }, most = 1, weight = 3 },
	["old.stillwing.roar"] = { file = "bpn-effects-2", cuts = { { 89.8, 92.42 } }, most = 1, weight = 7 },
	["old.droptooth.cry"] = { file = "bpn-effects-2", cuts = { { 92.54, 93.36 } }, most = 1, weight = 3 },
	["old.droptooth.roar"] = { file = "bpn-effects-2", cuts = { { 93.48, 95.6 } }, most = 1, weight = 7 },
	["old.ui.near"] = { file = "bpn-effects-2", cuts = { { 96.18, 96.5 } } },
	["old.ui.page"] = { file = "bpn-effects-2", cuts = { { 99.01, 99.53 } } },
	["old.ui.take"] = { file = "bpn-effects-2", cuts = { { 99.65, 100.37 } } },
	["old.ui.good"] = { file = "bpn-effects-2", cuts = { { 101.18, 101.8 } } },
	["old.ui.no"] = { file = "bpn-effects-2", cuts = { { 101.92, 102.28 } } },
	["old.ui.note"] = { file = "bpn-effects-2", cuts = { { 102.4, 102.87 } } },
	["old.ui.unlock"] = { file = "bpn-effects-2", cuts = { { 102.99, 104.11 } }, weight = 3 },
	["old.ui.ready"] = { file = "bpn-effects-2", cuts = { { 104.23, 104.65 } }, most = 2, tune = true },
	["old.library.chime"] = { file = "bpn-effects-2", cuts = { { 118.49, 119.41 } }, most = 6, tune = true },
	["old.library.up"] = { file = "bpn-effects-2", cuts = { { 124.53, 125.85 } }, weight = 4 },
	["old.library.star"] = { file = "bpn-effects-2", cuts = { { 137.93, 138.55 } }, most = 6, climb = true },
	["old.any.cough"] = { file = "bpn-effects-2", cuts = { { 155.41, 155.93 }, { 156.05, 156.57 }, { 156.69, 157.21 } }, most = 3 },
	["old.ui.step"] = { file = "bpn-effects-2", cuts = { { 164.81, 165.38 } } },
	["old.ui.perfect"] = { file = "bpn-effects-2", cuts = { { 165.5, 166.32 } }, weight = 3 },
	["old.ui.pay"] = { file = "bpn-effects-2", cuts = { { 166.44, 167.21 } }, most = 1 },
	["old.ui.drop"] = { file = "bpn-effects-2", cuts = { { 167.33, 167.57 }, { 167.69, 167.93 } }, climb = true, gap = 0.04 },
	["old.ui.spark"] = { file = "bpn-effects-2", cuts = { { 168.05, 168.31 }, { 168.43, 168.69 } }, climb = true, gap = 0.04 },
	["old.ui.level"] = { file = "bpn-effects-2", cuts = { { 168.81, 169.53 } }, weight = 2 },
	["old.ui.spell"] = { file = "bpn-effects-2", cuts = { { 169.65, 171.57 } }, weight = 5 },
	["old.win.wave"] = { file = "bpn-effects-2", cuts = { { 207.41, 208.73 } }, weight = 4 },
	["old.win.boss"] = { file = "bpn-effects-2", cuts = { { 208.85, 211.47 } }, weight = 7 },
	["old.win.captain"] = { file = "bpn-effects-2", cuts = { { 211.59, 216.01 } }, weight = 9 },
	["old.win.beast"] = { file = "bpn-effects-2", cuts = { { 216.13, 218.75 } }, weight = 8 },
	["old.place.enter"] = { file = "bpn-effects-2", cuts = { { 218.87, 221.29 } }, weight = 5 },
	["old.foe.rally"] = { file = "bpn-effects-2", cuts = { { 222.15, 223.47 }, { 223.59, 224.91 } }, most = 1, weight = 3 },
	["old.book.open"] = { file = "bpn-effects-2", cuts = { { 233.83, 234.75 } } },
	["old.guide.step"] = { file = "bpn-effects-2", cuts = { { 235.41, 235.73 } }, climb = true },
	["old.guide.done"] = { file = "bpn-effects-2", cuts = { { 235.85, 236.77 } } },
	["old.foe.shout"] = { file = "bpn-effects-2", cuts = { { 236.89, 237.27 }, { 237.39, 237.77 }, { 237.89, 238.27 }, { 238.39, 238.77 }, { 238.89, 239.27 }, { 239.39, 239.77 } }, most = 2, gap = 0.22 },
	["old.foe.hurt"] = { file = "bpn-effects-2", cuts = { { 239.89, 240.15 }, { 240.27, 240.53 }, { 240.65, 240.91 }, { 241.03, 241.29 }, { 241.41, 241.67 } }, most = 2, gap = 0.16 },
	["old.foe.end"] = { file = "bpn-effects-2", cuts = { { 241.79, 242.51 }, { 242.63, 243.35 }, { 243.47, 244.19 }, { 244.31, 245.03 } }, most = 2, gap = 0.12 },
	["old.dob.voice"] = { file = "bpn-effects-2", cuts = { { 245.15, 246.27 } }, most = 1, weight = 6 },
	["old.dob.end"] = { file = "bpn-effects-2", cuts = { { 246.39, 247.71 } }, most = 1, weight = 6 },
	["old.crackbell.voice"] = { file = "bpn-effects-2", cuts = { { 247.83, 249.55 } }, most = 1, weight = 6 },
	["old.crackbell.end"] = { file = "bpn-effects-2", cuts = { { 249.67, 251.69 } }, most = 1, weight = 6 },
	["old.edgewise.voice"] = { file = "bpn-effects-2", cuts = { { 251.81, 252.83 } }, most = 1, weight = 6 },
	["old.edgewise.end"] = { file = "bpn-effects-2", cuts = { { 252.95, 254.17 } }, most = 1, weight = 6 },
	["old.grandmotherCrease.voice"] = { file = "bpn-effects-2", cuts = { { 254.29, 255.91 } }, most = 1, weight = 6 },
	["old.grandmotherCrease.end"] = { file = "bpn-effects-2", cuts = { { 256.03, 257.85 } }, most = 1, weight = 6 },
	["old.puffCullet.voice"] = { file = "bpn-effects-2", cuts = { { 257.97, 259.09 } }, most = 1, weight = 6 },
	["old.puffCullet.end"] = { file = "bpn-effects-2", cuts = { { 259.21, 260.53 } }, most = 1, weight = 6 },
	["old.kilnjaw.voice"] = { file = "bpn-effects-2", cuts = { { 260.65, 262.47 } }, most = 1, weight = 6 },
	["old.kilnjaw.end"] = { file = "bpn-effects-2", cuts = { { 262.59, 264.61 } }, most = 1, weight = 6 },
	["old.chainSal.voice"] = { file = "bpn-effects-2", cuts = { { 264.73, 266.15 } }, most = 1, weight = 6 },
	["old.chainSal.end"] = { file = "bpn-effects-2", cuts = { { 266.27, 267.69 } }, most = 1, weight = 6 },
	["old.tidewright.voice"] = { file = "bpn-effects-2", cuts = { { 267.81, 269.73 } }, most = 1, weight = 6 },
	["old.tidewright.end"] = { file = "bpn-effects-2", cuts = { { 269.85, 272.07 } }, most = 1, weight = 6 },
	["old.weathervaneRook.voice"] = { file = "bpn-effects-2", cuts = { { 272.19, 273.21 } }, most = 1, weight = 6 },
	["old.weathervaneRook.end"] = { file = "bpn-effects-2", cuts = { { 273.33, 274.55 } }, most = 1, weight = 6 },
	["old.kiteDuke.voice"] = { file = "bpn-effects-2", cuts = { { 274.67, 275.89 } }, most = 1, weight = 6 },
	["old.kiteDuke.end"] = { file = "bpn-effects-2", cuts = { { 276.01, 277.63 } }, most = 1, weight = 6 },
	["old.rimeSkater.voice"] = { file = "bpn-effects-2", cuts = { { 277.75, 278.77 } }, most = 1, weight = 6 },
	["old.rimeSkater.end"] = { file = "bpn-effects-2", cuts = { { 278.89, 280.11 } }, most = 1, weight = 6 },
	["old.ladyFrostpane.voice"] = { file = "bpn-effects-2", cuts = { { 280.23, 282.25 } }, most = 1, weight = 6 },
	["old.ladyFrostpane.end"] = { file = "bpn-effects-2", cuts = { { 282.37, 284.59 } }, most = 1, weight = 6 },
	["blot.come"] = { file = "bpn-effects-2", cuts = { { 61.44, 61.96 }, { 62.08, 62.6 }, { 62.72, 63.24 } }, volume = 0.8, most = 4, gap = 0.099, chain = 0.5 }, -- pieces of any.bubble
	["blot.bite"] = { file = "bpn-effects-2", cuts = { { 46.88, 47.4 }, { 47.52, 48.04 } }, pitch = 1.5, volume = 0.6, most = 2, gap = 0.099 }, -- pieces of any.bite
	["old.aura.bass"] = { file = "bpn-effects-2", cuts = { { 26.96, 28.58 } }, pitch = 0.913, volume = 0.85, most = 2, gap = 0.1, weight = 2, tune = true }, -- pieces of any.boom.big
	["old.aura.tap"] = { file = "bpn-effects-2", cuts = { { 24.88, 25.8 }, { 25.92, 26.84 } }, pitch = 0.99, volume = 0.72, most = 2, gap = 0.1, weight = 2, tune = true }, -- pieces of any.boom
	["aura.step"] = { file = "bpn-effects-2", cuts = { { 120.17, 121.29 } }, pitch = 1.92, volume = 0.8, most = 2, weight = 3, tune = true, also = { { at = 0.52, name = "any.boom.big", pitch = 0.913, volume = 0.7 }, { at = 0.52, name = "library.down", pitch = 1, volume = 0.6 } } }, -- pieces of library.hush
	["aura.full"] = { file = "bpn-effects-2", cuts = { { 120.17, 121.29 } }, volume = 1, most = 1, weight = 6, tune = true, also = { { at = 1, name = "any.boom.big", pitch = 0.913, volume = 0.9 }, { at = 1, name = "library.down", pitch = 0.75, volume = 0.9 }, { at = 1.02, name = "any.bell.big", volume = 0.6 } } }, -- pieces of library.hush
	["boss.rise"] = { file = "bpn-effects-2", cuts = { { 120.17, 121.29 } }, volume = 0.75, most = 2, gap = 0.2, weight = 3, tune = true }, -- pieces of library.hush
	["boss.pass"] = { file = "bpn-effects-2", cuts = { { 42.12, 43.34 }, { 43.46, 44.68 } }, pitch = 0.85, volume = 1.3, most = 3, gap = 0.2, weight = 4 }, -- pieces of any.wind
	["boss.open"] = { file = "bpn-effects-2", cuts = { { 19.18, 21.8 } }, pitch = 1.5, volume = 0.8, most = 1, gap = 0.5, weight = 4, tune = true, also = { { at = 0.12, name = "any.heave", pitch = 0.7, volume = 1.4 } } }, -- pieces of any.bell.big
	["slow.in"] = { file = "bpn-effects-2", cuts = { { 153.21, 154.33 } }, pitch = 0.8, volume = 1.6, most = 1, gap = 0.5, weight = 3, also = { { at = 0, name = "library.down", pitch = 1.3, volume = 0.35 } } }, -- pieces of any.dark
	["slow.out"] = { file = "bpn-effects-2", cuts = { { 120.17, 121.29 } }, pitch = 2.4, volume = 0.8, most = 1, gap = 0.5, weight = 3 }, -- pieces of library.hush
	["stroll.on"] = { file = "bpn-effects-2", cuts = { { 10.54, 11.36 }, { 11.48, 12.3 } }, pitch = 0.62, volume = 1.2, most = 1, gap = 0.3, weight = 2, tune = true, also = { { at = 0.2, name = "any.dark", pitch = 0.6, volume = 0.9 } } }, -- pieces of any.breath
	["blow.slam"] = { file = "bpn-effects-2", cuts = { { 176.33, 177.05 }, { 177.17, 177.89 } }, pitch = 1, volume = 1, most = 4, weight = 3 }, -- pieces of any.slam
	["blow.wind"] = { file = "bpn-effects-2", cuts = { { 42.4, 43.34 }, { 43.74, 44.68 } }, pitch = 0.8, volume = 1.2, most = 4, weight = 2 }, -- pieces of any.wind
	["dob.tap"] = { file = "bpn-effects-2", cuts = { { 24.88, 25.8 }, { 25.92, 26.84 } }, pitch = 1.3, volume = 0.75, most = 5, weight = 2 }, -- pieces of any.boom
	["dob.stick"] = { file = "bpn-effects-2", cuts = { { 29.74, 30 }, { 30.12, 30.38 }, { 30.5, 30.76 } }, pitch = 0.8, volume = 1.3, most = 5, weight = 3, also = { { at = 0, name = "dob.tap", pitch = 1, volume = 1 } } }, -- pieces of any.stick
	["dob.boom"] = { file = "bpn-effects-2", cuts = { { 24.88, 25.8 }, { 25.92, 26.84 } }, pitch = 0.95, volume = 1.1, most = 3, weight = 4, also = { { at = 0, name = "blow.thud", pitch = 0.8, volume = 0.7 } } }, -- pieces of any.boom
	["dob.boom.big"] = { file = "bpn-effects-2", cuts = { { 26.96, 28.58 } }, pitch = 0.85, volume = 1.15, most = 2, weight = 7, also = { { at = 0, name = "blow.slam", pitch = 0.7, volume = 0.8 }, { at = 0, name = "any.cymbal", pitch = 0.8, volume = 0.6 } } }, -- pieces of any.boom.big
	["crackbell.bell"] = { file = "bpn-effects-2", cuts = { { 15.9, 17.42 }, { 17.54, 19.06 } }, pitch = 0.75, volume = 1.15, most = 5, weight = 4, tune = true, also = { { at = 0, name = "blow.thud", pitch = 1, volume = 0.7 } } }, -- pieces of any.bell
	["crackbell.bell.big"] = { file = "bpn-effects-2", cuts = { { 19.18, 21.8 } }, pitch = 0.667, volume = 1.05, most = 2, weight = 7, tune = true, also = { { at = 0, name = "blow.slam", pitch = 0.75, volume = 1 }, { at = 0, name = "any.bell", pitch = 0.69, volume = 0.7 }, { at = 0, name = "any.clang", pitch = 0.5, volume = 0.6 } } }, -- pieces of any.bell.big
	["crackbell.fall"] = { file = "bpn-effects-2", cuts = { { 21.92, 22.69 } }, pitch = 1.26, volume = 1.2, most = 2, weight = 2 }, -- pieces of any.fall
	["crackbell.swing"] = { file = "bpn-effects-2", cuts = { { 23.01, 23.38 }, { 23.7, 24.07 }, { 24.39, 24.76 } }, pitch = 0.6, volume = 1.5, most = 2, weight = 4, also = { { at = 0, name = "blow.wind", pitch = 0.8, volume = 1 } } }, -- pieces of any.swing
	["crease.crumple"] = { file = "bpn-effects-2", cuts = { { 33.85, 34.58 }, { 34.79, 35.52 } }, pitch = 0.6, volume = 1.8, most = 2, weight = 6, also = { { at = 0, name = "blow.slam", pitch = 0.8, volume = 1 }, { at = 0, name = "paper.burst", pitch = 0.9, volume = 0.8 } } }, -- pieces of any.crumple
	["puffCullet.breath"] = { file = "bpn-effects-2", cuts = { { 10.73, 11.36 }, { 11.67, 12.3 } }, pitch = 0.7, volume = 2, most = 2, weight = 4, also = { { at = 0, name = "fire.skill1", pitch = 0.9, volume = 0.9 }, { at = 0, name = "blow.wind", pitch = 1.2, volume = 0.8 } } }, -- pieces of any.breath
	["puffCullet.land"] = { file = "bpn-effects-2", cuts = { { 176.33, 177.05 }, { 177.17, 177.89 } }, pitch = 1.05, volume = 0.95, most = 4, weight = 4, also = { { at = 0, name = "any.bubble", pitch = 0.7, volume = 1.3 } } }, -- pieces of any.slam
	["chainSal.swing"] = { file = "bpn-effects-2", cuts = { { 23.01, 23.38 }, { 23.7, 24.07 }, { 24.39, 24.76 } }, pitch = 0.55, volume = 1.6, most = 2, weight = 5, also = { { at = 0, name = "any.chain", pitch = 0.7, volume = 1.3 }, { at = 0, name = "any.crash", pitch = 0.65, volume = 0.5 } } }, -- pieces of any.swing
	["chainSal.hook"] = { file = "bpn-effects-2", cuts = { { 35.64, 36.46 }, { 36.58, 37.4 } }, pitch = 0.9, volume = 1.3, most = 3, weight = 4, also = { { at = 0, name = "blow.stab", pitch = 0.9, volume = 1 } } }, -- pieces of any.chain
	["chainSal.drop"] = { file = "bpn-effects-2", cuts = { { 3.82, 4.94 }, { 5.06, 6.18 } }, pitch = 0.7, volume = 1.1, most = 4, weight = 5, also = { { at = 0, name = "blow.slam", pitch = 0.75, volume = 0.9 }, { at = 0.05, name = "water.splash", pitch = 0.75, volume = 1.2 } } }, -- pieces of any.crash
	["tidewright.anchor"] = { file = "bpn-effects-2", cuts = { { 1, 1.82 }, { 1.94, 2.76 }, { 2.88, 3.7 } }, pitch = 0.55, volume = 1.4, most = 2, weight = 6, also = { { at = 0, name = "blow.slam", pitch = 0.8, volume = 1 } } }, -- pieces of any.clang
	["kiteDuke.fall"] = { file = "bpn-effects-2", cuts = { { 22.22, 22.69 } }, pitch = 1.1, volume = 1.2, most = 1, weight = 3 }, -- pieces of any.fall
	["kiteDuke.crash"] = { file = "bpn-effects-2", cuts = { { 3.82, 4.94 }, { 5.06, 6.18 } }, pitch = 0.75, volume = 1.15, most = 2, weight = 6, also = { { at = 0, name = "blow.slam", pitch = 0.7, volume = 1 }, { at = 0.05, name = "storm.thunder", pitch = 1.15, volume = 0.5 } } }, -- pieces of any.crash
	["rimeSkater.whoosh"] = { file = "bpn-effects-2", cuts = { { 22.81, 23.38 }, { 23.5, 24.07 }, { 24.19, 24.76 } }, pitch = 1.1, volume = 1, most = 3, weight = 2, also = { { at = 0, name = "frost.skate", pitch = 1.35, volume = 1.2 } } }, -- pieces of any.swing
	["ashimp.step"] = { file = "bpn-effects-2", cuts = { { 175.43, 175.61 }, { 175.73, 175.91 }, { 176.03, 176.21 } }, most = 3, gap = 0.07, pitch = 1.14, volume = 0.9 }, -- pieces of foe.step
	["gloombat.step"] = { file = "bpn-effects-2", cuts = { { 175.43, 175.61 }, { 175.73, 175.91 }, { 176.03, 176.21 } }, most = 3, gap = 0.07, pitch = 1.24, volume = 0.9 }, -- pieces of foe.step
	["old.halfpast.stop"] = { file = "bpn-effects-2", cuts = { { 121.41, 122.13 } }, weight = 5, pitch = 0.8 }, -- pieces of library.snap
	["old.strikethrough.draw"] = { file = "bpn-effects-2", cuts = { { 8.86, 9.58 }, { 9.7, 10.42 } }, pitch = 1.2 }, -- pieces of any.slide
	["old.strikethrough.strike"] = { file = "bpn-effects-2", cuts = { { 122.25, 123.77 } }, weight = 5, pitch = 0.85 }, -- pieces of library.split
	["old.snuffwick.out"] = { file = "bpn-effects-2", cuts = { { 154.45, 154.81 }, { 154.93, 155.29 } }, pitch = 0.8 }, -- pieces of any.snuff
	["old.snuffwick.staff"] = { file = "bpn-effects-2", cuts = { { 22.81, 23.38 }, { 23.5, 24.07 }, { 24.19, 24.76 } }, pitch = 0.8 }, -- pieces of any.swing
	["old.blockquote.over"] = { file = "bpn-effects-2", cuts = { { 120.17, 121.29 } }, most = 1, weight = 6, pitch = 1.2 }, -- pieces of library.hush
	["old.blockquote.sever"] = { file = "bpn-effects-2", cuts = { { 122.25, 123.77 } }, weight = 5, pitch = 0.75 }, -- pieces of library.split
	["old.proofglare.blink"] = { file = "bpn-effects-2", cuts = { { 121.41, 122.13 } }, weight = 5, pitch = 1.3, volume = 0.7 }, -- pieces of library.snap
	["old.proofglare.open"] = { file = "bpn-effects-2", cuts = { { 117.01, 117.63 }, { 117.75, 118.37 } }, pitch = 0.7 }, -- pieces of library.flare
	["old.proofglare.shut"] = { file = "bpn-effects-2", cuts = { { 7.78, 8.2 }, { 8.32, 8.74 } }, pitch = 0.7 }, -- pieces of any.shut
	["old.lastword.whisper"] = { file = "bpn-effects-2", cuts = { { 199.71, 202.13 }, { 202.25, 204.67 } }, most = 2, pitch = 1.2 }, -- pieces of life.murmur
}
local effects3: Rows = {
	["chest.fill"] = { file = "bpn-effects-3", cuts = { { 9.61, 11.33 } }, most = 1, weight = 3 },
	["forge.start"] = { file = "bpn-effects-3", cuts = { { 14.65, 16.17 } }, most = 1, weight = 3 },
	["forge.hit"] = { file = "bpn-effects-3", cuts = { { 16.29, 17.31 }, { 17.43, 18.45 }, { 18.57, 19.59 } }, most = 3, gap = 0.08, weight = 4 },
	["forge.rise"] = { file = "bpn-effects-3", cuts = { { 19.71, 21.48 } }, most = 1, weight = 5 },
	["forge.S"] = { file = "bpn-effects-3", cuts = { { 30.29, 33.61 } }, most = 1, weight = 8 },
	["forge.devil"] = { file = "bpn-effects-3", cuts = { { 38.57, 44.79 } }, most = 1, weight = 10 },
	["train.start"] = { file = "bpn-effects-3", cuts = { { 53.46, 54.78 } }, most = 2, weight = 2 },
	["train.hit"] = { file = "bpn-effects-3", cuts = { { 54.9, 55.52 }, { 55.64, 56.26 }, { 56.38, 57 }, { 57.12, 57.74 } }, most = 4, gap = 0.05 },
	["unlock.big"] = { file = "bpn-effects-3", cuts = { { 60.26, 64.68 } }, most = 1, weight = 9 },
	["unlock.use"] = { file = "bpn-effects-3", cuts = { { 64.8, 66.32 } }, most = 2, weight = 4 },
	["gate.rise"] = { file = "bpn-effects-3", cuts = { { 66.44, 68.16 } }, most = 1, weight = 5 },
	["clock.tick"] = { file = "bpn-effects-3", cuts = { { 68.28, 68.5 }, { 68.62, 68.84 } }, most = 1, weight = 2 },
	["clock.last"] = { file = "bpn-effects-3", cuts = { { 68.96, 69.88 } }, most = 1, weight = 4 },
	["foes.back"] = { file = "bpn-effects-3", cuts = { { 70, 71.72 } }, most = 1, weight = 5 },
	["run.fell"] = { file = "bpn-effects-3", cuts = { { 74.28, 77.3 } }, most = 1, weight = 8 },
	["run.next"] = { file = "bpn-effects-3", cuts = { { 77.42, 80.04 } }, most = 1, weight = 7 },
	["emberhound.bite"] = { file = "bpn-effects-3", cuts = { { 89.1, 89.56 }, { 89.68, 90.14 }, { 90.26, 90.72 } }, most = 3 },
	["emberhound.flare"] = { file = "bpn-effects-3", cuts = { { 93.12, 93.84 } }, most = 1, weight = 2 },
	["emberhound.leap"] = { file = "bpn-effects-3", cuts = { { 93.96, 94.78 } }, most = 1, weight = 3 },
	["overlord.cry"] = { file = "bpn-effects-3", cuts = { { 94.9, 96.62 } }, most = 1, weight = 4 },
	["overlord.roar"] = { file = "bpn-effects-3", cuts = { { 96.74, 100.16 } }, most = 1, weight = 9 },
	["overlord.glide"] = { file = "bpn-effects-3", cuts = { { 100.28, 101.1 }, { 101.22, 102.04 } }, most = 2 },
	["overlord.claw"] = { file = "bpn-effects-3", cuts = { { 102.16, 103.28 }, { 103.4, 104.52 } }, most = 2, weight = 4 },
	["overlord.breath"] = { file = "bpn-effects-3", cuts = { { 104.64, 105.66 } }, most = 1, weight = 4 },
	["overlord.crown"] = { file = "bpn-effects-3", cuts = { { 105.78, 106.9 } }, most = 1, weight = 4 },
	["overlord.slam"] = { file = "bpn-effects-3", cuts = { { 107.02, 108.74 } }, most = 1, weight = 6 },
	["overlord.burn"] = { file = "bpn-effects-3", cuts = { { 108.86, 109.88 } }, most = 1, weight = 3 },
	["overlord.hand"] = { file = "bpn-effects-3", cuts = { { 110, 111.22 }, { 111.34, 112.56 } }, most = 2, weight = 6 },
	["overlord.rumble"] = { file = "bpn-effects-3", cuts = { { 112.68, 114.2 } }, most = 1, weight = 5 },
	["overlord.boom"] = { file = "bpn-effects-3", cuts = { { 114.32, 118.34 } }, most = 2, weight = 10 },
	["overlord.blast"] = { file = "bpn-effects-3", cuts = { { 118.46, 121.48 } }, most = 1, weight = 9 },
	["overlord.wave"] = { file = "bpn-effects-3", cuts = { { 121.6, 123.82 } }, most = 1, weight = 6 },
	["overlord.write"] = { file = "bpn-effects-3", cuts = { { 123.94, 124.66 } }, most = 1, weight = 4 },
	["fire.crackle"] = { file = "bpn-effects-3", cuts = { { 124.88, 128.88 } }, most = 2, long = true },
	["storm.static"] = { file = "bpn-effects-3", cuts = { { 129.22, 133.22 } }, most = 2, long = true },
	["frost.hush"] = { file = "bpn-effects-3", cuts = { { 133.56, 137.56 } }, most = 2, long = true },
	["water.trickle"] = { file = "bpn-effects-3", cuts = { { 137.9, 141.9 } }, most = 2, long = true },
	["wind.long"] = { file = "bpn-effects-3", cuts = { { 142.24, 146.24 } }, most = 2, long = true },
	["library.dark"] = { file = "bpn-effects-3", cuts = { { 146.48, 148.1 } }, most = 1, weight = 6 },
	["library.out"] = { file = "bpn-effects-3", cuts = { { 148.22, 148.66 }, { 148.78, 149.22 } }, most = 4, gap = 0.02 },
	["library.heart"] = { file = "bpn-effects-3", cuts = { { 149.34, 150.26 } }, most = 1, weight = 6 },
	["library.eyes"] = { file = "bpn-effects-3", cuts = { { 150.38, 151.4 } }, most = 2, weight = 4 },
	["library.crush"] = { file = "bpn-effects-3", cuts = { { 151.52, 152.04 } }, most = 1, weight = 5 },
	["library.tear"] = { file = "bpn-effects-3", cuts = { { 152.16, 153.13 } }, most = 1, weight = 7 },
	["library.grip"] = { file = "bpn-effects-3", cuts = { { 153.25, 153.87 }, { 153.99, 154.61 } }, most = 2, weight = 5 },
	["library.rip"] = { file = "bpn-effects-3", cuts = { { 154.73, 156.05 } }, most = 1, weight = 7 },
	["library.leap"] = { file = "bpn-effects-3", cuts = { { 156.17, 157.19 } }, most = 1, weight = 6 },
	["library.slam"] = { file = "bpn-effects-3", cuts = { { 157.31, 159.73 } }, most = 1, weight = 9 },
	["library.devil"] = { file = "bpn-effects-3", cuts = { { 159.85, 165.27 } }, most = 1, weight = 10, tune = true },
	["library.drop"] = { file = "bpn-effects-3", cuts = { { 165.39, 166.31 } }, most = 1, weight = 6 },
	["library.stamp"] = { file = "bpn-effects-3", cuts = { { 168.21, 168.73 } }, most = 2, weight = 6 },
	["old.loot.drop"] = { file = "bpn-effects-3", cuts = { { 1, 1.44 }, { 1.56, 2 }, { 2.12, 2.56 }, { 2.68, 3.12 } }, most = 4, gap = 0.04 },
	["old.loot.fine"] = { file = "bpn-effects-3", cuts = { { 3.24, 4.56 } }, most = 2, weight = 3 },
	["old.loot.best"] = { file = "bpn-effects-3", cuts = { { 4.68, 7.3 } }, most = 1, weight = 7 },
	["old.loot.take"] = { file = "bpn-effects-3", cuts = { { 7.42, 7.7 }, { 7.82, 8.1 }, { 8.22, 8.5 } }, most = 3, gap = 0.035, climb = true },
	["old.bag.full"] = { file = "bpn-effects-3", cuts = { { 8.62, 9.49 } }, most = 1, gap = 2.5, weight = 3 },
	["old.sell.one"] = { file = "bpn-effects-3", cuts = { { 11.45, 11.91 }, { 12.03, 12.49 } }, most = 3, gap = 0.04, climb = true },
	["old.sell.all"] = { file = "bpn-effects-3", cuts = { { 12.61, 14.53 } }, most = 1, weight = 4 },
	["old.forge.F"] = { file = "bpn-effects-3", cuts = { { 21.6, 22.37 } }, most = 2 },
	["old.forge.E"] = { file = "bpn-effects-3", cuts = { { 22.49, 23.36 } }, most = 2 },
	["old.forge.D"] = { file = "bpn-effects-3", cuts = { { 23.48, 24.5 } }, most = 2 },
	["old.forge.C"] = { file = "bpn-effects-3", cuts = { { 24.62, 25.89 } }, most = 1, weight = 2 },
	["old.forge.B"] = { file = "bpn-effects-3", cuts = { { 26.01, 27.73 } }, most = 1, weight = 3 },
	["old.forge.A"] = { file = "bpn-effects-3", cuts = { { 27.85, 30.17 } }, most = 1, weight = 5 },
	["old.forge.SS"] = { file = "bpn-effects-3", cuts = { { 33.73, 38.45 } }, most = 1, weight = 9 },
	["old.forge.star"] = { file = "bpn-effects-3", cuts = { { 44.91, 46.33 } }, most = 1, weight = 4 },
	["old.forge.power"] = { file = "bpn-effects-3", cuts = { { 46.45, 47.67 } }, most = 2, weight = 3, climb = true },
	["old.skill.up"] = { file = "bpn-effects-3", cuts = { { 47.79, 48.91 } }, most = 2, weight = 3 },
	["old.luck.up"] = { file = "bpn-effects-3", cuts = { { 49.03, 50.2 } }, most = 1, weight = 2 },
	["old.luck.ultra"] = { file = "bpn-effects-3", cuts = { { 50.32, 53.34 } }, most = 1, weight = 7 },
	["old.train.gain"] = { file = "bpn-effects-3", cuts = { { 57.86, 58.12 }, { 58.24, 58.5 } }, most = 2, gap = 0.06, climb = true },
	["old.train.best"] = { file = "bpn-effects-3", cuts = { { 58.62, 60.14 } }, most = 1, weight = 4 },
	["old.run.home"] = { file = "bpn-effects-3", cuts = { { 71.84, 74.16 } }, most = 1, weight = 5 },
	["old.bonus.up"] = { file = "bpn-effects-3", cuts = { { 80.16, 80.78 } }, most = 1, weight = 2 },
	["old.emberhound.cry"] = { file = "bpn-effects-3", cuts = { { 80.9, 81.72 }, { 81.84, 82.66 } }, most = 2, gap = 0.3 },
	["old.emberhound.roar"] = { file = "bpn-effects-3", cuts = { { 82.78, 84.9 } }, most = 1, weight = 6 },
	["old.emberhound.growl"] = { file = "bpn-effects-3", cuts = { { 85.02, 86.14 }, { 86.26, 87.38 } }, most = 1, gap = 0.6 },
	["old.emberhound.run"] = { file = "bpn-effects-3", cuts = { { 87.5, 88.18 }, { 88.3, 88.98 } }, most = 2 },
	["old.emberhound.bark"] = { file = "bpn-effects-3", cuts = { { 90.84, 91.48 }, { 91.6, 92.24 }, { 92.36, 93 } }, most = 3, gap = 0.05, weight = 3 },
	["old.library.chain"] = { file = "bpn-effects-3", cuts = { { 166.43, 167.2 }, { 167.32, 168.09 } }, most = 3, weight = 6 },
	["ground.glass"] = { file = "bpn-effects-3", cuts = { { 133.56, 137.56 } }, pitch = 1.3, volume = 0.9, most = 1, long = true }, -- pieces of frost.hush
	["ground.paper"] = { file = "bpn-effects-3", cuts = { { 124.88, 128.88 } }, pitch = 1.35, volume = 0.6, most = 1, long = true }, -- pieces of fire.crackle
	["race.wind"] = { file = "bpn-effects-3", cuts = { { 142.24, 146.24 } }, most = 2, long = true, weight = 2, pitch = 1.1, volume = 1.1 }, -- pieces of wind.long
	["boss.rage"] = { file = "bpn-effects-3", cuts = { { 121.6, 123.82 } }, pitch = 0.8, volume = 0.95, most = 1, gap = 0.5, weight = 8, also = { { at = 0, name = "any.boom.big", pitch = 0.8, volume = 0.9 } } }, -- pieces of overlord.wave
	["cinderhound.bite"] = { file = "bpn-effects-3", cuts = { { 89.1, 89.56 }, { 89.68, 90.14 }, { 90.26, 90.72 } }, most = 3, pitch = 1.26, volume = 0.9 }, -- pieces of emberhound.bite
	["cinderhound.leap"] = { file = "bpn-effects-3", cuts = { { 93.96, 94.78 } }, most = 1, weight = 3, pitch = 1.26, volume = 0.9 }, -- pieces of emberhound.leap
	["cinderhound.flare"] = { file = "bpn-effects-3", cuts = { { 93.12, 93.84 } }, most = 1, weight = 2, pitch = 1.26, volume = 0.9 }, -- pieces of emberhound.flare
	["archdrake.breath"] = { file = "bpn-effects-3", cuts = { { 104.64, 105.66 } }, most = 1, weight = 4, pitch = 0.9 }, -- pieces of overlord.breath
	["colossus.rumble"] = { file = "bpn-effects-3", cuts = { { 112.68, 114.2 } }, most = 1, weight = 5, pitch = 0.84, volume = 1.05 }, -- pieces of overlord.rumble
	["old.deadweight.claw"] = { file = "bpn-effects-3", cuts = { { 102.16, 103.28 }, { 103.4, 104.52 } }, most = 2, weight = 4, pitch = 0.8 }, -- pieces of overlord.claw
	["old.deadweight.pull"] = { file = "bpn-effects-3", cuts = { { 112.68, 114.2 } }, most = 1, weight = 5, pitch = 0.75 }, -- pieces of overlord.rumble
	["old.deadweight.crush"] = { file = "bpn-effects-3", cuts = { { 107.02, 108.74 } }, most = 1, weight = 6, pitch = 0.75 }, -- pieces of overlord.slam
	["old.deadweight.shut"] = { file = "bpn-effects-3", cuts = { { 153.25, 153.87 }, { 153.99, 154.61 } }, most = 2, weight = 5, pitch = 0.7 }, -- pieces of library.grip
	["old.deadweight.burst"] = { file = "bpn-effects-3", cuts = { { 114.32, 118.34 } }, most = 2, weight = 10, pitch = 0.85 }, -- pieces of overlord.boom
	["old.halfpast.tick"] = { file = "bpn-effects-3", cuts = { { 68.28, 68.5 }, { 68.62, 68.84 } }, most = 1, weight = 2 }, -- pieces of clock.tick
	["old.halfpast.tock"] = { file = "bpn-effects-3", cuts = { { 68.28, 68.5 }, { 68.62, 68.84 } }, most = 1, weight = 2, pitch = 0.8 }, -- pieces of clock.tick
	["old.strikethrough.line"] = { file = "bpn-effects-3", cuts = { { 118.46, 121.48 } }, most = 1, weight = 9, pitch = 0.95 }, -- pieces of overlord.blast
	["old.snuffwick.dark"] = { file = "bpn-effects-3", cuts = { { 146.48, 148.1 } }, most = 1, weight = 6, pitch = 0.8 }, -- pieces of library.dark
	["old.snuffwick.ember"] = { file = "bpn-effects-3", cuts = { { 149.34, 150.26 } }, most = 1, weight = 6, pitch = 0.9 }, -- pieces of library.heart
	["old.blockquote.press"] = { file = "bpn-effects-3", cuts = { { 151.52, 152.04 } }, most = 1, weight = 5, pitch = 0.7 }, -- pieces of library.crush
	["old.proofglare.caught"] = { file = "bpn-effects-3", cuts = { { 150.38, 151.4 } }, most = 2, weight = 4 }, -- pieces of library.eyes
	["old.lastword.rip"] = { file = "bpn-effects-3", cuts = { { 154.73, 156.05 } }, most = 1, weight = 7, pitch = 0.9 }, -- pieces of library.rip
	["old.lastword.letters"] = { file = "bpn-effects-3", cuts = { { 123.94, 124.66 } }, most = 1, weight = 4, pitch = 0.8 }, -- pieces of overlord.write
	["old.lastword.stamp"] = { file = "bpn-effects-3", cuts = { { 157.31, 159.73 } }, most = 1, weight = 9, pitch = 0.8 }, -- pieces of library.slam
}
local effects4: Rows = {
	["porthole.roll"] = { file = "bpn-effects-4", cuts = { { 1, 2.52 }, { 2.64, 4.16 } }, most = 1, weight = 3, spare = "any.roll" },
	["porthole.clonk"] = { file = "bpn-effects-4", cuts = { { 4.28, 5.1 }, { 5.22, 6.04 }, { 6.16, 6.98 } }, most = 2, weight = 3, spare = "any.clang" },
	["porthole.slap"] = { file = "bpn-effects-4", cuts = { { 7.1, 7.92 }, { 8.04, 8.86 }, { 8.98, 9.8 } }, most = 2, weight = 4, spare = "water.slam" },
	["porthole.whirl"] = { file = "bpn-effects-4", cuts = { { 9.92, 12.14 } }, most = 1, weight = 4, spare = "water.wave" },
	["porthole.pull"] = { file = "bpn-effects-4", cuts = { { 12.26, 13.03 }, { 13.15, 13.92 } }, most = 2, weight = 2, spare = "any.breath" },
	["porthole.spout"] = { file = "bpn-effects-4", cuts = { { 14.04, 15.66 } }, most = 2, weight = 5, spare = "water.slam" },
	["porthole.lid"] = { file = "bpn-effects-4", cuts = { { 15.78, 18.2 } }, most = 1, weight = 7, spare = "any.boom.big" },
	["porthole.gong"] = { file = "bpn-effects-4", cuts = { { 18.32, 22.54 } }, most = 1, weight = 8, spare = "any.bell.big" },
	["porthole.burst"] = { file = "bpn-effects-4", cuts = { { 22.66, 25.48 } }, most = 1, weight = 8, spare = "water.burst" },
	["porthole.tide"] = { file = "bpn-effects-4", cuts = { { 25.6, 28.22 } }, most = 1, weight = 5, spare = "water.wave" },
	["hit.burn"] = { file = "bpn-effects-4", cuts = { { 28.34, 28.78 }, { 28.9, 29.34 }, { 29.46, 29.9 } }, most = 2, gap = 0.08, spare = "any.snuff" },
	["world.dolour"] = { file = "bpn-effects-4", cuts = { { 30.02, 38.54 } }, most = 1, weight = 2, reach = 5, spare = "any.bell.big" },
	["seal.hum"] = { file = "bpn-effects-4", cuts = { { 38.774, 42.7195 } }, most = 1, long = true },
	["any.tighten"] = { file = "bpn-effects-4", cuts = { { 43, 43.97 }, { 44.09, 45.06 } }, most = 2, weight = 2, spare = "any.twang" },
	["any.stab"] = { file = "bpn-effects-4", cuts = { { 45.18, 45.82 }, { 45.94, 46.58 }, { 46.7, 47.34 }, { 47.46, 48.1 } }, most = 5, weight = 3, spare = "any.stick" },
	["storm.rain"] = { file = "bpn-effects-4", cuts = { { 48.22, 51.64 } }, most = 1, weight = 6, spare = "water.wave" },
	["any.arrow"] = { file = "bpn-effects-4", cuts = { { 51.76, 52.73 }, { 52.85, 53.82 }, { 53.94, 54.91 } }, most = 4, weight = 3, spare = "any.stick" },
	["any.lock"] = { file = "bpn-effects-4", cuts = { { 55.03, 55.65 }, { 55.77, 56.39 } }, most = 2, weight = 2, spare = "any.clang" },
	["any.wheel"] = { file = "bpn-effects-4", cuts = { { 56.51, 58.43 }, { 58.55, 60.47 } }, most = 2, weight = 3, spare = "any.swing" },
	["frost.skate"] = { file = "bpn-effects-4", cuts = { { 60.59, 61.76 }, { 61.88, 63.05 }, { 63.17, 64.34 } }, most = 2, weight = 2, spare = "any.slide" },
	["frost.spray"] = { file = "bpn-effects-4", cuts = { { 64.46, 65.43 }, { 65.55, 66.52 }, { 66.64, 67.61 } }, most = 3, weight = 2, spare = "frost.crack" },
	["frost.aurora"] = { file = "bpn-effects-4", cuts = { { 67.73, 70.05 }, { 70.17, 72.49 } }, most = 2, weight = 3, spare = "glass.cast" },
	["frost.slam"] = { file = "bpn-effects-4", cuts = { { 72.61, 74.33 }, { 74.45, 76.17 } }, most = 2, weight = 6, spare = "earth.burst" },
	["frost.pane"] = { file = "bpn-effects-4", cuts = { { 76.29, 77.61 }, { 77.73, 79.05 }, { 79.17, 80.49 } }, most = 4, weight = 4, spare = "glass.break" },
	["frost.shatter"] = { file = "bpn-effects-4", cuts = { { 80.61, 83.63 } }, most = 1, weight = 8, spare = "glass.burst" },
	["frost.deep"] = { file = "bpn-effects-4", cuts = { { 83.75, 86.67 } }, most = 1, weight = 6, spare = "frost.grow" },
	["any.lunge"] = { file = "bpn-effects-4", cuts = { { 86.79, 87.31 }, { 87.43, 87.95 }, { 88.07, 88.59 } }, most = 3, weight = 2, spare = "paper.cut" },
	["me.cloth"] = { file = "bpn-effects-4", cuts = { { 88.71, 89.07 }, { 89.19, 89.55 }, { 89.67, 90.03 }, { 90.15, 90.51 }, { 90.63, 90.99 }, { 91.11, 91.47 } }, most = 2 },
	["me.cape"] = { file = "bpn-effects-4", cuts = { { 91.59, 92.23 }, { 92.35, 92.99 }, { 93.11, 93.75 } }, most = 2, spare = "life.flag" },
	["beelzebub.cry"] = { file = "bpn-effects-4", cuts = { { 93.87, 95.59 }, { 95.71, 97.43 } }, most = 1, weight = 4 },
	["beelzebub.roar"] = { file = "bpn-effects-4", cuts = { { 97.55, 100.77 } }, most = 1, weight = 9 },
	["beelzebub.growl"] = { file = "bpn-effects-4", cuts = { { 100.89, 102.11 }, { 102.23, 103.45 } }, most = 1, gap = 0.6 },
	["beelzebub.swarm"] = { file = "bpn-effects-4", cuts = { { 103.57, 106.79 } }, most = 2, weight = 4 },
	["beelzebub.buzz"] = { file = "bpn-effects-4", cuts = { { 106.91, 107.55 }, { 107.67, 108.31 }, { 108.43, 109.07 }, { 109.19, 109.83 } }, most = 5 },
	["beelzebub.rot"] = { file = "bpn-effects-4", cuts = { { 109.95, 111.67 }, { 111.79, 113.51 } }, most = 2, weight = 3 },
	["beelzebub.wings"] = { file = "bpn-effects-4", cuts = { { 113.63, 115.15 } }, most = 1, weight = 4 },
	["beelzebub.burst"] = { file = "bpn-effects-4", cuts = { { 115.27, 118.19 } }, most = 1, weight = 8 },
	["naberius.cry"] = { file = "bpn-effects-4", cuts = { { 118.31, 119.63 }, { 119.75, 121.07 } }, most = 1, weight = 3 },
	["naberius.roar"] = { file = "bpn-effects-4", cuts = { { 121.19, 124.21 } }, most = 1, weight = 8 },
	["naberius.growl"] = { file = "bpn-effects-4", cuts = { { 124.33, 125.55 }, { 125.67, 126.89 } }, most = 1, gap = 0.6 },
	["naberius.bark"] = { file = "bpn-effects-4", cuts = { { 127.01, 128.03 }, { 128.15, 129.17 } }, most = 2, weight = 4 },
	["naberius.bite"] = { file = "bpn-effects-4", cuts = { { 129.29, 129.93 }, { 130.05, 130.69 }, { 130.81, 131.45 } }, most = 3, weight = 3 },
	["naberius.howl"] = { file = "bpn-effects-4", cuts = { { 131.57, 134.69 } }, most = 1, weight = 5 },
	["adramelech.cry"] = { file = "bpn-effects-4", cuts = { { 134.81, 136.63 }, { 136.75, 138.57 } }, most = 1, weight = 4 },
	["adramelech.roar"] = { file = "bpn-effects-4", cuts = { { 138.69, 142.01 } }, most = 1, weight = 9 },
	["adramelech.growl"] = { file = "bpn-effects-4", cuts = { { 142.13, 143.35 }, { 143.47, 144.69 } }, most = 1, gap = 0.6 },
	["adramelech.fan"] = { file = "bpn-effects-4", cuts = { { 144.81, 146.53 }, { 146.65, 148.37 } }, most = 1, weight = 4 },
	["adramelech.blade"] = { file = "bpn-effects-4", cuts = { { 148.49, 149.26 }, { 149.38, 150.15 }, { 150.27, 151.04 }, { 151.16, 151.93 } }, most = 4, weight = 3 },
	["adramelech.sun"] = { file = "bpn-effects-4", cuts = { { 152.05, 155.27 } }, most = 1, weight = 5 },
	["adramelech.flare"] = { file = "bpn-effects-4", cuts = { { 155.39, 158.61 } }, most = 1, weight = 9 },
	["lilith.cry"] = { file = "bpn-effects-4", cuts = { { 158.73, 160.75 }, { 160.87, 162.89 } }, most = 1, weight = 3 },
	["lilith.roar"] = { file = "bpn-effects-4", cuts = { { 163.01, 166.03 } }, most = 1, weight = 8 },
	["lilith.growl"] = { file = "bpn-effects-4", cuts = { { 166.15, 167.37 }, { 167.49, 168.71 } }, most = 1, gap = 0.6 },
	["lilith.hoot"] = { file = "bpn-effects-4", cuts = { { 168.83, 170.15 }, { 170.27, 171.59 } }, most = 2, weight = 2 },
	["lilith.feathers"] = { file = "bpn-effects-4", cuts = { { 171.71, 174.03 }, { 174.15, 176.47 } }, most = 2, weight = 3 },
	["lilith.night"] = { file = "bpn-effects-4", cuts = { { 176.59, 179.41 } }, most = 1, weight = 6 },
	["lilith.wings"] = { file = "bpn-effects-4", cuts = { { 179.53, 180.95 }, { 181.07, 182.49 } }, most = 2, weight = 3 },
	["lilith.claw"] = { file = "bpn-effects-4", cuts = { { 182.61, 183.53 }, { 183.65, 184.57 } }, most = 2, weight = 3 },
	["astaroth.cry"] = { file = "bpn-effects-4", cuts = { { 184.69, 186.31 }, { 186.43, 188.05 } }, most = 1, weight = 3 },
	["astaroth.roar"] = { file = "bpn-effects-4", cuts = { { 188.17, 191.19 } }, most = 1, weight = 8 },
	["astaroth.growl"] = { file = "bpn-effects-4", cuts = { { 191.31, 192.53 }, { 192.65, 193.87 } }, most = 1, gap = 0.6 },
	["astaroth.hiss"] = { file = "bpn-effects-4", cuts = { { 193.99, 195.21 }, { 195.33, 196.55 }, { 196.67, 197.89 } }, most = 3 },
	["astaroth.strike"] = { file = "bpn-effects-4", cuts = { { 198.01, 198.65 }, { 198.77, 199.41 }, { 199.53, 200.17 } }, most = 4, weight = 3 },
	["astaroth.venom"] = { file = "bpn-effects-4", cuts = { { 200.29, 201.81 }, { 201.93, 203.45 } }, most = 2, weight = 3 },
	["astaroth.coil"] = { file = "bpn-effects-4", cuts = { { 203.57, 205.29 }, { 205.41, 207.13 } }, most = 2, weight = 2 },
	["astaroth.nest"] = { file = "bpn-effects-4", cuts = { { 207.25, 210.07 } }, most = 1, weight = 5 },
	["naamah.cry"] = { file = "bpn-effects-4", cuts = { { 210.19, 212.51 }, { 212.63, 214.95 } }, most = 1, weight = 3 },
	["naamah.roar"] = { file = "bpn-effects-4", cuts = { { 215.07, 217.99 } }, most = 1, weight = 8 },
	["naamah.growl"] = { file = "bpn-effects-4", cuts = { { 218.11, 219.43 }, { 219.55, 220.87 } }, most = 1, gap = 0.6 },
	["naamah.harp"] = { file = "bpn-effects-4", cuts = { { 220.99, 222.81 }, { 222.93, 224.75 } }, most = 2, weight = 3 },
	["naamah.string"] = { file = "bpn-effects-4", cuts = { { 224.87, 225.89 }, { 226.01, 227.03 }, { 227.15, 228.17 }, { 228.29, 229.31 } }, most = 4, weight = 3 },
	["naamah.wail"] = { file = "bpn-effects-4", cuts = { { 229.43, 232.75 } }, most = 1, weight = 5 },
	["naamah.chord"] = { file = "bpn-effects-4", cuts = { { 232.87, 235.49 }, { 235.61, 238.23 } }, most = 2, weight = 6 },
	["andras.cry"] = { file = "bpn-effects-4", cuts = { { 238.35, 240.07 }, { 240.19, 241.91 } }, most = 1, weight = 3 },
	["andras.roar"] = { file = "bpn-effects-4", cuts = { { 242.03, 245.05 } }, most = 1, weight = 8 },
	["andras.growl"] = { file = "bpn-effects-4", cuts = { { 245.17, 246.39 }, { 246.51, 247.73 } }, most = 1, gap = 0.6 },
	["andras.howl"] = { file = "bpn-effects-4", cuts = { { 247.85, 250.77 } }, most = 1, weight = 5 },
	["andras.gallop"] = { file = "bpn-effects-4", cuts = { { 250.89, 253.01 } }, most = 1, weight = 3 },
	["andras.blade"] = { file = "bpn-effects-4", cuts = { { 253.13, 254.1 }, { 254.22, 255.19 }, { 255.31, 256.28 } }, most = 3, weight = 4 },
	["andras.blades"] = { file = "bpn-effects-4", cuts = { { 256.4, 258.22 } }, most = 1, weight = 5 },
	["mammon.cry"] = { file = "bpn-effects-4", cuts = { { 258.34, 260.26 }, { 260.38, 262.3 } }, most = 1, weight = 4 },
	["mammon.roar"] = { file = "bpn-effects-4", cuts = { { 262.42, 265.44 } }, most = 1, weight = 8 },
	["mammon.growl"] = { file = "bpn-effects-4", cuts = { { 265.56, 266.78 }, { 266.9, 268.12 } }, most = 1, gap = 0.6 },
	["mammon.coins"] = { file = "bpn-effects-4", cuts = { { 268.24, 271.06 } }, most = 1, weight = 5 },
	["mammon.coin"] = { file = "bpn-effects-4", cuts = { { 271.18, 272.8 }, { 272.92, 274.54 } }, most = 2, weight = 5 },
	["mammon.melt"] = { file = "bpn-effects-4", cuts = { { 274.66, 277.08 } }, most = 1, weight = 4 },
	["mammon.gold"] = { file = "bpn-effects-4", cuts = { { 277.2, 280.82 } }, most = 1, weight = 8 },
	["imp.cry"] = { file = "bpn-effects-4", cuts = { { 280.94, 281.91 }, { 282.03, 283 }, { 283.12, 284.09 } }, most = 2, gap = 0.2 },
	["imp.roar"] = { file = "bpn-effects-4", cuts = { { 284.21, 285.73 } }, most = 1, weight = 4 },
	["imp.growl"] = { file = "bpn-effects-4", cuts = { { 285.85, 286.67 }, { 286.79, 287.61 } }, most = 1, gap = 0.5 },
	["imp.dart"] = { file = "bpn-effects-4", cuts = { { 287.73, 288.25 }, { 288.37, 288.89 }, { 289.01, 289.53 } }, most = 4 },
	["imp.spit"] = { file = "bpn-effects-4", cuts = { { 289.65, 290.37 }, { 290.49, 291.21 } }, most = 3, weight = 2 },
	["gargoyle.cry"] = { file = "bpn-effects-4", cuts = { { 291.33, 292.75 }, { 292.87, 294.29 } }, most = 1, weight = 3 },
	["gargoyle.roar"] = { file = "bpn-effects-4", cuts = { { 294.41, 296.83 } }, most = 1, weight = 6 },
	["gargoyle.growl"] = { file = "bpn-effects-4", cuts = { { 296.95, 298.07 }, { 298.19, 299.31 } }, most = 1, gap = 0.6 },
	["gargoyle.wake"] = { file = "bpn-effects-4", cuts = { { 299.43, 301.65 } }, most = 1, weight = 5 },
	["devil.doom"] = { file = "bpn-effects-4", cuts = { { 301.77, 304.59 }, { 304.71, 307.53 } }, most = 1, weight = 8 },
	["devil.choir"] = { file = "bpn-effects-4", cuts = { { 307.65, 311.67 } }, most = 1, weight = 6 },
	["devil.plate"] = { file = "bpn-effects-4", cuts = { { 311.79, 312.51 }, { 312.63, 313.35 }, { 313.47, 314.19 }, { 314.31, 315.03 }, { 315.15, 315.87 } }, most = 5, weight = 3 },
	["devil.wings"] = { file = "bpn-effects-4", cuts = { { 315.99, 317.61 }, { 317.73, 319.35 } }, most = 2, weight = 4 },
	["devil.wingbeat"] = { file = "bpn-effects-4", cuts = { { 319.47, 320.19 }, { 320.31, 321.03 }, { 321.15, 321.87 } }, most = 2, weight = 2 },
	["devil.step"] = { file = "bpn-effects-4", cuts = { { 321.99, 322.61 }, { 322.73, 323.35 }, { 323.47, 324.09 }, { 324.21, 324.83 } }, most = 3, gap = 0.05 },
	["bond.marks"] = { file = "bpn-effects-4", cuts = { { 324.95, 326.77 } }, most = 1, weight = 5 },
	["bond.wings"] = { file = "bpn-effects-4", cuts = { { 326.89, 329.11 } }, most = 1, weight = 6 },
	["bond.armour"] = { file = "bpn-effects-4", cuts = { { 329.23, 331.65 } }, most = 1, weight = 6 },
	["bond.full"] = { file = "bpn-effects-4", cuts = { { 331.77, 336.79 } }, most = 1, weight = 10 },
	["devil.turn"] = { file = "bpn-effects-4", cuts = { { 336.91, 338.53 } }, most = 1, weight = 8 },
	["devil.risen"] = { file = "bpn-effects-4", cuts = { { 338.65, 342.87 } }, most = 1, weight = 10 },
	["devil.back"] = { file = "bpn-effects-4", cuts = { { 342.99, 345.21 } }, most = 1, weight = 4 },
	["devil.aura"] = { file = "bpn-effects-4", cuts = { { 345.4427, 349.3524 } }, most = 1, long = true },
	["overlord.kid"] = { file = "bpn-effects-4", cuts = { { 349.67, 351.09 }, { 351.21, 352.63 } }, most = 1, gap = 2 },
	["beelzebub.kid"] = { file = "bpn-effects-4", cuts = { { 352.75, 354.17 }, { 354.29, 355.71 } }, most = 1, gap = 2 },
	["naberius.kid"] = { file = "bpn-effects-4", cuts = { { 355.83, 357.25 }, { 357.37, 358.79 } }, most = 1, gap = 2 },
	["adramelech.kid"] = { file = "bpn-effects-4", cuts = { { 358.91, 360.33 }, { 360.45, 361.87 } }, most = 1, gap = 2 },
	["lilith.kid"] = { file = "bpn-effects-4", cuts = { { 361.99, 363.41 }, { 363.53, 364.95 } }, most = 1, gap = 2 },
	["astaroth.kid"] = { file = "bpn-effects-4", cuts = { { 365.07, 366.49 }, { 366.61, 368.03 } }, most = 1, gap = 2 },
	["naamah.kid"] = { file = "bpn-effects-4", cuts = { { 368.15, 369.57 }, { 369.69, 371.11 } }, most = 1, gap = 2 },
	["andras.kid"] = { file = "bpn-effects-4", cuts = { { 371.23, 372.65 }, { 372.77, 374.19 } }, most = 1, gap = 2 },
	["mammon.kid"] = { file = "bpn-effects-4", cuts = { { 374.31, 375.73 }, { 375.85, 377.27 } }, most = 1, gap = 2 },
	["imp.kid"] = { file = "bpn-effects-4", cuts = { { 377.39, 378.81 }, { 378.93, 380.35 } }, most = 1, gap = 2 },
	["gargoyle.kid"] = { file = "bpn-effects-4", cuts = { { 380.47, 381.89 }, { 382.01, 383.43 } }, most = 1, gap = 2 },
	["blot.chirp"] = { file = "bpn-effects-4", cuts = { { 377.39, 378.81 }, { 378.93, 380.35 } }, pitch = 1.6, volume = 1.1, most = 1, gap = 1.2 }, -- pieces of imp.kid
	["blot.jump"] = { file = "bpn-effects-4", cuts = { { 287.73, 288.25 }, { 288.37, 288.89 }, { 289.01, 289.53 } }, pitch = 1.4, volume = 0.5, most = 2, gap = 0.099 }, -- pieces of imp.dart
	["ground.sound"] = { file = "bpn-effects-4", cuts = { { 38.774, 42.7195 } }, pitch = 0.75, volume = 1.1, most = 1, long = true }, -- pieces of seal.hum
	["aura.hum"] = { file = "bpn-effects-4", cuts = { { 38.774, 42.7195 } }, pitch = 0.5, volume = 2.1, most = 1, long = true, tune = true }, -- pieces of seal.hum
	["boss.break"] = { file = "bpn-effects-4", cuts = { { 301.77, 304.59 }, { 304.71, 307.53 } }, pitch = 1.3, volume = 0.75, most = 1, gap = 0.5, weight = 7 }, -- pieces of devil.doom
	["barrier.strain"] = { file = "bpn-effects-4", cuts = { { 43, 43.97 }, { 44.09, 45.06 } }, pitch = 1, volume = 1.1, most = 1, gap = 0.4, weight = 2 }, -- pieces of any.tighten
	["stroll.step"] = { file = "bpn-effects-4", cuts = { { 321.99, 322.61 }, { 322.73, 323.35 }, { 323.47, 324.09 }, { 324.21, 324.83 } }, pitch = 0.94, volume = 0.6, most = 2, gap = 0.1 }, -- pieces of devil.step
	["stroll.hum"] = { file = "bpn-effects-4", cuts = { { 38.774, 42.7195 } }, pitch = 0.5, volume = 1, most = 1, long = true, tune = true }, -- pieces of seal.hum
	["blow.stab"] = { file = "bpn-effects-4", cuts = { { 45.25, 45.82 }, { 46.01, 46.58 }, { 46.77, 47.34 }, { 47.53, 48.1 } }, pitch = 1, volume = 1, most = 5, weight = 2 }, -- pieces of any.stab
	["kiteDuke.tighten"] = { file = "bpn-effects-4", cuts = { { 43.25, 43.97 }, { 44.34, 45.06 } }, pitch = 1, volume = 1.1, most = 2, weight = 2 }, -- pieces of any.tighten
	["rimeSkater.gust"] = { file = "bpn-effects-4", cuts = { { 64.49, 65.43 }, { 65.58, 66.52 }, { 66.67, 67.61 } }, pitch = 0.85, volume = 1.7, most = 3, weight = 4, also = { { at = 0, name = "blow.wind", pitch = 1.3, volume = 1 } } }, -- pieces of frost.spray
	["rimeSkater.icebreak"] = { file = "bpn-effects-4", cuts = { { 72.61, 74.33 }, { 74.45, 76.17 } }, pitch = 0.85, volume = 1.1, most = 2, weight = 8, also = { { at = 0, name = "frost.shatter", pitch = 1.15, volume = 0.6 } } }, -- pieces of frost.slam
	["ladyFrostpane.gust"] = { file = "bpn-effects-4", cuts = { { 64.49, 65.43 }, { 65.58, 66.52 }, { 66.67, 67.61 } }, pitch = 0.75, volume = 1.8, most = 3, weight = 4, also = { { at = 0, name = "blow.wind", pitch = 1.1, volume = 1.1 } } }, -- pieces of frost.spray
	["ladyFrostpane.icebreak"] = { file = "bpn-effects-4", cuts = { { 80.61, 83.63 } }, pitch = 0.95, volume = 1, most = 4, weight = 8, gap = 0.3, also = { { at = 0, name = "blow.slam", pitch = 0.85, volume = 0.9 } } }, -- pieces of frost.shatter
	["ladyFrostpane.deepfreeze"] = { file = "bpn-effects-4", cuts = { { 83.75, 86.67 } }, pitch = 1.013, volume = 1.15, most = 1, weight = 8, also = { { at = 2.3, name = "frost.burst", pitch = 0.85, volume = 1 }, { at = 2.3, name = "any.boom.big", pitch = 0.8, volume = 1 } } }, -- pieces of frost.deep
	["cinderhound.gallop"] = { file = "bpn-effects-4", cuts = { { 250.89, 253.01 } }, most = 1, weight = 3, pitch = 1.26, volume = 0.9 }, -- pieces of andras.gallop
	["cinderhound.howl"] = { file = "bpn-effects-4", cuts = { { 247.85, 250.77 } }, most = 1, weight = 5, pitch = 1.26, volume = 0.9 }, -- pieces of andras.howl
	["ashimp.cry"] = { file = "bpn-effects-4", cuts = { { 280.94, 281.91 }, { 282.03, 283 }, { 283.12, 284.09 } }, most = 2, gap = 0.2, pitch = 1.14, volume = 0.9 }, -- pieces of imp.cry
	["ashimp.roar"] = { file = "bpn-effects-4", cuts = { { 284.21, 285.73 } }, most = 1, weight = 4, pitch = 1.14, volume = 0.9 }, -- pieces of imp.roar
	["ashimp.growl"] = { file = "bpn-effects-4", cuts = { { 285.85, 286.67 }, { 286.79, 287.61 } }, most = 1, gap = 0.5, pitch = 1.14, volume = 0.9 }, -- pieces of imp.growl
	["ashimp.dart"] = { file = "bpn-effects-4", cuts = { { 287.73, 288.25 }, { 288.37, 288.89 }, { 289.01, 289.53 } }, most = 4, pitch = 1.14, volume = 0.9 }, -- pieces of imp.dart
	["ashimp.spit"] = { file = "bpn-effects-4", cuts = { { 289.65, 290.37 }, { 290.49, 291.21 } }, most = 3, weight = 2, pitch = 1.14, volume = 0.9 }, -- pieces of imp.spit
	["ashimp.laugh"] = { file = "bpn-effects-4", cuts = { { 280.94, 281.91 }, { 282.03, 283 }, { 283.12, 284.09 } }, most = 2, gap = 0.2, pitch = 1.14, volume = 0.9 }, -- pieces of imp.cry
	["ashimp.scratch"] = { file = "bpn-effects-4", cuts = { { 287.73, 288.25 }, { 288.37, 288.89 }, { 289.01, 289.53 } }, most = 4, pitch = 1.14, volume = 0.9 }, -- pieces of imp.dart
	["ashimp.sneeze"] = { file = "bpn-effects-4", cuts = { { 289.65, 290.37 }, { 290.49, 291.21 } }, most = 3, weight = 2, pitch = 1.14, volume = 0.9 }, -- pieces of imp.spit
	["ashimp.chatter"] = { file = "bpn-effects-4", cuts = { { 377.39, 378.81 }, { 378.93, 380.35 } }, most = 1, gap = 2, pitch = 1.14, volume = 0.9 }, -- pieces of imp.kid
	["bonecrawler.cry"] = { file = "bpn-effects-4", cuts = { { 291.33, 292.75 }, { 292.87, 294.29 } }, most = 1, weight = 3, volume = 0.95 }, -- pieces of gargoyle.cry
	["bonecrawler.roar"] = { file = "bpn-effects-4", cuts = { { 294.41, 296.83 } }, most = 1, weight = 6, volume = 0.95 }, -- pieces of gargoyle.roar
	["bonecrawler.growl"] = { file = "bpn-effects-4", cuts = { { 296.95, 298.07 }, { 298.19, 299.31 } }, most = 1, gap = 0.6, volume = 0.95 }, -- pieces of gargoyle.growl
	["bonecrawler.wake"] = { file = "bpn-effects-4", cuts = { { 299.43, 301.65 } }, most = 1, weight = 5, volume = 0.95 }, -- pieces of gargoyle.wake
	["gloombat.slash"] = { file = "bpn-effects-4", cuts = { { 182.61, 183.53 }, { 183.65, 184.57 } }, most = 2, weight = 3, pitch = 1.24, volume = 0.9 }, -- pieces of lilith.claw
	["gloombat.night"] = { file = "bpn-effects-4", cuts = { { 176.59, 179.41 } }, most = 1, weight = 6, pitch = 1.24, volume = 0.9 }, -- pieces of lilith.night
	["gloombat.dark"] = { file = "bpn-effects-4", cuts = { { 176.59, 179.41 } }, most = 1, weight = 6, pitch = 1.24, volume = 0.9 }, -- pieces of lilith.night
	["hellmaw.cry"] = { file = "bpn-effects-4", cuts = { { 184.69, 186.31 }, { 186.43, 188.05 } }, most = 1, weight = 3, pitch = 0.92 }, -- pieces of astaroth.cry
	["hellmaw.roar"] = { file = "bpn-effects-4", cuts = { { 188.17, 191.19 } }, most = 1, weight = 8, pitch = 0.92 }, -- pieces of astaroth.roar
	["hellmaw.growl"] = { file = "bpn-effects-4", cuts = { { 191.31, 192.53 }, { 192.65, 193.87 } }, most = 1, gap = 0.6, pitch = 0.92 }, -- pieces of astaroth.growl
	["hellmaw.hiss"] = { file = "bpn-effects-4", cuts = { { 193.99, 195.21 }, { 195.33, 196.55 }, { 196.67, 197.89 } }, most = 3, pitch = 0.92 }, -- pieces of astaroth.hiss
	["hellmaw.strike"] = { file = "bpn-effects-4", cuts = { { 198.01, 198.65 }, { 198.77, 199.41 }, { 199.53, 200.17 } }, most = 4, weight = 3, pitch = 0.92 }, -- pieces of astaroth.strike
	["hellmaw.venom"] = { file = "bpn-effects-4", cuts = { { 200.29, 201.81 }, { 201.93, 203.45 } }, most = 2, weight = 3, pitch = 0.92 }, -- pieces of astaroth.venom
	["hellmaw.coil"] = { file = "bpn-effects-4", cuts = { { 203.57, 205.29 }, { 205.41, 207.13 } }, most = 2, weight = 2, pitch = 0.92 }, -- pieces of astaroth.coil
	["hellmaw.nest"] = { file = "bpn-effects-4", cuts = { { 207.25, 210.07 } }, most = 1, weight = 5, pitch = 0.92 }, -- pieces of astaroth.nest
	["hellmaw.bite"] = { file = "bpn-effects-4", cuts = { { 198.01, 198.65 }, { 198.77, 199.41 }, { 199.53, 200.17 } }, most = 4, weight = 3, pitch = 0.92 }, -- pieces of astaroth.strike
	["hellmaw.slither"] = { file = "bpn-effects-4", cuts = { { 203.57, 205.29 }, { 205.41, 207.13 } }, most = 2, weight = 2, pitch = 0.92 }, -- pieces of astaroth.coil
	["veilstalker.cry"] = { file = "bpn-effects-4", cuts = { { 158.73, 160.75 }, { 160.87, 162.89 } }, most = 1, weight = 3, pitch = 0.88 }, -- pieces of lilith.cry
	["veilstalker.roar"] = { file = "bpn-effects-4", cuts = { { 163.01, 166.03 } }, most = 1, weight = 8, pitch = 0.88 }, -- pieces of lilith.roar
	["veilstalker.growl"] = { file = "bpn-effects-4", cuts = { { 166.15, 167.37 }, { 167.49, 168.71 } }, most = 1, gap = 0.6, pitch = 0.88 }, -- pieces of lilith.growl
	["veilstalker.hoot"] = { file = "bpn-effects-4", cuts = { { 168.83, 170.15 }, { 170.27, 171.59 } }, most = 2, weight = 2, pitch = 0.88 }, -- pieces of lilith.hoot
	["veilstalker.night"] = { file = "bpn-effects-4", cuts = { { 176.59, 179.41 } }, most = 1, weight = 6, pitch = 0.88 }, -- pieces of lilith.night
	["veilstalker.claw"] = { file = "bpn-effects-4", cuts = { { 182.61, 183.53 }, { 183.65, 184.57 } }, most = 2, weight = 3, pitch = 0.88 }, -- pieces of lilith.claw
	["archdrake.cry"] = { file = "bpn-effects-4", cuts = { { 134.81, 136.63 }, { 136.75, 138.57 } }, most = 1, weight = 4, pitch = 0.9 }, -- pieces of adramelech.cry
	["archdrake.roar"] = { file = "bpn-effects-4", cuts = { { 138.69, 142.01 } }, most = 1, weight = 9, pitch = 0.9 }, -- pieces of adramelech.roar
	["archdrake.growl"] = { file = "bpn-effects-4", cuts = { { 142.13, 143.35 }, { 143.47, 144.69 } }, most = 1, gap = 0.6, pitch = 0.9 }, -- pieces of adramelech.growl
	["archdrake.flare"] = { file = "bpn-effects-4", cuts = { { 155.39, 158.61 } }, most = 1, weight = 9, pitch = 0.9 }, -- pieces of adramelech.flare
	["archdrake.fan"] = { file = "bpn-effects-4", cuts = { { 144.81, 146.53 }, { 146.65, 148.37 } }, most = 1, weight = 4, pitch = 0.9 }, -- pieces of adramelech.fan
	["archdrake.sun"] = { file = "bpn-effects-4", cuts = { { 152.05, 155.27 } }, most = 1, weight = 5, pitch = 0.9 }, -- pieces of adramelech.sun
	["archdrake.sky"] = { file = "bpn-effects-4", cuts = { { 152.05, 155.27 } }, most = 1, weight = 5, pitch = 0.9 }, -- pieces of adramelech.sun
	["colossus.cry"] = { file = "bpn-effects-4", cuts = { { 258.34, 260.26 }, { 260.38, 262.3 } }, most = 1, weight = 4, pitch = 0.84, volume = 1.05 }, -- pieces of mammon.cry
	["colossus.roar"] = { file = "bpn-effects-4", cuts = { { 262.42, 265.44 } }, most = 1, weight = 8, pitch = 0.84, volume = 1.05 }, -- pieces of mammon.roar
	["colossus.growl"] = { file = "bpn-effects-4", cuts = { { 265.56, 266.78 }, { 266.9, 268.12 } }, most = 1, gap = 0.6, pitch = 0.84, volume = 1.05 }, -- pieces of mammon.growl
	["colossus.melt"] = { file = "bpn-effects-4", cuts = { { 274.66, 277.08 } }, most = 1, weight = 4, pitch = 0.84, volume = 1.05 }, -- pieces of mammon.melt
	["old.deadweight.kid"] = { file = "bpn-effects-4", cuts = { { 380.47, 381.89 }, { 382.01, 383.43 } }, most = 1, gap = 2 }, -- pieces of gargoyle.kid
	["old.deadweight.cry"] = { file = "bpn-effects-4", cuts = { { 291.33, 292.75 }, { 292.87, 294.29 } }, most = 1, weight = 3, pitch = 0.92 }, -- pieces of gargoyle.cry
	["old.deadweight.growl"] = { file = "bpn-effects-4", cuts = { { 296.95, 298.07 }, { 298.19, 299.31 } }, most = 1, gap = 0.6, pitch = 0.78 }, -- pieces of gargoyle.growl
	["old.deadweight.roar"] = { file = "bpn-effects-4", cuts = { { 294.41, 296.83 } }, most = 1, weight = 6, pitch = 0.72, volume = 1.05 }, -- pieces of gargoyle.roar
	["old.deadweight.hole"] = { file = "bpn-effects-4", cuts = { { 9.92, 12.14 } }, most = 1, weight = 4, spare = "water.wave", pitch = 0.55 }, -- pieces of porthole.whirl
	["old.deadweight.orb"] = { file = "bpn-effects-4", cuts = { { 176.59, 179.41 } }, most = 1, weight = 6, pitch = 0.8, volume = 0.8 }, -- pieces of lilith.night
	["old.deadweight.laugh"] = { file = "bpn-effects-4", cuts = { { 299.43, 301.65 } }, most = 1, weight = 5, pitch = 0.8 }, -- pieces of gargoyle.wake
	["old.deadweight.step"] = { file = "bpn-effects-4", cuts = { { 321.99, 322.61 }, { 322.73, 323.35 }, { 323.47, 324.09 }, { 324.21, 324.83 } }, most = 3, gap = 0.05 }, -- pieces of devil.step
	["old.deadweight.aura"] = { file = "bpn-effects-4", cuts = { { 345.4427, 349.3524 } }, most = 1, long = true, pitch = 0.7 }, -- pieces of devil.aura
	["old.halfpast.kid"] = { file = "bpn-effects-4", cuts = { { 358.91, 360.33 }, { 360.45, 361.87 } }, most = 1, gap = 2, pitch = 1.15 }, -- pieces of adramelech.kid
	["old.halfpast.cry"] = { file = "bpn-effects-4", cuts = { { 134.81, 136.63 }, { 136.75, 138.57 } }, most = 1, weight = 4, pitch = 1.2 }, -- pieces of adramelech.cry
	["old.halfpast.growl"] = { file = "bpn-effects-4", cuts = { { 142.13, 143.35 }, { 143.47, 144.69 } }, most = 1, gap = 0.6, pitch = 1.1 }, -- pieces of adramelech.growl
	["old.halfpast.roar"] = { file = "bpn-effects-4", cuts = { { 138.69, 142.01 } }, most = 1, weight = 9, pitch = 1.12 }, -- pieces of adramelech.roar
	["old.halfpast.hand"] = { file = "bpn-effects-4", cuts = { { 253.13, 254.1 }, { 254.22, 255.19 }, { 255.31, 256.28 } }, most = 3, weight = 4, pitch = 1.2 }, -- pieces of andras.blade
	["old.halfpast.freeze"] = { file = "bpn-effects-4", cuts = { { 76.29, 77.61 }, { 77.73, 79.05 }, { 79.17, 80.49 } }, most = 4, weight = 4, spare = "glass.break", pitch = 0.9 }, -- pieces of frost.pane
	["old.halfpast.stick"] = { file = "bpn-effects-4", cuts = { { 45.18, 45.82 }, { 45.94, 46.58 }, { 46.7, 47.34 }, { 47.46, 48.1 } }, most = 5, weight = 3, spare = "any.stick", pitch = 0.85 }, -- pieces of any.stab
	["old.halfpast.break"] = { file = "bpn-effects-4", cuts = { { 80.61, 83.63 } }, most = 1, weight = 8, spare = "glass.burst", pitch = 0.8 }, -- pieces of frost.shatter
	["old.halfpast.step"] = { file = "bpn-effects-4", cuts = { { 321.99, 322.61 }, { 322.73, 323.35 }, { 323.47, 324.09 }, { 324.21, 324.83 } }, most = 3, gap = 0.05 }, -- pieces of devil.step
	["old.halfpast.aura"] = { file = "bpn-effects-4", cuts = { { 345.4427, 349.3524 } }, most = 1, long = true, pitch = 1.3 }, -- pieces of devil.aura
	["old.strikethrough.kid"] = { file = "bpn-effects-4", cuts = { { 371.23, 372.65 }, { 372.77, 374.19 } }, most = 1, gap = 2 }, -- pieces of andras.kid
	["old.strikethrough.cry"] = { file = "bpn-effects-4", cuts = { { 238.35, 240.07 }, { 240.19, 241.91 } }, most = 1, weight = 3, pitch = 0.95 }, -- pieces of andras.cry
	["old.strikethrough.growl"] = { file = "bpn-effects-4", cuts = { { 245.17, 246.39 }, { 246.51, 247.73 } }, most = 1, gap = 0.6, pitch = 0.92 }, -- pieces of andras.growl
	["old.strikethrough.roar"] = { file = "bpn-effects-4", cuts = { { 242.03, 245.05 } }, most = 1, weight = 8, pitch = 0.92 }, -- pieces of andras.roar
	["old.strikethrough.slash"] = { file = "bpn-effects-4", cuts = { { 253.13, 254.1 }, { 254.22, 255.19 }, { 255.31, 256.28 } }, most = 3, weight = 4, pitch = 0.8 }, -- pieces of andras.blade
	["old.strikethrough.swords"] = { file = "bpn-effects-4", cuts = { { 256.4, 258.22 } }, most = 1, weight = 5, pitch = 0.9 }, -- pieces of andras.blades
	["old.strikethrough.cuts"] = { file = "bpn-effects-4", cuts = { { 256.4, 258.22 } }, most = 1, weight = 5, pitch = 1.15 }, -- pieces of andras.blades
	["old.strikethrough.step"] = { file = "bpn-effects-4", cuts = { { 321.99, 322.61 }, { 322.73, 323.35 }, { 323.47, 324.09 }, { 324.21, 324.83 } }, most = 3, gap = 0.05 }, -- pieces of devil.step
	["old.strikethrough.aura"] = { file = "bpn-effects-4", cuts = { { 345.4427, 349.3524 } }, most = 1, long = true, pitch = 1.5 }, -- pieces of devil.aura
	["old.quillflock.kid"] = { file = "bpn-effects-4", cuts = { { 361.99, 363.41 }, { 363.53, 364.95 } }, most = 1, gap = 2, pitch = 1.15 }, -- pieces of lilith.kid
	["old.quillflock.cry"] = { file = "bpn-effects-4", cuts = { { 158.73, 160.75 }, { 160.87, 162.89 } }, most = 1, weight = 3, pitch = 1.2 }, -- pieces of lilith.cry
	["old.quillflock.growl"] = { file = "bpn-effects-4", cuts = { { 166.15, 167.37 }, { 167.49, 168.71 } }, most = 1, gap = 0.6, pitch = 1.15 }, -- pieces of lilith.growl
	["old.quillflock.roar"] = { file = "bpn-effects-4", cuts = { { 163.01, 166.03 } }, most = 1, weight = 8, pitch = 1.14 }, -- pieces of lilith.roar
	["old.quillflock.feathers"] = { file = "bpn-effects-4", cuts = { { 171.71, 174.03 }, { 174.15, 176.47 } }, most = 2, weight = 3, pitch = 1.1 }, -- pieces of lilith.feathers
	["old.quillflock.talons"] = { file = "bpn-effects-4", cuts = { { 182.61, 183.53 }, { 183.65, 184.57 } }, most = 2, weight = 3, pitch = 1.05 }, -- pieces of lilith.claw
	["old.quillflock.quills"] = { file = "bpn-effects-4", cuts = { { 51.76, 52.73 }, { 52.85, 53.82 }, { 53.94, 54.91 } }, most = 4, weight = 3, spare = "any.stick", pitch = 1.1 }, -- pieces of any.arrow
	["old.quillflock.swarm"] = { file = "bpn-effects-4", cuts = { { 103.57, 106.79 } }, most = 2, weight = 4, pitch = 0.8, volume = 0.9 }, -- pieces of beelzebub.swarm
	["old.quillflock.wings"] = { file = "bpn-effects-4", cuts = { { 179.53, 180.95 }, { 181.07, 182.49 } }, most = 2, weight = 3, pitch = 0.9 }, -- pieces of lilith.wings
	["old.quillflock.moon"] = { file = "bpn-effects-4", cuts = { { 176.59, 179.41 } }, most = 1, weight = 6, pitch = 0.85 }, -- pieces of lilith.night
	["old.quillflock.step"] = { file = "bpn-effects-4", cuts = { { 321.99, 322.61 }, { 322.73, 323.35 }, { 323.47, 324.09 }, { 324.21, 324.83 } }, most = 3, gap = 0.05 }, -- pieces of devil.step
	["old.quillflock.aura"] = { file = "bpn-effects-4", cuts = { { 345.4427, 349.3524 } }, most = 1, long = true, pitch = 1.2 }, -- pieces of devil.aura
	["old.bottomwell.kid"] = { file = "bpn-effects-4", cuts = { { 365.07, 366.49 }, { 366.61, 368.03 } }, most = 1, gap = 2, pitch = 0.95 }, -- pieces of astaroth.kid
	["old.bottomwell.cry"] = { file = "bpn-effects-4", cuts = { { 184.69, 186.31 }, { 186.43, 188.05 } }, most = 1, weight = 3, pitch = 0.9 }, -- pieces of astaroth.cry
	["old.bottomwell.growl"] = { file = "bpn-effects-4", cuts = { { 191.31, 192.53 }, { 192.65, 193.87 } }, most = 1, gap = 0.6, pitch = 0.8 }, -- pieces of astaroth.growl
	["old.bottomwell.roar"] = { file = "bpn-effects-4", cuts = { { 188.17, 191.19 } }, most = 1, weight = 8, pitch = 0.78 }, -- pieces of astaroth.roar
	["old.bottomwell.coil"] = { file = "bpn-effects-4", cuts = { { 203.57, 205.29 }, { 205.41, 207.13 } }, most = 2, weight = 2, pitch = 0.9 }, -- pieces of astaroth.coil
	["old.bottomwell.ring"] = { file = "bpn-effects-4", cuts = { { 12.26, 13.03 }, { 13.15, 13.92 } }, most = 2, weight = 2, spare = "any.breath", pitch = 0.7 }, -- pieces of porthole.pull
	["old.bottomwell.step"] = { file = "bpn-effects-4", cuts = { { 321.99, 322.61 }, { 322.73, 323.35 }, { 323.47, 324.09 }, { 324.21, 324.83 } }, most = 3, gap = 0.05 }, -- pieces of devil.step
	["old.bottomwell.aura"] = { file = "bpn-effects-4", cuts = { { 345.4427, 349.3524 } }, most = 1, long = true, pitch = 0.6 }, -- pieces of devil.aura
	["old.rimejaw.kid"] = { file = "bpn-effects-4", cuts = { { 355.83, 357.25 }, { 357.37, 358.79 } }, most = 1, gap = 2, pitch = 0.95 }, -- pieces of naberius.kid
	["old.rimejaw.cry"] = { file = "bpn-effects-4", cuts = { { 118.31, 119.63 }, { 119.75, 121.07 } }, most = 1, weight = 3, pitch = 0.85 }, -- pieces of naberius.cry
	["old.rimejaw.growl"] = { file = "bpn-effects-4", cuts = { { 124.33, 125.55 }, { 125.67, 126.89 } }, most = 1, gap = 0.6, pitch = 0.85 }, -- pieces of naberius.growl
	["old.rimejaw.roar"] = { file = "bpn-effects-4", cuts = { { 121.19, 124.21 } }, most = 1, weight = 8, pitch = 0.84 }, -- pieces of naberius.roar
	["old.rimejaw.hammer"] = { file = "bpn-effects-4", cuts = { { 72.61, 74.33 }, { 74.45, 76.17 } }, most = 2, weight = 6, spare = "earth.burst", pitch = 0.85 }, -- pieces of frost.slam
	["old.rimejaw.shatter"] = { file = "bpn-effects-4", cuts = { { 80.61, 83.63 } }, most = 1, weight = 8, spare = "glass.burst", pitch = 0.8 }, -- pieces of frost.shatter
	["old.rimejaw.step"] = { file = "bpn-effects-4", cuts = { { 321.99, 322.61 }, { 322.73, 323.35 }, { 323.47, 324.09 }, { 324.21, 324.83 } }, most = 3, gap = 0.05 }, -- pieces of devil.step
	["old.rimejaw.aura"] = { file = "bpn-effects-4", cuts = { { 345.4427, 349.3524 } }, most = 1, long = true, pitch = 1.1 }, -- pieces of devil.aura
	["old.snuffwick.kid"] = { file = "bpn-effects-4", cuts = { { 352.75, 354.17 }, { 354.29, 355.71 } }, most = 1, gap = 2, pitch = 1.15 }, -- pieces of beelzebub.kid
	["old.snuffwick.cry"] = { file = "bpn-effects-4", cuts = { { 93.87, 95.59 }, { 95.71, 97.43 } }, most = 1, weight = 4, pitch = 1.2 }, -- pieces of beelzebub.cry
	["old.snuffwick.growl"] = { file = "bpn-effects-4", cuts = { { 100.89, 102.11 }, { 102.23, 103.45 } }, most = 1, gap = 0.6, pitch = 1.1 }, -- pieces of beelzebub.growl
	["old.snuffwick.roar"] = { file = "bpn-effects-4", cuts = { { 97.55, 100.77 } }, most = 1, weight = 9, pitch = 1.1 }, -- pieces of beelzebub.roar
	["old.snuffwick.vortex"] = { file = "bpn-effects-4", cuts = { { 155.39, 158.61 } }, most = 1, weight = 9, pitch = 0.8 }, -- pieces of adramelech.flare
	["old.snuffwick.step"] = { file = "bpn-effects-4", cuts = { { 321.99, 322.61 }, { 322.73, 323.35 }, { 323.47, 324.09 }, { 324.21, 324.83 } }, most = 3, gap = 0.05 }, -- pieces of devil.step
	["old.snuffwick.aura"] = { file = "bpn-effects-4", cuts = { { 345.4427, 349.3524 } }, most = 1, long = true, pitch = 0.85 }, -- pieces of devil.aura
	["old.blockquote.kid"] = { file = "bpn-effects-4", cuts = { { 374.31, 375.73 }, { 375.85, 377.27 } }, most = 1, gap = 2, pitch = 1.1 }, -- pieces of mammon.kid
	["old.blockquote.cry"] = { file = "bpn-effects-4", cuts = { { 258.34, 260.26 }, { 260.38, 262.3 } }, most = 1, weight = 4, pitch = 1.1 }, -- pieces of mammon.cry
	["old.blockquote.growl"] = { file = "bpn-effects-4", cuts = { { 265.56, 266.78 }, { 266.9, 268.12 } }, most = 1, gap = 0.6, pitch = 1.1 }, -- pieces of mammon.growl
	["old.blockquote.roar"] = { file = "bpn-effects-4", cuts = { { 262.42, 265.44 } }, most = 1, weight = 8, pitch = 1.06 }, -- pieces of mammon.roar
	["old.blockquote.cube"] = { file = "bpn-effects-4", cuts = { { 55.03, 55.65 }, { 55.77, 56.39 } }, most = 2, weight = 2, spare = "any.clang", pitch = 1.2, volume = 0.8 }, -- pieces of any.lock
	["old.blockquote.frame"] = { file = "bpn-effects-4", cuts = { { 43, 43.97 }, { 44.09, 45.06 } }, most = 2, weight = 2, spare = "any.twang", pitch = 0.9 }, -- pieces of any.tighten
	["old.blockquote.step"] = { file = "bpn-effects-4", cuts = { { 321.99, 322.61 }, { 322.73, 323.35 }, { 323.47, 324.09 }, { 324.21, 324.83 } }, most = 3, gap = 0.05 }, -- pieces of devil.step
	["old.blockquote.aura"] = { file = "bpn-effects-4", cuts = { { 345.4427, 349.3524 } }, most = 1, long = true }, -- pieces of devil.aura
	["old.proofglare.kid"] = { file = "bpn-effects-4", cuts = { { 368.15, 369.57 }, { 369.69, 371.11 } }, most = 1, gap = 2, pitch = 1.05 }, -- pieces of naamah.kid
	["old.proofglare.cry"] = { file = "bpn-effects-4", cuts = { { 210.19, 212.51 }, { 212.63, 214.95 } }, most = 1, weight = 3, pitch = 1.05 }, -- pieces of naamah.cry
	["old.proofglare.growl"] = { file = "bpn-effects-4", cuts = { { 218.11, 219.43 }, { 219.55, 220.87 } }, most = 1, gap = 0.6 }, -- pieces of naamah.growl
	["old.proofglare.roar"] = { file = "bpn-effects-4", cuts = { { 215.07, 217.99 } }, most = 1, weight = 8 }, -- pieces of naamah.roar
	["old.proofglare.stare"] = { file = "bpn-effects-4", cuts = { { 224.87, 225.89 }, { 226.01, 227.03 }, { 227.15, 228.17 }, { 228.29, 229.31 } }, most = 4, weight = 3, pitch = 0.8 }, -- pieces of naamah.string
	["old.proofglare.bind"] = { file = "bpn-effects-4", cuts = { { 43, 43.97 }, { 44.09, 45.06 } }, most = 2, weight = 2, spare = "any.twang", pitch = 0.7 }, -- pieces of any.tighten
	["old.proofglare.sky"] = { file = "bpn-effects-4", cuts = { { 229.43, 232.75 } }, most = 1, weight = 5, pitch = 0.9 }, -- pieces of naamah.wail
	["old.proofglare.burst"] = { file = "bpn-effects-4", cuts = { { 232.87, 235.49 }, { 235.61, 238.23 } }, most = 2, weight = 6, pitch = 0.8 }, -- pieces of naamah.chord
	["old.proofglare.step"] = { file = "bpn-effects-4", cuts = { { 321.99, 322.61 }, { 322.73, 323.35 }, { 323.47, 324.09 }, { 324.21, 324.83 } }, most = 3, gap = 0.05 }, -- pieces of devil.step
	["old.proofglare.aura"] = { file = "bpn-effects-4", cuts = { { 345.4427, 349.3524 } }, most = 1, long = true, pitch = 1.6 }, -- pieces of devil.aura
	["old.lastword.kid"] = { file = "bpn-effects-4", cuts = { { 377.39, 378.81 }, { 378.93, 380.35 } }, most = 1, gap = 2, pitch = 0.8 }, -- pieces of imp.kid
	["old.lastword.cry"] = { file = "bpn-effects-4", cuts = { { 280.94, 281.91 }, { 282.03, 283 }, { 283.12, 284.09 } }, most = 2, gap = 0.2, pitch = 0.7 }, -- pieces of imp.cry
	["old.lastword.growl"] = { file = "bpn-effects-4", cuts = { { 285.85, 286.67 }, { 286.79, 287.61 } }, most = 1, gap = 0.5, pitch = 0.65 }, -- pieces of imp.growl
	["old.lastword.roar"] = { file = "bpn-effects-4", cuts = { { 284.21, 285.73 } }, most = 1, weight = 4, pitch = 0.55, volume = 1.05 }, -- pieces of imp.roar
	["old.lastword.sew"] = { file = "bpn-effects-4", cuts = { { 43, 43.97 }, { 44.09, 45.06 } }, most = 2, weight = 2, spare = "any.twang", pitch = 1.3, volume = 0.9 }, -- pieces of any.tighten
	["old.lastword.step"] = { file = "bpn-effects-4", cuts = { { 321.99, 322.61 }, { 322.73, 323.35 }, { 323.47, 324.09 }, { 324.21, 324.83 } }, most = 3, gap = 0.05 }, -- pieces of devil.step
	["old.lastword.aura"] = { file = "bpn-effects-4", cuts = { { 345.4427, 349.3524 } }, most = 1, long = true, pitch = 1.35 }, -- pieces of devil.aura
}
local effects5: Rows = {
	launch = { file = "bpn-effects-5", cuts = { { 2.68, 3.4 }, { 3.52, 4.24 }, { 4.36, 5.08 } }, most = 2, weight = 2, spare = "old.launch" },
	spawn = { file = "bpn-effects-5", cuts = { { 12.53, 13.55 }, { 13.67, 14.69 }, { 14.81, 15.83 } }, most = 3, spare = "old.spawn" },
	fall = { file = "bpn-effects-5", cuts = { { 5.2, 6.17 }, { 6.29, 7.26 }, { 7.38, 8.35 }, { 8.47, 9.44 } }, most = 3, spare = "old.fall" },
	poof = { file = "bpn-effects-5", cuts = { { 9.56, 10.43 }, { 10.55, 11.42 }, { 11.54, 12.41 } }, most = 3, spare = "old.poof" },
	["ink.get"] = { file = "bpn-effects-5", cuts = { { 140.3, 140.56 }, { 140.68, 140.94 } }, climb = true, most = 5, gap = 0.02, spare = "old.ink.get" },
	["page.get"] = { file = "bpn-effects-5", cuts = { { 141.06, 141.68 } }, climb = true, spare = "old.page.get" },
	["level.up"] = { file = "bpn-effects-5", cuts = { { 227.41, 229.83 } }, most = 1, weight = 6, spare = "old.level.up" },
	hurt = { file = "bpn-effects-5", cuts = { { 1, 1.44 }, { 1.56, 2 }, { 2.12, 2.56 } }, most = 2, weight = 3, spare = "old.hurt" },
	down = { file = "bpn-effects-5", cuts = { { 141.8, 143.52 } }, most = 1, weight = 6, spare = "old.down" },
	up = { file = "bpn-effects-5", cuts = { { 229.95, 231.77 } }, most = 1, weight = 5, spare = "old.up" },
	heal = { file = "bpn-effects-5", cuts = { { 231.89, 233.21 } }, spare = "old.heal" },
	["sound.scale"] = { file = "bpn-effects-5", cuts = { { 143.64, 144.11 } }, climb = true, most = 5, tune = true, spare = "old.sound.scale" },
	["any.heave"] = { file = "bpn-effects-5", cuts = { { 249.07, 249.84 }, { 249.96, 250.73 }, { 250.85, 251.62 } }, spare = "old.any.heave" },
	["any.jump"] = { file = "bpn-effects-5", cuts = { { 235.37, 235.99 }, { 236.11, 236.73 }, { 236.85, 237.47 } }, spare = "old.any.jump" },
	["any.twang"] = { file = "bpn-effects-5", cuts = { { 188.94, 189.66 }, { 189.78, 190.5 }, { 190.62, 191.34 } }, spare = "old.any.twang" },
	["any.star"] = { file = "bpn-effects-5", cuts = { { 191.46, 192.38 }, { 192.5, 193.42 } }, spare = "old.any.star" },
	["any.bloom"] = { file = "bpn-effects-5", cuts = { { 193.54, 194.76 } }, spare = "old.any.bloom" },
	["any.song"] = { file = "bpn-effects-5", cuts = { { 237.59, 239.81 } }, spare = "old.any.song" },
	["any.roar"] = { file = "bpn-effects-5", cuts = { { 239.93, 241.85 }, { 241.97, 243.89 } }, most = 1, weight = 5, spare = "old.any.roar" },
	["any.cry"] = { file = "bpn-effects-5", cuts = { { 244.01, 244.93 }, { 245.05, 245.97 }, { 246.09, 247.01 } }, most = 2, spare = "old.any.cry" },
	["any.scream"] = { file = "bpn-effects-5", cuts = { { 247.13, 248.95 } }, most = 1, weight = 5, spare = "old.any.scream" },
	["amberhorn.cry"] = { file = "bpn-effects-5", cuts = { { 89.48, 90.9 } }, most = 1, weight = 3, spare = "old.amberhorn.cry" },
	["amberhorn.roar"] = { file = "bpn-effects-5", cuts = { { 91.02, 93.64 } }, most = 1, weight = 7, spare = "old.amberhorn.roar" },
	["smokestack.cry"] = { file = "bpn-effects-5", cuts = { { 93.76, 94.88 } }, most = 1, weight = 3, spare = "old.smokestack.cry" },
	["smokestack.roar"] = { file = "bpn-effects-5", cuts = { { 95, 97.42 } }, most = 1, weight = 7, spare = "old.smokestack.roar" },
	["candlehorn.cry"] = { file = "bpn-effects-5", cuts = { { 97.54, 98.96 } }, most = 1, weight = 3, spare = "old.candlehorn.cry" },
	["candlehorn.roar"] = { file = "bpn-effects-5", cuts = { { 99.08, 101.7 } }, most = 1, weight = 7, spare = "old.candlehorn.roar" },
	["puddle.cry"] = { file = "bpn-effects-5", cuts = { { 101.82, 103.34 } }, most = 1, weight = 3, spare = "old.puddle.cry" },
	["puddle.roar"] = { file = "bpn-effects-5", cuts = { { 103.46, 106.38 } }, most = 1, weight = 7, spare = "old.puddle.roar" },
	["porthole.cry"] = { file = "bpn-effects-5", cuts = { { 106.5, 107.72 } }, most = 1, weight = 3, spare = "old.porthole.cry" },
	["porthole.roar"] = { file = "bpn-effects-5", cuts = { { 107.84, 110.46 } }, most = 1, weight = 7, spare = "old.porthole.roar" },
	["ribbonray.cry"] = { file = "bpn-effects-5", cuts = { { 110.58, 111.9 } }, most = 1, weight = 3, spare = "old.ribbonray.cry" },
	["ribbonray.roar"] = { file = "bpn-effects-5", cuts = { { 112.02, 114.54 } }, most = 1, weight = 7, spare = "old.ribbonray.roar" },
	["stormtrunk.cry"] = { file = "bpn-effects-5", cuts = { { 114.66, 116.18 } }, most = 1, weight = 3, spare = "old.stormtrunk.cry" },
	["stormtrunk.roar"] = { file = "bpn-effects-5", cuts = { { 116.3, 119.22 } }, most = 1, weight = 7, spare = "old.stormtrunk.roar" },
	["stillwing.cry"] = { file = "bpn-effects-5", cuts = { { 119.34, 120.96 } }, most = 1, weight = 3, spare = "old.stillwing.cry" },
	["stillwing.roar"] = { file = "bpn-effects-5", cuts = { { 121.08, 124 } }, most = 1, weight = 7, spare = "old.stillwing.roar" },
	["droptooth.cry"] = { file = "bpn-effects-5", cuts = { { 124.12, 125.14 } }, most = 1, weight = 3, spare = "old.droptooth.cry" },
	["droptooth.roar"] = { file = "bpn-effects-5", cuts = { { 125.26, 127.68 } }, most = 1, weight = 7, spare = "old.droptooth.roar" },
	["ui.near"] = { file = "bpn-effects-5", cuts = { { 194.88, 195.2 } }, spare = "old.ui.near" },
	["ui.page"] = { file = "bpn-effects-5", cuts = { { 195.32, 195.84 } }, spare = "old.ui.page" },
	["ui.take"] = { file = "bpn-effects-5", cuts = { { 195.96, 196.68 } }, spare = "old.ui.take" },
	["ui.good"] = { file = "bpn-effects-5", cuts = { { 196.8, 197.42 } }, spare = "old.ui.good" },
	["ui.no"] = { file = "bpn-effects-5", cuts = { { 197.54, 197.9 } }, spare = "old.ui.no" },
	["ui.note"] = { file = "bpn-effects-5", cuts = { { 198.02, 198.49 } }, spare = "old.ui.note" },
	["ui.unlock"] = { file = "bpn-effects-5", cuts = { { 198.61, 199.73 } }, weight = 3, spare = "old.ui.unlock" },
	["ui.ready"] = { file = "bpn-effects-5", cuts = { { 199.85, 200.27 } }, most = 2, tune = true, spare = "old.ui.ready" },
	["library.chime"] = { file = "bpn-effects-5", cuts = { { 200.39, 201.31 } }, most = 6, tune = true, spare = "old.library.chime" },
	["library.up"] = { file = "bpn-effects-5", cuts = { { 201.43, 202.75 } }, weight = 4, spare = "old.library.up" },
	["library.star"] = { file = "bpn-effects-5", cuts = { { 202.87, 203.49 } }, most = 6, climb = true, spare = "old.library.star" },
	["any.cough"] = { file = "bpn-effects-5", cuts = { { 251.74, 252.46 }, { 252.58, 253.3 }, { 253.42, 254.14 } }, most = 3, spare = "old.any.cough" },
	["ui.step"] = { file = "bpn-effects-5", cuts = { { 144.23, 144.8 } }, spare = "old.ui.step" },
	["ui.perfect"] = { file = "bpn-effects-5", cuts = { { 144.92, 145.74 } }, weight = 3, spare = "old.ui.perfect" },
	["ui.pay"] = { file = "bpn-effects-5", cuts = { { 145.86, 146.63 } }, most = 1, spare = "old.ui.pay" },
	["ui.drop"] = { file = "bpn-effects-5", cuts = { { 146.75, 146.99 }, { 147.11, 147.35 } }, climb = true, gap = 0.04, spare = "old.ui.drop" },
	["ui.spark"] = { file = "bpn-effects-5", cuts = { { 147.47, 147.73 }, { 147.85, 148.11 } }, climb = true, gap = 0.04, spare = "old.ui.spark" },
	["ui.level"] = { file = "bpn-effects-5", cuts = { { 148.23, 148.95 } }, weight = 2, spare = "old.ui.level" },
	["ui.spell"] = { file = "bpn-effects-5", cuts = { { 149.07, 150.99 } }, weight = 5, spare = "old.ui.spell" },
	["win.wave"] = { file = "bpn-effects-5", cuts = { { 207.91, 209.93 } }, weight = 4, spare = "old.win.wave" },
	["win.boss"] = { file = "bpn-effects-5", cuts = { { 210.05, 213.67 } }, weight = 7, spare = "old.win.boss" },
	["win.captain"] = { file = "bpn-effects-5", cuts = { { 213.79, 219.41 } }, weight = 9, spare = "old.win.captain" },
	["win.beast"] = { file = "bpn-effects-5", cuts = { { 219.53, 223.55 } }, weight = 8, spare = "old.win.beast" },
	["place.enter"] = { file = "bpn-effects-5", cuts = { { 223.67, 227.29 } }, weight = 5, spare = "old.place.enter" },
	["foe.rally"] = { file = "bpn-effects-5", cuts = { { 29.54, 31.66 }, { 31.78, 33.9 } }, most = 1, weight = 3, spare = "old.foe.rally" },
	["book.open"] = { file = "bpn-effects-5", cuts = { { 203.61, 204.53 } }, spare = "old.book.open" },
	["guide.step"] = { file = "bpn-effects-5", cuts = { { 204.65, 204.97 } }, climb = true, spare = "old.guide.step" },
	["guide.done"] = { file = "bpn-effects-5", cuts = { { 205.09, 206.01 } }, spare = "old.guide.done" },
	["foe.shout"] = { file = "bpn-effects-5", cuts = { { 15.95, 16.52 }, { 16.64, 17.21 }, { 17.33, 17.9 }, { 18.02, 18.59 }, { 18.71, 19.28 }, { 19.4, 19.97 } }, most = 2, gap = 0.22, spare = "old.foe.shout" },
	["foe.hurt"] = { file = "bpn-effects-5", cuts = { { 20.09, 20.47 }, { 20.59, 20.97 }, { 21.09, 21.47 }, { 21.59, 21.97 }, { 22.09, 22.47 }, { 22.59, 22.97 } }, most = 2, gap = 0.16, spare = "old.foe.hurt" },
	["foe.end"] = { file = "bpn-effects-5", cuts = { { 23.09, 24.26 }, { 24.38, 25.55 }, { 25.67, 26.84 }, { 26.96, 28.13 }, { 28.25, 29.42 } }, most = 2, gap = 0.12, spare = "old.foe.end" },
	["dob.voice"] = { file = "bpn-effects-5", cuts = { { 34.02, 35.94 } }, most = 1, weight = 6, spare = "old.dob.voice" },
	["dob.end"] = { file = "bpn-effects-5", cuts = { { 36.06, 38.28 } }, most = 1, weight = 6, spare = "old.dob.end" },
	["crackbell.voice"] = { file = "bpn-effects-5", cuts = { { 38.4, 40.52 } }, most = 1, weight = 6, spare = "old.crackbell.voice" },
	["crackbell.end"] = { file = "bpn-effects-5", cuts = { { 40.64, 43.26 } }, most = 1, weight = 6, spare = "old.crackbell.end" },
	["edgewise.voice"] = { file = "bpn-effects-5", cuts = { { 43.38, 44.9 } }, most = 1, weight = 6, spare = "old.edgewise.voice" },
	["edgewise.end"] = { file = "bpn-effects-5", cuts = { { 45.02, 47.04 } }, most = 1, weight = 6, spare = "old.edgewise.end" },
	["grandmotherCrease.voice"] = { file = "bpn-effects-5", cuts = { { 47.16, 49.18 } }, most = 1, weight = 6, spare = "old.grandmotherCrease.voice" },
	["grandmotherCrease.end"] = { file = "bpn-effects-5", cuts = { { 49.3, 51.72 } }, most = 1, weight = 6, spare = "old.grandmotherCrease.end" },
	["puffCullet.voice"] = { file = "bpn-effects-5", cuts = { { 51.84, 53.76 } }, most = 1, weight = 6, spare = "old.puffCullet.voice" },
	["puffCullet.end"] = { file = "bpn-effects-5", cuts = { { 53.88, 56.1 } }, most = 1, weight = 6, spare = "old.puffCullet.end" },
	["kilnjaw.voice"] = { file = "bpn-effects-5", cuts = { { 56.22, 58.54 } }, most = 1, weight = 6, spare = "old.kilnjaw.voice" },
	["kilnjaw.end"] = { file = "bpn-effects-5", cuts = { { 58.66, 61.38 } }, most = 1, weight = 6, spare = "old.kilnjaw.end" },
	["chainSal.voice"] = { file = "bpn-effects-5", cuts = { { 61.5, 63.32 } }, most = 1, weight = 6, spare = "old.chainSal.voice" },
	["chainSal.end"] = { file = "bpn-effects-5", cuts = { { 63.44, 65.56 } }, most = 1, weight = 6, spare = "old.chainSal.end" },
	["tidewright.voice"] = { file = "bpn-effects-5", cuts = { { 65.68, 68.1 } }, most = 1, weight = 6, spare = "old.tidewright.voice" },
	["tidewright.end"] = { file = "bpn-effects-5", cuts = { { 68.22, 71.04 } }, most = 1, weight = 6, spare = "old.tidewright.end" },
	["weathervaneRook.voice"] = { file = "bpn-effects-5", cuts = { { 71.16, 72.78 } }, most = 1, weight = 6, spare = "old.weathervaneRook.voice" },
	["weathervaneRook.end"] = { file = "bpn-effects-5", cuts = { { 72.9, 74.92 } }, most = 1, weight = 6, spare = "old.weathervaneRook.end" },
	["kiteDuke.voice"] = { file = "bpn-effects-5", cuts = { { 75.04, 77.06 } }, most = 1, weight = 6, spare = "old.kiteDuke.voice" },
	["kiteDuke.end"] = { file = "bpn-effects-5", cuts = { { 77.18, 79.6 } }, most = 1, weight = 6, spare = "old.kiteDuke.end" },
	["rimeSkater.voice"] = { file = "bpn-effects-5", cuts = { { 79.72, 81.44 } }, most = 1, weight = 6, spare = "old.rimeSkater.voice" },
	["rimeSkater.end"] = { file = "bpn-effects-5", cuts = { { 81.56, 83.68 } }, most = 1, weight = 6, spare = "old.rimeSkater.end" },
	["ladyFrostpane.voice"] = { file = "bpn-effects-5", cuts = { { 83.8, 86.22 } }, most = 1, weight = 6, spare = "old.ladyFrostpane.voice" },
	["ladyFrostpane.end"] = { file = "bpn-effects-5", cuts = { { 86.34, 89.36 } }, most = 1, weight = 6, spare = "old.ladyFrostpane.end" },
	["loot.drop"] = { file = "bpn-effects-5", cuts = { { 151.11, 151.55 }, { 151.67, 152.11 }, { 152.23, 152.67 }, { 152.79, 153.23 } }, most = 4, gap = 0.04, spare = "old.loot.drop" },
	["loot.fine"] = { file = "bpn-effects-5", cuts = { { 153.35, 154.67 } }, most = 2, weight = 3, spare = "old.loot.fine" },
	["loot.best"] = { file = "bpn-effects-5", cuts = { { 154.79, 157.41 } }, most = 1, weight = 7, spare = "old.loot.best" },
	["loot.take"] = { file = "bpn-effects-5", cuts = { { 157.53, 157.81 }, { 157.93, 158.21 }, { 158.33, 158.61 } }, most = 3, gap = 0.035, climb = true, spare = "old.loot.take" },
	["bag.full"] = { file = "bpn-effects-5", cuts = { { 158.73, 159.6 } }, most = 1, gap = 2.5, weight = 3, spare = "old.bag.full" },
	["sell.one"] = { file = "bpn-effects-5", cuts = { { 159.72, 160.18 }, { 160.3, 160.76 } }, most = 3, gap = 0.04, climb = true, spare = "old.sell.one" },
	["sell.all"] = { file = "bpn-effects-5", cuts = { { 160.88, 162.8 } }, most = 1, weight = 4, spare = "old.sell.all" },
	["forge.F"] = { file = "bpn-effects-5", cuts = { { 162.92, 163.69 } }, most = 2, spare = "old.forge.F" },
	["forge.E"] = { file = "bpn-effects-5", cuts = { { 163.81, 164.68 } }, most = 2, spare = "old.forge.E" },
	["forge.D"] = { file = "bpn-effects-5", cuts = { { 164.8, 165.82 } }, most = 2, spare = "old.forge.D" },
	["forge.C"] = { file = "bpn-effects-5", cuts = { { 165.94, 167.21 } }, most = 1, weight = 2, spare = "old.forge.C" },
	["forge.B"] = { file = "bpn-effects-5", cuts = { { 167.33, 169.05 } }, most = 1, weight = 3, spare = "old.forge.B" },
	["forge.A"] = { file = "bpn-effects-5", cuts = { { 169.17, 171.49 } }, most = 1, weight = 5, spare = "old.forge.A" },
	["forge.SS"] = { file = "bpn-effects-5", cuts = { { 171.61, 176.33 } }, most = 1, weight = 9, spare = "old.forge.SS" },
	["forge.star"] = { file = "bpn-effects-5", cuts = { { 176.45, 177.87 } }, most = 1, weight = 4, spare = "old.forge.star" },
	["forge.power"] = { file = "bpn-effects-5", cuts = { { 177.99, 179.21 } }, most = 2, weight = 3, climb = true, spare = "old.forge.power" },
	["skill.up"] = { file = "bpn-effects-5", cuts = { { 179.33, 180.45 } }, most = 2, weight = 3, spare = "old.skill.up" },
	["luck.up"] = { file = "bpn-effects-5", cuts = { { 180.57, 181.74 } }, most = 1, weight = 2, spare = "old.luck.up" },
	["luck.ultra"] = { file = "bpn-effects-5", cuts = { { 181.86, 184.88 } }, most = 1, weight = 7, spare = "old.luck.ultra" },
	["train.gain"] = { file = "bpn-effects-5", cuts = { { 185, 185.26 }, { 185.38, 185.64 } }, most = 2, gap = 0.06, climb = true, spare = "old.train.gain" },
	["train.best"] = { file = "bpn-effects-5", cuts = { { 233.33, 235.25 } }, most = 1, weight = 4, spare = "old.train.best" },
	["run.home"] = { file = "bpn-effects-5", cuts = { { 185.76, 188.08 } }, most = 1, weight = 5, spare = "old.run.home" },
	["bonus.up"] = { file = "bpn-effects-5", cuts = { { 188.2, 188.82 } }, most = 1, weight = 2, spare = "old.bonus.up" },
	["emberhound.cry"] = { file = "bpn-effects-5", cuts = { { 127.8, 128.92 }, { 129.04, 130.16 } }, most = 2, gap = 0.3, spare = "old.emberhound.cry" },
	["emberhound.roar"] = { file = "bpn-effects-5", cuts = { { 130.28, 133 } }, most = 1, weight = 6, spare = "old.emberhound.roar" },
	["emberhound.growl"] = { file = "bpn-effects-5", cuts = { { 133.12, 134.34 }, { 134.46, 135.68 } }, most = 1, gap = 0.6, spare = "old.emberhound.growl" },
	["emberhound.run"] = { file = "bpn-effects-5", cuts = { { 138.62, 139.34 }, { 139.46, 140.18 } }, most = 2, spare = "old.emberhound.run" },
	["emberhound.bark"] = { file = "bpn-effects-5", cuts = { { 135.8, 136.62 }, { 136.74, 137.56 }, { 137.68, 138.5 } }, most = 3, gap = 0.05, weight = 3, spare = "old.emberhound.bark" },
	["library.chain"] = { file = "bpn-effects-5", cuts = { { 206.13, 206.9 }, { 207.02, 207.79 } }, most = 3, weight = 6, spare = "old.library.chain" },
	["porthole.hop"] = { file = "bpn-effects-5", cuts = { { 257.08, 257.9 }, { 258.02, 258.84 } } },
	["porthole.squeak"] = { file = "bpn-effects-5", cuts = { { 254.26, 255.08 }, { 255.2, 256.02 }, { 256.14, 256.96 } }, most = 2 },
	["train.pop"] = { file = "bpn-effects-5", cuts = { { 185, 185.26 }, { 185.38, 185.64 } }, volume = 1.15, climb = true, most = 6, gap = 0.075, chain = 0.55, also = { { at = 0, name = "glass.bubble", pitch = 1.25, volume = 0.4 } } }, -- pieces of train.gain
	["crackbell.scream"] = { file = "bpn-effects-5", cuts = { { 247.19, 248.95 } }, pitch = 0.75, volume = 1.3, most = 1, weight = 6, also = { { at = 0, name = "sound.burst", pitch = 0.9, volume = 0.7 } } }, -- pieces of any.scream
	["kilnjaw.roar"] = { file = "bpn-effects-5", cuts = { { 240.07, 241.85 }, { 242.11, 243.89 } }, pitch = 0.8, volume = 1.2, most = 1, weight = 7, also = { { at = 0, name = "fire.burst", pitch = 0.9, volume = 0.9 } } }, -- pieces of any.roar
	["cinderhound.cry"] = { file = "bpn-effects-5", cuts = { { 127.8, 128.92 }, { 129.04, 130.16 } }, most = 2, gap = 0.3, spare = "old.emberhound.cry", pitch = 1.26, volume = 0.9 }, -- pieces of emberhound.cry
	["cinderhound.roar"] = { file = "bpn-effects-5", cuts = { { 130.28, 133 } }, most = 1, weight = 6, spare = "old.emberhound.roar", pitch = 1.26, volume = 0.9 }, -- pieces of emberhound.roar
	["cinderhound.growl"] = { file = "bpn-effects-5", cuts = { { 133.12, 134.34 }, { 134.46, 135.68 } }, most = 1, gap = 0.6, spare = "old.emberhound.growl", pitch = 1.26, volume = 0.9 }, -- pieces of emberhound.growl
	["cinderhound.bark"] = { file = "bpn-effects-5", cuts = { { 135.8, 136.62 }, { 136.74, 137.56 }, { 137.68, 138.5 } }, most = 3, gap = 0.05, weight = 3, spare = "old.emberhound.bark", pitch = 1.26, volume = 0.9 }, -- pieces of emberhound.bark
	["cinderhound.run"] = { file = "bpn-effects-5", cuts = { { 138.62, 139.34 }, { 139.46, 140.18 } }, most = 2, spare = "old.emberhound.run", pitch = 1.26, volume = 0.9 }, -- pieces of emberhound.run
	["old.quillflock.caw"] = { file = "bpn-effects-5", cuts = { { 71.16, 72.78 } }, most = 1, weight = 6, spare = "old.weathervaneRook.voice", pitch = 1.1, volume = 0.9 }, -- pieces of weathervaneRook.voice
	["old.proofglare.ribbon"] = { file = "bpn-effects-5", cuts = { { 188.94, 189.66 }, { 189.78, 190.5 }, { 190.62, 191.34 } }, spare = "old.any.twang", pitch = 0.9 }, -- pieces of any.twang
	["old.lastword.word"] = { file = "bpn-effects-5", cuts = { { 251.74, 252.46 }, { 252.58, 253.3 }, { 253.42, 254.14 } }, most = 3, spare = "old.any.cough", pitch = 0.7 }, -- pieces of any.cough
	["old.lastword.scream"] = { file = "bpn-effects-5", cuts = { { 247.13, 248.95 } }, most = 1, weight = 5, spare = "old.any.scream", pitch = 0.75 }, -- pieces of any.scream
}
local effects6: Rows = {
	["emberhound.chain"] = { file = "bpn-effects-6", cuts = { { 1, 1.92 }, { 2.04, 2.96 } }, most = 1 },
	["tollwing.cry"] = { file = "bpn-effects-6", cuts = { { 3.08, 4.2 }, { 4.32, 5.44 } }, most = 1, weight = 3 },
	["tollwing.roar"] = { file = "bpn-effects-6", cuts = { { 5.56, 8.18 } }, most = 1, weight = 7 },
	["tollwing.growl"] = { file = "bpn-effects-6", cuts = { { 8.3, 9.42 }, { 9.54, 10.66 } }, most = 1 },
	["tollwing.step"] = { file = "bpn-effects-6", cuts = { { 10.78, 11.1 }, { 11.22, 11.54 } }, most = 2 },
	["tollwing.wings"] = { file = "bpn-effects-6", cuts = { { 11.66, 12.68 }, { 12.8, 13.82 } }, most = 1 },
	["tollwing.toll"] = { file = "bpn-effects-6", cuts = { { 13.94, 16.56 }, { 16.68, 19.3 } }, most = 1, weight = 5 },
	["tollwing.screech"] = { file = "bpn-effects-6", cuts = { { 19.42, 20.657 }, { 20.777, 21.925 } }, most = 1, weight = 3 },
	["tollwing.ring"] = { file = "bpn-effects-6", cuts = { { 22.045, 23.565 }, { 23.685, 25.205 } }, most = 1, weight = 3 },
	["tollwing.knell"] = { file = "bpn-effects-6", cuts = { { 25.325, 28.557 } }, most = 1, weight = 9 },
	["cairnhorn.cry"] = { file = "bpn-effects-6", cuts = { { 28.677, 29.997 }, { 30.117, 31.437 } }, most = 1, weight = 3 },
	["cairnhorn.roar"] = { file = "bpn-effects-6", cuts = { { 31.557, 34.277 } }, most = 1, weight = 7 },
	["cairnhorn.growl"] = { file = "bpn-effects-6", cuts = { { 34.397, 35.617 }, { 35.737, 36.957 } }, most = 1 },
	["cairnhorn.step"] = { file = "bpn-effects-6", cuts = { { 37.077, 37.437 }, { 37.557, 37.917 }, { 38.037, 38.397 } }, most = 3 },
	["cairnhorn.charge"] = { file = "bpn-effects-6", cuts = { { 38.517, 40.237 } }, most = 1, weight = 4 },
	["cairnhorn.ram"] = { file = "bpn-effects-6", cuts = { { 40.357, 41.877 }, { 41.997, 43.517 } }, most = 1, weight = 6 },
	["cairnhorn.stones"] = { file = "bpn-effects-6", cuts = { { 43.637, 45.444 } }, most = 1, weight = 5 },
	["cairnhorn.quake"] = { file = "bpn-effects-6", cuts = { { 45.564, 48.996 } }, most = 1, weight = 9 },
	["shardtail.cry"] = { file = "bpn-effects-6", cuts = { { 49.116, 50.136 }, { 50.256, 51.276 } }, most = 1, weight = 3 },
	["shardtail.roar"] = { file = "bpn-effects-6", cuts = { { 51.396, 54.016 } }, most = 1, weight = 7 },
	["shardtail.growl"] = { file = "bpn-effects-6", cuts = { { 54.136, 55.356 }, { 55.476, 56.696 } }, most = 1 },
	["shardtail.step"] = { file = "bpn-effects-6", cuts = { { 56.816, 57.096 }, { 57.216, 57.496 }, { 57.616, 57.896 } }, most = 3 },
	["shardtail.skitter"] = { file = "bpn-effects-6", cuts = { { 58.016, 59.236 }, { 59.356, 60.576 } }, most = 1 },
	["shardtail.claw"] = { file = "bpn-effects-6", cuts = { { 60.696, 61.218 }, { 61.338, 61.861 } }, most = 2, weight = 2 },
	["shardtail.sting"] = { file = "bpn-effects-6", cuts = { { 61.981, 62.768 }, { 62.888, 63.676 } }, most = 1, weight = 4 },
	["shardtail.shards"] = { file = "bpn-effects-6", cuts = { { 63.796, 65.016 }, { 65.136, 66.356 } }, most = 1, weight = 3 },
	["shardtail.prism"] = { file = "bpn-effects-6", cuts = { { 66.476, 69.408 } }, most = 1, weight = 9 },
	["drownlight.cry"] = { file = "bpn-effects-6", cuts = { { 69.528, 71.148 }, { 71.268, 72.888 } }, most = 1, weight = 3 },
	["drownlight.roar"] = { file = "bpn-effects-6", cuts = { { 73.008, 76.028 } }, most = 1, weight = 7 },
	["drownlight.growl"] = { file = "bpn-effects-6", cuts = { { 76.148, 77.568 }, { 77.688, 79.108 } }, most = 1 },
	["drownlight.step"] = { file = "bpn-effects-6", cuts = { { 79.228, 79.748 }, { 79.868, 80.388 } }, most = 2 },
	["drownlight.lure"] = { file = "bpn-effects-6", cuts = { { 80.508, 82.928 } }, most = 1, weight = 2 },
	["drownlight.sonar"] = { file = "bpn-effects-6", cuts = { { 83.048, 84.568 }, { 84.688, 86.208 } }, most = 1, weight = 2 },
	["drownlight.jaws"] = { file = "bpn-effects-6", cuts = { { 86.328, 87.26 }, { 87.38, 88.313 } }, most = 1, weight = 5 },
	["drownlight.dive"] = { file = "bpn-effects-6", cuts = { { 88.433, 90.053 } }, most = 1, weight = 3 },
	["drownlight.flood"] = { file = "bpn-effects-6", cuts = { { 90.173, 93.605 } }, most = 1, weight = 9 },
	["hollowstag.cry"] = { file = "bpn-effects-6", cuts = { { 93.725, 95.445 }, { 95.565, 97.285 } }, most = 1, weight = 3 },
	["hollowstag.roar"] = { file = "bpn-effects-6", cuts = { { 97.405, 100.625 } }, most = 1, weight = 7 },
	["hollowstag.growl"] = { file = "bpn-effects-6", cuts = { { 100.745, 102.165 }, { 102.285, 103.705 } }, most = 1 },
	["hollowstag.step"] = { file = "bpn-effects-6", cuts = { { 103.825, 104.205 }, { 104.325, 104.705 }, { 104.825, 105.205 } }, most = 3 },
	["hollowstag.gallop"] = { file = "bpn-effects-6", cuts = { { 105.325, 107.045 } }, most = 1, weight = 3 },
	["hollowstag.breath"] = { file = "bpn-effects-6", cuts = { { 107.165, 108.585 }, { 108.705, 110.125 } }, most = 1 },
	["hollowstag.antler"] = { file = "bpn-effects-6", cuts = { { 110.245, 111.198 }, { 111.318, 112.271 } }, most = 1, weight = 3 },
	["hollowstag.ghosts"] = { file = "bpn-effects-6", cuts = { { 112.391, 114.564 } }, most = 1, weight = 3 },
	["hollowstag.winter"] = { file = "bpn-effects-6", cuts = { { 114.684, 118.216 } }, most = 1, weight = 9 },
	["gatewarden.cry"] = { file = "bpn-effects-6", cuts = { { 118.336, 120.256 }, { 120.376, 122.296 } }, most = 1, weight = 3 },
	["gatewarden.roar"] = { file = "bpn-effects-6", cuts = { { 122.416, 126.036 } }, most = 1, weight = 7 },
	["gatewarden.growl"] = { file = "bpn-effects-6", cuts = { { 126.156, 127.976 }, { 128.096, 129.916 } }, most = 1 },
	["gatewarden.step"] = { file = "bpn-effects-6", cuts = { { 130.036, 130.956 }, { 131.076, 131.996 }, { 132.116, 133.036 } }, most = 2, weight = 2 },
	["gatewarden.grind"] = { file = "bpn-effects-6", cuts = { { 133.156, 134.776 }, { 134.896, 136.516 } }, most = 1, weight = 2 },
	["gatewarden.fist"] = { file = "bpn-effects-6", cuts = { { 136.636, 138.368 }, { 138.488, 140.22 } }, most = 1, weight = 7 },
	["gatewarden.bolt"] = { file = "bpn-effects-6", cuts = { { 140.34, 142.333 }, { 142.453, 144.44 } }, most = 2, weight = 6 },
	["gatewarden.gate"] = { file = "bpn-effects-6", cuts = { { 144.56, 148.392 } }, most = 1, weight = 10 },
	["duskwyrm.cry"] = { file = "bpn-effects-6", cuts = { { 148.512, 150.432 }, { 150.552, 152.472 } }, most = 1, weight = 3 },
	["duskwyrm.roar"] = { file = "bpn-effects-6", cuts = { { 152.592, 156.812 } }, most = 1, weight = 7 },
	["duskwyrm.growl"] = { file = "bpn-effects-6", cuts = { { 156.932, 158.752 }, { 158.872, 160.692 } }, most = 1 },
	["duskwyrm.step"] = { file = "bpn-effects-6", cuts = { { 160.812, 161.532 }, { 161.652, 162.372 }, { 162.492, 163.212 } }, most = 2, weight = 2 },
	["duskwyrm.wings"] = { file = "bpn-effects-6", cuts = { { 163.332, 165.152 }, { 165.272, 167.092 } }, most = 1, weight = 4 },
	["duskwyrm.breath"] = { file = "bpn-effects-6", cuts = { { 167.212, 169.835 } }, most = 1, weight = 7 },
	["duskwyrm.claw"] = { file = "bpn-effects-6", cuts = { { 169.955, 170.977 }, { 171.097, 172.13 } }, most = 1, weight = 5 },
	["duskwyrm.tail"] = { file = "bpn-effects-6", cuts = { { 172.25, 173.343 } }, most = 1, weight = 5 },
	["duskwyrm.dusk"] = { file = "bpn-effects-6", cuts = { { 173.463, 177.695 } }, most = 1, weight = 10 },
	["emblem.lift"] = { file = "bpn-effects-6", cuts = { { 177.815, 178.155 }, { 178.275, 178.615 }, { 178.735, 179.075 } }, most = 2, spare = "loot.take" },
	["emblem.near"] = { file = "bpn-effects-6", cuts = { { 179.195, 179.575 } }, most = 1, gap = 0.12, spare = "ui.near" },
	["emblem.set"] = { file = "bpn-effects-6", cuts = { { 179.695, 180.665 }, { 180.785, 181.755 }, { 181.875, 182.845 } }, most = 3, weight = 2, tune = true, spare = "library.gate" },
	["emblem.back"] = { file = "bpn-effects-6", cuts = { { 182.965, 183.505 }, { 183.625, 184.165 } }, most = 2, spare = "ui.close" },
	["emblem.no"] = { file = "bpn-effects-6", cuts = { { 184.285, 184.665 } }, most = 1, gap = 0.15, spare = "ui.no" },
	["emblem.link"] = { file = "bpn-effects-6", cuts = { { 184.785, 185.755 }, { 185.875, 186.845 } }, most = 3, weight = 2, climb = true, spare = "loot.take" },
	["emblem.ring"] = { file = "bpn-effects-6", cuts = { { 186.965, 188.835 } }, most = 1, weight = 5, spare = "forge.power" },
	["emblem.melt"] = { file = "bpn-effects-6", cuts = { { 188.955, 189.435 }, { 189.555, 190.035 }, { 190.155, 190.635 }, { 190.755, 191.235 } }, most = 5, gap = 0.03, spare = "library.pour" },
	["dial.fly"] = { file = "bpn-effects-6", cuts = { { 191.355, 191.735 }, { 191.855, 192.235 }, { 192.355, 192.735 } }, most = 3 },
	["dial.up"] = { file = "bpn-effects-6", cuts = { { 192.855, 193.495 }, { 193.615, 194.255 } }, most = 3, gap = 0.08, spare = "ui.step" },
	["dial.down"] = { file = "bpn-effects-6", cuts = { { 194.375, 194.895 }, { 195.015, 195.535 } }, most = 2, gap = 0.08, spare = "ui.close" },
	["dial.tick"] = { file = "bpn-effects-6", cuts = { { 195.655, 195.73 }, { 195.85, 195.925 }, { 196.045, 196.12 }, { 196.24, 196.315 } }, most = 3, gap = 0.035 },
	["forge.light"] = { file = "bpn-effects-6", cuts = { { 196.435, 197.655 } }, most = 1, weight = 5, tune = true, spare = "forge.rise" },
	["forge.let"] = { file = "bpn-effects-6", cuts = { { 197.775, 198.345 } }, most = 1, spare = "ui.close" },
	["forge.black"] = { file = "bpn-effects-6", cuts = { { 198.465, 199.635 } }, most = 1, weight = 5, spare = "library.dark" },
	["forge.heat"] = { file = "bpn-effects-6", cuts = { { 199.855, 203.855 } }, most = 1, weight = 3, long = true, spare = "fire.crackle" },
	["forge.bellows"] = { file = "bpn-effects-6", cuts = { { 204.095, 204.965 }, { 205.085, 205.955 }, { 206.075, 206.945 } }, most = 2, weight = 3, spare = "library.pour" },
	["forge.hot"] = { file = "bpn-effects-6", cuts = { { 207.065, 208.035 } }, most = 1, weight = 4, tune = true, spare = "ui.ready" },
	["forge.over"] = { file = "bpn-effects-6", cuts = { { 208.155, 209.025 } }, most = 1, weight = 3, spare = "ui.no" },
	["forge.raise"] = { file = "bpn-effects-6", cuts = { { 209.145, 210.015 }, { 210.135, 211.005 } }, most = 1, weight = 3, spare = "library.chain" },
	["forge.drop"] = { file = "bpn-effects-6", cuts = { { 211.125, 211.505 }, { 211.625, 212.005 } }, most = 1, weight = 3, tune = true, spare = "library.leap" },
	["forge.perfect"] = { file = "bpn-effects-6", cuts = { { 212.125, 213.995 }, { 214.115, 215.985 }, { 216.105, 217.975 } }, most = 2, gap = 0.08, weight = 7, spare = "forge.hit" },
	["forge.good"] = { file = "bpn-effects-6", cuts = { { 218.095, 219.315 }, { 219.435, 220.655 }, { 220.775, 221.995 } }, most = 2, gap = 0.08, weight = 6, spare = "forge.hit" },
	["forge.weak"] = { file = "bpn-effects-6", cuts = { { 222.115, 222.835 }, { 222.955, 223.675 } }, most = 2, gap = 0.08, weight = 4, spare = "skill.up" },
	["forge.miss"] = { file = "bpn-effects-6", cuts = { { 223.795, 224.435 }, { 224.555, 225.195 } }, most = 1, gap = 0.1, weight = 4, spare = "ui.no" },
	["forge.glow"] = { file = "bpn-effects-6", cuts = { { 225.315, 226.285 } }, most = 3, gap = 0.05, weight = 2, climb = true, spare = "ui.spark" },
	["forge.crack"] = { file = "bpn-effects-6", cuts = { { 226.405, 227.175 }, { 227.295, 228.065 }, { 228.185, 228.955 } }, most = 3, gap = 0.05, weight = 4, spare = "library.crack" },
	["forge.break"] = { file = "bpn-effects-6", cuts = { { 229.075, 231.195 } }, most = 1, weight = 9, spare = "library.burst" },
	["forge.sizzle"] = { file = "bpn-effects-6", cuts = { { 231.315, 232.985 }, { 233.105, 234.775 }, { 234.895, 236.565 } }, most = 5, gap = 0.04, weight = 3, spare = "library.pour" },
	["forge.simmer"] = { file = "bpn-effects-6", cuts = { { 236.785, 240.785 } }, most = 1, weight = 2, long = true, spare = "fire.crackle" },
	["forge.boil"] = { file = "bpn-effects-6", cuts = { { 241.4472, 245.05 } }, most = 1, weight = 3, long = true, spare = "fire.crackle" },
	["forge.strain"] = { file = "bpn-effects-6", cuts = { { 245.465, 249.465 } }, most = 1, weight = 4, long = true, spare = "seal.hum" },
	["forge.groan"] = { file = "bpn-effects-6", cuts = { { 249.705, 251.075 }, { 251.195, 252.565 }, { 252.685, 254.055 }, { 254.175, 255.545 } }, most = 2, gap = 0.12, weight = 3, spare = "gate.rise" },
	["forge.steam"] = { file = "bpn-effects-6", cuts = { { 255.665, 256.635 }, { 256.755, 257.725 }, { 257.845, 258.815 }, { 258.935, 259.905 } }, most = 3, gap = 0.06, weight = 2, spare = "library.pour" },
	["forge.rivet"] = { file = "bpn-effects-6", cuts = { { 260.025, 260.545 }, { 260.665, 261.185 }, { 261.305, 261.825 } }, most = 3, gap = 0.06, weight = 2, spare = "loot.drop" },
	["forge.climb"] = { file = "bpn-effects-6", cuts = { { 261.945, 263.965 } }, most = 1, weight = 8, tune = true, spare = "forge.rise" },
	["forge.climbShort"] = { file = "bpn-effects-6", cuts = { { 264.085, 265.105 } }, most = 1, weight = 8, tune = true, spare = "library.tug" },
	["forge.cool"] = { file = "bpn-effects-6", cuts = { { 265.225, 267.945 } }, most = 1, weight = 2, spare = "fire.crackle" },
	["burst.F"] = { file = "bpn-effects-6", cuts = { { 268.065, 269.385 } }, most = 1, weight = 8, spare = "any.boom" },
	["burst.E"] = { file = "bpn-effects-6", cuts = { { 269.505, 271.025 } }, most = 1, weight = 8, spare = "any.boom" },
	["burst.D"] = { file = "bpn-effects-6", cuts = { { 271.145, 272.915 } }, most = 1, weight = 8, spare = "any.boom" },
	["burst.C"] = { file = "bpn-effects-6", cuts = { { 273.035, 275.055 } }, most = 1, weight = 8, spare = "any.boom" },
	["burst.B"] = { file = "bpn-effects-6", cuts = { { 275.175, 277.595 } }, most = 1, weight = 9, spare = "any.boom.big" },
	["burst.A"] = { file = "bpn-effects-6", cuts = { { 277.715, 280.635 } }, most = 1, weight = 9, spare = "any.boom.big" },
	["burst.S"] = { file = "bpn-effects-6", cuts = { { 280.755, 284.275 } }, most = 1, weight = 9, spare = "any.boom.big" },
	["burst.SS"] = { file = "bpn-effects-6", cuts = { { 284.395, 288.815 } }, most = 1, weight = 9, spare = "any.boom.big" },
	["burst.devil"] = { file = "bpn-effects-6", cuts = { { 288.935, 293.755 } }, most = 1, weight = 10, spare = "any.boom.big" },
	["reborn.scene"] = { file = "bpn-effects-6", cuts = { { 293.875, 299.095 } }, most = 2, weight = 10, tune = true, spare = "ui.reborn" },
	["reborn.quill"] = { file = "bpn-effects-6", cuts = { { 299.215, 299.985 }, { 300.105, 300.875 } }, most = 4, gap = 0.05, weight = 6, climb = true, spare = "emblem.set" },
	["ground.earth"] = { file = "bpn-effects-6", cuts = { { 245.465, 249.465 } }, pitch = 0.78, volume = 0.9, most = 1, weight = 3, long = true, spare = "seal.hum" }, -- pieces of forge.strain
	["ground.ink"] = { file = "bpn-effects-6", cuts = { { 241.4472, 245.05 } }, pitch = 0.72, volume = 0.7, most = 1, weight = 3, long = true, spare = "water.trickle" }, -- pieces of forge.boil
	["race.wave"] = { file = "bpn-effects-6", cuts = { { 184.91, 185.755 }, { 186, 186.845 } }, most = 3, gap = 0.05, weight = 6, tune = true, volume = 2.6 }, -- pieces of emblem.link
	["cinderhound.step"] = { file = "bpn-effects-6", cuts = { { 37.077, 37.437 }, { 37.557, 37.917 }, { 38.037, 38.397 } }, most = 3, pitch = 1.26, volume = 0.9 }, -- pieces of cairnhorn.step
	["bonecrawler.ram"] = { file = "bpn-effects-6", cuts = { { 40.357, 41.877 }, { 41.997, 43.517 } }, most = 1, weight = 6, volume = 0.95 }, -- pieces of cairnhorn.ram
	["bonecrawler.charge"] = { file = "bpn-effects-6", cuts = { { 38.517, 40.237 } }, most = 1, weight = 4, volume = 0.95 }, -- pieces of cairnhorn.charge
	["bonecrawler.step"] = { file = "bpn-effects-6", cuts = { { 37.077, 37.437 }, { 37.557, 37.917 }, { 38.037, 38.397 } }, most = 3, volume = 0.95 }, -- pieces of cairnhorn.step
	["bonecrawler.bones"] = { file = "bpn-effects-6", cuts = { { 58.016, 59.236 }, { 59.356, 60.576 } }, most = 1, volume = 0.95 }, -- pieces of shardtail.skitter
	["bonecrawler.bone"] = { file = "bpn-effects-6", cuts = { { 58.016, 59.236 }, { 59.356, 60.576 } }, most = 1, volume = 0.95 }, -- pieces of shardtail.skitter
	["bonecrawler.ribs"] = { file = "bpn-effects-6", cuts = { { 43.637, 45.444 } }, most = 1, weight = 5, volume = 0.95 }, -- pieces of cairnhorn.stones
	["bonecrawler.skull"] = { file = "bpn-effects-6", cuts = { { 40.357, 41.877 }, { 41.997, 43.517 } }, most = 1, weight = 6, volume = 0.95 }, -- pieces of cairnhorn.ram
	["gloombat.cry"] = { file = "bpn-effects-6", cuts = { { 3.08, 4.2 }, { 4.32, 5.44 } }, most = 1, weight = 3, pitch = 1.24, volume = 0.9 }, -- pieces of tollwing.cry
	["gloombat.roar"] = { file = "bpn-effects-6", cuts = { { 5.56, 8.18 } }, most = 1, weight = 7, pitch = 1.24, volume = 0.9 }, -- pieces of tollwing.roar
	["gloombat.growl"] = { file = "bpn-effects-6", cuts = { { 8.3, 9.42 }, { 9.54, 10.66 } }, most = 1, pitch = 1.24, volume = 0.9 }, -- pieces of tollwing.growl
	["gloombat.wings"] = { file = "bpn-effects-6", cuts = { { 11.66, 12.68 }, { 12.8, 13.82 } }, most = 1, pitch = 1.24, volume = 0.9 }, -- pieces of tollwing.wings
	["gloombat.screech"] = { file = "bpn-effects-6", cuts = { { 19.42, 20.657 }, { 20.777, 21.925 } }, most = 1, weight = 3, pitch = 1.24, volume = 0.9 }, -- pieces of tollwing.screech
	["gloombat.flap"] = { file = "bpn-effects-6", cuts = { { 11.66, 12.68 }, { 12.8, 13.82 } }, most = 1, pitch = 1.24, volume = 0.9 }, -- pieces of tollwing.wings
	["gloombat.flutter"] = { file = "bpn-effects-6", cuts = { { 11.66, 12.68 }, { 12.8, 13.82 } }, most = 1, pitch = 1.24, volume = 0.9 }, -- pieces of tollwing.wings
	["gloombat.shriek"] = { file = "bpn-effects-6", cuts = { { 19.42, 20.657 }, { 20.777, 21.925 } }, most = 1, weight = 3, pitch = 1.24, volume = 0.9 }, -- pieces of tollwing.screech
	["hellmaw.jaws"] = { file = "bpn-effects-6", cuts = { { 86.328, 87.26 }, { 87.38, 88.313 } }, most = 1, weight = 5, pitch = 0.92 }, -- pieces of drownlight.jaws
	["hellmaw.jaw"] = { file = "bpn-effects-6", cuts = { { 86.328, 87.26 }, { 87.38, 88.313 } }, most = 1, weight = 5, pitch = 0.92 }, -- pieces of drownlight.jaws
	["hellmaw.swallow"] = { file = "bpn-effects-6", cuts = { { 88.433, 90.053 } }, most = 1, weight = 3, pitch = 0.92 }, -- pieces of drownlight.dive
	["veilstalker.breath"] = { file = "bpn-effects-6", cuts = { { 107.165, 108.585 }, { 108.705, 110.125 } }, most = 1, pitch = 0.88 }, -- pieces of hollowstag.breath
	["veilstalker.mist"] = { file = "bpn-effects-6", cuts = { { 107.165, 108.585 }, { 108.705, 110.125 } }, most = 1, pitch = 0.88 }, -- pieces of hollowstag.breath
	["veilstalker.ghosts"] = { file = "bpn-effects-6", cuts = { { 112.391, 114.564 } }, most = 1, weight = 3, pitch = 0.88 }, -- pieces of hollowstag.ghosts
	["veilstalker.antler"] = { file = "bpn-effects-6", cuts = { { 110.245, 111.198 }, { 111.318, 112.271 } }, most = 1, weight = 3, pitch = 0.88 }, -- pieces of hollowstag.antler
	["veilstalker.antlers"] = { file = "bpn-effects-6", cuts = { { 110.245, 111.198 }, { 111.318, 112.271 } }, most = 1, weight = 3, pitch = 0.88 }, -- pieces of hollowstag.antler
	["veilstalker.step"] = { file = "bpn-effects-6", cuts = { { 103.825, 104.205 }, { 104.325, 104.705 }, { 104.825, 105.205 } }, most = 3, pitch = 0.88 }, -- pieces of hollowstag.step
	["archdrake.wings"] = { file = "bpn-effects-6", cuts = { { 163.332, 165.152 }, { 165.272, 167.092 } }, most = 1, weight = 4, pitch = 0.9 }, -- pieces of duskwyrm.wings
	["archdrake.claw"] = { file = "bpn-effects-6", cuts = { { 169.955, 170.977 }, { 171.097, 172.13 } }, most = 1, weight = 5, pitch = 0.9 }, -- pieces of duskwyrm.claw
	["archdrake.tail"] = { file = "bpn-effects-6", cuts = { { 172.25, 173.343 } }, most = 1, weight = 5, pitch = 0.9 }, -- pieces of duskwyrm.tail
	["archdrake.step"] = { file = "bpn-effects-6", cuts = { { 160.812, 161.532 }, { 161.652, 162.372 }, { 162.492, 163.212 } }, most = 2, weight = 2, pitch = 0.9 }, -- pieces of duskwyrm.step
	["colossus.step"] = { file = "bpn-effects-6", cuts = { { 130.036, 130.956 }, { 131.076, 131.996 }, { 132.116, 133.036 } }, most = 2, weight = 2, pitch = 0.84, volume = 1.05 }, -- pieces of gatewarden.step
	["colossus.fist"] = { file = "bpn-effects-6", cuts = { { 136.636, 138.368 }, { 138.488, 140.22 } }, most = 1, weight = 7, pitch = 0.84, volume = 1.05 }, -- pieces of gatewarden.fist
	["colossus.grind"] = { file = "bpn-effects-6", cuts = { { 133.156, 134.776 }, { 134.896, 136.516 } }, most = 1, weight = 2, pitch = 0.84, volume = 1.05 }, -- pieces of gatewarden.grind
	["colossus.chain"] = { file = "bpn-effects-6", cuts = { { 1, 1.92 }, { 2.04, 2.96 } }, most = 1, pitch = 0.84, volume = 1.05 }, -- pieces of emberhound.chain
	["colossus.chains"] = { file = "bpn-effects-6", cuts = { { 1, 1.92 }, { 2.04, 2.96 } }, most = 1, pitch = 0.84, volume = 1.05 }, -- pieces of emberhound.chain
	["colossus.quake"] = { file = "bpn-effects-6", cuts = { { 45.564, 48.996 } }, most = 1, weight = 9, pitch = 0.84, volume = 1.05 }, -- pieces of cairnhorn.quake
	["colossus.stones"] = { file = "bpn-effects-6", cuts = { { 43.637, 45.444 } }, most = 1, weight = 5, pitch = 0.84, volume = 1.05 }, -- pieces of cairnhorn.stones
	["old.deadweight.rubble"] = { file = "bpn-effects-6", cuts = { { 43.637, 45.444 } }, most = 1, weight = 5, pitch = 0.9, volume = 0.7 }, -- pieces of cairnhorn.stones
	["old.deadweight.pebble"] = { file = "bpn-effects-6", cuts = { { 130.036, 130.956 }, { 131.076, 131.996 }, { 132.116, 133.036 } }, most = 2, weight = 2 }, -- pieces of gatewarden.step
	["old.deadweight.tear"] = { file = "bpn-effects-6", cuts = { { 45.564, 48.996 } }, most = 1, weight = 9, volume = 0.9 }, -- pieces of cairnhorn.quake
	["old.halfpast.dial"] = { file = "bpn-effects-6", cuts = { { 133.156, 134.776 }, { 134.896, 136.516 } }, most = 1, weight = 2, pitch = 1.25 }, -- pieces of gatewarden.grind
	["old.halfpast.strike"] = { file = "bpn-effects-6", cuts = { { 25.325, 28.557 } }, most = 1, weight = 9, pitch = 0.9 }, -- pieces of tollwing.knell
	["old.bottomwell.puddle"] = { file = "bpn-effects-6", cuts = { { 88.433, 90.053 } }, most = 1, weight = 3, pitch = 1.2, volume = 0.8 }, -- pieces of drownlight.dive
	["old.bottomwell.deep"] = { file = "bpn-effects-6", cuts = { { 90.173, 93.605 } }, most = 1, weight = 9, pitch = 0.7 }, -- pieces of drownlight.flood
	["old.rimejaw.blizzard"] = { file = "bpn-effects-6", cuts = { { 114.684, 118.216 } }, most = 1, weight = 9, pitch = 0.85 }, -- pieces of hollowstag.winter
	["old.rimejaw.jaws"] = { file = "bpn-effects-6", cuts = { { 86.328, 87.26 }, { 87.38, 88.313 } }, most = 1, weight = 5, pitch = 0.9 }, -- pieces of drownlight.jaws
	["old.snuffwick.bell"] = { file = "bpn-effects-6", cuts = { { 22.045, 23.565 }, { 23.685, 25.205 } }, most = 1, weight = 3, pitch = 0.9 }, -- pieces of tollwing.ring
	["old.snuffwick.drop"] = { file = "bpn-effects-6", cuts = { { 13.94, 16.56 }, { 16.68, 19.3 } }, most = 1, weight = 5, pitch = 0.8 }, -- pieces of tollwing.toll
	["old.snuffwick.crack"] = { file = "bpn-effects-6", cuts = { { 226.405, 227.175 }, { 227.295, 228.065 }, { 228.185, 228.955 } }, most = 3, gap = 0.05, weight = 4, spare = "library.crack", pitch = 0.8 }, -- pieces of forge.crack
	["old.blockquote.fist"] = { file = "bpn-effects-6", cuts = { { 136.636, 138.368 }, { 138.488, 140.22 } }, most = 1, weight = 7, pitch = 1.15 }, -- pieces of gatewarden.fist
}
local effects7: Rows = {
	["deadweight.kid"] = { file = "bpn-effects-7", cuts = { { 1, 2.42 }, { 2.54, 3.96 } }, most = 1, gap = 2, spare = "old.deadweight.kid" },
	["deadweight.cry"] = { file = "bpn-effects-7", cuts = { { 4.08, 5.6 }, { 5.72, 7.24 } }, most = 1, weight = 3, spare = "old.deadweight.cry" },
	["deadweight.roar"] = { file = "bpn-effects-7", cuts = { { 7.36, 10.78 } }, most = 1, weight = 7, spare = "old.deadweight.roar" },
	["deadweight.growl"] = { file = "bpn-effects-7", cuts = { { 10.9, 12.12 }, { 12.24, 13.46 } }, most = 1, spare = "old.deadweight.growl" },
	["deadweight.rubble"] = { file = "bpn-effects-7", cuts = { { 13.58, 15.4 }, { 15.52, 17.34 } }, most = 1, spare = "old.deadweight.rubble" },
	["deadweight.pebble"] = { file = "bpn-effects-7", cuts = { { 17.46, 18.58 }, { 18.7, 19.82 } }, most = 2, weight = 3, spare = "old.deadweight.pebble" },
	["deadweight.claw"] = { file = "bpn-effects-7", cuts = { { 19.94, 21.26 }, { 21.38, 22.7 } }, most = 2, weight = 4, spare = "old.deadweight.claw" },
	["deadweight.pull"] = { file = "bpn-effects-7", cuts = { { 22.82, 24.92 } }, most = 1, weight = 5, spare = "old.deadweight.pull" },
	["deadweight.crush"] = { file = "bpn-effects-7", cuts = { { 25.04, 27.26 }, { 27.38, 29.6 } }, most = 2, weight = 8, spare = "old.deadweight.crush" },
	["deadweight.hole"] = { file = "bpn-effects-7", cuts = { { 29.72, 34.44 } }, most = 1, weight = 7, spare = "old.deadweight.hole" },
	["deadweight.orb"] = { file = "bpn-effects-7", cuts = { { 34.56, 37.98 } }, most = 1, weight = 4, spare = "old.deadweight.orb" },
	["deadweight.laugh"] = { file = "bpn-effects-7", cuts = { { 38.1, 40.12 } }, most = 1, weight = 5, spare = "old.deadweight.laugh" },
	["deadweight.tear"] = { file = "bpn-effects-7", cuts = { { 40.24, 44.56 } }, most = 1, weight = 6, spare = "old.deadweight.tear" },
	["deadweight.shut"] = { file = "bpn-effects-7", cuts = { { 44.68, 45.6 } }, most = 1, weight = 6, spare = "old.deadweight.shut" },
	["deadweight.burst"] = { file = "bpn-effects-7", cuts = { { 45.72, 49.54 } }, most = 1, weight = 10, spare = "old.deadweight.burst" },
	["halfpast.kid"] = { file = "bpn-effects-7", cuts = { { 49.66, 51.08 }, { 51.2, 52.62 } }, most = 1, gap = 2, spare = "old.halfpast.kid" },
	["halfpast.cry"] = { file = "bpn-effects-7", cuts = { { 52.74, 54.16 }, { 54.28, 55.7 } }, most = 1, weight = 3, spare = "old.halfpast.cry" },
	["halfpast.roar"] = { file = "bpn-effects-7", cuts = { { 55.82, 58.94 } }, most = 1, weight = 7, spare = "old.halfpast.roar" },
	["halfpast.growl"] = { file = "bpn-effects-7", cuts = { { 59.06, 60.18 }, { 60.3, 61.42 } }, most = 1, spare = "old.halfpast.growl" },
	["halfpast.tick"] = { file = "bpn-effects-7", cuts = { { 61.54, 61.76 }, { 61.88, 62.1 }, { 62.22, 62.44 } }, most = 2, spare = "old.halfpast.tick" },
	["halfpast.tock"] = { file = "bpn-effects-7", cuts = { { 62.56, 62.82 }, { 62.94, 63.2 }, { 63.32, 63.58 } }, most = 2, spare = "old.halfpast.tock" },
	["halfpast.stop"] = { file = "bpn-effects-7", cuts = { { 63.7, 65.02 } }, most = 1, weight = 4, spare = "old.halfpast.stop" },
	["halfpast.hand"] = { file = "bpn-effects-7", cuts = { { 65.14, 66.16 }, { 66.28, 67.3 } }, most = 2, weight = 4, spare = "old.halfpast.hand" },
	["halfpast.freeze"] = { file = "bpn-effects-7", cuts = { { 67.42, 69.54 } }, most = 1, weight = 7, spare = "old.halfpast.freeze" },
	["halfpast.dial"] = { file = "bpn-effects-7", cuts = { { 69.66, 72.48 } }, most = 1, weight = 5, spare = "old.halfpast.dial" },
	["halfpast.stick"] = { file = "bpn-effects-7", cuts = { { 72.6, 73.47 }, { 73.59, 74.46 }, { 74.58, 75.45 } }, most = 4, gap = 0.04, weight = 3, spare = "old.halfpast.stick" },
	["halfpast.strike"] = { file = "bpn-effects-7", cuts = { { 75.57, 79.19 } }, most = 1, weight = 9, spare = "old.halfpast.strike" },
	["halfpast.break"] = { file = "bpn-effects-7", cuts = { { 79.31, 81.93 } }, most = 1, weight = 8, spare = "old.halfpast.break" },
	["strikethrough.kid"] = { file = "bpn-effects-7", cuts = { { 82.05, 83.47 }, { 83.59, 85.01 } }, most = 1, gap = 2, spare = "old.strikethrough.kid" },
	["strikethrough.cry"] = { file = "bpn-effects-7", cuts = { { 85.13, 86.45 }, { 86.57, 87.89 } }, most = 1, weight = 3, spare = "old.strikethrough.cry" },
	["strikethrough.roar"] = { file = "bpn-effects-7", cuts = { { 88.01, 90.93 } }, most = 1, weight = 7, spare = "old.strikethrough.roar" },
	["strikethrough.growl"] = { file = "bpn-effects-7", cuts = { { 91.05, 92.17 }, { 92.29, 93.41 } }, most = 1, spare = "old.strikethrough.growl" },
	["strikethrough.draw"] = { file = "bpn-effects-7", cuts = { { 93.53, 94.55 }, { 94.67, 95.69 } }, most = 1, weight = 3, spare = "old.strikethrough.draw" },
	["strikethrough.cut"] = { file = "bpn-effects-7", cuts = { { 95.81, 96.28 }, { 96.4, 96.87 }, { 96.99, 97.46 }, { 97.58, 98.05 } }, most = 5, gap = 0.03, spare = "old.strikethrough.cut" },
	["strikethrough.slash"] = { file = "bpn-effects-7", cuts = { { 98.17, 99.59 }, { 99.71, 101.13 } }, most = 2, weight = 5, spare = "old.strikethrough.slash" },
	["strikethrough.strike"] = { file = "bpn-effects-7", cuts = { { 101.25, 103.37 } }, most = 1, weight = 7, spare = "old.strikethrough.strike" },
	["strikethrough.swords"] = { file = "bpn-effects-7", cuts = { { 103.49, 105.81 } }, most = 1, weight = 5, spare = "old.strikethrough.swords" },
	["strikethrough.cuts"] = { file = "bpn-effects-7", cuts = { { 105.93, 108.25 } }, most = 1, weight = 5, spare = "old.strikethrough.cuts" },
	["strikethrough.line"] = { file = "bpn-effects-7", cuts = { { 108.37, 111.79 } }, most = 1, weight = 10, spare = "old.strikethrough.line" },
	["quillflock.kid"] = { file = "bpn-effects-7", cuts = { { 111.91, 113.33 }, { 113.45, 114.87 } }, most = 1, gap = 2, spare = "old.quillflock.kid" },
	["quillflock.cry"] = { file = "bpn-effects-7", cuts = { { 114.99, 116.21 }, { 116.33, 117.55 } }, most = 1, weight = 3, spare = "old.quillflock.cry" },
	["quillflock.roar"] = { file = "bpn-effects-7", cuts = { { 117.67, 120.69 } }, most = 1, weight = 7, spare = "old.quillflock.roar" },
	["quillflock.growl"] = { file = "bpn-effects-7", cuts = { { 120.81, 121.93 }, { 122.05, 123.17 } }, most = 1, spare = "old.quillflock.growl" },
	["quillflock.caw"] = { file = "bpn-effects-7", cuts = { { 123.29, 123.91 }, { 124.03, 124.65 }, { 124.77, 125.39 }, { 125.51, 126.13 } }, most = 3, gap = 0.08, spare = "old.quillflock.caw" },
	["quillflock.feathers"] = { file = "bpn-effects-7", cuts = { { 126.25, 127.77 }, { 127.89, 129.41 } }, most = 2, spare = "old.quillflock.feathers" },
	["quillflock.talons"] = { file = "bpn-effects-7", cuts = { { 129.53, 130.55 }, { 130.67, 131.69 } }, most = 2, weight = 4, spare = "old.quillflock.talons" },
	["quillflock.quills"] = { file = "bpn-effects-7", cuts = { { 131.81, 132.93 }, { 133.05, 134.17 } }, most = 2, weight = 3, spare = "old.quillflock.quills" },
	["quillflock.swarm"] = { file = "bpn-effects-7", cuts = { { 134.29, 137.91 } }, most = 1, weight = 6, spare = "old.quillflock.swarm" },
	["quillflock.wings"] = { file = "bpn-effects-7", cuts = { { 138.03, 139.45 }, { 139.57, 140.99 } }, most = 2, weight = 4, spare = "old.quillflock.wings" },
	["quillflock.moon"] = { file = "bpn-effects-7", cuts = { { 141.11, 145.33 } }, most = 1, weight = 7, spare = "old.quillflock.moon" },
	["quillflock.burst"] = { file = "bpn-effects-7", cuts = { { 145.45, 148.47 } }, most = 1, weight = 9, spare = "old.quillflock.burst" },
	["bottomwell.kid"] = { file = "bpn-effects-7", cuts = { { 148.59, 150.01 }, { 150.13, 151.55 } }, most = 1, gap = 2, spare = "old.bottomwell.kid" },
	["bottomwell.cry"] = { file = "bpn-effects-7", cuts = { { 151.67, 153.29 }, { 153.41, 155.03 } }, most = 1, weight = 3, spare = "old.bottomwell.cry" },
	["bottomwell.roar"] = { file = "bpn-effects-7", cuts = { { 155.15, 158.37 } }, most = 1, weight = 7, spare = "old.bottomwell.roar" },
	["bottomwell.growl"] = { file = "bpn-effects-7", cuts = { { 158.49, 159.71 }, { 159.83, 161.05 } }, most = 1, spare = "old.bottomwell.growl" },
	["bottomwell.puddle"] = { file = "bpn-effects-7", cuts = { { 161.17, 162.29 }, { 162.41, 163.53 } }, most = 2, spare = "old.bottomwell.puddle" },
	["bottomwell.rise"] = { file = "bpn-effects-7", cuts = { { 163.65, 164.97 } }, most = 1, weight = 3, spare = "old.bottomwell.rise" },
	["bottomwell.coil"] = { file = "bpn-effects-7", cuts = { { 165.09, 166.21 }, { 166.33, 167.45 }, { 167.57, 168.69 } }, most = 3, weight = 4, spare = "old.bottomwell.coil" },
	["bottomwell.spikes"] = { file = "bpn-effects-7", cuts = { { 168.81, 170.63 }, { 170.75, 172.57 } }, most = 2, weight = 6, spare = "old.bottomwell.spikes" },
	["bottomwell.deep"] = { file = "bpn-effects-7", cuts = { { 172.69, 177.11 } }, most = 1, weight = 6, spare = "old.bottomwell.deep" },
	["bottomwell.ring"] = { file = "bpn-effects-7", cuts = { { 177.23, 179.15 } }, most = 1, weight = 6, spare = "old.bottomwell.ring" },
	["bottomwell.burst"] = { file = "bpn-effects-7", cuts = { { 179.27, 182.29 } }, most = 1, weight = 9, spare = "old.bottomwell.burst" },
	["rimejaw.kid"] = { file = "bpn-effects-7", cuts = { { 182.41, 183.83 }, { 183.95, 185.37 } }, most = 1, gap = 2, spare = "old.rimejaw.kid" },
	["rimejaw.cry"] = { file = "bpn-effects-7", cuts = { { 185.49, 186.91 }, { 187.03, 188.45 } }, most = 1, weight = 3, spare = "old.rimejaw.cry" },
	["rimejaw.roar"] = { file = "bpn-effects-7", cuts = { { 188.57, 191.79 } }, most = 1, weight = 7, spare = "old.rimejaw.roar" },
	["rimejaw.growl"] = { file = "bpn-effects-7", cuts = { { 191.91, 193.13 }, { 193.25, 194.47 } }, most = 1, spare = "old.rimejaw.growl" },
	["rimejaw.crunch"] = { file = "bpn-effects-7", cuts = { { 194.59, 195.71 }, { 195.83, 196.95 } }, most = 1, spare = "old.rimejaw.crunch" },
	["rimejaw.hammer"] = { file = "bpn-effects-7", cuts = { { 197.07, 198.89 }, { 199.01, 200.83 } }, most = 2, weight = 7, spare = "old.rimejaw.hammer" },
	["rimejaw.ice"] = { file = "bpn-effects-7", cuts = { { 200.95, 203.17 } }, most = 1, weight = 6, spare = "old.rimejaw.ice" },
	["rimejaw.blizzard"] = { file = "bpn-effects-7", cuts = { { 203.29, 207.91 } }, most = 1, weight = 5, spare = "old.rimejaw.blizzard" },
	["rimejaw.jaws"] = { file = "bpn-effects-7", cuts = { { 208.03, 209.75 } }, most = 1, weight = 8, spare = "old.rimejaw.jaws" },
	["rimejaw.shatter"] = { file = "bpn-effects-7", cuts = { { 209.87, 212.89 } }, most = 1, weight = 8, spare = "old.rimejaw.shatter" },
	["snuffwick.kid"] = { file = "bpn-effects-7", cuts = { { 213.01, 214.43 }, { 214.55, 215.97 } }, most = 1, gap = 2, spare = "old.snuffwick.kid" },
	["snuffwick.cry"] = { file = "bpn-effects-7", cuts = { { 216.09, 217.71 }, { 217.83, 219.45 } }, most = 1, weight = 3, spare = "old.snuffwick.cry" },
	["snuffwick.roar"] = { file = "bpn-effects-7", cuts = { { 219.57, 222.79 } }, most = 1, weight = 7, spare = "old.snuffwick.roar" },
	["snuffwick.growl"] = { file = "bpn-effects-7", cuts = { { 222.91, 224.13 }, { 224.25, 225.47 } }, most = 1, spare = "old.snuffwick.growl" },
	["snuffwick.out"] = { file = "bpn-effects-7", cuts = { { 225.59, 226.41 }, { 226.53, 227.35 }, { 227.47, 228.29 } }, most = 3, spare = "old.snuffwick.out" },
	["snuffwick.light"] = { file = "bpn-effects-7", cuts = { { 228.41, 229.33 }, { 229.45, 230.37 } }, most = 2, spare = "old.snuffwick.light" },
	["snuffwick.staff"] = { file = "bpn-effects-7", cuts = { { 230.49, 231.41 }, { 231.53, 232.45 } }, most = 2, weight = 3, spare = "old.snuffwick.staff" },
	["snuffwick.bell"] = { file = "bpn-effects-7", cuts = { { 232.57, 235.19 }, { 235.31, 237.93 } }, most = 2, weight = 4, spare = "old.snuffwick.bell" },
	["snuffwick.vortex"] = { file = "bpn-effects-7", cuts = { { 238.05, 241.27 } }, most = 1, weight = 7, spare = "old.snuffwick.vortex" },
	["snuffwick.dark"] = { file = "bpn-effects-7", cuts = { { 241.39, 244.01 } }, most = 1, weight = 6, spare = "old.snuffwick.dark" },
	["snuffwick.ember"] = { file = "bpn-effects-7", cuts = { { 244.13, 244.85 }, { 244.97, 245.69 }, { 245.81, 246.53 } }, most = 4, gap = 0.05, spare = "old.snuffwick.ember" },
	["snuffwick.drop"] = { file = "bpn-effects-7", cuts = { { 246.65, 249.07 } }, most = 1, weight = 8, spare = "old.snuffwick.drop" },
	["snuffwick.crack"] = { file = "bpn-effects-7", cuts = { { 249.19, 250.41 } }, most = 1, weight = 5, spare = "old.snuffwick.crack" },
	["snuffwick.burst"] = { file = "bpn-effects-7", cuts = { { 250.53, 253.95 } }, most = 1, weight = 10, spare = "old.snuffwick.burst" },
	["blockquote.kid"] = { file = "bpn-effects-7", cuts = { { 254.07, 255.49 }, { 255.61, 257.03 } }, most = 1, gap = 2, spare = "old.blockquote.kid" },
	["blockquote.cry"] = { file = "bpn-effects-7", cuts = { { 257.15, 258.37 }, { 258.49, 259.71 } }, most = 1, weight = 3, spare = "old.blockquote.cry" },
	["blockquote.roar"] = { file = "bpn-effects-7", cuts = { { 259.83, 262.95 } }, most = 1, weight = 7, spare = "old.blockquote.roar" },
	["blockquote.growl"] = { file = "bpn-effects-7", cuts = { { 263.07, 264.09 }, { 264.21, 265.23 } }, most = 1, spare = "old.blockquote.growl" },
	["blockquote.cube"] = { file = "bpn-effects-7", cuts = { { 265.35, 265.63 }, { 265.75, 266.03 }, { 266.15, 266.43 }, { 266.55, 266.83 }, { 266.95, 267.23 } }, most = 6, gap = 0.02, spare = "old.blockquote.cube" },
	["blockquote.over"] = { file = "bpn-effects-7", cuts = { { 267.35, 268.37 } }, most = 1, weight = 3, spare = "old.blockquote.over" },
	["blockquote.fist"] = { file = "bpn-effects-7", cuts = { { 268.49, 269.51 }, { 269.63, 270.65 }, { 270.77, 271.79 } }, most = 3, weight = 4, spare = "old.blockquote.fist" },
	["blockquote.sever"] = { file = "bpn-effects-7", cuts = { { 271.91, 274.13 } }, most = 1, weight = 7, spare = "old.blockquote.sever" },
	["blockquote.frame"] = { file = "bpn-effects-7", cuts = { { 274.25, 275.67 } }, most = 1, weight = 3, spare = "old.blockquote.frame" },
	["blockquote.tiles"] = { file = "bpn-effects-7", cuts = { { 275.79, 278.01 } }, most = 1, weight = 5, spare = "old.blockquote.tiles" },
	["blockquote.press"] = { file = "bpn-effects-7", cuts = { { 278.13, 280.15 } }, most = 1, weight = 6, spare = "old.blockquote.press" },
	["blockquote.burst"] = { file = "bpn-effects-7", cuts = { { 280.27, 283.29 } }, most = 1, weight = 9, spare = "old.blockquote.burst" },
	["proofglare.kid"] = { file = "bpn-effects-7", cuts = { { 283.41, 284.83 }, { 284.95, 286.37 } }, most = 1, gap = 2, spare = "old.proofglare.kid" },
	["proofglare.cry"] = { file = "bpn-effects-7", cuts = { { 286.49, 288.21 }, { 288.33, 290.05 } }, most = 1, weight = 3, spare = "old.proofglare.cry" },
	["proofglare.roar"] = { file = "bpn-effects-7", cuts = { { 290.17, 293.39 } }, most = 1, weight = 7, spare = "old.proofglare.roar" },
	["proofglare.growl"] = { file = "bpn-effects-7", cuts = { { 293.51, 294.73 }, { 294.85, 296.07 } }, most = 1, spare = "old.proofglare.growl" },
	["proofglare.blink"] = { file = "bpn-effects-7", cuts = { { 296.19, 296.45 }, { 296.57, 296.83 }, { 296.95, 297.21 }, { 297.33, 297.59 } }, most = 5, gap = 0.03, spare = "old.proofglare.blink" },
	["proofglare.caught"] = { file = "bpn-effects-7", cuts = { { 297.71, 299.03 } }, most = 1, weight = 3, spare = "old.proofglare.caught" },
	["proofglare.stare"] = { file = "bpn-effects-7", cuts = { { 299.15, 300.87 }, { 300.99, 302.71 } }, most = 2, weight = 5, spare = "old.proofglare.stare" },
	["proofglare.ribbon"] = { file = "bpn-effects-7", cuts = { { 302.83, 303.85 }, { 303.97, 304.99 }, { 305.11, 306.13 } }, most = 4, gap = 0.06, spare = "old.proofglare.ribbon" },
	["proofglare.bind"] = { file = "bpn-effects-7", cuts = { { 306.25, 308.27 } }, most = 1, weight = 6, spare = "old.proofglare.bind" },
	["proofglare.open"] = { file = "bpn-effects-7", cuts = { { 308.39, 310.21 } }, most = 1, weight = 5, spare = "old.proofglare.open" },
	["proofglare.sky"] = { file = "bpn-effects-7", cuts = { { 310.33, 314.55 } }, most = 1, weight = 7, spare = "old.proofglare.sky" },
	["proofglare.shut"] = { file = "bpn-effects-7", cuts = { { 314.67, 315.49 } }, most = 1, weight = 7, spare = "old.proofglare.shut" },
	["proofglare.burst"] = { file = "bpn-effects-7", cuts = { { 315.61, 318.83 } }, most = 1, weight = 10, spare = "old.proofglare.burst" },
	["lastword.kid"] = { file = "bpn-effects-7", cuts = { { 318.95, 320.37 }, { 320.49, 321.91 } }, most = 1, gap = 2, spare = "old.lastword.kid" },
	["lastword.cry"] = { file = "bpn-effects-7", cuts = { { 322.03, 323.45 }, { 323.57, 324.99 } }, most = 1, weight = 3, spare = "old.lastword.cry" },
	["lastword.roar"] = { file = "bpn-effects-7", cuts = { { 325.11, 328.43 } }, most = 1, weight = 7, spare = "old.lastword.roar" },
	["lastword.growl"] = { file = "bpn-effects-7", cuts = { { 328.55, 329.77 }, { 329.89, 331.11 } }, most = 1, spare = "old.lastword.growl" },
	["lastword.whisper"] = { file = "bpn-effects-7", cuts = { { 331.23, 333.15 }, { 333.27, 335.19 } }, most = 1, spare = "old.lastword.whisper" },
	["lastword.word"] = { file = "bpn-effects-7", cuts = { { 335.31, 336.28 }, { 336.4, 337.37 }, { 337.49, 338.46 }, { 338.58, 339.55 } }, most = 2, weight = 5, spare = "old.lastword.word" },
	["lastword.shock"] = { file = "bpn-effects-7", cuts = { { 339.67, 341.89 } }, most = 1, weight = 7, spare = "old.lastword.shock" },
	["lastword.rip"] = { file = "bpn-effects-7", cuts = { { 342.01, 343.43 } }, most = 1, weight = 5, spare = "old.lastword.rip" },
	["lastword.scream"] = { file = "bpn-effects-7", cuts = { { 343.55, 346.97 } }, most = 1, weight = 9, spare = "old.lastword.scream" },
	["lastword.letters"] = { file = "bpn-effects-7", cuts = { { 347.09, 349.91 } }, most = 1, weight = 5, spare = "old.lastword.letters" },
	["lastword.stamp"] = { file = "bpn-effects-7", cuts = { { 350.03, 352.95 } }, most = 1, weight = 10, spare = "old.lastword.stamp" },
	["lastword.sew"] = { file = "bpn-effects-7", cuts = { { 353.07, 354.59 } }, most = 1, weight = 3, spare = "old.lastword.sew" },
	["deadweight.aura"] = { file = "bpn-effects-7", cuts = { { 354.81, 358.81 } }, most = 1, long = true, spare = "old.deadweight.aura" },
	["halfpast.aura"] = { file = "bpn-effects-7", cuts = { { 359.15, 363.15 } }, most = 1, long = true, spare = "old.halfpast.aura" },
	["strikethrough.aura"] = { file = "bpn-effects-7", cuts = { { 363.49, 367.49 } }, most = 1, long = true, spare = "old.strikethrough.aura" },
	["quillflock.aura"] = { file = "bpn-effects-7", cuts = { { 367.83, 371.83 } }, most = 1, long = true, spare = "old.quillflock.aura" },
	["bottomwell.aura"] = { file = "bpn-effects-7", cuts = { { 372.17, 376.17 } }, most = 1, long = true, spare = "old.bottomwell.aura" },
	["rimejaw.aura"] = { file = "bpn-effects-7", cuts = { { 376.51, 380.51 } }, most = 1, long = true, spare = "old.rimejaw.aura" },
	["snuffwick.aura"] = { file = "bpn-effects-7", cuts = { { 380.85, 384.85 } }, most = 1, long = true, spare = "old.snuffwick.aura" },
	["blockquote.aura"] = { file = "bpn-effects-7", cuts = { { 385.19, 389.19 } }, most = 1, long = true, spare = "old.blockquote.aura" },
	["proofglare.aura"] = { file = "bpn-effects-7", cuts = { { 389.53, 393.53 } }, most = 1, long = true, spare = "old.proofglare.aura" },
	["lastword.aura"] = { file = "bpn-effects-7", cuts = { { 393.87, 397.87 } }, most = 1, long = true, spare = "old.lastword.aura" },
	["deadweight.step"] = { file = "bpn-effects-7", cuts = { { 398.11, 398.55 }, { 398.67, 399.11 } }, most = 2, gap = 0.08, spare = "old.deadweight.step" },
	["halfpast.step"] = { file = "bpn-effects-7", cuts = { { 399.23, 399.67 }, { 399.79, 400.23 } }, most = 2, gap = 0.08, spare = "old.halfpast.step" },
	["strikethrough.step"] = { file = "bpn-effects-7", cuts = { { 400.35, 400.79 }, { 400.91, 401.35 } }, most = 2, gap = 0.08, spare = "old.strikethrough.step" },
	["quillflock.step"] = { file = "bpn-effects-7", cuts = { { 401.47, 401.91 }, { 402.03, 402.47 } }, most = 2, gap = 0.08, spare = "old.quillflock.step" },
	["bottomwell.step"] = { file = "bpn-effects-7", cuts = { { 402.59, 403.03 }, { 403.15, 403.59 } }, most = 2, gap = 0.08, spare = "old.bottomwell.step" },
	["rimejaw.step"] = { file = "bpn-effects-7", cuts = { { 403.71, 404.15 }, { 404.27, 404.71 } }, most = 2, gap = 0.08, spare = "old.rimejaw.step" },
	["snuffwick.step"] = { file = "bpn-effects-7", cuts = { { 404.83, 405.27 }, { 405.39, 405.83 } }, most = 2, gap = 0.08, spare = "old.snuffwick.step" },
	["blockquote.step"] = { file = "bpn-effects-7", cuts = { { 405.95, 406.39 }, { 406.51, 406.95 } }, most = 2, gap = 0.08, spare = "old.blockquote.step" },
	["proofglare.step"] = { file = "bpn-effects-7", cuts = { { 407.07, 407.51 }, { 407.63, 408.07 } }, most = 2, gap = 0.08, spare = "old.proofglare.step" },
	["lastword.step"] = { file = "bpn-effects-7", cuts = { { 408.19, 408.63 }, { 408.75, 409.19 } }, most = 2, gap = 0.08, spare = "old.lastword.step" },
	["aura.bass"] = { file = "bpn-effects-7", cuts = { { 409.31, 410.48 } }, most = 2, gap = 0.1, weight = 2, tune = true, spare = "old.aura.bass" },
	["aura.tap"] = { file = "bpn-effects-7", cuts = { { 410.6, 411.12 } }, most = 2, gap = 0.1, weight = 2, tune = true, spare = "old.aura.tap" },
	["deadweight.transform"] = { file = "bpn-effects-7", cuts = { { 22.82, 24.92 } }, pitch = 1.269, volume = 1, most = 1, weight = 8, tune = true, spare = "devil.turn", also = { { at = 1, name = "deadweight.shut", pitch = 0.703, volume = 0.8 } } }, -- pieces of deadweight.pull
	["deadweight.risen"] = { file = "bpn-effects-7", cuts = { { 45.72, 49.54 } }, pitch = 1.12, volume = 0.9, most = 1, weight = 10, tune = true, spare = "devil.risen", also = { { at = 0.03, name = "devil.risen", volume = 0.55 } } }, -- pieces of deadweight.burst
	["halfpast.transform"] = { file = "bpn-effects-7", cuts = { { 69.66, 72.48 } }, pitch = 1.581, volume = 1, most = 1, weight = 8, tune = true, spare = "devil.turn", also = { { at = 1, name = "halfpast.tock", pitch = 0.625, volume = 0.8 } } }, -- pieces of halfpast.dial
	["halfpast.risen"] = { file = "bpn-effects-7", cuts = { { 75.57, 79.19 } }, pitch = 1, volume = 0.9, most = 1, weight = 10, tune = true, spare = "devil.risen", also = { { at = 0.03, name = "devil.risen", volume = 0.55 } } }, -- pieces of halfpast.strike
	["strikethrough.transform"] = { file = "bpn-effects-7", cuts = { { 105.93, 108.25 } }, pitch = 1.144, volume = 1, most = 1, weight = 8, tune = true, spare = "devil.turn", also = { { at = 1, name = "strikethrough.draw", pitch = 1.016, volume = 0.8 } } }, -- pieces of strikethrough.cuts
	["strikethrough.risen"] = { file = "bpn-effects-7", cuts = { { 101.25, 103.37 } }, pitch = 1, volume = 0.9, most = 1, weight = 10, tune = true, spare = "devil.risen", also = { { at = 0.03, name = "devil.risen", volume = 0.55 } } }, -- pieces of strikethrough.strike
	["quillflock.transform"] = { file = "bpn-effects-7", cuts = { { 134.29, 137.91 } }, pitch = 1.363, volume = 1, most = 1, weight = 8, tune = true, spare = "devil.turn", also = { { at = 1, name = "quillflock.wings", pitch = 0.781, volume = 0.8 } } }, -- pieces of quillflock.swarm
	["quillflock.risen"] = { file = "bpn-effects-7", cuts = { { 145.45, 148.47 } }, pitch = 1, volume = 0.9, most = 1, weight = 10, tune = true, spare = "devil.risen", also = { { at = 0.03, name = "devil.risen", volume = 0.55 } } }, -- pieces of quillflock.burst
	["bottomwell.transform"] = { file = "bpn-effects-7", cuts = { { 163.65, 164.97 } }, pitch = 0.75, volume = 1, most = 1, weight = 8, tune = true, spare = "devil.turn", also = { { at = 1, name = "bottomwell.puddle", pitch = 0.625, volume = 0.8 } } }, -- pieces of bottomwell.rise
	["bottomwell.risen"] = { file = "bpn-effects-7", cuts = { { 179.27, 182.29 } }, pitch = 1, volume = 0.9, most = 1, weight = 10, tune = true, spare = "devil.risen", also = { { at = 0.03, name = "devil.risen", volume = 0.55 } } }, -- pieces of bottomwell.burst
	["rimejaw.transform"] = { file = "bpn-effects-7", cuts = { { 200.95, 203.17 } }, pitch = 0.906, volume = 1, most = 1, weight = 8, tune = true, spare = "devil.turn", also = { { at = 1, name = "rimejaw.crunch", pitch = 0.664, volume = 0.8 } } }, -- pieces of rimejaw.ice
	["rimejaw.risen"] = { file = "bpn-effects-7", cuts = { { 209.87, 212.89 } }, pitch = 1, volume = 0.9, most = 1, weight = 10, tune = true, spare = "devil.risen", also = { { at = 0.03, name = "devil.risen", volume = 0.55 } } }, -- pieces of rimejaw.shatter
	["snuffwick.transform"] = { file = "bpn-effects-7", cuts = { { 241.39, 244.01 } }, pitch = 0.956, volume = 1, most = 1, weight = 8, tune = true, spare = "devil.turn", also = { { at = 1, name = "snuffwick.out", pitch = 0.625, volume = 0.8 } } }, -- pieces of snuffwick.dark
	["snuffwick.risen"] = { file = "bpn-effects-7", cuts = { { 250.53, 253.95 } }, pitch = 1, volume = 0.9, most = 1, weight = 10, tune = true, spare = "devil.risen", also = { { at = 0.03, name = "devil.risen", volume = 0.55 } } }, -- pieces of snuffwick.burst
	["blockquote.transform"] = { file = "bpn-effects-7", cuts = { { 275.79, 278.01 } }, pitch = 1.156, volume = 1, most = 1, weight = 8, tune = true, spare = "devil.turn", also = { { at = 1, name = "blockquote.cube", pitch = 0.625, volume = 0.8 } } }, -- pieces of blockquote.tiles
	["blockquote.risen"] = { file = "bpn-effects-7", cuts = { { 280.27, 283.29 } }, pitch = 1, volume = 0.9, most = 1, weight = 10, tune = true, spare = "devil.risen", also = { { at = 0.03, name = "devil.risen", volume = 0.55 } } }, -- pieces of blockquote.burst
	["proofglare.transform"] = { file = "bpn-effects-7", cuts = { { 306.25, 308.27 } }, pitch = 0.925, volume = 1, most = 1, weight = 8, tune = true, spare = "devil.turn", also = { { at = 1, name = "proofglare.shut", pitch = 0.781, volume = 0.8 } } }, -- pieces of proofglare.bind
	["proofglare.risen"] = { file = "bpn-effects-7", cuts = { { 315.61, 318.83 } }, pitch = 1.05, volume = 0.9, most = 1, weight = 10, tune = true, spare = "devil.risen", also = { { at = 0.03, name = "devil.risen", volume = 0.55 } } }, -- pieces of proofglare.burst
	["lastword.transform"] = { file = "bpn-effects-7", cuts = { { 347.09, 349.91 } }, pitch = 1.581, volume = 1, most = 1, weight = 8, tune = true, spare = "devil.turn", also = { { at = 1, name = "lastword.word", pitch = 0.625, volume = 0.8 } } }, -- pieces of lastword.letters
	["lastword.risen"] = { file = "bpn-effects-7", cuts = { { 350.03, 352.95 } }, pitch = 1, volume = 0.9, most = 1, weight = 10, tune = true, spare = "devil.risen", also = { { at = 0.03, name = "devil.risen", volume = 0.55 } } }, -- pieces of lastword.stamp
	["deadweight.crush.big"] = { file = "bpn-effects-7", cuts = { { 25.04, 27.26 }, { 27.38, 29.6 } }, pitch = 0.84, volume = 1.15, most = 1, weight = 9, spare = "old.deadweight.crush", also = { { at = 0.02, name = "deadweight.shut", pitch = 0.75, volume = 0.9 } } }, -- pieces of deadweight.crush
}

local list: Rows = {}
for _, rows in { effects1, effects2, effects3, effects4, effects5, effects6, effects7 } do
	for name, row in rows do
		list[name] = row
	end
end

return {
	-- The asset id of each uploaded file, like "rbxassetid://123". While one is empty the game looks for a Sound with
	-- that name in Workspace or SoundService.
	files = {
		["bpn-effects-1"] = "rbxassetid://97437670239616",
		["bpn-effects-2"] = "rbxassetid://122236221882240",
		["bpn-effects-3"] = "rbxassetid://92739161198431",
		["bpn-effects-4"] = "rbxassetid://124918135539942",
		["bpn-effects-5"] = "rbxassetid://121116460464999",
		["bpn-effects-6"] = "rbxassetid://76081289850599",
		["bpn-effects-7"] = "rbxassetid://80833843623055",
		["bpn-places"] = "rbxassetid://75071585407401",
		["bpn-music-1"] = "",
		["bpn-music-2"] = "",
		["bpn-music-3"] = "",
		["bpn-music-4"] = "",
		["bpn-music-5"] = "rbxassetid://78081941018620",
		["bpn-music-6"] = "rbxassetid://98933854314966",
		["bpn-music-7"] = "rbxassetid://87342354951727",
	} :: { [string]: string },

	list = list,

	-- These begin with a run-up, but are only played on the moment of a blow: seconds to leave out, for each cut.
	late = {
		["amberhorn.toss"] = { 0.098, 0.103, 0.108 },
		["auroraCaster.aurora"] = { 0.282, 0.317 },
		["cinderhound.dash"] = { 0.058, 0.053, 0.063 },
		["cinderhound.flame"] = { 0.078 },
		["crease.roll"] = { 0.108 },
		["diverGuard.drop"] = { 0.497 },
		["fire.roar"] = { 0.103, 0.178 },
		["fire.sweep"] = { 0.208, 0.203, 0.198 },
		["furnaceGuard.roar"] = { 0.103, 0.178 },
		["gloombat.blades"] = { 0.078 },
		["kilnjaw.crumble"] = { 0.108 },
		["kiteDuke.stab"] = { 0.073, 0.073, 0.073, 0.073 },
		["millGuard.sweep"] = { 0.208, 0.203, 0.198 },
		["millGuard.whirl"] = { 0.208, 0.203, 0.198 },
		["overlord.claw"] = { 0.108, 0.113 },
		["overlord.wave"] = { 0.232 },
		["page.get"] = { 0.063 },
		["stoker.swing"] = { 0.208, 0.203, 0.198 },
		["weathervaneRook.arrow"] = { 0.173, 0.173, 0.173 },
		["weathervaneRook.spin"] = { 0.208, 0.203, 0.198 },
		["windRunner.rush"] = { 0.058, 0.053, 0.063 },
	} :: { [string]: { number } },

	-- Creatures may call a sound "<their id>.<word>", their animations just "<word>". These are the words.
	-- Each creature gets its own pitch.
	words = {
		hammer = "life.hammer",
		anvil = "life.hammer",
		smith = "life.hammer",
		bird = "life.bird",
		birds = "life.bird",
		duck = "life.bird",
		ducks = "life.bird",
		quack = "life.bird",
		flutter = "life.flutter",
		flock = "life.flutter",
		["world.wings"] = "life.flutter",
		creak = "life.creak",
		creaks = "life.creak",
		mill = "life.creak",
		hinge = "life.creak",
		windchime = "life.chime",
		chimes = "life.chime",
		flag = "life.flag",
		flags = "life.flag",
		banner = "life.flag",
		sail = "life.flag",
		murmur = "life.murmur",
		talk = "life.murmur",
		people = "life.murmur",
		cat = "life.cat",
		meow = "life.cat",
		shout = "foe.shout",
		yell = "foe.shout",
		hello = "foe.shout",
		hurt = "foe.hurt",
		ow = "foe.hurt",
		["end"] = "foe.end",
		faint = "foe.end",
		dark = "any.dark",
		hush = "any.dark",
		gloom = "any.dark",
		snuff = "any.snuff",
		out = "any.snuff",
		cough = "any.cough",
		chuff = "any.cough",
		puffs = "any.cough",
		chimney = "any.cough",
		scuttle = "any.scuttle",
		skitter = "any.scuttle",
		crawl = "any.scuttle",
		run = "any.scuttle",
		crumble = "any.roll",
		roll = "any.roll",
		rolling = "any.roll",
		tumble = "any.roll",
		barrel = "any.roll",
		cool = "glass.cool",
		cooling = "glass.cool",
		gargle = "any.boil",
		boil = "any.boil",
		simmer = "any.boil",
		brew = "any.boil",
		clang = "any.clang",
		clank = "any.clang",
		anchor = "any.clang",
		helmet = "any.clang",
		sword = "any.clang",
		armor = "any.clang",
		armour = "any.clang",
		crash = "any.crash",
		smash = "any.crash",
		wreck = "any.crash",
		heave = "any.heave",
		lift = "any.heave",
		pull = "any.heave",
		tug = "any.heave",
		grunt = "any.heave",
		haul = "any.heave",
		open = "any.shut",
		shut = "any.shut",
		close = "any.shut",
		door = "any.shut",
		fold = "any.shut",
		box = "any.shut",
		lid = "any.shut",
		slide = "any.slide",
		scrape = "any.slide",
		drag = "any.slide",
		glide = "any.slide",
		skid = "any.slide",
		inhale = "any.breath",
		breath = "any.breath",
		blow = "any.breath",
		puff = "any.breath",
		sigh = "any.breath",
		sleep = "any.breath",
		snore = "any.breath",
		note = "any.note",
		sing = "any.note",
		hum = "any.note",
		tone = "any.note",
		step = "foe.step",
		steps = "foe.step",
		tap = "any.tap",
		tick = "any.tap",
		click = "any.tap",
		peck = "any.tap",
		bell = "any.bell",
		chime = "any.bell",
		ring = "any.bell",
		toll = "any.bell",
		bigbell = "any.bell.big",
		gong = "any.bell.big",
		["ultimate.eye"] = "any.bell.big",
		["ultimate.open"] = "book.open",
		["ultimate.dive"] = "library.flare",
		fall = "any.fall",
		dive = "any.fall",
		drop = "any.fall",
		dropping = "any.fall",
		plunge = "any.fall",
		whoosh = "any.swing",
		swing = "any.swing",
		sweep = "any.swing",
		whirl = "any.swing",
		spin = "any.swing",
		tail = "any.swing",
		turn = "any.swing",
		ship = "any.swing",
		arm = "any.swing",
		boom = "any.boom",
		drum = "any.boom",
		beat = "any.boom",
		hull = "any.boom",
		bang = "any.boom",
		bigdrum = "any.boom.big",
		bigboom = "any.boom.big",
		blast = "any.boom.big",
		explode = "any.boom.big",
		jump = "any.jump",
		leap = "any.jump",
		hop = "any.jump",
		bounce = "any.jump",
		spring = "any.jump",
		plank = "any.stick",
		catch = "any.stick",
		stick = "any.stick",
		sticks = "any.stick",
		knock = "any.stick",
		wood = "any.stick",
		claw = "any.stick",
		clack = "any.stick",
		throw = "any.throw",
		toss = "any.throw",
		lob = "any.throw",
		fling = "any.throw",
		launch = "any.throw",
		snip = "any.snip",
		scissors = "any.snip",
		pinch = "any.snip",
		crumple = "any.crumple",
		rustle = "any.crumple",
		leaves = "any.crumple",
		grass = "any.crumple",
		chain = "any.chain",
		yank = "any.chain",
		links = "any.chain",
		rattle = "any.chain",
		net = "any.chain",
		rope = "any.chain",
		hook = "any.chain",
		hooks = "any.chain",
		steam = "any.steam",
		hiss = "any.steam",
		whistle = "any.steam",
		vent = "any.steam",
		twang = "any.twang",
		string = "any.twang",
		strings = "any.twang",
		kite = "any.twang",
		thread = "any.twang",
		pluck = "any.twang",
		reel = "any.twang",
		release = "any.twang",
		loose = "any.twang",
		wind = "any.wind",
		gust = "any.wind",
		gale = "any.wind",
		cloud = "any.wind",
		clouds = "any.wind",
		sky = "any.wind",
		fly = "any.wind",
		star = "any.star",
		sparkle = "any.star",
		shine = "any.star",
		twinkle = "any.star",
		glint = "any.star",
		light = "any.star",
		bite = "any.bite",
		chomp = "any.bite",
		jaw = "any.bite",
		snap = "any.bite",
		teeth = "any.bite",
		dig = "any.dig",
		dirt = "any.dig",
		burrow = "any.dig",
		sand = "any.dig",
		bloom = "any.bloom",
		flower = "any.bloom",
		grow = "any.bloom",
		seed = "any.bloom",
		heal = "any.bloom",
		song = "any.song",
		call = "any.song",
		lullaby = "any.song",
		roar = "any.roar",
		growl = "any.roar",
		bellow = "any.roar",
		rage = "any.roar",
		cry = "any.cry",
		squeak = "any.cry",
		chirp = "any.cry",
		bleat = "any.cry",
		caw = "any.cry",
		scream = "any.scream",
		shriek = "any.scream",
		screech = "any.scream",
		horn = "any.horn",
		trumpet = "any.horn",
		fanfare = "any.horn",
		charge = "any.charge",
		windup = "any.charge",
		gather = "any.charge",
		rise = "any.charge",
		ready = "any.charge",
		stomp = "any.stomp",
		land = "any.stomp",
		thud = "any.stomp",
		foot = "any.stomp",
		feet = "any.stomp",
		bubble = "any.bubble",
		bubbles = "any.bubble",
		pop = "any.bubble",
		blub = "any.bubble",
		swim = "any.bubble",
		boot = "any.bubble",
		plop = "any.bubble",
		mirror = "any.mirror",
		reflection = "any.mirror",
		lake = "any.mirror",
		cut = "paper.cut",
		slash = "paper.cut",
		slice = "paper.cut",
		cuts = "paper.cut",
		point = "paper.cut",
		flip = "paper.flap",
		page = "paper.flap",
		flap = "paper.flap",
		wing = "paper.flap",
		wings = "paper.flap",
		feather = "paper.flap",
		cranes = "paper.skill1",
		pages = "paper.skill1",
		planes = "paper.skill1",
		unfold = "paper.skill2",
		foldup = "paper.skill2",
		["ultimate.paper"] = "paper.skill2",
		splash = "water.splash",
		spray = "water.splash",
		splatter = "water.splash",
		spout = "water.splash",
		wave = "water.wave",
		waves = "water.wave",
		sea = "water.wave",
		tide = "water.wave",
		water = "water.wave",
		flood = "water.wave",
		breach = "water.slam",
		slam = "any.slam",
		pound = "any.slam",
		cymbal = "any.cymbal",
		whirlpool = "water.skill2",
		swirl = "water.skill2",
		stir = "water.skill2",
		crack = "earth.crack",
		rock = "earth.crack",
		stone = "earth.crack",
		["break"] = "earth.crack",
		quake = "earth.burst",
		rumble = "earth.charge",
		flame = "fire.skill1",
		fire = "fire.skill1",
		ignite = "fire.skill1",
		burn = "fire.skill1",
		burst = "fire.boom",
		river = "fire.skill2",
		furnace = "fire.skill2",
		lava = "fire.skill2",
		melt = "fire.skill2",
		pour = "fire.skill2",
		candle = "fire.cast",
		ember = "fire.cast",
		coal = "fire.cast",
		match = "fire.cast",
		spark = "fire.cast",
		dart = "fire.cast",
		darts = "fire.cast",
		shatter = "glass.break",
		glass = "glass.break",
		shards = "glass.break",
		shard = "glass.break",
		spire = "glass.cast",
		ping = "glass.cast",
		tinkle = "glass.cast",
		tink = "glass.cast",
		zap = "storm.zap",
		bolt = "storm.zap",
		bolts = "storm.zap",
		shock = "storm.zap",
		lightning = "storm.zap",
		wire = "storm.zap",
		thunder = "storm.thunder",
		freeze = "frost.grow",
		ice = "frost.grow",
		frost = "frost.grow",
		hall = "frost.grow",
		icicle = "frost.crack",
		icicles = "frost.crack",
		splat = "ink.splat",
		ink = "ink.splat",
		blot = "ink.splat",
		stroke = "ink.stroke",
		brush = "ink.stroke",
		write = "ink.stroke",
		poof = "poof",
		vanish = "poof",
		dash = "dash",
		rush = "dash",
		["ground.fire"] = "fire.crackle",
		burning = "fire.crackle",
		crackle = "fire.crackle",
		["ground.storm"] = "storm.static",
		static = "storm.static",
		["ground.frost"] = "frost.hush",
		["ground.water"] = "water.trickle",
		trickle = "water.trickle",
		["ground.air"] = "wind.long",
		thump = "earth.thud",
		tighten = "any.tighten",
		taut = "any.tighten",
		stretch = "any.tighten",
		stab = "any.stab",
		needle = "any.stab",
		needles = "any.stab",
		spear = "any.stab",
		pierce = "any.stab",
		spike = "any.stab",
		spikes = "any.stab",
		thrust = "any.stab",
		arrow = "any.arrow",
		arrows = "any.arrow",
		javelin = "any.arrow",
		harpoon = "any.arrow",
		lock = "any.lock",
		latch = "any.lock",
		ratchet = "any.lock",
		clamp = "any.lock",
		wheel = "any.wheel",
		wheels = "any.wheel",
		gear = "any.wheel",
		gears = "any.wheel",
		vane = "any.wheel",
		lunge = "any.lunge",
		fence = "any.lunge",
		rapier = "any.lunge",
		rain = "storm.rain",
		wall = "storm.rain",
		curtain = "storm.rain",
		torrent = "storm.rain",
		downpour = "storm.rain",
		skate = "frost.skate",
		skating = "frost.skate",
		carve = "frost.skate",
		snow = "frost.spray",
		powder = "frost.spray",
		flurry = "frost.spray",
		aurora = "frost.aurora",
		shimmer = "frost.aurora",
		ribbon = "frost.aurora",
		ribbons = "frost.aurora",
		iceslam = "frost.slam",
		glacier = "frost.slam",
		berg = "frost.slam",
		pane = "frost.pane",
		panes = "frost.pane",
		window = "frost.pane",
		icebreak = "frost.shatter",
		apart = "frost.shatter",
		collapse = "frost.shatter",
		deepfreeze = "frost.deep",
		freezing = "frost.deep",
		harden = "frost.deep",
		cloth = "me.cloth",
		robe = "me.cloth",
		cape = "me.cape",
		cloak = "me.cape",
		doom = "devil.doom",
		omen = "devil.doom",
		dread = "devil.doom",
		choir = "devil.choir",
		chant = "devil.choir",
		plate = "devil.plate",
		plates = "devil.plate",
		transform = "devil.turn",
		transformation = "devil.turn",
		risen = "devil.risen",
		adult = "devil.risen",
		unleash = "devil.risen",
		revert = "devil.back",
		shrink = "devil.back",
		aura = "devil.aura",
		knell = "tollwing.knell",
		sting = "shardtail.sting",
		stinger = "shardtail.sting",
		prism = "shardtail.prism",
		sonar = "drownlight.sonar",
		jaws = "drownlight.jaws",
		lure = "drownlight.lure",
		deluge = "drownlight.flood",
		antler = "hollowstag.antler",
		antlers = "hollowstag.antler",
		ghost = "hollowstag.ghosts",
		ghosts = "hollowstag.ghosts",
		spirits = "hollowstag.ghosts",
		winter = "hollowstag.winter",
		earthquake = "cairnhorn.quake",
		ram = "cairnhorn.ram",
		headbutt = "cairnhorn.ram",
		stones = "cairnhorn.stones",
		pillars = "cairnhorn.stones",
		fist = "gatewarden.fist",
		fists = "gatewarden.fist",
		gates = "gatewarden.gate",
		portcullis = "gatewarden.gate",
		grind = "gatewarden.grind",
		inkbreath = "duskwyrm.breath",
		tailwhip = "duskwyrm.tail",
		dusk = "duskwyrm.dusk",
		talon = "duskwyrm.claw",
		talons = "duskwyrm.claw",
		kid = "imp.kid",
		whisper = "imp.kid",
		unfurl = "devil.wings",
		["overlord.wings"] = "devil.wings",
		["naberius.wings"] = "devil.wings",
		["adramelech.wings"] = "devil.wings",
		["astaroth.wings"] = "devil.wings",
		["naamah.wings"] = "devil.wings",
		["andras.wings"] = "devil.wings",
		["mammon.wings"] = "devil.wings",
		wingbeat = "devil.wingbeat",
		["imp.wings"] = "devil.wingbeat",
		["gargoyle.wings"] = "devil.wingbeat",
		hoof = "devil.step",
		hooves = "devil.step",
		stride = "devil.step",
		["overlord.step"] = "devil.step",
		["naberius.step"] = "devil.step",
		["adramelech.step"] = "devil.step",
		["astaroth.step"] = "devil.step",
		["naamah.step"] = "devil.step",
		["andras.step"] = "devil.step",
		["mammon.step"] = "devil.step",
		["beelzebub.step"] = "devil.step",
		["lilith.step"] = "devil.step",
		["hivecrown.step"] = "devil.step",
		howl = "andras.howl",
		gallop = "andras.gallop",
		blade = "andras.blade",
		greatsword = "andras.blade",
		blades = "andras.blades",
		swarm = "beelzebub.swarm",
		flies = "beelzebub.swarm",
		["hivecrown.swarm"] = "beelzebub.swarm",
		buzz = "beelzebub.buzz",
		["hivecrown.buzz"] = "beelzebub.buzz",
		rot = "beelzebub.rot",
		decay = "beelzebub.rot",
		["hivecrown.rot"] = "beelzebub.rot",
		["hivecrown.cry"] = "beelzebub.cry",
		["hivecrown.roar"] = "beelzebub.roar",
		["hivecrown.growl"] = "beelzebub.growl",
		["hivecrown.wings"] = "beelzebub.wings",
		["hivecrown.burst"] = "beelzebub.burst",
		feathers = "lilith.feathers",
		night = "lilith.night",
		eclipse = "lilith.night",
		hoot = "lilith.hoot",
		owl = "lilith.hoot",
		venom = "astaroth.venom",
		poison = "astaroth.venom",
		acid = "astaroth.venom",
		coil = "astaroth.coil",
		scales = "astaroth.coil",
		nest = "astaroth.nest",
		vipers = "astaroth.nest",
		snakes = "astaroth.nest",
		viper = "astaroth.strike",
		harp = "naamah.harp",
		lyre = "naamah.harp",
		wail = "naamah.wail",
		chord = "naamah.chord",
		wirestring = "naamah.string",
		coins = "mammon.coins",
		treasure = "mammon.coins",
		hoard = "mammon.coins",
		bigcoin = "mammon.coin",
		molten = "mammon.melt",
		laugh = "mammon.cry",
		chuckle = "mammon.cry",
		sun = "adramelech.sun",
		flare = "adramelech.flare",
		sunburst = "adramelech.flare",
		fan = "adramelech.fan",
		cackle = "imp.cry",
		wake = "gargoyle.wake",
		awaken = "gargoyle.wake",
	} :: { [string]: string },

	music = {
		city = { file = "bpn-music-5", volume = 0.5, place = true, layers = { calm = { 0.9, 76.6895 } }, spare = { file = "bpn-music-1", layers = { calm = { 0.9, 58.5 } } } },
		chimewick = { file = "bpn-music-5", volume = 0.5, place = true, layers = { calm = { 78.0895, 131.4228 }, fight = { 132.8228, 186.1561 }, boss = { 187.5561, 240.8895 } }, spare = { file = "bpn-music-1", layers = { calm = { 59.9, 115.2846 }, fight = { 116.6846, 172.0693 }, boss = { 173.4693, 228.8539 } } } },
		library = { file = "bpn-music-6", volume = 0.5, place = false, layers = { calm = { 277.352, 304.0186 } }, spare = { file = "bpn-music-1", layers = { calm = { 230.2539, 256.9205 } } } },
		libraryBright = { file = "bpn-music-6", volume = 0.5, place = false, layers = { calm = { 305.4186, 326.2882 } }, spare = { file = "bpn-music-1", layers = { calm = { 258.3205, 279.1901 } } } },
		paperwood = { file = "bpn-music-6", volume = 0.5, place = true, layers = { calm = { 0.9, 44.5364 }, fight = { 45.9364, 89.5727 }, boss = { 90.9727, 134.6091 } }, spare = { file = "bpn-music-2", layers = { calm = { 0.9, 58.5 }, fight = { 59.9, 117.5 }, boss = { 118.9, 176.5 } } } },
		kilnDeep = { file = "bpn-music-6", volume = 0.5, place = true, layers = { calm = { 136.0091, 181.7234 }, fight = { 183.1234, 228.8377 }, boss = { 230.2377, 275.952 } }, spare = { file = "bpn-music-2", layers = { calm = { 177.9, 229.3286 }, fight = { 230.7286, 282.1571 }, boss = { 283.5571, 334.9857 } } } },
		saltstair = { file = "bpn-music-7", volume = 0.5, place = true, layers = { calm = { 0.9, 44.5364 }, fight = { 45.9364, 89.5727 }, boss = { 90.9727, 134.6091 } }, spare = { file = "bpn-music-3", layers = { calm = { 0.9, 42.6391 }, fight = { 44.0391, 85.7783 }, boss = { 87.1783, 128.9174 } } } },
		mirrorwinter = { file = "bpn-music-7", volume = 0.5, place = true, layers = { calm = { 266.2091, 307.9483 }, fight = { 309.3483, 351.0874 }, boss = { 352.4874, 394.2265 } }, spare = { file = "bpn-music-3", layers = { calm = { 130.3174, 195.772 }, fight = { 197.172, 262.6265 }, boss = { 264.0265, 329.481 } } } },
		libraryBurning = { file = "bpn-music-6", volume = 0.5, place = false, layers = { calm = { 327.6882, 348.5578 } }, spare = { file = "bpn-music-3", layers = { calm = { 330.881, 351.7506 } } } },
		kiteReach = { file = "bpn-music-7", volume = 0.5, place = true, layers = { calm = { 136.0091, 178.0091 }, fight = { 179.4091, 221.4091 }, boss = { 222.8091, 264.8091 } }, spare = { file = "bpn-music-4", layers = { calm = { 0.9, 59.0818 }, fight = { 60.4818, 118.6636 }, boss = { 120.0636, 178.2454 } } } },
	} :: { [string]: Track },

	-- The life in the background of each place: birds, wind, water, far bells. From and to in "bpn-places".
	air = {
		city = { 0.9, 26.9 },
		chimewick = { 28.5035, 53.5276 },
		paperwood = { 55.7, 81.7 },
		kilnDeep = { 83.1, 109.1 },
		saltstair = { 110.5, 136.5 },
		kiteReach = { 137.9, 163.9 },
		mirrorwinter = { 165.3, 191.3 },
	} :: { [string]: { number } },
}
