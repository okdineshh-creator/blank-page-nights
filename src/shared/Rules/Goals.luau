--!strict
-- The one line that says what to do next. Five words at most.
-- go: what tapping it does: "clan", "bind", "area:<id>", "rebirth", "library", "book", "fight"
local Config = require(script.Parent.Parent.Config)
local Content = require(script.Parent.Parent.Content)
local Economy = require(script.Parent.Economy)
local Power = require(script.Parent.Power)

local Goals = {}

export type Goal = { text: string, share: number, go: string }

function Goals.next(profile: any): Goal
	if profile.book == "" then
		return { text = "Touch the blank page", share = 0, go = "bind" }
	end
	if profile.clan == "" then
		return { text = "Choose your clan", share = 0, go = "clan" }
	end
	if Economy.canRebirth(profile) then
		return { text = "Rebirth is ready", share = 1, go = "rebirth" }
	end
	if profile.torn >= Config.Vessel.pages and #Goals.wildBeaten(profile) > 0 then
		return { text = "Fill the vessel", share = 1, go = "library" }
	end
	local power = Power.of(profile)
	for _, area in Content.openAreas do
		local save = profile.areas[area.id]
		if not save or not save.open then
			if power >= area.base * 0.6 then
				return { text = `Break into {area.name}`, share = math.min(1, power / area.base), go = "area:" .. area.id }
			end
			return { text = `Reach power {Goals.short(area.base * 0.6)}`, share = math.min(1, power / (area.base * 0.6)), go = "fight" }
		elseif save.captain == 0 then
			local captain = ""
			for _, round in area.rounds do
				if round.kind == "captain" then
					captain = Content.boss[round.boss :: string].name
				end
			end
			return { text = `Beat {captain}`, share = save.colour / 100, go = "area:" .. area.id }
		end
	end
	return { text = `Reach level {Config.Level.rebirth}`, share = profile.level / Config.Level.rebirth, go = "fight" }
end

function Goals.wildBeaten(profile: any): { string }
	local out = {}
	for id, n in profile.wild do
		if n > 0 then
			table.insert(out, id)
		end
	end
	return out
end

function Goals.short(n: number): string
	return require(script.Parent.Parent.Util.Fmt).number(n)
end

return Goals
