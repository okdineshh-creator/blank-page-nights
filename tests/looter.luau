--!nocheck
-- A pretend player for the long pace tests: picks up what enemies leave, goes home when the bag is full, forges beasts
-- from all of it, Ultra Luck as soon as there is one, sells what is too little for a beast on an old level, and buys the
-- cheapest skill as long as there is ink. Some beasts follow it home after a boss, once every tier has a finished one.
-- Only the game's own rules are used, no server. tests/grind uses it, and tests/weeks can. The bot in tests/bot asks
-- it what to make next and lets the server do it.
--   local looter = Looter.new(sim, profile, rng)
--   looter:round(level, row, bonus)     after every won round. row = one entry of area.rounds. true = the bag is full
--   looter:home(ink)                    back in the lobby. ink = the share of the player's ink it may spend, 0 to 1
--   looter:reborn()                     after a rebirth: what it brings to the Ultra Luck bar
--   looter.said = function(what)        "beast", "ultra", "devil", a rank or a tier, each time it happens
--   looter:plan()                       the next beast it would forge: five emblems, how many, "ultra" "lucky" or nil
--   looter:power(ink)                   the cheapest skill for this much ink, nil if there is none
--   looter.now = seconds                a clock, for what needs a rest in between: beasts that follow, Devil Emblems, the forge
--   looter.share = 0 to 1               how much of its loot an enemy leaves, for a player far too strong for the level
local Looter = {}
Looter.__index = Looter

function Looter.new(sim, profile, rng)
	local function shared(name)
		return sim:need("ReplicatedStorage/Shared/" .. name)
	end
	local self = setmetatable({}, Looter)
	self.Config, self.Content = shared("Config"), shared("Content")
	self.Loot, self.Forge, self.Mix, self.Tiers = shared("Rules/Loot"), shared("Rules/Forge"), shared("Rules/Mix"), shared("Rules/Tiers")
	self.Heat, self.Rounds, self.Luck = shared("Rules/Heat"), shared("Rules/Rounds"), shared("Rules/Luck")
	self.p, self.rng = profile, rng
	self.pieces = 0
	self.made, self.ultras = {}, 0
	self.tame = {} -- tier -> how many followed this player
	self.said = function() end
	return self
end

function Looter:boosts()
	local b = { might = 1, life = 1, timesInk = 1, timesGain = 1, luck = 0, torn = 0, ink = 0 }
	self.Loot.boost(self.p, b)
	return b
end

function Looter:full()
	return self.Loot.count(self.p.bag) >= self.Loot.room(self.p)
end

-- Who stands there, and how much loot each of them leaves: a few strong ones as much as a crowd, see Rounds.few.
local function foes(self, row)
	if row.kind ~= "wave" then
		return { { kind = "boss", captain = row.kind == "captain", content = row.boss } }, 1
	end
	local out = {}
	for id, n in row.knights do
		for _ = 1, n do
			table.insert(out, { kind = "knight", role = self.Content.knight[id].role, content = id })
		end
	end
	return out, (self.Rounds.few(#out))
end

function Looter:round(level, row, bonus)
	local Loot, bag = self.Loot, self.p.bag
	local boosts = self:boosts()
	local list, worth = foes(self, row)
	for _, foe in list do
		self.p.kills += 1
		local share = (self.share or 1) * worth
		for _, item in Loot.drops(level, foe, bonus, boosts, self.rng, share, self.now and Loot.devilRests(self.p, self.now)) do
			if item == Loot.Devil then
				self.p.devilAt = self.now or 0
				self.said("emblem")
			end
			self.pieces += 1
			local worst = if self:full() then Loot.worst(bag) else nil
			if worst and Loot.value(worst) >= Loot.value(item) then
				continue
			elseif worst then
				Loot.add(bag, worst, -1)
			end
			Loot.add(bag, item, 1)
		end
		if foe.kind == "boss" then
			self:follow(Loot.who(foe))
		end
	end
	return self:full()
end

-- A boss has fallen: does a beast follow? The same as server/Systems/Tiers.
function Looter:follow(who)
	if self.now and self.Tiers.wait(self.p, self.now) > 0 then
		return
	end
	local id = self.Tiers.roll(who, self.rng, who == "captain" and self.p.follows == 0)
	if id then
		self.p.followAt = self.now or 0
		local tier = self.Content.beast[id].tier
		self.p.follows += 1
		self.tame[tier] = (self.tame[tier] or 0) + 1
		self:keep({ id = id, rank = self.Content.beast[id].rank }, 1)
		self.said(tier)
	end
end

function Looter:fill(points)
	self.p.ultraBar += points
	while self.p.ultraBar >= 100 do
		self.p.ultraBar -= 100
		self.p.ultra += 1
		self.ultras += 1
		self.said("ultra")
	end
end

function Looter:reborn()
	self:fill(self.Luck.reborn(self.p.rebirths))
end

function Looter:pay(cost)
	for id, n in cost do
		self.Loot.add(self.p.loot, id, -n)
	end
end

-- The same as giveBeast on the server, without the messages.
function Looter:keep(got, factor, beyond)
	local own, order = self.p.beasts[got.id], self.Content.rank[got.rank].order
	if not own then
		own = { star = 0, rank = got.rank, aspect = "bright" }
		self.p.beasts[got.id] = own
	elseif order > self.Content.rank[own.rank].order then
		own.rank = got.rank
	elseif own.star < self.Config.Beast.maxStar then
		own.star += 1
	elseif not beyond then
		self:fill(self.Content.grind.Beast.barExtra)
	end
	own.factor = math.max(own.factor or 1, factor)
end

local BY_HAND = 60 -- how well this player works the forge, of 100

function Looter:beast(mix)
	local p, Mix = self.p, self.Mix
	local ultra = p.ultra > 0
	local got = Mix.pick(Mix.odds(p, mix, if ultra then "ultra" else nil, self.Forge.luck(p, self:boosts())), self.rng())
	self:pay(Mix.needs(p, mix))
	local counted = p.forges == 0 or not self.now or self.Heat.use(p, 1, self.now) > 0
	p.forges += 1
	local name = if got.devil then "devil" else got.rank
	self.made[name] = (self.made[name] or 0) + 1
	if ultra then
		p.ultra -= 1
	end
	self:keep(got, Mix.factor(mix, BY_HAND), not counted)
	for _, id in if counted then mix else {} do
		self:fill(self.Content.grind.Beast.bar[self.Content.lootItem[id].rank] / #mix)
	end
	self.said("beast")
	self.said(name)
end

function Looter:power(ink)
	local p, best, price = self.p, nil, ink
	for _, row in self.Content.recipes do
		if row.kind == "power" and self.Forge.can(p, row.id) and self.Forge.ink(p, row.id) <= price then
			best, price = row.id, self.Forge.ink(p, row.id)
		end
	end
	return best
end

function Looter:plan()
	local p = self.p
	local charm = if p.ultra > 0 then "ultra" elseif p.lucky > 0 then "lucky" else nil
	local mix = self.Mix.best(p)
	if self.Mix.can(p, mix, 1, charm) then
		return mix, self.Mix.most(p, mix, charm), charm
	end
	return nil
end

function Looter:home(ink)
	local p = self.p
	for id, n in p.bag do
		self.Loot.add(p.loot, id, n)
	end
	p.bag = {}
	while self.Mix.ready(p, self.now or math.huge) do -- without a clock the forge is always hot
		self:beast(self.Mix.best(p))
	end
	-- what is left over from an old level will never be enough there, so it is sold
	local levels = self.Loot.levels(p.loot)
	for id, n in table.clone(p.loot) do
		if self.Content.lootItem[id].level < levels[#levels] and not self.Content.lootItem[id].trophy then
			p.ink += self.Forge.price(p, id, self:boosts()) * n
			p.loot[id] = nil
		end
	end
	repeat
		local power = self:power(p.ink * (ink or 0))
		if power then
			p.ink -= self.Forge.ink(p, power)
			p.ups[power] = self.Loot.level(p, power) + 1
		end
	until not power
end

return Looter
