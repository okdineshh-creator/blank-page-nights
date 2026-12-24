--!strict
-- The training yard: what a beast can attack there, what that pays, and how a beast grows by training.
-- Pure sums. The server pays with them and the phone shows them, so both always say the same number.
local Economy: any = require(script.Parent.Economy)

export type Target = {
	id: string, name: string, line: string, icon: string,
	share: number, -- of the power a fighting player earns in the same time
	gain: number, -- the same, with the first target as 1
	learn: number, -- how fast the beast itself gets better here
	ink: number, -- share of a fighting player's ink that it pays on top
	every: number, big: number, -- every so many hits, one counts as much as `big` hits
	beat: number, -- seconds between two hits
	opens: { level: number?, rebirths: number? },
}

local Yard = {}

Yard.places = 20 -- one for every player a server holds
Yard.bookShare = 0.5 -- the grimoire trains alone while a player has no beast
Yard.friend, Yard.friends = 0.03, 10 -- each other trainer in the yard adds this much, up to so many
Yard.point = 0.7 -- training points a beast earns in a second
Yard.step = 25 -- points for the first training level. Every level asks for as much more
Yard.perLevel = 0.03 -- what one training level adds to a beast's strength
Yard.away = 0.25 -- a beast goes on training at this pace while its player is away
-- The golden mark: how often it shows, how long it stays, and the seconds of training a tap is worth in a streak.
Yard.mark = { first = 5, gap = 8, stay = 3.2, late = 0.6, worth = { 2, 3, 4 } }

Yard.targets = {
	{
		id = "post", name = "War Post", line = "Steady hits, all day long", icon = "post",
		share = 0.20, gain = 1, learn = 1, ink = 0, every = 10, big = 3, beat = 1.3, opens = {},
	},
	{
		id = "bell", name = "Watch Bell", line = "Every eighth hit rings out", icon = "bell",
		share = 0.23, gain = 1.15, learn = 1, ink = 0, every = 8, big = 8, beat = 1.3, opens = { level = 3 },
	},
	{
		id = "flock", name = "Paper Flock", line = "Catches ink as well as power", icon = "flock",
		share = 0.25, gain = 1.25, learn = 1, ink = 0.15, every = 12, big = 4, beat = 0.9, opens = { level = 5 },
	},
	{
		id = "golem", name = "Stone Golem", line = "Break it open for a burst", icon = "golem",
		share = 0.28, gain = 1.4, learn = 1.25, ink = 0, every = 20, big = 20, beat = 1.2, opens = { rebirths = 1 },
	},
	{
		id = "stars", name = "Falling Stars", line = "Your beast learns twice as fast", icon = "stars",
		share = 0.32, gain = 1.6, learn = 2, ink = 0, every = 9, big = 6, beat = 1.5, opens = { rebirths = 3 },
	},
	{
		id = "giant", name = "Giant's Foot", line = "Few hits, each one huge", icon = "giant",
		share = 0.36, gain = 1.8, learn = 1.5, ink = 0, every = 6, big = 5, beat = 2.6, opens = { rebirths = 6 },
	},
	{
		id = "quill", name = "Broken Quill", line = "It writes, your beast tears", icon = "quill",
		share = 0.40, gain = 2, learn = 2, ink = 0.2, every = 10, big = 10, beat = 1.1, opens = { rebirths = 10 },
	},
} :: { Target }

local byId: { [string]: Target } = {}
for _, target in Yard.targets do
	byId[target.id] = target
end

function Yard.get(id: string): Target?
	return byId[id]
end

-- Open, or the words for what opens it. Levels stay open after a rebirth.
function Yard.isOpen(view: any, id: string): (boolean, string)
	local target = byId[id]
	if not target then
		return false, ""
	end
	local need = target.opens
	if need.level and (view.level or 1) < need.level then
		return false, `Level {need.level}`
	elseif need.rebirths and view.rebirths < need.rebirths then
		return false, `Rebirth {need.rebirths}`
	end
	return true, ""
end

-- The best target that is open.
function Yard.best(view: any): string
	local id = Yard.targets[1].id
	for _, target in Yard.targets do
		if Yard.isOpen(view, target.id) then
			id = target.id
		end
	end
	return id
end

-- ───────────── what it pays ─────────────

function Yard.together(trainers: number): number
	return 1 + Yard.friend * math.clamp(trainers - 1, 0, Yard.friends)
end

-- Training for so many seconds is worth so many won waves. beastId "" = the grimoire alone.
function Yard.waves(targetId: string, beastId: string, seconds: number): number
	local target = byId[targetId]
	if not target then
		return 0
	end
	return Economy.pace * target.share * (if beastId == "" then Yard.bookShare else 1) * seconds
end

-- Power a minute, for somebody who trains alone.
function Yard.rate(view: any, targetId: string, beastId: string): number
	return Economy.trained(view, view.boosts, Yard.waves(targetId, beastId, 60))
end

-- ───────────── how a beast grows ─────────────

local function pointsFor(level: number): number
	return Yard.step * level * (level + 1) / 2
end

-- owned = profile.beasts[id]. Returns the training level, the points inside it, and the points the next one asks for.
function Yard.beastLevel(owned: any): (number, number, number)
	local points = owned.train or 0
	local level = math.floor((math.sqrt(1 + 8 * points / Yard.step) - 1) / 2)
	return level, points - pointsFor(level), Yard.step * (level + 1)
end

-- What training multiplies this beast's strength by. It stays after a rebirth and has no end.
function Yard.beastTimes(owned: any): number
	return 1 + Yard.perLevel * (Yard.beastLevel(owned))
end

-- ───────────── the save ─────────────

-- target: what the beast goes to by itself in the lobby, "" = it stays with its player.
function Yard.fresh(): { [string]: any }
	return { yard = { target = "", marks = 0 } }
end

function Yard.repair(profile: any)
	local yard = profile.yard
	if yard.target ~= "" and not (type(yard.target) == "string" and byId[yard.target] and Yard.isOpen(profile, yard.target)) then
		yard.target = ""
	end
	yard.marks = if type(yard.marks) == "number" and yard.marks >= 0 then yard.marks else 0
	for _, owned in profile.beasts do
		local points = owned.train
		if points ~= nil and (type(points) ~= "number" or points ~= points or points < 0 or points == math.huge) then
			owned.train = 0
		end
	end
end

return Yard
