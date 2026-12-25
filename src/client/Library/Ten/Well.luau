--!strict
-- Bottomwell, ink: the floor is ink, it rises in drops and columns, and eyes look up out of it. No red at all.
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
local BLACK = Common.BLACK

-- a drop of ink with a light on it, drawn out along its way up
local function drop(d: Draw, p: Vector3, s: number, long: number, look: Look)
	if s < 0.04 then
		return
	end
	if not d.low then
		d:ball(p + d.eye.LookVector * 0.12, V3(s * 1.16 + 0.05, s * long * 1.08 + 0.05, s), look.color)
	end
	d:ball(p, V3(s, s * long, s), BLACK, 1, "smooth")
	d:ball(p + V3(0.2 * s, 0.24 * s * long, -0.42 * s), V3(0.2, 0.3, 0.12) * s, look.hot)
end
-- a column of ink that shoots up, gets thin and lets a drop go. x: 0 to 1
local function spout(d: Draw, foot: Vector3, high: number, x: number, seed: number, look: Look, alpha: number)
	local up = Ease.outCubic(at(x, 0, 0.45)) * (1 - 0.8 * Ease.inQuad(at(x, 0.5, 1)))
	if up > 0.03 then
		local sway = V3(sin(seed * 4 + x * 5) * 0.09, 0, 0) * high
		Common.spike(d, foot, foot + V3(0, high * up, 0) + sway, high * 0.2, V3(0, 0, 0) - sway * 0.6, alpha)
	end
	local free = at(x, 0.4, 1)
	if free > 0 and free < 1 then
		drop(d, foot + V3(sin(seed * 4) * 0.12 * high, high * (0.95 + 0.7 * Ease.outQuad(free)), 0), high * 0.14 * (1 - free ^ 3), 1.5, look)
	end
end
-- an eye in the ink
local function watcher(d: Draw, cf: CFrame, w: number, lid: number, look: Look, px: number, py: number, alpha: number)
	d:ball(cf, V3(1, 0.6 * lid, 0.2) * w, look.color, alpha)
	d:ball(cf * CF(px * w, py * w, -0.09 * w), V3(0.34, math.min(0.5, 0.56 * lid), 0.16) * w, BLACK, alpha, "smooth")
end

local Well: Own = {
	hand = { n = 5, wide = 1.1, long = 5.2, claw = 2.6, high = 2.2, gap = 1.8 },
	heard = { { at = 1.72, word = "puddle" }, { at = 2.45, word = "deep" } },
	-- it looks up to you, and ink runs out of it
	eye = function(d: Draw, cf: CFrame, w: number, lid: number, look: Look, side: number, alpha: number)
		watcher(d, cf * ANG(0, 0, side * -0.2), w, lid, look, 0, 0.09, alpha)
		d:box(cf * CF(side * 0.18 * w, -0.5 * w, -0.02), V3(0.07, 0.62 * lid, 0.08) * w, look.color:Lerp(BLACK, 0.35), alpha)
	end,
	-- no eye to begin with, but a hole: ring under ring, and right at the bottom something looks up
	stare = function(d: Draw, mid: CFrame, open: number, x: number, y: number, found: number, beat: number, clock: number, look: Look)
		d:ball(mid, V3(5.7, 4.1 * open, 0.9), look.color:Lerp(BLACK, 0.3), 1)
		d:ball(mid * CF(0, 0, -0.06), V3(5.3, 3.75 * open, 0.88), BLACK, 1, "smooth")
		local n = if d.low then 3 else 5
		for k = 0, n - 1 do -- the rings sink, one after the other
			local f = 1 - (k + clock * 0.6 % 1) / n
			local w = lerp(1.6, 5, f)
			d:ball(mid * CF(x * (1 - f), y * (1 - f), -0.12 - 0.05 * (1 - f) * n), V3(w, w * 0.72 * open, 0.86), look.color:Lerp(BLACK, lerp(0.2, 0.7, f)), 1)
			d:ball(mid * CF(x * (1 - f), y * (1 - f), -0.14 - 0.05 * (1 - f) * n), V3(w - 0.22, (w - 0.22) * 0.72 * open, 0.86), BLACK, 1, "smooth")
		end
		local wide = lerp(0.8, 1.5, found) + 0.4 * beat
		d:ball(mid * CF(x, y, -0.62), V3(wide, wide * open, 0.3), look.color, 1)
		d:ball(mid * CF(x, y, -0.72), V3(0.3 + 0.2 * beat, 1.1 * open, 0.3), BLACK, 1, "smooth")
		-- ink runs over the edge
		for i = 1, if d.low then 3 else 6 do
			local px = lerp(-2, 2, (i - 0.5) / 6) + 0.3 * (rand(i * 3.1) - 0.5)
			local top = (mid * CF(px, -1.6 * open * (1 - (px / 3.4) ^ 2), -0.6)).Position
			local long = (0.8 + 2.2 * rand(i * 5.3)) * at(open * (0.4 + 0.6 * found) + 0.1 * sin(clock * 1.3 + i), 0, 1)
			Common.spike(d, top, top - V3(0, long, 0), 0.4, V3(0, 0, 0), 1)
		end
	end,
	-- a ring of points that lean in over it, like a hand that is about to close
	thorn = function(d: Draw, foot: Vector3, way: Vector3, long: number, _look: Look, i: number, clock: number)
		local inward = V3(-way.X, 0, -way.Z)
		local tip = foot + V3(0, long * 1.2, 0) + inward * long * (0.55 + 0.06 * sin(clock * 1.4 + i))
		Common.spike(d, foot - V3(0, 0.4, 0), tip, long * 0.3, inward * -long * 0.34, 1)
	end,
	sun = function(d: Draw, c: Vector3, r: number, clock: number, x: number, look: Look)
		glow(d, c + V3(0, 0, 3), r * 1.9, look.haze, x)
		-- you look down into the well
		d:disc(face(c + V3(0, 0, 1.4)), r * 1.12, look.flame:Lerp(look.deep, 0.1), x)
		d:disc(face(c + V3(0, 0, 1.2)), r * 1.03, BLACK, x)
		local n = if d.low then 4 else 7
		for k = 0, n - 1 do
			local f = 1 - (k + clock * 0.32 % 1) / n
			d:ring(face(c + V3(0, r * 0.1 * (1 - f), 1)), r * 0.98 * f ^ 0.8, r * 0.03 * f + 0.05, look.flame:Lerp(look.deep, 0.25 + 0.6 * (1 - f)), x * at(f, 0, 0.2))
		end
		-- somebody is down there, and not alone
		for i = 1, if d.low then 4 else 9 do
			local a, far = i * 2.4 + 0.3, r * (0.52 + 0.36 * rand(i * 3.7))
			local shut = (clock * (0.3 + 0.2 * rand(i * 9.1)) + rand(i * 5.1)) % 1
			watcher(d, CF(rim(c, a, far, 0.7)) * ANG(0, 0, 0.3 * sin(i * 3)), r * (0.13 + 0.09 * rand(i * 2.9)) * x, if shut < 0.06 then 0.1 else 1, look, -0.12 * sin(a), -0.08 * cos(a), x)
		end
		-- the ink climbs over the rim and falls upwards
		local m = if d.low then 5 else 11
		for i = 1, m do
			local own = clock * (0.35 + 0.2 * rand(i * 1.9)) + rand(i * 3.1)
			local a = lerp(-2.1, 2.1, (i - 0.5) / m) + 0.2 * (rand(i + floor(own) * 2.3) - 0.5)
			spout(d, rim(c, a, r * 1.06, 0.5), r * (0.42 + 0.34 * rand(i * 1.7 + floor(own))) * x, own % 1, i, look, x)
		end
	end,
	-- the floor has turned to ink. Eyes open in it and look up
	air = function(d: Draw, o: Place, look: Look)
		local on = Ease.outCubic(at(o.s, 0, 0.7))
		local wide = o.r * 2.1 * on
		d:ring(CF(0, o.y + 0.07, 0), wide + 0.35, 0.5, look.color, 0.9)
		d:disc(CF(0, o.y + 0.1, 0), wide, BLACK)
		for k = 0, 2 do -- it moves in rings
			local f = (o.clock * 0.4 + k / 3) % 1
			d:ring(CF(0, o.y + 0.13, 0), wide * (0.3 + 0.68 * f), 0.12, look.color, 0.7 * sin(pi * f))
		end
		for i = 1, if d.low then 3 else 7 do
			local a = pi + lerp(-1.35, 1.35, (i - 0.5) / 7) + 0.1 * sin(i * 4)
			local s = Ease.back(at(o.s, 0.5 + 0.12 * i, 0.8 + 0.12 * i))
			local shut = (o.clock * (0.3 + 0.2 * rand(i * 9.1)) + rand(i * 5.1)) % 1
			local size = (1.2 + 0.7 * rand(i * 2.9)) * s
			if size > 0.1 then
				-- it lies in the ink and is tilted to the camera
				watcher(d, CF(out(a, wide * (0.58 + 0.24 * (i % 2)), o.y + 0.24)) * ANG(1.05, 0, 0), size, if shut < 0.06 then 0.1 else 1, look, 0, 0.06, 1)
			end
		end
		local n = if d.low then 5 else 10
		for i = 1, n do
			local own = o.clock * (0.4 + 0.25 * rand(i * 1.9)) + rand(i * 3.3)
			local a = (i + 0.7 * rand(i + floor(own) * 1.7)) / n * 2 * pi
			local back = 0.5 + 0.5 * cos(a)
			spout(d, out(a, o.r * 1.5, o.y), (1.2 + 3.6 * back) * on, own % 1, i, look, 1)
		end
		for i = 1, if d.low then 6 else 16 do
			local f = (o.clock * (0.13 + 0.12 * rand(i * 1.3)) + rand(i * 4.3)) % 1
			local a = i * 2.4
			drop(d, out(a, o.r * (0.95 + 0.95 * rand(i * 2.7)), o.y + f * f * o.top * 1.35), (0.16 + 0.34 * rand(i * 3.1)) * math.min(1, f * 6, (1 - f) * 5) * on, 1.2 + 0.8 * f, look)
		end
	end,
}

return Well
