--!strict
-- The steps a vessel can climb. A forged beast has a rank from F to SS and a devil stands above them all,
-- everything else keeps its rarity. Names and colours come from the shared tables, the looks of the devils from here.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Content = require(Shared.Content) :: any
local Theme = require(Shared.Theme)

export type Step = {
	id: string, -- F ... SS devil, or common ... mythic
	name: string,
	color: Color3,
	order: number, -- how big the show gets, 1 to 6
}

local Ranks = {}

-- how much of a show each rank deserves, on the same scale as the six rarities
local SIZE: { [string]: number } = { F = 1, E = 1, D = 2, C = 3, B = 4, A = 5, S = 6, SS = 6 }
-- used until the shared list is there
local PLAIN: { { string } } = { { "F", "A39A8C" }, { "E", "C08A5A" }, { "D", "6CC24A" }, { "C", "3E9BFF" }, { "B", "A95CFF" }, { "A", "FF6FA8" }, { "S", "FFB627" }, { "SS", "FF4A3D" } }

Ranks.beast = {} :: { Step }
if Content.ranks then
	for _, rank in Content.ranks do
		table.insert(Ranks.beast, { id = rank.id, name = rank.name or rank.id, color = rank.color, order = SIZE[rank.id] or 3 })
	end
else
	for _, rank in PLAIN do
		table.insert(Ranks.beast, { id = rank[1], name = rank[1], color = Theme.hex(rank[2]), order = SIZE[rank[1]] })
	end
end
Ranks.devil = { id = "devil", name = "Devil", color = if Content.devil then Content.devil.color else Theme.hex("E3122E"), order = 6 } :: Step

-- The great devils. Each comes in colours of its own and under its own sign, and the whole library turns to them.
-- sign: fire, feather (the moon and dark feathers), scale (serpents), blade (a fan of burning blades),
-- window (lit windows in the dark, and rooms inside of rooms). The signs of the ten in black and white are in Ten.luau.
export type Look = {
	id: string,
	paint: string, -- the coat of the shelves
	color: Color3, -- its light
	hot: Color3, -- the hottest edge of everything
	flame: Color3, -- between the two
	deep: Color3, -- its colour in the dark
	haze: Color3, -- its light where it fills the whole hall: never so bright that the dark shape in front of it drowns
	sign: string,
	title: string,
	mark: Color3, -- its eyes in the dark
	crack: { Color3 }?, -- the cracks in the floor, dark to bright, if they are not simply made of its light
	red: Color3?, -- the one colour some of the ten have, only for what their own sign draws with it
	ink: boolean, -- one of the ten: nothing around it has a colour, except for that red
	page: Color3, -- torn paper around it, new and old
	old: Color3,
}
local DEVILS: { [string]: { string } } = {
	overlord = { "FF3B1F", "FFD9A8", "FFA63D", "4A0A08", "fire", "Lord of Hellfire" },
	lilith = { "8E75FF", "F5F0FF", "C6B8FF", "1E1450", "feather", "Queen of the Night" },
	astaroth = { "2FE3B0", "E2FFF4", "8CFFE0", "06382F", "scale", "Duke of Vipers" },
	naberius = { "4A66FF", "CBD8FF", "869FFF", "0E1236", "window", "Keeps the smallest room" },
	adramelech = { "FFAE2B", "FFF8E2", "FFE28A", "4A2A06", "blade", "The Sun Chancellor" },
}
-- The ten devils in black and white, by their ids. Red is allowed in the few places that the person named and nowhere else:
-- eyes = it looks at you in red, cracks = the floor breaks red, red = something of its own is red (the second hand, the ember, the mouth)
local TEN: { [string]: { sign: string, red: boolean?, eyes: boolean?, cracks: boolean? } } = {
	deadweight = { sign = "weight", red = true, eyes = true, cracks = true },
	halfpast = { sign = "clock", red = true },
	strikethrough = { sign = "cut", red = true, eyes = true, cracks = true },
	quillflock = { sign = "raven" },
	bottomwell = { sign = "well" },
	rimejaw = { sign = "ice" },
	snuffwick = { sign = "wick", red = true },
	blockquote = { sign = "cube" },
	proofglare = { sign = "gaze", red = true, eyes = true },
	lastword = { sign = "letter", red = true },
}
local PALE = { color = Theme.hex("BCBCC6"), hot = Theme.hex("FAFAFC"), flame = Theme.hex("E2E2E8"), deep = Theme.hex("1B1B21"), red = Theme.hex("F0182F") }
local REDCRACK = { Theme.hex("40060C"), Theme.hex("B41224"), PALE.red, Theme.hex("F67482") }
-- a devil that has no entry yet goes by its element
local SIGNS: { [string]: string } = { fire = "fire", earth = "scale", water = "scale", storm = "blade", glass = "blade", frost = "feather", air = "feather", ink = "feather", sound = "blade", paper = "feather" }
local FILL = 0.46 -- how bright the light of the hall may be, 0 to 1
local function weight(c: Color3): number
	return 0.299 * c.R + 0.587 * c.G + 0.114 * c.B
end
local function hazeOf(color: Color3, deep: Color3): Color3
	local over = weight(color) - FILL
	return if over > 0 then color:Lerp(deep, math.min(0.7, over / math.max(0.1, weight(color) - weight(deep)))) else color
end
local looks: { [string]: Look } = {}
function Ranks.look(id: string): Look
	if looks[id] then
		return looks[id]
	end
	local own, ten, beast = DEVILS[id], TEN[id], Content.beast[id]
	local page, old = Theme.Color.parchment, Theme.Color.oldPage
	local look: Look
	if own then
		local color, hot, deep = Theme.hex(own[1]), Theme.hex(own[2]), Theme.hex(own[4])
		look = {
			id = id, paint = "devil" .. id, color = color, hot = hot, flame = Theme.hex(own[3]), deep = deep, haze = hazeOf(color, deep), sign = own[5], title = own[6],
			mark = color:Lerp(hot, 0.3), ink = false, page = page, old = old,
		} :: Look
	elseif ten then
		look = {
			id = id, paint = "devil" .. id, color = PALE.color, hot = PALE.hot, flame = PALE.flame, deep = PALE.deep, haze = hazeOf(PALE.color, PALE.deep), sign = ten.sign, title = "Devil",
			mark = if ten.eyes then PALE.red else PALE.flame, crack = if ten.cracks then REDCRACK else nil, red = if ten.red then PALE.red else nil, ink = true, page = PALE.flame, old = PALE.color:Lerp(PALE.deep, 0.3),
		} :: Look
	else
		local element = beast and beast.element or "fire"
		local tone = Content.element[element] or Content.element.fire
		local deep = tone.deep:Lerp(Theme.Color.ink, 0.4)
		look = {
			id = id, paint = "devil" .. id, color = tone.main, hot = tone.light:Lerp(Theme.Color.white, 0.5), flame = tone.light, deep = deep, haze = hazeOf(tone.main, deep),
			sign = SIGNS[element] or "fire", title = `Devil of {string.lower(tone.name)}`,
			mark = tone.main:Lerp(tone.light:Lerp(Theme.Color.white, 0.5), 0.3), ink = false, page = page, old = old,
		} :: Look
	end
	if beast and type(beast.title) == "string" then
		look.title = beast.title
	end
	looks[id] = look
	return look
end
-- the same shade without any colour. Where one of the ten devils of ink stands, not even the dark is purple or brown
function Ranks.ash(c: Color3): Color3
	local v = 0.3 * c.R + 0.59 * c.G + 0.11 * c.B
	return Color3.new(v, v, v)
end
Ranks.devils = {} :: { string } -- the ids that are known, in order
for id in DEVILS do
	table.insert(Ranks.devils, id)
end
for id, beast in Content.beast do
	if beast.rank == "DEVIL" and not DEVILS[id] then
		table.insert(Ranks.devils, id)
	end
end
table.sort(Ranks.devils)

Ranks.rarity = {} :: { Step }
for id, rarity in Theme.Rarity :: { [string]: { name: string, color: Color3, order: number } } do
	Ranks.rarity[rarity.order] = { id = id, name = rarity.name, color = rarity.color, order = rarity.order }
end

-- which of the steps has this id, 1 if none
function Ranks.find(steps: { Step }, id: string): number
	for i, step in steps do
		if step.id == id then
			return i
		end
	end
	return 1
end

return Ranks
