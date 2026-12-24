--!strict
-- The little ink creatures that pour in with a wave: out of a puddle, the jump at you, and how they burst.
-- They come by the dozen, so all of it is made of few parts, and ink on dark stone shows nothing: what one sees from ten
-- steps away is the colour of the place. c.to is the place on the ground, c.color the magic of the level.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Kit = require(ReplicatedStorage.Shared.Kit)
local S = require(script.Parent.Shapes)

type Draw = S.Draw
type Cast = S.Cast

local Ease = Kit.Ease
local UP = S.UP
local rand = Ease.rand

-- The skin swells and tears, drops fly to all sides, the stain dries up, and the corner of a page that it carried on its
-- back sails away. bite: it burst on purpose, at somebody, with more ink and less light.
local function burst(d: Draw, t: number, c: Cast, size: number, bite: boolean?)
	if t < 0 then
		return
	end
	local main, light = c.color.main, c.color.light
	local at = c.to + UP * 1.2
	local skin = Ease.at(t, 0, 0.13)
	if skin < 1 then
		local wide = (2 + 2.4 * Ease.outQuint(skin)) * size
		d:ball(at, wide, if bite then S.ink else main, 0.7 * (1 - skin * skin), if bite then "smooth" else "neon")
	end
	if not bite or not d.low then
		S.star(d, c, at, 3.6 * size * Ease.outQuint(Ease.at(t, 0, 0.09)), light, 0.95 * (1 - Ease.at(t, 0.08, 0.2)), c.seed, 4, 0.13, if d.low then nil else S.ink)
	end
	S.wave(d, CFrame.new(c.to + UP * 0.2), Ease.at(t, 0, 0.32), 0.8, 4.6 * size, 0.9 * size, light, 1, S.ink)
	S.blot(d, c.to, 2.3 * size * Ease.outQuint(Ease.at(t, 0, 0.14)) * (1 - Ease.inCubic(Ease.at(t, 0.45, 0.9))), S.ink, 1, c.seed, if bite then 6 else 4)
	d:sparks(at, t, {
		n = if d.low then 4 else 8, seed = c.seed, color = main, color2 = if bite then S.ink else light, speed = 19 * size, spread = 0.7, gravity = 58,
		size = 0.62 * size, long = 1.8, life = 0.5, mat = if bite then "smooth" else "neon",
	})
	if not bite and not d.low then
		S.scraps(d, at, t, { n = 1, seed = c.seed, speed = 7, up = 6, size = 0.95, life = 0.95, color = S.paper, fall = 3 })
	end
end

return {
	["blot.come"] = {
		length = 0.75,
		draw = function(d: Draw, t: number, c: Cast)
			local open = Ease.back(Ease.at(t, 0, 0.16)) * (1 - Ease.inCubic(Ease.at(t, 0.36, 0.75)))
			S.blot(d, c.to, 2 * open, S.ink, 1, c.seed, 5)
			-- a glowing edge, so one sees where they come from before they are there
			if open > 0.05 then
				d:ring(CFrame.new(c.to + UP * 0.12), 1.75 * open, 0.2, c.color.light, 0.9 * (1 - Ease.at(t, 0.3, 0.6)))
			end
			S.wave(d, CFrame.new(c.to + UP * 0.2), Ease.at(t, 0.1, 0.4), 0.8, 3.4, 0.55, c.color.light, 0.9, S.ink)
			-- it boils, then the creature shoots up out of it
			for i = 1, if d.low then 1 else 3 do
				local x = Ease.at(t, 0.03 * i, 0.13 + 0.05 * i)
				if x > 0 and x < 1 then
					local a = rand(c.seed + i) * 6.283
					d:ball(c.to + Vector3.new(math.cos(a) * 0.9, 0.1, math.sin(a) * 0.9), 0.9 * Ease.outQuint(x), S.ink, 1, "smooth")
				end
			end
			d:sparks(c.to, t - 0.1, {
				n = if d.low then 3 else 7, seed = c.seed, color = S.ink, color2 = c.color.main, speed = 17, spread = 0.22, gravity = 52, size = 0.55, long = 1.8, life = 0.5, mat = "smooth",
			})
		end,
		cues = { { 0, "sound", "blot.come" }, { 0.16, "sound", "blot.chirp" } },
	},
	["blot.attack"] = {
		length = 1.5,
		draw = function(d: Draw, t: number, c: Cast)
			burst(d, t - c.hit, c, c.attack.radius / 3, true)
		end,
		cues = { { 0.2, "sound", "blot.jump" }, { "hit", "sound", "blot.bite" }, { "hit", "sound", "ink.splat" } },
	},
	["blot.pop"] = {
		length = 0.95,
		draw = function(d: Draw, t: number, c: Cast)
			burst(d, t, c, 0.95)
		end,
		cues = { { 0, "sound", "blot.pop" }, { 0, "sound", "blot.wet" } },
	},
}
