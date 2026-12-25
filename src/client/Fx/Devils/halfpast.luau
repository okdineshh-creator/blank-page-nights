--!strict
-- Halfpast changes in a second that is over before it began: splinters and wheels run backwards into the ball, and what flies out of it
-- slows down and hangs in the air. The rest is the change of all ten (Fx/Ten/Turn).
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Kit = require(ReplicatedStorage.Shared.Kit)
local Half = require(ReplicatedStorage.Shared.Looks.Ten.Halfpast)
local Fx = script.Parent.Parent.Ten
local X = require(Fx.Tenfx)
local Turn = require(Fx.Turn)
local Ease = Kit.Ease
type D = Kit.Draw
type Place = Turn.Place
local TAU = 2 * math.pi

-- what floats round it comes in, faster and faster. x: 0 far away, 1 there
local function gather(d: D, t: number, x: number, m: Place, alpha: number)
	local tall = m.tall
	local far = tall * (0.12 + 0.66 * (1 - Ease.inQuad(x)))
	Half.bits(d, CFrame.new(m.floor) * CFrame.Angles(0, -5 * x * x, 0), -t, { n = 26, near = far * 0.55, far = far, low = tall * 0.1, high = tall * (0.75 - 0.25 * x), size = tall * 0.03, seed = m.seed }, alpha)
	for i = 1, if d.low then 2 else 4 do
		local a = i / 4 * TAU - 6 * x * x
		local at = m.floor + Vector3.new(math.cos(a) * far * 0.9, tall * (0.2 + 0.11 * i) * (1 - 0.2 * x), math.sin(a) * far * 0.9)
		local face = CFrame.lookAt(at, m.heart) * CFrame.Angles(math.rad(90), 0, 0) * CFrame.Angles(0, -9 * x, 0)
		Half.gear(d, face, tall * (0.075 - 0.02 * x), tall * 0.03, nil, nil, alpha)
	end
end

return Turn({
	red = true,
	come = function(d: D, t: number, _, m: Place)
		gather(d, t, Ease.at(t, 0.1, 0.98), m, Ease.at(t, 0.05, 0.3) * (1 - Ease.at(t, 0.94, 1)))
	end,
	burst = function(d: D, out: number, _, m: Place)
		X.chips(d, m.heart, out, { n = 44, size = m.tall * 0.05, speed = m.tall * 2.2, seed = m.seed, life = 1.7, up = 0.6, sink = m.tall * 0.12 })
	end,
	fold = function(d: D, t: number, _, m: Place)
		gather(d, t, Ease.at(t, 0, 0.6), m, Ease.at(t, 0, 0.14) * (1 - Ease.at(t, 0.54, 0.62)))
	end,
	pop = function(d: D, out: number, _, m: Place)
		X.chips(d, m.heart, out, { n = 16, size = m.tall * 0.035, speed = m.tall * 1.1, seed = m.seed, life = 0.46, up = 0.5, sink = m.tall * 0.1 })
	end,
})
