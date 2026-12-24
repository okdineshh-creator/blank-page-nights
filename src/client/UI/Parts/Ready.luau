--!strict
-- What the player can do right now, for the gold marks on buttons and tabs. One place, so every screen agrees.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Content = require(Shared:WaitForChild("Content"))
local Rules = Shared:WaitForChild("Rules")
local Boosts = require(Rules:WaitForChild("Boosts"))
local Forge = require(Rules:WaitForChild("Forge"))
local Mix = require(Rules:WaitForChild("Mix"))
local Odds = require(Rules:WaitForChild("Odds"))
local Skills = require(Rules:WaitForChild("Skills"))

local Ready = {}

-- enough loot to fill the forge or for a grimoire you do not have, and enough for a power-up
local function forge(view: any): (boolean, boolean)
	local made, power = Mix.ready(view), false
	for _, recipe in Content.recipes do
		if recipe.kind == "power" then
			power = power or Forge.can(view, recipe.id)
		elseif recipe.book and not view.books[recipe.book] then
			made = made or Forge.can(view, recipe.id)
		end
	end
	return made, power
end

function Ready.of(view: any): { [string]: boolean }
	if not view then
		return {}
	end
	local ready = {
		book = view.book ~= "" and view.bookLevel < Config.Book.maxLevel and view.ink >= view.bookPrice,
		altar = view.book ~= "" and view.ink >= view.rollPrice,
		library = view.torn >= Config.Vessel.pages and Odds.canOpen(view),
		rebirth = view.canRebirth == true,
		welcome = view.offline ~= nil,
	}
	local allies, slots = 0, 0
	for _ in view.allies do
		allies += 1
	end
	for _, id in view.squad do
		slots += if id ~= "" then 1 else 0
	end
	ready.allies = slots < math.min(allies, Boosts.allySlots(view))
	ready.beasts = next(view.beasts) ~= nil and view.beast == ""
	if view.loot then
		ready.forge, ready.power = forge(view)
	end
	-- the next step for the beast at your side, or the next level of the grimoire
	ready.enhance = ready.book or (view.beasts[view.beast] ~= nil and Forge.starCost(view, view.beast) ~= nil)
	for slot in view.skills or {} do
		ready.skills = ready.skills or view.ink >= Skills.price(view, slot)
	end
	return ready
end

-- true when something is for sale to this player, or already bought
function Ready.shop(view: any): boolean
	return view ~= nil and (next(view.sale or {}) ~= nil or next(view.owned or {}) ~= nil)
end

-- true once the auto switch has been earned
function Ready.auto(view: any): boolean
	local beaten = 0
	for _, save in (if view then view.areas else {}) :: any do
		beaten += if save.captain > 0 then 1 else 0
	end
	return beaten >= Config.Auto.unlockCaptains
end

return Ready
