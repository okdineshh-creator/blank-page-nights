--!strict
-- Grandmother Crease's four attacks: a sleeve as long as the room, a flock of cranes, rings of folded paper,
-- and a letter crumpled so small that it bursts.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Kit = require(ReplicatedStorage.Shared.Kit)
local Ease = Kit.Ease

local WHITE, PAPER, GOLD = Color3.fromHex("DCC38C"), Color3.fromHex("C9B68A"), Color3.fromHex("C98F3E")
local RED, DEEP, TEAL = Color3.fromHex("A8323E"), Color3.fromHex("6E1E28"), Color3.fromHex("3F848C")
local TINTS = { PAPER, RED, TEAL }

local function aim(c: any): CFrame
	if not c.begin then
		local from = c.root.Position
		local gap = Vector3.new(c.to.X - from.X, 0, c.to.Z - from.Z)
		c.begin = CFrame.lookAt(from, from + (if gap.Magnitude > 0.1 then gap else c.root.LookVector))
	end
	return c.begin
end

-- one origami crane, flapping. cf looks where it flies
local function crane(d: any, cf: CFrame, size: number, flap: number, color: Color3, alpha: number)
	for side = -1, 1, 2 do
		d:box(cf * CFrame.Angles(0, side * 0.35, side * flap) * CFrame.new(side * 1.05 * size, 0, 0), Vector3.new(2 * size, 0.07, 0.9 * size), color, alpha, "smooth")
	end
	d:box(cf, Vector3.new(0.3, 0.5, 1.5) * size, color, alpha, "smooth")
	d:box(cf * CFrame.new(0, 0.5 * size, 1.1 * size) * CFrame.Angles(-0.8, 0, 0), Vector3.new(0.16, 0.16, 1.3) * size, color, alpha, "smooth")
	d:box(cf * CFrame.new(0, 0.55 * size, -1.1 * size) * CFrame.Angles(0.8, 0, 0), Vector3.new(0.16, 0.16, 1.3) * size, color, alpha, "smooth")
end

return {
	["grandmotherCrease.slam"] = {
		length = 2.7,
		draw = function(d: any, t: number, c: any)
			local a = c.attack
			local base = aim(c)
			local since = t - c.hit
			if since < -0.03 or since > 1.4 then
				return
			end
			-- out in a blink, stays a moment, then rolls back up
			local reach = a.range * Ease.outQuad(math.clamp((since + 0.03) / 0.13, 0, 1)) * (1 - Ease.smooth(Ease.at(since, 0.42, 0.85)))
			local fade = 1 - Ease.at(since, 0.78, 0.88)
			local n = if d.low then 7 else 13
			local step = a.range / n
			local bounce = 0.5 * math.max(0, 1 - since * 3) * math.sin(since * 40)
			for i = 1, n do
				local at = i * step - step / 2
				if at < reach and fade > 0 then
					local r = a.radius * (0.42 + 0.22 * i / n)
					local cf = base * CFrame.new(0, r * 0.8 + bounce * (i % 2 * 2 - 1), -at)
					local tint = if i % 3 == 0 then TEAL else RED
					d:cone(cf * CFrame.Angles(math.rad(90), 0, 0), r, step * 0.78, tint, fade)
					d:cone(cf * CFrame.Angles(math.rad(-90), 0, 0), r, step * 0.78, DEEP, fade)
				end
			end
			if reach > 3 and fade > 0 then
				local lip = base * CFrame.new(0, a.radius * 0.62, -reach)
				d:ring(lip * CFrame.Angles(math.rad(90), 0, 0), a.radius * 0.8, 0.5, GOLD, fade)
			end
			-- the floor jumps along the whole strip
			local gone = 1 - Ease.at(since, 0.05, 0.6)
			if since >= 0 and gone > 0 then
				for side = -1, 1, 2 do
					d:box(base * CFrame.new(side * a.radius * (0.75 + 0.35 * (1 - gone)), 0.12, -a.range / 2), Vector3.new(0.6 * gone, 0.1, a.range), PAPER, gone)
				end
				for k = 1, 4 do
					d:sparks(base * CFrame.new(0, 0.6, -a.range * (k / 4 - 0.1)), since - k * 0.02, { n = 7, seed = c.seed + k, color = PAPER, color2 = RED, speed = 19, spread = 0.6, gravity = 26, drag = 1.8, size = 0.7, life = 0.9, mat = "smooth", kind = "box" })
				end
				local tip = base * CFrame.new(0, 0.12, -a.range)
				local out = Ease.outCubic(math.min(1, since / 0.45))
				d:ring(tip, a.radius * (0.5 + 1.4 * out), 1.6 * gone, WHITE, gone)
			end
		end,
		cues = { { 0.5, "sound", "crease.fold" }, { "hit", "sound", "crease.slam" }, { "hit", "shake", 0.55 }, { 1.65, "sound", "crease.roll" } },
	},
	["grandmotherCrease.cranes"] = {
		length = 3.6,
		draw = function(d: any, t: number, c: any)
			local a = c.attack
			local base = aim(c)
			local thrown = c.hit - 0.28
			for i, spot in c.spots do
				local land = c.hit + (i - 1) * a.gap
				local since = t - land
				local tint = TINTS[(i - 1) % 3 + 1]
				if t > thrown and since < 0 then
					local x = (t - thrown) / (land - thrown)
					local side = if i % 2 == 0 then 1 else -1
					local from = (base * CFrame.new(side * 3, 17, -1)).Position
					local high = base * CFrame.new(side * (6 + i * 1.5), 27 + i % 3 * 2, 2 - i)
					local function place(back: number): Vector3
						local u = math.clamp(x - back, 0, 1) ^ 1.3
						return from:Lerp(high.Position, u):Lerp(high.Position:Lerp(spot + Vector3.new(0, 0.6, 0), u), u)
					end
					local nose, tail = place(0), place(0.04)
					if (nose - tail).Magnitude > 0.02 then
						local dive = Ease.at(x, 0.6, 0.85)
						local flap = math.sin(t * 16 + i) * 0.8 * (1 - dive) + 0.9 * dive
						crane(d, CFrame.lookAt(nose, nose * 2 - tail), 1.5, flap, tint, 1)
						d:path({ tail, place(0.12), place(0.22) }, 0.34, 0.04, tint, 0.7, 0)
					end
				elseif since >= 0 and since < 0.9 then
					local out = Ease.outCubic(math.min(1, since / 0.3))
					local gone = 1 - Ease.at(since, 0.12, 0.6)
					local floor = CFrame.new(spot + Vector3.new(0, 0.12, 0)) * CFrame.Angles(0, i, 0)
					d:ring(floor, a.radius * (0.3 + 0.75 * out), 0.9 * gone, WHITE, gone)
					-- the crane opens into a paper flower
					for k = 1, if d.low then 4 else 7 do
						local leaf = floor * CFrame.Angles(0, k / 7 * 2 * math.pi, 0) * CFrame.new(0, 0.2, -a.radius * 0.3 * out) * CFrame.Angles(-0.35 - 0.9 * out, 0, 0)
						d:cone(leaf, 0.95 * gone, a.radius * 0.95 * out, if k % 2 == 0 then tint else PAPER, gone)
					end
					d:sparks(spot + Vector3.new(0, 1, 0), since, { n = 6, seed = c.seed + i, color = PAPER, color2 = tint, speed = 16, spread = 0.5, gravity = 22, drag = 2, size = 0.55, life = 0.8, mat = "smooth", kind = "box" })
				end
			end
		end,
		cues = { { 0.2, "sound", "crease.fold" }, { 0.82, "sound", "crease.cranes" }, { "each", "sound", "crease.burst" }, { "each", "shake", 0.2 } },
	},
	["grandmotherCrease.unfold"] = {
		length = 4.2,
		draw = function(d: any, t: number, c: any)
			local a = c.attack
			for ring = 0, (a.count or 1) - 1 do
				local since = t - c.hit - ring * a.gap
				local r = since * a.speed
				if since > 0 and r < a.range + 6 then
					local fade = 1 - Ease.at(r, a.range - 8, a.range + 6)
					local floor = c.root * CFrame.new(0, 0.12, 0)
					d:ring(floor, r, 0.7, WHITE, fade)
					d:ring(floor, math.max(0.1, r - a.radius * 0.5), a.radius, if ring == 0 then RED else TEAL, 0.35 * fade)
					-- a folding screen runs outward: panel in, panel out
					local n = if d.low then 16 else 32
					local wide = 2 * math.pi * r / n
					local tall = (3.4 + ring) * math.min(1, since * 5) * (0.55 + 0.45 * fade)
					for i = 1, n do
						local way = if i % 2 == 0 then 1 else -1
						local cf = floor * CFrame.Angles(0, i / n * 2 * math.pi, 0) * CFrame.new(0, tall / 2, -r) * CFrame.Angles(0.25, way * 0.55, 0)
						d:box(cf, Vector3.new(wide * 1.14, tall, 0.1), if way > 0 then PAPER elseif ring == 0 then RED else TEAL, 0.95 * fade, "smooth")
					end
				end
				if since >= 0 and since < 0.5 then
					d:light(c.root.Position + Vector3.new(0, 6, 0), PAPER, 36, 2.4 * (1 - since * 2))
					d:sparks(c.root.Position + Vector3.new(0, 3, 0), since, { n = 14, seed = c.seed + ring, color = PAPER, color2 = GOLD, speed = 26, spread = 0.7, gravity = 24, drag = 1.6, size = 0.7, life = 1, mat = "smooth", kind = "box" })
				end
			end
		end,
		cues = { { 0.6, "sound", "crease.fold" }, { "hit", "sound", "crease.unfold" }, { "hit", "shake", 0.4 }, { 2.1, "sound", "crease.unfold" }, { 2.1, "shake", 0.5 } },
	},
	["grandmotherCrease.crumple"] = {
		length = 3.6,
		draw = function(d: any, t: number, c: any)
			local a = c.attack
			local base = c.root
			local since = t - c.hit
			if since < 0 then
				-- every loose sheet in the room is pulled in and crushed
				local x = Ease.at(t, 0.3, c.hit)
				for i = 1, if d.low then 9 else 20 do
					local own = (x * 2.2 + Ease.rand(i * 2.3)) % 1
					local r = a.radius * 1.4 * (1 - own * own)
					local turn = i * 2.4 + own * 3.4
					local cf = base * CFrame.new(math.cos(turn) * r, 1.6 + Ease.rand(i) * 5 * (1 - own * 0.4), math.sin(turn) * r) * CFrame.Angles(t * 6 + i, t * 5, i)
					local w = 1.7 * (1 - own * 0.6) * math.min(1, x * 6)
					d:box(cf, Vector3.new(w, 0.07, w * 1.3), TINTS[i % 3 + 1], 0.95 * math.min(1, own * 6), "smooth")
				end
				for k = 0, 1 do
					local own = (t * 1.5 + k * 0.5) % 1
					d:ring(base * CFrame.new(0, 0.12, 0), a.radius * (1 - own), 0.4 * own, PAPER, own * x)
				end
				return
			end
			local out = Ease.outCubic(math.min(1, since / 0.32))
			local gone = 1 - Ease.at(since, 0.3, 0.95)
			local floor = base * CFrame.new(0, 0.14, 0)
			if gone > 0 then
				-- a folded star as wide as the blow, points first
				local n = if d.low then 8 else 14
				for layer = 0, 1 do
					for i = 1, n do
						local leaf = floor * CFrame.Angles(0, (i + layer * 0.5) / n * 2 * math.pi, 0) * CFrame.new(0, 0.4, -1.5) * CFrame.Angles(-(1.32 - layer * 0.55) - 0.12 * (1 - gone), 0, 0)
						local long = a.radius * (if layer == 0 then 0.96 else 0.8) * out
						d:cone(leaf, 1.9 * (0.4 + 0.6 * gone), long, if layer == 0 then (if i % 2 == 0 then RED else DEEP) else (if i % 2 == 0 then PAPER else TEAL), gone)
					end
				end
				d:ring(floor, a.radius * (0.4 + 0.75 * out), 1.8 * gone, WHITE, gone)
				d:ring(floor, a.radius * (0.3 + 0.5 * out), 3 * gone, GOLD, 0.6 * gone)
				d:light(base.Position + Vector3.new(0, 6, 0), PAPER, 44, 3.4 * gone)
			end
			d:sparks(base.Position + Vector3.new(0, 5, 0), since, { n = 34, seed = c.seed, color = PAPER, color2 = RED, speed = 34, spread = 0.7, gravity = 24, drag = 1.3, size = 0.95, life = 1.5, mat = "smooth", kind = "box" })
		end,
		cues = {
			{ 0.5, "sound", "crease.fold" }, { 0.9, "sound", "crease.fold" }, { 1.3, "sound", "crease.fold" }, { "hit", "sound", "crease.crumple" },
			{ "hit", "stop", 0.08 }, { "hit", "impact", 0.06 }, { "hit", "shake", 0.8 },
		},
	},
}
