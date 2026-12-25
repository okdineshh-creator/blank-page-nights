--!strict
-- Everything written on the screen during the show: title, tap hint, counter, Skip, rarity steps and the winner's card.
-- Drawn fresh every frame with a pen, so the game (Overlay.luau) and the preview tool show the same thing.
-- The pen's paper is at least 375 high and 667 wide, whatever the screen.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Shared
local Content = require(Shared.Content)
local Kit = require(Shared.Kit)
local Theme = require(Shared.Theme)
local Forge = require(script.Parent.Forge)
local Pieces = require(script.Parent.Pieces)
local Wins = require(script.Parent.Wins)

local Ease = Kit.Ease
local C = Theme.Color
local STAMP = 0.42 -- when the letter of its rank slams down on the card
local LIFT = 2.05 -- when a better rank takes the place of the old one
local FORGED = 0.95 -- when the forge factor lands on the power of a beast
local LEAN = 5 -- how far the edge of the card leans over, in degrees
local at, lerp, bump = Ease.at, Ease.lerp, Ease.bump
local diamond, plate, tag, wide = Pieces.diamond, Pieces.plate, Pieces.tag, Pieces.wide

export type TextStyle = Pieces.TextStyle
export type BoxStyle = Pieces.BoxStyle
export type Pen = Pieces.Pen
type Paint = Pieces.Paint
export type Info = {
	sure: { before: number, after: number, most: number }?, -- how many more until a certain beast
	again: boolean?, -- there are enough torn pages for another vessel
	waiting: boolean?, -- another vessel was asked for and is on its way
	device: string?, -- touch keys pad
	source: string?, -- vessel altar starter captain
	all: { any }?, -- every winner, when there are several
	luck: string?, -- none lucky ultra
}

local Card = {}

-- one gold button per screen, the other one in the red of the Book tab, and Skip stays quiet
local GOLD: Paint = { main = C.gold, deep = C.goldDeep, sign = C.ink }
local SECOND = Pieces.paint((Content :: any).element.paper.deep)
local QUIET: Paint = { main = C.night:Lerp(C.white, 0.08), deep = C.night:Lerp(C.ink, 0.5), sign = C.textOnInk }

local KEY: { [string]: { [string]: string } } = {
	keys = { skip = "X", close = "E", again = "R" },
	pad = { skip = "B", close = "A", again = "Y" },
}
local function button(pen: Pen, info: Info, name: string, x: number, y: number, w: number, h: number, label: string, paint: Paint, alpha: number)
	local mid = Pieces.slab(pen, x, y, w, h, paint, alpha, pen.held == name, paint == GOLD)
	local key = KEY[info.device or ""]
	local size = Pieces.fit(label, if h < 42 then 17 else 20, w - (if key then 52 else 22))
	if key then
		-- the key that does the same, on a small cap
		local cap = 20
		pen:box(x + w / 2 - 17, mid, cap, cap, if paint == GOLD then C.ink else C.white, alpha * (if paint == GOLD then 0.85 else 0.2), { round = 4 })
		pen:text(x + w / 2 - 17, mid, key[name] or "", { size = 14, color = if paint == GOLD then C.goldPale else C.white, font = "number", alpha = alpha })
	end
	pen:text(x - (if key then 11 else 0), mid, label, { size = size, color = paint.sign, font = "number", alpha = alpha })
	if alpha > 0.5 then
		pen:zone(name, x, y, math.max(w, 64), math.max(h + 12, 56))
	end
end

-- a small bright label that says something is new
local function sticker(pen: Pen, x: number, y: number, words: string, size: number, color: Color3, alpha: number, turn: number)
	local w, h = wide(words, size) + size * 0.9, size * 1.45
	pen:box(x, y, w + 4, h + 4, C.ink, alpha, { round = 5, rot = turn })
	pen:box(x, y, w, h, color, alpha, { round = 3.4, rot = turn })
	pen:text(x, y, words, { size = size, color = Pieces.over(color), font = "number", alpha = alpha, rot = turn })
end

-- Counts down to a certain beast: one more drop filled every time.
-- Bottom left, because Roblox keeps its own buttons at the top left.
local function counter(pen: Pen, show: any, info: Info, alpha: number)
	local sure = info.sure
	if not sure or alpha <= 0 then
		return
	end
	local shown = show.phase == "card" and show.t + show.cardFrom > 1.9
	local n = if shown then sure.after else sure.before
	local won = shown and show.win.kind == "beast"
	local x, y = 100 + (pen.edge or 0), pen.h - 36
	plate(pen, x, y, 160, 46, alpha)
	pen:text(x - 68, y - 8, if won then "A beast answered" else "Sure beast in", { size = 14, color = C.textOnInk, alpha = alpha, align = -1 })
	if not won then
		local pop = if shown then 1 + 0.5 * (1 - at(show.t + show.cardFrom, 1.9, 2.15)) else 1
		pen:text(x + 66, y - 8, if n <= 1 then (if shown then "the next" else "this one") else tostring(n), { size = (if n <= 1 then 14 else 18) * pop, color = C.goldPale, alpha = alpha, align = 1 })
	end
	local most = sure.most
	local filled = if won then most else most - n
	for i = 1, most do
		diamond(pen, x - 63 + (i - 1) / (most - 1) * 126, y + 10, math.min(6, 58 / most), if i > filled then C.night else C.gold, alpha, C.goldDeep)
	end
end

local function bars(pen: Pen, size: number)
	if size > 0.5 then
		pen:box(pen.w / 2, size / 2 - 1, pen.w + 4, size + 2, C.ink, 1)
		pen:box(pen.w / 2, pen.h - size / 2 + 1, pen.w + 4, size + 2, C.ink, 1)
	end
end

-- the colours of one power, the same as on the buttons of a fight
local function spellPaint(paint: string, tone: any): (Paint, Color3)
	if paint == "gold" then
		return GOLD, tone.deep
	elseif paint == "deep" then
		return { main = tone.deep:Lerp(tone.main, 0.22), deep = tone.deep:Lerp(C.ink, 0.45), sign = C.white }, tone.light
	elseif paint == "light" then
		return { main = tone.light, deep = tone.main, sign = tone.deep }, tone.main
	end
	return { main = tone.main, deep = tone.deep, sign = C.white }, tone.light
end

local SIGN: { [string]: string } = { beast = "beast", ally = "allies", book = "book" }
-- drops of ink that jump off the edge of the card: how far down it, how big, how far out
local DROPS = { { -158, 6, 10 }, { -132, 3, 17 }, { -92, 4, 11 }, { 22, 3.4, 13 }, { 58, 7, 8 }, { 84, 3.4, 18 }, { 139, 5, 10 }, { 160, 2.6, 16 } }

local function winner(pen: Pen, show: any, info: Info)
	local win = show.front
	local t = show.t + show.cardFrom
	local color: Color3 = win.color
	local w, h = pen.w, pen.h
	local left = w * 0.55
	local room = w - left - 22 - (pen.edge or 0)
	local slide = 1 - Ease.outCubic(at(t, 0, 0.34))
	local top = h * 0.5 - 140

	-- a leaning panel of ink with a ribbon in the colour of the find along its edge
	local cos, sin = math.cos(math.rad(LEAN)), math.sin(math.rad(LEAN))
	local edge = left - 58 + slide * (w - left + 130)
	local function strip(from: number, thick: number, paint: Color3, alpha: number, fade: string?)
		local far = from + thick / 2
		pen:box(edge + far * cos, h / 2 + far * sin, thick, h * 1.24, paint, alpha, { rot = LEAN, fade = fade })
	end
	strip(-3, w - left + 190, C.ink:Lerp(color, 0.07), 0.95)
	strip(0, 250, color, 0.26, "right")
	strip(-14, 11, color, 1)
	strip(1.6, 1.6, color:Lerp(C.white, 0.35), 0.9)
	for i, drop in DROPS do
		local pop = at(t, 0.26 + i * 0.02, 0.44 + i * 0.02)
		if pop > 0 then
			local out = -13 - drop[3] * Ease.outCubic(pop)
			local size = drop[2] * 2 * math.min(1, pop * 2)
			pen:box(edge + out * cos - drop[1] * sin, h / 2 + drop[1] * cos + out * sin, size, size, color, 1, { round = size / 2 })
		end
	end

	-- what it is, with the sign of its magic
	local a = at(t, 0.08, 0.24)
	local tone = win.tone
	Pieces.seal(pen, left + 14, top + 5, 29, { main = tone.main, deep = tone.deep, sign = C.white }, a)
	Pieces.sign(pen, if win.devil then "devil" elseif win.element == "ink" then "inkMagic" else win.element, left + 14, top + 3.6, 16, C.white, tone.main, tone.light, a)
	local small = Pieces.fit(win.what, 18, room - (if win.isNew then 86 else 36)) -- the title of a devil can be long, and "New" stands behind it
	pen:text(left + 36, top + 4.5, win.what, { size = small, color = tone.light:Lerp(C.white, 0.25), alpha = a, align = -1 })

	-- name
	local big = lerp(1.32, 1, Ease.outCubic(at(t, 0.08, 0.34)))
	pen:text(left, top + 49, win.name, { size = Pieces.fit(win.name, 58, room) * big, color = C.white, font = "title", alpha = a, align = -1, line = C.ink, width = 3 })

	-- rank or rarity as a word on its colour, and what it is worth
	local b = at(t, 0.38, 0.52)
	if b > 0 then
		local y = top + 96
		local long = wide(win.grade, 20) + 8
		tag(pen, left + 15 + long / 2, y, long * Ease.outCubic(b), 30, color, b)
		pen:text(left + 15 + long / 2, y, win.grade, { size = 20, color = Pieces.over(color), font = "number", alpha = b })
		if win.worth then
			local x = left + long + 52
			local words, factor = win.worth, win.factor
			local work = show.work
			if work and win.kind == "beast" then
				factor = math.max(factor, Forge.factor(work) or 1)
			end
			local land = if win.share and factor > 1.004 then at(t, FORGED, FORGED + 0.16) else 0
			if win.share then
				-- the number climbs as soon as the forge factor has hit it
				words = `+{Wins.percent(win.share * lerp(1, factor, Ease.outCubic(at(t, FORGED + 0.1, FORGED + 0.75))))} power`
			end
			if land > 0 then
				local size2 = lerp(2.2, 1, Ease.outCubic(land))
				local chip = `x{string.format("%.2f", factor)}`
				pen:box(x + 9, y, 54 * size2, 25 * size2, C.ink, land, { round = 5, rot = -4 })
				pen:box(x + 9, y, 51 * size2, 22 * size2, C.goldPale, land, { round = 4, rot = -4 })
				pen:text(x + 9, y, chip, { size = 17 * size2, color = C.ink, font = "number", alpha = land, rot = -4 })
			else
				Pieces.sign(pen, "up", x, y, 17, C.gold, C.ink, C.gold, b)
			end
			local from = x + 14 + 27 * Ease.outCubic(land)
			pen:text(from, y, words, { size = Pieces.fit(words, 20 * (1 + 0.12 * bump(at(t, FORGED + 0.1, FORGED + 0.7))), w - from - 12 - (pen.edge or 0)), color = C.goldPale, font = "number", alpha = b, align = -1 })
		end
	end

	-- its mark slams down on the ribbon. After a double that made it better, the new letter lands on top of the old one
	local mark: Pieces.Mark = { letter = win.letter, sign = SIGN[win.kind], devil = win.devil }
	local size = if win.devil then 60 else 48 + win.order * 2
	local new = if win.from then t - LIFT else t - STAMP
	if win.from and new < 0 then
		local old = color
		for _, step in win.steps do
			if step.id == win.from then
				old = step.color
			end
		end
		Pieces.stamp(pen, left - 60, top + 47, { letter = win.from, sign = nil, devil = nil }, old, 48, t - STAMP, 1)
	end
	Pieces.stamp(pen, left - 60, top + 47, mark, color, size, new, 1)

	-- Never more than two lines of it, a long one gets smaller letters. Whole sentences are about 1.15 as wide as labels.
	-- Two lines need a little more room below the rank, and so does everything under them
	local long = wide(win.line, 1.15)
	local letter = math.min(15.5, room * 1.84 / math.max(1, long))
	local lower = if long * letter > room then 7 else 0
	pen:text(left, top + 130 + lower, win.line, { size = letter, color = C.oldPage, font = "body", alpha = at(t, 0.55, 0.72), align = -1, wrap = room })

	-- powers one by one, two in a line
	local column, y = 0, top + 173 + lower
	for i, p in win.powers do
		if p.wide and column == 1 then
			column, y = 0, y + 45
		end
		local from = 0.62 + i * 0.26
		local x = at(t, from, from + 0.2)
		if x > 0 then
			local px = left + column * (room / 2 + 5) + (1 - Ease.outCubic(x)) * 60
			local own = (if p.wide then room else room / 2 - 5) - 47
			local paint, second = spellPaint(p.paint, tone)
			local punch = 1 + 0.3 * (1 - at(t, from, from + 0.3))
			Pieces.seal(pen, px + 20, y, 40 * punch, paint, x)
			Pieces.sign(pen, p.sign, px + 20, y - 1.5, 23 * punch, paint.sign, paint.main, second, x)
			local letters = if p.big then 22 else 19
			pen:text(px + 47, y - 8.5, p.text, { size = Pieces.fit(p.text, letters, own), color = if p.big then C.goldPale else C.white, font = "number", alpha = x, align = -1 })
			pen:text(px + 47, y + 11, p.label, { size = 14.5, color = C.textQuiet, alpha = x, align = -1 })
		end
		if p.wide or column == 1 then
			column, y = 0, y + 45
		else
			column = 1
		end
	end

	-- new, one star more, or eaten by the book
	local s = at(t, 1.9, 2.1)
	if s > 0 then
		if win.isNew then
			local pop = Ease.back(s)
			sticker(pen, left + wide(win.what, small) + 64, top + 4, "New", 16 * math.max(0.1, pop), C.goldPale, s, 5)
		else
			local low = top + 250 + lower
			local words, from = "", left
			if win.from then
				words = `Better rank: {win.from} to {win.letter}`
			elseif win.ultra then
				words = `You have it already: +{win.ultra} Ultra Luck`
			elseif win.maxStar > 0 and not win.feed then
				for i = 1, win.maxStar do
					local pop = if i == win.star then math.max(0.1, Ease.back(at(t, 2.0, 2.3))) else 1
					diamond(pen, left + 8 + (i - 1) * 21, low, 11.5 * pop, if i <= win.star then C.goldPale else C.night, s, if i <= win.star then C.goldDeep else C.textQuiet, 1.4)
				end
				from = left + 14 + win.maxStar * 21
				words = if win.star >= win.maxStar then "Full power" else "Stronger"
			else
				local levels = win.levels or 0
				words = if levels > 0 then `Fed to your book: +{levels} {if levels == 1 then "level" else "levels"}` else "Fed to your book"
			end
			pen:text(from, low, words, { size = 16.5, color = C.goldPale, font = "number", alpha = s, align = -1 })
		end
	end

	-- buttons
	local e = at(t, 2.25, 2.45)
	if e > 0 then
		local low = h - 36
		local more = show:more()
		local forge = info.source == "forge"
		if info.waiting then
			pen:text(left + 4, low, (if forge then "Forging another" else "Filling another vessel") .. string.rep(".", 1 + math.floor(show.clock * 3) % 3), { size = 19, color = C.goldPale, font = "number", alpha = e, align = -1 })
		elseif more then
			button(pen, info, "close", left + 88, low, 176, 46, if more == "gift" then "See its grimoire" else "See all " .. #(info.all or {}), GOLD, e)
		elseif info.again then
			local each = math.min(154, (room - 8) / 2)
			button(pen, info, "again", left + each / 2, low, each, 46, if forge then "Forge another" else "Fill another", SECOND, e)
			button(pen, info, "close", left + each * 1.5 + 8, low, each, 46, "Continue", GOLD, e)
		else
			button(pen, info, "close", left + 78, low, 156, 46, "Continue", GOLD, e)
		end
	end
end

-- "10 beasts and 1 grimoire"
local NAMES: { [string]: { string } } = { beast = { "beast", "beasts" }, ally = { "ally", "allies" }, book = { "grimoire", "grimoires" } }
local function count(all: { any }): string
	local words = {}
	for _, kind in { "beast", "ally", "book" } do
		local n = 0
		for _, win in all do
			n += if win.kind == kind then 1 else 0
		end
		if n > 0 then
			table.insert(words, `{n} {NAMES[kind][if n == 1 then 1 else 2]}`)
		end
	end
	return table.concat(words, " and ")
end

-- everything from one go, best first
local function list(pen: Pen, show: any, info: Info)
	local all: { any } = table.clone(info.all or {})
	local w, h, t = pen.w, pen.h, show.t
	table.sort(all, function(a: any, b: any): boolean
		if a.devil ~= b.devil then
			return a.devil
		elseif a.order ~= b.order then
			return a.order > b.order
		elseif a.step ~= b.step then
			return a.step > b.step
		elseif a.isNew ~= b.isNew then
			return a.isNew
		end
		return a.name < b.name
	end)
	local across, rows = math.min(640, w - 36), math.ceil(#all / 2)
	local cell = math.min(40, (h - 146) / rows)
	local high = rows * cell + 64
	local x = Ease.outCubic(at(t, 0, 0.25))
	local mid = h / 2 - 24 + (1 - x) * 30
	pen:box(w / 2, h / 2, w + 4, h + 4, C.ink, 0.45 * x)
	plate(pen, w / 2, mid, across, high, x)
	local fed, levels = 0, 0
	for _, win in all do
		fed += win.feed or 0
		levels += win.levels or 0
	end
	local top = mid - high / 2
	pen:text(w / 2 - across / 2 + 20, top + 25, count(all), { size = 25, color = C.goldPale, font = "title", alpha = x, align = -1 })
	if fed > 0 then
		pen:text(w / 2 + across / 2 - 20, top + 26, if levels > 0 then `Doubles fed your book: +{levels} {if levels == 1 then "level" else "levels"}` else "Doubles fed your book", { size = 15, color = C.textOnInk, alpha = x, align = 1 })
	end
	local factor = if show.work and fed == 0 then Forge.factor(show.work) else nil
	if factor and factor > 1.004 then
		pen:text(w / 2 + across / 2 - 20, top + 26, `Forge factor x{string.format("%.2f", factor)}`, { size = 17, color = C.goldPale, font = "number", alpha = x, align = 1 })
	end
	for i, win in all do
		local a = at(t, 0.12 + i * 0.035, 0.27 + i * 0.035)
		if a > 0 then
			local long = (across - 38) / 2
			local from = w / 2 - across / 2 + 16 + ((i - 1) % 2) * (long + 6)
			local y = top + 46 + (math.floor((i - 1) / 2) + 0.5) * cell + (1 - Ease.outCubic(a)) * 12
			local color: Color3 = win.color
			local far = from + long - 9
			-- a card of its own, washed with its colour from the left
			pen:box(from + long / 2, y, long, cell - 5, C.night, a, { round = 5 })
			pen:box(from + long / 2, y, long, cell - 5, color, a * 0.5, { round = 5, fade = "right" })
			local gem = math.min(20, cell * 0.56)
			local pop = math.max(0.1, Ease.back(a))
			if win.devil then
				Pieces.horns(pen, from + 18, y, gem * 0.9, color, a)
			end
			diamond(pen, from + 18, y, (gem + 3) * pop, C.ink, a)
			diamond(pen, from + 18, y, gem * pop, color, a)
			if win.devil then
				Pieces.sign(pen, "devil", from + 18, y, gem * 0.72 * pop, C.ink, color, C.ink, a)
			elseif win.letter then
				local letter = win.letter
				pen:text(from + 18, y, letter, { size = gem * (if #letter > 1 then 0.74 else 0.92) * pop, color = Pieces.over(color), font = "number", alpha = a })
			end
			local tail, room = "", long - 48
			if win.from then
				tail = `{win.from} to {win.letter}`
			elseif win.ultra then
				tail = `+{win.ultra} Ultra Luck`
			elseif win.isNew then
				sticker(pen, far - 15, y, "New", 12.5, color, a, 0)
				room -= 44
			else
				tail = win.grade
			end
			if tail ~= "" then
				pen:text(far, y, tail, { size = 14.5, color = if win.from or win.ultra then C.goldPale else color:Lerp(C.white, 0.35), alpha = a, align = 1 })
				room -= wide(tail, 14.5) + 10
			end
			pen:text(from + 38, y, win.name, { size = Pieces.fit(win.name, 18, room), color = C.white, font = "number", alpha = a, align = -1 })
		end
	end
	local e = at(t, 0.5, 0.62)
	if e > 0 then
		button(pen, info, "close", w / 2, math.min(h - 30, mid + high / 2 + 33), 164, 46, "Continue", GOLD, e)
	end
end

-- Strokes of ink sweep over the screen (x from 0 to 1), or off it again when `off`. Between the game and the show.
local WIPES: { { color: Color3, lead: number } } = { { color = C.gold, lead = 30 }, { color = C.night, lead = 22 }, { color = C.ink, lead = 0 } } -- a gold line runs in front of every stroke
local TURN = { 3, 6, 1, 5, 2, 7, 4 } -- which stroke comes when
function Card.wipe(pen: Pen, x: number, off: boolean)
	if x <= 0 then
		return
	end
	local w, h = pen.w, pen.h
	local a = math.rad(-16)
	local cos, sin = math.cos(a), math.sin(a)
	local long = w * cos + h * math.abs(sin) + 90
	local step = (w * math.abs(sin) + h * cos) / #TURN
	for _, layer in WIPES do
		for i, turn in TURN do
			local p = at(if off then 1 - x else x, (turn - 1) / #TURN * 0.42, (turn - 1) / #TURN * 0.42 + 0.58)
			local side = if i % 2 == 0 then 1 else -1
			-- comes in from one side and leaves on the other
			local go = if off then Ease.inQuad(p) * (long + 40) else -(1 - Ease.outQuad(p)) * (long + 40)
			local along = (go + (if off then -layer.lead else layer.lead)) * side
			local across = (i - (#TURN + 1) / 2) * step
			pen:box(w / 2 + cos * along - sin * across, h / 2 + sin * along + cos * across, long, step * 1.34, layer.color, 1, { rot = -16 })
		end
	end
end

-- Every rank in a row, painted as far as the vessel has come. out = how many have gone dark again, from both ends
local function ladder(pen: Pen, steps: { any }, step: number, since: number, alpha: number, out: number?)
	local n = #steps
	for i, s in steps do
		local x, y = pen.w / 2 + (i - (n + 1) / 2) * 39, pen.h - 34
		local on = i <= step and i > (out or 0)
		local punch = if i == step then 1 + 0.7 * math.exp(-since * 11) else 1
		if i < n then
			pen:box(x + 19.5, y, 12, 5, C.ink, alpha)
			pen:box(x + 19.5, y, 12, 2, if i < step then s.color else C.textQuiet, alpha * (if i < step then 1 else 0.5))
		end
		diamond(pen, x, y, 27 * punch, C.ink, alpha)
		diamond(pen, x, y, 22.5 * punch, if on then s.color else C.night, alpha)
		pen:text(x, y, s.name, { size = (if #s.name > 1 then 15 else 18) * punch, color = if on then Pieces.over(s.color) else C.textQuiet, font = "number", alpha = alpha })
	end
end

-- The very first forge is learned in four steps. The first two, laying the emblems in and heating them, belong to the
-- screen that holds them (UI/Screens/Forge): its line and diamonds have the same place and size, so that it reads as one.
-- since = seconds of this step, done = seconds since it was finished
local STEPS = 4
local function lesson(pen: Pen, step: number, words: string, since: number, done: number?, clock: number, ring: boolean)
	local x, y = pen.w / 2, 42
	local gone = if done then at(done, 0.05, 0.2) else 0
	local a = at(since, 0, 0.06)
	pen:box(x, y + 10, 340, 100, C.ink, 0.6 * at(since, 0, 0.2) * (1 - gone), { fade = "both" })
	pen:text(x, y, words, { size = 40 * lerp(1.5, 1, Ease.outCubic(at(since, 0, 0.16))), color = C.parchment, font = "title", alpha = a * (1 - gone), line = C.ink, width = 3.4 })
	local low = 1 - (if done then at(done, 0.35, 0.5) else 0)
	for i = 1, STEPS do
		local dx, dy = x + (i - (STEPS + 1) / 2) * 30, y + 38
		local last: number? = if i == step then done elseif i == step - 1 and ring then since else nil
		local hit = if last then math.exp(-last * 7) else 0
		if last and last < 0.45 then
			local open = Ease.outCubic(at(last, 0, 0.45))
			pen:box(dx, dy, 14 + 46 * open, 14 + 46 * open, C.gold, 0, { round = 7 + 23 * open, line = C.goldPale, width = 4 * (1 - open) + 0.4, lineAlpha = (1 - at(last, 0.25, 0.45)) * low })
		end
		local now = i == step and not done
		local size = 13 + 8 * hit + (if now then 3 + 2 * math.sin(clock * 7) else 0)
		diamond(pen, dx, dy, size + 5, C.ink, 0.85 * low)
		diamond(pen, dx, dy, size, if i < step or i == step and done then C.gold:Lerp(C.white, hit) elseif now then C.white else C.textQuiet:Lerp(C.ink, 0.35), low)
	end
end

-- How well a blow was timed, over the mould; the rings that close around it; and what it all adds up to at the top.
local MARKS: { [string]: Color3 } = { Perfect = C.goldPale, Great = C.white, Good = C.textOnInk }
local function anvil(pen: Pen, show: any, info: Info)
	local work: Forge.Work = show.work
	local learn = work.kind.lesson == true
	local phase, t, clock = show.phase, show.t, show.clock
	local w, h = pen.w, pen.h
	local tone = work.tone
	local n, since = #work.struck, Forge.since(show)

	-- what the player is asked to do, and how much of it is done
	local y = h - 40
	local how = if info.device == "keys" then "Click" elseif info.device == "pad" then "Press A" else "Tap"
	if phase == "heat" then
		local many = work.kind.pumps
		local a = at(t, 0, 0.15)
		plate(pen, w / 2, y, 232, 50, a)
		pen:text(w / 2, y - 8, how .. " to raise the fire", { size = 19 * (1 + 0.05 * math.sin(clock * 6)), color = C.textOnInk, alpha = a })
		for i = 1, many do
			local fresh = if work.pumped[i] then math.exp(-(clock - work.pumped[i]) * 6) else 0
			diamond(pen, w / 2 + (i - (many + 1) / 2) * 20, y + 12, 8 + 8 * fresh, if i <= #work.pumped then tone.light else C.night, a, C.gold)
		end
	end
	if phase == "press" and learn then
		-- two chains hold the lid. The hand shows the one that is next
		local p = work.press :: Forge.Press
		local torn = #p.snap
		local done: number? = if torn >= 2 then t - p.snap[2] else nil
		if not done or done < 0.5 then
			lesson(pen, 4, how .. " to open", t - 0.15, done, clock, false)
		end
		if not done then
			local side = if torn == 0 then -1 else 1
			local since = t - (p.snap[torn] or 0.1)
			local a = at(since, 0.15, 0.3)
			local x, my = Forge.spot(show.shot, w, h, Forge.link(show, side))
			local beat = clock % 0.95
			local down = bump(at(beat, 0.25, 0.6))
			local open = Ease.outCubic(at(beat, 0.42, 0.85))
			pen:box(x, my, 20 + 60 * open, 20 + 60 * open, C.gold, 0, { round = 10 + 30 * open, line = C.goldPale, width = 4.5 * (1 - open) + 0.3, lineAlpha = a * (if beat > 0.42 then 1 - open else 0) })
			Pieces.finger(pen, x, my, 62, down, a, info.device == "pad")
			plate(pen, w / 2, y, 210, 50, a)
			pen:text(w / 2, y - 8, "Break both chains", { size = 19, color = C.textOnInk, alpha = a })
			for i = 1, 2 do
				local fresh = if p.snap[i] then math.exp(-(t - p.snap[i]) * 6) else 0
				diamond(pen, w / 2 + (i - 1.5) * 24, y + 12, 10 + 9 * fresh, if i <= torn then C.goldPale else C.night, a, C.gold)
			end
		end
	elseif phase == "press" and not Forge.still(show) then
		-- the whole way from F to SS, and the letter it has reached
		local step, last = Forge.step(show)
		ladder(pen, show.win.steps, step, last, at(t, 0, 0.12))
		if step > 0 then
			local now = show.win.steps[step]
			local punch = 1 + 0.75 * math.exp(-last * 14) + 0.012 * math.sin(clock * 50) * Forge.strain(show)
			pen:text(w / 2, h - 92, now.name, { size = (56 + step * 4) * punch, color = now.color:Lerp(C.white, math.exp(-last * 9)), font = "label", alpha = 1, line = C.ink, width = 4 })
		end
	end
	if phase ~= "strike" then
		return
	end

	local x, my, k = Forge.spot(show.shot, w, h, Vector3.new(0, 5, 0))
	local r = math.clamp(4.4 * k, 44, 86)
	local ring = Forge.ring(show)
	local function circle(size: number, thick: number, color: Color3, alpha: number)
		pen:box(x, my, size * 2, size * 2, color, 0, { round = size, line = color, width = thick, lineAlpha = alpha })
	end
	if ring then
		local near = math.clamp(1 - math.abs(ring - 1) * work.kind.pace / 0.12, 0, 1) -- 1 while a blow would be perfect
		local a = at(ring, 0, 0.12)
		circle(r, 4 + 3 * near, C.ink, 0.5 * a)
		circle(r, 2.4 + 2.4 * near, C.goldPale:Lerp(C.white, near), a)
		local far = if ring < 1 then r * lerp(2.7, 1, ring) else r * (1 - (ring - 1) * 0.5)
		local alpha = a * (1 - at(ring, 1.12, 1.4))
		circle(far, 6, C.ink, 0.45 * alpha)
		circle(far, 3.6, tone.light:Lerp(C.white, 0.25 + 0.75 * near), alpha)
		if clock - work.early < 0.3 then
			pen:text(x, my - r - 18, "Wait for it", { size = 20, color = C.textOnInk, font = "number", alpha = 1 - at(clock - work.early, 0.15, 0.3), line = C.ink, width = 2.4 })
		end
	end
	-- what to do is said once, how far it has come stays
	local many = work.kind.strikes
	if learn then
		lesson(pen, 3, "Strike it", t, if n >= many then since else nil, clock, true)
		-- the hand comes down in the moment the rings meet, until the player has done it once. Later only if nobody taps
		if ring and n < many and (n == 0 or work.loop > 0) then
			Pieces.finger(pen, x + r * 0.16, my + r * 0.12, 62, bump(at(ring, 0.86, 1.14)), at(t, 0.3, 0.4), info.device == "pad")
		end
	end
	local over = 1 - (if n >= many then at(since, 0.3, 0.5) else 0)
	local told = if n == 0 then 1 elseif n == 1 then 1 - at(since, 0.1, 0.3) else 0
	if told > 0 then
		plate(pen, w / 2, y, 262, 50, told)
		pen:text(w / 2, y - 8, "Strike when the rings meet", { size = 19, color = C.textOnInk, alpha = told })
	end
	for i = 1, many do
		local mark = work.words[i]
		local fresh = if work.struck[i] then math.exp(-(clock - work.struck[i]) * 6) else 0
		local low = y + 12 + 6 * (1 - told)
		if told < 1 then
			diamond(pen, w / 2 + (i - (many + 1) / 2) * 24, low, 18, C.ink, 0.7 * over)
		end
		diamond(pen, w / 2 + (i - (many + 1) / 2) * 24, low, 10 + 9 * fresh, if mark then MARKS[mark] or C.textQuiet else C.night, over, C.gold)
	end
	-- the word for the blow
	local word = work.words[n]
	if word and since < 0.8 then
		local color = MARKS[word] or C.textQuiet
		local big = if word == "Perfect" then 52 elseif word == "Great" then 44 else 36
		local a = 1 - at(since, 0.5, 0.75)
		if a > 0 then
			circle(r * (1 + 1.5 * Ease.outCubic(at(since, 0, 0.4))), 5 * (1 - at(since, 0, 0.4)) + 0.2, color, 1 - at(since, 0.05, 0.4))
			pen:text(x, math.max(104, my - r - 8) - 14 * Ease.outCubic(at(since, 0, 0.7)), word, { size = big * lerp(1.7, 1, Ease.outCubic(at(since, 0, 0.13))), color = color, font = "title", alpha = a * at(since, 0, 0.05), line = C.ink, width = 4, rot = -4 })
		end
	end
	-- the forge factor, growing with every blow
	local factor = Forge.factor(work)
	if factor and work.most and not learn then
		local before = factor
		if n > 0 and not work.points or n >= work.kind.strikes then
			before = factor - (work.marks[n] or 0) * (if work.kind.pumps > 0 then 0.7 else 1) / work.kind.strikes * work.most
		end
		local now = lerp(before, factor, Ease.outCubic(at(since, 0.08, 0.4)))
		local done = n >= work.kind.strikes
		local punch = 1 + (if done then 0.4 else 0.25) * math.exp(-math.max(0, since - 0.08) * 7) * at(since, 0.08, 0.12)
		local a = at(t, 0, 0.25)
		pen:box(w / 2, 40, 260, 72, C.ink, 0.62 * a, { fade = "both" })
		pen:text(w / 2, 18, "Forge factor", { size = 16, color = C.oldPage, font = "number", alpha = a, line = C.ink, width = 2 })
		pen:text(w / 2, 50, `x{string.format("%.2f", now)}`, { size = 40 * punch, color = C.goldPale:Lerp(C.white, math.exp(-since * 5)), font = "number", alpha = a, line = C.ink, width = 3 })
	end
end

function Card.draw(pen: Pen, show: any, info: Info)
	local phase, t, len = show.phase, show.t, show.len
	local w, h = pen.w, pen.h

	-- cinema bars while the story is running
	local size = 0
	local work: Forge.Work? = show.work
	if phase == "melt" then
		size = 24 * (1 - at(t, 0, 0.3))
	elseif phase == "heat" or phase == "strike" then
		size = 0
	elseif phase == "press" and work and work.kind.lesson then
		-- the picture stays open while the player has something to do
		local climb = (work.press :: Forge.Press).climb
		size = 24 * Ease.outCubic(at(t, climb, climb + 0.3)) + (if Forge.still(show :: any) then 30 else 0)
	elseif phase == "press" then
		size = 24 * Ease.outCubic(at(t, 0, 0.3)) + (if Forge.still(show :: any) then 30 else 0)
	elseif phase == "enter" then
		size = 24 * Ease.outCubic(at(t, 0, 0.5))
	elseif phase == "fill" then
		size = 24 * (1 - at(show.clock - (show.pours[1] or show.clock), 0, 0.25))
	elseif phase == "hush" then
		size = 24 * Ease.outCubic(at(t, 0, 0.3))
	elseif phase == "card" then
		size = 24 * (1 - at(t, 0, 0.3))
	elseif phase == "list" then
		size = 0
	elseif phase == "dread" then
		size = 24 + 18 * Ease.smooth(at(t, 0.5, 2))
	elseif phase == "tear" then
		size = 24 + 18 * (1 - at(t, 0.36, 0.5))
	else
		size = 24
	end
	bars(pen, size)
	-- comes up out of the dark
	if phase == "enter" then
		pen:box(w / 2, h / 2, w + 4, h + 4, C.ink, 0.6 * (1 - at(t, 0, 0.6)))
	end

	-- title
	if not show.short and (phase == "enter" or (phase == "fill" and #show.pours == 0)) then
		local a = if phase == "enter" then at(t, 0.5, 0.9) else 1
		pen:text(w / 2, 74, if work then "The Ink Forge" elseif info.source == "starter" then "Your first grimoire" else "The Endless Library", { size = lerp(52, 46, Ease.outCubic(a)), color = C.goldPale, font = "title", alpha = a, line = C.ink, width = 3 })
		pen:box(w / 2, 104, 230 * a, 1.6, C.gold, a, { fade = "both" })
	end

	-- tap hint and one drop for every pour
	if phase == "fill" and not show.short and not show.book then
		local n = #show.pours
		local y = h - 44
		local beat = 1 + 0.05 * math.sin(show.clock * 5)
		plate(pen, w / 2, y, 196, 50, 1)
		local how = if info.device == "keys" then "Click" elseif info.device == "pad" then "Press A" else "Tap"
		pen:text(w / 2, y - 8, how .. (if show.loot then " to feed the ink" else " to pour"), { size = (if show.loot then 18 else 19) * beat, color = C.textOnInk })
		for i = 1, 8 do
			local fresh = if show.pours[i] then math.exp(-(show.clock - show.pours[i]) * 6) else 0
			diamond(pen, w / 2 - 63 + (i - 1) * 18, y + 12, 7 + 7 * fresh, if i <= n then C.goldPale else C.night, 1, C.gold)
		end
	end

	-- which side won, and every step of rarity it passes
	if phase == "pull" then
		local a = at(t, 0.05, 0.2)
		pen:text(w / 2, 58, if show.bright then "The Bright Wing" else "The Burning Archive", { size = 34, color = C.goldPale, font = "title", alpha = a, line = C.ink, width = 3 })
		local step, since = show:step()
		if step > 0 then
			local now = show.win.steps[step]
			local punch = 1 + 0.55 * math.exp(-since * 13)
			if show.win.letter then
				-- the whole way from F to SS, and the letter it has reached
				ladder(pen, show.win.steps, step, since, 1)
				pen:text(w / 2, h - 92, now.name, { size = (58 + step * 3) * punch, color = now.color, font = "label", alpha = 1, line = C.ink, width = 4 })
			else
				pen:text(w / 2, h - 62, now.name, { size = (30 + step * 3) * punch, color = now.color, font = "title", alpha = 1, line = C.ink, width = 3 })
				for i = 1, step do
					diamond(pen, w / 2 + (i - (step + 1) / 2) * 20, h - 34, if i == step then 11 * punch else 11, now.color, 1, C.white)
				end
			end
		end
	end

	-- a promise that was made before the show
	if show.sure and not (work and work.kind.lesson) and (phase == "melt" or phase == "heat" or phase == "fill" or phase == "hush" and not show.short and not work) then
		local s = if work then (if phase == "melt" then t else 9) else show.clock - 0.4
		local x = Ease.back(at(s, 0.1, 0.5))
		local sure = show.win.steps[show.sure]
		pen:box(w / 2, 51, 300, 62, C.ink, 0.62 * at(s, 0, 0.3), { fade = "both" })
		pen:text(w / 2, 40, if info.luck == "ultra" then "Ultra Luck" elseif work then "Your first forge" else "Lucky forge", { size = 32 * x, color = C.goldPale, font = "title", alpha = at(s, 0.1, 0.3), line = C.ink, width = 3 })
		pen:text(w / 2, 66, if show.sure >= #show.win.steps then `{sure.name} for sure` else `{sure.name} or better for sure`, { size = 16, color = sure.color, alpha = at(s, 0.3, 0.5), line = C.ink, width = 2 })
	end
	if work and Forge.runs(phase) then
		anvil(pen, show, info)
	end

	-- a devil
	if show.win.devil then
		local steps = show.win.steps
		if phase == "land" then
			ladder(pen, steps, #steps, 9, 1)
			pen:text(w / 2, h - 92, "SS", { size = 82, color = steps[#steps].color, font = "label", alpha = at(t, 0, 0.25), line = C.ink, width = 4 })
		elseif phase == "dread" and t < 2.4 then
			-- every rank there is goes out, one after the other: this one is not on the list
			ladder(pen, steps, #steps, 9, 1 - at(t, 1.9, 2.3), math.floor(at(t, 0.35, 1.5) * #steps + 0.01))
			pen:text(w / 2, h - 92, "SS", { size = 82, color = steps[#steps].color:Lerp(C.night, at(t, 0.2, 0.5)), font = "label", alpha = 1 - at(t, 0.3, 0.6), line = C.ink, width = 4 })
		elseif phase == "dread" then
			local a = at(t, 2.55, 2.75) * (1 - at(t, len.dread - 0.2, len.dread))
			pen:text(w / 2, h - 72, "A devil heard you", { size = lerp(46, 40, Ease.outCubic(at(t, 2.55, 2.8))), color = show.win.color:Lerp(C.white, 0.35), font = "title", alpha = a, line = C.ink, width = 3 })
		elseif phase == "climb" then
			local s = t - len.climb * 0.62
			if s > 0.08 then
				local k = lerp(2.4, 1, Ease.outCubic(at(s, 0.08, 0.24)))
				pen:text(w / 2, h - 84, "Devil", { size = 66 * k, color = C.white, font = "title", alpha = at(s, 0.08, 0.16), line = show.win.color:Lerp(C.ink, 0.8), width = 5 })
				pen:box(w / 2, h - 51, 300 * at(s, 0.2, 0.5), 2, show.win.color, 1, { fade = "both" })
				pen:text(w / 2, h - 34, `Above every rank. {show.win.what}`, { size = 18, color = show.win.color:Lerp(C.white, 0.55), font = "number", alpha = at(s, 0.45, 0.7), line = C.ink, width = 2 })
			end
		elseif phase == "gift" then
			local a = at(t, 0.35, 0.6)
			pen:text(w / 2, h - 66, "Its grimoire comes with it", { size = 36, color = C.goldPale, font = "title", alpha = a, line = C.ink, width = 3 })
		end
	end

	-- a soft dim takes the place of flashes for those who turned them off
	if show.calm and (phase == "split" or phase == "climb" or phase == "tear") then
		pen:box(w / 2, h / 2, w + 4, h + 4, C.ink, 0.45 * bump(at(t, 0, 0.5)))
	end

	if phase == "card" then
		winner(pen, show, info)
	elseif phase == "list" then
		list(pen, show, info)
	end
	local quiet = work ~= nil or phase ~= "enter" and phase ~= "fill" and phase ~= "hush" and phase ~= "card" and phase ~= "list"
	counter(pen, show, info, if quiet then 0 elseif phase == "enter" then at(t, len.enter * 0.5, len.enter) else 1)
	if phase ~= "card" and phase ~= "list" then
		local across = if KEY[info.device or ""] then 98 else 80
		button(pen, info, "skip", w - across / 2 - 14 - (pen.edge or 0), 34, across, 40, "Skip", QUIET, 1)
	end
end

return Card
