--!nocheck
-- What the bond with a beast does to its player (Controllers/Marks): every stage on us and on others, the moment it appears,
-- another beast, distance, first person, dying, leaving, the robe switched off, and what it costs.
-- Usage: tools/bin/lune run tests/marks
local Harness = require("./harness")
local check, done = Harness.checks("marks")

local sim = Harness.server()
local V3, CF = sim.env.Vector3, sim.env.CFrame
local me, friend = sim:join("Tester", 101), sim:join("Friend", 102)
sim:run(0.5)
local get = Harness.client(sim, me)
local Marks, Robes = get("Marks"), get("Robes")
local Scene = sim:need("StarterPlayer/StarterPlayerScripts/Client/Fx/Bond")
local clock = sim.env.os.clock

local function wear(player, beast, stage)
	player:SetAttribute("Beast", beast)
	player:SetAttribute("Bond", stage)
end
local function count(player)
	local rig = Marks.of(player)
	local n = 0
	if rig then
		for _ in rig.shell.items do
			n += 1
		end
	end
	return n
end
local function root(player)
	return player.Character and player.Character:FindFirstChild("HumanoidRootPart")
end
local function watch(at) -- the camera stands behind this place
	sim.env.workspace.CurrentCamera.CFrame = CF.new(at + V3.new(0, 7, 16), at)
end
local weak = false
get("Screen").low = function()
	return weak
end
watch(root(me).CFrame.Position)
root(friend).CFrame = CF.new(root(me).CFrame.Position + V3.new(8, 0, 0))
sim:run(1)
check("nobody wears anything without a beast", Marks.of(me) == nil and Marks.of(friend) == nil)

-- somebody who had it before we looked: no waiting
wear(friend, "overlord", 3)
sim:run(1.2)
check("a friend who has reached stage 3 long ago wears it at once", Marks.of(friend) ~= nil, count(friend))

-- our own stages, one after another, each at its moment in the scene
local played = {}
local play = Scene.play
Scene.play = function(player, beast, stage)
	table.insert(played, { stage = stage, at = clock() })
	play(player, beast, stage)
end
wear(me, "emberhound", 0)
sim:run(1.2)
check("stage 0 shows nothing", Marks.of(me) == nil)
local SHOWS = { 0.9, 1.2, 0.48, 1.75 }
local before = 0
for stage = 1, 4 do
	local old = Marks.of(me)
	me:SetAttribute("Bond", stage)
	local at
	for i = 1, 240 do
		sim:run(1 / 60, 1 / 60)
		if Marks.of(me) ~= old then
			at = clock()
			break
		end
	end
	local scene = played[#played]
	local late = at and scene and scene.stage == stage and at - scene.at
	check(`stage {stage} appears at its moment in the scene`, late and math.abs(late - SHOWS[stage]) < 0.05, late)
	check(`stage {stage} has more than the one before`, count(me) > before, `{before} then {count(me)}`)
	before = count(me)
	sim:run(1.5)
	check(`stage {stage} has painted itself on`, Marks.of(me) and Marks.of(me).shown, nil)
end
print(`parts at stage 4: {count(me)} on yourself, friend at stage 3: {count(friend)}`)

-- everything hangs on the avatar
local rig = Marks.of(me)
root(me).CFrame = CF.new(root(me).CFrame.Position + V3.new(30, 0, 0))
watch(root(me).CFrame.Position)
sim:run(0.3)
local far = 0
for _, item in rig.shell.items do
	far = math.max(far, (item.part.CFrame.Position - root(me).CFrame.Position).Magnitude)
end
check("it comes along when you walk away", far < 9, far)

-- a spell throws the wings
local calm, most = rig.pose.spring.wings[1], 0
get("Pose").onCast(me, "heavy")
for i = 1, 20 do
	sim:run(1 / 60, 1 / 60)
	most = math.max(most, rig.pose.spring.wings[1])
end
check("a spell throws the wings open", most > calm + 0.3, `{calm} then {most}`)

-- the robe off: the armour stays
me:SetAttribute("Robe", false)
sim:run(1)
check("without the robe the armour stays", Robes.of(me) == nil and Marks.of(me) ~= nil)
me:SetAttribute("Robe", true)

-- first person
local head = me.Character:FindFirstChild("Head")
head.LocalTransparencyModifier = 1
sim:run(0.2)
check("first person hides it", not Marks.of(me).shown)
head.LocalTransparencyModifier = 0
sim:run(0.2)
check("and shows it again", Marks.of(me).shown)

-- another beast has its own bond
wear(me, "puddle", 1)
sim:run(1.2)
check("another beast shows its own stage, without waiting", Marks.of(me) ~= nil and count(me) < before, count(me))
wear(me, "", 0)
sim:run(1.2)
check("no beast, no marks", Marks.of(me) == nil)

-- distance
root(friend).CFrame = CF.new(root(me).CFrame.Position + V3.new(400, 0, 0))
sim:run(1.2)
check("far away nobody wears anything", Marks.of(friend) == nil)
root(friend).CFrame = CF.new(root(me).CFrame.Position + V3.new(100, 0, 0))
sim:run(1.2)
local light = count(friend)
check("further off it is a light one", light > 0 and light <= 28, light)
root(friend).CFrame = CF.new(root(me).CFrame.Position + V3.new(12, 0, 0))
sim:run(1.2)
check("close by it is a finer one", count(friend) > light * 2, count(friend))

-- a weak phone
weak = true
sim:run(1.2)
check("a weak phone gets the light one", count(friend) == light, count(friend))
weak = false

weak = true
root(friend).CFrame = CF.new(root(me).CFrame.Position + V3.new(100, 0, 0))
sim:run(1.2)
check("and only from people close by", Marks.of(friend) == nil)
weak = false
root(friend).CFrame = CF.new(root(me).CFrame.Position + V3.new(12, 0, 0))
sim:run(1.2)

-- dying and leaving
local dead = Marks.of(friend)
friend:LoadCharacter()
sim:run(1.5)
check("a new body wears it again", Marks.of(friend) ~= nil and Marks.of(friend) ~= dead)
sim:leave(friend)
sim:run(1)
check("nothing stays of somebody who left", Marks.of(friend) == nil)
done()
