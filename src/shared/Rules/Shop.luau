--!strict
-- The sums behind the Robux shop: what an item does for this player, if it is worth selling to them, and handing it out.
-- Pure, so the screens can show exactly what the server will do.
local Config = require(script.Parent.Parent.Config)
local Content = require(script.Parent.Parent.Content)
local Types = require(script.Parent.Parent.Types)
local Boosts = require(script.Parent.Boosts)
local Economy = require(script.Parent.Economy)
local Power = require(script.Parent.Power)

type Item = Types.ShopItem

local Shop = {}

-- The clock an item winds up: "party" runs for the whole server, "power" for the buyer.
function Shop.clock(item: Item): string
	return if item.group == "server" then "party" else "power"
end

local function wanted(profile: any): number
	local short = Economy.bestArea(profile).base * Config.Shop.catchUp / math.max(1, Power.steady(profile))
	local more = math.ceil(math.log(short) / math.log(Config.Power.perLevel))
	return math.clamp(profile.level + more, profile.level, math.max(profile.level, Config.Level.rebirth - 1))
end

-- The level this player would have after buying it.
function Shop.level(profile: any, item: Item): number
	if item.id == "catchUp" then
		return wanted(profile)
	end
	return math.min(Config.Level.max, profile.level + (item.levels or 0))
end

-- What the parts of a pack that this player does not own yet cost one by one.
function Shop.separate(profile: any, item: Item): number
	local sum = 0
	for _, id in item.gives or {} do
		sum += if Boosts.owns(profile, id) then 0 else Content.shopItem[id].price
	end
	return sum
end

-- Worth buying for this player? Never sells what they have, or what would do next to nothing.
function Shop.useful(profile: any, item: Item): boolean
	if item.kind == "pass" then
		return not Boosts.owns(profile, item.id)
			and (item.gives == nil or Shop.separate(profile, item) > item.price)
			and (item.id ~= "secondBeast" or not Boosts.perk(profile, "secondBeast"))
	end
	if item.limit and (profile.bought[item.id] or 0) >= item.limit then
		return false
	end
	if item.seconds and (profile.timers[Shop.clock(item)] or 0) + item.seconds > Config.Shop.longest then
		return false
	end
	if item.id == "catchUp" then
		return wanted(profile) - profile.level >= Config.Shop.catchUpLeast
	end
	return item.levels == nil or profile.level + item.levels <= Config.Level.max
end

-- Changes the save. The server calls this once for every payment.
function Shop.give(profile: any, item: Item)
	if item.kind == "pass" then
		profile.owned[item.id] = true
		for _, id in item.gives or {} do
			profile.owned[id] = true
		end
		return
	end
	profile.level = Shop.level(profile, item)
	if item.seconds then
		local clock = Shop.clock(item)
		profile.timers[clock] = (profile.timers[clock] or 0) + item.seconds
	end
	profile.bought[item.id] = (profile.bought[item.id] or 0) + 1
end

return Shop
