-- (glued behind the first half of tools/lune/ingame.luau by tools/duel/duel.sh)
-- A whole fight with one beast, run by the game's own client code: the beast follows its player, circles, bites, uses its
-- special and its ultimate through the real Stage and camera, in a finished area.
--   duel <scene.json> <beast> <area> <timeline> [still seconds ...]
-- timeline: show:1.8,fight:1.4,basic,fight:0.6,special,fight:1,ultimate,rest:2
if mode == "duel" then
	local id, area, plan = args[3], args[4], args[5]
	local Content = sim:need("ReplicatedStorage/Shared/Content")
	local Kit = sim:need("ReplicatedStorage/Shared/Kit")
	local Rigs = sim:need(CLIENT .. "Controllers/Rigs")
	local Stage = sim:need(CLIENT .. "Controllers/Stage")
	local Pose = sim:need(CLIENT .. "Controllers/Pose")
	local Screen = sim:need(CLIENT .. "Controllers/Screen")
	local Fx = sim:need(CLIENT .. "Fx")
	local E, Feel = Kit.Ease, Kit.Feel
	local Sound = sim:need(CLIENT .. "Controllers/Sound")
	local heard, clockNow = {}, 0
	local play = Sound.play
	Sound.play = function(name, o, ...)
		if type(name) == "string" and not (heard[#heard] and heard[#heard].name == name and clockNow - heard[#heard].at < 0.03) then
			table.insert(heard, { at = clockNow, name = name })
		end
		return if play then play(name, o, ...) else nil
	end
	Screen.low = function() -- this tool is slow, the game is not
		return false
	end
	Screen.start()
	Fx.start()
	Stage.start()
	local beast = Content.beast[id]
	local color = Content.magic(beast)
	local ring = Content.area[area].rings[1]
	local base = CFrame.new(ring.x, 0, ring.z + 17)
	scene.world = serde.decode("json", fs.readFile(`out/world/{process.env.TAG or id}.json`))
	scene.focus, scene.shadow = { round(ring.x), 0, round(ring.z) }, 80
	scene.fps = 24
	me.Character.HumanoidRootPart.CFrame = base * CFrame.new(0, 3, 0)
	me:SetAttribute("Beast", id)
	me:SetAttribute("Book", process.env.BOOK or if beast.element == "fire" then "matchbook" else "tideAtlas")
	me:SetAttribute("BookLevel", 10)
	me:SetAttribute("Form", if string.find(plan, "kid") then "kid" else "adult") -- a devil starts as what the timeline asks for
	local player = Rigs.build(sim:need("ReplicatedStorage/Shared/Kit/Standin")(color.main), { at = base, detail = 3, colour = 1 })
	Pose.start()

	-- a loose crowd that comes closer
	local foes = {}
	local spots = { { 0, -21 }, { -6.5, -19 }, { 6.5, -20 }, { -10, -25 }, { 10.5, -26 }, { 0.5, -29 }, { -4.5, -31 }, { 6, -33 } }
	for k, s in spots do
		local at = base * CFrame.new(s[1], 0, s[2])
		foes[k] = { at = at.Position, home = at.Position, face = math.pi, rig = Rigs.spawn("Knights", "ringer", { at = at * CFrame.Angles(0, math.pi, 0), detail = 2, colour = 0 }), clip = "idle", speed = 2.4 + 0.5 * (k % 3), count = k == 4 or k == 5 }
	end
	local now, dt = 0, 1 / 24
	local missed = 0
	-- COUNT=1: who draws how much. The outermost helper of Blaze, Shapes, Water, After and Realm gets the bill
	local bill, owner = {}, "own"
	if process.env.COUNT then
		local Painter = sim:need(CLIENT .. "Controllers/Painter")
		local Layer = getmetatable(Painter.layer()).__index
		for _, name in { "shape", "post", "cone", "ring", "sheet", "ribbon", "emit", "light" } do
			local real = Layer[name]
			Layer[name] = function(...)
				local key = owner .. "." .. name
				bill[key] = (bill[key] or 0) + 1
				return real(...)
			end
		end
		for title, helper in { Blaze = Kit.Blaze, After = Kit.After, Realm = Kit.Realm, Water = Kit.Water, S = sim:need(CLIENT .. "Fx/Common/Shapes") } do
			for name, real in helper do
				if type(real) == "function" then
					helper[name] = function(...)
						local was = owner
						if was == "own" or was == "Realm.draw" or was == "After.draw" then
							owner = title .. "." .. name
						end
						local out = table.pack(real(...))
						owner = was
						return table.unpack(out, 1, out.n)
					end
				end
			end
		end
	end
	local function middle(): any
		local sum, n = Vector3.zero, 0
		for _, f in foes do
			if not f.gone then
				sum, n = sum + f.at, n + 1
			end
		end
		return if n > 0 then sum / n else (base * CFrame.new(0, 0, -20)).Position
	end
	Pose.nearest = function(from)
		local best, gap = nil, 1e9
		for _, f in foes do
			local d = (f.at - from).Magnitude
			if not f.gone and d < gap then
				best, gap = f.at, d
			end
		end
		return best
	end
	local function petAt(): any
		local info = Pose.info(me)
		return if info.rig then info.rig:bone("Root") else base
	end
	local function foesStep()
		for k, f in foes do
			if f.gone then
				continue
			end
			local back = base.Position - f.at
			local gap = back.Magnitude
			local walks = now > (f.busy or 0) and gap > 11 + 1.6 * k and not Stage.busy()
			if walks then
				f.at += back.Unit * f.speed * dt
			end
			local clip = if walks then "walk" else "idle"
			if clip ~= f.clip and now > (f.busy or 0) then
				f.clip = clip
				f.rig:play(clip)
			end
			local at = CFrame.lookAt(f.at, Vector3.new(base.X, 0, base.Z))
			f.rig:move(if Fx.foe then Fx.foe(at, f) else at)
		end
	end

	local blows = {}
	local function strike(f, power, heavy, alone)
		if f.gone then
			return
		end
		local away = Vector3.new(f.at.X - base.X, 0, f.at.Z - base.Z).Unit
		local blow = Feel.blow(power, f.rig.height or 5.5, false)
		f.rig:flash(color.light)
		f.rig:freeze(blow.stop, blow.shake)
		if blow.height > 0 then
			f.rig:launch(away, blow.height, blow.time, blow.rest, blow.flips)
			f.busy = now + blow.time + blow.rest + 0.4
		else
			f.rig:shove(away, blow.knock)
			f.rig:play("hurt")
			f.busy = now + 0.5
		end
		f.clip = ""
		if f.count or alone then
			Screen.number(f, f.at + Vector3.new(0, 6, 0), math.floor(heavy * (0.9 + 0.2 * E.rand(f.at.X + now))), { big = heavy > 5000 })
		end
	end
	-- the player's own book throws a spell now and then, so the beast is not alone
	local function spell()
		local full = `{beast.element}.basic`
		local attack = Content.attack[full]
		local to = Pose.nearest(base.Position)
		if not attack or not to then
			return
		end
		local hit = 0.34
		local c = setmetatable({
			attack = attack, color = color, root = CFrame.lookAt(base.Position, Vector3.new(to.X, 0, to.Z)), to = to, hit = hit, hits = { { t = hit, at = to, big = false } }, seed = 5, power = 0.4, step = 1,
			mine = true, low = false, calm = false, arena = 48,
			target = function()
				return to
			end,
			socket = function(name)
				return Pose.from(me, "book", name)
			end,
		}, { __index = function(t, key)
			return if key == "from" then t.socket(nil) else nil
		end })
		Pose.cast(me, "book", attack, c)
		Fx.play(attack.fx or full, c)
		player:play("cast")
		table.insert(blows, { at = now + hit, power = 0.6, heavy = 320, one = to })
	end
	local function cast(slot)
		local full = `{id}.{slot}`
		local attack = assert(Content.attack[full], `no attack called {full}`)
		local ultimate = slot == "ultimate"
		local from = petAt()
		local near = Pose.nearest(from.Position) or middle()
		local to = if slot == "basic" then near else middle()
		-- as in the game: c.root is the player, c.start is the place where the beast really stands
		local root = if ultimate then base else CFrame.lookAt(base.Position, Vector3.new(to.X, 0, to.Z))
		local start = CFrame.lookAt(Vector3.new(from.X, 0, from.Z), Vector3.new(to.X, 0, to.Z))
		local hit = if ultimate then Kit.Depth.of(full, false).hit else attack.warn or 0.55
		local c = setmetatable({
			attack = attack, color = color, root = root, start = start, to = to, hit = hit, hits = {}, seed = 3, power = math.clamp(attack.damage / 3, 0.2, 1), mine = true, low = false, calm = false, arena = 48,
			target = function()
				return if slot == "basic" then Pose.nearest(to) or to else to
			end,
			socket = function(name)
				return Pose.from(me, "beast", name)
			end,
			bone = function(name)
				return Pose.info(me).rig:bone(name)
			end,
		}, { __index = function(t, key)
			return if key == "from" then t.socket(nil) else nil
		end })
		local n, gap = attack.count or 1, attack.gap or 0
		if attack.shape == "rain" then
			c.spots = {}
			for i = 1, n do
				local f = foes[(i * 3) % #foes + 1]
				c.spots[i] = if f.gone then to + Vector3.new(E.rand(i) * 16 - 8, 0, E.rand(i * 3) * 16 - 8) else f.at
			end
		end
		if slot == "basic" then
			c.hits[1] = { t = hit, at = to, big = false }
			table.insert(blows, { at = now + hit, power = 1, heavy = 640, one = to })
		elseif ultimate then
			for i, f in foes do
				c.hits[i] = { t = hit, at = f.at, big = true }
			end
			for i, b in Kit.Depth.of(full, false).blows do
				table.insert(blows, { at = now + hit + b.at, power = if i == 1 then 4 else 2, heavy = 21000 * b.share, last = i == #Kit.Depth.of(full, false).blows })
			end
		else
			for i = 1, n do
				c.hits[i] = { t = hit + (i - 1) * gap, at = to, big = false }
				table.insert(blows, { at = now + hit + (i - 1) * gap, power = if i == n then 2 else 1, heavy = 1900 })
			end
		end
		player:play("cast")
		Pose.cast(me, "beast", attack, c)
		if ultimate then
			local info = Pose.info(me)
			info.hold = Kit.Depth.of(full, false).hold
			assert(Stage.ultimate(c, info), "Stage did not take it")
		else
			Fx.play(attack.fx or full, c)
		end
		return hit
	end
	local function blowsStep()
		for i = #blows, 1, -1 do
			local b = blows[i]
			if now >= b.at then
				table.remove(blows, i)
				for _, f in foes do
					if not b.one or (f.at - b.one).Magnitude < 3 then
						strike(f, b.power, b.heavy, b.one ~= nil)
						if b.last then
							f.dies = now + 0.7 + 0.12 * E.rand(f.at.X)
						end
					end
				end
			end
		end
		for _, f in foes do
			if f.dies and now >= f.dies and not f.gone then
				f.gone = true
				f.rig:colour(1)
				f.rig:play("fall")
			end
		end
	end

	-- the camera a player would hold: behind the shoulder, turning slowly, always with the beast in sight
	local eye, look, wide = nil, nil, 62
	local turn = nil
	local SHOW = tonumber(process.env.SHOW or "") or 126
	local deep = Kit.Depth.of(`{id}.ultimate`, false).radius >= 16
	-- a devil is three times as tall as its player: the camera steps aside for all of its attacks, and further away
	local devil = beast.rank == "DEVIL" and not string.find(plan, "kid")
	local function camera(kind, t, first)
		local pet = petAt()
		local wantEye, wantLook, wantWide
		if kind == "show" then
			local a = math.rad(SHOW - 15 * t)
			local h = math.clamp((Pose.info(me).rig.height or 5) * 0.5, 2.4, 4)
			local far = h * 1.9 + 2.6
			local p = Vector3.new(pet.X, 0, pet.Z)
			wantEye = p + (base.Rotation * CFrame.Angles(0, a, 0)):VectorToWorldSpace(Vector3.new(0, h * 0.62, far))
			wantLook, wantWide = p + Vector3.new(-0.9, h * 0.62, 0), 46
			first = first or t == 0
		elseif devil and kind ~= "rest" then
			-- what the player sees: over the own shoulder, the enemies in the middle, the giant behind them
			local mid = middle()
			local focus = base.Position:Lerp(Vector3.new(mid.X, 0, mid.Z), 0.62)
			local yaw = 24 + 15 * math.sin(now * 0.32)
			local near = if kind == "special" then 1 else 0
			wantEye = focus + (base.Rotation * CFrame.Angles(0, math.rad(yaw), 0)):VectorToWorldSpace(Vector3.new(0, 8.2 - 1.6 * near, 24 - 3.5 * near))
			wantLook, wantWide = focus:Lerp(Vector3.new(pet.X, 0, pet.Z), 0.42) + Vector3.new(0, 5.2, 0), 60
		else
			-- the beast in front, the enemies behind it, and never from the enemies' side
			local mid = middle()
			local p = Vector3.new(pet.X, 0, pet.Z)
			local away = base:VectorToObjectSpace(p - mid)
			local yaw = math.deg(math.atan2(away.X, away.Z))
			yaw = math.clamp(if math.abs(yaw) > 150 then 0 else yaw, -58, 58)
			local tall = math.max(1, (Pose.info(me).rig.height or 5) * 0.85 / 4.6)
			if kind == "rest" then
				p, yaw = mid, 16
				if deep then -- stay outside the ground that burns
					yaw = 34 - 3 * t
				end
			end
			turn = if turn then turn + (yaw + 27 - turn) * (1 - math.exp(-dt * 1.6)) else yaw + 27
			local focus = p:Lerp(mid, if kind == "rest" then 0 else 0.36)
			local far = if kind == "rest" then (if deep then 37 else 21) else 11.5 + 2.6 * tall
			if kind == "special" then
				far = math.max(far, 6 + 1.9 * (Content.attack[id .. ".special"].radius or 0))
			end
			wantEye = focus + (base.Rotation * CFrame.Angles(0, math.rad(turn), 0)):VectorToWorldSpace(Vector3.new(0, 4.4 + 1.1 * tall, far))
			wantLook, wantWide = focus + Vector3.new(0, 1.9 * tall, 0), 58
			if kind == "special" then
				-- from the side, the beast on one hand and the enemies on the other, on the side the camera already is
				local line = Vector3.new(p.X - mid.X, 0, p.Z - mid.Z)
				if line.Magnitude > 1 then
					local across = Vector3.new(-line.Z, 0, line.X).Unit
					if eye and across:Dot(eye - mid) < 0 then
						across = -across
					end
					focus = p:Lerp(mid, 0.45)
					far = if devil then 27 else math.max(13, 5 + 1.12 * (Content.attack[id .. ".special"].radius or 0))
					wantEye = focus + across * far - line.Unit * 0.12 * far + Vector3.new(0, 2.6 + 1.1 * tall, 0)
					wantLook = focus + Vector3.new(0, 1.9 * tall, 0)
				end
				wantEye += Vector3.new(0, 0.16 * far, 0)
			end
			if kind == "rest" and deep then
				wantEye += Vector3.new(0, 6, 0)
				wantLook = focus + Vector3.new(0, 6, 0)
			end
			-- step aside when the player stands right in front of the lens
			local me2 = base:VectorToObjectSpace(wantEye - base.Position)
			if math.abs(me2.X) < 5.5 and me2.Z > -2 then
				wantEye += base.Rotation:VectorToWorldSpace(Vector3.new((if me2.X < 0 then -1 else 1) * (5.5 - math.abs(me2.X)), 0, 0))
			end
		end
		local k = if first or not eye then 1 else 1 - math.exp(-dt * (if kind == "special" then 7 else 3.4))
		eye, look, wide = if k == 1 then wantEye else eye:Lerp(wantEye, k), if k == 1 then wantLook else look:Lerp(wantLook, k), wide + (wantWide - wide) * k
		return CFrame.lookAt(eye, look), wide
	end

	local function titles(name)
		local gui = me.PlayerGui:FindFirstChild("Cutscene")
		if not gui or not gui.Enabled then
			return nil
		end
		local flash, title, under
		for _, label in gui:GetChildren() do
			if label.ClassName == "Frame" then
				flash = label
			elseif label.ClassName == "TextLabel" then
				if label.Text == name then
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
		local at, ahead = cf.Position, cf.Position + cf.LookVector * 10
		local flatRight = cf.LookVector:Cross(Vector3.new(0, 1, 0)).Unit
		local roll = math.deg(math.atan2(cf.RightVector.Y, cf.RightVector:Dot(flatRight)))
		shoot(label, { p = { round(at.X), round(at.Y), round(at.Z) }, l = { round(ahead.X), round(ahead.Y), round(ahead.Z) }, f = round(sim.camera.FieldOfView), roll = round(roll) })
		local f = scene.frames[#scene.frames]
		local flash, title, under = titles(Content.attack[id .. ".ultimate"].name)
		if flash and title then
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

	-- the timeline: when each part starts
	local parts, total = {}, 0
	for _, word in string.split(plan, ",") do
		local name, secs = string.match(word, "^(%w+):?([%d%.]*)$")
		local slot = Content.attack[`{id}.{name}`] ~= nil
		local depth = if name == "ultimate" then Kit.Depth.of(`{id}.ultimate`, false) else nil
		local long = tonumber(secs) or (if depth then depth.hold elseif slot then 1.5 else 1)
		table.insert(parts, { name = name, from = total, long = long, slot = slot })
		print(string.format("at %.2f %s", total, name))
		total += long
	end
	local stills = {}
	for i = 6, #args do
		table.insert(stills, tonumber(args[i]))
	end
	if #stills > 0 then
		scene.size, scene.columns = { 960, 540 }, 2
	else
		scene.size, scene.cells = { 1280, 720 }, nil
	end
	sim.camera.CFrame = base * CFrame.lookAt(Vector3.new(6, 9, 15), Vector3.new(0, 4, -8))
	sim:run(0.7, dt)
	local part, started = 0, nil
	local most = 0
	local want = 1
	local pack = Fx.entry(id .. ".fight")
	for i = 0, math.floor(total / dt) do
		local t = i * dt
		while parts[part + 1] and t >= parts[part + 1].from - 1e-6 do
			part += 1
			started = nil
		end
		local p = parts[part]
		if not started then
			started = t
			if p.slot then
				cast(p.name)
			elseif p.name == "change" then
				me:SetAttribute("Form", "adult")
			elseif p.name == "back" then
				me:SetAttribute("Form", "kid")
			elseif p.name == "show" and not string.find(plan, "kid") then
				Pose.info(me).rig:play("appear")
			elseif p.name == "fight" then
				spell()
			end
		end
		blowsStep()
		foesStep()
		player:move(base)
		local own = Stage.busy()
		if not own then
			local function aside(q: any): boolean
				return q ~= nil and q.slot and (q.name == "special" or devil and q.name ~= "ultimate")
			end
			local before, after = parts[part - 1], parts[part + 1]
			local kind = if p.name == "show" or p.name == "rest" then p.name elseif aside(p) or (aside(after) and after.from - t < 0.4) or (aside(before) and t - p.from < 0.6) then "special" else "fight"
			local cf, fov = camera(kind, t - p.from, i == 0 or (before and before.name == "show" and t - p.from < dt * 0.5))
			sim.camera.CFrame, sim.camera.FieldOfView = cf, fov
		end
		clockNow = t
		sim:run(dt, dt)
		Shots.step(dt)
		now += dt
		if #stills == 0 then
			see("")
		elseif stills[want] and t + dt >= stills[want] - 1e-6 then
			see(string.format("%.2f %s", t + dt, p.name))
			want += 1
		end
		if #scene.frames > 0 then
			most = math.max(most, #scene.frames[#scene.frames].fx)
		end
		-- COUNT=1: how many pieces of each kind the effects use, every quarter of a second
		if process.env.COUNT then
			local Painter = sim:need(CLIENT .. "Controllers/Painter")
			missed = (missed or 0) + Painter.missed
			Painter.missed = 0
			if i % 6 == 0 then
				local sum, all = {}, 0
				for _, home in sim.game:GetService("Workspace"):GetChildren() do
					if home.Name == "Painted" then
						for _, thing in home:GetDescendants() do
							local far = thing:IsA("BasePart") and thing.CFrame.Position.Y > 5000
							if not far and not (thing:IsA("Beam") and not thing.Enabled) and not thing:IsA("ParticleEmitter") then
								local kind = if thing:FindFirstChildOfClass("ParticleEmitter") then "pours" else thing.ClassName
								sum[kind] = (sum[kind] or 0) + 1
								all += 1
							end
						end
					end
				end
				local words = {}
				for kind, n in sum do
					table.insert(words, `{kind} {n}`)
				end
				local best = {}
				for key, n in bill do
					table.insert(best, { key, math.floor(n / 6 + 0.5) })
				end
				table.sort(best, function(a, b)
					return a[2] > b[2]
				end)
				words = {}
				for k = 1, math.min(#best, 11) do
					table.insert(words, `{best[k][1]} {best[k][2]}`)
				end
				table.clear(bill)
				print(string.format("%5.2f %-8s all %4d  refused %4d  %s", t, p.name, all, missed, table.concat(words, ", ")))
				missed = 0
			end
		end
	end
	print(`{#scene.frames} frames, at most {most} pieces on screen, models included`)
	local _ = pack
	local lines = {}
	for _, h in heard do
		table.insert(lines, string.format("%.2f\t%s", h.at, h.name))
	end
	fs.writeFile(`out/duel-{process.env.TAG or id}.txt`, table.concat(lines, "\n") .. "\n")
end
for _, e in sim.errors do
	print("problem:", e)
end
fs.writeFile(output, serde.encode("json", scene))
