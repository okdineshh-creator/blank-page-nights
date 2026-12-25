--!nocheck
-- Stages one shot of the trailer with the game's own code and writes the state of the world for every picture.
--   lune run tools/lune/director -- spec.json out/name            writes name.json (head) and name.l (one line per picture)
-- The story has its own clock: "speed" says how fast it runs at each picture, so slow motion is real and not stretched.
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
local spec = serde.decode("json", fs.readFile(args[1]))
local out = args[2]
math.randomseed(spec.seed or 7)

local sim = Sim.new(spec.place or "dist/game.rbxl", { flags = { IsServer = false }, viewport = roblox.Vector2.new(1920, 1080) })
sim.camera.ViewportSize = roblox.Vector2.new(1920, 1080)
sim.env.Instance = { new = function(class, parent)
	local i = roblox.Instance.new(class)
	if i:IsA("ScreenGui") or i:IsA("GuiObject") then
		i.AbsolutePosition, i.AbsoluteSize = roblox.Vector2.new(0, 0), if i:IsA("ScreenGui") then roblox.Vector2.new(1920, 1080) else roblox.Vector2.new(100, 100)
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
	for _, name in { "Play", "Stop" } do
		pcall(roblox.implementMethod, "HapticEffect", name, function() end)
	end
end
local Shots = require("./shots")(sim, me)
local scene, round = Shots.scene, Shots.round
local Content = sim:need("ReplicatedStorage/Shared/Content")
local Rigs = sim:need(CLIENT .. "Controllers/Rigs")
local Screen = sim:need(CLIENT .. "Controllers/Screen")
local Fx = sim:need(CLIENT .. "Fx")
local Kit = sim:need("ReplicatedStorage/Shared/Kit")
local Blow = Kit.Feel
Screen.low = function()
	return false
end
Screen.start()
if spec.stage then
	sim:need(CLIENT .. "Controllers/Stage").start()
end
Rigs.start()
Fx.start()
local Stage = if spec.stage then sim:need(CLIENT .. "Controllers/Stage") else nil

local area = spec.area
local ring = if area then Content.area[area].rings[spec.ring or 1] else { x = 0, z = 0 }
local o = spec.origin or { 0, 0, 0 }
local base = CFrame.new(ring.x + o[1], o[2], ring.z + o[3]) * CFrame.Angles(0, math.rad(spec.turn or 0), 0)
local function v(list, other)
	return if list then Vector3.new(list[1], list[2], list[3]) else other
end
local function ease(x, how)
	x = math.clamp(x, 0, 1)
	if how == "in" then
		return x * x
	elseif how == "out" then
		return 1 - (1 - x) * (1 - x)
	elseif how == "smooth" then
		return x * x * (3 - 2 * x)
	end
	return x
end
-- where a thing is: fixed, or on its way along keys { time, x, y, z, turn, pitch, roll, how }
local function place(t, now)
	local at, r = v(t.at, Vector3.zero), t.rot or { 0, t.turn or 0, 0 }
	local path = t.path
	if path then
		local a, b = path[1], path[1]
		for i = 1, #path do
			if now >= path[i][1] then
				a, b = path[i], path[i + 1] or path[i]
			end
		end
		local x = if b[1] > a[1] then ease((now - a[1]) / (b[1] - a[1]), b[8]) else 0
		local function mix(i, other)
			local p, q = a[i] or other, b[i] or other
			return p + (q - p) * x
		end
		at = Vector3.new(mix(2, 0), mix(3, 0), mix(4, 0))
		r = { mix(6, 0), mix(5, t.turn or 0), mix(7, 0) }
	end
	return base * CFrame.new(at) * CFrame.Angles(0, math.rad(r[2]), 0) * CFrame.Angles(math.rad(r[1]), 0, 0) * CFrame.Angles(0, 0, math.rad(r[3]))
end

local rigs, queue = {}, {}
local function at(t, call)
	table.insert(queue, { t = t, call = call })
end
local lead = spec.lead or 1
local T0 = spec.t0 or 0 -- the story time of the first picture
for i, t in spec.things or {} do
	local function make()
		local rig
		if t.kind == "man" then
			local bond = nil
			if t.bond then
				local c = Content.element[t.element or "fire"]
				bond = { stage = t.bond, main = c.main, light = c.light, wing = t.wing or "skin" }
			end
			local made = sim:need("ReplicatedStorage/Shared/Kit/Standin")(Content.element[t.element or "fire"].main, { clan = t.clan or "lanternMoths", rank = t.rank or 6, fine = 3, bond = bond })
			rig = Rigs.build(made, { at = place(t, T0 - lead), detail = 3, colour = 1, scale = t.scale or 1 })
		elseif t.kind == "Pad" then -- the stone of a station on the training hill
			rig = Rigs.build(sim:need("ReplicatedStorage/Shared/Looks/Pad").sheet(t.id), { at = place(t, T0 - lead), detail = 2, colour = 1, scale = 1 })
		else
			rig = Rigs.spawn(t.kind, t.id, { at = place(t, T0 - lead), detail = t.detail or 3, colour = t.colour or 1, scale = t.scale or 1, tier = t.tier or 0, big = t.big == true })
		end
		if t.watch then
			rig:watch(base * v(t.watch))
		elseif t.watch == false then
			rig:watch(false)
		end
		if t.mood then
			rig:mood(t.mood)
		end
		if t.base then
			rig.pose:play(t.base, { base = true, fade = 0 })
		end
		rigs[i] = { rig = rig, t = t }
	end
	if t.from then
		at(t.from, make)
	else
		make()
	end
	if t.till then
		at(t.till, function()
			if rigs[i] then
				rigs[i].rig:Destroy()
				rigs[i] = nil
			end
		end)
	end
	for _, p in t.play or {} do -- { time, clip, options }
		at(p[1], function()
			local r = rigs[i]
			if not r then
				return
			end
			if p[3] and p[3].loop then
				r.rig.pose:play(p[2], { base = true, fade = p[3].fade or 0.1 })
			else
				r.rig:play(p[2], p[3])
			end
		end)
	end
	for _, p in t.act or {} do -- { time, what, ... }
		at(p[1], function()
			local r = rigs[i] and rigs[i].rig
			if not r then
				return
			end
			if p[2] == "launch" then
				r:flash(if p[8] then roblox.Color3.fromHex(p[8]) else nil)
				if p[9] ~= 0 then
					r:freeze(p[9] or 0.06, 1)
				end
				r:launch((base.Rotation * v(p[3])).Unit, p[4] or 6, p[5] or 0.8, p[6] or 4, p[7] or 1)
			elseif p[2] == "flash" then
				r:flash(if p[3] then roblox.Color3.fromHex(p[3]) else nil)
			elseif p[2] == "freeze" then
				r:freeze(p[3], p[4])
			elseif p[2] == "mood" then
				r:mood(p[3])
			elseif p[2] == "colour" then
				r:colour(p[3])
			elseif p[2] == "blow" then
				r.pose:blow(base.Rotation * v(p[3]))
			elseif p[2] == "watch" then
				r:watch(if p[3] then base * v(p[3]) else false)
			end
		end)
	end
end

local function start(f)
	local attack = Content.attack[f.attack or f.id]
	local shared = not attack
	if shared then
		attack = { id = f.id, range = 14 }
	end
	local group = string.split(f.id, ".")[1]
	local thing = f.element and nil or Content.beast[group] or Content.boss[group] or Content.knight[group]
	local element = f.element or (if thing then thing.element or Content.area[thing.area].element else group)
	local function owner()
		return f.owner and rigs[f.owner] and rigs[f.owner].rig
	end
	local from = base * v(f.from, Vector3.zero)
	local to = base * v(f.to, Vector3.new(0, 0, -20))
	local root = CFrame.lookAt(Vector3.new(from.X, base.Y, from.Z), Vector3.new(to.X, base.Y, to.Z))
	if f.root then
		root = base * CFrame.new(v(f.root)) * CFrame.Angles(0, math.rad(f.root[4] or 0), 0)
	end
	local function socket(name)
		local own = owner()
		return if own then own:socket(name) else CFrame.lookAt(from, to)
	end
	local function bone(name)
		local own = owner()
		return if own then own:bone(name) else CFrame.lookAt(from, to)
	end
	local hit = f.hit or attack.warn or 0.35
	local spots = nil
	if f.spots then
		spots = {}
		for k, s in f.spots do
			spots[k] = base * v(s)
		end
	end
	local hits = {}
	for k, s in f.hits or { f.to or { 0, 0, -20 } } do
		hits[k] = { t = hit, at = base * v(s), big = f.big ~= false }
	end
	local color = if f.color then { main = roblox.Color3.fromHex(f.color[1]), light = roblox.Color3.fromHex(f.color[2]), dark = roblox.Color3.fromHex(f.color[3]) } else Content.element[element] or Content.element.fire
	local c = setmetatable({
		attack = attack, color = color, root = root, to = to, hit = hit, spots = spots, hits = hits, size = f.size,
		seed = f.seed or 3, power = f.power or 1, mine = not f.enemy, enemy = f.enemy, low = false, calm = false, socket = socket, bone = bone, step = f.step, heavy = f.heavy, arena = f.arena, wide = f.wide, tall = f.tall,
		target = function()
			return to
		end,
	}, { __index = function(_, key)
		return if key == "from" then socket(nil) else nil
	end })
	local ok, why = pcall(function()
		if f.stage then -- the ultimate as the player gets it: its own world, camera and name
			local own = rigs[f.owner].rig
			local book = f.book and rigs[f.book].rig
			assert(Stage.ultimate(c, { beast = group, rig = own, bookRig = book }), "Stage did not take it")
			own:play("ultimate", { hit = hit })
		else
			Fx.play(f.id, c)
		end
	end)
	if not ok then
		print("fx", f.id, why)
	end
end
for _, f in spec.fx or {} do
	at(f.t, function()
		start(f)
	end)
end
for _, s in spec.numbers or {} do -- { time, text or number, x, y, z, big }
	at(s[1], function()
		Screen.number({}, base * Vector3.new(s[3], s[4], s[5]), s[2], { big = s[6] == true })
	end)
end
if spec.grind then -- somebody who has trained for minutes: the game's own aura, and golden shards out of the target
	local g = spec.grind
	local Painter = sim:need(CLIENT .. "Controllers/Painter")
	local Look, Shards = sim:need(CLIENT .. "Fx/Yard/Aura"), sim:need(CLIENT .. "Fx/Yard/Shards")
	local own = Painter.layer()
	local d = own:draw()
	local feet = base * v(g.at, Vector3.zero)
	local a = { step = g.step or 4, show = 1, since = 5, t = g.t or 200, hit = 0, feet = feet, torn = feet, open = 1, waves = {}, color = Content.element[g.element or "fire"], seed = 3, fine = true }
	for _, b in g.bursts or {} do -- { time, from, towards, how wild }
		at(b[1], function()
			Shards.burst(me, CFrame.lookAt(base * v(b[2]), base * v(b[3])), feet.Y - 0.3, b[4] or 5, true, true, false)
		end)
	end
	for _, b in g.beats or {} do
		at(b, function()
			table.insert(a.waves, { t = 0, hard = 1, at = feet })
			a.hit = 1
		end)
	end
	Painter.each(1, function(dt)
		a.t += dt
		a.since += dt
		a.hit *= math.exp(-dt * 5)
		for i = #a.waves, 1, -1 do
			a.waves[i].t += dt
			if a.waves[i].t > 1 then
				table.remove(a.waves, i)
			end
		end
		own:open()
		Look.draw(d, a)
		Shards.draw(d, dt, function()
			return feet + Vector3.new(0, 3, 0)
		end)
		own:close()
	end)
end
table.sort(queue, function(a, b)
	return a.t < b.t
end)

-- the camera: worked out by cams.mjs, one row per picture; the first run has none yet
local cams = nil
if fs.isFile(out .. ".cams.json") then
	cams = serde.decode("json", fs.readFile(out .. ".cams.json"))
end
local function aim(n)
	if Stage and Stage.busy() then
		return -- the game moves its own camera now
	end
	local c = cams and cams[math.clamp(n, 1, #cams)]
	if c then
		sim.camera.CFrame = CFrame.lookAt(v(c.p), v(c.l))
		sim.camera.FieldOfView = c.f or 50
	elseif spec.look then
		sim.camera.CFrame = CFrame.lookAt(base * v(spec.look.p), base * v(spec.look.l))
		sim.camera.FieldOfView = spec.look.f or 50
	end
end

local now = T0 - lead
local function tick(dt)
	local left = dt
	while left > 1e-7 do
		local step = math.min(left, 1 / 30)
		left -= step
		while queue[1] and queue[1].t <= now + 1e-6 do
			local job = table.remove(queue, 1)
			job.call()
		end
		for _, r in rigs do
			if r.t.wind then
				r.rig.pose:blow(base.Rotation * v(r.t.wind) * step)
			end
			if r.t.path then
				r.rig:move(place(r.t, now + step))
			end
		end
		sim:run(step, step)
		now += step
		Shots.step(step)
	end
end
local function speedAt(n)
	local list = spec.speed or { { 0, 1 } }
	for i = 1, #list - 1 do
		local a, b = list[i], list[i + 1]
		if n < b[1] then
			local x = math.clamp((n - a[1]) / math.max(b[1] - a[1], 1e-6), 0, 1)
			if b[3] == "hold" then
				x = 0
			end
			return a[2] + (b[2] - a[2]) * ease(x, b[3])
		end
	end
	return list[#list][2]
end

aim(1)
while now < T0 - 1e-4 do
	tick(math.min(1 / 30, T0 - now))
	aim(1)
end
local lines, tracks, times = {}, {}, {}
local games = {} -- the game's own camera while an ultimate runs
local fps = spec.fps or 30
local most = 0
local clock = os.clock()
for n = 0, spec.frames - 1 do
	if n > 0 then
		aim(n + 1)
		tick(speedAt(n) / fps)
	end
	aim(n + 1)
	times[n + 1] = round(now)
	local row = {}
	for i = 1, #(spec.things or {}) do
		local r = rigs[i]
		if r then
			local p = r.rig.at.Position
			local one = { root = { round(p.X), round(p.Y), round(p.Z) } }
			for _, name in spec.bones or { "Head", "Chest" } do
				local ok, b = pcall(function()
					return r.rig:bone(name).Position
				end)
				if ok then
					one[name] = { round(b.X), round(b.Y), round(b.Z) }
				end
			end
			row[i] = one
		else
			row[i] = false
		end
	end
	tracks[n + 1] = row
	local f = { fx = Shots.capture() }
	if spec.screen then
		Shots.pictureOf(f)
	end
	if Stage then
		local cf = sim.camera.CFrame
		local eye, ahead = cf.Position, cf.Position + cf.LookVector * 10
		local flat = cf.LookVector:Cross(Vector3.new(0, 1, 0)).Unit
		f.game = { p = { round(eye.X), round(eye.Y), round(eye.Z) }, l = { round(ahead.X), round(ahead.Y), round(ahead.Z) }, f = round(sim.camera.FieldOfView), roll = round(math.deg(math.atan2(cf.RightVector.Y, cf.RightVector:Dot(flat)))), busy = Stage.busy() }
		games[n + 1] = f.game
		local mid, reach = Stage.blot()
		if mid and reach > 0.5 then
			f.gone = { round(mid.X), round(mid.Z), round(reach) }
		end
	end
	most = math.max(most, #f.fx)
	lines[n + 1] = serde.encode("json", f)
end
for i, r in rigs do
	print(i, r.t.kind, r.t.id or "", "height", round(r.rig.height))
end
fs.writeFile(out .. ".l", table.concat(lines, "\n"))
fs.writeFile(out .. ".head.json", serde.encode("json", { count = #lines, fps = fps, base = Shots.frame(base), tracks = tracks, times = times, env = scene.env, game = if Stage then games else nil }))
local sounds = {}
for name, n in sim.played or {} do
	table.insert(sounds, `{name} x{n}`)
end
print(string.format("%s: %d pictures, at most %d pieces, %.1f s", out, #lines, most, os.clock() - clock))
print("sounds: " .. table.concat(sounds, ", "))
for _, e in sim.errors do
	print("error:", e)
end
process.exit(0)
