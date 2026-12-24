--!strict
-- Small creatures that pour in while a wave is fought. They are no part of the wave: they give no kill and no loot, and
-- they are gone when it is won. How many come and when is in Config.Fight.swarm.
return {
	{
		id = "blot", name = "Blot", about = "Ink that bit its way off the page", health = 0.012, speed = 17, body = 0.9, reach = 3,
		attack = { id = "blot.attack", name = "Splat", shape = "burst", radius = 3.4, damage = 0.02, warn = 0.6, cooldown = 1 },
	},
}
