--!nocheck
-- Writes the land of all areas in the form a place file keeps it in: Terrain.SmoothGrid. Used by first.luau and tests/land.
-- Roblox does not describe that form. Ours follows what several public readers agree on: 01 05, then every block of
-- 32 x 32 x 32 cells: how far it is from the block before (x, y, z as 32 bits, their bytes taken in turns, highest first)
-- and runs of equal cells, x fastest, then z, then y. A run is one byte (material, 64 if a fill follows, 128 if a count
-- follows), the fill (255 is full), and how many more cells are like it. The server compares the land with its plans when
-- it starts and writes it again if anything is off.
local fs = require("@lune/fs")
local luau = require("@lune/luau")
local roblox = require("@lune/roblox")
local load = require("./load")

local SIDE, STEP = 32, 4
local CELLS = SIDE * SIDE * SIDE
local MATERIALS = {
	"Water", "Grass", "Slate", "Concrete", "Brick", "Sand", "WoodPlanks", "Rock", "Glacier", "Snow", "Sandstone", "Mud", "Basalt",
	"Ground", "CrackedLava", "Asphalt", "Cobblestone", "Ice", "LeafyGrass", "Salt", "Limestone", "Pavement",
}
local Ground = {}

-- Land.luau, with numbers for materials and plain corners for regions, which is a lot faster here
function Ground.tools()
	local number = { Air = 0 }
	for i, name in MATERIALS do
		number[name] = i
	end
	local scope = {
		Enum = { Material = setmetatable({}, { __index = function(_, name)
			return assert(number[name], `the land cannot hold {name}`)
		end }) },
		Region3 = { new = function(from, to)
			return { from = from, to = to }
		end },
		Vector3 = roblox.Vector3,
	}
	return luau.load(fs.readFile("src/world/Land.luau"), { debugName = "Land", environment = scope, injectGlobals = true, codegenEnabled = true })()
end

-- stands in for the Terrain: takes what Land.write gives and keeps it in blocks, two bytes for every cell
function Ground.grid()
	local grid = { blocks = {} }
	function grid:WriteVoxels(region, _, mats, fills)
		local fx, fy, fz = region.from.X // STEP, region.from.Y // STEP, region.from.Z // STEP
		for ix, plane in mats do
			local x = fx + ix - 1
			for iy, line in plane do
				local y = fy + iy - 1
				local fill = fills[ix][iy]
				for iz, material in line do
					if material ~= 0 then
						local z = fz + iz - 1
						local key = `{x // SIDE} {y // SIDE} {z // SIDE}`
						local block = grid.blocks[key]
						if not block then
							block = { x = x // SIDE, y = y // SIDE, z = z // SIDE, cells = buffer.create(CELLS * 2) }
							grid.blocks[key] = block
						end
						local at = (x % SIDE + z % SIDE * SIDE + y % SIDE * SIDE * SIDE) * 2
						buffer.writeu8(block.cells, at, material)
						buffer.writeu8(block.cells, at + 1, math.clamp(math.round(fill[iz] * 256) - 1, 0, 255))
					end
				end
			end
		end
	end
	return grid
end

function Ground.pack(grid)
	local order = {}
	for _, block in grid.blocks do
		table.insert(order, block)
	end
	table.sort(order, function(a, b)
		if a.x ~= b.x then
			return a.x < b.x
		elseif a.y ~= b.y then
			return a.y < b.y
		end
		return a.z < b.z
	end)
	local out = { "\1\5" }
	local last = { x = 0, y = 0, z = 0 }
	local room = buffer.create(CELLS * 3 + 12)
	for _, block in order do
		local n = 0
		local function put(byte)
			buffer.writeu8(room, n, byte)
			n += 1
		end
		for shift = 24, 0, -8 do
			for _, axis in { "x", "y", "z" } do
				put(bit32.extract(block[axis] - last[axis], shift, 8))
			end
		end
		last = block
		local i = 0
		while i < CELLS do
			local cell = buffer.readu16(block.cells, i * 2)
			local count = 1
			while count < 256 and i + count < CELLS and buffer.readu16(block.cells, (i + count) * 2) == cell do
				count += 1
			end
			local material, fill = cell % 256, cell // 256
			local half = material ~= 0 and fill < 255
			put(material + (if half then 64 else 0) + (if count > 1 then 128 else 0))
			if half then
				put(fill)
			end
			if count > 1 then
				put(count - 1)
			end
			i += count
		end
		table.insert(out, buffer.readstring(room, 0, n))
	end
	return table.concat(out), #order
end

-- fn(plot, x, z) for every area that has land
function Ground.plots(fn)
	for _, area in load("src/shared/Content").areas do
		if fs.isFile(`src/world/Lands/{area.id}.luau`) then
			fn(load(`src/world/Lands/{area.id}`), area.origin.x, area.origin.z)
		end
	end
end

-- the land of all areas, and how many blocks it takes
function Ground.all()
	local Land, grid = Ground.tools(), Ground.grid()
	Ground.plots(function(plot, x, z)
		Land.write(grid, plot, x, z, function() end)
	end)
	return Ground.pack(grid)
end

return Ground
