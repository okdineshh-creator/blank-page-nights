--!nocheck
-- Shows what the game itself builds, part by part, not what the previewer draws from the sheets. Runs the real
-- client controllers on the test machine and turns every part, drawing and light into a scene for the viewer.
--   lune run tools/lune/ingame -- models <scene.json> knights/ringer beasts/puddle ...
--   lune run tools/lune/ingame -- fx <scene.json> water.skill1 !dob.attack1      (! = done by an enemy, with floor warning)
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

local function round(n)
	return math.floor(n * 1000 + 0.5) / 1000
end
local function frame(cf)
	local out = {}
	for _, n in { cf:GetComponents() } do
		table.insert(out, round(n))
	end
	return out
end
local UP = CFrame.Angles(0, 0, math.rad(-90)) -- the viewer's cylinders stand up, Roblox's lie along x
local STAND = CFrame.Angles(math.rad(-90), 0, 0)
local NEON, FIELD = roblox.Enum.Material.Neon, roblox.Enum.Material.ForceField

-- every visible thing in the world as viewer shapes
local function capture()
	local list = {}
	local lit = {}
	local glow = {} -- model -> its Highlight
	for _, h in sim.game:GetService("Workspace"):GetDescendants() do
		if h.ClassName == "Highlight" and h.Enabled then
			glow[h.Adornee or h.Parent] = h
		end
	end
	for _, p in sim.game:GetService("Workspace"):GetDescendants() do
		local class = p.ClassName
		if class == "Part" and p.Transparency < 0.99 and p.CFrame.Position.Y < 5000 and p.Parent.Name ~= "Tester" then
			local size, cf, k = p.Size, p.CFrame, "box"
			local mesh = p:FindFirstChildOfClass("SpecialMesh")
			if mesh or p.Shape == roblox.Enum.PartType.Ball then
				k = "ball"
			elseif p.Shape == roblox.Enum.PartType.Cylinder then
				k, size, cf = "cyl", Vector3.new(size.Y, size.X, size.Z), cf * UP
			elseif p.Shape == roblox.Enum.PartType.Wedge then
				k = "wedge"
			end
			local mat = if p.Material == NEON then "neon" elseif p.Material == FIELD then "field" elseif p.Reflectance > 0.1 then "metal" else "smooth"
			local h = glow[p.Parent]
			local color = if h and h.FillTransparency < 0.98 then p.Color:Lerp(h.FillColor, 1 - h.FillTransparency) else p.Color
			table.insert(list, {
				k = k, p = frame(cf), s = { round(size.X), round(size.Y), round(size.Z) }, c = "#" .. color:ToHex(), a = round(1 - p.Transparency), m = mat,
				o = if h and h.OutlineTransparency < 0.9 then 1 else nil,
			})
		elseif class == "CylinderHandleAdornment" and p.Visible and p.Transparency < 0.99 then
			-- lies across its own z; a partial one is a guess until Studio shows it
			table.insert(list, { k = "ring", p = frame(p.CFrame * STAND * CFrame.Angles(0, math.rad(-(90 + p.Angle / 2)), 0)), r = round(p.Radius), i = round(p.InnerRadius / math.max(p.Radius, 0.001)), c = "#" .. p.Color3:ToHex(), a = round(1 - p.Transparency), arc = math.floor(p.Angle) })
		elseif class == "ConeHandleAdornment" and p.Visible and p.Transparency < 0.99 then
			table.insert(list, { k = "cone", p = frame(p.CFrame * STAND), s = { round(p.Radius), round(p.Height), round(p.Radius) }, c = "#" .. p.Color3:ToHex(), a = round(1 - p.Transparency), m = "flat" })
		elseif class == "PointLight" and p.Enabled and p.Parent.ClassName == "Attachment" then
			local at = p.Parent.WorldPosition
			table.insert(lit, { k = "light", p = { round(at.X), round(at.Y), round(at.Z) }, c = "#" .. p.Color:ToHex(), r = p.Range, power = p.Brightness })
		end
	end
	for _, one in lit do
		table.insert(list, one)
	end
	return list
end

local scene = {
	size = { 640, 520 }, shapes = {}, frames = {}, cells = {}, columns = 4, fps = 24, outline = true,
	env = {
		sky = { "#2a2547", "#7d6f9e", "#5b5075" }, ambient = "#e6e2ff", ground = "#a08fa8", ambientPower = 1.5,
		sun = "#fff0d8", sunPower = 2.3, sunDir = { 0.5, 0.85, -0.7 }, floor = { r = 60, color = "#8f83a8" }, shadow = 30, bloom = 0.42,
	},
}
local function look(p, l, f)
	sim.camera.CFrame = CFrame.lookAt(Vector3.new(table.unpack(p)), Vector3.new(table.unpack(l)))
	return { p = p, l = l, f = f }
end
local function shoot(label, cam)
	table.insert(scene.frames, { m = {}, hide = {}, col = {}, fx = capture(), cam = cam })
	if scene.cells then
		table.insert(scene.cells, { frame = #scene.frames - 1, cam = cam, label = label })
	end
end

local function hexOf(c)
	return "#" .. c:ToHex()
end
-- colour corrections that are on, and the frames, rays and numbers of the game's screen effects
local function pictureOf(f)
	local grades = {}
	for _, e in sim.game:GetService("Lighting"):GetChildren() do
		if e.ClassName == "ColorCorrectionEffect" and e.Enabled and string.sub(e.Name, 1, 5) ~= "World" then
			table.insert(grades, { b = round(e.Brightness), c = round(e.Contrast), s = round(e.Saturation), t = hexOf(e.TintColor) })
		end
	end
	f.grades = grades
	local view = sim.camera.ViewportSize
	local W, H = view.X, view.Y
	local hud = f.hud or {}
	hud.plates, hud.numbers = {}, {}
	for _, gui in me.PlayerGui:GetChildren() do
		if gui.ClassName == "ScreenGui" and gui.Enabled and gui.Name ~= "Cutscene" then
			for _, it in gui:GetChildren() do
				if it.ClassName == "Frame" and it.Visible then
					local p, s, a = it.Position, it.Size, it.AnchorPoint
					local w, h = s.X.Scale * W + s.X.Offset, s.Y.Scale * H + s.Y.Offset
					local x, y = p.X.Scale * W + p.X.Offset - a.X * w, p.Y.Scale * H + p.Y.Offset - a.Y * h
					if it.BackgroundTransparency < 0.98 and it:FindFirstChildOfClass("UIListLayout") == nil then
						local g = it:FindFirstChildOfClass("UIGradient")
						table.insert(hud.plates, {
							x = round(x / W), y = round(y / H), w = round(w / W), h = round(h / H), c = hexOf(it.BackgroundColor3), a = round(1 - it.BackgroundTransparency), r = round(math.rad(it.Rotation)),
							g = if g then { round(1 - g.Transparency.Keypoints[1].Value), round(1 - g.Transparency.Keypoints[#g.Transparency.Keypoints].Value) } else nil,
						})
					end
					local scale = it:FindFirstChildOfClass("UIScale")
					for _, label in it:GetChildren() do
						if label.ClassName == "TextLabel" and label.Text ~= "" and label.TextTransparency < 0.95 and scale then
							table.insert(hud.numbers, {
								t = label.Text, x = round((x + w / 2 + label.Position.X.Offset * scale.Scale) / W), y = round((y + h / 2 + label.Position.Y.Offset * scale.Scale) / H),
								size = round(label.TextSize * scale.Scale / H), c = hexOf(label.TextColor3), a = round(1 - label.TextTransparency), r = round(math.rad(it.Rotation)), line = label:FindFirstChildOfClass("UIStroke") ~= nil,
							})
						end
					end
				end
			end
		end
	end
	f.hud = hud
end

if mode == "models" then
	local Rigs = sim:need(CLIENT .. "Controllers/Rigs")
	local KIND = { knights = "Knights", bosses = "Bosses", beasts = "Beasts", books = "Grimoires", grimoires = "Grimoires" }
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
	for i = 3, #args do
		local enemy = string.sub(args[i], 1, 1) == "!"
		local id = string.gsub(args[i], "^!", "")
		local group = string.split(id, ".")[1]
		local attack = Content.attack[id]
		assert(attack, `no attack called {id}`)
		local thing = Content.beast[group] or Content.boss[group] or Content.knight[group]
		local element = if thing then thing.element or Content.area[thing.area].element else group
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
			seed = 3, power = 1, mine = not enemy, enemy = enemy, low = false, calm = false, socket = socket, bone = socket, target = function()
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
		for _, t in { hit * 0.25, hit * 0.7, hit * 0.96, hit + 0.12, hit + 0.35, hit + 0.8, hit + 1.4, hit + 2 } do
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
	local color = Content.element[element]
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
	local hit = if beast then 2.8 else 1.15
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
		assert(Stage.ultimate(c, { beast = group, rig = pet, bookRig = book, hold = if beast then 4 else 1.9 }), "Stage did not take it")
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
	end
	scene.size = if film then { 1280, 720 } else { 640, 360 }
	scene.env.floor.r = 160
	scene.fps = 24
	local length = if beast then 5.2 else 3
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
