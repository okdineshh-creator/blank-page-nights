--!strict
-- Rimejaw, ice: two jaws of ice stand open around it and snap shut, frost shards and a blizzard. No red at all.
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
local ICE, SHADE = { Common.PALE[4], Common.PALE[2], Common.PALE[3] }, { STONE, GREY, GREY }
local FULL, WIND = { 1, 1, 1 }, { 0, 1, 0 }

-- a splinter of ice from a to its point b: one side in the light, one in the shade
local function shard(d: Draw, a: Vector3, b: Vector3, wide: number, alpha: number)
	local gap = b - a
	if gap.Magnitude < 0.08 or wide < 0.03 then
		return
	end
	local side = gap.Unit:Cross(d.eye.LookVector)
	side = if side.Magnitude < 0.05 then d.eye.RightVector else side.Unit
	local near = d.eye.LookVector * -0.05
	d:lick(a, a + gap * 0.33, a + gap * 0.67, b, wide, 0.02, ICE, FULL, alpha, "ink")
	local foot = a + side * wide * 0.22 + near
	d:lick(foot, foot:Lerp(b, 0.33), foot:Lerp(b, 0.67), b + near, wide * 0.4, 0.02, SHADE, FULL, alpha, "ink")
end
-- Slowly open, then shut in a tenth of a second. 1 = wide open
local function jaw(clock: number): number
	local x = clock * 0.42 % 1
	return if x < 0.86 then Ease.smooth(at(x, 0.08, 0.8)) else 1 - Ease.inQuad(at(x, 0.86, 0.9))
end

local Ice: Own = {
	hand = { n = 4, wide = 1.5, long = 3.6, claw = 4.2, high = 2.4, gap = 2.2 },
	heard = { { at = 1.72, word = "ice" }, { at = 2.45, word = "jaws" } },
	-- two points of ice, foot to foot
	eye = function(d: Draw, cf: CFrame, w: number, lid: number, look: Look, side: number, alpha: number)
		local tilted = cf * ANG(0, 0, side * 0.42)
		d:cone(tilted * ANG(0, 0, pi / 2), 0.2 * w * lid, 0.62 * w, look.color, alpha)
		d:cone(tilted * ANG(0, 0, -pi / 2), 0.2 * w * lid, 0.62 * w, look.color:Lerp(BLACK, 0.12), alpha)
	end,
	-- a frozen star, and the lids are teeth
	stare = function(d: Draw, mid: CFrame, open: number, x: number, y: number, found: number, beat: number, clock: number, look: Look)
		d:ball(mid, V3(5.5, 3.9 * open, 0.9), look.color:Lerp(BLACK, 0.62), 1)
		d:ball(mid * CF(x, y, -0.12), V3(3.4, 3.4 * open, 0.84), look.color:Lerp(BLACK, 0.8), 1)
		local n = if d.low then 6 else 12
		for i = 1, n do
			local a = i / n * 2 * pi + 0.12 * sin(clock * 0.8)
			local long = if i % 2 == 0 then 1.55 else 1
			local foot = mid * CF(x + sin(a) * 0.3, y + cos(a) * 0.3 * open, -0.54)
			d:cone(foot * ANG(0, 0, -a), 0.17, long * open, if i % 2 == 0 then look.color else GREY)
		end
		d:ball(mid * CF(x, y, -0.4), V3(lerp(1.3, 0.4, found) + 0.35 * beat, 2.1 * open, 0.8), BLACK, 1, "smooth")
		local teeth = if d.low then 5 else 8
		for i = 1, teeth do
			local px = lerp(2.7, -2.7, (i - 0.5) / teeth)
			local arch = 1 - (px / 3.6) ^ 2
			for side = -1, 1, 2 do
				local long = (0.9 + 0.5 * ((i + side) % 2) + 0.35 * found + 0.5 * beat) * (0.4 + 0.6 * arch)
				local root = (mid * CF(px + 0.16 * side, side * (2.5 * arch * open + 0.25), -0.85)).Position
				shard(d, root, root - V3(0, side * long, 0), 0.62, 1)
			end
		end
	end,
	-- crystals that have grown out of the page
	thorn = function(d: Draw, foot: Vector3, way: Vector3, long: number, look: Look, i: number, _clock: number)
		for k = -1, 1 do
			local own = long * (if k == 0 then 1.1 else 0.62 + 0.12 * k)
			local lean = CF(foot + V3(k * long * 0.13, 0, 0.1 * k)) * ANG(0.14 * sin(i * 3.1 + k), i + k, 0) * ANG(0, 0, 0.32 * k - way.X * 0.5 * cos(i + k))
			local w = own * 0.15
			d:box(lean * CF(0, own * 0.38, 0) * ANG(0, pi / 4, 0), V3(w, own * 0.8, w), if k == 0 then look.color else GREY, 1, "smooth")
			d:cone(lean * CF(0, own * 0.77, 0), w * 0.68, own * 0.26, if k == 0 then look.color else look.color:Lerp(BLACK, 0.3))
			if k ~= 0 and d.low then
				break
			end
		end
	end,
	sun = function(d: Draw, c: Vector3, r: number, clock: number, x: number, look: Look)
		glow(d, c + V3(0, 0, 3), r * 1.9, look.haze, x)
		d:disc(face(c + V3(0, 0, 1.6)), r * 0.98, look.color:Lerp(look.deep, 0.5), x)
		-- a flower of frost on it
		for i = 1, 6 do
			local a = i * pi / 3
			d:beam(rim(c, a, r * 0.1, 1.4), rim(c, a, r * 0.95 * x, 1.4), r * 0.035, look.color, x)
			for k = 1, if d.low then 0 else 2 do
				for side = -1, 1, 2 do
					local root = rim(c, a, r * (0.36 + 0.24 * k) * x, 1.4)
					d:beam(root, root + rim(V3(0, 0, 0), a + side * 0.8, r * (0.34 - 0.08 * k) * x, 0), r * 0.024, look.color, x)
				end
			end
		end
		-- the jaws
		local wide = jaw(clock)
		local bite = clock * 0.42 % 1
		local n = if d.low then 6 else 11
		for side = -1, 1, 2 do
			local mid = c + V3(0, side * r * (0.12 + 0.34 * wide), 0)
			local turn = if side == 1 then 0 else pi
			d:ring(face(mid + V3(0, 0, 0.5)) * ANG(0, turn, 0), r * 1.5 * x, r * 0.3, COAL, 1, 152)
			d:ring(face(mid + V3(0, 0, 0.45)) * ANG(0, turn, 0), r * 1.52 * x, r * 0.04, look.color, 1, 152)
			for i = 1, n do
				local a = turn + lerp(-1.24, 1.24, (i - 0.5) / n)
				local long = r * (if i % 2 == 0 then 0.42 else 0.66) * (0.85 + 0.3 * rand(i * 3.3))
				shard(d, rim(mid, a, r * 1.26 * x, 0.3), rim(mid, a * 0.94 + turn * 0.06, (r * 1.26 - long) * x, 0.1), r * 0.24, 1)
			end
		end
		if bite > 0.89 then -- splinters where they meet
			d:sparks(c + V3(0, 0, -0.4), (bite - 0.89) / 0.42, { n = 22, seed = 5 + floor(clock * 0.42), color = look.hot, color2 = look.color, speed = r * 2.6, gravity = 14, drag = 1.4, size = r * 0.05, long = 3, life = 0.4 })
		end
	end,
	-- the blizzard comes from one side. Shards hang in it and turn
	air = function(d: Draw, o: Place, look: Look)
		local on = at(o.s, 0, 0.6)
		local streak = Bits.run(look.hot, look.flame)
		for i = 1, if d.low then 9 else 30 do
			local f = (o.clock * (0.75 + 0.6 * rand(i * 1.7)) + rand(i * 4.3)) % 1
			local z = lerp(-4, 9, rand(i * 2.9))
			local p = V3(lerp(4, -4, f) * o.r, o.y + o.top * (1.5 * rand(i * 6.1) + 0.35 * (0.5 - f)), z)
			local long = o.r * (0.3 + 0.5 * rand(i * 3.7))
			local tail = p + V3(long, long * 0.16, 0)
			d:lick(tail, tail:Lerp(p, 0.33), tail:Lerp(p, 0.67), p, 0.05, 0.16, streak, WIND, 0.75 * on * math.min(1, f * 5, (1 - f) * 5), "soft")
		end
		for i = 1, if d.low then 8 else 26 do
			local f = (o.clock * (0.32 + 0.25 * rand(i * 1.7)) + rand(i * 5.3)) % 1
			local p = V3(lerp(3, -3, f) * o.r, o.y + o.top * (1.4 * rand(i * 3.1) - 0.3 * f) + 0.5 * sin(o.clock * 2 + i), lerp(-3, 8, rand(i * 7.7)))
			d:ball(p, (0.1 + 0.16 * rand(i * 2.3)) * on * math.min(1, f * 6, (1 - f) * 6), look.hot)
		end
		local n = if d.low then 5 else 11
		for i = 1, n do
			local a = i / n * 2 * pi + o.clock * 0.42
			local back = 0.5 + 0.5 * cos(a)
			local p = out(a, o.r * (1.6 + 0.4 * rand(i * 2.7)), o.y + o.top * (0.2 + 0.8 * rand(i * 5.9)) + 0.4 * sin(o.clock * 0.9 + i * 2))
			local tilt = o.clock * (0.5 + 0.4 * rand(i)) + i * 2
			local way = V3(sin(tilt), cos(tilt), 0) * lerp(0.5, 1.3, back) * on
			shard(d, p - way * 0.3, p + way, 0.5 * way.Magnitude, 1)
			shard(d, p - way * 0.3, p - way * 0.75, 0.5 * way.Magnitude, 1)
		end
		Common.flames(d, o, if d.low then 3 else 6)
		Common.fog(d, o, look, 1.7)
	end,
}

return Ice
