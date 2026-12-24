--!strict
-- Aurora Caster: a hooded painter who mixes northern light on a palette of ice. Her long braids are dipped in the same colours.
-- Habit: paints one stroke in the air, leans back to judge it, and wipes it out.
local Kit = require(script.Parent.Parent.Parent.Kit)
local Moves = require(script.Parent.Parts.moves)
local Human = require(script.Parent.Parts.human)
local Ease = Kit.Ease

local GREEN, TEAL, VIOLET, PALE = Color3.fromHex("5FD8A0"), Color3.fromHex("56C8E8"), Color3.fromHex("8E6BE8"), Color3.fromHex("9AD0BC")

return function(s: Kit.Builder)
	s:palette({
		skin = "7E5442", shade = "452C28", robe = "222C50", robeDeep = "141A30", lining = "34457A", fur = "A7AFC0", silver = "A9AFC0", gold = "C99A4A",
		hair = "C9CCD6", eye = "7FE3C4", glow = "A6F5DC", green = "4FB98A", teal = "4AA6C6", violet = "7C5CD0", ice = "9FCDE2", wood = "3E2C2A", ink = "120F18",
	})
	s.info.height, s.info.radius = 5.7, 1.6

	s:bone("Hips", "Root", { 0, 2.3, 0 })
	s:bone("Chest", "Hips", { 0, 0.62, 0 })
	s:bone("Neck", "Chest", { 0, 0.96, 0 })
	s:bone("Head", "Neck", { 0, 0.1, -0.04 })

	-- a long robe, split in front, with three painted stripes round the hem
	s:cone("Hips", 1.16, 3.3, { 0, -2.05, 0 }, "robe")
	for i, c in { "green", "teal", "violet" } do
		s:cyl("Hips", 2.18 - i * 0.17, 0.09, { 0, -1.98 + i * 0.27, 0 }, c, { mat = "foil", d = if i == 1 then 1 else 2 })
	end
	s:box("Hips", { 0.42, 2.0, 0.1 }, { 0, -0.95, -0.66 }, "lining", { rot = { -19, 0, 0 } })
	-- northern light painted on the skirt, one upright stroke next to the other
	for i = -5, 5 do
		local r, high = math.rad(i * 17), 0.55 + 0.5 * math.abs(math.sin(i * 1.1 + 0.6))
		local y = -1.5 + high / 2 + 0.12 * math.sin(i * 0.9)
		local out = 1.2 * (1.25 - y) / 3.3
		s:box("Hips", { 0.13, high, 0.05 }, { math.sin(r) * out, y, -math.cos(r) * out }, if i < -1 then "green" elseif i < 2 then "teal" else "violet", { mat = "foil", rot = { 19, -i * 17, 0 }, d = 2 })
	end
	s:ball("Chest", { 0.94, 1.0, 0.74 }, { 0, -0.06, 0 }, "robe")
	s:ball("Chest", { 1.12, 1.06, 0.82 }, { 0, 0.42, 0 }, "robe")
	s:cyl("Chest", 0.98, 0.2, { 0, -0.3, 0 }, "wood")
	for i = -1, 1 do
		s:cyl("Chest", 0.09, 0.66, { 0.34 + i * 0.13, -0.46, -0.36 + math.abs(i) * 0.03 }, "wood", { rot = { 8, 0, i * -9 }, d = 2 })
		s:cone("Chest", 0.07, 0.22, { 0.34 + i * 0.13 - i * 0.05, -0.76, -0.4 }, if i == 0 then "violet" elseif i < 0 then "green" else "teal", { rot = { 188, 0, i * -9 }, d = 3 })
	end
	-- a short cape that ends in long points
	s:cone("Chest", 0.98, 0.95, { 0, 0.28, 0 }, "robeDeep")
	s:cyl("Chest", 1.94, 0.07, { 0, 0.3, 0 }, "teal", { mat = "foil" })
	for i = 0, 8 do
		local a, b, m = math.rad(i * 40 - 18), math.rad(i * 40 + 18), math.rad(i * 40)
		s:tri("Chest", { math.sin(a) * 0.95, 0.3, -math.cos(a) * 0.95 }, { math.sin(b) * 0.95, 0.3, -math.cos(b) * 0.95 }, { math.sin(m) * 1.08, -0.34, -math.cos(m) * 1.08 }, 0.07, "robeDeep", { d = if i % 2 == 0 then 1 else 2 })
	end
	s:tri("Chest", { -0.2, 0.92, -0.5 }, { 0.2, 0.92, -0.5 }, { 0, 0.52, -0.7 }, 0.1, "gold")
	s:ball("Chest", { 0.14, 0.14, 0.1 }, { 0, 0.8, -0.66 }, "glow", { mat = "neon", d = 2 })

	-- three long sheets of cloth behind her, night at the top and northern light at the ends
	for i = -1, 1 do
		local sheet = s:chain("Veil" .. (i + 2), "Chest", 4, { i * 0.44, 0.4, 0.62 - math.abs(i) * 0.1 }, { 0, -0.86, 0 }, { -14, i * 26, i * 8 })
		for k, name in sheet do
			local col = if k == 1 then "robeDeep" elseif k == 2 then (if i == 0 then "teal" else "lining") elseif k == 3 then (if i == 0 then "green" else "teal") else (if i == 0 then "violet" else "green")
			s:box(name, { 0.58 + k * 0.05, 0.92, 0.05 }, { 0, -0.42, 0 }, col, { mat = if k < 3 then "cloth" else "foil", a = if k == 4 then 0.75 else 1, d = if i == 0 then 1 else 2 })
		end
		s:sway(sheet, { stiff = 13, damp = 3.2, lift = 70, wind = 15 })
	end

	s:mirror(function(side, L)
		s:bone("Arm" .. L, "Chest", { side * 0.6, 0.62, 0 }, { 0, 0, side * 12 })
		s:tube("Arm" .. L, { { 0, 0, 0 }, { side * 0.04, -0.78, 0 } }, 0.42, 0.4, "robe")
		s:bone("Fore" .. L, "Arm" .. L, { side * 0.04, -0.78, 0 }, { 24, 0, 0 })
		-- wide sleeves with a painted edge
		s:cone("Fore" .. L, 0.46, 1.0, { 0, -0.6, 0.04 }, "robe")
		s:cyl("Fore" .. L, 0.92, 0.1, { 0, -0.6, 0.04 }, if side < 0 then "violet" else "green", { mat = "foil" })
		s:tri("Fore" .. L, { 0, -0.58, 0.02 }, { 0, -0.58, 0.46 }, { 0, -1.24, 0.4 }, 0.3, "robeDeep", { d = 2 })
		s:tube("Fore" .. L, { { 0, -0.4, 0 }, { 0, -0.72, 0 } }, 0.2, 0.18, "skin", { d = 2 })
		s:bone("Hand" .. L, "Fore" .. L, { 0, -0.78, 0 })
		s:ball("Hand" .. L, { 0.24, 0.32, 0.26 }, { 0, 0, 0 }, "skin")
		s:ball("Hand" .. L, { 0.09, 0.2, 0.09 }, { side * -0.12, 0.02, -0.08 }, "skin", { rot = { 20, 0, side * 30 }, d = 3 })
		s:bone("Leg" .. L, "Hips", { side * 0.26, 0, 0 })
		s:tube("Leg" .. L, { { 0, 0, 0 }, { 0, -1.9, 0 } }, 0.4, 0.26, "robeDeep", { d = 2 })
		s:bone("Foot" .. L, "Leg" .. L, { 0, -2.0, 0 })
		s:wedge("Foot" .. L, { 0.3, 0.32, 0.74 }, { 0, -0.12, -0.16 }, "wood")
	end)

	-- head: a dark calm face in a deep hood, paint on the cheekbones
	s:cyl("Neck", 0.3, 0.4, { 0, 0, 0 }, "shade", { d = 2 })
	Human.head(s, 0.92, { skin = "skin", shade = "shade", eye = "eye", brow = "hair", jaw = 0.86, tilt = 6, open = 1.0, on = "full" })
	s:mirror(function(side)
		for i = 0, 1 do
			s:box("Head", { 0.17, 0.035, 0.03 }, { side * 0.27, 0.37 - i * 0.07, -0.42 }, if i == 0 then "green" else "violet", { rot = { 0, side * -28, side * 14 }, mat = "foil", on = "full", shadow = false, line = false, d = 2 })
		end
		s:tri("Head", { side * 0.12, 0.92, -0.38 }, { side * 0.44, 0.84, -0.12 }, { side * 0.44, 0.2, -0.2 }, 0.08, "hair", { line = false })
		-- a braid on each side, dipped in colour
		local braid = s:chain("Braid" .. (if side < 0 then "L" else "R"), "Head", 4, { side * 0.4, 0.26, -0.26 }, { 0, -0.46, 0 }, { 12, 0, side * 4 })
		for k, name in braid do
			s:ball(name, { 0.25 - k * 0.02, 0.54, 0.23 - k * 0.02 }, { 0, -0.22, 0 }, if k < 3 then "hair" elseif k == 3 then "teal" else (if side < 0 then "green" else "violet"), { d = if k % 2 == 0 then 1 else 2 })
		end
		s:cyl(braid[2], 0.26, 0.07, { 0, -0.46, 0 }, "gold", { mat = "metal", d = 2 })
		s:sway(braid, { stiff = 40, damp = 5, lift = 40, wind = 4 })
	end)
	s:ball("Head", { 1.14, 1.16, 1.0 }, { 0, 0.62, 0.24 }, "robe")
	s:cone("Head", 0.5, 1.0, { 0, 0.72, 0.44 }, "robe", { rot = { 82, 0, 0 } })
	local rim: { { number } } = {}
	for i = -4, 4 do
		local r = math.rad(i * 31)
		table.insert(rim, { math.sin(r) * 0.55, 0.52 + math.cos(r) * 0.62, -0.24 + math.abs(i) * 0.03, 0.17 - math.abs(i) * 0.012 })
	end
	s:curve("Head", rim, 12, { "violet", "teal", "green", "teal", "violet" }, { mat = "foil" })
	s:mask("Head", { 0.78, 0.92, 0.5 }, { 0, 0.44, -0.24 }, { glow = "glow", drop = 0 })

	-- a brush as long as she is tall
	s:bone("Brush", "HandR", { 0, 0, 0 })
	s:cyl("Brush", 0.14, 4.6, { 0, -0.1, 0 }, "wood")
	s:cone("Brush", 0.1, 0.4, { 0, -2.4, 0 }, "silver", { mat = "metal", rot = { 180, 0, 0 } })
	s:cyl("Brush", 0.26, 0.5, { 0, 2.2, 0 }, "silver", { mat = "metal" })
	s:cyl("Brush", 0.32, 0.1, { 0, 2.0, 0 }, "gold", { mat = "metal", d = 2 })
	s:ball("Brush", { 0.5, 0.9, 0.5 }, { 0, 2.74, 0 }, "hair")
	s:cone("Brush", 0.24, 0.95, { 0, 2.86, 0 }, "teal", { mat = "foil" })
	s:cone("Brush", 0.12, 0.6, { 0, 3.3, 0 }, "glow", { mat = "neon" })
	s:trail("Brush", { 0, 2.5, 0 }, { 0, 3.9, 0 }, "5FB89C")

	-- the palette: a crescent of clear ice with four spots of light
	s:bone("Palette", "HandL", { 0, 0, 0 })
	for i = -2, 2 do
		local r = math.rad(i * 40)
		s:box("Palette", { 0.66, 0.1, 0.52 }, { math.sin(r) * 0.62, 0.1, 0.2 - math.cos(r) * 0.62 }, "ice", { mat = "ice", rot = { 0, -i * 40, 0 }, d = if i % 2 == 0 then 1 else 2 })
	end
	for i, c in { "green", "teal", "violet", "glow" } do
		local r = math.rad((i - 2.5) * 42)
		s:ball("Palette", { 0.24, 0.14, 0.24 }, { math.sin(r) * 0.64, 0.18, 0.2 - math.cos(r) * 0.64 }, c, { mat = "neon", d = if i < 3 then 1 else 2 })
	end
	s:socket("Hand", "Brush", { 0, 3.8, 0 })
	s:socket("Palette", "Palette", { 0, 0.3, -0.4 })
	s:socket("Mouth", "Head", { 0, 0.2, -0.5 })

	-- ───── clips ─────
	local J = Moves.join
	local HOLD = { Brush = { 0, 0, -7 }, Palette = { 0, 0, 0 } }
	local stance = { Hips = { 0, -10, 0 }, Chest = { 0, 0, 0 }, Head = { 0, 10, 0 }, R = { 1.3, 2.95, -0.62 }, L = { -0.86, 2.85, -0.98 } }
	local function pose(change: any): any
		return J(stance, change)
	end
	-- the brush points forward, ready to paint: x, y = where on the canvas
	local function paint(x: number, y: number, more: any?): any
		return J(pose({ Hips = { -4, x * -10, 0 }, Chest = { -4, x * -12, 0 }, Head = { (y - 3.4) * 8, x * 6, 0 }, R = { 0.6 + x * 0.6, 2.9 + (y - 3) * 0.7, -1.3 }, hold = { Brush = { -62 + (y - 3.4) * 16, 0, x * -30 } } }), more or {})
	end
	local dip = pose({ Hips = { -4, 14, 0 }, Head = { -22, 10, 0 }, R = { 0.2, 4.6, -0.7 }, L = { -0.7, 2.2, -1.2 }, hold = { Brush = { -168, 0, 16 }, Palette = { 14, 0, 0 } } })
	s:clip("idle", {
		length = 7.2, loop = true,
		waves = { { "Root", "y", 0.07, 3.6 }, { "Chest", "rx", 1.4, 3.6, 0.2 }, { "ArmL", "rx", 2, 3.6, 0.3 } },
		keys = Moves.act(s, {
			{ 0, pose({}) }, { 1.3, pose({}) }, { 1.9, dip }, { 2.2, J(dip, { R = { 0.1, 4.4, -0.8 } }) }, { 2.7, paint(1.2, 4.6), "smooth" }, { 3.1, paint(0, 4.9) }, { 3.45, paint(-0.8, 3.9) }, { 3.8, paint(0.4, 3.2) }, { 4.1, paint(1.1, 2.6) },
			{ 4.6, pose({ Hips = { 8, -10, 0, 0, 0, 0.2 }, Chest = { 8, 0, 0 }, Head = { 0, 10, 16 }, R = { 1.4, 2.8, -0.3 } }) }, { 5.3, pose({ Hips = { 8, -10, 0, 0, 0, 0.2 }, Chest = { 8, 0, 0 }, Head = { 0, 10, -14 }, R = { 1.4, 2.8, -0.3 } }) },
			{ 5.55, pose({ Head = { -4, 26, 0 }, L = { 0.4, 3.4, -1.7 } }), "out" }, { 5.85, pose({ Head = { -4, -8, 0 }, L = { -1.5, 3.2, -1.3 } }), "in" }, { 6.5, pose({}) },
		}, HOLD),
		faces = { { 0, "open" }, { 4.7, "angry" }, { 5.4, "blink" }, { 5.9, "open" } }, cues = { { 2.7, "whoosh" }, { 5.6, "whoosh" } },
	})
	s:clip("walk", {
		length = 1.2, loop = true,
		waves = { { "Root", "y", 0.09, 0.6 }, { "Hips", "rz", 3, 1.2 }, { "Chest", "ry", 5, 1.2, 0.2 }, { "Head", "rz", -3, 1.2 } },
		keys = J(Moves.act(s, { { 0, pose({ Hips = { -10, 0, 0, 0, 0.05 }, Chest = { -4, 0, 0 }, Head = { 12, 0, 0 }, R = { 1.3, 2.9, 0.2 }, hold = { Brush = { 24, 0, -10 } } }) } }, HOLD), { LegL = { { 0, 22, 0, 0 }, { 0.6, -22, 0, 0 } }, LegR = { { 0, -22, 0, 0 }, { 0.6, 22, 0, 0 } } }),
		cues = { { 0.02, "step" }, { 0.62, "step" } },
	})
	-- Cold Light: four strokes, one for every place it falls on
	local up = { Hips = { 8, -26, 0, 0, 0.1 }, Chest = { 10, -16, 0 }, Head = { 14, 20, 0 }, R = { 1.5, 4.6, 0.5 }, L = { -1.2, 3.2, -1.2 }, hold = { Brush = { 34, 0, -24 } } }
	s:clip("attack", {
		length = 2.6, hit = 0.95,
		keys = Moves.act(s, {
			{ 0, pose({}) }, { 0.26, dip, "out" }, { 0.4, J(dip, { R = { 0.1, 4.3, -0.8 } }) }, { 0.7, pose(up), "back" }, { 0.82, pose(J(up, { Hips = { 12, -34, 0, 0, 0.16 }, hold = { Brush = { 46, 0, -28 } } })) },
			{ 0.95, paint(-1.4, 2.6, { Hips = { -18, 30, 0, 0, -0.16 }, Chest = { -12, 18, 0 }, Head = { 20, -36, 0 } }), "in" }, { 1.11, paint(-1.7, 3.8, { Hips = { -6, 36, 0 }, Head = { 8, -36, 0 } }), "out" },
			{ 1.25, paint(1.5, 4.6, { Hips = { 0, -26, 0 }, Chest = { 4, -18, 0 }, Head = { 8, 34, 0 } }), "in" }, { 1.42, paint(1.7, 5.2, { Hips = { 6, -30, 0, 0, 0.1 }, Head = { 10, 34, 0 } }), "out" },
			{ 1.55, paint(-1.2, 2.4, { Hips = { -20, 26, 0, 0, -0.2 }, Chest = { -12, 18, 0 }, Head = { 22, -34, 0 } }), "in" }, { 1.72, pose(J(up, { Root = { 0, -190, 0 }, Hips = { 10, -20, 0, 0, 0.3 } })), "lin" },
			{ 1.85, paint(0, 2.4, { Root = { 0, -360, 0 }, Hips = { -26, 0, 0, 0, -0.3 }, Chest = { -14, 0, 0 }, Head = { 30, 0, 0 }, L = { -1.6, 3.8, -0.4 } }), "in" }, { 1.86, paint(0, 2.4, { Hips = { -26, 0, 0, 0, -0.3 }, Chest = { -14, 0, 0 }, Head = { 30, 0, 0 }, L = { -1.6, 3.8, -0.4 }, Root = { 0, 0, 0 } }), "hold" }, { 2.2, paint(0, 2.5, { Hips = { -20, 0, 0, 0, -0.2 }, Head = { 24, 0, 0 }, L = { -1.5, 3.6, -0.5 }, Root = { 0, 0, 0 } }) }, { 2.6, pose({ Root = { 0, 0, 0 } }) },
		}, HOLD),
		faces = { { 0, "open" }, { 0.5, "angry" }, { 2.3, "open" } }, cues = { { 0.3, "splash" }, { 0.86, "whoosh" }, { 1.16, "whoosh" }, { 1.46, "whoosh" }, { 1.72, "whoosh" } },
	})
	Moves.hits(s, {
		low = 1.35, fall = "spin", grip = Moves.grip(s, stance, HOLD),
		down = { Brush = { { 0, 0, 0, 0 }, { 0.6, -78, 0, 36, e = "in" } }, Palette = { { 0, 0, 0, 0 }, { 0.6, 30, 0, 40, e = "in" } } },
	})
	-- paints herself from the floor up: she rises out of her own stroke
	s:clip("spawn", {
		length = 1.15, fade = 0,
		keys = Moves.act(s, {
			{ 0, pose({ Root = { 0, 400, 0, 0, -6.2 }, R = { 0.9, 5.2, -0.4 }, hold = { Brush = { 0, 0, 0 } } }) }, { 0.7, pose({ Root = { 0, 0, 0, 0, 0.8 }, R = { 1.1, 5, -0.4 }, L = { -1.5, 3.8, -0.6 }, hold = { Brush = { 0, 0, -10 } } }), "out" }, { 1.1, pose({ Root = { 0, 0, 0 } }) },
		}, HOLD),
		faces = { { 0, "blink" }, { 0.6, "open" } }, cues = { { 0.02, "whoosh" } },
	})
	-- one big round stroke over her head, then a small nod: finished
	s:clip("cheer", {
		length = 2.4,
		keys = Moves.act(s, {
			{ 0, pose({}) }, { 0.35, paint(1.4, 3) }, { 0.7, pose({ Head = { 24, 0, 0 }, R = { 0.8, 4.8, -0.4 }, hold = { Brush = { 0, 0, -20 } } }) }, { 1.05, pose({ Head = { 24, 0, 0 }, R = { -0.2, 4.7, -0.5 }, hold = { Brush = { 0, 0, 50 } } }) }, { 1.4, paint(-1.4, 3) }, { 1.8, pose({ Head = { -20, 10, 0 }, Chest = { -10, 0, 0 } }) }, { 2.4, pose({}) },
		}, HOLD),
		faces = { { 0, "open" }, { 1.5, "happy" }, { 2.2, "open" } }, cues = { { 0.5, "whoosh" }, { 1.1, "whoosh" } },
	})
	Moves.settle(s)

	-- ───── aura: what she painted last hangs in the air, a ribbon of northern light goes round her ─────
	local LIGHTS = { GREEN, TEAL, VIOLET }
	s:aura(function(d, t, c)
		local p = c.power
		local tip = c.socket("Hand").Position
		c.path = c.path or {}
		table.insert(c.path, 1, tip)
		local n = if c.low then 7 else 14
		if #c.path > n then
			table.remove(c.path)
		end
		for i = 1, #c.path - 1 do
			local fade = 1 - i / n
			d:beam(c.path[i], c.path[i + 1], 0.34 * fade + 0.03, LIGHTS[1 + math.floor((i - 1) / n * 3)], 0.8 * fade * p)
		end
		d:ring(c.root * CFrame.new(0, 0.1, 0), 1.9, 0.1, TEAL, 0.6 * p)
		-- a curtain of light behind her: panes side by side on a wave, with a bright hem
		local panes = if c.low then 6 else 15
		for i = 1, panes do
			local x = (i - 0.5) / panes
			local fade = math.sin(math.pi * x) * p
			local at = c.root * CFrame.Angles(0, math.rad(-105 + 210 * x) + 0.12 * math.sin(t * 0.5), 0) * CFrame.new(0, 0, 2.1 + 0.2 * math.sin(i * 0.7 + t * 1.3)) * CFrame.Angles(0, 0.3 * math.cos(i * 0.7 + t * 1.3), 0)
			local low, high = 0.7 + 0.35 * math.sin(i * 0.4 + t * 1.5), 2.2 + 1.2 * math.sin(i * 0.36 + t * 0.9)
			local col = LIGHTS[1 + math.floor((i - 1) / panes * 3)]
			d:box(at * CFrame.new(0, low + high / 2, 0), Vector3.new(8.4 / panes, high, 0.03), col, 0.26 * fade)
			d:box(at * CFrame.new(0, low, 0), Vector3.new(8.4 / panes, 0.08, 0.05), col, 0.9 * fade)
		end
		for i = 1, if c.low then 2 else 5 do
			local x = (t * 0.3 + Ease.rand(i * 3)) % 1
			d:ball(c.socket("Palette") * CFrame.new(0.4 * math.sin(i * 2 + t), 0.2 + 1.3 * x, 0.3 * math.cos(i * 3)), 0.1 * (1 - x) + 0.02, if i % 2 == 0 then PALE else VIOLET, (1 - x) * p)
		end
		d:light(tip, TEAL, 8, 0.2 * p)
	end)
end
