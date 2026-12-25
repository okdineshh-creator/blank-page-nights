--!strict
-- Area 4. A drowned harbour with ships hanging on chains.
return {
	area = {
		id = "saltstair", order = 4, name = "Saltstair Harbor", line = "The tide left and never wrote", element = "water", open = true,
		base = 6500, wild = { "puddle", "porthole" },
		rounds = {
			{ kind = "wave", knights = { deckhand = 1, diverGuard = 1 } },
			{ kind = "wave", knights = { deckhand = 2, netCaster = 1 } },
			{ kind = "wave", knights = { deckhand = 1, netCaster = 1, diverGuard = 1 } },
			{ kind = "mid", boss = "chainSal" },
			{ kind = "wave", knights = { deckhand = 2, diverGuard = 1 } },
			{ kind = "wave", knights = { deckhand = 2, netCaster = 1, diverGuard = 1 } },
			{ kind = "wave", knights = { deckhand = 1, netCaster = 1, diverGuard = 2 } },
			{ kind = "captain", boss = "tidewright" },
		},
	},
	knights = {
		{
			id = "deckhand", name = "Deckhand", role = "light", rarity = "common", about = "Still waiting for his ship",
			health = 0.85, speed = 15, reach = 8,
			attack = { id = "deckhand.attack", name = "Hook Swing", shape = "sweep", range = 10, angle = 140, time = 0.35, radius = 2, damage = 0.12, warn = 0.9, cooldown = 3 },
			ally = { stat = "ink", amount = 0.06, text = "+6% ink" },
		},
		{
			id = "netCaster", name = "Net Caster", role = "caster", rarity = "uncommon", about = "Catches everything but fish",
			health = 0.75, speed = 11, reach = 34,
			attack = { id = "netCaster.attack", name = "Wide Net", shape = "burst", radius = 6.5, damage = 0.10, slow = 0.5, warn = 1.0, cooldown = 4.6 },
			ally = { stat = "speed", amount = 0.05, text = "5% shorter waits" },
		},
		{
			id = "diverGuard", name = "Diver Guard", role = "heavy", rarity = "rare", about = "Hasn't noticed the water left",
			health = 2.2, speed = 8, reach = 10,
			attack = { id = "diverGuard.attack", name = "Lead Boots", shape = "ring", range = 20, speed = 28, radius = 3, damage = 0.19, warn = 1.1, cooldown = 5.5, push = 10 },
			ally = { stat = "health", amount = 0.18, text = "+18% health" },
		},
	},
	bosses = {
		{
			id = "chainSal", name = "Chain Sal", title = "Swings ships for fun", kind = "mid", element = "water",
			speed = 10, reach = 22, phases = { 0.5 },
			lines = { intro = "Mind the boat, love.", fall = "Let go... of the chain." },
			rows = {
				{ "yank ship!", "hull yank!", "yank*2 ship!" },
				{ "hull+yank ship!", "yank*3 ship!", "ship hull!", "hull+ship yank!" },
			},
			attacks = {
				{ id = "chainSal.ship", name = "Swinging Ship", shape = "sweep", range = 54, angle = 170, time = 1.3, radius = 5, damage = 0.27, warn = 1.5, cooldown = 0, clip = "attack1" },
				{ id = "chainSal.yank", name = "Chain Yank", shape = "line", range = 44, radius = 3.5, damage = 0.23, warn = 1.15, cooldown = 0, push = -22, clip = "attack2" },
				{ id = "chainSal.hull", name = "Hull Drop", shape = "burst", hunt = 4, gap = 0.75, radius = 7, damage = 0.16, warn = 1.35, cooldown = 0, clip = "attack3" },
			},
		},
		{
			id = "tidewright", name = "The Tidewright", title = "Builds the sea by hand", kind = "captain", element = "water", book = "tideAtlas",
			speed = 9, reach = 20, phases = { 0.66, 0.33 },
			lines = { intro = "Find dry ground.", fall = "The tide... goes out." },
			rows = {
				{ "anchor waves!", "pull+anchor*2!", "waves anchor!" },
				{ "pull+waves anchor!", "anchor*3 waves!", "waves anchor*2!" },
				{ "tide!", "pull+anchor*2 waves!", "anchor*3 tide!", "pull+waves anchor!" },
			},
			attacks = {
				{ id = "tidewright.anchor", name = "Anchor Throw", shape = "line", range = 58, radius = 4.5, damage = 0.21, warn = 1.2, cooldown = 0, clip = "attack1" },
				{ id = "tidewright.tide", name = "High Tide", shape = "flood", count = 3, radius = 9, damage = 0.45, warn = 2.6, cooldown = 0, stun = 0.4, clip = "attack2" },
				{ id = "tidewright.pull", name = "Undertow", shape = "zone", radius = 11, time = 2.5, gap = 0.5, damage = 0.08, warn = 1.3, cooldown = 0, push = -8, clip = "attack3" },
				{ id = "tidewright.waves", name = "Three Waves", shape = "ring", count = 3, gap = 1.05, range = 54, speed = 28, radius = 3.5, angle = 80, turn = 45, damage = 0.17, warn = 1.3, cooldown = 0, clip = "attack4" },
			},
		},
	},
}
