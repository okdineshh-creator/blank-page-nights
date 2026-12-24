--!strict
-- Puddle: a baby whale who carries her own piece of the sea. A wobbling ball of water with sand, coral and fish in it,
-- and a folded paper boat sailing on top. In her ultimate she is as big as a ship, with a lit harbor on her back.
-- Habit: she boops the edge of her water with her nose to see if the world is still outside.
local Kit = require(script.Parent.Parent.Parent.Kit)
local Ease, Draw = Kit.Ease, Kit.Draw

local WATER, SKIN, FOAM = Color3.fromHex("38B6FF"), Color3.fromHex("8FE3FF"), Color3.fromHex("EAFBFF")
local DEEP, FISH, FISH2 = Color3.fromHex("1467C8"), Color3.fromHex("FF9B3D"), Color3.fromHex("FFD24A")
local SIZE = 5.3 -- width of the ball of water
local BOUNCE = 0.86 -- seconds from one landing to the next

local LANDS = { bounce = 0, attack = 0.62, special = 1.06 } :: { [string]: number } -- when each clip puts her back on the ground

-- water thrown out in a crown where the ball lands. t = seconds since
local function splat(d: any, root: CFrame, t: number, seed: number)
	if t > 0.5 then
		return
	end
	local ground = root * CFrame.new(0, 0.12, 0)
	local x = t / 0.5
	d:ring(ground, 1.6 + 2.9 * Ease.outCubic(x), 0.34 * (1 - x) + 0.05, FOAM, 1 - x)
	local n = if d.low then 5 else 9
	for i = 1, n do
		local dir = CFrame.Angles(0, i / n * 2 * math.pi + math.floor(seed - t) * 0.7, 0).LookVector
		local at = ground.Position + dir * (1.7 + 7 * t) + Vector3.new(0, 7.5 * t - 17 * t * t, 0)
		d:ball(Draw.along(at, dir * 7 + Vector3.new(0, 7.5 - 34 * t, 0)), Vector3.new(0.3, 0.75, 0.3) * (1 - x * 0.7), if i % 2 == 0 then FOAM else SKIN, 0.95, "smooth")
	end
end

return function(s: Kit.Builder)
	s:palette({
		back = "2C6BD6", dark = "1B3F94", light = "6FB2F5", belly = "FFF3DC", pleat = "E9C9A2", mouth = "7C2B4A", cheek = "FF9DA8",
		sand = "F1D28C", coral = "FF6F7D", coral2 = "FFA24D", weed = "2FA374", weed2 = "5CCB7F", paper = "FFF9EA", fold = "D9CDB2", ink = "2A2536",
		flag = "E8483F", gold = "F5C542", stone = "B9B2C8", wall = "FFF6E6", roof = "E2574C", lamp = "FFE58A",
	})
	s.info.height, s.info.radius = 7.3, 2.8

	-- ball of water, body, tail
	s:bone("Bubble", "Root", { 0, 3.15, 0 })
	s:bone("Body", "Bubble", { 0, 0.2, -0.5 })
	s:bone("Head", "Body", { 0, 0.02, -0.5 })
	s:bone("Jaw", "Head", { 0, -0.34, 0.1 })
	s:chain("Tail", "Body", 3, { 0, 0.04, 0.66 }, { 0, 0.02, 0.54 })
	s:bone("Fluke", "Tail3", { 0, 0.02, 0.42 })

	-- one smooth body: big head, round back, tail getting thin
	s:ball("Head", { 2.16, 1.74, 2.0 }, { 0, 0.02, -0.2 }, "back")
	s:ball("Body", { 2.1, 1.76, 2.7 }, { 0, 0.02, 0.06 }, "back")
	s:ball("Tail1", { 1.7, 1.4, 2.0 }, { 0, 0, -0.04 }, "back")
	s:ball("Tail2", { 1.16, 0.96, 1.6 }, { 0, 0.02, -0.02 }, "back")
	s:ball("Tail3", { 0.72, 0.58, 1.36 }, { 0, 0.02, 0 }, "back")
	-- pale belly with throat lines
	s:ball("Jaw", { 1.98, 1.18, 1.98 }, { 0, -0.02, -0.32 }, "belly")
	s:ball("Body", { 1.86, 1.36, 2.1 }, { 0, -0.27, 0.05 }, "belly")
	s:ball("Tail1", { 1.44, 1.06, 1.4 }, { 0, -0.26, 0.06 }, "belly", { d = 2 })
	for i = -2, 2 do
		local wide = math.sqrt(1 - (i * 0.36 / 0.99) ^ 2)
		s:ball("Jaw", { 0.055, 1.2 * wide, 2.02 * wide }, { i * 0.36, -0.025, -0.32 }, "pleat", { d = if i == 0 then 3 else 2, shadow = false, line = false })
	end
	-- a smile where back meets belly
	s:mirror(function(side)
		s:patch("Head", { 2.16, 1.74, 2.0 }, { 0, 0.02, -0.2 }, nil, { side * 1.0, -0.17, -0.62 }, { 0.4, 0.22 }, "cheek", { shadow = false, line = false }, 0.03)
		s:patch("Head", { 2.16, 1.74, 2.0 }, { 0, 0.02, -0.2 }, nil, { side * 0.98, 0.02, -0.18 }, { 0.3, 0.07 }, "dark", { shadow = false, line = false, roll = side * 50, d = 2 }, 0.03)
	end)
	s:sideEyes("Head", { 2.16, 1.74, 2.0 }, { 0, 0.02, -0.2 }, { 0.8, 0.2, -0.82 }, { 0.46, 0.6 }, "2C7BE8")
	s:ball("Jaw", { 0.62, 0.4, 0.3 }, { 0, 0.42, -1.18 }, "mouth", { face = "angry|happy|hurt", shadow = false, line = false })
	-- markings: a pale saddle, freckles like stars, a crown patch
	s:patch("Body", { 2.1, 1.76, 2.7 }, { 0, 0.02, 0.06 }, nil, { 0, 1, 0.35 }, { 0.9, 1.5 }, "light", { d = 2, shadow = false, line = false }, 0.02)
	s:patch("Head", { 2.16, 1.74, 2.0 }, { 0, 0.02, -0.2 }, nil, { 0, 1, -1.15 }, { 0.72, 0.5 }, "light", { d = 2, shadow = false, line = false }, 0.02)
	for i, f in { { 0.7, 0.62, 0.5 }, { -0.62, 0.7, 0.1 }, { 0.8, 0.5, -0.05 }, { -0.8, 0.45, 0.62 }, { 0.55, 0.8, 0.9 }, { -0.5, 0.75, 1.0 } } do
		s:patch("Body", { 2.1, 1.76, 2.7 }, { 0, 0.02, 0.06 }, nil, { f[1], f[2], f[3] }, { 0.17, 0.17 }, "paper", { d = if i < 4 then 2 else 3, shadow = false, line = false })
	end
	s:ball("Body", { 0.42, 0.14, 0.3 }, { 0, 0.88, -0.36 }, "dark", { shadow = false, d = 2 })
	s:ball("Body", { 0.24, 0.4, 0.62 }, { 0, 0.86, 0.72 }, "dark", { rot = { 34, 0, 0 } })
	s:socket("Blow", "Body", { 0, 0.98, -0.36 })
	s:socket("Mouth", "Jaw", { 0, 0.3, -1.36 })

	-- fins: broad paddles with pale tips
	s:mirror(function(side, L)
		s:bone("Fin" .. L, "Body", { side * 0.9, -0.34, -0.12 }, { 0, side * -26, side * -26 })
		s:ball("Fin" .. L, { 1.36, 0.2, 0.74 }, { side * 0.55, 0, 0.12 }, "back")
		s:ball("Fin" .. L, { 0.7, 0.21, 0.5 }, { side * 0.96, 0, 0.24 }, "light", { d = 2, shadow = false })
		s:bone("Fluke" .. L, "Fluke", { side * 0.1, 0, 0 }, { 0, side * -30, 0 })
		s:ball("Fluke" .. L, { 1.3, 0.2, 0.66 }, { side * 0.56, 0, 0.12 }, "back")
		s:ball("Fluke" .. L, { 0.62, 0.21, 0.42 }, { side * 0.96, 0, 0.26 }, "dark", { d = 2, shadow = false, rot = { 0, side * -24, 0 } })
	end)

	-- the bit of sea she carries: sand, coral, weed
	s:bone("Sand", "Bubble", { 0, -1.86, 0 })
	local small = "small"
	s:ball("Sand", { 2.9, 0.62, 2.9 }, { 0, -0.12, 0 }, "sand", { on = small, shadow = false, line = false })
	s:ball("Sand", { 1.3, 0.5, 1.2 }, { -0.5, 0.1, 0.3 }, "sand", { on = small, shadow = false, d = 2, line = false })
	s:curve("Sand", { { 0.86, 0, -0.3, 0.24 }, { 0.94, 0.4, -0.34, 0.2 }, { 0.8, 0.8, -0.4, 0.16 } }, 3, "coral", { on = small, shadow = false, line = false })
	s:curve("Sand", { { 0.92, 0.3, -0.32, 0.18 }, { 1.2, 0.5, -0.3, 0.15 }, { 1.22, 0.76, -0.26, 0.13 } }, 2, "coral", { on = small, shadow = false, d = 2, line = false })
	s:ball("Sand", { 0.46, 0.4, 0.46 }, { 0.42, 0.14, -0.86 }, "coral2", { on = small, shadow = false, d = 2, line = false })
	s:ball("Sand", { 0.3, 0.12, 0.34 }, { -0.42, 0.2, -0.92 }, "cheek", { on = small, shadow = false, d = 3, line = false, rot = { 20, 20, 0 } })
	for i, p in { { -0.92, -0.1 }, { -0.62, 0.62 }, { 0.5, 0.74 } } do
		local chain = s:chain("Weed" .. i .. "_", "Sand", 3, { p[1], 0.05, p[2] }, { 0, 0.42, 0 }, { 0, i * 50, 0 })
		for k, b in chain do
			s:ball(b, { 0.34 - k * 0.05, 0.6, 0.1 }, { if k % 2 == 0 then 0.07 else -0.07, 0.21, 0 }, if k % 2 == 0 then "weed2" else "weed", { on = small, shadow = false, d = if i == 3 then 3 else 2, line = false, rot = { 0, 0, if k % 2 == 0 then -20 else 20 } })
		end
		s:sway(chain, { stiff = 20, damp = 4, lift = 40, wind = 13 })
	end

	-- the paper boat on top
	s:bone("Boat", "Bubble", { 0.1, SIZE / 2 + 0.06, -0.1 }, { 0, 24, 0 })
	s:box("Boat", { 0.36, 0.3, 0.8 }, { 0, 0.14, 0 }, "paper", { on = small })
	for side = -1, 1, 2 do
		s:tri("Boat", { 0.18, 0.29, side * 0.4 }, { 0, 0.44, side * 0.92 }, { 0.12, -0.01, side * 0.4 }, 0.05, "paper", { on = small, shadow = false })
		s:tri("Boat", { -0.18, 0.29, side * 0.4 }, { 0, 0.44, side * 0.92 }, { -0.12, -0.01, side * 0.4 }, 0.05, "fold", { on = small, shadow = false })
	end
	s:tri("Boat", { 0, 0.28, -0.42 }, { 0, 0.28, 0.42 }, { 0, 0.98, 0 }, 0.1, "paper", { on = small })
	s:cyl("Boat", 0.05, 0.5, { 0, 1.05, 0 }, "ink", { on = small, d = 2 })
	s:tri("Boat", { 0, 1.3, 0 }, { 0, 1.02, 0 }, { 0, 1.14, 0.42 }, 0.05, "flag", { on = small, shadow = false })

	-- ultimate form: a harbor on her back
	local big = "big"
	s:bone("Harbor", "Body", { 0, 0.86, 0.28 })
	s:ball("Harbor", { 1.24, 0.36, 1.5 }, { 0, -0.04, 0 }, "stone", { on = big, d = 1 })
	s:ball("Harbor", { 0.98, 0.3, 1.2 }, { 0, 0.06, 0 }, "weed2", { on = big, d = 1 })
	s:stack("Harbor", { { 0.4, 0.24 }, { 0.35, 0.2 }, { 0.3, 0.2 } }, { 0, 0.14, 0.26 }, "wall", { on = big })
	s:cyl("Harbor", 0.37, 0.09, { 0, 0.44, 0.26 }, "roof", { on = big })
	s:cyl("Harbor", 0.32, 0.08, { 0, 0.66, 0.26 }, "roof", { on = big })
	s:cyl("Harbor", 0.22, 0.17, { 0, 0.86, 0.26 }, "lamp", { on = big, mat = "neon" })
	s:cone("Harbor", 0.2, 0.2, { 0, 0.95, 0.26 }, "roof", { on = big })
	s:socket("Lamp", "Harbor", { 0, 0.86, 0.26 })
	for i, h in { { -0.26, -0.2, 0.26, 20 }, { 0.24, -0.34, 0.22, -30 }, { 0.3, 0.1, 0.2, 60 }, { -0.3, 0.16, 0.19, -10 } } do
		s:box("Harbor", { h[3], h[3] * 0.9, h[3] }, { h[1], 0.2 + h[3] * 0.36, h[2] }, "wall", { on = big, rot = { 0, h[4], 0 }, d = if i < 3 then 1 else 2 })
		s:box("Harbor", { h[3] * 0.86, h[3] * 0.86, h[3] * 1.16 }, { h[1], 0.2 + h[3] * 0.84, h[2] }, "roof", { on = big, rot = { 0, h[4], 45 }, d = if i < 3 then 1 else 2 })
		s:box("Harbor", { h[3] * 0.24, h[3] * 0.3, h[3] * 1.04 }, { h[1], 0.2 + h[3] * 0.36, h[2] }, "lamp", { on = big, rot = { 0, h[4], 0 }, mat = "neon", d = 2 })
	end
	for i, f in { { 0.35, 0.75, -0.9 }, { -0.5, 0.8, -0.7 }, { 0.15, 0.6, -1.2 }, { -0.2, 0.75, -1.0 }, { 0.9, 0.7, 0.2 }, { -0.9, 0.75, 0.3 } } do
		s:patch("Head", { 2.16, 1.74, 2.0 }, { 0, 0.02, -0.2 }, nil, { f[1], f[2], f[3] }, { 0.14 + (i % 3) * 0.05, 0.14 + (i % 3) * 0.05 }, "stone", { on = big, d = 2, shadow = false }, 0.05)
	end

	-- ───── animation ─────
	s:clip("idle", {
		length = 4.8, loop = true,
		waves = {
			{ "Bubble", "y", 0.16, 2.4 }, { "Body", "rx", 5, 2.4, 0.2 }, { "Body", "rz", 4, 4.8 }, { "Body", "ry", 6, 4.8, 0.3 },
			{ "Tail1", "rx", 9, 1.2 }, { "Tail2", "rx", 13, 1.2, -0.12 }, { "Tail3", "rx", 16, 1.2, -0.24 }, { "Fluke", "rx", 20, 1.2, -0.36 },
			{ "FinL", "rz", 14, 1.6 }, { "FinR", "rz", 14, 1.6, 0.5 }, { "FinL", "ry", 8, 1.6, 0.25 }, { "FinR", "ry", 8, 1.6, 0.25 },
			{ "Boat", "rz", 5, 2.4 }, { "Boat", "rx", 4, 1.6, 0.3 }, { "Jaw", "rx", 1.5, 2.4 },
		},
		keys = {
			Body = { { 0, 0, 0, 0 }, { 2.4, 0, 0, 0 }, { 2.75, -4, 0, 0, z = 0.3 }, { 2.98, 6, 0, 0, z = -0.5, e = "in" }, { 3.2, 2, 0, 0, z = -0.2, e = "out" }, { 3.9, 0, 0, 0 } },
			Boat = { { 0, 0, 0, 0 }, { 2.98, 0, 0, 0 }, { 3.12, 0, 0, 14, y = 0.3, e = "out" }, { 3.4, 0, 0, -8, y = 0, e = "in" }, { 3.7, 0, 0, 0 } },
		},
		faces = { { 2.98, "happy" }, { 3.6, "open" } },
	})
	s:clip("walk", {
		length = 0.9, loop = true,
		waves = {
			{ "Bubble", "y", 0.2, 0.9 }, { "Body", "ry", 5, 0.9 }, { "Tail1", "rx", 15, 0.9 }, { "Tail2", "rx", 20, 0.9, -0.14 }, { "Tail3", "rx", 24, 0.9, -0.28 }, { "Fluke", "rx", 28, 0.9, -0.42 },
			{ "FinL", "rz", 10, 0.9 }, { "FinR", "rz", 10, 0.9, 0.5 }, { "Boat", "rx", 7, 0.45 },
		},
		keys = { Body = { { 0, 9, 0, 0, z = -0.35 } }, FinL = { { 0, 0, 34, 0 } }, FinR = { { 0, 0, -34, 0 } }, Boat = { { 0, -12, 0, 0, z = 0.12 } }, Sand = { { 0, -8, 0, 0 } } },
	})
	-- in a fight she bounces around the enemy like a ball. She lands at 0, her boat a little later
	s:clip("bounce", {
		length = BOUNCE, loop = true,
		waves = {
			{ "Tail1", "rx", 14, BOUNCE }, { "Tail2", "rx", 20, BOUNCE, -0.14 }, { "Tail3", "rx", 24, BOUNCE, -0.28 }, { "Fluke", "rx", 28, BOUNCE, -0.42 },
		},
		keys = {
			Bubble = { { 0, 0, 0, 0, y = -0.3 }, { BOUNCE * 0.1, 0, 0, 0, y = -0.42, e = "out" }, { BOUNCE * 0.55, 0, 0, 0, y = 2.5, e = "out" }, { BOUNCE, 0, 0, 0, y = -0.3, e = "in" } },
			Body = { { 0, 8, 0, 0, y = -0.25 }, { BOUNCE * 0.22, -20, 0, 0, z = -0.25, e = "out" }, { BOUNCE * 0.55, 4, 0, 0, y = 0.2 }, { BOUNCE * 0.8, 24, 0, 0, y = 0.25 }, { BOUNCE, 8, 0, 0, y = -0.25, e = "in" } },
			Sand = { { 0, 0, 0, 0 }, { BOUNCE * 0.3, 0, 0, 0, y = -0.1 }, { BOUNCE * 0.75, 0, 0, 0, y = 0.3 }, { BOUNCE, 0, 0, 0 } },
			FinL = { { 0, 0, 0, 34 }, { BOUNCE * 0.3, 0, 30, -34, e = "out" }, { BOUNCE * 0.8, 0, 0, 30 }, { BOUNCE, 0, 0, 34 } },
			FinR = { { 0, 0, 0, -34 }, { BOUNCE * 0.3, 0, -30, 34, e = "out" }, { BOUNCE * 0.8, 0, 0, -30 }, { BOUNCE, 0, 0, -34 } },
			Boat = { { 0, 6, 0, 0, y = 0.55 }, { BOUNCE * 0.14, -10, 0, 0, y = -0.1, e = "in" }, { BOUNCE * 0.5, 4, 0, 0, y = 0 }, { BOUNCE * 0.8, 10, 0, 6, y = 0.3 }, { BOUNCE, 6, 0, 0, y = 0.55 } },
		},
		faces = { { 0, "happy" }, { BOUNCE * 0.25, "open" } },
	})
	-- Spout: she tips nose down, then throws her head up and blows
	s:clip("attack", {
		length = 0.85, hit = 0.34,
		keys = {
			Body = { { 0, 0, 0, 0 }, { 0.2, -30, 0, 0, z = 0.5, y = -0.1, e = "out" }, { 0.34, 24, 0, 0, z = -0.3, y = 0.1, e = "in" }, { 0.5, 16, 0, 0, z = 0 }, { 0.85, 0, 0, 0 } },
			Jaw = { { 0, 0, 0, 0 }, { 0.2, 8, 0, 0 }, { 0.32, -22, 0, 0, y = -0.05, e = "snap" }, { 0.55, -18, 0, 0 }, { 0.8, 0, 0, 0 } },
			Tail1 = { { 0, 0, 0, 0 }, { 0.2, 22, 0, 0 }, { 0.34, -30, 0, 0, e = "in" }, { 0.85, 0, 0, 0 } }, Tail2 = { { 0, 0, 0, 0 }, { 0.22, 26, 0, 0 }, { 0.38, -34, 0, 0, e = "in" }, { 0.85, 0, 0, 0 } },
			Fluke = { { 0, 0, 0, 0 }, { 0.22, 30, 0, 0 }, { 0.42, -40, 0, 0, e = "in" }, { 0.85, 0, 0, 0 } },
			FinL = { { 0, 0, 0, 0 }, { 0.2, 0, 20, -20 }, { 0.34, 0, 50, 24, e = "in" }, { 0.85, 0, 0, 0 } }, FinR = { { 0, 0, 0, 0 }, { 0.2, 0, -20, 20 }, { 0.34, 0, -50, -24, e = "in" }, { 0.85, 0, 0, 0 } },
			Bubble = { { 0, 0, 0, 0 }, { 0.08, 0, 0, 0, y = -0.4, e = "out" }, { 0.26, 0, 0, 0, y = 1.7, z = 0.25, e = "out" }, { 0.36, 0, 0, 0, y = 1.5, z = -0.4, e = "in" }, { 0.62, 0, 0, 0, y = -0.3, e = "in" }, { 0.85, 0, 0, 0 } },
			Boat = { { 0, 0, 0, 0 }, { 0.36, 0, 0, 0 }, { 0.5, 24, 0, 0, y = 0.5, e = "out" }, { 0.75, -8, 0, 0 }, { 0.85, 0, 0, 0 } },
		},
		faces = { { 0, "blink" }, { 0.26, "angry" }, { 0.7, "open" } },
	})
	-- Bubble Trap: a fast loop inside her water, then one big round breath
	s:clip("special", {
		length = 1.3, hit = 0.72,
		keys = {
			Body = { { 0, 0, 0, 0 }, { 0.14, -20, 0, 0, z = 0.5 }, { 0.56, 340, 0, 0, z = 0.4, e = "smooth" }, { 0.72, 354, 0, 0, z = -0.35, e = "in" }, { 1.0, 357, 0, 0, z = -0.15 }, { 1.3, 360, 0, 0 } },
			Jaw = { { 0, 0, 0, 0 }, { 0.56, 0, 0, 0 }, { 0.72, -26, 0, 0, e = "snap" }, { 1.0, -20, 0, 0 }, { 1.2, 0, 0, 0 } },
			Tail1 = { { 0, 0, 0, 0 }, { 0.3, -34, 0, 0 }, { 0.72, 10, 0, 0 }, { 1.3, 0, 0, 0 } }, Tail2 = { { 0, 0, 0, 0 }, { 0.3, -42, 0, 0 }, { 0.72, 14, 0, 0 }, { 1.3, 0, 0, 0 } }, Tail3 = { { 0, 0, 0, 0 }, { 0.3, -42, 0, 0 }, { 0.72, 14, 0, 0 }, { 1.3, 0, 0, 0 } },
			FinL = { { 0, 0, 0, 0 }, { 0.3, 0, 46, 0 }, { 0.72, 0, -20, -30, e = "in" }, { 1.3, 0, 0, 0 } }, FinR = { { 0, 0, 0, 0 }, { 0.3, 0, -46, 0 }, { 0.72, 0, 20, 30, e = "in" }, { 1.3, 0, 0, 0 } },
			Bubble = { { 0, 0, 0, 0 }, { 0.12, 0, 0, 0, y = -0.45, e = "out" }, { 0.56, 0, 0, 0, y = 2.6, e = "out" }, { 0.72, 0, 0, 0, y = 2.4, z = -0.5, e = "in" }, { 1.06, 0, 0, 0, y = -0.35, e = "in" }, { 1.3, 0, 0, 0 } },
			Boat = { { 0, 0, 0, 0 }, { 0.55, 0, 360, 0, y = 0.55, e = "out" }, { 0.8, 0, 360, 0, y = 0, e = "in" }, { 1.3, 0, 360, 0 } },
		},
		faces = { { 0, "happy" }, { 0.56, "open" }, { 0.7, "blink" }, { 1.0, "happy" } },
	})
	-- The Whole Sea: up from the deep, one leap over everything, and down flat. Hit at 2 seconds
	s:clip("ultimate", {
		length = 3.2, hit = 2, hold = true, fade = 0.05,
		keys = {
			Body = { { 0, 24, 0, 0 }, { 0.8, 16, 0, 0 }, { 1.2, 0, 0, 0 }, { 1.6, -10, 0, 0 }, { 2, -6, 0, 0, e = "in" }, { 2.4, 6, 0, 0, e = "out" }, { 3.2, 0, 0, 0 } },
			Head = { { 0, 14, 0, 0 }, { 0.9, 18, 0, 0 }, { 1.4, -6, 0, 0 }, { 2, -16, 0, 0 }, { 2.5, 4, 0, 0 }, { 3.2, 0, 0, 0 } },
			Jaw = { { 0, 0, 0, 0 }, { 0.7, -6, 0, 0 }, { 1.1, -24, 0, 0, e = "out" }, { 1.8, -18, 0, 0 }, { 2, 0, 0, 0, e = "in" }, { 3.2, 0, 0, 0 } },
			Tail1 = { { 0, -22, 0, 0 }, { 0.5, 24, 0, 0 }, { 1.0, -26, 0, 0 }, { 1.5, 22, 0, 0 }, { 2, 14, 0, 0 }, { 2.4, -8, 0, 0 }, { 3.2, 0, 0, 0 } },
			Tail2 = { { 0, -28, 0, 0 }, { 0.55, 30, 0, 0 }, { 1.05, -32, 0, 0 }, { 1.55, 28, 0, 0 }, { 2, 18, 0, 0 }, { 2.4, -10, 0, 0 }, { 3.2, 0, 0, 0 } },
			Tail3 = { { 0, -30, 0, 0 }, { 0.6, 34, 0, 0 }, { 1.1, -36, 0, 0 }, { 1.6, 30, 0, 0 }, { 2, 20, 0, 0 }, { 3.2, 0, 0, 0 } },
			Fluke = { { 0, -30, 0, 0 }, { 0.65, 38, 0, 0 }, { 1.15, -40, 0, 0 }, { 1.65, 34, 0, 0 }, { 2.1, -30, 0, 0 }, { 3.2, 0, 0, 0 } },
			FinL = { { 0, 0, 40, 10 }, { 0.8, 0, 20, -30 }, { 1.2, 0, -10, -46, e = "out" }, { 2, 0, -6, 30, e = "in" }, { 3.2, 0, 0, 0 } },
			FinR = { { 0, 0, -40, -10 }, { 0.8, 0, -20, 30 }, { 1.2, 0, 10, 46, e = "out" }, { 2, 0, 6, -30, e = "in" }, { 3.2, 0, 0, 0 } },
		},
		faces = { { 0, "open" }, { 1.0, "happy" }, { 1.75, "blink" }, { 2.3, "happy" } },
	})
	s:clip("appear", {
		length = 1.5,
		keys = {
			Bubble = { { 0, 0, 0, 0, y = -2.6 }, { 0.55, 0, 0, 0, y = 0.7, e = "out" }, { 0.85, 0, 0, 0, y = -0.2, e = "in" }, { 1.1, 0, 0, 0, y = 0 } },
			Body = { { 0, -70, 0, 0, y = -0.8 }, { 0.5, 10, 180, 0 }, { 0.95, 0, 360, 0 }, { 1.5, 0, 360, 0 } },
			Boat = { { 0, 0, 0, 0, y = 2 }, { 0.8, 0, 0, 20, y = 2.4 }, { 1.15, 0, 0, 0, y = 0, e = "in" }, { 1.3, 0, 0, -8 }, { 1.5, 0, 0, 0 } },
		},
		faces = { { 0, "blink" }, { 0.8, "open" }, { 1.0, "happy" } },
	})
	s:clip("hurt", {
		length = 0.45,
		keys = {
			Body = { { 0, 0, 0, 0 }, { 0.08, 14, 0, 20, z = 0.4, e = "snap" }, { 0.45, 0, 0, 0 } }, Boat = { { 0, 0, 0, 0 }, { 0.1, 0, 0, 28, y = 0.3 }, { 0.45, 0, 0, 0 } },
			FinL = { { 0, 0, 0, 0 }, { 0.08, 0, 0, -40, e = "snap" }, { 0.45, 0, 0, 0 } }, FinR = { { 0, 0, 0, 0 }, { 0.08, 0, 0, 40, e = "snap" }, { 0.45, 0, 0, 0 } },
		},
		faces = { { 0, "hurt" } },
	})
	-- her water bursts and she flops on the ground, boat on her head
	s:clip("fall", {
		length = 1.6, hold = true,
		keys = {
			Bubble = { { 0, 0, 0, 0 }, { 0.25, 0, 0, 0, y = 0.3, e = "out" }, { 0.6, 0, 0, 0, y = -2.35, e = "in" }, { 0.75, 0, 0, 0, y = -2.1, e = "out" }, { 0.9, 0, 0, 0, y = -2.35, e = "in" } },
			Sand = { { 0, 0, 0, 0 }, { 0.3, 0, 0, 0 }, { 0.6, 0, 0, 0, y = 1.4 } },
			Body = { { 0, 0, 0, 0 }, { 0.25, 20, 0, 0 }, { 0.6, -4, 0, 24, e = "in" }, { 1.6, -2, 0, 30 } }, Tail1 = { { 0, 0, 0, 0 }, { 0.6, 14, 0, 0 }, { 0.8, -10, 0, 0 }, { 1.0, 6, 0, 0 }, { 1.6, -4, 0, 0 } },
			FinL = { { 0, 0, 0, 0 }, { 0.6, 0, 0, 34 }, { 1.6, 0, 0, 30 } }, FinR = { { 0, 0, 0, 0 }, { 0.6, 0, 0, -44 }, { 1.6, 0, 0, -20 } },
			Boat = { { 0, 0, 0, 0 }, { 0.3, 0, 90, 0, y = 0.6, e = "out" }, { 0.8, 0, 200, 10, y = -1.62, e = "in" }, { 1.6, 0, 200, 14, y = -1.62 } },
		},
		faces = { { 0, "hurt" } },
	})
	s:clip("happy", {
		length = 1.4,
		keys = {
			Body = { { 0, 0, 0, 0 }, { 0.16, -16, 0, 0 }, { 0.7, 0, 0, 360, y = 0.1, z = 0.3, e = "smooth" }, { 1.0, 20, 0, 360, y = 0.1, z = 0.2 }, { 1.4, 0, 0, 360 } },
			Boat = { { 0, 0, 0, 0 }, { 0.4, 0, 180, 0, y = 0.7, e = "out" }, { 0.8, 0, 360, 0, y = 0, e = "in" }, { 1.4, 0, 360, 0 } },
			Jaw = { { 0, 0, 0, 0 }, { 0.8, -18, 0, 0 }, { 1.2, -18, 0, 0 }, { 1.4, 0, 0, 0 } },
		},
		faces = { { 0, "happy" } },
	})

	-- ───── her water ─────
	s:aura(function(d, t, c)
		local cf: CFrame = c.bone("Bubble")
		local at = cf.Position
		local fall = c.clip("fall")
		if c.big then
			-- only the harbor light turning
			local lamp = c.socket("Lamp").Position
			local size = (c.socket("Lamp").Position - c.bone("Body").Position).Magnitude
			local dir = Vector3.new(math.cos(t * 2.4), 0.05, math.sin(t * 2.4))
			for i, long in { 8, 5.6, 3.6, 2 } do -- it fades with distance
				d:cone(Draw.along(lamp + dir * size * long, -dir), size * long * 0.13, size * long, Color3.fromHex("FFF4C4"), 0.05 + i * 0.035)
			end
			d:ball(lamp, size * 0.3, Color3.fromHex("FFFBE6"), 0.5)
			d:light(lamp, Color3.fromHex("FFE58A"), size * 6, 1.2)
			return
		end
		-- the ball itself, never the same shape twice
		local pop = if fall then fall - 0.28 else -1
		if pop < 0 then
			local grow = 1
			local appear = c.clip("appear")
			if appear and appear < 0.7 then
				grow = Ease.back(Ease.at(appear, 0, 0.7))
			end
			local kick = 0
			for _, move in { { "attack", 0.34 }, { "special", 0.72 }, { "hurt", 0.06 }, { "idle", 2.98 } } do
				local now = c.clip(move[1])
				if now and now > move[2] then
					kick += math.sin((now - move[2]) * 26) * math.exp(-(now - move[2]) * 6) * (if move[1] == "idle" then 0.5 else 1)
				end
			end
			for clip, land in LANDS do
				local now: number? = c.clip(clip)
				if now and now >= land then
					local since: number = if clip == "bounce" then now % BOUNCE else now - land
					kick += math.cos(since * 24) * math.exp(-since * 7) * 1.7
					splat(d, c.root, since, t)
				end
			end
			local a, b = 0.028 * math.sin(t * 2.6) + 0.07 * kick, 0.022 * math.sin(t * 3.4 + 1)
			local size = Vector3.new(SIZE * (1 + a), SIZE * (1 - a + b), SIZE * (1 - b)) * grow
			d:ball(cf, size, WATER, 0.17, "smooth")
			d:ball(cf, size * 1.015, SKIN, 0.55, "field")
			-- glints, on both sides so one always faces the camera
			for side = -1, 1, 2 do
				local spin = CFrame.new(at) * CFrame.Angles(0, math.rad(35 * side), 0)
				local face = spin * CFrame.Angles(math.rad(-40 * side), 0, 0) * CFrame.new(0, 0, side * SIZE * 0.49 * grow) * CFrame.Angles(0, 0, math.rad(22 * side))
				d:ball(face, Vector3.new(0.95, 0.34, 0.05), FOAM, 0.85)
				d:ball(face * CFrame.new(0.78, -0.16, 0), Vector3.new(0.24, 0.2, 0.05), FOAM, 0.85)
			end
			-- fish that live with her
			local fish = if d.low then 1 else 3
			for i = 1, fish do
				local ang = t * (0.9 + i * 0.12) + i * 2.2
				local r, y = 1.72 + 0.12 * math.sin(t + i), -0.9 + i * 0.42 + 0.2 * math.sin(t * 1.3 + i)
				local spot = CFrame.new(at) * CFrame.new(math.cos(ang) * r * grow, y * grow, math.sin(ang) * r * grow) * CFrame.Angles(0, -ang, 0)
				local color = if i % 2 == 0 then FISH2 else FISH
				d:ball(spot, Vector3.new(0.12, 0.2, 0.34), color, 1, "smooth")
				d:box(spot * CFrame.new(0, 0, -0.2) * CFrame.Angles(math.rad(45), 0, 0) * CFrame.Angles(0, math.sin(t * 14 + i) * 0.4, 0), Vector3.new(0.04, 0.14, 0.14), color, 1, "smooth")
			end
		else
			d:sparks(at + Vector3.new(0, -1, 0), pop, { n = 34, seed = 5, color = SKIN, color2 = FOAM, speed = 15, gravity = 34, size = 0.42, long = 1.7, life = 0.8, mat = "smooth" })
			d:ring(c.root * CFrame.new(0, 0.12, 0), 1 + 7 * Ease.outCubic(Ease.at(pop, 0, 0.6)), 0.5, FOAM, 1 - Ease.at(pop, 0.1, 0.6))
		end
		-- bubbles: a stream from her blowhole and strays around the ball
		if not fall then
			local n = if d.low then 5 else 12
			for i = 1, n do
				local seed = i * 4.7
				local x = (t / (1.7 + Ease.rand(seed)) + Ease.rand(seed + 1)) % 1
				local from = if i % 3 == 0 then c.socket("Blow").Position else at + Vector3.new((Ease.rand(seed + 2) - 0.5) * 4, -1.7, (Ease.rand(seed + 3) - 0.5) * 4)
				local up = if i % 3 == 0 then 3 else 5.6
				local spot = from + Vector3.new(math.sin(t * 2.4 + seed) * 0.22, x * up, math.cos(t * 2 + seed) * 0.22)
				local w = (0.16 + 0.26 * Ease.rand(seed + 4)) * math.min(1, x * 5) * (if x > 0.94 then 1.5 else 1)
				local fade = 1 - Ease.at(x, 0.94, 1)
				d:ball(spot, w, SKIN, 0.5 * fade, "field")
				d:ball(spot, w * 0.92, FOAM, 0.22 * fade, "smooth")
				if not d.low then
					d:ball(spot + Vector3.new(w * 0.2, w * 0.24, -w * 0.24), w * 0.24, FOAM, fade)
				end
			end
		end
		-- drips land in the wet patch under her
		local ground: CFrame = c.root * CFrame.new(0, 0.07, 0)
		d:disc(ground, 1.9 + 0.08 * math.sin(t * 2), WATER, 0.28 * c.power)
		d:ring(ground * CFrame.new(0, 0.02, 0), 1.95 + 0.08 * math.sin(t * 2), 0.09, FOAM, 0.75 * c.power)
		if not fall then
			for i = 1, 3 do
				local x = (t * 0.8 + i / 3) % 1
				local px, pz = math.cos(i * 2.3) * 0.9, math.sin(i * 2.3) * 0.9
				local bottom = at.Y - SIZE * 0.46
				if x < 0.45 then
					local y = bottom - (bottom - 0.1) * Ease.inQuad(x / 0.45)
					d:ball((ground * CFrame.new(px, 0, pz)).Position * Vector3.new(1, 0, 1) + Vector3.new(0, y, 0), Vector3.new(0.13, 0.3, 0.13), SKIN, 0.9)
				else
					local k = (x - 0.45) / 0.55
					d:ring(ground * CFrame.new(px, 0.03, pz), 0.1 + k * 0.9, 0.06, FOAM, 0.9 * (1 - k))
				end
			end
		end
		d:light(at, WATER, 12, 0.7 * c.power)
		if c.power > 0.5 and not d.low then
			d:ring(ground * CFrame.new(0, 0.01, 0) * CFrame.Angles(0, t * 0.5, 0), 2.5, 0.08, DEEP, 0.6, 70)
			d:ring(ground * CFrame.new(0, 0.01, 0) * CFrame.Angles(0, t * 0.5 + 2.1, 0), 2.5, 0.08, DEEP, 0.6, 70)
			d:ring(ground * CFrame.new(0, 0.01, 0) * CFrame.Angles(0, t * 0.5 + 4.2, 0), 2.5, 0.08, DEEP, 0.6, 70)
		end
	end)
end
