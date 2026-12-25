--!strict
-- Turns one item of the Reveal event into everything the show needs: name, rarity, powers and the model.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Shared
local Kit = require(Shared.Kit)
local Content = require(Shared.Content)
local Config = require(Shared.Config)
local Bond = require(Shared.Rules.Bond)
local Loot = require(Shared.Rules.Loot)
local Bits = require(script.Parent.Bits)
local Devil = require(script.Parent.Devil)
local Ranks = require(script.Parent.Ranks)

type Sheet = Kit.Sheet
-- one entry of Reveal.items
export type Item = {
	kind: string, id: string, isNew: boolean?, star: number?, feed: number?, levels: number?,
	rank: string?, -- F to SS, only for forged beasts
	devil: boolean?,
	from: string?, -- the rank it had before this double made it better
	ultra: number?, -- what a double gave to the Ultra Luck bar
	factor: number?, -- the forge factor of a beast, before the player's own hand
	level: number?, -- the level its emblems came from: a higher one makes it stronger
}
-- sign = its ink drawing and paint = its colours, the same as on the fight buttons. wide = needs the whole line
export type Power = { label: string, text: string, sign: string, paint: string, big: boolean?, wide: boolean? }
export type Win = {
	kind: string, -- beast ally book
	id: string,
	name: string,
	line: string, -- one short sentence
	what: string, -- "Water beast"
	order: number, -- how big the show gets, 1 to 6
	steps: { Ranks.Step }, -- the gates on its way, lowest first
	step: number, -- the last gate it reaches
	color: Color3,
	paint: string, -- the coat of the shelves that belongs to it
	sting: string, -- the sound of its arrival
	letter: string?, -- its rank, if it has one
	grade: string, -- the word for it on the card
	devil: boolean,
	look: Ranks.Look?, -- the light and the sign of a devil
	from: string?,
	ultra: number?,
	element: string,
	isNew: boolean,
	star: number,
	maxStar: number,
	powers: { Power },
	worth: string?, -- how strong it makes you
	share: number?, -- the same as a number, before the forge factor: 0.4 = 40% more power
	factor: number, -- how well it was forged, 1 and up
	feed: number?, -- what a double gave the book, and the levels it gained from it
	levels: number?,
	tall: number,
	wide: number,
	lift: number, -- how high its middle floats, 0 for everything with feet
	scale: number,
	pale: number, -- how light its colours are, 0 to 1. What stands behind it is chosen by this
	tone: { main: Color3, light: Color3, deep: Color3, glow: Color3 },
}

local Wins = {}
local FOLDER: { [string]: string } = { beast = "Beasts", ally = "Knights", book = "Grimoires" }
local sheets: { [string]: Sheet } = {}

-- 0.04 is "4%", 25 is "2,500%"
function Wins.percent(x: number): string
	local words = tostring(math.floor(x * 100 + 0.5))
	while true do
		local more, n = string.gsub(words, "^(%d+)(%d%d%d)", "%1,%2")
		words = more
		if n == 0 then
			return words .. "%"
		end
	end
end

local function elementName(id: string): string
	local e = Content.element[id]
	return if e then e.name else "Ink"
end

-- one attack on the card, with the drawing of its shape
local function cast(label: string, attack: any, paint: string): Power
	local shape: string = attack.shape or "burst"
	if shape == "bolt" and (attack.count or 1) > 1 then
		shape = "bolts"
	end
	return { label = label, text = attack.name, sign = shape, paint = paint, big = paint == "gold" }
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

-- A beast's own entrance starts out of sight: under the ground, or high in the air. In here it has already climbed out,
-- so its entrance starts where the body is back in its place. One that lands with a roar starts just before it lands.
-- One of the ten devils has a roar of its own for this moment.
local function arrival(sheet: Sheet): string
	return if sheet.clips.roar then "roar" elseif sheet.clips.appear then "appear" else "rise"
end
local entrances: { [Sheet]: number } = {}
local function entrance(sheet: Sheet): number
	if entrances[sheet] then
		return entrances[sheet]
	end
	local own = arrival(sheet)
	local clip, from = sheet.clips[own], 0
	if clip then
		local function middle(pose: any): Vector3
			local sum, all = Vector3.zero, 0
			for _, shape in sheet.shapes do
				if shape.on ~= "big" and shape.on ~= "drained" then
					local much = shape.size.X * shape.size.Y * shape.size.Z
					sum += (pose.world[shape.bone] * shape.offset).Position * much
					all += much
				end
			end
			return sum / math.max(all, 0.001)
		end
		local pose = Kit.Pose.new(sheet)
		pose:play("idle", { fade = 0 })
		pose:update(CFrame.new(), 1 / 60)
		local home = middle(pose)
		pose:play(own, { fade = 0 })
		for i = 1, math.floor(clip.length / 0.05) do
			pose:update(CFrame.new(), 0.05)
			if (middle(pose) - home).Magnitude > sheet.height * 0.15 then
				from = i * 0.05
			end
		end
		for _, cue in clip.cues or {} do
			if cue[2] == "roar" then
				from = math.max(0, cue[1] - Devil.Rear)
			end
		end
		from = math.min(from, clip.length * 0.8)
	end
	entrances[sheet] = from
	return from
end

-- How high a creature really reaches when it stands there, horns and hovering included. Its own height also counts wings
-- that it spreads now and then.
local tops: { [Sheet]: number } = {}
local function reach(sheet: Sheet): number
	if not tops[sheet] then
		local pose, top = Kit.Pose.new(sheet), 1
		pose:play("idle", { fade = 0 })
		pose:update(CFrame.new(), 1 / 60)
		for _, shape in sheet.shapes do
			if shape.on ~= "big" and shape.on ~= "drained" then
				local at, half = pose.world[shape.bone] * shape.offset, shape.size / 2
				top = math.max(top, at.Position.Y + math.abs(at.RightVector.Y) * half.X + math.abs(at.UpVector.Y) * half.Y + math.abs(at.LookVector.Y) * half.Z)
			end
		end
		tops[sheet] = top
	end
	return tops[sheet]
end

-- Which clip a winner plays: "climb" while it comes out of the ink, "arrive" when its colour floods in, "joy" and "calm" while its card is up.
-- The second value is where in the clip to start.
function Wins.clip(kind: string, moment: string, sheet: Sheet): (string?, number)
	if moment == "climb" or moment == "calm" then
		return if kind == "book" then "rest" else "idle", 0
	elseif moment == "joy" then
		return if kind == "ally" then "cheer" elseif kind == "beast" then "happy" else nil, 0
	elseif kind == "ally" then
		return "cheer", 0
	end
	return arrival(sheet), if kind == "book" then 0.5 else entrance(sheet) -- a book skips its own entrance and just opens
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

-- how light its colours are on the whole, 0 black to 1 white
local pales: { [Sheet]: number } = {}
local function pale(sheet: Sheet): number
	if not pales[sheet] then
		local sum, all = 0, 0.001
		for _, shape in sheet.shapes do
			if shape.on ~= "big" and shape.on ~= "drained" then
				local c, z = Kit.Sheet.color(sheet, shape.color), shape.size
				local area = z.X * z.Y + z.Y * z.Z + z.X * z.Z
				sum += (0.3 * c.R + 0.59 * c.G + 0.11 * c.B) * area
				all += area
			end
		end
		pales[sheet] = sum / all
	end
	return pales[sheet]
end

function Wins.read(item: Item): Win
	local devil = item.kind == "beast" and (item.devil == true or item.rank == "DEVIL")
	local look = if devil then Ranks.look(item.id) else nil
	local win: Win = {
		kind = item.kind, id = item.id, name = item.id, line = "", what = "", element = "ink",
		order = 1, steps = Ranks.rarity, step = 1, color = Ranks.rarity[1].color, paint = "", sting = "library.common", letter = nil, grade = "", devil = devil, look = look,
		isNew = item.isNew ~= false, star = item.star or 0, maxStar = 0, powers = {}, feed = item.feed, levels = item.levels, from = item.from, ultra = item.ultra,
		factor = math.max(1, item.factor or 1), tall = 5.5, wide = 2.5, lift = 0, scale = 1, pale = 0.5, tone = Content.element.ink,
	}
	local rarity = "common"
	if item.kind == "beast" and Content.beast[item.id] then
		local beast = Content.beast[item.id]
		win.name, win.line, rarity, win.element = beast.name, beast.about, beast.rarity, beast.element
		win.what = elementName(beast.element) .. " beast"
		win.maxStar = Config.Beast.maxStar
		-- counted by the same rule as in the fight, so the card never promises anything else
		win.share = if devil or item.rank
			then Loot.beastShare(item.id, { rank = item.rank, star = win.star, level = item.level, factor = 1 })
			else (Config.Power.beast[beast.rarity] or 0) * Bond.strength(win.star)
		win.powers = { cast("Attack", beast.basic, "main"), cast("Special", beast.special, "light"), cast("Ultimate", beast.ultimate, "gold") }
		win.powers[3].wide = true
		win.worth = `+{Wins.percent((win.share :: number) * win.factor)} power`
	elseif item.kind == "ally" and Content.knight[item.id] then
		local knight = Content.knight[item.id]
		local area = Content.area[knight.area]
		win.name, win.line, rarity = knight.name, knight.about, knight.rarity
		win.element = if area then area.element else "ink"
		win.what = "Ally knight"
		win.maxStar = Config.Ally.maxStar
		win.powers = {
			{ label = "Boost", text = knight.ally.text, sign = "up", paint = "gold", big = true, wide = true },
			{ label = "From", text = if area then area.name else "Nowhere", sign = "map", paint = "main", wide = true },
		}
	elseif item.kind == "book" and Content.book[item.id] then
		local book = Content.book[item.id]
		local spells = Content.spellsOf(item.id)
		win.name, win.line, rarity, win.element = book.name, book.about, book.rarity, book.element
		win.what = elementName(book.element) .. " grimoire"
		win.powers = { cast("Attack", spells.basic, "main"), cast("First skill", spells.skill1, "deep"), cast("Second skill", spells.skill2, "light"), cast("Burst", spells.burst, "gold") }
		local times = Config.Power.rarity[book.rarity] or 1
		win.worth = if times > 1 then `x{times} power` else nil
	end
	if item.rank or devil then
		win.steps, win.step = Ranks.beast, if devil then #Ranks.beast else Ranks.find(Ranks.beast, item.rank :: string)
	else
		win.step = Ranks.find(Ranks.rarity, rarity)
	end
	local step = if devil then Ranks.devil else win.steps[win.step]
	win.order, win.color, win.grade = step.order, step.color, if item.rank and not devil then "Rank " .. step.name else step.name
	win.letter = if item.rank or devil then step.name else nil
	win.paint = if step.order >= 4 then step.id else ""
	win.sting = if devil then "library.devil" else "library." .. Ranks.rarity[step.order].id
	local sheet = Wins.sheet(win)
	win.tone = Content.element[win.element] or win.tone
	local owner: string? = if win.kind == "book" and Content.book[item.id] then (Content.book[item.id] :: any).withBeast else nil
	local his = if owner then Ranks.look(owner) else nil
	if his and his.ink then -- the grimoire of one of the ten has their colours, not those of its magic or its rarity
		win.color, win.tone = his.color, { main = his.color, light = his.flame, deep = his.deep, glow = his.color }
	end
	if look then
		win.color, win.paint, win.what = look.color, look.paint, look.title
		win.tone = { main = look.color, light = look.flame, deep = look.deep, glow = look.color }
	end
	win.pale = pale(sheet)
	if win.kind == "book" then
		-- a book hangs in the air around its middle, and is shown larger than you carry it
		win.scale = 1.7
		win.tall, win.wide = 2 * sheet.height * win.scale, sheet.radius * win.scale
		win.lift = win.tall / 2 + 1.1
	else
		if win.devil then
			win.scale = math.clamp(11 / math.max(1, sheet.height), 0.8, 2.2) -- it towers over everything else
		else
			win.scale = math.clamp(13.5 / reach(sheet), 0.7, 1) -- the greatest beasts would not fit in the picture
		end
		win.tall, win.wide = math.clamp(sheet.height * win.scale, 2, 12), math.clamp(sheet.radius * win.scale, 1.2, 8)
	end
	return win
end

-- What the player threw in, as the twenty things that fly into the ink. nil = torn pages, as before.
function Wins.loot(list: { { id: string, n: number? } }?): { Bits.Loot }?
	local known = Content.lootItem
	if not list or not list[1] then
		return nil
	end
	local kinds: { { loot: Bits.Loot, n: number, used: number } } = {}
	for _, entry in list do
		local item = known[entry.id]
		if item then
			table.insert(kinds, { loot = { id = entry.id, light = item.light }, n = math.max(1, entry.n or 1), used = 0 })
		end
	end
	if #kinds == 0 then
		return nil
	end
	-- everything that went in shows up at least once, what there was most of shows up most
	local out: { Bits.Loot } = {}
	for i = 1, 20 do
		local pick = kinds[1]
		for _, kind in kinds do
			if math.sqrt(kind.n) / (kind.used + 0.5) > math.sqrt(pick.n) / (pick.used + 0.5) then
				pick = kind
			end
		end
		pick.used += 1
		out[i] = pick.loot
	end
	return out
end

-- The emblems in the five bowls of the forge, in their order.
function Wins.emblems(list: { { id: string, n: number? } }?): { Bits.Loot }
	local out: { Bits.Loot } = {}
	for _, entry in list or {} do
		local item = Content.lootItem[entry.id]
		if item and #out < 5 then
			table.insert(out, { id = entry.id, light = item.light })
		end
	end
	return out
end

-- Sorts out one Reveal: who gets the show, the grimoire that came with a devil, and the list for the end if there is more.
function Wins.best(items: { Item }): (Win, Win?, { Win }?)
	local all: { Win } = {}
	local pick, score = 1, -1
	for i, item in items do
		local win = Wins.read(item)
		all[i] = win
		local s = (if win.devil then 1000 else 0) + win.order * 100 + win.step * 10 + (if win.isNew then 5 else 0)
		if s > score then
			pick, score = i, s
		end
	end
	local win = all[pick]
	local gift = if win.devil and all[pick + 1] and all[pick + 1].kind == "book" then all[pick + 1] else nil
	return win, gift, if #all > (if gift then 2 else 1) then all else nil
end

return Wins
