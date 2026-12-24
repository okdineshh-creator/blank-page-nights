--!nocheck
-- Writes a picture scene of one area for tools/world/shoot.js, and counts its parts.
--   lune run tools/world/look chimewick out/world/chimewick.json [percent of colour, 100] [barrier: 0 whole, 1-3 cracked, 4 gone] [day sunset night]
local fs = require("@lune/fs")
local process = require("@lune/process")
local serde = require("@lune/serde")
local roblox = require("@lune/roblox")
local load = require("./load")
local Color3, CFrame = roblox.Color3, roblox.CFrame

local id, out, percent = process.args[1], process.args[2], tonumber(process.args[3] or "100")
local crack = tonumber(process.args[4] or "0")
local light = process.args[5]
local Kit = load("src/world/Kit")
local Plan = load("src/world/Plan")
local Paint = load("src/shared/Looks/Areas/Paint")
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
local lit = light == "sunset" or light == "night"
local function painted(thing, slot, color)
	if at[thing] > percent then
		return Paint.blank(slot, color)
	end
	return if slot == "pane" and lit then Paint.LIT else color
end

-- birds and other fliers are drawn somewhere on their round, everything else at rest
local function posed(s)
	local m = w.movers[s.mover]
	if not m or m.kind ~= "fly" then
		return s.cf
	end
	local t = m.phase * math.pi * 2
	local side = if m.extra == 1 then -1 elseif m.extra == 2 then 1 else 0
	local to = m.cf * CFrame.Angles(0, -t, 0) * CFrame.new(m.amount, math.sin(t * 3) * 3, 0) * CFrame.Angles(0, 0, side * math.rad(24))
	return to * m.cf:ToObjectSpace(s.cf)
end

-- the barrier's parts come and go
local function hidden(mover)
	local m = w.movers[mover]
	if not m or m.kind ~= "named" then
		return false
	elseif string.sub(m.name, 1, 5) == "Crack" then
		return crack >= 4 or tonumber(string.sub(m.name, 6)) > crack
	end
	return crack >= 4 and (m.name == "Piece" or m.name == "Seal" or m.name == "Glow")
end

local shapes, count = {}, { all = 0, fine = 0, clear = 0, neon = 0, moving = 0, ovals = 0, far = 0 }
local most = {}
for _, s in w.shapes do
	local done = at[s.thing] <= percent
	local mat = if s.slot == "pane" and lit and done then "neon" elseif s.mat == "neon" and not done and s.slot ~= "keep" then "smooth" else s.mat
	local row = { KIND[s.kind], mat, s.a, hex(painted(s.thing, s.slot, s.color)), if s.shade then 1 else 0, r3(s.size.X), r3(s.size.Y), r3(s.size.Z) }
	for _, n in { posed(s):GetComponents() } do
		table.insert(row, math.round(n * 10000) / 10000)
	end
	if not hidden(s.mover) then
		table.insert(shapes, row)
	end
	count.far += if s.far then 1 else 0
	count.all += 1
	count.fine += if s.fine then 1 else 0
	count.clear += if s.a < 1 then 1 else 0
	count.neon += if s.mat == "neon" then 1 else 0
	count.moving += if s.mover > 0 then 1 else 0
	count.ovals += if s.kind == "ball" and not (s.size.X == s.size.Y and s.size.Y == s.size.Z) then 1 else 0
	most[s.thing] = (most[s.thing] or 0) + 1
end
local lights = {}
for _, l in w.lights do
	if at[l.thing] <= percent then
		table.insert(lights, { p = { r3(l.at.X), r3(l.at.Y), r3(l.at.Z) }, c = hex(l.color), r = l.range, power = l.power })
	end
end
local signs = {}
for _, s in w.signs do
	table.insert(signs, { p = { s.cf:GetComponents() }, w = s.w, h = s.h, text = s.text, c = hex(painted(s.thing, "trim", s.color)), font = s.font })
end

-- wiped sky and full sky, mixed by percent
local function mix(a, b, f)
	if type(a) == "string" and string.sub(a, 1, 1) == "#" then
		return hex(Color3.fromHex(a):Lerp(Color3.fromHex(b), f))
	elseif type(a) == "number" then
		return a + (b - a) * f
	elseif type(a) == "table" then
		local t = {}
		for k, v in a do
			t[k] = if b[k] ~= nil then mix(v, b[k], f) else v
		end
		return t
	end
	return b
end
local envs = load("tools/world/env")
local full = mix(look.preview.full or envs[look.preview.light or "day"], {}, 0)
if light then
	full = envs[light]
end
local env = mix(look.preview.wiped or envs.wiped, full, percent / 100)

local cams = {}
for _, c in look.preview.cams do
	table.insert(cams, c)
end
fs.writeFile(out, serde.encode("json", { name = id .. (if percent < 100 then "-" .. percent else "") .. (if light then "-" .. light else ""), size = look.preview.size or { 1280, 720 }, env = env, shapes = shapes, lights = lights, signs = signs, cams = cams }))
print(`{id}: {count.all} parts ({count.all - count.fine} on weak phones, {count.far} skyline), {count.ovals} ovals, {count.clear} see-through, {count.neon} glowing, {count.moving} moving, {#w.lights} lights, {#w.signs} signs, {#w.things} objects, {#w.movers} movers`)
