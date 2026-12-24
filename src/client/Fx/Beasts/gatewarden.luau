--!strict
-- Gatewarden's attacks: Stone Verdict, Portcullis and Nobody Passes, and the three it uses as a wild beast.
-- Everything here opens or shuts. Whatever was in between has bad luck.
local Kit = require(game:GetService("ReplicatedStorage").Shared.Kit)
local S = require(script.Parent.Parent.Common.Shapes)
local Steps = require(script.Parent.Steps)
local G = require(script.Parent.Grimfx)
local Ease, Draw = Kit.Ease, Kit.Draw
type D = Kit.Draw

local hex = Color3.fromHex
local WHITE, PALE, GLOW, STORM, DEEP = hex("FBF8FF"), hex("E6DAFF"), hex("B894FF"), hex("8A55FF"), hex("3A1E8A")
local STONE, LIGHT, DARK, IRON, WOOD, BOARD, BRONZE = hex("4A4C56"), hex("6B6D79"), hex("2C2E36"), hex("25262D"), hex("4A342C"), hex("5E4336"), hex("B08A4A")
local TONE: G.Blow = { hot = WHITE, light = PALE, main = STORM, deep = DEEP, points = 5, dust = true }
local UP = Vector3.new(0, 1, 0)

local function bolt(d: D, a: Vector3, b: Vector3, wide: number, alpha: number, seed: number, wild: number?)
	if alpha > 0.03 then
		d:zap(a, b, wide * 1.7, DEEP, alpha * 0.8, seed, wild or 0.12)
		d:zap(a, b, wide, STORM, alpha, seed, wild or 0.12)
		d:zap(a, b, wide * 0.44, WHITE, alpha, seed, wild or 0.12)
	end
end
-- lightning that changes its mind forty times a second
local function tick(t: number, much: number?): number
	return math.floor(t * (much or 26))
end
-- an iron gate that comes up out of the ground on its points. up 0 to 1
local function grate(d: D, cf: CFrame, wide: number, high: number, up: number, hot: number, alpha: number)
	if up <= 0.02 or alpha <= 0.02 then
		return
	end
	local n = if d.low then 4 else 6
	local lift = high * 1.3 * (up - 1)
	local bar = 0.045 * wide
	for i = 1, n do
		local x = wide * ((i - 0.5) / n - 0.5)
		local h = high * (0.84 + 0.16 * math.sin(i / (n + 1) * math.pi))
		d:box(cf * CFrame.new(x, lift + h / 2, 0), Vector3.new(bar, h, bar), IRON, alpha, "metal")
		d:ball(cf * CFrame.new(x, lift + h, 0), Vector3.new(bar * 2, high * 0.34, bar * 1.3), if hot > 0.4 then PALE else GLOW, alpha)
		if hot > 0.05 then
			d:box(cf * CFrame.new(x, lift + h / 2, bar * 0.4), Vector3.new(bar * 0.4, h, bar * 0.6), GLOW, alpha * hot)
		end
	end
	for k = 0, 1 do
		d:box(cf * CFrame.new(0, lift + high * (0.24 + 0.36 * k), 0), Vector3.new(wide * 0.96, bar * 1.2, bar * 1.2), IRON, alpha, "metal")
	end
end

local Gatewarden = {}
Gatewarden["gatewarden.fight"] = { move = G.prowl({ beat = 1.5, near = 9, far = 14, bank = 3, wide = 70 }), clip = "walk" }

-- ───── Stone Verdict ─────
local function verdict(d: D, t: number, c: any, at: Vector3, size: number)
	local tip = c.socket("Blade").Position
	local h = t - c.hit
	if h < 0 then
		-- the blade drinks
		local x = Ease.at(t, 0.05, c.hit)
		for i = 1, if d.low then 3 else 6 do
			local a = i * 2.4 + tick(t)
			bolt(d, tip + Vector3.new(math.cos(a), 0.8 + 0.6 * math.sin(a * 1.7), math.sin(a)) * (5 - 2 * x), tip, 0.12 + 0.12 * x, x, i + tick(t) * 3, 0.24)
		end
		d:ball(tip, Vector3.one * (0.6 + 1.8 * x * x), PALE, x)
		d:light(tip, STORM, 24, 2.6 * x)
		return
	end
	local floor = S.ground(c, at, 0.08)
	if h < 0.3 then
		local on = 1 - Ease.at(h, 0.1, 0.3)
		bolt(d, tip, at, 0.75 * size * on + 0.1, on, tick(t), 0.09)
		bolt(d, at + UP * 32 + Vector3.new(5, 0, 3), at, 1.1 * size * on + 0.1, on, tick(t) + 5, 0.08)
		for i = 1, if d.low then 2 else 5 do
			local a = i * 1.26 + tick(t)
			bolt(d, at, floor.Position + Vector3.new(math.cos(a), 0, math.sin(a)) * 6.5 * size, 0.28, on, i * 3 + tick(t), 0.2)
		end
	end
	-- and the ground agrees with it
	for i = 1, if d.low then 3 else 5 do
		local a = i / 5 * 6.283 + 0.4
		local out = Vector3.new(math.cos(a), 0, math.sin(a))
		local up = Ease.outCubic(Ease.at(h, 0.01 * i, 0.12 + 0.01 * i)) * (1 - Ease.at(h, 0.6, 0.9))
		G.stone(d, CFrame.new(floor.Position + out * 2.7 * size) * CFrame.fromMatrix(Vector3.zero, Vector3.new(-out.Z, 0, out.X), (UP * 1.6 - out).Unit), 1.5 * size, 5.4 * size, up, 1 - Ease.at(h, 0.2, 0.6), GLOW, i)
	end
	S.cracks(d, floor.Position, 6.5 * size, if d.low then 6 else 10, Ease.outCubic(Ease.at(h, 0, 0.12)), DARK, STORM, 1 - Ease.at(h, 0.6, 1), c.seed or 1)
	G.blow(d, c, at, UP, h, 6.6 * size, TONE, c.seed or 1)
	G.rubble(d, floor.Position + UP, h, 10, 0.8 * size, 15, c.seed or 1, GLOW)
end
Gatewarden["gatewarden.basic"] = {
	length = function(c: any): number
		return c.hit + 1
	end,
	draw = function(d: D, t: number, c: any)
		verdict(d, t, c, S.chest(c.target()), 1)
	end,
	cues = { { 0.05, "sound", "gatewarden.grind" }, { "hit", "sound", "gatewarden.bolt" }, { "hit", "shake", 0.4 }, { "hit", "split", 0.35 }, { "hit", "burst" } },
}

-- ───── Portcullis ─────
local function line(d: D, t: number, c: any)
	local range, wide = c.attack.range or 32, c.attack.radius or 8
	local from = c.root.Position
	local dir = Steps.toward(c, c.to)
	local floor = Steps.facing(Vector3.new(from.X, S.ground(c, from, 0).Y, from.Z), from + dir, c.root)
	local h = t - c.hit
	if h < 0 then
		local x = Ease.at(t, 0.1, c.hit)
		-- a line of light on the floor. This is where it will be
		for _, side in { 1, -1 } do
			d:box(floor * CFrame.new(side * wide * 0.5, 0.1, -range * x / 2), Vector3.new(0.3, 0.08, range * x), GLOW, 0.9 * x)
		end
		S.cracks(d, (floor * CFrame.new(0, 0.08, -3)).Position, 5 * x, 8, x, DARK, STORM, x, 2)
		d:light(floor.Position + UP * 4, STORM, 22, 2 * x)
		return
	end
	local n = if d.low then 4 else 6
	for i = 1, n do
		local k = (i - 0.5) / n
		local own = h - 0.055 * (i - 1)
		if own > 0 then
			local place = floor * CFrame.new(0, 0, -range * k - 2) * CFrame.Angles(math.rad(-9), 0, 0)
			local up = Ease.outCubic(Ease.at(own, 0, 0.1)) * (1 - Ease.at(h, 1.0 + 0.03 * i, 1.3 + 0.03 * i))
			local high = 6.2 + 1.1 * i
			grate(d, place, wide * (0.92 + 0.05 * i), high, up, 1 - Ease.at(own, 0.15, 0.6), 1)
			-- lightning jumps from point to point
			if own < 0.55 and not (d.low and i % 2 == 0) then
				local a = (place * CFrame.new(-wide * 0.45, high * 0.96, 0)).Position
				local b = (place * CFrame.new(wide * 0.45, high * 0.96, 0)).Position
				bolt(d, a, b, 0.26, 1 - Ease.at(own, 0.3, 0.55), i + tick(t), 0.16)
			end
			G.rubble(d, (place * CFrame.new(0, 0.6, 0)).Position, own, 5, 0.8, 13, i * 3, GLOW)
			if own < 0.1 then
				d:emit("dust", place * CFrame.new(0, 0.6, 0), Vector3.new(wide * 0.9, 0.5, 1.5), 1.1, 1.2)
			end
		end
	end
	local x = Ease.at(h, 0, 0.4)
	if x < 1 then
		d:light((floor * CFrame.new(0, 4, -range * x)).Position, STORM, 34, 3 * (1 - x * 0.4))
		G.blow(d, c, (floor * CFrame.new(0, 1.5, -3)).Position, UP, h, 7, TONE, 3)
	end
end
local function lineEnd(c: any): number
	return c.hit + 1.55
end
Gatewarden["gatewarden.special"] = { length = lineEnd, draw = line, cues = { { 0.08, "sound", "gatewarden.grind" }, { "hit", "sound", "gatewarden.gate" }, { "hit", "shake", 0.75 }, { "hit", "split", 0.5 }, { "hit", "haze", 0.25 } } }

-- ───── Nobody Passes ─────
-- 0.70 a gate stands up behind them. 1.40 the bar calls the sky down. 2.00 the gate opens. 2.50 the sky follows. 3.10 it shuts, with them in it.
local HIT, SKY, SHUT, OVER = 2.0, 2.5, 3.1, 3.7
local BIG, BACK = 1.55, 25
local AT, HALF = -9, 9.6
local LAMP = hex("C9B4FF")
-- open 0 to 1, up 0 to 1, light 0 to 1
local function gate(d: D, foot: CFrame, up: number, open: number, light: number, t: number)
	if up <= 0.02 then
		return
	end
	local cf = foot * CFrame.new(0, -37 * (1 - up), 0)
	for _, side in { 1, -1 } do
		local x = side * (HALF + 4)
		d:box(cf * CFrame.new(x, 15, -1), Vector3.new(8, 32, 8), STONE, 1, "granite")
		d:box(cf * CFrame.new(x, 1.6, -0.6), Vector3.new(9.6, 4, 9.6), DARK, 1, "granite")
		d:box(cf * CFrame.new(x, 30.6, -1), Vector3.new(10, 2, 10), LIGHT, 1, "limestone")
		for i = 0, 3 do
			local a = math.rad(45 + 90 * i)
			d:box(cf * CFrame.new(x + math.sin(a) * 5.2, 33, -1 + math.cos(a) * 5.2), Vector3.new(2.6, 3.4, 2.6), STONE, 1, "granite")
		end
		d:box(cf * CFrame.new(x, 20, 3.1), Vector3.new(0.9, 5.4, 0.3), LAMP, 1)
		if not d.low then
			d:box(cf * CFrame.new(x, 11.5, 3.1), Vector3.new(0.7, 3.4, 0.3), LAMP, 1)
			for k = 0, 2 do
				d:box(cf * CFrame.new(x + side * (1.6 - 2.4 * (k % 2)), 7 + 7.4 * k, 3.1), Vector3.new(3, 1.6, 0.4), if k == 1 then LIGHT else DARK, 1, "granite")
			end
		end
	end
	-- the arch, with the name of the place cut into it
	d:box(cf * CFrame.new(0, 26.6, -1), Vector3.new(HALF * 2 + 1, 5.4, 6), STONE, 1, "granite")
	d:box(cf * CFrame.new(0, 29.8, -1), Vector3.new(HALF * 2 + 2, 1.2, 7), LIGHT, 1, "limestone")
	local n = if d.low then 5 else 9
	for i = 1, n do
		local a = math.rad(-78 + 156 * (i - 0.5) / n)
		d:box(cf * CFrame.new(math.sin(a) * (HALF + 0.4), 14.4 + math.cos(a) * (HALF + 0.2), 1.6) * CFrame.Angles(0, 0, -a), Vector3.new(HALF * 2.6 / n, 2.3, 2), if i % 2 == 0 then LIGHT else STONE, 1, "limestone")
	end
	for i = -1, 1 do
		G.letter(d, cf * CFrame.new(i * 4.4, 27.2, 2.2), 3 + i * 2, 3, GLOW, 0.4 + 0.6 * light, 0.3)
	end
	-- what waits behind it
	if open > 0.01 then
		d:ball(cf * CFrame.new(0, 11.5, -2.2), Vector3.new(HALF * 2.1, 25, 0.8), STORM, 1)
		d:ball(cf * CFrame.new(0, 11, -1.6), Vector3.new(HALF * 1.5, 20, 0.8), GLOW, 1)
		d:ball(cf * CFrame.new(0, 10, -1.0), Vector3.new(HALF * 0.9, 15, 0.8), WHITE, 1)
	end
	-- two leaves of old wood
	for _, side in { 1, -1 } do
		local leaf = cf * CFrame.new(side * HALF, 0, 0.6) * CFrame.Angles(0, side * math.rad(112 * open), 0)
		local boards = if d.low then 2 else 4
		local w = HALF / boards
		for i = 1, boards do
			local far = w * (i - 0.5)
			local high = 14 + math.sqrt(math.max(0, HALF * HALF - (HALF - far) ^ 2))
			d:box(leaf * CFrame.new(-side * far, high / 2, 0), Vector3.new(w * 0.97, high, 0.9), if i % 2 == 0 then BOARD else WOOD, 1, "wood")
		end
		for _, y in { 4, 13 } do
			d:box(leaf * CFrame.new(-side * HALF / 2, y, 0.1), Vector3.new(HALF * 0.98, 1.3, 1.3), IRON, 1, "metal")
			if not d.low then
				for i = 0, 2 do
					d:ball(leaf * CFrame.new(-side * (1.6 + 3 * i), y, 0.9), Vector3.new(0.8, 0.8, 0.5), BRONZE, 1, "metal")
				end
			end
		end
		-- light along the edge that opens
		d:box(leaf * CFrame.new(-side * (HALF - 0.1), 11.5, 0.1), Vector3.new(0.24 + 0.3 * light, 23, 1.0), if light > 0.6 then WHITE else GLOW, 1)
	end
	-- the keyhole, taller than a man
	local shut = 1 - Ease.at(open, 0, 0.12)
	if shut > 0 then
		local eye = cf * CFrame.new(0, 10, 1.4)
		d:ball(eye, Vector3.new(4.6, 4.6, 0.6), BRONZE, shut, "metal")
		d:ball(eye * CFrame.new(0, 0.5, 0.3), Vector3.new(1.7, 1.7, 0.5), WHITE, shut)
		d:ball(eye * CFrame.new(0, -0.7, 0.3), Vector3.new(0.9, 2.6, 0.5), WHITE, shut)
		d:ring(eye * CFrame.Angles(math.pi / 2, 0, 0), 2.7 + 0.2 * math.sin(t * 20), 0.24, GLOW, shut * light)
	end
end
local function field(d: D, t: number, c: any)
	local place = c.realm
	if not place then
		return
	end
	local Realm = Kit.Realm
	local sky = place.sky
	-- one wall, all the way round. It has no other gate
	local n = if d.low then 10 else 14
	for i = 1, n do
		local angle = i / n * 360
		local high = (15 + 3 * (i % 2)) * sky
		local seg = Realm.edge(place, angle, high / 2 - 2, 4)
		d:box(seg, Vector3.new(22, high, 3), hex("2E2F3C"), 1, "granite")
		local tower = Realm.edge(place, angle + 180 / n, high * 0.72 - 2, 5.4)
		d:box(tower, Vector3.new(6.4, high * 1.44, 5), hex("393A49"), 1, "granite")
		d:box(tower * CFrame.new(0, high * 0.72, 0), Vector3.new(8, 1.6, 6), hex("4A4B5C"), 1, "granite")
		if not d.low then
			for k = -1, 1 do
				d:box(tower * CFrame.new(k * 2.9, high * 0.72 + 1.8, -0.6), Vector3.new(1.7, 2, 3), hex("393A49"), 1, "granite")
				d:box(seg * CFrame.new(k * 6, high / 2 + 0.9, 0), Vector3.new(3, 2, 3), hex("2E2F3C"), 1, "granite")
			end
			d:box(tower * CFrame.new(0, high * 0.3, -2.6), Vector3.new(0.7, 3.2, 0.3), LAMP, 1)
		end
	end
	-- a sky that has been angry for a week
	for i = 1, if d.low then 5 else 10 do
		Realm.cloud(d, place, i * 36 + t * 5, 34 + 7 * (i % 3), 26 + 7 * (i % 2), hex(if i % 2 == 0 then "2A2350" else "3C3170"), 1, 5 + i % 3)
	end
	for i = 1, 3 do
		local k = tick(t, 5) + i * 13
		if Ease.rand(k * 1.9) < 0.4 then
			local angle = 360 * Ease.rand(k * 3.3)
			bolt(d, Realm.edge(place, angle, 46 * sky, 8).Position, Realm.edge(place, angle + 9, 12 * sky, 8).Position, 0.8, 1, tick(t, 16) + i, 0.14)
		end
	end
end
Gatewarden["gatewarden.ultimate"] = {
	hit = HIT,
	length = OVER,
	blows = { 0, SKY - HIT, SHUT - HIT },
	scene = {
		-- a gate, and light in the gap. It opens for the camera
		page = function(d: D, cf: CFrame, x: number, out: number, t: number)
			local rise = Ease.outCubic(Ease.at(x, 0, 0.45))
			local wall, wood, light = Color3.fromHex("9395A4"), Color3.fromHex("8C5B4A"), Color3.fromHex("B894FF")
			d:box(cf * CFrame.new(0, -1.3 + 0.95 * rise, -0.05), Vector3.new(1.16, 1.9 * rise, 0.04), light, 1)
			for side = -1, 1, 2 do
				d:box(cf * CFrame.new(side * 0.86, -1.42 + 1.2 * rise, -0.13), Vector3.new(0.46, 2.4 * rise, 0.1), wall, 1, "smooth")
				for k = -1, 1 do
					d:box(cf * CFrame.new(side * 0.86 + k * 0.17, -1.42 + 2.5 * rise, -0.13), Vector3.new(0.12, 0.2, 0.1), wall, rise, "smooth")
				end
				local open = 0.31 + 0.5 * Ease.inCubic(out)
				d:box(cf * CFrame.new(side * open, -1.34 + 0.9 * rise, -0.08), Vector3.new(0.52, 1.8 * rise, 0.06), wood, 1, "smooth")
				for k = 0, 2 do
					d:box(cf * CFrame.new(side * open, -1.1 + 0.62 * k * rise, -0.12), Vector3.new(0.56, 0.09, 0.04), Color3.fromHex("3A3440"), rise, "smooth")
				end
			end
			for i = -3, 3 do
				local a = i / 3 * 1.35
				local own = Ease.back(Ease.at(x, 0.3 + 0.05 * math.abs(i), 0.55 + 0.05 * math.abs(i)))
				if own > 0.05 then
					d:box(cf * CFrame.new(-math.sin(a) * 0.62, 0.42 + math.cos(a) * 0.42, -0.14) * CFrame.Angles(0, 0, a), Vector3.new(0.3, 0.3 * own, 0.1), Color3.fromHex(if i % 2 == 0 then "B4B6C2" else "9395A4"), 1, "smooth")
				end
			end
		end,
		realm = { sky = { "4E3F86", "261E56", "110D2A", "050409" }, floor = { "3A3B48", "4A4C5A", "272833" }, rim = "B894FF", things = field },
		beast = function(t: number, c: any): (CFrame, number)
			return Steps.stage(c) * CFrame.new(0, -22 * (1 - Ease.outCubic(Ease.at(t, 0, 0.26))) - 26 * Ease.inCubic(Ease.at(t, 3.44, OVER)), BACK), BIG
		end,
		camera = function(t: number, c: any): (Vector3, Vector3, number, number?)
			local f = Steps.stage(c)
			local function at(x: number, y: number, z: number): Vector3
				return (f * CFrame.new(x, y, z)).Position
			end
			if t < 0.74 then
				-- it does not hurry
				local x = Ease.smooth(Ease.at(t, 0, 0.74))
				return at(-5 + 2.5 * x, 2 + 0.6 * x, 7.4 - 0.8 * x), at(0.6, 12 + 1.4 * x, BACK), 64 - 5 * x, math.rad(3 * x)
			elseif t < 1.4 then
				-- behind them, a gate that was not there
				local x = Ease.smooth(Ease.at(t, 0.74, 1.4))
				return at(12 - 4 * x, 2.4 + 1.4 * x, 19 + 3 * x), at(0, 9 + 5 * x, AT), 70, math.rad(-4 + 4 * x)
			elseif t < HIT - 0.06 then
				-- the bar, and what comes to it
				local x = Ease.at(t, 1.4, HIT - 0.06)
				local look = (c.bone("Chest") * CFrame.new(0.6, 3.4, 0)).Position
				return look + f:VectorToWorldSpace(Vector3.new(10 - 3 * x, -7 + 1 * x, -21 + 2 * x)), look + UP * (5.5 - 1 * x) + f:VectorToWorldSpace(Vector3.new(3, 0, 0)), 68, math.rad(-6)
			elseif t < SKY - 0.03 then
				-- it opens
				local x = Ease.outCubic(Ease.at(t, HIT - 0.06, SKY))
				return at(-19 - 3 * x, 5 + 2 * x, 15 + 3 * x), at(1, 9.5, AT + 3), 72, math.rad(-3)
			end
			local x = Ease.outCubic(Ease.at(t, SKY, OVER))
			return at(17 + 5 * x, 15 + 5 * x, 27 + 5 * x), at(0, 9.5, AT + 3), 68, math.rad(2 - 2 * x)
		end,
		dim = function(t: number): number
			return 0.14 * Steps.span(t, 0, 0.3, 3.3, OVER)
		end,
		tint = function(t: number): (Color3, number)
			return GLOW, 0.14 * Ease.at(t, 0.3, 1) * (1 - Ease.at(t, 3.1, OVER))
		end,
	},
	draw = function(d: D, t: number, c: any)
		local f = Steps.stage(c)
		local mid = Vector3.new(f.Position.X, S.ground(c, f.Position, 0).Y, f.Position.Z)
		local floor = CFrame.new(mid) * f.Rotation
		local up = Ease.outCubic(Ease.at(t, 0.7, 1.25))
		local open = Ease.outCubic(Ease.at(t, HIT - 0.04, HIT + 0.24)) * (1 - Ease.inCubic(Ease.at(t, SHUT - 0.2, SHUT)))
		local light = Ease.at(t, 1.1, HIT) * (1 - Ease.at(t, SHUT, SHUT + 0.3))
		gate(d, floor * CFrame.new(0, 0, AT), up, open, light, t)
		if t > 0.68 and t < 1.3 then
			for _, side in { 1, -1 } do
				d:emit("dust", floor * CFrame.new(side * (HALF + 4), 1, AT + 4), Vector3.new(9, 1, 5), 2.2, 1.6)
				G.rubble(d, (floor * CFrame.new(side * (HALF + 3), 1, AT + 4)).Position, t - 0.72, 9, 1.8, 20, side + 3, GLOW)
			end
			S.cracks(d, (floor * CFrame.new(0, 0.5, AT + 3)).Position, 15, 10, Ease.at(t, 0.7, 1), DARK, STORM, 1 - Ease.at(t, 1.2, 1.6), 5)
		end
		-- the bar calls
		if t > 1.3 and t < HIT then
			local tip = c.socket("Blade").Position
			local x = Ease.at(t, 1.3, 1.6)
			for i = 1, if d.low then 2 else 4 do
				bolt(d, tip + Vector3.new(9 * math.cos(i * 2.1), 34, 9 * math.sin(i * 2.1)), tip, 0.5 + 0.4 * x, x, tick(t) + i * 3, 0.13)
			end
			d:ball(tip, Vector3.one * (2 + 2.4 * x + 0.5 * math.sin(t * 50)), GLOW, 0.8 * x)
			d:ball(tip, Vector3.one * (1.2 + 1.6 * x), WHITE, x)
			d:light(tip, STORM, 60, 3 * x)
		end
		local h = t - HIT
		if h >= 0 then
			-- the storm comes through the gate, and they are standing in the way
			local pour = Steps.span(t, HIT, HIT + 0.1, SHUT - 0.3, SHUT - 0.05)
			for i = 1, if d.low then 12 else 34 do
				local x = (h * 2.1 + i * 0.137) % 1
				if h * 2.1 + 0.6 > x then
					local a = i * 2.4 + t * 2
					local r = 1.5 + 6.5 * x ^ 0.7 * (0.4 + 0.6 * Ease.rand(i * 3.1))
					local place = floor * CFrame.new(math.cos(a) * r, 6 + math.sin(a) * r * 0.8, AT + 27 * x) * CFrame.Angles(math.rad(-9 * math.sin(a)), math.rad(12 * math.cos(a)), 0)
					local w = 0.5 + 1.1 * Ease.rand(i * 1.3)
					d:ball(place, Vector3.new(w, w, 5 + 7 * x), if i % 5 == 0 then WHITE elseif i % 2 == 0 then GLOW else STORM, pour * (1 - Ease.at(x, 0.75, 1)))
				end
			end
			-- and the cloud it rides on
			if not d.low then
				d:emit("mist", floor * CFrame.new(0, 6, AT + 5), Vector3.new(13, 9, 9), 3.4, 2.4 * pour, { DEEP, STORM, GLOW })
			end
			for i = 1, if d.low then 4 else 9 do
				local a = i * 2.4 + tick(t)
				local to = (floor * CFrame.new(math.cos(a) * 7, 0.6 + 7 * Ease.rand(a), 10 + 6 * Ease.rand(a * 1.3))).Position
				bolt(d, (floor * CFrame.new(3 * math.cos(a * 2), 7 + 5 * Ease.rand(a * 2), AT)).Position, to, 0.6, pour, tick(t) * 3 + i, 0.14)
			end
			G.blow(d, c, mid + UP * 4, -f.LookVector, h, 13, TONE, 2)
			S.wave(d, floor * CFrame.new(0, 0.6, 0), Ease.at(h, 0, 0.4), 3, 28, 3, PALE, 1, STORM)
			d:light((floor * CFrame.new(0, 10, AT + 6)).Position, STORM, 80, 3.2 * pour)
		end
		-- the sky does what the gate does
		local z = t - SKY
		if z >= 0 then
			for i = 1, if d.low then 4 else 8 do
				local own = z - 0.035 * i
				if own > 0 and own < 0.3 then
					local a, r = i * 2.4, 2 + 5.4 * math.sqrt(i / 8)
					local foot = mid + Vector3.new(math.cos(a) * r, 0.5, math.sin(a) * r)
					bolt(d, foot + Vector3.new(4 * math.sin(i), 46, 4 * math.cos(i)), foot, 1.9 * (1 - Ease.at(own, 0.1, 0.3)) + 0.1, 1 - Ease.at(own, 0.14, 0.3), tick(t) + i * 5, 0.07)
					d:ball(foot, Vector3.new(5, 2, 5) * (0.5 + own * 3), WHITE, 1 - Ease.at(own, 0.05, 0.25))
				end
			end
			G.blow(d, c, mid + UP * 2, UP, z, 14, TONE, 5)
			S.wave(d, floor * CFrame.new(0, 0.7, 0), Ease.at(z, 0, 0.4), 3, 30, 3, WHITE, 1, STORM)
			S.cracks(d, mid + UP * 0.5, 17, if d.low then 8 else 14, Ease.outCubic(Ease.at(z, 0, 0.2)), DARK, GLOW, 1, 7)
			G.rubble(d, mid + UP, z, 16, 1.7, 22, 5, GLOW)
		end
		-- and that is that
		local y = t - SHUT
		if y >= 0 then
			local seam = floor * CFrame.new(0, 0, AT + 1.8)
			for k = 0, 2 do
				local x = Ease.at(y, 0.04 * k, 0.42 + 0.06 * k)
				d:ring(seam * CFrame.new(0, 10, 0) * CFrame.Angles(math.pi / 2, 0, 0), 3 + (20 - 3 * k) * Ease.outQuad(x), 2 * (1 - x), if k == 0 then WHITE else GLOW, 1 - x)
				S.wave(d, floor * CFrame.new(0, 0.6 + 0.3 * k, AT + 4), x, 4, 40 - 7 * k, 4 - k, if k == 0 then WHITE else PALE, 1, STORM)
			end
			d:box(seam * CFrame.new(0, 12, 0.2), Vector3.new(1.6 * (1 - Ease.at(y, 0, 0.25)), 26, 0.6), WHITE, 1 - Ease.at(y, 0.1, 0.25))
			for i = 1, if d.low then 5 else 12 do
				local a = i / 12 * 2 * math.pi
				if y < 0.32 then
					bolt(d, (seam * CFrame.new(0, 10, 1)).Position, (seam * CFrame.new(math.cos(a) * 17, 10 + math.sin(a) * 10, 2 + 4 * Ease.rand(i))).Position, 0.5, 1 - Ease.at(y, 0.12, 0.32), tick(t) + i * 3, 0.14)
				end
			end
			G.blow(d, c, mid + UP * 4, f.LookVector, y, 15, TONE, 8)
			G.rubble(d, mid + UP * 2, y, 20, 2, 26, 8, GLOW)
			if y < 0.12 then
				d:emit("dust", floor * CFrame.new(0, 2, AT + 4), Vector3.new(20, 3, 6), 3, 3)
			end
			d:light(mid + UP * 9, PALE, 80, 3.4 * (1 - Ease.at(y, 0, 0.5)))
		end
	end,
	stay = 8,
	-- the gate goes back down. It has made its point. The ground keeps some of the storm
	after = function(d: D, t: number, c: any, depth: any)
		local f = Steps.stage(c)
		local mid = Vector3.new(f.Position.X, S.ground(c, f.Position, 0).Y, f.Position.Z)
		local floor = CFrame.new(mid) * f.Rotation
		local long = if depth then depth.after else 8
		local on = Ease.at(t, 0.5, 1) * (1 - Ease.at(t, long - 1.4, long))
		if t > OVER - HIT and t < 2.8 then
			local up = 1 - Ease.inCubic(Ease.at(t, 1.8, 2.7))
			gate(d, floor * CFrame.new(0, 0, AT), up, 0, 0.3, t)
			d:emit("dust", floor * CFrame.new(0, 1, AT + 3), Vector3.new(26, 1, 5), 2, 1.2 * Ease.at(t, 1.9, 2.3))
		end
		S.cracks(d, mid + UP * 0.1, 15, if d.low then 8 else 14, 1, DARK, if math.sin(t * 9) > 0 then GLOW else STORM, on, 7)
		for i = 1, if d.low then 3 else 6 do
			local a = i / 6 * 6.283 + 0.5
			local out = Vector3.new(math.cos(a), 0, math.sin(a))
			local place = Steps.facing(mid + out * 9.4, mid + out * 20, f)
			grate(d, place * CFrame.Angles(math.rad(-7), 0, 0), 6, 4.4 + 1.6 * (i % 2), on, 0.3 + 0.3 * math.sin(t * 6 + i), on)
		end
		if Ease.rand(tick(t, 7) * 1.3) < 0.55 * on then
			local k = tick(t, 7)
			local a, b = k * 2.4, k * 3.9
			bolt(d, mid + Vector3.new(math.cos(a) * 9.4, 5, math.sin(a) * 9.4), mid + Vector3.new(math.cos(b) * 7, 0.2, math.sin(b) * 7), 0.3, on, tick(t), 0.18)
		end
		d:light(mid + UP * 4, STORM, 34, (1.4 + 0.5 * math.sin(t * 17)) * on)
	end,
	cues = {
		{ 0.05, "sound", "gatewarden.growl" }, { 0.3, "vignette", 0.5, "3A1E8A" }, { 0.7, "sound", "gatewarden.grind" }, { 0.74, "shake", 0.5 }, { 1.4, "sound", "gatewarden.bolt" }, { 1.5, "flash", 0.3, "B894FF" },
		{ "hit", "sound", "gatewarden.gate" }, { "hit", "impact", 0.06 }, { "hit", "stop", 0.08 }, { "hit", "shake", 1 }, { "hit", "split", 0.8 }, { "hit", "haze", 0.4 },
		{ SKY, "sound", "gatewarden.fist" }, { SKY, "shake", 1 }, { SKY, "flash", 0.4, "E6DAFF" }, { SKY, "split", 0.7 },
		{ SHUT, "sound", "gatewarden.roar" }, { SHUT, "impact", 0.07 }, { SHUT, "stop", 0.09 }, { SHUT, "shake", 1.2 }, { SHUT, "split", 0.9 }, { SHUT, "haze", 0.5 },
	},
}

-- ───── wild ─────
Gatewarden["gatewarden.wild1"] = {
	length = function(c: any): number
		return c.hit + 1
	end,
	draw = function(d: D, t: number, c: any)
		verdict(d, t, c, S.hit(c, 1).at + UP * 2, 1.25)
	end,
	cues = { { 0.05, "sound", "gatewarden.grind" }, { "hit", "sound", "gatewarden.bolt" }, { "hit", "shake", 0.6 }, { "hit", "split", 0.35 } },
}
Gatewarden["gatewarden.wild2"] = { length = lineEnd, draw = line, cues = { { 0.08, "sound", "gatewarden.grind" }, { "hit", "sound", "gatewarden.gate" }, { "hit", "shake", 0.8 } } }
Gatewarden["gatewarden.wild3"] = {
	length = function(c: any): number
		return c.hit + 1.6
	end,
	draw = function(d: D, t: number, c: any)
		local at = S.ground(c, S.hit(c, 1).at, 0).Position
		local r = c.attack.radius or 16
		local h = t - c.hit
		S.cracks(d, at + UP * 0.08, r, if d.low then 8 else 14, Ease.at(t, 0.1, c.hit), DARK, STORM, 1 - Ease.at(h, 1.1, 1.6), 4)
		if h >= 0 then
			for i = 1, if d.low then 5 else 9 do
				local a = i / 9 * 6.283
				local out = Vector3.new(math.cos(a), 0, math.sin(a))
				local place = Steps.facing(at + out * r * 0.8, at + out * r * 2, c.root)
				grate(d, place * CFrame.Angles(math.rad(-10), 0, 0), r * 0.5, 7, Ease.outCubic(Ease.at(h, 0, 0.12)) * (1 - Ease.at(h, 1.1, 1.5)), 1 - Ease.at(h, 0.2, 0.8), 1)
				if h < 0.4 then
					bolt(d, at + UP * 38 + out * 5, at + out * r * 0.6, 0.9, 1 - Ease.at(h, 0.15, 0.4), tick(t) + i, 0.1)
				end
			end
			G.blow(d, c, at + UP * 2, UP, h, r * 0.8, TONE, 4)
			G.rubble(d, at + UP, h, 18, 1.5, 22, 4, GLOW)
		end
	end,
	cues = { { 0.1, "sound", "gatewarden.grind" }, { "hit", "sound", "gatewarden.fist" }, { "hit", "shake", 0.9 }, { "hit", "split", 0.5 } },
}

return Gatewarden
