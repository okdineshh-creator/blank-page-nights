--!strict
-- Candlehorn: a slender stag with brass antlers that hold eight candles. Their wax has run down into a mane and four white socks.
-- Habit: one candle goes out, and it lights it again from the one beside it.
local Kit = require(script.Parent.Parent.Parent.Kit)
local Ease, Legs = Kit.Ease, Kit.Legs

local hex = Color3.fromHex
local CORE, FLAME, ROSE, CREAM, WISP, MOTH = hex("FFF3C4"), hex("FFB445"), hex("FF6A5A"), hex("FFF1D2"), hex("8D7A8C"), hex("D9A7A0")

-- turn that points a long oval along a direction
local function aim(x: number, y: number, z: number): { number }
	return { math.deg(math.acos(y / math.sqrt(x * x + y * y + z * z))), math.deg(math.atan2(x, z)), 0 }
end

-- which candles burn, 1 to 8 from the left antler tip to the right one: strength now, and seconds since it went out
local EVENTS: { [string]: (number, number) -> (number, number) } = {
	idle = function(t: number, i: number): (number, number)
		if i ~= 7 or t < 2.2 or t > 3.9 then
			return 1, 9
		end
		return if t < 3.42 then 0 else Ease.pop(t - 3.42, 0.3) * 1.2 + math.min(1, (t - 3.42) * 8), t - 2.2
	end,
	special = function(t: number, i: number): (number, number)
		local out, back = 0.2 + 0.075 * i, 1.4 + 0.05 * i
		return if t < out then 1 + 0.7 * Ease.at(t, 0, 0.2) elseif t < back then 0 else math.min(1, (t - back) * 7), t - out
	end,
	ultimate = function(t: number, i: number): (number, number)
		local out = if i == 4 then 1.12 else 0.52 + 0.055 * (if i > 4 then 9 - i + 0.5 else i)
		local back = 2.56 + 0.06 * i
		return if t < out then 1.15 elseif t < back then 0 else math.min(1.2, (t - back) * 7), t - out
	end,
	appear = function(t: number, i: number): (number, number)
		return math.min(1, math.max(0, t - 1.04 - 0.07 * i) * 8) + 0.9 * Ease.bump(Ease.at(t, 1.04 + 0.07 * i, 1.4 + 0.07 * i)), 9
	end,
	fall = function(t: number, i: number): (number, number)
		local out = 0.45 + 0.08 * ((i * 3) % 8)
		return if t < out then 1 else 0, t - out
	end,
	hurt = function(t: number, i: number): (number, number)
		return if i % 2 == 0 then 0.35 + t else 0.8, 9
	end,
	happy = function(t: number, i: number): (number, number)
		return 1.15 + 0.5 * math.abs(math.sin(t * 7 + i)), 9
	end,
}

return function(s: Kit.Builder)
	s:palette({ coat = "64294C", coatDark = "3B1732", wax = "FBEBCB", brass = "E3A93F", brassDeep = "8F5826", eye = "F2A33A", flame = "FFC04A" })
	s.info.side = 0.45 -- at the player's side it is shown this much smaller

	s:bone("Body", "Root", { 0, 2.3, 0.3 })
	s:bone("Chest", "Body", { 0, 0.08, -0.85 })
	s:bone("Neck", "Chest", { 0, 0.4, -0.3 })
	s:bone("Head", "Neck", { 0, 1.18, -0.46 })

	-- body: deep chest, narrow waist, and a few splashes of wax on the hip
	local chest, rump = { 1.3, 1.62, 1.6 }, { 1.24, 1.38, 1.52 }
	s:ball("Body", { 0.98, 1.04, 2.6 }, { 0, 0.02, 0.1 }, "coat")
	s:ball("Body", rump, { 0, 0.08, 0.96 }, "coat")
	s:ball("Chest", chest, { 0, 0, 0 }, "coat")
	s:ball("Body", { 0.76, 0.6, 2.0 }, { 0, -0.3, 0.2 }, "coatDark", { d = 2 })
	s:curve("Neck", { { 0, -0.36, 0.14, 1.0 }, { 0, 0.42, -0.08, 0.74 }, { 0, 1.12, -0.38, 0.58 } }, 3, "coat", { long = 2.4 })
	s:mirror(function(side)
		for i, spot in { { 0.5, 0.3, 0.26 }, { 0.62, -0.25, 0.2 }, { 0.2, 0.75, 0.17 } } do
			s:patch("Body", rump, { 0, 0.08, 0.96 }, nil, { side, spot[1], spot[2] }, { spot[3], spot[3] * 1.2 }, "wax", { d = if i == 1 then 2 else 3 })
		end
	end)

	-- wax: a mane that ran down its neck, a bib, and drips that never quite fall
	local function drip(bone: string, x: number, y: number, z: number, long: number, wide: number, detail: number)
		s:ball(bone, { wide, long, wide * 0.8 }, { x, y - long * 0.4, z }, "wax", { d = detail })
		s:ball(bone, { wide * 1.12, wide * 1.7, wide * 0.94 }, { x * 1.02, y - long * 0.7, z }, "wax", { d = math.max(2, detail) })
	end
	s:curve("Neck", { { 0, 1.42, -0.1, 0.4 }, { 0, 0.84, 0.2, 0.5 }, { 0, 0.2, 0.42, 0.72 }, { 0, -0.04, 1.02, 0.62 } }, 3, "wax", { long = 2.6 })
	s:patch("Chest", chest, { 0, 0, 0 }, nil, { 0, 0.5, -1 }, { 0.86, 0.9 }, "wax", nil, 0.04)
	s:patch("Chest", chest, { 0, 0, 0 }, nil, { 0, -0.12, -1 }, { 0.42, 0.9 }, "wax", { d = 2 }, 0.05)
	s:mirror(function(side)
		s:patch("Chest", chest, { 0, 0, 0 }, nil, { side * 0.34, 0.1, -1 }, { 0.24, 0.7 }, "wax", { d = 2 }, 0.05)
		drip("Neck", side * 0.3, 1.16, -0.06, 0.5, 0.22, 2)
		drip("Neck", side * 0.42, 0.74, 0.1, 0.8, 0.26, 1)
		drip("Neck", side * 0.62, 0.2, 0.42, 1.1, 0.3, 1)
		drip("Neck", side * 0.54, 0.0, 0.98, 0.66, 0.25, 2)
	end)

	-- head: long and calm, heavy lashes, one drop of wax between the eyes
	s:ball("Head", { 0.94, 0.94, 1.12 }, { 0, 0.05, -0.12 }, "coat")
	s:ball("Head", { 0.62, 0.58, 1.3 }, { 0, -0.1, -0.8 }, "coat", { rot = { -12, 0, 0 } })
	s:ball("Head", { 0.42, 0.36, 0.5 }, { 0, -0.24, -1.26 }, "coat", { rot = { -12, 0, 0 }, d = 2 })
	s:ball("Head", { 0.32, 0.22, 0.56 }, { 0, -0.42, -1.16 }, "wax", { rot = { -14, 0, 0 }, d = 2 })
	s:ball("Head", { 0.3, 0.2, 0.2 }, { 0, -0.2, -1.5 }, "coatDark", { d = 2 })
	s:ball("Head", { 0.7, 0.36, 0.72 }, { 0, 0.46, 0.04 }, "wax")
	drip("Head", 0, 0.46, -0.52, 0.46, 0.18, 2)
	s:eyes("Head", { 0.38, 0.1, -0.44 }, { 0.36, 0.5 }, "eye", { turn = 54, tilt = 10 })
	s:mirror(function(side, L)
		s:ball("Head", { 0.1, 0.1, 0.34 }, { side * 0.54, 0.29, -0.16 }, "coatDark", { rot = { 26, side * -20, 0 }, d = 2 })
		s:bone("Ear" .. L, "Head", { side * 0.4, 0.26, 0.12 })
		s:ball("Ear" .. L, { 0.4, 1.04, 0.18 }, { side * 0.44, 0.06, 0.14 }, "coat", { rot = aim(side * 0.95, 0.14, 0.3) })
		s:ball("Ear" .. L, { 0.22, 0.7, 0.12 }, { side * 0.45, 0.04, 0.07 }, "wax", { rot = aim(side * 0.95, 0.14, 0.3), d = 2 })
	end)

	-- brass antlers. Each one is a long arm that swings out, back and up, with candles standing along it
	s:bone("Horns", "Head", { 0, 0.5, 0.04 })
	local wicks = {}
	local function candle(at: { number }, tall: number, name: string)
		s:ball("Horns", { 0.58, 0.2, 0.58 }, { at[1], at[2] - 0.02, at[3] }, "brassDeep", { d = 2 })
		s:cyl("Horns", 0.27, tall, { at[1], at[2] + tall * 0.5, at[3] }, "wax")
		s:ball("Horns", { 0.36, 0.2, 0.36 }, { at[1], at[2] + 0.1, at[3] }, "wax", { d = 3 })
		s:bone(name, "Horns", { at[1], at[2] + tall, at[3] })
		s:sway({ name }, { stiff = 46, damp = 5, lift = 74, wind = 5 })
	end
	s:mirror(function(side, L)
		s:curve("Horns", { { side * 0.14, -0.14, 0.05, 0.36 }, { side * 0.66, 0.2, 0.42, 0.31 }, { side * 1.28, 0.36, 0.52, 0.28 }, { side * 1.76, 0.8, 0.3, 0.24 }, { side * 1.84, 1.42, -0.02, 0.2 } }, 5, { "brassDeep", "brass" }, { long = 2.5 })
		s:curve("Horns", { { side * 0.26, 0.0, 0.1, 0.24 }, { side * 0.5, 0.0, -0.4, 0.22 }, { side * 0.52, 0.4, -0.8, 0.18 } }, 3, "brass", { long = 2.3 })
		s:ball("Horns", { 0.17, 0.74, 0.17 }, { side * 2.0, 0.92, 0.5 }, "brass", { rot = aim(side * 0.7, 0.5, 0.75), d = 2 })
		candle({ side * 1.84, 1.48, -0.03 }, 0.42, "Wick" .. L .. "1")
		candle({ side * 1.3, 0.56, 0.5 }, 0.62, "Wick" .. L .. "2")
		candle({ side * 0.72, 0.4, 0.43 }, 0.48, "Wick" .. L .. "3")
		candle({ side * 0.52, 0.45, -0.81 }, 0.4, "Wick" .. L .. "4")
		s:socket("Candle" .. L, "Wick" .. L .. "1")
	end)
	for i, k in { 1, 2, 3, 4 } do
		wicks[i], wicks[9 - i] = "WickL" .. k, "WickR" .. k
	end

	-- the tail is a hook, and from the hook hangs a snuffer
	s:bone("Tail", "Body", { 0, 0.5, 1.56 })
	s:curve("Tail", { { 0, 0, -0.1, 0.34 }, { 0, 0.52, 0.32, 0.22 }, { 0, 0.78, 0.8, 0.18 }, { 0, 0.5, 1.18, 0.15 } }, 4, "coat", { long = 2.2 })
	s:bone("Bell", "Tail", { 0, 0.44, 1.2 })
	s:ball("Bell", { 0.4, 0.62, 0.4 }, { 0, -0.24, 0 }, "brass")
	s:cyl("Bell", 0.6, 0.2, { 0, -0.5, 0 }, "brass", { d = 2 })
	s:cyl("Bell", 0.68, 0.08, { 0, -0.6, 0 }, "brassDeep", { d = 2 })
	s:sway({ "Tail" }, { stiff = 60, damp = 7, lift = 30, wind = 5 })
	s:sway({ "Bell" }, { stiff = 38, damp = 3, lift = 60, wind = 7 })

	-- long thin legs in wax socks, on brass hooves
	local legs = {}
	local function leg(name: string, hip: { number }, knee: { number }, foot: { number }, thigh: { number })
		s:bone(name, "Body", hip)
		s:ball(name, thigh, { knee[1] * 0.4, knee[2] * 0.42, knee[3] * 0.4 }, "coat", { rot = aim(knee[1], knee[2], knee[3]) })
		s:bone(name .. "b", name, knee)
		legs[name] = { low = name .. "b", foot = foot }
		local down = math.sqrt(foot[2] ^ 2 + foot[3] ^ 2)
		s:ball(name .. "b", { 0.32, 0.44, 0.34 }, { 0, 0.02, 0 }, "coat", { d = 2 })
		s:ball(name .. "b", { 0.28, down * 1.08, 0.29 }, { 0, foot[2] * 0.46, foot[3] * 0.46 }, "wax", { rot = aim(foot[1], foot[2], foot[3]) })
		s:ball(name .. "b", { 0.35, 0.28, 0.44 }, { 0, foot[2] + 0.13, foot[3] - 0.05 }, "brass", { d = 2 })
	end
	s:mirror(function(side, L)
		leg("LegF" .. L, { side * 0.4, -0.3, -0.95 }, { 0, -0.95, -0.14 }, { 0, -1.03, 0.12 }, { 0.42, 1.3, 0.5 })
		leg("LegB" .. L, { side * 0.42, -0.14, 0.98 }, { 0, -0.95, 0.44 }, { 0, -1.19, -0.24 }, { 0.5, 1.46, 0.78 })
	end)

	s:socket("Mouth", "Head", { 0, -0.25, -1.5 })
	s:socket("Crown", "Horns", { 0, 1.0, 0 })
	s:socket("HoofL", "LegFLb", { 0, -1.03, 0.12 })
	s:socket("HoofR", "LegFRb", { 0, -1.03, 0.12 })
	s:trail("LegFLb", { 0, -0.4, 0.05 }, { 0, -1.15, 0.1 }, "flame")
	s:trail("LegFRb", { 0, -0.4, 0.05 }, { 0, -1.15, 0.1 }, "flame")

	-- ───── animation ─────
	local function clip(name: string, def: { [string]: any }, feet: { [string]: { any } }?)
		s:clip(name, Legs.plant(s, legs, def, feet))
	end

	clip("idle", {
		length = 6, loop = true,
		waves = {
			-- sways its crown like a chandelier in a draught, big enough to see at half the player's height
			{ "Body", "y", 0.12, 1 }, { "Body", "rz", 2.4, 2 }, { "Chest", "rx", 2.4, 1, 0.1 }, { "Neck", "rx", 5, 1, 0.2 }, { "Neck", "rz", 6, 2 }, { "Head", "rx", 4, 1, 0.45 }, { "Head", "rz", -5, 2, 0.12 }, { "Head", "ry", 9, 3, 0.1 },
		},
		keys = {
			-- looks up at the dead candle, thinks, and tips its head until the next flame reaches it
			Head = { { 0, 0, 0, 0 }, { 2.3, 0, 0, 0 }, { 2.52, 14, -10, 0, e = "back" }, { 2.95, 14, -12, 0 }, { 3.3, 4, -6, 26, e = "out" }, { 3.5, 4, -6, 28 }, { 3.72, 2, 0, -8, e = "back" }, { 4.1, 0, 0, 0 } },
			Neck = { { 0, 0, 0, 0 }, { 2.3, 0, 0, 0 }, { 2.95, 5, 0, 0 }, { 3.35, 0, 0, 10 }, { 3.72, 4, 0, 0 }, { 4.1, 0, 0, 0 } },
			EarL = { { 0, 0, 0, 0 }, { 1.0, 0, 0, 0 }, { 1.07, 0, -26, 14, e = "out" }, { 1.2, 0, 0, 0 }, { 1.27, 0, -22, 10, e = "out" }, { 1.42, 0, 0, 0 }, { 2.34, 0, 0, 0 }, { 2.44, 0, 24, 26, e = "back" }, { 3.6, 0, 20, 22 }, { 3.9, 0, 0, 0 } },
			EarR = { { 0, 0, 0, 0 }, { 2.34, 0, 0, 0 }, { 2.44, 0, -24, -26, e = "back" }, { 3.6, 0, -20, -22 }, { 3.9, 0, 0, 0 }, { 5.0, 0, 0, 0 }, { 5.07, 0, 26, -14, e = "out" }, { 5.22, 0, 0, 0 } },
		},
		faces = { { 3.55, "happy" }, { 4.5, "open" } },
	}, {
		LegFR = { { 0, 0, 0, 0 }, { 4.5, 0, 0, 0 }, { 4.7, 0, 1.1, -0.4, e = "out" }, { 4.9, 0, 0.95, -0.4 }, { 5.02, 0, 0, -0.1, e = "in" }, { 5.2, 0, 0.9, -0.4, e = "out" }, { 5.4, 0, 0, 0, e = "in" } },
		LegFL = { { 0, 0, 0, 0 }, { 0.5, 0, 0, 0 }, { 0.75, 0, 1.2, -0.5, e = "out" }, { 1.35, 0, 1.05, -0.45 }, { 1.52, 0, 0, 0, e = "in" } },
	})
	-- a high, slow parade step: every hoof waits a moment in the air
	local function parade(length: number, reach: number, lift: number): { [string]: { any } }
		local one, two = Legs.pace(length, 0, reach, lift, 0.44), Legs.pace(length, 0.5, reach, lift, 0.44)
		return { LegFL = one, LegBR = one, LegFR = two, LegBL = two }
	end
	clip("walk", {
		length = 0.92, loop = true, keys = { EarL = { { 0, 0, 14, 12 } }, EarR = { { 0, 0, -14, -12 } } },
		waves = { { "Body", "y", 0.17, 0.46, 0.2 }, { "Body", "rx", 3, 0.46, 0.4 }, { "Body", "rz", 2, 0.92 }, { "Neck", "rx", 5, 0.46, 0.55 }, { "Head", "rx", -5, 0.46, 0.6 }, { "Neck", "ry", 3, 0.92 } },
		cues = { { 0.02, "step" }, { 0.48, "step" } },
	}, parade(0.92, 0.72, 1.05))
	-- goes up on its hind legs, folds, and comes down on both front hooves with its whole crown behind it
	clip("attack", {
		length = 1.15, hit = 0.5,
		keys = {
			Body = { { 0, 0, 0, 0 }, { 0.12, -6, 0, 0, y = -0.45, e = "out" }, { 0.3, 34, 0, 0, y = 0.3, z = 0.2, e = "out" }, { 0.37, 40, 0, 0, y = 0.36, z = 0.25 }, { 0.5, -20, 0, 0, y = -0.3, z = -0.5, e = "in" }, { 0.6, -23, 0, 0, y = -0.36, z = -0.52 }, { 0.8, -8, 0, 0, y = -0.1, z = -0.2 }, { 1.15, 0, 0, 0 } },
			Neck = { { 0, 0, 0, 0 }, { 0.12, -14, 0, 0, e = "out" }, { 0.37, 24, 0, 0, e = "out" }, { 0.5, -44, 0, 0, e = "in" }, { 0.62, -50, 0, 0 }, { 0.85, 10, 0, 0, e = "back" }, { 1.15, 0, 0, 0 } },
			Head = { { 0, 0, 0, 0 }, { 0.37, -34, 0, 0, e = "out" }, { 0.5, -26, 0, 0, e = "in" }, { 0.62, -30, 0, 0 }, { 0.85, 12, 0, 0 }, { 1.15, 0, 0, 0 } },
			EarL = { { 0, 0, 0, 0 }, { 0.3, 0, -34, -20, e = "out" }, { 0.7, 0, -34, -20 }, { 1.1, 0, 0, 0 } }, EarR = { { 0, 0, 0, 0 }, { 0.3, 0, 34, 20, e = "out" }, { 0.7, 0, 34, 20 }, { 1.1, 0, 0, 0 } },
		},
		faces = { { 0, "angry" }, { 0.9, "open" } },
		cues = { { 0.4, "whoosh" } },
	}, {
		LegFL = { { 0, 0, 0, 0 }, { 0.12, 0, 0, 0 }, { 0.28, -0.05, 0.95, -0.5, free = 1, e = "out" }, { 0.38, -0.05, 1.0, -0.5, free = 1 }, { 0.5, -0.12, 0, -0.75, e = "in" }, { 0.8, -0.12, 0, -0.75 }, { 0.92, 0, 0.3, -0.35 }, { 1.05, 0, 0, 0 } },
		LegFR = { { 0, 0, 0, 0 }, { 0.12, 0, 0, 0 }, { 0.3, 0.05, 0.85, -0.55, free = 1, e = "out" }, { 0.38, 0.05, 0.9, -0.55, free = 1 }, { 0.5, 0.12, 0, -0.7, e = "in" }, { 0.86, 0.12, 0, -0.7 }, { 0.98, 0, 0.3, -0.35 }, { 1.12, 0, 0, 0 } },
		LegBL = { { 0, 0, 0, 0 }, { 0.16, 0, 0, 0 }, { 0.3, 0, 0.1, 0.4, free = 1 }, { 0.46, 0, 0.5, 0.7, free = 1 }, { 0.6, 0, 0, 0.1, e = "in" }, { 1.15, 0, 0, 0 } },
		LegBR = { { 0, 0, 0, 0 }, { 0.16, 0, 0, 0 }, { 0.3, 0, 0.1, 0.4, free = 1 }, { 0.48, 0, 0.6, 0.6, free = 1 }, { 0.63, 0, 0, 0.1, e = "in" }, { 1.15, 0, 0, 0 } },
	})
	-- one deep bow, then the crown goes round in a great circle and every flame lets go at its own moment
	clip("special", {
		length = 1.9, hit = 0.7,
		keys = {
			Body = { { 0, 0, 0, 0 }, { 0.22, -17, 0, 0, y = -0.4, z = 0.25, e = "out" }, { 0.36, -18, 0, 0, y = -0.44, z = 0.25 }, { 0.6, 20, 0, 0, y = 0.2, e = "out" }, { 0.8, 16, 0, 10, y = 0.25 }, { 1.0, 14, 0, -10, y = 0.25 }, { 1.2, 12, 0, 8, y = 0.2 }, { 1.4, -6, 0, 0, y = -0.3, e = "in" }, { 1.62, 0, 0, 0 } },
			Neck = { { 0, 0, 0, 0 }, { 0.22, -56, 0, 0, e = "out" }, { 0.36, -60, 0, 0 }, { 0.57, 26, 0, 0, e = "in" }, { 0.72, 10, 0, 26, e = "lin" }, { 0.87, -14, 0, 4, e = "lin" }, { 1.02, 8, 0, -26, e = "lin" }, { 1.17, 24, 0, 0, e = "lin" }, { 1.3, 8, 0, 14 }, { 1.45, -10, 0, 0 }, { 1.9, 0, 0, 0 } },
			Head = { { 0, 0, 0, 0 }, { 0.22, -24, 0, 0, e = "out" }, { 0.36, -28, 0, 0 }, { 0.57, 24, 0, 0, e = "in" }, { 0.72, 4, 0, 22, e = "lin" }, { 0.87, -20, 0, 0, e = "lin" }, { 1.02, 4, 0, -22, e = "lin" }, { 1.17, 20, 0, 0, e = "lin" }, { 1.42, -8, 0, 0 }, { 1.5, 0, 10, 8 }, { 1.58, 0, -10, -8 }, { 1.68, 0, 6, 4 }, { 1.9, 0, 0, 0 } },
		},
		faces = { { 0, "blink" }, { 0.5, "angry" }, { 1.45, "open" } },
		cues = { { 0.5, "whoosh" } },
	}, {
		LegFL = { { 0, 0, 0, 0 }, { 0.2, 0, 0, -0.95, e = "out" }, { 0.4, 0, 0, -0.95 }, { 0.6, 0, 0.8, -0.3, free = 1 }, { 1.2, 0, 0.6, -0.35, free = 1 }, { 1.38, 0, 0, 0, e = "in" } },
		LegFR = { { 0, 0, 0, 0 }, { 0.4, 0, 0, 0 }, { 0.62, 0, 0.55, -0.5, free = 1 }, { 1.2, 0, 0.8, -0.3, free = 1 }, { 1.4, 0, 0, 0, e = "in" } },
		LegBL = { { 0, 0, 0, 0 }, { 0.42, 0, 0, 0 }, { 0.62, 0, 0.1, 0.5, free = 1 }, { 1.2, 0, 0.2, 0.4, free = 1 }, { 1.38, 0, 0, 0, e = "in" } },
		LegBR = { { 0, 0, 0, 0 }, { 0.42, 0, 0, 0 }, { 0.62, 0, 0.3, 0.35, free = 1 }, { 1.2, 0, 0.05, 0.55, free = 1 }, { 1.4, 0, 0, 0, e = "in" } },
	})
	-- walks out of the dark, puts out its own candles, lays the last flame on the ground, and waits
	clip("ultimate", {
		length = 3.2, hit = 2, fade = 0.02,
		keys = {
			Body = { { 0, 0, 0, 0, z = 2.4 }, { 0.5, 0, 0, 0, z = 0, e = "out" }, { 0.95, 3, 0, 0, y = 0.05 }, { 1.14, -17, 0, 0, y = -0.42, z = 0.25, e = "out" }, { 1.76, -18, 0, 0, y = -0.45, z = 0.25 }, { 1.9, 30, 0, 0, y = 0.6, z = 0.4, e = "out" }, { 2.0, -10, 0, 0, y = -0.3, z = -0.35, e = "in" }, { 2.24, 0, 0, 0, y = 0.04 }, { 3.2, 0, 0, 0 } },
			Neck = { { 0, -26, 0, 0 }, { 0.46, -20, 0, 0 }, { 0.62, 12, 0, 0, e = "out" }, { 0.96, 15, 0, 0 }, { 1.14, -60, 0, 0, e = "out" }, { 1.76, -63, 0, 0 }, { 1.9, 20, 0, 0, e = "out" }, { 2.0, -30, 0, 0, e = "in" }, { 2.3, 16, 0, 0, e = "back" }, { 2.55, 14, 0, 0 }, { 2.85, 6, 44, 0 }, { 3.2, 6, 46, 0 } },
			Head = { { 0, -10, 0, 0 }, { 0.62, 4, 0, 0, e = "out" }, { 0.96, -6, 0, 0 }, { 1.14, -26, 0, 0 }, { 1.76, -28, 0, 0 }, { 1.9, -20, 0, 0, e = "out" }, { 2.0, -24, 0, 0 }, { 2.3, 4, 0, 0 }, { 2.58, 2, 0, 0 }, { 2.88, -4, 52, 10, e = "back" }, { 3.2, -4, 50, 8 } },
			EarL = { { 0, 0, -10, -10 }, { 0.6, 0, 16, 16 }, { 1.1, 0, -10, -10 }, { 1.9, 0, -34, -20 }, { 2.3, 0, 14, 14 }, { 3.2, 0, 0, 0 } }, EarR = { { 0, 0, 10, 10 }, { 0.6, 0, -16, -16 }, { 1.1, 0, 10, 10 }, { 1.9, 0, 34, 20 }, { 2.3, 0, -14, -14 }, { 3.2, 0, 0, 0 } },
		},
		faces = { { 0, "blink" }, { 0.42, "open" }, { 0.96, "blink" }, { 1.8, "angry" }, { 2.6, "happy" } },
		cues = { { 0.2, "step" }, { 0.42, "step" }, { 2.0, "thud" } },
	}, {
		LegFL = { { 0, 0, 0, 1.4 }, { 0.12, 0, 1.2, 0.5, e = "out" }, { 0.24, 0, 0, 0, e = "in" }, { 0.96, 0, 0, 0 }, { 1.12, 0, 0, -1.0, e = "out" }, { 1.74, 0, 0, -1.0 }, { 1.9, 0, 1.0, -0.5, free = 1, e = "out" }, { 2.0, 0, 0, -0.5, e = "in" }, { 3.2, 0, 0, -0.5 } },
		LegFR = { { 0, 0, 0, 2.4 }, { 0.2, 0, 0, 2.4 }, { 0.33, 0, 1.2, 0.9, e = "out" }, { 0.45, 0, 0, 0, e = "in" }, { 1.76, 0, 0, 0 }, { 1.9, 0, 0.9, -0.55, free = 1, e = "out" }, { 2.0, 0, 0, -0.4, e = "in" }, { 3.2, 0, 0, -0.4 } },
		LegBL = { { 0, 0, 0, 2.4 }, { 0.16, 0, 0, 2.4 }, { 0.28, 0, 0.8, 1.1 }, { 0.4, 0, 0, 0, e = "in" } },
		LegBR = { { 0, 0, 0, 1.6 }, { 0.3, 0, 0, 1.6 }, { 0.42, 0, 0.8, 0.7 }, { 0.54, 0, 0, 0, e = "in" } },
	})
	-- comes down a staircase nobody else can see. Then its candles light, one after another
	local function stair(first: number, side: number): { any }
		return {
			{ 0, side * 0.05, 0.5, -0.3, free = 1 }, { first, 0, -0.05, -0.5, free = 1, e = "in" }, { first + 0.2, 0, 0.1, 0.3, free = 1 }, { first + 0.36, 0, 0.95, -0.2, free = 1, e = "out" }, { first + 0.6, 0, -0.05, -0.5, free = 1, e = "in" }, { 1.0, 0, 0, 0, e = "in" },
		}
	end
	clip("appear", {
		length = 2, fade = 0,
		keys = {
			Body = { { 0, -6, 0, 0, y = 5.6, z = 4.4 }, { 0.14, -4, 0, 0, y = 5.7, z = 3.9 }, { 0.32, -9, 0, 0, y = 3.7, z = 2.9, e = "in" }, { 0.46, -4, 0, 0, y = 3.8, z = 2.4 }, { 0.62, -9, 0, 0, y = 1.8, z = 1.4, e = "in" }, { 0.76, -4, 0, 0, y = 1.9, z = 0.9 }, { 0.96, -7, 0, 0, y = -0.25, z = 0, e = "in" }, { 1.15, 0, 0, 0 } },
			Neck = { { 0, -16, 0, 0 }, { 0.96, -22, 0, 0 }, { 1.12, 8, 0, 0, e = "out" }, { 1.6, 6, 0, 0 }, { 2, 0, 0, 0 } },
			-- its eyes follow the light from the left side to the right
			Head = { { 0, -6, 0, 0 }, { 0.96, -10, 0, 0 }, { 1.12, 16, 26, 8 }, { 1.6, 16, -26, -8, e = "lin" }, { 1.74, 4, 10, 6 }, { 1.82, 4, -10, -6 }, { 2, 0, 0, 0 } },
		},
		faces = { { 0, "blink" }, { 1.06, "open" }, { 1.6, "happy" } },
		cues = { { 0.32, "step" }, { 0.62, "step" }, { 0.96, "step" } },
	}, { LegFL = stair(0.3, -1), LegFR = stair(0.16, 1), LegBL = stair(0.22, -1), LegBR = stair(0.36, 1) })
	clip("hurt", {
		length = 0.4, fade = 0.04,
		keys = { Body = { { 0, 0, 0, 0 }, { 0.08, 9, 0, -5, y = -0.1, z = 0.45, e = "out" }, { 0.4, 0, 0, 0 } }, Neck = { { 0, 0, 0, 0 }, { 0.1, 26, -14, 0, e = "out" }, { 0.4, 0, 0, 0 } }, Head = { { 0, 0, 0, 0 }, { 0.1, -20, -18, 12, e = "out" }, { 0.4, 0, 0, 0 } }, EarL = { { 0, 0, 0, 0 }, { 0.08, 0, -40, -26, e = "out" }, { 0.4, 0, 0, 0 } }, EarR = { { 0, 0, 0, 0 }, { 0.08, 0, 40, 26, e = "out" }, { 0.4, 0, 0, 0 } } },
		faces = { { 0, "hurt" } },
	})
	-- its knees go, it lies down slowly, and the candles go out by themselves
	clip("fall", {
		length = 1.6, hold = true, fade = 0.05,
		keys = {
			Body = { { 0, 0, 0, 0 }, { 0.14, 8, 0, 0, y = 0.05, e = "out" }, { 0.5, -20, 0, 4, y = -0.85, e = "in" }, { 0.9, 0, 0, 9, y = -1.36, e = "in" }, { 1.0, 0, 0, 7, y = -1.3 }, { 1.6, 0, 0, 8, y = -1.36 } },
			Neck = { { 0, 0, 0, 0 }, { 0.2, 20, 0, 0, e = "out" }, { 0.9, 6, 0, 0 }, { 1.4, -46, -16, 0, e = "in" }, { 1.6, -44, -16, 0 } },
			Head = { { 0, 0, 0, 0 }, { 0.9, -10, 0, 0 }, { 1.4, 6, -14, 16, e = "in" }, { 1.6, 4, -14, 16 } },
			EarL = { { 0, 0, 0, 0 }, { 0.5, 0, -20, -34 } }, EarR = { { 0, 0, 0, 0 }, { 0.5, 0, 20, 34 } },
		},
		faces = { { 0, "hurt" }, { 1.1, "blink" } }, cues = { { 0.88, "thud" } },
	}, {
		LegFL = { { 0, 0, 0, 0 }, { 0.2, 0, 0, 0 }, { 0.55, -0.1, 0.16, 0.7 }, { 1, -0.2, 0.1, 0.4 } }, LegFR = { { 0, 0, 0, 0 }, { 0.2, 0, 0, 0 }, { 0.5, 0.1, 0.16, 0.8 }, { 1, 0.2, 0.1, 0.5 } },
		LegBL = { { 0, 0, 0, 0 }, { 0.5, 0, 0, 0 }, { 0.95, -0.5, 0.1, -0.7 } }, LegBR = { { 0, 0, 0, 0 }, { 0.5, 0, 0, 0 }, { 0.95, 0.4, 0.1, -0.6 } },
	})
	-- dances on the spot like it is its birthday
	clip("happy", {
		length = 0.88, loop = true, keys = {},
		waves = { { "Body", "y", 0.2, 0.44, 0.1 }, { "Body", "rz", 5, 0.88 }, { "Neck", "rz", -9, 0.88, 0.1 }, { "Head", "rz", 12, 0.88, 0.2 }, { "Head", "rx", 6, 0.44 }, { "EarL", "ry", 18, 0.22 }, { "EarR", "ry", -18, 0.22 } },
		faces = { { 0, "happy" } },
	}, {
		LegFL = { { 0, 0, 0, 0 }, { 0.2, -0.1, 1.15, -0.4, e = "out" }, { 0.42, 0, 0, 0, e = "in" } }, LegBR = { { 0, 0, 0, 0 }, { 0.2, 0, 0.5, 0 }, { 0.42, 0, 0, 0, e = "in" } },
		LegFR = { { 0, 0, 0, 0 }, { 0.44, 0, 0, 0 }, { 0.64, 0.1, 1.15, -0.4, e = "out" }, { 0.86, 0, 0, 0, e = "in" } }, LegBL = { { 0, 0, 0, 0 }, { 0.44, 0, 0, 0 }, { 0.64, 0, 0.5, 0 }, { 0.86, 0, 0, 0, e = "in" } },
	})

	-- ───── aura: the eight flames, the light each one throws on the floor, and two moths ─────
	s:aura(function(d, t, c)
		local all = 0
		for i, name in wicks do
			local on, gone = 1, 9
			for event, ask in EVENTS do
				local time = c.clip(event)
				if time then
					on, gone = ask(time, i)
				end
			end
			local wick = c.bone(name)
			if on > 0.02 then
				all += on
				local beat = 1 + 0.12 * math.sin(t * 11 + i * 2.1) + 0.08 * math.sin(t * 17.3 + i)
				local h = 0.66 * beat * math.min(on, 1.9) ^ 0.8
				local w = 0.31 * math.min(1.3, on) ^ 0.5
				d:ball(wick * CFrame.new(0, h * 0.28, 0), Vector3.new(w * 0.62, h * 0.62, w * 0.62), CORE, 1)
				d:ball(wick * CFrame.new(0, h * 0.42, 0), Vector3.new(w, h, w), FLAME, 0.62)
				if not d.low then
					d:ball(wick * CFrame.new(0, h * 0.78, 0.02), Vector3.new(w * 0.5, h * 0.62, w * 0.5), ROSE, 0.7)
				end
				-- every candle throws one ray on the floor
				if not c.big then
					local ray = c.root * CFrame.Angles(0, (4.5 - i) / 8 * 2 * math.pi + 0.1 * math.sin(t * 0.9), 0)
					d:ball(ray * CFrame.new(0, 0.05, -1.9 - 0.2 * beat), Vector3.new(0.5, 0.05, 2.7 * beat) * math.min(1.15, on), FLAME, 0.2 * c.power)
				end
			elseif gone < 0.8 then
				-- a thread of smoke
				for k = 1, 3 do
					local x = gone / 0.8 - k * 0.12
					if x > 0 then
						d:ball(wick * CFrame.new(0.12 * math.sin(gone * 9 + k), 0.2 + x * 1.5, 0), 0.1 + 0.26 * x, WISP, 0.6 * (1 - x), "smooth")
					end
				end
			end
		end
		d:light(c.bone("Horns").Position, FLAME, 15, 0.22 * all * c.power * (1 + 0.1 * math.sin(t * 13)))
		-- moths. They are always the last to leave
		local crown = c.bone("Horns").Position + Vector3.new(0, 1.1, 0)
		for i = 1, if d.low then 1 else 2 do
			local a = t * (1.5 + i * 0.35) * (if i == 1 then 1 else -1) + i * 2
			local at = crown + Vector3.new(math.cos(a) * (2.1 + 0.4 * math.sin(t * 1.3 + i)), 0.7 * math.sin(t * 2.2 + i * 3) + 0.2, math.sin(a) * 1.7)
			local face = CFrame.lookAt(at, at + Vector3.new(-math.sin(a), 0.2 * math.cos(t * 2.2), math.cos(a)) * (if i == 1 then 1 else -1))
			local flap = math.rad(20 + 48 * math.sin(t * 26 + i))
			for _, side in { -1, 1 } do
				d:ball(face * CFrame.Angles(0, 0, side * flap) * CFrame.new(side * 0.16, 0, -0.04) * CFrame.Angles(0, side * 0.5, 0), Vector3.new(0.34, 0.05, 0.24), MOTH, 1, "smooth")
				d:ball(face * CFrame.Angles(0, 0, side * flap) * CFrame.new(side * 0.12, 0, 0.12), Vector3.new(0.2, 0.05, 0.22), CREAM, 1, "smooth")
			end
		end
	end)
	-- wax that does fall: a drop, then a coin of wax on the floor
	s:aura(function(d, t, c)
		for i = 1, if d.low then 1 else 3 do
			local x = (t * 0.42 + i / 3) % 1
			local a = i * 2.1 + math.floor(t * 0.42 + i / 3) * 1.7
			local at = c.root * Vector3.new(math.cos(a) * 1.5, 0, -1.2 + math.sin(a) * 0.9)
			local top = c.bone("Horns").Position.Y - c.root.Y
			if x < 0.26 then
				d:ball(at + Vector3.new(0, top * (1 - (x / 0.26) ^ 2), 0), Vector3.new(0.17, 0.3, 0.17), CREAM, c.power, "smooth")
			else
				local own = (x - 0.26) / 0.74
				d:disc(CFrame.new(at + Vector3.new(0, 0.06, 0)), 0.34 * Ease.outQuad(math.min(1, own * 6)), CREAM, c.power * (1 - own ^ 3) * 0.9)
			end
		end
	end)
end
