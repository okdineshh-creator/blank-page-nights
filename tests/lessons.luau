--!nocheck
-- The very first fight, when nobody presses anything: first the phone shows every lesson by itself, then there is not even a
-- phone and the server does it. Both times it is won, and nobody falls. The usual way is played in tests/first.
-- Usage: tools/bin/lune run tests/lessons
local Harness = require("./harness")
local check, done = Harness.checks("lessons")

local function play(silent)
	local sim = Harness.server({ quiet = true, opening = true })
	local player = sim:join("Newcomer", 88)
	local get = if silent then nil else Harness.client(sim, player)
	local Books = sim:need("ServerScriptService/Server/Systems/Books")
	local People, Runs = sim:need("ServerScriptService/Server/Systems/People"), sim:need("ServerScriptService/Server/Systems/Runs")
	sim:run(1)
	local person = People.get(player)
	player.Character:FindFirstChildOfClass("Humanoid").MoveDirection = sim.env.Vector3.zero
	sim:spawn(function()
		Books.choose(person, "fire")
		if silent then
			Runs.opening(person)
		end
	end)
	local said, least, stages, slow = {}, 1, {}, 0
	if get then
		get("RunView").on("lesson", function(e)
			if e.step then
				table.insert(said, e.step)
			end
		end)
	end
	local began, ended = nil, nil
	for i = 1, 1200 do
		sim:run(0.1)
		local run = person.run
		local l = run and run.lessons
		if l then
			began = began or i
			local f = run.fight.fighters[player.UserId]
			least = math.min(least, f.hp / f.max)
			slow += if l.rate < 1 then 0.1 else 0
			if stages[#stages] ~= l.stage then
				table.insert(stages, l.stage)
			end
			check("nobody falls", not f.down)
		elseif began then
			ended = i
			break
		end
	end
	local who = if silent then "without a phone" else "nobody presses"
	check(`{who}: it begins`, began ~= nil)
	check(`{who}: it is over by itself`, ended ~= nil and person.profile.stats.opening == 1)
	local took = if began and ended then (ended - began) / 10 else 0
	check(`{who}: it takes no longer than a minute`, took > 25 and took < 62, took)
	check(`{who}: every stage is played`, table.concat(stages, " ") == "meet clash finish breath crowd storm", table.concat(stages, " "))
	check(`{who}: a third of the health always stays`, least >= 0.34, least)
	if not silent then
		check("the phone has shown all three", table.concat(said, " ") == "attack dash ultimate", table.concat(said, " "))
	end
	check(`{who}: no errors`, #sim.errors == 0, sim.errors[1])
	print(string.format("%s: %.0f s, %.0f of them slow, health down to %.0f%%", who, took, slow, least * 100))
end

play(false)
play(true)
done()
