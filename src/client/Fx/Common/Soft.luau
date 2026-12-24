--!strict
-- Soft smoke, dust, flames, mist and embers: real Roblox particles, made of pictures every Roblox client already has.
-- Parts draw the hard and clear shapes of an effect, this adds what parts can not do.
-- Effects never call it themselves: S.soft and S.puffs in Shapes.luau do. Our preview pictures have no particles.
local Workspace = game:GetService("Workspace")

local Soft = {}

-- true inside Roblox, false where our tools draw previews
Soft.real = type((UserSettings :: any)) == "function"

local PICTURES = "rbxasset://textures/particles/"

type Curve = { { number } } -- { share of its life, value }, ...
export type Kind = {
	picture: string,
	life: { number }, -- seconds, from and to
	speed: { number }, -- studs per second when it starts, from and to
	spread: number, -- degrees away from "up"; 180 = every way
	rise: number, -- pulled up this much, studs per second in a second
	drag: number, -- halves its speed this many times a second
	turn: number, -- degrees per second, either way
	size: Curve, -- 1 = the size the effect asked for
	see: Curve, -- 0 invisible, 1 solid
	glow: number, -- 0 = lit by the sun like anything else, 1 = pure light
}
-- What an effect may set for itself. colors: from its birth to its end.
export type Options = { n: number, size: number, colors: { Color3 }, wide: Vector3?, life: { number }?, speed: { number }?, rise: number?, see: number?, seed: number? }
export type Plan = { kind: Kind, n: number, size: number, colors: { Color3 }, wide: Vector3, life: { number }, speed: { number }, rise: number, see: number }

local KIND: { [string]: Kind } = {
	smoke = {
		picture = "smoke_main", life = { 0.7, 1.25 }, speed = { 1, 5 }, spread = 180, rise = 4, drag = 2.5, turn = 50,
		size = { { 0, 0.45 }, { 0.3, 1 }, { 1, 1.7 } }, see = { { 0, 0 }, { 0.1, 0.62 }, { 0.5, 0.42 }, { 1, 0 } }, glow = 0,
	},
	dust = {
		picture = "smoke_main", life = { 0.5, 1 }, speed = { 3, 11 }, spread = 85, rise = 0.6, drag = 4.5, turn = 60,
		size = { { 0, 0.4 }, { 0.3, 1 }, { 1, 1.6 } }, see = { { 0, 0 }, { 0.08, 0.6 }, { 0.5, 0.36 }, { 1, 0 } }, glow = 0,
	},
	mist = {
		picture = "smoke_main", life = { 0.45, 0.9 }, speed = { 2, 7 }, spread = 180, rise = 0, drag = 4, turn = 40,
		size = { { 0, 0.4 }, { 0.3, 1 }, { 1, 1.7 } }, see = { { 0, 0 }, { 0.12, 0.45 }, { 0.6, 0.26 }, { 1, 0 } }, glow = 0.35,
	},
	flame = {
		picture = "fire_main", life = { 0.25, 0.55 }, speed = { 2, 9 }, spread = 75, rise = 20, drag = 3, turn = 140,
		size = { { 0, 0.5 }, { 0.2, 1 }, { 1, 0.15 } }, see = { { 0, 0 }, { 0.08, 1 }, { 0.6, 0.8 }, { 1, 0 } }, glow = 0.6,
	},
	embers = {
		picture = "sparkles_main", life = { 0.5, 1.3 }, speed = { 4, 16 }, spread = 180, rise = 7, drag = 2.5, turn = 0,
		size = { { 0, 1 }, { 0.7, 0.8 }, { 1, 0 } }, see = { { 0, 1 }, { 0.8, 1 }, { 1, 0 } }, glow = 1,
	},
}

-- Everything one call will do, with what the effect left out filled in.
function Soft.plan(name: string, o: Options, low: boolean): Plan?
	local kind = KIND[name]
	if not kind or low and name == "embers" then
		return nil
	end
	return {
		kind = kind, n = if low then math.ceil(o.n * 0.4) else math.ceil(o.n), size = o.size, colors = o.colors, wide = o.wide or Vector3.new(0.4, 0.4, 0.4),
		life = o.life or kind.life, speed = o.speed or kind.speed, rise = o.rise or kind.rise, see = o.see or 1,
	}
end

-- ───────────── playing ─────────────
-- Each kind has a few small invisible boxes that take turns: one jumps to the place and throws all its particles at once.
type Host = { part: Part, emitter: ParticleEmitter, last: number }
local MOST = 9 -- for each kind
local hosts: { [string]: { Host } } = {}
local folder: Folder? = nil

local function curve(points: Curve, by: number, flip: boolean?): NumberSequence
	local keys = {}
	for _, p in points do
		local v = p[2] * by
		table.insert(keys, NumberSequenceKeypoint.new(p[1], if flip then 1 - math.clamp(v, 0, 1) else v))
	end
	return NumberSequence.new(keys)
end

local function newHost(kind: Kind): Host
	if not folder then
		local f = Instance.new("Folder")
		f.Name = "SoftEffects"
		f.Parent = Workspace
		folder = f
	end
	local part = Instance.new("Part")
	part.Name = "Puff"
	part.Anchored, part.CanCollide, part.CanTouch, part.CanQuery, part.CastShadow, part.Transparency = true, false, false, false, false, 1
	local e = Instance.new("ParticleEmitter")
	e.Enabled = false
	e.Texture = `{PICTURES}{kind.picture}.dds`
	e.Shape, e.ShapeStyle = Enum.ParticleEmitterShape.Box, Enum.ParticleEmitterShapeStyle.Volume
	e.EmissionDirection, e.SpreadAngle = Enum.NormalId.Top, Vector2.new(kind.spread, kind.spread)
	e.Rotation, e.RotSpeed = NumberRange.new(0, 360), NumberRange.new(-kind.turn, kind.turn)
	e.Drag = kind.drag
	e.LightEmission, e.LightInfluence = kind.glow, if kind.glow > 0 then 0 else 1
	e.Parent = part
	part.Parent = folder
	return { part = part, emitter = e, last = 0 }
end

function Soft.play(name: string, at: Vector3, plan: Plan)
	local list = hosts[name]
	if not list then
		list = {}
		hosts[name] = list
	end
	local host: Host? = nil
	for _, one in list do
		if not host or one.last < host.last then
			host = one
		end
	end
	local now = os.clock()
	if not host or #list < MOST and now - host.last < plan.life[2] then
		host = newHost(plan.kind)
		table.insert(list, host :: Host)
	end
	local one = host :: Host
	one.last = now
	local e = one.emitter
	one.part.Size, one.part.CFrame = plan.wide, CFrame.new(at)
	local keys = {}
	local last = #plan.colors
	for i, color in plan.colors do
		table.insert(keys, ColorSequenceKeypoint.new(if last > 1 then (i - 1) / (last - 1) else 0, color))
	end
	if last == 1 then
		table.insert(keys, ColorSequenceKeypoint.new(1, plan.colors[1]))
	end
	e.Color = ColorSequence.new(keys)
	e.Size = curve(plan.kind.size, plan.size)
	e.Transparency = curve(plan.kind.see, plan.see, true)
	e.Lifetime = NumberRange.new(plan.life[1], plan.life[2])
	e.Speed = NumberRange.new(plan.speed[1], plan.speed[2])
	e.Acceleration = Vector3.new(0, plan.rise, 0)
	e:Emit(plan.n)
end

return Soft
