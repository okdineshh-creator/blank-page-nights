--!strict
-- A beast follows the player home: the short moment after the boss has fallen. Light in the colour of its tier breaks out of
-- the ground beside the player, the beast climbs out of it as a pale drawing, takes on its colours, calls, runs along for a
-- moment and flies into the grimoire. Nobody has to turn round or to wait for it: the way to the next wall goes on. The
-- server has long decided and saved it, this only shows it. The words on the screen belong to UI/Screens/Moment.
local Players = game:GetService("Players")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Content = require(Shared.Content)
local Draw = require(Shared.Kit.Draw)
local Ease = require(Shared.Kit.Ease)
local Painter = require(script.Parent.Painter)
local Rigs = require(script.Parent.Rigs)
local Run = require(script.Parent.RunView)
local Sound = require(script.Parent.Sound)

-- from = where the light stands, at = where the beast is now, turn = which way it looks
type Comer = { id: string, tier: any, from: Vector3, at: Vector3, turn: Vector3, born: number, rig: Rigs.Rig?, called: boolean, runs: boolean, high: number }

local Follow = {}

local WAIT = 0.9 -- seconds for the boss to fall first
local RISE, CALL, GO, FLY = 0.7, 0.9, 2.9, 0.5 -- from the first light: it stands, it calls, it leaves, and so long it flies
local SPEED, FAR = 34, 70 -- studs a second it runs, and from so far away (a new level) it is simply there again
local RACE = 140 -- and in a speed run, where the player dashes from fight to fight
local PILLAR: { [string]: { high: number, wide: number, sound: string } } = {
	common = { high = 9, wide = 0.9, sound = "burst.E" },
	uncommon = { high = 14, wide = 1.2, sound = "burst.C" },
	rare = { high = 24, wide = 1.7, sound = "burst.A" },
	legendary = { high = 44, wide = 2.6, sound = "burst.S" },
}

local me = Players.LocalPlayer
local comers: { Comer } = {}
local layer: Painter.Layer
local now = 0

local function book(): Vector3?
	local root = me.Character and me.Character:FindFirstChild("HumanoidRootPart")
	return if root and root:IsA("BasePart") then root.CFrame.Position + Vector3.new(0, 1.4, 0) else nil
end

local function flat(v: Vector3): Vector3
	return Vector3.new(v.X, 0, v.Z)
end

-- The place beside the player, on the way they are going, so that a beast of this height is in the picture.
local function beside(way: Vector3, high: number): Vector3?
	local here = book()
	if not here or flat(way).Magnitude < 0.01 then
		return nil
	end
	local on = flat(way).Unit
	return flat(here) + on * (3 + high * 0.5) + Vector3.new(-on.Z, 0, on.X) * (5 + high * 0.6)
end

local function leave(c: Comer)
	if c.rig then
		c.rig:Destroy()
		c.rig = nil
	end
end

local function come(e: any)
	local at = Vector3.new(e.x, 0, e.z)
	table.insert(comers, { id = e.id, tier = Content.tier[e.tier], from = at, at = at, turn = Vector3.zAxis, born = now + WAIT, called = false, runs = false, high = 4 })
end

-- The first light. The camera is just turning from the boss to the next wall, so the wall says where to stand.
local function arrive(c: Comer, camera: CFrame)
	local ok, made = pcall(Rigs.spawn, "Beasts", c.id, { at = CFrame.new(0, -500, 0), detail = if Painter.low then 1 else 2, colour = 0.05, clip = "idle" } :: Rigs.Options)
	c.rig = if ok then made else nil
	c.high = if c.rig then c.rig.height or 4 else 4
	local here, front = book(), Run.front()
	local way = if here and front and flat(front - here).Magnitude > 4 then front - here else camera.LookVector
	c.from = beside(way, c.high) or c.from
	c.at = c.from
	c.turn = if here and flat(here - c.at).Magnitude > 0.05 then flat(here - c.at) else c.turn
	Sound.play(PILLAR[c.tier.id].sound, { at = c.at })
end

-- It stays beside the player, wherever they run.
local function run(c: Comer, dt: number, camera: CFrame)
	local to = beside(camera.LookVector, c.high) or c.at
	local gap = to - c.at
	if gap.Magnitude > FAR then
		c.at, c.from = to, to
		return
	end
	local step = math.min(gap.Magnitude, (if Run.race then RACE else SPEED) * dt, gap.Magnitude * (if Run.race then 12 else 6) * dt)
	local runs = gap.Magnitude > (if c.runs then 1.5 else 4)
	if runs then
		c.at += gap.Unit * step
		local turn = c.turn.Unit:Lerp(gap.Unit, math.min(1, 9 * dt))
		c.turn = if turn.Magnitude > 0.05 then turn else gap.Unit
	end
	if runs ~= c.runs and c.rig then
		c.runs = runs
		c.rig:play(if runs and c.rig:has("walk") then "walk" else "idle")
	end
end

-- The body: out of the ground, pale at first, then in all its colours.
local function body(c: Comer, t: number)
	local rig = c.rig
	if not rig then
		return
	elseif t >= GO then
		leave(c)
		return
	end
	local up = Ease.outCubic(math.min(1, t / RISE))
	rig:move(CFrame.lookAt(c.at, c.at + c.turn) + Vector3.new(0, (up - 1) * (c.high + 1), 0))
	rig:colour(math.clamp((t - 0.3) / 0.8, 0, 1))
	if t >= CALL and not c.called then
		c.called = true
		for _, clip in { "cheer", "special" } do
			if rig:has(clip) then
				rig:play(clip)
				break
			end
		end
	end
end

local function light(d: Draw.Draw, c: Comer, t: number)
	local tier, plan = c.tier, PILLAR[c.tier.id]
	local ground, feet = c.from + Vector3.new(0, 0.12, 0), c.at + Vector3.new(0, 0.12, 0)
	local on = math.min(1, t / 0.18) * math.clamp((GO + 0.25 - t) / 0.7, 0, 1)
	local high = plan.high * Ease.outCubic(math.min(1, t / 0.35))
	for i, wide in { 1, 0.45 } do -- the glow, and the bright middle
		d:path({ ground, ground + Vector3.new(0, high, 0) }, plan.wide * 2 * wide, plan.wide * wide, if i == 1 then tier.color else tier.light, 0.5 * on * i, 0)
	end
	for i = 0, 2 do -- rings run over the ground
		local x = (t - i * 0.22) / 0.9
		if x > 0 and x < 1 then
			d:ring(ground, 1.5 + Ease.outCubic(x) * (4 + plan.wide * 4), 0.4 * (1 - x), if i == 1 then tier.light else tier.color, 1 - x)
		end
	end
	d:sparks(ground, t, { n = if d.low then 8 else 14 + math.floor(plan.wide * 8), seed = c.born, color = tier.light, color2 = tier.color, speed = 9 + plan.wide * 4, up = Vector3.new(0, 1, 0), spread = 0.9, life = 1.1, size = 0.34, gravity = 9 })
	if on > 0 then
		d:ring(feet, 1.6 + c.high * 0.35, 0.22, tier.light, 0.8 * on)
		d:motes(feet, t, { n = if d.low then 6 else 16, radius = 2 + plan.wide, height = 7, color = tier.light, size = 0.26, period = 1.6, alpha = on })
	end
end

-- And into the grimoire, as a streak of its colour.
local function fly(d: Draw.Draw, c: Comer, t: number)
	local to = book()
	local x = (t - GO) / FLY
	if not to or x <= 0 or x >= 1.4 then
		return
	end
	local from = c.at + Vector3.new(0, c.high * 0.6, 0)
	if x < 1 then
		local points = {}
		for i = 0, 5 do
			local e = Ease.inQuad(math.max(0, x - (5 - i) * 0.05))
			table.insert(points, from:Lerp(to, e) + Vector3.new(0, 4 * e * (1 - e) * 5, 0))
		end
		d:path(points, 0.1, 1.1, c.tier.light, 0, 0.9)
		d:ball(points[#points], 1.1, c.tier.color, 0.9)
	else
		local y = (x - 1) / 0.4
		d:ring(CFrame.new(to) * CFrame.Angles(math.rad(90), 0, 0), 0.6 + y * 2.6, 0.3 * (1 - y), c.tier.light, 1 - y)
	end
end

local function frame(dt: number, camera: CFrame)
	now += dt
	if #comers == 0 then
		layer:clear()
		return
	end
	layer:open()
	local d = layer:draw()
	for i = #comers, 1, -1 do
		local c = comers[i]
		local before, t = now - dt - c.born, now - c.born
		if t > GO + FLY * 1.4 then
			leave(c)
			table.remove(comers, i)
		elseif t >= 0 then
			if before < 0 then
				arrive(c, camera)
			elseif t < GO and (t > CALL or Run.race) then
				run(c, dt, camera)
			end
			body(c, t)
			light(d, c, t)
			fly(d, c, t)
		end
	end
	layer:close()
end

function Follow.start()
	layer = Painter.layer()
	Run.on("follow", come)
	Painter.each(4, frame)
end

return Follow
