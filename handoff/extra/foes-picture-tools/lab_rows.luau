--!nocheck
-- the attacks of the four new beasts as the lab needs them while the real rows are not there yet
return function(Content)
	local function row(id, name, element, rarity, list)
		if Content.attack[id .. ".basic"] then return end
		local b = { id = id, name = name, title = "", element = element, rarity = rarity, rank = if rarity == "common" then "F" else "E", about = "", wild = { speed = 16, reach = 16, attacks = {} } }
		for key, a in list do
			a.id = id .. "." .. key
			a.damage, a.cooldown = 1, 5
			Content.attack[a.id] = a
			if string.sub(key, 1, 4) == "wild" then b.wild.attacks[tonumber(string.sub(key, 5))] = a else b[key] = a end
		end
		pcall(function() Content.beast[id] = b end)
	end
	row("cinderhound", "Cinder Hound", "fire", "common", {
		basic = { name = "Scorch Nip", shape = "bolt", speed = 90 }, special = { name = "Burning Trail", shape = "line", range = 30, radius = 4, warn = 0.7 }, ultimate = { name = "Dead Heat", shape = "burst", radius = 13, clip = "ultimate" },
		wild1 = { name = "Scorch Nip", shape = "charge", range = 26, radius = 4, warn = 1, clip = "attack" }, wild2 = { name = "Burning Trail", shape = "line", range = 28, radius = 4, warn = 1, clip = "special" }, wild3 = { name = "Dead Heat", shape = "burst", radius = 8, warn = 1.4, clip = "ultimate" },
	})
	row("gloombat", "Gloom Bat", "ink", "uncommon", {
		basic = { name = "Wing Rake", shape = "bolt", speed = 90 }, special = { name = "Blackout", shape = "burst", radius = 10, count = 3, gap = 0.24, warn = 0.75 }, ultimate = { name = "Nightfall", shape = "burst", radius = 16, clip = "ultimate" },
		wild1 = { name = "Wing Rake", shape = "charge", range = 26, radius = 4, warn = 1, clip = "attack" }, wild2 = { name = "Blackout", shape = "burst", radius = 9, warn = 1.1, clip = "special" }, wild3 = { name = "Nightfall", shape = "burst", radius = 11, warn = 1.4, clip = "ultimate" },
	})
	row("ashimp", "Ash Imp", "fire", "common", {
		basic = { name = "Quick Scratch", shape = "bolt", speed = 80 }, special = { name = "Spark Shower", shape = "rain", range = 28, radius = 3, count = 7, gap = 0.09, warn = 0.7 }, ultimate = { name = "Strike a Light", shape = "burst", radius = 13, clip = "ultimate" },
		wild1 = { name = "Quick Scratch", shape = "charge", range = 22, radius = 4, warn = 1, clip = "attack" }, wild2 = { name = "Spark Shower", shape = "rain", range = 26, radius = 3, count = 6, gap = 0.12, warn = 1, clip = "special" }, wild3 = { name = "Strike a Light", shape = "burst", radius = 9, warn = 1.4, clip = "ultimate" },
	})
	row("bonecrawler", "Bone Crawler", "earth", "uncommon", {
		basic = { name = "Tail Club", shape = "bolt", speed = 70 }, special = { name = "Rib Cage", shape = "burst", radius = 8, warn = 0.8 }, ultimate = { name = "Ossuary", shape = "burst", radius = 16, clip = "ultimate" },
		wild1 = { name = "Tail Club", shape = "charge", range = 24, radius = 5, warn = 1.1, clip = "attack" }, wild2 = { name = "Rib Cage", shape = "burst", radius = 7, warn = 1.2, clip = "special" }, wild3 = { name = "Ossuary", shape = "burst", radius = 11, warn = 1.5, clip = "ultimate" },
	})
end
