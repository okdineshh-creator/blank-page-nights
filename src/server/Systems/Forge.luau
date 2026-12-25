--!strict
-- The forge on the server: beasts from five emblems (the very first one from four), three in a row and then it has to cool
-- down, grimoires and power-ups, stars for beasts, and the luck that players earn. What comes out follows from Rules/Mix,
-- the same list the player has just seen. The beast is decided when the emblems go in; working the forge by hand comes
-- after that and only makes it stronger.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Config = require(Shared.Config)
local Content = require(Shared.Content)
local Grind = require(Shared.Content.Grind)
local Heat = require(Shared.Rules.Heat)
local Levels = require(Shared.Rules.Levels)
local LootRules = require(Shared.Rules.Loot)
local Luck = require(Shared.Rules.Luck)
local Mix = require(Shared.Rules.Mix)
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
type Work = { id: number, till: number, factor: number, beasts: { string } }

local Forge = {}
local FULL = 100 -- the Ultra Luck bar
local works: { [Person]: Work } = setmetatable({}, { __mode = "k" }) :: any -- the forge that still waits for the player's hands
local last = 0

-- Points for the Ultra Luck bar. A full bar is one Ultra Luck to keep.
local function fill(person: Person, points: number)
	local profile = person.profile :: any
	local bar = profile.ultraBar + points
	local n = bar // FULL
	profile.ultraBar = bar - n * FULL
	if n > 0 then
		profile.ultra += n
		Link.toast(person.player, `The bar is full. You earned {if n == 1 then "an Ultra Luck" else `{n} Ultra Lucks`}!`, "good")
	end
end

local function order(rank: string): number
	return Content.rank[rank].order
end

-- Gives a beast. One you already have rises to the better rank, or gets a star, or fills the Ultra Luck bar, and it
-- keeps the better forge factor and the higher level.
-- got: { id, rank, devil? }. Also for the beasts that follow a player home, see Tiers
-- beyond: made beyond the row that fills the bar, see Heat.use
function Forge.give(person: Person, got: { id: string, rank: string, devil: boolean? }, factor: number, level: number, beyond: boolean?): Item
	local profile = person.profile :: any
	local item: Item = { kind = "beast", id = got.id, rank = got.rank, devil = got.devil, isNew = false, star = 0 }
	local own = profile.beasts[got.id]
	if not own then
		own = { star = 0, aspect = if Pay.rng() < Config.Vessel.burning then "burning" else "bright", rank = got.rank, level = level }
		profile.beasts[got.id] = own
		item.isNew = true
		Pay.seen(profile, got.id)
		-- a stronger beast walks beside you at once, like a better book
		local held = profile.beasts[profile.beast]
		if not held or LootRules.beastShare(got.id, own) > LootRules.beastShare(profile.beast, held) then
			profile.beast = got.id
		end
	elseif order(got.rank) > order(LootRules.rankOf(got.id, own)) then
		item.from = LootRules.rankOf(got.id, own)
		own.rank = got.rank
	elseif own.star < Config.Beast.maxStar then
		own.star += 1
	elseif not beyond then
		item.ultra = Grind.Beast.barExtra
		fill(person, Grind.Beast.barExtra)
	end
	own.factor, own.level = math.max(own.factor or 1, factor), math.max(own.level or 1, level)
	item.star, item.aspect, item.factor, item.level = own.star, own.aspect, own.factor, own.level
	return item
end

local function take(profile: any, cost: LootRules.List)
	for id, n in cost do
		LootRules.add(profile.loot, id, -n)
	end
end

-- Everybody in the lobby sees the fire in the colour of the rank, and a really good beast is news for the whole server.
-- Which devil it was stays the secret of its owner: nobody else is told its name.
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
	local who, devil = person.player.DisplayName, best.devil
	for _, other in People.all() do
		if other ~= person then
			if Runs.inLobby(other) then
				Link.send(other.player, "Run", { { name = "forged", fields = { by = who, id = if devil then nil else best.id, rank = best.rank, devil = devil } } })
			end
			if devil then
				Link.toast(other.player, `{who} forged a devil!`, "good")
			elseif order(best.rank) >= order("S") then
				Link.toast(other.player, `{who} forged {Content.beast[best.id].name}, rank {best.rank}!`, "good")
			end
		end
	end
end

local function beasts(person: Person, mix: Mix.Mix, times: number, charm: string?, paid: boolean)
	local profile = person.profile :: any
	local first = profile.forges == 0
	if charm and not Rules.spend(profile, charm, times, paid) then
		return
	end
	local counted = if first then times else Heat.use(profile, times) -- these fill the Ultra Luck bar
	local loot = {}
	for i, id in mix do -- in the order of the sockets
		loot[i] = { id = id, n = Mix.pieces(profile, id) * times }
	end
	for _, row in loot do
		LootRules.add(profile.loot, row.id, -row.n)
	end
	local luck, factor, lean = Rules.luck(profile, person.boosts), Mix.factor(mix), Mix.toward(mix, profile)
	local level = Mix.level(mix) or Levels.top(profile) -- five Devil Emblems work on your best level
	local inked = not first and Mix.devilOpen(profile, mix) -- Devil Ink is never used up where no devil can come
	local skip = paid and Heat.free(profile)
	local items: { Item }, ids: { string } = {}, {}
	for n = 1, times do
		local ink = inked and Rules.spend(profile, "devil", 1, paid) -- Devil Ink from the shop, while there is some
		local got = Mix.pick(Mix.odds(profile, mix, charm, luck, ink, nil, skip), Pay.rng())
		profile.forges += 1
		ids[n] = got.id
		table.insert(items, Forge.give(person, got :: any, factor, level, n > counted))
		if got.book then
			table.insert(items, Pay.book(person.profile, got.book))
		end
		for _, id in if n <= counted then mix else {} do
			fill(person, Grind.Beast.bar[Content.lootItem[id].rank] / Grind.Forge.sockets)
		end
	end
	local more = math.min(times, Mix.most(profile, mix, charm, paid)) -- as many as that once more, if the forge stays hot
	last += 1
	works[person] = { id = last, till = os.clock() + Grind.Forge.wait, factor = factor, beasts = ids }
	Link.send(person.player, "Reveal", {
		source = "forge", luck = charm or "none", sure = if charm == "ultra" then "S" elseif first then Grind.First.rank else nil,
		loot = loot, lean = lean, factor = factor, level = level, work = { id = last, most = Grind.Forge.work },
		items = items, aspect = items[1].aspect, first = if first then true else nil,
		again = if more > 0 and Mix.can(profile, mix, more, charm, paid) then { recipe = mix, count = more, charm = charm } else nil,
	})
	news(person, items)
end

-- How well the player worked the forge by hand, 0 to 100. It counts once, for everything that came out of that forge.
local function work(person: Person, id: number, points: number)
	local done = works[person]
	if not done or done.id ~= id or os.clock() > done.till then
		return
	end
	works[person] = nil
	for _, beast in done.beasts do
		local own = (person.profile :: any).beasts[beast]
		if own then
			own.factor = math.max(own.factor or 1, done.factor + Mix.worked(points))
		end
	end
	People.changed(person)
	Profiles.soon(person.player)
end

-- Books, power-ups and charms: always the same thing for the same price.
local function craft(person: Person, recipe: any)
	local profile = person.profile :: any
	local cost = Rules.cost(profile, recipe.id) :: LootRules.List
	profile.ink -= Rules.ink(profile, recipe.id)
	take(profile, cost)
	if recipe.book then
		local item = Pay.book(person.profile, recipe.book)
		Link.send(person.player, "Reveal", { source = "forge", loot = LootRules.rows(cost), items = { item } })
		return
	end
	profile.ups[recipe.id] = LootRules.level(profile, recipe.id) + 1
	if recipe.charm then
		profile[recipe.charm] += 1
	end
end

-- what: a recipe, or the five emblems for a beast. times: only beasts can be forged several at once.
-- word: "none", "lucky" or "ultra"
local function make(person: Person, what: any, times: number, word: string?)
	local profile = person.profile :: any
	profile.forgeAt = if Flags.on("forgeRest") then profile.forgeAt else 0 -- the live switch: no more waiting
	local recipe: any = if type(what) == "string" then Content.recipe[what] else nil
	local mix: Mix.Mix? = if type(what) == "table" then what elseif recipe and recipe.kind == "beast" then Mix.same(recipe.rank, profile) else nil
	local charm = if word == "none" then nil else word
	if not (recipe or mix) or (charm and charm ~= "lucky" and charm ~= "ultra") then
		return
	elseif not Flags.on("forge") then
		Link.toast(person.player, "The forge is cold right now", "bad")
		return
	elseif not Runs.inLobby(person) then
		Link.toast(person.player, "The forge is in the lobby", "bad")
		return
	end
	local paid = Shop.random(person.player)
	local ok, why
	if not mix then
		ok, why = Rules.can(profile, what, 1, charm, paid)
	elseif not Mix.full(mix, profile) then
		return -- no screen of ours sends that
	else
		times = math.max(1, math.min(times, Mix.most(profile, mix, charm, paid)))
		ok, why = Mix.can(profile, mix, times, charm, paid)
	end
	if not ok then
		Link.toast(person.player, why or "Not yet", "bad")
		return
	end
	if mix then
		beasts(person, mix, times, charm, paid)
	else
		craft(person, recipe)
	end
	People.changed(person)
	Profiles.soon(person.player)
end

local function enhance(person: Person, id: string)
	local profile = person.profile :: any
	if not Flags.on("forge") or not Runs.inLobby(person) then
		return
	end
	local cost, _, needs = Rules.starCost(profile, id)
	if not cost then
		if needs then
			Link.toast(person.player, "Not enough loot", "bad")
		end
		return
	end
	take(profile, cost)
	profile.beasts[id].star += 1
	People.changed(person)
	Profiles.soon(person.player)
end

-- The first rebirth brings an Ultra Luck, every later one a part of it.
local function reborn(person: Person)
	local profile = person.profile :: any
	local points = 0
	for n = profile.ultraFrom + 1, profile.rebirths do
		points += Luck.reborn(n)
	end
	if points > 0 then
		profile.ultraFrom = profile.rebirths
		fill(person, points)
		View.push(person)
	end
end

-- A devil brings its own grimoire. Whoever forged one before that book was written gets it the next time they come in.
local function owed(person: Person)
	local profile = person.profile
	for devil, book in Grind.Beast.books do
		if profile.beasts[devil] and not profile.books[book] then
			Pay.book(profile, book)
			Link.toast(person.player, `{Content.beast[devil].name} brought you its grimoire, {Content.book[book].name}!`, "good")
		end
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
	on("ForgeWork", work)
	on("Enhance", enhance)
	People.onJoin(reborn)
	People.onJoin(owed)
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
		for _, charm in { "lucky", "ultra", "devil" } do
			out[charm] = Rules.charms(profile, charm, paid)
		end
		if not Flags.on("forgeRest") then
			out.forgeAt = 0
		end
		out.forgeLeft = math.min(Grind.Heat.row, (Heat.left(out)))
	end)
end

return Forge
