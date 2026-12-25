--!strict
-- The fire of the forge. It lasts for a few beasts in a row, one small flame for each, and then the forge rests. Until it is
-- hot again the gold button is a dark plate that counts the time down. Who does not want to wait can go on for Robux: the
-- button leads to the page in the shop that says exactly what that does. Rules/Heat counts, this shows it.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Content = require(Shared:WaitForChild("Content"))
local Grind = require(Shared:WaitForChild("Content"):WaitForChild("Grind"))
local Theme = require(Shared:WaitForChild("Theme"))
local Heat = require(Shared:WaitForChild("Rules"):WaitForChild("Heat"))
local Fmt = require(Shared:WaitForChild("Util"):WaitForChild("Fmt"))
local Parts = script.Parent.Parent.Parts
local Button = require(Parts.Button)
local Fit = require(Parts.Fit)
local Icon = require(Parts.Icon)
local Link = require(Parts.Link)
local Make = require(Parts.Make)
local Motion = require(Parts.Motion)
local Page = require(Parts.Page)
local Plate = require(Parts.Plate)
local Price = require(Parts.Price)

local C, H, FIRE = Theme.Color, Grind.Heat, Content.element.fire
local at = Fit.at
local MIDDLE, CENTER = Vector2.new(0.5, 0.5), Enum.TextXAlignment.Center
local ITEM = "hotForge" -- its name in the shop

local Rest = {}

-- seconds until the forge is hot again. 0 = it is
function Rest.wait(view: any): number
	local left, wait = Heat.left(view)
	return if left > 0 then 0 else wait
end

-- How long the bought fire still burns, in seconds. nil = none was bought
function Rest.bought(view: any): number?
	local till = view.forgeFree or 0
	if till == 0 or not Grind.Forge.sure or not Heat.free(view) then
		return nil
	end
	return if till < 0 then math.huge else till - workspace:GetServerTimeNow()
end

-- 82800 -> "23h", and the last hour to the second
local function clock(seconds: number): string
	return if seconds == math.huge then "Always hot" elseif seconds >= 3600 then `{seconds // 3600}h` else Fmt.time(math.ceil(seconds))
end

-- what a tap on the flames says
local function words(view: any): string
	local left, wait = Heat.left(view)
	if left >= H.row then
		return `{H.row} beasts in a row, then the forge rests {Heat.rest(view, 1) // 60} minutes`
	elseif left > 0 then
		return `{left} more in this row. All {H.row} flames are back in {Fmt.time(math.ceil(wait))}`
	end
	return `After {H.row} beasts the forge rests {Heat.rest(view) // 60} minutes`
end

local function flame(b: Instance, x: number, size: number, on: boolean, beat: number)
	local spot = at(0, x, 1, -size / 2)
	Plate.gem(b, spot, size * 1.16, C.ink, { BackgroundTransparency = 0.25 })
	local fire = Icon.draw(b, "fire", size * 0.8, if on then FIRE.main else C.textQuiet, C.ink, if on then FIRE.light else C.textQuiet)
	fire.AnchorPoint, fire.Position, fire.Name = MIDDLE, spot, if on then "Lit" else "Out"
	if on and Motion.idle() then
		Motion.each(fire, function(_, t)
			fire.Rotation = math.sin(t * 3 + beat * 1.7) * 5
		end)
	end
end

-- The flames that still burn, as a row that begins at x and stands on y. A tap says what they mean. With a bought fire it is
-- one flame and the time it has left. changed() = the clock has moved something
function Rest.flames(parent: Instance, s: number, x: number, y: number, api: any, changed: () -> ())
	local view = Link.State.view
	local bought = Rest.bought(view)
	if not bought and Heat.free(view) then
		return -- the forge never rests
	end
	local size, tall = 21 * s, math.max(44, 21 * s)
	local b = Button.bare(parent, at(0, (if bought then 4.4 else H.row) * size + 6, 0, tall), at(0, x, 0, y - tall), function()
		local now = Rest.bought(Link.State.view)
		api.toast(if now then `Hot Forge: no rest, and {H.skip.S}% S and {H.skip.SS}% SS on top` else words(Link.State.view), "plain")
	end, nil, "ui.tap")
	b.Name = "Flames"
	if bought then
		flame(b, size / 2, size, true, 1)
		local left = Page.loud(b, "number", 18 * s, clock(bought), C.goldPale, { Size = at(1, -size * 1.3, 0, size), Position = at(0, size * 1.3, 1, -size), Name = "Left" })
		Motion.each(b, function()
			local now = Rest.bought(Link.State.view)
			if not now then
				task.defer(changed)
				return false
			end
			left.Text = clock(now)
			return true
		end)
		return
	end
	local left = Heat.left(view)
	for i = 1, H.row do
		flame(b, (i - 0.5) * size, size, i <= left, i)
	end
	if left < H.row then
		Motion.each(b, function()
			if Heat.left(Link.State.view) == left then
				return true
			end
			task.defer(changed) -- the whole row is back
			return false
		end)
	end
end

-- the plate instead of the gold button while the forge rests, and above it the way on for Robux. done() = it is hot again
function Rest.rest(box: Frame, s: number, text: number, api: any, done: () -> ())
	local view = Link.State.view
	local plate = Button.ink(box, "", UDim2.fromScale(1, 1), UDim2.new(), function()
		api.toast(words(Link.State.view), "plain")
	end, { alpha = 0.92, sound = "ui.tap" })
	plate.Name = "Rest"
	local time = Page.loud(plate, "number", text * 1.12, "", C.goldPale, { Size = at(1, 0, 0, text * 1.16), Position = at(0, 0, 0.5, -text * 1.2), TextXAlignment = CENTER, Name = "Clock" })
	Page.loud(plate, "label", text * 0.72, "The forge rests", C.parchment, { Size = at(1, 0, 0, text * 0.8), Position = at(0, 0, 0.5, 0), TextXAlignment = CENTER })
	-- a line that fills until it is ready
	local track = Make.box(plate, at(1, -20, 0, 3), at(0, 10, 1, -8), { BackgroundColor3 = C.night, Name = "Track" })
	local line = Make.box(track, UDim2.fromScale(0, 1), nil, { BackgroundColor3 = C.gold, Name = "Line" })
	local before = -1
	local function tick(): boolean
		local wait = Rest.wait(Link.State.view)
		if wait <= 0 then
			task.defer(done)
			return false
		end
		if math.ceil(wait) ~= before then
			before = math.ceil(wait)
			time.Text = Fmt.time(before)
			line.Size = UDim2.fromScale(1 - math.clamp(wait / Heat.rest(Link.State.view), 0, 1), 1)
		end
		return true
	end
	if tick() then
		Motion.each(plate, tick)
	end
	local item = Content.shopItem[ITEM]
	if item and view.sale and view.sale[ITEM] then
		local on = Button.color(box, "", at(1, 0, 0, 44 * s), at(0, 0, 0, -51 * s), C.goldDeep, function()
			api.open("shop", ITEM)
		end)
		on.Name = "HotForge"
		local _, sub = Button.lines(on, "Keep forging", "", math.min(text * 0.78, 18 * s))
		Price.of(item, function(robux)
			if sub.Parent then
				sub.Text = Price.word(robux)
			end
		end)
	end
end

return Rest
