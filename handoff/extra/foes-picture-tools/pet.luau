--!nocheck
-- a beast alone in the light of a land, drawn by the game's own code. lune run tools/lune/lab_pet -- scene.json W H cols "id clip times [turn] [go]" ... [k=v]
-- turn: degrees the camera stands round it (0 = in front of it). go: studs per second it walks
local fs = require("@lune/fs")
local process = require("@lune/process")
local serde = require("@lune/serde")
local roblox = require("@lune/roblox")
local Sim = require("./sim")
local CFrame, Vector3 = roblox.CFrame, roblox.Vector3
local args = { table.unpack(process.args) }
if args[1] == "--" then table.remove(args, 1) end
local output, W, H, cols = args[1], tonumber(args[2]), tonumber(args[3]), tonumber(args[4])
local jobs, opt = {}, {}
for i = 5, #args do
	local k, v = string.match(args[i], "^(%a+)=(%S*)$")
	if k then opt[k] = v else table.insert(jobs, string.split(args[i], " ")) end
end
local sim = Sim.new(opt.place or "dist/lab.rbxl", { flags = { IsServer = false }, viewport = roblox.Vector2.new(1280, 720) })
sim.camera.ViewportSize = roblox.Vector2.new(1280, 720)
local CLIENT = "StarterPlayer/StarterPlayerScripts/Client/"
local me = sim:join("Tester", 1)
sim.localPlayer = me
sim.game:GetService("Players").LocalPlayer = me
do
	local pads, gui = sim.game:GetService("UserInputService"), sim.game:GetService("GuiService")
	pads.TouchEnabled, pads.MouseEnabled, pads.KeyboardEnabled, pads.GamepadEnabled = false, true, true, false
	gui.TopbarInset, gui.ReducedMotionEnabled, gui.TouchControlsEnabled = roblox.Rect.new(170, 0, 1280, 58), false, false
	local Screen = sim:need(CLIENT .. "Controllers/Screen")
	Screen.low = function() return opt.low == "1" end
end
local Shots = require("./shots")(sim, me)
local scene, round = Shots.scene, Shots.round
local Content = sim:need("ReplicatedStorage/Shared/Content")
local Rigs = sim:need(CLIENT .. "Controllers/Rigs")
local Fx = sim:need(CLIENT .. "Fx")
Fx.start()
scene.size, scene.columns = { W, H }, cols
local film = opt.film == "1"
if film then scene.cells, scene.fps = nil, tonumber(opt.fps or "30") end
local step = 1 / tonumber(opt.fps or "30")
local area = opt.area or "chimewick"
local ring = Content.area[area].rings[1]
if opt.world ~= "0" then
	scene.world, scene.focus, scene.shadow = serde.decode("json", fs.readFile("out/world/" .. area .. ".json")), { round(ring.x), 0, round(ring.z) }, 40
end
require("./lab_rows")(Content)
if opt.fight == "1" then
	-- "id basic|special times": the way a fight shows it. The player stands in front, the beast beside, three knights as the enemy
	for _, job in jobs do
		local id, which, times = job[1], job[2], job[3]
		local attack = Content.attack[id .. "." .. which]
		local base = CFrame.new(ring.x, 0, ring.z + 13)
		local place = base * CFrame.new(5, 0, 1.5)
		local to = (base * CFrame.new(0, 0, -math.min(attack.range or 17, 17))).Position
		local player = Rigs.build(sim:need("ReplicatedStorage/Shared/Kit/Standin")(Content.element[Content.beast[id].element].main), { at = base, detail = 3, colour = 1 })
		local pet = Rigs.spawn("Beasts", id, { at = place, detail = 3, scale = 0.72, colour = 1 })
		local foes = {}
		for k, off in { Vector3.new(0, 0, 0), Vector3.new(4.5, 0, -3), Vector3.new(-5, 0, -2) } do
			foes[k] = Rigs.spawn("Knights", "ringer", { at = CFrame.lookAt(to + off, base.Position), detail = 2, colour = 0.3 })
		end
		pet:play("idle", {})
		sim:run(0.6, step)
		local hit = attack.warn or 0.38
		local hits, spots = {}, {}
		for k = 1, attack.count or 1 do
			local a = k * 2.4
			local at = to + (if attack.shape == "rain" then Vector3.new(math.cos(a), 0, math.sin(a)) * (1.6 * math.sqrt(k)) * 1.4 else Vector3.zero)
			spots[k] = at
			hits[k] = { t = hit + (k - 1) * (attack.gap or 0), at = at, big = k == (attack.count or 1) }
		end
		local c = setmetatable({
			attack = attack, color = Content.element[Content.beast[id].element], root = place, home = place, start = place, to = to, hit = hit, hits = hits, spots = spots, seed = tonumber(opt.seed or "3"), power = 1,
			mine = true, low = opt.low == "1", calm = false, arena = 48, socket = function(n) return pet:socket(n or "Mouth") end, bone = function(n) return pet:bone(n) end, target = function() return to end,
		}, { __index = function(t, key) return if key == "from" then t.socket(nil) else nil end })
		pet:play(if which == "basic" then "attack" elseif which == "special" then "special" else "attack", { hit = hit })
		Fx.play(attack.id, c)
		local first, stop = string.match(times, "^([^:]+):(.+)$")
		local list = {}
		if first then
			for k = 0, math.floor((tonumber(stop) - tonumber(first)) / step) do table.insert(list, tonumber(first) + k * step) end
		else
			for _, t in string.split(times, ",") do table.insert(list, tonumber(t)) end
		end
		local gaze = CFrame.lookAt(base.Position, to) * CFrame.Angles(0, math.rad(tonumber(opt.side or "22")), 0)
		local eye, aim2 = (gaze * CFrame.new(0, 8.5, 11)).Position, to:Lerp(base.Position, 0.3) + Vector3.new(0, 2.6, 0)
		eye = eye:Lerp(aim2, tonumber(opt.near or "0"))
		local cam = Shots.look({ round(eye.X), round(eye.Y), round(eye.Z) }, { round(aim2.X), round(aim2.Y), round(aim2.Z) }, tonumber(opt.fov or "62"))
		local t, struck = 0, 0
		for _, want in list do
			while t < want - 0.001 do
				local at = Fx.move(attack.id, t, c)
				pet:move(at or place)
				sim:run(step, step)
				t += step
				for k = struck + 1, #hits do
					if t >= hits[k].t then
						struck = k
						for _, foe in foes do
							if foe:has("hurt") then foe:play("hurt", {}) end
							foe:flash(roblox.Color3.fromHex("FFFFFF"))
						end
					end
				end
			end
			Shots.shoot(if film then "" else string.format("%s %.2f", attack.name, want), cam)
		end
		for _ = 1, 90 do sim:run(step, step) end
		if Fx.count() > 0 then print(attack.id, Fx.count(), "effects left over") end
		player:Destroy() pet:Destroy()
		for _, foe in foes do foe:Destroy() end
		sim:run(0.1, step)
	end
	fs.writeFile(output, serde.encode("json", scene))
	return
end
local dist, high, aim = tonumber(opt.dist or "9"), tonumber(opt.high or "2.6"), tonumber(opt.aim or "2.2")
local size = tonumber(opt.size or "1")
for _, job in jobs do
	local id, clip, times, turn, go = job[1], job[2], job[3], tonumber(job[4] or "35"), tonumber(job[5] or "0")
	local base = CFrame.new(ring.x, tonumber(opt.up or "0"), ring.z) * CFrame.Angles(0, math.pi, 0)
	local rig = Rigs.spawn("Beasts", id, { at = base, detail = tonumber(opt.detail or "3"), scale = size, colour = 1 })
	rig:play("idle", {})
	local last = 0
	local function camera()
		local at = (rig.at or base).Position
		local look = CFrame.new(at) * base.Rotation * CFrame.Angles(0, math.rad(turn), 0)
		local eye, to = (look * CFrame.new(0, high, -dist)).Position, at + Vector3.new(0, aim, 0)
		return Shots.look({ round(eye.X), round(eye.Y), round(eye.Z) }, { round(to.X), round(to.Y), round(to.Z) }, tonumber(opt.fov or "50"))
	end
	local function move(for_)
		local n = math.max(1, math.floor(for_ / step + 0.5))
		for _ = 1, n do
			if go ~= 0 then
				rig:move(rig.at * CFrame.new(0, 0, -go * step))
			end
			sim:run(step, step)
		end
	end
	move(0.7)
	rig:play(clip, {})
	local a, b = string.match(times, "^([^:]+):(.+)$")
	if a then
		local from, to = tonumber(a), tonumber(b)
		if from > 0 then move(from) end
		for _ = 1, math.floor((to - from) / step + 0.5) do
			move(step)
			Shots.shoot("", camera())
		end
	else
		for _, t in string.split(times, ",") do
			t = tonumber(t)
			if t > last then move(t - last) end
			last = t
			Shots.shoot(string.format("%s %.2f", clip, t), camera())
		end
	end
	rig:Destroy()
	sim:run(0.1, step)
end
fs.writeFile(output, serde.encode("json", scene))
