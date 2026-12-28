--!strict
-- The best players. Left page: the top three, when the next list comes, and the choice between power, donators and time
-- played. Right page: everybody after them with face, name and achievement, and always your own place.
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Content = require(Shared:WaitForChild("Content"))
local Theme = require(Shared:WaitForChild("Theme"))
local Titles = require(Shared:WaitForChild("Rules"):WaitForChild("Titles"))
local Turns = require(Shared:WaitForChild("Rules"):WaitForChild("Turns"))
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

local C = Theme.Color
local at = Fit.at
local CENTER = Enum.TextXAlignment.Center
local RIGHT = Enum.TextXAlignment.Right
local MIDDLE = Vector2.new(0.5, 0.5)
local CUT = Enum.TextTruncate.AtEnd

local Boards = {}

type Row = { rank: number, id: number, name: string, value: number, feat: number } -- feat = title and deed, see Rules/Titles
local KINDS = {
	{ id = "power", word = "Power", icon = "power", title = "Strongest", none = "The first names come soon", color = Content.element.fire.main },
	{ id = "donated", word = "Donators", icon = "health", title = "Top donators", none = "Nobody has donated yet", color = Content.element.storm.main },
	{ id = "time", word = "Time", icon = "hourglass", title = "Most time played", none = "The first names come soon", color = Content.element.water.main },
}
local kind = KINDS[1] -- stays chosen until you leave the game

local function photo(parent: Instance, id: number, size: number, position: UDim2, color: Color3): Frame
	local frame = Make.box(parent, at(0, size, 0, size), position, { AnchorPoint = MIDDLE, BackgroundColor3 = color, Name = "Photo" })
	Make.corner(frame, 3)
	Make.stroke(frame, C.ink, math.max(1.6, size * 0.035))
	local face = Make.new("ImageLabel", frame, { Size = UDim2.fromScale(1, 1), Image = `rbxthumb://type=AvatarHeadShot&id={id}&w=150&h=150` })
	Make.corner(face, 3)
	return frame
end

-- ───────────── left page: the top three ─────────────
local PLACES = {
	{ x = 0.5, tall = 0.5, size = 0.34, color = C.gold }, { x = 0.18, tall = 0.42, size = 0.29, color = C.parchment }, { x = 0.82, tall = 0.38, size = 0.27, color = C.goldDeep },
}
local function best(page: Frame, spread: any, rows: { Row }, pick: (any) -> ())
	local pad, roomy = Page.pad, spread.roomy
	local w, h = spread.w - 2 * pad, spread.h - 2 * pad
	local buttonH = if roomy then 74 else 52
	local tall = h - buttonH - (if roomy then 14 else 8)
	local panel = Plate.panel(page, at(0, w, 0, tall), at(0, pad, 0, pad), C.night)
	panel.ClipsDescendants = true
	Motion.turn(Plate.rays(panel, UDim2.fromScale(1.5, 1.5), UDim2.fromScale(-0.25, -0.3), kind.color, 0.42, 9), 70)
	Burst.motes(panel, C.goldPale, 7)
	local letters, aside = if roomy then 50 else 31, if roomy then 0 else 20 -- on phones Roblox's chat button covers the corner
	Page.loud(panel, "title", letters, kind.title, C.white, { Size = at(1, 0, 0, letters), Position = at(0, aside, 0, if roomy then 14 else 6), TextXAlignment = CENTER, ZIndex = 4 })
	-- when the next list comes. On phones the first one's face fills the middle, so it stands in the corner there
	local small = if roomy then 22 else 15
	local turn = Page.loud(panel, "label", small, Turns.words(Workspace:GetServerTimeNow()), C.goldPale, {
		Size = at(1, if roomy then 0 else -9, 0, small), Position = at(0, 0, 0, letters + (if roomy then 18 else 12)), TextXAlignment = if roomy then CENTER else RIGHT, ZIndex = 4, Name = "Turn",
	})
	local waited = 0
	Motion.each(turn, function(dt)
		waited += dt
		if waited >= 1 then
			waited -= 1
			turn.Text = Turns.words(Workspace:GetServerTimeNow())
		end
	end)
	for place = 3, 1, -1 do
		local spot = PLACES[place]
		local row = rows[place]
		local width = w * 0.31
		local column = Make.box(panel, at(0, width, 0, 0), at(spot.x, 0, 1, 0), { AnchorPoint = Vector2.new(0.5, 1), BackgroundColor3 = spot.color, ZIndex = 2, Name = `Place {place}` })
		Make.stroke(column, C.ink, 2)
		Motion.over(column, 0.5, { Size = at(0, width, spot.tall, 0) }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out, 0.06 * (3 - place))
		local light = Make.box(column, UDim2.fromScale(1, 1), nil, { BackgroundColor3 = C.ink })
		Make.fade(light, 90, { 0, 0, 0.3, 0.1, 1, 0.8 })
		local number = if roomy then 54 else 34
		Page.loud(column, "title", number, tostring(place), C.white, { Size = at(1, 0, 0, number), Position = at(0, 0, 0, if roomy then 8 else 3), TextXAlignment = CENTER })
		if row then
			local size = w * spot.size * 0.78
			local face = photo(panel, row.id, size, at(spot.x, 0, 1 - spot.tall, -size / 2 - 3), spot.color)
			face.ZIndex = 3
			Motion.pop(face, 0.7)
			local text = if roomy then 23 else 16
			local y = -text * 3.1 - 5
			local function word(font: string, size: number, words: string, color: Color3)
				Page.loud(column, font, size, words, color, { Size = at(1, -4, 0, size + 2), Position = at(0, 2, 1, y), TextXAlignment = CENTER, TextTruncate = CUT })
				y += size + 1
			end
			word("label", text, row.name, C.white)
			word("label", text * 0.72, (Titles.read(row.feat)), C.parchment)
			word("number", text * 1.1, Titles.score(kind.id, row.value), C.goldPale)
		end
	end
	if #rows == 0 then
		Page.loud(panel, "label", if roomy then 24 else 17, kind.none, C.parchment, { Size = at(1, 0, 0, 24), Position = at(0, 0, 0.32, 0), TextXAlignment = CENTER, ZIndex = 4 })
	end

	-- which board
	local gap = 6
	local cw = (w - 2 * gap) / 3
	for i, choice in KINDS do
		local on = choice == kind
		Button.color(page, choice.word, at(0, cw, 0, buttonH), at(0, pad + (i - 1) * (cw + gap), 0, h + pad - buttonH), if on then choice.color else choice.color:Lerp(C.ink, 0.5), function()
			if not on then
				pick(choice)
			end
		end, { text = if roomy then 25 else 19, icon = choice.icon, sound = "ui.page" })
	end
end

-- ───────────── right page: the others and you ─────────────
local function line(page: Frame, roomy: boolean, row: Row, x: number, y: number, w: number, h: number, me: boolean)
	local size = if roomy then 24 else 16
	local box = Make.box(page, at(0, w, 0, h), at(0, x, 0, y), { Name = row.name })
	if me then
		Plate.ink(box, UDim2.fromScale(1, 1), nil, { alpha = 1, inset = 2, gem = 5 })
	else
		Make.box(box, at(1, 0, 0, 1), at(0, 0, 1, 0), { BackgroundColor3 = C.goldDeep, BackgroundTransparency = 0.7 })
	end
	local dark = if me then C.textOnInk else C.textOnPage
	Make.text(box, "number", size, tostring(row.rank), if me then C.gold else Page.quiet, { Size = at(0, h, 1, 0), Position = at(0, 2, 0, 0), TextXAlignment = CENTER })
	photo(box, row.id, h * 0.84, at(0, h * 1.5, 0.5, 0), C.oldPage)
	local left, room = h * 2.06, w * 0.27
	local title, deed = Titles.read(row.feat)
	Make.text(box, "label", size, row.name, dark, { Size = at(1, -left - room, 0, size), Position = at(0, left, 0.5, -size * 1.02), TextTruncate = CUT })
	Make.text(box, "body", size * 0.72, `{title}, {string.lower(string.sub(deed, 1, 1))}{string.sub(deed, 2)}`, if me then C.goldPale else Page.quiet, {
		Size = at(1, -left - room, 0, size * 0.76), Position = at(0, left, 0.5, size * 0.1), TextTruncate = CUT,
	})
	Make.text(box, "number", size, Titles.score(kind.id, row.value), dark, { Size = at(0, room, 1, 0), Position = at(1, -room - 7, 0, 0), TextXAlignment = RIGHT })
end

local function others(page: Frame, spread: any, api: any, rows: { Row }, top: number, from: number, turn: (number) -> ())
	local pad, roomy = Page.pad, spread.roomy
	local w, h = spread.w - 2 * pad, spread.h - 2 * pad
	local footH = if roomy then 58 else 44
	local rowH = if roomy then 58 else 36
	local give = kind.id == "donated" and Link.State.view.donate ~= nil
	local giveH = if not give then 0 elseif roomy then 68 else 50 -- the way to donate, above your own place
	local count = math.floor((h + pad - top - footH - giveH - 8) / rowH)
	local id = Players.LocalPlayer.UserId
	for i = 0, count - 1 do
		local row = rows[from + i]
		if row then
			line(page, roomy, row, pad, top + i * rowH, w, rowH, row.id == id)
		end
	end
	if #rows <= 3 then
		Make.text(page, "body", if roomy then 23 else 17, if give then "There is still room on this list. Every donation counts." else "There is still room on this list. Play, win and your name comes here.", Page.quiet, { Size = at(0, w, 0, 60), Position = at(0, pad, 0, top + 6), TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top })
	end

	-- your own place, between the two ways to turn: in the list, or what the server counted further down
	local own = (Link.State.boards.mine or {})[kind.id]
	local place: string? = nil
	if own then
		place = if own.rank then Fmt.number(own.rank) elseif own.beyond then `{Fmt.number(own.beyond)}+` else nil
	end
	for _, row in rows do
		if row.id == id then
			place = tostring(row.rank)
		end
	end
	local y = h + pad - footH
	if give then
		Button.gold(page, "Donate", at(0, w, 0, giveH - 8), at(0, pad, 0, y - giveH), function()
			api.open("donate")
		end, { icon = "health", text = if roomy then 27 else 21, sound = "ui.page" })
	end
	local plate = Plate.ink(page, at(0, w, 0, footH), at(0, pad, 0, y), { alpha = 1, inset = 3, gem = 6 })
	local size = if roomy then 24 else 17
	Make.text(plate, "number", size, if place then `You are number {place}` else "Not on the list yet", C.textOnInk, { Size = at(1, 0, 0, size), Position = at(0, 0, 0.5, -size * 0.98), TextXAlignment = CENTER })
	Make.text(plate, "label", size * 0.84, Titles.score(kind.id, if own then own.value else 0), C.goldPale, { Size = at(1, 0, 0, size), Position = at(0, 0, 0.5, 0), TextXAlignment = CENTER })
	for _, side in { "left", "right" } do
		local way = if side == "left" then -1 else 1
		local goal = from + way * count
		if goal >= 4 and goal <= #rows or (way < 0 and from > 4) then
			local b = Button.bare(plate, at(0, footH * 1.5, 1, 0), if way < 0 then UDim2.new() else at(1, -footH * 1.5, 0, 0), function()
				turn(math.max(4, goal))
			end, nil, "ui.page")
			b.Name = side
			local sign = Icon.draw(b, side, footH * 0.42, C.gold, C.ink)
			sign.AnchorPoint, sign.Position = MIDDLE, UDim2.fromScale(0.5, 0.5)
		end
	end
end

-- want = the board to begin with, or the one that was open last
function Boards.build(spread: any, clean: any, api: any, want: any)
	local State = Link.State
	if not State or not State.view then
		return
	end
	for _, choice in KINDS do
		if choice.id == want then
			kind = choice
		end
	end
	local left, right = Clean.new(), Clean.new()
	clean:add(function()
		left:clean()
		right:clean()
	end)
	local top = Page.tabs(spread.right, Page.moreTabs, "boards", spread.w - 2 * Page.pad, spread.color, api.open)
	local from, shown = 4, nil :: any
	local function rest()
		right:clean()
		others(right:add(Make.box(spread.right, UDim2.fromScale(1, 1), nil, { Name = "Others" })), spread, api, State.boards[kind.id] or {}, top, from, function(goal)
			from = goal
			rest()
		end)
	end
	local function draw()
		left:clean()
		shown = State.boards[kind.id]
		best(left:add(Make.box(spread.left, UDim2.fromScale(1, 1), nil, { Name = "Best" })), spread, shown or {}, function(choice)
			kind, from = choice, 4
			draw()
		end)
		rest()
	end
	draw()
	clean:add(State.on("boards", function()
		-- between two lists only your own score changes
		if State.boards[kind.id] == shown then
			rest()
		else
			draw()
		end
	end))
end

return Boards
