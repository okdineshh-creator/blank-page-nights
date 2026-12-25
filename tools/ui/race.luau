--!nocheck
-- A very strong player races through the waves of the real game, level after level. Says when a page opens by itself, when
-- something hides the fight screen, when two cards or two rows of pay lie over each other, and when a card lies over the sign
-- of the next barrier. Now and then the screens are written down, for tools/ui/clash.js and shoot.js.
--   tools/bin/lune run tools/ui/race -- phone 40 out/ui/race times=200 level=1 rebirths=0 auto=no every=1 rush=on
--   times = the power of the player, times what the last wave of the level asks for. tell=yes prints everything that happens
--   rush=off: the player has switched the speed run off, so there is a card for every wave and a choice at every barrier
local process = require("@lune/process")
local roblox = require("@lune/roblox")

-- Roblox's own camera does not run here. This one stands where that one does: behind the player, looking down
local BEHIND, DOWN = roblox.Vector3.new(0, 9.4, 16.5), roblox.CFrame.Angles(math.rad(-21.7), 0, 0)

local set, plain = { times = "200", level = "1", rebirths = "0", auto = "no", every = "1", tell = "no", rush = "on" }, {}
for _, arg in process.args do
	local key, value = string.match(arg, "^(%w+)=(.*)$")
	if key then
		assert(set[key], "no such setting: " .. key)
		set[key] = value
	elseif arg ~= "--" then
		table.insert(plain, arg)
	end
end
local seconds, output = tonumber(plain[2]) or 40, plain[3] or "out/ui/race"
local real = require("./real")(plain[1] or "phone")
real.lend("./looter", "tests/looter.luau")
local Bot = real.load("tests/bot.luau")
local sim = real.Harness.server()
local bot = Bot.new(sim, "Tester", 101, { kind = if set.auto == "yes" then "auto" else "hand", dodge = 0.9, element = "water", clan = "saltHerons", seed = 4 })
sim:run(1)

-- somebody who has been here for a while
local SERVER, CLIENT = "ServerScriptService/Server/Systems/", "StarterPlayer/StarterPlayerScripts/Client/"
local People, Cheats = sim:need(SERVER .. "People"), sim:need(SERVER .. "Cheats")
local person, level = People.get(bot.player), tonumber(set.level)
local profile, first = person.profile, bot.Rounds.get(level, 1)
profile.clan, profile.settings.tutorial, profile.forges, profile.rebirths = "saltHerons", "done", 9, tonumber(set.rebirths)
profile.stats.captains, profile.settings.race = 9, set.rush
for cheat, value in { level = set.level, book = "tideAtlas", booklevel = "12", beast = "drownlight" } do
	Cheats.run(person, cheat, value)
end
Cheats.run(person, "power", tostring(bot.Rounds.get(level, first.count).recommended * tonumber(set.times)))
People.changed(person, true)

local get = real.Harness.client(sim, bot.player)
local Run, UI, Library = get("RunView"), sim:need(CLIENT .. "UI"), sim:need(CLIENT .. "Library")
local Menu, Walls, Column = sim:need(CLIENT .. "UI/Screens/Menu"), sim:need(CLIENT .. "UI/Screens/Walls"), sim:need(CLIENT .. "UI/Screens/Column")
local Fit = sim:need(CLIENT .. "UI/Parts/Fit")

-- it only wants to go on: no loot, no shopping, no waiting at a barrier
function bot:piece()
	return nil
end
function bot:shop()
	return false
end
function bot:decide()
	if self.gate and self.gate.shut then
		self:ask("Leave")
	elseif self.gate then
		self.goes = true -- through the gap of the barrier
	end
end

local began, problems, said = sim.now, 0, {}
local function now(): string
	return string.format("%5.1f", sim.now - began)
end
local function tell(text)
	if set.tell == "yes" then
		print(now(), text)
	end
end
local function problem(text)
	if not said[text] then
		said[text] = true
		problems += 1
		print("problem", now(), text)
	end
end
local waves, levels = 0, {}
for _, event in { "enter", "round", "clear", "gate", "captain", "wild", "follow", "over", "leave" } do
	Run.on(event, function(e)
		e = e or {}
		if event == "clear" then
			waves += 1
		elseif event == "enter" then
			levels[e.level] = true
		end
		tell(`{event} {e.level or ""} {e.index or ""} {e.kind or ""} {e.boss or e.id or ""}`)
	end)
end
local cover, toast = UI.cover, UI.toast
function UI.cover(who, on)
	tell(`cover {who} {on}`)
	return cover(who, on)
end
function UI.toast(text, tone)
	tell("toast " .. tostring(text))
	return toast(text, tone)
end

local screens, shots, last = bot.player.PlayerGui, 0, sim.now
-- what the sign over the next barrier says, where it hangs, how long a card has been lying over it, and how many pictures of
-- a fight and between two fights show it
local sign, covered = "", 0
local seen = { fight = { 0, 0 }, gate = { 0, 0 } }
local function barrier()
	local board, words = screens:FindFirstChild("WallSign"), {}
	for _, item in if board and board.Enabled then board:GetDescendants() else {} do
		if item:IsA("TextLabel") and item.Text ~= "" then
			table.insert(words, item.Text)
		end
	end
	local place = if board then board.Adornee.CFrame.Position else nil
	local now = if #words > 0 then `{table.concat(words, " ")} at {math.floor(place.X + 0.5)}, {math.floor(place.Z + 0.5)}` else "nothing"
	if now ~= sign then
		sign = now
		tell("sign: " .. now)
	end
	local rows, row = Column.bottom() * Fit.unit, seen[Run.phase]
	covered = if rows > 0 and Walls.covers(Fit.w * Fit.unit / 2, rows, 200 * Fit.unit, rows) then covered + 1 / 30 else 0
	if covered > 0.4 then
		problem(`a card lies over the sign of the barrier in {Run.phase} {Run.index}`)
	end
	if row and not Run.race then
		row[1] += if #words > 0 then 1 else 0
		row[2] += 1
	end
end
local function count(layer, name): number
	local n, gui = 0, screens:FindFirstChild(layer)
	for _, item in if gui then gui:GetChildren() else {} do
		if item:IsA("GuiObject") and item.Name == name then
			n += 1
		end
	end
	return n
end
real.each = function()
	local body = bot.player.Character and bot.player.Character:FindFirstChild("HumanoidRootPart")
	if body and sim.camera.CameraType.Name ~= "Scriptable" then
		sim.camera.CFrame = roblox.CFrame.new(body.CFrame.Position + BEHIND) * DOWN
	end
	barrier()
	if Run.area == nil then
		return
	end
	if Menu.isOpen() then
		problem(`the page {Menu.current()} is open`)
	end
	if Library.holds() then
		problem("a show of the library runs")
	end
	if screens:FindFirstChild("Nights") then
		problem("the 28 nights are open")
	end
	if count("RunEnd", "Home") > 0 then
		problem("the card of the way home is open")
	end
	for _, name in { "Pay", "Card" } do
		if count("RoundCard", name) > 1 then
			problem(`{count("RoundCard", name)} of {name} at once`)
		end
	end
	if not screens.Hud.Enabled then
		problem(`the fight screen is hidden in {Run.phase} {Run.index}`)
	end
	if sim.now - last >= tonumber(set.every) then
		last = sim.now
		shots += 1
		real.shoot(string.format("%s-%02d.json", output, shots))
	end
end
while sim.now - began < seconds do
	sim:run(1 / 30)
	bot:step(1 / 30)
end
local n = 0
for _ in levels do
	n += 1
end
print(`race: {waves} waves in {n} levels in {seconds} seconds, {shots} pictures, {if problems == 0 then "nothing in the way" else problems .. " problems"}`)
for phase, row in seen do
	print(`the sign of the next barrier is there in {math.floor(row[1] / math.max(1, row[2]) * 100)} % of the time in "{phase}"`)
end
