--!strict
-- Chimewick: a half-timbered town built inside an open book. The square stands in clear daylight. The streets behind the
-- barrier start as a white page and warm up to a golden evening as the waves are cleared.

-- places on the square: how far from the middle, and how far round (0 is toward the barrier, 90 is right)
local function at(far: number, turn: number, up: number?): { any }
	local a = math.rad(turn)
	return { math.sin(a) * far, 70 - math.cos(a) * far, up or 0 }
end
-- a walk around the middle. step = degrees between corners, below 0 goes the other way
local function ring(far: number, step: number, from: number): { any }
	local list = {}
	for i = 1, math.round(360 / math.abs(step)) do
		list[i] = at(far, from + step * i)
	end
	return list
end
-- over a bridge from the middle to the terrace
local function over(turn: number, back: boolean?): { any }
	local list = { at(30, turn), at(35, turn, 0.9), at(39.6, turn, 1.5), at(44, turn, 0.9), at(49.5, turn) }
	if back then
		list[1], list[2], list[4], list[5] = list[5], list[4], list[2], list[1]
	end
	return list
end
local function join(...: any): { any }
	local list = {}
	for _, part in { ... } do
		for _, p in if type(part[1]) == "table" then part else { part } do
			table.insert(list, p)
		end
	end
	return list
end
local MIDDLE = { 0, 70 }

return {
	seed = 11,
	square = { base = "day" },
	light = { base = "sunset" },
	-- what drifts in the air: src/shared/Looks/Areas/Air.luau
	life = {
		scraps = { count = 18, colors = { "FFF6E2", "F6E6C8", "FFE08A" }, size = { 0.5, 0.04, 0.36 }, fall = 1.4, drift = 2.5, wind = 1.6, neon = false },
		seeds = { rate = 6, colors = { "FFFFFF", "FFF3C8" }, size = 0.16, rise = 0.05, wind = 0.9, glow = 0.2 },
		motes = { rate = 3, colors = { "FFE9A0", "FFC861" }, size = 0.22, rise = 0.25, wind = 0.2, glow = 0.9 },
	},
	-- who lives here: src/shared/Looks/Areas/Folk.luau. from = how much of the page has its colour back when they come home
	talk = { "Hello there!", "Lovely day for ink!", "Which book is yours?", "Mind the ducks!", "Good luck out there!", "The bells sound happy today.", "Nice Grimoire!" },
	people = {
		-- the square
		{ job = "talk", at = { -12.5, 50 }, face = { -9.6, 52 }, coat = "C4453C", hat = "wide", hatColor = "F4C45C" },
		{ job = "talk", at = { -9.6, 52.2 }, face = { -12.5, 50 }, coat = "4A6DB4", hat = "bun" },
		{ job = "juggle", at = { 13, 52 }, face = { 4, 66 }, coat = "8E5478", trim = "F4C45C", hat = "paper", hold = "balls", say = { "Watch this!", "Three is easy.", "Never dropped one. Today." } },
		{ job = "music", at = { 17.5, 55.5 }, face = { 6, 68 }, coat = "3F8E88", hat = "cap", hatColor = "C4453C", hold = "drum", say = { "Boom, tap, boom!", "This one is for you!" } },
		{ job = "dance", at = { 16, 60.5 }, face = { 15, 54 }, coat = "F2A3AC", trim = "FFF3D6", hat = "bun", size = 0.72 },
		{ job = "paint", at = { -20.8, 57.6 }, face = { -24.8, 54 }, coat = "FFF3D6", trim = "4A6DB4", hat = "cap", hatColor = "4A6DB4", hold = "brush", say = { "Red roof, blue sky...", "Colour is coming back!" } },
		{ job = "sit", at = { -17, 45.4, 1.1 }, face = { 0, 70 }, coat = "6B8F47", hat = "tall", hatColor = "4A3F55", hold = "open", say = { "Shh. Good chapter." } },
		{ job = "guard", at = { -13, 21 }, face = { 0, 60 }, coat = "8A8794", trim = "F4C45C", hat = "tall", hatColor = "C4453C", size = 1.12, say = { "The barrier is ahead!", "Break the wall, bring back the colour!", "Book ready?" } },
		{ job = "sweep", at = { 11, 26 }, face = { 4, 24 }, coat = "D9775A", hat = "wide", hatColor = "E9C46A", hold = "broom" },
		-- walks
		{ route = ring(49.6, 15, 0), coat = "E2A544", hat = "bun", hold = "books", say = { "Library, library...", "So many books!" } },
		{ route = ring(50.8, -15, 180), coat = "FFF3D6", trim = "C4453C", hat = "paper", hold = "tray", say = { "Warm buns!", "Coming through!" } },
		{ route = ring(26, 30, 40), speed = 4, coat = "5B7FB8", hat = "wide", hatColor = "4A3F55", hold = "lantern", say = { "Every lamp needs a hello." } },
		{
			route = join(over(54.2), { 45, 41, 0, 3 }, over(54.2, true), MIDDLE, over(140), { 41, 118, 0, 3 }, over(140, true), MIDDLE),
			speed = 6.5, coat = "4A6DB4", trim = "F4C45C", hat = "cap", hatColor = "4A6DB4", hold = "letters", say = { "Letter for you! Oh, no.", "Post!" },
		},
		-- children on the lawn, and two cats
		{ route = { { 62, 62 }, { 71, 82 }, { 67, 99 }, { 54, 96 }, { 53, 74 } }, speed = 9.5, coat = "CB3B4C", hat = "bun", hold = "kite", size = 0.72, say = { "Higher! Higher!", "Look at my kite!" } },
		{ route = { { 62, 62 }, { 71, 82 }, { 67, 99 }, { 54, 96 }, { 53, 74 } }, start = 5, speed = 9.5, coat = "3F8E88", hat = "cap", size = 0.68, say = { "Wait for me!" } },
		{ cat = true, route = join(ring(45.6, 12, -40)), speed = 3, coat = "E2A05A" },
		{ cat = true, route = { { -30, 78, 0, 6 }, { -22, 92, 0, 3 }, { -8, 98, 0, 8 }, { -24, 86, 0, 2 } }, speed = 4, coat = "4A3F55", trim = "FFFDF4" },
		-- work
		{ job = "sell", at = { -26.6, 15.7 }, face = { 0, 70 }, coat = "C4453C", trim = "FFF3D6", hat = "paper", say = { "Fresh apples!", "Two for a page!" } },
		{ job = "sell", at = { 25.5, 16.8 }, face = { 0, 70 }, coat = "3F8E88", trim = "FFF3D6", hat = "bun", say = { "Ink! Red, blue, plum!", "Never dries out!" } },
		{ job = "sell", at = { 18, 127.4 }, face = { 0, 70 }, coat = "E2A544", trim = "FFF3D6", hat = "wide", say = { "Honey cakes!", "Try one, knight!" } },
		{ job = "talk", at = { -22.6, 24.6 }, face = { -26.6, 15.7 }, coat = "5B7FB8", hat = "wide", hatColor = "C4453C" },
		{ job = "fish", at = at(33.6, 28, 0), face = at(60, 28), coat = "6B8F47", hat = "wide", hatColor = "E9C46A", hold = "rod", say = { "Shh. The ducks are winning.", "I caught a comma once." } },
		{ job = "fish", at = at(33.6, -112, 0), face = at(60, -112), coat = "D9775A", hat = "cap", size = 0.72, hold = "rod", say = { "Something bit! ...No." } },
		{ job = "ring", at = { -47.4, 103.4 }, face = { -60, 112 }, coat = "8E5478", trim = "F2A3AC", hat = "hood", hatColor = "8E5478", say = { "One ring, one new life.", "Come back at level 50." } },
		{ job = "read", at = { 46.6, 48.4 }, face = { 30, 60 }, coat = "4A3F55", trim = "F4C45C", hat = "bun", hold = "open", say = { "The library never ends.", "Pick a book. Or let it pick you." } },
		{ job = "talk", at = { 50.6, 107 }, face = { 62, 114 }, coat = "6B8F47", hat = "tall", hatColor = "3F8E88", say = { "One day my name goes there!" } },
		-- they come home when the fight town gets its colour back
		{ from = 25, route = { { 57.5, -12, 0, 2 }, { 57.5, -108, 0, 2 } }, coat = "E2A544", hat = "wide", hold = "books", say = { "My street! It's back!" } },
		{ from = 25, job = "dance", at = { -57.5, -8 }, face = { 0, -30 }, coat = "F2A3AC", hat = "bun", say = { "You did it!" } },
		{ from = 50, job = "sweep", at = { -58, -112 }, face = { -40, -116 }, coat = "3F8E88", hat = "cap", hold = "broom", say = { "So much dust in a blank page." } },
		{ from = 50, job = "music", at = { 61, -118 }, face = { 30, -140 }, coat = "C4453C", hat = "paper", hold = "drum" },
		{ from = 75, job = "talk", at = { 58, -146 }, face = { 61, -149 }, coat = "4A6DB4", hat = "tall", hatColor = "4A3F55" },
		{ from = 75, job = "talk", at = { 61, -149 }, face = { 58, -146 }, coat = "D9775A", hat = "bun" },
		{ from = 75, route = { { -57.5, -112, 0, 2 }, { -57.5, -16, 0, 2 } }, coat = "FFF3D6", hat = "paper", hold = "tray" },
		{ from = 100, job = "dance", at = { -56, -204 }, face = { 0, -175 }, coat = "C4453C", hat = "wide", hatColor = "F4C45C" },
		{ from = 100, job = "dance", at = { 55, -204 }, face = { 0, -175 }, coat = "3F8E88", hat = "cap" },
	},
	-- only for tools/world/look.luau
	preview = {
		walk = { { 0, 78 }, { 0, 30 }, { 0, 16 } },
		size = { 1280, 720 },
		light = "day",
		cams = {
			{ name = "arrive", p = { 0, 11.5, 95 }, l = { 0, 7, 55 }, f = 70, focus = { 0, 0, 0 } },
			{ name = "canal", p = { 34, 12, 101 }, l = { 50, 4, 52 }, f = 68, focus = { 45, 0, 70 } },
			{ name = "market", p = { -2, 12, 56 }, l = { -28, 5, 18 }, f = 66, focus = { -20, 0, 30 } },
			{ name = "hub", p = { 62, 46, 132 }, l = { -6, 8, 44 }, f = 62, focus = { 0, 0, 30 } },
			{ name = "fight", p = { 0, 14, -8 }, l = { 6, 14, -90 }, f = 70, focus = { 0, 0, -100 } },
			{ name = "above", p = { -190, 190, 190 }, l = { 10, 0, -70 }, f = 60, focus = { 0, 0, -60 }, shadow = 330 },
			{ name = "back", p = { 0, 13, 30 }, l = { 0, 24, 110 }, f = 70, focus = { 0, 0, 90 } },
			{ name = "ring4", p = { -30, 14, -128 }, l = { 40, 26, -215 }, f = 70, focus = { 20, 0, -170 } },
		},
	},
}
