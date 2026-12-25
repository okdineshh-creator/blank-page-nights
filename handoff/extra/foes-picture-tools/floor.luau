-- lune run floor.luau kind id [bonePrefix] : lowest point of the feet (or of any bones) in every clip
local process = require("@lune/process")
local roblox = require("@lune/roblox")
local L = require("./load")
local CFrame, Vector3 = roblox.CFrame, roblox.Vector3
local kind, id, want = process.args[1], process.args[2], process.args[3] or "Foot"
local Kit = L.need("shared/Kit")
local b = Kit.Sheet.new(id)
L.need(`shared/Looks/{kind}/{id}`)(b)
local sheet = b:finish()
local shapes = {}
for _, sh in (sheet.shapes or sheet.parts) do
	local name = sheet.names[sh.bone] or sh.bone
	if string.sub(tostring(name), 1, #want) == want and not sh.face then
		table.insert(shapes, sh)
	end
end
local function low(pose): number
	local least = math.huge
	for _, sh in shapes do
		local name = sheet.names[sh.bone] or sh.bone
		local at = pose:bone(name) * (sh.offset or sh.cf or sh.at)
		local h = sh.size / 2
		local r = at
		local drop = if sh.kind == "ball" then math.sqrt((r.RightVector.Y * h.X) ^ 2 + (r.UpVector.Y * h.Y) ^ 2 + (r.LookVector.Y * h.Z) ^ 2)
			else math.abs(r.RightVector.Y) * h.X + math.abs(r.UpVector.Y) * h.Y + math.abs(r.LookVector.Y) * h.Z
		least = math.min(least, at.Position.Y - drop)
	end
	return least
end
local names = {}
for name in sheet.clips do table.insert(names, name) end
table.sort(names)
for _, name in names do
	local clip = sheet.clips[name]
	local pose = Kit.Pose.new(sheet)
	pose:play(name, { fade = 0, base = clip.loop })
	pose:update(CFrame.new(), 0.0001)
	local worst, at, best, bat = math.huge, 0, -math.huge, 0
	local t = 0
	while t <= clip.length do
		local y = low(pose)
		if y < worst then worst, at = y, t end
		if y > best then best, bat = y, t end
		pose:update(CFrame.new(), 0.04)
		t += 0.04
	end
	print(string.format("%-9s lowest %6.2f at %.2f   highest %6.2f at %.2f", name, worst, at, best, bat))
end
