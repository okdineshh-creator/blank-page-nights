--!strict
-- What the Snow Fencer's Long Lunge looks like: one needle of ice goes through everything, then a row of crystals bursts out of its line.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Kit = require(ReplicatedStorage.Shared.Kit)
local Ease = Kit.Ease

local ICE, PALE, DEEP = Color3.fromHex("6FB4CC"), Color3.fromHex("A6D0DE"), Color3.fromHex("3C7FB8")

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
				d:beam((high * CFrame.new(0, 0, -1.5)).Position, (high * CFrame.new(0, -0.5, -reach)).Position, 0.34 * gone * gone + 0.03, PALE, gone)
				d:cone(high * CFrame.new(0, -0.5, -reach) * CFrame.Angles(math.rad(-90), 0, 0), 0.5 * gone, 2.6 * gone, ICE, gone)
				for i = 1, if d.low then 1 else 3 do
					d:ring(high * CFrame.new(0, -0.1 * i, -a.range * (0.12 + 0.24 * i)) * CFrame.Angles(math.rad(90), 0, 0), 0.4 + 2.2 * (1 - gone) * (1.2 - 0.2 * i), 0.16 * gone, if i == 2 then PALE else ICE, 0.8 * gone)
				end
			end
			-- crystals stand up one after another along the line, lean left and right, and break
			local n = if d.low then 6 else 13
			for i = 1, n do
				local f = (i - 0.5) / n
				local mine = since - 0.05 - 0.16 * f
				local side = if i % 2 == 0 then 1 else -1
				local at = lane * CFrame.new(side * (0.35 + 0.5 * Ease.rand(i)), 0, -1.6 - (a.range - 1.6) * f)
				if mine > 0 and mine < 0.62 then
					local tall = (1.5 + 1.7 * Ease.rand(i * 3)) * Ease.back(math.min(1, mine / 0.12))
					local melt = 1 - Ease.at(mine, 0.5, 0.62)
					local lean = CFrame.Angles(math.rad(-20), 0, math.rad(side * -(16 + 16 * Ease.rand(i * 5))))
					d:cone(at * lean, 0.44, tall, ICE, 0.86 * melt)
					if not d.low then
						d:cone(at * CFrame.new(-side * 0.5, 0, 0.5) * CFrame.Angles(0.2, 0, math.rad(side * 22)), 0.26, tall * 0.55, DEEP, 0.9 * melt)
					end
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
