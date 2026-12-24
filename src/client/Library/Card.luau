--!strict
-- Everything written on the screen during the show: title, tap hint, counter, Skip, rarity steps and the winner's card.
-- Drawn fresh every frame with a pen, so the game (Overlay.luau) and the preview tool show the same thing.
-- The pen's paper is at least 375 high and 667 wide, whatever the screen.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Shared
local Kit = require(Shared.Kit)
local Theme = require(Shared.Theme)

local Ease = Kit.Ease
local C = Theme.Color
local STAMP = 0.42 -- when the letter of its rank slams down on the card
local LIFT = 2.05 -- when a better rank takes the place of the old one
local at, lerp, bump = Ease.at, Ease.lerp, Ease.bump

export type TextStyle = {
	size: number,
	color: Color3,
	font: string?, -- title label body
	alpha: number?,
	align: number?, -- -1 starts at x, 0 centred on x, 1 ends at x
	line: Color3?, -- outline
	width: number?,
	rot: number?,
	wrap: number?, -- widest line before it breaks
}
export type BoxStyle = { rot: number?, line: Color3?, width: number?, lineAlpha: number?, fade: string? } -- fade: left right both up down
export type Pen = {
	w: number,
	h: number,
	edge: number?, -- how far to stay from the left and right because of a notch
	held: string?, -- the place a finger rests on
	text: (self: any, x: number, y: number, str: string, o: TextStyle) -> (),
	box: (self: any, x: number, y: number, w: number, h: number, color: Color3, alpha: number, o: BoxStyle?) -> (), -- x, y = middle
	zone: (self: any, name: string, x: number, y: number, w: number, h: number) -> (), -- a place that can be pressed
}
export type Info = {
	sure: { before: number, after: number }?, -- vessels left until a certain beast
	again: boolean?, -- there are enough torn pages for another vessel
	waiting: boolean?, -- another vessel was asked for and is on its way
	device: string?, -- touch keys pad
	source: string?, -- vessel altar starter captain
	all: { any }?, -- every winner, when there are several
	luck: string?, -- none lucky ultra
}

local Card = {}

local function diamond(pen: Pen, x: number, y: number, size: number, color: Color3, alpha: number, line: Color3?)
	pen:box(x, y, size, size, color, alpha, { rot = 45, line = line, width = 1, lineAlpha = alpha })
end

-- ink plate with a gold hairline and a small diamond on two corners
local function plate(pen: Pen, x: number, y: number, w: number, h: number, alpha: number, face: Color3?)
	pen:box(x, y, w, h, face or C.ink, alpha * (if face then 1 else 0.86))
	pen:box(x, y, w - 8, h - 8, C.gold, 0, { line = if face then C.goldDeep else C.gold, width = 1.2, lineAlpha = alpha })
	diamond(pen, x - w / 2 + 4, y - h / 2 + 4, 5, if face then C.goldDeep else C.gold, alpha)
	diamond(pen, x + w / 2 - 4, y + h / 2 - 4, 5, if face then C.goldDeep else C.gold, alpha)
end

-- The letter of a rank in a diamond of ink. A devil's has horns. hit = seconds since it slammed down
local function stamp(pen: Pen, x: number, y: number, letter: string, color: Color3, size: number, hit: number, alpha: number)
	if hit < 0 or alpha <= 0 then
		return
	end
	local devil = #letter > 2
	local k = size * lerp(2.7, 1, Ease.outCubic(at(hit, 0, 0.13)))
	local a = alpha * at(hit, 0, 0.05)
	local pale = color:Lerp(C.white, 0.55)
	if devil then
		for side = -1, 1, 2 do
			for _, h in { { 0.5, -0.5, 0.3, 0.4, 48 }, { 0.74, -0.74, 0.24, 0.36, 34 }, { 0.88, -1.0, 0.17, 0.34, 14 }, { 0.9, -1.24, 0.1, 0.3, -8 }, { 0.85, -1.43, 0.05, 0.2, -20 } } do
				pen:box(x + side * h[1] * k, y + h[2] * k, h[3] * k, h[4] * k, color, a, { rot = side * h[5] })
			end
		end
	end
	pen:box(x, y, k * 1.14, k * 1.14, C.ink, a * 0.92, { rot = 45 })
	pen:box(x, y, k, k, color, a * 0.24, { rot = 45, line = color, width = 3, lineAlpha = a })
	pen:box(x, y, k * 0.84, k * 0.84, color, 0, { rot = 45, line = pale, width = 1, lineAlpha = a * 0.8 })
	pen:text(x, y - k * 0.02, letter, { size = k * (if devil then 0.52 elseif #letter > 1 then 0.86 else 1.02), color = pale, font = if devil then "title" else "label", alpha = a, line = C.ink, width = 3 })
	-- the blow runs outward
	local x2 = at(hit, 0.1, 0.45)
	if x2 > 0 and x2 < 1 then
		pen:box(x, y, k * (1.1 + 1.3 * Ease.outCubic(x2)), k * (1.1 + 1.3 * Ease.outCubic(x2)), color, 0, { rot = 45, line = color, width = 4 * (1 - x2), lineAlpha = alpha * (1 - x2) })
	end
end

local KEY: { [string]: { [string]: string } } = {
	keys = { skip = "X", close = "E", again = "R" },
	pad = { skip = "B", close = "A", again = "Y" },
}
local function button(pen: Pen, info: Info, name: string, x: number, y: number, w: number, h: number, label: string, main: boolean, alpha: number)
	local down = pen.held == name
	if down then
		w, h, y = w * 0.95, h * 0.93, y + 1
	end
	plate(pen, x, y, w, h, alpha, if main then (if down then C.goldPale else C.gold) else nil)
	local key = KEY[info.device or ""]
	local side = if key then 9 else 0
	pen:text(x - side, y, label, { size = 19, color = if main then C.ink else C.textOnInk, alpha = alpha })
	if key then
		pen:text(x + w / 2 - 15, y, key[name] or "", { size = 13, color = if main then C.goldDeep else C.textQuiet, alpha = alpha })
	end
	if alpha > 0.5 then
		pen:zone(name, x, y, math.max(w, 64), math.max(h + 12, 56))
	end
end

-- Counts down to a certain beast: ten drops, one more filled with every vessel.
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
	local filled = if won then 10 else 10 - n
	for i = 1, 10 do
		diamond(pen, x - 63 + (i - 1) * 14, y + 10, 6, if i <= filled then C.gold else C.night, alpha, C.goldDeep)
	end
end

local function bars(pen: Pen, size: number)
	if size > 0.5 then
		pen:box(pen.w / 2, size / 2 - 1, pen.w + 4, size + 2, C.ink, 1)
		pen:box(pen.w / 2, pen.h - size / 2 + 1, pen.w + 4, size + 2, C.ink, 1)
	end
end

local function winner(pen: Pen, show: any, info: Info)
	local win = show.front
	local t = show.t + show.cardFrom
	local color: Color3 = win.color
	local w, h = pen.w, pen.h
	local left = w * 0.53
	local wide = w - left - 26 - (pen.edge or 0)
	local slide = 1 - Ease.outCubic(at(t, 0, 0.4))
	local top = h * 0.5 - 128

	-- an ink stroke behind the words, rough at its start
	for i, s in { { -116, 34, 8 }, { -84, 32, 30 }, { -52, 34, 2 }, { -18, 36, 22 }, { 18, 38, -6 }, { 55, 38, 18 }, { 91, 36, 4 }, { 124, 32, 34 } } do
		local from = left - 88 + s[3] + slide * (340 + i * 50)
		local solid = w - from - 58 + 8
		pen:box(from + 29, h * 0.5 + s[1], 58, s[2], C.ink, 0.86 * (1 - slide), { fade = "left" })
		pen:box(from + 58 + solid / 2, h * 0.5 + s[1], solid, s[2], C.ink, 0.86 * (1 - slide))
	end
	pen:box(left + wide / 2 + slide * 400, top + 74, wide, 2, color, 1 - slide, { fade = "right" })

	-- name
	local a = at(t, 0.08, 0.24)
	local big = lerp(1.32, 1, Ease.outCubic(at(t, 0.08, 0.34)))
	local size = if #win.name > 13 then 40 else 48
	pen:text(left, top + 44, win.name, { size = size * big, color = C.textOnInk, font = "title", alpha = a, align = -1, line = C.ink, width = 3 })

	-- rank or rarity: the word, its colour and one gem for every step
	local b = at(t, 0.38, 0.55)
	if b > 0 then
		local y = top + 92
		local n = if win.letter then #win.steps else win.step
		local gap = if n > 6 then 14 else 17
		for i = 1, n do
			local pop = Ease.back(at(t, 0.38 + i * 0.05, 0.6 + i * 0.05))
			local mine = i <= win.step
			diamond(pen, left + 7 + (i - 1) * gap, y, (if n > 6 then 8 else 10) * pop, if not mine then C.night elseif win.letter and not win.devil then win.steps[i].color else color, b, if mine then C.white else C.textQuiet)
		end
		pen:text(left + 14 + n * gap, y, win.grade, { size = 21, color = color, alpha = b, align = -1, line = C.ink, width = 2 })
		pen:text(left + wide, y, win.what, { size = 16, color = C.textOnInk, alpha = b, align = 1 })
	end
	if win.letter then
		-- a double that made it better: the old letter first, then the new one on top of it
		local from = win.from
		local new = if from then t - LIFT else t - STAMP
		if from and new < 0 then
			local old = color
			for _, step in win.steps do
				if step.id == from then
					old = step.color
				end
			end
			stamp(pen, left - 50, top + 42, from, old, 46, t - STAMP, 1)
		end
		stamp(pen, left - 50, top + 42, win.letter, color, if win.devil then 58 else 46 + win.order * 2, new, 1)
	end
	local c = at(t, 0.62, 0.8)
	pen:text(left, top + 119, win.line, { size = 15, color = C.oldPage, font = "body", alpha = c, align = -1, wrap = wide })

	-- powers, one by one
	for i, p in win.powers do
		local from = 0.62 + i * 0.26
		local x = at(t, from, from + 0.22)
		if x > 0 then
			local y = top + 124 + i * 27
			local off = (1 - Ease.outCubic(x)) * 60
			diamond(pen, left + 6 + off, y, if p.big then 9 else 6, if p.big then color else C.gold, x)
			pen:text(left + 20 + off, y, p.label, { size = 14, color = C.textQuiet, alpha = x, align = -1 })
			pen:text(left + 88 + off, y, p.text, { size = if #p.text > 26 then 15 elseif p.big then 21 else 18, color = if p.big then C.goldPale else C.textOnInk, alpha = x, align = -1 })
		end
	end

	-- new, one star more, or eaten by the book
	local s = at(t, 1.9, 2.1)
	if s > 0 then
		local y = top + 9
		if win.isNew then
			local pop = Ease.back(s)
			pen:box(left + 25, y, 50 * pop, 21 * pop, color, s)
			pen:text(left + 25, y, "New", { size = 15 * pop, color = C.ink, alpha = s })
		elseif win.from then
			pen:text(left, y, `Better rank: {win.from} to {win.letter}`, { size = 16, color = C.goldPale, alpha = s, align = -1 })
		elseif win.ultra then
			pen:text(left, y, `You have it already: +{win.ultra} Ultra Luck`, { size = 15, color = C.goldPale, alpha = s, align = -1 })
		elseif win.maxStar > 0 and not win.feed then
			for i = 1, win.maxStar do
				local mine = i <= win.star
				local pop = if i == win.star then Ease.back(at(t, 2.0, 2.3)) else 1
				diamond(pen, left + 8 + (i - 1) * 20, y, 11 * pop, if mine then C.goldPale else C.night, s, C.gold)
			end
			pen:text(left + 16 + win.maxStar * 20, y, if win.star >= win.maxStar then "Full power" else "Stronger", { size = 15, color = C.goldPale, alpha = s, align = -1 })
		else
			local levels = win.levels or 0
			pen:text(left, y, if levels > 0 then `Fed to your book: +{levels} {if levels == 1 then "level" else "levels"}` else "Fed to your book", { size = 15, color = C.goldPale, alpha = s, align = -1 })
		end
	end

	-- buttons
	local e = at(t, 2.25, 2.45)
	if e > 0 then
		local y = h - 38
		local more = show:more()
		local forge = info.source == "forge"
		if info.waiting then
			pen:text(left + 4, y, (if forge then "Forging another" else "Filling another vessel") .. string.rep(".", 1 + math.floor(show.clock * 3) % 3), { size = 19, color = C.goldPale, alpha = e, align = -1 })
		elseif more then
			button(pen, info, "close", left + 84, y, 168, 44, if more == "gift" then "See its grimoire" else "See all " .. #(info.all or {}), true, e)
		elseif info.again then
			button(pen, info, "again", left + 68, y, 136, 44, if forge then "Forge another" else "Fill another", false, e)
			button(pen, info, "close", left + 216, y, 136, 44, "Continue", true, e)
		else
			button(pen, info, "close", left + 74, y, 148, 44, "Continue", true, e)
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
	local wide, rows = math.min(620, w - 40), math.ceil(#all / 2)
	local cell = math.min(38, (h - 150) / rows)
	local high = rows * cell + 66
	local x = Ease.outCubic(at(t, 0, 0.25))
	local mid = h / 2 - 22 + (1 - x) * 30
	pen:box(w / 2, h / 2, w + 4, h + 4, C.ink, 0.45 * x)
	plate(pen, w / 2, mid, wide, high, x)
	local fed, levels = 0, 0
	for _, win in all do
		fed += win.feed or 0
		levels += win.levels or 0
	end
	local top = mid - high / 2
	pen:text(w / 2 - wide / 2 + 20, top + 26, count(all), { size = 26, color = C.goldPale, font = "title", alpha = x, align = -1 })
	if fed > 0 then
		pen:text(w / 2 + wide / 2 - 20, top + 26, if levels > 0 then `Doubles fed your book: +{levels} {if levels == 1 then "level" else "levels"}` else "Doubles fed your book", { size = 15, color = C.textOnInk, alpha = x, align = 1 })
	end
	pen:box(w / 2, top + 44, wide - 36, 1.4, C.gold, x, { fade = "both" })
	for i, win in all do
		local a = at(t, 0.12 + i * 0.035, 0.27 + i * 0.035)
		if a > 0 then
			local left = w / 2 - wide / 2 + 20 + ((i - 1) % 2) * (wide / 2 - 4)
			local y = top + 48 + (math.floor((i - 1) / 2) + 0.5) * cell + (1 - Ease.outCubic(a)) * 12
			local color: Color3 = win.color
			local far = left + wide / 2 - 36
			if win.letter then
				if win.devil then
					for side = -1, 1, 2 do
						pen:box(left + 9 + side * 8.5, y - 9.5, 4, 8, color, a, { rot = side * 34 })
						pen:box(left + 9 + side * 9.8, y - 14, 2.4, 6, color, a, { rot = side * -8 })
					end
				end
				local letter = if win.devil then "SS" else win.letter
				pen:box(left + 9, y, 19, 19, C.ink, a, { rot = 45, line = color, width = 1.5, lineAlpha = a })
				pen:text(left + 9, y, letter, { size = (if #letter > 1 then 14 else 17) * Ease.back(a), color = color, alpha = a })
			else
				diamond(pen, left + 8, y, 11 * Ease.back(a), color, a, C.white)
			end
			pen:text(left + 29, y, win.name, { size = 19, color = if win.order >= 3 then color else C.textOnInk, alpha = a, align = -1 })
			if win.from then
				pen:text(far, y, `{win.from} to {win.letter}`, { size = 15, color = C.goldPale, alpha = a, align = 1 })
			elseif win.ultra then
				pen:text(far, y, `+{win.ultra} Ultra Luck`, { size = 14, color = C.goldPale, alpha = a, align = 1 })
			elseif win.isNew then
				pen:box(far - 18, y, 40, 18, color, a)
				pen:text(far - 18, y, "New", { size = 13, color = C.ink, alpha = a })
			else
				pen:text(far, y, win.grade, { size = 14, color = C.textQuiet, alpha = a, align = 1 })
			end
		end
	end
	local e = at(t, 0.5, 0.62)
	if e > 0 then
		button(pen, info, "close", w / 2, math.min(h - 30, mid + high / 2 + 32), 160, 44, "Continue", true, e)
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

-- every rank in a row, lit as far as the vessel has come
local function ladder(pen: Pen, steps: { any }, step: number, since: number, alpha: number)
	local n = #steps
	for i, s in steps do
		local x = pen.w / 2 + (i - (n + 1) / 2) * 38
		local on = i <= step
		local punch = if i == step then 1 + 0.7 * math.exp(-since * 11) else 1
		pen:box(x, pen.h - 34, 24 * punch, 24 * punch, if on then C.ink else C.night, alpha * (if on then 0.95 else 0.7), { rot = 45, line = if on then s.color else C.textQuiet, width = if on then 2 else 1, lineAlpha = alpha * (if on then 1 else 0.6) })
		pen:text(x, pen.h - 34, s.name, { size = (if #s.name > 1 then 15 else 18) * punch, color = if on then s.color:Lerp(C.white, 0.3) else C.textQuiet, alpha = alpha * (if on then 1 else 0.7) })
		if i < n then
			pen:box(x + 19, pen.h - 34, 6, 2, if i < step then s.color else C.textQuiet, alpha * (if i < step then 1 else 0.5))
		end
	end
end

function Card.draw(pen: Pen, show: any, info: Info)
	local phase, t, len = show.phase, show.t, show.len
	local w, h = pen.w, pen.h

	-- cinema bars while the story is running
	local size = 0
	if phase == "enter" then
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
		pen:text(w / 2, 74, if info.source == "starter" then "Your first grimoire" else "The Endless Library", { size = lerp(52, 46, Ease.outCubic(a)), color = C.goldPale, font = "title", alpha = a, line = C.ink, width = 3 })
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
	if show.sure and not show.short and (phase == "fill" or phase == "hush") or show.sure and phase == "fill" then
		local x = Ease.back(at(show.clock, 0.5, 0.9))
		local sure = show.win.steps[show.sure]
		pen:box(w / 2, 51, 300, 62, C.ink, 0.62 * at(show.clock, 0.4, 0.7), { fade = "both" })
		pen:text(w / 2, 40, if info.luck == "ultra" then "Ultra Luck" else "Lucky forge", { size = 32 * x, color = C.goldPale, font = "title", alpha = at(show.clock, 0.5, 0.7), line = C.ink, width = 3 })
		pen:text(w / 2, 66, if show.sure >= #show.win.steps then `{sure.name} for sure` else `{sure.name} or better for sure`, { size = 16, color = sure.color, alpha = at(show.clock, 0.7, 0.9), line = C.ink, width = 2 })
	end

	-- a devil
	if show.win.devil then
		if phase == "land" then
			local x = at(t, 0, 0.25)
			ladder(pen, show.win.steps, #show.win.steps, 9, 1 - at(t, 1.1, 1.4))
			pen:text(w / 2, h - 92, "SS", { size = 82, color = show.win.steps[#show.win.steps].color, font = "label", alpha = x * (1 - at(t, 1.1, 1.4)), line = C.ink, width = 4 })
		elseif phase == "dread" then
			local a = at(t, 2.55, 2.75) * (1 - at(t, len.dread - 0.2, len.dread))
			pen:text(w / 2, h - 72, "A devil heard you", { size = lerp(46, 40, Ease.outCubic(at(t, 2.55, 2.8))), color = show.win.color:Lerp(C.white, 0.35), font = "title", alpha = a, line = C.ink, width = 3 })
		elseif phase == "climb" then
			local s = t - len.climb * 0.62
			if s > 0.08 then
				local k = lerp(2.4, 1, Ease.outCubic(at(s, 0.08, 0.24)))
				pen:text(w / 2, h - 74, "Devil beast", { size = 62 * k, color = C.white, font = "title", alpha = at(s, 0.08, 0.16), line = show.win.color:Lerp(C.ink, 0.8), width = 5 })
				pen:box(w / 2, h - 42, 260 * at(s, 0.2, 0.5), 2, show.win.color, 1, { fade = "both" })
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
	local quiet = phase ~= "enter" and phase ~= "fill" and phase ~= "hush" and phase ~= "card" and phase ~= "list"
	counter(pen, show, info, if quiet then 0 elseif phase == "enter" then at(t, len.enter * 0.5, len.enter) else 1)
	if phase ~= "card" and phase ~= "list" then
		local wide = if KEY[info.device or ""] then 98 else 84
		button(pen, info, "skip", w - wide / 2 - 14 - (pen.edge or 0), 34, wide, 40, "Skip", false, 0.92)
	end
end

return Card
