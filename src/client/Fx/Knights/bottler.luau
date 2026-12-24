--!strict
-- What Hot Bottle looks like: a glowing bottle turns over in the air, breaks, and leaves a boiling pool of glass.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Kit = require(ReplicatedStorage.Shared.Kit)
local Ease = Kit.Ease

local GLASS, PINK, DEEP = Color3.fromHex("FFE0F0"), Color3.fromHex("FF5FA8"), Color3.fromHex("8A1D6B")
local HOT, LIGHT = Color3.fromHex("FF7A1A"), Color3.fromHex("FFD27A")
local FLIGHT = 0.27

return {
	["bottler.attack"] = {
		length = 4.2,
		draw = function(d: any, t: number, c: any)
			local a = c.attack
			local since = t - c.hit
			local spot = c.to
			if since < 0 then
				if since < -FLIGHT then
					return
				end
				local start = (c.root * CFrame.new(-1, 2.6, -2.8)).Position
				local function place(at: number): Vector3
					local x = math.clamp(1 + at / FLIGHT, 0, 1)
					return start:Lerp(spot, x) + Vector3.new(0, 7 * x * (1 - x), 0)
				end
				local now = place(since)
				local spin = CFrame.new(now) * CFrame.Angles(since * 26, 0, since * 7)
				d:ball(spin, Vector3.new(0.92, 0.92, 0.92), GLASS, 0.6, "glass")
				d:ball(spin, Vector3.new(0.68, 0.68, 0.68), LIGHT, 1)
				d:post(spin * CFrame.new(0, 0.62, 0), 0.3, 0.6, GLASS, 0.9, "smooth")
				d:path({ now, place(since - 0.03), place(since - 0.07), place(since - 0.12) }, 0.7, 0.05, HOT, 0.7, 0)
				d:light(now, HOT, 10, 1.4)
				return
			end
			local floor = CFrame.new(spot + Vector3.new(0, 0.1, 0))
			local left = a.time + 0.2 - since
			local grow = Ease.outCubic(math.min(1, since / 0.3))
			local dry = math.clamp(left / 0.5, 0, 1)
			local r = a.radius * grow * (0.5 + 0.5 * dry)

			-- the pool: a hot heart, a pink skin, a dark rim that wobbles
			if dry > 0 then
				d:disc(floor, r, DEEP, 0.85 * dry, 360)
				d:disc(floor * CFrame.new(0, 0.04, 0), r * (0.9 + 0.02 * math.sin(t * 5)), PINK, 0.85 * dry, 360)
				d:disc(floor * CFrame.new(math.sin(t * 1.3) * 0.5, 0.08, math.cos(t * 1.1) * 0.5), r * 0.55, HOT, 0.8 * dry, 360)
				d:ring(floor * CFrame.new(0, 0.1, 0), r, 0.28, LIGHT, 0.9 * dry)
				-- fat bubbles swell and burst
				for i = 1, if d.low then 4 else 9 do
					local beat = t * 1.5 + i * 0.37
					local age = beat % 1
					local seed = c.seed + i * 7 + math.floor(beat)
					local turn, out = Ease.rand(seed) * 6.28, math.sqrt(Ease.rand(seed + 3)) * r * 0.82
					local at = floor * CFrame.new(math.cos(turn) * out, 0, math.sin(turn) * out)
					if age < 0.7 then
						local size = 0.3 + 1.5 * (age / 0.7)
						d:ball((at * CFrame.new(0, size * 0.2, 0)).Position, size, if i % 3 == 0 then LIGHT else PINK, 0.75 * dry, "glass")
					else
						d:ring(at * CFrame.new(0, 0.3, 0), 0.6 + (age - 0.7) * 4, 0.14, GLASS, (1 - age) * 3 * dry)
					end
				end
				-- every bite of the pool sends a wave through it
				local beat = (since % a.gap) / a.gap
				d:ring(floor * CFrame.new(0, 0.14, 0), r * beat, 0.5 * (1 - beat), LIGHT, 0.7 * (1 - beat) * dry)
				d:light((floor * CFrame.new(0, 2, 0)).Position, PINK, a.radius * 2, 0.9 * dry)
			end
			-- the break
			if since < 0.9 then
				local fade = 1 - Ease.at(since, 0.05, 0.4)
				d:ball(floor.Position + Vector3.new(0, 0.6, 0), 1 + 5 * Ease.outCubic(math.min(1, since / 0.14)), LIGHT, 0.7 * (1 - Ease.at(since, 0, 0.16)))
				for i = 0, if d.low then 4 else 9 do
					local lean = floor * CFrame.Angles(0, i * 0.628 + c.seed, 0) * CFrame.Angles(-0.7 - 0.25 * (i % 2), 0, 0)
					d:cone(lean * CFrame.new(0, 0.4 + 2.2 * grow, 0), 0.36 * fade, 2.6 * fade + 0.05, if i % 2 == 0 then PINK else HOT, fade)
				end
				d:sparks(floor * CFrame.new(0, 0.5, 0), since, { n = 14, seed = c.seed, color = GLASS, color2 = PINK, speed = 19, spread = 0.7, gravity = 30, drag = 1.4, size = 0.42, long = 1.8, life = 0.9, mat = "glass", kind = "box" })
				d:sparks(floor * CFrame.new(0, 0.5, 0), since, { n = 10, seed = c.seed + 9, color = LIGHT, color2 = HOT, speed = 13, spread = 0.6, gravity = 26, drag = 1.2, size = 0.5, life = 0.8 })
			end
		end,
		cues = { { 0.83, "sound", "bottler.throw" }, { "hit", "sound", "bottler.smash" }, { "hit", "flash", 0.1 }, { "hit", "shake", 0.25 }, { 1.5, "sound", "bottler.boil" } },
	},
}
