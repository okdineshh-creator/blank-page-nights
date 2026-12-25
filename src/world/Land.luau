--!strict
-- The shape of the land, as Roblox terrain: ground, cliffs, valleys and still water, made with noise. Every area has a file
-- in src/world/Lands that says how high the land is at x, z and what it is made of. The server writes it once, at the start.
local Land = {}

export type Plot = {
	x0: number, x1: number, z0: number, z1: number, -- the edge, from the middle of the area, in steps of 4
	at: (number, number) -> (number, string, string), -- height, what lies on top, what a steep side shows
	water: number?, -- how high still water stands
	steep: number?, -- how much two places 8 studs apart may differ before the ground is bare rock. 5.6 without it
	spots: { { number } }?, -- places that the land makes room for and the area file builds on
}

local STEP = 4 -- studs, the size Roblox stores terrain in
local CHUNK = 64
local RISE = STEP / 2 -- Roblox draws the ground half a cell above what is filled in, so the land is written that much lower

local noise, floor, clamp, abs, max, min = math.noise, math.floor, math.clamp, math.abs, math.max, math.min

-- ───────────── small sums for the area files ─────────────
-- 0 below a, 1 above b, soft in between. Works backwards too
function Land.ramp(a: number, b: number, x: number): number
	local t = clamp((x - a) / (b - a), 0, 1)
	return t * t * (3 - 2 * t)
end
-- rolling noise, about -1 to 1. size = how wide a hill is
function Land.hills(x: number, z: number, size: number, seed: number): number
	local a, b = x / size + seed * 7.13, z / size - seed * 3.71
	return clamp(noise(a, b, seed) * 1.1 + noise(a * 2.1, b * 2.1, seed + 9) * 0.5 + noise(a * 4.3, b * 4.3, seed + 17) * 0.24, -1, 1)
end
-- sharp noise, 0 to 1, with ridges and gullies, for cliffs
function Land.ridge(x: number, z: number, size: number, seed: number): number
	local a, b = x / size + seed * 5.3, z / size + seed * 2.9
	local r = 1 - abs(noise(a, b, seed)) * 2
	return clamp(r * 0.62 + (1 - abs(noise(a * 2.3, b * 2.3, seed + 5)) * 2) * 0.26 + (1 - abs(noise(a * 5.1, b * 5.1, seed + 11)) * 2) * 0.12, 0, 1)
end
-- cliffs climb in steps: rounds h to ledges that are high studs apart, soft = 0 sharp to 1 no step at all
function Land.ledge(h: number, high: number, soft: number): number
	local n = floor(h / high)
	return (n + Land.ramp(0.5 - 0.5 * soft, 0.5 + 0.5 * soft, h / high - n)) * high
end
-- how far x, z is from a line of corners { x, z }
function Land.off(x: number, z: number, line: { { number } }): number
	local best = math.huge
	for i = 1, #line - 1 do
		local ax, az, bx, bz = line[i][1], line[i][2], line[i + 1][1], line[i + 1][2]
		local dx, dz = bx - ax, bz - az
		local t = clamp(((x - ax) * dx + (z - az) * dz) / max(1e-6, dx * dx + dz * dz), 0, 1)
		local gx, gz = x - ax - dx * t, z - az - dz * t
		best = min(best, gx * gx + gz * gz)
	end
	return math.sqrt(best)
end
-- how far x, z is outside a box with round corners. Below 0 is inside
function Land.box(x: number, z: number, x0: number, x1: number, z0: number, z1: number, round: number): number
	local gx = abs(x - (x0 + x1) / 2) - (x1 - x0) / 2 + round
	local gz = abs(z - (z0 + z1) / 2) - (z1 - z0) / 2 + round
	return math.sqrt(max(gx, 0) ^ 2 + max(gz, 0) ^ 2) + min(max(gx, gz), 0) - round
end
-- the same for a circle
function Land.disc(x: number, z: number, cx: number, cz: number, r: number): number
	return math.sqrt((x - cx) ^ 2 + (z - cz) ^ 2) - r
end

-- How high ground to walk on lies, so that paving a little above 0 is never covered. roll = a wave from -1 to 1. Studio
-- roughens some materials by up to a stud, so they lie lower
local ROUGH = { Cobblestone = true, Slate = true, Basalt = true, Rock = true, Ice = true, CrackedLava = true }
function Land.walk(top: string, roll: number): number
	return if ROUGH[top] then -0.6 + 0.1 * roll else -0.2 + 0.15 * roll
end

-- true where the land is too steep for grass or snow: heights 8 studs apart, west and east, north and south
function Land.bare(plot: Plot, west: number, east: number, north: number, south: number): boolean
	return max(abs(east - west), abs(south - north)) > (plot.steep or 5.6)
end

-- ───────────── on the server ─────────────
local function row(n: number, value: any): { any }
	return table.create(n, value)
end

-- Roblox only reads and writes whole cells: one edge between two cells and an area has no ground at all
local function whole(plot: Plot)
	for _, edge in { plot.x0, plot.x1, plot.z0, plot.z1 } do
		assert(edge % STEP == 0, `the edge of the land at {edge} is not a multiple of {STEP}`)
	end
end

-- true if the plot is in the Terrain already, because the place file came with it (tools/world/first.luau). Looks at some
-- hundred spots: the cell under the ground has to be solid and the second one above it must not be
function Land.there(terrain: any, plot: Plot, ox: number, oz: number): boolean
	whole(plot)
	local good, all = 0, 0
	for x = plot.x0, plot.x1 - STEP, 14 * STEP do
		for z = plot.z0, plot.z1 - STEP, 14 * STEP do
			local h = plot.at(x + STEP / 2, z + STEP / 2)
			local from = Vector3.new(ox + x, (floor(h / STEP) - 1) * STEP, oz + z)
			local mats = terrain:ReadVoxels(Region3.new(from, from + Vector3.new(1, 4, 1) * STEP), STEP)
			local under, over = mats[1][1][1], mats[1][4][1]
			all += 1
			if under ~= Enum.Material.Air and under ~= Enum.Material.Water and (over == Enum.Material.Air or over == Enum.Material.Water) then
				good += 1
			end
		end
	end
	return good >= all * 0.98
end

-- Writes one plot into the Terrain, with the middle of the area at ox, oz. rest() is called between pieces
function Land.write(terrain: any, plot: Plot, ox: number, oz: number, rest: () -> ())
	whole(plot)
	local material = {} :: { [string]: Enum.Material }
	local function named(name: string): Enum.Material
		local m = material[name]
		if not m then
			m = (Enum.Material :: any)[name]
			material[name] = m
		end
		return m
	end
	local air, wet = Enum.Material.Air, Enum.Material.Water
	local sea: number = if plot.water then plot.water else -1e6
	for cx = plot.x0, plot.x1 - STEP, CHUNK do
		for cz = plot.z0, plot.z1 - STEP, CHUNK do
			local nx, nz = min(CHUNK, plot.x1 - cx) // STEP, min(CHUNK, plot.z1 - cz) // STEP
			-- one more row on every side, so a cliff is filled down to its neighbour
			local high, tops, sides = {}, {}, {}
			local low, top = 1e6, -1e6
			for ix = 0, nx + 1 do
				high[ix], tops[ix], sides[ix] = {}, {}, {}
				for iz = 0, nz + 1 do
					local h, a, b = plot.at(cx + (ix - 0.5) * STEP, cz + (iz - 0.5) * STEP)
					high[ix][iz], tops[ix][iz], sides[ix][iz] = h, a, b
					low, top = min(low, h), max(top, h)
				end
			end
			local bare = {}
			for ix = 1, nx do
				bare[ix] = {}
				for iz = 1, nz do
					bare[ix][iz] = Land.bare(plot, high[ix - 1][iz], high[ix + 1][iz], high[ix][iz - 1], high[ix][iz + 1])
				end
			end
			local y0 = (floor(low / STEP) - 3) * STEP
			local ny = floor(max(top :: number, sea) / STEP) + 2 - y0 // STEP
			local mats, fills = table.create(nx), table.create(nx)
			for ix = 1, nx do
				local mx, fx = table.create(ny), table.create(ny)
				for iy = 1, ny do
					local y = y0 + (iy - 1) * STEP
					local mz, fz = row(nz, air), row(nz, 0)
					for iz = 1, nz do
						local h = high[ix][iz] - RISE
						local full = clamp((h - y) / STEP, 0, 1)
						if full > 0 then
							mz[iz] = named(if h - y < 7 and not bare[ix][iz] then tops[ix][iz] else sides[ix][iz])
							fz[iz] = full
						elseif plot.water and y < plot.water then
							mz[iz], fz[iz] = wet, clamp((plot.water - y) / STEP, 0, 1)
						end
					end
					mx[iy], fx[iy] = mz, fz
				end
				mats[ix], fills[ix] = mx, fx
			end
			local from = Vector3.new(ox + cx, y0, oz + cz)
			terrain:WriteVoxels(Region3.new(from, from + Vector3.new(nx, ny, nz) * STEP), STEP, mats, fills)
			rest()
		end
	end
end

return Land
