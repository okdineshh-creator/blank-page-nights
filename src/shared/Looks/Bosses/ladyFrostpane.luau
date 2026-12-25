--!strict
-- Lady Frostpane: a queen made of window glass. Her gown is twelve panes of ice round a cold light, and there is a crack in her cheek.
-- Habit: fans herself, snaps the fan shut, and feels with one finger if the crack has grown. She never lets anybody come near.
local Kit = require(script.Parent.Parent.Parent.Kit)
local Moves = require(script.Parent.Parent.Knights.Parts.moves)
local Human = require(script.Parent.Parent.Knights.Parts.human)
local Ease = Kit.Ease

local ICE, PALE, VIOLET, BLUE, ROSE = Color3.fromHex("6FB4CC"), Color3.fromHex("A6D0DE"), Color3.fromHex("8E6BE8"), Color3.fromHex("4C86D0"), Color3.fromHex("B0608F")
local GLASS = { ICE, BLUE, VIOLET, PALE, ROSE, BLUE }
local PANES = 12

return function(s: Kit.Builder)
	s:palette({
		skin = "B4BBD0", shade = "6F7898", frost = "8E9BBB", night = "1B2140", lead = "23242F", silver = "7F889F", ice = "86C2DE", icePale = "C2E4F2", blue = "3F6CA8", violet = "6C5AA8",
		rose = "8C4C74", glow = "BFF0FF", light = "4C9CCB", eye = "7FE0FF", brow = "5E6F94", hair = "AEBFD8", hairDeep = "6F84AC", veil = "B9CCE4", gold = "C99A4A", ink = "14141C",
	})
	s.info.height, s.info.radius = 15.4, 3.6

	s:bone("Hips", "Root", { 0, 6.9, 0 })
	s:bone("Chest", "Hips", { 0, 1.2, 0 })
	s:bone("Neck", "Chest", { 0, 2.15, -0.05 })
	s:bone("Head", "Neck", { 0, 0.42, -0.14 })

	-- the gown: panes of coloured ice in black lead, each on its own hinge, round a cold light
	s:bone("Skirt", "Root", { 0, 6.5, 0 })
	local colors = { "ice", "blue", "violet", "icePale", "rose", "blue" }
	for k = 1, PANES do
		local a = (k - 1) * 30
		local r = math.rad(a)
		local name = "Pane" .. k
		s:bone(name, "Skirt", { math.sin(r) * 1.0, -0.2, -math.cos(r) * 1.0 }, { 23, -a, 0 })
		s:box(name, { 1.36, 2.5, 0.12 }, { 0, -1.25, 0 }, colors[1 + (k + 1) % 6], { mat = "ice", a = 0.86 })
		s:box(name, { 1.62, 2.7, 0.12 }, { 0, -3.85, 0 }, colors[1 + k % 6], { mat = "ice", a = 0.86 })
		s:tri(name, { -0.81, -5.2, 0 }, { 0.81, -5.2, 0 }, { if k % 2 == 0 then 0.3 else -0.2, -6.4 + 0.3 * (k % 3), 0 }, 0.12, "icePale", { mat = "ice", d = if k % 2 == 0 then 1 else 2 })
		s:box(name, { 1.66, 0.14, 0.2 }, { 0, -2.5, 0 }, "lead", { rot = { 0, 0, if k % 2 == 0 then 14 else -14 }, d = 2 })
		s:box(name, { 0.12, 5.3, 0.2 }, { 0.74, -2.6, 0 }, "lead", { rot = { 0, 0, 2 } })
	end
	s:bone("Core", "Skirt", { 0, 0, 0 })
	s:cone("Core", 1.6, 5.6, { 0, -5.6, 0 }, "light", { mat = "neon", a = 0.5 })
	s:cone("Core", 0.7, 4.6, { 0, -5.3, 0 }, "glow", { mat = "neon", d = 2 })
	-- a second row of short silver points round the hips
	for k = 0, 7 do
		local a, b, m = math.rad(k * 45 - 21), math.rad(k * 45 + 21), math.rad(k * 45)
		s:tri("Hips", { math.sin(a) * 0.98, 0.16, -math.cos(a) * 0.9 }, { math.sin(b) * 0.98, 0.16, -math.cos(b) * 0.9 }, { math.sin(m) * 1.95, -2.1 - 0.5 * (k % 2), -math.cos(m) * 1.95 }, 0.12, if k % 2 == 0 then "frost" else "silver", { d = if k % 2 == 0 then 1 else 2 })
	end

	-- narrow waist, a bodice of small panes, a collar of long splinters behind the neck
	s:ball("Hips", { 1.7, 1.3, 1.4 }, { 0, 0.1, 0 }, "frost")
	s:ball("Chest", { 1.12, 1.9, 0.94 }, { 0, -0.1, 0 }, "night")
	s:ball("Chest", { 1.86, 1.5, 1.2 }, { 0, 1.24, 0 }, "night")
	s:tri("Chest", { -0.84, 1.82, -0.52 }, { 0.84, 1.82, -0.52 }, { 0, -1.0, -0.68 }, 0.22, "ice", { mat = "ice" })
	for i = -1, 1, 2 do
		s:box("Chest", { 0.09, 2.7, 0.12 }, { i * 0.42, 0.44, -0.68 }, "lead", { rot = { -4, 0, i * -16.6 }, d = 2 })
	end
	s:box("Chest", { 0.26, 0.26, 0.12 }, { 0, 1.02, -0.76 }, "glow", { mat = "neon", rot = { 0, 0, 45 } })
	for i, g in { { -58, 2.3 }, { -34, 3.0 }, { -12, 2.4 }, { 12, 3.4 }, { 34, 4.3 }, { 58, 3.1 } } do
		local r = math.rad(g[1])
		s:tri("Chest", { math.sin(r) * 0.5 - math.cos(r) * 0.3, 1.5 + math.cos(r) * 0.2, 0.62 }, { math.sin(r) * 0.5 + math.cos(r) * 0.3, 1.5 + math.cos(r) * 0.2, 0.62 }, { math.sin(r) * g[2], 1.6 + math.cos(r) * g[2], 1.5 }, 0.12, if i % 3 == 0 then "violet" elseif i % 3 == 1 then "ice" else "blue", { mat = "ice" })
	end

	s:mirror(function(side, L)
		s:bone("Arm" .. L, "Chest", { side * 1.06, 1.6, 0 }, { 0, 0, side * 12 })
		s:ball("Arm" .. L, { 0.7, 0.7, 0.7 }, { side * 0.02, -0.04, 0 }, "frost")
		for i = 0, 2 do
			s:cone("Arm" .. L, 0.26 - i * 0.03, 1.5 - i * 0.3, { side * 0.12, 0.12 - i * 0.2, (i - 1) * 0.2 }, if i == 1 then "icePale" else "ice", { mat = "ice", rot = { (i - 1) * 24, 0, side * -(46 + i * 18) } })
		end
		s:tube("Arm" .. L, { { 0, 0, 0 }, { side * 0.04, -1.9, 0 } }, 0.46, 0.36, "skin")
		s:cyl("Arm" .. L, 0.54, 0.16, { side * 0.03, -1.1, 0 }, "silver", { mat = "metal", d = 2 })
		s:bone("Fore" .. L, "Arm" .. L, { side * 0.04, -1.9, 0 }, { 22, 0, 0 })
		s:tube("Fore" .. L, { { 0, 0.1, 0 }, { 0, -1.9, 0 } }, 0.46, 0.3, "night")
		-- cuffs of ice that open backward
		s:tri("Fore" .. L, { 0, -0.2, 0.14 }, { 0, -1.3, 0.14 }, { side * 0.2, 0.2, 1.3 }, 0.1, "ice", { mat = "ice" })
		s:tri("Fore" .. L, { side * 0.14, -0.3, 0 }, { side * 0.14, -1.2, 0 }, { side * 0.9, 0.3, 0.5 }, 0.09, "violet", { mat = "ice", d = 2 })
		s:bone("Hand" .. L, "Fore" .. L, { 0, -2.04, 0 })
		s:ball("Hand" .. L, { 0.28, 0.5, 0.44 }, { 0, -0.02, 0 }, "night")
		for i = -1, 1 do
			s:cone("Hand" .. L, 0.08, 0.72, { 0, -0.2, i * 0.14 }, "silver", { mat = "metal", rot = { 180 - i * 9, 0, 0 }, d = if i == 0 then 2 else 3 })
		end
	end)

	-- head: pale and strict, a glowing crack from the temple to the jaw, hair pinned up under a broken crown
	s:cyl("Neck", 0.56, 0.9, { 0, 0.1, 0 }, "skin")
	s:cyl("Neck", 0.74, 0.22, { 0, -0.16, 0 }, "silver", { mat = "metal" })
	Human.head(s, 1.92, { skin = "skin", shade = "shade", eye = "eye", brow = "brow", jaw = 0.8, tilt = 7, open = 0.84, ears = false })
	s:tube("Head", { { 0.62, 1.46, -0.34 }, { 0.5, 1.2, -0.62 }, { 0.57, 0.98, -0.6 }, { 0.42, 0.76, -0.76 }, { 0.42, 0.56, -0.7 }, { 0.28, 0.34, -0.66 } }, 0.05, 0.035, "glow", { mat = "neon" })
	s:tube("Head", { { 0.42, 0.76, -0.76 }, { 0.26, 0.7, -0.86 } }, 0.035, 0.03, "glow", { mat = "neon", d = 2 })
	s:ball("Head", { 1.66, 1.4, 1.62 }, { 0, 1.5, 0.22 }, "hairDeep")
	s:mirror(function(side)
		s:tri("Head", { 0, 2.1, -0.62 }, { side * 0.86, 1.78, -0.28 }, { side * 0.74, 1.16, -0.62 }, 0.2, "hair", { line = false })
		s:tri("Head", { side * 0.84, 1.8, -0.36 }, { side * 0.9, 1.6, 0.24 }, { side * 0.76, -0.4, -0.3 }, 0.16, "hair", { line = false })
	end)
	s:ball("Head", { 1.1, 1.0, 1.0 }, { 0, 1.9, 0.86 }, "hair")
	s:cyl("Head", 1.6, 0.22, { 0, 2.0, 0.1 }, "silver", { mat = "metal", rot = { -10, 0, 0 } })
	for i, g in { { -62, 1.3, 0.2 }, { -36, 1.9, 0.22 }, { -12, 1.6, 0.2 }, { 12, 2.8, 0.26 }, { 38, 4.2, 0.32 }, { 66, 2.7, 0.27 }, { 98, 1.6, 0.22 } } do
		local r = math.rad(g[1])
		s:cone("Head", g[3], g[2], { math.sin(r) * 0.74, 2.02, 0.06 - math.cos(r) * 0.74 }, if i % 3 == 2 then "blue" elseif i % 3 == 0 then "icePale" else "ice", { mat = "ice", rot = { -8 * math.cos(r), 0, -g[1] * 0.34 } })
	end
	s:ball("Head", { 0.26, 0.26, 0.2 }, { 0, 2.02, -0.76 }, "glow", { mat = "neon", d = 2 })
	-- the veil
	for i = -1, 1 do
		local veil = s:chain("Veil" .. (i + 2), "Head", 5, { i * 0.5, 2.1, 0.7 }, { 0, -1.35, 0 }, { -22, i * 22, i * 6 })
		for k, name in veil do
			if k < 5 then
				s:box(name, { 0.86 + k * 0.05, 1.42, 0.05 }, { 0, -0.67, 0 }, "veil", { a = 0.62 - k * 0.05, d = if i == 0 then 1 else 2 })
			else
				s:tri(name, { -0.5, 0, 0 }, { 0.5, 0, 0 }, { i * 0.3, -1.5, 0 }, 0.05, "veil", { a = 0.36, d = if i == 0 then 1 else 2 })
			end
		end
		s:sway(veil, { stiff = 11, damp = 3, lift = 70, wind = 12 })
	end

	-- the fan: seven ribs that slide over each other
	s:bone("Fan", "HandR", { 0, -0.1, 0 })
	s:cyl("Fan", 0.24, 0.3, { 0, 0, 0 }, "gold", { mat = "metal", rot = { 90, 0, 0 } })
	for i = 1, 7 do
		local name = "Rib" .. i
		s:bone(name, "Fan", { 0, 0, -0.03 * (i - 4) }, { 0, 0, (4 - i) * 19 })
		s:box(name, { 0.09, 3.7, 0.07 }, { 0, 1.8, 0 }, "lead", { d = if i % 2 == 1 then 1 else 2 })
		s:box(name, { 0.94, 1.7, 0.05 }, { 0, 2.5, 0 }, colors[1 + i % 6])
		s:tri(name, { -0.47, 3.34, 0 }, { 0.47, 3.34, 0 }, { 0, 3.95, 0 }, 0.05, "icePale", { d = 2 })
	end
	s:trail("Fan", { 0, 1.4, 0 }, { 0, 3.8, 0 }, "6FB4CC")
	s:socket("Hand", "Fan", { 0, 3.6, 0 })
	s:socket("Mouth", "Head", { 0, 0.5, -1.1 })
	s:socket("Heart", "Core", { 0, -3.4, 0 })
	s:socket("Crown", "Head", { 0.6, 4.4, 0 })

	-- ───── clips ─────
	local J = Moves.join
	-- how far the fan is open: 1 all the way, 0 shut
	local function fan(open: number): any
		local p: any = {}
		for i = 1, 7 do
			p["Rib" .. i] = { 0, 0, (4 - i) * 19 * (open - 1) }
		end
		return p
	end
	-- the same movement for every pane; f(k) gives its key
	local function panes(f: (number) -> { number }): any
		local p: any = {}
		for k = 1, PANES do
			p["Pane" .. k] = f(k)
		end
		return p
	end
	local function flare(deg: number): any
		return panes(function(k)
			return { deg * (if k % 2 == 0 then 1 else 0.8), 0, 0 }
		end)
	end
	local HOLD = { Fan = { -8, 0, -20 } }
	local stance = J(fan(1), {
		Root = { 0, 0, 0, 0, 0.5, 0 }, Hips = { 0, 0, 0 }, Chest = { 4, 0, 0 }, Head = { 0, 0, 0 },
		R = { 2.5, 8.7, -2.3 }, L = { -2.7, 7.2, -1.5 },
	})
	local function pose(...: any): any
		return J(stance, ...)
	end
	local waves: { any } = { { "Root", "y", 0.2, 4.5 }, { "Chest", "rx", 1.2, 4.5, 0.2 }, { "Skirt", "ry", 3, 9 } }
	for k = 1, PANES do
		table.insert(waves, { "Pane" .. k, "rx", 2.4, 4.5, k / PANES })
	end
	local touch = { Chest = { 0, 8, 0 }, Head = { -4, 16, 8 }, L = { -1.25, 11.6, -1.9 }, hold = { Fan = { 200, 0, -14 } }, R = { 2.3, 7.4, -1.7 } }
	s:clip("idle", {
		length = 9, loop = true, waves = waves,
		keys = Moves.act(s, {
			{ 0, pose({}) }, { 0.5, pose({ hold = { Fan = { -20, 0, -8 } } }) }, { 1, pose({ hold = { Fan = { -4, 0, -28 } } }) }, { 1.5, pose({ hold = { Fan = { -20, 0, -8 } } }) }, { 2, pose({ hold = { Fan = { -4, 0, -28 } } }) }, { 2.5, pose({ hold = { Fan = { -18, 0, -8 } }, Head = { 6, -14, 0 } }) },
			{ 3, pose({ Head = { 6, -14, 0 } }) }, { 3.14, pose(fan(0), { Head = { 6, -14, 0 } }), "in" }, { 3.9, pose(fan(0), touch) }, { 4.6, pose(fan(0), touch, { L = { -1.2, 11, -1.95 } }) }, { 5.3, pose(fan(0), touch, { L = { -2.0, 10.2, -3 }, Head = { -18, 20, 0 } }) }, { 6.2, pose(fan(0), touch, { L = { -2.0, 10.2, -3 }, Head = { -18, 20, 0 } }) },
			{ 7, pose(fan(0), { Head = { 6, 0, 0 } }) }, { 7.16, pose(fan(1), { Head = { 8, 0, 0 }, hold = { Fan = { -30, 0, -34 } } }), "out" }, { 7.8, pose({}) },
		}, HOLD),
		faces = { { 0, "open" }, { 2.2, "blink" }, { 2.36, "open" }, { 6.1, "blink" }, { 6.3, "open" } },
		cues = { { 3.12, "clink" }, { 3.95, "chime" }, { 7.12, "clink" } },
	})
	local glide: any = {}
	for k = 0, 4 do
		table.insert(glide, { k * 0.4, pose({
			Root = { 0, 0, 0, 0, 0.6 + 0.16 * math.cos(k * math.pi), 0 }, Hips = { -7, 0, 0 }, Chest = { -4, 0, 0 }, Head = { 9, 0, 0 }, L = { -3, 7, 0.9 }, R = { 1.7, 9.4, -2.5 }, hold = { Fan = { -6, 0, 6 + 5 * math.sin(k * math.pi / 2) } },
		}, panes(function(i)
			return { -3 - 7 * math.cos((i - 1) * math.pi / 6) + 5 * math.sin(k * math.pi / 2 + i * 1.05), 0, 0 }
		end)) })
	end
	s:clip("walk", { length = 1.6, loop = true, keys = Moves.act(s, glide, HOLD) })

	-- Falling Panes: the fan goes up, and every flick brings another window down
	local up = { Root = { 0, 0, 0, 0, 1.1, 0.4 }, Hips = { 6, -10, 0 }, Chest = { 12, -16, 0 }, Head = { 10, 20, 0 }, R = { 2.7, 14.6, 0.4 }, L = { -3.4, 8.6, -0.6 }, hold = { Fan = { 26, 0, -14 } } }
	local down = { Root = { 0, 0, 0, 0, 0.3, -0.5 }, Hips = { -8, 14, 0 }, Chest = { -14, 14, 0 }, Head = { 8, -24, 0 }, R = { 0.8, 8.4, -4.3 }, L = { -3, 7.4, 1 }, hold = { Fan = { -104, 0, 0 } } }
	local shards = { { 0, pose({}) }, { 0.55, pose(up) }, { 0.96, pose(up, flare(14), { Root = { 0, 0, 0, 0, 1.4, 0.6 }, hold = { Fan = { 40, 0, -14 } } }) }, { 1.1, pose(down, flare(-6)), "in" } }
	for i = 1, 5 do
		local t = 1.1 + i * 0.45
		local across = if i % 2 == 0 then 1 else -1
		table.insert(shards, { t - 0.22, pose(down, { R = { 1.6 - across * 1.4, 11.8, -2.6 }, hold = { Fan = { -10, 0, across * 24 } }, Chest = { 2, across * -14, 0 } }) })
		table.insert(shards, { t, pose(down, flare(-4), { R = { 1.4 + across * 1.8, 8, -4.1 }, hold = { Fan = { -98, 0, across * -20 } }, Chest = { -14, across * 16, 0 } }), "in" })
	end
	table.insert(shards, { 3.65, pose(down, { R = { 2.4, 8.6, -3 }, hold = { Fan = { -60, 0, -20 } } }) })
	table.insert(shards, { 4.1, pose({}) })
	s:clip("attack1", {
		length = 4.2, hit = 1.1, keys = Moves.act(s, shards, HOLD),
		faces = { { 0, "angry" }, { 3.7, "open" } }, cues = { { 0.06, "chime" }, { 1.05, "whoosh" }, { 1.5, "whoosh" }, { 2.4, "whoosh" }, { 3.3, "whoosh" } },
	})
	-- Hall of Panes: the shut fan points down the hall, three times, and each time the whole gown answers
	local draw = { Root = { 0, 0, 0, 0, 0.7, 0.9 }, Hips = { 4, -30, 0 }, Chest = { 8, -30, 0 }, Head = { 0, 58, 0 }, R = { 2.4, 11.4, 2 }, L = { -1.6, 10.2, -3.2 }, hold = { Fan = { -84, 0, 0 } } }
	local thrust = { Root = { 0, 0, 0, 0, 0.3, -1.1 }, Hips = { -10, 24, 0 }, Chest = { -10, 26, 0 }, Head = { 8, -48, 0 }, R = { 0.5, 9.6, -5.2 }, L = { -2.8, 7.4, 1.6 }, hold = { Fan = { -90, 0, 0 } } }
	s:clip("attack2", {
		length = 3.2, hit = 1.1,
		keys = Moves.act(s, {
			{ 0, pose({}) }, { 0.22, pose(fan(0)), "in" }, { 0.66, pose(fan(0), draw) }, { 0.96, pose(fan(0), draw, flare(-8), { Root = { 0, 0, 0, 0, 0.8, 1.3 } }) }, { 1.1, pose(fan(0), thrust, flare(16)), "in" }, { 1.32, pose(fan(0), thrust, { Root = { 0, 0, 0, 0, 0.4, -0.8 } }) },
			{ 1.47, pose(fan(0), draw, flare(-8)) }, { 1.6, pose(fan(0), thrust, flare(18)), "in" }, { 1.8, pose(fan(0), thrust) }, { 1.97, pose(fan(0), draw, flare(-10), { Root = { 0, 0, 0, 0, 1.5, 1.4 } }) },
			{ 2.1, pose(fan(1), thrust, flare(30), { Root = { 0, 0, 0, 0, 0.3, -1.8 }, hold = { Fan = { -20, 0, 0 } } }), "in" }, { 2.6, pose(fan(1), thrust, flare(12), { hold = { Fan = { -20, 0, 0 } } }) }, { 3.1, pose({}) },
		}, HOLD),
		faces = { { 0, "angry" }, { 2.7, "open" } }, cues = { { 0.2, "clink" }, { 1.05, "whoosh" }, { 1.55, "whoosh" }, { 2.05, "whoosh" } },
	})
	-- Deep Freeze: the gown opens like a flower, everything goes up, and then nothing moves any more
	local bloom = { Root = { 0, 0, 0, 0, 3.2, 0 }, Hips = { 8, 0, 0 }, Chest = { 14, 0, 0 }, Head = { 16, 0, 0 }, R = { 5.2, 10.6, -0.4 }, L = { -5.2, 10.6, -0.4 }, hold = { Fan = { 0, 0, -60 } } }
	local still = { Root = { 0, 0, 0, 0, -0.1, 0 }, Hips = { -10, 0, 0 }, Chest = { -14, 0, 0 }, Head = { 10, 0, 0 }, R = { 2.3, 6.2, -2.8 }, L = { -2.3, 6.2, -2.8 }, hold = { Fan = { 180, 0, 0 } } }
	s:clip("attack3", {
		length = 4.2, hit = 2.4,
		keys = Moves.act(s, {
			{ 0, pose({ Skirt = { 0, 0, 0 } }) }, { 0.5, pose(flare(-8), { Root = { 0, 0, 0, 0, 0, 0 }, Hips = { -8, 0, 0 }, Chest = { -12, 0, 0 }, Head = { -8, 0, 0 }, R = { 0.9, 9, -2.4 }, L = { -0.9, 9, -2.4 }, hold = { Fan = { 0, 0, 0 } }, Skirt = { 0, 0, 0 } }) },
			{ 1.6, pose(bloom, flare(58), { Skirt = { 0, 150, 0 } }) }, { 2.27, pose(bloom, flare(74), { Root = { 0, 0, 0, 0, 3.7, 0 }, Skirt = { 0, 270, 0 } }) }, { 2.4, pose(still, flare(-7), { Skirt = { 0, 360, 0 } }), "in" },
			{ 3.4, pose(still, flare(-7), { Skirt = { 0, 360, 0 } }) }, { 3.52, pose(still, flare(8), { Root = { 0, 0, 0, 0, 0.2, 0 }, Skirt = { 0, 360, 0 } }), "out" }, { 4.1, pose({ Skirt = { 0, 360, 0 } }) }, { 4.19, pose({ Skirt = { 0, 0, 0 } }), "hold" },
		}, HOLD),
		faces = { { 0, "open" }, { 0.6, "blink" }, { 1.4, "angry" }, { 3.6, "open" } }, cues = { { 0.6, "chime" }, { 3.45, "creak" } },
	})
	-- Break Apart: the crack runs all over her. She bursts, the panes fly round, and she is put together again
	local function ring(out: number, lift: number, spin: number): any
		return panes(function(k)
			return { 60 + spin * 90 + k * 40, spin * 60, 0, 0, lift + (k % 3) * 1.6, -out - (k % 2) * 2 }
		end)
	end
	local hug = { Root = { 0, 0, 0, 0, 0.4, 0 }, Hips = { -12, 0, 0 }, Chest = { -18, 0, 0 }, Head = { -22, 0, 0 }, L = { 1.2, 9.6, -1.5 }, R = { -1.0, 9.0, -1.7 }, hold = { Fan = { 180, 0, 30 } } }
	local DARK = { 0, 0, 0, 0, -9, 0 }
	local gone = { Hips = { 0, 0, 0, 0, -26, 0 }, Core = DARK }
	local apart: { any } = {
		{ 0, pose({ Skirt = { 0, 0, 0 } }) }, { 0.42, pose(fan(0), touch, { Skirt = { 0, 0, 0 } }) }, { 0.74, pose(fan(0), hug, { Skirt = { 0, 0, 0 } }) }, { 0.9, pose(fan(0), hug, flare(10), { Chest = { -14, 6, 0 }, Skirt = { 0, 4, 0 } }) }, { 1.05, pose(fan(0), hug, flare(-8), { Chest = { -20, -6, 0 }, Skirt = { 0, -4, 0 } }) },
		{ 1.22, pose(fan(0), hug, flare(-10), { Root = { 0, 0, 0, 0, 0.9, 0 }, Skirt = { 0, 0, 0 } }) }, { 1.35, pose(fan(0), hug, ring(3, 1, 0), { Root = { 0, 0, 0, 0, 0.9, 0 }, Chest = { 20, 0, 0 }, Head = { 30, 0, 0 }, Skirt = { 0, 10, 0 } }), "in" }, { 1.38, pose(fan(0), hug, gone, ring(4, 1.4, 0), { Skirt = { 0, 14, 0 } }), "lin" },
	}
	for i = 0, 3 do
		-- the panes shoot out with every ring and are pulled in again for the next one
		local t = 1.35 + i * 0.9
		table.insert(apart, { t + 0.24, pose(fan(0), hug, gone, ring(10 + i, 2.4 + 0.6 * i, i * 2 + 1), { Skirt = { 0, 60 + 200 * i, 0 } }), "out" })
		if i < 3 then
			table.insert(apart, { t + 0.86, pose(fan(0), hug, gone, ring(4, 3, i * 2 + 2), { Skirt = { 0, 160 + 200 * i, 0 } }), "in" })
		end
	end
	table.insert(apart, { 4.9, pose(fan(0), hug, gone, ring(2, 1, 7.33), { Skirt = { 0, 710, 0 } }), "in" })
	table.insert(apart, { 5, pose(fan(0), hug, flare(12), { Skirt = { 0, 720, 0 } }), "out" })
	table.insert(apart, { 5.22, pose(fan(1), { Root = { 0, 0, 0, 0, 1, 0 }, Chest = { 14, 0, 0 }, Head = { 10, 0, 0 }, R = { 4.2, 10.8, -1.4 }, L = { -4.2, 10.8, -1.4 }, Skirt = { 0, 720, 0 } }), "out" })
	table.insert(apart, { 5.65, pose({ Skirt = { 0, 720, 0 } }) })
	table.insert(apart, { 5.69, pose({ Skirt = { 0, 0, 0 } }), "hold" })
	s:clip("attack4", {
		length = 5.7, hit = 1.35, keys = Moves.act(s, apart, HOLD),
		faces = { { 0, "hurt" }, { 5, "angry" }, { 5.6, "open" } }, cues = { { 0.44, "chime" }, { 0.76, "creak" }, { 4.95, "clink" }, { 5.2, "clink" } },
	})
	-- Through the Mirror: she folds her gown shut and sinks into the glass, and comes up through another one with the fan first
	local function under(y: number): any
		return { Root = { 0, 0, 0, 0, y, 0 } }
	end
	local rush = { Hips = { -14, 0, 0 }, Chest = { 18, 10, 0 }, Head = { 22, 0, 0 }, R = { 1.6, 14.8, -1.2 }, L = { -3.2, 6.4, 0.6 }, hold = { Fan = { 8, 0, 0 } } }
	s:clip("attack5", {
		length = 3, hit = 1.45,
		keys = Moves.act(s, {
			{ 0, pose({}) }, { 0.26, pose(fan(0), touch, under(0.8)) }, { 0.42, pose(fan(0), hug, flare(-12), under(1.3)) }, { 0.64, pose(fan(0), hug, flare(-14), under(-17)), "in" }, { 1.26, pose(fan(0), rush, flare(-14), under(-17)), "hold" }, { 1.45, pose(fan(0), rush, flare(10), under(1)), "in" },
			{ 1.55, pose(fan(1), rush, flare(58), under(3)), "out" }, { 1.8, pose(fan(1), rush, flare(40), under(2.4), { R = { 3.4, 13, -0.8 }, hold = { Fan = { 0, 0, -40 } } }) }, { 2.2, pose(fan(1), flare(14), under(0.8), { R = { 3.4, 9.4, -2 } }) }, { 2.9, pose({}) },
		}, HOLD),
		faces = { { 0, "angry" }, { 2.4, "open" } }, cues = { { 0.24, "chime" }, { 0.44, "whoosh" }, { 1.4, "whoosh" }, { 1.5, "clink" } },
	})
	-- the crack in her face opens: she sinks down in the middle of her gown and holds herself together with one hand
	local function low(k: number): any
		return pose(fan(0), flare(44 + 5 * k), {
			Root = { 0, 0, 0, 0, 0, 0 }, Hips = { -8, 0, 0, 0, -3.6 + 0.3 * k, 0 }, Chest = { -30 + 14 * k, 8, 5 }, Head = { -20 + 16 * k, 14, 10 - 6 * k }, L = { -1.2, 7.7 + 0.8 * k, -2.2 }, R = { 3, 3.4 + 0.2 * k, -2.4 }, hold = { Fan = { 176, 0, -10 } },
		})
	end
	s:clip("tired", {
		length = 2.5, fade = 0.06,
		keys = Moves.act(s, {
			{ 0, pose({}) }, { 0.12, pose(flare(30), { Root = { 0, 0, 0, 0, 0.8, 0.8 }, Hips = { 10, 0, 6 }, Chest = { 18, -10, 6 }, Head = { 6, -20, -8 }, R = { 4, 10, 0 }, L = { -3.6, 9.6, 0 } }), "out" }, { 0.36, low(0), "in" }, { 0.48, low(0.5), "out" }, { 0.6, low(0.1) },
			{ 0.88, low(1) }, { 1.16, low(0) }, { 1.46, low(1) }, { 1.76, low(0) }, { 1.98, low(0.4) }, { 2.22, pose(fan(1), flare(18), { Root = { 0, 0, 0, 0, 1.2, 0 }, Chest = { 12, 0, 0 }, Head = { 8, 0, 0 }, R = { 3.8, 10.4, -1.4 }, L = { -3.8, 9.8, -1.4 } }), "back" }, { 2.48, pose({}) },
		}, HOLD),
		faces = { { 0, "hurt" }, { 0.6, "blink" }, { 0.9, "hurt" }, { 2.1, "angry" }, { 2.4, "open" } }, cues = { { 0.3, "clink" }, { 0.36, "creak" }, { 1.46, "creak" }, { 2.16, "chime" } },
	})
	-- the panes come down one after another and stand in a circle; she rises in the middle of them
	local function falling(t: number): any
		return panes(function(k)
			local x = math.clamp((t - k * 0.1) / 0.3, 0, 1)
			return { 0, 0, 0, 0, 24 * (1 - x * x), 0 }
		end)
	end
	local intro: any = {}
	for i = 0, 8 do
		table.insert(intro, { i * 0.2, pose(fan(0), hug, { Hips = { 0, 0, 0, 0, -22 + i * 0.2, 0 }, Core = DARK }, falling(i * 0.2)), "lin" })
	end
	table.insert(intro, { 2.1, pose(fan(0), hug, { Root = { 0, 0, 0, 0, 0.5, 0 } }), "out" })
	table.insert(intro, { 2.5, pose(fan(0), { Head = { 4, 0, 0 } }) })
	table.insert(intro, { 2.66, pose(fan(1), flare(16), { Root = { 0, 0, 0, 0, 1, 0 }, Head = { 8, 0, 0 }, Chest = { 10, 0, 0 }, hold = { Fan = { -20, 0, -36 } } }), "out" })
	table.insert(intro, { 3.4, pose({}) })
	s:clip("intro", { length = 3.5, fade = 0, keys = Moves.act(s, intro, HOLD), faces = { { 0, "blink" }, { 2.3, "open" } }, cues = { { 0.4, "clink" }, { 0.8, "clink" }, { 1.2, "clink" }, { 1.5, "pane" }, { 2.6, "chime" } } })
	-- a scream without a sound: every pane stands out and the light inside gets loose
	s:clip("roar", {
		length = 2.3,
		keys = Moves.act(s, {
			{ 0, pose({}) }, { 0.4, pose(fan(0), hug, flare(-10)) }, { 0.56, pose(fan(1), bloom, flare(64), { Root = { 0, 0, 0, 0, 1.6, 0 }, Head = { 28, 0, 0 } }), "out" }, { 0.9, pose(fan(1), bloom, flare(50), { Root = { 0, 0, 0, 0, 1.5, 0 }, Head = { 24, 6, 0 } }) }, { 1.2, pose(fan(1), bloom, flare(66), { Root = { 0, 0, 0, 0, 1.7, 0 }, Head = { 28, -6, 0 } }) }, { 1.6, pose(fan(1), bloom, flare(40), { Root = { 0, 0, 0, 0, 1.2, 0 } }) }, { 2.2, pose({}) },
		}, HOLD),
		faces = { { 0, "angry" }, { 2, "open" } }, cues = { { 0.42, "creak" }, { 0.56, "gust" }, { 0.6, "clink" } },
	})
	s:clip("stagger", {
		length = 1.4,
		keys = Moves.act(s, {
			{ 0, pose({}) }, { 0.1, pose(flare(34), { Root = { 0, 0, 0, 0.5, 0.2, 1.7 }, Hips = { 12, 0, 8 }, Chest = { 20, -18, 10 }, Head = { -6, -34, -12 }, R = { 4, 9.6, 0 }, L = { -3.6, 9, 0.4 } }), "out" }, { 0.46, pose(flare(-6), { Root = { 0, 0, 0, 0.2, 0.4, 0.5 }, Chest = { -10, 6, 0 }, Head = { -18, 10, 10 }, L = { -1.25, 11, -1.7 } }) }, { 1, pose({ Root = { 0, 0, 0, 0, 0.5, 0.2 }, Head = { 4, 10, 4 }, L = { -1.3, 11.1, -1.9 } }) }, { 1.4, pose({}) },
		}, HOLD),
		faces = { { 0, "hurt" }, { 0.9, "angry" }, { 1.2, "open" } }, cues = { { 0.02, "clink" }, { 0.4, "chime" } },
	})
	-- she holds the crack shut with one hand. Then the first pane drops, and the next, and she sits down among them
	local function shed(t: number): any
		return panes(function(k)
			local order = (k * 5) % PANES
			local x = math.clamp((t - order * 0.11) / 0.34, 0, 1)
			local lie = Ease.smooth(x)
			return { 67 * lie, 0, (order % 3 - 1) * 9 * lie, 0, -5.8 * x * x, 2.3 * x * x - 1.1 * lie }
		end)
	end
	local clutch = { Root = { 0, 0, 0, 0, 0.4, 0 }, Hips = { 4, 0, 0 }, Chest = { -6, 6, 0 }, Head = { -14, 14, 10 }, L = { -1.2, 11.2, -1.8 }, R = { 3.2, 7.4, -1 }, hold = { Fan = { 160, 0, -30 } } }
	local sit = { Root = { 0, 0, 0, 0, 0, 0 }, Hips = { -14, 0, 0, 0, -5.9, 0 }, Chest = { -30, 6, 4 }, Head = { -26, 10, 8 }, L = { -1.8, 0.5, -3.2 }, R = { 2.6, 0.5, -2.9 }, hold = { Fan = { -90, 0, -40 } }, Skirt = { 0, 0, 0, 0, -0.5, 0 }, Core = DARK, Veil11 = { 78, 0, 0 }, Veil21 = { 78, 0, 0 }, Veil31 = { 78, 0, 0 } }
	local fall: any = { { 0, pose({ Skirt = { 0, 0, 0 } }) }, { 0.4, pose(fan(0), clutch, { Skirt = { 0, 0, 0 } }) } }
	for i = 1, 10 do
		local t = 0.4 + i * 0.17
		local x = i / 10
		table.insert(fall, { t, pose(fan(0), clutch, shed(t - 0.45), { Root = { 0, 0, 0, 0, 0.4 * (1 - x), 0 }, Hips = { 4 - 8 * x, 0, 0, 0, -5 * x * x, 0 }, Head = { -14 - 8 * x, 14 - 26 * x, 10 }, Skirt = { 0, 0, 0, 0, -0.5 * x, 0 }, Core = { 0, 0, 0, 0, -9 * x * x, 0 } }), "lin" })
	end
	table.insert(fall, { 2.5, pose(fan(0), sit, shed(9), { Hips = { 2, 0, 0, 0, -5.8, 0 }, Chest = { -4, 0, 0 }, Head = { 4, 0, 0 } }), "in" })
	table.insert(fall, { 3.1, pose(fan(0), sit, shed(9)) })
	table.insert(fall, { 3.4, pose(fan(0), sit, shed(9)) })
	s:clip("fall", {
		length = 3.4, hold = true, keys = Moves.act(s, fall, HOLD),
		faces = { { 0, "hurt" }, { 1.6, "open" }, { 2.8, "blink" } }, cues = { { 0.3, "creak" }, { 0.8, "clink" }, { 1.1, "clink" }, { 1.5, "clink" }, { 2.0, "clink" }, { 2.48, "land" } },
	})
	Moves.settle(s)

	-- ───── aura: the light in her gown throws coloured glass on the floor, and splinters circle her ─────
	s:aura(function(d, t, c)
		local p = c.power
		local floor = c.root * CFrame.new(0, 0.09, 0)
		local n = if c.low then 6 else 12
		for k = 1, n do
			local turn = k / n * 2 * math.pi + t * 0.16
			local out = 4.6 + 0.35 * math.sin(t * 1.4 + k * 2.1)
			d:ring(floor * CFrame.Angles(0, turn, 0), out, 1.9, GLASS[1 + k % 6], (0.34 + 0.14 * math.sin(t * 1.1 + k * 1.7)) * p, 320 / n)
		end
		d:ring(floor * CFrame.new(0, 0.03, 0), 5.8, 0.12, PALE, 0.7 * p)
		for i = 1, if c.low then 2 else 6 do
			local turn = i * 1.047 + t * (if i % 2 == 0 then 0.5 else -0.38)
			local at = c.root * CFrame.new(math.cos(turn) * 4.7, 8.4 + 2.4 * math.sin(i * 2.3 + t * 0.7), math.sin(turn) * 4.7) * CFrame.Angles(0.5 * math.sin(t + i), -turn + t * 0.6, 0.4 * i)
			d:box(at, Vector3.new(0.26, 1.1 + 0.4 * (i % 3), 0.06), GLASS[1 + i % 6], 0.7 * p)
		end
		for i = 1, if c.low then 3 else 7 do
			local x = (t * (0.14 + 0.08 * Ease.rand(i)) + Ease.rand(i * 3)) % 1
			local turn = i * 2.4 + t * 0.3
			local size = 0.24 * math.sin(math.pi * x)
			d:box(c.root * CFrame.new(math.cos(turn) * (2 + 3 * Ease.rand(i * 5)), 13 * (1 - x), math.sin(turn) * (2 + 3 * Ease.rand(i * 5))) * CFrame.Angles(t + i, t, 0), Vector3.new(size, size, 0.04), PALE, 0.85 * p)
		end
		d:light(c.socket("Heart").Position, ICE, 18, (0.4 + 0.08 * math.sin(t * 2)) * p)
	end)
end
