--!strict
-- What you hear besides the magic itself: the music and life of each place, footsteps, the pages of the book, and the
-- voices of knights, bosses and beasts. Common/Feel starts it.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Content = require(Shared.Content)
local Cutscene = require(Shared.Kit.Cutscene)
local Shapes = require(Shared.Rules.Shapes)
local Types = require(Shared.Types)
local Controllers = script.Parent.Parent.Parent:WaitForChild("Controllers")
local Pose = require(Controllers.Pose)
local Run = require(Controllers.RunView)
local Screen = require(Controllers.Screen)
local Sound = require(Controllers.Sound)
local Stroll = require(Controllers.Stroll)
local Tempo = require(Controllers.Tempo)

local HUB = "city"
local GROUND = { chimewick = "stone", paperwood = "leaf", kilnDeep = "stone", saltstair = "wood", kiteReach = "grass", mirrorwinter = "snow" } :: { [string]: string }
local REST = 2.4 -- seconds after a wave before the music calms down. The next wave usually comes first
local QUICK, RUNNING = 8, 8 -- whoever wins a fight in under 8 seconds runs from wall to wall: the battle music goes on for 8
local CALL = { 24, 50 } -- seconds between two calls of your beast while nobody fights
local TICKS = 5 -- the clock is heard for the last seconds before beaten enemies come back
local FIRE = { every = 3, near = 90 } -- the forge crackles while you are this near, looked at every so many seconds
local SEAL = { every = 1.5, near = 120 }

local Heard = {}
local me = Players.LocalPlayer
local Fx: any = nil

local function later(seconds: number, name: string, options: any)
	task.delay(seconds, function()
		Sound.play(name, options)
	end)
end

-- ───────────────────────── music ─────────────────────────

local function mood(name: string)
	Sound.music(Run.area or HUB, name)
end

local began, quick, turn = 0, false, 0 -- when the fight began, was the last one a quick one, and the newest change of music

-- The music calms down after so many seconds, unless something else happens first.
local function rest(seconds: number)
	turn += 1
	local mine = turn
	task.delay(seconds, function()
		if mine == turn and Run.phase ~= "fight" then
			mood("calm")
		end
	end)
end

local bonus = 0 -- the run bonus that was heard last
local WIN = { wave = "win.wave", mid = "win.boss", captain = "win.captain", wild = "win.beast" } :: { [string]: string }

-- Somebody far stronger than the enemies runs from wall to wall without a stop, see Rules/Race. Every wave is one bowl,
-- higher than the last, the wind of the run is in the ears, and after some waves the whole song plays. No fanfares and no
-- voices: there is no time for them.
local RACE = { scale = { 0.5, 0.6, 2 / 3, 0.75, 0.9, 1, 1.2, 4 / 3, 1.5, 1.8, 2 }, full = 4, walk = 24, speed = 84, wind = 12 }
local raced = 0 -- the waves of this race that were heard

local function hurry(on: boolean)
	Sound.fast, Screen.fast = on, on
end

local function onRace(e: any)
	local race = e.race
	hurry(race ~= nil)
	if not race then
		raced = 0
	elseif race.waves > raced then
		raced = race.waves
		local n = #RACE.scale
		Sound.play("race.wave", { pitch = RACE.scale[if raced <= n then raced else n - 3 + raced % 4] })
	end
end

local function onRaced(e: any)
	raced = 0
	hurry(false)
	if e.waves >= RACE.full then
		later(0.15, "win.boss", nil)
	end
end

local function onRound(e: any)
	if e.again then
		Sound.play("foes.back")
	end
	began, turn = os.clock(), turn + 1
	mood(if e.kind == "wave" and not (e.race and e.race.waves >= RACE.full) then "fight" else "boss")
end

local function onClear(e: any)
	if Run.race then
		quick = true
		bonus = math.max(bonus, e.bonus or 0)
		return rest(RUNNING)
	end
	if WIN[e.kind] then
		later(0.35, WIN[e.kind], nil)
	end
	if e.bonus and e.bonus > bonus then
		bonus = e.bonus
		later(1.5, "bonus.up", nil)
	end
	quick = os.clock() - began < QUICK
	if quick and e.kind ~= "wave" then
		mood("fight")
	end
	rest(if quick then RUNNING elseif e.kind == "wave" then REST else 0.4)
end

-- ───────────────────────── the run: walls, the clock, loot, going home ─────────────────────────

local reached: number? = nil -- the level of the run that is on
local clock = 0 -- counts up with every new wall, so an old clock falls silent
local fullAt = 0
local takeAt, takes = 0, 0

local function onEnter(e: any)
	local further = reached ~= nil and e.level == (reached :: number) + 1
	if not further then
		bonus = 0
		Sound.play("book.open")
	end
	reached = e.level
	if further and quick then
		mood(if Run.race and raced >= RACE.full then "boss" else "fight")
		rest(RUNNING)
	else
		quick = false
		mood("calm")
	end
	Sound.play(if further then "run.next" else "place.enter")
end

local function onGate(e: any)
	clock += 1
	local mine = clock
	if not e.race and not e.open then -- after a won round it has just burst, nothing rises
		Sound.play("gate.rise", { at = Vector3.new(e.x or 0, 8, e.z or 0) })
	end
	local back = e.back
	if not back then
		return
	end
	task.spawn(function()
		for left = TICKS, 1, -1 do
			local wait = back - left - Workspace:GetServerTimeNow()
			if wait > 0 then
				task.wait(wait)
			end
			if clock ~= mine or Run.phase == "fight" or not Run.area then
				return
			elseif wait > -0.5 then
				Sound.play(if left == 1 then "clock.last" else "clock.tick")
			end
		end
	end)
end

local function onOver(e: any)
	clock += 1
	reached, bonus = nil, 0
	Sound.play(if e.how == "home" then "run.home" else "run.fell")
end

-- One sound for everything that falls at once: the best piece decides which.
local function onDrop(e: any)
	local best, order = nil :: any, 0
	for _, one in e.list or {} do
		local item = Content.lootItem[one.item]
		local rank = item and Content.rank[item.rank]
		if rank and rank.order > order then
			best, order = one, rank.order
		end
	end
	if best then
		Sound.play(if order >= 7 then "loot.best" elseif order == 6 then "loot.fine" else "loot.drop", { at = Vector3.new(best.x, 2, best.z) })
	end
end

-- Every further piece in a row sounds a little higher.
local function onTake()
	local now = os.clock()
	takes = if now - takeAt < 1.2 then math.min(takes + 1, 8) else 0
	takeAt = now
	Sound.play("loot.take", { pitch = 1 + 0.045 * takes })
end

local function onBagFull()
	local now = os.clock()
	if now - fullAt > 8 then
		fullAt = now
		Sound.play("bag.full")
	end
end

-- ───────────────────────── voices ─────────────────────────

local silentTill: { [string]: number } = {}

-- An enemy says something. chance: how often it does so at all. gap: seconds before anybody says the same again.
local function say(foe: any, word: string, chance: number, gap: number, volume: number)
	local now = os.clock()
	if now < (silentTill[word] or 0) or math.random() > chance then
		return
	end
	silentTill[word] = now + gap
	Sound.play(`{foe.content}.{word}`, {
		volume = volume,
		at = function(): Vector3
			return foe.pos + Vector3.new(0, if foe.boss then 8 else 4, 0)
		end,
	})
end

-- You can hear when to dodge a boss: a wind rises and breaks off in the moment of the blow.
local RISE = { swell = 1, low = 0.7, high = 1.4, gap = 0.3 } -- seconds boss.rise swells at its own pitch, how low and high it may be, and the time between two
local rose = 0
local function rise(foe: any, hitAt: number?)
	local now = os.clock()
	local left = (hitAt or 0) - Workspace:GetServerTimeNow()
	if left < 0.3 or now - rose < RISE.gap then
		return
	end
	rose = now
	local pitch = math.clamp(RISE.swell / left, RISE.low, RISE.high)
	task.delay(math.max(0, left - RISE.swell / pitch), function()
		if Run.enemies[foe.id] == foe then
			Sound.play("boss.rise", { pitch = pitch, at = foe.pos + Vector3.new(0, 6, 0) })
		end
	end)
end

-- Rings that roll over the ground and arms that sweep across it: you hear the wind of them come, and it is loudest in the
-- moment they are where you stand. So you can dodge them while you look at something else.
local PASS = 0.45 -- so long after its beginning boss.pass is loudest

local function pass(foe: any, piece: Shapes.Piece)
	local ring = piece.kind == "ring"
	-- where I stand, seen from the middle: how far, in which direction, and when it gets there
	local function mine(): (number, number, number)
		local root = me.Character and me.Character:FindFirstChild("HumanoidRootPart")
		local at = if root and root:IsA("BasePart") then root.CFrame.Position else foe.pos
		local far = math.sqrt((at.X - piece.x) ^ 2 + (at.Z - piece.z) ^ 2)
		local face = Shapes.faceTo(piece.x, piece.z, at.X, at.Z)
		if far > piece.range + 2 then
			return far, face, math.huge
		elseif ring then
			return far, face, piece.at + far / math.max(1, piece.speed)
		end
		local turn = (face - piece.face + piece.angle / 2) % 360
		return far, face, if turn > piece.angle then math.huge else piece.at + (piece.till - piece.at) * turn / math.max(1, piece.angle)
	end
	task.delay(math.max(0, piece.at - PASS - Workspace:GetServerTimeNow()), function()
		while Run.enemies[foe.id] == foe do
			local now = Workspace:GetServerTimeNow()
			local _, _, due = mine()
			if now > piece.till or now > due then
				return
			elseif due - now <= PASS then
				Sound.play("boss.pass", {
					at = function(): Vector3
						local time = Workspace:GetServerTimeNow()
						local far, face = mine()
						if ring then
							far = math.clamp((time - piece.at) * piece.speed, 0, piece.range)
						else
							face = Shapes.armFace(piece, time)
						end
						local x, z = Shapes.dir(face)
						return Vector3.new(piece.x + x * far, 3, piece.z + z * far)
					end,
				})
				return
			end
			task.wait()
		end
	end)
end

-- After a great row of blows a boss is tired for a moment: now is the time to strike.
local function onOpen(e: any)
	if e.foe then
		Sound.duck(0.8)
		Sound.play("boss.open", { at = e.foe.pos + Vector3.new(0, 6, 0) })
	end
end

local function onWarn(e: any)
	local foe = e.foe
	if foe and foe.boss then
		rise(foe, e.hitAt)
		local attack: Types.Attack? = Content.attack[e.attack]
		if attack and (attack.shape == "ring" or attack.shape == "sweep") then
			for _, piece in Shapes.pieces(attack, { x = e.x, z = e.z, face = e.face, tx = e.tx, tz = e.tz, hitAt = e.hitAt, way = e.way }) do
				pass(foe, piece)
			end
		end
	end
	if not foe then
		return
	elseif foe.kind == "knight" then
		say(foe, "shout", 0.4, 1.1, 0.8)
	else
		say(foe, if foe.kind == "boss" then "voice" else "cry", 0.3, 6, 0.7)
	end
end

-- Give an armour break priority over a normal hit. A crowd gets one accent per beat.
local nextAccent = { light = 0, heavy = 0, broken = 0 }
local function accent(e: any, foe: any)
	if Run.race or foe.hp <= 0 then return end
	local key = if e.stagger then "broken" elseif foe.boss or e.big then "heavy" else "light"
	local now = Tempo.clock()
	if now < nextAccent[key] then return end
	nextAccent[key] = now + (if e.stagger then 0.63 elseif foe.boss then 0.27 else 0.16)
	local name = if e.stagger then "earth.crack" elseif foe.boss then "any.clang" elseif e.big then "earth.thud" else "any.tap"
	Sound.play(name, { at = foe.pos, pitch = if e.stagger then 0.82 elseif foe.boss then 0.91 else 1.12,
		volume = if e.stagger then 0.81 elseif foe.boss then 0.46 else 0.33 })
end

local function onHit(e: any)
	local foe = e.foe
	if e.burn then
		return
	end
	if foe then accent(e, foe) end
	if foe and foe.kind == "knight" then
		say(foe, "hurt", 0.3, 0.35, 0.7)
	elseif foe and e.stagger then
		say(foe, if foe.kind == "boss" then "voice" else "cry", 1, 2, 0.9)
	end
end

local function onDie(e: any)
	local foe = e.foe
	if foe then
		local beast = foe.kind == "beast"
		Sound.play(foe.content .. (if beast then ".cry" else ".end"), { at = foe.pos + Vector3.new(0, 4, 0), pitch = if beast then 0.8 else 1, volume = if foe.boss then 1 else 0.8 })
	end
end

-- A beast follows you home. Controllers/Follow draws it and plays the light that breaks out of the ground beside you: the
-- beast calls once it stands there, runs along, then flies into your book.
local COMES = { call = 1.8, goes = 3.8, inside = 4.3 } -- seconds after the boss has fallen, the same as in Follow
local GREAT = { rare = true, legendary = true }

local function onFollow(e: any)
	local function beside(): Vector3
		local root = me.Character and me.Character:FindFirstChild("HumanoidRootPart")
		return if root and root:IsA("BasePart") then root.CFrame * Vector3.new(4, 3, -4) else Vector3.new(e.x, 5, e.z)
	end
	Sound.duck(COMES.inside)
	later(COMES.call, e.id .. (if GREAT[e.tier] then ".roar" else ".cry"), { at = beside })
	later(COMES.goes, "ink.charge", { at = beside, pitch = 1.35, volume = 0.8 })
	later(COMES.inside, "book.close", nil)
	later(COMES.inside, if GREAT[e.tier] then "loot.best" else "loot.fine", nil)
end

-- A wave shouts together. Bosses and wild beasts speak when the dust of their landing is still in the air.
local function onSpawn(list: any)
	local first = list[1]
	if Run.race then
		return
	end
	if #list > 2 and first.kind == "knight" then
		later(0.25, "foe.rally", { at = Vector3.new(first.x, 4, first.z) })
	end
	for _, one in list do
		if one.kind ~= "knight" then
			local at = Vector3.new(one.x, 8, one.z)
			Sound.duck(2.4)
			later(1.15, one.content .. (if one.kind == "beast" then ".roar" else ".voice"), { at = at })
		end
	end
end

local function onPhase(e: any)
	local foe = e.foe
	if foe then
		task.delay(Config.Fight.roar - 1.1, function()
			if Run.enemies[foe.id] == foe then
				local voice = foe.content .. (if foe.kind == "beast" then ".roar" else ".voice")
				Sound.stop(voice) -- whatever it was just saying
				Sound.duck(1.6)
				Sound.play(voice, { at = foe.pos + Vector3.new(0, 8, 0), pitch = 0.86, volume = 1.3 })
			end
		end)
	end
end

-- ───────────────────────── book and beast ─────────────────────────

-- Some effect files let their beast call by themselves.
local function calls(id: string): boolean
	local entry = Fx.entry(id)
	for _, cue in if entry then entry.cues or {} else {} do
		if cue[2] == "sound" and (string.find(cue[3], "%.roar$") or string.find(cue[3], "%.cry$")) then
			return true
		end
	end
	return false
end

local function onCast(e: any)
	local caster = Players:GetPlayerByUserId(e.by)
	if not caster then
		return
	end
	local source = e.source or "book"
	if source == "book" then
		if caster == me then
			Sound.play("book.flip", { at = Pose.from(me, "book").Position, volume = 0.8 })
		end
		return
	end
	local who, what = string.match(e.attack, "^(%w+)%.(%w+)")
	if not who or calls(e.attack) then
		return
	end
	local function at(): Vector3
		return Pose.from(caster, source).Position
	end
	if what == "ultimate" then
		later(if caster == me then Cutscene.Opening else 0, who .. ".roar", { at = at })
	elseif what == "special" then
		Sound.play(who .. ".cry", { at = at, volume = 0.9 })
	end
end

-- Your heart, when there is little health left.
local function heart()
	while true do
		task.wait(0.95)
		local health = Run.me
		if Run.area and health.hp > 0 and health.hp < health.max * 0.28 then
			Sound.play("me.heart")
		end
	end
end

local function wander()
	while true do
		task.wait(math.random(CALL[1], CALL[2]))
		local beast = Pose.info(me).beast
		if beast and Run.phase ~= "fight" and Run.phase ~= "down" and not me:GetAttribute("Form") then -- a devil speaks for itself, see Controllers/Forms
			Sound.play(beast .. ".cry", {
				volume = 0.4,
				at = function(): Vector3
					return Pose.from(me, "beast").Position
				end,
			})
		end
	end
end

-- The wind of a speed run, as strong as you are fast.
local function wind()
	local from: Vector3?, at0, loud, till = nil, os.clock(), 0, 0
	while true do
		task.wait(if Run.race or loud > 0 then 0.1 else 0.5)
		local body = me.Character
		local root = body and body:FindFirstChild("HumanoidRootPart")
		local at = if root and root:IsA("BasePart") then root.CFrame.Position else nil
		local now = os.clock()
		local speed = if at and from then (at - from).Magnitude / math.max(0.02, now - at0) else 0
		from, at0 = at, now
		local goal = if Run.race then math.clamp((speed - RACE.walk) / (RACE.speed - RACE.walk), 0, 1) else 0
		loud += (goal - loud) * (if goal > loud then 0.5 else 0.25)
		if loud < 0.03 and not Run.race then
			if loud > 0 then
				Sound.stop("race.wind")
			end
			loud, till = 0, 0
			continue
		end
		if now >= till and loud > 0.05 and Sound.play("race.wind", { seconds = RACE.wind }) then
			till = now + RACE.wind - 1
		end
		Sound.level("race.wind", loud, 0.8 + 0.5 * loud)
	end
end

-- The fire of the forge in the lobby.
local function forge()
	local fire: Instance? = nil
	while true do
		task.wait(FIRE.every)
		local body = me.Character
		local root = body and body:FindFirstChild("HumanoidRootPart")
		if Run.area or not (root and root:IsA("BasePart")) then
			continue
		end
		if not (fire and fire.Parent) then
			local world = Workspace:FindFirstChild("World")
			fire = world and world:FindFirstChild("forgeFire", true)
		end
		local at = if fire and fire:IsA("Attachment") then fire.WorldPosition elseif fire and fire:IsA("BasePart") then fire.CFrame.Position else nil
		if at and (at - root.CFrame.Position).Magnitude < FIRE.near then
			Sound.play("fire.crackle", { at = at, seconds = FIRE.every + 2, volume = 0.7 }) -- asked for again in time, so it goes on
		end
	end
end

-- The great seal that stands in your way hums, the louder the closer you are.
local function seal()
	while true do
		task.wait(SEAL.every)
		local gate, first = Run.gate, Content.openAreas[1]
		local at: Vector3? = nil
		if gate and gate.x then
			at = Vector3.new(gate.x, 9, gate.z)
		elseif not Run.area then
			at = Vector3.new(first.origin.x + first.barrier.x, 9, first.barrier.z)
		end
		local camera = Workspace.CurrentCamera
		if at and camera and (camera.CFrame.Position - at).Magnitude < SEAL.near then
			Sound.play("seal.hum", { at = at, seconds = SEAL.every + 2 })
		end
	end
end

-- The way to Power Level Grinding and back is one jump, and the server sends no event for it. A run that starts or ends
-- also moves the player, but has its own sound.
local JUMP = { far = 90, after = 8 } -- studs, and seconds since a run started or ended
local ranAt = -math.huge

local function travel()
	local last: Vector3? = nil
	while true do
		task.wait(0.15)
		local character = me.Character
		local root = character and character:FindFirstChild("HumanoidRootPart")
		local now = if root and root:IsA("BasePart") then root.CFrame.Position else nil
		if now and last and (now - last).Magnitude > JUMP.far and not Run.area and os.clock() - ranAt > JUMP.after then
			Sound.play("run.next", { volume = 0.75, pitch = 1.12 })
		end
		last = now
	end
end

-- ───────────────────────── footsteps ─────────────────────────

local stride = 0

-- Our own steps take the place of the ones Roblox gives every character. The robe swishes at every second one.
function Heard.step(at: Vector3)
	stride += 1
	if stride % 2 == 0 then
		Sound.play("me.cloth", { at = at })
	end
	if Stroll.is(me) then
		return -- the proud walk has steps of its own
	end
	if Sound.play("step." .. (GROUND[Run.area or HUB] or "stone"), { at = at }) then
		local character = me.Character
		local root = character and character:FindFirstChild("HumanoidRootPart")
		local usual = root and root:FindFirstChild("Running")
		if usual and usual:IsA("Sound") then
			usual.Volume = 0
		end
	end
end

-- The other players keep the steps of Roblox, only softer: twenty of them would drown out the town. The proud walk has its own.
local function others()
	while true do
		task.wait(0.4)
		for _, player in Players:GetPlayers() do
			local character = if player == me then nil else player.Character
			local root = character and character:FindFirstChild("HumanoidRootPart")
			local usual = root and root:FindFirstChild("Running")
			if usual and usual:IsA("Sound") then
				usual.Volume = if Stroll.is(player) then 0 else 0.3
			end
		end
	end
end

function Heard.start(fx: any)
	Fx = fx
	for _, event in { "enter", "over", "leave" } do
		Run.on(event, function()
			ranAt = os.clock()
			hurry(Run.race ~= nil)
		end)
	end
	Run.on("enter", onEnter)
	Run.on("leave", function()
		clock += 1
		reached, bonus = nil, 0
		mood("calm")
		Sound.play("book.close")
	end)
	Run.on("round", onRound)
	Run.on("clear", onClear)
	Run.on("gate", onRace)
	Run.on("round", onRace)
	Run.on("raced", onRaced)
	Run.on("follow", onFollow)
	Run.on("down", function()
		mood("calm")
	end)
	Run.on("warn", onWarn)
	Run.on("open", onOpen)
	Run.on("hit", onHit)
	Run.on("die", onDie)
	Run.on("spawn", onSpawn)
	Run.on("phase", onPhase)
	Run.on("cast", onCast)
	Run.on("gate", onGate)
	Run.on("barrier", function(e)
		if e.hp <= 0 then
			Sound.stop("seal.hum")
		end
	end)
	Run.on("over", onOver)
	Run.on("drop", onDrop)
	Run.on("take", onTake)
	Run.on("bagFull", onBagFull)
	Run.on("bagHome", function()
		later(0.7, "chest.fill", nil)
	end)
	mood("calm")
	task.spawn(wander)
	task.spawn(heart)
	task.spawn(forge)
	task.spawn(wind)
	task.spawn(seal)
	task.spawn(travel)
	task.spawn(others)
end

return Heard
