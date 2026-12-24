--!nocheck
-- A pretend player for the long pace tests: picks up what enemies leave, goes home when the bag is full, and spends
-- the loot the way most people would: 40% on power-ups, the rest on beasts, Ultra Luck as soon as there is one.
-- Only the game's own rules are used, no server. tests/grind uses it, and tests/weeks can. The bot in tests/bot asks
-- it what to make next and lets the server do it.
--   local looter = Looter.new(sim, profile, rng)
--   looter:round(level, row, bonus)     after every won round. row = one entry of area.rounds. true = the bag is full
--   looter:home(ink)                    back in the lobby. ink = the share of the player's ink it may spend, 0 to 1
--   looter.said = function(what)        "beast", "ultra", "devil" or a rank, each time it happens
--   looter:plan()                       the next thing it would make: recipe id, how many, "ultra" "lucky" or nil
local Looter = {}
Looter.__index = Looter

local FOR_POWER = 0.4

function Looter.new(sim, profile, rng)
	local function shared(name)
		return sim:need("ReplicatedStorage/Shared/" .. name)
	end
	local self = setmetatable({}, Looter)
	self.Config, self.Content = shared("Config"), shared("Content")
	self.Loot, self.Forge = shared("Rules/Loot"), shared("Rules/Forge")
	self.p, self.rng = profile, rng
	self.pieces, self.spent = 0, 0
	self.made, self.ultras, self.devils = {}, 0, { luck = 0, chance = 0 }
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

local function foes(content, row)
	if row.kind ~= "wave" then
		return { { kind = "boss", captain = row.kind == "captain", content = row.boss } }
	end
	local out = {}
	for id, n in row.knights do
		for _ = 1, n do
			table.insert(out, { kind = "knight", role = content.knight[id].role, content = id })
		end
	end
	return out
end

function Looter:round(level, row, bonus)
	local Loot, bag = self.Loot, self.p.bag
	local boosts = self:boosts()
	for _, foe in foes(self.Content, row) do
		self.p.kills += 1
		for _, item in Loot.drops(level, foe, bonus, boosts, self.rng) do
			self.pieces += 1
			local worst = if self:full() then Loot.worst(bag) else nil
			if worst and Loot.value(worst) >= Loot.value(item) then
				continue
			elseif worst then
				Loot.add(bag, worst, -1)
			end
			Loot.add(bag, item, 1)
		end
	end
	return self:full()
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

function Looter:pay(cost)
	for id, n in cost do
		self.Loot.add(self.p.loot, id, -n)
	end
end

-- The same as giveBeast on the server, without the messages.
function Looter:keep(got)
	local own, order = self.p.beasts[got.id], self.Content.rank[got.rank].order
	if not own then
		self.p.beasts[got.id] = { star = 0, rank = got.rank, aspect = "bright" }
	elseif order > self.Content.rank[own.rank].order then
		own.rank = got.rank
	elseif own.star < self.Config.Beast.maxStar then
		own.star += 1
	else
		self:fill(self.Content.grind.Beast.barExtra)
	end
end

function Looter:beast(rank)
	local p, Forge = self.p, self.Forge
	local recipe = "beast." .. rank
	local ultra = p.ultra > 0
	local got = Forge.pick(Forge.odds(p, recipe, if ultra then "ultra" else nil, Forge.luck(p, self:boosts())), self.rng())
	self:pay(Forge.cost(p, recipe))
	p.forges += 1
	local name = if got.devil then "devil" else got.rank
	self.made[name] = (self.made[name] or 0) + 1
	if ultra then
		p.ultra -= 1
		p.ultraDry += 1
	end
	if got.devil then
		p.ultraDry = 0
		self.devils[if ultra then "luck" else "chance"] += 1
	end
	self:keep(got)
	self:fill(self.Content.grind.Beast.bar[rank])
	self.said("beast")
	self.said(name)
end

-- The power-up with the lowest level, as long as loot for power-ups is left. Counts it as spent.
function Looter:power()
	local p, low = self.p, nil
	for _, row in self.Content.recipes do
		if row.kind == "power" and not row.price and (not low or self.Loot.level(p, row.id) < self.Loot.level(p, low)) then
			low = row.id
		end
	end
	local cost = self.Forge.cost(p, low)
	if not cost or p.forges == 0 or self.spent + self.Loot.count(cost) > self.pieces * FOR_POWER then
		return nil
	end
	self.spent += self.Loot.count(cost)
	return low
end

function Looter:plan()
	local p = self.p
	local power = self:power()
	if power then
		return power, 1
	end
	local charm = if p.ultra > 0 then "ultra" elseif p.lucky > 0 then "lucky" else nil
	for i = #self.Content.ranks, 1, -1 do
		local id = "beast." .. self.Content.ranks[i].id
		local n = self.Forge.most(p, id, charm)
		if n > 0 then
			return id, n, charm
		end
	end
	return nil
end

function Looter:home(ink)
	local p = self.p
	for id, n in p.bag do
		self.Loot.add(p.loot, id, n)
	end
	p.bag = {}
	for _, id in { "power.luck", "power.bag" } do
		while self.Forge.ink(p, id) <= p.ink * (ink or 0) do
			p.ink -= self.Forge.ink(p, id)
			p.ups[id] = self.Loot.level(p, id) + 1
		end
	end
	repeat
		local power = self:power()
		if power then
			self:pay(self.Forge.cost(p, power))
			p.ups[power] = self.Loot.level(p, power) + 1
		end
	until not power
	for i = #self.Content.ranks, 1, -1 do
		local rank = self.Content.ranks[i].id
		while self.Forge.can(p, "beast." .. rank) do
			self:beast(rank)
		end
	end
end

return Looter
