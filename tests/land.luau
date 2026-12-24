--!nocheck
-- The land that comes with the place file: reads it back with a reader of its own and lets the server's check look at it.
--   lune run tests/land
local Ground = require("../tools/world/ground")

local Harness = require("./harness")
local check, done = Harness.checks("land")

local SIDE, STEP = 32, 4

-- blocks by "x y z", each with a material and a fill for every cell
local function read(bytes)
	local data, at, blocks = buffer.fromstring(bytes), 2, {}
	local function byte()
		at += 1
		return buffer.readu8(data, at - 1)
	end
	local where = { 0, 0, 0 }
	while at < #bytes do
		local step = { 0, 0, 0 }
		for _ = 1, 4 do
			for axis = 1, 3 do
				step[axis] = step[axis] * 256 + byte()
			end
		end
		for axis = 1, 3 do
			where[axis] += if step[axis] >= 2 ^ 31 then step[axis] - 2 ^ 32 else step[axis]
		end
		local block, i = { material = {}, fill = {} }, 0
		while i < SIDE ^ 3 do
			local flag = byte()
			local material = flag % 64
			local fill = if flag % 128 >= 64 then byte() elseif material > 0 then 255 else 0
			local count = if flag >= 128 then byte() + 1 else 1
			for k = i + 1, i + count do
				block.material[k], block.fill[k] = material, fill
			end
			i += count
		end
		if i ~= SIDE ^ 3 then
			return nil, `a block is {i} cells long`
		end
		blocks[table.concat(where, " ")] = block
	end
	return blocks
end

-- a Terrain that only knows how to answer, turned = with x and z mixed up
local function terrain(blocks, turned)
	local function cell(x, y, z)
		if turned then
			x, z = z, x
		end
		local block = blocks[`{x // SIDE} {y // SIDE} {z // SIDE}`]
		return if block then block.material[x % SIDE + z % SIDE * SIDE + y % SIDE * SIDE * SIDE + 1] else 0
	end
	return { cell = cell, ReadVoxels = function(_, region)
		local a, b = region.from, region.to
		local out = {}
		for x = a.X // STEP, b.X // STEP - 1 do
			local plane = {}
			for y = a.Y // STEP, b.Y // STEP - 1 do
				local line = {}
				for z = a.Z // STEP, b.Z // STEP - 1 do
					table.insert(line, cell(x, y, z))
				end
				table.insert(plane, line)
			end
			table.insert(out, plane)
		end
		return out
	end }
end

local bytes, count = Ground.all()
check("it starts the way Roblox's own files do", string.sub(bytes, 1, 2) == "\1\5")
local blocks, why = read(bytes)
check(`{count} blocks can be read back to the last byte`, blocks ~= nil, why)
local found = 0
for _ in blocks do
	found += 1
end
check("no block is lost", found == count, `{found} of {count}`)

local Land = Ground.tools()
local real, turned, empty = terrain(blocks), terrain(blocks, true), terrain({})
Ground.plots(function(plot, x, z)
	check(`land at {x}: the server finds it there and leaves it`, Land.there(real, plot, x, z))
	check(`land at {x}: it writes it again where there is none`, not Land.there(empty, plot, x, z))
	check(`land at {x}: it writes it again if the sides are mixed up`, not Land.there(turned, plot, x, z))
end)

done()
