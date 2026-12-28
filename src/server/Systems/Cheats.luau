--!strict
-- Shortcuts for testing: only for the verified owner, even in Studio.
-- The TEST tab on the left edge of the screen has the useful ones (Controllers/Tester). All of them work from the
-- client command bar too: Actions.cheat("level", "7").
local LogService = game:GetService("LogService")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Config = require(Shared.Config)
local Content = require(Shared.Content)
local Access = require(script.Parent.Access)
local Levels = require(Shared.Rules.Levels)
local Loot = require(Shared.Rules.Loot)
local Power = require(Shared.Rules.Power)
local Rounds = require(Shared.Rules.Rounds)
local Parts = require(Shared.Rules.Parts)
local Shop = require(Shared.Rules.Shop)
local Blank = require(script.Parent.Blank)
local Friends = require(script.Parent.Friends)
local Library = require(script.Parent.Library)
local Pay = require(script.Parent.Pay)
local People = require(script.Parent.People)
local Profiles = require(script.Parent.Profiles)
local Runs = require(script.Parent.Runs)

type Person = People.Person

local function openTo(person: Person, n: number)
	local profile = person.profile
	profile.cleared = math.max(profile.cleared, math.floor(n) - 1)
	while Levels.cap(profile.rebirths) < n do
		profile.rebirths += 1
	end
	for i = 1, math.min(n - 1, #Content.openAreas) do
		local save = Pay.area(profile, Content.openAreas[i].id)
		save.open, save.colour, save.captain = true, 100, math.max(1, save.captain)
	end
	profile.stats.captains = math.max(1, profile.stats.captains or 0)
end

local function setPower(person: Person, power: number)
	person.profile.might = math.max(1, power * person.profile.might / math.max(1, person.steady))
end

local function copy(value: any): any
	if type(value) ~= "table" then
		return value
	end
	local out = {}
	for key, part in value do
		out[key] = copy(part)
	end
	return out
end

-- puts another save in place of this one
local function become(person: Person, save: any)
	Runs.leave(person)
	local profile = person.profile :: any
	table.clear(profile)
	for key, value in save do
		profile[key] = value
	end
end

local kept: { [Player]: any } = {} -- saves from before the check of the TEST tab

local DO: { [string]: (Person, string) -> () } = {
	-- opens every level up to this one, with the rebirths that takes
	level = function(person, value)
		openTo(person, tonumber(value) or 2)
	end,
	-- sets the power level
	power = function(person, value)
		setPower(person, tonumber(value) or 1000)
	end,
	stronger = function(person, value)
		setPower(person, person.steady * (tonumber(value) or 10))
	end,
	skills = function(person, value)
		for slot in person.profile.skills do
			person.profile.skills[slot] = math.max(1, math.floor(tonumber(value) or 1))
		end
	end,
	ink = function(person, value)
		Pay.ink(person.profile, tonumber(value) or 1000)
	end,
	torn = function(person, value)
		person.profile.torn += tonumber(value) or 20
	end,
	booklevel = function(person, value)
		person.profile.bookLevel = math.clamp(tonumber(value) or 1, 1, Config.Book.maxLevel)
	end,
	rebirths = function(person, value)
		person.profile.rebirths = tonumber(value) or 1
	end,
	book = function(person, id)
		if Content.book[id] then
			Pay.book(person.profile, id)
			person.profile.book = id
		end
	end,
	beast = function(person, id)
		if Content.beast[id] then
			person.profile.wild[id] = math.max(1, person.profile.wild[id] or 0)
			Library.giveBeast(person, id, "bright")
			Parts.each("repair", person.profile) -- gives it a rank
			person.profile.beast = id
		end
	end,
	ally = function(person, id)
		if Content.knight[id] then
			Library.giveAlly(person, id)
		end
	end,
	-- gives a pass or a pack from the shop, as if it had been bought
	own = function(person, id)
		local item = Content.shopItem[id]
		if item then
			Shop.give(person.profile, item)
		end
	end,
	-- opens every area up to and including this one and goes there
	area = function(person, id)
		for n, area in Content.openAreas do
			if area.id == id then
				openTo(person, n)
				Runs.enter(person, n)
			end
		end
	end,
	go = function(person, value)
		local n = math.max(1, math.floor(tonumber(value) or 1))
		openTo(person, n)
		Runs.enter(person, n)
	end,
	-- goes to a level, out of any fight. The grimoire alone suits it, so a beast can show what it adds
	visit = function(person, value)
		local n = math.max(1, math.floor(tonumber(value) or 1))
		Runs.quit(person)
		openTo(person, n)
		People.changed(person)
		setPower(person, Levels.get(n).base * 1.3 * (1 + Power.beastShare(person.profile)))
		Runs.enter(person, n)
	end,
	-- somebody far ahead at the first barrier of level 1. From there the speed run goes by itself
	race = function(person)
		Runs.quit(person)
		openTo(person, 6) -- further up it would take a rebirth, and its scene brings the player back to the lobby
		person.profile.settings.race, person.profile.settings.tutorial = nil, "done"
		People.changed(person)
		setPower(person, Rounds.get(9, 1).recommended)
		People.changed(person)
		Runs.enter(person, 1)
	end,
	-- every spell can be used again at once
	ready = function(person)
		local run = person.run :: Runs.Run?
		for _, fighter in if run then run.fight.fighters else {} :: any do
			table.clear(fighter.ready)
		end
	end,
	-- ten of everything that enemies drop, and a hot forge for it
	loot = function(person)
		(person.profile :: any).forgeRow, (person.profile :: any).forgeAt = 0, 0
		for _, item in Content.loot do
			Loot.add((person.profile :: any).loot, Loot.at(item.id, Levels.top(person.profile)), 10)
		end
	end,
	-- the last of the next seven daily gifts is ready to take, the one that brings a look to wear
	night = function(person)
		local profile = person.profile :: any
		profile.waves, profile.forges, profile.settings.tutorial = math.max(1, profile.waves), math.max(1, profile.forges), "done"
		profile.daily.n, profile.daily.last = profile.daily.n // 7 % 4 * 7 + 6, 0
	end,
	-- one more friend in the server, nobody again after the third
	friend = function(person)
		person.profile.waves, person.profile.settings.tutorial = math.max(1, person.profile.waves), "done"
		Friends.pretend(person)
	end,
	-- a new save: the first choices, the tutorial, everything from the start
	fresh = function(person)
		local save = Blank.new(os.time())
		save.stats.donated = person.profile.stats.donated -- real Robux: no new start takes them off the board
		become(person, save)
	end,
	-- the check of the TEST tab puts the player's own save aside and brings it back at the end
	keep = function(person)
		kept[person.player] = copy(person.profile)
	end,
	restore = function(person)
		local save = kept[person.player]
		if save then
			kept[person.player] = nil
			become(person, save)
		end
	end,
	-- errors and warnings of the server so far, for the same check
	report = function()
		local lines = {}
		for _, entry in LogService:GetLogHistory() do
			if #lines < 20 and (entry.messageType == Enum.MessageType.MessageError or entry.messageType == Enum.MessageType.MessageWarning) then
				table.insert(lines, (string.gsub(entry.message, "%s+", " ")))
			end
		end
		Workspace:SetAttribute("Saving", Profiles.mode)
		Workspace:SetAttribute("Report", table.concat(lines, "\n"))
	end,
	win = function(person)
		local run = person.run :: Runs.Run?
		if run then
			for _, foe in run.fight.foes do
				foe.hp = math.min(foe.hp, 1)
			end
		end
	end,
}

local Cheats = {}

function Cheats.run(person: Person, name: string, value: string?)
	if not Access.owner(person.player) then
		return
	end
	local id = string.lower(name)
	local fn = DO[id]
	if fn then
		fn(person, value or "")
		if not RunService:IsStudio() and id ~= "fresh" then
			person.profile.stats.tested = 1 -- retained for older saves and diagnostics
		end
		People.changed(person, true)
	end
end

return Cheats
