--!strict
-- The numbers that float around the forge. On top the luck and how it is made, on the left the ranks: the one this luck
-- reaches and what the next ones ask for, or the chance of each when there is a roll. On the right the magic it bends to
-- and how strong the forge makes the beast. Rules/Mix makes the numbers, this shows them.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Content = require(Shared:WaitForChild("Content"))
local Theme = require(Shared:WaitForChild("Theme"))
local Fmt = require(Shared:WaitForChild("Util"):WaitForChild("Fmt"))
local Parts = script.Parent.Parent.Parts
local Burst = require(Parts.Burst)
local Fit = require(Parts.Fit)
local Icon = require(Parts.Icon)
local Link = require(Parts.Link)
local Make = require(Parts.Make)
local Motion = require(Parts.Motion)
local Page = require(Parts.Page)
local Piece = require(Parts.Piece)
local Plate = require(Parts.Plate)
local Secret = require(Parts.Secret)

local C = Theme.Color
local at, px = Fit.at, Fit.px
local MIDDLE, CENTRE = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5)
local RIGHT = Enum.TextXAlignment.Right
local QUINT, QUAD, IN = Enum.EasingStyle.Quint, Enum.EasingStyle.Quad, Enum.EasingDirection.In

local Dials = {}

-- where the scene lies on the screen, in units: s = how large words are, side = how wide a quarter beside the forge is,
-- ledge = where the emblems on the ledge begin
export type Place = { w: number, h: number, left: number, right: number, s: number, side: number, x: number, ledge: number }
-- everything the numbers say at once
export type Now = {
	own: number, emblems: number, ink: number, luck: number, -- own luck x emblems x ink = luck. 1 = 100%
	ranks: { [string]: number }, -- units of every rank, and of "devil"
	lean: { [string]: number }, toward: string?, share: number, -- how much of each magic, and the strongest one
	beast: string?, units: number, -- who comes most likely, and how likely
	sure: Sure?, -- only where there is no roll
	factor: number, pairs: number, -- how many neighbours have the same magic, and what that makes
	rite: Rite?, -- only while a Devil Emblem lies in a bowl
	locked: boolean?, -- no devil can come out of these emblems
}
-- the rank this luck reaches, the luck every rank asks for, who comes, and what that is for this player
export type Sure = { rank: string, asks: { [string]: number }, name: string, met: string }
-- what the rite of a devil asks for, what of it is there, and the chance of one forge when it is all there, in percent
export type Rite = { emblems: number, of: number, luck: number, lucky: boolean, ink: boolean, chance: number }
type Show = (Now, boolean) -> () -- true = an emblem has just landed or left, so the numbers may jump

-- 3.01 -> 301%
function Dials.whole(luck: number): string
	local n = math.floor(luck * 100 + 0.5)
	if n < 1e5 then
		local s = tostring(n)
		return (if n >= 1000 then string.sub(s, 1, -4) .. "," .. string.sub(s, -3) else s) .. "%"
	end
	return Fmt.number(n) .. "%"
end
local whole = Dials.whole

-- short enough to float. The long list behind Details has every digit
local function percent(units: number): string
	local p = units / 1000
	if p >= 10 then
		return string.format("%.1f%%", p)
	elseif p >= 1 then
		return string.format("%.2f%%", p)
	elseif p > 0 and p < 0.0005 then
		return "<0.001%"
	end
	local s = string.gsub(string.format("%.3f", p), "0+$", "")
	return string.gsub(s, "%.$", "") .. "%"
end

-- ───────────── luck ─────────────

-- the more luck, the hotter the number: from this luck on it is drawn in these two colours, above and below
local HEAT: { { any } } = {
	{ 0, C.parchment, C.goldPale },
	{ 1.5, C.goldPale, C.gold },
	{ 4, Color3.fromHex("FFE9A8"), Color3.fromHex("FFA02E") },
	{ 12, Color3.fromHex("FFF6D6"), Color3.fromHex("FF8A1C") },
}

local function luck(holder: Frame, s: number): Show
	-- how it is made: you, times the emblems, times the ink
	local row = Make.box(holder, at(1, 0, 0, 19 * s), at(0, 0, 0, 5 * s), { Name = "Made" })
	Make.list(row, true, 5 * s, { HorizontalAlignment = Enum.HorizontalAlignment.Center })
	local size = math.max(15, 16 * s)
	local function part(order: number, icon: string, color: Color3, first: boolean): (Frame, TextLabel)
		local cell = Make.box(row, at(0, 0, 0, size), nil, { AutomaticSize = Enum.AutomaticSize.X, LayoutOrder = order, Name = icon })
		Make.list(cell, true, 4 * s)
		if not first then
			Make.outline(Make.word(cell, "label", size * 0.9, "x", C.textQuiet, { LayoutOrder = 1 }), C.ink, 1.4)
		end
		local box = Make.box(cell, at(0, size * 1.1, 0, size * 1.1), nil, { LayoutOrder = 2 })
		local sign = Icon.draw(box, icon, size * 1.1, color, C.ink, C.white)
		sign.AnchorPoint, sign.Position = MIDDLE, CENTRE
		local word = Make.word(cell, "number", size, "", C.parchment, { LayoutOrder = 3 })
		Make.outline(word, C.ink, 1.6)
		return cell, word
	end
	local _, you = part(1, "allies", C.parchment, true)
	local _, loot = part(2, "lootgem", C.gold, false)
	local inkCell, ink = part(3, "ink", Content.rank.E.color, false)

	-- the fire burns right behind it, so it stands on a breath of darkness
	Make.glow(holder, at(0.95, 0, 0, 104 * s), at(0.5, 0, 0, 46 * s), C.ink, 0.62, { ZIndex = 0, Name = "Dark" })
	local line = Make.box(holder, at(1, 0, 0, 56 * s), at(0, 0, 0, 22 * s), { Name = "Luck" })
	Make.list(line, true, 9 * s, { HorizontalAlignment = Enum.HorizontalAlignment.Center })
	local word = Make.word(line, "title", 34 * s, "Luck", C.goldPale, { LayoutOrder = 1 })
	Make.outline(word, C.ink, 2.4 * s)
	local big = Make.word(line, "number", 58 * s, "", C.white, { LayoutOrder = 2, Name = "Number" })
	Make.outline(big, C.ink, 3 * s)
	local heat = Make.blend(big, 90, C.goldPale, C.gold)

	local before: number? = nil
	return function(now, loud)
		you.Text, loot.Text = whole(now.own), whole(now.emblems)
		inkCell.Visible, ink.Text = now.ink > 1, tostring(now.ink)
		Motion.roll(big, now.luck, whole, 0.4)
		for _, step in HEAT do
			if now.luck >= step[1] then
				heat.Color = ColorSequence.new(step[2], step[3])
			end
		end
		local gain = now.luck - (before or now.luck)
		before = now.luck
		if not loud or math.abs(gain) <= 0.004 then
			return
		end
		Link.sound(if gain > 0 then "dial.up" else "dial.down")
		Motion.beat(big, if gain > 0 then 1.42 else 0.84)
		Motion.beat(loot, 1.3)
		if gain > 0 then
			Burst.sparks(holder, at(0.5, 40 * s, 0, 50 * s), C.goldPale, { count = 14, reach = 120 * s, size = 10 * s })
			Burst.ring(holder, at(0.5, 40 * s, 0, 50 * s), C.gold, 60 * s, 230 * s, 0.35)
			Burst.rise(holder, at(0.5, 128 * s, 0, 66 * s), "+" .. whole(gain), C.easy, 22 * s)
		end
	end
end

-- ───────────── the ranks ─────────────

local STEP = 21 -- units of a row at size 1
local BEND = 26 -- the ladder leans around the forge: how far its ends come in
local BAR = 0.62 -- room for the way to the next rank, in rows
local LOCK = 0.78 -- and for the line under the devil
local LETTER = 0.31 -- how wide a letter is, as a share of its height

-- How a rank looks right now. words = what it says instead of its chance, veil = out of reach, way = how far the luck has come
-- from this rank to the next one, for a bar above it
type Look = { size: number, shines: boolean, veil: boolean, color: Color3, words: string?, way: number? }

-- A roll: the likelier a rank, the larger it stands there, so luck visibly climbs up.
local function rolled(now: Now, ids: { string }): { Look }
	local top, best = 1, 0
	for i, id in ids do
		local units = if id == "devil" then 0 else now.ranks[id] or 0
		if units > 0 and units >= top then
			top, best = units, i
		end
	end
	local out: { Look } = {}
	for i, id in ids do
		local units = now.ranks[id] or 0
		out[i] = {
			size = if id == "devil" then 1 elseif units > 0 then 0.84 + 0.72 * (units / top) ^ 0.6 else 0.8,
			shines = i == best, veil = false, color = if i == best then C.white else C.parchment,
		}
	end
	return out
end

-- No roll: the rank that the luck reaches stands there large with its beast, and the ones above it say how much luck they
-- ask for. As long as the forge is empty, the lowest one that can come is the next.
local function climbed(now: Now, sure: Sure, ids: { string }): { Look }
	local reached = if now.beast then table.find(ids, sure.rank) else nil
	local following: number? = nil
	for i = #ids, 1, -1 do
		if sure.asks[ids[i]] and not following and (not reached or i < reached) then
			following = i
		end
	end
	local out: { Look } = {}
	for i, id in ids do
		local ask, shines = sure.asks[id], i == reached
		local look: Look = { size = 0.86, shines = shines, veil = not ask or not reached or i < reached, color = C.textQuiet, words = "" }
		if id == "devil" then
			look.size, look.color, look.words = 1, C.parchment, nil
		elseif shines then
			look.size, look.color, look.words = 1.42, C.white, sure.name
			if following then
				look.way = math.clamp((now.luck - ask) / (sure.asks[ids[following]] - ask), 0, 1)
			end
		elseif i == following then
			look.size, look.color, look.words = 1.12, C.goldPale, if ask > 0 then `{whole(ask)} luck` else "Any luck"
		elseif ask and look.veil then
			look.words = whole(ask)
		end
		out[i] = look
	end
	return out
end

-- One line for every rank, the best on top. wide = the room until the emblems on the ledge
local function ranks(holder: Frame, s: number, wide: number, high: number): Show
	type Row = { box: Frame, grow: UIScale, words: TextLabel, light: Frame, veil: Frame?, lock: Frame?, before: string? }
	local rows: { Row } = {}
	local ids = { "devil" }
	for i = #Content.ranks, 1, -1 do
		table.insert(ids, Content.ranks[i].id)
	end
	for _, id in ids do
		local devil = id == "devil"
		local rank = if devil then Content.devil else Content.rank[id]
		local box = Make.box(holder, at(0, 150, 0, STEP), nil, { AnchorPoint = Vector2.new(0, 0.5), Name = `Rank{id}` })
		local light = Make.glow(box, at(0, 170, 0, 52), at(0, 34, 0.5, 0), rank.color, 0.45, { Visible = false, ZIndex = 0, Name = "Light" })
		local stone = Piece.rank(box, id, if devil then 25 else 20, at(0, 12, 0.5, 0), { ZIndex = 3 })
		local words = Page.loud(box, "number", 18, "", C.parchment, { Size = at(1, -26, 1, 0), Position = at(0, if devil then 29 else 26, 0, 0), ZIndex = 4, Name = `Chance{id}` })
		local lock: Frame?, veil: Frame? = nil, nil
		if devil then
			Page.loud(box, "title", 20, "Devil", rank.light, { Size = at(1, -72, 1, 0), Position = at(0, 72, 0, 0), ZIndex = 3 })
			lock = Make.box(box, UDim2.fromScale(1, 1), nil, { ZIndex = 4, Name = "Lock", Visible = false })
			Plate.gem(lock :: Frame, at(0, 22, 1, -1), 17, C.ink)
			local sign = Icon.draw(lock :: Frame, "lock", 11, C.goldPale, C.ink)
			sign.AnchorPoint, sign.Position = MIDDLE, at(0, 22, 1, -1)
			Page.loud(lock :: Frame, "label", 14.5, `From level {Secret.from}`, C.goldPale, { Size = at(1, 0, 0, 15), Position = at(0, 34, 1, -1) })
		else
			veil = Plate.gem(stone, CENTRE, 18, C.ink, { BackgroundTransparency = 0.45, ZIndex = 4, Name = "Veil", Visible = false })
		end
		table.insert(rows, { box = box, grow = Make.new("UIScale", box, { Name = "Pop" }), words = words, light = light, veil = veil, lock = lock })
	end
	-- how far the luck has come to the next rank
	local bar = Make.box(holder, at(0, 96 * s, 0, 7 * s), nil, { AnchorPoint = Vector2.new(0, 0.5), BackgroundColor3 = C.ink, ZIndex = 4, Name = "Way", Visible = false })
	Make.corner(bar, 2)
	Make.stroke(bar, C.goldDeep, 1.2)
	local fill = Make.box(bar, UDim2.fromScale(0, 1), nil, { BackgroundColor3 = C.gold, Name = "Fill" })
	Make.corner(fill, 2)

	local function bend(middle: number): number
		local t = 2 * middle / high - 1
		return BEND * s * t * t
	end
	-- a rank that says something. room = until the emblems, at the size it has
	local function say(row: Row, i: number, look: Look, words: string, room: number, loud: boolean)
		Motion.roll(row.words, i, function()
			return words
		end, 0.01)
		row.words.TextSize = px(math.min(18, room / (math.max(1, #words) * LETTER)))
		row.words.TextTransparency, row.words.TextColor3 = 0, look.color
		if loud and look.shines and row.before ~= words then
			Motion.beat(row.words, 1.25)
		end
		row.before = words
	end
	-- a rank with its chance. It lights up green when that has grown
	local function count(row: Row, look: Look, units: number, loud: boolean)
		Motion.roll(row.words, units, percent, 0.4)
		row.words.TextSize, row.words.TextTransparency = px(18), if units > 0 or row.lock then 0 else 0.55
		local grown = units - (tonumber(row.before) or units)
		if loud and grown ~= 0 then
			row.words.TextColor3 = if grown > 0 then C.easy else C.textQuiet
			Motion.over(row.words, 0.8, { TextColor3 = look.color })
		elseif not loud then
			row.words.TextColor3 = look.color
		end
		row.before = tostring(units)
	end

	return function(now, loud)
		local looks = if now.sure then climbed(now, now.sure, ids) else rolled(now, ids)
		local function above(i: number): number -- room over a row
			return if looks[i].way then BAR else 0
		end
		local function below(i: number): number
			return if rows[i].lock and now.locked then LOCK else 0
		end
		local sum, way = 0, nil :: number?
		for i, look in looks do
			sum += look.size + above(i) + below(i)
			way = way or look.way
		end
		local fit = math.min(1.3 * s, high / (STEP * sum))
		local y = (high - STEP * sum * fit) / 2
		local seconds = if loud then 0.26 else 0.01
		bar.Visible = way ~= nil
		for i, row in rows do
			local look = looks[i]
			if look.way then
				local middle = y + STEP * BAR * fit / 2
				Motion.over(bar, seconds, { Position = at(0, bend(middle) + 38 * fit, 0, middle) }, QUINT)
				Motion.over(fill, if loud then 0.4 else 0.01, { Size = UDim2.fromScale(look.way, 1) }, QUINT)
			end
			local grow = look.size * fit
			y += STEP * above(i) * fit
			local middle = y + STEP * grow / 2
			-- the lowest rank moves first, so it runs up the ladder
			local wait = if loud then (#rows - i) * 0.018 else 0
			Motion.over(row.grow, seconds, { Scale = grow }, Enum.EasingStyle.Back, nil, wait)
			Motion.over(row.box, seconds, { Position = at(0, bend(middle), 0, middle) }, QUINT, nil, wait)
			row.light.Visible = look.shines
			if row.veil then
				row.veil.Visible = look.veil
			end
			if row.lock then
				row.lock.Visible = now.locked == true
			end
			if look.words then
				say(row, i, look, look.words, (wide - bend(middle)) / grow - 26, loud)
			else
				count(row, look, now.ranks[ids[i]] or 0, loud)
			end
			y += STEP * (grow + below(i) * fit)
		end
	end
end

-- ───────────── what it bends to ─────────────

-- the magic of the emblems in signs and shares, and the beast that comes most likely
local function lean(holder: Frame, c: number): Show
	local name = Page.loud(holder, "title", 28 * c, "", C.white, { Size = at(1, 0, 0, 28 * c), TextXAlignment = RIGHT, Name = "Toward" })
	local row = Make.box(holder, at(1, 0, 0, 26 * c), at(0, 0, 0, 31 * c), { Name = "Signs" })
	Make.list(row, true, 9 * c, { HorizontalAlignment = Enum.HorizontalAlignment.Right })
	local who = Page.loud(holder, "label", math.max(16, 18 * c), "", C.parchment, { Size = at(1, 0, 0, 20 * c), Position = at(0, 0, 0, 60 * c), TextXAlignment = RIGHT, Name = "Beast" })
	local cells: { [string]: { box: Frame, words: TextLabel } } = {}
	for id, magic in Content.element do
		local box = Make.box(row, at(0, 0, 0, 26 * c), nil, { AutomaticSize = Enum.AutomaticSize.X, Visible = false, Name = magic.name })
		Make.list(box, true, 3 * c)
		local face = Make.box(box, at(0, 24 * c, 0, 24 * c), nil, { BackgroundColor3 = magic.main, LayoutOrder = 1 })
		Make.round(face)
		Make.stroke(face, C.ink, 1.6 * c)
		local sign = Icon.draw(face, id, 17 * c, Make.over(magic.main), magic.main, magic.light)
		sign.AnchorPoint, sign.Position = MIDDLE, CENTRE
		local words = Make.word(box, "number", math.max(15, 16 * c), "", C.white, { LayoutOrder = 2 })
		Make.outline(words, C.ink, 1.6)
		cells[id] = { box = box, words = words }
	end
	return function(now, loud)
		for id, cell in cells do
			local share = now.lean[id] or 0
			local new = share > 0 and not cell.box.Visible
			cell.box.Visible, cell.box.LayoutOrder = share > 0, math.floor((1 - share) * 100)
			cell.words.Text = whole(share)
			if new and loud then
				Motion.pop(cell.box, 1.9, "quick")
			end
		end
		local magic = if now.toward then Content.element[now.toward] else nil
		local words = if magic then `Bends to {string.lower(magic.name)}` elseif now.sure then "" else "Any kind of beast"
		if words ~= name.Text and loud then
			Motion.beat(name, 1.22)
		end
		name.Text, name.TextColor3 = words, if magic then magic.light else C.parchment
		local beast = if now.beast then Content.beast[now.beast] else nil
		who.Text = if not beast then "" elseif now.sure then now.sure.met else `{beast.name} {percent(now.units)}`
	end
end

-- ───────────── forge factor ─────────────

local function factor(holder: Frame, c: number): Show
	local number = Page.loud(holder, "number", 31 * c, "", C.gold, { Size = at(1, 0, 0, 31 * c), TextXAlignment = RIGHT, Name = "Factor" })
	local why = Page.loud(holder, "label", math.max(15, 16 * c), "", C.parchment, { Size = at(1, 0, 0, 18 * c), Position = at(0, 0, 0, 31 * c), TextXAlignment = RIGHT, Name = "Why" })
	local before = 1
	return function(now, loud)
		number.Text = `Forge x{string.format("%.2f", now.factor)}`
		why.Text = if now.pairs == 5 then "The ring is closed" elseif now.pairs == 0 then "Match neighbours" elseif now.pairs == 1 then "1 pair matches" else `{now.pairs} pairs match`
		if loud and now.factor > before + 0.001 then
			Motion.beat(number, 1.35)
			number.TextColor3 = C.white
			Motion.over(number, 0.5, { TextColor3 = C.gold })
		end
		before = now.factor
	end
end

-- ───────────── the rite of a devil ─────────────

-- three things that have to come together, each with a tick once it is there. It promises nothing, and says so
local function rite(holder: Frame, c: number): Show
	local size = math.max(15, 18 * c)
	Page.loud(holder, "title", 26 * c, "Devil rite", Content.devil.light, { Size = at(1, 0, 0, 26 * c), TextXAlignment = RIGHT })
	local rows: { { box: Frame, words: TextLabel, on: boolean? } } = {}
	for i = 1, 3 do
		local y = (30 + (i - 1) * 24) * c
		rows[i] = {
			box = Make.box(holder, at(0, 20 * c, 0, 20 * c), at(1, -20 * c, 0, y), { Name = `Tick{i}` }),
			words = Page.loud(holder, "label", size, "", C.parchment, { Size = at(1, -27 * c, 0, 20 * c), Position = at(0, 0, 0, y), TextXAlignment = RIGHT }),
		}
	end
	local sum = Page.loud(holder, "label", size, "", C.goldPale, { Size = at(1, 0, 0, 20 * c), Position = at(0, 0, 0, 104 * c), TextXAlignment = RIGHT })
	Page.loud(holder, "label", math.max(14, 15 * c), "Nothing is promised", C.textQuiet, { Size = at(1, 0, 0, 18 * c), Position = at(0, 0, 0, 124 * c), TextXAlignment = RIGHT })
	return function(now, loud)
		local it = now.rite
		holder.Visible = it ~= nil
		if not it then
			return
		end
		local words = { `{it.emblems} of {it.of} Devil Emblems`, `{whole(it.luck)} luck`, "Devil Ink" }
		for i, on in { it.emblems >= it.of, it.lucky, it.ink } do
			local row = rows[i]
			row.words.Text, row.words.TextColor3 = words[i], if on then C.white else C.textQuiet
			if row.on ~= on then
				row.box:ClearAllChildren()
				local sign = Icon.draw(row.box, if on then "check" else "close", if on then 18 * c else 12 * c, if on then C.easy else C.textQuiet, C.ink)
				sign.AnchorPoint, sign.Position = MIDDLE, CENTRE
				if on and loud then
					Motion.pop(row.box, 2, "quick")
				end
				row.on = on
			end
		end
		sum.Text = `All three: {it.chance}% on this forge`
	end
end

-- ───────────── all of them ─────────────

export type Group = {
	holder: (name: string, w: number, h: number, x: number, y: number, dx: number, dy: number) -> Frame,
	slide: (boolean) -> (), strain: (number) -> (), swallow: (Vector2) -> (),
}
export type Dials = { show: Show, slide: (boolean) -> (), strain: (number) -> (), swallow: (Vector2) -> () }

-- things that float around the forge together
function Dials.group(layer: Instance): Group
	local all: { { box: Frame, grow: UIScale, home: UDim2, away: UDim2 } } = {}
	return {
		-- one of them, by its corner. It waits outside the screen, dx and dy away, until it slides in
		holder = function(name, w, h, x, y, dx, dy)
			local home = at(0, x + w / 2, 0, y + h / 2)
			local box = Make.box(layer, at(0, w, 0, h), home + at(0, dx, 0, dy), { AnchorPoint = MIDDLE, ZIndex = 4, Name = name })
			table.insert(all, { box = box, grow = Make.new("UIScale", box, { Name = "Pop" }), home = home, away = home + at(0, dx, 0, dy) })
			return box
		end,
		-- in from the edges, or out over them
		slide = function(on)
			for i, one in all do
				if on then
					one.grow.Scale = 1
					one.box.Position = one.away
					Motion.over(one.box, 0.3, { Position = one.home }, QUINT, nil, (i - 1) * 0.035)
				else
					Motion.over(one.box, 0.14, { Position = one.away }, QUAD, IN)
				end
			end
		end,
		-- they tremble while the forge is under pressure, more and more
		strain = function(share)
			local far = if Motion.calm() then 0 else 5 * share * share
			for _, one in all do
				one.box.Position = one.home + UDim2.fromOffset(px(far * (math.random() * 2 - 1)), px(far * (math.random() * 2 - 1)))
			end
		end,
		-- and then the forge pulls them in
		swallow = function(mould)
			for _, one in all do
				Motion.over(one.box, 0.16, { Position = UDim2.fromOffset(mould.X, mould.Y) }, QUAD, IN)
				Motion.over(one.grow, 0.16, { Scale = 0 }, QUAD, IN)
			end
		end,
	}
end

function Dials.new(layer: Instance, place: Place): Dials
	local s = place.s
	local group = Dials.group(layer)
	local holder = group.holder
	-- the words must not cover the forge, so they are as large as a quarter of the screen allows
	local c = math.min(s, place.side / 168)
	local from, to = Fit.top + 2, place.h - 62 * s
	local edge = place.w - place.right - 12
	local kind = holder("Lean", 230 * c, 82 * c, edge - 230 * c, 60, 260 * c, 0)
	local strength = holder("Factor", 230 * c, 50 * c, edge - 230 * c, 60 + 92 * c, 260 * c, 0)
	local show = {
		luck(holder("Luck", 360 * s, 80 * s, place.x - 180 * s, 0, 0, -110 * s), s),
		ranks(holder("Ranks", place.side, to - from, place.left + 10, from, -place.side - 60, 0), s, place.ledge - place.left - 16, to - from),
		lean(kind, c),
		factor(strength, c),
		rite(holder("Rite", 230 * c, 144 * c, edge - 230 * c, 60, 260 * c, 0), c),
	}
	return {
		show = function(now, loud)
			-- a rite needs all the room on the right
			kind.Visible, strength.Visible = now.rite == nil, now.rite == nil
			for _, fn in show do
				fn(now, loud)
			end
		end,
		slide = group.slide, strain = group.strain, swallow = group.swallow,
	}
end

return Dials
