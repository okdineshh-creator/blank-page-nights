--!strict
-- Small things that several parts of the show draw: flames, chains, loose pages.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Shared
local Kit = require(Shared.Kit)
local Theme = require(Shared.Theme)
local Look = require(Shared.Looks.Loot)
local Letters = require(Shared.Looks.Areas.Letters)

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

-- Colours of a soft streak, made once: the engine wants the same table again every frame. Colours that drift are rounded.
local kept: { [string]: { Color3 } }, kept_ = {}, 0
local function run(...: Color3): { Color3 }
	local list, key = { ... }, ""
	for i, c in list do
		c = Color3.new(math.round(c.R * 32) / 32, math.round(c.G * 32) / 32, math.round(c.B * 32) / 32)
		list[i] = c
		key ..= c:ToHex()
	end
	local old = kept[key]
	if old then
		return old
	end
	kept_ += 1
	if kept_ > 400 then
		kept, kept_ = {}, 0
	end
	kept[key] = list
	return list
end
Bits.run = run

-- light without an edge around a place
local EVEN = { 1, 1 }
function Bits.glow(d: Draw, p: Vector3, radius: number, color: Color3, alpha: number)
	local up = d.eye.UpVector * radius
	d:lick(p - up, p - up * 0.33, p + up * 0.33, p + up, radius * 2, radius * 2, run(color), EVEN, alpha, "soft")
end
-- a shaft of light from a to b, without an edge. It gets weaker on its way
local SHAFT = { 0.9, 1, 0.7, 0.25 }
function Bits.ray(d: Draw, a: Vector3, b: Vector3, w0: number, w1: number, color: Color3, alpha: number)
	d:lick(a, a:Lerp(b, 0.33), a:Lerp(b, 0.67), b, w0, w1, run(color), SHAFT, alpha, "soft")
end

-- the flame of a candle: a soft body that licks and bends, with a bright drop in it
local FLAME = { 0.8, 1, 0.7, 0 }
function Bits.flame(d: Draw, p: Vector3, size: number, t: number, seed: number, bend: Vector3, bright: number, tone: Tone?)
	if size <= 0.03 then
		return
	end
	local f = 1 + 0.12 * sin(t * 11 + seed * 3) + 0.08 * sin(t * 17 + seed)
	local h = 4.4 * size * f
	local outer, inner = if tone then tone.main else FIRE, if tone then tone.light else HOT
	local sway = V3(sin(t * 5 + seed), 0, cos(t * 4 + seed * 2)) * 0.34 * size + bend
	local tip = p + V3(0, h, 0) + sway
	d:lick(p - V3(0, 0.9 * size, 0), p + V3(0, h * 0.3, 0) - sway * 0.3, p + V3(0, h * 0.68, 0) + sway * 0.3, tip + V3(0, 0.6 * size, 0), 3 * size, 0.8 * size, run(inner, outer, outer:Lerp(INK, 0.35)), FLAME, 1, "soft")
	local up = V3(0, h * 0.7, 0) + sway * 0.6
	d:ball(Kit.Draw.along(p + V3(0, 0.62 * size, 0), up), V3(0.86, 1.2, 0.86) * size, inner:Lerp(WHITE, 0.45))
	d:cone(Kit.Draw.along(p + V3(0, 0.74 * size, 0), up), 0.4 * size, up.Magnitude - 0.74 * size, inner)
	if bright > 0 then
		Bits.glow(d, p + V3(0, h * 0.35, 0), 5 * size, outer, 0.2 * bright)
	end
end

-- one letter of the ink script, the only magic writing there is in this world. It stands in the plane of cf, its top along +y
function Bits.letter(d: Draw, cf: CFrame, i: number, size: number, color: Color3, alpha: number)
	if size < 0.05 or alpha < 0.02 then
		return
	end
	for _, mark in Letters[(i - 1) % #Letters + 1] do
		local at3, a, b = cf * CF(-mark[2] * size, mark[3] * size, 0), mark[4] * size, (mark[5] or mark[4]) * size
		if mark[1] == "drop" then
			d:ball(at3, V3(a, a, 0.3 * size), color, alpha)
		elseif mark[1] == "leaf" then
			d:box(at3 * ANG(0, 0, pi / 4), V3(a * 0.8, a * 0.8, 0.2 * size), color, alpha)
		else
			d:box(at3, V3(a, b, 0.2 * size), color, alpha)
		end
	end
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
		Bits.glow(d, cf.Position, 3 * size, loot.light, 0.5 * glow)
	end
end

-- the same piece as a dark shape: there are too few of them
local Shade = setmetatable({}, { __index = Melt })
Shade.__index = Shade
local shade = setmetatable({ to = nil :: any, x = 0, low = false }, Shade)
local DARK = Theme.hex("1B1820")
function Shade.shape(self: any, kind: string, cf: CFrame, size: Vector3, _color: Color3, alpha: number, _mat: string)
	self.to:shape(kind, cf, size, DARK, alpha, "smooth")
end
function Shade.post(self: any, cf: CFrame, width: number, height: number, _color: Color3, alpha: number, _mat: string)
	self.to:post(cf, width, height, DARK, alpha, "smooth")
end
function Shade.cone(self: any, cf: CFrame, radius: number, height: number, _color: Color3, alpha: number)
	self.to:cone(cf, radius, height, DARK, alpha)
end
function Shade.ring(self: any, cf: CFrame, radius: number, inner: number, _color: Color3, alpha: number, arc: number)
	self.to:ring(cf, radius, inner, DARK, alpha, arc)
end
function Shade.sheet(_self: any) end
local dull = Kit.Draw.new(shade :: any)
function Bits.shade(d: Draw, cf: CFrame, size: number, loot: Loot, clock: number)
	shade.to, dull.low, dull.eye = d.to, d.low, d.eye
	Look.draw(dull, loot.id, cf, clock, size * 2.2, 1)
end

return Bits
