--!strict
-- The forge on the server: devils by chance (the code calls them beasts), grimoires and power-ups for sure, stars for beasts, and the luck that
-- players earn. The chances come from Rules/Forge, the same list the player has just seen.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Config = require(Shared.Config)
local Content = require(Shared.Content)
local Grind = require(Shared.Content.Grind)
local LootRules = require(Shared.Rules.Loot)
local Rules = require(Shared.Rules.Forge)
local Flags = require(script.Parent.Flags)
local Link = require(script.Parent.Link)
local Pay = require(script.Parent.Pay)
local People = require(script.Parent.People)
local Profiles = require(script.Parent.Profiles)
local Runs = require(script.Parent.Runs)
local Shop = require(script.Parent.Shop)
local View = require(script.Parent.View)

type Person = People.Person
type Item = { [string]: any }

local Forge = {}
local FULL = 100 -- the Ultra Luck bar

-- How many Ultra Lucks from now a great devil comes for sure, 1 = with the next one.
local function sureIn(profile: any): number
	return Grind.Beast.ultraSure - profile.ultraDry
end

-- Points for the Ultra Luck bar. A full bar is one Ultra Luck to keep.
local function fill(person: Person, points: number)
	local profile = person.profile :: any
	profile.ultraBar += points
	while profile.ultraBar >= FULL do
		profile.ultraBar -= FULL
		profile.ultra += 1
		Link.toast(person.player, "The bar is full. You earned an Ultra Luck!", "good")
	end
end

local function order(rank: string): number
	return Content.rank[rank].order
end

-- Gives a beast. One you already have rises to the better rank, or gets a star, or fills the Ultra Luck bar.
local function giveBeast(person: Person, got: Rules.Outcome): Item
	local profile = person.profile :: any
	local item: Item = { kind = "beast", id = got.id, rank = got.rank, devil = got.devil, isNew = false, star = 0 }
	local own = profile.beasts[got.id]
	if not own then
		own = { star = 0, aspect = if Pay.rng() < Config.Vessel.burning then "burning" else "bright", rank = got.rank }
		profile.beasts[got.id] = own
		item.isNew = true
		Pay.seen(profile, got.id)
		-- a stronger beast walks beside you at once, like a better book
		local held = profile.beasts[profile.beast]
		if not held or LootRules.beastShare(got.id, own) > LootRules.beastShare(profile.beast, held) then
			profile.beast = got.id
		end
	elseif order(got.rank) > order(own.rank) then
		item.from = own.rank
		own.rank = got.rank
	elseif own.star < Config.Beast.maxStar then
		own.star += 1
	else
		item.ultra = Grind.Beast.barExtra
		fill(person, Grind.Beast.barExtra)
	end
	item.star, item.aspect = own.star, own.aspect
	return item
end

local function take(profile: any, cost: LootRules.List)
	for id, n in cost do
		LootRules.add(profile.loot, id, -n)
	end
end

-- Everybody in the lobby sees the fire in the colour of the rank, and a really good beast is news for the whole server.
local function news(person: Person, items: { Item })
	local best: Item? = nil
	for _, item in items do
		if item.kind == "beast" and (not best or order(item.rank) > order(best.rank) or item.devil) then
			best = item
		end
	end
	if not best then
		return
	end
	local name = Content.beast[best.id].name
	for _, other in People.all() do
		if other ~= person then
			if Runs.inLobby(other) then
				Link.send(other.player, "Run", { { name = "forged", fields = { by = person.player.DisplayName, id = best.id, rank = best.rank, devil = best.devil } } })
			end
			if best.devil then
				Link.toast(other.player, `{person.player.DisplayName} forged a great devil: {name}!`, "good")
			elseif order(best.rank) >= order("S") then
				Link.toast(other.player, `{person.player.DisplayName} forged {name}, rank {best.rank}!`, "good")
			end
		end
	end
end

local function beasts(person: Person, recipe: any, cost: LootRules.List, times: number, charm: string?, paid: boolean)
	local profile = person.profile :: any
	local first = profile.forges == 0
	if charm and not Rules.spend(profile, charm, times, paid) then
		return
	end
	take(profile, cost)
	local before = sureIn(profile)
	local luck = Rules.luck(profile, person.boosts)
	local items: { Item } = {}
	for _ = 1, times do
		local got = Rules.pick(Rules.odds(profile, recipe.id, charm, luck), Pay.rng())
		profile.forges += 1
		if got.devil then
			profile.ultraDry = 0
		elseif charm == "ultra" then
			profile.ultraDry += 1
		end
		table.insert(items, giveBeast(person, got))
		if got.book then
			table.insert(items, Pay.book(person.profile, got.book))
		end
		fill(person, Grind.Beast.bar[recipe.rank])
	end
	Link.send(person.player, "Reveal", {
		source = "forge", luck = charm or "none", sure = if charm == "ultra" then "S" elseif first then "D" else nil,
		loot = LootRules.rows(cost), items = items, aspect = items[1].aspect, first = if first then true else nil,
		before = if charm == "ultra" then before else nil, pity = if charm == "ultra" then sureIn(profile) else nil,
		again = if Rules.can(profile, recipe.id, times, charm, paid) then { recipe = recipe.id, count = times, charm = charm } else nil,
	})
	news(person, items)
end

-- times: only beasts can be forged several at once. word: "none", "lucky" or "ultra"
local function make(person: Person, id: string, times: number, word: string?)
	local profile = person.profile :: any
	local recipe = Content.recipe[id]
	local charm = if word == "none" then nil else word
	if not recipe or (charm and charm ~= "lucky" and charm ~= "ultra") then
		return
	elseif not Flags.on("forge") then
		Link.toast(person.player, "The forge is cold right now", "bad")
		return
	elseif not Runs.inLobby(person) then
		Link.toast(person.player, "The forge is in the lobby", "bad")
		return
	end
	local paid = Shop.random(person.player)
	times = if recipe.kind == "beast" then math.max(1, math.min(times, Rules.most(profile, id, charm, paid))) else 1
	local ok, why = Rules.can(profile, id, times, charm, paid)
	local cost = if ok then Rules.cost(profile, id, times) else nil
	if not cost then
		Link.toast(person.player, why or "Not yet", "bad")
		return
	end
	if recipe.kind == "beast" then
		beasts(person, recipe, cost, times, charm, paid)
	else
		profile.ink -= Rules.ink(profile, id)
		take(profile, cost)
		if recipe.book then
			local item = Pay.book(person.profile, recipe.book)
			Link.send(person.player, "Reveal", { source = "forge", loot = LootRules.rows(cost), items = { item } })
		else
			profile.ups[id] = LootRules.level(profile, id) + 1
			if recipe.charm then
				profile[recipe.charm] += 1
			end
		end
	end
	People.changed(person)
	Profiles.soon(person.player)
end

local function enhance(person: Person, id: string)
	local profile = person.profile :: any
	local needs = if Flags.on("forge") and Runs.inLobby(person) then Rules.starNeeds(profile, id) else nil
	if not needs then
		return
	end
	local cost = LootRules.cover(profile.loot, needs)
	if not cost then
		Link.toast(person.player, "Not enough loot", "bad")
		return
	end
	take(profile, cost)
	profile.beasts[id].star += 1
	People.changed(person)
	Profiles.soon(person.player)
end

-- Every rebirth brings an Ultra Luck.
local function reborn(person: Person)
	local profile = person.profile :: any
	local n = (profile.rebirths - profile.ultraFrom) * Grind.Luck.rebirth
	if n > 0 then
		profile.ultraFrom = profile.rebirths
		profile.ultra += n
		Link.toast(person.player, if n == 1 then "Your rebirth brought an Ultra Luck!" else `Your rebirths brought {n} Ultra Lucks!`, "good")
		View.push(person)
	end
end

function Forge.start()
	local function on(name: string, fn: (Person, ...any) -> ())
		Link.on(name, function(player, ...)
			local person = People.get(player)
			if person then
				fn(person, ...)
			end
		end)
	end
	on("Forge", make)
	on("Enhance", enhance)
	People.onJoin(reborn)
	People.onChange(reborn)
	-- a beaten wild beast leaves a drop of Lucky Ink
	Runs.onWin(function(person, _area, info)
		if info.kind == "wild" then
			(person.profile :: any).lucky += 1
			fill(person, Grind.Beast.barWild)
			Link.toast(person.player, "The beast left you one Lucky Ink", "good")
		end
	end)
	View.extra(function(person, out)
		local profile = person.profile :: any
		local paid = Shop.random(person.player)
		out.luck = Rules.luck(profile, person.boosts)
		out.luckFrom = Rules.luckFrom(profile, person.boosts)
		out.paidLuck = paid
		out.lucky, out.ultra = Rules.charms(profile, "lucky", paid), Rules.charms(profile, "ultra", paid)
	end)
end

return Forge
