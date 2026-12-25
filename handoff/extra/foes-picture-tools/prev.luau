-- lune run prev.luau kind id mode out.json [extra]
local process = require("@lune/process")
local serde = require("@lune/serde")
local fs = require("@lune/fs")
local roblox = require("@lune/roblox")
local L = require("./load")
local CFrame, Vector3, Color3 = roblox.CFrame, roblox.Vector3, roblox.Color3
local kind, id, mode, out = process.args[1], process.args[2], process.args[3], process.args[4]
local opt = {}
for i = 5, #process.args do
	local k, v = string.match(process.args[i], "^(%w+)=(.*)$")
	if k then opt[k] = v end
end
local Kit = L.need("shared/Kit")
local look = L.need(`shared/Looks/{kind}/{id}`)
local builder = Kit.Sheet.new(id)
look(builder)
local sheet = builder:finish()
local drained = opt.drained == "1"

local MATHEX = {}
local function hexOf(c) return "#" .. c:ToHex() end
local function r3(x) return math.floor(x * 1000 + 0.5) / 1000 end
local function comps(cf, into)
	local t = { cf:GetComponents() }
	for i = 1, 12 do table.insert(into, r3(t[i])) end
end
local shapes = {}
local detail = tonumber(opt.detail or "3")
local use = {}
for _, s in sheet.shapes do
	if s.d <= detail then table.insert(use, s) end
end
for i, s in use do
	local c = if drained then (sheet.blank[s.color] or Kit.Sheet.drain(Color3.fromHex(s.color))) else (sheet.colors[s.color] or Color3.fromHex(s.color))
	local m = s.mat
	shapes[i] = { k = s.kind, s = { r3(s.size.X), r3(s.size.Y), r3(s.size.Z) }, c = if opt.black == "1" then "#101010" else hexOf(c), m = if opt.black == "1" then "smooth" else m, a = s.a, o = if s.line then 1 else 0 }
end

-- records effects
local rec
local backend = { low = opt.low == "1" }
local function pl(cf) local t = {} comps(cf, t) return t end
function backend:shape(k, cf, size, color, alpha, mat) table.insert(rec, { k = k, p = pl(cf), s = { r3(size.X), r3(size.Y), r3(size.Z) }, c = hexOf(color), a = r3(alpha), m = mat }) end
function backend:post(cf, w, h, color, alpha, mat) table.insert(rec, { k = "cyl", p = pl(cf), s = { r3(w), r3(h), r3(w) }, c = hexOf(color), a = r3(alpha), m = mat }) end
function backend:cone(cf, radius, h, color, alpha) table.insert(rec, { k = "cone", p = pl(cf), s = { r3(radius), r3(h), r3(radius) }, c = hexOf(color), a = r3(alpha), m = "neon" }) end
function backend:ring(cf, radius, inner, color, alpha, arc) table.insert(rec, { k = "ring", p = pl(cf), r = r3(radius), i = r3(inner), c = hexOf(color), a = r3(alpha), arc = arc }) end
function backend:light(at, color, range, power) table.insert(rec, { k = "light", p = { r3(at.X), r3(at.Y), r3(at.Z) }, c = hexOf(color), r = range, power = power }) end
local d = Kit.Draw.new(backend)

-- where the camera will be: some shapes turn to it
do
	local yaw, pitch = math.rad(tonumber(opt.yaw or "25")), math.rad(tonumber(opt.pitch or "8"))
	local far, y = tonumber(opt.dist or "40"), sheet.height * 0.5
	local from, to = Vector3.new(math.sin(yaw) * math.cos(pitch) * far, y + math.sin(pitch) * far, -math.cos(yaw) * math.cos(pitch) * far), Vector3.new(0, y, tonumber(opt.lz or "0"))
	if opt.view == "game" then
		local tz, side = tonumber(opt.tz or "-20"), math.rad(tonumber(opt.side or "0"))
		from, to = Vector3.new(math.sin(side) * 21, 12.5, tz - math.cos(side) * 21), Vector3.new(-math.sin(side) * 7, 5.5, tz + math.cos(side) * 7)
	end
	d.eye = CFrame.lookAt(from, to)
end

local FPS = 60
local fxmods = {}
local function effect(attackId)
	local boss = string.match(attackId, "^(%w+)")
	local sub = if kind == "Bosses" then "Bosses" elseif kind == "Knights" then "Knights" else "Beasts"
	local path = `client/Fx/{sub}/{boss}`
	if not L.exists(path) then return nil end
	fxmods[path] = fxmods[path] or L.need(path)
	return fxmods[path][attackId]
end
local Content = L.need("shared/Content")
local maxfx = 0

-- plays a list of { clip, at } and calls grab at the asked times
local function run(o)
	local pose = Kit.Pose.new(sheet)
	pose:play("idle", { base = true, fade = 0 })
	if o.base and o.base ~= "idle" then pose:play(o.base, { base = true, fade = 0 }) end
	local frames = {}
	local t, i = -(o.lead or 0.6), 1
	local started, attack = false, nil
	local fx
	local rootAt = o.root or CFrame.new()
	local seed = 7
	local hitTime
	local clip = o.clip and sheet.clips[o.clip]
	if clip and o.attack then
		attack = Content.attack[o.attack]
		hitTime = attack.warn
	end
	local speed = if clip and clip.hit and hitTime then clip.hit / hitTime else 1
	local starts = {}
	local function root(tt)
		if o.move then return o.move(tt) end
		return rootAt
	end
	while i <= #o.times do
		if not started and t >= -1e-6 and o.clip then
			started = true
			pose:play(o.clip, { base = false, speed = speed })
		end
		pose:update(root(t), 1 / FPS)
		if t >= o.times[i] - 1e-6 then
			rec = {}
			local c = { root = root(t), power = 1, low = backend.low, t = t, clip = function(n) return pose:time(n) end,
				bone = function(n) return pose:bone(n) end, socket = function(n) return pose:socket(n) end }
			if opt.aura ~= "0" then
				for _, a in sheet.auras do a(d, t + 20, c) end
			end
			if attack then
				local e = effect(o.attack)
				if e and t >= 0 then
					local target = o.target or Vector3.new(0, 0, -20)
					local fc = { from = pose:socket("Hand"), to = target, target = function() return target end, hit = hitTime, attack = attack,
						color = Content.element[Content.boss[id] and Content.boss[id].element or Content.area[(Content.knight[id] or {}).area or "chimewick"].element], root = root(0), spots = o.spots or { target }, seed = seed, low = backend.low, calm = false,
						bone = function(n) return pose:bone(n) end, socket = function(n) return pose:socket(n) end }
					local len = e.length
					if len == 0 then len = hitTime end
					if t <= len then e.draw(d, t, fc) end
				end
			end
			maxfx = math.max(maxfx, #rec)
			local m, hide = {}, {}
			for k, s in use do
				comps(pose.world[s.bone] * s.offset, m)
				if opt.face then pose.face = opt.face end
				if not pose:sees(s, not drained) then table.insert(hide, k - 1) end
			end
			table.insert(frames, { m = m, hide = hide, fx = if #rec > 0 then rec else nil })
			i += 1
		end
		t += 1 / FPS
	end
	return frames
end

local H = sheet.height
local function cam(yaw, pitch, dist, y, f)
	local a, b = math.rad(yaw), math.rad(pitch)
	-- yaw 0 = in front of the model (camera at -z looking +z)
	return { p = { math.sin(a) * math.cos(b) * dist, y + math.sin(b) * dist, -math.cos(a) * math.cos(b) * dist }, l = { 0, y, 0 }, f = f or 34 }
end
local ENV = {
	eve = { sky = { "#18223c", "#c4835a", "#17171d" }, ambient = "#a9b6de", ground = "#5a524c", ambientPower = 1.3, sun = "#ffcd98", sunPower = 3.0, sunDir = { -0.7, 0.55, -0.6 }, floor = { r = 260, color = "#625c57" }, shadow = 22, bloom = 0.5 },
	dusk = { sky = { "#3b3566", "#d98a6a", "#2a2230" }, ambient = "#b9b4ea", ground = "#8a6a70", ambientPower = 1.55, sun = "#ffd9a8", sunPower = 2.5, sunDir = { 0.55, 0.75, -0.6 }, floor = { r = 40, color = "#6f6478" }, shadow = 14, bloom = 0.45 },
	paper = { sky = { "#8fd0d8", "#ffe9c4", "#caa27a" }, ambient = "#e6f4ff", ground = "#c9a27a", ambientPower = 1.5, sun = "#fff1d0", sunPower = 2.5, sunDir = { 0.55, 0.75, -0.6 }, floor = { r = 40, color = "#c98f5a" }, shadow = 14, bloom = 0.4 },
	kiln = { sky = { "#1a1018", "#8a2f12", "#1a0c0c" }, ambient = "#e0a890", ground = "#a04a20", ambientPower = 1.35, sun = "#ffb070", sunPower = 2.6, sunDir = { 0.55, 0.75, -0.6 }, floor = { r = 40, color = "#3a2c30" }, shadow = 14, bloom = 0.5 },
	harbor = { sky = { "#0f2038", "#2c6a86", "#0a1420" }, ambient = "#a8d4f0", ground = "#3a5a6a", ambientPower = 1.5, sun = "#ffe8c0", sunPower = 2.4, sunDir = { 0.55, 0.75, -0.6 }, floor = { r = 40, color = "#5a4a40" }, shadow = 14, bloom = 0.45 },
	kite = { sky = { "#4aa0e8", "#e8f4ff", "#9ac0d8" }, ambient = "#e4f0ff", ground = "#a8c0a0", ambientPower = 1.5, sun = "#fff4d8", sunPower = 2.6, sunDir = { 0.55, 0.75, -0.6 }, floor = { r = 40, color = "#8ab070" }, shadow = 14, bloom = 0.35 },
	frost = { sky = { "#0c1a3a", "#4a8ac0", "#0a1428" }, ambient = "#c8e4ff", ground = "#6a90b0", ambientPower = 1.55, sun = "#f0f8ff", sunPower = 2.3, sunDir = { 0.55, 0.75, -0.6 }, floor = { r = 40, color = "#b8d8ec" }, shadow = 14, bloom = 0.45 },
}
local env = ENV[opt.env or "dusk"]
env.shadow = math.max(9, H * 1.2)
local w, h = tonumber(opt.w or "520"), tonumber(opt.h or "620")
local scene = { size = { w, h }, env = env, shapes = shapes, frames = {}, cells = {}, columns = tonumber(opt.cols or "4"), outline = opt.outline ~= "0" }
-- a five stud person for scale
local function figure(x, z)
	local list = {}
	local function p(k, sx, sy, sz, px, py, pz, c)
		local t = {} comps(CFrame.new(x + px, py, z + pz), t)
		table.insert(list, { k = k, s = { sx, sy, sz }, p = t, c = c, m = "smooth", a = 1 })
	end
	p("box", 0.85, 1.9, 0.9, -0.48, 0.95, 0, "#4a4658") p("box", 0.85, 1.9, 0.9, 0.48, 0.95, 0, "#4a4658")
	p("box", 1.9, 1.9, 0.95, 0, 2.85, 0, "#7a748c") p("box", 0.8, 1.9, 0.9, -1.4, 2.85, 0, "#a49cb4") p("box", 0.8, 1.9, 0.9, 1.4, 2.85, 0, "#a49cb4")
	p("ball", 1.25, 1.25, 1.25, 0, 4.4, 0, "#d8d0c0")
	return list
end
local dist = tonumber(opt.dist or tostring(H * 2.15))
local cy = H * tonumber(opt.y or "0.5")

if mode == "sheet" then
	scene.frames = run({ times = { 1 } })
	if opt.fig ~= "0" then scene.world = figure(H * 0.62, 0) end
	local views = { { 0, 6, "front" }, { 32, 8, "3/4" }, { 90, 6, "side" }, { 205, 10, "back" } }
	for _, v in views do table.insert(scene.cells, { frame = 0, cam = cam(v[1], v[2], dist, cy), label = v[3] }) end
elseif mode == "one" then
	scene.frames = run({ times = { tonumber(opt.t or "1") } })
	local hb = opt.look and run -- unused
	table.insert(scene.cells, { frame = 0, cam = cam(tonumber(opt.yaw or "25"), tonumber(opt.pitch or "6"), dist, cy, tonumber(opt.f or "34")) })
	scene.columns = 1
elseif mode == "clip" or mode == "film" then
	local name = opt.clip
	local clip = assert(sheet.clips[name], "no clip " .. name)
	local attack = opt.attack
	local len = tonumber(opt.len or tostring(clip.length))
	local times = {}
	local n
	if mode == "film" then
		local fps = tonumber(opt.fps or "24")
		scene.fps = fps
		n = math.floor((len + tonumber(opt.tail or "0.4")) * fps)
		for i = 0, n - 1 do table.insert(times, i / fps) end
	else
		n = tonumber(opt.n or "8")
		if opt.at then
			for x in string.gmatch(opt.at, "[%d%.%-]+") do table.insert(times, tonumber(x)) end
			n = #times
		else
			for i = 0, n - 1 do table.insert(times, (i + 0.0) / (n - (if clip.loop then 0 else 1)) * len) end
		end
	end
	local o = { times = times, clip = name, attack = attack }
	if clip.loop then o.clip = nil o.base = name end
	if opt.speed then
		local v = tonumber(opt.speed)
		o.move = function(t) return CFrame.new(0, 0, -v * t) end
	end
	local spots
	if attack then
		local A = Content.attack[attack]
		local tx = tonumber(opt.tz or "-20")
		o.target = Vector3.new(0, 0, tx)
		if A.shape == "rain" or A.shape == "flood" then
			spots = {}
			for i = 1, A.count do
				local a = i * 2.4
				local r = (A.range or 30) * 0.8 * math.sqrt((i - 0.5) / A.count)
				spots[i] = o.target + Vector3.new(math.cos(a) * r, 0, math.sin(a) * r)
			end
			o.spots = spots
		end
		if A.shape == "charge" and opt.rush ~= "0" then
			o.move = function(t)
				local x = math.clamp((t - A.warn) / 0.42, 0, 1)
				local back = t - A.warn - 0.42 - (A.gap or 0)
				if (A.count or 1) > 1 and back > -0.25 then
					return CFrame.new(0, 0, -A.range * (1 - math.clamp(back / 0.42, 0, 1)))
				end
				return CFrame.new(0, 0, -A.range * x)
			end
		end
	end
	scene.frames = run(o)
	if opt.fig ~= "0" then scene.world = figure(H * 0.62, 0) end
	local c = cam(tonumber(opt.yaw or "25"), tonumber(opt.pitch or "8"), dist, cy, tonumber(opt.f or "34"))
	if opt.lz then c.l[3] = tonumber(opt.lz) end
	if opt.view == "game" then
		-- the camera of the real game: behind a player who stands at the target
		local tz, side = tonumber(opt.tz or "-20"), math.rad(tonumber(opt.side or "0"))
		c = { p = { math.sin(side) * 21, 12.5, tz - math.cos(side) * 21 }, l = { -math.sin(side) * 7, 5.5, tz + math.cos(side) * 7 }, f = 70 }
		scene.world = figure(0, tz)
	end
	scene.cam = c
	if mode == "clip" then
		for i, t in times do
			local cc = { p = table.clone(c.p), l = table.clone(c.l), f = c.f }
			if opt.speed then cc.p[3] -= tonumber(opt.speed) * t cc.l[3] -= tonumber(opt.speed) * t end
			table.insert(scene.cells, { frame = i - 1, cam = cc, label = string.format("%.2f", t) })
		end
	else
		for i, t in times do
			if opt.speed then
				local cc = { p = table.clone(c.p), l = table.clone(c.l), f = c.f }
				cc.p[3] -= tonumber(opt.speed) * t cc.l[3] -= tonumber(opt.speed) * t
				scene.frames[i].cam = cc
			end
		end
	end
end
fs.writeFile(out, serde.encode("json", scene))
local n1, nAll, nFace = 0, 0, 0
for _, s in sheet.shapes do
	nAll += 1
	if s.face then nFace += 1 end
	if s.d == 1 then n1 += 1 end
end
print(`{id}: height {r3(sheet.height)} radius {r3(sheet.radius)} parts d1 {n1} all {nAll} (faces {nFace}) bones {#sheet.names} max fx {maxfx}`)
