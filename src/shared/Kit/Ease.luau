--!strict
-- Small sums for motion. x is always 0 to 1.
local Ease = {}

-- how far t is between a and b, from 0 to 1. Ease.at(t, 0.2, 0.6)
function Ease.at(t: number, a: number, b: number): number
	return math.clamp((t - a) / (b - a), 0, 1)
end
function Ease.lerp(a: number, b: number, x: number): number
	return a + (b - a) * x
end
function Ease.inQuad(x: number): number
	return x * x
end
function Ease.outQuad(x: number): number
	return 1 - (1 - x) * (1 - x)
end
function Ease.outCubic(x: number): number
	return 1 - (1 - x) ^ 3
end
function Ease.inCubic(x: number): number
	return x ^ 3
end
function Ease.outQuint(x: number): number
	return 1 - (1 - x) ^ 5
end
function Ease.smooth(x: number): number
	return x * x * (3 - 2 * x)
end
-- shoots a little past the end and settles
function Ease.back(x: number): number
	local c = 1.70158
	return 1 + (c + 1) * (x - 1) ^ 3 + c * (x - 1) ^ 2
end
-- 0 -> 1 -> 0
function Ease.bump(x: number): number
	return math.sin(math.clamp(x, 0, 1) * math.pi)
end
-- up fast, down slowly: for flashes. peak is where it is brightest
function Ease.pop(x: number, peak: number?): number
	local p = peak or 0.15
	return if x < p then x / p else (1 - (x - p) / (1 - p)) ^ 2
end
-- Height of something held up in the air for `time` seconds: rises, bobs, then drops.
function Ease.lift(t: number, time: number, height: number): number
	if t <= 0 or t >= time then
		return 0
	end
	local up = Ease.outQuad(Ease.at(t, 0, 0.5))
	local down = Ease.inQuad(Ease.at(t, time - 0.28, time))
	return height * (up - down) + 0.25 * math.sin(t * 3.4) * up * (1 - down)
end
-- a fixed random number from 0 to 1 for a seed. The same every time.
function Ease.rand(seed: number): number
	local v = math.sin(seed * 127.1 + 311.7) * 43758.5453
	return v - math.floor(v)
end

Ease.By = {
	lin = function(x: number): number
		return x
	end,
	["in"] = Ease.inQuad,
	out = Ease.outQuad,
	smooth = Ease.smooth,
	back = Ease.back,
	snap = Ease.outQuint,
	fall = Ease.inCubic,
	hold = function(x: number): number
		return if x >= 1 then 1 else 0
	end,
} :: { [string]: (number) -> number }

return Ease
