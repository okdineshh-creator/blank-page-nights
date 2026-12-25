-- lune run up.luau kind id 'json': which angles make a bone point a given way in the world
-- json: [ { "n":"name", "pose": { Bone=[rx,ry,rz,x,y,z] }, "want": { "Fork": [rx,ry,rz] } }, ... ]
-- prints: rest = bake this as the bone's rest rotation; chan = use this as a clip key; at = where the bone is
local process = require("@lune/process")
local serde = require("@lune/serde")
local roblox = require("@lune/roblox")
local L = require("./load")
local CFrame = roblox.CFrame
local kind, id = process.args[1], process.args[2]
local specs = serde.decode("json", process.args[3])
local Kit = L.need("shared/Kit")
local b = Kit.Sheet.new(id)
L.need(`shared/Looks/{kind}/{id}`)(b)
local sheet = b:finish()
local function r1(x) return math.floor(x * 10 + 0.5) / 10 end
local function r2(x) return math.floor(x * 100 + 0.5) / 100 end
local function rot(t) return CFrame.fromEulerAnglesYXZ(math.rad(t[1] or 0), math.rad(t[2] or 0), math.rad(t[3] or 0)) end
local function angles(cf) local x, y, z = cf:ToEulerAnglesYXZ() return `\{ {r1(math.deg(x))}, {r1(math.deg(y))}, {r1(math.deg(z))} \}` end
for _, spec in specs do
	local chan = spec.pose or {}
	local w = {}
	local function solve()
		for i, rest in sheet.rest do
			local c = chan[sheet.names[i]]
			local at = if sheet.parent[i] == 0 then CFrame.new() else w[sheet.parent[i]]
			w[i] = if c then at * rest * CFrame.new(c[4] or 0, c[5] or 0, c[6] or 0) * rot(c) else at * rest
		end
	end
	solve()
	local out = {}
	for bone, want in spec.want or {} do
		local i = sheet.index[bone]
		local parent = w[sheet.parent[i]]
		local pr = parent - parent.Position
		local rest = sheet.rest[i] - sheet.rest[i].Position
		local goal = rot(want)
		table.insert(out, `{bone}: rest {angles(pr:Inverse() * goal)} chan {angles((pr * rest):Inverse() * goal)}`)
	end
	-- aim: which way the bone's own +y should point; picks the smallest turn
	for bone, dir in spec.aim or {} do
		local i = sheet.index[bone]
		local parent = w[sheet.parent[i]]
		local base = (parent - parent.Position) * (sheet.rest[i] - sheet.rest[i].Position)
		local v = base:VectorToObjectSpace(roblox.Vector3.new(dir[1], dir[2], dir[3]).Unit)
		local axis = roblox.Vector3.new(0, 1, 0):Cross(v)
		local turn = if axis.Magnitude < 1e-4 then CFrame.new() else CFrame.fromAxisAngle(axis.Unit, math.acos(math.clamp(v.Y, -1, 1)))
		table.insert(out, `{bone}: chan {angles(turn)}`)
	end
	for _, bone in spec.at or {} do
		local p = w[sheet.index[bone]].Position
		table.insert(out, `{bone} at \{ {r2(p.X)}, {r2(p.Y)}, {r2(p.Z)} \}`)
	end
	print(`{spec.n or ""}  ` .. table.concat(out, "   "))
end
