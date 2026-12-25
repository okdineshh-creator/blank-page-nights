--!strict
-- The stations of Power Level Grinding, as the screens need them: one by its spot in the world or by its id, its colours,
-- the few words on its sign, and what turns up there. All numbers come from Rules/Yard and Rules/Loot.
local Players = game:GetService("Players")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Content = require(Shared:WaitForChild("Content"))
local Theme = require(Shared:WaitForChild("Theme"))
local Rules = Shared:WaitForChild("Rules")
local Levels = require(Rules:WaitForChild("Levels"))
local Loot = require(Rules:WaitForChild("Loot"))
local Yard = require(Rules:WaitForChild("Yard"))
local Fmt = require(Shared:WaitForChild("Util"):WaitForChild("Fmt"))
local Link = require(script.Parent.Link)
local Price = require(script.Parent.Price)

local C, E = Theme.Color, Content.element

export type Row = Yard.Station
export type Look = { color: Color3, magic: any, name: string? }
export type Find = { rank: string, units: number }

local Posts = {}

local IRON = { main = E.frost.deep:Lerp(C.textQuiet, 0.45), light = E.frost.main, deep = C.night:Lerp(E.frost.deep, 0.4) }
local SILVER = { main = E.frost.main:Lerp(C.oldPage, 0.4), light = C.white, deep = E.frost.deep:Lerp(C.textQuiet, 0.4) }
local RUBY = { main = C.danger, light = E.glass.light, deep = C.danger:Lerp(C.ink, 0.5) }
-- a station without a name of its own is called after what stands on it
local LOOK: { [string]: Look } = {
	free = { color = C.goldPale, magic = E.earth }, rebirth = { color = E.storm.light, magic = E.storm },
	robux10 = { color = IRON.light, magic = IRON, name = "Iron station" }, robux20 = { color = SILVER.light, magic = SILVER, name = "Silver station" },
	robux30 = { color = C.danger:Lerp(C.white, 0.35), magic = RUBY, name = "Ruby station" }, premium = { color = C.gold, magic = E.sound, name = "Golden station" },
}
function Posts.look(row: Row): Look
	return LOOK[row.kind] or LOOK.free
end
function Posts.name(row: Row): string
	return Posts.look(row).name or row.target.name
end
-- the number on the sign: "20x"
function Posts.times(row: Row): string
	return Fmt.number(row.times) .. "x"
end

-- which levels the player looks at, nil = the newest ones
local function round(): any
	return Players.LocalPlayer:GetAttribute("Courts")
end
-- every station the player has reached
function Posts.all(view: any): { Row }
	local list: { Row } = {}
	for _, row in Yard.stations(view, round()) do
		if Yard.seen(view, row) then
			table.insert(list, row)
		end
	end
	return list
end
function Posts.get(view: any, id: string): Row?
	return Yard.get(view, id)
end
-- the station that stands on a spot for this player
function Posts.at(view: any, spot: string): Row?
	return Yard.at(view, spot, round())
end

function Posts.using(view: any, row: Row): boolean
	return view.training ~= nil and view.training.target == row.id
end
-- can it be bought now? Its level has to be open, and Roblox has to know the item
function Posts.sells(view: any, row: Row): boolean
	return row.item ~= nil and not row.owned and row.level <= Levels.top(view) and view.sale ~= nil and view.sale[row.item] == true
end

-- the word on the sign over a station: free, its price, yours, what it waits for, or what it earns you now
function Posts.tag(view: any, row: Row): (string, Color3)
	if Posts.using(view, row) then
		return Posts.state(view, row)
	elseif row.open then
		return if row.price then "Yours" elseif row.kind == "rebirth" then `Rebirth {row.rebirth}` else "Free", if row.price then C.gold else C.easy
	elseif row.price then
		return if Posts.sells(view, row) then Price.word(row.price) else `{row.price} Robux`, C.white
	end
	return row.need, C.oldPage
end

-- the short word below the number, and its colour: what it earns now, what it costs, or what it waits for. "" = go in
function Posts.state(view: any, row: Row): (string, Color3)
	if Posts.using(view, row) then
		return `+{Fmt.number(view.training.rate or 0)} a minute`, C.gold
	elseif row.open then
		return if row.price then "Yours" else "", C.gold
	elseif Posts.sells(view, row) then
		return Price.word(row.price :: number), C.white
	elseif row.price and row.level <= Levels.top(view) then
		return "Not for sale yet", C.oldPage
	end
	return row.need, C.oldPage
end

-- What turns up there, the best first, and the level it is from. Where Roblox does not allow chances that Robux make
-- better, a bought station finds what a free one does
function Posts.finds(view: any, row: Row): ({ Find }, number)
	local level = if row.level > 0 then row.level else Levels.top(view)
	local list = Loot.foundOdds(level, if row.price and view.paidLuck == true then row.kind else "free")
	table.sort(list, function(a, b)
		return Content.rank[a.rank].order > Content.rank[b.rank].order
	end)
	return list, level
end

-- what a walk-up does: starts or stops a station you may use, else opens the page that says what it needs
function Posts.use(api: any, spot: string)
	local view = Link.State and Link.State.view
	local row = if view then Posts.at(view, spot) else nil
	if not view or not row then
		return
	elseif Posts.using(view, row) then
		Link.call(Link.Actions, "ask", "Train", "", "")
	elseif row.open then
		Link.sound("ui.perfect")
		Link.call(Link.Actions, "ask", "Train", row.id, "")
	else
		api.open("train", row.id)
	end
end

return Posts
