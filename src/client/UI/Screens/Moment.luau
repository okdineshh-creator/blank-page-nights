--!strict
-- "You got stronger." A star with a ribbon for every new level, and the words over the scene of a rebirth: blank pages close
-- around the player in the world, and every fifth time a giant book opens at a new chapter (Controllers/Reborn).
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Content = require(Shared:WaitForChild("Content"))
local Theme = require(Shared:WaitForChild("Theme"))
local Fmt = require(Shared:WaitForChild("Util"):WaitForChild("Fmt"))
local Rules = Shared:WaitForChild("Rules")
local Bond = require(Rules:WaitForChild("Bond"))
local Chapters = require(Rules:WaitForChild("Chapters"))
local Gifts = require(Rules:WaitForChild("Gifts"))
local Levels = require(Rules:WaitForChild("Levels"))
local Parts = script.Parent.Parent.Parts
local Burst = require(Parts.Burst)
local Button = require(Parts.Button)
local Fit = require(Parts.Fit)
local Icon = require(Parts.Icon)
local Keys = require(Parts.Keys)
local Link = require(Parts.Link)
local Make = require(Parts.Make)
local Motion = require(Parts.Motion)
local Page = require(Parts.Page)
local Plate = require(Parts.Plate)
local Tier = require(Parts.Tier)
local Column = require(script.Parent.Column)
local Toast = require(script.Parent.Toast)

local C = Theme.Color
local at, px = Fit.at, Fit.px
local MIDDLE = Vector2.new(0.5, 0.5)
local CENTER = UDim2.fromScale(0.5, 0.5)
local MID = Enum.TextXAlignment.Center
local ARRIVES, STAYS = 1.6, 2.8 -- seconds from the fall of a boss until a beast stands there, and until it is in the grimoire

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
		if row.Parent and blade.Parent then -- the next card may already have taken its place
			row.Visible = true
		end
	end)
	return blade
end

-- ───────────── a rebirth ─────────────
local SCENE = Chapters.reborn

type Words = { gui: ScreenGui, open: boolean, close: () -> () }
local function overWorld(api: any): Words
	local gui = Fit.layer("Reborn", Theme.Layer.reveal, true)
	api.cover("reborn", true)
	local words: Words
	words = {
		gui = gui, open = true,
		close = function()
			if not words.open then
				return
			end
			words.open = false
			api.cover("reborn", false)
			for _, item in gui:GetChildren() do
				if item:IsA("GuiObject") then
					Motion.over(Make.new("UIScale", item), 0.2, { Scale = 0 }, Enum.EasingStyle.Back, Enum.EasingDirection.In)
				end
			end
			task.delay(0.25, gui.Destroy, gui)
		end,
	}
	return words
end

-- the old power runs out with the ink, and starts again from almost nothing. Whoever owns Keep Your Power sees it stay
local function runOut(gui: ScreenGui, from: number, to: number): Frame
	local box = Make.box(gui, at(0, 300, 0, 60), UDim2.fromScale(0.5, 0.8), { AnchorPoint = MIDDLE, Name = "Power" })
	local sign = Icon.draw(box, "power", 46, C.gold, C.ink)
	sign.AnchorPoint, sign.Position = Vector2.new(1, 0.5), at(0.5, -56, 0.5, 0)
	local label = Make.text(box, "number", 52, Fmt.number(from), C.goldPale, { Size = at(0, 220, 1, 0), Position = at(0.5, -44, 0, 0) })
	Make.outline(label, C.ink, 3)
	local low, high = math.log(math.max(1, to)), math.log(math.max(1, from))
	local late = if to < from then C.danger else C.gold
	Motion.each(box, function(_, t)
		local x = math.clamp((t - 0.3) / (SCENE.burst - 0.5), 0, 1)
		label.Text = Fmt.number(math.floor(math.exp(high + (low - high) * x * x) + 0.5))
		label.TextColor3 = C.goldPale:Lerp(late, math.min(1, x * 3) * (1 - x * 0.4))
	end)
	return box
end

-- on the left, beside the player: who you are now, what it gives, and how far the next chapter is
local function gains(gui: ScreenGui, view: any, chapter: any): Frame
	local shade = Make.box(gui, UDim2.fromScale(0.6, 1), nil, { BackgroundColor3 = C.ink, BackgroundTransparency = 1, Name = "Shade" })
	Make.fade(shade, 0, { 0, 0.9, 0.5, 0.7, 1, 0 })
	Motion.over(shade, 0.4, { BackgroundTransparency = 0 })
	local k = math.min(1, Fit.h / 460) -- smaller on a phone, so that everything stays between the two bands
	local list = Make.box(gui, at(0, 460, 0, 330 * k), at(0.075, 0, 0.5, 0), { AnchorPoint = Vector2.new(0, 0.5), Name = "Gains" })
	local function line(y: number, wait: number, kind: string, size: number, text: string, color: Color3)
		size *= k
		local label = Make.text(list, kind, size, text, color, { Size = at(1, 0, 0, size + 4), Position = at(0, 0, 0, y * k) })
		Make.outline(label, C.ink, math.max(1.6, size * 0.05))
		Motion.arrive(label, wait)
	end
	local perk: any = nil
	for i, p in Config.Rebirth.perks :: any do
		perk = if (p.at or i) == view.rebirths then p else perk
	end
	local coming = Chapters.next(view)
	local head, big, small = "Reborn", `Damage and ink x{1 + view.rebirths * Config.Rebirth.damagePer}`, if perk then perk.text else `{coming.name} at rebirth {coming.at}`
	if chapter then
		head, big, small = chapter.name, `All power x{chapter.times}`, chapter.text
	end
	local size = if #head > 8 then 88 else 118
	line(92 - size, 0, "title", size, head, C.white)
	line(98, 0.35, "number", 30, `Rebirth {view.rebirths}, {view.rank}`, C.gold)
	Motion.arrive(Plate.rule(list, at(0, 2, 0, 142 * k), 300 * k, C.gold), 0.5)
	line(152, 0.7, "number", 44, big, C.goldPale)
	line(204, 0.9, "label", 25, small, C.white)
	task.delay(0.7, Link.sound, "ui.perfect")
	return list
end

local function reborn(api: any, view: any, old: any)
	local words, began = overWorld(api), os.clock()
	local function till(seconds: number): boolean -- whoever skips the scene does not wait for the words
		while os.clock() - began < seconds and (os.clock() - began < 0.6 or Toast.filming()) do
			task.wait()
		end
		return words.open
	end
	local chapter = if Chapters.step(view.rebirths) == Chapters.every then Chapters.get(Chapters.count(view)) else nil
	local power = runOut(words.gui, old.power or view.power, view.power)
	till(SCENE.burst)
	power:Destroy()
	if till(if chapter then SCENE.write - 0.3 else 0) then
		local list = gains(words.gui, view, chapter)
		if till(Chapters.scene(view.rebirths)) then
			local go = Button.gold(list, "Begin again", at(0, 210, 0, 54), at(0, 0, 0.78, 0), words.close, { text = 24 })
			Keys.walk(words.gui)
			Motion.pop(go, 0.4)
		end
	end
	task.delay(7, words.close)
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
	local busy = 0 -- until when a new level waits, because a beast comes first

	local function leave(box: Frame)
		if shown == box then
			shown = nil
		end
		Column.leave(box)
		-- it shrinks into the clan sign
		local target = Link.spots.you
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
	local function announce(name: string, magic: any, number: string, icon: string?, head: string, line: string, sound: string, stay: number?): Frame
		if shown then
			shown:Destroy()
		end
		-- on a phone it ends before the round buttons begin
		local x = if Fit.kind == "phone" then math.min(Fit.w * 0.4, Fit.w - 434) else Fit.w / 2
		local box = Make.box(gui, at(0, 300, 0, 92), at(0, x, 0, 0), { AnchorPoint = Vector2.new(0.5, 0), Name = name })
		shown = box
		Column.join(box, 92, Column.moment)
		ribbon(box, at(0, 176, 0.5, -19), 210, 36, C.gold, head, math.min(24, 430 / #head), C.white)
		ribbon(box, at(0, 186, 0.5, 18), 230, 34, magic.main, line, math.min(21, 480 / #line), magic.light)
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
		task.delay(stay or 2, function()
			if box.Parent then
				leave(box)
			end
		end)
		return badge
	end
	-- a beast follows you home. Controllers/Follow brings it out of the ground, this says who it is
	local function follows(e: any)
		local tier = Content.tier[e.tier]
		busy = os.clock() + ARRIVES + STAYS + 0.4
		task.delay(ARRIVES, function()
			if gui.Parent and gui.Enabled then
				local line = if e.isNew then `{tier.name}, it follows you` elseif e.full then `Every star full, Ultra Luck +{Content.grind.Beast.barExtra}%` else `{tier.name}, now stronger`
				local badge = announce("Follow", { main = tier.color, light = tier.light }, "", nil, Content.beast[e.id].name, line, "ui.good", STAYS)
				Tier.stone(Make.box(badge, at(0, 46, 0, 46), CENTER, { AnchorPoint = MIDDLE, ZIndex = 3, Name = "Tier" }), e.tier, 46)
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
			announce("Bond", Content.element[beast.element], "", Page.bondSigns[now.star], Bond.name(now.star) or "", `Your bond with {Gifts.beastName(id, now)}`, "forge.star")
		end
	end

	if Run then
		clean:add(Run.on("captain", function()
			fell = os.clock()
		end))
		clean:add(Run.on("follow", follows))
	end
	-- a gift from the owner of the game (Systems/Gifts). One that came before this screen is no news
	clean:add(State.on("gift", function(view: any, old: any)
		local news, last = view.gift.news, old and old.news
		if last and news.id ~= last.id and news.line ~= "" and gui.Enabled then
			announce("Gift", { main = C.goldDeep, light = C.goldPale }, "", "gift", "A gift for you", news.line, "ui.good", 3.4)
		end
	end))
	clean:add(State.on("beasts", closer))
	clean:add(State.on("*", function(view: any, old: any)
		if old.rebirths ~= nil and view.rebirths > old.rebirths then
			task.spawn(reborn, api, view, old)
		elseif old.level ~= nil and view.level > old.level and gui.Enabled then
			task.delay(0.1, function()
				-- first the name of the captain, then a beast if one comes, then the star
				task.wait(math.max(0, fell + 1.9 - os.clock(), busy - os.clock()))
				if gui.Parent and gui.Enabled then
					levelUp(view)
				end
			end)
		end
	end))
	return gui
end

return Moment
