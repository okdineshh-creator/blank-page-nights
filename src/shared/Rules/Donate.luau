--!strict
-- Donations: Robux a player gives without getting anything for it. Roblox only sells things at a fixed price, so every
-- amount is a product of its own, named "Donation 50", and an amount without one is paid with up to four of them.
local Config = require(script.Parent.Parent.Config)

local Donate = {}

-- "Donation 50" is 50. Every other name is no donation
function Donate.named(name: any): number?
	local n = if type(name) == "string" then tonumber(string.match(name, "^Donation (%d+)$")) else nil
	return if n and n >= 1 and n <= Config.Donate.most then n else nil
end

-- The fewest payments that add up to a wish, biggest first, or nothing if there is no way.
-- have = every amount there is a product for, biggest first
function Donate.split(wish: number, have: { number }): { number }?
	local function find(rest: number, from: number, left: number): { number }?
		for i = from, #have do
			local n = have[i]
			if n * left < rest then
				return nil -- all that follow are smaller still
			elseif n == rest then
				return { n }
			elseif n < rest and left > 1 then
				local more = find(rest - n, i, left - 1)
				if more then
					table.insert(more, 1, n)
					return more
				end
			end
		end
		return nil
	end
	for windows = 1, Config.Donate.windows do
		local parts = find(wish, 1, windows)
		if parts then
			return parts
		end
	end
	return nil
end

-- The most that can be given in one go.
function Donate.most(have: { number }): number
	return if have[1] then math.min(Config.Donate.most, have[1] * Config.Donate.windows) else 0
end

-- The closest amounts that work, below and above a wish that does not.
function Donate.near(wish: number, have: { number }): (number?, number?)
	local least, most = Config.Donate.least, Donate.most(have)
	local function look(from: number, to: number, step: number): number?
		for n = from, to, step do
			if Donate.split(n, have) then
				return n
			end
		end
		return nil
	end
	local start = math.clamp(wish, least, math.max(least, most))
	return look(start, math.max(least, start - Config.Donate.near), -1), look(start, math.min(most, start + Config.Donate.near), 1)
end

-- What one payment adds to the board. Members of Roblox Plus pay a little less for the same amount, which still counts in full.
-- Whoever paid much less, because Roblox made it cheaper in their country, stands there with what they paid.
function Donate.counted(amount: number, paid: number): number
	return if paid >= amount * Config.Donate.full then amount else paid
end

return Donate
