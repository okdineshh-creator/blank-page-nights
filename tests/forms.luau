--!nocheck
-- Devils with two bodies: the Kid in peace, the Adult for the whole fight, and every way a change can be cut short.
-- Usage: tools/bin/lune run tests/forms [run | cut]   run = a real run from the lobby and home again, cut = every interruption
local process = require("@lune/process")
local Harness = require("./harness")
local part = process.args[1]
local check, done = Harness.checks("forms")

local sim = Harness.server()
local V3, CF = sim.env.Vector3, sim.env.CFrame
local me, friend = sim:join("Tester", 101), sim:join("Friend", 102)
sim:run(0.5)
local People = sim:need("ServerScriptService/Server/Systems/People")
local Library = sim:need("ServerScriptService/Server/Systems/Library")
local Server = sim:need("ServerScriptService/Server/Systems/Forms")
local Pay = sim:need("ServerScriptService/Server/Systems/Pay")
local Content = sim:need("ReplicatedStorage/Shared/Content")
local get = Harness.client(sim, me)
local Forms, Pose, Stage, Painter, Screen, Run, Actions = get("Forms"), get("Pose"), get("Stage"), get("Painter"), get("Screen"), get("RunView"), get("Actions")
local T = sim:need("ReplicatedStorage/Shared/Kit").Change.Times
local ID = "overlord"

local function give(player, id)
	local person = People.get(player)
	local f = person.profile
	if f.book == "" then
		for book, info in Content.book do
			if info.element == "fire" then
				Pay.book(f, book)
				f.book, f.element, f.clan = book, "fire", "lanternMoths"
				break
			end
		end
	end
	f.settings.tutorial = "done"
	Library.giveBeast(person, id, "bright")
	f.beast = id
	People.changed(person, true)
	return person
end

-- the friend's form is set by hand here, ours comes from the real server
local look = Server.look
local byHand = false
Server.look = function(person)
	if not (byHand and person.player == friend) then
		look(person)
	end
end

local function rig(player)
	return Pose.info(player).rig
end
local function form(player)
	return player:GetAttribute("Form")
end
local function seen(player) -- which bodies can be seen
	local r = rig(player)
	local kid, adult = r.kid ~= nil and r.kid.shown, r.adult ~= nil and r.adult.shown
	return (if kid then "kid" else "") .. (if adult then "adult" else "")
end
local function root(player)
	return player.Character and player.Character:FindFirstChild("HumanoidRootPart")
end

if not Server.has(ID) then
	print("forms: the Kids are not there yet, nothing to check")
	process.exit(0)
end
give(me, ID)
give(friend, ID)
sim:run(1)
check("the server knows two bodies", Server.has(ID) and not Server.has("emberhound") and not Server.has(""))
check("in the lobby both are Kids", form(me) == "kid" and form(friend) == "kid", `{form(me)} {form(friend)}`)
check("the phone shows the Kid only", seen(me) == "kid" and seen(friend) == "kid", `{seen(me)} {seen(friend)}`)
local kidAt, bodyAt = rig(me).kidAt.Position, root(me).CFrame
local rel = bodyAt:PointToObjectSpace(kidAt)
check("it floats behind the right shoulder", rel.X > 1 and rel.X < 4.5 and rel.Z > 0 and rel.Z < 5 and rel.Y > -2 and rel.Y < 1.5, tostring(rel))
check("nobody lost a drawing", Painter.missed == 0)

-- ───── the real thing: our own run ─────
if part ~= "cut" then
root(me).CFrame = CF.new(0, 3, 30)
local function walkIn()
	for _ = 1, 100 do
		sim:run(0.1)
		if Run.phase == "hub" then
			root(me).CFrame = CF.lookAt(V3.new(0, 3, math.max(24, root(me).CFrame.Position.Z - 2)), V3.new(0, 3, 0))
		elseif Run.phase == "gate" and Run.front() then
			return true
		end
	end
	return false
end
check("a run starts", walkIn())
check("still a Kid before the first blow", form(me) == "kid", form(me))
local front = Run.front()
root(me).CFrame = CF.lookAt(V3.new(front.X, 3, front.Z), V3.new(front.X, 3, front.Z + 5))
local person = People.get(me)
local attacks, held, sawScene, sawBoth = {}, 0, false, false
local cast = Pose.cast
Pose.cast = function(player, source, attack, c)
	if player == me and source == "beast" then
		table.insert(attacks, sim.now)
	end
	return cast(player, source, attack, c)
end
local began
for _ = 1, 400 do
	sim:run(1 / 60, 1 / 60)
	if form(me) == "adult" and not began then
		began = sim.now
	end
	if Stage.busy() then
		sawScene = true
		held += 1 / 60
	end
	sawBoth = sawBoth or seen(me) == "kidadult"
	if began and sim.now > began + 4 then
		break
	end
end
check("the first blow turns it into the Adult", began ~= nil and rig(me).form == "adult" and rig(me).turn == nil, rig(me).form)
check("our camera goes along and comes back", sawScene and held > 2 and held < 2.9 and not Stage.busy(), held)
check("never both bodies at once", not sawBoth)
check("only the Adult is there now", seen(me) == "adult", seen(me))
check("its first blow waits until it stands", attacks[1] == nil or attacks[1] >= began + 2.2, attacks[1] and attacks[1] - began)
-- where it wants to stand: in a fight it runs off to strike, so its own place would only tell where the foe was
local eye, beside = sim.camera.CFrame, root(me).CFrame:VectorToWorldSpace(rig(me):spot())
local right, ahead = beside:Dot(eye.RightVector), beside:Dot(V3.new(eye.LookVector.X, 0, eye.LookVector.Z).Unit)
check("it stands on the right of the picture, not in the lens", right > 4 and ahead > -3 and V3.new(beside.X, 0, beside.Z).Magnitude < 14, `{right} {ahead}`)

-- the whole fight and the pause at the next wall
local paused, changes, was = false, 0, "adult"
for _ = 1, 1200 do
	sim:run(0.1)
	if rig(me).form ~= was then
		was = rig(me).form
		changes += 1
	end
	if person.run and person.run.info and person.run.phase == "gate" then
		paused = true
		break
	end
	if Run.phase == "fight" and (Run.centre - root(me).CFrame.Position).Magnitude > 24 then
		root(me).CFrame = CF.lookAt(V3.new(Run.centre.X, 3, Run.centre.Z), V3.new(Run.centre.X, 3, Run.centre.Z + 9))
	end
end
check("a wave is won", paused, person.run and person.run.phase)
sim:run(1.5)
check("Adult through the fight and at the next wall", changes == 0 and form(me) == "adult" and seen(me) == "adult", changes)
check("it strikes as the Adult", #attacks > 0, #attacks)
Actions.leave()
sim:run(0.5)
check("home: the server says Kid", form(me) == "kid", form(me))
sim:run(T.back + 0.8)
check("it has changed back in the lobby", rig(me).form == "kid" and seen(me) == "kid" and rig(me).turn == nil, seen(me))
sim:run(1.2) -- it flies home from the fight
check("and floats at its player again", (rig(me).kidAt.Position - root(me).CFrame.Position).Magnitude < 7, (rig(me).kidAt.Position - root(me).CFrame.Position).Magnitude)

end

-- ───── every way to be interrupted, on somebody else's devil and on ours ─────
if part == "run" then
	check("no errors", #sim.errors == 0, sim.errors[1])
	done()
end
byHand = true
local function quiet(title, player, want)
	sim:run(T.back + T.cool + 0.5)
	local _, changing = Forms.count()
	local r = rig(player)
	check(`{title}: ends well`, changing == 0 and r.form == want and seen(player) == want and #r.cooling == 0 and not Stage.busy(), `{changing} {r.form} {seen(player)} {#r.cooling}`)
end
local function set(value)
	friend:SetAttribute("Form", value)
end
root(friend).CFrame = root(me).CFrame * CF.new(6, 0, -14)
sim:run(1)
check("the friend is a Kid", seen(friend) == "kid")

set("adult")
local others = false
for _ = 1, 30 do
	sim:run(0.1)
	others = others or Stage.busy()
end
check("somebody else's change leaves our camera alone", not others)
quiet("change", friend, "adult")
set("kid")
quiet("change back", friend, "kid")
for _, at in { 0.2, 0.7, 1.1, 1.4, 2.2 } do
	set("adult")
	sim:run(at)
	set("kid")
	quiet(`called off at {at}`, friend, "kid")
end
set("adult")
sim:run(4)
for _, at in { 0.2, 0.7, 1 } do
	set("kid")
	sim:run(at)
	set("adult")
	quiet(`fights again {at} into the way back`, friend, "adult")
end
for _, at in { 0.5, 1.2, 1.8 } do
	set("kid")
	sim:run(3)
	set("adult")
	sim:run(at)
	root(friend).CFrame = CF.new(root(friend).CFrame.Position + V3.new(if at == 1.2 then -120 else 120, 0, 0))
	quiet(`taken elsewhere at {at}`, friend, "adult")
	root(friend).CFrame = root(me).CFrame * CF.new(6, 0, -14)
	sim:run(1)
end
-- swapped for another beast, and back
for _, at in { 0.5, 1.3, 2 } do
	set("kid")
	sim:run(3)
	set("adult")
	sim:run(at)
	give(friend, "emberhound")
	sim:run(0.5)
	check(`swapped at {at}: the other beast is there`, Pose.info(friend).beast == "emberhound" and Forms.count() == 1)
	give(friend, ID)
	quiet(`swapped back at {at}`, friend, "adult")
end
-- dies and gets a new body
set("kid")
sim:run(3)
set("adult")
sim:run(0.6)
local old = friend.Character
friend.Character = nil
sim:run(1)
friend.Character = old
quiet("without a body for a second", friend, "adult")

-- weak phone, no flashes
Screen.low, Screen.calm = function()
	return true
end, function()
	return true
end
sim:run(1.5)
set("kid")
quiet("weak phone, back", friend, "kid")
set("adult")
quiet("weak phone, change", friend, "adult")

-- leaves in the middle
set("kid")
sim:run(3)
set("adult")
sim:run(1.3)
sim:leave(friend)
sim:run(3)
check("gone in the middle: nothing is left of it", Forms.count() == 1, Forms.count())

-- ours, cut short while it has the camera
Server.look = function() end
me:SetAttribute("Form", "adult")
sim:run(0.8)
check("our scene runs", Stage.busy())
root(me).CFrame = CF.new(root(me).CFrame.Position + V3.new(0, 0, 200))
sim:run(0.6)
check("taken elsewhere: the camera is ours again", not Stage.busy())
quiet("ours taken elsewhere", me, "adult")
me:SetAttribute("Form", "kid")
sim:run(4)
me:SetAttribute("Form", "adult")
sim:run(0.8)
give(me, "emberhound")
sim:run(0.8)
check("ours swapped: the camera is ours again", not Stage.busy() and Forms.count() == 0, Forms.count())

check("no errors", #sim.errors == 0, sim.errors[1])
done()
