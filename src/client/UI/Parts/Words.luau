--!strict
-- What attacks and boosts do, and how small the chance of a devil is, in a few plain words.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Forge = require(Shared:WaitForChild("Rules"):WaitForChild("Forge"))
local Odds = require(Shared:WaitForChild("Rules"):WaitForChild("Odds"))
local Chance = require(Shared:WaitForChild("Util"):WaitForChild("Chance"))
local Fmt = require(Shared:WaitForChild("Util"):WaitForChild("Fmt"))

local Words = {}

local SHAPE = {
	bolt = "One fast shot", burst = "Hits all around", fan = "A wide blast", ring = "A ring that grows", line = "Cuts a long line",
	rain = "Falls from above", zone = "A pool that hurts", chain = "Jumps between them", orbit = "Circles around you", sweep = "Sweeps all around",
	charge = "Runs right through", flood = "Covers the ground",
}

function Words.shape(attack: any): string
	if attack.shape == "bolt" and (attack.count or 1) > 1 then
		return `{attack.count} quick shots`
	elseif (attack.stun or 0) > 0 then
		return "Hits and stuns"
	elseif (attack.push or 0) < 0 then
		return "Pulls them in"
	elseif (attack.push or 0) > 0 then
		return "Pushes them back"
	elseif (attack.slow or 0) > 0 then
		return "Hits and slows"
	end
	return (SHAPE :: any)[attack.shape] or "Hits hard"
end

-- the sign and the words of a boost: a clan's, a knight's or all of yours together
local BOOST: { [string]: { icon: string, plus: string, words: string } } = {
	damage = { icon = "damage", plus = "+", words = "damage" }, ink = { icon = "ink", plus = "+", words = "ink" },
	gain = { icon = "up", plus = "+", words = "power gain" }, health = { icon = "health", plus = "+", words = "health" },
	speed = { icon = "hourglass", plus = "", words = "shorter waits" }, luck = { icon = "luck", plus = "+", words = "luck" },
	torn = { icon = "page", plus = "+", words = "torn pages" }, ultimate = { icon = "burst", plus = "", words = "sooner ultimate" },
}

-- returns the number, the words and the name of the sign: "+7.5%", "torn pages", "page"
function Words.boost(stat: string, amount: number): (string, string, string)
	local b = BOOST[stat] or BOOST.damage
	return b.plus .. Fmt.percent(math.floor(amount * 1000 + 0.5) / 1000), b.words, b.icon
end

-- The chance of a devil for one forge: "0.01%" and "1 in 10,000". ink = with Devil Ink, the only thing that moves it
function Words.devil(ink: boolean): (string, string)
	local words = string.split(Chance(Forge.devil(ink) / Odds.Total), ", ")
	return words[1], words[2]
end

return Words
