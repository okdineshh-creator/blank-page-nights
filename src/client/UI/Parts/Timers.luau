--!strict
-- The two clocks the shop winds up. "power" is the player's own and only runs inside an area, "party" runs for everybody
-- in this server. The server sends the numbers now and then, this counts along in between.
local Workspace = game:GetService("Workspace")
local Link = require(script.Parent.Link)

local Timers = {}

local left, at, running = 0, os.clock(), false

local function settle(inArea: boolean)
	local now = os.clock()
	if running then
		left = math.max(0, left - (now - at))
	end
	at, running = now, inArea
end

local State, Run = Link.State, Link.Run
if State then
	local function read(view: any)
		settle(running)
		left = if view.timers then view.timers.power or 0 else 0
	end
	State.on("timers", read)
	State.ready(read)
end
if Run then
	running = Run.area ~= nil
	Run.on("enter", function()
		settle(true)
	end)
	Run.on("leave", function()
		settle(false)
	end)
end

-- seconds
function Timers.left(clock: string): number
	if clock == "party" then
		local ends = Workspace:GetAttribute("PartyEnds")
		return if Timers.host() and type(ends) == "number" then math.max(0, ends - Workspace:GetServerTimeNow()) else 0
	end
	settle(running)
	return left
end

-- who started the party in this server
function Timers.host(): string?
	local name = Workspace:GetAttribute("PartyBy")
	return if type(name) == "string" then name else nil
end

return Timers
