--!nocheck
-- Plays through the world on the test machine: walks in, cracks and breaks the barrier, clears waves, checks the paint.
--   rojo build default.project.json -o dist/game.rbxl && lune run tools/world/bake dist/game.rbxl && lune run tools/world/play
local Harness = require("../../tests/harness")
local roblox = require("@lune/roblox")
local Vector3 = roblox.Vector3
local Paint = require("./load")("src/shared/Looks/Areas/Paint")

-- the sun as G3D, and so Roblox, moves it: up in +x at 6, over the top at 12, down in -x at 18
local function sun(light, turn)
	local a = light.ClockTime / 24 * 2 * math.pi + turn
	local lean = math.rad(light.GeographicLatitude)
	return Vector3.new(math.sin(a) * math.cos(lean), -math.cos(a) * math.cos(lean), math.sin(lean))
end
roblox.implementMethod("Lighting", "GetSunDirection", function(self)
	return sun(self, 0)
end)
roblox.implementMethod("Lighting", "GetMoonDirection", function(self)
	return sun(self, math.pi)
end)

local sim = Harness.server()
local player = sim:join("Tester", 101)
sim:run(1)
local client = Harness.client(sim, player)
sim:run(1)
local World = client("World")
local place = sim.game
local model = place:GetService("Workspace").World
local function tally(id, percent)
	local right, wrong = 0, 0
	for _, group in model[id]:GetDescendants() do
		local at = if group:IsA("Model") then group:GetAttribute("At") else nil
		if at and at > 0 then
			for _, part in group:GetChildren() do
				local slot, hex, mat = string.match(part.Name, "^(%w+) (%x+) ?(%w*)")
				if hex and part:IsA("BasePart") then
					local whole = roblox.Color3.fromHex(hex)
					local want = if at > percent then Paint.blank(slot, whole) elseif mat == "neon" then Paint.glow(whole) else whole
					local c = part.Color
					if slot == "pane" and at <= percent and part.Material == roblox.Enum.Material.Neon then
						want = Paint.LIT
					end
					if math.abs(c.R - want.R) + math.abs(c.G - want.G) + math.abs(c.B - want.B) < 0.02 then
						right += 1
					else
						wrong += 1
					end
				end
			end
		end
	end
	print(`{id} at {percent}%: {right} parts painted right, {wrong} wrong`)
	return wrong
end

-- the life of a place: things in the wind, people, and how both change on a weak phone
local Motion, Folk = sim:need("ReplicatedStorage/Shared/Looks/Areas/Motion"), sim:need("ReplicatedStorage/Shared/Looks/Areas/Folk")
local function life(id)
	local near, all = Motion.count()
	print(`{id}: {near} of {all} things move, {Folk.count()} people about`)
	assert(near > 20 and Folk.count() > 3, id .. " stands still")
end
life("chimewick")

tally("chimewick", 0)
local before = os.clock()
World.colour("chimewick", 50, Vector3.new(0, 0, -60))
sim:run(8)
print(`one wave and 8 seconds of game took {string.format("%.2f", os.clock() - before)} s of work`)
assert(tally("chimewick", 50) == 0, "the wave left parts unpainted")
World.colour("chimewick", 100, Vector3.new(0, 0, -175))
sim:run(8)
assert(tally("chimewick", 100) == 0, "the last wave left parts unpainted")
World.colour("chimewick", 0)
assert(tally("chimewick", 0) == 0, "a rebirth should blank the page")
-- every other finished area: walk in, paint it, look for mistakes
local Content = client("State") and require("./load")("src/shared/Content")
for _, area in Content.areas do
	if area.id ~= "chimewick" and model:FindFirstChild(area.id) and model[area.id]:FindFirstChild("Main") then
		player.Character.HumanoidRootPart.CFrame = roblox.CFrame.new(area.origin.x, 4, area.origin.z + 70)
		sim:run(1)
		World.colour(area.id, 100, Vector3.new(area.origin.x, 0, area.origin.z - 60))
		sim:run(8)
		assert(tally(area.id, 100) == 0, area.id .. " left parts unpainted")
		life(area.id)
		World.colour(area.id, 0)
	end
end
player.Character.HumanoidRootPart.CFrame = roblox.CFrame.new(0, 4, 70)
sim:run(1)

-- the presets
local light = place:GetService("Lighting")
local function lit()
	local n = 0
	for _, d in model.chimewick:GetDescendants() do
		n += if string.sub(d.Name, 1, 5) == "pane " and d.Material == roblox.Enum.Material.Neon then 1 else 0
	end
	return n
end
for _, preset in { "day", "sunset", "night", "" } do
	World.light(preset)
	sim:run(4)
	print(`{if preset == "" then "own light" else preset}: clock {string.format("%.1f", light.ClockTime)}, brightness {string.format("%.1f", light.Brightness)}, {lit()} lit windows`)
end
print(`game errors: {#sim.errors}`)
for i = 1, math.min(5, #sim.errors) do
	print(sim.errors[i])
end
