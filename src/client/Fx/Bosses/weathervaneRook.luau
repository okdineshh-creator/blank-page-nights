--!strict
-- What the Weathervane Rook's attacks look like: arrows as long as the lane, a push of wind, a storm he turns like a clock hand,
-- and the wind rose, which lets four winds go at once.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Kit = require(ReplicatedStorage.Shared.Kit)
local Blow = require(script.Parent.Parts.blow)
local Ease = Kit.Ease

local AIR, PALE, DEEP = Color3.fromHex("5FB89C"), Color3.fromHex("9AD0BC"), Color3.fromHex("1F7F74")

local GROW = { 0, 1 }
local WIND, EDGE = { DEEP, AIR }, { PALE, Color3.fromHex("E2F1E8") }
local STONE, DARK = Color3.fromHex("6E6458"), Color3.fromHex("3C3733")
local BOLT = { { Color3.fromHex("7C5CD6") }, { Color3.fromHex("F1EAFF") } }

local function aim(c: any): CFrame
	if not c.begin then
		local from = c.root.Position
		local gap = Vector3.new(c.to.X - from.X, 0, c.to.Z - from.Z)
		c.begin = CFrame.lookAt(from, from + (if gap.Magnitude > 0.1 then gap else c.root.LookVector))
	end
	return c.begin
end

-- an arrow drawn in light: shaft, two barbs lying flat, two standing up
local function arrow(d: any, tip: CFrame, long: number, wide: number, thick: number, alpha: number)
	d:beam(tip.Position, (tip * CFrame.new(0, 0, long)).Position, thick, PALE, alpha)
	for i = 0, if d.low then 1 else 3 do
		local out = CFrame.Angles(0, 0, i * math.pi / 2) * CFrame.new(wide, 0, wide * 1.7)
		d:beam(tip.Position, (tip * out).Position, thick * 1.3, if i % 2 == 0 then PALE else AIR, alpha)
	end
end

-- a compass on the floor: two rings and a mark for each of the eight winds
local function compass(d: any, dial: CFrame, r: number, alpha: number)
	d:ring(dial, r, 0.034 * r, AIR, 0.9 * alpha)
	d:ring(dial, r * 0.82, 0.014 * r, PALE, 0.7 * alpha)
	for i = 1, if d.low then 4 else 8 do
		local mark = dial * CFrame.Angles(0, i * math.pi / 4, 0)
		d:beam((mark * CFrame.new(0, 0, -0.85 * r)).Position, (mark * CFrame.new(0, 0, -0.98 * r)).Position, 0.027 * r, PALE, 0.8 * alpha)
	end
end

return {
	-- one arrow after the other, and each is aimed anew: the needle at his feet shows where the next one will go
	["weathervaneRook.point"] = {
		length = 2,
		draw = function(d: any, t: number, c: any)
			local a, i = c.attack, c.n or 1
			local way = aim(c)
			local since = t - c.hit
			local shown = Ease.at(t, 0.05, 0.3) * (1 - Ease.at(since, 0.02, 0.3))
			if shown > 0 then
				local dial = way * CFrame.new(0, 0.16, 0)
				local left = 1 - Ease.outCubic(Ease.at(t, 0.05, 0.6))
				if i == 1 then
					compass(d, dial, 6 * shown, shown)
				end
				arrow(d, dial * CFrame.Angles(0, left * 19, 0) * CFrame.new(0, 0, -6.8 * shown), 11 * shown, 0.9, 0.24, shown)
			end
			if since > 0 and since < 0.75 then
				local lane = way * CFrame.new(0, 3.4 - 0.5 * i, 0)
				local head = a.range * Ease.outQuad(math.min(1, since / 0.2))
				local fade = 1 - Ease.at(since, 0.22, 0.75)
				arrow(d, lane * CFrame.new(0, 0, -head), math.min(head, 26) * fade, a.radius * 0.8, 0.8 * fade + 0.04, fade)
				-- the arrow drags the air behind it into a screw that tears the floor up
				local nose = lane * CFrame.new(0, 0, -head)
				local long = math.min(head, 44) * (1 - 0.4 * (1 - fade))
				for arm = 0, if d.low then 1 else 2 do
					local spin = arm * 2.094 - since * 16
					Blow.screw(d, nose, long, a.radius * (0.8 + 0.8 * since), 1.25, spin, 3.4 * fade, WIND, fade, "soft")
					Blow.screw(d, nose, long * 0.9, a.radius * (0.7 + 0.7 * since), 1.25, spin + 0.25, 0.8 * fade, EDGE, fade, "hard")
				end
				Blow.lane(d, way.Position, (way * CFrame.new(0, 0, -a.range)).Position, since, a.radius, "wind")
				for k = 0, if d.low then 1 else 3 do
					d:sparks(way * CFrame.new(0, 0.3, -a.range * (0.15 + k * 0.25)), since - 0.04 * k, { n = 5, seed = c.seed + k + i * 7, color = PALE, color2 = AIR, speed = 12, spread = 0.7, gravity = 24, size = 0.26, long = 2, life = 0.55 })
				end
				if i == a.hunt then
					Blow.land(d, (way * CFrame.new(0, 0, -a.range * 0.55)).Position, since, 12, "storm", c.seed)
				end
				d:light((lane * CFrame.new(0, 0, -head)).Position, AIR, 18, 1 * fade)
			end
		end,
		cues = { { "hit", "sound", "weathervaneRook.turn", after = -0.9 }, { "hit", "sound", "weathervaneRook.lock", after = -0.44 }, { "hit", "sound", "weathervaneRook.arrow" }, { "hit", "shake", 0.3 } },
	},

	["weathervaneRook.gust"] = {
		length = 2.1,
		draw = function(d: any, t: number, c: any)
			local a = c.attack
			local way = aim(c)
			local since = t - c.hit
			if since < 0 then
				-- the spear turns into a wheel of air, and the wheel drinks the wind in front of it
				local x = Ease.at(t, 0.2, 0.7)
				local wheel = way * CFrame.new(0, 6.6, -3.2) * CFrame.Angles(math.rad(90), 0, 0)
				for i = 0, if d.low then 1 else 2 do
					local turn = t * 24 + i * 2.094
					Blow.arc(d, wheel * CFrame.new(0, 0.2 * i, 0), 5.8 - 0.7 * i, turn, turn + 2, 2.6 * x, WIND, x, "soft")
					Blow.arc(d, wheel * CFrame.new(0, 0.2 * i, 0), 6 - 0.7 * i, turn + 0.3, turn + 2, 0.6 * x, EDGE, x, "hard")
				end
				for i = 1, if d.low then 5 else 12 do
					local k = (t * 1.8 + Ease.rand(i)) % 1
					local side = (Ease.rand(i * 3) - 0.5) * 22 * (1 - k)
					local at = way * CFrame.new(side, 1 + 5.6 * k + 3 * Ease.rand(i * 5) * (1 - k), -4 - 20 * (1 - k))
					d:box(at, Vector3.new(0.12, 0.12, 2.6 * k + 0.4), PALE, k * x * 0.9)
				end
				d:light(wheel.Position, AIR, 16, 0.8 * x)
				return
			end
			-- everything comes out at once: walls of wind, one after another
			local half = math.rad(a.angle)
			for i = 0, if d.low then 2 else 4 do
				local x = (since - i * 0.085) / 0.5
				if x > 0 and x < 1 then
					local out = 4 + (a.range - 4) * Ease.outQuad(x)
					local fade = (1 - x) ^ 0.7
					local high = way * CFrame.new(0, 1.2 + (i * 1.7) % 4.5, 0)
					Blow.front(d, high, out, half, (3 + out * 0.16) * fade, WIND, fade, "soft")
					Blow.front(d, high * CFrame.new(0, 0.4, 0), out + 0.8, half * 0.92, 1 * fade, EDGE, fade, "hard")
				end
			end
			-- streaks race through it, and everything on the floor goes with it
			for i = 1, if d.low then 6 else 16 do
				local x = (since - 0.24 * Ease.rand(i)) / (0.36 + 0.2 * Ease.rand(i * 5))
				if x > 0 and x < 1 then
					local lane = way * CFrame.Angles(0, (Ease.rand(i * 3) - 0.5) * half * 0.92, 0) * CFrame.new(0, 0.6 + 6 * Ease.rand(i * 7), -4 - a.range * 0.8 * Ease.outQuad(x))
					local bow = 1.6 * (Ease.rand(i * 11) - 0.5)
					d:lick(lane * Vector3.new(0, 0, 9), lane * Vector3.new(bow, bow, 6), lane * Vector3.new(-bow, 0, 3), lane.Position, 0.1, 0.9, EDGE, GROW, 1 - x, "soft")
				end
			end
			if since < 0.4 then
				local out = 4 + (a.range - 4) * Ease.outQuad(since / 0.5)
				for i = -1, 1 do
					d:emit("dust", way * CFrame.Angles(0, i * half / 3, 0) * CFrame.new(0, 0.4, -out), Vector3.new(out * half / 3, 0.4, 2), 1.6, 1.6)
				end
			end
			for i = -1, 1 do
				d:sparks(way * CFrame.Angles(0, math.rad(i * a.angle * 0.32), 0) * CFrame.new(0, 0.4, -9), since, { n = if d.low then 3 else 7, seed = c.seed + i, color = PALE, color2 = AIR, speed = 26, spread = 0.35, up = (way * CFrame.Angles(0, math.rad(i * a.angle * 0.32), 0)).LookVector + Vector3.new(0, 0.5, 0), gravity = 26, size = 0.3, long = 2.4, life = 0.8 })
			end
			d:light((way * CFrame.new(0, 4, -8 - 20 * Ease.at(since, 0, 0.4))).Position, AIR, 26, 1.2 * (1 - Ease.at(since, 0.1, 0.7)))
		end,
		cues = { { "hit", "sound", "weathervaneRook.wheel", after = -0.7 }, { "hit", "sound", "weathervaneRook.gust" }, { "hit", "shake", 0.45 }, { "hit", "stop", 0.06 } },
	},

	["weathervaneRook.spin"] = {
		length = 3.5,
		draw = function(d: any, t: number, c: any)
			local a = c.attack
			local way = aim(c)
			local since = t - c.hit
			local x = math.clamp(since / a.time, 0, 1)
			local over = Ease.at(since, a.time, a.time + 0.4)
			-- a storm stands up around him: narrow at his feet, wide above his head
			local grown = Ease.at(t, 0.2, c.hit) * (1 - over)
			if grown > 0.03 then
				local n = if d.low then 5 else 12
				for i = 1, n do
					local up = i / n
					local bend = CFrame.Angles(math.rad(14) * math.sin(i * 2.4), -t * (12 - 5 * up) + i * 2.1, math.rad(14) * math.cos(i * 1.7))
					local floor = way * CFrame.new(math.sin(t * 5 + i), (8 + 13 * grown) * up ^ 1.2, math.cos(t * 5 + i)) * bend
					Blow.arc(d, floor, (3.4 + 7 * up) * (0.4 + 0.6 * grown), -2.7, 0, (1.4 + 2.4 * up) * grown, WIND, 0.7 * grown, "ink")
					Blow.arc(d, floor, (3.6 + 7 * up) * (0.4 + 0.6 * grown), -1.2, 0.05, 0.4 * grown, EDGE, 0.8 * grown, "hard")
				end
				-- slabs torn out of the floor go round in it
				for i = 1, if d.low then 4 else 9 do
					local up = 0.1 + 0.85 * Ease.rand(i * 5 + c.seed)
					local at = way * CFrame.Angles(0, -t * (6 + 3 * Ease.rand(i)) + i * 1.9, 0) * CFrame.new(0, (6 + 13 * grown) * up * grown, -(4 + 7 * up) * (0.4 + 0.6 * grown))
					d:box(at * CFrame.Angles(t * 5 + i, t * 3, i), Vector3.new(1.7, 0.6, 1.2) * (0.6 + 0.7 * Ease.rand(i * 9)), if i % 2 == 0 then STONE else DARK, grown, "cloth")
				end
				d:emit("dust", way * CFrame.new(0, 0.6, 0), Vector3.new(11, 0.6, 11), 2.4, 1.4 * grown)
			end
			if since < 0 then
				return
			end
			local open = Ease.outQuint(math.min(1, since / 0.18))
			local fade = 1 - over
			local hand = way * CFrame.Angles(0, math.rad(a.angle * (x - 0.5)), 0)
			local reach = a.range * open
			-- the clock hand: a wall of wind from his chest to the edge, higher parts hang behind
			for j = 0, if d.low then 1 else 4 do
				local high, lag = 0.8 + 2 * j, 0.07 * j
				local bend = hand * CFrame.Angles(0, -lag * 0.5, 0)
				d:lick((hand * CFrame.new(0, 1 + j * 0.8, -3)).Position, (hand * CFrame.new(0, high, -reach * 0.35)).Position, (bend * CFrame.new(0, high, -reach * 0.7)).Position, (hand * CFrame.Angles(0, -lag, 0) * CFrame.new(0, high * 0.8, -reach)).Position,
					0.4, (if j == 0 then 1.1 else 4.6 - 0.5 * j) * fade, if j == 0 then EDGE else WIND, GROW, 0.8 * fade, if j == 0 then "hard" elseif j % 2 == 0 then "soft" else "dark")
			end
			-- the air it drags behind it
			local tail = math.rad(math.min(a.angle * x, 95))
			for i = 1, if d.low then 4 else 9 do
				local share = 0.2 + 0.78 * ((i * 0.618) % 1)
				Blow.arc(d, hand * CFrame.new(0, 0.6 + (i % 4) * 1.9, 0), reach * share, tail * (0.6 + 0.4 * ((i * 0.37) % 1)), 0.02, (if i % 3 == 0 then 0.4 + 0.7 * share else 1.6 + 3 * share) * fade, if i % 3 == 0 then EDGE else WIND, 0.8 * fade, if i % 3 == 0 then "hard" elseif i % 3 == 1 then "soft" else "dark")
			end
			for i = 1, if d.low then 1 else 3 do
				d:emit("dust", hand * CFrame.Angles(0, -0.12, 0) * CFrame.new(0, 0.4, -reach * (i / 3 - 0.12)), Vector3.new(4, 0.4, reach * 0.32), 2.2, 1.3 * fade)
			end
			-- lightning runs along it, and strikes the floor at every point of the compass it passes
			if fade > 0.5 then
				Blow.bolt(d, (hand * CFrame.new(0, 5, -3)).Position, (hand * CFrame.new(0, 1.4, -reach)).Position, 0.34, BOLT, fade, t, c.seed)
			end
			for k = 0, 7 do
				local late = since - a.time * (k + 0.5) / 8
				if late >= 0 and late < 0.45 then
					local spot = (way * CFrame.Angles(0, math.rad(a.angle * ((k + 0.5) / 8 - 0.5)), 0) * CFrame.new(0, 0, -a.range * 0.78)).Position
					if late < 0.16 then
						Blow.bolt(d, spot + Vector3.new(3, 34, 0), spot, 0.6, BOLT, 1 - late / 0.2, t, c.seed + k)
					end
					Blow.land(d, spot, late, 11, "storm", c.seed + k)
				end
			end
			-- everything loose on the floor goes with it
			for i = 1, if d.low then 6 else 16 do
				local lag = 0.15 + 0.9 * Ease.rand(i * 3)
				local out = reach * (0.2 + 0.76 * Ease.rand(i + c.seed))
				local at = hand * CFrame.Angles(0, -lag, 0) * CFrame.new(0, 0.5 + 4.5 * Ease.rand(i * 7) + 0.5 * math.sin(t * 7 + i), -out)
				d:box(at * CFrame.Angles(t * 9 + i, t * 7, 0), Vector3.new(1.3, 0.3, 0.8), if i % 3 == 0 then AIR else DEEP, (1.1 - lag) * fade)
			end
			d:light((hand * CFrame.new(0, 3, -10)).Position, AIR, 26, 1 * fade)
			-- he stops, the storm does not: it bursts outward
			local last = (since - a.time) / 0.55
			if last > 0 and last < 1 then
				Blow.swell(d, way, 4 + 24 * Ease.outCubic(last), 5.5, "wind", 1 - last, c.seed)
				Blow.land(d, way.Position, since - a.time, 15, "storm", c.seed)
			end
		end,
		cues = {
			{ "hit", "sound", "weathervaneRook.wind", after = -0.75 }, { "hit", "sound", "weathervaneRook.spin" }, { "hit", "sound", "storm.thunder" }, { "hit", "flash", 0.3 }, { "hit", "stop", 0.08 }, { "hit", "impact", 0.06 }, { "hit", "shake", 0.6 },
			{ "hit", "sound", "storm.zap", after = 0.5 }, { "hit", "sound", "storm.zap", after = 0.9 }, { "hit", "shake", 0.3, after = 0.9 }, { "hit", "sound", "storm.zap", after = 1.3 }, { "hit", "sound", "storm.thunder", after = 1.6 }, { "hit", "shake", 0.7, after = 1.6 },
		},
	},
	-- the wind rose: he stamps the spear into the middle of it, four winds run out, the rose turns, and again
	["weathervaneRook.rose"] = {
		length = 5.2,
		draw = function(d: any, t: number, c: any)
			local a = c.attack
			local waves = a.waves or 1
			local rays = Blow.rays(c)
			local mid = CFrame.new(c.root.Position + Vector3.new(0, 0.45, 0))
			local last = t - c.hit - (waves - 1) * a.gap
			local shown = Ease.back(Ease.at(t, 0.1, 0.5)) * (1 - Ease.at(last, 0.35, 0.8))
			if shown > 0.02 then
				-- the needles lie on the lines that come next, and jump on with every stamp
				local wave = math.clamp(math.floor((t - c.hit) / a.gap) + 2, 1, waves)
				local jump = Ease.back(math.clamp(((t - c.hit) % a.gap) / 0.22, 0, 1))
				local turn = if t < c.hit then 1 - Ease.outCubic(Ease.at(t, 0.2, 0.9)) else (1 - jump) * 0.13
				compass(d, mid * CFrame.Angles(0, t * 0.4, 0), 14 * shown, shown)
				for _, ray in rays do
					if ray.wave == wave then
						arrow(d, CFrame.new(0, 0.45, 0) * ray.at * CFrame.Angles(0, turn * 6, 0) * CFrame.new(0, 0, -15 * shown), 13 * shown, 1.7, 0.42, shown)
					end
				end
			end
			for i, ray in rays do
				local since = t - ray.hit
				if since > 0 and since < 0.8 then
					local head = 5 + (a.range - 5) * Ease.outQuad(math.min(1, since / 0.24))
					local tail = head * Ease.inQuad(Ease.at(since, 0.16, 0.8))
					local fade = 1 - Ease.at(since, 0.3, 0.8)
					-- a wind stands up on its line like a sail and runs to the wall
					for k = 0, if d.low then 1 else 3 do
						local high = 1.2 + 2.1 * k
						local lean = (if k % 2 == 0 then 1 else -1) * (0.6 + 0.5 * k) * math.sin(since * 14 + i + k)
						d:lick((ray.at * CFrame.new(0, high * 0.7, -tail)).Position, (ray.at * CFrame.new(lean, high, -tail - (head - tail) * 0.33)).Position, (ray.at * CFrame.new(-lean, high, -tail - (head - tail) * 0.68)).Position, (ray.at * CFrame.new(0, high * 0.8, -head)).Position,
							0.4, (if k == 0 then 1.2 else 4.4 - 0.5 * k) * fade, if k == 0 then EDGE else WIND, GROW, 0.85 * fade, if k == 0 then "hard" elseif k % 2 == 0 then "soft" else "dark")
					end
					Blow.screw(d, ray.at * CFrame.new(0, 3, -head), math.min(30, head - tail), a.radius * 0.85, 1.2, since * -18 + i, 1 * fade, EDGE, fade, "hard")
					Blow.lane(d, ray.at.Position, (ray.at * CFrame.new(0, 0, -a.range)).Position, since, a.radius, "wind")
					-- slabs of the floor fly up along it
					for k = 1, if d.low then 2 else 5 do
						local late = since - 0.24 * k / 5
						if late > 0 then
							local at = ray.at * CFrame.new(a.radius * 0.7 * (Ease.rand(k + i) * 2 - 1), 16 * late - 30 * late * late, -a.range * (k - 0.3) / 5)
							d:box(at * CFrame.Angles(late * 9 + k, late * 6, i), Vector3.new(1.6, 0.6, 1.2) * (0.7 + 0.6 * Ease.rand(k * 3 + i)) * fade, if k % 2 == 0 then STONE else DARK, 1, "cloth")
						end
					end
				end
			end
			for w = 0, waves - 1 do
				local since = t - c.hit - w * a.gap
				if since > -0.02 and since < 0.5 then
					-- lightning comes down the spear with every stamp
					if since < 0.14 then
						Blow.bolt(d, mid.Position + Vector3.new(2, 40, 1), mid.Position + Vector3.new(0, 9, 0), 0.6, BOLT, 1 - math.max(0, since) / 0.18, t, c.seed + w)
					end
					Blow.land(d, mid.Position, since, 10 + 1.5 * w, "storm", c.seed + w)
					Blow.swell(d, mid, 4 + 26 * since, 2.8, "wind", 1 - since * 2, c.seed + w)
				end
			end
			d:light((mid * CFrame.new(0, 5, 0)).Position, AIR, 28, 0.9 * shown)
		end,
		cues = {
			{ "hit", "sound", "weathervaneRook.turn", after = -1 }, { "hit", "sound", "weathervaneRook.lock", after = -0.44 }, { "each", "sound", "weathervaneRook.arrow" }, { "each", "sound", "storm.zap" }, { "each", "shake", 0.4 },
			{ "last", "sound", "storm.thunder" }, { "last", "stop", 0.08 }, { "last", "impact", 0.06 }, { "last", "shake", 0.8 }, { "last", "flash", 0.2 },
		},
	},
}
