--!strict
-- What the Wind Runner's Rush looks like: the air winds up around him, then he drills a tunnel through it.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Kit = require(ReplicatedStorage.Shared.Kit)
local Blow = require(script.Parent.Parent.Bosses.Parts.blow)
local Ease = Kit.Ease

local AIR, PALE, STORM = Color3.fromHex("8FB4F0"), Color3.fromHex("B4C6D8"), Color3.fromHex("6A5BC8")
local WIND, EDGE, ALONG = { STORM, AIR }, { PALE, Color3.fromHex("E8F0FA") }, { 0, 1 }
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
			local tip = (lane * CFrame.new(0, 0, -head)).Position
			local back = (lane * CFrame.new(0, 0, -math.max(0, head - 14) * Ease.at(since, 0, RUN + 0.4))).Position
			d:lick(back, back:Lerp(tip, 0.33), back:Lerp(tip, 0.66), tip, 0.3 * fade, 4 * fade, WIND, ALONG, 0.9 * fade, "soft")
			d:lick(back, back:Lerp(tip, 0.33), back:Lerp(tip, 0.66), tip, 0.04, 0.6 * fade, EDGE, ALONG, fade, "hard")
			-- ribbons twist round it like a drill
			for arm = 0, if d.low then 0 else 1 do
				Blow.screw(d, lane * CFrame.new(0, 0, -head), math.min(head, 11), 2.4, 1.2, since * -26 + arm * math.pi, 0.9 * fade, if arm == 1 then EDGE else WIND, 0.9 * fade, if arm == 1 then "hard" else "soft")
			end
			local ground = lane * CFrame.new(0, -1.6, 0)
			Blow.lane(d, ground.Position, (ground * CFrame.new(0, 0, -a.range)).Position, since, a.radius, "wind")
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
				Blow.land(d, (ground * CFrame.new(0, 0, -a.range)).Position, since - RUN, 6, "wind", c.seed)
				Blow.front(d, ground * CFrame.new(0, 0.8, 4 - a.range), 4 + 5 * Ease.outCubic(stop), 2.2, 1.8 * (1 - stop), EDGE, 1 - stop, "soft")
			end
			d:light((lane * CFrame.new(0, 0, -head)).Position, AIR, 14, 1 * fade)
		end,
		cues = { { 0.3, "sound", "windRunner.gather" }, { "hit", "sound", "windRunner.rush" }, { "hit", "shake", 0.18 } },
	},
}
