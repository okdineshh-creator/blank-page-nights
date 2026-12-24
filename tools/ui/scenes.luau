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
-- just standing in the town
Scenes.town = { play = function(stage)
	stage.State.play("early")
	stage.UI.start()
	return { settle = 1, world = { element = "sound", colour = 0.8 } }
end }
-- the first minute of the first fight: one spell, the big one and the dodge, and little health left
Scenes.first = { play = function(stage)
	local drawn, Run = fight(stage, "chimewick", "early", { number = 1, kind = "wave", loop = 1, recommended = 60, word = "Fair" }, {
		{ content = "ringer", x = -16, z = -8, max = 260 }, { content = "ringer", x = 8, z = -20, max = 260 },
	})
	stage.State.set({ level = 2, xp = 30 })
	Run.me.hp = Run.me.max * 0.2
	stage.UI.start()
	stage.run(0.6)
	return { settle = 0.6, world = { element = "sound", colour = 0.45, foes = drawn } }
end }
local function during(settle, more)
	return { play = function(stage)
		local out = Scenes.wave.play(stage)
		stage.run(0.4)
		more(stage)
		return { settle = settle, world = out.world }
	end }
end
Scenes.level = during(0.55, function(stage)
	stage.State.set({ level = 7, xp = 40 })
end)
Scenes.spell = during(0.6, function(stage)
	stage.State.set({ level = 10, xp = 40 })
end)
Scenes.reborn = during(1.6, function(stage)
	stage.State.set({ rebirths = 3, level = 1, xp = 0 })
end)
Scenes.pay = during(0.75, function(stage)
	stage.Run.fire("clear", { ink = 340, xp = 128, torn = 0 })
end)
Scenes.payFly = during(0.5, function(stage)
	stage.Run.fire("clear", { ink = 340, xp = 128, torn = 2 })
	stage.State.set({ ink = 640 })
	stage.run(1.05)
	stage.place()
end)
Scenes.keep = during(0.8, function(stage)
	stage.Run.fire("try", { ink = 120, xp = 60 })
end)
Scenes.perfect = during(0.28, function(stage)
	stage.Run.fire("miss", { attack = "x", perfect = true })
end)
-- the tutorial
local function lesson(scene, id, info, settle)
	return { play = function(stage)
		local out = Scenes[scene].play(stage)
		stage.run(0.5)
		stage.place()
		stage.UI.guide(id, info)
		return { settle = settle or 1.1, world = out.world }
	end }
end
Scenes.guideWalk = lesson("town", "walk", { count = 1, of = 6 })
Scenes.guideBarrier = lesson("first", "barrier", { count = 2, of = 6 })
Scenes.guideDodge = lesson("first", "dodge", { count = 4, of = 6 })
Scenes.guideBurst = lesson("first", "burst", { count = 5, of = 6 })
Scenes.guideBook = lesson("town", "book", { count = 6, of = 6 })
Scenes.guideDone = lesson("town", "done", { count = 6, of = 6 }, 0.5)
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
Scenes.chances = page("chances", "mid", nil, "altar")
Scenes.chancesVessel = page("chances", "mid", nil, "library")
Scenes.vessel = page("library", "mid")
Scenes.vesselEarly = page("library", "early")
Scenes.vesselFull = page("library", "late")
Scenes.beasts = page("beasts", "mid")
Scenes.beastsNew = page("beasts", "early")
Scenes.beastsOther = page("beasts", "mid", nil, "smokestack")
Scenes.allies = page("allies", "mid")
Scenes.alliesNew = page("allies", "early")
Scenes.alliesFull = page("allies", "late", function(stage)
	stage.State.set({ squad = { "belfryGuard", "chorister", "ringer", "snipper" } })
	stage.run(0.5)
end)
Scenes.rebirth = page("rebirth", "mid")
Scenes.rebirthReady = page("rebirth", "late")
Scenes.welcome = { play = function(stage)
	stage.State.players.back = function()
		local p = stage.State.players.mid()
		p.offline = { ink = 48200, xp = 3120, seconds = 11520 }
		return p
	end
	return page("welcome", "back", function(more)
		more.run(1.6)
	end).play(stage)
end }
local function boards(player, more)
	return page("boards", player, function(stage)
		stage.State.boards = stage.State.boardsOf()
		stage.State.fire("boards")
		stage.run(0.8)
		if more then
			more(stage)
		end
	end)
end
Scenes.boards = boards("mid")
Scenes.boardsNew = page("boards", "early")
Scenes.collection = page("collection", "mid")
Scenes.settings = page("settings", "mid")
-- the shop. patch = what the player owns and which clocks run
local function shop(patch, detail)
	return page("shop", "mid", function(stage)
		stage.State.set(patch or {})
		stage.run(0.6)
	end, detail)
end
Scenes.shop = shop()
Scenes.shopOwned = shop({ owned = { doubleInk = true, vip = true } }, "everything")
Scenes.shopBoost = shop({ owned = { vip = true }, timers = { power = 1512 } }, "power30")
Scenes.shopLevels = shop(nil, "catchUp")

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

-- a film that turns through the book: tour1 opens it, the others turn to the next page
local TOUR = { "home", "map", "book", "altar", "beasts", "rebirth" }
for i, name in TOUR do
	Scenes["tour" .. i] = { play = function(stage)
		stage.State.play("mid")
		stage.UI.start()
		stage.run(0.3)
		if i > 1 then
			stage.UI.open(TOUR[i - 1])
			stage.run(1.2)
		end
		stage.UI.open(name)
		return { film = 2.3, world = { element = "sound", colour = 0.8 } }
	end }
end

return Scenes
