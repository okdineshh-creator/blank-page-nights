--!strict
-- "You got stronger." A star with a ribbon for every new level, a whole blank page for a rebirth,
-- and the name of the chapter around the giant book when a rebirth opens one.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Content = require(Shared:WaitForChild("Content"))
local Theme = require(Shared:WaitForChild("Theme"))
local Rules = Shared:WaitForChild("Rules")
local Bond = require(Rules:WaitForChild("Bond"))
local Chapters = require(Rules:WaitForChild("Chapters"))
local Levels = require(Rules:WaitForChild("Levels"))
local Parts = script.Parent.Parent.Parts
local Burst = require(Parts.Burst)
local Button = require(Parts.Button)
local Chapter = require(Parts.Chapter)
local Fit = require(Parts.Fit)
local Icon = require(Parts.Icon)
local Keys = require(Parts.Keys)
local Link = require(Parts.Link)
local Make = require(Parts.Make)
local Motion = require(Parts.Motion)
local Page = require(Parts.Page)
local Plate = require(Parts.Plate)

local C = Theme.Color
local at, px = Fit.at, Fit.px
local MIDDLE = Vector2.new(0.5, 0.5)
local CENTER = UDim2.fromScale(0.5, 0.5)
local MID = Enum.TextXAlignment.Center

local Moment = {}

-- a twelve-pointed star with an ink heart and a number in it
local function star(parent: Instance, position: UDim2, size: number, color: Color3, number: string): (Frame, TextLabel)
	local box = Make.box(parent, at(0, size, 0, size), position, { AnchorPoint = MIDDLE, Name = "Star" })
	for i = 1, 3 do
		local square = Make.box(box, at(0, size * 0.76, 0, size * 0.76), CENTER, { AnchorPoint = MIDDLE, Rotation = i * 30, BackgroundColor3 = color, Name = "Point" })
		Make.smooth(square)
		Make.stroke(square, C.ink, 2.6)
		Motion.spin(square, 14, { Rotation = i * 30 + 360 })
	end
	local plate = Make.box(box, at(0, size * 0.68, 0, size * 0.68), CENTER, { AnchorPoint = MIDDLE, BackgroundColor3 = C.ink, ZIndex = 2 })
	Make.round(plate)
	local ring = Make.new("UIStroke", plate, { Color = C.pageWhite, Thickness = px(3) })
	ring.Name = "Ring"
	local label = Make.text(box, "number", size * (if #number > 2 then 0.32 else 0.42), number, C.white, { TextXAlignment = MID, ZIndex = 3 })
	return box, label
end

-- a ribbon that opens from its middle
local function ribbon(parent: Instance, position: UDim2, w: number, h: number, edge: Color3, words: string, size: number, color: Color3, icon: string?): Frame
	local blade = Plate.blade(parent, w, h, position, edge, { Name = "Ribbon" })
	local row = Make.box(blade, UDim2.fromScale(1, 1), nil, { ZIndex = 3, Name = "Row" })
	Make.list(row, true, 7, { HorizontalAlignment = Enum.HorizontalAlignment.Center })
	if icon then
		Icon.draw(row, icon, size, color, C.ink)
	end
	Make.word(row, "number", size, words, color)
	local full = blade.Size
	blade.Size = UDim2.new(0, 0, full.Y.Scale, full.Y.Offset)
	row.Visible = false
	Motion.over(blade, 0.24, { Size = full }, Enum.EasingStyle.Back, Enum.EasingDirection.Out, 0.12)
	task.delay(0.2, function()
		row.Visible = true
	end)
	return blade
end

-- ───────────── rebirth: the page goes white and is written anew ─────────────
local function reborn(view: any)
	local gui = Fit.layer("Reborn", Theme.Layer.reveal, true)
	local halves = {}
	for i = 0, 1 do
		local half = Make.box(gui, UDim2.new(0.5, 1, 1, 0), UDim2.fromScale(i * 0.5, 0), { BackgroundColor3 = C.pageWhite, Active = true, Name = "Half" .. i })
		half.Position = UDim2.fromScale(i * 1.5 - 0.5, 0)
		Motion.over(half, 0.28, { Position = UDim2.fromScale(i * 0.5, 0) }, Enum.EasingStyle.Quint)
		halves[i + 1] = half
	end
	Link.sound("ui.reborn")
	local closed = false
	local box = Make.box(gui, UDim2.fromScale(1, 1), nil, { ZIndex = 5, Name = "Page", Visible = false })
	local function close()
		if closed then
			return
		end
		closed = true
		box:Destroy()
		for i, half in halves do
			Motion.over(half, 0.5, { Position = UDim2.fromScale(if i == 1 then -0.6 else 1.1, 0) }, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
		end
		task.delay(0.55, gui.Destroy, gui)
	end
	task.delay(0.55, function()
		if closed then
			return
		end
		box.Visible = true
		local rays = Plate.rays(box, UDim2.fromScale(1.5, 1.5), UDim2.fromScale(-0.25, -0.38), C.gold, 0.3, 9)
		if rays then
			Motion.sway(rays, 6, { Rotation = 14 })
		end
		local clan = Content.clan[view.clan]
		local color = if clan then clan.cloak else C.gold
		local big = star(box, UDim2.fromScale(0.5, 0.3), 128, C.gold, tostring(view.rebirths))
		Motion.pop(big, 0.1, "reveal")
		Burst.sparks(box, UDim2.fromScale(0.5, 0.3), color, { count = 26, reach = 260, size = 18, seconds = 1.1 })
		Burst.ring(box, UDim2.fromScale(0.5, 0.3), C.gold, 100, 620, 0.9)
		local title = Make.text(box, "title", 74, "Reborn", C.ink, { Size = at(1, 0, 0, 74), Position = UDim2.fromScale(0.5, 0.53), AnchorPoint = MIDDLE, TextXAlignment = MID })
		Motion.pop(title, 2.2, "big")
		ribbon(box, at(0.5, 0, 0.655, 0), 260, 40, C.gold, view.rank, 25, C.goldPale, "crown")
		-- what this rebirth brings
		local perk: any = nil
		for i, p in Config.Rebirth.perks :: any do
			perk = if (p.at or i) == view.rebirths then p else perk
		end
		local words = if perk then `{perk.name}: {perk.text}` else `Damage and ink x{1 + view.rebirths * Config.Rebirth.damagePer}`
		Make.text(box, "body", 23, words, C.textOnPage, { Size = at(1, 0, 0, 26), Position = UDim2.fromScale(0.5, 0.755), AnchorPoint = MIDDLE, TextXAlignment = MID })
		local go = Button.gold(box, "Begin again", at(0, 190, 0, 50), at(0.5, -95, 0.87, -25), close, { text = 23 })
		Keys.walk(gui)
		Motion.pop(go, 0.4)
	end)
	task.delay(8, close)
end

-- ───────────── a rebirth that opens a Lost Chapter ─────────────
-- A giant book opens in the world in front of the player, so the middle of the screen stays free
local BOOK = 3.4 -- seconds the giant book takes
local function opened(api: any, view: any)
	local chapter = Chapters.get(Chapters.count(view))
	local look = Chapter.look(chapter.id)
	local magic = look.magic
	local gui = Fit.layer("Reborn", Theme.Layer.reveal, true)
	local flash = Make.box(gui, UDim2.fromScale(1, 1), nil, { BackgroundColor3 = C.pageWhite, Name = "Flash" })
	Motion.over(flash, 0.7, { BackgroundTransparency = 1 }, Enum.EasingStyle.Quad)
	Link.sound("ui.reborn")
	api.cover("reborn", true)
	local closed = false
	local function close()
		if closed then
			return
		end
		closed = true
		api.cover("reborn", false)
		for _, item in gui:GetChildren() do
			if item:IsA("GuiObject") then
				Motion.over(Make.new("UIScale", item), 0.2, { Scale = 0 }, Enum.EasingStyle.Back, Enum.EasingDirection.In)
			end
		end
		task.delay(0.25, gui.Destroy, gui)
	end
	-- above the book: that you are reborn, and which chapter this is
	ribbon(gui, UDim2.fromScale(0.5, 0.075), 330, 38, C.gold, `Rebirth {view.rebirths}, {view.rank}`, 22, C.goldPale, "rebirth")
	local name = Make.text(gui, "title", 66, chapter.name, C.white, { Size = at(1, 0, 0, 66), Position = UDim2.fromScale(0.5, 0.19), AnchorPoint = MIDDLE, TextXAlignment = MID, Name = "Chapter" })
	Make.outline(name, C.ink, 3)
	Motion.pop(name, 1.9, "big")
	-- below it, once the book has closed: what the chapter does, how much it gives, and on you go
	task.delay(BOOK, function()
		if closed then
			return
		end
		local w = math.min(560, Fit.w - 40)
		local plate = Plate.panel(gui, at(0, w, 0, 96), UDim2.fromScale(0.5, 0.66), magic.deep:Lerp(C.ink, 0.3), 3)
		plate.AnchorPoint, plate.Name = MIDDLE, "Gift"
		plate.ClipsDescendants = true
		Plate.rays(plate, UDim2.fromScale(2, 6), UDim2.fromScale(-0.86, -2.5), magic.main, 0.3, 9)
		Plate.gem(plate, at(0, 52, 0.5, 0), 74, C.ink)
		Plate.gem(plate, at(0, 52, 0.5, 0), 64, magic.main, { ZIndex = 2 })
		local sign = Icon.draw(plate, look.icon, 38, C.white, magic.main, magic.light)
		sign.AnchorPoint, sign.Position, sign.ZIndex = MIDDLE, at(0, 52, 0.5, 0), 3
		Motion.beat(sign, 1.4)
		local times = Make.text(plate, "number", 38, `All power x{chapter.times}`, C.goldPale, { Size = at(1, -110, 0, 40), Position = at(0, 104, 0, 12), ZIndex = 3 })
		Make.outline(times, C.ink, 2.4)
		local text = Make.text(plate, "label", 22, chapter.text, C.white, { Size = at(1, -110, 0, 26), Position = at(0, 104, 0, 54), ZIndex = 3 })
		Make.outline(text, C.ink, 1.6)
		Motion.pop(plate, 0.6, "big")
		Burst.sparks(gui, UDim2.fromScale(0.5, 0.66), magic.main, { count = 26, reach = 280, size = 16, seconds = 0.9 })
		Link.sound("ui.perfect")
		local go = Button.gold(gui, "Begin again", at(0, 200, 0, 52), at(0.5, -100, 0.87, -26), close, { text = 24 })
		Keys.walk(gui)
		Motion.pop(go, 0.4)
	end)
	task.delay(BOOK + 8, close)
end

-- ───────────── a new level ─────────────
function Moment.build(clean: any, api: any): ScreenGui
	local gui = clean:add(Fit.layer("Moment", Theme.Layer.menu - 2))
	local State, Run = Link.State, Link.Run
	if not State then
		return gui
	end
	local shown: Frame? = nil
	local fell = -10 -- when a captain fell. Its name stands in the middle for a moment

	local function leave(box: Frame)
		if shown == box then
			shown = nil
		end
		-- it shrinks into the button that opens the level, or else into the clan sign
		local wall = Link.spots.wall
		local target = if wall and wall.Parent then wall else Link.spots.you
		local to = if target and target.Parent then Burst.placeOf(gui, target) else UDim2.fromScale(0.5, 1)
		Motion.over(box, 0.3, { Position = to }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		Motion.over(Make.new("UIScale", box), 0.3, { Scale = 0.1 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In).Completed:Once(function()
			box:Destroy()
			if target and target.Parent then
				Motion.beat(target, 1.12)
			end
		end)
	end
	-- a star with a number or a sign, and two ribbons beside it. Flat, so it fits under the strip after a wave
	local function announce(name: string, magic: any, number: string, icon: string?, head: string, line: string, sound: string)
		if shown then
			shown:Destroy()
		end
		local box = Make.box(gui, at(0, 300, 0, 92), UDim2.fromScale(Fit.pick(0.4, 0.5, 0.5), Fit.pick(0.57, 0.42, 0.42)), { AnchorPoint = MIDDLE, Name = name })
		shown = box
		ribbon(box, at(0, 176, 0.5, -19), 210, 36, C.gold, head, 24, C.white)
		ribbon(box, at(0, 186, 0.5, 18), 230, 34, magic.main, line, 21, magic.light)
		local badge = star(box, at(0, 46, 0.5, 0), 92, magic.main, number)
		badge.ZIndex = 4
		if icon then
			local sign = Icon.draw(badge, icon, 40, C.white, C.ink, magic.light)
			sign.AnchorPoint, sign.Position, sign.ZIndex = MIDDLE, CENTER, 3
		end
		Motion.pop(badge, 0.1, "big")
		Burst.sparks(box, at(0, 46, 0.5, 0), magic.main, { count = 18, reach = 120, size = 13, seconds = 0.6, z = 0 })
		Burst.ring(box, at(0, 46, 0.5, 0), magic.main, 70, 230, 0.5)
		Link.sound(sound)
		task.delay(2, function()
			if box.Parent then
				leave(box)
			end
		end)
	end
	local function levelUp(view: any)
		announce("Level", Content.element[Levels.get(view.level).area.element], tostring(view.level), nil, "New level", Levels.name(view.level), "ui.level")
	end
	-- the beast at your side came one step closer
	local function closer(view: any, old: any)
		local id = view.beast
		local now, before = view.beasts[id], if old then old[id] else nil
		if now and before and now.star > before.star and gui.Enabled and not api.isOpen() then
			local beast = Content.beast[id]
			announce("Bond", Content.element[beast.element], "", Page.bondSigns[now.star], Bond.name(now.star) or "", `Your bond with {beast.name}`, "forge.star")
		end
	end

	if Run then
		clean:add(Run.on("captain", function()
			fell = os.clock()
		end))
	end
	clean:add(State.on("beasts", closer))
	clean:add(State.on("*", function(view: any, old: any)
		if old.rebirths ~= nil and view.rebirths > old.rebirths then
			if Chapters.count(view) > Chapters.count({ rebirths = old.rebirths }) then
				opened(api, view)
			else
				reborn(view)
			end
		elseif old.level ~= nil and view.level > old.level and gui.Enabled then
			task.delay(0.1, function()
				-- first the name of the captain, then the star
				task.wait(math.max(0, fell + 1.9 - os.clock()))
				if gui.Parent and gui.Enabled then
					levelUp(view)
				end
			end)
		end
	end))
	return gui
end

return Moment
