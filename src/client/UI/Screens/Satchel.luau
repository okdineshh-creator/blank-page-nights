--!strict
-- The bag in the corner while a run is on. It fills up from below, bumps when a piece lands in it and says when it is full.
-- What was picked up hops from the player into it, and good finds get a line of their own.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Content = require(Shared:WaitForChild("Content"))
local Theme = require(Shared:WaitForChild("Theme"))
local Parts = script.Parent.Parent.Parts
local Burst = require(Parts.Burst)
local Fit = require(Parts.Fit)
local Icon = require(Parts.Icon)
local Link = require(Parts.Link)
local Make = require(Parts.Make)
local Motion = require(Parts.Motion)
local Piece = require(Parts.Piece)
local Plate = require(Parts.Plate)
local Stamp = require(Parts.Stamp)

local C = Theme.Color
local at, px = Fit.at, Fit.px
local E = Content.element
local MIDDLE = Vector2.new(0.5, 0.5)
local EMPTY = { main = C.goldDeep, deep = C.goldDeep:Lerp(C.ink, 0.45), sign = C.white }
local FULL = { main = C.danger, deep = C.danger:Lerp(C.ink, 0.5), sign = C.white }
local GOOD = 5 -- from this rank on a find is announced (B)
local FROM = UDim2.fromScale(0.5, 0.56) -- where the player stands on the screen

local Satchel = {}

-- how many pieces are in a bag
function Satchel.count(view: any): (number, number)
	local n = 0
	for _, many in view.bag or {} do
		n += many
	end
	return n, math.max(1, view.bagRoom or 1)
end

function Satchel.full(view: any): boolean
	local n, room = Satchel.count(view)
	return n >= room
end

-- "Star Gem" on a ribbon in the colours of its rank, one above the other
local function announce(gui: Instance, id: string)
	local item = Content.lootItem[id]
	local rank = Content.rank[item.rank]
	local place = at(0.5, 0, 0.48, 6)
	local w = 60 + #item.name * 11
	local ribbon = Plate.blade(gui, w, 38, place, rank.color, { Name = "Find", ZIndex = 5 }, rank.deep)
	Make.text(ribbon, "number", 23, item.name, C.white, { TextXAlignment = Enum.TextXAlignment.Center, Position = at(0, 12, 0, 0), ZIndex = 3 })
	local seal = Piece.rank(ribbon, item.rank, 46, UDim2.fromScale(0, 0.5), { ZIndex = 4 })
	Motion.pop(ribbon, 0.3, "normal")
	Motion.beat(seal, 1.6)
	Burst.sparks(ribbon, UDim2.fromScale(0, 0.5), rank.light, { count = 14, reach = 80, size = 11 })
	Link.sound("ui.spell")
	Motion.over(ribbon, 0.25, { Position = place - at(0, 0, 0, 70) }, Enum.EasingStyle.Quad, Enum.EasingDirection.In, 1.3).Completed:Once(function()
		ribbon:Destroy()
	end)
end

-- top = where it starts, in units from the top. Returns a function that shows or hides the bag
function Satchel.build(gui: Instance, clean: any, top: number, high: number, open: () -> ()): (boolean) -> ()
	local home = at(1, -64, 0, top)
	local stamp = Stamp.square(gui, 58, high, home, "bag", "", EMPTY, open)
	local rest = stamp.button.Position
	stamp.button.Name = "Bag"
	local fill = Make.box(stamp.face, UDim2.fromScale(1, 0), UDim2.fromScale(0, 1), { AnchorPoint = Vector2.new(0, 1), BackgroundColor3 = C.gold, ZIndex = 0, Name = "Fill" })
	Make.corner(fill, 5)
	local label = stamp.face:FindFirstChildOfClass("TextLabel") :: TextLabel
	Make.outline(label, C.ink, 1.6)
	Link.spots.bag = stamp.button
	-- a full bag wears a plus: a tap leads to more room
	local more = Plate.gem(stamp.button, at(1, -4, 0, 4), 22, C.gold, { ZIndex = 9, Visible = false, Name = "More" })
	Make.stroke(more, C.ink, 2)
	local plus = Icon.draw(more, "plus", 13, C.ink, C.gold)
	plus.AnchorPoint, plus.Position, plus.Rotation = MIDDLE, UDim2.fromScale(0.5, 0.5), -more.Rotation

	local last, wasFull = -1, false
	local function update(view: any)
		if not view.bag then
			return
		end
		local n, room = Satchel.count(view)
		local full = n >= room
		if full ~= wasFull then
			wasFull = full
			stamp.paint(if full then FULL else EMPTY)
			more.Visible = full
			if full then
				Motion.pop(more, 1.6)
				Motion.shake(stamp.button, px(5), 0.5)
				Link.sound("ui.no")
			end
		end
		label.Text = if full then "Full" else `{n}/{room}`
		label.TextSize = px(if #label.Text > 5 then 13 else 16)
		Motion.to(fill, "big", { Size = UDim2.fromScale(1, math.clamp(n / room, 0, 1)) })
		fill.BackgroundColor3 = if full then C.danger elseif n / room > 0.75 then E.fire.main else C.gold
		last = n
	end
	local State, Run = Link.State, Link.Run
	if State then
		clean:add(State.on("*", update))
		if State.view then
			update(State.view)
		end
	end
	if Run then
		clean:add(Run.on("take", function(e: any)
			if not stamp.button.Parent or not (gui :: any).Enabled then
				return
			end
			local to = Burst.placeOf(gui, stamp.button)
			local best = 0
			for i, got in e.list or {} do
				local id = got.item or got.id
				local item = Content.lootItem[id]
				if not item or i > 6 then
					continue
				end
				best = math.max(best, Content.rank[item.rank].order)
				task.delay(0.06 * (i - 1), function()
					if not gui.Parent then
						return
					end
					local piece = Piece.sign(gui, id, 30, C.ink)
					piece.AnchorPoint, piece.Position, piece.ZIndex = MIDDLE, FROM, 30
					Motion.pop(piece, 0.3, "quick")
					Motion.over(piece, 0.45, { Position = to, Rotation = 160 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In).Completed:Once(function()
						piece:Destroy()
						Motion.beat(stamp.button, 1.18)
						Link.sound("ui.drop")
					end)
				end)
				if Content.rank[item.rank].order >= GOOD and Content.rank[item.rank].order == best then
					announce(gui, id)
				end
			end
		end))
		clean:add(Run.on("bagFull", function()
			if last >= 0 and stamp.button.Parent then
				Motion.shake(stamp.button, px(5), 0.5)
				Burst.rise(gui, UDim2.fromScale(0.5, 0.4), "Your bag is full", C.danger, 26)
				Link.sound("ui.no")
			end
		end))
	end
	local shown = false
	stamp.button.Visible = false
	return function(on: boolean)
		if on and not shown then
			stamp.button.Position = rest + at(0, 90, 0, 0)
			Motion.to(stamp.button, "big", { Position = rest })
		end
		shown = on
		stamp.button.Visible = on
	end
end

return Satchel
