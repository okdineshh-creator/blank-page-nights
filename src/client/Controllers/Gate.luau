--!strict
-- Barriers the scenery does not draw itself: a tall sheet of paper across the way, with a wax seal in the colour of the area.
-- It cracks and bursts into scraps. Where the world has its own barrier (World.seal says so) nothing is drawn.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Content = require(Shared.Content)
local Theme = require(Shared.Theme)
local Try = require(Shared.Util.Try)
local Painter = require(script.Parent.Painter)
local Run = require(script.Parent.RunView)

local C = Theme.Color
local HIGH, THICK = 17, 1.6
local RISE, SCRAPS = 0.45, 1.1 -- seconds to stand up, seconds the scraps fly

type Wall = { at: CFrame, width: number, color: Color3, light: Color3, from: number, crack: number, hitAt: number, burst: number?, shut: boolean, body: Part }

local Gate = {}
local World: any = nil
local wall: Wall? = nil
local layer: Painter.Layer

local function solid(at: CFrame, width: number, open: boolean): Part
	local p = Instance.new("Part")
	p.Name, p.Anchored, p.Transparency, p.CanQuery, p.CanTouch, p.CastShadow = "Wall", true, 1, false, false, false
	p.CanCollide = not open -- in a race it bursts before the player gets there
	p.Size = Vector3.new(width, HIGH, THICK)
	p.CFrame = at * CFrame.new(0, HIGH / 2, 0)
	p.Parent = workspace
	return p
end

local function drop()
	if wall then
		wall.body:Destroy()
		wall = nil
	end
	layer:clear()
end

local function stand(e: any)
	local burst: boolean = e.open == true
	if burst then
		return
	end
	drop()
	local drawn = World and World.seal
	if drawn and drawn(e.x, e.z) then
		return
	end
	local at = CFrame.new(e.x, 0, e.z) * CFrame.Angles(0, math.rad(e.face), 0)
	local color = Content.element[Content.area[Run.area :: string].element]
	wall = {
		at = at, width = e.width, color = color.main, light = color.light, from = os.clock(), crack = 0, hitAt = 0, burst = nil,
		shut = e.shut ~= nil, body = solid(at, e.width, e.race ~= nil),
	}
end

-- The seal and the light behind it, then one line for every crack.
local function paint(d: any, w: Wall, now: number)
	local up = math.clamp((now - w.from) / RISE, 0, 1)
	local high = HIGH * (1 - (1 - up) ^ 3)
	local shake = math.max(0, 1 - (now - w.hitAt) / 0.2) * 0.35
	local at = w.at * CFrame.new(math.sin(now * 90) * shake, 0, 0)
	d:box(at * CFrame.new(0, high / 2, 0), Vector3.new(w.width, high, THICK), C.parchment, 0.96, "smooth")
	for side = -1, 1, 2 do
		d:box(at * CFrame.new(side * (w.width / 2 - 0.5), high / 2, 0), Vector3.new(1, high + 1, THICK + 0.5), C.ink, 1, "smooth")
	end
	d:box(at * CFrame.new(0, high - 0.6, 0), Vector3.new(w.width, 0.5, THICK + 0.3), C.gold, 1, "smooth")
	local seal = at * CFrame.new(0, high * 0.5, 0)
	local beat = 0.5 + 0.5 * math.sin(now * 2.4)
	for face = -1, 1, 2 do
		local front = seal * CFrame.new(0, 0, face * (THICK / 2 + 0.1)) * CFrame.Angles(math.rad(90), 0, 0)
		d:ring(front, 3.4 + beat * 0.25, 0.3, if w.shut then C.ink else w.light, 0.9)
		d:ring(front, 2.3, 0.9, if w.shut then C.night else w.color, 1)
	end
	for i = 1, w.crack do
		local turn = i * 2.4
		local line = seal * CFrame.Angles(0, 0, turn) * CFrame.new(w.width * 0.2, 0, -THICK / 2 - 0.12)
		d:box(line, Vector3.new(w.width * 0.42, 0.16, 0.1), w.light, 1, "neon")
	end
end

local function scraps(d: any, w: Wall, now: number, since: number)
	local x = since / SCRAPS
	for i = 1, 26 do
		local side = (i * 0.618) % 1 - 0.5
		local high = (i * 0.383) % 1
		local spin = CFrame.Angles(now * (3 + i % 4), i, now * (2 + i % 3))
		local out = w.at * CFrame.new(side * w.width * (1 + x * 0.5), high * HIGH + 6 * x - 22 * x * x, (if i % 2 == 0 then -1 else 1) * x * (6 + i % 7))
		if out.Position.Y > 0 then
			d:box(CFrame.new(out.Position) * spin, Vector3.new(1.6, 0.08, 1.1) * (1 - x * 0.6), if i % 5 == 0 then w.light else C.parchment, 1 - x, "smooth")
		end
	end
end

local function frame(_dt: number)
	local w = wall
	if not w then
		return
	end
	local now = os.clock()
	local since = if w.burst then now - w.burst else 0
	if since > SCRAPS then
		drop()
		return
	end
	layer:open()
	if w.burst then
		scraps(layer:draw(), w, now, since)
	else
		paint(layer:draw(), w, now)
	end
	layer:close()
end

local function hit(e: any)
	if wall then
		wall.crack, wall.hitAt = e.crack, if e.crack > 0 then os.clock() else 0
		if e.hp <= 0 then
			wall.burst = os.clock()
			wall.body.CanCollide = false
		end
	end
end

function Gate.start()
	World = Try.load(script.Parent, "World")
	layer = Painter.layer()
	Run.on("gate", stand)
	Run.on("barrier", hit)
	for _, event in { "enter", "leave" } do
		Run.on(event, drop)
	end
	Run.on("round", function()
		if wall and not wall.burst then
			drop()
		end
	end)
	Painter.each(6, frame)
end

return Gate
