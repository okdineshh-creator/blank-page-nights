--!strict
-- Hits any attack can use: "hit" for a normal blow and "bigHit" for a boss or an ultimate.
-- They take their shape and colour from the magic in c.color.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Kit = require(ReplicatedStorage.Shared.Kit)
local S = require(script.Parent.Shapes)
local Impacts = require(script.Parent.Impacts)

local Ease = Kit.Ease

return {
	hit = {
		length = 0.6,
		draw = function(d: S.Draw, t: number, c: S.Cast)
			local size = (c.size or 1) * (if S.heavy(c) then 1.45 else 1)
			if S.heavy(c) then
				local floor = CFrame.new(c.to.X, c.to.Y + 0.16, c.to.Z)
				S.wave(d, floor, Ease.at(t, 0, 0.4), 1.5, 8.5, 1.5, c.color.light, 1, S.ink)
				S.wave(d, floor * CFrame.new(0, 0.05, 0), Ease.at(t, 0.05, 0.5), 1, 5.5, 0.7, S.white, 0.9)
			end
			Impacts.play(d, t, c, S.chest(c.to), size, c.seed, c.lite)
		end,
		cues = { { 0, "sound", "hit" } },
	},
	bigHit = {
		length = 0.8,
		draw = function(d: S.Draw, t: number, c: S.Cast)
			local at = S.chest(c.to)
			local size = (c.size or 1) * 1.9
			S.split(d, c, 0.5 * (1 - Ease.at(t, 0, 0.22)), 0.7 * (1 - Ease.at(t, 0, 0.22)), function(off, color, alpha)
				S.star(d, c, at + off, 7 * Ease.outQuint(Ease.at(t, 0, 0.1)), color, alpha, 0.3, 8, 0.08)
			end)
			S.rush(d, c, at, Ease.at(t, 0, 0.35), 3, 11, 14, c.color.light, 0.9, c.seed)
			Impacts.play(d, t, c, at, size, c.seed)
		end,
		cues = { { 0, "sound", "hit.big" }, { 0, "shake", 0.35 } },
	},
}
