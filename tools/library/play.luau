--!nocheck
-- Plays the real summon show without Roblox and writes what is on stage to a scene file for view.js.
--   lune run tools/library/play -- <plan.json> <scene.json>
-- plan = { win = { kind, id, isNew, star } or items = { several of them }, source, device, bright, short, calm, low, size = {w,h}, fps, taps = seconds between taps,
--          from, to, wipe = strokes of ink at both ends, hold = seconds on the card, listAt = when the list of ten opens (film; fps must divide 60) or shots = { { at = seconds, label } } (stills) }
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
local Kit = sim:need("ReplicatedStorage/Shared/Kit")
local Content = sim:need("ReplicatedStorage/Shared/Content")
local Library = "StarterPlayer/StarterPlayerScripts/Client/Library/"
local Set = sim:need(Library .. "Set")
local Show = sim:need(Library .. "Show")
local Wins = sim:need(Library .. "Wins")
local Card = sim:need(Library .. "Card")
local Canvas = sim:need(Library .. "Canvas")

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

-- draw calls as data
local Recorder = {}
Recorder.__index = Recorder
function Recorder.new(low)
	return setmetatable({ list = {}, low = low == true, lamps = {}, power = 0 }, Recorder)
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
function Recorder:light(at, color, range, power)
	if #self.lamps < 8 then
		power = Canvas.soften(color, power)
		local lamp = { k = "light", p = { round(at.X), round(at.Y), round(at.Z) }, c = hex(color), r = math.min(range, 60), power = power }
		table.insert(self.lamps, lamp)
		table.insert(self.list, lamp)
		self.power += power
	end
end
-- the same limit on all lamps as in the game
function Recorder:finish()
	local level = Canvas.level(self.power)
	for _, lamp in self.lamps do
		lamp.power = round(lamp.power * level)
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
			table.insert(shapes, { k = s.kind, s = { s.size.X, s.size.Y, s.size.Z }, p = cfList(world[s.bone] * s.offset), c = hex(color), m = s.mat, a = s.a })
			for name, coat in coats or {} do
				local p = coat[s.color]
				table.insert(themes[name], { if p then hex(p.color) else hex(color), if p and p.neon then "neon" else s.mat })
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
group("book", Set.book(false))
group("altar", Set.book(true), Set.BookPaints)
group("bright", Set.bright())
group("burning", Set.burning())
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
			table.insert(scene.shapes, { k = s.kind, s = { s.size.X * k, s.size.Y * k, s.size.Z * k }, c = hex(color), m = s.mat, a = s.a, o = if s.line then 1 else 0 })
			table.insert(m.map, i)
		end
	end
	table.insert(movers, m)
	return m
end
local vessel = mover(Set.vessel())
print("vessel parts: " .. #vessel.map)
local all = {}
for i, item in plan.items or { plan.win } do
	all[i] = Wins.read(item)
end
local win = all[1]
for _, other in all do
	if other.order * 10 + (if other.isNew then 5 else 0) > win.order * 10 + (if win.isNew then 5 else 0) then
		win = other
	end
end
local actorSheet = Wins.sheet(win)
local actor = mover(actorSheet, win.scale)
actor.pose = Kit.Pose.new(actorSheet)
actor.pose:play("idle", { fade = 0 })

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
function hand:creature(root, colour, power)
	actor.root, actor.colour, actor.power = root, colour, power
end
local clipQueue
function hand:cue(kind, a, b)
	table.insert(cues, { kind, a, b })
	if kind == "clip" then
		clipQueue = a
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

local show = Show.new(hand, win, { bright = plan.bright ~= false, short = plan.short == true, calm = plan.calm == true, aspect = scene.size[1] / scene.size[2], others = if #all > 1 then all else nil })
local card = {
	sure = if win.kind == "book" then nil else plan.sure or { before = 7, after = 6 }, again = win.kind ~= "book" and plan.again ~= false,
	device = plan.device or "touch", source = plan.source or (if win.kind == "book" then "altar" else "vessel"), all = if #all > 1 then all else nil,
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
	table.insert(self.list, { k = "box", x = round(x), y = round(y), w = round(w), h = round(h), c = hex(color), a = round(alpha), rot = o.rot or 0, line = o.line and hex(o.line), lw = o.width or 0, la = round(o.lineAlpha or 1), fade = o.fade })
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
local function advance()
	frame = frame or {}
	clock += dt
	if plan.skipAt and clock >= plan.skipAt then
		plan.skipAt = nil
		show:skip()
	end
	if not plan.short and clock >= nextTap and (show.phase == "enter" and show.t > 1.5 or show.phase == "fill") then
		show:tap()
		nextTap = clock + (plan.taps or 0.42)
	end
	show:update(dt)
	local pose = actor.pose
	if clipQueue then
		local clip, from = Wins.clip(win.kind, clipQueue)
		local fade = if clipQueue == "climb" then 0 else 0.12
		pose:play("idle", { fade = fade })
		pose:play(clip, { fade = fade, from = from })
		clipQueue = nil
	end
	pose:update(actor.root or CFrame.new(), dt)
end

local function capture()
	frame = { m = {}, hide = {}, col = {}, g = {}, fx = nil }
	local rec = Recorder.new(plan.low)
	local d = Kit.Draw.new(rec)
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
	-- creature
	if actor.root then
		local pose, sheet = actor.pose, actor.sheet
		pose:update(actor.root, 0)
		local zoom = Canvas.zoom(rec)
		zoom.at, zoom.k = actor.root.Position, win.scale
		for n, i in actor.map do
			local s = sheet.shapes[i]
			cfList(zoom:grow(pose.world[s.bone] * s.offset), frame.m)
			if not pose:sees(s, actor.colour >= 0.5) then
				table.insert(frame.hide, actor.first + n - 1)
			end
			if actor.colour < 1 then
				local full = sheet.colors[s.color] or Color3.fromHex(s.color)
				local blank = sheet.blank[s.color] or Kit.Sheet.drain(full)
				if s.mat ~= "neon" then
					table.insert(frame.col, { actor.first + n - 1, hex(blank:Lerp(full, actor.colour)) })
				end
			end
		end
		if actor.power > 0 then
			local c = pose:context(CFrame.new(actor.root.X, actor.root.Y, actor.root.Z), actor.power, plan.low == true)
			local near = Kit.Draw.new(zoom)
			for _, fn in sheet.auras do
				fn(near, pose.clock, c)
			end
		end
	else
		hide(actor)
	end
	rec:finish()
	frame.fx = rec.list
	local s = show.shot
	frame.cam = { p = { round(s.pos.X), round(s.pos.Y), round(s.pos.Z) }, l = { round(s.look.X), round(s.look.Y), round(s.look.Z) }, f = round(s.fov), roll = round(s.roll) }
	local m = show.mood
	local contrast, saturation = show:picture()
	frame.env = { ambient = hex(m.ambient), sun = hex(m.sun), sunPower = round(m.sunPower), back = hex(m.back), bloom = round(m.bloom), contrast = round(contrast), saturation = round(saturation), tint = hex(m.tint) }
	local p = pen()
	Card.draw(p, show, card)
	if plan.wipe then
		-- how the game opens and closes the show
		Card.wipe(p, if ending then (clock - ending) / WIPE else 1 - clock / WIPE, not ending)
	end
	frame.ui = p.list
	frame.uik = p.k
	if flash and not plan.calm and clock - flash.at < 0.32 then
		frame.flash = { hex(flash.color), round(flash.alpha * (1 - (clock - flash.at) / 0.32)) }
	end
	local out = frame
	frame = nil
	return out
end

local ORDER = { "enter", "fill", "hush", "split", "pull", "land", "crack", "climb", "card", "list" }
if plan.shots then
	scene.cells = {}
	for _, shot in plan.shots do
		-- a shot is a time in seconds, or { phase, seconds into it }
		local guard = 0
		while guard < 60 * 60 do
			guard += 1
			if type(shot.at) == "table" then
				local want = shot.at[1]
				if want == "pour" then
					if #show.pours >= shot.at[2] and clock - show.pours[shot.at[2]] >= (shot.at[3] or 0.2) then
						break
					end
				elseif show.phase == want and show.t >= shot.at[2] or table.find(ORDER, show.phase) > table.find(ORDER, want) then
					break
				end
			elseif clock >= shot.at then
				break
			end
			if type(shot.at) == "table" and shot.at[1] == "list" and show.phase == "card" and show.t > 0.5 then
				show:list()
			end
			advance()
		end
		table.insert(scene.frames, capture())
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
		if plan.listAt and show.phase == "card" and show.t > plan.listAt then
			show:list()
		end
		if (show.phase == "card" and not plan.listAt or show.phase == "list") and show.t > (plan.hold or 3.5) then
			if not plan.wipe or ending and clock - ending > WIPE + 0.1 then
				break
			end
			ending = ending or clock
		end
	end
end
print(string.format("%d frames, %.1f s long, at most %d drawn pieces (at %.1f s)", #scene.frames, clock, most, mostAt))
if plan.cues then
	for _, c in cues do
		print(c[1], tostring(c[2]), tostring(c[3]))
	end
end
fs.writeFile(args[2], serde.encode("json", scene))
