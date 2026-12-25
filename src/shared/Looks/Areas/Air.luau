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
local CLEAR = 7 -- studs around the eye that scraps fly around. Right in front of it one looks like a big floating square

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

-- soft puffs from a chimney
function Air.smoke(parent: Part, size: number)
	local e = Instance.new("ParticleEmitter")
	e.Name = "smoke"
	e.Texture = "rbxasset://textures/particles/smoke_main.dds"
	e.Rate, e.Lifetime, e.Speed = 1.1, NumberRange.new(4, 6), NumberRange.new(2.4, 3.2)
	e.SpreadAngle, e.Acceleration = Vector2.new(7, 7), Vector3.new(0.9, 0.1, 0.2)
	e.Rotation, e.RotSpeed = NumberRange.new(0, 360), NumberRange.new(-16, 16)
	e.Color = ColorSequence.new(Color3.fromHex("FFFDF6"), Color3.fromHex("DAD6EA"))
	e.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, size * 0.4), NumberSequenceKeypoint.new(1, size * 1.5) })
	e.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.15, 0.45), NumberSequenceKeypoint.new(1, 1) })
	e.LightEmission, e.LightInfluence = 0, 1
	e.Parent = parent
end

-- Slow banks of mist along the ground, the size of the part they are in. Roblox has no fog that light shines through, so a
-- few very big, very faint puffs stand in for it. color = hex, white when left out
function Air.mist(parent: Part, rate: number, color: string?)
	local e = Instance.new("ParticleEmitter")
	e.Name = "mist"
	e.Texture = "rbxasset://textures/particles/smoke_main.dds"
	e.Shape, e.ShapeStyle = Enum.ParticleEmitterShape.Box, Enum.ParticleEmitterShapeStyle.Volume
	e.Rate, e.Lifetime, e.Speed = rate, NumberRange.new(11, 16), NumberRange.new(0.1, 0.5)
	e.SpreadAngle, e.Acceleration, e.Drag = Vector2.new(180, 20), Vector3.new(0.35, 0, 0.12), 0.2
	e.Rotation, e.RotSpeed = NumberRange.new(0, 360), NumberRange.new(-5, 5)
	e.Color = ColorSequence.new(Color3.fromHex(color or "E8EDF6"))
	e.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 14, 3), NumberSequenceKeypoint.new(1, 26, 5) })
	e.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.3, 0.9), NumberSequenceKeypoint.new(0.7, 0.9), NumberSequenceKeypoint.new(1, 1) })
	e.LightEmission, e.LightInfluence, e.ZOffset = 0.1, 0.9, 1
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

-- ───────────── bits of page that fly up behind a running player ─────────────
local HIDE = CFrame.new(0, -400, 0)
type Kick = { part: Part, born: number, from: Vector3, push: Vector3 }
local kicks: { Kick } = {}
local lastKick, nextKick = 0, 1

function Air.kick(at: Vector3, away: Vector3, now: number)
	if not box or now - lastKick < 0.13 then
		return
	end
	lastKick = now
	if #kicks < 12 then
		local p = Instance.new("Part")
		p.Name = "Kick"
		p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow = true, false, false, false, false
		p.Material, p.Size = Enum.Material.SmoothPlastic, Vector3.new(0.42, 0.04, 0.55)
		p.Parent = Workspace.CurrentCamera
		table.insert(kicks, { part = p, born = -9, from = at, push = away })
	end
	local k = kicks[nextKick % #kicks + 1]
	nextKick += 1
	local colors = plan.scraps and plan.scraps.colors or { "FFF3D6" }
	k.part.Color = Color3.fromHex(colors[math.random(#colors)])
	k.born, k.from = now, at + Vector3.new(math.random() - 0.5, 0.2, math.random() - 0.5)
	k.push = away * (1.5 + math.random() * 2) + Vector3.new(math.random() * 4 - 2, 5 + math.random() * 4, math.random() * 4 - 2)
end

local function fly(now: number)
	for i, k in kicks do
		local x = now - k.born
		if x < 2 then
			-- up at once, then rocking down like a sheet of paper
			local up = k.push.Y * x * math.exp(-x * 1.6)
			local at = k.from + Vector3.new(k.push.X, 0, k.push.Z) * (1 - math.exp(-x * 1.4)) + Vector3.new(0.5 * math.sin(x * 6 + i), up, 0)
			table.insert(parts, k.part)
			table.insert(places, CFrame.new(at) * CFrame.Angles(0.9 * math.sin(x * 6 + i), i + x * 2, 0.8 * math.cos(x * 5)))
		elseif x < 3 then
			table.insert(parts, k.part)
			table.insert(places, HIDE)
		end
	end
end

-- how fast the seeds and motes fly, 1 = as always
function Air.drift(rate: number)
	local around = box
	for _, d in if around then around:GetChildren() else {} do
		if d:IsA("ParticleEmitter") then
			d.TimeScale = rate
		end
	end
end

-- Keeps everything in a box around the eye.
function Air.step(now: number, eye: Vector3)
	if box then
		box.CFrame = CFrame.new(eye)
	end
	table.clear(parts)
	table.clear(places)
	fly(now)
	local kind = plan and plan.scraps
	for i, s in scraps do
		local x = s.at.X + math.sin(now * 0.7 + i) * kind.drift + now * kind.wind
		local y = s.at.Y - now * kind.fall * s.speed
		local at = Vector3.new(
			(x - eye.X) % BOX.X + eye.X - BOX.X / 2, (y - eye.Y) % BOX.Y + eye.Y - BOX.Y / 2, (s.at.Z - eye.Z) % BOX.Z + eye.Z - BOX.Z / 2
		)
		local off = at - eye
		if off.Magnitude < CLEAR and off.Magnitude > 0.01 then
			at = eye + off.Unit * CLEAR
		end
		table.insert(parts, s.part)
		table.insert(places, CFrame.new(at) * CFrame.Angles(s.spin.X * now, s.spin.Y * now, s.spin.Z * now))
	end
	if #parts > 0 then
		Workspace:BulkMoveTo(parts, places, Enum.BulkMoveMode.FireCFrameChanged)
	end
end

return Air
