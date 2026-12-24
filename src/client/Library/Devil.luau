--!strict
-- What only a devil brings: eyes in the dark shelves, a tear in the air and the hands that open it, broken ground, the sun
-- behind its back, what flies through the air around it, and the chains on its grimoire. Every great devil has a look of its
-- own (Ranks.look): hellfire, flies, the moon and black feathers, serpents, a fan of burning blades, or windows at night.
-- Show.luau says when, this file says how it looks. No instances here.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Shared
local Kit = require(Shared.Kit)
local Theme = require(Shared.Theme)
local Bits = require(script.Parent.Bits)
local Ranks = require(script.Parent.Ranks)
local Set = require(script.Parent.Set)

local Ease, Blaze = Kit.Ease, Kit.Blaze
type Draw = Kit.Draw
type Look = Ranks.Look
type Fire = typeof(Kit.Blaze.fireTone)

local V3, CF, ANG = Vector3.new, CFrame.new, CFrame.Angles
local sin, cos, pi, floor, rand = math.sin, math.cos, math.pi, math.floor, Ease.rand
local at, lerp = Ease.at, Ease.lerp
local along, glow, run = Kit.Draw.along, Bits.glow, Bits.run
local WHITE = Theme.Color.white
local BLACK, COAL, IRON = Theme.hex("07030A"), Theme.hex("1C1018"), Theme.hex("1A0D14")
local PAGE, OLD = Theme.Color.parchment, Theme.Color.oldPage
local BONE, GOLD = Theme.hex("D8CDBE"), Theme.hex("A8741E")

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

-- Its fire: the tables of colours that the fire kit asks for, made once for each devil
local tones: { [string]: Fire } = {}
function Devil.tone(look: Look): Fire
	local old = tones[look.id]
	if old then
		return old
	end
	local made: any = Blaze.hellTone
	if look.id ~= "overlord" then
		local c, deep = look.haze, look.deep
		made = {
			edge = { c:Lerp(BLACK, 0.4), deep, deep:Lerp(BLACK, 0.6), BLACK },
			body = { look.flame, c, c:Lerp(BLACK, 0.45), deep:Lerp(BLACK, 0.4) },
			heart = { WHITE, look.hot, look.flame },
			pour = { look.hot, look.flame, c, c:Lerp(BLACK, 0.5), deep:Lerp(BLACK, 0.5) },
			core = { look.hot, look.flame, c, deep, BLACK },
			glow = c,
			vein = { deep, c, look.flame, look.hot },
		}
	end
	tones[look.id] = made
	return made
end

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

-- ───────────────────────── eyes ─────────────────────────
-- One eye that looks to -z, in the manner of its owner. w = how wide, lid = 0 shut to 1 open, side = 1 or -1
local function eye(d: Draw, cf: CFrame, w: number, lid: number, look: Look, side: number, alpha: number)
	local sign = look.sign
	if sign == "swarm" then -- round, and full of cells
		d:ball(cf, V3(0.96, 1 * lid, 0.3) * w, look.deep:Lerp(look.color, 0.3), alpha)
		if d.low or w < 1.4 then
			d:ball(cf * CF(-side * 0.09 * w, 0.06 * w * lid, -0.1 * w), V3(0.56, 0.6 * lid, 0.24) * w, look.color, alpha)
		else
			for i = 0, 6 do -- one in the middle, six around it, brighter on the side of the light
				local a = i / 6 * 2 * pi
				local far = if i == 0 then 0 else 0.3
				d:ball(cf * CF(far * sin(a) * w, far * cos(a) * w * lid, -0.12 * w), V3(0.25, 0.25 * lid, 0.12) * w, look.color:Lerp(look.hot, if i == 0 then 0.1 else 0.3 + 0.3 * cos(a)), alpha)
			end
		end
	elseif sign == "feather" then -- the eye of an owl
		d:ball(cf, V3(0.86, 0.86 * lid, 0.28) * w, look.flame, alpha)
		d:ball(cf * CF(0, 0, -0.1 * w), V3(0.42, 0.42 * lid, 0.26) * w, BLACK, alpha, "smooth")
	elseif sign == "window" then -- not an eye: a light goes on behind a window
		d:box(cf, V3(0.86, 1.02 * lid, 0.16) * w, look.color:Lerp(look.flame, 0.45), alpha)
		d:box(cf * CF(0, 0, -0.08 * w), V3(0.08, 1.02 * lid, 0.12) * w, BLACK, alpha, "smooth")
		if w > 3.5 and not d.low then
			d:box(cf * CF(0, 0.12 * w * lid, -0.08 * w), V3(0.86, 0.08, 0.12) * w, BLACK, alpha, "smooth")
		end
	elseif sign == "blade" then -- a cut of white heat
		d:ball(cf * ANG(0, 0, side * 0.3), V3(1.2, 0.26 * lid, 0.2) * w, look.hot, alpha)
	else
		local tilted = cf * ANG(0, 0, side * (if sign == "scale" then 0.5 else 0.36))
		d:ball(tilted, V3(1, 0.54 * lid, 0.2) * w, look.color:Lerp(look.hot, 0.3), alpha)
		d:ball(tilted * CF(0, 0, -0.1 * w), V3(0.15, 0.48 * lid, 0.16) * w, BLACK, alpha, "smooth")
	end
end

-- Pairs of eyes between the books. First one pair, then a few, then the whole tower looks at the vessel.
function Devil.eyes(d: Draw, t: number, clock: number, look: Look, alpha: number)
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
				eye(d, place * CF(side * 1.75 * size, 0, 0), 2.8 * size, lid, look, side, alpha)
			end
		end
	end
end

-- the cells of a fly's eye: a hexagon of round cells with n rings around the middle one
local combs: { [number]: { { number } } } = {}
local function comb(n: number): { { number } }
	if not combs[n] then
		local out = {}
		for q = -n, n do
			for p = math.max(-n, -q - n), math.min(n, n - q) do
				local x, y = (q + p / 2) / (n + 0.6), p * 0.866 / (n + 0.6)
				table.insert(out, { x, y, math.sqrt(x * x + y * y), rand(q * 3.1 + p * 7.7) })
			end
		end
		combs[n] = out
	end
	return combs[n]
end

-- One big eye opens in the ink and finds the camera. root = the vessel
function Devil.stare(d: Draw, root: CFrame, t: number, clock: number, look: Look)
	local open = Ease.back(at(t, 1.75, 1.95)) * (if t > 2.45 and t < 2.55 then 0.1 else 1)
	if open < 0.02 then
		return
	end
	local beat = Devil.beat(t)
	-- it looks around first, then straight at you
	local found = Ease.smooth(at(t, 2.3, 2.5))
	local x, y = lerp(0.95, 0, found) + sin(clock * 9) * 0.03, lerp(0.35, 0, found) * open
	local mid = root * CF(0, 5.3, -3.05)
	local color, hot, sign = look.color, look.hot, look.sign
	if sign ~= "window" then
		d:ball(mid * CF(0, 0, 0.15), V3(6.1, 4.3 * open, 0.8), COAL, 1, "smooth")
	end
	if sign == "swarm" then
		d:ball(mid, V3(5.5, 3.9 * open, 0.9), look.deep, 1, "smooth")
		for _, cell in comb(if d.low then 2 else 3) do
			-- the cells that see you go dark, the light runs away from them
			local px, py = cell[1] * 2.7, cell[2] * 1.9
			local far = math.sqrt((px - x) ^ 2 + (py - y) ^ 2)
			local lit = math.clamp(far / 1.3 - 0.4, 0, 1) * (0.72 + 0.28 * sin(far * 3 - clock * 6))
			local z = -0.5 * math.sqrt(math.max(0, 1 - cell[3] ^ 2))
			local bright = floor(lit * 6) / 6 * (0.85 + 0.15 * beat)
			d:ball(mid * CF(px, py * open, z), V3(0.68, 0.6 * open, 0.3) * (if d.low then 1.3 else 1), look.deep:Lerp(color, bright):Lerp(hot, 0.35 * bright ^ 4), 1)
		end
	elseif sign == "feather" then
		d:ball(mid, V3(4.6, 4.5 * open, 0.9), color, 1)
		d:ball(mid * CF(x * 0.7, y, -0.16), V3(3.7, 3.7 * open, 0.8), look.flame:Lerp(hot, 0.5), 1)
		local wide = lerp(1.1, 1.9, found) + 0.5 * beat
		d:ball(mid * CF(x, y, -0.36), V3(wide, wide * open, 0.8), BLACK, 1, "smooth")
		d:ball(mid * CF(x - 0.5, 0.62 * open, -0.74), 0.46 * open, WHITE, 1)
	elseif sign == "window" then
		-- a window opens in the ink. It is night in there, and two narrow eyes stand behind the bars
		d:box(mid * CF(0, 0, 0.2), V3(6, 6 * open, 0.5), COAL, 1, "smooth")
		d:box(mid * CF(0, 0, 0.1), V3(5.4, 5.4 * open, 0.5), color, 1)
		d:box(mid * CF(0, 0, 0), V3(5, 5 * open, 0.5), look.deep:Lerp(BLACK, 0.35 - 0.3 * beat), 1, "smooth")
		for i = 1, if d.low then 5 else 14 do
			local px, py = (rand(i * 3.1) - 0.5) * 4.6, (rand(i * 7.7) - 0.5) * 4.6
			d:ball(mid * CF(px, py * open, -0.28), (0.07 + 0.13 * rand(i * 5.3)) * (0.6 + 0.4 * sin(clock * 3 + i * 2)), look.flame)
		end
		for side = -1, 1, 2 do
			d:ball(mid * CF(x * 0.8 + side * 1.05, y * 0.8, -0.34) * ANG(0, 0, side * 0.3), V3(1.5 + 0.2 * beat, (0.36 + 0.16 * beat) * open, 0.2), WHITE, 1)
		end
		d:box(mid * CF(0, 0, -0.5), V3(0.24, 5.2 * open, 0.2), COAL, 1, "smooth")
		d:box(mid * CF(0, 0.9 * open, -0.5), V3(5.2, 0.24, 0.2), COAL, 1, "smooth")
	elseif sign == "blade" then
		-- no lid and no pupil: an iris of blades around white heat
		local n = if d.low then 9 else 18
		for i = 1, n do
			local a = i / n * 2 * pi + clock * 0.3
			local dir = V3(cos(a), sin(a) * 0.74 * open, 0)
			d:cone(mid * along(V3(x, y, -0.35) + dir * 0.6, dir), 0.3, (if i % 2 == 0 then 2 else 1.5) + 0.4 * beat, if i % 2 == 0 then hot else color)
		end
		d:ball(mid * CF(x, y, -0.4), V3(1.5, 1.5 * open, 0.8) * (1 + 0.2 * beat), WHITE, 1)
	else
		d:ball(mid, V3(5.3, 3.5 * open, 0.9), color, 1)
		d:ball(mid * CF(x, y, -0.16), V3(3, 3 * open, 0.8), color:Lerp(hot, 0.75), 1)
		if sign == "scale" and not d.low then
			for i = 1, 14 do
				local a = i / 14 * 2 * pi
				d:beam((mid * CF(x + cos(a) * 0.5, y + sin(a) * 0.5 * open, -0.6)).Position, (mid * CF(x + cos(a) * 1.35, y + sin(a) * 1.35 * open, -0.48)).Position, 0.09, look.deep, 1)
			end
		end
		d:ball(mid * CF(x, y, -0.36), V3(lerp(1.5, if sign == "scale" then 0.34 else 0.5, found) + 0.5 * beat, 2.8 * open, 0.8), BLACK, 1, "smooth")
		d:ball(mid * CF(x - 0.62, 0.72 * open, -0.72), 0.5 * open, WHITE, 1)
	end
	d:light((root * CF(0, 5.3, -9)).Position, color, 26, 0.9 + 1.4 * beat)
end

-- what a heartbeat does to the air around the vessel
function Devil.pulse(d: Draw, mid: Vector3, t: number, look: Look)
	for i, time in Devil.Beats do
		local x = at(t, time, time + 0.55)
		if x > 0 and x < 1 then
			d:ring(CF(mid) * ANG(pi / 2, 0, 0), 4 + (14 + i * 4) * Ease.outCubic(x), 1.1 * (1 - x) + 0.05, look.color, 0.9 * (1 - x))
			d:ring(CF(0, Set.BookTop + 0.3, 0), 4 + (10 + i * 3) * Ease.outCubic(x), 0.9 * (1 - x) + 0.05, look.color, 0.8 * (1 - x))
		end
	end
end

-- the vessel folds into a single point
function Devil.crush(d: Draw, mid: Vector3, t: number, look: Look)
	local x = at(t, 0, Devil.Crush)
	if x >= 1 then
		-- what is left of it: one spark that waits
		local s = at(t, Devil.Crush, Devil.Crack)
		if s < 1 then
			d:ball(mid, 0.5 + 0.3 * s, WHITE, 1)
			glow(d, mid, 4 + 5 * s, look.color, 0.7)
		end
		return
	end
	local r = 5.4 * (1 - Ease.inQuad(x)) + 0.3
	d:ball(mid, V3(r * 2, r * 2.3, r * 2), BLACK, 1, "smooth")
	d:ring(CF(mid) * ANG(pi / 2, 0, 0), r * 1.5 + 9 * (1 - x), 0.5, look.color, x)
	local n = if d.low then 12 else 30
	for i = 1, n do
		local a, b = rand(i * 3.9) * 2 * pi, (rand(i * 6.1) - 0.5) * 2.4
		local dir = V3(sin(a) * cos(b), sin(b), cos(a) * cos(b))
		local far = lerp(9 + 13 * rand(i * 2.3), 0.6, Ease.inQuad(x))
		d:beam(mid + dir * far, mid + dir * (far + 3.6 * (1 - x) + 0.5), 0.24, if i % 3 == 0 then look.hot else look.color, 1)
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
function Devil.tear(d: Draw, edge: Edge, wide: number, clock: number, look: Look, heat: number)
	local color = look.color
	local open = math.min(1, wide / 4)
	local inside = BLACK:Lerp(color, 0.5 * heat)
	-- its light falls out into the dark
	glow(d, V3(0, 21, edge.left[1].Z + 3), 25 + wide, color, (0.3 + 0.12 * heat) * open)
	for k = 1, edge.n do
		local l0, l1, r0, r1 = edge.left[k], edge.left[k + 1], edge.right[k], edge.right[k + 1]
		local mid, high = (l0 + l1 + r0 + r1) / 4, l1.Y - l0.Y
		local w = (l0.X + l1.X - r0.X - r1.X) / 2
		if w > 0.6 then
			d:box(CF(mid + V3(0, 0, 0.6)), V3(w + 2.6, high * 1.02, 0.2), color:Lerp(BLACK, 0.35), 0.75 * open)
			d:box(CF(mid), V3(w * 0.98, high * 1.03, 0.5), inside, 1, if heat > 0.02 then "neon" else "smooth")
		end
		for side, pair in { { l0, l1 }, { r0, r1 } } do
			local s = if side == 1 then 1 else -1
			local a, b = pair[1], pair[2]
			d:beam(a, b, 0.5, look.hot:Lerp(WHITE, 0.4), 1)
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
function Devil.lurk(d: Draw, at3: Vector3, open: number, size: number, look: Look)
	if open < 0.02 then
		return
	end
	for side = -1, 1, 2 do
		eye(d, CF(at3 + V3(side * 1.7 * size, 0, 0)), 2.5 * size, open, look, side, 1)
	end
	glow(d, at3 + V3(0, 0, 0.3), 6 * size * open, look.color, 0.4)
end

-- How each devil's hand is made: fingers, how thick, how long, the claw, and how far the knuckles stand out
type Hand = { n: number, wide: number, long: number, claw: number, high: number, gap: number }
local HANDS: { [string]: Hand } = {
	fire = { n = 4, wide = 1.6, long = 4, claw = 3.1, high = 2.4, gap = 2.15 },
	swarm = { n = 3, wide = 0.75, long = 6.2, claw = 2.6, high = 4.6, gap = 3 }, -- the legs of an insect
	feather = { n = 3, wide = 1.15, long = 4.4, claw = 4.4, high = 2.6, gap = 2.8 }, -- the talons of an owl
	scale = { n = 4, wide = 1.35, long = 4.2, claw = 2.8, high = 2.1, gap = 2 },
	blade = { n = 4, wide = 1.4, long = 3.6, claw = 5, high = 2, gap = 2.2 }, -- gauntlets that end in swords
}
-- Fingers with claws reach around each edge and pull. grip 0 = still inside
function Devil.hands(d: Draw, edge: Edge, grip: number, clock: number, look: Look)
	if grip <= 0 then
		return
	end
	local sign = look.sign
	local h = HANDS[sign] or HANDS.fire
	local skin = if sign == "blade" then GOLD:Lerp(BLACK, 0.45) elseif sign == "feather" then BONE:Lerp(BLACK, 0.35) else COAL
	local mat = if sign == "blade" then "metal" else "smooth"
	local function limb(a: Vector3, b: Vector3, w: number)
		d:ball(along((a + b) / 2, b - a), V3(w, (b - a).Magnitude * 1.3, w), skin, 1, mat)
	end
	for side, points in { edge.left, edge.right } do
		local s = if side == 1 then 1 else -1
		local k = floor(edge.n * (if side == 1 then 0.5 else 0.38)) + 1
		local hold = points[k]
		local strain = sin(clock * 27 + side) * 0.12 * grip
		for j = 1, h.n do
			local g = Ease.back(at(grip, (j - 1) * 0.12, 0.55 + (j - 1) * 0.12))
			if g > 0.02 then
				-- each finger lies on its own piece of the edge
				local y = hold.Y + ((h.n + 1) / 2 - j) * h.gap
				local i = math.clamp(k + (if y > hold.Y then 1 else 0), 2, edge.n + 1)
				local under, over = points[i - 1], points[i]
				local x = lerp(under.X, over.X, at(y, under.Y, over.Y)) + strain
				local long = if j == 2 or j == 3 then 1.15 else 0.92
				local base = V3(x - s * 1.6, y, hold.Z - 0.2)
				local knuckle = base:Lerp(V3(x + s * 0.27 * h.long, y + 0.2 * h.high, hold.Z - h.high), g)
				local tip = base:Lerp(V3(x + s * h.long * long, y - 0.1, hold.Z - 0.75 * h.high), g)
				limb(base, knuckle, h.wide * 1.08)
				limb(knuckle, tip, h.wide * 0.94)
				local claw = (V3(s * 0.8, -0.42, 0.35)).Unit
				d:cone(along(tip - claw * 0.3, claw), 0.39 * h.wide * g, h.claw * g, if sign == "blade" then look.hot else look.color:Lerp(look.hot, 0.3))
				if sign == "swarm" and not d.low then
					for q = 1, 3 do -- bristles
						d:cone(along(base:Lerp(knuckle, q * 0.27), V3(s * 0.2, 1, -0.4)), 0.1, 1.3 * g, COAL)
					end
				elseif sign == "scale" and not d.low then
					d:ball(along((knuckle + tip) / 2 + V3(0, 0.3, -0.5), tip - knuckle), V3(h.wide * 0.8, (tip - knuckle).Magnitude * 0.7, 0.3), look.color:Lerp(BLACK, 0.45), 1, "smooth")
				end
			end
		end
		local palm = V3(hold.X - s * 1.3 + strain, hold.Y - 0.2, hold.Z - 0.3)
		local much = math.min(1, grip * 3)
		d:ball(CF(palm) * ANG(0, 0, s * 0.1), V3(h.wide * 1.9 * much, h.gap * h.n, 2.4), skin, 1, mat)
		if sign == "feather" then
			for q = -2, 2 do -- a cuff of feathers
				d:ball(CF(palm + V3(-s * 0.6, q * 1.6, -0.8)) * ANG(0, 0, s * (0.9 + q * 0.18)), V3(1.5, 5.4 * much, 0.5), BLACK:Lerp(look.deep, 0.4), 1, "smooth")
			end
		end
	end
end

-- ───────────────────────── on the ground ─────────────────────────
-- a window that hangs in nothing, seen from both sides: frame, glass and bars
local function pane(d: Draw, cf: CFrame, w: number, h: number, look: Look, lit: number, alpha: number)
	local thick = math.max(0.1, w * 0.07)
	d:box(cf, V3(w, h, thick), COAL, alpha, "smooth")
	d:box(cf, V3(w * 0.8, h * 0.86, thick * 1.5), look.deep:Lerp(look.color, lit), alpha)
	d:box(cf, V3(w * 0.09, h * 0.86, thick * 2.1), COAL, alpha, "smooth")
	if not d.low then
		d:box(cf * CF(0, h * 0.12, 0), V3(w * 0.8, w * 0.09, thick * 2.1), COAL, alpha, "smooth")
	end
end

-- What breaks through the page where it lands, high behind and nothing in front: feathers, plates of scale, blades or windows
local function thorn(d: Draw, foot: Vector3, way: Vector3, long: number, look: Look, i: number)
	local dir = way.Unit
	local mid, turn = foot + dir * long * 0.42, along(Vector3.zero, dir)
	turn = CF(mid) * turn.Rotation
	if look.sign == "feather" then
		d:ball(turn, V3(0.34, long, long * 0.24), BLACK:Lerp(look.deep, 0.3 + 0.3 * (i % 2)), 1, "smooth")
		d:ball(turn * CF(0, long * 0.33, 0), V3(0.38, long * 0.32, long * 0.15), look.color)
		d:beam(foot, foot + dir * long * 0.86 + V3(0, 0, -0.24), 0.12, look.flame)
	elseif look.sign == "blade" then
		d:ball(turn, V3(0.3, long, long * 0.16), GOLD:Lerp(BLACK, 0.3 * (i % 2)), 1, "metal")
		d:cone(CF(foot) * turn.Rotation, long * 0.05, long * 1.02, look.hot)
	elseif look.sign == "window" then
		pane(d, turn * ANG(0, 0.4 * (i % 3 - 1), 0), long * 0.5, long, look, 0.5 + 0.35 * (i % 2), 1)
	else
		d:box(turn * ANG(0, 0.5 * (i % 3 - 1), 0), V3(long * 0.12, long, long * 0.34), COAL:Lerp(look.deep, 0.35), 1, "basalt")
		d:box(turn * CF(-0.05, -long * 0.1, 0) * ANG(0, 0.5 * (i % 3 - 1), 0), V3(long * 0.15, long * 0.72, long * 0.1), look.color)
	end
end

-- the blow when it lands. The one of the fire kit throws orange sparks, whatever colour the fire has
local function blow(d: Draw, mid: Vector3, s: number, size: number, look: Look)
	local tone = Devil.tone(look)
	if look.sign == "fire" then
		Blaze.blast(d, mid, s, size, tone)
	elseif s < 0.3 then
		if s < 0.13 then
			d:emit("fireball", CF(mid), V3(size * 0.3, size * 0.1, size * 0.3), size / 7, 1, tone.core)
			d:emit("burst", CF(mid), V3(size * 0.3, 0.3, size * 0.3), size / 9, 1, run(look.hot, look.color))
			d:emit("roll", CF(mid), V3(size * 0.4, 0.3, size * 0.4), size / 9, 1.4, run(look.color:Lerp(BLACK, 0.45), look.deep))
		end
		d:light(mid + V3(0, size * 0.2, 0), look.color, size * 2.6, 1.5 * (1 - s / 0.3))
	end
end

-- It lands: the page breaks, and its own light comes out of the cracks. s = seconds since then
function Devil.ground(d: Draw, s: number, clock: number, look: Look, calm: boolean)
	if s < 0 then
		return
	end
	local tone = Devil.tone(look)
	local mid = V3(0, Set.BookTop + 0.1, 0)
	Blaze.char(d, mid, 5.4 * Ease.outCubic(at(s, 0, 0.3)), 0.8, 2)
	Blaze.veins(d, mid + V3(0, 0.08, 0), 8.6, 1.5 * Ease.outCubic(at(s, 0, 0.42)), { arms = if d.low then 6 else 8, steps = 4, seed = 6, wide = 0.036, heat = 0.62 + 0.38 * math.exp(-s * 1.4), t = if calm then 0 else clock, tone = tone })
	if look.sign ~= "fire" and look.sign ~= "swarm" then
		local n = if d.low then 5 else 9
		for i = 1, n do
			local a = lerp(-1.9, 1.9, (i - 1) / (n - 1)) + (rand(i * 3.7) - 0.5) * 0.2
			local grow = Ease.back(at(s, 0.05 + 0.02 * i, 0.3 + 0.02 * i))
			if grow > 0.02 then
				local back = 0.5 + 0.5 * cos(a)
				thorn(d, V3(sin(a) * 10.4, Set.BookTop - 0.3, cos(a) * 6.8), V3(sin(a) * 0.5, 1, cos(a) * 0.3 + 0.1), (2.4 + 3.6 * back + 1.6 * rand(i * 5.1)) * grow, look, i)
			end
		end
	end
	if s < 1.5 then
		blow(d, mid, s, 20, look)
		for k = 0, 2 do
			local x = at(s, k * 0.09, 0.6 + k * 0.14)
			d:ring(CF(0, Set.BookTop + 0.4 + k * 0.5, 0), 3 + (34 - k * 7) * Ease.outCubic(x), 2 * (1 - x) + 0.05, if k == 1 then look.hot else look.color, 1 - x)
		end
		d:sparks(mid, s, { n = 24, seed = 31, color = COAL, color2 = BLACK, speed = 34, spread = 0.8, gravity = 62, size = 1.3, life = 1.3, kind = "box", mat = "stone" })
		d:sparks(mid, s, { n = 18, seed = 35, color = PAGE, color2 = OLD, speed = 27, spread = 0.8, gravity = 17, size = 1.4, life = 1.5, kind = "box", mat = "smooth" })
	end
end

-- ───────────────────────── behind its back ─────────────────────────
-- a flat thing at p that faces the camera
local function face(p: Vector3): CFrame
	return CF(p) * ANG(pi / 2, 0, 0)
end
-- a place around c. a = the angle from the top, z = how far behind it
local function rim(c: Vector3, a: number, r: number, z: number): Vector3
	return c + V3(sin(a) * r, cos(a) * r, z)
end

-- one fly, or only its body when there are many
local function fly(d: Draw, p: Vector3, way: Vector3, size: number, clock: number, i: number, look: Look)
	local cf = CFrame.lookAt(p, p + way)
	d:ball(cf, V3(0.6, 0.55, 1) * size, BLACK, 1, "smooth")
	if not d.low then
		d:ball(cf * CF(0, 0.05 * size, -0.5 * size), 0.44 * size, look.color)
		local beat = 0.5 * sin(clock * 60 + i * 2)
		for side = -1, 1, 2 do
			d:ball(cf * ANG(0, side * -0.5, side * (0.35 + beat)) * CF(side * 0.62 * size, 0.1 * size, 0.2 * size), V3(1.15, 0.06, 0.5) * size, look.flame, 0.4)
		end
	end
end
-- a cloud of them around a place. Each one flies its own crooked ring
local function swarm(d: Draw, c: Vector3, n: number, r: number, high: number, size: number, clock: number, look: Look, x: number)
	for i = 1, n do
		local s = clock * (0.9 + 0.7 * rand(i * 2.7)) * (if i % 2 == 0 then 1 else -1) + i * 2.4
		local function place(t: number): Vector3
			local far = r * (0.75 + 0.5 * rand(i * 5.3) + 0.12 * sin(t * 2.3 + i))
			return c + V3(sin(t) * far, high * (rand(i * 7.9) - 0.5 + 0.16 * sin(t * 1.7 + i * 3)), cos(t) * far * 0.8)
		end
		local p = place(s)
		fly(d, p, place(s + (if i % 2 == 0 then 0.05 else -0.05)) - p, size * (0.7 + 0.7 * rand(i * 3.9)) * x, clock, i, look)
	end
end

-- a viper that lies along the rim. a = where its head is, turn = which way it looks
local function viper(d: Draw, c: Vector3, r: number, a: number, turn: number, clock: number, x: number, look: Look)
	local n = if d.low then 9 else 16
	local skin, belly = BLACK:Lerp(look.deep, 0.35), look.color:Lerp(BLACK, 0.4)
	local function place(k: number): (Vector3, number)
		local f = k / n
		local swing = sin(f * 10 - clock * 2.6) * (0.25 + 0.75 * f)
		return rim(c, a - turn * f * 2.7 * x, r * (1.2 + 0.07 * swing), 0.4 - 0.9 * cos(f * 10 - clock * 2.6)), r * (0.17 * (1 - f) ^ 0.7 + 0.015) * (if k <= 1 then 0.82 else 1)
	end
	local last, lastWide = place(0)
	for k = 1, n do
		local p, w = place(k)
		d:post(along((last + p) / 2, p - last), (w + lastWide) / 2, (p - last).Magnitude, if k % 3 == 0 then belly else skin, 1, "smooth")
		d:ball(p, w * 1.02, if k % 3 == 0 then belly else skin, 1, "smooth")
		last, lastWide = p, w
	end
	-- the head: flat, with horns, open jaws and two burning eyes
	local neck = place(0)
	local ahead = (neck - (place(1)))
	local cf = CFrame.lookAt(neck, neck + ahead) * ANG(0, 0, turn * pi / 2 * 0.6)
	local w = r * 0.17
	d:ball(cf * CF(0, 0.12 * w, -0.75 * w), V3(1.35, 0.72, 2.3) * w, skin, 1, "smooth")
	d:ball(cf * ANG(-0.45, 0, 0) * CF(0, -0.42 * w, -0.6 * w), V3(1.05, 0.4, 1.8) * w, belly, 1, "smooth")
	for side = -1, 1, 2 do
		d:ball(cf * CF(side * 0.45 * w, 0.42 * w, -0.95 * w), V3(0.34, 0.26, 0.46) * w, look.hot)
		d:cone(cf * CF(side * 0.4 * w, 0.4 * w, -0.1 * w) * ANG(0.9, 0, side * -0.3), 0.16 * w, 0.95 * w, belly)
		d:cone(cf * CF(side * 0.3 * w, -0.1 * w, -1.6 * w) * ANG(pi + 0.2, 0, 0), 0.09 * w, 0.6 * w, look.hot)
	end
end

local SUN: { [string]: (d: Draw, c: Vector3, r: number, clock: number, x: number, look: Look) -> () } = {}

-- a sun of hellfire: black at the rim, with tongues of fire all around it
function SUN.fire(d: Draw, c: Vector3, r: number, clock: number, x: number, look: Look)
	local tone = Devil.tone(look)
	d:disc(face(c + V3(0, 0, 1)), r * 1.05, look.deep:Lerp(BLACK, 0.45), x)
	d:disc(face(c + V3(0, 0, 0.7)), r * 0.93, look.color:Lerp(BLACK, 0.3), x)
	d:disc(face(c + V3(0, 0, 0.4)), r * 0.78, look.flame:Lerp(look.color, 0.55), x)
	glow(d, c, r * 1.02, look.hot, 0.8 * x)
	local n = if d.low then 9 else 20
	for i = 1, n do
		local own = clock * (0.8 + 0.5 * rand(i * 1.9)) + rand(i * 3.1)
		local k = floor(own)
		local a = (i + 0.7 * rand(i + k * 2.3)) / n * 2 * pi
		local out = V3(sin(a) + 0.4 * cos(a), cos(a) - 0.4 * sin(a) + 0.25, 0)
		Blaze.tongue(d, rim(c, a, r * 0.98, 1.6), out, r * (0.5 + 0.35 * rand(i * 1.7 + k)) * x, own % 1, clock, i, tone, i % 2 == 0)
	end
	d:emit("blaze", CF(c + V3(0, r * 0.75, 2)), V3(r * 1.5, r * 0.3, 0.6), r / 3.6, 1.1 * x, tone.pour)
	d:emit("embers", CF(c + V3(0, 0, 1.4)), V3(r * 2.2, r * 1.6, 1), 1.8, 1.6 * x)
end

-- the eye of a fly, as big as a house. Light runs through its cells, brightest in the middle: something black stands there
function SUN.swarm(d: Draw, c: Vector3, r: number, clock: number, x: number, look: Look)
	d:disc(face(c + V3(0, 0, 1)), r * 1.1, BLACK:Lerp(look.deep, 0.2), x)
	d:disc(face(c + V3(0, 0, 0.6)), r * 1.01, look.deep:Lerp(look.color, 0.16), x)
	local cells = if d.low then 2 else 4
	local size = r / (cells + 0.6) * 0.47
	for _, cell in comb(cells) do
		local f = cell[3]
		local open = Ease.back(at(x, f * 0.5, f * 0.5 + 0.5))
		if open > 0.02 then
			-- the cells lie on a dome: closer together and smaller near the edge
			local k = 1 - 0.1 * f * f
			local lit = (0.5 + 0.5 * sin(f * 7 - clock * 2.6 + cell[4] * 1.4)) ^ 3
			local near = math.min(1, math.sqrt(cell[1] ^ 2 + (cell[2] - 0.3) ^ 2)) -- to the place behind its head
			d:disc(face(c + V3(cell[1] * r * k, cell[2] * r * k, 0)), size * (1 - 0.22 * f * f) * open, look.deep:Lerp(look.color, 0.85 - 0.55 * near):Lerp(look.color:Lerp(look.hot, 0.7 * (1 - near)), floor(lit * 6) / 6), 1)
		end
	end
	local n = if d.low then 10 else 26
	for i = 1, n do
		local a = i / n * 2 * pi + 0.03 * sin(clock * 5 + i)
		d:cone(along(rim(c, a, r * 1.05, 1), V3(sin(a), cos(a), 0)), r * 0.022, r * (0.16 + 0.22 * rand(i * 3.3)) * x, BLACK)
	end
	swarm(d, c + V3(0, 0, 1), if d.low then 6 else 16, r * 1.55, r * 0.9, r * 0.075, clock, look, x)
end

-- the full moon, and a fan of black feathers that opens behind it
function SUN.feather(d: Draw, c: Vector3, r: number, clock: number, x: number, look: Look)
	local n = if d.low then 9 else 17
	local open = Ease.back(at(x, 0.1, 1))
	for i = 1, n do
		local v = (i - 1) / (n - 1) * 2 - 1
		local a = v * 2.2 * open + 0.02 * sin(clock * 1.3 + i * 0.6)
		local dir = V3(sin(a), cos(a), 0)
		local long = r * (1.32 - 0.24 * v * v + 0.1 * (i % 2)) * x
		local foot = rim(c, a, r * 0.72, 2.2 + 0.05 * i)
		local cf = along(foot + dir * long * 0.5, dir)
		d:ball(cf, V3(0.4, long, r * 0.27), BLACK:Lerp(look.deep, 0.25 + 0.3 * (i % 2)), 1, "smooth")
		d:ball(cf * CF(0, long * 0.34, 0), V3(0.5, long * 0.3, r * 0.15), look.color:Lerp(BLACK, 0.15), 1)
		d:beam(foot + V3(0, 0, -0.35), foot + dir * long * 0.9 + V3(0, 0, -0.35), r * 0.014, look.flame, 1)
	end
	d:disc(face(c + V3(0, 0, 0.9)), r * 1.04, look.color, x)
	d:disc(face(c + V3(0, 0, 0.5)), r * 0.98, look.flame:Lerp(look.hot, 0.55), x)
	-- the old seas on it
	for i, sea in { { -0.42, 0.38, 0.3 }, { -0.1, 0.6, 0.19 }, { 0.46, 0.2, 0.24 }, { 0.3, 0.62, 0.13 }, { -0.62, -0.06, 0.17 }, { 0.62, -0.28, 0.2 } } do
		d:disc(face(c + V3(sea[1] * r, sea[2] * r, 0.3 - 0.02 * i)), sea[3] * r, look.flame:Lerp(look.color, 0.35), 0.5 * x)
	end
	d:ring(face(c), r * 1.16, r * 0.012, look.flame, 0.8 * x, 300)
end

-- the eye of a snake, and two vipers that hunt each other around it
function SUN.scale(d: Draw, c: Vector3, r: number, clock: number, x: number, look: Look)
	d:disc(face(c + V3(0, 0, 1)), r * 1.05, look.deep:Lerp(BLACK, 0.3), x)
	d:disc(face(c + V3(0, 0, 0.7)), r * 0.96, look.color:Lerp(BLACK, 0.45), x)
	d:disc(face(c + V3(0, 0, 0.4)), r * 0.72, look.color:Lerp(BLACK, 0.12), x)
	local n = if d.low then 12 else 28
	for i = 1, n do
		local a = i / n * 2 * pi
		local from, to = r * 0.3, r * (0.62 + 0.3 * rand(i * 3.7))
		d:beam(rim(c, a, from, 0.2), rim(c, a, lerp(from, to, x), 0.2), r * 0.018, if i % 2 == 0 then look.flame else look.deep, 0.85 * x)
	end
	glow(d, c + V3(0, 0, 0.1), r * 0.7, look.hot, 0.55 * x)
	local slit = r * (lerp(1.2, 0.3, Ease.smooth(at(x, 0.3, 1))) + 0.03 * sin(clock * 1.1))
	d:ball(c + V3(0, 0, -0.1), V3(slit + r * 0.07, r * 1.86, 0.3), look.hot, x)
	d:ball(c + V3(0, 0, -0.3), V3(slit, r * 1.78, 0.4), BLACK, x, "smooth")
	for k = 0, 1 do
		viper(d, c, r, clock * 0.24 + k * pi, 1, clock, x, look)
	end
end

-- white heat, and a fan of burning blades that snaps open
function SUN.blade(d: Draw, c: Vector3, r: number, clock: number, x: number, look: Look)
	local n = if d.low then 9 else 17
	for i = 1, n do
		local v = (i - 1) / (n - 1) * 2 - 1
		local open = Ease.back(at(x, 0.15 + 0.3 * math.abs(v), 0.7 + 0.3 * math.abs(v)))
		local a = v * 2.25 * open + 0.012 * sin(clock * 1.1 + i)
		local dir = V3(sin(a), cos(a), 0)
		local long = r * (if i % 2 == 0 then 1.12 else 1.42) * x
		local foot = rim(c, a, r * 0.74, 2 + 0.06 * i)
		local cf = along(foot + dir * long * 0.5, dir)
		-- gold outside, white hot along the middle, and an eye near the point
		d:ball(cf, V3(0.4, long, r * 0.19), GOLD:Lerp(BLACK, 0.35 * (i % 2)), 1, "metal")
		d:cone(along(foot + V3(0, 0, -0.3), dir), r * 0.042, long * 1.03, look.flame)
		if not d.low then
			local spot = foot + dir * long * 0.66 + V3(0, 0, -0.5)
			d:disc(face(spot), r * 0.062, look.color:Lerp(BLACK, 0.6), 1)
			d:disc(face(spot + V3(0, 0, -0.12)), r * 0.036, WHITE, 1)
		end
		if i % 2 == 1 then
			Bits.ray(d, foot, foot + dir * long * 1.3, r * 0.5, r * 0.3, look.color, 0.4 * x)
		end
	end
	d:disc(face(c + V3(0, 0, 0.9)), r * 1.05, look.color:Lerp(BLACK, 0.4), x)
	d:disc(face(c + V3(0, 0, 0.6)), r * 0.98, look.color, x)
	d:disc(face(c + V3(0, 0, 0.3)), r * 0.86, look.flame, x)
	glow(d, c, r * 1.1, WHITE, 0.85 * x)
	d:emit("embers", CF(c + V3(0, 0, 1.4)), V3(r * 2.6, r * 2, 1), 1.7, 1.6 * x)
end

-- the smallest room: windows inside of windows, each one turned a little further than the last. In the middle is a light
function SUN.window(d: Draw, c: Vector3, r: number, clock: number, x: number, look: Look)
	local n = if d.low then 6 else 12
	local twist = 0.13 + 0.05 * sin(clock * 0.6)
	local near = 1 / (cos(twist) + sin(twist)) -- just small enough to fit into the one around it
	local side, turned = r * 1.95, 0.1 * sin(clock * 0.35)
	for i = 1, n do
		local open = Ease.back(at(x, 0.05 * i, 0.05 * i + 0.4))
		if open > 0.02 then
			local frame = CF(c + V3(0, 0, 2.4 - 0.2 * i)) * ANG(0, 0, turned) -- far enough apart that they never flicker
			local s = side * open
			-- night outside, and lighter with every room. A slow wave of light runs inwards
			local f = math.clamp((i - 1) / (n * 0.45) + 0.1 * sin(clock * 2.2 - i * 0.8), 0, 1)
			local wall = if f < 0.45 then look.deep:Lerp(look.color, f / 0.45) else look.color:Lerp(look.hot, (f - 0.45) / 0.55)
			d:box(frame, V3(s, s, 0.08), if i == 1 then look.flame else look.deep:Lerp(BLACK, 0.3), 1, if i == 1 then nil else "smooth")
			d:box(frame * CF(0, 0, -0.1), V3(s - r * 0.045, s - r * 0.045, 0.08), wall, 1)
		end
		side, turned = side * near * 0.985, turned + twist
	end
	if x > 0.05 then
		d:box(CF(c + V3(0, 0, 2.2 - 0.2 * n)) * ANG(0, 0, turned), V3(side * x, side * x, 0.08), look.hot, x)
	end
	glow(d, c, r * 0.8, look.color, 0.6 * x)
	-- stars around it, and somebody has drawn lines between them
	local stars, before = if d.low then 7 else 15, nil :: Vector3?
	for i = 1, stars do
		local a = (i + 0.5 * rand(i * 4.7)) / stars * 2 * pi + clock * 0.02
		local p = rim(c, a, r * (1.42 + 0.3 * rand(i * 2.3)), 1.5)
		d:ball(p, r * (0.022 + 0.03 * rand(i * 6.1)) * (0.7 + 0.3 * sin(clock * 2.4 + i * 1.9)) * x, look.hot, 1)
		if before and i % 5 ~= 0 then
			d:beam(before, before:Lerp(p, at(x, 0.4, 1)), r * 0.007, look.flame, 0.6 * x)
		end
		before = p
	end
end

-- What stands behind it instead of a halo, as big as a house. r = its radius
function Devil.sun(d: Draw, c: Vector3, r: number, clock: number, x: number, look: Look)
	if x <= 0 then
		return
	end
	-- light without an edge around all of it, and long soft beams that turn
	glow(d, c + V3(0, 0, 6), r * 2.5 * x, look.haze, 0.5 * x)
	local n = if d.low then 4 else 9
	for i = 1, n do
		local a = i / n * 2 * pi + clock * 0.07 * (if i % 2 == 0 then 1 else -0.7)
		Bits.ray(d, rim(c, a, r * 0.8, 5), rim(c, a, r * (2.8 + 0.9 * rand(i * 5.9)) * x, 7), r * 0.3, r * 0.9, look.haze, (0.2 + 0.07 * sin(clock * 1.6 + i * 2.1)) * x)
	end
	local grow = Ease.back(math.min(1, x * 1.4))
	;(SUN[look.sign] or SUN.fire)(d, c, r * grow, clock, x, look)
end

-- ───────────────────────── in the air around it ─────────────────────────
export type Place = { s: number, clock: number, y: number, r: number, top: number, calm: boolean } -- the same as in Arrive.luau

local function out(a: number, r: number, y: number): Vector3
	return V3(sin(a) * r, y, cos(a) * r)
end

-- a feather that falls and turns
local function feather(d: Draw, cf: CFrame, size: number, look: Look, alpha: number, i: number)
	d:ball(cf, V3(0.62, 0.1, 2.3) * size, if i % 3 == 0 then look.color:Lerp(BLACK, 0.35) else BLACK:Lerp(look.deep, 0.35), alpha, "smooth")
	d:box(cf * CF(0, 0.02, 0.25 * size), V3(0.07, 0.14, 2.6) * size, look.flame, alpha)
end

local AIR: { [string]: (d: Draw, o: Place, look: Look) -> () } = {}
function AIR.fire(d: Draw, o: Place, look: Look)
	local on = at(o.s, 0, 0.4)
	d:emit("blaze", CF(0, o.y + 0.2, o.r * 0.55), V3(o.r * 2.3, 0.3, o.r * 0.5), 1.5, 1.3 * on, Devil.tone(look).pour)
	d:emit("embers", CF(0, o.y + 1, 0), V3(o.r * 3, 1, o.r * 2), 1.5, 2 * on)
	d:emit("soot", CF(0, o.y + o.top * 0.9, o.r), V3(o.r * 2.4, 1, 2), 1.5, 0.7 * on)
end
function AIR.swarm(d: Draw, o: Place, look: Look)
	local on = Ease.outCubic(at(o.s, 0, 0.7))
	swarm(d, V3(0, o.y + o.top * 0.55, 0), if d.low then 9 else 26, o.r * lerp(0.5, 1.7, on), o.top * 1.15, 0.5, o.clock, look, math.min(1, on * 3))
	d:emit("mist", CF(0, o.y + 0.5, 0), V3(o.r * 3, 0.6, o.r * 2), 1.7, 1.5 * on, run(look.haze:Lerp(BLACK, 0.35), look.deep))
	d:motes(CF(0, o.y, 0), o.clock, { n = 14, radius = o.r * 1.2, height = o.top * 0.9, color = look.flame, size = 0.24, period = 2.2, spin = 0.3, alpha = on, seed = 6 })
end
function AIR.feather(d: Draw, o: Place, look: Look)
	local on = at(o.s, 0, 0.6)
	local n = if d.low then 7 else 18
	for i = 1, n do
		local f = (o.clock * (0.09 + 0.05 * rand(i * 1.3)) + rand(i * 4.3)) % 1
		local a = i * 2.4 + 0.5 * sin(o.clock * 0.7 + i)
		-- first they burst away from it, then they come down
		local far = o.r * (0.8 + 1.1 * rand(i * 2.7)) * lerp(0.4, 1, Ease.outCubic(at(o.s, 0, 0.8)))
		local cf = CF(out(a, far, o.y + (1 - f) * o.top * 1.5)) * ANG(0.5 * sin(o.clock * 1.7 + i), a + o.clock * 0.4, 0.8 * sin(o.clock * 1.3 + i * 2))
		feather(d, cf, 0.8 + 0.5 * rand(i * 3.1), look, on * math.min(1, f * 8, (1 - f) * 6), i)
	end
	d:emit("sparkle", CF(0, o.y + o.top * 0.6, 0), V3(o.r * 3, o.top, o.r * 2), 1.3, 1.6 * on, run(look.hot, look.flame))
	d:emit("mist", CF(0, o.y + 0.5, 0), V3(o.r * 3, 0.6, o.r * 2), 1.7, 1.2 * on, run(look.color:Lerp(BLACK, 0.3), look.deep))
end
function AIR.scale(d: Draw, o: Place, look: Look)
	local on = at(o.s, 0, 0.5)
	d:emit("mist", CF(0, o.y + 0.5, 0), V3(o.r * 3, 0.6, o.r * 2), 1.9, 2 * on, run(look.color, look.deep))
	d:emit("sparkle", CF(0, o.y + o.top * 0.5, 0), V3(o.r * 3, o.top, o.r * 2), 1.1, on, run(look.hot, look.color))
	-- shed scales turn in the light
	local n = if d.low then 6 else 16
	for i = 1, n do
		local f = (o.clock * (0.12 + 0.07 * rand(i * 1.3)) + rand(i * 4.3)) % 1
		local a = i * 2.4 + o.clock * 0.35
		local size = (0.5 + 0.5 * rand(i * 3.1)) * math.min(1, f * 8, (1 - f) * 6) * on
		local cf = CF(out(a, o.r * (1.05 + 0.6 * rand(i * 2.7)), o.y + f * o.top * 1.4)) * ANG(o.clock * 1.4 + i, i * 2, 0.8)
		d:box(cf, V3(size, size, 0.1), if sin(o.clock * 1.4 + i) > 0.55 then look.hot elseif i % 2 == 0 then look.color:Lerp(BLACK, 0.3) else COAL, 1, if sin(o.clock * 1.4 + i) > 0.55 then "neon" else "smooth")
	end
end
function AIR.blade(d: Draw, o: Place, look: Look)
	local on = Ease.back(at(o.s, 0, 0.5))
	local n = if d.low then 4 else 7
	for i = 1, n do
		-- swords hang around it, points down, and turn slowly
		local a = (i - 0.5) / n * 2 * pi + o.clock * 0.35
		local back = 0.5 + 0.5 * cos(a)
		local p = out(a, o.r * (1.75 + 0.1 * sin(o.clock + i)), o.y + o.top * (0.4 + 0.24 * back) + 0.3 * sin(o.clock * 1.4 + i * 2))
		local cf = CF(p) * ANG(0, a, 0) * ANG(-0.12, 0, 0)
		local long = (2.2 + 1.8 * back) * on
		d:cone(cf * ANG(pi, 0, 0), 0.2 + 0.1 * back, long, look.hot)
		d:box(cf * CF(0, 0.05, 0), V3(1.1 * on, 0.18, 0.24), GOLD, 1, "metal")
		d:box(cf * CF(0, 0.5 * on, 0), V3(0.16, 0.8 * on, 0.16), GOLD, 1, "metal")
		glow(d, p - V3(0, long * 0.4, 0), long * 0.8, look.color, 0.25)
	end
	d:emit("blaze", CF(0, o.y + 0.2, o.r * 0.55), V3(o.r * 2.3, 0.3, o.r * 0.5), 1.2, on, Devil.tone(look).pour)
	d:emit("embers", CF(0, o.y + 1, 0), V3(o.r * 3, 1, o.r * 2), 1.4, 1.6 * on)
end

function AIR.window(d: Draw, o: Place, look: Look)
	local on = at(o.s, 0, 0.5)
	local n = if d.low then 4 else 10
	for i = 1, n do
		-- windows hang around it and turn, and now and then a light goes on in one of them
		local a = (i + 0.4 * rand(i * 3.3)) / n * 2 * pi + o.clock * 0.16
		local back = 0.5 + 0.5 * cos(a)
		local p = out(a, o.r * (1.55 + 0.5 * rand(i * 2.7)), o.y + o.top * (0.25 + 0.75 * rand(i * 5.9)) + 0.4 * sin(o.clock * 0.9 + i * 2))
		local size = (0.7 + 0.8 * back) * Ease.back(at(o.s, 0.04 * i, 0.04 * i + 0.4))
		if size > 0.05 then
			local lit = if (o.clock * 0.35 + rand(i * 8.3)) % 1 < 0.4 then 1 else 0.25
			pane(d, CF(p) * ANG(0.3 * sin(o.clock * 0.7 + i), a + 0.7 * sin(o.clock * 0.5 + i * 1.7), 0.35 * sin(o.clock * 0.6 + i * 2.3)), size, size * 1.35, look, lit, 1)
		end
	end
	d:emit("sparkle", CF(0, o.y + o.top * 0.6, 0), V3(o.r * 3, o.top, o.r * 2), 1.2, 1.5 * on, run(look.hot, look.flame))
	d:emit("mist", CF(0, o.y + 0.5, 0), V3(o.r * 3, 0.6, o.r * 2), 1.7, 1.3 * on, run(look.color:Lerp(BLACK, 0.35), look.deep))
end

-- everything that goes on around it for as long as it stands there: low flames in its colour, and what its sign brings
function Devil.air(d: Draw, o: Place, look: Look)
	if o.s <= 0 then
		return
	end
	(AIR[look.sign] or AIR.fire)(d, o, look)
	local tone, on = Devil.tone(look), Ease.outCubic(at(o.s, 0, 0.3))
	local n = if d.low then 5 else 11
	for i = 1, n do
		local own = o.clock * (1.1 + 0.5 * rand(i * 1.9)) + rand(i * 3.3)
		local k = floor(own)
		local a = (i + 0.7 * rand(i + k * 1.7)) / n * 2 * pi
		local back = 0.5 + 0.5 * cos(a)
		Blaze.tongue(d, V3(sin(a) * o.r * 1.35, o.y, cos(a) * o.r * 0.95), V3(sin(a) * 0.15, 1, 0), (1.3 + 3.2 * back) * (0.7 + 0.6 * rand(i * 2.1 + k)) * on, own % 1, o.clock, i, tone, i % 2 == 0)
	end
end

-- ───────────────────────── its grimoire ─────────────────────────
local FROM = { V3(30, 26, 10), V3(-26, 30, 12), V3(24, -16, 6), V3(-28, -12, 8) } -- where the chains come from, seen from the book

-- the chains that hold the book until they break. t = seconds of the gift
function Devil.chains(d: Draw, book: Vector3, t: number, clock: number, size: number, look: Look)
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
			d:sparks(tie, s, { n = 14, seed = i * 7, color = look.color, color2 = look.hot, speed = 24, gravity = 26, drag = 1.4, size = 0.3, long = 3, life = 0.5 })
			d:ring(CF(tie) * ANG(pi / 2, 0, 0), 0.6 + 4 * Ease.outCubic(at(s, 0, 0.3)), 0.5 * (1 - at(s, 0, 0.3)) + 0.04, look.hot, 1 - at(s, 0, 0.3))
		end
	end
end

return Devil
