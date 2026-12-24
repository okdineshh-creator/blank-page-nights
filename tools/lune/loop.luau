--!nocheck
-- Films the real game: its server, its phone side, its screens and its sounds run together on the test machine, and a
-- pretend player plays one part of the loop. Nothing is staged, so what goes wrong here goes wrong in the game too.
--   tools/loop.sh [name=value ...]        writes out/loop.mp4
-- play=loot   a round falls, its loot is fetched and the next wall breaks (step=6 is the captain)
-- play=fight  only the fight, with ultimate=12 (seconds into the film)
-- play=home   from a wall with a full bag to the chest, then to the forge and one forge with the best loot
-- play=fall   enemies that are too strong: the bag burns
-- Settings: level=1 step=1 seconds=20 lead=0 (seconds the story runs before the film starts)
--   times=1 (the player's power, times what the step asks for) bag=scrap:9,gem:2 charm=ultra open=forge
--   book=tideAtlas booklevel=12 beast=puddle element=water clan=saltHerons seed=4 look=0 (camera turn) back=21 up=9.5
--   stills="2 5 8" (a sheet of these moments instead of a film)
local fs = require("@lune/fs")
local luau = require("@lune/luau")
local process = require("@lune/process")
local roblox = require("@lune/roblox")
local serde = require("@lune/serde")
local stdio = require("@lune/stdio")
local CFrame, Vector2, Vector3 = roblox.CFrame, roblox.Vector2, roblox.Vector3

local set = {
	play = "loot", level = "1", step = "1", seconds = "20", lead = "0", times = "1", bag = "", charm = "", open = "forge",
	book = "tideAtlas", booklevel = "12", beast = "puddle", element = "water", clan = "saltHerons",
	seed = "4", ultimate = "999", look = "0", back = "21", up = "9.5", stills = "",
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
local W, H, FPS = 1280, 720, 24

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

local sim = Harness.server({ viewport = Vector2.new(W, H), strict = false })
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

local bot = Bot.new(sim, "Tester", 101, { kind = "hand", dodge = 0.9, element = set.element, clan = set.clan, seed = tonumber(set.seed) })
local me = bot.player
sim:run(1)
local SERVER, SHARED = "ServerScriptService/Server/Systems/", "ReplicatedStorage/Shared/"
local People, Cheats, Runs = sim:need(SERVER .. "People"), sim:need(SERVER .. "Cheats"), sim:need(SERVER .. "Runs")
local Content, Levels, Rounds = bot.Content, bot.Levels, bot.Rounds
local level, step = tonumber(set.level), tonumber(set.step)
local info = Rounds.get(level, step)
local person = People.get(me)
local profile = person.profile
profile.clan = set.clan
profile.settings.tutorial = "done"
for _, cheat in { "level", "book", "booklevel", "beast" } do -- somebody who has been here for a while
	Cheats.run(person, cheat, set[cheat])
end
Cheats.run(person, "power", tostring(info.recommended * tonumber(set.times)))
for id, n in string.gmatch(set.bag, "(%w+):(%d+)") do
	assert(Content.lootItem[id], "no such loot: " .. id)
	profile.bag[id] = tonumber(n)
end
if set.charm ~= "" then
	profile[set.charm] = 1
end
People.changed(person, true)

local CLIENT = "StarterPlayer/StarterPlayerScripts/Client/"
sim:need(CLIENT .. "Controllers/Screen").low = function() -- 24 pictures a second look like a weak phone to the game
	return false
end
local files = sim:need(SHARED .. "Content/Sounds").files
for name in files do -- as if they had been uploaded
	files[name] = if fs.isFile(`sounds/upload/{name}.ogg`) then "rbxassetid://" .. name else ""
end
local client = Harness.client(sim, me)
local Rigs, Stage, Run = client("Rigs"), client("Stage"), client("RunView")
local UI = sim:need(CLIENT .. "UI")
local Shots = require("./shots")(sim, me)
local scene, round = Shots.scene, Shots.round

-- The player's own body: the machine only has a bare root, so a figure walks along with it.
local you = Rigs.build(sim:need(SHARED .. "Kit/Standin")(Content.element[set.element].main), { at = CFrame.new(0, 0, 0), detail = 3, colour = 1 })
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
	if self.phase == "hub" then
		return if goal then goal.X else x, if goal then goal.Z else z
	end
	return choose(self, x, z)
end
function bot:shop() -- the film decides what is made at home
	return true
end
local ask = bot.ask
function bot:ask(name, ...)
	if name == "Cast" and Run.phase == "fight" then
		castAt = sim.now
		you:play("cast")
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

-- A button on the open page by its name or its words.
local function button(name)
	for _, b in me.PlayerGui:GetDescendants() do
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
	home = {
		ready = function()
			return Run.phase == "gate" and Run.gate ~= nil
		end,
		cues = {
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
				UI.open(set.open)
			end },
			{ 10.4, function()
				if set.charm ~= "" then
					tap(if set.charm == "ultra" then "Ultra Luck" else "Lucky Ink")
				end
			end },
			{ 12.6, function()
				tap("Forge ")
			end },
		},
	},
}
local story = assert(STORIES[set.play], "no such story: " .. set.play)
if set.play ~= "loot" then
	function bot:decide() end
end
if set.play == "fall" then
	bot.dodges = 0
end

-- ───────────────────────── the camera ─────────────────────────

-- Somebody who keeps the important thing in view: behind the player, turned slowly toward the enemies, the loot,
-- the wall or the next place in the lobby.
local yaw = math.rad(tonumber(set.look))
local function aim(at)
	local sum, n = Vector3.zero, 0
	for _, foe in Run.enemies do
		sum, n = sum + foe.pos, n + 1
	end
	if n > 0 then
		return sum / n
	elseif Run.phase == "hub" then
		return goal or hub("chest")
	end
	return client("Drops").near(at) or Run.front()
end
local eye
local function camera(dt)
	local root = me.Character and me.Character:FindFirstChild("HumanoidRootPart")
	if not root then
		return
	end
	local at = root.CFrame.Position
	local to = aim(at)
	local way = if to then to - at else Vector3.zero
	if Vector3.new(way.X, 0, way.Z).Magnitude > 6 then
		local want = math.atan2(-way.X, -way.Z)
		local turn = (want - yaw + math.pi) % (2 * math.pi) - math.pi
		yaw += turn * (1 - math.exp(-1.1 * dt))
	end
	local want = at + CFrame.Angles(0, yaw, 0) * Vector3.new(0, tonumber(set.up), tonumber(set.back))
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
	hearLoops()
	local next_ = story.cues and story.cues[cue]
	if next_ and filmed() >= next_[1] then
		cue += 1
		next_[2]()
	end
end

local area = info and Levels.get(level).area
local mid = Vector3.new(area.origin.x + area.rings[info.circle].x, 0, area.origin.z + area.rings[info.circle].z)
if set.play == "home" then
	mid = Vector3.new(28, 0, 92)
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
	scene.focus, scene.shadow = { round(mid.X), 0, round(mid.Z) }, 80
	scene.env.floor.r = 160
	local home = sim.game:GetService("Workspace"):FindFirstChild("World")
	local places = {}
	for _, p in home and home:GetDescendants() or {} do
		if p:IsA("BasePart") and (p.CFrame.Position - mid).Magnitude < 130 then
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

for _, event in { "enter", "gate", "round", "clear", "drop", "take", "over", "leave" } do -- what happens when, to choose the length of a film
	Run.on(event, function(e)
		print(string.format("%6.2f  %s %s", if began < math.huge then filmed() else sim.now - start - 1000, event, tostring(e.kind or e.how or (e.ids and #e.ids) or (e.list and #e.list) or "")))
	end)
end

assert(Runs.enter(person, level), "this level is closed")
if step > 1 then -- as if the steps before had just been won
	person.run.info = Rounds.get(level, step - 1)
end
local watch = scenery()
local waited, near = 0, false
while not (story.ready() and waited > 1.2) do
	tick()
	waited += dt
	local gate = Run.gate
	if gate and not near then -- no need to film the way there
		near = true
		local front = Run.front()
		if front then
			me.Character.HumanoidRootPart.CFrame = CFrame.new(front.X, 3, front.Z) * CFrame.Angles(0, math.rad(gate.face), 0)
		end
	end
	if gate and set.play ~= "home" and waited > 1 then
		bot:ask("BreakWall")
	end
	assert(waited < 90, "the story does not begin, phase " .. Run.phase)
end
watch()
print(string.format("the story begins after %.1f s", waited))

local times = {}
for t in string.gmatch(set.stills, "[%d%.]+") do
	table.insert(times, tonumber(t))
end
local film = #times == 0
scene.size, scene.fps, scene.columns = { W, H }, FPS, 2
if film then
	scene.cells = nil
end
began = sim.now + tonumber(set.lead)
local length = if film then tonumber(set.seconds) else times[#times] + dt
local next_ = 1
for _ = 1, math.floor((length + tonumber(set.lead)) * FPS + 0.5) do
	tick()
	if film and filmed() > 0 then
		see("")
	elseif not film and next_ <= #times and filmed() >= times[next_] - 1e-3 then
		see(string.format("%.1f", times[next_]))
		next_ += 1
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
fs.writeFile(reel .. ".frames", table.concat(scene.frames, "\n"))
fs.writeFile(reel .. ".screens", table.concat(pages, "\n"))
fs.writeFile(reel .. ".sounds", serde.encode("json", { began = round(began), length = length }) .. "\n" .. table.concat(heard, "\n"))
scene.count, scene.frames = #pages, file .. ".frames"
fs.writeFile(output, serde.encode("json", scene))
