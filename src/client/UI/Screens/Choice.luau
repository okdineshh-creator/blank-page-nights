--!strict
-- A choice between a few big things, drawn as slanted manga strips across the whole screen.
-- One tap opens a strip and shows what it gives, the gold button takes it. Used for the first magic and the clan.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Theme = require(Shared:WaitForChild("Theme"))
local Parts = script.Parent.Parent.Parts
local Button = require(Parts.Button)
local Fit = require(Parts.Fit)
local Keys = require(Parts.Keys)
local Link = require(Parts.Link)
local Make = require(Parts.Make)
local Motion = require(Parts.Motion)
local Plate = require(Parts.Plate)

local C = Theme.Color
local at, px = Fit.at, Fit.px
local CENTER = Enum.TextXAlignment.Center
local MIDDLE = Vector2.new(0.5, 0.5)
local TURN = 6

local Choice = {}

export type Item = {
	id: string, name: string, line: string, take: string, preview: string?, -- take = words on the gold button
	color: Color3, ray: Color3, light: Color3,
	art: (box: Frame, size: number) -> (), -- draws the picture in the middle, size in units
	more: (box: Frame) -> (), -- what shows once the strip is open, 40 units high
}

-- wait = seconds before the strips arrive. Returns a function that takes the screen away
function Choice.open(title: string, items: { Item }, onTake: (string) -> (), wait: number?): () -> ()
	local back = Fit.layer("ChoiceBack", Theme.Layer.menu, true)
	local front = Fit.layer("Choice", Theme.Layer.menu + 1, true)
	local W, H, left, right = Fit.whole()
	local paper = Make.box(back, UDim2.fromScale(1, 1), nil, { BackgroundColor3 = C.pageWhite, BackgroundTransparency = 1, Active = true, Name = "Paper" })
	Motion.to(paper, "quick", { BackgroundTransparency = 0 })

	local roomy = H > 480
	local picture = if roomy then math.min(300, W / 5, H * 0.36) else 140
	local top = if roomy then math.max(92, H * 0.16) else 53 -- where the picture starts
	local low = H - (if H > 620 then 60 elseif roomy then 22 else 34) -- where the strip's words end
	local longest = 1
	for _, item in items do
		longest = math.max(longest, #item.name)
	end
	-- the names fit into their strips on every screen
	local size = if roomy then math.min(78, H * 0.11, W / #items * 3 / longest) else 39
	local strips: { any } = {}
	local open: number? = nil
	local taken = false

	local function room(i: number): (number, number)
		local total, before = 0, 0
		for k = 1, #items do
			local weight = if open == k then 1.75 else 1
			total += weight
			if k < i then
				before += weight
			end
		end
		local mine = if open == i then 1.75 else 1
		return before / total * W, (before + mine) / total * W
	end
	local function place(i: number, feeling: string?)
		local s = strips[i]
		local a, b = room(i)
		local outA, outB = if i == 1 then -60 else a, if i == #items then W + 60 else b
		local seenA, seenB = math.max(a, left + 4), math.min(b, W - right - 4)
		local strip = { Position = UDim2.new(0, px((outA + outB) / 2), 0.5, 0), Size = UDim2.new(0, px(outB - outA - 11), 1.3, 0) }
		local words = { Position = UDim2.new(0, px((seenA + seenB) / 2), 0, 0), Size = UDim2.new(0, px(seenB - seenA), 1, 0) }
		if feeling then
			Motion.to(s.strip, feeling, strip)
			Motion.to(s.words, feeling, words)
		else
			s.strip.Position, s.strip.Size = strip.Position, strip.Size
			s.words.Position, s.words.Size = words.Position, words.Size
		end
	end
	local heading: TextLabel?
	local function show(i: number)
		if taken then
			return
		end
		open = if open == i then nil else i
		if heading then
			heading.Text = if open then items[i].preview or title else title
		end
		Link.sound("ui.page")
		for k, s in strips do
			local mine, quiet = open == k, open ~= nil and open ~= k
			place(k, "big")
			Motion.to(s.scale, "normal", { Scale = if mine then 1.14 elseif quiet then 0.86 else 1 })
			Motion.to(s.wordScale, "normal", { Scale = if quiet then 0.77 else 1 })
			Motion.to(s.shade, "quick", { BackgroundTransparency = if quiet then 0.45 else 1 })
			s.line.Visible, s.more.Visible, s.take.Visible = not mine, mine, mine
			if mine then
				Motion.pop(s.take, 0.7)
			end
		end
	end

	for i, item in items do
		local strip = Make.box(back, UDim2.new(), nil, { AnchorPoint = MIDDLE, Rotation = TURN, BackgroundColor3 = item.color, Name = item.id })
		Make.smooth(strip)
		Make.stroke(strip, C.ink, 3)
		local up = 2 * px(H / 2 - top - picture / 2) -- the rays meet behind the picture
		Plate.rays(strip, UDim2.new(1, 0, 1, up), UDim2.fromOffset(0, -up), item.ray, 0.27, 7)
		for _, edge in { 0, 1 } do
			local x = if edge == 0 then 5 else -5
			Make.box(strip, at(0,1,1,0), at(edge,x,0,0), { BackgroundColor3 = item.light, BackgroundTransparency = 0.42 })
		end
		local foot = Make.box(strip, UDim2.fromScale(1, 0.5), UDim2.fromScale(0, 0.5), { BackgroundColor3 = C.ink })
		Make.fade(foot, 90, { 0, 0, 0.75, 0.82, 1, 0.9 })
		local shade = Make.box(strip, UDim2.fromScale(1, 1), nil, { BackgroundColor3 = C.ink, BackgroundTransparency = 1, ZIndex = 3 })

		local words = Make.box(front, UDim2.new(), nil, { AnchorPoint = Vector2.new(0.5, 0), Name = item.id })
		local art = Make.box(words, at(0, picture, 0, picture), at(0.5, 0, 0, top + picture / 2), { AnchorPoint = MIDDLE, Name = "Art" })
		local scale = Make.new("UIScale", art, { Scale = 1 })
		item.art(art, picture)
		-- A small printer's ornament below each illustration, repeated on the loading cover.
		local width = if roomy then 120 else 72
		local rule = Plate.rule(words, at(0.5,0,0,top + picture - (if roomy then 0 else 6)), width, item.light, 0.85)
		rule.AnchorPoint = MIDDLE
		for _, side in {-1,1} do
			Plate.gem(rule, at(0.5,side * 11,0.5,0),4,item.light)
		end
		if Motion.idle() then Motion.sway(art, 1.5 + i * 0.13, { Position = at(0.5, 0, 0, top + picture / 2 - 5) }) end

		local nameY = if roomy then top + picture + H * 0.04 - 4 else top + picture - 3
		local caption = Make.box(words, at(0, 400, 0, size + 38), at(0.5, 0, 0, nameY), { AnchorPoint = Vector2.new(0.5, 0), Name = "Title" })
		local wordScale = Make.new("UIScale", caption, { Scale = 1 })
		local name = Make.text(caption, "title", size, item.name, C.white, { Size = at(1, 0, 0, size), TextXAlignment = CENTER })
		Make.outline(name, C.ink, 2.6)
		local line = Make.text(caption, "label", if roomy then 29 else 18, item.line, item.light, { Size = at(1, 0, 0, if roomy then 34 else 24), Position = at(0, 0, 0, size + 2), TextXAlignment = CENTER })
		Make.outline(line, C.ink, 1.5)
		local more = Make.box(words, at(1, 0, 0, 40), at(0.5, 0, 0, nameY + size + (if roomy then 6 else 3)), { AnchorPoint = Vector2.new(0.5, 0), Visible = false, Name = "More" })
		if roomy then
			Make.new("UIScale", more, { Scale = 1.4, Name = "Pop" })
		end
		item.more(more)

		local tap = Button.bare(words, UDim2.fromScale(1, 1), nil, function()
			show(i)
		end, art)
		tap.Name, tap.ZIndex = item.name, 2
		local take: any
		take = Button.gold(words, item.take, at(0, if roomy then 260 else 190, 0, if roomy then 70 else 48), at(0.5, if roomy then -130 else -95, 0, low - (if roomy then 70 else 48)), function()
			if taken then
				return
			end
			taken = true
			for k, s in strips do
				if k ~= i then
					Motion.to(s.strip, "big", { Position = s.strip.Position + UDim2.fromScale(if k < i then -1 else 1, 0) })
					s.words.Visible = false
				end
			end
			take.Visible, more.Visible = false, false
			Motion.to(strip, "big", { Size = UDim2.new(2, 0, 1.4, 0), Position = UDim2.fromScale(0.5, 0.5) })
			Motion.to(words, "big", { Position = UDim2.fromScale(0.5, 0), Size = UDim2.fromScale(1, 1) })
			Motion.to(scale, "normal", { Scale = 1.3 })
			Link.sound("ui.take")
			onTake(item.id)
		end, { text = if roomy then 32 else 21, sound = "ui.take" })
		take.Visible, take.ZIndex = false, 3
		strips[i] = { strip = strip, words = words, scale = scale, wordScale = wordScale, shade = shade, line = line, more = more, take = take }
		place(i)

		-- the strips slam in from above and below in turn
		if not Motion.calm() then
			local home, side = strip.Position, if i % 2 == 0 then 1.3 else -1.3
			strip.Position = home + UDim2.fromScale(0, side)
			words.Visible = false
			Motion.over(strip, 0.34, { Position = home }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out, (wait or 0) + 0.07 * i)
			task.delay((wait or 0) + 0.07 * i + 0.16, function()
				if words.Parent then
					words.Visible = true
					Motion.pop(name, 1.3)
				end
			end)
		end
	end

	local head = Plate.blade(front, if roomy then 330 else 214, if roomy then 58 else 38, at(0.5, 0, 0, if roomy then 58 else 26), C.gold, { ZIndex = 5 })
	heading = Make.text(head, "title", if roomy then 42 else 29, title, C.parchment, { TextXAlignment = CENTER, ZIndex = 3 })
	Motion.pop(head, 0.6, "normal")
	Link.sound("ui.slash")
	Keys.walk(front)

	return function()
		back:Destroy()
		front:Destroy()
	end
end

return Choice
