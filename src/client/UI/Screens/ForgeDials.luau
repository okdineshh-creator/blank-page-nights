--!strict
-- The four dials of the forge. On top the luck and how it is made, on the left the chance of every rank, on the right the
-- kind of beast it bends to, and below that how strong the forge makes it. They only show numbers, Rules/Mix makes them.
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
local Show = require(Parts.Show)

local C = Theme.Color
local at, px = Fit.at, Fit.px
local MIDDLE, CENTRE = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5)
local CENTER, RIGHT, LEFT = Enum.TextXAlignment.Center, Enum.TextXAlignment.Right, Enum.TextXAlignment.Left
local WHEEL = { "fire", "sound", "earth", "air", "frost", "water", "storm", "ink", "glass", "paper" } -- neighbours look alike

local Dials = {}

-- where the scene lies on the screen, in units. s and k = how large the words on top and the dials at the sides are,
-- ledge = where the shelf begins
export type Place = { w: number, h: number, left: number, right: number, s: number, f: number, k: number, x: number, y: number, ledge: number }
-- everything the dials show at once
export type Now = {
	own: number, emblems: number, ink: number, luck: number, -- own luck x emblems x ink = luck. 1 = 100%
	ranks: { [string]: number }, -- units of every rank, and of "devil"
	lean: { [string]: number }, toward: string?, share: number, -- how much of each magic, and the strongest one
	beast: string?, units: number, -- who comes most likely, and how likely
	factor: number, pairs: number, -- how many neighbours have the same magic, and what that makes
}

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

-- short enough for a dial. The long list behind Details has every digit
local function percent(units: number): string
	local p = units / 1000
	if p >= 10 then
		return string.format("%.1f%%", p)
	elseif p >= 1 then
		return string.format("%.2f%%", p)
	end
	local s = string.gsub(string.format("%.3f", p), "0+$", "")
	return string.gsub(s, "%.$", "") .. "%"
end

-- ───────────── luck ─────────────

local function luck(holder: Frame, s: number): (Now, boolean) -> ()
	-- how it is made: you, times the emblems, times the ink
	local row = Make.box(holder, at(1, 0, 0, 19 * s), at(0, 0, 0, 6 * s), { Name = "Made" })
	Make.list(row, true, 5 * s, { HorizontalAlignment = Enum.HorizontalAlignment.Center })
	local size = math.max(15, 16 * s)
	local function part(order: number, icon: string, color: Color3, first: boolean): (Frame, TextLabel)
		local cell = Make.box(row, at(0, 0, 0, size), nil, { AutomaticSize = Enum.AutomaticSize.X, LayoutOrder = order, Name = icon })
		Make.list(cell, true, 4 * s)
		if not first then
			Make.word(cell, "label", size * 0.9, "x", C.textQuiet, { LayoutOrder = 1 })
		end
		local box = Make.box(cell, at(0, size * 1.1, 0, size * 1.1), nil, { LayoutOrder = 2 })
		local sign = Icon.draw(box, icon, size * 1.1, color, C.ink, C.white)
		sign.AnchorPoint, sign.Position = MIDDLE, CENTRE
		local word = Make.word(cell, "number", size, "", C.parchment, { LayoutOrder = 3 })
		Make.outline(word, C.ink, 1.4)
		return cell, word
	end
	local _, you = part(1, "allies", C.parchment, true)
	local _, loot = part(2, "power", C.gold, false)
	local inkCell, ink = part(3, "ink", Content.rank.E.color, false)

	local line = Make.box(holder, at(1, 0, 0, 52 * s), at(0, 0, 0, 24 * s), { Name = "Luck" })
	Make.list(line, true, 8 * s, { HorizontalAlignment = Enum.HorizontalAlignment.Center })
	local word = Make.word(line, "title", 34 * s, "Luck", C.goldPale, { LayoutOrder = 1 })
	Make.outline(word, C.ink, 2 * s)
	local big = Make.word(line, "number", 52 * s, "", C.gold, { LayoutOrder = 2, Name = "Number" })
	Make.outline(big, C.ink, 2.6 * s)

	local before: number? = nil
	return function(now, loud)
		you.Text, loot.Text = whole(now.own), whole(now.emblems)
		inkCell.Visible, ink.Text = now.ink > 1, tostring(now.ink)
		Motion.roll(big, now.luck, whole, 0.55)
		local gain = now.luck - (before or now.luck)
		before = now.luck
		if loud and math.abs(gain) > 0.004 then
			Link.sound(if gain > 0 then "dial.up" else "dial.down")
			Motion.beat(big, if gain > 0 then 1.32 else 0.86)
			Motion.beat(loot, 1.3)
			big.TextColor3 = if gain > 0 then C.white else C.danger
			Motion.over(big, 0.6, { TextColor3 = C.gold })
			if gain > 0 then
				Burst.sparks(holder, at(0.5, 30 * s, 0, 50 * s), C.goldPale, { count = 10, reach = 90 * s, size = 9 * s })
				Burst.rise(holder, at(0.5, 128 * s, 0, 58 * s), "+" .. whole(gain), C.easy, 24 * s)
			end
		end
	end
end

-- ───────────── the chance of every rank ─────────────

-- one blade for every rank, the best on top. Together they look like a flame, and luck pushes it upward
local function ranks(holder: Frame, k: number): (Now, boolean) -> ()
	type Row = { id: string, blade: Frame, high: number, words: TextLabel }
	local rows: { Row } = {}
	local spine, most = 68 * k, 112 * k
	local y = 0
	local order = { "devil" }
	for i = #Content.ranks, 1, -1 do
		table.insert(order, Content.ranks[i].id)
	end
	for _, id in order do
		local devil = id == "devil"
		local rank = if devil then Content.devil else Content.rank[id]
		local high = if devil then 31 * k else 21 * k
		local mid = y + high / 2
		local blade = Plate.blade(holder, 4, high * 0.76, at(0, spine, 0, mid), rank.light, { Name = "Share" }, rank.color)
		Piece.rank(holder, id, high * (if devil then 1.08 else 1), at(0, spine, 0, mid), { ZIndex = 3 })
		if devil then
			Page.loud(holder, "title", 22 * k, "Devil", rank.light, { Size = at(0, spine - 27 * k, 0, high), Position = at(0, 0, 0, y), TextXAlignment = RIGHT, ZIndex = 3 })
		end
		local size = math.max(15, 17 * k)
		local words = Page.loud(holder, "number", size, "", C.parchment, { Size = at(0, 60 * k, 0, high), Position = at(1, -60 * k, 0, y), TextXAlignment = RIGHT, ZIndex = 4, Name = `Chance{id}` })
		table.insert(rows, { id = id, blade = blade, high = high * 0.76, words = words })
		y += high + (if devil then 3 * k else 1.6 * k)
	end
	local before: { [string]: number } = {}
	return function(now, loud)
		local top = 1
		for _, rank in Content.ranks do
			top = math.max(top, now.ranks[rank.id] or 0)
		end
		for i, row in rows do
			local units = now.ranks[row.id] or 0
			local share = if row.id == "devil" then 0.2 elseif units > 0 then (units / top) ^ 0.62 else 0
			-- it runs upward like a flame: the lowest rank moves first
			Motion.over(row.blade, 0.42, { Size = UDim2.fromOffset(px(share * most), px(row.high)) }, Enum.EasingStyle.Back, nil, (#rows - i) * 0.022)
			Motion.roll(row.words, units, percent, 0.5)
			row.words.TextTransparency = if units > 0 then 0 else 0.6
			if loud and before[row.id] and units > before[row.id] then
				row.words.TextColor3 = C.easy
				Motion.over(row.words, 0.9, { TextColor3 = C.parchment })
			end
			before[row.id] = units
		end
	end
end

-- ───────────── what it bends to ─────────────

local function wheel(holder: Frame, c: number): (Now, boolean) -> ()
	local size = 126 * c
	local face = Make.box(holder, at(0, size, 0, size), at(0.5, 0, 0, size / 2), { AnchorPoint = MIDDLE, Name = "Wheel" })
	local function disc(share: number, color: Color3, z: number): Frame
		local d = Make.box(face, UDim2.fromScale(share, share), CENTRE, { AnchorPoint = MIDDLE, BackgroundColor3 = color, ZIndex = z })
		Make.round(d)
		return d
	end
	Make.stroke(disc(1, C.ink, 1), C.gold, 2 * c)
	-- a beam from the middle to the magic it bends to
	local beam = disc(0.99, C.gold, 2)
	beam.BackgroundTransparency = 1
	local light = Make.fade(beam, -90, { 0, 0.95, 0.07, 0.6, 0.15, 0, 0.85, 0, 0.93, 0.6, 1, 0.95 }, { Type = Enum.GradientType.Conical })
	local signs: { [string]: { spot: Frame, quiet: Frame, lit: Frame, turn: number } } = {}
	for i, id in WHEEL do
		local a = math.rad((i - 1) * 36 - 90)
		local magic = Content.element[id]
		local spot = Make.box(face, UDim2.fromScale(0.17, 0.17), UDim2.fromScale(0.5 + math.cos(a) * 0.4, 0.5 + math.sin(a) * 0.4), { AnchorPoint = MIDDLE, BackgroundColor3 = C.night, ZIndex = 3, Name = magic.name })
		Make.round(spot)
		local quiet = Icon.draw(spot, id, size * 0.112, magic.main:Lerp(C.ink, 0.35), C.night, magic.deep)
		local lit = Icon.draw(spot, id, size * 0.124, Make.over(magic.main), magic.main, magic.light)
		for _, sign in { quiet, lit } do
			sign.AnchorPoint, sign.Position = MIDDLE, CENTRE
		end
		signs[id] = { spot = spot, quiet = quiet, lit = lit, turn = (i - 1) * 36 - 90 }
	end
	local middle = disc(0.62, C.night, 3)
	Make.stroke(middle, C.goldDeep, 1.6 * c)
	local tint = Make.glow(middle, UDim2.fromScale(1, 1), CENTRE, C.goldDeep, 0.9)

	local name = Page.loud(holder, "title", 25 * c, "", C.white, { Size = at(1, 0, 0, 25 * c), Position = at(0, 0, 0, size + 4 * c), TextXAlignment = CENTER, Name = "Toward" })
	local who = Page.loud(holder, "label", math.max(15, 16 * c), "", C.parchment, { Size = at(1, 0, 0, 18 * c), Position = at(0, 0, 0, size + 28 * c), TextXAlignment = CENTER, Name = "Beast" })

	local shown: string? = nil
	local remove: (() -> ())? = nil
	return function(now, loud)
		local magic = if now.toward then Content.element[now.toward] else nil
		for id, sign in signs do
			local share = now.lean[id] or 0
			sign.lit.Visible, sign.quiet.Visible = share > 0, share == 0
			Motion.to(sign.spot, "quick", {
				BackgroundColor3 = if share > 0 then Content.element[id].main else C.night,
				Size = UDim2.fromScale(0.17 + 0.09 * share, 0.17 + 0.09 * share),
			})
		end
		Motion.over(beam, 0.4, { BackgroundTransparency = if magic then 0.85 - 0.75 * now.share else 1, BackgroundColor3 = if magic then magic.main else C.gold })
		Motion.over(tint, 0.4, { BackgroundColor3 = if magic then magic.main else C.goldDeep })
		if magic then
			-- the short way round, and a little too far before it settles
			local turn = signs[now.toward :: string].turn
			local way = (turn - light.Rotation + 180) % 360 - 180
			Motion.over(light, if loud then 0.6 else 0.01, { Rotation = light.Rotation + way }, Enum.EasingStyle.Back)
			name.Text, name.TextColor3 = `Bends to {string.lower(magic.name)}`, magic.light
		else
			name.Text, name.TextColor3 = "Any kind of beast", C.parchment
		end
		local beast = if now.beast then Content.beast[now.beast] else nil
		who.Text = if beast then `{beast.name} {percent(now.units)}` else ""
		if now.beast ~= shown then
			shown = now.beast
			if remove then
				remove()
				remove = nil
			end
			if beast then
				remove = Show.model(middle, "beast", beast.id, UDim2.fromScale(1.04, 1.04), UDim2.fromScale(-0.02, -0.04), { z = 3 })
				if loud then
					Motion.beat(middle, 1.16)
				end
			end
		end
	end
end

-- ───────────── forge factor ─────────────

local function factor(holder: Frame, c: number): (Now, boolean) -> ()
	local size = math.max(15, 15 * c)
	local sign = Icon.draw(holder, "forge", 34 * c, C.parchment, C.ink, C.gold)
	sign.AnchorPoint, sign.Position = Vector2.new(1, 0.5), at(0.5, -34 * c, 0, 23 * c)
	local number = Page.loud(holder, "number", 28 * c, "", C.gold, { Size = at(0.5, 30 * c, 0, 28 * c), Position = at(0.5, -28 * c, 0, 0), TextXAlignment = LEFT, Name = "Factor" })
	local why = Page.loud(holder, "label", size, "", C.parchment, { Size = at(0.5, 30 * c, 0, 17 * c), Position = at(0.5, -28 * c, 0, 28 * c), TextXAlignment = LEFT, Name = "Why" })
	local before = 1
	return function(now, loud)
		number.Text = `Forge x{string.format("%.2f", now.factor)}`
		why.Text = if now.pairs == 5 then "The ring is closed" elseif now.pairs == 0 then "Match neighbours" elseif now.pairs == 1 then "1 pair matches" else `{now.pairs} pairs match`
		if loud and now.factor > before + 0.001 then
			Motion.beat(number, 1.25)
			number.TextColor3 = C.white
			Motion.over(number, 0.6, { TextColor3 = C.gold })
		end
		before = now.factor
	end
end

-- ───────────── all of them ─────────────

export type Dials = { show: (Now, boolean) -> (), slide: (boolean, number?) -> () }

function Dials.new(layer: Instance, place: Place): Dials
	local s = place.s
	local holders: { { box: Frame, home: UDim2, away: UDim2 } } = {}
	-- waits outside the screen until it slides in
	local function holder(name: string, size: UDim2, home: UDim2, away: UDim2): Frame
		local box = Make.box(layer, size, away, { ZIndex = 4, Name = name })
		table.insert(holders, { box = box, home = home, away = away })
		return box
	end

	local top = holder("Luck", at(0, 330 * s, 0, 76 * s), at(0, place.x - 165 * s, 0, 0), at(0, place.x - 165 * s, 0, -110 * s))
	-- the flame of ranks below Roblox's own buttons, the wheel below ours
	local from = Fit.top + 4
	local k = place.k
	local y = from + (place.ledge - from - 216 * k) / 2
	local tower = holder("Ranks", at(0, 172 * k, 0, 212 * k), at(0, place.left + 8 * s, 0, y), at(0, -190 * k, 0, y))
	local c = math.min(k, (place.ledge - 56) / 224)
	local right, low = place.w - place.right - 190 * c, 54 + (place.ledge - 54 - 222 * c) / 2
	local kind = holder("Kind", at(0, 190 * c, 0, 174 * c), at(0, right, 0, low), at(0, place.w + 20, 0, low))
	local forge = holder("Factor", at(0, 190 * c, 0, 48 * c), at(0, right, 0, low + 176 * c), at(0, place.w + 20, 0, low + 176 * c))

	local show = { luck(top, s), ranks(tower, k), wheel(kind, c), factor(forge, c) }
	return {
		show = function(now, loud)
			for _, fn in show do
				fn(now, loud)
			end
		end,
		-- in from the edges, or out over them
		slide = function(on, seconds)
			for i, one in holders do
				if on then
					Motion.over(one.box, seconds or 0.5, { Position = one.home }, Enum.EasingStyle.Back, nil, (i - 1) * 0.05)
				else
					Motion.over(one.box, seconds or 0.2, { Position = one.away }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
				end
			end
		end,
	}
end

return Dials
