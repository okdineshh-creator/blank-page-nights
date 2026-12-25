--!strict
-- The fire of the forge. It lasts for a few beasts in a row, one small flame for each, and then the forge rests. Until it is
-- hot again the gold button is a dark plate that counts the time down. Who does not want to wait can go on for Robux: the
-- button leads to the page in the shop that says exactly what that does.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Content = require(Shared:WaitForChild("Content"))
local Grind = require(Shared:WaitForChild("Content"):WaitForChild("Grind"))
local Theme = require(Shared:WaitForChild("Theme"))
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

local C = Theme.Color
local at = Fit.at
local MIDDLE = Vector2.new(0.5, 0.5)
local ITEM = "forgeOn" -- its name in the shop

local Rest = {}

local MOST, SECONDS = (Grind.Forge :: any).row or 3, (Grind.Forge :: any).rest or 2400 -- beasts in a row, and then the rest

local function now(): number
	return workspace:GetServerTimeNow()
end

-- Robux took the limit away for a while (or for ever, -1)
local function free(view: any): boolean
	return view.forgeFree ~= nil and (view.forgeFree < 0 or view.forgeFree > now())
end
-- seconds until the forge is hot again. 0 = it is
function Rest.wait(view: any): number
	return if free(view) or (view.forgeLeft or MOST) > 0 then 0 else math.max(0, (view.forgeAt or 0) - now())
end
-- the beasts it still makes. nil = no limit
function Rest.left(view: any): number?
	if free(view) or view.forgeLeft == nil then
		return nil
	end
	return if view.forgeLeft == 0 and Rest.wait(view) <= 0 then MOST else view.forgeLeft
end

local function explain(api: any)
	api.toast(`{MOST} beasts in a row, then the forge rests {SECONDS // 60} minutes`, "plain")
end

-- the flames that still burn, as a row that begins at x and stands on y. A tap says what they mean
function Rest.flames(parent: Instance, view: any, s: number, x: number, y: number, api: any): TextButton?
	local left = Rest.left(view)
	if not left then
		return nil -- no limit for this player
	end
	local size = 21 * s
	local b = Button.bare(parent, at(0, MOST * size + 6, 0, math.max(44, size)), at(0, x, 0, y - math.max(44, size)), function()
		explain(api)
	end, nil, "ui.tap")
	b.Name = "Flames"
	for i = 1, MOST do
		local on = i <= left
		local spot = at(0, (i - 0.5) * size, 1, -size / 2)
		Plate.gem(b, spot, size * 1.16, C.ink, { BackgroundTransparency = 0.25 })
		local fire = Content.element.fire
		local flame = Icon.draw(b, "fire", size * 0.8, if on then fire.main else C.textQuiet, C.ink, if on then fire.light else C.textQuiet)
		flame.AnchorPoint, flame.Position, flame.Name = MIDDLE, spot, if on then "Lit" else "Out"
		if on and Motion.idle() then
			Motion.each(flame, function(_, t)
				flame.Rotation = math.sin(t * 3 + i * 1.7) * 5
			end)
		end
	end
	return b
end

-- the plate instead of the gold button while the forge rests, and above it the way on for Robux. done() = it is hot again
function Rest.rest(box: Frame, view: any, text: number, api: any, done: () -> ())
	local plate = Button.ink(box, "", UDim2.fromScale(1, 1), UDim2.new(), function()
		explain(api)
	end, { alpha = 0.92, sound = "ui.tap" })
	plate.Name = "Rest"
	local clock = Page.loud(plate, "number", text * 1.24, "", C.goldPale, { Size = at(1, 0, 0, text * 1.3), Position = at(0, 0, 0.5, -text * 1.16), TextXAlignment = Enum.TextXAlignment.Center, Name = "Clock" })
	Page.loud(plate, "label", text * 0.72, "The forge rests", C.parchment, { Size = at(1, 0, 0, text * 0.8), Position = at(0, 0, 0.5, text * 0.24), TextXAlignment = Enum.TextXAlignment.Center })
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
			clock.Text = Fmt.time(before)
			line.Size = UDim2.fromScale(1 - math.clamp(wait / SECONDS, 0, 1), 1)
		end
		return true
	end
	if tick() then
		Motion.each(plate, tick)
	end
	local item = Content.shopItem[ITEM]
	if item and view.sale and view.sale[ITEM] then
		local high = text * 2
		local on = Button.color(box, "", at(1, 0, 0, high), at(0, 0, 0, -high - 8), C.goldDeep, function()
			api.open("shop", ITEM)
		end)
		on.Name = "ForgeOn"
		local _, sub = Button.lines(on, "Keep forging", "", text * 0.78)
		Price.of(item, function(robux)
			if sub.Parent then
				sub.Text = Price.word(robux)
			end
		end)
	end
end

return Rest
