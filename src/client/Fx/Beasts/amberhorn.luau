--!strict
-- Amberhorn's attacks: Horn Poke, Toss and Flower Bed, and the three it uses as a wild beast.
-- It fights on foot: it prowls in front of the enemy, charges with its horn down, or comes up from under the ground.
local Kit = require(game:GetService("ReplicatedStorage").Shared.Kit)
local S = require(script.Parent.Parent.Common.Shapes)
local Ease, Draw = Kit.Ease, Kit.Draw
type D = Kit.Draw

local hex = Color3.fromHex
local AMBER, AMBER_DEEP, PALE = hex("F59A22"), hex("A84C18"), hex("FFE09A")
local LEAF, MOSS, GLOW = hex("A9D848"), hex("5F9130"), hex("E8FF8A")
local SOIL, TURF, DUST, DUST_RIM = hex("5B4030"), hex("7FA63C"), hex("C9AE8C"), hex("8A6E52")
local UP = Vector3.new(0, 1, 0)

-- standing at `at`, looking along the ground toward `look`
local function facing(at: Vector3, look: Vector3, spare: CFrame): CFrame
	local flat = Vector3.new(look.X - at.X, 0, look.Z - at.Z)
	return if flat.Magnitude < 0.5 then CFrame.new(at) * spare.Rotation else CFrame.lookAt(at, at + flat)
end
-- from the beast to its target: direction and distance along the ground
local function toward(c: any, to: Vector3): (Vector3, number)
	local flat = Vector3.new(to.X - c.root.X, 0, to.Z - c.root.Z)
	return if flat.Magnitude < 0.5 then c.root.LookVector else flat.Unit, flat.Magnitude
end

-- ───── pieces ─────
-- a flower that opens: petals stand on cf. open 0 to 1
local function flower(d: D, cf: CFrame, size: number, open: number, petals: number, flatness: number, main: Color3, tip: Color3)
	if open <= 0.02 then
		return
	end
	local lean = math.rad(Ease.lerp(4, flatness, open))
	local long = size * (0.35 + 0.65 * math.min(1, open))
	for i = 1, petals do
		local at = cf * CFrame.Angles(0, i / petals * 2 * math.pi, 0) * CFrame.Angles(-lean, 0, 0)
		d:ball(at * CFrame.new(0, long * 0.5, 0), Vector3.new(long * 0.5, long, long * 0.12), main, 1, "smooth")
		d:ball(at * CFrame.new(0, long * 0.56, long * 0.04), Vector3.new(long * 0.24, long * 0.72, long * 0.09), tip, 1, "smooth")
	end
	d:ball(cf * CFrame.new(0, size * 0.1, 0), size * 0.34 * open, GLOW, 1)
end

-- leaves and soil thrown up
local function debris(d: D, at: Vector3, t: number, size: number, seed: number, up: Vector3?)
	d:sparks(at, t, { n = math.floor(6 + size * 1.6), seed = seed, color = SOIL, color2 = TURF, up = up, speed = 15 + size * 3, spread = 0.34, gravity = 62, size = 0.42 + size * 0.1, life = 0.85, kind = "box", mat = "smooth" })
	d:sparks(at, t, { n = math.floor(5 + size * 1.5), seed = seed + 5, color = LEAF, color2 = AMBER, up = up, speed = 17 + size * 3, spread = 0.6, gravity = 16, drag = 2.4, size = 0.34 + size * 0.05, long = 2, life = 1, mat = "smooth" })
end

-- dust that rolls away, softly outlined
local function dust(d: D, c: any, at: Vector3, t: number, n: number, size: number, spread: number, life: number, seed: number)
	S.puffs(d, c, at, t, { n = n, size = size, spread = spread, rise = size * 0.5, life = life, color = DUST, rim = DUST_RIM, seed = seed, alpha = 0.92 })
end

-- one clod of turf that jumps out of the ground and sinks back. h 0 to 1
local function clod(d: D, at: Vector3, dir: Vector3, size: number, h: number, seed: number)
	if h <= 0.02 then
		return
	end
	local r = Ease.rand(seed) - 0.5
	local cf = CFrame.lookAt(at, at + dir) * CFrame.new(0, size * (h * 0.75 - 0.6), 0) * CFrame.Angles(-0.7 * h + r * 0.5, r * 1.6, r * 0.9)
	d:ball(cf, Vector3.new(size * (1.25 + r * 0.7), size * 1.15, size * 0.8), SOIL, 1, "smooth")
	d:ball(cf * CFrame.new(0, size * 0.16, -size * 0.2), Vector3.new(size * (1.3 + r * 0.7), size * 1.2, size * 0.62), TURF, 1, "smooth")
end
local function crater(d: D, at: Vector3, t: number, radius: number, n: number, height: number, seed: number)
	local up = Ease.back(Ease.at(t, 0, 0.16)) * (1 - Ease.smooth(Ease.at(t, 0.7, 1.25)))
	if t < 0 or up <= 0.01 then
		return
	end
	local count = if d.low then math.ceil(n * 0.6) else n
	for i = 1, count do
		local r = Ease.rand(seed + i * 3)
		local a = (i + r * 0.5) / count * 2 * math.pi + seed
		local dir = Vector3.new(math.cos(a), 0, math.sin(a))
		local wide, tall = radius * (0.52 + 0.3 * r), height * (1.1 + 0.8 * Ease.rand(seed + i))
		-- every flap of turf stands on its edge and leans outward, soil side in, like the petals of its flowers
		local cf = CFrame.lookAt(at, at + dir) * CFrame.new(0, 0, -radius * (0.6 + 0.12 * r)) * CFrame.Angles(-0.12 - 0.42 * up - 0.24 * r, 0, (r - 0.5) * 0.5) * CFrame.new(0, tall * (0.5 * up - 0.28), 0)
		d:ball(cf, Vector3.new(wide, tall, wide * 0.34), SOIL, 1, "smooth")
		d:ball(cf * CFrame.new(0, tall * 0.02, -wide * 0.11), Vector3.new(wide * 1.03, tall * 1.03, wide * 0.24), if i % 3 == 0 then TURF:Lerp(GLOW, 0.22) else TURF, 1, "smooth")
	end
end

-- ───── ways to move ─────
-- between attacks: heavy steps along an arc in front of the enemy, never turning its back
local function prowl(t: number, c: any): CFrame
	local to = c.target()
	local away = Vector3.new(c.home.X - to.X, 0, c.home.Z - to.Z)
	local dir = if away.Magnitude < 1 then Vector3.new(0, 0, 1) else away.Unit
	local at = to + CFrame.Angles(0, math.rad(64) * math.sin(t * 0.95), 0):VectorToWorldSpace(dir) * (10.5 + 1.6 * math.sin(t * 1.9))
	return facing(Vector3.new(at.X, c.home.Y, at.Z), to, c.home)
end

-- a step back, a gallop with the horn down, a skid
local REACH = 4.8 -- how far the horn is in front of its feet
local function charge(t: number, c: any): CFrame
	local to = c.target()
	local dir, far = toward(c, to)
	local run = Ease.inQuad(Ease.at(t, c.hit * 0.28, c.hit * 0.94))
	local step = -1.8 * Ease.outQuad(Ease.at(t, 0, c.hit * 0.26)) * (1 - run) + math.max(0, far - REACH) * run + 1.8 * Ease.outCubic(Ease.at(t, c.hit + 0.06, c.hit + 0.3))
	return facing(c.root.Position + dir * step, c.root.Position + dir * 99, c.root)
end

-- digs itself in, runs under the ground, comes up under the enemy
local function burrow(t: number, c: any, to: Vector3): CFrame
	local dir, far = toward(c, to)
	local x = t / c.hit
	local down = Ease.inQuad(Ease.at(x, 0.26, 0.46))
	local up = Ease.at(x, 0.9, 1)
	local along = Ease.smooth(Ease.at(x, 0.46, 0.88)) * math.max(0, far - 2.4) + 1.2 * Ease.at(x, 0.1, 0.46)
	local leap = 2.6 * Ease.bump(Ease.at(t, c.hit - 0.04, c.hit + 0.62))
	return facing(c.root.Position + dir * along, c.root.Position + dir * 99, c.root) * CFrame.new(0, -8.5 * down * (1 - Ease.outQuad(up)) + leap, 0)
end

-- the ground humps up where it runs under it
local function hump(d: D, t: number, c: any, to: Vector3, width: number)
	local dir, far = toward(c, to)
	local side = Vector3.new(-dir.Z, 0, dir.X)
	local n = if d.low then 6 else 9
	for i = 1, n do
		local x = i / n
		local when = c.hit * (0.42 + 0.5 * x)
		local h = Ease.pop(Ease.at(t, when, when + 0.55), 0.22)
		if h > 0.01 then
			local at = c.root.Position + dir * far * x + side * math.sin(i * 2.1) * 0.7
			local w = width * (0.9 + 0.5 * Ease.rand(i * 3.1))
			d:ball(at + UP * (h * 0.7 - 0.5), Vector3.new(w, 1.3 + w * 0.5 * h, w), SOIL, 1, "smooth")
			clod(d, at + side * w * (if i % 2 == 0 then 0.4 else -0.4), side * (if i % 2 == 0 then 1 else -1), w * 0.5, h, i)
		end
	end
	local x = Ease.at(t, c.hit * 0.42, c.hit * 0.92)
	if x > 0 and x < 1 then
		local head = c.root.Position + dir * far * x
		d:light(head + UP, GLOW, 12, 1.4)
		debris(d, head, (t * 5) % 1 * 0.3, 0.6, math.floor(t * 5))
	end
end

-- comes up through the ground: a ring of turf, leaves, one flower for each time it lands a hit
local function erupt(d: D, h: number, c: any, at: Vector3, radius: number, slabs: number)
	if h < 0 then
		return
	end
	crater(d, at, h, radius, slabs, radius * 0.5, c.seed)
	S.cracks(d, at, radius * 1.7, 6, Ease.outQuint(Ease.at(h, 0, 0.2)), SOIL:Lerp(S.ink, 0.5), GLOW, 1 - Ease.at(h, 0.7, 1.2), c.seed, 2)
	d:disc(CFrame.new(at + UP * 0.16), radius * 0.62, SOIL:Lerp(S.ink, 0.35), 1 - Ease.at(h, 0.7, 1.2))
	local floor = S.ground(c, at, 0.15)
	S.wave(d, floor, Ease.at(h, 0, 0.42), radius * 0.4, radius * 1.7, radius * 0.26, GLOW, 1, AMBER_DEEP)
	S.wave(d, floor * CFrame.new(0, 0.1, 0), Ease.at(h, 0.08, 0.6), radius * 0.3, radius * 1.4, radius * 0.12, PALE, 0.9)
	debris(d, at + UP, h, radius * 0.7, c.seed)
	dust(d, c, at, h, 7, radius * 0.36, radius * 1.5, 0.6, c.seed)
	d:light(at + UP * 4, GLOW, radius * 3, 3 * (1 - Ease.at(h, 0, 0.4)))
end

local Amberhorn = {}
Amberhorn["amberhorn.fight"] = { move = prowl }

-- ───── Horn Poke ─────
Amberhorn["amberhorn.basic"] = {
	length = function(c: any): number
		return c.hit + 0.8
	end,
	move = function(t: number, c: any): CFrame?
		return if t < c.hit + 0.3 then charge(t, c) else nil
	end,
	draw = function(d: D, t: number, c: any)
		local to = c.target()
		local dir, far = toward(c, to)
		local side = Vector3.new(-dir.Z, 0, dir.X)
		-- it kicks off, and tears two strips of turf out of the ground
		dust(d, c, c.root.Position - dir * 2.5, t - c.hit * 0.24, 6, 2, 3, 0.45, c.seed)
		local n = if d.low then 5 else 11
		for i = 1, n do
			local x = i / n
			local when = c.hit * (0.28 + 0.66 * math.sqrt(x))
			local h = Ease.pop(Ease.at(t, when, when + 0.5), 0.2)
			local k = if i % 2 == 0 then 1 else -1
			clod(d, c.root.Position + dir * (math.max(0, far - REACH) * x) + side * k * (1.2 + 0.5 * Ease.rand(i)), side * k + dir * 0.4, 1 + 0.9 * Ease.rand(i * 3), h, i * 2)
		end
		-- the drop of sap draws a line through the air
		local rush = Ease.at(t, c.hit * 0.3, c.hit * 0.6) * (1 - Ease.at(t, c.hit - 0.02, c.hit + 0.08))
		if rush > 0 then
			local head = (charge(t, c) * CFrame.new(0, 1.7, -REACH)).Position
			d:ball(Draw.along(head - dir * 5 * rush, dir), Vector3.new(1.5, 11 * rush, 1.5), AMBER, 0.4)
			d:ball(Draw.along(head - dir * 3.4 * rush, dir), Vector3.new(0.7, 8 * rush, 0.7), GLOW, 0.85)
			for i = 1, if d.low then 3 else 7 do
				local at = head + side * math.sin(i * 2.4) * 3 + UP * (math.cos(i * 2.4) * 2 + 1) - dir * (Ease.rand(i + math.floor(t * 24)) * 7)
				d:beam(at, at - dir * 4, 0.12, PALE, 0.7 * rush)
			end
		end

		local h = t - c.hit
		-- the horn goes up like a spoon
		local swing = Ease.at(t, c.hit - 0.05, c.hit + 0.16)
		if swing > 0 and swing < 1 then
			local cf = charge(c.hit, c) * CFrame.new(0, 2.6, -1.6) * CFrame.Angles(0, 0, math.rad(90)) * CFrame.Angles(0, math.rad(Ease.lerp(-70, 52, Ease.outCubic(swing))), 0)
			S.blade(d, cf, 6.4, 40 + 110 * Ease.bump(swing), 2.2, PALE, 1 - swing ^ 3, AMBER_DEEP, 4)
		end
		if h >= 0 then
			local at = S.chest(to)
			local x = Ease.at(h, 0, 0.2)
			S.split(d, c, 0.55 * (1 - x), 0.8 * (1 - x), function(off, color, alpha)
				S.star(d, c, at + off, 6.4 * Ease.outQuint(math.min(1, x * 2)), color, alpha, 0.3, 8, 0.07)
			end)
			S.rush(d, c, at, Ease.at(h, 0, 0.3), 2.4, 9, 12, PALE, 0.95, c.seed)
			S.wave(d, S.ground(c, to), Ease.at(h, 0, 0.36), 1, 8, 1.4, GLOW, 1, AMBER_DEEP)
			debris(d, to + UP * 0.6, h, 1.6, c.seed, UP + dir * 0.5)
			-- something always grows where it has been
			flower(d, CFrame.new(to) * CFrame.Angles(0, c.seed, 0), 2.6, Ease.back(Ease.at(h, 0.05, 0.3)) * (1 - Ease.at(h, 0.62, 0.8)), 6, 62, AMBER, PALE)
			d:light(at, GLOW, 14, 2 * (1 - Ease.at(h, 0, 0.3)))
		end
	end,
	cues = { { 0.1, "sound", "amberhorn.charge" }, { "hit", "sound", "amberhorn.horn" }, { "hit", "shake", 0.28 }, { "hit", "split", 0.25 }, { "hit", "burst" } },
}

-- ───── Toss ─────
Amberhorn["amberhorn.special"] = {
	length = function(c: any): number
		return c.hit + (c.attack.stun or 1.4) + 0.6
	end,
	move = function(t: number, c: any): CFrame?
		return if t < c.hit + 0.75 then burrow(t, c, c.to) else nil
	end,
	draw = function(d: D, t: number, c: any)
		local dir = toward(c, c.to)
		-- soil flies backward while it digs, and the hole stays open for a moment
		for i = 0, 2 do
			debris(d, c.root.Position + dir * 2.4, t - c.hit * (0.12 + i * 0.1), 1.1, c.seed + i, UP - dir * 1.1)
		end
		crater(d, c.root.Position + dir * 1.6, t - c.hit * 0.3, 3.2, 6, 1.5, c.seed + 3)
		hump(d, t, c, c.to, 3)
		erupt(d, t - c.hit, c, c.to, c.attack.radius, 9)
		local h = t - c.hit
		if h > 0 then
			local x = Ease.at(h, 0, 0.24)
			local at = S.chest(c.to) + UP * 2
			S.split(d, c, 0.9 * (1 - x), 0.8 * (1 - x), function(off, color, alpha)
				S.star(d, c, at + off, 11 * Ease.outQuint(math.min(1, x * 2)), color, alpha, 0.2, 8, 0.07)
			end)
			-- the enemy hangs over a flower that waits for it, then drops in
			local stun = c.attack.stun or 1.4
			local open = Ease.back(Ease.at(h, 0.2, 0.6)) * (1 - Ease.at(h, stun + 0.35, stun + 0.6)) - 0.5 * Ease.bump(Ease.at(h, stun - 0.04, stun + 0.2))
			flower(d, CFrame.new(c.to) * CFrame.Angles(0, h * 0.4, 0), 6.4, open, if d.low then 6 else 9, 58, AMBER, PALE)
			dust(d, c, c.to, h - stun, 6, 2.4, 5.5, 0.5, c.seed + 2)
			S.wave(d, S.ground(c, c.to, 0.2), Ease.at(h, stun, stun + 0.4), 2, 9, 1.2, PALE, 0.9, AMBER_DEEP)
		end
	end,
	cues = { { 0.08, "sound", "amberhorn.dig" }, { "hit", "sound", "amberhorn.toss" }, { "hit", "impact", 0.06 }, { "hit", "stop", 0.08 }, { "hit", "shake", 0.5 }, { "hit", "split", 0.5 }, { "hit", "burst" } },
}

-- ───── wild ─────
-- the server moves its body along the line; this is what the ground does about it
Amberhorn["amberhorn.wild1"] = {
	length = function(c: any): number
		return c.hit + 1.3
	end,
	draw = function(d: D, t: number, c: any)
		local dir, far = toward(c, c.to)
		local side = Vector3.new(-dir.Z, 0, dir.X)
		if t < c.hit then
			-- one foot scrapes, three times
			for i = 0, 2 do
				local when = c.hit * (0.2 + i * 0.24)
				dust(d, c, c.root.Position + side * 1.6 - dir * 1.4, t - when, 4, 1.8, 2.4, 0.4, i + 1)
				debris(d, c.root.Position + side * 1.6, t - when, 0.7, i + 4, UP - dir * 1.6)
			end
			local x = Ease.at(t, c.hit * 0.5, c.hit)
			S.star(d, c, c.socket("Mouth").Position, 3.4 * Ease.bump(x), PALE, 0.9, t * 3, 8, 0.07)
			return
		end
		local long = math.max(far, c.attack.range or 34)
		local n = if d.low then 7 else 13
		for i = 1, n do
			local x = i / n
			local when = c.hit + 0.42 * x
			local h = Ease.pop(Ease.at(t, when, when + 0.8), 0.16)
			for k = -1, 1, 2 do
				clod(d, c.root.Position + dir * long * (x + 0.02 * k) + side * k * (2.3 + 0.7 * Ease.rand(i + k)), side * k + dir * 0.5, 2 + 1.4 * Ease.rand(i * 3 + k), h, i * 2 + k)
			end
			if i % 3 == 0 then
				debris(d, c.root.Position + dir * long * x, t - when, 1.4, i)
			end
		end
		local front = c.root.Position + dir * long * Ease.at(t, c.hit, c.hit + 0.42)
		d:light(front + UP * 3, GLOW, 16, 2 * (1 - Ease.at(t, c.hit + 0.3, c.hit + 0.7)))
	end,
	cues = { { 0.2, "sound", "amberhorn.scrape" }, { "hit", "sound", "amberhorn.charge" }, { "hit", "shake", 0.35 } },
}

-- roots stand up in a ring that runs outward, twice
Amberhorn["amberhorn.wild2"] = {
	length = function(c: any): number
		return S.last(c) + (c.attack.range or 40) / (c.attack.speed or 26) + 0.5
	end,
	draw = function(d: D, t: number, c: any)
		local mid = c.root.Position
		for i = 0, 2 do
			debris(d, mid + c.root.LookVector * 2.4, t - c.hit * (0.25 + i * 0.2), 1, c.seed + i)
		end
		for k = 1, c.attack.count or 2 do
			local h = t - S.hit(c, k).t
			local r = h * (c.attack.speed or 26)
			local range = c.attack.range or 40
			if h > 0 and r < range + 6 then
				local fade = 1 - Ease.at(r, range - 4, range + 4)
				crater(d, mid, h, 5, 7, 2.4, k)
				local n = math.min(if d.low then 12 else 26, 8 + math.floor(r * 0.8))
				for i = 1, n do
					local a = (i + 0.5 * k + 0.3 * Ease.rand(i * 7 + k)) / n * 2 * math.pi
					local dir = Vector3.new(math.cos(a), 0, math.sin(a))
					local tall = (3.4 + 1.8 * Ease.rand(i * 3 + k)) * fade
					local foot = mid + dir * (r + 0.8 * math.sin(i * 2.4))
					-- a bent root: thick foot, thin tip that curls inward
					local low = Draw.along(foot - UP * 0.4, UP + dir * 0.35)
					d:cone(low, 0.62, tall, SOIL, 1)
					d:ball(low * CFrame.new(0, tall * 0.3, 0), Vector3.new(0.95, tall * 0.62, 0.95), MOSS, 1, "smooth")
					if i % 3 == 0 then
						d:ball(low * CFrame.new(0.5, tall * 0.6, 0) * CFrame.Angles(0, 0, -0.9), Vector3.new(0.4, 1.3, 0.12), LEAF, 1, "smooth")
					end
				end
				d:ring(CFrame.new(mid + UP * 0.14), r + 0.8, 1.6, GLOW, 0.75 * fade)
				d:ring(CFrame.new(mid + UP * 0.1), r - 1.6, 3, SOIL, 0.6 * fade)
			end
		end
	end,
	cues = { { 0.15, "sound", "amberhorn.dig" }, { "hit", "sound", "earth.crack" }, { "hit", "shake", 0.4 } },
}

-- dives, and comes up where you stood
Amberhorn["amberhorn.wild3"] = {
	length = function(c: any): number
		return c.hit + 1.9
	end,
	move = function(t: number, c: any): CFrame?
		local h = t - c.hit
		if h < 0.8 then
			return burrow(t, c, c.to)
		end
		-- goes home the same way
		local x = Ease.at(h, 0.8, 1.8)
		if x >= 1 then
			return nil
		end
		local dir, far = toward(c, c.to)
		local deep = -9 * Ease.smooth(math.min(1, x * 3.4)) * (1 - Ease.outQuad(Ease.at(x, 0.72, 1)))
		return facing(c.root.Position + dir * math.max(0, far - 2.4) * (1 - Ease.smooth(Ease.at(x, 0.3, 0.7))), c.root.Position + dir * 99, c.root) * CFrame.new(0, deep, 0)
	end,
	draw = function(d: D, t: number, c: any)
		local r = c.attack.radius
		crater(d, c.root.Position, t - c.hit * 0.36, 4.5, 8, 2.2, c.seed + 3)
		debris(d, c.root.Position, t - c.hit * 0.36, 3, c.seed)
		hump(d, t, c, c.to, 4.4)
		local shiver = Ease.at(t, c.hit * 0.8, c.hit)
		if shiver > 0 and shiver < 1 then
			S.cracks(d, c.to, r * 0.9, 9, shiver, SOIL, GLOW, 1, c.seed)
		end
		erupt(d, t - c.hit, c, c.to, r * 0.8, 12)
	end,
	cues = { { 0.5, "sound", "amberhorn.dig" }, { "hit", "sound", "amberhorn.toss" }, { "hit", "shake", 0.7 }, { "hit", "burst" } },
}

-- ───── Flower Bed ─────
-- 0.0 it drops out of the sky and lands, 0.45 it rears up and opens its shell: the seed is blinding
-- 0.95 it dives, the light goes with it, 1.35 only humps in the ground, racing to every enemy
-- 2.0 one flower as wide as a house opens under all of them, with the beast standing in it
local BIG = 4.2
local START = 21 -- studs in front of the enemies, on the player's side

-- ground under the enemies, facing away from the caster
local function bed(c: any): CFrame
	return facing(c.to, c.to + (c.to - c.root.Position), c.root)
end

local function flowerBed(d: D, t: number, c: any)
	local f = bed(c)
	local mid = f.Position
	local stand = (f * CFrame.new(0, 0, START)).Position
	-- lands
	local land = t - 0.36
	if land > 0 and land < 1.4 then
		S.wave(d, S.ground(c, stand), Ease.at(land, 0, 0.5), 6, 30, 5, PALE, 1, AMBER_DEEP)
		dust(d, c, stand, land, 14, 7, 25, 0.8, 2)
		S.cracks(d, stand, 24, 9, Ease.outQuint(Ease.at(land, 0, 0.2)), SOIL, GLOW, 1 - Ease.at(land, 0.6, 1), 4)
		debris(d, stand, land, 7, 3)
	end
	-- the seed: slow turning rays and a ring of light
	local blaze = Ease.at(t, 0.55, 0.74) * (1 - Ease.at(t, 1.02, 1.2))
	if blaze > 0 then
		local seed = c.bone("Seed").Position
		for i = 1, if d.low then 6 else 12 do
			local a = i / 12 * 2 * math.pi + t * 0.7
			local dir = (f * CFrame.Angles(0, 0, a)):VectorToWorldSpace(Vector3.new(0, 1, 0.25 * math.sin(i * 2.7)))
			local long = (30 + 10 * math.sin(i * 5)) * blaze
			d:ball(Draw.along(seed + dir * long * 0.5, dir), Vector3.new(1.5 + 0.7 * math.sin(i * 3), long, 1.5), if i % 2 == 0 then GLOW else PALE, 0.5 * blaze)
		end
		S.wave(d, S.facing(d, c, seed), Ease.at(t, 0.72, 1.15), 4, 34, 3, PALE, 0.9)
		d:light(seed, GLOW, 60, 3 * blaze)
		d:motes(CFrame.new(stand), t, { n = 26, radius = 17, height = 24, color = GLOW, size = 0.6, period = 1.3, alpha = blaze })
	end
	-- dives
	local dive = t - 1.2
	local hole = (f * CFrame.new(0, 0, START - 10)).Position
	if dive > 0 and dive < 1.3 then
		crater(d, hole, dive, 9, 9, 3.6, 5)
		d:disc(CFrame.new(hole + UP * 0.2), 7 * Ease.outCubic(Ease.at(dive, 0, 0.15)), SOIL:Lerp(S.ink, 0.4), 1 - Ease.at(dive, 0.7, 1.2))
		debris(d, hole, dive, 9, 6)
		dust(d, c, hole, dive, 10, 6, 17, 0.7, 5)
	end
	-- humps race to every enemy, with light between the clods, and roots close around each one
	local chase = Ease.at(t, 1.28, 1.86)
	if chase > 0 and t < 2.05 then
		local n = if d.low then 4 else 7
		for k, hit in c.hits do
			if k <= 8 then
				local gap = hit.at - hole
				for i = 1, n do
					local x = i / n
					local h = Ease.pop(Ease.at(t, 1.26 + 0.5 * x, 1.26 + 0.5 * x + 0.75), 0.18)
					local wig = Vector3.new(-gap.Z, 0, gap.X).Unit * math.sin(x * 5 + k) * 1.6 * (1 - x)
					d:ball(hole + gap * x + wig + UP * (h * 0.7 - 0.6), Vector3.new(4, 3 * h, 4), if i % 2 == 0 then SOIL else TURF, 1, "smooth")
					d:ball(hole + gap * x + wig + UP * 0.1, Vector3.new(2.4, 3.4 * h, 2.4), GLOW, 0.5 * h)
				end
				local grip = Ease.at(t, 1.72, 1.96)
				for i = 1, if d.low then 3 else 5 do
					local a = i / 5 * 2 * math.pi + k
					local out = Vector3.new(math.cos(a), 0, math.sin(a))
					d:cone(Draw.along(hit.at + out * 2.2, UP * 1.5 - out * 0.75 * grip + out * 0.4), 0.5, 5 * grip, SOIL, 1)
				end
			end
		end
		d:light(mid + UP * 3, GLOW, 40, 2.4 * chase)
	end
	-- opens
	local h = t - 2
	if h < 0 then
		return
	end
	local open = Ease.back(Ease.at(h, 0, 0.34))
	local green = Ease.outCubic(Ease.at(h, 0, 0.7))
	d:disc(CFrame.new(mid + UP * 0.12), 38 * green, MOSS, 0.85)
	d:ring(CFrame.new(mid + UP * 0.2), 38 * green, 3, LEAF, 1)
	-- grass runs outward with it
	for i = 1, if d.low then 18 else 54 do
		local a, r = i * 2.399, 38 * math.sqrt((i - 0.5) / 54)
		local up = Ease.back(Ease.at(green * 38 - r, 0, 7))
		if up > 0.05 and r > 13 then
			local tall = (2.6 + 2.4 * Ease.rand(i)) * up
			d:ball(CFrame.new(mid + Vector3.new(math.cos(a) * r, tall * 0.42, math.sin(a) * r)) * CFrame.Angles(math.rad(14 * math.sin(i + t * 3)), i, 0.16), Vector3.new(0.9, tall, 0.3), if i % 3 == 0 then MOSS else LEAF, 1, "smooth")
		end
	end
	-- the flower: long petals below, short ones above, a ring of light between
	for ring = 1, 2 do
		local n = if ring == 1 then 11 else 8
		local long = if ring == 1 then 25 else 16
		local lean = math.rad(if ring == 1 then Ease.lerp(8, 74, open) else Ease.lerp(2, 47, open))
		for i = 1, n do
			local wave = 0.05 * math.sin(t * 5 + i * 1.7)
			local at = f * CFrame.new(0, 0.6 * ring, 0) * CFrame.Angles(0, (i + ring * 0.5) / n * 2 * math.pi, 0) * CFrame.new(0, 0, -2.5) * CFrame.Angles(-lean + wave, 0, 0)
			local l = long * math.min(1, 0.3 + open * 0.7)
			d:ball(at * CFrame.new(0, l * 0.5, 0), Vector3.new(l * 0.42, l, 1.6), if ring == 1 then AMBER else hex("FFC04D"), 1, "smooth")
			d:ball(at * CFrame.new(0, l * 0.6, 0.55), Vector3.new(l * 0.2, l * 0.7, 1.1), if ring == 1 then AMBER_DEEP else AMBER, 1, "smooth")
			if not d.low then
				d:ball(at * CFrame.new(0, l * 0.92, 0.2), Vector3.new(l * 0.13, l * 0.13, 1), PALE, 1)
			end
		end
	end
	for i = 1, if d.low then 6 else 14 do
		local a = i / 14 * 2 * math.pi + t * 0.3
		local tall = (9 + 2 * math.sin(i * 2.6)) * open
		local top = mid + Vector3.new(math.cos(a) * 6.4, tall, math.sin(a) * 6.4)
		d:beam(mid + Vector3.new(math.cos(a) * 3.4, 1, math.sin(a) * 3.4), top, 0.3, LEAF, 1, "smooth")
		d:ball(top, 1.2 * open, GLOW, 1)
	end
	-- a flower under everyone it hit
	for k, hit in c.hits do
		if k <= 8 then
			flower(d, CFrame.new(hit.at + UP * 0.1) * CFrame.Angles(0, k, 0), 7, Ease.back(Ease.at(h, 0.06 + k * 0.02, 0.4 + k * 0.02)), if d.low then 5 else 7, 56, PALE, AMBER)
		end
	end
	-- the blow itself
	local x = Ease.at(h, 0, 0.3)
	S.split(d, c, 3 * (1 - x), 0.8 * (1 - x), function(off, color, alpha)
		S.star(d, c, mid + UP * 9 + off, 46 * Ease.outQuint(math.min(1, x * 1.8)), color, alpha, 0.2, 12, 0.05)
	end)
	d:ball(mid + UP * 6, 8 + 40 * Ease.outQuad(Ease.at(h, 0, 0.14)), PALE, 0.9 * (1 - Ease.at(h, 0.02, 0.18)))
	for ring = 0, 1 do
		S.wave(d, CFrame.new(mid + UP * (0.4 + ring)), Ease.at(h, ring * 0.1, 0.6 + ring * 0.15), 8, 58, 7 - ring * 3, if ring == 0 then PALE else GLOW, 1, AMBER_DEEP)
	end
	debris(d, mid, h, 12, 9)
	-- petals keep falling
	for i = 1, if d.low then 10 else 30 do
		local s = i * 3.7
		local life = Ease.at(h, 0.1 + 0.3 * Ease.rand(s), 1.5 + 0.6 * Ease.rand(s))
		if life > 0 and life < 1 then
			local a, r = Ease.rand(s + 1) * 2 * math.pi, 6 + 26 * Ease.rand(s + 2) * Ease.outCubic(life)
			local y = 6 + 26 * Ease.outCubic(math.min(1, life * 2.4)) * Ease.rand(s + 3) - 9 * life
			d:ball(CFrame.new(mid + Vector3.new(math.cos(a) * r, math.max(0.3, y), math.sin(a) * r)) * CFrame.Angles(t * 3 + s, t * 2 + s, s), Vector3.new(1.5, 0.2, 0.9), if i % 2 == 0 then PALE else AMBER, 1, "smooth")
		end
	end
	d:light(mid + UP * 12, PALE, 60, 3.4 * (1 - Ease.at(h, 0, 0.7)) + 0.8)
end

Amberhorn["amberhorn.ultimate"] = {
	length = 3.2,
	hit = 2,
	draw = flowerBed,
	cues = {
		{ 0.36, "sound", "amberhorn.land" }, { 0.36, "shake", 0.8 }, { 0.72, "sound", "amberhorn.roar" }, { 0.72, "shake", 0.3 }, { 1.2, "sound", "amberhorn.dig" }, { 1.2, "shake", 0.5 },
		{ "hit", "sound", "amberhorn.bloom" }, { "hit", "shake", 1 }, { "hit", "split", 1 }, { "hit", "flash", "FFE09A" }, { "hit", "burst" },
	},
	scene = {
		beast = function(t: number, c: any): (CFrame?, number)
			local f = bed(c)
			local drop = 30 * (1 - Ease.inQuad(Ease.at(t, 0, 0.36)))
			-- under the ground from 1.35 to 1.7 it moves to the middle of the bed
			return f * CFrame.new(0, drop, if t < 1.5 then START else 5), BIG
		end,
		camera = function(t: number, c: any): (Vector3, Vector3, number, number)
			local f = bed(c)
			-- always in front of it, so its face is what you see. Low while it lands, rising with it as it rears,
			-- sideways over the field while it is under the ground, then thrown back as the flower opens
			local rear = Ease.smooth(Ease.at(t, 0.38, 0.9))
			local eye = (f * Vector3.new(-13, 3, -6)):Lerp(f * Vector3.new(-12, 17, -10), rear)
			local look = (f * Vector3.new(0, 9, START - 6)):Lerp(f * Vector3.new(0, 15, START - 4), rear)
			local side = Ease.smooth(Ease.at(t, 1.02, 1.5))
			eye = eye:Lerp(f * Vector3.new(-22, 13, -13), side)
			look = look:Lerp(f * Vector3.new(1, 0, 3), side)
			local out = Ease.outCubic(Ease.at(t, 1.97, 2.5))
			local drift = Ease.at(t, 2, 3.2)
			eye = eye:Lerp(f * Vector3.new(-24 + 9 * drift, 14 + 4 * drift, -27), out)
			look = look:Lerp(f * Vector3.new(0, 12, 4), out)
			return eye, look, 64 - 6 * rear - 6 * side + 22 * out, 5 - 8 * rear + 3 * out
		end,
		dim = function(t: number): number
			return (0.3 * Ease.at(t, 0.4, 0.7) + 0.3 * Ease.at(t, 1.2, 1.5)) * (1 - Ease.at(t, 1.95, 2.05))
		end,
	},
}

return Amberhorn
