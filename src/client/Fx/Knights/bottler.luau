--!strict
-- What Hot Bottle looks like: a glowing bottle turns over in the air, breaks, and leaves a boiling pool of glass.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Kit = require(ReplicatedStorage.Shared.Kit)
local Blow = require(script.Parent.Parent.Bosses.Parts.blow)
local Ease = Kit.Ease

local GLASS, PINK = Color3.fromHex("E8B9A0"), Color3.fromHex("A03038")
local HOT, LIGHT = Color3.fromHex("E8601F"), Color3.fromHex("FFC469")
local Fire = Kit.Blaze
local FLAME, TRAIL = { HOT, LIGHT }, { 0, 0.9 }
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
				local tail = place(since - 0.13)
				d:lick(tail, tail:Lerp(place(since - 0.08), 0.8), place(since - 0.04), now, 0.1, 1.5, FLAME, TRAIL, 0.9, "soft")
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
				Fire.char(d, spot, r * 0.98, dry, c.seed, true)
				Fire.fire(d, spot + Vector3.new(0, 0.2, 0), t, { on = dry, high = 2.8, wide = r * 1.4, seed = c.seed, tongues = 5, smoke = 0.35, embers = 0.8, body = 0.5 })
				Blow.hoop(d, floor * CFrame.new(0, 0.2, 0), r, 0.5, FLAME, 0.8 * dry, "soft")
				-- fat bubbles swell and burst
				for i = 1, if d.low then 2 else 5 do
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
				Fire.blast(d, spot, since, 7)
				Blow.land(d, spot, since, 7, "fire", c.seed)
				d:sparks(floor * CFrame.new(0, 0.5, 0), since, { n = 14, seed = c.seed, color = GLASS, color2 = PINK, speed = 19, spread = 0.7, gravity = 30, drag = 1.4, size = 0.42, long = 1.8, life = 0.9, mat = "glass", kind = "box" })
				d:sparks(floor * CFrame.new(0, 0.5, 0), since, { n = 10, seed = c.seed + 9, color = LIGHT, color2 = HOT, speed = 13, spread = 0.6, gravity = 26, drag = 1.2, size = 0.5, life = 0.8 })
			end
		end,
		cues = { { 0.83, "sound", "bottler.throw" }, { "hit", "sound", "bottler.smash" }, { "hit", "flash", 0.1 }, { "hit", "shake", 0.25 }, { 1.5, "sound", "bottler.boil" } },
	},
}
