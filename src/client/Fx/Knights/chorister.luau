--!strict
-- What the Chorister's High Note looks like: a tap that ripples, then a line of music that shoots straight ahead.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Kit = require(ReplicatedStorage.Shared.Kit)
local Blow = require(script.Parent.Parent.Bosses.Parts.blow)
local Ease = Kit.Ease

local GOLD, PALE = Color3.fromHex("F5C542"), Color3.fromHex("E6CB84")
local BEAM, CORE = { Color3.fromHex("8A5A12"), GOLD }, { Color3.fromHex("FBEBBE"), PALE }
local HEAD, TAIL = { 0.9, 0.7 }, { 1, 0.4 }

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
			local a0, b0 = along.Position, (along * CFrame.new(0, -1.2, -reach)).Position
			d:lick(a0, a0:Lerp(b0, 0.33), a0:Lerp(b0, 0.66), b0, 1.6 * k, 4.4 * k, BEAM, HEAD, k, "soft")
			d:lick(a0, a0:Lerp(b0, 0.33), a0:Lerp(b0, 0.66), b0, 0.3 * k * k, 1 * k * k, CORE, HEAD, k, "hard")
			local under = Vector3.new(b0.X, c.to.Y, b0.Z)
			Blow.land(d, under, since - 0.08, 7, "bell", c.seed)
			Blow.lane(d, floor, under, since, a.radius, "bell")
			-- three strings of sound that swing against each other
			for line = -1, 1 do
				local from = (along * CFrame.new(line * 0.3, 0, 0)).Position
				local to = (along * CFrame.new(line * a.radius * 0.8, -1.4, -reach)).Position
				local swing = along.UpVector * math.sin(since * 40 + line * 2) * 2.6 * k
				d:lick(from, from:Lerp(to, 0.33) + swing, from:Lerp(to, 0.66) - swing, to, 0.34 * k, 0.5 * k, CORE, TAIL, k, "hard")
			end
			-- rings of sound race along it
			for i = 0, if d.low then 2 else 4 do
				local f = (since * 1.9 - i * 0.13)
				if f > 0 and f < 1 then
					d:ring(along * CFrame.new(0, -1.2 * f, -a.range * f) * CFrame.Angles(math.rad(90), 0, 0), 0.7 + a.radius * f, 0.26 * k, if i % 2 == 0 then PALE else GOLD, k)
				end
			end
			d:ball(along, 2.2 * k * k, PALE, 0.9 * k)
			d:light(along.Position, GOLD, 18, 2 * k)
		end,
		cues = { { 0.34, "sound", "chorister.tap" }, { 0.6, "sound", "chorister.breath" }, { "hit", "sound", "chorister.note" }, { "hit", "shake", 0.15 } },
	},
}
