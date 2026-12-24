--!strict
-- Smokestack: a hermit crab that lives in a brick furnace. It has never found out who else lives in there.
-- Habit: it knocks on its own door, and something inside knocks back.
local Kit = require(script.Parent.Parent.Parent.Kit)
local Ease, Legs = Kit.Ease, Kit.Legs

local GLOW, HOT, EMBER, SOOT, HAZE = Color3.fromHex("FFB23E"), Color3.fromHex("FFE3A0"), Color3.fromHex("F2522E"), Color3.fromHex("3A3040"), Color3.fromHex("8A6A6E")

return function(s: Kit.Builder)
	s:palette({
		crab = "F2522E", cream = "FFD9A3", brick = "7A2F33", tile = "C4623F", iron = "2E2A38", glow = "FFB23E", eye = "FFA51F",
	})
	s.info.side = 0.5 -- at the player's side it is shown this much smaller

	s:bone("Body", "Root", { 0, 1.25, -0.2 })
	s:bone("House", "Body", { 0, 0.1, 1.15 }, { 5, 0, 0 })
	s:bone("Crab", "Body", { 0, 0, 0 })

	-- ───── the house: a beehive kiln with a crooked chimney ─────
	s:cyl("House", 4.12, 0.36, { 0, 0.14, 0 }, "iron")
	s:cyl("House", 3.9, 1.95, { 0, 1.05, 0 }, "brick")
	local dome = { 3.94, 3.1, 3.94 }
	s:ball("House", dome, { 0, 1.98, 0 }, "brick")
	s:cyl("House", 4.06, 0.2, { 0, 2.02, 0 }, "iron", { d = 2 })
	-- loose bricks, laid by someone in a hurry
	local function brick(angle: number, y: number, wide: number, d: number)
		local r = 1.94
		if y > 2.1 then
			r = 1.97 * math.sqrt(math.max(0, 1 - ((y - 1.98) / 1.55) ^ 2))
		end
		local a = math.rad(angle)
		local lean = if y > 2.1 then math.deg(math.asin(math.clamp((y - 1.98) / 1.55, 0, 0.9))) * 0.86 else 0
		s:box("House", { wide, 0.3, 0.16 }, { math.sin(a) * r, y, -math.cos(a) * r }, "tile", { rot = { lean, -angle, (angle * 7) % 5 - 2 }, d = d, shadow = false })
	end
	for i, b in {
		{ 62, 0.55, 0.62 }, { 84, 0.95, 0.5 }, { 58, 1.35, 0.5 }, { 104, 0.55, 0.5 }, { 118, 1.4, 0.62 }, { 142, 0.72, 0.6 }, { 158, 1.68, 0.5 },
		{ -60, 0.9, 0.6 }, { -80, 1.4, 0.5 }, { -98, 0.6, 0.62 }, { -122, 1.1, 0.5 }, { -146, 1.62, 0.62 }, { -150, 0.55, 0.5 },
		{ 74, 2.5, 0.56 }, { 128, 2.72, 0.5 }, { -70, 2.62, 0.6 }, { -118, 2.45, 0.56 }, { -160, 2.8, 0.5 }, { 176, 2.42, 0.6 },
	} do
		brick(b[1], b[2], b[3], if i % 2 == 0 then 3 else 2)
	end

	-- round window at the back: somebody left the light on
	s:cyl("House", 1.26, 0.4, { 0, 1.12, 1.9 }, "tile", { rot = { 90, 0, 0 }, d = 2 })
	s:cyl("House", 0.94, 0.42, { 0, 1.12, 1.92 }, "glow", { mat = "neon", rot = { 90, 0, 0 } })
	s:box("House", { 0.12, 1.0, 0.12 }, { 0, 1.12, 2.12 }, "iron", { d = 2 })
	s:box("House", { 1.0, 0.12, 0.12 }, { 0, 1.12, 2.12 }, "iron", { d = 2 })

	-- the arch, the fire behind it, and an iron door with three slits
	s:box("House", { 1.86, 1.0, 1.0 }, { 0, 1.42, -1.62 }, "tile")
	s:cyl("House", 1.86, 1.0, { 0, 1.92, -1.62 }, "tile", { rot = { 90, 0, 0 } })
	s:box("House", { 1.44, 0.96, 0.1 }, { 0, 1.42, -2.09 }, "glow", { mat = "neon" })
	s:cyl("House", 1.44, 0.1, { 0, 1.9, -2.09 }, "glow", { mat = "neon", rot = { 90, 0, 0 } })
	s:box("House", { 2.1, 0.2, 0.5 }, { 0, 0.88, -2.05 }, "tile", { d = 2 })
	s:box("House", { 0.4, 0.5, 0.2 }, { 0, 2.82, -2.06 }, "crab", { d = 2, rot = { 0, 0, 0 } })
	s:bone("Door", "House", { -0.74, 1.5, -2.2 })
	s:box("Door", { 1.48, 0.98, 0.16 }, { 0.74, -0.08, 0 }, "iron")
	s:cyl("Door", 1.48, 0.16, { 0.74, 0.4, 0 }, "iron", { rot = { 90, 0, 0 } })
	for i, x in { 0.38, 0.74, 1.1 } do
		s:box("Door", { 0.17, if i == 2 then 1.0 else 0.72, 0.08 }, { x, if i == 2 then 0.32 else 0.22, -0.09 }, "glow", { mat = "neon" })
	end
	s:box("Door", { 1.1, 0.13, 0.1 }, { 0.6, -0.3, -0.1 }, "tile", { d = 3 })
	s:ball("Door", { 0.22, 0.22, 0.2 }, { 1.3, -0.12, -0.16 }, "cream", { d = 2 })

	-- the chimney leans the way the wind blew on the day it was built
	s:bone("Stack1", "House", { 0.72, 3.0, 0.55 }, { 4, 0, -10 })
	s:cyl("Stack1", 1.12, 0.3, { 0, 0.14, 0 }, "iron", { d = 2 })
	s:cyl("Stack1", 0.92, 0.95, { 0, 0.42, 0 }, "tile")
	s:bone("Stack2", "Stack1", { 0, 0.8, 0 }, { 0, 0, 19 })
	s:cyl("Stack2", 0.82, 0.78, { 0, 0.3, 0 }, "tile")
	s:cyl("Stack2", 1.08, 0.26, { 0, 0.74, 0 }, "iron")
	s:cyl("Stack2", 0.66, 0.06, { 0, 0.88, 0 }, "glow", { mat = "neon" })
	s:sway({ "Stack1", "Stack2" }, { stiff = 130, damp = 8, lift = 15, wind = 2 })

	-- ───── the crab ─────
	local back = { 3.3, 1.5, 2.6 }
	s:ball("Crab", back, { 0, 0.12, -0.75 }, "crab")
	s:ball("Crab", { 2.7, 1.1, 2.3 }, { 0, -0.24, -0.78 }, "cream")
	s:patch("Crab", back, { 0, 0.12, -0.75 }, nil, { 0.5, 0.75, -0.6 }, { 0.42, 0.34 }, "tile", { d = 3 })
	s:patch("Crab", back, { 0, 0.12, -0.75 }, nil, { -0.62, 0.7, -0.42 }, { 0.34, 0.28 }, "tile", { d = 3 })
	-- mouth with a small moustache of feet
	s:ball("Crab", { 1.2, 0.62, 0.5 }, { 0, -0.06, -1.9 }, "cream", { d = 2 })
	s:mirror(function(side, L)
		s:curve("Crab", { { side * 0.12, 0.02, -2.12, 0.24 }, { side * 0.34, -0.1, -2.2, 0.22 }, { side * 0.36, -0.36, -2.16, 0.14 } }, 2, "tile", { d = 2 })
		s:ball("Crab", { 0.4, 0.22, 0.12 }, { side * 0.92, 0.0, -1.84 }, "eye", { rot = { 0, side * -32, 0 }, d = 2, shadow = false })
		s:bone("Feel" .. L, "Crab", { side * 0.42, 0.42, -1.92 })
		s:curve("Feel" .. L, { { 0, 0, 0, 0.17 }, { side * 0.2, 0.6, -0.4, 0.16 }, { side * 0.75, 0.95, -0.75, 0.14 }, { side * 1.4, 0.72, -0.9, 0.12 } }, 5, "tile", { d = 2, long = 2.2 })
		s:sway({ "Feel" .. L }, { stiff = 50, damp = 5, lift = 30, wind = 7 })
	end)
	-- eyes on stalks
	s:bone("Eyes", "Crab", { 0, 0.5, -1.45 })
	s:mirror(function(side)
		s:curve("Eyes", { { side * 0.52, -0.1, 0.05, 0.46 }, { side * 0.74, 0.35, 0, 0.36 }, { side * 0.92, 0.8, 0, 0.36 } }, 2, "crab", { long = 3 })
		s:ball("Eyes", { 1.14, 1.34, 1.12 }, { side * 0.96, 1.15, 0.03 }, "crab")
	end)
	s:eyes("Eyes", { 0.96, 1.03, -0.5 }, { 0.86, 0.94 }, "eye", { turn = 8, tilt = 5 })

	-- the big claw, and the one it forgot to grow
	local function claw(L: string, side: number, k: number, n: number)
		local arm, fist, thumb = "Arm" .. L, "Claw" .. L, "Thumb" .. L
		s:bone(arm, "Crab", { side * 1.32, 0.18, -1.15 })
		s:curve(arm, { { 0, 0, 0, 0.6 * k + 0.1 }, { side * 0.55 * k, 0.1, -0.12, 0.66 * k }, { side * 0.95 * k, 0.12, -0.55 * k, 0.74 * k } }, n - 2, "crab")
		s:bone(fist, arm, { side * 0.95 * k, 0.16 * k, -0.6 * k }, { 15, side * 12, side * -14 })
		s:ball(fist, { 1.4 * k, 1.75 * k, 1.9 * k }, { 0, 0.05 * k, -0.62 * k }, "crab")
		s:patch(fist, { 1.4 * k, 1.75 * k, 1.9 * k }, { 0, 0.05 * k, -0.62 * k }, nil, { side, 0.25, -0.1 }, { 1.05 * k, 0.8 * k }, "tile", { d = 2 })
		-- lower finger
		s:curve(fist, { { 0, -0.3 * k, -1.1 * k, 0.95 * k }, { 0, -0.52 * k, -1.8 * k, 0.72 * k }, { 0, -0.36 * k, -2.5 * k, 0.4 * k }, { 0, 0.0, -2.86 * k, 0.2 * k } }, n, if n > 3 then { "crab", "crab", "crab", "cream" } else { "crab", "crab", "cream" }, { long = 3 })
		-- upper finger, the one that snaps
		s:bone(thumb, fist, { 0, 0.5 * k, -1.2 * k }, { 16, 0, 0 })
		s:curve(thumb, { { 0, 0, 0, 0.8 * k }, { 0, 0.32 * k, -0.6 * k, 0.72 * k }, { 0, 0.2 * k, -1.25 * k, 0.46 * k }, { 0, -0.2 * k, -1.62 * k, 0.2 * k } }, n, if n > 3 then { "crab", "crab", "crab", "cream" } else { "crab", "crab", "cream" }, { long = 3 })
		-- the inside of the claw is still hot
		s:ball(fist, { 0.3 * k, 0.2 * k, 1.3 * k }, { 0, -0.14 * k, -1.85 * k }, "glow", { mat = "neon", rot = { -12, 0, 0 }, d = 2 })
		for i = 1, if n > 3 then 3 else 0 do
			s:ball(thumb, { 0.26 * k, 0.3 * k, 0.26 * k }, { 0, (0.02 - 0.05 * i) * k, (-0.3 - 0.36 * i) * k }, "cream", { d = 3 })
		end
	end
	claw("R", 1, 1.15, 4)
	claw("L", -1, 0.62, 3)
	s:trail("ClawR", { 0, 0, -0.9 }, { 0, 0, -3.2 }, "glow")

	-- four pointed legs
	local legs, rest = {}, {}
	local function leg(name: string, side: number, hip: { number }, knee: { number }, foot: { number })
		local k, f = { knee[1] * side, knee[2], knee[3] }, { foot[1] * side, foot[2], foot[3] }
		s:bone(name, "Crab", { hip[1] * side, hip[2], hip[3] })
		s:curve(name, { { 0, 0, 0, 0.58 }, { k[1] * 0.55, k[2] * 0.66, k[3] * 0.5, 0.66 }, { k[1], k[2], k[3], 0.5 } }, 1, "crab", { long = 1.35 })
		s:bone(name .. "b", name, k)
		s:ball(name .. "b", { 0.56, 0.52, 0.56 }, { 0, 0, 0 }, "tile", { d = 2 })
		s:curve(name .. "b", { { 0, 0.1, 0, 0.5 }, { f[1] * 0.4, f[2] * 0.36, f[3] * 0.36, 0.48 }, { f[1] * 0.72, f[2] * 0.68, f[3] * 0.68, 0.32 }, { f[1] * 0.94, f[2] * 0.86, f[3] * 0.86, 0.14 } }, 2, { "crab", "iron" }, { long = 1.7 })
		legs[name] = { low = name .. "b", foot = f }
		rest[name] = { side * (hip[1] + knee[1] + foot[1]), hip[3] + knee[3] + foot[3] - 0.2 }
	end
	s:mirror(function(side, L)
		leg("LegF" .. L, side, { 1.2, -0.1, -0.55 }, { 0.92, 0.82, -0.3 }, { 0.42, -1.97, -0.22 })
		leg("LegB" .. L, side, { 1.15, -0.1, 0.25 }, { 0.98, 0.82, 0.3 }, { 0.42, -1.97, 0.3 })
	end)

	s:socket("Mouth", "Stack2", { 0, 1.0, 0 })
	s:socket("Chimney", "Stack2", { 0, 1.0, 0 })
	s:socket("Door", "House", { 0, 1.6, -2.3 })
	s:socket("Claw", "ClawR", { 0, 0.05, -2.6 })

	-- ───── animation ─────
	local function clip(name: string, def: { [string]: any }, feet: { [string]: { any } }?)
		s:clip(name, Legs.plant(s, legs, def, feet))
	end
	-- a foot's path while the body is turned by `yaw` degrees over its feet
	local function turned(name: string, yaw: number, path: { any }): { any }
		local r = math.rad(yaw)
		local x, z = rest[name][1], rest[name][2]
		local dx, dz = x * math.cos(r) + z * math.sin(r) - x, -x * math.sin(r) + z * math.cos(r) - z
		local out = {}
		for i, k in path do
			local key = table.clone(k)
			key[2], key[4] = (k[2] or 0) + dx, (k[4] or 0) + dz
			out[i] = key
		end
		return out
	end

	clip("idle", {
		length = 6, loop = true,
		waves = {
			-- rocks from side to side like a kettle about to boil, big enough to see at half the player's height
			{ "Body", "y", 0.13, 0.75 }, { "Body", "x", 0.16, 1.5 }, { "Body", "rz", 3, 1.5, 0.1 }, { "House", "rz", -4.5, 1.5 }, { "House", "rx", 2.2, 0.75, 0.2 }, { "Eyes", "ry", 14, 3 }, { "Eyes", "rz", 7, 1.5 }, { "Eyes", "y", 0.1, 0.75, 0.3 },
			{ "ArmR", "rx", 7, 1.5, 0.1 }, { "ArmL", "rx", 9, 1.5, 0.6 }, { "ThumbR", "rx", 11, 0.75 }, { "ThumbL", "rx", 16, 0.75, 0.5 }, { "FeelL", "rx", 14, 1.2 }, { "FeelR", "rx", 14, 1 },
		},
		keys = {
			-- a boxer's shuffle with the big claw. Then knock knock, a pause, and the door answers
			ArmR = { { 0, 0, 0, 0 }, { 0.6, 34, -14, 0, e = "back" }, { 0.75, 12, 24, 0, e = "in" }, { 0.95, 34, -14, 0, e = "back" }, { 1.12, 12, 28, 0, e = "in" }, { 1.5, 30, 0, 0 }, { 2.2, 0, 0, 0 }, { 2.6, 0, 0, 0 }, { 3.0, 52, 34, -8, e = "back" }, { 3.18, 48, 30, -8 }, { 3.26, 56, 42, -8, e = "in" }, { 3.4, 48, 30, -8 }, { 3.48, 56, 42, -8, e = "in" }, { 3.62, 46, 24, -8 }, { 4.6, 44, 20, -8 }, { 5.0, 0, 0, 0 } },
			ArmL = { { 0, 0, 0, 0 }, { 0.5, 0, 0, 0 }, { 0.75, 36, 14, 0, e = "back" }, { 0.95, 12, -22, 0, e = "in" }, { 1.12, 36, 14, 0, e = "back" }, { 1.32, 12, -24, 0, e = "in" }, { 1.8, 0, 0, 0 } },
			ClawR = { { 0, 0, 0, 0 }, { 2.6, 0, 0, 0 }, { 3.0, 44, 32, 0 }, { 4.6, 38, 26, 0 }, { 5.0, 0, 0, 0 } },
			Door = { { 0, 0, 0, 0 }, { 3.25, 0, 0, 0 }, { 3.28, 0, 0, 1.5 }, { 3.34, 0, 0, 0 }, { 3.47, 0, 0, 0 }, { 3.5, 0, 0, 1.5 }, { 3.56, 0, 0, 0 }, { 4.05, 0, 0, 0 }, { 4.13, 0, 15, 0, e = "out" }, { 4.24, 0, 0, 0, e = "in" }, { 4.34, 0, 24, 0, e = "out" }, { 4.5, 0, 0, 0, e = "in" } },
			Eyes = { { 0, 0, 0, 0 }, { 2.7, 0, 0, 0 }, { 3.0, 26, -4, 0 }, { 3.7, 26, -4, 0 }, { 3.8, 30, 4, 10 }, { 4.1, 30, 4, 10 }, { 4.2, 10, 0, 0, y = 0.15, e = "out" }, { 4.8, 0, 0, 0 } },
			Crab = { { 0, 0, 0, 0 }, { 4.05, 0, 0, 0 }, { 4.15, -5, 0, 0, y = -0.14, e = "out" }, { 4.32, -5, 0, 0, y = -0.14 }, { 4.4, -7, 0, 0, y = -0.2, e = "out" }, { 4.9, 0, 0, 0 } },
		},
		faces = { { 4.55, "happy" }, { 5.3, "open" } },
		cues = { { 3.26, "knock" }, { 3.48, "knock" }, { 4.13, "knock" }, { 4.34, "knock" } },
	})
	-- a crab walks sideways: the big claw goes first, the eyes look where it is going
	local yaw = 82
	local function scuttle(length: number, reach: number, lift: number): { [string]: { any } }
		return {
			LegFL = turned("LegFL", yaw, Legs.pace(length, 0, reach, lift)), LegBR = turned("LegBR", yaw, Legs.pace(length, 0.08, reach, lift)),
			LegFR = turned("LegFR", yaw, Legs.pace(length, 0.5, reach, lift)), LegBL = turned("LegBL", yaw, Legs.pace(length, 0.58, reach, lift)),
		}
	end
	clip("walk", {
		length = 0.44, loop = true, fade = 0.16,
		waves = { { "Body", "y", 0.09, 0.22, 0.2 }, { "House", "rz", 4.5, 0.44 }, { "House", "rx", 2.5, 0.22 }, { "Eyes", "y", 0.07, 0.22, 0.5 }, { "Eyes", "rz", 5, 0.44, 0.3 }, { "ThumbR", "rx", 10, 0.44 }, { "ThumbL", "rx", 16, 0.22 }, { "Door", "ry", 3, 0.22 } },
		keys = { Body = { { 0, 0, yaw, 0 } }, Eyes = { { 0, 4, -58, 0 } }, ArmR = { { 0, 10, -34, 0 } }, ArmL = { { 0, 26, -20, 0 } }, Door = { { 0, 0, 3, 0 } } },
		cues = { { 0.02, "step" }, { 0.24, "step" } },
	}, scuttle(0.44, 0.75, 0.6))

	-- short steps on the spot, for the dash that carries every punch
	local function skitter(from: number, till: number, step: number, order: number, stop: { any }): { any }
		local out = { { 0, 0, 0, 0 } } :: { any }
		local t = from + order * step * 0.5
		while t < till do
			table.insert(out, { t, 0, 0, 0.25, e = "lin" })
			table.insert(out, { t + step * 0.45, 0, 0.42, -0.1, e = "lin" })
			table.insert(out, { t + step * 0.9, 0, 0, -0.35, e = "lin" })
			t += step
		end
		for _, k in stop do
			table.insert(out, k)
		end
		return out
	end
	-- winds its whole body up behind the big claw and snaps it shut like a flint
	clip("attack", {
		length = 1.15, hit = 0.5,
		keys = {
			Body = { { 0, 0, 0, 0 }, { 0.37, -6, -42, 5, y = -0.24, z = 0.5, e = "out" }, { 0.5, 6, 40, -8, y = 0.08, z = -1.3, e = "in" }, { 0.58, 4, 50, -9, z = -1.35 }, { 0.8, 0, 38, -4, z = -0.8 }, { 1.15, 0, 0, 0 } },
			House = { { 0, 0, 0, 0 }, { 0.37, 6, 10, 6 }, { 0.52, -10, -16, -12, e = "out" }, { 0.7, 6, 6, 8 }, { 0.9, -3, 0, -4 }, { 1.1, 0, 0, 0 } },
			ArmR = { { 0, 0, 0, 0 }, { 0.37, 24, -58, 0, e = "out" }, { 0.5, 16, 52, 0, e = "in" }, { 0.58, 14, 66, 0 }, { 0.8, 8, 40, 0 }, { 1.15, 0, 0, 0 } },
			ClawR = { { 0, 0, 0, 0 }, { 0.37, 20, -26, 0 }, { 0.5, -20, 14, 0, e = "in" }, { 0.8, -10, 10, 0 }, { 1.15, 0, 0, 0 } },
			ThumbR = { { 0, 0, 0, 0 }, { 0.3, 52, 0, 0, e = "out" }, { 0.44, 58, 0, 0 }, { 0.5, -17, 0, 0, e = "in" }, { 0.9, -15, 0, 0 }, { 1.15, 0, 0, 0 } },
			ArmL = { { 0, 0, 0, 0 }, { 0.37, 18, 30, 0 }, { 0.5, 4, 46, 0 }, { 1.0, 0, 0, 0 } },
			Eyes = { { 0, 0, 0, 0 }, { 0.37, -8, 34, 0, y = -0.18 }, { 0.5, -10, -36, 0, y = -0.1 }, { 1.0, 0, 0, 0 } },
			Door = { { 0, 0, 0, 0 }, { 0.5, 0, 0, 0 }, { 0.58, 0, 20, 0, e = "out" }, { 0.76, 0, 0, 0, e = "in" } },
		},
		faces = { { 0, "angry" }, { 0.95, "open" } },
		cues = { { 0.42, "whoosh" }, { 0.5, "snap" } },
	}, {
		LegFL = skitter(0.02, 0.24, 0.12, 0, { { 0.4, 0, 0, 0 }, { 0.46, -0.1, 0.3, -0.7, e = "lin" }, { 0.52, -0.1, 0, -1.2, e = "in" }, { 0.8, -0.1, 0, -1.2 }, { 0.95, 0, 0.35, -0.5 }, { 1.1, 0, 0, 0 } }),
		LegFR = skitter(0.02, 0.24, 0.12, 1, { { 0.4, 0, 0, 0 }, { 0.47, 0.1, 0.4, -0.6, e = "lin" }, { 0.54, 0.2, 0, -1.1, e = "in" }, { 0.75, 0.2, 0, -1.1 }, { 0.9, 0, 0.35, -0.5 }, { 1.05, 0, 0, 0 } }),
		LegBL = skitter(0.02, 0.24, 0.12, 1, { { 0.4, 0, 0, 0 } }), LegBR = skitter(0.02, 0.24, 0.12, 0, { { 0.4, 0, 0, 0 } }),
	})
	-- three coughs: it bows, the chimney kicks, a coal goes up
	local COUGH = { 0.2, 0.45, 0.7 }
	local bow, kick, pipe, duck = { { 0, 0, 0, 0 } } :: { any }, { { 0, 0, 0, 0 } } :: { any }, { { 0, 0, 0, 0 } } :: { any }, { { 0, 0, 0, 0 } } :: { any }
	for i, t in COUGH do
		table.insert(bow, { t - 0.09, 5, 0, 0, y = 0.12, z = 0.15, e = "out" })
		table.insert(bow, { t, -13, 0, (i - 2) * 6, y = -0.42, z = 0.3, e = "in" })
		table.insert(kick, { t - 0.09, 12, 0, 0, y = -0.05, e = "out" })
		table.insert(kick, { t, -16, 0, (i - 2) * -7, y = 0.2, e = "in" })
		table.insert(pipe, { t - 0.09, 10, 0, 0, y = -0.24, e = "out" })
		table.insert(pipe, { t, -14, 0, 0, y = 0.28, e = "in" })
		table.insert(duck, { t - 0.07, 8, 0, 0, y = 0.1 })
		table.insert(duck, { t, -16, 0, 0, y = -0.42, e = "in" })
	end
	table.insert(bow, { 1.2, 0, 0, 0, e = "back" })
	table.insert(kick, { 1.1, 0, 0, 0, e = "back" })
	table.insert(pipe, { 1.0, 0, 0, 0, e = "back" })
	table.insert(duck, { 1.15, 6, 0, 0, y = 0.1 })
	table.insert(duck, { 1.5, 0, 0, 0 })
	clip("special", {
		length = 1.6, hit = 0.8,
		keys = {
			Body = bow, House = kick, Stack1 = pipe, Eyes = duck,
			ArmR = { { 0, 0, 0, 0 }, { 0.12, 12, -16, 0 }, { 0.9, 14, -20, 0 }, { 1.2, 40, 10, 0, e = "back" }, { 1.6, 0, 0, 0 } },
			ArmL = { { 0, 0, 0, 0 }, { 0.12, 12, 16, 0 }, { 0.9, 14, 20, 0 }, { 1.2, 46, -10, 0, e = "back" }, { 1.6, 0, 0, 0 } },
			ThumbR = { { 0, 0, 0, 0 }, { 0.95, 0, 0, 0 }, { 1.12, 40, 0, 0 }, { 1.2, -15, 0, 0, e = "in" }, { 1.3, 34, 0, 0 }, { 1.38, -15, 0, 0, e = "in" }, { 1.6, 0, 0, 0 } },
			Door = { { 0, 0, 0, 0 }, { 0.2, 0, 14, 0 }, { 0.3, 0, 0, 0 }, { 0.45, 0, 14, 0 }, { 0.55, 0, 0, 0 }, { 0.7, 0, 18, 0 }, { 0.85, 0, 0, 0 } },
		},
		faces = { { 0, "hurt" }, { 0.86, "happy" }, { 1.5, "open" } },
		cues = { { 0.2, "cough" }, { 0.45, "cough" }, { 0.7, "cough" } },
	})
	-- skids in sideways, knocks, ducks, and the door goes. Then one small tap on the glass
	clip("ultimate", {
		length = 3.2, hit = 2, fade = 0.02,
		keys = {
			Body = {
				{ 0, 0, 16, -13, y = 0.1 }, { 0.3, 0, 12, -15, y = -0.2 }, { 0.44, 0, -8, 11, y = -0.3, e = "out" }, { 0.58, 0, 0, 0, y = 0.05 }, { 0.92, 0, 0, 0 },
				{ 1.0, 9, 0, 0, y = 0.2, z = 0.7, e = "out" }, { 1.08, -6, 0, 0, y = -0.45, z = 0.9 }, { 1.3, -7, 0, 2, y = -0.45, z = 0.95 }, { 1.5, -7, 0, -2, y = -0.45, z = 0.95 }, { 1.68, 0, 0, 0, y = 0, z = 0.6 },
				{ 1.87, 10, -14, 4, y = 0.45, z = 0.5, e = "out" }, { 2.0, -8, 14, -3, y = -0.2, z = -0.5, e = "in" }, { 2.12, -8, 14, -3, y = -0.2, z = -0.5 }, { 2.4, 6, 0, 0, y = 0.4, e = "back" }, { 3.2, 0, 0, 0 },
			},
			House = { { 0, 0, 0, -8 }, { 0.3, 0, 0, -12 }, { 0.46, 0, 0, 14, e = "out" }, { 0.62, 0, 0, -4 }, { 0.74, 0, 0, 0 }, { 0.92, 0, 0, 0 }, { 1.0, 14, 0, 0, e = "out" }, { 1.1, -14, 0, 0, y = 0.3 }, { 1.6, -15, 0, 0, y = 0.3 }, { 1.76, 0, 0, 0 }, { 2.4, 5, 0, 0 }, { 3.2, 0, 0, 0 } },
			Eyes = { { 0, 0, 40, 8 }, { 0.36, 0, 34, 10 }, { 0.5, 0, -6, -8 }, { 0.58, 0, 0, 0 }, { 0.66, 24, 0, 0 }, { 0.88, 26, 0, 6 }, { 0.96, 10, 0, 0, y = 0.24, e = "out" }, { 1.04, -24, 0, 0, y = -0.6, e = "in" }, { 1.62, -24, 0, 0, y = -0.6 }, { 1.74, 4, 0, 0, y = 0.2, e = "back" }, { 1.88, 22, -14, 0 }, { 2.0, -16, 4, 0 }, { 2.4, 6, 0, 0, y = 0.12 }, { 3.2, 0, 0, 0 } },
			ArmR = { { 0, 0, -30, 0 }, { 0.42, 0, -20, 0 }, { 0.56, 50, 30, -8 }, { 0.62, 57, 43, -8, e = "in" }, { 0.71, 48, 30, -8 }, { 0.78, 57, 43, -8, e = "in" }, { 0.9, 44, 22, -8 }, { 1.0, 10, -30, 0, e = "out" }, { 1.6, 6, -34, 0 }, { 1.87, 76, -6, 0, e = "out" }, { 2.0, -12, 20, 0, e = "in" }, { 2.14, -12, 20, 0 }, { 2.4, 58, -10, 0, e = "back" }, { 3.2, 20, 0, 0 } },
			ClawR = { { 0, 0, 0, 0 }, { 0.42, 0, 0, 0 }, { 0.56, 42, 30, 0 }, { 0.9, 40, 28, 0 }, { 1.0, 0, 0, 0 }, { 1.6, 0, 0, 0 }, { 1.87, 34, 0, 0 }, { 2.0, -30, 0, 0, e = "in" }, { 2.14, -30, 0, 0 }, { 2.4, 20, 0, 0 }, { 3.2, 0, 0, 0 } },
			ArmL = { { 0, 20, 20, 0 }, { 0.6, 0, 0, 0 }, { 0.92, 0, 0, 0 }, { 1.02, 30, 44, 0, e = "out" }, { 1.6, 30, 44, 0 }, { 1.8, 0, 0, 0 }, { 2.4, 58, 10, 0, e = "back" }, { 3.2, 14, 0, 0 } },
			ThumbR = { { 0, 40, 0, 0 }, { 0.4, -14, 0, 0 }, { 2.3, -14, 0, 0 }, { 2.44, 44, 0, 0 }, { 2.52, -15, 0, 0, e = "in" }, { 2.64, 40, 0, 0 }, { 2.72, -15, 0, 0, e = "in" }, { 3.2, 0, 0, 0 } },
			ThumbL = { { 0, 0, 0, 0 }, { 2.34, 0, 0, 0 }, { 2.48, 50, 0, 0 }, { 2.56, -15, 0, 0, e = "in" }, { 2.68, 46, 0, 0 }, { 2.76, -15, 0, 0, e = "in" }, { 3.2, 0, 0, 0 } },
			Door = {
				{ 0, 0, 0, 0 }, { 0.62, 0, 0, 0 }, { 0.65, 0, 9, 0 }, { 0.7, 0, 0, 0 }, { 0.78, 0, 0, 0 }, { 0.81, 0, 12, 0 }, { 0.87, 0, 0, 0 }, { 0.98, 0, 0, 0 }, { 1.05, 0, 150, 0, e = "out" }, { 1.14, 0, 134, 0 }, { 1.24, 0, 146, 0 },
				{ 2.2, 0, 142, 0 }, { 2.44, 0, 0, 0, e = "in" }, { 2.52, 0, 16, 0, e = "out" }, { 2.62, 0, 0, 0, e = "in" },
			},
		},
		faces = { { 0, "angry" }, { 0.56, "open" }, { 1.0, "hurt" }, { 1.66, "open" }, { 1.8, "angry" }, { 2.3, "happy" } },
		cues = { { 0.62, "knock" }, { 0.78, "knock" }, { 1.0, "slam" }, { 2.0, "tink" }, { 2.44, "slam" } },
	}, {
		LegFL = { { 0, -0.7, 0, 0 }, { 0.4, -0.7, 0, 0 }, { 0.56, 0, 0, 0 } }, LegBL = { { 0, -0.7, 0, 0 }, { 0.4, -0.7, 0, 0 }, { 0.6, 0, 0, 0 } },
		LegFR = { { 0, -0.3, 0.5, 0 }, { 0.3, -0.3, 0.6, 0 }, { 0.44, 0, 0, 0, e = "in" } }, LegBR = { { 0, -0.3, 0.3, 0 }, { 0.3, -0.3, 0.4, 0 }, { 0.44, 0, 0, 0, e = "in" } },
	})
	-- the house lands first, empty. Then it grows legs
	local function pop(at: number, side: number): { any }
		return { { 0, side * -1.5, 1.9, 0.6, free = 1 }, { at, side * -1.5, 1.9, 0.6, free = 1 }, { at + 0.1, side * 0.3, 0.7, 0, free = 0, e = "out" }, { at + 0.2, 0, 0, 0, e = "in" } }
	end
	clip("appear", {
		length = 1.7, fade = 0,
		keys = {
			Body = { { 0, 0, 0, 14, y = 8 }, { 0.26, 0, 0, 4, y = -1.2, e = "in" }, { 0.36, 0, 0, -5, y = -0.95 }, { 0.46, 0, 0, 0, y = -1.22, e = "in" }, { 0.86, 0, 0, 0, y = -1.22 }, { 1.06, 0, 0, 0, y = 0.25, e = "out" }, { 1.2, 0, 0, 0, y = 0 } },
			Crab = { { 0, 0, 0, 0, y = 0.85, z = 1.5 }, { 0.9, 0, 0, 0, y = 0.85, z = 1.5 }, { 1.12, 0, 0, 0, e = "back" } },
			Eyes = { { 0, -40, 0, 0, y = -0.7 }, { 1.12, -40, 0, 0, y = -0.7 }, { 1.24, 0, -30, 0, y = 0.15, e = "back" }, { 1.36, 0, 30, 0 }, { 1.48, 0, 0, 0 } },
			ArmR = { { 0, 10, 60, 0, x = -0.9 }, { 1.0, 10, 60, 0, x = -0.9 }, { 1.2, 50, -20, 0, e = "back" }, { 1.5, 30, 0, 0 }, { 1.7, 0, 0, 0 } }, ArmL = { { 0, 10, -60, 0, x = 0.9 }, { 1.05, 10, -60, 0, x = 0.9 }, { 1.24, 50, 20, 0, e = "back" }, { 1.5, 30, 0, 0 }, { 1.7, 0, 0, 0 } },
			ThumbR = { { 0, -14, 0, 0 }, { 1.2, 44, 0, 0 }, { 1.28, -15, 0, 0, e = "in" }, { 1.38, 40, 0, 0 }, { 1.46, -15, 0, 0, e = "in" }, { 1.7, 0, 0, 0 } },
			Door = { { 0, 0, 0, 0 }, { 0.26, 0, 0, 0 }, { 0.32, 0, 30, 0, e = "out" }, { 0.48, 0, 0, 0, e = "in" } },
		},
		faces = { { 0, "blink" }, { 1.2, "open" }, { 1.4, "happy" } },
		cues = { { 0.26, "thud" }, { 0.66, "step" }, { 0.72, "step" }, { 0.78, "step" }, { 0.84, "step" } },
	}, { LegFL = pop(0.6, -1), LegFR = pop(0.66, 1), LegBL = pop(0.72, -1), LegBR = pop(0.78, 1) })
	clip("hurt", {
		length = 0.42, fade = 0.04,
		keys = {
			Body = { { 0, 0, 0, 0 }, { 0.08, 8, 0, 7, y = -0.3, z = 0.4, e = "out" }, { 0.42, 0, 0, 0 } }, Eyes = { { 0, 0, 0, 0 }, { 0.07, -34, 0, 0, y = -0.75, e = "out" }, { 0.24, -30, 0, 0, y = -0.7 }, { 0.42, 0, 0, 0, e = "back" } },
			House = { { 0, 0, 0, 0 }, { 0.09, 9, 0, 10, e = "out" }, { 0.22, -4, 0, -5 }, { 0.42, 0, 0, 0 } }, ArmR = { { 0, 0, 0, 0 }, { 0.08, 20, 26, 0, e = "out" }, { 0.42, 0, 0, 0 } }, ArmL = { { 0, 0, 0, 0 }, { 0.08, 20, -26, 0, e = "out" }, { 0.42, 0, 0, 0 } },
		},
		faces = { { 0, "hurt" } },
	})
	-- goes home, shuts the door, and the house sits down
	local function tuck(at: number, side: number): { any }
		return { { 0, 0, 0, 0 }, { at, 0, 0, 0 }, { at + 0.18, side * -1.5, 1.9, 0.6, free = 1, e = "in" } }
	end
	clip("fall", {
		length = 1.4, hold = true, fade = 0.05,
		keys = {
			Body = { { 0, 0, 0, 0 }, { 0.14, 6, 0, 0, y = 0.2, e = "out" }, { 0.56, 0, 0, 0, y = 0 }, { 0.72, 0, 0, 0, y = -1.22, e = "in" }, { 0.8, 0, 0, 5, y = -1.05 }, { 0.9, 0, 0, 0, y = -1.22, e = "in" }, { 1.4, 0, 0, 0, y = -1.22 } },
			Crab = { { 0, 0, 0, 0 }, { 0.3, 0, 0, 0 }, { 0.54, 0, 0, 0, y = 0.85, z = 1.5, e = "in" } },
			Eyes = { { 0, 0, 0, 0 }, { 0.1, 14, 0, 0, y = 0.1 }, { 0.36, -40, 0, 0, y = -0.7, e = "in" } },
			ArmR = { { 0, 0, 0, 0 }, { 0.16, 40, -30, 0 }, { 0.6, 10, 60, 0, x = -0.9, e = "in" } }, ArmL = { { 0, 0, 0, 0 }, { 0.16, 40, 30, 0 }, { 0.6, 10, -60, 0, x = 0.9, e = "in" } },
			ThumbR = { { 0, 0, 0, 0 }, { 0.6, -14, 0, 0 } },
			Stack1 = { { 0, 0, 0, 0 }, { 0.72, 0, 0, 0 }, { 0.86, 0, 0, -26, e = "out" }, { 1.02, 0, 0, -14 }, { 1.16, 0, 0, -21 } }, Stack2 = { { 0, 0, 0, 0 }, { 0.74, 0, 0, 0 }, { 0.94, 0, 0, -40, e = "out" }, { 1.1, 0, 0, -24 }, { 1.24, 0, 0, -32 } },
			Door = { { 0, 0, 0, 0 }, { 0.7, 0, 0, 0 }, { 0.78, 0, 26, 0, e = "out" }, { 0.94, 0, 0, 0, e = "in" } },
		},
		faces = { { 0, "hurt" } }, cues = { { 0.72, "thud" } },
	}, { LegFL = tuck(0.5, -1), LegFR = tuck(0.52, 1), LegBL = tuck(0.54, -1), LegBR = tuck(0.56, 1) })
	-- both claws in the air, clicking a rhythm, the house dancing the other way
	clip("happy", {
		length = 0.8, loop = true,
		waves = { { "Body", "rz", 6, 0.8 }, { "Body", "x", 0.22, 0.8 }, { "Body", "y", 0.12, 0.4, 0.2 }, { "House", "rz", -9, 0.8 }, { "ArmR", "rz", 7, 0.4 }, { "ArmL", "rz", 9, 0.4 }, { "ThumbR", "rx", 24, 0.2 }, { "ThumbL", "rx", 26, 0.2, 0.5 }, { "Eyes", "rz", 8, 0.8, 0.5 }, { "Stack1", "y", 0.1, 0.4 } },
		keys = { ArmR = { { 0, 56, -8, 0 } }, ArmL = { { 0, 60, 8, 0 } }, ThumbR = { { 0, 14, 0, 0 } }, ThumbL = { { 0, 14, 0, 0 } } },
		faces = { { 0, "happy" } },
		cues = { { 0.1, "snap" }, { 0.3, "snap" }, { 0.5, "snap" }, { 0.7, "snap" } },
	}, {
		LegFL = { { 0, 0, 0, 0 }, { 0.2, -0.1, 0.6, 0 }, { 0.4, 0, 0, 0 } }, LegBL = { { 0, 0, 0, 0 }, { 0.2, -0.1, 0.5, 0 }, { 0.4, 0, 0, 0 } },
		LegFR = { { 0, 0, 0, 0 }, { 0.4, 0, 0, 0 }, { 0.6, 0.1, 0.6, 0 }, { 0.8, 0, 0, 0 } }, LegBR = { { 0, 0, 0, 0 }, { 0.4, 0, 0, 0 }, { 0.6, 0.1, 0.5, 0 }, { 0.8, 0, 0, 0 } },
	})

	-- ───── aura: somebody is home ─────
	-- the door throws its three bars of light onto the ground, and they flicker with the fire
	s:aura(function(d, t, c)
		local door = c.bone("House") * CFrame.new(0, 1.6, -2.3)
		local floor = c.root.Position.Y + 0.07
		local out = Vector3.new(door.LookVector.X, 0, door.LookVector.Z)
		if out.Magnitude < 0.1 then
			return
		end
		out = out.Unit
		local side = out:Cross(Vector3.new(0, 1, 0))
		local flick = 0.8 + 0.12 * math.sin(t * 9) + 0.08 * math.sin(t * 23)
		if not c.big then
			for i = -1, 1 do
				local from = Vector3.new(door.X, floor, door.Z) + side * (i * 0.42) + out * 1.6
				local go = (out + side * (i * 0.24)).Unit
				local long = (if i == 0 then 3.4 else 2.7) * (0.94 + 0.06 * math.sin(t * 7 + i))
				d:ball(CFrame.lookAt(from + go * long * 0.5, from + go * long), Vector3.new(0.5, 0.05, long), GLOW, 0.5 * flick * c.power)
			end
		end
		d:light(door.Position + out * 1.2, GLOW, 13, 1.3 * flick * c.power)
	end)
	-- smoke leaves the chimney in fat rolls, lit from below, and drifts back
	s:aura(function(d, t, c)
		local top = (c.bone("Stack2") * CFrame.new(0, 1.0, 0)).Position
		local n = if d.low then 4 else 8
		for i = 1, n do
			local x = (t * 0.42 + i / n) % 1
			local a = i * 2.4 + t * 0.6
			local at = top + Vector3.new(math.cos(a) * 0.5 * x + 0.5 * x * x, 0.2 + 3.1 * x, math.sin(a) * 0.5 * x + 1.7 * x * x)
			local w = (0.42 + 1.15 * x) * (1 - x) ^ 0.35
			d:ball(at, w, SOOT:Lerp(HAZE, x), 0.92 * (1 - x) ^ 0.7 * c.power, "smooth")
			if x < 0.3 then
				d:ball(at - Vector3.new(0, w * 0.3, 0), w * 0.7, EMBER:Lerp(GLOW, 0.4), 0.8 * (1 - x / 0.3) * c.power)
			end
		end
		-- now and then a perfect ring
		local ring = t % 4
		if ring < 1.6 then
			local x = ring / 1.6
			d:ring(CFrame.new(top + Vector3.new(0.3 * x, 0.4 + 3.6 * x, 0.9 * x * x)) * CFrame.Angles(0.3, 0, 0.2), 0.4 + 0.8 * x, 0.3 * (1 - x), HAZE, 0.9 * (1 - x) * c.power)
		end
	end)
	-- sparks from the chimney, falling over the edge
	s:aura(function(d, t, c)
		local top = (c.bone("Stack2") * CFrame.new(0, 1.0, 0)).Position
		for i = 1, if d.low then 3 else 7 do
			local own = t * 0.7 + i * 0.37
			local x, k = own % 1, math.floor(own)
			local a = Ease.rand(k * 3.1 + i) * 6.28
			local r = 0.5 + 1.3 * Ease.rand(k + i * 7.7)
			local at = top + Vector3.new(math.cos(a) * r * x, 2.6 * x - 4.4 * x * x, math.sin(a) * r * x)
			d:ball(at, 0.17 * (1 - x) + 0.04, HOT:Lerp(EMBER, x), c.power)
		end
	end)
end
