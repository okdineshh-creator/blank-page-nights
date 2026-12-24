--!strict
-- Shardtail's attacks: Glass Sting, Shard Storm and The Last Window, and the three it uses as a wild beast.
-- Whatever it does, there is glass in the air for a moment, and then on the floor.
local Kit = require(game:GetService("ReplicatedStorage").Shared.Kit)
local S = require(script.Parent.Parent.Common.Shapes)
local Steps = require(script.Parent.Steps)
local G = require(script.Parent.Grimfx)
local Ease, Draw = Kit.Ease, Kit.Draw
type D = Kit.Draw

local hex = Color3.fromHex
local HOT, PALE, ROSE, DEEP, VIOLET, AMBER, LEAD = hex("FFE9F0"), hex("FF9DB8"), hex("E4205E"), hex("5C0D36"), hex("6A3BE8"), hex("D8841E"), hex("120E17")
local PANES = { ROSE, VIOLET, DEEP, ROSE, VIOLET, AMBER, ROSE, VIOLET }
local TONE: G.Blow = { hot = HOT, light = PALE, main = ROSE, deep = DEEP, points = 9, dust = false }
local UP = Vector3.new(0, 1, 0)

local function pane(i: number): Color3
	return PANES[i % #PANES + 1]
end

-- one long splinter that points along dir
local function splinter(d: D, at: Vector3, dir: Vector3, long: number, color: Color3, alpha: number, turn: number?)
	local cf = Draw.along(at, dir) * CFrame.Angles(0, turn or 0, 0)
	d:ball(cf, Vector3.new(long * 0.12, long, long * 0.07), color, alpha)
	d:ball(cf * CFrame.new(0, long * 0.08, 0), Vector3.new(long * 0.035, long * 0.86, long * 0.08), HOT, alpha)
end

-- glass breaks at a place: splinters fly along dir and up, tumble, and lie there
local function shatter(d: D, c: any, at: Vector3, dir: Vector3, h: number, n: number, size: number, speed: number, seed: number, life: number?)
	local long = life or 0.9
	if h < 0 or h > long then
		return
	end
	local floor = S.ground(c, at, 0.05).Position.Y
	for i = 1, if d.low then math.ceil(n * 0.45) else n do
		local a, k = i / n * 6.283 + seed, Ease.rand(i * 3.7 + seed)
		local go = Vector3.new(math.cos(a), 0.5 + 1.1 * Ease.rand(i * 1.3 + seed), math.sin(a)) * speed * (0.45 + 0.6 * k) + dir * speed * 0.7
		local spot = at + go * h + UP * (-34 * h * h)
		local lies = spot.Y < floor
		if lies then
			spot = Vector3.new(spot.X, floor, spot.Z)
		end
		local w = size * (0.5 + 0.7 * k)
		local cf = CFrame.new(spot) * (if lies then CFrame.Angles(math.pi / 2, 0, i) else CFrame.Angles(h * 13 + i, h * 9 * k, i * 2))
		d:box(cf, Vector3.new(w * 0.42, w, w * 0.1), pane(i), 1 - Ease.at(h, long * 0.6, long))
	end
end

local Shardtail = {}
Shardtail["shardtail.fight"] = { move = G.prowl({ beat = 0.85, near = 7, far = 13, bank = 5, wide = 90, look = true }), clip = "walk" }

-- ───── Glass Sting ─────
Shardtail["shardtail.basic"] = {
	length = function(c: any): number
		return c.hit + 0.95
	end,
	draw = function(d: D, t: number, c: any)
		local begin = c.hit * 0.46
		local at = S.chest(c.target())
		local from: Vector3 = c.socket("Sting").Position
		if t < begin then
			local x = t / begin
			S.rush(d, c, from, x, 4, 0.4, 9, PALE, 0.9 * x, 3)
			d:light(from, ROSE, 14, 2 * x)
			return
		end
		local start = (c.root :: CFrame) * CFrame.new(0, 5.4, -1)
		local dir = at - start.Position
		dir = if dir.Magnitude < 0.2 then c.root.LookVector else dir.Unit
		if t < c.hit then
			local x = (t - begin) / (c.hit - begin)
			local pos = start.Position:Lerp(at, x)
			splinter(d, pos, dir, 4.6, ROSE, 1, t * 16)
			for k = 1, if d.low then 2 else 5 do
				local behind = pos - dir * (1.2 * k)
				d:box(CFrame.new(behind + Vector3.new(math.sin(k * 5 + t * 20), math.cos(k * 3 + t * 17), 0) * 0.5) * CFrame.Angles(t * 12 + k, k, t * 9), Vector3.new(0.14, 0.62, 0.05), pane(k), 1 - k * 0.15)
			end
			d:beam(pos - dir * math.min(9, 40 * (t - begin)), pos, 0.34, PALE, 0.7)
			d:light(pos, ROSE, 12, 2)
		end
		local h = t - c.hit
		if h >= 0 then
			G.blow(d, c, at, dir, h, 5, TONE, c.seed or 1)
			shatter(d, c, at, dir * 0.6, h, 16, 1.2, 15, c.seed or 1)
			-- it goes in, and three more grow out of the wound
			for k = -1, 1 do
				local out = (dir + Vector3.new(0, 0.5, 0) + Vector3.new(-dir.Z, 0, dir.X) * k * 0.8).Unit
				local long = 4.4 * Ease.outCubic(Ease.at(h, 0.01, 0.09)) * (1 - Ease.at(h, 0.26, 0.42))
				if long > 0.2 then
					splinter(d, at + out * long * 0.5, out, long, if k == 0 then ROSE else VIOLET, 1, k)
				end
			end
		end
	end,
	cues = { { 0.03, "sound", "shardtail.skitter" }, { "hit", "sound", "shardtail.sting" }, { "hit", "shake", 0.2 }, { "hit", "split", 0.3 }, { "hit", "burst" } },
}

-- ───── Shard Storm ─────
local function storm(d: D, t: number, c: any)
	local n = c.attack.count or 3
	local range, angle = c.attack.range or 24, c.attack.angle or 90
	local from = c.root.Position
	local dir = Steps.toward(c, c.to)
	local floor = Steps.facing(Vector3.new(from.X, S.ground(c, from, 0.1).Y, from.Z), from + dir, c.root)
	local tip: Vector3 = c.socket("Sting").Position
	if t < c.hit then
		local x = Ease.at(t, 0, c.hit)
		for i = 1, if d.low then 6 else 14 do
			local a = i / 14 * 6.283 + t * 7
			local r = 3.6 - 2 * x + 0.4 * math.sin(i * 3)
			splinter(d, tip + Vector3.new(math.cos(a) * r, 0.6 * math.sin(i * 1.7 + t * 5), math.sin(a) * r), Vector3.new(-math.sin(a), 0.2, math.cos(a)), 1.5 * x, pane(i), x)
		end
		d:light(tip, ROSE, 18, 2.4 * x)
	end
	for k = 1, n do
		local h = t - G.lands(c, k)
		local last = k == n
		if h >= -0.06 and h < 1.1 then
			local own = math.max(0, h + 0.06)
			local side = if last then 0 elseif k % 2 == 1 then -0.16 else 0.16
			local wide = if last then angle else angle * 0.72
			local many = if last then 20 else 13
			if d.low then
				many = math.ceil(many * 0.45)
			end
			for i = 1, many do
				local a = math.rad(wide * ((i - 0.5) / many - 0.5)) + side
				local go = Ease.outQuad(math.min(1, own / 0.34))
				local far = range * (0.42 + 0.58 * Ease.rand(i * 2.3 + k * 7))
				local way = (floor * CFrame.Angles(0, a, 0)).LookVector
				local stop = floor.Position + way * far
				local start = tip + way * 1.5
				local pos = start:Lerp(stop, go)
				local aim = (stop - start).Unit
				local gone = Ease.at(h, 0.72, 1.05)
				local long = (2.2 + 1.3 * Ease.rand(i + k)) * (if last then 1.25 else 1)
				if go < 1 then
					splinter(d, pos, aim, long, pane(i + k), 1, i)
					d:beam(pos - aim * math.min(6, (pos - start).Magnitude), pos, 0.16, PALE, 0.6 * (1 - go))
				else
					-- stuck in the floor, ringing
					local shake = math.exp(-9 * (h - 0.28)) * 0.1 * math.sin(h * 90 + i)
					d:ball(Draw.along(stop - aim * long * 0.3, aim + Vector3.new(shake, 0, shake)), Vector3.new(long * 0.2, long * (1 - gone), long * 0.08), pane(i + k), 1 - gone)
				end
			end
			S.wave(d, floor * CFrame.Angles(0, side, 0), Ease.at(h, 0, 0.36), 2, range, if last then 1.8 else 1.1, HOT, 1, if k % 2 == 0 then VIOLET else ROSE, wide)
			S.star(d, c, tip + dir * 0.5, (if last then 5.6 else 4) * (1 - Ease.at(h, 0, 0.14)), HOT, 1, k, 9, 0.08, ROSE)
			d:light(floor.Position + dir * range * 0.5 + UP * 3, if k == 2 then VIOLET else ROSE, 30, 2.4 * (1 - Ease.at(h, 0, 0.4)))
		end
	end
end
local function stormEnd(c: any): number
	return S.last(c) + 1.1
end
Shardtail["shardtail.special"] = { length = stormEnd, draw = storm, cues = { { 0.06, "sound", "shardtail.skitter" }, { "each", "sound", "shardtail.shards" }, { "each", "shake", 0.24 }, { "last", "split", 0.4 } } }

-- ───── The Last Window ─────
-- 0.55 a round window opens in the sky, petal by petal. 1.20 its light falls on the enemies and holds them. 1.60 the sting goes through it.
local HIT, OVER = 1.6, 2.8
local BIG, BACK = 2.2, 22
local HANG, ROUND = 25, 13
local function rose(d: D, cf: CFrame, r: number, t: number, alpha: number)
	local flat = CFrame.Angles(math.pi / 2, 0, 0)
	for i = 1, 20 do
		local own = Ease.outCubic(Ease.at(t, 0.5 + 0.02 * i, 0.68 + 0.02 * i))
		if own > 0.02 then
			local spoke = cf * CFrame.Angles(0, 0, i / 20 * 2 * math.pi)
			local long = if i % 2 == 0 then 0.86 else 0.6
			local at = spoke * CFrame.new(0, r * (0.14 + 0.5 * long * own), 0)
			local size = Vector3.new(r * (if i % 2 == 0 then 0.1 else 0.13), r * long * own, 0.5)
			d:ball(at, size + Vector3.new(0.7, 0.7, -0.24), LEAD, alpha, "smooth")
			d:ball(at, size, if i % 2 == 0 then ROSE else VIOLET, alpha * (0.72 + 0.12 * math.sin(t * 6 + i)))
			d:ball(at * CFrame.new(0, 0, -0.1), Vector3.new(size.X * 0.16, size.Y * 0.86, 0.5), if i % 4 == 0 then HOT else PALE, alpha * 0.9)
			if not d.low then
				if i % 2 == 1 then
					d:box(spoke * CFrame.new(0, r * 0.88 * own, 0) * CFrame.Angles(0, 0, math.pi / 4), Vector3.new(r * 0.08, r * 0.08, 0.5), AMBER, alpha * own)
				end
			end
		end
	end
	for i = 1, 6 do
		local own = Ease.at(t, 0.48 + 0.04 * i, 0.6 + 0.04 * i)
		d:ball(cf * CFrame.Angles(0, 0, i / 6 * 2 * math.pi) * CFrame.new(0, r * 0.2, 0), Vector3.new(r * 0.07, r * 0.3, 0.6) * math.max(0.05, own), if i % 2 == 0 then PALE else ROSE, alpha * own)
	end
	local ring = Ease.at(t, 0.44, 0.9)
	d:ring(cf * flat, r, 1.1, LEAD, alpha * ring, 360 * ring, "smooth")
	d:ring(cf * flat, r * 1.05, 0.34, PALE, alpha * ring, 360 * ring)
	d:ring(cf * flat, r * 0.33, 0.5, LEAD, alpha * ring, 360, "smooth")
	d:ball(cf, Vector3.new(r * 0.1, r * 0.1, 0.8), HOT, alpha * Ease.at(t, 0.44, 0.56))
end
-- the hall it came out of: tall windows between black pillars
local function hall(d: D, t: number, c: any)
	local place = c.realm
	if not place then
		return
	end
	local Realm = Kit.Realm
	local n = if d.low then 7 else 13
	for i = 1, n do
		local high = (32 + 8 * Ease.rand(i * 3.3)) * place.sky
		local angle = i / n * 360 + 10
		local cf = Realm.edge(place, angle, high * 0.5 - 1, 5)
		local on = Ease.at(t, 0.05 + 0.04 * i, 0.3 + 0.04 * i) * place.sky
		d:box(cf, Vector3.new(13, high, 3), hex("241E2C"), 1, "slate")
		d:box(cf * CFrame.new(0, high * 0.5, 0) * CFrame.Angles(0, 0, math.pi / 4), Vector3.new(9.2, 9.2, 2.9), hex("241E2C"), 1, "slate")
		if on > 0.05 then
			for k = -1, 1, 2 do
				d:box(cf * CFrame.new(k * 2.5, -high * 0.04, -1.7), Vector3.new(4, high * 0.78 * on, 0.4), if (i + k) % 3 == 0 then DEEP else hex("33196E"), 0.95)
				if not d.low then
					d:box(cf * CFrame.new(k * 2.5, high * 0.12 * (if i % 2 == 0 then k else -k), -1.95), Vector3.new(3.2, high * 0.2, 0.3), if i % 2 == 0 then hex("A3123F") else hex("8A4E12"), 0.9 * on)
				end
			end
			d:box(cf * CFrame.new(0, high * 0.45, -1.7) * CFrame.Angles(0, 0, math.pi / 4), Vector3.new(4.4, 4.4, 0.4), if i % 2 == 0 then hex("8A4E12") else hex("A3123F"), 0.9 * on)
		end
	end
end
local function hang(c: any): CFrame
	-- over the enemies, tilted so that both the fighter and the enemies see it
	return Steps.stage(c) * CFrame.new(0, HANG, 1) * CFrame.Angles(math.rad(-52), 0, 0)
end
Shardtail["shardtail.ultimate"] = {
	hit = HIT,
	length = OVER,
	blows = { 0 },
	scene = {
		-- the tail curls over the page and stings it. The page cracks
		page = function(d: D, cf: CFrame, x: number, out: number, t: number)
			local tail = { { 0.3, -1.44 }, { 0.74, -1.1 }, { 0.98, -0.6 }, { 0.98, -0.06 }, { 0.76, 0.42 }, { 0.36, 0.7 }, { -0.08, 0.74 }, { -0.4, 0.52 } }
			for i = 1, #tail - 1 do
				local own = Ease.back(Ease.at(x, i * 0.07, i * 0.07 + 0.24))
				if own > 0.05 then
					local p, q = tail[i], tail[i + 1]
					local wide = (0.6 - 0.05 * i) * own
					local ax, ay = p[1] + (q[1] - p[1]) * 0.1, p[2] + (q[2] - p[2]) * 0.1
					local bx, by = p[1] + (q[1] - p[1]) * 0.86, p[2] + (q[2] - p[2]) * 0.86
					G.stroke(d, cf, ax, ay, bx, by, wide, if i % 2 == 0 then VIOLET else ROSE, 1, 0.07)
					G.stroke(d, cf, ax, ay, bx, by, wide * 0.7, hex(if i % 2 == 0 then "24125E" else "5A0C2A"), 1, 0.09)
					-- a spike on the back of every plate
					local nx, ny = q[2] - p[2], p[1] - q[1]
					local n = math.sqrt(nx * nx + ny * ny)
					local mx, my = (ax + bx) / 2 + nx / n * wide * 0.6, (ay + by) / 2 + ny / n * wide * 0.6
					G.spot(d, cf, mx, my, 0.1 * own, 0.36 * own, PALE, 1, 0.08, math.deg(math.atan2(nx, ny)))
				end
			end
			local sting = Ease.back(Ease.at(x, 0.58, 0.9))
			G.spot(d, cf, -0.46, 0.36, 0.34 * sting, 0.4 * sting, ROSE, 1, 0.1, 20)
			G.spot(d, cf, -0.38, 0.02, 0.13 * sting, 0.62 * sting, HOT, 1, 0.12, -18)
			for i = 1, 11 do
				local a, long = i / 11 * 6.283 + 0.3, (0.7 + 0.9 * Ease.rand(i * 2.3)) * out
				local bend = a + 0.5 * (Ease.rand(i * 5.1) - 0.5)
				local mx, my = -0.22 + math.sin(a) * long * 0.5, -0.2 + math.cos(a) * long * 0.5
				G.stroke(d, cf, -0.22, -0.2, mx, my, 0.07, HOT, 1, 0.12)
				G.stroke(d, cf, mx, my, mx + math.sin(bend) * long * 0.6, my + math.cos(bend) * long * 0.6, 0.04, PALE, 1, 0.12)
			end
		end,
		realm = { sky = { "4A1230", "260F3C", "100A1C", "060409" }, floor = { "120F18", "1C1624", "2A1A30" }, rim = "E4205E", things = hall },
		beast = function(t: number, c: any): (CFrame, number)
			local rise = Ease.outCubic(Ease.at(t, 0, 0.3))
			return Steps.stage(c) * CFrame.new(0, -14 * (1 - rise) - 16 * Ease.inCubic(Ease.at(t, 2.4, OVER)), BACK), BIG
		end,
		camera = function(t: number, c: any): (Vector3, Vector3, number, number?)
			local f = Steps.stage(c)
			local function at(x: number, y: number, z: number): Vector3
				return (f * CFrame.new(x, y, z)).Position
			end
			if t < 0.6 then
				-- it rears up in front of us, both blades open
				local x = Ease.smooth(Ease.at(t, 0, 0.6))
				return at(6 - 2.5 * x, 2.2 + 0.6 * x, 7.5 - 1 * x), at(0, 7 + 4 * x, BACK), 68 - 4 * x, math.rad(-4 * x)
			elseif t < 1.16 then
				-- lying on the floor with the enemies: the window opens over us like a flower
				local x = Ease.at(t, 0.6, 1.16)
				return at(-5 + 1 * x, 1.6, -11 + 1.5 * x), at(0, HANG - 5, 3), 82 - 6 * x, math.rad(10 * x)
			elseif t < HIT - 0.01 then
				-- from above, through the coloured glass, and the sting comes straight at us
				local x = Ease.smooth(Ease.at(t, 1.16, HIT))
				return at(4 - 3 * x, 49 - 6 * x, 9 + 2 * x), at(0, 6, 4), 58 - 5 * x, math.rad(-12 + 6 * x)
			end
			local x = Ease.outCubic(Ease.at(t, HIT, OVER))
			return at(-29 - 5 * x, 7 + 7 * x, -20 - 5 * x), at(0, 13 - 6 * x, 4), 72, math.rad(3 - 3 * x)
		end,
		dim = function(t: number): number
			return 0.2 * Ease.at(t, 0, 0.3) * (1 - Ease.at(t, 2.3, OVER))
		end,
		tint = function(t: number): (Color3, number)
			return DEEP, 0.14 * Ease.at(t, 0.5, 1.2) * (1 - Ease.at(t, 2.2, OVER))
		end,
	},
	draw = function(d: D, t: number, c: any)
		local f = Steps.stage(c)
		local mid = f.Position
		local sky = hang(c)
		if t < HIT then
			rose(d, sky, ROUND, t, 1)
			-- its light falls through every petal
			local fall = Ease.smooth(Ease.at(t, 0.95, 1.25))
			if fall > 0 then
				for i = 1, if d.low then 6 else 12 do
					local a = i / 12 * 2 * math.pi
					local top = (sky * CFrame.Angles(0, 0, a) * CFrame.new(0, ROUND * 0.62, 0)).Position
					local foot = (f * CFrame.new(-math.sin(a) * 9.5, 0.1, -math.cos(a) * 9.5)).Position
					local color = if i % 3 == 0 then AMBER elseif i % 3 == 1 then ROSE else VIOLET
					d:beam(top, top:Lerp(foot, fall), 1.7, color, 0.2)
					if fall > 0.96 then
						d:ball(CFrame.new(foot) * f.Rotation * CFrame.Angles(0, -a, 0), Vector3.new(4, 0.1, 7.4), color, 0.66)
					end
				end
				d:light(mid + UP * 9, PALE, 46, 1.8 * fall)
			end
			-- glass grows up around their feet
			for i = 1, if d.low then 6 else 12 do
				local a, own = i * 2.4, Ease.outCubic(Ease.at(t, 1.16 + 0.02 * i, 1.34 + 0.02 * i))
				if own > 0.02 then
					local out = Vector3.new(math.cos(a), 0, math.sin(a)) * (3 + 5.5 * Ease.rand(i * 1.7))
					splinter(d, mid + out + UP * 2 * own, UP + out * 0.03, 5.4 * own, pane(i), 1, i)
				end
			end
			-- the sting
			local jab = Ease.at(t, HIT - 0.09, HIT)
			if jab > 0 then
				local tip = c.socket("Sting").Position
				local to = tip:Lerp(sky.Position, Ease.inCubic(jab))
				d:beam(tip, to, 1.8, ROSE, 0.9)
				d:beam(tip, to, 0.8, HOT, 1)
			end
			return
		end
		local h = t - HIT
		S.split(d, c, 0.45 * (1 - Ease.at(h, 0, 0.3)), 0.8 * (1 - Ease.at(h, 0, 0.3)), function(off, color, alpha)
			S.star(d, c, sky.Position + off, 26 * Ease.outQuint(Ease.at(h, 0, 0.16)), color, alpha, 0.3, 12, 0.05)
		end)
		-- cracks run over nothing, then the whole sky comes down
		local floor = S.ground(c, mid, 0).Position.Y
		local n = if d.low then 34 else 84
		for i = 1, n do
			local a, r = i * 2.39996, ROUND * math.sqrt(i / n)
			local from = (sky * CFrame.new(math.cos(a) * r, math.sin(a) * r, 0)).Position
			local out = (from - sky.Position) * (0.5 + 0.9 * Ease.rand(i * 1.1)) + f:VectorToWorldSpace(Vector3.new(0, 7 * Ease.rand(i * 5.3), -5))
			local own = math.max(0, h - 0.0016 * i)
			local size = 1.2 + 2.6 * Ease.rand(i * 3.1)
			local land = (math.sqrt(out.Y * out.Y + 4 * 38 * (from.Y - floor)) + out.Y) / (2 * 38)
			local go = math.min(own, land)
			local pos = from + out * go - UP * 38 * go * go
			local color = pane(i)
			local gone = Ease.at(t, 2.55, OVER)
			if own < land then
				d:box(CFrame.new(pos) * CFrame.Angles(own * 6 + i, own * 5 * Ease.rand(i), i * 2), Vector3.new(size * 0.55, size, 0.14), color, 0.95)
			else
				local lean = (out * Vector3.new(1, 0, 1) + UP * -13).Unit
				d:ball(Draw.along(Vector3.new(pos.X, floor + size * 0.3, pos.Z), lean), Vector3.new(size * 0.3, size * 1.5, size * 0.1), color, 1 - gone)
				if own - land < 0.1 and i % 5 == 0 then
					d:ring(CFrame.new(pos.X, floor + 0.1, pos.Z), 0.6 + 14 * (own - land), 0.2, PALE, 0.9)
				end
			end
		end
		-- and what grew around them bursts
		for i = 1, if d.low then 7 else 15 do
			local a = i / 15 * 6.283
			local dir = (Vector3.new(math.cos(a), 0.75 + 0.5 * Ease.rand(i * 2.1), math.sin(a))).Unit
			local long = (9 + 7 * Ease.rand(i * 4.3)) * Ease.outQuint(Ease.at(h, 0, 0.16)) * (1 - Ease.at(h, 0.5, 0.95))
			if long > 0.3 then
				splinter(d, mid + UP + dir * long * 0.5, dir, long, pane(i), 1, a)
			end
		end
		for k = 0, 2 do
			S.wave(d, CFrame.new(mid + UP * (0.3 + 0.6 * k)), Ease.at(h, 0.06 * k, 0.55 + 0.1 * k), 3, 32 - 5 * k, 2.8 - 0.7 * k, if k == 0 then PALE elseif k == 1 then VIOLET else ROSE, 1, if k == 1 then LEAD else DEEP)
		end
		G.blow(d, c, mid + UP * 3, UP, h, 10, TONE, 4)
		d:motes(CFrame.new(mid + UP * 2), t, { n = 26, radius = 17, height = 20, color = PALE, size = 0.34, period = 1.2, alpha = 1 - Ease.at(h, 0.6, 1.2) })
		d:light(mid + UP * 10, PALE, 70, 3.2 * (1 - Ease.at(h, 0, 0.7)))
	end,
	stay = 5,
	-- the floor stays full of glass, and the colours of the window lie on it a little longer than the window did
	after = function(d: D, t: number, c: any, depth: any)
		local f = Steps.stage(c)
		local long = if depth then depth.after else 5
		local on = Ease.at(t, 0.3, 0.9) * (1 - Ease.at(t, long - 1, long))
		for i = 1, if d.low then 6 else 12 do
			local a = i / 12 * 2 * math.pi + t * 0.05
			d:ball(CFrame.new(S.ground(c, (f * CFrame.new(-math.sin(a) * 8.5, 0, -math.cos(a) * 8.5)).Position, 0.05).Position) * f.Rotation * CFrame.Angles(0, -a, 0), Vector3.new(3.6, 0.1, 6.8), if i % 3 == 0 then AMBER elseif i % 3 == 1 then ROSE else VIOLET, (0.4 + 0.1 * math.sin(t * 2 + i)) * on)
		end
		if t > OVER - HIT then
			for i = 1, if d.low then 10 else 24 do
				local a, r = i * 2.4, 4 + 11 * Ease.rand(i * 1.9)
				local size = (1.4 + 2 * Ease.rand(i * 3.1)) * (1 - Ease.at(t, long - 1.2 + 0.03 * i, long - 0.5 + 0.02 * i))
				if size > 0.1 then
					local foot = S.ground(c, f.Position + Vector3.new(math.cos(a), 0, math.sin(a)) * r, size * 0.35).Position
					d:ball(Draw.along(foot, UP + Vector3.new(math.cos(i), 0, math.sin(i * 3)) * 0.5), Vector3.new(size * 0.3, size * 1.4, size * 0.1), pane(i), 1)
				end
			end
		end
		d:motes(CFrame.new(f.Position), t, { n = 12, radius = 14, height = 7, color = PALE, size = 0.2, period = 2.2, alpha = on })
	end,
	cues = {
		{ 0.04, "sound", "shardtail.cry" }, { 0.5, "sound", "shardtail.skitter" }, { 1.2, "vignette", 0.5, "8A1D6B" }, { 1.5, "sound", "shardtail.sting" },
		{ "hit", "sound", "shardtail.prism" }, { "hit", "impact", 0.06 }, { "hit", "stop", 0.07 }, { "hit", "shake", 0.9 }, { "hit", "split", 1 }, { 2.15, "sound", "shardtail.shards" }, { 2.15, "shake", 0.4 },
	},
}

-- ───── wild ─────
Shardtail["shardtail.wild1"] = {
	length = function(c: any): number
		return c.hit + 0.9
	end,
	draw = function(d: D, t: number, c: any)
		local h = t - c.hit
		local at = (c.root * CFrame.new(0, 2.4, -3.8)).Position
		if h > -0.1 then
			for k, roll in { 0.7, -0.7 } do
				G.claws(d, c, at, Ease.at(h, -0.1 + 0.07 * k, 0.34 + 0.07 * k), 6, roll, HOT, if k == 1 then ROSE else VIOLET, 2)
			end
		end
		if h >= 0 then
			shatter(d, c, at, c.root.LookVector * 0.6, h, 14, 1, 14, 3)
			G.blow(d, c, at, c.root.LookVector, h, 5, TONE, 2)
		end
	end,
	cues = { { 0.05, "sound", "shardtail.skitter" }, { "hit", "sound", "shardtail.claw" }, { "hit", "shake", 0.35 } },
}
Shardtail["shardtail.wild2"] = { length = stormEnd, draw = storm, cues = { { 0.06, "sound", "shardtail.skitter" }, { "each", "sound", "shardtail.shards" }, { "each", "shake", 0.26 } } }
Shardtail["shardtail.wild3"] = {
	length = function(c: any): number
		return c.hit + 1.3
	end,
	draw = function(d: D, t: number, c: any)
		local at: Vector3 = S.hit(c, 1).at
		local r = c.attack.radius or 12
		local h = t - c.hit
		local over = CFrame.new(at + UP * 15) * CFrame.Angles(math.pi / 2, t * 0.3, 0)
		if h < 0 then
			local x = Ease.at(t, 0, c.hit)
			rose(d, over, r * 0.75, 0.44 + 1 * x, 1)
			for i = 1, 6 do
				local a = i / 6 * 2 * math.pi
				local out = Vector3.new(math.cos(a), 0, math.sin(a)) * r * 0.6
				d:beam(at + UP * 15 + out * 0.6, at + out, 1.2, pane(i), 0.2 * x)
			end
			return
		end
		shatter(d, c, at + UP * 13 * (1 - Ease.at(h, 0, 0.3)), Vector3.zero, h, 30, 2, r * 1.4, 5, 1.2)
		for i = 1, if d.low then 6 else 12 do
			local a = i / 12 * 6.283
			local dir = Vector3.new(math.cos(a), 0.9, math.sin(a)).Unit
			local long = r * 0.7 * Ease.outQuint(Ease.at(h, 0, 0.16)) * (1 - Ease.at(h, 0.6, 1.1))
			if long > 0.3 then
				splinter(d, at + dir * long * 0.5, dir, long, pane(i), 1, a)
			end
		end
		G.blow(d, c, at + UP * 2, UP, h, r * 0.8, TONE, 5)
	end,
	cues = { { 0.1, "sound", "shardtail.cry" }, { "hit", "sound", "shardtail.prism" }, { "hit", "shake", 0.7 }, { "hit", "split", 0.5 } },
}

return Shardtail
