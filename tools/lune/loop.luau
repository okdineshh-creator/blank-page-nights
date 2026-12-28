--!nocheck
-- Films the real game: its server, its phone side, its screens and its sounds run together on the test machine, and a
-- pretend player plays one part of the loop. Nothing is staged, so what goes wrong here goes wrong in the game too.
--   tools/loop.sh play=loot level=7 step=3 ...        writes out/loop.mp4, with sound
-- play=loot   a round falls, its loot is fetched and the next wall breaks (step=6 is the captain)
-- play=fight  only the fight, with ultimate=12 (seconds into the film)
-- play=home   from a wall with a full bag to the chest, then to the forge: mix=feather,gem,... goes into the ring, the fire is lit
-- play=sell   from a wall with a full bag to the Sell stall, where the two weakest kinds of loot become ink
-- play=fall   enemies that are too strong: the bag burns
-- play=first a new player from the first page to the first barrier, who does what tests/first does. After the first wave a
--             pretend player plays on from wall to wall and goes home when the bag is full
-- play=battle from the foot of a wall through one round after the other, as long as the film lasts. Used by tools/battle.sh
-- play=race   a player far ahead (times=500) walks up to the first wall and touches nothing any more: the speed run. The film
--             shows one level, so choose seconds from the list of events it prints
-- effects=recipes records effect cues for tools/view/sound.py --recipes without needing the uploaded audio files.
-- Settings: level=1 step=1 seconds=20 lead=0 (seconds the story runs before the film starts)
--   times=1 (the player's power, times what the step asks for) bond=0 (1 to 4: how far the bond with the beast is) bag=scrap:9,gem.7:2 (the number is the level it is from) charm=ultra open=forge forges=9 (beasts made before)
--   book=tideAtlas booklevel=12 rank=4 (how fine the robe is) beast=emberhound element=water clan=saltHerons seed=4 look=0 (camera turn) back=21 up=9.5
--   follow=cinderhound (this beast follows home when a boss falls, finished or not: step=4 or 8)
--   stills="2 5 8" (a sheet of these moments instead of a film) or stills=events (pictures after everything that happens) part=2/3 (only this share of a film, tools/battle.sh glues them)
local fs = require("@lune/fs")
local luau = require("@lune/luau")
local process = require("@lune/process")
local roblox = require("@lune/roblox")
local serde = require("@lune/serde")
local stdio = require("@lune/stdio")
local CFrame, Vector2, Vector3 = roblox.CFrame, roblox.Vector2, roblox.Vector3

local set = {
	play = "loot", level = "1", step = "1", seconds = "20", lead = "0", times = "1", bag = "", charm = "", open = "forge",
	book = "tideAtlas", booklevel = "12", rank = "4", beast = "emberhound", element = "water", clan = "saltHerons",
	mix = "feather,feather,gem,feather,frostTear", forges = "9", seed = "4", ultimate = "999", look = "0", back = "21", up = "9.5", stills = "", bond = "0", part = "1/1", follow = "", effects = "files",
}
local args = { table.unpack(process.args) }
if args[1] == "--" then
	table.remove(args, 1)
end
for _, arg in args do
	local key, value = string.match(arg, "^(%w+)=(.*)$")
	if key then
		assert(set[key], "no such setting: " .. key)
		set[key] = value
	end
end
local output = assert(args[1], "where to?")
math.randomseed(tonumber(set.seed)) -- the same settings give the same film
local W, H, FPS = 1280, 720, if set.stills == "events" then 12 else 24

-- ───────────────────────── the machine ─────────────────────────

-- The screens' own preview tool knows how a screen is laid out and how things on it move. Its first part is used here too.
local LUNE = { ["@lune/fs"] = fs, ["@lune/luau"] = luau, ["@lune/process"] = process, ["@lune/roblox"] = roblox, ["@lune/serde"] = serde, ["@lune/stdio"] = stdio }
local function open(source, name, more)
	return luau.load(source, { debugName = name, environment = setmetatable({ require = function(what)
		return more[what] or LUNE[what] or error(`{name} wants {what}`)
	end }, { __index = getfenv and getfenv() or _G }) })()
end
local function cut(source, at)
	local from = string.find(source, at, 1, true)
	assert(from, "tools/ui/stage.luau changed, update tools/lune/loop.luau: " .. at)
	return string.sub(source, 1, from - 1), string.sub(source, from)
end
local top = cut(fs.readFile("tools/ui/stage.luau"), "-- ───────────── run ─────────────")
local before, after = cut(top, "local Sim = luau.load(source")
local HEAR = [[swap("extraOf(self).playing = true", "extraOf(self).playing = true if Sim.heard then Sim.heard(self) end")]]
local screens = open(before .. HEAR .. "\n" .. after .. "\nreturn { Sim = Sim, move = moveTweens, snapshot = snapshot, size = function(s) size = s end }", "screens", {})
screens.size({ w = W, h = H, touch = false, left = 0, right = 0, bottom = 0, top = 58 })
-- both tools teach the machine the same few things; the second time is not an error here
local calm = setmetatable({ implementProperty = function(...)
	pcall(roblox.implementProperty, ...)
end, implementMethod = function(...)
	pcall(roblox.implementMethod, ...)
end }, { __index = roblox })
local machine = { ["../tools/lune/sim"] = screens.Sim, ["@lune/roblox"] = calm }
local Harness = open(fs.readFile("tests/harness.luau"), "harness", machine)
machine["./looter"] = open(fs.readFile("tests/looter.luau"), "looter", {})
local Bot = open(fs.readFile("tests/bot.luau"), "bot", machine)

local NEW = set.play == "first"
local sim = Harness.new({ viewport = Vector2.new(W, H), strict = false, opening = NEW })
if set.follow ~= "" then
	for _, file in sim.game:GetService("ReplicatedStorage").Shared.Content.Tiers:GetChildren() do
		sim:need("ReplicatedStorage/Shared/Content/Tiers/" .. file.Name).open = true
	end
	sim:need("ReplicatedStorage/Shared/Rules/Tiers").roll = function()
		return set.follow
	end
end
sim:start("ServerScriptService/Server")
sim:run(0.2)
sim.camera.ViewportSize = Vector2.new(W, H)
sim.game:GetService("GuiService").TopbarInset = roblox.Rect.new(170, 0, W, 58)
sim.env.Instance = { new = function(class, parent)
	local i = roblox.Instance.new(class)
	if i:IsA("ScreenGui") then
		i.AbsolutePosition, i.AbsoluteSize = Vector2.new(0, 0), Vector2.new(W, H)
	elseif i:IsA("GuiObject") then
		i.AbsolutePosition, i.AbsoluteSize = Vector2.new(0, 0), Vector2.new(100, 100)
	end
	if parent then
		i.Parent = parent
	end
	return i
end }

-- ───────────────────────── the player ─────────────────────────

local bot
if NEW then -- tests/first plays, nobody else
	set.element, set.clan, set.rank, set.bond, set.level, set.step = "fire", "lanternMoths", "1", "0", "1", "1"
	-- the pretend player only looks on until newcomer.luau lets it play (go)
	local newcomer, ask = sim:join("Newcomer", 88), Bot.ask
	Bot.ask = function() end
	bot = Bot.new(setmetatable({ join = function()
		return newcomer
	end }, { __index = function(_, key)
		local value = sim[key]
		return if type(value) == "function" then function(_, ...)
			return value(sim, ...)
		end else value
	end }), "Newcomer", 88, { kind = "hand", dodge = 0.9, seed = tonumber(set.seed) })
	Bot.ask, bot.step = ask, function() end
else
	bot = Bot.new(sim, "Tester", 101, { kind = "hand", dodge = 0.9, element = set.element, clan = set.clan, seed = tonumber(set.seed) })
end
local me = bot.player
sim:run(1)
local SERVER, SHARED = "ServerScriptService/Server/Systems/", "ReplicatedStorage/Shared/"
local People, Cheats, Runs = sim:need(SERVER .. "People"), sim:need(SERVER .. "Cheats"), sim:need(SERVER .. "Runs")
local Content, Levels, Rounds = sim:need(SHARED .. "Content"), sim:need(SHARED .. "Rules/Levels"), sim:need(SHARED .. "Rules/Rounds")
local level, step = tonumber(set.level), tonumber(set.step)
local info = Rounds.get(level, step)
local person = People.get(me)
local profile = person and person.profile
local star = tonumber(set.bond) -- the stage of the bond with the beast: horns, armour and wings on the player
if not NEW then
	profile.clan = set.clan
	profile.settings.tutorial, profile.forges = "done", tonumber(set.forges)
	for _, cheat in { "level", "book", "booklevel", "beast" } do -- somebody who has been here for a while
		Cheats.run(person, cheat, set[cheat])
	end
	Cheats.run(person, "power", tostring(info.recommended * tonumber(set.times)))
	if star > 0 then
		profile.beasts[set.beast].star = star
	end
	for id, n in string.gmatch(set.bag, "([%w%.]+):(%d+)") do
		assert(Content.lootItem[id], "no such loot: " .. id)
		profile.bag[id] = tonumber(n)
	end
	if set.charm ~= "" then
		profile[set.charm] = 1
	end
	if set.play == "race" then
		profile.cleared = math.max(profile.cleared, 6) -- somebody who knows every boss: none of them shows himself again
	end
	People.changed(person, true)
end

local CLIENT = "StarterPlayer/StarterPlayerScripts/Client/"
sim:need(CLIENT .. "Controllers/Screen").low = function() -- 24 pictures a second look like a weak phone to the game
	return false
end
sim.game:GetService("Workspace"):SetAttribute("CarryWelds", true) -- the library's scenes move their pieces by hand here
local files = sim:need(SHARED .. "Content/Sounds").files
for name in files do -- as if they had been uploaded
	local present = if set.effects == "recipes" then name:match("^bpn%-effects%-") ~= nil else fs.isFile(`sounds/upload/{name}.ogg`)
	files[name] = if present then "rbxassetid://" .. name else ""
end
local client = Harness.client(sim, me)
local Rigs, Stage, Run = client("Rigs"), client("Stage"), client("RunView")
local UI = sim:need(CLIENT .. "UI")
local Shots = require("./shots")(sim, me)
local scene, round = Shots.scene, Shots.round

-- The player's own body: the machine only has a bare root, so a figure walks along with it.
local fires = Content.element[Content.beast[set.beast].element]
local bond = if star > 0 then { stage = star, main = fires.main, light = fires.light, wing = "skin" } else nil
local robed = sim:need(SHARED .. "Kit/Standin")(Content.element[set.element].main, { clan = set.clan, rank = tonumber(set.rank), fine = 3, bond = bond })
local you = Rigs.build(robed, { at = CFrame.new(0, 0, 0), detail = 3, colour = 1 })
local was, clip, castAt, lie = nil, "idle", -9, 0
local function body(dt)
	local root = me.Character and me.Character:FindFirstChild("HumanoidRootPart")
	if not root then
		return
	end
	lie = math.clamp(lie + (if Run.phase == "down" then dt else -dt) * 2.2, 0, 1)
	local at = root.CFrame * CFrame.new(0, -3 + 0.5 * lie, 0) * CFrame.Angles(math.rad(86 * lie * lie), 0, 0)
	local speed = if was then (at.Position - was).Magnitude / dt else 0
	was = at.Position
	local want = if speed > 2 and speed < 80 and lie == 0 then "walk" else "idle"
	if want ~= clip and sim.now - castAt > 0.6 then
		clip = want
		you:play(want)
	end
	you:move(at)
end

-- ───────────────────────── what the player does ─────────────────────────

local began, start = math.huge, sim.now -- of the film and of the story
local function filmed(): number
	return sim.now - began
end
local function hub(name)
	return sim.game:GetService("Workspace").World.chimewick.Spots[name].CFrame.Position
end
local goal = nil -- a place in the lobby to walk to
local choose = bot.choose
function bot:choose(x, z)
	if self.phase == "hub" and not NEW then
		return if goal then goal.X else x, if goal then goal.Z else z
	end
	return choose(self, x, z)
end
local shop = bot.shop
function bot:shop() -- the film decides what is made at home, only a new player shops alone
	return if NEW then shop(self) else true
end
local ask = bot.ask
function bot:ask(name, ...)
	if name == "Cast" and Run.phase == "fight" then
		castAt = sim.now
		you:play("cast")
		you.pose:kick("wings", 9) -- as Controllers/Marks does it
	end
	if name ~= "Rebirth" and name ~= "ClaimOffline" then
		return ask(self, name, ...)
	end
	return nil
end
local press, asked = bot.press, false
function bot:press()
	if filmed() >= tonumber(set.ultimate) and not asked and next(self.foes) and self.phase == "fight" then
		asked = true
		self:ask("Cast", "ultimate")
		self.nextBasic, self.nextSkill = sim.now + 4, sim.now + 4 -- the camera is with the beast
		return
	end
	self.ready.ultimate = math.huge
	press(self)
end

-- A button by its name or its words, first on what lies on top.
local function button(name)
	local layers = {}
	for _, layer in me.PlayerGui:GetChildren() do
		if layer.ClassName == "ScreenGui" and layer.Enabled then
			table.insert(layers, layer)
		end
	end
	table.sort(layers, function(a, b)
		return a.DisplayOrder > b.DisplayOrder
	end)
	for _, layer in layers do
		for _, b in layer:GetDescendants() do
			if b:IsA("GuiButton") and b.Visible then
				if b.Name == name then
					return b
				end
				for _, label in b:GetDescendants() do
					if label.ClassName == "TextLabel" and string.find(label.Text, name, 1, true) == 1 then
						return b
					end
				end
			end
		end
	end
	return nil
end
local function tap(name)
	local b = button(name)
	if b then
		screens.Sim.signalOf(b, "Activated"):Fire()
	else
		print("problem: no button " .. name)
	end
end

-- where a finger is
local function spot()
	local layer = sim.env.Instance.new("ScreenGui", me.PlayerGui)
	layer.Name, layer.DisplayOrder, layer.IgnoreGuiInset = "Finger", 200, true
	local mark = sim.env.Instance.new("Frame", layer)
	mark.Size, mark.AnchorPoint = roblox.UDim2.fromOffset(H / 11, H / 11), Vector2.new(0.5, 0.5)
	mark.BackgroundColor3, mark.BackgroundTransparency = roblox.Color3.new(1, 1, 1), 0.5
	sim.env.Instance.new("UICorner", mark).CornerRadius = roblox.UDim.new(0.5, 0)
	return layer, mark
end

-- A finger carries an emblem into a socket, or with no socket it holds a button. A pale spot shows where it is.
local function finger(name, seconds, socket)
	return function()
		screens.Sim.place(me.PlayerGui)
		local b = button(name)
		local to = if socket then button("Socket" .. socket) else nil
		if not b or (socket and not to) then
			print("problem: nothing to touch, " .. name)
			return
		end
		local service = sim.game:GetService("UserInputService")
		local from = b.AbsolutePosition + b.AbsoluteSize / 2
		local goal_ = if to then to.AbsolutePosition + to.AbsoluteSize / 2 else from
		local touch = { UserInputType = roblox.Enum.UserInputType.Touch, Position = Vector3.new(from.X, from.Y, 0) }
		local layer, mark = spot()
		local function go(t)
			local at = from:Lerp(goal_, t * t * (3 - 2 * t)) - Vector2.new(0, if to then math.sin(t * math.pi) * H / 14 else 0)
			touch.Position = Vector3.new(at.X, at.Y, 0)
			mark.Position = roblox.UDim2.fromOffset(at.X, at.Y)
		end
		go(0)
		screens.Sim.signalOf(b, "InputBegan"):Fire(touch)
		local count = math.floor(seconds * FPS)
		for i = 1, count + 1 do
			sim.env.task.delay(i / FPS, function()
				if to then
					go(math.min(1, i / count))
					screens.Sim.signalOf(service, "InputChanged"):Fire(touch)
				end
				if i > count then
					screens.Sim.signalOf(service, "InputEnded"):Fire(touch)
					if b.Parent then
						screens.Sim.signalOf(b, "InputEnded"):Fire(touch)
					end
					layer:Destroy()
				end
			end)
		end
	end
end
-- mix=feather,feather,gem,feather,frostTear: one emblem after another goes into the ring, then the fire is lit
local function forging(cues, at)
	local socket = 0
	for id in string.gmatch(set.mix, "[%w%.]+") do
		socket += 1
		table.insert(cues, { at, finger(Content.lootItem[id].name, 0.55, socket) })
		at += 1.05
	end
	if set.charm ~= "" then
		table.insert(cues, { at + 0.5, function()
			tap(if set.charm == "ultra" then "Ultra Luck" else "Lucky Ink")
		end })
		at += 1.5
	end
	table.insert(cues, { at + 0.7, finger("Gold", 1.4) })
	return cues
end

-- The kind of loot at home that is worth the least.
local function weakest(): string
	local rows = sim:need(SHARED .. "Rules/Loot").rows(profile.loot)
	return rows[#rows].id
end

-- A tap that can be seen: a finger on the button for a moment.
local function touch(name)
	return function()
		finger(name, 0.3)()
		sim.env.task.delay(0.2, tap, name)
	end
end

-- cues = things that happen at a time of the film. ready = the moment the film starts
local fight = { ready = function()
	return Run.phase == "fight"
end }
local STORIES = {
	fight = fight,
	loot = fight,
	fall = { ready = function()
		return Run.phase == "fight" and Run.me.hp < Run.me.max * 0.45
	end },
	first = { ready = function()
		return true
	end },
	battle = { ready = function()
		return Run.phase == "gate" and Run.gate ~= nil
	end },
	race = { ready = function()
		return level == 1 or Run.race ~= nil
	end },
	sell = {
		ready = function()
			return Run.phase == "gate" and Run.gate ~= nil
		end,
		cues = {
			{ 0.9, touch("Go home") },
			{ 3.4, touch("Close") },
			{ 3.8, function()
				goal = hub("seller")
			end },
			{ 7, function()
				UI.visit("sell")
			end },
			{ 8.6, function()
				touch(`Sell {profile.loot[weakest()]}`)()
			end },
			{ 10, function()
				touch(`Sell {profile.loot[weakest()]}`)()
			end },
		},
	},
	home = {
		ready = function()
			return Run.phase == "gate" and Run.gate ~= nil
		end,
		cues = forging({
			{ 1.2, function()
				bot:ask("Leave")
			end },
			{ 4.2, function()
				goal = hub("chest") + Vector3.new(-5, 0, -4)
			end },
			{ 7, function()
				goal = hub("forge") + Vector3.new(-6, 0, -3)
			end },
			{ 8.4, function()
				if set.open == "forge" then
					tap("Forge") -- on the card that shows what came home
				else
					UI.open(set.open)
				end
			end },
		}, 9.6),
	},
}
local story = assert(STORIES[set.play], "no such story: " .. set.play)
local decide = bot.decide
if set.play == "battle" then
	function bot:decide()
		if filmed() > 0.3 then
			decide(self)
		end
	end
elseif set.play ~= "loot" and not NEW then
	function bot:decide() end
end
local think = bot.think
function bot:think() -- once the film runs, nobody walks off to the next fight by themselves
	if NEW or self.phase ~= "hub" or sim.now < began then
		think(self)
	end
end
if set.play == "fall" then
	bot.dodges = 0
elseif set.play == "race" then
	function bot:step(dt) -- a few steps up to the first wall, then the phone runs by itself
		local root = me.Character and me.Character:FindFirstChild("HumanoidRootPart")
		if root and Run.phase == "hub" and level == 1 then
			root.CFrame += Vector3.new(0, 0, -20 * dt)
		end
	end
end

-- ───────────────────────── the camera ─────────────────────────

local area = info and Levels.get(level).area

-- Somebody who keeps the important thing in view: behind the player, turned slowly toward the enemies, the loot,
-- the wall or the next place in the lobby.
local yaw = math.rad(tonumber(set.look))
local function aim(at, face)
	local sum, n = Vector3.zero, 0
	for _, foe in Run.enemies do
		sum, n = sum + foe.pos, n + 1
	end
	if n > 0 then
		return sum / n
	elseif Run.phase == "hub" then
		return goal or if NEW then at + face * 20 else hub("chest")
	end
	return client("Drops").near(at) or Run.front() or Run.centre
end
local eye
local function camera(dt)
	local root = me.Character and me.Character:FindFirstChild("HumanoidRootPart")
	if not root then
		return
	end
	local at = root.CFrame.Position
	local to = aim(at, root.CFrame.LookVector)
	local way = if to then to - at else Vector3.zero
	if Vector3.new(way.X, 0, way.Z).Magnitude > 6 then
		local want = math.atan2(-way.X, -way.Z)
		local turn = (want - yaw + math.pi) % (2 * math.pi) - math.pi
		yaw += turn * (1 - math.exp(-(if set.play == "race" then 0.12 else 1.1) * dt)) -- in a race nobody has time to turn it
	end
	local want = at + CFrame.Angles(0, yaw, 0) * Vector3.new(0, tonumber(set.up), tonumber(set.back))
	local ring = if Run.phase == "fight" then area.rings[Rounds.get(level, Run.index).circle] else nil
	-- it stays inside the circle, once the player is in it: behind its edge stand the magic seals
	if ring and Vector3.new(at.X - area.origin.x - ring.x, 0, at.Z - area.origin.z - ring.z).Magnitude < area.ringRadius then
		local out = Vector3.new(want.X - area.origin.x - ring.x, 0, want.Z - area.origin.z - ring.z)
		local over = out.Magnitude - (area.ringRadius + 6)
		if over > 0 then
			want += Vector3.new(0, over * 0.35, 0) - out.Unit * over
		end
	end
	eye = if eye and (eye - want).Magnitude < 60 then eye:Lerp(want, 1 - math.exp(-9 * dt)) else want
	sim.camera.CFrame = CFrame.lookAt(eye, at + CFrame.Angles(0, yaw, 0) * Vector3.new(0, 2.5, -7))
end
sim.game:GetService("RunService"):BindToRenderStep("FilmCamera", 200, camera)

-- ───────────────────────── sounds ─────────────────────────

-- What the game plays, for tools/view/sound.py: one line for each start of a sound and for each change of a loop.
local heard, loops, numbers = {}, {}, 0
local function loudness(sound)
	local loud = sound.Volume * (if sound.SoundGroup then sound.SoundGroup.Volume else 1)
	local spot, pan = sound.Parent, 0
	if spot and spot.ClassName == "Attachment" then
		local near, far = sound.RollOffMinDistance, sound.RollOffMaxDistance
		local way = sim.camera.CFrame:PointToObjectSpace(spot.WorldPosition)
		local d = way.Magnitude
		if d > near then
			loud *= math.max(0, math.min(near / d, (far - d) / (far - near)))
		end
		pan = way.X / math.max(d, 20)
	end
	return round(loud), round(pan)
end
function screens.Sim.heard(sound)
	numbers += 1
	local loud, pan = loudness(sound)
	table.insert(heard, serde.encode("json", {
		t = round(sim.now), n = numbers, file = string.match(sound.SoundId, "[%w%-]+$"), from = sound.PlaybackRegion.Min, to = sound.PlaybackRegion.Max,
		speed = round(sound.PlaybackSpeed), loud = loud, pan = pan, loop = sound.Looped,
	}))
	if sound.Looped then
		loops[sound] = { n = numbers, loud = loud }
	end
end
local function hearLoops()
	for sound, loop in loops do
		local there = pcall(function()
			return sound.Parent.Name
		end)
		local loud = if there and screens.Sim.extraOf(sound).playing then loudness(sound) else 0
		if loud ~= loop.loud then
			loop.loud = loud
			table.insert(heard, serde.encode("json", { t = round(sim.now), n = loop.n, loud = loud }))
		end
		if not there then
			loops[sound] = nil
		end
	end
end

-- ───────────────────────── one picture ─────────────────────────

local dt = 1 / FPS
local cue = 1
local function tick()
	screens.move(sim.now + dt)
	bot:step(dt)
	body(dt)
	sim:run(dt, dt)
	Shots.step(dt)
	hearLoops()
	local next_ = story.cues and story.cues[cue]
	if next_ and filmed() >= next_[1] then
		cue += 1
		next_[2]()
	end
end

local mid = Vector3.new(area.origin.x + area.rings[info.circle].x, 0, area.origin.z + area.rings[info.circle].z)
if set.play == "home" then
	mid = Vector3.new(28, 0, 92)
elseif set.play == "sell" then
	mid = Vector3.new(20, 0, 56)
elseif NEW then
	mid = Vector3.new(0, 0, 45)
end

-- Everything that stands still comes from the world's own tool, what moves in it is watched here.
local function scenery()
	scene.world = serde.decode("json", fs.readFile(`out/world/{area.id}.json`))
	local moving = {}
	local first = scene.world.frames and scene.world.frames[1]
	for _, row in first and first.moved or {} do
		moving[row[1] + 1] = true
	end
	local still = {}
	for i, shape in scene.world.shapes do
		if not moving[i] then
			table.insert(still, shape)
		end
	end
	scene.world.shapes, scene.world.frames = still, nil
	-- the world's own tool draws every area around 0, in the game each one stands at its own place
	local x, z = area.origin.x, area.origin.z
	for _, shape in still do
		shape[9] += x
		shape[11] += z
	end
	for _, list in { scene.world.lights or {}, scene.world.mists or {}, scene.world.nets or {}, scene.world.signs or {} } do
		for _, thing in list do
			thing.p[1] += x
			thing.p[3] += z
		end
	end
	if scene.world.land then
		scene.world.land.x0 += x
		scene.world.land.z0 += z
	end
	scene.focus, scene.shadow = { round(mid.X), 0, round(mid.Z) }, 80
	scene.env.floor.r = 160
	local home = sim.game:GetService("Workspace"):FindFirstChild("World")
	local land = home and home:FindFirstChild(area.id)
	local places = {}
	for _, p in land and land:GetDescendants() or {} do
		if not p:IsA("BasePart") then
			continue
		elseif string.match(p:GetFullName(), "%.Barrier%d*%.%a+") and not string.find(p:GetFullName(), "%.Wall$") then
			if not pcall(function() return p.LocalTransparencyModifier end) then
				p.LocalTransparencyModifier = 0
			end
			Shots.veiled[p] = true
			table.insert(Shots.movers, p) -- the walls of magic ahead: the still picture has none, because they burst
		elseif (p.CFrame.Position - mid).Magnitude < 130 then
			places[p] = p.CFrame
		end
	end
	return function()
		for p, at in places do
			if p.Parent and p.CFrame ~= at then
				table.insert(Shots.movers, p)
			end
		end
		print(`{#scene.world.shapes} parts stand still around it, {#Shots.movers} move`)
	end
end

local pages, most = {}, 0
local function see(label)
	local cf = sim.camera.CFrame
	local at, ahead = cf.Position, cf.Position + cf.LookVector * 10
	local flat = cf.LookVector:Cross(Vector3.new(0, 1, 0)).Unit
	local roll = math.deg(math.atan2(cf.RightVector.Y, cf.RightVector:Dot(flat)))
	Shots.shoot(label, { p = { round(at.X), round(at.Y), round(at.Z) }, l = { round(ahead.X), round(ahead.Y), round(ahead.Z) }, f = round(sim.camera.FieldOfView), roll = round(roll) })
	local f = scene.frames[#scene.frames]
	Shots.pictureOf(f)
	f.hud = nil -- the screens are drawn on top in a second go
	local blot, reach = Stage.blot()
	if blot and reach > 0.5 then
		f.gone = { round(blot.X), round(blot.Z), round(reach) }
	end
	most = math.max(most, #f.fx)
	for _, d in me.PlayerGui:GetDescendants() do -- text that fills its box: the page that draws the screens wants a size
		if d.ClassName == "TextLabel" and d.TextScaled then
			local size = d.Size
			local box = Vector2.new(size.X.Scale * W + size.X.Offset, size.Y.Scale * H + size.Y.Offset)
			d.TextSize = math.floor(math.min(100, box.Y / 1.2, box.X / math.max(1, #d.Text * 0.45)))
		end
	end
	table.insert(pages, serde.encode("json", screens.snapshot(me.PlayerGui)))
	scene.frames[#scene.frames] = serde.encode("json", f) -- as text, a long film would not fit into memory otherwise
end

-- ───────────────────────── the film ─────────────────────────

for _, event in { "enter", "gate", "round", "clear", "drop", "follow", "take", "over", "leave", "phase", "open", "ultimate", "down" } do -- what happens when, to choose the length of a film
	Run.on(event, function(e)
		print(string.format("%6.2f  %s %s", if began < math.huge then filmed() else sim.now - start - 1000, event, tostring(e.kind or e.how or e.attack or (e.ids and #e.ids) or (e.list and #e.list) or "")))
	end)
end

if step > 1 then -- as if the steps before had just been won
	local World = sim:need(SERVER .. "World")
	local move = World.move
	function World.move(who, where, _, _, ...)
		World.move = move
		person.run.info = Rounds.get(level, step - 1)
		local ring = area.rings[person.run.info.circle] -- who stands in the square after a won round has walked home
		move(who, where, ring.x, ring.z, ...)
	end
end
if set.play == "race" and level == 1 then
	me.Character.HumanoidRootPart.CFrame = CFrame.new(0, 3, 46)
else
	assert(NEW or Runs.enter(person, level), "this level is closed")
end
local watch = scenery()
local waited, near = 0, false
while not (story.ready() and waited > 1.2) do
	tick()
	waited += dt
	local gate = Run.gate
	if gate and not near and set.play ~= "race" then -- no need to film the way there
		near = true
		local front = Run.front()
		if front then
			me.Character.HumanoidRootPart.CFrame = CFrame.new(front.X, 3, front.Z) * CFrame.Angles(0, math.rad(gate.face), 0)
		end
	end
	assert(waited < 90, "the story does not begin, phase " .. Run.phase)
end
watch()
local tester = me.PlayerGui:FindFirstChild("Tester") -- the test tab is only there in Studio
if tester then
	tester:Destroy()
end
print(string.format("the story begins after %.1f s with round %d", waited, Run.index or 0))

local times = {}
for t in string.gmatch(set.stills, "[%d%.]+") do
	table.insert(times, tonumber(t))
end
local film = set.stills == ""
scene.size, scene.fps, scene.columns = { W, H }, FPS, 2
if film then
	scene.cells = nil
end
began = sim.now + tonumber(set.lead)
local length = if film or #times == 0 then tonumber(set.seconds) else times[#times] + dt
if set.stills == "events" then
	local AFTER = { enter = { 1 }, gate = { 1.5 }, round = { 0.8, 4 }, clear = { 0.8 }, follow = { 2, 4 }, over = { 1, 3 }, leave = { 1.5, 5 } }
	for event, list in AFTER do
		Run.on(event, function()
			for _, seconds in list do
				table.insert(times, filmed() + seconds)
			end
			table.sort(times)
		end)
	end
end
local next_, shots = 1, 0
local share, all = string.match(set.part, "^(%d+)/(%d+)$")
local first, last = math.floor(length * FPS * (share - 1) / all + 0.5), math.floor(length * FPS * share / all + 0.5)
if film then
	length = last / FPS
end
local function shot()
	tick()
	if film and filmed() > 1e-3 then
		shots += 1
		if shots > first and shots <= last then
			see("")
		end
	elseif not film and next_ <= #times and filmed() >= times[next_] - 1e-3 then
		see(string.format("%.1f", times[next_]))
		repeat
			next_ += 1
		until next_ > #times or times[next_] > filmed()
	end
end
if NEW then
	Run.on("cast", function(e)
		if e.own ~= false then
			castAt = sim.now
			you:play("cast")
		end
	end)
	require("./newcomer")({
		sim = sim, me = me, client = client, Sim = screens.Sim, open = open, machine = machine, shot = shot, dt = dt, button = button,
		go = function()
			bot.step = nil
		end,
		left = function()
			return length - filmed()
		end,
		spot = function(at, seconds)
			local layer, mark = spot()
			mark.Position = roblox.UDim2.fromOffset(at.X, at.Y)
			sim.env.task.delay(seconds, function()
				layer:Destroy()
			end)
		end,
	})()
else
	for _ = 1, math.floor((length + tonumber(set.lead)) * FPS + 0.5) do
		shot()
	end
end
print(`{#scene.frames} pictures, at most {most} pieces, phase {Run.phase}, {#sim.errors} problems, {#heard} sounds`)
local told = {}
for _, e in sim.errors do
	if not told[e] then
		told[e] = true
		print("problem:", e)
	end
end
local reel = string.gsub(output, "%.json$", "")
local _, file = string.match(reel, "^(.*/)([^/]+)$")
local parts = {} -- a long film is more than one text can hold, so it is written in pieces that are glued together outside
for from = 1, #scene.frames, 150 do
	table.insert(parts, `{reel}.part{#parts + 1}`)
	fs.writeFile(parts[#parts], table.concat(scene.frames, "\n", from, math.min(from + 149, #scene.frames)) .. "\n")
end
assert(process.exec("sh", { "-c", `cat {table.concat(parts, " ")} > {reel}.frames && rm {table.concat(parts, " ")}` }).ok, "the pictures were not written")
fs.writeFile(reel .. ".screens", table.concat(pages, "\n"))
fs.writeFile(reel .. ".sounds", serde.encode("json", { began = round(began), length = length }) .. "\n" .. table.concat(heard, "\n"))
scene.count, scene.frames = #pages, file .. ".frames"
fs.writeFile(output, serde.encode("json", scene))
