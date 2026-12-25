--!strict
-- Quillflock, ravens: a white moon, a flock that circles in front of it, and drifting black feathers. No red at all.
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
local face, rim, out = Common.face, Common.rim, Common.out
local BLACK, COAL, STONE, GREY = Common.BLACK, Common.COAL, Common.STONE, Common.GREY

-- a raven that flies along -z of cf. flap: 1 = wings up, -1 = wings down
local function raven(d: Draw, cf: CFrame, s: number, flap: number, look: Look)
	if s < 0.05 then
		return
	end
	d:ball(cf, V3(0.5, 0.46, 1.5) * s, BLACK, 1, "smooth")
	d:ball(cf * CF(0, 0.13 * s, -0.78 * s), 0.46 * s, BLACK, 1, "smooth")
	d:cone(cf * CF(0, 0.1 * s, -0.95 * s) * ANG(-pi / 2, 0, 0), 0.11 * s, 0.5 * s, GREY)
	d:box(cf * CF(0, 0.02 * s, 0.95 * s), V3(0.42, 0.07, 0.8) * s, BLACK, 1, "smooth")
	for side = -1, 1, 2 do
		local arm = cf * CF(side * 0.15 * s, 0.1 * s, -0.1 * s) * ANG(0, 0, side * flap * 0.75)
		d:box(arm * CF(side * 0.62 * s, 0, 0), V3(1.25, 0.07, 0.85) * s, BLACK, 1, "smooth")
		local tip = arm * CF(side * 1.22 * s, 0, 0) * ANG(0, side * -0.3, side * (flap * 0.45 - 0.2))
		d:box(tip * CF(side * 0.66 * s, 0, 0.08 * s), V3(1.35, 0.06, 0.62) * s, COAL, 1, "smooth")
		if not d.low then -- the light of the moon on the front of its wings
			d:box(arm * CF(side * 0.62 * s, 0.02 * s, -0.44 * s), V3(1.25, 0.06, 0.06) * s, look.color)
			d:box(tip * CF(side * 0.66 * s, 0.02 * s, -0.25 * s), V3(1.3, 0.05, 0.06) * s, look.color)
		end
	end
end
-- far away only two strokes of it are left
local function speck(d: Draw, p: Vector3, s: number, tilt: number, flap: number)
	for side = -1, 1, 2 do
		d:box(CF(p) * ANG(0, 0, tilt) * ANG(0, 0, side * (0.25 + 0.5 * flap)) * CF(side * 0.5 * s, 0, 0), V3(1.05, 0.2, 0.1) * s, BLACK, 1, "smooth")
	end
	d:ball(p, V3(0.34, 0.3, 0.2) * s, BLACK, 1, "smooth")
end
local function feather(d: Draw, cf: CFrame, s: number, look: Look, alpha: number, i: number)
	d:ball(cf, V3(0.62, 0.1, 2.3) * s, if i % 4 == 0 then STONE else BLACK, alpha, "smooth")
	d:box(cf * CF(0, 0.02, 0.25 * s), V3(0.06, 0.14, 2.6) * s, look.color, alpha)
end

local Raven: Own = {
	hand = { n = 3, wide = 1.15, long = 4.4, claw = 4.4, high = 2.6, gap = 2.8 }, -- talons
	heard = { { at = 1.7, word = "wings" }, { at = 2.45, word = "caw" } },
	-- round and black, with a thin ring of light
	eye = function(d: Draw, cf: CFrame, w: number, lid: number, look: Look, side: number, alpha: number)
		d:ball(cf, V3(0.84, 0.84 * lid, 0.2) * w, look.color, alpha)
		d:ball(cf * CF(0, 0, -0.08 * w), V3(0.64, 0.64 * lid, 0.2) * w, BLACK, alpha, "smooth")
		d:ball(cf * CF(-0.12 * w - 0.02 * side, 0.13 * w * lid, -0.18 * w), 0.15 * w * lid, look.hot, alpha)
	end,
	stare = function(d: Draw, mid: CFrame, open: number, x: number, y: number, found: number, beat: number, clock: number, look: Look)
		d:ball(mid, V3(4.7, 4.6 * open, 0.9), look.color:Lerp(BLACK, 0.7), 1)
		d:ball(mid * CF(x * 0.6, y * 0.6, -0.1), V3(4.1, 4.1 * open, 0.86), look.color:Lerp(BLACK, 0.12), 1)
		-- the black in it is as big as the whole eye, and draws together when it has found you
		local wide = lerp(3.7, 2.1, found) + 0.5 * beat
		d:ball(mid * CF(x, y, -0.3), V3(wide, wide * open, 0.8), BLACK, 1, "smooth")
		d:ball(mid * CF(x - 0.55, y + 0.6 * open, -0.72), 0.46 * open, look.color, 1)
		d:ball(mid * CF(x + 0.5, y - 0.5 * open, -0.72), 0.2 * open, look.color, 1)
		-- feathers around it stand up
		local n = if d.low then 5 else 9
		for i = 1, n do
			local a = lerp(-1.5, 1.5, (i - 1) / (n - 1))
			local long = (1.3 + 0.5 * (i % 2) + 0.7 * found + 0.4 * beat) * open
			local foot, tip = V3(sin(a) * 2.1, cos(a) * 2 * open, -0.5), V3(sin(a) * (2.1 + long), cos(a) * 2 * open + cos(a * 0.6) * long, -0.7)
			Common.spike(d, (mid * CF(foot)).Position, (mid * CF(tip)).Position, 0.62, V3(0.08 * sin(clock * 3 + i), 0, 0), 1)
		end
	end,
	-- a quill as long as a spear stands in the floor
	thorn = function(d: Draw, foot: Vector3, way: Vector3, long: number, look: Look, i: number, clock: number)
		local lean = CF(foot) * ANG(0.2 * sin(i * 2.9), 0.7 * sin(i * 1.7), -way.X * 0.6 + 0.16 * sin(i * 4.3) + 0.02 * sin(clock * 2 + i))
		local own = long * 1.12
		for side = -1, 1, 2 do
			d:ball(lean * CF(side * own * 0.055, own * 0.62, 0) * ANG(0, 0, side * -0.05), V3(own * 0.15, own * 0.78, 0.2), if side == 1 then BLACK else COAL, 1, "smooth")
		end
		d:box(lean * CF(0, own * 0.48, -0.08), V3(0.1, own * 0.96, 0.12), look.color)
		if not d.low then
			for k = 1, 3 do
				d:box(lean * CF(own * 0.05, own * (0.4 + 0.13 * k), -0.1) * ANG(0, 0, -0.85), V3(own * 0.13, 0.05, 0.06), look.color)
			end
		end
	end,
	sun = function(d: Draw, c: Vector3, r: number, clock: number, x: number, look: Look)
		glow(d, c + V3(0, 0, 3), r * 1.9, look.haze, x)
		d:disc(face(c + V3(0, 0, 1.4)), r * 1.06, look.color, x)
		d:disc(face(c + V3(0, 0, 1.2)), r, look.flame:Lerp(look.deep, 0.07), x)
		for i, spot in { { 0.5, 0.62, 0.17 }, { -0.75, 0.7, 0.12 }, { 0.12, 0.8, 0.08 }, { -1.5, 0.6, 0.15 }, { 1.35, 0.72, 0.11 } } do
			d:disc(face(rim(c, spot[1], r * spot[2], 1.1 - 0.01 * i)), r * spot[3], look.color, 0.75 * x)
		end
		-- two wings as wide as the moon, feather by feather
		local n = if d.low then 4 else 8
		for side = -1, 1, 2 do
			for i = 1, n do
				local f = (i - 1) / (n - 1)
				local a = side * (lerp(0.62, 2.05, f) + 0.07 * sin(clock * 1.7 - f * 1.4))
				local tip = rim(c, a, r * lerp(1.72, 1.02, f) * x, 0.3)
				Common.spike(d, rim(c, a * 0.8, r * 0.28, 0.3), tip, r * 0.26, rim(V3(0, 0, 0), a - side * 1.2, r * 0.12, 0), 1)
			end
		end
		-- the flock
		local many = if d.low then 6 else 16
		for i = 1, many do
			local a = i * 2.4 + clock * (0.28 + 0.16 * rand(i * 1.7))
			local far = r * (0.8 + 0.85 * rand(i * 4.1))
			speck(d, rim(c, a, far, 0.8 - 1.2 * rand(i * 2.3)), r * (0.1 + 0.09 * rand(i * 3.7)) * x, -a + pi / 2 + 0.3 * sin(i), sin(clock * (8 + 3 * rand(i)) + i * 2))
		end
	end,
	air = function(d: Draw, o: Place, look: Look)
		local on = at(o.s, 0, 0.6)
		local n = if d.low then 7 else 18
		for i = 1, n do
			local f = (o.clock * (0.09 + 0.05 * rand(i * 1.3)) + rand(i * 4.3)) % 1
			local a = i * 2.4 + 0.5 * sin(o.clock * 0.7 + i)
			-- first they burst away from it, then they come down
			local far = o.r * (0.9 + 1.1 * rand(i * 2.7)) * lerp(0.4, 1, Ease.outCubic(at(o.s, 0, 0.8)))
			local cf = CF(out(a, far, o.y + (1 - f) * o.top * 1.5)) * ANG(0.5 * sin(o.clock * 1.7 + i), a + o.clock * 0.4, 0.8 * sin(o.clock * 1.3 + i * 2))
			feather(d, cf, 0.7 + 0.5 * rand(i * 3.1), look, on * math.min(1, f * 8, (1 - f) * 6), i)
		end
		local birds = if d.low then 2 else 5
		for i = 1, birds do
			local a = i / birds * 2 * pi - o.clock * (0.8 + 0.1 * (i % 2))
			local back = 0.5 + 0.5 * cos(a)
			local p = out(a, o.r * (1.75 + 0.3 * (i % 2)), o.y + o.top * (0.3 + 0.5 * rand(i * 5.3) + 0.12 * sin(o.clock + i * 2)))
			-- it looks along the circle and leans into it
			raven(d, CF(p) * ANG(0, a - pi / 2, 0) * ANG(0, 0, 0.35), lerp(0.7, 1.5, back) * on, sin(o.clock * 9 + i * 2), look)
		end
		Common.flames(d, o, if d.low then 4 else 8)
		Common.fog(d, o, look, 1)
	end,
}

return Raven
