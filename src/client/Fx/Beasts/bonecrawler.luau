--!strict
-- Bone Crawler's attacks: Skull Butt, Rib Cage and The Old Bones, and the three it uses as a wild beast.
-- It is not alone down there. What comes out of the floor was once much larger than it is.
local Kit = require(game:GetService("ReplicatedStorage").Shared.Kit)
local S = require(script.Parent.Parent.Common.Shapes)
local Blow = require(script.Parent.Parent.Bosses.Parts.blow)
local Steps = require(script.Parent.Steps)
local G = require(script.Parent.Grimfx)
local Tierfx = require(script.Parent.Tierfx)
local Ease = Kit.Ease
type D = Kit.Draw

local hex = Color3.fromHex
local PALE, GREEN, VEIN, DEEP = hex("E8F8D8"), hex("8FD97C"), hex("4E8F46"), hex("3F7A3A")
local STONE, STONE_DARK, EARTH, CRACK = hex("5E625E"), hex("454945"), hex("4A4336"), hex("241E19")
local TONE: G.Blow = { hot = PALE, light = GREEN, main = DEEP, deep = EARTH, points = 4, sparks = 6, dust = true }
local CUT = { { hex("2F5A2C"), hex("6DB85E"), hex("2F5A2C") }, { hex("CDEFBE"), hex("FFFFFF"), hex("CDEFBE") } }
local BONE, SHADE = { hex("8F8269"), hex("D6CAB0"), hex("F4ECD9") }, { hex("4A4336"), hex("6E6452"), hex("8F8269") }
local FULL = { 1, 1, 1, 1 }
local UP = Vector3.new(0, 1, 0)

local Bonecrawler = {}
Bonecrawler["bonecrawler.fight"] = { move = G.prowl({ beat = 0.7, near = 6, far = 12 }), clip = "run" }

-- a rib as thick as a tree, from its foot in the floor over two bends to its point
local function rib(d: D, foot: Vector3, low: Vector3, high: Vector3, tip: Vector3, wide: number)
	d:lick(foot, low, high, tip, wide, wide * 0.12, BONE, FULL, 1, "ink")
	local dark = (low - high):Cross(foot - tip)
	local off = (if dark.Magnitude > 0.1 then dark.Unit else UP) * wide * 0.1 - UP * wide * 0.14
	d:lick(foot + off, low + off, high + off, tip, wide * 0.42, wide * 0.05, SHADE, FULL, 1, "ink")
end

-- a cage of ribs in pairs along one line, whose points go past each other over the middle. on: how far it has come up,
-- shut: how far it has closed
local function cage(d: D, mid: Vector3, dir: Vector3, r: number, on: number, shut: number)
	if on <= 0.02 then
		return
	end
	local across = Vector3.new(-dir.Z, 0, dir.X)
	local n = if d.low then 3 else 5
	for i = 1, n do
		local x = (i - (n + 1) / 2) / ((n - 1) / 2)
		local own = Ease.at(on, 0.12 * math.abs(x), 0.8 + 0.2 * math.abs(x))
		local wide, high = r * (1 - 0.24 * x * x), r * (1.3 - 0.3 * x * x) * own
		local line = mid + dir * x * r * 0.92
		for side = -1, 1, 2 do
			local out = across * side
			local free = 1 - shut
			rib(d, line + out * wide * 0.86 - UP * 3, line + out * wide * (1.16 + 0.3 * free) + UP * high * 0.42, line + out * wide * (0.92 + 0.9 * free) + UP * high * (1.0 + 0.1 * free), line + out * wide * (-0.16 + 1.3 * free) + UP * high * (0.92 + 0.44 * free) + dir * 0.5 * side, r * 0.3)
		end
	end
end

-- broken slabs of the floor stand up in a ring
local function ring(d: D, mid: Vector3, r: number, h: number, n: number, tall: number, seed: number)
	if h < 0 or h > 1.3 then
		return
	end
	local up = Ease.outCubic(Ease.at(h, 0, 0.12)) * (1 - Ease.inCubic(Ease.at(h, 0.7, 1.3)))
	for i = 1, if d.low then math.ceil(n / 2) else n do
		local a = i / n * 2 * math.pi + 0.3 * math.sin(i * 3 + seed)
		local out = Vector3.new(math.cos(a), 0, math.sin(a))
		S.slab(d, mid + out * r * (0.92 + 0.16 * Ease.rand(i + seed)), out, tall * 0.9, tall * (0.7 + 0.5 * Ease.rand(i * 2 + seed)), up, STONE_DARK, STONE, 1, i + seed)
	end
end

-- ───── Skull Butt: once with the forehead, once with the horns ─────
local TOSS = 0.2
Bonecrawler["bonecrawler.basic"] = {
	length = function(c: any): number
		return c.hit + 1.0
	end,
	move = function(t: number, c: any): CFrame?
		return if t < c.hit + 0.5 then G.dash(math.min(t, c.hit), c, 4.6, 2) else nil
	end,
	draw = function(d: D, t: number, c: any)
		local at = S.chest(c.target())
		local way = Steps.toward(c, at)
		local h = t - c.hit
		G.blow(d, c, at, way, h, 4.6, TONE, 1)
		if h >= 0 then
			Blow.land(d, S.ground(c, at - way * 1.5, 0.05).Position, h, 5, "stone", 2)
			G.rubble(d, at - UP * 1.5, h, if d.low then 5 else 10, 0.5, 13, 3, nil)
		end
		local toss = h - TOSS
		for side = -1, 1, 2 do
			local x = S.eye(d, c).RightVector * side
			Tierfx.cut(d, c, Tierfx.nearer(d, c, at + x * 1.6 + UP * 1.2, 2.5), toss, 90 - 16 * side, 8.5, 1.15, CUT)
		end
		G.blow(d, c, at + UP * 1.4, UP, toss, 3.4, TONE, 5)
	end,
	cues = { { 0.05, "sound", "bonecrawler.charge" }, { "hit", "sound", "bonecrawler.ram" }, { "hit", "shake", 0.28 }, { "hit", "burst" }, { "hit", "split", 0.16 }, { "last", "sound", "bonecrawler.bones" } },
}

-- ───── Rib Cage: it stamps, and somebody else's ribs close over them ─────
local function ribcage(d: D, t: number, c: any)
	local mid = S.ground(c, c.to, 0).Position
	local r = c.attack.radius or 11
	local home: Vector3 = (c.home or c.root).Position
	local h = t - c.hit
	local flat = Vector3.new(mid.X - home.X, 0, mid.Z - home.Z)
	local way = if flat.Magnitude > 1 then flat.Unit else c.root.LookVector
	-- the floor already knows
	S.cracks(d, mid + UP * 0.1, r * 0.95, if d.low then 5 else 9, Ease.smooth(Ease.at(t, c.hit * 0.3, c.hit)), CRACK, VEIN, 1 - Ease.at(h, 0.9, 1.4), 3)
	if h < 0 then
		d:light(mid + UP, GREEN, r * 1.6, 1.4 * Ease.at(t, c.hit * 0.4, c.hit))
		return
	end
	if flat.Magnitude > 8 then
		Blow.lane(d, home + way * 3 + UP * 0.1, mid - way * r * 0.7 + UP * 0.1, h, 3.4, "stone")
	end
	Blow.land(d, S.ground(c, home, 0.05).Position + way * 2, h, 5, "stone", 4)
	local sink = Ease.inCubic(Ease.at(h, 0.66, 1.1))
	cage(d, mid, way, r * 0.72, Ease.outCubic(Ease.at(h, 0, 0.1)) * (1 - sink), Ease.outQuint(Ease.at(h, 0.03, 0.2)))
	ring(d, mid, r * 0.98, h, 12, 2.6, 2)
	S.wave(d, CFrame.new(mid + UP * 0.45), Ease.at(h, 0, 0.4), r * 0.3, r * 1.15, 1.6, PALE, 1, GREEN)
	G.rubble(d, mid + UP, h, if d.low then 7 else 18, 0.7, 17, 6, nil)
	d:emit("dust", CFrame.new(mid + UP), Vector3.new(r, 1, r), 1.3, 3 * (1 - Ease.at(h, 0, 0.7)))
	d:light(mid + UP * 3, GREEN, r * 2.6, 3 * (1 - Ease.at(h, 0, 0.5)))
	for i = 1, #c.hits do
		local one = S.hit(c, i)
		G.blow(d, c, one.at, UP, t - one.t, 3.4, TONE, i)
	end
end
local function ribcageEnd(c: any): number
	return c.hit + 1.4
end
Bonecrawler["bonecrawler.special"] = {
	length = ribcageEnd,
	draw = ribcage,
	cues = { { 0.3, "sound", "bonecrawler.roar" }, { "hit", "sound", "bonecrawler.ribs" }, { "hit", "sound", "bonecrawler.stomp" }, { "hit", "shake", 0.45 }, { "hit", "split", 0.24 }, { "last", "sound", "bonecrawler.crumble" } },
}

-- ───── The Old Bones: it goes down small and comes up as what it was ─────
local HIT, OVER = 0.88, 1.76
local BIG = 2.5
Bonecrawler["bonecrawler.ultimate"] = {
	hit = HIT,
	length = OVER,
	scene = {
		beast = function(t: number, c: any): (CFrame, number)
			local home: CFrame = c.home or c.root
			if t < 0.4 or t > 1.46 then
				return Steps.facing(home.Position, c.to, home), 0.66
			end
			-- behind them, and it looks at the one who called it
			local dir = Steps.toward(c, c.to)
			local at = Vector3.new(c.to.X, home.Position.Y, c.to.Z) + dir * 9.5
			return Steps.facing(at, at - dir * 20, home), BIG
		end,
		dim = function(t: number): number
			return 0.3 * Ease.at(t, 0.1, 0.5) * (1 - Ease.at(t, HIT, HIT + 0.25))
		end,
		tint = function(t: number): (Color3, number)
			return GREEN, 0.18 * (if t >= HIT then 1 - Ease.at(t, HIT, HIT + 0.3) else 0)
		end,
	},
	draw = function(d: D, t: number, c: any)
		local f = Steps.stage(c)
		local mid = Vector3.new(f.Position.X, S.ground(c, f.Position, 0).Y, f.Position.Z)
		local dir = Steps.toward(c, mid)
		local h = t - HIT
		local gone = 1 - Ease.at(h, 0.5, 0.85)
		S.cracks(d, mid + UP * 0.1, 15, if d.low then 6 else 13, Ease.smooth(Ease.at(t, 0.26, 0.6)), CRACK, VEIN, gone, 5, 5)
		-- the floor breaks open behind them
		local rise = t - 0.46
		if rise >= 0 then
			ring(d, mid + dir * 9, 6.5, rise, 10, 4.6, 7)
			G.rubble(d, mid + dir * 9 + UP, rise, if d.low then 8 else 20, 1.1, 22, 2, nil)
			d:emit("dust", CFrame.new(mid + dir * 9 + UP), Vector3.new(9, 2, 9), 1.8, 4 * (1 - Ease.at(rise, 0, 0.5)))
			d:light(mid + dir * 7 + UP * 5, GREEN, 30, 2.4 * (1 - Ease.at(rise, 0.2, 0.7)))
		end
		if h < 0 then
			return
		end
		Blow.land(d, mid + UP * 0.05, h, 13, "stone", 8)
		ring(d, mid, 12, h, 16, 4, 3)
		-- and the rest of them come up too
		local sink = Ease.inCubic(Ease.at(h, 0.5, 0.84))
		for k = -1, 1, 2 do
			local across = Vector3.new(-dir.Z, 0, dir.X) * k
			cage(d, mid + across * 11 - dir * 1, dir, 5.6, Ease.outCubic(Ease.at(h, 0.05, 0.18)) * (1 - sink), Ease.outQuint(Ease.at(h, 0.08, 0.26)))
		end
		S.wave(d, CFrame.new(mid + UP * 0.45), Ease.at(h, 0, 0.5), 3, 20, 2.4, PALE, 1, GREEN)
		G.blow(d, c, mid + UP * 2.5, UP, h, 8, TONE, 4)
		d:light(mid + UP * 5, GREEN, 48, 3.4 * (1 - Ease.at(h, 0.05, 0.6)))
	end,
	stay = 2.4,
	after = function(d: D, t: number, c: any, depth: any)
		local f = Steps.stage(c)
		local mid = Vector3.new(f.Position.X, S.ground(c, f.Position, 0).Y, f.Position.Z)
		local long = if depth then depth.after else 2.4
		local on = 1 - Ease.at(t, long - 0.8, long)
		S.cracks(d, mid + UP * 0.1, 13, if d.low then 5 else 10, 1, CRACK, VEIN:Lerp(CRACK, Ease.at(t, 0.1, 1.1)), on, 5, 5) -- the green goes out, the cracks stay
		for i = 1, if d.low then 4 else 9 do
			local a = i * 2.4
			local out = Vector3.new(math.cos(a), 0, math.sin(a))
			S.slab(d, mid + out * (7 + 4 * Ease.rand(i)), out, 2.4, 1.6 + Ease.rand(i * 3), on, STONE_DARK, STONE, 1, i)
		end
		d:light(mid + UP * 1.5, GREEN, 16, 0.9 * on)
	end,
	cues = {
		{ 0.05, "sound", "bonecrawler.growl" }, { 0.24, "sound", "bonecrawler.crumble" }, { 0.46, "sound", "bonecrawler.wake" }, { 0.46, "shake", 0.3 }, { 0.6, "sound", "bonecrawler.roar" },
		{ "hit", "sound", "bonecrawler.skull" }, { "hit", "sound", "bonecrawler.quake" }, { "hit", "shake", 0.7 }, { "hit", "stop", 0.06 }, { "hit", "split", 0.45 },
	},
}

-- ───── wild ─────
Bonecrawler["bonecrawler.wild1"] = {
	length = function(c: any): number
		return c.hit + 1
	end,
	draw = function(d: D, t: number, c: any)
		local at = (c.root * CFrame.new(0, 2.2, -4)).Position
		local h = t - c.hit
		G.blow(d, c, at, c.root.LookVector, h, 5, TONE, 1)
		if h >= 0 then
			Blow.land(d, S.ground(c, at, 0.05).Position, h, 6, "stone", 2)
			G.rubble(d, at - UP, h, if d.low then 5 else 10, 0.6, 14, 3, nil)
		end
	end,
	cues = { { 0.1, "sound", "bonecrawler.charge" }, { "hit", "sound", "bonecrawler.ram" }, { "hit", "shake", 0.35 } },
}
Bonecrawler["bonecrawler.wild2"] = {
	length = ribcageEnd, draw = ribcage,
	cues = { { 0.2, "sound", "bonecrawler.growl" }, { "hit", "sound", "bonecrawler.ribs" }, { "hit", "shake", 0.45 }, { "hit", "split", 0.24 } },
}
Bonecrawler["bonecrawler.wild3"] = {
	length = ribcageEnd,
	draw = function(d: D, t: number, c: any)
		local mid = S.ground(c, S.hit(c, 1).at, 0).Position
		local r = c.attack.radius or 12
		local h = t - c.hit
		S.cracks(d, mid + UP * 0.1, r, if d.low then 6 else 11, Ease.smooth(Ease.at(t, c.hit * 0.3, c.hit)), CRACK, VEIN, 1 - Ease.at(h, 0.9, 1.4), 6)
		if h >= 0 then
			Blow.land(d, mid + UP * 0.05, h, r * 0.8, "stone", 8)
			ring(d, mid, r * 0.6, h, 9, 3, 4)
			ring(d, mid, r, h - 0.08, 14, 3.8, 3)
			S.wave(d, CFrame.new(mid + UP * 0.45), Ease.at(h, 0, 0.45), 2, r * 1.15, 2, PALE, 1, GREEN)
			G.rubble(d, mid + UP, h, if d.low then 7 else 16, 0.8, 18, 6, nil)
		end
	end,
	cues = { { 0.2, "sound", "bonecrawler.roar" }, { "hit", "sound", "bonecrawler.quake" }, { "hit", "shake", 0.55 }, { "hit", "split", 0.3 } },
}

return Bonecrawler
