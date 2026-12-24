--!strict
-- Turns one item of the Reveal event into everything the show needs: name, rarity, powers and the model.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Shared
local Kit = require(Shared.Kit)
local Content = require(Shared.Content)
local Config = require(Shared.Config)
local Theme = require(Shared.Theme)

type Sheet = Kit.Sheet
-- one entry of Reveal.items
export type Item = { kind: string, id: string, isNew: boolean?, star: number?, feed: number?, levels: number? }
export type Power = { label: string, text: string, big: boolean? }
export type Win = {
	kind: string, -- beast ally book
	id: string,
	name: string,
	line: string, -- one short sentence
	what: string, -- "Water beast"
	rarity: string,
	rarityName: string,
	order: number, -- 1 common to 6 mythic
	element: string,
	isNew: boolean,
	star: number,
	maxStar: number,
	powers: { Power },
	feed: number?, -- what a double gave the book, and the levels it gained from it
	levels: number?,
	tall: number,
	wide: number,
	lift: number, -- how high its middle floats, 0 for everything with feet
	scale: number,
	tone: { main: Color3, light: Color3, deep: Color3, glow: Color3 },
}

local Wins = {}
local FOLDER: { [string]: string } = { beast = "Beasts", ally = "Knights", book = "Grimoires" }
local sheets: { [string]: Sheet } = {}

local function percent(x: number): string
	return `{math.floor(x * 100 + 0.5)}%`
end

local function elementName(id: string): string
	local e = Content.element[id]
	return if e then e.name else "Ink"
end

-- ───────────────────────── stand-in ─────────────────────────
-- Used until the real model exists: a round ink creature or a hooded knight in the right colour.
local function standIn(s: any, kind: string, element: string)
	local e = Content.element[element] or Content.element.ink
	s.colors.main, s.colors.light, s.colors.deep = e.main, e.light, e.deep
	s:palette({ dark = "14121A", white = "FFFFFF", gold = "E2B04A" })
	if kind == "book" then
		s:palette({ page = "F3E9D2", edge = "D9C7A0", line = "9A8A70" })
		s:bone("Book", "Root", { 0, 0, 0 })
		s:box("Book", { 0.5, 3.9, 0.3 }, { 0, 0, 0.2 }, "deep")
		s:mirror(function(side: number, L: string)
			s:bone("Cover" .. L, "Book", { side * 0.2, 0, 0.1 }, { 0, side * 18, 0 })
			s:box("Cover" .. L, { 2.1, 3.9, 0.2 }, { side * 1.1, 0, 0.1 }, "main")
			s:box("Cover" .. L, { 1.86, 3.5, 0.34 }, { side * 0.98, 0, -0.14 }, "edge")
			s:box("Cover" .. L, { 1.8, 3.42, 0.06 }, { side * 0.95, 0, -0.33 }, "page")
			for i = 1, 5 do
				s:box("Cover" .. L, { 1.3, 0.1, 0.05 }, { side * 0.95, 1.3 - i * 0.44, -0.36 }, "line", { shadow = false })
			end
			for _, y in { -1.75, 1.75 } do
				s:box("Cover" .. L, { 0.5, 0.5, 0.3 }, { side * 1.98, y, 0.08 }, "gold", { mat = "metal", rot = { 0, 0, 45 } })
			end
		end)
		s:clip("idle", { length = 2.6, loop = true, waves = { { "CoverL", "ry", 4, 2.6 }, { "CoverR", "ry", 4, 2.6, 0.5 }, { "Book", "rz", 1.5, 5.2 } } })
		local function shut(side: number): { any }
			return { { 0, 0, side * 70, 0 }, { 4, 0, side * 70, 0 } }
		end
		local function open(side: number): { any }
			return { { 0, 0, side * 70, 0 }, { 0.6, 0, side * 72, 0 }, { 0.86, 0, side * -14, 0, e = "out" }, { 1.2, 0, 0, 0 } }
		end
		s:clip("rest", { length = 4, loop = true, keys = { CoverR = shut(1), CoverL = shut(-1) }, waves = { { "Book", "rz", 4, 4 } } })
		s:clip("appear", { length = 1.2, keys = { CoverR = open(1), CoverL = open(-1) } })
		return
	end
	s:bone("Body", "Root", { 0, 2.3, 0 })
	s:bone("Head", "Body", { 0, 1.3, -0.5 })
	if kind == "ally" then
		s:stack("Body", { { 3, 0.4 }, { 2.7, 0.7 }, { 2.3, 0.8 }, { 1.9, 0.8 } }, { 0, -2, 0 }, "deep")
		s:ball("Head", { 2.3, 2.3, 2.2 }, { 0, 0.9, 0.3 }, "main")
		s:ball("Head", { 1.6, 1.6, 0.8 }, { 0, 0.8, -0.6 }, "dark")
		s:eyes("Head", { 0.36, 0.85, -0.98 }, { 0.34, 0.46 }, "E2B04A", {})
		s:cyl("Body", 2.1, 0.24, { 0, 0.3, 0 }, "gold", { mat = "metal" })
	else
		s:ball("Body", { 4.4, 3.8, 5 }, { 0, 0, 0.6 }, "main")
		s:ball("Body", { 3.4, 2.6, 3.8 }, { 0, -0.6, 0 }, "light")
		s:ball("Head", { 3.2, 2.9, 2.9 }, { 0, 0.5, -0.9 }, "main")
		s:ball("Head", { 1.9, 1.2, 1 }, { 0, -0.1, -2.2 }, "light")
		s:eyes("Head", { 0.82, 0.8, -2.16 }, { 0.62, 0.8 }, "14121A", {})
		s:mirror(function(side: number, L: string)
			s:tube("Head", { { side * 0.9, 1.6, -0.7 }, { side * 1.5, 2.7, -0.4 }, { side * 1.2, 3.6, -0.9 } }, 0.7, 0.2, "deep")
			s:bone("Leg" .. L, "Root", { side * 1.3, 1, -0.7 })
			s:ball("Leg" .. L, { 1.3, 2.2, 1.4 }, { 0, 0, 0 }, "deep")
			s:ball("Leg" .. L, { 1.3, 2.2, 1.4 }, { 0, 0, 2.6 }, "deep")
		end)
		s:chain("Tail", "Body", 4, { 0, 0.4, 2.9 }, { 0, 0.35, 0.75 })
		for i = 1, 4 do
			s:ball("Tail" .. i, { 1.4 - i * 0.24, 1.4 - i * 0.24, 1.5 }, { 0, 0, 0.3 }, if i == 4 then "light" else "main")
		end
		s:sway({ "Tail1", "Tail2", "Tail3", "Tail4" }, { wind = 12 })
	end
	local breathe = { { "Body", "y", 0.09, 2 }, { "Head", "rx", 3, 2, 0.2 } }
	s:clip("idle", { length = 2, loop = true, waves = breathe })
	local jump = { length = 1.1, faces = { { 0, "happy" }, { 0.8, "open" } }, keys = { Body = { { 0, 0, 0, 0 }, { 0.2, 8, 0, 0, y = -0.5 }, { 0.5, -14, 0, 0, y = 1.6, e = "out" }, { 0.8, 4, 0, 0, y = -0.2, e = "in" }, { 1.1, 0, 0, 0 } } } }
	s:clip("appear", jump)
	s:clip("cheer", jump)
end

local function module(win: { kind: string, id: string }): ModuleScript?
	local looks = Shared:FindFirstChild("Looks")
	local folder = looks and looks:FindFirstChild(FOLDER[win.kind] or "")
	local found = folder and folder:FindFirstChild(win.id)
	return if found and found:IsA("ModuleScript") then found else nil
end

-- Which clip a winner plays: "climb" while it comes out of the ink, "arrive" when its colour floods in.
-- The second value is where in the clip to start.
function Wins.clip(kind: string, moment: string): (string, number)
	if moment == "climb" then
		return if kind == "book" then "rest" else "idle", 0
	end
	return if kind == "ally" then "cheer" else "appear", if kind == "book" then 0.5 else 0 -- a book skips its own entrance and just opens
end

-- The finished model sheet. Loaded once, shared by every show.
function Wins.sheet(win: { kind: string, id: string, element: string }): Sheet
	local key = win.kind .. win.id
	if sheets[key] then
		return sheets[key]
	end
	local look = module(win)
	local s = Kit.Sheet.new(win.id)
	local ok = false
	if look then
		ok = pcall(function()
			(require(look) :: any)(s, 0) -- books come with their plain cover
			s:finish()
		end)
	end
	if not ok then
		s = Kit.Sheet.new(win.id)
		standIn(s, win.kind, win.element)
		s:finish()
	end
	sheets[key] = s
	return s
end

function Wins.read(item: Item): Win
	local win: Win = {
		kind = item.kind, id = item.id, name = item.id, line = "", what = "", rarity = "common", rarityName = "Common", order = 1, element = "ink",
		isNew = item.isNew ~= false, star = item.star or 0, maxStar = 0, powers = {}, feed = item.feed, levels = item.levels,
		tall = 5.5, wide = 2.5, lift = 0, scale = 1, tone = Content.element.ink,
	}
	if item.kind == "beast" and Content.beast[item.id] then
		local beast = Content.beast[item.id]
		win.name, win.line, win.rarity, win.element = beast.name, beast.about, beast.rarity, beast.element
		win.what = elementName(beast.element) .. " beast"
		win.maxStar = Config.Beast.maxStar
		local share = (Config.Power.beast[beast.rarity] or 0) * (1 + Config.Power.beastStar * win.star)
		win.powers = {
			{ label = "Attack", text = beast.basic.name },
			{ label = "Special", text = beast.special.name },
			{ label = "Ultimate", text = beast.ultimate.name, big = true },
			{ label = "Power", text = "+" .. percent(share) },
		}
	elseif item.kind == "ally" and Content.knight[item.id] then
		local knight = Content.knight[item.id]
		local area = Content.area[knight.area]
		win.name, win.line, win.rarity = knight.name, knight.about, knight.rarity
		win.element = if area then area.element else "ink"
		win.what = "Ally knight"
		win.maxStar = Config.Ally.maxStar
		win.powers = {
			{ label = "Boost", text = knight.ally.text, big = true },
			{ label = "From", text = if area then area.name else "Nowhere" },
		}
	elseif item.kind == "book" and Content.book[item.id] then
		local book = Content.book[item.id]
		local spells = Content.spellsOf(item.id)
		win.name, win.line, win.rarity, win.element = book.name, book.about, book.rarity, book.element
		win.what = elementName(book.element) .. " grimoire"
		win.powers = {
			{ label = "Spells", text = `{spells.basic.name}, {spells.skill1.name}, {spells.skill2.name}` },
			{ label = "Burst", text = spells.burst.name, big = true },
			{ label = "Power", text = `x{Config.Power.rarity[book.rarity] or 1}` },
		}
	end
	local rarity = (Theme.Rarity :: { [string]: { name: string, color: Color3, order: number } })[win.rarity]
	if rarity then
		win.rarityName, win.order = rarity.name, rarity.order
	end
	local sheet = Wins.sheet(win)
	win.tone = Content.element[win.element] or win.tone
	if win.kind == "book" then
		-- a book hangs in the air around its middle, and is shown larger than you carry it
		win.scale = 1.7
		win.tall, win.wide = 2 * sheet.height * win.scale, sheet.radius * win.scale
		win.lift = win.tall / 2 + 1.1
	else
		win.tall, win.wide = math.clamp(sheet.height, 2, 9), math.clamp(sheet.radius, 1.2, 6)
	end
	return win
end

return Wins
