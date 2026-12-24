--!strict
-- Chain Sal's attacks: a whole ship swung round on a chain, the same ship thrown like a hook, and a hull that drops out of the sky twice.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Kit = require(ReplicatedStorage.Shared.Kit)

local Ease = Kit.Ease
local SEA, LIGHT, DEEP = Color3.fromHex("2C7EA6"), Color3.fromHex("8CC4D6"), Color3.fromHex("14405E")
local WOOD, DARK, BRASS, SAIL, SHADE, PATCH = Color3.fromHex("3A2820"), Color3.fromHex("241815"), Color3.fromHex("6E5532"), Color3.fromHex("93856A"), Color3.fromHex("75684F"), Color3.fromHex("6E1E28")
local IRON, LAMP = Color3.fromHex("4A4E56"), Color3.fromHex("FFC469")
local SPRAY = Color3.fromHex("6FAFC4")

local function aim(c: any): CFrame
	if not c.begin then
		local from = c.root.Position
		local gap = Vector3.new(c.to.X - from.X, 0, c.to.Z - from.Z)
		c.begin = CFrame.lookAt(from, from + (if gap.Magnitude > 0.1 then gap else c.root.LookVector))
	end
	return c.begin
end

-- a torn square sail full of wind
local function sail(d: any, at: CFrame, w: number)
	for i = -1, 1 do
		d:box(at * CFrame.new(0, i * w * 0.25, math.abs(i) * w * 0.05) * CFrame.Angles(i * -0.36, 0, 0), Vector3.new(w * (1 - i * 0.06), w * 0.275, w * 0.04), if i == 0 then SHADE else SAIL, 1, "smooth")
		-- the rags along its lower edge
		d:box(at * CFrame.new(i * w * 0.34, -w * 0.38, w * 0.09) * CFrame.Angles(0.36, 0, 0.785 + i * 0.12), Vector3.new(w * 0.23, w * 0.25, w * 0.035), SAIL, 1, "smooth")
	end
end

-- one plank of the hull from a to b, its flat side facing out
local function plank(d: any, at: CFrame, s: number, a: Vector3, b: Vector3, out: Vector3, tall: number, color: Color3)
	local from, to = at:PointToWorldSpace(a * s), at:PointToWorldSpace(b * s)
	local flat = CFrame.lookAt(from:Lerp(to, 0.5), to, (at:VectorToWorldSpace(out)))
	d:box(flat, Vector3.new(tall * s, 0.44 * s, (to - from).Magnitude * 1.05), color, 1, "smooth")
end

-- half a hull: the bow half runs to a sharp stem, the other one ends in a flat stern
local function half(d: any, at: CFrame, s: number, bow: boolean)
	for side = -1, 1, 2 do
		local out = Vector3.new(side, -0.62, 0)
		local mid = Vector3.new(side * 2.3, -0.2, 0)
		local bend = if bow then Vector3.new(side * 2.05, 0, -3.6) else Vector3.new(side * 1.95, 0.2, 5.8)
		local up = Vector3.new(side * 0.86, 1.9, 0)
		plank(d, at, s, mid, bend, out, 4.5, WOOD)
		plank(d, at, s, mid + up, bend + up, out, 0.8, BRASS)
		if bow then
			local stem = Vector3.new(side * 0.12, 0.9, -8.6)
			plank(d, at, s, bend, stem, Vector3.new(side, -0.5, -0.45), 4.3, WOOD)
			plank(d, at, s, bend + up, stem + Vector3.new(0, 1.9, 0), Vector3.new(side, -0.4, -0.45), 0.8, BRASS)
		end
	end
	if bow then
		d:box(at * CFrame.new(0, 1.2 * s, -2.4 * s), Vector3.new(4.4, 0.3, 4.8) * s, DARK, 1, "smooth")
	else
		d:box(at * CFrame.new(0, 1.2 * s, 2.9 * s), Vector3.new(5, 0.3, 5.8) * s, DARK, 1, "smooth")
		d:box(at * CFrame.new(0, 0.4 * s, 5.9 * s) * CFrame.Angles(0.16, 0, 0), Vector3.new(4.6, 4.4, 0.5) * s, WOOD, 1, "smooth")
	end
end

-- a whole ship, 14 studs long at size 1, bow towards the look direction
local function ship(d: any, at: CFrame, s: number)
	local function put(x: number, y: number, z: number): CFrame
		return at * CFrame.new(x * s, y * s, z * s)
	end
	half(d, at, s, true)
	half(d, at, s, false)
	d:box(put(0, -2.3, -0.6), Vector3.new(1.7, 1, 12.4) * s, DARK, 1, "smooth")
	-- an iron ram under the bow and a long spar over it
	d:cone(put(0, -1.5, -5.4) * CFrame.Angles(-1.62, 0, 0), 0.8 * s, 5.4 * s, IRON)
	d:cone(put(0, 2.4, -7) * CFrame.Angles(-1.2, 0, 0), 0.4 * s, 6 * s, DARK)
	d:box(put(0, 3, 4), Vector3.new(4, 2.6, 3.2) * s, WOOD, 1, "smooth")
	d:box(put(0, 4.5, 4), Vector3.new(4.8, 0.6, 4) * s, PATCH, 1, "smooth")
	d:box(put(0, 7, -0.6), Vector3.new(0.6, 11, 0.6) * s, DARK, 1, "smooth")
	sail(d, put(0, 6.6, -1.5), 7 * s)
	d:box(put(0.9, 11.4, -0.6) * CFrame.Angles(0, 0, -0.12), Vector3.new(3.4, 1.3, 0.2) * s, PATCH, 1, "smooth")
	for side = -1, 1, 2 do
		for i = 0, if d.low then 0 else 1 do
			d:box(put(side * 2.7, 0.3, 4 - i * 3) * CFrame.Angles(0, 0, side * -0.55), Vector3.new(0.5, 0.9, 0.9) * s, LAMP, 1)
		end
	end
end

-- a chain between two spots; bend pushes its middle to one side
local function chain(d: any, a: Vector3, b: Vector3, size: number, bend: Vector3)
	local n = math.clamp(math.floor((b - a).Magnitude / (size * 2.3)), 2, if d.low then 9 else 18)
	local last = a
	for i = 1, n do
		local x = i / n
		local here = a:Lerp(b, x) + bend * math.sin(x * math.pi)
		if (here - last).Magnitude > 0.05 then
			d:ball(CFrame.lookAt(last:Lerp(here, 0.5), here) * CFrame.Angles(0, 0, if i % 2 == 0 then 1.571 else 0), Vector3.new(size, size * 0.4, (here - last).Magnitude * 1.22), IRON, 1, "metal")
		end
		last = here
	end
end

-- a crown of water: tongues that jump up around a spot and fall apart
local function crown(d: any, at: CFrame, age: number, r: number, h: number, n: number)
	if age <= 0 or age > 0.75 then
		return
	end
	local up = Ease.outCubic(math.min(1, age / 0.16)) * (1 - Ease.inQuad(Ease.at(age, 0.2, 0.75)))
	for i = 1, if d.low then math.ceil(n / 2) else n do
		local a = i * 6.283 / n + (i % 3) * 0.12
		local tall = h * (0.6 + 0.4 * math.abs(math.sin(i * 2.3))) * up
		if tall > 0.2 then
			d:cone(at * CFrame.Angles(0, a, 0) * CFrame.new(0, -0.3, -r * (0.55 + 0.45 * Ease.outCubic(math.min(1, age / 0.4)))) * CFrame.Angles(-0.42 - 0.3 * age, 0, 0), r * 0.17, tall, if i % 3 == 0 then SPRAY elseif i % 3 == 1 then SEA else DEEP, 0.92, "smooth")
		end
	end
end

return {
	["chainSal.ship"] = {
		length = 3.4,
		draw = function(d: any, t: number, c: any)
			local a = c.attack
			local lane = aim(c) * CFrame.new(0, 0.12, 0)
			local since = t - c.hit
			local reach = a.range - 8
			local half = math.rad(a.angle / 2)
			local x = math.clamp(since / a.time, 0, 1)
			local turn = lane * CFrame.Angles(0, -half + 2 * half * x, 0)
			local hand = c.from.Position
			if since > -0.36 and since < a.time + 0.32 then
				local rise = Ease.back(Ease.at(since, -0.34, -0.06))
				local home = Ease.at(since, a.time, a.time + 0.32)
				local size = (0.15 + 0.95 * rise) * (1 - 0.86 * home)
				local deep = turn * CFrame.new(0, 2.6 * rise - 4 * (1 - rise) + 0.5 * math.sin(t * 17), -reach)
				-- bow first, leaning out like a ship in a storm
				local at = deep * CFrame.Angles(0, math.pi / 2, 0) * CFrame.Angles(0.12 * math.sin(t * 13), 0, 0.42)
				if home > 0 then
					local back = at.Position:Lerp(hand, home) + Vector3.new(0, 13 * math.sin(home * math.pi), 0)
					at = CFrame.new(back) * at.Rotation * CFrame.Angles(home * 5, 0, 0)
				end
				ship(d, at, size)
				chain(d, hand, (at * CFrame.new(0, 2 * size, 0)).Position, 1.25 - 0.8 * home, turn.RightVector * (if since > 0 then 3.4 * (1 - home) else 6 * (1 - rise)) + Vector3.new(0, -1.2, 0))
			end
			if since > -0.3 and since < 0.4 then
				-- it comes up out of the floor on her right
				crown(d, lane * CFrame.Angles(0, -half, 0) * CFrame.new(0, 0, -reach), since + 0.3, 8, 11, 12)
			end
			if since > 0 then
				local fade = 1 - Ease.at(since, a.time, a.time + 0.5)
				local swept = lane * CFrame.Angles(0, -half + half * x, 0)
				local degrees = math.max(2, a.angle * x)
				d:disc(swept, a.range, DEEP, 0.32 * fade, degrees)
				d:ring(swept, reach + 6, 1.2, LIGHT, 0.8 * fade, degrees)
				d:ring(swept, reach - 6, 0.6, SEA, 0.7 * fade, degrees)
				d:ring(swept, reach * 0.5, 0.5, SEA, 0.5 * fade, degrees)
			end
			if since > 0 and since < a.time + 0.24 then
				-- the chain ploughs a wave out of the floor, all the way from her feet to the ship
				local low = 1 - Ease.at(since, a.time, a.time + 0.25)
				local n = if d.low then 5 else 9
				for i = 1, n do
					-- one steep wave after the other, each leaning the way the ship goes, with torn tips
					local r = 4 + (reach - 6) * i / n
					local tall = (3.2 + 1.1 * math.sin(t * 13 + i * 2.1) + r * 0.05) * low
					local at = turn * CFrame.Angles(0, -1.4 / r, 0) * CFrame.new(0, 0, -r) * CFrame.Angles(0, math.pi / 2, 0)
					d:box(at * CFrame.new(0, tall * 0.28, 0) * CFrame.Angles(-0.95, 0, 0.2 * math.sin(t * 15 + i * 1.7)), Vector3.new(reach / n * 1.35, tall * 1.5, tall * 0.2), if i % 2 == 0 then DEEP:Lerp(SEA, 0.3) else DEEP, 1, "smooth")
					for k = -1, if d.low then -1 else 1, 2 do
						d:cone(at * CFrame.new(k * reach / n * 0.34, tall * 0.4, -tall * 0.34) * CFrame.Angles(-0.8, 0, k * -0.24), tall * 0.24, tall * (1.1 + 0.3 * math.sin(i * 2.7 + k)), if (i + k) % 3 == 0 then SPRAY elseif k == 1 then SEA else DEEP, 0.95)
					end
				end
				d:sparks(turn * CFrame.new(-3, 1, -reach), (t * 1.6) % 0.6, { n = 10, seed = c.seed + math.floor(t * 1.6 / 0.6), color = SPRAY, color2 = SEA, speed = 24, spread = 0.6, gravity = 46, drag = 0.6, size = 1, long = 1.4, life = 0.6, from = 3, mat = "smooth" })
			end
			d:light((turn * CFrame.new(0, 6, -reach * 0.7)).Position, SEA, 30, 1.2 * Ease.bump(math.clamp((since + 0.3) / (a.time + 0.6), 0, 1)))
		end,
		cues = {
			{ 0.4, "sound", "chainSal.whirl" }, { "hit", "sound", "chainSal.swing" }, { "hit", "stop", 0.05 }, { "hit", "shake", 0.7 }, { "hit", "flash", 0.12 }, { 2.15, "shake", 0.4 }, { 2.8, "sound", "chainSal.catch" }, { 2.8, "shake", 0.5 },
		},
	},
	["chainSal.yank"] = {
		length = 2.2,
		draw = function(d: any, t: number, c: any)
			local a = c.attack
			local lane = aim(c) * CFrame.new(0, 0.12, 0)
			local since = t - c.hit
			local hand = c.from.Position
			local far = a.range - 3
			if since > -0.11 and since < 0.5 then
				local out = Ease.at(since, -0.11, 0)
				local home = Ease.inQuad(Ease.at(since, 0.3, 0.5))
				local size = (0.16 + 0.4 * out) * (1 - 0.72 * home)
				local ground = lane * CFrame.new(0, 1.7, -(4 + (far - 4) * out))
				local at = ground * CFrame.Angles(-0.35 * (1 - out), 0, 0.5 * math.sin(t * 40) * (1 - out))
				if since > 0 then
					at = ground * CFrame.Angles(-0.3, 0.25, 0.12 * math.sin(t * 60) * (1 - home))
				end
				if home > 0 then
					at = CFrame.new(at.Position:Lerp(hand, home)) * at.Rotation * CFrame.Angles(0, 0, home * 9)
				end
				ship(d, at, size)
				chain(d, hand, (at * CFrame.new(0, 1.4 * size, 3 * size)).Position, 0.9, Vector3.new(math.sin(t * 70) * 0.3, if home > 0 then 0 else -1.6 * Ease.at(since, 0, 0.1) * (1 - Ease.at(since, 0.2, 0.3)), 0))
			end
			crown(d, lane * CFrame.new(0, 0, -far), since, 5.4, 8, 10)
			if since > 0 then
				local fade = 1 - Ease.at(since, 0.35, 1)
				d:ring(lane * CFrame.new(0, 0, -far), 2 + 8 * Ease.outCubic(math.min(1, since / 0.3)), 1.4 * (1 - Ease.at(since, 0.05, 0.4)), LIGHT, 1 - Ease.at(since, 0.05, 0.4))
				d:box(lane * CFrame.new(0, 0, -far / 2), Vector3.new(a.radius * 1.7 * fade, 0.08, far), DEEP, 0.6 * fade)
				-- the chain slaps the floor: water jumps out on both sides, then everything runs back to her
				local pull = Ease.at(since, 0.3, 0.75)
				local jump = Ease.outCubic(math.min(1, since / 0.12)) * (1 - Ease.at(since, 0.3, 0.62))
				for i = 1, if d.low then 5 else 10 do
					local z = far * i / 11
					for side = -1, 1, 2 do
						local tall = (3.4 + 1.6 * math.sin(i * 2.7 + side)) * jump
						if tall > 0.15 then
							d:cone(lane * CFrame.new(side * a.radius * 0.8, -0.2, -z + 6 * pull) * CFrame.Angles(0.6 * Ease.at(since, 0.2, 0.4), 0, side * -0.5), 0.9, tall, if i % 2 == 0 then SPRAY else SEA, 0.9, "smooth")
						end
					end
				end
				if pull > 0 and pull < 1 then
					for i = 1, if d.low then 6 else 14 do
						local side = math.sin(i * 2.4) * a.radius
						local z = far * (((i * 0.618) % 1) * (1 - Ease.inQuad(pull)) + 0.02)
						d:ball(lane * CFrame.new(side, 0.6 + (i % 3) * 0.7, -z), Vector3.new(0.5, 0.4, 5.4 * Ease.bump(pull) + 0.4), if i % 2 == 0 then LIGHT else SEA, 0.95 * Ease.bump(pull), "smooth")
					end
				end
				d:light((lane * CFrame.new(0, 4, -far)).Position, SEA, 22, 1.6 * (1 - Ease.at(since, 0, 0.4)))
			end
		end,
		cues = {
			{ 0.3, "sound", "chainSal.whirl" }, { 0.86, "sound", "chainSal.throw" }, { "hit", "sound", "chainSal.hook" }, { "hit", "stop", 0.05 }, { "hit", "shake", 0.5 }, { 1.3, "sound", "chainSal.pull" }, { 1.3, "shake", 0.35 },
		},
	},
	["chainSal.hull"] = {
		length = 4,
		draw = function(d: any, t: number, c: any)
			local a = c.attack
			local since = t - c.hit
			local again = since - a.gap
			local spot = CFrame.new(c.to + Vector3.new(0, 0.12, 0)) * CFrame.Angles(0, 0.6, 0)
			local hand = c.from.Position
			local SIZE = 1.62
			-- how high the ship hangs: hauled up in three jerks, let go, hauled up again, let go for good
			local function jerks(x: number): number
				return (Ease.back(math.clamp(x * 3, 0, 1)) + Ease.back(math.clamp(x * 3 - 1, 0, 1)) + Ease.back(math.clamp(x * 3 - 2, 0, 1))) / 3
			end
			local high = if since < 0 then 30 + 16 * jerks(Ease.at(since, -0.74, -0.3)) elseif since < 0.2 then 0 else 34 * jerks(Ease.at(since, 0.2, 0.66))
			local drop = if since < 0.2 then Ease.at(since, -0.16, 0) else Ease.at(again, -0.15, 0)
			high *= 1 - Ease.inQuad(drop)
			if since > -1 and again < 0.02 then
				local sway = math.sin(t * 5) * 0.12 * math.min(1, high / 20)
				local bump = if since > 0 and since < 0.2 then math.sin(since * 40) * 0.1 else 0
				local at = spot * CFrame.new(0, 4.2 + high, 0) * CFrame.Angles(sway + bump, 0, sway * 0.8 + 0.1)
				ship(d, at, SIZE)
				chain(d, (at * CFrame.new(0, 12 * SIZE, -1)).Position, (at * CFrame.new(0, 12 * SIZE + 34, -1)).Position, 1.7, Vector3.zero)
				-- its shadow
				d:disc(spot, 4 + 8 * (1 - math.min(1, high / 46)), DARK, 0.5 * (1 - math.min(0.75, high / 60)), 360, "smooth")
				if high > 6 then
					for i = 1, if d.low then 3 else 7 do
						local age = (t * 1.5 + i * 0.143) % 1
						d:ball(spot * CFrame.new(math.sin(i * 2.1) * 4, (high + 1) * (1 - age * age), math.cos(i * 2.9) * 7), Vector3.new(0.5, 1.6, 0.5), SPRAY, 0.8, "smooth")
					end
				end
			end
			-- the other end of the chain runs from the sky into her hands
			if since > -1 and again < 0.3 then
				local slip = 1 - Ease.at(again, 0, 0.3)
				chain(d, hand, hand + Vector3.new(0, 40 * slip, 0), 1.05, Vector3.new(math.sin(t * 9) * 0.5, 0, 0))
			end
			for i, age in { since, again } do
				local big = if i == 1 then 1 else 1.35
				if age > 0 and age < 1.5 then
					local fade = 1 - Ease.at(age, 0.1, 0.55)
					d:disc(spot, a.radius * Ease.outCubic(math.min(1, age / 0.2)), if i == 1 then DEEP else SEA, 0.5 * (1 - Ease.at(age, 0.5, 1.4)), 360)
					d:ring(spot, a.radius * (0.4 + 0.62 * Ease.outCubic(math.min(1, age / 0.25))), 1.8 * fade * big, LIGHT, fade)
					d:ring(spot, a.radius * (0.3 + 1.1 * big * Ease.outCubic(math.min(1, age / 0.5))), 0.9 * fade, SEA, 0.8 * fade)
					crown(d, spot, age, a.radius * 0.86, 9 * big, if i == 1 then 12 else 16)
					if i == 2 then
						crown(d, spot * CFrame.Angles(0, 0.2, 0), age - 0.06, a.radius * 0.5, 16, 9)
					end
					d:sparks(spot * CFrame.new(0, 2, 0), age, { n = if i == 1 then 9 else 18, seed = c.seed + i, color = WOOD, color2 = SAIL, speed = 32 * big, spread = 0.7, gravity = 48, drag = 0.7, size = 1.1, long = 2.2, life = 0.95, from = 3, mat = "smooth", kind = "box" })
				end
			end
			if again > 0 and again < 1.7 then
				-- the second time it breaks in the middle, and both halves go down
				local open = Ease.outCubic(math.min(1, again / 0.3))
				local sink = Ease.inQuad(Ease.at(again, 0.5, 1.6))
				for side = -1, 1, 2 do
					local at = spot * CFrame.new(0, 3.6 - 13 * sink, side * (4 + 2.4 * open)) * CFrame.Angles(side * -(0.62 * open + 0.5 * sink), 0, side * 0.12 * open)
					local front = side == -1
					half(d, at * CFrame.new(0, 0, side * -4), SIZE, front)
					-- splinters where it broke
					for i = -1, 1 do
						d:cone(at * CFrame.new(i * 3, -1 + math.abs(i) * 1.6, side * -3.6) * CFrame.Angles(side * -1.4, 0, i * 0.3), 0.9, 4.4 - math.abs(i), DARK)
					end
					if side == 1 then
						d:box(at * CFrame.new(0, 5, 1.6), Vector3.new(6.4, 4, 5), WOOD, 1, "smooth")
						d:box(at * CFrame.new(0, 7.3, 1.6), Vector3.new(7.6, 0.9, 6.2), PATCH, 1, "smooth")
					else
						local mast = at * CFrame.new(0, 2, 1) * CFrame.Angles(0, 0, 0.9 * open)
						d:box(mast * CFrame.new(0, 7.5, 0), Vector3.new(1, 15, 1), DARK, 1, "smooth")
						sail(d, mast * CFrame.new(0, 9, -1.6), 10.6)
					end
				end
			end
			d:light((spot * CFrame.new(0, 8, 0)).Position, SEA, 34, 2 * math.max(1 - math.abs(since) / 0.3, 1 - math.abs(again) / 0.4, 0))
		end,
		cues = {
			{ 0.4, "sound", "chainSal.throw" }, { 0.68, "sound", "chainSal.haul" }, { "hit", "sound", "chainSal.drop" }, { "hit", "stop", 0.06 }, { "hit", "shake", 0.8 }, { "hit", "flash", 0.14 }, { 1.62, "sound", "chainSal.haul" },
			{ 2.3, "sound", "chainSal.wreck" }, { 2.3, "stop", 0.09 }, { 2.3, "impact", 0.06 }, { 2.3, "shake", 1 }, { 2.3, "flash", 0.24 },
		},
	},
}
