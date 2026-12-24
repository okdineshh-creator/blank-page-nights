--!strict
-- What Box Charge looks like: a parcel shoots down a strip of tape and bursts open at the end.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Kit = require(ReplicatedStorage.Shared.Kit)
local Ease = Kit.Ease

local CARD, PAPER, GOLD, RED = Color3.fromHex("C98F52"), Color3.fromHex("FFF1D0"), Color3.fromHex("FFD27A"), Color3.fromHex("C8324B")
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
				-- a strip of tape stays on the floor behind him
				local mid = CFrame.lookAt((start + front) / 2, front + way)
				local long = (front - start).Magnitude
				d:box(mid, Vector3.new(a.radius * 1.1, 0.06, long), GOLD, 0.75 * fade, "smooth")
				d:box(mid * CFrame.new(a.radius * 0.62, 0.02, 0), Vector3.new(0.3, 0.06, long), RED, fade, "smooth")
				d:box(mid * CFrame.new(-a.radius * 0.62, 0.02, 0), Vector3.new(0.3, 0.06, long), RED, fade, "smooth")
			end
			-- lines of wind over the box while it runs
			local rush = 1 - Ease.at(since, DASH, DASH + 0.15)
			if rush > 0 then
				for i = 1, if d.low then 4 else 9 do
					local spin = i * 2.4
					local off = CFrame.lookAt(front, front + way) * CFrame.new(math.cos(spin) * 2.6, 2.2 + math.sin(spin) * 2, 0)
					local tail = 5 + 5 * Ease.rand(i * 3.1)
					d:beam(off.Position, off.Position - way * tail * math.min(1, run * 2), 0.16, PAPER, 0.8 * rush)
				end
				d:ring(CFrame.new(front), a.radius * 1.1, 0.8 * rush, PAPER, 0.7 * rush)
			end
			-- it stops dead and everything inside flies out
			local stop = since - DASH
			if stop >= 0 and stop < 1.4 then
				local out = Ease.outCubic(math.min(1, stop / 0.4))
				local gone = 1 - Ease.at(stop, 0.1, 0.6)
				local at = CFrame.new(front) * CFrame.new(0, 0.05, 0)
				d:ring(at, a.radius * (0.6 + 1.1 * out), 1.1 * gone, PAPER, gone)
				d:ring(at, a.radius * (0.4 + 0.7 * out), 2.2 * gone, GOLD, 0.6 * gone)
				d:sparks(front + Vector3.new(0, 3.4, 0), stop, { n = 22, seed = c.seed, color = PAPER, speed = 20, spread = 0.42, up = Vector3.new(0, 1, 0) + way * 0.6, gravity = 30, drag = 1.6, size = 0.62, life = 1.1, mat = "smooth" })
				d:sparks(front + Vector3.new(0, 2.4, 0), stop, { n = 9, seed = c.seed + 5, color = CARD, color2 = RED, speed = 17, spread = 0.6, up = Vector3.new(0, 1, 0) + way, gravity = 34, drag = 1.2, size = 0.6, life = 1, mat = "smooth", kind = "box" })
				for i = 1, if d.low then 4 else 8 do
					local turn = i / 8 * 2 * math.pi + c.seed
					local r = a.radius * (0.4 + 0.9 * out)
					local w = 1.7 * gone * (0.7 + 0.5 * Ease.rand(i))
					d:ball(at * CFrame.new(math.cos(turn) * r, 0.5 + out * 0.8, math.sin(turn) * r), w, PAPER, 0.85 * gone, "smooth")
				end
			end
		end,
		cues = { { 0.6, "sound", "boxKnight.shut" }, { "hit", "sound", "boxKnight.slide" }, { "hit", "shake", 0.2 }, { 1.62, "sound", "boxKnight.burst" }, { 1.62, "shake", 0.3 } },
	},
}
