--!strict
-- What the Mill Guard's Mill Arms look like: five sails of wind as long as the danger ring sweep round and round him.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Kit = require(ReplicatedStorage.Shared.Kit)
local Ease = Kit.Ease

local AIR, PALE, STORM = Color3.fromHex("8FB4F0"), Color3.fromHex("DCEBFF"), Color3.fromHex("5C74C4")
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
					d:ring(floor * CFrame.new(0, 0, -2), 1 + 6 * Ease.outCubic(x), 0.5 * (1 - x) + 0.02, PALE, 1 - x)
				end
				return
			end
			local spin = floor * CFrame.Angles(0, -since * TURN, 0)
			local n = if d.low then 3 else 5
			for i = 1, n do
				local arm = spin * CFrame.Angles(0, i / n * 2 * math.pi, 0)
				local reach = a.radius * open
				-- a sail: bright front edge, two thin bars, a pale sheet of air behind it
				d:beam((arm * CFrame.new(0, 2.2, -2)).Position, (arm * CFrame.new(0, 1.4, -reach)).Position, 0.34 * fade, PALE, fade)
				d:ring(arm * CFrame.new(0, 1.3, 0) * CFrame.Angles(0, 0.36, 0), reach * 0.98, 0.5 * fade, AIR, 0.85 * fade, 40)
				d:ring(arm * CFrame.new(0, 1.5, 0) * CFrame.Angles(0, 0.3, 0), reach * 0.72, reach * 0.42, STORM, 0.26 * fade, 32)
				if not d.low then
					d:ring(arm * CFrame.new(0, 1.7, 0) * CFrame.Angles(0, 0.28, 0), reach * 0.5, 0.18 * fade, PALE, 0.7 * fade, 30)
				end
			end
			-- the edge of the storm, close to the floor
			for i = 0, if d.low then 0 else 1 do
				d:ring(spin * CFrame.Angles(0, i * math.pi, 0), a.radius * open, 0.3 * fade, if i == 0 then PALE else AIR, 0.9 * fade, 130)
			end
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
