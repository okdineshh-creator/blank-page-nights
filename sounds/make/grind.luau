--!nocheck
-- run from the project folder after a build: lune run sounds/make/grind
-- The real aura of Power Level Grinding through its four steps with the bass under it, and the notes of the jumping numbers.
local Bot = require("../../tests/bot")
local Harness = require("../../tests/harness")
local roblox = require("@lune/roblox")
local sim = Harness.server({ quiet = true, strict = false, step = 1 / 60 })
local bot = Bot.new(sim, "Tester", 101, { kind = "hand", dodge = 0.6, seed = 5, element = "earth" })
local Sounds = sim:need("ReplicatedStorage/Shared/Content/Sounds")
for file in Sounds.files do Sounds.files[file] = "file:" .. file end
local get = Harness.client(sim, bot.player)
local Sound, Painter = get("Sound"), get("Painter")
sim:run(12, 1 / 20)
local start, log, on = 0, {}, false
local real = Sound.play
Sound.play = function(name, o)
	local ok = real(name, o)
	if on and not string.find(name, "^world%.") and name ~= "seal.hum" and name ~= "fire.crackle" and name ~= "me.cloth" then table.insert(log, { sim.now - start, name, ok }) end
	return ok
end
local root = bot.player.Character:FindFirstChild("HumanoidRootPart")
sim.camera.CFrame = roblox.CFrame.new(root.CFrame.Position + roblox.Vector3.new(0, 6, 14))
start, on = sim.now, true
for step = 1, 4 do
	bot.player:SetAttribute("Aura", step)
	local count, first = {}, nil
	local from, till = #log, sim.now + 7
	while sim.now < till do -- the server takes it away again every second, because nobody really trains here
		if bot.player:GetAttribute("Aura") ~= step then bot.player:SetAttribute("Aura", step) end
		sim:run(1 / 60)
	end
	for i = from + 1, #log do
		local l = log[i]
		local key = l[2] .. (if l[3] then "" else " (not played)")
		count[key] = (count[key] or 0) + 1
		if (l[2] == "aura.step" or l[2] == "aura.full") and not first then first = l[1] end
	end
	local text = {}
	for name, n in count do table.insert(text, name .. " " .. n) end
	table.sort(text)
	print("step", step, "rises at", first and string.format("%.2f s", first) or "-", table.concat(text, ", "), "pieces", Painter.count and select(2, Painter.count()) or "")
end
bot.player:SetAttribute("Aura", 0)
local before = #log
sim:run(3)
print("after it", #log - before, "sounds more, pieces", select(2, Painter.count()))

-- the notes: one number, three, six
local function pitches(n)
	local seen, notes, t0 = {}, {}, sim.now
	for _ = 1, n do Sound.play("train.pop", { at = root.CFrame.Position + roblox.Vector3.new(0, 2, -8) }) end
	while sim.now - t0 < 0.8 do
		for _, d in sim.game:GetService("Workspace"):GetDescendants() do
			if d.ClassName == "Sound" and d.Parent.Name == "Voice" and (math.abs(d.PlaybackRegion.Min - 185) < 0.01 or math.abs(d.PlaybackRegion.Min - 185.38) < 0.01) then
				local key = tostring(d) .. string.format("%.3f", d.PlaybackSpeed)
				if not seen[d] or seen[d] ~= d.PlaybackSpeed then
					seen[d] = d.PlaybackSpeed
					table.insert(notes, string.format("%.2f s %.3f", sim.now - t0, d.PlaybackSpeed))
				end
			end
		end
		sim:run(1 / 60)
	end
	print(n, "numbers:", table.concat(notes, ", "))
end
for _, n in { 1, 3, 6 } do pitches(n) sim:run(1) end
print("errors", #sim.errors, sim.errors[1])
