--!strict
-- What Lady Frostpane's attacks look like: windows that fall, a hall that bursts three times, a floor full of ice, and herself in pieces.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Kit = require(ReplicatedStorage.Shared.Kit)
local Blow = require(script.Parent.Parts.blow)
local Ease = Kit.Ease

local ICE, PALE, VIOLET, BLUE, ROSE = Color3.fromHex("6FB4CC"), Color3.fromHex("A6D0DE"), Color3.fromHex("8E6BE8"), Color3.fromHex("4C86D0"), Color3.fromHex("B0608F")
local LEAD = Color3.fromHex("23242F")
local GLASS = { ICE, BLUE, VIOLET, PALE, ROSE, BLUE }
local WHITE = Color3.fromHex("F0F7FF")
local SHARD, PRISM = { { Color3.fromHex("1F3F70"), BLUE, ICE }, { ICE, PALE, WHITE } }, { { Color3.fromHex("33206A"), VIOLET, ICE }, { ROSE, PALE, WHITE } }
local COLD = { BLUE, ICE, PALE }
local PATCHES = 36 -- places where the floor can freeze

local function aim(c: any): CFrame
	if not c.begin then
		local from = c.root.Position
		local gap = Vector3.new(c.to.X - from.X, 0, c.to.Z - from.Z)
		c.begin = CFrame.lookAt(from, from + (if gap.Magnitude > 0.1 then gap else c.root.LookVector)) * CFrame.new(0, 0.1, 0)
	end
	return c.begin
end

-- one window: coloured glass, two dark bars and a bright lower edge
local function window(d: any, at: CFrame, wide: number, high: number, color: Color3, alpha: number)
	d:box(at, Vector3.new(wide, high, 0.12), color, 0.55 * alpha)
	for side = -1, 1, 2 do
		d:box(at * CFrame.new(side * wide / 2, 0, 0), Vector3.new(0.18, high, 0.24), LEAD, alpha)
	end
	d:box(at * CFrame.new(0, -high / 2, 0), Vector3.new(wide, 0.2, 0.2), PALE, alpha)
end

local function burst(d: any, at: CFrame, since: number, n: number, seed: number, color: Color3, speed: number)
	d:sparks(at, since, { n = if d.low then math.ceil(n / 2) else n, seed = seed, color = color, color2 = PALE, speed = speed, spread = 0.75, up = Vector3.new(0, 1, 0), gravity = 42, size = 0.7, long = 1.7, life = 0.7, kind = "box", alpha = 0.85 })
end

return {
	["ladyFrostpane.shards"] = {
		length = 3.7,
		draw = function(d: any, t: number, c: any)
			local a = c.attack
			for i, spot in c.spots do
				local since = t - c.hit - (i - 1) * a.gap
				local color = GLASS[1 + i % 6]
				local floor = CFrame.new(spot) * CFrame.Angles(0, i * 1.3 + c.seed, 0)
				if since > -0.6 and since < 0.17 then
					-- it hangs in the sky for a moment, tips, and comes straight down
					local drop = Ease.at(since, -0.15, 0) ^ 2
					local at = floor * CFrame.new(0, 4.4 + 13 * (1 - drop), 0) * CFrame.Angles(0, 0, 0.16 * math.sin(i * 3) * (1 - drop))
					window(d, at, 5.4, 9, color, Ease.at(since, -0.6, -0.35))
				elseif since >= 0.17 then
					burst(d, floor * CFrame.new(0, 4.5, 0), since - 0.17, 9, c.seed + i, color, 17)
				end
				if since >= 0 and since < 0.8 then
					local fade = 1 - since / 0.8
					d:disc(floor * CFrame.new(0, 0.08, 0), a.radius * Ease.outQuint(math.min(1, since / 0.2)), color, 0.4 * fade)
					d:ring(floor * CFrame.new(0, 0.12, 0), a.radius * Ease.outCubic(math.min(1, since / 0.3)), 0.4 * fade, PALE, fade)
				end
			end
		end,
		cues = { { 0.3, "sound", "ladyFrostpane.chime" }, { "each", "sound", "ladyFrostpane.pane" }, { "each", "shake", 0.18 } },
	},
	["ladyFrostpane.hall"] = {
		length = 3.4,
		draw = function(d: any, t: number, c: any)
			local a = c.attack
			local lane = if t < c.hit then CFrame.lookAt(c.root.Position, Vector3.new(c.to.X, c.root.Position.Y, c.to.Z)) else aim(c)
			local frames = if d.low then 4 else 6
			-- when the blast number `blast` reaches the frame number i
			local function reached(i: number, blast: number): number
				return t - c.hit - blast * a.gap - 0.2 * i / frames
			end
			for i = 1, frames do
				local up = Ease.back(Ease.at(t, 0.2 + i * 0.08, 0.5 + i * 0.08))
				local at = lane * CFrame.new(0, 0, -a.range * (i - 0.35) / frames)
				local last = reached(i, 2)
				if up > 0 and last < 0 then
					-- a pointed window as wide as the hall, half of it bursts at every blast
					local shake = 0.12 * math.sin(t * 60) * math.max(0, 1 - math.abs(reached(i, 1)) * 4)
					local tall = 8.5 * up
					for side = -1, 1, 2 do
						local foot = at * CFrame.new(side * a.radius + shake, 0, 0)
						d:box(foot * CFrame.new(0, tall / 2, 0), Vector3.new(0.4, tall, 0.4), LEAD, 1)
						d:beam((foot * CFrame.new(0, tall, 0)).Position, (at * CFrame.new(shake, tall + 3.4 * up, 0)).Position, 0.34, PALE, 0.9)
						if reached(i, if side < 0 then 0 else 1) < 0 then
							d:box(at * CFrame.new(side * a.radius / 2, tall / 2, 0), Vector3.new(a.radius * 0.96, tall, 0.12), GLASS[1 + (i * 2 + side) % 6], 0.42)
						end
					end
				end
				for blast = 0, 2 do
					local mine = reached(i, blast)
					if mine > 0 and mine < 0.9 then
						burst(d, at * CFrame.new(if blast == 0 then -2 elseif blast == 1 then 2 else 0, 5, 0), mine, if blast == 2 then 12 else 7, c.seed + i * 7 + blast, GLASS[1 + (i + blast) % 6], 15 + blast * 5)
					end
				end
			end
			for blast = 0, a.count - 1 do
				local since = t - c.hit - blast * a.gap
				if since > 0 and since < 0.5 then
					local fade = 1 - since / 0.5
					local reach = a.range * Ease.outQuad(math.min(1, since / 0.2))
					local wide = 1 + blast * 0.35
					local middle = lane * CFrame.new(0, 4, 0)
					d:beam(middle.Position, (middle * CFrame.new(0, 0, -reach)).Position, 4.4 * wide * fade * fade + 0.05, ICE, 0.42 * fade)
					d:beam(middle.Position, (middle * CFrame.new(0, 0, -reach)).Position, 1.3 * wide * fade * fade + 0.03, PALE, fade)
					for k = 1, if d.low then 1 else 4 do
						d:ring(middle * CFrame.new(0, 0, -reach * k / 4.2) * CFrame.Angles(math.rad(90), 0, 0), (1.2 + 3 * (1 - fade)) * wide, 0.5 * fade, if k % 2 == 0 then PALE else ICE, 0.85 * fade)
					end
					d:light((middle * CFrame.new(0, 0, -reach * 0.5)).Position, ICE, 34, fade)
				end
				if since > 0 then
					local cold = 1 - Ease.at(since, 0.5, 1.1)
					d:box(lane * CFrame.new(0, 0, -a.range / 2), Vector3.new(a.radius * 2, 0.06, a.range), ICE, 0.16 * cold)
				end
			end
		end,
		cues = {
			{ 0.25, "sound", "ladyFrostpane.pane" }, { "each", "sound", "ladyFrostpane.gust" }, { "each", "shake", 0.45 }, { 1.1, "sound", "ladyFrostpane.icicle" }, { 1.6, "sound", "ladyFrostpane.icicle" },
			{ 2, "stop", 0.06 }, { 2.05, "sound", "ladyFrostpane.icebreak" }, { 2, "shake", 0.7 },
		},
	},
	["ladyFrostpane.freeze"] = {
		length = 4.4,
		draw = function(d: any, t: number, c: any)
			local a = c.attack
			if not c.patches then
				-- everywhere on the floor, but never on a safe place
				c.patches = {}
				for i = 1, PATCHES do
					local out, turn = 45 * math.sqrt((i - 0.5) / PATCHES), i * 2.4
					local at = c.to + Vector3.new(math.cos(turn) * out, 0, math.sin(turn) * out)
					local free = true
					for _, safe in c.spots do
						if (safe - at).Magnitude < a.radius + 3.4 then
							free = false
						end
					end
					if free then
						table.insert(c.patches, { at = at, out = out / 45, turn = turn, pick = Ease.rand(i * 3 + c.seed) })
					end
				end
			end
			local x = Ease.at(t, 0.3, c.hit)
			local since = t - c.hit
			local melt = 1 - Ease.at(since, 1.15, 1.6)
			for i, p in c.patches do
				if melt > 0 and not (d.low and i % 2 == 0) then
					-- frost creeps in from the walls
					local grown = Ease.outQuad(Ease.at(x, (1 - p.out) * 0.66, (1 - p.out) * 0.66 + 0.34))
					local floor = CFrame.new(p.at) * CFrame.Angles(0, p.turn, 0) * CFrame.new(0, 0.06 + 0.004 * i, 0)
					if since < 0.12 then
						d:disc(floor, 5.4 * grown, if since >= 0 then PALE else ICE, if since >= 0 then 0.42 else 0.12 + 0.16 * x)
					end
					if i % 5 == 0 then
						Blow.land(d, p.at, since, 7, "ice", i)
					end
					if since > 0 then
						-- and then it stands up, all at once
						local tall = 6 + 6 * p.pick
						Blow.shards(d, p.at - Vector3.new(0, 0.3, 0), Vector3.new(math.sin(i * 5), 0, math.cos(i * 3)), tall, Ease.back(math.min(1, since / 0.09)) * melt, if i % 4 == 0 then PRISM else SHARD, 0.96, i, if i % 3 == 0 then 4 else 2)
						if since < 0.12 and i % 4 == 0 then
							d:emit("mist", floor, Vector3.new(6, 0.4, 6), 2.4, 1.2)
						end
					elseif not d.low and i % 2 == 0 then
						d:cone(floor, 0.4 * grown, 0.9 * grown + 0.2 * math.sin(t * 9 + i) * grown, ICE, 0.7)
					end
				end
			end
			-- the light that leaves her gown, and the ring it makes when it is let go
			if since < 0 then
				local up = c.root * CFrame.new(0, 7.5, 0)
				for i = 0, if d.low then 1 else 4 do
					d:ring(up * CFrame.new(0, i * 1.1 - 2, 0) * CFrame.Angles(0, t * (1 + i * 0.4), 0), (3 + i * 1.6) * x, 0.3, GLASS[1 + i], 0.8 * x, 250)
				end
				d:light(up.Position, ICE, 30, 0.9 * x)
			elseif since < 0.6 then
				local fade = 1 - since / 0.6
				local floor = CFrame.new(c.to)
				local r = 48 * Ease.outQuint(since / 0.6)
				Blow.hoop(d, floor * CFrame.new(0, 1.4, 0), r, 4 * fade, COLD, fade, "soft")
				Blow.teeth(d, floor, r, 18, 5 * fade, 0.8, 2.4, COLD, fade, c.seed)
				Blow.land(d, c.root.Position, since, 9, "ice", c.seed)
				d:light((c.root * CFrame.new(0, 6, 0)).Position, PALE, 60, fade)
			end
			for i, p in c.patches do
				if since > 1.2 and i % 4 == 0 then
					burst(d, CFrame.new(p.at + Vector3.new(0, 3, 0)), since - 1.2, 5, i + c.seed, ICE, 12)
				end
			end
		end,
		cues = {
			{ 0.1, "sound", "ladyFrostpane.deepfreeze" }, { "hit", "flash", 0.5 }, { "hit", "stop", 0.1 }, { "hit", "shake", 0.9 }, { 3.6, "sound", "ladyFrostpane.icicle" },
		},
	},
	["ladyFrostpane.break"] = {
		length = 4.8,
		draw = function(d: any, t: number, c: any)
			local a = c.attack
			local floor = c.root * CFrame.new(0, 0.1, 0)
			local heart = c.root * CFrame.new(0, 7.5, 0)
			if t < c.hit then
				-- cracks full of light run over the floor from under her
				local x = Ease.at(t, 0.3, c.hit)
				for i = 1, if d.low then 4 else 9 do
					local way = floor * CFrame.Angles(0, i * 0.698 + c.seed, 0)
					d:zap((way * CFrame.new(0, 0, -1)).Position, (way * CFrame.new(0, 0, -1 - 12 * x * (0.6 + 0.4 * Ease.rand(i)))).Position, 0.2 * x, PALE, x, i + c.seed, 0.12)
				end
				d:light(heart.Position, PALE, 24, x)
				return
			end
			for i = 1, a.count do
				local since = t - c.hit - (i - 1) * a.gap
				local radius = a.speed * since
				if since >= 0 and radius < a.range + 2 then
					local fade = 1 - Ease.at(radius, a.range * 0.75, a.range + 2)
					d:ring(floor, radius, 0.5, PALE, 0.95 * fade)
					d:ring(floor, radius - 1, 1.8, GLASS[1 + i], 0.35 * fade)
					-- panes of her own gown, upright, tumbling outward
					local n = if d.low then 6 else 13
					for k = 1, n do
						local way = floor * CFrame.Angles(0, (k + 0.5 * (i % 2)) / n * 2 * math.pi + since * (if i % 2 == 0 then 0.7 else -0.7), 0)
						local at = way * CFrame.new(0, 2.3 + 0.8 * math.sin(k * 2.1 + since * 6), -radius) * CFrame.Angles(since * 5 + k, 0, 0.5 * math.sin(k * 1.7))
						d:box(at, Vector3.new(2.5, 4, 0.12), GLASS[1 + (k + i) % 6], 0.7 * fade)
						d:box(at * CFrame.new(0, -2, 0), Vector3.new(2.5, 0.16, 0.2), PALE, 0.9 * fade)
					end
				end
				if since >= 0 and since < 0.35 then
					local flash = 1 - since / 0.35
					for k = 0, if d.low then 1 else 2 do
						d:ring(heart * CFrame.Angles(k * 1.05 + i, 0, k * 0.8), 2 + 13 * Ease.outCubic(1 - flash), 0.6 * flash, if k == 1 then PALE else ICE, flash)
					end
					d:light(heart.Position, PALE, 44, flash)
				end
			end
			burst(d, heart, t - c.hit, 26, c.seed, ICE, 34)
			-- everything is pulled back into one place
			local x = Ease.at(t, 3.05, 3.55)
			if x > 0 and x < 1 then
				for i = 1, if d.low then 5 else 12 do
					local turn = i * 2.4 + 5 * x
					local out = 16 * (1 - x * x)
					d:box(heart * CFrame.new(math.cos(turn) * out, 5 * math.sin(i * 1.7) * (1 - x), math.sin(turn) * out) * CFrame.Angles(x * 9 + i, i, 0), Vector3.new(0.6, 1.8, 0.1), GLASS[1 + i % 6], 0.85)
				end
				d:ring(floor, 17 * (1 - x), 0.6, PALE, x)
			end
			local whole = t - 3.55
			if whole > 0 and whole < 0.5 then
				d:ring(floor, 2 + 9 * Ease.outCubic(whole / 0.5), 0.6 * (1 - whole / 0.5), ICE, 1 - whole / 0.5)
			end
		end,
		cues = {
			{ 0.35, "sound", "ladyFrostpane.icicle" }, { "hit", "sound", "ladyFrostpane.icebreak" }, { "hit", "flash", 0.6 }, { "hit", "stop", 0.1 }, { "hit", "impact", 0.08 }, { "hit", "shake", 1 }, { "each", "shake", 0.5 },
			{ 3.5, "sound", "ladyFrostpane.pane" },
		},
	},
}
