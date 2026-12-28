--!nocheck
-- What each preview shows. play(stage) sets up made-up data and returns { world, settle, film, bare }.
-- lune run tools/ui/stage <name> <phone|small|tablet|desktop> out.json
local Scenes = {}

Scenes.cover = { play = function(stage)
	local finish = stage.need("UI/Parts/Frontispiece").show()
	stage.run(0.58)
	finish()
	return { settle = 0.17, bare = true }
end }
Scenes.loading = { play = function(stage)
	stage.need("UI/Parts/Frontispiece").show()
	return { settle = 0.63, bare = true, film = 1.45 }
end }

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

-- one icon in every size and on every ground it is used on
Scenes.powerSign = { play = function(stage)
	local Icon, Make, Fit = stage.need("UI/Parts/Icon"), stage.need("UI/Parts/Make"), stage.need("UI/Parts/Fit")
	local C = stage.shared("Theme").Color
	local gui = Fit.layer("Sheet", 1, true)
	local grounds = { C.ink, C.parchment, stage.roblox.Color3.fromHex("7A6A78"), stage.roblox.Color3.fromHex("D8772E") }
	for i, ground in grounds do
		local back = Make.box(gui, stage.roblox.UDim2.fromScale(1, 0.25), stage.roblox.UDim2.fromScale(0, (i - 1) / 4), { BackgroundColor3 = ground })
		for n, name in { "power", "you", "big", "burst", "crown", "damage" } do
			local x = 16 + (n - 1) * 210
			for _, size in { 80, 36, 24, 18, 14 } do
				local icon = Icon.draw(back, name, size, C.gold, C.ink)
				icon.Position = Fit.at(0, x, 0.5, -size / 2)
				x += size + 7
			end
		end
	end
	return { bare = true }
end }

-- the sign on a barrier where it hangs in the world, with everything else that is on the screen then. The camera stands where
-- the real game has it, behind the player and looking 22 degrees down: at the start of a level, in front of the first barrier,
-- in the middle of the first fight and at its end
local function wallSign(name, z, under, wall, power, tilt)
	return { play = function(stage)
		local Fit, Make, Walls, Guide = stage.need("UI/Parts/Fit"), stage.need("UI/Parts/Make"), stage.need("UI/Screens/Walls"), stage.need("UI/Screens/Guide")
		local V3, UDim2 = stage.roblox.Vector3, stage.roblox.UDim2
		Scenes[under].play(stage)
		stage.run(1.2)
		local gui = Fit.layer("Signs", 1, true)
		local down = math.rad(tilt or 21.7)
		local eye = stage.roblox.CFrame.lookAt(V3.new(0, 12.3, z), V3.new(0, 12.3 - math.sin(down), z - math.cos(down)))
		local high = stage.size.h / Fit.unit
		local roof = math.max(if under == "town" or under == "guideWalk" then 8 else 68, Guide.bottom() + 4)
		local place, size, words, fits = Walls.hang(wall, eye, 70, high, roof, under == "wave")
		local p = eye:PointToObjectSpace(place)
		local zoom = stage.size.h / 2 / math.tan(math.rad(35))
		local box = Make.box(gui, Fit.at(0, 380, 0, 140), UDim2.fromOffset(stage.size.w / 2 + p.X / -p.Z * zoom, stage.size.h / 2 - p.Y / -p.Z * zoom), { AnchorPoint = stage.roblox.Vector2.new(0.5, 1) })
		Make.new("UIScale", box, { Scale = size })
		Walls.words(Walls.draw(box, wall, power), words)
		box.Visible = fits
		local screen = if stage.size.h < 420 then "phone" elseif stage.size.h < 500 then "studio" else "desk"
		return { settle = 0.6, world = { element = "sound", colour = 0.8, backdrop = `out/world/real-{screen}-{name}.jpg` } }
	end }
end
local FIRST, NEXT = { x = 0, z = 15, height = 34, recommended = 1250 }, { x = 0, z = -117.5, height = 15, recommended = 2700 }
Scenes.wallFirst = wallSign("start", 58.5, "town", FIRST, 1000)
Scenes.wallNear = wallSign("near", 40.5, "town", FIRST, 1000)
Scenes.wallNext = wallSign("next", -43.5, "wave", NEXT, 3900)
Scenes.wallBoss = wallSign("close", -85, "wave", { x = 0, z = -117.5, height = 15, recommended = 18400, boss = "any" }, 3900)

-- the pieces of loot and the signs of the loop, large
Scenes.loot = { play = function(stage)
	local Icon, Make, Fit = stage.need("UI/Parts/Icon"), stage.need("UI/Parts/Make"), stage.need("UI/Parts/Fit")
	local C = stage.shared("Theme").Color
	local gui = Fit.layer("Sheet", 1, true)
	local back = Make.box(gui, stage.roblox.UDim2.fromScale(1, 1), nil, { BackgroundColor3 = C.ink })
	for i, item in stage.shared("Content").loot do
		local cell = Make.box(back, Fit.at(0, 80, 0, 96), Fit.at(0, 8 + (i - 1) % 9 * 86, 0, 12), { BackgroundColor3 = item.color:Lerp(C.ink, 0.62) })
		Icon.draw(cell, "loot" .. item.shape, 60, item.color, item.color:Lerp(C.ink, 0.62), item.light).Position = Fit.at(0, 10, 0, 6)
		Icon.draw(cell, "loot" .. item.shape, 20, item.color, item.color:Lerp(C.ink, 0.62), item.light).Position = Fit.at(0, 30, 0, 72)
	end
	for i, name in { "bag", "chest", "wall", "forge", "train", "sell", "fell", "luck" } do
		Icon.draw(back, name, 60, C.parchment, C.ink, C.gold).Position = Fit.at(0, 18 + (i - 1) * 90, 0, 140)
		Icon.draw(back, name, 24, C.gold, C.ink, C.white).Position = Fit.at(0, 36 + (i - 1) * 90, 0, 220)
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
		table.insert(drawn, { x = feet.X + stage.corner.X, y = feet.Y, s = feet.Y - head.Y, pic = f.pic or f.content })
	end
	-- the player from behind
	local feet, head = camera:WorldToViewportPoint(V3.new(0, 0, 6)), camera:WorldToViewportPoint(V3.new(0, 5, 6))
	table.insert(drawn, { x = feet.X + stage.corner.X, y = feet.Y, s = feet.Y - head.Y, pic = "back" })
	-- the beast and the book that follow the player
	local view = stage.State.view
	for _, pal in { { id = view.beast, x = -7, y = 0, z = 4, tall = 6 }, { id = view.book, x = 3.4, y = 3.2, z = 6, tall = 2.6 } } do
		if pal.id ~= "" then
			local low, high = camera:WorldToViewportPoint(V3.new(pal.x, pal.y, pal.z)), camera:WorldToViewportPoint(V3.new(pal.x, pal.y + pal.tall, pal.z))
			table.insert(drawn, { x = low.X + stage.corner.X, y = low.Y, s = low.Y - high.Y, pic = pal.id })
		end
	end
	return drawn, Run
end

Scenes.wave = { play = function(stage)
	local drawn, Run = fight(stage, "chimewick", "early", { index = 4, count = 9, kind = "wave", loop = 1, recommended = 110, word = "Wave 4" }, {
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
-- a fight with every Lost Chapter open: the giant beast, the open page and the pen have buttons of their own
Scenes.allChapters = { play = function(stage)
	stage.State.players.thirty = function()
		local p = stage.State.players.late()
		p.rebirths = 30
		p.chapters = { twin = "matchbook", curse = 2, notes = {}, gauge = 1, page = 0, pen = 1e9 }
		return p
	end
	local drawn = fight(stage, "chimewick", "thirty", { index = 4, count = 9, kind = "wave", loop = 1, recommended = 110, word = "Wave 4" }, {
		{ content = "ringer", x = -16, z = -8, max = 260 }, { content = "ringer", x = -6, z = -20, max = 260 }, { content = "ringer", x = 12, z = -9, max = 260 },
	})
	stage.UI.start()
	stage.run(0.6)
	stage.place()
	return { settle = 0.4, world = { element = "sound", colour = 0.45, foes = drawn } }
end }
Scenes.boss = { play = function(stage)
	local drawn, Run = fight(stage, "kilnDeep", "mid", { index = 6, count = 9, kind = "captain", loop = 1, recommended = 2240, word = "Boss", boss = "kilnjaw" }, {
		{ kind = "boss", content = "kilnjaw", x = 0, z = -26, max = 96000, hp = 61400, tall = 15, pic = "crackbell" },
	})
	stage.UI.start()
	stage.run(1.6)
	Run.auto = true
	Run.fire("auto", { on = true })
	Run.cool.skill2 = { ready = stage.sim.now + 6.2, length = 10 }
	Run.cool.special = { ready = stage.sim.now + 2.1, length = 12 }
	Run.boss.hp = 57300
	Run.fire("hit", { id = 1, n = 4100, hp = 57300, big = true, attack = "drownlight.special", foe = Run.boss })
	return { settle = 0.22, world = { element = "glass", colour = 0.64, foes = drawn } }
end }
-- the boss is out of breath
Scenes.bossOpen = { play = function(stage)
	local out = Scenes.boss.play(stage)
	stage.run(0.6)
	stage.Run.fire("open", { id = 1, time = 2, foe = stage.Run.boss })
	out.settle = 0.5
	return out
end }
-- just standing in the town
Scenes.town = { play = function(stage)
	stage.State.play("early")
	stage.UI.start()
	return { settle = 1, world = { element = "sound", colour = 0.8 } }
end }
-- later: a beast trains while its owner looks around
Scenes.townMid = { play = function(stage)
	stage.State.play("mid")
	stage.State.set({ training = { target = "L9S1", beast = "drownlight", since = 1.8e9, rate = 2640, earned = 48210, heat = 5, found = { n = 7, id = "gear" } } })
	stage.UI.start()
	return { settle = 1, world = { element = "sound", colour = 0.8 } }
end }
-- the town with the button to donate
Scenes.townDonate = { play = function(stage)
	local out = Scenes.townMid.play(stage)
	stage.State.set({ donate = { 100, 50, 5 } })
	return out
end }
-- the first minute of the first fight: one spell, the big one and the dodge, and little health left
Scenes.first = { play = function(stage)
	local drawn, Run = fight(stage, "chimewick", "early", { index = 1, count = 9, kind = "wave", loop = 1, recommended = 60, word = "Wave 1" }, {
		{ content = "ringer", x = -16, z = -8, max = 260 }, { content = "ringer", x = 8, z = -20, max = 260 },
	})
	stage.State.set({ skills = { basic = 1, skill1 = 0, skill2 = 0, burst = 1 }, bag = {} })
	Run.me.hp = Run.me.max * 0.2
	stage.UI.start()
	stage.run(0.6)
	return { settle = 0.6, world = { element = "sound", colour = 0.45, foes = drawn } }
end }
-- the very first fight: its slow motion lessons one after the other up to `step`, and the word at its end
local LESSONS = { { "attack", "basic" }, { "dash", "dodge" }, { "ultimate", "ultimate" } }
local function slow(step, over)
	return { play = function(stage)
		local drawn, Run = fight(stage, "chimewick", "early", { index = 1, count = 9, kind = "wave", recommended = 0, opening = true }, {
			{ content = "ringer", x = -16, z = -8, max = 260 }, { content = "ringer", x = 8, z = -20, max = 260 },
		})
		stage.State.set({ opening = true, waves = 0, clan = "", beast = "", skills = { basic = 1, skill1 = 0, skill2 = 0, burst = 1 }, bag = {} })
		Run.me.hp = Run.me.max
		stage.UI.start()
		Run.fire("enter", { opening = true })
		stage.run(1.4)
		for _, lesson in LESSONS do
			stage.place()
			Run.lesson = { step = lesson[1], slot = lesson[2], seconds = 7 }
			Run.fire("lesson", Run.lesson)
			stage.run(0.6)
			stage.place() -- with keys the row has made room for the new button
			if lesson[1] == step then
				break
			end
			stage.run(0.5)
			Run.lesson = nil
			Run.fire("lesson", {})
			stage.run(1)
		end
		if over then
			stage.run(1.6)
			Run.lesson = nil
			Run.fire(if step then "lesson" else "opened", {})
		end
		return { settle = over or 1.7, world = { element = "sound", colour = 0.45, foes = drawn } }
	end }
end
Scenes.lessonAttack = slow("attack")
Scenes.lessonDodge = slow("dash")
Scenes.lessonUltimate = slow("ultimate")
Scenes.lessonDone = slow("dash", 0.14)
Scenes.firstWin = slow(nil, 1.3)
-- the Aura Walk is on: in the town, and between two waves
local function walking(scene)
	return { play = function(stage)
		local out = Scenes[scene].play(stage)
		stage.run(0.6)
		stage.need("Controllers/Stroll").toggle()
		return { settle = 0.9, world = out.world }
	end }
end
local function during(settle, more)
	return { play = function(stage)
		local out = Scenes.wave.play(stage)
		stage.run(0.4)
		more(stage)
		return { settle = settle, world = out.world }
	end }
end
Scenes.level = during(1.1, function(stage)
	stage.State.set({ level = 7 })
end)
-- the beast at your side comes one step closer
Scenes.bond = during(1.1, function(stage)
	stage.State.set({ beast = "drownlight", beasts = { drownlight = { star = 1, rank = "C" } } })
	stage.State.set({ beasts = { drownlight = { star = 2, rank = "C" } } })
end)
-- a beast follows you home, for the first time and once more
for name, e in { follows = { id = "archdrake", tier = "legendary", isNew = true, star = 0 }, followsAgain = { id = "ashimp", tier = "common", isNew = false, star = 2 } } do
	Scenes[name] = during(1.1, function(stage)
		stage.Run.fire("follow", e)
		stage.run(1.7)
	end)
end
Scenes.reborn = during(1.6, function(stage)
	stage.State.set({ rebirths = 3 })
end)
-- the fifth one opens Twin Books: the giant book itself is drawn by the world
Scenes.chapterOpens = during(1.2, function(stage)
	stage.State.view.rebirths = 4
	stage.State.set({ rebirths = 5 })
end)
Scenes.chapterOpen = during(4.6, function(stage)
	stage.State.view.rebirths = 4
	stage.State.set({ rebirths = 5 })
end)
Scenes.pay = during(0.75, function(stage)
	stage.Run.fire("clear", { ink = 340, power = 128, torn = 0 })
end)
Scenes.payFly = during(0.5, function(stage)
	stage.Run.fire("clear", { ink = 340, power = 128, torn = 2 })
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
-- between two waves. e = the wall
local function wall(player, area, level, e, more)
	return { play = function(stage)
		local drawn, Run = fight(stage, area, player, nil, {})
		Run.phase, Run.level, Run.index, Run.count = "gate", level, e.index, e.count
		stage.UI.start()
		stage.run(0.3)
		e.back = if e.back then 1.8e9 + stage.sim.now + e.back else nil -- the server's clock
		Run.gate = e
		Run.fire("gate", e)
		stage.run(if e.back then 1.3 else 0.1)
		if more then
			more(stage)
		end
		return { settle = 0.7, world = { element = "sound", colour = 0.6, foes = drawn } }
	end }
end
Scenes.gate = wall("early", "chimewick", 1, { id = 1, level = 1, index = 5, count = 9, kind = "wave", recommended = 170, open = true, back = 18.6, bonus = 0.16 })
Scenes.auraRun, Scenes.auraTown = walking("gate"), walking("town")
Scenes.gateBoss = wall("mid", "kilnDeep", 9, { id = 1, level = 9, index = 6, count = 9, kind = "captain", boss = "kilnjaw", recommended = 91000, open = true, back = 5.6, bonus = 0.2 })
Scenes.gateWeak = wall("early", "chimewick", 1, { id = 1, level = 1, index = 2, count = 9, kind = "wave", recommended = 2700, weak = true, open = true, back = 18.6, bonus = 0.04 })
Scenes.gateFirst = wall("early", "chimewick", 1, { id = 1, level = 1, index = 1, count = 9, kind = "wave", recommended = 60, bonus = 0 })
Scenes.gateNext = wall("mid", "kilnDeep", 9, { id = 1, level = 10, index = 1, count = 9, kind = "wave", next = true, recommended = 130000, open = true, back = 22, bonus = 0.36 })
Scenes.gateShut = wall("mid", "kilnDeep", 12, { id = 1, level = 13, index = 9, count = 9, kind = "wave", shut = "Rebirth to open Level 13", recommended = 91000, back = 22, bonus = 0.36 })
-- the wave pays while the choice comes in
Scenes.gatePay = wall("early", "chimewick", 1, { id = 1, level = 1, index = 5, count = 9, kind = "wave", recommended = 170, open = true, back = 23.6, bonus = 0.16 }, function(stage)
	stage.Run.fire("clear", { ink = 48, power = 7, torn = 0 })
	stage.run(1)
end)
-- picking things up after a wave
Scenes.take = wall("mid", "kilnDeep", 9, { id = 1, level = 9, index = 5, count = 9, kind = "wave", recommended = 91000, open = true, back = 14, bonus = 0.2 }, function(stage)
	stage.place()
	stage.State.set({ bag = { scrap = 8, shard = 12, gear = 8, bone = 3, feather = 2, glassFang = 1 } })
	stage.Run.fire("take", { list = { { item = "scrap", n = 2 }, { item = "shard", n = 1 }, { item = "gear", n = 1 }, { item = "feather", n = 1 } }, count = 34, room = 55 })
	stage.run(-0.3)
end)
-- a full bag wears a plus, and a tap on it leads to more room
Scenes.bagFull = wall("mid", "kilnDeep", 9, { id = 1, level = 9, index = 5, count = 9, kind = "wave", recommended = 91000, open = true, back = 14, bonus = 0.2 }, function(stage)
	stage.State.set({ bag = { scrap = 30, shard = 22, gear = 18 } })
	stage.run(0.6)
end)
-- a strong player races through the waves: the clock, and what was found below it
local RINGERS = { { content = "ringer", x = -16, z = -8, max = 260 }, { content = "ringer", x = -6, z = -20, max = 260 }, { content = "belfryGuard", pic = "ringer", x = 12, z = -16, max = 640, tall = 6 } }
Scenes.race = { play = function(stage)
	local race = { from = 1.8e9 + stage.sim.now - 21.4, waves = 17 }
	local round = { index = 4, count = 9, kind = "wave", loop = 1, recommended = 110, word = "Wave 4", race = race, known = true }
	local drawn, Run = fight(stage, "chimewick", "mid", round, RINGERS)
	Run.race = race
	stage.UI.start()
	stage.run(0.3)
	Run.fire("round", round)
	Run.fire("follow", { id = "drownlight", tier = "rare", isNew = true })
	stage.run(1.2)
	stage.place()
	Run.fire("take", { list = { { item = "feather", n = 1 }, { item = "scale", n = 1 } }, count = 34, room = 55 })
	stage.run(0.1)
	Run.fire("take", { list = { { item = "feather", n = 1 } }, count = 35, room = 55 })
	stage.run(0.5)
	return { settle = 0.35, world = { element = "sound", colour = 0.45, foes = drawn } }
end }
-- three notes to pick from after a boss, while the reward still counts up
Scenes.notes = { play = function(stage)
	stage.State.players.noted = function()
		local p = stage.State.players.mid()
		p.chapters = { notes = {}, offer = { "nib", "hourglass", "pockets" }, til = 1.8e9 + stage.sim.now + 9 }
		return p
	end
	local drawn, Run = fight(stage, "chimewick", "noted", { index = 4, count = 9, kind = "wave", loop = 1, recommended = 110, word = "Wave 4" }, {})
	Run.phase = "gate"
	stage.UI.start()
	stage.run(0.4)
	Run.fire("clear", { ink = 480, power = 72, torn = 1 })
	stage.run(1)
	return { settle = 0.3, world = { element = "sound", colour = 0.45, foes = drawn } }
end }
-- the end of a run
local function over(player, e, settle, seconds)
	return { play = function(stage)
		local out = Scenes.wave.play(stage)
		stage.State.play(player)
		stage.run(0.3)
		stage.Run.fire("over", e)
		stage.Run.area = nil
		if e.how == "home" then
			stage.Run.fire("leave", {})
		end
		stage.run(seconds or 0.1)
		return { settle = settle, world = out.world }
	end }
end
local BROUGHT = { { id = "scrap", n = 6 }, { id = "shard", n = 11 }, { id = "gear", n = 7 }, { id = "bone", n = 3 }, { id = "feather", n = 1 }, { id = "glassFang", n = 1 } }
Scenes.fell = over("mid", { how = "fell", level = 9, index = 5, recommended = 91000, power = 1240, ink = 8600, seconds = 412, things = BROUGHT }, 2.4)
Scenes.fellNew = over("early", { how = "fell", level = 1, index = 2, recommended = 2700, power = 14, ink = 40, seconds = 60, things = {} }, 1.4)
Scenes.fellBoss = over("mid", { how = "fell", level = 9, index = 4, boss = "mid", recommended = 5200, power = 14, ink = 40, seconds = 60, things = BROUGHT }, 2.4) -- strong enough, but never dodged
Scenes.homeSafe = over("mid", { how = "home", level = 9, index = 5, power = 1240, ink = 8600, seconds = 412, things = BROUGHT }, 1.6, 0.6)
Scenes.homeEmpty = over("early", { how = "home", level = 1, index = 2, power = 14, ink = 40, seconds = 60, things = {} }, 1.6, 0.6)
-- the tutorial
local function lesson(scene, id, info, settle)
	return { play = function(stage)
		local out = Scenes[scene].play(stage)
		stage.run(0.5)
		stage.place()
		stage.UI.guide(id, info)
		stage.run(0.4)
		stage.place() -- the buttons have made room for the line
		return { settle = (settle or 1.1) - 0.4, world = out.world }
	end }
end
Scenes.guideWalk = lesson("town", "walk", { count = 1, of = 6 })
Scenes.guideBarrier = lesson("gateFirst", "barrier", { count = 2, of = 9 })
Scenes.guideDodge = lesson("first", "dodge", { count = 4, of = 6 })
Scenes.guideBurst = lesson("first", "burst", { count = 5, of = 6 })
Scenes.guideLoot = lesson("gate", "loot", { count = 6, of = 9 })
Scenes.guideChoice = lesson("gate", "choice", { count = 7, of = 9 })
Scenes.guideHome = lesson("gate", "home", { count = 8, of = 9 })
Scenes.guideForge = lesson("town", "forge", { count = 9, of = 9 })
Scenes.guideDone = lesson("town", "done", { count = 6, of = 6 }, 0.5)
Scenes.waveCard = { play = function(stage)
	local drawn, Run = fight(stage, "chimewick", "early", { index = 4, count = 9, kind = "wave", loop = 1, recommended = 110, word = "Wave 4" }, {})
	stage.UI.start()
	stage.run(0.3)
	Run.fire("round", Run.round)
	return { settle = 0.6, world = { element = "sound", colour = 0.45, foes = drawn } }
end }
Scenes.bossCard = { play = function(stage)
	local drawn, Run = fight(stage, "kilnDeep", "mid", { index = 6, count = 9, kind = "captain", loop = 1, recommended = 2240, word = "Boss", boss = "kilnjaw" }, {
		{ kind = "boss", content = "kilnjaw", x = 0, z = -26, max = 96000, tall = 15, pic = "crackbell" },
	})
	stage.UI.start()
	stage.run(0.3)
	Run.fire("round", Run.round)
	return { settle = 0.8, world = { element = "glass", colour = 0.64, foes = drawn } }
end }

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
Scenes.bagMore = wall("mid", "kilnDeep", 9, { id = 1, level = 9, index = 5, count = 9, kind = "wave", recommended = 91000, back = 14, bonus = 0.2 }, function(stage)
	stage.State.set({ bag = { scrap = 30, shard = 22, gear = 18 } })
	stage.run(0.6)
	press(stage, "Bag")
	stage.run(0.9)
end)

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
Scenes.map2 = page("map", "mid", nil, 2)
Scenes.mapNew = page("map", "early")
Scenes.mapShut = page("map", "mid", nil, 13)
Scenes.mapLate = page("map", "late")

-- the same with a controller in the hand: the gold frame shows which button is chosen
local function pad(name, player, after)
	return { play = function(stage)
		stage.Input.device = "pad"
		stage.State.play(player)
		stage.UI.start()
		stage.run(0.3)
		stage.UI.open(name)
		stage.run(1)
		if after then
			after(stage)
			stage.run(0.4)
		end
		local chosen = assert(stage.service("GuiService").SelectedObject, "nothing is chosen")
		local frame = stage.Keys.frame:Clone()
		frame.ZIndex = 20
		frame.Parent = chosen
		return { settle = 0.7, world = { element = "sound", colour = 0.8 } }
	end }
end
Scenes.padHome = pad("home", "mid")
Scenes.padForge = pad("forge", "mid")

-- ───────────── the first minute ─────────────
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

Scenes.sell = page("loot", "mid")
Scenes.sellNew = page("loot", "early")
Scenes.forge = page("forge", "mid")
Scenes.forgeNew = page("forge", "early")
-- the very first forging: a new player with four scraps of paper
local function newcomer(stage)
	stage.State.set({ forges = 0, loot = { scrap = 4 }, beasts = {}, beast = "", ups = {}, lucky = 0, ultra = 0 })
	stage.run(3.4) -- the line before it is over
end
-- the line before it, in the dark
local function hello(settle)
	return { play = function(stage)
		stage.State.play("early")
		stage.State.set({ forges = 0, loot = { scrap = 4 }, beasts = {}, beast = "" })
		stage.UI.start()
		stage.run(0.3)
		stage.UI.open("forge")
		return { settle = settle, world = { element = "sound", colour = 0.8 } }
	end }
end
Scenes.forgeHello = hello(1.6)
Scenes.forgeHelloEnd = hello(2.7)
Scenes.forgeFirst = page("forge", "early", newcomer)
Scenes.forgeFirstFull = page("forge", "early", function(stage)
	newcomer(stage)
	for _ = 1, 4 do
		press(stage, "Paper Scrap")
		stage.run(0.5)
	end
	stage.run(1)
end)
-- a picture of the real forge, if tools/library has drawn one for this screen
local function forgeBack(stage)
	for name, size in { phone = 812, small = 667, tablet = 1024, desktop = 1920, studio = 1362 } do
		if stage.size.w == size then
			return `out/ui/back-{name}.jpg` -- tools/ui/backs.py draws them
		end
	end
	return nil
end
-- five emblems lie in it, two pairs of neighbours match
Scenes.forgeFull = { play = function(stage)
	stage.State.play("mid")
	stage.State.set({ loot = { scrap = 182, shard = 96, gear = 44, bone = 21, feather = 13, scale = 9, horn = 6, gem = 4, frostTear = 1 }, lucky = 3 })
	stage.UI.start()
	stage.run(0.3)
	stage.UI.open("forge")
	stage.run(1)
	for _, name in { "Bright Feather", "Bright Feather", "Dawn Gem", "Deep Scale", "Deep Scale", "Lucky Ink" } do
		press(stage, name)
		stage.run(0.8)
	end
	return { settle = 0.7, world = { element = "sound", colour = 0.8, backdrop = forgeBack(stage) } }
end }
-- One forging from the first emblem to the fire, with a finger, for tools/ui/forgefilm.py. notes = every call to the forge
-- and every sound with its second, so that the real forge can be filmed doing the same
local function forging(begin, story, seconds)
	return { play = function(stage)
		local Library, Sound = stage.need("Library"), stage.need("Controllers/Sound")
		local function find(name)
			for _, item in stage.player:FindFirstChild("PlayerGui").Forge:GetDescendants() do
				if item.Name == name and item:IsA("TextButton") then
					return item
				end
			end
			error("no button called " .. name)
		end
		local function carry(at, name, bowl)
			stage.later(at, function()
				stage.place()
				local to = find("Socket" .. bowl)
				stage.drag(find(name), to.AbsolutePosition + to.AbsoluteSize / 2, 0.5)
			end)
		end
		local function touch(at, name, hold)
			stage.later(at, function()
				stage.drag(find(name), nil, hold or 0.15)
				if not hold then
					stage.tap(find(name))
				end
			end)
		end
		begin(stage)
		stage.UI.start()
		stage.run(0.5)
		stage.UI.open("forge")
		story(carry, touch)
		return { film = seconds, notes = function(began)
			local out = { calls = {}, sounds = {} }
			for i, call in Library.calls do
				out.calls[i] = { math.max(0, call[1] - began), call[2], call[3], call[4] }
			end
			for i, sound in Sound.log do
				out.sounds[i] = { sound[1] - began, sound[2], sound[3], sound[4] }
			end
			return out
		end }
	end }
end
-- what the player of tools/loop.sh carries home, so that both films fit together
local function home(stage, row, wait)
	stage.shared("Content/Grind").Forge.sure = true
	stage.State.play("mid")
	stage.State.set({
		loot = { shard = 8, bone = 9, feather = 14, horn = 3, gem = 5, frostTear = 1 }, ultra = 1, lucky = 1, ups = {}, kills = 0, forges = 9,
		forgeRow = row, forgeAt = 1.8e9 + stage.sim.now + wait,
	})
end
Scenes.forgeFilm = forging(function(stage)
	home(stage, 1, 2210)
end, function(carry, touch)
	carry(1, "Dawn Gem", 3)
	carry(1.95, "Bright Feather", 1)
	carry(2.95, "Bright Feather", 2)
	touch(3.95, "Bright Feather")
	touch(4.6, "Frost Tear")
	touch(5.75, "Ultra Luck")
	touch(6.95, "Gold", 1.35)
end, 8.6)
-- three beasts were forged, now it rests
Scenes.restFilm = forging(function(stage)
	home(stage, 3, 1534)
end, function(carry, touch)
	carry(1, "Dawn Gem", 3)
	touch(1.8, "Bright Feather")
	touch(2.3, "Bright Feather")
end, 4)
-- the very first one: four scraps of paper, and the beast is certain
Scenes.firstFilm = forging(function(stage)
	stage.State.play("early")
	stage.State.set({ book = "matchbook", books = { matchbook = { n = 1 } } })
	newcomer(stage)
end, function(carry, touch)
	carry(2.2, "Paper Scrap", 1)
	carry(3.4, "Paper Scrap", 2)
	touch(4.6, "Paper Scrap")
	touch(5.3, "Paper Scrap")
	touch(6.9, "Gold", 1.35)
end, 8.5)
Scenes.forgeLate = page("forge", "late")
-- Devil Ink still covers seven forges
Scenes.forgeDevil = page("forge", "mid", function(stage)
	stage.State.set({ devil = 7 })
	stage.run(1)
end)
-- emblems from three levels and three Devil Emblems, and a beast that was forged on level 3
local MANY = { scrap = 182, shard = 96, gear = 44, ["scrap.2"] = 60, ["shard.2"] = 88, ["bone.2"] = 31, ["feather.2"] = 12, ["scale.3"] = 24, ["feather.3"] = 33, ["bone.3"] = 48, ["gem.3"] = 3, ["bellTongue.3"] = 4, devilEmblem = 3 }
local function levels(stage)
	local beasts = table.clone(stage.State.view.beasts)
	beasts.drownlight = { star = 1, bond = 312, rank = "C", train = 5200, factor = 1.15, level = 3 }
	stage.State.set({ loot = MANY, beasts = beasts, paidLuck = true })
	stage.run(0.8)
end
Scenes.sellLevels = page("loot", "mid", levels)
Scenes.enhanceLevels = page("enhance", "mid", levels)
Scenes.beastsLevels = page("beasts", "mid", levels)
Scenes.forgeLevels = page("forge", "mid", function(stage)
	levels(stage)
	press(stage, "Gold")
	stage.run(1.8)
end)
Scenes.forgeRite = page("forge", "mid", function(stage)
	levels(stage)
	for _ = 1, 3 do
		press(stage, "Devil Emblem")
		stage.run(0.7)
	end
	press(stage, "Gold")
	stage.run(1.5)
end)
-- the sure forge: the luck reaches one rank, three beasts in a row, and then the forge rests. shop = the way on for Robux is sold
local function sure(stage, row, wait, shop, more)
	stage.shared("Content/Grind").Forge.sure = true
	if not shop then
		stage.shared("Content").shopItem.hotForge = nil
	end
	levels(stage)
	stage.State.set({ forgeRow = row, forgeAt = if wait > 0 then 1.8e9 + stage.sim.now + wait else 0 })
	stage.State.set(more or {})
	stage.run(0.5)
end
Scenes.forgeSure = page("forge", "mid", function(stage)
	sure(stage, 1, 2293, true)
	press(stage, "Gold")
	stage.run(1.8)
end)
Scenes.forgeSureNew = page("forge", "mid", function(stage)
	sure(stage, 0, 0, true)
	press(stage, "LevelUp")
	stage.run(0.5)
	press(stage, "LevelUp")
	stage.run(0.5)
	for _ = 1, 3 do
		press(stage, "Dawn Gem")
		stage.run(0.4)
	end
	press(stage, "Gold")
	stage.run(1.8)
end)
Scenes.forgeSureEmpty = page("forge", "mid", function(stage)
	sure(stage, 2, 2293, true)
end)
Scenes.forgeSureUltra = page("forge", "mid", function(stage)
	sure(stage, 1, 2293, true, { ultra = 2 })
	press(stage, "Ultra Luck")
	stage.run(0.5)
	press(stage, "Gold")
	stage.run(1.8)
end)
Scenes.forgeHot = page("forge", "mid", function(stage)
	sure(stage, 0, 0, true, { forgeFree = 1.8e9 + stage.sim.now + 82740 })
	press(stage, "Gold")
	stage.run(1.8)
end)
Scenes.forgeRest = page("forge", "mid", function(stage)
	sure(stage, 3, 2293, false)
end)
Scenes.forgeRestSold = page("forge", "mid", function(stage)
	sure(stage, 3, 900, true)
	press(stage, "Paper Scrap")
	stage.run(1)
end)
-- the list of everything that can come out, with five emblems in the sure forge
local function listed(wait, more, up)
	return page("forge", "mid", function(stage)
		sure(stage, 1, wait, true, more and more(stage))
		for _ = 1, up or 0 do
			press(stage, "LevelUp")
			stage.run(0.5)
		end
		press(stage, "Gold")
		stage.run(1.8)
		press(stage, "Details")
		stage.run(1)
	end)
end
Scenes.chancesSure = listed(2293)
Scenes.chancesSureDevil = listed(2293, nil, 2)
Scenes.chancesHot = listed(0, function(stage)
	return { forgeFree = 1.8e9 + stage.sim.now + 82740 }
end)
Scenes.pages = page("pages", "mid")
Scenes.upgrades = page("power", "mid")
Scenes.upgradesMore = page("power", "mid", function(stage)
	press(stage, "Leaf")
	stage.run(0.6)
end)
Scenes.enhance = page("enhance", "mid")
Scenes.enhanceNew = page("enhance", "early", function(stage)
	stage.State.set({ beasts = {}, beast = "" })
	stage.run(0.5)
end)
Scenes.skills = page("skills", "mid")
Scenes.train = page("train", "mid")
-- the grinding page with one station chosen, before the first rebirth
local function grind(detail, patch)
	return { play = function(stage)
		stage.State.play("mid")
		stage.State.set({ rebirths = 0 })
		stage.State.set(patch or {})
		stage.UI.start()
		stage.run(0.3)
		stage.UI.open("train", detail)
		stage.run(1)
		return { settle = 0.7, world = { element = "sound", colour = 0.8 } }
	end }
end
Scenes.trainOn = grind(nil, { training = { target = "L5S3", beast = "drownlight", since = 1.8e9, rate = 2640, earned = 48210, heat = 5, found = { n = 7, id = "gear" } } })
Scenes.chancesStation = { play = function(stage)
	stage.State.play("mid")
	stage.State.set({ rebirths = 0 })
	stage.UI.start()
	stage.run(0.3)
	stage.UI.open("chances", "station:L5P")
	stage.run(1)
	return { settle = 0.7, world = { element = "sound", colour = 0.8 } }
end }
Scenes.trainBuy = grind("L5P")
Scenes.trainShut = grind("L4S4", { level = 4 })
Scenes.trainRebirth = grind("R2", { rebirths = 2 })
Scenes.trainNew = page("train", "early")
Scenes.book = page("book", "mid")
Scenes.bookEarly = page("book", "early", nil, "blankBook")
Scenes.bookLate = page("book", "late", nil, "matchbook")
-- with Twin Books open: the second one, and one more that could be it
for name, look in { bookTwin = "second", bookOther = "other" } do
	Scenes[name] = { play = function(stage)
		local second, other = "", ""
		stage.State.players.twin = function()
			local p = stage.State.players.late()
			for id in p.books do
				if id ~= p.book and second == "" then
					second = id
				elseif id ~= p.book then
					other = id
				end
			end
			p.chapters = { twin = second, curse = 0, notes = {}, gauge = 0 }
			return p
		end
		stage.State.players.twin()
		return page("book", "twin", nil, if look == "second" then second else other).play(stage)
	end }
end
Scenes.altar = page("altar", "mid")
Scenes.altarEarly = page("altar", "early")
Scenes.chances = page("chances", "mid", nil, "altar")
Scenes.chancesForge = page("chances", "mid", nil, "forge")
Scenes.chancesVessel = page("chances", "mid", nil, "library")
Scenes.vessel = page("library", "mid")
Scenes.vesselEarly = page("library", "early")
Scenes.vesselFull = page("library", "late")
Scenes.beasts = page("beasts", "mid")
Scenes.beastsNew = page("beasts", "early")
Scenes.beastsOther = page("beasts", "mid", nil, "cairnhorn")
-- the beasts that follow you after a boss, once they are open in Content/Tiers
local function followed(stage)
	stage.State.set({ beasts = { emberhound = { rank = "F", star = 1, level = 1 }, cairnhorn = { rank = "D", star = 2, level = 1 }, cinderhound = { rank = "F", star = 1, level = 1 }, archdrake = { rank = "S", star = 0, level = 2 } }, beast = "archdrake" })
end
Scenes.beastsTier = page("beasts", "mid", followed, "archdrake")
Scenes.beastsTierNew = page("beasts", "mid", followed, "veilstalker")
Scenes.chancesBoss = page("chances", "mid", nil, "boss")
Scenes.beastsLate = page("beasts", "late")
Scenes.beastsDevil = page("beasts", "mid", nil, "overlord")
Scenes.allies = page("allies", "mid")
Scenes.alliesNew = page("allies", "early")
Scenes.alliesFull = page("allies", "late", function(stage)
	stage.State.set({ squad = { "belfryGuard", "chorister", "ringer", "snipper" } })
	stage.run(0.5)
end)
Scenes.rebirth = page("rebirth", "mid")
Scenes.rebirthReady = page("rebirth", "late")
-- the ninth one: the next rebirth opens a chapter
for name, rebirths in { rebirthNine = 9, rebirthLast = 29 } do
	Scenes[name] = { play = function(stage)
		stage.State.players[name] = function()
			local p = stage.State.players.late()
			p.rebirths, p.level = rebirths, 6 * (rebirths + 1)
			return p
		end
		return page("rebirth", name).play(stage)
	end }
end
Scenes.welcome = { play = function(stage)
	stage.State.players.back = function()
		local p = stage.State.players.mid()
		p.offline = { ink = 48200, power = 6120, seconds = 11520 }
		return p
	end
	return page("welcome", "back", function(more)
		more.run(1.6)
	end).play(stage)
end }
-- every amount there is a donation product for, biggest first, as the server sends them
local GIVE = { 10000, 9000, 8000, 7000, 6000, 5000, 4000, 3000, 2000, 1000, 900, 800, 700, 600, 500, 400, 300, 200, 100, 90, 80, 70, 60, 50, 40, 30, 20, 14, 13, 12, 11, 10, 9, 8, 7, 6, 5 }
local function boards(kind, rows)
	return { play = function(stage)
		stage.State.boards = if rows then rows else stage.State.boardsOf()
		return page("boards", "mid", nil, kind).play(stage)
	end }
end
Scenes.boards = boards("power")
Scenes.boardsDonated = { play = function(stage)
	stage.State.players.giver = function()
		local p = stage.State.players.mid()
		p.donate = GIVE
		return p
	end
	stage.State.boards = stage.State.boardsOf()
	return page("boards", "giver", nil, "donated").play(stage)
end }
Scenes.boardsTime = boards("time")
-- the donation page: every amount, a number of your own, one that does not work with the seven amounts alone, and before
-- there are products, for the owner and for everybody else
local function donate(have, given, wish)
	return { play = function(stage)
		stage.State.players.giver = function()
			local p = stage.State.players.mid()
			p.donate, p.stats = have, { donated = given }
			return p
		end
		stage.State.boards = stage.State.boardsOf()
		return page("donate", "giver", function()
			if wish then
				for _, box in stage.player:FindFirstChild("PlayerGui"):GetDescendants() do
					if box:IsA("TextBox") then
						box.Text = wish
						box:GetPropertyChangedSignal("Text"):Fire()
					end
				end
				stage.run(0.4)
			end
		end).play(stage)
	end }
end
Scenes.donate = donate(GIVE, 130)
Scenes.donateOwn = donate(GIVE, 0, "137")
Scenes.donateSeven = donate({ 100, 80, 50, 30, 20, 10, 5 }, 1250, "137")
Scenes.donateOwner = donate({}, 0)
Scenes.donateNone = donate(nil, 0)
Scenes.boardsNew = page("boards", "early")
Scenes.collection = page("collection", "mid")
Scenes.settings = page("settings", "mid")
-- the gifting menu of the owner, one picture for each chapter
local function gifts(tab, press)
	return { play = function(stage)
		stage.player:SetAttribute("TestTools", true)
		for i, name in { "Kestrel_09", "Mo", "ThornQueen", "InkWizard2015", "SaltyHeron", "xX_LongestNameEver_Xx", "Pip", "Lantern_Lou", "BookwormBen" } do
			stage.sim:join(name, 200 + i).DisplayName = name
		end
		return page("gifts", "mid", function()
			for _, word in press do
				for _, thing in stage.player:FindFirstChild("PlayerGui"):GetDescendants() do
					if thing.Name == word and thing:IsA("TextButton") and word ~= "Title" then
						stage.tap(thing)
						break
					elseif thing.Name == word and thing:IsA("TextBox") then
						thing.Text = if word == "Title" then "The Ink Emperor" else "Biscuit"
						break
					end
				end
				stage.run(0.2)
			end
		end, tab).play(stage)
	end }
end
Scenes.giftsTitle = gifts("title", { "ThornQueen", "Colour Crimson", "Title" })
Scenes.giftsCape = gifts("cape", { "Kestrel_09", "Cloth Night", "owl" })
Scenes.giftsBeast = gifts("beast", { "Mo", "right" })
Scenes.giftsStation = gifts("station", { "Pip", "Level 10", "Level 10", "Level 1", "x1.6K" })
Scenes.giftsMore = gifts("other", { "Pip", "SS emblem" })
Scenes.giftArrives = { play = function(stage)
	local out = Scenes.town.play(stage)
	stage.State.set({ gift = { news = { id = "", line = "" } } })
	stage.run(0.3)
	stage.State.set({ gift = { news = { id = "1", line = "the title The Ink Emperor" } } })
	stage.run(0.5)
	return { settle = 0.6, world = out.world }
end }
-- the shop. patch = what the player owns and which clocks run
local function shop(patch, detail)
	return page("shop", "mid", function(stage)
		stage.State.set(patch or {})
		stage.run(0.6)
	end, detail)
end
Scenes.shop = shop()
Scenes.shopDevil = shop(nil, "devilInk")
Scenes.shopLucky = shop(nil, "luckyInk")
Scenes.shopUltra = shop(nil, "ultraLuck")
Scenes.shopUltra5 = shop(nil, "ultraLuck5")
Scenes.shopHot = { play = function(stage)
	stage.shared("Content/Grind").Forge.sure = true
	return shop(nil, "hotForge").play(stage)
end }
Scenes.shopOwned = shop({ owned = { doubleInk = true, vip = true } }, "everything")
Scenes.shopBoost = shop({ owned = { vip = true }, timers = { power = 1512 } }, "power30")
Scenes.shopLevels = shop(nil, "catchUp")

-- the walk-up signs side by side, messages and cutscene bands
Scenes.signs = { play = function(stage)
	stage.State.play("mid")
	local Prompts, Fit = stage.need("UI/Screens/Prompts"), stage.need("UI/Parts/Fit")
	local gui = Fit.layer("Sheet", 1)
	for i, p in { { "sell", "The Relic Trader", "Sell loot", "E" }, { "forge", "The Forge", "Forge", "" }, { "skills", "The Spell Oak", "Learn", "" }, { "bag", "Your Bag", "Open", "" }, { "train", "Training Yard", "Train a beast", "" }, { "rebirth", "Rebirth Bell", "Be reborn", "" }, { "area:chimewick", "", "Go in", "E" }, { "area:kilnDeep", "", "Go in", "" }, { "area:sleepingGiant", "", "Go in", "E" } } do
		local cell = stage.need("UI/Parts/Make").box(gui, Fit.at(0, 238, 0, 74), Fit.at(0.5, -370 + ((i - 1) % 3) * 246, 0, 110 + ((i - 1) // 3) * 80))
		Prompts.draw(cell, p[1], p[2], p[3], p[4])
	end
	stage.UI.toast("Matchbook joined your books", "good")
	stage.UI.toast("Not enough ink", "bad")
	stage.UI.bars(true)
	return { settle = 0.9, world = { element = "sound", colour = 0.8 } }
end }

-- what floats above players
-- the big signs in the world: every place of the town, and stations in every state
Scenes.places = { play = function(stage)
	local Fit, Make = stage.need("UI/Parts/Fit"), stage.need("UI/Parts/Make")
	local Places = stage.need("UI/Screens/Places")
	stage.State.play("mid")
	stage.State.set({ rebirths = 0, training = { target = "L1S4", rate = 2640, earned = 48210, heat = 5 } })
	local gui = Fit.layer("Signs", 1)
	local V2 = stage.roblox.Vector2
	local function cell(i, y, many, size)
		local box = Make.box(gui, Fit.at(0, 230, 0, 124), Fit.at((i - 0.5) / many, 0, 0, y), { AnchorPoint = V2.new(0.5, 0) })
		Make.new("UIScale", box, { Scale = size or 1 })
		return box
	end
	local E, C = stage.shared("Content").element, stage.shared("Theme").Color
	for i, p in { { "Sell", "sell", E.earth.main }, { "Enhance", "up", E.water.main }, { "Skills", "luck", E.storm.main }, { "Forge", "forge", C.gold }, { "Grimoires", "book", E.fire.main }, { "Leaders", "crown", C.goldPale } } do
		Places.town(cell(i, 4, 6, if i > 3 then 0.8 else 1), p[1], p[2], p[3])
	end
	local Posts = stage.need("UI/Parts/Posts")
	for i, id in { "L1S2", "L1S4", "L1R1", "L1R2", "L1P", "L5S1", "R2" } do
		Places.station(cell(i, 176, 7), stage.State.view, Posts.get(stage.State.view, id))
	end
	return { world = "town", settle = 0.6 }
end }

-- the same signs where they really stand, over the first steps of the grinding hill. The camera stands behind the player as in
-- the game: in front of the hill, and on its first step. The stations themselves are built by Controllers/Stands, not here
local function hill(name, x, z, h)
	return { play = function(stage)
		local Fit, Make = stage.need("UI/Parts/Fit"), stage.need("UI/Parts/Make")
		local Places, Posts = stage.need("UI/Screens/Places"), stage.need("UI/Parts/Posts")
		local V3, UDim2 = stage.roblox.Vector3, stage.roblox.UDim2
		stage.State.play("early")
		stage.State.set({ waves = 40 })
		stage.UI.start()
		stage.run(1.2)
		local gui = Fit.layer("Signs", 1, true)
		local down = math.rad(21.7)
		local cam = stage.roblox.CFrame.lookAt(V3.new(x, h, z), V3.new(x + math.cos(down), h - math.sin(down), z))
		local zoom = stage.size.h / 2 / math.tan(math.rad(35))
		local rows = { { 18, -18, 46, -46 }, { 57, 32, -32, -57 } } -- as in src/world/Grinding
		local signs, posts = {}, {}
		for i = 1, 8 do
			local post, step = Posts.at(stage.State.view, string.format("Station%02d", i)), (i - 1) // 4
			local function see(at)
				local p = cam:PointToObjectSpace(at)
				return V3.new(stage.size.w / 2 + p.X / -p.Z * zoom, stage.size.h / 2 - p.Y / -p.Z * zoom, -p.Z)
			end
			local spot = V3.new(121 + step * 22, (step + 1) * 7, 84 - rows[step + 1][(i - 1) % 4 + 1])
			local far = (spot - cam.Position).Magnitude
			local lift = Places.hang(spot, V3.new(8, if post.price then 15 else 12, 0), true, Places.near(far), see)
			local p = see(spot + lift)
			if p.Z > 4 then
				local one = { x = p.X, y = p.Y, far = far, word = Posts.times(post), big = Places.letters(post) }
				table.insert(signs, one)
				posts[one] = post
			end
		end
		for one, how in Places.arrange(signs, stage.roblox.Vector2.new(0, 0)) do
			if how ~= "none" then
				local box = Make.box(gui, Fit.at(0, 230, 0, 124), UDim2.fromOffset(one.x, one.y), { AnchorPoint = stage.roblox.Vector2.new(0.5, 0.5), ZIndex = 200 - math.floor(one.far) })
				Make.new("UIScale", box, { Scale = Places.near(one.far) })
				Places.station(box, stage.State.view, posts[one])
			end
		end
		local screen = if stage.size.h < 420 then "phone" else "desk"
		return { settle = 0.6, world = { element = "sound", colour = 0.8, backdrop = `out/world/real-{screen}-{name}.jpg` } }
	end }
end
Scenes.hillRow = hill("hillFront", 80, 84, 12.3)
Scenes.hillSide = hill("hillStep", 104, 72, 19.3)

-- the signs of the town from where a new player arrives, and from the middle to both sides
local PLACES = {
	{ "forge", 58, 5, 110 }, { "sell", 26, 5, 42 }, { "enhance", 36, 5, 56 }, { "power", 38, 5, 72 }, { "library", 65, 5, 39 }, { "train", 79, 8, 111 },
	{ "bag", 45, 4, 115 }, { "altar", -60, 5, 74 }, { "skills", -55, 5, 100 }, { "rebirth", -41, 5, 126 }, { "boards", -66, 5, 44 },
}
local function lobby(camera, name)
	return { play = function(stage)
		local Fit, Make, Places = stage.need("UI/Parts/Fit"), stage.need("UI/Parts/Make"), stage.need("UI/Screens/Places")
		local V3, UDim2 = stage.roblox.Vector3, stage.roblox.UDim2
		stage.State.play("early")
		stage.UI.start()
		stage.run(1.2) -- until the buttons have come in
		local gui = Fit.layer("Signs", 1, true)
		local cam = stage.roblox.CFrame.lookAt(V3.new(table.unpack(camera[1])), V3.new(table.unpack(camera[2])))
		local zoom = stage.size.h / 2 / math.tan(math.rad(35))
		-- nothing measures the buttons here, so their places are worked out by hand
		for _, button in Places.keep do
			local size = stage.roblox.Vector2.new(button.Size.X.Offset, button.Size.Y.Offset)
			local inRow = button.Name:sub(1, 4) ~= "Town"
			button.AbsoluteSize = size
			local corner = if inRow then stage.roblox.Vector2.new(-size.X, 0) else stage.roblox.Vector2.new(button.Position.X.Offset, button.Position.Y.Offset) - size * button.AnchorPoint
			button.AbsolutePosition = stage.roblox.Vector2.new(stage.size.w, 0) + corner
		end
		local signs, look = {}, {}
		for _, one in PLACES do
			local p = cam:PointToObjectSpace(V3.new(one[2], one[3] + 16, one[4]))
			if p.Z < 0 then
				local sign = { x = stage.size.w / 2 + p.X / -p.Z * zoom, y = stage.size.h / 2 - p.Y / -p.Z * zoom, far = p.Magnitude, word = Places.signs[one[1]].word }
				table.insert(signs, sign)
				look[sign] = Places.signs[one[1]]
			end
		end
		for sign, room in Places.arrange(signs, stage.roblox.Vector2.zero) do
			if room ~= "none" then
				local box = Make.box(gui, Fit.at(0, 230, 0, 124), UDim2.fromOffset(sign.x, sign.y), { AnchorPoint = stage.roblox.Vector2.new(0.5, 0.5), ZIndex = 300 - math.floor(sign.far) })
				Make.new("UIScale", box, { Scale = Places.size(sign.far) })
				Places.town(box, sign.word, look[sign].icon, look[sign].color, room == "icon")
			end
		end
		return { settle = 0.6, world = { element = "sound", colour = 0.8, backdrop = `out/world/lobby-{name}.jpg` } }
	end }
end
Scenes.townArrive = lobby({ { 0, 13, 90 }, { 0, 7, 50 } }, "arrive")
Scenes.townMarket = lobby({ { 4, 13, 88 }, { 46, 8, 60 } }, "market")
Scenes.townWest = lobby({ { 4, 13, 66 }, { -50, 8, 84 } }, "west")

Scenes.tags = { play = function(stage)
	local out = Scenes.town.play(stage)
	local Tags, Fit, Make = stage.need("UI/Screens/Tags"), stage.need("UI/Parts/Fit"), stage.need("UI/Parts/Make")
	local gui = Fit.layer("Sheet", 1)
	for i, look in {
		{ name = "PaperTiger04", rank = "Squire", power = 52400, clan = "lanternMoths", vip = false }, { name = "Kestrel_09", rank = "Star Knight", power = 8.4e12, clan = "saltHerons", vip = true },
		{ name = "Mo", rank = "Rookie", power = 168, clan = "pennyHares", vip = false }, { name = "ThornQueen", rank = "First Quill", power = 6.1e21, clan = "thornOwls", vip = true, title = "The Ink Emperor", tint = stage.shared("Rules/Gifts").color.crimson.color },
		{ name = "Kestrel_09", rank = "Star Knight", power = 8.4e12, clan = "saltHerons", vip = false, title = "Night Tamer", tint = stage.shared("Rules/Gifts").color.night.color },
		{ name = "Mo", rank = "Rookie", power = 168, clan = "pennyHares", vip = false, title = "Best Friend of the Game", tint = stage.shared("Rules/Gifts").color.gold.color },
	} do
		Tags.draw(Make.box(gui, Fit.at(0, 300, 0, 62), Fit.at(0.5, if i % 2 == 1 then -310 else 10, 0, 90 + (i - 1) // 2 * 96)), look)
	end
	return { settle = 0.6, world = out.world }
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

-- a page opens and somebody uses it: steps = { { seconds, what to do } }
local function filmed(name, player, seconds, steps, before)
	return { play = function(stage)
		stage.State.play(player)
		if before then
			before(stage)
		end
		stage.UI.start()
		stage.run(0.3)
		stage.UI.open(name)
		for _, step in steps do
			stage.later(step[1], function()
				step[2](stage)
			end)
		end
		return { film = seconds, world = { element = "sound", colour = 0.8 } }
	end }
end
local function tap(name)
	return function(stage)
		press(stage, name)
	end
end
Scenes.filmSell = filmed("loot", "mid", 2.6, { { 1.0, tap("Bent Gear") }, { 1.7, tap("Old Bone") } })
-- a chest with something of every magic
local function rich(stage)
	stage.State.set({ loot = { scrap = 182, shard = 96, gear = 44, bone = 21, feather = 13, scale = 9, horn = 6, gem = 4, frostTear = 1 }, luck = 1.59, lucky = 3 })
end
local function find(stage, name)
	for _, item in stage.player:FindFirstChild("PlayerGui"):GetDescendants() do
		if item.Name == name and item:IsA("TextButton") then
			return item
		end
	end
	error("no button called " .. name)
end
-- a finger carries an emblem into a socket, or holds a button
local function carry(name, socket)
	return function(stage)
		stage.place()
		local to = find(stage, "Socket" .. socket)
		stage.drag(find(stage, name), to.AbsolutePosition + to.AbsoluteSize / 2, 0.6)
	end
end
local function hold(name, seconds)
	return function(stage)
		stage.drag(find(stage, name), nil, seconds)
	end
end
Scenes.filmForge = filmed("forge", "mid", 11, {
	{ 1.2, carry("Bright Feather", 1) }, { 2.5, carry("Bright Feather", 2) }, { 3.8, carry("Dawn Gem", 3) }, { 5.1, tap("Bright Feather") },
	{ 6, carry("Frost Tear", 5) }, { 7.6, tap("Lucky Ink") }, { 9, hold("Gold", 1.3) },
}, rich)
Scenes.filmPages = filmed("pages", "mid", 2, { { 1.1, tap("frostPsalter") } })
Scenes.filmPower = filmed("power", "mid", 2.4, { { 1.0, function(stage)
	stage.State.set({ ups = { ["power.strength"] = 8, ["power.life"] = 4, ["power.ink"] = 2, ["power.luck"] = 5, ["power.bag"] = 3, ["power.reach"] = 1 } })
end } })
Scenes.filmSkills = filmed("skills", "mid", 2.8, { { 1.1, function(stage)
	stage.State.set({ skills = { basic = 6, skill1 = 4, skill2 = 1, burst = 3 }, ink = 48010 })
end } })
Scenes.filmTrain = filmed("train", "mid", 3, {}, function(stage)
	stage.State.set({ training = { target = "L9S1", beast = "drownlight", since = 1.8e9, rate = 2640, earned = 48210, heat = 5, found = { n = 7, id = "gear" } } })
end)
Scenes.filmGate = { play = function(stage)
	local out = Scenes.gate.play(stage)
	stage.later(0.5, function()
		stage.place()
		stage.State.set({ bag = { scrap = 11, shard = 5, gear = 1 } })
		stage.Run.fire("take", { list = { { item = "scrap", n = 2 }, { item = "shard", n = 2 } }, count = 17, room = 40 })
	end)
	return { film = 2.6, world = out.world }
end }
Scenes.filmHome = { play = function(stage)
	local out = Scenes.homeSafe.play(stage)
	return { film = 2.8, world = out.world }
end }
Scenes.filmFell = { play = function(stage)
	local out = Scenes.fell.play(stage)
	return { film = 3.4, world = out.world }
end }

-- the three tall boards of the Hall of Names, side by side: full, and on the first day
local function hall(rows)
	return { play = function(stage)
		local Leaders = stage.need("Controllers/Leaders")
		local Make, Fit = stage.need("UI/Parts/Make"), stage.need("UI/Parts/Fit")
		local UDim2 = stage.roblox.UDim2
		local back = Make.box(Fit.layer("Sheet", 1, true), UDim2.fromScale(1, 1), nil, { BackgroundColor3 = stage.roblox.Color3.fromHex("120E15") })
		local boards = if rows then stage.State.boardsOf() else { time = { { rank = 1, id = 9, name = "PaperTiger04", value = 3900, feat = 1 } }, power = { { rank = 1, id = 9, name = "PaperTiger04", value = 6600, feat = 1 } }, donated = {}, mine = {} }
		for i, kind in { "power", "donated", "time" } do
			local place = Make.box(back, UDim2.fromOffset(608, 768), UDim2.fromOffset(24 + (i - 1) * 632, 150))
			Leaders.fill(Leaders.draw(place), kind, boards[kind], boards.mine[kind], if rows then 1 else 9)
			-- the pictures cannot fit words into a box by themselves
			for _, label in place:GetDescendants() do
				if label:IsA("TextLabel") then
					local long, lines = 1, string.split(label.Text, "\n")
					for _, line in lines do
						long = math.max(long, #line)
					end
					label.TextSize = math.min(label:FindFirstChildOfClass("UITextSizeConstraint").MaxTextSize, label.Size.Y.Offset / #lines / 1.12, label.Size.X.Offset / long / 0.53)
				end
			end
		end
		return { bare = true }
	end }
end
Scenes.hall = hall(true)
Scenes.hallNew = hall(false)
return Scenes
