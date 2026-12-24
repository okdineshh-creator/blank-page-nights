--!strict
-- Everyone playing right now: their save, worked-out numbers and what only lasts for this visit.
-- Call People.changed(person) after touching a profile: numbers, fight, looks and screen all follow.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Boosts = require(Shared.Rules.Boosts)
local Content = require(Shared.Content)
local Power = require(Shared.Rules.Power)
local Types = require(Shared.Types)
local Fight = require(script.Parent.Fight)

export type Person = {
	player: Player,
	profile: Types.Profile,
	boosts: Boosts.Boosts,
	stats: Fight.Stats,
	steady: number, -- power without a bought boost that runs out
	friends: number,
	joined: number, -- os.clock when they came in
	ready: boolean, -- their screen has asked for the first view
	auto: boolean,
	offline: { seconds: number, ink: number, xp: number }?,
	topRank: boolean,
	run: any?, -- Runs.Run, or nil in the square
	lastClear: number,
}

local People = {}
People.party = false -- somebody's XP Party is on in this server
local list: { [Player]: Person } = {}
local listeners: { (Person, boolean) -> () } = {}

function People.numbers(profile: Types.Profile, friends: number): (Boosts.Boosts, Fight.Stats)
	local b = Boosts.of(profile, friends, People.party)
	local second, secondShare = Power.secondBeast(profile)
	local book = if profile.book ~= "" then profile.book else "matchbook"
	return b, {
		book = Power.book(profile, b), power = Power.of(profile, b), health = math.max(1, Power.health(profile, b)), level = profile.level,
		spells = Content.spellsOf(book), beast = if profile.beast ~= "" then profile.beast else nil, share = Power.beastShare(profile),
		second = second, secondShare = secondShare, speed = b.speed, ultimate = b.ultimate,
	}
end

function People.add(player: Player, profile: Types.Profile): Person
	local boosts, stats = People.numbers(profile, 0)
	local person: Person = {
		player = player, profile = profile, boosts = boosts, stats = stats, steady = Power.steady(profile, boosts), friends = 0, joined = os.clock(), ready = false,
		auto = false, offline = nil, topRank = false, run = nil, lastClear = 0,
	}
	list[player] = person
	return person
end

function People.remove(player: Player)
	list[player] = nil
end

function People.get(player: Player): Person?
	return list[player]
end

function People.all(): { [Player]: Person }
	return list
end

function People.count(): number
	local n = 0
	for _ in list do
		n += 1
	end
	return n
end

-- fn(person, fill): fill = health goes back to full, for example after a level up
function People.onChange(fn: (Person, boolean) -> ())
	table.insert(listeners, fn)
end

function People.changed(person: Person, fill: boolean?)
	person.boosts, person.stats = People.numbers(person.profile, person.friends)
	person.steady = Power.steady(person.profile, person.boosts)
	if person.profile.book ~= "" then
		person.profile.powerBest = math.max(person.profile.powerBest, person.steady)
	end
	for _, fn in listeners do
		fn(person, fill == true)
	end
end

return People
