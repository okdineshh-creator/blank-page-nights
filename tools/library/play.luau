--!nocheck
-- Plays the real summon show without Roblox and writes what is on stage to a scene file for view.js.
--   lune run tools/library/play -- <plan.json> <scene.json>
-- plan = { win = { kind, id, isNew, star, rank, devil } or items = { several of them }, loot = { "gem", "horn" }, luck, sure = "S", source, device, bright, short, calm, low, size = {w,h}, fps, taps = seconds between taps,
--          forge = first long usual quick (first = four bowls and nothing goes on by itself; opens = seconds of the two taps on the lid), lean = element, factor = 1.1, errors = { seconds off for each blow }, pump = seconds between two breaths, still = nobody taps,
--          calls = { { 0.4, "lift", 2 }, { 0.7, "move", 0.5, 0.4 }, ... } starts with the open forge: what the screens do to its handle (Handle.luau) and when,
--                  places as shares of the screen. { 6, "reveal" } lights the fire; without it that happens 0.25 s after { t, "strain", 1 },
--          like = { "deadweight", "naberius", "Deadweight", "its title", "earth" } shows a devil that is not built yet in the body of another one,
--          open = { "deadweight" } switches on devils that are finished, but still off in Content/Ten,
--          count = { before = 7, after = 6, most = 10 } the counter in the corner (the game shows none since beasts are forged),
--          sounds = a file for everything that is heard: mix.py lays it under the film,
--          studio = true draws it as Studio should show it (Canvas.luau works that out). Without it the picture is the plan that Studio has to match,
--          from, to, wipe = strokes of ink at both ends, hold = seconds on the last card, listAt = when the page turns: a devil's grimoire, then the list (film; fps must divide 60) or shots = { { at = seconds, label } } (stills) }
local fs = require("@lune/fs")
local process = require("@lune/process")
local serde = require("@lune/serde")
local roblox = require("@lune/roblox")
local Sim = require("../lune/sim")
local CFrame, Vector3, Color3 = roblox.CFrame, roblox.Vector3, roblox.Color3

local args = { table.unpack(process.args) }
if args[1] == "--" then
	table.remove(args, 1)
end
local plan = serde.decode("json", fs.readFile(args[1]))
local sim = Sim.new("dist/library.rbxl", { quiet = false })
for _, id in plan.open or {} do
	sim:need("ReplicatedStorage/Shared/Content/Ten/" .. id).open = true
end
local Kit = sim:need("ReplicatedStorage/Shared/Kit")
local Content = sim:need("ReplicatedStorage/Shared/Content")
if plan.like then -- a devil that has no body yet comes in that of another one
	local id, other = plan.like[1], plan.like[2]
	local row = table.clone(Content.beast[other])
	row.id, row.name, row.title, row.element = id, plan.like[3] or id, plan.like[4] or row.title, plan.like[5] or row.element
	for _, item in plan.items or {} do -- and the book beside it is its own
		if item.kind == "book" then
			local book = table.clone(Content.book[item.id])
			book.withBeast, book.element = id, row.element
			Content.book[item.id] = book
		end
	end
	Content.beast[id] = row
	local body = roblox.Instance.new("ModuleScript")
	body.Name, body.Parent = id, sim.game:GetService("ReplicatedStorage").Shared.Looks.Beasts
	sim.modules[body] = { value = sim:need("ReplicatedStorage/Shared/Looks/Beasts/" .. other) }
end
local Library = "StarterPlayer/StarterPlayerScripts/Client/Library/"
local Set = sim:need(Library .. "Set")
local Show = sim:need(Library .. "Show")
local Wins = sim:need(Library .. "Wins")
local Forge = sim:need(Library .. "Forge")
local Handle = sim:need(Library .. "Handle")
local Card = sim:need(Library .. "Card")
local Canvas = sim:need(Library .. "Canvas")
local Pieces = sim:need(Library .. "Pieces")
do -- the ink drawings on the card are the ones of the game's own pages. They only want to know how big a unit is
	local parts = sim.game:GetService("StarterPlayer"):FindFirstChild("Icon", true).Parent
	sim.modules[parts:FindFirstChild("Fit")] = { value = { unit = 1, px = function(n) return n end } }
	Pieces.signs = sim:need(parts:FindFirstChild("Icon")).marks
end

local function hex(c)
	return "#" .. c:ToHex()
end
-- plan.studio: what Studio should make of it. The colours are the ones the game really paints
local function painted(c, mat)
	return hex(if plan.studio then Canvas.paint(c, mat) else c)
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

-- draw calls as data
local Recorder = {}
Recorder.__index = Recorder
function Recorder.new(low)
	return setmetatable({ list = {}, low = low == true, lamps = {}, power = 0 }, Recorder)
end
function Recorder:shape(k, cf, size, color, alpha, mat)
	table.insert(self.list, { k = k, p = cfList(cf), s = { round(size.X), round(size.Y), round(size.Z) }, c = painted(color, mat), a = round(alpha), m = mat })
end
function Recorder:post(cf, width, height, color, alpha, mat)
	table.insert(self.list, { k = "cyl", p = cfList(cf), s = { round(width), round(height), round(width) }, c = painted(color, mat), a = round(alpha), m = mat })
end
function Recorder:cone(cf, radius, height, color, alpha)
	table.insert(self.list, { k = "cone", p = cfList(cf), s = { round(radius), round(height), round(radius) }, c = hex(color), a = round(alpha), m = if plan.studio then "flat" else "neon" })
end
function Recorder:ring(cf, radius, inner, color, alpha, arc)
	table.insert(self.list, { k = "ring", p = cfList(cf), r = round(radius), i = round(inner), c = hex(color), a = round(alpha), arc = math.floor(arc) })
end
function Recorder:sheet(cf, width, height, colors, alpha, from, to)
	-- a stack of flat boxes comes close enough
	local n = 8
	for i = 1, n do
		local f = from + (to - from) * (i - 0.5) / n
		local x = f * (#colors - 1)
		local k = math.min(math.floor(x), math.max(#colors - 2, 0))
		local color = colors[k + 1]:Lerp(colors[k + 2] or colors[k + 1], x - k)
		self:shape("box", cf * CFrame.new(0, height * (f - 0.5), 0), Vector3.new(width, height * (to - from) / n, 0.1), color, alpha, if plan.studio then "flat" else "neon")
	end
end
local function stops(colors)
	local out = {}
	for i, c in colors do
		out[i] = { round((i - 1) / math.max(1, #colors - 1)), round(c.R), round(c.G), round(c.B) }
	end
	return out
end
function Recorder:ribbon(a, bend1, bend2, b, w0, w1, colors, fade, alpha, look)
	local q, f = {}, {}
	for i, v in { a, bend1, bend2, b } do
		q[i] = { round(v.X), round(v.Y), round(v.Z) }
	end
	for i, v in fade do
		f[i] = { round((i - 1) / (#fade - 1)), round(v * alpha) }
	end
	local light = look == "soft" or look == "hard"
	table.insert(self.list, { k = "rib", q = q, w = { round(w0), round(w1) }, c = stops(colors), f = f, g = if light then 1 else 0, b = if light then 2 else 1, t = if look == "soft" or look == "dark" then "glow" else "flat" })
end
-- particles: every emitter keeps its cloud from one drawing to the next
local Emits = sim:need("ReplicatedStorage/Shared/Kit/Emits")
local pours = {} -- "name number" -> { list, carry, k, colors, big, at, size, rate }
local seed = 11
local function chance()
	seed = (seed * 16807) % 2147483647
	return seed / 2147483647
end
local function between(range)
	return if range then range[1] + (range[2] - range[1]) * chance() else 0
end
local function along(list, x, luck)
	for i = 1, #list - 1 do
		local a, b = list[i], list[i + 1]
		if x <= b[1] then
			local f = if b[1] > a[1] then (x - a[1]) / (b[1] - a[1]) else 1
			return (a[2] + (a[3] or 0) * luck) * (1 - f) + (b[2] + (b[3] or 0) * luck) * f
		end
	end
	return list[#list][2]
end
function Recorder:emit(kind, at, size, scale, amount, colors)
	local k = Emits[kind]
	if not k then
		return
	end
	local name, big = Canvas.title(kind, scale, colors or k.colors)
	self.pours = self.pours or {}
	local n = (self.pours[name] or 0) + 1
	self.pours[name] = n
	local key = name .. " " .. n
	local p = pours[key]
	if not p then
		p = { list = {}, carry = chance(), k = k, colors = colors or k.colors, big = big }
		pours[key] = p
	end
	p.at, p.size, p.rate = at, size, math.min(k.rate * amount * (if self.low then 0.5 else 1), 400)
	self.open = self.open or {}
	self.open[key] = true
end
-- time passes for all particles. rec = the drawing that was just made
local function blow(rec, dt)
	for key, p in pours do
		local k, big = p.k, p.big
		if rec.open and rec.open[key] then
			p.carry += p.rate * dt
			while p.carry >= 1 do
				p.carry -= 1
				local spin, tilt = chance() * 2 * math.pi, math.rad(k.spread) * math.sqrt(chance())
				local dir = p.at:VectorToWorldSpace(Vector3.new(math.sin(tilt) * math.cos(spin), math.cos(tilt), math.sin(tilt) * math.sin(spin)))
				local at = (p.at * CFrame.new((chance() - 0.5) * p.size.X, (chance() - 0.5) * p.size.Y, (chance() - 0.5) * p.size.Z)).Position
				table.insert(p.list, { p = at, v = dir * between(k.speed) * big, age = chance() * dt, life = between(k.life), rot = between(k.turn), spin = between(k.spin), luck = chance() * 2 - 1 })
			end
		end
		local slow, push = 2 ^ (-(k.drag or 0) * dt), (k.push or Vector3.zero) * big * dt
		for i = #p.list, 1, -1 do
			local q = p.list[i]
			q.age += dt
			if q.age >= q.life then
				p.list[i] = p.list[#p.list]
				p.list[#p.list] = nil
			else
				q.v = (q.v + push) * slow
				q.p += q.v * dt
				q.rot += q.spin * dt
			end
		end
	end
end
local function puffs(list)
	for _, p in pours do
		local k, rows = p.k, {}
		local fly = k.face == "fly"
		for _, q in p.list do
			local x = q.age / q.life
			local a, w = along(k.fade, x, 0), along(k.size, x, q.luck) * p.big
			if a > 0.01 and w > 0.01 then
				local y = x * (#p.colors - 1)
				local i = math.min(math.floor(y), math.max(0, #p.colors - 2))
				local c = p.colors[i + 1]:Lerp(p.colors[i + 2] or p.colors[i + 1], y - i)
				local row = { q.p.X, q.p.Y, q.p.Z, w, if k.tall then along(k.tall, x, 0) else 0, if fly then 0 else q.rot, c.R, c.G, c.B, a }
				if fly then
					local v = q.v.Unit
					table.insert(row, v.X)
					table.insert(row, v.Y)
					table.insert(row, v.Z)
				end
				for _, n in row do
					table.insert(rows, math.floor(n * 100 + 0.5) / 100)
				end
			end
		end
		if #rows > 0 then
			table.insert(list, { k = "par", t = k.tex, g = k.glow, b = k.bright or 1, l = k.lit or 0, z = (k.near or 0) * p.big, fly = fly, q = rows })
		end
	end
end
function Recorder:light(at, color, range, power)
	if #self.lamps < 8 then
		power = Canvas.soften(color, power)
		local lamp = { k = "light", p = { round(at.X), round(at.Y), round(at.Z) }, c = hex(if plan.studio then Canvas.tint(color) else color), r = math.min(range, 60), power = power }
		table.insert(self.lamps, lamp)
		table.insert(self.list, lamp)
		self.power += power
	end
end
-- the same limit on all lamps as in the game
function Recorder:finish()
	local level = Canvas.level(self.power)
	for _, lamp in self.lamps do
		lamp.power = round(lamp.power * level * (if plan.studio then Canvas.Lamp else 1))
	end
end

local detail = if plan.low then 1 else 3
local parts = 0
-- a rigid piece: every shape placed from the piece's own middle, plus its other coats of paint
local function rigid(sheet, coats)
	local world = {}
	for i, rest in sheet.rest do
		world[i] = if sheet.parent[i] == 0 then rest else world[sheet.parent[i]] * rest
	end
	local shapes, themes = {}, {}
	for name in coats or {} do
		themes[name] = {}
	end
	for _, s in sheet.shapes do
		if s.d <= detail then
			local color = sheet.colors[s.color] or Color3.fromHex(s.color)
			table.insert(shapes, { k = s.kind, s = { s.size.X, s.size.Y, s.size.Z }, p = cfList(world[s.bone] * s.offset), c = painted(color, s.mat), m = s.mat, a = s.a })
			for name, coat in coats or {} do
				local p = coat[s.color]
				local mat = if p and p.neon then "neon" else s.mat
				table.insert(themes[name], { painted(if p then p.color else color, mat), mat })
			end
		end
	end
	parts += #shapes
	return { shapes = shapes, themes = themes }
end

local scene = { size = plan.size or { 1218, 563 }, fps = plan.fps or 24, groups = {}, shapes = {}, frames = {}, cells = nil, columns = plan.columns or 2 }
local names = {}
local function group(name, sheet, coats)
	table.insert(scene.groups, rigid(sheet, coats))
	names[name] = #scene.groups - 1
end
local count = if plan.low then Show.RingsLow else Show.Rings
scene.rings = count
for i = 1, count do
	local far = math.abs(i - (count + 1) / 2) > (if plan.low then 1 else 2)
	group("ring" .. i, Set.ring(i, far), Set.Paints)
end
group("desk", Set.desk())
group("hall", Set.hall())
group("book", Set.book(false))
group("altar", Set.book(true), Set.BookPaints)
group("bright", Set.bright())
group("burning", Set.burning(), Set.BurnPaints)
group("forge", Set.forge(), Set.ForgePaints)
group("hammer", Set.hammer())
group("ledge", Set.ledge())
group("core", Set.core())
group("tearup", Set.tear(true))
group("teardown", Set.tear(false))
print("set parts: " .. parts)

-- things with bones: the vessel and the creature
local movers = {}
local function mover(sheet, scale)
	local k = scale or 1
	local m = { sheet = sheet, first = #scene.shapes, map = {} }
	for i, s in sheet.shapes do
		if s.d <= detail then
			local color = sheet.colors[s.color] or Color3.fromHex(s.color)
			table.insert(scene.shapes, { k = s.kind, s = { s.size.X * k, s.size.Y * k, s.size.Z * k }, c = painted(color, s.mat), m = s.mat, a = s.a, o = if s.line then 1 else 0 })
			table.insert(m.map, i)
		end
	end
	table.insert(movers, m)
	return m
end
local vessel = mover(Set.vessel())
print("vessel parts: " .. #vessel.map)
local win, gift, all = Wins.best(plan.items or { plan.win })
local function cast(who)
	local sheet = Wins.sheet(who)
	local m = mover(sheet, who.scale)
	m.win, m.pose = who, Kit.Pose.new(sheet)
	m.pose:play("idle", { fade = 0 })
	return m
end
local actor = cast(win)
local extra = if gift then cast(gift) else nil

local frame -- being filled
local pieces = {}
local cues = {}
local clock = 0
local flash
local hand = { low = plan.low == true }
function hand:ring(i, cf, paint)
	pieces["ring" .. i] = { cf = cf, paint = paint }
end
function hand:piece(name, cf, paint)
	pieces[name] = if cf then { cf = cf, paint = paint } else nil
end
function hand:vessel(root, bones)
	vessel.root, vessel.bones = root, bones
end
function hand:creature(root, colour, power, shade)
	actor.root, actor.colour, actor.power, actor.shade = root, colour, power, shade
end
function hand:gift(root, colour, power)
	if extra then
		extra.root, extra.colour, extra.power = root, colour, power
	end
end
function hand:cue(kind, a, b, c)
	table.insert(cues, { kind, a, b, c, at = clock })
	if kind == "clip" then
		actor.clip = a
	elseif kind == "giftclip" and extra then
		extra.clip = a
	elseif kind == "flash" then
		flash = { color = a, alpha = b, at = clock }
	end
end

local function hide(m)
	for k = 1, #m.map do
		table.insert(frame.hide, m.first + k - 1)
		for _, n in { 0, -999, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1 } do
			table.insert(frame.m, n)
		end
	end
end

local loot = nil
if plan.loot then
	local list = {}
	for i, id in plan.loot do
		list[i] = { id = id, n = 1 }
	end
	loot = Wins.loot(list)
end
local work = nil
if (plan.source == "forge" or win.letter) and win.kind ~= "book" and not plan.vessel then
	local list = {}
	for i, id in plan.loot or {} do
		list[i] = { id = id }
	end
	work = {
		bowls = if plan.forge == "first" then 4 else 5, kind = plan.forge or (if all then "quick" elseif plan.short then "usual" else "long"), lean = plan.lean, things = Wins.emblems(list), factor = plan.factor or 1.1,
		most = if plan.uncounted then nil else 0.25, share = nil,
	}
end
local function perform(after)
	return Show.new(hand, win, { work = work, after = after, start = if after then "heat" else plan.start, bright = plan.bright ~= false, short = plan.short == true, calm = plan.calm == true, aspect = scene.size[1] / scene.size[2], all = all, gift = gift, luck = plan.luck, sure = if plan.sure then table.find({ "F", "E", "D", "C", "B", "A", "S", "SS" }, plan.sure) else nil, loot = loot })
end
-- the open forge comes first if the plan has calls for it
local show, handle, calls
if plan.calls then
	show = Show.new(hand, win, { bright = true, short = true, calm = plan.calm == true, aspect = scene.size[1] / scene.size[2], work = { kind = "usual" }, start = "lay" })
	handle = Handle.new(function()
		return if show.phase == "lay" then show else nil
	end, function()
		return scene.size[1], scene.size[2]
	end, function() end)
	calls = table.clone(plan.calls)
else
	show = perform(nil)
end
local card = {
	sure = plan.count, again = win.kind ~= "book" and plan.again ~= false and plan.forge ~= "first", -- after the first beast the way leads to the first wall
	device = plan.device or "touch", source = plan.source or (if win.letter then "forge" elseif win.kind == "book" then "altar" else "vessel"), all = all, luck = plan.luck,
}

-- screen text as data
local Pen = {}
Pen.__index = Pen
local function pen()
	local k = math.min(scene.size[2] / 375, scene.size[1] / 667)
	return setmetatable({ list = {}, w = scene.size[1] / k, h = scene.size[2] / k, k = k, zones = {}, edge = plan.edge or 0, held = plan.held }, Pen)
end
function Pen:text(x, y, str, o)
	table.insert(self.list, { k = "text", x = round(x), y = round(y), s = str, size = round(o.size), font = o.font or "label", c = hex(o.color), a = round(o.alpha or 1), align = o.align or 0, line = o.line and hex(o.line), lw = o.width or 0, rot = o.rot or 0, wrap = o.wrap })
end
function Pen:box(x, y, w, h, color, alpha, o)
	o = o or {}
	table.insert(self.list, { k = "box", x = round(x), y = round(y), w = round(w), h = round(h), c = hex(color), a = round(alpha), rot = o.rot or 0, line = o.line and hex(o.line), lw = o.width or 0, la = round(o.lineAlpha or 1), fade = o.fade, r = o.round and round(o.round) })
end
function Pen:zone(name, x, y, w, h)
	self.zones[name] = { x, y, w, h }
end

local dt = 1 / 60
local WIPE = 0.3
local ending -- when the closing strokes of ink began
local nextTap = 0.9
local flashLeft = 0
local most, mostAt = 0, 0
local quiet = 0 -- seconds since particles last moved
local function advance()
	frame = frame or {}
	clock += dt
	while calls and calls[1] and clock >= calls[1][1] do
		local call = table.remove(calls, 1)
		local name, a, b = call[2], call[3], call[4]
		if name == "reveal" then
			show, calls = perform(show), nil
		elseif name == "move" then
			handle:move(roblox.Vector2.new(a * scene.size[1], b * scene.size[2]))
		else
			local took = handle[name](handle, a, b)
			if name == "strain" and a >= 1 and not (calls[1] and calls[1][2] == "reveal") then
				table.insert(calls, 1, { clock + 0.25, "reveal" })
			end
		end
	end
	if plan.skipAt and clock >= plan.skipAt then
		plan.skipAt = nil
		show:skip()
	end
	if not plan.short and clock >= nextTap and (show.phase == "enter" and show.t > 1.5 or show.phase == "fill") then
		show:tap()
		nextTap = clock + (plan.taps or 0.42)
	end
	local job = show.work
	if job and not plan.still then
		-- a hand that works the forge
		if show.phase == "heat" then
			local last = job.pumped[#job.pumped]
			if #job.pumped < job.kind.pumps and job.queued == 0 and (if last then show.clock - last else show.t - 0.3) >= (plan.pump or 0.36) then
				show:tap()
			end
		elseif show.phase == "strike" then
			local ring = Forge.ring(show)
			local off = (plan.errors or { 0.02, -0.1, 0.03, 0.12, 0 })[#job.struck + 1] or 0
			if ring and (ring - 1) * job.kind.pace >= off then
				show:tap()
			end
		elseif show.phase == "press" and job.press and job.press.wait then
			local tap = (plan.opens or { 1.3, 2 })[#job.press.snap + 1]
			if tap and show.t >= tap then
				show:tap()
			end
		end
	end
	show:update(dt)
	for _, who in { actor, extra } do
		local pose = who.pose
		if who.clip then
			local clip, from = Wins.clip(who.win.kind, who.clip, pose.sheet)
			if who.clip == "joy" or who.clip == "calm" then
				if clip then
					pose:play(clip, { fade = 0.2 })
				end
			else
				local fade = if who.clip == "climb" then 0 else 0.12
				pose:play("idle", { fade = fade })
				pose:play(clip, { fade = fade, from = from })
			end
			who.clip = nil
		end
		pose:update(who.root or CFrame.new(), dt)
	end
	quiet += dt
	if plan.shots and quiet > 0.065 then
		-- stills: draw in between as well, so that fire and smoke are already in the air
		local rec = Recorder.new(plan.low)
		local d = Kit.Draw.new(rec)
		d.eye = CFrame.lookAt(show.shot.pos, show.shot.look)
		show:draw(d)
		blow(rec, quiet)
		quiet = 0
	end
end

local function capture()
	frame = { m = {}, hide = {}, col = {}, g = {}, fx = nil }
	local rec = Recorder.new(plan.low)
	local d = Kit.Draw.new(rec)
	d.eye = CFrame.lookAt(show.shot.pos, show.shot.look)
	show:draw(d)
	if #rec.list > most then
		most, mostAt = #rec.list, clock
	end
	for name, i in names do
		local p = pieces[name]
		if p then
			table.insert(frame.g, { i, cfList(p.cf), p.paint })
		end
	end
	-- vessel
	if vessel.root then
		local world = {}
		local sheet = vessel.sheet
		for i, rest in sheet.rest do
			local own = vessel.bones[sheet.names[i]]
			local base = if sheet.parent[i] == 0 then vessel.root else world[sheet.parent[i]]
			world[i] = if own then base * rest * own else base * rest
		end
		for _, i in vessel.map do
			local s = sheet.shapes[i]
			cfList(world[s.bone] * s.offset, frame.m)
		end
	else
		hide(vessel)
	end
	for _, who in { actor, extra } do
		if not who.root then
			hide(who)
			continue
		end
		local pose, sheet = who.pose, who.sheet
		pose:update(who.root, 0)
		local zoom = Canvas.zoom(rec)
		zoom.at, zoom.k = who.root.Position, who.win.scale
		for n, i in who.map do
			local s = sheet.shapes[i]
			cfList(zoom:grow(pose.world[s.bone] * s.offset), frame.m)
			if not pose:sees(s, who.colour >= 0.5 or who.shade ~= nil) then
				table.insert(frame.hide, who.first + n - 1)
			end
			if who.colour < 1 and s.mat ~= "neon" then
				local full = sheet.colors[s.color] or Color3.fromHex(s.color)
				local blank = who.shade or sheet.blank[s.color] or Kit.Sheet.drain(full)
				table.insert(frame.col, { who.first + n - 1, painted(blank:Lerp(full, who.colour), s.mat) })
			end
		end
		if who.power > 0 then
			local c = pose:context(CFrame.new(who.root.X, who.root.Y, who.root.Z), who.power, plan.low == true)
			local near = Kit.Draw.new(zoom)
			near.eye = zoom:eye(d.eye)
			c.eye = near.eye
			for _, fn in sheet.auras do
				fn(near, pose.clock, c)
			end
		end
	end
	rec:finish()
	blow(rec, quiet)
	quiet = 0
	puffs(rec.list)
	frame.fx = rec.list
	local s = show.shot
	frame.cam = { p = { round(s.pos.X), round(s.pos.Y), round(s.pos.Z) }, l = { round(s.look.X), round(s.look.Y), round(s.look.Z) }, f = round(s.fov), roll = round(s.roll) }
	local m = show.mood
	local contrast, saturation = show:picture()
	frame.env = { ambient = hex(m.ambient), sun = hex(m.sun), sunPower = round(m.sunPower), back = hex(m.back), near = Show.Near, far = round(m.far), bloom = round(m.bloom), contrast = round(contrast), saturation = round(saturation), tint = hex(m.tint) }
	if plan.studio then
		scene.studio = true
		local l = Canvas.lighting(m)
		frame.env.studio = { ambient = hex(l.ambient), brightness = l.brightness, top = hex(l.top), fog = hex(l.fog), wall = hex(l.wall), bloom = l.bloom, from = l.from }
	end
	local p = pen()
	if show.phase ~= "lay" then
		Card.draw(p, show, card)
	end
	if plan.wipe then
		-- how the game opens and closes the show
		Card.wipe(p, if ending then (clock - ending) / WIPE else 1 - clock / WIPE, not ending)
	end
	frame.ui = p.list
	frame.uik = p.k
	if flash and not plan.calm and clock - flash.at < 0.32 then
		frame.flash = { hex(flash.color), round(flash.alpha * (1 - (clock - flash.at) / 0.32) ^ 2) } -- fades as in init.luau
	end
	local out = frame
	frame = nil
	return out
end

local ORDER = { "enter", "lay", "fill", "melt", "heat", "strike", "press", "hush", "split", "pull", "land", "crack", "dread", "tear", "climb", "gift", "card", "book", "list" }
-- the phase, where the card of a devil's grimoire counts as one of its own
local function now()
	return if show.phase == "card" and gift and show.front == gift then "book" else show.phase
end
if plan.shots then
	scene.cells = {}
	for _, shot in plan.shots do
		-- a shot is a time in seconds, or { phase, seconds into it }
		local guard = 0
		while guard < 60 * 60 do
			guard += 1
			if type(shot.at) == "table" then
				local want = shot.at[1]
				if want == "pump" or want == "blow" then
					local list = if not show.work then {} elseif want == "pump" then show.work.pumped else show.work.struck
					if list[shot.at[2]] and show.clock - list[shot.at[2]] >= shot.at[3] or table.find(ORDER, now()) > table.find(ORDER, "strike") then
						break
					end
				elseif want == "ring" then
					-- { "ring", blow, how far it has closed }
					if show.work and #show.work.struck == shot.at[2] - 1 and (Forge.ring(show) or 0) >= shot.at[3] or table.find(ORDER, now()) > table.find(ORDER, "strike") then
						break
					end
				elseif want == "rank" or want == "squeeze" or want == "still" then
					-- under pressure: { "rank", which, seconds later }, { "squeeze", seconds after it only goes up }, { "still", seconds after all stands still }
					local press = show.work and show.work.press
					if show.phase == "press" then
						local step, since = Forge.step(show)
						if want == "rank" then
							if step >= shot.at[2] and since >= shot.at[3] or show.t >= press.climb then
								break
							end
						elseif show.t >= press[if want == "still" then "still" else "climb"] + shot.at[2] then
							break
						end
					elseif table.find(ORDER, now()) > table.find(ORDER, "press") then
						break
					end
				elseif want == "pour" then
					if #show.pours >= shot.at[2] and clock - show.pours[shot.at[2]] >= (shot.at[3] or 0.2) then
						break
					end
				elseif now() == want and show.t >= shot.at[2] or table.find(ORDER, now()) > table.find(ORDER, want) then
					break
				end
			elseif clock >= shot.at then
				break
			end
			if type(shot.at) == "table" and (shot.at[1] == "list" or shot.at[1] == "book") and show.phase == "card" and show.t > 0.5 then
				show:next()
			end
			advance()
		end
		table.insert(scene.frames, capture())
		if shot.cam then
			-- a look from anywhere: { x, y, z of the eye, x, y, z of what it looks at, view in degrees }
			local c = shot.cam
			scene.frames[#scene.frames].cam = { p = { c[1], c[2], c[3] }, l = { c[4], c[5], c[6] }, f = c[7] or 50, roll = 0 }
		end
		table.insert(scene.cells, { frame = #scene.frames - 1, label = if plan.labels == false then nil else shot.label or string.format("%s %.2f (%.1f s)", show.phase, show.t, clock) })
	end
else
	local every = math.floor(60 / scene.fps + 0.5)
	local ticks = 0
	while clock < (plan.to or 30) do
		advance()
		ticks += 1
		if ticks % every == 0 and clock >= (plan.from or 0) then
			table.insert(scene.frames, capture())
		end
		local more = plan.listAt and show:more()
		if more and show.t > plan.listAt then
			show:next()
		elseif not more and (show.phase == "card" or show.phase == "list") and show.t > (plan.hold or 3.5) then
			if not plan.wipe or ending and clock - ending > WIPE + 0.1 then
				break
			end
			ending = ending or clock
		end
	end
end
print(string.format("%d frames, %.1f s long, at most %d drawn pieces (at %.1f s)", #scene.frames, clock, most, mostAt))
if plan.sounds then
	-- the list for mix.py. A sound that goes on ends when it is told to; what a hush stops is known to the mixer
	local lines = {}
	for _, c in cues do
		local kind, a, b = c[1], c[2], c[3]
		local line
		if kind == "sound" then
			line = { a, string.format("%.2f", c[4] or 1), string.format("%.3f", b or 1) }
		elseif kind == "loop" then
			line = { a, "1", "1", string.format("%.3f", b or 99) }
		elseif kind == "quiet" then
			line = { "stop:" .. tostring(a) }
		elseif kind == "level" then
			line = { "level:" .. a, string.format("%.3f", b), if a == "forge.strain" then string.format("%.3f", 0.8 + 0.5 * b) else "1" }
		elseif kind == "hush" or kind == "duck" then
			line = { kind, string.format("%.3f", a or 1) }
		elseif kind == "music" then
			line = { "music:" .. tostring(a) }
		end
		if line then
			table.insert(line, 1, string.format("%.3f", c.at - (plan.from or 0)))
			table.insert(lines, table.concat(line, "\t"))
		end
	end
	fs.writeFile(plan.sounds, table.concat(lines, "\n") .. "\n")
end
if plan.cues then
	for _, c in cues do
		print(c[1], tostring(c[2]), tostring(c[3]))
	end
end
fs.writeFile(args[2], serde.encode("json", scene))
