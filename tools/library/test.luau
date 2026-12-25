--!nocheck
-- Runs the summon show in the built game on the test machine, with a pretend phone.
--   tools/library/test.sh            every check, side by side
--   tools/library/test.sh skip       one of them
-- Checks: the show runs from the first tap to the card, Skip works everywhere, everything is put back afterwards,
-- a broken module never keeps the screen, and no frame asks for something Roblox does not have.
local process = require("@lune/process")
local roblox = require("@lune/roblox")
local Harness = require("../../tests/harness")
local Sim = require("../lune/sim")
local Enum, Color3, Vector3, Vector2, CFrame = roblox.Enum, roblox.Color3, roblox.Vector3, roblox.Vector2, roblox.CFrame

local only = process.args[1]
local bad, good = 0, 0
local function check(what, ok, more)
	if ok then
		good += 1
	else
		bad += 1
		print("  FAIL " .. what .. (if more then " (" .. tostring(more) .. ")" else ""))
	end
end

-- parts of Roblox the test machine does not have
roblox.implementMethod("Lighting", "GetSunDirection", function(self)
	local hour = (self.ClockTime - 6) / 12 * math.pi
	local lat = math.rad(self.GeographicLatitude)
	return Vector3.new(math.cos(hour), math.sin(hour) * math.cos(lat), math.sin(hour) * math.sin(lat)).Unit
end)

local LIGHT = { "Ambient", "OutdoorAmbient", "Brightness", "ColorShift_Top", "ColorShift_Bottom", "ClockTime", "GeographicLatitude", "FogStart", "FogEnd", "FogColor", "ExposureCompensation" }

-- the whole game: a server that has just started and one phone
local function phone(options)
	options = options or {}
	local sim = Harness.new({ quiet = true, strict = false, flags = { touch = true }, viewport = options.viewport })
	local game = sim.game
	local built = options.open and game:GetService("ReplicatedStorage").Shared.Content.Ten:FindFirstChild(options.open)
	if built then -- one of the ten devils is open already
		sim:need("ReplicatedStorage/Shared/Content/Ten/" .. options.open).open = true
	end
	sim:start("ServerScriptService/Server")
	sim:run(0.2)
	if options.open then
		local Content = sim:need("ReplicatedStorage/Shared/Content")
		Content.book.blackWindow = table.clone(Content.book.blackWindow) -- a grimoire of its own
		Content.book.blackWindow.withBeast, Content.book.blackWindow.element = options.open, "earth"
		if not built then -- not even finished: it comes in the body of another one
			local row = table.clone(Content.beast.naberius)
			row.id, row.name, row.title, row.element = options.open, "Not Built Yet", "Heavier than every page he has ever stood on", "earth"
			Content.beast[row.id] = row
			local body = roblox.Instance.new("ModuleScript")
			body.Name, body.Parent = row.id, game:GetService("ReplicatedStorage").Shared.Looks.Beasts
			sim.modules[body] = { value = sim:need("ReplicatedStorage/Shared/Looks/Beasts/naberius") }
		end
	end
	local folder = game:GetService("ReplicatedStorage"):FindFirstChild(sim:need("ReplicatedStorage/Shared/Net").Folder)
	local remotes = {}
	for _, thing in folder:GetChildren() do
		remotes[thing.Name] = thing
	end
	local lighting = game:GetService("Lighting")
	local guiService = game:GetService("GuiService")
	guiService.TouchControlsEnabled = true
	guiService.ReducedMotionEnabled = false
	guiService.TopbarInset = roblox.Rect.new(170, 0, sim.viewport.X, 58)
	local pads = game:GetService("UserInputService")
	pads.TouchEnabled, pads.MouseEnabled, pads.KeyboardEnabled, pads.GamepadEnabled = true, false, false, false
	sim.keep2 = { folder, remotes, lighting, guiService, pads }
	-- the test machine does not work out sizes: a screen fills the phone, everything on it gets a plain size
	sim.env.Instance = { new = function(class, parent)
		local i = roblox.Instance.new(class)
		if i:IsA("GuiBase2d") then
			i.AbsolutePosition, i.AbsoluteSize = Vector2.new(0, 0), if i:IsA("LayerCollector") then sim.viewport else Vector2.new(100, 100)
		end
		if parent then
			i.Parent = parent
		end
		return i
	end }
	local me = sim:join("Tester", 101)
	lighting.Brightness, lighting.ClockTime, lighting.FogEnd = 2.5, 21, 900
	lighting.Ambient = Color3.fromRGB(40, 50, 60)
	local bloom = roblox.Instance.new("BloomEffect")
	bloom.Name = "WorldBloom"
	bloom.Parent = lighting
	local air = roblox.Instance.new("Atmosphere")
	air.Density = 0.4
	air.Parent = lighting
	local p = { sim = sim, me = me, remotes = remotes, lighting = lighting, bloom = bloom, air = air }
	local Stage = sim:need("StarterPlayer/StarterPlayerScripts/Client/Library/Stage")
	local new = Stage.new
	Stage.new = function(low, detail)
		if options.detail then -- 1 weak phone, 2 phone, 3 computer
			low, detail = options.detail == 1, options.detail
		end
		p.stage, p.stages = new(low, detail), (p.stages or 0) + 1
		return p.stage
	end
	p.get = Harness.client(sim, me)
	p.Library = sim:need("StarterPlayer/StarterPlayerScripts/Client/Library")
	p.Actions = p.get("Actions")
	local People = sim:need("ServerScriptService/Server/Systems/People")
	-- a result straight from the wire
	function p.reveal(result)
		Sim.signalOf(remotes.Reveal, "OnClientEvent"):Fire(Sim.copy(result))
	end
	-- changes the save on the server
	function p.save(changes)
		local person = People.get(me)
		for name, value in changes do
			person.profile[name] = value
		end
		People.changed(person)
		sim:run(0.4)
	end
	p.profile = function()
		return People.get(me).profile
	end
	function p.look()
		local list = {}
		for _, name in LIGHT do
			list[name] = tostring(lighting[name])
		end
		list.bloom, list.air, list.effects = bloom.Enabled, air.Density, #lighting:GetChildren()
		list.camera, list.fov = sim.camera.CameraType.Name, sim.camera.FieldOfView
		list.touch = guiService.TouchControlsEnabled
		list.keys = sim.actions.LibraryKeys == nil and sim.actions.LibraryStill == nil
		list.step = sim.renderSteps.LibraryShow == nil
		list.set = game:GetService("Workspace"):FindFirstChild("EndlessLibrary") == nil
		list.gui = me.PlayerGui:FindFirstChild("LibraryShow") == nil or me.PlayerGui.LibraryShow.Enabled == false
		return list
	end
	-- the world may still be fading its own light, so numbers only have to be very close
	local function near(a, b)
		if type(a) ~= "string" or type(b) ~= "string" then
			return a == b
		end
		local x, y = string.split(a, ", "), string.split(b, ", ")
		for i, one in x do
			local m, n = tonumber(one), tonumber(y[i] or "")
			if not (m and n and math.abs(m - n) < 0.002) and one ~= y[i] then
				return false
			end
		end
		return #x == #y
	end
	function p.same(what, before)
		local now = p.look()
		for name, value in before do
			check(`{what}: {name} is put back`, near(now[name], value), `{value} became {now[name]}`)
		end
	end
	-- words on the screen now
	function p.words()
		local list = {}
		for _, thing in me.PlayerGui.LibraryShow:GetChildren() do
			if thing:IsA("TextLabel") and thing.Visible and thing.TextTransparency < 0.5 then
				list[thing.Text] = true
			end
		end
		return list
	end
	-- the strokes of ink between two pictures
	function p.covered()
		for _, thing in me.PlayerGui.LibraryShow:GetDescendants() do
			if thing.Name == "Curtain" then
				return thing.BackgroundTransparency < 0.98
			end
		end
		error("there is no curtain")
	end
	function p.tap()
		for _, thing in me.PlayerGui.LibraryShow:GetChildren() do
			if thing.Name == "Tap" then
				Sim.signalOf(thing, "InputBegan"):Fire({ UserInputType = Enum.UserInputType.Touch })
			end
		end
	end
	function p.press(name)
		local thing = me.PlayerGui.LibraryShow:FindFirstChild(name)
		if thing and thing.Visible then
			Sim.signalOf(thing, "Activated"):Fire()
			return true
		end
		return false
	end
	return p
end

local BEAST = { source = "vessel", aspect = "bright", before = 4, pity = 10, items = { { kind = "beast", id = "puddle", isNew = true, star = 0 } } }
-- the biggest result there is
local DEVIL = {
	source = "forge", aspect = "burning", luck = "ultra", sure = "S", lean = "fire", factor = 1.25, work = { id = 7, most = 0.25 },
	loot = { { id = "gem", n = 4 }, { id = "gem", n = 4 }, { id = "horn", n = 4 }, { id = "gem", n = 4 }, { id = "gem", n = 4 } },
	items = { { kind = "beast", id = "overlord", rank = "SS", devil = true, isNew = true, star = 0 }, { kind = "book", id = "cinderbound", isNew = true, star = 0 } },
}
local function forged(rank, id, more)
	local item = { kind = "beast", id = id or "puddle", rank = rank, isNew = true, star = 0 }
	for name, value in more or {} do
		item[name] = value
	end
	return { source = "forge", aspect = "bright", luck = "none", loot = { { id = "shard", n = 20 } }, lean = "water", factor = 1.1, work = { id = 3, most = 0.25 }, items = { item } }
end
local ALLY = { source = "vessel", aspect = "burning", before = 7, pity = 6, items = { { kind = "ally", id = "ringer", isNew = false, star = 2 } } }

local function errors(p, expected)
	local list = {}
	for _, text in p.sim.errors do
		if not (expected and string.find(text, expected, 1, true)) then
			table.insert(list, text)
		end
	end
	-- a part of the game that another thread is still building must not hide a mistake of the show
	local mine, other = {}, {}
	for _, text in list do
		table.insert(if string.find(text, "Client.Library", 1, true) then mine else other, text)
	end
	check("no errors", #mine == 0, mine[1])
	if other[1] then
		print("  not from the show: " .. string.sub(other[1], 1, 220))
	end
end

local function run(name, fn)
	if only and only ~= name then
		return
	end
	local from = os.clock()
	fn()
	print(string.format("%s, %.1f s", name, os.clock() - from))
end

-- waits until a word is on the screen, tapping if asked. Returns the seconds it took
local function wait(p, word, tapping, most)
	local time = 0
	while time < (most or 40) do
		if tapping then
			p.tap()
		end
		p.sim:run(0.2)
		time += 0.2
		if p.words()[word] then
			return time
		end
	end
	return math.huge
end

run("whole", function()
	-- exactly what a new player goes through: a book, a wild beast, the first vessel, another one
	local p = phone()
	p.sim:run(2)
	local before = p.look()
	check("not busy before", not p.Library.busy())
	p.Actions.chooseElement("fire")
	p.sim:run(0.4)
	check("busy with the first book", p.Library.busy())
	local time = wait(p, "Continue")
	print(string.format("  first book: %.1f s", time))
	check("first book has a card", p.words()["Matchbook"] or p.words()["Hearthbook"])
	p.press("close")
	p.sim:run(1)
	check("free after the book", not p.Library.busy())
	p.same("after the first book", before)

	local area = p.sim:need("ReplicatedStorage/Shared/Content").openAreas[1].id
	p.save({ torn = 65, wild = { puddle = 1 }, areas = { [area] = { open = true, colour = 40, captain = 1, depth = 1, bookPity = 0 } } })
	p.Actions.openVessel()
	p.sim:run(0.4)
	check("busy with the first vessel", p.Library.busy())
	time = wait(p, "Continue", true)
	print(string.format("  first vessel, tapping: %.1f s", time))
	check("the first vessel holds an ally", p.words()["Ally knight"])
	check("nothing counts down to a beast that never comes", not p.words()["Sure beast in"] and not p.words()["A beast answered"])
	check("another one can be filled", p.press("again"))
	time = wait(p, "Continue")
	print(string.format("  second vessel, by itself: %.1f s", time))
	check("the second one is short", time < 11)
	check("pages were paid", p.profile().torn == 25, p.profile().torn)
	p.press("again")
	time = wait(p, "Continue")
	check("no more pages, so only Continue", not p.words()["Fill another"])
	p.press("close")
	p.sim:run(1)
	check("free at the end", not p.Library.busy())
	p.same("after three vessels", before)
	errors(p)
end)

run("alone", function()
	-- nobody touches the phone: the show carries on and closes by itself
	local p = phone()
	p.sim:run(2)
	p.save({ vessels = 1 })
	p.reveal(BEAST)
	local time = wait(p, "Continue", false, 60)
	print(string.format("  nobody taps: %.1f s to the card", time))
	check("reaches the card without a tap", time < 45, time)
	p.sim:run(26)
	check("closes by itself", not p.Library.busy())
	errors(p)
end)

-- hands over every show that starts
local function watch(p)
	local Show = p.sim:need("StarterPlayer/StarterPlayerScripts/Client/Library/Show")
	local real, box = Show.new, {}
	Show.new = function(...)
		box.show = real(...)
		return box.show
	end
	return box
end

-- Skip in every phase, for a knight and for a devil
local SKIP = {
	skip = { result = ALLY, name = "Ringer", button = "Continue", phases = { "enter", "fill", "hush", "split", "pull", "land", "crack", "climb" } },
	skip2 = { result = DEVIL, name = "Infernal Overlord", button = "See its grimoire", phases = { "press", "dread", "tear", "climb", "gift" } },
}
for name, plan in SKIP do
run(name, function()
	local p = phone()
	p.sim:run(3)
	local before = p.look()
	local box = watch(p)
	for _, phase in plan.phases do
		p.reveal(plan.result)
		box.show = nil
		for _ = 1, 800 do
			p.sim:run(0.05)
			if box.show and box.show.phase == phase and box.show.t > 0.1 then
				break
			end
		end
		check("reached " .. phase, box.show and box.show.phase == phase)
		check("Skip in " .. phase, p.press("skip"))
		check("card after Skip in " .. phase, wait(p, plan.button, false, 4) < 4 and p.words()[plan.name])
		p.press("close")
		if plan.result == DEVIL then
			check("then its grimoire, after Skip in " .. phase, wait(p, "Continue", false, 5) < 5 and p.words()["Cinderbound"])
			p.press("close")
		end
		p.sim:run(0.8)
		check("free after Skip in " .. phase, not p.Library.busy())
	end
	p.same("after skipping", before)
	errors(p)
end)
end

run("real", function()
	-- the server itself forges: the first beast, the same again with the button, ten at once, Ultra Luck, and the devil that has to come
	local p = phone()
	p.sim:run(3)
	local before = p.look()
	local box = watch(p)
	p.save({ book = "matchbook", books = { matchbook = { level = 1 } }, loot = { scrap = 900, horn = 900 }, ultra = 2, lucky = 1 })
	local function forge(what, ...)
		box.show = nil
		p.Actions.ask("Forge", ...)
		p.sim:run(0.5)
		check(what .. ": the show starts", p.Library.busy() and box.show ~= nil)
		return box.show
	end
	local function finish(what, card)
		local time = wait(p, card, true, 60)
		check(what .. ": reaches its card", time < 60)
		return time
	end
	local have = p.profile().loot.scrap
	local show = forge("the first forge", "beast.F", 1, "none")
	if show then
		print(string.format("  the first forge: %.1f s, %s, rank %s", finish("the first forge", "Continue"), show.win.name, show.win.letter))
		check("the first forge is long", not show.short)
		check("it is the lesson", show.work and show.work.kind.lesson)
		check("its promise was kept", show.sure and show.win.step >= show.sure)
		check("the loot was paid", p.profile().loot.scrap < have, p.profile().loot.scrap)
		check("the beast is saved", p.profile().beasts[show.win.id] ~= nil)
		local Mix = p.sim:need("ReplicatedStorage/Shared/Rules/Mix")
		local own, points = p.profile().beasts[show.win.id], show.work and show.work.points
		check("the blows were counted", points and points > 0 and points <= 100, points)
		check("and made it stronger", points and math.abs((own.factor or 0) - (show.work.factor + Mix.worked(points))) < 1e-6, own.factor)
		p.sim:run(2) -- until the number has stopped climbing
		local Loot, Wins = p.sim:need("ReplicatedStorage/Shared/Rules/Loot"), p.sim:need("StarterPlayer/StarterPlayerScripts/Client/Library/Wins")
		local worth = `+{Wins.percent(Loot.beastShare(show.win.id, own))} power`
		check("the card promises what the fight counts", p.words()[worth], worth)
		local far = { rank = "D", star = 2, level = 7, factor = 1.3 }
		local win = Wins.read({ kind = "beast", id = "cairnhorn", rank = far.rank, star = far.star, level = far.level, factor = far.factor })
		check("on a far level too", math.abs(win.share * win.factor - Loot.beastShare("cairnhorn", far)) < 1e-9, win.share)
		check("from there the way leads to the first wall", not p.words()["Forge another"] and not p.press("again"))
		p.press("close")
		p.sim:run(1)
	end
	show = forge("the second forge", "beast.F", 1, "none")
	if show then
		finish("the second forge", "Continue")
		check("the second one is short", show.short and show.work.kind.strikes == 3)
		box.show = nil
		check("the same can be forged again", p.press("again"))
		p.sim:run(1.6)
		check("and the server does it", box.show ~= nil and box.show.short)
		check("this time with a single blow", box.show and box.show.work and box.show.work.kind.strikes == 1)
		finish("the same again", "Continue")
		check("one more is left in this row", p.words()["Forge another"])
		p.press("close")
		p.sim:run(1)
	end
	show = forge("the last of three", "beast.F", 1, "none")
	if show then
		finish("the last of three", "Continue")
		p.sim:run(1)
		check("then the forge rests and nothing offers another", not p.words()["Forge another"] and not p.press("again"))
		p.press("close")
		p.sim:run(1)
	end
	p.save({ forgeFree = -1 }) -- bought: from here on the forge never rests
	show = forge("ten at once", "beast.F", 10, "none")
	if show then
		print(string.format("  ten at once: %.1f s, the best is %s, rank %s", finish("ten at once", "See all 10"), show.win.name, show.win.letter))
		check("all ten are there", show.all and #show.all == 10, show.all and #show.all)
		local best = 0
		for _, other in show.all or {} do
			best = math.max(best, other.step)
		end
		check("the best one gets the show", show.win.step == best)
		p.press("close") -- turns to the list
		p.sim:run(1)
		check("the list counts them", p.words()["10 beasts"])
		p.press("close")
		p.sim:run(1)
	end
	-- closes a card, and the one behind it if it was a devil's
	local function bookOf(devil) -- nil for one of the ten whose grimoire is not written yet
		return p.sim:need("ReplicatedStorage/Shared/Content").book[p.sim:need("ReplicatedStorage/Shared/Content/Born").books[devil] or ""]
	end
	local function away(devil)
		p.press("close")
		local book = devil and bookOf(devil)
		if book then
			check("its grimoire has a card of its own", wait(p, "Continue", false, 6) < 6 and p.words()[book.name], book.name)
			p.press("close")
		end
		p.sim:run(1)
	end
	show = forge("Ultra Luck", "beast.S", 1, "ultra")
	if show then
		finish("Ultra Luck", if show.win.devil and bookOf(show.win.id) then "See its grimoire" else "Continue")
		check("Ultra Luck gives S or better", show.win.step >= 7, show.win.letter)
		away(show.win.devil and show.win.id)
	end
	-- one in ten thousand by itself, so the odds are turned up for this one forge
	local Grind = p.sim:need("ReplicatedStorage/Shared/Content/Grind")
	local odds, from = Grind.Beast.devilChance, Grind.Beast.devilFrom
	Grind.Beast.devilChance, Grind.Beast.devilFrom = 100, 0 -- and the lock on the first level is off
	local all = Grind.Beast.born.devil
	Grind.Beast.born.devil = if process.args[2] then { [process.args[2]] = 1 } else all -- "real halfpast" makes this one come
	show = forge("the devil", "beast.F", 1, "none") -- out of the poorest forge there is
	Grind.Beast.devilChance, Grind.Beast.devilFrom, Grind.Beast.born.devil = odds, from, all
	if show then
		local book = bookOf(show.win.id) -- any of them can come
		print(string.format("  the devil: %.1f s, %s, %s", finish("the devil", if book then "See its grimoire" else "Continue"), show.win.name, if book then "with " .. book.name else "it has no grimoire yet"))
		check("the devil has to come", show.win.devil and Grind.Beast.devils[show.win.id] ~= nil, show.win.id)
		check("nothing gives it away before", show.luck ~= "ultra" and not show.sure)
		if book then
			check("and brings its grimoire", show.gift and show.gift.id == book.id, show.gift and show.gift.id)
			check("the grimoire is saved", p.profile().books[book.id] ~= nil, book.id)
		else
			check("and no empty place for a grimoire", show.gift == nil, show.gift and show.gift.id)
		end
		away(show.win.id)
	end
	check("free at the end", not p.Library.busy())
	p.same("after real forges", before)
	errors(p)
end)

run("forge", function()
	-- one beast of every rank, a promised rank, a better double, points, and the button that forges again
	local p = phone()
	p.sim:run(3)
	local before = p.look()
	local box = watch(p)
	local asked
	p.Actions.ask = function(...)
		asked = { ... }
	end
	local function card(result, name)
		p.reveal(result)
		p.sim:run(0.4)
		local time = wait(p, "Continue", true, 40)
		check(`{name}: reaches the card`, time < 40, time)
		return time
	end
	local letters = {}
	for i, rank in { "F", "E", "D", "C", "B", "A", "S", "SS" } do
		local result = forged(rank)
		result.first = i == 1
		local time = card(result, rank)
		letters[i] = string.format("%s %.1f", rank, time)
		check(rank .. " is on the card", p.words()["Rank " .. rank] and p.words()[rank])
		check(rank .. " is the last step it reaches", box.show.win.step == i)
		check(rank .. ": only the first forge is long", box.show.short == (i > 1))
		p.press("close")
		p.sim:run(0.8)
	end
	print("  seconds to each card, tapping: " .. table.concat(letters, ", "))

	local sure = forged("SS")
	sure.luck, sure.sure = "ultra", "S"
	p.reveal(sure)
	p.sim:run(1.6)
	check("the promise is on the screen", p.words()["Ultra Luck"] and p.words()["S or better for sure"])
	wait(p, "Continue", true, 40)
	p.press("close")
	p.sim:run(0.8)

	card(forged("C", nil, { isNew = false, from = "D", star = 1 }), "a better double")
	check("says how it got better", p.words()["Better rank: D to C"])
	p.press("close")
	p.sim:run(0.8)
	local again = forged("D", nil, { isNew = false, ultra = 3 })
	again.again = { recipe = "beast", count = 1, charm = "lucky" }
	card(again, "a double")
	check("says what it gave", p.words()["You have it already: +3 Ultra Luck"])
	check("can be forged again", p.press("again"))
	check("asks for the same forge", asked and asked[1] == "Forge" and asked[2] == "beast" and asked[3] == 1 and asked[4] == "lucky")
	p.reveal(forged("E"))
	check("the next one follows", wait(p, "Rank E", true, 20) < 20)
	check("and cannot be forged again", not p.words()["Forge another"])
	p.press("close")
	p.sim:run(0.8)

	-- a forged grimoire is certain, so it takes the way of the books
	card({ source = "forge", loot = { { id = "gem", n = 12 }, { id = "bellTongue", n = 1 } }, items = { { kind = "book", id = "tideAtlas", isNew = true, star = 0 } } }, "a forged book")
	check("the book is on the card", p.words()["Tide Atlas"])
	p.press("close")
	p.sim:run(0.8)
	check("free at the end", not p.Library.busy())
	p.same("after forging", before)
	errors(p)
end)

run("hands", function()
	-- the player heats and strikes: a perfect hand, one that never taps, Skip on the way, and the calm version
	local p = phone()
	p.sim:run(3)
	local before = p.look()
	local box = watch(p)
	local Forge = p.sim:need("StarterPlayer/StarterPlayerScripts/Client/Library/Forge")
	local asked = {}
	p.Actions.ask = function(...)
		table.insert(asked, { ... })
	end
	-- plays one forge. hand(show) is asked every frame if it taps now
	local function play(result, hand, button)
		asked, box.show = {}, nil
		p.reveal(result)
		local order, seen, last = {}, {}, nil
		for _ = 1, 1600 do
			p.sim:run(1 / 40)
			local show = box.show
			if show and show.phase ~= last then
				last = show.phase
				table.insert(order, last)
			end
			for word in p.words() do
				seen[word] = true
			end
			if show and hand and hand(show) then
				p.tap()
			end
			if seen[button or "Continue"] then
				break
			end
		end
		return table.concat(order, " "), seen, box.show
	end
	local function close()
		p.press("close")
		p.sim:run(1)
	end
	local function good(show)
		if show.phase == "strike" then
			return (Forge.ring(show) or 0) >= 1
		end
		return show.phase == "heat"
	end
	local ALL = "melt heat strike press climb card"

	local result = forged("A")
	result.long = true
	local order, seen, show = play(result, good)
	check("the first forge has every part", order == "enter " .. ALL, order)
	check("five blows, all of them perfect", #show.work.struck == 5 and #show.work.pumped == 6 and seen.Perfect and not seen.Late and not seen.Early, table.concat(show.work.words, " "))
	check("the forge factor is on the screen", seen["Forge factor"] and seen["x1.35"])
	check("the server hears of it once", #asked == 1 and asked[1][1] == "ForgeWork" and asked[1][2] == 3 and asked[1][3] >= 98, asked[1] and asked[1][3])
	check("the card shows what it became", seen["x1.35"] and seen["Rank A"])
	local best = show.win.step
	close()

	order, seen, show = play(forged("A"), nil)
	check("nobody taps: it still gets there", order == "enter " .. ALL, order)
	check("only a little weaker", #asked == 1 and asked[1][3] > 15 and asked[1][3] < 45, asked[1] and asked[1][3])
	check("and never another rank", show.win.step == best)
	check("the later ones are shorter", #show.work.struck == 3 and #show.work.pumped == 3)
	close()

	for _, phase in { "enter", "melt", "heat", "strike", "press" } do
		asked, box.show = {}, nil
		p.reveal(forged("S"))
		for _ = 1, 600 do
			p.sim:run(0.05)
			if box.show and box.show.phase == phase and box.show.t > 0.1 then
				break
			end
		end
		check("reached " .. phase, box.show and box.show.phase == phase)
		check("Skip in " .. phase, p.press("skip"))
		check("card after Skip in " .. phase, wait(p, "Continue", false, 4) < 4 and p.words()["Rank S"])
		check("Skip in " .. phase .. " still counts once", #asked == 1 and asked[1][1] == "ForgeWork" and (phase == "press" or asked[1][3] == 50), asked[1] and asked[1][3])
		close()
	end

	-- a server that does not count the work, and several at once
	result = forged("C")
	result.work, result.factor, result.lean = nil, nil, nil
	order, seen = play(result, good)
	check("without a number nothing is sent", #asked == 0 and not seen["Forge factor"])
	close()
	result = forged("B")
	for i = 2, 5 do
		result.items[i] = { kind = "beast", id = "amberhorn", rank = "E", isNew = i == 2, star = 0, ultra = if i == 2 then nil else 1 }
	end
	order, seen, show = play(result, good, "See all 5")
	check("several at once: one blow", #show.work.struck == 1 and #show.work.pumped == 0 and order == "enter melt strike press climb card", order)
	close()
	check("the list knows the factor", wait(p, "5 beasts", false, 3) < 3 and p.words()["Forge factor x1.35"])
	close()

	-- flashes off: no slow blink, no shaking, no flash
	p.sim.game:GetService("GuiService").ReducedMotionEnabled = true
	order, seen, show = play(forged("SS"), good)
	check("the calm version is complete", order == "enter " .. ALL and show.calm and seen["Rank SS"], order)
	close()
	p.sim.game:GetService("GuiService").ReducedMotionEnabled = false
	check("free at the end", not p.Library.busy())
	p.same("after working the forge", before)
	errors(p)
end)

run("first", function()
	-- the first beast of a new player: four bowls, and every step waits until the player does something
	local p = phone()
	p.sim:run(3)
	local before = p.look()
	local box = watch(p)
	local Forge = p.sim:need("StarterPlayer/StarterPlayerScripts/Client/Library/Forge")
	local Set = p.sim:need("StarterPlayer/StarterPlayerScripts/Client/Library/Set")
	local asked = {}
	p.Actions.ask = function(...)
		table.insert(asked, { ... })
	end
	local function lesson(more)
		local result = forged("F", "drownlight")
		result.first, result.sure, result.again = true, "F", { recipe = { "scrap" }, count = 1 }
		result.loot = {}
		for i = 1, 4 do
			result.loot[i] = { id = "scrap", n = 1 }
		end
		return result
	end
	local letters = { "E", "D", "C", "B", "A", "S", "SS", "Forge factor", "Your first forge" }
	local function quiet(name)
		for _, word in letters do
			check(`{name}: {word} is not on the screen`, not p.words()[word])
		end
	end
	-- runs until the show is in this phase
	local function reach(phase, tapping)
		for _ = 1, 400 do
			if box.show and box.show.phase == phase then
				return true
			end
			p.sim:run(0.05)
			if tapping then
				p.tap()
			end
		end
		return false
	end

	local forge = p.Library.forge(function() end)
	forge:first("water")
	forge:shelf({ { id = "scrap", n = 4 } })
	p.sim:run(1.2)
	local show = box.show
	local w = show.work
	check("a lid lies on the fifth bowl", w.bowls == 4)
	check("the fire is still an ordinary one", w.paint == nil)
	forge:lift(1)
	forge:move(forge:spot(5))
	forge:near(5)
	p.sim:run(0.2)
	check("the fifth bowl does not pull", w.open.near == nil)
	forge:drop(5)
	p.sim:run(0.6)
	check("and takes nothing", next(w.open.bowls) == nil and forge:lay(5, "scrap") == 0)
	p.sim:run(0.6)
	check("not even without a finger", w.open.bowls[5] == nil)
	forge:lay(1, "scrap")
	p.sim:run(0.6)
	check("the first emblem gives the fire its element", w.paint == "water")
	forge:lean("fire")
	p.sim:run(0.1)
	check("and it stays that", w.paint == "water")
	for i = 2, 4 do
		forge:lay(i, "scrap")
	end
	p.sim:run(0.8)
	forge:strain(1)
	p.sim:run(0.7)
	check("four fill the mould", p.sim:need("StarterPlayer/StarterPlayerScripts/Client/Library/Hearth").full(w.open, 4) > 0.99)

	p.reveal(lesson())
	p.sim:run(0.3)
	show = box.show
	w = show.work
	check("it goes on in the same picture", show.phase == "strike" and w.bowls == 4 and w.kind.lesson and w.paint == "water", show.phase)
	check("says what to do", p.words()["Strike it"] and p.words()["Strike when the rings meet"] and p.words().Skip)
	p.sim:run(12)
	check("the hammer waits for the player", show.phase == "strike" and #w.struck == 0 and not w.drop)
	quiet("striking")
	local again = 0
	for n = 1, 3 do
		for _ = 1, 400 do
			p.sim:run(1 / 60)
			if (Forge.ring(show) or 0) >= 1 then
				break
			end
		end
		p.tap()
		p.sim:run(0.3)
		check(`blow {n} lands`, #w.struck == n, #w.struck)
		if n == 2 then
			p.sim:run(5)
			again = #w.struck
		end
	end
	check("it waits between two blows as well", again == 2, again)
	check("in time is perfect", table.concat(w.words, " ") == "Perfect Perfect Perfect", table.concat(w.words, " "))
	check("the server hears of it once", #asked == 1 and asked[1][1] == "ForgeWork" and asked[1][3] >= 98, asked[1] and asked[1][3])
	check("then the lid", reach("press"))
	p.sim:run(12)
	check("which stays shut until somebody opens it", show.phase == "press" and #w.press.snap == 0)
	check("and steams meanwhile", #w.press.jets > 3 and #w.press.jets < 10, #w.press.jets)
	check("says what to do there", p.words()["Tap to open"] and p.words()["Break both chains"])
	quiet("opening")
	p.tap()
	p.tap()
	p.sim:run(6)
	check("one tap, one chain", #w.press.snap == 1 and show.phase == "press", #w.press.snap)
	p.tap()
	p.sim:run(0.1)
	check("the second one was the last", #w.press.snap == 2 and not Forge.still(show))
	p.sim:run(1.2)
	check("then silence", Forge.still(show))
	check("and the beast", reach("climb") and show:color() == w.tone.main)
	local time = wait(p, "Continue", false, 10)
	check("its card says what it is", time < 10 and p.words()["Rank F"] and p.words()["F"])
	p.sim:run(2)
	check("no button to forge again", not p.words()["Forge another"] and not p.press("again"))
	p.press("close")
	p.sim:run(1.4)
	forge:close()
	p.sim:run(1.5)
	check("the lobby is back", not p.Library.holds() and not p.Library.busy())
	p.same("after the first forge", before)

	-- without the open forge, and somebody who only wants to get on
	asked = {}
	box.show = nil
	p.reveal(lesson())
	time = wait(p, "Continue", true, 40)
	print(string.format("  the first forge without the open one, tapping all the time: %.1f s", time))
	check("tapping fast gets there, too", time < 25, time)
	p.press("close")
	p.sim:run(1)
	for _, phase in { "enter", "melt", "strike", "press" } do
		asked, box.show = {}, nil
		p.reveal(lesson())
		check("reached " .. phase, reach(phase, phase == "press"))
		p.sim:run(0.2)
		check("Skip in " .. phase, p.press("skip"))
		check("card after Skip in " .. phase, wait(p, "Continue", false, 4) < 4 and p.words()["Rank F"])
		check("Skip in " .. phase .. " counts once", #asked == 1 and asked[1][1] == "ForgeWork", #asked)
		p.press("close")
		p.sim:run(1)
	end
	check("free at the end", not p.Library.busy())
	p.same("after the lessons", before)
	errors(p)
end)

run("open", function()
	-- the forge as the screens use it: everything a finger can do, then the fire is lit in the same picture, and back again
	local p = phone()
	p.sim:run(3)
	local before = p.look()
	local box = watch(p)
	local Hearth = p.sim:need("StarterPlayer/StarterPlayerScripts/Client/Library/Hearth")
	local Set = p.sim:need("StarterPlayer/StarterPlayerScripts/Client/Library/Set")
	local Sound, heard = p.get("Sound"), {}
	for _, name in { "play", "stop", "level", "hush" } do
		local real = Sound[name]
		Sound[name] = function(what, ...)
			table.insert(heard, name .. " " .. tostring(what))
			return real(what, ...)
		end
	end
	local function count(what)
		local n = 0
		for _, one in heard do
			n += if one == what then 1 else 0
		end
		return n
	end
	p.Actions.ask = function() end

	check("nothing opens without a function to call", p.Library.forge() == nil and not p.Library.holds())
	local ready = 0
	local forge = p.Library.forge(function()
		ready += 1
	end)
	check("there is a handle at once", forge ~= nil and p.Library.holds() and not p.Library.busy())
	forge:shelf({ { id = "gem", n = 3 }, { id = "horn", n = 0 }, nil, { id = "gear", n = 9 }, { id = "scrap", n = 2 } })
	p.sim:run(1.2)
	check("ready is called once", ready == 1, ready)
	check("the screens keep keys and taps", p.sim.actions.LibraryKeys == nil and p.sim.actions.LibraryStill == nil and not p.words().Skip)
	check("the camera is mine", p.sim.camera.CameraType.Name == "Scriptable" and forge:alive())
	local show = box.show
	local o = show.work.open
	check("what was told before counts", o.shelf[1] and o.shelf[2].n == 0 and not o.shelf[3] and o.shelf[5] and not o.shelf[6])

	-- where things are: a small phone has to be able to hit them
	local wide, high = p.sim.viewport.X, p.sim.viewport.Y
	local last = nil
	for i = 1, 5 do
		local at = forge:spot(i)
		check(`bowl {i} is in the middle half`, at.X > wide * 0.25 and at.X < wide * 0.75 and at.Y > high * 0.2 and at.Y < high * 0.7, at)
		check(`bowl {i} can be told from the one before`, not last or (at - last).Magnitude > high * 0.14, last and (at - last).Magnitude)
		last = at
	end
	for n = 1, 6 do
		local at = forge:shelfSpot(n)
		check(`place {n} on the ledge is free of the numbers`, at.X > wide * 0.27 and at.X < wide * 0.73 and at.Y > high * 0.78 and at.Y < high * 0.9, at)
	end
	local mould = forge:spot("mould")
	check("the mould is in the middle", math.abs(mould.X - wide / 2) < 2 and mould.Y > high * 0.15 and mould.Y < high * 0.6, mould)

	-- a finger
	forge:lift(3) -- an empty place
	check("nothing comes from an empty place", o.hand == nil)
	forge:lift(1)
	forge:move(forge:spot(2))
	forge:near(2)
	p.sim:run(0.3)
	check("a piece hangs under the finger", o.hand and (o.hand.p - Set.bowl(2)).Magnitude < 5, o.hand and o.hand.p)
	local time = forge:drop(2)
	check("it falls hard", time > 0.05 and time < 0.2 and not o.bowls[2], time)
	p.sim:run(time + 0.05)
	check("and lies in its bowl", o.bowls[2] and o.bowls[2].thing.id == "gem" and count("play forge.sizzle") == 1)
	forge:take(2)
	p.sim:run(0.1)
	time = forge:drop(nil)
	check("it can go back", not o.bowls[2] and not o.hand and time > 0 and time < 0.4, time)
	p.sim:run(0.5)

	-- all five at once, without a finger
	local most = 0
	for i, id in { "gem", "horn", "gear", "scrap", "gem" } do
		most = math.max(most, forge:lay(i, id))
	end
	check("one hit after the other", most > 0.4 and most < 0.8, most)
	check("the same again changes nothing", forge:lay(1, "gem") >= 0)
	p.sim:run(most + 0.1)
	local full = 0
	for i = 1, 5 do
		full += if o.bowls[i] then 1 else 0
	end
	check("all five are there", full == 5, full)
	forge:links({ true, false, true, false, true })
	forge:lean("water")
	forge:heat(0.8)
	p.sim:run(0.5)
	check("the fire follows", show.work.low > 0.6 and o.links[1] and not o.links[2] and o.links[5])
	forge:lean(nil)
	forge:strain(0.5)
	p.sim:run(0.4)
	check("some of it runs over", Hearth.gone(o, 1) == 1 and Hearth.gone(o, 5) < 0.5 and count("play forge.strain") == 1)
	forge:strain(1)
	p.sim:run(0.4)
	check("all of it is in the mould", Hearth.full(o) > 0.99, Hearth.full(o))
	forge:strain(0) -- the server said no
	p.sim:run(0.8)
	check("and back in the bowls", Hearth.full(o) == 0 and count("stop forge.strain") >= 1)
	forge:strain(1)
	p.sim:run(0.5)

	-- the server says yes
	local order = {}
	local function play(result, button)
		p.reveal(result)
		order = {}
		for _ = 1, 900 do
			p.sim:run(1 / 20)
			local now = box.show
			if now and now ~= show and order[#order] ~= now.phase then
				table.insert(order, now.phase)
			end
			if p.words()[button or "Continue"] then
				return true
			end
		end
		return false
	end
	p.reveal(forged("S"))
	local covered = false
	for _ = 1, 12 do
		p.sim:run(0.025)
		covered = covered or p.covered()
	end
	check("the fire is lit in the same picture", box.show ~= show and box.show.phase == "heat" and p.Library.busy() and not forge:alive())
	check("no strokes of ink between them", not covered and p.words().Skip)
	check("and the keys are mine", p.sim.actions.LibraryKeys ~= nil)
	check("nobody else opens it now", p.Library.forge(function() end) == nil)
	forge:lay(1, "gem")
	forge:shelf({})
	forge:strain(0.3)
	forge:lift(1)
	check("calls while it runs do nothing", forge:drop(1) == 0)
	check("reaches the card", wait(p, "Continue", true, 40) < 40 and p.words()["Rank S"])
	p.press("close")
	p.sim:run(1.4)
	check("back at the open forge", p.Library.holds() and not p.Library.busy() and forge:alive() and ready == 1)
	show = box.show
	o = show.work.open
	check("with empty bowls", next(o.bowls) == nil and next(o.shelf) == nil and o.hold == 0 and p.sim.actions.LibraryKeys == nil)

	-- something else comes in while it is open: behind the curtain, and back
	check("a vessel can come between", play(ALLY) and p.words()["Ringer"] and order[1] == "enter", table.concat(order, " "))
	p.press("close")
	p.sim:run(1.4)
	check("back again", forge:alive())
	show = box.show

	-- the player leaves while a beast comes out
	for i = 1, 5 do
		forge:lay(i, "scrap")
	end
	forge:strain(1)
	p.sim:run(0.7)
	p.reveal(forged("E"))
	p.sim:run(0.4)
	forge:close()
	check("a beast is not cut off", p.Library.busy())
	check("it still gets its card", wait(p, "Continue", true, 40) < 40 and p.words()["Rank E"])
	p.press("close")
	p.sim:run(1.5)
	check("then the lobby is back", not p.Library.holds() and not p.Library.busy())
	p.same("after the open forge", before)

	-- open and close at once
	forge = p.Library.forge(function()
		ready += 1
	end)
	forge:close()
	p.sim:run(1.5)
	check("closed before it opened", not p.Library.holds(), ready)
	forge = p.Library.forge(function()
		error("made to fail")
	end)
	p.sim:run(1.2)
	check("a mistake of the screens does not lock the player in", p.Library.holds() and forge:alive())
	forge:close()
	p.sim:run(1.5)
	check("free at the end", not p.Library.holds() and not p.Library.busy())
	p.same("after closing it", before)
	errors(p)
end)

run("devil", function()
	local p = phone()
	p.sim:run(3)
	local before = p.look()
	local box = watch(p)
	local result = Sim.copy(DEVIL)
	result.first = true
	p.reveal(result)
	local seen, order = {}, {}
	for _ = 1, 500 do
		p.tap()
		p.sim:run(0.1)
		local phase = box.show and box.show.phase
		if phase and not seen[phase] then
			seen[phase] = true
			table.insert(order, phase)
		end
		if p.words()["A devil heard you"] then
			seen.heard = true
		end
		if p.words()["Its grimoire comes with it"] then
			seen.with = true
		end
		if p.words()["See its grimoire"] then
			break
		end
	end
	check("every part in order", table.concat(order, " ") == "enter melt heat strike press dread tear climb gift card", table.concat(order, " "))
	check("words of the devil", seen.heard and seen.with)
	check("its card", p.words()["Infernal Overlord"] and p.words()["Devil"])
	p.press("close")
	check("then its grimoire", wait(p, "Continue", false, 5) < 5 and p.words()["Cinderbound"])
	p.press("close")
	p.sim:run(1)
	check("free again", not p.Library.busy())
	p.same("after a devil", before)

	-- ten at once: the devil big, its grimoire, then everything in one list
	local ten = Sim.copy(DEVIL)
	for i, rank in { "F", "E", "D", "C", "B", "A", "S", "SS", "C" } do
		table.insert(ten.items, if i == 4 then 1 else #ten.items + 1, { kind = "beast", id = if i % 2 == 0 then "puddle" else "amberhorn", rank = rank, isNew = i % 2 == 0, star = 0, ultra = if i % 2 == 0 then nil else 2 })
	end
	p.reveal(ten)
	check("the devil first", wait(p, "See its grimoire", true, 60) < 60 and p.words()["Infernal Overlord"])
	p.press("close")
	check("its grimoire next", wait(p, "See all 11", false, 5) < 5 and p.words()["Cinderbound"])
	p.press("close")
	check("then all of them", wait(p, "Continue", false, 5) < 5 and p.words()["10 beasts and 1 grimoire"])
	p.press("close")
	p.sim:run(1)
	check("free after ten", not p.Library.busy())
	p.same("after ten beasts", before)
	errors(p)
end)

-- The ten devils in black and white. Their colours, and the show of one that has no grimoire and no body of its own yet
run("ten devils", function()
	local red = { deadweight = true, halfpast = true, strikethrough = true, quillflock = false, bottomwell = false, rimejaw = false, snuffwick = true, blockquote = false, proofglare = true, lastword = true }
	local p = phone({ open = process.args[2] or "deadweight" })
	local Ranks = p.sim:need("StarterPlayer/StarterPlayerScripts/Client/Library/Ranks")
	local Set = p.sim:need("StarterPlayer/StarterPlayerScripts/Client/Library/Set")
	local Devil = p.sim:need("StarterPlayer/StarterPlayerScripts/Client/Library/Devil")
	local Sounds = p.sim:need("ReplicatedStorage/Shared/Content/Sounds")
	local function far(c)
		return math.max(c.R, c.G, c.B) - math.min(c.R, c.G, c.B)
	end
	for id, may in red do
		local look = Ranks.look(id)
		local worst = 0
		for _, name in { "color", "hot", "flame", "deep", "haze", "page", "old" } do
			worst = math.max(worst, far(look[name]))
		end
		check(id .. ": black, grey and white", look.ink and worst < 0.05, worst)
		check(id .. ": red only where the person wants it", (look.red ~= nil) == may and (may or far(look.mark) < 0.05 and look.crack == nil))
		local tinted = nil -- the hall, the great book and what burns below it
		for name, paints in { hall = Set.Paints, book = Set.BookPaints, fire = Set.BurnPaints } do
			for _, wing in { look.paint, "voidink" } do
				for part, coat in paints[wing] or {} do -- a hall is painted only for the devils that are open
					if far(coat.color) > 0.004 then
						tinted = `{name} {wing} {part} {coat.color:ToHex()}`
					end
				end
			end
		end
		check(id .. ": the hall around it has no colour", tinted == nil, tinted)
		local own = Devil.heard(look)
		check(id .. ": its eye has sounds of its own", #own >= 2)
		for _, one in own do
			check(`{id}.{one.word} exists and comes while the eye opens`, Sounds.list[`{id}.{one.word}`] ~= nil and one.at > 1.25 and one.at < 3.7)
		end
	end
	check("the hall of the open one is painted", Set.Paints[Ranks.look(process.args[2] or "deadweight").paint] ~= nil)
	-- Every piece that a sign draws, at many moments: a real size, a real place, grey or this one red
	local Draw = p.sim:need("ReplicatedStorage/Shared/Kit/Draw")
	local count, wrong, red_ = 0, nil, nil
	local function good(what, colors, ...)
		count += 1
		for _, n in { ... } do
			if type(n) ~= "number" or n ~= n or math.abs(n) > 4000 then
				wrong = wrong or `{what}: {n}`
			end
		end
		for _, c in colors do
			if far(c) > 0.06 and not (red_ and c.R > c.G + 0.05 and math.abs(c.G - c.B) < 0.12) then
				wrong = wrong or `{what}: colour {c:ToHex()}`
			end
		end
	end
	local pen = {
		shape = function(_, kind, cf, size, color, alpha)
			good(kind, { color }, cf.X, cf.Y, cf.Z, size.X, size.Y, size.Z, alpha)
			if math.min(size.X, size.Y, size.Z) <= 0 then
				wrong = wrong or `{kind}: a piece of size zero, {size}`
			end
		end,
		post = function(_, cf, w, h, color, alpha)
			good("post", { color }, cf.X, cf.Y, cf.Z, w, h, alpha)
		end,
		cone = function(_, cf, r, h, color, alpha)
			good("cone", { color }, cf.X, cf.Y, cf.Z, r, h, alpha)
			if h <= 0 then
				wrong = wrong or `cone: {h} high`
			end
		end,
		ring = function(_, cf, r, inner, color, alpha)
			good("ring", { color }, cf.X, cf.Y, cf.Z, r, inner, alpha)
		end,
		light = function(_, at, color, range, power)
			good("light", { color }, at.X, at.Y, at.Z, range, power)
		end,
		sheet = function(_, cf, w, h, colors, alpha)
			good("sheet", colors, cf.X, cf.Y, cf.Z, w, h, alpha)
		end,
		ribbon = function(_, a, _, _, b, w0, w1, colors, _, alpha)
			good("ribbon", colors, a.X, a.Y, a.Z, b.X, b.Y, b.Z, w0, w1, alpha)
		end,
		emit = function(_, kind, cf, size, scale, amount, colors)
			good(kind, colors or { Color3.new(1, 0, 0), Color3.new(0, 1, 0) }, cf.X, cf.Y, cf.Z, size.X, size.Y, size.Z, scale, amount)
		end,
	}
	for _, low in { false, true } do
		pen.low = low
		local d = Draw.new(pen)
		local list = {}
		for id, may in red do
			local look = Ranks.look(id)
			red_, wrong = may, nil
			local most, eyes = 0, 0
			for i = 1, 40 do
				local t = i * 0.093 -- from the first heartbeat to the moment it stands there
				local clock, x = t * 3.1, math.clamp((i % 14) / 9, 0.03, 1)
				count = 0
				Devil.eyes(d, t, clock, look, 1)
				Devil.stare(d, CFrame.new(0, 4, 0), t, clock, look)
				Devil.pulse(d, Vector3.new(0, 9, 0), t, look)
				Devil.crush(d, Vector3.new(0, 9, 0), x, look)
				eyes = math.max(eyes, count)
				local edge = Devil.edge(low, x, 0.3 + 6 * x, 8, clock)
				Devil.tear(d, edge, 0.3 + 6 * x, clock, look, x)
				Devil.lurk(d, Vector3.new(0, 14, 9), x, 1.5, look)
				Devil.hands(d, edge, x, clock, look)
				Devil.chains(d, Vector3.new(6, 12, 2), t * 0.7, clock, 1.6, look)
				count = 0
				Devil.ground(d, t - 0.2, clock, look, i % 2 == 0)
				Devil.sun(d, Vector3.new(0, 12, 9), 9, clock, x, look)
				Devil.air(d, { s = t - 0.3, clock = clock, y = 4, r = 3.4, top = 11, calm = i % 2 == 0 }, look)
				most = math.max(most, count)
			end
			most = math.max(most, eyes)
			check(`{id}, weak phone {low}: every piece is real and has an allowed colour`, wrong == nil, wrong)
			check(`{id}, weak phone {low}: not too many pieces`, most < (if low then 240 else 620), most)
			table.insert(list, `{id} {most}`)
		end
		table.sort(list)
		print(`  pieces at most{if low then ", weak phone" else ""}: ` .. table.concat(list, ", "))
	end
	p.sim:run(3)
	local before = p.look()
	local box = watch(p)
	local most, where = 0, ""
	local Stage = p.sim:need("StarterPlayer/StarterPlayerScripts/Client/Library/Stage")
	local real = Stage.frame
	local cue, heard = Stage.cue, {}
	local mine = p.sim:need("ReplicatedStorage/Shared/Content").beast[process.args[2] or "deadweight"]
	local behind = 0
	Stage.cue = function(self, kind, a, ...)
		if kind == "sound" then
			heard[a] = (heard[a] or 0) + 1
		end
		return cue(self, kind, a, ...)
	end
	Stage.frame = function(self, show, ...)
		real(self, show, ...)
		local him = self.winner
		local body = if him then #him.body.limbs else 0
		if self.canvas.n - body > most and show.clock > 0.1 then
			most, where = self.canvas.n - body, string.format("%s %.2f, and %d for its body", show.phase, show.t, body)
		end
		-- its aura asks where the camera is: what belongs behind the body must not come in front of it
		if him and him.root and him.power > 0.05 and him.near.eye.Position.Z > him.root.Z - 3 then
			behind += 1
		end
	end
	for round, first in { true, false, false } do
		local item = { kind = "beast", id = process.args[2] or "deadweight", rank = "DEVIL", devil = true, isNew = first, star = if first then 0 else 1 }
		local result = Sim.copy(DEVIL)
		local gift = round == 3 -- the third time it brings its own grimoire, as each of the ten will
		result.first, result.items = first, { item, if gift then { kind = "book", id = "blackWindow", isNew = true, star = 0 } else nil }
		p.reveal(result)
		local seen, order, last = {}, {}, box.show
		for _ = 1, 500 do
			p.tap()
			p.sim:run(0.1)
			local phase = box.show ~= last and box.show.phase
			if phase and not seen[phase] then
				seen[phase] = true
				table.insert(order, phase)
			end
			if p.words()[if gift then "See its grimoire" else "Continue"] then
				break
			end
		end
		local road = if gift then "dread tear climb gift card" else "dread tear climb card"
		check(`round {round}: it ends on its card`, string.find(table.concat(order, " "), road, 1, true) and gift == (seen.gift or false), table.concat(order, " "))
		check(`round {round}: its name and its title`, p.words()[mine.name] and p.words()[mine.title])
		p.press("close")
		p.sim:run(1.5)
		if gift then
			check("then its grimoire", wait(p, "Continue", false, 5) < 5 and p.words()["Black Window"])
			p.press("close")
			p.sim:run(1.5)
		end
		check(`round {round}: free again`, not p.Library.busy())
		p.same(`after round {round}`, before)
	end
	Stage.frame, Stage.cue = real, cue
	local id = process.args[2] or "deadweight"
	for _, one in Devil.heard(Ranks.look(id)) do
		check(`{id}.{one.word} was heard each time`, (heard[`{id}.{one.word}`] or 0) >= 3, heard[`{id}.{one.word}`])
	end
	check("and its roar", heard[id .. ".roar"] == 3, heard[id .. ".roar"])
	check("its aura knows where the camera is", behind == 0, behind)
	local Wins = p.sim:need("StarterPlayer/StarterPlayerScripts/Client/Library/Wins")
	local Beasts = p.sim.game:GetService("ReplicatedStorage").Shared.Looks.Beasts
	for _, body in Beasts:GetChildren() do -- a devil with a roar of its own comes with it, and roars on the beat
		if red[body.Name] ~= nil then
			local sheet = Wins.sheet({ kind = "beast", id = body.Name, element = "earth" })
			local clip, from = Wins.clip("beast", "arrive", sheet)
			if sheet.clips.roar then
				local at
				for _, one in sheet.clips.roar.cues or {} do
					at = if one[2] == "roar" then one[1] else at
				end
				check(`{body.Name} comes with its own roar, on the beat`, clip == "roar" and at ~= nil and math.abs(from + Devil.Rear - at) < 0.02, `{clip} {from} {at}`)
			end
		end
	end
	print(string.format("  the scene of a devil in black and white: at most %d pieces (%s)", most, where))
	check("light enough", most < 480, most)
	errors(p)
end)

-- the Studio keys, and with them every finished beast, knight and book in the real show. Two halves, side by side
for half, name in { "samples", "samples2" } do
	run(name, function()
		local p = phone()
		p.sim:run(3)
		local before = p.look()
		local Samples = p.sim:need("StarterPlayer/StarterPlayerScripts/Client/Library/Samples")
		local Wins = p.sim:need("StarterPlayer/StarterPlayerScripts/Client/Library/Wins")
		local real, last = Samples.next, nil
		Samples.next = function(long)
			last = real(long)
			return last
		end
		local input = Sim.signalOf(p.sim.game:GetService("UserInputService"), "InputBegan")
		local all, done = Samples.count(), 0
		for i = 1, all do
			if i % 2 ~= half % 2 then
				local other = real(false) -- the other half
				if i == 1 and p.sim:need("ReplicatedStorage/Shared/Content").beast.deadweight then
					local folder = p.sim.game:GetService("ReplicatedStorage").Shared.Content.Ten
					check("the newest of the ten devils comes first", folder:FindFirstChild(other.items[1].id) ~= nil and other.items[1].devil)
				end
				continue
			end
			local long = i == half
			input:Fire({ UserInputType = Enum.UserInputType.Keyboard, KeyCode = if long then Enum.KeyCode.J else Enum.KeyCode.K }, false)
			p.sim:run(if long then 1.2 else 0.5)
			check("the key starts it", p.Library.busy() and last ~= nil)
			local n = #last.items
			local title, button = `{n} at once`, `See all {n}`
			if n <= 2 then
				title, button = Wins.read(last.items[1]).name, if n == 2 then "See its grimoire" else "Continue"
			elseif last.items[1].devil then
				button = "See its grimoire"
			end
			p.press("skip")
			local time = wait(p, button, false, 12)
			check(`{title}: reaches the card`, time < 12, time)
			check(`{title}: the name is on it`, n > 2 or p.words()[title])
			for _ = 1, 4 do -- a devil shows its grimoire next, and several at once end in a list
				p.press("close")
				p.sim:run(1.5)
				if not p.Library.busy() then
					break
				end
			end
			check(`{title}: closes`, not p.Library.busy())
			done += 1
		end
		print(`  {done} of {all} samples`)
		p.same("after the samples", before)
		errors(p)
	end)
end

run("check", function()
	-- what the check of the whole game in Studio does with the show: one of each kind, by itself
	local p = phone()
	p.sim:run(3)
	local before = p.look()
	for _, name in p.Library.checks do
		local over, wrong, t = false, nil :: string?, 0
		p.sim.env.task.spawn(function()
			wrong = p.Library.check(name)
			over = true
		end)
		while not over and t < 80 do
			p.sim:run(0.5)
			t += 0.5
		end
		print(string.format("  %s: %.1f s", name, t))
		check(name .. " plays by itself", over and wrong == nil, wrong)
		check(name .. ": free again", not p.Library.busy())
	end
	p.same("after the check", before)
	errors(p)
end)

-- ───────────────────────── endurance: any kind of show, disturbed at any moment ─────────────────────────
local function lessonOf()
	local result = forged("F", "drownlight")
	result.first, result.sure, result.loot = true, "F", {}
	for i = 1, 4 do
		result.loot[i] = { id = "scrap", n = 1 }
	end
	return result
end
local KINDS = {
	function() return forged("F", "emberhound") end,
	lessonOf,
	function() return ALLY end,
	function() return forged("SS", "hivecrown") end,
	function() return { source = "altar", items = { { kind = "book", id = "matchbook", isNew = true, star = 0 } } } end,
	function() return DEVIL end,
	function()
		local result = forged("B")
		for i = 2, 10 do
			result.items[i] = { kind = "beast", id = "drownlight", rank = "B", isNew = false, star = 1 }
		end
		return result
	end,
}
-- presses on until everything is away. Returns how many cards there were, or nil
local function away(p)
	for n = 1, 5 do
		p.press("close")
		p.sim:run(1.5)
		if not p.Library.busy() then
			return n
		end
	end
	return nil
end
-- what has been made for the show, and everything in the game that could be forgotten
local function catch(p)
	return function()
		local steps = 0
		for _ in p.sim.renderSteps do
			steps += 1
		end
		local game = p.sim.game
		return {
			set = if p.stage then #p.stage.folder:GetDescendants() else 0, world = #game:GetService("Workspace"):GetDescendants(), steps = steps,
			light = #game:GetService("Lighting"):GetDescendants(), screen = #p.me.PlayerGui:GetDescendants(), stages = p.stages or 0,
			show = #p.me.PlayerGui.LibraryShow:GetDescendants(),
		}
	end
end

for part = 1, 4 do
	run("anytime" .. part, function()
		-- Skip at a moment that nobody planned, with and without taps before it
		local p = phone()
		p.sim:run(3)
		p.Actions.ask = function() end
		local before, box = p.look(), watch(p)
		math.randomseed(part * 7919)
		local met = {}
		for n = 1, 14 do
			local kind = (n + part * 2) % #KINDS + 1
			box.show = nil
			p.reveal(KINDS[kind]())
			local at, busy = 0.05 + math.random() * (if kind == 6 then 24 else 13), math.random() < 0.6
			local t = 0
			while t < at and not (box.show and box.show:done()) do
				if busy and math.random() < 0.25 then
					p.tap()
				end
				p.sim:run(0.1)
				t += 0.1
			end
			local phase = if box.show then box.show.phase else "nothing"
			met[phase] = (met[phase] or 0) + 1
			local what = string.format("show %d (kind %d) at %.1f s in %s", n, kind, t, phase)
			p.press("skip")
			p.sim:run(math.random() * 0.5)
			p.press("skip") -- twice, as impatient people do
			local over = 0
			while over < 6 and not (box.show and box.show:done()) do
				p.sim:run(0.1)
				over += 0.1
			end
			check(what .. ": at its card", over < 6, over)
			p.sim:run(0.8)
			check(what .. ": away again", away(p) ~= nil)
		end
		local list = {}
		for phase, times in met do
			table.insert(list, `{phase} {times}`)
		end
		table.sort(list)
		print("  skipped in: " .. table.concat(list, ", "))
		p.same("after all of them", before)
		errors(p)
	end)
end

run("leaving", function()
	-- the player goes away in the middle: closes the open forge with things in the air, or everything is stopped at once
	local p = phone()
	p.sim:run(3)
	p.Actions.ask = function() end
	local before, box = p.look(), watch(p)
	math.randomseed(4711)
	for n = 1, 10 do
		local ready = 0
		local forge = p.Library.forge(function()
			ready += 1
		end)
		check(`forge {n} opens`, forge ~= nil)
		if n % 3 == 0 then
			forge:first("fire")
		end
		forge:shelf({ { id = "gem", n = 4 }, { id = "scrap", n = 6 } })
		local at = math.random() * 3
		local i = 1
		for _ = 1, math.floor(at / 0.15) do
			p.sim:run(0.15)
			if i <= 5 then
				if n % 2 == 0 then
					forge:lay(i, if i % 2 == 0 then "gem" else "scrap")
				else
					forge:lift(math.random(1, 2))
					forge:move(forge:spot(i))
					if math.random() < 0.5 then
						forge:drop(i)
					end
				end
				i += 1
			end
		end
		if n % 4 == 0 then
			forge:strain(1)
			p.sim:run(0.3)
		end
		if n % 5 == 0 then
			p.Library.stop()
		else
			forge:close()
		end
		if n % 2 == 0 then
			p.sim:run(math.random() * 0.4) -- the next one before this one is quite away
		else
			p.sim:run(1.6)
			check(`forge {n} is away`, not p.Library.holds() and not p.Library.busy())
		end
	end
	p.sim:run(2)
	p.same("after the open forges", before)
	for n = 1, 8 do
		p.reveal(KINDS[n % #KINDS + 1]())
		p.reveal(KINDS[(n + 2) % #KINDS + 1]()) -- another one is waiting behind it
		local t = math.random() * 12
		for _ = 1, math.floor(t / 0.2) do
			p.sim:run(0.2)
			if n % 2 == 0 then
				p.tap()
			end
		end
		p.Library.stop()
		p.sim:run(0.3)
		check(`stopped at {string.format("%.1f", t)} s`, not p.Library.busy() and not p.Library.holds())
	end
	p.sim:run(2)
	p.same("after stopping", before)
	p.reveal(forged("E"))
	check("and the next one still works", wait(p, "Continue", true, 40) < 40)
	check("to its end", away(p) ~= nil)
	errors(p)
end)

run("pocket", function()
	-- the phone goes into a pocket again and again: no frame for a minute and a half, and then it goes on
	local p = phone()
	p.sim:run(3)
	p.Actions.ask = function() end
	local before, box = p.look(), watch(p)
	for n, kind in KINDS do
		box.show = nil
		p.reveal(kind())
		p.sim:run(1)
		local jumped, was = nil, 0
		for _ = 1, 60 do
			if box.show and box.show:done() then
				break
			end
			p.tap()
			p.sim:run(0.7)
			was = if box.show then box.show.clock else 0
			local phase = if box.show then box.show.phase else "?"
			p.sim:run(90, 90)
			if box.show and box.show.clock - was > 0.12 then
				jumped = `{phase}, {box.show.clock - was} s`
			end
		end
		check(`show {n}: goes on where it was`, jumped == nil, jumped)
		local function button()
			for _, word in { "Continue", "See its grimoire", "See all 10" } do
				if p.words()[word] then
					return word
				end
			end
			return nil
		end
		p.sim:run(0.5)
		local word = button()
		check(`show {n}: its card is there`, word ~= nil)
		p.sim:run(90, 90)
		p.sim:run(0.5)
		check(`show {n}: and still there after the pocket`, p.Library.busy() and button() == word, button())
		if word ~= "Continue" then
			-- nobody presses: the page turns by itself, and the last one gets its whole time as well
			p.sim:run(21)
			check(`show {n}: the page turned by itself`, p.Library.busy() and button() ~= word, button())
			for _ = 1, 100 do
				if button() == "Continue" then
					break
				end
				p.sim:run(0.1)
			end
			p.sim:run(15)
			check(`show {n}: the last page waits as long`, p.Library.busy() and button() == "Continue", button())
			p.sim:run(9)
			check(`show {n}: and then it is over`, not p.Library.busy())
		else
			check(`show {n}: away`, away(p) ~= nil)
		end
	end
	local forge = p.Library.forge(function() end)
	forge:shelf({ { id = "gem", n = 9 } })
	p.sim:run(1.5)
	forge:lift(1)
	forge:move(forge:spot(2))
	p.sim:run(90, 90)
	p.sim:run(0.3)
	check("the open forge is still there", forge:alive() and p.Library.holds())
	forge:drop(1)
	p.sim:run(0.5)
	forge:close()
	p.sim:run(2)
	p.same("after the pocket", before)
	errors(p)
end)

-- What Roblox tells about the layers of a phone with a notch: places count from under its top bar, and ViewportSize is only
-- the part beside the notch, while the camera films the whole glass
local function notched(p, glass, left, right, foot)
	for _, gui in p.me.PlayerGui:GetChildren() do
		if gui:IsA("ScreenGui") then
			local kind = gui.ScreenInsets.Name
			local wide, high = glass.X - left - right, glass.Y - foot
			if kind == "None" then
				gui.AbsolutePosition, gui.AbsoluteSize = Vector2.new(-left, -58), glass
			elseif kind == "DeviceSafeInsets" then
				gui.AbsolutePosition, gui.AbsoluteSize = Vector2.new(0, -58), Vector2.new(wide, high)
			else
				gui.AbsolutePosition, gui.AbsoluteSize = Vector2.new(0, 0), Vector2.new(wide, high - 58)
			end
		end
	end
end
run("notch", function()
	-- iPhones have 59 pixels beside the notch on both sides, other phones have a hole on one side only
	for _, phoneOf in {
		{ name = "iPhone", glass = Vector2.new(852, 393), left = 59, right = 59, foot = 21 },
		{ name = "hole on the left", glass = Vector2.new(915, 412), left = 38, right = 0, foot = 0 },
		{ name = "hole on the right", glass = Vector2.new(915, 412), left = 0, right = 38, foot = 0 },
		{ name = "no notch", glass = Vector2.new(667, 375), left = 0, right = 0, foot = 0 },
	} do
		local glass, name = phoneOf.glass, phoneOf.name
		local beside = Vector2.new(glass.X - phoneOf.left - phoneOf.right, glass.Y - phoneOf.foot)
		local p = phone({ viewport = beside })
		p.sim.camera.ViewportSize = beside
		local function lay()
			notched(p, glass, phoneOf.left, phoneOf.right, phoneOf.foot)
		end
		p.sim:run(3)
		p.Actions.ask = function() end
		lay()
		local Set = p.sim:need("StarterPlayer/StarterPlayerScripts/Client/Library/Set")
		local High = p.sim:need("StarterPlayer/StarterPlayerScripts/Client/Library/Hearth").High
		local box = watch(p)
		local forge = p.Library.forge(function() end)
		forge:shelf({ { id = "gem", n = 9 } })
		p.sim:run(1.4)
		-- where the camera of the game really sees something, in pixels from the corner of the glass
		local function seen(place)
			local camera = p.sim.camera
			local at = camera.CFrame:PointToObjectSpace(place + p.stage.canvas.origin)
			local k = glass.Y / 2 / math.tan(math.rad(camera.FieldOfView) / 2) / -at.Z
			return Vector2.new(glass.X / 2 + at.X * k, glass.Y / 2 - at.Y * k)
		end
		local worst = 0
		for i = 1, 5 do
			worst = math.max(worst, (forge:spot(i) - seen(Set.bowl(i) + Vector3.new(0, 0.8, 0))).Magnitude)
		end
		for i = 1, 6 do
			worst = math.max(worst, (forge:shelfSpot(i) - seen(Set.slot(i) + Vector3.new(0, 1.1, 0))).Magnitude)
		end
		check(`{name}: every bowl is where the camera shows it`, worst < 1, `{worst} pixels beside it`)
		forge:lift(1)
		local finger = seen(Set.bowl(4) + Vector3.new(0, High - Set.bowl(4).Y, 0))
		forge:move(finger)
		p.sim:run(1)
		local hand = box.show.work.open.hand
		check(`{name}: the piece hangs under the finger`, hand and (seen(hand.want) - finger).Magnitude < 1, hand and (seen(hand.want) - finger).Magnitude)
		forge:close()
		p.sim:run(2)
		-- the buttons of a show keep clear of the notch, and nothing leaves the glass
		p.reveal(forged("F", "emberhound"))
		p.sim:run(1.5)
		lay()
		p.sim:run(0.2)
		local free = math.max(phoneOf.left, phoneOf.right)
		local function clear(button)
			local thing = p.me.PlayerGui.LibraryShow:FindFirstChild(button)
			local x, wide = thing.Position.X.Offset, thing.Size.X.Offset
			check(`{name}: {button} keeps clear of the notch`, thing.Visible and x + wide / 2 <= glass.X - free and x - wide / 2 >= free, `{x - wide / 2} to {x + wide / 2} of {glass.X}`)
		end
		clear("skip")
		check(`{name}: its card is there`, wait(p, "Continue", true, 40) < 40)
		clear("close")
		check(`{name}: the picture has the shape of the glass`, math.abs(box.show.aspect - glass.X / glass.Y) < 0.01, box.show.aspect)
		away(p)
		errors(p)
	end
end)

run("finger", function()
	-- an iPhone, the real page, the real server and one finger: an emblem has to go where the player sees the bowl
	local glass, beside = Vector2.new(852, 393), Vector2.new(734, 372)
	local p = phone({ viewport = beside })
	p.sim.camera.ViewportSize = beside
	local function lay()
		notched(p, glass, 59, 59, 21)
	end
	p.sim:run(1)
	lay()
	p.Actions.chooseElement("fire")
	p.sim:run(1)
	p.Actions.chooseClan("saltHerons")
	p.sim:run(2)
	p.Library.stop()
	p.sim:run(1)
	local box = watch(p)
	local UI = p.sim:need("StarterPlayer/StarterPlayerScripts/Client/UI")
	local Set = p.sim:need("StarterPlayer/StarterPlayerScripts/Client/Library/Set")
	lay()
	p.sim:spawn(function()
		UI.visit("forge")
	end)
	for _ = 1, 30 do
		p.sim:run(0.1)
		lay()
	end
	check("the page of the forge is open", p.Library.holds() and box.show ~= nil and box.show.phase == "lay")
	local function find(name)
		for _, item in p.me.PlayerGui:GetDescendants() do
			if item:IsA("TextButton") and item.Name == name then
				return item
			end
		end
		return nil
	end
	local function seen(place)
		local camera = p.sim.camera
		local at = camera.CFrame:PointToObjectSpace(place + p.stage.canvas.origin)
		local k = glass.Y / 2 / math.tan(math.rad(camera.FieldOfView) / 2) / -at.Z
		return Vector2.new(glass.X / 2 + at.X * k, glass.Y / 2 - at.Y * k)
	end
	local pads = p.sim.game:GetService("UserInputService")
	local open = box.show.work.open
	for n, i in { 3, 1, 4, 2 } do
		local emblem = find("Paper Scrap")
		check(`emblem {n} lies on the ledge`, emblem ~= nil)
		if emblem then
			local from = nil
			for slot = 1, 6 do
				if open.shelf[slot] and open.shelf[slot].thing.id == "scrap" then
					from = seen(Set.slot(slot) + Vector3.new(0, 1.1, 0))
				end
			end
			local to = seen(Set.bowl(i) + Vector3.new(0, 0.8, 0))
			local finger = { UserInputType = Enum.UserInputType.Touch, UserInputState = Enum.UserInputState.Begin, KeyCode = Enum.KeyCode.F15 }
			local function at(place) -- Roblox counts from beside the notch and from below its own bar
				finger.Position = Vector3.new(place.X - 59, place.Y - 58, 0)
			end
			at(from)
			Sim.signalOf(emblem, "InputBegan"):Fire(finger)
			for step = 1, 8 do
				p.sim:run(0.05)
				at(from:Lerp(to, step / 8))
				Sim.signalOf(pads, "InputChanged"):Fire(finger)
			end
			p.sim:run(0.2)
			local hand = open.hand
			local off = hand and math.abs(seen(hand.want).X - to.X)
			check(`emblem {n} hangs over the finger`, hand and off < 1.5, off)
			Sim.signalOf(pads, "InputEnded"):Fire(finger)
			p.sim:run(0.6)
			check(`emblem {n} lies in bowl {i}, where the finger was`, open.bowls[i] ~= nil and open.hand == nil)
		end
	end
	errors(p)
end)

run("row", function()
	-- one forge after the other, with the open one before each and without: nothing may pile up
	local p = phone()
	local now = catch(p)
	p.sim:run(3)
	p.Actions.ask = function() end
	local before = p.look()
	local first
	for n = 1, 12 do
		local forge
		if n % 2 == 0 then
			forge = p.Library.forge(function() end)
			forge:shelf({ { id = "gem", n = 9 }, { id = "scrap", n = 9 } })
			p.sim:run(0.8)
			for i = 1, 5 do
				forge:lay(i, "gem")
			end
			p.sim:run(0.8)
			forge:strain(1)
			p.sim:run(0.3)
		end
		p.reveal(forged(if n % 4 == 0 then "SS" else "F", if n % 4 == 0 then "hivecrown" else "emberhound"))
		check(`forge {n} reaches its card`, wait(p, "Continue", true, 40) < 40)
		p.press("close")
		p.sim:run(1.2)
		if forge then
			forge:close()
			p.sim:run(1.2)
		end
		check(`forge {n} is away`, not p.Library.busy() and not p.Library.holds())
		local count = now()
		if n == 4 then
			first = count -- by now each kind was here once
		elseif n > 4 then
			for what, number in count do
				check(`forge {n}: no more {what} than after the fourth`, number <= first[what] * 1.02 + 2, `{first[what]} became {number}`)
			end
		end
		if n == 1 or n == 4 or n == 12 then
			print(`  after {n}: {count.stages} set of {count.set} things, {count.world} in the world, {count.light} in Lighting, {count.screen} on the screen, {count.steps} steps a frame`)
		end
	end
	p.same("after twelve in a row", before)
	errors(p)
end)

run("asleep", function()
	-- the first forge with somebody who puts the phone away at every step
	local p = phone()
	local now = catch(p)
	p.sim:run(3)
	p.Actions.ask = function() end
	local before, box = p.look(), watch(p)
	local Sound, heard = p.get("Sound"), 0
	local play = Sound.play
	Sound.play = function(...)
		heard += 1
		return play(...)
	end
	local forge = p.Library.forge(function() end)
	forge:first("earth")
	forge:shelf({ { id = "scrap", n = 4 } })
	p.sim:run(45)
	check("the open forge is still there", forge:alive() and p.Library.holds())
	for i = 1, 4 do
		forge:lay(i, "scrap")
		p.sim:run(0.5)
	end
	p.sim:run(20)
	forge:strain(1)
	p.sim:run(0.5)
	p.reveal(lessonOf())
	p.sim:run(3)
	local steps = { strike = 3, press = 2 }
	for _, phase in { "strike", "press" } do
		for _ = 1, 200 do
			if box.show.phase == phase then
				break
			end
			p.sim:run(0.05)
		end
		for n = 1, steps[phase] do
			p.sim:run(2)
			local count, sounds = now(), heard
			p.sim:run(40)
			local later = now()
			check(`{phase} {n}: still waiting after 40 s`, box.show.phase == phase, box.show.phase)
			check(`{phase} {n}: says what to do`, p.words()[if phase == "strike" then "Strike it" else "Tap to open"])
			check(`{phase} {n}: nothing piles up`, later.set <= count.set * 1.02 + 3 and later.show <= count.show + 2, `{count.set} became {later.set}, {count.show} became {later.show}`)
			check(`{phase} {n}: no noise without end`, heard - sounds < 40, heard - sounds)
			-- back again, and just tapping: a tap long before the rings meet does not count, one of the next ones does
			local tries = 0
			while tries < 25 and (if phase == "strike" then #box.show.work.struck < n else #box.show.work.press.snap < n) do
				p.tap()
				p.sim:run(0.13)
				tries += 1
			end
			check(`{phase} {n}: tapping gets on`, tries < 25, tries)
			p.sim:run(0.5)
		end
	end
	check("then it goes on", wait(p, "Continue", false, 12) < 12 and p.words()["Rank F"])
	p.sim:run(15)
	check("the card waits, too", p.words()["Continue"])
	p.sim:run(15)
	check("but not for ever", not p.Library.busy())
	forge:close()
	p.sim:run(2)
	p.same("after all that waiting", before)
	errors(p)
end)

run("early", function()
	-- a result before the set is built and before the save has arrived
	local p = phone()
	p.reveal({ source = "starter", items = { { kind = "book", id = "matchbook", isNew = true } } })
	local time = wait(p, "Continue")
	print(string.format("  a book right after joining: %.1f s", time))
	check("book on the card", p.words()["Matchbook"])
	p.press("close")
	p.sim:run(1)
	check("free again", not p.Library.busy())
	errors(p)
end)

run("ten", function()
	local p = phone()
	p.sim:run(3)
	local items = {}
	for i, id in { "matchbook", "looseLeaf", "mudbound", "matchbook", "bellHymnal", "raindropReader", "windbound", "matchbook", "rootbound", "tideAtlas" } do
		items[i] = { kind = "book", id = id, isNew = i % 3 == 0, feed = if i % 3 == 0 then nil else 2 }
	end
	p.reveal({ source = "altar", items = items })
	local time = wait(p, "Tide Atlas")
	print(string.format("  ten books: %.1f s to the best one", time))
	check("best book first", time < 20)
	wait(p, "Continue", false, 5)
	p.press("close")
	p.sim:run(1.5)
	p.press("close")
	p.sim:run(1)
	check("free again", not p.Library.busy())
	errors(p)
end)

-- how much work the heaviest shows are for the engine: parts moved and properties changed in one frame
for detail, kind in { "weak phone", "phone", "computer" } do
	run("speed" .. detail, function()
		local p = phone({ detail = detail })
		p.sim:run(9)
		local Stage = p.sim:need("StarterPlayer/StarterPlayerScripts/Client/Library/Stage")
		local real, frames, moved, sets, mostMoved, mostSets, when, where, last = Stage.frame, 0, 0, 0, 0, 0, "", "", 0
		local set, flash, flashes, together = nil, nil, {}, 0
		Stage.frame = function(self, show, dt)
			real(self, show, dt)
			set = self
			if self.flash and self.flash ~= flash then
				flash = self.flash
				table.insert(flashes, flash.at)
				local n = 0
				for _, at in flashes do
					n += if flash.at - at < 1 then 1 else 0
				end
				together = math.max(together, n)
			end
			local canvas = self.canvas
			local now = canvas.sets - last
			last = canvas.sets
			if show.clock > 0.1 then -- the first frame fills the pools behind the curtain
				frames += 1
				moved += canvas.n
				sets += now
				if canvas.n > mostMoved then
					mostMoved, where = canvas.n, string.format("%s %.2f", show.phase, show.t)
				end
				if now > mostSets then
					mostSets, when = now, string.format("%s %.2f", show.phase, show.t)
				end
			end
		end
		local long = Sim.copy(DEVIL)
		long.first = true
		for _, result in { long, ALLY } do
			p.reveal(result)
			if result == long then
				wait(p, "See its grimoire", true, 60)
				p.press("close")
			end
			wait(p, "Continue", true, 60)
			p.press("close")
			p.sim:run(1.5)
		end
		-- and the open forge with everything on it, up to the burst
		local ids = { "gem", "horn", "gear", "scrap", "gem", "shard" }
		local forge = p.Library.forge(function() end)
		p.sim:run(1.2)
		local list = {}
		for n, id in ids do
			list[n] = { id = id, n = n }
		end
		forge:shelf(list)
		forge:heat(1)
		for i = 1, 5 do
			forge:lay(i, ids[i])
		end
		p.sim:run(0.9)
		forge:links({ true, true, true, true, true })
		p.sim:run(0.5)
		forge:lift(6)
		p.sim:run(0.3)
		forge:drop(3)
		p.sim:run(0.3)
		for x = 1, 10 do
			forge:strain(x / 10)
			p.sim:run(0.12)
		end
		p.reveal(forged("SS", "amberhorn"))
		wait(p, "Continue", true, 60)
		p.press("close")
		forge:close()
		p.sim:run(2)
		Stage.frame = real
		local parts = 0
		for _, thing in set.folder:GetDescendants() do
			parts += if thing:IsA("BasePart") then 1 else 0
		end
		print(string.format("  %s: %d parts, %.0f moved and %.0f values changed per frame, at most %d (%s) and %d (%s)", kind, parts, moved / frames, sets / frames, mostMoved, where, mostSets, when))
		check("light enough", mostMoved < 260 + detail * 240 and mostSets < 300 + detail * 300)
		check("never more than three flashes in a second", #flashes > 3 and together <= 3, together)
		errors(p)
	end)
end

run("scene", function()
	-- the scene of an ultimate still has the camera when a result arrives
	local p = phone()
	p.sim:run(3)
	local Scene = p.get("Stage")
	local asked, free = false, false
	local busy, release = Scene.busy, Scene.release
	Scene.busy = function()
		return not free
	end
	Scene.release = function()
		asked = true
	end
	p.reveal(ALLY)
	p.sim:run(0.5)
	check("asks for the camera", asked)
	check("waits for it", p.sim.camera.CameraType.Name ~= "Scriptable")
	free = true
	p.sim:run(0.3)
	check("takes it once it is free", p.sim.camera.CameraType.Name == "Scriptable")
	free = false
	p.press("skip")
	wait(p, "Continue", false, 5)
	p.press("close")
	p.sim:run(1)
	p.reveal(ALLY)
	p.sim:run(1.6)
	check("does not wait for ever", p.sim.camera.CameraType.Name == "Scriptable")
	Scene.busy, Scene.release = busy, release
	p.Library.stop()
	errors(p)
end)

run("broken", function()
	local p = phone()
	p.sim:run(3)
	local before = p.look()
	local Show = p.sim:need("StarterPlayer/StarterPlayerScripts/Client/Library/Show")
	local real = Show.draw
	p.reveal(BEAST)
	p.sim:run(2)
	Show.draw = function()
		error("made to fail")
	end
	p.sim:run(0.5)
	check("the screen is given back", not p.Library.busy())
	p.same("after a failure", before)
	Show.draw = real
	p.reveal(ALLY)
	p.sim:run(1)
	p.press("skip")
	check("the next show still works", wait(p, "Ringer", false, 5) < 5)
	p.Library.stop()
	p.sim:run(0.2)
	p.same("after stop", before)
	-- an unknown winner still gets a card
	p.reveal({ source = "vessel", items = { { kind = "beast", id = "nobodyKnowsMe" } } })
	p.sim:run(1)
	p.press("skip")
	check("unknown winner", wait(p, "nobodyKnowsMe", false, 5) < 5)
	wait(p, "Continue", false, 5)
	p.press("close")
	p.sim:run(1)
	check("free again", not p.Library.busy())
	errors(p, "made to fail")
end)

print(if bad == 0 then `library: all {good} checks passed` else `library: {bad} of {good + bad} checks failed`)
process.exit(if bad == 0 then 0 else 1)
