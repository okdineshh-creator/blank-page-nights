--!strict
-- What the Mill Guard's Mill Arms look like: five sails of wind as long as the danger ring sweep round and round him.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Kit = require(ReplicatedStorage.Shared.Kit)
local Blow = require(script.Parent.Parent.Bosses.Parts.blow)
local Ease = Kit.Ease

local AIR, PALE, STORM = Color3.fromHex("8FB4F0"), Color3.fromHex("B4C6D8"), Color3.fromHex("5C74C4")
local SPREAD = { 0.3, 1 }
local SAIL, EDGE = { STORM, AIR }, { PALE, Color3.fromHex("E8F0FA") }
local TURN = 7.4 -- how fast the sails go round

return {
	["millGuard.attack"] = {
		length = 3.4,
		draw = function(d: any, t: number, c: any)
			local a = c.attack
			local since = t - c.hit
			local floor = c.root * CFrame.new(0, 0.12, 0)
			if since < 0 then
				-- the air starts to turn while he lifts the wheel
				local x = Ease.at(t, 0.35, c.hit)
				if x > 0 then
					for i = 0, if d.low then 1 else 3 do
						d:ring(floor * CFrame.new(0, 0.4 * i, 0) * CFrame.Angles(0, -t * (2 + 3 * x) + i * 1.6, 0), a.radius * (0.3 + 0.16 * i) * (0.5 + 0.5 * x), 0.14 * x, if i % 2 == 0 then PALE else AIR, 0.7 * x, 110)
					end
				end
				return
			end
			local open = Ease.outQuint(math.min(1, since / 0.22))
			local fade = 1 - Ease.at(since, a.time - 0.05, a.time + 0.35)
			if fade <= 0 then
				-- the last thump, when the axle hits the floor
				local x = (since - a.time - 0.35) / 0.4
				if x < 1 then
					Blow.land(d, (floor * CFrame.new(0, 0, -2)).Position, x * 0.4, 7, "wind", c.seed)
				end
				return
			end
			local spin = floor * CFrame.Angles(0, -since * TURN, 0)
			local n = if d.low then 3 else 5
			for i = 1, n do
				local arm = spin * CFrame.Angles(0, i / n * 2 * math.pi, 0)
				local reach = a.radius * open
				-- a sail of wind: a thin hard edge in front, long soft streaks behind it
				local near, far = (arm * CFrame.new(0, 2.2, -2)).Position, (arm * CFrame.new(0, 1.2, -reach)).Position
				d:lick(near, near:Lerp(far, 0.33) + arm.RightVector * -0.9, near:Lerp(far, 0.66) + arm.RightVector * -0.9, far, 0.12 * fade, 0.5 * fade, EDGE, SPREAD, fade, "hard")
				Blow.arc(d, arm * CFrame.new(0, 1.2, 0), reach * 0.98, -0.95, 0, 2.2 * fade, SAIL, 0.9 * fade, "soft")
				Blow.arc(d, arm * CFrame.new(0, 1.6, 0), reach * 0.68, -0.8, 0, 2.6 * fade, SAIL, 0.8 * fade, "dark")
				if not d.low then
					Blow.arc(d, arm * CFrame.new(0, 2, 0), reach * 0.4, -0.9, 0, 0.5 * fade, EDGE, 0.9 * fade, "hard")
				end
			end
			d:emit("dust", spin * CFrame.new(0, 0.3, -a.radius * 0.8), Vector3.new(5, 0.4, 5), 1.3, 1.2 * fade)
			d:emit("dust", spin * CFrame.new(0, 0.3, a.radius * 0.8), Vector3.new(5, 0.4, 5), 1.3, 1.2 * fade)
			-- grit and straw carried round
			for i = 1, if d.low then 5 else 12 do
				local turn = since * TURN * (0.7 + 0.5 * Ease.rand(i)) + i * 2.4 + c.seed
				local out = a.radius * (0.35 + 0.62 * Ease.rand(i + c.seed)) * open
				local at = floor * CFrame.Angles(0, -turn, 0) * CFrame.new(0, 0.4 + 2.8 * Ease.rand(i * 3) + 0.4 * math.sin(t * 6 + i), -out)
				d:box(at, Vector3.new(1.1, 0.07, 0.07), if i % 3 == 0 then AIR else PALE, 0.8 * fade)
			end
			d:light((c.root * CFrame.new(0, 3, 0)).Position, AIR, 22, 0.8 * fade)
		end,
		cues = { { 0.4, "sound", "millGuard.lift" }, { "hit", "sound", "millGuard.whirl" }, { "hit", "shake", 0.3 }, { "each", "sound", "millGuard.sweep" }, { 2.95, "sound", "millGuard.thump" }, { 2.95, "shake", 0.35 } },
	},
}
