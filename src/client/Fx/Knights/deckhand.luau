--!strict
-- What Hook Swing looks like: the hook drags a curl of sea water round from right to left, and the curl breaks.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Kit = require(ReplicatedStorage.Shared.Kit)
local Blow = require(script.Parent.Parent.Bosses.Parts.blow)
local Sea = require(script.Parent.Parent.Bosses.Parts.sea)
local Ease = Kit.Ease

local WATER, FOAM = Color3.fromHex("2C7EA6"), Color3.fromHex("9CBCC4")

return {
	["deckhand.attack"] = {
		length = 2.2,
		draw = function(d: any, t: number, c: any)
			local a = c.attack
			local since = t - c.hit
			if since < 0 then
				-- water flies off the hook while it goes round
				local spin = Ease.at(t, 0.2, 0.35)
				for i = 1, if d.low then 3 else 7 do
					local age = (t * 3 + i * 0.143) % 1
					local out = (c.from.Position - c.root.Position) * Vector3.new(1, 0, 1)
					d:ball(c.from.Position + out * 0.25 * age - Vector3.new(0, 3 * age * age, 0), 0.34 * (1 - age), if i % 2 == 0 then FOAM else WATER, spin * (1 - age))
				end
				return
			end
			c.begin = c.begin or c.root
			local floor = c.begin * CFrame.new(0, 0.12, 0)
			local x = math.min(1, since / a.time)
			local head = -a.angle / 2 + a.angle * x
			local fade = 1 - Ease.at(since, a.time, a.time + 0.3)
			if fade > 0 then
				-- the curl: steep waves close behind the hook, the first one highest, and foam torn along the edge
				for k = 0, if d.low then 1 else 3 do
					local turn = head - k * 15
					if turn > -a.angle / 2 - 4 then
						local at = floor * CFrame.Angles(0, math.rad(turn), 0) * CFrame.new(0, 0, -a.range * 0.62) * CFrame.Angles(0, math.pi / 2, 0)
						Sea.surf(d, at, a.range * 0.75, (3.6 - 0.7 * k) * fade, k + 1, if k == 0 then 2 else 1)
					end
				end
				local tail = math.rad(math.min(a.angle * x, 80))
				local mid = floor * CFrame.Angles(0, math.rad(head), 0)
				Blow.arc(d, mid * CFrame.new(0, 1.6, 0), a.range * 0.98, tail, 0, 1.7 * fade, Sea.torn, fade, "soft")
				d:emit("spray", mid * CFrame.new(0, 1, -a.range * 0.9), Vector3.new(1.6, 1, 1.6), 0.9, 1.6 * fade)
			end
			-- where the curl has passed it breaks, drop by drop
			local n = if d.low then 3 else 6
			for i = 1, n do
				local at = (i - 0.5) / n
				local s = since - at * a.time - 0.05
				if s > 0 and s < 0.7 then
					local lane = floor * CFrame.Angles(0, math.rad(a.angle * (at - 0.5)), 0)
					local far = a.range * (0.62 + 0.4 * Ease.rand(c.seed + i))
					local y = s / 0.7
					Sea.jet(d, (lane * CFrame.new(0, 0, -far)).Position, s, 0.9, 3.6, i, lane.LookVector * 0.4)
					d:ring(lane * CFrame.new(0, 0.04, -far), 0.4 + 1.5 * Ease.outCubic(y), 0.24 * (1 - y), FOAM, 1 - y)
				end
			end
		end,
		cues = { { 0.24, "sound", "deckhand.whirl" }, { "hit", "sound", "deckhand.splash" }, { "hit", "shake", 0.2 } },
	},
}
