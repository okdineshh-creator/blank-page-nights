--!strict
-- What attacks do, in a few plain words.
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

return Words
