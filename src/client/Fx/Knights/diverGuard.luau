--!strict
-- What Lead Boots looks like: bubbles while he swims up, then two boots of lead, a dent, and a wave that runs out from it.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Kit = require(ReplicatedStorage.Shared.Kit)
local Ease = Kit.Ease

local WATER, FOAM, SPRAY, DEEP = Color3.fromHex("1FA2FF"), Color3.fromHex("E4FAFF"), Color3.fromHex("8FDCFF"), Color3.fromHex("0B4A9E")
local STONE = Color3.fromHex("8A8FA6")

return {
	["diverGuard.attack"] = {
		length = 2.6,
		draw = function(d: any, t: number, c: any)
			local a = c.attack
			local since = t - c.hit
			c.begin = c.begin or c.root
			local floor = c.begin * CFrame.new(0, 0.12, 0)
			if since < 0 then
				-- a trail of bubbles under him; his shadow draws together where he will land
				local rise = Ease.at(t, 0.15, 0.4)
				for i = 1, if d.low then 4 else 11 do
					local age = (t * 1.3 + i * 0.23) % 1
					d:ball((floor * CFrame.new(math.sin(i * 2.4) * 1.4, 0.4 + age * 5 * rise, math.cos(i * 1.7) * 1.4)).Position, 0.24 + 0.3 * age, SPRAY, rise * (1 - age), "glass")
				end
				local near = Ease.at(t, 0.3, c.hit - 0.1)
				d:ring(floor, 6.5 - 4 * near, 0.35 + 0.3 * near, WATER, 0.8 * rise)
				d:disc(floor, 6.5 - 4 * near, DEEP, 0.4 * near, 360)
				return
			end
			local r = a.speed * since
			local left = 1 - Ease.at(r, a.range * 0.62, a.range + 4)
			if left > 0 then
				-- the wave: a deep wall, a bright crest, foam on top
				d:wall(floor, math.max(0.5, r), 2.6 * left, WATER, 0.62 * left, 360, 1)
				d:ring(floor * CFrame.new(0, 2.6 * left, 0), r + 0.2, 0.8 * left, FOAM, left)
				d:ring(floor, math.max(0.1, r - 2.6), 3.4 * left, SPRAY, 0.4 * left)
				local n = if d.low then 6 else 14
				for i = 1, n do
					local lane = floor * CFrame.Angles(0, i / n * 2 * math.pi + 0.3 * math.sin(i * 7), 0) * CFrame.new(0, 0.4, -r)
					d:cone(lane * CFrame.Angles(-0.55, 0, 0), 0.7 * left, (3 + 1.4 * ((i * 5) % 3) / 2) * left, if i % 2 == 0 then SPRAY else WATER, 0.9 * left)
				end
			end
			-- the dent: a ring of tilted slabs and two footprints
			local sink = Ease.outCubic(math.min(1, since / 0.12))
			local heal = 1 - Ease.at(since, 0.9, 1.4)
			if heal > 0 then
				d:disc(floor, 3.4 * sink, DEEP, 0.6 * heal, 360)
				for i = 1, if d.low then 5 else 9 do
					local lane = floor * CFrame.Angles(0, i * 0.698, 0) * CFrame.new(0, 0.2 - 0.6 * (1 - heal), -3.5 * sink)
					d:box(lane * CFrame.Angles(0.6 * sink, 0, 0.1 * (i % 3)), Vector3.new(1.7 + 0.5 * (i % 2), 0.7, 1.2), STONE, heal, "stone")
				end
			end
			local pop = 1 - Ease.at(since, 0.04, 0.45)
			d:ring(floor * CFrame.new(0, 0.3, 0), 2 + 9 * Ease.outCubic(math.min(1, since / 0.3)), 1.5 * pop, FOAM, pop)
			d:sparks(floor, since, { n = 14, seed = c.seed, color = FOAM, color2 = WATER, speed = 30, spread = 0.42, gravity = 44, drag = 0.7, size = 0.55, life = 1, kind = "ball" })
			d:sparks(floor, since, { n = 7, seed = c.seed + 4, color = STONE, speed = 22, spread = 0.6, gravity = 46, size = 0.6, life = 0.9, mat = "stone", kind = "box" })
			d:light((floor * CFrame.new(0, 3, 0)).Position, WATER, 24, 2 * pop)
		end,
		cues = { { 0.2, "sound", "diverGuard.swim" }, { "hit", "stop", 0.04 }, { "hit", "sound", "diverGuard.drop" }, { "hit", "shake", 0.5 }, { "hit", "flash", 0.1 }, { 1.96, "sound", "diverGuard.pull" }, { 2.4, "sound", "diverGuard.pull" } },
	},
}
