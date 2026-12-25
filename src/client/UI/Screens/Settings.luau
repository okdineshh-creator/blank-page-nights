--!strict
-- Settings and gift codes. Every change works at once.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Theme = require(Shared:WaitForChild("Theme"))
local Clean = require(Shared:WaitForChild("Util"):WaitForChild("Clean"))
local Parts = script.Parent.Parent.Parts
local Button = require(Parts.Button)
local Fit = require(Parts.Fit)
local Icon = require(Parts.Icon)
local Keys = require(Parts.Keys)
local Link = require(Parts.Link)
local Make = require(Parts.Make)
local Motion = require(Parts.Motion)
local Page = require(Parts.Page)
local Plate = require(Parts.Plate)

local C = Theme.Color
local at = Fit.at
local CENTER = Enum.TextXAlignment.Center
local MIDDLE = Vector2.new(0.5, 0.5)

local Settings = {}

type Choice = { value: string, word: string }
local ON_OFF: { Choice } = { { value = "on", word = "On" }, { value = "off", word = "Off" } }
local SWITCHES = {
	{ id = "bookAuto", word = "Book fights alone", line = "Off: you cast every spell", start = "on", list = ON_OFF },
	{ id = "beastAuto", word = "Beast fights alone", line = "Off: it waits for you", start = "on", list = ON_OFF },
	{ id = "race", word = "Speed run", line = "Off: every wall waits for you", start = "on", list = ON_OFF },
	{ id = "robe", word = "Robe and cape", line = "Shown over your own clothes", start = "on", list = ON_OFF },
	{ id = "guide", word = "Guide line", line = "The gold line to your next goal", start = "on", list = ON_OFF },
	{ id = "effects", word = "Effects", line = "Light runs better on old phones", start = "auto", list = { { value = "auto", word = "Auto" }, { value = "light", word = "Light" }, { value = "full", word = "Full" } } },
	{ id = "flashes", word = "Bright flashes", line = "Turn off if flashing light hurts", start = "on", list = ON_OFF },
	{ id = "shake", word = "Camera shake", line = "The screen jumps on big hits", start = "on", list = ON_OFF },
	{ id = "buzz", word = "Buzz", line = "Your phone or pad shakes along", start = "on", list = ON_OFF },
}
local ON_PHONE = 4 -- switches on one page of a phone
local NAMES = 0.22 -- how much of the width the names of the two volumes take
local VOLUMES = { { id = "music", word = "Music" }, { id = "sound", word = "Sounds" } }

local KEYS = {
	{ slot = "basic", word = "Attack" }, { slot = "skill1", word = "First spell" }, { slot = "skill2", word = "Second spell" }, { slot = "special", word = "Beast" },
	{ slot = "ultimate", word = "Ultimate" }, { slot = "dodge", word = "Dodge" }, { slot = "wall", word = "Break the wall" }, { slot = "book", word = "This book" },
}

local function put(name: string, value: string)
	Link.call(Link.Actions, "setting", name, value)
end

-- two or three words side by side, the chosen one on the colour of the chapter
local function choice(parent: Instance, list: { Choice }, current: string, x: number, y: number, w: number, h: number, size: number, color: Color3, fn: (string) -> ())
	local back = Plate.ink(parent, at(0, w, 0, h), at(0, x, 0, y), { alpha = 1, inset = 2.5, gem = 5, gems = false })
	local each = w / #list
	local start = 1
	for i, one in list do
		start = if one.value == current then i else start
	end
	local slide = Make.box(back, at(0, each - 8, 1, -8), at(0, (start - 1) * each + 4, 0, 4), { BackgroundColor3 = color, Name = "Slide" })
	Make.corner(slide, 2)
	local words: { TextLabel } = {}
	for i, one in list do
		local b = Button.bare(back, at(0, each, 1, 0), at(0, (i - 1) * each, 0, 0), function()
			Motion.to(slide, "quick", { Position = at(0, (i - 1) * each + 4, 0, 4) })
			for n, label in words do
				label.TextColor3 = if n == i then Make.over(color) else C.textQuiet
			end
			fn(one.value)
		end)
		b.ZIndex = 2
		words[i] = Make.text(b, "number", size, one.word, if i == start then Make.over(color) else C.textQuiet, { TextXAlignment = CENTER, ZIndex = 2 })
	end
end

-- five stones, from silent to loud
local function volume(page: Frame, roomy: boolean, item: any, y: number, h: number, w: number, color: Color3)
	local pad = Page.pad
	local size = if roomy then 26 else 19
	Make.text(page, "number", size, item.word, C.textOnPage, { Size = at(0, w * NAMES, 0, h), Position = at(0, pad, 0, y) })
	local now = tonumber(Link.setting(item.id, "75")) or 75
	local left = pad + w * NAMES
	local each = w * (1 - NAMES) / 5
	local gems: { Frame } = {}
	local mute: Frame
	local function paint()
		for i, gem in gems do
			gem.BackgroundColor3 = if now >= i * 25 then color else C.oldPage
		end
		Icon.tint(mute, if now == 0 then C.goldDeep else C.danger, if now == 0 then C.danger else C.goldDeep)
	end
	local function set(value: number)
		now = value
		paint()
		put(item.id, tostring(value))
	end
	local off = Button.bare(page, at(0, each, 0, h), at(0, left, 0, y), function()
		set(0)
	end)
	off.Name = `{item.word} off`
	mute = Icon.draw(off, "close", size * 0.72, C.goldDeep, C.parchment)
	mute.AnchorPoint, mute.Position = MIDDLE, UDim2.fromScale(0.5, 0.5)
	for i = 1, 4 do
		local b = Button.bare(page, at(0, each, 0, h), at(0, left + i * each, 0, y), function()
			set(i * 25)
		end)
		b.Name = `{item.word} {i * 25}`
		local stone = math.min(each, h) * (0.42 + 0.09 * i)
		Plate.gem(b, UDim2.fromScale(0.5, 0.5), stone, C.ink)
		gems[i] = Plate.gem(b, UDim2.fromScale(0.5, 0.5), stone * 0.78, color, { ZIndex = 2 })
	end
	paint()
end

-- which key does what, in two rows of four. Nothing on phones and in a low window
local function keys(page: Frame, y: number, w: number, h: number)
	local rowH = (h - 62) / 4
	if Keys.name("basic") == "" or rowH < 32 then
		return
	end
	Page.title(page, "Your keys", Page.pad, y, 44, w)
	local size = math.min(28, rowH * 0.66)
	for i, key in KEYS do
		local row = Make.box(page, at(0, w / 2, 0, rowH), at(0, Page.pad + (i - 1) // 4 * w / 2, 0, y + 62 + (i - 1) % 4 * rowH), { Name = key.word })
		Make.list(row, true, 10)
		Keys.sign(row, key.slot, size, nil, { LayoutOrder = 1 })
		Make.word(row, "label", size * 0.82, key.word, C.textOnPage, { LayoutOrder = 2 })
	end
end

local function left(page: Frame, spread: any)
	local pad, roomy = Page.pad, spread.roomy
	local w = spread.w - 2 * pad
	-- the sound first, below the corner Roblox uses on phones
	local y = pad + (if spread.clear > 0 then 26 else 0)
	local title = if roomy then 48 else 31
	Page.title(page, "Sound", pad, y, title, w)
	y += title + (if roomy then 12 else 4)
	local rowH = if roomy then 58 else 44
	for i, item in VOLUMES do
		volume(page, roomy, item, y + (i - 1) * rowH, rowH, w, spread.color)
	end
	y += 2 * rowH + (if roomy then 22 else 10)
	Plate.rule(page, at(0, pad, 0, y), w)

	-- a gift code
	y += if roomy then 20 else 9
	Page.title(page, "Gift code", pad, y, title, w)
	y += title + (if roomy then 14 else 7)
	local boxH, wide = if roomy then 62 else 46, w * 0.62
	local plate = Plate.ink(page, at(0, wide, 0, boxH), at(0, pad, 0, y), { alpha = 1, inset = 3, gem = 6, gems = false })
	local size = if roomy then 26 else 19
	local entry = Make.new("TextBox", plate, {
		Size = at(1, -24, 1, 0), Position = at(0, 12, 0, 0), FontFace = Make.fonts.number, TextSize = Fit.px(size), TextColor3 = C.textOnInk, PlaceholderColor3 = C.textQuiet,
		PlaceholderText = "Type it here", Text = "", ClearTextOnFocus = false, TextXAlignment = Enum.TextXAlignment.Left, Name = "Code",
	})
	local function use()
		local text = string.gsub(entry.Text, "%s", "")
		if text ~= "" then
			Link.call(Link.Actions, "redeem", text)
			entry.Text = ""
		end
	end
	entry.FocusLost:Connect(function(enter)
		if enter then
			use()
		end
	end)
	Button.gold(page, "Use", at(0, w - wide - 8, 0, boxH), at(0, pad + wide + 8, 0, y), use, { text = if roomy then 30 else 22 })
	y += boxH + 22
	keys(page, y, w, spread.h - pad - y)
end

-- all switches on a big screen. On a phone four at a time, with a way to turn at the bottom.
local function right(page: Frame, spread: any, top: number, part: number, turn: (number) -> ())
	local pad, roomy = Page.pad, spread.roomy
	local w, h = spread.w - 2 * pad, spread.h - 2 * pad
	local count, foot = if roomy then #SWITCHES else ON_PHONE, if roomy then 0 else 40
	local rowH = (h + pad - top - foot) / count
	local size = if roomy then math.min(26, rowH * 0.4) else 18
	for i = 1, count do
		local item = SWITCHES[(part - 1) * count + i]
		if not item then
			break
		end
		local y = top + (i - 1) * rowH
		if i > 1 then
			Make.box(page, at(0, w, 0, 1), at(0, pad, 0, y), { BackgroundColor3 = C.goldDeep, BackgroundTransparency = 0.65 })
		end
		local wide = w * (if #item.list > 2 then 0.5 else 0.36)
		Make.text(page, "number", size, item.word, C.textOnPage, { Size = at(0, w - wide - 6, 0, size), Position = at(0, pad, 0, y + rowH / 2 - size) })
		Make.text(page, "label", size * 0.88, item.line, Page.quiet, { Size = at(0, w - wide - 6, 0, size), Position = at(0, pad, 0, y + rowH / 2 + 1), TextTruncate = Enum.TextTruncate.AtEnd })
		local tall = math.min(rowH - 8, if roomy then 54 else 42)
		choice(page, item.list, Link.setting(item.id, item.start), pad + w - wide, y + (rowH - tall) / 2, wide, tall, size * 0.95, spread.color, function(value)
			put(item.id, value)
		end)
	end
	if roomy then
		return
	end
	local pages = math.ceil(#SWITCHES / count)
	local bar = Make.box(page, at(0, w, 0, foot), at(0, pad, 0, h + pad - foot + 4), { Name = "Turn" })
	for i = 1, pages do
		Plate.gem(bar, at(0.5, (i - (pages + 1) / 2) * 18, 0.5, 0), 11, if i == part then spread.color else C.oldPage)
	end
	for i, side in { "left", "right" } do
		local goal = part + (if i == 1 then -1 else 1)
		if goal >= 1 and goal <= pages then
			local b = Button.bare(bar, at(0, 70, 1, 0), if i == 1 then UDim2.new() else at(1, -70, 0, 0), function()
				turn(goal)
			end, nil, "ui.page")
			b.Name = side
			Plate.gem(b, at(if i == 1 then 0 else 1, if i == 1 then 18 else -18, 0.5, 0), 30, C.ink)
			local sign = Icon.draw(b, side, 14, C.gold, C.ink)
			sign.AnchorPoint, sign.Position, sign.ZIndex = MIDDLE, at(if i == 1 then 0 else 1, if i == 1 then 18 else -18, 0.5, 0), 3
		end
	end
end

function Settings.build(spread: any, clean: any, api: any)
	local top = Page.tabs(spread.right, Page.moreTabs, "settings", spread.w - 2 * Page.pad, spread.color, api.open)
	left(spread.left, spread)
	local inner = Clean.new()
	clean:add(function()
		inner:clean()
	end)
	local function turn(part: number)
		inner:clean()
		right(inner:add(Make.box(spread.right, UDim2.fromScale(1, 1), nil, { Name = "Switches" })), spread, top, part, turn)
	end
	turn(1)
end

return Settings
