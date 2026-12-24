--!strict
-- The last two written chapters: a giant book that falls open under the enemies and snaps shut over them, and a pen as
-- tall as a tower that writes the line a player drew.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Kit = require(ReplicatedStorage.Shared.Kit)
local DrawModule = require(ReplicatedStorage.Shared.Kit.Draw)
local Rules = require(ReplicatedStorage.Shared.Rules.Chapters)
local S = require(script.Parent.Parent.Common.Shapes)

local Ease = Kit.Ease
local rand, along = Ease.rand, DrawModule.along
local UP = S.UP
local TAU = 2 * math.pi
type Draw = DrawModule.Draw

local GOLD, PALE, DEEP = S.gold, Color3.fromHex("FFE3A0"), Color3.fromHex("9A6A1E")
local LEATHER, SPINE = Color3.fromHex("2B2436"), Color3.fromHex("3C3150")
local PAPER, EDGE, WORDS = Color3.fromHex("DCCFB2"), Color3.fromHex("B7A686"), Color3.fromHex("4A3A2C")
local DUST = Color3.fromHex("8D8494")

local function flat(at: Vector3, lift: number?): CFrame
	return CFrame.new(at + Vector3.new(0, lift or 0.12, 0))
end

-- ───────────── Open Page ─────────────

local P = Rules.page

-- One half of the book. swing 0 = upright and shut, 1 = flat on the ground. written = how much of its lines is there.
local function half(d: Draw, spine: CFrame, side: number, r: number, swing: number, written: number, glow: Color3, shine: number)
	local thick = 0.14 + 1.1 * (1 - swing)
	local wide, long = r, r * 1.86
	local cf = spine * CFrame.Angles(0, 0, side * math.rad(90 * (1 - swing))) * CFrame.new(side * wide / 2, 0, 0)
	d:box(cf * CFrame.new(side * wide * 0.015, thick * 0.35, 0), Vector3.new(wide * 1.03, thick, long * 1.05), LEATHER, 1, "cloth")
	d:box(cf * CFrame.new(0, thick * 0.95, 0), Vector3.new(wide * 0.97, thick, long * 0.97), EDGE, 1, "smooth")
	d:box(cf * CFrame.new(0, thick * 1.45, 0), Vector3.new(wide * 0.95, 0.08, long * 0.95), PAPER, 1, "smooth")
	for up = -1, 1, 2 do -- metal corners on the cover
		d:box(cf * CFrame.new(side * wide * 0.45, thick * 0.35, up * long * 0.47), Vector3.new(wide * 0.17, thick * 1.12, wide * 0.17), GOLD, 1, "metal")
	end
	local top = cf * CFrame.new(0, thick * 1.45 + 0.07, 0)
	local rows = if d.low then 6 else 11
	for i = 1, rows do
		local x = Ease.at(written, (i - 1) / rows, i / rows)
		if x > 0 then
			local width = wide * (if i % 4 == 0 then 0.42 else 0.72 + 0.08 * rand(i * 3 + side)) * x
			local z = (i - (rows + 1) / 2) / rows * long * 0.84
			d:box(top * CFrame.new(-wide * 0.4 + width / 2, 0, z), Vector3.new(width, 0.05, long * 0.014), WORDS, 0.8, "smooth")
		end
	end
	if shine > 0 then
		for up = -1, 1, 2 do
			d:box(top * CFrame.new(0, 0.02, up * long * 0.452), Vector3.new(wide * 0.9, 0.06, 0.22), glow, shine)
		end
		d:box(top * CFrame.new(side * wide * 0.448, 0.02, 0), Vector3.new(0.22, 0.06, long * 0.9), glow, shine)
	end
end

-- A clock without numbers lies over both pages. Its hands crawl.
local function clock(d: Draw, floor: CFrame, r: number, t: number, open: number, glow: Color3)
	local at = floor * CFrame.new(0, 0.42, 0)
	local arc = 360 * open
	d:ring(at, r * 0.8, 0.55, DEEP, 1, arc)
	d:ring(at * CFrame.new(0, 0.03, 0), r * 0.78, 0.28, glow, 1, arc)
	d:ring(at, r * 0.52, 0.2, DEEP, 1, arc)
	for i = 1, 12 do
		if i / 12 <= open then
			local big = i % 3 == 0
			local cf = at * CFrame.Angles(0, -i / 12 * TAU, 0) * CFrame.new(0, 0.02, -r * 0.69)
			d:box(cf, Vector3.new(if big then 0.7 else 0.32, 0.06, r * (if big then 0.13 else 0.08)), if big then GOLD else DEEP, 1, "smooth")
		end
	end
	for i, hand in { { 0.62, 0.5, 0.42 }, { 0.42, 0.75, 0.09 } } do
		local tick = t * hand[3] + 0.05 * math.sin(t * 5) -- it wants to go on, but time holds it
		local cf = at * CFrame.new(0, 0.05 * i, 0) * CFrame.Angles(0, -tick - i * 2, 0)
		d:box(cf * CFrame.new(0, 0, -r * hand[1] * open / 2), Vector3.new(hand[2], 0.08, r * hand[1] * open), LEATHER, 1, "smooth")
		d:box(cf * CFrame.new(0, 0.05, -r * hand[1] * open / 2), Vector3.new(hand[2] * 0.35, 0.06, r * hand[1] * open * 0.92), glow, 1)
	end
	d:ball(at * CFrame.new(0, 0.1, 0), Vector3.new(2, 0.4, 2), GOLD, 1, "metal")
end

-- c.skip = how many seconds ago the server began it
local function page(d: Draw, begun: number, c: S.Cast)
	local t = begun + (c.skip or 0)
	local r, glow = P.radius, c.color.glow
	local floor = CFrame.new(c.to) * c.root.Rotation
	local shut, slam = P.open + P.lie, P.open + P.lie + P.shut
	local fall = Ease.inQuad(Ease.at(t, 0, P.open * 0.45))
	local late = t - slam
	local swing = if t < shut then Ease.back(Ease.at(t, P.open * 0.45, P.open)) else 1 - Ease.inCubic(Ease.at(t, shut, slam))
	local size = 1 - Ease.inCubic(Ease.at(late, 0.25, 0.6))
	if t < P.open then
		d:disc(flat(c.to, 0.08), r * 0.6 * fall, S.ink, 0.5 * fall)
	end
	if size > 0.02 then
		local spine = floor * CFrame.new(0, 34 * (1 - fall) + (if late > 0 then 1.2 * Ease.bump(math.min(1, late * 5)) else 0), 0)
		local written = Ease.at(t, P.open, P.open + 2.2)
		local shine = if t < shut then 0.55 + 0.35 * math.sin(t * 3) else 1
		for side = -1, 1, 2 do
			half(d, spine, side, r * size, swing, written, glow, shine * Ease.at(t, P.open, P.open + 0.4))
		end
		d:box(spine * CFrame.new(0, 0.1 + r * size * 0.5 * (1 - math.min(1, swing)) * 0.06, 0), Vector3.new(1.2 + 1.6 * (1 - math.min(1, swing)), 0.5, r * 1.95 * size), SPINE, 1, "cloth")
	end
	local lies = Ease.at(t, P.open, P.open + 0.5) * (1 - Ease.at(t, shut - 0.15, shut + 0.1))
	if lies > 0 then
		clock(d, floor, r, t, lies, glow)
		d:motes(floor, t * 0.35, { n = if d.low then 6 else 14, radius = r * 0.9, height = 9, color = PALE, size = 0.34, period = 2.4, seed = c.seed, alpha = lies, spin = 0.2 })
	end
	S.wave(d, flat(c.to, 0.14), Ease.at(t, P.open * 0.9, P.open + 0.55), r * 0.8, r * 1.5, 2.4, DUST, 1, S.ink)
	if late <= 0 then
		return
	end
	-- the slam
	local heart = c.to + UP * r * 0.5
	local flash = Ease.at(late, 0, 0.24)
	S.split(d, c, 1.4 * (1 - flash), 0.7 * (1 - flash), function(off, color, alpha)
		S.star(d, c, heart + off, r * 1.25 * Ease.outQuint(flash), color, alpha, 0.2, 10, 0.06)
	end)
	S.star(d, c, heart, r * 1.05 * Ease.outQuint(flash), S.white, 1 - flash, 0.2, 10, 0.08, GOLD)
	S.wave(d, flat(c.to), Ease.at(late, 0, 0.6), 3, r * 1.7, 3, GOLD, 1, S.ink)
	S.wave(d, flat(c.to, 0.2), Ease.at(late, 0.08, 0.7), 2, r * 1.3, 1.6, glow, 1, DEEP)
	S.scraps(d, heart, late, { n = if d.low then 10 else 22, seed = c.seed, speed = 34, up = 16, size = 1.5, life = 1.1, color = S.paper, color2 = GOLD })
	d:light(heart, glow, r * 2, 1.4 * (1 - Ease.at(late, 0, 0.5)))
end

-- ───────────── The Pen ─────────────

local STAY = 0.9 -- seconds the written line lies there

type Way = { points: { Vector3 }, steps: { number }, long: number }

local function wayOf(points: { Vector3 }): Way
	local steps, long = { 0 }, 0
	for i = 2, #points do
		long += (points[i] - points[i - 1]).Magnitude
		steps[i] = long
	end
	return { points = points, steps = steps, long = long }
end

-- The place on the way after so many studs, and where it leads.
local function on(way: Way, studs: number): (Vector3, Vector3)
	local points, steps = way.points, way.steps
	local i = 2
	while i < #points and steps[i] < studs do
		i += 1
	end
	local a, b = points[i - 1], points[i]
	local gap = steps[i] - steps[i - 1]
	local k = if gap > 0 then math.clamp((studs - steps[i - 1]) / gap, 0, 1) else 0
	local dir = b - a
	return a:Lerp(b, k), if dir.Magnitude > 0.01 then dir.Unit else Vector3.new(0, 0, -1)
end

-- Wet ink from one place on the way to another: a coloured rim, the ink, and light on it.
local function stroke(d: Draw, way: Way, from: number, to: number, width: number, rim: Color3, light: Color3, shine: number)
	if to - from < 0.1 or width < 0.05 then
		return
	end
	local function piece(a: Vector3, b: Vector3)
		local gap = (b - a).Magnitude
		if gap > 0.05 then
			local cf = CFrame.lookAt((a + b) / 2, b)
			d:box(cf * CFrame.new(0, 0.08, 0), Vector3.new(width * 1.24, 0.08, gap + width * 0.8), rim, 1)
			d:box(cf * CFrame.new(0, 0.15, 0), Vector3.new(width, 0.1, gap + width * 0.6), S.ink, 1, "smooth")
			d:box(cf * CFrame.new(width * 0.24 * (1 - shine), 0.22, 0), Vector3.new(width * (0.08 + 0.16 * shine), 0.06, gap), light, 0.35 + 0.65 * shine)
		end
	end
	local last = (on(way, from))
	for i, step in way.steps do
		if step > from and step < to then
			piece(last, way.points[i])
			last = way.points[i]
		end
	end
	piece(last, (on(way, to)))
end

-- The pen: a golden nib, a dark holder with rings, and a long feather that bends behind the movement.
local function pen(d: Draw, tip: Vector3, lean: Vector3, t: number, color: any, size: number)
	local cf = along(tip, UP + lean)
	local function part(y: number): CFrame
		return cf * CFrame.new(0, y * size, 0)
	end
	d:cone(part(4) * CFrame.Angles(math.pi, 0, 0), 1.15 * size, 4 * size, GOLD, 1)
	d:cone(part(4.02) * CFrame.Angles(math.pi, 0, 0), 0.5 * size, 4.5 * size, color.glow, 1)
	d:post(part(4.5), 2.5 * size, 1 * size, DEEP, 1, "metal")
	d:post(part(8), 1.9 * size, 6.4 * size, LEATHER, 1, "smooth")
	d:post(part(6.4), 2.2 * size, 0.5 * size, GOLD, 1, "metal")
	d:post(part(11.1), 2.2 * size, 0.6 * size, GOLD, 1, "metal")
	local rows = if d.low then 6 else 11
	for i = 1, rows do
		local f = (i - 0.5) / rows
		local bend = CFrame.Angles(math.sin(t * 7 - f * 3) * 0.05 * f, 0, 0) * CFrame.new(0, 0, 3.2 * f * f * size)
		local quill = part(11.4 + 14 * f) * bend
		local wide = 3.4 * size * math.sin(math.pi * (0.16 + 0.8 * f)) ^ 0.7
		d:box(quill, Vector3.new(0.34 * size * (1.2 - f), 14 / rows * size * 1.1, 0.34 * size), PALE, 1, "smooth")
		for side = -1, 1, 2 do
			d:box(quill * CFrame.Angles(0, 0, side * -0.62) * CFrame.new(side * wide * 0.5, 0, 0), Vector3.new(wide, 14 / rows * size * 0.8, 0.16 * size), if i % 4 == 0 then color.main else SPINE, 1, "smooth")
		end
	end
end

-- A thorn of ink: black outside, the colour of the book deep inside.
local function thorn(d: Draw, c: S.Cast, at: Vector3, width: number, high: number, lean: number, dir: Vector3)
	local main: Color3 = c.color.main
	S.spike(d, c, at, width, high, lean, dir, S.ink, main:Lerp(S.ink, 0.62), main:Lerp(S.ink, 0.12), 1)
end

-- Ink thrown up where the pen has just been.
local function splash(d: Draw, c: S.Cast, at: Vector3, late: number, seed: number)
	local x = Ease.at(late, 0, 0.55)
	if x <= 0 or x >= 1 then
		return
	end
	local high = 7 * Ease.outQuint(math.min(1, x * 2.6)) * (1 - Ease.inQuad(Ease.at(x, 0.45, 1)))
	for i = 1, if d.low then 2 else 3 do
		local dir = Vector3.new(math.cos(seed + i * 2.1), 0, math.sin(seed + i * 2.1))
		thorn(d, c, at + dir * 0.9, 1.9, high * (1 - 0.18 * i), 0.4, dir)
	end
	d:sparks(at + UP, late, { n = 5, seed = seed, color = S.ink, color2 = c.color.main, speed = 22, spread = 0.8, gravity = 55, size = 0.8, life = 0.55, mat = "smooth" })
end

-- What a closed line does: ink runs in from the rim, a sign burns in it, and all of it goes up.
local function seal(d: Draw, t: number, c: S.Cast, plan: any)
	local at, r = plan.at :: Vector3, plan.radius :: number
	local fill = Ease.at(t, plan.from, plan.due)
	local late = t - plan.due
	if fill <= 0 then
		return
	end
	local fade = 1 - Ease.at(late, 0.7, STAY + 0.5)
	d:ring(flat(at, 0.1), r, r * Ease.inQuad(fill), S.ink, 0.92 * fade)
	S.glyph(d, flat(at, 0.24), r * 0.86, if late > 0 then S.white else c.color.glow, fade, t * 2, fill, 5)
	if late <= 0 then
		return
	end
	local flash = Ease.at(late, 0, 0.25)
	S.split(d, c, 1.3 * (1 - flash), 0.7 * (1 - flash), function(off, color, alpha)
		S.star(d, c, at + UP * 5 + off, r * 1.5 * Ease.outQuint(flash), color, alpha, 0.35, 10, 0.06)
	end)
	S.star(d, c, at + UP * 5, r * 1.25 * Ease.outQuint(flash), S.white, 1 - flash, 0.35, 10, 0.08, c.color.main)
	S.wave(d, flat(at), Ease.at(late, 0, 0.55), r * 0.4, r * 1.9, 2.6, c.color.main, 1, S.ink)
	local up = Ease.outQuint(Ease.at(late, 0, 0.25)) * (1 - Ease.inQuad(Ease.at(late, 0.6, 1.1)))
	local n = if d.low then 6 else 11
	for i = 1, n do
		local a = i / n * TAU + rand(c.seed + i) * 0.4
		local dir = Vector3.new(math.cos(a), 0, math.sin(a))
		thorn(d, c, at + dir * r * (0.45 + 0.4 * rand(c.seed + i * 3)), 3, (8 + 7 * rand(c.seed + i * 5)) * up, 0.35, dir)
	end
	d:light(at + UP * 5, c.color.glow, r * 3, 1.3 * fade)
end

local function writing(d: Draw, begun: number, c: S.Cast)
	local t, script = begun + (c.skip or 0), c.script :: Rules.Script
	local way: Way = c.way or wayOf(c.points)
	c.way = way
	local drop, done = Rules.pen.drop, script.ends
	local now = math.clamp((t - drop) * Rules.pen.speed, 0, way.long)
	local after = t - (if script.seal then script.seal.at else done)
	local width = 2.3 * (1 - Ease.inQuad(Ease.at(after, STAY, STAY + 0.6)))
	-- a thin line shows where it will write
	if t < done then
		for i = 2, #way.points do
			local a, b = way.points[i - 1] + UP * 0.1, way.points[i] + UP * 0.1
			if way.steps[i] > now and Ease.at(t, 0, 0.25) * #way.points >= i - 1 then
				d:beam(a:Lerp(b, 0.12), a:Lerp(b, 0.88), 0.28, PALE, 0.9)
			end
		end
	end
	stroke(d, way, 0, now, width, c.color.main, c.color.glow, Ease.at(after, -0.1, 0.15))
	for i, blow in script.blows do
		splash(d, c, Vector3.new(c.middle.X + blow.x, c.to.Y, c.middle.Z + blow.z), t - blow.at, c.seed + i * 1.9)
	end
	local tip, dir = on(way, now)
	local away = Ease.inCubic(Ease.at(t, done + 0.05, done + 0.6))
	local fall = Ease.inCubic(Ease.at(t, 0, drop))
	if t < drop then
		d:ring(flat(tip, 0.12), 7 - 5 * fall, 0.5, c.color.glow, fall)
	end
	S.blot(d, way.points[1], 3.6 * Ease.outQuint(Ease.at(t, drop, drop + 0.25)) * (width / 2.3), S.ink, 1, c.seed, 7)
	if away < 1 then
		local high = 46 * (1 - fall) + 40 * away
		pen(d, tip + UP * (0.2 + high) - dir * 14 * (1 - fall), dir * -0.42 + UP * 0.1, t, c.color, 1 - 0.7 * away)
	end
	if script.seal then
		local spot = script.seal
		seal(d, t, c, { at = Vector3.new(c.middle.X + spot.x, c.to.Y, c.middle.Z + spot.z), radius = spot.radius, from = done - 0.05, due = spot.at })
	end
end

return {
	["chapter.page"] = {
		length = P.open + P.lie + P.shut + 1.1, draw = page,
		cues = { { 0, "sound", "book.open" }, { P.open, "shake", 0.45 }, { P.open + P.lie, "sound", "book.close" }, { "hit", "sound", "hit.land.big" }, { "hit", "shake", 0.8 }, { "hit", "split", 0.5 } },
	},
	["chapter.pen"] = {
		length = function(c: S.Cast): number
			return c.hit + STAY + 0.6
		end,
		draw = writing,
		cues = { { Rules.pen.drop, "sound", "ink.stroke" }, { Rules.pen.drop, "shake", 0.35 }, { "hit", "sound", "ink.burst" }, { "hit", "shake", 0.6 } },
	},
}
