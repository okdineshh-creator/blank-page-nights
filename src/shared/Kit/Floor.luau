--!strict
-- What an attack does to the floor. Floor.warn shows enemy attacks before they land, drawn from the same pieces the
-- server tests with, so what is drawn is exactly what hurts. Floor.plain is the effect of any attack without a file.
local Ease = require(script.Parent.Ease)
local DrawModule = require(script.Parent.Draw)
local Theme = require(script.Parent.Parent.Theme)
local Shapes = require(script.Parent.Parent.Rules.Shapes)

type Draw = DrawModule.Draw
type Piece = Shapes.Piece

local DANGER, WHITE = Theme.Color.danger, Theme.Color.pageWhite
local HOT = DANGER:Lerp(WHITE, 0.55)
local CALM, SAFE = Color3.fromHex("2B7059"), Color3.fromHex("8FE8BC") -- a quiet green place in the red, with a clear edge
local UP = 0.16 -- just above the ground
local LEAD = 1 -- later blows show this long before they land
local LINE = 0.32
local GONE = 0.14 -- the mark flashes and leaves

local Floor = {}

-- The pieces of an attack, with times counted from the start of the effect.
function Floor.pieces(c: any): { Piece }
	local at, look: Vector3 = c.root.Position, c.root.LookVector
	local spots: { { number } }? = nil
	if c.spots then
		local list = {}
		for i, s in c.spots do
			list[i] = { s.X, s.Z }
		end
		spots = list
	end
	return Shapes.pieces(c.attack, {
		x = at.X, z = at.Z, face = Shapes.faceTo(0, 0, look.X, look.Z), tx = c.to.X, tz = c.to.Z, hitAt = c.hit, spots = spots, arena = c.arena or 54, way = c.way,
	})
end

local function flat(x: number, z: number, face: number?, up: number?): CFrame
	return CFrame.new(x, UP + (up or 0), z) * CFrame.Angles(0, math.rad(face or 0), 0)
end

local function outline(d: Draw, cf: CFrame, wide: number, long: number, color: Color3, alpha: number)
	d:box(cf * CFrame.new(-wide, 0.03, -long / 2), Vector3.new(LINE, 0.06, long), color, alpha)
	d:box(cf * CFrame.new(wide, 0.03, -long / 2), Vector3.new(LINE, 0.06, long), color, alpha)
	d:box(cf * CFrame.new(0, 0.03, -long), Vector3.new(wide * 2 + LINE, 0.06, LINE), color, alpha)
	d:box(cf * CFrame.new(0, 0.03, 0), Vector3.new(wide * 2 + LINE, 0.06, LINE), color, alpha)
end

-- arrows running along a strip
local function arrows(d: Draw, cf: CFrame, wide: number, long: number, t: number, color: Color3, alpha: number)
	local gap = math.max(5, wide * 1.6)
	local n = math.floor(long / gap)
	for i = 0, n do
		local z = (i + (t * 1.7) % 1) * gap
		if z < long - 1 then
			local a = alpha * math.min(1, z / 4, (long - z) / 4)
			for side = -1, 1, 2 do
				d:box(cf * CFrame.new(side * wide * 0.3, 0.05, -z + wide * 0.24) * CFrame.Angles(0, math.rad(side * 40), 0), Vector3.new(0.4, 0.06, wide * 0.85), color, a)
			end
		end
	end
end

-- The way through a ring: a green lane from the ring, wherever it is by now, to the edge.
local function lane(d: Draw, cf: CFrame, p: Piece, from: number, now: number, alpha: number)
	local long = p.range - from
	if long < 1 then
		return
	end
	d:ring(cf * CFrame.new(0, 0.02, 0), p.range, long, CALM, 0.8 * alpha, p.angle)
	d:ring(cf * CFrame.new(0, 0.05, 0), p.range, LINE * 1.6, SAFE, alpha, p.angle)
	for side = -1, 1, 2 do
		d:box(cf * CFrame.Angles(0, math.rad(side * p.angle / 2), 0) * CFrame.new(0, 0.05, -from - long / 2), Vector3.new(LINE * 1.6, 0.06, long), SAFE, alpha)
	end
	-- light runs along it, against the ring: come in here
	local run = (now * 0.9) % 1
	d:ring(cf * CFrame.new(0, 0.05, 0), p.range - long * run, 0.5, SAFE, 0.8 * alpha * math.min(1, run * 5, (1 - run) * 5), p.angle * 0.8)
end

-- x: 0 when it appears, 1 when it lands. after: seconds since it landed, below 0 before
local function mark(d: Draw, p: Piece, now: number, x: number, after: number, first: boolean)
	local pop = Ease.back(math.min(1, x * 6))
	local last = Ease.at(x, 0.84, 1)
	local gone = if after > 0 then 1 - after / GONE else 1
	local color = if after > 0 then WHITE elseif last > 0 and math.floor(now * 22) % 2 == 0 then HOT else DANGER
	local base, core, edge = 0.26 * gone, (0.3 + 0.25 * last) * gone, 0.95 * gone
	if not first then
		base, core, edge = base * 0.6, core * 0.6, edge * 0.55
	end
	if p.kind == "circle" then
		local cf = flat(p.x, p.z)
		d:disc(cf, p.radius * pop, color, base)
		d:disc(cf * CFrame.new(0, 0.03, 0), p.radius * x, color, core)
		d:ring(cf * CFrame.new(0, 0.06, 0), p.radius * pop, LINE, color, edge)
	elseif p.kind == "cone" then
		local cf = flat(p.x, p.z, p.face)
		d:disc(cf, p.range * pop, color, base, p.angle)
		d:disc(cf * CFrame.new(0, 0.03, 0), p.range * x, color, core, p.angle)
		d:ring(cf * CFrame.new(0, 0.06, 0), p.range * pop, LINE, color, edge, p.angle)
		for side = -1, 1, 2 do
			d:box(cf * CFrame.Angles(0, math.rad(side * p.angle / 2), 0) * CFrame.new(0, 0.06, -p.range * pop / 2), Vector3.new(LINE, 0.06, p.range * pop), color, edge)
		end
	elseif p.kind == "strip" or p.kind == "dash" then
		local cf = flat(p.x, p.z, p.face)
		local wide = p.radius * pop
		d:box(cf * CFrame.new(0, 0, -p.range / 2), Vector3.new(wide * 2, 0.06, p.range), color, base)
		d:box(cf * CFrame.new(0, 0.03, -p.range * x / 2), Vector3.new(wide * 2, 0.06, p.range * x), color, core)
		outline(d, cf, wide, p.range, color, edge)
		if p.kind == "dash" and first then
			arrows(d, cf, p.radius, p.range, now, HOT, 0.75 * gone)
		end
	elseif p.kind == "arm" then
		local cf = flat(p.x, p.z, Shapes.armFace(p, now))
		d:box(cf * CFrame.new(0, 0, -p.range / 2), Vector3.new(p.radius * 2 * pop, 0.06, p.range), color, base + 0.1)
		d:box(cf * CFrame.new(0, 0.03, -p.range * x / 2), Vector3.new(p.radius * 2, 0.06, p.range * x), color, core)
		outline(d, cf, p.radius * pop, p.range, color, edge)
		d:ring(flat(p.x, p.z, p.face), p.range, 0.5, DANGER, 0.4 * gone, math.min(360, p.angle + 12))
	elseif p.kind == "ring" then
		-- a ring with an opening is drawn from behind it, and the opening is a lane of its own
		local arc = 360 - p.angle
		local cf = flat(p.x, p.z, p.face + 180)
		local front = math.clamp((now - p.at) * p.speed, 0, p.range)
		if p.angle > 0 then
			lane(d, flat(p.x, p.z, p.face), p, math.max(front, 3), now, (if first then 1 else 0.4) * pop * gone)
		end
		d:ring(cf, p.range, LINE, DANGER, 0.5 * gone, arc)
		if front <= 0 then
			if p.angle > 0 and first then
				d:disc(cf, p.range * pop, color, 0.13 + 0.1 * last, arc)
			end
			d:disc(cf, math.max(p.radius, 2.4) * pop, color, base + 0.1)
			d:ring(cf * CFrame.new(0, 0.05, 0), math.max(p.radius, 2.4) * (2.2 - 1.2 * x), LINE, color, edge)
		else
			local thick = math.min(p.radius, front)
			d:ring(cf * CFrame.new(0, 0.05, 0), front, thick, DANGER, 0.55 * gone, arc)
			d:ring(cf * CFrame.new(0, 0.08, 0), front, LINE, HOT, gone, arc)
		end
	elseif p.kind == "flood" then
		local cf = flat(p.x, p.z)
		d:disc(cf, p.range, color, base + 0.04)
		d:disc(cf * CFrame.new(0, 0.03, 0), p.range * x, color, core * 0.8)
		d:ring(cf * CFrame.new(0, 0.06, 0), p.range, LINE * 1.6, color, edge)
		-- where it is safe: another colour and also another shape, light that rises
		for i, spot in p.spots or {} do
			local safe = flat(spot[1], spot[2], 0, 0.1)
			d:disc(safe, p.radius * pop, CALM, 0.88 * gone)
			d:ring(safe * CFrame.new(0, 0.04, 0), p.radius * pop, 0.6, SAFE, gone)
			for k = 0, 1 do
				local rise = (now * 0.9 + k * 0.5 + i * 0.2) % 1
				d:ring(safe * CFrame.new(0, 0.2 + rise * 4.5, 0), p.radius * (1 - 0.1 * rise), 0.22, SAFE, 0.8 * (1 - rise) * gone)
			end
		end
	end
end

-- Draws every blow that is on its way. now: seconds since the attack started. False once all have landed.
function Floor.warn(d: Draw, now: number, pieces: { Piece }): boolean
	local busy, shown, soon = false, 0, math.huge
	local spot: string? = nil
	for i, p in pieces do
		local still = p.till > p.at -- a piece that moves stays until it arrives
		local over = if still then p.till else p.at
		if now < over + GONE then
			busy = true
			local from = if i == 1 then 0 else math.max(0, p.at - LEAD)
			if now >= from then
				-- several blows on one spot: only the next one
				local here = `{p.kind}{math.floor(p.x)}/{math.floor(p.z)}/{math.floor(p.face)}`
				if here ~= spot or now > over then
					spot = here
					shown += 1
					soon = math.min(soon, p.at)
					local x = Ease.at(now, from, math.max(p.at, from + 0.01))
					-- what lands next is drawn strongly, and of two rings only the one that comes first
					local first = if p.kind == "ring" then shown == 1 else shown <= 3 or p.at <= soon or p.kind == "circle"
					mark(d, p, now, x, now - over, first)
				end
			end
		end
	end
	return busy
end

-- How long Floor.plain needs.
function Floor.length(c: any): number
	local last = c.hit
	if c.attack.shape == "bolt" or c.attack.shape == "chain" then
		last += 0.1 * #(c.spots or { 1 })
	else
		for _, p in Floor.pieces(c) do
			last = math.max(last, p.till)
		end
	end
	return last + 0.6
end

-- The simplest honest effect: light flies over or gathers, the area lights up when it hurts.
function Floor.plain(d: Draw, t: number, c: any)
	local color = c.color
	local from: Vector3 = c.from.Position
	local shape = c.attack.shape
	local gather = Ease.at(t, 0, math.min(c.hit, 0.35))
	if gather < 1 then
		d:ball(from, 0.5 + 1.1 * gather, color.light, 0.9 * (1 - gather))
		d:ring(CFrame.new(from) * CFrame.Angles(math.rad(90), 0, 0), 2.4 * (1 - gather) + 0.3, 0.16, color.main, gather)
	end
	if shape == "bolt" or shape == "chain" then
		local size = if c.heavy then 1.7 else 1
		for i, spot in c.spots or { c.to } do
			local hit = c.hit + (i - 1) * (c.attack.gap or 0.08)
			local x = Ease.at(t, math.max(0, hit - math.min(c.hit, 0.6)), hit)
			local to = (if i == 1 then c.target() else spot) + Vector3.new(0, 2.6, 0)
			local at = from:Lerp(to, x) + Vector3.new(0, 1.6 * Ease.bump(x), 0)
			if x > 0 and x < 1 then
				d:ball(at, 1.1 * size, color.light, 1)
				d:ball(at, 1.9 * size, color.main, 0.35)
				for k = 1, if d.low then 2 else 5 do
					local back = math.max(0, x - k * 0.05)
					d:ball(from:Lerp(to, back) + Vector3.new(0, 1.6 * Ease.bump(back), 0), (1 - k * 0.15) * size, color.main, 0.7 - k * 0.12)
				end
			end
			d:sparks(to, t - hit, { n = 9, seed = c.seed + i, color = color.light, color2 = color.main, speed = 16 * size, spread = 1, gravity = 26, size = 0.4 * size, life = 0.45 })
		end
		return
	end
	for i, p in Floor.pieces(c) do
		local since = t - p.at
		local moving = p.till > p.at
		local fade = if moving then (if t < p.till then 1 else 1 - (t - p.till) / 0.4) else 1 - since / 0.45
		if since >= 0 and fade > 0 then
			local cf = flat(p.x, p.z, p.face)
			local open = Ease.outQuint(math.min(1, since / 0.2))
			if p.kind == "circle" or p.kind == "flood" then
				local r = if p.kind == "flood" then p.range else p.radius
				d:disc(cf, r * open, color.main, 0.5 * fade)
				d:ring(cf * CFrame.new(0, 0.05, 0), r * open, 0.9 * fade, color.light, fade)
				d:wall(cf, r * open * 0.96, 3.4 * fade, color.main, 0.35 * fade)
				d:sparks((cf * CFrame.new(0, 0.5, 0)).Position, since, { n = 10, seed = c.seed + i, color = color.light, color2 = color.main, speed = 18, spread = 0.7, gravity = 32, size = 0.45, life = 0.5 })
			elseif p.kind == "cone" then
				d:disc(cf, p.range * open, color.main, 0.5 * fade, p.angle)
				d:ring(cf * CFrame.new(0, 0.05, 0), p.range * open, 1.1 * fade, color.light, fade, p.angle)
			elseif p.kind == "strip" then
				d:box(cf * CFrame.new(0, 0, -p.range * open / 2), Vector3.new(p.radius * 2 * fade, 0.08, p.range * open), color.main, 0.7 * fade)
				d:box(cf * CFrame.new(0, 1.4, -p.range * open / 2), Vector3.new(p.radius * 0.5 * fade, 0.5 * fade, p.range * open), color.light, fade)
			elseif p.kind == "ring" then
				local front = math.clamp(since * p.speed, 0, p.range)
				d:ring(cf, front, math.max(0.6, p.radius), color.main, 0.6 * fade)
				d:wall(cf, front, 2.6, color.light, 0.45 * fade)
			elseif p.kind == "arm" then
				local arm = flat(p.x, p.z, Shapes.armFace(p, t))
				d:box(arm * CFrame.new(0, 0.9, -p.range / 2), Vector3.new(p.radius * 1.4, 1, p.range), color.main, 0.6 * fade)
				d:box(arm * CFrame.new(0, 0.9, -p.range / 2), Vector3.new(p.radius * 0.5, 0.6, p.range), color.light, fade)
			else
				local x, z = Shapes.dashAt(p, t)
				for k = 0, 4 do
					d:ball(Vector3.new(x, 2, z) - cf.LookVector * k * 1.6, Vector3.new(1, 1, 1) * (2.6 - k * 0.4), color.main, (0.6 - k * 0.1) * fade)
				end
			end
		end
	end
end

return Floor
