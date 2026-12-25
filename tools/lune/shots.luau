--!nocheck
-- Turns what the game has in its Workspace and on its screens into pictures for tools/view: every part, drawing and light.
--   local Shots = require("./shots")(sim, player)     Shots.scene is what tools/view/film.sh reads
local roblox = require("@lune/roblox")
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

	-- every visible thing in the world as viewer shapes
	-- The finished areas stand still and come from tools/world/look. Only what moves in them goes into Shots.movers.
	Shots.movers = {}
	Shots.veiled = {} -- parts that the game hides on this phone only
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
		for _, p in all do
			local class = p.ClassName
			local clear = if class ~= "Part" then 1 elseif Shots.veiled[p] then 1 - (1 - p.Transparency) * (1 - p.LocalTransparencyModifier) else p.Transparency
			if clear < 0.99 and p.CFrame.Position.Y < 5000 and p.Parent.Name ~= "Tester" then
				local size, cf, k = p.Size, p.CFrame, "box"
				local mesh = p:FindFirstChildOfClass("SpecialMesh")
				if mesh or p.Shape == roblox.Enum.PartType.Ball then
					k = "ball"
				elseif p.Shape == roblox.Enum.PartType.Cylinder then
					k, size, cf = "cyl", Vector3.new(size.Y, size.X, size.Z), cf * UP
				elseif p.Shape == roblox.Enum.PartType.Wedge then
					k = "wedge"
				elseif p.Shape == roblox.Enum.PartType.CornerWedge then
					k = "corner"
				end
				local paper = p:FindFirstChildOfClass("SurfaceGui")
				if paper and paper:FindFirstChildOfClass("Frame") then
					local stops = {}
					for _, key in paper:FindFirstChildOfClass("Frame"):FindFirstChildOfClass("UIGradient").Color.Keypoints do
						table.insert(stops, { round(key.Time), "#" .. key.Value:ToHex() })
					end
					table.insert(list, { k = "sheet", p = frame(cf), w = round(size.X), h = round(size.Y), g = stops, a = round(1 - clear) })
					continue
				end
				local mat = if p.Material == NEON then "neon" elseif p.Material == FIELD then "field" elseif GRAIN[p.Material.Name] then GRAIN[p.Material.Name] elseif p.Reflectance > 0.1 then "metal" else "smooth"
				local h = glow[p.Parent]
				local color = if h and h.FillTransparency < 0.98 then p.Color:Lerp(h.FillColor, 1 - h.FillTransparency) else p.Color
				table.insert(list, {
					k = k, p = frame(cf), s = { round(size.X), round(size.Y), round(size.Z) }, c = "#" .. color:ToHex(), a = round(1 - clear), m = mat,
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
		painted = true, -- the colours are as the game paints them, for Roblox's light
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
