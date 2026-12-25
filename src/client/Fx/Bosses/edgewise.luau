--!strict
-- Edgewise's attacks: a cut that opens the air, a page that turns across the room, a hundred cuts, and a star cut out of the floor.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Kit = require(ReplicatedStorage.Shared.Kit)
local Blow = require(script.Parent.Parts.blow)
local Ease = Kit.Ease

local WHITE, PAPER = Color3.fromHex("DCC38C"), Color3.fromHex("C9B68A")
local RED, TEAL, INK = Color3.fromHex("B03A44"), Color3.fromHex("3F848C"), Color3.fromHex("42131B")
local LIGHT = { Color3.fromHex("FBF1D8"), Color3.fromHex("F3DDA0") }
-- his cuts: wine red or sea green outside, paper white at the edge
local CUTS = { { { Color3.fromHex("7A1420"), RED }, LIGHT }, { { Color3.fromHex("1C4A52"), TEAL }, LIGHT } }

-- where he stood when it began, turned to where he aims
local function aim(c: any): CFrame
	if not c.begin then
		local from = c.root.Position
		local gap = Vector3.new(c.to.X - from.X, 0, c.to.Z - from.Z)
		c.begin = CFrame.lookAt(from, from + (if gap.Magnitude > 0.1 then gap else c.root.LookVector))
	end
	return c.begin
end

-- a slit: two bright lips that part, show the dark behind the paper, and close again
local function slit(d: any, cf: CFrame, long: number, open: number, wide: number, fade: number)
	local half = wide * open
	d:box(cf, Vector3.new(half * 2, 0.05, long), INK, 0.95 * fade, "smooth")
	for side = -1, 1, 2 do
		d:box(cf * CFrame.new(side * (half + 0.12), 0.1, 0) * CFrame.Angles(0, 0, side * -0.7 * open), Vector3.new(0.24 + open * 0.4, 0.07, long * 0.97), PAPER, fade, "smooth")
	end
end

return {
	-- one cut to where the player stands, then another one to where they stand now
	["edgewise.cut"] = {
		length = 2.1,
		draw = function(d: any, t: number, c: any)
			local a = c.attack
			local base = aim(c)
			local second = (c.n or 1) % 2 == 0
			local since = t - c.hit
			if since < -0.06 or since > 0.8 then
				return
			end
			local long = a.range * Ease.outQuad(math.clamp((since + 0.06) / 0.12, 0, 1))
			local tilt, hand = if second then -0.9 else 0.5, if second then -1 else 1
			-- three long cuts, one after the other, each bent another way
			for k = 0, if d.low then 1 else 2 do
				local own = since - k * 0.035
				local thin = 1 - Ease.at(own, 0.05, 0.34)
				if own > -0.06 and thin > 0 then
					local side = hand * (k - 0.8)
					local from = (base * CFrame.new(side * 1.4, 2 + k * 1.3, 1)).Position
					local far = (base * CFrame.new(side * -1.8, 3.4 - k * 0.7, -long - 2)).Position
					local over = (base * CFrame.new(side * 5 * tilt, 5.6 - k * 1.6, -long * 0.45)).Position
					Blow.slash(d, from, over, far, (1.5 - 0.3 * k) * thin, CUTS[(k + (if second then 0 else 1)) % 2 + 1], thin)
				end
			end
			Blow.lane(d, base.Position, (base * CFrame.new(0, 0, -a.range)).Position, since, a.radius, "paper")
			local open = Ease.outCubic(Ease.at(since, 0, 0.14)) * (1 - Ease.at(since, 0.3, 0.6))
			if open > 0 then
				slit(d, base * CFrame.new(0, 0.1, -long / 2), long, open, a.radius * 0.62, 1 - Ease.at(since, 0.45, 0.62))
			end
			for k = 1, 3 do
				d:sparks(base * CFrame.new(0, 1.2, -a.range * (k / 3 - 0.12)), since - k * 0.02, { n = 7, seed = c.seed + k, color = PAPER, color2 = if second then TEAL else RED, speed = 13, spread = 0.55, gravity = 18, drag = 2, size = 0.55, life = 0.8, mat = "smooth", kind = "box" })
			end
		end,
		cues = { { "hit", "sound", "edgewise.flip", after = -0.95 }, { "hit", "sound", "edgewise.cut" }, { "hit", "shake", 0.3 } },
	},
	["edgewise.turn"] = {
		length = 2.8,
		draw = function(d: any, t: number, c: any)
			local a = c.attack
			local base = aim(c)
			local since = t - c.hit
			if since < 0 then
				-- the page lifts off the floor on his right
				local x = Ease.outCubic(Ease.at(since, -0.5, 0))
				if x > 0 then
					local cf = base * CFrame.Angles(0, math.rad(-a.angle / 2), 0) * CFrame.new(0, 0.1, -a.range / 2 - 1) * CFrame.Angles(0, 0, -1.5 * (1 - x))
					d:box(cf * CFrame.new(0, 3.2, 0), Vector3.new(0.1, 6.4, a.range - 2), PAPER, 0.5 * x, "smooth")
				end
				return
			end
			local x = math.clamp(since / a.time, 0, 1)
			local gone = 1 - Ease.at(since, a.time, a.time + 0.3)
			if gone > 0 then
				local pages = if d.low then 2 else 5
				for k = 0, pages - 1 do
					local turn = math.rad(-a.angle / 2 + a.angle * math.max(0, x - k * 0.045))
					local cf = base * CFrame.Angles(0, turn, 0) * CFrame.new(0, 3.4, -a.range / 2 - 1) * CFrame.Angles(0, 0, -0.16 * k)
					d:box(cf, Vector3.new(if k == 0 then 0.16 else 0.07, 6.8 - k * 0.5, a.range - 2), if k == 0 then PAPER elseif k % 2 == 1 then TEAL else RED, (if k == 0 then 0.96 else 0.5 - k * 0.08) * gone, "smooth")
				end
				local lead = base * CFrame.Angles(0, math.rad(-a.angle / 2 + a.angle * x), 0)
				d:beam((lead * CFrame.new(0, 0.2, -1.5)).Position, (lead * CFrame.new(0, 0.2, -a.range)).Position, 0.6 * gone, WHITE, gone)
				d:beam((lead * CFrame.new(0, 0.2, -a.range)).Position, (lead * CFrame.new(0, 6.9, -a.range)).Position, 0.35 * gone, WHITE, gone)
				-- the floor behind it is scored
				local arc = math.max(1, math.min(a.angle * x, 110))
				local mid = base * CFrame.new(0, 0.12, 0) * CFrame.Angles(0, math.rad(-a.angle / 2 + a.angle * x - arc / 2), 0)
				d:ring(mid, a.range, 0.5, WHITE, 0.9 * gone, arc)
				d:ring(mid, a.range * 0.66, a.range * 0.6, PAPER, 0.24 * gone, arc)
			end
			for k = 0, if d.low then 3 else 7 do
				local at = k / 7
				local cf = base * CFrame.Angles(0, math.rad(-a.angle / 2 + a.angle * at), 0) * CFrame.new(0, 2, -a.range * 0.8)
				d:sparks(cf, since - at * a.time, { n = 5, seed = c.seed + k, color = PAPER, color2 = if k % 2 == 0 then RED else TEAL, speed = 14, spread = 0.7, gravity = 16, drag = 2, size = 0.6, life = 0.9, mat = "smooth", kind = "box" })
			end
		end,
		cues = { { "hit", "sound", "edgewise.flip", after = -0.4 }, { "hit", "sound", "edgewise.page" }, { "hit", "shake", 0.35 } },
	},
	-- he is in seven places, always where the player was. The last cut comes from above
	["edgewise.cuts"] = {
		length = 2.5,
		draw = function(d: any, t: number, c: any)
			local a, i, spot = c.attack, c.n or 1, c.to
			local last = i == a.hunt
			local big = if last then 1.9 else 1
			local since = t - c.hit
			if since < -0.05 or since > 1 then
				return
			end
			local grow = Ease.outCubic(math.clamp((since + 0.05) / 0.09, 0, 1))
			local at = CFrame.new(spot) * CFrame.Angles(0, i * 1.1 + c.seed, 0)
			local tint = if i % 2 == 0 then RED else TEAL
			local reach = a.radius * 1.25 * big
			for side = -1, 1, 2 do
				-- two curved cuts cross over the spot, the second a blink after the first
				local own = since - (side + 1) * 0.02
				local run = Ease.outCubic(math.clamp((own + 0.05) / 0.09, 0, 1))
				local thin = 1 - Ease.at(own, 0.06, if last then 0.55 else 0.3)
				if thin > 0 then
					local from = (at * CFrame.new(side * reach, 6.4 * big, 0.6)).Position
					local far = from:Lerp((at * CFrame.new(-side * reach, 0.2, -0.6)).Position, run)
					local over = from:Lerp(far, 0.5) + (at * CFrame.new(side * 1.6 * big, 1.2 * big, 1.2)).Position - at.Position
					Blow.slash(d, from, over, far, 1.1 * big * thin, CUTS[if (i + side) % 2 == 0 then 1 else 2], thin)
				end
			end
			Blow.land(d, spot, since, if last then 11 else 6, "paper", c.seed + i)
			local floor = at * CFrame.new(0, 0.12, 0)
			local open = grow * (1 - Ease.at(since, 0.25, if last then 0.85 else 0.5))
			if open > 0 then
				slit(d, floor * CFrame.Angles(0, 0.6, 0), a.radius * 2, open, 0.7 * big, 1)
				if last then
					slit(d, floor * CFrame.new(0, 0.02, 0) * CFrame.Angles(0, -0.8, 0), a.radius * 2, open, 0.7 * big, 1)
				end
			end
			if last then
				Blow.crater(d, spot, since, 6, 1.3, "paper", c.seed)
				local out = Ease.outCubic(Ease.at(since, 0, 0.5))
				Blow.swell(d, floor, a.radius * (0.6 + 1.6 * out), 4, "paper", 1 - out, c.seed)
				d:light(spot + Vector3.new(0, 4, 0), PAPER, 34, 3 * (1 - Ease.at(since, 0.1, 0.6)))
			end
			d:sparks(spot + Vector3.new(0, 1.5, 0), since, { n = if last then 26 else 5, seed = c.seed + i, color = PAPER, color2 = tint, speed = if last then 26 else 13, spread = 0.6, gravity = 22, drag = 1.8, size = if last then 0.8 else 0.5, life = if last then 1 else 0.7, mat = "smooth", kind = "box" })
		end,
		cues = { { "hit", "sound", "edgewise.cut" }, { "hit", "shake", 0.18 } },
	},
	-- he spins three times and cuts a paper star into the floor, always between the cuts before
	["edgewise.star"] = {
		length = 4.6,
		draw = function(d: any, t: number, c: any)
			local a = c.attack
			local waves = a.waves or 1
			local shut = 1 - Ease.at(t, c.hit + (waves - 1) * a.gap + 0.5, c.hit + (waves - 1) * a.gap + 1)
			for i, ray in Blow.rays(c) do
				local since = t - ray.hit
				if since > -0.05 and shut > 0 then
					local run = Ease.outQuad(math.clamp((since + 0.05) / 0.14, 0, 1))
					local long = (a.range - 4) * run
					local thin = 1 - Ease.at(since, 0.05, 0.36)
					local hand = if ray.wave % 2 == 0 then -1 else 1
					if thin > 0 then
						Blow.slash(d, (ray.at * CFrame.new(0, 1.6, -3)).Position, (ray.at * CFrame.new(hand * 3, 3.4, -4 - long * 0.5)).Position, (ray.at * CFrame.new(0, 1, -4 - long)).Position, 1.5 * thin, CUTS[ray.wave % 2 + 1], thin)
					end
					-- the cuts stay open, so the star grows with every wave
					local open = Ease.outCubic(Ease.at(since, 0, 0.14)) * (0.55 + 0.45 * thin) * shut
					slit(d, ray.at * CFrame.new(0, 0.1 + ray.wave * 0.012, -4 - long / 2), long, open, a.radius * 0.5, shut)
					if not d.low or i % 2 == 0 then
						Blow.lane(d, ray.at.Position, (ray.at * CFrame.new(0, 0, -a.range)).Position, since, a.radius, "paper")
						d:sparks(ray.at * CFrame.new(0, 1.2, -a.range * 0.45), since, { n = 6, seed = c.seed + i, color = PAPER, color2 = if ray.wave % 2 == 0 then TEAL else RED, speed = 17, spread = 0.6, gravity = 18, drag = 1.8, size = 0.6, life = 0.9, mat = "smooth", kind = "box" })
					end
				end
			end
			for w = 0, waves - 1 do
				local since = t - c.hit - w * a.gap
				Blow.land(d, c.root.Position, since, 9 + 2 * w, "paper", c.seed + w)
				if since > 0 and since < 0.5 then
					Blow.swell(d, c.root, 3 + 26 * since, 2.6, "paper", 1 - since * 2, c.seed + w)
				end
			end
		end,
		cues = { { "hit", "sound", "edgewise.flip", after = -1 }, { "hit", "sound", "edgewise.flip", after = -0.5 }, { "each", "sound", "edgewise.page" }, { "each", "sound", "edgewise.cut" }, { "each", "shake", 0.35 }, { "last", "sound", "edgewise.cut.big" }, { "last", "stop", 0.08 }, { "last", "impact", 0.06 }, { "last", "shake", 0.6 } },
	},
}
