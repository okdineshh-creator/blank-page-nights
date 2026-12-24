--!strict
-- What Open Door looks like: light leaks out of the belly, then a roaring cone of fire.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Kit = require(ReplicatedStorage.Shared.Kit)
local Ease = Kit.Ease

local WHITE, LIGHT, FIRE = Color3.fromHex("FFF3D0"), Color3.fromHex("FFD27A"), Color3.fromHex("FF7A1A")
local DEEP, SMOKE = Color3.fromHex("A8320A"), Color3.fromHex("4A4056")
local ROAR, FLY = 0.42, 0.38

return {
	["furnaceGuard.attack"] = {
		length = 2.4,
		draw = function(d: any, t: number, c: any)
			local a = c.attack
			local since = t - c.hit
			if since < 0 then
				-- thin rays push out between the door and the frame
				local heat = Ease.at(t, 0.25, c.hit - 0.1)
				local door = c.from
				for i = 1, if d.low then 3 else 7 do
					local turn = door * CFrame.Angles(0, 0, i * 0.9 + math.floor(t * 9) * 0.7)
					local long = (0.8 + 2.4 * heat) * (0.5 + 0.5 * math.abs(math.sin(t * 13 + i * 3)))
					d:beam((turn * CFrame.new(0, 1, 0.2)).Position, (turn * CFrame.new(0, 1 + long, -0.8)).Position, 0.2 * heat, LIGHT, heat * 0.9)
				end
				d:light(door.Position, FIRE, 8 + 10 * heat, 1.6 * heat)
				return
			end
			c.begin = c.begin or (c.root * CFrame.new(0, 2.9, -2.2))
			local mouth: CFrame = c.begin
			local floor = mouth * CFrame.new(0, -2.78, 0)
			local on = if since < ROAR then 1 else 1 - Ease.at(since, ROAR, ROAR + 0.2)
			local reach = a.range * Ease.outQuad(math.min(1, since / 0.16))
			-- the ground under the fire
			local scorch = 1 - Ease.at(since, 0.7, 1.2)
			d:disc(floor, reach, DEEP, 0.4 * scorch, a.angle)
			d:ring(floor * CFrame.new(0, 0.04, 0), reach, 0.5, FIRE, 0.8 * scorch * on, a.angle)
			-- the straight white heart of it
			if on > 0 then
				local flick = 1 + 0.18 * math.sin(t * 60)
				local far = (mouth * CFrame.new(0, -0.6, -reach * 0.62)).Position
				d:path({ mouth.Position, mouth.Position:Lerp(far, 0.5), far }, 1.5 * flick * on * on, 0.2 * on, WHITE, 0.95, 0)
				d:light((mouth * CFrame.new(0, 1, -8)).Position, FIRE, 30, 2.4 * on)
			end
			-- tongues of fire that grow, darken and turn to smoke
			local n = if d.low then 14 else 34
			for i = 1, n do
				local born = (i - 1) / n * ROAR
				local age = (since - born) / FLY
				if age > 0 and age < 1 then
					local r1, r2 = Ease.rand(c.seed + i * 3), Ease.rand(c.seed + i * 5 + 1)
					local lane = mouth * CFrame.Angles(0, math.rad((r1 - 0.5) * a.angle * 0.92), 0)
					local far = a.range * (0.72 + 0.28 * r2) * Ease.outQuad(age)
					local size = 0.8 + 3 * age
					local at = lane * CFrame.new(0, -1.4 * age + 1.8 * age * age + (r2 - 0.5) * 2.4 * age, -far) * CFrame.Angles(0.35 * age, 0, i)
					local tint = if age < 0.35 then LIGHT:Lerp(FIRE, age / 0.35) else FIRE:Lerp(DEEP, (age - 0.35) / 0.65)
					if i % 3 == 0 then
						d:cone(at * CFrame.Angles(-math.pi / 2, 0, 0), size * 0.5, size * 2.6, tint, 0.9 * (1 - age * age))
					else
						d:ball(at, Vector3.new(size * 0.8, size, size * 1.9), tint, 0.85 * (1 - age * age))
					end
				end
			end
			-- what is left: smoke and sparks
			for i = 1, if d.low then 3 else 7 do
				local y = Ease.at(since, 0.3 + i * 0.03, 1.2)
				if y > 0 and y < 1 then
					local lane = floor * CFrame.Angles(0, math.rad((i / 8 - 0.5) * a.angle), 0)
					d:ball((lane * CFrame.new(0, 1.2 + 5 * y, -a.range * (0.3 + 0.09 * i))).Position, 2 + 2.4 * y, SMOKE, 0.42 * (1 - y), "smooth")
				end
			end
			d:sparks(mouth * CFrame.Angles(-math.pi / 2, 0, 0), since, { n = 16, seed = c.seed, color = LIGHT, color2 = FIRE, speed = 42, spread = 0.24, gravity = 12, drag = 1.8, size = 0.26, long = 2.4, life = 0.9 })
		end,
		cues = { { 0.3, "sound", "furnaceGuard.rattle" }, { "hit", "sound", "furnaceGuard.roar" }, { "hit", "flash", 0.16 }, { "hit", "shake", 0.45 }, { 2.06, "sound", "furnaceGuard.shut" } },
	},
}
