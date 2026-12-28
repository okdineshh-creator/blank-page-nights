--!strict
-- When the leaderboards change: every five minutes, on the full five minutes of Roblox's clock and so in all servers at the
-- same moment. now = what Workspace:GetServerTimeNow() says.
local Config = require(script.Parent.Parent.Config)
local Fmt = require(script.Parent.Parent.Util.Fmt)

local Turns = {}

-- the moment of the next lists
function Turns.next(now: number): number
	return (now // Config.Boards.every + 1) * Config.Boards.every
end

-- "New list in 3:12"
function Turns.words(now: number): string
	return `New list in {Fmt.time(math.ceil(Turns.next(now) - now))}`
end

return Turns
