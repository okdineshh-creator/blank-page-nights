--!strict
-- Ash Imp's attacks: Quick Scratch, Spark Handful and The Whole Box, and the three it uses as a wild beast.
-- Everything it can do, it does with a match.
local Kit = require(game:GetService("ReplicatedStorage").Shared.Kit)
local S = require(script.Parent.Parent.Common.Shapes)
local Blow = require(script.Parent.Parent.Bosses.Parts.blow)
local Steps = require(script.Parent.Steps)
local G = require(script.Parent.Grimfx)
local Tierfx = require(script.Parent.Tierfx)
local Ease, Blaze = Kit.Ease, Kit.Blaze
type D = Kit.Draw

local hex = Color3.fromHex
local SPARK, EMBER, RED, ASH, CHAR = hex("FFD08A"), hex("FF7A22"), hex("BC3A2C"), hex("8C857D"), hex("2A2527")
local WOOD, WOOD_END = hex("B08C60"), hex("8A6B45")
local TONE: G.Blow = { hot = hex("FFE7BE"), light = SPARK, main = EMBER, deep = CHAR, points = 5, sparks = 12, dust = false }
local CUT = { { hex("8A2A10"), hex("F2621C"), hex("8A2A10") }, { hex("FFC466"), hex("FFF3DA"), hex("FFC466") } }
local FAN = { { hex("8A2A10"), hex("F2621C"), hex("FFC466") }, { hex("FFC466"), hex("FFF3DA"), hex("FFC466") } }
local UP = Vector3.new(0, 1, 0)

local Ashimp = {}
Ashimp["ashimp.fight"] = { move = G.prowl({ beat = 0.46, near = 4.5, far = 11 }), clip = "run" }

-- a match, from its lower end to its head. burnt 0: new, 1: black. lit: it burns. thick: of the wood
local function match(d: D, foot: Vector3, way: Vector3, long: number, thick: number, burnt: number, alpha: number)
	local along = CFrame.lookAt(foot, foot + way, if math.abs(way.Unit.Y) > 0.98 then Vector3.new(1, 0, 0) else UP)
	-- the black comes down from the head
	local good = long * (1 - 0.82 * burnt)
	if good > 0.1 then
		d:box(along * CFrame.new(0, 0, -good / 2), Vector3.new(thick, thick, good), WOOD, alpha, "wood")
		d:box(along * CFrame.new(0, 0, -0.06), Vector3.new(thick * 1.02, thick * 1.02, 0.12), WOOD_END, alpha, "wood")
	end
	if burnt > 0.02 then
		d:box(along * CFrame.new(0, 0, -(good + long) / 2), Vector3.new(thick * 0.84, thick * 0.84, long - good), CHAR, alpha, "basalt")
		d:box(along * CFrame.new(0, 0, -good), Vector3.new(thick * 1.04, thick * 1.04, 0.16), EMBER, alpha * (1 - Ease.at(burnt, 0.8, 1)))
	end
	d:ball(along * CFrame.new(0, 0, -long - thick * 0.3), Vector3.new(1.5, 1.5, 1.9) * thick, if burnt > 0.3 then CHAR else RED, alpha, "sand")
end

-- sparks that fly out over the ground inside an angle, each one a short line, and burn on where they land
local function fan(d: D, from: CFrame, h: number, range: number, angle: number, seed: number)
	if h < 0 or h > 0.8 then
		return
	end
	local x = Ease.outCubic(math.min(1, h / 0.34))
	local fade = 1 - Ease.at(h, 0.34, 0.8)
	local n = if d.low then 7 else 17
	for i = 1, n do
		local a = math.rad(angle) * ((i - 0.5) / n - 0.5 + 0.03 * math.sin(i * 7 + seed))
		local way = (from * CFrame.Angles(0, a, 0)).LookVector
		local own = range * (0.55 + 0.45 * Ease.rand(i * 3.7 + seed))
		local high = 2.6 * (1 - x) + 3.4 * x * (1 - x) * Ease.rand(i * 1.9 + seed) + 0.35
		local at = from.Position + way * own * x + UP * high
		if h < 0.36 then
			local back = at - way * (1.2 + 3.4 * (1 - x)) + UP * 0.5 * (1 - x)
			d:lick(back, back:Lerp(at, 0.33), back:Lerp(at, 0.66), at, 0.05, 0.42, FAN[1], { 0, 0.7, 1, 1 }, 1, "soft")
			d:ball(CFrame.new(at), Vector3.one * 0.34, SPARK, 1)
		elseif i % (if d.low then 3 else 2) == 0 then
			G.flame(d, from.Position + way * own + UP * 0.2, 2.1 * fade, (h * 2.4 + i * 0.3) % 1, h, i + seed)
		end
	end
	local r = 4 + (range - 5) * x
	-- the front of the fire: from the middle to both sides
	for side = -1, 1, 2 do
		local half = side * math.rad(angle) / 2
		Blow.arc(d, from + UP * 0.9, r, half, 0, 2.6 * (1 - x) + 0.6, FAN[1], (1 - Ease.at(h, 0.2, 0.42)) * 0.95, "soft")
		Blow.arc(d, from + UP * 1.0, r, half * 0.94, 0, 0.5 * (1 - x) + 0.12, FAN[2], 1 - Ease.at(h, 0.16, 0.36), "hard")
	end
end

-- ───── Quick Scratch: left, right, both, and gone again ─────
local AGAIN = { 0, 0.14, 0.3 }
Ashimp["ashimp.basic"] = {
	length = function(c: any): number
		return c.hit + 1.0
	end,
	move = function(t: number, c: any): CFrame?
		if t > c.hit + 0.62 then
			return nil
		end
		local at = G.dash(math.min(t, c.hit), c, 3.2, 5, 0.5)
		-- it springs up for the last one, and off again
		local off = Ease.at(t, c.hit + 0.42, c.hit + 0.62)
		return at * CFrame.new(0, 0, 5 * off)
	end,
	draw = function(d: D, t: number, c: any)
		local at = S.chest(c.target())
		local way = Steps.toward(c, at)
		for i, late in AGAIN do
			local h = t - c.hit - late
			if h >= 0 then
				local lean = if i == 1 then 40 elseif i == 2 then -42 else 88
				for k = -1, 1 do
					Tierfx.cut(d, c, Tierfx.nearer(d, c, at + UP * (if i < 3 then 0.75 * k else 0.2), 3) + (if i == 3 then S.eye(d, c).RightVector * 1.1 * k else Vector3.zero), h - 0.015 * math.abs(k), lean, (if i == 3 then 8 else 6.4) - 1.4 * math.abs(k), 0.8 - 0.2 * math.abs(k), CUT)
				end
				G.blow(d, c, at, way, h, if i == 3 then 4.4 else 2.8, TONE, i)
				d:sparks(at, h, { n = if d.low then 6 else 14, seed = i * 5, color = SPARK, color2 = EMBER, up = UP, speed = 17, spread = 0.7, gravity = 34, size = 0.12, long = 0.6, life = 0.6 })
			end
		end
	end,
	cues = { { 0.02, "sound", "ashimp.dart" }, { "hit", "sound", "ashimp.scratch" }, { "hit", "shake", 0.1 }, { "hit", "burst" }, { "last", "split", 0.14 } },
}

-- ───── Spark Handful: it lights its tail on the floor and throws the fire over its head, three times ─────
Ashimp["ashimp.special"] = {
	length = function(c: any): number
		return c.hit + 2 * (c.attack.gap or 0.22) + 1
	end,
	draw = function(d: D, t: number, c: any)
		local home: CFrame = c.home or c.root
		local floor = S.ground(c, home.Position, 0.05).Position
		-- the match goes along the floor behind it
		local x = Ease.at(t, 0.24, 0.44)
		if x > 0 and t < 0.9 then
			local back = -home.LookVector * 2.6
			local a, b = floor + back - home.RightVector * 2.4, floor + back + home.RightVector * 2.4 * (2 * x - 1)
			d:lick(a, a:Lerp(b, 0.33) + back * 0.3, a:Lerp(b, 0.66) + back * 0.3, b, 0.1, 0.5, FAN[2], { 0, 0.6, 1, 1 }, 1 - Ease.at(t, 0.44, 0.7), "soft")
			d:sparks(b + UP * 0.2, t - 0.24, { n = if d.low then 6 else 16, seed = 3, color = SPARK, color2 = EMBER, up = UP, speed = 13, spread = 0.6, gravity = 30, size = 0.12, long = 0.7, life = 0.55 })
		end
		local way = Steps.toward(c, c.to)
		local from = CFrame.lookAt(floor + UP * 0.2, floor + UP * 0.2 + way)
		for i = 0, 2 do
			local h = t - c.hit - i * (c.attack.gap or 0.22)
			fan(d, from, h, c.attack.range or 24, c.attack.angle or 90, i * 4 + 1)
			if h >= 0 and h < 0.3 then
				d:light(from.Position + way * 5 + UP * 3, EMBER, 22, 3 * (1 - h / 0.3))
			end
		end
		for i = 1, #c.hits do
			local one = S.hit(c, i)
			G.blow(d, c, one.at, way, t - one.t, 3, TONE, i)
		end
	end,
	cues = { { 0.24, "sound", "ashimp.match" }, { 0.44, "sound", "ashimp.ignite" }, { "each", "sound", "ashimp.spit" }, { "each", "shake", 0.18 }, { "last", "split", 0.2 } },
}

-- ───── The Whole Box: every match it has, stood up against each other around them, and one that is already lit ─────
local HIT, OVER = 0.8, 1.7
local BIG = 2.3
local function pile(d: D, mid: Vector3, t: number, h: number, r: number, high: number, n: number, alpha: number)
	for i = 1, n do
		local x = Ease.at(t, 0.1 + 0.4 * (i * 5 % n) / n, 0.34 + 0.4 * (i * 5 % n) / n)
		if x > 0 then
			local a = i / n * 2 * math.pi + 0.2 * math.sin(i * 4)
			local out = Vector3.new(math.cos(a), 0, math.sin(a))
			local foot = mid + out * r * (0.94 + 0.12 * Ease.rand(i)) + UP * (26 * (1 - Ease.inCubic(x)) - 0.4)
			-- burnt ones sink into the fire
			local sink = Ease.inCubic(Ease.at(h, 0.7 + 0.1 * (i % 3), 1.5 + 0.1 * (i % 3)))
			local lean = 0.62 + 0.9 * sink
			local way = (UP - out * lean + Vector3.new(-out.Z, 0, out.X) * 0.12 * math.sin(i * 3)).Unit
			match(d, foot, way, high * (0.9 + 0.2 * Ease.rand(i * 2.3)), 0.95, Ease.at(h, 0.02, 0.8), alpha)
		end
	end
end
Ashimp["ashimp.ultimate"] = {
	hit = HIT,
	length = OVER,
	scene = {
		beast = function(t: number, c: any): (CFrame, number)
			local home: CFrame = c.home or c.root
			local go = Ease.smooth(Ease.at(t, 0.2, 0.72)) * (1 - Ease.smooth(Ease.at(t, 1.0, 1.4)))
			local dir, far = Steps.toward(c, c.to)
			local base = Vector3.new(home.Position.X, home.Position.Y, home.Position.Z)
			local size = 0.72 + (BIG - 0.72) * go
			-- beside the pile, so that everybody sees what burns
			local beside = Vector3.new(-dir.Z, 0, dir.X) * 9
			return Steps.facing(base + (dir * math.max(0, far - 9) + beside) * go + UP * 3 * math.sin(go * math.pi), c.to, home), size
		end,
		dim = function(t: number): number
			return 0.3 * Ease.at(t, 0, 0.5) * (1 - Ease.at(t, HIT, HIT + 0.2))
		end,
		tint = function(t: number): (Color3, number)
			return EMBER, 0.24 * (if t >= HIT then 1 - Ease.at(t, HIT, HIT + 0.35) else 0)
		end,
	},
	draw = function(d: D, t: number, c: any)
		local f = Steps.stage(c)
		local mid = Vector3.new(f.Position.X, S.ground(c, f.Position, 0).Y, f.Position.Z)
		local h = t - HIT
		local n = if d.low then 6 else 12
		pile(d, mid, t, h, 8.4, 15, n, 1)
		for i = 1, n do
			local fell = t - (0.34 + 0.4 * (i * 5 % n) / n)
			if fell >= 0 and fell < 0.3 and i % 2 == 0 then
				local a = i / n * 2 * math.pi + 0.2 * math.sin(i * 4)
				local at = mid + Vector3.new(math.cos(a), 0, math.sin(a)) * 8.4
				S.wave(d, CFrame.new(at + UP * 0.2), fell / 0.3, 0.6, 3.4, 0.6, ASH, 0.8)
				d:emit("dust", CFrame.new(at + UP * 0.4), Vector3.new(1, 0.3, 1), 0.7, 1.5)
			end
		end
		if h >= 0 then
			Blaze.blast(d, mid, h, 10)
			Blaze.column(d, mid + UP * 3, t, Ease.at(h, 0, 0.9), 8, 30, 7, true)
			local n2 = if d.low then 8 else 24
			for i = 1, n2 do
				local a = i / n2 * 2 * math.pi
				local own = t * 2.4 + i * 0.41
				local out = Vector3.new(math.cos(a), 0, math.sin(a))
				local at = mid + out * (if i % 3 == 0 then 4 else 9.6) + UP * (if i % 3 == 0 then 6 else 0.2)
				G.flame(d, at, (8 + 7 * Ease.rand(i * 1.7)) * Ease.outCubic(Ease.at(h, 0, 0.1)) * (1 - Ease.at(h, 0.6, 0.9)), own % 1, t, i + math.floor(own), out * -0.5)
			end
			d:emit("blaze", CFrame.new(mid + UP * 6), Vector3.new(9, 7, 9), 1.5, 2.4 * (1 - Ease.at(h, 0.45, 0.8)))
			S.wave(d, CFrame.new(mid + UP * 0.45), Ease.at(h, 0, 0.45), 3, 19, 2, SPARK, 1, EMBER)
			G.rubble(d, mid + UP * 2, h, if d.low then 6 else 16, 0.7, 21, 5, EMBER)
			d:sparks(mid + UP * 4, h, { n = if d.low then 12 else 40, seed = 9, color = SPARK, color2 = EMBER, up = UP, speed = 34, spread = 0.45, gravity = 26, size = 0.2, long = 0.9, life = 1.1 })
			d:light(mid + UP * 6, EMBER, 52, 4 * (1 - Ease.at(h, 0.1, 0.9)))
		end
	end,
	stay = 2.4,
	-- the burnt ends lie on top of each other and glow for a while
	after = function(d: D, t: number, c: any, depth: any)
		local f = Steps.stage(c)
		local mid = Vector3.new(f.Position.X, S.ground(c, f.Position, 0).Y, f.Position.Z)
		local long = if depth then depth.after else 2.4
		local on = 1 - Ease.at(t, long - 0.8, long)
		Blaze.char(d, mid, 9, on, 5)
		for i = 1, if d.low then 4 else 9 do
			local a = i * 2.4
			local out = Vector3.new(math.cos(a), 0, math.sin(a))
			match(d, mid + out * (3 + 4 * Ease.rand(i)) + UP * 0.3, (Vector3.new(-out.Z, 0.06, out.X) - out * 0.5).Unit, 5 + 3 * Ease.rand(i * 3), 0.7, 1, on)
			if i % 2 == 0 then
				local own = t * 1.6 + i * 0.3
				G.flame(d, mid + out * (2 + 4 * Ease.rand(i)) + UP * 0.2, 2.6 * on * (1 - Ease.at(t, 0.8, long)), own % 1, t, i + math.floor(own))
			end
		end
		d:emit("embers", CFrame.new(mid + UP), Vector3.new(9, 0.6, 9), 0.6, 1.4 * on)
		d:light(mid + UP * 2, EMBER, 18, 1.4 * on)
	end,
	cues = {
		{ 0.05, "sound", "ashimp.laugh" }, { 0.36, "sound", "ashimp.rattle" }, { 0.36, "shake", 0.16 }, { 0.55, "shake", 0.2 }, { 0.62, "sound", "ashimp.match" },
		{ "hit", "sound", "ashimp.slam" }, { "hit", "sound", "ashimp.ignite" }, { "hit", "shake", 0.6 }, { "hit", "stop", 0.05 }, { "hit", "split", 0.4 },
	},
}

-- ───── wild ─────
Ashimp["ashimp.wild1"] = {
	length = function(c: any): number
		return c.hit + 0.9
	end,
	draw = function(d: D, t: number, c: any)
		local at = (c.root * CFrame.new(0, 2.2, -3)).Position
		for i, late in AGAIN do
			local h = t - c.hit - late * 0.7
			Tierfx.cut(d, c, Tierfx.nearer(d, c, at, 2), h, if i == 1 then 40 elseif i == 2 then -42 else 88, 7, 1, CUT)
			G.blow(d, c, at, c.root.LookVector, h, 3, TONE, i)
		end
	end,
	cues = { { 0.05, "sound", "ashimp.dart" }, { "hit", "sound", "ashimp.scratch" }, { "hit", "shake", 0.2 } },
}
Ashimp["ashimp.wild2"] = {
	length = function(c: any): number
		return c.hit + 2 * (c.attack.gap or 0.3) + 0.9
	end,
	draw = function(d: D, t: number, c: any)
		local floor = S.ground(c, c.root.Position, 0.25).Position
		local from = CFrame.new(floor) * c.root.Rotation
		for i = 0, (c.attack.count or 3) - 1 do
			fan(d, from, t - c.hit - i * (c.attack.gap or 0.3), c.attack.range or 20, c.attack.angle or 90, i * 4 + 1)
		end
	end,
	cues = { { 0.1, "sound", "ashimp.match" }, { "each", "sound", "ashimp.spit" }, { "each", "shake", 0.2 } },
}
Ashimp["ashimp.wild3"] = {
	length = function(c: any): number
		return c.hit + 1.2
	end,
	draw = function(d: D, t: number, c: any)
		local mid = S.ground(c, S.hit(c, 1).at, 0).Position
		local r = c.attack.radius or 8
		local h = t - c.hit
		pile(d, mid, t * HIT / math.max(0.3, c.hit), h, r * 0.7, r * 1.2, if d.low then 4 else 7, 1 - Ease.at(h, 0.9, 1.2))
		if h >= 0 then
			Blaze.blast(d, mid, h, r * 0.8)
			Blaze.column(d, mid, t, Ease.at(h, 0, 0.8), r * 0.4, r * 1.6, 4, false)
			S.wave(d, CFrame.new(mid + UP * 0.45), Ease.at(h, 0, 0.4), 1, r * 1.1, 1.5, SPARK, 1, EMBER)
		end
	end,
	cues = { { 0.1, "sound", "ashimp.match" }, { "hit", "sound", "ashimp.slam" }, { "hit", "shake", 0.45 }, { "hit", "split", 0.3 } },
}

return Ashimp
