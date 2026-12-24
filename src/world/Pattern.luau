--!strict
-- Patterns of light that lie on stone: the net that moving water throws, and the spots of sun under a tree. All numbers go
-- from 0 to 1 across a square, so the game and the preview draw the same thing.
export type Stroke = { x: number, y: number, long: number, wide: number, turn: number, a: number } -- middle, size, degrees, how strong

local Pattern = {}

-- numbers that look random and are always the same
local function toss(n: number): number
	local x = math.sin(n * 127.1) * 43758.5453
	return x - math.floor(x)
end

-- a net of bright lines around dark cells, about n cells from side to side, fading toward the rim of a circle
function Pattern.water(seed: number, n: number): { Stroke }
	local function cell(i: number, j: number): (number, number)
		local k = seed * 311 + i * 17 + j * 59
		return i + j / 2 + (toss(k) - 0.5) * 0.7, j * 0.866 + (toss(k + 7) - 0.5) * 0.7
	end
	-- the corner where three cells meet: the triangle above or below the line between two of them
	local function corner(i: number, j: number, other: number): (number, number)
		local ax, ay = cell(i + 1, j)
		local bx, by = cell(i, j + 1)
		local cx, cy = cell(i + other, j + other)
		return (ax + bx + cx) / 3, (ay + by + cy) / 3
	end
	local list: { Stroke } = {}
	for j = -n, n do
		for i = -2 * n, 2 * n do
			local ax, ay = corner(i, j, 0)
			for side, b in { { 0, 0 }, { -1, 0 }, { 0, -1 } } do
				local bx, by = corner(i + b[1], j + b[2], 1)
				local x, y = (ax + bx) / 2, (ay + by) / 2
				local out = math.sqrt(x * x + y * y) / (n / 2)
				local long = math.sqrt((ax - bx) ^ 2 + (ay - by) ^ 2)
				if out < 0.96 and long > 0.08 then
					local k = toss(seed * 97 + i * 31 + j * 7 + side * 3)
					local wide, a = 0.05 + 0.09 * k, (1 - out * out) * (0.45 + 0.55 * k)
					local turn = math.deg(math.atan2(by - ay, bx - ax))
					for _, s in { { 3.4, 0.24 }, { 1, 0.9 } } do
						table.insert(list, { x = 0.5 + x / n, y = 0.5 + y / n, long = (long + wide * s[1] * 0.6) / n, wide = wide * s[1] / n, turn = turn, a = a * s[2] })
					end
				end
			end
		end
	end
	return list
end

-- n soft spots of sun between the shadows of leaves
function Pattern.leaves(seed: number, n: number): { Stroke }
	local list: { Stroke } = {}
	for k = 1, n do
		local a, far = math.rad(k * 137.5 + seed * 40), 0.4 * math.sqrt((k - 0.4) / n)
		local size = 0.035 + 0.08 * toss(seed * 13 + k)
		for ring = 0, 4 do
			local s = size * (1 - ring * 0.18)
			table.insert(list, { x = 0.5 + math.sin(a) * far, y = 0.5 + math.cos(a) * far, long = s * 1.5, wide = s, turn = toss(seed + k * 5) * 180, a = (0.05 + ring * 0.03) * (1 - far * 1.2) })
		end
	end
	return list
end

return Pattern
