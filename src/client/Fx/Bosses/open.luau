--!strict
-- A boss is out of breath: now every hit counts more. Arrows come down over it and light closes in on its feet, so
-- that nobody has to read anything to know what to do. Shared by all bosses.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Kit = require(ReplicatedStorage.Shared.Kit)
local Ease = Kit.Ease

local GOLD, PALE, DEEP = Color3.fromHex("F2B93B"), Color3.fromHex("FFE7AE"), Color3.fromHex("5E3A08")

-- an arrow head that points down, dark behind and bright in front, so it can be read against sky and stone
local function arrow(d: any, at: CFrame, size: number, alpha: number)
	for side = -1, 1, 2 do
		local arm = at * CFrame.Angles(0, 0, side * math.rad(42)) * CFrame.new(0, size * 0.5, 0)
		d:box(arm * CFrame.new(0, 0, -0.3), Vector3.new(size * 0.44, size * 1.18, 0.2), DEEP, alpha, "smooth")
		d:box(arm, Vector3.new(size * 0.26, size, 0.24), GOLD, alpha)
	end
end

return {
	["boss.open"] = {
		length = function(c: any): number
			return c.time or 2
		end,
		draw = function(d: any, t: number, c: any)
			local long, tall = c.time or 2, c.tall or 11
			local alpha = math.min(1, t / 0.12, (long - t) / 0.2)
			if alpha <= 0 then
				return
			end
			local at = CFrame.new(c.to)
			-- light closes in on its feet, again and again
			for i = 0, 1 do
				local x = (t * 1.5 + i * 0.5) % 1
				d:ring(at * CFrame.new(0, 0.5, 0), 10 - 5.4 * Ease.outQuad(x), 0.5, GOLD, alpha * math.min(1, x * 4) * (1 - x * 0.4))
			end
			-- how much time is left, as an arc that gets shorter
			d:ring(at * CFrame.new(0, 0.52, 0), 10.6, 0.36, PALE, alpha * 0.9, 360 * (1 - t / long))
			local flat = Vector3.new(d.eye.LookVector.X, 0, d.eye.LookVector.Z)
			local face = CFrame.lookAt(c.to, c.to + (if flat.Magnitude > 0.05 then flat.Unit else Vector3.zAxis))
			local dip = 0.9 * math.abs(math.sin(t * 7))
			for i = 0, 1 do
				arrow(d, face * CFrame.new(0, tall + 1.4 + i * 2 + dip, 0), 3.4 - i * 0.7, alpha * (1 - i * 0.3))
			end
			d:light(c.to + Vector3.new(0, tall * 0.6, 0), GOLD, 18, 0.9 * alpha)
		end,
		cues = {}, -- its sound comes from Common/Heard
	},
}
