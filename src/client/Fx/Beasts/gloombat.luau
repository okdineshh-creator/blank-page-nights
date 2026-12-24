--!strict
-- Gloom Bat's attacks: Wing Rake, Blackout and Nightfall, and the three it uses as a wild beast.
-- It never flies to anybody. It falls apart here and comes together there, and what is seen of the blow is only where it was.
local Kit = require(game:GetService("ReplicatedStorage").Shared.Kit)
local S = require(script.Parent.Parent.Common.Shapes)
local Blow = require(script.Parent.Parent.Bosses.Parts.blow)
local Steps = require(script.Parent.Steps)
local G = require(script.Parent.Grimfx)
local Ease = Kit.Ease
type D = Kit.Draw

local hex = Color3.fromHex
local WHITE, MOON, COLD, NIGHT, DUSK = hex("EEF3FF"), hex("BFD0FF"), hex("6D86D8"), hex("1A1D25"), hex("39424F")
local TONE: G.Blow = { hot = WHITE, light = MOON, main = COLD, deep = NIGHT, points = 4, sparks = 7, dust = false }
local DARK, DARK_FADE = { hex("0E1015"), hex("181B22"), hex("2A303B") }, { 0, 1, 1, 0 }
local CUT = { { hex("2A3868"), hex("4C62B0"), hex("2A3868") }, { hex("BFD0FF"), hex("FFFFFF"), hex("BFD0FF") } }
local UP = Vector3.new(0, 1, 0)

local Gloombat = {}
Gloombat["gloombat.fight"] = { move = G.prowl({ beat = 0.5, near = 5, far = 12, high = 2.4, bank = 34 }), clip = "run" }

-- where it was: a torn strip of dark from one place to the next. x 0 to 1: how far it has come through
local function rift(d: D, from: Vector3, to: Vector3, x: number, wide: number, seed: number)
	if x <= 0 or x >= 1 then
		return
	end
	local a, b = from:Lerp(to, Ease.smooth(Ease.at(x, 0.35, 1))), from:Lerp(to, Ease.outCubic(math.min(1, x * 1.8)))
	if (b - a).Magnitude < 0.2 then
		return
	end
	for i = 1, if d.low then 1 else 3 do
		local off = Vector3.new(math.sin(seed + i * 2.1), 0.7 * math.cos(seed * 1.7 + i * 2.7), math.cos(seed + i * 1.3)) * wide * 0.5
		d:lick(a + off * 0.3, a:Lerp(b, 0.3) + off, a:Lerp(b, 0.7) - off * 0.6, b, wide * 0.4, wide, DARK, DARK_FADE, 1, "dark")
	end
end

-- one long cut straight through a place. roll: degrees it leans, far: length
local function cut(d: D, c: any, at: Vector3, h: number, roll: number, far: number, wide: number)
	if h < 0 or h > 0.34 then
		return
	end
	local face = S.facing(d, c, at, math.rad(roll))
	local open, gone = Ease.outQuint(math.min(1, h / 0.1)), Ease.at(h, 0.12, 0.34)
	local a, b = (face * CFrame.new(-far * 0.5, 0, 0)).Position, (face * CFrame.new(far * (open - 0.5), 0, 0)).Position
	local mid = (face * CFrame.new(far * (open - 1) * 0.5, 0, far * 0.09)).Position
	Blow.slash(d, a, mid, b, wide * (1 - gone), CUT, 1 - gone * gone)
end

-- a place moved towards whoever looks: a cut that goes through the dark is seen on its outside
local function nearer(d: D, c: any, at: Vector3, far: number): Vector3
	local way = S.eye(d, c).Position - at
	return at + way.Unit * math.min(far, way.Magnitude * 0.5)
end

-- ───── Wing Rake: gone here, there again in front of them, both wings across twice ─────
local AGAIN = 0.18
local function rake(t: number, c: any): CFrame?
	local home: CFrame = c.home or c.root
	if t < c.hit * 0.5 then
		return home
	elseif t < c.hit + 0.42 then
		local to = c.target()
		local dir = Steps.toward(c, to)
		return Steps.facing(Vector3.new(to.X, home.Y, to.Z) - dir * 3.8, to, home)
	end
	return if t < c.hit + 0.52 then home else nil
end
Gloombat["gloombat.basic"] = {
	length = function(c: any): number
		return c.hit + 0.8
	end,
	move = rake,
	draw = function(d: D, t: number, c: any)
		local home: Vector3 = (c.home or c.root).Position + UP * 3
		local at = S.chest(c.target())
		rift(d, home, at, Ease.at(t, c.hit * 0.28, c.hit + 0.16), 1.7, c.seed or 1)
		rift(d, at, home, Ease.at(t, c.hit + 0.34, c.hit + 0.62), 1.2, 4)
		for i = 0, 1 do
			local h = t - c.hit - i * AGAIN
			local lean = if i == 0 then 38 else -40
			for k = -1, 1 do
				cut(d, c, nearer(d, c, at + UP * (0.4 + 0.9 * k), 3), h - 0.02 * math.abs(k), lean, 9.5 - 2.5 * math.abs(k), 1.1 - 0.4 * math.abs(k))
			end
			G.blow(d, c, at, Steps.toward(c, at), h, 3.6 + i, TONE, 2 + i)
			if h >= 0 and h < 0.8 then
				S.scraps(d, at, h, { n = if d.low then 5 else 11, seed = 3 + i, speed = 13, up = 7, size = 0.55, life = 0.8, color = NIGHT, color2 = DUSK })
			end
		end
	end,
	cues = { { 0.02, "sound", "gloombat.flutter" }, { "hit", "sound", "gloombat.claw" }, { "hit", "sound", "gloombat.slash" }, { "hit", "shake", 0.16 }, { "hit", "burst" }, { "last", "split", 0.18 } },
}

-- ───── Blackout: a room without light stands up around them, and three times something goes through it ─────
local SIDES = { { 52, 5 }, { -64, 5 }, { 8, 2 } } -- lean of the cut, how far beside them it comes together
local function hunt(t: number, c: any): CFrame?
	local home: CFrame = c.home or c.root
	local gap = c.attack.gap or 0.24
	local h = t - c.hit
	if h < -0.05 then
		return home
	elseif h < 3 * gap - 0.05 then
		local i = math.clamp(math.floor((h + 0.05) / gap) + 1, 1, 3)
		local to: Vector3 = c.to
		local spot = Steps.around(c, SIDES[i][1] * 1.4 + 20, SIDES[i][2])
		return Steps.facing(Vector3.new(spot.X, home.Y, spot.Z), to, home)
	end
	return if h < 3 * gap + 0.12 then home else nil
end
-- the room: long dark fingers, like the ones in its wings, come out of the floor around them and lean together until no light
-- comes in. on: how far they have come up, kick: a blow from inside shakes them, open: how far they have been thrown apart
local FULL, FADE = { 1, 1, 1, 1 }, { 1, 1, 0.9, 0 }
local FINGER, RIM = { hex("0C0E13"), hex("1A1D25"), hex("39424F") }, { hex("39424F"), hex("6D86D8"), hex("DCE6FF") }
local function room(d: D, mid: Vector3, r: number, t: number, on: number, kick: number, open: number)
	if on <= 0.02 or open >= 1 then
		return
	end
	d:disc(CFrame.new(mid + UP * 0.42), r * (0.5 + 0.5 * on), NIGHT, 0.85 * on * (1 - open))
	local n = if d.low then 7 else 13
	for i = 1, n do
		local own = Ease.smooth(Ease.at(on, 0.09 * (i * 3 % 5), 0.6 + 0.09 * (i * 3 % 5)))
		if own > 0.02 then
			local a = i / n * 2 * math.pi + t * 0.8
			local out, side = Vector3.new(math.cos(a), 0, math.sin(a)), Vector3.new(-math.sin(a), 0, math.cos(a))
			local high = r * (1.25 + 0.4 * Ease.rand(i * 3.1)) * own
			local wide = r * 0.62 * own * (1 - Ease.inCubic(open))
			local off = 0.16 * kick + 0.9 * Ease.outCubic(open)
			local foot = mid + out * r * (1 + off * 0.5) - UP * 2.5
			local low = mid + out * r * (1.22 + off) + UP * high * 0.42 + side * r * 0.1
			local top = mid + out * r * (1.02 + off * 1.7) + UP * high * (0.92 - 0.3 * open) - side * r * 0.12
			local tip = mid + out * r * (0.24 + (1 - own) * 0.8 + off * 2.4) + UP * high * (1.08 - 0.95 * open) + side * r * 0.2
			d:lick(foot, low, top, tip, wide, 0.05, FINGER, FULL, 1, "ink")
			local edge = side * wide * 0.36
			d:lick(foot + edge, low + edge * 0.9, top + edge * 0.5, tip, 0.18, 0.04, RIM, FADE, 0.9 * (1 - open), "hard")
		end
	end
end
local function blackout(d: D, t: number, c: any)
	local mid = S.ground(c, c.to, 0).Position
	local r, gap = c.attack.radius or 11, c.attack.gap or 0.24
	local last = c.hit + 2 * gap
	local since = (t - c.hit) % gap
	local kick = if t >= c.hit and t < last + 0.1 then Ease.outCubic(math.min(1, since / 0.05)) * (1 - Ease.at(since, 0.05, gap)) else 0
	room(d, mid, r * 0.8, t, Ease.at(t, 0.06, c.hit * 0.94), kick, Ease.at(t, last + 0.04, last + 0.56))
	local home: Vector3 = (c.home or c.root).Position + UP * 3
	rift(d, home, mid + UP * 3, Ease.at(t, c.hit - 0.2, c.hit + 0.14), 2, 2)
	for i, side in SIDES do
		local h = t - c.hit - (i - 1) * gap
		local at = mid + UP * (2.6 + 0.5 * i)
		cut(d, c, nearer(d, c, at + UP * 2, r * 1.3), h, side[1], r * (1.7 + 0.15 * i), 1.3 + 0.3 * i)
		G.blow(d, c, at, UP, h, 3.2 + 0.6 * i, TONE, i)
		d:light(at, MOON, r * 2.4, 2.6 * (if h >= 0 then 1 - Ease.at(h, 0, 0.2) else 0))
	end
	local h = t - last
	if h >= 0 then
		S.wave(d, CFrame.new(mid + UP * 0.45), Ease.at(h, 0, 0.4), r * 0.3, r * 1.2, 1.4, MOON, 1, NIGHT)
		if h < 1 then
			S.scraps(d, mid + UP * 3, h, { n = if d.low then 9 else 24, seed = 5, speed = 20, up = 10, size = 0.8, life = 1, color = NIGHT, color2 = DUSK })
		end
	end
end
local function blackoutEnd(c: any): number
	return c.hit + 2 * (c.attack.gap or 0.24) + 1
end
Gloombat["gloombat.special"] = {
	length = blackoutEnd,
	move = hunt,
	draw = blackout,
	cues = {
		{ 0.05, "sound", "gloombat.gloom" }, { 0.3, "sound", "gloombat.flutter" }, { "each", "sound", "gloombat.slash" }, { "each", "shake", 0.22 }, { "each", "split", 0.2 },
		{ "last", "sound", "gloombat.shriek" }, { "last", "shake", 0.4 },
	},
}

-- ───── Nightfall: it stands behind them, larger than the gate, and shuts its wings ─────
local HIT, OVER = 0.8, 1.6
local BIG = 2.5
local function loom(t: number, c: any): (CFrame, number)
	local home: CFrame = c.home or c.root
	local from = home.Position
	if t < 0.1 or t > 1.38 then
		return Steps.facing(from, c.to, home), 0.62
	end
	local dir = Steps.toward(c, c.to)
	local mid = Vector3.new(c.to.X, from.Y, c.to.Z)
	local size = 1.2 + (BIG - 1.2) * Ease.outCubic(Ease.at(t, 0.2, 0.62))
	-- it comes down with its wings, so that nothing gets out below them
	local down = 5.4 * Ease.inCubic(Ease.at(t, 0.6, HIT)) - 4 * Ease.smooth(Ease.at(t, 0.95, 1.2))
	return Steps.facing(mid + dir * (6.5 - 2 * Ease.inCubic(Ease.at(t, 0.6, HIT))) - UP * down, mid - dir * 20, home), size
end
-- wings of dark that grow out of its own: ribs from its shoulders down to the floor on every side. shut 0: spread out and up, 1:
-- closed over them. open: how far they have been torn off again
local function shroud(d: D, mid: Vector3, dir: Vector3, r: number, high: number, shut: number, open: number)
	if open >= 1 then
		return
	end
	local across = Vector3.new(-dir.Z, 0, dir.X)
	local n = if d.low then 4 else 7
	local wide = r * 0.56 * (1 - Ease.inCubic(open)) * math.min(1, 0.3 + shut)
	for side = -1, 1, 2 do
		local from = mid + dir * r * 0.55 + across * side * r * 0.1 + UP * high
		for i = 1, n do
			local x = (i - 1) / (n - 1)
			local fan, round = math.rad(74 - 88 * x), math.rad(18 + 158 * x)
			local wideOpen = from + (across * side * math.cos(fan) + UP * math.sin(fan)) * r * (1.75 - 0.4 * math.abs(x - 0.4))
			local down = mid + (dir * math.cos(round) + across * side * math.sin(round)) * r * (1 + 0.7 * open) - UP * (1.5 - 5 * open)
			local tip = wideOpen:Lerp(down, shut)
			local way = (tip - mid) * Vector3.new(1, 0, 1)
			local out = if way.Magnitude > 0.1 then way.Unit else dir
			local bend = (UP * 0.42 + out * 0.34) * r
			local b1, b2 = from:Lerp(tip, 0.3) + bend * (0.4 + 0.6 * shut), from:Lerp(tip, 0.74) + bend * (0.3 + 0.7 * shut)
			d:lick(from, b1, b2, tip, wide * 0.25, wide, FINGER, FULL, 1, "ink")
			-- every rib ends in a claw
			local on = (tip - b2).Unit * r * 0.34
			d:lick(tip, tip + on * 0.34, tip + on * 0.67, tip + on, wide, 0.04, FINGER, FULL, 1, "ink")
			if i % 2 == 1 then
				d:lick(from, b1 + out * 0.3, b2 + out * 0.3, tip + on * 0.5 + out * 0.3, 0.06, 0.2, RIM, FADE, 0.8 * (1 - open), "hard")
			end
		end
	end
end
Gloombat["gloombat.ultimate"] = {
	hit = HIT,
	length = OVER,
	scene = {
		beast = loom,
		dim = function(t: number): number
			return 0.42 * Ease.at(t, 0, 0.45) * (1 - Ease.at(t, HIT + 0.05, HIT + 0.35))
		end,
		tint = function(t: number): (Color3, number)
			return NIGHT, 0.5 * (if t >= HIT then 1 - Ease.at(t, HIT, HIT + 0.3) else Ease.at(t, HIT - 0.08, HIT))
		end,
	},
	draw = function(d: D, t: number, c: any)
		local f = Steps.stage(c)
		local mid = Vector3.new(f.Position.X, S.ground(c, f.Position, 0).Y, f.Position.Z)
		local home: Vector3 = (c.home or c.root).Position + UP * 3
		rift(d, home, mid + UP * 7, Ease.at(t, 0.02, 0.42), 2.6, 1)
		local h = t - HIT
		if t > 0.4 then
			local dir = Steps.toward(c, mid)
			shroud(d, mid, dir, 12.5, 15 - 2 * Ease.at(t, 0.6, HIT), Ease.inCubic(Ease.at(t, 0.52, HIT)), Ease.at(h, 0.26, 0.72))
		end
		if h < 0 then
			-- the dark runs along the floor to the place where they stand, from everywhere
			local x = Ease.at(t, 0.12, HIT)
			d:disc(CFrame.new(mid + UP * 0.42), 3 + 12 * Ease.outCubic(x), NIGHT, 0.8 * Ease.at(x, 0, 0.3))
			local n = if d.low then 5 else 11
			for i = 1, n do
				local own = Ease.at(x, 0.05 * (i % 4), 0.6 + 0.08 * (i % 5))
				if own > 0 and own < 1 then
					local a = i / n * 2 * math.pi + 0.4 * math.sin(i * 5)
					local out, across = Vector3.new(math.cos(a), 0, math.sin(a)), Vector3.new(-math.sin(a), 0, math.cos(a))
					local far = 26 * (1 - Ease.smooth(own))
					local p, q = mid + out * (far + 7) + UP * 0.5, mid + out * far + UP * 0.5
					d:lick(p, p:Lerp(q, 0.33) + across * 1.4, p:Lerp(q, 0.66) - across * 1.4, q, 0.5, 2.4, DARK, DARK_FADE, 1, "dark")
				end
			end
			return
		end
		-- inside, for a moment, there is only the edge of its wings
		for i = 1, if d.low then 3 else 5 do
			cut(d, c, nearer(d, c, mid + UP * (5 + 0.4 * i), 17), h - 0.03 * (i - 1), -100 + 40 * i, 25 + 3 * (i % 3), 2.6)
		end
		G.blow(d, c, mid + UP * 3, UP, h, 5, TONE, 3)
		S.blot(d, mid + UP * 0.44, 13 * Ease.outCubic(Ease.at(h, 0, 0.18)), NIGHT, 0.92 * (1 - Ease.at(h, 0.5, 0.8)), 4, 11)
		for k = 0, 1 do
			S.wave(d, CFrame.new(mid + UP * (0.5 + 0.4 * k)), Ease.at(h, 0.07 * k, 0.48 + 0.1 * k), 2, 18 - 3 * k, 1.8 - 0.6 * k, if k == 0 then WHITE else MOON, 1, if k == 0 then COLD else NIGHT)
		end
		if h < 1.1 then
			S.scraps(d, mid + UP * 4, h, { n = if d.low then 12 else 34, seed = 8, speed = 26, up = 15, size = 1.05, life = 1.1, color = NIGHT, color2 = DUSK })
		end
		d:light(mid + UP * 5, MOON, 44, 3 * (1 - Ease.at(h, 0, 0.4)))
	end,
	stay = 2.2,
	-- a stain of night stays on the floor, and it dries slowly
	after = function(d: D, t: number, c: any, depth: any)
		local f = Steps.stage(c)
		local mid = Vector3.new(f.Position.X, S.ground(c, f.Position, 0).Y, f.Position.Z)
		local long = if depth then depth.after else 2.2
		local on = 1 - Ease.at(t, long - 1, long)
		S.blot(d, mid + UP * 0.05, 9 + 3 * on, NIGHT, 0.85 * on, 4, 11)
		for i = 1, if d.low then 3 else 8 do
			local own = t * 0.5 + i * 0.37
			local x, a = own % 1, i * 2.4 + math.floor(own)
			local at = mid + Vector3.new(math.cos(a), 0, math.sin(a)) * (2 + 6 * Ease.rand(i)) + UP * 5 * x
			d:box(CFrame.new(at) * CFrame.Angles(t * 2 + i, i, t), Vector3.new(0.5, 0.8, 0.05), if i % 2 == 0 then NIGHT else DUSK, on * math.sin(x * math.pi), "leather")
		end
	end,
	cues = {
		{ 0.02, "sound", "gloombat.flutter" }, { 0.2, "sound", "gloombat.dark" }, { 0.52, "sound", "gloombat.shriek" }, { "hit", "sound", "gloombat.slam" }, { "hit", "sound", "gloombat.blades" },
		{ "hit", "shake", 0.62 }, { "hit", "stop", 0.05 }, { "hit", "split", 0.5 },
	},
}

-- ───── wild ─────
Gloombat["gloombat.wild1"] = {
	length = function(c: any): number
		return c.hit + 0.9
	end,
	draw = function(d: D, t: number, c: any)
		local from: Vector3 = (c.home or c.root).Position + UP * 3
		local at = (c.root * CFrame.new(0, 2.6, -3)).Position
		rift(d, from, at, Ease.at(t, c.hit * 0.3, c.hit + 0.2), 1.8, 2)
		for i = 0, 1 do
			local h = t - c.hit - i * AGAIN
			cut(d, c, nearer(d, c, at, 2), h, if i == 0 then 38 else -40, 9.5, 1.2)
			G.blow(d, c, at, c.root.LookVector, h, 4.6, TONE, 2 + i)
		end
	end,
	cues = { { 0.05, "sound", "gloombat.flutter" }, { "hit", "sound", "gloombat.slash" }, { "hit", "shake", 0.25 } },
}
Gloombat["gloombat.wild2"] = {
	length = blackoutEnd, draw = blackout,
	cues = { { 0.05, "sound", "gloombat.gloom" }, { "each", "sound", "gloombat.slash" }, { "each", "shake", 0.25 }, { "last", "sound", "gloombat.shriek" } },
}
Gloombat["gloombat.wild3"] = {
	length = function(c: any): number
		return c.hit + 1.1
	end,
	draw = function(d: D, t: number, c: any)
		local mid = S.ground(c, S.hit(c, 1).at, 0).Position
		local r = c.attack.radius or 12
		local h = t - c.hit
		room(d, mid, r * 0.8, t, Ease.at(t, 0.1, c.hit * 0.95), 0, Ease.at(h, 0, 0.5))
		if h >= 0 then
			for i = 1, if d.low then 2 else 4 do
				cut(d, c, mid + UP * (3 + 0.4 * i), h - 0.03 * (i - 1), -70 + 40 * i, r * 1.7, 2)
			end
			S.wave(d, CFrame.new(mid + UP * 0.45), Ease.at(h, 0, 0.45), 1, r * 1.1, 1.6, WHITE, 1, COLD)
			S.scraps(d, mid + UP * 3, h, { n = if d.low then 8 else 20, seed = 4, speed = 20, up = 11, size = 0.8, life = 1, color = NIGHT, color2 = DUSK })
		end
	end,
	cues = { { 0.05, "sound", "gloombat.gloom" }, { "hit", "sound", "gloombat.slam" }, { "hit", "shake", 0.5 }, { "hit", "split", 0.35 } },
}

return Gloombat
