--!strict
-- Cinder Hound's attacks: Scorch Nip, Burning Trail and Dead Heat, and the three it uses as a wild beast.
-- It has no fire breath and no claws worth the name. It has feet, and whatever it runs over burns.
local Kit = require(game:GetService("ReplicatedStorage").Shared.Kit)
local S = require(script.Parent.Parent.Common.Shapes)
local Blow = require(script.Parent.Parent.Bosses.Parts.blow)
local Steps = require(script.Parent.Steps)
local G = require(script.Parent.Grimfx)
local Ease, Blaze = Kit.Ease, Kit.Blaze
type D = Kit.Draw

local hex = Color3.fromHex
local WHITE, HOT, FLAME, EMBER, COAL = hex("FFF0CC"), hex("FFB24D"), hex("FF7A22"), hex("9A2E0A"), hex("1A1618")
local TONE: G.Blow = { hot = WHITE, light = HOT, main = FLAME, deep = EMBER, points = 5, sparks = 9 }
local STREAK = { hex("2A1210"), hex("C23C0C"), hex("FFB24D") }
local UP = Vector3.new(0, 1, 0)

local Cinderhound = {}
Cinderhound["cinderhound.fight"] = { move = G.prowl({ beat = 0.42, near = 5, far = 13, bank = 30 }), clip = "run" }

-- the ground it ran over: burnt spots with a small fire on each. reach 0 to 1: how far it has come, old: how far it has burnt down
local function burnt(d: D, c: any, from: Vector3, to: Vector3, t: number, reach: number, old: number, high: number, seed: number)
	local way = Vector3.new(to.X - from.X, 0, to.Z - from.Z)
	if way.Magnitude < 1.5 or old >= 1 then
		return
	end
	local across = Vector3.new(-way.Unit.Z, 0, way.Unit.X)
	local n = math.clamp(math.floor(way.Magnitude / (if high > 3 then 1.3 else 2)), 3, if d.low then 6 else 18)
	for i = 1, n do
		local k = (i - 0.4) / n
		local on = math.clamp((reach - k) * n * 0.7, 0, 1) * (1 - Ease.at(old, 0.5 * k, 0.5 + 0.5 * k))
		if on > 0.03 then
			local foot: Vector3 = S.ground(c, from + way * k + across * (if i % 2 == 0 then 0.5 else -0.5), 0.05).Position
			d:ball(foot, Vector3.new(1.3, 0.05, 1.3), COAL, 0.8 * on, "sand")
			local own = t * 2.3 + i * 0.37 + seed
			G.flame(d, foot, high * (0.7 + 0.5 * Ease.rand(i + math.floor(own))) * on, own % 1, t, i + math.floor(own), way.Unit * -0.35)
		end
	end
end

-- the air it tears along behind it. a: where it was, b: where it is now
local function draught(d: D, a: Vector3, b: Vector3, wide: number, alpha: number)
	d:lick(a, a:Lerp(b, 0.33), a:Lerp(b, 0.66), b, 0.3, wide, STREAK, { 0, 0.5, 1, 0.9 }, alpha, "soft")
end

-- one snap: teeth that close, a cut of light and sparks. h: seconds since it closed
local function snap(d: D, c: any, at: Vector3, dir: Vector3, h: number, big: number, seed: number)
	if h > -0.09 and h < 0.13 then
		G.jaws(d, CFrame.lookAt(at, at + dir) * CFrame.Angles(0, 0, math.rad(34 * (seed - 2))), 1 - Ease.inCubic(Ease.at(h, -0.09, 0)), 1.7 * big, 1 - Ease.at(h, 0.03, 0.13), FLAME, WHITE, 2)
	end
	G.blow(d, c, at, dir, h, 4.2 * big, TONE, seed)
	if h >= 0 and h < 0.07 then
		d:emit("burst", CFrame.new(at), Vector3.new(0.8, 0.8, 0.8), 0.5, 0.7)
	end
end

-- ───── Scorch Nip: in, three bites from three sides, out ─────
local GAP = 0.15
local function nip(t: number, c: any): CFrame?
	local over = c.hit + 2 * GAP
	if t > over + 0.1 then
		return nil
	end
	local cf = G.dash(math.min(t, c.hit), c, 3.6, 7)
	-- between the bites it jumps from one side of them to the other
	local x = math.clamp((t - c.hit) / GAP, 0, 2)
	return if t < c.hit then cf else cf * CFrame.Angles(0, math.rad(16 * math.sin(x * math.pi)), 0) * CFrame.new(1.7 * math.sin(x * math.pi), 0, 0)
end
Cinderhound["cinderhound.basic"] = {
	length = function(c: any): number
		return c.hit + 0.95
	end,
	move = nip,
	draw = function(d: D, t: number, c: any)
		local cf = nip(math.min(t, c.hit), c) or c.root
		burnt(d, c, c.home.Position, cf.Position, t, 1.05 * Ease.at(t, 0, c.hit), Ease.at(t, c.hit + 0.1, c.hit + 0.95), 1.5, c.seed or 1)
		if t < c.hit + 0.1 then
			draught(d, (nip(math.max(0, math.min(t, c.hit) - 0.14), c) or c.root).Position + UP * 1.6, cf.Position + UP * 1.8, 1.9, 1 - Ease.at(t, c.hit, c.hit + 0.1))
		end
		local at, dir = S.chest(c.target()), cf.LookVector
		local side = cf.RightVector
		for i = 1, 3 do
			snap(d, c, at + side * (0.9 * (i - 2)) + UP * (0.5 * (i % 2)), dir, t - c.hit - (i - 1) * GAP, 0.8 + 0.18 * i, i)
		end
	end,
	cues = {
		{ 0.02, "sound", "cinderhound.run" }, { "hit", "sound", "cinderhound.bite" }, { "hit", "shake", 0.12 }, { "hit", "burst" },
		{ "hit", "sound", "cinderhound.spark" }, { "last", "split", 0.16 },
	},
}

-- ───── Burning Trail: straight through all of them and back, and the line it ran on burns ─────
local OUT, BACK = 0.3, 0.42
local function line(c: any): (Vector3, Vector3)
	local from: Vector3 = (c.home or c.root).Position
	return from, from + Steps.toward(c, c.to) * (c.attack.range or 30)
end
local function sprint(t: number, c: any): CFrame?
	local h = t - c.hit
	if h < 0 or h > OUT + BACK then
		return nil
	end
	local from, to = line(c)
	local dir = (to - from).Unit
	local across = Vector3.new(-dir.Z, 0, dir.X)
	if h < OUT then
		return Steps.facing(from:Lerp(to, Ease.outQuad(h / OUT)), to + dir * 9, c.root)
	end
	-- back in a wide bend, so that it never turns on the spot
	local x = Ease.smooth((h - OUT) / BACK)
	local at = to:Lerp(from, x) + across * 7 * math.sin(x * math.pi)
	local later = to:Lerp(from, math.min(1, x + 0.05)) + across * 7 * math.sin(math.min(1, x + 0.05) * math.pi)
	return if x > 0.96 then nil else Steps.facing(at, at + (later - at).Unit * 9, c.root)
end
local function trail(d: D, t: number, c: any)
	local from, to = line(c)
	local h = t - c.hit
	if h < 0 then
		-- its paws scrape until the floor catches fire
		local foot = (c.root * CFrame.new(0.5, 0, -1.4)).Position
		for _, at in { 0.26, 0.5 } do
			local own = t - at * c.hit / 0.7
			d:sparks(foot + UP * 0.2, own, { n = if d.low then 5 else 10, seed = at * 30, color = WHITE, color2 = FLAME, up = UP * 0.6 + c.root.LookVector * -1, speed = 14, spread = 0.4, gravity = 30, size = 0.14, long = 3, life = 0.4 })
		end
		G.flame(d, foot, 2.2 * Ease.at(t, 0, c.hit), (t * 2.2) % 1, t, math.floor(t * 2.2))
		return
	end
	local reach = Ease.outQuad(math.min(1, h / OUT)) * 1.05
	local dir = (to - from).Unit
	burnt(d, c, from, to, t, reach, Ease.at(h, 0.5, 1.5), 4.6, 3)
	-- the wall of air it pushes, only while it runs
	if h < OUT + 0.16 then
		local head = from:Lerp(to, math.min(1, reach)) + UP * 1.9
		local tail = from:Lerp(to, math.max(0, reach - 0.55)) + UP * 1.6
		local thin = 1 - Ease.at(h, OUT * 0.6, OUT + 0.16)
		draught(d, tail, head, 2.8 * thin, thin)
	end
	local mid: Vector3 = S.chest(c.to)
	local pass = math.clamp((c.to - from).Magnitude / (to - from).Magnitude, 0.1, 0.9)
	local at = OUT * (1 - math.sqrt(1 - pass))
	G.blow(d, c, mid, dir, h - at, 5.4, TONE, 5)
	if h > at and h < at + 0.1 then
		d:emit("burst", CFrame.new(mid), Vector3.new(1.2, 1.2, 1.2), 0.6, 1)
	end
end
local function trailEnd(c: any): number
	return c.hit + 1.55
end
Cinderhound["cinderhound.special"] = {
	length = trailEnd,
	move = sprint,
	draw = trail,
	cues = {
		{ 0.1, "sound", "cinderhound.scrape" }, { 0.3, "sound", "cinderhound.scrape" }, { "hit", "sound", "cinderhound.dash" }, { "hit", "sound", "cinderhound.flame" },
		{ "hit", "shake", 0.3 }, { "hit", "split", 0.25 }, { "last", "haze", 0.15 },
	},
}

-- ───── Dead Heat: round and round them until the ring closes ─────
local HIT, OVER = 0.8, 1.6
local RUN, STOP = 0.12, 0.56
local ROUND, TURNS = 9.5, 2.5
local function centre(c: any): Vector3
	local f = Steps.stage(c)
	return Vector3.new(f.Position.X, S.ground(c, f.Position, 0).Y, f.Position.Z)
end
-- where on the ring it is, as an angle
local function lap(t: number, c: any): number
	local mid, from = centre(c), (c.home or c.root).Position
	local x = Ease.at(t, RUN, STOP)
	return math.atan2(from.X - mid.X, from.Z - mid.Z) + 2 * math.pi * TURNS * (0.35 * x + 0.65 * x * x)
end
local function race(t: number, c: any): (CFrame, number)
	local from: Vector3 = (c.home or c.root).Position
	local mid = centre(c)
	local a = lap(t, c)
	local out = Vector3.new(math.sin(a), 0, math.cos(a))
	local size = 0.72 + 0.5 * Ease.smooth(Ease.at(t, 0, STOP)) - 0.5 * Ease.smooth(Ease.at(t, 1.2, OVER))
	local function flat(p: Vector3): Vector3
		return Vector3.new(p.X, from.Y, p.Z)
	end
	if t < RUN then
		return Steps.facing(from:Lerp(flat(mid + out * ROUND), Ease.at(t, 0, RUN)), mid, c.root), size
	elseif t < STOP then
		local along = Vector3.new(out.Z, 0, -out.X)
		return Steps.facing(flat(mid + out * ROUND), flat(mid + out * ROUND + along * 9), c.root) * CFrame.Angles(0, 0, math.rad(20)), size
	end
	local x = Ease.at(t, STOP, HIT)
	local at = flat(mid + out * ROUND * (1 - x)) + UP * 26 * x * (1 - x)
	return Steps.facing(at:Lerp(from, Ease.smooth(Ease.at(t, 1.18, OVER))), at - out * 9, c.root), size
end
-- the ring of fire. part: how much of it stands, 1 all of it
local function ring(d: D, c: any, mid: Vector3, t: number, radius: number, start: number, part: number, high: number, on: number)
	local n = if d.low then 10 else 26
	for i = 1, n do
		local k = i / n
		local own = math.clamp((part - k) * 9, 0, 1) * on
		if own > 0.04 then
			local a = start + k * 2 * math.pi
			local out = Vector3.new(math.sin(a), 0, math.cos(a))
			local life = t * 2.4 + i * 0.41
			G.flame(d, S.ground(c, mid + out * radius, 0.03).Position, high * (0.75 + 0.5 * Ease.rand(i + math.floor(life))) * own, life % 1, t, i + math.floor(life), out * -0.3 + Vector3.new(out.Z, 0, -out.X) * 0.4)
		end
	end
end
Cinderhound["cinderhound.ultimate"] = {
	hit = HIT,
	length = OVER,
	scene = {
		beast = race,
		dim = function(t: number): number
			return 0.24 * Ease.at(t, 0, 0.3) * (1 - Ease.at(t, HIT, HIT + 0.2))
		end,
		tint = function(t: number): (Color3, number)
			return FLAME, 0.18 * (if t >= HIT then 1 - Ease.at(t, HIT, HIT + 0.35) else 0)
		end,
	},
	draw = function(d: D, t: number, c: any)
		local mid = centre(c)
		local start = lap(RUN, c)
		local h = t - HIT
		if t > RUN and h < 0 then
			local x = Ease.at(t, RUN, STOP)
			local shut = Ease.inCubic(Ease.at(t, STOP + 0.06, HIT))
			local radius = ROUND * (1 - 0.78 * shut)
			ring(d, c, mid, t, radius, start, 1.15 * Ease.at(t, RUN, RUN + 0.2), 4 + 4.5 * x + 3 * shut, 1)
			-- fire pours out behind it wherever it is
			local here = (race(t, c))
			d:emit("blaze", here * CFrame.new(0, 1.2, 2), Vector3.new(1.6, 1, 9), 0.9 + 0.5 * x, 2.4)
			-- itself: a band of light, longer and longer the faster it runs
			local now = math.pi - lap(math.min(t, STOP), c) -- Blow counts from the other side
			local long = 0.7 + 5 * x
			local thin = 1 - Ease.at(t, STOP, HIT - 0.06)
			for k = 0, if d.low then 0 else 2 do
				Blow.arc(d, CFrame.new(mid + UP * (1.2 + 1.5 * k)), ROUND, now + long * (1 - 0.18 * k), now, (2.6 - 0.5 * k) * thin, STREAK, (0.9 - 0.15 * k) * thin, "soft")
			end
			d:light(mid + UP * 4, FLAME, 34, 2 * x)
		elseif h >= 0 then
			G.blow(d, c, mid + UP * 2, UP, h, 6.4, TONE, 2)
			Blaze.blast(d, mid, h, 9)
			if h < 0.8 then
				Blaze.column(d, mid, t, Ease.at(h, 0, 0.8), 3.4, 21, 4, false)
			end
			S.wave(d, CFrame.new(mid + UP * 0.2), Ease.at(h, 0, 0.45), 1.5, 14, 2.2, WHITE, 1, FLAME)
			-- and the ring jumps back out to where it was
			ring(d, c, mid, t, 1.5 + (ROUND - 1.5) * Ease.outCubic(Ease.at(h, 0, 0.22)), start, 1.15, 7 * (1 - 0.75 * Ease.at(h, 0.2, 0.8)), 1)
			G.rubble(d, mid, h, 9, 0.9, 17, 3, FLAME)
			d:light(mid + UP * 4, HOT, 48, 3 * (1 - Ease.at(h, 0, 0.55)))
		end
	end,
	stay = 2.2,
	-- a ring of small fires stays on the floor for a while
	after = function(d: D, t: number, c: any, depth: any)
		local mid = centre(c)
		local long = if depth then depth.after else 2.2
		local on = 1 - Ease.at(t, long - 0.8, long)
		Blaze.char(d, mid, 6, on * Ease.at(t, 0, 0.15), 3)
		ring(d, c, mid, t, ROUND, lap(RUN, c), 1.15, 1.6, on * Ease.at(t, 0.5, 0.8))
	end,
	cues = {
		{ 0.02, "sound", "cinderhound.growl" }, { 0.12, "sound", "cinderhound.gallop" }, { 0.3, "sound", "cinderhound.fire" }, { STOP, "sound", "cinderhound.leap" },
		{ "hit", "sound", "cinderhound.flare" }, { "hit", "sound", "cinderhound.slam" }, { "hit", "shake", 0.6 }, { "hit", "stop", 0.05 }, { "hit", "split", 0.5 }, { "hit", "haze", 0.3 },
	},
}

-- ───── wild ─────
Cinderhound["cinderhound.wild1"] = {
	length = function(c: any): number
		return c.hit + 0.9
	end,
	draw = function(d: D, t: number, c: any)
		burnt(d, c, (c.home or c.root).Position, c.root.Position, t, 1.05 * Ease.at(t, 0, c.hit), Ease.at(t, c.hit + 0.1, c.hit + 0.9), 1.5, 2)
		local at = (c.root * CFrame.new(0, 2.2, -3.2)).Position
		for i = 1, 3 do
			snap(d, c, at + c.root.RightVector * (0.9 * (i - 2)), c.root.LookVector, t - c.hit - (i - 1) * GAP, 0.8 + 0.18 * i, i)
		end
	end,
	cues = { { 0.05, "sound", "cinderhound.run" }, { "hit", "sound", "cinderhound.bite" }, { "hit", "shake", 0.25 } },
}
Cinderhound["cinderhound.wild2"] = {
	length = trailEnd, draw = trail,
	cues = { { 0.1, "sound", "cinderhound.scrape" }, { "hit", "sound", "cinderhound.dash" }, { "hit", "sound", "cinderhound.flame" }, { "hit", "shake", 0.3 } },
}
Cinderhound["cinderhound.wild3"] = {
	length = function(c: any): number
		return c.hit + 1.1
	end,
	draw = function(d: D, t: number, c: any)
		local mid = S.ground(c, S.hit(c, 1).at, 0).Position
		local r = c.attack.radius or 8
		local h = t - c.hit
		if h < 0 then
			ring(d, c, mid, t, r * (1 - 0.7 * Ease.inCubic(Ease.at(t, c.hit * 0.7, c.hit))), 0, 1.15 * Ease.at(t, 0, c.hit * 0.6), 2.6, 1)
			return
		end
		Blaze.blast(d, mid, h, r * 0.7)
		S.wave(d, CFrame.new(mid + UP * 0.2), Ease.at(h, 0, 0.4), 1, r * 1.1, 2, WHITE, 1, FLAME)
		ring(d, c, mid, t, r * Ease.outCubic(Ease.at(h, 0, 0.25)), 0, 1.15, 3.6 * (1 - Ease.at(h, 0.3, 1.1)), 1)
	end,
	cues = { { 0.05, "sound", "cinderhound.growl" }, { "hit", "sound", "cinderhound.flare" }, { "hit", "shake", 0.5 }, { "hit", "split", 0.35 } },
}

return Cinderhound
