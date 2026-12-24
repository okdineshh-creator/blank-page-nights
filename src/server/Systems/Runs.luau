--!strict
-- One private fight run per player: break the barrier, then rounds without end, wild beasts, falling and getting
-- up, and auto-farm. Fight does the fighting and Pay the rewards. Screens get everything as a list of events.
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Boosts = require(Shared.Rules.Boosts)
local Config = require(Shared.Config)
local Content = require(Shared.Content)
local Economy = require(Shared.Rules.Economy)
local Net = require(Shared.Net)
local Rounds = require(Shared.Rules.Rounds)
local Types = require(Shared.Types)
local Fight = require(script.Parent.Fight)
local Flags = require(script.Parent.Flags)
local Link = require(script.Parent.Link)
local Pay = require(script.Parent.Pay)
local People = require(script.Parent.People)
local World = require(script.Parent.World)

type Person = People.Person
type Area = Types.Area

export type Run = {
	person: Person, area: Area, ring: number, x: number, z: number, -- x, z: middle of the fight circle
	fight: Fight.Fight, phase: string, -- arrive barrier rest fight down
	number: number, info: Rounds.RoundInfo?, startAt: number, losses: number,
	wild: string?, -- a beast that waits after the captain
	care: number, -- auto-farm wants this many times more strength, raised when it is beaten anyway
	awaySince: number?, out: { { name: string, fields: { [any]: any } } }, fell: { number }, seq: number, snap: string,
}

local HUB = Content.areas[1]
local PLACE_AFTER = 8 -- seconds before auto-farm is put back into the circle
local SEEN_FAR = 130

local Runs = {}
local list: { [Person]: Run } = {}
local wins: { (Person, Area, Rounds.RoundInfo, Pay.Won) -> () } = {}

-- fn(person, area, info, won) after every round won
function Runs.onWin(fn: (Person, Area, Rounds.RoundInfo, Pay.Won) -> ())
	table.insert(wins, fn)
end

function Runs.count(area: Area?): number
	local n = 0
	for _, run in list do
		if not area or run.area == area then
			n += 1
		end
	end
	return n
end

local function say(run: Run, name: string, fields: { [any]: any }?)
	table.insert(run.out, { name = name, fields = (fields or {}) :: { [any]: any } })
end

-- ───────────────────────── where to go ─────────────────────────

local function captainOf(area: Area): string
	for _, round in area.rounds do
		if round.kind == "captain" and round.boss then
			return Content.boss[round.boss].name
		end
	end
	return "the captain"
end

-- May this player go there? If not, why.
function Runs.allowed(profile: Types.Profile, area: Area): (boolean, string?)
	if not area.open then
		return false, area.sealedText or "Still sealed"
	elseif not Flags.on("area:" .. area.id) then
		return false, "Closed for repairs"
	end
	local before = Content.areas[area.order - 1]
	if before then
		local save = profile.areas[before.id]
		if not save or save.captain == 0 then
			return false, `Beat {captainOf(before)} first`
		end
	end
	return true, nil
end

-- Would auto-farm win this round?
local function sure(info: Rounds.RoundInfo, power: number, care: number): boolean
	return power >= info.recommended * Config.Auto.need[info.kind] * care
end

-- The round to start with: where you stopped, or the deepest loop you can win. Auto-farm passes its care and gets
-- the deepest loop in which it also beats the captain.
function Runs.startNumber(profile: Types.Profile, area: Area, power: number, care: number?): number
	local save = profile.areas[area.id]
	local n = Rounds.count(area)
	if not save then
		return 1
	elseif save.captain == 0 then
		local next = math.clamp(math.floor(save.colour / 100 * n + 0.5) + 1, 1, n)
		return if care and not sure(Rounds.get(area, next), power, care) then 1 else next
	end
	local loop = 1
	for i = 2, save.depth do
		local fits = if care then sure(Rounds.get(area, i * n), power, care) else Rounds.get(area, (i - 1) * n + 1).recommended <= power
		if fits then
			loop = i
		end
	end
	return (loop - 1) * n + 1
end

-- The best area auto-farm can hold with some comfort.
function Runs.best(person: Person): Area
	local best = HUB
	for _, area in Content.openAreas do
		if Runs.allowed(person.profile, area) and person.stats.power >= Config.Auto.comfort * Rounds.get(area, 1).recommended then
			best = area
		end
	end
	return best
end

-- The circle with the fewest fights in it.
local function freeRing(area: Area): number
	local used = table.create(#area.rings, 0)
	for _, run in list do
		if run.area == area then
			used[run.ring] += 1
		end
	end
	local best = 1
	for i, n in used do
		if n < used[best] then
			best = i
		end
	end
	return best
end

-- ───────────────────────── events ─────────────────────────

-- Others nearby see the spell, not the enemies.
local function showOthers(run: Run, e: { [any]: any })
	local me = run.person.player
	for player, other in People.all() do
		if player ~= me and other.ready then
			local x, z = World.where(player)
			if x and (x - e.x) ^ 2 + (z - e.z) ^ 2 < SEEN_FAR * SEEN_FAR then
				Link.quick(player, "Seen", me.UserId, e.attack, e.x, e.z, e.face)
			end
		end
	end
end

local function hear(run: Run): Fight.Emit
	return function(event, fields, _onlyFor)
		if event == "die" and fields.last then
			run.fell = { fields.x, fields.z }
		elseif event == "cast" then
			showOthers(run, fields)
		end
		say(run, event, fields)
	end
end

local function flush(run: Run)
	if #run.out > 0 then
		local out = run.out
		run.out = {}
		Link.send(run.person.player, "Run", out)
	end
end

-- ───────────────────────── rounds ─────────────────────────

function Runs.health(area: Area, info: Rounds.RoundInfo): number
	local early = if area.order == 1 and info.loop == 1 and info.kind ~= "barrier" then Config.Fight.warmUp[info.index] or 1 else 1
	return info.recommended * Rounds.seconds(info) * Config.Fight.efficiency[info.kind] * early
end

local function nextRound(run: Run): Rounds.RoundInfo
	if run.wild then
		return Rounds.wild(run.area, run.number, run.wild)
	end
	local wild = run.area.wild
	local loop = (run.number - 1) // Rounds.count(run.area) + 1
	return Rounds.get(run.area, run.number, if #wild > 0 then wild[loop % #wild + 1] else nil)
end

-- A new player who can pay for the first book level gets a quiet moment for it: the tutorial points at the button.
local function firstLesson(run: Run): boolean
	local profile = run.person.profile
	return profile.settings.tutorial == "new" and profile.bookLevel == 1 and not run.person.auto and profile.ink >= Economy.bookPrice(profile.bookLevel)
end

local function rest(run: Run, now: number, seconds: number)
	run.phase, run.startAt, run.awaySince = "rest", now + seconds, nil
end

local function begin(run: Run)
	local info = nextRound(run)
	run.info, run.phase = info, "fight"
	say(run, "round", {
		number = info.number, index = info.index, count = Rounds.count(run.area), kind = info.kind, loop = info.loop,
		recommended = info.recommended, word = Rounds.word(info), boss = info.boss, beast = info.beast, enraged = info.enraged,
	})
	run.fight:begin(info :: any, info.recommended, Runs.health(run.area, info))
end

local function wall(run: Run)
	local info = Rounds.barrier(run.area)
	local b, o = run.area.barrier, run.area.origin
	run.info, run.phase = info, "barrier"
	run.fight:wall(run.area.id, o.x + b.x, o.z + b.z, b.width, Runs.health(run.area, info))
end

local function unbeaten(area: Area, profile: Types.Profile): string?
	for _, id in area.wild do
		if (profile.wild[id] or 0) == 0 then
			return id
		end
	end
	return nil
end

-- Auto-farm only takes rounds it can win. Before one that is too strong it starts its best loop again.
function Runs.sensible(profile: Types.Profile, area: Area, info: Rounds.RoundInfo, power: number, care: number): number
	local ahead = if info.index == 1 and info.loop > 1 then Rounds.get(area, info.loop * Rounds.count(area)) else info
	return if sure(ahead, power, care) then info.number else Runs.startNumber(profile, area, power, care)
end

local function holdBack(run: Run)
	local person = run.person
	if run.wild and not sure(nextRound(run), person.stats.power, run.care) then
		run.wild = nil -- it comes back after the next captain
		run.number += 1
	end
	if not run.wild then
		run.number = Runs.sensible(person.profile, run.area, nextRound(run), person.stats.power, run.care)
	end
end

local function win(run: Run, now: number)
	local info = run.info :: Rounds.RoundInfo
	local person, area = run.person, run.area
	local profile = person.profile
	if info.kind == "barrier" then
		Pay.area(profile, area.id).open = true
	end
	local won = Pay.round(person, area, info, now)
	local captain = info.kind == "captain"
	say(run, "clear", {
		number = info.number, kind = info.kind, ink = won.ink, xp = won.xp, torn = won.torn, colour = won.colour,
		levels = won.levels, x = run.fell[1], z = run.fell[2],
	})
	if captain then
		say(run, "captain", { boss = info.boss, first = won.first, book = if won.book then won.book.id else nil })
		run.wild = unbeaten(area, profile)
	elseif info.kind == "wild" then
		say(run, "wild", { beast = info.beast, first = won.first, torn = won.torn })
		run.wild = nil
	end
	run.losses = 0
	if info.kind ~= "barrier" and not run.wild then
		run.number += 1
	end
	rest(run, now, if info.kind == "barrier" then 1.6 elseif Boosts.perk(profile, "swift") then 0.4 else Config.Fight.gap)
	for _, fn in wins do
		fn(person, area, info, won)
	end
	People.changed(person, won.levels > 0)
	if person.auto then
		holdBack(run)
	end
end

-- Losing takes nothing away, and what was beaten still pays a little, so everybody gets there in the end.
local function console(run: Run): (number, number, number)
	local left = 0
	for _, foe in run.fight.foes do
		if not foe.helper then
			left += foe.hp
		end
	end
	local info = run.info :: Rounds.RoundInfo
	return Pay.console(run.person, run.area, info, math.clamp(1 - left / Runs.health(run.area, info), 0, 1))
end

local function lose(run: Run, now: number)
	run.phase, run.startAt = "down", now + Config.Fight.getUp
	local ink, xp, levels = console(run)
	say(run, "try", { ink = ink, xp = xp })
	People.changed(run.person, levels > 0)
	run.losses += 1
	if run.losses < Config.Auto.losses then
		return
	elseif run.wild then
		run.wild, run.losses = nil, 0 -- it comes back after the next captain
		run.number += 1
	elseif run.person.auto then
		run.care *= Config.Auto.care
		run.losses = 0
		run.number = Runs.startNumber(run.person.profile, run.area, run.person.stats.power, run.care)
		say(run, "auto", { on = true, loop = (run.number - 1) // Rounds.count(run.area) + 1 })
	end
end

-- ───────────────────────── coming and going ─────────────────────────

local function arrive(run: Run, walk: boolean?)
	local save = run.person.profile.areas[run.area.id]
	local function here()
		if list[run.person] ~= run then
			return
		end
		if save and save.open then
			rest(run, Workspace:GetServerTimeNow(), 1.2)
		else
			wall(run)
		end
	end
	if walk then
		here()
	elseif save and save.open then
		local ring = run.area.rings[run.ring]
		World.move(run.person.player, run.area, ring.x, ring.z + run.area.ringRadius - 9, 0, here)
	else
		World.arrive(run.person.player, run.area, here)
	end
end

function Runs.drop(person: Person)
	list[person] = nil
	person.run = nil
end

-- Starts a run. walk = the player is already standing there, so nobody is moved.
function Runs.enter(person: Person, id: string, walk: boolean?): boolean
	local area, profile = Content.area[id], person.profile
	if not area or profile.book == "" then
		return false
	end
	local ok, why = Runs.allowed(profile, area)
	if not ok then
		Link.toast(person.player, why or "Not yet", "bad")
		return false
	end
	local old = person.run :: Run?
	if old and old.area == area then
		return true
	end
	local now = Workspace:GetServerTimeNow()
	local ring = if walk then 1 else freeRing(area)
	local at = area.rings[ring]
	local x, z = area.origin.x + at.x, area.origin.z + at.z
	local run: Run = {
		person = person, area = area, ring = ring, x = x, z = z, fight = nil :: any, phase = "arrive",
		number = Runs.startNumber(profile, area, person.stats.power, if person.auto then 1 else nil), info = nil, startAt = 0,
		losses = 0, wild = nil, care = 1, awaySince = nil, out = {}, fell = { x, z }, seq = 0, snap = "",
	}
	run.fight = Fight.new({ x = x, z = z, radius = area.ringRadius, emit = hear(run), rng = math.random :: any, now = now })
	run.fight:join(person.player.UserId, person.stats).auto = person.auto
	list[person] = run
	person.run = run
	person.lastClear = now
	profile.area = id
	say(run, "enter", { area = id, x = x, z = z, radius = area.ringRadius, hp = person.stats.health, max = person.stats.health })
	flush(run)
	arrive(run, walk)
	People.changed(person)
	return true
end

function Runs.leave(person: Person)
	local run = person.run :: Run?
	if run then
		say(run, "leave")
		flush(run)
		Runs.drop(person)
	end
	World.arrive(person.player, HUB)
	People.changed(person)
end

-- After a respawn: back to the run, or to the square.
function Runs.back(person: Person)
	local run = person.run :: Run?
	if run then
		if run.phase == "fight" or run.phase == "down" then
			run.fight:clear()
			run.fight:up(person.player.UserId)
		end
		run.phase = "arrive"
		arrive(run)
	else
		World.arrive(person.player, HUB)
	end
end

function Runs.autoOpen(profile: Types.Profile): boolean
	return (profile.stats.captains or 0) >= Config.Auto.unlockCaptains and Flags.on("autoFarm")
end

function Runs.setAuto(person: Person, on: boolean)
	if on and not Runs.autoOpen(person.profile) then
		Link.toast(person.player, "Beat a captain first", "bad")
		return
	end
	person.auto = on
	local run = person.run :: Run?
	if run then
		local f = run.fight.fighters[person.player.UserId]
		if f then
			f.auto = on
		end
		run.care, run.losses = 1, 0
		say(run, "auto", { on = on, loop = (run.number - 1) // Rounds.count(run.area) + 1 })
	elseif on then
		Runs.enter(person, Runs.best(person).id)
	end
end

function Runs.cast(person: Person, slot: string, target: number?)
	local run = person.run :: Run?
	if run and (run.phase == "fight" or run.phase == "barrier") then
		run.fight:cast(person.player.UserId, slot, target)
	end
end

function Runs.dodge(person: Person)
	local run = person.run :: Run?
	if run then
		run.fight:dodge(person.player.UserId)
	end
end

-- Walking up to the first barrier, or through it, starts the run without a menu.
function Runs.wander()
	for player, person in People.all() do
		if not person.run and person.ready and person.profile.book ~= "" and person.profile.clan ~= "" then
			local x, z = World.where(player)
			if x and math.abs(x - HUB.origin.x) < 90 then
				local save = person.profile.areas[HUB.id]
				local line = if save and save.open then HUB.barrier.z - 8 else HUB.barrier.z + 30
				if z - HUB.origin.z < line and z - HUB.origin.z > -260 then
					Runs.enter(person, HUB.id, true)
				end
			end
		end
	end
end

-- ───────────────────────── every step ─────────────────────────

local function keepNear(run: Run, now: number, here: boolean)
	if here or not run.person.auto then
		run.awaySince = nil
		return
	end
	run.awaySince = run.awaySince or now
	if now - (run.awaySince :: number) > PLACE_AFTER then
		run.awaySince = now
		local ring = run.area.rings[run.ring]
		World.move(run.person.player, run.area, ring.x, ring.z + run.area.ringRadius * 0.5, 0)
	end
end

local function climb(run: Run): boolean
	local person = run.person
	if person.auto and Boosts.perk(person.profile, "climb") then
		local best = Runs.best(person)
		if best ~= run.area and (best.order > run.area.order or run.losses > 0) then
			say(run, "leave")
			flush(run)
			Runs.drop(person)
			return Runs.enter(person, best.id)
		end
	end
	return false
end

local function stepRun(run: Run, now: number, dt: number)
	local id = run.person.player.UserId
	local x, z, face = World.where(run.person.player)
	if x then
		run.fight:place(id, x, z, face)
	end
	local fighter = run.fight.fighters[id]
	if run.phase ~= "arrive" then
		run.fight:step(now, dt)
	end
	if run.phase == "barrier" then
		if not next(run.fight.foes) then
			win(run, now)
		end
	elseif run.phase == "rest" then
		keepNear(run, now, fighter.here)
		-- they come even while the player is elsewhere, and stroll around until somebody steps into the circle
		if now >= run.startAt + (if firstLesson(run) then Config.Fight.lesson else 0) and x and not climb(run) then
			begin(run)
		end
	elseif run.phase == "fight" then
		if run.fight:left() == 0 then
			win(run, now)
		elseif run.fight:allDown() then
			lose(run, now)
		else
			keepNear(run, now, fighter.here)
		end
	elseif run.phase == "down" and now >= run.startAt then
		run.fight:clear()
		run.fight:up(id)
		rest(run, now, 0.8)
	end
	flush(run)
end

function Runs.step(now: number, dt: number)
	for _, run in table.clone(list) do
		if list[run.person] == run then
			stepRun(run, now, dt)
		end
	end
end

-- Enemy places, only when something moved.
function Runs.snap(now: number)
	for _, run in list do
		if run.phase == "fight" or run.phase == "down" then
			local foes = {}
			for _, foe in run.fight.foes do
				table.insert(foes, foe)
			end
			local b = Net.pack(run.seq, now, run.x, run.z, foes)
			local body = buffer.readstring(b, 6, buffer.len(b) - 6)
			if body ~= run.snap then
				run.snap = body
				run.seq += 1
				Link.quick(run.person.player, "Snap", b)
			end
		end
	end
end

People.onChange(function(person, fill)
	local run = person.run :: Run?
	if run then
		run.fight:stats(person.player.UserId, person.stats, fill)
	end
end)

function Runs.start()
	-- players walk through each other, so nobody can block a circle
	local Physics = game:GetService("PhysicsService")
	Physics:RegisterCollisionGroup("Players")
	Physics:CollisionGroupSetCollidable("Players", "Players", false)
	local function dress(character: Model)
		for _, part in character:GetDescendants() do
			if part:IsA("BasePart") then
				part.CollisionGroup = "Players"
			end
		end
		character.DescendantAdded:Connect(function(part)
			if part:IsA("BasePart") then
				part.CollisionGroup = "Players"
			end
		end)
	end
	local function watch(player: Player)
		player.CharacterAdded:Connect(dress)
		if player.Character then
			dress(player.Character)
		end
	end
	Players.PlayerAdded:Connect(watch)
	for _, player in Players:GetPlayers() do
		watch(player)
	end
end

return Runs
