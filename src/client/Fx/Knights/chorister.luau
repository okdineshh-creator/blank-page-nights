--!strict
-- What the Chorister's High Note looks like: a tap that ripples, then a line of music that shoots straight ahead.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Kit = require(ReplicatedStorage.Shared.Kit)
local Ease = Kit.Ease

local GOLD, PALE = Color3.fromHex("F5C542"), Color3.fromHex("E6CB84")

return {
	["chorister.attack"] = {
		length = 2.2,
		draw = function(d: any, t: number, c: any)
			local a = c.attack
			local floor = Vector3.new(c.from.X, c.to.Y, c.from.Z)
			local gap = Vector3.new(c.to.X - c.from.X, 0, c.to.Z - c.from.Z)
			local along = CFrame.lookAt(c.from.Position, c.from.Position + (if gap.Magnitude > 0.1 then gap else c.root.LookVector))
			-- the fork taps the floor
			local tap = t - 0.34
			if tap >= 0 and tap < 0.5 then
				for i = 0, 1 do
					d:ring(CFrame.new(floor + Vector3.new(0, 0.12, 0)), (tap - i * 0.08) * 11, 0.22 * (1 - tap * 2), GOLD, 1 - tap * 2)
				end
			end
			local since = t - c.hit
			if since < 0 then
				-- the fork hums louder and louder
				local x = Ease.at(t, 0.5, c.hit)
				if x > 0 then
					for i = 0, 1 do
						local k = (t * 3 + i * 0.5) % 1
						d:ring(along * CFrame.Angles(math.rad(90), 0, 0), 2.6 * (1 - k) + 0.2, 0.09, if i == 0 then PALE else GOLD, k * x)
					end
					d:ball(along, 0.9 * x, PALE, 0.6 * x)
				end
				return
			end
			if since > 0.85 then
				return
			end
			local k = 1 - since / 0.85
			local reach = a.range * Ease.outQuad(math.min(1, since / 0.16))
			d:beam(along.Position, (along * CFrame.new(0, -1.2, -reach)).Position, 0.9 * k * k + 0.05, PALE, k)
			-- three lines of music that wave like strings
			local n = if d.low then 6 else 9
			for line = -1, 1 do
				local last: Vector3? = nil
				for i = 0, n do
					local f = i / n
					local swing = math.sin(f * 9 - since * 34 + line) * 0.9 * k * math.sin(f * math.pi)
					local p = (along * CFrame.new(line * 1.1 * math.min(1, f * 4), swing - 1.2 * f, -reach * f)).Position
					if last then
						d:beam(last, p, 0.16 * k + 0.03, GOLD, k)
					end
					last = p
				end
			end
			-- rings of sound race along it
			for i = 0, if d.low then 2 else 4 do
				local f = (since * 1.9 - i * 0.13)
				if f > 0 and f < 1 then
					d:ring(along * CFrame.new(0, -1.2 * f, -a.range * f) * CFrame.Angles(math.rad(90), 0, 0), 0.7 + a.radius * f, 0.26 * k, if i % 2 == 0 then PALE else GOLD, k)
				end
			end
			for i = 1, if d.low then 2 else 5 do
				local f = math.min(1, since * 2.2 + Ease.rand(c.seed + i) * 0.3)
				local at = along * CFrame.new((Ease.rand(c.seed + i * 3) - 0.5) * 3, 0.4 + Ease.rand(i) * 1.4, -reach * f) * CFrame.Angles(0, 0, math.sin(since * 14 + i) * 0.4)
				d:ball(at, Vector3.new(0.55, 0.42, 0.42), GOLD, k)
				d:box(at * CFrame.new(0.22, 0.55, 0), Vector3.new(0.09, 1.1, 0.09), GOLD, k)
			end
			d:ball(along, 2.2 * k * k, PALE, 0.9 * k)
			d:light(along.Position, GOLD, 18, 2 * k)
		end,
		cues = { { 0.34, "sound", "chorister.tap" }, { 0.6, "sound", "chorister.breath" }, { "hit", "sound", "chorister.note" }, { "hit", "shake", 0.15 } },
	},
}
