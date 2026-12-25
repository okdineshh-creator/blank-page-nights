--!strict
-- Proofglare, eyes: one as big as a house behind it and more and more around it, and all of them look at you. Ribbons wind
-- around it. Red: the irises.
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
local sin, cos, pi, rand = math.sin, math.cos, math.pi, Ease.rand
local at, lerp, glow = Ease.at, Ease.lerp, Bits.glow
local rim, out = Common.rim, Common.out
local BLACK, COAL = Common.BLACK, Common.COAL

-- One eye that looks to -z of cf. w = how wide, lid 0 to 1, px and py = where it looks
local function eye(d: Draw, cf: CFrame, w: number, lid: number, look: Look, px: number, py: number, alpha: number)
	if w < 0.08 then
		return
	end
	if not d.low then
		d:ball(cf * CF(0, 0, 0.05 * w), V3(1.2, 0.74 * lid + 0.08, 0.16) * w, BLACK, alpha, "smooth")
	end
	d:ball(cf, V3(1, 0.62 * lid, 0.2) * w, look.color, alpha)
	d:ball(cf * CF(px * w, py * w * lid, -0.05 * w), V3(0.46, math.min(0.46, 0.6 * lid), 0.2) * w, look.red or BLACK, alpha)
	d:ball(cf * CF(px * w, py * w * lid, -0.1 * w), V3(0.2, math.min(0.22, 0.58 * lid), 0.18) * w, BLACK, alpha, "smooth")
end
local function blink(clock: number, i: number): number
	local x = (clock * (0.28 + 0.2 * rand(i * 9.1)) + rand(i * 5.1)) % 1
	return if x < 0.07 then math.abs(x / 0.035 - 1) * 0.95 + 0.05 else 1
end
-- a pale ribbon from a to b with a dark line along its middle
local STRIP, LINE = { Common.PALE[4], Common.PALE[2], Common.PALE[4] }, { COAL, COAL }
local EVEN, BOTH = { 1, 1, 1 }, { 1, 1 }
local function ribbon(d: Draw, a: Vector3, b1: Vector3, b2: Vector3, b: Vector3, w0: number, w1: number)
	local near = d.eye.LookVector * -0.05
	d:lick(a, b1, b2, b, w0, w1, STRIP, EVEN, 1, "ink")
	d:lick(a + near, b1 + near, b2 + near, b + near, w0 * 0.24, w1 * 0.24, LINE, BOTH, 1, "ink")
end

local Gaze: Own = {
	hand = { n = 5, wide = 1.15, long = 4.6, claw = 3, high = 2.4, gap = 1.75 },
	heard = { { at = 1.72, word = "open" }, { at = 2.45, word = "caught" } },
	eye = function(d: Draw, cf: CFrame, w: number, lid: number, look: Look, side: number, alpha: number)
		eye(d, cf * ANG(0, 0, side * 0.12), w, lid, look, side * 0.06, 0, alpha)
	end,
	-- when it has found you, all the others open as well
	stare = function(d: Draw, mid: CFrame, open: number, x: number, y: number, found: number, beat: number, clock: number, look: Look)
		d:ball(mid, V3(5.7, 3.9 * open, 0.9), look.color:Lerp(BLACK, 0.55), 1)
		d:ball(mid * CF(x * 0.3, y * 0.3, -0.08), V3(5.2, 3.5 * open, 0.86), look.color:Lerp(BLACK, 0.12), 1)
		d:ball(mid * CF(x, y, -0.18), V3(2.9, 2.9 * open, 0.8), (look.red or look.flame):Lerp(BLACK, 0.35), 1)
		d:ball(mid * CF(x, y, -0.24), V3(2.5, 2.5 * open, 0.8), look.red or look.flame, 1)
		if not d.low then
			for i = 1, 14 do -- fine lines in the red
				local a = i / 14 * 2 * pi
				d:beam((mid * CF(x + cos(a) * 0.6, y + sin(a) * 0.6 * open, -0.64)).Position, (mid * CF(x + cos(a) * 1.18, y + sin(a) * 1.18 * open, -0.56)).Position, 0.07, BLACK, 1)
			end
		end
		local wide = lerp(1.5, 0.8, found) + 0.5 * beat
		d:ball(mid * CF(x, y, -0.4), V3(wide, wide * open, 0.8), BLACK, 1, "smooth")
		d:ball(mid * CF(x - 0.5, 0.6 * open, -0.82), 0.4 * open, look.hot, 1)
		for i = 1, if d.low then 5 else 11 do
			local a = i * 2.4 + 0.4
			local lid = Ease.back(at(found, 0.05 * i, 0.3 + 0.05 * i)) * blink(clock, i)
			if lid > 0.03 then
				local far = 3.6 + 1.7 * rand(i * 3.3)
				eye(d, mid * CF(sin(a) * far, cos(a) * far * 0.8, -0.4 - 0.3 * rand(i * 5.1)) * ANG(0, 0, 0.5 * sin(i * 3)), 0.9 + 0.7 * rand(i * 2.7) + 0.3 * beat, lid, look, 0, 0, 1)
			end
		end
	end,
	-- ribbons come out of the floor, and each of them has an eye
	thorn = function(d: Draw, foot: Vector3, way: Vector3, long: number, look: Look, i: number, clock: number)
		local sway = 0.12 * long * sin(clock * 1.3 + i * 2)
		local side = if i % 2 == 0 then 1 else -1
		local tip = foot + V3(way.X * long * 0.5 + sway, long * 1.05, 0)
		ribbon(d, foot - V3(0, 0.3, 0), foot + V3(side * long * 0.42, long * 0.3, 0), foot + V3(-side * long * 0.4 + sway, long * 0.7, 0), tip, long * 0.13, long * 0.09)
		eye(d, CF(tip + V3(0, long * 0.08, -0.2)) * ANG(0, 0, 0.3 * sin(clock + i)), long * 0.36, blink(clock, i), look, 0.05 * sin(clock * 0.9 + i), 0, 1)
	end,
	sun = function(d: Draw, c: Vector3, r: number, clock: number, x: number, look: Look)
		glow(d, c + V3(0, 0, 3), r * 1.9, look.haze, x)
		-- lashes like thorns
		local n = if d.low then 8 else 18
		for i = 1, n do
			local a = i / n * 2 * pi + 0.05 * sin(clock * 1.3 + i)
			local edge = V3(sin(a) * r * 1.42, cos(a) * r * 0.98, 1.4)
			local tip = V3(sin(a) * r * 1.95, cos(a) * r * 1.5, 1.3)
			Common.spike(d, c + edge * 0.92, c + edge:Lerp(tip, x * (if i % 2 == 0 then 1 else 0.7)), r * 0.2, V3(cos(a), -sin(a), 0) * r * 0.06, 1)
		end
		-- the eye. It opens when the devil stands there, and shuts for a moment now and then
		local lid = math.max(0.05, x * (if clock % 3.4 < 0.16 then 0.12 else 1))
		d:ball(c + V3(0, 0, 1.3), V3(r * 3.02, r * 2.12 * lid, 0.5), BLACK, 1, "smooth")
		d:ball(c + V3(0, 0, 1.1), V3(r * 2.8, r * 1.86 * lid, 0.5), look.color:Lerp(look.deep, 0.16))
		d:ball(c + V3(0, 0, 0.95), V3(r * 1.78, math.min(1.78, 1.84 * lid) * r, 0.5), (look.red or look.flame):Lerp(BLACK, 0.45))
		d:ball(c + V3(0, 0, 0.85), V3(r * 1.6, math.min(1.6, 1.8 * lid) * r, 0.5), look.red or look.flame)
		if not d.low and lid > 0.5 then
			for i = 1, 20 do
				local a = i / 20 * 2 * pi
				d:beam(rim(c, a, r * 0.5, 0.5), rim(c, a, r * (0.72 + 0.05 * (i % 2)), 0.5), r * 0.03, BLACK)
			end
		end
		d:ball(c + V3(0, 0, 0.7), V3(r * 0.86, math.min(0.86, 1.6 * lid) * r, 0.5), BLACK, 1, "smooth")
		-- and all the others
		local m = if d.low then 6 else 15
		for i = 1, m do
			local a = i / m * 2 * pi + 0.2 * sin(i * 5)
			local far = 1.7 + 0.6 * rand(i * 3.1)
			local p = c + V3(sin(a) * far * r * 1.15, cos(a) * far * r * 0.92, 0.8)
			eye(d, CF(p) * ANG(0, 0, 0.4 * sin(i * 3)), r * (0.24 + 0.2 * rand(i * 2.9)) * Ease.back(at(x, 0.03 * i, 0.4 + 0.03 * i)), blink(clock, i + 20), look, -0.07 * sin(a), -0.05 * cos(a), 1)
		end
	end,
	air = function(d: Draw, o: Place, look: Look)
		local on = Ease.back(at(o.s, 0, 0.6))
		local n = if d.low then 4 else 9
		for i = 1, n do
			local a = i / n * 2 * pi + o.clock * 0.22
			local back = 0.5 + 0.5 * cos(a)
			local p = out(a, o.r * (1.65 + 0.4 * rand(i * 2.7)) * on, o.y + o.top * (0.16 + 0.8 * rand(i * 5.9)) + 0.4 * sin(o.clock * 0.9 + i * 2))
			eye(d, CF(p) * ANG(0, 0, 0.3 * sin(o.clock * 0.7 + i)), lerp(0.7, 1.7, back) * (0.7 + 0.5 * rand(i * 3.1)) * math.min(1, on), blink(o.clock, i + 40), look, -0.08 * sin(a), 0, 1)
		end
		-- three ribbons wind around it, wide behind it and narrow in front
		for k = 1, if d.low then 2 else 3 do
			local y = o.y + o.top * (0.1 + 0.2 * k) + 0.3 * sin(o.clock * 1.1 + k * 2)
			local wide = o.r * (1.25 + 0.16 * k) * on
			local tilt = 0.16 * o.top * sin(k * 2.2 + o.clock * 0.6)
			local l, right = V3(wide, y + tilt, 0), V3(-wide, y - tilt, 0)
			ribbon(d, l, l + V3(0, 0.4, wide * 1.2), right + V3(0, 0.4, wide * 1.2), right, 0.4, 0.4)
			local tail = V3(-wide * 1.5, y - tilt + 0.9 + 0.5 * sin(o.clock * 1.7 + k), -0.6)
			ribbon(d, right, right + V3(0, -0.3, -wide * 0.35), tail + V3(0.7, -0.5, 0), tail, 0.4, 0.12)
		end
		Common.flames(d, o, if d.low then 3 else 7)
		Common.fog(d, o, look, 0.9)
	end,
}

return Gaze
