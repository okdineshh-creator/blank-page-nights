--!strict
-- The aura of somebody who has trained for minutes without a break, drawn in four steps. First the ground tears open and
-- small flames lick at the feet, then a crown of fire stands around the body, then stones leave the ground, and at last it
-- burns high above the head, with lightning and a pillar of light that can be seen from everywhere. All of it throbs with
-- the bass. Who has one, and how far it is, says Controllers/Auras.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local DrawModule = require(Shared.Kit.Draw)
local Ease = require(Shared.Kit.Ease)
local Types = require(Shared.Types)
local S = require(script.Parent.Parent.Common.Shapes)

type Draw = DrawModule.Draw
export type Look = {
	step: number, show: number, -- 1 to 4, and how much of it is there, 0 to 1
	since: number, t: number, -- seconds since this step began, and since the aura began
	hit: number, -- how hard the bass hits right now, 0 to 1
	feet: Vector3, -- under the player
	torn: Vector3, open: number, -- where the ground is torn open, and how far, 0 to 1
	waves: { { t: number, hard: number, at: Vector3 } }, -- one for each blow of the bass
	color: Types.Element, seed: number,
	fine: boolean, -- all its parts: your own, and the nearest ones
}

local Aura = {}

local TAU = 2 * math.pi
-- of the four steps
local WIDE = { 4.2, 5.6, 7, 8.6 } -- studs the ground is torn open
local CRACKS = { 4, 6, 8, 10 }
local CROWN = { 8, 11, 14, 18 } -- flames that stand around the body
local FLAMES, HIGH = { 0, 6, 9, 12 }, { 1.8, 4.6, 7.4, 11 } -- soft ones that wind up between them, and how high all of them are
local HOOPS = { 0, 0, 3, 6 } -- rings that climb up around the body
local BEAMS = { 6, 4.4, 2.9, 1.2 } -- the widths of the light in the pillar, one inside the other
local STONES = { 0, 0, 6, 10 }
local WAVE = 0.55 -- seconds a wave runs over the ground
local BURST = 0.8 -- seconds of the light when a new step begins
local INK, NIGHT = S.ink, Color3.fromHex("2A2433")
local THIN, FULL = { 0, 0.85, 0.5, 0 }, { 0, 0.7, 0.6, 0 } -- how solid a flame is from its foot to its tip

-- one table of colours for each element for good, the painter remembers them
local fires: { [string]: { hot: { Color3 }, body: { Color3 }, dark: { Color3 } } } = {}
local function fireOf(color: Types.Element)
	local fire = fires[color.id]
	if not fire then
		fire = {
			hot = { color.main, color.light, color.light, color.main }, body = { color.deep, color.main, color.glow, color.main },
			dark = { INK, INK, NIGHT, NIGHT },
		}
		fires[color.id] = fire
	end
	return fire
end

local function around(at: Vector3, a: number, far: number, high: number): Vector3
	return at + Vector3.new(math.cos(a) * far, high, math.sin(a) * far)
end

-- The crown: flames with a dark edge and a hot core that shoot up and thin out, each in its own time. Those between the
-- camera and the player stay low, so that nobody disappears in their own fire.
local function crown(d: Draw, a: Look)
	local n = if a.fine and not d.low then CROWN[a.step] else math.ceil(CROWN[a.step] * 0.6)
	local tall = HIGH[a.step] * a.show * (0.85 + 0.35 * a.hit)
	local gap = d.eye.Position - a.feet
	local toEye = Vector3.new(gap.X, 0, gap.Z)
	toEye = if toEye.Magnitude < 0.1 then Vector3.new(0, 0, 1) else toEye.Unit
	for i = 1, n do
		local s = a.seed + i * 3.7
		local x = (a.t * (1.5 + 0.9 * Ease.rand(s)) + Ease.rand(s + 1)) % 1
		local turn = i / n * TAU + a.t * 0.3 + 0.25 * Ease.rand(s + 5)
		local dir = Vector3.new(math.cos(turn), 0, math.sin(turn))
		local ahead = dir:Dot(toEye)
		local low = if ahead > 0.2 then 1 - 0.65 * math.min(1, (ahead - 0.2) / 0.5) else 1
		local high = tall * low * (0.5 + 0.5 * Ease.rand(s + 2)) * (0.3 + 0.7 * math.sin(math.pi * x ^ 0.6))
		local wide = (0.75 + 0.2 * a.step) * (0.8 + 0.4 * Ease.rand(s + 3)) * (1 - 0.4 * x)
		S.spike(d, nil :: any, a.feet + dir * (2.2 + 0.2 * a.step), wide, high, 0.1 + 0.16 * Ease.rand(s + 4), dir, INK, a.color.main, a.color.light, a.show)
	end
end

-- Soft tongues that wind up around the body. Every third one is ink, so that the light has something to stand out against.
local function flames(d: Draw, a: Look)
	local fire = fireOf(a.color)
	local n = FLAMES[a.step]
	n = if a.fine and not d.low then n else math.ceil(n * 0.5)
	local tall = HIGH[a.step] * a.show * (0.86 + 0.3 * a.hit)
	for i = 1, n do
		local s = a.seed + i * 3.7
		local x = (a.t * (1.1 + 0.5 * Ease.rand(s)) + Ease.rand(s + 1)) % 1
		local dark = i % 3 == 0
		local from = i / n * TAU + Ease.rand(s + 2) + a.t * 0.5
		local far = (if dark then 2.1 else 1.5) + 0.3 * Ease.rand(s + 3)
		local size = Ease.bump(x)
		local low, high = 0.1 + tall * 0.42 * x * x, tall * (0.35 + 0.65 * x) * (0.75 + 0.4 * Ease.rand(s + 4))
		local foot, tip = around(a.feet, from, far, low), around(a.feet, from + 0.9, far * 0.62, high)
		local gap = (high - low) / 3
		d:lick(foot, around(a.feet, from + 0.25, far * 1.15, low + gap), around(a.feet, from + 0.7, far * 0.95, high - gap), tip,
			(if dark then 2 else 1.7) * size, 0.2, if dark then fire.dark elseif i % 2 == 0 then fire.hot else fire.body, if dark then FULL else THIN,
			size * a.show * (if dark then 0.8 else 0.75 + 0.25 * a.hit), if dark then "dark" else "soft")
	end
end

-- Stones that have left the ground. They circle slowly and jump with every blow.
local function stones(d: Draw, a: Look)
	local n = if a.fine and not d.low then STONES[a.step] else STONES[a.step] // 2
	for i = 1, n do
		local s = a.seed * 1.3 + i * 5.1
		local up = Ease.outCubic(math.clamp((a.since - i * 0.06) / 0.7, 0, 1)) * a.show
		local high = (0.5 + 3.4 * Ease.rand(s) + 0.3 * math.sin(a.t * 1.6 + i * 2) + 0.55 * a.hit) * up
		local at = around(a.feet, i / n * TAU + a.t * 0.45, 3 + 1.3 * Ease.rand(s + 1), high)
		local turn = CFrame.new(at) * CFrame.Angles(a.t * 0.7 + i, a.t * 0.9 + s, 0)
		local size = (0.35 + 0.5 * Ease.rand(s + 2)) * math.min(1, up * 1.5)
		d:box(turn, Vector3.new(size, size * 0.8, size * 1.2), NIGHT, 1, "basalt")
		d:box(turn, Vector3.new(size * 1.04, size * 0.14, size * 1.24), a.color.main, 0.5 + 0.5 * a.hit)
	end
end

local function ground(d: Draw, a: Look)
	local wide, col = WIDE[a.step] * a.show, a.color
	local at = a.torn + Vector3.new(0, 0.05, 0)
	if a.open > 0.02 then
		if a.fine then
			S.blot(d, at, wide * 0.42 * a.open, INK, 0.75, a.seed, 7)
		end
		local n = if a.fine then CRACKS[a.step] else math.ceil(CRACKS[a.step] * 0.5)
		S.cracks(d, at, wide, n, a.open, INK, col.main:Lerp(col.light, a.hit), a.show, a.seed, if a.step >= 3 then 4 else 3)
	end
	-- a broken ring that turns, and from the third step on one of our own writing
	local foot = CFrame.new(a.feet + Vector3.new(0, 0.12, 0))
	local far = wide * (0.62 + 0.05 * a.hit)
	for i = 1, 3 do
		d:ring(foot * CFrame.Angles(0, a.t * 0.7 + i * TAU / 3, 0), far, 0.14 + 0.2 * a.hit, col.light, (0.55 + 0.45 * a.hit) * a.show, 84)
	end
	if a.step >= 3 and a.fine then
		S.glyph(d, foot * CFrame.new(0, 0.03, 0), wide * 0.8, col.main, (0.35 + 0.5 * a.hit) * a.show, a.t * 0.5, math.min(1, a.since / 0.6), if a.step == 4 then 5 else 0)
	end
	for _, w in a.waves do
		local x = w.t / WAVE
		if x < 1 then
			S.wave(d, w.at + Vector3.new(0, 0.1, 0), x, 1.2, wide * (1 + 0.55 * w.hard), 0.9 * w.hard, col.light, a.show * w.hard, if w.hard > 0.7 and a.fine then col.main else nil)
		end
	end
end

-- The moment a new step begins: a wall of light runs out and sparks fly.
local function burst(d: Draw, a: Look)
	local x = a.since / BURST
	if x >= 1 then
		return
	end
	local wide = WIDE[a.step] * 1.9
	S.wave(d, a.feet + Vector3.new(0, 0.14, 0), x, 1, wide, 1.8, a.color.light, 1 - x, a.color.main)
	d:sparks(a.feet + Vector3.new(0, 1, 0), a.since, {
		n = 8 + 7 * a.step, seed = a.seed + a.step, color = a.color.light, color2 = a.color.main, speed = 14 + 5 * a.step, spread = 0.45, gravity = 26, size = 0.3, long = 2.6, life = BURST,
	})
	d:light(a.feet + Vector3.new(0, 4, 0), a.color.light, 26, 1.6 * (1 - x))
end

-- Rings of light that climb and widen.
local function hoops(d: Draw, a: Look)
	local n, top = if a.fine then HOOPS[a.step] else HOOPS[a.step] // 2, HIGH[a.step] * 1.7
	for i = 1, n do
		local x = (a.t * 0.6 + i / n) % 1
		d:ring(CFrame.new(a.feet + Vector3.new(0, 0.3 + top * x * x, 0)), 2.3 + 1.5 * x, 0.12 + 0.3 * (1 - x) * (0.6 + 0.4 * a.hit), a.color.light, (1 - x) * a.show)
	end
end

-- Light that can be seen from the square. It stands behind the player, so that they stand out dark against it.
local function pillar(d: Draw, a: Look)
	local gap = a.feet - d.eye.Position
	local flat = Vector3.new(gap.X, 0, gap.Z)
	local high = 38 * a.show
	local at = CFrame.new(a.feet + (if flat.Magnitude > 0.1 then flat.Unit * 3 else Vector3.zero) + Vector3.new(0, high / 2, 0))
	for i, wide in BEAMS do
		if not a.fine and i % 2 == 1 then
			continue
		end
		local w = wide * (1 + 0.35 * a.hit)
		d:box(at * CFrame.Angles(0, a.t * (if i % 2 == 0 then 0.5 else -0.4) + i, 0), Vector3.new(w, high, w), if i == #BEAMS then a.color.light else a.color.main, (0.05 + 0.05 * i + 0.12 * a.hit) * a.show)
	end
	if a.fine then
		d:motes(at * CFrame.new(0, -high / 2, 0), a.t, { n = 14, radius = 3.4, height = high * 0.7, color = a.color.light, size = 0.3, period = 1.6, seed = a.seed, alpha = a.show })
	end
end

function Aura.draw(d: Draw, a: Look)
	if a.show < 0.02 then
		return
	end
	local col = a.color
	ground(d, a)
	crown(d, a)
	flames(d, a)
	hoops(d, a)
	stones(d, a)
	burst(d, a)
	d:motes(a.feet, a.t, { n = if a.fine then 4 + 4 * a.step else 4, radius = 1.6 + 0.6 * a.step, height = 2.5 + 1.6 * a.step, color = col.light, size = 0.17, period = 1.5, spin = 0.7, alpha = a.show, seed = a.seed })
	if a.fine then
		d:light(a.feet + Vector3.new(0, 3, 0), col.main, 10 + 3 * a.step, (0.25 + 0.6 * a.hit) * a.show * (0.4 + 0.15 * a.step))
	end
	if a.step == 4 then
		pillar(d, a)
		if a.fine and a.hit > 0.45 then -- lightning, only on the blow itself
			local n = if d.low then 1 else 3
			for i = 1, n do
				local s = math.floor(a.t * 24) * 7 + i * 13
				local way = Ease.rand(s) * TAU
				d:zap(around(a.feet, way, 0.8, 1 + 3 * Ease.rand(s + 1)), around(a.feet, way + 0.7 * (Ease.rand(s + 2) - 0.5), 3.6 + 1.5 * Ease.rand(s + 3), 0.2), 0.14, col.light, a.hit, s, 0.3)
			end
		end
	end
end

return Aura
