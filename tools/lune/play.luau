--!nocheck
-- Shows a creature using its attacks: model, clip and effect together, with a player and enemies for size.
-- Ultimates are filmed through their own scene camera. Used by tools/play.sh.
--   lune run tools/lune/play -- <attack id> <stills|film|big|clip:name|lineup> <scene.json>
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
local id, what, output, extra = args[1], args[2], args[3], args[4]
local sim = Sim.new("dist/look.rbxl", { quiet = false })
local Shared = "ReplicatedStorage/Shared/"
local Kit = sim:need(Shared .. "Kit")
local Content = sim:need(Shared .. "Content")
local owner = string.split(id, ".")[1]
local slot = string.split(id, ".")[2]

local function hex(c)
	return "#" .. c:ToHex()
end
local function round(n)
	return math.floor(n * 1000 + 0.5) / 1000
end
-- place of a part as twelve numbers, blown up by scale
local function cfList(cf, into, scale)
	local list = into or {}
	for i, n in { cf:GetComponents() } do
		table.insert(list, round(if i > 3 and scale then n * scale else n))
	end
	return list
end

local Recorder = {}
Recorder.__index = Recorder
-- at and scale move everything that is drawn: auras are drawn small and blown up with the model
function Recorder.new(low, at, scale)
	return setmetatable({ list = {}, low = low == true, at = at, scale = scale or 1 }, Recorder)
end
function Recorder:put(cf)
	if not self.at then
		return cf
	end
	return self.at * (CFrame.new(cf.Position * self.scale) * (cf - cf.Position))
end
function Recorder:shape(k, cf, size, color, alpha, mat)
	local s = self.scale
	table.insert(self.list, { k = k, p = cfList(self:put(cf)), s = { round(size.X * s), round(size.Y * s), round(size.Z * s) }, c = hex(color), a = round(alpha), m = mat })
end
function Recorder:post(cf, width, height, color, alpha, mat)
	local s = self.scale
	table.insert(self.list, { k = "cyl", p = cfList(self:put(cf)), s = { round(width * s), round(height * s), round(width * s) }, c = hex(color), a = round(alpha), m = mat })
end
function Recorder:cone(cf, radius, height, color, alpha)
	local s = self.scale
	table.insert(self.list, { k = "cone", p = cfList(self:put(cf)), s = { round(radius * s), round(height * s), round(radius * s) }, c = hex(color), a = round(alpha), m = "neon" })
end
function Recorder:ring(cf, radius, inner, color, alpha, arc)
	table.insert(self.list, { k = "ring", p = cfList(self:put(cf)), r = round(radius * self.scale), i = round(inner), c = hex(color), a = round(alpha), arc = math.floor(arc) })
end
function Recorder:sheet(cf, width, height, colors, alpha, from, to)
	local list = {}
	for i, c in colors do
		list[i] = hex(c)
	end
	table.insert(self.list, { k = "sheet", p = cfList(cf), w = round(width), h = round(height), g = list, a = round(alpha), y0 = round(from), y1 = round(to) })
end
function Recorder:light(at, color, range, power)
	local p = self:put(CFrame.new(at)).Position
	table.insert(self.list, { k = "light", p = { round(p.X), round(p.Y), round(p.Z) }, c = hex(color), r = range * self.scale, power = power })
end

local GROUPS = { Beasts = Content.beasts, Bosses = true, Knights = true }
local function findLook(name)
	local looks = sim.game:GetService("ReplicatedStorage").Shared.Looks
	for group in GROUPS do
		local folder = looks:FindFirstChild(group)
		local module = folder and folder:FindFirstChild(name)
		if module then
			return module
		end
	end
	error(`there is no look file for {name}`)
end
local function sheetOf(name)
	local s = Kit.Sheet.new(name)
	sim:need(findLook(name))(s)
	return s:finish()
end

local function actor(sheet, detail, into, drained)
	local map, first = {}, #into
	for i, s in sheet.shapes do
		if s.d <= detail and s.on ~= (if drained then "full" else "drained") then
			local color = sheet.colors[s.color] or Color3.fromHex(s.color)
			if drained and s.mat ~= "neon" then
				color = sheet.blank[s.color] or Kit.Sheet.drain(color)
			end
			table.insert(into, { k = s.kind, s = { s.size.X, s.size.Y, s.size.Z }, c = hex(color), m = s.mat, a = s.a, o = if s.line then 1 else 0 })
			table.insert(map, i)
		end
	end
	return { sheet = sheet, pose = Kit.Pose.new(sheet), map = map, first = first, drained = drained }
end
-- a: actor posed at the origin, shown at `at` blown up by `scale`
local function capture(a, frame, at, scale, power, low)
	local sheet, pose = a.sheet, a.pose
	if a.trails and #sheet.trails > 0 and scale > 0.001 then
		local rec = Recorder.new(false)
		local own = pose.slashes
		pose.slashes = a.trails
		pose:ribbons(Kit.Draw.new(rec), function(name)
			return sheet.colors[name] or Color3.fromHex(name)
		end)
		pose.slashes = own
		for _, item in rec.list do
			table.insert(frame.fx, item)
		end
	end
	for n, i in a.map do
		local s = sheet.shapes[i]
		local cf = pose.world[s.bone] * s.offset
		cfList(at * (CFrame.new(cf.Position * scale) * (cf - cf.Position)), frame.m, scale)
		if not pose:sees(s, not a.drained) or scale <= 0.001 then
			table.insert(frame.hide, a.first + n - 1)
		end
	end
	if scale > 0.001 and power > 0 then
		local rec = Recorder.new(low, at, scale)
		local d = Kit.Draw.new(rec)
		local spot = pose.root
		local c = pose:context(CFrame.new(spot.X, 0, spot.Z) * (spot - spot.Position), power, low)
		if sheet.info.floats then
			c.root = spot
		end
		for _, fn in sheet.auras do
			fn(d, pose.clock, c)
		end
		for _, item in rec.list do
			table.insert(frame.fx, item)
		end
	end
end
local function newFrame()
	return { m = {}, hide = {}, col = {}, fx = {} }
end

local ENV = {
	sky = { "#3a3160", "#e7a873", "#4a3f58" }, ambient = "#d8d4ff", ground = "#8d7a86", ambientPower = 1.35,
	sun = "#ffe3bd", sunPower = 2.5, sunDir = { 0.45, 0.85, -0.65 }, floor = { r = 90, color = "#a8a08c" }, shadow = 46, bloom = 0.5,
}
local scene = { size = { 720, 405 }, env = ENV, shapes = {}, frames = {}, cells = {}, columns = 4, fps = 24, world = {} }

local function dummy(at, tall, colorHex, into)
	table.insert(into, { k = "ball", s = { 1.8, tall * 0.7, 1.5 }, p = cfList(CFrame.new(at + Vector3.new(0, tall * 0.36, 0))), c = colorHex, m = "smooth", a = 1 })
	table.insert(into, { k = "ball", s = { 1.8, 1.8, 1.8 }, p = cfList(CFrame.new(at + Vector3.new(0, tall * 0.82, 0))), c = colorHex, m = "smooth", a = 1 })
end
local function vec(v)
	return { round(v.X), round(v.Y), round(v.Z) }
end
local function report(sheet)
	local count, names = { 0, 0, 0 }, {}
	for _, s in sheet.shapes do
		count[s.d] += 1
	end
	for n in sheet.clips do
		table.insert(names, n)
	end
	table.sort(names)
	print(string.format("%s: %.1f studs tall, %d parts (%d on weak phones), %d bones, clips: %s", sheet.id, sheet.height, #sheet.shapes, count[1], #sheet.names, table.concat(names, " ")))
end

local function orbit(angle, up, radius, look, fov)
	local a = math.rad(angle)
	return { p = { math.sin(a) * radius, up, -math.cos(a) * radius }, l = look, f = fov or 32 }
end

if what == "big" then
	-- large stills: face, front three quarters, side, the way the player sees it, and from above
	local sheet = sheetOf(owner)
	report(sheet)
	local a = actor(sheet, if extra == "light" then 1 else 3, scene.shapes)
	scene.size = { 760, 640 }
	scene.columns = 3
	scene.env.floor.r = 14
	scene.env.shadow = 12
	a.pose:play("idle", { fade = 0 })
	for _ = 1, 24 do
		a.pose:update(CFrame.new(), 1 / 30)
	end
	local f = newFrame()
	capture(a, f, CFrame.new(), 1, 1, false)
	table.insert(scene.frames, f)
	local h, r = sheet.height, math.max(sheet.height, sheet.radius * 1.8)
	local mid = { 0, h * 0.47, 0 }
	for _, v in {
		{ "front, three quarters", orbit(32, h * 0.75, r * 2.05, mid) },
		{ "face", orbit(12, h * 0.62, r * 1.7, { 0, h * 0.52, 0 }) },
		{ "side", orbit(90, h * 0.55, r * 2.05, mid) },
		{ "as the player sees it", orbit(200, h * 1.7, r * 2.2, mid) },
		{ "back", orbit(150, h * 0.8, r * 2.05, mid) },
		{ "from above", orbit(-40, h * 2.3, r * 1.5, mid, 34) },
	} do
		table.insert(scene.cells, { frame = 0, cam = v[2], label = v[1] })
	end
elseif string.sub(what, 1, 5) == "clip:" then
	-- twelve frames of one clip; extra = angle of the camera
	local name = string.sub(what, 6)
	local sheet = sheetOf(owner)
	local clip = assert(sheet.clips[name], `no clip called {name}`)
	local a = actor(sheet, 3, scene.shapes)
	scene.size = { 460, 400 }
	scene.env.floor.r = 40
	scene.env.shadow = 14
	a.pose:play("idle", { fade = 0 })
	for _ = 1, 20 do
		a.pose:update(CFrame.new(), 1 / 30)
	end
	a.pose:play(name)
	local n, gone = 12, 0
	local length = clip.length
	local h, r = sheet.height, math.max(sheet.height, sheet.radius * 1.8)
	for i = 0, n - 1 do
		local f = newFrame()
		local at = CFrame.new(0, 0, if name == "walk" then -gone * 9 else 0)
		-- pose in the world, so tails and cloaks feel the movement
		capture(a, f, CFrame.new(), 1, 1, false)
		table.insert(scene.frames, f)
		local cam = orbit(tonumber(extra) or 40, h * 0.8, r * 2.35, { 0, h * 0.5, at.Z }, 36)
		cam.p[3] += at.Z
		table.insert(scene.cells, { frame = i, cam = cam, label = string.format("%s %.2f%s", name, gone, if clip.hit and math.abs(gone - clip.hit) < length / n / 2 then " HIT" else "") })
		local step = length / (n - (if clip.loop then 0 else 1))
		for _ = 1, 6 do
			gone += step / 6
			a.pose:update(CFrame.new(0, 0, if name == "walk" then -gone * 9 else 0), step / 6)
		end
	end
elseif what == "moves" then
	-- every clip in one picture, eight frames a row
	local sheet = sheetOf(owner)
	report(sheet)
	local a = actor(sheet, 3, scene.shapes)
	scene.size = { 300, 262 }
	scene.columns = 8
	scene.env.floor.r = 40
	scene.env.shadow = 14
	local h, r = sheet.height, math.max(sheet.height, sheet.radius * 1.8)
	for _, name in if extra and extra ~= "" then string.split(extra, ",") else { "idle", "walk", "attack", "special", "ultimate", "appear", "fall", "happy" } do
		local clip = sheet.clips[name]
		a.pose = Kit.Pose.new(sheet)
		a.pose.big = name == "ultimate"
		a.pose:play("idle", { fade = 0 })
		a.pose:update(CFrame.new(), 1 / 30)
		a.pose:play(name, { fade = 0 })
		local n, gone = 8, 0
		-- the last row of a long clip starts a little in, so the hit is always a frame
		for i = 0, n - 1 do
			local f = newFrame()
			local z = if name == "walk" then -gone * 5 else 0
			capture(a, f, CFrame.new(), 1, 1, false)
			table.insert(scene.frames, f)
			local cam = orbit(52, h * 0.8, r * 2.5, { 0, h * 0.5, z }, 38)
			cam.p[3] += z
			table.insert(scene.cells, { frame = #scene.frames - 1, cam = cam, label = string.format("%s %.2f", name, gone) })
			local want = clip.length * (i + 1) / (n - (if clip.loop then 0 else 1))
			if clip.hit and i < n - 1 then
				-- four frames up to the hit, the rest after it
				want = if i + 1 <= 4 then clip.hit * (i + 1) / 4 else clip.hit + (clip.length - clip.hit) * (i - 3) / (n - 5)
			end
			local step = (want - gone) / 6
			for _ = 1, 6 do
				gone += step
				a.pose:update(CFrame.new(0, 0, if name == "walk" then -gone * 5 else 0), step)
			end
		end
	end
elseif what == "lineup" then
	scene.size = { 1600, 620 }
	scene.columns = 1
	scene.env.floor.r = 90
	scene.env.shadow = 34
	local f = newFrame()
	local list = {}
	for _, b in Content.beasts do
		if pcall(findLook, b.id) then
			table.insert(list, b.id)
		end
	end
	for i, name in list do
		local sheet = sheetOf(name)
		report(sheet)
		local a = actor(sheet, 3, scene.shapes)
		a.pose:play("idle", { fade = 0 })
		for _ = 1, 24 do
			a.pose:update(CFrame.new(), 1 / 30)
		end
		capture(a, f, CFrame.new((i - (#list + 1) / 2) * 9.5, 0, math.abs(i - (#list + 1) / 2) * -0.8) * CFrame.Angles(0, math.rad(-18 + 3 * i), 0), 1, 1, false)
	end
	table.insert(scene.frames, f)
	table.insert(scene.cells, { frame = 0, cam = { p = { 0, 9, -9.5 * #list * 0.9 - 14 }, l = { 0, 3, 0 }, f = 40 }, label = "" })
	table.insert(scene.cells, { frame = 0, cam = { p = { 0, 14, 9.5 * #list * 0.9 + 14 }, l = { 0, 2.5, 0 }, f = 40 }, label = "from behind" })
else
	-- a staged fight: the player, the beast and wiped knights to hit.
	--   amberhorn.special          one attack
	--   amberhorn fight            everything it can do in one film, ending with the cutscene
	local E = Kit.Ease
	local beast = Content.beast[owner]
	local color = Content.element[beast.element]
	local pack = sim:need(sim.game:GetService("StarterPlayer").StarterPlayerScripts.Client.Fx.Beasts:FindFirstChild(owner))
	local sheet = sheetOf(owner)
	report(sheet)
	local film = what == "film" or what == "fight"
	local wild = slot and string.sub(slot, 1, 4) == "wild"
	local floats = sheet.info.floats or 0
	local a = actor(sheet, 3, scene.shapes)
	local player = actor(sim:need(Shared .. "Kit/Standin")(color.main), 3, scene.shapes)
	local MID = CFrame.new(0, 0, if slot == "ultimate" then -30 else -20)
	local playerAt = CFrame.new()
	local home = CFrame.new(-6, 0, 1.5)
	local foes = {}
	if wild then
		home = MID * CFrame.Angles(0, math.pi, 0)
	else
		local ringer = sheetOf("ringer")
		for i, at in { { 0, 0 }, { -6.5, 2.5 }, { 6.5, 3 }, { -8, -7 }, { 8.5, -8 }, { 0.5, -11 } } do
			local one = actor(ringer, 1, scene.shapes, true)
			one.at = MID * CFrame.new(at[1], 0, at[2]) * CFrame.Angles(0, math.pi + (i - 3) * 0.12, 0)
			one.up, one.time = 0, 0
			one.pose:play("idle", { fade = 0 })
			table.insert(foes, one)
		end
	end
	a.trails = {}
	a.pose:play("idle", { fade = 0 })
	player.pose:play("idle", { fade = 0 })
	for _ = 1, 12 do
		a.pose:update(CFrame.new(0, floats, 0), 1 / 30)
		player.pose:update(playerAt, 1 / 30)
		for _, one in foes do
			one.pose:update(one.at, 1 / 30)
		end
	end

	-- where the beast is, and how it got there
	local place, scale, last = home, 1, home
	local function live(cf)
		return place * (CFrame.new(cf.Position * scale) * (cf - cf.Position))
	end
	-- the model is posed where it stands, so tails feel the movement; the parts are then read back from there
	local function pose(dt)
		local steps = math.max(1, math.ceil(dt * 40))
		for i = 1, steps do
			a.pose:update(CFrame.new(0, floats, 0), dt / steps)
			-- slashes stay in the world while the beast moves on
			local go = last:Lerp(place, i / steps)
			for k, list in a.pose.slashes do
				local mine = a.trails[k] or {}
				a.trails[k] = mine
				local new = list[#list]
				if new and mine[#mine] ~= nil and mine[#mine].src == new or not new then
					continue
				end
				table.insert(mine, { src = new, a = go * (new.a * scale), b = go * (new.b * scale), at = new.at, heat = new.heat })
				while #mine > 12 or (mine[1] and a.pose.clock - mine[1].at > 0.15) do
					table.remove(mine, 1)
				end
			end
		end
		last = place
	end

	local segments = {}
	if what == "fight" then
		for _, name in if extra and extra ~= "" then string.split(extra, ",") else { "fight:2.6", "basic", "fight:1.5", "basic", "fight:1.5", "special", "fight:2.2", "basic", "fight:0.8", "ultimate" } do
			local pair = string.split(name, ":")
			table.insert(segments, { slot = pair[1], time = tonumber(pair[2]) })
		end
	else
		table.insert(segments, { slot = slot })
	end
	scene.size = if film then { 854, 480 } else { 640, 360 }
	if film then
		scene.cells = nil
	end
	local now, fighting = 0, 0
	local cam = if wild then { p = { 10, 13, 13 }, l = { -1, 2, -11 }, f = 58 } elseif film then { p = { 9, 7, 5.5 }, l = { -1.5, 2.2, -15.5 }, f = 52 } else { p = { 13, 8.5, -2 }, l = { -2, 2.6, -16.5 }, f = 56 }
	local blendFrom, blendAt = home, -9
	local function fightPlace(t)
		local fight = pack[owner .. ".fight"]
		local to = if not (fight and fight.move) then home else fight.move(t, { home = home, root = home, target = function()
			return foes[1] and foes[1].at.Position or Vector3.zero
		end, low = false, seed = 3 })
		return to
	end
	local function walkOf(dt, from, to)
		local gone = (Vector3.new(to.X, 0, to.Z) - Vector3.new(from.X, 0, from.Z)).Magnitude / math.max(dt, 1e-3)
		if gone > 2 then
			a.pose:play("walk", { speed = math.clamp(gone / 9, 0.6, 2.4), fade = 0.12 })
		else
			a.pose:play("idle", { fade = 0.2 })
		end
	end
	local function hurtFoes(hit, attack, k, slotName, since)
		local power = Kit.Feel.power(attack, false, since)
		for i, one in foes do
			local gap = (one.at.Position - hit.at).Magnitude
			local wide = if slotName == "ultimate" then 99 else (attack.radius or 0)
			if attack.shape == "ring" or attack.shape == "zone" or attack.shape == "fan" or attack.shape == "line" then
				wide = 99
			end
			if gap <= math.max(wide, 2.5) then
				local blow = Kit.Feel.blow(power, one.sheet.height, false)
				local away = Vector3.new(one.at.X - place.X, 0, one.at.Z - place.Z)
				away = if away.Magnitude > 0.1 then away.Unit else Vector3.new(0, 0, -1)
				one.pose:freeze(blow.stop, blow.shake)
				if attack.lift then
					one.up, one.time, one.high = now, attack.stun or 1, attack.lift
					one.pose:play("hurt")
				elseif blow.height > 0 then
					one.pose:launch(away, blow.height, blow.time, blow.rest, blow.flips)
					one.pose:play("hurt")
				else
					one.pose:play("hurt")
					one.pose:shove(away.X, away.Z, 6 * power)
					one.push = { dir = away, far = blow.knock, at = now }
				end
				a.pose:freeze(blow.stop * 0.8, blow.shake * 0.5)
			end
		end
	end
	local function pushed(one)
		local up = if one.high then E.lift(now - one.up, one.time, one.high) else 0
		local p = one.push
		local far = if p then p.far * E.outCubic(E.at(now, p.at, p.at + 0.22)) * (1 - E.smooth(E.at(now, p.at + 0.7, p.at + 1.5))) else 0
		return if p then CFrame.new(p.dir * far + Vector3.new(0, up, 0)) else CFrame.new(0, up, 0)
	end

	local function record(camNow, label, dim, effect, t, c, low)
		local f = newFrame()
		capture(a, f, place, scale, 1, false)
		capture(player, f, playerAt, 1, 0, true)
		for _, one in foes do
			capture(one, f, pushed(one), 1, 0, true)
		end
		if effect then
			local rec = Recorder.new(low)
			effect.draw(Kit.Draw.new(rec), t, c)
			for _, item in rec.list do
				table.insert(f.fx, item)
			end
			c.most = math.max(c.most or 0, #rec.list)
		end
		if dim and dim > 0.01 then
			f.dim = round(dim)
		end
		f.cam = camNow
		table.insert(scene.frames, f)
		if scene.cells then
			table.insert(scene.cells, { frame = #scene.frames - 1, cam = camNow, label = label })
		end
	end
	local function stepAll(dt)
		pose(dt)
		player.pose:update(playerAt, dt)
		for _, one in foes do
			one.pose:update(one.at, dt)
		end
		now += dt
	end

	local FPS = 24
	for _, seg in segments do
		if seg.slot == "fight" or seg.slot == "idle" then
			local begin = now
			local from, start = place, now
			for _ = 1, math.floor(seg.time * FPS) do
				local dt = 1 / FPS
				local to = if seg.slot == "idle" then home else fightPlace(fighting)
				local before = place
				place = from:Lerp(to, E.smooth(E.at(now, start, start + 0.4)))
				walkOf(dt, before.Position, place.Position)
				record(cam, "fight")
				stepAll(dt)
				fighting += dt
			end
		else
			local full = owner .. "." .. seg.slot
			local attack = assert(Content.attack[full], `no attack called {full}`)
			local effect = assert(pack[full], `no effect called {full}`)
			local name = attack.clip or (if seg.slot == "basic" then "attack" else seg.slot)
			local clip = assert(sheet.clips[name], `no clip called {name}`)
			local root = place
			local to = if wild then Vector3.new(0, 0, 0) else MID.Position
			if seg.slot ~= "ultimate" and not wild then
				root = CFrame.lookAt(root.Position, Vector3.new(to.X, root.Y, to.Z))
			end
			if seg.slot == "ultimate" then
				root = playerAt
			end
			local first = attack.warn or (if seg.slot == "basic" then 0.55 elseif owner == "candlehorn" or owner == "stillwing" then 0.7 else 0.8)
			if seg.slot == "ultimate" then
				first = effect.hit
			end
			local hits, spots = {}, {}
			local n = attack.count or (if attack.time and attack.gap then math.floor(attack.time / attack.gap) else 1)
			for i = 1, n do
				local at = to
				if attack.shape == "rain" or attack.shape == "flood" then
					local r = (if attack.shape == "flood" then 26 else math.min(attack.range or 14, 22)) * math.sqrt(E.rand(i * 3.3))
					at = to + Vector3.new(math.cos(i * 2.4) * r, 0, math.sin(i * 2.4) * r)
				elseif (attack.shape == "chain" or attack.shape == "bolt") and #foes > 0 then
					at = foes[(i - 1) % #foes + 1].at.Position
				end
				table.insert(spots, at)
				hits[i] = { t = first + (i - 1) * (attack.gap or 0), at = at, big = false }
			end
			if seg.slot == "ultimate" then
				hits = {}
				for i, one in foes do
					hits[i] = { t = first, at = one.at.Position, big = true }
				end
			end
			local c = {
				attack = attack, color = color, element = color, root = root, home = home, to = to, hits = hits, hit = first, spots = spots, seed = 3, power = 1,
				mine = true, low = false, calm = false, player = playerAt,
				target = function()
					local one = foes[1]
					if not one then
						return to
					end
					return one.at.Position + Vector3.new(0, if one.high then E.lift(now - one.up, one.time, one.high) else 0, 0)
				end,
				bone = function(b)
					return live(a.pose:bone(b))
				end,
				socket = function(b)
					return live(a.pose:socket(b))
				end,
			}
			local length = if type(effect.length) == "function" then effect.length(c) else effect.length
			local count = if film then math.ceil(length * FPS) else 12
			local dt = if film then 1 / FPS else length / (count - 0.5)
			local before = place
			place = root
			a.pose.big = seg.slot == "ultimate"
			a.pose:play(name, { hit = first, fade = if seg.slot == "ultimate" then 0 else nil })
			player.pose:play("cast")
			local done = {}
			local lastMove, movedUntil = place, 0
			for i = 0, count - 1 do
				local t = i * dt
				if effect.scene and effect.scene.beast then
					local at, big = effect.scene.beast(t, c)
					place, scale = at or place, if at then big or 1 else 0
				else
					local was = place
					local at = effect.move and effect.move(t, c)
					if at then
						place, lastMove, movedUntil = at, at, t
					elseif wild and attack.shape == "charge" then
						-- the server moves a wild beast along its charge
						local pass = attack.gap or 9
						local k = math.clamp(math.floor((t - first) / pass), 0, (attack.count or 1) - 1)
						local go = E.at(t - first - k * pass, 0, 0.42)
						place = root * CFrame.new(0, 0, -(attack.range or 30) * (if k % 2 == 0 then go else 1 - go))
						if k % 2 == 1 then
							place *= CFrame.Angles(0, math.pi, 0)
						end
					elseif effect.move then
						place = lastMove:Lerp(fightPlace(fighting), E.smooth(E.at(t, movedUntil, movedUntil + 0.3)))
					end
					if t > 0 then
						walkOf(dt, was.Position, place.Position)
					end
				end
				c.from = if sheet.sockets.Fire then c.socket("Fire") else c.socket("Mouth")
				for k, hit in hits do
					if t >= hit.t and not done[k] then
						done[k] = true
						if not wild then
							hurtFoes(hit, attack, k, seg.slot, hit.t - first)
						end
					end
				end
				local camNow, dim = cam, 0
				if effect.scene then
					local eye, look, fov, roll = effect.scene.camera(t, c)
					camNow = { p = vec(eye), l = vec(look), f = fov or 60, roll = roll }
					dim = if effect.scene.dim then effect.scene.dim(t, c) else 0
				end
				c.eye = CFrame.lookAt(Vector3.new(camNow.p[1], camNow.p[2], camNow.p[3]), Vector3.new(camNow.l[1], camNow.l[2], camNow.l[3]))
				record(camNow, string.format("%s %.2f%s", seg.slot, t, if math.abs(t - first) <= dt / 2 then " HIT" else ""), dim, effect, t, c)
				if film then
					for _, cue in effect.cues or {} do
						local at = if cue[1] == "hit" then first else cue[1]
						if type(at) == "number" and t >= at and t - dt < at then
							local held = scene.frames[#scene.frames]
							if cue[2] == "impact" then
								local ink = table.clone(held)
								ink.ink = true
								table.insert(scene.frames, ink)
							elseif cue[2] == "stop" then
								for _ = 1, math.max(1, math.floor(cue[3] * FPS + 0.5)) do
									table.insert(scene.frames, held)
								end
							end
						end
					end
				end
				stepAll(dt)
				if not effect.scene then
					fighting += dt
				end
			end
			local rec = Recorder.new(true)
			c.low = true
			effect.draw(Kit.Draw.new(rec), first + 0.05, c)
			print(string.format("%s: %.2f s long, first hit at %.2f, at most %d pieces at once (%d on weak phones)", full, length, first, c.most or 0, #rec.list))
			if effect.scene then
				place, scale, a.pose.big = home, 1, false
			end
		end
	end
end
fs.writeFile(output, serde.encode("json", scene))
