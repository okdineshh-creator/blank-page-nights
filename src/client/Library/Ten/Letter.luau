--!strict
-- Lastword, words: whispered letters of the ink script rise around it, circles of writing turn behind its back, and what
-- looked like an eye is a mouth that was sewn shut. Red: inside the mouth.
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
local at, lerp, glow, letter = Ease.at, Ease.lerp, Bits.glow, Bits.letter
local face, rim, out = Common.face, Common.rim, Common.out
local BLACK, GREY = Common.BLACK, Common.GREY

-- a letter with a black shadow, so that it stands in front of a light
local function block(d: Draw, cf: CFrame, i: number, size: number, look: Look, alpha: number)
	if size < 0.1 then
		return
	end
	letter(d, cf * CF(-0.07 * size, -0.07 * size, 0.16 * size), i, size * 1.06, BLACK, alpha)
	letter(d, cf, i, size, look.color:Lerp(BLACK, 0.16), alpha)
end

local Letter: Own = {
	hand = { n = 4, wide = 1.3, long = 4.2, claw = 3.2, high = 2.4, gap = 2.1 },
	heard = { { at = 1.45, word = "whisper" }, { at = 2.45, word = "word" } },
	-- no eyes in the dark but mouths, and they are sewn shut
	eye = function(d: Draw, cf: CFrame, w: number, lid: number, look: Look, side: number, alpha: number)
		local own = cf * ANG(0, 0, side * -0.16)
		d:box(own, V3(1.06, 0.1, 0.1) * w, look.color:Lerp(BLACK, 0.12), alpha)
		for k = -1, 1 do
			d:box(own * CF(k * 0.3 * w, 0, -0.03 * w) * ANG(0, 0, 0.16 * k), V3(0.075, 0.46 * lid, 0.1) * w, look.color:Lerp(BLACK, 0.12), alpha)
		end
	end,
	-- a mouth. It strains against its stitches, they tear, and it opens wide
	stare = function(d: Draw, mid: CFrame, open: number, _x: number, y: number, found: number, beat: number, clock: number, look: Look)
		local red = look.red or look.flame
		local wide = lerp(0.24, 1, Ease.back(found)) * open -- how far it is open
		local shiver = 0.05 * sin(clock * 43) * (1 - found)
		local lip = mid * CF(shiver, y * 0.3, 0)
		d:ball(lip, V3(5.9, 3.9 * wide + 0.5, 0.9), look.color:Lerp(BLACK, 0.45), 1)
		d:ball(lip * CF(0, 0, -0.08), V3(5.5, 3.5 * wide + 0.24, 0.88), BLACK, 1, "smooth")
		d:ball(lip * CF(0, 0, -0.34), V3(5, 3.05 * wide, 0.5), red:Lerp(BLACK, 0.3), 1)
		d:ball(lip * CF(0, 0.12 * wide, -0.42), V3(3.7 + 0.4 * beat, 2 * wide, 0.5), red:Lerp(BLACK, 0.82), 1)
		d:ball(lip * CF(0, -0.8 * wide, -0.5), V3(2.6, 0.9 * wide, 0.5), red, 1) -- its tongue
		local n = if d.low then 6 else 9
		for i = 1, n do
			local px = lerp(2.2, -2.2, (i - 0.5) / n)
			local arch = math.sqrt(1 - (px / 2.75) ^ 2)
			local high = (1.75 * wide + 0.12) * arch
			for side = -1, 1, 2 do -- teeth, straight as print
				local long = 0.62 * wide * (0.6 + 0.4 * arch) + 0.02
				d:box(lip * CF(px, side * (high - long / 2 - 0.06), -0.76), V3(4.4 / n * 0.8, long, 0.2), look.color, 1)
			end
			-- the stitches: first tight, then in rags
			if i % 2 == 1 then
				local torn = at(found, 0.04 * i, 0.2 + 0.04 * i)
				for side = -1, 1, 2 do
					local root = V3(px + 0.12, side * (high + 0.34), -0.95)
					local tip = V3(px - 0.12 + 0.3 * torn * sin(i * 3 + side), side * lerp(0, high + 0.05, torn) - 0.4 * torn, -1)
					d:beam((lip * CF(root)).Position, (lip * CF(tip)).Position, 0.12, look.color, 1)
					d:ball(lip * CF(root), 0.22, GREY, 1)
				end
			end
		end
	end,
	-- letters as big as gravestones stand in the floor
	thorn = function(d: Draw, foot: Vector3, way: Vector3, long: number, look: Look, i: number, _clock: number)
		local s = long * 0.46
		block(d, CF(foot + V3(0, s * 0.62, 0)) * ANG(0.12 * sin(i * 2.9), 0.5 * sin(i * 1.7), -way.X * 0.42 + 0.2 * sin(i * 4.3)), i * 3 + 1, s, look, 1)
	end,
	sun = function(d: Draw, c: Vector3, r: number, clock: number, x: number, look: Look)
		glow(d, c + V3(0, 0, 3), r * 1.9, look.haze, x)
		d:disc(face(c + V3(0, 0, 1.8)), r * 1.2, look.deep:Lerp(BLACK, 0.4), x)
		d:ring(face(c + V3(0, 0, 1.6)), r * 1.2, r * 0.035, look.flame, x)
		d:ring(face(c + V3(0, 0, 1.6)), r * 0.86, r * 0.022, look.color, x)
		-- lines of writing that turn against each other, and light up as if somebody read them
		for k, row in if d.low then { { 1.03, 13, 0.24 } } else { { 1.03, 22, 0.24 }, { 1.42, 26, 0.22 } } do
			local far, n, size = row[1], row[2], row[3]
			local turn = clock * 0.16 * (if k == 1 then 1 else -0.7)
			local read_ = (clock * 0.35 + k * 0.4) % 1 * n
			for i = 1, n do
				local a = i / n * 2 * pi + turn
				local hot = math.exp(-((read_ - i) % n) * 0.55)
				letter(d, CF(rim(c, a, r * far, 1.5)) * ANG(0, 0, -a), i * 7 + k, r * size * (1 + 0.4 * hot) * 0.66 * x, look.color:Lerp(look.flame, hot), (0.45 + 0.55 * hot) * x)
			end
		end
		-- the last word itself comes down like a stamp
		local down = Ease.back(math.min(1, x))
		block(d, CF(c + V3(0, r * 0.32, 0.7 - 6 * (1 - down))), 9, r * 1.36 * lerp(1.7, 1, down), look, x)
	end,
	-- whispers: letters rise, get clear for a moment and are gone. Two lines of them wind around it
	air = function(d: Draw, o: Place, look: Look)
		local on = at(o.s, 0, 0.5)
		for i = 1, if d.low then 6 else 18 do
			local own = o.clock * (0.2 + 0.14 * rand(i * 1.3)) + rand(i * 4.3)
			local f, k = own % 1, floor(own)
			local a = i * 2.4 + k * 0.7
			local back = 0.5 + 0.5 * cos(a)
			local p = out(a, o.r * (1.05 + 0.95 * rand(i * 2.7 + k)), o.y + (0.08 + 0.95 * f) * o.top * 1.25) + V3(0.3 * sin(o.clock * 1.4 + i), 0, 0)
			letter(d, CF(p) * ANG(0, 0.5 * sin(o.clock * 0.6 + i), 0.24 * sin(o.clock * 0.9 + i * 2)), i * 3 + k, lerp(0.55, 1.25, back) * (0.7 + 0.5 * rand(i * 3.1)), look.color, sin(pi * f) ^ 0.7 * on)
		end
		for k = 1, if d.low then 1 else 2 do
			local n = if d.low then 8 else 15
			for i = 1, n do
				local a = i / n * 2.4 * pi / 1.2 + o.clock * (if k == 1 then 0.6 else -0.45)
				local ring: CFrame = CF(0, o.y + o.top * (0.2 + 0.32 * k), 0) * ANG(0.16, 0, if k == 1 then 0.22 else -0.26)
				local cf = ring * CF(out(a, o.r * 1.36, 0)) * ANG(0, a + pi, 0)
				letter(d, cf, i * 5 + k, 0.5 * on, look.color, 0.9 * on)
			end
		end
		Common.flames(d, o, if d.low then 3 else 7)
		Common.fog(d, o, look, 0.9)
	end,
}

return Letter
