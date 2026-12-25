--!strict
-- What the ten devils in black and white share when they come out of the forge: the black flame with a pale edge, and shapes
-- that stay black in front of a light. No instances here.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Shared
local Kit = require(Shared.Kit)
local Theme = require(Shared.Theme)
local Library = script.Parent.Parent
local Bits = require(Library.Bits)
local Ranks = require(Library.Ranks)

local Ease = Kit.Ease
type Draw = Kit.Draw
type Look = Ranks.Look

local V3, CF, ANG = Vector3.new, CFrame.new, CFrame.Angles
local sin, cos, pi, floor, rand = math.sin, math.cos, math.pi, math.floor, Ease.rand
local at = Ease.at

export type Place = { s: number, clock: number, y: number, r: number, top: number, calm: boolean } -- the same as in Arrive.luau
export type Hand = { n: number, wide: number, long: number, claw: number, high: number, gap: number } -- as in Devil.luau
-- Everything that is told by the sign of one of the ten. Black, grey and white only, and Look.red where the person allows it
export type Own = {
	hand: Hand,
	-- what is heard while its eye opens (1.75) and finds you (2.45): seconds of the dread, and a word of its own sounds
	heard: { { at: number, word: string } },
	-- one of many eyes in the dark, it looks to -z. w = how wide, lid = 0 shut to 1 open, side = 1 or -1
	eye: (d: Draw, cf: CFrame, w: number, lid: number, look: Look, side: number, alpha: number) -> (),
	-- the great eye in the ink. mid = its middle, open 0 to 1, x and y = where it looks, found 1 = it has seen you, beat 1 = a heartbeat
	stare: (d: Draw, mid: CFrame, open: number, x: number, y: number, found: number, beat: number, clock: number, look: Look) -> (),
	-- piece i of what breaks out of the page where it lands. foot = its place, way = outwards, long = its size
	thorn: (d: Draw, foot: Vector3, way: Vector3, long: number, look: Look, i: number, clock: number) -> (),
	-- what hangs behind it. c = the middle, r = the radius, x = 0 to 1 while it appears
	sun: (d: Draw, c: Vector3, r: number, clock: number, x: number, look: Look) -> (),
	-- what flies around it, o.s seconds after its roar
	air: (d: Draw, o: Place, look: Look) -> (),
}

local BLACK, COAL, STONE, GREY = Theme.hex("050507"), Theme.hex("15151A"), Theme.hex("34343C"), Theme.hex("6E6E78")
local PALE, NIGHT = { Theme.hex("77777F"), Theme.hex("D6D6DE"), Theme.hex("ECECF2"), Theme.hex("C9C9D2") }, { BLACK, BLACK }
local FADE, SOLID = { 0.3, 1, 1, 0.9 }, { 1, 1, 1, 1 }
local Common = { BLACK = BLACK, COAL = COAL, STONE = STONE, GREY = GREY, PALE = PALE, NIGHT = NIGHT, FADE = FADE, SOLID = SOLID }

function Common.face(p: Vector3): CFrame -- a flat thing at p that faces the camera
	return CF(p) * ANG(pi / 2, 0, 0)
end
function Common.rim(c: Vector3, a: number, r: number, z: number): Vector3 -- a place around c. a = the angle from the top, z = how far behind it
	return c + V3(sin(a) * r, cos(a) * r, z)
end
function Common.out(a: number, r: number, y: number): Vector3
	return V3(sin(a) * r, y, cos(a) * r)
end

-- A black flame with a pale edge, the one they all wear over their heads. x: 0 it licks up, 0.55 it tears off, 1 it is gone
function Common.wisp(d: Draw, foot: Vector3, up: Vector3, size: number, x: number, t: number, seed: number)
	if x <= 0 or x >= 1 or size < 0.05 then
		return
	end
	local way = up.Unit
	local side = d.eye.RightVector
	side = (side - way * side:Dot(way))
	side = if side.Magnitude < 0.05 then d.eye.UpVector else side.Unit
	local off = math.max(0, (x - 0.55) / 0.45)
	local long = size * math.min(1, 0.3 + x * 1.7) * (1 - 0.6 * off * off)
	local a = foot + way * size * 0.95 * off
	local sway, curl = sin(t * (5 + 3 * rand(seed)) + seed * 7), sin(t * (8 + 3 * rand(seed + 3)) + seed * 3.1)
	local b1 = a + way * long * 0.34 + side * long * 0.2 * sway
	local b2 = a + way * long * 0.72 - side * long * (0.26 * sway + 0.1 * curl)
	local tip = a + way * long + side * long * (0.16 * curl + 0.12 * sway)
	local w = size * 0.42 * (1 - 0.75 * off) * math.min(1, x * 6)
	local alpha = 1 - off ^ 2.4
	local near = d.eye.LookVector * -0.07 * size
	local line = 0.028 * size + 0.04 -- how thick the pale edge is
	if not d.low then
		d:lick(a - near, b1 - near, b2 - near, tip + way * line * 4 - near, w * 2.2, w, PALE, FADE, alpha * 0.22, "soft")
	end
	d:lick(a, b1, b2, tip + way * line * 3, w + 2 * line, line * 1.6, PALE, FADE, alpha, "ink")
	d:lick(a - way * line + near, b1 + near, b2 + near, tip + near, w, 0.02, NIGHT, SOLID, alpha, "ink")
end

-- the ring of those flames around its feet
function Common.flames(d: Draw, o: Place, n: number)
	local on = Ease.outCubic(at(o.s, 0, 0.3))
	for i = 1, n do
		local own = o.clock * (0.9 + 0.45 * rand(i * 1.9)) + rand(i * 3.3)
		local k = floor(own)
		local a = (i + 0.7 * rand(i + k * 1.7)) / n * 2 * pi
		local back = 0.5 + 0.5 * cos(a)
		Common.wisp(d, V3(sin(a) * o.r * 1.35, o.y, cos(a) * o.r * 0.95), V3(sin(a) * 0.15, 1, 0), (1.5 + 3.4 * back) * (0.7 + 0.6 * rand(i * 2.1 + k)) * on, own % 1, o.clock, i)
	end
end

-- a black point from a to b with the same pale edge. bend pulls its middle to one side
function Common.spike(d: Draw, a: Vector3, b: Vector3, wide: number, bend: Vector3, alpha: number)
	local gap = b - a
	if gap.Magnitude < 0.1 or wide < 0.03 then
		return
	end
	local way, line = gap.Unit, 0.045 + 0.04 * wide
	local near = d.eye.LookVector * -0.06
	local b1, b2 = a + gap * 0.33 + bend * 0.6, a + gap * 0.7 + bend
	d:lick(a, b1, b2, b + way * line * 5, wide + 2 * line, line, PALE, FADE, alpha, "ink")
	d:lick(a - way * line + near, b1 + near, b2 + near, b + near, wide, 0.02, NIGHT, SOLID, alpha, "ink")
end

-- low mist in greys around its feet
function Common.fog(d: Draw, o: Place, look: Look, much: number)
	d:emit("mist", CF(0, o.y + 0.4, 0), V3(o.r * 3, 0.5, o.r * 2), 1.6, much * at(o.s, 0, 0.6), Bits.run(look.color:Lerp(BLACK, 0.45), look.deep))
end

return Common
