--!nocheck
-- In a published game no part of the map has reached the phone yet when its scripts start, it all comes a moment later, and
-- weak phones drop what is far away and load it again. This check takes the map away, starts the phone side, gives the map
-- back, looks at the walls of every place and plays level 1: every wall has to open.
--   rojo build default.project.json -o dist/game.rbxl && lune run tools/world/bake dist/game.rbxl && lune run tools/world/late
local Harness = require("../../tests/harness")
local check, done = Harness.checks("late")

local sim = Harness.server({ flags = { IsStudio = false } })
local player = sim:join("Tester", 101)
sim:run(0.5)
local world = sim.game:GetService("Workspace").World
local V3, CF = sim.env.Vector3, sim.env.CFrame
local away = {}
local function take(thing)
	table.insert(away, { thing = thing, home = thing.Parent })
end
local rest = {} -- where every moving part of the lobby stands in the file
for _, d in world.chimewick.Move:GetDescendants() do
	if d:IsA("BasePart") then
		rest[d] = d.CFrame
	end
end
for _, area in world:GetChildren() do
	for _, group in area:GetChildren() do
		if group:IsA("Folder") then
			for _, thing in group:GetChildren() do
				take(thing)
			end
		else
			take(group) -- the seals and the floor
		end
	end
end
for _, a in away do
	a.thing.Parent = nil
end

local get = Harness.client(sim, player)
local State, Actions, Run, World = get("State"), get("Actions"), get("RunView"), get("World")
sim:run(1)
check("the phone side starts without the map", #sim.errors == 0, sim.errors[1])
check("no wall there yet", not World.seal(0, 15))
local function give(thing, home)
	thing.Parent = home
	world.DescendantAdded:Fire(thing)
	for _, d in thing:GetDescendants() do
		world.DescendantAdded:Fire(d)
	end
end
for _, a in away do
	give(a.thing, a.home)
end
sim:run(1)

-- the walls of every place are known as soon as the player stands there
local Content = sim:need("ReplicatedStorage/Shared/Content")
local hub = world.chimewick
local function stand(x, z)
	local root = player.Character.HumanoidRootPart
	root.CFrame = CF.new(x, 4, z)
	root.Position = root.CFrame.Position -- Lune does not work this out by itself
	sim:run(0.3)
end
local walls = {}
for i = #Content.openAreas, 1, -1 do -- the lobby last
	local area = Content.openAreas[i]
	stand(area.origin.x, area.origin.z + 70)
	for n = 1, 5 do
		walls[n] = world[area.id]:FindFirstChild(if n > 1 then "Barrier" .. n else "Barrier").Wall
		check(`{area.id}: wall {n} is known`, World.seal(walls[n].CFrame.Position.X, walls[n].CFrame.Position.Z))
	end
end

-- things that move leave and come back in their places
local moved, lost = 0, 0
for d, at in rest do
	moved += if (d.CFrame.Position - at.Position).Magnitude > 0.05 then 1 else 0
end
for _, thing in hub.Move:GetChildren() do
	for _, d in thing:GetDescendants() do
		world.DescendantRemoving:Fire(d)
	end
	thing.Parent = nil
end
for _, a in away do
	if a.home == hub.Move then
		for _, d in a.thing:GetDescendants() do
			if rest[d] and (d.CFrame.Position - rest[d].Position).Magnitude > 0.05 then
				lost += 1
			end
		end
		give(a.thing, a.home)
	end
end
check("scenery that moves was in motion", moved > 50, moved)
check("and finds its place again", lost == 0, lost)

-- chains hang on the gates of sealed lands only
local seen = {}
for _, lock in hub.Named:GetChildren() do
	local id = string.match(lock.Name, "^Lock_(%w+)$")
	for _, d in if id then lock:GetDescendants() else {} do
		if d:IsA("BasePart") then
			local ok, hide = pcall(function()
				return d.LocalTransparencyModifier
			end)
			seen[id] = (seen[id] or 0) + (if ok and hide > 0.5 then 0 else 1)
		end
	end
end
for id, n in seen do
	check(`chains on {id}`, (n == 0) == Content.area[id].open, n)
end

-- everything of a wall that the player can see
local function left(wall)
	local n = 0
	for _, d in wall.Parent:GetDescendants() do
		if d:IsA("BasePart") and d.Transparency < 1 then
			local ok, hide = pcall(function()
				return d.LocalTransparencyModifier
			end)
			n += if ok and hide > 0.5 then 0 else 1
		end
	end
	return n
end

-- level 1, wall by wall. A wall can close again and break once more, so only its last break counts
local broken, open, news = 0, {}, {}
local function whole(n)
	return news[n] == nil or left(walls[n]) > 0 or walls[n].CanCollide
end
Run.on("barrier", function(e)
	for n, wall in walls do
		local at = wall.CFrame.Position
		if (at - V3.new(e.x, at.Y, e.z)).Magnitude < 16 then
			news[n] = (news[n] or 0) + 1
			if e.hp <= 0 then
				local mine = news[n]
				broken += 1
				open[n] = true
				sim:spawn(function()
					sim.env.task.wait(0.3)
					check(`wall {n} lets the player through`, not wall.CanCollide)
					sim.env.task.wait(3)
					if news[n] == mine and Run.area == "chimewick" then
						check(`nothing of wall {n} is left hanging in the air`, not whole(n), left(wall))
					end
				end)
			end
		end
	end
end)
-- a weak phone at first, which changes to all effects and back in the middle of the level
sim:spawn(function()
	repeat
		sim.env.task.wait(0.1)
	until open[3]
	for _, effects in { "full", "light" } do
		Actions.setting("effects", effects)
		sim.env.task.wait(6)
		check(`wall 1 stays open with {effects} effects`, Run.area == "chimewick" and not whole(1), left(walls[1]))
	end
end)
local function walk(to)
	local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	if root then
		local here = V3.new(root.CFrame.Position.X, 0, root.CFrame.Position.Z)
		local way = V3.new(to.X, 0, to.Z) - here
		if way.Magnitude > 1 then
			local pos = here + way.Unit * math.min(way.Magnitude, 2) + V3.new(0, 3, 0)
			root.CFrame = CF.lookAt(pos, pos + way.Unit)
		end
		return (to - here).Magnitude
	end
	return math.huge
end
Actions.chooseElement("fire")
sim:run(1)
Actions.chooseClan("lanternMoths")
sim:run(1)
sim:need("StarterPlayer/StarterPlayerScripts/Client/Library").stop()
local People = sim:need("ServerScriptService/Server/Systems/People")
People.get(player).profile.might = 3e4 -- strong enough to get through, not so strong that the walls fall by themselves
People.changed(People.get(player))
Actions.setting("effects", "light")
sim:run(6)
-- Past the goal and with a close camera: the marker that hops over the goal must not stand in front of the camera
local function marker()
	local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	local front, gate = Run.front(), Run.gate
	if not root or not front then
		return
	end
	local way = (V3.new(gate.x, 0, gate.z) - V3.new(front.X, 0, front.Z)).Unit
	local pos = V3.new(front.X, 3, front.Z) + way * 8
	root.CFrame = CF.lookAt(pos, pos + way)
	local eye = sim.game:GetService("Workspace").CurrentCamera
	eye.CFrame = CF.lookAt(pos - way * 14 + V3.new(0, 6, 0), pos + V3.new(0, 2, 0))
	local big = 0
	for _ = 1, 20 do
		sim:run(0.05)
		for _, d in sim.game:GetDescendants() do
			if d.ClassName == "ConeHandleAdornment" and d.Transparency < 0.9 and d.Adornee and d.Visible then
				local at = (d.Adornee.CFrame * d.CFrame).Position
				if (V3.new(at.X, 0, at.Z) - front).Magnitude < 1 then
					big = math.max(big, d.Height / (at - eye.CFrame.Position).Magnitude)
				end
			end
		end
	end
	check("the marker over the goal does not fill the screen", big < 0.15, big)
end

local over, marked = false, false
Run.on("captain", function()
	over = true
end)
for _ = 1, 3000 do
	sim:run(0.1)
	local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	local here = if root then root.CFrame.Position else V3.zero
	if Run.phase == "hub" then
		walk(V3.new(0, 0, 24))
	elseif Run.phase == "gate" and Run.front() and not marked then
		marked = true
		marker()
	elseif Run.phase == "gate" and Run.front() then
		if walk(Run.way(here, Run.front())) < 5 or (Run.front() - V3.new(here.X, 0, here.Z)).Magnitude < 5 then
			Actions.breakWall()
		end
	elseif Run.phase == "fight" then
		walk(Run.way(here, Run.centre))
	end
	if over then
		break
	end
end
sim:run(1)
check("level 1 can be played to its end", over, `round {Run.index}, {Run.phase}`)
check("no errors", #sim.errors == 0, sim.errors[1])
local kinds = 0
for _ in open do
	kinds += 1
end
print(`  {broken} times a wall broke, {kinds} different walls`)
done()
