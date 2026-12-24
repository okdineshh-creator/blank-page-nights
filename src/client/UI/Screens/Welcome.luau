--!strict
-- Welcome back: what your squad earned while you were away, and the button that takes it.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Theme = require(Shared:WaitForChild("Theme"))
local Boosts = require(Shared:WaitForChild("Rules"):WaitForChild("Boosts"))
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

local C = Theme.Color
local at = Fit.at
local MIDDLE = Vector2.new(0.5, 0.5)

local Welcome = {}

local function away(seconds: number): string
	local hours, minutes = seconds // 3600, seconds % 3600 // 60
	return if hours == 0 then `{minutes} minutes` elseif minutes == 0 then `{hours} hours` else `{hours} h {minutes} min`
end

function Welcome.build(spread: any, clean: any, api: any)
	local view = Link.State and Link.State.view
	local pay = view and view.offline
	if not pay then
		return
	end
	local pad, roomy = Page.pad, spread.roomy
	local w, h = spread.w - 2 * pad, spread.h - 2 * pad

	-- left: the night you slept through
	local tall = h * (if roomy then 0.72 else 0.68)
	local panel = Page.picture(spread.left, roomy, w, tall, { deep = C.night, main = C.gold }, "Welcome back", `You were away for {away(pay.seconds)}`)
	local size = tall * 0.62
	local sky = Make.box(panel, at(0, size, 0, size), UDim2.fromScale(0.64, 0.4), { AnchorPoint = MIDDLE, BackgroundColor3 = C.night, Name = "Sky" })
	Make.round(sky)
	Make.stroke(sky, C.gold, 2)
	local moon = Icon.draw(sky, "moon", size * 0.62, C.goldPale, C.night)
	moon.AnchorPoint, moon.Position = MIDDLE, UDim2.fromScale(0.5, 0.5)
	Motion.sway(moon, 2.4, { Position = at(0.5, 0, 0.5, -4) })
	for i, spot in { { 0.12, 0.3, 9 }, { 0.3, 0.16, 13 }, { 0.42, 0.44, 8 }, { 0.9, 0.2, 10 } } do
		local star = Plate.gem(panel, UDim2.fromScale(spot[1], spot[2]), spot[3] * (if roomy then 1.5 else 1), C.goldPale)
		Motion.sway(star, 0.9 + i * 0.3, { BackgroundTransparency = 0.7 })
	end
	local hours = if Boosts.perk(view, "longSleep") then Config.Offline.longHours else Config.Offline.hours
	Make.text(spread.left, "body", if roomy then 24 else 17, `Your squad kept fighting. They work for up to {hours} hours while you rest.`, C.textOnPage, {
		Size = at(0, w, 0, h - tall - 10), Position = at(0, pad, 0, pad + tall + 8), TextWrapped = true,
	})

	-- right: what they earned
	local page = spread.right
	local title = if roomy then 44 else 30
	Page.title(page, "While you were away", pad, pad, title, w)
	local buttonH = if roomy then 74 else 54
	local top = pad + title + (if roomy then 24 else 12)
	local gap = if roomy then 16 else 9
	local rowH = (h + pad - top - buttonH - 2 * gap) / 2
	for i, line in { { icon = "ink", word = "Ink", count = pay.ink }, { icon = "power", word = "Power", count = pay.power or 0 } } do
		local plate = Plate.ink(page, at(0, w, 0, rowH), at(0, pad, 0, top + (i - 1) * (rowH + gap)), { alpha = 1, inset = 4, gem = 8 })
		local gem = rowH * 0.72
		local spot = at(0, rowH * 0.62, 0.5, 0)
		Plate.gem(plate, spot, gem, C.gold)
		Plate.gem(plate, spot, gem * 0.86, C.night)
		local sign = Icon.draw(plate, line.icon, gem * 0.42, C.goldPale, C.night)
		sign.AnchorPoint, sign.Position = MIDDLE, spot
		local big = rowH * 0.46
		local x = rowH * 1.22
		local number = Make.text(plate, "number", big, "+0", C.goldPale, { Size = at(1, -x, 0, big), Position = at(0, x, 0.5, -big * 0.72) })
		Make.text(plate, "label", big * 0.5, line.word, C.textOnInk, { Size = at(1, -x, 0, big * 0.55), Position = at(0, x + 1, 0.5, big * 0.36) })
		Motion.roll(number, 0, function(n)
			return "+" .. Fmt.number(n)
		end)
		task.delay(0.25 + i * 0.15, function()
			if number.Parent then
				Motion.roll(number, line.count, function(n)
					return "+" .. Fmt.number(n)
				end, 1.1)
			end
		end)
	end
	local taken = false
	Button.gold(page, "Take it", at(0, w, 0, buttonH), at(0, pad, 0, h + pad - buttonH), function()
		if not taken then
			taken = true
			Link.call(Link.Actions, "claimOffline")
			api.close()
		end
	end, { text = if roomy then 36 else 26, sound = "ui.take" })
end

return Welcome
