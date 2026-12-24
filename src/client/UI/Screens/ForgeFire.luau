--!strict
-- The forge drawn by hand: a deep well of molten ink in a floor of dark stone. A crust lies on the ink and breaks open as
-- it gets hotter, and light, flames and embers grow with it. It stands in wherever the Endless Library cannot show its
-- real one, and answers to the same names.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Content = require(Shared:WaitForChild("Content"))
local Theme = require(Shared:WaitForChild("Theme"))
local Parts = script.Parent.Parent.Parts
local Burst = require(Parts.Burst)
local Emblem = require(Parts.Emblem)
local Fit = require(Parts.Fit)
local Make = require(Parts.Make)
local Motion = require(Parts.Motion)
local Plate = require(Parts.Plate)

local C = Theme.Color
local at, px = Fit.at, Fit.px
local MIDDLE, CENTRE = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5)
local ROUND = { Type = Enum.GradientType.Elliptical }
local ANGLES = { -172, -131, -90, -49, -8 } -- where the five sockets sit around the well, 0 = right, -90 = top
local REACH = 104 -- from the middle of the well to the middle of a socket
local STONES, TONGUES, EMBERS, BUBBLES = 12, 24, 26, 6
local ROCK = C.night:Lerp(C.white, 0.13)

local Fire = {}

-- where the forge stands on the screen, in units: its middle, how large it is, and the size of the whole screen
export type Place = { x: number, y: number, f: number, w: number, h: number }
-- everything whose colour follows the magic: which property, and which of its colours
type Tint = { item: Instance, key: string, property: string }

local function disc(parent: Instance, size: number, position: UDim2, color: Color3, z: number): Frame
	local d = Make.box(parent, at(0, size, 0, size), position, { AnchorPoint = MIDDLE, BackgroundColor3 = color, ZIndex = z })
	Make.round(d)
	return d
end

-- cut stones side by side in a ring, darker towards the outside
local function stones(root: Instance, middle: UDim2, f: number, reach: number, count: number, deep: number, z: number)
	local wide = 2 * math.pi * reach / count - 4
	for i = 1, count do
		local a = (i + 0.5) / count * math.pi * 2
		local stone = Make.box(root, at(0, wide * f, 0, deep * f), middle + at(0, math.cos(a) * reach * f, 0, math.sin(a) * reach * f), {
			AnchorPoint = MIDDLE, Rotation = math.deg(a) + 90, BackgroundColor3 = ROCK:Lerp(C.ink, i * 7 % 4 * 0.12), ZIndex = z, Name = "Stone",
		})
		Make.corner(stone, 3 * f)
		Make.blend(stone, 90, Color3.new(0.42, 0.4, 0.5), Color3.new(1, 0.97, 0.95))
	end
end

-- the ink in the well: molten, with a dark crust on it in two rings that drift against each other
local function lava(root: Instance, middle: UDim2, f: number, tint: (Instance, string, string?) -> ()): any
	tint(Make.stroke(disc(root, 108 * f, middle, C.ink, 10), C.goldDeep, 2 * f), "deep", "Color")
	-- the far wall of the well, lit from below
	local wall = disc(root, 104 * f, middle, C.white, 10)
	tint(wall, "deep")
	Make.blend(wall, 90, Color3.new(0.5, 0.45, 0.5), Color3.new(0.04, 0.04, 0.06))
	local pool = disc(root, 92 * f, middle + at(0, 0, 0, 5 * f), C.ink, 11)
	pool.Name = "Pool"
	tint(pool, "deep")
	tint(Make.stroke(pool, C.gold, 1.5 * f), "light", "Color")
	local warm = Make.box(pool, UDim2.fromScale(1, 1), nil, nil)
	Make.round(warm)
	tint(warm, "main")
	local core = Make.glow(pool, UDim2.fromScale(0.95, 0.95), CENTRE, C.goldPale, 1, { ZIndex = 2 })
	tint(core, "light")
	local white = Make.glow(pool, UDim2.fromScale(0.62, 0.62), CENTRE, C.white, 1, { ZIndex = 2 })

	local crust: { Frame }, rafts: { Frame } = {}, {}
	for ring, count in { 6, 10 } do
		local raft = Make.box(pool, UDim2.fromScale(1, 1), CENTRE, { AnchorPoint = MIDDLE, ZIndex = 3, Name = "Raft" })
		rafts[ring] = raft
		local reach = if ring == 1 then 0.2 else 0.375
		for i = 1, count do
			local a, off = i / count * math.pi * 2, i * 37 % 11 / 11 - 0.5
			local plate = Make.box(raft, UDim2.fromScale(0.215 + 0.03 * off, 0.165 - 0.03 * off), UDim2.fromScale(0.5 + math.cos(a) * reach, 0.5 + math.sin(a) * reach), {
				AnchorPoint = MIDDLE, Rotation = math.deg(a) + 90 + off * 26, BackgroundColor3 = C.ink, Name = "Crust",
			})
			Make.corner(plate, 4.5 * f)
			table.insert(crust, plate)
		end
	end
	local bubbles: { { item: Frame, since: number } } = {}
	for i = 1, BUBBLES do
		local bubble = Make.box(pool, UDim2.new(), CENTRE, { AnchorPoint = MIDDLE, ZIndex = 4, BackgroundTransparency = 1, Name = "Bubble" })
		Make.round(bubble)
		tint(Make.stroke(bubble, C.goldPale, 1.6 * f), "light", "Color")
		bubbles[i] = { item = bubble, since = i / BUBBLES }
	end
	-- the edge of the well throws its shadow on the ink
	local shade = Make.box(pool, UDim2.fromScale(1, 1), nil, { BackgroundColor3 = C.ink, ZIndex = 5 })
	Make.round(shade)
	Make.fade(shade, 0, { 0, 0, 0.55, 0, 0.82, 0.3, 1, 0.85 }, ROUND)

	return function(hot: number, dt: number)
		warm.BackgroundTransparency = math.clamp(0.8 - 0.85 * hot, 0, 1)
		core.BackgroundTransparency = math.clamp(0.95 - 1.1 * hot, 0, 1)
		white.BackgroundTransparency = math.clamp(1.45 - 1.05 * hot, 0.1, 1)
		shade.BackgroundTransparency = math.clamp(0.55 * hot - 0.1, 0, 0.6)
		for i, plate in crust do
			-- the thin ones melt first
			plate.BackgroundTransparency = math.clamp(0.08 + (hot - 0.15) * (1.05 + i % 3 * 0.25), 0.08, 1)
		end
		rafts[1].Rotation += dt * (7 + 40 * hot)
		rafts[2].Rotation -= dt * (4 + 22 * hot)
		for i, one in bubbles do
			one.since += dt * (0.35 + 1.1 * hot)
			if one.since >= 1 then
				one.since = 0
				local a, far = math.random() * 6.28, math.sqrt(math.random()) * 0.36
				one.item.Position = UDim2.fromScale(0.5 + math.cos(a) * far, 0.5 + math.sin(a) * far)
			end
			local big = (3 + i % 3 * 2.5) * f * math.min(1, one.since * 1.6)
			one.item.Size = at(0, big, 0, big)
			one.item.Visible = one.since < 0.62 + 0.3 * math.min(1, hot)
		end
	end
end

-- sparks of ink that rise out of the well. The hotter, the more of them and the faster
local function embers(root: Instance, middle: UDim2, f: number, tint: (Instance, string, string?) -> ()): any
	local all: { { item: Frame, since: number, x: number, speed: number } } = {}
	for i = 1, EMBERS do
		local gem = Plate.gem(root, middle, (3 + i % 4 * 1.5) * f, C.goldPale, { ZIndex = 15, Name = "Ember" })
		if i % 3 > 0 then
			tint(gem, "light")
		end
		all[i] = { item = gem, since = i / EMBERS, x = i * 0.618 % 1 * 2 - 1, speed = 0.3 + i % 5 * 0.07 }
	end
	return function(hot: number, dt: number, t: number)
		for i, one in all do
			one.since = (one.since + dt * one.speed * (0.6 + 0.9 * hot)) % 1
			local up = one.since
			one.item.Position = middle + at(0, (one.x * (34 + 40 * up) + math.sin(t * 2.2 + i) * 9 * up) * f, 0, (14 - (120 + 70 * hot) * up) * f)
			one.item.BackgroundTransparency = if i > EMBERS * (0.2 + 0.8 * hot) then 1 else math.max(up ^ 1.6, 1 - up * 9)
		end
	end
end

function Fire.new(layer: Instance, place: Place): any
	local f, middle = place.f, at(0, place.x, 0, place.y)
	local self: any = { drawn = true }
	local root = Make.box(layer, UDim2.fromScale(1, 1), nil, { BackgroundColor3 = C.ink, ZIndex = 0, Name = "Fire" })
	local magic = Content.element.fire
	local tints: { Tint } = {}
	local function tint(item: Instance, key: string, property: string?)
		local name = property or "BackgroundColor3";
		(item :: any)[name] = (magic :: any)[key]
		table.insert(tints, { item = item, key = key, property = name })
	end

	-- the hall: a floor of stone around the well, light that turns slowly, and dark corners
	local far = 1.5 * math.max(place.w, place.h)
	local rays = Plate.rays(root, at(0, far, 0, far), middle, magic.deep, 0.34, 8)
	if rays then
		rays.AnchorPoint = MIDDLE
		Motion.turn(rays, 90)
		tint(rays, "deep")
	end
	stones(root, middle, f, 201, 20, 50, 2)
	stones(root, middle, f, 149, 16, 48, 2)
	stones(root, middle, f, 101, 14, 42, 2)
	local wide = Make.glow(root, at(0, 620 * f, 0, 520 * f), middle, magic.main, 0.8, { ZIndex = 3 })
	tint(wide, "main")
	Make.fade(Make.box(root, UDim2.fromScale(1, 1), nil, { BackgroundColor3 = C.ink, ZIndex = 3 }), 0, { 0, 0, 0.36, 0.08, 0.75, 0.8, 1, 0.95 }, { Type = Enum.GradientType.Elliptical, Scale = 1.25 })

	-- flames that come out from under the well, short ones in front of long ones
	local tongues: { { box: Frame, turn: number, share: number, wave: number } } = {}
	for i = 1, TONGUES do
		local front = i % 2 == 0
		local turn = i / TONGUES * math.pi * 2
		local box = Make.box(root, UDim2.new(), middle, { AnchorPoint = MIDDLE, Rotation = math.deg(turn), ZIndex = if front then 5 else 4 })
		Make.round(box)
		Make.fade(box, 0, { 0, 0.9, 0.45, 0.55, 1, 0 })
		tint(box, if front then "light" else "main")
		tongues[i] = { box = box, turn = turn, share = if front then 0.5 else 1, wave = i * 2.4 }
	end

	-- the well: heavy stones, a glowing seam under them, and the light of the ink on their inner side
	disc(root, 162 * f, middle, C.ink, 6)
	local seam = disc(root, 156 * f, middle, magic.main, 6)
	tint(seam, "main")
	disc(root, 150 * f, middle, C.ink, 6)
	stones(root, middle, f, 63, STONES, 23, 7)
	local spill = disc(root, 156 * f, middle, magic.main, 8)
	Make.fade(spill, 0, { 0, 0.9, 0.68, 0.85, 0.8, 0.34, 1, 0 }, ROUND)
	tint(spill, "main")

	-- a groove from every socket, filled with the light of its emblem
	local grooves = {}
	for i, angle in ANGLES do
		local a = math.rad(angle)
		local groove = Make.box(root, at(0, 30 * f, 0, 11 * f), middle + at(0, math.cos(a) * 65 * f, 0, math.sin(a) * 65 * f), {
			AnchorPoint = MIDDLE, Rotation = angle + 180, BackgroundColor3 = C.ink, ZIndex = 9, Name = "Groove",
		})
		Make.stroke(groove, C.goldDeep, 1.2 * f)
		local flow = Make.box(groove, UDim2.fromScale(1, 1), nil, { BackgroundColor3 = C.white, Visible = false })
		local stream = Make.fade(flow, 0, { 0, 1, 0.5, 0.45, 1, 1 }, { TileMode = Enum.GradientTileMode.Repeat, Scale = 0.6 })
		if Motion.idle() then
			Motion.spin(stream, 0.7, { Offset = Vector2.new(0.6, 0) })
		end
		grooves[i] = flow
	end
	local boil, rise = lava(root, middle, f, tint), embers(root, middle, f, tint)

	-- how hot it is: everything that burns follows it softly
	local hot, goal = 0, 0
	local function burn(dt: number, t: number)
		for _, one in tongues do
			local long = (8 + 44 * hot * (0.7 + 0.3 * math.sin(t * 7 + one.wave) * math.sin(t * 3.1 + one.wave * 0.7))) * one.share * f
			local from = 74 * f + long / 2
			one.box.Size = at(0, long, 0, (13 + 6 * hot) * f)
			one.box.Position = middle + UDim2.fromOffset(math.cos(one.turn) * from * Fit.unit, math.sin(one.turn) * from * Fit.unit)
		end
		local flicker = 0.04 * math.sin(t * 9) * math.sin(t * 5.3)
		wide.BackgroundTransparency = math.clamp(0.9 - (0.72 + flicker) * hot, 0, 1)
		spill.BackgroundTransparency = math.clamp(0.72 - (0.8 + flicker) * hot, 0, 1)
		seam.BackgroundTransparency = math.clamp(0.8 - 0.8 * hot, 0, 1)
		boil(hot, dt)
		rise(hot, dt, t)
	end
	if not Motion.calm() then
		Motion.each(root, function(dt, t)
			hot += (goal - hot) * math.min(1, dt * 5)
			burn(dt, t)
		end)
	end

	function self:spot(i: number): Vector2
		local a = math.rad(ANGLES[i])
		return Vector2.new(px(place.x + math.cos(a) * REACH * f), px(place.y + math.sin(a) * REACH * f))
	end
	function self:lay(i: number, id: string?)
		grooves[i].Visible = id ~= nil
		if id then
			grooves[i].BackgroundColor3 = Emblem.magic(id).light
			-- the ink jumps where the emblem hits it
			Burst.ring(root, middle, Emblem.magic(id).light, 60 * f, 200 * f, 0.45, 13)
			hot = math.min(1.7, hot + 0.25 + 0.05 * Content.rank[Content.lootItem[id].rank].order)
		end
	end
	function self:lean(id: string?)
		local to: any = Content.element[id or "fire"]
		for _, one in tints do
			Motion.over(one.item, 0.5, { [one.property] = to[one.key] })
		end
	end
	-- 0 = the crust is closed, 1 = white in the middle, more for a moment
	function self:heat(share: number)
		goal = share
		if Motion.calm() then
			hot = share
			burn(0, 0)
		end
	end
	function self:close()
		root:Destroy()
	end
	self:heat(0.12)
	return self
end

return Fire
