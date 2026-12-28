--!strict
-- A captain's seal breaks apart over the body. A smaller enemy sheds only three scraps.
-- The cue track follows the same clock as the drawing. No camera or new hit is requested.
local Kit = require(game:GetService("ReplicatedStorage").Shared.Kit)
local S = require(script.Parent.Shapes)
local Ease = Kit.Ease
local gold = require(game:GetService("ReplicatedStorage").Shared.Theme).Color.gold
local up = Vector3.new(0, 1, 0)

local function broken(d: Kit.Draw, t: number, c: any)
	local at = c.to + up * math.clamp(c.tall * 0.6, 3, 10)
	local x = Ease.at(t, 0.24, 1.32)
	local on = Ease.at(t, 0, 0.16) * (1 - Ease.at(t, 0.57, 1.32))
	local n = if d.low or c.calm then 5 else 9
	local f = S.facing(d, c, at)
	local r = 2.7 + 0.64 * Ease.at(t, 0, 0.24)
	local scatter = if c.calm then 0.19 else 1
	for i = 1, n do
		local a = 2 * math.pi * i / n
		local axis = f.RightVector * math.sin(a) + f.LookVector * math.cos(a)
		local drift = (5 + i % 3) * Ease.outQuad(x) * scatter
		local p = at + axis * (r + drift) + up * ((12 + i % 3) * x - 19 * x * x) * scatter
		local tilt = f.Rotation * CFrame.Angles(0, -a + x * 3 * scatter, x * 5 * scatter)
		d:box(CFrame.new(p) * tilt, Vector3.new(0.35, 0.19, 1.31), gold, on)
		d:box(CFrame.new(p + axis * 0.49) * tilt * CFrame.Angles(0, math.pi / 4, 0), Vector3.new(0.48, 0.22, 0.48), c.color.light, on)
	end
	if t < 0.3 then
		d:ring(f, r - 0.3, 0.13, gold, on)
	else
		local bloom = Ease.at(t, 0.3, 1.07)
		if bloom < 1 then
			d:ring(c.to + up * 0.13, 2 + 13 * Ease.outQuad(bloom), 0.37, gold, 1 - bloom)
		end
	end
end

local function scraps(d: Kit.Draw, t: number, c: any)
	if c.calm then
		return
	end
	local x = Ease.at(t, 0, 0.57)
	local center = c.to + up * (2 + 5 * x - 6 * x * x)
	for i = 1, 3 do
		local f = CFrame.new(center)
			* CFrame.Angles(0, c.seed + i * 2.09, 0)
			* CFrame.new(0, 0, 0.31 + x * 3)
			* CFrame.Angles(x * 6, 0, i + x)
		d:box(f, Vector3.new(0.36, 0.62, 0.055), if i == 2 then c.color.main else S.paper, 1 - x, "smooth")
	end
end
return {
	brokenSeal = { length = 1.32, draw = broken, cues = { { 0.24, "sound", "any.crash" }, { 0.57, "sound", "any.bell.big" } } },
	looseLeaves = { length = 0.57, draw = scraps, cues = { { 0.06, "sound", "any.crumple" } } },
}
