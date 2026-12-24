--!strict
-- Wind Runner: a courier of the high cliffs in light silver plate, with silk glider wings folded down the back.
-- Habit: leans out to look for the edge, leans too far, and lets the wings catch the mistake.
local Kit = require(script.Parent.Parent.Parent.Kit)
local Moves = require(script.Parent.Parts.moves)
local Human = require(script.Parent.Parts.human)

local AIR, PALE = Color3.fromHex("8FB4F0"), Color3.fromHex("DCEBFF")

return function(s: Kit.Builder)
	s:palette({
		skin = "DDAF8A", shade = "8F6450", silver = "A9AFC0", silverDeep = "5E6379", blue = "3C5080", blueDeep = "232D49", sail = "6E86BA", violet = "56478A",
		gold = "C99A4A", wood = "4A3428", leather = "3B2E35", hair = "C9BD9F", eye = "5FA8CC", glow = "BFE4FF", ink = "17131C",
	})
	s.info.height, s.info.radius = 5.6, 1.6

	s:bone("Hips", "Root", { 0, 2.32, 0 })
	s:bone("Chest", "Hips", { 0, 0.6, 0 })
	s:bone("Neck", "Chest", { 0, 1.0, 0 })
	s:bone("Head", "Neck", { 0, 0.1, -0.04 })

	-- a lean body: quilted jacket, silver breastplate that ends in a point, belt with message tubes
	s:ball("Hips", { 0.92, 0.72, 0.76 }, { 0, 0.06, 0 }, "blueDeep")
	s:ball("Chest", { 0.96, 1.0, 0.76 }, { 0, 0.0, 0 }, "blue")
	s:ball("Chest", { 1.2, 1.1, 0.86 }, { 0, 0.5, 0 }, "blue")
	s:ball("Chest", { 1.06, 0.92, 0.74 }, { 0, 0.54, -0.13 }, "silver", { mat = "metal" })
	s:tri("Chest", { -0.4, 0.28, -0.4 }, { 0.4, 0.28, -0.4 }, { 0, -0.32, -0.42 }, 0.12, "silver", { mat = "metal" })
	s:tri("Chest", { -0.2, 0.74, -0.5 }, { 0.2, 0.74, -0.5 }, { 0, 0.3, -0.54 }, 0.08, "gold", { mat = "metal", d = 2 })
	s:cyl("Hips", 1.0, 0.2, { 0, 0.26, 0 }, "leather")
	s:ball("Hips", { 0.24, 0.24, 0.14 }, { 0, 0.26, -0.5 }, "gold", { mat = "metal", d = 2 })
	for i, x in { -0.5, 0.52 } do
		s:cyl("Hips", 0.18, 0.62, { x, 0.02, 0.28 }, "wood", { rot = { 24, 0, x * -30 }, d = 2 })
		s:cyl("Hips", 0.22, 0.1, { x * 1.14, 0.3, 0.4 }, "gold", { rot = { 24, 0, x * -30 }, mat = "metal", d = 3 })
	end
	-- split skirt that ends in kite points
	for _, a in { 62, -62, 128, -128, 180 } do
		local r = math.rad(a)
		local x, z = math.sin(r), -math.cos(r)
		s:tri("Hips", { x * 0.44 - z * 0.3, 0.2, z * 0.4 + x * 0.3 }, { x * 0.44 + z * 0.3, 0.2, z * 0.4 - x * 0.3 }, { x * 0.8, -0.95, z * 0.76 }, 0.08, if a == 180 then "violet" else "blue", { d = if math.abs(a) > 100 then 2 else 1 })
	end

	s:mirror(function(side, L)
		s:bone("Arm" .. L, "Chest", { side * 0.64, 0.76, 0 }, { 0, 0, side * 12 })
		s:ball("Arm" .. L, { 0.58, 0.5, 0.66 }, { side * 0.06, 0.06, 0 }, "silver", { mat = "metal" })
		s:tri("Arm" .. L, { side * 0.1, 0.22, -0.26 }, { side * 0.1, 0.22, 0.26 }, { side * 0.62, 0.46, 0.12 }, 0.08, "gold", { mat = "metal" })
		s:tube("Arm" .. L, { { 0, 0, 0 }, { side * 0.04, -0.78, 0 } }, 0.36, 0.3, "blue")
		s:bone("Fore" .. L, "Arm" .. L, { side * 0.04, -0.78, 0 }, { 22, 0, 0 })
		s:tube("Fore" .. L, { { 0, 0, 0 }, { 0, -0.6, 0 } }, 0.3, 0.26, "blueDeep")
		s:cone("Fore" .. L, 0.21, 0.56, { 0, -0.6, 0.02 }, "silver", { mat = "metal" })
		s:bone("Hand" .. L, "Fore" .. L, { 0, -0.76, 0 })
		s:ball("Hand" .. L, { 0.28, 0.34, 0.3 }, { 0, 0, 0 }, "leather")
		s:ball("Hand" .. L, { 0.11, 0.22, 0.11 }, { side * -0.13, 0.04, -0.08 }, "leather", { rot = { 20, 0, side * 30 }, d = 3 })
		-- runner's legs with real knees
		s:bone("Leg" .. L, "Hips", { side * 0.26, 0, 0 })
		s:tube("Leg" .. L, { { 0, 0, 0 }, { 0, -1.02, 0 } }, 0.46, 0.33, "blueDeep")
		s:bone("Shin" .. L, "Leg" .. L, { 0, -1.02, 0 })
		s:ball("Shin" .. L, { 0.34, 0.4, 0.3 }, { 0, 0.02, -0.08 }, "silver", { mat = "metal" })
		s:tube("Shin" .. L, { { 0, 0, 0 }, { 0, -0.98, 0.03 } }, 0.32, 0.24, "leather")
		s:tri("Shin" .. L, { -0.15, 0.04, -0.2 }, { 0.15, 0.04, -0.2 }, { 0, -0.86, -0.14 }, 0.08, "silver", { mat = "metal" })
		s:tri("Shin" .. L, { side * 0.12, -0.6, 0.06 }, { side * 0.12, -0.92, 0.1 }, { side * 0.24, -0.62, 0.5 }, 0.05, "sail", { d = 2 })
		s:bone("Foot" .. L, "Shin" .. L, { 0, -1.02, 0 })
		s:ball("Foot" .. L, { 0.3, 0.34, 0.4 }, { 0, -0.02, 0 }, "leather")
		s:wedge("Foot" .. L, { 0.28, 0.24, 0.62 }, { 0, -0.15, -0.32 }, "silverDeep", { mat = "metal" })
		s:box("Foot" .. L, { 0.28, 0.06, 0.74 }, { 0, -0.26, -0.22 }, "ink", { d = 2 })
	end)

	-- head: narrow face, wind-burnt hair, a helm drawn back to a point
	s:cyl("Neck", 0.32, 0.4, { 0, 0.02, 0 }, "shade", { d = 2 })
	Human.head(s, 0.94, { skin = "skin", shade = "shade", eye = "eye", brow = "hair", jaw = 0.86, tilt = 9, open = 1.12, on = "full" })
	s:ball("Head", { 0.82, 0.66, 0.92 }, { 0, 0.66, 0.1 }, "hair")
	-- loose ends show below the helm, front and back
	for i, f in { { -0.3, 0.66, -0.3, -0.4, 0.34 }, { 0.32, 0.66, -0.29, 0.42, 0.3 }, { -0.2, 0.46, 0.4, -0.34, 0.1 }, { 0.2, 0.46, 0.4, 0.36, 0.04 }, { 0, 0.46, 0.44, 0.02, -0.04 } } do
		local z = if i > 2 then 0.8 else f[3] - 0.04
		s:tri("Head", { f[1] - 0.11, f[2], f[3] }, { f[1] + 0.11, f[2], f[3] }, { f[4], f[5], z }, 0.08, "hair", { d = if i > 3 then 2 else 1, shadow = false, line = false })
	end
	s:ball("Head", { 0.92, 0.62, 1.0 }, { 0, 0.82, 0.08 }, "silver", { mat = "metal" })
	s:cone("Head", 0.36, 1.3, { 0, 0.84, 0.28 }, "silver", { mat = "metal", rot = { 76, 0, 0 } })
	s:box("Head", { 0.07, 0.3, 1.0 }, { 0, 1.1, 0.12 }, "gold", { mat = "metal", rot = { -4, 0, 0 }, d = 2 })
	s:tri("Head", { -0.13, 0.98, -0.4 }, { 0.13, 0.98, -0.4 }, { 0, 0.62, -0.47 }, 0.07, "gold", { mat = "metal", d = 2 })
	s:mirror(function(side)
		s:tri("Head", { side * 0.44, 0.92, -0.16 }, { side * 0.44, 0.66, 0.06 }, { side * 0.66, 1.16, 0.82 }, 0.06, "gold", { mat = "metal" })
		s:box("Head", { 0.06, 0.3, 0.26 }, { side * 0.43, 0.6, 0.0 }, "silver", { mat = "metal", rot = { 10, 0, 0 }, d = 2 })
	end)
	s:mask("Head", { 0.8, 0.94, 0.5 }, { 0, 0.46, -0.24 }, { glow = "glow", drop = 0 })

	-- a scarf in two long ends that never hang still
	s:cyl("Chest", 0.74, 0.24, { 0, 0.98, 0 }, "violet")
	s:ball("Chest", { 0.34, 0.24, 0.26 }, { 0.2, 0.92, 0.34 }, "violet", { d = 2 })
	s:mirror(function(side, L)
		local tail = s:chain("Scarf" .. L, "Chest", 4, { side * 0.12 + 0.12, 0.96, 0.4 }, { 0, -0.62, 0 }, { 32, 0, side * 7 })
		for i = 1, 4 do
			local w = 0.32 - i * 0.03
			if i < 4 then
				s:box(tail[i], { w, 0.68, 0.06 }, { 0, -0.31, 0 }, "violet", { d = if side < 0 then 2 else 1 })
			else
				s:tri(tail[i], { -w / 2, 0.02, 0 }, { w / 2, 0.02, 0 }, { side * 0.06, -0.6, 0 }, 0.06, "violet", { d = if side < 0 then 2 else 1 })
			end
		end
		s:sway(tail, { stiff = 26, damp = 3.5, lift = 86, wind = 16 })
	end)

	-- glider wings: straight out when they open, folded down the back at rest
	s:mirror(function(side, L)
		s:bone("Wing" .. L, "Chest", { side * 0.2, 0.86, 0.46 }, { 8, side * 14, side * -72 })
		s:bone("Tip" .. L, "Wing" .. L, { side * 1.7, 0.24, 0 }, { 0, 0, side * -10 })
		local w, tip = "Wing" .. L, "Tip" .. L
		s:tube(w, { { 0, 0, 0 }, { side * 1.7, 0.24, 0 } }, 0.15, 0.12, "wood")
		s:tube(tip, { { 0, 0, 0 }, { side * 1.9, -0.1, 0.02 } }, 0.12, 0.06, "wood")
		s:cone(tip, 0.06, 0.4, { side * 1.86, -0.1, 0.02 }, "gold", { mat = "metal", rot = { 0, 0, side * -93 } })
		s:tri(w, { side * 0.04, 0, 0.02 }, { side * 1.7, 0.24, 0.02 }, { side * 1.16, -1.42, 0.08 }, 0.05, "sail")
		s:tri(w, { side * 0.04, 0, 0.02 }, { side * 1.16, -1.42, 0.08 }, { side * 0.16, -1.2, 0.08 }, 0.05, "blue")
		s:tri(tip, { 0, 0, 0.02 }, { side * 1.86, -0.1, 0.02 }, { side * 0.42, -1.16, 0.1 }, 0.05, "sail")
		s:tri(tip, { 0, 0, 0.02 }, { side * 0.42, -1.16, 0.1 }, { side * -0.54, -1.64, 0.08 }, 0.05, "violet")
		s:tube(w, { { side * 0.08, 0, 0.05 }, { side * 1.12, -1.36, 0.1 } }, 0.07, 0.05, "gold", { d = 2 })
	end)
	s:ball("Chest", { 0.5, 0.6, 0.3 }, { 0, 0.72, 0.44 }, "leather", { d = 2 })

	-- the wind lance: thin shaft, long leaf blade, a small vane that spins
	s:bone("Lance", "HandR", { 0, 0, 0 })
	s:cyl("Lance", 0.12, 3.6, { 0, 0.2, 0 }, "wood")
	s:cone("Lance", 0.08, 0.34, { 0, -1.6, 0 }, "gold", { mat = "metal", rot = { 180, 0, 0 } })
	s:cyl("Lance", 0.18, 0.5, { 0, 0, 0 }, "leather", { d = 2 })
	s:tri("Lance", { -0.2, 2.34, 0 }, { 0.2, 2.34, 0 }, { 0, 3.7, 0 }, 0.09, "silver", { mat = "metal" })
	s:tri("Lance", { -0.2, 2.34, 0 }, { 0.2, 2.34, 0 }, { 0, 1.94, 0 }, 0.09, "silver", { mat = "metal" })
	s:box("Lance", { 0.05, 1.1, 0.11 }, { 0, 2.62, 0 }, "glow", { mat = "neon" })
	s:bone("Vane", "Lance", { 0, 1.7, 0 })
	for i = 0, 2 do
		local r = math.rad(i * 120)
		s:tri("Vane", { 0, 0.16, 0 }, { 0, -0.18, 0 }, { math.cos(r) * 0.52, 0, math.sin(r) * 0.52 }, 0.05, "gold", { mat = "metal", d = if i == 0 then 1 else 2 })
	end
	s:trail("Lance", { 0, 1.9, 0 }, { 0, 3.7, 0 }, "BFE4FF")
	s:socket("Hand", "Lance", { 0, 3.4, 0 })
	s:socket("Mouth", "Head", { 0, 0.2, -0.5 })

	-- ───── clips ─────
	local J = Moves.join
	-- how far the wings are open: 0 folded, 1 spread; up = raised over the shoulders
	local function wings(open: number, up: number?): any
		local lift = up or 0
		return { WingL = { 0, 0, 72 * open + lift }, WingR = { 0, 0, -72 * open - lift }, TipL = { 0, 0, 10 * open + lift * 0.4 }, TipR = { 0, 0, -10 * open - lift * 0.4 } }
	end
	local HOLD = { Lance = { -14, 0, -10 } }
	local stance = { Hips = { 0, 24, 0, 0, -0.1 }, Chest = { -6, -10, 0 }, Head = { 6, -14, 0 }, LegL = { 14, 0, -7 }, LegR = { -14, 0, 7 }, ShinL = { -10, 0, 0 }, ShinR = { -10, 0, 0 }, R = { 0.98, 2.62, -0.34 }, L = { -0.92, 2.3, -0.36 } }
	local function lean(by: number, arms: number): any
		return J(stance, { Root = { -by, 0, 0 }, Hips = { -by * 0.3, 10, 0, 0, -0.04 }, Head = { by * 1.1, 0, 0 }, ArmL = { -40 + arms, 0, -50 }, ForeL = { 0, 0, 0 }, R = { 1.1, 2.9, 0.4 }, LegL = { by * 0.5, 0, -4 }, LegR = { by * 0.2, 0, 4 }, ShinL = { 0, 0, 0 }, ShinR = { 0, 0, 0 } })
	end
	s:clip("idle", {
		length = 5.2, loop = true,
		waves = { { "Hips", "y", 0.04, 1.3 }, { "Chest", "rx", 1.6, 1.3, 0.2 }, { "TipL", "rz", 3, 1.3 }, { "TipR", "rz", -3, 1.3 } },
		keys = J(Moves.act(s, {
			{ 0, J(stance) }, { 1.3, J(stance) }, { 1.75, lean(12, 0), "smooth" }, { 2.2, lean(20, 10) }, { 2.45, lean(30, 170), "in" }, { 2.62, J(lean(36, 60), wings(0.2)), "lin" },
			{ 2.78, J(lean(37, 200), wings(1.05, 20)), "out" }, { 3.05, J(lean(14, 40), wings(1, -8)), "out" }, { 3.35, J(stance, wings(0.9), { Root = { 5, 0, 0 }, Head = { 4, -14, 0 } }) }, { 3.7, J(stance, wings(0.05), { Head = { -8, 10, 0 } }), "back" }, { 4.4, J(stance, { Head = { 2, -34, 0 } }) }, { 5, J(stance) },
		}, HOLD), { Vane = { { 0, 0, 0, 0, e = "lin" }, { 2.6, 0, 1080, 0, e = "lin" }, { 5.2, 0, 2160, 0, e = "lin" } } }),
		faces = { { 0, "open" }, { 2.45, "hurt" }, { 3.4, "blink" }, { 3.75, "open" } }, cues = { { 2.76, "whoosh" } },
	})
	-- runs in long leaps, half gliding
	Moves.walk(s, {
		time = 0.44, stride = 50, bob = 0.2, arms = 40, lean = 20, sway = 4,
		keys = {
			Hips = { { 0, 0, 0, 0, y = -0.12 } },
			LegL = { { 0, 58, 0, 0 }, { 0.22, -40, 0, 0 }, { 0.33, 6, 0, 0 } }, LegR = { { 0, -40, 0, 0 }, { 0.11, 6, 0, 0 }, { 0.22, 58, 0, 0 } },
			ShinL = { { 0, -14, 0, 0 }, { 0.11, -8, 0, 0 }, { 0.22, -30, 0, 0 }, { 0.33, -104, 0, 0 } }, ShinR = { { 0, -30, 0, 0 }, { 0.11, -104, 0, 0 }, { 0.22, -14, 0, 0 }, { 0.33, -8, 0, 0 } },
			ArmR = { { 0, -34, 0, 20 }, { 0.22, -24, 0, 20 } }, ForeR = { { 0, 30, 0, 0 } }, Lance = { { 0, -96, 0, 0 }, { 0.22, -102, 0, 0 } },
			WingL = { { 0, 0, 0, 26 }, { 0.22, 0, 0, 36 } }, WingR = { { 0, 0, 0, -26 }, { 0.22, 0, 0, -36 } }, Vane = { { 0, 0, 0, 0, e = "lin" }, { 0.44, 0, 360, 0, e = "lin" } },
		},
	})

	-- drops into a sprinter's crouch, opens the wings, then shoots forward spinning behind the lance
	local crouch = J(wings(0.75, 26), {
		Hips = { -46, 16, 0, 0, -1.02, 0.34 }, Chest = { -12, 0, 0 }, Head = { 54, -10, 0 }, LegL = { 118, 0, -8 }, ShinL = { -92, 0, 0 }, LegR = { 26, 0, 8 }, ShinR = { -58, 0, 0 }, FootL = { 10, 0, 0 }, FootR = { -30, 0, 0 },
		R = { 0.86, 1.62, 0.66 }, L = { -0.5, 0.5, -1.36 }, hold = { Lance = { -84, 0, 0 } },
	})
	local dive = J(wings(0.62, -34), {
		Root = { -84, 0, 0, 0, 1.5, 1.9 }, Hips = { 0, 0, 0 }, Chest = { 6, 0, 0 }, Head = { 62, 0, 0 }, ArmR = { 172, 0, -10 }, ForeR = { -14, 0, 0 }, ArmL = { 168, 0, 12 }, ForeL = { -10, 0, 0 }, LegL = { -8, 0, -3 }, LegR = { -4, 0, 3 }, ShinL = { -12, 0, 0 }, ShinR = { -8, 0, 0 }, FootL = { -50, 0, 0 }, FootR = { -50, 0, 0 },
		hold = { Lance = { -88, 0, 0 } },
	})
	local skid = J(wings(1.05, 24), {
		Hips = { -30, -50, 0, 0, -0.98, -0.2 }, Chest = { -16, -14, 0 }, Head = { 34, 56, 0 }, LegL = { 92, 0, -20 }, ShinL = { -74, 0, 0 }, LegR = { -2, 0, 40 }, ShinR = { -10, 0, 0 },
		R = { 1.5, 2.2, 0.5 }, L = { -0.62, 0.36, -0.9 }, hold = { Lance = { -100, -50, 0 } },
	})
	s:clip("attack", {
		length = 1.85, hit = 0.85,
		keys = J(Moves.act(s, {
			{ 0, J(stance) }, { 0.2, J(crouch, wings(0.1)), "out" }, { 0.5, J(crouch, wings(0.9, 30)), "back" }, { 0.72, J(crouch, wings(1, 58), { Hips = { -50, 16, 0, 0, -1.12, 0.5 } }) },
			{ 0.85, dive, "in" }, { 1.06, J(dive, wings(0.4, -50), { Hips = { 0, 360, 0 } }), "lin" }, { 1.24, J(dive, wings(0.9, 0), { Hips = { 0, 720, 0 } }), "lin" },
			{ 1.25, J(dive, wings(0.9, 0)), "hold" }, { 1.38, skid, "out" }, { 1.56, J(skid, wings(1, 6), { Hips = { -24, -46, 0, 0, -0.86, 0.1 } }) }, { 1.85, J(stance), "back" },
		}, HOLD), { Vane = { { 0, 0, 0, 0, e = "lin" }, { 0.85, 0, 1440, 0, e = "in" }, { 1.4, 0, 3600, 0, e = "lin" }, { 1.85, 0, 3960, 0, e = "out" } } }),
		faces = { { 0, "angry" }, { 1.5, "open" } }, cues = { { 0.46, "whoosh" }, { 0.85, "whoosh" }, { 1.36, "land" } },
	})
	Moves.hits(s, {
		low = 1.75, fall = "front", grip = Moves.grip(s, stance, HOLD),
		hurt = { WingL = { { 0, 0, 0, 0 }, { 0.09, 0, 0, 50, e = "out" }, { 0.36, 0, 0, 0 } }, WingR = { { 0, 0, 0, 0 }, { 0.09, 0, 0, -50, e = "out" }, { 0.36, 0, 0, 0 } } },
		-- the wings do their best
		launch = {
			WingL = { { 0, 0, 0, 0 }, { 0.12, 0, 0, 90, e = "out" }, { 0.24, 0, 0, 40 }, { 0.36, 0, 0, 100 }, { 0.5, 0, 0, 40 }, { 0.6, 0, 0, 20 }, { 1, 0, 0, 0 } }, WingR = { { 0, 0, 0, 0 }, { 0.12, 0, 0, -90, e = "out" }, { 0.24, 0, 0, -40 }, { 0.36, 0, 0, -100 }, { 0.5, 0, 0, -40 }, { 0.6, 0, 0, -20 }, { 1, 0, 0, 0 } },
			ShinL = { { 0, 0, 0, 0 }, { 0.3, -70, 0, 0 }, { 0.55, -40, 0, 0 }, { 1, 0, 0, 0 } }, ShinR = { { 0, 0, 0, 0 }, { 0.3, -50, 0, 0 }, { 0.55, -30, 0, 0 }, { 1, 0, 0, 0 } },
		},
		-- kneels, then the wings fall open over him like a dropped kite
		down = {
			LegL = { { 0, 0, 0, 0 }, { 0.4, 6, 0, -6, e = "in" }, { 0.62, 10, 0, -6 }, { 0.95, 0, 0, -10 } }, LegR = { { 0, 0, 0, 0 }, { 0.4, 6, 0, 6, e = "in" }, { 0.62, 10, 0, 6 }, { 0.95, 0, 0, 10 } },
			ShinL = { { 0, 0, 0, 0 }, { 0.4, -92, 0, 0, e = "in" }, { 0.62, -92, 0, 0 }, { 0.95, -6, 0, 0 } }, ShinR = { { 0, 0, 0, 0 }, { 0.4, -92, 0, 0, e = "in" }, { 0.62, -92, 0, 0 }, { 0.95, -4, 0, 0 } },
			WingL = { { 0, 0, 0, 0 }, { 0.62, 0, 0, 0 }, { 0.95, 0, 0, 100, e = "in" }, { 1.15, 0, 0, 62, e = "out" } }, WingR = { { 0, 0, 0, 0 }, { 0.62, 0, 0, 0 }, { 0.95, 0, 0, -100, e = "in" }, { 1.15, 0, 0, -62, e = "out" } },
			Lance = { { 0, 0, 0, 0 }, { 0.6, 0, 0, 0 }, { 0.95, 60, 0, 30, e = "in" } },
		},
	})
	-- falls out of the sky, opens the wings late, lands on one knee
	s:clip("spawn", {
		length = 1.15, fade = 0,
		keys = Moves.act(s, {
			{ 0, J(dive, { Root = { -150, 0, 0, 0, 15, 2 } }) }, { 0.34, J(dive, { Root = { -120, 0, 0, 0, 6, 1 } }), "lin" }, { 0.46, J(wings(1.05, 30), stance, { Root = { 20, 0, 0, 0, 2.6, 0 }, LegL = { 60, 0, -10 }, LegR = { 20, 0, 10 }, ShinL = { -60, 0, 0 }, ShinR = { -40, 0, 0 } }), "out" },
			{ 0.62, J(skid, { Hips = { -20, 0, 0, 0, -1.2, 0 }, LegL = { 96, 0, -8 }, ShinL = { -92, 0, 0 }, LegR = { 4, 0, 8 }, ShinR = { -88, 0, 0 } }), "in" }, { 0.8, J(skid, wings(0.9, 0), { Hips = { -14, 0, 0, 0, -1.16, 0 }, LegL = { 92, 0, -8 }, ShinL = { -90, 0, 0 }, LegR = { 2, 0, 8 }, ShinR = { -86, 0, 0 } }) }, { 1.1, J(stance), "back" },
		}, HOLD),
		faces = { { 0, "angry" }, { 0.9, "open" } }, cues = { { 0.44, "whoosh" }, { 0.62, "land" } },
	})
	-- a back somersault, wings out, lance high
	s:clip("cheer", {
		length = 1.4, loop = true,
		keys = Moves.act(s, {
			{ 0, J(stance, { Hips = { -18, 0, 0, 0, -0.4 }, LegL = { 40, 0, -8 }, LegR = { 40, 0, 8 }, ShinL = { -66, 0, 0 }, ShinR = { -66, 0, 0 } }) }, { 0.14, J(stance, { Hips = { -26, 0, 0, 0, -0.62 }, LegL = { 56, 0, -8 }, LegR = { 56, 0, 8 }, ShinL = { -84, 0, 0 }, ShinR = { -84, 0, 0 } }) },
			{ 0.34, J(stance, wings(0.8, 20), { Hips = { 60, 0, 0, 0, 1.6 }, LegL = { 10, 0, -6 }, LegR = { 0, 0, 6 }, ShinL = { 0, 0, 0 }, ShinR = { 0, 0, 0 } }), "out" }, { 0.56, J(stance, wings(0.4), { Hips = { 230, 0, 0, 0, 2.5 }, LegL = { 90, 0, -6 }, LegR = { 90, 0, 6 }, ShinL = { -110, 0, 0 }, ShinR = { -110, 0, 0 } }), "lin" },
			{ 0.76, J(stance, wings(1, 10), { Hips = { 352, 0, 0, 0, 0.6 }, LegL = { 20, 0, -8 }, LegR = { 6, 0, 8 } }), "lin" }, { 0.86, J(stance, wings(0.8), { Hips = { 346, 0, 0, 0, -0.5 }, LegL = { 46, 0, -10 }, LegR = { 34, 0, 10 }, ShinL = { -66, 0, 0 }, ShinR = { -60, 0, 0 } }), "in" },
			{ 1.05, J(stance, wings(1.1, 30), { Hips = { 362, 0, 0, 0, 0.05 }, R = { 0.9, 4.9, -0.2 }, L = { -1.2, 3.6, -0.2 }, hold = { Lance = { -4, 0, -6 } } }), "back" }, { 1.24, J(stance, wings(0.9, 0), { Hips = { 360, 0, 0 }, R = { 0.9, 4.86, -0.2 }, L = { -1.2, 3.6, -0.2 }, hold = { Lance = { -4, 0, -6 } } }) },
			{ 1.4, J(stance, { Hips = { 342, 0, 0, 0, -0.4 }, LegL = { 40, 0, -8 }, LegR = { 40, 0, 8 }, ShinL = { -66, 0, 0 }, ShinR = { -66, 0, 0 } }) },
		}, HOLD),
		faces = { { 0, "happy" } }, cues = { { 0.2, "jump" }, { 0.84, "land" } },
	})
	Moves.settle(s)

	-- ───── aura: a wind of his own, blowing from behind ─────
	s:aura(function(d, t, c)
		local p = c.power
		local n = if c.low then 3 else 6
		for i = 1, n do
			local x = (t * 0.9 + i / n) % 1
			local turn = i * 2.4 + t * 0.7
			local radius = 1.2 + 0.5 * math.sin(i * 1.7)
			local at = c.root * CFrame.new(math.cos(turn) * radius, 0.5 + i / n * 4.2, 1.7 - 3.6 * x)
			-- thin lines of moving air
			d:box(at, Vector3.new(0.05, 0.05, 1.5 * math.sin(math.pi * x) + 0.05), if i % 2 == 0 then PALE else AIR, 0.8 * math.sin(math.pi * x) * p)
		end
		for i = 0, 1 do
			local x = (t * 0.6 + i * 0.5) % 1
			d:ring(c.root * CFrame.new(0, 0.12, 0) * CFrame.Angles(0, t * 2.4 + i * 2, 0), 1 + 0.9 * x, 0.1 * (1 - x) + 0.02, AIR, (1 - x) * 0.8 * p, 230)
		end
		d:light(c.root.Position + Vector3.new(0, 3, 0), AIR, 8, 0.2 * p)
	end)
end
