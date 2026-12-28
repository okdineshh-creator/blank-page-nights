--!nocheck
-- A devil in real fights: every attack of its with a full wave around it, the change, the ultimate, on a strong and on a weak phone.
-- Fails on any script error, on an attack that never comes, and when much of the picture finds no room on the screen.
-- Usage: tools/bin/lune run tests/beast/fight [id] [full | low] [seconds]        all checks for one beast at once: tools/beast.sh
local process = require("@lune/process")
local Harness = require("../harness")
local ID, KIND, SECONDS = process.args[1] or "overlord", process.args[2] or "full", tonumber(process.args[3]) or 40
local check, done = Harness.checks(`fight {ID} {KIND}`)

local sim = Harness.server()
local V3, CF = sim.env.Vector3, sim.env.CFrame
local me = sim:join("Tester", 101)
sim:run(0.5)
local People = sim:need("ServerScriptService/Server/Systems/People")
local Library = sim:need("ServerScriptService/Server/Systems/Library")
local Pay = sim:need("ServerScriptService/Server/Systems/Pay")
local Content = sim:need("ReplicatedStorage/Shared/Content")
local Depth = sim:need("ReplicatedStorage/Shared/Kit").Depth
local get = Harness.client(sim, me)
local Pose, Stage, Painter, Screen, Run, Actions = get("Pose"), get("Stage"), get("Painter"), get("Screen"), get("RunView"), get("Actions")
local Fx = sim:need("StarterPlayer/StarterPlayerScripts/Client/Fx")

local person = People.get(me)
local f = person.profile
for book, info in Content.book do
	if info.element == "fire" then
		Pay.book(f, book)
		f.book, f.element, f.clan = book, "fire", "lanternMoths"
		break
	end
end
f.settings.tutorial = "done"
Library.giveBeast(person, ID, "bright")
f.beast = ID
People.changed(person, true)
sim:run(0.5)
Actions.cheat("level", "20")
Actions.cheat("power", "50000")
Screen.low = function() -- the test phone counts as a weak one, so both are said here
	return KIND == "low"
end
sim:run(1.5)

-- what was drawn, and what found no room
local plays, lost, order, latest, since = {}, {}, {}, "-", 0
local play, scenes = Fx.play, 0
Fx.play = function(id, c, scene)
	-- Stage passes its actual timeline here even when a smaller ultimate leaves the camera with the player.
	if id == ID .. ".ultimate" and scene and not c.short then
		scenes += 1
	end
	plays[id] = (plays[id] or 0) + 1
	if string.find(id, `^{ID}%.`) then
		latest, since = id, sim.now
		table.insert(order, id)
	end
	return play(id, c, scene)
end

local function root()
	return me.Character and me.Character:FindFirstChild("HumanoidRootPart")
end
root().CFrame = CF.new(0, 3, 30)
Actions.cheat("go", "14")
local fighting = false
for _ = 1, 400 do
	sim:run(0.1)
	if Run.phase == "gate" and Run.front() then
		local front = Run.front()
		root().CFrame = CF.lookAt(V3.new(front.X, 3, front.Z), V3.new(front.X, 3, front.Z + 5))
	elseif Run.phase == "fight" then
		fighting = true
		break
	end
end
check("a wave comes", fighting, Run.phase)

local most, foes, missed, frames, heavy, slow = 0, 0, Painter.missed, 0, 0, {}
local drawn, without = 0, 0 -- pieces of all pictures, and those that found no room
local function look()
	most = math.max(most, Painter.count())
	drawn += select(2, Painter.count())
	if Painter.missed > missed then
		local what = if Stage.busy() then latest .. " scene" else latest
		lost[what] = (lost[what] or 0) + Painter.missed - missed
		without += Painter.missed - missed
		missed = Painter.missed
	end
end
-- nobody dies, so that the wave stays as large as it is
local function hold()
	local run = person.run
	local fight = run and run.fight
	if not fight then
		return nil
	end
	local n = 0
	for _, foe in fight.foes do
		foe.max, foe.hp = 1e12, 1e12
		n += 1
	end
	foes = math.max(foes, n)
	for _, one in fight.fighters do
		one.hp = one.max
		one.safeUntil = math.huge
	end
	return fight
end
local function near()
	local at = root().CFrame.Position
	if (Run.centre - at).Magnitude > 20 then
		root().CFrame = CF.lookAt(V3.new(Run.centre.X, 3, Run.centre.Z - 8), V3.new(Run.centre.X, 3, Run.centre.Z + 9))
	end
end
local function go(seconds, each)
	local left = seconds
	while left > 0 do
		local before = os.clock()
		sim:run(1 / 30, 1 / 30)
		local took = os.clock() - before
		frames += 1
		heavy += took
		if not slow[latest] or took > slow[latest].took then
			slow[latest] = { took = took, at = sim.now - since }
		end
		left -= 1 / 30
		look()
		hold()
		near()
		if each then
			each()
		end
	end
end

go(SECONDS, function()
	local fight = person.run and person.run.fight
	if fight then
		local one = next(fight.fighters)
		if one and frames % 90 == 45 then
			fight.fighters[one].ready.special = 0
			Actions.cast("special")
		end
	end
end)
local cameraTakes = 0
for _ = 1, 2 do
	local fight = person.run and person.run.fight
	local one = fight and next(fight.fighters)
	if one then
		fight.fighters[one].ready.ultimate = 0
		fight.fighters[one].busyUntil = 0
		Actions.cast("ultimate")
	end
	local busy = false
	go(math.max(9, Depth.of(`{ID}.ultimate`).hold + 2), function() -- some scenes are longer than others
		busy = busy or Stage.busy()
	end)
	cameraTakes += if busy then 1 else 0
end
check("the ultimate plays its scene", scenes > 0, scenes)
check("the camera matches the ultimate's depth", (cameraTakes > 0) == Depth.of(ID .. ".ultimate").camera, cameraTakes)

local info = Content.beast[ID]
local want = {}
for _, one in { info.basic, info.special } do
	want[one.fx or one.id] = true
end
for _, one in info.chain or {} do
	want[one.fx or one.id] = true
end
for id in want do
	check(`it uses {id}`, (plays[id] or 0) > 0, plays[id])
end
-- this machine draws slowly, so the game allows itself the fewest pieces here: a little may be missing, never much
local share = without / math.max(1, drawn + without)
local worst = {}
for what, n in lost do
	table.insert(worst, { what, n })
end
table.sort(worst, function(a, b)
	return a[2] > b[2]
end)
check("most of the picture finds room", share < 0.15, string.format("%.0f %% is missing, most of it in %s", share * 100, if worst[1] then worst[1][1] else "-"))
check("no errors", #sim.errors == 0, sim.errors[1])
print(`  {foes} enemies at once, {most} pieces made, {frames} pictures, {math.floor(heavy / frames * 1e4) / 10} ms each here`)
local list = {}
for id, n in plays do
	if string.find(id, `^{ID}%.`) then
		table.insert(list, `{id} x{n}`)
	end
end
table.sort(list)
print("  " .. table.concat(list, ", "))
local slowest = {}
for id, one in slow do
	table.insert(slowest, { id, one.took, one.at })
end
table.sort(slowest, function(a, b)
	return a[2] > b[2]
end)
for i = 1, math.min(4, #slowest) do
	print(string.format("  slowest picture during %s: %.0f ms, %.1f s after it began", slowest[i][1], slowest[i][2] * 1000, slowest[i][3]))
end
done()
