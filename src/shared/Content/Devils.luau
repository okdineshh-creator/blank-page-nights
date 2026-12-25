--!strict
-- The beasts a player can own: a monster for every rank from F to SS, and the devils, who stand above all ranks.
-- Only the forge has them. A devil brings the grimoire that names it in withBeast, and none as long as there is no such book.
-- Rows are like the ones in Content/Beasts, and these words are new:
-- rank    the rank a beast has by itself, or "DEVIL". Its strength comes from there (Grind.Beast.power), not from the damage here
-- rarity  how deep the ultimate goes (Kit/Depth): F E uncommon, D C rare, B A epic, S legendary, SS mythic
-- was     the ids of old saves that turn into this beast: animals, or a name it had before
-- wild    how it fights as an enemy, for the areas that list it (Content/Areas, `wild`)
-- chain   the attacks a devil goes through one after the other while it fights (basic is the first of them). cooldown there is
--         the pause until the next one, warn the time from the start of the move to the blow, the same as `hit` in the clip.
-- An id may stand in the game only once, so the first of the chain has a name of its own and borrows the picture (fx) of basic.
-- Bodies: Looks/Beasts/<id>, a devil in peace Looks/Kids/<id>. Effects: client/Fx/Beasts/<id>. Without a body a row waits: the
-- forge leaves it out until the look is there.
-- `open`: the forge hands them out, and the first animals are enemies only.

local Devils = {
	open = true,
	list = {
		{
			id = "emberhound", name = "Ember Hound", title = "Still guards a gate that burned down", element = "fire", rarity = "uncommon", rank = "F", area = "paperwood",
			about = "Its fire never went out. It is not sure who it is guarding now",
			basic = { id = "emberhound.basic", name = "Cinder Bite", shape = "bolt", speed = 70, damage = 0.45, cooldown = 1.2 },
			special = { id = "emberhound.special", name = "Three Barks", shape = "fan", range = 26, angle = 80, count = 3, gap = 0.28, damage = 0.8, warn = 0.8, cooldown = 11 },
			ultimate = { id = "emberhound.ultimate", name = "Gatefall", shape = "burst", radius = 13, damage = 9, cooldown = 45, clip = "ultimate" },
			wild = { speed = 17, reach = 16, attacks = {
				{ id = "emberhound.wild1", name = "Cinder Bite", shape = "charge", range = 26, radius = 4, damage = 0.18, warn = 1.0, cooldown = 5, clip = "attack" },
				{ id = "emberhound.wild2", name = "Three Barks", shape = "fan", range = 22, angle = 80, count = 3, gap = 0.35, damage = 0.1, warn = 1.0, cooldown = 7, clip = "special" },
				{ id = "emberhound.wild3", name = "Gatefall", shape = "burst", radius = 8, damage = 0.28, warn = 1.4, cooldown = 10, clip = "ultimate" },
			} },
		},
		{
			id = "tollwing", name = "Tollwing", title = "Rings for everyone it meets", element = "sound", rarity = "uncommon", rank = "E", area = "paperwood",
			about = "The bell fell out of its tower at night. In the morning it had wings",
			basic = { id = "tollwing.basic", name = "Toll", shape = "bolt", speed = 75, damage = 0.45, cooldown = 1.2 },
			special = { id = "tollwing.special", name = "Three Strokes", shape = "fan", range = 28, angle = 100, count = 3, gap = 0.34, damage = 0.85, warn = 0.8, cooldown = 11 },
			ultimate = { id = "tollwing.ultimate", name = "Midnight", shape = "burst", radius = 18, damage = 9, cooldown = 45, clip = "ultimate" },
			wild = { speed = 16, reach = 22, attacks = {
				{ id = "tollwing.wild1", name = "Toll", shape = "burst", radius = 6, range = 40, damage = 0.18, warn = 1.0, cooldown = 5, clip = "attack" },
				{ id = "tollwing.wild2", name = "Three Strokes", shape = "fan", range = 24, angle = 100, count = 3, gap = 0.36, damage = 0.1, warn = 1.0, cooldown = 7, clip = "special" },
				{ id = "tollwing.wild3", name = "Midnight", shape = "burst", radius = 11, damage = 0.28, warn = 1.4, cooldown = 10, clip = "ultimate" },
			} },
		},
		{
			id = "cairnhorn", name = "Cairnhorn", title = "Older than the road", element = "earth", rarity = "rare", rank = "D", area = "paperwood", was = { "amberhorn" },
			about = "Travellers put one stone on it each. Nobody asked it first",
			basic = { id = "cairnhorn.basic", name = "Gatebreaker", shape = "bolt", speed = 60, damage = 0.6, cooldown = 1.5 },
			special = { id = "cairnhorn.special", name = "Raise the Stones", shape = "line", range = 34, radius = 6, damage = 3, lift = 5, stun = 0.6, warn = 0.9, cooldown = 12, clip = "special" },
			ultimate = { id = "cairnhorn.ultimate", name = "The Old Circle", shape = "burst", radius = 60, damage = 18, cooldown = 55, clip = "ultimate" },
			wild = { speed = 14, reach = 16, attacks = {
				{ id = "cairnhorn.wild1", name = "Gatebreaker", shape = "charge", range = 34, radius = 5, damage = 0.2, warn = 1.1, cooldown = 5, push = 16, clip = "attack" },
				{ id = "cairnhorn.wild2", name = "Raise the Stones", shape = "line", range = 30, radius = 5, damage = 0.18, warn = 1.1, cooldown = 7, clip = "special" },
				{ id = "cairnhorn.wild3", name = "The Old Circle", shape = "burst", radius = 12, damage = 0.32, warn = 1.8, cooldown = 11, clip = "ultimate" },
			} },
		},
		{
			id = "shardtail", name = "Shardtail", title = "Broke every window in the cathedral", element = "glass", rarity = "rare", rank = "C", area = "kilnDeep", was = { "droptooth" },
			about = "It wears the windows now",
			basic = { id = "shardtail.basic", name = "Glass Sting", shape = "bolt", speed = 95, damage = 0.55, cooldown = 1.3 },
			special = { id = "shardtail.special", name = "Shard Storm", shape = "fan", range = 32, angle = 90, count = 3, gap = 0.26, damage = 1, warn = 0.8, cooldown = 12, clip = "special" },
			ultimate = { id = "shardtail.ultimate", name = "The Last Window", shape = "burst", radius = 60, damage = 18, cooldown = 55, clip = "ultimate" },
			wild = { speed = 16, reach = 18, attacks = {
				{ id = "shardtail.wild1", name = "Scythe Claws", shape = "charge", range = 28, radius = 5, damage = 0.2, warn = 1.0, cooldown = 5, clip = "attack" },
				{ id = "shardtail.wild2", name = "Shard Storm", shape = "fan", range = 26, angle = 90, count = 3, gap = 0.32, damage = 0.11, warn = 1.0, cooldown = 7, clip = "special" },
				{ id = "shardtail.wild3", name = "The Last Window", shape = "burst", radius = 12, damage = 0.32, warn = 1.7, cooldown = 11, clip = "ultimate" },
			} },
		},
		{
			id = "drownlight", name = "Drownlight", title = "Follow the light down", element = "water", rarity = "epic", rank = "B", area = "saltstair", was = { "puddle", "porthole" },
			about = "The lamp belonged to a ship once",
			basic = { id = "drownlight.basic", name = "Deep Bite", shape = "bolt", speed = 80, damage = 0.65, cooldown = 1.3 },
			special = { id = "drownlight.special", name = "Undertow", shape = "burst", radius = 13, damage = 3.2, push = -10, warn = 1.0, cooldown = 12, clip = "special" },
			ultimate = { id = "drownlight.ultimate", name = "Under the Lamp", shape = "burst", radius = 60, damage = 22, cooldown = 60, clip = "ultimate" },
			wild = { speed = 15, reach = 22, attacks = {
				{ id = "drownlight.wild1", name = "Deep Bite", shape = "charge", range = 32, radius = 5, damage = 0.22, warn = 1.0, cooldown = 5, clip = "attack" },
				{ id = "drownlight.wild2", name = "Undertow", shape = "burst", radius = 12, damage = 0.2, push = -8, warn = 1.3, cooldown = 7, clip = "special" },
				{ id = "drownlight.wild3", name = "Black Water", shape = "ring", count = 2, gap = 0.7, range = 42, speed = 26, radius = 3, damage = 0.2, warn = 1.3, cooldown = 11, clip = "ultimate" },
			} },
		},
		{
			id = "hollowstag", name = "Hollow Stag", title = "Carries the winter in its ribs", element = "frost", rarity = "epic", rank = "A", area = "mirrorwinter", was = { "candlehorn", "stillwing" },
			about = "Hunters shot it a hundred years ago. It came back for the arrows",
			basic = { id = "hollowstag.basic", name = "Antler Lance", shape = "bolt", speed = 90, damage = 0.65, cooldown = 1.3 },
			special = { id = "hollowstag.special", name = "Ghost Herd", shape = "line", range = 40, radius = 7, damage = 3.3, slow = 0.4, warn = 0.9, cooldown = 12, clip = "special" },
			ultimate = { id = "hollowstag.ultimate", name = "The Last Winter", shape = "burst", radius = 60, damage = 22, cooldown = 60, clip = "ultimate" },
			wild = { speed = 18, reach = 20, attacks = {
				{ id = "hollowstag.wild1", name = "Antler Lance", shape = "charge", range = 36, radius = 5, damage = 0.22, warn = 1.0, cooldown = 5, clip = "attack" },
				{ id = "hollowstag.wild2", name = "Ghost Herd", shape = "line", range = 44, radius = 6, damage = 0.2, warn = 1.1, cooldown = 7, clip = "special" },
				{ id = "hollowstag.wild3", name = "The Last Winter", shape = "burst", radius = 14, damage = 0.34, warn = 1.8, cooldown = 11, clip = "ultimate" },
			} },
		},
		{
			id = "gatewarden", name = "Gatewarden", title = "The gate got up", element = "storm", rarity = "legendary", rank = "S", area = "kiteReach", was = { "stormtrunk" },
			about = "It stood at the wall for a thousand years and counted everyone who went through",
			basic = { id = "gatewarden.basic", name = "Stone Verdict", shape = "bolt", speed = 70, damage = 0.8, cooldown = 1.5 },
			special = { id = "gatewarden.special", name = "Portcullis", shape = "line", range = 38, radius = 8, damage = 3.8, stun = 0.8, warn = 1.0, cooldown = 13, clip = "special" },
			ultimate = { id = "gatewarden.ultimate", name = "Nobody Passes", shape = "burst", radius = 60, damage = 26, cooldown = 70, clip = "ultimate" },
			wild = { speed = 13, reach = 20, attacks = {
				{ id = "gatewarden.wild1", name = "Stone Verdict", shape = "burst", radius = 8, range = 24, damage = 0.24, warn = 1.1, cooldown = 5, clip = "attack" },
				{ id = "gatewarden.wild2", name = "Portcullis", shape = "line", range = 40, radius = 7, damage = 0.22, warn = 1.2, cooldown = 7, clip = "special" },
				{ id = "gatewarden.wild3", name = "Nobody Passes", shape = "burst", radius = 16, damage = 0.36, warn = 2.0, cooldown = 12, clip = "ultimate" },
			} },
		},
		{
			id = "duskwyrm", name = "Duskwyrm", title = "Where the night comes from", element = "ink", rarity = "mythic", rank = "SS", area = "mirrorwinter",
			about = "It wrote the first evening. It has been angry about every morning since",
			basic = { id = "duskwyrm.basic", name = "Dusk Breath", shape = "bolt", speed = 90, damage = 1, cooldown = 1.4 },
			special = { id = "duskwyrm.special", name = "Falling Night", shape = "rain", count = 7, gap = 0.12, range = 26, radius = 6, damage = 1.1, warn = 0.9, cooldown = 13, clip = "special" },
			ultimate = { id = "duskwyrm.ultimate", name = "The First Night", shape = "burst", radius = 60, damage = 32, cooldown = 80, clip = "ultimate" },
			wild = { speed = 16, reach = 26, attacks = {
				{ id = "duskwyrm.wild1", name = "Dusk Breath", shape = "fan", range = 30, angle = 70, damage = 0.24, warn = 1.1, cooldown = 5, clip = "attack" },
				{ id = "duskwyrm.wild2", name = "Falling Night", shape = "rain", count = 9, gap = 0.12, range = 36, radius = 6, damage = 0.2, warn = 1.1, cooldown = 8, clip = "special" },
				{ id = "duskwyrm.wild3", name = "The First Night", shape = "burst", radius = 18, damage = 0.38, warn = 2.0, cooldown = 12, clip = "ultimate" },
			} },
		},
		{
			id = "hivecrown", name = "Hivecrown", title = "The swarm that stands upright", element = "earth", rarity = "mythic", rank = "SS", area = "paperwood", was = { "beelzebub" },
			about = "You heard one fly and thought nothing of it. It was counting you",
			basic = { id = "hivecrown.basic", name = "Here, There", shape = "bolt", speed = 90, damage = 1, warn = 0.5, cooldown = 1.4 },
			special = { id = "hivecrown.special", name = "Two Stings", shape = "burst", radius = 12, count = 2, gap = 0.82, damage = 3.4, stun = 0.8, warn = 0.62, cooldown = 13 },
			ultimate = { id = "hivecrown.ultimate", name = "Only One Fly", shape = "burst", radius = 60, damage = 32, cooldown = 80, clip = "ultimate" },
			wild = { speed = 15, reach = 24, attacks = {
				{ id = "hivecrown.wild1", name = "The Egg", shape = "burst", radius = 12, damage = 0.3, warn = 1.2, cooldown = 6, clip = "egg" },
				{ id = "hivecrown.wild2", name = "Black Breath", shape = "line", range = 40, radius = 6, damage = 0.22, warn = 1.0, cooldown = 5, clip = "breath" },
				{ id = "hivecrown.wild3", name = "Garden", shape = "rain", count = 7, gap = 0.16, range = 30, radius = 7, damage = 0.22, warn = 1.2, cooldown = 13, clip = "garden" },
			} },
		},

		-- ───────────────────────── devils ─────────────────────────
		{
			id = "naberius", name = "Naberius", title = "Keeps the smallest room", element = "frost", rarity = "mythic", rank = "DEVIL", area = "mirrorwinter", fromLoop = 3,
			about = "Every window is his. He looks out of the one you just closed.",
			basic = { id = "naberius.basic", name = "Long Reach", shape = "bolt", speed = 90, damage = 0.95, warn = 0.5, cooldown = 1.3 },
			chain = {
				{ id = "naberius.reach", fx = "naberius.basic", name = "Long Reach", shape = "bolt", speed = 90, damage = 0.95, warn = 0.5, cooldown = 1.3 },
				{ id = "naberius.dominoes", name = "Falling Windows", shape = "line", range = 46, radius = 6, damage = 1.6, warn = 0.66, cooldown = 2.2, clip = "dominoes" },
				{ id = "naberius.step", name = "One Step", shape = "burst", radius = 11, damage = 1.45, stun = 0.5, warn = 0.9, cooldown = 2.2, clip = "step" },
				{ id = "naberius.rain", name = "Night Rain", shape = "rain", count = 6, gap = 0.14, range = 13, radius = 6, damage = 0.45, warn = 0.86, cooldown = 2.5, clip = "rain" },
			},
			special = { id = "naberius.special", name = "Shut the Box", shape = "burst", radius = 12, count = 2, gap = 0.82, damage = 2.6, stun = 1.2, warn = 0.62, cooldown = 11 },
			ultimate = { id = "naberius.ultimate", name = "The Smallest Room", shape = "burst", radius = 60, damage = 45, cooldown = 75, clip = "ultimate" },
			wild = { speed = 13, reach = 24, attacks = {
				{ id = "naberius.wild1", name = "Shut the Box", shape = "burst", radius = 12, count = 2, gap = 0.82, damage = 0.18, warn = 1.1, cooldown = 6, clip = "special" },
				{ id = "naberius.wild2", name = "Falling Windows", shape = "line", range = 40, radius = 6, damage = 0.22, warn = 1.0, cooldown = 5, clip = "dominoes" },
				{ id = "naberius.wild3", name = "Night Rain", shape = "rain", count = 7, gap = 0.16, range = 30, radius = 7, damage = 0.24, warn = 1.2, cooldown = 13, clip = "rain", linger = { radius = 10, time = 8, gap = 0.75, damage = 0.05 } },
			} },
		},
		{
			id = "overlord", name = "Infernal Overlord", title = "Burnt the first library", element = "fire", rarity = "mythic", rank = "DEVIL", area = "kilnDeep", fromLoop = 3,
			about = "They crowned it for the fire. The crown broke. The fire did not go out.",
			basic = { id = "overlord.basic", name = "Black Claw", shape = "bolt", speed = 90, damage = 0.95, warn = 0.5, cooldown = 1.3 },
			chain = {
				{ id = "overlord.claw", fx = "overlord.basic", name = "Black Claw", shape = "bolt", speed = 90, damage = 0.95, warn = 0.5, cooldown = 1.3 },
				{ id = "overlord.wingstorm", name = "Wings of Ash", shape = "fan", range = 40, angle = 110, damage = 1.25, push = 10, warn = 0.68, cooldown = 2, clip = "wingstorm" },
				{ id = "overlord.furnace", name = "Furnace", shape = "line", range = 46, radius = 6, damage = 1.6, warn = 0.7, cooldown = 2.4, clip = "furnace" },
				{ id = "overlord.crownfall", name = "Falling Crown", shape = "rain", count = 5, gap = 0.14, range = 13, radius = 6, damage = 0.5, warn = 0.86, cooldown = 2.4, clip = "crownfall" },
			},
			special = { id = "overlord.special", name = "Crown of Cinders", shape = "burst", radius = 12, count = 2, gap = 0.7, damage = 2.6, stun = 1.2, warn = 0.8, cooldown = 11 },
			ultimate = { id = "overlord.ultimate", name = "Burn the Page", shape = "burst", radius = 60, damage = 45, cooldown = 75, clip = "ultimate" },
			wild = { speed = 13, reach = 24, attacks = {
				{ id = "overlord.wild1", name = "Crown of Cinders", shape = "burst", radius = 12, count = 2, gap = 0.8, damage = 0.18, warn = 1.1, cooldown = 6, clip = "special" },
				{ id = "overlord.wild2", name = "Black Claw", shape = "fan", range = 24, angle = 140, damage = 0.22, warn = 0.95, cooldown = 5, clip = "attack" },
				{ id = "overlord.wild3", name = "Burn the Page", shape = "burst", radius = 20, count = 2, gap = 1.4, damage = 0.3, warn = 2.0, cooldown = 13, clip = "ultimate", linger = { radius = 12, time = 8, gap = 0.75, damage = 0.05 } },
			} },
		},
	} :: { any },
}

-- The ten devils have a file each in Ten. One joins as soon as its row says open = true, in front of the last one here.
local ten = script.Parent:FindFirstChild("Ten")
local files: { Instance } = if ten then ten:GetChildren() else {}
table.sort(files, function(a: Instance, b: Instance) -- the same order on the server and on every phone
	return a.Name < b.Name
end)
-- they are black, white and red, whatever their element is
local INK = { id = "ink", name = "Ink", word = "Blot", main = Color3.fromHex("DADAE3"), light = Color3.fromHex("FFFFFF"), deep = Color3.fromHex("26272F"), glow = Color3.fromHex("DADAE3") }
local last = table.remove(Devils.list)
for _, file in files do
	local row = (require :: any)(file)
	if row.open then
		row.color = row.color or INK
		table.insert(Devils.list, row)
	end
end
table.insert(Devils.list, last)

return Devils
