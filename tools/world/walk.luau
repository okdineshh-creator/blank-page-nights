--!nocheck
-- Sends a walker through the places: it goes everywhere a player can go, stud by stud, and finds where somebody falls out of
-- the world, gets stuck, or cannot reach a place to walk up to. Once with all seals open and once with all of them shut.
--   lune run tools/world/walk                       every place, about two minutes
--   lune run tools/world/walk chimewick kiteReach   only these
local process = require("@lune/process")
local load = require("./load")
local roblox = require("@lune/roblox")
local Vector3 = roblox.Vector3
local Build = load("src/world")
local Content = load("src/shared/Content")

local STEP, HEAD, BODY = 1.6, 5, 1.2 -- studs: how high feet climb, how tall a player is, the room they need beside a wall
local X0, Z0, NX, NZ = -270, -960, 600, 1180 -- the field, in cells of one stud
local WAYS = { { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } }
local FALL = 60 -- studs: nobody means to jump down this far
local PLACES = { "chimewick", "paperwood", "kilnDeep", "saltstair", "kiteReach", "mirrorwinter" }

local function cell(ix, iz)
	return ix * NZ + iz
end

-- ───────────── what is solid ─────────────

-- keeps the part of the line { from, to } that lies between low and high, for a line that starts at p and climbs by v
local function clip(line, p, v, low, high)
	if math.abs(v) < 1e-7 then
		if p < low or p > high then
			line[1], line[2] = 1, 0
		end
		return
	end
	local a, b = (low - p) / v, (high - p) / v
	line[1], line[2] = math.max(line[1], math.min(a, b)), math.min(line[2], math.max(a, b))
end

-- the same for a round piece: a, b, c = how far the line is from its middle, squared, as a curve over the height
local function clipRound(line, a, b, c)
	local d = b * b - 4 * a * c
	if a < 1e-9 or d < 0 then
		if a >= 1e-9 or c > 0 then
			line[1], line[2] = 1, 0
		end
		return
	end
	line[1], line[2] = math.max(line[1], (-b - math.sqrt(d)) / (2 * a)), math.min(line[2], (-b + math.sqrt(d)) / (2 * a))
end

-- from which height to which a vertical line runs inside a part
local function span(s, x, z)
	local a = s.inv * Vector3.new(x, 0, z)
	local v, h = s.up, s.half
	local line = { -1e9, 1e9 }
	if s.shape == "Ball" then
		clipRound(line, v:Dot(v), 2 * a:Dot(v), a:Dot(a) - h.X * h.X)
	elseif s.shape == "Cylinder" then -- it lies along its own x
		clip(line, a.X, v.X, -h.X, h.X)
		clipRound(line, v.Y * v.Y + v.Z * v.Z, 2 * (a.Y * v.Y + a.Z * v.Z), a.Y * a.Y + a.Z * a.Z - h.Y * h.Y)
	else
		clip(line, a.X, v.X, -h.X, h.X)
		clip(line, a.Y, v.Y, -h.Y, h.Y)
		clip(line, a.Z, v.Z, -h.Z, h.Z)
		if s.shape == "WedgePart" then -- its slope climbs from the front to the back
			clip(line, a.Y / h.Y - a.Z / h.Z, v.Y / h.Y - v.Z / h.Z, -1e9, 0)
		end
	end
	return if line[1] < line[2] then line else nil
end

-- home = where the middle of the place stands in the world
local function solidsOf(model, home)
	local out = {}
	for _, p in model:GetDescendants() do
		if p:IsA("BasePart") and p.CanCollide then
			local cf = p.CFrame - home
			local inv = cf:Inverse()
			table.insert(out, {
				cf = cf, at = cf.Position, inv = inv, up = inv:VectorToWorldSpace(Vector3.yAxis), half = p.Size / 2,
				shape = if p.ClassName == "Part" then p.Shape.Name else p.ClassName, seal = string.match(p.Parent.Name, "^Barrier") ~= nil,
			})
		end
	end
	return out
end

-- for every cell, what is solid above and below it: { from, to, belongs to a seal }
local function columns(solids)
	local spans = {}
	for _, s in solids do
		local r, u, b, h = s.cf.RightVector, s.cf.UpVector, s.cf.LookVector, s.half
		local wide = math.abs(r.X) * h.X + math.abs(u.X) * h.Y + math.abs(b.X) * h.Z
		local deep = math.abs(r.Z) * h.X + math.abs(u.Z) * h.Y + math.abs(b.Z) * h.Z
		for ix = math.max(0, math.floor(s.at.X - wide - X0)), math.min(NX - 1, math.floor(s.at.X + wide - X0)) do
			for iz = math.max(0, math.floor(s.at.Z - deep - Z0)), math.min(NZ - 1, math.floor(s.at.Z + deep - Z0)) do
				local low, high = 1e9, -1e9
				for _, o in { { 0.5, 0.5 }, { 0.17, 0.17 }, { 0.83, 0.17 }, { 0.17, 0.83 }, { 0.83, 0.83 } } do -- thin walls hide between two middles
					local line = span(s, X0 + ix + o[1], Z0 + iz + o[2])
					if line then
						low, high = math.min(low, line[1]), math.max(high, line[2])
					end
				end
				if low < high then
					local k = cell(ix, iz)
					spans[k] = spans[k] or {}
					table.insert(spans[k], { low, high, s.seal })
				end
			end
		end
	end
	return spans
end

-- ───────────── the walk ─────────────

-- open = are the seals open? Gives every place to stand that can be reached, and what is wrong with some of them
local function walk(spans, open)
	local none, tops = {}, {}
	local function shut(s)
		return not (open and s[3])
	end
	-- the heights in a cell where somebody can stand upright
	local function stands(k)
		if tops[k] then
			return tops[k]
		end
		local list = {}
		for _, s in spans[k] or none do
			local free = shut(s)
			for _, o in spans[k] do
				free = free and not (shut(o) and o[1] < s[2] + HEAD and o[2] > s[2] + 0.05)
			end
			if free then
				table.insert(list, s[2])
			end
		end
		tops[k] = list
		return list
	end
	-- is there a wall between knee and head this close to the cell?
	local function room(ix, iz, y)
		for ox = -1, 1 do
			for oz = -1, 1 do
				if ox * ox + oz * oz <= BODY * BODY then
					for _, s in spans[cell(ix + ox, iz + oz)] or none do
						if shut(s) and s[1] < y + HEAD and s[2] > y + 2.2 then
							return false
						end
					end
				end
			end
		end
		return true
	end
	local seen, queue, from = {}, {}, {}
	local falls = {}
	local function visit(ix, iz, y, last)
		local n = cell(ix, iz) * 4096 + math.floor((y + 200) * 8 + 0.5)
		from[n] = from[n] or {}
		table.insert(from[n], last)
		if not seen[n] then
			seen[n] = { ix, iz, y }
			table.insert(queue, n)
		end
	end
	visit(-X0, 70 - Z0, 0, nil)
	local i = 0
	while i < #queue do
		i += 1
		local n = queue[i]
		local at = seen[n]
		for _, way in WAYS do
			local ix, iz, y = at[1] + way[1], at[2] + way[2], at[3]
			local best = -1e9
			for _, top in stands(cell(ix, iz)) do
				if top <= y + STEP then
					best = math.max(best, top)
				end
			end
			local feet, blocked = math.max(y, best), false
			for _, s in spans[cell(ix, iz)] or none do
				blocked = blocked or (shut(s) and s[1] < feet + HEAD - 0.2 and s[2] > feet + 0.06 and s[2] > y + STEP)
			end
			if blocked or not room(ix, iz, feet) then
				continue
			elseif best < y - FALL or ix < 1 or iz < 1 or ix > NX - 2 or iz > NZ - 2 then
				table.insert(falls, { ix, iz, y })
			else
				visit(ix, iz, best, n)
			end
		end
	end
	-- back from the start to everything that leads there. Close to a wall the walker cannot turn round, that does not count
	local home, list, safe = { [queue[1]] = true }, { queue[1] }, {}
	i = 0
	while i < #list do
		i += 1
		local at = seen[list[i]]
		safe[cell(at[1], at[2])] = at[3]
		for _, n in from[list[i]] do
			if not home[n] then
				home[n] = true
				table.insert(list, n)
			end
		end
	end
	local stuck = {}
	for n, at in seen do
		local free = home[n]
		for ox = -3, 3 do
			for oz = -3, 3 do
				local y = safe[cell(at[1] + ox, at[2] + oz)]
				free = free or (y ~= nil and math.abs(y - at[3]) < 0.3)
			end
		end
		if not free then
			table.insert(stuck, at)
		end
	end
	return seen, #queue, falls, stuck
end

-- ───────────── the report ─────────────

local wrong = 0
local function tell(what, list)
	if #list > 0 then
		wrong += 1
		local x, z = list[1][1] + X0, list[1][2] + Z0
		print(string.format("   %s: %d places, one of them at (%d, %d), %.0f high", what, #list, x, z, list[1][3]))
	end
end

local function reach(model, home, seen)
	for _, spot in model.Spots:GetChildren() do
		if string.match(spot.Name, "^board_") then -- hangs high on a wall, to be read from below
			continue
		end
		local to, best = spot.CFrame.Position - home, 1e9
		for _, at in seen do
			best = math.min(best, (Vector3.new(at[1] + X0 + 0.5, at[3] + 3, at[2] + Z0 + 0.5) - to).Magnitude)
		end
		if best > 11 then -- a prompt answers up to 12 studs away
			wrong += 1
			print(string.format("   nobody gets near %s, the closest place is %.0f studs away", spot.Name, best))
		end
	end
end

for _, id in if #process.args > 0 then process.args else PLACES do
	local model, origin = Build.area(id), Content.area[id].origin
	local home = Vector3.new(origin.x, origin.y, origin.z)
	local spans = columns(solidsOf(model, home))
	for _, open in { false, true } do
		local seen, n, falls, stuck = walk(spans, open)
		print(string.format("%-13s %6d places to stand, seals %s", id, n, if open then "open" else "shut"))
		tell("falls out of the world", falls)
		tell("gets stuck", stuck)
		if not open then
			reach(model, home, seen)
		end
	end
end
print(if wrong == 0 then "nobody falls, nobody gets stuck" else `{wrong} things are wrong`)
process.exit(if wrong == 0 then 0 else 1)
