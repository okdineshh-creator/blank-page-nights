--!nocheck
-- Turns what the game has in its Workspace and on its screens into pictures for tools/view: every part, drawing and light.
--   local Shots = require("./shots")(sim, player)     Shots.scene is what tools/view/film.sh reads
local fs = require("@lune/fs")
local roblox = require("@lune/roblox")
local serde = require("@lune/serde")
local CFrame, Vector3 = roblox.CFrame, roblox.Vector3

return function(sim, me)
	local Shots = {}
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
	local GRAIN = { -- materials that show their grain in tools/duel
		Basalt = "basalt", Rock = "rock", Slate = "slate", CrackedLava = "lava", Limestone = "limestone", Metal = "steel", CorrodedMetal = "rust", Leather = "leather", Fabric = "fabric",
		Wood = "wood", Glacier = "glacier", Granite = "granite", Marble = "marble", Snow = "snow", Mud = "mud", Concrete = "concrete",
	}

	-- ───────── particles: a small copy of what the engine does with a ParticleEmitter ─────────
	local clouds = {} -- emitter -> { list, carry }
	local seed = 11
	local function chance()
		seed = (seed * 16807) % 2147483647
		return seed / 2147483647
	end
	local function between(range)
		return range.Min + (range.Max - range.Min) * chance()
	end
	local function name(texture)
		return string.match(texture, "([%w_]+)_main") or texture
	end
	local PICTURES = { fire = "fire", smoke = "smoke", sparkles = "spark", explosion01_implosion = "glow", explosion01_core = "core", explosion01_shockwave = "ring" }
	-- value of a number sequence at x, with this particle's own luck
	local function along(seq, x, luck)
		local list = seq.Keypoints
		for i = 1, #list - 1 do
			local a, b = list[i], list[i + 1]
			if x <= b.Time then
				local f = if b.Time > a.Time then (x - a.Time) / (b.Time - a.Time) else 1
				return (a.Value + a.Envelope * luck) * (1 - f) + (b.Value + b.Envelope * luck) * f
			end
		end
		return list[#list].Value
	end
	local function colorAt(seq, x)
		local list = seq.Keypoints
		for i = 1, #list - 1 do
			local a, b = list[i], list[i + 1]
			if x <= b.Time then
				return a.Value:Lerp(b.Value, if b.Time > a.Time then (x - a.Time) / (b.Time - a.Time) else 1)
			end
		end
		return list[#list].Value
	end
	local function drift(cloud, e, dt)
		local slow = 2 ^ (-e.Drag * dt)
		local push = e.Acceleration * dt
		for i = #cloud.list, 1, -1 do
			local q = cloud.list[i]
			q.age += dt
			if q.age >= q.life then
				cloud.list[i] = cloud.list[#cloud.list]
				cloud.list[#cloud.list] = nil
			else
				q.v = (q.v + push) * slow
				q.p += q.v * dt
				q.rot += q.spin * dt
			end
		end
	end
	-- Fx/Common/Soft.luau throws smoke, dust, flames and embers in one go. Give that module to this, and the pictures show
	-- them as the game does instead of the flat discs that stand in for them.
	function Shots.throws(Soft)
		local function keys(points, by, flip)
			local list = {}
			for _, p in points do
				local v = p[2] * by
				table.insert(list, { Time = p[1], Value = if flip then 1 - math.clamp(v, 0, 1) else v, Envelope = 0 })
			end
			return { Keypoints = list }
		end
		Soft.real = true
		Soft.play = function(_, at, plan)
			local kind, colors, wide = plan.kind, {}, math.rad(plan.kind.spread)
			for i, color in plan.colors do
				table.insert(colors, { Time = if #plan.colors > 1 then (i - 1) / (#plan.colors - 1) else 0, Value = color })
			end
			local e = { -- what an emitter would be set to
				Rate = 0, Orientation = roblox.Enum.ParticleOrientation.FacingCamera, Color = { Keypoints = colors }, Size = keys(kind.size, plan.size),
				Transparency = keys(kind.see, plan.see, true), Squash = keys({ { 0, 0 }, { 1, 0 } }, 1), Drag = kind.drag, Acceleration = Vector3.new(0, plan.rise, 0),
				LightEmission = kind.glow, LightInfluence = if kind.glow > 0 then 0 else 1, Brightness = 1, ZOffset = 0,
			}
			local cloud = { list = {}, carry = 0, e = e, tex = PICTURES[name(kind.picture)] or "glow" }
			local function pick(range)
				return range[1] + (range[2] - range[1]) * chance()
			end
			for _ = 1, plan.n do
				local spin, tilt = chance() * 2 * math.pi, wide * math.sqrt(chance())
				local dir = Vector3.new(math.sin(tilt) * math.cos(spin), math.cos(tilt), math.sin(tilt) * math.sin(spin))
				local from = at + Vector3.new((chance() - 0.5) * plan.wide.X, (chance() - 0.5) * plan.wide.Y, (chance() - 0.5) * plan.wide.Z)
				table.insert(cloud.list, { p = from, v = dir * pick(plan.speed), age = 0, life = pick(plan.life), rot = chance() * 360, spin = (chance() * 2 - 1) * kind.turn, luck = 0 })
			end
			clouds[e] = cloud
		end
	end
	-- call once for every frame, also those that are not filmed
	function Shots.step(dt)
		for _, home in sim.game:GetService("Workspace"):GetChildren() do
			if home.Name ~= "Painted" then
				continue
			end
			for _, part in home:GetChildren() do
				local e = if part.ClassName == "Part" then part:FindFirstChildOfClass("ParticleEmitter") else nil
				if not e then
					continue
				end
				local cloud = clouds[e]
				if not cloud then
					cloud = { list = {}, carry = chance(), e = e, tex = PICTURES[name(e.Texture)] or "glow" }
					clouds[e] = cloud
				end
				if e.Enabled then
					cloud.carry += e.Rate * dt
					local cf, size, wide = part.CFrame, part.Size, math.rad(e.SpreadAngle.X)
					while cloud.carry >= 1 do
						cloud.carry -= 1
						local spin, tilt = chance() * 2 * math.pi, wide * math.sqrt(chance())
						local dir = cf:VectorToWorldSpace(Vector3.new(math.sin(tilt) * math.cos(spin), math.cos(tilt), math.sin(tilt) * math.sin(spin)))
						local at = (cf * CFrame.new((chance() - 0.5) * size.X, (chance() - 0.5) * size.Y, (chance() - 0.5) * size.Z)).Position
						table.insert(cloud.list, { p = at, v = dir * between(e.Speed), age = chance() * dt, life = between(e.Lifetime), rot = between(e.Rotation), spin = between(e.RotSpeed), luck = chance() * 2 - 1 })
					end
				end
				drift(cloud, e, dt)
			end
		end
		for e, cloud in clouds do
			if type(e) == "table" then
				drift(cloud, e, dt)
				if #cloud.list == 0 then
					clouds[e] = nil
				end
			end
		end
	end
	local function clouded(list)
		for e, cloud in clouds do
			if #cloud.list == 0 then
				continue
			end
			if not pcall(function()
				return e.Rate
			end) then -- the emitter is gone, and its particles with it
				clouds[e] = nil
				continue
			end
			local fly = e.Orientation == roblox.Enum.ParticleOrientation.VelocityParallel
			local rows = {}
			for _, q in cloud.list do
				local x = q.age / q.life
				local c = colorAt(e.Color, x)
				local a = 1 - along(e.Transparency, x, 0)
				local w = along(e.Size, x, q.luck)
				if a > 0.01 and w > 0.01 then
					for _, n in { q.p.X, q.p.Y, q.p.Z, w, along(e.Squash, x, 0), if fly then 0 else q.rot, c.R, c.G, c.B, a } do
						table.insert(rows, math.floor(n * 100 + 0.5) / 100)
					end
					if fly then
						local v = q.v.Unit
						for _, n in { v.X, v.Y, v.Z } do
							table.insert(rows, math.floor(n * 100 + 0.5) / 100)
						end
					end
				end
			end
			table.insert(list, { k = "par", t = cloud.tex, g = round(e.LightEmission), b = round(e.Brightness), l = round(e.LightInfluence), z = round(e.ZOffset), fly = fly, q = rows })
		end
	end

	-- ───────────── the finished area around a fight ─────────────
	-- What stands still comes from tools/world/look and goes to the viewer once, what moves is watched. Call it, let the game
	-- run for a few steps, then call what it gave back: that finds the movers. An area file is drawn around its own middle,
	-- here it is moved to where the area stands in the game. The great seals are watched too: they go clear before the
	-- camera and burst, so they must not stand in the picture for good.
	function Shots.area(area, mid)
		local world = serde.decode("json", fs.readFile(`out/world/{area.id}.json`))
		local dx, dz = area.origin.x, area.origin.z
		local moving, still, spots, watched = {}, {}, {}, {}
		for _, row in world.frames and world.frames[1] and world.frames[1].moved or {} do
			moving[row[1] + 1] = true
		end
		local function key(x, y, z)
			return string.format("%.1f %.1f %.1f", x, y, z)
		end
		local places = {}
		local home = sim.game:GetService("Workspace"):FindFirstChild("World")
		for _, p in home and home:GetDescendants() or {} do
			if p:IsA("BasePart") and (p.CFrame.Position - mid).Magnitude < 130 then
				places[p] = p.CFrame
			elseif p.ClassName == "Model" and string.sub(p.Name, 1, 7) == "Barrier" and p:FindFirstChild("Wall") and (p.Wall.CFrame.Position - mid).Magnitude < 260 then
				for _, d in p:GetDescendants() do
					if d:IsA("BasePart") then
						local at = d.CFrame.Position
						spots[key(at.X, at.Y, at.Z)] = true
						watched[d] = true
					end
				end
			end
		end
		for i, shape in world.shapes do
			shape[9] += dx
			shape[11] += dz
			if not moving[i] and not spots[key(shape[9], shape[10], shape[11])] then
				table.insert(still, shape)
			end
		end
		for _, name in { "lights", "mists", "nets", "signs" } do
			for _, thing in world[name] or {} do
				thing.p[1] += dx
				thing.p[3] += dz
			end
		end
		if world.land then
			world.land.x0 += dx
			world.land.z0 += dz
		end
		world.shapes, world.frames = still, nil
		return world, function()
			for p, at in places do
				if p.Parent and p.CFrame ~= at and not watched[p] then
					table.insert(Shots.movers, p)
				end
			end
			for p in watched do
				table.insert(Shots.movers, p)
			end
			print(`{#still} parts stand still around it, {#Shots.movers} move`)
		end
	end

	-- every visible thing in the world as viewer shapes
	-- The finished areas stand still and come from tools/world/look. Only what moves in them goes into Shots.movers.
	Shots.movers = {}
	local function things()
		local all = table.clone(Shots.movers)
		for _, home in sim.game:GetService("Workspace"):GetChildren() do
			if home.Name ~= "World" then
				local inside = home:GetDescendants()
				table.insert(all, home)
				table.move(inside, 1, #inside, #all + 1, all)
			end
		end
		return all
	end
	local function veil(p): number -- how clear the game made a piece of the world, which nobody may have done yet
		local ok, value = pcall(function()
			return p.LocalTransparencyModifier
		end)
		if not ok then
			p.LocalTransparencyModifier = 0
			return 0
		end
		return value
	end
	local function capture()
		local list = {}
		local lit = {}
		local glow = {} -- model -> its Highlight
		local all = things()
		for _, h in all do
			if h.ClassName == "Highlight" and h.Enabled then
				glow[h.Adornee or h.Parent] = h
			end
		end
		for i, p in all do
			local class = p.ClassName
			local seen = if class ~= "Part" then 0 elseif i <= #Shots.movers then (1 - p.Transparency) * (1 - veil(p)) else 1 - p.Transparency
			if seen > 0.01 and p.CFrame.Position.Y < 5000 and p.Parent.Name ~= "Tester" then
				local size, cf, k = p.Size, p.CFrame, "box"
				local mesh = p:FindFirstChildOfClass("SpecialMesh")
				if mesh or p.Shape == roblox.Enum.PartType.Ball then
					k = "ball"
				elseif p.Shape == roblox.Enum.PartType.Cylinder then
					k, size, cf = "cyl", Vector3.new(size.Y, size.X, size.Z), cf * UP
				elseif p.Shape == roblox.Enum.PartType.Wedge then
					k = "wedge"
				end
				local paper = p:FindFirstChildOfClass("SurfaceGui")
				if paper and paper:FindFirstChildOfClass("Frame") then
					local stops = {}
					for _, key in paper:FindFirstChildOfClass("Frame"):FindFirstChildOfClass("UIGradient").Color.Keypoints do
						table.insert(stops, { round(key.Time), "#" .. key.Value:ToHex() })
					end
					table.insert(list, { k = "sheet", p = frame(cf), w = round(size.X), h = round(size.Y), g = stops, a = round(seen) })
					continue
				end
				local mat = if p.Material == NEON then "neon" elseif p.Material == FIELD then "field" elseif GRAIN[p.Material.Name] then GRAIN[p.Material.Name] elseif p.Reflectance > 0.1 then "metal" else "smooth"
				local h = glow[p.Parent]
				local color = if h and h.FillTransparency < 0.98 then p.Color:Lerp(h.FillColor, 1 - h.FillTransparency) else p.Color
				table.insert(list, {
					k = k, p = frame(cf), s = { round(size.X), round(size.Y), round(size.Z) }, c = "#" .. color:ToHex(), a = round(seen), m = mat,
					o = if h and h.OutlineTransparency < 0.9 then 1 else nil,
				})
			elseif class == "CylinderHandleAdornment" and p.Visible and p.Transparency < 0.99 then
				-- lies across its own z; a partial one is a guess until Studio shows it
				table.insert(list, { k = "ring", p = frame(p.CFrame * STAND * CFrame.Angles(0, math.rad(-(90 + p.Angle / 2)), 0)), r = round(p.Radius), i = round(p.InnerRadius / math.max(p.Radius, 0.001)), c = "#" .. p.Color3:ToHex(), a = round(1 - p.Transparency), arc = math.floor(p.Angle) })
			elseif class == "ConeHandleAdornment" and p.Visible and p.Transparency < 0.99 then
				table.insert(list, { k = "cone", p = frame(p.CFrame * STAND), s = { round(p.Radius), round(p.Height), round(p.Radius) }, c = "#" .. p.Color3:ToHex(), a = round(1 - p.Transparency), m = "flat" })
			elseif class == "Beam" and p.Enabled and p.Attachment0 then
				local A, B = p.Attachment0.CFrame, p.Attachment1.CFrame
				local p0, p3 = A.Position, B.Position
				local p1, p2 = p0 + A.RightVector * p.CurveSize0, p3 - B.RightVector * p.CurveSize1
				local q, cs, fs = {}, {}, {}
				for _, v in { p0, p1, p2, p3 } do
					table.insert(q, { round(v.X), round(v.Y), round(v.Z) })
				end
				for _, key in p.Color.Keypoints do
					table.insert(cs, { round(key.Time), round(key.Value.R), round(key.Value.G), round(key.Value.B) })
				end
				for _, key in p.Transparency.Keypoints do
					table.insert(fs, { round(key.Time), round(1 - key.Value) })
				end
				table.insert(list, { k = "rib", q = q, w = { round(p.Width0), round(p.Width1) }, c = cs, f = fs, g = round(p.LightEmission), b = round(p.Brightness), t = if p.Texture ~= "" then PICTURES[name(p.Texture)] or "glow" else "flat" })
			elseif class == "PointLight" and p.Enabled and p.Parent.ClassName == "Attachment" then
				local spot, at = p.Parent, nil
				if not pcall(function()
					at = spot.WorldPosition
				end) then
					at = (spot.Parent.CFrame * spot.CFrame).Position -- nobody placed it in the world, so it hangs on its part
				end
				table.insert(lit, { k = "light", p = { round(at.X), round(at.Y), round(at.Z) }, c = "#" .. p.Color:ToHex(), r = p.Range, power = p.Brightness })
			end
		end
		for _, one in lit do
			table.insert(list, one)
		end
		clouded(list)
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
								g = if g then { round(1 - g.Transparency.Keypoints[1].Value), round(1 - g.Transparency.Keypoints[math.ceil(#g.Transparency.Keypoints / 2)].Value), round(1 - g.Transparency.Keypoints[#g.Transparency.Keypoints].Value) } else nil,
								gr = if g then g.Rotation else nil,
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


	Shots.scene, Shots.round, Shots.frame, Shots.capture, Shots.look, Shots.shoot, Shots.pictureOf = scene, round, frame, capture, look, shoot, pictureOf
	return Shots
end
