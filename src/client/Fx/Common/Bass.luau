--!strict
-- The bass line under somebody who has trained for minutes without a break. It is played in the time and in the key of
-- the town's song, so it sounds as if the song itself grew with the aura: a deep drum on one and three, short ones in
-- between, and a low hum that follows the chords and makes room for every blow.
local Workspace = game:GetService("Workspace")
local Sound = require(script.Parent.Parent.Parent.Controllers.Sound)

local SONG = "city"
local BEAT = 60 / 76 -- seconds
local BAR = 4 * BEAT
-- The lowest note of every bar of that song, in half tones above a low D.
local ROOTS = { 0, 7, 8, 3, 5, 0, 7, 7, 8, -2, 7, 0, 8, -2, 3, 7, 5, 0, 8, 3, 5, 8, 7, 7 }
-- What is played on each step of the aura: { beat of the bar, how hard }. The hard ones are the great drum.
local LINES = {
	{ { 0, 1 }, { 2, 0.8 } },
	{ { 0, 1 }, { 2, 0.85 }, { 3.5, 0.45 } },
	{ { 0, 1 }, { 1.5, 0.5 }, { 2, 0.9 }, { 3.5, 0.55 } },
	{ { 0, 1 }, { 0.75, 0.5 }, { 1.5, 0.65 }, { 2, 0.95 }, { 2.75, 0.5 }, { 3.5, 0.65 } },
}
local LOUD = { 0.55, 0.7, 0.85, 1 } -- how loud each step is
local HARD = 0.7 -- from here on a blow is the great drum
local RING = 0.2 -- seconds until a blow has faded to a third
local RUN = { usual = 0.52, last = 1 } -- seconds the whoosh of aura.step and aura.full rises before the drop
local AWAY = 2 -- seconds without a word: this aura is gone

type Line = { step: number, last: number, seen: number, rising: boolean }
local lines: { [any]: Line } = setmetatable({}, { __mode = "k" }) :: any
local mine = -math.huge -- when the aura of the player at this screen was here last
local heard = -1 -- the last blow that was heard of anybody else

local Bass = {}

-- Say this in every frame while somebody has such an aura. who: the player, or any other key. place: where they stand.
-- step: 1 to 4, as far as they have come. own: it is the player at this screen, so the hum is heard as well.
-- Gives back how hard the beat hits right now, 1 on the blow and falling to 0, and the step that is played. A new step
-- begins with a rising whoosh and a drop on the first beat of a bar: that is the moment for a burst on the ground.
function Bass.at(who: any, place: Vector3, step: number, own: boolean?): (number, number)
	local now = os.clock()
	local song, seconds = Sound.song()
	if song ~= SONG then
		seconds = Workspace:GetServerTimeNow() % (#ROOTS * BAR) -- no song, but everybody still has the same beat
	end
	local bar = math.floor(seconds / BAR) % #ROOTS
	local beat = seconds % BAR / BEAT
	local line = lines[who]
	if not line or now - line.seen > AWAY then
		line = { step = if own then 0 else step, last = -1, seen = now, rising = false }
		lines[who] = line
	end
	line.seen = now
	if own then
		mine = now
	end
	step = math.clamp(math.floor(step), 1, #LINES)

	-- up to the next step, on the first beat of a bar
	local bars = bar * 100
	if step < line.step then
		line.step, line.rising = step, false
	elseif step > line.step then
		local run, left = if step == #LINES then RUN.last else RUN.usual, (4 - beat) * BEAT
		if line.rising and left > BAR / 2 then -- the bar has just begun: the drop
			line.step, line.rising, line.last = step, false, bars + 1
		elseif not line.rising and left <= run and left > run - 0.1 then
			line.rising = true
			Sound.play(if step == #LINES then "aura.full" else "aura.step", { at = place, volume = if own then 1 else 0.5 })
		end
	end
	if line.step == 0 then
		return 0, 0
	end

	-- which blow was the last one, and how long ago
	local blows = LINES[line.step]
	local i = 1
	while blows[i + 1] and blows[i + 1][1] <= beat do
		i += 1
	end
	local hard, ago = blows[i][2], (beat - blows[i][1]) * BEAT
	local root = ROOTS[bar + 1]
	local key = bars + i
	if key ~= line.last then
		line.last = key
		if ago < 0.15 and (own or now - mine > 1 and key ~= heard) then -- with many of them on the hill only one is heard
			heard = if own then heard else key
			Sound.play(if hard >= HARD then "aura.bass" else "aura.tap", {
				at = place, pitch = 2 ^ (root / 12), volume = LOUD[line.step] * hard * (if own then 1 else 0.6),
			})
		end
	end
	local hit = hard * math.exp(-ago / RING)
	if own then
		if line.step >= 3 and beat >= 3.5 then
			root = ROOTS[(bar + 1) % #ROOTS + 1] -- it slides to the next chord a little early
		end
		Sound.play("aura.hum", { at = place, seconds = 0.5 })
		Sound.level("aura.hum", LOUD[line.step] * (1 - 0.85 * hit), 2 ^ (root / 12))
	end
	return hit, line.step
end

return Bass
