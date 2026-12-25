--!strict
-- How each of the ten changes, all of it (see `whole` in Controllers/Forms). A black ball with a white rim shuts over the Kid, draws itself
-- together, and when it bursts the Adult stands in a ring of black fire. That much is the same for all of them. What comes to it before
-- the ball shuts, what flies out of it and what is left on the way back belongs to each one: that is what the table is for.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Kit = require(ReplicatedStorage.Shared.Kit)
local Ten = require(ReplicatedStorage.Shared.Looks.Ten)
local X = require(script.Parent.Tenfx)
local Ease = Kit.Ease
local T = Kit.Change.Times
type D = Kit.Draw
local UP = Vector3.yAxis
local WHITE = Ten.WHITE

-- What a devil adds. m: heart and floor of the place, how tall the Adult is, how tall the Kid is, and a number of its own
export type Place = { heart: Vector3, floor: Vector3, tall: number, kid: number, seed: number }
export type Own = {
	red: boolean, -- whether one of its rings is red. Only for those who have red at all
	come: ((d: D, t: number, c: any, m: Place) -> ())?, -- until the burst (Times.burst)
	burst: ((d: D, out: number, c: any, m: Place) -> ())?, -- seconds since the burst
	fold: ((d: D, t: number, c: any, m: Place) -> ())?, -- the way back, until the ball is gone (Times.pop)
	pop: ((d: D, out: number, c: any, m: Place) -> ())?, -- seconds since then
}

return function(own: Own): { whole: boolean, change: (D, number, any) -> (), back: (D, number, any) -> () }
	local function place(c: any): Place
		return { heart = Kit.Change.heart(c), floor = c.root.Position + UP * 0.14, tall = c.tall, kid = c.kid, seed = c.seed % 50 }
	end
	local ring = if own.red then Ten.RED else WHITE
	local Turn = { whole = true }

	function Turn.change(d: D, t: number, c: any)
		local m = place(c)
		local tall, heart, floor, seed = m.tall, m.heart, m.floor, m.seed
		local out = t - T.burst
		if out < 0 then
			if not d.low then -- its face is lit while it looks at you
				local kid = Kit.Change.kid(math.min(t, T.shut), c).Position + UP * m.kid * 0.7
				d:light(kid + (d.eye.Position - kid).Unit * m.kid * 0.8, WHITE, m.kid * 3.4, 1.3 * Ease.at(t, 0, 0.2) * (1 - Ease.at(t, 0.8, 1)))
			end
			if own.come then
				own.come(d, t, c, m)
			end
			local shut = Ease.at(t, 0.66, 0.96)
			local pull = Ease.at(t, 0.12, 0.4) * (1 - Ease.at(t, T.burst - 0.06, T.burst))
			X.pull(d, if t < T.shut then Kit.Change.kid(t, c).Position + UP * m.kid * 0.5 else heart, t, { n = 26, near = tall * (0.06 + 0.24 * shut), far = tall * 0.95, w = tall * 0.022, speed = 1.7 + 1.4 * t, seed = seed, alpha = pull, red = if own.red then 0.12 else 0 })
			-- the ball shuts over the Kid, holds its breath, and draws itself together
			if shut > 0 then
				local breath = 1 + 0.03 * math.sin((t - T.shut) * 60) * Ease.at(t, T.shut, T.burst) - 0.42 * Ease.inCubic(Ease.at(t, T.burst - 0.11, T.burst))
				local at = Kit.Change.kid(math.min(t, T.shut), c).Position + UP * m.kid * 0.5
				X.orb(d, c, at, tall * 0.29 * Ease.back(shut) * breath, { turn = t * 7, lean = 0.7 + t, glow = 1.2, plain = not own.red })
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
		X.shock(d, floor + UP * 0.05, Ease.at(out, 0.06, 1.5), tall * 0.3, tall * 1.75, tall * 0.03, ring)
		X.shock(d, floor, Ease.at(out, 0, 0.8), tall * 0.4, tall * 2.1, tall * 0.03)
		if own.burst then
			own.burst(d, out, c, m)
		end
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

	function Turn.back(d: D, t: number, c: any)
		local m = place(c)
		local tall, heart, floor, seed = m.tall, m.heart, m.floor, m.seed
		if t < T.pop then
			X.pull(d, heart, t, { n = 24, near = tall * 0.16, far = tall * 0.9, w = tall * 0.022, speed = 2.6, seed = seed, alpha = Ease.at(t, 0, 0.14), red = if own.red then 0.12 else 0 })
			if own.fold then
				own.fold(d, t, c, m)
			end
			local grow, gone = Ease.back(Ease.at(t, 0.22, T.fold - 0.08)), Ease.inCubic(Ease.at(t, T.fold, T.pop))
			X.orb(d, c, heart, tall * 0.33 * grow * (1 - 0.72 * gone), { turn = t * 9, lean = 1 + t, glow = 1, plain = not own.red })
		else
			local out = t - T.pop
			X.star(d, heart, tall * 0.5, out / 0.24, seed, 1)
			X.shock(d, floor, Ease.at(out, 0, 0.42), tall * 0.1, tall * 0.7, tall * 0.02)
			X.shock(d, floor + UP * 0.05, Ease.at(out, 0.04, 0.46), tall * 0.1, tall * 0.5, tall * 0.016, ring)
			if own.pop then
				own.pop(d, out, c, m)
			end
		end
	end

	return Turn
end
