--!strict
-- What the Snipper's Snip looks like: two white blades close from both sides and cut the air into strips.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Kit = require(ReplicatedStorage.Shared.Kit)
local Ease = Kit.Ease

local WHITE, PAPER, RED = Color3.fromHex("F4E2BA"), Color3.fromHex("E6D6B0"), Color3.fromHex("B03A44")

return {
	["snipper.attack"] = {
		length = 1.7,
		draw = function(d: any, t: number, c: any)
			local a = c.attack
			local half = a.angle / 2
			local at = c.root * CFrame.new(0, 1.6, 0)
			local since = t - c.hit
			-- the blades swing shut during the last tenth of a second
			local shut = Ease.at(since, -0.12, 0.02)
			local fade = 1 - Ease.at(since, 0.05, 0.4)
			if shut > 0 and fade > 0 then
				for side = -1, 1, 2 do
					local arc = half * shut
					local mid = math.rad(side * (half - arc / 2))
					local turn = at * CFrame.Angles(0, mid, 0)
					d:ring(turn, a.range, 1.3 * fade, WHITE, fade, arc)
					d:ring(turn, a.range * 0.74, 0.5 * fade, PAPER, 0.9 * fade, arc * 0.9)
					d:ring(turn * CFrame.new(0, -1.45, 0), a.range * 0.62, a.range * 0.7, PAPER, 0.22 * fade, arc)
				end
			end
			if since < 0 or since > 0.7 then
				return
			end
			-- the cut itself: a thin line that opens in the air
			local x = math.min(1, since / 0.3)
			local tip = c.root * CFrame.new(0, 1.6, -a.range - 1)
			d:beam(at.Position, tip.Position, 0.34 * (1 - x), WHITE, 1 - x)
			for side = -1, 1, 2 do
				d:beam((at * CFrame.new(side * x * 0.7, 0, -1)).Position, (tip * CFrame.new(side * x * 1.6, 0, 0)).Position, 0.12, RED, 1 - Ease.at(since, 0.2, 0.6))
			end
			d:sparks(c.root * CFrame.new(0, 1.4, -a.range * 0.6), since, { n = 14, seed = c.seed, color = PAPER, color2 = RED, speed = 13, spread = 0.8, gravity = 16, drag = 2.4, size = 0.42, long = 1.6, life = 0.7, mat = "smooth" })
			d:light((c.root * CFrame.new(0, 2, -4)).Position, PAPER, 16, 1.8 * (1 - x))
		end,
		cues = { { 0.3, "sound", "snipper.jump" }, { "hit", "sound", "snipper.snip" }, { "hit", "shake", 0.18 } },
	},
}
