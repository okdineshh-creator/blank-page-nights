--!strict
-- Vigil Hold and the war fields of Chimewick. The hold stands in a low golden sun and never loses its colour. The fields
-- behind the great seal start as a white page and darken into a burning dusk as the waves are cleared.

-- places on the square: how far from the middle, and how far round (0 is toward the great seal, 90 is right)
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

return {
	seed = 11,
	square = { base = "evening" },
	light = { base = "sunset" },
	-- the colours of the terrain, by material: hex and paint slot. home never fades, page starts as white paper
	land = {
		home = { Grass = "4F6239 leaf", Rock = "77726C rock", Ground = "64543F ground", Cobblestone = "7A746B path" },
		page = { LeafyGrass = "4A5432 leaf", Slate = "57565C rock", Mud = "4A3E33 ground", Limestone = "81776A path" },
		water = "2F5661", grass = 1.3,
	},
	-- what drifts in the air: src/shared/Looks/Areas/Air.luau
	life = {
		scraps = { count = 12, colors = { "D9CDB2", "B9AB8E", "C9B88F" }, size = { 0.46, 0.04, 0.34 }, fall = 1.2, drift = 2.5, wind = 2.2, neon = false },
		seeds = { rate = 5, colors = { "E9E4D4", "C9BFA0" }, size = 0.13, rise = 0.05, wind = 1.1, glow = 0.2 },
		motes = { rate = 3, colors = { "FFD27A", "FF9C40" }, size = 0.2, rise = 0.4, wind = 0.3, glow = 0.9 },
		mist = "D9DEE8",
	},
	-- who lives here: src/shared/Looks/Areas/Folk.luau. from = how much of the page has its colour back when they come home
	talk = { "Well met, ink knight.", "Keep your Grimoire close.", "The seal hums louder tonight.", "Bring the colour back.", "My sword arm is ready.", "Old Dolour rang once. Once was enough." },
	people = {
		-- the watch at the seal
		{ job = "guard", at = { -13, 26 }, face = { 0, 60 }, wear = "armour", hat = "helm", coat = "6E1E28", hatColor = "6E1E28", size = 1.08, say = { "Beyond this seal, only ink answers.", "Break it, and do not look back.", "Is your Grimoire open?" } },
		{ job = "guard", at = { 13, 26 }, face = { 0, 60 }, wear = "armour", hat = "helm", coat = "25304F", hatColor = "25304F", size = 1.08, say = { "Nobody has come back from the last gate.", "Stand tall. They smell fear." } },
		-- patrols
		{ route = ring(34.9, 15, 0), wear = "armour", hat = "bare", coat = "25304F", speed = 4.4, say = { "All quiet on the wall.", "Six seals still hold." } },
		{ route = ring(29.4, -15, 180), wear = "cloak", hat = "hood", coat = "3A3F4A", speed = 4.4, hold = "lantern", say = { "Every light we lose, the Blank gains." } },
		-- people of the hold
		{ job = "talk", at = { -26, 48 }, face = { -23, 50 }, wear = "cloak", hat = "bare", coat = "5C2B2E", say = { "I saw the giant move. I swear it." } },
		{ job = "talk", at = { -22.8, 50.4 }, face = { -26, 48 }, wear = "robe", hat = "tied", coat = "3A3550", say = { "It only turned over in its sleep." } },
		{ job = "read", at = { 59, 63 }, face = { 44, 66 }, wear = "robe", hat = "hood", coat = "2B3350", trim = "9C7A3C", hold = "open", say = { "The library has no last shelf. I have looked.", "A book picks its reader." } },
		{ job = "talk", at = { -50, 74 }, face = { -38, 74 }, wear = "robe", hat = "bare", beard = true, coat = "6A6152", hair = "B9B4AC", say = { "Lay your hand on the altar.", "Every Grimoire remembers its first knight." } },
		{ job = "sell", at = { 33.0, 33.8 }, face = { 0, 70 }, wear = "cloak", hat = "wide", coat = "57422F", hatColor = "3B2F27", say = { "Show me what you found.", "I pay in ink." } },
		{ job = "sell", at = { 45.8, 51.9 }, face = { 0, 70 }, wear = "smith", hat = "bare", beard = true, coat = "2B3350", say = { "Bring me your beast.", "It leaves stronger." } },
		{ job = "sell", at = { 49.0, 73.2 }, face = { 0, 70 }, wear = "robe", hat = "tied", coat = "24443A", trim = "9C7A3C", say = { "What you learn here stays.", "Not even rebirth takes it." } },
		{ job = "hammer", at = { 57.4, 110 }, face = { 52, 107 }, wear = "smith", hat = "bare", beard = true, coat = "4A3526", hold = "hammer", size = 1.1, say = { "Bring me shards. I will give you teeth.", "Hot work. Good work." } },
		{ job = "ring", at = { -43.6, 121 }, face = { -54, 128 }, wear = "robe", hat = "hood", coat = "4E4A5E", say = { "Leave your strength. Take a new life.", "Those who are reborn climb higher." } },
		{ job = "talk", at = { -52, 92 }, face = { -40, 88 }, wear = "cloak", hat = "tied", coat = "34483C", say = { "The oak learned every spell that was cast under it." } },
		{ job = "sit", at = { -20, 101.6, 0.8 }, face = { 0, 70 }, wear = "cloak", hat = "bare", coat = "4A4438", hold = "open", say = { "Four hundred years, and we still lack one page." } },
		{ job = "music", at = { 25.5, 101.5 }, face = { 0, 74 }, wear = "cloak", hat = "hood", coat = "5C2B2E", hold = "drum", say = { "One beat for every knight who left." } },
		{ route = { { 96, 74, 0, 2 }, { 118, 74 }, { 130, 64 }, { 150, 58, 0, 2 }, { 170, 64 }, { 150, 58 }, { 130, 64 }, { 118, 74 } }, wear = "armour", hat = "bare", coat = "57422F", speed = 5, say = { "Again! Your beast is not tired, you are.", "Hit the mark, not the post." } },
		{ route = { at(60, 160, 0), at(38, 170), { 34, 92 }, { 54, 86.5 }, { 67, 79.6, 0 }, { 54, 86.5 }, { 34, 92 }, at(38, 170) }, wear = "cloak", hat = "hood", coat = "2F4852", speed = 6.4, hold = "letters", say = { "News from Saltstair. None of it good." } },
		{ cat = true, route = { { -30, 78, 0, 6 }, { -22, 92, 0, 3 }, { -8, 98, 0, 8 }, { -24, 86, 0, 2 } }, speed = 4, coat = "2B262E", trim = "8C8478" },
		-- they come home when the war fields get their colour back
		{ from = 25, job = "talk", at = { 22, -8 }, face = { 0, -40 }, wear = "armour", hat = "bare", coat = "6E1E28", say = { "The ring is ours again." } },
		{ from = 50, route = { { -36, -8, 0, 3 }, { -44, -30 }, { -52, -44, 0, 3 }, { -44, -30 } }, wear = "cloak", hat = "hood", coat = "3A3F4A", hold = "lantern", say = { "My house stood here. It will again." } },
		{ from = 75, job = "read", at = { 30, -108 }, face = { 10, -100 }, wear = "robe", hat = "bare", coat = "3A3550", hold = "open", say = { "These letters were awake before we were." } },
		{ from = 100, job = "guard", at = { -34, -911 }, face = { 0, -880 }, wear = "armour", hat = "helm", coat = "25304F", hatColor = "25304F", say = { "Go on. We hold this one." } },
	},
	-- only for tools/world/look.luau
	preview = {
		walk = { { 0, 78 }, { 0, 30 }, { 0, 16 } },
		size = { 1280, 720 },
		light = "evening",
		cams = {
			{ name = "arrive", p = { 0, 11.5, 96 }, l = { 0, 12, 40 }, f = 70, focus = { 0, 0, 0 } },
			{ name = "left", p = { 14, 11, 84 }, l = { -46, 12, 52 }, f = 70, focus = { -40, 0, 60 } },
			{ name = "names", p = { -33, 10, 62 }, l = { -78, 15, 39 }, f = 70, focus = { -66, 0, 44 } },
			{ name = "right", p = { -10, 11, 74 }, l = { 60, 13, 60 }, f = 70, focus = { 50, 0, 70 } },
			{ name = "arena", p = { 101, 14, 100 }, l = { 160, 26, 76 }, f = 70, focus = { 130, 0, 84 } },
			{ name = "south", p = { 0, 12, 44 }, l = { 0, 20, 140 }, f = 70, focus = { 0, 0, 120 } },
			{ name = "hub", p = { 60, 60, 190 }, l = { -4, 6, 40 }, f = 62, focus = { 0, 0, 60 } },
			{ name = "fight", p = { 0, 14, -8 }, l = { 6, 17, -90 }, f = 70, focus = { 0, 0, -100 } },
			{ name = "side", p = { 26, 13, -232 }, l = { 92, 15, -296 }, f = 70, focus = { 60, 0, -290 } },
			{ name = "above", p = { 70, 300, 150 }, l = { 0, 0, -300 }, f = 60, focus = { 0, 0, -260 }, shadow = 360 },
			{ name = "last", p = { 0, 14, -806 }, l = { 0, 26, -912 }, f = 70, focus = { 0, 0, -880 } },
		},
	},
}
