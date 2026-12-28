--!nocheck
-- Shows what the game itself builds, part by part, not what the previewer draws from the sheets. Runs the real
-- client controllers on the test machine and turns every part, drawing and light into a scene for the viewer.
--   lune run tools/lune/ingame -- models <scene.json> knights/ringer beasts/puddle ...
--   lune run tools/lune/ingame -- fx <scene.json> water.skill1 !dob.attack1      (! = done by an enemy, with floor warning)
--   lune run tools/lune/ingame -- fx <scene.json> deep fire.burst                 marks and later blows of a top ultimate
--   lune run tools/lune/ingame -- stage <scene.json> puddle.ultimate [film]      the ultimate camera, the big beast, bars and name
local fs = require("@lune/fs")
local process = require("@lune/process")
local serde = require("@lune/serde")
local roblox = require("@lune/roblox")
local Sim = require("./sim")
local CFrame, Vector3 = roblox.CFrame, roblox.Vector3

local args = { table.unpack(process.args) }
if args[1] == "--" then
	table.remove(args, 1)
end
local mode, output = args[1], args[2]
local sim = Sim.new("dist/look.rbxl", { flags = { IsServer = false }, viewport = roblox.Vector2.new(1280, 720) })
sim.camera.ViewportSize = roblox.Vector2.new(1280, 720)
-- the machine does not lay screens out, so every new piece of a screen gets a size to work with
sim.env.Instance = { new = function(class, parent)
	local i = roblox.Instance.new(class)
	if i:IsA("ScreenGui") or i:IsA("GuiObject") then
		i.AbsolutePosition, i.AbsoluteSize = roblox.Vector2.new(0, 0), if i:IsA("ScreenGui") then roblox.Vector2.new(1280, 720) else roblox.Vector2.new(100, 100)
	end
	if parent then
		i.Parent = parent
	end
	return i
end }
local CLIENT = "StarterPlayer/StarterPlayerScripts/Client/"
local me = sim:join("Tester", 1)
sim.localPlayer = me
sim.game:GetService("Players").LocalPlayer = me

do
	local pads, gui = sim.game:GetService("UserInputService"), sim.game:GetService("GuiService")
	pads.TouchEnabled, pads.MouseEnabled, pads.KeyboardEnabled, pads.GamepadEnabled = false, true, true, false
	gui.TopbarInset, gui.ReducedMotionEnabled, gui.TouchControlsEnabled = roblox.Rect.new(170, 0, 1280, 58), false, false
end

-- a film has 24 pictures a second, which the game would take for a weak phone
do
	local Screen = sim:need(CLIENT .. "Controllers/Screen")
	Screen.low = function()
		return false
	end
end

local Shots = require("./shots")(sim, me)
local scene, round, frame, capture, look, shoot, pictureOf = Shots.scene, Shots.round, Shots.frame, Shots.capture, Shots.look, Shots.shoot, Shots.pictureOf

if mode == "models" then
	local Rigs = sim:need(CLIENT .. "Controllers/Rigs")
	local KIND = { knights = "Knights", bosses = "Bosses", beasts = "Beasts", kids = "Kids", books = "Grimoires", grimoires = "Grimoires" }
	for i = 3, #args do
		local kind, id = string.match(args[i], "^(%a+)/(%w+)")
		local floats = KIND[kind] == "Grimoires"
		local rig = Rigs.spawn(KIND[kind], id, { at = CFrame.new(0, if floats then 3 else 0, 0), detail = 3, colour = if kind == "knights" then 0 else 1, scale = 1 })
		local h = rig.height
		local far = math.max(h, rig.radius * 2.1) * (if floats then 2.3 else 1.95)
		local cam = look({ round(math.sin(0.6) * far), if floats then 3.5 else round(h * 0.62), round(-math.cos(0.6) * far) }, { 0, if floats then 3 else round(h * 0.5), 0 }, 34)
		sim:run(0.6, 1 / 30)
		shoot(`{id} at rest`, cam)
		rig:colour(1)
		rig:play("attack", { hit = 0.5 })
		sim:run(0.5, 1 / 30)
		shoot(`{id} strikes`, cam)
		rig:flash(roblox.Color3.new(1, 1, 1))
		rig:freeze(0.1, 1)
		rig:launch(Vector3.new(0, 0, 1), 4, 0.6, 0.4, 1)
		sim:run(0.36, 1 / 30)
		shoot(`{id} thrown`, cam)
		sim:run(1.6, 1 / 30)
		shoot(`{id} up again`, cam)
		print(`{id}: {#rig.shell.items} parts, height {h}`)
		rig:Destroy()
		sim:run(0.1, 1 / 30)
	end
elseif mode == "fx" then
	-- the real Fx.play with a real beast, book and foes, as RunView would call it. A name that starts with ! is an enemy's
	local Content = sim:need("ReplicatedStorage/Shared/Content")
	local Rigs = sim:need(CLIENT .. "Controllers/Rigs")
	local Fx = sim:need(CLIENT .. "Fx")
	Fx.start()
	-- fx deep fire.burst: the same spell as the ultimate of a top beast, for the marks and later blows of its element
	local deep = args[3] == "deep"
	if deep then
		table.remove(args, 3)
		local Depth = sim:need("ReplicatedStorage/Shared/Kit").Depth
		Depth.of = function()
			return Depth.By.mythic
		end
	end
	for i = 3, #args do
		local enemy = string.sub(args[i], 1, 1) == "!"
		local id = string.gsub(args[i], "^!", "")
		local group = string.split(id, ".")[1]
		-- @bossEnter: one of the shared moments in Fx/Common instead of an attack
		local shared = string.match(id, "^@(.+)")
		local attack = if shared then { id = id, fx = shared, range = 14 } else Content.attack[id]
		assert(attack, `no attack called {id}`)
		local thing = Content.beast[group] or Content.boss[group] or Content.knight[group]
		local element = if thing then thing.element or Content.area[thing.area].element elseif shared then "earth" else group
		local far = math.min(attack.range or 26, if attack.radius and attack.radius > 9 then 20 else 30)
		local rig = nil
		if thing then
			local kind = if Content.beast[group] then "Beasts" elseif Content.boss[group] then "Bosses" else "Knights"
			rig = Rigs.spawn(kind, group, { at = CFrame.new(), detail = 3, colour = if enemy then 0 else 1 })
		end
		local spots = nil
		if attack.shape == "rain" or attack.shape == "flood" or attack.shape == "chain" or (attack.count or 1) > 1 and attack.shape == "bolt" then
			spots = {}
			for k = 1, attack.count or 3 do
				local a = k * 2.4
				local r = if attack.shape == "flood" then 26 else 7
				spots[k] = Vector3.new(math.cos(a) * r, 0, -(if attack.shape == "flood" then 0 else far) + math.sin(a) * r)
			end
		end
		local to = Vector3.new(0, 0, -far)
		local function socket(name)
			return if rig then rig:socket(name) else CFrame.new(1.2, 3.4, -1.4)
		end
		local hit = attack.warn or 0.35
		local c = setmetatable({
			attack = attack, color = Content.element[element], root = CFrame.new(), to = to, hit = hit, spots = spots, hits = { { t = hit, at = to, big = false } },
			seed = 3, power = 1, size = if shared then 1.7 else nil, mine = not enemy, enemy = enemy, low = false, calm = false, socket = socket, bone = socket, target = function()
				return to
			end,
		}, { __index = function(_, key)
			return if key == "from" then socket(nil) else nil
		end })
		if rig then
			rig:play(attack.clip or "attack", { hit = hit })
		end
		local foes = {}
		if not enemy then
			for k = 1, 3 do
				foes[k] = Rigs.spawn("Knights", "ringer", { at = CFrame.new(to + Vector3.new(k * 5 - 10, 0, (k % 2) * 3)) * CFrame.Angles(0, math.pi, 0), detail = 2, colour = 0 })
			end
		end
		Fx.play(attack.fx or id, c)
		local cam = look({ 19, 15, 13 }, { 0, 2, -far * 0.6 }, 52)
		local last = 0
		for _, t in if deep then { hit + 0.15, hit + 0.62, hit + 0.9, hit + 1.32, hit + 1.6, hit + 3, hit + 6, hit + 9.2 } else { hit * 0.25, hit * 0.7, hit * 0.96, hit + 0.12, hit + 0.35, hit + 0.8, hit + 1.4, hit + 2 } do
			sim:run(t - last, 1 / 30)
			last = t
			shoot(string.format("%s %.2f", id, t), cam)
		end
		sim:run(6, 1 / 20)
		print(`{id}: {Fx.count()} effects left over`)
		for _, foe in foes do
			foe:Destroy()
		end
		if rig then
			rig:Destroy()
		end
		sim:run(0.1)
	end
	local names = {}
	for name, n in sim.played do
		table.insert(names, `{name} x{n}`)
	end
	print("sounds asked for: " .. table.concat(names, ", "))
elseif mode == "stage" then
	-- Stage.ultimate as RunView calls it, seen through the camera the player gets
	local Content = sim:need("ReplicatedStorage/Shared/Content")
	local Rigs = sim:need(CLIENT .. "Controllers/Rigs")
	local Stage = sim:need(CLIENT .. "Controllers/Stage")
	local Blow = sim:need("ReplicatedStorage/Shared/Kit").Feel
	local Fx = sim:need(CLIENT .. "Fx")
	local Screen = sim:need(CLIENT .. "Controllers/Screen")
	Screen.start()
	Fx.start()
	Stage.start()
	local id, film = args[3], args[4] == "film"
	local group = string.split(id, ".")[1]
	local attack = Content.attack[id]
	assert(attack, `no attack called {id}`)
	local beast = Content.beast[group]
	local element = if beast then beast.element else group
	local color = if beast then Content.magic(beast) else Content.element[element]
	local ring = Content.area.chimewick.rings[1]
	local base = CFrame.new(ring.x, 0, ring.z + 22)
	scene.world = serde.decode("json", fs.readFile("out/world/chimewick.json"))
	scene.focus, scene.shadow = { round(ring.x), 0, round(ring.z) }, 80
	local player = Rigs.build(sim:need("ReplicatedStorage/Shared/Kit/Standin")(color.main), { at = base, detail = 3, colour = 1 })
	local book = Rigs.spawn("Grimoires", if element == "water" then "tideAtlas" else "looseLeaf", { at = base * CFrame.new(-2.4, 3.4, -1) * CFrame.Angles(0, 0.5, 0), detail = 3, colour = 1 })
	local pet = if beast then Rigs.spawn("Beasts", group, { at = base * CFrame.new(5.5, 0, 3.5), detail = 2, colour = 1 }) else nil
	local to = (base * CFrame.new(0, 0, -math.min(attack.range or 26, 28))).Position
	local foes = {}
	for k = 1, 7 do
		local a = k / 7 * 2 * math.pi
		local at = to + Vector3.new(math.cos(a) * (5 + 4 * (k % 3)), 0, math.sin(a) * (4 + 3 * (k % 2)))
		foes[k] = { at = at, rig = Rigs.spawn("Knights", "ringer", { at = CFrame.lookAt(at, base.Position), detail = 2, colour = 0 }) }
	end
	local usual = base * CFrame.lookAt(Vector3.new(6, 9, 15), Vector3.new(0, 4, -8)) -- where the player's own camera is
	sim.camera.CFrame = usual
	sim:run(0.5, 1 / 24)
	local depth = sim:need("ReplicatedStorage/Shared/Kit").Depth.of(id, false)
	local hit = depth.hit
	local c = setmetatable({
		attack = attack, color = color, root = base, to = to, hit = hit, hits = {}, seed = 3, power = 1, mine = true, low = false, calm = false, arena = 48,
		target = function()
			return to
		end,
		socket = function(name)
			return if pet then pet:socket(name or "Mouth") else book:socket("Pages")
		end,
	}, { __index = function(t, key)
		return if key == "from" then t.socket(nil) else nil
	end })
	for i, foe in foes do
		c.hits[i] = { t = hit, at = foe.at, big = true }
	end
	local function go()
		book:play(if beast then "open" else "burst", { hit = if beast then 0.14 else hit })
		player:play("cast")
		assert(Stage.ultimate(c, { beast = group, rig = pet, bookRig = book }), "Stage did not take it")
		if pet then
			pet:play("ultimate", { hit = hit })
		end
	end
	-- the ultimate's own screen, once Stage has made it
	local function titles()
		local gui = me.PlayerGui:FindFirstChild("Cutscene")
		if not gui or not gui.Enabled then
			return nil
		end
		local flash, title, under
		for _, label in gui:GetChildren() do
			if label.ClassName == "Frame" then
				flash = label
			elseif label.ClassName == "TextLabel" then
				if label.Text == attack.name then
					title = label
				else
					under = label
				end
			end
		end
		return flash, title, under
	end
	local function see(label)
		local cf = sim.camera.CFrame
		local eye, ahead = cf.Position, cf.Position + cf.LookVector * 10
		local flatRight = cf.LookVector:Cross(Vector3.new(0, 1, 0)).Unit
		local roll = math.deg(math.atan2(cf.RightVector.Y, cf.RightVector:Dot(flatRight)))
		local cam = { p = { round(eye.X), round(eye.Y), round(eye.Z) }, l = { round(ahead.X), round(ahead.Y), round(ahead.Z) }, f = round(sim.camera.FieldOfView), roll = round(roll) }
		shoot(label, cam)
		local f = scene.frames[#scene.frames]
		local flash, title, under = titles()
		if flash then
			local wipe = title:FindFirstChildOfClass("UIGradient")
			f.hud = {
				flash = round(1 - flash.BackgroundTransparency), flashColor = "#" .. flash.BackgroundColor3:ToHex(), bars = 1,
				name = title.Text, write = round((wipe.Offset.X + 0.6) / 1.2), nameAlpha = round(1 - title.TextTransparency), sub = under.Text, color = "#" .. under.TextColor3:ToHex(),
			}
		end
		pictureOf(f)
		local mid, reach = Stage.blot()
		if mid and reach > 0.5 then
			f.gone = { round(mid.X), round(mid.Z), round(reach) }
		end
	end
	scene.size = if film then { 1280, 720 } else { 640, 360 }
	scene.env.floor.r = 160
	scene.fps = 24
	local length = if film then hit + depth.after + 0.3 else depth.hold + 0.3
	local times = {}
	if film then
		scene.cells = nil
	end
	for i = 1, if film then math.floor(length * 24) else 16 do
		times[i] = if film then i / 24 else (i - 0.4) / 16 * length
	end
	if tonumber(args[4]) then -- only these moments, larger
		times = {}
		for i = 4, #args do
			table.insert(times, tonumber(args[i]))
		end
		scene.size, scene.columns = { 960, 540 }, 2
	end
	local last, landed, most = 0, false, 0
	if film then
		for _ = 1, 16 do
			sim:run(1 / 24, 1 / 24)
			see("")
		end
	end
	go()
	for _, t in times do
		while last < t - 1e-6 do
			sim.camera.CFrame = if Stage.busy() then sim.camera.CFrame else usual
			local dt = math.min(1 / 24, t - last)
			sim:run(dt, 1 / 24)
			last += dt
			if last >= hit and not landed then
				landed = true
				for i, foe in foes do
					local blow = Blow.blow(4, 5.5, false)
					foe.rig:flash()
					foe.rig:freeze(blow.stop, blow.shake)
					foe.rig:launch((foe.at - to).Unit, blow.height, blow.time, blow.rest, blow.flips)
					Screen.number(foe, foe.at + Vector3.new(0, 6, 0), 11800 + i * 937, { big = true })
				end
			end
		end
		see(string.format("%.2f", t))
		most = math.max(most, #scene.frames[#scene.frames].fx)
	end
	print(`at most {most} pieces on screen, models included`)
	sim:run(4, 1 / 20)
	print(`{id}: {Fx.count()} effects left over, camera ours: {Stage.busy()}`)
elseif mode == "crowd" then
	-- everybody the game has, standing around in Chimewick while somebody walks past: are they alive?
	--   lune run tools/lune/ingame -- crowd <scene.json> film | 0.5 1 2        names after "--only" to pick bodies
	local Rigs = sim:need(CLIENT .. "Controllers/Rigs")
	local Content = sim:need("ReplicatedStorage/Shared/Content")
	local film = args[3] == "film"
	local ring = Content.area.chimewick.rings[1]
	local mid = Vector3.new(ring.x, 0, ring.z)
	scene.world = serde.decode("json", fs.readFile("out/world/chimewick.json"))
	scene.focus, scene.shadow = { round(ring.x), 0, round(ring.z) }, 80
	scene.env.floor.r = 160
	-- kind, id, where (studs right and forward from the middle of the circle), colour, size
	local rows = {
		{ "Knights", "ringer", -9, 4, 0 }, { "Knights", "chorister", -4.6, 6, 0 }, { "Knights", "belfryGuard", 0, 4.5, 0 }, { "Knights", "ringer", 4.6, 6, 0 }, { "Knights", "snipper", 9, 4, 0 },
		{ "Bosses", "crackbell", -9, 17, 0 }, { "Bosses", "dob", 8, 17, 0 }, { "Beasts", "puddle", -15, 0, 1, 1.2 }, { "Beasts", "amberhorn", 15, 0, 1, 1.2 },
	}
	for _, row in rows do
		local at = mid + Vector3.new(row[3], 0, -row[4])
		Rigs.spawn(row[1], row[2], { at = CFrame.lookAt(at, mid + Vector3.new(row[3] * 0.4, 0, 30)), detail = 3, colour = row[5], scale = row[6] })
	end
	local you = Rigs.build(sim:need("ReplicatedStorage/Shared/Kit/Standin")(Content.element.water.main), { at = CFrame.new(mid), detail = 3, colour = 1 })
	local book = Rigs.spawn("Grimoires", "tideAtlas", { at = CFrame.new(mid), detail = 3, colour = 1 })
	you:play("walk")
	local head = me.Character and me.Character:FindFirstChild("Head")
	local eye = mid + Vector3.new(0, 11, 34)
	local cam = { p = { round(eye.X), 11, round(eye.Z) }, l = { round(mid.X), 4, round(mid.Z - 6) }, f = 50 }
	sim.camera.CFrame = CFrame.lookAt(eye, mid + Vector3.new(0, 4, -6))
	local function walk(t)
		local x = math.clamp(-17 + t * 5.2, -17, 17)
		local at = CFrame.new(mid + Vector3.new(x, 0, 9)) * CFrame.Angles(0, math.rad(-90), 0)
		you:move(at)
		book:move(at * CFrame.new(-1.6, 3.3, -2))
		if head then
			head.CFrame = at * CFrame.new(0, 4.6, 0)
		end
	end
	scene.size = if film then { 1280, 720 } else { 960, 540 }
	scene.columns = 2
	local times = {}
	if film then
		scene.cells = nil
		for i = 1, 24 * 6 do
			times[i] = i / 24
		end
	else
		for i = 3, #args do
			table.insert(times, tonumber(args[i]))
		end
	end
	walk(0)
	sim:run(1, 1 / 24)
	local last = 0
	for _, t in times do
		while last < t - 1e-6 do
			local dt = math.min(1 / 24, t - last)
			last += dt
			walk(last)
			sim:run(dt, 1 / 24)
		end
		shoot(string.format("%.2f", t), cam)
	end
	print(`{#scene.frames[#scene.frames].fx} pieces, somebody to look at: {head ~= nil}`)
elseif mode == "robe" then
	-- the robe and cape on the preview figure: robe saltHerons 1,3,6 idle,run      add film for a film
	--   lune run tools/lune/ingame -- robe <scene.json> <clans or all> <ranks> <views> [film] [fine=2] [bond=1,2,3,4] [magic=fire] [bare]
	local Rigs = sim:need(CLIENT .. "Controllers/Rigs")
	local Content = sim:need("ReplicatedStorage/Shared/Content")
	local Standin = sim:need("ReplicatedStorage/Shared/Kit/Standin")
	local film, fine, bonds, magic, bare, cape = false, 3, { "0" }, "fire", false, {}
	for i = #args, 3, -1 do
		if args[i] == "film" then
			film = true
			table.remove(args, i)
		elseif args[i] == "bare" then
			bare = true
			table.remove(args, i)
		elseif string.match(args[i], "^fine=") then
			fine = tonumber(string.sub(args[i], 6))
			table.remove(args, i)
		elseif string.match(args[i], "^bond=") then
			bonds = string.split(string.sub(args[i], 6), ",")
			table.remove(args, i)
		elseif string.match(args[i], "^cape=") then -- a cape from the gifting menu: cape=night,gold,owl
			local three, color = string.split(string.sub(args[i], 6), ","), sim:need("ReplicatedStorage/Shared/Rules/Gifts").color
			cape = { color[three[1]].color, color[three[2]].color, three[3] }
			table.remove(args, i)
		elseif string.match(args[i], "^magic=") then
			magic = string.sub(args[i], 7)
			table.remove(args, i)
		end
	end
	local clans = if (args[3] or "all") == "all" then { "lanternMoths", "saltHerons", "pennyHares", "thornOwls" } else string.split(args[3], ",")
	local VIEWS = { -- where the camera stands seen from the player, and what the player does
		front = { "idle", 3.4, 4.2, -8.6 }, back = { "idle", 2.8, 4.6, 8.6 }, side = { "idle", 9, 4, 1.5 },
		run = { "walk", 4.6, 4.8, 8.8 }, dash = { "walk", 9.6, 3.6, 1 }, ahead = { "walk", 3.6, 3.8, -9 }, cast = { "cast", 5.4, 4.4, 7.6 }, game = { "walk", 0, 9.5, 19 },
	}
	scene.columns = if film then 1 else #string.split(args[5] or "front,back,run,dash,cast", ",")
	scene.size = if film then { 1280, 720 } else { 640, 720 }
	local WINGS = { water = true, frost = true, air = true, storm = true, paper = true, light = true }
	local ranks = {} -- rank and stage of the bond
	for _, stage in bonds do
		for rank in string.gmatch(args[4] or "1", "%d+") do
			table.insert(ranks, { tonumber(rank), tonumber(stage) })
		end
	end
	for _, clan in clans do
		for _, row in ranks do
			local rank, stage = row[1], row[2]
			local color = Content.element[magic]
			local bond = if stage > 0 then { stage = stage, main = color.main, light = color.light, wing = if WINGS[magic] then "blade" else "skin" } else nil
			local you = Rigs.build(Standin(Content.element.water.main, { clan = clan, rank = rank, fine = fine, bond = bond, bare = bare, cloak = cape[1], trim = cape[2], sign = cape[3] }), { at = CFrame.new(), detail = 3, colour = 1 })
			local parts = 0
			for _, item in you.shell.items do
				parts += 1
			end
			for view in string.gmatch(args[5] or "front,back,run,dash,cast", "%a+") do
				local v = VIEWS[view]
				local at, run = CFrame.new(), v[1] == "walk"
				local function step(dt)
					if run then
						at *= CFrame.new(0, 0, -20 * dt)
						you:move(at)
					end
					local p = at.Position
					look({ round(p.X + v[2]), v[3], round(p.Z + v[4]) }, { round(p.X), if view == "game" then 3 else 2.5, round(p.Z) }, if view == "game" then 60 else 40)
					sim:run(dt, dt)
				end
				if view ~= "cast" then
					you:play(v[1])
				end
				for i = 1, if film then 48 else 40 do
					step(1 / 30)
				end
				local function shot(label)
					local p = at.Position
					shoot(label, look({ round(p.X + v[2]), v[3], round(p.Z + v[4]) }, { round(p.X), if view == "game" then 3 else 2.5, round(p.Z) }, if view == "game" then 60 else 40))
				end
				if view == "cast" then
					you:play("cast")
					you.pose:blow(roblox.Vector3.new(0, 6, 26))
					for i = 1, 8 do
						step(1 / 30)
					end
				end
				shot(`{if stage > 0 then `bond {stage}` else `{clan} {rank}`} {view}, {parts} parts`)
				if film then
					for i = 1, 24 * 3 do
						step(1 / 24)
						shot("")
					end
				end
				you:play("idle")
				at = CFrame.new()
				you:move(at)
			end
			you:Destroy()
			sim:run(0.1, 1 / 30)
		end
	end
elseif mode == "fit" then
	-- the robe on avatars of other shapes: slim ones, tall ones, a head that sits deep between the shoulders (tools/lune/bodies)
	--   lune run tools/lune/ingame -- fit <scene.json> <clan> <ranks> <bodies or all> <views: back,front,side,game> [fine=2] [bond=3]
	local Rigs, Kit = sim:need(CLIENT .. "Controllers/Rigs"), sim:need("ReplicatedStorage/Shared/Kit")
	local ROBES = "ReplicatedStorage/Shared/Looks/Robes/"
	local robe, marks = sim:need(ROBES .. "robe"), sim:need(ROBES .. "bond")
	local Bodies = require("./bodies")(sim.env, Kit)
	local fine, stage = 3, 0
	for i = #args, 3, -1 do
		local key, value = string.match(args[i], "^(%a+)=(%d)")
		if key then
			fine, stage = if key == "fine" then tonumber(value) else fine, if key == "bond" then tonumber(value) else stage
			table.remove(args, i)
		end
	end
	local VIEWS = { -- camera, where it looks, opening. All in parts of the body's height
		back = { 0.22, 1.5, 1.9, 0.62, 34 }, front = { 0.6, 0.95, -1.7, 0.62, 34 }, side = { 1.9, 0.9, 0.3, 0.6, 34 }, game = { 0, 2.46, 3.4, 1.05, 70 },
	}
	local names = if (args[5] or "all") == "all" then Bodies.order else string.split(args[5], ",")
	local views = string.split(args[6] or "back,front", ",")
	local _, ranks = string.gsub(args[4] or "1", "%d+", "")
	scene.columns, scene.size = #names * ranks, { 420, 520 }
	for _, view in views do
		for rank in string.gmatch(args[4] or "1", "%d+") do
			for _, name in names do
				local body = Bodies.list[name]
				local s = Bodies.figure(`{name} {args[3]} {rank} {fine} {stage}`, body)
				robe(s, { clan = args[3] or "lanternMoths", rank = tonumber(rank), fine = fine, body = body })
				if stage > 0 then
					marks(s, { stage = stage, fine = fine, body = body, main = roblox.Color3.fromHex("FF7A2E"), light = roblox.Color3.fromHex("FFD98A"), wing = "skin" })
				end
				local you = Rigs.build(s:finish(), { at = CFrame.new(), detail = 3, colour = 1 })
				local v, high = VIEWS[view], Bodies.height(body)
				local eye, to = { v[1] * high, v[2] * high, v[3] * high }, { 0, v[4] * high, 0 }
				for _ = 1, 45 do
					look(eye, to, v[5])
					sim:run(1 / 30, 1 / 30)
				end
				shoot(`{name} {rank}`, look(eye, to, v[5]))
				you:Destroy()
				sim:run(0.1, 1 / 30)
			end
		end
	end
elseif mode == "cape" then
	-- the cape in motion: stands, walks a bend, runs, turns round, dashes, stops, jumps, spins (tools/lune/course)
	--   lune run tools/lune/ingame -- cape <scene.json> saltHerons 6 film | 1.2 3 5   (clan, rank, then seconds)   [on=x,z,degrees] on the square   [close] [fps=30]
	local Rigs = sim:need(CLIENT .. "Controllers/Rigs")
	local Content = sim:need("ReplicatedStorage/Shared/Content")
	local Standin = sim:need("ReplicatedStorage/Shared/Kit/Standin")
	local Course = require("./course")(roblox)
	local film, near, base, fps, element = false, 1, CFrame.new(), 24, "water"
	for i = #args, 5, -1 do
		local a = args[i]
		if a == "film" then
			film = true
			table.remove(args, i)
		elseif a == "close" then
			near = 0.72
			table.remove(args, i)
		elseif string.match(a, "^fps=") then
			fps = tonumber(string.sub(a, 5))
			table.remove(args, i)
		elseif string.match(a, "^magic=") then
			element = string.sub(a, 7)
			table.remove(args, i)
		elseif string.match(a, "^on=") then
			local n = string.split(string.sub(a, 4), ",")
			base = CFrame.new(tonumber(n[1]), 0, tonumber(n[2])) * CFrame.Angles(0, math.rad(tonumber(n[3]) or 0), 0)
			scene.world = serde.decode("json", fs.readFile("out/world/evening.json"))
			scene.shadow = 34
			scene.env.floor.r = 1
			table.remove(args, i)
		end
	end
	local rig = Rigs.build(Standin(Content.element[element].main, { clan = args[3] or "saltHerons", rank = tonumber(args[4]) or 6, fine = 3 }), { at = base, detail = 3, colour = 1 })
	local clip
	local function pose(t)
		local at = Course.at(t)
		rig:move(base * at.cf)
		if at.clip ~= clip then
			clip = at.clip
			rig:play(clip)
		end
	end
	-- where the camera stands seen from the player: degrees round it, how far, how high
	local WAY = { { -1, 24, 10.5, 4.6 }, { 1.6, 30, 10.5, 4.4 }, { 3.2, 62, 10.5, 4 }, { 4.6, 40, 11, 4.2 }, { 5.5, 34, 11.5, 4.4 }, { 6.6, 92, 11.5, 4 }, { 7.3, 112, 12, 3.8 }, { 8.6, 146, 10.5, 4.4 }, { 9.6, 138, 12.5, 4 }, { 10.6, 104, 10.5, 4.6 }, { 12, 92, 10, 4.6 }, { 14.6, 74, 9.6, 4.6 } }
	local function way(t, n)
		local i = 1
		while i < #WAY - 1 and t > WAY[i + 1][1] do
			i += 1
		end
		local function slope(k)
			local a, b = WAY[math.max(1, k - 1)], WAY[math.min(#WAY, k + 1)]
			return (b[n] - a[n]) / (b[1] - a[1])
		end
		local a, b = WAY[i], WAY[i + 1]
		local long = b[1] - a[1]
		local x = math.clamp((t - a[1]) / long, 0, 1)
		return a[n] * (2 * x ^ 3 - 3 * x ^ 2 + 1) + slope(i) * long * (x ^ 3 - 2 * x ^ 2 + x) + b[n] * (3 * x ^ 2 - 2 * x ^ 3) + slope(i + 1) * long * (x ^ 3 - x ^ 2)
	end
	local eye
	local function camera(t, dt)
		local p = Course.at(t).cf.Position
		-- follows softly, so that a dash runs ahead of it for a moment
		eye = if eye then eye:Lerp(p, 1 - math.exp(-9 * dt)) else p
		local a, far = math.rad(way(t, 2)), way(t, 3) * near
		local from = base * (eye + Vector3.new(math.sin(a) * far, way(t, 4) * (0.4 + 0.6 * near), math.cos(a) * far))
		local to = base * (eye:Lerp(p, 0.4) + Vector3.new(0, 2.5, 0))
		return look({ round(from.X), round(from.Y), round(from.Z) }, { round(to.X), round(to.Y), round(to.Z) }, 48)
	end
	scene.size = if film then { 1280, 720 } else { 640, 480 }
	scene.fps = fps
	local times = {}
	if film then
		scene.cells = nil
		for i = 1, math.floor(fps * 13.4) do
			times[i] = i / fps
		end
	else
		scene.columns = 4
		for i = 5, #args do
			table.insert(times, tonumber(args[i]))
		end
	end
	pose(0)
	sim:run(0.6, 1 / 30)
	local last = 0
	for _, t in times do
		while last < t - 1e-6 do
			local dt = math.min(1 / fps, t - last)
			last += dt
			pose(last)
			camera(last, dt)
			sim:run(dt, 1 / fps)
		end
		local p = base * Course.at(t).cf.Position
		scene.focus = { round(p.X), 0, round(p.Z) }
		shoot(if film then "" else string.format("%.2f", t), camera(t, 0))
	end
	print(#rig.shell.items, "parts")
elseif mode == "stroll" then
	-- the aura walk on the preview figure, still pictures: front, side, back, three quarters, standing
	--   lune run tools/lune/ingame -- stroll <scene.json> saltHerons 6 front,side,back [at=0.1,0.35] [stand] [bare] [bond=2] [magic=fire] [fine=2]
	local Rigs = sim:need(CLIENT .. "Controllers/Rigs")
	local Content = sim:need("ReplicatedStorage/Shared/Content")
	local Standin = sim:need("ReplicatedStorage/Shared/Kit/Standin")
	local Stroll = sim:need("ReplicatedStorage/Shared/Kit/Stroll")
	local fine, stage, magic, bare, stand, open, times = 3, 0, "water", false, false, false, { 0, 0.3 }
	for i = #args, 5, -1 do
		local key, value = string.match(args[i], "^(%a+)=?(.*)$")
		local known = true
		if key == "fine" then
			fine = tonumber(value)
		elseif key == "bond" then
			stage = tonumber(value)
		elseif key == "magic" then
			magic = value
		elseif key == "bare" then
			bare = true
		elseif key == "open" then -- without the pockets
			open = true
		elseif key == "stand" then
			stand = true
		elseif key == "at" then
			times = {}
			for n in string.gmatch(value, "[%d%.]+") do
				table.insert(times, tonumber(n))
			end
		else
			known = false
		end
		if known then
			table.remove(args, i)
		end
	end
	local VIEWS = { front = { 0, 3.6, -8.6 }, side = { 9, 3.4, 0.4 }, back = { 0, 4.4, 8.6 }, three = { 5.4, 3.2, -7 }, rear = { 5.6, 4.2, 6.8 }, low = { 2.4, 0.9, -7.4 }, near = { 4.2, 2.8, -4.2 } }
	local color = Content.element[magic]
	local bond = if stage > 0 then { stage = stage, main = color.main, light = color.light, wing = "skin" } else nil
	local you = Rigs.build(Standin(color.main, { clan = args[3] or "saltHerons", rank = tonumber(args[4]) or 6, fine = fine, bond = bond, bare = bare, pockets = not open }), { at = CFrame.new(), detail = 3, colour = 1 })
	local views = string.split(args[5] or "front,three,side,back", ",")
	scene.columns, scene.size = #views, { 560, 640 }
	local state = { up = 1, phase = 0, walk = if stand then 0 else 1, beat = 0 }
	you.pose.stroll = state
	local at = CFrame.new()
	local function step(dt)
		state.beat += dt
		if not stand then
			state.phase += dt / Stroll.STEP / 2
			at *= CFrame.new(0, 0, -Stroll.SPEED * dt)
			you:move(at)
		end
		sim:run(dt, dt)
	end
	for _, moment in times do
		for _, view in views do
			local v = VIEWS[view]
			-- two rounds to settle, then on to the moment asked for
			local goal = math.floor(state.phase) + 2 + moment
			for i = 1, 400 do
				local p = at.Position
				look({ round(p.X + v[1]), v[2], round(p.Z + v[3]) }, { round(p.X), 2.5, round(p.Z) }, 40)
				step(1 / 30)
				if stand and i > 50 or not stand and state.phase >= goal - 1e-6 then
					break
				end
			end
			local p = at.Position
			scene.focus = { round(p.X), 0, round(p.Z) }
			shoot(`{view} {moment}`, look({ round(p.X + v[1]), v[2], round(p.Z + v[3]) }, { round(p.X), 2.5, round(p.Z) }, 40))
		end
	end
elseif mode == "aura" then
	-- the aura walk as the game plays it: its own controller, book and beast, with the preview figure on the player. Out of a run
	-- the hands go into the pockets, and it goes on down the first street
	--   lune run tools/lune/ingame -- aura <scene.json> clan=saltHerons rank=6 book=tideAtlas beast=cinderhound power=1000000 at=2,4,6 | film
	local set = { clan = "saltHerons", rank = "6", book = "tideAtlas", beast = "cinderhound", star = "2", power = "300000", at = "2,4.5,7,10", from = "84", place = "chimewick", fps = "24", x = "0", to = "13.4", cut = "0" }
	local film = false
	for i = 3, #args do
		local key, value = string.match(args[i], "^(%a+)=(.*)$")
		if key then
			assert(set[key], `unknown setting {key}`)
			set[key] = value
		elseif args[i] == "film" then
			film = true
		end
	end
	local Rigs, Robes, Sound = sim:need(CLIENT .. "Controllers/Rigs"), sim:need(CLIENT .. "Controllers/Robes"), sim:need(CLIENT .. "Controllers/Sound")
	local Content, Kit = sim:need("ReplicatedStorage/Shared/Content"), sim:need("ReplicatedStorage/Shared/Kit")
	local Config = sim:need("ReplicatedStorage/Shared/Config")
	local rank, fps = tonumber(set.rank), tonumber(set.fps)
	scene.shadow, scene.fps = 40, fps
	if set.place ~= "none" then
		scene.world = serde.decode("json", fs.readFile(`out/world/{set.place}.json`))
		scene.env.floor.r = 1
		for _, one in scene.world.shapes do -- the people of the street who would stand between the camera and the walk
			if math.abs(one[9]) < 6 and one[10] > 0.4 and one[10] < 8 and math.max(one[6], one[7], one[8]) < 6 then
				one[6], one[7], one[8] = 0.001, 0.001, 0.001
			end
		end
	end
	-- the player as others see them
	local stats = sim.env.Instance.new("Folder", me)
	stats.Name = "leaderstats"
	local power, rebirths = sim.env.Instance.new("NumberValue", stats), sim.env.Instance.new("IntValue", stats)
	power.Name, power.Value, rebirths.Name, rebirths.Value = "Power", tonumber(set.power), "Rebirths", Config.Ranks[rank].rebirths
	for name, value in { Book = set.book, BookLevel = 14, Clan = set.clan, Beast = if set.beast == "none" then "" else set.beast, BeastStar = tonumber(set.star), Bond = 0, Form = "kid" } do
		me:SetAttribute(name, value)
	end
	local root, human = me.Character.HumanoidRootPart, me.Character:FindFirstChildOfClass("Humanoid")
	human.WalkSpeed, human.Health, human.Sit, human.HipHeight = 20, 100, false, 2
	-- the figure on the player
	local you = Rigs.build(sim:need("ReplicatedStorage/Shared/Kit/Standin")(Content.element[Content.book[set.book].element].main, { clan = set.clan, rank = rank, fine = 3 }), { at = CFrame.new(), detail = 3, colour = 1 })
	local palms = {}
	for _, item in you.shell.items do
		if item.bone == you.sheet.index.WristL or item.bone == you.sheet.index.WristR then
			table.insert(palms, item.part)
		end
	end
	local limbs = {}
	for bone in Kit.Avatar.parts do
		table.insert(limbs, { bone = bone, index = 0, shift = CFrame.new(), part = setmetatable({ Parent = true }, { __index = function(_, key)
			return if key == "CFrame" then you.pose.world[you.sheet.index[bone]] else nil
		end }) })
	end
	Robes.measure = function()
		return limbs, Kit.Avatar.plain, ""
	end
	Robes.of = function()
		return you
	end
	Robes.blow = function(_, push)
		you.pose:blow(push)
	end
	local sounds = {}
	local now = 0
	Sound.play = function(name, o)
		if name ~= "stroll.hum" or not sounds.hum then
			sounds.hum = sounds.hum or name == "stroll.hum"
			table.insert(sounds, { t = round(now), name = name, volume = o and o.volume or 1 })
		end
		return true
	end
	Sound.level, Sound.slow = function() end, function() end
	local Pose, Stroll = sim:need(CLIENT .. "Controllers/Pose"), sim:need(CLIENT .. "Controllers/Stroll")
	Pose.start()
	Stroll.start()
	local at, clip = CFrame.new(tonumber(set.x), 3, tonumber(set.from)), "walk"
	local TO, CUT = tonumber(set.to), tonumber(set.cut)
	local START, OFF = 1.1, TO - 0.8 -- seconds: the hands go in, a dash pulls them out
	local function go(dt)
		now += dt
		if now >= START and now < OFF and not Stroll.on then
			Stroll.toggle()
		elseif now >= OFF and Stroll.on then
			Stroll.stop()
		end
		at *= CFrame.new(0, 0, -(if now >= OFF and now < OFF + 0.24 then 62 else human.WalkSpeed) * dt)
		root.CFrame = at
		local w = Stroll.of(me)
		you.pose.stroll = w
		for _, palm in palms do
			palm.Transparency = if w and w.up > 0.55 then 1 else 0
		end
		you:move(at * CFrame.new(0, -3, 0))
	end
	local before = at
	sim.limbs = function() -- the head goes where the figure will have it in this frame
		local head = me.Character.Head
		head.CFrame, head.Size = you.pose.world[you.sheet.index.Head] + (at.Position - before.Position), Kit.Avatar.plain.head
		before = at
	end
	-- cuts: until when, where the camera stands (right, up, ahead) at the beginning and at the end, what it looks at, how wide
	local CUTS = {
		{ 3.9, { 2.2, 1.5, 15 }, { 1.2, 1.1, 8.2 }, { 0, 2.9, 0 }, 46 },
		{ 6.5, { -9.4, 1.5, 4.4 }, { -9.0, 1.9, 1.2 }, { 0, 2.6, -0.4 }, 42 },
		{ 9.7, { -3.4, 1.6, -11.5 }, { -1.2, 4.6, -13 }, { 0.8, 2.8, 2 }, 48 },
		{ 99, { -4.6, 1.2, 6.2 }, { 1.6, 2.2, 7.4 }, { 0, 3.1, 0 }, 44 },
	}
	local function camera()
		local from = 0
		for i, cut in CUTS do
			if if CUT > 0 then i == CUT else now <= cut[1] or i == #CUTS then
				from = if CUT > 0 then 0 else from
				local x = math.clamp((now - from) / (math.min(cut[1], TO) - from), 0, 1)
				x = x * x * (3 - 2 * x)
				local function mix(k)
					return cut[2][k] + (cut[3][k] - cut[2][k]) * x
				end
				local p = at.Position
				return look({ round(p.X + mix(1)), round(mix(2)), round(p.Z - mix(3)) }, { round(p.X + cut[4][1]), cut[4][2], round(p.Z - cut[4][3]) }, cut[5])
			end
			from = cut[1]
		end
	end
	you:play("walk")
	for i = 1, 20 do
		go(0)
		camera()
		sim:run(1 / 30, 1 / 30)
	end
	scene.size = if film then { 1280, 720 } else { 960, 540 }
	scene.columns = 2
	local times = {}
	if film then
		scene.cells = nil
		for i = 1, math.floor(fps * TO) do
			times[i] = i / fps
		end
	else
		for n in string.gmatch(set.at, "[%d%.]+") do
			table.insert(times, tonumber(n))
		end
	end
	for _, t in times do
		while now < t - 1e-6 do
			local dt = math.min(1 / fps, t - now)
			go(dt)
			camera()
			sim:run(dt, 1 / fps)
			Shots.step(dt)
		end
		local p = at.Position
		scene.focus = { round(p.X), 0, round(p.Z) }
		shoot(if film then "" else string.format("%.2f", t), camera())
	end
	sounds.hum = nil
	fs.writeFile("out/aura-sounds.json", serde.encode("json", sounds))
	print(#sounds, "sounds,", sim.errors and #sim.errors or 0, "errors")
elseif mode == "party" then
	-- four players, one of each clan, run onto the finished square in evening light, stop and cast
	--   first: lune run tools/world/look chimewick out/world/evening.json 100 0 sunset
	--   lune run tools/lune/ingame -- party <scene.json> 4,6,8,10 film | 1.2 3 5        (ranks, then seconds)
	local Rigs = sim:need(CLIENT .. "Controllers/Rigs")
	local Content = sim:need("ReplicatedStorage/Shared/Content")
	local Standin = sim:need("ReplicatedStorage/Shared/Kit/Standin")
	local ranks = string.split(args[3] or "4,6,8,10", ",")
	local film = args[#args] == "film"
	scene.world = serde.decode("json", fs.readFile("out/world/evening.json"))
	scene.shadow = 60
	scene.env.floor.r = 1
	local party = {}
	local ELEMENTS = { "fire", "water", "air", "earth" }
	for i, clan in { "lanternMoths", "saltHerons", "pennyHares", "thornOwls" } do
		local x, back = ({ -7.4, -2.5, 2.6, 7.5 })[i], ({ 2.6, 0, 0.6, 3 })[i]
		party[i] = {
			rig = Rigs.build(Standin(Content.element[ELEMENTS[i]].main, { clan = clan, rank = tonumber(ranks[i]) or 1, fine = 3 }), { at = CFrame.new(x, 0, 98 + back), detail = 3, colour = 1 }),
			x = x, back = back, late = ({ 0.16, 0, 0.07, 0.22 })[i],
		}
	end
	local function ease(t, a, b)
		local n = math.clamp((t - a) / (b - a), 0, 1)
		return n * n * (3 - 2 * n)
	end
	local running, cast = {}, {}
	local function pose(t)
		for i, one in party do
			local my = t - one.late
			local far = math.clamp(my, 0, 2.1) * 19
			one.rig:move(CFrame.new(one.x, 0, 98 + one.back - far))
			local run = my < 2.1
			if run ~= running[i] then
				running[i] = run
				one.rig:play(if run then "walk" else "idle")
			end
			if t > 6.3 + one.late and not cast[i] then
				cast[i] = true
				one.rig:play("cast")
				one.rig.pose:blow(roblox.Vector3.new(0, 7, 26))
			end
		end
	end
	local function camera(t)
		local z = 98 - math.clamp(t - 0.1, 0, 2.1) * 19 + 1.4
		local turn = math.rad(12 + 178 * ease(t, 2.5, 6.1))
		local over = math.sin(math.clamp((t - 2.5) / 3.6, 0, 1) * math.pi) -- wide and high round the side, or the first one fills the picture
		local far = 17.5 + 5 * over - 1.5 * ease(t, 5, 6.2)
		return look({ round(math.sin(turn) * far), round(4.6 + 3.4 * over), round(z + math.cos(turn) * far) }, { 0, round(4.1 - 0.7 * over), round(z) }, 50)
	end
	scene.size = if film then { 1280, 720 } else { 960, 540 }
	scene.columns = 2
	local times = {}
	if film then
		scene.cells = nil
		for i = 1, 24 * 8 do
			times[i] = i / 24
		end
	else
		for i = 4, #args do
			table.insert(times, tonumber(args[i]))
		end
	end
	pose(0)
	sim:run(0.6, 1 / 30)
	local last = 0
	for _, t in times do
		while last < t - 1e-6 do
			local dt = math.min(1 / 24, t - last)
			last += dt
			pose(last)
			camera(last)
			sim:run(dt, 1 / 24)
		end
		scene.focus = { 0, 0, 60 }
		shoot(if film then "" else string.format("%.2f", t), camera(t))
	end
elseif mode == "change" then
	-- a devil in the real game code: the Kid flies behind its player, the fight begins, it changes, and changes back
	--   lune run tools/lune/ingame -- change <scene.json> overlord film | 1.2 3 5        (seconds)
	-- 0 runs, 1.2 stands and is looked at, 4 the change through the player's own camera, 6.6 the Adult at his side, 9 back again
	local Rigs = sim:need(CLIENT .. "Controllers/Rigs")
	local Pose = sim:need(CLIENT .. "Controllers/Pose")
	local Stage = sim:need(CLIENT .. "Controllers/Stage")
	local Fx = sim:need(CLIENT .. "Fx")
	local Content = sim:need("ReplicatedStorage/Shared/Content")
	local Standin = sim:need("ReplicatedStorage/Shared/Kit/Standin")
	local id = args[3]
	local film = args[#args] == "film"
	local watcher = process.env.OTHER == "1" -- as another player sees it
	for _, name in { "Play", "Stop" } do
		roblox.implementMethod("HapticEffect", name, function() end)
	end
	local grown = Rigs.sheet("Beasts", id, 0)
	if (grown.info.side or 1) * grown.height < 7 then -- not the finished Adult yet: show it at the size it will have
		grown.info.side = 11 / grown.height
	end
	sim:need(CLIENT .. "Controllers/Screen").start()
	Fx.start()
	Stage.start()
	scene.world = serde.decode("json", fs.readFile("out/world/evening.json"))
	scene.shadow, scene.fps = 60, 24
	local STOP = tonumber(process.env.STOP or "") or 74
	local START = STOP + 19
	local owner = me
	if watcher then
		owner = sim:join("Friend", 2)
	end
	local root = owner.Character.HumanoidRootPart
	root.CFrame = CFrame.new(0, 3, START)
	owner:SetAttribute("Beast", id)
	owner:SetAttribute("Book", process.env.BOOK or "matchbook")
	owner:SetAttribute("BookLevel", 20)
	owner:SetAttribute("Form", "kid")
	if watcher then
		me.Character.HumanoidRootPart.CFrame = CFrame.new(-14, 3, STOP + 16)
	end
	local color = Content.element[Content.beast[id].element]
	local player = Rigs.build(Standin(color.main, { clan = "lanternMoths", rank = 7, fine = 3 }), { at = CFrame.new(0, 0, START), detail = 3, colour = 1 })
	Pose.start()
	local running, stage = nil, 0
	local function act(t)
		local z = math.max(STOP, START - t * 16)
		root.CFrame = CFrame.new(0, 3, z)
		player:move(CFrame.new(0, 0, z))
		if (z > STOP) ~= running then
			running = z > STOP
			player:play(if running then "walk" else "idle")
		end
		if t >= 4 and stage == 0 then
			stage = 1
			owner:SetAttribute("Form", "adult")
		elseif t >= 9 and stage == 1 then
			stage = 2
			owner:SetAttribute("Form", "kid")
		end
		return z
	end
	local eye, look, wide = nil, nil, 60
	local function camera(t, dt, z)
		if Stage.busy() then
			eye = nil -- afterwards the camera is back at its place at once, as in the game
			return
		end
		local wantEye, wantLook = Vector3.new(0, 7, z + 12.5), Vector3.new(0, 4.4, z)
		if watcher then
			wantEye, wantLook = Vector3.new(-13, 6.5, STOP + 17), Vector3.new(3, 5, STOP)
		elseif t > 1.7 and t < 4 then -- a look at the Kid, which turns round to whoever looks at it
			wantEye, wantLook = Vector3.new(2.6 - 0.7 * (t - 1.7), 4.4, z + 10.2), Vector3.new(1.7, 3.6, z + 3)
		elseif t > 6.6 then
			wantEye, wantLook = Vector3.new(-3, 7.4, z + 17), Vector3.new(3.4, 5, z - 2)
		end
		local k = if eye then 1 - math.exp(-dt * 3.2) else 1
		eye, look = if k == 1 then wantEye else eye:Lerp(wantEye, k), if k == 1 then wantLook else look:Lerp(wantLook, k)
		sim.camera.CFrame, sim.camera.FieldOfView = CFrame.lookAt(eye, look), wide
	end
	local function see(label)
		local cf = sim.camera.CFrame
		local at, ahead = cf.Position, cf.Position + cf.LookVector * 10
		local flatRight = cf.LookVector:Cross(Vector3.new(0, 1, 0)).Unit
		scene.focus = { 0, 0, STOP }
		shoot(label, {
			p = { round(at.X), round(at.Y), round(at.Z) }, l = { round(ahead.X), round(ahead.Y), round(ahead.Z) }, f = round(sim.camera.FieldOfView),
			roll = round(math.deg(math.atan2(cf.RightVector.Y, cf.RightVector:Dot(flatRight)))),
		})
		local f = scene.frames[#scene.frames]
		local gui = me.PlayerGui:FindFirstChild("Cutscene")
		if gui and gui.Enabled then
			local flash, words = nil, {}
			for _, label2 in gui:GetChildren() do
				if label2.ClassName == "Frame" then
					flash = label2
				elseif label2.ClassName == "TextLabel" then
					table.insert(words, label2)
				end
			end
			local title, under = words[1], words[2]
			f.hud = {
				flash = round(1 - flash.BackgroundTransparency), flashColor = "#" .. flash.BackgroundColor3:ToHex(), bars = 1,
				name = title.Text, write = round((title:FindFirstChildOfClass("UIGradient").Offset.X + 0.6) / 1.2), nameAlpha = round(1 - title.TextTransparency),
				sub = under.Text, color = "#" .. under.TextColor3:ToHex(),
			}
		end
		pictureOf(f)
	end
	scene.size = if film then { 1280, 720 } else { 960, 540 }
	scene.columns = 2
	if film then
		scene.cells = nil
	end
	local stills, want, dt = {}, 1, 1 / 24
	for i = 4, #args do
		table.insert(stills, tonumber(args[i]))
	end
	act(0)
	camera(0, 1, START)
	sim:run(0.7, dt)
	local last = if film then 11.2 else stills[#stills]
	for i = 0, math.floor(last / dt + 0.5) do
		local t = i * dt
		camera(t, dt, act(t))
		sim:run(dt, dt)
		Shots.step(dt)
		if film then
			see("")
		elseif stills[want] and t >= stills[want] - 1e-6 then
			see(string.format("%.2f", t))
			want += 1
		end
	end
elseif mode == "many" then
	-- how long one frame takes with a full fight on screen
	local Rigs = sim:need(CLIENT .. "Controllers/Rigs")
	local rigs = {}
	for i = 1, 24 do
		rigs[i] = Rigs.spawn("Knights", "ringer", { at = CFrame.new(i * 5 - 60, 0, -20), detail = 2, colour = 0 })
	end
	look({ 0, 20, 40 }, { 0, 2, -20 }, 60)
	local clock = os.clock()
	sim:run(2, 1 / 30)
	print(string.format("24 knights: %.2f ms a frame on this machine", (os.clock() - clock) / 60 * 1000))
end
for _, e in sim.errors do
	print("problem:", e)
end
fs.writeFile(output, serde.encode("json", scene))
