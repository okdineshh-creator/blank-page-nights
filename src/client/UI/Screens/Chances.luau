--!strict
-- Every single thing that can come out of the altar, the vessel or the forge, or turn up at a station, each with its own
-- chance. Opened with their Details button. The numbers come from the rules, the same ones the server rolls with.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Content = require(Shared:WaitForChild("Content"))
local Grind = require(Shared:WaitForChild("Content"):WaitForChild("Grind"))
local Theme = require(Shared:WaitForChild("Theme"))
local Odds = require(Shared:WaitForChild("Rules"):WaitForChild("Odds"))
local Loot = require(Shared:WaitForChild("Rules"):WaitForChild("Loot"))
local Mix = require(Shared:WaitForChild("Rules"):WaitForChild("Mix"))
local Tiers = require(Shared:WaitForChild("Rules"):WaitForChild("Tiers"))
local Clean = require(Shared:WaitForChild("Util"):WaitForChild("Clean"))
local Fmt = require(Shared:WaitForChild("Util"):WaitForChild("Fmt"))
local Parts = script.Parent.Parent.Parts
local Button = require(Parts.Button)
local Fit = require(Parts.Fit)
local Icon = require(Parts.Icon)
local Link = require(Parts.Link)
local Make = require(Parts.Make)
local Page = require(Parts.Page)
local Piece = require(Parts.Piece)
local Plate = require(Parts.Plate)
local Posts = require(Parts.Posts)
local Secret = require(Parts.Secret)
local Tier = require(Parts.Tier)
local Anvil = require(script.Parent.Forge)
local Dials = require(script.Parent.ForgeDials)

local C = Theme.Color
local at = Fit.at
local RIGHT = Enum.TextXAlignment.Right
local CENTER = Enum.TextXAlignment.Center

local Chances = {}

-- word and color say how rare it is, order sorts the list, the best first. many = so many things with the same chance each
type Row = { name: string, word: string, color: Color3, order: number, share: number, many: number? }
-- a rank of the sure forge: who would come, and the luck it takes
type Step = { rank: string, name: string, new: boolean, luck: number, now: boolean }
type List = { title: string, line: string, rows: { Row }, steps: { Step }? }

local function row(name: string, rarityId: string, share: number): Row
	local rarity = (Theme.Rarity :: any)[rarityId]
	return { name = name, word = rarity.name, color = rarity.color, order = rarity.order, share = share }
end

local function altar(view: any): List
	local luck = view.boosts and view.boosts.luck or 0
	local rows: { Row } = {}
	for _, entry in Odds.altar(luck) do
		local books = {}
		for _, book in Content.books do
			if book.rarity == entry.id and not (book :: any).withBeast then
				table.insert(books, book)
			end
		end
		for _, book in books do
			table.insert(rows, row(book.name, book.rarity, entry.units / #books / Odds.Total))
		end
	end
	return { title = "Every grimoire", line = if luck > 0 then `Your luck of {Fmt.percent(luck)} is counted in` else "One roll at the altar", rows = rows }
end

local function vessel(view: any): List
	local rows: { Row } = {}
	for _, entry in Odds.allies(view) do
		local knight = Content.knight[entry.id]
		table.insert(rows, row(knight.name, knight.rarity, entry.units / Odds.Total))
	end
	return { title = "Everyone inside", line = "Every new place brings three more knights", rows = rows }
end

-- The sure forge: every rank with the luck it takes, and the beast that these emblems would call there. The best first
local function steps(view: any, mix: { [number]: string }, charm: string?): { Step }
	local B, out = Grind.Beast, {} :: { Step }
	local asks: { [string]: number } = if charm == "ultra" then { S = 0, SS = B.ultra.from } else B.asks
	local lying = if next(mix) then mix else Mix.same("F")
	local each, now = Mix.strength(1, lying, charm), if next(mix) then Mix.sure(view, mix, charm).rank else ""
	for i = #Content.ranks, 1, -1 do
		local rank = Content.ranks[i].id
		local luck = asks[rank]
		if luck then
			local id = Mix.sure(view, lying, charm, luck / each).id
			table.insert(out, { rank = rank, name = Content.beast[id].name, new = view.beasts[id] == nil, luck = luck, now = rank == now })
		end
	end
	return out
end

-- the beasts for the emblems and the ink that are in the forge right now
local function forge(view: any): List
	local mix, charm, level = Anvil.now()
	local open = Secret.open(view, mix, level)
	local rows: { Row } = {}
	local dark: Row? = nil -- the devils nobody knows yet, all equally likely
	if not open then
		table.insert(rows, { name = "Unknown devil", word = `From level {Secret.from}`, color = Content.devil.color, order = Content.devil.order, share = 0 })
	end
	for _, entry in Mix.odds(view, mix, charm, nil, nil, level) do
		local rank, share = if entry.devil then Content.devil else Content.rank[entry.rank], entry.units / Odds.Total
		local unknown = Secret.is(view, entry.id)
		if unknown and dark and dark.share == share then
			dark.many = (dark.many or 1) + 1
			dark.name = `{dark.many} unknown devils`
			continue
		end
		local new: Row = { name = if unknown then "Unknown devil" else Content.beast[entry.id].name, word = if entry.devil then rank.name else `Rank {rank.name}`, color = rank.color, order = rank.order, share = share }
		dark = if unknown then new else dark
		table.insert(rows, new)
	end
	local n = 0
	for _ in mix do
		n += 1
	end
	local with = { if n == 0 then "No emblems yet" elseif n == 1 then "1 emblem" else `{n} emblems` }
	if charm then
		table.insert(with, if charm == "ultra" then "Ultra Luck" else "Lucky Ink")
	end
	if open and (view.devil or 0) > 0 then
		table.insert(with, "Devil Ink")
	end
	local sure = Grind.Forge.sure and (view.forges or 0) > 0
	return {
		title = if sure then "This forge" else "Every beast", rows = rows, steps = if sure then steps(view, mix, charm) else nil,
		line = `{table.concat(with, ", ")}, luck {Dials.whole(Mix.strength(view.luck or 1, mix, charm))}`,
	}
end

-- the emblems that turn up at a station of Power Level Grinding, one every minute
local function station(view: any, id: string?): List
	local post = Posts.get(view, id or "") or Posts.all(view)[1]
	local rows: { Row } = {}
	local list, level = Posts.finds(view, post)
	for _, entry in list do
		local rank = Content.rank[entry.rank]
		local piece = Content.lootItem[Loot.piece(rank.order, level)]
		table.insert(rows, { name = piece.name, word = `Rank {rank.name}`, color = rank.color, order = rank.order, share = entry.units / Odds.Total })
	end
	return { title = Posts.name(post), line = `One emblem of level {level} every minute`, rows = rows }
end

-- the beasts that can follow you when the boss of a wave falls
local function boss(view: any): List
	local rows: { Row } = {}
	for _, one in Tiers.shares() do
		local tier = Content.tier[one.tier]
		table.insert(rows, { name = Content.beast[one.id].name, word = tier.name, color = tier.color, order = tier.order, share = one.units / Tiers.Total })
	end
	local wait = math.ceil(Tiers.wait(view, workspace:GetServerTimeNow()) / 60)
	local when = if wait > 0 then `again in {wait} min` elseif Tier.met(view) then `one every {Tiers.rest // 60} min at most` else "your first last boss 100%"
	return { title = "Who follows you", line = `Boss {Tiers.chance("mid")}%, last boss {Tiers.chance("captain")}%, {when}`, rows = rows }
end

local LISTS: { [string]: (any, string?) -> List } = { altar = altar, library = vessel, forge = forge, station = station, boss = boss }
local BACK = { boss = "beasts" } -- the page a list belongs to, when it has another name

-- written out in full, small numbers with more digits. The second answer is true when it had to be rounded
local function percent(share: number): (string, boolean)
	local whole = share * 100
	local text = string.format(if whole > 0.01 then "%.6f" else "%.9f", whole)
	text = string.gsub(string.gsub(text, "0+$", ""), "%.$", "")
	return text .. "%", math.abs((tonumber(text) :: number) - whole) > 1e-9
end

function Chances.build(spread: any, clean: any, api: any, detail: any?)
	local State = Link.State
	-- which list, and for a station which one: "station:L1P"
	local parts = string.split(if type(detail) == "string" then detail else "", ":")
	local from, which = if LISTS[parts[1]] then parts[1] else "altar", parts[2]
	if not State or not State.view then
		return
	end
	local inner = Clean.new()
	clean:add(function()
		inner:clean()
	end)
	local pad, roomy = Page.pad, spread.roomy
	local w, h = spread.w - 2 * pad, spread.h - 2 * pad
	local size, rowH = if roomy then 22 else 17, if roomy then 31 else 23
	local buttonH = if roomy then 62 else 46

	-- what more luck would bring: every rank with its beast and the luck it takes. The one that is reached lies on gold
	local function climb(page: Frame, ladder: { Step }, x: number, y: number, across: number, room: number)
		local letters = if roomy then 36 else 25
		Page.title(page, "More luck, better beast", x, y, letters, across)
		Make.text(page, "label", size * 0.94, "Same emblems, same luck, same beast", Page.quiet, { Size = at(0, across, 0, size + 2), Position = at(0, x, 0, y + letters + 2) })
		y += letters + size + (if roomy then 18 else 7)
		local tall = math.min(rowH * 1.35, (room - letters - size - (if roomy then 18 else 7) + (if roomy then 27 else 20)) / #ladder)
		for i, step in ladder do
			local top = y + (i - 1) * tall
			if step.now then
				Make.box(page, at(0, across + 12, 0, tall), at(0, x - 6, 0, top), { BackgroundColor3 = C.gold, BackgroundTransparency = 0.55, Name = "Now" })
			end
			Piece.rank(page, step.rank, math.min(tall * 0.92, size * 1.3), at(0, x + 9, 0, top + tall / 2), { ZIndex = 2 })
			Make.text(page, "label", size, step.name, C.textOnPage, { Size = at(0, across * 0.5 - 26, 0, tall), Position = at(0, x + 26, 0, top) })
			Make.text(page, "label", size * 0.88, if step.new then "New" else "Yours", if step.new then C.goldDeep else Page.quiet, { Size = at(0, across * 0.2, 0, tall), Position = at(0, x + across * 0.52, 0, top) })
			Make.text(page, "number", size, if step.luck > 0 then Dials.whole(step.luck) else "Any luck", C.textOnPage, { Size = at(0, across * 0.28, 0, tall), Position = at(0, x + across * 0.72, 0, top), TextXAlignment = RIGHT })
			Make.box(page, at(0, across, 0, 1), at(0, x, 0, top + tall), { BackgroundColor3 = C.goldDeep, BackgroundTransparency = 0.75 })
		end
	end

	local at1 = 1 -- the leaf that is open, when the list is long

	local function draw()
		inner:clean()
		local list = LISTS[from](State.view, which)
		table.sort(list.rows, function(a: Row, b: Row): boolean
			if a.order ~= b.order then
				return a.order > b.order
			end
			return a.name < b.name
		end)
		local pages = { inner:add(Make.box(spread.left, UDim2.fromScale(1, 1), nil, { Name = "First" })), inner:add(Make.box(spread.right, UDim2.fromScale(1, 1), nil, { Name = "Second" })) }

		local letters = if roomy then 44 else 30
		local top = pad + (if spread.clear > 0 then 26 else 0) -- below the corner Roblox uses on phones
		Page.title(pages[1], list.title, pad, top, letters, w)
		Make.text(pages[1], "label", size * 0.94, list.line, Page.quiet, { Size = at(0, w, 0, size + 2), Position = at(0, pad, 0, top + letters + 2) })
		local starts = { top + letters + size + (if roomy then 20 else 9), pad }
		local ends = { h + pad, h + pad - buttonH - size - (if roomy then 18 else 8) }
		local room = { ends[1] - starts[1], ends[2] - starts[2] }
		local fits = { math.floor(room[1] / rowH), math.floor(room[2] / rowH) }
		local each = fits[1] + fits[2]
		local tall: number = rowH
		local leaves = math.max(1, math.ceil(#list.rows / each))
		local ladder = if #list.rows <= fits[1] then list.steps else nil
		if ladder then
			fits[1] = #list.rows
			tall = math.min(rowH * 1.5, room[1] / #list.rows)
			climb(pages[2], ladder, pad, starts[2], w, room[2])
		elseif leaves == 1 then
			-- a short list spreads over both pages
			fits[1] = math.ceil(#list.rows * room[1] / (room[1] + room[2]))
			tall = math.min(rowH * 1.5, room[1] / fits[1], room[2] / math.max(1, #list.rows - fits[1]))
		end
		at1 = math.clamp(at1, 1, leaves)

		local rounded = false
		for i, row in list.rows do
			local text, cut = percent(row.share)
			text ..= if row.many then " each" else ""
			rounded = rounded or cut
			local n = i - (at1 - 1) * each
			if n < 1 or n > each then
				continue
			end
			local side = if n <= fits[1] then 1 else 2
			local line = if side == 1 then n else n - fits[1]
			local y = starts[side] + (line - 1) * tall
			local page = pages[side]
			local color = row.color
			Plate.gem(page, at(0, pad + 7, 0, y + tall / 2), size * 0.76, C.ink)
			Plate.gem(page, at(0, pad + 7, 0, y + tall / 2), size * 0.54, color, { ZIndex = 2 })
			local name = math.min(size, (w * 0.5 - 27) / (#row.name * 0.3)) -- a long name gets smaller letters
			Make.text(page, "label", name, row.name, C.textOnPage, { Size = at(0, w * 0.5 - 21, 0, tall), Position = at(0, pad + 21, 0, y) })
			Make.text(page, "label", size * 0.88, row.word, Page.quiet, { Size = at(0, w * 0.24, 0, tall), Position = at(0, pad + w * 0.5, 0, y) })
			Make.text(page, "number", math.min(size, w / #text), text, C.textOnPage, { Size = at(0, w * 0.3, 0, tall), Position = at(0, pad + w * 0.7, 0, y), TextXAlignment = RIGHT })
			Make.box(page, at(0, w, 0, 1), at(0, pad, 0, y + tall), { BackgroundColor3 = C.goldDeep, BackgroundTransparency = 0.75 })
		end

		-- the way back, and the other leaves of a long list
		local page, y = pages[2], h + pad - buttonH
		Make.text(if ladder then pages[1] else page, "label", size * 0.9, if rounded then "Long numbers are rounded. Together they make 100%" else "Together they make exactly 100%", Page.quiet, { Size = at(0, w, 0, size), Position = at(0, pad, 0, if ladder then h + pad - size else y - size - (if roomy then 9 else 4)), TextXAlignment = CENTER })
		local arrow = buttonH * 1.1
		local wide = if leaves > 1 then w - 2 * arrow - 60 else w
		Button.color(page, "Back", at(0, wide, 0, buttonH), at(0, pad, 0, y), spread.color, function()
			if which then
				api.open("train", which)
			else
				api.open(BACK[from] or from)
			end
		end, { text = if roomy then 28 else 21, icon = "left" })
		if leaves > 1 then
			local x = pad + wide
			Make.text(page, "number", size, `{at1} of {leaves}`, C.textOnPage, { Size = at(0, 60, 0, buttonH), Position = at(0, x + arrow, 0, y), TextXAlignment = CENTER })
			for i, side in { "left", "right" } do
				local way = if i == 1 then -1 else 1
				local b = Button.color(page, "", at(0, arrow - 6, 0, buttonH), at(0, x + 6 + (i - 1) * (arrow + 60 - 6), 0, y), spread.color, function()
					at1 += way
					draw()
				end, { sound = "ui.page" })
				local face = b:FindFirstChild("Paint", true) :: Frame
				local sign = Icon.draw(face, side, buttonH * 0.4, Make.over(spread.color), spread.color)
				sign.AnchorPoint, sign.Position = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5)
				Button.enable(b, at1 + way >= 1 and at1 + way <= leaves)
			end
		end
	end
	draw()
	-- luck and new beasts change the numbers while you look at them
	clean:add(State.on("*", function(_, old)
		if old.boosts ~= nil or old.luck ~= nil or old.areas ~= nil or old.forges ~= nil or old.devil ~= nil or old.forgeFree ~= nil then
			draw()
		end
	end))
end

return Chances
