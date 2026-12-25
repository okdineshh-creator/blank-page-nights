--!strict
-- The speed run: a small clock at the top with the waves won so far. Nothing here stops anybody, and the Home button of the
-- screen goes home at once. It comes when a race begins and leaves when a round is a fight again.
local Workspace = game:GetService("Workspace")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Theme = require(Shared:WaitForChild("Theme"))
local Parts = script.Parent.Parent.Parts
local Fit = require(Parts.Fit)
local Link = require(Parts.Link)
local Make = require(Parts.Make)
local Motion = require(Parts.Motion)
local Plate = require(Parts.Plate)
local Guide = require(script.Parent.Guide)

local C = Theme.Color
local at = Fit.at
local CENTER = Enum.TextXAlignment.Center

local Race = {}

local function clock(seconds: number): string
	local s = math.max(0, seconds)
	return string.format("%d:%04.1f", s // 60, s % 60)
end

function Race.build(clean: any, _: any): ScreenGui
	local gui = clean:add(Fit.layer("Race", Theme.Layer.bossBar + 1))
	local Run = Link.Run
	if not Run then
		return gui
	end
	local strip: Frame? = nil
	local waves: TextLabel? = nil
	local shown = 0

	local function hide()
		local old = strip
		strip, waves = nil, nil
		if old then
			Motion.to(old, "leave", { Position = old.Position - at(0, 0, 0, 170) }).Completed:Once(function()
				old:Destroy()
			end)
		end
	end
	local function show()
		local w, h = Fit.pick(214, 220, 244), Fit.pick(42, 44, 48)
		local place = at(0.5, 0, 0, math.max(70, Guide.bottom() + 5)) -- where the choice at a wall stands otherwise
		local box = Make.box(gui, at(0, w, 0, h), place - at(0, 0, 0, 170), { AnchorPoint = Vector2.new(0.5, 0), Name = "Race" })
		strip = box
		local plate = Plate.ink(box, at(0, w, 0, h), nil, { inset = 3, gem = 6, alpha = 0.9 })
		local time = Make.text(plate, "number", h * 0.62, "", C.goldPale, { Size = at(0.52, 0, 1, 0), Position = at(0, 0, 0, 0), TextXAlignment = CENTER, ZIndex = 3 })
		waves = Make.text(plate, "number", h * 0.44, "", C.white, { Size = at(0.48, -8, 1, 0), Position = at(0.52, 0, 0, 0), TextXAlignment = CENTER, ZIndex = 3 })
		Motion.to(box, "normal", { Position = place })
		Motion.each(box, function()
			local race = Run.race
			if race and strip == box then
				time.Text = clock(Workspace:GetServerTimeNow() - race.from)
			end
		end)
	end
	local function update(e: any)
		local race = e.race
		if not race then
			hide()
			return
		elseif not strip then
			shown = race.waves
			show()
		end
		local label = waves
		if label then
			label.Text = if race.waves == 1 then "1 wave" else `{race.waves} waves`
			if race.waves > shown then
				shown = race.waves
				Motion.beat(label, 1.3)
			end
		end
	end
	for _, event in { "gate", "round" } do
		clean:add(Run.on(event, update))
	end
	for _, event in { "leave", "over", "down" } do
		clean:add(Run.on(event, hide))
	end
	return gui
end

return Race
