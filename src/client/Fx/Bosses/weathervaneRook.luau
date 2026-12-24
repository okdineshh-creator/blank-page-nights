--!strict
-- What the Weathervane Rook's attacks look like: a compass of wind that picks the way, an arrow as long as the lane, and a storm he turns like a clock hand.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Kit = require(ReplicatedStorage.Shared.Kit)
local Blow = require(script.Parent.Parts.blow)
local Ease = Kit.Ease

local AIR, PALE, DEEP = Color3.fromHex("5FB89C"), Color3.fromHex("9AD0BC"), Color3.fromHex("1F7F74")

local GROW = { 0, 1 }
local WIND, EDGE = { DEEP, AIR }, { PALE, Color3.fromHex("E2F1E8") }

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

return {
	["weathervaneRook.point"] = {
		length = 2.5,
		draw = function(d: any, t: number, c: any)
			local a = c.attack
			local way = aim(c)
			-- the compass at his feet: the needle spins, then snaps to the lane
			local shown = Ease.at(t, 0.05, 0.3) * (1 - Ease.at(t, c.hit + a.gap, c.hit + a.gap + 0.3))
			if shown > 0 then
				local dial = way * CFrame.new(0, 0.16, 0)
				local left = 1 - Ease.outCubic(Ease.at(t, 0.05, 0.6))
				d:ring(dial, 6 * shown, 0.2, AIR, 0.9 * shown)
				d:ring(dial, 4.9 * shown, 0.08, PALE, 0.7 * shown)
				for i = 1, if d.low then 4 else 8 do
					local mark = dial * CFrame.Angles(0, i * math.pi / 4, 0)
					d:beam((mark * CFrame.new(0, 0, -5.1 * shown)).Position, (mark * CFrame.new(0, 0, -5.9 * shown)).Position, 0.16, PALE, 0.8 * shown)
				end
				arrow(d, dial * CFrame.Angles(0, left * 19, 0) * CFrame.new(0, 0, -6.8 * shown), 11 * shown, 0.9, 0.24, shown)
			end
			for i = 0, a.count - 1 do
				local since = t - c.hit - i * a.gap
				if since > 0 and since < 0.75 then
					local lane = way * CFrame.new(0, 3.2 - 0.6 * i, 0)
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
					d:light((lane * CFrame.new(0, 0, -head)).Position, AIR, 18, 1 * fade)
				end
			end
		end,
		cues = { { 0.1, "sound", "weathervaneRook.turn" }, { 0.56, "sound", "weathervaneRook.lock" }, { "each", "sound", "weathervaneRook.arrow" }, { "each", "shake", 0.28 }, { "hit", "stop", 0.05 } },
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
		cues = { { 0.3, "sound", "weathervaneRook.wheel" }, { "hit", "sound", "weathervaneRook.gust" }, { "hit", "shake", 0.45 }, { "hit", "stop", 0.06 } },
	},

	["weathervaneRook.spin"] = {
		length = 3.5,
		draw = function(d: any, t: number, c: any)
			local a = c.attack
			local way = aim(c)
			local since = t - c.hit
			if since < 0 then
				-- the wind winds up the wrong way round and grows
				local x = Ease.at(t, 0.2, c.hit)
				for i = 0, if d.low then 1 else 4 do
					d:ring(way * CFrame.new(0, 0.2 + 1.7 * i, 0) * CFrame.Angles(0, -t * (3 + 5 * x) + i * 1.3, 0), (3.4 + 0.5 * i) * (0.6 + 0.4 * x), 0.26 * x + 0.02, if i % 2 == 0 then PALE else AIR, 0.9 * x, 150)
				end
				return
			end
			local x = math.min(1, since / a.time)
			local open = Ease.outQuint(math.min(1, since / 0.18))
			local fade = 1 - Ease.at(since, a.time - 0.02, a.time + 0.4)
			local hand = way * CFrame.Angles(0, math.rad(a.angle * (x - 0.5)), 0)
			local reach = a.range * open
			-- the clock hand: a spear of air from his chest to the edge
			arrow(d, hand * CFrame.new(0, 2.2, -reach), reach - 3, a.radius * 0.7, 0.75 * fade + 0.03, fade)
			d:beam((hand * CFrame.new(0, 5.5, -3)).Position, (hand * CFrame.new(0, 0.6, -reach)).Position, 0.3 * fade, AIR, fade)
			-- the air it drags behind it: long streaks low and high, dark ones for the body, bright ones for the edge
			local tail = math.rad(math.min(a.angle * x, 80))
			for i = 1, if d.low then 4 else 9 do
				local share = 0.2 + 0.78 * ((i * 0.618) % 1)
				local high = 0.6 + (i % 4) * 1.5
				Blow.arc(d, hand * CFrame.new(0, high, 0), reach * share, tail * (0.6 + 0.4 * ((i * 0.37) % 1)), 0.02, (1.2 + 2.6 * share) * fade, if i % 3 == 0 then EDGE else WIND, 0.9 * fade, if i % 3 == 0 then "hard" elseif i % 3 == 1 then "soft" else "dark")
			end
			for i = 1, if d.low then 1 else 3 do
				d:emit("dust", hand * CFrame.Angles(0, -0.12, 0) * CFrame.new(0, 0.4, -reach * (i / 3 - 0.12)), Vector3.new(4, 0.4, reach * 0.32), 1.8, 1.3 * fade)
			end
			Blow.screw(d, hand * CFrame.new(0, 2.6, -2), reach - 3, 2.6, 3, t * 20, 1.2 * fade, EDGE, 0.8 * fade, "soft")
			-- everything loose on the floor goes with it
			for i = 1, if d.low then 6 else 16 do
				local lag = 0.15 + 0.9 * Ease.rand(i * 3)
				local out = reach * (0.2 + 0.76 * Ease.rand(i + c.seed))
				local at = hand * CFrame.Angles(0, -lag, 0) * CFrame.new(0, 0.5 + 4.5 * Ease.rand(i * 7) + 0.5 * math.sin(t * 7 + i), -out)
				d:box(at, Vector3.new(2.4, 0.1, 0.1), if i % 3 == 0 then AIR else PALE, (1.1 - lag) * fade)
			end
			d:light((hand * CFrame.new(0, 3, -10)).Position, AIR, 26, 1 * fade)
			-- he stops, the wind does not: one last ring
			local last = (since - a.time) / 0.5
			if last > 0 and last < 1 then
				Blow.swell(d, way, 3 + 16 * Ease.outCubic(last), 3.4, "wind", 1 - last, c.seed)
				Blow.land(d, way.Position, since - a.time, 8, "wind", c.seed)
			end
		end,
		cues = { { 0.35, "sound", "weathervaneRook.wind" }, { "hit", "sound", "weathervaneRook.spin" }, { "hit", "flash", 0.3 }, { "hit", "stop", 0.08 }, { "hit", "impact", 0.06 }, { "hit", "shake", 0.6 }, { 1.9, "shake", 0.3 }, { 2.7, "shake", 0.45 } },
	},
}
