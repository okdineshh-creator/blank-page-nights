--!strict
-- Ground that keeps burning after a great ultimate: a charred patch, glowing cracks, tongues of flame, smoke and embers.
-- A beast with no aftermath of its own gets this one, in its own colours.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Ease = require(Shared.Kit.Ease)
local Theme = require(Shared.Theme)
local Types = require(Shared.Types)
local Painter = require(script.Parent.Painter)

local Blaze = {}

type Fire = {
	at: Vector3, radius: number, from: number, time: number, color: Types.Element, rim: Color3, seed: number,
	cracks: { { Vector3 } }, layer: Painter.Layer,
}

local INK, SMOKE = Theme.Color.ink, Color3.fromRGB(58, 48, 60)
local GROUND, CRACK = 0.16, 0.24 -- heights above the floor
local fires: { Fire } = {}
local watching = false

-- three bends from the middle to near the edge
local function crack(at: Vector3, radius: number, turn: number, seed: number): { Vector3 }
	local points = {}
	for step = 0, 3 do
		local far = radius * (0.06 + 0.29 * step)
		local a = turn + (Ease.rand(seed + step * 3.3) - 0.5) * (if step == 0 then 0 else 0.5)
		points[step + 1] = at + Vector3.new(math.cos(a) * far, CRACK, math.sin(a) * far)
	end
	return points
end

-- Each tongue shoots up, thins out, lets go of the ground and comes back somewhere else.
local function tongues(d: any, f: Fire, t: number, wide: number, alpha: number)
	for i = 1, if d.low then 8 else 18 do
		local period = 0.62 + 0.5 * Ease.rand(f.seed + i * 1.3)
		local beat = t / period + Ease.rand(f.seed + i * 2.9)
		local x, s = beat % 1, f.seed + i * 5.1 + math.floor(beat) * 0.77
		local turn, far = Ease.rand(s) * 2 * math.pi, wide * 0.93 * math.sqrt(Ease.rand(s + 0.4))
		local size = (0.7 + 0.8 * Ease.rand(s + 0.8)) * (1.25 - 0.55 * far / math.max(wide, 0.1))
		local grown, gone = Ease.outCubic(math.min(1, x / 0.35)), Ease.inQuad(math.clamp((x - 0.45) / 0.55, 0, 1))
		local foot = f.at + Vector3.new(math.cos(turn) * far, gone * 2.4 * size, math.sin(turn) * far)
		local lean = CFrame.new(foot) * CFrame.Angles(math.sin(t * 6 + i) * 0.2, 0, math.cos(t * 5 + i * 2) * 0.2)
		local thick, tall, a = 1.15 * size * (1 - 0.75 * gone), 4.6 * size * grown * (1 - 0.35 * gone) * alpha, alpha * (1 - gone)
		d:cone(lean, thick, tall, f.color.main, 0.82 * a)
		d:cone(lean, thick * 0.55, tall * 0.62, f.color.light, 0.95 * a)
	end
end

local function smoke(d: any, f: Fire, t: number, wide: number, alpha: number)
	for i = 1, if d.low then 2 else 6 do
		local x = (t / 2.6 + i * 0.31) % 1
		local turn = i * 2.4 + f.seed
		local far = wide * 0.7 * Ease.rand(f.seed + i)
		d:ball(f.at + Vector3.new(math.cos(turn) * far, 2.5 + x * 9, math.sin(turn) * far), 1.4 + 2.6 * x, SMOKE, 0.3 * Ease.bump(x) * alpha)
	end
end

local function draw(f: Fire, t: number)
	local d: any = f.layer:draw()
	local alpha = math.clamp((f.time - t) / 0.8, 0, 1)
	local wide = f.radius * Ease.outCubic(math.clamp(t / 0.45, 0, 1))
	local breath = 0.5 + 0.5 * math.sin(t * 6)
	d:disc(CFrame.new(f.at + Vector3.new(0, GROUND, 0)), wide, INK, 0.62 * alpha)
	d:disc(CFrame.new(f.at + Vector3.new(0, GROUND + 0.04, 0)), wide * 0.72, f.color.deep, (0.3 + 0.12 * breath) * alpha)
	d:ring(CFrame.new(f.at + Vector3.new(0, GROUND + 0.06, 0)), wide, 0.7, f.rim, (0.7 + 0.25 * breath) * alpha)
	for i, points in f.cracks do
		local lit = (0.65 + 0.35 * math.sin(t * 5 + i * 1.9)) * alpha
		for step = 1, #points - 1 do
			local open = math.clamp(t / 0.5 * 3 - step + 1, 0, 1)
			d:beam(points[step], points[step]:Lerp(points[step + 1], open), 0.62 - step * 0.13, f.color.main:Lerp(f.color.light, lit * 0.7), lit, "neon")
		end
	end
	tongues(d, f, t, wide, alpha)
	smoke(d, f, t, wide, alpha)
	d:motes(CFrame.new(f.at), t, { n = 16, radius = wide * 0.8, height = 9, color = f.color.light, size = 0.34, period = 1.7, alpha = alpha, mat = "neon" })
	d:light(f.at + Vector3.new(0, 3, 0), f.color.main, f.radius * 1.5, (1 + 0.3 * breath) * alpha)
end

local function step()
	local now = os.clock()
	for i = #fires, 1, -1 do
		local f = fires[i]
		local t = now - f.from
		f.layer:open()
		if t < f.time then
			draw(f, t)
		else
			table.remove(fires, i)
		end
		f.layer:close()
	end
end

-- foe = it burns for an enemy, so its edge is drawn in the colour of danger. Returns a function that puts it out.
function Blaze.start(at: Vector3, radius: number, time: number, color: Types.Element, foe: boolean): () -> ()
	if not watching then
		watching = true
		Painter.each(20, step)
	end
	local seed = math.abs(at.X * 0.7 + at.Z * 1.3) % 50
	local cracks = {}
	local count = if Painter.low then 4 else 7
	for i = 1, count do
		cracks[i] = crack(at, radius, i / count * 2 * math.pi + seed, seed + i * 7.1)
	end
	local f: Fire = {
		at = at, radius = radius, from = os.clock(), time = time, color = color, rim = if foe then Theme.Color.danger else color.main, seed = seed,
		cracks = cracks, layer = Painter.layer(),
	}
	table.insert(fires, f)
	return function()
		f.time = math.min(f.time, os.clock() - f.from + 0.5)
	end
end

return Blaze
