--!nocheck
-- The start of a new player, played the way a person does it: they read, choose, fight, follow the gold line, make their
-- first beast with their own fingers and break the first barrier. Prints when each of these happens, counted from the
-- moment the game stands. Usage: tools/bin/lune run tests/first
local Harness = require("./harness")
local roblox = require("@lune/roblox")
local Sim = require("../tools/lune/sim")
local Enum = roblox.Enum
local check, done = Harness.checks("first")

local READ, TAP, PACE, STEP = 2.5, 0.8, 16, 0.1 -- seconds to look at a new page, between two presses, studs a second
local TEACH = 1.6 -- seconds until a new player has understood a lesson and presses

local sim = Harness.server({ strict = false, opening = true })
local player = sim:join("Newcomer", 88)
local get = Harness.client(sim, player)
local State, Actions, Run = get("State"), get("Actions"), get("RunView")
local Input, Tempo = get("Input"), get("Tempo")
local waiting = nil -- what the player is about to do
local UI = sim:need("StarterPlayer/StarterPlayerScripts/Client/UI")
local Library = sim:need("StarterPlayer/StarterPlayerScripts/Client/Library")
local V3, CF = sim.env.Vector3, sim.env.CFrame

local clock, marks = 0, {}
local function mark(name)
	if not marks[name] then
		marks[name] = clock
		print(string.format("  %5.1f s  %s", clock, name))
	end
end

-- Roblox's chart of new players only makes sense if its steps are reached one after the other
local People = sim:need("ServerScriptService/Server/Systems/People")
local reached = 0
local function steps(want, name)
	local stats = People.get(player).profile.stats
	local most, gap = 0, nil
	for i = 1, 20 do
		if stats["step" .. i] then
			most = i
			gap = gap or (if i > 1 and not stats["step" .. (i - 1)] then i - 1 else nil)
		end
	end
	check(`Roblox's chart is at step {want} {name}`, most == want and not gap and most >= reached, `{most}, missing {gap}`)
	reached = most
end

local function pass(seconds, until_)
	local stop = clock + seconds
	while clock < stop - 0.01 and not (until_ and until_()) do
		sim:run(STEP)
		clock += STEP
		if waiting then
			waiting()
		end
	end
	return until_ == nil or until_()
end

local function button(name, under)
	for _, item in (under or player:FindFirstChild("PlayerGui")):GetDescendants() do
		if item:IsA("TextButton") and item.Name == name then
			return item
		end
	end
	return nil
end

local function press(item, event)
	if not item then
		return
	end
	Sim.signalOf(item, event or "Activated"):Fire({
		UserInputType = Enum.UserInputType.Touch, UserInputState = Enum.UserInputState.Begin, KeyCode = Enum.KeyCode.F15,
		Position = V3.new(400, 300, 0),
	})
end

-- a strip opens with one tap, its gold button takes it
local function choose(name)
	if pass(30, function()
		return button(name) ~= nil
	end) then
		mark(`the choice with {name} is on the screen`)
		pass(READ)
		press(button(name))
		pass(TAP)
		press(button("Gold", button(name).Parent))
	end
end

local function root()
	return player.Character and player.Character:FindFirstChild("HumanoidRootPart")
end

-- walks in a straight line until it is `near`
local function walk(to, near)
	while root() do
		local here = root().CFrame.Position
		local way = V3.new(to.X - here.X, 0, to.Z - here.Z)
		if way.Magnitude <= near then
			return
		end
		local pos = here + way.Unit * math.min(way.Magnitude, PACE * STEP)
		root().CFrame = CF.lookAt(pos, pos + way.Unit)
		pass(STEP)
	end
end

-- where a prompt with this Go stands in the lobby
local function sign(go)
	for _, item in sim.game:GetService("Workspace"):GetDescendants() do
		if item:IsA("ProximityPrompt") and item:GetAttribute("Go") == go then
			return item.Parent.CFrame.Position
		end
	end
	return nil
end

Run.on("cast", function(e)
	if e.own ~= false then
		mark("first spell")
	end
end)

-- 1. grimoire, the first fight with its three lessons, clan. Every lesson is read, then its button is pressed
local lessons, slowest, least = {}, 1, 1
Run.on("lesson", function(e)
	if e.step then
		table.insert(lessons, e.step)
		mark("lesson: " .. e.step)
		local slot, at = e.slot, clock + TEACH
		waiting = function()
			if clock >= at then
				waiting = nil
				player.Character:FindFirstChildOfClass("Humanoid").MoveDirection = V3.zero
				Input.press(slot)
				Input.release(slot)
			end
		end
	end
end)
Run.on("miss", function(e)
	if e.perfect then
		mark("a perfect dodge")
	end
end)
Run.on("opened", function()
	mark("the first fight is won")
end)
choose("Fire")
check("the first fight begins", pass(5, function()
	return Run.phase == "fight"
end))
mark("the first fight begins")
check("it ends by itself", pass(100, function()
	slowest, least = math.min(slowest, Tempo.rate), math.min(least, Run.me.hp / Run.me.max)
	return Run.phase == "hub"
end), Run.phase)
mark("back in the lobby")
check("attack, dash and ultimate, one after the other", table.concat(lessons, " ") == "attack dash ultimate", table.concat(lessons, " "))
check("the world was slow meanwhile and runs as usual again", slowest < 0.3 and Tempo.rate == 1 and Tempo.lag() == 0, `{slowest} {Tempo.rate} {Tempo.lag()}`)
check("the player was never close to falling", least >= 0.3, string.format("%.2f", least))
check("the dash was a perfect one", marks["a perfect dodge"] ~= nil)
check("longer than before, but no more than a minute", clock - marks["the first fight begins"] > 20 and clock - marks["the first fight begins"] < 60, clock - marks["the first fight begins"])
steps(3, "after the opening fight")
local clan = sim:need("ReplicatedStorage/Shared/Content").clans[1].name
choose(clan)
check("the clan is chosen", pass(5, function()
	return State.view.clan ~= ""
end))
mark("clan chosen")
steps(4, "after the clan")

-- 2. along the gold line to the forge
local forge = sign("forge")
check("the forge stands in the lobby", forge ~= nil)
check("the gold line leads there", State.view.goal.go == "forge", State.view.goal.go)
if forge then
	walk(forge, 7)
end
mark("at the forge")
pass(TAP)
sim:spawn(function()
	UI.visit("forge")
end)
pass(READ)
for _ = 1, 4 do
	local emblem = button("Paper Scrap")
	check("an emblem lies on the ledge", emblem ~= nil)
	if emblem then
		press(emblem)
	end
	pass(TAP)
end
pass(1)
press(button("Gold"), "InputBegan") -- hold to light the fire
pass(1.4)
press(button("Gold"), "InputEnded")
check("the forge takes the emblems", pass(5, function()
	return (State.view.forges or 0) > 0
end))
mark("the forge takes the emblems")
pass(90, function()
	local catch = button("Tap")
	if catch and math.floor(clock / STEP + 0.5) % 4 == 0 then
		press(catch, "InputBegan")
	end
	return next(State.view.beasts) ~= nil and not Library.busy()
end)
check("the first beast is born", next(State.view.beasts) ~= nil)
mark("first beast")
steps(5, "after the first beast")
print(`           {next(State.view.beasts)}`)

-- 3. to the barrier
check("the forge closes by itself", pass(6, function()
	return not UI.isOpen()
end))

-- wherever the player looked from before: the forge never leaves the camera under the roof of the smithy
local home = sim.env.workspace:FindFirstChild("World") and sim.env.workspace.World:FindFirstChild("chimewick")
local smithy = home and home:FindFirstChild("Spots") and home.Spots:FindFirstChild("forge")
check("the smithy has its sign", smithy ~= nil)
if smithy then
	local camera, CF, KIND = sim.env.workspace.CurrentCamera, sim.env.CFrame, sim.env.Enum.CameraType
	local body = player.Character.HumanoidRootPart
	local usual, turned, most = camera.CFrame, 0, 0
	for _, side in { -9, 0, 9 } do
		body.CFrame = smithy.CFrame * CF.new(side, -2, -9)
		local head = body.CFrame.Position + V3.new(0, 1.5, 0)
		for turn = 0, 345, 15 do
			camera.CameraType = KIND.Scriptable
			pass(0.1)
			local look = (CF.Angles(0, math.rad(turn), 0) * CF.Angles(math.rad(-18), 0, 0)).LookVector
			local was = head - look * 26
			camera.CFrame, camera.CameraType = CF.lookAt(was, head), KIND.Custom
			pass(0.1)
			local now = camera.CFrame.Position
			local out = (was - smithy.CFrame.Position):Dot(smithy.CFrame.LookVector) > 7
			check("outside it stays, inside it moves out", if out then (now - was).Magnitude < 0.1 else (now - smithy.CFrame.Position):Dot(smithy.CFrame.LookVector) > 6.9, `{side} {turn} {out}`)
			check("still the same distance", math.abs((now - head).Magnitude - 26) < 0.1, (now - head).Magnitude)
			turned += if out then 0 else 1
		end
	end
	check("some of them had to move", turned > 20 and turned < 50, turned)
	camera.CFrame = usual
end

local gate = V3.new(0, 0, 24)
walk(gate, 3)
pass(10, function()
	return Run.phase == "gate"
end)
mark("at the first barrier")
for _ = 1, 20 do
	if Run.phase ~= "gate" then
		break
	end
	local front = Run.front()
	if front then
		walk(front, 5)
	end
	pass(TAP)
end
check("the first barrier breaks", Run.phase == "fight", Run.phase)
mark("first barrier broken")
pass(TAP)
steps(6, "after the first barrier")
check("no errors", #sim.errors == 0, sim.errors[1])

check("first spell within 20 seconds", (marks["first spell"] or 999) < 20, marks["first spell"])
check("first beast within 3 minutes", (marks["first beast"] or 999) < 180, marks["first beast"])
print(string.format("  first spell %.0f s, first beast %.0f s, first barrier %.0f s", marks["first spell"] or -1, marks["first beast"] or -1, marks["first barrier broken"] or -1))
done()
