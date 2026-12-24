-- (glued behind the first half of tools/lune/ingame.luau by tools/duel/portrait.sh)
-- Models of the game standing still in a finished area, for pictures and for looking at a new design.
--   WHO="overlord:-5:0:12:1:idle:1.2:0;beelzebub:5:0:-12"   id : right : back : turn : scale : clip : seconds : bond stage
--         an id may name its folder: Kids/overlord
--   MAN="0:4:0"   where the player stands (right : back : turn), MAN=no for nobody
--   MOOD="-0.05,0.14,-0.15,FFE3DC"   brightness, contrast, saturation and tint of the whole picture
--   CAM="0,5,-20>0,6,0>50;..."   eye > what it looks at > field of view, one picture each, in studs around the middle of the arena; the front is -z
if mode == "portrait" then
	local env = process.env
	local Kit = sim:need("ReplicatedStorage/Shared/Kit")
	local Content = sim:need("ReplicatedStorage/Shared/Content")
	local Rigs = sim:need(CLIENT .. "Controllers/Rigs")
	local Screen = sim:need(CLIENT .. "Controllers/Screen")
	Screen.low = function()
		return false
	end
	Screen.start()
	Rigs.start()
	local area = args[3]
	local ring = Content.area[area].rings[1]
	local base = CFrame.new(ring.x, 0, ring.z + (tonumber(env.BACK or "") or 0)) * CFrame.Angles(0, math.rad(tonumber(env.TURN or "") or 180), 0)
	scene.world = serde.decode("json", fs.readFile(`out/world/{env.TAG or "portrait"}.json`))
	scene.focus, scene.shadow = { round(ring.x), 0, round(ring.z) }, 60
	scene.fps = 24
	local function num(list, i, other)
		return tonumber(list[i] or "") or other
	end
	local long = 0
	local rigs = {}
	for _, word in string.split(env.WHO or "", ";") do
		local w = string.split(word, ":")
		if w[1] == "" then
			continue
		end
		local clip, at = if w[6] and w[6] ~= "" then w[6] else "idle", num(w, 7, 1.2)
		local kind, id = env.KIND or "Beasts", w[1]
		if string.find(id, "/") then -- "Kids/overlord"
			local both = string.split(id, "/")
			kind, id = both[1], both[2]
		end
		local rig = Rigs.spawn(kind, id, { at = base * CFrame.new(num(w, 2, 0), num(w, 9, 0), num(w, 3, 0)) * CFrame.Angles(0, math.rad(num(w, 4, 0)), 0), detail = tonumber(env.DETAIL or "") or 3, colour = 1, scale = num(w, 5, 1), tier = num(w, 8, 0), big = env.BIG == "1" })
		print(w[1], "height", round(rig.height), "parts", #rig.shell.items)
		table.insert(rigs, { rig = rig, clip = clip, at = at })
		long = math.max(long, at)
	end
	if env.MAN ~= "no" then
		local w = string.split(env.MAN or "0:4:0", ":")
		local made = sim:need("ReplicatedStorage/Shared/Kit/Standin")(Content.element.fire.main, { clan = env.CLAN or "lanternMoths", rank = 3 })
		local man = Rigs.build(made, { at = base * CFrame.new(num(w, 1, 0), 0, num(w, 2, 0)) * CFrame.Angles(0, math.rad(num(w, 3, 0)), 0), detail = 3, colour = 1 })
		pcall(function()
			local robe = sim:need("ReplicatedStorage/Shared/Looks/Robes/robe")
			local _ = robe
		end)
		local _ = man
	end
	if env.MOOD then -- brightness, contrast, saturation, tint: "-0.05,0.14,-0.15,FFE3DC"
		local m = string.split(env.MOOD, ",")
		local e = sim.env.Instance.new("ColorCorrectionEffect")
		e.Name, e.Enabled = "Mood", true
		e.Brightness, e.Contrast, e.Saturation, e.TintColor = num(m, 1, 0), num(m, 2, 0), num(m, 3, 0), sim.env.Color3.fromHex(m[4] or "FFFFFF")
		e.Parent = sim.game:GetService("Lighting")
	end
	-- everybody warms up, then each clip starts so that it is at its second when the picture is taken
	local dt = 1 / 24
	local film = env.FILM ~= nil
	local lead = 1.2
	local total = lead + long
	if film then
		total = lead + tonumber(env.FILM)
	end
	local cams = {}
	for _, word in string.split(env.CAM or "0,5,-20>0,5,0>50", ";") do
		local w = string.split(word, ">")
		local e, l = string.split(w[1], ","), string.split(w[2], ",")
		local a = base * Vector3.new(num(e, 1, 0), num(e, 2, 0), num(e, 3, 0))
		local b = base * Vector3.new(num(l, 1, 0), num(l, 2, 0), num(l, 3, 0))
		table.insert(cams, { p = { round(a.X), round(a.Y), round(a.Z) }, l = { round(b.X), round(b.Y), round(b.Z) }, f = tonumber(w[3] or "") or 50 })
	end
	local size = string.split(env.SIZE or (if film then "1280x720" else "960x960"), "x")
	scene.size, scene.columns = { tonumber(size[1]), tonumber(size[2]) }, tonumber(env.COLUMNS or "") or math.min(#cams, 3)
	if film then
		scene.cells = nil
	end
	sim.camera.CFrame = CFrame.lookAt(Vector3.new(table.unpack(cams[1].p)), Vector3.new(table.unpack(cams[1].l)))
	local steps = math.floor(total / dt + 0.5)
	for i = 1, steps do
		local t = i * dt
		for _, r in rigs do
			local starts = if film then lead else total - r.at
			if r.clip == "idle" and not r.going and t >= total - 0.8 and not film then
				r.going = true
				r.rig.pose:play("idle", { base = true, fade = 0, from = math.max(0, r.at - 0.8) })
			elseif not r.going and t >= starts and r.clip ~= "idle" then
				r.going = true
				r.rig:play(r.clip)
			end
		end
		sim:run(dt, dt)
		Shots.step(dt)
		if film and t >= lead then
			local c = cams[1]
			if cams[2] then -- glides from the first camera to the second
				local x = Kit.Ease.smooth(math.clamp((t - lead) / tonumber(env.FILM), 0, 1))
				local function mix(p, q)
					return { round(p[1] + (q[1] - p[1]) * x), round(p[2] + (q[2] - p[2]) * x), round(p[3] + (q[3] - p[3]) * x) }
				end
				c = { p = mix(cams[1].p, cams[2].p), l = mix(cams[1].l, cams[2].l), f = cams[1].f + (cams[2].f - cams[1].f) * x }
			end
			shoot("", c)
			scene.frames[#scene.frames].cam = c
		end
	end
	if not film then
		for _, c in cams do
			sim.camera.CFrame = CFrame.lookAt(Vector3.new(table.unpack(c.p)), Vector3.new(table.unpack(c.l)))
			shoot("", c)
		end
	end
	local Painter = sim:need(CLIENT .. "Controllers/Painter")
	print("refused pieces", Painter.missed)
end
