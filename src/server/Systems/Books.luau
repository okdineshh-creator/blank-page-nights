--!strict
-- Grimoires: the free first one, the altar, wearing one, and book levels.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Config = require(Shared.Config)
local Content = require(Shared.Content)
local Economy = require(Shared.Rules.Economy)
local Goals = require(Shared.Rules.Goals)
local Odds = require(Shared.Rules.Odds)
local Flags = require(script.Parent.Flags)
local Link = require(script.Parent.Link)
local Pay = require(script.Parent.Pay)
local People = require(script.Parent.People)
local Profiles = require(script.Parent.Profiles)

type Person = People.Person

local Books = {}

-- The one free book: the player picks the magic, luck picks common or uncommon.
function Books.choose(person: Person, element: string)
	local profile = person.profile
	if profile.book ~= "" or not table.find(Config.Starter.elements, element) then
		return
	end
	local rarity = if Pay.rng() < Config.Starter.uncommon then "uncommon" else "common"
	for _, book in Content.books do
		if book.starter and book.element == element and book.rarity == rarity then
			local item = Pay.book(profile, book.id)
			People.changed(person, true)
			Profiles.soon(person.player)
			if not (Flags.on("opening") and Goals.opening(profile)) then -- else the first fight shows it off
				Link.send(person.player, "Reveal", { source = "starter", items = { item } })
			end
			return
		end
	end
end

function Books.equip(person: Person, id: string)
	if person.profile.books[id] and person.profile.book ~= id then
		person.profile.book = id
		People.changed(person)
	end
end

function Books.upgrade(person: Person)
	local profile = person.profile
	local price = Economy.bookPrice(profile.bookLevel)
	if profile.book ~= "" and profile.bookLevel < Config.Book.maxLevel and profile.ink >= price then
		profile.ink -= price
		profile.bookLevel += 1
		People.changed(person)
	end
end

function Books.roll(person: Person, times: number)
	local profile = person.profile
	if (times ~= 1 and times ~= 10) or profile.book == "" then
		return
	elseif not Flags.on("altar") then
		Link.toast(person.player, "The altar is resting", "bad")
		return
	end
	local price = Economy.rollPrice(profile) * times
	if profile.ink < price then
		Link.toast(person.player, "Not enough ink", "bad")
		return
	end
	profile.ink -= price
	local items = {}
	for i = 1, times do
		items[i] = Pay.book(profile, Odds.rollBook(profile.bookPity, person.boosts.luck, Pay.rng))
	end
	Pay.count(profile, "rolls", times)
	People.changed(person)
	Profiles.soon(person.player)
	Link.send(person.player, "Reveal", { source = "altar", items = items })
end

return Books
