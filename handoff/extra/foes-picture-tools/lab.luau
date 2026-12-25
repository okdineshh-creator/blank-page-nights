--!nocheck
-- attacks of bosses and knights in their own area, through the game's own code and camera
-- lune run ~/foes/lab -- scene.json W H cols "id clip attack times" ... [k=v]: dist=14 side=0 colour=0.85 low=0 calm=0 film=0 area=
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
sim.env.Instance = { new = function(class, parent)
	local i = roblox.Instance.new(class)
	if i:IsA("ScreenGui") or i:IsA("GuiObject") then
		i.AbsolutePosition, i.AbsoluteSize = roblox.Vector2.new(0, 0), if i:IsA("ScreenGui") then roblox.Vector2.new(1280, 720) else roblox.Vector2.new(100, 100)
	end
	if parent then i.Parent = parent end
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
local step = 1 / 30
local dist, side = tonumber(opt.dist or "14"), math.rad(tonumber(opt.side or "20"))
local first = Content.boss[jobs[1][1]] or Content.knight[jobs[1][1]] or {}
local area = opt.area or first.area
if not area then
	for _, a in Content.areas do
		for _, b in a.bosses or {} do if b == jobs[1][1] or b.id == jobs[1][1] then area = a.id end end
	end
end
area = area or "chimewick"
local ring = Content.area[area].rings[1]
if opt.world ~= "0" then
	local world = serde.decode("json", fs.readFile("out/world/" .. area .. ".json"))
	scene.world, scene.focus, scene.shadow = world, { round(ring.x), 0, round(ring.z) }, 60
end
if film then scene.cells, scene.fps = nil, 30 end
local packed = {}
for _, job in jobs do
	local id, clip, name, times = job[1], job[2], job[3], string.split(job[4] or "1", ",")
	local attack = Content.attack[name] or (name == "-" and { name = clip, range = 14 })
	assert(attack, "no attack called " .. name)
	local boss = Content.boss[id]
	local element = if boss then boss.element elseif Content.knight[id] then Content.area[Content.knight[id].area].element else Content.area[area].element
	-- the foe looks at the camera's side of the ring
	local base = CFrame.new(ring.x, 0, ring.z) * CFrame.Angles(0, math.pi, 0)
	local far = math.min(dist, attack.range or dist)
	local to = (base * CFrame.new(0, 0, -far)).Position
	local rig = Rigs.spawn(if boss then "Bosses" else "Knights", id, { at = base, detail = tonumber(opt.detail or (if boss then "3" else "2")), colour = tonumber(opt.colour or "0.85") })
	local me2 = Rigs.build(sim:need("ReplicatedStorage/Shared/Kit/Standin")(Content.element.water.main), { at = CFrame.lookAt(to, base.Position) * CFrame.new(tonumber(opt.aside or "0"), 0, 0), detail = 3, colour = 1 })
	local spots = nil
	local n = attack.count or 1
	if attack.shape == "rain" or attack.shape == "flood" or attack.shape == "chain" or n > 1 and attack.shape == "bolt" then
		spots = {}
		for k = 1, attack.count or 3 do
			local a = k * 2.4
			local r = if attack.shape == "flood" then 26 elseif k == 1 then 0 else 9
			spots[k] = (if attack.shape == "flood" then base.Position else to) + Vector3.new(math.cos(a) * r, 0, math.sin(a) * r)
		end
	end
	local hit = attack.warn or 0.35
	local function socket(s) return rig:socket(s) end
	local c = setmetatable({
		attack = attack, color = Content.element[element], root = base, to = to, hit = hit, spots = spots, hits = { { t = hit, at = to, big = false } },
		seed = 3, power = 1, mine = false, enemy = true, low = opt.low == "1", calm = false, socket = socket, bone = function(s) return rig.bone and rig:bone(s) or rig:socket(s) end, target = function() return to end,
	}, { __index = function(_, key) return if key == "from" then socket(nil) else nil end })
	-- the camera of the game, a little to the side
	local gaze = CFrame.lookAt(to, base.Position) * CFrame.Angles(0, side, 0)
	local eye, aim = (gaze * CFrame.new(0, 12.5, 21)).Position, (gaze * CFrame.new(0, 5.5, -7)).Position
	if opt.near then eye = eye:Lerp(aim, tonumber(opt.near)) end
	if opt.close then -- right in front of a small one, nobody in the way
		local k = tonumber(opt.close)
		eye, aim = (base * CFrame.new(-4.5 * k * tonumber(opt.flip or "1"), 4.6 * k, -9.5 * k)).Position, (base * CFrame.new(0, tonumber(opt.aimy or "1.7"), -1)).Position
		me2:Destroy()
	end
	local cam = Shots.look({ round(eye.X), round(eye.Y), round(eye.Z) }, { round(aim.X), round(aim.Y), round(aim.Z) }, tonumber(opt.fov or "70"))
	rig:play("idle", {})
	sim:run(0.5, step)
	if not (Content.swarm[id] and string.find(job[4] or "", ":")) then rig:play(clip, { hit = hit }) end
	if job[5] then c.to, c.hit = base.Position, 0 end
	if name ~= "-" and not (Content.swarm[id] and string.find(job[4] or "", ":")) then Fx.play(job[5] or attack.fx or name, c) end
	local last = 0
	for i, t in times do
		local more = not string.find(t, ":") and string.match(t, "^h([%+%-][%d%.]+)$")
		if more then times[i] = tostring(hit + tonumber(more)) end
	end
	local function clock(word)
		local more = string.match(word, "^h([%+%-][%d%.]+)$")
		return if more then hit + tonumber(more) else tonumber(word)
	end
	local first1, last1 = string.match(job[4] or "", "^([^:]+):(.+)$")
	if first1 then
		local start, stop = math.max(0, clock(first1)), clock(last1)
		local close, n = opt.close and tonumber(opt.close), tonumber(opt.n or "4")
		local count = 0
		local small = Content.swarm[id]
		local caption = if small then `{small.name}: {Content.area[area].name}` else `{(boss or Content.knight[id]).name}: {attack.name}`
		-- a small one never comes alone: two more climb out after it and jump a moment later
		local pack, due = packed, {}
		if small then
			rig:play("spawn", {})
			Fx.play(id .. ".come", setmetatable({ to = base.Position, hit = 0 }, { __index = c }))
			table.insert(due, { 0.75, function()
				rig:play("attack", { hit = hit })
				Fx.play(name, c)
			end })
			for k, off in { CFrame.new(3.4, 0, 1.6) * CFrame.Angles(0, 0.25, 0), CFrame.new(-3.6, 0, 1) * CFrame.Angles(0, -0.3, 0) } do
				table.insert(due, { 0.16 * k, function()
					local spot = base * off
					local one = Rigs.spawn("Knights", id, { at = spot, detail = 2, colour = 0.85 })
					pack[k] = one
					one:play("spawn", {})
					Fx.play(id .. ".come", setmetatable({ to = spot.Position, root = spot, hit = 0, seed = k }, { __index = c }))
				end })
				table.insert(due, { 0.75 + 0.2 * k, function()
					pack[k]:play("attack", { hit = hit })
					Fx.play(name, setmetatable({ to = (base * off * CFrame.new(0, 0, -far)).Position, root = base * off, seed = 7 + k }, { __index = c }))
				end })
			end
		end
		while last < stop - 0.001 do
			sim:run(step, step)
			last += step
			for i = #due, 1, -1 do
				if last >= due[i][1] then
					due[i][2]()
					table.remove(due, i)
				end
			end
			-- the camera drifts round and closer, and jumps with the blow
			local x, since = (last - start) / (stop - start), last - c.hit
			if x >= 0 and (film or x >= (count + 0.5) / n) then
				count += 1
				local jolt = if since > 0 and not close then 0.55 * math.exp(-7 * since) * math.sin(since * 70) else 0
				local e2, a2
				if close then
					e2, a2 = (base * CFrame.Angles(0, 0.35 - 0.7 * x, 0) * CFrame.new(-3.4 * close, (4.2 - 0.8 * x) * close, (-9.8 + 1.2 * x) * close)).Position, (base * CFrame.new(0, 1.6, -1)).Position
				else
					local g = CFrame.lookAt(to, base.Position) * CFrame.Angles(0, side + math.rad(18) * (0.5 - x), 0)
					e2, a2 = (g * CFrame.new(0, 11, 20)).Position, (g * CFrame.new(0, 5.5, -7)).Position
					e2 = e2:Lerp(a2, tonumber(opt.near or "0.12") + 0.14 * x)
				end
				e2, a2 = e2 + Vector3.new(0, jolt, 0), a2 + Vector3.new(0, jolt * 0.7, 0)
				Shots.shoot(if film then "" else string.format("%s %.2f", job[5] or name, last), Shots.look({ round(e2.X), round(e2.Y), round(e2.Z) }, { round(a2.X), round(a2.Y), round(a2.Z) }, tonumber(opt.fov or "70")))
			end
		end
	else
		for _, t in times do
			t = tonumber(t)
			sim:run(t - last, step)
			last = t
			Shots.shoot(string.format("%s %.2f", name, t), cam)
		end
	end
	sim:run(5, 1 / 20)
	if Fx.count() > 0 then print(name, Fx.count(), "effects left over") end
	for _, one in packed do one:Destroy() end
	packed = {}
	rig:Destroy()
	if not opt.close then me2:Destroy() end
	sim:run(0.1, step)
end
fs.writeFile(output, serde.encode("json", scene))
