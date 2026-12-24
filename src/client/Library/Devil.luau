--!strict
-- What only a devil brings: eyes in the dark shelves, a tear in the air and the hands that open it, broken ground,
-- a black sun, and the chains on its grimoire. Show.luau says when, this file says how it looks. No instances here.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Shared
local Kit = require(Shared.Kit)
local Theme = require(Shared.Theme)
local Bits = require(script.Parent.Bits)
local Set = require(script.Parent.Set)

local Ease = Kit.Ease
type Draw = Kit.Draw

local V3, CF, ANG = Vector3.new, CFrame.new, CFrame.Angles
local sin, cos, pi, rand = math.sin, math.cos, math.pi, Ease.rand
local at, lerp = Ease.at, Ease.lerp
local WHITE = Theme.Color.white
local BLACK, COAL, IRON = Theme.hex("07030A"), Theme.hex("241019"), Theme.hex("1A0D14")
local PAGE, OLD = Theme.Color.parchment, Theme.Color.oldPage
local HOT = Theme.hex("FFD9A8") -- the hottest edge of everything
local FLAME = Theme.hex("FFA63D")

local Devil = {}
Devil.Black = BLACK

Devil.Beats = { 1.5, 2.15, 2.7, 3.15 } -- heartbeats, in seconds of the dread. They come faster and faster
Devil.Dark = 1.25 -- the last light has gone out, and the wing turns while nobody can see it
Devil.Crush, Devil.Crack, Devil.Grip, Devil.Rip = 0.26, 0.36, 0.76, 1.02 -- in seconds of the tear
Devil.Jump, Devil.Slam = 0.2, 1.05 -- in seconds of the climb
Devil.Rear = 0.13 -- a beast with a roar in its entrance starts it this long before its colour comes: it rears up first, and comes down on the beat
Devil.Chord = 1.74 -- how far into its fanfare the last chord comes. It has to fall on the roar
Devil.Snaps = { 0.8, 1.12, 1.4, 1.62 } -- the four chains, in seconds of the gift
Devil.Open = 1.8 -- its grimoire opens

-- 1 on a heartbeat, gone a moment later
function Devil.beat(t: number): number
	local most = 0
	for _, time in Devil.Beats do
		if t >= time then
			most = math.max(most, math.exp(-(t - time) * 7))
		end
	end
	return most
end

-- ───────────────────────── the dark ─────────────────────────
-- Pairs of eyes between the books. First one pair, then a few, then the whole tower looks at the vessel.
function Devil.eyes(d: Draw, t: number, clock: number, color: Color3, alpha: number)
	local n = if d.low then 13 else 40
	local wide = 1 + 0.3 * Devil.beat(t)
	for i = 1, n do
		local s = t - (if i == 1 then 1.05 elseif i <= 5 then 1.4 + i * 0.1 else 2.0 + rand(i * 3.7) * 0.8)
		if s > 0 then
			local shut = (clock * (0.35 + 0.25 * rand(i * 9.1)) + rand(i * 5.1)) % 1 < 0.05
			local lid = math.max(0.05, Ease.back(at(s, 0, 0.16)) * (if shut then 0.08 else 1) * wide)
			local size = if i <= 5 then 2.5 - i * 0.22 else 0.8 + 1.5 * rand(i * 2.9) ^ 2
			local a = if i <= 5 then ({ -0.3, 0.42, -0.72, 0.1, 0.8 })[i] else lerp(-1.45, 1.45, (i - 5.5) / (n - 5)) + (rand(i * 1.3) - 0.5) * 0.12
			local y = if i <= 5 then ({ 25, 14, 9, 41, 33 })[i] else 2 + 66 * rand(i * 7.3)
			local place = CF(sin(a) * (Set.Radius - 1.4), y, cos(a) * (Set.Radius - 1.4)) * ANG(0, a, 0)
			for side = -1, 1, 2 do
				local eye = place * CF(side * 1.75 * size, 0, 0) * ANG(0, 0, side * 0.36)
				d:ball(eye, V3(2.8, 1.5 * lid, 0.5) * size, color:Lerp(HOT, 0.15 + 0.35 * rand(i * 4.4)), alpha)
				d:ball(eye * CF(0, 0, -0.3 * size), V3(0.44, 1.3 * lid, 0.4) * size, BLACK, alpha, "smooth")
			end
		end
	end
end

-- One big eye opens in the ink and finds the camera. root = the vessel
function Devil.stare(d: Draw, root: CFrame, t: number, clock: number, color: Color3)
	local open = Ease.back(at(t, 1.75, 1.95)) * (if t > 2.45 and t < 2.55 then 0.1 else 1)
	if open < 0.02 then
		return
	end
	local beat = Devil.beat(t)
	-- it looks around first, then straight at you
	local look = Ease.smooth(at(t, 2.3, 2.5))
	local x, y = lerp(0.95, 0, look) + sin(clock * 9) * 0.03, lerp(0.35, 0, look)
	local eye = root * CF(0, 5.3, -3.05)
	d:ball(eye * CF(0, 0, 0.15), V3(6.1, 4.3 * open, 0.8), COAL, 1, "smooth")
	d:ball(eye, V3(5.3, 3.5 * open, 0.9), color, 1)
	d:ball(eye * CF(x, y * open, -0.16), V3(3, 3 * open, 0.8), color:Lerp(HOT, 0.75), 1)
	d:ball(eye * CF(x, y * open, -0.36), V3(lerp(1.5, 0.5, look) + 0.5 * beat, 2.8 * open, 0.8), BLACK, 1, "smooth")
	d:ball(eye * CF(x - 0.62, 0.72 * open, -0.72), 0.5 * open, WHITE, 1)
	d:light((root * CF(0, 5.3, -9)).Position, color, 26, 0.9 + 1.4 * beat)
end

-- what a heartbeat does to the air around the vessel
function Devil.pulse(d: Draw, mid: Vector3, t: number, color: Color3)
	for i, time in Devil.Beats do
		local x = at(t, time, time + 0.55)
		if x > 0 and x < 1 then
			d:ring(CF(mid) * ANG(pi / 2, 0, 0), 4 + (14 + i * 4) * Ease.outCubic(x), 1.1 * (1 - x) + 0.05, color, 0.9 * (1 - x))
			d:ring(CF(0, Set.BookTop + 0.3, 0), 4 + (10 + i * 3) * Ease.outCubic(x), 0.9 * (1 - x) + 0.05, color, 0.8 * (1 - x))
		end
	end
end

-- the vessel folds into a single point
function Devil.crush(d: Draw, mid: Vector3, t: number, color: Color3)
	local x = at(t, 0, Devil.Crush)
	if x >= 1 then
		-- what is left of it: one spark that waits
		local s = at(t, Devil.Crush, Devil.Crack)
		if s < 1 then
			d:ball(mid, 0.5 + 0.3 * s, WHITE, 1)
		end
		return
	end
	local r = 5.4 * (1 - Ease.inQuad(x)) + 0.3
	d:ball(mid, V3(r * 2, r * 2.3, r * 2), BLACK, 1, "smooth")
	d:ring(CF(mid) * ANG(pi / 2, 0, 0), r * 1.5 + 9 * (1 - x), 0.5, color, x)
	local n = if d.low then 12 else 30
	for i = 1, n do
		local a, b = rand(i * 3.9) * 2 * pi, (rand(i * 6.1) - 0.5) * 2.4
		local dir = V3(sin(a) * cos(b), sin(b), cos(a) * cos(b))
		local far = lerp(9 + 13 * rand(i * 2.3), 0.6, Ease.inQuad(x))
		d:beam(mid + dir * far, mid + dir * (far + 3.6 * (1 - x) + 0.5), 0.24, if i % 3 == 0 then HOT else color, 1)
	end
end

-- ───────────────────────── the tear ─────────────────────────
export type Edge = { left: { Vector3 }, right: { Vector3 }, n: number }

-- The outline of the tear. open = how much of its height is there, wide = half its width in the middle.
function Devil.edge(low: boolean, open: number, wide: number, z: number, clock: number): Edge
	local n = if low then 9 else 15
	local left, right = {}, {}
	for k = 0, n do
		local f = 0.36 + (k / n - 0.36) * open -- it starts at the height of a chest and runs both ways
		local body = math.max(0, sin(pi * math.clamp(f, 0, 1))) ^ 0.75
		local w = wide * body * (0.86 + 0.28 * rand(k * 2.1)) + 0.12
		local rough = math.min(1, w / 2.5)
		local mid = (rand(k * 5.7) - 0.5) * lerp(3.4, 1.4, math.min(1, wide / 5)) * (0.4 + 0.6 * body)
		local y = -1 + 45 * f
		local shiver = sin(clock * 31 + k * 2.1) * 0.12
		left[k + 1] = V3(mid + w + (rand(k * 3.3) - 0.4) * 2.4 * rough + shiver, y, z)
		right[k + 1] = V3(mid - w - (rand(k * 7.9) - 0.4) * 2.4 * rough + shiver, y, z)
	end
	return { left = left, right = right, n = n }
end

-- heat 1 = the hole itself glows, so that whatever stands before it is a black shape
function Devil.tear(d: Draw, edge: Edge, wide: number, clock: number, color: Color3, heat: number)
	local open = math.min(1, wide / 4)
	local inside = BLACK:Lerp(color, 0.62 * heat)
	for k = 1, edge.n do
		local l0, l1, r0, r1 = edge.left[k], edge.left[k + 1], edge.right[k], edge.right[k + 1]
		local mid, high = (l0 + l1 + r0 + r1) / 4, l1.Y - l0.Y
		local w = (l0.X + l1.X - r0.X - r1.X) / 2
		if w > 0.6 then
			-- light behind the hole, and the dark itself
			d:box(CF(mid + V3(0, 0, 0.9)), V3(w + 7, high * 1.02, 0.2), color, 0.13 * open)
			d:box(CF(mid + V3(0, 0, 0.6)), V3(w + 2.6, high * 1.02, 0.2), color:Lerp(BLACK, 0.35), 0.75 * open)
			d:box(CF(mid), V3(w * 0.98, high * 1.03, 0.5), inside, 1, if heat > 0.02 then "neon" else "smooth")
		end
		for side, pair in { { l0, l1 }, { r0, r1 } } do
			local s = if side == 1 then 1 else -1
			local a, b = pair[1], pair[2]
			d:beam(a, b, 0.5, HOT:Lerp(WHITE, 0.4), 1)
			d:beam(a, b, 1.25, color, 0.6)
			if open > 0.2 then
				-- the air is a page: its torn edge curls towards you
				local size = (1.6 + 2.6 * rand(k * 4.1 + side)) * open
				local flap = CF((a + b) / 2 + V3(0, 0, -0.3)) * ANG(0, s * (0.9 + 0.25 * sin(clock * 3 + k)), (rand(k * 6.3 + side) - 0.5) * 0.5)
				d:box(flap * CF(s * size * 0.5, 0, 0), V3(size, high * (0.75 + 0.4 * rand(k * 2.7)), 0.14), if k % 2 == 0 then PAGE else OLD, 1, "smooth")
				d:box(flap * CF(s * 0.2, 0, -0.06), V3(0.7, high * 0.95, 0.16), BLACK, 1, "smooth")
			end
		end
	end
end

-- two eyes in the hole, before anything else of it can be seen
function Devil.lurk(d: Draw, at3: Vector3, open: number, size: number, color: Color3)
	if open < 0.02 then
		return
	end
	for side = -1, 1, 2 do
		local eye = CF(at3 + V3(side * 1.7 * size, 0, 0)) * ANG(0, 0, side * -0.42)
		d:ball(eye, V3(2.5, 1.15 * open, 0.4) * size, color, 1)
		d:ball(eye * CF(0, 0, -0.16 * size), V3(1.5, 0.9 * open, 0.3) * size, color:Lerp(HOT, 0.8), 1)
		d:ball(eye * CF(0, 0, -0.3 * size), V3(0.3, 1.0 * open, 0.3) * size, BLACK, 1, "smooth")
	end
end

-- Four fingers with claws reach around each edge and pull. grip 0 = still inside
function Devil.hands(d: Draw, edge: Edge, grip: number, clock: number, color: Color3)
	if grip <= 0 then
		return
	end
	local function limb(a: Vector3, b: Vector3, w: number)
		d:ball(Kit.Draw.along((a + b) / 2, b - a), V3(w, (b - a).Magnitude * 1.3, w), COAL, 1, "smooth")
	end
	for side, points in { edge.left, edge.right } do
		local s = if side == 1 then 1 else -1
		local k = math.floor(edge.n * (if side == 1 then 0.5 else 0.38)) + 1
		local hold = points[k]
		local strain = sin(clock * 27 + side) * 0.12 * grip
		for j = 1, 4 do
			local g = Ease.back(at(grip, (j - 1) * 0.12, 0.55 + (j - 1) * 0.12))
			if g > 0.02 then
				-- each finger lies on its own piece of the edge
				local y = hold.Y + (2.5 - j) * 2.15
				local i = math.clamp(k + (if y > hold.Y then 1 else 0), 2, edge.n + 1)
				local under, over = points[i - 1], points[i]
				local x = lerp(under.X, over.X, at(y, under.Y, over.Y)) + strain
				local long = if j == 2 or j == 3 then 1.15 else 0.92
				local base = V3(x - s * 1.6, y, hold.Z - 0.2)
				local knuckle = base:Lerp(V3(x + s * 1.1, y + 0.5, hold.Z - 2.4), g)
				local tip = base:Lerp(V3(x + s * 4 * long, y - 0.1, hold.Z - 1.9), g)
				limb(base, knuckle, 1.75)
				limb(knuckle, tip, 1.5)
				local claw = (V3(s * 0.8, -0.42, 0.35)).Unit
				d:cone(Kit.Draw.along(tip - claw * 0.3, claw), 0.62 * g, 3.1 * g, color:Lerp(HOT, 0.3))
			end
		end
		local palm = V3(hold.X - s * 1.3 + strain, hold.Y - 0.2, hold.Z - 0.3)
		d:ball(CF(palm) * ANG(0, 0, s * 0.1), V3(3 * math.min(1, grip * 3), 8.4, 2.4), COAL, 1, "smooth")
	end
end

-- ───────────────────────── on the ground ─────────────────────────
-- It lands: the page breaks and burns along the cracks. s = seconds since then
function Devil.ground(d: Draw, s: number, clock: number, color: Color3, calm: boolean)
	if s < 0 then
		return
	end
	local mid = V3(0, Set.BookTop + 0.16, 0)
	local n = if d.low then 6 else 9
	local far = Ease.outCubic(at(s, 0, 0.3))
	local glow = 0.75 + (if calm then 0 else 0.25 * sin(clock * 5))
	for i = 1, n do
		local a = (i + rand(i * 3.1) * 0.6) / n * 2 * pi
		local last = mid
		for k = 1, 3 do
			local f = k / 3
			if far > (k - 1) / 3 then
				local q = a + (rand(i * 5.3 + k) - 0.5) * 0.75 * (1.2 - f * 0.5)
				local r = lerp(1, 11.2, f * math.min(1, far * 3 / k))
				local p = mid + V3(sin(q) * r * 1.12, 0, -cos(q) * r * 0.76)
				d:beam(last, p, 0.95 - f * 0.55, HOT:Lerp(color, f * 0.6), 1)
				d:beam(last, p, 2.3 - f * 1.1, color, 0.3 * glow)
				last = p
			end
		end
		if s > 0.12 then
			-- fire stands where the cracks end, low in front and high behind
			local back = 0.5 - 0.5 * cos(a)
			Bits.flame(d, last - V3(0, 0.2, 0), (0.5 + 1.7 * back) * Ease.back(at(s, 0.12 + i * 0.03, 0.4 + i * 0.03)), clock, i, V3(), 0, { main = color, light = color:Lerp(FLAME, 0.75), deep = color, glow = color })
		end
	end
	if s < 1.5 then
		for k = 0, 2 do
			local x = at(s, k * 0.09, 0.6 + k * 0.14)
			d:ring(CF(0, Set.BookTop + 0.4 + k * 0.5, 0), 3 + (34 - k * 7) * Ease.outCubic(x), 2.4 * (1 - x) + 0.05, if k == 1 then HOT else color, 1 - x)
		end
		d:sparks(mid, s, { n = 30, seed = 31, color = COAL, color2 = BLACK, speed = 34, spread = 0.8, gravity = 62, size = 1.5, life = 1.3, kind = "box", mat = "stone" })
		d:sparks(mid, s, { n = 44, seed = 33, color = color, color2 = HOT, speed = 46, spread = 0.9, gravity = 30, drag = 1.6, size = 0.6, long = 4, life = 1.1 })
		d:sparks(mid, s, { n = 18, seed = 35, color = PAGE, color2 = OLD, speed = 27, spread = 0.8, gravity = 17, size = 1.6, life = 1.5, kind = "box", mat = "smooth" })
	end
end

-- A black sun with horns stands behind it instead of a halo.
function Devil.sun(d: Draw, mid: CFrame, r: number, clock: number, x: number, color: Color3)
	if x <= 0 then
		return
	end
	local size = r * Ease.back(x)
	-- fire runs around the rim
	local n = if d.low then 14 else 34
	for i = 1, n do
		local a = i / n * 2 * pi + clock * 0.12
		local long = r * (0.22 + 0.3 * rand(i * 3.7)) * (0.8 + 0.3 * sin(clock * 6 + i * 1.9)) * x
		d:cone(mid * ANG(0, a, 0) * CF(0, -0.3, -size * 0.97) * ANG(-pi / 2, 0, 0) * ANG(0, 0, 0.22 * sin(clock * 3 + i)), r * 0.075, long, if i % 3 == 0 then HOT:Lerp(color, 0.35) else color, 0.95 * x)
	end
	-- two horns grow out of its rim, swing out wide and close again above it. Coal at the root, red hot at the tip
	local bends = if d.low then 5 else 9
	for side = -1, 1, 2 do
		local last: Vector3? = nil
		for k = 0, bends do
			local f = k / bends * x
			local g = 1 - f
			local p = (mid * CF(side * size * (g * g * 0.62 + 2 * g * f * 1.95 + f * f * 1.12), -0.9, -size * (g * g * 0.62 + 2 * g * f * 0.62 + f * f * 1.62))).Position
			if last then
				local wide = r * lerp(0.4, 0.05, f)
				local own = COAL:Lerp(color, f * f)
				-- long lumps that lie half inside each other look like one smooth horn
				local long = (p - last).Magnitude * 1.4 + wide * 0.8
				d:ball(Kit.Draw.along((last + p) / 2 + V3(0, 0, 0.7), p - last), V3(wide * 1.22, long * 1.05, wide * 0.6), color, 1)
				d:ball(Kit.Draw.along((last + p) / 2, p - last), V3(wide, long, wide), own, 1, if f > 0.7 then "neon" else "smooth")
			end
			last = p
		end
	end
	-- the devil is as black as coal, so its sun burns: white hot at the edge, dark behind that, and brightest right behind its back
	local pulse = if d.low then 1 else 1 + 0.03 * sin(clock * 2.6)
	d:disc(mid * CF(0, 0.6, 0), size * 1.04, HOT:Lerp(color, 0.35), x)
	d:disc(mid * CF(0, 0.3, 0), size * 0.95, color:Lerp(BLACK, 0.62), x)
	d:disc(mid * CF(0, 0, 0), size * 0.8 * pulse, color:Lerp(BLACK, 0.12), x)
	d:disc(mid * CF(0, -0.3, 0), size * 0.62 * pulse, FLAME:Lerp(color, 0.35), x)
	d:ring(mid * CF(0, -0.8, 0) * ANG(0, clock * 0.5, 0), size * 1.3, 0.24, color, x, 250)
	d:ring(mid * CF(0, -0.8, 0) * ANG(0, -clock * 0.36, 0), size * 0.8, 0.2, color, x, 300)
	-- long beams of dark light turn behind it
	local spokes = if d.low then 6 else 14
	for i = 1, spokes do
		local a = i / spokes * 2 * pi + clock * 0.09 * (if i % 2 == 0 then 1 else -0.7)
		local long = (34 + 16 * rand(i * 5.9)) * x
		d:cone(mid * CF(0, 14, 0) * ANG(0, a, 0) * CF(0, 0, -long) * ANG(pi / 2, 0, 0), long * (0.08 + 0.06 * rand(i * 2.3)), long, color, (0.16 + 0.06 * sin(clock * 1.6 + i * 2.1)) * x)
	end
end

-- ───────────────────────── its grimoire ─────────────────────────
local FROM = { V3(30, 26, 10), V3(-26, 30, 12), V3(24, -16, 6), V3(-28, -12, 8) } -- where the chains come from, seen from the book

-- the chains that hold the book until they break. t = seconds of the gift
function Devil.chains(d: Draw, book: Vector3, t: number, clock: number, size: number, color: Color3)
	for i, far in FROM do
		local snap = Devil.Snaps[i]
		local s = t - snap
		local tie = book + V3(far.X, far.Y, 0).Unit * size
		if s < 0 then
			local near = at(t, 0, 0.3)
			Bits.chain(d, book + far, (book + far):Lerp(tie, near), 1.6 * sin(clock * 6 + i) * (1 - at(t, 0.2, snap)), IRON, 1.15)
		elseif s < 0.55 then
			-- the loose end whips away
			local x = Ease.outQuad(s / 0.55)
			Bits.chain(d, book + far, tie:Lerp(book + far, 0.25 + 0.7 * x) + V3(0, 3 * sin(x * pi), 0), -5 * x, IRON, 1.15)
			d:sparks(tie, s, { n = 14, seed = i * 7, color = color, color2 = HOT, speed = 24, gravity = 26, drag = 1.4, size = 0.36, long = 3, life = 0.5 })
			d:ring(CF(tie) * ANG(pi / 2, 0, 0), 0.6 + 4 * Ease.outCubic(at(s, 0, 0.3)), 0.5 * (1 - at(s, 0, 0.3)) + 0.04, HOT, 1 - at(s, 0, 0.3))
		end
	end
end

return Devil
