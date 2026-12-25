--!nocheck
-- Twenty players with devils in one place: all change at once, all strike, some leave or lose their body in the middle, all go back.
-- And our own fall in the middle of our own change.
-- Usage: tools/bin/lune run tests/beast/crowd [crowd | fall] [full | low] [ids of the devils, with commas]
local process = require("@lune/process")
local Harness = require("../harness")
local PART, KIND = process.args[1] or "crowd", process.args[2] or "full"
local check, done = Harness.checks(`{PART} {KIND}`)
local sim = Harness.server()
local V3, CF = sim.env.Vector3, sim.env.CFrame
local MANY = if PART == "crowd" then 20 else 1
local players = {}
for i = 1, MANY do
	players[i] = sim:join("Player" .. i, 100 + i)
end
sim:run(0.5)
local me = players[1]
local People = sim:need("ServerScriptService/Server/Systems/People")
local Library = sim:need("ServerScriptService/Server/Systems/Library")
local Server = sim:need("ServerScriptService/Server/Systems/Forms")
local Pay = sim:need("ServerScriptService/Server/Systems/Pay")
local Link = sim:need("ServerScriptService/Server/Systems/Link")
local Content = sim:need("ReplicatedStorage/Shared/Content")
local get = Harness.client(sim, me)
local Forms, Pose, Stage, Painter, Screen, Run, Actions = get("Forms"), get("Pose"), get("Stage"), get("Painter"), get("Screen"), get("RunView"), get("Actions")
local IDS = string.split(process.args[3] or "overlord,naberius", ",")
if KIND == "low" then
	Screen.low = function()
		return true
	end
end
local devil = {}
for i, p in players do
	local person = People.get(p)
	local f = person.profile
	for book, info in Content.book do
		if info.element == "fire" then
			Pay.book(f, book)
			f.book, f.element, f.clan = book, "fire", "lanternMoths"
			break
		end
	end
	f.settings.tutorial = "done"
	devil[p] = IDS[i % #IDS + 1]
	Library.giveBeast(person, devil[p], "bright")
	f.beast = devil[p]
	People.changed(person, true)
end
local function root(p)
	return p.Character and p.Character:FindFirstChild("HumanoidRootPart")
end
local worst, sum, frames, most = 0, 0, 0, 0
local function go(seconds, each)
	for _ = 1, math.floor(seconds * 30) do
		local t = os.clock()
		sim:run(1 / 30, 1 / 30)
		local took = os.clock() - t
		worst, sum, frames, most = math.max(worst, took), sum + took, frames + 1, math.max(most, Painter.count())
		if each then
			each()
		end
	end
end
local function seen(p)
	local info = Pose.info(p)
	local r = info and info.rig
	if not r then
		return "nothing"
	end
	local kid, adult = r.kid ~= nil and r.kid.shown, r.adult ~= nil and r.adult.shown
	return (if kid then "kid" else "") .. (if adult then "adult" else "")
end
local function all(want, list)
	local n, other = 0, {}
	for _, p in list do
		if seen(p) == want then
			n += 1
		else
			other[seen(p)] = (other[seen(p)] or 0) + 1
		end
	end
	local says = {}
	for k, c in other do
		table.insert(says, `{c} "{k}"`)
	end
	return n == #list, `{n} of {#list}, {table.concat(says, " ")}`
end

if PART == "crowd" then
	local look = Server.look
	Server.look = function(person) -- the others' bodies are set by hand
		if person.player == me then
			look(person)
		end
	end
	local others = {}
	for i = 2, MANY do
		table.insert(others, players[i])
		local a = (i - 2) / (MANY - 1) * math.pi * 2
		root(players[i]).CFrame = root(me).CFrame * CF.new(math.sin(a) * (10 + i % 3 * 9), 0, -18 + math.cos(a) * (10 + i % 3 * 9))
	end
	sim:run(1.5)
	check("everybody has a Kid", all("kid", others))
	local function form(value, list)
		for _, p in list do
			p:SetAttribute("Form", value)
		end
	end
	form("adult", others)
	local ours = false
	go(3.4, function()
		ours = ours or Stage.busy()
	end)
	check("nineteen changes at once: all are Adults", all("adult", others))
	check("none of them takes our camera", not ours)
	print(string.format("  changes: %.0f ms a picture here, slowest %.0f, %d pieces at most", sum / frames * 1000, worst * 1000, most))
	-- all of them strike
	worst, sum, frames, most = 0, 0, 0, 0
	local n, turn = 0, 0
	local kinds = { "basic", "special", "ultimate" }
	go(9, function()
		n += 1
		if n % 3 == 0 then -- ten attacks a second
			turn += 1
			local p = others[turn % #others + 1]
			if p.Parent and root(p) then
				local info = Content.beast[devil[p]]
				local what = kinds[if turn % 9 == 0 then 3 elseif turn % 3 == 0 then 2 else 1]
				local attack = info[what]
				local at = root(p).CFrame.Position
				Link.quick(me, "Seen", p.UserId, attack.id or attack, at.X, at.Z, turn)
			end
		end
	end)
	print("  right after the last attack:", select(2, all("adult", others)))
	print(string.format("  attacks: %d in 9 s, %.0f ms a picture here, slowest %.0f, %d pieces at most", turn, sum / frames * 1000, worst * 1000, most))
	go(6)
	check("everybody struck: all are Adults again", all("adult", others))
	-- some leave, some lose their body, some are taken away, all in the middle of a change
	form("kid", others)
	go(0.7)
	form("adult", others)
	go(0.9)
	local gone, bodies = {}, {}
	for i = 1, 5 do
		local p = table.remove(others, 1)
		table.insert(gone, p)
		sim:leave(p)
	end
	for i = 1, 4 do
		bodies[others[i]] = others[i].Character
		others[i].Character = nil
	end
	for i = 5, 7 do
		root(others[i]).CFrame = CF.new(root(others[i]).CFrame.Position + V3.new(140, 0, 0))
	end
	go(1.2)
	for p, character in bodies do
		p.Character = character
	end
	for i = 5, 7 do
		root(others[i]).CFrame = CF.new(root(others[i]).CFrame.Position - V3.new(140, 0, 0))
	end
	go(4)
	check("five left, four fell, three were taken away: the rest are Adults", all("adult", others))
	check("nothing is left of those who left", Forms.count() == #others + 1, Forms.count())
	form("kid", others)
	go(4)
	check("everybody is a Kid again", all("kid", others))
	local _, changing = Forms.count()
	check("no change hangs", changing == 0, changing)
else
	-- our own fall in the middle of our own change
	local person = People.get(me)
	for round, when in { 0.3, 1.0, 1.8, 2.6 } do
		root(me).CFrame = CF.new(0, 3, 30)
		local ready = false
		for _ = 1, 300 do
			sim:run(0.1)
			if Run.phase == "hub" then
				root(me).CFrame = CF.lookAt(V3.new(0, 3, math.max(24, root(me).CFrame.Position.Z - 2)), V3.new(0, 3, 0))
			elseif Run.phase == "gate" and Run.front() then
				ready = true
				break
			end
		end
		check(`round {round}: a run starts`, ready, Run.phase)
		check(`round {round}: it is a Kid`, seen(me) == "kid", seen(me))
		local front = Run.front()
		root(me).CFrame = CF.lookAt(V3.new(front.X, 3, front.Z), V3.new(front.X, 3, front.Z + 5))
		Actions.breakWall()
		local began
		for _ = 1, 600 do
			sim:run(1 / 30, 1 / 30)
			if Stage.busy() then
				began = sim.now
				break
			end
		end
		check(`round {round}: the change begins`, began ~= nil)
		sim:run(when)
		-- the player falls now
		local fight = person.run and person.run.fight
		local one = fight and fight.fighters[me.UserId]
		if one then
			one.hp, one.down = 0, true
			fight.emit("fall", { id = me.UserId, by = 0 })
		end
		local phases = {}
		for _ = 1, 90 do
			sim:run(0.1)
			phases[Run.phase] = true
		end
		check(`round {round}: fell after {when} s, the camera is ours again`, not Stage.busy(), Stage.busy())
		local r = Pose.info(me).rig
		check(`round {round}: one body only`, seen(me) == "adult" or seen(me) == "kid", seen(me))
		check(`round {round}: no change hangs`, r.turn == nil, r.turn ~= nil)
		local list = {}
		for p in phases do
			table.insert(list, p)
		end
		print(`  round {round}: {table.concat(list, ", ")}, body "{seen(me)}", server says {tostring(me:GetAttribute("Form"))}`)
		if Run.phase ~= "hub" then
			Actions.leave()
			sim:run(8)
		end
		check(`round {round}: at home it is a Kid again`, seen(me) == "kid" and Run.phase == "hub", `{seen(me)} {Run.phase}`)
	end
end
check("no errors", #sim.errors == 0, sim.errors[1])
done()
