--!nocheck
-- Every grimoire and every ultimate in the real game, server and phone side together:
--   books   each grimoire in a real fight on a weak phone: in the picture, pages to the player, no errors
--   blows   each ultimate against a whole group, long and in the short form of auto-farm: every blow lands on everybody,
--           the camera comes back, every piece is given back
--   leave   somebody leaves the game, goes home, falls or changes the beast in the middle: nothing stays behind
--   onward  the first blow ends the round or the whole level, and the next one begins while the scene still runs
--   crowd   twenty players with their books and beasts stand together: our own book keeps its whole picture
--   camera  after a scene the player looks where they looked before, with a camera that works like Roblox's own
-- Usage: tools/bin/lune run tests/books [books | blows | leave | onward | crowd | camera] [ids ...]
local process = require("@lune/process")
local Harness = require("./harness")
local part = process.args[1] or "books"
local only = { table.unpack(process.args, 2) }
local check, done = Harness.checks("books " .. part)

local sim = Harness.server({ flags = { touch = true } })
-- the test machine gives a name only after somebody has joined, our screens want it at once
local giveCharacter = sim.giveCharacter
function sim:giveCharacter(player)
	player.DisplayName = player.Name
	return giveCharacter(self, player)
end
local V3, CF = sim.env.Vector3, sim.env.CFrame
local me = sim:join("Tester", 101)
sim:run(0.5)
local function system(name)
	return sim:need("ServerScriptService/Server/Systems/" .. name)
end
local People, Library, Pay, Runs, Link = system("People"), system("Library"), system("Pay"), system("Runs"), system("Link")
local Content = sim:need("ReplicatedStorage/Shared/Content")
local Depth = sim:need("ReplicatedStorage/Shared/Kit").Depth
local get = Harness.client(sim, me)
local Fx = sim:need("StarterPlayer/StarterPlayerScripts/Client/Fx")
local Pose, Stage, Painter, Screen, Run, Actions = get("Pose"), get("Stage"), get("Painter"), get("Screen"), get("RunView"), get("Actions")
local weak = part == "books"
Screen.low = function()
	return weak
end

local function give(player, beast, book, level)
	local person = People.get(player)
	local f = person.profile
	f.settings.tutorial = "done"
	if f.clan == "" then
		f.clan = "lanternMoths"
	end
	book = book or (if f.book == "" then "matchbook" else nil)
	if book then
		if not f.books[book] then
			Pay.book(f, book)
		end
		f.book = book
		if f.element == "" then
			f.element = "fire"
		end
	end
	f.bookLevel = level or f.bookLevel
	if beast then
		Library.giveBeast(person, beast, "bright")
		f.beast = beast
	end
	People.changed(person, true)
	return person
end
local function root(player)
	return player.Character and player.Character:FindFirstChild("HumanoidRootPart")
end

-- the usual camera behind the player, while no scene has it
local turn = 0
local function eye()
	if part ~= "camera" and not Stage.busy() and root(me) then
		local at, a = root(me).CFrame.Position, math.rad(turn)
		sim.camera.CFrame = CF.lookAt(at + V3.new(math.sin(a) * 12, 6.5, math.cos(a) * 12), at + V3.new(0, 1.5, 0))
	end
end
local function tick(seconds, each)
	for _ = 1, math.floor(seconds * 30 + 0.5) do
		eye()
		sim:run(1 / 30, 1 / 30)
		if each then
			each()
		end
	end
end
-- what was played last, for the reports
local log = {}
local play = Fx.play
Fx.play = function(id, c, scene)
	table.insert(log, { id = id, at = sim.now, mine = c.mine, enemy = c.enemy })
	return play(id, c, scene)
end
local function latest()
	local out = {}
	for i = math.max(1, #log - 4), #log do
		table.insert(out, string.format("%s %.1fs%s", log[i].id, sim.now - log[i].at, if log[i].enemy then " foe" elseif log[i].mine then " ours" else "" ))
	end
	return table.concat(out, ", ")
end
local shown = 0
local function news(title) -- errors and warnings since the last time
	local fresh = sim.errors[shown + 1]
	shown = #sim.errors
	check(`{title}: no errors`, fresh == nil, fresh)
end

local function walkIn()
	root(me).CFrame = CF.new(0, 3, 30)
	for _ = 1, 300 do
		sim:run(0.1)
		if Run.phase == "hub" then
			root(me).CFrame = CF.lookAt(V3.new(0, 3, math.max(24, root(me).CFrame.Position.Z - 2)), V3.new(0, 3, 0))
		elseif Run.phase == "gate" and Run.front() then
			local front = Run.front()
			root(me).CFrame = CF.lookAt(V3.new(front.X, 3, front.Z), V3.new(front.X, 3, front.Z + 5))
			sim:run(0.5)
		elseif Run.phase == "fight" then
			local many = 0
			for _ in Run.enemies do
				many += 1
			end
			if many >= 2 then -- a first wave has two
				return true
			end
		end
	end
	return false
end
-- A strong group that stands still in front of the player. quiet: nobody fights by themselves, neither they nor we
local function herd(quiet)
	local run = People.get(me).run
	if not run or run.phase ~= "fight" then
		return nil
	end
	local f = run.fight
	local own, n = f.fighters[me.UserId], 0
	own.hp, own.max = 1e9, 1e9
	for _, foe in f.foes do
		foe.hp, foe.max, foe.speed = 1e12, 1e12, if quiet then 0 else foe.speed
		if quiet then
			foe.nextAt, foe.rushAt, foe.dreadAt = math.huge, math.huge, math.huge
			foe.x, foe.z = f.x + math.cos(n * 2.4) * (1.6 + 0.35 * n), f.z - 4 + math.sin(n * 2.4) * (1.6 + 0.35 * n)
		end
		n += 1
	end
	f.pourAt = math.huge
	if quiet then
		own.bookAuto, own.beastAuto = false, false
		own.bookFree, own.beastFree, own.beastAt, own.secondAt = f.now + 60, f.now + 60, f.now + 60, f.now + 60
		root(me).CFrame = CF.lookAt(V3.new(f.x, 3, f.z + 12), V3.new(f.x, 3, f.z - 4))
	end
	return f, own, n
end
local function settle() -- a devil that has just come turns into its great form first, with its own camera
	for _ = 1, 80 do
		if not Stage.busy() then
			break
		end
		tick(0.1, function() herd(true) end)
	end
end
local function pick(list)
	return if #only > 0 then only else list
end
local RANKED = { "emberhound", "tollwing", "cairnhorn", "shardtail", "drownlight", "hollowstag", "gatewarden", "duskwyrm", "hivecrown", "overlord", "naberius" }

-- ───────────── every grimoire in a fight on a weak phone ─────────────
if part == "books" then
	local list = {}
	for _, b in Content.books or {} do
		table.insert(list, b.id)
	end
	if #list == 0 then
		for id in Content.book do
			table.insert(list, id)
		end
		table.sort(list)
	end
	give(me, "emberhound", "matchbook", 1)
	check("a fight begins", walkIn())
	for _, id in pick(list) do
		for _, level in { 1, 20 } do
			give(me, nil, id, level)
			local worst, side, low, high, small, big, pieces, casts, bad = 1, 0, 9, -9, 9, 0, 0, 0, 0
			local last = 0
			for i, yaw in { 0, 90, 180, 270 } do
				turn = yaw
				local slot = ({ "basic", "skill1", "skill2", "ultimate" })[i]
				tick(0.9, function() herd(false) end) -- the camera has just turned
				local f, own = herd(false)
				if slot ~= "ultimate" and f then
					own.ready, own.busyUntil = {}, 0
					Actions.cast(slot)
					casts += 1
				end
				local since = 0
				tick(1.6, function()
					herd(false)
					since += 1 / 30
					local rig = Pose.info(me).bookRig
					if not rig or Stage.busy() then
						return
					end
					local at, cam = rig:socket("Pages"), sim.camera.CFrame
					local see = cam:PointToObjectSpace(at.Position)
					local wide = math.tan(math.rad(35)) -- 70 degrees from top to bottom
					local x, y = see.X / -see.Z / (wide * 812 / 375), see.Y / -see.Z / wide
					side, low, high = math.max(side, math.abs(x)), math.min(low, y), math.max(high, y)
					if since > 0.8 then -- a skill whips it round once, that is wanted
						local to = (cam.Position - at.Position).Unit
						worst = math.min(worst, math.max(at.LookVector:Dot(to), -at.LookVector:Dot(to)))
					end
					if see.Z > -1 then
						bad += 1
					end
					local _, held = Painter.count()
					pieces = math.max(pieces, held)
				end)
			end
			local rig = Pose.info(me).bookRig
			check(`{id} {level}: it is there`, rig ~= nil and Pose.info(me).book == id)
			check(`{id} {level}: pages to the player`, worst > 0.8, worst)
			check(`{id} {level}: always in the picture`, side < 0.95 and low > -0.95 and high < 0.95 and bad == 0, `side {side} low {low} high {high} behind {bad}`)
			news(`{id} {level}`)
			print(string.format("%-15s %2d  faces %.2f  side %.2f  height %.2f to %.2f  %d pieces on screen", id, level, worst, side, low, high, pieces))
		end
	end
	done()
end

-- ───────────── every blow of every ultimate ─────────────
local tap, lands = 0, {}
Runs.onHit(function(person, _, foe, amount, how)
	if person.player == me then
		table.insert(lands, { t = sim.now - tap, foe = foe.id, amount = amount, how = how })
	end
end)
local function press(short)
	local f, own = herd(true)
	own.ready, own.busyUntil, own.stunUntil, own.auto = {}, 0, 0, short == true
	for _, foe in f.foes do
		foe.captain = false
	end
	tap, lands = sim.now, {}
	return f:cast(me.UserId, "ultimate", nil, short == true) -- a beast with a scene of its own shows all of it only to whoever presses the button
end

if part == "blows" then
	give(me, "emberhound", "matchbook", 10)
	check("a fight begins", walkIn())
	for _, id in pick(RANKED) do
		for _, weakly in { false, true } do
			weak = weakly
			for _, short in { false, true } do
				local title = `{id}{if short then " short" else ""}{if weakly then " weak phone" else ""}`
				give(me, id)
				tick(1.5, function() herd(true) end)
				settle()
				local _, _, many = herd(true)
				local _, before = Painter.count()
				local fxBefore = Fx.count()
				local depth = Depth.of(id .. ".ultimate", short)
				check(`{title}: it is cast`, press(short))
				local busy, most, missed, sum = 0, 0, Painter.missed, 0
				local gone = nil
				local length = depth.hit + math.max(depth.after, 3) + 4
				tick(length, function()
					herd(true)
					if Stage.busy() then
						busy = sim.now - tap
					end
					local _, held = Painter.count()
					most, sum = math.max(most, held - before), sum + held
					if sim.now - tap > depth.hold and not gone and Fx.count() <= fxBefore then
						gone = sim.now - tap
					end
				end)
				-- who was struck when
				local told = {}
				for b, blow in depth.blows do
					local at, struck, first = depth.hit + blow.at, {}, nil
					for _, hit in lands do
						if hit.how == "beast" and math.abs(hit.t - at) < 0.2 and not struck[hit.foe] then
							struck[hit.foe] = true
							first = first or hit.t
						end
					end
					local n = 0
					for _ in struck do
						n += 1
					end
					check(`{title}: blow {b} at {at} s strikes everybody`, n == many, `{n} of {many}`)
					table.insert(told, string.format("%.2f s: %d of %d", first or -1, n, many))
				end
				local _, after = Painter.count()
				check(`{title}: the camera is back in time`, busy <= depth.hold + 0.7 and not Stage.busy(), busy)
				check(`{title}: every piece is given back`, gone ~= nil and after - before < 40, `{after - before} left, {Fx.count()} effects: {latest()}`)
				-- a weak phone may lose a few sparks of the small hits, never the ultimate itself (Fx draws that first)
				local lost = (Painter.missed - missed) / sum
				check(`{title}: hardly a piece is missing`, lost <= (if weakly then 0.05 else 0.01), lost)
				news(title)
				print(string.format("%-26s %s | camera %.1f s, most %d pieces, %.1f%% missing, over after %.1f s", title, table.concat(told, ", "), busy, most, lost * 100, gone or -1))
			end
		end
	end
	done()
end

-- ───────────── cut short in every way ─────────────
if part == "leave" then
	give(me, "emberhound", "matchbook", 10)
	check("a fight begins", walkIn())
	for k, id in pick(RANKED) do
		local depth = Depth.of(id .. ".ultimate", false)
		local times = { 0.25, depth.open + 0.3, depth.hit - 0.2, depth.hit + 0.3, depth.hold - 0.1, depth.hold + 1 }
		-- somebody else, who leaves the game
		for _, at in times do
			local friend = sim:join("Friend", 102)
			tick(1.2, function() herd(true) end)
			give(friend, id, "looseLeaf", 12)
			root(friend).CFrame = root(me).CFrame * CF.new(6, 0, -3)
			tick(1, function() herd(true) end)
			local _, before = Painter.count()
			local p = root(friend).CFrame.Position
			Link.quick(me, "Seen", 102, id .. ".ultimate", p.X, p.Z, 0)
			tick(at, function() herd(true) end)
			local playing = Fx.count()
			sim:leave(friend)
			tick(1.5, function() herd(true) end)
			check(`{id}: a friend leaves at {at}: our camera stays ours`, not Stage.busy())
			tick(depth.hit + depth.after + 3 - at, function() herd(true) end)
			for _ = 1, 12 do -- something small of our own may have begun meanwhile
				if Fx.count() == 0 then
					break
				end
				tick(0.5, function() herd(true) end)
			end
			local _, after = Painter.count()
			check(`{id}: a friend leaves at {at}: nothing is left`, Fx.count() == 0 and after <= before + 5, `{playing} then, {Fx.count()} effects, {after - before} pieces left: {latest()}`)
			news(`{id}: a friend leaves at {at}`)
		end
		-- ours
		for i, at in times do
			give(me, id)
			tick(1.2, function() herd(true) end)
			local kind = ({ "home", "falls", "swaps", "body" })[(i + k) % 4 + 1]
			local title = `{id}: ours, {kind} at {at}`
			settle()
			check(`{title}: it is cast`, press(false))
			tick(at, function() herd(true) end)
			if kind == "home" then
				Actions.leave()
			elseif kind == "falls" then
				local _, own = herd(true)
				own.hp, own.down = 0, true
			elseif kind == "swaps" then
				give(me, if id == "emberhound" then "tollwing" else "emberhound")
			else -- the body is gone for a second and comes back
				local old = me.Character
				me.Character = nil
				sim:run(1)
				me.Character = old
			end
			if kind == "home" or kind == "falls" then
				tick(1.2)
				check(`{title}: the camera is ours again`, not Stage.busy())
				for _ = 1, 80 do
					if Run.phase == "hub" then
						break
					end
					tick(0.1)
				end
				tick(1.5)
				check(`{title}: home`, Run.phase == "hub", Run.phase)
				check(`{title}: no effect came along`, Fx.count() == 0, Fx.count())
			else
				tick(depth.hit + depth.after + 3, function() herd(true) end)
				for _ = 1, 12 do
					if Fx.count() == 0 then
						break
					end
					tick(0.5, function() herd(true) end)
				end
				check(`{title}: the camera is ours again`, not Stage.busy())
				check(`{title}: nothing is left`, Fx.count() == 0, Fx.count())
			end
			news(title)
			if Run.phase ~= "fight" then
				check(`{title}: the next run begins`, walkIn(), Run.phase)
			end
		end
		print(id, "done", os.clock())
	end
	-- and the player who leaves the whole game in the middle of their own
	give(me, "duskwyrm")
	tick(3, function() herd(true) end)
	settle()
	check("the last one is cast", press(false))
	tick(1)
	local person = People.get(me)
	sim:leave(me)
	sim:run(8, 0.1)
	check("the server has forgotten the run", person.run == nil)
	news("we leave the game")
	done()
end

-- ───────────── the way goes on while the scene still runs ─────────────
if part == "onward" then
	local Rounds = sim:need("ReplicatedStorage/Shared/Rules/Rounds")
	local came: number? = nil
	for _, name in { "enter", "round" } do
		Run.on(name, function()
			came = came or sim.now
		end)
	end
	give(me, "emberhound", "matchbook", 10)
	check("a fight begins", walkIn())
	for _, id in pick(RANKED) do
		local depth = Depth.of(id .. ".ultimate", false)
		for _, whole in { false, true } do
			local title = `{id}: {if whole then "the level" else "the round"} ends with the blow`
			give(me, id)
			tick(1.2, function() herd(true) end)
			settle()
			local person = People.get(me)
			local run = person.run
			if whole then -- the last round of the first level
				local profile = person.profile
				profile.rebirths, profile.cleared = 10, 60 -- every level is open, no wild beast waits behind the captain
				while Rounds.unbeaten(profile, run.level) do
					profile.wild[Rounds.unbeaten(profile, run.level)] = 1
				end
				run.info = Rounds.get(run.level, run.info.count)
			end
			local level = run.level
			check(`{title}: it is cast`, press(false))
			came = nil
			local far, late, busy, was, story = 0, 0, 0, false, {}
			tick(depth.hit + math.max(depth.after, 3) + 4, function()
				local f = person.run and person.run.fight
				if not f then
					return
				end
				if not came then
					for _, foe in f.foes do
						foe.hp = math.min(foe.hp, 1)
						foe.speed, foe.nextAt = 0, math.huge
					end
					if person.run.phase == "gate" then -- as strong as anybody can be: the wall falls at once
						table.clear(f.foes)
					end
				else
					herd(true)
					local away = (sim.camera.CFrame.Position - root(me).CFrame.Position).Magnitude
					if away > 60 then
						late = sim.now - came
						far = math.max(far, away)
					end
					if Stage.busy() then
						busy = sim.now - came
					end
				end
				if Stage.busy() ~= was then
					was = not was
					table.insert(story, string.format("%s %.2f", if was then "camera taken" else "given back", sim.now - tap))
				end
			end)
			check(`{title}: it goes on`, came ~= nil, person.run and person.run.phase)
			if whole then
				check(`{title}: in the next level`, person.run and person.run.level == level + 1, person.run and person.run.level)
			end
			check(`{title}: the camera is ours again`, not Stage.busy())
			for _ = 1, 12 do
				if Fx.count() == 0 then
					break
				end
				tick(0.5, function() herd(true) end)
			end
			check(`{title}: nothing is left`, Fx.count() == 0, latest())
			news(title)
			print("   ", table.concat(story, ", "), "| last effects:", latest())
			print(string.format("%-12s %-5s on after %.2f s | camera kept %.2f s longer, away from us for %.2f s, up to %d studs", id, if whole then "level" else "round", (came or tap) - tap, busy, late, far))
			if Run.phase ~= "fight" then
				check(`{title}: the next fight begins`, walkIn(), Run.phase)
			end
		end
	end
	done()
end

-- ───────────── where the player looks after a scene ─────────────
if part == "camera" then
	local finger = 0 -- how far the player turns the view in this frame
	sim.game:GetService("RunService"):BindToRenderStep("RobloxCamera", 200, function() -- keeps the direction it finds, behind the player
		local body = root(me)
		if body then
			local at, ahead = body.CFrame.Position + V3.new(0, 1.5, 0), sim.camera.CFrame.LookVector
			ahead, finger = CF.Angles(0, finger, 0):VectorToWorldSpace(ahead), 0
			sim.camera.CFrame = CF.lookAt(at - ahead * 26, at)
		end
	end)
	local function looks()
		local ahead = sim.camera.CFrame.LookVector
		return math.deg(math.atan2(ahead.X, ahead.Z)), math.deg(math.asin(ahead.Y))
	end
	local function same(title, side, high)
		local side2, high2 = looks()
		local off = math.max(math.abs((side2 - side + 180) % 360 - 180), math.abs(high2 - high))
		check(`{title}: the view is where it was`, off < 2, string.format("%.0f degrees off", off))
		local away = (sim.camera.CFrame.Position - root(me).CFrame.Position).Magnitude
		check(`{title}: behind the player`, away < 30, away)
	end
	give(me, "emberhound", "matchbook", 10)
	check("a fight begins", walkIn())
	for _, id in pick(RANKED) do
		give(me, id)
		tick(1.2, function() herd(true) end)
		settle()
		for round = 1, 2 do
			finger = math.rad(100)
			tick(0.8, function() herd(true) end)
			local side, high = looks()
			local title = `{id}, scene {round}`
			check(`{title}: it is cast`, press(false))
			local depth = Depth.of(id .. ".ultimate", false)
			tick(math.max(depth.after, depth.hold) + 1, function() herd(true) end)
			check(`{title}: the camera is ours again`, not Stage.busy())
			same(title, side, high)
			tick(4, function() herd(true) end)
		end
	end
	for _, id in { "overlord", "naberius" } do -- the change into the great form is a scene too
		give(me, "emberhound")
		tick(3, function() herd(true) end)
		finger = math.rad(100)
		tick(0.8, function() herd(true) end)
		local side, high = looks()
		give(me, id)
		tick(1.2, function() herd(true) end)
		local seen = Stage.busy() -- one that is called while the fight runs may stand there in its great form at once
		settle()
		tick(0.5, function() herd(true) end)
		same(`{id}, {if seen then "the change" else "there at once"}`, side, high)
	end
	news("camera")
	done()
end

-- ───────────── twenty together ─────────────
if part == "crowd" then
	local ids = {}
	for id in Content.book do
		table.insert(ids, id)
	end
	table.sort(ids)
	local function pieces(rig)
		return if rig then rig.pieces or 0 else 0
	end
	local friends = {}
	local function look(title)
		local least, most, missed, others = math.huge, 0, Painter.missed, 0
		local n, blinks, was = 0, 0, {}
		tick(4, function()
			n += 1
			for p in friends do
				local on = pieces(Pose.info(p).bookRig) > 0
				if was[p] ~= nil and was[p] ~= on then
					blinks += 1
				end
				was[p] = on
			end
			local own = pieces(Pose.info(me).bookRig)
			least, most = math.min(least, own), math.max(most, own)
			local _, held = Painter.count()
			others = math.max(others, held)
		end)
		print(string.format("%-34s own book %d to %d pieces, all together %d of %d, %.1f missing a picture", title, least, most, others, Painter.limit, (Painter.missed - missed) / n))
		local books, beasts, whole, some = 0, 0, 0, 0
		for p in friends do
			local info = Pose.info(p)
			books += pieces(info.bookRig)
			beasts += pieces(info.rig)
			if pieces(info.bookRig) > 0 then
				some += 1
			end
		end
		local _, held = Painter.count()
		print(string.format("%-34s     our beast %d | the others: %d for books (%d of them with a picture, %d times on or off), %d for beasts | everything else %d", "", pieces(Pose.info(me).rig), books, some, blinks, beasts,
			held - books - beasts - pieces(Pose.info(me).rig) - pieces(Pose.info(me).bookRig)))
		return least, most
	end
	for _, id in pick({ "frostPsalter", "tideAtlas", "blankBook" }) do
		for _, weakly in { true, false } do
			weak = weakly
			local phone = if weakly then "weak phone" else "phone"
			for p in friends do
				sim:leave(p)
			end
			table.clear(friends)
			give(me, "duskwyrm", id, 20)
			tick(3)
			local alone = look(`{id}, {phone}, alone`)
			for i = 1, 19 do
				local p = sim:join("Player" .. i, 300 + i)
				friends[p] = true
				tick(0.2)
				give(p, RANKED[i % #RANKED + 1], ids[i % #ids + 1], 20)
				local a = i * 2.4
				root(p).CFrame = root(me).CFrame * CF.new(math.cos(a) * (5 + i), 0, -8 + math.sin(a) * (5 + i))
			end
			tick(3)
			local together = look(`{id}, {phone}, twenty`)
			-- and once more: our book is put away and taken out again while everybody is there
			give(me, nil, if id == "matchbook" then "windbound" else "matchbook", 20)
			tick(1)
			give(me, nil, id, 20)
			tick(2)
			local again = look(`{id}, {phone}, taken out again`)
			check(`{id}, {phone}: our own book is whole among twenty`, together > alone * 0.9 and again > alone * 0.9, `{alone} alone, {together} and {again} among twenty`)
			news(`{id}, {phone}, twenty`)
		end
	end
	-- a great ultimate in the middle of them
	give(me, "duskwyrm", "frostPsalter", 20)
	check("a fight begins", walkIn())
	for _, weakly in { true, false } do
		weak = weakly
		local phone = if weakly then "weak phone" else "phone"
		local i = 0
		for p in friends do
			i += 1
			local a = i * 2.4
			root(p).CFrame = root(me).CFrame * CF.new(math.cos(a) * (5 + i), 0, -8 + math.sin(a) * (5 + i))
		end
		tick(3, function() herd(true) end)
		settle()
		check(`{phone}: it is cast among twenty`, press(false))
		local missed, sum, most = Painter.missed, 0, 0
		tick(6, function()
			herd(true)
			local _, held = Painter.count()
			sum += held
			most = math.max(most, held)
		end)
		local lost = (Painter.missed - missed) / sum
		check(`{phone}: an ultimate among twenty is whole`, lost < (if weakly then 0.05 else 0.02), lost)
		news(`{phone}: an ultimate among twenty`)
		print(string.format("%-34s most %d of %d pieces, %.1f%% missing", `duskwyrm among twenty, {phone}`, most, Painter.limit, lost * 100))
	end
	done()
end
