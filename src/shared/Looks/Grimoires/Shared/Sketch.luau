--!strict
-- What dark pages show: blades, eyes, storms and stone, drawn with a few bright lines and no filling.
-- x, y and sizes as in Ink: 1 is half the width of a page.
local Ink = require(script.Parent.Ink)
local Kit = require(script.Parent.Parent.Parent.Parent.Kit)
local Ease = Kit.Ease

local Sketch = {}

-- direction of an angle in degrees
function Sketch.way(degrees: number): (number, number)
	local a = math.rad(degrees)
	return math.cos(a), math.sin(a)
end
local way = Sketch.way

-- for things that cross both pages: x from 0 (outer edge on the left) to 1 (outer edge on the right) -> the page and the place on it
function Sketch.over(l: Ink.Pen, r: Ink.Pen, x: number): (Ink.Pen, number)
	if x < 0.5 then
		return l, -1.05 + x * 4.2
	end
	return r, -1.05 + (x - 0.5) * 4.2
end

-- a sword. x, y: the middle of its guard. degrees: where the point looks. edge: the light that runs along the blade
function Sketch.sword(p: Ink.Pen, x: number, y: number, long: number, degrees: number, steel: Color3, hilt: Color3, edge: Color3, k: number)
	local c, n = way(degrees)
	local go = long * k
	p:petal(x - c * 0.1, y - n * 0.1, go + 0.1, 0.27, degrees, steel, 1, 0.012)
	p:line(x + c * 0.06, y + n * 0.06, x + c * go * 0.84, y + n * go * 0.84, 0.05, edge, 1, 0.036, "neon")
	p:line(x + n * 0.29, y - c * 0.29, x - n * 0.29, y + c * 0.29, 0.11, hilt, k, 0.036)
	p:line(x, y, x - c * 0.32, y - n * 0.32, 0.1, hilt, k, 0.026)
	p:oval(x - c * 0.42, y - n * 0.42, 0.18, 0.18, 0, hilt, k, 0.036)
end

-- a row of water that runs
function Sketch.wave(p: Ink.Pen, y: number, t: number, k: number, color: Color3, high: number, width: number, mat: string?)
	local points = {}
	for i = 0, 6 do
		local x = -0.96 + i * 0.32
		points[i + 1] = { x, y + math.sin(x * 4 + t) * high }
	end
	p:trace(points, width, color, k, 1, 0.014, mat)
end

-- lightning from one point to another. Another seed is another way down
function Sketch.bolt(p: Ink.Pen, x0: number, y0: number, x1: number, y1: number, n: number, seed: number, width: number, color: Color3, k: number, alpha: number)
	local points = { { x0, y0 } }
	for i = 1, n do
		local u = i / n
		local off = if i < n then (Ease.rand(seed * 1.3 + i * 3.7) - 0.5) * 0.56 else 0
		points[i + 1] = { x0 + (x1 - x0) * u + off, y0 + (y1 - y0) * u }
	end
	p:trace(points, width, color, k, alpha, 0.036, "neon")
end

-- arms that roll in to the middle
function Sketch.whirl(p: Ink.Pen, x: number, y: number, radius: number, turn: number, arms: number, width: number, color: Color3, k: number, flat: number?)
	for arm = 1, arms do
		local points = {}
		for i = 0, 6 do
			local a = turn + arm * 2 * math.pi / arms + i * 0.66
			local r = radius * (1 - i / 7.4)
			points[i + 1] = { x + math.cos(a) * r, y + math.sin(a) * r * (flat or 1) }
		end
		p:trace(points, width, color, k, 1, 0.016, "neon")
	end
end

-- an eye with a slit. It looks about and shuts for a moment now and then
function Sketch.eye(p: Ink.Pen, x: number, y: number, wide: number, t: number, k: number, lid: Color3, iris: Color3, dark: Color3)
	local blink = t % 4.3
	local open = (if blink < 0.2 then math.abs(blink - 0.1) * 10 else 1) * k
	local look = x + math.sin(t * 0.8) * 0.16 * wide
	local top, low = {}, {}
	for i = 0, 6 do
		local u = i / 3 - 1
		local bow = (1 - u * u) * open
		top[i + 1] = { x + u * wide, y + bow * wide * 0.52 }
		low[i + 1] = { x + u * wide, y - bow * wide * 0.38 }
	end
	p:oval(look, y + 0.05 * wide, 0.74 * wide, 0.76 * wide * open, 0, lid, 1, 0.008)
	p:oval(look, y + 0.05 * wide, 0.5 * wide, 0.52 * wide * open, 0, iris, 1, 0.024, "neon")
	p:oval(look, y + 0.05 * wide, 0.13 * wide, 0.7 * wide * open, 0, dark, 1, 0.046)
	p:trace(top, 0.12, lid, 1, k, 0.05, "neon")
	p:trace(low, 0.09, lid, 1, k, 0.05, "neon")
end

-- stones of a wall, row by row from the foot up
function Sketch.wall(p: Ink.Pen, x: number, y: number, wide: number, rows: number, color: Color3, k: number)
	for row = 0, rows - 1 do
		local half = row % 2 == 1
		for i = 0, 2 do
			local w = wide / 3
			p:box(x - wide / 2 + w * (i + 0.5) + (if half then w * 0.22 else -w * 0.1), y + 0.13 + row * 0.27, w * 0.88 * k, 0.21, 0, color, 1, 0.006)
		end
	end
end

return Sketch
