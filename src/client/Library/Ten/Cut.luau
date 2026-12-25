--!strict
-- Strikethrough, the sword: the moon behind its back is cut in two, swords stand in the floor and chase one another round it.
-- Red: the line through its eyes, and the cuts.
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
local BLACK, COAL, GREY = Common.BLACK, Common.COAL, Common.GREY
local STROKE = { 1, 1 }

-- a sword. cf = where its guard is, the blade points along -y
local function sword(d: Draw, cf: CFrame, long: number, look: Look)
	if long < 0.2 then
		return
	end
	d:box(cf * CF(0, -long * 0.43, 0), V3(long * 0.095, long * 0.86, long * 0.03), look.color)
	d:box(cf * CF(0, -long * 0.37, 0), V3(long * 0.026, long * 0.7, long * 0.045), COAL, 1, "smooth")
	d:cone(cf * CF(0, -long * 0.855, 0) * ANG(pi, 0, 0), long * 0.05, long * 0.17, look.color)
	d:box(cf, V3(long * 0.34, long * 0.05, long * 0.08), GREY, 1, "smooth")
	d:box(cf * CF(0, long * 0.12, 0), V3(long * 0.05, long * 0.22, long * 0.05), BLACK, 1, "smooth")
	if not d.low then
		d:ball(cf * CF(0, long * 0.25, 0), long * 0.09, look.color)
	end
end

-- a cut through the air from a to b. x: 0 it starts, 0.3 it is there, 1 it is gone
local function cut(d: Draw, a: Vector3, b: Vector3, x: number, wide: number, look: Look)
	if x <= 0 or x >= 1 then
		return
	end
	local go, alpha = Ease.outCubic(at(x, 0, 0.3)), 1 - at(x, 0.35, 1) ^ 2
	local to, mid = a:Lerp(b, go), a:Lerp(b, go * 0.5)
	local red = Bits.run(look.red or look.color)
	-- thick in the middle and nothing at both ends
	d:lick(mid, mid:Lerp(a, 0.33), mid:Lerp(a, 0.67), a, wide, 0.02, red, STROKE, alpha, "hard")
	d:lick(mid, mid:Lerp(to, 0.33), mid:Lerp(to, 0.67), to, wide, 0.02, red, STROKE, alpha, "hard")
end

local Cut: Own = {
	hand = { n = 4, wide = 1.3, long = 3.8, claw = 5.2, high = 2.2, gap = 2.1 },
	heard = { { at = 1.7, word = "draw" }, { at = 2.45, word = "line" } },
	-- narrow, and struck through
	eye = function(d: Draw, cf: CFrame, w: number, lid: number, look: Look, side: number, alpha: number)
		d:ball(cf * ANG(0, 0, side * 0.26), V3(1.05, 0.34 * lid, 0.2) * w, look.color, alpha)
		d:box(cf * CF(0, 0, -0.12 * w) * ANG(0, 0, 0.09), V3(1.56, 0.085 * lid, 0.12) * w, look.red or BLACK, alpha)
	end,
	stare = function(d: Draw, mid: CFrame, open: number, x: number, y: number, found: number, beat: number, _clock: number, look: Look)
		d:ball(mid, V3(5.5, 3.1 * open, 0.9), look.color:Lerp(BLACK, 0.6), 1)
		d:ball(mid * CF(x * 0.3, y * 0.3, -0.08), V3(5, 2.7 * open, 0.86), look.color:Lerp(BLACK, 0.34), 1)
		d:ball(mid * CF(x, y, -0.16), V3(2.7, 2.7 * open, 0.8), look.color:Lerp(BLACK, 0.84), 1)
		d:ball(mid * CF(x, y, -0.34), V3(lerp(1.1, 0.34, found) + 0.3 * beat, 2.2 * open, 0.8), look.color, 1)
		-- a heavy lid, straight as a ruler
		d:box(mid * CF(0, 1.9 * open + 0.1, -0.5) * ANG(0, 0, 0.14), V3(6.4, 1.9, 0.9), BLACK, 1, "smooth")
		d:box(mid * CF(0, -2 * open - 0.1, -0.5), V3(6.4, 1.6, 0.9), BLACK, 1, "smooth")
		-- the moment it sees you it is struck through, and with every heartbeat the line gets wider
		local go = Ease.outCubic(at(found, 0.2, 0.8))
		if go > 0 and open > 0.5 then
			local long = 8.8 * go
			local line = mid * CF(4.4 - long / 2, 0.05, -1.05) * ANG(0, 0, 0.09)
			d:box(line * CF(0, 0, 0.05), V3(long + 0.3, 0.62 + 0.4 * beat, 0.1), BLACK, 1, "smooth")
			d:box(line, V3(long, 0.3 + 0.36 * beat, 0.1), look.red or look.color)
		end
	end,
	thorn = function(d: Draw, foot: Vector3, way: Vector3, long: number, look: Look, i: number, _clock: number)
		local own = long * 1.05
		sword(d, CF(foot + V3(0, own * 0.66, 0)) * ANG(0.3 * sin(i * 2.9), 0.5 * sin(i * 5.1), -way.X * 0.42 + 0.24 * sin(i * 4.3)), own, look)
	end,
	sun = function(d: Draw, c: Vector3, r: number, clock: number, x: number, look: Look)
		glow(d, c + V3(0, 0, 3), r * 1.8, look.haze, x)
		-- a fan of swords, points outwards
		local n = if d.low then 5 else 11
		for i = 1, n do
			local a = lerp(-2.05, 2.05, (i - 1) / (n - 1))
			local far = r * (1.02 + 0.05 * sin(clock * 1.3 + i * 1.7)) * Ease.back(at(x, 0.05 * i, 0.4 + 0.05 * i))
			sword(d, CF(rim(c, a, far, 1.5)) * ANG(0, 0, pi - a), r * (if i % 2 == 0 then 0.62 else 0.86) * x, look)
		end
		-- the moon. One stroke has gone through it and the halves slide apart
		local a = 0.98
		local slide = r * (0.1 + 0.025 * sin(clock * 1.1)) * x
		for side = -1, 1, 2 do
			local way = a + side * pi / 2
			local half = rim(rim(c, way, slide * 0.55, 0.7), a, side * slide, 0)
			d:disc(face(half) * ANG(0, -way, 0), r, look.color:Lerp(look.deep, 0.12), x, 180)
			d:disc(face(half + V3(0, 0, -0.12)) * ANG(0, -way, 0), r * 0.9, look.color:Lerp(look.deep, 0.42), x, 180)
		end
		-- the stroke itself flares up again and again
		local own = clock * 0.62 % 1
		cut(d, rim(c, a, r * 2.1, 0.1), rim(c, a, -r * 2.1, 0.1), if own < 0.6 then 0.32 + own * 0.2 else 0.32 + 0.12 * sin(clock * 30), r * 0.085 * x, look)
	end,
	-- a ring of swords that chase one another, and cuts out of nowhere
	air = function(d: Draw, o: Place, look: Look)
		local on = Ease.back(at(o.s, 0, 0.6))
		local n = if d.low then 3 else 7
		for i = 1, n do
			local a = i / n * 2 * pi + o.clock * 0.55
			local back = 0.5 + 0.5 * cos(a)
			local ring: CFrame = CF(0, o.y + o.top * 0.42, 0) * ANG(0.24, 0, -0.2)
			local spot = ring * CF(out(a, o.r * 1.72 * on, 0.3 * sin(o.clock * 1.2 + i * 2)))
			-- it flies along the ring, its edge down
			sword(d, spot * ANG(0, a, 0) * ANG(0, 0, -pi / 2), lerp(1.5, 3.3, back) * math.min(1, on), look)
		end
		local cuts = if o.calm then 1 elseif d.low then 2 else 4
		for k = 1, cuts do
			local own = o.clock * 0.7 + k / cuts
			local i, f = floor(own), own % 1
			local s = k * 7.1 + i * 3.3
			local p = V3((rand(s) - 0.5) * o.r * 2.8, o.y + o.top * (0.25 + 0.8 * rand(s + 1)), 1 + 3 * rand(s + 2))
			local a = (rand(s + 3) - 0.5) * 2.4
			local way = V3(cos(a), sin(a), 0) * o.r * (1.1 + rand(s + 4)) * (if rand(s + 5) < 0.5 then -1 else 1)
			cut(d, p - way, p + way, f / 0.42, 0.34, look)
		end
		Common.flames(d, o, if d.low then 4 else 8)
		Common.fog(d, o, look, 1)
	end,
}

return Cut
