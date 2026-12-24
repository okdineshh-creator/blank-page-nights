--!strict
-- Edgewise's three attacks: a cut that opens the air, a page that turns across the room, and a hundred cuts at once.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Kit = require(ReplicatedStorage.Shared.Kit)
local Ease = Kit.Ease

local WHITE, PAPER = Color3.fromHex("F4E2BA"), Color3.fromHex("E6D6B0")
local RED, TEAL, INK = Color3.fromHex("B03A44"), Color3.fromHex("3F848C"), Color3.fromHex("42131B")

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
	["edgewise.cut"] = {
		length = 2.4,
		draw = function(d: any, t: number, c: any)
			local a = c.attack
			local base = aim(c)
			for i = 1, a.count or 1 do
				local since = t - c.hit - (i - 1) * (a.gap or 0)
				if since > -0.06 and since < 0.8 then
					local run = Ease.outQuad(math.clamp((since + 0.06) / 0.12, 0, 1))
					local long = a.range * run
					local tilt = if i == 1 then 0.5 else -0.9
					local mid = base * CFrame.new(0, 0, -long / 2)
					-- a sheet of light for an instant, then its two halves slip apart
					local flash = 1 - Ease.at(since, 0, 0.13)
					local slip = Ease.outCubic(Ease.at(since, 0.03, 0.4))
					if flash > 0 then
						d:box(mid * CFrame.new(0, 3.4, 0) * CFrame.Angles(0, 0, tilt), Vector3.new(0.1, 4.6 * flash, long), WHITE, 0.5 * flash)
					end
					local fade = 1 - Ease.at(since, 0.2, 0.55)
					for side = -1, 1, 2 do
						d:box(mid * CFrame.new(0, 3.4, 0) * CFrame.Angles(0, 0, tilt) * CFrame.new(side * slip * 0.9, side * slip * 0.7, 0), Vector3.new(0.12, 6, long), if side > 0 then RED else TEAL, 0.3 * fade, "smooth")
					end
					d:beam((base * CFrame.new(0, 3.4, 0)).Position, (base * CFrame.new(0, 3.4, -long)).Position, 0.5 * fade, WHITE, fade)
					local open = Ease.outCubic(Ease.at(since, 0, 0.14)) * (1 - Ease.at(since, 0.3, 0.6))
					if open > 0 then
						slit(d, mid * CFrame.new(0, 0.1, 0), long, open, a.radius * 0.62, 1 - Ease.at(since, 0.45, 0.62))
					end
					for k = 1, 3 do
						d:sparks(base * CFrame.new(0, 1.2, -a.range * (k / 3 - 0.12)), since - k * 0.02, { n = 7, seed = c.seed + i * 7 + k, color = PAPER, color2 = if i == 1 then RED else TEAL, speed = 13, spread = 0.55, gravity = 18, drag = 2, size = 0.55, life = 0.8, mat = "smooth", kind = "box" })
					end
				end
			end
		end,
		cues = { { 0.05, "sound", "edgewise.flip" }, { "each", "sound", "edgewise.cut" }, { "each", "shake", 0.3 } },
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
		cues = { { 0.6, "sound", "edgewise.flip" }, { "hit", "sound", "edgewise.page" }, { "hit", "shake", 0.35 } },
	},
	["edgewise.cuts"] = {
		length = 4,
		draw = function(d: any, t: number, c: any)
			local a = c.attack
			for i, spot in c.spots do
				local last = i == #c.spots
				local big = if last then 2.1 else 1
				local since = t - c.hit - (i - 1) * a.gap
				if since > -0.05 and since < 1 then
					local grow = Ease.outCubic(math.clamp((since + 0.05) / 0.09, 0, 1))
					local fade = 1 - Ease.at(since, 0.1, if last then 0.6 else 0.34)
					local at = CFrame.new(spot) * CFrame.Angles(0, i * 1.1 + c.seed, 0)
					local tint = if i % 2 == 0 then RED else TEAL
					for side = -1, 1, 2 do
						local cut = at * CFrame.new(0, 3.2 * big, 0) * CFrame.Angles(0, side * 0.3, side * (0.7 + i % 3 * 0.12))
						local long = a.radius * 2.6 * big * grow
						if fade > 0 then
							d:box(cut, Vector3.new(0.4 * fade * big, long, 0.12), WHITE, 0.9 * fade)
							d:box(cut * CFrame.new(side * 0.3 * big * (1 - fade), 0, 0.1), Vector3.new(1.5 * fade * big, long * 0.84, 0.06), tint, 0.75 * fade, "smooth")
						end
					end
					local floor = at * CFrame.new(0, 0.12, 0)
					local open = grow * (1 - Ease.at(since, 0.25, if last then 0.85 else 0.5))
					if open > 0 then
						slit(d, floor * CFrame.Angles(0, 0.6, 0), a.radius * 2 * big, open, 0.7 * big, 1)
					end
					if last then
						slit(d, floor * CFrame.new(0, 0.02, 0) * CFrame.Angles(0, -0.8, 0), a.radius * 2 * big, open, 0.7 * big, 1)
						local out = Ease.outCubic(Ease.at(since, 0, 0.5))
						d:ring(floor, a.radius * (0.6 + 1.7 * out), 1.4 * (1 - out), WHITE, 1 - out)
						d:ring(floor, a.radius * (0.4 + 1.2 * out), 2.4 * (1 - out), RED, 0.7 * (1 - out))
						d:light(spot + Vector3.new(0, 4, 0), PAPER, 34, 3 * fade)
					end
					d:sparks(spot + Vector3.new(0, 1.5, 0), since, { n = if last then 26 else 5, seed = c.seed + i, color = PAPER, color2 = tint, speed = if last then 26 else 13, spread = 0.6, gravity = 22, drag = 1.8, size = if last then 0.8 else 0.5, life = if last then 1 else 0.7, mat = "smooth", kind = "box" })
				end
			end
		end,
		cues = { { 0.8, "sound", "edgewise.flip" }, { "each", "sound", "edgewise.cut" }, { "each", "shake", 0.14 }, { 2.44, "sound", "edgewise.cut.big" }, { 2.44, "stop", 0.08 }, { 2.44, "impact", 0.06 }, { 2.44, "shake", 0.6 } },
	},
}
