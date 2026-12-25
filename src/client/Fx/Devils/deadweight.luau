--!strict
-- Deadweight changes inside its own hole: everything near the Kid loses its weight and falls towards it, and on the way back it falls
-- into the same hole. The rest is the change of all ten (Fx/Ten/Turn).
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Kit = require(ReplicatedStorage.Shared.Kit)
local Fx = script.Parent.Parent.Ten
local X = require(Fx.Tenfx)
local Turn = require(Fx.Turn)
local Ease = Kit.Ease
type D = Kit.Draw
type Place = Turn.Place

return Turn({
	red = true,
	-- stones come loose from the ground and rise
	come = function(d: D, t: number, _, m: Place)
		X.lift(d, m.floor, m.tall * 0.85, t, { n = 26, size = m.tall * 0.062, high = m.tall * 0.7, up = Ease.at(t, 0.15, 1.05), seed = m.seed, to = m.heart, near = 0.75 })
	end,
	burst = function(d: D, out: number, _, m: Place)
		X.rubble(d, m.heart, out, { n = 26, size = m.tall * 0.06, speed = m.tall * 1.15, up = m.tall * 1.1, seed = m.seed, life = 1.5, floor = m.floor.Y })
	end,
	fold = function(d: D, t: number, _, m: Place)
		X.lift(d, m.floor, m.tall * 0.7, t, { n = 16, size = m.tall * 0.05, high = m.tall * 0.6, up = Ease.at(t, 0, 0.6), seed = m.seed, to = m.heart, near = 0.8 })
	end,
	pop = function(d: D, out: number, _, m: Place)
		X.rubble(d, m.heart, out, { n = 14, size = m.tall * 0.04, speed = m.tall * 0.6, up = m.tall * 0.4, seed = m.seed, life = 0.46, floor = m.floor.Y })
	end,
})
