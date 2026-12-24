--!nocheck
-- Shows what the game itself builds, part by part, not what the previewer draws from the sheets. Runs the real
-- client controllers on the test machine and turns every part, drawing and light into a scene for the viewer.
--   lune run tools/lune/ingame -- models <scene.json> knights/ringer beasts/puddle ...
--   lune run tools/lune/ingame -- fx <scene.json> water.skill1 !dob.attack1      (! = done by an enemy, with floor warning)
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
local sim = Sim.new("dist/look.rbxl", { flags = { IsServer = false } })
local CLIENT = "StarterPlayer/StarterPlayerScripts/Client/"
local me = sim:join("Tester", 1)
sim.localPlayer = me
sim.game:GetService("Players").LocalPlayer = me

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
			table.insert(list, { k = k, p = frame(cf), s = { round(size.X), round(size.Y), round(size.Z) }, c = "#" .. p.Color:ToHex(), a = round(1 - p.Transparency), m = mat })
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
