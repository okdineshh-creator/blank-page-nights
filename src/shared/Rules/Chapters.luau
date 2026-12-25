--!strict
-- The Lost Chapters: every fifth rebirth opens one. Each brings a new way to play and multiplies all power for good,
-- by more than the one before. The list never ends: after the written ones come blank ones.
export type Chapter = { id: string, at: number, name: string, text: string, big: boolean, times: number, sealed: boolean }
export type Note = { id: string, name: string, text: string, icon: string, add: { [string]: number }?, times: { [string]: number }? }
export type Mix = { name: string, share: number, radius: number }

local Chapters = {}

Chapters.every = 5 -- rebirths between two chapters
local STEP = 13 -- each blank chapter gives this much more than the one before. Growing by a share, they would run away from the levels
local MOST = 1e300 -- power counts no further, see Rules/Power

Chapters.list = {
	{ id = "twin", at = 5, name = "Twin Books", text = "A second grimoire fights beside the first", big = true, times = 3, sealed = false },
	{ id = "notes", at = 10, name = "Margin Notes", text = "After each boss, pick one of three", big = true, times = 5, sealed = false },
	{ id = "colossus", at = 15, name = "Colossus", text = "Fill the gauge, your beast grows giant", big = true, times = 8, sealed = false },
	{ id = "red", at = 20, name = "Red Ink", text = "Curse your run for richer rewards", big = true, times = 13, sealed = false },
	{ id = "slow", at = 25, name = "Open Page", text = "A giant book slows them, then snaps shut", big = true, times = 21, sealed = false },
	{ id = "pen", at = 30, name = "The Pen", text = "Draw on the ground, a giant pen writes it", big = true, times = 34, sealed = false },
} :: { Chapter }

local byId: { [string]: Chapter } = {}
for _, chapter in Chapters.list do
	byId[chapter.id] = chapter
end

local TENS, ONES = { "X", "XX", "XXX", "XL", "L", "LX", "LXX", "LXXX", "XC" }, { "I", "II", "III", "IV", "V", "VI", "VII", "VIII", "IX" }
function Chapters.roman(n: number): string
	if n > 999 then
		return tostring(n)
	end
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
		times = Chapters.list[last].times + STEP * (n - last), sealed = true,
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
		if times >= MOST then
			return MOST
		end
	end
	return times
end

-- ───────────── the scene of a rebirth ─────────────

-- In seconds: when the pages burst, the time between two quills, and when it is over. Every fifth rebirth opens a chapter:
-- a giant grimoire opens (book), the quills write into it (write to seal), and the scene is longer (chapter).
Chapters.reborn = { burst = 2.1, quill = 0.12, length = 5.2, book = 2.9, write = 3.75, seal = 4.75, chapter = 8 }

function Chapters.scene(rebirths: number): number
	return if rebirths % Chapters.every == 0 then Chapters.reborn.chapter else Chapters.reborn.length
end

-- Which step on the way to the next chapter this rebirth was, 1 to 5.
function Chapters.step(rebirths: number): number
	return (rebirths - 1) % Chapters.every + 1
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
	full = 24, -- damage that fills the gauge, about two waves
	time = 12, -- seconds the beast stays a giant
	grow = 0.9, -- seconds until it is one
	gap = 1.4, share = 2.6, radius = 18, after = 0.5, -- its blows, and how long a foot takes to come down
	size = 1.9, -- how much bigger than in a fight: 15 studs for the smallest, 40 for a devil
}

-- ───────────── Open Page ─────────────
-- A giant book falls open under the enemies. Time runs slow on it, then it snaps shut over them.

Chapters.page = {
	wait = 20, -- seconds from one to the next
	open = 0.6, lie = 5.5, shut = 0.4, -- seconds it takes to fall open, to lie there, and to close
	slow = 0.12, boss = 0.4, -- how fast everything on it still is, and how fast a boss is
	radius = 19, share = 9, -- of the blow when it closes
}

-- ───────────── The Pen ─────────────
-- The player draws a line on the ground and a giant pen writes along it. A closed line is a seal: it breaks everything inside.

Chapters.pen = {
	wait = 15,
	long = 80, -- studs of line there is ink for
	drop = 0.55, speed = 85, -- seconds until the pen is down, and studs it writes in a second
	every = 8, radius = 6, share = 1.8, -- a blow for every so many studs
	near = 10, widest = 24, -- both ends this close together close the line. The biggest seal
	seal = 9, after = 0.35, -- the blow of a seal, so many seconds after the last stroke
	own = 7, -- with a grimoire that casts by itself the pen writes alone after this many seconds
}

export type Spot = { number } -- x, z in studs from the middle of the arena
export type Script = { blows: { { at: number, x: number, z: number } }, seal: { at: number, x: number, z: number, radius: number }?, ends: number }

local CORNERS = 14 -- a line travels as text of at most 60 letters, four for each corner
local DIGITS = "0123456789abcdefghijklmnopqrstuvwxyz"
local HALF = 648

local function gapOf(a: Spot, b: Spot): number
	return math.sqrt((a[1] - b[1]) ^ 2 + (a[2] - b[2]) ^ 2)
end

-- The same line with evenly spaced corners, cut off where the ink runs out.
function Chapters.even(line: { Spot }): { Spot }
	local length = 0
	for i = 2, #line do
		length += gapOf(line[i - 1], line[i])
	end
	length = math.min(length, Chapters.pen.long)
	if length < 1 then
		return {}
	end
	local count = math.clamp(math.ceil(length / 4), 2, CORNERS)
	local out, step = { line[1] }, length / (count - 1)
	local i, from, left = 2, line[1], step
	while #out < count and line[i] do
		local gap = gapOf(from, line[i])
		if gap >= left - 1e-6 then
			local k = if gap > 0 then math.min(1, left / gap) else 1
			from = { from[1] + (line[i][1] - from[1]) * k, from[2] + (line[i][2] - from[2]) * k }
			table.insert(out, from)
			left = step
			if k >= 1 then
				i += 1
			end
		else
			left -= gap
			from = line[i]
			i += 1
		end
	end
	return out
end

local function letters(value: number): string
	local n = math.clamp(math.floor(value * 2 + 0.5) + HALF, 0, 1295)
	return string.sub(DIGITS, n // 36 + 1, n // 36 + 1) .. string.sub(DIGITS, n % 36 + 1, n % 36 + 1)
end

-- A line as text and back. Anything else than such a text gives nil.
function Chapters.pack(line: { Spot }): string
	local out = {}
	for i = 1, math.min(#line, CORNERS) do
		out[i] = letters(line[i][1]) .. letters(line[i][2])
	end
	return table.concat(out)
end

function Chapters.unpack(text: string): { Spot }?
	if #text < 8 or #text > CORNERS * 4 or #text % 4 ~= 0 or string.find(text, "[^0-9a-z]") then
		return nil
	end
	local line = {}
	for i = 1, #text, 4 do
		local x, z = tonumber(string.sub(text, i, i + 1), 36) :: number, tonumber(string.sub(text, i + 2, i + 3), 36) :: number
		table.insert(line, { (x - HALF) / 2, (z - HALF) / 2 })
	end
	return line
end

-- What a line does, in seconds from the moment it was asked for. Server and phone both read it from here.
function Chapters.script(line: { Spot }): Script
	local P = Chapters.pen
	local blows, way, nextAt = {}, 0, 0
	local midX, midZ = 0, 0
	for i, spot in line do
		if i > 1 then
			local gap = gapOf(line[i - 1], spot)
			while nextAt <= way + gap do
				local k = if gap > 0 then (nextAt - way) / gap else 0
				table.insert(blows, { at = P.drop + nextAt / P.speed, x = line[i - 1][1] + (spot[1] - line[i - 1][1]) * k, z = line[i - 1][2] + (spot[2] - line[i - 1][2]) * k })
				nextAt += P.every
			end
			way += gap
		end
		midX, midZ = midX + spot[1] / #line, midZ + spot[2] / #line
	end
	local done = P.drop + way / P.speed
	local seal = nil
	if #line >= 5 and gapOf(line[1], line[#line]) <= P.near and way > P.near * 2 then
		local radius = 0
		for _, spot in line do
			radius += gapOf(spot, { midX, midZ }) / #line
		end
		seal = { at = done + P.after, x = midX, z = midZ, radius = math.min(P.widest, radius) }
	end
	return { blows = blows, seal = seal, ends = done }
end

-- The line the pen draws by itself: around the enemies if they stand together, else from one to the next.
-- x, z = where the player stands. foes = { x, z, how wide it is }
function Chapters.scribble(x: number, z: number, foes: { Spot }): { Spot }
	local midX, midZ, wide, thick = 0, 0, 0, 0
	for _, foe in foes do
		midX, midZ = midX + foe[1] / #foes, midZ + foe[2] / #foes
		thick = math.max(thick, foe[3] or 0)
	end
	for _, foe in foes do
		wide = math.max(wide, gapOf(foe, { midX, midZ }))
	end
	local line: { Spot } = {}
	if wide <= 10 then
		local radius, start = math.clamp(math.max(wide + 2.5, thick + 3), 7, 12.5), math.atan2(z - midZ, x - midX)
		for i = 0, CORNERS - 1 do
			local a = start + i / (CORNERS - 1) * 2 * math.pi
			line[i + 1] = { midX + math.cos(a) * radius, midZ + math.sin(a) * radius }
		end
		return line
	end
	local left, at = table.clone(foes), { x, z }
	while #left > 0 do
		local best, nearest = 1, math.huge
		for i, foe in left do
			local gap = gapOf(foe, at)
			if gap < nearest then
				best, nearest = i, gap
			end
		end
		at = table.remove(left, best) :: Spot
		table.insert(line, at)
	end
	return Chapters.even(line)
end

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
