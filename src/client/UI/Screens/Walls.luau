--!strict
-- The sign over the next barrier: the burning stone and the power that the wave behind it asks for, in green, gold or red
-- beside your own. It hangs in the world and stays large enough to read from the start of the arena on a phone. When the
-- barrier begins to burst, it is gone and the one after it gets its own.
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

local C = Theme.Color
local at, px = Fit.at, Fit.px
local MIDDLE = Vector2.new(0.5, 0.5)
local WIDE, HIGH = 380, 140 -- the room the sign has, in units
local BIG, WORDS, TALL = 74, 25, 37 -- the number, the words below it, and the blade the words stand on
local FULL = 50 -- studs from where on it has its full size
local FAR, TOWN = 420, 150 -- studs, beyond that there is none. In the town it is about the first barrier, seen from its door
local LOW, CLOSE = 9, 24 -- it comes down to this height while you stand this close, or it would leave the screen

export type Wall = { x: number, z: number, height: number, recommended: number, boss: string?, next: boolean? }

local Walls = {}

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
	Plate.blade(box, #says * WORDS * 0.42 + (if wall.boss then 56 else 30), TALL, at(0.5, 0, 1, -TALL / 2), color)
	local words = Make.box(box, at(1, 0, 0, TALL), at(0, 0, 1, -TALL), { Name = "Words", ZIndex = 4 })
	Make.list(words, true, 8, { HorizontalAlignment = Enum.HorizontalAlignment.Center })
	if wall.boss then
		Icon.draw(words, "crown", WORDS * 1.05, C.danger, C.ink).LayoutOrder = 1
	end
	Make.word(words, "label", WORDS, says, C.white, { LayoutOrder = 2 })
	return box
end

-- how large it is from so many studs away, and how high it hangs
function Walls.size(far: number): number
	return math.clamp(FULL / far, Fit.pick(0.64, 0.74, 0.9), 1) -- from far away it stays large enough to read
end
function Walls.high(wall: Wall, far: number): number
	return LOW + (math.max(LOW, wall.height * 0.86) - LOW) * math.clamp((far - CLOSE) / CLOSE, 0, 1)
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
	clean:add(Motion.each(gui, function()
		local camera, now = Workspace.CurrentCamera, wall
		board.Enabled = gui.Enabled and now ~= nil
		if not now or not camera then
			return
		end
		local eye = camera.CFrame.Position
		local far = Vector3.new(now.x - eye.X, 0, now.z - eye.Z).Magnitude
		spot.CFrame = CFrame.new(now.x, Walls.high(now, far), now.z)
		local size = Walls.size(far)
		if math.abs(size - scale.Scale) > 0.01 then
			scale.Scale = size
		end
	end))
	return gui
end

return Walls
