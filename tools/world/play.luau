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
player.Character.HumanoidRootPart.Position = Vector3.new(0, 4, 70) -- Lune does not work this one out from the CFrame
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
					local want = Paint.of(slot, whole, mat, at <= percent)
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
	-- a slow test machine counts as a weak phone, which shows every third person
	assert(near > 20 and Folk.count() >= 3, id .. " stands still")
end
life("chimewick")

-- a new player has no save for any land yet and still sees each of them in its start colour
local START = require("./load")("src/shared/Config").World.colour
assert(tally("chimewick", START) == 0, "a new player sees the first land without its start colour")
World.colour("chimewick", 0)
assert(tally("chimewick", 0) == 0, "the page cannot be blanked")
local before = os.clock()
World.colour("chimewick", 50, Vector3.new(0, 0, -60))
sim:run(8)
print(`one wave and 8 seconds of game took {string.format("%.2f", os.clock() - before)} s of work`)
assert(tally("chimewick", 50) == 0, "the wave left parts unpainted")
World.colour("chimewick", 100, Vector3.new(0, 0, -175))
sim:run(8)
assert(tally("chimewick", 100) == 0, "the last wave left parts unpainted")
World.colour("chimewick", START)
assert(tally("chimewick", START) == 0, "a rebirth should take a land back to its start colour")

-- the ground: whole for a new player, white when the page is blank, and it comes back with the wave
local terrain, land = place:GetService("Workspace").Terrain, require("./load")("src/shared/Looks/Areas/chimewick").land.page
local function groundIs(whole)
	local off = 0
	for name, text in land do
		local slot, colour = string.match(text, " (%w+)$"), roblox.Color3.fromHex(string.sub(text, 1, 6))
		local want, c = if whole then colour else Paint.blank(slot, colour), terrain:GetMaterialColor(roblox.Enum.Material[name])
		off = math.max(off, math.abs(c.R - want.R) + math.abs(c.G - want.G) + math.abs(c.B - want.B))
	end
	return off < 0.02
end
sim:run(4)
assert(groundIs(true), "the ground does not have its whole colour from the start")
World.colour("chimewick", 0)
sim:run(4)
assert(groundIs(false), "the ground stays when the page is blanked")
World.colour("chimewick", 100, Vector3.new(0, 0, -60))
sim:run(4)
assert(groundIs(true), "the colour of the ground does not come back after a wave")
print("the ground goes white and gets its colour back")
World.colour("chimewick", START)
-- every other finished area: walk in, paint it, look for mistakes
local function stand(x, z)
	local root = player.Character.HumanoidRootPart
	root.CFrame = roblox.CFrame.new(x, 4, z)
	root.Position = root.CFrame.Position -- Lune does not work this out by itself
	local eye = place:GetService("Workspace").CurrentCamera
	if eye then
		eye.CFrame = roblox.CFrame.new(x, 12, z + 26)
	end
end
local Content = client("State") and require("./load")("src/shared/Content")
for _, area in Content.areas do
	if area.id ~= "chimewick" and model:FindFirstChild(area.id) and model[area.id]:FindFirstChild("Main") then
		stand(area.origin.x, area.origin.z + 70)
		sim:run(1)
		assert(tally(area.id, START) == 0, area.id .. " does not start in its start colour")
		World.colour(area.id, 100, Vector3.new(area.origin.x, 0, area.origin.z - 60))
		sim:run(8)
		assert(tally(area.id, 100) == 0, area.id .. " left parts unpainted")
		life(area.id)
		World.colour(area.id, 0)
	end
end
stand(0, 70)
sim:run(1)

-- after the first forge the camera looks through the forge hut: the hut makes room, and stands there again when nobody needs it to
local fire, smithy = model.chimewick.Spots.forgeFire.CFrame.Position, nil
for _, group in model.chimewick.Main:GetChildren() do
	for _, d in group:GetChildren() do
		if d:IsA("BasePart") and d.Material == roblox.Enum.Material.Neon and (d.CFrame.Position - fire).Magnitude < 3 then
			smithy = group
		end
	end
end
local function hut() -- how many of its pieces above the paving can be seen, of how many
	local seen, all = 0, 0
	for _, d in smithy:GetChildren() do
		if d:IsA("BasePart") and d.Transparency < 1 and d.CFrame.Position.Y > 2 then
			local set, how = pcall(function()
				return d.LocalTransparencyModifier
			end)
			seen, all = seen + (if set and how > 0.9 then 0 else 1), all + 1
		end
	end
	return seen, all
end
local front = model.chimewick.Spots.forge.CFrame * Vector3.new(0, 0, -5)
local before, pieces = hut()
stand(front.X, front.Z)
sim:run(1)
local during = hut()
stand(0, 70)
sim:run(1)
local after = hut()
print(`the forge hut: {before} of {pieces} pieces, {during} while it stands before the camera, {after} afterwards`)
assert(pieces > 10 and before == pieces and during == 0 and after == pieces, "the forge hut does not make room for the camera")
local gate, word = model.chimewick.Spots.gate_saltstair.CFrame * Vector3.new(0, 0, -7), nil
for _, d in model.chimewick.Main:GetDescendants() do
	if d:IsA("TextLabel") and d.Text == Content.area.saltstair.name then
		word = d.Parent
	end
end
stand(gate.X, gate.Z)
sim:run(1)
assert(not word.Enabled, "the name of a gate hangs in the air while the gate has made room for the camera")
stand(0, 70)
sim:run(1)
assert(word.Enabled, "the name of a gate does not come back")

-- somebody who walks right past the camera would fill the picture: they fade away and come back
local guard = place:GetService("Workspace").Folk.guard
local function solid() -- how many pieces of the guard can be seen
	local n = 0
	for _, d in guard:GetChildren() do
		local set, how = pcall(function()
			return d.LocalTransparencyModifier
		end)
		n += if set and how > 0.9 then 0 else 1
	end
	return n
end
local post = guard:GetChildren()[1].CFrame.Position
stand(post.X + 4, post.Z - 20)
sim:run(1)
local passing = solid()
stand(0, 70)
sim:run(1)
print(`a guard: {passing} of {#guard:GetChildren()} pieces right before the camera, {solid()} afterwards`)
assert(passing == 0 and solid() == #guard:GetChildren(), "people fill the picture when they stand before the camera")

-- the first fight of the game slows down for its lessons: the scenery slows down with it and goes on without a jump
local Tempo = client("Tempo")
local function drifted(rate, seconds)
	Tempo.set(place:GetService("Workspace"):GetServerTimeNow(), 0, rate)
	local was, far, most = {}, 0, 0
	for _, d in model.chimewick.Move:GetDescendants() do
		if d:IsA("BasePart") and d.Parent.Name ~= "pour" then -- what pours starts again at the top
			was[d] = d.CFrame.Position
		end
	end
	sim:run(seconds)
	for d, at in was do
		local step = (d.CFrame.Position - at).Magnitude
		far, most = far + step, math.max(most, step)
	end
	return far, most
end
local usual, furthest = drifted(1, 0.5)
local still = drifted(0, 2)
local smoke = model.chimewick:FindFirstChildWhichIsA("ParticleEmitter", true)
assert(still < usual * 0.02 and smoke.TimeScale == 0, "the scenery runs on while the fight stands still")
local _, jump = drifted(1, 0.1)
print(string.format("scenery in half a second: %.0f studs in all, %.1f while the fight stands still, no thing jumps further than %.1f afterwards", usual, still, jump))
assert(jump <= furthest and smoke.TimeScale == 1, "the scenery jumps when the fight goes on")

-- the seals: cracked, broken, mended
local Seals = sim:need("ReplicatedStorage/Shared/Looks/Areas/Seals")
local wall = model.chimewick.Barrier
local function look()
	local seen, away, all = 0, 0, 0
	for _, piece in wall:GetChildren() do
		if piece.Name == "Piece" then
			local part = piece:FindFirstChildWhichIsA("BasePart")
			all += 1
			seen += if part.LocalTransparencyModifier < 0.5 then 1 else 0
			away += if part.CFrame.Position.Z < 5 then 1 else 0
		end
	end
	return seen, away, all, wall.Wall.CanCollide
end
local me = Vector3.new(0, 4, 40)
local Path, first = sim:need("ReplicatedStorage/Shared/Rules/Path"), sim:need("ReplicatedStorage/Shared/Content").areas[1]
for n = 1, #first.rounds + 1 do
	local at = Path.wall(first, n)
	assert(World.seal(at.x, at.z), `seal {n} is missing`)
end
assert(not World.seal(0, 70), "there is no seal where players arrive")
Seals.hit(0, 15, 2, 40, me)
sim:run(0.5)
local seen, away, all, solid = look()
print(`seal cracked: {seen} of {all} pieces to be seen, solid {solid}`)
assert(seen == all and solid, "a cracked seal should still stand")
-- the player fights with their back to the seal, so the camera is behind it
stand(0, 22)
local camera = place:GetService("Workspace").CurrentCamera
camera.CFrame = roblox.CFrame.new(0, 12, -4)
sim:run(0.5)
seen, away, all, solid = look()
print(`seal between camera and player: {seen} of {all} pieces to be seen, solid {solid}`)
assert(seen == 0 and solid, "a seal in front of the camera should get out of the way")
stand(0, 40)
sim:run(0.5)
assert(look() == all, "the seal should come back once the camera is in front of it")
Seals.hit(0, 15, 3, 0, me)
sim:run(0.8)
seen, away, all, solid = look()
print(`seal broken for 0.8 s: {away} of {all} pieces have flown, solid {solid}`)
assert(away > all / 4 and not solid, "a broken seal should fly apart")
for _, low in { true, false } do -- the phone changes to light effects and back in the middle of a run
	Seals.low(low)
	seen, away, all, solid = look()
	assert(seen == 0 and not solid, "a broken seal should stay open")
end
for _, d in wall:GetDescendants() do -- what a great scene does to all it has swallowed
	if d:IsA("BasePart") and d.Transparency < 1 then
		d.LocalTransparencyModifier = 0
	end
end
Seals.hide()
assert(look() == 0, "a broken seal should not come back after a great scene")
sim:run(1.5)
seen, away = look()
print(`afterwards: {seen} pieces to be seen, {away} out of place`)
Seals.mend()
seen, away, all, solid = look()
assert(seen == all and away == 0 and solid, "a mended seal should be whole")
-- a slow connection: the wall of another place breaks before it has reached the phone
local late = model.paperwood.Barrier
local spot = late.Wall.CFrame.Position
late.Parent = nil
Seals.take(model, "paperwood", false)
assert(not Seals.hit(spot.X, spot.Z, 3, 0, me), "a wall that is not here cannot burst")
late.Parent = model.paperwood
client("RunView").area = "paperwood" -- without a fight broken walls close again at once
sim:run(1)
assert(World.seal(spot.X, spot.Z) and not late.Wall.CanCollide, "a wall that broke before it came should be open")
client("RunView").area = nil
Seals.mend()
assert(late.Wall.CanCollide, "and whole again in the next run")
Seals.take(model, "chimewick", false)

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
