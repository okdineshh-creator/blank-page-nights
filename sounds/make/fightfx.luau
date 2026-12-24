--!nocheck
-- Films the real game: its server, its phone side and its screens run together on the test machine, and a pretend
-- player fights. Nothing is staged, so what goes wrong here goes wrong in the game too.
--   tools/fight.sh [name=value ...]        writes out/fight.mp4
-- Settings: area=chimewick round=4 (which round the film starts with) seconds=20 level=14 booklevel=12
--   book=tideAtlas beast=puddle element=water clan=saltHerons seed=4 ultimate=12 (seconds into the film) look=0 (camera turn)
--   stills="2 5 8" (a sheet of these moments instead of a film)
local fs = require("@lune/fs")
local luau = require("@lune/luau")
local process = require("@lune/process")
local roblox = require("@lune/roblox")
local serde = require("@lune/serde")
local stdio = require("@lune/stdio")
local CFrame, Vector2, Vector3 = roblox.CFrame, roblox.Vector2, roblox.Vector3

local set = {
	area = "chimewick", round = "4", seconds = "20", level = "14", book = "tideAtlas", beast = "puddle", element = "water", clan = "saltHerons",
	seed = "4", ultimate = "12", look = "0", stills = "", lead = "0", booklevel = "12",
	hard = "", bond = "", ears = "", start = "fight", on = "1", files = "", -- hard: recommended power as a share of the player's. bond: the stage it starts with, every won wave brings the next one. ears: 1 = only listen, no pictures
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

-- The screens' own preview tool knows how a screen is laid out and how things on it move. Its first part is used here too.
local LUNE = { ["@lune/fs"] = fs, ["@lune/luau"] = luau, ["@lune/process"] = process, ["@lune/roblox"] = roblox, ["@lune/serde"] = serde, ["@lune/stdio"] = stdio }
local function open(source, name, more)
	return luau.load(source, { debugName = name, environment = setmetatable({ require = function(what)
		return more[what] or LUNE[what] or error(`{name} wants {what}`)
	end }, { __index = getfenv and getfenv() or _G }) })()
end
local source = fs.readFile("tools/ui/stage.luau")
local cut = string.find(source, "-- ───────────── run ─────────────", 1, true)
assert(cut, "tools/ui/stage.luau changed, update tools/lune/fight.luau")
local screens = open(string.sub(source, 1, cut - 1) .. "\nreturn { Sim = Sim, move = moveTweens, snapshot = snapshot, place = function(root) Sim.place(root) end, size = function(s) size = s end }", "screens", {})
local W, H, FPS = 1280, 720, 24
screens.size({ w = W, h = H, touch = false, left = 0, right = 0, bottom = 0, top = 58 })
-- both tools teach the machine the same few things; the second time is not an error here
local calm = setmetatable({ implementProperty = function(...)
	pcall(roblox.implementProperty, ...)
end, implementMethod = function(...)
	pcall(roblox.implementMethod, ...)
end }, { __index = roblox })
local Harness = open(fs.readFile("tests/harness.luau"), "harness", { ["../tools/lune/sim"] = screens.Sim, ["@lune/roblox"] = calm })
local Looter = open(fs.readFile("tests/looter.luau"), "looter", { ["../tools/lune/sim"] = screens.Sim })
local Bot = open(fs.readFile("tests/bot.luau"), "bot", { ["../tools/lune/sim"] = screens.Sim, ["./looter"] = Looter })

local sim = Harness.server({ viewport = Vector2.new(W, H), strict = false })
sim.camera.ViewportSize = Vector2.new(W, H)
sim.game:GetService("GuiService").TopbarInset = roblox.Rect.new(170, 0, W, 58)
local ears, plays = {}, {}
local function ear(real)
	local me_ = { real = real, id = #ears + 1, play = 0 }
	me_.face = setmetatable({}, {
		__index = function(_, k)
			if k == "Play" then
				return function()
					local region = real.PlaybackRegion
					table.insert(plays, {
						t = sim.now, id = me_.id, file = string.gsub(real.SoundId, "^file:", ""), from = region.Min, to = region.Max, loop = real.Looped, speed = real.PlaybackSpeed,
						near = real.RollOffMinDistance, far = real.RollOffMaxDistance, what = me_.what,
					})
					me_.play = #plays
				end
			elseif k == "Stop" then
				return function()
					me_.play = 0
				end
			end
			local v = real[k]
			if type(v) == "function" then
				return function(_, ...)
					if k == "Destroy" then
						me_.play = 0
					end
					return v(real, ...)
				end
			end
			return v
		end,
		__newindex = function(_, k, v)
			real[k] = v
		end,
	})
	table.insert(ears, me_)
	return me_.face
end
sim.env.Instance = { new = function(class, parent)
	local i = roblox.Instance.new(class)
	if class == "Sound" then
		if parent then
			i.Parent = parent
		end
		return ear(i)
	end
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
local Sounds = sim:need("ReplicatedStorage/Shared/Content/Sounds")
for file in Sounds.files do
	Sounds.files[file] = if set.files == "none" then "" else "file:" .. file
end
local bot = Bot.new(sim, "Tester", 101, { kind = "hand", dodge = 0.9, element = set.element, clan = set.clan, seed = tonumber(set.seed) })
local me = bot.player
sim:run(1)

-- a player who has been here for a while
local SERVER = "ServerScriptService/Server/Systems/"
local People, Cheats, Runs = sim:need(SERVER .. "People"), sim:need(SERVER .. "Cheats"), sim:need(SERVER .. "Runs")
local Pay = sim:need(SERVER .. "Pay")
local Content = bot.Content
local person = People.get(me)
local profile = person.profile
profile.clan = set.clan
profile.settings.tutorial = "done"
Cheats.run(person, "level", set.level)
Cheats.run(person, "book", set.book)
Cheats.run(person, "booklevel", set.booklevel)
Cheats.run(person, "beast", set.beast)
if set.bond ~= "" then
	profile.beasts[profile.beast].star = tonumber(set.bond)
	People.changed(person)
end
local area = Content.area[set.area]
local save = Pay.area(profile, area.id)
save.open, save.colour = true, math.clamp((tonumber(set.round) - 1) / #area.rounds * 100, 0, 100)
People.changed(person, true)

local CLIENT = "StarterPlayer/StarterPlayerScripts/Client/"
local Screen = sim:need(CLIENT .. "Controllers/Screen")
Screen.low = function() -- 24 pictures a second look like a weak phone to the game
	return false
end
local client = Harness.client(sim, me)
local Rigs, Stage, World = client("Rigs"), client("Stage"), client("World")
local Shots = require("./shots")(sim, me)
local scene, round = Shots.scene, Shots.round

-- the player's own body: the machine only has a bare root, so a figure walks along with it
local you = Rigs.build(sim:need("ReplicatedStorage/Shared/Kit/Standin")(Content.element[set.element].main), { at = CFrame.new(0, 0, 0), detail = 3, colour = 1 })
local before, clip, castAt = nil, "idle", -9
local ask = bot.ask
bot.ask = function(self, name, ...)
	if name == "Cast" then
		castAt = sim.now
		you:play("cast")
	end
	return ask(self, name, ...)
end
local function body(dt)
	local root = me.Character and me.Character:FindFirstChild("HumanoidRootPart")
	if not root then
		return
	end
	local at = root.CFrame * CFrame.new(0, -3, 0)
	local speed = if before then (at.Position - before).Magnitude / dt else 0
	before = at.Position
	local want = if speed > 2 then "walk" else "idle"
	if want ~= clip and sim.now - castAt > 0.6 then
		clip = want
		you:play(want)
	end
	you:move(at)
end

-- the camera of somebody who keeps the fight in view: behind the player, turned slowly toward the enemies
local yaw = math.rad(tonumber(set.look))
local eye
local function camera(dt)
	local root = me.Character and me.Character:FindFirstChild("HumanoidRootPart")
	if not root then
		return
	end
	local at = root.CFrame.Position
	local sum, n = Vector3.zero, 0
	for _, foe in client("RunView").enemies do
		sum, n = sum + foe.pos, n + 1
	end
	if n > 0 then
		local way = sum / n - at
		if Vector3.new(way.X, 0, way.Z).Magnitude > 6 then
			local goal = math.atan2(-way.X, -way.Z)
			local turn = (goal - yaw + math.pi) % (2 * math.pi) - math.pi
			yaw += turn * (1 - math.exp(-1.1 * dt))
		end
	end
	local want = at + CFrame.Angles(0, yaw, 0) * Vector3.new(0, 9.5, 21)
	eye = if eye and (eye - want).Magnitude < 60 then eye:Lerp(want, 1 - math.exp(-9 * dt)) else want
	sim.camera.CFrame = CFrame.lookAt(eye, at + CFrame.Angles(0, yaw, 0) * Vector3.new(0, 2.5, -7))
end
sim.game:GetService("RunService"):BindToRenderStep("FilmCamera", 200, camera)

-- spells in the order a person would press them, and the ultimate when the film wants it
local began, asked = math.huge, false
local press = bot.press
bot.press = function(self)
	local t = sim.now - began
	if t >= tonumber(set.ultimate) and not asked and next(self.foes) and self.phase == "fight" then
		asked = true
		self:ask("Cast", "ultimate")
		self.nextBasic, self.nextSkill = sim.now + 4, sim.now + 4
		return
	end
	if sim.now < (self.nextBasic or 0) and self.nextBasic and self.nextBasic - sim.now > 2 then
		return -- the camera is with the beast
	end
	self.ready.ultimate = math.huge
	press(self)
end

local ask = bot.ask
bot.ask = function(self, what, ...)
	if what ~= "Rebirth" then -- not in the middle of a film
		return ask(self, what, ...)
	end
	return nil
end

local dt = 1 / FPS
local function step()
	screens.move(sim.now + dt)
	bot:step(dt)
	body(dt)
	sim:run(dt, dt)
end

-- walk in, wait for the round
me.Character.HumanoidRootPart.CFrame = CFrame.new(area.origin.x + area.rings[1].x, 3, area.origin.z + area.rings[1].z + 40)
sim:run(0.5)
local Levels = sim:need("ReplicatedStorage/Shared/Rules/Levels")
local n = 1
while Levels.get(n).area.id ~= area.id do
	n += 1
end
if set.hard ~= "" then -- a level that asks for about so much of the player's power
	local m = n
	while Levels.get(m).base < person.stats.power * tonumber(set.hard) do
		if Levels.get(m).area.id == area.id then
			n = m
		end
		m += 1
	end
	profile.rebirths = math.max(profile.rebirths or 0, math.ceil(n / 6))
	print(string.format("level %d asks for %.0f, the player has %.0f", n, Levels.get(n).base, person.stats.power))
end
profile.cleared = math.max(profile.cleared or 0, n)
assert(Runs.enter(person, n), "the level is not open")
local waited = 0
while bot.phase ~= set.start and waited < 40 do
	step()
	waited += dt
end
assert(bot.phase == set.start, "no fight started, phase " .. tostring(bot.phase))
print(string.format("round %s started after %.1f s", tostring(bot.round and bot.round.number), waited))

-- the place around the fight: everything that stands still comes from the world's own tool, what moves is watched here
local ring = area.rings[1]
local mid = Vector3.new(area.origin.x + ring.x, 0, area.origin.z + ring.z)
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
do
	local home = sim.game:GetService("Workspace"):FindFirstChild("World")
	local was = {}
	for _, p in home and home:GetDescendants() or {} do
		if p:IsA("BasePart") and (p.CFrame.Position - mid).Magnitude < 130 then
			was[p] = p.CFrame
		end
	end
	for _ = 1, 14 do
		step()
	end
	for p, at in was do
		if p.Parent and p.CFrame ~= at then
			table.insert(Shots.movers, p)
		end
	end
	print(`{#scene.world.shapes} parts stand still around it, {#Shots.movers} move`)
end

local film = set.stills == ""
local times = {}
for t in string.gmatch(set.stills, "[%d%.]+") do
	table.insert(times, tonumber(t))
end
local pages = {}
local most = 0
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
scene.size, scene.fps, scene.columns = { W, H }, FPS, 2
if film then
	scene.cells = nil
end
began = sim.now + tonumber(set.lead)
for _, event in { "round", "clear", "over", "enter", "barrier" } do -- what happens when, to choose the length of a film
	client("RunView").on(event, function(e)
		if event ~= "barrier" or e.hp == e.max or e.hp == 0 then
			print(string.format("%6.2f  %s %s", sim.now - began, event, tostring(e.kind or e.how or e.hp or "")))
		end
	end)
end
local heardAll, names = {}, {}
do
	local Sound = client("Sound")
	local real = Sound.play
	Sound.play = function(name, o)
		local before_ = #plays
		local ok = real(name, o)
		for i = before_ + 1, #plays do
			plays[i].name = plays[i].name or name
		end
		if not ok then
			names[name] = (names[name] or 0) + 1
		end
		return ok
	end
end
local function listen()
	local cf = sim.camera.CFrame
	local now = {}
	for _, one in ears do
		if one.play > 0 then
			local real = one.real
			local group = real.SoundGroup
			local home_ = real.Parent
			local at = if home_ and home_.ClassName == "Attachment" then home_.WorldPosition else nil
			local loud = real.Volume * (if group then group.Volume else 1)
			table.insert(now, if at then { one.play, loud, round(at.X), round(at.Y), round(at.Z) } else { one.play, loud })
		end
	end
	table.insert(heardAll, { t = sim.now - began, at = { cf.Position.X, cf.Position.Y, cf.Position.Z }, right = { cf.RightVector.X, cf.RightVector.Y, cf.RightVector.Z }, on = now })
end
local length = if film then tonumber(set.seconds) else times[#times]
bot.Config = sim:need("ReplicatedStorage/Shared/Config")
if set.on ~= "" then -- never home, always the next wall
	bot.loaded = function()
		return false
	end
end
local next_ = 1
for i = 1, math.floor((length + tonumber(set.lead)) * FPS + 0.5) do
	step()
	local t = sim.now - began
	listen()
	if set.bond ~= "" then -- the bond is always one win away from its next stage
		local own = profile.beasts[profile.beast]
		local need = bot.Config.Bond.need
		if own.star < #need then
			own.bond = need[own.star + 1] - 1
		end
	end
	if film then
		if t > 0 and set.ears == "" then
			see("")
		end
	elseif next_ <= #times and t >= times[next_] - 1e-3 then
		see(string.format("%.2f", times[next_]))
		next_ += 1
	end
end
print(`{#scene.frames} pictures, at most {most} pieces, fell {bot.falls} times, phase {bot.phase}, {#sim.errors} problems`)
local told = {}
for _, e in sim.errors do
	if not told[e] then
		told[e] = true
		print("problem:", e)
	end
end
local reel = string.gsub(output, "%.json$", "")
for _, p in plays do
	p.t -= began
end
fs.writeFile(reel .. ".ears", serde.encode("json", { fps = FPS, plays = plays, frames = heardAll }))
local silent = {}
for name, times_ in names do
	table.insert(silent, `{name} {times_}`)
end
print(#plays .. " sounds, not played: " .. table.concat(silent, ", "))
local home, file = string.match(reel, "^(.*/)([^/]+)$")
local PART = 150 -- pictures in one file: a longer text does not fit into memory in one piece
local all, parts = scene.frames, 0
for from = 1, #all, PART do
	local some = {}
	for i = from, math.min(from + PART - 1, #all) do
		table.insert(some, all[i])
	end
	local name = `{file}.part{parts}.frames`
	fs.writeFile(`{home}/{name}`, table.concat(some, "\n"))
	scene.count, scene.frames = #some, name
	fs.writeFile(`{home}/{file}.part{parts}.json`, serde.encode("json", scene))
	parts += 1
end
fs.writeFile(reel .. ".screens", table.concat(pages, "\n"))
scene.count, scene.frames = #pages, file .. ".part0.frames"
fs.writeFile(output, serde.encode("json", scene))
print(`{parts} parts`)
