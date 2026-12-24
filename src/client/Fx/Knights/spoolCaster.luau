--!strict
-- What the Spool Caster's Live Wire looks like: lightning winds itself round her, then leaves as one straight hot wire.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Kit = require(ReplicatedStorage.Shared.Kit)
local Blow = require(script.Parent.Parent.Bosses.Parts.blow)
local Ease = Kit.Ease

local VIOLET, PALE, WHITE = Color3.fromHex("9B6BFF"), Color3.fromHex("B4A6CE"), Color3.fromHex("CFC4E4")
local BOLT = { { Color3.fromHex("3A1E8A"), VIOLET, Color3.fromHex("3A1E8A") }, { Color3.fromHex("F1EAFF"), PALE, Color3.fromHex("F1EAFF") } }

local function aim(c: any): CFrame
	if not c.begin then
		local from = c.from.Position
		local gap = Vector3.new(c.to.X - from.X, 0, c.to.Z - from.Z)
		c.begin = CFrame.lookAt(from, from + (if gap.Magnitude > 0.1 then gap else c.root.LookVector))
	end
	return c.begin
end

return {
	["spoolCaster.attack"] = {
		length = 2,
		draw = function(d: any, t: number, c: any)
			local a = c.attack
			local since = t - c.hit
			local beat = math.floor(t * 20)
			if since < 0 then
				-- bolts run down from the kite and wind themselves round her
				local x = Ease.at(t, 0.12, c.hit)
				if x > 0 then
					Blow.bolt(d, (c.bone("Kite") * CFrame.new(0, 0.25, 0)).Position, c.from.Position, 0.08 + 0.12 * x, BOLT, x, t, c.seed)
					local waist = c.root * CFrame.new(0, 3.1, 0)
					for i = 0, if d.low then 1 else 3 do
						local y = math.sin(t * 5 + i * 1.6) * 0.7
						d:ring(waist * CFrame.new(0, y, 0) * CFrame.Angles(math.rad(10 * math.sin(i * 2)), -t * 16 + i * 1.6, 0), 1.5 + 0.7 * (1 - x) + i * 0.12, 0.08 + 0.07 * x, if i % 2 == 0 then PALE else VIOLET, 0.9 * x, 190)
					end
					d:ball(c.from.Position, 0.9 * x * x + 0.01, PALE, 0.7 * x)
				end
				return
			end
			local lane = aim(c)
			local reach = a.range * Ease.outQuad(math.min(1, since / 0.08))
			local tip = lane * CFrame.new(0, -1.4, -reach)
			local gone = math.max(0, 1 - since / 0.6)
			if gone > 0 then
				-- the wire itself, white inside, violet outside
				Blow.bolt(d, lane.Position, tip.Position, 0.42 * gone, BOLT, gone, t, c.seed)
				if not d.low then
					Blow.bolt(d, lane.Position, tip.Position, 0.16 * gone, BOLT, gone, t, c.seed + 9)
				end
				-- short forks that reach for the edges of the strip
				local n = if d.low then 3 else 5
				for i = 1, n do
					local at = lane * CFrame.new(0, -1.4 * i / n, -reach * (i - 0.5) / n)
					local side = if i % 2 == 0 then 1 else -1
					d:zap(at.Position, (at * CFrame.new(side * a.radius * (0.7 + 0.5 * Ease.rand(beat + i)), -1.2 + 2 * Ease.rand(i + beat * 2), -1.6)).Position, 0.12 * gone + 0.02, PALE, gone, beat + i * 7, 0.3)
				end
				-- knots of light run along it
				for i = 0, if d.low then 1 else 3 do
					local f = (since * 2.4 - i * 0.16)
					if f > 0 and f < 1 then
						d:ring(lane * CFrame.new(0, -1.4 * f, -a.range * f) * CFrame.Angles(math.rad(90), 0, 0), 0.5 + a.radius * 0.8 * f, 0.22 * gone, if i % 2 == 0 then PALE else VIOLET, gone)
					end
				end
			end
			-- where it leaves the needle and where it ends
			local x = math.min(1, since / 0.35)
			d:ring(lane * CFrame.Angles(math.rad(90), 0, 0), 0.6 + 2.4 * Ease.outCubic(x), 0.4 * (1 - x) + 0.02, PALE, 1 - x)
			local floor0 = Vector3.new(lane.X, c.to.Y, lane.Z)
			Blow.land(d, Vector3.new(tip.X, c.to.Y, tip.Z), since, 6, "storm", c.seed)
			Blow.lane(d, floor0, Vector3.new(tip.X, c.to.Y, tip.Z), since, a.radius, "storm")
			d:sparks(tip, since, { n = 9, seed = c.seed, color = WHITE, color2 = VIOLET, speed = 17, spread = 0.9, gravity = 30, size = 0.26, long = 2.6, life = 0.5 })
			-- scorched line on the floor that cools down
			local burn = 1 - Ease.at(since, 0.3, 1)
			if burn > 0 and not c.calm then
				local floor = c.to.Y + 0.1
				local from, to = lane.Position, tip.Position
				d:zap(Vector3.new(from.X, floor, from.Z), Vector3.new(to.X, floor, to.Z), 0.16, VIOLET, 0.7 * burn, c.seed, 0.03)
			end
			d:light(lane.Position, VIOLET, 20, 2 * gone)
			d:light(tip.Position, VIOLET, 18, 1.6 * gone)
		end,
		cues = { { 0.16, "sound", "spoolCaster.wind" }, { "hit", "sound", "spoolCaster.wire" }, { "hit", "flash", 0.12 }, { "hit", "shake", 0.2 } },
	},
}
