--!strict
-- Small things that several parts of the show draw: flames, chains, loose pages.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Shared
local Kit = require(Shared.Kit)
local Theme = require(Shared.Theme)
local Look = require(Shared.Looks.Loot)

local Ease = Kit.Ease
type Draw = Kit.Draw
export type Tone = { main: Color3, light: Color3, deep: Color3, glow: Color3 }
export type Loot = { id: string, light: Color3 }

local Bits = {}

local V3, CF, ANG = Vector3.new, CFrame.new, CFrame.Angles
local sin, cos, pi = math.sin, math.cos, math.pi
local bump = Ease.bump
local WHITE, INK, PAGE, OLD = Theme.Color.white, Theme.Color.ink, Theme.Color.parchment, Theme.Color.oldPage
local FIRE, HOT, LIGHT = Theme.hex("FF8A2B"), Theme.hex("FFC24D"), Theme.hex("FFF3CF")

-- one tongue of fire: a drop with a real point
local function drop(d: Draw, foot: Vector3, tip: Vector3, width: number, color: Color3)
	local up = tip - foot
	local dir = up.Unit
	d:ball(Kit.Draw.along(foot + dir * width * 0.55, up), V3(width, width * 1.3, width), color)
	d:cone(Kit.Draw.along(foot + dir * width * 0.72, up), width * 0.47, up.Magnitude - width * 0.72, color)
end

function Bits.flame(d: Draw, p: Vector3, size: number, t: number, seed: number, bend: Vector3, bright: number, tone: Tone?)
	if size <= 0.03 then
		return
	end
	local f = 1 + 0.12 * sin(t * 11 + seed * 3) + 0.08 * sin(t * 17 + seed)
	local tip = V3(sin(t * 5 + seed) * 0.18, 0, cos(t * 4 + seed * 2) * 0.18) * size + bend
	local h = 3.7 * size * f
	local outer, inner = if tone then tone.main else FIRE, if tone then tone.light else HOT
	drop(d, p, p + V3(0, h, 0) + tip, 1.7 * size, outer)
	drop(d, p + V3(0, 0.1 * size, -0.35 * size), p + V3(0, h * 0.72, -0.35 * size) + tip * 0.7, 1.1 * size, inner)
	d:ball(p + V3(0, h * 0.2, -0.62 * size), V3(0.6 * size, h * 0.3, 0.6 * size), if tone then inner:Lerp(WHITE, 0.2) else WHITE, 1)
	if bright > 0 then
		d:ball(p + V3(0, h * 0.35, 0), 4.6 * size, inner, 0.09 * bright)
	end
	if bright > 0 and not d.low then
		d:ball(p + V3(0, h * 0.35, 0), 6.6 * size, outer, 0.05 * bright)
	end
end

-- a big tongue of fire that bends as it rises: soft lumps that shrink, then a point
function Bits.tongue(d: Draw, foot: Vector3, side: Vector3, h: number, w: number, q: number, color: Color3, lumps: number)
	if h < 1 then
		return
	end
	local tall = h * (1 + 0.08 * sin(q * 2.7))
	local function spot(f: number): Vector3
		return foot + V3(0, tall * f, 0) + side * (sin(q - f * 3.6) * w * 0.6 * f)
	end
	local last, top = foot, 0.62
	for k = 1, lumps do
		local f = top * k / lumps
		local p = spot(f)
		local wide = w * (1 - f * 0.72)
		d:ball(Kit.Draw.along((last + p) / 2, p - last), V3(wide, (p - last).Magnitude * 1.5, wide), color)
		last = p
	end
	local from = spot(top - 0.14)
	d:cone(Kit.Draw.along(from, spot(1) - from), w * 0.3, (spot(1) - from).Magnitude, color)
end

-- a loose page with a torn corner and three lines of writing. glow 1 = made of light
function Bits.page(d: Draw, cf: CFrame, size: number, glow: number, alpha: number, edge: Color3?)
	d:box(cf, V3(2.3, 3.1, 0.06) * size, PAGE:Lerp(LIGHT, glow), alpha, if glow > 0.5 then "neon" else "smooth")
	if d.low then
		return
	end
	d:box(cf * CF(1.0 * size, -1.3 * size, 0) * ANG(0, 0, 0.7), V3(0.9, 0.7, 0.05) * size, OLD, alpha, "smooth")
	for k = 1, 3 do
		d:box(cf * CF(-0.1 * size, (1.2 - k * 0.62) * size, 0), V3(1.6 - k * 0.16, 0.13, 0.1) * size, edge or INK, alpha * 0.8, "smooth")
	end
end

-- a chain from a to b with a little slack, drawn as links that face each other in turn
function Bits.chain(d: Draw, a: Vector3, b: Vector3, sag: number, color: Color3, size: number)
	local gap = (b - a).Magnitude
	local n = math.clamp(math.floor(gap / (size * 1.35)), 3, if d.low then 10 else 26)
	local last = a
	for i = 1, n do
		local x = i / n
		local p = a:Lerp(b, x) + V3(0, -sag * bump(x), 0)
		local cf = Kit.Draw.along((last + p) / 2, p - last)
		d:ring(cf * ANG(pi / 2, 0, 0) * ANG(0, 0, if i % 2 == 0 then 0.95 else -0.62), size, size * 0.34, color, 1)
		last = p
	end
end

-- ───────────────────────── loot ─────────────────────────
-- What enemies drop, as it flies into the ink: the same pieces that lie on the ground, bigger, and lighter and
-- lighter until they are only light.
local Melt = {}
Melt.__index = Melt
local melt = setmetatable({ to = nil :: any, x = 0, low = false }, Melt)
function Melt.shape(self: any, kind: string, cf: CFrame, size: Vector3, color: Color3, alpha: number, mat: string)
	self.to:shape(kind, cf, size, color:Lerp(LIGHT, self.x), alpha, if self.x > 0.4 then "neon" else mat)
end
function Melt.post(self: any, cf: CFrame, width: number, height: number, color: Color3, alpha: number, mat: string)
	self.to:post(cf, width, height, color:Lerp(LIGHT, self.x), alpha, if self.x > 0.4 then "neon" else mat)
end
function Melt.cone(self: any, cf: CFrame, radius: number, height: number, color: Color3, alpha: number)
	self.to:cone(cf, radius, height, color:Lerp(LIGHT, self.x), alpha)
end
function Melt.ring(self: any, cf: CFrame, radius: number, inner: number, color: Color3, alpha: number, arc: number)
	self.to:ring(cf, radius, inner, color:Lerp(LIGHT, self.x), alpha, arc)
end
function Melt.sheet(self: any, ...: any)
	self.to:sheet(...)
end
function Melt.light(_self: any) end
local soft = Kit.Draw.new(melt :: any)

-- glow 0 = as it is, 1 = about to melt into light
function Bits.loot(d: Draw, cf: CFrame, size: number, loot: Loot, clock: number, glow: number)
	melt.to, melt.x, soft.low, soft.eye = d.to, glow * 0.8, d.low, d.eye
	Look.draw(soft, loot.id, cf, clock, size * 2.2, 1)
	if glow > 0.05 then
		d:ball(cf, 3.6 * size, loot.light, 0.3 * glow)
	end
end

return Bits
