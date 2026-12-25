--!nocheck
-- run from the project folder after a build: lune run sounds/make/boss <level> <mid|captain> <seconds for each phase> [full|light] [log file]
-- Straight to one boss, which stays alive as long as we want, through all of its phases. Every sound with its time, every warning, and
-- whether the wind of rings and sweeping arms is loudest when they pass the player.
local Bot = require("../../tests/bot")
local Harness = require("../../tests/harness")
local process = require("@lune/process")
local roblox = require("@lune/roblox")
local fs = require("@lune/fs")
local level, wanted, seconds = tonumber(process.args[1]) or 1, process.args[2] or "mid", tonumber(process.args[3]) or 20
local SERVER, CLIENT = "ServerScriptService/Server/Systems/", "StarterPlayer/StarterPlayerScripts/Client/"
local sim = Harness.server({ quiet = true, strict = false, step = 1 / 60 })
sim.camera.ViewportSize = sim.viewport or sim.camera.ViewportSize
local bot = Bot.new(sim, "Tester", 101, { kind = "hand", dodge = 0.6, seed = 5, element = "earth" })
local Sounds = sim:need("ReplicatedStorage/Shared/Content/Sounds")
for file in Sounds.files do Sounds.files[file] = "file:" .. file end
local get = Harness.client(sim, bot.player)
local Fx = sim:need(CLIENT .. "Fx")
local Sound, Run = get("Sound"), get("RunView")
local Content = sim:need("ReplicatedStorage/Shared/Content")
local People, Cheats, Runs = sim:need(SERVER .. "People"), sim:need(SERVER .. "Cheats"), sim:need(SERVER .. "Runs")
local person = People.get(bot.player)
person.profile.settings.effects = process.args[4] or "full"
People.changed(person)
local clock = function() return sim.game:GetService("Workspace"):GetServerTimeNow() end
local log, asked, silent, passes, on = {}, {}, {}, {}, false
local real = Sound.play
Sound.play = function(name, o)
	local root = bot.player.Character and bot.player.Character:FindFirstChild("HumanoidRootPart")
	if root then sim.camera.CFrame = roblox.CFrame.new(root.CFrame.Position + roblox.Vector3.new(0, 9, 17)) end
	local ok = real(name, o)
	if on then
		asked[name] = (asked[name] or 0) + 1
		if ok then table.insert(log, { sim.now, name }) else silent[name] = (silent[name] or 0) + 1 end
		if ok and name == "boss.pass" then table.insert(passes, { t = sim.now, at = o.at, best = math.huge, when = 0 }) end
	end
	return ok
end
Run.on("warn", function(e)
	if on and e.foe and e.foe.boss then table.insert(log, { sim.now, string.format("[%s%s lands %.2f]", e.attack, e.n and ("#" .. e.n) or "", sim.now + e.hitAt - clock()) }) end
end)
Run.on("open", function() if on then table.insert(log, { sim.now, "[OPEN]" }) end end)
Bot.play(sim, { bot }, 40, function() return person.run ~= nil end)
Cheats.run(person, "level", tostring(math.min(math.max(level, 1) + 1, 6)))
person.profile.settings.tutorial, person.profile.forges, person.profile.tour = "done", 3, nil
Cheats.run(person, "visit", tostring(level))
person.profile.cleared = level - 1 -- on a level nobody has beaten yet a full bag does not send anybody home
People.changed(person)
sim.step = 1 / 20 -- the way to the boss in big steps
local boss
local function kind() return person.run and person.run.kind end
for i = 1, 900 do
	Bot.play(sim, { bot }, 0.2)
	local run = person.run
	if run then
		for _, foe in run.fight.foes do
			if foe.boss and kind() == wanted then boss = foe end
		end
		if boss then break end
		if run.info then Cheats.run(person, "power", tostring(math.floor((run.ahead or run.info).recommended * 1.1))) end -- or the pretend player goes home to train
		if run.phase == "fight" then Cheats.run(person, "win") end
		for _, f in run.fight.fighters do f.hp = f.max end
	end
end
if not boss then print("no boss found, round kind", kind()) process.exit(1) end
Cheats.run(person, "power", tostring(math.floor(person.run.recommended)))
print("boss", boss.content or boss.id, "after", math.floor(sim.now), "s, phases", #(Content.boss[boss.content or ""] and Content.boss[boss.content].phases or {}) + 1)
sim.step = 1 / 60
on = true
local phases = Content.boss[boss.content] and Content.boss[boss.content].phases or {}
local start = sim.now
for p = 0, #phases do
	local share = if p == 0 then 0.95 else phases[p] - 0.05
	local till = sim.now + seconds
	table.insert(log, { sim.now, "[PHASE " .. (p + 1) .. "]" })
	while sim.now < till and person.run do
		boss.hp = boss.max * share
		for _, f in person.run.fight.fighters do f.hp = f.max end
		for _, foe in person.run.fight.foes do if foe ~= boss then foe.hp = math.min(foe.hp, 1) end end
		Bot.play(sim, { bot }, 1 / 60)
		local root = bot.player.Character.HumanoidRootPart.CFrame.Position
		for _, one in passes do
			if sim.now - one.t < 1 then
				local at = one.at()
				local far = math.sqrt((at.X - root.X) ^ 2 + (at.Z - root.Z) ^ 2)
				if far < one.best then one.best, one.when = far, sim.now - one.t end
			end
		end
	end
end
boss.hp = 1
Bot.play(sim, { bot }, 4)
on = false
local times, fars = {}, {}
for _, one in passes do table.insert(times, string.format("%.2f", one.when)) table.insert(fars, string.format("%.1f", one.best)) end
print("rings and arms that passed", #passes, "loudest at 0.45 s, closest at", table.concat(times, " "), "studs away", table.concat(fars, " "))
print("errors", #sim.errors)
local shown = {}
for _, e in sim.errors do local k = tostring(e):sub(1, 220) if not shown[k] then shown[k] = true print("  ", k) end end
local function list(t) local l = {} for k, n in t do table.insert(l, k .. "×" .. n) end table.sort(l) return table.concat(l, ", ") end
print("asked", list(asked))
print("not played", list(silent))
for name in asked do
	local word = name:match("^%w+%.(%a+)")
	if not Sounds.list[name] and not Sounds.words[name] and not (word and Sounds.words[word:lower()]) then print("UNKNOWN", name) end
end
if process.args[5] then
	local lines = {}
	for _, one in log do table.insert(lines, string.format("%.3f\t%s", one[1] - start, one[2])) end
	fs.writeFile(process.args[5], table.concat(lines, "\n"))
end
