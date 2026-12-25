--!strict
-- Hellmaw Serpent, Rare. It lived in a volcano until it had swallowed it.
-- Black plates lie over it like roof slates, and between every two of them you can see what it ate. The lower jaw is not one bone but
-- two: when it bites, the halves go apart to the sides and the head falls back, until there is more mouth than snake.
-- Habit: it tastes the air with a forked flame, and after a meal a light goes slowly down its whole body.
local Kit = require(script.Parent.Parent.Parent.Kit)
local Devil = require(script.Parent.Parent.Devil)
local Tier = require(script.Parent.Shared.Tier)
local Grim = require(script.Parent.Shared.Grim)
local Ease, Blaze = Kit.Ease, Kit.Blaze
local cut, bar, block = Devil.cut, Devil.bar, Devil.block

local HOT, FLAME = Color3.fromHex("FFCF86"), Color3.fromHex("FF7A24")
local UP = Vector3.new(0, 1, 0)
-- what is in it: thick yellow fire that goes black at the ends
local TONE: any = {
	edge = { Color3.fromHex("8A2A10"), Color3.fromHex("4A140C"), Color3.fromHex("1C0A0C"), Color3.fromHex("0C0608") },
	body = { Color3.fromHex("FFC860"), Color3.fromHex("FF7A1E"), Color3.fromHex("B8300E"), Color3.fromHex("2E0A08") },
	heart = { Color3.fromHex("FFF0C4"), Color3.fromHex("FFC860"), Color3.fromHex("FF7A1E") },
	glow = Color3.fromHex("FF7A24"),
	vein = { Color3.fromHex("3E1208"), Color3.fromHex("C23C10"), Color3.fromHex("FF8A2E"), Color3.fromHex("FFE2A0") },
}

-- the part that stands up: where its joints are, and how thick it is there
local STAND = { Vector3.new(0, 1.14, 0.8), Vector3.new(0, 2.4, 1.8), Vector3.new(0, 4.0, 2.05), Vector3.new(0, 5.5, 1.25), Vector3.new(0, 6.4, -0.2) }
local THICK = { 1.16, 1.14, 1.05, 0.98, 0.9 }
local NAMES = { "Hips", "Waist", "Chest", "Neck", "Head" }
-- the part that lies down
local TAIL = 10
local LONG = { 1.55, 1.55, 1.5, 1.5, 1.45, 1.4, 1.3, 1.2, 1.1, 1.2 }
local ROUND = { 1.14, 1.12, 1.06, 0.98, 0.9, 0.8, 0.69, 0.57, 0.45, 0.33, 0.16 }
-- how it lies when it rests: out to the side, round behind itself, and forward again
local COIL = { 75, -55, -55, -45, -40, -30, -22, -13, -20, -30 }

return function(s: Kit.Builder)
	s:palette({
		hide = "2B1B22", dark = "1A1015", plate = "352A33", steel = "473844", belly = "4A2E2A", edge = "6E5560", horn = "241A20", fang = "BFA97F",
		glow = "FF7A24", hot = "FFCF86", ember = "C83C12", maw = "9A1E12", void = "120A0D",
	})
	s:grain({ hide = "hide", dark = "hide", plate = "slate", steel = "slate", belly = "slate", edge = "metal", horn = "slate", fang = "limestone" })
	s.info.side = 0.55
	s.info.line = "FF7A24"
	local neon: any = { mat = "neon", shadow = false, line = false }
	local neon2: any = { mat = "neon", shadow = false, line = false, d = 2 }
	local two: any = { d = 2 }

	local function list(p: Vector3): { number }
		return { p.X, p.Y, p.Z }
	end
	-- a box that lies in a frame
	local function put(bone: string, cf: CFrame, size: { number }, color: string, o: any?)
		local opts = table.clone(o or {})
		local rx, ry, rz = cf:ToEulerAnglesYXZ()
		opts.rot = { math.deg(rx), math.deg(ry), math.deg(rz) }
		s:box(bone, size, list(cf.Position), color, opts)
	end
	-- a piece of its body from a to b in n rings. back: where its back is. lift: the end of a slate that stands off, 1 toward b, -1 toward a
	local function body(bone: string, a: Vector3, b: Vector3, back: Vector3, r0: number, r1: number, n: number, lift: number, small: boolean?)
		local z = (b - a).Unit
		local y = (back - z * back:Dot(z)).Unit
		local x = y:Cross(z)
		local long = (b - a).Magnitude / n
		local small2: any = if small then two else nil
		for k = 1, n do
			local r = Ease.lerp(r0, r1, (k - 0.5) / n)
			local cf = CFrame.fromMatrix(a:Lerp(b, (k - 0.5) / n), x, y, z)
			put(bone, cf, { r * 1.5, r * 1.74, long * 1.04 }, "hide")
			put(bone, cf, { r * 1.8, r * 1.34, long * 1.02 }, "hide", small2)
			-- what it ate shines out between two slates
			put(bone, cf * CFrame.new(0, -0.04 * r, -lift * long * 0.47), { r * 1.84, r * 1.5, 0.12 }, "glow", if small then neon2 else neon)
			for _, side in { 1, -1 } do
				local top = cf * CFrame.new(side * r * 0.5, r * 0.8, 0) * CFrame.Angles(0, 0, side * -math.rad(33)) * CFrame.Angles(-lift * math.rad(9), 0, 0)
				put(bone, top, { r * 1.22, 0.17 * r + 0.06, long * 0.98 }, "plate")
				put(bone, top * CFrame.new(0, 0.05 * r + 0.03, lift * long * 0.44), { r * 1.16, 0.12 * r + 0.05, long * 0.12 }, "edge", two)
				local flank = cf * CFrame.new(side * r * 1.0, -r * 0.1, 0) * CFrame.Angles(0, 0, side * math.rad(9)) * CFrame.Angles(0, side * lift * math.rad(7), 0)
				put(bone, flank, { 0.14 * r + 0.05, r * 0.98, long * 0.92 }, "steel", small2)
				-- one crack in it, never the same
				local e, f = Ease.rand(k * 3.1 + r * 17 + side), Ease.rand(k * 7.7 + r * 29 - side)
				local out = 0.09 * r + 0.045
				local p1 = flank * Vector3.new(side * out, r * (0.42 - 0.2 * e), -long * 0.4)
				local p2 = flank * Vector3.new(side * out, r * (0.1 - 0.35 * f), -long * 0.05 + 0.1 * e)
				local p3 = flank * Vector3.new(side * out, r * (0.25 - 0.5 * e), long * 0.4)
				local face = list(flank:VectorToWorldSpace(Vector3.new(side, 0, 0)))
				bar(s, bone, list(p1), list(p2), 0.055 * r + 0.03, 0.05, "glow", neon, face)
				bar(s, bone, list(p2), list(p3), 0.04 * r + 0.03, 0.05, "hot", neon2, face)
			end
			-- the ridge
			local ridge, trail = cf * Vector3.new(0, r * 1.0, 0), z * lift
			local high = r * (0.75 + 0.5 * (k % 2))
			cut(s, bone, list(ridge - trail * long * 0.42), list(ridge + trail * long * 0.3), list(ridge + y * high + trail * long * 0.95), 0.2 * r + 0.05, "horn")
			-- belly
			put(bone, cf * CFrame.new(0, -r * 0.88, 0) * CFrame.Angles(lift * math.rad(7), 0, 0), { r * 1.36, 0.16 * r + 0.05, long * 0.9 }, "belly", small2)
		end
	end

	-- ───── it stands ─────
	for i, name in NAMES do
		s:bone(name, if i == 1 then "Root" else NAMES[i - 1], list(if i == 1 then STAND[1] else STAND[i] - STAND[i - 1]))
	end
	local mids = { Vector3.new(0, 0.5, 1), Vector3.new(0, 0.1, 1), Vector3.new(0, 0.4, 1), Vector3.new(0, 1, 0.8) }
	for i = 1, 4 do
		body(NAMES[i], Vector3.zero, STAND[i + 1] - STAND[i], mids[i], THICK[i], THICK[i + 1], 2, -1)
	end
	-- its throat: soft, and the light in it is the brightest thing about it
	for i, bone in { "Waist", "Chest", "Neck" } do
		local way = STAND[i + 2] - STAND[i + 1]
		local z = way.Unit
		local front = (Vector3.new(0, 0, -1) - z * -z.Z).Unit
		local r = THICK[i + 1]
		for k = 1, 2 do
			local at = way * (k - 0.5) / 2 + front * r * 0.99
			cut(s, bone, list(at + Vector3.new(0.3 * r, 0, 0) - z * 0.05), list(at - Vector3.new(0.3 * r, 0, 0) - z * 0.05), list(at - z * way.Magnitude * 0.44), 0.08, "glow", neon)
			cut(s, bone, list(at + Vector3.new(0.3 * r, 0, 0) - z * 0.05), list(at - Vector3.new(0.3 * r, 0, 0) - z * 0.05), list(at + z * way.Magnitude * 0.17), 0.08, "glow", neon)
			cut(s, bone, list(at + front * 0.04 + Vector3.new(0.14 * r, 0, 0)), list(at + front * 0.04 - Vector3.new(0.14 * r, 0, 0)), list(at + front * 0.04 - z * way.Magnitude * 0.26), 0.08, "hot", neon2)
		end
	end
	-- a collar of slates behind the head
	for i = -2, 2 do
		local a = math.rad(i * 38)
		local out = Vector3.new(math.sin(a), math.cos(a) * 0.86, math.cos(a) * 0.5).Unit
		local foot = STAND[5] - STAND[4] + Vector3.new(0, -0.35, 0.35) + out * 0.72
		local side = Vector3.new(math.cos(a), -math.sin(a), 0) * 0.46
		cut(s, "Neck", list(foot - side), list(foot + side), list(foot + out * (1.35 - 0.16 * math.abs(i)) + Vector3.new(0, 0, 1.0)), 0.18, if i % 2 == 0 then "plate" else "steel")
	end

	-- ───── it lies ─────
	local last = "Hips"
	for i = 1, TAIL do
		local name = `Tail{i}`
		s:bone(name, last, if i == 1 then { 0, 0, 0 } else { 0, ROUND[i] - ROUND[i - 1], LONG[i - 1] })
		body(name, Vector3.zero, Vector3.new(0, ROUND[i + 1] - ROUND[i], LONG[i]), UP, ROUND[i], ROUND[i + 1], 1, 1, i > 5)
		last = name
	end
	-- a fork at its end, always hot
	for _, side in { 1, -1, 0 } do
		cut(s, last, { side * 0.1, 0.25, 0.7 }, { side * 0.26, -0.2, 0.7 }, { side * 0.75, 0.35 + 0.3 * (1 - math.abs(side)), 2.3 + 0.4 * (1 - math.abs(side)) }, 0.14, if side == 0 then "glow" else "horn", if side == 0 then neon else nil)
	end

	-- ───── the head ─────
	block(s, "Head", { 2.2, 0.95, 2.0 }, { 0, 0.42, -0.7 }, "hide", 0.3)
	block(s, "Head", { 1.7, 0.74, 1.8 }, { 0, 0.32, -2.3 }, "hide", 0.26, { rot = { -4, 0, 0 } })
	block(s, "Head", { 1.16, 0.5, 0.6 }, { 0, 0.14, -3.32 }, "dark", 0.2, { rot = { -10, 0, 0 } })
	s:box("Head", { 1.36, 0.24, 1.2 }, { 0, 1.02, -0.2 }, "plate", { rot = { 9, 0, 0 } })
	s:box("Head", { 1.1, 0.24, 1.1 }, { 0, 0.93, -1.2 }, "steel", { rot = { 1, 0, 0 } })
	s:box("Head", { 0.86, 0.22, 1.2 }, { 0, 0.74, -2.2 }, "plate", { rot = { -8, 0, 0 } })
	cut(s, "Head", { -0.42, 0.56, -2.75 }, { 0.42, 0.56, -2.75 }, { 0, 0.18, -3.85 }, 0.26, "steel")
	cut(s, "Head", { 0, 0.72, -2.9 }, { 0, 1.0, -1.7 }, { 0, 1.5, -1.0 }, 0.18, "horn")
	cut(s, "Head", { 0, 0.95, -1.7 }, { 0, 1.12, -0.5 }, { 0, 1.95, 0.35 }, 0.2, "horn")
	s:mirror(function(side)
		-- a brow like a blade
		cut(s, "Head", { side * 0.5, 0.88, -2.55 }, { side * 1.16, 0.82, -1.0 }, { side * 1.95, 1.5, 0.7 }, 0.34, "plate")
		cut(s, "Head", { side * 0.8, 0.66, -2.5 }, { side * 1.22, 0.62, -1.1 }, { side * 1.72, 1.02, 0.2 }, 0.2, "edge", two)
		-- under it two eyes, a large one and a small one, cut like the brow
		local function eye(high: number, color: string, o: any)
			cut(s, "Head", { side * 1.12, 0.36, -1.12 }, { side * 1.15, 0.36 + high, -1.08 }, { side * 0.9, 0.36, -2.3 }, 0.22, color, o)
		end
		eye(0.32, "hot", { mat = "neon", face = "open|happy", shadow = false, line = false })
		eye(0.46, "hot", { mat = "neon", face = "angry", shadow = false, line = false })
		eye(0.1, "glow", { mat = "neon", face = "blink|hurt", shadow = false, line = false })
		cut(s, "Head", { side * 1.1, 0.27, -1.0 }, { side * 1.12, 0.36, -1.0 }, { side * 0.86, 0.3, -2.5 }, 0.2, "ember", neon2)
		cut(s, "Head", { side * 0.84, 0.34, -2.42 }, { side * 0.86, 0.5, -2.4 }, { side * 0.72, 0.34, -2.95 }, 0.12, "glow", neon)
		-- horns: a pair that lies back, a pair at the hinge of the jaw
		s:curve("Head", { { side * 0.85, 0.9, 0.0, 0.66 }, { side * 1.4, 1.5, 0.95, 0.54 }, { side * 1.75, 1.9, 2.1, 0.36 }, { side * 1.5, 2.75, 3.1, 0.1 } }, 6, "horn")
		s:curve("Head", { { side * 1.15, 0.15, 0.1, 0.46 }, { side * 1.85, 0.05, 0.85, 0.34 }, { side * 2.2, 0.45, 1.75, 0.08 } }, 4, "horn", { d = 2 })
		s:box("Head", { 0.36, 1.1, 1.3 }, { side * 1.18, 0.08, -0.25 }, "steel", { rot = { 0, side * -6, side * 8 } })
		bar(s, "Head", { side * 1.38, 0.42, -0.65 }, { side * 1.42, -0.25, 0.1 }, 0.1, 0.05, "glow", neon2, { side, 0, 0 })
		-- the lip, and it glows because of what is behind it
		bar(s, "Head", { side * 1.04, -0.04, -0.8 }, { side * 0.84, -0.04, -2.4 }, 0.16, 0.1, "ember", neon, { 0, -1, 0 })
		bar(s, "Head", { side * 0.84, -0.04, -2.4 }, { side * 0.44, -0.04, -3.4 }, 0.14, 0.1, "ember", neon, { 0, -1, 0 })
		-- teeth. The two in front fold out
		s:curve("Head", { { side * 0.52, 0.0, -3.0, 0.36 }, { side * 0.56, -0.6, -3.18, 0.25 }, { side * 0.55, -1.12, -3.12, 0.13 }, { side * 0.52, -1.56, -2.86, 0.02 } }, 6, "fang")
		for i, z in { -2.5, -2.05, -1.6, -1.15 } do
			local x, high = 0.78 + 0.09 * i, 0.78 - 0.12 * i
			cut(s, "Head", { side * x, 0.02, z - 0.16 }, { side * x, 0.02, z + 0.16 }, { side * x, -high, z + 0.14 }, 0.16, "fang", if i > 2 then two else nil)
		end
	end)
	s:box("Head", { 1.6, 0.08, 1.5 }, { 0, -0.05, -1.1 }, "maw", neon)
	s:box("Head", { 1.16, 0.08, 1.5 }, { 0, -0.04, -2.45 }, "maw", neon)
	for i = 0, 4 do
		local wide, z = 0.62 - 0.07 * i, -0.85 - 0.5 * i
		for _, side in { 1, -1 } do
			bar(s, "Head", { 0, -0.1, z - 0.2 }, { side * wide, -0.1, z + 0.1 }, 0.13, 0.08, "ember", if i % 2 == 0 then neon else neon2, { 0, -1, 0 })
		end
	end
	s:ball("Head", { 1.5, 0.9, 0.9 }, { 0, -0.2, -0.1 }, "glow", neon)

	-- the lower jaw: two halves
	s:bone("Jaw", "Head", { 0, -0.16, 0 })
	s:mirror(function(side, L)
		local h = "Jaw" .. L
		s:bone(h, "Jaw", { side * 0.6, 0, 0 })
		bar(s, h, { side * 0.42, -0.24, 0.25 }, { side * 0.3, -0.24, -1.75 }, 0.62, 0.46, "hide", nil, UP and { 0, 1, 0 })
		bar(s, h, { side * 0.32, -0.23, -1.5 }, { side * -0.18, -0.2, -3.25 }, 0.52, 0.4, "hide", nil, { 0, 1, 0 })
		bar(s, h, { side * 0.6, -0.3, 0.2 }, { side * 0.5, -0.3, -1.8 }, 0.2, 0.56, "steel", nil, { 0, 1, 0 })
		bar(s, h, { side * 0.52, -0.3, -1.7 }, { side * 0.08, -0.26, -3.1 }, 0.18, 0.48, "plate", nil, { 0, 1, 0 })
		-- lava breaks out between its plates, never in a straight line
		local crack = { { 0.74, -0.46, 0.16 }, { 0.72, -0.12, -0.2 }, { 0.7, -0.34, -0.62 }, { 0.68, -0.1, -0.98 }, { 0.65, -0.36, -1.42 }, { 0.62, -0.14, -1.78 } }
		for i = 1, #crack - 1 do
			local p, q = crack[i], crack[i + 1]
			bar(s, h, { side * p[1], p[2], p[3] }, { side * q[1], q[2], q[3] }, if i % 2 == 0 then 0.09 else 0.055, 0.06, if i % 2 == 0 then "glow" else "ember", if i % 2 == 0 then neon else neon2, { side, 0, 0 })
		end
		bar(s, h, { side * 0.6, -0.36, -1.84 }, { side * 0.42, -0.12, -2.3 }, 0.06, 0.06, "glow", neon2, { side, 0, 0 })
		bar(s, h, { side * 0.42, -0.12, -2.3 }, { side * 0.2, -0.3, -2.95 }, 0.045, 0.06, "ember", neon2, { side, 0, 0 })
		for i = 0, 2 do -- plates that lie over each other like tiles
			local z = 0.05 - 0.7 * i
			cut(s, h, { side * (0.74 - 0.04 * i), 0.02, z - 0.55 }, { side * (0.74 - 0.04 * i), -0.62, z - 0.45 }, { side * (0.86 - 0.04 * i), -0.34, z + 0.4 }, 0.09, if i % 2 == 0 then "steel" else "plate", two)
		end
		for i = 0, 3 do
			local x, z = side * (0.68 - 0.06 * i), -0.2 - 0.62 * i
			cut(s, h, { x, -0.02, z }, { x, -0.52, z }, { x + side * 0.26, -0.4, z + 0.75 }, 0.17, if i % 2 == 0 then "horn" else "plate", if i > 1 then two else nil)
		end
		cut(s, h, { side * 0.3, -0.42, -1.0 }, { side * 0.3, -0.46, 0.2 }, { side * 0.55, -1.1, 0.95 }, 0.2, "horn")
		cut(s, h, { side * -0.1, -0.38, -3.0 }, { side * 0.1, -0.42, -2.1 }, { side * 0.05, -0.95, -1.75 }, 0.18, "horn", two)
		-- its inside and the skin that stretches between the halves
		s:box(h, { 0.72, 0.06, 2.7 }, { side * -0.2, -0.14, -1.35 }, "maw", neon)
		bar(s, h, { side * 0.12, -0.06, -0.3 }, { side * -0.16, -0.05, -2.9 }, 0.12, 0.08, "ember", neon2, { 0, 1, 0 })
		s:curve(h, { { side * -0.16, -0.1, -3.05, 0.3 }, { side * -0.12, 0.38, -3.18, 0.2 }, { side * -0.13, 0.76, -3.12, 0.1 }, { side * -0.14, 1.08, -2.95, 0.02 } }, 5, "fang")
		for i, z in { -2.45, -1.95, -1.45, -0.95 } do
			local x, high = -0.06 + 0.12 * i, 0.68 - 0.09 * i
			cut(s, h, { side * x, -0.08, z - 0.14 }, { side * x, -0.08, z + 0.14 }, { side * x, high, z + 0.12 }, 0.14, "fang", if i > 2 then two else nil)
		end
	end)

	s:socket("Mouth", "Head", { 0, -0.45, -2.4 })
	s:socket("Throat", "Head", { 0, -0.3, -0.3 })
	s:socket("Heart", "Chest", { 0, 0.8, -1.3 })
	s:socket("Crown", "Head", { 0, 1.6, 0.2 })
	s:socket("Blade", last, { 0, 0.4, 2.2 })
	s:trail("Head", { 0, 0.1, -3.2 }, { 0, -1.0, -2.6 }, "glow")

	-- ───── how it moves ─────
	type Keys = { [string]: any }
	-- the tail lies in a coil (k = 1) or straight behind it (k = 0). rows = { { time, k, lift?, e = }, … }
	local function coil(keys: Keys, rows: { any }): Keys
		for i = 1, TAIL do
			local row = {}
			for _, r in rows do
				table.insert(row, { r[1], if i == 1 then (r[3] or 0) else 0, COIL[i] * r[2], 0, e = r.e })
			end
			keys[`Tail{i}`] = row
		end
		return keys
	end
	-- a wave that runs from the head to the tail
	local function wave(waves: { any }, much: number, period: number, up: number?): { any }
		for i = 1, TAIL do
			table.insert(waves, { `Tail{i}`, "ry", much * (0.75 + 0.05 * i), period, -0.125 * i })
			if up then
				table.insert(waves, { `Tail{i}`, "rx", up, period * 0.5, -0.1 * i })
			end
		end
		return waves
	end
	-- the jaw: rows = { { time, open 0 to 1, e = }, … }. 1 is all the way: down, and the halves apart
	local function jaw(keys: Keys, rows: { any }): Keys
		local a, l, r = {}, {}, {}
		for _, k in rows do
			table.insert(a, { k[1], -72 * k[2], 0, 0, e = k.e })
			table.insert(l, { k[1], 0, 24 * k[2], -10 * k[2], e = k.e })
			table.insert(r, { k[1], 0, -24 * k[2], 10 * k[2], e = k.e })
		end
		keys.Jaw, keys.JawL, keys.JawR = a, l, r
		return keys
	end

	-- it sways, the head stays where it is, and now and then it shows how far the mouth goes
	local L = 6.4
	s:clip("idle", {
		length = L, loop = true, faces = { { 0, "open" }, { 2.1, "blink" }, { 2.22, "open" }, { 4.4, "angry" }, { 5.6, "open" } },
		waves = wave({
			{ "Waist", "rz", 4, 3.2 }, { "Chest", "rz", -7, 3.2, 0.05 }, { "Neck", "rz", 5, 3.2, 0.1 }, { "Head", "rz", -2, 3.2, 0.12 }, { "Waist", "rx", 2, 3.2, 0.3 }, { "Neck", "rx", -3, 3.2, 0.3 },
			{ "Tail9", "rx", 5, 1.6 }, { "Tail10", "rx", 12, 1.6, -0.1 }, { "Tail10", "ry", 14, 0.8, -0.2 },
		}, 2.4, 3.2),
		keys = jaw(coil({
			Waist = { { 0, 0, 0, 0 }, { 1.2, 0, 7, 0 }, { 2.8, 0, -7, 0 }, { 3.9, 0, 0, 0 }, { 4.4, 7, 0, 0 }, { 5.5, 5, 0, 0 }, { L, 0, 0, 0 } },
			Neck = { { 0, 0, 0, 0 }, { 1.2, -4, 12, 0 }, { 2.8, -4, -12, 0 }, { 3.9, 0, 0, 0 }, { 4.4, 12, 0, 0, e = "out" }, { 5.5, 10, 0, 0 }, { L, 0, 0, 0 } },
			Head = { { 0, -6, 0, 0 }, { 1.2, -8, 16, -5 }, { 1.9, -8, 18, -5 }, { 2.8, -8, -16, 5 }, { 3.5, -8, -18, 5 }, { 3.9, -6, 0, 0 }, { 4.4, 12, 0, 0, e = "out" }, { 5.4, 10, 0, 0 }, { L, -6, 0, 0 } },
		}, { { 0, 1 } }), { { 0, 0.03 }, { 4.0, 0.03 }, { 4.42, 0.8, e = "out" }, { 5.3, 0.74 }, { 5.55, 0.02, e = "in" }, { L, 0.03 } }),
		cues = { { 0.7, "hiss" }, { 4.35, "growl" }, { 5.5, "strike" } },
	})
	local W = 1.3
	s:clip("walk", {
		length = W, loop = true, faces = { { 0, "open" } },
		waves = wave({ { "Hips", "ry", 9, W, 0.1 }, { "Waist", "ry", -11, W }, { "Chest", "ry", -7, W, -0.1 }, { "Neck", "ry", 9, W, -0.2 }, { "Head", "ry", 4, W, -0.2 }, { "Hips", "x", 0.4, W, 0.2 } }, 25, W, 1.2),
		keys = jaw(coil({ Waist = { { 0, -8, 0, 0 } }, Chest = { { 0, -10, 0, 0 } }, Neck = { { 0, 4, 0, 0 } }, Head = { { 0, 8, 0, 0 } } }, { { 0, 0 } }), { { 0, 0.03 } }),
		cues = { { 0, "slither" } },
	})
	-- low and long, like something poured out
	local R = 0.72
	s:clip("run", {
		length = R, loop = true, faces = { { 0, "angry" } },
		waves = wave({ { "Hips", "ry", 12, R, 0.1 }, { "Waist", "ry", -15, R }, { "Chest", "ry", -10, R, -0.1 }, { "Neck", "ry", 13, R, -0.2 }, { "Head", "ry", 5, R, -0.2 }, { "Hips", "x", 0.55, R, 0.2 } }, 31, R, 1.6),
		keys = jaw(coil({ Hips = { { 0, 0, 0, 0 } }, Waist = { { 0, -34, 0, 0 } }, Chest = { { 0, -30, 0, 0 } }, Neck = { { 0, 24, 0, 0 } }, Head = { { 0, 32, 0, 0 } }, }, { { 0, 0 } }), { { 0, 0.26 } }),
		cues = { { 0, "slither" } },
	})
	-- Molten Bite: back like a spring, then the whole neck is a straight line and the jaw shuts on the end of it
	s:clip("attack", {
		length = 1.05, hit = 0.44, fade = 0.05, faces = { { 0, "angry" } }, cues = { { 0.06, "hiss" }, { 0.36, "strike" }, { 0.45, "bite" } },
		keys = jaw(coil({
			Hips = { { 0, 0, 0, 0 }, { 0.26, 0, 0, 0, z = 1.1, e = "out" }, { 0.44, 0, 0, 0, z = -2.4, e = "in" }, { 0.62, 0, 0, 0, z = -2.1 }, { 1.05, 0, 0, 0 } },
			Waist = { { 0, 0, 0, 0 }, { 0.26, 20, 0, 0, e = "out" }, { 0.44, -42, 0, 0, e = "in" }, { 0.62, -36, 0, 0 }, { 1.05, 0, 0, 0 } },
			Chest = { { 0, 0, 0, 0 }, { 0.26, 26, 0, 0, e = "out" }, { 0.44, -44, 0, 0, e = "in" }, { 0.62, -36, 0, 0 }, { 1.05, 0, 0, 0 } },
			Neck = { { 0, 0, 0, 0 }, { 0.28, -26, 0, 0, e = "out" }, { 0.44, 22, 0, 0, e = "in" }, { 0.62, 14, 0, 0 }, { 1.05, 0, 0, 0 } },
			Head = { { 0, -6, 0, 0 }, { 0.28, 22, 0, 0, e = "out" }, { 0.38, 66, 0, 0 }, { 0.44, 52, 0, 12, e = "in" }, { 0.56, 48, 0, -14 }, { 0.66, 44, 0, 8 }, { 1.05, -6, 0, 0 } },
		}, { { 0, 1 }, { 0.3, 1 }, { 0.46, 0.72, e = "in" }, { 1.05, 1 } }), { { 0, 0.03 }, { 0.28, 0.7, e = "out" }, { 0.39, 1 }, { 0.445, 0, e = "in" }, { 1.05, 0.03 } }),
	})
	-- Swallowed Fire: the head falls back and everything that burns goes into it. It shuts, it swallows, and then it gives it all back
	s:clip("special", {
		length = 2.7, hit = 0.96, fade = 0.06, faces = { { 0, "angry" } }, cues = { { 0.06, "growl" }, { 0.5, "swallow" }, { 0.94, "roar" } },
		waves = { { "Jaw", "rx", 2, 0.1 } },
		keys = jaw(coil({
			Hips = { { 0, 0, 0, 0 }, { 0.3, 0, 0, 0, z = 0.7, e = "out" }, { 0.86, 0, 0, 0, z = 0.9 }, { 0.96, 0, 0, 0, z = -0.8, e = "in" }, { 2.2, 0, 0, 0, z = -0.5 }, { 2.7, 0, 0, 0 } },
			Waist = { { 0, 0, 0, 0 }, { 0.3, 12, 0, 0, e = "out" }, { 0.8, 18, 0, 0 }, { 0.96, -14, 0, 0, e = "in" }, { 2.2, -10, 0, 0 }, { 2.7, 0, 0, 0 } },
			Chest = { { 0, 0, 0, 0 }, { 0.3, 14, 0, 0, e = "out" }, { 0.8, 20, 0, 0 }, { 0.96, -18, 0, 0, e = "in" }, { 1.16, -8, 0, 0 }, { 1.36, -20, 0, 0, e = "in" }, { 1.56, -8, 0, 0 }, { 1.76, -20, 0, 0, e = "in" }, { 1.96, -8, 0, 0 }, { 2.16, -20, 0, 0, e = "in" }, { 2.7, 0, 0, 0 } },
			Neck = { { 0, 0, 0, 0 }, { 0.3, 10, 0, 0, e = "out" }, { 0.52, -8, 0, 0, e = "in" }, { 0.8, 22, 0, 0 }, { 0.96, -16, 0, 0, e = "in" }, { 1.16, 6, -8, 0 }, { 1.36, -18, -12, 0, e = "in" }, { 1.56, 6, 8, 0 }, { 1.76, -18, 12, 0, e = "in" }, { 1.96, 6, 0, 0 }, { 2.16, -18, 0, 0, e = "in" }, { 2.7, 0, 0, 0 } },
			Head = { { 0, -6, 0, 0 }, { 0.26, 30, 0, 0, e = "out" }, { 0.46, 34, 0, 0 }, { 0.54, -14, 0, 0, e = "in" }, { 0.84, 8, 0, 0 }, { 0.96, 50, 0, 0, e = "in" }, { 1.16, 14, 0, 0 }, { 1.36, 52, -8, 0, e = "in" }, { 1.56, 14, 0, 0 }, { 1.76, 52, 8, 0, e = "in" }, { 1.96, 14, 0, 0 }, { 2.16, 52, 0, 0, e = "in" }, { 2.7, -6, 0, 0 } },
		}, { { 0, 1 } }), {
			{ 0, 0.03 }, { 0.26, 1, e = "out" }, { 0.46, 1 }, { 0.54, 0, e = "in" }, { 0.86, 0 }, { 0.96, 0.8, e = "out" }, { 1.14, 0.3 }, { 1.36, 0.8, e = "out" }, { 1.54, 0.3 }, { 1.76, 0.8, e = "out" }, { 1.94, 0.3 }, { 2.16, 0.86, e = "out" }, { 2.4, 0.4 }, { 2.7, 0.03 },
		}),
	})
	-- The Open Jaw. Up to 0.5 it drinks fire, at 0.74 it goes into the ground head first. From 0.9 it is upright under the floor,
	-- the mouth to the sky; at 1.6 it shuts, at 1.98 it opens for the last time
	s:clip("ultimate", {
		length = 2.8, hit = 1.6, fade = 0.02, faces = { { 0, "angry" } }, cues = {},
		waves = { { "Jaw", "rx", 1.6, 0.12 } },
		keys = jaw(coil({
			Waist = { { 0, 6, 0, 0 }, { 0.3, 14, 0, 0, e = "out" }, { 0.48, 18, 0, 0 }, { 0.64, 0, 0, 0 }, { 2.8, 0, 0, 0 } },
			Chest = { { 0, 6, 0, 0 }, { 0.3, 12, 0, 0, e = "out" }, { 0.48, 14, 0, 0 }, { 0.64, -8, 0, 0 }, { 0.86, 0, 0, 0 }, { 2.8, 0, 0, 0 } },
			Neck = { { 0, 0, 0, 0 }, { 0.3, 8, 0, 0, e = "out" }, { 0.48, 10, 0, 0 }, { 0.64, 58, 0, 0 }, { 2.8, 58, 0, 0 } },
			Head = { { 0, -4, 0, 0 }, { 0.24, 18, 0, 0, e = "out" }, { 0.48, 22, 0, 0 }, { 0.64, 34, 0, 0 }, { 0.9, 32, 0, 0 }, { 1.44, 58, 0, 0 }, { 1.6, 32, 0, 0, e = "in" }, { 1.96, 32, 0, 0 }, { 2.04, 56, 0, 0, e = "out" }, { 2.8, 50, 0, 0 } },
		}, { { 0, 1 }, { 0.46, 1 }, { 0.64, 0, 88, e = "in" }, { 2.8, 0, 88 } }), {
			{ 0, 0.1 }, { 0.22, 1, e = "out" }, { 0.46, 1 }, { 0.58, 0.1, e = "in" }, { 0.86, 0.1 }, { 0.9, 1.1 }, { 1.44, 1.24 }, { 1.6, 0, e = "in" }, { 1.96, 0.02 }, { 2.04, 1.16, e = "out" }, { 2.8, 1.0 },
		}),
	})
	s:clip("hurt", {
		length = 0.5, fade = 0.04, faces = { { 0, "hurt" } }, cues = { { 0, "cry" } },
		keys = jaw(coil({
			Waist = { { 0, 0, 0, 0 }, { 0.1, 14, 0, 8, e = "out" }, { 0.5, 0, 0, 0 } }, Chest = { { 0, 0, 0, 0 }, { 0.12, 16, 0, 10, e = "out" }, { 0.5, 0, 0, 0 } },
			Neck = { { 0, 0, 0, 0 }, { 0.14, -22, 14, 0, e = "out" }, { 0.5, 0, 0, 0 } }, Head = { { 0, -6, 0, 0 }, { 0.1, 24, -16, 14, e = "out" }, { 0.5, -6, 0, 0 } },
		}, { { 0, 1 }, { 0.12, 0.86 }, { 0.5, 1 } }), { { 0, 0.03 }, { 0.1, 0.5, e = "out" }, { 0.5, 0.03 } }),
	})
	-- it goes up once more, stiff, then it falls to the side and the light in it goes out from the tail to the head
	s:clip("fall", {
		length = 1.6, hold = true, fade = 0.06, faces = { { 0, "hurt" }, { 1.0, "blink" } }, cues = { { 0.05, "cry" }, { 0.86, "stomp" } },
		keys = jaw(coil({
			Hips = { { 0, 0, 0, 0 }, { 0.4, 0, 0, 0, y = 0.2 }, { 0.86, 0, 0, 0, y = -0.1 }, { 1.6, 0, 0, 0, y = -0.1 } },
			Waist = { { 0, 0, 0, 0 }, { 0.36, 12, 0, 0, e = "out" }, { 0.86, -24, 0, -74, e = "in" }, { 1.6, -24, 0, -74 } },
			Chest = { { 0, 0, 0, 0 }, { 0.36, 10, 0, 0, e = "out" }, { 0.88, -26, 0, -20, e = "in" }, { 1.6, -26, 0, -20 } },
			Neck = { { 0, 0, 0, 0 }, { 0.36, 16, 0, 0, e = "out" }, { 0.9, -14, 0, 6, e = "in" }, { 1.6, -14, 0, 6 } },
			Head = { { 0, -6, 0, 0 }, { 0.36, 30, 0, 0, e = "out" }, { 0.9, 10, 0, 34, e = "in" }, { 1.02, 14, 0, 28 }, { 1.6, 10, 0, 34 } },
		}, { { 0, 1 }, { 0.9, 0.7 }, { 1.6, 0.66 } }), { { 0, 0.03 }, { 0.3, 0.9, e = "out" }, { 0.9, 0.4 }, { 1.6, 0.3 } }),
	})
	-- it won: it stands up as high as it can, opens the mouth to the sky and shows it that there is room
	s:clip("happy", {
		length = 2.6, faces = { { 0, "angry" }, { 2.1, "open" } }, cues = { { 0.42, "roar" }, { 1.32, "jaws" }, { 1.62, "jaws" }, { 1.9, "slither" } },
		waves = { { "Tail9", "rx", 10, 0.26 }, { "Tail10", "rx", 22, 0.26, -0.1 } },
		keys = jaw(coil({
			Hips = { { 0, 0, 0, 0 }, { 0.42, 0, 0, 0, y = 0.4, e = "out" }, { 1.9, 0, 0, 0, y = 0.3 }, { 2.6, 0, 0, 0 } },
			Waist = { { 0, 0, 0, 0 }, { 0.2, -16, 0, 0 }, { 0.44, -14, 0, 0, e = "out" }, { 1.9, -12, 0, 0 }, { 2.6, 0, 0, 0 } },
			Chest = { { 0, 0, 0, 0 }, { 0.2, -14, 0, 0 }, { 0.44, 14, 0, 0, e = "out" }, { 1.1, 14, 0, 8 }, { 1.7, 14, 0, -8 }, { 2.6, 0, 0, 0 } },
			Neck = { { 0, 0, 0, 0 }, { 0.2, -10, 0, 0 }, { 0.46, 34, 0, 0, e = "out" }, { 1.2, 32, 14, 0 }, { 1.8, 32, -14, 0 }, { 2.6, 0, 0, 0 } },
			Head = { { 0, -6, 0, 0 }, { 0.2, -10, 0, 0 }, { 0.46, 44, 0, 0, e = "back" }, { 1.24, 40, 0, 0 }, { 1.32, 26, 0, 0, e = "in" }, { 1.46, 42, 0, 0 }, { 1.62, 26, 0, 0, e = "in" }, { 2.6, -6, 0, 0 } },
		}, { { 0, 1 } }), { { 0, 0.03 }, { 0.2, 0 }, { 0.44, 1, e = "back" }, { 1.22, 0.95 }, { 1.32, 0, e = "in" }, { 1.46, 0.7, e = "out" }, { 1.62, 0, e = "in" }, { 2.6, 0.03 } }),
	})
	-- the floor opens like a mouth, and what comes out of it has one too
	s:clip("appear", {
		length = 1.9, fade = 0, faces = { { 0, "angry" }, { 1.6, "open" } }, cues = { { 0.1, "growl" }, { 0.5, "roar" }, { 1.2, "coil" } },
		keys = jaw(coil({
			Hips = { { 0, 0, 200, 0, y = -16 }, { 0.16, 0, 200, 0, y = -15 }, { 0.62, 0, 30, 0, y = 1.9, e = "out" }, { 0.8, 0, 6, 0, y = 1.6 }, { 1.1, 0, 0, 0, y = 0, e = "in" }, { 1.9, 0, 0, 0 } },
			Waist = { { 0, 0, 0, 0 }, { 0.62, 0, 0, 0 }, { 1.1, -16, 0, 0, e = "in" }, { 1.9, 0, 0, 0 } },
			Chest = { { 0, 0, 0, 0 }, { 0.62, 0, 0, 0 }, { 1.12, -14, 0, 0, e = "in" }, { 1.9, 0, 0, 0 } },
			Neck = { { 0, 56, 0, 0 }, { 0.62, 50, 0, 0 }, { 1.12, 4, 0, 0, e = "in" }, { 1.9, 0, 0, 0 } },
			Head = { { 0, 34, 0, 0 }, { 0.62, 40, 0, 0 }, { 1.12, 20, 0, 0, e = "in" }, { 1.3, 26, 0, 0 }, { 1.9, -6, 0, 0 } },
		}, { { 0, 0, 88 }, { 0.62, 0, 88 }, { 1.12, 0.6, 0, e = "in" }, { 1.6, 1 }, { 1.9, 1 } }), { { 0, 0.9 }, { 0.62, 1 }, { 1.12, 0.6 }, { 1.3, 0.8 }, { 1.6, 0.05, e = "in" }, { 1.9, 0.03 } }),
	})

	-- ───── what glows on it ─────
	local when = Grim.when
	local CHAIN = { "Neck", "Chest", "Waist", "Hips", "Tail2", "Tail4", "Tail6", "Tail8", "Tail10" }
	s:aura(function(d, t, c)
		local gone = c.clip("fall")
		local power = c.power * (1 - (if gone then Ease.at(gone, 0.5, 1.4) else 0))
		if power < 0.03 then
			return
		end
		local head: CFrame, low: CFrame = c.bone("Head"), c.bone("Jaw")
		-- how far the mouth stands open, 0 to 1
		local open = math.clamp((1 - head.LookVector:Dot(low.LookVector)) / 0.7, 0, 1)
		local throat, mouth: Vector3 = c.socket("Throat"), c.socket("Mouth").Position
		local out = (head.LookVector + low.LookVector).Unit
		local size = (head.Position - mouth).Magnitude / 2.45
		if open > 0.12 then
			local n = if d.low then 2 else 5
			for i = 1, n do
				local own = t * (1.9 + 0.3 * i) + i * 0.37
				local e = Ease.rand(i + math.floor(own) * 3)
				local foot = throat.Position + head.RightVector * (e - 0.5) * 0.9 * size + out * 0.2 * size
				Blaze.tongue(d, foot, out + UP * 0.22 + head.RightVector * (e - 0.5) * 0.5, (1.5 + 1.5 * e) * open * size * power, 0.1 + 0.8 * (own % 1), t, i * 3 + math.floor(own), TONE, i % 2 == 0)
			end
			d:light(throat.Position + out * 1.6 * size, HOT, 12 * size, 1.3 * open * power)
			if not d.low then
				d:emit("embers", CFrame.new(mouth), Vector3.new(1.2, 0.8, 1.2) * size, 0.7 * size, 0.9 * open * power)
			end
		else
			-- a tongue of fire, forked. It is out only for a moment
			local x = t % 1.9
			if x < 0.42 and not d.low then
				local far = math.sin(x / 0.42 * math.pi) * 1.9 * size
				local from = (head * CFrame.new(0, -0.18, -3.3)).Position
				local mid = from + head.LookVector * far * 0.6 - UP * 0.1 * far + head.RightVector * 0.1 * math.sin(t * 40) * size
				for _, side in { 1, -1 } do
					local tip = mid + head.LookVector * far * 0.5 + head.RightVector * side * 0.3 * far + UP * 0.12 * far * math.sin(t * 34 + side)
					d:path({ from, mid, tip }, 0.13 * size, 0.03 * size, HOT, 1, 0.5)
				end
			end
		end
		-- smoke out of the nose
		if not d.low then
			for _, side in { 1, -1 } do
				d:emit("mist", head * CFrame.new(side * 0.4, 0.5, -3.3), Vector3.new(0.2, 0.2, 0.2), 0.6 * size, 0.35 * power, TONE.edge)
			end
		end
		-- the light that goes down its body: always a little, and all of it after it has swallowed
		local full = math.max(when(c, "special", 0.54, 0.6, 1.0, 1.3), when(c, "happy", 1.3, 1.4, 2.2, 2.6))
		local special = c.clip("special")
		local x = if special and full > 0 then Ease.at(special, 0.52, 0.9) * 0.45 else (t * 0.28) % 1
		local at = x * (#CHAIN - 1) + 1
		local i = math.min(#CHAIN - 1, math.floor(at))
		local a: Vector3, b: Vector3 = c.bone(CHAIN[i]).Position, c.bone(CHAIN[i + 1]).Position
		local lump = a:Lerp(b, at - i)
		d:light(lump + UP * 1.0 * size, FLAME, (6 + 5 * full) * size, (0.9 + 0.7 * full) * power)
		if full > 0.05 then
			d:ball(lump, Vector3.one * 2.75 * size * full, HOT, 0.3 * full)
		end
		d:light(c.socket("Heart").Position, FLAME, 9 * size, 0.8 * power)
		-- drops fall from between the slates and go out
		for k = 1, if d.low then 1 else 3 do
			local own = t * (0.7 + 0.13 * k) + k * 0.4
			local y = own % 1
			local bone: CFrame = c.bone(CHAIN[(k * 2 + math.floor(own)) % 4 + 1])
			local from = bone.Position + bone.RightVector * (if (k + math.floor(own)) % 2 == 0 then 1 else -1) * 0.9 * size
			d:ball(from - UP * (2.4 * y * y) * size, Vector3.new(0.13, 0.26, 0.13) * size * (1 - 0.5 * y), if y < 0.5 then HOT else FLAME, (1 - y) * power)
		end
		local tip = c.socket("Blade").Position
		Blaze.tongue(d, tip, UP, 0.95 * size * power, (t * 1.8) % 1, t, 9 + math.floor(t * 1.8), TONE, true)
		-- the floor under it before it comes, and when it goes
		local now = c.clip("appear")
		if now and now < 1.7 then
			local y = Ease.at(now, 0.02, 0.4)
			Blaze.veins(d, c.root.Position + UP * 0.1, 7 * size, 1.4 * Ease.outCubic(y), { arms = if d.low then 5 else 7, steps = 3, seed = 9, alpha = 1 - Ease.at(now, 1.1, 1.7), heat = 1, t = t, tone = TONE, bare = d.low })
			Blaze.front(d, c.root.Position, t, (1 + 7 * Ease.outCubic(Ease.at(now, 0.3, 0.9))) * size, 2.2 * size * (1 - Ease.at(now, 0.3, 0.9)), 1 - Ease.at(now, 0.5, 0.9), TONE)
		end
	end)
	Tier(s, "rare", { wide = 3.4, tall = 5.8 })
end
