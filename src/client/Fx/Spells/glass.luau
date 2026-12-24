--!strict
-- Glass spells. Glass is pink and violet with dark lead lines, like a church window: sharp panes, long shards and one molten pool.
-- Shard spins, Glass Fan opens and shatters, Molten Pool bubbles, Shatterfall drops a whole round window.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Kit = require(ReplicatedStorage.Shared.Kit)
local DrawModule = require(ReplicatedStorage.Shared.Kit.Draw)
local S = require(script.Parent.Parent.Common.Shapes)

local Ease = Kit.Ease
local along = DrawModule.along
local rand = Ease.rand
local TAU = 2 * math.pi
type Draw = DrawModule.Draw

local VIOLET = Color3.fromHex("A45CFF")
local ROSE = Color3.fromHex("FF9AC9")
local AMBER = Color3.fromHex("FFB45C")
local LEAD = Color3.fromHex("2C1230")

-- One pane of a round window, between two rings and two spokes. mid in degrees, 0 is the front.
local function pane(d: Draw, cf: CFrame, inner: number, outer: number, mid: number, wide: number, color: Color3, alpha: number)
	d:ring(cf * CFrame.Angles(0, -math.rad(mid), 0), outer, outer - inner, color, alpha, wide)
end

local function tint(c: S.Cast, i: number): Color3
	local col = c.color
	return ({ col.main, VIOLET, ROSE, col.light, col.main, AMBER })[i % 6 + 1]
end

-- Colours for solid shards. The palest pane colour would only glare here.
local function hue(c: S.Cast, i: number): Color3
	return ({ c.color.main, VIOLET, ROSE, c.color.main, VIOLET, AMBER })[i % 6 + 1]
end

local function shard(d: Draw, c: S.Cast, cf: CFrame, width: number, height: number, color: Color3)
	S.gem(d, c, cf, width, height, LEAD, color, c.color.light, 1)
end

-- Pieces of a broken pane: flat, sharp, spinning away.
local function splinters(d: Draw, c: S.Cast, at: Vector3, t: number, n: number, speed: number, size: number, life: number, seed: number, up: number)
	if t <= 0 or t >= life then
		return
	end
	local count = if d.low then math.ceil(n * 0.45) else n
	for i = 1, count do
		local s = seed * 3.1 + i * 1.77
		local x = t / (life * (0.7 + 0.3 * rand(s)))
		if x < 1 then
			local a = (i + rand(s + 1)) / count * TAU
			local v = speed * (0.4 + 0.6 * rand(s + 2))
			local go = (1 - math.exp(-2.4 * t)) / 2.4 * v
			local p = at + Vector3.new(math.cos(a) * go, up * t * (0.5 + rand(s + 3)) - 24 * t * t, math.sin(a) * go)
			local cf = CFrame.new(p) * CFrame.Angles(t * 11 * rand(s + 4) + s, t * 9, s)
			d:cone(cf, size * (0.2 + 0.2 * rand(s + 5)) * (1 - x ^ 4), size * (0.9 + 0.8 * rand(s + 6)) * (1 - x ^ 4), hue(c, i), 1)
		end
	end
end

return {
	-- A long shard spins point first with three splinters in its wake.
	["glass.basic"] = {
		length = function(c: S.Cast): number
			return c.hit + 0.36
		end,
		draw = function(d: Draw, t: number, c: S.Cast)
			local col, big = c.color, S.grow(c)
			local fly = S.flight(c, 1, S.swing(c, 3.5, 0.5))
			S.launch(d, c, t, 1.9 * big)
			S.streak(d, fly, t, 0.16, 4, 0.5 * big, VIOLET, 0.8)
			for i = 3, 0, -1 do
				local p, x = fly(t - i * 0.035)
				if x > 0 and x < 1 then
					local dir = p - fly(t - i * 0.035 - 0.02)
					local side = Vector3.new(rand(i + c.seed) - 0.5, rand(i * 2 + c.seed) - 0.5, 0) * i * 0.55
					local cf = along(p + side, dir) * CFrame.Angles(0, t * 22, 0)
					if i == 0 then
						shard(d, c, cf, 1.3 * big, 3.4 * big, col.main)
						S.star(d, c, p + dir.Unit * 2 * big, 1.5 * big * (0.6 + 0.4 * math.sin(t * 60)), S.white, 1, t * 5, 4, 0.1)
					else
						d:cone(cf, 0.26 * big, 1.5 * big * (1 - i * 0.2), hue(c, i), 1)
					end
				end
			end
			local h = S.hit(c, 1)
			splinters(d, c, S.chest(h.at), t - h.t, 6, 14 * big, 0.8 * big, 0.36, c.seed, 12)
			S.land(d, c, t, h, 3 * big, c.seed)
		end,
		cues = { { 0, "sound", "glass.cast" } },
	},

	-- A fan of coloured panes snaps open pane by pane, flashes, and breaks forward.
	["glass.skill1"] = {
		length = function(c: S.Cast): number
			return c.hit + 0.62
		end,
		draw = function(d: Draw, t: number, c: S.Cast)
			local col = c.color
			local far, wide = c.attack.range or 30, c.attack.angle or 70
			local root: CFrame = c.root
			local late = t - c.hit
			local leaves = if d.low then 4 else 6
			local step = wide / leaves
			local tilt = root * CFrame.new(0, 0.35, 0) * CFrame.Angles(0.075, 0, 0) -- the far edge stands a little higher
			local shove = if late > 0 then 9 * Ease.outQuad(Ease.at(late, 0, 0.3)) else 0
			local fade = 1 - Ease.at(late, 0.08, 0.34)
			for i = 1, leaves do
				local start = c.hit * 0.62 * (i - 1) / leaves
				local open = Ease.back(Ease.at(t, start, start + 0.12))
				if open > 0 and fade > 0 then
					local mid = -wide / 2 + (i - 0.5) * step
					for band = 1, 3 do
						local r0 = far * ({ 0.06, 0.36, 0.68 })[band] * open
						local r1 = far * ({ 0.35, 0.67, 1 })[band] * open
						local flash = if late > -0.05 then math.max(0, 1 - math.abs(late) / 0.09) else 0
						local color = tint(c, i * 2 + band * 5):Lerp(S.white, flash)
						pane(d, tilt * CFrame.new(0, 0, 0) + root.LookVector * shove * band * 0.4, r0 + shove * 0.3, r1 + shove * 0.3 - 0.25, mid + (rand(i * band) - 0.5) * shove, step * 0.95, color, 0.88 * fade)
					end
					-- lead between the panes
					local edge = tilt * CFrame.Angles(0, -math.rad(mid + step / 2), 0) * CFrame.new(0, 0.05, 0)
					if late < 0 then
						d:beam((edge * CFrame.new(0, 0, -2)).Position, (edge * CFrame.new(0, 0, -far * open)).Position, 0.3, LEAD, 1)
					end
				end
			end
			if late < 0 then
				local open = Ease.at(t, 0, c.hit * 0.75)
				for _, share in { 0.35, 0.67, 1 } do
					d:ring(tilt * CFrame.new(0, 0.06, 0) * CFrame.Angles(0, math.rad(wide * (1 - open) / 2), 0), far * share + 0.12, 0.4, LEAD, open, math.max(1, wide * open))
				end
				return
			end
			-- the break: shards run out over the floor and stand up where they stop
			local n = if d.low then 7 else 15
			for i = 1, n do
				local s = c.seed + i * 1.9
				local x = Ease.at(late, 0, 0.3 + 0.3 * rand(s))
				if x < 1 then
					local turn = root * CFrame.Angles(0, math.rad((rand(s + 1) - 0.5) * wide), 0)
					local r = far * (0.2 + 0.75 * rand(s + 2)) + 5 * Ease.outQuad(x)
					local size = (2.2 + 2.6 * rand(s + 3)) * Ease.bump(math.min(1, x * 1.1)) ^ 0.5
					shard(d, c, turn * CFrame.new(0, size * 0.3, -r) * CFrame.Angles(-0.55, 0, (rand(s + 4) - 0.5) * 0.9), size * 0.36, size, hue(c, i))
				end
			end
			splinters(d, c, (root * CFrame.new(0, 2, -far * 0.5)).Position, late, 16, 34, 1.3, 0.6, c.seed, 16)
			S.wave(d, root * CFrame.new(0, 0.12, 0), Ease.at(late, 0, 0.4), far * 0.4, far * 1.08, 1.6, col.light, 1, col.deep, wide * 1.05)
		end,
		cues = { { 0, "sound", "glass.skill1" }, { "hit", "sound", "glass.break" }, { "hit", "shake", 0.22 } },
	},

	-- A pool of molten glass spreads, breathes and spits bubbles, then cools and cracks.
	["glass.skill2"] = {
		length = function(c: S.Cast): number
			return c.hit + (c.attack.time or 3) + 0.5
		end,
		draw = function(d: Draw, t: number, c: S.Cast)
			local col, radius = c.color, c.attack.radius or 12
			local at: Vector3 = c.to
			local whole = c.hit + (c.attack.time or 3)
			local late = t - whole
			local spread = Ease.back(Ease.at(t, c.hit * 0.5, c.hit + 0.18))
			local cool = Ease.at(late, 0, 0.35)
			local fade = 1 - Ease.at(late, 0.25, 0.5)
			local ground = S.ground(c, at)
			-- the drop that starts it
			if t < c.hit then
				S.launch(d, c, t, 2.2)
				local fly = S.flight(c, 1, { lift = 12 })
				local p, x = fly(math.min(t * c.hit / math.max(0.1, S.hit(c, 1).t), c.hit) * (S.hit(c, 1).t / c.hit))
				if x < 1 then
					S.glob(d, c, p, 2.4, col.deep, col.main, AMBER, 1)
				end
			end
			if spread <= 0 or fade <= 0 then
				return
			end
			-- wobbling pool in four layers: dark skin, violet, pink, hot middle
			local beat = math.sin(t * 6) * 0.03
			local layers = { { 0.98, col.deep }, { 0.86 + beat, col.main }, { 0.6 - beat * 2, ROSE }, { 0.32 + beat * 3, AMBER } }
			for i, layer in layers do
				local r = radius * layer[1] * spread
				local color = (layer[2] :: Color3):Lerp(col.deep, if i > 1 then cool * 0.8 else 0)
				d:ball(ground * CFrame.new(math.sin(t * 2 + i) * 0.25, 0.02 * i, math.cos(t * 1.7 + i) * 0.25), Vector3.new(r * 2, 0.34 + 0.12 * i, r * (1.9 + 0.1 * math.sin(t * 3 + i))), color, fade)
			end
			-- blobs around the edge keep it from being a perfect circle
			local n = if d.low then 5 else 9
			for i = 1, n do
				local a = i / n * TAU + rand(i) * 0.5
				local r = radius * spread * (0.74 + 0.04 * math.sin(t * 3 + i * 2) + 0.08 * rand(i * 7))
				local w = radius * (0.46 + 0.3 * rand(i * 3)) * spread
				d:ball(ground * CFrame.new(math.cos(a) * r, 0.02, math.sin(a) * r), Vector3.new(w * 1.2, 0.42, w), col.deep, fade)
			end
			-- bubbles swell, shine and pop on every beat of the damage
			local gap = c.attack.gap or 0.5
			local bubbles = if d.low then 4 else 9
			for i = 1, bubbles do
				local s = i * 2.7
				local turn = t / gap + rand(s)
				local own = turn % 1
				local round = math.floor(turn)
				local a, r = rand(s + round) * TAU, radius * 0.78 * math.sqrt(rand(s + round * 2 + 1))
				local p = ground.Position + Vector3.new(math.cos(a) * r, 0.2, math.sin(a) * r)
				if late < 0 then
					if own < 0.72 then
						local w = 2.5 * Ease.outQuad(own / 0.72) * (0.6 + 0.5 * rand(s + 3))
						S.glob(d, c, p + S.UP * w * 0.22, w, col.deep, ROSE, col.light, 1)
					else
						local x = (own - 0.72) / 0.28
						S.wave(d, CFrame.new(p + S.UP * 0.3), x, 0.6, 2.6, 0.5, col.light, 1)
						d:ball(p + S.UP * (1.4 + 3 * x), 0.5 * (1 - x), AMBER, 1)
					end
				end
			end
			S.wave(d, ground * CFrame.new(0, 0.4, 0), ((t - c.hit) / gap) % 1, 2, radius * 1.1, 0.9, col.light, 0.8 * (1 - cool))
			d:light(ground.Position + S.UP * 3, col.glow, radius * 2.2, 2.2 * (1 - cool))
			-- cooled: it cracks and is gone
			S.cracks(d, ground.Position + S.UP * 0.5, radius * 0.95, 7, Ease.outQuint(Ease.at(late, 0.12, 0.3)), LEAD, col.light, fade, c.seed, 2)
			splinters(d, c, ground.Position + S.UP * 0.6, late - 0.22, 10, 22, 1, 0.28, c.seed, 10)
		end,
		cues = { { 0, "sound", "glass.skill2" }, { "each", "sound", "glass.bubble" } },
	},

	-- A round church window builds itself in the sky, cracks once, and comes down as rain.
	["glass.burst"] = {
		length = function(c: S.Cast): number
			return c.hit + 1.5
		end,
		draw = function(d: Draw, t: number, c: S.Cast)
			local col, radius = c.color, c.attack.radius or 45
			local root: CFrame = c.root
			local mid = root.Position
			local ground = root * CFrame.new(0, 0.12, 0)
			local hit = c.hit
			local late = t - hit
			local petals = if d.low then 8 else 12
			if t < hit then
				local x = t / hit
				-- the window hangs above, tipped toward the camera
				local face = root * CFrame.new(0, 19, 3) * CFrame.Angles(-1.05, 0, 0) * CFrame.Angles(0, t * 0.5, 0)
				local big = 12.5
				for band = 1, 3 do
					local r0, r1 = big * ({ 0.16, 0.46, 0.75 })[band], big * ({ 0.45, 0.74, 1 })[band]
					for i = 1, petals do
						local start = 0.05 + 0.2 * (band - 1) + 0.25 * rand(i * 3 + band)
						local come = Ease.outCubic(Ease.at(t, start, start + 0.22))
						if come > 0 then
							local a = (i + band * 0.5) / petals * 360
							local from = 14 * (1 - come)
							pane(d, face * CFrame.new(0, from, 0) * CFrame.Angles(0, (1 - come) * 1.2, 0), r0 + from * 0.5, r1 + from * 0.5 - 0.2, a, 360 / petals * 0.93, tint(c, i + band * 2), 0.92 * come)
						end
					end
				end
				local lead = Ease.at(t, 0.45, 0.75)
				for _, share in { 0.16, 0.455, 0.745, 1.02 } do
					d:ring(face * CFrame.new(0, 0.05, 0), big * share, 0.42, LEAD, lead, 360 * math.max(0.01, lead))
				end
				d:disc(face, big * 0.12, AMBER, lead)
				-- it cracks a moment before the blow
				local crack = Ease.at(t, hit - 0.2, hit)
				if crack > 0 then
					for i = 1, 7 do
						local a = i / 7 * TAU + rand(i) * 0.6
						local last = face * CFrame.new(0, 0.2, 0)
						for k = 1, 3 do
							local b = a + (rand(i * 5 + k) - 0.5) * 0.7
							local p = face * CFrame.new(math.cos(b) * big * crack * k / 3, 0.2, math.sin(b) * big * crack * k / 3)
							d:beam(last.Position, p.Position, 0.32, S.white, 1)
							last = p
						end
					end
				end
				S.glyph(d, ground, 11, col.main, 0.95, t, Ease.at(x, 0, 0.5), 6)
				d:light(mid + S.UP * 16, col.glow, 40, 2.6 * x)
				return
			end
			local fade = 1 - Ease.at(late, 0.95, 1.5)
			S.split(d, c, 1.7 * (1 - Ease.at(late, 0, 0.32)), 0.78 * (1 - Ease.at(late, 0, 0.32)), function(off, color, alpha)
				d:ring(ground + off + Vector3.new(0, 0.4, 0), radius * Ease.outCubic(Ease.at(late, 0, 0.42)), 2.3, color, alpha)
				S.star(d, c, mid + off + S.UP * 14, 38 * Ease.outQuint(Ease.at(late, 0, 0.1)), color, alpha, 0.35, 10, 0.05)
			end)
			S.star(d, c, mid + S.UP * 14, 32 * Ease.outQuint(Ease.at(late, 0, 0.09)), S.white, 1 - Ease.at(late, 0.07, 0.18), 0.35, 10, 0.06, col.main)
			S.wave(d, ground, Ease.at(late, 0.05, 0.6), 5, radius * 1.12, 4, col.light, 1, col.deep)
			S.puffs(d, c, mid, late, { n = 20, size = 7, spread = radius * 0.85, rise = 4, life = 0.9, color = Color3.fromHex("D9CCD6"), seed = c.seed, up = 1.5, kind = "dust" })
			S.soft(d, c, t, hit, "embers", mid + S.UP * 5, { n = 60, size = 1, colors = { S.white, col.light, AMBER }, wide = Vector3.new(radius * 1.2, 10, radius * 1.2), speed = { 6, 30 }, life = { 0.7, 1.9 }, rise = -4, seed = c.seed })
			S.wave(d, ground, Ease.at(late, 0.2, 0.8), 4, radius * 0.92, 2, VIOLET, 1, LEAD)
			-- shards fall, stick in the floor, light up and burst
			local n = if d.low then 12 else 28
			for i = 1, n do
				local s = c.seed + i * 1.83
				local land = 0.1 + 0.26 * rand(s)
				local a = i / n * TAU * 3 + rand(s + 1)
				local r = 5 + (radius - 7) * math.sqrt(rand(s + 2))
				local spot = mid + Vector3.new(math.cos(a) * r, 0, math.sin(a) * r)
				local size = 6.5 + 5 * rand(s + 3)
				local lean = CFrame.new(spot) * CFrame.Angles((rand(s + 4) - 0.5) * 0.7, s, (rand(s + 5) - 0.5) * 0.7)
				local x = Ease.at(late, 0, land)
				local gone = Ease.at(late, 0.85 + 0.35 * rand(s + 6), 1.05 + 0.35 * rand(s + 6))
				if gone < 1 then
					local high = 26 * (1 - x * x)
					shard(d, c, lean * CFrame.new(0, high + size * 0.72, 0) * CFrame.Angles(math.pi, 0, 0), size * 0.3 * (1 - gone * gone), size * (1 - gone * gone), hue(c, i))
				end
				if x >= 1 and i % 2 == 0 then
					S.wave(d, CFrame.new(spot + S.UP * 0.15), Ease.at(late, land, land + 0.3), 0.5, 5, 0.8, col.light, 1, col.deep)
				end
			end
			splinters(d, c, mid + S.UP * 18, late, 34, 74, 2.4, 1, c.seed, 8)
			splinters(d, c, mid + S.UP, late - 0.95, 20, 50, 1.6, 0.5, c.seed + 3, 14)
			d:light(mid + S.UP * 10, col.glow, 60, 3.6 * fade)
		end,
		cues = {
			{ 0, "sound", "glass.charge" },
			{ "hit", "sound", "glass.burst" },
			{ "hit", "shake", 0.85 },
			{ "hit", "flash", "light" },
			{ "hit", "split", 0.9 },
		},
		scene = S.scene(1, 11),
	},
}
