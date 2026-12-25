--!strict
-- Blockquote, space: it frames a piece of the world, cuts it into tiles and puts them somewhere else. Everything is square
-- and moves in steps. No red at all.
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
local out = Common.out
local BLACK, COAL, STONE = Common.BLACK, Common.COAL, Common.STONE
local FACES = { V3(1.03, 0.88, 0.88), V3(0.88, 1.03, 0.88), V3(0.88, 0.88, 1.03) }

-- it stands still, then it is one step further
local function step(clock: number, per: number): number
	local k = floor(clock * per)
	return k + Ease.outCubic(at(clock * per - k, 0, 0.22))
end
-- a black cube whose edges are light
local function cube(d: Draw, cf: CFrame, s: number, tone: Color3, look: Look)
	if s < 0.06 then
		return
	end
	d:box(cf, s, look.color)
	for _, part in FACES do
		d:box(cf, part * s, tone, 1, "smooth")
	end
end
-- a square of four lines in the plane of cf, w wide and h high. gap = how much is missing in the middle of every side
local function frame(d: Draw, cf: CFrame, w: number, h: number, line: number, gap: number, color: Color3, alpha: number)
	for side = -1, 1, 2 do
		if gap <= 0 then
			d:box(cf * CF(side * w / 2, 0, 0), V3(line, h + line, line), color, alpha)
			d:box(cf * CF(0, side * h / 2, 0), V3(w + line, line, line), color, alpha)
		else
			for up = -1, 1, 2 do -- only its corners
				local a, b = w * (1 - gap) / 2, h * (1 - gap) / 2
				d:box(cf * CF(side * w / 2, up * (h - b) / 2, 0), V3(line, b + line, line), color, alpha)
				d:box(cf * CF(side * (w - a) / 2, up * h / 2, 0), V3(a + line, line, line), color, alpha)
			end
		end
	end
end

local Cube: Own = {
	hand = { n = 3, wide = 1.9, long = 3.4, claw = 2.2, high = 2.3, gap = 2.6 },
	heard = { { at = 1.72, word = "cube" }, { at = 1.95, word = "cube" }, { at = 2.45, word = "frame" } },
	-- square, and there is a square in it
	eye = function(d: Draw, cf: CFrame, w: number, lid: number, look: Look, _side: number, alpha: number)
		d:box(cf, V3(0.78, 0.78 * lid, 0.14) * w, look.color, alpha)
		d:box(cf * CF(0, 0, -0.06 * w), V3(0.52, 0.52 * lid, 0.14) * w, BLACK, alpha, "smooth")
		d:box(cf * CF(0, 0, -0.12 * w), V3(0.24, 0.24 * lid, 0.14) * w, look.color, alpha)
	end,
	-- square in square in square. Each one turns by a quarter for itself until all of them point at you
	stare = function(d: Draw, mid: CFrame, open: number, x: number, y: number, found: number, beat: number, clock: number, look: Look)
		d:box(mid * CF(0, 0, 0.1), V3(5.4, 4.4 * open, 0.5), BLACK, 1, "smooth")
		if open < 0.5 then
			return
		end
		frame(d, mid * CF(0, 0, -0.3), 5.1, 4.1 * open, 0.2, 0, look.color, 1)
		for k = 1, if d.low then 2 else 3 do
			local turn = (1 - found) * (step(clock * 2.4 + k * 0.3, 1) * pi / 4) * (if k % 2 == 0 then 1 else -1)
			local s = (3.95 - 0.8 * k) * (1 + 0.07 * beat * k)
			frame(d, mid * CF(x * k / 3, y * k / 3, -0.3 - 0.16 * k) * ANG(0, 0, turn), s, s * open, 0.2, 0, if k == 2 then look.color:Lerp(BLACK, 0.45) else look.color, 1)
		end
		cube(d, mid * CF(x, y, -1) * ANG((1 - found) * clock * 2, (1 - found) * clock * 3, 0), lerp(0.7, 1, found) + 0.35 * beat, BLACK, look)
		-- the marks around what somebody has said
		for side = -1, 1, 2 do
			for k = 0, 1 do
				local cf = mid * CF(side * (2.95 + 0.62 * k), side * 1.9 * open, -0.6)
				d:box(cf, V3(0.42, 0.42, 0.2), look.color, found)
				d:box(cf * CF(side * 0.12, -0.34, 0), V3(0.18, 0.34, 0.2), look.color, found)
			end
		end
	end,
	-- the floor is pushed up in columns of cubes, a step at a time
	thorn = function(d: Draw, foot: Vector3, way: Vector3, long: number, look: Look, i: number, clock: number)
		local s = long * 0.3
		local n = 1 + (i % 3)
		local lift = 0.5 * s * (step(clock * 0.7 + i * 0.37, 1) % 2)
		for k = 0, n do
			local cf = CF(foot + V3(0.16 * s * sin(i * 3 + k * 2) + way.X * 0.4 * k, s * (0.5 + k * 1.02) + (if k == n then lift else 0), 0.16 * s * cos(i * 2 + k))) * ANG(0, i * 0.4 + (if k == n then step(clock * 0.5 + i, 1) * pi / 2 else 0.12 * k), 0)
			cube(d, cf, s * (1 - 0.08 * k), if (i + k) % 2 == 0 then COAL else STONE, look)
		end
	end,
	sun = function(d: Draw, c: Vector3, r: number, clock: number, x: number, look: Look)
		glow(d, c + V3(0, 0, 3), r * 1.9, look.haze, x)
		local cf = CF(c) * ANG(0, 0, 0.05 * sin(clock * 0.6))
		-- a piece of the world, cut into tiles. One after the other goes away, and there is only light behind it
		local n = if d.low then 4 else 7
		local size = 2.1 * r / n
		d:box(cf * CF(0, 0, 1.6), V3(2.1 * r, 2.1 * r, 0.1) * x, look.color:Lerp(look.deep, 0.18))
		local now = clock * 1.1
		for i = 0, n * n - 1 do
			local px, py = i % n - (n - 1) / 2, floor(i / n) - (n - 1) / 2
			local own = (now + 9 * rand(i * 3.7)) % 9
			local gone = Ease.outCubic(at(own, 0, 0.3)) * (1 - Ease.outCubic(at(own, 2.4, 2.7)))
			local s = size * (0.95 - 0.95 * gone) * x
			if s > 0.05 then
				d:box(cf * CF(px * size * x, py * size * x, 1.2 - 1.4 * sin(pi * gone)) * ANG(0, 0, gone * pi / 2), V3(s, s, 0.24), if (px + py) % 2 < 1 then BLACK else COAL, 1, "smooth")
			end
		end
		-- the frame that chose it
		local wide = r * (2.34 + 0.12 * (step(clock, 0.8) % 2)) * lerp(1.6, 1, x)
		frame(d, cf * CF(0, 0, 0.6), wide, wide, r * 0.055, 0.55, look.color, x)
		frame(d, cf * CF(0, 0, 1.4), r * 2.7, r * 2.7, r * 0.018, 0, look.color, 0.7 * x)
		-- the piece that is missing here is somewhere else
		for i = 1, if d.low then 3 else 8 do
			local a = i / 8 * 2 * pi + step(clock * 0.45 + i * 0.21, 1) * 0.3
			local far = r * (1.62 + 0.24 * sin(i * 2.7))
			cube(d, CF(c + V3(sin(a) * far, cos(a) * far, 0.8)) * ANG(step(clock * 0.6 + i * 0.3, 1) * pi / 2 + 0.5, step(clock * 0.4 + i * 0.7, 1) * pi / 2 + 0.6, 0), r * (0.16 + 0.1 * rand(i * 5.1)) * x, if i % 2 == 0 then COAL else BLACK, look)
		end
	end,
	-- cubes that are here, and then at once over there
	air = function(d: Draw, o: Place, look: Look)
		local on = Ease.back(at(o.s, 0, 0.5))
		local n = if d.low then 5 else 14
		for i = 1, n do
			local own = o.clock * 0.8 + rand(i * 7.3)
			local k = floor(own)
			local f = own - k
			local a = i / n * 2 * pi + 0.36 * (k + Ease.outCubic(at(f, 0, 0.16)))
			local back = 0.5 + 0.5 * cos(a)
			local high = o.y + o.top * (0.12 + 0.95 * rand(i * 5.9 + k % 2 * 3.1 * at(f, 0, 0.16)))
			local cf = CF(out(a, o.r * (1.55 + 0.5 * rand(i * 2.7)) * on, high)) * ANG(pi / 2 * (k + Ease.outCubic(at(f, 0.3, 0.5))) + 0.4, pi / 2 * (k + Ease.outCubic(at(f, 0.55, 0.75))) + i, 0)
			cube(d, cf, lerp(0.4, 1.15, back) * (0.55 + 0.8 * rand(i * 3.1)) * math.min(1, on), if i % 3 == 0 then STONE else COAL, look)
		end
		-- tiles of the floor come up and lie down again
		for i = 1, if d.low then 6 else 16 do
			local own = o.clock * (0.3 + 0.2 * rand(i * 1.9)) + rand(i * 3.3)
			local up = sin(pi * math.min(1, own % 1 * 1.4)) ^ 0.6
			local a = i * 2.4
			local s = (0.8 + 0.6 * rand(i * 4.7)) * math.min(1, on)
			local cf = CF(out(a, o.r * (1 + 0.9 * rand(i * 2.1)), o.y + 0.1 + 1.6 * up * rand(i * 6.1)))
			d:box(cf, V3(s, 0.1, s), look.color)
			d:box(cf * CF(0, 0.05, 0), V3(s * 0.88, 0.1, s * 0.88), COAL, 1, "smooth")
		end
		local wide = o.r * (3.5 + 0.3 * (step(o.clock, 0.8) % 2)) * on
		frame(d, CF(0, o.y + 0.14, 0) * ANG(pi / 2, 0, 0), wide, wide, 0.18, 0.6, look.color, 0.9)
		Common.fog(d, o, look, 0.8)
	end,
}

return Cube
