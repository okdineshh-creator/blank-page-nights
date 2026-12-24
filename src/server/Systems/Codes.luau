--!strict
-- Gift codes. This list never leaves the server. A gift is worth a number of waves in the best area,
-- so it is never too small later and never too big early.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Config = require(Shared.Config)
local Economy = require(Shared.Rules.Economy)
local Fmt = require(Shared.Util.Fmt)
local Flags = require(script.Parent.Flags)
local Link = require(script.Parent.Link)
local Pay = require(script.Parent.Pay)
local People = require(script.Parent.People)
local Profiles = require(script.Parent.Profiles)

-- code (capital letters) = { waves of ink, last day it works as year, month, day }
local LIST: { [string]: { waves: number, untilDay: { number }? } } = {
	BLANKPAGE = { waves = 20 },
	FIRSTINK = { waves = 15 },
	LANTERNS = { waves = 15 },
}

local Codes = {}

function Codes.redeem(person: People.Person, text: string)
	local profile, player = person.profile, person.player
	if not Flags.on("codes") or profile.book == "" then
		return
	end
	local code = string.upper((string.gsub(text, "%s", "")))
	local gift = LIST[code]
	local last = gift and gift.untilDay
	if not gift or (last and os.time() > os.time({ year = last[1], month = last[2], day = last[3], hour = 23 })) then
		Link.toast(player, "That code does not work", "bad")
		return
	elseif profile.codes[code] then
		Link.toast(player, "You already used that code", "bad")
		return
	end
	profile.codes[code] = true
	local ink = Pay.ink(profile, Economy.rollPrice(profile) / Config.Altar.waves * gift.waves)
	People.changed(person)
	Profiles.soon(player)
	Link.toast(player, `+{Fmt.number(ink)} ink`, "good")
end

return Codes
