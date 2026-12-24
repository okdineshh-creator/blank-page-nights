--!strict
-- The little ink creatures that pour in with a wave: out of a puddle, the jump at you, and the splash they leave.
-- c.to is the place on the ground, c.color the magic of the level.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Kit = require(ReplicatedStorage.Shared.Kit)
local S = require(script.Parent.Shapes)

type Draw = S.Draw
type Cast = S.Cast

local Ease = Kit.Ease
local UP = S.UP

-- Ink flies to all sides, and the stain dries up.
local function splash(d: Draw, t: number, c: Cast, size: number)
	if t < 0 then
		return
	end
	local dry = 1 - Ease.inCubic(Ease.at(t, 0.4, 0.85))
	S.blot(d, c.to, 2.3 * size * Ease.outQuint(Ease.at(t, 0, 0.14)) * dry, S.ink, 1, c.seed, 5)
	S.wave(d, CFrame.new(c.to + UP * 0.2), Ease.at(t, 0, 0.3), 0.6, 4.2 * size, 0.7 * size, c.color.light, 1, S.ink)
	d:sparks(c.to + UP * 1.2, t, {
		n = if d.low then 4 else 9, seed = c.seed, color = S.ink, color2 = c.color.main, speed = 20 * size, spread = 0.6, gravity = 62, size = 0.7 * size, long = 1.7, life = 0.5, mat = "smooth",
	})
end

return {
	["blot.come"] = {
		length = 0.6,
		draw = function(d: Draw, t: number, c: Cast)
			local open = Ease.back(Ease.at(t, 0, 0.18)) * (1 - Ease.inCubic(Ease.at(t, 0.3, 0.6)))
			S.blot(d, c.to, 1.9 * open, S.ink, 1, c.seed, 5)
			d:sparks(c.to, t - 0.08, { n = if d.low then 3 else 6, seed = c.seed, color = S.ink, color2 = c.color.main, speed = 15, spread = 0.25, gravity = 50, size = 0.55, long = 1.7, life = 0.45, mat = "smooth" })
		end,
		cues = { { 0, "sound", "ink.cast" } },
	},
	["blot.attack"] = {
		length = 1.5,
		draw = function(d: Draw, t: number, c: Cast)
			splash(d, t - c.hit, c, c.attack.radius / 3)
		end,
		cues = { { "hit", "sound", "ink.splat" } },
	},
	["blot.pop"] = {
		length = 0.85,
		draw = function(d: Draw, t: number, c: Cast)
			splash(d, t, c, 0.9)
		end,
		cues = { { 0, "sound", "ink.splat" } },
	},
}
