--!strict
-- Squallfin flies on a pair of sailcloth fins split like the tips of a quill.
-- Three kite knots carry the charge from its streaming tail back to its prow.
local Kit = require(script.Parent.Parent.Parent.Kit)
local Tier = require(script.Parent.Shared.Tier)
return function(s: Kit.Builder)
	s:palette({ oil = "122540", sail = "267B85", edge = "82DBC8", eye = "FFE38A", spark = "B7FFF7", brass = "B0602C" })
	s:grain({ sail = "cloth", brass = "foil", edge = "glass" })
	s.info.side = 0.55
	s:bone("Body", "Root", { 0, 2.65, 0 })
	s:bone("Head", "Body", { 0, 0, -0.84 })
	s:ball("Body", { 1.9, 1.1, 3.8 }, nil, "oil")
	s:ball("Body", { 1.74, 0.6, 3.5 }, { 0, 0.33, 0 }, "sail")
	s:ball("Head", { 2.25, 0.77, 1.6 }, { 0, -0.04, -0.48 }, "oil")
	s:tri("Head", { 0, 0.64, 0.4 }, { 0, 0.05, -1.72 }, { 0, 0.02, 0.75 }, 0.42, "brass")
	s:mirror(function(k, side)
		local fin = "Fin" .. side
		local tip = "Tip" .. side
		s:bone(fin, "Body", { k * 0.59, 0, -0.88 }, { 0, 0, k * 9 })
		s:bone(tip, fin, { k * 1.68, 0, 0.32 }, { 0, 0, k * 20 })
		s:tri(fin, { 0, 0, -0.32 }, { k * 1.68, 0, 0.32 }, { 0, 0, 2.63 }, 0.19, "sail")
		s:tri(fin, { k * 1.68, 0, 0.32 }, { k * 1.68, 0, 1.67 }, { 0, 0, 2.63 }, 0.2, "oil")
		s:tri(tip, { 0, 0, 0 }, { k * 1.94, 0.26, 1.45 }, { 0, 0, 1.36 }, 0.15, "edge")
		s:tube(fin, { { 0, 0, -0.32 }, { k * 1.68, 0, 0.32 } }, 0.44, 0.25, "oil")
		s:tube(tip, { { 0, 0, 0 }, { k * 1.92, 0.26, 1.45 } }, 0.28, 0.06, "brass")
		for i = 1, 3 do
			local x = k * (i - 1) * 0.49
			s:tri(
				tip,
				{ x, 0.07 * i, 0.55 + 0.2 * i },
				{ x + k * 0.51, 0.07 * i, 0.95 + 0.13 * i },
				{ x + 0.46 * k, 0.08 * i, 2.75 - i * 0.25 },
				0.12,
				"sail"
			)
			s:box(fin, { 0.2, 0.25, 0.19 }, { k * 0.99, 0, 0.46 + 0.35 * i }, "spark", { rot = { 0, 45, 0 }, mat = "neon", d = 2 })
			s:ball("Body", { 0.8, 0.32, 0.57 }, { k * 0.36, 0.49, i * 0.51 - 0.45 }, "oil", { rot = { 0, k * 36, 0 }, d = 2 })
		end
		s:ball(
			"Head",
			{ 0.57, 0.18, 0.28 },
			{ k * 0.53, 0.06, -1.15 },
			"eye",
			{ mat = "neon", rot = { 0, k * -22, k * 21 }, face = "open|angry|happy" }
		)
		s:curve("Head", { { k * 0.75, -0.07, -0.92, 0.32 }, { k * 1.1, -0.34, -1.6, 0.23 }, { k * 0.97, 0, -2.16, 0.08 } }, 6, "edge")
		s:socket("Claw" .. side, tip, { k * 1.9, 0.26, 1.4 })
	end)
	for i, bone in s:chain("Tail", "Body", 5, { 0, 0, 1.22 }, { 0, 0, 0.68 }) do
		s:tube(bone, { { 0, 0, 0 }, { 0, 0, 0.73 } }, 0.31 - 0.036 * i, 0.28 - 0.04 * i, "oil")
		if i % 2 == 1 then
			s:box(bone, { 0.42, 0.31, 0.42 }, { 0, 0, 0.44 }, "brass", { rot = { 0, 45, 0 } })
			s:box(bone, { 0.25, 0.38, 0.25 }, { 0, 0, 0.44 }, "spark", { rot = { 0, 45, 0 }, mat = "neon" })
		end
	end
	s:socket("Crown", "Body", { 0, 0.78, 0 })
	s:socket("Mouth", "Head", { 0, 0, -1.4 })
	-- A stroke travels from the shoulder to each wingtip, then down the five brass rings.
	local function glide(name: string, beat: number, wing: number, lift: number)
		local waves: { any } = { { "Body", "y", lift, beat }, { "Body", "rx", 5, beat, 0.19 }, { "Body", "rz", 6, 2 * beat } }
		s:mirror(function(k, side)
			table.insert(waves, { "Fin" .. side, "rz", k * wing, beat, -0.2 })
			table.insert(waves, { "Tip" .. side, "rz", k * wing * 0.72, beat, -0.36 })
		end)
		for i = 1, 5 do
			table.insert(waves, { "Tail" .. i, "ry", 9, beat * 2, -i * 0.11 })
			table.insert(waves, { "Tail" .. i, "rx", 7, beat, -i * 0.12 })
		end
		s:clip(name, { length = 2 * beat, loop = true, waves = waves })
	end
	glide("idle", 2, 13, 0.19)
	glide("walk", 1.24, 22, 0.32)
	glide("run", 0.71, 29, 0.43)
	glide("happy", 0.6, 34, 0.58)
	s:clip(
		"attack",
		{
			length = 0.88,
			hit = 0.4,
			keys = {
				Body = { { 0, 0, 0, 0 }, { 0.21, 15, -17, -29, y = 0.49 }, { 0.4, -12, 6, 33, z = -1.16, y = -0.45, e = "in" }, {
					0.88,
					0,
					0,
					0,
				} },
				FinR = { { 0, 0, 0, 0 }, { 0.2, 0, 10, 33 }, { 0.4, 0, 0, -43 }, { 0.88, 0, 0, 0 } },
				Tail1 = { { 0, 0, 0, 0 }, { 0.36, 0, -26, 0 }, { 0.58, 0, 25, 0 }, { 0.88, 0, 0, 0 } },
			},
		}
	)
	s:clip(
		"special",
		{
			length = 1.54,
			hit = 0.72,
			keys = {
				Body = { { 0, 0, 0, 0 }, { 0.39, 30, 0, 12, y = 1.34 }, { 0.72, -19, 0, -22, y = -0.56 }, { 0.96, -10, 0, 19 }, {
					1.2,
					3,
					0,
					-12,
					y = -0.32,
				}, {
					1.54,
					0,
					0,
					0,
				} },
				FinL = { { 0, 0, 0, 0 }, { 0.43, 0, 0, -39 }, { 0.72, 0, 0, 42 }, { 1.3, 0, 0, 18 }, { 1.54, 0, 0, 0 } },
				FinR = { { 0, 0, 0, 0 }, { 0.43, 0, 0, 39 }, { 0.72, 0, 0, -42 }, { 1.3, 0, 0, -18 }, { 1.54, 0, 0, 0 } },
			},
			waves = { { "Tail1", "rx", 22, 0.48 } },
		}
	)
	s:clip(
		"ultimate",
		{
			length = 1.7,
			hit = 0.9,
			keys = {
				Body = {
					{ 0, 0, 0, 0 },
					{ 0.28, 16, 0, 48, y = 0.72 },
					{ 0.5, 0, 0, 179, y = 1.65 },
					{ 0.74, -25, 0, 305, y = 0.91 },
					{ 0.9, -12, 0, 360, y = -0.9 },
					{ 1.21, 14, 0, 376, y = 0.47 },
					{ 1.7, 0, 0, 360 },
				},
				FinL = { { 0, 0, 0, 0 }, { 0.54, 0, -45, 5 }, { 0.9, 0, 0, 23 }, { 1.7, 0, 0, 0 } },
				FinR = { { 0, 0, 0, 0 }, { 0.54, 0, 45, -5 }, { 0.9, 0, 0, -23 }, { 1.7, 0, 0, 0 } },
				Tail1 = { { 0, 0, 0, 0 }, { 0.48, -17, 31, 0 }, { 0.97, 24, -16, 0 }, { 1.7, 0, 0, 0 } },
			},
		}
	)
	s:clip(
		"appear",
		{
			length = 1.34,
			keys = {
				Body = { { 0, -24, 49, 47, x = 2, y = 2.7 }, { 0.54, -7, -19, -24, y = -0.65 }, { 0.94, 13, 2, 6, y = 0.32 }, { 1.34, 0, 0, 0 } },
				Tail1 = { { 0, 0, 38, 0 }, { 0.63, 0, -24, 0 }, { 1.34, 0, 0, 0 } },
			},
		}
	)
	s:clip(
		"hurt",
		{
			length = 0.48,
			fade = 0.03,
			keys = { Body = { { 0, 0, 0, 0 }, { 0.13, 21, 0, 36, z = 0.54 }, { 0.32, -6, 0, -12 }, { 0.48, 0, 0, 0 } }, FinR = {
				{ 0, 0, 0, 0 },
				{ 0.21, 0, 0, -43 },
				{ 0.48, 0, 0, 0 },
			} },
		}
	)
	s:clip(
		"fall",
		{
			length = 1.42,
			hold = true,
			keys = {
				Body = { { 0, 0, 0, 0 }, { 0.32, 10, 0, -42, y = 0.61 }, { 0.96, -13, 57, 9, y = -1.74, e = "in" }, { 1.42, 0, 61, 0, y = -2.08 } },
				FinR = { { 0, 0, 0, 0 }, { 1.06, 0, 0, 17 }, { 1.42, 0, 0, -13 } },
				FinL = { { 0, 0, 0, 0 }, { 1.06, 0, 0, -17 }, { 1.42, 0, 0, 13 } },
				Tail1 = { { 0, 0, 0, 0 }, { 1.02, -40, 0, 0 }, { 1.42, 0, -17, 0 } },
			},
		}
	)
	Tier(s, "uncommon", { wide = 2.4, tall = 3.1 })
end
