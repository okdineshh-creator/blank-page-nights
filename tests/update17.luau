--!strict
-- Send the four level two recipes through the server and listen for their real reveals.
-- Check the cover, combat reactions, sound cues and removal of fallen rigs on a simulated touch client.
local Harness = require("./harness")
local Sim = require("../tools/lune/sim")
local check, done = Harness.checks("update17")
local SERVER = "ServerScriptService/Server/Systems/"
local CLIENT = "StarterPlayer/StarterPlayerScripts/Client/"
local sim = Harness.server({ quiet = true, flags = { touch = true } })
local player = sim:join("Tester", 101)
sim:run(1)
local People = sim:need(SERVER .. "People")
local Mix = sim:need("ReplicatedStorage/Shared/Rules/Mix")
local Pay = sim:need(SERVER .. "Pay")
local person = People.get(player)
local p = person.profile
local net = sim.game:GetService("ReplicatedStorage").Net
local function send(name: string, ...: any)
	Sim.signalOf(net:FindFirstChild(name), "OnServerEvent"):Fire(player, ...)
	sim:run(0.6)
end
send("ChooseElement", "fire")
send("ChooseClan", "pennyHares")
p.forges, p.cleared, p.settings.tutorial = 1, 1, "done"
local reveal: any = nil
table.insert(sim.taps, function(who: any, name: string, result: any)
	if who == player and name == "Reveal" then
		reveal = result
	end
end)
local random = Pay.rng
Pay.rng = function()
	return 0.5
end
for _, case in { { "E", "C" }, { "D", "B" }, { "C", "A" }, { "A", "S" } } do
	local mix = Mix.same(case[1], p, 2)
	p.loot = Mix.needs(p, mix)
	p.forgeAt, p.forgeRow = 0, 0 -- independent recipes, each with a fresh row
	person.boosts.luck = 0.30
	local preview = Mix.sure(p, mix, nil, 1.30)
	local before = p.forges
	reveal = nil
	send("Forge", mix, 1, "none")
	local got = reveal and reveal.items[1]
	check(
		`server gives the previewed level 2 rank {case[2]}`,
		got and got.id == preview.id and got.rank == case[2] and reveal.level == 2,
		got and got.rank
	)
	check("exactly one set was spent", p.forges == before + 1 and next(p.loot) == nil, p.forges)
end
Pay.rng = random
local get = Harness.client(sim, player)
local gui = player:FindFirstChild("PlayerGui")
check("the cover appears at startup", gui:FindFirstChild("Frontispiece") ~= nil)
sim:run(1.5)
check("the saved view dismisses the cover", gui:FindFirstChild("Frontispiece") == nil)
local cover = sim:need(CLIENT .. "UI/Parts/Frontispiece")
sim.game:GetService("GuiService").ReducedMotionEnabled = true
local finish = cover.show()
finish()
sim:run(0.1)
check("reduced motion dismisses immediately", gui:FindFirstChild("Frontispiece") == nil)
sim.game:GetService("GuiService").ReducedMotionEnabled = false
local stop = cover.show()
sim:run(6.3, 1 / 15)
check("a missing response cannot leave a stuck cover", gui:FindFirstChild("Frontispiece") == nil)
stop()

-- A broad companion must not stand between the player and a stationary boss.
local frost = sim:need(CLIENT .. "Fx/Beasts/frostmaul")
local cf, v = sim.env.CFrame, sim.env.Vector3
local camera = sim.camera.CFrame
local target = v.new(0, 0, -16)
local clear = true
for angle = 0, 270, 90 do
	local eye = target + cf.Angles(0, math.rad(angle), 0) * v.new(0, 8, 24)
	sim.camera.CFrame = cf.lookAt(eye, target)
	local context = { home = cf.new(), target = function() return target end }
	for i = 0, 60 do
		local pose = frost["frostmaul.fight"].move(i / 10, context)
		local side = sim.camera.CFrame:PointToObjectSpace(pose.Position)
		if (pose.Position - target):Dot(eye - target) >= 0 or math.abs(side.X) < 5 then
			clear = false
		end
	end
end
sim.camera.CFrame = camera
check("Frostmaul keeps the boss in sight from all four sides", clear)

local run, Sound = get("RunView"), get("Sound")
local Fx = sim:need(CLIENT .. "Fx")
local Link = sim:need(SERVER .. "Link")
local sounds, effects = {}, {}
local sound, play = Sound.play, Fx.play
Sound.play = function(id: string, ...: any)
	sounds[id] = (sounds[id] or 0) + 1
	return sound(id, ...)
end
Fx.play = function(id: string, ...: any)
	effects[id] = (effects[id] or 0) + 1
	return play(id, ...)
end
local function event(name: string, data: any, time: number)
	Link.send(player, "Run", { { name = name, fields = data } })
	sim:run(time, 1 / 30)
end
local function spawnEnemy(id: number, kind: string, content: string)
	event("spawn", { { id = id, kind = kind, content = content, x = 0, z = -20, hp = 100, max = 100, face = 0 } }, 0.6)
	return run.enemies[id]
end
local function strike(id: number, stagger: boolean)
	event("hit", { id = id, hp = 70, n = 10, by = 101, attack = "rivetclaw.basic", source = "beast", stagger = stagger }, 0.04)
end
local function defeat(id: number)
	event("die", { id = id, x = 0, z = -20, by = 101, last = true }, 1.55)
end
local knight = spawnEnemy(1, "knight", "ringer")
strike(1, false)
strike(1, false)
check("repeated hits share an accent", sounds["any.tap"] == 1, sounds["any.tap"])
check("a light hit gives a short flinch", knight.flinchAt ~= nil)
defeat(1)
check("a knight loses paper and leaves", effects.looseLeaves == 1 and sounds["any.crumple"] and not knight.rig.alive)
local boss = spawnEnemy(2, "boss", "dob")
strike(2, false)
strike(2, true)
sim:run(0.15,1/30) -- drain the event queue before checking both accents
check("boss armour and stagger sound different", sounds["any.clang"] and sounds["earth.crack"])
defeat(2)
check("boss seal breaks and rings once", effects.brokenSeal == 1 and sounds["any.crash"] == 1 and sounds["any.bell.big"] == 1)
check("boss is gone after the fall", not boss.rig.alive and run.boss == nil)
run.race = true
spawnEnemy(3, "boss", "dob")
defeat(3)
check("speed runs skip the long finish", effects.brokenSeal == 1)
check("no client or server errors", #sim.errors == 0, sim.errors[1])
done()
