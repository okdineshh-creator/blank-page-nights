--!strict
-- What Box Charge looks like: an iron-bound box scrapes across the floor and bursts open at the end.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Kit = require(ReplicatedStorage.Shared.Kit)
local Blow = require(script.Parent.Parent.Bosses.Parts.blow)
local Ease = Kit.Ease

local CARD, PAPER, GOLD, RED = Color3.fromHex("7A5A40"), Color3.fromHex("C9B68A"), Color3.fromHex("E0A04A"), Color3.fromHex("9A2C3A")
local SCORCH, DUST = Color3.fromHex("2A1D16"), Color3.fromHex("8A7A68")
local SAND = { DUST, SCORCH }
local WIND, ALONG = { DUST, PAPER }, { 0, 0.8 }
local DASH = 0.42

return {
	["boxKnight.attack"] = {
		length = 2.8,
		draw = function(d: any, t: number, c: any)
			local a = c.attack
			local since = t - c.hit
			-- where the parcel stood when the effect began, no matter how far the body has moved since
			c.begin = c.begin or c.root
			local way: Vector3 = c.begin.LookVector
			local start = (c.begin * CFrame.new(0, 0.1, 0)).Position
			local run = Ease.outQuad(math.clamp(since / DASH, 0, 1))
			local front = start + way * a.range * run
			if since < 0 then
				-- dust under the box while it strains
				local x = Ease.at(since, -0.55, 0)
				if x > 0 then
					d:sparks(start - way * 1.5, (t * 2.2) % 0.5, { n = 6, seed = math.floor(t * 4.4), color = PAPER, speed = 8 * x, spread = 0.4, up = -way + Vector3.new(0, 0.5, 0), gravity = 6, drag = 2, size = 0.6, life = 0.5, mat = "smooth", alpha = 0.7 })
				end
				return
			end
			local fade = 1 - Ease.at(since, 0.7, 1.3)
			if fade > 0 then
				-- two glowing scrapes stay on the floor behind him
				local mid = CFrame.lookAt((start + front) / 2, front + way)
				local long = (front - start).Magnitude
				d:box(mid, Vector3.new(a.radius * 1.1, 0.05, long), SCORCH, 0.7 * fade, "smooth")
				d:box(mid * CFrame.new(a.radius * 0.62, 0.02, 0), Vector3.new(0.24, 0.07, long), GOLD, fade)
				d:box(mid * CFrame.new(-a.radius * 0.62, 0.02, 0), Vector3.new(0.24, 0.07, long), GOLD, fade)
			end
			Blow.lane(d, start, start + way * a.range, since, a.radius, "stone")
			-- lines of wind over the box while it runs
			local rush = 1 - Ease.at(since, DASH, DASH + 0.15)
			if rush > 0 then
				for i = 1, if d.low then 4 else 9 do
					local spin = i * 2.4
					local off = CFrame.lookAt(front, front + way) * CFrame.new(math.cos(spin) * 2.6, 2.2 + math.sin(spin) * 2, 0)
					local tail = 5 + 5 * Ease.rand(i * 3.1)
					local b0 = off.Position - way * tail * math.min(1, run * 2)
					d:lick(b0, b0:Lerp(off.Position, 0.33), b0:Lerp(off.Position, 0.66), off.Position, 0.1, 0.7, WIND, ALONG, rush, "soft")
				end
				Blow.front(d, CFrame.lookAt(front, front + way) * CFrame.new(0, 1.6, 3), 5.4, 2, 1.6 * rush, WIND, 0.9 * rush, "soft")
				d:emit("roll", CFrame.new(front), Vector3.new(a.radius * 1.4, 0.4, a.radius), 1.4, 1.2 * rush, SAND)
			end
			-- it stops dead and everything inside flies out
			local stop = since - DASH
			if stop >= 0 and stop < 1.4 then
				local out = Ease.outCubic(math.min(1, stop / 0.4))
				local gone = 1 - Ease.at(stop, 0.1, 0.6)
				local at = CFrame.new(front) * CFrame.new(0, 0.05, 0)
				Blow.land(d, front, stop, 9, "stone", c.seed)
				Blow.crater(d, front, stop, 4, 0.8, "paper", c.seed)
				Blow.hoop(d, at * CFrame.new(0, 0.6, 0), a.radius * (0.6 + 1.1 * out), 1.8 * gone, WIND, gone, "soft")
				d:sparks(front + Vector3.new(0, 3.4, 0), stop, { n = 22, seed = c.seed, color = GOLD, color2 = RED, speed = 24, spread = 0.42, up = Vector3.new(0, 1, 0) + way * 0.6, gravity = 30, drag = 1.6, size = 0.34, life = 1.1, long = 3 })
				d:sparks(front + Vector3.new(0, 2.4, 0), stop, { n = 9, seed = c.seed + 5, color = CARD, color2 = PAPER, speed = 19, spread = 0.6, up = Vector3.new(0, 1, 0) + way, gravity = 34, drag = 1.2, size = 0.6, life = 1, mat = "smooth", kind = "box" })
			end
		end,
		cues = { { 0.6, "sound", "boxKnight.shut" }, { "hit", "sound", "boxKnight.slide" }, { "hit", "shake", 0.2 }, { 1.62, "sound", "boxKnight.burst" }, { 1.62, "shake", 0.3 } },
	},
}
