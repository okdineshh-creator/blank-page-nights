--!strict
-- Gatewarden, rank S: it stood at the wall for a thousand years and counted everyone who went through. Then it got up.
-- Habit: it knocks. The ring in its jaws swings, and the storm behind its bars answers.
local Kit = require(script.Parent.Parent.Parent.Kit)
local Grim = require(script.Parent.Shared.Grim)
local Ease, Legs = Kit.Ease, Kit.Legs

local STORM, GLOW, PALE, DEEP = Color3.fromHex("9B6BFF"), Color3.fromHex("B894FF"), Color3.fromHex("EFE6FF"), Color3.fromHex("3A1E8A")
local UP = Vector3.new(0, 1, 0)

return function(s: Kit.Builder)
	s:palette({
		stone = "4A4C56", light = "636570", dark = "35373F", iron = "2B2C34", bronze = "9A7A44", wood = "4A342C", board = "5A4034", moss = "44503C",
		storm = "8A55FF", glow = "B894FF", hot = "F4EEFF", void = "0A0812", rag = "3A2C4E", hem = "2A2038", steel = "6B6F7E",
	})
	s:grain({ stone = "granite", light = "limestone", dark = "basalt", iron = "metal", bronze = "metal", wood = "wood", board = "wood", moss = "mud", rag = "weave", hem = "weave", steel = "metal" })
	s.info.side = 0.62
	local N: any = { mat = "neon", shadow = false, line = false }
	local N2: any = { mat = "neon", shadow = false, line = false, d = 2 }

	s:bone("Body", "Root", { 0, 4.7, 0.1 })
	s:bone("Chest", "Body", { 0, 1.3, 0 })
	s:bone("Head", "Chest", { 0, 3.35, -0.9 })
	s:bone("Jaw", "Head", { 0, -0.34, -0.4 })

	-- ───── the gatehouse it wears for a chest ─────
	s:box("Chest", { 3.3, 3.5, 0.8 }, { 0, 1.6, 0.85 }, "dark")
	s:box("Chest", { 2.2, 2.9, 0.3 }, { 0, 1.35, 0.34 }, "void", { line = false })
	s:ball("Chest", { 1.9, 2.4, 0.7 }, { 0, 1.35, 0.02 }, "storm", N)
	s:ball("Chest", { 1.0, 1.5, 0.5 }, { 0, 1.3, -0.24 }, "hot", N2)
	s:mirror(function(side)
		s:box("Chest", { 1.15, 3.2, 2.3 }, { side * 1.62, 1.55, 0 }, "stone", { rot = { 0, 0, side * -6 } })
		for i = 0, 2 do
			s:box("Chest", { 1.02 - 0.06 * i, 0.82, 0.4 }, { side * (1.5 + 0.1 * i), 0.4 + 0.96 * i, -1.1 }, if i == 1 then "light" else "stone", { rot = { 0, side * -5, side * -6 }, d = if i == 1 then 1 else 2 })
		end
		s:box("Chest", { 0.9, 0.7, 2.5 }, { side * 1.66, 3.1, 0 }, "light", { rot = { 0, 0, side * -10 } })
		-- the crack that lets a little of it out
		Grim.blade(s, "Chest", { side * 1.9, 2.3, -1.34 }, { side * 1.5, 1.2, -1.36 }, 0.16, 0.06, "glow", N)
		Grim.blade(s, "Chest", { side * 1.62, 1.5, -1.36 }, { side * 1.96, 0.5, -1.32 }, 0.13, 0.06, "glow", N2)
	end)
	-- arch, keystone, bars
	for i = -3, 3 do
		local a = math.rad(i * 27)
		if i ~= 0 then
			s:box("Chest", { 0.56, 0.62, 0.7 }, { math.sin(a) * 1.28, 1.95 + math.cos(a) * 1.12, -0.96 }, if i % 2 == 0 then "stone" else "light", { rot = { 0, 0, -i * 27 }, d = if math.abs(i) == 2 then 2 else 1 })
		end
	end
	s:wedge("Chest", { 0.9, 0.9, 0.66 }, { 0, 3.2, -1.1 }, "light", { rot = { 0, 180, 180 } })
	for i = -2, 2 do
		local high = 2.7 - 0.24 * math.abs(i)
		s:box("Chest", { 0.15, high, 0.17 }, { i * 0.42, 0.05 + high / 2, -0.78 }, "iron")
		Grim.thorn(s, "Chest", { i * 0.42, 0.2, -0.78 }, { i * 0.42, -0.42, -0.86 }, 0.24, "iron", { d = 2 })
	end
	s:box("Chest", { 2.2, 0.15, 0.2 }, { 0, 0.72, -0.84 }, "iron")
	s:box("Chest", { 2.2, 0.15, 0.2 }, { 0, 1.62, -0.84 }, "iron")
	-- waist: slabs that grind when it turns
	s:box("Body", { 2.7, 0.7, 1.9 }, { 0, 0.92, 0 }, "dark")
	s:box("Body", { 2.3, 0.7, 1.6 }, { 0, 0.3, 0 }, "stone")
	s:box("Body", { 2.9, 0.62, 2.0 }, { 0, -0.32, 0 }, "iron")
	s:ball("Body", { 0.9, 0.9, 0.3 }, { 0, -0.3, -1.02 }, "bronze")
	s:box("Body", { 0.16, 0.42, 0.1 }, { 0, -0.36, -1.18 }, "glow", N)
	s:ball("Body", { 0.3, 0.3, 0.12 }, { 0, -0.16, -1.18 }, "glow", N)

	-- ───── shoulders like gate towers. One of them has lost a siege ─────
	s:mirror(function(side, L)
		local whole = side > 0
		local x, y, lean = side * 2.75, if whole then 3.6 else 3.2, side * -9
		local tall = if whole then 2.9 else 2.0
		local cf = CFrame.new(x, y, 0.1) * CFrame.Angles(0, 0, math.rad(lean))
		local function put(size: any, at: Vector3, color: string, turn: number?, o: any?)
			local p = cf * at
			local opts: any = { rot = { 0, turn or 0, lean } }
			for k, v in o or {} do
				opts[k] = v
			end
			s:box("Chest", size, { p.X, p.Y, p.Z }, color, opts)
		end
		put({ 1.95, tall, 1.95 }, Vector3.new(0, 0, 0), "stone")
		put({ 2.15, 0.4, 2.15 }, Vector3.new(0, -tall / 2, 0), "light")
		put({ 0.24, 1.2, 0.14 }, Vector3.new(0, 0.1, -0.98), "glow", 0, N)
		put({ 0.62, 0.3, 0.24 }, Vector3.new(0, -0.62, -1.0), "light", 0, { d = 2 })
		put({ 0.7, 0.44, 0.2 }, Vector3.new(-0.5 * side, 0.9, -0.96), "dark", 0, { d = 3 })
		put({ 0.5, 0.36, 0.2 }, Vector3.new(0.6 * side, -0.2, -0.96), "dark", 0, { d = 3 })
		if whole then
			put({ 2.4, 0.42, 2.4 }, Vector3.new(0, tall / 2 + 0.16, 0), "light")
			for i = 0, 3 do
				local a = math.rad(45 + 90 * i)
				put({ 0.7, 0.8, 0.7 }, Vector3.new(math.sin(a) * 1.22, tall / 2 + 0.72, math.cos(a) * 1.22), "stone", 0, nil)
			end
			for i = 0, 1 do
				put({ 0.6, 0.62, 0.5 }, Vector3.new(0, tall / 2 + 0.66, if i == 0 then -0.92 else 0.92), "light", 0, { d = 2 })
			end
			local top = cf * Vector3.new(0, tall / 2 + 0.7, 0)
			s:ball("Chest", { 0.8, 1.0, 0.8 }, { top.X, top.Y, top.Z }, "storm", N)
			s:socket("Beacon", "Chest", { top.X, top.Y + 0.4, top.Z })
		else
			-- broken off, and nobody came to mend it
			for i, p in { { -0.62, 0.5, 0.62, 0.9 }, { 0.66, 0.2, 0.6, 0.6 }, { -0.66, 0.24, -0.56, 0.7 }, { 0.3, 0.02, -0.66, 0.36 } } do
				put({ 0.72, 0.6 + p[4], 0.7 }, Vector3.new(p[1], tall / 2 + p[2] * 0.6, p[3]), if i % 2 == 0 then "light" else "stone", 14 * i, { d = if i < 3 then 1 else 2 })
			end
			local pole = cf * Vector3.new(0.2, tall / 2, 0.2)
			s:cyl("Chest", 0.16, 3.4, { pole.X, pole.Y + 1.5, pole.Z }, "iron", { rot = { 8, 0, 10 } })
			s:socket("Beacon2", "Chest", { pole.X, pole.Y + 0.6, pole.Z })
			local flag = s:chain("Flag", "Chest", 3, { pole.X - 0.3, pole.Y + 2.9, pole.Z + 0.24 }, { 0, -0.06, 0.95 })
			for i, name in flag do
				local h = 1.7 - 0.36 * i
				s:box(name, { 0.09, h, 1.05 }, { 0, -h * 0.3, 0.45 }, "rag", { rot = { 5 * i, 0, 0 } })
			end
			Grim.thorn(s, flag[3], { 0, -0.1, 0.8 }, { 0, -0.7, 1.9 }, 0.5, "hem", { d = 2 }, 0.16, { 1, 0, 0 })
			s:sway(flag, { stiff = 26, damp = 4, lift = 20, wind = 22 })
		end
		for i = 0, 1 do
			local p = cf * Vector3.new(side * (0.6 - 0.9 * i), -tall / 2 - 0.1, -0.9)
			Grim.thorn(s, "Chest", { p.X, p.Y, p.Z }, { p.X, p.Y - 1.3 + 0.4 * i, p.Z - 0.04 }, 0.3, "moss", { d = 2 })
		end
	end)

	-- ───── the face from the old door, with the knocker still in its jaws ─────
	s:box("Head", { 1.3, 1.1, 1.2 }, { 0, 0.16, 0.1 }, "stone")
	s:wedge("Head", { 1.5, 0.5, 0.9 }, { 0, 0.62, -0.46 }, "light")
	s:box("Head", { 0.52, 0.7, 0.7 }, { 0, -0.02, -0.72 }, "light", { rot = { -8, 0, 0 } })
	s:mirror(function(side)
		Grim.thorn(s, "Head", { side * 0.1, 0.34, -0.96 }, { side * 0.92, 0.7, -0.5 }, 0.34, "dark", nil, 0.7, { 0, 0, -1 })
		s:box("Head", { 0.4, 0.17, 0.14 }, { side * 0.42, 0.2, -0.72 }, "hot", { mat = "neon", shadow = false, line = false, rot = { 0, side * -18, side * 20 } })
		-- horns worn down by weather
		s:curve("Head", { { side * 0.56, 0.5, 0.1, 0.46 }, { side * 1.14, 1.0, 0.06, 0.38 }, { side * 1.3, 1.7, -0.26, 0.26 }, { side * 1.02, 2.2, -0.66, 0.1 } }, 4, { "dark", "stone", "stone", "light" }, { long = 1.5 })
		s:box("Head", { 0.36, 0.6, 0.7 }, { side * 0.58, -0.3, -0.3 }, "stone", { rot = { 0, side * -14, side * 8 } })
		for i = 0, 1 do
			Grim.thorn(s, "Head", { side * (0.16 + 0.2 * i), -0.28, -0.86 + 0.12 * i }, { side * (0.18 + 0.22 * i), -0.74 + 0.1 * i, -0.92 + 0.12 * i }, 0.17, "light", { d = if i == 0 then 1 else 2 })
		end
	end)
	s:box("Jaw", { 0.86, 0.34, 0.8 }, { 0, -0.22, -0.2 }, "stone", { rot = { 8, 0, 0 } })
	s:mirror(function(side)
		Grim.thorn(s, "Jaw", { side * 0.3, -0.1, -0.48 }, { side * 0.32, 0.36, -0.6 }, 0.18, "light")
	end)
	s:bone("Ring", "Jaw", { 0, -0.14, -0.62 })
	do
		local list = {}
		for i = 0, 10 do
			local a = i / 10 * 2 * math.pi
			table.insert(list, { math.sin(a) * 0.74, -0.7 + math.cos(a) * 0.74, 0, 0.21 })
		end
		s:curve("Ring", list, 10, "bronze", { long = 1.35 })
	end
	s:sway({ "Ring" }, { stiff = 40, damp = 2.4, lift = 60, wind = 6 })

	-- ───── arms ─────
	s:mirror(function(side, L)
		local arm = "Arm" .. L
		s:bone(arm, "Chest", { side * 2.6, 2.1, 0 })
		s:ball(arm, { 1.4, 1.4, 1.4 }, { side * 0.1, -0.1, 0 }, "iron")
		s:box(arm, { 1.2, 1.5, 1.25 }, { side * 0.2, -1.1, 0 }, "stone", { rot = { 0, 0, side * 4 } })
		s:box(arm, { 1.34, 0.36, 1.38 }, { side * 0.2, -0.64, 0 }, "light", { d = 2 })
		s:bone(arm .. "b", arm, { side * 0.3, -2.3, 0 })
		s:ball(arm .. "b", { 0.9, 0.9, 0.9 }, { 0, 0, 0 }, "storm", N)
		s:box(arm .. "b", { 1.42, 1.6, 1.5 }, { 0, -1.15, 0 }, "stone")
		s:box(arm .. "b", { 1.66, 0.4, 1.74 }, { 0, -0.5, 0 }, "light")
		s:box(arm .. "b", { 1.56, 0.24, 1.64 }, { 0, -1.5, 0 }, "iron")
		Grim.thorn(s, arm .. "b", { side * 0.5, -0.4, 0.4 }, { side * 1.1, 0.7, 1.1 }, 0.6, "dark")
		Grim.blade(s, arm .. "b", { side * 0.3, -0.7, -0.77 }, { side * -0.1, -1.4, -0.78 }, 0.13, 0.05, "glow", N2)
		s:bone("Hand" .. L, arm .. "b", { 0, -2.2, -0.05 })
		s:box("Hand" .. L, { 1.0, 0.7, 1.1 }, { 0, -0.1, 0 }, "dark")
		for i = 0, 2 do
			s:box("Hand" .. L, { 0.46, 0.5, 0.36 }, { side * 0.36, -0.34, -0.42 + 0.4 * i }, "stone", { d = if i == 1 then 2 else 1 })
			s:box("Hand" .. L, { 0.4, 0.44, 0.34 }, { side * 0.04, -0.62, -0.42 + 0.4 * i }, "light", { rot = { 0, 0, side * -50 }, d = 2 })
		end
		s:box("Hand" .. L, { 0.36, 0.66, 0.4 }, { side * -0.48, -0.36, -0.34 }, "stone", { rot = { 30, 0, 0 } })
	end)
	-- ───── the glaive: the bar that used to hold the gate shut ─────
	s:bone("Glaive", "HandR", { 0, -0.4, 0 })
	s:cyl("Glaive", 0.3, 9.6, { 0, 0.7, 0 }, "wood")
	s:cyl("Glaive", 0.46, 0.5, { 0, -4.0, 0 }, "iron", { d = 2 })
	Grim.thorn(s, "Glaive", { 0, -3.9, 0 }, { 0, -4.6, 0 }, 0.4, "iron")
	s:cyl("Glaive", 0.5, 0.9, { 0, 5.2, 0 }, "bronze")
	Grim.blade(s, "Glaive", { 0, 4.6, 0.1 }, { 0, 9.9, -1.3 }, 2.0, 0.2, "glow", { mat = "neon", shadow = false, line = false }, { 1, 0, 0 })
	Grim.blade(s, "Glaive", { 0, 4.7, 0.18 }, { 0, 9.5, -1.0 }, 1.66, 0.34, "steel", nil, { 1, 0, 0 })
	Grim.blade(s, "Glaive", { 0, 5.0, 0.36 }, { 0, 7.8, 0.1 }, 0.7, 0.44, "dark", { d = 2 }, { 1, 0, 0 })
	Grim.thorn(s, "Glaive", { 0, 5.5, 0.2 }, { 0, 6.5, 1.7 }, 0.5, "steel", nil, 0.5, { 1, 0, 0 })
	Grim.thorn(s, "Glaive", { 0, 5.2, 0.1 }, { 0, 4.3, 1.2 }, 0.34, "iron", { d = 2 }, 0.6, { 1, 0, 0 })
	s:trail("Glaive", { 0, 5.6, -0.2 }, { 0, 9.8, -1.2 }, "storm")
	s:socket("Blade", "Glaive", { 0, 9.6, -1.1 })
	-- ───── the door it took along ─────
	s:bone("Door", "ArmLb", { -0.7, -1.4, -1.4 })
	for i = -2, 2 do
		local high = 6.4 - 0.34 * i * i
		s:box("Door", { 0.72, high, 0.34 }, { i * 0.72, (high - 6.4) / 2, 0 }, if i % 2 == 0 then "wood" else "board", nil)
	end
	for _, y in { 1.7, -1.9 } do
		s:box("Door", { 3.72, 0.42, 0.46 }, { 0, y, -0.02 }, "iron")
		for i = -1, 1 do
			s:ball("Door", { 0.3, 0.3, 0.3 }, { i * 1.3, y, -0.24 }, "bronze", { d = 2 })
		end
	end
	s:ball("Door", { 1.4, 1.6, 0.3 }, { 0, -0.1, -0.16 }, "bronze")
	s:ball("Door", { 0.52, 0.52, 0.2 }, { 0, 0.12, -0.34 }, "glow", N)
	Grim.blade(s, "Door", { 0, 0.2, -0.36 }, { 0, -0.96, -0.36 }, 0.36, 0.12, "glow", N, { 0, 0, -1 })
	s:mirror(function(side)
		Grim.thorn(s, "Door", { side * 1.5, -2.5, 0 }, { side * 1.56, -3.9, 0 }, 0.4, "iron", { d = 2 })
	end)
	Grim.thorn(s, "Door", { 0, -2.8, 0 }, { 0, -4.1, 0 }, 0.44, "iron")
	-- ───── keys on the hip, a torn banner between the legs ─────
	s:bone("Keys", "Body", { 1.62, -0.5, -0.8 })
	do
		local list = {}
		for i = 0, 8 do
			local a = i / 8 * 2 * math.pi
			table.insert(list, { 0, -0.36 + math.cos(a) * 0.4, math.sin(a) * 0.4, 0.12 })
		end
		s:curve("Keys", list, 8, "bronze", { long = 1.4, d = 2 })
		for i, z in { -0.24, 0.2 } do
			s:box("Keys", { 0.14, 1.4 - 0.3 * i, 0.16 }, { 0.06 * i, -1.3, z }, "bronze", { rot = { i * 14 - 20, 0, 0 } })
			s:box("Keys", { 0.12, 0.3, 0.46 }, { 0.06 * i, -1.72, z * 1.6 - 0.16 }, "bronze", { rot = { i * 14 - 20, 0, 0 }, d = 2 })
		end
	end
	s:sway({ "Keys" }, { stiff = 36, damp = 2.6, lift = 50, wind = 5 })
	local tab = s:chain("Tabard", "Body", 3, { 0, -0.6, -1.0 }, { 0, -0.95, -0.03 })
	for i, name in tab do
		s:box(name, { 1.4 - 0.1 * i, 1.04, 0.1 }, { 0, -0.48, 0 }, if i == 2 then "hem" else "rag")
	end
	Grim.thorn(s, tab[3], { -0.3, -0.6, 0 }, { -0.36, -1.9, 0 }, 0.5, "rag", nil, 0.2, { 0, 0, -1 })
	Grim.thorn(s, tab[3], { 0.34, -0.6, 0 }, { 0.4, -1.5, 0 }, 0.44, "hem", { d = 2 }, 0.2, { 0, 0, -1 })
	s:sway(tab, { stiff = 40, damp = 4, lift = 30, wind = 12 })

	-- ───── legs like the two sides of a road ─────
	local legs = {} :: { [string]: any }
	s:mirror(function(side, L)
		local leg = "Leg" .. L
		s:bone(leg, "Body", { side * 1.05, -0.3, 0 })
		s:ball(leg, { 1.3, 1.2, 1.3 }, { 0, 0, 0 }, "iron", { d = 2 })
		s:box(leg, { 1.34, 1.6, 1.5 }, { side * 0.08, -1.0, 0 }, "stone")
		s:box(leg, { 1.48, 0.34, 1.64 }, { side * 0.08, -0.6, 0 }, "light", { d = 2 })
		s:bone(leg .. "b", leg, { side * 0.1, -2.05, -0.05 })
		s:ball(leg .. "b", { 0.86, 0.86, 0.86 }, { 0, 0.02, 0 }, "storm", N)
		Grim.thorn(s, leg .. "b", { 0, -0.5, -0.6 }, { 0, 0.72, -1.1 }, 0.9, "light", nil, 0.5, { 0, 0, -1 })
		s:box(leg .. "b", { 1.4, 1.5, 1.5 }, { 0, -1.05, 0.05 }, "stone")
		s:box(leg .. "b", { 1.7, 0.36, 1.86 }, { 0, -1.66, 0 }, "iron")
		s:box(leg .. "b", { 1.86, 0.56, 2.3 }, { 0, -2.06, -0.25 }, "dark")
		for i = -1, 1 do
			s:wedge(leg .. "b", { 0.52, 0.44, 0.7 }, { i * 0.6, -2.12, -1.7 }, "light", { d = if i == 0 then 2 else 1 })
		end
		legs[leg] = { low = leg .. "b", foot = { 0, -2.35, -0.25 } }
	end)

	s:socket("Mouth", "Head", { 0, -0.4, -1.0 })
	s:socket("Heart", "Chest", { 0, 1.35, -0.9 })
	s:socket("ClawL", "Door", { 0, -3.4, 0 })
	s:socket("ClawR", "Glaive", { 0, 9.0, -1.0 })
	s:socket("Crown", "Chest", { 0, 6.4, 0 })

	-- ───── how it moves ─────
	local HOLD: { [string]: { number } } = { ArmR = { 18, 0, 8 }, ArmRb = { 30, 0, 0 }, HandR = { -48, 0, -8 }, ArmL = { 8, 0, -8 }, ArmLb = { 16, 0, 0 }, Door = { -24, 10, 8 } }
	local function clip(name: string, def: { [string]: any }, feet: { [string]: { any } }?)
		local keys = def.keys or {}
		for bone, v in HOLD do
			if not keys[bone] then
				keys[bone] = { { 0, v[1], v[2], v[3] } }
			end
		end
		def.keys = keys
		s:clip(name, Legs.plant(s, legs, def, feet))
	end
	clip("idle", {
		length = 8, loop = true, faces = { { 0, "open" }, { 5.4, "blink" }, { 5.56, "open" } },
		waves = { { "Body", "y", 0.05, 4 }, { "Chest", "rx", 1.2, 4, 0.1 }, { "Chest", "ry", 2, 8 }, { "ArmL", "rx", 1.6, 4, 0.2 }, { "Ring", "rx", 5, 2 } },
		keys = {
			Body = { { 0, 0, 0, 0, y = -0.12 } },
			Head = { { 0, -6, 0, 0 }, { 1.6, -6, 20, 0 }, { 3.0, -6, 20, 0 }, { 4.0, -6, -18, 0 }, { 5.2, -8, -18, 0 }, { 6.0, -4, 0, 0 }, { 6.5, 6, 0, 0, e = "out" }, { 6.7, -12, 0, 0, e = "in" }, { 8, -6, 0, 0 } },
			Jaw = { { 0, 0, 0, 0 }, { 6.3, 0, 0, 0 }, { 6.5, -16, 0, 0 }, { 6.7, 0, 0, 0, e = "in" }, { 8, 0, 0, 0 } },
		},
		cues = { { 6.7, "chain" } },
	})
	local W = 1.5
	clip("walk", {
		length = W, loop = true, faces = { { 0, "open" } },
		waves = { { "Body", "y", 0.2, W / 2, 0.1 }, { "Body", "rz", 4, W, 0.25 }, { "Body", "ry", 7, W }, { "Chest", "ry", -9, W, 0.05 }, { "Chest", "rx", 2, W / 2 }, { "Head", "ry", 4, W }, { "ArmL", "rx", 9, W, 0.5 }, { "ArmR", "rx", 3, W } },
		keys = { Body = { { 0, -5, 0, 0, y = -0.25 } }, HandR = { { 0, -44, 0, -8, y = 0.35 } } },
		cues = { { 0.02, "stomp" }, { 0.77, "stomp" } },
	}, { LegL = Legs.pace(W, 0, 1.5, 0.9, 0.58), LegR = Legs.pace(W, 0.5, 1.5, 0.9, 0.58) })
	local R = 0.92
	clip("run", {
		length = R, loop = true, faces = { { 0, "angry" } },
		waves = { { "Body", "y", 0.34, R / 2, 0.1 }, { "Body", "rz", 5, R, 0.25 }, { "Body", "ry", 9, R }, { "Chest", "ry", -12, R, 0.05 }, { "Head", "ry", 5, R }, { "ArmL", "rx", 12, R, 0.5 }, { "ArmR", "rx", 8, R } },
		keys = { Body = { { 0, -13, 0, 0, y = -0.4 } }, Head = { { 0, 9, 0, 0 } }, ArmR = { { 0, 34, 0, 16 } }, ArmRb = { { 0, 46, 0, 0 } }, HandR = { { 0, -104, 0, -10 } }, ArmL = { { 0, 24, 0, -10 } } },
		cues = { { 0.02, "stomp" }, { 0.48, "stomp" } },
	}, { LegL = Legs.pace(R, 0, 2.0, 1.2, 0.46), LegR = Legs.pace(R, 0.5, 2.0, 1.2, 0.46) })
	-- Stone Verdict: up goes the bar, and it points. That is the whole trial
	clip("attack", {
		length = 1.3, hit = 0.55, fade = 0.05, faces = { { 0, "angry" } }, cues = { { 0.26, "whoosh" }, { 0.55, "stomp" } },
		keys = {
			Body = { { 0, 0, 0, 0 }, { 0.32, 7, -8, 0, y = 0.12, e = "out" }, { 0.42, 8, -9, 0, y = 0.12 }, { 0.55, -13, 8, 0, y = -0.5, z = -0.5, e = "in" }, { 0.8, -10, 7, 0, y = -0.42, z = -0.45 }, { 1.3, 0, 0, 0 } },
			Chest = { { 0, 0, 0, 0 }, { 0.34, 9, -16, 0, e = "out" }, { 0.42, 9, -17, 0 }, { 0.55, -8, 16, 0, e = "in" }, { 0.85, -6, 13, 0 }, { 1.3, 0, 0, 0 } },
			ArmR = { { 0, 18, 0, 8 }, { 0.32, 142, 0, 10, e = "out" }, { 0.42, 148, 0, 10 }, { 0.55, 74, 0, 2, e = "in" }, { 0.86, 70, 0, 2 }, { 1.3, 18, 0, 8 } },
			ArmRb = { { 0, 30, 0, 0 }, { 0.32, 34, 0, 0 }, { 0.55, 8, 0, 0, e = "in" }, { 0.86, 10, 0, 0 }, { 1.3, 30, 0, 0 } },
			HandR = { { 0, -48, 0, -8 }, { 0.3, -168, 0, -8, e = "out" }, { 0.55, -166, 0, 0 }, { 0.86, -160, 0, 0 }, { 1.3, -48, 0, -8 } },
			Head = { { 0, -6, 0, 0 }, { 0.4, 10, 12, 0 }, { 0.55, 6, -14, 0, e = "in" }, { 1.3, -6, 0, 0 } },
			Jaw = { { 0, 0, 0, 0 }, { 0.5, 0, 0, 0 }, { 0.58, -26, 0, 0, e = "out" }, { 1.0, -20, 0, 0 }, { 1.3, 0, 0, 0 } },
		},
	}, { LegR = { { 0, 0, 0, 0 }, { 0.16, 0, 0, 0 }, { 0.36, 0, 1.1, -0.3, free = 1 }, { 0.54, 0, 0, -1.6, free = 0, e = "in" }, { 0.95, 0, 0, -1.6 }, { 1.12, 0, 0.5, -0.7 }, { 1.28, 0, 0, 0 } } })
	-- Portcullis: the door goes up over its head, and comes down on its edge
	clip("special", {
		length = 2.0, hit = 0.9, fade = 0.06, faces = { { 0, "angry" } }, cues = { { 0.2, "growl" }, { 0.9, "stomp" } },
		keys = {
			Body = { { 0, 0, 0, 0 }, { 0.3, -6, 0, 0, y = -0.5, e = "out" }, { 0.66, 12, 6, 0, y = 0.3, e = "out" }, { 0.78, 13, 6, 0, y = 0.34 }, { 0.9, -17, -6, 0, y = -1.0, z = -0.6, e = "in" }, { 1.4, -14, -5, 0, y = -0.9, z = -0.5 }, { 2.0, 0, 0, 0 } },
			Chest = { { 0, 0, 0, 0 }, { 0.66, 10, 10, 0, e = "out" }, { 0.9, -14, -8, 0, e = "in" }, { 1.4, -12, -7, 0 }, { 2.0, 0, 0, 0 } },
			ArmL = { { 0, 8, 0, -8 }, { 0.3, 26, 0, -8 }, { 0.66, 150, 0, -6, e = "out" }, { 0.78, 154, 0, -6 }, { 0.9, 56, 0, 4, e = "in" }, { 1.4, 54, 0, 4 }, { 2.0, 8, 0, -8 } },
			ArmLb = { { 0, 16, 0, 0 }, { 0.66, 30, 0, 0 }, { 0.9, 6, 0, 0, e = "in" }, { 1.4, 8, 0, 0 }, { 2.0, 16, 0, 0 } },
			Door = { { 0, -24, 10, 8 }, { 0.3, -40, 6, 6 }, { 0.66, -176, 0, 0, e = "out" }, { 0.78, -180, 0, 0 }, { 0.9, -34, 0, 0, e = "in" }, { 1.4, -34, 0, 0 }, { 2.0, -24, 10, 8 } },
			Head = { { 0, -6, 0, 0 }, { 0.66, 12, 0, 0 }, { 0.9, 16, 0, 0, e = "in" }, { 1.4, 14, 0, 0 }, { 2.0, -6, 0, 0 } },
			Jaw = { { 0, 0, 0, 0 }, { 0.8, -4, 0, 0 }, { 0.96, -28, 0, 0, e = "out" }, { 1.5, -20, 0, 0 }, { 2.0, 0, 0, 0 } },
		},
	}, { LegL = { { 0, 0, 0, 0 }, { 0.4, 0, 0, 0 }, { 0.7, 0, 0.9, -0.4, free = 1 }, { 0.9, 0, 0, -1.3, free = 0, e = "in" }, { 1.5, 0, 0, -1.3 }, { 1.7, 0, 0.5, -0.6 }, { 1.92, 0, 0, 0 } } })
	-- Nobody Passes: the bar calls the storm. Then the gate opens, then it opens wider, then it shuts
	clip("ultimate", {
		length = 3.7, hit = 2.0, fade = 0.05, faces = { { 0, "angry" } }, cues = { { 0.2, "growl" }, { 1.2, "whoosh" }, { 2.0, "stomp" }, { 2.5, "stomp" }, { 3.1, "stomp" } },
		waves = { { "Chest", "rz", 0.5, 0.11 } },
		keys = {
			Body = { { 0, -10, 0, 0, y = -0.9 }, { 0.5, 0, 0, 0, y = 0, e = "out" }, { 1.1, 2, 0, 0 }, { 1.6, 11, -6, 0, y = 0.3, e = "out" }, { 1.84, 12, -7, 0, y = 0.34 }, { 2.0, -14, 6, 0, y = -0.6, z = -0.5, e = "in" }, { 2.28, -4, 4, 0, y = 0.1 }, { 2.5, -10, 0, 0, y = -0.8, z = -0.4, e = "in" }, { 2.86, 9, 0, 0, y = 0.3, e = "out" }, { 3.1, -14, 0, 0, y = -0.7, z = -0.5, e = "in" }, { 3.7, -10, 0, 0, y = -0.5 } },
			Chest = { { 0, -14, 0, 0 }, { 0.5, 4, 0, 0, e = "out" }, { 1.6, 13, -12, 0, e = "out" }, { 1.84, 13, -13, 0 }, { 2.0, -9, 14, 0, e = "in" }, { 2.28, 5, 6, 0 }, { 2.5, -10, 0, 0, e = "in" }, { 2.86, 15, 0, 0, e = "out" }, { 3.1, -10, 0, 0, e = "in" }, { 3.7, -6, 0, 0 } },
			ArmR = { { 0, 18, 0, 8 }, { 0.9, 20, 0, 8 }, { 1.4, 160, 0, 12, e = "out" }, { 1.84, 166, 0, 12 }, { 2.0, 78, 0, 2, e = "in" }, { 2.3, 96, 0, 8, e = "out" }, { 2.5, 26, 0, 12, e = "in" }, { 2.86, 70, 0, 66, e = "out" }, { 3.1, 88, 0, -14, e = "in" }, { 3.7, 84, 0, -12 } },
			ArmRb = { { 0, 30, 0, 0 }, { 1.4, 16, 0, 0 }, { 2.0, 8, 0, 0, e = "in" }, { 2.3, 30, 0, 0 }, { 2.5, 26, 0, 0, e = "in" }, { 2.86, 12, 0, 0 }, { 3.1, 10, 0, 0 } },
			HandR = { { 0, -48, 0, -8 }, { 0.9, -50, 0, -8 }, { 1.4, -174, 0, -12, e = "out" }, { 2.0, -168, 0, 0 }, { 2.3, -126, 0, -8, e = "out" }, { 2.5, -52, 0, -12, e = "in" }, { 2.86, -84, 0, -60 }, { 3.1, -98, 0, 12, e = "in" } },
			ArmL = { { 0, 30, 0, -4 }, { 0.5, 20, 0, -22, e = "out" }, { 1.5, 24, 0, -30 }, { 2.0, 40, 0, -16, e = "in" }, { 2.5, 30, 0, -14 }, { 2.86, 70, 0, -66, e = "out" }, { 3.1, 88, 0, 14, e = "in" }, { 3.7, 84, 0, 12 } },
			Door = { { 0, -44, 0, 0 }, { 0.5, -34, 16, 20 }, { 1.5, -40, 18, 26 }, { 2.0, -54, 8, 12 }, { 2.5, -44, 10, 12 }, { 2.86, -84, 0, 40 }, { 3.1, -100, 0, -14, e = "in" } },
			Head = { { 0, -24, 0, 0 }, { 0.5, 2, 0, 0, e = "out" }, { 1.5, 10, 6, 0 }, { 2.0, 8, -10, 0, e = "in" }, { 2.5, 8, 0, 0 }, { 2.86, 16, 0, 0 }, { 3.1, 8, 0, 0, e = "in" }, { 3.7, 0, 0, 0 } },
			Jaw = { { 0, 0, 0, 0 }, { 0.44, 0, 0, 0 }, { 0.6, -30, 0, 0, e = "out" }, { 1.5, -34, 0, 0 }, { 2.0, -10, 0, 0, e = "in" }, { 2.8, -32, 0, 0 }, { 3.1, 0, 0, 0, e = "in" }, { 3.7, 0, 0, 0 } },
		},
	}, {
		LegR = { { 0, 0, 0, 0 }, { 1.7, 0, 0, 0 }, { 1.86, 0, 1.0, -0.4, free = 1 }, { 2.0, 0, 0, -1.4, free = 0, e = "in" }, { 3.7, 0, 0, -1.4 } },
		LegL = { { 0, 0, 0, 0 }, { 2.2, 0, 0, 0 }, { 2.36, 0, 1.1, 0.1, free = 1 }, { 2.5, 0, 0, 0.1, free = 0, e = "in" }, { 3.7, 0, 0, 0.1 } },
	})
	clip("hurt", {
		length = 0.7, fade = 0.04, faces = { { 0, "hurt" } },
		keys = { Body = { { 0, 0, 0, 0 }, { 0.1, 9, 10, 4, y = -0.2, z = 0.5, e = "out" }, { 0.7, 0, 0, 0 } }, Chest = { { 0, 0, 0, 0 }, { 0.12, 8, 9, 0, e = "out" }, { 0.7, 0, 0, 0 } }, Head = { { 0, -6, 0, 0 }, { 0.14, 16, -18, 8, e = "out" }, { 0.7, -6, 0, 0 } } },
	})
	-- it goes down on one knee, leans on the bar, and the light behind the bars goes out
	clip("fall", {
		length = 1.9, hold = true, faces = { { 0, "hurt" }, { 1.2, "blink" } }, cues = { { 0.55, "stomp" }, { 1.3, "stomp" } },
		keys = {
			Body = { { 0, 0, 0, 0 }, { 0.2, 9, 0, 0, z = 0.4, e = "out" }, { 0.55, -8, 0, 4, y = -1.7, z = -0.2, e = "in" }, { 0.9, -6, 0, 5, y = -1.7 }, { 1.3, -20, 0, 8, y = -2.0, z = -0.4, e = "in" }, { 1.9, -20, 0, 8, y = -2.0, z = -0.4 } },
			Chest = { { 0, 0, 0, 0 }, { 0.55, -8, 0, 0 }, { 1.3, -22, 0, 4, e = "in" }, { 1.9, -22, 0, 4 } }, Head = { { 0, -6, 0, 0 }, { 0.3, 20, 0, 0 }, { 1.0, 4, 0, 0 }, { 1.36, -34, 0, 6, e = "in" }, { 1.9, -34, 0, 6 } },
			ArmR = { { 0, 18, 0, 8 }, { 0.55, 40, 0, 6 }, { 1.3, 70, 0, 4 } }, ArmRb = { { 0, 30, 0, 0 }, { 0.55, 50, 0, 0 }, { 1.3, 60, 0, 0 } }, HandR = { { 0, -48, 0, -8 }, { 0.55, -78, 0, -10 }, { 1.3, -88, 0, -16 } },
			Door = { { 0, -24, 10, 8 }, { 0.55, 0, 10, 8 }, { 1.3, 26, 10, 8, e = "in" } },
		},
	}, { LegL = { { 0, 0, 0, 0 }, { 0.4, 0, 0, 0 }, { 0.55, 0, 0, 1.6 }, { 1.9, 0, 0, 1.6 } } })
	-- it knocks twice with the bar. That is how you know you may come in
	clip("happy", {
		length = 1.6, faces = { { 0, "happy" } }, cues = { { 0.5, "stomp" }, { 0.95, "stomp" } },
		keys = {
			Body = { { 0, 0, 0, 0 }, { 0.3, 3, 0, 0, y = 0.1 }, { 0.5, -3, 0, 0, y = -0.2, e = "in" }, { 0.75, 3, 0, 0, y = 0.1 }, { 0.95, -3, 0, 0, y = -0.2, e = "in" }, { 1.6, 0, 0, 0 } },
			HandR = { { 0, -48, 0, -8 }, { 0.3, -48, 0, -8, y = 1.2, e = "out" }, { 0.5, -48, 0, -8, y = 0, e = "in" }, { 0.75, -48, 0, -8, y = 1.2, e = "out" }, { 0.95, -48, 0, -8, y = 0, e = "in" }, { 1.6, -48, 0, -8 } },
			Head = { { 0, -6, 0, 0 }, { 0.3, 10, 0, 0 }, { 0.5, -10, 0, 0, e = "in" }, { 0.75, 10, 0, 0 }, { 0.95, -12, 0, 0, e = "in" }, { 1.6, -6, 0, 0 } },
		},
	})
	-- a gate that nobody had noticed. It stands up
	clip("appear", {
		length = 2.0, fade = 0, faces = { { 0, "blink" }, { 0.9, "angry" } }, cues = { { 0.1, "growl" }, { 0.8, "stomp" }, { 1.3, "stomp" } },
		keys = {
			Body = { { 0, -10, 0, 0, y = -9.5 }, { 0.7, -12, 0, 0, y = -1.9, e = "out" }, { 0.85, -12, 0, 0, y = -1.9 }, { 1.35, 5, 0, 0, y = 0.1, e = "smooth" }, { 2.0, 0, 0, 0 } },
			Chest = { { 0, -20, 0, 0 }, { 0.85, -20, 0, 0 }, { 1.4, 8, 0, 0, e = "out" }, { 2.0, 0, 0, 0 } },
			Head = { { 0, -40, 0, 0 }, { 0.9, -40, 0, 0 }, { 1.3, 14, 0, 0, e = "out" }, { 1.6, 12, 0, 0 }, { 2.0, -6, 0, 0 } }, Jaw = { { 0, 0, 0, 0 }, { 1.2, 0, 0, 0 }, { 1.34, -30, 0, 0, e = "out" }, { 1.7, -24, 0, 0 }, { 2.0, 0, 0, 0 } },
			ArmL = { { 0, 40, 0, 10 }, { 0.9, 40, 0, 10 }, { 1.4, 14, 0, -20, e = "out" }, { 2.0, 8, 0, -8 } }, Door = { { 0, -40, 0, -10 }, { 0.9, -40, 0, -10 }, { 1.4, -28, 14, 18 }, { 2.0, -24, 10, 8 } },
		},
	}, { LegL = { { 0, 0, -6, 0, free = 1 }, { 0.7, 0, 0, 0, free = 0 } }, LegR = { { 0, 0, -6, 0, free = 1 }, { 0.7, 0, 0, 0, free = 0 } } })

	-- ───── aura: the storm behind the bars wants out ─────
	s:aura(function(d, t, c)
		local low = c.clip("fall")
		local power = c.power * (1 - (if low then Ease.at(low, 1.1, 1.7) else 0))
		if power < 0.03 then
			return
		end
		local rage = math.max(Grim.when(c, "special", 0.1, 0.8, 1.2, 1.9), Grim.when(c, "ultimate", 0.1, 0.6, 3.2, 3.7), Grim.when(c, "attack", 0.1, 0.45, 0.8, 1.2))
		local heart = c.socket("Heart").Position
		local tick = math.floor(t * 9)
		-- arcs that climb out of the cage: to the beacon, to the broken tower, to the floor
		local ends = { c.socket("Beacon").Position, c.socket("Beacon2").Position, (c.root * CFrame.new(1.8, 0.1, -1.8)).Position, (c.root * CFrame.new(-1.8, 0.1, -1.4)).Position, c.socket("Blade").Position }
		for i, to in ends do
			if Ease.rand(tick * 1.7 + i * 5.3) < 0.24 + 0.5 * rage and not (d.low and i > 3) then
				d:zap(heart, to, 0.16 + 0.12 * rage, STORM, 0.95 * power, tick + i * 7, 0.5)
				d:zap(heart, to, 0.06, PALE, power, tick + i * 7, 0.5)
				d:ball(to, Vector3.one * (0.4 + 0.4 * rage), PALE, 0.9 * power)
			end
		end
		-- a cloud that has never left it
		local crown = c.socket("Crown").Position
		for i = 1, if d.low then 3 else 7 do
			local a = i / 7 * 6.283 + t * 0.35
			local r = 2.1 + 0.4 * math.sin(i * 2 + t * 0.6)
			local at = crown + Vector3.new(math.cos(a) * r, 0.7 * math.sin(i * 1.9 + t * 0.5), math.sin(a) * r)
			local flash = if Ease.rand(tick * 0.7 + i) < 0.12 + 0.2 * rage then 1 else 0
			-- torn shreds, long and thin, never round
			for k = 0, if d.low then 0 else 1 do
				local turn = CFrame.new(at + UP * 0.34 * k) * CFrame.Angles(0, -a + math.sin(t * 0.7 + i) * 0.3, math.sin(i * 3 + t * 0.5) * 0.24)
				d:ball(turn, Vector3.new(0.7 - 0.2 * k, 0.24, 2.7 - 0.8 * k) * (0.85 + 0.2 * math.sin(t + i)), if flash > 0 then GLOW else DEEP, (0.26 + 0.44 * flash) * power)
			end
		end
		d:motes(c.root * CFrame.new(0, 0.2, 0), t, { n = if d.low then 6 else 14, radius = 3.4, height = 9, color = GLOW, size = 0.15, period = 1.9, alpha = 0.95 * power, spin = 0.5 })
		d:light(heart, STORM, 17 + 10 * rage, (1.3 + 0.5 * math.sin(t * 13) * math.sin(t * 5) + 1.8 * rage) * power)
	end)
	s:aura(function(d, t, c)
		local now = c.clip("appear")
		if now and now < 1.7 then
			local on = 1 - Ease.at(now, 1.2, 1.7)
			d:emit("dust", c.root * CFrame.new(0, 0.5, 0), Vector3.new(4.5, 0.5, 4.5), 1.3, 1.6 * on)
			d:ring(c.root * CFrame.new(0, 0.12, 0), 1 + 7 * Ease.at(now, 0.7, 1.3), 0.5, GLOW, Ease.at(now, 0.66, 0.72) * (1 - Ease.at(now, 0.9, 1.4)))
			if now > 0.7 and now < 1.0 then
				local top = c.root.Position + UP * 34
				d:zap(top, c.root.Position + UP * 6, 0.9, STORM, 1, math.floor(now * 24), 0.12)
				d:zap(top, c.root.Position + UP * 6, 0.36, PALE, 1, math.floor(now * 24), 0.12)
			end
			d:light(c.root.Position + UP * 5, STORM, 26, 2.6 * on)
		end
	end)
end
