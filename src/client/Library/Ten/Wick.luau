--!strict
-- Snuffwick, black fire: a giant bell with a crack swings behind it, black candles, black embers.
-- Red: the ember on its wick, the only light that is left.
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
local UP = V3(0, 1, 0)

-- how wide the bell is, t = 0 at its shoulder to 1 at its lip
local function profile(t: number): number
	return 0.46 + 0.17 * t + 0.42 * t ^ 5
end
-- a bell that hangs from cf and is h high
local function bell(d: Draw, cf: CFrame, h: number, swing: number, look: Look)
	local n = if d.low then 6 else 11
	d:ball(cf * CF(0, -h * 0.13, 0), V3(h * 0.94, h * 0.34, 0.5), look.color)
	d:ball(cf * CF(0, -h * 0.135, -0.1), V3(h * 0.9, h * 0.31, 0.5), BLACK, 1, "smooth")
	d:ring(cf * CF(0, h * 0.09, 0) * ANG(pi / 2, 0, 0), h * 0.1, h * 0.04, look.color)
	local last = h * profile(0) * 0.5 * 2
	for k = 1, n do
		local t0, t1 = (k - 1) / n, k / n
		local y0, y1 = -h * (0.13 + 0.87 * t0), -h * (0.13 + 0.87 * t1)
		local w = h * profile(t1)
		d:box(cf * CF(0, (y0 + y1) / 2, -0.12), V3((last + w) * 1.0, (y0 - y1) * 1.05, 0.4), if k % 4 == 3 then COAL else BLACK, 1, "smooth")
		for side = -1, 1, 2 do
			d:beam((cf * CF(side * last, y0, 0)).Position, (cf * CF(side * w, y1, 0)).Position, h * 0.02, look.color, 1)
		end
		last = w
	end
	-- its lip, two bands of light, and the clapper that comes late
	d:box(cf * CF(0, -h * 1.0, -0.14), V3(last * 2.08, h * 0.05, 0.5), look.color)
	d:box(cf * CF(0, -h * 0.42, -0.36), V3(h * profile(0.34) * 1.96, h * 0.014, 0.1), look.color)
	d:box(cf * CF(0, -h * 0.8, -0.36), V3(h * profile(0.77) * 1.94, h * 0.014, 0.1), look.color)
	local tongue = cf * CF(0, -h * 0.9, 0.1) * ANG(0, 0, -swing * 2.4)
	d:box(tongue * CF(0, -h * 0.1, 0), V3(h * 0.03, h * 0.24, 0.2), STONE)
	d:ball(tongue * CF(0, -h * 0.23, 0), h * 0.15, look.color)
	-- the crack
	local from, to = (cf * CF(h * 0.3, -h, -0.5)).Position, (cf * CF(h * 0.1, -h * 0.36, -0.5)).Position
	d:zap(from, to, h * 0.022, look.flame, 1, 6, 0.24)
	if not d.low then
		d:zap(from:Lerp(to, 0.45), (cf * CF(h * 0.44, -h * 0.5, -0.5)).Position, h * 0.014, look.flame, 1, 3, 0.24)
	end
end
-- a flake of black fire with a pale edge
local function flake(d: Draw, cf: CFrame, s: number, look: Look)
	if s > 0.03 then
		d:box(cf, V3(1, 0.7, 0.05) * s, look.color)
		d:box(cf, V3(0.74, 0.48, 0.1) * s, BLACK, 1, "smooth")
	end
end

local Wick: Own = {
	hand = { n = 4, wide = 1.25, long = 4.4, claw = 3.6, high = 2.5, gap = 2.1 },
	heard = { { at = 1.74, word = "light" }, { at = 2.45, word = "out" } },
	-- two flames that stand upright, black inside
	eye = function(d: Draw, cf: CFrame, w: number, lid: number, look: Look, side: number, alpha: number)
		local own = cf * ANG(0, 0, side * -0.14)
		d:ball(own, V3(0.56, 1.02 * lid, 0.2) * w, look.color, alpha)
		d:ball(own * CF(0, -0.05 * w, -0.07 * w), V3(0.36, 0.72 * lid, 0.2) * w, BLACK, alpha, "smooth")
	end,
	-- a flame as tall as a man. In the middle of its black a wick stands, and on the wick the ember that sees you
	stare = function(d: Draw, mid: CFrame, open: number, x: number, y: number, found: number, beat: number, clock: number, look: Look)
		local foot = (mid * CF(0, -2.1 * open, -0.5)).Position
		local tall = 5.4 * open * (1 + 0.05 * sin(clock * 9) + 0.08 * beat)
		local sway = V3(0.35 * sin(clock * 4), 0, 0)
		d:ball(mid * CF(0, 0, -0.1), V3(5, 4 * open, 0.8), BLACK, 1, "smooth")
		glow(d, foot + V3(0, tall * 0.4, 0.4), 3.6 * open, look.haze, 0.8)
		for k, w in if d.low then { 3.2 } else { 3.2, 2.1 } do -- a flame in a flame
			local own = tall * (1.02 - 0.22 * k)
			local lift = foot + V3(0, 0.34 * k, -0.12 * k)
			for side = -1, 1, 2 do
				Common.spike(d, lift + V3(side * w * 0.2, 0, 0), lift + V3(0, own, 0) + sway, w * 0.62, V3(side * w * 0.3, 0, 0) - sway * 0.3, 1)
			end
		end
		local wick = mid * CF(x, y - 0.2, -1.25)
		d:box(wick * CF(0, -0.95 * open, 0) * ANG(0, 0, 0.12), V3(0.14, 1.7 * open, 0.12), look.color)
		local size = (lerp(0.36, 0.6, found) + 0.3 * beat + 0.04 * sin(clock * 21)) * open
		glow(d, (wick * CF(0, 0, 0.1)).Position, size * 1.25, look.red or look.hot, 0.55)
		d:ball(wick, size, look.red or look.hot)
		d:ball(wick * CF(0, 0, -size * 0.36), size * 0.42, look.hot)
	end,
	-- candles of black wax, and none of them gives light
	thorn = function(d: Draw, foot: Vector3, way: Vector3, long: number, look: Look, i: number, clock: number)
		local h, w = long * (0.42 + 0.14 * (i % 3)), 0.55 + 0.09 * long
		local lean = CF(foot) * ANG(0, 0, -way.X * 0.16)
		d:post(lean * CF(0, h / 2, 0), w, h, COAL, 1, "smooth")
		d:post(lean * CF(0, h, 0), w * 1.12, 0.14, look.color:Lerp(BLACK, 0.3), 1, "smooth")
		for k = 1, if d.low then 1 else 3 do -- wax has run down
			local a = i + k * 2.1
			local run = h * (0.24 + 0.4 * rand(i * 3 + k))
			d:ball(lean * CF(sin(a) * w * 0.48, h - run / 2, cos(a) * w * 0.48), V3(w * 0.3, run, w * 0.3), STONE, 1, "smooth")
		end
		local tip = (lean * CF(0, h, 0)).Position
		Common.wisp(d, tip + V3(0, 0.05, 0), UP + V3(0.1 * sin(clock * 2 + i), 0, 0), 1.1 + 0.24 * long, 0.5, clock, i * 3)
	end,
	sun = function(d: Draw, c: Vector3, r: number, clock: number, x: number, look: Look)
		glow(d, c + V3(0, 0, 3), r * 1.9, look.haze, x)
		-- it has dropped out of the dark, and swings on
		local swing = 0.16 * sin(clock * 1.25)
		local h = r * 2.05
		local top = c + V3(0, r * 1.16 + r * 2.4 * (1 - Ease.back(math.min(1, x))), 1.2)
		d:beam(top + V3(0, h * 0.14, 0.2), top + V3(0, h * 0.9, 0.2), h * 0.03, STONE)
		bell(d, CF(top + V3(0, h * 0.16, 0)) * ANG(0, 0, swing) * CF(0, -h * 0.16, 0), h, swing, look)
		-- every time it has swung to one side it is heard: a ring of sound
		for k = 0, 1 do
			local f = (clock * 1.25 / pi + 0.5 * k) % 1
			d:ring(Common.face(c + V3(0, -r * 0.1, 1.8)), r * (1.05 + 0.9 * f), r * 0.03, look.color, 0.5 * (1 - f) * x)
		end
	end,
	air = function(d: Draw, o: Place, look: Look)
		local on = at(o.s, 0, 0.5)
		for i = 1, if d.low then 9 else 26 do
			local own = o.clock * (0.16 + 0.14 * rand(i * 1.3)) + rand(i * 4.3)
			local f, k = own % 1, floor(own)
			local a = i * 2.4 + k + 1.4 * f * (if i % 2 == 0 then 1 else -1)
			local far = o.r * (0.8 + 1 * rand(i * 2.7 + k)) * (1 + 0.25 * sin(f * 9 + i))
			local cf = CF(out(a, far, o.y + f * o.top * 1.5)) * ANG(o.clock * 2 + i, i * 2, o.clock * 1.6 + i)
			flake(d, cf, (0.34 + 0.5 * rand(i * 3.1) ^ 2) * math.min(1, f * 8) * (1 - f) ^ 0.6 * on, look)
		end
		Common.flames(d, o, if d.low then 6 else 14)
		-- the one ember goes round it, and where it goes it is a little less dark
		local a = -o.clock * 0.9 + 2
		local p = out(a, o.r * 1.55, o.y + o.top * (0.36 + 0.1 * sin(o.clock * 1.3)))
		local size = (0.34 + 0.05 * sin(o.clock * 19)) * on
		glow(d, p, size * 3.4, look.red or look.hot, 0.8)
		d:ball(p, size, look.red or look.hot)
		d:ball(p - d.eye.LookVector * size * 0.4, size * 0.4, look.hot)
		Common.fog(d, o, look, 0.7)
	end,
}

return Wick
