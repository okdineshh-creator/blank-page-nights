--!strict
-- Beelzebub does not grow, he hatches. Plates of black shell clap shut round the Kid from the feet up until it lies in a pupa as
-- high as a house. Three times its heart beats, and one sees it in the joints. Then the pupa splits down the middle, the halves
-- fall over to both sides, threads tear, and he stands in it with wet wings. Kit/Change draws what all devils share, this is
-- drawn on top of it.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Kit = require(ReplicatedStorage.Shared.Kit)
local Devil = require(ReplicatedStorage.Shared.Looks.Devil)
local Ease = Kit.Ease
local T = Kit.Change.Times
type D = Kit.Draw

local hex = Color3.fromHex
local ACID, MOSS, POOL = hex("A2DE34"), hex("5E9E22"), hex("22380F")
local BLACK, SHELL, PLATE, BONE = hex("0E1211"), hex("1D2824"), hex("2F4A41"), hex("D8CDB2")
local UP = Vector3.new(0, 1, 0)
local TAU, SIDE = 2 * math.pi, math.sqrt(3) / 2
local BILE: { Color3 } = { hex("B4E644"), hex("5E9E22"), hex("1A3212") }
local MURK: { Color3 } = { hex("6E9A34"), hex("33521C"), hex("0F1A0C") }
local SMOKE: { Color3 } = { hex("1C2A18"), hex("0E1510"), hex("060907") }
local THREAD, MIDDLE = { 0.9, 0.5, 0.4, 0.8 }, { 0, 1, 1, 0 }

local function fly(d: D, p: Vector3, q: Vector3, size: number, lit: boolean)
	local cf = if (q - p).Magnitude > 1e-3 then CFrame.lookAt(p, q) else CFrame.new(p)
	d:box(cf, Vector3.new(size * 0.62, size * 0.5, size * 1.35), BLACK, 1, "smooth")
	if lit then
		d:box(cf * CFrame.new(0, size * 0.08, size * 0.52), Vector3.new(size * 0.56, size * 0.46, size * 0.6), ACID, 1)
	end
end

local function shock(d: D, cf: CFrame, x: number, r0: number, r1: number, wide: number)
	if x > 0 and x < 1 then
		local r = Ease.lerp(r0, r1, Ease.outQuint(x))
		Devil.comb6(d, cf, r, math.max(0.08, wide * 0.16 * (1 - x)), 0.12, ACID, (1 - x) ^ 0.7)
		Devil.comb6(d, cf * CFrame.new(0, -0.04, 0), math.max(0.2, r - wide * 0.6 * (1 - x)), wide * (1 - x), 0.06, MOSS, 0.4 * (1 - x))
	end
end

-- the rings of the pupa from the feet up: { height of its middle, how wide, how high }, the Adult is 1
local RINGS = { { 0.07, 0.17, 0.15 }, { 0.2, 0.26, 0.15 }, { 0.34, 0.32, 0.16 }, { 0.49, 0.335, 0.16 }, { 0.64, 0.3, 0.16 }, { 0.78, 0.23, 0.15 }, { 0.9, 0.13, 0.14 } }
-- how far each ring leans, so that one lies over the other like the back of a beetle
local LEAN = {}
for j, ring in RINGS do
	local low, high = RINGS[math.max(1, j - 1)], RINGS[math.min(#RINGS, j + 1)]
	LEAN[j] = -math.atan((high[2] - low[2]) / (high[1] - low[1])) - 0.12
end

-- plate k (0 to 5) of ring j, as it sits in the pupa. The seam is in front and behind
local function seat(j: number, k: number, size: number): CFrame
	local ring = RINGS[j]
	return CFrame.Angles(0, (k + 0.5) / 6 * TAU, 0) * CFrame.new(0, ring[1] * size, -ring[2] * SIDE * size) * CFrame.Angles(LEAN[j], 0, 0)
end

local function plate(d: D, cf: CFrame, j: number, k: number, size: number, glow: number, low: boolean)
	local ring = RINGS[j]
	local wide, high, thick = ring[2] * 1.07 * size, ring[3] * 1.12 * size, 0.034 * size
	d:box(cf, Vector3.new(wide, high, thick), if (j + k) % 2 == 0 then SHELL else PLATE, 1, "smooth")
	if low then
		return
	end
	-- wet inside
	d:box(cf * CFrame.new(0, 0, thick * 0.6), Vector3.new(wide * 0.92, high * 0.86, thick * 0.4), POOL:Lerp(ACID, glow), 1)
	if j > 1 and j < 7 and k % 3 ~= 1 then
		d:box(cf * CFrame.new((if k < 3 then 1 else -1) * wide * 0.16, 0, -thick * 0.5), Vector3.new(wide * 0.1, high * 0.96, thick * 0.5), BONE, 1, "smooth")
	end
end

local BEATS = { 0.82, 0.97, 1.11 }

local Own = {}

function Own.change(d: D, t: number, c: any)
	local tall: number = c.tall
	local ground: CFrame = c.root
	local floor = ground * CFrame.new(0, 0.16, 0)
	local heart = ground.Position + UP * tall * 0.45
	local out = t - T.burst
	if out < 0 then
		local beat = 0
		for _, when in BEATS do
			beat = math.max(beat, Ease.bump(Ease.at(t, when, when + 0.13)))
			shock(d, floor * CFrame.new(0, 0.1, 0), Ease.at(t, when, when + 0.34), tall * 0.3, tall * 0.95, tall * 0.1)
		end
		local grown = Ease.lerp(0.58, 1.02, Ease.smooth(Ease.at(t, 0.2, 1.05)))
		local size = tall * grown * (1 + 0.045 * beat) * (1 - 0.07 * Ease.inCubic(Ease.at(t, T.burst - 0.07, T.burst)))
		local shiver = Ease.at(t, 0.75, T.burst)
		local base = ground * CFrame.new(math.sin(t * 91) * 0.012 * tall * shiver, 0, 0) * CFrame.Angles(math.sin(t * 57) * 0.02 * shiver, 0, math.sin(t * 73) * 0.03 * shiver)
		for j = 1, #RINGS do
			for k = 0, 5 do
				local begins = 0.14 + 0.092 * (j - 1) + 0.018 * ((k * 2) % 5)
				local x = Ease.at(t, begins, begins + 0.2)
				if x > 0 then
					local far = 1 - Ease.back(x)
					local s = c.seed + j * 7 + k
					local rest = seat(j, k, size)
					local cf = base * rest * CFrame.new((Ease.rand(s) - 0.5) * tall * far, tall * (0.5 * Ease.rand(s + 1) - 0.1) * far, -tall * 1.05 * far) * CFrame.Angles(far * 3.4 * (Ease.rand(s + 2) - 0.3), far * 2.2, far * 2.6 * (Ease.rand(s + 3) - 0.5))
					plate(d, cf, j, k, size * (0.4 + 0.6 * math.min(1, x * 2)), 0.6 * beat, c.low)
				end
			end
			-- light in the joint, as soon as it is shut
			local lit = Ease.at(t, 0.14 + 0.092 * (j - 1) + 0.24, 0.14 + 0.092 * (j - 1) + 0.4)
			if lit > 0 and j < #RINGS then
				local ring, over = RINGS[j], RINGS[j + 1]
				local at = base * CFrame.new(0, (ring[1] + ring[3] * 0.5) * size, 0)
				Devil.comb(d, at, math.max(ring[2], over[2]) * 0.985 * size * (0.9 + 0.1 * lit), 0.014 * tall * (1 + 0.8 * beat), MOSS:Lerp(ACID, 0.15 + 0.75 * beat), lit)
			end
		end
		-- they come to it from everywhere
		local come = Ease.at(t, 0.05, 1.05)
		for i = 1, if c.low then 14 else 46 do
			local a, b = Ease.rand(i * 3), Ease.rand(i * 7)
			local x = (come * 1.6 + a) % 1
			if come > 0 and come < 1 then
				local turn = i * 2.4 + 5 * x
				local r = tall * Ease.lerp(1.5, 0.3, x)
				local p = heart + Vector3.new(math.cos(turn) * r, tall * (b - 0.45) * (1.1 - 0.5 * x), math.sin(turn) * r)
				local q = heart + Vector3.new(math.cos(turn + 0.12) * r * 0.97, tall * (b - 0.45) * (1.08 - 0.5 * x), math.sin(turn + 0.12) * r * 0.97)
				fly(d, p, q, tall * 0.036 * Ease.bump(0.06 + 0.88 * x), i % 3 == 0)
			end
		end
		d:light(heart, ACID, tall * 2.2, 0.4 + 0.9 * beat)
		d:emit("mist", CFrame.new(floor.Position + UP * 0.5), Vector3.new(tall * 1.2, 0.4, tall * 1.2), tall * 0.14, 1.4 * Ease.at(t, 0.3, 1), MURK)
		return
	end

	-- it splits, and the halves go over
	local size = tall * 1.02
	local sink = Ease.inCubic(Ease.at(out, 1.5, 2.1))
	if sink < 1 then
		local x = Ease.at(out, 0.02, 0.5)
		local jump = if x >= 1 then 0.09 * math.exp(-7 * (out - 0.5)) * math.abs(math.sin((out - 0.5) * 20)) else 0
		local angle = math.rad(94) * (x ^ 2.1 - jump)
		for side = -1, 1, 2 do
			local hinge = ground * CFrame.new(side * size * 0.2, 0.1 - size * 0.34 * sink, 0) * CFrame.Angles(0, 0, -side * angle) * CFrame.new(-side * size * 0.2, 0, 0)
			for j = 1, #RINGS do
				for k = (if side < 0 then 0 else 3), (if side < 0 then 2 else 5) do
					-- the uppermost rings break off and fly
					local loose = if j > 5 then out * (1.4 + 0.9 * Ease.rand(j * 7 + k)) else 0
					local cf = hinge * seat(j, k, size)
					if loose > 0 then
						if out > 0.9 then
							continue
						end
						cf = CFrame.new(cf.Position + (ground:VectorToWorldSpace(Vector3.new(side * 0.5, 1.2, -0.3)) * loose - UP * 2.3 * out * out) * tall) * cf.Rotation * CFrame.Angles(out * 7, out * 5 * side, out * 4)
					end
					plate(d, cf, j, k, size * (if j > 5 then 1 - Ease.at(out, 0.6, 0.9) else 1), 0.75 * (1 - Ease.at(out, 0.2, 1.4)), c.low)
				end
			end
			-- threads between the shell and him, until they tear
			local pull = Ease.at(out, 0, 0.44)
			if pull < 1 and not c.low then
				for i = 1, 5 do
					local a = (hinge * CFrame.new(side * size * 0.24, size * (0.16 + 0.13 * i), (i % 2 - 0.5) * size * 0.3)).Position
					local b = (ground * CFrame.new(side * tall * 0.08, tall * (0.22 + 0.11 * i), -tall * 0.04)).Position
					local sag = UP * -tall * 0.1 * pull
					local thin = tall * 0.022 * (1 - pull)
					d:lick(a, a:Lerp(b, 0.33) + sag, a:Lerp(b, 0.66) + sag, b, thin * 1.6, thin, BILE, THREAD, 1 - pull * pull, "soft")
				end
			end
			local h = out - 0.5
			if h > 0 and h < 0.12 then
				d:emit("dust", (ground * CFrame.new(side * size * 0.7, 0.3, 0)).Position, Vector3.new(size * 0.8, 0.4, size * 0.6), tall * 0.16, 1.8)
				d:emit("spray", (ground * CFrame.new(side * size * 0.6, 0.6, 0)).Position, Vector3.new(size * 0.7, 0.4, size * 0.4), tall * 0.1, 1.6, BILE)
			end
		end
	end
	-- he is wet, it runs off his wings
	local wet = 1 - Ease.at(out, 0.9, 1.6)
	if wet > 0 then
		d:emit("spray", ground * CFrame.new(0, tall * 0.62, tall * 0.1), Vector3.new(tall * 1.1, tall * 0.2, tall * 0.2), tall * 0.05, 1.7 * wet, BILE)
	end
	-- what was in there with him
	local fan = Ease.outCubic(Ease.at(out, 0, 0.9))
	local left = 1 - Ease.at(out, 0.7, 1.15)
	if left > 0 then
		for i = 1, if c.low then 20 else 64 do
			local a, b, e = Ease.rand(i * 3), Ease.rand(i * 7), Ease.rand(i * 11)
			local function at(x: number): Vector3
				local turn = i * 2.4 + x * (3 + 3 * a) * (if i % 4 == 0 then -1 else 1)
				local r = tall * Ease.lerp(0.12, 0.7 + 0.7 * e, x)
				return heart + Vector3.new(math.cos(turn) * r, tall * ((b - 0.4) * x * 1.1 + 0.05), math.sin(turn) * r)
			end
			fly(d, at(fan), at(fan + 0.02), tall * 0.05 * (0.6 + 0.7 * a) * left, i % 3 == 0)
		end
		for i = 1, if c.low then 2 else 5 do
			local function at(x: number): Vector3
				local turn = i * 1.257 + x * 1.7 + fan * 2.6
				local r = tall * Ease.lerp(0.2, 1.05, fan)
				return heart + Vector3.new(math.cos(turn) * r, tall * (0.3 * x - 0.1), math.sin(turn) * r)
			end
			d:lick(at(0), at(0.33) * 1.0, at(0.66), at(1), tall * 0.26, tall * 0.4, SMOKE, MIDDLE, left, "dark")
		end
	end
	-- pieces of shell and cells out of the comb
	local n = if c.low then 8 else 20
	for i = 1, n do
		local r1, r2, r3 = Ease.rand(c.seed + i * 3.3), Ease.rand(c.seed + i * 5.9), Ease.rand(c.seed + i * 8.7)
		local life = 0.9 + 0.6 * r1
		if out < life then
			local turn = (i + r1) / n * TAU
			local p = heart + Vector3.new(math.cos(turn), 0, math.sin(turn)) * tall * (1.2 + 1.4 * r2) * out * (1 - 0.3 * out / life) + UP * (tall * (0.8 + 1.3 * r3) * out - 24 * out * out)
			p = Vector3.new(p.X, math.max(p.Y, floor.Position.Y + 0.3), p.Z)
			local big = tall * (0.03 + 0.04 * r3) * (1 - (out / life) ^ 3)
			local cf = CFrame.new(p) * CFrame.Angles(out * 8 * r1 + i, out * 7 * r2, i)
			Devil.comb(d, cf, big, big * 0.7, BLACK, 1, "smooth")
			Devil.comb(d, cf, big * 0.64, big * 0.8, if i % 2 == 0 then ACID else MOSS, 1)
		end
	end
	for i = 0, 2 do
		shock(d, floor * CFrame.new(0, 0.2 + 0.4 * i, 0) * CFrame.Angles(0, i * math.pi / 6, 0), Ease.at(out, 0.05 * i, 0.55 + 0.05 * i), tall * 0.4, tall * (1.9 - 0.3 * i), tall * 0.24)
	end
	d:light(heart, ACID, tall * 2.6, 1.2 * (1 - Ease.at(out, 0, 1.2)))
end

-- they take him apart and carry him away, until there is only a Kid left
function Own.back(d: D, t: number, c: any)
	local tall: number = c.tall
	local heart: Vector3 = c.root.Position + UP * tall * 0.44
	local on = Ease.at(t, 0, 0.12)
	local tight = Ease.inCubic(Ease.at(t, 0.16, T.pop))
	local fan = Ease.outCubic(Ease.at(t, T.pop, T.back))
	local left = 1 - Ease.at(t, T.back - 0.22, T.back)
	local r = tall * (Ease.lerp(0.5, 0.1, tight) + 0.75 * fan)
	for i = 1, if c.low then 24 else 88 do
		local a, b = Ease.rand(i * 3), Ease.rand(i * 7)
		local high = b * 2 - 1
		local ring = math.sqrt(1 - high * high)
		local function at(q: number): Vector3
			local turn = i * 2.4 + q * (9 + 6 * a) * (if i % 5 == 0 then -1 else 1)
			local far = r * (0.75 + 0.35 * a)
			return heart + Vector3.new(math.cos(turn) * ring * far, high * far * Ease.lerp(1.15, 0.9, tight), math.sin(turn) * ring * far)
		end
		fly(d, at(t), at(t + 0.03), tall * 0.05 * (0.6 + 0.7 * a) * on * left, i % 3 == 0)
	end
	if t < T.pop then
		for i = 1, if c.low then 3 else 7 do
			local function at(x: number): Vector3
				local turn = i * 0.9 + t * 10 + x * 1.8
				return heart + Vector3.new(math.cos(turn) * r * 0.9, r * (1.7 * (i / 7) - 0.85 + 0.4 * x), math.sin(turn) * r * 0.9)
			end
			d:lick(at(0), at(0.33), at(0.66), at(1), r * 0.5, r * 0.9, SMOKE, MIDDLE, on, "dark")
			d:lick(at(0), at(0.33), at(0.66), at(1), r * 0.03, r * 0.09, BILE, MIDDLE, 0.7 * on, "soft")
		end
		d:light(heart, ACID, tall * 1.6, 0.8)
	else
		local x = Ease.at(t, T.pop, T.back)
		shock(d, CFrame.new(heart) * c.root.Rotation * CFrame.Angles(0.3, x, 0), x, tall * 0.1, tall * 0.55, tall * 0.1)
		if x < 0.12 then
			d:emit("burst", heart, tall * 0.08, tall * 0.08, 0.8, BILE)
		end
	end
end

return Own
