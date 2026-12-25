--!nocheck
-- How many pieces a devil's attacks want on the screen, if there were no limit. Usage: tools/bin/lune run tests/beast/pieces [id] [full|low] [seconds]
local process = require("@lune/process")
local Harness = require("../harness")
local ID, KIND, SECONDS = process.args[1] or "overlord", process.args[2] or "full", tonumber(process.args[3]) or 14
local sim = Harness.server()
local V3, CF = sim.env.Vector3, sim.env.CFrame
local me = sim:join("Tester", 101)
sim:run(0.5)
local need = function(p) return sim:need(p) end
local People, Library, Pay = need("ServerScriptService/Server/Systems/People"), need("ServerScriptService/Server/Systems/Library"), need("ServerScriptService/Server/Systems/Pay")
local Content = need("ReplicatedStorage/Shared/Content")
local Painter = need("StarterPlayer/StarterPlayerScripts/Client/Controllers/Painter")
local layers = {}
local make = Painter.layer
Painter.layer = function(home)
	local l = make(home)
	if home == nil then
		l.own = true
		local open = l.open
		l.open = function(self, ...)
			self.mark = sim.now
			return open(self, ...)
		end
		table.insert(layers, l)
	end
	return l
end
local get = Harness.client(sim, me)
local Stage, Screen, Run, Actions = get("Stage"), get("Screen"), get("RunView"), get("Actions")
local Fx = need("StarterPlayer/StarterPlayerScripts/Client/Fx")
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
Screen.low = function() return KIND == "low" end
sim:run(1.5)
local latest, since = "before", 0
local play, ult = Fx.play, Stage.ultimate
Fx.play = function(id, c, scene)
	if string.find(id, `^{ID}%.`) then latest, since = id, sim.now end
	return play(id, c, scene)
end
Stage.ultimate = function(c, info)
	latest, since = c.attack.id .. " SCENE", sim.now
	return ult(c, info)
end
local function root() return me.Character and me.Character:FindFirstChild("HumanoidRootPart") end
root().CFrame = CF.new(0, 3, 30)
Actions.cheat("go", "14")
local best, order = {}, {}
local function look()
	local sum, top, topLayer = 0, 0, nil
	for _, l in layers do
		local n = 0
		if l.mark == sim.now then
			for _, k in l.used do n += k end
		end
		sum += n
		if n > top then top, topLayer = n, l end
	end
	local b = best[latest]
	if not b then
		b = { sum = 0 }
		best[latest] = b
		table.insert(order, latest)
	end
	if sum > b.sum then
		b.sum, b.top, b.at, b.kinds = sum, top, sim.now - since, table.clone(topLayer and topLayer.used or {})
	end
end
for _ = 1, 400 do
	sim:run(0.1)
	if Run.phase == "gate" and Run.front() then
		local front = Run.front()
		root().CFrame = CF.lookAt(V3.new(front.X, 3, front.Z), V3.new(front.X, 3, front.Z + 5))
		Actions.breakWall()
	elseif Run.phase == "fight" then break end
end
local function go(seconds, each)
	local n = 0
	while seconds > 0 do
		sim:run(1 / 15, 1 / 15)
		seconds -= 1 / 15
		n += 1
		look()
		local fight = person.run and person.run.fight
		if fight then
			for _, foe in fight.foes do foe.max, foe.hp = 1e12, 1e12 end
			for _, one in fight.fighters do one.hp, one.safeUntil = one.max, math.huge end
			if (Run.centre - root().CFrame.Position).Magnitude > 20 then
				root().CFrame = CF.lookAt(V3.new(Run.centre.X, 3, Run.centre.Z - 8), V3.new(Run.centre.X, 3, Run.centre.Z + 9))
			end
			if each then each(n, fight.fighters[next(fight.fighters)]) end
		end
	end
end
go(SECONDS, function(n, one)
	if n % 45 == 20 then
		one.ready.special = 0
		Actions.cast("special")
	end
end)
go(0.1, function(_, one)
	one.ready.ultimate, one.busyUntil = 0, 0
	Actions.cast("ultimate")
end)
go(16)
print(`PIECES {ID} {KIND}`)
for _, id in order do
	local b = best[id]
	local kinds = {}
	for k, n in b.kinds or {} do if n > 0 then table.insert(kinds, { k, n }) end end
	table.sort(kinds, function(a, c) return a[2] > c[2] end)
	local text = {}
	for i = 1, math.min(5, #kinds) do table.insert(text, `{kinds[i][1]} {kinds[i][2]}`) end
	print(string.format("%-28s all %5d  largest %5d  at %.2f s  %s", id, b.sum, b.top or 0, b.at or 0, table.concat(text, ", ")))
end
print("errors " .. #sim.errors .. " " .. tostring(sim.errors[1]))
