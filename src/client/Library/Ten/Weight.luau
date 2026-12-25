--!strict
-- Deadweight, gravity: everything falls towards it. A black hole behind its back, rubble in rings around it, the floor torn up.
-- Red: its eyes and the cracks.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Shared
local Kit = require(Shared.Kit)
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
local sin, cos, pi, rand = math.sin, math.cos, math.pi, Ease.rand
local at, lerp, glow = Ease.at, Ease.lerp, Bits.glow
local face, rim, out = Common.face, Common.rim, Common.out
local BLACK, COAL, STONE, GREY = Common.BLACK, Common.COAL, Common.STONE, Common.GREY
local BOW = { 0, 0.7, 1, 0.4 }

-- a broken piece of the floor. crack = a red line runs around it
local function rock(d: Draw, cf: CFrame, size: number, look: Look, i: number, crack: boolean)
	local tone = if i % 3 == 0 then GREY elseif i % 3 == 1 then STONE else COAL
	d:box(cf, V3(0.92, 0.66, 0.76) * size, tone, 1, "basalt")
	d:box(cf * ANG(0.8, 0.35, 0.7), V3(0.84, 0.7, 0.72) * size, tone:Lerp(BLACK, 0.25), 1, "basalt")
	if crack then
		d:box(cf * ANG(0.2, 0.3, 0.5), V3(0.05, 0.98, 1) * size, look.red or look.flame)
	end
end

local Weight: Own = {
	hand = { n = 4, wide = 1.7, long = 4, claw = 3.4, high = 2.5, gap = 2.2 },
	heard = { { at = 1.72, word = "rubble" }, { at = 2.45, word = "pull" } },
	eye = function(d: Draw, cf: CFrame, w: number, lid: number, look: Look, side: number, alpha: number)
		local tilted = cf * ANG(0, 0, side * 0.36)
		d:ball(tilted, V3(1, 0.54 * lid, 0.2) * w, look.mark, alpha)
		d:ball(tilted * CF(0, 0, -0.1 * w), V3(0.15, 0.48 * lid, 0.16) * w, BLACK, alpha, "smooth")
	end,
	stare = function(d: Draw, mid: CFrame, open: number, x: number, y: number, found: number, beat: number, _clock: number, look: Look)
		-- the white of the eye, a red ring, and a crack that runs right through it and jumps further with every heartbeat
		d:ball(mid, V3(5.4, 3.5 * open, 0.9), look.color:Lerp(BLACK, 0.62), 1)
		d:ball(mid * CF(x * 0.3, y * 0.3, -0.08), V3(4.9, 3.1 * open, 0.86), look.color:Lerp(BLACK, 0.36), 1)
		d:ball(mid * CF(x, y, -0.5), V3(3, 3 * open, 0.3), look.mark, 1)
		d:ball(mid * CF(x, y, -0.6), V3(lerp(1.4, 0.42, found) + 0.45 * beat, 2.7 * open, 0.3), BLACK, 1, "smooth")
		d:ball(mid * CF(x - 0.62, 0.72 * open, -0.76), 0.36 * open, look.color, 1)
		-- its brow: it is not pleased to see you
		d:box(mid * CF(0.2, 2.28 * open + 0.1, -0.5) * ANG(0, 0, 0.2), V3(6.4, 1.9, 0.9), BLACK, 1, "smooth")
		d:box(mid * CF(0, -2.35 * open - 0.1, -0.5) * ANG(0, 0, 0.07), V3(6.4, 1.5, 0.9), BLACK, 1, "smooth")
		local grow = open * (0.72 + 0.28 * found) + 0.12 * beat
		for side = -1, 1, 2 do
			local last = V3(1.5, 1.1 * side, -1.05)
			for k, p in { V3(0.9, 2.1, 0), V3(1.9, 2.8, 0), V3(1.2, 3.7, 0), V3(2.1, 5, 0) } do
				local to = last:Lerp(V3(p.X + 0.5 * side, p.Y * side, -1.05), at(grow, (k - 1) * 0.24, k * 0.24))
				d:beam((mid * CF(last)).Position, (mid * CF(to)).Position, (0.42 - 0.07 * k) * (1 + 0.3 * beat), look.red or look.mark, 1)
				last = to
			end
		end
	end,
	-- slabs of the floor hang in the air and turn. Nothing holds them down any more
	thorn = function(d: Draw, foot: Vector3, way: Vector3, long: number, look: Look, i: number, clock: number)
		local wide = long * 0.8
		local up = long * (0.3 + 0.3 * (i % 3)) + 0.22 * sin(clock * 1.1 + i * 1.9)
		local cf = CF(foot + V3(way.X * 3, up, way.Z * 3)) * ANG(0.3 * sin(i * 3.1) + 0.05 * sin(clock + i), i * 1.3 + clock * 0.06, 0.34 * cos(i * 2.3))
		d:box(cf, V3(wide, wide * 0.24, wide * 0.78), if i % 2 == 0 then STONE else COAL, 1, "slate")
		d:box(cf * CF(0, wide * 0.13, 0), V3(wide * 1.02, wide * 0.035, wide * 0.8), if i % 2 == 0 then GREY else STONE, 1, "slate")
		for k = -1, 1, if d.low then 2 else 1 do -- the rough underside
			d:box(cf * CF(k * wide * 0.27, -wide * 0.2, (k % 2) * wide * 0.16) * ANG(0.4 * k + 0.2, i + k, 0.75), V3(0.3, 0.34, 0.3) * wide, COAL, 1, "basalt")
		end
		if i % 2 == 0 then
			d:box(cf * CF(0, wide * 0.14, 0) * ANG(0, 0.7, 0), V3(wide * 0.05, wide * 0.04, wide * 0.82), look.red or look.flame)
			d:box(cf * CF(wide * 0.16, wide * 0.14, -wide * 0.1) * ANG(0, -0.6, 0), V3(wide * 0.04, wide * 0.04, wide * 0.4), look.red or look.flame)
		end
	end,
	-- a black hole as big as a house. Its disc of torn light is seen almost from the side, and all the rubble falls into it
	sun = function(d: Draw, c: Vector3, r: number, clock: number, x: number, look: Look)
		local hole = r * 0.78
		glow(d, c + V3(0, 0, 3), r * 1.9, look.haze, x)
		-- light that wanted to pass and was bent around it
		d:ring(face(c + V3(0, 0, 0.4)), hole * 1.17, hole * 0.09, look.flame, x)
		d:ring(face(c + V3(0, 0, 0.6)), hole * 1.36, hole * 0.045, look.color, 0.55 * x)
		d:ball(c + V3(0, 0, 0.3), V3(hole * 2, hole * 2, hole * 1.1), BLACK, x, "smooth")
		-- the disc it has torn apart. Its near side passes in front of the hole, but never in front of the devil
		local plane = CF(c + V3(0, 0, 1)) * ANG(0, 0, 0.32) * ANG(-0.3, 0, 0)
		for k = 1, if d.low then 3 else 6 do
			local far = hole * (1.08 + 0.13 * k) * lerp(0.7, 1, x)
			d:ring(plane * ANG(0, -clock * (2.6 / k + 0.3) + k * 2.1, 0) * CF(0, 0.02 * k, 0), far, hole * (0.115 - 0.01 * k), if k <= 1 then look.hot elseif k <= 3 then look.flame else look.color, (1 - 0.13 * k) * x, if k % 2 == 0 then 250 else 320)
		end
		-- long bows of light wind into it
		local bows = if d.low then 3 else 6
		for i = 1, bows do
			local a = i / bows * 2 * pi - clock * 0.5
			local wide = r * (1.6 + 0.3 * rand(i * 3.7))
			d:lick(rim(c, a, wide, 1.6), rim(c, a - 0.5, wide * 0.94, 1.4), rim(c, a - 1, r * 1.2, 1.2), rim(c, a - 1.4, hole * 1.1, 1), r * 0.02, r * 0.16, Common.PALE, BOW, 0.42 * x, "soft")
		end
		-- the rubble: slow far away, faster and longer the nearer it comes
		local n = if d.low then 8 else 20
		for i = 1, n do
			local f = (clock * (0.13 + 0.09 * rand(i * 1.7)) + rand(i * 4.3)) % 1
			local a = rand(i * 2.9) * 2 * pi - clock * 0.16 - 1.1 / (1.06 - f) ^ 0.8
			local far = r * lerp(2.15, 0.76, f ^ 1.4)
			local size = r * (0.09 + 0.11 * rand(i * 5.1)) * math.min(1, f * 7) * (1 - f) ^ 0.5 * x
			if size > 0.08 then
				local p = rim(c, a, far, 0.8 - 1.4 * rand(i * 6.7))
				local path = CF(p) * ANG(0, 0, -a) -- its long side points along the way it falls
				rock(d, path * ANG(clock * (0.7 + rand(i)) * (1 - f), i * 1.7 * (1 - f), 0), size, look, i, i % 4 == 0)
				if f > 0.6 and not d.low then
					d:beam(p, rim(c, a + 0.35 * f, far * 1.05, 0.4), size * 0.16, look.color, (f - 0.6) * 1.6 * x)
				end
			end
		end
	end,
	-- Rubble in two tilted rings around it, small stones that fall upwards, and the air is pressed down again and again
	air = function(d: Draw, o: Place, look: Look)
		local on = Ease.back(at(o.s, 0, 0.6))
		local n = if d.low then 8 else 20
		for i = 1, n do
			local band = i % 2
			local a = (i + 0.6 * rand(i * 3.3)) / n * 2 * pi + o.clock * (if band == 0 then 0.5 else -0.36)
			local ring: CFrame = CF(0, o.y + o.top * (0.44 + 0.1 * band), 0) * (if band == 0 then ANG(0.3, 0, 0.26) else ANG(-0.16, 0, -0.38))
			local back = 0.5 + 0.5 * cos(a) -- small where it passes between the devil and the camera
			local size = (0.5 + 1.1 * rand(i * 5.7) ^ 2) * lerp(0.42, 1, back)
			local place = ring * CF(out(a, o.r * (1.5 + 0.5 * rand(i * 2.7)) * on, 0.35 * sin(o.clock * 0.9 + i * 2)))
			rock(d, place * ANG(o.clock * 0.6 + i, i * 2.1, o.clock * 0.4), size * math.min(1, on), look, i, i % 3 == 0)
		end
		for i = 1, if d.low then 5 else 14 do
			local f = (o.clock * (0.1 + 0.12 * rand(i * 1.3)) + rand(i * 4.3)) % 1
			local size = (0.14 + 0.24 * rand(i * 3.1)) * math.min(1, f * 6, (1 - f) * 5) * math.min(1, on)
			d:box(CF(out(i * 2.4, o.r * (0.9 + 0.9 * rand(i * 2.7)), o.y + f * f * o.top * 1.3)) * ANG(o.clock + i, i, o.clock * 0.7), V3(1.2, 0.8, 1) * size, if i % 2 == 0 then GREY else STONE, 1, "basalt")
		end
		if not o.calm then
			for k = 0, 1 do
				local f = (o.clock * 0.55 + k / 2) % 1
				d:ring(CF(0, o.y + (1 - f * f) * o.top * 1.05, 0), o.r * (1.25 + 0.6 * f), 0.07, look.color, 0.55 * sin(pi * f) * at(o.s, 0.3, 0.8))
			end
		end
		Common.flames(d, o, if d.low then 4 else 8)
		Common.fog(d, o, look, 1.1)
	end,
}

return Weight
