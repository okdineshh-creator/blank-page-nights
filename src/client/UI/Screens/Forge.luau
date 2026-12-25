--!strict
-- The forge. It is a real place: the Endless Library builds the stone, the fire, the camera and every emblem in 3D. This
-- is what the player does there: carry emblems from the ledge into five bowls, by dragging or with a tap, see every number
-- answer at once, and hold the gold button. Until then nothing is spent. Every number comes from Rules/Mix, the same list
-- the server rolls.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Content = require(Shared:WaitForChild("Content"))
local Config = require(Shared:WaitForChild("Config"))
local Theme = require(Shared:WaitForChild("Theme"))
local Grind = require(Shared:WaitForChild("Content"):WaitForChild("Grind"))
local Loot = require(Shared:WaitForChild("Rules"):WaitForChild("Loot"))
local Mix = require(Shared:WaitForChild("Rules"):WaitForChild("Mix"))
local Luck = require(Shared:WaitForChild("Rules"):WaitForChild("Luck"))
local Clean = require(Shared:WaitForChild("Util"):WaitForChild("Clean"))
local Parts = script.Parent.Parent.Parts
local Button = require(Parts.Button)
local Fit = require(Parts.Fit)
local Icon = require(Parts.Icon)
local Keys = require(Parts.Keys)
local Link = require(Parts.Link)
local Make = require(Parts.Make)
local Motion = require(Parts.Motion)
local Piece = require(Parts.Piece)
local Secret = require(Parts.Secret)
local Dials = require(script.Parent.ForgeDials)
local Rest = require(script.Parent.ForgeRest)
local First = require(script.Parent.ForgeFirst)
local Flasks = require(script.Parent.ForgeFlasks)
local Hands = require(script.Parent.ForgeHands)
local Level = require(script.Parent.ForgeLevel)
local Links = require(script.Parent.ForgeLinks)
local Shelf = require(script.Parent.ForgeShelf)

local C = Theme.Color
local at = Fit.at
local MIDDLE, CENTRE = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5)
local HOLD = 1.2 -- seconds until the emblems have run into the mould
local STROKES = 0.26 -- seconds until ink covers the screen on the way out
local ANSWER = 4 -- seconds the server has to answer
local FULL = Mix.same("F") -- any full forge, to ask what an ink does to the luck and what a pair of neighbours is worth

local Forge = {}

-- what lies in the bowls, which ink is poured in and how many beasts at once. It stays until you leave the game
local mix: { [number]: string } = {}
local charm: string? = nil
local times = 1
local level: number? = nil -- whose emblems lie on the ledge

-- what can be done with the screen over the forge
type Over = {
	begin: () -> (), -- the numbers come in
	aside: (on: boolean) -> (), -- something else lies over it
	close: () -> (),
}
local over: Over? = nil
local place3D: any = nil -- the forge itself, from the Endless Library
local asked = false -- the server has been asked for a beast, and its show is not over yet
local novice = false -- and it was the very first one. Afterwards the way leads out to the first fight
-- the first beast is certain, so there are no inks and no list of chances yet
local QUIET = { refresh = function() end, slide = function() end, shut = function() end }

-- what lies in the bowls, the ink, and the level that is open, for the long list of chances
function Forge.now(): ({ [number]: string }, string?, number)
	return mix, charm, level or 1
end

-- Without a roll: the rank this luck reaches, the luck every rank asks for, who comes, and what that is for this player
local function certain(view: any, sure: Mix.Sure, ranks: { [string]: number }): Dials.Sure
	local B, mine = Grind.Beast, view.beasts[sure.id]
	local met = if not mine then "Same mix, same beast" elseif mine.star < Config.Beast.maxStar then "One more star" else "You have every star"
	if sure.bonus > 0 then
		local more = {}
		for _, rank in { "S", "SS" } do
			if rank ~= sure.rank and ranks[rank] then
				table.insert(more, `{ranks[rank] / 1000}% {rank}`)
			end
		end
		met = `Hot Forge: {table.concat(more, ", ")}`
	end
	return {
		rank = sure.rank, asks = if charm == "ultra" then { S = 0, SS = B.ultra.from } else B.asks,
		name = if mine then Content.beast[sure.id].name else "New beast", met = met,
	}
end

-- everything the numbers say, from the rules
local function numbers(view: any, lying: { [number]: string }): Dials.Now
	local odds = Mix.odds(view, lying, charm, nil, nil, level)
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
	local luck = Mix.strength(own, lying, charm)
	-- where Roblox does not allow chances that Robux make better, a Devil Emblem is only a trophy
	local rule, devils, open = Grind.Beast.rite, Mix.devils(lying), Secret.open(view, lying, level or 1)
	local rite = if devils > 0 and open and view.paidLuck == true
		then { emblems = devils, of = Grind.Forge.sockets, luck = rule.luck, lucky = luck >= rule.luck, ink = (view.devil or 0) > 0, chance = rule.chance }
		else nil
	return {
		own = own, emblems = Mix.quality(lying), ink = Mix.strength(1, FULL, charm) / Mix.strength(1, FULL), luck = luck, rite = rite, locked = not open,
		ranks = ranks, lean = Mix.lean(lying), toward = toward, share = share,
		beast = if next(lying) then first.id else nil, units = first.units, factor = Mix.factor(lying), pairs = pairs,
		sure = if Grind.Forge.sure then certain(view, Mix.sure(view, lying, charm), ranks) else nil,
	}
end

-- until the first beast: a finger goes from an emblem to a bowl, again and again
local function teach(layer: Instance, from: Vector2, to: Vector2, s: number): Frame
	local tip = Make.box(layer, at(0, 34 * s, 0, 34 * s), nil, { AnchorPoint = MIDDLE, BackgroundColor3 = C.white, BackgroundTransparency = 0.35, ZIndex = 19, Name = "Teach", Visible = false })
	Make.round(tip)
	Make.stroke(tip, C.ink, 2)
	Motion.each(tip, function(_, t)
		local way = (t % 2) / 1.1
		tip.Visible = t > 0.8 and way < 1.2
		local go = math.clamp(way, 0, 1)
		local spot = from:Lerp(to, go * go * (3 - 2 * go))
		tip.Position = UDim2.fromOffset(spot.X, spot.Y)
	end)
	return tip
end

-- everything on the screen, laid out around the forge that already stands
local function build(api: any, forge: any): Over
	local State = Link.State
	local clean, buttons = Clean.new(), Clean.new()
	local w, h, left, right = Fit.whole()
	local s = math.clamp(math.min(Fit.h / 354, Fit.w / 700), 0.86, 3)
	local side = w / 4 - math.max(left, right) - 12
	local place = { w = w, h = h, left = left, right = right, s = s, side = side, x = w / 2, ledge = forge:shelfSpot(1).X / Fit.unit - 32 * s }
	local mould: Vector2 = forge:spot("mould")
	local layer: ScreenGui = clean:add(Fit.layer("Forge", Theme.Layer.menu, true))
	-- the outer quarters are darker, so that numbers can be read on them
	local shades = {}
	for i = 0, 1 do
		shades[i + 1] = Make.box(layer, UDim2.fromScale(0.34, 1), UDim2.fromScale(0.66 * i, 0), { BackgroundColor3 = C.ink, BackgroundTransparency = 1, ZIndex = 0, Name = "Shade" })
		Make.fade(shades[i + 1], 180 * i, { 0, 0.8, 0.55, 0.55, 1, 0 })
	end
	-- the first beast takes four emblems and is certain. Everything later has five bowls and chances
	local first, bowls = (State.view.forges or 0) == 0, Mix.sockets(State.view)
	local dials: any = if first then First.new(layer, place) else Dials.new(layer, place)
	local hands: any, shelf: any, flasks: any, links: any
	level = Level.first(State.view, mix, level)
	if first then
		-- a stone lid closes the fifth bowl, and the fire takes the magic of the grimoire
		local book = Content.book[State.view.book]
		forge:first(if book then book.element else "fire")
	end
	local lit = true -- the emblems have run in, nothing can be moved
	local finger: Frame? = nil -- shows new players how it works
	local letGo: (() -> ())? = nil -- gives the controller back

	-- ───────────── counting ─────────────

	-- the emblems of the level that is open
	local function ours(): { [string]: number }
		return Loot.only(State.view.loot, level :: number)
	end
	local function price(id: string): number
		return Mix.pieces(State.view, id)
	end
	-- pieces that are neither in a bowl nor under a finger
	local function spare(id: string): number
		return (State.view.loot[id] or 0) - (Mix.needs(State.view, mix)[id] or 0) - (if hands and hands:carries() == id then price(id) else 0)
	end
	local function gain(id: string): string
		return if first then "" else "+" .. Dials.whole(Mix.strength(State.view.luck or 1, { id }, charm))
	end
	-- the best emblem that still fills a bowl. What captains leave behind stays on the ledge
	local function good(): string?
		for _, heap in Piece.heaps(ours()) do
			if not Content.lootItem[heap.id].trophy and spare(heap.id) >= price(heap.id) then
				return heap.id
			end
		end
		return nil
	end
	local function took()
		shelf:refresh(ours(), function(id)
			local pieces, each = spare(id), price(id)
			return { many = pieces // each, pieces = pieces, price = each, gain = gain(id) }
		end)
	end

	-- ───────────── showing it ─────────────

	local light: () -> ()
	-- loud = an emblem has just moved, so the numbers may jump
	local function show(loud: boolean)
		local lying, n = hands:landed()
		if first then
			local beast = Mix.odds(State.view, lying)[1].id
			dials.show({ beast = beast, count = n, of = bowls }, loud)
			forge:heat(0.15 + 0.6 * n / bowls)
		else
			local now = numbers(State.view, lying)
			dials.show(now, loud)
			links:show(Mix.links(lying), lying, loud, `Forge +{math.floor((Mix.factor(FULL) - 1) / bowls * 100 + 0.5)}%`)
			forge:lean(now.toward)
			-- luck is what makes it hot, and a full forge glows
			forge:heat(math.min(1, 0.06 + 0.03 * n + 0.17 * math.log(1 + now.luck, 2) + (if n == bowls then 0.15 else 0)))
		end
		took()
		flasks:refresh(State.view, charm, not Secret.open(State.view, lying, level :: number))
		light()
	end
	local function noFinger()
		if finger then
			finger:Destroy()
			finger = nil
		end
	end

	hands = Hands.new(layer, s, forge, mix, bowls, {
		enough = function(id)
			return spare(id) >= price(id)
		end,
		gain = gain, luck = Vector2.new(w / 2 + 40 * s, 52 * s) * Fit.unit, took = took, changed = show,
		say = function(words)
			api.toast(words, "plain")
		end,
		touched = function()
			flasks.shut()
			noFinger()
		end,
	})
	links = Links.new(layer, s, forge, hands:spots())
	shelf = Shelf.new(layer, s, forge, function(id, n)
		return hands:on(id, n)
	end)
	flasks = if first then QUIET else Flasks.new(layer, place, api, mould, function(id)
		charm = id
		Link.sound(if id == "ultra" then "luck.ultra" elseif id then "luck.up" else "ui.take")
		show(true)
	end)

	local function fill()
		local best = if next(mix) then {} else Mix.best(State.view, level)
		for i = 1, bowls do
			local id = if mix[i] then nil else best[i] or good()
			if id then
				hands:send(id, i)
			end
		end
	end
	-- lays in what the bowls should hold, and gives back what is not there any more after a forge or a sale
	local function settle()
		level = Level.first(State.view, {}, level)
		hands:settle(function(id)
			local item = Content.lootItem[id]
			return spare(id) < 0 or not (item.devil or item.level == level)
		end)
		if charm and Luck.charms(State.view, charm, State.view.paidLuck == true) < 1 then
			charm = nil
		end
		show(false)
	end

	-- ───────────── lighting it ─────────────

	local corner = Make.box(layer, UDim2.fromScale(1, 1), nil, { ZIndex = 6, Name = "Buttons" })
	-- only the forge is left on the screen, or everything comes back
	local function clear(on: boolean)
		lit, hands.shut = on, on
		hands:show(not on)
		shelf:show(not on)
		flasks:slide(not on)
		corner.Visible = not on
		for _, shade in shades do
			Motion.over(shade, 0.25, { BackgroundTransparency = if on then 1 else 0 })
		end
		noFinger()
	end
	-- the shoulder buttons turn the ledge and B leaves, as long as nothing else is in front
	local function hold(on: boolean)
		if letGo then
			letGo()
		end
		letGo = if on then Keys.hold(function(by)
			shelf:turn(by)
		end, api.close) else nil
	end
	-- while the button is held the emblems run into the mould and the stone strains. Letting go takes it all back
	local function step(share: number)
		if not lit then
			forge:strain(share)
			dials.strain(share)
		end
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
		asked, novice = true, first
		hold(false)
		forge:strain(1)
		clear(true)
		dials.swallow(mould)
		Link.call(Link.Actions, "ask", "Forge", table.clone(mix), times, charm or "none")
		task.delay(ANSWER, function()
			if asked and layer.Parent and not Link.showing() then
				Forge.back(api) -- the server said no
			end
		end)
	end

	-- one gold button that always knows the next step: fill the bowls, then light it. Above it how many at once
	-- it begins where the ledge ends
	local last, before = forge:shelfSpot(6), forge:shelfSpot(5)
	local ledge = (last.X + (last.X - before.X) / 2) / Fit.unit
	local wide, high = math.min(172 * s, w - right - 18 - ledge), 62 * s
	-- above it the level of the emblems. Another level empties the bowls
	local showLevel = if first
		then function() end
		else Level.new(corner, s, w - right - 12, h - 10 - high - 56 * s, function(to)
			level = to
			settle()
		end)
	light = function()
		buttons:clean()
		local view = State.view
		showLevel(view, level :: number)
		local _, n = hands:landed()
		if first then
			-- every emblem by hand, and then the ledge is empty and has room for the button
			if n == bowls then
				local b = buttons:add(Button.hold(corner, "Hold", at(0, 210 * s, 0, 62 * s), at(0, w / 2 - 105 * s, 0, h - 10 - 62 * s), HOLD, commit, { step = step, hum = "", loose = "forge.let", text = 34 * s }))
				b.Name = "Gold"
				Motion.pop(b, 0.5, "big")
			end
			return
		end
		local box = buttons:add(Make.box(corner, at(0, wide, 0, high), at(0, w - right - 10 - wide, 0, h - 10 - high), { Name = "Now" }))
		local size, text = UDim2.fromScale(1, 1), math.min(25 * s, wide / 6.2)
		if Rest.wait(view) > 0 then
			Rest.rest(box, s, text, api, light)
			return
		end
		Rest.flames(box, s, 0, -6 * s, api, light)
		if n == bowls then
			local most = Mix.most(view, mix, charm, view.paidLuck == true)
			times = math.clamp(times, 1, math.max(1, most))
			local pieces = 0
			for _, each in Mix.needs(view, mix) do
				pieces += each * times
			end
			local b = Button.hold(box, "", size, UDim2.new(), HOLD, commit, { step = step, hum = "", loose = "forge.let" })
			Button.lines(b, if times > 1 then `Hold: forge {times}` else "Hold to forge", `Takes {pieces} loot`, text)
			b.Name = "Gold"
			if most > 1 then
				local many = Button.color(box, "", at(0, 62 * s, 0, 47 * s), at(1, -62 * s, 0, -52 * s), Content.element.fire.deep, function()
					times = if times >= most then 1 elseif times < 5 and most > 5 then 5 else most
					light()
				end, { sound = "ui.tap" })
				many.Name = "Many"
				Button.lines(many, `x{times}`, "at once", 19 * s)
			end
		elseif n > 0 and next(mix) and hands:free() == nil then
			return -- the rest is still in the air
		elseif good() then
			local b = Button.gold(box, "", size, UDim2.new(), fill, { sound = "emblem.lift" })
			Button.lines(b, "Fill it", "The best you have", text)
			b.Name = "Gold"
		else
			local b = Button.gold(box, "", size, UDim2.new(), function()
				api.fight()
			end, { sound = "ui.slash" })
			Button.lines(b, "Fight for more", "Loot drops in fights", text)
			b.Name = "Gold"
		end
	end

	local function add(name: string, x: number, across: number, words: string?, icon: string?, fn: () -> (), sound: string)
		local b = Button.ink(corner, words or "", at(0, across, 0, 44), at(0, w - right - x - across, 0, 6), fn, { text = 19, sound = sound, alpha = 0.8 })
		b.Name = name
		if icon then
			local sign = Icon.draw(b, icon, 20, C.textOnInk, C.ink, C.gold)
			sign.AnchorPoint, sign.Position = MIDDLE, CENTRE
		end
	end
	add("Close", 8, 44, nil, "close", api.close, "ui.close")
	if not first then
		add("Details", 58, 82, "Details", nil, function()
			api.open("chances", "forge")
		end, "ui.page")
		add("Books", 146, 44, nil, "book", function()
			api.open("pages")
		end, "ui.page")
	end

	-- ───────────── what changes ─────────────

	clean:add(State.on("*", function(_, old)
		for _, name in { "loot", "lucky", "ultra", "paidLuck", "luck", "forges", "devil", "sale", "ultraBar", "forgeLeft", "forgeAt", "forgeFree" } do
			if old[name] ~= nil and not lit then
				settle()
				return
			end
		end
	end))
	clean:add(Keys.walk(layer))
	settle()
	clear(true)

	return {
		begin = function()
			hold(true)
			clear(false)
			dials.slide(true)
			local best = good()
			if first and not next(mix) and best then
				finger = teach(layer, shelf:spot(best), hands:spots()[3], s)
			end
		end,
		aside = function(on)
			hold(not on)
			layer.Enabled = not on
			if not on then
				settle()
			end
		end,
		close = function()
			hold(false)
			hands:close()
			buttons:clean()
			clean:clean()
		end,
	}
end

function Forge.open(api: any)
	if over or not Link.State or not Link.State.view then
		return
	end
	local ready = false
	local forge = Link.forge(function()
		ready = true
		if over then
			over.begin()
		end
	end)
	if not forge then
		return -- a reveal is still running
	end
	if (Link.State.view.forges or 0) == 0 then
		First.hello(Link.State.view.book)
	end
	place3D = forge
	local mine = build(api, forge)
	over = mine
	if ready then
		mine.begin()
	end
end
-- done() is called when the forge is out of sight. Nothing closes it between the last blow and the beast
function Forge.close(done: (() -> ())?)
	if over and not asked then
		over.close()
		over = nil
		place3D:close()
		task.delay(STROKES, function()
			if done then
				done()
			end
		end)
	end
end
-- the window has another size: the forge stays, everything on it is laid out anew. After a show that happens anyway
function Forge.again(api: any)
	if over and not asked and not Link.showing() then
		over.close()
		local mine = build(api, place3D)
		over = mine
		mine.begin()
	end
end
-- a show is over, or the server said no: the player stands at the forge again. With the first beast the way leads on
function Forge.back(api: any)
	asked = false
	if novice and (Link.State.view.forges or 0) > 0 then
		novice = false
		api.close()
	elseif over then
		place3D:strain(0)
		Forge.again(api)
	end
end
-- a page of the book or a show lies over it, or is gone again. The numbers that the mould is swallowing leave by themselves
function Forge.aside(on: boolean)
	if over and not asked then
		over.aside(on)
	end
end
function Forge.isOpen(): boolean
	return over ~= nil
end

return Forge
