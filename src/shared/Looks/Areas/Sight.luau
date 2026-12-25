--!strict
-- Houses step aside for the camera: one that stands between it and the player vanishes until the view is free again. Only in
-- the square, where people walk close to huts, shops and walls. Which parts make a house: attribute House, src/world/init.luau.
type Piece = { inv: CFrame, half: Vector3, at: Vector3, reach: number }
type House = { parts: { [BasePart]: Piece | boolean }, at: Vector3, reach: number, step: number, blocked: number }

local Sight = {}

local LOW = 1.4 -- studs: paving and doorsteps stay
local FAR = 60 -- a camera farther away than this belongs to a show
local SIDE, UP = { 0, -6, 6 }, { -1, 3, 8 } -- nine lines run from the camera to here: studs beside and above the player
local MANY, SOME = 3, 2 -- a house goes when it blocks so many lines, or some of them right in front of the camera
local CLOSE = 12 -- studs from the camera
local STEPS = { 0, 0.6, 1 } -- how invisible a house is, step by step
local WAIT, BACK = 0.08, 0.5 -- seconds between two looks, and how long the view must be free before a house comes back

local houses: { [number]: House } = {}
local houseOf: { [Instance]: House } = {}
local again = 0 -- when to look next

-- how invisible a part is while its house stands there. World knows what this phone leaves out
Sight.rest = function(_: BasePart): number
	return 0
end

-- How invisible a part is right now because its house has stepped aside.
function Sight.how(part: Instance): number
	local house = houseOf[part]
	return if house then STEPS[house.step] else 0
end

-- the words of a sign do not fade with the board they stand on
local function veil(part: BasePart, step: number)
	part.LocalTransparencyModifier = math.max(STEPS[step], Sight.rest(part))
	local words = part:FindFirstChildOfClass("SurfaceGui")
	if words then
		words.Enabled = step < #STEPS
	end
end

function Sight.add(part: BasePart)
	local group = part.Parent
	local key = group and group:GetAttribute("House")
	if not group or type(key) ~= "number" then
		return
	end
	local cf, half = part.CFrame, part.Size / 2
	local at, reach = cf.Position, half.Magnitude
	if at.Y + math.abs(cf.RightVector.Y) * half.X + math.abs(cf.UpVector.Y) * half.Y + math.abs(cf.LookVector.Y) * half.Z < LOW then
		return
	end
	local house: House = houses[key] or { parts = {}, at = at, reach = 0, step = 1, blocked = -BACK }
	houses[key], houseOf[part] = house, house
	-- a flag or a hanging lamp goes with its house, but does not count as a wall
	local wall = part.Transparency < 0.5 and not group:GetAttribute("Kind")
	house.parts[part] = if wall then { inv = cf:Inverse(), half = half, at = at, reach = reach } else false
	house.reach = math.max(house.reach, (at - house.at).Magnitude + reach)
	if house.step > 1 then
		veil(part, house.step)
	end
end

function Sight.drop(part: Instance)
	local house = houseOf[part]
	if house then
		if house.step > 1 then
			veil(part :: BasePart, 1) -- a phone that loads it again may get it back the way it was
		end
		houseOf[part] = nil
		house.parts[part :: BasePart] = nil
	end
end

-- how far a point is from the line between two others
local function off(at: Vector3, from: Vector3, to: Vector3): number
	local way = to - from
	return (from + way * math.clamp((at - from):Dot(way) / way:Dot(way), 0, 1) - at).Magnitude
end

-- what is left of a line, from low to high (0 to 1), between two sides of a box
local function slab(low: number, high: number, from: number, way: number, half: number): (number, number)
	if math.abs(way) < 1e-6 then
		return low, if math.abs(from) > half then -1 else high
	end
	local one, two = (-half - from) / way, (half - from) / way
	return math.max(low, math.min(one, two)), math.min(high, math.max(one, two))
end

local function crosses(piece: Piece, from: Vector3, to: Vector3): boolean
	if off(piece.at, from, to) > piece.reach then
		return false
	end
	local a = piece.inv * from
	local way, half = piece.inv * to - a, piece.half
	local low, high = slab(0, 1, a.X, way.X, half.X)
	low, high = slab(low, high, a.Y, way.Y, half.Y)
	low, high = slab(low, high, a.Z, way.Z, half.Z)
	return low < high
end

-- does the camera stand in a house, or right beside it?
local function close(house: House, eye: Vector3): boolean
	for _, piece in house.parts do
		if type(piece) == "table" then
			local p, half = piece.inv * eye, piece.half
			local out = Vector3.new(math.max(math.abs(p.X) - half.X, 0), math.max(math.abs(p.Y) - half.Y, 0), math.max(math.abs(p.Z) - half.Z, 0))
			if out.Magnitude < CLOSE then
				return true
			end
		end
	end
	return false
end

-- The shop beside the player may stay: only what covers the player, or the camera, is in the way.
local function inWay(house: House, eye: Vector3, ends: { Vector3 }): boolean
	local n, middle = 0, false
	for i, to in ends do
		for _, piece in house.parts do
			if type(piece) == "table" and crosses(piece, eye, to) then
				n += 1
				middle = middle or i <= #UP
				break
			end
		end
	end
	return (middle and n >= MANY) or (n >= SOME and close(house, eye))
end

local function show(house: House, step: number)
	house.step = step
	for part in house.parts do
		veil(part, step)
	end
end

-- me = where the player stands
function Sight.step(now: number, eye: Vector3, me: Vector3)
	if now < again then
		return
	end
	again = now + WAIT
	local ends: { Vector3 } = {}
	local flat = (me - eye) * Vector3.new(1, 0, 1)
	if flat.Magnitude > 3 and flat.Magnitude < FAR then
		local side = Vector3.new(-flat.Z, 0, flat.X).Unit
		for _, x in SIDE do
			for _, y in UP do
				table.insert(ends, eye:Lerp(me + side * x + Vector3.new(0, y, 0), 0.9)) -- what is right beside the player is no wall
			end
		end
	end
	for _, house in houses do
		if #ends > 0 and off(house.at, eye, me) < house.reach + 8 and inWay(house, eye, ends) then
			house.blocked = now
		end
		local step = math.clamp(house.step + (if now - house.blocked < BACK then 1 else -1), 1, #STEPS)
		if step ~= house.step then
			show(house, step)
		end
	end
end

return Sight
