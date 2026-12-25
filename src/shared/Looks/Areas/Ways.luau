--!strict
-- The shortest free way through the square, for the gold arrows: around the shops and between the towers of the grinding hill.
-- The world builder writes down what stands in the way (Ways.write), the phone reads it (Ways.read) and asks for a path.
type Block = { x: number, z: number, cos: number, sin: number, wide: number, deep: number, reach: number }
type Corner = { x: number, z: number, near: { [number]: number } } -- near = the corners it sees, and how far they are
export type Map = { blocks: { Block }, corners: { Corner }, goal: string, far: { number }, next: { number } }

local Ways = {}

local BODY = 1.8 -- studs a body needs beside a wall
local OUT = 0.4 -- corners lie this much further out
local HERE = 0.05

-- reach = how near a line has to come before it can touch the block, squared
local function block(x: number, z: number, turn: number, wide: number, deep: number): Block
	return { x = x, z = z, cos = math.cos(turn), sin = math.sin(turn), wide = wide, deep = deep, reach = (wide + BODY) ^ 2 + (deep + BODY) ^ 2 }
end

local function inside(b: Block, x: number, z: number, more: number): boolean
	local dx, dz = x - b.x, z - b.z
	return math.abs(dx * b.cos - dz * b.sin) < b.wide + more and math.abs(dx * b.sin + dz * b.cos) < b.deep + more
end

-- which share of the way from p to q lies between -half and half
local function between(p: number, q: number, half: number): (number, number)
	if math.abs(q - p) < 1e-6 then
		return if math.abs(p) < half then 0 else 2, 1
	end
	local a, b = (-half - p) / (q - p), (half - p) / (q - p)
	return math.min(a, b), math.max(a, b)
end

-- does the line from a to b cross the block, made bigger by more?
local function cuts(b: Block, ax: number, az: number, bx: number, bz: number, more: number): boolean
	local x0, z0 = (ax - b.x) * b.cos - (az - b.z) * b.sin, (ax - b.x) * b.sin + (az - b.z) * b.cos
	local x1, z1 = (bx - b.x) * b.cos - (bz - b.z) * b.sin, (bx - b.x) * b.sin + (bz - b.z) * b.cos
	local s, e = between(x0, x1, b.wide + more)
	local u, v = between(z0, z1, b.deep + more)
	return math.max(s, u, 0) < math.min(e, v, 1)
end

-- Is the straight line free? Whoever leans on a wall already is only kept out of the wall itself.
local function free(map: Map, ax: number, az: number, bx: number, bz: number): boolean
	local lx, lz = bx - ax, bz - az
	local long = math.max(lx * lx + lz * lz, 1e-6)
	for _, b in map.blocks do
		local s = math.clamp(((b.x - ax) * lx + (b.z - az) * lz) / long, 0, 1)
		local x, z = b.x - ax - s * lx, b.z - az - s * lz
		if x * x + z * z < b.reach then
			local close = inside(b, ax, az, BODY) or inside(b, bx, bz, BODY)
			if cuts(b, ax, az, bx, bz, if close then -HERE else BODY) and not (inside(b, ax, az, 0) or inside(b, bx, bz, 0)) then
				return false
			end
		end
	end
	return true
end

local function apart(a: Corner, b: Corner): number
	return math.sqrt((a.x - b.x) ^ 2 + (a.z - b.z) ^ 2)
end

-- a corner of a block, a body's width away from it, or nil where nobody can stand
local function corner(map: Map, b: Block, u: number, v: number): Corner?
	local x, z = b.x + u * b.cos + v * b.sin, b.z - u * b.sin + v * b.cos
	for _, other in map.blocks do
		if inside(other, x, z, BODY) then
			return nil
		end
	end
	return { x = x, z = z, near = {} }
end

-- The corners somebody can get to who starts at x, z
local function survey(map: Map, x: number, z: number): { Corner }
	local all: { Corner } = {}
	for _, b in map.blocks do
		local wide, deep = b.wide + BODY + OUT, b.deep + BODY + OUT
		for side = -1, 1, 2 do
			for _, c in { corner(map, b, side * wide, deep) or false, corner(map, b, side * wide, -deep) or false } do
				if c then
					table.insert(all, c :: Corner)
				end
			end
		end
	end
	local reached, i = { { x = x, z = z, near = {} } :: Corner }, 0
	while i < #reached do
		i += 1
		local from = reached[i]
		for k = #all, 1, -1 do
			if free(map, from.x, from.z, all[k].x, all[k].z) then
				table.insert(reached, all[k])
				table.remove(all, k)
			end
		end
	end
	table.remove(reached, 1)
	return reached
end

-- Everything that stands in the way, as text: first the blocks, then the corners, each with the later corners it sees.
-- list = { x, z, turn in radians, half width, half depth }. x, z = where players start
function Ways.write(list: { { number } }, x: number, z: number): string
	local map: Map = { blocks = {}, corners = {}, goal = "", far = {}, next = {} }
	local blocks, corners = {}, {}
	for i, b in list do
		map.blocks[i] = block(b[1], b[2], b[3], b[4], b[5])
		blocks[i] = string.format("%.1f %.1f %.3f %.1f %.1f", b[1], b[2], b[3], b[4], b[5])
	end
	map.corners = survey(map, x, z)
	for i, a in map.corners do
		local words = { string.format("%.1f %.1f", a.x, a.z) }
		for k = i + 1, #map.corners do
			local b = map.corners[k]
			if free(map, a.x, a.z, b.x, b.z) then
				table.insert(words, tostring(k))
			end
		end
		corners[i] = table.concat(words, " ")
	end
	return table.concat(blocks, ";") .. "|" .. table.concat(corners, ";")
end

local function numbers(text: string): { number }
	local out = {}
	for i, word in string.split(text, " ") do
		out[i] = tonumber(word) or 0
	end
	return out
end

function Ways.read(text: string): Map
	local map: Map = { blocks = {}, corners = {}, goal = "", far = {}, next = {} }
	local halves = string.split(text, "|")
	for i, line in string.split(halves[1], ";") do
		local b = numbers(line)
		map.blocks[i] = block(b[1], b[2], b[3], b[4], b[5])
	end
	local sees = {}
	for i, line in string.split(halves[2], ";") do
		sees[i] = numbers(line)
		map.corners[i] = { x = sees[i][1], z = sees[i][2], near = {} }
	end
	for i, a in map.corners do
		for n = 3, #sees[i] do
			local k = sees[i][n]
			local far = apart(a, map.corners[k])
			a.near[k], map.corners[k].near[i] = far, far
		end
	end
	return map
end

-- how far every corner is from the goal, and which corner comes next
local function aim(map: Map, x: number, z: number)
	local name = string.format("%.0f %.0f", x, z)
	if map.goal == name then
		return
	end
	map.goal = name
	local far, next, done = map.far, map.next, {}
	for i, c in map.corners do
		far[i], next[i] = if free(map, c.x, c.z, x, z) then math.sqrt((c.x - x) ^ 2 + (c.z - z) ^ 2) else math.huge, 0
	end
	while true do
		local best = 0
		for i, f in far do
			if not done[i] and f < (if best > 0 then far[best] else math.huge) then
				best = i
			end
		end
		if best == 0 then
			return
		end
		done[best] = true
		for k, step in map.corners[best].near do
			if far[best] + step < far[k] then
				far[k], next[k] = far[best] + step, best
			end
		end
	end
end

-- the corners from this one on, and the goal
local function along(map: Map, first: number, to: Vector3): { Vector3 }
	local path = {}
	while first > 0 do
		local c = map.corners[first]
		table.insert(path, Vector3.new(c.x, 0, c.z))
		first = map.next[first]
	end
	table.insert(path, to)
	return path
end

-- The corner points of the shortest way from one place to another, the goal last. Without a free way: straight ahead.
function Ways.path(map: Map, from: Vector3, to: Vector3): { Vector3 }
	if free(map, from.X, from.Z, to.X, to.Z) then
		return { to }
	end
	aim(map, to.X, to.Z)
	local order: { number }, total: { number } = {}, {}
	for i, c in map.corners do
		total[i] = math.sqrt((c.x - from.X) ^ 2 + (c.z - from.Z) ^ 2) + map.far[i]
		order[i] = i
	end
	table.sort(order, function(a, b)
		return total[a] < total[b]
	end)
	for _, first in order do -- the shortest way first
		local c = map.corners[first]
		if total[first] == math.huge then
			break
		elseif free(map, from.X, from.Z, c.x, c.z) then
			return along(map, first, to)
		end
	end
	return { to }
end

return Ways
