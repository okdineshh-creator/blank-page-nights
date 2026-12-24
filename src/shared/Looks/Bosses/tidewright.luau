--!strict
-- The Tidewright: an old shipwright who builds the sea. His chest is an unfinished boat with the tide inside, his coat ends in waves,
-- and he keeps the moon on a rope: when he hauls it down, the water comes up.
-- Habit: gives the rope a tug, watches the waves rise, and nods like a man who has measured twice.
local Kit = require(script.Parent.Parent.Parent.Kit)
local Moves = require(script.Parent.Parent.Knights.Parts.moves)

local FOAM, LIGHT, SEA, DEEP = Color3.fromHex("E8FAFF"), Color3.fromHex("A6E6FF"), Color3.fromHex("2C9BEA"), Color3.fromHex("14549F")
local ROPE, MOON = Color3.fromHex("D9BE8A"), Color3.fromHex("FFF1C4")

return function(s: Kit.Builder)
	s:palette({
		skin = "D8A588", skinDeep = "A86F5C", coat = "24406E", coatDark = "182A4E", wood = "B0703C", woodDark = "7A4528", foam = "E8FAFF", deep = "14549F", sea = "2C9BEA",
		iron = "5C6F8E", brass = "E3AE48", coral = "E8553D", eye = "19B8C9", dark = "1B1730", glow = "8FF0FF", moon = "FFF1C4", rope = "D9BE8A",
	})
	s.info.height = 15
	s.info.radius = 4

	s:bone("Hips", "Root", { 0, 4.6, 0 })
	s:bone("Chest", "Hips", { 0, 1.5, 0 })
	s:bone("Neck", "Chest", { 0, 2.9, -0.2 })
	s:bone("Head", "Neck", { 0, 0.4, -0.3 })

	-- the coat runs down into the sea
	s:cone("Hips", 2.7, 7, { 0, -4.3, 0 }, "coat")
	s:cyl("Hips", 2.5, 0.8, { 0, 0.5, 0 }, "coral")
	s:cyl("Hips", 2.62, 0.24, { 0, 0.5, 0 }, "rope", { d = 2 })
	s:ball("Hips", { 0.7, 0.7, 0.4 }, { -0.7, 0.45, -1.2 }, "rope", { d = 2 })
	s:tube("Hips", { { -0.7, 0.4, -1.3 }, { -0.9, -0.5, -1.45 }, { -0.8, -1.3, -1.6 } }, 0.24, 0.16, "rope", { d = 2 })
	-- tools on the belt: a caulking mallet and a folding rule
	s:box("Hips", { 0.24, 1.8, 0.24 }, { 1.35, -0.3, -0.8 }, "wood", { rot = { 14, 0, 12 }, d = 2 })
	s:cyl("Hips", 0.75, 1.4, { 1.52, -1.2, -1.05 }, "woodDark", { rot = { 90, 0, 0 }, d = 2 })
	for i = 0, 2 do
		s:box("Hips", { 0.24, 1.5, 0.12 }, { 0.5 + i * 0.12, -0.55 - (i % 2) * 0.2, -1.5 - i * 0.05 }, "moon", { rot = { 12, 0, -24 + i * 24 }, d = 3 })
	end

	-- an unfinished hull for a chest, and the tide inside it
	s:ball("Chest", { 3.7, 4.2, 1.9 }, { 0, 1.2, 0.85 }, "coat")
	s:cyl("Chest", 0.42, 3.6, { 0, 1.2, -1.2 }, "woodDark", { rot = { 8, 0, 0 } })
	for i, y in { 2.3, 1.45, 0.6 } do
		s:mirror(function(side)
			s:curve("Chest", { { side * 1.0, y + 0.1, 0.5, 0.34 }, { side * (1.62 - i * 0.1), y, -0.3, 0.36 }, { side * 1.0, y - 0.2, -1.05, 0.32 }, { side * 0.1, y - 0.36, -1.25, 0.26 } }, 3, "wood", { d = if i == 2 then 1 else 2 })
		end)
	end
	s:bone("Core", "Chest", { 0, 0.9, -0.1 })
	s:ball("Core", { 2.5, 2.1, 1.7 }, { 0, 0, 0 }, "sea")
	s:ball("Core", { 2.3, 0.5, 1.6 }, { 0, 0.86, 0 }, "foam")
	s:ball("Core", { 0.9, 0.9, 0.9 }, { 0, 0.1, -0.5 }, "glow", { mat = "neon", shadow = false })
	-- lapels, collar
	s:mirror(function(side)
		s:curve("Chest", { { side * 0.8, 3.0, -0.7, 0.8 }, { side * 1.7, 1.8, -0.75, 1.0 }, { side * 1.45, 0, -0.85, 0.9 }, { side * 1.0, -1.2, -0.9, 0.7 } }, 3, "coat")
		s:tube("Chest", { { side * 0.72, 2.8, -1.1 }, { side * 1.36, 1.7, -1.26 }, { side * 1.1, 0.1, -1.36 } }, 0.16, 0.16, "brass", { d = 2 })
		s:box("Chest", { 0.5, 1.9, 1.5 }, { side * 0.95, 3.1, 0.2 }, "coatDark", { rot = { 12, side * 16, side * -14 } })
	end)
	s:box("Chest", { 1.9, 2.2, 0.5 }, { 0, 3.2, 0.95 }, "coatDark", { rot = { 14, 0, 0 } })

	s:mirror(function(side, L)
		s:bone("Arm" .. L, "Chest", { side * 2.05, 2.3, 0.1 }, if side > 0 then { 32.6, -20.1, 51.4 } else { 32.2, 1.3, -54 })
		s:ball("Arm" .. L, { 1.5, 1.5, 1.5 }, { 0, 0, 0 }, "coat")
		s:tube("Arm" .. L, { { 0, 0, 0 }, { 0, -2.4, 0 } }, 1.2, 1.0, "coat")
		s:cyl("Arm" .. L, 1.4, 0.7, { 0, -2.3, 0 }, "coatDark", { d = 2 })
		s:cyl("Arm" .. L, 1.46, 0.18, { 0, -2.0, 0 }, "brass", { d = 2 })
		s:bone("Fore" .. L, "Arm" .. L, { 0, -2.65, 0 }, { if side > 0 then 62 else 116.8, 0, 0 })
		s:tube("Fore" .. L, { { 0, 0, 0 }, { 0, -2.3, 0 } }, 0.7, 0.86, "skin")
		for i = 0, 2 do
			s:cyl("Fore" .. L, 1.0, 0.26, { 0, -1.3 - i * 0.34, 0 }, "rope", { rot = { 8, 0, side * 6 }, d = if i == 1 then 1 else 2 })
		end
		s:bone("Hand" .. L, "Fore" .. L, { 0, -2.6, 0 })
		s:ball("Hand" .. L, { 1.15, 1.2, 1.1 }, { 0, 0, 0 }, "skin")
		s:box("Hand" .. L, { 1.0, 0.62, 0.5 }, { 0, -0.34, -0.42 }, "skin", { rot = { -20, 0, 0 }, d = 2 })
		s:ball("Hand" .. L, { 0.42, 0.9, 0.42 }, { side * -0.56, -0.06, -0.24 }, "skin", { rot = { 24, 0, side * 30 }, d = 2 })
	end)
	-- the moon's rope runs over a pulley on his left shoulder; the right one is overgrown
	s:cyl("Chest", 2.3, 0.4, { -2.3, 3.3, 0.2 }, "wood", { rot = { 0, 0, 90 } })
	s:cyl("Chest", 1.5, 0.66, { -2.3, 3.3, 0.2 }, "woodDark", { rot = { 0, 0, 90 }, d = 2 })
	s:cyl("Chest", 0.6, 0.9, { -2.3, 3.3, 0.2 }, "brass", { mat = "metal", rot = { 0, 0, 90 }, d = 2 })
	s:ball("Chest", { 2.3, 1.2, 2.2 }, { 2.25, 2.95, 0.1 }, "wood", { rot = { 0, 0, -16 } })
	for i, p in { { 2.1, 3.4, -0.4, 0.42 }, { 2.8, 3.2, 0.2, 0.34 }, { 2.0, 3.45, 0.5, 0.3 } } do
		s:cone("Chest", p[4], 0.62, { p[1], p[2], p[3] }, if i == 2 then "coral" else "foam", { rot = { 0, 0, -10 * i }, d = 2 })
	end

	-- head: long and weathered, hair like foam and wood shavings, nails between the lips, a pencil behind the ear
	s:cyl("Neck", 1.0, 1.4, { 0, -0.1, 0 }, "skinDeep", { d = 2 })
	s:ball("Head", { 2.1, 2.5, 2.1 }, { 0, 1.3, 0 }, "skin")
	s:ball("Head", { 1.5, 1.6, 1.4 }, { 0, 0.42, -0.24 }, "skin")
	s:cone("Head", 0.32, 1.1, { 0, 1.55, -0.86 }, "skin", { rot = { -122, 0, 0 } })
	s:mirror(function(side, L)
		s:ball("Head", { 0.44, 0.8, 0.5 }, { side * 1.06, 1.16, 0.06 }, "skin", { d = 2 })
		s:ball("Head", { 0.5, 1.0, 0.4 }, { side * 0.68, 0.62, -0.58 }, "skinDeep", { rot = { 0, side * -36, side * 12 }, d = 2, shadow = false })
		s:ball("Head", { 0.95, 0.42, 0.42 }, { side * 0.52, 2.02, -0.96 }, "foam", { rot = { 0, side * -14, side * -16 }, face = "open|happy|hurt" })
		s:ball("Head", { 0.95, 0.42, 0.42 }, { side * 0.5, 1.84, -1.0 }, "foam", { rot = { 0, side * -14, side * 24 }, face = "angry|blink" })
		-- side whiskers, curled
		s:curve("Head", { { side * 0.95, 1.9, 0.1, 0.7 }, { side * 1.35, 1.0, 0.0, 0.9 }, { side * 1.3, 0.0, -0.2, 0.8 }, { side * 1.75, -0.4, -0.3, 0.5 }, { side * 1.95, 0.1, -0.3, 0.32 } }, 5, "foam", { d = 2 })
		s:ball("Head", { 0.9, 1.6, 0.9 }, { side * 1.2, 0.7, 0.3 }, "foam", { d = 1 })
		s:tube("Head", { { side * 0.1, 0.32, -0.94 }, { side * 0.44, 0.24, -0.84 } }, 0.12, 0.08, "dark", { d = 2, shadow = false })
	end)
	s:eyes("Head", { 0.5, 1.4, -0.97 }, { 0.5, 0.52 }, "eye", { tilt = 4, turn = 18, on = "full" })
	s:mask("Head", { 1.9, 1.7, 0.9 }, { 0, 1.24, -0.6 }, { glow = "glow" })
	-- a goatee cut like a wood shaving
	s:curve("Head", { { 0, -0.2, -0.75, 0.4 }, { 0, -0.7, -0.9, 0.44 }, { 0, -1.1, -1.3, 0.34 }, { 0, -0.8, -1.6, 0.2 } }, 3, "foam")
	s:bone("Nails", "Head", { 0.1, 0.3, -0.92 })
	for i = -1, 1 do
		s:cyl("Nails", 0.09, 0.8, { i * 0.2, 0, -0.3 }, "brass", { mat = "metal", rot = { 84 + i * 6, i * -14, 0 }, d = 2, shadow = false })
	end
	s:cyl("Head", 0.2, 1.7, { 1.24, 1.5, -0.3 }, "coral", { rot = { 70, 6, 0 }, d = 2 })
	s:cone("Head", 0.1, 0.3, { 1.32, 1.8, -1.08 }, "moon", { rot = { -110, 6, 0 }, d = 3 })
	-- shavings down his back
	for i = -1, 1 do
		s:curve("Head", { { i * 0.6, 1.8, 0.8, 0.9 }, { i * 0.8, 0.4, 1.25, 0.9 }, { i * 0.9, -0.9, 1.3, 0.7 }, { i * 1.3, -1.6, 1.6, 0.4 } }, 4, "foam", { d = 2 })
	end

	-- the hat: a boat upside down, half built. Planks on one side, bare ribs on the other
	s:bone("Hat", "Head", { 0, 2.45, 0.2 }, { 9, 0, 5 })
	-- a spot on the hull: x along the boat, turn = 0 at the edge, 90 on the keel
	local function hull(x: number, turn: number, side: number, thick: number): { number }
		local k = math.sqrt(math.max(0, 1 - (x / 4.7) ^ 2))
		return { x, 0.75 - 0.85 * k + 2.9 * k * math.sin(math.rad(turn)), side * 1.75 * k * math.cos(math.rad(turn)), thick }
	end
	for side = -1, 1, 2 do
		s:curve("Hat", { hull(-4.6, 0, side, 0.3), hull(-2.6, 0, side, 0.46), hull(0, 0, side, 0.5), hull(2.6, 0, side, 0.46), hull(4.6, 0, side, 0.3) }, 5, "wood", { d = if side < 0 then 1 else 2 })
		for i, turn in { 20, 44, 68 } do
			s:curve("Hat", { hull(-4.5, turn, side, 0.4), hull(-3.2, turn, side, 0.95), hull(-1.4, turn, side, 1.06), hull(0.3, turn, side, 0.96) }, 3, if i == 2 then "woodDark" else "wood", { d = if side < 0 then 1 else 2 })
		end
	end
	s:curve("Hat", { hull(-4.7, 90, 0, 0.34), hull(-3.4, 90, 0, 0.5), hull(0, 90, 0, 0.58), hull(3.4, 90, 0, 0.5), hull(4.7, 90, 0, 0.34) }, 5, "woodDark")
	for i, x in { 1.0, 2.1, 3.2 } do
		s:curve("Hat", { hull(x, 0, -1, 0.26), hull(x, 45, -1, 0.32), hull(x, 78, 0, 0.36), hull(x, 45, 1, 0.32), hull(x, 0, 1, 0.26) }, 5, "wood", { d = if i == 2 then 1 else 2 })
	end
	-- a lamp under the ribs
	s:ball("Hat", { 1.9, 1.5, 1.6 }, { 1.1, 0.8, 0 }, "coatDark", { d = 2 })
	s:ball("Hat", { 0.5, 0.62, 0.5 }, { 2.6, 0.7, -0.1 }, "glow", { mat = "neon", shadow = false })
	s:sway({ "Hat" }, { stiff = 90, damp = 9, lift = 5, wind = 1 })

	-- the sea at his feet: four breaking waves that chase each other round him
	s:bone("Tide", "Root", { 0, 0, 0 })
	s:bone("Mound", "Tide", { 0, 0, 0 })
	s:ball("Mound", { 8.2, 3.4, 8.2 }, { 0, 0.1, 0 }, "deep")
	-- a pillar of water, under the floor until the sea lifts him
	s:cyl("Mound", 6.2, 12, { 0, -5.9, 0 }, "deep")
	for i = 0, 2 do
		local pts = {}
		for k = 0, 4 do
			local a = i * 2.09 + k * 0.9
			pts[k + 1] = { 3.1 * math.sin(a), 0.4 - k * 2.8, 3.1 * math.cos(a), 1.1 }
		end
		s:curve("Mound", pts, 5, if i == 0 then "foam" else "sea", { d = 2 })
	end
	for i = 1, 4 do
		local name = "Swell" .. i
		s:bone(name, "Tide", { 0, 0, 0 }, { 0, i * 90, 0 })
		local function at(turn: number, r: number, y: number, w: number): { number }
			local a = math.rad(turn)
			return { -r * math.sin(a), y, -r * math.cos(a), w }
		end
		s:curve(name, { at(-52, 2.9, 0.9, 1.5), at(-26, 3.5, 1.2, 2.3), at(0, 4.0, 1.9, 2.7), at(22, 4.3, 3.1, 2.3), at(40, 4.4, 4.3, 1.7) }, 4, { "deep", "deep", "sea" })
		s:curve(name, { at(38, 4.4, 4.2, 1.7), at(54, 4.5, 4.7, 1.3), at(68, 4.6, 4.2, 0.95), at(68, 4.6, 3.3, 0.6), at(58, 4.6, 3.1, 0.36) }, 4, "sea", { d = 1 })
		-- the white edge
		s:curve(name, { at(8, 4.0, 3.3, 0.5), at(30, 4.3, 4.7, 0.95), at(50, 4.5, 5.5, 1.15), at(68, 4.7, 5.0, 1.0), at(77, 4.7, 4.0, 0.6) }, 3, "foam")
		for k, p in { { 24, 3.9, 4.7, 0.6 }, { 58, 4.2, 5.7, 0.8 }, { 80, 4.8, 3.5, 0.5 } } do
			local spot = at(p[1], p[2], p[3], 0)
			s:ball(name, { p[4], p[4], p[4] }, { spot[1], spot[2], spot[3] }, "foam", { d = if k == 2 then 2 else 3 })
		end
	end

	-- the paper moon
	s:bone("Moon", "Root", { -5.6, 14.6, 1.6 }, { 0, 0, -14 })
	s:curve("Moon", { { 0.9, 1.9, 0, 0.16 }, { -0.5, 1.5, 0, 0.8 }, { -1.1, 0.2, 0, 1.25 }, { -0.5, -1.2, 0, 0.8 }, { 0.9, -1.7, 0, 0.16 } }, 6, "moon", { shadow = false })
	s:curve("Moon", { { 0.5, 1.5, 0, 0.1 }, { -0.3, 1.1, -0.3, 0.26 }, { -0.62, 0.2, -0.5, 0.34 }, { -0.3, -0.9, -0.3, 0.26 }, { 0.5, -1.35, 0, 0.1 } }, 4, "moon", { mat = "neon", shadow = false, d = 2 })
	s:cyl("Moon", 0.36, 0.5, { -0.62, -1.62, 0 }, "brass", { mat = "metal" })

	-- the anchor he uses for everything
	s:bone("Anchor", "HandR", { 0, -0.1, 0 }, { -46.2, 61.6, 62.7 })
	s:cyl("Anchor", 0.62, 6.6, { 0, -1.2, 0 }, "iron", { mat = "metal" })
	s:cyl("Anchor", 0.5, 3.7, { 0, 0.95, 0 }, "woodDark", { rot = { 90, 0, 0 } })
	s:cyl("Anchor", 0.78, 0.4, { 0, 0.95, 1.5 }, "brass", { mat = "metal", rot = { 90, 0, 0 }, d = 2 })
	s:cyl("Anchor", 0.78, 0.4, { 0, 0.95, -1.5 }, "brass", { mat = "metal", rot = { 90, 0, 0 }, d = 2 })
	s:curve("Anchor", { { -2.9, -2.4, 0, 0.5 }, { -2.3, -3.7, 0, 0.8 }, { 0, -4.8, 0, 1.0 }, { 2.3, -3.7, 0, 0.8 }, { 2.9, -2.4, 0, 0.5 } }, 5, "iron", { mat = "metal" })
	s:mirror(function(side)
		s:cone("Anchor", 0.8, 1.7, { side * 2.75, -2.9, 0 }, "iron", { mat = "metal", rot = { 0, 0, side * 24 } })
	end)
	s:curve("Anchor", { { -0.42, 2.3, 0, 0.2 }, { -0.55, 2.8, 0, 0.22 }, { 0, 3.3, 0, 0.22 }, { 0.55, 2.8, 0, 0.22 }, { 0.42, 2.3, 0, 0.2 } }, 5, "brass", { mat = "metal", d = 2 })
	for i, p in { { 0.24, -4.2, -0.42, 0.5 }, { -0.9, -4.2, -0.36, 0.4 }, { 1.6, -3.9, 0.36, 0.44 } } do
		s:cone("Anchor", p[4] * 0.6, p[4], { p[1], p[2], p[3] }, if i == 2 then "coral" else "foam", { rot = { if p[3] < 0 then -80 else 80, 0, 0 }, d = 2 })
	end
	for i, y in { 0.35, -0.05, -0.45 } do
		s:cyl("Anchor", 0.84, 0.3, { 0, y, 0 }, "rope", { rot = { 6 * i, 0, 8 }, d = 2 })
	end
	s:trail("Anchor", { 0, -1.7, 0 }, { 0, -4.9, 0 }, "glow")

	s:socket("Hand", "HandR", { 0, -0.4, 0 })
	s:socket("Left", "HandL", { 0, -0.2, 0 })
	s:socket("Pulley", "Chest", { -2.3, 4.4, 0.2 })
	s:socket("Moon", "Moon", { -0.6, -1.8, 0 })
	s:socket("Head", "Anchor", { 0, -4.7, 0 })
	s:socket("Mouth", "Head", { 0, 0.3, -1.1 })
	s:socket("Top", "Head", { 0, 5.4, 0 })

	-- ───── clips ─────
	local J = Moves.join
	local function act(rows: { any }): any
		return Moves.act(s, rows, { Anchor = { 0, 0, 172 } })
	end
	-- which way the anchor's head points in the world: rx 0 = down, 90 = forward, 180 = up, -90 = back; rz tips it to his right
	local function point(rx: number, ry: number, rz: number): any
		return { hold = { Anchor = { rx, ry, rz } } }
	end
	-- the four waves lifted together
	local function swell(y: number): any
		local out: any = { Core = { 0, 0, 0, 0, math.clamp(y * 0.16, -0.5, 0.4), 0 }, Mound = { 0, 0, 0, 0, y * 0.8, 0 } }
		for i = 1, 4 do
			out["Swell" .. i] = { 0, 0, 0, 0, y, 0 }
		end
		return out
	end
	local function moon(x: number, y: number, z: number, tilt: number?): any
		return { put = { Moon = { x, y, z, 0, 0, tilt or -14 } } }
	end
	-- the sea keeps turning whatever he does
	local function sea(length: number, quarters: number, keys: any): any
		keys.Tide = { { 0, 0, 0, 0 }, { length, 0, quarters * 90, 0, e = "lin" } }
		return keys
	end
	local function rolling(y: number, period: number): { any }
		return { { "Swell1", "y", y, period }, { "Swell2", "y", y, period, 0.3 }, { "Swell3", "y", y, period, 0.6 }, { "Swell4", "y", y, period, 0.85 } }
	end
	local function with(list: { any }, more: { any }): { any }
		for _, wave in more do
			table.insert(list, wave)
		end
		return list
	end

	local tug = J(swell(0.9), moon(-5.5, 13.0, 1.4, -20), { Hips = { 0, 4, -2, 0, 0.4 }, Chest = { -4, 8, -4 }, Head = { 22, 24, 0 }, L = { -3.1, 7.2, -2.4 } })
	local deep = J(swell(1.7), moon(-5.4, 11.6, 1.2, -26), { Hips = { 0, 6, -3, 0, 0.9 }, Chest = { -8, 12, -6 }, Head = { 12, 30, 0 }, L = { -2.9, 5.7, -2.2 } })
	s:clip("idle", {
		length = 7.2, loop = true,
		waves = with(rolling(0.34, 1.8), {
			{ "Hips", "y", 0.2, 3.6 }, { "Hips", "rz", 1.6, 3.6, 0.2 }, { "Chest", "rx", 2, 3.6, 0.1 }, { "Head", "rz", 2.4, 3.6, 0.85 }, { "Moon", "y", 0.4, 3.6, 0.3 }, { "Moon", "rz", 5, 3.6, 0.1 }, { "Nails", "rz", 9, 1.2 }, { "Core", "y", 0.14, 1.8 }, { "Core", "rz", 7, 1.8, 0.2 },
			{ "ArmR", "rx", 2, 3.6, 0.4 },
		}),
		keys = sea(7.2, 2, act({
			{ 0, {} }, { 2.2, {} }, { 2.55, J(tug, { L = { -3.5, 9.6, -2.4 }, Head = { 20, 24, 0 } }, moon(-5.6, 14.6, 1.6), swell(0)) }, { 2.8, tug, "back" }, { 3.1, J(tug, { L = { -3.4, 9.4, -2.4 } }) }, { 3.4, deep, "back" },
			-- measures the sea with one look, and nods
			{ 4.1, deep }, { 4.4, J(deep, { Head = { -14, -10, 0 }, Chest = { -10, -4, 0 } }) }, { 5.0, J(deep, { Head = { -14, -14, 0 }, Chest = { -10, -4, 0 } }) }, { 5.15, J(deep, { Head = { -2, -8, 0 }, Chest = { -8, -4, 0 } }) }, { 5.3, J(deep, { Head = { -14, -8, 0 }, Chest = { -8, -4, 0 } }) },
			{ 5.75, J({ L = { -3.7, 10.4, -2.0 }, Head = { 8, 16, 0 }, Hips = { 0, 0, 0, 0, -0.2 } }, moon(-5.7, 15.4, 1.7, -8), swell(-0.5)), "out" }, { 6.4, {} }, { 7.2, {} },
		})),
		faces = { { 0, "open" }, { 1.3, "blink" }, { 1.44, "open" }, { 4.4, "angry" }, { 5.1, "happy" }, { 5.8, "open" } }, cues = { { 2.8, "creak" }, { 3.4, "creak" } },
	})

	-- rows himself along with the anchor
	s:clip("walk", {
		length = 1.6, loop = true,
		waves = with(rolling(0.7, 0.8), { { "Hips", "y", 0.4, 0.8 }, { "Head", "rx", 3, 0.8, 0.3 }, { "Moon", "y", 0.6, 1.6, 0.4 }, { "Moon", "rz", 9, 1.6 }, { "Nails", "rz", 9, 0.8 } }),
		keys = sea(1.6, 2, act({
			{ 0, J({ Hips = { -10, 6, 0 }, Chest = { -10, 14, -3 }, Head = { 16, -14, 0 }, R = { 4.6, 7.4, -4.0 }, L = { -3.6, 8.6, -1.4 } }, point(56, 0, 12), moon(-5.2, 14.4, 3.6)) },
			{ 0.4, J({ Hips = { -14, 0, 3 }, Chest = { -14, 0, 3 }, Head = { 22, 0, 0 }, R = { 4.8, 6.6, -1.2 }, L = { -3.6, 8.8, -1.8 } }, point(2, 0, 10), moon(-5.2, 14.4, 4.0)), "lin" },
			{ 0.8, J({ Hips = { -10, -8, 4 }, Chest = { -8, -16, 5 }, Head = { 14, 18, 0 }, R = { 4.8, 7.2, 1.6 }, L = { -3.4, 9.0, -2.6 } }, point(-52, 0, 12), moon(-5.2, 14.4, 3.6)), "lin" },
			{ 1.2, J({ Hips = { -8, 0, -2 }, Chest = { -6, 0, -4 }, Head = { 12, 0, 0 }, R = { 5.4, 9.4, -1.6 }, L = { -3.6, 8.8, -2.0 } }, point(10, 0, 64), moon(-5.2, 14.4, 3.2)) },
			{ 1.6, J({ Hips = { -10, 6, 0 }, Chest = { -10, 14, -3 }, Head = { 16, -14, 0 }, R = { 4.6, 7.4, -4.0 }, L = { -3.6, 8.6, -1.4 } }, point(56, 0, 12), moon(-5.2, 14.4, 3.6)) },
		})), cues = { { 0.1, "splash" } },
	})

	-- throws the anchor like a fishing line and winds the chain back in
	local GONE = { put = { Anchor = { 0, -60, 0 } } }
	local cocked = { Hips = { 10, -28, 0, 0.3, 0.6, 0.9 }, Chest = { 18, -34, 8 }, Head = { -6, 54, 0 }, R = { 4.4, 10.6, 2.8 }, L = { -2.8, 9.8, -4.2 } }
	local cast = { Hips = { -22, 22, 0, -0.2, -0.7, -2.0 }, Chest = { -28, 28, 0 }, Head = { 34, -44, 0 }, R = { 1.8, 8.2, -6.6 }, L = { -3.8, 7.2, 1.6 } }
	local function reel(side: number, back: number): any
		return { Hips = { 8 + back, side * 14, side * 4, 0, -0.4, back * 0.06 }, Chest = { 4, side * 18, side * 4 }, Head = { -6, side * -20, 0 }, R = if side > 0 then { 1.4, 7.4, -5.2 } else { 2.8, 6.4, -0.6 }, L = if side > 0 then { -1.8, 6.4, -0.8 } else { -1.0, 7.4, -5.0 } }
	end
	s:clip("attack1", {
		length = 2.5, hit = 1.1, waves = rolling(0.4, 0.8),
		keys = sea(2.5, 4, act({
			{ 0, {} }, { 0.26, J({ Hips = { -4, -20, 0, 0.2, -0.6 }, Chest = { -8, -26, 4 }, Head = { 0, 40, 0 }, R = { 4.6, 5.6, 1.2 }, L = { -2.6, 7.6, -3.6 } }, point(-30, 0, 20), swell(-0.6)), "out" }, { 0.56, J(cocked, point(-118, 0, 6), swell(0.5)), "out" }, { 0.8, J(cocked, point(-104, 0, 2), swell(0.8), { Hips = { 13, -30, 0, 0.3, 0.7, 1.2 } }) },
			{ 0.97, J(cocked, point(-92, 0, 0), swell(1.2), { Hips = { 16, -32, 0, 0.3, 0.8, 1.6 }, Chest = { 24, -36, 8 } }) }, { 1.03, J(cast, { R = { 3.2, 12.0, -3.4 }, Chest = { -6, 0, 0 } }, point(-196, 0, 0)), "in" }, { 1.06, J(cast, point(-250, 0, 0)), "lin" }, { 1.07, J(cast, GONE), "lin" },
			{ 1.18, J(cast, GONE, { Hips = { -26, 24, 0, -0.2, -0.9, -2.3 } }), "out" }, { 1.38, J(reel(1, 0), GONE) }, { 1.54, J(reel(-1, 14), GONE), "back" }, { 1.68, J(reel(1, 6), GONE) }, { 1.82, J(reel(-1, 20), GONE), "back" }, { 1.83, J(reel(-1, 20), { R = { 3.4, 7.6, -1.0 } }, point(70, 0, 0)), "lin" },
			{ 2.0, J({ Hips = { 10, -14, 0, 0, 0, 0.8 }, Chest = { 8, -14, 0 }, R = { 5.4, 9.6, -0.4 } }, point(-150, 0, 20), swell(0.6)), "out" }, { 2.4, J(point(-188, 0, 8), {}) }, { 2.41, {}, "hold" },
		})),
		faces = { { 0, "open" }, { 0.5, "angry" }, { 1.9, "happy" }, { 2.3, "open" } }, cues = { { 0.5, "creak" }, { 1.0, "swoosh" }, { 1.1, "crash" }, { 1.54, "clank" }, { 1.82, "clank" } },
	})

	-- hooks the moon with the anchor and drags it down. The sea has to follow
	local function hook(k: number, lean: number): any
		-- k: 0 = the moon is high, 1 = it is under his arm
		return J(swell(k * 2), moon(-6.2 + 4.6 * k, 13.4 - 6.4 * k, -2.0 - 2.6 * k, -20 - 40 * k), {
			Root = { 0, 0, 0, 0, 1.6 * k, 0 }, Hips = { 6 - 10 * k, 16 - lean * 0.6, -lean * 0.4, lean * 0.04, -0.6 * k }, Chest = { 10 - 26 * k, 20 - lean, -lean * 0.5 }, Head = { 14 - 22 * k, 14 + lean * 0.5, 0 },
			R = { 1.4 + 1.2 * k + lean * 0.05, 9.2 - 3.4 * k, -4.2 + 1.2 * k }, L = { -2.6 + 1.0 * k, 9.8 - 4.2 * k, -3.9 }, tie = { links = { "Anchor" }, to = "Moon" },
		})
	end
	local wide = J(swell(3.4), moon(-6.4, 24, 1.6), { Root = { 0, 0, 0, 0, 4.2, 0 }, Hips = { 8, 0, 0 }, Chest = { 20, 0, 0 }, Head = { 26, 0, 0 }, R = { 6.0, 11.0, -0.4 }, L = { -5.8, 11.4, -0.4 } }, point(-180, 0, 24))
	local high: { any } = { { 0, {} }, { 0.3, J({ Hips = { -6, -10, 0, 0, -0.7 }, Chest = { -10, -14, 0 }, Head = { 20, 30, 0 }, R = { 4.4, 6.4, -2.4 } }, point(-150, 0, 30), swell(-0.5)), "out" }, { 0.55, hook(0, 0), "back" } }
	for i, pull in { { 0.72, 0.02, 24 }, { 0.92, 0.3, 30 }, { 1.12, 0.26, 4 }, { 1.36, 0.6, 32 }, { 1.58, 0.55, 4 }, { 1.84, 0.88, 32 }, { 2.05, 0.86, 8 } } do
		table.insert(high, { pull[1], hook(pull[2], pull[3]), if i % 2 == 0 then "back" else nil })
	end
	for i = 0, 3 do
		table.insert(high, { 2.17 + i * 0.1, J(hook(1, if i % 2 == 0 then 12 else 7), { Root = { 0, 0, 0, 0, 1.4 - i * 0.2, 0 } }) })
	end
	table.insert(high, { 2.6, wide, "in" })
	table.insert(high, { 2.75, J(wide, { Root = { 0, 0, 0, 0, 5.0, 0 }, Chest = { 26, 0, 0 } }), "out" })
	table.insert(high, { 3.3, J(wide, { Root = { 0, 0, 0, 0, 4.4, 0 }, Chest = { 16, 0, 0 } }, swell(2.8), moon(-6.2, 21, 1.6)) })
	table.insert(high, { 3.8, J({ Root = { 0, 0, 0, 0, 0.4, 0 }, Hips = { -4, 0, 0, 0, -0.4 }, Chest = { -8, 0, 0 } }, swell(0.4), moon(-5.8, 16.4, 1.6)) })
	table.insert(high, { 4.4, {} })
	s:clip("attack2", {
		length = 4.5, hit = 2.6, waves = rolling(0.5, 0.7), keys = sea(4.5, 8, act(high)), faces = { { 0, "angry" }, { 2.56, "happy" }, { 3.6, "open" } },
		cues = { { 0.55, "clank" }, { 0.92, "creak" }, { 1.36, "creak" }, { 1.84, "creak" }, { 2.6, "crash" } },
	})

	-- stirs the sea like soup
	local plunge = { Hips = { -14, 0, 0, 0, -0.7, -0.6 }, Chest = { -22, 0, 0 }, Head = { 26, 0, 0 }, R = { 1.5, 6.6, -5.0 }, L = { -0.4, 8.0, -4.6 } }
	local stir: { any } = {
		{ 0, {} }, { 0.3, J({ Hips = { 4, -10, 0, 0, -0.4 }, Chest = { 4, -14, 0 }, R = { 5.0, 8.6, -2.6 }, L = { -1.4, 8.6, -3.4 } }, point(-90, 0, 40)), "out" }, { 0.62, J({ Root = { 0, 0, 0, 0, 1.6, 0 }, Hips = { 10, 0, 0 }, Chest = { 18, -6, 0 }, Head = { 10, 0, 0 }, R = { 2.7, 11.8, -3.6 }, L = { 0.8, 11.2, -3.8 } }, point(-10, 0, 6), swell(1)), "out" },
		{ 0.97, J({ Root = { 0, 0, 0, 0, 2.6, 0 }, Hips = { 14, 0, 0, 0, 0, 0.6 }, Chest = { 22, -6, 0 }, Head = { 12, 0, 0 }, R = { 2.7, 12.2, -3.6 }, L = { 0.8, 11.6, -3.4 } }, point(-16, 0, 4), swell(1.8)) }, { 1.1, J(plunge, point(16, 0, 0), swell(-0.8)), "in" },
	}
	for i = 1, 20 do
		local a = i * 1.571
		table.insert(stir, {
			1.1 + i * 0.125, J(plunge, point(16 + 20 * math.cos(a), 0, 24 * math.sin(a)), swell(0.4 + 0.5 * math.sin(a * 0.5)), {
				Hips = { -14 - 5 * math.cos(a), 8 * math.sin(a), 6 * math.sin(a), 0.4 * math.sin(a), -0.7, -0.6 }, Chest = { -22 - 4 * math.cos(a), 14 * math.sin(a), 0 }, R = { 1.3 + 1.5 * math.sin(a), 6.6, -4.9 - 1.0 * math.cos(a) }, L = { -0.4 + 1.2 * math.sin(a), 8.0, -4.5 - 0.7 * math.cos(a) },
			}), "lin",
		})
	end
	table.insert(stir, { 3.85, J({ Hips = { 8, -10, 0 }, Chest = { 12, -12, 0 }, Head = { 4, 10, 0 }, R = { 4.6, 10.4, -2.4 } }, point(10, 0, 70)), "out" })
	table.insert(stir, { 4.25, {} })
	s:clip("attack3", {
		length = 4.3, hit = 1.1, waves = rolling(0.4, 0.5), keys = sea(4.3, 14, act(stir)), faces = { { 0, "open" }, { 0.6, "angry" }, { 3.6, "happy" }, { 4.1, "open" } },
		cues = { { 0.6, "creak" }, { 1.1, "splash" }, { 1.6, "swoosh" }, { 2.1, "swoosh" }, { 2.6, "swoosh" }, { 3.1, "swoosh" }, { 3.8, "splash" } },
	})

	-- finisher: three blows, three waves. For the last one the sea lifts him as high as a mast
	local function raise(y: number, side: number): any
		return J(swell(y * 0.55), { Root = { 0, 0, 0, 0, y, 0 }, Hips = { 14, side * -14, 0, 0, 0, 0.8 }, Chest = { 24, side * -18, side * 6 }, Head = { -12, side * 26, 0 }, R = { 4.6, 11.0, 1.4 }, L = { 1.8, 11.4, -1.6 } }, point(-112, 0, 4))
	end
	local function smash(low: number): any
		return J(swell(-low), { Hips = { -20, 6, 0, 0, -low, -1.0 }, Chest = { -34, 8, 0 }, Head = { 34, -8, 0 }, R = { 1.6, 5.4, -5.6 }, L = { -0.2, 6.6, -5.0 } }, point(-300, 0, 0))
	end
	local lifted = J(raise(9, 1), moon(-4.6, 11.4, 2.4, -20))
	s:clip("attack4", {
		length = 4.5, hit = 1.1, waves = rolling(0.4, 0.8),
		keys = sea(4.5, 9, act({
			{ 0, {} }, { 0.3, J({ Hips = { -8, -10, 0, 0, -0.8 }, Chest = { -12, -10, 0 }, Head = { 14, 14, 0 }, R = { 4.6, 6.2, -1.0 } }, point(-60, 0, 20), swell(-0.7)), "out" }, { 0.66, raise(2.2, 1), "out" }, { 0.97, J(raise(3, 1), { Hips = { 18, -18, 0, 0, 0, 1.2 } }) }, { 1.1, smash(0.8), "in" }, { 1.2, J(smash(0.4), {}), "out" }, { 1.28, smash(0.7) },
			{ 1.56, J(raise(3, -1), { R = { 3.4, 11.4, 1.0 } }), "out" }, { 1.77, J(raise(3.8, -1), { R = { 3.4, 11.4, 1.4 }, Hips = { 18, 16, 0, 0, 0, 1.2 } }) }, { 1.9, smash(0.8), "in" }, { 2.0, J(smash(0.4), {}), "out" },
			{ 2.36, lifted, "out" }, { 2.57, J(lifted, { Root = { 0, 0, 0, 0, 10.4, 0 }, Hips = { 22, -20, 0, 0, 0, 1.4 }, Chest = { 30, -20, 6 } }), "out" }, { 2.7, J(smash(1.4), { Chest = { -40, 8, 0 } }), "in" }, { 2.8, J(smash(0.7), {}), "out" }, { 2.92, smash(1.2), "in" }, { 3.4, J(smash(0.9), { Head = { 10, 0, 0 } }) },
			{ 3.9, J({ Hips = { -2, 0, 0, 0, -0.3 }, Chest = { -4, 0, 0 }, R = { 5.4, 9.2, -1.4 } }, point(-200, 0, 20)) }, { 4.4, point(-188, 0, 8) }, { 4.41, {}, "hold" },
		})),
		faces = { { 0, "angry" }, { 3.1, "blink" }, { 3.9, "open" } }, cues = { { 0.6, "creak" }, { 1.1, "crash" }, { 1.9, "crash" }, { 2.3, "swoosh" }, { 2.7, "crash" } },
	})

	-- an old boat drifts in upside down. Then somebody looks out from under it
	local function under(y: number, turn: number, tilt: number): any
		return J(moon(-5.6, 14.6, 4), { Root = { 0, turn, 0, 0, y, 0 }, Hat = { -9, 0, -5 + tilt }, R = { 3.4, 5.4, -1 }, L = { -3.4, 5.4, -1 } }, point(0, 0, 0))
	end
	s:clip("intro", {
		length = 5.2, fade = 0, waves = rolling(0.4, 0.9),
		keys = sea(5.2, 8, act({
			{ 0, under(-12.4, 150, 6) }, { 0.4, under(-12.1, 120, -6) }, { 0.8, under(-12.5, 84, 5) }, { 1.2, under(-12.2, 46, -4) }, { 1.6, under(-12.4, 14, 3) }, { 1.9, under(-12.6, 0, 0) },
			-- peeps out, looks left, looks right
			{ 2.1, J(under(-10.5, 0, 0), { Hat = { 14, 0, -5 } }), "back" }, { 2.35, J(under(-10.5, 0, 0), { Hat = { 14, 0, -5 }, Head = { 0, 28, 0 } }) }, { 2.7, J(under(-10.5, 0, 0), { Hat = { 14, 0, -5 }, Head = { 0, -28, 0 } }) }, { 2.95, under(-12.4, 0, 0), "in" },
			{ 3.2, J(wide, { Root = { 0, 0, 0, 0, 5, 0 }, put = { Moon = { -4.6, 6, 3.4, 0, 0, -14 } } }), "out" }, { 3.45, J(wide, { Root = { 0, 0, 0, 0, 4.2, 0 }, put = { Moon = { -4.6, 7, 3.4, 0, 0, -14 } } }) },
			{ 3.7, J({ Hips = { -10, 0, 0, 0, -0.8 }, Chest = { -16, 0, 0 }, Head = { 20, 0, 0 }, L = { -3.2, 9.6, -2.6 } }, swell(-0.5), moon(-5.0, 9, 2.6)), "in" }, { 3.95, J({ Chest = { -4, 6, 0 }, L = { -3.0, 6.0, -2.4 } }, moon(-5.4, 12.4, 2)), "back" }, { 4.15, J({ L = { -3.5, 9.6, -2.6 } }, moon(-5.4, 12.6, 2)) }, { 4.4, J({ Chest = { -4, 6, 0 }, Head = { 10, 16, 0 }, L = { -3.0, 6.4, -2.4 } }, moon(-5.6, 15, 1.6)), "back" }, { 5.1, {} },
		})),
		faces = { { 0, "blink" }, { 2.08, "open" }, { 2.95, "blink" }, { 3.15, "angry" }, { 4.0, "happy" }, { 4.8, "open" } }, cues = { { 0.4, "creak" }, { 1.2, "creak" }, { 2.1, "creak" }, { 3.1, "crash" }, { 3.95, "clank" }, { 4.4, "clank" } },
	})
	local rage: { any } = { { 0, {} }, { 0.22, J({ Hips = { -10, 10, 0, 0, -0.9 }, Chest = { -20, 14, 0 }, Head = { 16, 0, 0 }, L = { -3.4, 9.8, -2.8 }, R = { 4.4, 6.4, -2.0 } }, point(-140, 0, 40), swell(-0.8)), "out" }, { 0.44, J(wide, { Root = { 0, 0, 0, 0, 2.6, 0 }, L = { -4.6, 6.2, -2.0 } }, moon(-5.0, 10.4, 1.4, -30)), "in" } }
	for i = 1, 12 do
		local side = if i % 2 == 0 then 1 else -1
		table.insert(rage, { 0.44 + i * 0.12, J(wide, { Root = { 0, side * 3, 0, 0, 2.6 + 0.3 * side, 0 }, L = { -4.6, 6.2 + side * 0.3, -2.0 }, Head = { 26, side * 7, side * 3 }, Hat = { side * 5, 0, side * 7 } }, swell(3.2 + 0.5 * side), moon(-5.0, 10.4 + side * 0.5, 1.4, -30)) })
	end
	table.insert(rage, { 2.12, J({ Hips = { -10, 0, 0, 0, -0.7 }, Chest = { -14, 0, 0 }, Head = { 18, 0, 0 }, R = { 4.6, 6.2, -2.6 } }, point(-184, 0, 4), swell(-0.6)), "in" })
	table.insert(rage, { 2.7, {} })
	s:clip("roar", { length = 2.8, waves = rolling(0.5, 0.5), keys = sea(2.8, 10, act(rage)), faces = { { 0, "angry" }, { 2.4, "open" } }, cues = { { 0.44, "crash" }, { 1.0, "creak" }, { 2.12, "stomp" } } })
	-- the hat comes off. He catches it and puts it back before anyone looks
	s:clip("stagger", {
		length = 1.4, fade = 0.03, waves = rolling(0.4, 0.5),
		keys = sea(1.4, 3, act({
			{ 0, {} }, { 0.1, J({ Hips = { 14, 12, 0, 0, 0, 1.2 }, Chest = { 22, 18, 0 }, Head = { 18, 16, -8 }, Hat = { 10, 0, 30, 1.0, 2.4, 0.6 }, L = { -4.8, 9.8, -2.4 }, R = { 6.2, 8.6, -0.4 } }, point(-170, 0, 40), swell(-0.8)), "out" },
			{ 0.32, J({ Hips = { 10, 8, 0, 0, 0, 1.1 }, Chest = { 10, 6, 0 }, Head = { 14, 0, 0 }, Hat = { 0, 0, -26, -0.4, 3.0, 0 }, L = { -3.0, 12.2, -1.6 } }, swell(-0.4)) }, { 0.52, J({ Hips = { 4, 4, 0, 0, 0, 0.6 }, Chest = { 4, 0, 0 }, Head = { 6, 0, 0 }, Hat = { 0, 0, 12, 0, 1.4, 0 }, L = { -2.9, 12.0, -1.6 } }) },
			{ 0.66, J({ Hips = { -6, 0, 0, 0, -0.4 }, Chest = { -8, 0, 0 }, Head = { -10, 0, 0, 0, -0.3, 0 }, Hat = { 0, 0, 0, 0, -0.5, 0 }, L = { -2.8, 10.8, -1.6 } }), "in" }, { 0.8, J({ Head = { 4, 10, 0 }, L = { -2.8, 11.2, -1.6 } }), "back" }, { 0.95, J({ Head = { 4, -14, 0 }, L = { -2.8, 11.2, -1.6 } }) }, { 1.35, {} },
		})),
		faces = { { 0, "hurt" }, { 0.66, "blink" }, { 0.85, "angry" }, { 1.25, "open" } }, cues = { { 0.05, "clank" }, { 0.66, "creak" } },
	})
	-- the rope runs through his fingers, the moon goes home, and he goes out with the tide. Only the boat stays
	local lying = { put = { Anchor = { 7.6, 0.7, -3.2, 0, 24, 90 }, Moon = { -5.6, 40, 1.6, 0, 0, -14 } } }
	local function sunk(y: number, tilt: number, hand: any): any
		return { Root = { 0, 0, 0, 0, y, 0 }, Hat = { -9, 0, -5 + tilt }, L = hand, R = { 3.4, 5.4, -1 }, put = { Anchor = { 7.6, 0.7 - y, -3.2, 0, 24, 90 }, Moon = { -5.6, 50, 1.6, 0, 0, -14 } } }
	end
	s:clip("fall", {
		length = 5, hold = true, waves = rolling(0.3, 1.1),
		keys = sea(5, 5, act({
			{ 0, {} }, { 0.16, J({ Hips = { 12, 10, 0, 0, 0, 1 }, Chest = { 20, 14, 0 }, Head = { 20, 0, 0 }, Hat = { 0, 0, 12, 0, 0.6, 0 } }, swell(-0.8)), "out" }, { 0.5, J({ Hips = { -8, 14, 0, 0, -0.8 }, Chest = { -14, 16, 0 }, Head = { 20, 20, 0 }, L = { -3.2, 9.8, -2.6 } }, swell(-1), moon(-5.6, 15.4, 1.6)) },
			-- pulls; the moon does not come
			{ 0.74, J({ Hips = { -10, 16, 0, 0, -1.2 }, Chest = { -20, 20, 0 }, Head = { 26, 20, 0 }, L = { -3.0, 7.4, -2.6 } }, swell(-1.2), moon(-5.6, 15.2, 1.6)), "back" }, { 0.96, J({ Hips = { -6, 14, 0, 0, -1.2 }, Chest = { -12, 16, 0 }, Head = { 26, 20, 0 }, L = { -3.2, 9.8, -2.6 } }, swell(-1.4), moon(-5.6, 16.0, 1.6)) }, { 1.2, J({ Hips = { -10, 16, 0, 0, -1.6 }, Chest = { -20, 20, 0 }, Head = { 28, 20, 0 }, L = { -3.0, 7.6, -2.6 } }, swell(-1.8), moon(-5.6, 16.0, 1.6)), "back" },
			{ 1.6, J({ Hips = { 4, 10, 0, 0, -2 }, Chest = { 12, 14, -6 }, Head = { 30, 20, 0 }, L = { -4.0, 12.4, -1.8 }, R = { 5.8, 5.4, -2.4 } }, lying, swell(-2.4), { put = { Anchor = { 7.2, 3.4, -3.0, 0, 24, 120 }, Moon = { -5.6, 24, 1.6, 0, 0, -14 } } }), "in" },
			{ 1.8, J({ Hips = { 4, 10, 0, 0, -2.4 }, Chest = { 12, 14, -6 }, Head = { 30, 20, 0 }, L = { -4.0, 12.4, -1.8 }, R = { 5.8, 5.4, -2.4 } }, lying, swell(-2.6)), "in" },
			{ 2.4, J(sunk(-4, 6, { -4.2, 13.2, -1.8 }), { Hips = { 0, 6, 0, 0, -2.4 }, Chest = { 6, 8, 0 }, Head = { 26, 10, 0 } }, swell(-3)) }, { 3.1, J(sunk(-9.4, -6, { -3.4, 13.4, -1.8 }), { Hips = { 0, 0, 0, 0, -1.2 }, Head = { 10, 0, 0 } }, swell(-3.4)) },
			{ 3.6, sunk(-12.4, 5, { -3.3, 13.2, -1.9 }) }, { 4.0, sunk(-12.2, -5, { -3.3, 13.2, -1.9 }) }, { 4.4, sunk(-12.6, 3, { -3.4, 12.2, -2.0 }) }, { 5, sunk(-12.5, 0, { -3.4, 10, -2.0 }) },
		})),
		faces = { { 0, "hurt" }, { 0.5, "open" }, { 1.6, "hurt" }, { 2.6, "blink" } }, cues = { { 0.05, "clank" }, { 0.74, "creak" }, { 1.2, "creak" }, { 1.8, "clank" }, { 3.6, "splash" }, { 4.0, "creak" } },
	})
	Moves.settle(s)

	-- ───── aura: the rope to the moon, spray off the four waves, a fish that jumps them, and a floor that will not dry ─────
	s:aura(function(d, t, c)
		local p, floor = c.power, c.root * CFrame.new(0, 0.12, 0)
		local moon, pulley, hand = c.socket("Moon").Position, c.socket("Pulley").Position, c.socket("Left").Position
		if (moon - pulley).Magnitude < 22 then
			d:beam(moon, pulley, 0.16, ROPE, 1, "smooth")
			d:beam(pulley, hand, 0.16, ROPE, 1, "smooth")
			d:beam(hand, hand + Vector3.new(0.3 * math.sin(t * 2), -1.7, 0.2), 0.14, ROPE, 1, "smooth")
		end
		for i = 1, 4 do
			local tip = c.bone("Swell" .. i) * CFrame.new(-4.3, 5.2, -1.8)
			for k = 1, if c.low then 1 else 3 do
				local age = (t * 1.1 + i * 0.27 + k * 0.333) % 1
				d:ball(tip * CFrame.new(-1.6 * age * (0.6 + k * 0.3), 1.4 * math.sin(age * 3.14) - 4.6 * age * age, -0.6 * k * age), 0.5 * (1 - age) + 0.08, if k == 2 then SEA else FOAM, 0.85 * p, "smooth")
			end
		end
		for i = 0, 2 do
			local age = (t * 0.3 + i / 3) % 1
			d:ring(floor, 4.6 + 6 * age, 0.6 * (1 - age) + 0.1, SEA, 0.55 * (1 - age) * p, 360)
		end
		d:disc(floor * CFrame.new(0, -0.05, 0), 6.4 + 0.3 * math.sin(t * 1.4), DEEP, 0.5 * p, 360)
		-- the fish
		local jump = (t % 3.4) / 0.9
		if jump < 1 then
			local at = floor * CFrame.Angles(0, math.floor(t / 3.4) * 2.1, 0) * CFrame.new(-4.5 + 9 * jump, 7.4 * math.sin(jump * 3.14) - 0.6, -7.2) * CFrame.Angles(0, 0, 1.1 * math.cos(jump * 3.14))
			d:ball(at, Vector3.new(1.9, 0.8, 0.5), LIGHT, 0.95 * p, "smooth")
			d:ball(at * CFrame.new(-1.05, 0, 0) * CFrame.Angles(0, 0, 0.5), Vector3.new(0.7, 0.9, 0.14), SEA, 0.95 * p, "smooth")
		end
		for i = 1, if c.low then 2 else 5 do
			local a = t * 0.5 + i * 1.257
			d:ball(moon + Vector3.new(2.6 * math.cos(a), 1.6 + 2.2 * math.sin(a * 1.3), 1.6 * math.sin(a)), 0.2 + 0.1 * math.sin(t * 3 + i), MOON, 0.9 * p)
		end
		d:light(moon + Vector3.new(0, 1.6, 0), MOON, 16, 0.3 * p)
		d:light(c.bone("Core").Position, SEA, 12, 0.22 * p)
	end)
end
