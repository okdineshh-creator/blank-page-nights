--!strict
-- The donation page. Left page: the amounts, one tap each. Right page: an amount of your own and what you have given so far.
-- Roblox's own window asks before anything is paid, and nobody gets anything for it in the game.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Content = require(Shared:WaitForChild("Content"))
local Theme = require(Shared:WaitForChild("Theme"))
local Rules = require(Shared:WaitForChild("Rules"):WaitForChild("Donate"))
local Titles = require(Shared:WaitForChild("Rules"):WaitForChild("Titles"))
local Clean = require(Shared:WaitForChild("Util"):WaitForChild("Clean"))
local Fmt = require(Shared:WaitForChild("Util"):WaitForChild("Fmt"))
local Parts = script.Parent.Parent.Parts
local Burst = require(Parts.Burst)
local Button = require(Parts.Button)
local Fit = require(Parts.Fit)
local Icon = require(Parts.Icon)
local Link = require(Parts.Link)
local Make = require(Parts.Make)
local Motion = require(Parts.Motion)
local Page = require(Parts.Page)
local Plate = require(Parts.Plate)

local C, PINK, INK = Theme.Color, Content.element.glass, Content.element.ink
local at = Fit.at
local CENTER, TOP = Enum.TextXAlignment.Center, Enum.TextYAlignment.Top
local MIDDLE = Vector2.new(0.5, 0.5)
local GAP, COLUMNS = 6, 4
local LETTERS = 5 -- 10000 has five digits, nobody can type more

local Donate = {}
local typed = "" -- your own amount, kept while the page is built again for a new screen size

local function ask(amount: number)
	Link.call(Link.Actions, "ask", "Donate", amount)
end

-- ───────────── left page: the amounts ─────────────

-- one of them: a sign and a number below it
local function cell(page: Frame, words: string, icon: string, share: number, w: number, h: number, x: number, y: number, color: Color3, fn: () -> ()): TextButton
	local b = Button.bare(page, at(0, w, 0, h), at(0, x, 0, y), fn)
	b.Name = words
	b:SetAttribute("Color", color)
	local face = Button.body(b, b, { main = color, deep = color:Lerp(C.ink, 0.45), sign = C.white })
	local text = math.min(h * 0.27, w * 0.31)
	local sign = Icon.draw(face, icon, math.min(w, h) * share, C.white, color)
	sign.AnchorPoint, sign.Position = MIDDLE, at(0.5, 0, 0.5, -text * 0.62)
	Page.loud(face, "number", text, words, C.white, { Size = at(1, 0, 0, text), Position = at(0, 0, 1, -text - h * 0.09), TextXAlignment = CENTER, Name = "Words" })
	return b
end

-- the picture with the heart, and below it every amount. Returns the heart
local function left(page: Frame, spread: any, have: { number }, custom: () -> ()): Frame
	local pad, roomy = Page.pad, spread.roomy
	local w, h = spread.w - 2 * pad, spread.h - 2 * pad
	local tall = h * (if roomy then 0.36 else 0.38)
	local panel = Page.picture(page, roomy, w, tall, PINK, "Donate", "You get nothing for it in the game")
	local size = tall * 0.66
	local heart = Icon.draw(panel, "health", size, PINK.main, PINK.deep)
	heart.AnchorPoint, heart.Position = MIDDLE, at(1, -size * 0.78, 0.45, 0)
	if Motion.idle() then
		Motion.sway(heart, 0.7, { Size = at(0, size * 1.12, 0, size * 1.12) })
	end

	local list = Config.Donate.amounts
	local top = pad + tall + GAP + 2
	local cw, ch = (w - GAP * (COLUMNS - 1)) / COLUMNS, (h + pad - top - GAP) / 2 -- two rows, so that nothing stays empty
	for i = 1, #list + 1 do
		local amount = list[i]
		local x, y = pad + (i - 1) % COLUMNS * (cw + GAP), top + (i - 1) // COLUMNS * (ch + GAP)
		local b: TextButton
		if amount then
			local much = i / #list -- the more, the bigger the heart
			b = cell(page, Titles.score("donated", amount), "health", 0.26 + 0.2 * much, cw, ch, x, y, PINK.deep:Lerp(PINK.main, 0.35 + 0.65 * much), function()
				ask(amount)
			end)
			Button.enable(b, Rules.split(amount, have) ~= nil)
		else
			b = cell(page, "Custom", "quill", 0.4, cw, ch, x, y, INK.main, custom)
			Button.enable(b, #have > 0)
		end
		Motion.arrive(b, 0.025 * i)
	end
	return heart
end

-- ───────────── right page: your own amount ─────────────

-- what is typed, as a number, and a word about it: how Roblox will ask, or which amounts are close to one that does not work
local function read(have: { number }): (number?, string, { number })
	local wish = tonumber(typed)
	local least, most = Config.Donate.least, Rules.most(have)
	if not wish then
		return nil, `Any number from {least} to {Fmt.whole(most)}`, {}
	elseif wish < least then
		return nil, `{least} Robux is the least`, { least }
	elseif wish > most then
		return nil, `{Fmt.whole(most)} Robux is the most`, { most }
	end
	local parts = Rules.split(wish, have)
	if not parts then
		local close: { number } = {}
		for _, n in { Rules.near(wish, have) } do
			table.insert(close, n)
		end
		return nil, "This one does not work. Try", close
	end
	return wish, if #parts == 1 then "Roblox asks you before you pay" else `Roblox asks you {#parts} times: {table.concat(parts, " + ")}`, {}
end

-- the box, the button and the line below them. Returns the box, and how far down it goes
local function own(page: Frame, spread: any, have: { number }): (TextBox, number)
	local pad, roomy = Page.pad, spread.roomy
	local w = spread.w - 2 * pad
	local title, high, size = if roomy then 46 else 28, if roomy then 66 else 46, if roomy then 30 else 21
	Page.title(page, "Your own amount", pad, pad, title, w)
	local y = pad + title + (if roomy then 14 else 6)
	local wide = w * 0.46
	local plate = Plate.ink(page, at(0, wide, 0, high), at(0, pad, 0, y), { alpha = 1, inset = 3, gem = 6, gems = false })
	local entry: TextBox = Make.new("TextBox", plate, {
		Size = at(1, -24, 1, 0), Position = at(0, 12, 0, 0), FontFace = Make.fonts.number, TextSize = Fit.px(size), TextColor3 = C.textOnInk, PlaceholderColor3 = C.textQuiet,
		PlaceholderText = "Type it here", Text = typed, ClearTextOnFocus = false, TextXAlignment = Enum.TextXAlignment.Left, Name = "Amount",
	})
	local function pay()
		local wish = read(have)
		if wish then
			ask(wish)
		end
	end
	local b = Button.gold(page, "Donate", at(0, w - wide - 8, 0, high), at(0, pad + wide + 8, 0, y), pay, { icon = "health", text = size })
	y += high + (if roomy then 12 else 6)
	local line = if roomy then 23 else 16
	local room = math.max(line * 2.3, 42) -- the amounts in it are buttons, big enough for a thumb
	local words = Make.text(page, "body", line, "", Page.quiet, { Size = at(0, w, 0, room), Position = at(0, pad, 0, y), TextWrapped = true, TextYAlignment = TOP, Name = "Line" })
	-- amounts that do work, one tap each
	local help = Make.box(page, at(0, w * 0.44, 0, room), at(0, pad + w * 0.56, 0, y), { Name = "Close" })

	local function update()
		local digits = string.sub(string.gsub(entry.Text, "%D", ""), 1, LETTERS)
		if digits ~= entry.Text then
			entry.Text = digits -- comes back here with the clean number
			return
		end
		typed = digits
		local wish, text, close = read(have)
		words.Text = text
		words.Size = at(0, if #close > 0 then w * 0.54 else w, 0, room)
		Button.enable(b, wish ~= nil)
		help:ClearAllChildren()
		for i, n in close do
			local each = (w * 0.44 - GAP) / 2
			Button.color(help, Fmt.whole(n), at(0, each, 0, room), at(1, -(#close - i + 1) * (each + GAP) + GAP, 0, 0), PINK.main, function()
				entry.Text = tostring(n)
			end, { text = line * 1.1 })
		end
	end
	entry:GetPropertyChangedSignal("Text"):Connect(update)
	entry.FocusLost:Connect(function(enter)
		update()
		if enter then
			pay()
		end
	end)
	update()
	return entry, y + room
end

-- without products there is nothing to pay with. Only the owner of the game learns why
local function shut(page: Frame, spread: any, view: any): number
	local pad, roomy = Page.pad, spread.roomy
	local w, title, line = spread.w - 2 * pad, if roomy then 46 else 28, if roomy then 24 else 17
	Page.title(page, "Not open yet", pad, pad, title, w)
	local words = if view.donate then "Only you see this button. Roblox has no donation items for this game yet. As soon as they are in Creator Hub, this page opens by itself."
		else "Donations open soon. Until then the best support is to play and to bring a friend."
	Make.text(page, "body", line, words, Page.quiet, { Size = at(0, w, 0, line * 5), Position = at(0, pad, 0, pad + title + 10), TextWrapped = true, TextYAlignment = TOP, Name = "Line" })
	return pad + title + 10 + line * 5
end

-- what you have given, your place among the donators and the way to their board. Returns a function that writes it again
local function given(page: Frame, spread: any, api: any, y: number): () -> ()
	local pad, roomy = Page.pad, spread.roomy
	local w, bottom = spread.w - 2 * pad, spread.h - pad
	Plate.rule(page, at(0, pad, 0, y), w)
	y += if roomy then 20 else 9
	local high, size = if roomy then 72 else 48, if roomy then 27 else 18
	local plate = Plate.ink(page, at(0, w, 0, high), at(0, pad, 0, y), { alpha = 1, inset = 3, gem = 6, line = PINK.main })
	local sum = Make.text(plate, "number", size, "", C.textOnInk, { Size = at(1, 0, 0, size), Position = at(0, 0, 0.5, -size * 0.98), TextXAlignment = CENTER, Name = "Given" })
	local place = Make.text(plate, "label", size * 0.84, "", C.goldPale, { Size = at(1, 0, 0, size), Position = at(0, 0, 0.5, 1), TextXAlignment = CENTER, Name = "Place" })
	y += high + 8
	Button.color(page, "Top donators", at(0, w, 0, if roomy then 64 else 44), at(0, pad, 0, y), PINK.main, function()
		api.open("boards", "donated")
	end, { icon = "crown", text = if roomy then 27 else 20, sound = "ui.page" })
	local small = if roomy then 20 else 14
	Make.text(page, "body", small, "A donation only supports the makers of this game. No power, no items, no luck.", Page.quiet, {
		Size = at(0, w, 0, small * 2.4), Position = at(0, pad, 0, bottom - small * 2.4), TextWrapped = true, TextXAlignment = CENTER, Name = "Nothing",
	})
	return function()
		local robux = Link.State.view.stats.donated or 0
		local mine = (Link.State.boards.mine or {}).donated
		sum.Text = if robux > 0 then `You have donated {Titles.score("donated", robux)}` else "You have not donated yet"
		place.Text = if robux > 0 and mine and mine.rank then `Number {Fmt.whole(mine.rank)} of the donators` else "Every donation counts"
	end
end

function Donate.build(spread: any, clean: any, api: any)
	local State = Link.State
	if not State or not State.view then
		return
	end
	local inside = Clean.new()
	clean:add(function()
		inside:clean()
	end)
	local heart: Frame, write: () -> ()
	local function draw()
		inside:clean()
		local have = State.view.donate or {}
		local entry: TextBox? = nil
		heart = left(inside:add(Make.box(spread.left, UDim2.fromScale(1, 1), nil, { Name = "Amounts" })), spread, have, function()
			if entry then
				entry:CaptureFocus()
			end
		end)
		local page = inside:add(Make.box(spread.right, UDim2.fromScale(1, 1), nil, { Name = "Own" }))
		local y: number
		if #have > 0 then
			entry, y = own(page, spread, have)
		else
			y = shut(page, spread, State.view)
		end
		write = given(page, spread, api, y + 4)
		write()
	end
	draw()
	clean:add(State.on("donate", draw))
	clean:add(State.on("boards", function()
		write()
	end))
	local before = State.view.stats.donated or 0
	clean:add(State.on("stats", function(view)
		write()
		local robux = view.stats.donated or 0
		if robux > before then -- it has arrived: thank you
			Link.sound("ui.take")
			Motion.beat(heart, 1.5)
			Burst.ring(heart, UDim2.fromScale(0.5, 0.5), PINK.light, 60, if spread.roomy then 420 else 230, 0.7, 6)
			Burst.sparks(heart, UDim2.fromScale(0.5, 0.5), PINK.light, { count = 22, reach = if spread.roomy then 210 else 120, size = 13, seconds = 0.9 })
		end
		before = robux
	end))
end

return Donate
