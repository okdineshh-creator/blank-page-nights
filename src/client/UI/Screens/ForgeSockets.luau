--!strict
-- The five sockets around the fire, and everything that happens to an emblem on its way: a finger carries it, a tap sends
-- it, two of them change places, a tap takes it out again. Places in here are pixels, counted from the corner of the layer.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Content = require(Shared:WaitForChild("Content"))
local Theme = require(Shared:WaitForChild("Theme"))
local Parts = script.Parent.Parent.Parts
local Burst = require(Parts.Burst)
local Button = require(Parts.Button)
local Drag = require(Parts.Drag)
local Emblem = require(Parts.Emblem)
local Fit = require(Parts.Fit)
local Link = require(Parts.Link)
local Make = require(Parts.Make)
local Motion = require(Parts.Motion)
local Piece = require(Parts.Piece)
local Plate = require(Parts.Plate)

local C = Theme.Color
local at = Fit.at
local MIDDLE, CENTRE = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5)
local SOCKETS = 5

local Sockets = {}

export type Mix = { [number]: string }
export type Place = { x: number, y: number, f: number, s: number }
-- what the scene around knows
export type Help = {
	enough: (string) -> boolean, -- is there one more emblem of this kind on the shelf
	home: (string) -> Vector2, -- where this kind lies on the shelf
	gain: (string) -> string, -- the luck one of them brings, in words
	took: () -> (), -- the shelf has to count again
	changed: (boolean) -> (), -- the dials have to move. true = because an emblem landed or left
	say: (string) -> (),
	hit: (string) -> (), -- one has just fallen into its socket
	touched: () -> (), -- the player knows how it works now
}
type Socket = { box: TextButton, grow: UIScale, ring: UIStroke, near: Frame, gem: Frame, seal: Frame?, middle: Vector2, landed: boolean }
type Carry = { id: string, from: number?, ghost: Frame, near: number?, last: Vector2 }

local function put(place: Vector2): UDim2
	return UDim2.fromOffset(place.X, place.Y)
end

-- the sockets are part of the ground, what flies is above everything on the layer. mix = what is in which socket, also
-- what is still on its way there. It belongs to the scene and stays when this is gone
function Sockets.new(layer: ScreenGui, ground: Frame, place: Place, fire: any, mix: Mix, help: Help): any
	local f = place.f
	local fireplace = Vector2.new(place.x, place.y) * Fit.unit
	local luck = Vector2.new(place.x + 34 * place.s, 50 * place.s) * Fit.unit
	local self: any = { shut = false } -- shut = the fire is lit, nothing can be moved any more
	local all: { Socket } = {}
	local carry: Carry? = nil
	local gone = false

	-- ───────────── what lies where ─────────────

	function self:free(): number?
		for i = 1, SOCKETS do
			if not mix[i] then
				return i
			end
		end
		return nil
	end
	-- only what has arrived. The dials show this
	function self:landed(): (Mix, number)
		local out: Mix, n = {}, 0
		for i, socket in all do
			if socket.landed then
				out[i] = mix[i]
				n += 1
			end
		end
		return out, n
	end

	local function empty(i: number)
		local socket = all[i]
		if socket.seal then
			socket.seal:Destroy()
			socket.seal = nil
		end
		mix[i], socket.landed, socket.gem.Visible = nil :: any, false, true
		fire:lay(i, nil)
	end

	-- the luck it brings flies up to the dial, and the dial jumps when it arrives
	local function rise(i: number, id: string)
		if Motion.calm() then
			help.changed(true)
			return
		end
		local label = Make.word(layer, "number", 25 * f, help.gain(id), C.easy, { AnchorPoint = MIDDLE, Position = put(all[i].middle), ZIndex = 22, Name = "Gain" })
		Make.outline(label, C.ink, 2)
		Motion.pop(label, 0.5, "quick")
		Link.sound("dial.fly")
		Motion.over(label, 0.32, { Position = put(luck) }, Enum.EasingStyle.Quad, Enum.EasingDirection.In, 0.06)
		task.delay(0.38, function()
			label:Destroy()
			if not gone then
				help.changed(true)
			end
		end)
	end

	-- quiet = it lay here before the scene opened, or it only changed its place
	local function land(i: number, quiet: boolean?)
		local socket, id = all[i], mix[i]
		local magic = Emblem.magic(id)
		socket.landed, socket.gem.Visible = true, false
		local seal: Frame
		if fire.drawn then
			seal = Emblem.draw(socket.box, id, 52 * f, CENTRE, { ZIndex = 3 }, true)
		else
			-- the real forge shows the piece itself, the screen only says its rank
			seal = Piece.rank(socket.box, Content.lootItem[id].rank, 24 * f, UDim2.fromScale(0.5, 1), { ZIndex = 3 })
		end
		socket.seal = seal
		fire:lay(i, id)
		if quiet then
			return
		end
		Motion.pop(seal, 1.8, "quick")
		Burst.sparks(layer, put(socket.middle), magic.light, { count = 14, reach = 78 * f, size = 10 * f, z = 12 })
		Burst.ring(layer, put(socket.middle), magic.main, 44 * f, 150 * f, 0.4, 11)
		local _, n = self:landed()
		Link.sound("emblem.set", { pitch = 1 + 0.06 * n })
		if n == SOCKETS then
			Link.sound("emblem.ring")
		end
		help.hit(id)
		rise(i, id)
	end

	-- ───────────── flying ─────────────

	local function fly(id: string, from: Vector2, to: Vector2, seconds: number, done: (() -> ())?)
		if Motion.calm() then
			if done then
				done()
			end
			return
		end
		local ghost = Emblem.draw(layer, id, 52 * f, put(from), { ZIndex = 20, Name = "Flying" })
		Motion.over(ghost, seconds, { Position = put(to) }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		task.delay(seconds, function()
			ghost:Destroy()
			if done and not gone then
				done()
			end
		end)
	end

	-- sends one from the shelf into a socket. From now on it counts as taken
	function self:send(id: string, i: number, wait: number?)
		mix[i] = id
		help.took()
		task.delay(wait or 0, function()
			if not gone and mix[i] == id then
				fly(id, help.home(id), all[i].middle, 0.2, function()
					if mix[i] == id and not all[i].landed then
						land(i)
					end
				end)
			end
		end)
	end
	function self:back(i: number)
		local id = mix[i]
		if id and all[i].landed then
			empty(i)
			Link.sound("emblem.back")
			fly(id, all[i].middle, help.home(id), 0.2)
			help.changed(true)
		end
	end
	-- shows what lies in the sockets, and gives back what the player does not have any more
	function self:settle(missing: (string) -> boolean)
		for i = SOCKETS, 1, -1 do
			if mix[i] and missing(mix[i]) then
				empty(i)
			elseif mix[i] and not all[i].landed then
				land(i, true)
			end
		end
	end

	-- ───────────── carrying ─────────────

	-- while an emblem is in the air the sockets open up, and the nearest one lights up
	local function mark(near: number?)
		for i, socket in all do
			local open = carry ~= nil
			socket.near.Visible = near == i
			socket.ring.Color = if near == i then C.white elseif open then C.goldPale else C.gold
			Motion.to(socket.grow, "quick", { Scale = if near == i then 1.22 elseif open then 1.07 else 1 })
		end
	end
	local function lift(id: string, from: number?, finger: Vector2): boolean
		if self.shut or not (from or help.enough(id)) then
			return false
		end
		help.touched()
		if from then
			empty(from)
		end
		local spot = finger - layer.AbsolutePosition
		local ghost = Emblem.draw(layer, id, 66 * f, put(spot), { ZIndex = 20, Name = "Carried" })
		local tag = Make.word(ghost, "number", 22 * f, help.gain(id), C.easy, { AnchorPoint = Vector2.new(0.5, 1), Position = at(0.5, 0, 0, -4 * f), ZIndex = 3, Name = "Tag" })
		Make.outline(tag, C.ink, 2)
		Motion.pop(ghost, 0.6, "quick")
		Link.sound("emblem.lift")
		carry = { id = id, from = from, ghost = ghost, near = nil, last = spot }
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
		local spot = finger - layer.AbsolutePosition
		mine.ghost.Position = put(spot)
		mine.ghost.Rotation = math.clamp(mine.ghost.Rotation * 0.7 + (spot.X - mine.last.X) * 0.7, -20, 20)
		mine.last = spot
		local near, reach = nil :: number?, 58 * f * Fit.unit
		for i, socket in all do
			local far = (socket.middle - spot).Magnitude
			if far < reach then
				near, reach = i, far
			end
		end
		-- over the fire itself it goes to the next empty socket
		if not near and (fireplace - spot).Magnitude < 62 * f * Fit.unit then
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
	local function drop(finger: Vector2)
		local mine = carry
		if not mine or gone then
			return
		end
		local spot = finger - layer.AbsolutePosition
		carry = nil
		mine.ghost:Destroy()
		mark(nil)
		local i = mine.near
		if not i or self.shut then
			Link.sound("emblem.back")
			fly(mine.id, spot, help.home(mine.id), 0.2)
			help.took()
			return
		end
		local other = mix[i]
		if other then
			empty(i)
			if mine.from then -- two emblems change places
				mix[mine.from] = other
				land(mine.from, true)
			else
				fly(other, all[i].middle, help.home(other), 0.2)
			end
		end
		mix[i] = mine.id
		help.took()
		land(i)
	end

	-- a tap does the same without dragging: into the next empty socket, or back on the shelf
	function self:hands(id: string): Drag.Hands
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
					help.say("All five sockets are full")
				end
			end,
			lift = function(finger)
				return lift(id, nil, finger)
			end,
			move = move, drop = drop,
		}
	end

	for i = 1, SOCKETS do
		local size, middle = 58 * f, fire:spot(i)
		local b = Button.bare(ground, at(0, size, 0, size), put(middle) - at(0, size / 2, 0, size / 2), function() end, nil, "")
		b.ZIndex, b.Name = 3, `Socket{i}`
		local base = Make.box(b, UDim2.fromScale(1, 1), nil, { BackgroundColor3 = C.ink, BackgroundTransparency = if fire.drawn then 0.1 else 0.55 })
		Make.round(base)
		local gem = Plate.gem(b, CENTRE, 13 * f, C.goldDeep, { ZIndex = 2 })
		if Motion.idle() then
			Motion.sway(gem, 0.8, { BackgroundColor3 = C.goldPale })
		end
		all[i] = {
			box = b, grow = Make.new("UIScale", b, { Name = "Pop" }), ring = Make.stroke(base, C.gold, 2.4 * f), gem = gem, seal = nil, middle = middle, landed = false,
			near = Make.glow(b, UDim2.fromScale(2.2, 2.2), CENTRE, C.goldPale, 0.9, { Visible = false, ZIndex = 0 }),
		}
		Motion.arrive(b, 0.12 + 0.05 * i)
		Drag.on(b, {
			tap = function()
				if not self.shut then
					self:back(i)
				end
			end,
			lift = function(finger)
				return if mix[i] and all[i].landed then lift(mix[i], i, finger) else false
			end,
			move = move, drop = drop,
		})
	end

	-- ───────────── lighting the fire ─────────────

	-- the first n sockets are locked, one more with every part of the hold
	function self:lock(n: number, loud: boolean)
		for i, socket in all do
			socket.ring.Color = if i <= n then C.white else C.gold
		end
		if loud and n > 0 then
			Motion.beat(all[n].box, 1.25)
			Burst.ring(layer, put(all[n].middle), C.goldPale, 50 * f, 110 * f, 0.3, 11)
			Link.sound("ui.note", { pitch = 0.8 + 0.12 * n })
		end
	end
	-- the emblems fall into the fire
	function self:melt()
		for i, socket in all do
			if socket.seal then
				socket.seal:Destroy()
				socket.seal = nil
				Link.sound("emblem.melt")
				fly(mix[i], socket.middle, fireplace, 0.16 + 0.03 * i)
			end
		end
	end
	function self:show(on: boolean)
		for i, socket in all do
			socket.box.Visible = on
			if on and socket.landed and not socket.seal then
				land(i, true)
			end
		end
	end
	function self:spots(): { Vector2 }
		local out = {}
		for i, socket in all do
			out[i] = socket.middle
		end
		return out
	end
	function self:close()
		gone = true
		carry = nil
	end
	return self
end

return Sockets
