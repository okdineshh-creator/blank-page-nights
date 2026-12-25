--!strict
-- Halfpast, time: a dial as big as a house that has broken, wheels that turn in jerks, and it is half past everywhere.
-- Red: the second hand. It wants to go on and cannot.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Kit = require(ReplicatedStorage.Shared.Kit)
local Library = script.Parent.Parent
local Bits = require(Library.Bits)
local Ranks = require(Library.Ranks)
local Common = require(script.Parent.Common)

local Ease = Kit.Ease
type Draw = Kit.Draw
type Look = Ranks.Look
type Own = Common.Own
type Place = Common.Place

local V3, CF, ANG = Vector3.new, CFrame.new, CFrame.Angles
local sin, cos, pi, floor, rand = math.sin, math.cos, math.pi, math.floor, Ease.rand
local at, lerp, glow = Ease.at, Ease.lerp, Bits.glow
local face, rim, out = Common.face, Common.rim, Common.out
local BLACK, COAL, STONE, GREY = Common.BLACK, Common.COAL, Common.STONE, Common.GREY
local HOUR, MINUTE = 0.785, pi -- half past ten, seen from the front

-- time in jerks: it stands still, then it jumps and swings a little
local function jerk(clock: number, per: number): number
	local k = floor(clock * per)
	return k + Ease.back(at(clock * per - k, 0, 0.3))
end
-- one try of the second hand: forward, and it falls back
local function try(clock: number): number
	return sin(pi * at(clock % 1, 0, 0.42)) + 0.12 * sin(clock * 40) * at(clock % 1, 0, 0.1) * (1 - at(clock % 1, 0.1, 0.5))
end
-- a hand of the clock in the plane of cf, which looks to -z. a = its angle from the top
local function needle(d: Draw, cf: CFrame, a: number, long: number, wide: number, color: Color3, mat: string?)
	local own = cf * ANG(0, 0, -a)
	d:box(own * CF(0, long * 0.42, 0), V3(wide, long * 1.16, wide * 0.6), color, 1, mat)
	d:box(own * CF(0, long * 0.7, 0) * ANG(0, 0, pi / 4), V3(wide * 2.3, wide * 2.3, wide * 0.6), color, 1, mat)
end
-- a cogwheel, flat in cf like a ring
local function wheel(d: Draw, cf: CFrame, r: number, teeth: number, tone: Color3, edge: Color3)
	if r < 0.1 then
		return
	end
	d:ring(cf, r, r * 0.3, tone, 1)
	d:ring(cf * CF(0, 0.05 * r, 0), r * 0.98, r * 0.09, edge, 1)
	d:ring(cf, r * 0.3, r * 0.16, tone, 1)
	for i = 1, teeth do
		d:box(cf * ANG(0, i / teeth * 2 * pi, 0) * CF(0, 0, -r * 1.08), V3(r * 0.24, r * 0.16, r * 0.26), tone, 1)
	end
	if not d.low then
		for i = 0, 1 do
			d:box(cf * ANG(0, i * pi / 2, 0), V3(r * 0.13, r * 0.1, r * 1.5), tone, 1)
		end
	end
end

-- The rim in three pieces, two of them have broken off: the angle of its middle, how many degrees, how far it has gone
local PIECES = { { 0.35, 232, 0 }, { 2.75, 64, 0.14 }, { 4.05, 50, 0.26 } }

local Clock: Own = {
	hand = { n = 4, wide = 1.2, long = 4.6, claw = 4, high = 2.7, gap = 2.1 },
	heard = { { at = 1.74, word = "tick" }, { at = 2.1, word = "tock" }, { at = 2.45, word = "stop" } },
	-- no eye: a small dial, and it is half past on every one of them
	eye = function(d: Draw, cf: CFrame, w: number, lid: number, look: Look, _side: number, alpha: number)
		d:ball(cf, V3(0.92, 0.92 * lid, 0.2) * w, look.color, alpha)
		d:box(cf * CF(0, -0.19 * w * lid, -0.1 * w), V3(0.09, 0.42 * lid, 0.14) * w, BLACK, alpha, "smooth")
		d:box(cf * CF(0.11 * w, 0.11 * w * lid, -0.1 * w) * ANG(0, 0, -HOUR), V3(0.09, 0.32 * lid, 0.14) * w, BLACK, alpha, "smooth")
	end,
	stare = function(d: Draw, mid: CFrame, open: number, x: number, y: number, found: number, beat: number, clock: number, look: Look)
		d:ball(mid, V3(5.4, 3.7 * open, 0.9), look.color:Lerp(BLACK, 0.66), 1)
		d:ball(mid * CF(x * 0.3, y * 0.3, -0.08), V3(4.9, 3.3 * open, 0.86), look.color:Lerp(BLACK, 0.42), 1)
		local iris = mid * CF(x, y, -0.52)
		d:ball(iris * CF(0, 0, 0.04), V3(3.36, 3.36 * open, 0.3), BLACK, 1, "smooth")
		d:ball(iris, V3(3.1, 3.1 * open, 0.3), look.color, 1)
		for i = 1, 12 do
			local a = i * pi / 6
			d:box(iris * CF(sin(a) * 1.24, cos(a) * 1.24 * open, -0.16) * ANG(0, 0, -a), V3(if i % 3 == 0 then 0.16 else 0.08, 0.28 * open, 0.12), BLACK, 1, "smooth")
		end
		if open > 0.6 then
			-- its hands race round until it has found you. Then it is half past
			local race = (1 - found) * clock
			needle(d, iris * CF(0, 0, -0.22), HOUR - race * 3, 0.7, 0.15, BLACK, "smooth")
			needle(d, iris * CF(0, 0, -0.26), MINUTE - race * 17, 1.05, 0.12, BLACK, "smooth")
			needle(d, iris * CF(0, 0, -0.32), -0.5 - 0.105 * try(clock) - 0.3 * beat, 1.2, 0.07, look.red or look.color)
			d:ball(iris * CF(0, 0, -0.3), 0.38 + 0.3 * beat, BLACK, 1, "smooth")
		end
	end,
	-- the hands of a clock have fallen and stand in the floor
	thorn = function(d: Draw, foot: Vector3, way: Vector3, long: number, look: Look, i: number, clock: number)
		local lean = CF(foot) * ANG(0.22 * sin(i * 2.7), 0, -way.X * 0.5 + 0.2 * sin(i * 4.1) + 0.012 * sin(clock * 31) * (1 - at(clock % 1, 0, 0.3)))
		local w = long * 0.075
		d:box(lean * CF(0, long * 0.5, 0), V3(w, long, w * 0.7), COAL, 1, "metal")
		d:box(lean * CF(0, long * 0.5, 0), V3(w * 0.3, long * 0.98, w * 0.9), look.color)
		d:box(lean * CF(0, long * 0.42, 0) * ANG(0, 0, pi / 4), V3(w * 2.6, w * 2.6, w * 0.8), COAL, 1, "metal")
		d:box(lean * CF(0, long * 0.42, 0) * ANG(0, 0, pi / 4), V3(w * 1.5, w * 1.5, w), look.color)
		d:ring(lean * CF(0, long * 1.05, 0) * ANG(pi / 2, 0, 0), w * 1.7, w * 0.8, if i % 2 == 0 then look.color else GREY, 1)
	end,
	sun = function(d: Draw, c: Vector3, r: number, clock: number, x: number, look: Look)
		glow(d, c + V3(0, 0, 3), r * 1.8, look.haze, x)
		-- two wheels behind it still turn, in jerks
		wheel(d, face(rim(c, 1.02, r * 1.22, 2.2)) * ANG(0, jerk(clock, 1) * pi / 7, 0), r * 0.44 * x, if d.low then 7 else 14, GREY, look.color)
		wheel(d, face(rim(c, -1.2, r * 1.25, 2.6)) * ANG(0, -jerk(clock, 1) * pi / 5, 0), r * 0.32 * x, if d.low then 5 else 10, GREY, look.color)
		d:disc(face(c + V3(0, 0, 1)), r * 1.01, look.deep:Lerp(BLACK, 0.35), x)
		for k, piece in PIECES do
			local a, arc = piece[1], piece[2]
			local gone = r * piece[3] * x
			local cf = face(rim(c, a, gone * (1 + 0.14 * sin(clock * 0.7 + k * 2)), 0.6 - 0.12 * k)) * ANG(0, -a - 1.1 * piece[3], 0)
			d:ring(cf, r, r * 0.085, look.color, x, arc)
			d:ring(cf, r * 0.76, r * 0.022, GREY, x, arc)
			local n = floor(arc / 30)
			for m = 0, n - 1 do
				local big = (m + k) % 3 == 0
				d:box(cf * ANG(0, (m - (n - 1) / 2) * pi / 6, 0) * CF(0, -0.05, -r * 0.84), V3(r * (if big then 0.06 else 0.03), 0.16, r * 0.12), look.color, x)
			end
		end
		-- the cracks run from the middle to where the pieces are missing
		d:zap(c + V3(0, 0, 0.4), rim(c, 2.2, r * 0.95, 0.4), r * 0.02, look.flame, 0.9 * x, 4, 0.16)
		d:zap(c + V3(0, 0, 0.4), rim(c, 3.62, r * 0.95, 0.4), r * 0.02, look.flame, 0.9 * x, 9, 0.16)
		d:zap(c + V3(0, 0, 0.4), rim(c, 4.55, r * 0.95, 0.4), r * 0.014, look.color, 0.9 * x, 2, 0.16)
		local flat = CF(c + V3(0, 0, 0.1))
		needle(d, flat, HOUR, r * 0.66 * x, r * 0.06, look.color)
		needle(d, flat, MINUTE, r * 0.8 * x, r * 0.045, look.color)
		needle(d, flat * CF(0, 0, -0.2), -0.52 - 0.105 * try(clock), r * 0.98 * x, r * 0.022, look.red or look.color)
	end,
	-- a dial lies on the floor and its hands sweep round in jerks. Wheels fly in a ring and stop with every beat
	air = function(d: Draw, o: Place, look: Look)
		local on = Ease.back(at(o.s, 0, 0.6))
		local floor3 = CF(0, o.y + 0.14, 0)
		d:ring(floor3, o.r * 2.05 * on, 0.26, look.color, 0.9)
		d:ring(floor3, o.r * 1.62 * on, 0.09, GREY, 1)
		for i = 1, 12 do
			d:box(floor3 * ANG(0, i * pi / 6, 0) * CF(0, 0.03, -o.r * 1.84 * on), V3(if i % 3 == 0 then 0.36 else 0.18, 0.08, if i % 3 == 0 then 1.3 else 0.7), look.color, on)
		end
		if o.clock % 1 < 0.25 then
			d:ring(floor3, o.r * (1.62 + 1.7 * (o.clock % 1)), 0.1, look.hot, 0.7 * (1 - (o.clock % 1) * 4))
		end
		local n = if d.low then 4 else 9
		for i = 1, n do
			local a = i / n * 2 * pi + jerk(o.clock, 1) * 0.3
			local back = 0.5 + 0.5 * cos(a)
			local high = o.y + o.top * (0.2 + 0.75 * rand(i * 5.9)) + 0.2 * sin(o.clock * 0.9 + i * 2)
			local size = lerp(0.34, 1.15, back) * (0.6 + 0.6 * rand(i * 3.1)) * math.min(1, on)
			wheel(d, CF(out(a, o.r * (1.5 + 0.45 * rand(i * 2.7)) * on, high)) * ANG(pi / 2 + 0.6 * sin(i * 2.1), 0, 0.7 * cos(i * 3.3)) * ANG(0, jerk(o.clock, 1) * (if i % 2 == 0 then 0.8 else -0.8), 0), size, if d.low then 5 else 8, if i % 3 == 0 then STONE else GREY, look.color)
		end
		Common.flames(d, o, if d.low then 3 else 7)
		Common.fog(d, o, look, 0.8)
	end,
}

return Clock
