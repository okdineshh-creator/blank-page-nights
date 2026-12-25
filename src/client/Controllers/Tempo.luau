--!strict
-- How fast the fight runs on this phone. Only the lessons of the very first fight slow it down (server Systems/Lessons): then
-- enemies, bodies, effects and the marks on the ground all move at the same share of real time, here and on the server.
local Workspace = game:GetService("Workspace")

local Tempo = {
	rate = 1, -- 1 = as always, 0 = everything stands still
}
local from, behind = 0, 0 -- since this server time it runs at that rate, and so many seconds it lay behind real time then

-- Seconds the fight lies behind real time right now.
function Tempo.lag(): number
	return behind + (1 - Tempo.rate) * math.max(0, Workspace:GetServerTimeNow() - from)
end

-- The server says since when it runs how fast. Gives back how far the fight has jumped back by that, because the message took
-- a moment to arrive.
function Tempo.set(at: number, lag: number, rate: number): number
	local before = Tempo.lag()
	from, behind, Tempo.rate = at, lag, rate
	return Tempo.lag() - before
end

-- This phone goes on at once when the button is pressed. The server's own word follows.
function Tempo.go()
	Tempo.set(Workspace:GetServerTimeNow(), Tempo.lag(), 1)
end

-- os.clock() for everything that has to slow down with the fight.
function Tempo.clock(): number
	return os.clock() - Tempo.lag()
end

return Tempo
