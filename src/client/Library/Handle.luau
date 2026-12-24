--!strict
-- What the screens hold while the forge is open (Library.forge). Every call tells the scene what the player's hand does;
-- the scene answers with weight, heat and sound. Places are pixels from the very top left corner of the screen, and they
-- stay the same as long as the screen keeps its size: the camera of the open forge stands still.
-- Calls that come while a show runs do nothing. After it the forge is there again, empty.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Shared
local Content = require(Shared.Content) :: any
local Try = require(Shared.Util.Try)
local Bits = require(script.Parent.Bits)
local Forge = require(script.Parent.Forge)
local Hearth = require(script.Parent.Hearth)
local Set = require(script.Parent.Set)

local V3 = Vector3.new

local Handle = {}
Handle.__index = Handle

export type Handle = typeof(setmetatable(
	{} :: {
		live: () -> any, -- the show of the open forge, nil while another one runs
		size: () -> (number, number), -- of the screen, in pixels
		done: () -> (), -- the player goes away
	},
	Handle
))

function Handle.new(live: () -> any, size: () -> (number, number), done: () -> ()): Handle
	return setmetatable({ live = live, size = size, done = done }, Handle)
end

local function thing(id: string?): Bits.Loot?
	local item = if id then Content.lootItem[id] else nil
	return if item then { id = id :: string, light = item.light } else nil
end
-- how much luck an emblem brings, 0 to 1: a scrap knocks, a gem shakes the hall
local function worth(id: string): number
	local Mix = Try.load(Shared:FindFirstChild("Rules"), "Mix")
	local ok, value = pcall(function()
		return (Mix :: any).worth(id)
	end)
	return if ok and type(value) == "number" then math.clamp(value, 0, 1) else 0.4
end
local function open(self: Handle): (any, Hearth.Open?)
	local show = self.live()
	return show, if show then show.work.open else nil
end

local function onScreen(self: Handle, p: Vector3): Vector2
	local w, h = self.size()
	local x, y = Forge.spot(Forge.open(w / h), w, h, p)
	return Vector2.new(x, y)
end
-- the middle of bowl 1 to 5, from the left, or of the "mould"
function Handle.spot(self: Handle, place: number | string): Vector2
	return onScreen(self, if type(place) == "number" then Set.bowl(place) + V3(0, 0.8, 0) else V3(0, 4.7, 0))
end
-- the middle of place 1 to 6 on the ledge, from the left
function Handle.shelfSpot(self: Handle, n: number): Vector2
	return onScreen(self, Set.slot(n) + V3(0, 1.1, 0))
end
-- true while it is on screen and listens
function Handle.alive(self: Handle): boolean
	return self.live() ~= nil
end

-- The very first forge: bowls 1 to 4, on the fifth lies a lid of stone. From the first emblem on the fire burns in the
-- element of the player's grimoire, whatever lies in the bowls, so lean() changes nothing here
function Handle.first(self: Handle, element: string)
	local show = open(self)
	if show then
		show.work.bowls, show.work.own = 4, element
	end
end
-- a bowl that is open, or nil
local function bowl(show: any, i: number?): number?
	return if i and i <= show.work.bowls then i else nil
end

-- What lies on the ledge: up to six { id =, n = }. n = 0 is drawn dark, a hole in the list stays empty
function Handle.shelf(self: Handle, list: { [number]: { id: string, n: number } })
	local show, o = open(self)
	if not o then
		return
	end
	for n = 1, 6 do
		local entry, old = list[n], o.shelf[n]
		local new = thing(if entry then entry.id else nil)
		if not new then
			o.shelf[n] = nil
		elseif old and old.thing.id == new.id then
			old.n = entry.n
		else
			o.shelf[n] = { thing = new, n = entry.n, at = show.clock + 0.035 * n }
		end
	end
end

-- takes a piece from the ledge, or out of a bowl, and hangs it under the finger
function Handle.lift(self: Handle, n: number)
	local show, o = open(self)
	local slot = if o then o.shelf[n] else nil
	if slot then
		Hearth.lift(show, slot.thing, worth(slot.thing.id), Set.slot(n) + V3(0, 1.15, 0))
	end
end
function Handle.take(self: Handle, i: number)
	local show, o = open(self)
	local bowl = if o then o.bowls[i] else nil
	if o and bowl then
		o.bowls[i] = nil
		Hearth.lift(show, bowl.thing, bowl.worth, Set.bowl(i) + V3(0, 0.95, 0))
	end
end
-- the finger is here
function Handle.move(self: Handle, spot: Vector2)
	local _, o = open(self)
	if o and o.hand then
		local w, h = self.size()
		o.hand.want = Forge.reach(Forge.open(w / h), w, h, spot.X, spot.Y, Hearth.High)
	end
end
-- the bowl it would fall into, or nil
function Handle.near(self: Handle, i: number?)
	local show = open(self)
	if show then
		Hearth.near(show, bowl(show, i))
	end
end
-- lets go: into a bowl, or back to the ledge. Returns the seconds until it hits
function Handle.drop(self: Handle, i: number?): number
	local show = open(self)
	return if show then Hearth.drop(show, bowl(show, i)) else 0
end
-- Puts an emblem into a bowl without a finger, or takes it out (nil). Returns the seconds until it hits
function Handle.lay(self: Handle, i: number, id: string?): number
	local show = open(self)
	return if show and bowl(show, i) then Hearth.lay(show, i, thing(id), if id then worth(id) else 0) else 0
end

-- the element it leans to: the colour of the fire
function Handle.lean(self: Handle, id: string?)
	local show = open(self)
	if show and not show.work.own then
		Forge.lean(show.work, id)
	end
end
-- how high the fire burns, 0 to 1
function Handle.heat(self: Handle, x: number)
	local show = open(self)
	if show then
		show.work.want = math.clamp(x, 0, 1.1)
	end
end
-- how far the gold button is held down, 0 to 1. At 1 all five are in the mould, back at 0 they lie in their bowls again
function Handle.strain(self: Handle, x: number)
	local _, o = open(self)
	if o then
		o.hold = math.clamp(x, 0, 1)
	end
end
-- which neighbours belong together: list[i] = bowl i and the next one, 5 = the last and the first
function Handle.links(self: Handle, list: { boolean })
	local show, o = open(self)
	if o then
		for i = 1, 5 do
			o.links[i] = if list[i] then o.links[i] or show.clock else nil
		end
	end
end

-- strokes of ink, then the lobby is back. While a show runs it only remembers it
function Handle.close(self: Handle)
	self.done()
end

return Handle
