--!strict
-- The sign on the next barrier: the burning stone and the power that the wave behind it asks for, in green, gold or red
-- beside your own. It hangs in the world, always in the free room of the screen: below the strip and the cards at the top and
-- above where the barrier stands. From far away, and while a wave is fought, only the stone and the number are left. Where
-- there is no room, beside a boss and behind a page over the whole screen it draws back, and comes again afterwards. When the barrier begins to burst, the sign is gone and the
-- barrier after it gets its own.
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Theme = require(Shared:WaitForChild("Theme"))
local Parts = script.Parent.Parent.Parts
local Fit = require(Parts.Fit)
local Icon = require(Parts.Icon)
local Link = require(Parts.Link)
local Make = require(Parts.Make)
local Might = require(Parts.Might)
local Motion = require(Parts.Motion)
local Page = require(Parts.Page)
local Plate = require(Parts.Plate)
local Column = require(script.Parent.Column)
local Guide = require(script.Parent.Guide)

local C = Theme.Color
local at, px = Fit.at, Fit.px
local MIDDLE = Vector2.new(0.5, 0.5)
local WIDE, HIGH = 380, 140 -- the room the sign has, in units
local BIG, WORDS, TALL = 74, 25, 37 -- the number, the words below it, and the blade the words stand on
local LINE = BIG * 1.14 + 6 -- how high the sign is without the words
local FULL = 60 -- studs up to where it has its full size
local FAR, TOWN = 420, 150 -- studs, beyond that there is none. In the town it is about the first barrier, seen from its door
local STRIP, EDGE = 68, 8 -- how far down the strip of a run reaches, and the free edge without one
local HEAD = 0.37 -- the part of the screen above the player's own name
local CALM, ABOVE = 0.7, 0.3 -- in a fight it is never larger than this, and stays above the numbers that fly off the enemies
local READ = 0.58 -- smaller than this, the words could not be read on a phone and stay away
local LEAST = 0.42 -- it never gets smaller than this
local BROAD = 300 -- how wide the number with its word is
local CLEAR = 4 -- studs: the rings and drops of a barrier reach out of its glass up to 1.4
local SOFT, REST = 9, 0.7 -- how fast it glides, and how long there has to be room before it comes back

export type Wall = { x: number, z: number, face: number?, height: number, recommended: number, boss: string?, next: boolean? }

local Walls = {}

-- where the sign is on the screen right now, in pixels: the middle of its lower edge, its width and its height
local spread: { x: number, y: number, wide: number, high: number }? = nil

-- would something else on the screen run into the sign? Places and sizes in the same way as above
function Walls.covers(x: number, y: number, wide: number, high: number): boolean
	local own = spread
	return own ~= nil and math.abs(x - own.x) < (wide + own.wide) / 2 and y > own.y - own.high and y - high < own.y
end

-- the sign itself, standing on the lower edge of its room
function Walls.draw(parent: Instance, wall: Wall, own: number): Frame
	local word, color = Might.word(own, wall.recommended)
	local box = Make.box(parent, UDim2.fromScale(1, 1), UDim2.fromScale(0.5, 0.5), { AnchorPoint = MIDDLE, Name = "Sign" })
	Make.glow(box, at(0, WIDE, 0, HIGH), at(0.5, 0, 1, -TALL - BIG * 0.5), C.ink, 0.62)
	local line = Make.box(box, at(1, 0, 0, BIG * 1.14), at(0, 0, 1, -TALL - BIG * 1.14 - 7), { Name = "Line", ZIndex = 3 })
	Make.list(line, true, 14, { HorizontalAlignment = Enum.HorizontalAlignment.Center })
	local _, _, stone = Might.row(line, BIG, wall.recommended, color, true, { LayoutOrder = 1 })
	if Motion.idle() then
		Motion.sway(stone, 0.9, { Rotation = 5 })
	end
	local hold = Make.box(line, at(0, #word * 12 + 34, 0, 40), nil, { LayoutOrder = 2, Name = "Word" })
	Page.chip(hold, word, color, UDim2.fromScale(0.5, 0.5), 25, #word * 12 + 12)
	local says = if wall.next then "Next level" elseif wall.boss then "Boss, recommended power" else "Recommended power"
	local foot = Make.box(box, at(1, 0, 0, TALL), at(0, 0, 1, -TALL), { Name = "Foot", ZIndex = 4 })
	Plate.blade(foot, #says * WORDS * 0.42 + (if wall.boss then 56 else 30), TALL, UDim2.fromScale(0.5, 0.5), color)
	local words = Make.box(foot, UDim2.fromScale(1, 1), nil, { Name = "Words", ZIndex = 4 })
	Make.list(words, true, 8, { HorizontalAlignment = Enum.HorizontalAlignment.Center })
	if wall.boss then
		Icon.draw(words, "crown", WORDS * 1.05, C.danger, C.ink).LayoutOrder = 1
	end
	Make.word(words, "label", WORDS, says, C.white, { LayoutOrder = 2 })
	return box
end

-- with or without the words below the number. Without them the number stands on the lower edge
function Walls.words(sign: Frame, on: boolean)
	local foot = sign:FindFirstChild("Foot") :: Frame?
	if foot and foot.Visible ~= on then
		foot.Visible = on
		sign.Position = UDim2.new(0.5, 0, 0.5, if on then 0 else px(TALL + 7))
	end
end

-- how far the sign has to hang in front of the barrier, along the ground towards the eye. It is as flat as the screen, so one
-- of its corners always comes closer to the barrier than its middle. wide, tall = its size in studs
local function before(wall: Wall, eye: CFrame, out: Vector3, wide: number, tall: number): number
	local turn = math.rad(wall.face or 0)
	local front = Vector3.new(math.sin(turn), 0, math.cos(turn))
	if front:Dot(out) < 0 then
		front = -front -- the side of the barrier that is looked at
	end
	local corner = wide / 2 * math.abs(eye.RightVector:Dot(front)) + tall * math.max(0, -eye.UpVector:Dot(front))
	return (CLEAR + corner) / math.max(0.25, front:Dot(out))
end

-- where it hangs, how large it is, if there is room for the words, and for the sign at all. eye = the camera, view = its
-- angle, high = the screen from top to bottom and roof = how much of that is taken at the top, both in units.
-- calm = a wave is being fought
function Walls.hang(wall: Wall, eye: CFrame, view: number, high: number, roof: number, calm: boolean?): (Vector3, number, boolean, boolean)
	local up = eye:VectorToObjectSpace(Vector3.yAxis)
	local half = math.tan(math.rad(view / 2))
	local base = Vector3.new(wall.x, 0, wall.z)
	local foot = eye:PointToObjectSpace(base)
	local far = math.max(1, -foot.Z)
	-- the row of the screen where the barrier stands on the ground
	local ground = high / 2 * (1 - foot.Y / far / half)
	local room = math.min(ground, high * (if calm then ABOVE else HEAD)) - roof
	local most = if calm then CALM else 1
	local size = math.min(most, FULL / far)
	local words = not calm and size >= READ and room >= HIGH * READ
	local tall = if words then HIGH else LINE
	size = math.clamp(math.min(size, room / tall), LEAST, most)
	local near = Vector3.new(eye.Position.X - wall.x, 0, eye.Position.Z - wall.z)
	if near.Magnitude > 1 then
		local stud = 2 * half * far / high -- how many studs one unit of the screen covers over there
		base += near.Unit * math.min(before(wall, eye, near.Unit, BROAD * size * stud, tall * size * stud), near.Magnitude * 0.7)
		foot = eye:PointToObjectSpace(base)
	end
	-- the height at which its lower edge is just far enough below the roof
	local slope = (1 - 2 * (roof + tall * size) / high) * half
	local lift = -(foot.Y + slope * foot.Z) / math.max(0.1, up.Y + slope * up.Z)
	return base + Vector3.new(0, math.clamp(lift, 1, math.max(1, wall.height * 0.86)), 0), size, words, room >= LINE * LEAST
end

function Walls.build(clean: any, _: any): ScreenGui
	-- the layer holds nothing, but it is switched off together with the others while a page or a show is open
	local gui = clean:add(Fit.layer("Walls", Theme.Layer.hud - 2, true))
	local State, Run = Link.State, Link.Run
	local mine = Players.LocalPlayer:FindFirstChildOfClass("PlayerGui")
	if not State or not Run or not mine then
		return gui
	end
	local spot = clean:add(Make.new("Part", Workspace, {
		Name = "WallSign", Anchored = true, Transparency = 1, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false, Size = Vector3.one,
	}))
	local board = clean:add(Make.new("BillboardGui", mine, {
		Name = "WallSign", Adornee = spot, AlwaysOnTop = false, LightInfluence = 0, ResetOnSpawn = false, Enabled = false, MaxDistance = FAR,
		Size = UDim2.fromOffset(px(WIDE), px(HIGH)), SizeOffset = Vector2.new(0, 0.5), ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	}))
	local room = Make.box(board, UDim2.fromScale(1, 1), UDim2.fromScale(0.5, 1), { AnchorPoint = Vector2.new(0.5, 1) })
	local scale = Make.new("UIScale", room)
	local wall: Wall? = nil
	local sign: Frame? = nil
	local seen = "" -- what the sign shows, so that it is drawn again only when that changes

	local function look()
		local walls = Run.walls
		local now: Wall? = if not Run.race and walls then walls[1] else nil
		local own = if State.view then State.view.power else 0
		local key = if now then `{Run.area} {now.x} {now.z} {now.recommended} {now.boss} {now.next} {Might.word(own, now.recommended)}` else ""
		if key == seen then
			return
		end
		local same = wall ~= nil and now ~= nil and wall.x == now.x and wall.z == now.z
		wall, seen = now, key
		board.MaxDistance = if Run.area then FAR else TOWN
		if sign then
			if same then
				sign:Destroy()
			else
				Motion.vanish(sign, 0.18)
			end
			sign = nil
		end
		if now then
			local drawn = Walls.draw(room, now, own)
			sign = drawn
			if not same then
				Motion.pop(drawn, 0.3, "big")
			end
		end
	end
	for _, event in { "walls", "enter", "leave", "round", "gate" } do
		clean:add(Run.on(event, look))
	end
	clean:add(State.on("*", look))
	look()
	-- how far down everything above it reaches, how large the sign is and how much of it is there: all three glide
	local roof, large, grown = EDGE, 1, 0
	local free = REST -- seconds that there has been room for it
	clean:add(Motion.each(gui, function(dt: number)
		local camera, now = Workspace.CurrentCamera, wall
		spread = nil
		if not gui.Enabled or not now or not camera then
			board.Enabled, grown = false, 0
			return
		end
		local soft = 1 - math.exp(-SOFT * dt)
		roof += (math.max(if Run.area then STRIP else EDGE, Guide.bottom() + 4, Column.bottom() + 6) - roof) * soft
		local place, size, words, fits = Walls.hang(now, camera.CFrame, camera.FieldOfView, camera.ViewportSize.Y / Fit.unit, roof, Run.phase == "fight")
		-- one power at a time: a boss shows its own
		local boss = Run.phase == "fight" and Run.round ~= nil and Run.round.kind ~= "wave"
		free = if fits and not boss and not Guide.quiet() then free + dt else 0
		large += (size - large) * soft
		grown += ((if free > REST then 1 else 0) - grown) * soft
		spot.CFrame = CFrame.new(place)
		board.Enabled = grown > 0.04
		if math.abs(large * grown - scale.Scale) > 0.005 then
			scale.Scale = large * grown
		end
		if sign then
			Walls.words(sign, words)
		end
		local p = camera:WorldToViewportPoint(place)
		if board.Enabled and p.Z > 0 and p.Z < board.MaxDistance then
			spread = { x = p.X, y = p.Y, wide = px(BROAD) * scale.Scale, high = px(if words then HIGH else LINE) * scale.Scale }
		end
	end))
	return gui
end

return Walls
