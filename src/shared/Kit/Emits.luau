--!strict
-- Living fire, smoke, embers, dust and mist: what d:emit(name, at, size, scale) can pour out.
-- The engine moves these particles itself, so a whole burning arena costs less than a handful of drawn parts.
-- Every number is for scale 1 (a flame about as tall as a knight's knee). Sizes, speeds and pushes grow with the scale.
-- Pictures are the ones every Roblox player already has. tex: fire smoke spark glow core ring.
export type Keys = { { number } } -- { when 0 to 1, value, give or take }
export type Kind = {
	tex: string,
	glow: number, -- 1 adds light, 0 covers what is behind it
	bright: number?,
	lit: number?, -- how much the light of the world changes it
	rate: number, -- a second, at most 400 (100 on a phone)
	life: { number }, -- from, to
	speed: { number },
	spread: number, -- degrees around the up of the place
	push: Vector3?, -- studs per second squared
	drag: number?, -- halves the speed this many times a second
	size: Keys,
	tall: Keys?, -- above 0 narrow and high, below 0 wide and flat
	turn: { number }?, -- first angle
	spin: { number }?, -- degrees a second
	face: string?, -- camera (default), up (stays upright) or fly (lies along its way)
	colors: { Color3 },
	fade: Keys, -- how solid: 1 solid, 0 gone
	near: number?, -- studs toward the camera, to sort layers
}

local hex = Color3.fromHex
local HOT = { hex("FFF6DC"), hex("FFD873"), hex("FF8A2B"), hex("D8380F"), hex("5A1008") }
local SOOT = { hex("2B1712"), hex("171213"), hex("0F0E11") }

local Emits: { [string]: Kind } = {
	-- the body of a fire: many ragged tongues that tear off and darken at the tip
	blaze = {
		tex = "fire", glow = 0.85, bright = 2.2, rate = 34, life = { 0.38, 0.85 }, speed = { 2.2, 5.2 }, spread = 13, push = Vector3.new(0, 7, 0), drag = 0.6,
		size = { { 0, 0.55, 0.15 }, { 0.22, 1.25, 0.35 }, { 0.6, 0.85, 0.25 }, { 1, 0.12 } }, tall = { { 0, 0.1 }, { 0.5, 0.65 }, { 1, 1.3 } },
		turn = { -24, 24 }, spin = { -70, 70 }, face = "camera", colors = HOT, fade = { { 0, 0 }, { 0.08, 0.95 }, { 0.55, 0.8 }, { 1, 0 } },
	},
	-- the white heart low in the fire
	heart = {
		tex = "glow", glow = 1, bright = 3, rate = 14, life = { 0.22, 0.4 }, speed = { 0.8, 2.4 }, spread = 10, push = Vector3.new(0, 4, 0),
		size = { { 0, 0.5 }, { 0.3, 1.15, 0.2 }, { 1, 0.2 } }, tall = { { 0, 0.1 }, { 1, 0.7 } }, near = 0.2,
		colors = { hex("FFFBEE"), hex("FFE9A8"), hex("FFB347") }, fade = { { 0, 0 }, { 0.2, 0.8 }, { 1, 0 } },
	},
	-- heavy black smoke that climbs, swells and turns
	soot = {
		tex = "smoke", glow = 0, bright = 1, lit = 0.35, rate = 9, life = { 1.5, 2.6 }, speed = { 2.6, 4.6 }, spread = 12, push = Vector3.new(0.5, 1.2, 0), drag = 0.35,
		size = { { 0, 0.9, 0.2 }, { 0.35, 2.5, 0.5 }, { 1, 4.6, 0.8 } }, turn = { 0, 360 }, spin = { -28, 28 }, near = -0.6,
		colors = SOOT, fade = { { 0, 0 }, { 0.12, 0.62 }, { 0.55, 0.5 }, { 1, 0 } },
	},
	-- glowing bits that ride the heat up and die
	embers = {
		tex = "spark", glow = 1, bright = 3.4, rate = 12, life = { 0.9, 2.1 }, speed = { 3, 8.5 }, spread = 32, push = Vector3.new(0.8, 2.2, 0.3), drag = 0.7,
		size = { { 0, 0.26, 0.1 }, { 0.7, 0.18, 0.08 }, { 1, 0 } }, turn = { 0, 360 }, spin = { -200, 200 }, near = 0.5,
		colors = { hex("FFE9A8"), hex("FF9A3D"), hex("E0330C") }, fade = { { 0, 1 }, { 0.75, 0.95 }, { 1, 0 } },
	},
	-- embers flung out in one go: hold it open for a tenth of a second
	burst = {
		tex = "spark", glow = 1, bright = 3.6, rate = 330, life = { 0.5, 1.3 }, speed = { 9, 26 }, spread = 78, push = Vector3.new(0, -17, 0), drag = 1.4,
		size = { { 0, 0.42, 0.14 }, { 0.6, 0.26, 0.08 }, { 1, 0 } }, tall = { { 0, 0.9 }, { 1, 0.3 } }, face = "fly", near = 0.5,
		colors = { hex("FFF3CF"), hex("FFA53E"), hex("D42A0A") }, fade = { { 0, 1 }, { 0.8, 0.9 }, { 1, 0 } },
	},
	-- the rolling fireball of a blast
	fireball = {
		tex = "core", glow = 0.7, bright = 2.4, rate = 150, life = { 0.4, 0.8 }, speed = { 4, 13 }, spread = 85, push = Vector3.new(0, 5, 0), drag = 2.6,
		size = { { 0, 0.9, 0.3 }, { 0.35, 2.9, 0.7 }, { 1, 3.7, 0.8 } }, turn = { 0, 360 }, spin = { -60, 60 },
		colors = { hex("FFF6DC"), hex("FFC35A"), hex("F0601A"), hex("5E140A"), hex("1A0E0E") }, fade = { { 0, 0.95 }, { 0.45, 0.8 }, { 1, 0 } },
	},
	-- smoke thrown outward along the floor by a blow
	roll = {
		tex = "smoke", glow = 0, lit = 0.4, rate = 120, life = { 0.8, 1.7 }, speed = { 8, 17 }, spread = 88, push = Vector3.new(0, 1.4, 0), drag = 2.4,
		size = { { 0, 1.1, 0.3 }, { 0.4, 3.4, 0.7 }, { 1, 5.2, 0.9 } }, turn = { 0, 360 }, spin = { -24, 24 }, near = -0.4,
		colors = { hex("3A2A24"), hex("201A1C"), hex("151418") }, fade = { { 0, 0 }, { 0.1, 0.7 }, { 0.5, 0.5 }, { 1, 0 } },
	},
	-- grey ash that sinks slowly
	ash = {
		tex = "glow", glow = 0, lit = 0.6, rate = 10, life = { 2.4, 4 }, speed = { 0.2, 1 }, spread = 90, push = Vector3.new(0.3, -0.6, 0.1), drag = 0.8,
		size = { { 0, 0.13, 0.06 }, { 1, 0.1, 0.05 } }, turn = { 0, 360 }, spin = { -90, 90 },
		colors = { hex("8C8580"), hex("4A4644") }, fade = { { 0, 0 }, { 0.15, 0.9 }, { 0.8, 0.8 }, { 1, 0 } },
	},
	-- dust off a stone floor
	dust = {
		tex = "smoke", glow = 0, lit = 0.9, rate = 60, life = { 0.6, 1.3 }, speed = { 3, 9 }, spread = 82, push = Vector3.new(0, 0.8, 0), drag = 2.6,
		size = { { 0, 0.6, 0.2 }, { 0.4, 1.9, 0.5 }, { 1, 2.9, 0.6 } }, turn = { 0, 360 }, spin = { -30, 30 },
		colors = { hex("B7AAA0"), hex("8D837E") }, fade = { { 0, 0 }, { 0.12, 0.5 }, { 0.5, 0.32 }, { 1, 0 } },
	},
	-- low cold mist
	mist = {
		tex = "smoke", glow = 0.1, lit = 0.7, rate = 9, life = { 1.6, 3 }, speed = { 0.3, 1.2 }, spread = 60, push = Vector3.new(0, 0.15, 0), drag = 0.8,
		size = { { 0, 1.2, 0.3 }, { 0.5, 2.6, 0.5 }, { 1, 3.4, 0.6 } }, tall = { { 0, -0.4 }, { 1, -0.6 } }, turn = { 0, 360 }, spin = { -10, 10 },
		colors = { hex("DCE8F2"), hex("B8C8DA") }, fade = { { 0, 0 }, { 0.3, 0.32 }, { 0.7, 0.24 }, { 1, 0 } },
	},
	-- fine drops thrown up by water
	spray = {
		tex = "glow", glow = 0.35, bright = 1.4, lit = 0.4, rate = 160, life = { 0.35, 0.8 }, speed = { 6, 16 }, spread = 40, push = Vector3.new(0, -30, 0), drag = 0.5,
		size = { { 0, 0.34, 0.12 }, { 1, 0.1, 0.05 } }, tall = { { 0, 0.8 }, { 1, 0.3 } }, face = "fly",
		colors = { hex("FFFFFF"), hex("BFE6FF") }, fade = { { 0, 0.9 }, { 0.7, 0.7 }, { 1, 0 } },
	},
	-- small lights that hang in charged air
	sparkle = {
		tex = "spark", glow = 1, bright = 3, rate = 16, life = { 0.4, 1.1 }, speed = { 0.4, 2 }, spread = 90, push = Vector3.new(0, 0.4, 0), drag = 1,
		size = { { 0, 0 }, { 0.25, 0.34, 0.14 }, { 1, 0 } }, turn = { 0, 360 }, spin = { -120, 120 }, near = 0.4,
		colors = { hex("FFFFFF"), hex("DDE6FF") }, fade = { { 0, 1 }, { 1, 0.4 } },
	},
}

return Emits
