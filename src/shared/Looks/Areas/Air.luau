--!strict
-- Small life in the air around this player: page scraps, seeds and ink motes. Nobody else sees them, and they stay near the
-- camera, so 20 players cost no more than one. An area says what drifts there:
--   { scraps = { count, colors, size, fall, drift, wind, neon }, seeds = { rate, colors, size, rise, wind, glow }, motes = ... }
local Workspace = game:GetService("Workspace")

local Air = {}

local BOX = Vector3.new(80, 40, 80) -- studs around the camera
local LIFE = 8 -- seconds one seed or mote lives, about
local MOST = 60 -- of one kind alive at once
local FEW = 14 -- the same on weak phones

type Scrap = { part: Part, at: Vector3, speed: number, spin: Vector3 }
local scraps: { Scrap } = {}
local plan: any = nil
local box: Part? = nil

local function clear()
	for _, s in scraps do
		s.part:Destroy()
	end
	table.clear(scraps)
	if box then
		box:Destroy()
		box = nil
	end
end

-- Makes one kind of seed or mote rise inside a part. Also used for the motes around ruins: src/world/init.luau
function Air.emitter(parent: Part, name: string, kind: any, weak: boolean)
	local e = Instance.new("ParticleEmitter")
	e.Name = name
	e.Shape, e.ShapeStyle = Enum.ParticleEmitterShape.Box, Enum.ParticleEmitterShapeStyle.Volume
	e.Rate = math.min(kind.rate, (if weak then FEW else MOST) / LIFE)
	e.Lifetime = NumberRange.new(LIFE * 0.75, LIFE * 1.25)
	e.Speed, e.SpreadAngle = NumberRange.new(0.3, 1.4), Vector2.new(180, 180)
	e.Acceleration, e.Drag = Vector3.new(kind.wind, kind.rise, kind.wind * 0.4), 0.3
	e.Rotation, e.RotSpeed = NumberRange.new(0, 360), NumberRange.new(-40, 40)
	e.Color = ColorSequence.new(Color3.fromHex(kind.colors[1]), Color3.fromHex(kind.colors[2]))
	-- fade in, fade out
	e.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.2, kind.size, kind.size * 0.4),
		NumberSequenceKeypoint.new(0.8, kind.size, kind.size * 0.4), NumberSequenceKeypoint.new(1, 0),
	})
	e.LightEmission, e.LightInfluence = kind.glow, 1 - kind.glow
	e.Parent = parent
end

function Air.set(new: any, weak: boolean)
	clear()
	plan = new
	if not plan then
		return
	end
	local b = Instance.new("Part")
	b.Name, b.Size, b.Transparency = "Air", BOX, 1
	b.Anchored, b.CanCollide, b.CanTouch, b.CanQuery, b.CastShadow = true, false, false, false, false
	for _, name in { "seeds", "motes" } do
		if plan[name] then
			Air.emitter(b, name, plan[name], weak)
		end
	end
	b.Parent = Workspace.CurrentCamera
	box = b
	local kind = plan.scraps
	if not kind then
		return
	end
	for i = 1, if weak then math.floor(kind.count / 4) else kind.count do
		local p = Instance.new("Part")
		p.Name = "Scrap"
		p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow = true, false, false, false, false
		p.Material = if kind.neon then Enum.Material.Neon else Enum.Material.SmoothPlastic
		p.Color = Color3.fromHex(kind.colors[(i - 1) % #kind.colors + 1])
		p.Size = Vector3.new(kind.size[1], kind.size[2], kind.size[3]) * (0.7 + math.random() * 0.6)
		p.Parent = Workspace.CurrentCamera
		table.insert(scraps, {
			part = p, at = Vector3.new(math.random(), math.random(), math.random()) * BOX, speed = 0.7 + math.random() * 0.6,
			spin = Vector3.new(math.random() * 3, math.random() * 3, math.random() * 3),
		})
	end
end

local parts: { BasePart }, places: { CFrame } = {}, {}

-- Keeps everything in a box around the eye.
function Air.step(now: number, eye: Vector3)
	if box then
		box.CFrame = CFrame.new(eye)
	end
	if #scraps == 0 then
		return
	end
	table.clear(parts)
	table.clear(places)
	local kind = plan.scraps
	for i, s in scraps do
		local x = s.at.X + math.sin(now * 0.7 + i) * kind.drift + now * kind.wind
		local y = s.at.Y - now * kind.fall * s.speed
		local at = Vector3.new(
			(x - eye.X) % BOX.X + eye.X - BOX.X / 2, (y - eye.Y) % BOX.Y + eye.Y - BOX.Y / 2, (s.at.Z - eye.Z) % BOX.Z + eye.Z - BOX.Z / 2
		)
		table.insert(parts, s.part)
		table.insert(places, CFrame.new(at) * CFrame.Angles(s.spin.X * now, s.spin.Y * now, s.spin.Z * now))
	end
	Workspace:BulkMoveTo(parts, places, Enum.BulkMoveMode.FireCFrameChanged)
end

return Air
