--!nocheck
-- What each preview shows. play(stage) sets up made-up data and returns { world, settle, film, bare }.
-- lune run tools/ui/stage <name> <phone|small|tablet|desktop> out.json
local Scenes = {}

-- every drawing on one sheet
Scenes.icons = { play = function(stage)
	local Icon = stage.need("UI/Parts/Icon")
	local Make = stage.need("UI/Parts/Make")
	local Fit = stage.need("UI/Parts/Fit")
	local Theme = stage.shared("Theme")
	local names = {}
	for name in Icon.marks do
		table.insert(names, name)
	end
	table.sort(names)
	local gui = Fit.layer("Sheet", 1, true)
	local back = Make.box(gui, stage.roblox.UDim2.fromScale(1, 1), nil, { BackgroundColor3 = Theme.Color.ink })
	for i, name in names do
		local x, y = (i - 1) % 12, (i - 1) // 12
		local cell = Make.box(back, Fit.at(0, 90, 0, 100), Fit.at(0, 30 + x * 100, 0, 20 + y * 110))
		local icon = Icon.draw(cell, name, 60, Theme.Color.parchment, Theme.Color.ink, Theme.Color.gold)
		icon.Position = Fit.at(0, 15, 0, 0)
		local small = Icon.draw(cell, name, 20, Theme.Color.gold, Theme.Color.ink)
		small.Position = Fit.at(0, 0, 0, 62)
		Make.text(cell, "body", 13, name, Theme.Color.textQuiet, { Position = Fit.at(0, 24, 0, 62), Size = Fit.at(0, 80, 0, 20) })
	end
	return { bare = true }
end }

-- the clans' signs, large
Scenes.clans = { play = function(stage)
	local Icon, Make, Fit = stage.need("UI/Parts/Icon"), stage.need("UI/Parts/Make"), stage.need("UI/Parts/Fit")
	local gui = Fit.layer("Sheet", 1, true)
	local back = Make.box(gui, stage.roblox.UDim2.fromScale(1, 1), nil, { BackgroundColor3 = stage.shared("Theme").Color.ink })
	for i, clan in stage.shared("Content").clans do
		local cell = Make.box(back, Fit.at(0, 170, 0, 220), Fit.at(0, 10 + (i - 1) * 178, 0, 20), { BackgroundColor3 = clan.cloak })
		Icon.draw(cell, clan.emblem, 130, clan.trim, clan.cloak, stage.shared("Theme").Color.pageWhite).Position = Fit.at(0, 20, 0, 40)
		Icon.draw(back, clan.emblem, 34, clan.trim, stage.shared("Theme").Color.ink, stage.shared("Theme").Color.pageWhite).Position = Fit.at(0, 20 + (i - 1) * 178, 0, 260)
	end
	return { bare = true }
end }

-- ───────────── fights ─────────────
-- puts the camera behind the player and says where the stand-in fighters appear on the picture
local function fight(stage, areaId, player, round, foes)
	local V3, CF = stage.roblox.Vector3, stage.roblox.CFrame
	local camera = stage.sim.camera
	camera.CFrame = CF.new(V3.new(0, 15, 30), V3.new(0, 5, -14))
	stage.State.play(player)
	local Run = stage.Run
	Run.area, Run.phase, Run.round = areaId, "fight", round
	Run.me = { hp = math.floor(stage.State.view.health * 0.82), max = stage.State.view.health }
	Run.enemies, Run.boss = {}, nil
	local drawn = {}
	for i, f in foes do
		local pos = V3.new(f.x, 0, f.z)
		local foe = { id = i, kind = f.kind or "knight", content = f.content, name = f.content, pos = pos, face = 0, hp = f.hp or f.max, max = f.max, boss = f.kind == "boss" }
		Run.enemies[i] = foe
		if foe.boss then
			Run.boss = foe
		end
		local feet, head = camera:WorldToViewportPoint(pos), camera:WorldToViewportPoint(pos + V3.new(0, f.tall or 5.6, 0))
		table.insert(drawn, { x = feet.X, y = feet.Y, s = feet.Y - head.Y, pic = f.pic or f.content })
	end
	-- the player from behind
	local feet, head = camera:WorldToViewportPoint(V3.new(0, 0, 6)), camera:WorldToViewportPoint(V3.new(0, 5, 6))
	table.insert(drawn, { x = feet.X, y = feet.Y, s = feet.Y - head.Y, pic = "back" })
	-- the beast and the book that follow the player
	local view = stage.State.view
	for _, pal in { { id = view.beast, x = -7, y = 0, z = 4, tall = 6 }, { id = view.book, x = 3.4, y = 3.2, z = 6, tall = 2.6 } } do
		if pal.id ~= "" then
			local low, high = camera:WorldToViewportPoint(V3.new(pal.x, pal.y, pal.z)), camera:WorldToViewportPoint(V3.new(pal.x, pal.y + pal.tall, pal.z))
			table.insert(drawn, { x = low.X, y = low.Y, s = low.Y - high.Y, pic = pal.id })
		end
	end
	return drawn, Run
end

Scenes.wave = { play = function(stage)
	local drawn, Run = fight(stage, "chimewick", "early", { number = 4, kind = "wave", loop = 1, recommended = 110, word = "Fair" }, {
		{ content = "ringer", x = -16, z = -8, max = 260 }, { content = "ringer", x = -6, z = -20, max = 260 }, { content = "chorister", pic = "ringer", x = 6, z = -26, max = 240 },
		{ content = "ringer", x = 12, z = -9, max = 260 }, { content = "belfryGuard", pic = "ringer", x = 21, z = -20, max = 640, tall = 6 },
	})
	stage.UI.start()
	stage.run(0.3)
	Run.auto = false
	Run.cool.skill1 = { ready = stage.sim.now + 3.4, length = 6 }
	Run.cool.dodge = { ready = stage.sim.now + 0.9, length = 2 }
	for i, n in { 38, 122, 61, 204 } do
		local foe = Run.enemies[i]
		foe.hp -= n
		Run.fire("hit", { id = i, n = n, hp = foe.hp, big = i == 4, attack = "water.basic", foe = foe })
	end
	return { settle = 0.25, world = { element = "sound", colour = 0.45, foes = drawn } }
end }
Scenes.boss = { play = function(stage)
	local drawn, Run = fight(stage, "kilnDeep", "mid", { number = 6, kind = "captain", loop = 1, recommended = 2240, word = "Fair", boss = "kilnjaw" }, {
		{ kind = "boss", content = "kilnjaw", x = 0, z = -26, max = 96000, hp = 61400, tall = 15, pic = "crackbell" },
	})
	stage.UI.start()
	stage.run(1.6)
	Run.auto = true
	Run.fire("auto", { on = true })
	Run.cool.skill2 = { ready = stage.sim.now + 6.2, length = 10 }
	Run.cool.special = { ready = stage.sim.now + 2.1, length = 12 }
	Run.boss.hp = 57300
	Run.fire("hit", { id = 1, n = 4100, hp = 57300, big = true, attack = "puddle.special", foe = Run.boss })
	return { settle = 0.22, world = { element = "glass", colour = 0.64, foes = drawn } }
end }
Scenes.waveCard = { play = function(stage)
	local drawn, Run = fight(stage, "chimewick", "early", { number = 4, kind = "wave", loop = 1, recommended = 110, word = "Fair" }, {})
	stage.UI.start()
	stage.run(0.3)
	Run.fire("round", Run.round)
	return { settle = 0.6, world = { element = "sound", colour = 0.45, foes = drawn } }
end }
Scenes.bossCard = { play = function(stage)
	local drawn, Run = fight(stage, "kilnDeep", "mid", { number = 6, kind = "captain", loop = 1, recommended = 2240, word = "Fair", boss = "kilnjaw" }, {
		{ kind = "boss", content = "kilnjaw", x = 0, z = -26, max = 96000, tall = 15, pic = "crackbell" },
	})
	stage.UI.start()
	stage.run(0.3)
	Run.fire("round", Run.round)
	return { settle = 0.8, world = { element = "glass", colour = 0.64, foes = drawn } }
end }

-- ───────────── menus ─────────────
-- opens a page of the book for a made-up player. more = what else to do before the picture
local function page(name, player, more, detail)
	return { play = function(stage)
		stage.State.play(player)
		stage.UI.start()
		stage.run(0.3)
		stage.UI.open(name, detail)
		stage.run(1)
		if more then
			more(stage)
		end
		return { settle = 0.7, world = { element = "sound", colour = 0.8 } }
	end }
end
Scenes.home = page("home", "mid")
Scenes.homeEarly = page("home", "early")
Scenes.homeLate = page("home", "late")
Scenes.map = page("map", "mid")
Scenes.mapEarly = { play = function(stage)
	stage.Run.area = "chimewick"
	return Scenes.map2.play(stage)
end }
Scenes.map2 = page("map", "mid", nil, "chimewick")
Scenes.mapNew = page("map", "mid", nil, "saltstair")
Scenes.mapSealed = page("map", "mid", nil, "sleepingGiant")

-- ───────────── the first minute ─────────────
local function press(stage, name)
	-- finds a button by name in everything on screen and taps it
	for _, item in stage.player:FindFirstChild("PlayerGui"):GetDescendants() do
		if item.Name == name and item:IsA("TextButton") then
			stage.tap(item)
			return
		end
	end
	error("no button called " .. name)
end
local function start(name, patch)
	return { play = function(stage)
		stage.State.play("new")
		if patch then
			stage.State.set(patch)
		end
		stage.UI.start()
		stage.run(2.2)
		if name then
			press(stage, name)
		end
		return { settle = 0.8, film = 2, world = { element = "sound", colour = 0.1 } }
	end }
end
Scenes.magic = start()
Scenes.magicOpen = start("Water")
Scenes.clanPick = start(nil, { book = "raindropReader", books = { raindropReader = { n = 1 } } })
Scenes.clanOpen = start("Thorn Owls", { book = "raindropReader", books = { raindropReader = { n = 1 } } })

Scenes.book = page("book", "mid")
Scenes.bookEarly = page("book", "early", nil, "blankBook")
Scenes.bookLate = page("book", "late", nil, "matchbook")
Scenes.altar = page("altar", "mid")
Scenes.altarEarly = page("altar", "early")
Scenes.vessel = page("library", "mid")
Scenes.vesselEarly = page("library", "early")
Scenes.vesselFull = page("library", "late")
-- the shop with a made-up list and made-up prices
local function shop(patch, detail, empty)
	return { play = function(stage)
		local n = 0
		local function item(kind, id, icon, name, line, text, more)
			n += 1
			local it = { id = id, kind = kind, name = name, line = line, detail = text, icon = icon, group = if kind == "pass" then "pass" else "boost", order = n, productId = 1000 + n, price = 0 }
			for k, v in more or {} do
				it[k] = v
			end
			return it
		end
		stage.shared("Content").shop = if empty then {} else {
			item("pass", "doubleInk", "ink", "Double ink", "Twice the ink, always", "Every wave, boss and chest pays twice the ink. It also doubles the ink you earn while you are away."),
			item("pass", "doubleXp", "xp", "Double XP", "Level up twice as fast", "Every enemy gives twice the XP. It also counts while you are away."),
			item("pass", "allySlot", "allies", "Extra ally slot", "One more knight beside you", "Your squad holds one more knight, on top of the slot a rebirth gives you."),
			item("pass", "secondBeast", "beast", "Second beast", "Two beasts from the start", "Two beasts fight beside you now, without waiting for the fifth rebirth. The second one hits half as hard."),
			item("pass", "vip", "crown", "VIP", "A golden aura and title", "A golden aura, a golden name above your head and the title Patron on every board."),
			item("product", "power15", "power", "Double power", "Hit twice as hard", "Your spells and your beast do twice the damage for 15 minutes. Buying it again adds more time.", { seconds = 900 }),
			item("product", "level5", "up", "Five levels", "Jump ahead", "You gain five levels at once, with all the power they bring.", { levels = 5 }),
			item("product", "level20", "up", "Twenty levels", "A giant leap", "You gain twenty levels at once, with all the power they bring.", { levels = 20 }),
			item("product", "catchUp", "map", "Catch up", "Straight to your best area", "Lifts your level to what your best area asks for."),
			item("product", "server", "gift", "Ink for everyone", "The whole server earns double", "Everyone in this server earns twice the ink for 30 minutes. They all see who gave it.", { seconds = 1800, group = "server" }),
		}
		stage.State.play("mid")
		stage.State.set(patch or { owned = {}, timers = {}, sale = {} })
		stage.UI.start()
		stage.run(0.3)
		stage.UI.open("shop", detail)
		stage.run(1)
		return { settle = 0.7, world = { element = "sound", colour = 0.8 } }
	end }
end
Scenes.shop = shop()
Scenes.shopOwned = shop({ owned = { doubleInk = true, vip = true }, timers = {}, sale = {} }, "doubleInk")
Scenes.shopBoost = shop({ owned = { vip = true }, timers = { power15 = 512 }, sale = {} }, "power15")
Scenes.shopEmpty = shop(nil, nil, true)

-- the walk-up signs side by side, messages and cutscene bands
Scenes.signs = { play = function(stage)
	stage.State.play("mid")
	local Prompts, Fit = stage.need("UI/Screens/Prompts"), stage.need("UI/Parts/Fit")
	local gui = Fit.layer("Sheet", 1)
	for i, p in { { "altar", "Altar", "Roll a book", "E" }, { "library", "Endless Library", "Open a vessel", "" }, { "rebirth", "The Blank Page", "Rebirth", "E" }, { "area:chimewick", "", "Enter", "E" }, { "area:saltstair", "", "Break in", "" }, { "area:sleepingGiant", "", "Enter", "E" } } do
		local cell = stage.need("UI/Parts/Make").box(gui, Fit.at(0, 238, 0, 74), Fit.at(0.5, -370 + ((i - 1) % 3) * 246, 0, 110 + ((i - 1) // 3) * 80))
		Prompts.draw(cell, p[1], p[2], p[3], p[4])
	end
	stage.UI.toast("Matchbook joined your books", "good")
	stage.UI.toast("Not enough ink", "bad")
	stage.UI.bars(true)
	return { settle = 0.9, world = { element = "sound", colour = 0.8 } }
end }

return Scenes
