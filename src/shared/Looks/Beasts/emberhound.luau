--!strict
-- Ember Hound, rank F: the gate it guarded burnt down three hundred years ago. It is still on its chain, and the fire is still in its ribs.
-- Habit: it listens for the bell of that gate, and calls back.
local Kit = require(script.Parent.Parent.Parent.Kit)
local Grim = require(script.Parent.Shared.Grim)
local Ease, Blaze = Kit.Ease, Kit.Blaze

local GLOW, EMBER = Color3.fromHex("FFB04A"), Color3.fromHex("F2541E")

return function(s: Kit.Builder)
	s:palette({ hide = "2C272C", char = "3E3439", bone = "D8CBB0", old = "9C8B72", iron = "5C4A42", glow = "FF7A22", hot = "FFC25E", void = "0B090B" })
	s:grain({ hide = "hide", char = "basalt", bone = "limestone", old = "limestone", iron = "rust" })
	s.info.side = 0.72

	s:bone("Body", "Root", { 0, 2.62, 0.15 })
	s:bone("Chest", "Body", { 0, 0.06, -0.95 })
	s:bone("Hips", "Body", { 0, 0.02, 1.0 })
	s:bone("Neck", "Chest", { 0, 0.42, -0.62 })
	s:bone("Head", "Neck", { 0, 0.66, -0.86 })
	s:bone("Jaw", "Head", { 0, -0.2, -0.24 })

	-- ───── the furnace: fire behind bare ribs ─────
	s:ball("Chest", { 0.92, 1.36, 1.7 }, { 0, -0.12, 0.08 }, "glow", { mat = "neon", shadow = false, line = false })
	s:mirror(function(side)
		for i, z in { -0.62, -0.18, 0.28, 0.72 } do
			local low = 0.86 - 0.12 * i
			s:curve("Chest", { { side * 0.1, 0.62, z + 0.12, 0.26 }, { side * 0.66, 0.12, z, 0.27 }, { side * 0.3, -low, z - 0.16, 0.17 } }, 2, "char", { long = 1.7, d = if i % 2 == 1 then 1 else 2 })
		end
		-- shoulder: one long plate of muscle
		Grim.thorn(s, "Chest", { side * 0.42, 0.78, 0.1 }, { side * 0.66, -0.62, -0.42 }, 0.74, "hide", nil, 0.62, { side, 0, 0 })
	end)
	s:ball("Chest", { 0.86, 0.66, 1.9 }, { 0, 0.62, 0.08 }, "hide")
	-- breastbone: a keel of bone
	Grim.thorn(s, "Chest", { 0, 0.3, -0.78 }, { 0, -1.12, -0.42 }, 0.5, "bone", nil, 0.6, { 0, 0, -1 })
	-- the waist is only a spine
	s:ball("Body", { 0.66, 0.62, 1.5 }, { 0, 0.32, 0.12 }, "hide")
	s:ball("Body", { 0.46, 0.46, 1.4 }, { 0, 0.02, 0.1 }, "glow", { mat = "neon", shadow = false, line = false })
	s:mirror(function(side)
		Grim.thorn(s, "Body", { side * 0.12, 0.3, -0.18 }, { side * 0.44, -0.34, -0.34 }, 0.22, "char", { d = 2 })
		Grim.thorn(s, "Body", { side * 0.12, 0.3, 0.28 }, { side * 0.38, -0.26, 0.14 }, 0.2, "char", { d = 2 })
	end)
	s:ball("Hips", { 0.94, 0.98, 1.34 }, { 0, 0.12, 0 }, "hide")

	-- ───── mane: burnt quills. They stand up when it bites, and what is under them burns ─────
	local function quills(name: string, parent: string, at: { number }, tilt: number, long: number, wide: number, thick: number)
		s:bone(name, parent, at, { tilt, 0, 0 })
		Grim.thorn(s, name, { 0, 0, -0.1 }, { 0, long * 0.42, long }, thick, "hide", nil, 0.5)
		Grim.thorn(s, name, { 0, -0.03, 0 }, { 0, long * 0.2, long * 0.66 }, thick * 0.6, "glow", { mat = "neon", shadow = false, line = false, d = 2 })
		s:mirror(function(side)
			Grim.thorn(s, name, { side * 0.2 * wide, -0.06, -0.08 }, { side * 0.62 * wide, long * 0.24, long * 0.86 }, thick * 0.84, "char", nil, 0.5, { side, 0.6, 0 })
		end)
	end
	quills("Ruff", "Neck", { 0, 0.62, -0.28 }, -4, 1.45, 1.15, 0.52)
	quills("Back1", "Chest", { 0, 0.82, -0.3 }, -8, 1.4, 1.1, 0.5)
	quills("Back2", "Chest", { 0, 0.86, 0.56 }, -14, 1.2, 0.9, 0.44)
	quills("Back3", "Hips", { 0, 0.52, -0.42 }, -18, 1.05, 0.8, 0.4)

	-- ───── neck, collar and what is left of the chain ─────
	s:curve("Neck", { { 0, -0.24, 0.22, 0.98 }, { 0, 0.2, -0.32, 0.76 }, { 0, 0.62, -0.78, 0.62 } }, 3, "hide", { long = 1.7 })
	s:cyl("Neck", 1.12, 0.3, { 0, 0.06, -0.14 }, "iron", { rot = { -50, 0, 0 } })
	for i = 0, 5 do
		local a = i / 6 * 2 * math.pi + 0.52
		local spot = CFrame.new(0, 0.06, -0.14) * CFrame.fromEulerAnglesYXZ(math.rad(-50), 0, 0) * CFrame.Angles(0, a, 0)
		local p, q = (spot * CFrame.new(0, 0, -0.5)).Position, (spot * CFrame.new(0, 0, -0.9)).Position
		Grim.thorn(s, "Neck", { p.X, p.Y, p.Z }, { q.X, q.Y, q.Z }, 0.2, "iron", { d = 2 })
	end
	local links = s:chain("Link", "Neck", 3, { 0, -0.42, -0.56 }, { 0, -0.34, 0 }) -- it ends in front of the chest, not between the legs
	for i, name in links do
		s:ball(name, { if i % 2 == 0 then 0.1 else 0.26, 0.44, if i % 2 == 0 then 0.26 else 0.1 }, { 0, -0.14, 0 }, "iron", { d = 1 })
	end
	s:sway(links, { stiff = 46, damp = 3.4, lift = 26, wind = 7, hang = 1 })

	-- ───── head: a skull that will not let go of its eyes ─────
	s:ball("Head", { 0.8, 0.76, 1.0 }, { 0, 0.1, 0.02 }, "hide")
	s:ball("Head", { 0.5, 0.42, 1.62 }, { 0, 0.04, -0.86 }, "bone")
	s:ball("Head", { 0.62, 0.34, 0.9 }, { 0, 0.3, -0.34 }, "bone")
	s:ball("Head", { 0.3, 0.16, 0.36 }, { 0, 0.12, -1.6 }, "void")
	s:mirror(function(side, L)
		-- brow, cheek, socket and the eye far inside it
		Grim.thorn(s, "Head", { side * 0.12, 0.3, -0.92 }, { side * 0.5, 0.56, -0.02 }, 0.26, "bone", nil, 0.6)
		Grim.thorn(s, "Head", { side * 0.3, -0.04, -0.9 }, { side * 0.5, -0.3, 0.2 }, 0.24, "old", nil, 0.7)
		s:ball("Head", { 0.2, 0.3, 0.5 }, { side * 0.31, 0.16, -0.46 }, "void", { rot = { 12, side * -14, 0 } })
		s:ball("Head", { 0.12, 0.13, 0.26 }, { side * 0.4, 0.16, -0.52 }, "hot", { mat = "neon", shadow = false, line = false, rot = { 14, side * -20, 0 } })
		-- teeth
		Grim.thorn(s, "Head", { side * 0.16, -0.1, -1.46 }, { side * 0.2, -0.62, -1.42 }, 0.15, "bone")
		Grim.thorn(s, "Head", { side * 0.2, -0.1, -1.14 }, { side * 0.24, -0.4, -1.12 }, 0.13, "bone", { d = 2 })
		Grim.thorn(s, "Head", { side * 0.23, -0.1, -0.86 }, { side * 0.27, -0.36, -0.84 }, 0.13, "bone", { d = 3 })
		-- ears torn to blades, and horns that grew where the gate fell on it
		s:bone("Ear" .. L, "Head", { side * 0.32, 0.42, 0.16 })
		Grim.blade(s, "Ear" .. L, { 0, -0.06, 0 }, { side * 0.36, 0.62, 0.72 }, 0.42, 0.1, "hide", nil, { side, 0.2, -0.4 })
		s:curve("Head", { { side * 0.24, 0.42, -0.08, 0.3 }, { side * 0.5, 0.86, 0.24, 0.22 }, { side * 0.56, 1.02, 0.86, 0.14 }, { side * 0.42, 1.34, 1.36, 0.05 } }, 4, { "char", "char", "old", "bone" }, { long = 1.7 })
		s:sway({ "Ear" .. L }, { stiff = 130, damp = 8, lift = 14, wind = 3 })
	end)
	-- jaw: open to the throat, and the throat is lit
	s:ball("Jaw", { 0.42, 0.2, 1.3 }, { 0, -0.12, -0.62 }, "old")
	s:ball("Jaw", { 0.3, 0.16, 0.96 }, { 0, 0.0, -0.5 }, "glow", { mat = "neon", shadow = false, line = false, d = 2 })
	s:mirror(function(side)
		Grim.thorn(s, "Jaw", { side * 0.14, -0.06, -1.14 }, { side * 0.17, 0.4, -1.2 }, 0.13, "bone")
		Grim.thorn(s, "Jaw", { side * 0.17, -0.06, -0.8 }, { side * 0.2, 0.22, -0.82 }, 0.12, "bone", { d = 3 })
	end)

	-- ───── tail: a fuse ─────
	local tail = s:chain("Tail", "Hips", 5, { 0, 0.3, 0.56 }, { 0, -0.02, 0.5 }, { 0, 0, 0 })
	for i, name in tail do
		local w = 0.34 - 0.045 * i
		s:ball(name, { w, w, 0.72 }, { 0, 0, 0.24 }, if i == 5 then "glow" else "hide", { mat = if i == 5 then "neon" else nil })
		if i < 5 then
			Grim.thorn(s, name, { 0, 0.04, 0.1 }, { 0, 0.36 - 0.04 * i, 0.44 }, 0.15, "char", { d = 2 })
		end
	end
	s:sway(tail, { stiff = 80, damp = 6, lift = 16, wind = 4 })

	-- ───── legs: long, dry and quick ─────
	local legs = {} :: { [string]: any }
	s:mirror(function(side, L)
		local f = "LegF" .. L
		s:bone(f, "Chest", { side * 0.52, -0.42, -0.3 })
		s:curve(f, { { 0, 0.16, 0.02, 0.56 }, { side * 0.04, -0.34, 0.2, 0.4 }, { side * 0.02, -0.92, 0.36, 0.26 } }, 2, "hide", { long = 1.5 })
		Grim.thorn(s, f, { side * 0.02, -0.84, 0.34 }, { side * 0.06, -0.5, 0.92 }, 0.18, "bone", { d = 2 })
		s:bone(f .. "b", f, { side * 0.02, -0.92, 0.36 })
		s:curve(f .. "b", { { 0, 0.04, 0, 0.27 }, { 0, -0.56, -0.18, 0.2 }, { 0, -1.12, -0.24, 0.2 } }, 2, "char", { long = 1.4 })
		s:ball(f .. "b", { 0.4, 0.26, 0.62 }, { 0, -1.2, -0.42 }, "hide")
		for k = -1, 1 do
			Grim.thorn(s, f .. "b", { 0.13 * k, -1.16, -0.62 }, { 0.17 * k, -1.32, -0.98 }, 0.12, "bone", { d = if k == 0 then 1 else 2 })
		end
		legs[f] = { low = f .. "b", foot = { 0, -1.32, -0.36 } }
		local b = "LegB" .. L
		s:bone(b, "Hips", { side * 0.38, -0.02, 0.1 })
		Grim.thorn(s, b, { side * 0.02, 0.36, 0.14 }, { side * 0.14, -0.86, -0.3 }, 0.92, "hide", nil, 0.5, { side, 0, 0 })
		s:bone(b .. "b", b, { side * 0.12, -0.84, -0.3 })
		s:curve(b .. "b", { { 0, 0.06, 0, 0.34 }, { 0, -0.36, 0.42, 0.24 }, { 0, -0.62, 0.62, 0.2 }, { 0, -1.06, 0.44, 0.17 }, { 0, -1.5, 0.3, 0.2 } }, 3, "char", { long = 1.5 })
		Grim.thorn(s, b .. "b", { 0, -0.6, 0.58 }, { 0, -0.36, 1.06 }, 0.17, "bone", { d = 2 })
		s:ball(b .. "b", { 0.38, 0.26, 0.6 }, { 0, -1.62, 0.12 }, "hide")
		for k = -1, 1, 2 do
			Grim.thorn(s, b .. "b", { 0.12 * k, -1.58, -0.08 }, { 0.15 * k, -1.74, -0.42 }, 0.12, "bone", { d = 2 })
		end
		legs[b] = { low = b .. "b", foot = { 0, -1.74, 0.16 } }
	end)

	s:trail("Tail5", { 0, 0, 0.2 }, { 0, 0.2, 0.8 }, "glow")
	s:trail("Head", { 0, 0.1, -1.3 }, { 0, -0.5, -1.3 }, "glow")
	s:socket("Mouth", "Head", { 0, -0.2, -1.6 })
	s:socket("ClawL", "LegFLb", { 0, -1.2, -0.7 })
	s:socket("ClawR", "LegFRb", { 0, -1.2, -0.7 })
	s:socket("PawL", "LegFLb", { 0, -1.2, -0.4 })
	s:socket("PawR", "LegFRb", { 0, -1.2, -0.4 })
	s:socket("Tail", "Tail5", { 0, 0, 0.6 })
	s:socket("Crown", "Head", { 0, 1, 0.4 })

	-- ───── animation ─────
	local ROWS = { "Ruff", "Back1", "Back2", "Back3" }
	local clip = Grim.hunt(s, legs, { big = 1, low = 14, tail = 5, tall = 2.6, mane = ROWS, howl = 44 })
	-- the same keys for every row of quills, a moment later toward the tail
	local function bristle(keys: { [string]: any }, list: { { [any]: any } }): { [string]: any }
		for i, name in ROWS do
			local out = {}
			for k, key in list do
				out[k] = { math.max(0, key[1] + (if k > 1 and k < #list then (i - 1) * 0.022 else 0)), key[2], 0, 0, e = key.e }
			end
			keys[name] = out
		end
		return keys
	end

	-- Cinder Bite: one leap at the throat, one snap, and it tears
	clip("attack", {
		length = 1.15, hit = 0.55,
		keys = bristle({
			Body = { { 0, 0, 0, 0 }, { 0.16, -5, 0, 0, y = -0.6, z = 0.4, e = "out" }, { 0.36, 24, 0, 0, y = 1.0, z = 0, e = "out" }, { 0.44, 20, 0, 0, y = 1.15 }, { 0.55, -20, 0, 0, y = 0.15, z = -0.9, e = "in" }, { 0.62, -22, 0, 0, y = 0, z = -0.95 }, { 0.85, -8, 0, 0, y = -0.1, z = -0.4 }, { 1.15, 0, 0, 0 } },
			Neck = { { 0, -14, 0, 0 }, { 0.16, -26, 0, 0 }, { 0.42, 26, 0, 0 }, { 0.55, -34, 0, 0, e = "in" }, { 0.62, -34, 0, 0 }, { 0.69, -26, 30, 0 }, { 0.77, -26, -30, 0 }, { 0.85, -22, 20, 0 }, { 1.1, -14, 0, 0 } },
			Head = { { 0, 10, 0, 0 }, { 0.42, 16, 0, 0 }, { 0.55, 0, 0, 0, e = "in" }, { 0.69, 4, 0, 28 }, { 0.77, 4, 0, -28 }, { 0.85, 4, 0, 18 }, { 1.1, 10, 0, 0 } },
			Jaw = { { 0, 0, 0, 0 }, { 0.3, -24, 0, 0 }, { 0.44, -58, 0, 0, e = "out" }, { 0.52, -58, 0, 0 }, { 0.56, 0, 0, 0, e = "in" }, { 1.15, 0, 0, 0 } },
			Hips = { { 0, 0, 0, 0 }, { 0.16, 12, 0, 0 }, { 0.4, -24, 0, 0 }, { 0.55, 14, 0, 0 }, { 1.0, 0, 0, 0 } },
		}, { { 0, 0 }, { 0.16, 22, e = "back" }, { 0.44, 34 }, { 0.56, 48, e = "out" }, { 0.85, 12 }, { 1.15, 0 } }),
		faces = { { 0, "angry" } }, cues = { { 0.18, "step" }, { 0.55, "snap" } },
	}, {
		LegFL = { { 0, 0, 0, 0 }, { 0.18, 0, 0, 0 }, { 0.36, -0.1, 0.7, -0.8, free = 1, e = "out" }, { 0.46, -0.1, 0.8, -0.95, free = 1 }, { 0.6, 0, 0, -1.0, free = 0, e = "in" }, { 0.88, 0, 0, -1.0 }, { 1.0, 0, 0.3, -0.4 }, { 1.12, 0, 0, 0 } },
		LegFR = { { 0, 0, 0, 0 }, { 0.18, 0, 0, 0 }, { 0.36, 0.1, 0.55, -0.6, free = 1, e = "out" }, { 0.46, 0.1, 0.7, -0.7, free = 1 }, { 0.62, 0, 0, -0.85, free = 0, e = "in" }, { 0.92, 0, 0, -0.85 }, { 1.03, 0, 0.3, -0.4 }, { 1.14, 0, 0, 0 } },
		LegBL = { { 0, 0, 0, 0 }, { 0.24, 0, 0, 0 }, { 0.36, 0, 0, 0.7, free = 1 }, { 0.48, 0, 0.3, 0.6, free = 1 }, { 0.66, 0, 0, -0.3, free = 0, e = "in" }, { 0.95, 0, 0, -0.3 }, { 1.1, 0, 0, 0 } },
		LegBR = { { 0, 0, 0, 0 }, { 0.24, 0, 0, 0 }, { 0.38, 0, 0, 0.6, free = 1 }, { 0.48, 0, 0.3, 0.5, free = 1 }, { 0.68, 0, 0, -0.3, free = 0, e = "in" }, { 0.98, 0, 0, -0.3 }, { 1.12, 0, 0, 0 } },
	})

	-- Three Barks: every bark throws it back on its paws. The last one is a roar
	do
		local BARK = { 0.8, 1.08, 1.36 }
		local body, neck, head, jaw, puff = { { 0, 0, 0, 0 } } :: { any }, { { 0, -14, 0, 0 } } :: { any }, { { 0, 10, 0, 0 } } :: { any }, { { 0, 0, 0, 0 } } :: { any }, { { 0, 0 } } :: { any }
		table.insert(body, { 0.34, -4, 0, 0, y = -0.3, z = 0.2, e = "out" })
		table.insert(jaw, { 0.6, -4, 0, 0 })
		for i, t in BARK do
			local k = 0.8 + 0.2 * i
			table.insert(body, { t - 0.12, 8 * k, 0, 0, y = -0.1, z = 0.38 * k, e = "out" })
			table.insert(body, { t, -10 * k, 0, 0, y = -0.16, z = -0.46 * k, e = "in" })
			table.insert(neck, { t - 0.12, 16 * k, 0, 0, e = "out" })
			table.insert(neck, { t, -24 * k, 0, 0, e = "in" })
			table.insert(head, { t - 0.12, 14 * k, 0, 0 })
			table.insert(head, { t, 20, 0, (i - 2) * 8, e = "in" })
			table.insert(jaw, { t - 0.05, -6, 0, 0 })
			table.insert(jaw, { t, -48 * k, 0, 0, e = "out" })
			table.insert(jaw, { t + 0.1, if i == 3 then -46 else -14, 0, 0 })
			table.insert(puff, { t - 0.1, 10 * k })
			table.insert(puff, { t + 0.02, 44 * k, e = "out" })
		end
		table.insert(body, { 1.66, -11, 0, 0, y = -0.2, z = -0.4 })
		table.insert(body, { 2, 0, 0, 0 })
		table.insert(neck, { 1.66, -20, 0, 0 })
		table.insert(neck, { 2, -14, 0, 0 })
		table.insert(head, { 1.66, 18, 0, 6 })
		table.insert(head, { 2, 10, 0, 0 })
		table.insert(jaw, { 1.66, -46, 0, 0 })
		table.insert(jaw, { 1.8, 0, 0, 0, e = "in" })
		table.insert(puff, { 2, 0 })
		clip("special", {
			length = 2, hit = 0.8,
			keys = bristle({ Body = body, Neck = neck, Head = head, Jaw = jaw }, puff),
			faces = { { 0, "angry" } }, cues = { { 0.8, "bark" }, { 1.08, "bark" }, { 1.36, "bark" } },
		})
	end

	-- Gatefall: crouches, every quill stands up and burns, one leap, and it lands like the gate that fell on it
	clip("ultimate", {
		length = 1.5, hit = 0.75, fade = 0.05,
		keys = bristle({
			Body = { { 0, 0, 0, 0 }, { 0.14, -7, 0, 0, y = -0.95, z = 0.4, e = "out" }, { 0.32, -8, 0, 0, y = -1.1, z = 0.5 }, { 0.42, 28, 0, 0, y = 0.4, z = -0.2, e = "out" }, { 0.6, 8, 0, 0, y = 0.7 }, { 0.68, -14, 0, 0, y = 0.8 }, { 0.75, -28, 0, 0, y = -0.75, z = -0.5, e = "in" }, { 0.84, -26, 0, 0, y = -1.0, z = -0.5 }, { 1.1, -10, 0, 0, y = -0.5, z = -0.2 }, { 1.5, 0, 0, 0 } },
			Hips = { { 0, 0, 0, 0 }, { 0.3, 20, 0, 0 }, { 0.42, -22, 0, 0, e = "out" }, { 0.66, 10, 0, 0 }, { 0.75, 30, 0, 0 }, { 1.2, 0, 0, 0 } },
			Neck = { { 0, -14, 0, 0 }, { 0.3, -28, 0, 0 }, { 0.42, 6, 0, 0 }, { 0.66, 22, 0, 0 }, { 0.75, -26, 0, 0, e = "in" }, { 0.95, 26, 0, 0, e = "back" }, { 1.24, 22, 0, 0 }, { 1.5, -14, 0, 0 } },
			Head = { { 0, 10, 0, 0 }, { 0.3, 26, 0, 0 }, { 0.6, 4, 0, 0 }, { 0.75, 14, 0, 0 }, { 0.98, 16, 0, 0 }, { 1.24, 14, 0, 0 }, { 1.5, 10, 0, 0 } },
			Jaw = { { 0, 0, 0, 0 }, { 0.3, -6, 0, 0 }, { 0.44, -44, 0, 0, e = "out" }, { 0.72, -48, 0, 0 }, { 0.78, -8, 0, 0, e = "in" }, { 0.96, -52, 0, 0, e = "out" }, { 1.26, -46, 0, 0 }, { 1.4, 0, 0, 0, e = "in" }, { 1.5, 0, 0, 0 } },
			Tail1 = { { 0, 0, 0, 0 }, { 0.3, 30, 0, 0 }, { 0.5, 36, 0, 0 }, { 0.78, -20, 0, 0 }, { 1.2, 0, 0, 0 } },
		}, { { 0, 0 }, { 0.12, 16, e = "out" }, { 0.3, 52, e = "back" }, { 0.6, 40 }, { 0.78, 62, e = "out" }, { 1.0, 40 }, { 1.5, 0 } }),
		faces = { { 0, "angry" } }, cues = { { 0.14, "flare" }, { 0.4, "whoosh" }, { 0.75, "slam" }, { 0.96, "growl" } },
	}, {
		LegFL = { { 0, 0, 0, 0 }, { 0.34, 0, 0, 0 }, { 0.48, 0, 0.5, -1.2, free = 1, e = "out" }, { 0.66, 0, 0.7, -1.0, free = 1 }, { 0.75, -0.2, 0, -0.8, free = 0, e = "in" }, { 1.1, -0.2, 0, -0.8 }, { 1.24, 0, 0.3, -0.3 }, { 1.36, 0, 0, 0 } },
		LegFR = { { 0, 0, 0, 0 }, { 0.34, 0, 0, 0 }, { 0.48, 0, 0.4, -1.1, free = 1, e = "out" }, { 0.66, 0, 0.7, -0.9, free = 1 }, { 0.75, 0.2, 0, -0.8, free = 0, e = "in" }, { 1.16, 0.2, 0, -0.8 }, { 1.3, 0, 0.3, -0.3 }, { 1.42, 0, 0, 0 } },
		LegBL = { { 0, 0, 0, 0 }, { 0.38, 0, 0, 0 }, { 0.5, 0, 0.1, 1.0, free = 1 }, { 0.66, 0, 0.6, 0, free = 1 }, { 0.78, -0.2, 0, -0.5, free = 0, e = "in" }, { 1.2, -0.2, 0, -0.5 }, { 1.38, 0, 0, 0 } },
		LegBR = { { 0, 0, 0, 0 }, { 0.38, 0, 0, 0 }, { 0.5, 0, 0.1, 0.9, free = 1 }, { 0.66, 0, 0.6, 0, free = 1 }, { 0.79, 0.2, 0, -0.5, free = 0, e = "in" }, { 1.25, 0.2, 0, -0.5 }, { 1.42, 0, 0, 0 } },
	})

	-- the stone cracks, and it climbs out of its own fire
	do
		local claw = { { 0, 0, 1.0, 0, free = 1 }, { 0.3, 0, 1.0, -0.4, free = 1 }, { 0.46, 0, 0, -0.7, free = 0, e = "in" }, { 0.86, 0, 0, -0.7 }, { 1.02, 0, 0.4, -0.3 }, { 1.14, 0, 0, 0, e = "in" } }
		local back = { { 0, 0, 1.4, 0, free = 1 }, { 0.62, 0, 1.4, 0, free = 1 }, { 0.86, 0, 0.6, 0.1, free = 1 }, { 1.0, 0, 0, 0, free = 0, e = "in" } }
		clip("appear", {
			length = 1.6, fade = 0,
			keys = bristle({
				Body = { { 0, 30, 0, 0, y = -4.2 }, { 0.28, 30, 0, 0, y = -3.4, e = "out" }, { 0.46, 26, 0, 0, y = -2.2, e = "out" }, { 0.62, 20, 0, 5, y = -1.7 }, { 0.92, 8, 0, 0, y = 0.35, e = "out" }, { 1.06, -9, 0, 0, y = -0.3, z = -0.2, e = "in" }, { 1.6, 0, 0, 0 } },
				Neck = { { 0, 10, 0, 0 }, { 0.6, 12, 0, 0 }, { 0.92, 24, 0, 0 }, { 1.08, -24, 0, 0, e = "in" }, { 1.36, -20, 0, 0 }, { 1.6, -14, 0, 0 } },
				Head = { { 0, 0, 0, 0 }, { 0.92, 12, 0, 0 }, { 1.08, 16, 0, 0, e = "in" }, { 1.6, 10, 0, 0 } },
				Jaw = { { 0, 0, 0, 0 }, { 0.92, -10, 0, 0 }, { 1.08, -52, 0, 0, e = "out" }, { 1.36, -46, 0, 0 }, { 1.48, 0, 0, 0, e = "in" }, { 1.6, 0, 0, 0 } },
			}, { { 0, -10 }, { 0.6, -10 }, { 1.08, 50, e = "out" }, { 1.6, 0 } }),
			faces = { { 0, "angry" } }, cues = { { 0.1, "flare" }, { 0.46, "step" }, { 1.06, "growl" } },
		}, { LegFL = claw, LegFR = claw, LegBL = back, LegBR = back })
	end

	-- ───── aura: the furnace breathes ─────
	local function heat(c: any): number
		return math.max(Grim.when(c, "ultimate", 0.08, 0.3, 1.0, 1.45), 0.75 * Grim.when(c, "attack", 0.1, 0.4, 0.7, 1.1), 0.85 * Grim.when(c, "special", 0.5, 0.8, 1.6, 1.95), Grim.when(c, "appear", 0, 0.2, 1.0, 1.55))
	end
	s:aura(function(d, t, c)
		local low = c.clip("fall")
		local alive = 1 - (if low then Ease.at(low, 0.7, 1.5) else 0)
		local hot = heat(c)
		local breath = 0.5 + 0.5 * math.sin(t * 1.96)
		local power = c.power * alive
		-- the fuse at the end of the tail
		local tip: Vector3 = c.socket("Tail").Position
		Blaze.fire(d, tip, t, { wide = 0.4, high = 1.1 + 0.9 * hot, on = power, tongues = 2, smoke = 0.35, embers = 0.7, seed = 3, light = 0 })
		-- fire looks out between the ribs, and climbs the quills when it is angry
		local chest = c.bone("Chest")
		local n = if d.low then 2 else 4
		for i = 1, n do
			local own = t * 1.5 + i / n
			local x, k = own % 1, math.floor(own)
			local side = if (i + k) % 2 == 0 then 1 else -1
			local foot = (chest * CFrame.new(side * 0.5, -0.1, -0.6 + 1.4 * Ease.rand(k * 3.1 + i))).Position
			local out = chest:VectorToWorldSpace(Vector3.new(side * 0.5, 1, 0.5))
			Blaze.tongue(d, foot, out, (0.7 + 0.35 * breath + 0.7 * hot) * power, x, t, i + k, Blaze.fireTone, true)
		end
		if hot > 0.06 then
			for i, name in ROWS do
				local base = c.bone(name)
				local up = base:VectorToWorldSpace(Vector3.new(0, 0.7, 0.75))
				for k = 1, if d.low then 1 else 2 do
					local own = t * 2.1 + i * 0.37 + k * 0.5
					Blaze.tongue(d, (base * CFrame.new((k - 1.5) * 0.4, 0, 0.2)).Position, up, 2.4 * hot * power, own % 1, t, i * 3 + k + math.floor(own), Blaze.fireTone, k == 2)
				end
			end
		end
		d:emit("soot", chest * CFrame.new(0, 0.9, 0.6), Vector3.new(0.7, 0.2, 1.4), 0.3, 0.35 * power)
		d:light(chest.Position, GLOW, 9 + 7 * hot, (0.7 + 0.25 * breath + 1.3 * hot) * power)
	end)
	-- glowing prints, and drops of fire from the jaw
	s:aura(function(d, t, c)
		local floor = c.root.Position.Y + 0.05
		for i, name in { "LegFLb", "LegFRb", "LegBLb", "LegBRb" } do
			local foot: Vector3 = (c.bone(name) * CFrame.new(0, if i < 3 then -1.3 else -1.7, if i < 3 then -0.4 else 0.1)).Position
			local down = math.clamp(1 - (foot.Y - floor - 0.12) * 3, 0, 1)
			if down > 0 and (not d.low or i % 2 == 0) then
				d:ball(CFrame.new(foot.X, floor, foot.Z), Vector3.new(0.7, 0.04, 0.86), EMBER, 0.36 * down * c.power * (0.8 + 0.2 * math.sin(t * 5 + i)))
			end
		end
		if not d.low then
			local from: Vector3 = (c.bone("Jaw") * CFrame.new(0, -0.1, -1.1)).Position
			for i = 1, 2 do
				local x = (t * 0.7 + i / 2) % 1
				local y = from.Y - 6 * x * x
				if y > floor then
					d:ball(CFrame.new(from.X, y, from.Z), Vector3.new(0.09, 0.09 + 0.24 * x, 0.09), GLOW, c.power)
				end
			end
		end
	end)
	-- it comes out of a crack in the floor
	s:aura(function(d, t, c)
		local now = c.clip("appear")
		if now then
			local on = Ease.at(now, 0, 0.16) * (1 - Ease.at(now, 1.1, 1.6))
			Blaze.veins(d, c.root.Position + Vector3.new(0, 0.06, 0), 4.4, 1.2 * Ease.outCubic(Ease.at(now, 0, 0.4)), { heat = on, fire = 0.8 * on, seed = 5 } :: any)
		end
	end)
end
