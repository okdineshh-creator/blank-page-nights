--!strict
-- The forge as a place, not a page. It fills the screen: emblems go from the shelf into five sockets around the fire, by
-- dragging or with a tap, and every one of them moves the dials at once. Holding the gold button forges, and until then
-- nothing is spent. Every number comes from Rules/Mix, the same list the server rolls.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Content = require(Shared:WaitForChild("Content"))
local Theme = require(Shared:WaitForChild("Theme"))
local Mix = require(Shared:WaitForChild("Rules"):WaitForChild("Mix"))
local Luck = require(Shared:WaitForChild("Rules"):WaitForChild("Luck"))
local Clean = require(Shared:WaitForChild("Util"):WaitForChild("Clean"))
local Parts = script.Parent.Parent.Parts
local Button = require(Parts.Button)
local Emblem = require(Parts.Emblem)
local Fit = require(Parts.Fit)
local Icon = require(Parts.Icon)
local Keys = require(Parts.Keys)
local Link = require(Parts.Link)
local Make = require(Parts.Make)
local Motion = require(Parts.Motion)
local Page = require(Parts.Page)
local Piece = require(Parts.Piece)
local Dials = require(script.Parent.ForgeDials)
local Fire = require(script.Parent.ForgeFire)
local Flasks = require(script.Parent.ForgeFlasks)
local Links = require(script.Parent.ForgeLinks)
local Shelf = require(script.Parent.ForgeShelf)
local Sockets = require(script.Parent.ForgeSockets)

local C = Theme.Color
local at = Fit.at
local MIDDLE, CENTRE = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5)
local CENTER = Enum.TextXAlignment.Center
local SOCKETS = 5
local HOLD = 1.2 -- seconds until the fire is lit, as long as its sound
local FULL = Mix.same("F") -- any full forge, to ask what an ink does to the luck and what a pair of neighbours is worth

local Forge = {}

-- what lies in the sockets, which ink is poured in and how many beasts at once. It stays until you leave the game
local mix: { [number]: string } = {}
local charm: string? = nil
local times = 1

local scene: { close: () -> (), back: () -> () }? = nil

-- what lies in the sockets, and the ink, for the long list of chances
function Forge.now(): ({ [number]: string }, string?)
	return mix, charm
end

-- where everything goes on this screen, in units: the fire in the middle, dials on both sides, the shelf below.
-- s, f, k = how much larger than drawn the words, the fire and the dials at the sides are
local function placeNow()
	local w, h, left, right = Fit.whole()
	local s = math.clamp(math.min(Fit.h / 354, Fit.w / 700), 0.86, 3)
	local ledge, top = Fit.h - 78 * s, 78 * s
	local half = Fit.w / 2 - 8 * s -- one dial and one half of the fire share this
	local k = math.min(s * 1.16, (ledge - Fit.top - 8) / 216, half / 342)
	local f = math.min((ledge - top) / 204, (half - 172 * k) / 170)
	return { w = w, h = h, left = left, right = right, s = s, f = f, k = k, ledge = ledge, x = w / 2, y = top + (ledge - top - 204 * f) / 2 + 130 * f }
end

-- everything the dials show, from the rules
local function numbers(view: any, lying: { [number]: string }): Dials.Now
	local odds = Mix.odds(view, lying, charm)
	local ranks = {}
	for _, row in Mix.byRank(odds) do
		ranks[if row.devil then "devil" else row.rank] = row.units
	end
	local toward, share = Mix.toward(lying)
	local first = Mix.kinds(odds)[1]
	local pairs = 0
	for _, on in Mix.links(lying) do
		pairs += if on then 1 else 0
	end
	local own = view.luck or 1
	return {
		own = own, emblems = Mix.quality(lying), ink = Mix.strength(1, FULL, charm) / Mix.strength(1, FULL), luck = Mix.strength(own, lying, charm),
		ranks = ranks, lean = Mix.lean(lying), toward = toward, share = share,
		beast = if next(lying) then first.id else nil, units = first.units, factor = Mix.factor(lying), pairs = pairs,
	}
end

-- until the first beast: a finger takes an emblem to a socket, again and again
local function teach(layer: Instance, id: string, from: () -> Vector2, to: Vector2, f: number): Frame
	local hand = Make.box(layer, at(0, 54 * f, 0, 54 * f), nil, { AnchorPoint = MIDDLE, ZIndex = 19, Name = "Teach", Visible = false })
	Emblem.draw(hand, id, 54 * f, CENTRE)
	local tip = Make.box(hand, at(0, 30 * f, 0, 30 * f), UDim2.fromScale(0.62, 0.7), { BackgroundColor3 = C.white, BackgroundTransparency = 0.45, ZIndex = 5 })
	Make.round(tip)
	Make.stroke(tip, C.ink, 1.6)
	Motion.each(hand, function(_, t)
		local way = (t % 2.4) / 1.5
		hand.Visible = t > 1 and way < 1.15
		local go = math.clamp(way, 0, 1)
		local spot = from():Lerp(to, go * go * (3 - 2 * go))
		hand.Position = UDim2.fromOffset(spot.X, spot.Y)
	end)
	return hand
end

function Forge.open(api: any)
	local State = Link.State
	if scene or not State or not State.view then
		return
	end
	local clean, buttons = Clean.new(), Clean.new()
	local place = placeNow()
	local f, s = place.f, place.s
	local layer: ScreenGui = clean:add(Fit.layer("Forge", Theme.Layer.menu, true))
	local ground = Make.box(layer, UDim2.fromScale(1, 1), nil, { ZIndex = 1, Name = "Ground" }) -- everything that shakes
	local fire = Link.forge() or Fire.new(ground, place)
	local dials = Dials.new(layer, place)
	local sockets: any, shelf: any, flasks: any, links: any
	local lit, hand = false, nil :: Frame? -- the fire is lit, and the finger that shows new players how it works

	-- ───────────── counting ─────────────

	local function price(id: string): number
		return Mix.pieces(State.view, id)
	end
	local function left(id: string): number
		return (State.view.loot[id] or 0) - (Mix.needs(State.view, mix)[id] or 0)
	end
	local function gain(id: string): string
		return "+" .. Dials.whole(Mix.strength(State.view.luck or 1, { id }, charm))
	end
	-- the best emblem that still fills a socket. What captains leave behind stays on the shelf
	local function good(): string?
		for _, heap in Piece.heaps(State.view.loot) do
			if not Content.lootItem[heap.id].trophy and left(heap.id) >= price(heap.id) then
				return heap.id
			end
		end
		return nil
	end
	local function took()
		shelf:refresh(State.view.loot, function(id)
			local pieces, each = left(id), price(id)
			return { many = pieces // each, pieces = pieces, price = each, gain = gain(id) }
		end)
	end

	-- ───────────── showing it ─────────────

	local heart: Frame = Make.box(ground, at(0, 90 * f, 0, 90 * f), at(0, place.x, 0, place.y), { AnchorPoint = MIDDLE, ZIndex = 3, Name = "Heart" })
	local more = Page.loud(heart, "number", 40 * f, "", C.white, { Size = at(1, 0, 0, 40 * f), Position = at(0, 0, 0.5, -31 * f), TextXAlignment = CENTER, Name = "More" })
	local word = Page.loud(heart, "label", math.max(15, 15 * f), "more", C.white, { Size = at(1, 0, 0, 16 * f), Position = at(0, 0, 0.5, 9 * f), TextXAlignment = CENTER })
	local ready = Icon.draw(heart, "forge", 46 * f, C.ink, C.goldPale, C.ink)
	ready.AnchorPoint, ready.Position = MIDDLE, CENTRE
	if Motion.idle() then
		Motion.sway(Make.new("UIScale", ready, { Name = "Pop", Scale = 0.94 }), 0.7, { Scale = 1.1 })
	end

	local light: () -> ()
	-- loud = an emblem has just moved, so the numbers may jump
	local function show(loud: boolean)
		local lying, n = sockets:landed()
		local now = numbers(State.view, lying)
		dials.show(now, loud)
		links:show(Mix.links(lying), lying, loud, `Forge +{math.floor((Mix.factor(FULL) - 1) / SOCKETS * 100 + 0.5)}%`)
		fire:lean(now.toward)
		-- luck is what makes it hot, and a full forge breaks the last crust
		fire:heat(math.min(1.1, 0.1 + 0.03 * n + 0.19 * math.log(1 + now.luck, 2) + (if n == SOCKETS then 0.2 else 0)))
		more.Text, more.Visible, word.Visible, ready.Visible = tostring(SOCKETS - n), n < SOCKETS, n < SOCKETS, n == SOCKETS
		took()
		flasks:refresh(State.view, charm)
		light()
	end

	sockets = Sockets.new(layer, ground, place, fire, mix, {
		enough = function(id)
			return left(id) >= price(id)
		end,
		home = function(id)
			return shelf:spot(id)
		end,
		gain = gain, took = took, changed = show,
		say = function(words)
			api.toast(words, "plain")
		end,
		hit = function(id)
			local worth = Mix.worth(id) -- a scrap is a knock, a gem is an earthquake
			Motion.shake(ground, Fit.px(1.2 + 3 * worth), 0.2 + 0.09 * worth)
		end,
		touched = function()
			flasks.shut()
			if hand then
				hand:Destroy()
				hand = nil
			end
		end,
	})
	links = Links.new(ground, sockets:spots(), f)
	shelf = Shelf.new(layer, place, function(id)
		return sockets:hands(id)
	end)
	flasks = Flasks.new(layer, place, api, function(id)
		charm = id
		Link.sound(if id == "ultra" then "luck.ultra" elseif id then "luck.up" else "ui.take")
		show(true)
	end)

	local function fill()
		local best = if next(mix) then {} else Mix.best(State.view)
		local n = 0
		for i = 1, SOCKETS do
			local id = if mix[i] then nil else best[i] or good()
			if id then
				sockets:send(id, i, 0.13 * n)
				n += 1
			end
		end
	end

	-- ───────────── lighting the fire ─────────────

	local dark = Make.box(ground, UDim2.fromScale(1, 1), nil, { BackgroundColor3 = C.ink, BackgroundTransparency = 1, ZIndex = 2, Name = "Dark" })
	local locked = 0
	-- while the button is held the sockets lock one after another, the fire grows and everything else goes dark
	local function step(share: number)
		if lit then
			return
		end
		local n = if share == 0 then 0 else math.min(SOCKETS, math.floor(share * SOCKETS) + 1)
		dark.BackgroundTransparency = 1 - 0.6 * share
		if n ~= locked then
			sockets:lock(n, n > locked)
			fire:heat(0.6 + 0.1 * n)
		end
		locked = n
	end

	-- the dials make room for the hammer, or come back
	local function clear(on: boolean)
		lit, sockets.shut = on, on
		dials.slide(not on)
		shelf:slide(not on)
		flasks:slide(not on)
		links:slide(not on)
		sockets:show(not on)
		heart.Visible = not on
	end
	-- the real forge goes on by itself. The drawn one floods the screen with ink, and the hammer scene begins behind it
	local function flood()
		sockets:melt()
		Link.sound("forge.black")
		fire:heat(1.4)
		local ink = Make.box(layer, UDim2.new(), at(0, place.x, 0, place.y), { AnchorPoint = MIDDLE, BackgroundColor3 = C.ink, ZIndex = 30, Name = "Flood" })
		Make.round(ink)
		local far = 1.3 * math.max(place.w, place.h)
		Motion.over(ink, 0.34, { Size = at(0, far, 0, far) }, Enum.EasingStyle.Quad, Enum.EasingDirection.In, 0.22)
	end
	local function commit()
		local view = State.view
		local ok, why = Mix.can(view, mix, times, charm, view.paidLuck == true)
		if lit then
			return
		elseif not ok then
			api.toast(why or "", "plain")
			step(0)
			return
		end
		if fire.drawn then
			flood()
		end
		clear(true)
		Link.call(Link.Actions, "ask", "Forge", table.clone(mix), times, charm or "none")
		Forge.wait(api)
	end

	-- one gold button that always knows the next step: fill, then light the fire. Beside it how many at once
	light = function()
		buttons:clean()
		locked, dark.BackgroundTransparency = 0, 1
		local view = State.view
		local _, n = sockets:landed()
		local box = buttons:add(Make.box(shelf.buttons, UDim2.fromScale(1, 1), nil, { Name = "Now" }))
		local size, text = UDim2.fromScale(1, 1), 25 * s
		if n == SOCKETS then
			local most = Mix.most(view, mix, charm, view.paidLuck == true)
			times = math.clamp(times, 1, math.max(1, most))
			local pieces = 0
			for _, each in Mix.needs(view, mix) do
				pieces += each * times
			end
			local gold = Button.hold(box, "", size, UDim2.new(), HOLD, commit, { step = step, hum = "forge.light", loose = "forge.let" })
			Button.lines(gold, if times > 1 then `Hold: forge {times}` else "Hold to forge", `Takes {pieces} loot`, text)
			gold.Name = "Gold"
			if most > 1 then
				local b = Button.color(buttons:add(Make.box(shelf.many, UDim2.fromScale(1, 1), nil, { Name = "Times" })), "", UDim2.fromScale(1, 1), UDim2.new(), Content.element.fire.deep, function()
					times = if times >= most then 1 elseif times < 5 and most > 5 then 5 else most
					light()
				end, { sound = "ui.tap" })
				b.Name = "Many"
				Button.lines(b, `x{times}`, "at once", 23 * s)
			end
		elseif n > 0 and next(mix) and sockets:free() == nil then
			return -- the rest is still in the air
		elseif good() then
			local gold = Button.gold(box, "", size, UDim2.new(), fill, { sound = "emblem.lift" })
			Button.lines(gold, "Fill it", "The best you have", text)
			gold.Name = "Gold"
		else
			local gold = Button.gold(box, "", size, UDim2.new(), function()
				api.fight()
			end, { sound = "ui.slash" })
			Button.lines(gold, "Fight for more", "Loot drops in fights", text)
			gold.Name = "Gold"
		end
	end

	-- ───────────── the corners ─────────────

	local function corner(name: string, x: number, wide: number, words: string?, icon: string?, fn: () -> (), sound: string)
		local b = Button.ink(layer, words or "", at(0, wide, 0, 44), at(0, place.w - place.right - x - wide, 0, 6), fn, { text = 19, sound = sound, alpha = 0.92 })
		b.Name, b.ZIndex = name, 6
		if icon then
			local sign = Icon.draw(b, icon, 20, C.textOnInk, C.ink, C.gold)
			sign.AnchorPoint, sign.Position = MIDDLE, CENTRE
		end
	end
	corner("Close", 8, 44, nil, "close", api.close, "ui.close")
	corner("Details", 58, 82, "Details", nil, function()
		api.open("chances", "forge")
	end, "ui.page")
	corner("Books", 146, 44, nil, "book", function()
		api.open("pages")
	end, "ui.page")

	-- ───────────── opening ─────────────

	-- gives back what is not there any more, after a forge or a sale
	local function settle()
		sockets:settle(function(id)
			return left(id) < 0
		end)
		if charm and Luck.charms(State.view, charm, State.view.paidLuck == true) < 1 then
			charm = nil
		end
		show(false)
	end
	settle()
	clear(false)
	local first = good()
	if (State.view.forges or 0) == 0 and not next(mix) and first and not Motion.calm() then
		hand = teach(layer, first, function()
			return shelf:spot(first)
		end, sockets:spots()[3], f)
	end

	clean:add(State.on("*", function(_, old)
		for _, name in { "loot", "lucky", "ultra", "paidLuck", "luck", "forges", "devil", "sale", "ultraBar" } do
			if old[name] ~= nil and not lit then
				settle()
				return
			end
		end
	end))
	clean:add(Keys.walk(layer))
	clean:add(Keys.hold(function(by)
		shelf:turn(by)
	end, api.close))

	scene = {
		close = function()
			scene = nil
			sockets:close()
			buttons:clean()
			fire:close()
			clean:clean()
		end,
		-- after a forge the dials come back
		back = function()
			local ink = layer:FindFirstChild("Flood")
			if ink then
				ink:Destroy()
			end
			settle()
			clear(false)
		end,
	}
end

function Forge.close()
	if scene then
		scene.close()
	end
end
function Forge.isOpen(): boolean
	return scene ~= nil
end

-- after the fire is lit the show takes over. When it is done, or when the server said no, the player is back at the forge
function Forge.wait(api: any)
	task.spawn(function()
		local since, seen = os.clock(), false
		while seen or os.clock() - since < 4 do
			task.wait(0.1)
			local showing = Link.showing()
			if seen and not showing then
				break
			end
			seen = seen or showing
		end
		if scene then
			scene.back()
		elseif seen and not api.isOpen() then
			api.open("forge")
		end
	end)
end

return Forge
