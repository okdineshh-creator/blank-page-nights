--!strict
-- Everything the game contains, by id. Reads its children; never edit this file to add content.
--   Content.area.chimewick, Content.areas (in order), Content.knight, Content.boss, Content.beast,
--   Content.beasts (what players can own, in order), Content.wilds (what fights against them),
--   Content.book, Content.spells, Content.element, Content.clan, Content.shop (in order), Content.shopItem,
--   Content.rank, Content.ranks, Content.devil, Content.tier, Content.tiers (of the beasts that follow you home),
--   Content.loot (in order), Content.lootItem, Content.recipes, Content.recipe,
--   Content.grind (the numbers of loot, forge and luck)
-- Looks (models and animation) live in Shared/Looks and are only loaded by clients and tools.

local Types = require(script.Parent.Types)
local Grind = require(script.Grind)
local Loot = require(script.Loot)
local Ranks = require(script.Ranks)
local Recipes = require(script.Recipes)
local Tiers = require(script.Tiers)

local Content = {
	grind = Grind, -- every number of loot, bag, forge and luck
	element = require(script.Elements) :: { [string]: Types.Element },
	clan = require(script.Clans) :: { [string]: Types.Clan },
	spells = require(script.Spells) :: { [string]: Types.SpellSet },
	area = {} :: { [string]: Types.Area },
	areas = {} :: { Types.Area },
	openAreas = {} :: { Types.Area },
	knight = {} :: { [string]: Types.Knight },
	swarm = {} :: { [string]: any }, -- small ones that come along with a wave, see Swarm
	boss = {} :: { [string]: Types.Boss },
	beast = {} :: { [string]: Types.Beast },
	beasts = {} :: { Types.Beast },
	wilds = {} :: { Types.Beast },
	book = {} :: { [string]: Types.Grimoire },
	books = {} :: { Types.Grimoire },
	clans = {} :: { Types.Clan },
	attack = {} :: { [string]: Types.Attack },
	shop = require(script.Shop) :: { Types.ShopItem },
	shopItem = {} :: { [string]: Types.ShopItem },
	ranks = Ranks.list,
	rank = Ranks.byId,
	devil = Ranks.devil,
	tiers = Tiers.list,
	tier = Tiers.byId,
	loot = Loot,
	lootItem = {} :: { [string]: Loot.Item },
	recipes = Recipes,
	recipe = {} :: { [string]: Recipes.Recipe },
}

-- The fight ground is the same shape everywhere so any area can be tested before it is decorated.
-- Local coordinates: you arrive at z = 70 looking toward -z, the barrier stands at z = 15,
-- the eight fight circles of a level lie behind it on one straight line, each behind a wall of its own.
local AREA_GAP = 1500
local RINGS = {}
for i = 1, 8 do
	RINGS[i] = { x = 0, z = 55 - 115 * i }
end

local function note(attack: any)
	assert(not Content.attack[attack.id], `two attacks share the id {attack.id}`)
	attack.fx = attack.fx or attack.id
	attack.clip = attack.clip or "attack"
	Content.attack[attack.id] = attack
end

for _, module in script.Areas:GetChildren() do
	local pack = require(module) :: any
	local area = pack.area
	area.origin = area.origin or { x = (area.order - 1) * AREA_GAP, z = 0 }
	area.arrive = area.arrive or { x = 0, y = 3, z = 70, face = 0 }
	area.barrier = area.barrier or { x = 0, z = 15, width = 60, height = 34, face = 0 }
	area.rings = area.rings or RINGS
	area.ringRadius = area.ringRadius or 48
	Content.area[area.id] = area
	table.insert(Content.areas, area)
	for _, knight in pack.knights do
		knight.area = area.id
		Content.knight[knight.id] = knight
		note(knight.attack)
	end
	for _, boss in pack.bosses do
		boss.area = area.id
		Content.boss[boss.id] = boss
		for _, attack in boss.attacks do
			note(attack)
		end
	end
end
for _, small in require(script.Swarm) :: { any } do
	Content.swarm[small.id] = small
	note(small.attack)
end
table.sort(Content.areas, function(a: Types.Area, b: Types.Area)
	return a.order < b.order
end)
for _, area in Content.areas do
	if area.open then
		table.insert(Content.openAreas, area)
	end
end

-- Players own the devils once their list is open, and the animals until then. An id in both lists counts where it is owned.
-- The beasts that follow a player home stand between the ranks of the forge and the devils.
local file = script:FindFirstChild("Devils")
local devils = if file then (require :: any)(file) else { open = false, list = {} }
local animals = require(script.Beasts) :: { any }
local place: { [string]: number } = {}
for i, list in if devils.open then { devils.list, Tiers.beasts, animals } else { animals, Tiers.beasts, devils.list } do
	for _, beast in list do
		if Content.beast[beast.id] then
			continue
		end
		Content.beast[beast.id] = beast
		if i < 3 then
			table.insert(Content.beasts, beast)
			place[beast.id] = #Content.beasts + (if beast.rank == "DEVIL" then 1000 else 0)
		end
		beast.special.clip = beast.special.clip or "special"
		beast.ultimate.clip = beast.ultimate.clip or "ultimate"
		note(beast.basic)
		for _, attack in beast.chain or {} do -- a devil goes through a list of its own instead of the basic one
			note(attack)
		end
		note(beast.special)
		note(beast.ultimate)
		if beast.wild then
			table.insert(Content.wilds, beast)
			for _, attack in beast.wild.attacks do
				note(attack)
			end
		end
	end
end
table.sort(Content.beasts, function(a: Types.Beast, b: Types.Beast)
	return place[a.id] < place[b.id]
end)

for _, book in require(script.Grimoires) :: { any } do
	Content.book[book.id] = book
	table.insert(Content.books, book)
end

for _, set in Content.spells do
	for slot, attack in set :: any do
		attack.clip = attack.clip or slot
		note(attack)
	end
end

for _, item in Content.shop do
	Content.shopItem[item.id] = item
end

for _, item in Content.loot do
	Content.lootItem[item.id] = item
end
-- "gem.7" is a gem from level 7: the same row with another level, made when somebody asks for it and forgotten later.
local fromLevels: { [string]: Loot.Item } = setmetatable({}, { __mode = "v" }) :: any
setmetatable(Content.lootItem :: any, {
	__index = function(all: any, id: any): Loot.Item?
		local made = if type(id) == "string" then fromLevels[id] else nil
		if made or type(id) ~= "string" then
			return made
		end
		local plain, level = string.match(id, "^(%a+)%.([1-9]%d?%d?%d?%d?%d?%d?)$")
		local row = if plain then rawget(all, plain) else nil
		if not row or row.devil or level == "1" then
			return nil
		end
		local item = table.clone(row)
		item.id, item.level = id, tonumber(level)
		fromLevels[id] = item
		return item
	end,
})

for _, recipe in Content.recipes do
	Content.recipe[recipe.id] = recipe
	local book = Content.book[recipe.book or ""]
	if book then
		recipe.name = book.name
	end
end

for _, clan in Content.clan do
	table.insert(Content.clans, clan)
end
table.sort(Content.clans, function(a: Types.Clan, b: Types.Clan)
	return a.order < b.order
end)

-- The four spells of a book.
function Content.spellsOf(bookId: string): Types.SpellSet
	local book = Content.book[bookId]
	assert(book, `no such book: {bookId}`)
	local own = book.spells
	if own then
		return {
			basic = Content.attack[own.basic], skill1 = Content.attack[own.skill1],
			skill2 = Content.attack[own.skill2], burst = Content.attack[own.burst],
		}
	end
	return Content.spells[book.element]
end

-- The colours of what a beast or a book attacks with: its element's, unless its row brings its own. A devil's book has the devil's
function Content.magic(row: any): Types.Element
	local own: any = row.withBeast and Content.beast[row.withBeast]
	return row.color or own and own.color or Content.element[row.element]
end

return Content
