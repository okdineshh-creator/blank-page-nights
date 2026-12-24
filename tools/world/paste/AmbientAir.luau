--!nocheck
-- AmbientAir: page scraps, seeds and glowing motes drifting around the player. It is one file and needs nothing else.
--   Put it in a LocalScript in StarterPlayer > StarterPlayerScripts.
--   Give any part the tag "Motes" and motes rise inside it (ruins, shrines, libraries).
--   Give any PointLight the tag "Lantern" and it flickers softly.
-- Everything stays near the camera and is only drawn for this player, so a full server costs no more than one player.
-- Blank Page Nights has this built in already, so do not add it there.
local SCRAPS = { count = 18, colors = { "FFF6E2", "F6E6C8", "FFE08A" }, size = Vector3.new(0.5, 0.04, 0.36), fall = 1.4, drift = 2.5, wind = 1.6 }
local SEEDS = { rate = 6, colors = { "FFFFFF", "FFF3C8" }, size = 0.16, rise = 0.05, wind = 0.9, glow = 0.2 }
local MOTES = { rate = 3, colors = { "FFE9A0", "FFC861" }, size = 0.22, rise = 0.25, wind = 0.2, glow = 0.9 }
local BOX = Vector3.new(80, 40, 80) -- studs around the camera
local LIFE = 8 -- seconds a seed or mote lives, about
local MOST, FEW = 60, 14 -- seeds, or motes, alive at once: normal, and on slow devices
local NEAR = 120 -- studs. Tagged motes and lanterns further away rest
local SLOW = 32 -- below this many frames a second for 15 seconds, everything drops to a quarter

local CollectionService = game:GetService("CollectionService")
local RunService = game:GetService("RunService")
local camera = workspace.CurrentCamera

local function emitter(parent, kind)
	local e = Instance.new("ParticleEmitter")
	e.Shape, e.ShapeStyle = Enum.ParticleEmitterShape.Box, Enum.ParticleEmitterShapeStyle.Volume
	e.Rate, e.Lifetime = math.min(kind.rate, MOST / LIFE), NumberRange.new(LIFE * 0.75, LIFE * 1.25)
	e.Speed, e.SpreadAngle = NumberRange.new(0.3, 1.4), Vector2.new(180, 180)
	e.Acceleration, e.Drag = Vector3.new(kind.wind, kind.rise, kind.wind * 0.4), 0.3
	e.Rotation, e.RotSpeed = NumberRange.new(0, 360), NumberRange.new(-40, 40)
	e.Color = ColorSequence.new(Color3.fromHex(kind.colors[1]), Color3.fromHex(kind.colors[2]))
	e.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.2, kind.size, kind.size * 0.4),
		NumberSequenceKeypoint.new(0.8, kind.size, kind.size * 0.4), NumberSequenceKeypoint.new(1, 0),
	})
	e.LightEmission, e.LightInfluence = kind.glow, 1 - kind.glow
	e.Parent = parent
	return e
end

local function part(name, size)
	local p = Instance.new("Part")
	p.Name, p.Size = name, size
	p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow = true, false, false, false, false
	p.Parent = camera
	return p
end

local box = part("Air", BOX)
box.Transparency = 1
local floating = { emitter(box, SEEDS), emitter(box, MOTES) }
local scraps = {}
for i = 1, SCRAPS.count do
	local p = part("Scrap", SCRAPS.size * (0.7 + math.random() * 0.6))
	p.Material, p.Color = Enum.Material.SmoothPlastic, Color3.fromHex(SCRAPS.colors[(i - 1) % #SCRAPS.colors + 1])
	scraps[i] = {
		part = p, at = Vector3.new(math.random(), math.random(), math.random()) * BOX, speed = 0.7 + math.random() * 0.6,
		spin = Vector3.new(math.random(), math.random(), math.random()) * 3,
	}
end

local tagged, lanterns = {}, {}
local function onTag(tag, add, remove)
	CollectionService:GetInstanceAddedSignal(tag):Connect(add)
	CollectionService:GetInstanceRemovedSignal(tag):Connect(remove)
	for _, d in CollectionService:GetTagged(tag) do
		add(d)
	end
end
onTag("Motes", function(d)
	tagged[d] = emitter(d, MOTES)
end, function(d)
	if tagged[d] then
		tagged[d]:Destroy()
		tagged[d] = nil
	end
end)
onTag("Lantern", function(d)
	lanterns[d] = d.Brightness
end, function(d)
	lanterns[d] = nil
end)

local parts, places = {}, {}
local function drift(t, eye)
	table.clear(parts)
	table.clear(places)
	for i, s in scraps do
		local x = s.at.X + math.sin(t * 0.7 + i) * SCRAPS.drift + t * SCRAPS.wind
		local y = s.at.Y - t * SCRAPS.fall * s.speed
		local at = Vector3.new(
			(x - eye.X) % BOX.X + eye.X - BOX.X / 2, (y - eye.Y) % BOX.Y + eye.Y - BOX.Y / 2, (s.at.Z - eye.Z) % BOX.Z + eye.Z - BOX.Z / 2
		)
		table.insert(parts, s.part)
		table.insert(places, CFrame.new(at) * CFrame.Angles(s.spin.X * t, s.spin.Y * t, s.spin.Z * t))
	end
	workspace:BulkMoveTo(parts, places, Enum.BulkMoveMode.FireCFrameChanged)
end

-- a slow device keeps a quarter of everything, for good
local function lighten()
	for _, e in floating do
		e.Rate = math.min(e.Rate, FEW / LIFE)
	end
	for i = #scraps, math.ceil(SCRAPS.count / 4) + 1, -1 do
		scraps[i].part:Destroy()
		scraps[i] = nil
	end
end

local tick, frames, slow, since, light = 0, 0, 0, os.clock(), false
RunService.Heartbeat:Connect(function(dt)
	local t = os.clock()
	frames += 1
	tick += dt
	if tick >= 1 / 30 then
		tick = 0
		local eye = camera.CFrame.Position
		box.CFrame = CFrame.new(eye)
		drift(t, eye)
		local i = 0
		for lamp, rest in lanterns do
			i += 1
			lamp.Brightness = rest * (0.92 + 0.1 * math.sin(t * 5 + i * 1.7) * math.sin(t * 3.1 + i))
		end
	end
	if t - since > 5 then
		slow = if frames / (t - since) < SLOW then slow + 1 else 0
		frames, since = 0, t
		if slow >= 3 and not light then
			light = true
			lighten()
		end
		for d, e in tagged do
			e.Enabled = not light and (d.Position - camera.CFrame.Position).Magnitude < NEAR
		end
	end
end)
