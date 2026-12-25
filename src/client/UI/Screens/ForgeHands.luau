--!strict
-- The hands at the forge: a finger carries an emblem from the ledge to a bowl, a tap sends it, two of them change places,
-- a tap takes one out again. The pieces are solid and belong to the forge; this only decides what goes where, and lets the
-- luck of each one fly up to its number. Places are pixels from the corner of the layer, which is the corner of the glass.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Content = require(Shared:WaitForChild("Content"))
local Theme = require(Shared:WaitForChild("Theme"))
local Parts = script.Parent.Parent.Parts
local Button = require(Parts.Button)
local Drag = require(Parts.Drag)
local Fit = require(Parts.Fit)
local Link = require(Parts.Link)
local Make = require(Parts.Make)
local Motion = require(Parts.Motion)
local Piece = require(Parts.Piece)
local Plate = require(Parts.Plate)

local C = Theme.Color
local at = Fit.at
local MIDDLE, CENTRE = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5)
local REST, FLY = 0.08, 0.18 -- seconds the luck of an emblem stands over its bowl, and until it hits its number
local ABOVE = 34 -- so far above a finger hangs what it carries, or a thumb would hide it. A mouse hides nothing

local Hands = {}

export type Mix = { [number]: string }
-- what the scene around knows
export type Help = {
	enough: (string) -> boolean, -- is there one more emblem of this kind on the ledge
	gain: (string) -> string, -- the luck one of them brings, in words. "" = no numbers yet
	luck: Vector2, -- where that luck flies to
	took: () -> (), -- the ledge has to count again
	changed: (boolean) -> (), -- the numbers have to move. true = because an emblem landed or left
	say: (string) -> (),
	touched: () -> (), -- the player knows how it works now
}
type Bowl = { box: TextButton, grow: UIScale, hint: Frame, rank: Frame?, middle: Vector2, landed: boolean, coming: boolean }
type Carry = { id: string, from: number?, tag: TextLabel, near: number? }

local function put(place: Vector2): UDim2
	return UDim2.fromOffset(place.X, place.Y)
end

-- mix = what is in which bowl, also what is still on its way there. It belongs to the scene and stays when this is gone.
-- bowls = how many can be filled, four for the first beast and five later
function Hands.new(layer: ScreenGui, s: number, forge: any, mix: Mix, bowls: number, help: Help): any
	local self: any = { shut = false } -- shut = nothing can be moved any more
	local all: { Bowl } = {}
	local carry: Carry? = nil
	local gone = false
	local mould: Vector2 = forge:spot("mould")
	local reach = 0 -- how close to a bowl is close enough

	-- ───────────── what lies where ─────────────

	function self:free(): number?
		for i = 1, bowls do
			if not mix[i] then
				return i
			end
		end
		return nil
	end
	-- only what has arrived. The numbers show this
	function self:landed(): (Mix, number)
		local out: Mix, n = {}, 0
		for i, bowl in all do
			if bowl.landed then
				out[i] = mix[i]
				n += 1
			end
		end
		return out, n
	end

	local function empty(i: number)
		local bowl = all[i]
		if bowl.rank then
			bowl.rank:Destroy()
			bowl.rank = nil
		end
		mix[i], bowl.landed, bowl.coming, bowl.hint.Visible = nil :: any, false, false, true
	end

	-- the luck it brings flies up, and the numbers jump when it arrives
	local function rise(i: number, id: string)
		local words = help.gain(id)
		if Motion.calm() or words == "" then
			help.changed(true)
			return
		end
		local label = Make.word(layer, "number", 30 * s, words, C.easy, { AnchorPoint = MIDDLE, Position = put(all[i].middle), ZIndex = 22, Name = "Gain" })
		Make.outline(label, C.ink, 2.4)
		Motion.pop(label, 0.4, "tap")
		Link.sound("dial.fly")
		Motion.over(label, FLY, { Position = put(help.luck) }, Enum.EasingStyle.Quad, Enum.EasingDirection.In, REST)
		task.delay(REST + FLY, function()
			label:Destroy()
			if not gone then
				help.changed(true)
			end
		end)
	end

	local function land(i: number)
		local bowl = all[i]
		bowl.landed, bowl.coming, bowl.hint.Visible = true, false, false
		bowl.rank = Piece.rank(bowl.box, Content.lootItem[mix[i]].rank, 24 * s, UDim2.fromScale(0.5, 0.94), { ZIndex = 3 })
	end
	-- It is on its way and hits the bowl after so many seconds; with 0 it lies there already. known = its luck was counted
	-- before, so nothing flies up
	local function falling(i: number, id: string, seconds: number, known: boolean?)
		mix[i], all[i].coming = id, true
		help.took()
		if seconds == 0 then
			land(i)
			return
		end
		task.delay(seconds, function()
			if gone or mix[i] ~= id or all[i].landed then
				return
			end
			land(i)
			if known then
				help.changed(true)
			else
				Motion.pop(all[i].rank :: Frame, 1.9, "quick")
				rise(i, id)
			end
		end)
	end

	-- sends one from the ledge into a bowl
	function self:send(id: string, i: number)
		falling(i, id, forge:lay(i, id))
	end
	function self:back(i: number)
		if mix[i] and all[i].landed then
			empty(i)
			forge:lay(i, nil)
			Link.sound("emblem.back")
			help.took()
			help.changed(true)
		end
	end
	-- lays in what the bowls should hold, and gives back what the player does not have any more
	function self:settle(missing: (string) -> boolean)
		if carry and missing(carry.id) then
			self:rest()
		end
		for i = bowls, 1, -1 do
			local id = mix[i]
			if id and missing(id) then
				empty(i)
				forge:lay(i, nil)
			elseif id and not (all[i].landed or all[i].coming) then
				falling(i, id, forge:lay(i, id), true)
			end
		end
	end

	-- ───────────── carrying ─────────────

	-- while an emblem is in the air the empty bowls call for it, and the nearest one wakes up
	local function mark(near: number?)
		forge:near(near)
		for i, bowl in all do
			bowl.hint.Visible = not bowl.landed and near ~= i -- the forge itself lights up the nearest one
			Motion.to(bowl.grow, "quick", { Scale = if carry then 1.25 else 1 })
		end
	end
	local function under(finger: Vector2): Vector2
		return finger - Vector2.new(0, if Fit.touch then Fit.px(ABOVE * s) else 0)
	end
	local function lift(id: string, n: number?, from: number?, finger: Vector2): boolean
		if self.shut or gone or carry or not (from or help.enough(id)) then
			return false -- one hand, one emblem
		end
		help.touched()
		if from then
			empty(from)
			forge:take(from)
		else
			forge:lift(n)
		end
		local place = under(finger)
		forge:move(place)
		local tag = Make.word(layer, "number", 26 * s, help.gain(id), C.easy, { AnchorPoint = Vector2.new(0.5, 1), Position = put(place) - at(0, 0, 0, 40 * s), ZIndex = 20, Name = "Tag" })
		Make.outline(tag, C.ink, 2.2)
		Motion.pop(tag, 0.5, "quick")
		Link.sound("emblem.lift")
		carry = { id = id, from = from, tag = tag, near = nil }
		mark(nil)
		help.took()
		if from then
			help.changed(true)
		end
		return true
	end
	local function move(finger: Vector2)
		local mine = carry
		if not mine or gone then
			return
		end
		local place = under(finger)
		forge:move(place)
		mine.tag.Position = put(place) - at(0, 0, 0, 40 * s)
		local near, closest = nil :: number?, reach
		for i, bowl in all do
			local far = (bowl.middle - place).Magnitude
			if far < closest then
				near, closest = i, far
			end
		end
		-- over the mould itself it goes to the next empty bowl
		if not near and (mould - place).Magnitude < reach * 1.3 then
			near = self:free()
		end
		if near ~= mine.near then
			mine.near = near
			mark(near)
			if near then
				Link.sound("emblem.near")
			end
		end
	end
	local function drop()
		local mine = carry
		if not mine or gone then
			return
		end
		carry = nil
		mine.tag:Destroy()
		mark(nil)
		local i = if self.shut then nil else mine.near
		if not i then
			forge:drop(nil)
			Link.sound("emblem.back")
			help.took()
			return
		end
		local other = mix[i]
		if other then
			empty(i)
			forge:lay(i, nil)
		end
		falling(i, mine.id, forge:drop(i))
		if other and mine.from then -- two emblems change places
			falling(mine.from, other, forge:lay(mine.from, other), true)
		end
	end
	-- what is in the air right now. It belongs neither to the ledge nor to a bowl
	function self:carries(): string?
		return if carry then carry.id else nil
	end
	-- puts it back on the ledge
	function self:rest()
		if carry then
			carry.near = nil
			drop()
		end
	end

	-- a tap does the same without dragging: into the next empty bowl
	function self:on(id: string, n: number): Drag.Hands
		return {
			tap = function()
				help.touched()
				local i = self:free()
				if self.shut then
					return
				elseif not help.enough(id) then
					Link.sound("emblem.no")
					help.say("Not enough of these")
				elseif i then
					Link.sound("emblem.lift")
					self:send(id, i)
				else
					help.say("The bowls are full")
				end
			end,
			lift = function(finger)
				return lift(id, n, nil, finger)
			end,
			move = move, drop = drop,
		}
	end

	local size = 0
	for i = 1, bowls do
		local middle: Vector2 = forge:spot(i)
		if i == 1 then
			size = math.clamp((forge:spot(2) - middle).Magnitude / Fit.unit, 44, 110)
			reach = size * 0.85 * Fit.unit
		end
		local b = Button.bare(layer, at(0, size, 0, size), put(middle) - at(0, size / 2, 0, size / 2), function() end, nil, "")
		b.ZIndex, b.Name = 3, `Socket{i}`
		-- an empty bowl asks for something with a small golden stone above it
		local hint = Make.box(b, at(0, 16 * s, 0, 16 * s), CENTRE, { AnchorPoint = MIDDLE, Name = "Hint" })
		local gem = Plate.gem(hint, CENTRE, 14 * s, C.goldPale, { ZIndex = 2 })
		Make.stroke(gem, C.ink, 1.6 * s)
		Make.glow(hint, UDim2.fromScale(3.4, 3.4), CENTRE, C.gold, 0.8, { ZIndex = 0 })
		if Motion.idle() then
			Motion.sway(hint, 0.7, { Position = UDim2.fromScale(0.5, 0.36) })
		end
		all[i] = { box = b, grow = Make.new("UIScale", hint, { Name = "Pop" }), hint = hint, rank = nil, middle = middle, landed = false, coming = false }
		Drag.on(layer, b, {
			tap = function()
				if not self.shut then
					self:back(i)
				end
			end,
			lift = function(finger)
				return if mix[i] and all[i].landed then lift(mix[i], nil, i, finger) else false
			end,
			move = move, drop = drop,
		})
	end

	function self:show(on: boolean)
		if not on then
			self:rest()
		end
		for _, bowl in all do
			bowl.box.Visible = on
		end
	end
	function self:spots(): { Vector2 }
		local out = {}
		for i, bowl in all do
			out[i] = bowl.middle
		end
		return out
	end
	function self:close()
		gone = true
		carry = nil
	end
	return self
end

return Hands
