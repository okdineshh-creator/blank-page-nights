--!strict
-- Rivetclaw drags a broken ship's boiler along the seabed.
-- Its copper claws are shears. The whistle on its back vents as the jaws snap.
local Kit = require(script.Parent.Parent.Parent.Kit)
local Tier = require(script.Parent.Shared.Tier)
return function(s: Kit.Builder)
	s:palette({ shell = "953D22", edge = "E59144", dark = "212133", plate = "32525B", lamp = "9BFFDD", bone = "FFDFAC" })
	s:grain({ shell = "metal", edge = "foil", dark = "basalt", plate = "metal" })
	s.info.side = 0.67
	s:bone("Body", "Root", { 0, 1.52, 0 })
	s:bone("Head", "Body", { 0, 0.02, -0.81 })
	s:ball("Body", { 3.25, 1.66, 2.53 }, nil, "dark")
	s:ball("Body", { 3.48, 1.34, 2.85 }, { 0, 0.38, 0 }, "shell")
	s:ball("Body", { 3.54, 0.33, 2.9 }, { 0, 0.16, 0 }, "edge")
	s:cyl("Body", 1.6, 0.16, { 0, 0.95, 0.15 }, "dark")
	s:cyl("Body", 1.32, 0.42, { 0, 1.24, 0.15 }, "plate")
	s:cyl("Body", 1.5, 0.13, { 0, 1.51, 0.15 }, "edge")
	s:bone("Whistle", "Body", { 0, 1.5, 0.15 })
	s:cyl("Whistle", 0.71, 0.4, { 0, 0.2, 0 }, "plate")
	s:cyl("Whistle", 0.83, 0.17, { 0, 0.48, 0 }, "lamp", { mat = "neon" })
	s:cyl("Whistle", 1, 0.14, { 0, 0.64, 0 }, "edge")
	s:cyl("Whistle", 0.75, 0.05, { 0, 0.73, 0 }, "dark")
	s:soft("Head", { 1.78, 0.79, 0.85 }, { 0, -0.19, -0.24 }, "plate", 0.16)
	s:mirror(function(k, side)
		local arm, claw = "Arm" .. side, "Claw" .. side
		s:bone(arm, "Body", { k * 1.32, 0, -0.53 })
		s:bone(claw, arm, { k * 0.62, 0.14, -0.97 }, { -8, k * 17, k * 12 })
		s:bone("Jaw" .. side, claw, { 0, 0, -0.35 })
		s:ball("Head", { 0.43, 0.82, 0.44 }, { k * 0.51, 0.34, -0.67 }, "dark", { rot = { 0, 0, -k * 18 } })
		s:ball("Head", { 0.28, 0.32, 0.22 }, { k * 0.54, 0.43, -0.84 }, "lamp", { mat = "neon", face = "open|angry|happy" })
		s:box("Head", { 0.74, 0.19, 0.47 }, { k * 0.53, 0.69, -0.71 }, "shell", { rot = { 0, 0, k * 21 } })
		s:tube(arm, { { 0, 0, 0 }, { k * 0.75, -0.2, -0.3 }, { k * 0.62, 0.14, -1 } }, 0.62, 0.4, "plate")
		s:ball(claw, { 1.23, 1.28, 1.14 }, nil, "shell")
		s:ball(claw, { 1.25, 0.18, 1.16 }, nil, "edge", { d = 2 })
		s:tri(claw, { 0, -0.55, 0 }, { 0, 0, -0.5 }, { 0, 0.12, -1.75 }, 0.51, "shell")
		s:tri("Jaw" .. side, { 0, 0, 0 }, { 0, 0.57, 0.26 }, { 0, 0.49, -1.28 }, 0.44, "edge")
		for j = 1, 3 do
			s:wedge("Jaw" .. side, { 0.28, 0.26, 0.22 }, { 0, 0.1 * j, -0.31 * j }, "bone", { rot = { 180, 0, 0 }, d = 2 })
			local leg = "Leg" .. side .. j
			s:bone(leg, "Body", { k * 1.13, -0.12, 0.52 * j - 0.92 })
			s:tube(leg, { { 0, 0, 0 }, { k * 0.67, 0.14, 0.26 * j }, { k * 1.04, -1.31, 0.49 * j } }, 0.46, 0.14, "plate")
			s:ball(leg, { 0.51, 0.48, 0.51 }, { k * 0.67, 0.13, 0.26 * j }, "shell", { d = 2 })
			s:ball("Body", { 0.15, 0.16, 0.16 }, { k * (0.38 * j), 0.53, 1.38 - 0.05 * j * j }, "edge", { d = 3 })
		end
		s:socket(claw, claw, { 0, 0, -1.55 })
	end)
	s:socket("Mouth", "Head", { 0, 0, -0.98 })
	s:socket("Crown", "Whistle", { 0, 0.76, 0 })
	-- Opposite tripods carry the boiler. The whistle pops just before the claws meet.
	s:clip(
		"idle",
		{
			length = 2.4,
			loop = true,
			waves = {
				{ "Body", "y", 0.05, 1.2 },
				{ "Whistle", "y", 0.12, 1.2, 0.18 },
				{ "JawL", "rx", 11, 1.2 },
				{ "JawR", "rx", 11, 1.2, 0.45 },
				{ "Head", "ry", 13, 2.4 },
			},
		}
	)
	local function scuttle(name: string, beat: number, stride: number)
		local waves: { any } = { { "Body", "y", 0.07, beat / 2 }, { "Body", "rz", 4, beat }, { "Whistle", "y", 0.14, beat / 2, 0.2 } }
		s:mirror(function(k, side)
			table.insert(waves, { "Arm" .. side, "rx", k * 11, beat })
			for j = 1, 3 do
				local shift = if k * (-1) ^ j > 0 then 0 else 0.5
				table.insert(waves, { "Leg" .. side .. j, "rx", stride, beat, shift })
				table.insert(waves, { "Leg" .. side .. j, "y", 0.1, beat, shift + 0.25 })
			end
		end)
		s:clip(name, { length = beat, loop = true, waves = waves })
	end
	scuttle("walk", 0.59, 21)
	scuttle("run", 0.35, 32)
	s:clip(
		"attack",
		{
			length = 0.73,
			hit = 0.32,
			keys = {
				Body = { { 0, 0, 0, 0 }, { 0.18, 5, -23, -6, z = 0.28 }, { 0.32, -7, 22, 5, z = -0.68, e = "in" }, { 0.73, 0, 0, 0 } },
				ArmL = { { 0, 0, 0, 0 }, { 0.18, 26, 19, 0 }, { 0.32, 8, -14, 0, z = -0.6 }, { 0.73, 0, 0, 0 } },
				JawL = { { 0, 0, 0, 0 }, { 0.23, 41, 0, 0 }, { 0.32, -12, 0, 0 }, { 0.73, 0, 0, 0 } },
			},
		}
	)
	s:clip(
		"special",
		{
			length = 1.24,
			hit = 0.7,
			keys = {
				Body = { { 0, 0, 0, 0 }, { 0.44, 10, 0, 0, y = -0.19, z = 0.53 }, { 0.7, -5, 0, 0, z = -1.35 }, { 1.24, 0, 0, 0 } },
				ArmL = { { 0, 0, 0, 0 }, { 0.48, 22, 41, -17 }, { 0.7, 0, -27, 0 }, { 1.24, 0, 0, 0 } },
				ArmR = { { 0, 0, 0, 0 }, { 0.48, 22, -41, 17 }, { 0.7, 0, 27, 0 }, { 1.24, 0, 0, 0 } },
				Whistle = { { 0, 0, 0, 0 }, { 0.55, 0, 0, 0, y = 0.59 }, { 0.72, 0, 0, 0, y = -0.35 }, { 1.24, 0, 0, 0 } },
			},
		}
	)
	s:clip(
		"ultimate",
		{
			length = 1.5,
			hit = 0.8,
			keys = {
				Body = {
					{ 0, 0, 0, 0 },
					{ 0.24, -8, 0, 0, y = -0.29 },
					{ 0.56, 23, 0, 0, y = 2.3, e = "out" },
					{ 0.8, -8, 0, 0, y = -0.36, e = "in" },
					{ 1, 4, 0, 0, y = 0.26 },
					{ 1.5, 0, 0, 0 },
				},
				ArmR = { { 0, 0, 0, 0 }, { 0.6, 58, -25, 0 }, { 0.8, -11, 10, 0 }, { 1.5, 0, 0, 0 } },
				ArmL = { { 0, 0, 0, 0 }, { 0.6, 58, 25, 0 }, { 0.8, -11, -10, 0 }, { 1.5, 0, 0, 0 } },
				Whistle = { { 0, 0, 0, 0 }, { 0.8, 0, 0, 0, y = -0.32 }, { 0.91, 0, 0, 0, y = 0.64 }, { 1.5, 0, 0, 0 } },
			},
		}
	)
	s:clip(
		"appear",
		{
			length = 1.1,
			keys = {
				Body = { { 0, 0, 60, 25, x = -2, y = 1.4 }, { 0.39, 0, -9, -7, y = -0.2 }, { 0.6, 0, 7, 3, y = 0.21 }, { 1.1, 0, 0, 0 } },
				JawR = { { 0, 0, 0, 0 }, { 0.7, 44, 0, 0 }, { 0.84, -9, 0, 0 }, { 1.1, 0, 0, 0 } },
			},
		}
	)
	s:clip(
		"hurt",
		{
			length = 0.41,
			fade = 0.03,
			keys = { Body = { { 0, 0, 0, 0 }, { 0.1, 11, -17, -8, z = 0.47 }, { 0.41, 0, 0, 0 } }, Whistle = {
				{ 0, 0, 0, 0 },
				{ 0.18, 0, 0, 0, y = 0.41 },
				{ 0.41, 0, 0, 0 },
			} },
		}
	)
	s:clip(
		"fall",
		{
			length = 1.18,
			hold = true,
			keys = {
				Body = { { 0, 0, 0, 0 }, { 0.19, 18, -14, 0, y = 0.43 }, { 0.58, 0, 5, 15, y = -0.63 }, { 1.18, -8, 0, 8, y = -0.76 } },
				Whistle = { { 0, 0, 0, 0 }, { 0.73, 0, 0, -31, y = -0.6 } },
				ArmL = { { 0, 0, 0, 0 }, { 0.55, -7, 47, 35 } },
			},
		}
	)
	s:clip(
		"happy",
		{
			length = 1.44,
			loop = true,
			waves = {
				{ "Body", "y", 0.16, 0.72 },
				{ "ArmL", "rx", 27, 0.72 },
				{ "ArmR", "rx", -27, 0.72 },
				{ "JawL", "rx", 17, 0.36 },
				{ "JawR", "rx", 17, 0.36 },
				{ "Whistle", "y", 0.19, 0.36 },
			},
		}
	)
	Tier(s, "common", { wide = 2.3, tall = 3.2 })
end
