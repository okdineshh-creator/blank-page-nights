--!strict
-- Small creatures that pour in while a wave is fought, another kind in every place. They are no part of the wave: they give
-- no kill and no loot, and they are gone when it is won. How many come and when is in Config.Fight.swarm.
-- place, id, name, about, how fast it runs, the name of its bite
local KINDS = {
	{ "chimewick", "blot", "Blot", "Ink that bit its way off the page", 17, "Splat" },
	{ "paperwood", "crumple", "Scrunch", "A thrown away page that learned to bite", 18, "Paper Cut" },
	{ "kilnDeep", "cinder", "Clinker", "A coal too angry to go out", 16, "Pop" },
	{ "saltstair", "brine", "Brine", "A drop of the deep sea, teeth and all", 17, "Snap" },
	{ "kiteReach", "gust", "Stray Kite", "A kite that cut its own string", 19, "Nosedive" },
	{ "mirrorwinter", "rime", "Shiver", "A splinter of ice with one cold eye", 16, "Needle" },
} :: { { any } }

local list = {}
for _, kind in KINDS do
	local place, id, name, about, speed, bite = table.unpack(kind)
	table.insert(list, {
		id = id, area = place, name = name, about = about, health = 0.012, speed = speed, body = 0.9, reach = 3,
		attack = { id = `{id}.attack`, name = bite, shape = "burst", radius = 3.4, damage = 0.02, warn = 0.6, cooldown = 1 },
	})
end
return list
