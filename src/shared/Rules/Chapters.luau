--!strict
-- The Lost Chapters: every fifth rebirth opens one. Each brings a new way to play and multiplies all power for good,
-- by more than the one before. The list never ends: after the written ones come blank ones.
export type Chapter = { id: string, at: number, name: string, text: string, big: boolean, times: number, sealed: boolean }
export type Note = { id: string, name: string, text: string, icon: string, add: { [string]: number }?, times: { [string]: number }? }
export type Mix = { name: string, share: number, radius: number }

local Chapters = {}

Chapters.every = 5 -- rebirths between two chapters
local GROWTH = 1.6 -- how much more each blank chapter gives than the last one

Chapters.list = {
	{ id = "twin", at = 5, name = "Twin Books", text = "A second grimoire fights beside the first", big = true, times = 3, sealed = false },
	{ id = "notes", at = 10, name = "Margin Notes", text = "After each boss, pick one of three", big = true, times = 5, sealed = false },
	{ id = "colossus", at = 15, name = "Colossus", text = "Fill the gauge, your beast grows giant", big = true, times = 8, sealed = false },
	{ id = "red", at = 20, name = "Red Ink", text = "Curse your run for richer rewards", big = true, times = 13, sealed = false },
	{ id = "slow", at = 25, name = "Open Page", text = "Lay a page, time slows on it", big = true, times = 21, sealed = true },
	{ id = "pen", at = 30, name = "The Pen", text = "Nobody has held it yet", big = true, times = 34, sealed = true },
} :: { Chapter }

local byId: { [string]: Chapter } = {}
for _, chapter in Chapters.list do
	byId[chapter.id] = chapter
end

local TENS, ONES = { "X", "XX", "XXX", "XL", "L", "LX", "LXX", "LXXX", "XC" }, { "I", "II", "III", "IV", "V", "VI", "VII", "VIII", "IX" }
function Chapters.roman(n: number): string
	return string.rep("C", n // 100) .. (TENS[n % 100 // 10] or "") .. (ONES[n % 10] or "")
end

-- The n-th chapter, however far.
function Chapters.get(n: number): Chapter
	local written = Chapters.list[n]
	if written then
		return written
	end
	local last = #Chapters.list
	return {
		id = `blank{n}`, at = n * Chapters.every, name = `Chapter {Chapters.roman(n)}`, text = "Blank. Yours to write", big = true,
		times = math.floor(Chapters.list[last].times * GROWTH ^ (n - last) + 0.5), sealed = true,
	}
end

-- How many chapters somebody has found.
function Chapters.count(view: any): number
	return math.floor(view.rebirths / Chapters.every)
end

function Chapters.next(view: any): Chapter
	return Chapters.get(Chapters.count(view) + 1)
end

-- Is this way to play open?
function Chapters.open(view: any, id: string): boolean
	local chapter = byId[id]
	return chapter ~= nil and not chapter.sealed and view.rebirths >= chapter.at
end

-- All of them together.
function Chapters.times(view: any): number
	local times = 1
	for n = 1, Chapters.count(view) do
		times *= Chapters.get(n).times
	end
	return times
end

-- ───────────── Twin Books ─────────────
-- Damage everywhere: 1 = one second of the player's normal damage.

-- after = seconds from the cast to the hit. Every fourth strike mixes both elements.
Chapters.twin = { gap = 2.4, share = 0.8, radius = 5, after = 0.45, every = 4 }

local MIXES = {
	{ "fire", "water", "Steam" }, { "fire", "air", "Firestorm" }, { "fire", "earth", "Magma" }, { "water", "air", "Squall" }, { "water", "earth", "Quagmire" },
	{ "air", "earth", "Sandstorm" }, { "fire", "sound", "Firework" }, { "fire", "paper", "Ash" }, { "fire", "frost", "Thaw" }, { "water", "storm", "Live Wire" },
	{ "water", "frost", "Black Ice" }, { "water", "paper", "Pulp" }, { "air", "sound", "Thunderclap" }, { "air", "storm", "Cyclone" }, { "air", "frost", "Blizzard" },
	{ "earth", "sound", "Quake" }, { "earth", "glass", "Splinter" }, { "sound", "glass", "High Note" }, { "storm", "glass", "Prism" }, { "paper", "ink", "Lost Page" },
}
local mixName: { [string]: string } = {}
for _, row in MIXES do
	mixName[row[1] .. row[2]], mixName[row[2] .. row[1]] = row[3], row[3]
end

-- What two books do together. The same element twice hits harder, two different ones hit wider.
function Chapters.mix(first: string, second: string): Mix
	if first == second then
		return { name = "Echo", share = 2.4, radius = 7 }
	end
	return { name = mixName[first .. second] or "Clash", share = 1.8, radius = 13 }
end

-- ───────────── Margin Notes ─────────────

Chapters.offer = 3 -- cards on offer after a boss
Chapters.choose = 10 -- seconds to pick one. Then the middle one is taken

-- add: shares that add up. times: multiplies. Both last until the run ends.
Chapters.notes = {
	nib = { id = "nib", name = "Sharp Nib", text = "All damage up 20%", icon = "quill", add = { damage = 0.2 } },
	cover = { id = "cover", name = "Thick Cover", text = "Life up 25%", icon = "health", times = { life = 1.25 } },
	strokes = { id = "strokes", name = "Bold Strokes", text = "Basic spell up 40%", icon = "bolt", add = { basic = 0.4 } },
	underline = { id = "underline", name = "Underline", text = "Both skills up 40%", icon = "orbit", add = { skill1 = 0.4, skill2 = 0.4 } },
	lastLine = { id = "lastLine", name = "Last Line", text = "Burst up 50%", icon = "burst", add = { burst = 0.5 } },
	paw = { id = "paw", name = "Heavy Paw", text = "Beast special up 50%", icon = "beast", add = { special = 0.5 } },
	roar = { id = "roar", name = "Long Roar", text = "Beast ultimate up 40%", icon = "crown", add = { beastUltimate = 0.4 } },
	hourglass = { id = "hourglass", name = "Turned Hourglass", text = "Ultimate fills 30% faster", icon = "hourglass", add = { ultimate = 0.3 } },
	lesson = { id = "lesson", name = "Old Lesson", text = "Power gain up 25%", icon = "power", add = { gain = 0.25 } },
	gilt = { id = "gilt", name = "Gilt Edge", text = "Ink up 40%", icon = "ink", add = { ink = 0.4 } },
	stain = { id = "stain", name = "Lucky Stain", text = "Loot luck up 30%", icon = "luck", add = { luck = 0.3 } },
	pockets = { id = "pockets", name = "Deep Pockets", text = "5 more places in the bag", icon = "bag", add = { bag = 5 } },
} :: { [string]: Note }

local noteIds: { string } = {}
for id in Chapters.notes do
	table.insert(noteIds, id)
end
table.sort(noteIds)

-- Three different notes. roll() gives a number from 0 to 1.
function Chapters.draw(roll: () -> number): { string }
	local left, out = table.clone(noteIds), {}
	for i = 1, Chapters.offer do
		out[i] = table.remove(left, math.min(math.floor(roll() * #left) + 1, #left)) :: string
	end
	return out
end

-- ───────────── Colossus ─────────────

Chapters.colossus = {
	full = 40, -- damage that fills the gauge
	time = 12, -- seconds the beast stays a giant
	grow = 0.9, -- seconds until it is one
	gap = 1.4, share = 2.6, radius = 18, after = 0.5, -- its blows, and how long a foot takes to come down
	size = 3.4, -- how much bigger
}

-- ───────────── Red Ink ─────────────

Chapters.curses = 5
Chapters.harder = 0.35 -- each step makes enemies so much stronger
Chapters.richer = 0.3 -- and power, ink and loot luck so much better

function Chapters.curseTimes(profile: any): number
	return if Chapters.open(profile, "red") then 1 + Chapters.harder * profile.chapters.curse else 1
end

function Chapters.curseText(n: number): string
	if n <= 0 then
		return "No curse"
	end
	return `Enemies +{math.floor(Chapters.harder * n * 100 + 0.5)}%. Power, ink and luck +{math.floor(Chapters.richer * n * 100 + 0.5)}%`
end

-- ───────────── the save, and what all of it adds ─────────────

-- twin: the second grimoire, "" = none. notes: the ones taken in this run.
function Chapters.fresh(): { [string]: any }
	return { chapters = { twin = "", curse = 0, notes = {} } }
end

function Chapters.repair(profile: any)
	local mine = profile.chapters
	if type(mine.twin) ~= "string" or not profile.books[mine.twin] or mine.twin == profile.book then
		mine.twin = ""
	end
	local curse = mine.curse
	mine.curse = if type(curse) == "number" and curse == curse then math.floor(math.clamp(curse, 0, Chapters.curses)) else 0
	mine.notes = {} -- a run never outlives a visit
end

function Chapters.boost(profile: any, b: { [string]: number })
	b.might = (b.might or 1) * Chapters.times(profile)
	for _, id in profile.chapters.notes do
		local note = Chapters.notes[id]
		for stat, by in note.add or {} :: { [string]: number } do
			b[stat] = (b[stat] or 0) + by
		end
		for stat, by in note.times or {} :: { [string]: number } do
			b[stat] = (b[stat] or 1) * by
		end
	end
	if Chapters.open(profile, "red") then
		local more = Chapters.richer * profile.chapters.curse
		for _, stat in { "gain", "ink", "luck" } do
			b[stat] = (b[stat] or 0) + more
		end
	end
end

return Chapters
