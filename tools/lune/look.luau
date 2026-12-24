--!nocheck
-- Turns a model or an effect into a scene file for the viewer. Used by tools/look.sh.
--   lune run tools/lune/look -- <knight|boss|beast|book|fx> <id> [clip|film:clip|turn] <scene.json>
local fs = require("@lune/fs")
local process = require("@lune/process")
local serde = require("@lune/serde")
local roblox = require("@lune/roblox")
local Sim = require("./sim")
local CFrame, Vector3, Color3 = roblox.CFrame, roblox.Vector3, roblox.Color3

local args = { table.unpack(process.args) }
if args[1] == "--" then
	table.remove(args, 1)
end
local kind, id, what, output, tier = args[1], args[2], args[3], args[4], tonumber(args[5]) or 0
local sim = Sim.new("dist/look.rbxl", { quiet = false })
local Shared = "ReplicatedStorage/Shared/"
local Kit = sim:need(Shared .. "Kit")
local Content = sim:need(Shared .. "Content")
local FOLDER = { knight = "Knights", boss = "Bosses", beast = "Beasts", book = "Grimoires" }

local function hex(c)
	return "#" .. c:ToHex()
end
local function round(n)
	return math.floor(n * 1000 + 0.5) / 1000
end
local function cfList(cf, into)
	local list = into or {}
	for _, n in { cf:GetComponents() } do
		table.insert(list, round(n))
	end
	return list
end

-- collects draw calls as plain data
local Recorder = {}
Recorder.__index = Recorder
function Recorder.new(low)
	return setmetatable({ list = {}, low = low == true }, Recorder)
end
function Recorder:shape(k, cf, size, color, alpha, mat)
	table.insert(self.list, { k = k, p = cfList(cf), s = { round(size.X), round(size.Y), round(size.Z) }, c = hex(color), a = round(alpha), m = mat })
end
function Recorder:post(cf, width, height, color, alpha, mat)
	table.insert(self.list, { k = "cyl", p = cfList(cf), s = { round(width), round(height), round(width) }, c = hex(color), a = round(alpha), m = mat })
end
function Recorder:cone(cf, radius, height, color, alpha)
	table.insert(self.list, { k = "cone", p = cfList(cf), s = { round(radius), round(height), round(radius) }, c = hex(color), a = round(alpha), m = "neon" })
end
function Recorder:ring(cf, radius, inner, color, alpha, arc)
	table.insert(self.list, { k = "ring", p = cfList(cf), r = round(radius), i = round(inner), c = hex(color), a = round(alpha), arc = math.floor(arc) })
end
function Recorder:sheet(cf, width, height, colors, alpha, from, to)
	local list = {}
	for i, c in colors do
		list[i] = hex(c)
	end
	table.insert(self.list, { k = "sheet", p = cfList(cf), w = round(width), h = round(height), g = list, a = round(alpha), y0 = round(from), y1 = round(to) })
end
function Recorder:light(at, color, range, power)
	table.insert(self.list, { k = "light", p = { round(at.X), round(at.Y), round(at.Z) }, c = hex(color), r = range, power = power })
end

local function sheetOf(group, name)
	local folder = sim.game:GetService("ReplicatedStorage").Shared.Looks:FindFirstChild(FOLDER[group])
	local module = folder and folder:FindFirstChild(name)
	assert(module, `there is no look file Looks/{FOLDER[group]}/{name}`)
	local s = Kit.Sheet.new(name)
	sim:need(module)(s, tier)
	return s:finish()
end

-- one model that can be posed and captured
local function actor(sheet, detail)
	local shapes, map = {}, {}
	for i, s in sheet.shapes do
		if s.d <= detail then
			local color = sheet.colors[s.color] or Color3.fromHex(s.color)
			table.insert(shapes, { k = s.kind, s = { s.size.X, s.size.Y, s.size.Z }, c = hex(color), m = s.mat, a = s.a, o = if s.line then 1 else 0 })
			table.insert(map, i)
		end
	end
	return { sheet = sheet, pose = Kit.Pose.new(sheet), shapes = shapes, map = map }
end
local function capture(a, frame, offset, drained, recorder, power)
	local sheet, pose = a.sheet, a.pose
	for n, i in a.map do
		local s = sheet.shapes[i]
		cfList(pose.world[s.bone] * s.offset, frame.m)
		if not pose:sees(s, not drained) then
			table.insert(frame.hide, offset + n - 1)
		end
		if drained then
			local c = sheet.blank[s.color] or Kit.Sheet.drain(Color3.fromHex(s.color))
			if s.mat ~= "neon" then
				table.insert(frame.col, { offset + n - 1, hex(c) })
			end
		end
	end
	if recorder then
		local d = Kit.Draw.new(recorder)
		local root = pose.root
		local c = pose:context(CFrame.new(root.X, 0, root.Z) * (root - root.Position), power or 1, recorder.low)
		if sheet.info.floats then
			c.root = root
		end
		for _, fn in sheet.auras do
			fn(d, pose.clock, c)
		end
		pose:ribbons(d, function(name)
			return Kit.Sheet.color(sheet, name)
		end)
	end
end
local function newFrame()
	return { m = {}, hide = {}, col = {}, fx = {} }
end

local ENV = {
	sky = { "#2a2547", "#7d6f9e", "#5b5075" }, ambient = "#e6e2ff", ground = "#a08fa8", ambientPower = 1.5,
	sun = "#fff0d8", sunPower = 2.3, sunDir = { 0.5, 0.85, -0.7 }, floor = { r = 14, color = "#8f83a8" }, shadow = 12, bloom = 0.42,
}
local function camera(angle, height, radius, fov, up, look)
	-- 0 = straight at the face, which looks toward -z
	local a = math.rad(angle)
	return { p = { round(math.sin(a) * radius), round(up or height * 0.62), round(-math.cos(a) * radius) }, l = { 0, round(look or height * 0.5), 0 }, f = fov or 34 }
end

local scene = { size = { 460, 520 }, env = ENV, shapes = {}, frames = {}, cells = {}, columns = 4, fps = 20 }

if FOLDER[kind] then
	local sheet = sheetOf(kind, id)
	local h = math.max(sheet.height, 1)
	local floats = sheet.info.floats
	local reach = math.max(h, sheet.radius * 2.1) * (if kind == "book" then 2.3 else 1.95)
	scene.env.floor.r = math.max(3, h * 1.6)
	scene.env.shadow = h * 2.2
	local a = actor(sheet, 3)
	local light = actor(sheet, 1)
	scene.shapes = a.shapes
	local count = { 0, 0, 0 }
	for _, s in sheet.shapes do
		count[s.d] += 1
	end
	print(string.format("%s: %.1f studs tall, %d parts (%d on weak phones), %d bones, clips: %s", id, h, #sheet.shapes, count[1], #sheet.names, (function()
		local t = {}
		for n in sheet.clips do
			table.insert(t, n)
		end
		table.sort(t)
		return table.concat(t, " ")
	end)()))
	local base = if floats then CFrame.new(0, sheet.info.floats, 0) else CFrame.new()
	local function step(seconds, move)
		local n = math.max(1, math.floor(seconds * 30 + 0.5))
		for _ = 1, n do
			if move then
				a.walked = (a.walked or 0) + move * seconds / n
			end
			local at = CFrame.new(0, 0, -(a.walked or 0)) * base
			a.pose:update(at, seconds / n)
		end
	end
	local function shoot(label, cam, drained)
		local f = newFrame()
		local rec = Recorder.new(false)
		capture(a, f, 0, drained, rec, if drained then 0.35 else 1)
		f.fx = rec.list
		-- keep the camera with a walking model
		if a.walked then
			cam = { p = { cam.p[1], cam.p[2], cam.p[3] - a.walked }, l = { cam.l[1], cam.l[2], cam.l[3] - a.walked }, f = cam.f }
		end
		table.insert(scene.frames, f)
		table.insert(scene.cells, { frame = #scene.frames - 1, cam = cam, label = label })
	end
	local function reset()
		a.pose = Kit.Pose.new(sheet)
		a.walked = nil
		a.pose:play("idle", { fade = 0 })
		step(0.6)
	end
	local look, up = nil, nil
	if floats then
		look, up = floats + h * 0.1, floats + h * 0.7
	end
	if what == "turn" then
		scene.size = { 640, 640 }
		scene.cells = nil
		reset()
		local n = 80
		for i = 0, n - 1 do
			step(1 / 20)
			local f = newFrame()
			local rec = Recorder.new(false)
			capture(a, f, 0, false, rec)
			f.fx = rec.list
			f.cam = camera(20 + i / n * 360, h, reach, 34, up, look)
			table.insert(scene.frames, f)
		end
	elseif what == "reel" then
		-- drained, then coloured, then every clip once, with the camera moving slowly
		scene.size = { 720, 720 }
		scene.cells = nil
		scene.env.floor.r = 70
		reset()
		local order = { "walk", "attack", "attack1", "attack2", "attack3", "attack4", "special", "basic", "skill1", "skill2", "burst", "hurt", "roar", "happy", "cheer" }
		local shots = 0
		local function roll(seconds, move, drained)
			for _ = 1, math.floor(seconds * 20) do
				step(1 / 20, move)
				local f = newFrame()
				local rec = Recorder.new(false)
				capture(a, f, 0, drained, rec, if drained then 0.3 else 1)
				f.fx = rec.list
				local cam = camera(24 + math.sin(shots / 60) * 22, h, reach * 1.08, 35, up, look)
				if a.walked then
					cam.p[3] -= a.walked
					cam.l[3] -= a.walked
				end
				f.cam = cam
				shots += 1
				table.insert(scene.frames, f)
			end
		end
		if kind ~= "book" and kind ~= "beast" then
			roll(1.2, nil, true)
		end
		roll(1.2)
		for _, n in order do
			local clip = sheet.clips[n]
			if clip then
				a.pose:play(n)
				roll(if clip.loop then 1.6 else clip.length + 0.35, if n == "walk" then 7 else nil)
				if clip.loop then
					a.pose:play("idle")
				end
			end
		end
	elseif string.sub(what, 1, 5) == "film:" then
		local clip = string.sub(what, 6)
		assert(sheet.clips[clip], `no clip called {clip}`)
		scene.size = { 640, 640 }
		scene.cells = nil
		reset()
		local length = sheet.clips[clip].length
		local loop = sheet.clips[clip].loop
		local n = math.floor((if loop then math.max(length * 2, 2) else length + 0.8) * 20)
		local moving = clip == "walk"
		a.pose:play(clip)
		for i = 0, n - 1 do
			local f = newFrame()
			local rec = Recorder.new(false)
			capture(a, f, 0, false, rec)
			f.fx = rec.list
			local cam = camera(32, h, reach * 1.1, 36, up, look)
			if a.walked then
				cam.p[3] -= a.walked
				cam.l[3] -= a.walked
			end
			f.cam = cam
			table.insert(scene.frames, f)
			step(1 / 20, if moving then 8 else nil)
		end
	elseif string.sub(what, -1) == "!" then -- the strike itself, from just before the blow to just after it
		local name = string.sub(what, 1, -2)
		local clip = sheet.clips[name]
		assert(clip, `no clip called {name}`)
		local hit = clip.hit or clip.length * 0.5
		reset()
		a.pose:play(name)
		local function run(seconds)
			local n = math.max(1, math.floor(seconds * 60 + 0.5))
			for _ = 1, n do
				a.pose:update(base, seconds / n)
			end
		end
		run(hit - 0.14)
		for i = 0, 7 do
			shoot(string.format("%s %.2fs", name, hit - 0.14 + i * 0.034), camera(35, h, reach * 2.1, 36, h * 1.5, look))
			run(0.034)
		end
	elseif what ~= "" and what ~= "sheet" then
		local clip = sheet.clips[what]
		assert(clip, `no clip called {what}`)
		reset()
		a.pose:play(what)
		local n = 8
		for i = 0, n - 1 do
			shoot(string.format("%s %.2fs", what, i / (n - 1) * clip.length), camera(if i % 2 == 0 then 35 else 35, h, reach * 1.1, 36, up, look))
			step(clip.length / (n - 1), if what == "walk" then 8 else nil)
		end
	else
		reset()
		shoot("front", camera(0, h, reach, 34, up, look))
		shoot("three quarters", camera(35, h, reach, 34, up, look))
		shoot("side", camera(90, h, reach, 34, up, look))
		shoot("back", camera(160, h, reach, 34, up, look))
		if kind ~= "book" and kind ~= "beast" then
			shoot("drained", camera(35, h, reach, 34, up, look), true)
		end
		local names = {}
		for n in sheet.clips do
			if n ~= "idle" then
				table.insert(names, n)
			end
		end
		table.sort(names)
		for _, n in names do
			local clip = sheet.clips[n]
			reset()
			a.pose.big = kind == "beast" and n == "ultimate"
			a.pose:play(n)
			local at = clip.hit or clip.length * 0.5
			step(at * (if n == "spawn" or n == "appear" then 1.25 else 0.55), if n == "walk" then 8 else nil)
			shoot(n .. (if clip.hit then ": gather" else ""), camera(35, h, reach * 1.1, 36, up, look))
			if clip.hit then
				step(at * 0.45)
				shoot(n .. ": strike", camera(35, h, reach * 1.1, 36, up, look))
			end
		end
	end
else
	-- effects: a caster at the origin, targets in front
	local attack = Content.attack[id]
	local group = string.split(id, ".")[1]
	local function find()
		local fx = sim.game:GetService("StarterPlayer").StarterPlayerScripts.Client:FindFirstChild("Fx")
		assert(fx, "there is no client/Fx folder")
		-- same rule as the game: every file is required once, entries with a draw count
		for _, module in fx:GetDescendants() do
			if module.ClassName == "ModuleScript" and module.Name ~= "init" then
				local ok, pack = pcall(function()
					return sim:need(module)
				end)
				if not ok then
					print(`could not load {module.Name}: {pack}`)
				elseif type(pack) == "table" and type(pack[id]) == "table" and pack[id].draw then
					return pack[id]
				end
			end
		end
		error(`no effect called {id}`)
	end
	local effect = find()
	local element
	for _, beast in Content.beasts do
		if beast.id == group then
			element = beast.element
		end
	end
	if Content.boss[group] then
		element = Content.boss[group].element
	elseif Content.knight[group] then
		element = Content.area[Content.knight[group].area].element
	end
	local color = Content.element[element or (if Content.element[group] then group else "water")]
	local far = if attack then math.min(attack.range or 26, 34) else 14
	if attack and (attack.shape == "ring" or attack.shape == "orbit" or attack.shape == "sweep" or attack.shape == "fan" or attack.shape == "flood" or attack.shape == "charge") then
		far = math.min(far, 18)
	end
	local root = CFrame.new(0, 0, 0)
	local to = Vector3.new(0, 0, -far)
	local hits = {}
	local first = if attack then (attack.warn or (if attack.shape == "bolt" then far / (attack.speed or 80) else 0.35)) else 0
	local spots = {}
	if attack then
		local n = attack.count or (if attack.time and attack.gap then math.floor(attack.time / attack.gap) else 1)
		for i = 1, n do
			local at = to
			if attack.shape == "rain" or attack.shape == "chain" or attack.shape == "flood" then
				local r = (if attack.shape == "flood" then 26 else math.min(attack.range or 14, 22)) * math.sqrt(Kit.Ease.rand(i * 3.3))
				local ang = i * 2.4
				at = (if attack.shape == "flood" then Vector3.new(0, 0, 0) else to) + Vector3.new(math.cos(ang) * r, 0, math.sin(ang) * r)
			end
			table.insert(spots, at)
			hits[i] = { t = first + (i - 1) * (attack.gap or 0), at = at, big = false }
		end
	else
		hits[1] = { t = 0, at = to, big = false }
	end
	local c = {
		attack = attack, color = { main = color.main, light = color.light, deep = color.deep, glow = color.glow, id = color.id }, element = color,
		from = CFrame.new(1.4, 3.4, -1.2), root = root, to = to, hits = hits, hit = first, spots = spots, seed = 3, power = 1, mine = true, low = false, calm = false,
		dist = far, target = function()
			return to
		end,
	}
	local length = if type(effect.length) == "function" then effect.length(c) else effect.length
	if length == 0 then
		length = first + 0.5
	end
	scene.env.floor.r = 90
	scene.env.shadow = 46
	scene.outline = true
	local E, V = Kit.Ease, Vector3.new

	-- real models: the player, the beast or book that attacks, and wiped knights to hit
	local cast = {}
	local function join(sheet, at, o)
		local a = actor(sheet, 3)
		a.offset, a.at = #scene.shapes, at
		for k, v in o or {} do
			a[k] = v
		end
		for _, shape in a.shapes do
			table.insert(scene.shapes, shape)
		end
		a.pose:play("idle", { fade = 0 })
		table.insert(cast, a)
		return a
	end
	local function has(folder, name)
		local f = sim.game:GetService("ReplicatedStorage").Shared.Looks:FindFirstChild(folder)
		return f ~= nil and f:FindFirstChild(name) ~= nil
	end
	local player = join(sim:need("ReplicatedStorage/Shared/Kit/Standin")(color.main), CFrame.new(0, 0, 0), { power = 0 })
	local beastId = if Content.beast[group] then group else (if has("Beasts", "puddle") then "puddle" else nil)
	local bookId = "tideAtlas"
	for _, book in Content.books do
		if book.element == color.id and has("Grimoires", book.id) then
			bookId = book.id
		end
	end
	local source
	local foe = Content.boss[group] ~= nil or Content.knight[group] ~= nil or string.find(id, "%.wild") ~= nil
	local clip = if attack then (attack.clip or string.split(id, ".")[2]) else "idle"
	if clip == "basic" and Content.beast[group] then
		clip = "attack"
	end
	if foe then
		-- it stands at the origin and attacks away from it; the player is what it aims at
		player.at = CFrame.new(to) * CFrame.Angles(0, math.pi, 0)
		if attack and (attack.shape == "ring" or attack.shape == "orbit" or attack.shape == "sweep") then
			player.at = CFrame.new(0, 0, -far * 0.7) * CFrame.Angles(0, math.pi, 0)
		end
		local folder = if Content.boss[group] then "Bosses" elseif Content.knight[group] then "Knights" else "Beasts"
		if has(folder, group) then
			source = join(sheetOf(if folder == "Bosses" then "boss" elseif folder == "Knights" then "knight" else "beast", group), CFrame.new(), { power = 1 })
		end
	else
		if beastId and has("Beasts", beastId) then
			local b = join(sheetOf("beast", beastId), CFrame.new(-6.2, 0, -0.6), { power = 1 })
			if beastId == group then
				source = b
			end
		end
		if has("Grimoires", bookId) then
			-- pages toward the player, on the right
			local book = join(sheetOf("book", bookId), CFrame.new(2.7, 3.1, -1.7) * CFrame.Angles(0, math.rad(-8), 0) * CFrame.Angles(math.rad(-16), 0, 0), { power = 1 })
			if beastId ~= group then
				source = book
			end
		end
		if has("Knights", "ringer") then
			local sheet = sheetOf("knight", "ringer")
			for i, at in { V(0, 0, 0), V(-5.5, 0, 2.4), V(5, 0, 3.6), V(-2.6, 0, -4.4) } do
				join(sheet, CFrame.new(to + at) * CFrame.Angles(0, math.pi + (i - 2) * 0.12, 0), { drained = true, power = 0.3, enemy = i })
			end
		end
	end
	if source and source.sheet.clips[clip] then
		local def = source.sheet.clips[clip]
		source.pose:play(clip, { speed = if def.hit and first > 0.05 then math.clamp(def.hit / first, 0.35, 3) else 1 })
	end
	if player.sheet.clips.cast and not foe then
		player.pose:play("cast")
	end
	local where = if source then (source.sheet.sockets.Mouth and "Mouth" or "Hand") else nil
	if source then
		c.root = if source.sheet.info.floats then player.at else CFrame.new(source.at.X, 0, source.at.Z) * CFrame.Angles(0, select(2, source.at:ToOrientation()), 0)
		c.socket = function(name)
			return source.pose:socket(name)
		end
		c.bone = function(name)
			return source.pose:bone(name)
		end
	else
		c.socket = function()
			return c.from
		end
		c.bone = c.socket
	end

	local stage = effect.scene
	local cam = { p = { 17, 10, 11 }, l = { -1, 2.8, -far * 0.52 }, f = 47 }
	if foe then
		cam = { p = { 17, 11, 6 }, l = { 0, 3, -far * 0.4 }, f = 52 }
	end
	if attack and (attack.radius or 0) >= 14 or (attack and (attack.range or 0) >= 60) then
		cam = { p = { 24, 17, 12 }, l = { 0, 2, -far * 0.6 }, f = 56 }
	end
	local film = string.sub(what, 1, 4) == "film"
	local n = if film then math.ceil((length + 0.3) * 24) else 8
	scene.fps = 24
	scene.size = if film then { 854, 480 } else { 600, 400 }
	if film then
		scene.cells = nil
	end
	local most, last = 0, 0
	local landed = {}
	for i = 0, n - 1 do
		local t = if film then i / 24 else (i + 0.35) / n * length
		local dt = t - last
		last = t
		local f = newFrame()
		local rec = Recorder.new(false)
		for _, a in cast do
			local at = a.at
			if a.enemy then
				for k, hit in hits do
					local near = (at.Position - hit.at).Magnitude < math.max(attack and attack.radius or 0, 3) or #hits == 1 and a.enemy == 1 or (attack and attack.shape == "line")
					if t >= hit.t and near and not landed[a.enemy .. "/" .. k] then
						landed[a.enemy .. "/" .. k] = true
						a.pose:play("hurt")
						a.pose:shove(0, -1, 5)
					end
				end
				if attack and (attack.lift or group == "puddle" and attack.stun) and a.enemy == 1 then
					at = CFrame.new(0, E.lift(t - first, attack.stun, attack.lift or 4.5), 0) * at
				end
			end
			if not stage or not a.enemy or true then
				local steps = math.max(1, math.ceil(dt * 30))
				for _ = 1, steps do
					a.pose:update(at, dt / steps)
				end
			end
			capture(a, f, a.offset, a.drained, rec, a.power)
		end
		local models = #rec.list
		if source and where then
			c.from = source.pose:socket(where)
		end
		if t <= length then
			local d = Kit.Draw.new(rec)
			d.eye = CFrame.lookAt(V(cam.p[1], cam.p[2], cam.p[3]), V(cam.l[1], cam.l[2], cam.l[3]))
			effect.draw(d, t, c)
		end
		most = math.max(most, #rec.list - models)
		f.fx = rec.list
		f.cam = cam
		table.insert(scene.frames, f)
		if not film then
			table.insert(scene.cells, { frame = i, cam = cam, label = string.format("%s %.2fs", id, t) })
		end
	end
	local rec = Recorder.new(true)
	effect.draw(Kit.Draw.new(rec), first + 0.05, c)
	print(string.format("%s: %.2f s long, first hit at %.2f, at most %d pieces at once (%d on weak phones)", id, length, first, most, #rec.list))
end
fs.writeFile(output, serde.encode("json", scene))
