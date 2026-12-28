--!strict
-- Rules that live in their own files and plug into the core by name: loot, the forge, the training yard, the lost
-- chapters, the bond, the daily rewards, gifts. Each may have fresh() and repair(profile) for the save and boost(profile, b) for the numbers. All optional.
local NAMES = { "Loot", "Forge", "Yard", "Chapters", "Bond", "Daily", "Gifts" }

local Parts = {}
local found: { [string]: any }? = nil

-- Loaded at the first call, not at the top: some of them need Boosts and Economy, which need this file.
local function all(): { [string]: any }
	if found then
		return found
	end
	local out: { [string]: any } = {}
	for _, name in NAMES do
		local module = script.Parent:FindFirstChild(name)
		if module and module:IsA("ModuleScript") then
			out[name] = (require :: any)(module)
		end
	end
	found = out
	return out
end

-- The function of one part, or nil: Parts.fn("Loot", "beastShare")
function Parts.fn(name: string, what: string): ((...any) -> ...any)?
	local part = all()[name]
	return if part then part[what] else nil
end

-- Calls part.what(...) for every part that has it, always in the same order.
function Parts.each(what: string, ...: any)
	for _, name in NAMES do
		local fn = Parts.fn(name, what)
		if fn then
			fn(...)
		end
	end
end

-- The fresh save keys of all parts together.
function Parts.fresh(): { [string]: any }
	local out: { [string]: any } = {}
	for _, name in NAMES do
		local fn = Parts.fn(name, "fresh")
		if fn then
			for key, value in fn() do
				out[key] = value
			end
		end
	end
	return out
end

return Parts
