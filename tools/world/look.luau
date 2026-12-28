--!nocheck
-- Writes a picture scene of one area for tools/world/shoot.js, and counts its parts.
--   lune run tools/world/look chimewick out/world/chimewick.json [percent of colour, 100] [barrier: 0 whole, 1-3 cracked, 4 gone] [light]
--       [which second, 20] [length of a film in seconds, 0] [pictures a second, 12] [camera]
-- light: day evening sunset night, or anything else for the area's own. The pictures use the game's own Light.luau.
-- A film follows somebody who runs along preview.walk of the look file, or stays at the named camera. tools/world/film.js
-- turns it into a clip.
local fs = require("@lune/fs")
local process = require("@lune/process")
local serde = require("@lune/serde")
local roblox = require("@lune/roblox")
local load = require("./load")
local Color3, CFrame, Vector3 = roblox.Color3, roblox.CFrame, roblox.Vector3

local id, out, percent = process.args[1], process.args[2], tonumber(process.args[3] or "100")
local crack = tonumber(process.args[4] or "0")
local light = if process.args[5] ~= "" then process.args[5] else nil
local start, length, rate = tonumber(process.args[6] or "20"), tonumber(process.args[7] or "0"), tonumber(process.args[8] or "12")
local Kit = load("src/world/Kit")
local Plan = load("src/world/Plan")
local Paint = load("src/shared/Looks/Areas/Paint")
local world = load("src/shared/Config").World
local restored = Paint.restored(percent, world)
local Motion = load("src/shared/Looks/Areas/Motion")
local Folk = load("src/shared/Looks/Areas/Folk")
local look = load("src/shared/Looks/Areas/" .. id)

local w = Kit.new(look.seed or 7)
load("src/world/" .. id)(w)
local at = Plan.order(w)

local KIND = { box = 0, ball = 1, cyl = 2, wedge = 3, corner = 4 }
local function hex(c)
	return "#" .. c:ToHex()
end
local function r3(n)
	return math.round(n * 1000) / 1000
end
-- the light, as the game mixes it while the page fills with colour
local Light = load("src/shared/Looks/Areas/Light")
local mood = Light.of(if Light.presets[light or look.preview.light] then light or look.preview.light else look.light)
if percent < 100 then
	mood = Light.mix(Light.of("blank"), mood, percent / 100)
end
local function plain(v)
	if typeof(v) == "Color3" then
		return hex(v)
	elseif type(v) ~= "table" then
		return v
	end
	local out = {}
	for k, inner in v do
		out[k] = plain(inner)
	end
	return out
end

local function painted(thing, slot, color, mat)
	local done = at[thing] <= restored
	return if slot == "pane" and mood.dark and done then Paint.LIT else Paint.of(slot, color, mat, done)
end

-- ───────────── everything that moves, at one moment ─────────────
local movers, home = {}, {}
for i, m in w.movers do
	if m.kind ~= "named" then
		movers[i] = Motion.new(m.kind, m.cf, m.amount, m.period, m.phase, m.extra, m.path)
	end
end
local folk = {}
for i, spec in look.people or {} do
	if percent >= (spec.from or 0) then
		table.insert(folk, Folk.make(spec, Vector3.zero, i))
	end
end
local FAR_OFF = Vector3.new(0, 4000, 0)
local runner = nil -- the one a film follows
if length > 0 then
	runner = Folk.make({ at = { 0, 0 }, coat = "2B2433", trim = "F4C45C", hat = "hood", hatColor = "CB3B4C" }, Vector3.zero, 3)
	table.insert(folk, runner)
end

-- where the runner is after so many seconds, and which way they go
local walk = look.preview.walk or { { 0, 70 }, { 0, 20 } }
local function runs(seconds)
	local left = seconds * 20
	for i = 1, #walk - 1 do
		local a, b = Vector3.new(walk[i][1], 0, walk[i][2]), Vector3.new(walk[i + 1][1], 0, walk[i + 1][2])
		local way = b - a
		if left <= way.Magnitude then
			return a + way.Unit * left, way.Unit, 20
		end
		left -= way.Magnitude
	end
	local n = #walk
	local last = Vector3.new(walk[n][1], 0, walk[n][2])
	return last, (last - Vector3.new(walk[n - 1][1], 0, walk[n - 1][2])).Unit, 0
end

-- moves the world on by dt
local function live(now, dt, me, speed)
	for _, m in movers do
		Motion.answer(m, now, dt, me + Vector3.new(0, 3, 0), speed)
	end
	for _, p in folk do
		if p ~= runner then
			Folk.think(p, now, dt, me, speed)
		end
	end
	if runner then
		local at, way, fast = runs(now - start)
		runner.walked += (at - runner.at).Magnitude
		runner.at, runner.yaw, runner.going = at, math.atan2(-way.X, -way.Z), fast / 20
	end
end

local function round4(cf)
	local row = {}
	for _, n in { cf:GetComponents() } do
		table.insert(row, math.round(n * 10000) / 10000)
	end
	return row
end
local function placeOf(s, now, me)
	local m = movers[s.mover]
	return if m then Motion.pose(m, now, me) * m.cf:ToObjectSpace(s.cf) else s.cf
end

-- people have been about for a while before the first picture
local me, speed = FAR_OFF, 0
for i = math.max(0, math.floor(start * 15) - 600), math.floor(start * 15) do
	live(i / 15, 1 / 15, FAR_OFF, 0)
end

-- the barrier's parts come and go
local function hidden(mover)
	local m = w.movers[mover]
	if not m or not m.name then
		return false
	elseif string.sub(m.name, 1, 5) == "Crack" then
		return crack >= 4 or tonumber(string.sub(m.name, 6)) > crack
	elseif m.name == "Lock" then
		return true
	end
	return crack >= 4 and (m.name == "Piece" or m.name == "Seal" or m.name == "Glow")
end

-- PHONE=1 draws what weak phones see
local phone = process.env.PHONE == "1"
local shapes, count = {}, { all = 0, fine = 0, clear = 0, neon = 0, moving = 0, ovals = 0, far = 0 }
local most = {}
for _, s in w.shapes do
	local done = at[s.thing] <= restored
	local mat = if s.slot == "pane" and mood.dark and done then "neon" elseif s.mat == "neon" and not done and s.slot ~= "keep" then "smooth" else s.mat
	local row = { KIND[s.kind], mat, if w.movers[s.mover] and w.movers[s.mover].kind == "wake" then 0.6 else s.a, hex(painted(s.thing, s.slot, s.color, s.mat)), if s.shade then 1 else 0, r3(s.size.X), r3(s.size.Y), r3(s.size.Z) }
	table.move(round4(placeOf(s, start, me)), 1, 12, 9, row)
	if not hidden(s.mover) and not (phone and s.fine) then
		table.insert(shapes, row)
		if movers[s.mover] then
			home[#shapes] = s
		end
	end
	count.far += if s.far then 1 else 0
	count.all += 1
	count.fine += if s.fine then 1 else 0
	count.clear += if s.a < 1 then 1 else 0
	count.neon += if s.mat == "neon" then 1 else 0
	count.moving += if s.mover > 0 then 1 else 0
	count.ovals += if s.kind == "ball" and not (s.size.X == s.size.Y and s.size.Y == s.size.Z) then 1 else 0
	if not s.fine then
		most[s.thing] = (most[s.thing] or 0) + 1
	end
end
local still = #shapes
for _, p in folk do
	local pose = Folk.pose(p, start)
	for _, bit in p.bits do
		local row = { KIND[bit.kind], bit.mat, 1, hex(bit.color), 1, r3(bit.size.X), r3(bit.size.Y), r3(bit.size.Z) }
		table.move(round4(pose[bit.limb] * bit.cf), 1, 12, 9, row)
		table.insert(shapes, row)
	end
end

-- the pictures of a film: only what moved, as shape number and new place
local frames = {}
local fixed = nil
for _, c in look.preview.cams do
	fixed = if c.name == process.args[9] then c else fixed
end
local function eyes(now)
	local at, way = runs(math.max(0, now - start - 0.12))
	return { at.X - way.X * 24, 10.5, at.Z - way.Z * 24 }, { at.X + way.X * 14, 7, at.Z + way.Z * 14 }
end
for f = 1, math.floor(length * rate) do
	local now = start + f / rate
	local fast
	me, _, fast = runs(now - start)
	live(now, 1 / rate, me, fast)
	local moved = {}
	for i, s in home do
		local row = round4(placeOf(s, now, me))
		table.insert(row, 1, i - 1)
		table.insert(moved, row)
	end
	local i = still
	for _, p in folk do
		local pose = Folk.pose(p, now)
		for _, bit in p.bits do
			local row = round4(pose[bit.limb] * bit.cf)
			table.insert(row, 1, i)
			table.insert(moved, row)
			i += 1
		end
	end
	local from, to = eyes(now)
	table.insert(frames, { moved = moved, cam = fixed or { p = from, l = to, f = 70, focus = { me.X, 0, me.Z - 20 } } })
end

local lights = {}
for _, l in w.lights do
	if at[l.thing] <= restored then
		local power, range = Paint.lamp(l.power, l.range)
		table.insert(lights, { p = { r3(l.at.X), r3(l.at.Y), r3(l.at.Z) }, c = hex(l.color), r = range, power = power })
	end
end
local signs = {}
for _, s in w.signs do
	local function words(text, color, font, y, high, part)
		table.insert(signs, { p = { (s.cf * CFrame.new(0, s.h * (0.5 - y - high / 2), 0)):GetComponents() }, w = s.w * (part or 1), h = s.h * high, text = text, c = hex(painted(s.thing, "trim", color)), font = font })
	end
	if s.lines then
		words(s.text, s.color, s.font, 0, 0.42)
		local longest = 1
		for _, line in s.lines do
			longest = math.max(longest, #line)
		end
		for i, line in s.lines do
			words(line, s.under, "label", 0.22 + i * 0.26, 0.24, #line / longest)
		end
	else
		words(s.text, s.color, s.font, 0, 1)
	end
end

-- the patterns of light on the ground
local Pattern = load("src/world/Pattern")
local nets = {}
for i, n in w.nets do
	if at[n.thing] <= restored and not (phone and n.fine) then
		local strokes = {}
		for _, s in if n.kind == "water" then Pattern.water(i, 6) else Pattern.leaves(i, 18) do
			table.insert(strokes, { r3(s.x), r3(s.y), r3(s.long), r3(s.wide), r3(s.turn), r3(s.a * n.a) })
		end
		table.insert(nets, { p = { placeOf(n, start, FAR_OFF):GetComponents() }, s = n.size, c = hex(n.color), round = n.kind == "leaves", strokes = strokes })
	end
end

-- an empty list would be written as {}, which the viewer cannot read
local function some(list)
	return if #list > 0 then list else nil
end

-- the land, as the server writes it into the terrain
local land = nil
if fs.isFile("src/world/Lands/" .. id .. ".luau") then
	local plot = load("src/world/Lands/" .. id)
	local pal, place = {}, {}
	for slot, list in { home = look.land.home or {}, page = look.land.page or {} } do
		for name, text in list do
			local color, kind = string.match(text, "^(%x+) (%w+)$")
			local whole = Color3.fromHex(color)
			table.insert(pal, { string.lower(name), hex(if slot == "page" then Paint.blank(kind, whole):Lerp(whole, math.min(1, percent / world.colour)) else whole) })
			place[name] = #pal - 1
		end
	end
	local names = { cobblestone = "cobble", leafygrass = "leaf", crackedlava = "lava", pavement = "pavement", woodplanks = "planks", salt = "sand" }
	for _, p in pal do
		p[1] = names[p[1]] or p[1]
	end
	land = { nx = (plot.x1 - plot.x0) // 4, nz = (plot.z1 - plot.z0) // 4, x0 = plot.x0, z0 = plot.z0, h = {}, id = {}, side = {}, pal = pal, grass = look.land.grass or 1.4 }
	local tall, tops, sides = {}, {}, {}
	for j = 0, land.nz - 1 do
		for i = 0, land.nx - 1 do
			local h, top, side = plot.at(plot.x0 + (i + 0.5) * 4, plot.z0 + (j + 0.5) * 4)
			table.insert(tall, h)
			table.insert(land.h, r3(h))
			table.insert(tops, (assert(place[top], top .. " has no colour")))
			table.insert(sides, (assert(place[side], side .. " has no colour")))
		end
	end
	local bare = load("src/world/Land").bare
	for k, top in tops do
		local function near(by)
			return tall[k + by] or tall[k]
		end
		land.id[k] = if bare(plot, near(-1), near(1), near(-land.nx), near(land.nx)) then sides[k] else top
		land.side[k] = sides[k]
	end
	land.blades = place.Grass or 0
	if plot.water then
		land.water = { y = plot.water, c = "#" .. (look.land.water or "2E5F6E") }
	end
end
local mists = {}
for _, m in w.sparks do
	if m.kind == "mist" and at[m.thing] <= percent then
		table.insert(mists, { p = { r3(m.cf.X), r3(m.cf.Y), r3(m.cf.Z) }, s = { m.size.X, m.size.Z }, n = m.rate * 13, c = "#" .. ((look.life and look.life.mist) or "E8EDF6") })
	end
end

local cams = {}
for _, c in look.preview.cams do
	table.insert(cams, c)
end
fs.writeFile(out, serde.encode("json", { name = id .. (if phone then "-phone" else "") .. (if percent < 100 then "-" .. percent else "") .. (if light then "-" .. light else ""), size = look.preview.size or { 1280, 720 }, env = plain(mood), shapes = shapes, lights = some(lights), signs = some(signs), nets = some(nets), cams = cams, frames = frames, rate = rate, land = land, mists = some(mists) }))
print(`{id}: {count.all} parts ({count.all - count.fine} on weak phones, {count.far} skyline), {count.ovals} ovals, {count.clear} see-through, {count.neon} glowing, {count.moving} moving, {#w.lights} lights, {#w.signs} signs, {#w.things} objects, {#w.movers} movers, {#folk} people`)
-- where weak phones spend the most parts
local heavy = {}
for thing, n in most do
	table.insert(heavy, { n, w.things[thing].at })
end
table.sort(heavy, function(a, b)
	return a[1] > b[1]
end)
local words = {}
for i = 1, math.min(tonumber(process.env.HEAVY or "0"), #heavy) do
	table.insert(words, `{heavy[i][1]} at {math.round(heavy[i][2].X)} {math.round(heavy[i][2].Y)} {math.round(heavy[i][2].Z)}`)
end
if #words > 0 then
	print("heaviest: " .. table.concat(words, ", "))
end
