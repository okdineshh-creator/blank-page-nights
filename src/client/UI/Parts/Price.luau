--!strict
-- What a thing costs in Robux: our own price at once, then the one Roblox reports for this player.
local MarketplaceService = game:GetService("MarketplaceService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Fmt = require(Shared:WaitForChild("Util"):WaitForChild("Fmt"))

local Price = {}

local KEEP = 300 -- seconds a price is trusted
local ROBUX = utf8.char(0xE002) -- Roblox draws its own sign for this letter
local known: { [string]: { robux: number, at: number } } = {}

-- the sign of Roblox and the number
function Price.word(robux: number): string
	return `{ROBUX} {Fmt.number(robux)}`
end

-- item = a row of Content.shop. fn gets the number once or twice
function Price.of(item: any, fn: (number) -> ())
	local old = known[item.id]
	fn(if old then old.robux else item.price)
	if (item.productId or 0) == 0 or (old and os.clock() - old.at < KEEP) then
		return
	end
	task.spawn(function()
		local ok, info = pcall(function(): any
			return MarketplaceService:GetProductInfoAsync(item.productId, if item.kind == "pass" then Enum.InfoType.GamePass else Enum.InfoType.Product)
		end)
		local robux = if ok and type(info) == "table" then info.PriceInRobux else nil
		if type(robux) == "number" then
			known[item.id] = { robux = robux, at = os.clock() }
			fn(robux)
		end
	end)
end

return Price
