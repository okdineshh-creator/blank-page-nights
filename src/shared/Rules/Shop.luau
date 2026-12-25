--!strict
-- The sums behind the Robux shop: what an item does for this player, if it is worth selling to them, and handing it out.
-- Pure, so the screens can show exactly what the server will do.
local Config = require(script.Parent.Parent.Config)
local Content = require(script.Parent.Parent.Content)
local Types = require(script.Parent.Parent.Types)
local Boosts = require(script.Parent.Boosts)
local Economy = require(script.Parent.Economy)
local Heat = require(script.Parent.Heat)
local Levels = require(script.Parent.Levels)
local Parts = require(script.Parent.Parts)
local Power = require(script.Parent.Power)

type Item = Types.ShopItem

local Shop = {}

-- The clock an item winds up: "party" runs for the whole server, "power" for the buyer.
function Shop.clock(item: Item): string
	return if item.group == "server" then "party" else "power"
end

-- Power an item adds right away. minutes = as much as so many minutes of fighting; Catch Up lifts to the best level.
function Shop.adds(profile: any, item: Item): number
	local boosts = Boosts.of(profile)
	if item.id == "catchUp" then
		local goal = Levels.get(Levels.top(profile)).base * Config.Shop.catchUp
		return math.max(0, goal - Power.steady(profile, boosts))
	end
	local minutes: number? = (item :: any).minutes
	return if minutes then Economy.trained(profile, boosts, minutes * 60 * Economy.pace) else 0
end

-- The power this player would have after buying it.
function Shop.power(profile: any, item: Item): number
	return math.floor(Power.steady(profile) + Shop.adds(profile, item) + 0.5)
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
	if (item :: any).station then
		return true -- one more for every level, Rules/Yard says for which
	elseif (item :: any).heat then
		return profile.forges > 0 and (profile.forgeFree or 0) >= 0 -- one more adds its time, but nothing comes after forever
	elseif item.from and Levels.top(profile) < item.from then
		return false -- nobody pays for something that would do nothing on their level
	elseif item.limit and (profile.bought[item.id] or 0) >= item.limit then
		return false
	end
	if item.seconds and (profile.timers[Shop.clock(item)] or 0) + item.seconds > Config.Shop.longest then
		return false
	end
	return item.id ~= "catchUp" or Shop.power(profile, item) >= Power.steady(profile) * Config.Shop.catchUpLeast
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
	profile.bought[item.id] = (profile.bought[item.id] or 0) + 1
	if (item :: any).station then
		local give = Parts.fn("Yard", "give")
		if give then
			give(profile, item.id)
		end
		return
	end
	if (item :: any).heat then
		Heat.buy(profile)
		return
	end
	Economy.learn(profile, Boosts.of(profile), Shop.adds(profile, item))
	if item.seconds then
		local clock = Shop.clock(item)
		profile.timers[clock] = (profile.timers[clock] or 0) + item.seconds
	end
end

return Shop
