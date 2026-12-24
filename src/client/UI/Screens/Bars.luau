--!strict
-- Things that float over enemies: small health bars, one growing damage number each, and a sound word on big hits.
-- All pieces are made once and used again. Nothing is created during a fight.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Content = require(Shared:WaitForChild("Content"))
local Theme = require(Shared:WaitForChild("Theme"))
local Fmt = require(Shared:WaitForChild("Util"):WaitForChild("Fmt"))
local Parts = script.Parent.Parent.Parts
local Bar = require(Parts.Bar)
local Fit = require(Parts.Fit)
local Link = require(Parts.Link)
local Make = require(Parts.Make)
local Motion = require(Parts.Motion)

local C = Theme.Color
local px = Fit.px
local MIDDLE = Vector2.new(0.5, 0.5)
local FAR = 130 -- studs. Farther enemies show no bar
local HOLD = 0.9 -- seconds a number waits for the next hit

local Bars = {}

type Slot = {
	box: Frame, bar: Bar.Bar, number: TextLabel, grow: UIScale, id: number?, total: number, at: number, seen: boolean,
	place: Vector3?, height: number, leaving: number?,
}

local function heightOf(foe: any): number
	if foe.kind == "boss" then
		local boss = Content.boss[foe.content]
		return if boss and boss.kind == "captain" then 16 else 12
	elseif foe.kind == "beast" then
		return 9
	end
	local knight = Content.knight[foe.content]
	return if knight and knight.role == "heavy" then 8 else 6.6
end

function Bars.build(clean: any, _: any): ScreenGui
	local gui = clean:add(Fit.layer("Bars", Theme.Layer.hud - 1, true))
	local Run = Link.Run
	if not Run then
		return gui
	end
	local slots: { Slot } = {}
	local ofId: { [number]: Slot } = {}
	for i = 1, Config.Fight.maxEnemies + 3 do
		local box = Make.box(gui, UDim2.fromOffset(px(64), px(40)), nil, { AnchorPoint = Vector2.new(0.5, 1), Visible = false, Name = "Foe" })
		local bar = Bar.new(box, 60, 9, UDim2.new(0.5, 0, 1, 0), { ghost = true, border = 1.6 })
		bar.frame.AnchorPoint = Vector2.new(0.5, 1)
		local number = Make.text(box, "number", 30, "", C.white, { Size = UDim2.new(1, px(160), 0, px(32)), Position = UDim2.new(0.5, 0, 1, -px(28)), AnchorPoint = MIDDLE, TextXAlignment = Enum.TextXAlignment.Center, Visible = false })
		Make.outline(number, C.ink, 2.4)
		local grow = Make.new("UIScale", number, { Name = "Pop" })
		slots[i] = { box = box, bar = bar, number = number, grow = grow, id = nil, total = 0, at = -10, seen = false, place = nil, height = 6, leaving = nil }
	end
	local words = {}
	for i = 1, 3 do
		local word = Make.text(gui, "title", 44, "", C.white, { Size = UDim2.fromOffset(px(220), px(50)), AnchorPoint = MIDDLE, TextXAlignment = Enum.TextXAlignment.Center, Visible = false, Name = "Word" })
		Make.outline(word, C.ink, 3)
		words[i] = word
	end
	local nextWord, lastWord = 1, 0

	local function slotFor(id: number, foe: any): Slot?
		local s = ofId[id]
		if s or not foe then
			return s
		end
		for _, free in slots do
			if not free.id then
				free.id, free.total, free.at, free.seen, free.leaving = id, 0, -10, false, nil
				free.height = heightOf(foe)
				free.bar.frame.Visible = false
				free.number.Visible = false
				free.number.TextTransparency = 0
				free.bar:set(1, true)
				local content = Content.knight[foe.content] or Content.beast[foe.content] :: any
				local area = Content.area[Run.area]
				local element = Content.element[(content and content.element) or (area and area.element) or "sound"]
				free.bar:paint(element.main, element.light)
				ofId[id] = free
				return free
			end
		end
		return nil
	end
	local function free(s: Slot)
		if s.id then
			ofId[s.id] = nil
		end
		s.id, s.place, s.leaving = nil, nil, nil
		s.box.Visible = false
	end
	local function shout(place: Vector2, element: any)
		local now = os.clock()
		if now - lastWord < 0.7 or Motion.calm() then
			return
		end
		lastWord = now
		local word = words[nextWord]
		nextWord = nextWord % #words + 1
		local side = if nextWord % 2 == 0 then 1 else -1
		word.Text, word.TextColor3, word.TextTransparency, word.Visible = element.word, element.light, 0, true
		word.Rotation = side * 9
		word.Position = UDim2.fromOffset(place.X + side * px(58), place.Y - px(8))
		Motion.pop(word, 1.7, "quick")
		Motion.over(word, 0.3, { TextTransparency = 1, Position = UDim2.fromOffset(place.X + side * px(66), place.Y - px(26)) }, Enum.EasingStyle.Quad, Enum.EasingDirection.In, 0.35)
		local line = word:FindFirstChildOfClass("UIStroke")
		if line then
			line.Transparency = 0
			Motion.over(line, 0.3, { Transparency = 1 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In, 0.35)
		end
	end
	local function project(place: Vector3): (Vector2, number)
		local camera = workspace.CurrentCamera
		if not camera then
			return Vector2.zero, -1
		end
		local p = camera:WorldToViewportPoint(place)
		return Vector2.new(p.X, p.Y), p.Z
	end

	local function hit(e: any)
		local foe = e.foe or Run.enemies[e.id]
		local s = slotFor(e.id, foe)
		if not s or not foe then
			return
		end
		s.total += e.n or 0
		s.at = os.clock()
		s.number.Text = Fmt.number(s.total)
		s.number.TextColor3 = if e.big then C.goldPale else C.white
		s.number.Visible = true
		s.grow.Scale = if e.big then 1.7 else 1.3
		Motion.to(s.grow, "normal", { Scale = math.min(1.35, 0.8 + 0.12 * math.log10(1 + s.total)) })
		if not foe.boss then
			s.bar.frame.Visible = true
			s.bar:set((e.hp or foe.hp) / math.max(1, foe.max))
			s.seen = true
		end
		if e.big and e.attack and s.place then
			local element = string.match(e.attack, "^%a+")
			local beast = Content.beast[element or ""]
			local magic = Content.element[if beast then beast.element else element or ""]
			if magic then
				local where = project(s.place)
				shout(where, magic)
			end
		end
	end
	local function on(event: string, fn: (any) -> ())
		clean:add(Run.on(event, fn))
	end
	on("hit", hit)
	on("die", function(e)
		local s = ofId[e.id]
		if s then
			s.bar.frame.Visible = false
			s.leaving = os.clock()
		end
	end)
	for _, event in { "leave", "round", "down" } do
		on(event, function()
			for _, s in slots do
				if not s.leaving then
					free(s)
				end
			end
		end)
	end

	clean:add(Motion.each(gui, function()
		if not gui.Enabled then
			return
		end
		local now = os.clock()
		for _, s in slots do
			if s.id then
				local foe = Run.enemies[s.id]
				if foe and not s.leaving then
					s.place = foe.pos
				end
				local place = s.place
				if not place then
					continue
				end
				local at, depth = project(place + Vector3.new(0, s.height, 0))
				local near = depth > 1 and depth < FAR
				s.box.Visible = near
				if near then
					local size = math.clamp(46 / depth, 0.62, 1.2)
					s.box.Position = UDim2.fromOffset(math.round(at.X), math.round(at.Y))
					local quiet = now - s.at
					if s.leaving then
						-- the number flies off
						local t = (now - s.leaving) / 0.5
						s.number.Position = UDim2.new(0.5, 0, 1, -px(28 + 46 * t))
						s.number.TextTransparency = math.clamp(t * 1.6 - 0.6, 0, 1)
						if t >= 1 then
							s.number.Position = UDim2.new(0.5, 0, 1, -px(28))
							free(s)
						end
					elseif quiet > HOLD then
						s.number.Visible = false
						s.total = 0
						if not foe then
							free(s)
						end
					end
					local scale = s.bar.frame:FindFirstChildOfClass("UIScale") or Make.new("UIScale", s.bar.frame)
					if math.abs(scale.Scale - size) > 0.03 then
						scale.Scale = size
					end
				elseif s.leaving then
					free(s)
				end
			end
		end
	end))
	return gui
end

return Bars
