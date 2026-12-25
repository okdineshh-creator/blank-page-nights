--!strict
-- Strikethrough changes at the point of the sword: a ring of small swords turns round the Kid, narrower and narrower, all points at it,
-- three cuts go through the ball, the last one red. When it bursts they fly out, stick in the ground round it and sink away.
-- The rest is the change of all ten (Fx/Ten/Turn).
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Kit = require(ReplicatedStorage.Shared.Kit)
local Ten = require(ReplicatedStorage.Shared.Looks.Ten)
local Strike = require(ReplicatedStorage.Shared.Looks.Ten.Strikethrough)
local Fx = script.Parent.Parent.Ten
local X = require(Fx.Tenfx)
local Turn = require(Fx.Turn)
local Ease = Kit.Ease
type D = Kit.Draw
type Place = Turn.Place
local UP = Vector3.yAxis
local TAU = 2 * math.pi
local rad = math.rad

-- the ring of swords. x: 0 far away, 1 their points touch the ball
local function ring(d: D, x: number, m: Place, alpha: number)
	local tall = m.tall
	local n = if d.low then 5 else 10
	local far = tall * (0.34 + 0.6 * (1 - Ease.inQuad(x)))
	for i = 1, n do
		local at = m.heart + X.round(i / n * TAU - 4.6 * x * x) * far + UP * tall * 0.13 * (i % 3 - 1) * (1 - 0.6 * x)
		Strike.drawn(d, CFrame.lookAt(at, m.heart) * CFrame.Angles(rad(90), 0, 0) * CFrame.Angles(0, i + 7 * x, 0), tall * 0.062, alpha)
	end
end

-- three cuts through a place, one after the other. The picture is what they cross, so they lie flat in it
local CUTS = { { 0, 34 }, { 0.12, -41 }, { 0.24, 6 } }
local function crossed(d: D, at: Vector3, t: number, long: number, w: number)
	for i, cut in CUTS do
		local own = (t - cut[1]) / 0.2
		if own > 0 and own < 1 then
			local a = rad(cut[2])
			local eye = d.eye
			local dir = eye.RightVector * math.cos(a) + eye.UpVector * math.sin(a)
			local spot = at + (eye.Position - at).Unit * long * 0.34
			local go = Ease.outCubic(own)
			Strike.cut(d, spot - dir * long * go, spot + dir * long * go, w * (1 - own * own), if i == 3 then Ten.REDS else Ten.RIM, 1)
		end
	end
end

return Turn({
	red = true,
	come = function(d: D, t: number, _, m: Place)
		ring(d, Ease.at(t, 0.08, 0.98), m, Ease.at(t, 0.05, 0.24) * (1 - Ease.at(t, 0.95, 1.02)))
		crossed(d, m.heart, t - 0.84, m.tall * 0.8, m.tall * 0.03)
	end,
	burst = function(d: D, out: number, _, m: Place)
		local tall = m.tall
		crossed(d, m.heart, out + 0.04, tall * 1.5, tall * 0.07)
		-- they come down in a ring, one after the other, and stand there for a while
		local n = if d.low then 5 else 10
		for i = 1, n do
			local down = 0.26 + 0.02 * (i * 3 % n)
			local x = Ease.at(out, 0, down)
			local sink = Ease.inQuad(Ease.at(out, 1.3 + 0.03 * i, 1.75 + 0.03 * i))
			if sink < 1 then
				local dir = X.round((i + 0.3 * Ease.rand(i + m.seed)) / n * TAU)
				local foot = m.floor + dir * tall * (0.78 + 0.16 * Ease.rand(i * 7 + m.seed))
				local k = tall * 0.085
				local lean = CFrame.fromAxisAngle(UP:Cross(dir), 0.12 + 0.2 * Ease.rand(i * 5)) * CFrame.Angles(0, i * 2, 0)
				local at = m.heart:Lerp(foot, x) + UP * (tall * 0.5 * math.sin(x * math.pi) + k * (1.9 - 2.8 * sink))
				Strike.drawn(d, CFrame.new(at) * lean * CFrame.Angles(5 * (1 - x), 0, 0), k, 1)
				X.shock(d, foot, Ease.at(out, down, down + 0.3), tall * 0.01, tall * 0.12, tall * 0.01)
			end
		end
	end,
	fold = function(d: D, t: number, _, m: Place)
		ring(d, Ease.at(t, 0, 0.58), m, Ease.at(t, 0, 0.14) * (1 - Ease.at(t, 0.55, 0.62)))
		crossed(d, m.heart, t - 0.4, m.tall * 0.7, m.tall * 0.026)
	end,
	pop = function(d: D, out: number, _, m: Place)
		X.chips(d, m.heart, out, { n = 14, size = m.tall * 0.05, speed = m.tall * 1.1, seed = m.seed, life = 0.46, up = 0.5, sink = m.tall * 0.1, thin = 0.05 })
	end,
})
