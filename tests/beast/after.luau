--!nocheck
-- What stays behind when a beast has struck. The sky, the light, the sounds, the screens, the player's own body, the enemies
-- and every piece in the game are looked at before and after: in the fight, and at home when the player left in the middle.
-- Usage: tools/bin/lune run tests/beast/after <id of a beast> [full | low] [stay | home | race]        all checks for one beast: tools/beast.sh
--   stay  two rounds of all its attacks in one fight      home  five times home in the middle of the ultimate      without a word: both
--   race  a speed run, where every blow lands after a quarter of a second at most and the next wave does not wait for a picture
local process = require("@lune/process")
local Harness = require("../harness")
local ID, KIND, PART = process.args[1] or "overlord", process.args[2] or "full", process.args[3]
local check, done = Harness.checks(`after {ID} {KIND}{if PART then " " .. PART else ""}`)

local sim = Harness.server({ quiet = true })
local V3, CF = sim.env.Vector3, sim.env.CFrame
local me = sim:join("Tester", 101)
sim:run(0.5)
local function system(name)
	return sim:need("ServerScriptService/Server/Systems/" .. name)
end
local People, Library, Pay = system("People"), system("Library"), system("Pay")
local Content = sim:need("ReplicatedStorage/Shared/Content")
local Depth = sim:need("ReplicatedStorage/Shared/Kit").Depth
local get = Harness.client(sim, me)
local Fx = sim:need("StarterPlayer/StarterPlayerScripts/Client/Fx")
local Pose, Stage, Screen, Run, Actions = get("Pose"), get("Stage"), get("Screen"), get("RunView"), get("Actions")
Screen.low = function()
	return KIND == "low"
end
local info = Content.beast[ID]
assert(info, `there is no beast "{ID}"`)

local person = People.get(me)
local f = person.profile
Pay.book(f, "matchbook")
f.settings.tutorial, f.clan, f.book, f.element = "done", "lanternMoths", "matchbook", "fire"
Library.giveBeast(person, ID, "bright")
f.beast = ID
f.daily.last = 1e6 -- tonight's gift is taken, or its page opens by itself in the middle of a check
if KIND == "full" then
	f.settings.effects = "full" -- the pauses of this check run in slow steps, and the scenery would think that the device is slow
end
People.changed(person, true)
sim:run(2)

local function root()
	return me.Character and me.Character:FindFirstChild("HumanoidRootPart")
end
local function pass(seconds, each, step)
	for _ = 1, math.floor(seconds / step + 0.5) do
		if not Stage.busy() and root() then
			local at = root().CFrame.Position
			sim.camera.CFrame = CF.lookAt(at + V3.new(0, 9, 24), at + V3.new(0, 1.5, 0))
		end
		sim:run(step, step)
		if each then
			each()
		end
	end
end
local function tick(seconds, each) -- while something is to be seen: 30 pictures a second
	pass(seconds, each, 1 / 30)
end
local function wait(seconds, each) -- while nothing happens
	pass(seconds, each, 0.1)
end

-- ───────────── a fight in which nobody dies and nobody strikes unless told to ─────────────
local function herd()
	local run = person.run
	if not run or run.phase ~= "fight" then
		return nil
	end
	local fight, n = run.fight, 0
	local own = fight.fighters[me.UserId]
	own.hp, own.max = 1e9, 1e9
	for _, foe in fight.foes do
		foe.hp, foe.max, foe.speed = 1e12, 1e12, 0
		foe.nextAt, foe.rushAt, foe.dreadAt = math.huge, math.huge, math.huge
		foe.x, foe.z = fight.x + math.cos(n * 2.4) * (1.6 + 0.5 * n), fight.z - 4 + math.sin(n * 2.4) * (1.6 + 0.5 * n)
		n += 1
	end
	fight.pourAt = math.huge
	own.bookAuto, own.beastAuto = false, false
	own.bookFree, own.beastFree, own.beastAt, own.secondAt = fight.now + 60, fight.now + 60, fight.now + 60, fight.now + 60
	root().CFrame = CF.lookAt(V3.new(fight.x, 3, fight.z + 12), V3.new(fight.x, 3, fight.z - 4))
	return fight, own, n
end
local function walkIn()
	root().CFrame = CF.new(0, 3, 30)
	for _ = 1, 400 do
		wait(0.1)
		if Run.phase == "hub" then
			root().CFrame = CF.lookAt(V3.new(0, 3, math.max(24, root().CFrame.Position.Z - 2)), V3.new(0, 3, 0))
		elseif Run.phase == "gate" and Run.front() then
			local front = Run.front()
			root().CFrame = CF.lookAt(V3.new(front.X, 3, front.Z), V3.new(front.X, 3, front.Z + 5))
			wait(0.4)
		elseif Run.phase == "fight" then
			local many = 0
			for _ in Run.enemies do
				many += 1
			end
			if many >= 2 then -- a first wave has two
				-- the wave has to be complete, and a devil becomes great first, with its own camera
				wait(10, herd)
				return true
			end
		end
	end
	return false
end
local function cast(slot)
	local fight, own = herd()
	own.ready, own.busyUntil, own.stunUntil, own.auto = {}, 0, 0, false
	return fight:cast(me.UserId, slot, nil, slot ~= "ultimate") -- as if the button was pressed: then a scene of its own runs in full
end
local depth = Depth.of(ID .. ".ultimate", false)
local LONG = math.max(depth.hold, depth.hit + depth.after) + 4 -- after this an ultimate is over
local function everything()
	for _, slot in { "basic", "special" } do
		cast(slot)
		tick(2.5, herd)
	end
	check("the ultimate is cast", cast("ultimate"))
	tick(depth.hold + 1, herd)
	wait(LONG - depth.hold - 1, herd)
	for _ = 1, 20 do
		if Fx.count() == 0 then
			break
		end
		wait(0.5, herd)
	end
end
local function home()
	if Run.phase ~= "hub" then
		Actions.leave()
	end
	for _ = 1, 100 do
		wait(0.1)
		if Run.phase == "hub" then
			break
		end
	end
	wait(9)
end

-- ───────────── one look at everything ─────────────
local READ = {
	Lighting = { "Ambient", "OutdoorAmbient", "Brightness", "ColorShift_Top", "ColorShift_Bottom", "ClockTime", "GeographicLatitude", "ExposureCompensation", "EnvironmentDiffuseScale", "EnvironmentSpecularScale", "FogColor", "FogStart", "FogEnd", "ShadowSoftness", "GlobalShadows" },
	Atmosphere = { "Density", "Offset", "Color", "Decay", "Glare", "Haze" },
	ColorCorrectionEffect = { "Enabled", "Brightness", "Contrast", "Saturation", "TintColor" },
	BloomEffect = { "Enabled", "Intensity", "Size", "Threshold" }, BlurEffect = { "Enabled", "Size" }, SunRaysEffect = { "Enabled", "Intensity", "Spread" },
	DepthOfFieldEffect = { "Enabled", "FarIntensity", "NearIntensity", "FocusDistance", "InFocusRadius" },
	Sky = { "SunAngularSize", "MoonAngularSize", "StarCount", "CelestialBodiesShown" }, Clouds = { "Enabled", "Cover", "Density", "Color" },
	SoundGroup = { "Volume" }, EqualizerSoundEffect = { "Enabled", "HighGain", "MidGain", "LowGain" }, ReverbSoundEffect = { "Enabled", "WetLevel" },
	Camera = { "FieldOfView", "CameraType" }, ScreenGui = { "Enabled" },
}
local function say(value)
	if typeof(value) == "Color3" then
		return string.format("%.2f %.2f %.2f", value.R, value.G, value.B)
	elseif type(value) == "number" then
		return string.format("%.3g", math.round(value * 200) / 200)
	end
	return tostring(value)
end
local function settings()
	local out = {}
	local function read(it, name)
		local names = READ[it.ClassName]
		if not names then
			return
		end
		local on = it.ClassName ~= "Lighting" and pcall(function()
			assert(it.Enabled ~= false)
		end)
		for _, key in names do
			local ok, value = pcall(function()
				return it[key]
			end)
			if ok and (key == "Enabled" or on or it.ClassName == "Lighting") then -- what is switched off may stand on anything
				out[`{name}.{key}`] = say(value)
			end
		end
	end
	local lighting, sounds = sim.game:GetService("Lighting"), sim.game:GetService("SoundService")
	read(lighting, "Lighting")
	for _, service in { lighting, sounds } do
		for _, it in service:GetDescendants() do
			read(it, `{service.Name}/{it.Name}`)
		end
	end
	read(sim.camera, "Camera")
	for _, gui in me.PlayerGui:GetChildren() do
		read(gui, `PlayerGui/{gui.Name}`)
	end
	-- what sounds on and on
	local extraOf = getmetatable(sim).extraOf
	for _, place in { sounds, sim.game:GetService("Workspace"), me.PlayerGui, sim.camera } do
		for _, it in place:GetDescendants() do
			if it.ClassName == "Sound" and it.Looped and extraOf(it).playing then
				out[`sound {it.Name}`] = "on"
			end
		end
	end
	-- the player's own body: nothing of it may stay invisible
	for _, part in me.Character:GetDescendants() do
		if part:IsA("BasePart") then
			local ok, hidden = pcall(function()
				return part.LocalTransparencyModifier
			end)
			out[`body {part.Name}`] = string.format("%.2f %.2f", part.Transparency, if ok then hidden or 0 else 0)
		end
	end
	local worn = Pose.info(me)
	out["book"] = if worn.bookRig then tostring(worn.bookRig.shown) else "none"
	out["beast"] = if worn.rig then tostring(worn.rig.shown) else "none"
	out["camera busy"] = tostring(Stage.busy())
	return out
end
local function census()
	local out = {}
	for _, name in { "Workspace", "Lighting", "SoundService", "ReplicatedStorage" } do
		for _, child in sim.game:GetService(name):GetChildren() do
			local key = `{name}/{child.Name}`
			out[key] = (out[key] or 0) + 1 + #child:GetDescendants()
		end
	end
	for _, gui in me.PlayerGui:GetChildren() do
		local key = `PlayerGui/{gui.Name}`
		out[key] = (out[key] or 0) + 1 + #gui:GetDescendants()
	end
	out["effects"] = Fx.count()
	out["timers"] = #sim.queue
	return out
end
-- numbers pop up and coins fly all the time, so of several looks the smallest counts
local function look()
	local least = nil
	for _ = 1, 6 do
		wait(0.4, herd)
		local now = census()
		if not least then
			least = now
		else
			for name, n in now do
				least[name] = math.min(least[name] or 0, n)
			end
			for name in least do
				least[name] = math.min(least[name], now[name] or 0)
			end
		end
	end
	return { many = least, set = settings() }
end
local MOVES = { ["Lighting.ClockTime"] = true } -- goes on by itself
local STOCK = { ["Workspace/Painted"] = 4800, ["Workspace/Terrain"] = 1200 }
-- bodies = so many pieces of finished bodies may wait for the next enemies (one body of a knight has up to 400)
local function same(title, before, after, spare, bodies)
	local grew, sum0, sum1 = {}, 0, 0
	for name, n in after.many do
		local b = before.many[name] or 0
		sum0, sum1 = sum0 + b, sum1 + n
		-- the stocks of pieces and of bands for effects grow with what was needed, but never over their limit. A screen shows
		-- more or less: the card after a run lays out all that was brought home, each thing built from up to 40 pieces
		local more = if string.find(name, "^PlayerGui") then 400 elseif name == "Workspace/Bodies" then bodies or spare else spare
		local most = STOCK[name] or b * 1.02 + more
		if n > most then
			table.insert(grew, `{name} {b} to {n}`)
		end
	end
	check(`{title}: no piece stays behind`, #grew == 0, table.concat(grew, ", "))
	local other = {}
	for name, value in after.set do
		if not MOVES[name] and before.set[name] ~= value then
			table.insert(other, `{name}: {before.set[name] or "nothing"} to {value}`)
		end
	end
	for name, value in before.set do
		if after.set[name] == nil then
			table.insert(other, `{name}: {value} to nothing`)
		end
	end
	table.sort(other)
	check(`{title}: sky, light, sound and screens are as before`, #other == 0, table.concat(other, ", "))
	print(`  {title}: {sum0} pieces before, {sum1} after`)
end
-- every enemy stands where the server says, upright and at its own size
local function stand(title)
	local far, tilted, n = 0, 0, 0
	for _, foe in Run.enemies do
		local rig = foe.rig
		if rig and rig.at then
			n += 1
			local off = rig.at.Position - foe.pos
			far = math.max(far, math.sqrt(off.X * off.X + off.Z * off.Z), math.abs(off.Y))
			tilted = math.max(tilted, 1 - rig.at.UpVector.Y)
		end
	end
	check(`{title}: every enemy stands on its feet`, n > 0 and far < 1.6 and tilted < 0.02, string.format("%d enemies, %.1f studs off, tilt %.2f", n, far, tilted))
end

-- ───────────── a speed run ─────────────
if PART == "race" then
	local Cheats, Rounds = system("Cheats"), sim:need("ReplicatedStorage/Shared/Rules/Rounds")
	Cheats.run(person, "level", "9")
	f.beast, f.forges, f.place, f.tour = ID, 3, 1, nil
	Cheats.run(person, "power", tostring(Rounds.get(9, 1).recommended))
	People.changed(person, true)
	wait(9) -- the scene of a rebirth has to be over
	local casts, early = {}, math.huge
	table.insert(sim.taps, function(who, message, list)
		if who == me and message == "Run" then
			for _, e in list do
				local slot = e.name == "cast" and string.match(e.fields.attack, `^{ID}%.(%w+)$`)
				if slot then
					casts[slot] = (casts[slot] or 0) + 1
					early = if person.run and person.run.fight then math.min(early, e.fields.hitAt - person.run.fight.now) else early
				end
			end
		end
	end)
	local most, slow = 0, {} -- the slowest pictures, and what began in them
	local function race(seconds)
		root().CFrame = CF.new(0, 3, 30)
		local fast = 0
		for i = 1, seconds * 30 do
			-- through the gate and up to the first barrier, the only one that waits for somebody
			local front = Run.front()
			if Run.phase == "hub" then
				root().CFrame = CF.new(0, 3, math.max(24, root().CFrame.Position.Z - 0.7))
			elseif Run.phase == "gate" and not Run.race and front then
				root().CFrame = CF.new(front.X, 3, front.Z)
			end
			if i % 45 == 0 and Run.race then -- the button of the ultimate and of the special, again and again
				Actions.cast(if i % 90 == 0 then "ultimate" else "special")
			end
			local index, blows = Run.info and `{Run.info.level}.{Run.info.index}`, table.clone(casts)
			local t0 = os.clock()
			tick(1 / 30)
			local took, why = os.clock() - t0, {}
			if Run.info and `{Run.info.level}.{Run.info.index}` ~= index then
				table.insert(why, `round {Run.info.level}.{Run.info.index}`)
			end
			for slot, n in casts do
				if n ~= blows[slot] then
					table.insert(why, slot)
				end
			end
			table.insert(slow, { took = took, at = i / 30, why = if #why > 0 then table.concat(why, ", ") else "nothing new" })
			fast += if Run.race then 1 else 0
			most = math.max(most, Fx.count())
		end
		return fast / (seconds * 30)
	end
	check("the speed run begins", race(14) > 0.5)
	home()
	local home0 = look()
	check("and begins again", race(24) > 0.5)
	check("the beast strikes in it", (casts.basic or 0) + (casts.special or 0) > 3 and (casts.ultimate or 0) > 0, `{casts.basic or 0} basic, {casts.special or 0} special, {casts.ultimate or 0} ultimate`)
	print(string.format("  attacks: %d basic, %d special, %d ultimates, the shortest way to a blow %.2f s, at most %d effects at once", casts.basic or 0, casts.special or 0, casts.ultimate or 0, early, most))
	table.sort(slow, function(a, b)
		return a.took > b.took
	end)
	local usual = slow[#slow // 2].took * 1000
	for i = 1, 5 do
		slow[i] = string.format("%.0f ms at %.1f s (%s)", slow[i].took * 1000, slow[i].at, slow[i].why)
	end
	print(string.format("  the slowest picture %s, usual ones %.0f ms", table.concat(slow, ", ", 1, 5), usual))
	Actions.leave()
	tick(1.2)
	check("home: the camera is ours again", not Stage.busy())
	home()
	same("home after a speed run", home0, look(), 40, 450)
	check("no errors", #sim.errors == 0, sim.errors[1])
	done()
	return
end

-- ───────────── the checks ─────────────
check("a fight begins", walkIn())
everything() -- the first time makes things that are kept
if PART ~= "home" then
	local rig = Pose.info(me).rig
	local function parts(one)
		return if one and one.shell then #one.shell.items else 0
	end
	print(if rig.adult then `  made of {parts(rig.adult)} pieces, the Kid of {parts(rig.kid)}` else `  made of {parts(rig)} pieces`)
end
home()
local home0 = look()
if PART ~= "home" then
	check("a second fight begins", walkIn())
	local fight0 = look()
	stand("before")
	for _ = 1, 2 do
		everything()
	end
	same("two whole rounds of attacks", fight0, look(), 12)
	stand("after two rounds")
end
-- home in the middle of the ultimate, at every kind of moment
for _, at in if PART == "stay" then {} else { 0.4, depth.open + 0.5, depth.hit - 0.2, (depth.hit + depth.hold) / 2, depth.hold + 0.6 } do
	if Run.phase ~= "fight" then
		check("the next fight begins", walkIn(), Run.phase)
	end
	check(string.format("home after %.1f s: it is cast", at), cast("ultimate"))
	tick(at, herd)
	Actions.leave()
	tick(1.2)
	check(string.format("home after %.1f s: the camera is ours again", at), not Stage.busy())
	home()
	same(string.format("home after %.1f s", at), home0, look(), 40)
end
check("no errors", #sim.errors == 0, sim.errors[1])
done()
