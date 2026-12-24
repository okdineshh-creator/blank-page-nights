--!strict
-- The ring between the sockets. Two neighbours with the same magic are joined by a bridge in its colour, and every bridge
-- makes the forge factor larger. The last one closes the ring, the long way round below the fire.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Theme = require(Shared:WaitForChild("Theme"))
local Parts = script.Parent.Parent.Parts
local Burst = require(Parts.Burst)
local Emblem = require(Parts.Emblem)
local Fit = require(Parts.Fit)
local Link = require(Parts.Link)
local Make = require(Parts.Make)
local Motion = require(Parts.Motion)
local Plate = require(Parts.Plate)

local C = Theme.Color
local MIDDLE = Vector2.new(0.5, 0.5)
local BEADS = { 18, 34, 50, 130, 146, 162 } -- the long way round, in degrees. What lies between is behind the shelf

local Links = {}

type Bridge = { band: Frame?, light: UIGradient?, gems: { Frame }, middle: UDim2, on: string? }

-- the circle that goes through three points
local function circle(a: Vector2, b: Vector2, c: Vector2): (Vector2, number)
	local d = 2 * (a.X * (b.Y - c.Y) + b.X * (c.Y - a.Y) + c.X * (a.Y - b.Y))
	local aa, bb, cc = a:Dot(a), b:Dot(b), c:Dot(c)
	local middle = Vector2.new((aa * (b.Y - c.Y) + bb * (c.Y - a.Y) + cc * (a.Y - b.Y)) / d, (aa * (c.X - b.X) + bb * (a.X - c.X) + cc * (b.X - a.X)) / d)
	return middle, (a - middle).Magnitude
end

-- spots = where the sockets are, in pixels of the layer. f = how large the forge is, in units
function Links.new(layer: Instance, spots: { Vector2 }, f: number): any
	local self: any = {}
	local middle, reach = circle(spots[1], spots[3], spots[5])
	local bridges: { Bridge } = {}
	for i = 1, #spots do
		if i < #spots then
			local way = spots[i + 1] - spots[i]
			local out = (spots[i] + spots[i + 1]) / 2 - middle
			local between = middle + out.Unit * reach
			local place = UDim2.fromOffset(between.X, between.Y)
			local band = Make.box(layer, UDim2.fromOffset(way.Magnitude, 15 * f * Fit.unit), place, {
				AnchorPoint = MIDDLE, Rotation = math.deg(math.atan2(way.Y, way.X)), BackgroundColor3 = C.gold, Visible = false, ZIndex = 2, Name = "Bridge",
			})
			Make.stroke(band, C.ink, 2 * f)
			local light = Make.fade(Make.box(band, UDim2.fromScale(1, 1), nil, { BackgroundColor3 = C.white }), 0, { 0, 1, 0.5, 0.3, 1, 1 }, { TileMode = Enum.GradientTileMode.Repeat, Scale = 0.5 })
			bridges[i] = { band = band, light = light, gems = { Plate.gem(layer, place, 13 * f, C.night, { ZIndex = 4 }) }, middle = place }
		else
			local gems: { Frame } = {}
			for n, angle in BEADS do
				local a = math.rad(angle)
				local place = middle + Vector2.new(math.cos(a), math.sin(a)) * reach * 0.82
				gems[n] = Plate.gem(layer, UDim2.fromOffset(place.X, place.Y), 9 * f, C.night, { ZIndex = 4 })
			end
			bridges[i] = { gems = gems, middle = gems[2].Position }
		end
		for _, gem in bridges[i].gems do
			Make.stroke(gem, C.goldDeep, 1.3 * f)
		end
	end

	-- on = which neighbours match, mix = what lies in the sockets, gain = what one bridge is worth, in words
	function self:show(on: { boolean }, mix: { [number]: string }, loud: boolean, gain: string)
		for i, bridge in bridges do
			local id = if on[i] then mix[i] else nil
			local magic = if id then Emblem.magic(id) else nil
			local new = if magic then magic.id else nil
			if new == bridge.on then
				continue
			end
			bridge.on = new
			local band = bridge.band
			if band then
				band.Visible = magic ~= nil
			end
			for n, gem in bridge.gems do
				Motion.over(gem, 0.12, { BackgroundColor3 = if magic then magic.light else C.night }, Enum.EasingStyle.Quad, nil, 0.05 * n)
			end
			if not magic then
				continue
			end
			if band then
				band.BackgroundColor3 = magic.main
				if bridge.light and Motion.idle() then
					Motion.spin(bridge.light, 0.6, { Offset = Vector2.new(0.5, 0) })
				end
			end
			if loud then
				for _, gem in bridge.gems do
					Motion.pop(gem, 2.2, "quick")
				end
				Burst.sparks(layer, bridge.middle, magic.light, { count = 8, reach = 46 * f, size = 8 * f, z = 12 })
				Burst.rise(layer, bridge.middle, gain, C.goldPale, 21 * f)
				Link.sound("emblem.link")
			end
		end
	end
	function self:slide(on: boolean)
		for _, bridge in bridges do
			for _, gem in bridge.gems do
				gem.Visible = on
			end
			if bridge.band then
				bridge.band.Visible = on and bridge.on ~= nil
			end
		end
	end
	return self
end

return Links
