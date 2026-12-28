--!strict
-- Frostmaul, an old glacier ape. Its knuckles are ice axes with layers of trapped blue light.
-- Its hood of ice splits into two ridges over the brow and follows its shoulders.
local Kit = require(script.Parent.Parent.Parent.Kit)
local Tier = require(script.Parent.Shared.Tier)
return function(s: Kit.Builder)
	s:palette({ dark = "17172C", fur = "40365A", silver = "959AC5", ice = "60B8E0", rim = "DAF8FF", glow = "66FFF4" })
	s:grain({ ice = "ice", rim = "glass", silver = "metal" })
	s.info.side = 0.63
	s:bone("Body", "Root", { 0, 1.81, 0.42 })
	s:bone("Chest", "Body", { 0, 1.03, -0.44 }, { -8, 0, 0 })
	s:bone("Head", "Chest", { 0, 0.66, -0.91 })
	s:bone("Jaw", "Head", { 0, -0.34, -0.49 })
	s:ball("Body", { 1.98, 1.74, 1.86 }, nil, "dark")
	s:ball("Chest", { 3.41, 2.17, 2.28 }, nil, "fur")
	s:ball("Chest", { 2.38, 2.05, 1.85 }, { 0, 0.03, -0.35 }, "dark")
	s:soft("Head", { 1.65, 1.46, 1.24 }, nil, "silver", 0.23)
	s:ball("Head", { 1.56, 1.17, 1.13 }, { 0, -0.11, -0.34 }, "dark")
	s:soft("Jaw", { 1.11, 0.41, 0.85 }, { 0, -0.13, -0.15 }, "fur", 0.12)
	s:box("Head", { 0.69, 0.29, 0.47 }, { 0, -0.12, -0.87 }, "fur")
	s:box("Chest", { 0.62, 0.62, 0.14 }, { 0, -0.43, -1.17 }, "ice", { rot = { 0, 0, 45 } })
	s:box("Chest", { 0.37, 0.37, 0.18 }, { 0, -0.43, -1.21 }, "glow", { rot = { 0, 0, 45 }, mat = "neon" })
	s:mirror(function(k, side)
		local arm, hand, leg = "Arm" .. side, "Hand" .. side, "Leg" .. side
		s:bone(arm, "Chest", { k * 1.54, 0.27, 0 })
		s:bone(hand, arm, { k * 0.66, -1.37, -0.4 })
		s:bone(leg, "Body", { k * 0.66, -0.23, 0.01 })
		s:ball(leg, { 1.02, 1.53, 1.21 }, { k * 0.2, -0.56, 0.17 }, "fur")
		s:soft(leg, { 1.13, 0.65, 1.45 }, { k * 0.23, -1.24, -0.17 }, "dark", 0.2)
		s:ball(arm, { 1.57, 1.74, 1.54 }, { k * 0.28, -0.38, 0 }, "fur")
		s:ball(arm, { 1.68, 0.86, 1.75 }, { k * 0.19, 0.21, -0.04 }, "silver")
		s:ball(arm, { 1.09, 1.41, 1.13 }, { k * 0.6, -1, -0.23 }, "dark")
		s:soft(hand, { 1.47, 1.59, 1.8 }, { 0, -0.63, -0.24 }, "ice", 0.29)
		s:box(hand, { 1.48, 0.18, 1.32 }, { 0, -0.47, -0.25 }, "glow", { mat = "neon" })
		s:box(hand, { 1.5, 0.14, 1.3 }, { 0, -0.29, -0.25 }, "silver", { d = 2 })
		s:ball(
			"Head",
			{ 0.47, 0.15, 0.21 },
			{ k * 0.41, 0.06, -0.82 },
			"glow",
			{ rot = { 0, -k * 15, k * 18 }, face = "angry|open|happy", mat = "neon" }
		)
		s:wedge("Head", { 0.89, 0.32, 0.76 }, { k * 0.43, 0.27, -0.71 }, "ice", { rot = { 0, 0, k * 20 } })
		s:corner("Jaw", { 0.19, 0.45, 0.29 }, { k * 0.47, 0.12, -0.41 }, "rim")
		s:curve(
			"Head",
			{ { k * 0.54, 0.54, -0.32, 0.42 }, { k * 0.79, 1.03, 0.02, 0.27 }, { k * 0.84, 1.11, 0.63, 0.04 } },
			6,
			{ "ice", "rim" }
		)
		for j = 1, 3 do
			s:corner(
				arm,
				{ 0.53, 1.63 - j * 0.26, 0.78 },
				{ k * (0.18 * j - 0.13), 0.73, 0.62 * j - 1.18 },
				"ice",
				{ rot = { 16, 0, -k * 32 }, d = if j == 2 then 1 else 2 }
			)
			s:box(hand, { 0.35, 0.61, 0.56 }, { (j - 2) * 0.42, -1.06, -1.01 }, "dark", { rot = { 14, 0, 0 } })
			s:corner(hand, { 0.33, 1.05, 0.36 }, { (j - 2) * 0.42, -0.79, -1.32 }, "rim", { rot = { -126, 0, 0 } })
			s:box(leg, { 0.26, 0.32, 0.34 }, { k * 0.21 + (j - 2) * 0.31, -1.39, -0.89 }, "silver", { d = 2 })
			s:wedge(
				"Chest",
				{ 0.4, 0.84, 0.77 },
				{ k * (1.34 - 0.19 * j), 0.75 - 0.46 * j, -0.7 },
				"fur",
				{ rot = { 162, 0, k * 21 }, d = 2 }
			)
		end
		s:socket("Claw" .. side, hand, { 0, -1, -1.45 })
		s:trail(hand, { -0.51, -1, -1.49 }, { 0.51, -1, -1.49 }, "glow")
	end)
	s:socket("Mouth", "Jaw", { 0, 0, -0.65 })
	s:socket("Crown", "Head", { 0, 1.3, 0 })
	-- The knuckles move opposite the feet. On the big overhead blow the shoulders lead the hands.
	s:clip(
		"idle",
		{
			length = 3.6,
			loop = true,
			waves = { { "Chest", "rx", 2.5, 1.8 }, { "Head", "ry", 14, 3.6 }, { "Jaw", "rx", 4, 1.8 }, { "ArmL", "rz", 3, 1.8 }, {
				"ArmR",
				"rz",
				-3,
				1.8,
			} },
		}
	)
	local function stride(name: string, beat: number, arc: number)
		s:clip(
			name,
			{
				length = beat,
				loop = true,
				waves = {
					{ "Body", "y", 0.11, beat / 2, 0.22 },
					{ "Chest", "ry", 9, beat },
					{ "Head", "ry", -7, beat },
					{ "ArmL", "rx", arc, beat },
					{ "ArmR", "rx", -arc, beat },
					{ "LegL", "rx", -arc, beat },
					{ "LegR", "rx", arc, beat },
					{ "HandL", "rx", -12, beat, 0.13 },
					{ "HandR", "rx", 12, beat, 0.13 },
				},
			}
		)
	end
	stride("walk", 1.06, 21)
	stride("run", 0.69, 39)
	s:clip(
		"attack",
		{
			length = 1.03,
			hit = 0.46,
			keys = {
				Chest = { { 0, 0, 0, 0 }, { 0.29, 3, 33, 7 }, { 0.46, -11, -29, -9, z = -0.42 }, { 1.03, 0, 0, 0 } },
				ArmR = { { 0, 0, 0, 0 }, { 0.29, 4, 0, 44 }, { 0.46, 73, 21, -15 }, { 0.63, 60, 8, -9 }, { 1.03, 0, 0, 0 } },
				HandR = { { 0, 0, 0, 0 }, { 0.3, 33, 0, 0 }, { 0.46, 8, 0, 0 }, { 1.03, 0, 0, 0 } },
				Head = { { 0, 0, 0, 0 }, { 0.29, 0, -25, 0 }, { 0.46, 8, 21, 0 }, { 1.03, 0, 0, 0 } },
			},
		}
	)
	s:clip(
		"special",
		{
			length = 1.56,
			hit = 0.9,
			keys = {
				Body = { { 0, 0, 0, 0 }, { 0.53, 5, 0, 0, y = -0.14, z = 0.33 }, { 0.9, -4, 0, 0, z = -1.28 }, { 1.56, 0, 0, 0 } },
				Chest = { { 0, 0, 0, 0 }, { 0.58, 12, -36, -10 }, { 0.9, -10, 33, 9 }, { 1.56, 0, 0, 0 } },
				ArmL = { { 0, 0, 0, 0 }, { 0.63, 111, 0, -39 }, { 0.9, 44, -31, 6 }, { 1.56, 0, 0, 0 } },
				ArmR = { { 0, 0, 0, 0 }, { 0.58, 14, 0, 9 }, { 0.9, -32, 0, 37 }, { 1.56, 0, 0, 0 } },
				Jaw = { { 0, 0, 0, 0 }, { 0.62, -28, 0, 0 }, { 1.12, -6, 0, 0 }, { 1.56, 0, 0, 0 } },
			},
		}
	)
	s:clip(
		"ultimate",
		{
			length = 2.8,
			hit = 1.6,
			keys = {
				Body = { { 0, 0, 0, 0 }, { 0.48, 0, 0, 0, y = -0.19 }, { 1.32, 11, 0, 0, y = 0.71 }, { 1.6, -5, 0, 0, y = -0.2, e = "in" }, {
					1.95,
					0,
					0,
					0,
					y = -0.16,
				}, {
					2.8,
					0,
					0,
					0,
				} },
				Chest = { { 0, 0, 0, 0 }, { 1.24, 18, 0, 0 }, { 1.6, -24, 0, 0 }, { 1.94, -22, 0, 0 }, { 2.8, 0, 0, 0 } },
				ArmL = { { 0, 0, 0, 0 }, { 0.74, 76, 0, -37 }, { 1.32, 127, 0, -8 }, { 1.6, 49, 0, 8, e = "in" }, { 1.98, 46, 0, 0 }, {
					2.8,
					0,
					0,
					0,
				} },
				ArmR = { { 0, 0, 0, 0 }, { 0.88, 76, 0, 37 }, { 1.32, 127, 0, 8 }, { 1.6, 49, 0, -8, e = "in" }, { 1.98, 46, 0, 0 }, {
					2.8,
					0,
					0,
					0,
				} },
				Head = { { 0, 0, 0, 0 }, { 1.33, -14, 0, 0 }, { 1.6, 18, 0, 0 }, { 2.8, 0, 0, 0 } },
				Jaw = { { 0, 0, 0, 0 }, { 1.34, -35, 0, 0 }, { 1.6, 0, 0, 0 } },
			},
		}
	)
	s:clip(
		"appear",
		{
			length = 1.45,
			keys = {
				Body = { { 0, 6, 0, 0, y = 3.1 }, { 0.37, -4, 0, 0, y = -0.24, e = "in" }, { 0.94, 4, 0, 0 }, { 1.45, 0, 0, 0 } },
				Head = { { 0, -18, 0, 0 }, { 0.48, -21, 0, 0 }, { 0.87, 29, 0, 0 }, { 1.45, 0, 0, 0 } },
				Jaw = { { 0, 0, 0, 0 }, { 0.85, -33, 0, 0 }, { 1.45, 0, 0, 0 } },
			},
		}
	)
	s:clip(
		"hurt",
		{ length = 0.53, fade = 0.04, keys = {
			Chest = { { 0, 0, 0, 0 }, { 0.13, 18, 16, 9, z = 0.36 }, { 0.53, 0, 0, 0 } },
			Head = { { 0, 0, 0, 0 }, { 0.16, 9, -25, 0 }, { 0.53, 0, 0, 0 } },
		} }
	)
	s:clip(
		"fall",
		{
			length = 1.86,
			hold = true,
			keys = {
				Body = { { 0, 0, 0, 0 }, { 0.46, 12, 0, 0 }, { 1.25, 0, 12, -77, y = -0.17, e = "in" }, { 1.49, 0, 17, -62 }, {
					1.86,
					0,
					17,
					-74,
				} },
				Head = { { 0, 0, 0, 0 }, { 0.7, -31, 0, 0 } },
				ArmR = { { 0, 0, 0, 0 }, { 0.78, 49, 0, 7 }, { 1.25, 61, 0, 0 } },
				ArmL = { { 0, 0, 0, 0 }, { 0.66, -22, 0, -46 }, { 1.65, -13, 0, -24 } },
			},
		}
	)
	s:clip(
		"happy",
		{
			length = 1.6,
			loop = true,
			keys = {
				ArmL = { { 0, 68, 0, 0 }, { 0.4, 62, 0, 37 }, { 0.8, 68, 0, 0 }, { 1.2, 61, 0, -21 }, { 1.6, 68, 0, 0 } },
				ArmR = { { 0, 68, 0, 0 }, { 0.4, 61, 0, 21 }, { 0.8, 68, 0, 0 }, { 1.2, 62, 0, -37 }, { 1.6, 68, 0, 0 } },
			},
			waves = { { "Chest", "rx", 6, 0.8 }, { "Head", "rx", 12, 0.8 }, { "Jaw", "rx", 9, 0.4 } },
		}
	)
	Tier(s, "rare", { wide = 2.48, tall = 4.64 })
end
