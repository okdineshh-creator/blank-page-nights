--!strict
-- The inks beside the forge. Lucky Ink and Ultra Luck are poured in with a tap and taken back with another one; Devil Ink
-- works by itself for some forges. Who has none sees what it does and what it costs. Nothing is ever bought by one tap.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Content = require(Shared:WaitForChild("Content"))
local Theme = require(Shared:WaitForChild("Theme"))
local Fmt = require(Shared:WaitForChild("Util"):WaitForChild("Fmt"))
local Rule = require(Shared:WaitForChild("Rules"):WaitForChild("Forge"))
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
local Secret = require(Parts.Secret)

local C = Theme.Color
local at = Fit.at
local MIDDLE, CENTRE = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5)
local CENTER = Enum.TextXAlignment.Center

local Flasks = {}

-- charm = what the forge calls it, item = its name in the shop
type Ink = { id: string, charm: string?, item: string, name: string, line: string, colors: any, sign: string?, word: string? }
local INKS: { Ink } = {
	{ id = "lucky", charm = "lucky", item = "luckyInk", name = "Lucky Ink", line = "Luck x2 for one forge", colors = Content.rank.E, sign = "luck" },
	{ id = "ultra", charm = "ultra", item = "ultraLuck", name = "Ultra Luck", line = "Rank S or SS for sure, one forge", colors = Content.rank.S, word = "SS" },
	{ id = "devil", item = "devilInk", name = "Devil Ink", line = "", colors = Content.devil, sign = "devil" },
}

export type Place = { h: number, left: number, s: number }

-- how many can be used now
local function held(view: any, id: string): number
	return Rule.charms(view, id, view.paidLuck == true)
end

type Flask = { box: TextButton, ring: UIStroke, glow: Frame, liquid: UIGradient, count: TextLabel, stone: Frame, lock: Frame }

-- a round flask with a cork. Its ink stands as high as level says
local function flask(layer: Instance, ink: Ink, size: number, place: UDim2, fn: () -> ()): Flask
	local touch = math.max(44, size * 1.12)
	local b = Button.bare(layer, at(0, touch, 0, touch), place - at(0, touch / 2, 0, touch / 2), fn, nil, "ui.take")
	b.ZIndex, b.Name = 4, ink.name
	local body = Make.box(b, at(0, size, 0, size), CENTRE, { AnchorPoint = MIDDLE, Name = "Flask" })
	local glow = Make.glow(body, UDim2.fromScale(2.1, 2.1), CENTRE, ink.colors.color, 0.8, { Visible = false, Name = "Glow" })
	Make.box(body, UDim2.fromScale(0.42, 0.3), UDim2.fromScale(0.29, -0.13), { BackgroundColor3 = C.ink })
	Make.box(body, UDim2.fromScale(0.3, 0.24), UDim2.fromScale(0.35, -0.08), { BackgroundColor3 = ink.colors.deep })
	Make.corner(Make.box(body, UDim2.fromScale(0.36, 0.13), UDim2.fromScale(0.32, -0.19), { BackgroundColor3 = C.goldDeep }), 2)
	local function disc(share: number, color: Color3): Frame
		local d = Make.box(body, UDim2.fromScale(share, share), CENTRE, { AnchorPoint = MIDDLE, BackgroundColor3 = color })
		Make.round(d)
		return d
	end
	local edge = disc(1, C.ink)
	local ring = Make.stroke(edge, C.goldDeep, 1.6)
	disc(0.88, ink.colors.deep:Lerp(C.ink, 0.45))
	local liquid = Make.fade(disc(0.88, ink.colors.color), 90, { 0, 1, 1, 1 })
	Make.round(Make.box(body, UDim2.fromScale(0.16, 0.16), UDim2.fromScale(0.24, 0.2), { BackgroundColor3 = C.white, BackgroundTransparency = 0.35 }))
	if ink.sign then
		local sign = Icon.draw(body, ink.sign, size * 0.52, C.white, ink.colors.deep, ink.colors.light)
		sign.AnchorPoint, sign.Position = MIDDLE, UDim2.fromScale(0.5, 0.54)
	else
		Page.loud(body, "number", size * 0.48, ink.word or "", C.white, { TextXAlignment = CENTER, Position = UDim2.fromScale(0, 0.03) })
	end
	local seal = math.max(19, size * 0.42)
	local stone = Make.box(body, at(0, seal, 0, seal), UDim2.fromScale(0.92, 0.9), { AnchorPoint = MIDDLE, ZIndex = 3, Name = "Stone" })
	Plate.gem(stone, CENTRE, seal * 1.24, C.ink)
	Plate.gem(stone, CENTRE, seal * 1.04, C.gold, { Name = "Gold" })
	local count = Make.text(stone, "number", seal * 0.72, "", C.ink, { TextXAlignment = CENTER, ZIndex = 2 })
	local lock = Make.box(body, UDim2.fromScale(1, 1), nil, { ZIndex = 4, Name = "Lock", Visible = false })
	Plate.gem(lock, UDim2.fromScale(0.5, 0.52), size * 0.78, C.ink)
	local sign = Icon.draw(lock, "lock", size * 0.36, C.goldPale, C.ink)
	sign.AnchorPoint, sign.Position = MIDDLE, UDim2.fromScale(0.5, 0.52)
	return { box = b, ring = ring, glow = glow, liquid = liquid, count = count, stone = stone, lock = lock }
end

-- choose(charm or nil) pours one in or takes it back. mould = where the ink goes, in pixels of the screen
function Flasks.new(layer: ScreenGui, place: Place, api: any, mould: Vector2, choose: (string?) -> ()): any
	local self: any = {}
	local s = place.s
	local size = math.max(38, 40 * s)
	local all: { [string]: Flask } = {}
	local card: Frame? = nil
	local poured: string? = nil
	local asleep = false -- the emblems are from a level without devils, so Devil Ink does nothing and is not used up

	local function shut()
		if card then
			card:Destroy()
			card = nil
		end
	end
	self.shut = shut

	-- what an ink does and where one comes from: for ink from fights, or from the shop where Roblox allows it
	local function offer(ink: Ink)
		shut()
		local view = Link.State.view
		local w, h, text = 330 * s, 104 * s, 18 * s
		local plate, inside = Plate.ink(layer, at(0, w, 0, h), at(0, place.left + 10, 0, place.h - 62 * s - h), { alpha = 0.97 })
		plate.ZIndex, plate.Active, plate.Name = 14, true, "Offer"
		card = plate
		Motion.pop(plate, 0.8)
		Make.text(inside, "title", 26 * s, ink.name, ink.colors.light, { Size = at(1, -60 * s, 0, 26 * s), Position = at(0, 16 * s, 0, 10 * s) })
		Make.text(inside, "label", math.max(15, 16 * s), ink.line, C.textOnInk, { Size = at(1, -60 * s, 0, 18 * s), Position = at(0, 16 * s, 0, 34 * s) })
		local x = Button.bare(inside, at(0, 44, 0, 44), at(1, -46, 0, 2), shut, nil, "ui.close")
		x.Name = "Shut"
		local cross = Icon.draw(x, "close", 15, C.textQuiet, C.ink)
		cross.AnchorPoint, cross.Position = MIDDLE, CENTRE
		local recipe = "charm." .. ink.id
		local price, enough = Rule.ink(view, recipe), Rule.can(view, recipe)
		local sold = view.sale ~= nil and view.sale[ink.item] ~= nil
		local wide, high = (w - 40 * s) / 2, 42 * s
		local y = h - high - 10 * s
		local buy = Button.color(inside, "", at(0, wide, 0, high), at(0, if sold then 16 * s else (w - wide) / 2, 0, y), if enough then Content.rank.E.color else C.night, function()
			if enough then
				Link.call(Link.Actions, "ask", "Forge", recipe, 1, "none")
				shut()
			else
				api.toast("Not enough ink", "plain")
			end
		end, { sound = if enough then "luck.up" else "ui.no" })
		Button.lines(buy, "Buy 1", if enough then `{Fmt.number(price)} ink` else `{Fmt.number(view.ink)} of {Fmt.number(price)} ink`, text, { subIcon = "ink" })
		if sold then
			Button.lines(Button.color(inside, "", at(0, wide, 0, high), at(0, w - wide - 16 * s, 0, y), C.goldDeep, function()
				api.open("shop", ink.item)
			end), "Robux", "In the shop", text)
		end
	end

	local function touch(ink: Ink)
		local view = Link.State.view
		if not ink.charm then
			local n = held(view, ink.id)
			if asleep then
				api.toast(`Devils start at level {Secret.from}.{if n > 0 then " This ink stays full" else ""}`, "plain")
			elseif n > 0 then
				api.toast(`Devil Ink works for {n} more {if n == 1 then "forge" else "forges"}`, "plain")
			else
				api.open("shop", ink.item)
			end
		elseif poured == ink.charm then
			choose(nil)
		elseif held(view, ink.id) > 0 then
			shut()
			local one = all[ink.id]
			Motion.beat(one.box, 1.25)
			Burst.fly(layer, Burst.placeOf(layer, one.box), UDim2.fromOffset(mould.X, mould.Y), nil, ink.colors.color, 9)
			choose(ink.charm)
		else
			offer(ink)
		end
	end

	for i, ink in INKS do
		all[ink.id] = flask(layer, ink, size, at(0, place.left + 10 + size / 2 + (i - 1) * size * 1.3, 0, place.h - 10 - size / 2), function()
			touch(ink)
		end)
	end

	function self:refresh(view: any, charm: string?, locked: boolean?)
		poured, asleep = charm, locked == true
		for _, ink in INKS do
			local one = all[ink.id]
			local n = held(view, ink.id)
			local sold = view.sale ~= nil and view.sale[ink.item] ~= nil
			one.box.Visible = ink.charm ~= nil or n > 0 or sold
			local on = if ink.charm then charm == ink.charm else n > 0 and not asleep
			one.lock.Visible = ink.charm == nil and asleep
			one.glow.Visible = on
			one.ring.Color, one.ring.Thickness = if on then C.goldPale else C.goldDeep, math.max(1, (if on then 3 else 1.6) * Fit.unit)
			one.stone.Visible, one.count.Text = n > 0, if n > 99 then "99" else tostring(n)
			-- every forge fills the flask of Ultra Luck a little. Full, it is one for free
			local level = if n > 0 then 0.86 elseif ink.id == "ultra" then 0.86 * (view.ultraBar or 0) / 100 else 0
			one.liquid.Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(math.min(0.98, 0.99 - level), 1), NumberSequenceKeypoint.new(math.min(0.99, 1 - level), 0), NumberSequenceKeypoint.new(1, 0),
			})
		end
	end
	-- they come in with the forge: until the first time they are out of sight
	function self:slide(on: boolean)
		shut()
		for _, one in all do
			one.box.Active = on
			Motion.to(one.box:FindFirstChild("Pop") or Make.new("UIScale", one.box, { Name = "Pop", Scale = 0 }), if on then "normal" else "leave", { Scale = if on then 1 else 0 })
		end
	end
	return self
end

return Flasks
