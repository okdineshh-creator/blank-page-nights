-- one posed picture out of a list of models, clips and effects (SPEC = a json file)
do
	local env = process.env
	local spec = serde.decode("json", fs.readFile(env.SPEC))
	math.randomseed(spec.seed or 7) -- creatures look around by chance: the same number gives the same pose again
	local Kit = sim:need("ReplicatedStorage/Shared/Kit")
	local Content = sim:need("ReplicatedStorage/Shared/Content")
	local Rigs = sim:need(CLIENT .. "Controllers/Rigs")
	local Screen = sim:need(CLIENT .. "Controllers/Screen")
	local Fx = sim:need(CLIENT .. "Fx")
	Screen.low = function()
		return false
	end
	Screen.start()
	Rigs.start()
	Fx.start()
	local Color3 = sim.env.Color3
	local area = spec.area
	local ring = if area then Content.area[area].rings[1] else { x = 0, z = 0 }
	local o = spec.origin or { 0, 0, 0 }
	local base = CFrame.new(ring.x + o[1], o[2], ring.z + o[3]) * CFrame.Angles(0, math.rad(spec.turn or 0), 0)
	local function v(list, other)
		return if list then Vector3.new(list[1], list[2], list[3]) else other
	end
	local function place(t)
		local at = v(t.at, Vector3.zero)
		local r = t.rot or { 0, t.turn or 0, 0 }
		return base * CFrame.new(at) * CFrame.Angles(0, math.rad(r[2]), 0) * CFrame.Angles(math.rad(r[1]), 0, 0) * CFrame.Angles(0, 0, math.rad(r[3]))
	end
	local lead = spec.lead or 1.5
	local long = 0
	local rigs = {}
	local function eyeOf(cam)
		return CFrame.lookAt(base * v(cam.p), base * v(cam.l))
	end
	sim.camera.CFrame = eyeOf(spec.cam)
	sim.camera.FieldOfView = spec.cam.f or 50
	for i, t in spec.things or {} do
		local rig
		if t.kind == "man" then
			local made = sim:need("ReplicatedStorage/Shared/Kit/Standin")(Content.element[t.element or "fire"].main, { clan = t.clan or "lanternMoths", rank = t.rank or 6, fine = 3 })
			rig = Rigs.build(made, { at = place(t), detail = 3, colour = 1, scale = t.scale or 1 })
		else
			rig = Rigs.spawn(t.kind, t.id, { at = place(t), detail = 3, colour = t.colour or 1, scale = t.scale or 1, tier = t.tier or 0, big = t.big == true })
		end
		if t.watch then
			rig:watch(base * v(t.watch))
		elseif t.watch == false then
			rig:watch(false)
		end
		print(i, t.kind, t.id or "", "height", round(rig.height), "parts", #rig.shell.items)
		table.insert(rigs, { rig = rig, t = t })
		long = math.max(long, t.time or 0)
	end
	for _, f in spec.fx or {} do
		long = math.max(long, f.time)
	end
	local total = lead + long
	local dt = 1 / 30
	local function start(f)
		local attack = Content.attack[f.attack or f.id]
		assert(attack, "no attack " .. (f.attack or f.id))
		local thing = f.element and nil or Content.beast[string.split(f.id, ".")[1]] or Content.boss[string.split(f.id, ".")[1]] or Content.knight[string.split(f.id, ".")[1]]
		local element = f.element or (if thing then thing.element or Content.area[thing.area].element else string.split(f.id, ".")[1])
		local owner = f.owner and rigs[f.owner].rig
		local from = base * v(f.from, Vector3.zero)
		local to = base * v(f.to, Vector3.new(0, 0, -20))
		local root = CFrame.lookAt(Vector3.new(from.X, 0, from.Z), Vector3.new(to.X, 0, to.Z))
		local function socket(name)
			return if owner then owner:socket(name) else CFrame.lookAt(from, to)
		end
		local function bone(name)
			return if owner then owner:bone(name) else CFrame.lookAt(from, to)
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
		for k, s in f.hits or { f.to } do
			hits[k] = { t = hit, at = base * v(s), big = true }
		end
		local c = setmetatable({
			attack = attack, color = Content.element[element], root = root, to = to, hit = hit, spots = spots, hits = hits,
			seed = f.seed or 3, power = f.power or 1, mine = not f.enemy, enemy = f.enemy, low = false, calm = false, socket = socket, bone = bone, step = f.step, heavy = f.heavy, arena = f.arena,
			target = function()
				return to
			end,
		}, { __index = function(_, key)
			return if key == "from" then socket(nil) else nil
		end })
		local ok, why = pcall(function()
			Fx.play(f.id, c)
		end)
		if not ok then
			print("fx", f.id, why)
		end
	end
	local steps = math.floor(total / dt + 0.5)
	for i = 1, steps do
		local now = (i - 1) * dt
		for _, r in rigs do
			local t = r.t
			if not r.going and now >= total - (t.time or 0) - 1e-6 then
				r.going = true
				if t.clip and t.clip ~= "idle" then
					if t.loop then
						r.rig.pose:play(t.clip, { base = true, fade = 0 })
					else
						r.rig:play(t.clip, if t.hit then { hit = t.hit } else nil)
					end
				end
				if t.mood then
					r.rig:mood(t.mood)
				end
			end
			if t.wind then
				r.rig.pose:blow(base.Rotation * v(t.wind) * dt)
			end
			if t.travel then -- it runs through the picture and is at its place at the end
				local way = base.Rotation * CFrame.Angles(0, math.rad(t.turn or 0), 0) * Vector3.new(0, 0, -t.travel)
				r.rig:move(place(t) + way * (now - total))
			end
		end
		for _, f in spec.fx or {} do
			if not f.going and now >= total - f.time - 1e-6 then
				f.going = true
				start(f)
			end
		end
		sim:run(dt, dt)
		sim.camera.CFrame = eyeOf(spec.cam)
		Shots.step(dt)
	end
	local cam = spec.cam
	if cam.on then -- the camera is placed around one bone of a model
		local at = base:PointToObjectSpace(rigs[cam.on.thing or 1].rig:bone(cam.on.bone or "Head").Position)
		local off, from = cam.on.off or { 0, 0, 0 }, cam.on.from
		cam.l = { at.X + off[1], at.Y + off[2], at.Z + off[3] }
		cam.p = { at.X + from[1], at.Y + from[2], at.Z + from[3] }
	end
	for i, r in rigs do
		local ok, b = pcall(function()
			return base:PointToObjectSpace(r.rig:bone("Head").Position)
		end)
		if ok then
			print("head", i, round(b.X), round(b.Y), round(b.Z))
		end
	end
	local e, l = base * v(cam.p), base * v(cam.l)
	local shot = { p = { round(e.X), round(e.Y), round(e.Z) }, l = { round(l.X), round(l.Y), round(l.Z) }, f = cam.f or 50, roll = cam.roll or 0 }
	-- each model keeps its number, so the renderer can treat them one by one
	local tag = {}
	for i, r in rigs do
		tag[r.rig.shell.model] = i
	end
	scene.things = {}
	for i, r in rigs do
		local bones = {}
		for _, name in { "Head", "Jaw", "Neck", "Chest", "Waist", "WristL", "WristR", "ForeL", "ForeR", "ElbowL", "ElbowR", "ShoulderL", "ShoulderR", "HandL", "HandR", "ArmL", "ArmR", "Body", "Book", "Cover", "CoverL", "CoverR", "Root" } do
			local fine, at = pcall(function()
				return r.rig:bone(name)
			end)
			if fine and at then
				bones[name] = frame(at)
			end
		end
		scene.things[i] = { height = round(r.rig.height), at = frame(r.rig.at), kind = r.t.kind, id = r.t.id, scale = r.t.scale or 1, bones = bones }
	end
	scene.base = frame(base)
	scene.size = spec.size or { 1920, 1080 }
	scene.cells = nil
	shoot("", shot)
	pictureOf(scene.frames[1])
	print("pieces", #scene.frames[1].fx)
end
fs.writeFile(output, serde.encode("json", scene))
print(output)
for _, e in sim.errors do
	print("error:", e)
end
process.exit(0)
