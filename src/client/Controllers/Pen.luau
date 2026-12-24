--!strict
-- Drawing for The Pen. Where the finger or the mouse goes, wet ink stays on the ground until the line is handed over.
-- The buttons for it are in UI/Screens/Chapters, what a line does is in Rules/Chapters.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Rules = require(Shared.Rules.Chapters)
local Theme = require(Shared.Theme)
local Painter = require(script.Parent.Painter)
local Run: any = require(script.Parent.RunView)

local Pen = {}

local INK, PALE, GOLD = Color3.fromHex("14121A"), Theme.Color.goldPale, Theme.Color.gold
local GAP = 1.2 -- studs between two corners while drawing
local SHORT = 6 -- a line this short is only a tap
local STAY = 0.35 -- seconds the drawing stays after the finger is gone, until the real pen comes down
local UP = Vector3.new(0, 1, 0)

local line: { Rules.Spot } = {} -- seen from the middle of the arena
local long, drawing, fade = 0, false, 0
local layer: Painter.Layer, brush: any
local open = false

-- The place on the ground under a point of the screen, never far outside the arena.
local function under(x: number, y: number): Rules.Spot?
	local camera, middle = Workspace.CurrentCamera, Run.centre
	if not camera or not middle then
		return nil
	end
	local ray = camera:ScreenPointToRay(x, y)
	if ray.Direction.Y > -0.03 then
		return nil
	end
	local spot = ray.Origin + ray.Direction * ((middle.Y - ray.Origin.Y) / ray.Direction.Y)
	local out = Vector3.new(spot.X - middle.X, 0, spot.Z - middle.Z)
	local most = Run.radius + 8
	if out.Magnitude > most then
		out = out.Unit * most
	end
	return { out.X, out.Z }
end

local function gapOf(a: Rules.Spot, b: Rules.Spot): number
	return math.sqrt((a[1] - b[1]) ^ 2 + (a[2] - b[2]) ^ 2)
end

local function closed(): boolean
	return #line >= 5 and long > Rules.pen.near * 2 and gapOf(line[1], line[#line]) <= Rules.pen.near
end

function Pen.to(x: number, y: number)
	local spot, last = under(x, y), line[#line]
	if not drawing or not spot then
		return
	end
	local gap = if last then gapOf(last, spot) else 0
	if last and (gap < GAP or long >= Rules.pen.long) then
		return
	end
	long += gap
	table.insert(line, spot)
end

function Pen.down(x: number, y: number)
	line, long, drawing, fade = {}, 0, true, STAY
	Pen.to(x, y)
end

-- The line as the server wants it. "" = too short, the pen may find its own way. nil = nobody was drawing.
function Pen.up(): string?
	if not drawing then
		return nil
	end
	drawing = false
	return if long >= SHORT then Rules.pack(Rules.even(line)) else ""
end

-- How much ink is left, 1 to 0.
function Pen.ink(): number
	return if drawing then math.clamp(1 - long / Rules.pen.long, 0, 1) else 1
end

-- A flat piece of the line on the ground.
local function piece(a: Vector3, b: Vector3, width: number, lift: number, color: Color3, alpha: number, mat: string?)
	local gap = (b - a).Magnitude
	if gap > 0.05 then
		brush:box(CFrame.lookAt((a + b) / 2, b) + UP * lift, Vector3.new(width, 0.08, gap + width * 0.7), color, alpha, mat)
	end
end

local function paint()
	local middle: Vector3 = Run.centre
	local function ground(spot: Rules.Spot): Vector3
		return middle + Vector3.new(spot[1], 0, spot[2])
	end
	local alpha = if drawing then 1 else fade / STAY
	local seal = closed()
	local light = if seal then GOLD else PALE
	for i = 2, #line do
		local a, b = ground(line[i - 1]), ground(line[i])
		piece(a, b, 1.9, 0.1, INK, alpha, "smooth")
		piece(a, b, 0.35, 0.2, light, alpha)
	end
	local tip = line[#line]
	if tip then
		brush:ring(CFrame.new(ground(tip) + UP * 0.3), 2.2, 0.35, light, alpha)
	end
	if seal then -- both ends meet: this will become a seal
		brush:ring(CFrame.new(ground(line[1]) + UP * 0.3), Rules.pen.near * 0.4, 0.4, GOLD, alpha)
	end
end

function Pen.start()
	layer = Painter.layer()
	brush = layer:draw()
	Painter.each(0, function(dt: number)
		if not drawing then
			fade = math.max(0, fade - dt)
		end
		local busy = #line > 0 and Run.centre ~= nil and (drawing or fade > 0)
		if busy or open then
			layer:open()
			if busy then
				paint()
			end
			layer:close()
			open = busy
		end
	end)
end

return Pen
