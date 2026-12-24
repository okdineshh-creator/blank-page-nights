--!strict
-- What the Snow Fencer's Long Lunge looks like: one needle of ice goes through everything, then a row of crystals bursts out of its line.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Kit = require(ReplicatedStorage.Shared.Kit)
local Blow = require(script.Parent.Parent.Bosses.Parts.blow)
local Ease = Kit.Ease

local ICE, PALE, DEEP = Color3.fromHex("6FB4CC"), Color3.fromHex("A6D0DE"), Color3.fromHex("3C7FB8")
local WHITE = Color3.fromHex("F0F7FF")
local SHARD = { { Color3.fromHex("1F4470"), DEEP, ICE }, { ICE, PALE, WHITE } }
local NEEDLE, AIR, ALONG = { PALE, WHITE }, { DEEP, ICE }, { 0.2, 1 }

local function aim(c: any): CFrame
	if not c.begin then
		local from = c.root.Position
		local gap = Vector3.new(c.to.X - from.X, 0, c.to.Z - from.Z)
		c.begin = CFrame.lookAt(from, from + (if gap.Magnitude > 0.1 then gap else c.root.LookVector)) * CFrame.new(0, 0.1, 0)
	end
	return c.begin
end

return {
	["snowFencer.attack"] = {
		length = 2,
		draw = function(d: any, t: number, c: any)
			local a = c.attack
			local since = t - c.hit
			if since < 0 then
				-- cold gathers at the point, and a hair-thin line of frost runs down the lane
				local x = Ease.at(t, 0.3, c.hit)
				if x > 0 then
					local way = CFrame.lookAt(c.root.Position, Vector3.new(c.to.X, c.root.Position.Y, c.to.Z)) * CFrame.new(0, 0.08, 0)
					d:beam((way * CFrame.new(0, 0, -2)).Position, (way * CFrame.new(0, 0, -2 - (a.range - 2) * x)).Position, 0.07, PALE, 0.9 * x)
					for i = 1, if d.low then 3 else 7 do
						local f = (t * 2.2 + i / 7) % 1
						local turn = i * 2.4
						local out = 1.7 * (1 - f)
						d:box(c.from * CFrame.new(math.cos(turn) * out, math.sin(turn) * out, 0) * CFrame.Angles(t * 6, turn, 0), Vector3.new(0.16, 0.16, 0.04), PALE, f * x)
					end
					d:light(c.from.Position, ICE, 8, 0.5 * x)
				end
				return
			end
			local lane = aim(c)
			local reach = a.range * Ease.outQuint(math.min(1, since / 0.1))
			local gone = math.max(0, 1 - since / 0.34)
			if gone > 0 then
				-- the needle and the rings of air it goes through
				local high = lane * CFrame.new(0, 2.6, 0)
				local a0, b0 = (high * CFrame.new(0, 0, -1.5)).Position, (high * CFrame.new(0, -0.5, -reach - 2)).Position
				d:lick(a0, a0:Lerp(b0, 0.33), a0:Lerp(b0, 0.66), b0, 0.3, 3 * gone, AIR, ALONG, 0.9 * gone, "soft")
				d:lick(a0, a0:Lerp(b0, 0.33), a0:Lerp(b0, 0.66), b0, 0.5 * gone, 0.05, NEEDLE, ALONG, gone, "hard")
				for i = 1, if d.low then 1 else 3 do
					d:ring(high * CFrame.new(0, -0.1 * i, -a.range * (0.12 + 0.24 * i)) * CFrame.Angles(math.rad(90), 0, 0), 0.4 + 2.2 * (1 - gone) * (1.2 - 0.2 * i), 0.16 * gone, if i == 2 then PALE else ICE, 0.8 * gone)
				end
			end
			-- crystals stand up one after another along the line, lean left and right, and break
			Blow.lane(d, lane.Position, (lane * CFrame.new(0, 0, -a.range)).Position, since, a.radius, "ice")
			Blow.land(d, (lane * CFrame.new(0, 0, -a.range + 1)).Position, since, 6, "ice", c.seed)
			local n = if d.low then 4 else 8
			for i = 1, n do
				local f = (i - 0.5) / n
				local mine = since - 0.05 - 0.16 * f
				local side = if i % 2 == 0 then 1 else -1
				local at = lane * CFrame.new(side * (0.35 + 0.5 * Ease.rand(i)), 0, -1.6 - (a.range - 1.6) * f)
				if mine > 0 and mine < 0.62 then
					local up = Ease.back(math.min(1, mine / 0.12)) * (1 - Ease.at(mine, 0.5, 0.62))
					Blow.shards(d, at.Position - Vector3.new(0, 0.2, 0), lane.LookVector + lane.RightVector * side * 0.8, 2.6 + 2 * Ease.rand(i * 3), up, SHARD, 0.96, i, 2)
				elseif mine >= 0.62 and i % 2 == 0 then
					d:sparks(at * CFrame.new(0, 1, 0), mine - 0.62, { n = if d.low then 2 else 4, seed = c.seed + i, color = PALE, color2 = ICE, speed = 9, spread = 0.7, up = Vector3.new(0, 1, 0), gravity = 26, size = 0.2, long = 2.4, life = 0.5 })
				end
			end
			d:beam(lane.Position, (lane * CFrame.new(0, 0, -reach)).Position, 0.16, PALE, math.max(0, 1 - since / 0.95))
			d:light((lane * CFrame.new(0, 2, -a.range / 2)).Position, ICE, 20, math.max(0, 1 - since / 0.4))
		end,
		cues = { { 0.1, "sound", "snowFencer.glint" }, { "hit", "sound", "snowFencer.lunge" }, { "hit", "shake", 0.25 }, { 0.95, "sound", "snowFencer.icicle" } },
	},
}
