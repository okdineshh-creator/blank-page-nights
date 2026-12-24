--!strict
-- Ember Hound: last night's campfire, still awake. A shaggy coat of white ash, and under it the coals still glow.
-- Habit: it chases the sparks that fall off its own tail, and is surprised every time.
local Kit = require(script.Parent.Parent.Parent.Kit)
local Ease, Legs = Kit.Ease, Kit.Legs

local CORE, FLAME, EMBER, SMOKE = Color3.fromHex("FFF0C2"), Color3.fromHex("FFB23E"), Color3.fromHex("F2602A"), Color3.fromHex("5A4A52")

return function(s: Kit.Builder)
	s:palette({ ash = "D9CDC6", smoke = "9C8A8E", char = "3A2C36", rust = "C4512B", stone = "77839A", glow = "FF8B2C", eye = "FFA21F" })
	s.info.side = 0.55 -- at the player's side it is shown this much smaller

	s:bone("Body", "Root", { 0, 2.3, 0.15 })
	s:bone("Chest", "Body", { 0, 0.08, -0.8 })
	s:bone("Hips", "Body", { 0, 0, 0.85 })
	s:bone("Neck", "Chest", { 0, 0.42, -0.5 })
	s:bone("Head", "Neck", { 0, 0.86, -0.5 })
	s:bone("Jaw", "Head", { 0, -0.24, -0.38 })

	-- burnt underneath, white ash on top: deep chest, narrow waist, made to run all night
	s:ball("Chest", { 1.5, 1.86, 2.0 }, { 0, -0.04, 0 }, "char")
	s:ball("Chest", { 1.62, 1.3, 1.96 }, { 0, 0.3, 0.06 }, "ash")
	s:ball("Body", { 1.14, 1.16, 2.2 }, { 0, 0.02, 0.1 }, "char")
	s:ball("Hips", { 1.3, 1.36, 1.5 }, { 0, -0.02, 0 }, "char")
	s:ball("Hips", { 1.42, 1.08, 1.5 }, { 0, 0.22, 0.02 }, "ash")
	-- the coals along its back. The fur hides them until it stands up
	s:ball("Chest", { 1.12, 0.6, 1.72 }, { 0, 0.72, 0.16 }, "glow", { mat = "neon" })
	s:ball("Body", { 1.02, 0.74, 1.6 }, { 0, 0.36, 0.3 }, "glow", { mat = "neon" })
	s:ball("Hips", { 1.0, 0.5, 1.2 }, { 0, 0.58, 0.06 }, "glow", { mat = "neon", d = 2 })

	-- ───── fur: rows of soft ragged locks, each row on its own hinge so it can stand up ─────
	-- one lock runs from a to b: thick at the root, thin at the tip
	local function lock(bone: string, a: { number }, b: { number }, thick: number, color: string, d: number?)
		local x, y, z = b[1] - a[1], b[2] - a[2], b[3] - a[3]
		local long = math.sqrt(x * x + y * y + z * z)
		local rot = { math.deg(math.acos(y / long)), math.deg(math.atan2(x, z)), 0 }
		s:ball(bone, { thick, long * 0.88, thick * 0.8 }, { a[1] + x * 0.38, a[2] + y * 0.38, a[3] + z * 0.38 }, color, { rot = rot, d = d or 1 })
		s:ball(bone, { thick * 0.6, long * 0.78, thick * 0.52 }, { a[1] + x * 0.64, a[2] + y * 0.64 + 0.02, a[3] + z * 0.64 }, color, { rot = rot, d = math.max(2, d or 1) })
	end
	local function row(name: string, parent: string, at: { number }, wide: number, long: number, top: string, under: string, tilt: number?)
		s:bone(name, parent, at, { tilt or 0, 0, 0 })
		lock(name, { 0, 0.02, -0.15 }, { 0, 0.26 * long, long }, 0.7 * wide, top)
		s:mirror(function(side)
			lock(name, { side * 0.36 * wide, -0.14, -0.1 }, { side * 0.72 * wide, -0.02, long * 0.92 }, 0.62 * wide, under, if name == "Ruff" then 1 else 2)
		end)
	end
	row("Ruff", "Neck", { 0, 0.62, 0.34 }, 1.24, 1.5, "ash", "ash", -26)
	s:mirror(function(side)
		lock("Ruff", { side * 0.7, -0.5, -0.1 }, { side * 1.22, -0.62, 1.05 }, 0.64, "smoke", 2)
	end)
	row("Back1", "Chest", { 0, 0.96, 0 }, 1.1, 1.3, "smoke", "ash", -4)
	row("Back2", "Body", { 0, 0.72, -0.1 }, 1.0, 1.2, "ash", "smoke", -2)
	row("Back3", "Hips", { 0, 0.78, -0.3 }, 1.0, 1.25, "smoke", "ash", -4)
	local ROWS = { "Ruff", "Back1", "Back2", "Back3" }

	-- neck, and last night's ring of hearth stones around it
	s:curve("Neck", { { 0, -0.1, 0.1, 1.16 }, { 0, 0.4, -0.16, 0.98 }, { 0, 0.86, -0.46, 0.9 } }, 2, "char", { long = 2 })
	for i = 0, 7 do
		local a = i / 8 * 2 * math.pi
		local big = if i % 2 == 0 then 1.12 else 0.94
		s:ball("Neck", { 0.56 * big, 0.44 * big, 0.46 * big }, { 0.7 * math.sin(a), 0.2 - 0.36 * math.cos(a), -0.16 - 0.56 * math.cos(a) }, "stone", { mat = "stone", rot = { 24, -math.deg(a), i * 23 % 40 - 20 }, d = if i % 2 == 0 and i ~= 4 then 1 else 2 })
	end
	s:bone("Bib", "Chest", { 0, 0.02, -0.86 })
	lock("Bib", { 0, 0.3, 0.05 }, { 0, -1.0, -0.12 }, 0.78, "ash")
	s:mirror(function(side)
		lock("Bib", { side * 0.42, 0.24, 0.14 }, { side * 0.42, -0.74, 0.14 }, 0.54, "smoke", 2)
	end)
	s:sway({ "Bib" }, { stiff = 130, damp = 8, lift = 10, wind = 3 })

	-- ───── head: a burnt face in a frame of ash ─────
	local skull = { 1.24, 1.1, 1.3 }
	s:ball("Head", skull, { 0, 0.12, -0.08 }, "char")
	s:ball("Head", { 1.2, 0.72, 1.16 }, { 0, 0.4, 0.1 }, "ash")
	s:ball("Head", { 0.64, 0.52, 1.36 }, { 0, -0.06, -0.86 }, "char")
	s:ball("Head", { 0.34, 0.26, 0.26 }, { 0, 0.1, -1.5 }, "rust")
	s:sideEyes("Head", skull, { 0, 0.12, -0.08 }, { 0.56, 0.22, -0.86 }, { 0.42, 0.48 }, "eye", { line = "20161E", toward = { -0.1, 0, -0.08 } })
	s:mirror(function(side)
		-- brows, cheeks and moustache
		lock("Head", { side * 0.16, 0.44, -0.72 }, { side * 0.92, 0.74, -0.5 }, 0.32, "ash")
		lock("Head", { side * 0.5, 0.16, -0.06 }, { side * 0.84, -0.84, 0.3 }, 0.6, "ash")
		lock("Head", { side * 0.17, 0.0, -1.32 }, { side * 0.44, -0.56, -0.8 }, 0.32, "ash", 2)
	end)
	lock("Head", { -0.1, 0.72, 0.06 }, { 0.34, 0.74, -0.86 }, 0.46, "ash", 2) -- slept on that side
	lock("Head", { 0.1, 0.74, 0.1 }, { 0.62, 0.92, -0.56 }, 0.4, "smoke", 3)
	s:ball("Jaw", { 0.5, 0.24, 1.02 }, { 0, -0.08, -0.44 }, "char")
	s:ball("Jaw", { 0.4, 0.16, 0.86 }, { 0, 0.02, -0.42 }, "glow", { mat = "neon", shadow = false, d = 2 })
	s:bone("Beard", "Jaw", { 0, -0.14, -0.62 })
	lock("Beard", { 0, 0.1, -0.02 }, { 0, -0.78, -0.14 }, 0.46, "ash", 2)
	s:sway({ "Beard" }, { stiff = 110, damp = 6, lift = 16, wind = 5 })
	s:bone("Tongue", "Jaw", { 0.12, 0.02, -0.72 })
	s:ball("Tongue", { 0.28, 0.1, 0.66 }, { 0.06, -0.08, -0.22 }, "rust", { rot = { -34, -14, 0 }, face = "happy|open", shadow = false, d = 2 })
	-- one ear listens. The other one fell asleep, and its tip never quite went out
	s:bone("EarL", "Head", { -0.42, 0.56, 0.12 }, { 0, 0, 14 })
	lock("EarL", { 0, -0.1, 0 }, { -0.02, 1.3, 0.04 }, 0.54, "ash")
	s:ball("EarL", { 0.26, 0.72, 0.16 }, { 0, 0.42, -0.17 }, "rust", { d = 2, shadow = false })
	s:bone("EarR", "Head", { 0.42, 0.56, 0.12 }, { 0, 0, -20 })
	s:ball("EarR", { 0.52, 0.86, 0.36 }, { 0, 0.24, 0 }, "ash")
	s:bone("EarRb", "EarR", { 0.02, 0.56, 0 }, { 0, 0, -112 })
	s:ball("EarRb", { 0.46, 0.8, 0.3 }, { 0, 0.26, 0 }, "smoke")
	s:ball("EarRb", { 0.24, 0.3, 0.22 }, { 0, 0.6, 0 }, "glow", { mat = "neon", d = 2 })
	s:sway({ "EarRb" }, { stiff = 60, damp = 5, lift = 40, wind = 6 })
	s:sway({ "EarL" }, { stiff = 120, damp = 7, lift = 18, wind = 3 })

	-- ───── tail: a torch it is not aware of ─────
	local tail = s:chain("Tail", "Hips", 4, { 0, 0.42, 0.6 }, { 0, 0.34, 0.4 }, { 0, 0, 0 })
	for i, b in { { 0.6, 0.95, "ash" }, { 0.92, 1.12, "ash" }, { 0.98, 1.12, "smoke" }, { 0.76, 0.98, "glow" } } do
		s:ball(tail[i], { b[1] :: number, b[2] :: number, b[1] :: number }, { 0, 0.18, 0.2 }, b[3] :: string, { rot = { 48, 0, 0 }, mat = if i == 4 then "neon" else nil })
		if i == 2 or i == 3 then
			lock(tail[i], { 0, 0.02, 0.05 }, { 0, -0.5, 0.96 }, 0.56, if i == 2 then "smoke" else "char", 2)
		end
	end
	s:sway(tail, { stiff = 90, damp = 7, lift = 26, wind = 5 })

	-- ───── legs: charred sticks, and paws that stepped in the ash ─────
	local legs = {} :: { [string]: any }
	s:mirror(function(side, L)
		local f = "LegF" .. L
		s:bone(f, "Chest", { side * 0.54, -0.35, -0.12 })
		s:ball(f, { 0.64, 1.16, 0.9 }, { side * 0.04, -0.08, 0.06 }, "ash", { rot = { -18, 0, 0 } })
		s:curve(f, { { 0, 0, 0, 0.56 }, { side * 0.03, -0.38, 0.16, 0.46 }, { side * 0.04, -0.72, 0.28, 0.38 } }, 1, "char", { long = 1.4 })
		lock(f, { side * 0.08, -0.3, 0.26 }, { side * 0.14, -0.72, 0.96 }, 0.4, "smoke", 2)
		s:bone(f .. "b", f, { side * 0.04, -0.72, 0.28 })
		s:curve(f .. "b", { { 0, 0.05, 0, 0.42 }, { 0, -0.5, -0.12, 0.32 }, { 0, -1.05, -0.2, 0.36 } }, 1, "char", { long = 1.25 })
		s:ball(f .. "b", { 0.6, 0.38, 0.84 }, { 0, -1.13, -0.36 }, "ash")
		legs[f] = { low = f .. "b", foot = { 0, -1.28, -0.22 } }
		local b = "LegB" .. L
		s:bone(b, "Hips", { side * 0.46, -0.12, 0.12 })
		s:ball(b, { 0.66, 1.32, 1.06 }, { side * 0.06, -0.26, -0.1 }, "ash", { rot = { 24, 0, side * 4 } })
		lock(b, { side * 0.12, -0.42, 0.14 }, { side * 0.2, -0.96, 0.72 }, 0.46, "smoke", 2)
		s:bone(b .. "b", b, { side * 0.1, -0.74, -0.34 })
		s:curve(b .. "b", { { 0, 0.05, 0, 0.46 }, { 0, -0.34, 0.36, 0.34 }, { 0, -0.6, 0.5, 0.28 }, { 0, -0.92, 0.42, 0.3 }, { 0, -1.22, 0.32, 0.32 } }, 2, "char", { long = 1.7 })
		s:ball(b .. "b", { 0.58, 0.38, 0.8 }, { 0, -1.27, 0.18 }, "ash")
		legs[b] = { low = b .. "b", foot = { 0, -1.42, 0.3 } }
	end)

	s:trail("Tail4", { 0, 0, 0.1 }, { 0, 0.7, 0.6 }, "glow")
	s:trail("Head", { 0, 0.05, -1.3 }, { 0, -0.5, -1.1 }, "glow")
	s:socket("Mouth", "Head", { 0, -0.2, -1.5 })
	s:socket("Tail", "Tail4", { 0, 0.5, 0.45 })
	s:socket("PawL", "LegFLb", { 0, -1.2, -0.4 })
	s:socket("PawR", "LegFRb", { 0, -1.2, -0.4 })

	-- ───── animation ─────
	local function clip(name: string, def: { [string]: any }, feet: { [string]: { any } }?)
		s:clip(name, Legs.plant(s, legs, def, feet))
	end
	-- the same keys for every row of fur, a moment later toward the tail
	local function fur(keys: { [string]: any }, list: { { [any]: any } }, late: number?): { [string]: any }
		for i, name in ROWS do
			local out = {}
			for k, key in list do
				out[k] = { math.max(0, key[1] + (if k > 1 and k < #list then (i - 1) * (late or 0.02) else 0)), key[2], 0, 0, e = key.e }
			end
			keys[name] = out
		end
		return keys
	end

	clip("idle", {
		length = 5.2, loop = true,
		waves = {
			-- pants and wags with its whole back half, big enough to see at half the player's height
			{ "Body", "y", 0.07, 0.4333 }, { "Chest", "rx", 2.2, 0.4333 }, { "Jaw", "rx", 5, 0.4333, 0.2 }, { "Hips", "ry", 9, 0.4333 }, { "Tail1", "ry", 24, 0.4333, -0.08 }, { "Tail2", "ry", 20, 0.4333, -0.18 }, { "Tail3", "ry", 16, 0.4333, -0.28 },
			{ "Head", "ry", 7, 2.6 }, { "Neck", "rx", 3, 0.8667 }, { "Ruff", "rx", 5, 0.8667 }, { "Back1", "rx", 4, 0.8667, 0.1 }, { "Back2", "rx", 4, 0.8667, 0.2 }, { "Back3", "rx", 4, 0.8667, 0.3 },
		},
		keys = {
			-- sees a spark behind it. Freezes. Chases it all the way round, pounces, and finds nothing
			Body = {
				{ 0, 0, 0, 0 }, { 1.5, 0, 0, 0 }, { 1.62, 0, 0, 0, y = 0.12, e = "out" }, { 1.95, 0, 0, 0, y = -0.1 }, { 2.05, 0, 0, 0, y = -0.2 }, { 2.75, 0, 360, -7, y = 0.1, e = "smooth" }, { 2.95, 13, 360, 0, y = 0.5, e = "out" }, { 3.12, -20, 360, 0, y = -0.35, z = -0.3, e = "in" },
				{ 3.7, -20, 360, 0, y = -0.35, z = -0.3 }, { 4.0, 0, 360, 0 }, { 5.2, 0, 360, 0 },
			},
			Head = { { 0, 0, 0, 0 }, { 1.4, 0, 0, 0 }, { 1.62, 6, 40, 10, e = "back" }, { 1.98, 0, 62, 6 }, { 2.7, 0, 62, 0 }, { 2.95, -10, 0, 0 }, { 3.12, 6, 0, 0 }, { 3.35, 4, 22, 12 }, { 3.6, 4, -22, -12 }, { 3.9, 12, 0, 0, e = "back" }, { 4.4, 0, 0, 0 } },
			Jaw = { { 0, -16, 0, 0 }, { 1.5, -16, 0, 0 }, { 1.62, 0, 0, 0 }, { 2.0, 0, 0, 0 }, { 2.2, -26, 0, 0 }, { 3.02, -26, 0, 0 }, { 3.12, 0, 0, 0, e = "in" }, { 3.8, 0, 0, 0 }, { 4.1, -16, 0, 0 } },
			EarL = { { 0, 0, 0, 0 }, { 0.7, 0, 0, 0 }, { 0.78, 0, 34, 10, e = "out" }, { 0.95, 0, 0, 0 }, { 1.54, 0, 0, 0 }, { 1.62, 0, -40, -8, e = "back" }, { 2.6, 10, -20, 0 }, { 3.2, 0, 0, 0 } },
		},
		faces = { { 0, "happy" }, { 1.5, "open" }, { 2.0, "angry" }, { 3.2, "open" }, { 4.0, "happy" } },
		cues = { { 3.12, "step" } },
	}, {
		LegFL = { { 0, 0, 0, 0 }, { 2.0, 0, 0, 0 }, { 2.1, 0, 0.5, 0, free = 1 }, { 2.3, 0, 0.1, -0.3, free = 1 }, { 2.5, 0, 0.6, 0.2, free = 1 }, { 2.75, 0, 0.3, -0.2, free = 1 }, { 2.95, 0, 0.8, -0.6, free = 1 }, { 3.12, 0, 0, -0.75, free = 0, e = "in" }, { 3.7, 0, 0, -0.75 }, { 3.9, 0, 0.3, -0.3 }, { 4.05, 0, 0, 0 } },
		LegFR = { { 0, 0, 0, 0 }, { 2.0, 0, 0, 0 }, { 2.15, 0, 0.1, -0.3, free = 1 }, { 2.35, 0, 0.6, 0.2, free = 1 }, { 2.55, 0, 0.1, -0.3, free = 1 }, { 2.75, 0, 0.6, 0, free = 1 }, { 2.95, 0, 0.8, -0.6, free = 1 }, { 3.12, 0, 0, -0.75, free = 0, e = "in" }, { 3.75, 0, 0, -0.75 }, { 3.95, 0, 0.3, -0.3 }, { 4.1, 0, 0, 0 } },
		LegBL = { { 0, 0, 0, 0 }, { 2.0, 0, 0, 0 }, { 2.15, 0, 0.1, 0.2, free = 1 }, { 2.35, 0, 0.5, -0.2, free = 1 }, { 2.55, 0, 0.1, 0.2, free = 1 }, { 2.75, 0, 0, 0, free = 0 } },
		LegBR = { { 0, 0, 0, 0 }, { 2.0, 0, 0, 0 }, { 2.1, 0, 0.5, -0.2, free = 1 }, { 2.3, 0, 0.1, 0.2, free = 1 }, { 2.5, 0, 0.5, -0.2, free = 1 }, { 2.75, 0, 0, 0, free = 0 } },
	})
	-- a springy trot
	local one, two = Legs.pace(0.46, 0, 0.72, 0.62, 0.46), Legs.pace(0.46, 0.5, 0.72, 0.62, 0.46)
	clip("walk", {
		length = 0.46, loop = true, keys = { Jaw = { { 0, -14, 0, 0 } }, Head = { { 0, 4, 0, 0 } } }, faces = { { 0, "happy" } },
		waves = { { "Body", "y", 0.14, 0.23, 0.2 }, { "Body", "rx", 2.4, 0.23 }, { "Hips", "ry", 5, 0.46 }, { "Neck", "rx", 5, 0.23, 0.4 }, { "Tail1", "ry", 18, 0.46 }, { "Tail2", "ry", 16, 0.46, -0.1 }, { "Ruff", "rx", 8, 0.23 }, { "Back1", "rx", 6, 0.23, 0.1 }, { "Back2", "rx", 6, 0.23, 0.2 }, { "Back3", "rx", 6, 0.23, 0.3 } },
		cues = { { 0.02, "step" }, { 0.25, "step" } },
	}, { LegFL = one, LegBR = one, LegFR = two, LegBL = two })
	-- flat out: all four paws gathered under it, then stretched so far that its belly nearly touches
	local function stride(late: number, back: number): { any }
		local out = {}
		for i = 0, 12 do
			local x = (i / 12 + late) % 1
			local a = x * 2 * math.pi
			table.insert(out, { i / 12 * 0.4, 0, 0.42 + 0.42 * math.sin(a), -0.1 + back - 1.15 * math.cos(a), free = 1, e = "lin" })
		end
		return out
	end
	clip("run", {
		length = 0.4, loop = true, fade = 0.1, keys = { Jaw = { { 0, -10, 0, 0 } }, Neck = { { 0, -16, 0, 0 } }, Head = { { 0, 14, 0, 0 } }, Tail1 = { { 0, 34, 0, 0 } }, EarL = { { 0, 40, 0, 0 } }, Body = { { 0, 0, 0, 0, y = 0.05 } } }, faces = { { 0, "angry" } },
		waves = { { "Body", "rx", 11, 0.4 }, { "Body", "y", 0.34, 0.4, 0.2 }, { "Chest", "rx", 10, 0.4, 0.1 }, { "Hips", "rx", -16, 0.4, 0.1 }, { "Neck", "rx", 9, 0.4, 0.5 }, { "Ruff", "rx", 14, 0.4 }, { "Back1", "rx", 11, 0.4, 0.1 }, { "Back2", "rx", 11, 0.4, 0.2 }, { "Back3", "rx", 11, 0.4, 0.3 } },
		cues = { { 0.05, "step" }, { 0.25, "step" } },
	}, { LegFL = stride(0, 0), LegFR = stride(0.1, 0), LegBL = stride(0.52, 0.1), LegBR = stride(0.6, 0.1) })

	-- Hot Bite: one jump, one snap, and a good shake
	clip("attack", {
		length = 1.15, hit = 0.55,
		keys = fur({
			Body = { { 0, 0, 0, 0 }, { 0.16, -4, 0, 0, y = -0.5, z = 0.35, e = "out" }, { 0.36, 24, 0, 0, y = 1.0, z = 0, e = "out" }, { 0.44, 20, 0, 0, y = 1.15 }, { 0.55, -20, 0, 0, y = 0.2, z = -0.8, e = "in" }, { 0.62, -22, 0, 0, y = 0, z = -0.85 }, { 0.85, -8, 0, 0, y = -0.1, z = -0.4 }, { 1.15, 0, 0, 0 } },
			Neck = { { 0, 0, 0, 0 }, { 0.16, -8, 0, 0 }, { 0.42, 34, 0, 0 }, { 0.55, -26, 0, 0, e = "in" }, { 0.62, -26, 0, 0 }, { 0.68, -18, 26, 0 }, { 0.75, -18, -26, 0 }, { 0.82, -16, 20, 0 }, { 0.89, -12, -14, 0 }, { 1.1, 0, 0, 0 } },
			Head = { { 0, 0, 0, 0 }, { 0.42, 14, 0, 0 }, { 0.55, -4, 0, 0, e = "in" }, { 0.68, 0, 0, 24 }, { 0.75, 0, 0, -24 }, { 0.82, 0, 0, 18 }, { 0.89, 0, 0, -12 }, { 1.1, 0, 0, 0 } },
			Jaw = { { 0, 0, 0, 0 }, { 0.3, -20, 0, 0 }, { 0.44, -58, 0, 0, e = "out" }, { 0.52, -58, 0, 0 }, { 0.56, 0, 0, 0, e = "in" }, { 1.15, 0, 0, 0 } },
			Hips = { { 0, 0, 0, 0 }, { 0.16, 12, 0, 0 }, { 0.4, -24, 0, 0 }, { 0.55, 14, 0, 0 }, { 1.0, 0, 0, 0 } },
			EarL = { { 0, 0, 0, 0 }, { 0.2, 46, 0, 0 }, { 0.6, 46, 0, 0 }, { 1.0, 0, 0, 0 } },
		}, { { 0, 0 }, { 0.16, -34, e = "back" }, { 0.44, -40 }, { 0.56, -58, e = "out" }, { 0.85, -14 }, { 1.15, 0 } }),
		faces = { { 0, "angry" }, { 0.9, "happy" } },
		cues = { { 0.18, "step" }, { 0.55, "snap" } },
	}, {
		LegFL = { { 0, 0, 0, 0 }, { 0.18, 0, 0, 0 }, { 0.36, -0.1, 0.7, -0.7, free = 1, e = "out" }, { 0.46, -0.1, 0.8, -0.8, free = 1 }, { 0.6, 0, 0, -0.9, free = 0, e = "in" }, { 0.88, 0, 0, -0.9 }, { 1.0, 0, 0.3, -0.4 }, { 1.12, 0, 0, 0 } },
		LegFR = { { 0, 0, 0, 0 }, { 0.18, 0, 0, 0 }, { 0.36, 0.1, 0.55, -0.5, free = 1, e = "out" }, { 0.46, 0.1, 0.7, -0.6, free = 1 }, { 0.62, 0, 0, -0.8, free = 0, e = "in" }, { 0.92, 0, 0, -0.8 }, { 1.03, 0, 0.3, -0.4 }, { 1.14, 0, 0, 0 } },
		LegBL = { { 0, 0, 0, 0 }, { 0.24, 0, 0, 0 }, { 0.36, 0, 0, 0.7, free = 1 }, { 0.48, 0, 0.3, 0.6, free = 1 }, { 0.66, 0, 0, -0.3, free = 0, e = "in" }, { 0.95, 0, 0, -0.3 }, { 1.1, 0, 0, 0 } },
		LegBR = { { 0, 0, 0, 0 }, { 0.24, 0, 0, 0 }, { 0.38, 0, 0, 0.6, free = 1 }, { 0.48, 0, 0.3, 0.5, free = 1 }, { 0.68, 0, 0, -0.3, free = 0, e = "in" }, { 0.98, 0, 0, -0.3 }, { 1.12, 0, 0, 0 } },
	})

	-- Three Barks: every bark throws it back on its paws, the last one lifts it off the ground
	do
		local BARK = { 0.8, 1.08, 1.36 }
		local body, neck, head, jaw, puff = { { 0, 0, 0, 0 } } :: { any }, { { 0, 0, 0, 0 } } :: { any }, { { 0, 0, 0, 0 } } :: { any }, { { 0, 0, 0, 0 } } :: { any }, { { 0, 0 } } :: { any }
		table.insert(body, { 0.3, 0, 0, 0, y = 0.06 })
		table.insert(jaw, { 0.6, 0, 0, 0 })
		for i, t in BARK do
			local k = 0.8 + 0.2 * i
			table.insert(body, { t - 0.12, 7 * k, 0, 0, y = 0.1, z = 0.34 * k, e = "out" })
			table.insert(body, { t, -9 * k, 0, 0, y = -0.06, z = -0.42 * k, e = "in" })
			table.insert(neck, { t - 0.12, 24 * k, 0, 0, e = "out" })
			table.insert(neck, { t, -15 * k, 0, 0, e = "in" })
			table.insert(head, { t - 0.12, 14 * k, 0, 0 })
			table.insert(head, { t, 12, 0, (i - 2) * 9, e = "in" })
			table.insert(jaw, { t - 0.05, -4, 0, 0 })
			table.insert(jaw, { t, -46 * k, 0, 0, e = "out" })
			table.insert(jaw, { t + 0.1, -10, 0, 0 })
			table.insert(puff, { t - 0.1, -22 * k })
			table.insert(puff, { t + 0.02, -56 * k, e = "out" })
		end
		table.insert(body, { 1.46, 6, 0, 0, y = 0.5, z = 0.35, e = "out" })
		table.insert(body, { 1.62, 0, 0, 0, y = -0.1, z = 0.2, e = "in" })
		table.insert(body, { 1.9, 0, 0, 0 })
		table.insert(neck, { 1.8, 0, 0, 0 })
		table.insert(head, { 1.8, 0, 0, 0 })
		table.insert(jaw, { 1.9, 0, 0, 0 })
		table.insert(puff, { 2, 0 })
		local function hop(z: number): { any }
			return { { 0, 0, 0, 0 }, { 1.36, 0, 0, 0 }, { 1.46, 0, 0.4, z, e = "out" }, { 1.62, 0, 0, z, e = "in" }, { 1.8, 0, 0.2, z * 0.5 }, { 1.95, 0, 0, 0 } }
		end
		clip("special", {
			length = 2, hit = 0.8,
			keys = fur({ Body = body, Neck = neck, Head = head, Jaw = jaw, EarL = { { 0, 0, 0, 0 }, { 0.7, 0, 0, 0 }, { 0.82, 34, 0, 0, e = "out" }, { 1.7, 34, 0, 0 }, { 2, 0, 0, 0 } } }, puff, 0.012),
			faces = { { 0, "angry" }, { 1.7, "happy" } },
			cues = { { 0.8, "bark" }, { 1.08, "bark" }, { 1.36, "bark" } },
		}, { LegFL = hop(0.3), LegFR = hop(0.3), LegBL = hop(0.3), LegBR = hop(0.3) })
	end

	-- Flare Leap: crouches, every hair stands up and burns, one leap, one slam. A second and a half in all
	clip("ultimate", {
		length = 1.5, hit = 0.75, fade = 0.05,
		keys = fur({
			Body = { { 0, 0, 0, 0 }, { 0.14, -7, 0, 0, y = -0.8, z = 0.4, e = "out" }, { 0.32, -8, 0, 0, y = -0.95, z = 0.5 }, { 0.42, 26, 0, 0, y = 0.4, z = -0.2, e = "out" }, { 0.6, 6, 0, 0, y = 0.6 }, { 0.68, -14, 0, 0, y = 0.7 }, { 0.75, -26, 0, 0, y = -0.7, z = -0.5, e = "in" }, { 0.84, -24, 0, 0, y = -0.95, z = -0.5 }, { 1.1, -10, 0, 0, y = -0.5, z = -0.2 }, { 1.5, 0, 0, 0 } },
			Hips = { { 0, 0, 0, 0 }, { 0.3, 20, 0, 0 }, { 0.42, -22, 0, 0, e = "out" }, { 0.66, 10, 0, 0 }, { 0.75, 30, 0, 0 }, { 1.2, 0, 0, 0 } },
			Neck = { { 0, 0, 0, 0 }, { 0.3, -14, 0, 0 }, { 0.42, 14, 0, 0 }, { 0.66, 26, 0, 0 }, { 0.75, -16, 0, 0, e = "in" }, { 0.95, 24, 0, 0, e = "back" }, { 1.2, 10, 0, 0 }, { 1.5, 0, 0, 0 } },
			Head = { { 0, 0, 0, 0 }, { 0.3, 20, 0, 0 }, { 0.6, 0, 0, 0 }, { 0.75, 10, 0, 0 }, { 1.0, 8, 0, 0 }, { 1.12, 6, 0, 22 }, { 1.2, 6, 0, -22 }, { 1.28, 4, 0, 14 }, { 1.5, 0, 0, 0 } },
			Jaw = { { 0, 0, 0, 0 }, { 0.3, 0, 0, 0 }, { 0.44, -40, 0, 0, e = "out" }, { 0.72, -44, 0, 0 }, { 0.78, -8, 0, 0, e = "in" }, { 0.95, -30, 0, 0 }, { 1.5, -10, 0, 0 } },
			Tail1 = { { 0, 0, 0, 0 }, { 0.3, 40, 0, 0 }, { 0.5, 46, 0, 0 }, { 0.78, -20, 0, 0 }, { 1.2, 0, 0, 0 } },
			EarL = { { 0, 0, 0, 0 }, { 0.12, 48, 0, 0, e = "out" }, { 0.8, 48, 0, 0 }, { 1.1, 0, 0, 0 } },
		}, { { 0, 0 }, { 0.12, -20, e = "out" }, { 0.3, -72, e = "back" }, { 0.6, -60 }, { 0.78, -86, e = "out" }, { 1.0, -40 }, { 1.5, 0 } }, 0.03),
		faces = { { 0, "angry" }, { 1.05, "open" }, { 1.3, "happy" } },
		cues = { { 0.14, "flare" }, { 0.4, "whoosh" }, { 0.75, "slam" } },
	}, {
		LegFL = { { 0, 0, 0, 0 }, { 0.34, 0, 0, 0 }, { 0.48, 0, 0.5, -1.1, free = 1, e = "out" }, { 0.66, 0, 0.7, -0.9, free = 1 }, { 0.75, -0.15, 0, -0.7, free = 0, e = "in" }, { 1.1, -0.15, 0, -0.7 }, { 1.24, 0, 0.3, -0.3 }, { 1.36, 0, 0, 0 } },
		LegFR = { { 0, 0, 0, 0 }, { 0.34, 0, 0, 0 }, { 0.48, 0, 0.4, -1.0, free = 1, e = "out" }, { 0.66, 0, 0.7, -0.8, free = 1 }, { 0.75, 0.15, 0, -0.7, free = 0, e = "in" }, { 1.16, 0.15, 0, -0.7 }, { 1.3, 0, 0.3, -0.3 }, { 1.42, 0, 0, 0 } },
		LegBL = { { 0, 0, 0, 0 }, { 0.38, 0, 0, 0 }, { 0.5, 0, 0.1, 1.0, free = 1 }, { 0.66, 0, 0.6, 0, free = 1 }, { 0.78, -0.2, 0, -0.5, free = 0, e = "in" }, { 1.2, -0.2, 0, -0.5 }, { 1.38, 0, 0, 0 } },
		LegBR = { { 0, 0, 0, 0 }, { 0.38, 0, 0, 0 }, { 0.5, 0, 0.1, 0.9, free = 1 }, { 0.66, 0, 0.6, 0, free = 1 }, { 0.79, 0.2, 0, -0.5, free = 0, e = "in" }, { 1.25, 0.2, 0, -0.5 }, { 1.42, 0, 0, 0 } },
	})

	-- a heap of ash. It shakes itself, and there is a dog in it
	do
		local shake, fluff = { { 0, 0, 0, 0, y = -2.6 }, { 0.3, 0, 0, 0, y = -2.0, e = "out" } } :: { any }, { { 0, 6 }, { 0.3, 6 } } :: { any }
		for i = 0, 9 do
			local t = 0.36 + i * 0.07
			table.insert(shake, { t, 0, if i % 2 == 0 then 9 else -9, if i % 2 == 0 then 13 else -13, y = -2.0 + 2.05 * Ease.outQuad(i / 9) })
			table.insert(fluff, { t, if i % 2 == 0 then -44 else -12 })
		end
		table.insert(shake, { 1.12, -10, 0, 0, y = -0.1 })
		table.insert(shake, { 1.24, 12, 0, 0, y = 0.12, z = 0.2, e = "out" })
		table.insert(shake, { 1.32, -13, 0, 0, y = -0.15, z = -0.3, e = "in" })
		table.insert(shake, { 1.6, 0, 0, 0 })
		table.insert(fluff, { 1.2, 0 })
		table.insert(fluff, { 1.32, -60, e = "out" })
		table.insert(fluff, { 1.6, 0 })
		local tuck = { { 0, 0, 1.4, 0, free = 1 }, { 0.36, 0, 1.4, 0, free = 1 }, { 0.8, 0, 0, 0, free = 0 } }
		clip("appear", {
			length = 1.6, fade = 0,
			keys = fur({
				Body = shake, Head = { { 0, -30, 0, 0 }, { 0.4, -20, 0, 0 }, { 0.9, 0, 0, 0 }, { 1.24, 26, 0, 0, e = "out" }, { 1.32, -22, 0, 0, e = "in" }, { 1.5, 0, 0, 10 }, { 1.6, 0, 0, 0 } },
				Jaw = { { 0, 0, 0, 0 }, { 1.12, 0, 0, 0 }, { 1.24, -14, 0, 0 }, { 1.32, -40, 0, 0, e = "in" }, { 1.45, 0, 0, 0 } },
			}, fluff, 0.01),
			faces = { { 0, "blink" }, { 0.95, "open" }, { 1.15, "blink" }, { 1.42, "happy" } },
			cues = { { 0.36, "shake" }, { 1.32, "sneeze" } },
		}, { LegFL = tuck, LegFR = tuck, LegBL = tuck, LegBR = tuck })
	end
	clip("hurt", {
		length = 0.42, fade = 0.04,
		keys = fur({
			Body = { { 0, 0, 0, 0 }, { 0.08, 9, 14, 7, y = -0.35, z = 0.5, e = "out" }, { 0.42, 0, 0, 0 } }, Neck = { { 0, 0, 0, 0 }, { 0.08, -22, 24, 0, e = "out" }, { 0.42, 0, 0, 0 } },
			EarL = { { 0, 0, 0, 0 }, { 0.07, 60, 0, 0, e = "out" }, { 0.42, 0, 0, 0 } }, Tail1 = { { 0, 0, 0, 0 }, { 0.1, 60, 0, 0, e = "out" }, { 0.42, 0, 0, 0 } },
		}, { { 0, 0 }, { 0.07, -50, e = "out" }, { 0.42, 0 } }, 0.01),
		faces = { { 0, "hurt" } },
	})
	-- turns once on the spot, lies down with its nose on its paws, and lets the fire burn low
	do
		local function lie(at: number, x: number, z: number): { any }
			return { { 0, 0, 0, 0 }, { 0.2, 0, 0, 0 }, { at - 0.12, 0, 0.35, 0, free = 1 }, { at, x, 1.5, z, free = 1, e = "in" } }
		end
		clip("fall", {
			length = 1.5, hold = true, fade = 0.06,
			keys = fur({
				Body = { { 0, 0, 0, 0 }, { 0.12, 6, 0, 0, y = 0.1, e = "out" }, { 0.55, 0, 170, 6, y = -0.4 }, { 0.8, 0, 200, 0, y = -1.55, e = "in" }, { 0.88, 0, 200, 0, y = -1.4 }, { 0.98, 0, 200, 0, y = -1.56, e = "in" }, { 1.5, 0, 200, 0, y = -1.56 } },
				Neck = { { 0, 0, 0, 0 }, { 0.8, 0, 0, 0 }, { 1.15, -42, -14, 0, y = -0.2 }, { 1.5, -42, -14, 0, y = -0.2 } }, Head = { { 0, 0, 0, 0 }, { 0.8, 0, 0, 0 }, { 1.15, 34, 0, 8 }, { 1.5, 34, 0, 8 } },
				Tail1 = { { 0, 0, 0, 0 }, { 0.8, 50, 0, 0 }, { 1.2, 62, 54, 0 } }, Tail2 = { { 0, 0, 0, 0 }, { 1.2, 0, 40, 0 } }, EarL = { { 0, 0, 0, 0 }, { 0.9, 0, 0, 0 }, { 1.2, 56, 0, 20 } },
			}, { { 0, 0 }, { 0.12, -30, e = "out" }, { 0.8, 0 }, { 1.5, 8 } }, 0.01),
			faces = { { 0, "hurt" }, { 0.8, "blink" } }, cues = { { 0.82, "thud" } },
		}, { LegFL = lie(0.8, -0.06, -0.5), LegFR = lie(0.82, 0.06, -0.5), LegBL = lie(0.78, -0.2, -0.3), LegBR = lie(0.8, 0.2, -0.3) })
	end
	-- play with me: chest down, rump up, hop, and again
	do
		local paw = { { 0, 0, 0, -0.6 }, { 0.42, 0, 0, -0.6 }, { 0.55, 0, 0.8, -0.5, e = "out" }, { 0.7, 0, 0, -0.6, e = "in" }, { 0.84, 0, 0, -0.6 } }
		local back = { { 0, 0, 0, 0 }, { 0.45, 0, 0, 0 }, { 0.58, 0, 0.4, 0, e = "out" }, { 0.72, 0, 0, 0, e = "in" }, { 0.84, 0, 0, 0 } }
		clip("happy", {
			length = 0.84, loop = true,
			waves = { { "Hips", "ry", 14, 0.28 }, { "Tail1", "ry", 34, 0.28, -0.1 }, { "Tail2", "ry", 24, 0.28, -0.2 }, { "Head", "rz", 9, 0.84 }, { "Jaw", "rx", 6, 0.21 }, { "Ruff", "rx", 8, 0.21 } },
			keys = { Body = { { 0, -22, 0, 0, y = -0.35 }, { 0.42, -24, 0, 0, y = -0.45 }, { 0.56, 6, 0, 0, y = 0.6, e = "out" }, { 0.72, -22, 0, 0, y = -0.4, e = "in" }, { 0.84, -22, 0, 0, y = -0.35 } }, Neck = { { 0, 24, 0, 0 } }, Jaw = { { 0, -22, 0, 0 } } },
			faces = { { 0, "happy" } },
		}, { LegFL = paw, LegFR = paw, LegBL = back, LegBR = back })
	end

	-- ───── aura: a fire that thinks it is a dog ─────
	-- how much the fur burns right now: 0 at rest, 1 when it lifts for a blow
	local function heat(c: any): number
		local out = 0
		local now = c.clip("ultimate")
		if now then
			out = Ease.at(now, 0.08, 0.3) * (1 - Ease.at(now, 0.95, 1.4))
		end
		now = c.clip("attack")
		if now then
			out = math.max(out, 0.7 * Ease.bump(Ease.at(now, 0.05, 1.05)))
		end
		now = c.clip("special")
		if now then
			out = math.max(out, 0.8 * Ease.bump(Ease.at(now, 0.5, 1.85)))
		end
		return out
	end
	-- the torch at the end of the tail, and tongues of flame that stand up with the fur
	s:aura(function(d, t, c)
		local low = c.clip("fall")
		local burn = 1 - 0.85 * (if low then Ease.at(low, 0.5, 1.3) else 0)
		local hot = heat(c)
		local tip = c.bone("Tail4") * CFrame.new(0, 0.5, 0.45)
		local lick = 1 + 0.16 * math.sin(t * 13) + 0.1 * math.sin(t * 21)
		local size = burn * (1 + 0.8 * hot) * lick
		local up = CFrame.new(tip.Position) * CFrame.Angles(0.24 * math.sin(t * 9), 0, 0.24 * math.cos(t * 7.4))
		d:ball(up * CFrame.new(0, 0.42 * size, 0), Vector3.new(0.72, 1.3 * size, 0.72) * (0.6 + 0.4 * burn), EMBER, 0.75)
		d:ball(up * CFrame.new(0, 0.34 * size, 0), Vector3.new(0.54, 0.98 * size, 0.54) * (0.6 + 0.4 * burn), FLAME, 1)
		d:ball(up * CFrame.new(0, 0.2 * size, 0), Vector3.new(0.32, 0.6 * size, 0.32) * (0.6 + 0.4 * burn), CORE, 1)
		if hot > 0.05 then
			for i, name in ROWS do
				local base = c.bone(name)
				for k = -1, 1, if d.low then 2 else 1 do
					local h = (1.1 + 0.5 * Ease.rand(i * 3 + k + math.floor(t * 14))) * hot * (if k == 0 then 1.3 else 1)
					local at = base * CFrame.new(k * 0.5, 0.05, 0.35)
					local flame = CFrame.new(at.Position) * CFrame.Angles(0.5 + 0.16 * math.sin(t * 17 + i + k), 0, -0.3 * k)
					d:ball(flame * CFrame.new(0, h * 0.42, 0), Vector3.new(0.5, h * 1.15, 0.5) * math.min(1, hot * 1.4), EMBER, 0.9)
					d:ball(flame * CFrame.new(0, h * 0.32, 0), Vector3.new(0.32, h * 0.8, 0.32) * math.min(1, hot * 1.4), FLAME, 1)
				end
			end
		end
		d:light(tip.Position, FLAME, 10 + 8 * hot, (0.9 * burn + 1.6 * hot) * lick * c.power)
	end)
	-- sparks fall off the tail and hop once on the floor: the ones it chases
	s:aura(function(d, t, c)
		local tip: Vector3 = (c.bone("Tail4") * CFrame.new(0, 0.6, 0.5)).Position
		local floor = c.root.Position.Y + 0.08
		for i = 1, if d.low then 3 else 7 do
			local own = t * 0.8 + i / 7
			local x, k = own % 1, math.floor(own)
			local a = Ease.rand(k * 3.3 + i) * 6.28
			local r = 0.8 + 1.6 * Ease.rand(k + i * 5.1)
			local y = tip.Y + (1.4 * x - 7.2 * x * x)
			if y < floor then
				y = floor + math.abs(math.sin((x - 0.62) * 9)) * 0.5 * (1 - x)
			end
			d:ball(Vector3.new(tip.X + math.cos(a) * r * x, y, tip.Z + math.sin(a) * r * x), 0.17 * (1 - x * 0.7), CORE:Lerp(EMBER, x), c.power * math.min(1, (1 - x) * 4))
		end
	end)
	-- warm prints under the paws, and a thread of smoke from the sleepy ear
	s:aura(function(d, t, c)
		local floor = c.root.Position.Y + 0.05
		for i, name in { "LegFLb", "LegFRb", "LegBLb", "LegBRb" } do
			local foot: Vector3 = (c.bone(name) * CFrame.new(0, -1.25, if i < 3 then -0.36 else 0.18)).Position
			local down = math.clamp(1 - (foot.Y - floor - 0.12) * 3, 0, 1)
			if down > 0 and (not d.low or i % 2 == 0) then
				d:ball(CFrame.new(foot.X, floor, foot.Z), Vector3.new(0.86, 0.05, 1.0), EMBER, 0.42 * down * c.power * (0.8 + 0.2 * math.sin(t * 5 + i)))
			end
		end
		if not d.low then
			local ear: Vector3 = (c.bone("EarRb") * CFrame.new(0, 0.62, 0)).Position
			for i = 1, 4 do
				local x = (t * 0.5 + i / 4) % 1
				d:ball(ear + Vector3.new(0.16 * math.sin(t * 2 + x * 5), 1.5 * x, 0.5 * x * x), 0.12 + 0.24 * x, SMOKE, 0.55 * (1 - x), "smooth")
			end
		end
	end)
end
