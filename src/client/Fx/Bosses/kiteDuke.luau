--!strict
-- What the Kite Duke's attacks look like: strings that stab down from the storm, lightning led by a thread, a kite that falls like a spear, a wall of rain.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Kit = require(ReplicatedStorage.Shared.Kit)
local Blow = require(script.Parent.Parts.blow)
local Ease = Kit.Ease

local STORM, PALE, DEEP, NIGHT = Color3.fromHex("8C5CF0"), Color3.fromHex("CDB8FF"), Color3.fromHex("3A1E8A"), Color3.fromHex("2A2248")
local SILK = Color3.fromHex("5B4C98")
local HOT = Color3.fromHex("F1EAFF")
local BOLT, GLOW, THREAD = { { DEEP, STORM, DEEP }, { HOT, PALE, HOT } }, { DEEP, STORM, PALE }, { STORM, PALE, HOT }
local LINE, DOWN = { 0, 0.7, 1 }, { 0.1, 0.8, 1 }

-- a tight thread from a to b that shivers a little
local function thread(d: any, a: Vector3, b: Vector3, wide: number, alpha: number)
	d:lick(a, a:Lerp(b, 0.33), a:Lerp(b, 0.66), b, wide * 0.6, wide, THREAD, LINE, alpha, "hard")
end

local function aim(c: any): CFrame
	if not c.begin then
		local from = c.root.Position
		local gap = Vector3.new(c.to.X - from.X, 0, c.to.Z - from.Z)
		c.begin = CFrame.lookAt(from, from + (if gap.Magnitude > 0.1 then gap else c.root.LookVector))
	end
	return c.begin
end

-- one bolt out of the sky, with the light, the ring and the sparks where it lands
local function strike(d: any, at: Vector3, since: number, wide: number, seed: number)
	local fade = 1 - Ease.at(since, 0.08, 0.34)
	if fade > 0 then
		local high = at + Vector3.new(9 * (Ease.rand(seed) - 0.5), 36, 9 * (Ease.rand(seed + 3) - 0.5))
		Blow.bolt(d, high, at, 0.62 * fade, BOLT, fade, since, seed)
		d:light(at + Vector3.new(0, 3, 0), STORM, 20, 1.4 * fade)
	end
	Blow.land(d, at, since, wide, "storm", seed)
	local x = Ease.at(since, 0, 0.45)
	if x < 1 then
		Blow.hoop(d, CFrame.new(at + Vector3.new(0, 0.5, 0)), 0.6 + (wide - 0.6) * Ease.outCubic(x), 0.9 * (1 - x), THREAD, 1 - x, "soft")
	end
	d:sparks(CFrame.new(at + Vector3.new(0, 0.3, 0)), since, { n = if d.low then 3 else 6, seed = seed, color = PALE, color2 = STORM, speed = 17, spread = 0.75, gravity = 34, size = 0.26, long = 2.4, life = 0.6 })
end

return {
	["kiteDuke.strings"] = {
		length = 2.6,
		draw = function(d: any, t: number, c: any)
			local a = c.attack
			local way = aim(c)
			local n = if d.low then 4 else 7
			for i = 0, a.count - 1 do
				local since = t - c.hit - i * a.gap
				if since > -0.4 and since < 0.5 then
					local ready = Ease.at(since, -0.4, -0.1)
					local down = Ease.inCubic(Ease.at(since, -0.09, 0))
					local fade = 1 - Ease.at(since, 0.16, 0.5)
					local last: Vector3? = nil
					for k = 1, n do
						-- a needle on a string: it hangs over the lane, then stabs
						local side = ((k + i) % 2 * 2 - 1) * a.radius * 0.45
						local floor = way * CFrame.new(side, 0, -a.range * k / n)
						local up = 5.5 * (1 - down) + 1.6 * (1 - ready)
						local tip = (floor * CFrame.new(0, up + 0.1, 0)).Position
						local top = (floor * CFrame.new(-side * 2, 24, a.range * 0.16)).Position
						thread(d, top, tip, 0.07 + 0.12 * down * fade, ready * fade)
						d:cone(CFrame.new(tip + Vector3.new(0, 1.7, 0)) * CFrame.Angles(math.pi, 0, 0), 0.34 * fade + 0.02, 1.7, STORM, ready * fade)
						if since > 0 then
							-- the strings jump into each other along the floor
							local here = (floor * CFrame.new(0, 0.7, 0)).Position
							local from = last or (way * CFrame.new(0, 0.7, -2)).Position
							Blow.bolt(d, from, here, 0.3 * fade, BOLT, fade, t, c.seed + k)
							Blow.arc(d, CFrame.new((floor * CFrame.new(0, 0.4, 0)).Position) * CFrame.Angles(0, k * 2.4, 0), 0.6 + a.radius * Ease.outCubic(Ease.at(since, 0, 0.36)), 0, 2.6, 0.8 * fade, THREAD, fade, "soft")
							last = here
							if k % 2 == 0 and not d.low then
								d:sparks(floor * CFrame.new(0, 0.3, 0), since, { n = 4, seed = c.seed + k + i * 9, color = PALE, color2 = STORM, speed = 13, spread = 0.6, gravity = 30, size = 0.24, long = 2, life = 0.5 })
							end
						end
					end
					if since > 0 then
						Blow.lane(d, way.Position, (way * CFrame.new(0, 0, -a.range)).Position, since, a.radius, "storm")
						d:light((way * CFrame.new(0, 3, -a.range * 0.35)).Position, STORM, 30, 1.2 * fade)
					end
				end
			end
		end,
		cues = { { 0.45, "sound", "kiteDuke.tighten" }, { "each", "sound", "kiteDuke.stab" }, { "each", "shake", 0.28 }, { "hit", "stop", 0.05 } },
	},

	["kiteDuke.bolts"] = {
		length = 3.4,
		draw = function(d: any, t: number, c: any)
			local a = c.attack
			-- the storm drinks from his sword first
			local from = c.from.Position
			local pull = Ease.at(t, 0.6, c.hit) * (1 - Ease.at(t, 2.5, 2.75))
			if pull > 0 then
				Blow.bolt(d, from + Vector3.new(3 * math.sin(math.floor(t * 9)), 20, 3 * math.cos(math.floor(t * 7))), from, 0.36 * pull, BOLT, pull, t, c.seed)
				d:light(from, STORM, 16, 0.9 * pull)
			end
			for i, spot in c.spots do
				local since = t - c.hit - (i - 1) * a.gap
				if since > -0.55 and since < 0 then
					-- a thread finds the place, the ring closes on it
					local x = Ease.at(since, -0.55, 0)
					thread(d, spot + Vector3.new(0, 30, 0), spot + Vector3.new(0, 30 * (1 - Ease.outCubic(x)), 0), 0.14, 0.4 + 0.5 * x)
					d:ring(CFrame.new(spot + Vector3.new(0, 0.14, 0)), a.radius * (1 - 0.8 * x), 0.2, STORM, x)
				elseif since >= 0 and since < 1.3 then
					strike(d, spot, since, a.radius, c.seed + i * 11)
					local burn = 1 - Ease.at(since, 0.3, 1.3)
					d:disc(CFrame.new(spot + Vector3.new(0, 0.1, 0)), a.radius * 0.55, NIGHT, 0.55 * burn)
				end
			end
		end,
		cues = { { 0.6, "sound", "kiteDuke.call" }, { "each", "sound", "kiteDuke.bolt" }, { "each", "shake", 0.2 }, { "hit", "flash", 0.15 } },
	},

	["kiteDuke.dive"] = {
		length = 2.6,
		draw = function(d: any, t: number, c: any)
			local a = c.attack
			local at: Vector3 = c.to
			local floor = CFrame.new(at + Vector3.new(0, 0.14, 0))
			local since = t - c.hit
			if since < 0 then
				-- its shadow grows on the floor
				local x = Ease.at(t, 0.5, c.hit)
				if x > 0 then
					d:disc(floor, 1 + (a.radius - 2) * Ease.inQuad(x), NIGHT, 0.55 * x)
					for i = 0, if d.low then 1 else 2 do
						local k = (t * 1.6 + i / 3) % 1
						d:ring(floor, a.radius * (1 - 0.85 * k), 0.24, if i == 1 then PALE else STORM, 0.9 * math.sin(math.pi * k) * x)
					end
					thread(d, at + Vector3.new(0, 50, 0), at, 0.16, 0.8 * x)
				end
				-- the folded kite comes down like a spear
				local fall = Ease.at(since, -0.22, 0)
				if fall > 0 then
					local tip = at + Vector3.new(0, 58 * (1 - fall * fall), 0)
					local point = CFrame.new(tip + Vector3.new(0, 12, 0)) * CFrame.Angles(math.pi, t * 9, 0)
					d:cone(point, 2.1, 12, STORM, 0.95)
					for i = 0, 3 do
						local fin = CFrame.new(tip) * CFrame.Angles(0, t * 9 + i * math.pi / 2, 0)
						local out = (fin * CFrame.new(0, 17, -4.2)).Position
						d:lick(tip, tip:Lerp(out, 0.4), tip:Lerp(out, 0.8) + Vector3.new(0, 1.6, 0), out, 1.6, 0.1, GLOW, DOWN, 0.95, "soft")
					end
					local tail = tip + Vector3.new(0, 48, 0)
					d:lick(tail, tail:Lerp(tip, 0.33), tail:Lerp(tip, 0.66), tip, 0.6, 5, GLOW, LINE, 0.95, "soft")
					Blow.screw(d, CFrame.new(tip + Vector3.new(0, 3, 0)) * CFrame.Angles(math.pi / 2, 0, 0), 24, 4.4, 1.6, t * 16, 1.1, THREAD, 0.9, "hard")
				end
				return
			end
			-- it opens where it lands: ribs of light, silk between them
			local open = Ease.outQuint(Ease.at(since, 0, 0.3))
			local fade = 1 - Ease.at(since, 0.3, 0.95)
			Blow.crater(d, at, since, a.radius * 0.5, 1.6, "storm", c.seed)
			Blow.land(d, at, since, 11, "storm", c.seed)
			local flash = 1 - Ease.at(since, 0.06, 0.45)
			Blow.bolt(d, at + Vector3.new(3, 46, 2), at, 1.5 * flash, BOLT, flash, since, c.seed)
			Blow.teeth(d, floor, 2 + a.radius * 0.7 * open, 14, 9 * fade, 0.8, 2.6 * fade, GLOW, fade, c.seed)
			local ribs = if d.low then 6 else 10
			for i = 1, ribs do
				local arm = floor * CFrame.Angles(0, i / ribs * 2 * math.pi, 0)
				local tip = (arm * CFrame.new(0, 2.6 + 3.4 * fade, -a.radius * 0.94 * open)).Position
				local mid = at + Vector3.new(0, 0.6, 0)
				d:lick(mid, mid:Lerp(tip, 0.3) + Vector3.new(0, 1.4, 0), mid:Lerp(tip, 0.7) + Vector3.new(0, 1.2, 0), tip, 0.7 * fade, 0.3 * fade, THREAD, LINE, fade, "hard")
				local sheet = arm * CFrame.Angles(0, math.pi / ribs, 0) * CFrame.new(0, 1.6 + 1.6 * fade, -a.radius * 0.5 * open) * CFrame.Angles(math.rad(14), 0, 0)
				d:box(sheet, Vector3.new(a.radius * 0.36 * open, 0.1, a.radius * 0.82 * open), if i % 2 == 0 then SILK else NIGHT, 0.62 * fade, "smooth")
			end
			for i = 0, if d.low then 1 else 2 do
				local x = Ease.at(since, i * 0.07, 0.5 + i * 0.12)
				if x > 0 and x < 1 then
					d:ring(floor * CFrame.new(0, 0.1 * i, 0), 1.5 + (a.radius - 1.5) * Ease.outCubic(x), 1.5 * (1 - x) + 0.03, if i == 1 then STORM else PALE, 1 - x)
				end
			end
			d:disc(floor, a.radius * 0.7 * open, DEEP, 0.6 * fade)
			for i = 1, if d.low then 2 else 4 do
				d:sparks(floor * CFrame.Angles(0, i * 1.57, 0) * CFrame.new(0, 0.5, -3), since, { n = 6, seed = c.seed + i, color = PALE, color2 = STORM, speed = 30, spread = 0.6, gravity = 40, size = 0.36, long = 3, life = 0.9 })
			end
			d:light(at + Vector3.new(0, 5, 0), STORM, 40, 2 * (1 - Ease.at(since, 0.05, 0.7)))
		end,
		cues = { { 0.36, "sound", "kiteDuke.release" }, { 1.2, "sound", "kiteDuke.fall" }, { "hit", "sound", "kiteDuke.crash" }, { "hit", "stop", 0.07 }, { "hit", "flash", 0.35 }, { "hit", "shake", 0.7 } },
	},

	["kiteDuke.wall"] = {
		length = 4,
		draw = function(d: any, t: number, c: any)
			local a = c.attack
			local way = aim(c)
			local since = t - c.hit
			if since < 0 then
				-- the storm gathers over his head and runs down into the sword
				local x = Ease.at(t, 0.3, c.hit)
				for i = 0, if d.low then 1 else 3 do
					local k = (t * 0.9 + i * 0.25) % 1
					d:ring(way * CFrame.new(0, 17 - 3 * k, 0) * CFrame.Angles(0, t * 5 + i, 0), 15 * (1 - k) + 1, 0.5 * k + 0.05, if i % 2 == 0 then STORM else PALE, math.sin(math.pi * k) * x, 210)
				end
				if x > 0.4 then
					d:zap(way.Position + Vector3.new(0, 24, 0), c.from.Position, 0.6 * x, PALE, x, math.floor(t * 22), 0.4)
				end
				d:light(c.from.Position, STORM, 20, x)
				return
			end
			local x = math.min(1, since / a.time)
			local open = Ease.outQuint(math.min(1, since / 0.2))
			local fade = 1 - Ease.at(since, a.time - 0.02, a.time + 0.42)
			local hand = way * CFrame.Angles(0, math.rad(a.angle * (x - 0.5)), 0)
			local reach = a.range * open
			local step = if d.low then 3 else 6
			local lastLow, lastHigh = (hand * CFrame.new(0, 1.6, -3)).Position, (hand * CFrame.new(0, 6, -3)).Position
			for k = 1, step do
				local out = reach * k / step
				local high = 7 + 2.4 * math.sin(k * 2.1 + t * 5)
				-- one curtain of the wall
				d:box(hand * CFrame.new(0, high / 2, -out + reach / step / 2) * CFrame.Angles(0, 0, math.rad(-9)), Vector3.new(0.5, high, reach / step), if k % 2 == 0 then DEEP else STORM, 0.42 * fade)
				local lowEnd, highEnd = (hand * CFrame.new(0, 0.5, -out)).Position, (hand * CFrame.new(-1, high, -out)).Position
				d:zap(lastLow, lowEnd, 0.7 * fade + 0.03, PALE, fade, c.seed + k + math.floor(t * 24), 0.6)
				d:zap(lastHigh, highEnd, 0.4 * fade + 0.03, STORM, fade, c.seed + k * 3 + math.floor(t * 20), 0.7)
				if not d.low then
					d:zap(highEnd, lowEnd, 0.34 * fade + 0.03, PALE, 0.9 * fade, c.seed + k * 5 + math.floor(t * 26), 0.5)
				end
				lastLow, lastHigh = lowEnd, highEnd
			end
			-- it drags rain and torn light behind it
			for i, share in { 0.98, 0.72, 0.46 } do
				if i < 3 or not d.low then
					local arc = math.min(a.angle * x, 58 - i * 8)
					d:ring(hand * CFrame.new(0, 0.4 + i * 0.5, 0) * CFrame.Angles(0, -math.rad(arc / 2 + 2), 0), reach * share, 0.8 * fade + 0.02, if i % 2 == 1 then PALE else STORM, 0.8 * fade, arc)
				end
			end
			for i = 1, if d.low then 6 else 18 do
				local lag = 0.05 + 0.6 * Ease.rand(i * 3)
				local drop = (t * 2.4 + Ease.rand(i)) % 1
				local at = hand * CFrame.Angles(0, -lag, 0) * CFrame.new(0, 9 * (1 - drop), -reach * (0.12 + 0.86 * Ease.rand(i * 7)))
				d:box(at, Vector3.new(0.09, 2, 0.09), if i % 3 == 0 then STORM else PALE, (0.9 - lag) * fade)
			end
			d:light((hand * CFrame.new(0, 4, -16)).Position, STORM, 34, 1.3 * fade)
			-- the wall breaks when he stops
			local last = (since - a.time) / 0.55
			if last > 0 and last < 1 then
				local edge = way * CFrame.Angles(0, math.rad(a.angle / 2), 0)
				for i = 1, 4 do
					d:sparks(edge * CFrame.new(0, 3, -a.range * i / 4.4), since - a.time, { n = if d.low then 3 else 6, seed = c.seed + i, color = PALE, color2 = STORM, speed = 22, spread = 0.7, gravity = 30, size = 0.4, long = 3, life = 0.8 })
				end
				d:ring(way * CFrame.new(0, 0.2, 0), 2 + 16 * Ease.outCubic(last), 1 * (1 - last) + 0.02, STORM, 1 - last)
			end
		end,
		cues = { { 0.4, "sound", "kiteDuke.gather" }, { "hit", "sound", "kiteDuke.wall" }, { "hit", "stop", 0.08 }, { "hit", "impact", 0.06 }, { "hit", "flash", 0.35 }, { "hit", "shake", 0.8 }, { 2.4, "shake", 0.4 }, { 3.5, "sound", "kiteDuke.break" }, { 3.5, "shake", 0.6 } },
	},
}
