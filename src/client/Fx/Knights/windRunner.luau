--!strict
-- What the Wind Runner's Rush looks like: the air winds up around him, then he drills a tunnel through it.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Kit = require(ReplicatedStorage.Shared.Kit)
local Ease = Kit.Ease

local AIR, PALE, STORM = Color3.fromHex("8FB4F0"), Color3.fromHex("B4C6D8"), Color3.fromHex("6A5BC8")
local RUN = 0.42 -- seconds the charge takes

local function aim(c: any): CFrame
	if not c.begin then
		local from = c.root.Position
		local gap = Vector3.new(c.to.X - from.X, 0, c.to.Z - from.Z)
		c.begin = CFrame.lookAt(from, from + (if gap.Magnitude > 0.1 then gap else c.root.LookVector))
	end
	return c.begin
end

return {
	["windRunner.attack"] = {
		length = 1.9,
		draw = function(d: any, t: number, c: any)
			local a = c.attack
			local lane = aim(c) * CFrame.new(0, 1.7, 0)
			local since = t - c.hit
			if since < 0 then
				-- air is pulled in from all sides
				local x = Ease.at(t, 0.1, c.hit)
				for i = 0, if d.low then 1 else 3 do
					local k = (t * 1.5 + i * 0.25) % 1
					local turn = CFrame.Angles(0, t * 7 + i * 1.6, 0)
					d:ring(c.root * CFrame.new(0, 0.2 + 2.6 * k, 0) * turn, 3.4 * (1 - k) + 0.9, 0.16 * x, if i % 2 == 0 then PALE else AIR, math.sin(math.pi * k) * x, 150)
				end
				return
			end
			local f = math.min(1, since / RUN)
			local head = a.range * f
			local fade = 1 - Ease.at(since, RUN, RUN + 0.45)
			-- the cut he leaves in the air
			d:beam(lane.Position, (lane * CFrame.new(0, 0, -head)).Position, 0.34 * fade * fade + 0.02, PALE, fade)
			for i = 1, if d.low then 3 else 6 do
				local turn = i / 6 * 2 * math.pi
				local side = CFrame.new(math.cos(turn) * a.radius * 0.7, math.sin(turn) * 1.3, 0)
				local tail = math.max(0, head - 9 + 5 * Ease.rand(i + c.seed)) * Ease.at(since, 0.1, RUN + 0.4)
				d:beam((lane * side * CFrame.new(0, 0, -tail)).Position, (lane * side * CFrame.new(0, 0, -head)).Position, 0.12 * fade, if i % 2 == 0 then AIR else STORM, 0.85 * fade)
			end
			-- three ribbons twist behind him
			for arm = 0, if d.low then 1 else 2 do
				local points = {}
				for k = 0, 7 do
					local back = k * 1.05
					if back <= head then
						local turn = back * 0.75 - since * 26 + arm * 2.09
						local wide = 0.5 + back * 0.2
						table.insert(points, (lane * CFrame.new(math.cos(turn) * wide, math.sin(turn) * wide, back - head)).Position)
					end
				end
				if #points > 1 then
					d:path(points, 0.42 * fade, 0.03, if arm == 1 then PALE else AIR, 0.9 * fade, 0.1)
				end
			end
			-- he breaks through ring after ring of air
			for i = 0, if d.low then 2 else 4 do
				local at = 0.04 + i * 0.23
				local x = (since - at * RUN) / 0.4
				if x > 0 and x < 1 then
					d:ring(lane * CFrame.new(0, 0, -a.range * at) * CFrame.Angles(math.rad(90), 0, 0), 0.6 + (a.radius - 0.4) * Ease.outCubic(x), 0.42 * (1 - x) + 0.02, if i % 2 == 0 then PALE else AIR, 1 - x)
				end
			end
			-- grit thrown up along the strip
			for i = 0, if d.low then 1 else 3 do
				local at = 0.12 + i * 0.27
				if since > at * RUN then
					d:sparks(lane * CFrame.new(0, -1.5, -a.range * at), since - at * RUN, { n = 5, seed = c.seed + i, color = PALE, color2 = AIR, speed = 10, spread = 0.8, gravity = 22, size = 0.22, long = 2, life = 0.5 })
				end
			end
			-- brakes: the last push of air fans out in front
			local stop = (since - RUN) / 0.4
			if stop > 0 and stop < 1 then
				d:ring(lane * CFrame.new(0, -1.55, -a.range), 1 + 3.6 * Ease.outCubic(stop), 0.7 * (1 - stop) + 0.03, PALE, 1 - stop, 160)
				d:ring(lane * CFrame.new(0, -1.5, -a.range), 0.6 + 2.4 * Ease.outCubic(stop), 0.4 * (1 - stop) + 0.03, AIR, 1 - stop, 120)
			end
			d:light((lane * CFrame.new(0, 0, -head)).Position, AIR, 14, 1 * fade)
		end,
		cues = { { 0.3, "sound", "windRunner.gather" }, { "hit", "sound", "windRunner.rush" }, { "hit", "shake", 0.18 } },
	},
}
