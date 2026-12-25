-- lune run bake.luau kind id 'json pose with L, R, hold, put': prints the rest turns that make this pose the resting pose
local process = require("@lune/process")
local serde = require("@lune/serde")
local roblox = require("@lune/roblox")
local L = require("./load")
local CFrame = roblox.CFrame
local kind, id = process.args[1], process.args[2]
local pose = serde.decode("json", process.args[3])
local Kit = L.need("shared/Kit")
local Moves = L.need("shared/Looks/Knights/Parts/moves")
local b = Kit.Sheet.new(id)
L.need(`shared/Looks/{kind}/{id}`)(b)
local keys = Moves.act(b, { { 0, pose } })
local function r1(x) return math.floor(x * 10 + 0.5) / 10 end
local function rot(k) return CFrame.fromEulerAnglesYXZ(math.rad(k[2]), math.rad(k[3]), math.rad(k[4])) end
for name, list in keys do
	local i = b.index[name]
	local rest = b.rest[i]
	local x, y, z = ((rest - rest.Position) * rot(list[1])):ToEulerAnglesYXZ()
	print(`{name}: rest \{ {r1(math.deg(x))}, {r1(math.deg(y))}, {r1(math.deg(z))} \}`)
end
