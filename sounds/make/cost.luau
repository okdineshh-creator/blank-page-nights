--!nocheck
-- What each part of the phone side costs per picture while fighting. run from the project folder after a build: lune run sounds/make/cost <seconds> <full|light>
local Bot = require("../../tests/bot")
local Harness = require("../../tests/harness")
local Sim = require("../../tools/lune/sim")
local process = require("@lune/process")
local roblox = require("@lune/roblox")
local seconds = tonumber(process.args[1]) or 60
local sim = Harness.server({ quiet = true, strict = false, step = 1 / 60 })
sim.camera.ViewportSize = sim.viewport or sim.camera.ViewportSize
local bot = Bot.new(sim, "Tester", 101, { kind = "hand", dodge = 0.6, seed = 5, element = "earth" })
local Sounds = sim:need("ReplicatedStorage/Shared/Content/Sounds")
for file in Sounds.files do Sounds.files[file] = "file:" .. file end
local cost, calls, worst = {}, {}, {}
local function timed(name, fn)
	return function(...)
		local t = os.clock()
		local out = table.pack(fn(...))
		local took = os.clock() - t
		cost[name] = (cost[name] or 0) + took
		calls[name] = (calls[name] or 0) + 1
		worst[name] = math.max(worst[name] or 0, took)
		return table.unpack(out, 1, out.n)
	end
end
local RS = sim.game:GetService("RunService")
local meta = getmetatable(Sim.signalOf(RS, "Heartbeat")).__index
local connect = meta.Connect
local client = false
local watched = { [Sim.signalOf(RS, "Heartbeat")] = "Heartbeat", [Sim.signalOf(RS, "RenderStepped")] = "RenderStepped" }
meta.Connect = function(self, fn)
	if client and watched[self] then
		local s, l = debug.info(fn, "sl")
		fn = timed(string.match(tostring(s), "([%w_]+/?[%w_]*)[%.\"]?l?u?a?u?\"?%]?$") .. ":" .. l .. " " .. watched[self], fn)
	end
	return connect(self, fn)
end
client = true
local Painter = sim:need("StarterPlayer/StarterPlayerScripts/Client/Controllers/Painter")
local each = Painter.each
Painter.each = function(order, fn)
	local s, l = debug.info(fn, "sl")
	return each(order, timed("  painter " .. string.match(tostring(s), "([%w_]+)[%.\"]?l?u?a?u?\"?%]?$") .. ":" .. l, fn))
end
local get = Harness.client(sim, bot.player)
local Fx = sim:need("StarterPlayer/StarterPlayerScripts/Client/Fx")
for _, one in sim.renderSteps do one.fn = timed("step " .. one.name, one.fn) end
local People = sim:need("ServerScriptService/Server/Systems/People")
local person = People.get(bot.player)
person.profile.settings.effects = process.args[2] or "light"
People.changed(person)
local wrapped = {}
local realPlay = Fx.play
Fx.play = function(id, ...)
	local e = Fx.entry(id)
	if e and not wrapped[e] then wrapped[e] = true if e.draw then e.draw = timed("    fx " .. id, e.draw) end end
	return realPlay(id, ...)
end
local Sound = get("Sound")
local realSound = Sound.play
Sound.play = function(...)
	local root = bot.player.Character and bot.player.Character:FindFirstChild("HumanoidRootPart")
	if root then sim.camera.CFrame = roblox.CFrame.new(root.CFrame.Position + roblox.Vector3.new(0, 9, 17)) end
	return realSound(...)
end
-- into the first fight, then the clock of this measurement starts
for _ = 1, 40 do
	Bot.play(sim, { bot }, 0.5)
	if bot.phase == "hub" and bot.setsOut then bot:ask("EnterLevel", 1) end
	if bot.phase == "fight" then break end
end
table.clear(cost) table.clear(calls) table.clear(worst)
local before, began = os.clock(), sim.now
Bot.play(sim, { bot }, seconds)
local pictures = (sim.now - began) * 60
print(string.format("%.0f s of fight on %s, everything together %.2f ms a picture, errors %d", sim.now - began, process.args[2] or "light", (os.clock() - before) / pictures * 1000, #sim.errors))
local list = {}
for name, c in cost do table.insert(list, { name, c / pictures * 1000, c / calls[name] * 1000, worst[name] * 1000, calls[name] }) end
table.sort(list, function(a, b) return a[2] > b[2] end)
for i = 1, math.min(46, #list) do local v = list[i] print(string.format("%-46s %6.2f ms a picture   %6.2f ms each   worst %6.1f   %d times", v[1], v[2], v[3], v[4], v[5])) end
