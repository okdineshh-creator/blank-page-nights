--!nocheck
-- How heavy the screens are while somebody plays the real game: how many pieces each layer has, how many of them change from
-- one frame to the next, and who changes them. Roblox draws a whole layer again when one piece of it changes, so a layer that
-- never rests should be small.
--   tools/bin/lune run tools/ui/weight -- phone 40 [power, times the recommended one] [level]
local process = require("@lune/process")

local args = { table.unpack(process.args) }
if args[1] == "--" then
	table.remove(args, 1)
end
local seconds, times, level = tonumber(args[2]) or 40, tonumber(args[3]) or 1.3, tonumber(args[4]) or 1
local real = require("./real")(args[1] or "phone")
real.lend("./looter", "tests/looter.luau")
local Bot = real.load("tests/bot.luau")
local sim = real.Harness.server()
local bot = Bot.new(sim, "Tester", 101, { kind = "hand", dodge = 0.9, element = "water", clan = "saltHerons", seed = 4 })
sim:run(1)
local SERVER, CLIENT = "ServerScriptService/Server/Systems/", "StarterPlayer/StarterPlayerScripts/Client/"
local People, Cheats = sim:need(SERVER .. "People"), sim:need(SERVER .. "Cheats")
local person = People.get(bot.player)
local profile = person.profile
profile.clan, profile.settings.tutorial, profile.forges, profile.stats.captains = "saltHerons", "done", 9, 9
for cheat, value in { level = tostring(level), book = "tideAtlas", booklevel = "12", beast = "drownlight" } do
	Cheats.run(person, cheat, value)
end
Cheats.run(person, "power", tostring(bot.Rounds.get(level, 3).recommended * times))
People.changed(person, true)
local get = real.Harness.client(sim, bot.player)
local Run = get("RunView")

local LOOKS = {
	GuiObject = { "Position", "Size", "Rotation", "Visible", "BackgroundTransparency", "BackgroundColor3", "ZIndex" },
	TextLabel = { "Text", "TextTransparency", "TextColor3", "TextSize" }, TextButton = { "Text", "TextTransparency", "TextColor3", "TextSize" },
	ImageLabel = { "Image", "ImageTransparency", "ImageColor3" }, CanvasGroup = { "GroupTransparency" }, UIScale = { "Scale" },
	UIStroke = { "Transparency", "Color", "Thickness" }, UIGradient = { "Offset", "Rotation", "Transparency" },
	BillboardGui = { "StudsOffsetWorldSpace", "Size", "Enabled" },
}
local function looks(thing)
	local all = {}
	for class, names in LOOKS do
		if thing.ClassName == class or class == "GuiObject" and thing:IsA("GuiObject") then
			for _, name in names do
				local ok, value = pcall(function()
					return thing[name]
				end)
				all[name] = if ok then tostring(value) else nil
			end
		end
	end
	return all
end
local function path(thing, top)
	local words = {}
	while thing and thing ~= top and #words < 4 do
		table.insert(words, 1, thing.Name)
		thing = thing.Parent
	end
	return table.concat(words, "/")
end

local before, frames, layers, who = nil, 0, {}, {}
local function look()
	local now = {}
	for _, layer in bot.player.PlayerGui:GetChildren() do
		if layer:IsA("LayerCollector") and layer.Enabled then
			local things = layer:GetDescendants()
			local row = layers[layer.Name] or { pieces = 0, changed = 0, most = 0, busy = 0 }
			layers[layer.Name] = row
			row.pieces = math.max(row.pieces, #things)
			local changed = 0
			for _, thing in things do
				now[thing] = looks(thing)
				local old = before and before[thing]
				if old then
					for name, value in now[thing] do
						if old[name] ~= value then
							changed += 1
							local key = `{layer.Name}: {path(thing, layer)}.{name}`
							who[key] = (who[key] or 0) + 1
						end
					end
				end
			end
			row.changed += changed
			row.most = math.max(row.most, changed)
			row.busy += if changed > 0 then 1 else 0
		end
	end
	return now
end

local count, phases = 0, {}
real.each = function()
	count += 1
	if count % 24 == 0 then
		before = look()
	elseif before then
		look()
		frames += 1
		phases[Run.phase] = (phases[Run.phase] or 0) + 1
		before = nil
	end
end
Bot.play(sim, { bot }, seconds)

local said = {}
for phase, n in phases do
	table.insert(said, `{phase} {n}`)
end
print(`{frames} pairs of frames looked at: {table.concat(said, ", ")}`)
local names = {}
for name in layers do
	table.insert(names, name)
end
table.sort(names, function(a, b)
	return layers[a].changed > layers[b].changed
end)
print("layer                 pieces  changes a frame  at most  frames with a change")
for _, name in names do
	local row = layers[name]
	print(string.format("%-22s %5d %12.1f %10d %14d%%", name, row.pieces, row.changed / frames, row.most, row.busy / frames * 100))
end
local keys = {}
for key in who do
	table.insert(keys, key)
end
table.sort(keys, function(a, b)
	return who[a] > who[b]
end)
print("what changes most (changes a frame):")
for i = 1, math.min(28, #keys) do
	print(string.format("%6.2f  %s", who[keys[i]] / frames, keys[i]))
end
