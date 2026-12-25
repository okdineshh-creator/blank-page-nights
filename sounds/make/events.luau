--!nocheck
-- run from the project folder after a build: the sounds of the new run (walls, clock, loot, going home) and Feel.at, without a fight
local Harness = require("../../tests/harness")
local Bot = require("../../tests/bot")
local roblox = require("@lune/roblox")
local V3 = roblox.Vector3
local sim = Harness.server({ quiet = true, strict = false, step = 1 / 60 })
local bot = Bot.new(sim, "Tester", 101, { kind = "hand", dodge = 0.6, seed = 5, element = "fire" })
sim.localPlayer, sim.game:GetService("Players").LocalPlayer = bot.player, bot.player -- modules read it when they load
local Sounds = sim:need("ReplicatedStorage/Shared/Content/Sounds")
for file in Sounds.files do Sounds.files[file] = "file:" .. file end
local Content = sim:need("ReplicatedStorage/Shared/Content")
local Run = sim:need("StarterPlayer/StarterPlayerScripts/Client/Controllers/RunView")
local heard = {}
local on = Run.on
Run.on = function(event, fn) heard[event] = heard[event] or {} table.insert(heard[event], fn) return on(event, fn) end
local get = Harness.client(sim, bot.player)
local Sound, Screen = get("Sound"), get("Screen")
local Fx = sim:need("StarterPlayer/StarterPlayerScripts/Client/Fx")
local Feel = sim:need("StarterPlayer/StarterPlayerScripts/Client/Fx/Common/Feel")
sim:run(2, 1 / 60)
local real = Sound.play
local quiet = true
Sound.play = function(name, o)
	local ok = real(name, o)
	if not quiet and not name:find("^step") then print(string.format("  %6.2f  %-14s %s pitch %s", sim.now, name, ok and "plays" or "SILENT", tostring(o and o.pitch or 1))) end
	return ok
end
local function fire(event, e) print(string.format("%.2f %s", sim.now, event)) for _, fn in heard[event] or {} do local ok, why = pcall(fn, e) if not ok then print("   someone else fails:", tostring(why):sub(1, 90)) end end if not heard[event] then print("   nobody listens") end end
quiet = false
local part = require("@lune/process").args[1] or "events"
local at = bot.player.Character.HumanoidRootPart.CFrame.Position
local item = {}
for id, one in Content.lootItem do item[one.rank] = item[one.rank] or id end
local now = function() return sim.game:GetService("Workspace"):GetServerTimeNow() end
if part == "events" then
Run.area = "chimewick"; Run.phase = "gate"
fire("enter", { level = 1, area = "chimewick" }) sim:run(1.5, 1 / 60)
fire("gate", { id = 1, x = at.X, z = at.Z - 30 }) sim:run(1, 1 / 60)
fire("clear", { kind = "wave", index = 1, bonus = 0.04, x = at.X, z = at.Z, ink = 10, power = 5 })
fire("drop", { list = { { id = 1, item = item.F, x = at.X, z = at.Z }, { id = 2, item = item.B, x = at.X, z = at.Z } } }) sim:run(1, 1 / 60)
fire("drop", { list = { { id = 3, item = item.A, x = at.X, z = at.Z } } }) sim:run(1, 1 / 60)
fire("drop", { list = { { id = 4, item = item.SS, x = at.X, z = at.Z }, { id = 5, item = item.F, x = at.X, z = at.Z } } }) sim:run(1, 1 / 60)
for i = 1, 3 do fire("take", { list = { { item = item.F, n = 1 } }, count = i, room = 20 }) sim:run(0.3, 1 / 60) end
fire("bagFull", { count = 20, room = 20 }) fire("bagFull", { count = 20, room = 20 }) sim:run(1, 1 / 60)
fire("gate", { id = 2, x = at.X, z = at.Z - 30, back = now() + 7 }) sim:run(7.2, 1 / 60)
fire("round", { kind = "wave", index = 1, again = true }) sim:run(1, 1 / 60)
fire("gate", { id = 3, x = at.X, z = at.Z - 30, back = now() + 4 }) sim:run(2, 1 / 60)
Run.phase = "fight" print("a fight starts, the clock must fall silent") sim:run(3, 1 / 60) Run.phase = "gate"
fire("enter", { level = 2, area = "paperwood" }) sim:run(1, 1 / 60)
fire("over", { how = "home", level = 2 }) fire("bagHome", { list = {} }) sim:run(2, 1 / 60)
Run.area = nil
fire("leave", {}) sim:run(1, 1 / 60)
local root = bot.player.Character.HumanoidRootPart
print("moved by the end of the run: no travel sound") root.CFrame = root.CFrame + V3.new(300, 0, 0) sim:run(1, 1 / 60)
sim:run(9, 1 / 60)
print("to the training place: one travel sound") root.CFrame = root.CFrame + V3.new(600, 0, 0) sim:run(1.5, 1 / 60)
print("a few steps: none") root.CFrame = root.CFrame + V3.new(6, 0, 0) sim:run(1, 1 / 60)
else
quiet = true
for _, mode in { part } do
	local People = sim:need("ServerScriptService/Server/Systems/People")
	local person = People.get(bot.player)
	person.profile.settings.effects = mode person.profile.settings.flashes = if mode == "light" then "off" else "on" People.changed(person)
	sim:run(0.5, 1 / 60)
	for _, id in string.split(require("@lune/process").args[2], ",") do
		local word = id:match("%.(%w+)$")
		local before, most = #sim.errors, 0
		Feel.at(id, at, if word == "devil" then Content.devil elseif word == "hit" then nil else Content.rank[word])
		for _ = 1, 7 * 6 do sim:run(1 / 6, 1 / 30) most = math.max(most, Fx.count()) end
		print(mode, id, "errors", #sim.errors - before, "low", tostring(Screen.low()), "running", most, "after", Fx.count())
	end
	Feel.at("hit", at, "#FFB627") Feel.at("slam", at, roblox.Color3.fromHex("FF4F6D")) Feel.at("levelUp", at) sim:run(4, 1 / 30)
end
end
print("problems", #sim.errors)
local seen = {}
for _, e in sim.errors do local k = tostring(e):sub(1, 300) if not seen[k] then seen[k] = true print("  ", k) end end
