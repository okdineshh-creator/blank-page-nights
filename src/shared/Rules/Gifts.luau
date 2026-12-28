--!strict
-- What the owner of the game can give to a player: titles and capes made for one person, beasts with a name of their own,
-- stations of a chosen level, and everything else a player can have. Pure: the menu shows and the server hands out the same.
local Config = require(script.Parent.Parent.Config)
local Content = require(script.Parent.Parent.Content)
local Fmt = require(script.Parent.Parent.Util.Fmt)
local Bond = require(script.Parent.Bond)
local Yard = require(script.Parent.Yard)

local hex = Color3.fromHex

export type Paint = { id: string, word: string, color: Color3 }
export type Gift = {
	id: string, kind: string, thing: string, words: string, n: number,
	a: string, b: string, c: string, -- cloak, trim and sign of a cape. a = the colour of a title
}
export type Thing = { kind: string, id: string, name: string, icon: string, color: Color3 }

local Gifts = {}

Gifts.colors = {
	{ id = "ink", word = "Ink", color = hex("26222F") }, { id = "snow", word = "Snow", color = hex("F1EEE6") },
	{ id = "gold", word = "Gold", color = hex("FFC94D") }, { id = "copper", word = "Copper", color = hex("C96F3B") },
	{ id = "crimson", word = "Crimson", color = hex("B3202E") }, { id = "rose", word = "Rose", color = hex("F27C9E") },
	{ id = "violet", word = "Violet", color = hex("7B4BD6") }, { id = "night", word = "Night", color = hex("27306B") },
	{ id = "sky", word = "Sky", color = hex("4FB3F2") }, { id = "sea", word = "Sea", color = hex("1C8C86") },
	{ id = "leaf", word = "Leaf", color = hex("3E8E4A") }, { id = "lime", word = "Lime", color = hex("B9F25C") },
} :: { Paint }
Gifts.color = {} :: { [string]: Paint }
for _, paint in Gifts.colors do
	Gifts.color[paint.id] = paint
end

-- the signs a cape can carry. "own" = the one of the player's clan
Gifts.signs = { "own", "moth", "heron", "hare", "owl" }
Gifts.kinds = { "title", "cape", "beast", "station", "other" } -- the chapters of the menu
Gifts.titleLong, Gifts.nameLong = 24, 20 -- letters
Gifts.topLevel = 1000 -- stations
Gifts.amounts = { ink = { 1e3, 1e6, 1e9, 1e12 }, torn = { 10, 100, 1000, 10000 }, emblem = { 1, 4, 10, 50 } } :: { [string]: { number } }

-- ───────────────────────── the save ─────────────────────────

-- title and tint, cloak, trim and sign: what the player wears. news: the last gift, for the show on the screen
function Gifts.fresh(): { [string]: any }
	return { gift = { title = "", tint = "gold", cloak = "", trim = "", sign = "own", news = { id = "", line = "" } }, gifted = {} }
end

local function word(value: any, long: number): string
	return if type(value) == "string" and #value <= long then value else ""
end

function Gifts.repair(profile: any)
	local old = profile.gift
	local news = if type(old.news) == "table" then old.news else {}
	local cape = Gifts.color[old.cloak] ~= nil and Gifts.color[old.trim] ~= nil
	profile.gift = {
		title = word(old.title, Gifts.titleLong * 4), tint = if Gifts.color[old.tint] then old.tint else "gold",
		cloak = if cape then old.cloak else "", trim = if cape then old.trim else "",
		sign = if table.find(Gifts.signs, old.sign) then old.sign else "own",
		news = { id = word(news.id, 80), line = word(news.line, 200) },
	}
	for id, at in profile.gifted do
		if type(id) ~= "string" or type(at) ~= "number" then
			profile.gifted[id] = nil
		end
	end
	for _, beast in profile.beasts do
		if beast.name ~= nil and (type(beast.name) ~= "string" or beast.name == "" or #beast.name > Gifts.nameLong * 4) then
			beast.name = nil
		end
	end
end

-- ───────────────────────── what there is ─────────────────────────

-- the four stations that are sold for Robux, the weakest first
function Gifts.stations(): { string }
	local out = {}
	for i, paid in Yard.paid do
		out[i] = paid.item
	end
	return out
end

-- Everything on the last chapter, in the order of the menu
function Gifts.others(): { Thing }
	local paper = hex("CFC7B4")
	local out: { Thing } = {
		{ kind = "ink", id = "", name = "Ink", icon = "ink", color = hex("4FB3F2") },
		{ kind = "torn", id = "", name = "Torn pages", icon = "page", color = paper },
	}
	for i = #Content.ranks, 1, -1 do
		local rank = Content.ranks[i]
		table.insert(out, { kind = "emblem", id = rank.id, name = `{rank.name} emblem`, icon = "bag", color = rank.color })
	end
	for _, item in Content.shop do
		if not (item :: any).station then
			table.insert(out, { kind = "item", id = item.id, name = item.name, icon = (item :: any).icon, color = hex("FFC94D") })
		end
	end
	for _, book in Content.books do
		table.insert(out, { kind = "book", id = book.id, name = book.name, icon = "book", color = Content.element[book.element].main })
	end
	return out
end

-- ───────────────────────── checking ─────────────────────────

-- Letters of any language, without line breaks or gaps at the ends. nil: too long, or no real text
function Gifts.text(raw: any, long: number): string?
	if type(raw) ~= "string" then
		return nil
	end
	local text = (string.gsub(string.gsub(raw, "%c", " "), "%s+", " "))
	text = string.match(text, "^%s*(.-)%s*$") or ""
	local count = utf8.len(text)
	return if count and count <= long then text else nil
end

-- What the phone sent, as a gift that can be handed out, or nil and what is wrong with it.
function Gifts.make(id: string, kind: string, words: string?, thing: string?, n: number?, a: string?, b: string?, c: string?): (Gift?, string?)
	local gift: Gift = { id = id, kind = kind, thing = thing or "", words = "", n = math.floor(n or 1), a = "", b = "", c = "" }
	if kind == "title" then
		local text = Gifts.text(words or "", Gifts.titleLong)
		if not text then
			return nil, `A title has up to {Gifts.titleLong} letters`
		end
		gift.words, gift.a = text, if Gifts.color[a or ""] then a :: string else "gold"
	elseif kind == "cape" then
		if (a or "") ~= "" then -- without colours: back to the cape of the clan
			if not Gifts.color[a :: string] or not Gifts.color[b or ""] or not table.find(Gifts.signs, c or "") then
				return nil, "Choose two colours and a sign"
			end
			gift.a, gift.b, gift.c = a :: string, b :: string, c :: string
		end
	elseif kind == "beast" then
		local name = Gifts.text(words or "", Gifts.nameLong)
		if not Content.beast[gift.thing] then
			return nil, "Choose a beast"
		elseif not name then
			return nil, `A name has up to {Gifts.nameLong} letters`
		end
		gift.words, gift.n = name, math.clamp(math.floor(n or 0), 0, Config.Beast.maxStar)
	elseif kind == "station" then
		if not table.find(Gifts.stations(), gift.thing) then
			return nil, "Choose a station"
		elseif gift.n < 1 or gift.n > Gifts.topLevel then
			return nil, `Levels go from 1 to {Gifts.topLevel}`
		end
	elseif kind == "ink" or kind == "torn" or kind == "emblem" then
		local most = Gifts.amounts[kind][#Gifts.amounts[kind]]
		if gift.n < 1 or gift.n > most then
			return nil, `Up to {Fmt.number(most)} at once`
		elseif kind == "emblem" and not Content.rank[gift.thing] then
			return nil, "Choose an emblem"
		end
	elseif kind == "item" then
		local item: any = Content.shopItem[gift.thing]
		if not item or item.station then
			return nil, "Choose a gift"
		end
	elseif kind == "book" then
		if not Content.book[gift.thing] then
			return nil, "Choose a grimoire"
		end
	else
		return nil, "Choose a gift"
	end
	return gift, nil
end

-- A title or a cape can be worn at once. Everything else would break the first steps of a new player, so it waits until
-- the first beast is forged.
function Gifts.ready(profile: any, gift: Gift): boolean
	return gift.kind == "title" or gift.kind == "cape" or (profile.book ~= "" and profile.clan ~= "" and profile.forges > 0)
end

-- The gift in a few words, for the message of the player who gets it and of the one who sends it
function Gifts.say(gift: Gift): string
	if gift.kind == "title" then
		return if gift.words == "" then "no title" else `the title {gift.words}`
	elseif gift.kind == "cape" then
		return if gift.a == "" then "the clan's own cape" else `a {string.lower(Gifts.color[gift.a].word)} and {string.lower(Gifts.color[gift.b].word)} cape`
	elseif gift.kind == "beast" then
		local name = Content.beast[gift.thing].name
		local bond = if gift.n > 0 then `, {Bond.name(gift.n)}` else ""
		return (if gift.words ~= "" then `{gift.words} the {name}` else name) .. bond
	elseif gift.kind == "station" then
		return `{Content.shopItem[gift.thing].name}, level {gift.n}`
	elseif gift.kind == "ink" then
		return `{Fmt.number(gift.n)} ink`
	elseif gift.kind == "torn" then
		return `{Fmt.number(gift.n)} torn pages`
	elseif gift.kind == "emblem" then
		return `{gift.n} {gift.thing} emblem{if gift.n > 1 then "s" else ""}`
	elseif gift.kind == "book" then
		return Content.book[gift.thing].name
	end
	return Content.shopItem[gift.thing].name
end

-- the name of a beast of this player: the one it was given with, or its usual one
function Gifts.beastName(id: string, own: any): string
	return if own and own.name then own.name else Content.beast[id].name
end

return Gifts
