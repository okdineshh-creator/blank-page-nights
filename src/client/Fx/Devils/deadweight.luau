--!strict
-- Deadweight changes inside its own hole. Everything near the Kid loses its weight and falls towards it, a black ball with a white rim
-- shuts over it, and when the ball bursts the Adult stands in a ring of black fire. The way back: it falls into the same hole.
-- Nothing of the common change is drawn, this is all of it (see `whole` in Controllers/Forms).
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Kit = require(ReplicatedStorage.Shared.Kit)
local Ten = require(ReplicatedStorage.Shared.Looks.Ten)
local X = require(script.Parent.Parent.Ten.Tenfx)
local Ease = Kit.Ease
local T = Kit.Change.Times
type D = Kit.Draw
local UP = Vector3.yAxis
local WHITE = Ten.WHITE

local Own = { whole = true }

function Own.change(d: D, t: number, c: any)
	local tall: number = c.tall
	local heart, floor = Kit.Change.heart(c), c.root.Position + UP * 0.14
	local out = t - T.burst
	local seed = c.seed % 50
	if out < 0 then
		if not d.low then -- its face is lit while it looks at you
			local kid = Kit.Change.kid(math.min(t, T.shut), c).Position + UP * c.kid * 0.7
			d:light(kid + (d.eye.Position - kid).Unit * c.kid * 0.8, WHITE, c.kid * 3.4, 1.3 * Ease.at(t, 0, 0.2) * (1 - Ease.at(t, 0.8, 1)))
		end
		-- stones come loose from the ground and rise
		X.lift(d, floor, tall * 0.85, t, { n = 26, size = tall * 0.062, high = tall * 0.7, up = Ease.at(t, 0.15, 1.05), seed = seed, to = heart, near = 0.75 })
		local shut = Ease.at(t, 0.66, 0.96)
		local pull = Ease.at(t, 0.12, 0.4) * (1 - Ease.at(t, T.burst - 0.06, T.burst))
		X.pull(d, if t < T.shut then Kit.Change.kid(t, c).Position + UP * c.kid * 0.5 else heart, t, { n = 26, near = tall * (0.06 + 0.24 * shut), far = tall * 0.95, w = tall * 0.022, speed = 1.7 + 1.4 * t, seed = seed, alpha = pull, red = 0.12 })
		-- the hole shuts over the Kid, holds its breath, and draws itself together
		if shut > 0 then
			local breath = 1 + 0.03 * math.sin((t - T.shut) * 60) * Ease.at(t, T.shut, T.burst) - 0.42 * Ease.inCubic(Ease.at(t, T.burst - 0.11, T.burst))
			local at = Kit.Change.kid(math.min(t, T.shut), c).Position + UP * c.kid * 0.5
			X.orb(d, c, at, tall * 0.29 * Ease.back(shut) * breath, { turn = t * 7, lean = 0.7 + t, glow = 1.2 })
			X.shock(d, floor, Ease.at(t, 0.72, 1.2), tall * 0.3, tall * 0.9, tall * 0.012)
		end
		return
	end
	-- it bursts
	local flash = 1 - Ease.at(out, 0, 0.4)
	X.flood(d, floor, tall * (0.6 + 0.9 * Ease.outCubic(Ease.at(out, 0, 0.35))), flash ^ 1.5)
	X.lines(d, c, out, 0.62)
	local halo = Ease.at(out, 0, 0.3)
	if halo < 1 then
		local r = tall * (0.3 + 1.3 * Ease.outCubic(halo))
		d:ball(heart, Vector3.new(r, r, r) * 2, WHITE, 0.24 * (1 - halo), "field")
	end
	-- black fire stands up round it and burns down
	local stand = Ease.outQuint(Ease.at(out, 0, 0.12)) * (1 - 0.94 * Ease.smooth(Ease.at(out, 0.16, 0.86))) * (1 - Ease.at(out, 1.0, 1.3))
	X.fence(d, floor, tall * (0.34 + 0.12 * Ease.outCubic(Ease.at(out, 0, 0.3))), 12, tall * 0.92, tall * 0.21, stand, t, seed)
	X.shock(d, floor + UP * 0.05, Ease.at(out, 0.06, 1.5), tall * 0.3, tall * 1.75, tall * 0.03, Ten.RED)
	X.shock(d, floor, Ease.at(out, 0, 0.8), tall * 0.4, tall * 2.1, tall * 0.03)
	X.rubble(d, heart, out, { n = 26, size = tall * 0.06, speed = tall * 1.15, up = tall * 1.1, seed = seed, life = 1.5, floor = floor.Y })
	-- thin rays go on for a while
	local thin = 1 - Ease.at(out, 0.2, 0.75)
	if thin > 0 then
		Ten.rays(d, heart, tall * 0.4, tall * 0.42, 16, seed, out * 1.6, tall * 0.02, thin)
	end
	-- the light of the burst falls on its front, on the side of whoever looks
	if not d.low then
		local way = X.flat(floor, d.eye.Position)
		d:light(floor + way * tall * 0.7 + UP * tall * 0.5, WHITE, tall * 2, 2.6 * (1 - 0.7 * Ease.at(out, 0.5, 3)) * (1 - Ease.at(out, 3, 4.4)))
	end
	if out < 0.12 then
		d:emit("dust", CFrame.new(floor + UP), Vector3.new(tall, 1, tall), tall * 0.14, 2, Ten.DUST)
	elseif out > 0.5 and out < 1.6 then
		d:emit("mist", CFrame.new(floor + UP * 0.6), Vector3.new(tall * 0.9, 0.6, tall * 0.9), tall * 0.1, 0.6 * (1.6 - out), Ten.DUST)
	end
end

function Own.back(d: D, t: number, c: any)
	local tall: number = c.tall
	local heart, floor = Kit.Change.heart(c), c.root.Position + UP * 0.14
	local seed = c.seed % 50
	local x = Ease.at(t, 0, T.pop)
	if x < 1 then
		X.pull(d, heart, t, { n = 24, near = tall * 0.16, far = tall * 0.9, w = tall * 0.022, speed = 2.6, seed = seed, alpha = Ease.at(t, 0, 0.14), red = 0.12 })
		X.lift(d, floor, tall * 0.7, t, { n = 16, size = tall * 0.05, high = tall * 0.6, up = Ease.at(t, 0, 0.6), seed = seed, to = heart, near = 0.8 })
		local grow, gone = Ease.back(Ease.at(t, 0.22, T.fold - 0.08)), Ease.inCubic(Ease.at(t, T.fold, T.pop))
		X.orb(d, c, heart, tall * 0.33 * grow * (1 - 0.72 * gone), { turn = t * 9, lean = 1 + t, glow = 1 })
	else
		local out = t - T.pop
		X.star(d, heart, tall * 0.5, out / 0.24, seed, 1)
		X.shock(d, floor, Ease.at(out, 0, 0.42), tall * 0.1, tall * 0.7, tall * 0.02)
		X.shock(d, floor + UP * 0.05, Ease.at(out, 0.04, 0.46), tall * 0.1, tall * 0.5, tall * 0.016, Ten.RED)
		X.rubble(d, heart, out, { n = 14, size = tall * 0.04, speed = tall * 0.6, up = tall * 0.4, seed = seed, life = 0.46, floor = floor.Y })
	end
end

return Own
