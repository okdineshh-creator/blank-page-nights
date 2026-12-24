--!strict
-- What the player can do right now, for the gold marks on buttons and tabs. One place, so every screen agrees.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Boosts = require(Shared:WaitForChild("Rules"):WaitForChild("Boosts"))

local Ready = {}

function Ready.of(view: any): { [string]: boolean }
	if not view then
		return {}
	end
	local met = false
	for _, n in view.wild do
		met = met or n > 0
	end
	local ready = {
		book = view.book ~= "" and view.bookLevel < Config.Book.maxLevel and view.ink >= view.bookPrice,
		altar = view.book ~= "" and view.ink >= view.rollPrice,
		library = view.torn >= Config.Vessel.pages and met,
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
