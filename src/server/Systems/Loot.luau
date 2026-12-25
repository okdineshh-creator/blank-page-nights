--!strict
-- Loot on the server: what enemies drop, picking it up, the bag, the chest at home and selling.
-- The server decides everything; a phone only walks and says what to sell.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Content = require(Shared.Content)
local Chapters = require(Shared.Rules.Chapters)
local Forge = require(Shared.Rules.Forge)
local Grind = require(Shared.Content.Grind)
local Rules = require(Shared.Rules.Loot)
local Flags = require(script.Parent.Flags)
local Link = require(script.Parent.Link)
local Pay = require(script.Parent.Pay)
local People = require(script.Parent.People)
local Profiles = require(script.Parent.Profiles)
local Runs = require(script.Parent.Runs)
local View = require(script.Parent.View)

type Person = People.Person
type Drop = { id: number, item: string, x: number, z: number, from: number, till: number }
type Ground = { list: { Drop }, last: number, fullAt: number, pushAt: number }

local Loot = {}

local SETTLE = 0.55 -- seconds a piece bounces before it can be picked up
local FETCH = 3 -- seconds auto-farm has to walk there, then the piece comes by itself
local SAY_FULL = 5 -- seconds between two "bag full" messages
local ground: { [Person]: Ground } = {}

local function groundOf(person: Person): Ground
	local g = ground[person]
	if not g then
		g = { list = {}, last = 0, fullAt = 0, pushAt = 0 }
		ground[person] = g
	end
	return g
end

-- Places in the bag now.
function Loot.room(person: Person): number
	return Rules.room(person.profile) + math.floor(person.boosts.bag or 0)
end

function Loot.count(person: Person): number
	return Rules.count((person.profile :: any).bag)
end

function Loot.full(person: Person): boolean
	return Loot.count(person) >= Loot.room(person)
end

-- Tells the phone something in the lobby, where Runs has no run to say it in.
local function tell(person: Person, name: string, fields: { [string]: any })
	Link.send(person.player, "Run", { { name = name, fields = fields } })
end

-- ───────────────────────── dropping ─────────────────────────

local function kill(person: Person, foe: Runs.Fallen, run: Runs.Run)
	local profile = person.profile :: any
	profile.kills += 1
	if not Flags.on("loot") or run.phase == "down" then
		return
	end
	local g = groundOf(person)
	local now = workspace:GetServerTimeNow()
	local share = Rules.share(person.stats.power, run.recommended * Chapters.curseTimes(profile)) * (foe.worth or 1)
	local items = Rules.drops(run.level, foe, run.bonus, person.boosts, Pay.rng, share, Rules.devilRests(profile, now))
	if table.find(items, Rules.Devil) then
		profile.devilAt = math.floor(now)
	end
	if #items == 0 and profile.kills <= Grind.Drop.sure then
		table.insert(items, Rules.piece(1, run.level))
	end
	local list = {}
	for _, item in items do
		local turn, far = Pay.rng() * 2 * math.pi, 1.5 + Pay.rng() * (Grind.Drop.spread - 1.5)
		g.last += 1
		local drop: Drop = {
			id = g.last, item = item, x = foe.x + math.cos(turn) * far, z = foe.z + math.sin(turn) * far,
			from = now + SETTLE, till = now + Grind.Drop.lie,
		}
		table.insert(g.list, drop)
		table.insert(list, { id = drop.id, item = item, x = drop.x, z = drop.z })
	end
	if #list > 0 then
		Runs.say(person, "drop", { list = list, x = foe.x, z = foe.z })
	end
end

-- ───────────────────────── picking up ─────────────────────────

-- Puts one piece into the bag. Returns false if it does not fit, and the worse piece that had to make room.
local function put(person: Person, item: string): (boolean, string?)
	local bag = (person.profile :: any).bag
	local fits, out = Rules.fits(bag, Loot.room(person), item)
	if out then
		Rules.add(bag, out, -1)
	end
	if fits then
		Rules.add(bag, item, 1)
	end
	return fits, out
end

-- Does this piece come to the player now? In a race everything does, nobody bends down for it.
local function comes(person: Person, drop: Drop, now: number, x: number?, z: number?, race: boolean): boolean
	local reach = Rules.reach(person.profile)
	if now < drop.from then
		return false
	elseif race or reach == math.huge or (person.auto and now >= drop.from + FETCH) then
		return true
	end
	return x ~= nil and z ~= nil and (x - drop.x) ^ 2 + (z - drop.z) ^ 2 <= reach * reach
end

local function step(person: Person, run: Runs.Run, now: number, x: number?, z: number?)
	local g = ground[person]
	if not g or #g.list == 0 then
		return
	end
	local got: { [string]: number }, ids, gone, out = {}, {}, {}, nil :: string?
	for i = #g.list, 1, -1 do
		local drop = g.list[i]
		if now >= drop.till or i <= #g.list - Grind.Drop.most then
			table.insert(gone, drop.id)
			table.remove(g.list, i)
		elseif comes(person, drop, now, x, z, run.race) then
			local fits, old = put(person, drop.item)
			if fits then
				out = old or out
				Rules.add(got, drop.item, 1)
				table.insert(ids, drop.id)
				table.remove(g.list, i)
			elseif now >= g.fullAt then
				g.fullAt = now + SAY_FULL
				Runs.say(person, "bagFull", { count = Loot.count(person), room = Loot.room(person) })
			end
		end
	end
	if #gone > 0 then
		Runs.say(person, "lootGone", { ids = gone })
	end
	if #ids > 0 then
		local list = {}
		for item, n in got do
			table.insert(list, { item = item, n = n })
		end
		Runs.say(person, "take", { list = list, ids = ids, count = Loot.count(person), room = Loot.room(person), out = out })
		if now >= g.pushAt then
			g.pushAt = now + 1
			View.push(person)
		end
	end
end

-- ───────────────────────── home and falling ─────────────────────────

local function sellBelow(person: Person): number
	local profile = person.profile :: any
	local limit = Content.rank[profile.autoSell]
	local ink = 0
	for id, n in table.clone(profile.bag) do
		local item = Content.lootItem[id]
		if limit and not item.trophy and Content.rank[item.rank].order <= limit.order then
			ink += Forge.price(profile, id, person.boosts) * n
			profile.bag[id] = nil
		end
	end
	return if ink > 0 then Pay.ink(person.profile, ink) else 0
end

-- The bag goes into the chest. Returns what came home and the ink from selling by itself.
function Loot.bank(person: Person): (Rules.List, number)
	local profile = person.profile :: any
	local all = table.clone(profile.bag)
	local ink = sellBelow(person)
	for id, n in profile.bag do
		Rules.add(profile.loot, id, n)
	end
	profile.bag = {}
	return all, ink
end

-- Returns what was kept or lost, for the page after the run.
local function over(person: Person, how: string): { { id: string, n: number } }
	local g = ground[person]
	local list: Rules.List
	ground[person] = nil
	if how == "home" then
		-- nobody has to hunt for crumbs: what still lies around comes along, the best first
		local rest = if g then g.list else {}
		table.sort(rest, function(a: Drop, b: Drop)
			return Rules.value(a.item) > Rules.value(b.item)
		end)
		for _, drop in rest do
			put(person, drop.item)
		end
		local ink
		list, ink = Loot.bank(person)
		if next(list) then
			Runs.say(person, "bagHome", { list = list, sold = if ink > 0 then ink else nil })
		end
	else
		local profile = person.profile :: any
		list = profile.bag
		profile.bag = {}
		if next(list) then
			Runs.say(person, "bagLost", { list = list })
		end
	end
	People.changed(person)
	Profiles.soon(person.player)
	return Rules.rows(list)
end

-- ───────────────────────── selling ─────────────────────────

-- Sells so many pieces from the chest, as far as they are there. Only in the lobby.
local function sellList(person: Person, list: Rules.List)
	local profile = person.profile :: any
	local ink, sold = 0, {} :: Rules.List
	for id, n in list do
		n = math.min(n, Forge.spare(profile, id))
		if n > 0 then
			ink += Forge.price(profile, id, person.boosts) * n
			sold[id] = n
		end
	end
	if not next(sold) then
		if profile.forges == 0 and next(profile.loot) then
			Link.toast(person.player, "Keep these. They make your first beast", "plain")
		end
		return
	elseif not Runs.inLobby(person) then
		Link.toast(person.player, "The merchant is in the lobby", "bad")
		return
	end
	for id, n in sold do
		Rules.add(profile.loot, id, -n)
	end
	Pay.count(person.profile, "sold", Rules.count(sold))
	tell(person, "sold", { list = sold, ink = Pay.ink(person.profile, ink) })
	People.changed(person)
	Profiles.soon(person.player)
end

local function sell(person: Person, id: string, n: number)
	sellList(person, { [id] = n })
end

local function sellAll(person: Person)
	local list = table.clone((person.profile :: any).loot)
	for id in list do
		if Content.lootItem[id].trophy then
			list[id] = nil
		end
	end
	sellList(person, list)
end

local function autoSell(person: Person, rank: string)
	local profile = person.profile :: any
	if rank == "off" or Content.rank[rank] then
		profile.autoSell = rank
		View.push(person)
	end
end

-- ───────────────────────── start ─────────────────────────

function Loot.start()
	local function on(name: string, fn: (Person, ...any) -> ())
		Link.on(name, function(player, ...)
			local person = People.get(player)
			if person then
				fn(person, ...)
			end
		end)
	end
	on("SellLoot", sell)
	on("SellAll", sellAll)
	on("AutoSell", autoSell)
	Runs.onKill(kill)
	Runs.onStep(step)
	Runs.onOver(over)
	Runs.bag = { count = Loot.count, full = Loot.full }
	-- after a server that stopped in the middle of a run, the bag is still full: it goes into the chest
	People.onJoin(function(person)
		Loot.bank(person)
	end)
	View.extra(function(person, out)
		out.bagRoom = Loot.room(person)
	end)
end

return Loot
