--!nocheck
-- The gifting menu: only the owner sends, every kind of gift arrives and stays in the save, players who are offline or on another
-- server get theirs once, Roblox's text filter has the last word, and nothing a phone sends or a save holds can break it.
-- Usage: tools/bin/lune run tests/gifts
local roblox = require("@lune/roblox")
local H = require("./harness")
local Sim = require("../tools/lune/sim")
local check, done = H.checks("gifts")

local OWNER, FRIEND, FAR = 101, 102, 103
local names = { Friend = FRIEND, Faraway = FAR, Newbie = 104 }
local filter = { bad = {}, silent = false, asked = 0 }

roblox.implementMethod("TextService", "FilterStringAsync", function(_, text)
	filter.asked += 1
	assert(not filter.silent, "Roblox does not answer")
	return {
		GetNonChatStringForBroadcastAsync = function()
			return if filter.bad[text] then string.rep("#", #text) else text
		end,
	}
end)
roblox.implementMethod("Players", "GetUserIdFromNameAsync", function(_, name)
	return assert(names[name], "no such user")
end)

local stores = {}
local heard = {} -- everything players other than the owner are told
local function server(id)
	local sim = H.new({ stores = stores, jobId = id, owner = OWNER, quiet = true, strict = false, flags = { IsStudio = false } })
	sim:start("ServerScriptService/Server")
	sim:run(0.2)
	local g = { sim = sim, toasts = {} }
	local net = sim.game:GetService("ReplicatedStorage").Net
	local function system(name)
		return sim:need("ServerScriptService/Server/Systems/" .. name)
	end
	g.People, g.Profiles, g.Boards = system("People"), system("Profiles"), system("Boards")
	g.Rules, g.Yard = sim:need("ReplicatedStorage/Shared/Rules/Gifts"), sim:need("ReplicatedStorage/Shared/Rules/Yard")
	g.Content, g.Parts = sim:need("ReplicatedStorage/Shared/Content"), sim:need("ReplicatedStorage/Shared/Rules/Parts")
	local Link = system("Link")
	local toast = Link.toast
	Link.toast = function(player, text, tone)
		if player.UserId ~= OWNER then
			table.insert(heard, string.lower(text))
		end
		table.insert(g.toasts, { id = player.UserId, text = text, tone = tone })
		return toast(player, text, tone)
	end
	function g.ask(person, ...)
		g.toasts = {}
		Sim.signalOf(net.Gift, "OnServerEvent"):Fire(person.player, ...)
		sim:run(1.2)
	end
	function g.said(id, tone)
		for _, one in g.toasts do
			if one.id == id and one.tone == tone then
				return one.text
			end
		end
		return nil
	end
	-- somebody who has played for a while, or a new player
	function g.join(name, id, new)
		local player = sim:join(name, id)
		sim:run(1)
		local person = g.People.get(player)
		if not new and person.profile.book == "" then
			local p = person.profile
			p.book, p.books, p.clan, p.forges, p.waves = "matchbook", { matchbook = { n = 1 } }, "lanternMoths", 1, 3
			g.People.changed(person)
		end
		Sim.signalOf(net.Ready, "OnServerEvent"):Fire(player)
		sim:run(0.2)
		return person
	end
	return g
end

local g = server("one")
local sim = g.sim
local owner, friend = g.join("Owner", OWNER), g.join("Friend", FRIEND)
local p = friend.profile
local function attr(person, name)
	return person.player:GetAttribute(name)
end

-- ───── only the owner ─────
friend.player:SetAttribute("TestTools", true)
local before = p.ink
g.ask(friend, "#102", "ink", "", "", 1e6)
g.ask(friend, "#102", "title", "King", "", 1, "gold")
check("a player cannot give anything, whatever their screen says", p.ink == before and p.gift.title == "" and not g.said(FRIEND, "good"))

-- ───── every kind ─────
g.ask(owner, "#102", "title", "  Ink   Emperor ", "", 1, "crimson")
check("a title arrives, tidied up", p.gift.title == "Ink Emperor" and attr(friend, "Title") == "Ink Emperor", p.gift.title)
check("with its colour", attr(friend, "TitleColor") == g.Rules.color.crimson.color)
check("both hear of it", g.said(FRIEND, "good") == "A gift for you: the title Ink Emperor" and g.said(OWNER, "good") ~= nil, g.said(OWNER, "good"))
check("and their screen shows it", p.gift.news.line == "the title Ink Emperor")

g.ask(owner, "#102", "cape", "", "", 1, "night", "gold", "owl")
check("a cape arrives", attr(friend, "Cloak") == g.Rules.color.night.color and attr(friend, "Trim") == g.Rules.color.gold.color and attr(friend, "CapeSign") == "owl")
g.ask(owner, "#102", "cape", "", "", 1, "snow", "ink", "own")
check("with the sign of the clan", attr(friend, "Cloak") == g.Rules.color.snow.color and attr(friend, "CapeSign") == nil)

local beast, other = g.Content.beasts[3].id, g.Content.beasts[5].id
g.ask(owner, "#102", "beast", "Biscuit", beast, 3)
local own = p.beasts[beast]
check("a beast arrives with its name, bond, rank and level", own and own.name == "Biscuit" and own.star == 3 and own.rank ~= nil and own.level ~= nil, own and own.star)
g.ask(owner, "#102", "beast", "", beast, 0)
check("the same one again makes it stronger and keeps the name", own.star == 4 and own.name == "Biscuit", own.star)
g.ask(owner, "#102", "beast", "", other, 0)
check("a beast without a name of its own", p.beasts[other] ~= nil and p.beasts[other].name == nil and p.beasts[other].star == 0)

for k, id in g.Rules.stations() do
	p.yard.wants[id] = 2 -- a payment for level 2 is on its way
	g.ask(owner, "#102", "station", "", id, 40 + k)
	local station = if k == 4 then "L44P" else `L{40 + k}R{k}`
	check(`{id} stands at the level that was chosen`, p.yard.own[station] == true, g.toasts[1] and g.toasts[1].text)
	check(`{id} does not touch a payment on its way`, p.yard.wants[id] == 2)
	local s = g.Yard.get(p, station)
	check(`{id} waits until they reach the level`, s.owned and not s.open and s.need == `Level {40 + k}`)
end
g.ask(owner, "#102", "station", "", "station10", 1)
check("in a level that is open it can be used at once", g.Yard.get(p, "L1R1").open)
local count = 0
g.ask(owner, "#102", "station", "", "station10", 1)
for _ in p.yard.own do
	count += 1
end
check("nobody gets the same station twice", count == 5 and g.said(OWNER, "bad") == "They already have this station", count)

local ink, torn = p.ink, p.torn
g.ask(owner, "#102", "ink", "", "", 1e9)
g.ask(owner, "#102", "torn", "", "", 100)
check("ink and torn pages", p.ink == ink + 1e9 and p.torn == torn + 100)
g.ask(owner, "#102", "emblem", "", "SS", 4)
local pieces = 0
for id, n in p.loot do
	pieces += if g.Content.lootItem[id] and g.Content.lootItem[id].rank == "SS" then n else 0
end
check("emblems", pieces > 0 and pieces % 4 == 0, pieces)
for _, thing in g.Rules.others() do
	if thing.kind == "item" or thing.kind == "book" then
		g.ask(owner, "#102", thing.kind, "", thing.id, 1)
		local item = g.Content.shopItem[thing.id]
		local has = if thing.kind == "book" then p.books[thing.id] ~= nil elseif item.kind == "pass" then p.owned[thing.id] == true else (p.bought[thing.id] or 0) == 1
		check(`{thing.name} arrives`, has, g.toasts[1] and g.toasts[1].text)
	end
end
check("a gift is no Robux spent", (p.stats.spent or 0) == 0 and next(p.receipts) == nil)
check("and takes nobody off the leaderboards", (p.stats.tested or 0) == 0)
check("and opens no payment window", #H.market.prompts == 0)

-- ───── what cannot be ─────
local list = {
	{ "#102", "crown", "", "", 1 }, { "#102", "beast", "", "dragon", 1 }, { "#102", "station", "", "station10", 0 }, { "#102", "station", "", "station10", 5000 },
	{ "#102", "station", "", "vip", 3 }, { "#102", "item", "", "station59", 1 }, { "#102", "ink", "", "", 1e14 }, { "#102", "emblem", "", "Z", 1 }, { "#102", "book", "", "none", 1 },
	{ "#102", "title", string.rep("a", 25), "", 1 }, { "#102", "beast", string.rep("a", 21), beast, 1 }, { "#102", "cape", "", "", 1, "pink", "gold", "own" },
	{ "#102", "cape", "", "", 1, "gold", "gold", "clover" }, { "#999", "ink", "", "", 1000 }, { "Nobody", "ink", "", "", 1000 }, { "a b!", "ink", "", "", 1000 },
}
for i, args in list do
	g.ask(owner, table.unpack(args))
	check(`wrong gift {i} is refused with a reason`, g.said(OWNER, "bad") ~= nil and not g.said(OWNER, "good"))
end
filter.bad["rude"] = true
g.ask(owner, "#102", "title", "rude", "", 1, "gold")
check("Roblox's filter has the last word", p.gift.title == "Ink Emperor" and g.said(OWNER, "bad") ~= nil)
filter.silent = true
g.ask(owner, "#102", "title", "Quiet", "", 1, "gold")
check("no answer from the filter means no title", p.gift.title == "Ink Emperor" and g.said(OWNER, "bad") ~= nil)
filter.silent = false

-- ───── a new player ─────
local new = g.join("Newbie", 104, true)
g.ask(owner, "newbie", "title", "First Light", "", 1, "sky")
g.ask(owner, "#104", "beast", "", beast, 0)
sim:run(70)
check("a new player wears a title at once and gets the beast later", attr(new, "Title") == "First Light" and new.profile.beasts[beast] == nil)
new.profile.book, new.profile.books, new.profile.clan, new.profile.forges = "matchbook", { matchbook = { n = 1 } }, "saltHerons", 1
sim:run(70)
check("after the first beast of their own", new.profile.beasts[beast] ~= nil)
sim:run(130)
check("and only once", new.profile.beasts[beast].star == 0)

-- ───── offline ─────
g.ask(owner, "Faraway", "ink", "", "", 1e6)
check("the owner hears that it waits", g.said(OWNER, "good") ~= nil, g.toasts[1] and g.toasts[1].text)
g.ask(owner, "@Faraway", "title", "Wanderer", "", 1, "leaf")
g.ask(owner, "Faraway", "station", "", "station59", 7)
g.ask(owner, "Faraway", "title", "Old Words", "", 1, "leaf")
filter.bad["Old Words"] = true -- the filter has changed its mind since
local far = g.join("Faraway", FAR)
local had = far.profile.ink
sim:run(8)
check("everything arrives when they play", far.profile.ink == had + 1e6 and far.profile.yard.own.L7P == true and attr(far, "Title") == "Wanderer", attr(far, "Title"))
sim:run(130)
check("nothing comes twice", far.profile.ink == had + 1e6)

-- ───── another server ─────
local saved = far.profile
sim:leave(far.player)
sim:run(3)
local friendSave = friend.player
sim:leave(friendSave)
sim:run(3)
g.ask(owner, "Faraway", "torn", "", "", 1000)
local two = server("two")
filter.bad["Ink Emperor"] = true
local again = two.join("Friend", FRIEND)
local far2 = two.join("Faraway", FAR)
local tornThen = saved.torn
check("gifts stay in the save", again.profile.beasts[beast].name == "Biscuit" and again.profile.yard.own.L44P == true and attr(again, "Cloak") == two.Rules.color.snow.color)
check("a title is not shown before the filter has seen it again", attr(again, "Title") == nil)
two.sim:run(8)
check("a title the filter does not allow any more is gone", again.profile.gift.title == "" and attr(again, "Title") == nil)
check("a gift finds them on the other server", far2.profile.torn == tornThen + 1000, far2.profile.torn)
check("and their title is back", attr(far2, "Title") == "Wanderer")
two.sim:run(130)
check("once", far2.profile.torn == tornThen + 1000)

-- ───── broken saves ─────
local rough = far2.profile
rough.gift = { title = 5, tint = "x", cloak = "gold", trim = "nope", sign = "clover", news = "no" }
rough.gifted = { [1] = 3, a = "x", b = 4 }
for _, one in rough.beasts do
	one.name = { "x" }
end
two.Parts.each("repair", rough)
check("a broken save is mended", rough.gift.title == "" and rough.gift.tint == "gold" and rough.gift.cloak == "" and rough.gift.sign == "own" and rough.gift.news.id == "" and rough.gifted.b == 4 and rough.gifted.a == nil)

-- ───── a secret giver ─────
table.insert(heard, string.lower(p.gift.news.line))
local traitor = nil
for _, text in heard do
	for _, word in { "owner", "developer", "admin", "101" } do
		traitor = traitor or if string.find(text, word, 1, true) then text else nil
	end
end
check("nobody is told who sent a gift", #heard > 3 and traitor == nil, traitor or #heard)
local function names(value)
	if type(value) == "table" then
		for key, one in value do
			if names(key) or names(one) then
				return true
			end
		end
		return false
	end
	return value == OWNER or value == tostring(OWNER) or value == "Owner"
end
check("and no save names the giver", not names(p.gift) and not names(p.gifted))

done()
