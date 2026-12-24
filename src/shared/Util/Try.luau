--!strict
-- Loads a module that may be missing or broken, so one bad file never stops the rest of the game.
local Try = {}

local said: { [string]: boolean } = {}

-- Try.load(folder, "Rigs") -> the module, or nil
function Try.load(parent: Instance?, name: string): any
	local module = parent and parent:FindFirstChild(name)
	if not module or not module:IsA("ModuleScript") then
		return nil
	end
	local ok, value = pcall(require :: any, module)
	if ok then
		return value
	end
	if not said[name] then
		said[name] = true
		warn(`[Blank Page Nights] {module:GetFullName()} did not load: {value}`)
	end
	return nil
end

return Try
