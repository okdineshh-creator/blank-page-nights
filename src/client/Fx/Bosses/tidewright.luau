--!strict
-- The Tidewright's attacks: an anchor that parts the floor like a sea, the high tide, a whirlpool, and three waves, each bigger than the last
-- and each with one way through.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Kit = require(ReplicatedStorage.Shared.Kit)

local Blow = require(script.Parent.Parts.blow)
local Sea = require(script.Parent.Parts.sea)
local Ease = Kit.Ease
local SEA, LIGHT, DEEP, NIGHT = Color3.fromHex("2C7EA6"), Color3.fromHex("8CC4D6"), Color3.fromHex("14405E"), Color3.fromHex("0B2436")
local FOAM, SPRAY = Color3.fromHex("AEBFC5"), Color3.fromHex("6FAFC4")
local IRON, WOOD, BRASS, MOON = Color3.fromHex("4A4E56"), Color3.fromHex("33231B"), Color3.fromHex("6E5532"), Color3.fromHex("D8C48C")

local function aim(c: any): CFrame
	if not c.begin then
		local from = c.root.Position
		local gap = Vector3.new(c.to.X - from.X, 0, c.to.Z - from.Z)
		c.begin = CFrame.lookAt(from, from + (if gap.Magnitude > 0.1 then gap else c.root.LookVector))
	end
	return c.begin
end

-- the anchor: its head at `at`, its ring up along +y
local function anchor(d: any, at: CFrame, s: number)
	d:box(at * CFrame.new(0, 3.3 * s, 0), Vector3.new(0.6, 6.6, 0.6) * s, IRON, 1, "metal")
	d:box(at * CFrame.new(0, 5.8 * s, 0), Vector3.new(0.5, 0.5, 3.7) * s, WOOD, 1, "smooth")
	d:ring(at * CFrame.new(0, 7.2 * s, 0) * CFrame.Angles(1.571, 0, 0), 0.6 * s, 0.24 * s, BRASS, 1, 360)
	for side = -1, 1, 2 do
		d:ball(at * CFrame.new(side * 1.15 * s, 0.35 * s, 0) * CFrame.Angles(0, 0, side * 0.36), Vector3.new(2.9, 0.95, 0.95) * s, IRON, 1, "metal")
		d:ball(at * CFrame.new(side * 2.5 * s, 1.3 * s, 0) * CFrame.Angles(0, 0, side * 0.95), Vector3.new(2.0, 0.76, 0.76) * s, IRON, 1, "metal")
		d:cone(at * CFrame.new(side * 2.7 * s, 1.6 * s, 0) * CFrame.Angles(0, 0, side * -0.16), 0.95 * s, 2.6 * s, IRON, 1, "metal")
	end
	d:cone(at * CFrame.new(0, 0.1 * s, 0) * CFrame.Angles(math.pi, 0, 0), 0.5 * s, 1.5 * s, IRON, 1, "metal")
end

local function chain(d: any, a: Vector3, b: Vector3, size: number, sag: number)
	local n = math.clamp(math.floor((b - a).Magnitude / (size * 2.3)), 2, if d.low then 9 else 18)
	local last = a
	for i = 1, n do
		local here = a:Lerp(b, i / n) - Vector3.new(0, sag * math.sin(i / n * math.pi), 0)
		if (here - last).Magnitude > 0.05 then
			d:box(CFrame.lookAt(last:Lerp(here, 0.5), here) * CFrame.Angles(0, 0, if i % 2 == 0 then 1.571 else 0), Vector3.new(size * 0.9, size * 0.34, (here - last).Magnitude * 1.16), IRON, 1, "smooth")
		end
		last = here
	end
end

return {
	["tidewright.anchor"] = {
		length = 2.5,
		draw = function(d: any, t: number, c: any)
			local a = c.attack
			local lane = aim(c) * CFrame.new(0, 0.12, 0)
			local since = t - c.hit
			local hand = c.from.Position
			local far = a.range - 2
			local out = Ease.at(since, -0.05, 0.09)
			local home = Ease.inQuad(Ease.at(since, 0.3, 0.72))
			if since > -0.05 and since < 0.73 then
				local z = 7 + (far - 7) * out
				local at = lane * CFrame.new(0, 9 * (1 - out) + 1.4, -z) * CFrame.Angles(1.571 - 0.5 * out, 0, 0) * CFrame.Angles(0, 1.571, 0)
				if home > 0 then
					at = CFrame.new(at.Position:Lerp(hand, home) + Vector3.new(0, 1.4 * math.sin(t * 45) * (1 - home), 0)) * at.Rotation
				end
				local size = (1 + 1.5 * out) * (1 - 0.6 * home)
				anchor(d, at, size)
				chain(d, hand, (at * CFrame.new(0, 7.4 * size, 0)).Position, 1.2, if since < 0.28 then 1.6 * out else 0)
			end
			if since > -0.05 and since < 1.3 then
				-- the floor parts on both sides and falls back together
				local n = if d.low then 6 else 12
				for i = 1, n do
					local age = since - 0.09 * i / n
					local tall = Ease.outCubic(math.clamp(age / 0.1, 0, 1)) * (1 - Ease.inQuad(Ease.at(age, 0.36, 0.7)))
					if age > 0 and tall > 0.03 then
						for side = -1, 1, 2 do
							local at = lane * CFrame.new(side * (a.radius * (1.02 - 0.5 * Ease.at(age, 0.36, 0.7))), 0, -(3 + (far - 2) * i / n)) * CFrame.Angles(0, side * -1.571, 0)
							Sea.surf(d, at, far / n * 1.1, (4.2 + 1.4 * math.sin(i * 2.2 + side)) * tall, i, 1)
						end
					end
				end
				Blow.lane(d, lane.Position, (lane * CFrame.new(0, 0, -far)).Position, since, a.radius, "water")
				d:box(lane * CFrame.new(0, -0.02, -(3 + far * out) / 2 - 1.5), Vector3.new(a.radius * 1.5, 0.08, far * out), NIGHT, 0.75 * (1 - Ease.at(since, 0.6, 1.2)), "smooth")
			end
			local spot = lane * CFrame.new(0, 0, -far)
			Sea.crown(d, spot, since - 0.09, 7, 11, 13)
			if since > 0.09 and since < 0.7 then
				local age = since - 0.09
				d:ring(spot, 2 + 10 * Ease.outCubic(math.min(1, age / 0.35)), 1.8 * (1 - Ease.at(age, 0.05, 0.5)), LIGHT, 1 - Ease.at(age, 0.05, 0.5))
				d:sparks(spot, age, { n = 12, seed = c.seed, color = SPRAY, color2 = SEA, speed = 34, spread = 0.6, gravity = 50, drag = 0.7, size = 1, long = 1.5, life = 0.6, mat = "smooth" })
			end
			d:light((lane * CFrame.new(0, 5, -far * out)).Position, SEA, 28, 1.6 * Ease.bump(Ease.at(since, -0.05, 0.6)))
		end,
		cues = {
			{ "hit", "sound", "tidewright.throw", after = -0.08 }, { "hit", "sound", "tidewright.anchor" }, { "hit", "stop", 0.06 }, { "hit", "shake", 0.7 }, { "hit", "flash", 0.14 }, { "hit", "sound", "tidewright.chain", after = 0.3 }, { "hit", "shake", 0.25, after = 0.72 },
		},
	},
	["tidewright.tide"] = {
		length = 4.6,
		draw = function(d: any, t: number, c: any)
			local a = c.attack
			local mid = CFrame.new(c.to.X, c.to.Y, c.to.Z)
			local since = t - c.hit
			local R = 50
			-- every heave on the moon brings the water up a step; then it all comes at once
			local step = 0.9 * Ease.back(Ease.at(t, 0.8, 1.0)) + 0.9 * Ease.back(Ease.at(t, 1.25, 1.45)) + 1.0 * Ease.back(Ease.at(t, 1.7, 1.92))
			local burst = Ease.outCubic(Ease.at(since, -0.04, 0.12)) * (1 - Ease.inQuad(Ease.at(since, 0.5, 1.5)))
			local fade = 1 - Ease.at(since, 0.9, 1.6)
			if fade <= 0 or t < 0.7 then
				return
			end
			d:disc(mid * CFrame.new(0, 0.05, 0), R + 1, DEEP:Lerp(SEA, 0.35), (0.42 + 0.3 * burst) * math.min(1, step) * fade, 360)
			local n = if d.low then 12 else 26
			for i = 1, n do
				-- choppy water, all running round the same way, but never over a dry spot
				local r = R * math.sqrt((i - 0.4) / n)
				local at = mid * CFrame.Angles(0, i * 2.39996 + t * 0.12, 0) * CFrame.new(0, 0, -r) * CFrame.Angles(0, 0.35 * math.sin(i * 1.9), 0)
				local dry = 99
				for _, spot in c.spots do
					dry = math.min(dry, (Vector3.new(spot.X, 0, spot.Z) - Vector3.new(at.Position.X, 0, at.Position.Z)).Magnitude)
				end
				local gap = dry - a.radius
				if gap > 1.5 then
					local roll = math.sin(t * 4.4 - r * 0.3 + i)
					local h = (step * (0.8 + 0.4 * roll) + burst * (4.6 + 2.4 * roll)) * (0.25 + 0.75 * fade)
					local w = math.min(15, gap * 1.7 + 2)
					Sea.surf(d, at * CFrame.new(0, -0.1, 0), w, h, i, if burst > 0.08 then 1 else 0)
					if i % 5 == 0 then
						d:emit("spray", at, Vector3.new(w, 0.3, 2), 0.8 + 1.4 * burst, 0.12 * step + 0.9 * burst)
						d:emit("mist", at, Vector3.new(w, 0.5, 6), 1.4, step * 0.5 * fade)
					end
					if i % 2 == 0 and gap > 3 then
						Sea.jet(d, at.Position, since - 0.02 * i, 2.6, 11 + 5 * math.sin(i * 1.7), i)
					end
				end
			end
			for i, spot in c.spots do
				-- the water runs round the dry spots and never comes in
				local ground = CFrame.new(spot + Vector3.new(0, 0.2, 0))
				local shown = Ease.at(t, 0.9, 1.4) * fade
				d:ring(ground, a.radius + 0.3, 0.35, LIGHT, 0.9 * shown, 360)
				for half = 0, 1 do
					local turn = t * (2 + i * 0.2) + half * math.pi
					Blow.arc(d, ground * CFrame.new(0, 0.5 + burst, 0), a.radius + 1.6, turn, turn + 2.6, 2.6 + 3.4 * burst, Sea.back, shown, "dark")
					Blow.arc(d, ground * CFrame.new(0, 1.1 + 3 * burst, 0), a.radius + 1.5, turn + 0.2, turn + 2.7, 0.7 + 0.6 * burst, Sea.torn, shown, "soft")
				end
			end
			if since > 0 then
				d:ring(mid * CFrame.new(0, 0.3, 0), R * Ease.outCubic(math.min(1, since / 0.4)), 1.2 * (1 - Ease.at(since, 0.1, 0.7)), LIGHT, 1 - Ease.at(since, 0.1, 0.7))
				d:sparks(mid * CFrame.new(0, 6, 0), since, { n = 16, seed = c.seed, color = SPRAY, color2 = FOAM, speed = 62, spread = 0.5, gravity = 60, drag = 0.4, size = 1.4, long = 1.6, life = 1.2, from = 20, mat = "smooth" })
			end
			d:light((mid * CFrame.new(0, 16, 0)).Position, if since < 0 then MOON else SEA, 60, if since < 0 then 0.5 * Ease.at(t, 0.9, 2.5) else 2.4 * (1 - Ease.at(since, 0, 0.7)))
		end,
		cues = {
			{ "hit", "sound", "tidewright.hook", after = -2.05 }, { "hit", "sound", "tidewright.rise", after = -1.74 }, { "hit", "sound", "tidewright.rise", after = -1.3 }, { "hit", "shake", 0.2, after = -1.3 }, { "hit", "sound", "tidewright.rise", after = -0.82 }, { "hit", "shake", 0.35, after = -0.82 },
			{ "hit", "sound", "tidewright.tide" }, { "hit", "stop", 0.07 }, { "hit", "shake", 1 }, { "hit", "flash", 0.2 },
		},
	},
	["tidewright.pull"] = {
		length = 4.4,
		draw = function(d: any, t: number, c: any)
			local a = c.attack
			local since = t - c.hit
			local mid = CFrame.new(c.to + Vector3.new(0, 0.12, 0))
			local open = Ease.back(Ease.at(since, -0.1, 0.28)) * (1 - Ease.at(since, a.time, a.time + 0.4))
			if since > -0.25 and since < 0.2 then
				-- a crack of water runs from the anchor to the place he is stirring
				local tip = c.socket("Head").Position
				d:zap(Vector3.new(tip.X, mid.Y, tip.Z), mid.Position, 0.9, LIGHT, 1 - Ease.at(since, 0.05, 0.2), c.seed, 0.08)
			end
			if since > -0.1 and open > 0.01 then
				local spin = -since * 5.4
				local r = a.radius * open
				-- deep water with a hole in the middle, just above the red of the danger zone
				d:disc(mid * CFrame.new(0, 0.4, 0), r, DEEP, 0.94, 360)
				d:disc(mid * CFrame.new(0, 0.46, 0), r * 0.26, NIGHT, 1, 360)
				-- arms of water that climb from the hole to the wall at the rim: the nearer the middle, the faster. Foam on every third
				for arm = 0, if d.low then 4 else 11 do
					local out = 0.2 + 0.74 * ((arm * 0.618) % 1)
					local turn, foam = spin * (1.7 - out) + arm * 2.4, arm % 3 == 0
					Blow.arc(d, mid * CFrame.new(0, 0.7 + 1.6 * out * out, 0), r * out, turn + 2.6, turn, r * (0.06 + 0.16 * out) * (if foam then 0.5 else 1), if foam then Sea.torn else Sea.back, 0.95, "soft")
				end
				d:emit("spray", mid, Vector3.new(r * 1.7, 0.3, r * 1.7), 1, 0.4 * open)
				d:emit("mist", mid, Vector3.new(r * 1.6, 0.5, r * 1.6), 1.6, 0.8 * open)
				-- the edge stands up as a wall and runs round, with waves on top of it
				local rim = mid * CFrame.Angles(0, spin * 0.8, 0)
				Blow.hoop(d, rim * CFrame.new(0, 0.9 * open, 0), r, 2.8 * open, Sea.back, 1, "ink")
				Blow.hoop(d, rim * CFrame.new(0, 2.2 * open, 0), r, 1.1 * open, Sea.torn, 0.9, "soft")
				for i = 1, if d.low then 3 else 7 do
					local at = rim * CFrame.Angles(0, i * 0.8976, 0) * CFrame.new(0, 0.6, -r)
					Sea.surf(d, at * CFrame.Angles(0, 1.571, 0), 4.6, (2.6 + 0.8 * math.sin(i * 2.1 + t * 6)) * open, i, 1)
				end
				-- what the sea found on the way
				for i = 1, if d.low then 3 else 7 do
					local x = (since * 0.55 + i * 0.143) % 1
					local at = mid * CFrame.Angles(0, spin * 1.2 + i * 0.9 - x * 3, 0) * CFrame.new(0, 1 - 1.4 * x, -r * (1 - 0.92 * x)) * CFrame.Angles(since * 3 + i, i, since * 2)
					if i % 2 == 0 then
						d:box(at, Vector3.new(0.5, 0.3, 2.6) * (1 - 0.5 * x), WOOD, 1, "smooth")
					else
						d:ball(at, Vector3.new(0.7, 0.9, 2) * (1 - 0.5 * x), if i == 3 then BRASS else SPRAY, 1, "smooth")
					end
				end
				-- a pull every half second
				local beat = since % a.gap / a.gap
				if since > 0 and since < a.time then
					d:ring(mid * CFrame.new(0, 0.3, 0), a.radius * (1.25 - 1.1 * Ease.inQuad(beat)), 0.3 + 1.1 * beat, LIGHT, 0.9 * Ease.bump(math.min(1, beat * 1.02)), 360)
				end
				d:light((mid * CFrame.new(0, 3, 0)).Position, SEA, 24, 0.9 * open)
			end
			Sea.crown(d, mid, since - a.time - 0.12, 6, 13, 9)
		end,
		cues = {
			{ "hit", "sound", "tidewright.stir" }, { "hit", "shake", 0.45 }, { "hit", "stop", 0.04 }, { "hit", "sound", "tidewright.pull", after = 1 }, { "hit", "sound", "tidewright.pull", after = 2 }, { "hit", "shake", 0.4, after = 2.62 },
		},
	},
	["tidewright.waves"] = {
		length = 5.8,
		draw = function(d: any, t: number, c: any)
			local a = c.attack
			local rings = Blow.rings(c)
			c.begin = c.begin or c.root
			local floor = c.begin * CFrame.new(0, 0.12, 0)
			local since = t - c.hit
			local head = floor * CFrame.new(0, 0, -9)
			local final = since - (#rings - 1) * a.gap
			-- before the last blow the sea climbs up under him
			local spout = Ease.at(final, -0.7, -0.3) * (1 - Ease.at(final, -0.1, 0.02))
			if spout > 0.02 then
				for i = 1, if d.low then 7 else 16 do
					local x = i / 16
					local turn = t * 9 + i * 1.1
					local at = floor * CFrame.Angles(0, turn, 0) * CFrame.new(0, x * 10 * spout, -(3.6 + 1.4 * (1 - x)))
					d:box(at * CFrame.Angles(0, 0, 0.35), Vector3.new(3.8, 0.7, 0.5), if i % 3 == 0 then FOAM elseif i % 3 == 1 then SPRAY else SEA, 0.95, "smooth")
				end
				Sea.crown(d, floor, 0.12 + 0.05 * math.sin(t * 20), 7.5, 5, 9)
			end
			local closed = 360 - a.angle
			for i, at in rings do
				local age = since - (i - 1) * a.gap
				local big = 0.45 + 0.35 * i
				local stop = a.range / a.speed
				if age > 0 and age < stop + 0.25 then
					local r = a.speed * age
					local low = 1 - Ease.at(age, stop - 0.1, stop + 0.25)
					local tall = (2.6 + 2 * Ease.at(age, 0, 0.7)) * big * low
					local away = at * CFrame.new(0, 0.12, 0) * CFrame.Angles(0, math.pi, 0) -- the side without the way through
					d:ring(away, r + 0.6, 3.4 * low, DEEP, 0.85 * low, closed)
					d:ring(away * CFrame.new(0, 0.05, 0), math.max(0.5, r - 3), 0.7, LIGHT, 0.8 * low, closed)
					if r > 3 and tall > 0.1 then
						local n = if d.low then 8 else 13
						local w = r * math.rad(closed) / n
						for k = 1, n do
							local turn = CFrame.Angles(0, math.rad(a.angle / 2 + (k - 0.5) / n * closed), 0)
							-- the two ends of the wave stand up like gate posts
							local post = if k == 1 or k == n then 1.35 else 0.86 + 0.14 * math.sin(k * 2.4 + t * 9)
							Sea.surf(d, at * turn * CFrame.new(0, 0.12, -r), w, tall * post, k, if i == #rings then 2 else 1)
						end
					end
				end
				Sea.crown(d, head, age, 5.5 * big, 9 * big, 7 + 3 * i)
				if age > 0 and age < 0.6 then
					d:ring(head, 2 + 12 * big * Ease.outCubic(math.min(1, age / 0.35)), 1.7 * big * (1 - Ease.at(age, 0.05, 0.5)), LIGHT, 1 - Ease.at(age, 0.05, 0.5))
					d:sparks(head, age, { n = 2 + 6 * i, seed = c.seed + i, color = SPRAY, color2 = SEA, speed = 34 * big, spread = 0.65, gravity = 48, drag = 0.7, size = 1.1, long = 1.5, life = 0.6, mat = "smooth" })
				end
				d:light((head * CFrame.new(0, 4, 0)).Position, SEA, 30, 2 * big * (1 - math.clamp(math.abs(age) / 0.3, 0, 1)))
			end
			-- what went up has to come down: rain after the last one
			if final > 0.25 and final < 1.7 then
				for i = 1, if d.low then 8 else 14 do
					local x = (final * 1.9 + i * 0.173) % 1
					local at = floor * CFrame.Angles(0, i * 2.4, 0) * CFrame.new(0, 26 * (1 - x), -(3 + 26 * ((i * 0.618) % 1)))
					d:box(at, Vector3.new(0.16, 2.6, 0.16), LIGHT, 0.7 * (1 - Ease.at(final, 1.2, 1.7)), "smooth")
				end
			end
		end,
		cues = {
			{ "hit", "sound", "tidewright.lift", after = -0.44 }, { "each", "sound", "tidewright.wave" }, { "each", "shake", 0.55 }, { "hit", "stop", 0.05 }, { "last", "sound", "tidewright.lift", after = -0.65 },
			{ "last", "sound", "any.slam" }, { "last", "stop", 0.09 }, { "last", "impact", 0.06 }, { "last", "shake", 1 }, { "last", "flash", 0.22 },
		},
	},
}
