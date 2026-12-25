--!strict
-- A run: from walking up to the first barrier until you go home or fall. One private run for each player. A level is a
-- straight line of circles with a barrier before each. It cracks while the enemies in front of it lose their health and bursts
-- with the last one. Walk through and the next ones come, wait and the last ones return behind a whole barrier, go home and
-- the loot is safe, fall and it is lost.
-- Fight does the fighting and Pay the rewards; loot, training and the rest plug in with the on... functions below.
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Adapt = require(Shared.Rules.Adapt)
local Boosts = require(Shared.Rules.Boosts)
local Config = require(Shared.Config)
local Content = require(Shared.Content)
local Farm = require(Shared.Rules.Farm)
local Goals = require(Shared.Rules.Goals)
local Levels = require(Shared.Rules.Levels)
local Net = require(Shared.Net)
local Path = require(Shared.Rules.Path)
local Race = require(Shared.Rules.Race)
local Rounds = require(Shared.Rules.Rounds)
local Shapes = require(Shared.Rules.Shapes)
local Types = require(Shared.Types)
local Fight = require(script.Parent.Fight)
local Flags = require(script.Parent.Flags)
local Lessons = require(script.Parent.Lessons)
local Link = require(script.Parent.Link)
local Pay = require(script.Parent.Pay)
local People = require(script.Parent.People)
local World = require(script.Parent.World)

type Person = People.Person
type Area = Types.Area
type Info = Rounds.RoundInfo

export type Run = {
	person: Person, level: number, tier: number, area: Area,
	x: number, z: number, -- middle of the first circle
	fight: Fight.Fight,
	phase: string, -- arrive gate fight onward down opened
	at: number, -- when the phase began
	info: Info?, -- the round being fought, or the last one
	ahead: Info?, onward: boolean, shut: string?, -- what is behind the barrier: a round, the next level, or why there is no way on
	wall: Path.Wall, open: boolean, crack: number, -- that barrier (world places), has it burst, and how far has it cracked (0 to 3)
	burstAt: number?, -- the round is won, and the barrier bursts at this moment
	stay: boolean, -- auto-farm has decided to go home from here
	back: number?, -- when the last enemies return
	waves: number, bonus: number, -- new rounds in this run, and what they add to all pay
	index: number, kind: string, recommended: number, auto: boolean, -- the same as in info, for other systems
	since: number, ink: number, power: number, -- won in this run
	opening: boolean, lessons: Lessons.Lessons?, -- the very first fight of the game: no barriers, no loot, nothing to lose. It teaches, see Lessons
	race: boolean, streak: number, raceFrom: number, -- the speed run: on now, rounds won in a row that way, and since when
	awaySince: number?, out: { { name: string, fields: { [any]: any } } }, last: { number }, seq: number, snap: string,
}
-- worth: it stands for so many enemies of a full wave, see Config.Fight.few
export type Fallen = { kind: string, content: string, role: string, boss: boolean, captain: boolean, x: number, z: number, last: boolean, worth: number }

local HUB = Content.areas[1]
local FIRST = Path.wall(HUB, 1) -- the barrier in front of the lobby
local PLACE_AFTER = 8 -- seconds before auto-farm is put back into the circle
local SEEN_FAR = 130
local CRACKS = { 0.67, 0.34, 0.1 } -- the shares of a round's health at which the barrier behind it cracks further
local PASSED = 2 -- studs behind a burst barrier: here the next round begins
local STUCK = 9 -- seconds after which auto-farm is carried through a burst barrier, if its phone does not walk
local OPENING: Info = {
	level = 1, index = 1, count = 1, kind = "wave", knights = Config.Opening.first.knights, recommended = Config.Opening.power, circle = 1,
}
local NEAR = 12 -- studs in front of the first barrier: it bursts for whoever comes this close, and a run begins
local GRIND = 92 -- studs east of the middle of the square: Power Level Grinding. Auto-farm calls nobody away from there
local BACK, ASIDE = 10, 16 -- and this far behind the start, or this far to the side of it, it is over again
local THROUGH = 14 -- studs behind the last barrier of a level: this far a race runs before the next level is there
local FAR = 1000 -- studs from the square to the end of its line

local Runs = {}
Runs.bag = nil :: { count: (Person) -> number, full: (Person) -> boolean }? -- set by the loot system
local list: { [Person]: Run } = {}
local wins: { (Person, Area, Info, Pay.Won) -> () } = {}
local kills: { (Person, Fallen, Run) -> () } = {}
local steps: { (Person, Run, number, number?, number) -> () } = {}
local overs: { (Person, string, Run) -> { any }? } = {}
local hits: { (Person, Run, Fight.Foe, number, string) -> () } = {}
local harders: { (Person) -> number } = {}

-- ───────────────────────── for other systems ─────────────────────────

-- fn(person, area, info, won) after every round won
function Runs.onWin(fn: (Person, Area, Info, Pay.Won) -> ())
	table.insert(wins, fn)
end

-- fn(person, foe, run) for every enemy that falls
function Runs.onKill(fn: (Person, Fallen, Run) -> ())
	table.insert(kills, fn)
end

-- fn(person, run, now, x, z) twenty times a second, x = nil while there is no character
function Runs.onStep(fn: (Person, Run, number, number?, number) -> ())
	table.insert(steps, fn)
end

-- fn(person, how, run) when a run ends, how = "home" or "fell". May return the things that were kept or lost
function Runs.onOver(fn: (Person, string, Run) -> { any }?)
	table.insert(overs, fn)
end

-- fn(person, run, foe, damage, how) for every hit on an enemy, how = "book" or "beast"
function Runs.onHit(fn: (Person, Run, Fight.Foe, number, string) -> ())
	table.insert(hits, fn)
end

-- fn(person) -> how many times stronger enemies are, asked when a round begins
function Runs.harder(fn: (Person) -> number)
	table.insert(harders, fn)
end

local function hard(person: Person): number
	local times = 1
	for _, fn in harders do
		times *= fn(person)
	end
	return times
end

local function push(run: Run, name: string, fields: { [any]: any }?)
	table.insert(run.out, { name = name, fields = (fields or {}) :: { [any]: any } })
end

-- Puts an event into the fight's list, in order with the hits. On the phone: RunView.on(name, fn)
function Runs.say(person: Person, name: string, fields: { [any]: any }?)
	local run = person.run :: Run?
	if run then
		push(run, name, fields)
	end
end

-- An extra hit for a share of the player's power, see Fight.Strike.
function Runs.strike(person: Person, o: Fight.Strike): boolean
	local run = person.run :: Run?
	return run ~= nil and run.phase == "fight" and run.fight:strike(person.player.UserId, o)
end

function Runs.inLobby(person: Person): boolean
	return person.run == nil
end

-- ───────────────────────── where to go ─────────────────────────

-- May this player enter the level? If not, why.
function Runs.allowed(profile: Types.Profile, n: number): (boolean, string?)
	if n > Levels.top(profile) then
		return false, if n > Levels.cap(profile.rebirths) then `Rebirth to open Level {n}` else `Beat Level {n - 1} first`
	elseif not Flags.on("area:" .. Levels.get(n).area.id) then
		return false, "Closed for repairs"
	end
	return true, nil
end

-- The level behind the door of the lobby: the one last chosen.
local function door(profile: Types.Profile): number
	local n = math.min(profile.place, Levels.top(profile))
	return if Runs.allowed(profile, n) then n else 1
end

-- Where auto-farm goes. The perk Auto-climb lets it pick, without it the player's choice is the highest.
function Runs.best(person: Person): number
	local best = Farm.level(person.profile, person.stats.power / hard(person), person.care)
	return if Boosts.perk(person.profile, "climb") then best else math.min(best, door(person.profile))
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
			run.last = { fields.x, fields.z }
		elseif event == "cast" then
			showOthers(run, fields)
		end
		push(run, event, fields)
	end
end

local function flush(run: Run)
	if #run.out > 0 then
		local out = run.out
		run.out = {}
		Link.send(run.person.player, "Run", out)
	end
end

local function listen(run: Run)
	local person = run.person
	run.fight.fell = function(foe, last)
		if foe.helper then -- a small one that somebody burst: a drop of ink
			if run.info and foe.role == "swarm" then
				run.ink += Pay.drop(person, run.info, run.race)
			end
			return
		end
		local fallen: Fallen = {
			kind = foe.kind, content = foe.content, role = foe.role, boss = foe.boss,
			captain = foe.boss and run.kind == "captain", x = foe.x, z = foe.z, last = last, worth = foe.worth,
		}
		if not run.opening then
			for _, fn in kills do
				fn(person, fallen, run)
			end
		end
	end
	run.fight.struck = function(foe, amount, how)
		for _, fn in hits do
			fn(person, run, foe, amount, how)
		end
	end
end

-- ───────────────────────── barriers and rounds ─────────────────────────

-- A round's health. The very first rounds of a new player are shorter.
function Runs.health(profile: Types.Profile, info: Info): number
	local early = if info.level == 1 and profile.cleared == 0 then Config.Fight.warmUp[info.index] or 1 else 1
	return info.recommended * Rounds.seconds(info) * Config.Fight.efficiency[info.kind] * early
end

local function devil(person: Person): boolean
	return Content.grind.Beast.devils[person.stats.beast or ""] == true
end

-- How strong the enemies of a round are for this player right now. A devil is a trophy nobody beats: beside one, every open
-- round is fought as if you had several times what it asks for.
local function strength(person: Person, info: Info): number
	local lost, power = person.lost, person.stats.power
	local falls = if lost and lost.level == info.level and lost.index == info.index then lost.times else 0
	local times = hard(person) * Adapt.times(falls)
	return if devil(person) then math.min(times, power / (info.recommended * Config.Race.ahead)) else times
end

-- Looks at what comes after the round of now: which one, behind which barrier, or why there is no way on.
local function lookAhead(run: Run)
	local info, profile, o = run.info, run.person.profile, run.area.origin
	local index = if info then info.index + 1 else 1
	run.onward = index > #run.area.rounds
	run.ahead = if run.onward then Rounds.get(run.level + 1, 1) else Rounds.meet(profile, run.level, index)
	local wall = Path.wall(run.area, index)
	run.wall = { x = o.x + wall.x, z = o.z + wall.z, width = wall.width, face = wall.face }
	local _, why = Runs.allowed(profile, (run.ahead :: Info).level)
	run.shut = if Goals.beastFirst(profile) then "Make your first beast first" else why
end

-- Will the barrier behind this round burst once the round is won? A captain opens the next level by falling.
local function bursts(run: Run): boolean
	local n = (run.ahead :: Info).level
	return run.shut == nil or (run.onward and n <= Levels.cap(run.person.profile.rebirths) and Flags.on("area:" .. Levels.get(n).area.id))
end

-- The barrier as the phone sees it: how whole it still is (1 to 0) and its cracks. 3 and nothing left = it bursts.
local function crack(run: Run, hp: number, cracks: number)
	run.crack = cracks
	push(run, "barrier", { x = run.wall.x, z = run.wall.z, hp = hp, max = 1, crack = cracks })
end

-- While a round loses its health, the barrier behind it cracks.
local function strain(run: Run)
	if run.race or run.crack >= #CRACKS or not bursts(run) then
		return
	end
	local share = run.fight:share()
	local cracks = run.crack
	while cracks < #CRACKS and share <= CRACKS[cracks + 1] do
		cracks += 1
	end
	if cracks > run.crack then
		crack(run, math.max(share, 0.01), cracks)
	end
end

-- Auto-farm brings the loot home here and starts again: there is no way on, the level is over, or the next round is not
-- won for certain. A full bag only turns it back on a level it has beaten before; on a new one the captain counts more.
local function turnsBack(run: Run): boolean
	local person = run.person
	return run.shut ~= nil
		or (run.onward and not Boosts.perk(person.profile, "climb"))
		or (Runs.bag ~= nil and run.level <= person.profile.cleared and Runs.bag.full(person) and not run.race)
		or not (devil(person) or Farm.sure(run.ahead :: Info, person.stats.power / hard(person), person.care))
end

-- Does this player race through a round? They may switch it off to stay and gather.
local function races(person: Person, info: Info): boolean
	return Flags.on("race") and person.profile.settings.race ~= "off"
		and (devil(person) or Race.easy(person.stats.power, info.recommended * hard(person)))
end

-- The race begins at the first barrier that nobody has to wait at, and ends where a round is a fight again.
local function pace(run: Run, on: boolean, now: number)
	if on and not run.race then
		run.streak, run.raceFrom = 0, now
	elseif run.race and not on and run.streak > 0 then
		push(run, "raced", { waves = run.streak, seconds = now - run.raceFrom, level = run.level })
	end
	run.race = on
end

-- What the phone shows of it, and where it dashes to: the middle of the next circle, or through the last barrier of a level.
local function racing(run: Run, x: number, z: number): { [string]: number }?
	return if run.race then { from = run.raceFrom, waves = run.streak, x = x, z = z } else nil
end

-- Tells the phone what is ahead. weak = the player has less power than the round asks for.
local function sign(run: Run, cut: boolean?)
	local info, wall, o = run.ahead :: Info, run.wall, run.area.origin
	local ring, dx, dz = run.area.rings[info.circle], Shapes.dir(wall.face)
	local asks = info.recommended * hard(run.person)
	push(run, "gate", {
		x = wall.x, z = wall.z, face = wall.face, width = wall.width, level = info.level, index = info.index, count = info.count, kind = info.kind,
		boss = info.boss, beast = info.beast, recommended = asks, weak = run.person.stats.power < asks or nil, back = run.back, bonus = run.bonus,
		next = run.onward, shut = run.shut, open = run.open or nil, stay = run.stay or nil, cut = cut or nil,
		race = if run.onward then racing(run, wall.x + dx * THROUGH, wall.z + dz * THROUGH) else racing(run, o.x + ring.x, o.z + ring.z),
	})
end

local function burst(run: Run, now: number)
	if run.burstAt and now >= run.burstAt then
		run.burstAt = nil
		crack(run, 0, 3)
	end
end

-- A round is won, or a level begins: the way to what comes next.
local function stand(run: Run, now: number)
	local person = run.person
	run.phase, run.at, run.open, run.crack, run.stay = "gate", now, false, 0, false
	lookAhead(run)
	run.back = if run.info then now + (if Boosts.perk(person.profile, "swift") then Config.Rebirth.swift else Config.Fight.back) else nil
	pace(run, run.shut == nil and races(person, run.ahead :: Info), now)
	if person.auto and run.info and turnsBack(run) then
		pace(run, false, now)
		run.stay = true
	end
	local fighter = run.fight.fighters[person.player.UserId]
	local cut = run.race and fighter ~= nil and fighter.sceneHits > now -- nobody is left for the ultimate that is being cast
	if cut then
		fighter.sceneHits, fighter.sceneUntil = 0, 0
	end
	run.fight:clear()
	if run.info and run.shut == nil then
		run.open = true
		run.burstAt = now + (if run.race then 0 else Config.Fight.burst)
	end
	sign(run, cut)
	if run.race then
		burst(run, now)
	end
end

local function begin(run: Run, info: Info, now: number, again: boolean)
	local at, o = run.area.rings[info.circle], run.area.origin
	local x, z, times = o.x + at.x, o.z + at.z, strength(run.person, info)
	run.info, run.phase, run.at, run.back, run.awaySince = info, "fight", now, nil, nil
	run.index, run.kind, run.recommended, run.auto = info.index, info.kind, info.recommended, run.person.auto
	if not run.opening then
		lookAhead(run)
		if run.open and again then
			crack(run, 1, 0) -- the enemies are back, and the barrier behind them is whole again
		end
	end
	run.open, run.crack, run.stay, run.burstAt = false, 0, false, nil
	push(run, "round", {
		level = info.level, index = info.index, count = info.count, kind = info.kind, recommended = info.recommended * hard(run.person),
		word = Rounds.word(info), boss = info.boss, beast = info.beast, enraged = info.enraged, x = x, z = z, radius = run.area.ringRadius, bonus = run.bonus, again = again,
		wall = if not run.opening and bursts(run) then run.wall else nil, -- this barrier cracks and bursts with them
		opening = run.opening or nil, race = racing(run, x, z), known = info.level <= run.person.profile.cleared or nil,
	})
	run.fight:move(x, z)
	if run.opening then
		run.lessons = Lessons.new(run.fight, run.person.player.UserId, function(event, fields)
			push(run, event, fields)
		end, now)
		return
	end
	run.fight:begin(info :: any, info.recommended * times, Runs.health(run.person.profile, info) * times, run.race)
	if run.race and info.kind ~= "wave" and info.level > run.person.profile.cleared then
		run.fight:pause(run.person.player.UserId, Config.Race.show) -- the first time you see who it is
	end
	-- the last round of a level: the next level is loaded meanwhile, so that nobody waits for it. A race needs a second for a
	-- round, so there it begins in the middle of the level too
	local soon = info.index == info.count or (run.race and info.index == info.count // 2)
	if soon and info.level < Levels.cap(run.person.profile.rebirths) then
		World.ahead(run.person.player, Levels.get(info.level + 1).area, Config.Start.x, Config.Start.z)
	end
	local later = run.area.rings[info.circle + 2]
	if later then
		World.ahead(run.person.player, run.area, later.x, later.z) -- the line is long, and a race runs fast
	end
end

local function win(run: Run, now: number)
	local info, person = run.info :: Info, run.person
	local won = Pay.round(person, info, run.bonus, now, run.race)
	run.streak += if run.race then 1 else 0
	run.ink += won.ink
	run.power += won.power
	person.care = math.max(1, person.care * Config.Auto.calm)
	if person.lost and person.lost.level == info.level and person.lost.index == info.index then
		person.lost = nil
	end
	push(run, "clear", {
		level = info.level, index = info.index, kind = info.kind, ink = won.ink, power = won.power, torn = won.torn, colour = won.colour,
		bonus = run.bonus, x = run.last[1], z = run.last[2],
	})
	if info.kind == "captain" then
		push(run, "captain", { boss = info.boss, level = info.level, first = won.first, book = if won.book then won.book.id else nil })
	elseif info.kind == "wild" then
		push(run, "wild", { beast = info.beast, first = won.first, torn = won.torn })
	end
	run.fight:breath(person.player.UserId, Config.Fight.breath)
	for _, fn in wins do
		fn(person, run.area, info, won)
	end
	People.changed(person)
	stand(run, now)
end

-- ───────────────────────── coming and going ─────────────────────────

function Runs.drop(person: Person)
	list[person] = nil
	person.run = nil
end

-- The run is over: other systems keep or empty the bag, and the phone hears the sums.
local function finish(run: Run, how: string, now: number)
	local things: { any }? = nil
	pace(run, false, now)
	for _, fn in overs do
		things = fn(run.person, how, run) or things
	end
	push(run, "over", {
		how = how, level = run.level, index = run.index, ink = run.ink, power = run.power, seconds = now - run.since, things = things,
		recommended = if run.info then run.info.recommended * hard(run.person) else nil, -- what the last round asked for
		boss = if run.info and run.info.kind ~= "wave" then run.info.kind else nil, -- and whether it was a boss, who wants to be dodged
	})
end

local function home(run: Run, now: number)
	local person = run.person
	push(run, "leave")
	flush(run)
	Runs.drop(person)
	local ready = Farm.sure(Goals.ahead(person.profile), person.stats.power / hard(person), person.care)
	person.setOut = now + (if ready then Config.Auto.home else Config.Auto.train)
	World.arrive(person.player, HUB)
	People.changed(person)
end

-- Down to the last bit of health: the bag, the place in the level and the bonus are gone. Everything else stays.
local function fall(run: Run, now: number)
	local person = run.person
	local profile = person.profile
	local info, lost = run.info :: Info, person.lost
	run.phase, run.at = "down", now
	person.care = math.min(Config.Auto.careMost, person.care * Config.Auto.care)
	local again = lost ~= nil and lost.level == info.level and lost.index == info.index
	person.lost = { level = info.level, index = info.index, times = if again and lost then lost.times + 1 else 1 }
	finish(run, "fell", now)
	if not person.auto then
		profile.place = math.min(profile.place, Levels.fair(profile, person.steady)) -- the door leads to something easier
	end
	People.changed(person)
end

-- Starts a level, at the beginning of a run or in the middle of one.
local function start(run: Run, n: number, walk: boolean?)
	local person, level = run.person, Levels.get(n)
	local area, o, ring = level.area, level.area.origin, level.area.rings[1]
	local f = run.fight.fighters[person.player.UserId]
	run.level, run.tier, run.area, run.x, run.z = n, level.tier, area, o.x + ring.x, o.z + ring.z
	run.info, run.index, run.phase, run.back, run.last = nil, 1, "arrive", nil, { run.x, run.z }
	run.open, run.crack, run.stay, run.burstAt = false, 0, false, nil
	run.fight:clear()
	table.clear(run.fight.patches)
	run.fight:move(run.x, run.z)
	person.profile.area = area.id
	local asks, times = {}, hard(person) -- what every barrier of this level asks for, the last one = the next level
	for i = 1, #area.rounds do
		asks[i] = Rounds.meet(person.profile, n, i).recommended * times
	end
	asks[#asks + 1] = Rounds.get(n + 1, 1).recommended * times
	push(run, "enter", {
		level = n, area = area.id, tier = level.tier, x = run.x, z = run.z, radius = area.ringRadius, hp = f.hp, max = f.max, bonus = run.bonus,
		auto = person.auto, asks = asks, opening = run.opening or nil,
	})
	flush(run)
	local function here()
		if list[person] ~= run or run.phase ~= "arrive" then
			return
		elseif run.opening then
			begin(run, OPENING, Workspace:GetServerTimeNow(), false)
		else
			stand(run, Workspace:GetServerTimeNow())
		end
	end
	if walk then
		here()
	elseif run.opening then
		World.move(person.player, area, ring.x, ring.z + Config.Opening.from, 0, here)
	else
		World.move(person.player, area, Config.Start.x, Config.Start.z, 0, here)
	end
	People.changed(person)
end

-- Grimoire and beast fight by themselves unless a setting says no. Auto-farm needs both.
function Runs.switches(person: Person)
	local run = person.run :: Run?
	local f = if run then run.fight.fighters[person.player.UserId] else nil
	if f then
		local settings = person.profile.settings
		f.auto = person.auto
		f.bookAuto = person.auto or settings.bookAuto ~= "off"
		f.beastAuto = person.auto or settings.beastAuto ~= "off"
	end
end

-- A new run, not yet anywhere.
local function launch(person: Person, n: number, opening: boolean): Run
	local now = Workspace:GetServerTimeNow()
	local run: Run = {
		person = person, level = n, tier = 1, area = HUB, x = 0, z = 0, fight = nil :: any, phase = "arrive", at = now,
		info = nil, ahead = nil, onward = false, shut = nil, wall = FIRST, open = false, crack = 0, burstAt = nil, stay = false, back = nil, waves = 0, bonus = 0,
		index = 1, kind = "wave", recommended = 0, auto = person.auto, since = now, ink = 0, power = 0, opening = opening, lessons = nil,
		awaySince = nil, out = {}, last = { 0, 0 }, seq = 0, snap = "", race = false, streak = 0, raceFrom = now,
	}
	run.fight = Fight.new({ x = 0, z = 0, radius = HUB.ringRadius, emit = hear(run), rng = math.random :: any, now = now })
	run.fight:join(person.player.UserId, person.stats)
	listen(run)
	list[person] = run
	person.run = run
	person.lastClear = now
	Runs.switches(person)
	return run
end

-- Starts a run. walk = the player is already standing in front of the barrier, so nobody is moved. alone = auto-farm
-- picked the level, so the door of the lobby still leads to the one the player chose.
function Runs.enter(person: Person, n: number, walk: boolean?, alone: boolean?): boolean
	local profile, now = person.profile, Workspace:GetServerTimeNow()
	local ok, why = Runs.allowed(profile, n)
	local old = person.run :: Run?
	if profile.book == "" then
		return false
	elseif not ok or (old and old.phase ~= "gate") then
		Link.toast(person.player, why or "Finish this fight first", "bad")
		return false
	end
	if old then
		finish(old, "home", now)
		flush(old)
		Runs.drop(person)
	end
	if not alone then
		profile.place = n
	end
	start(launch(person, n, false), n, walk)
	return true
end

-- The very first fight, right after choosing a grimoire. The phone asks for it.
function Runs.opening(person: Person)
	if not person.run and Flags.on("opening") and Goals.opening(person.profile) then
		start(launch(person, 1, true), 1)
	end
end

-- The last enemy has fallen: a moment to see it, then back to the lobby for the clan.
local function opened(run: Run, now: number)
	run.phase, run.at = "opened", now
	Pay.count(run.person.profile, "opening")
	push(run, "opened")
end

-- Home. Safe between two rounds and in a race; in the middle of a real fight it is giving up, and the bag is lost.
function Runs.leave(person: Person)
	local run, now = person.run :: Run?, Workspace:GetServerTimeNow()
	if not run then
		World.arrive(person.player, HUB)
	elseif run.opening then
		opened(run, now)
		home(run, now)
	elseif run.phase ~= "down" then
		finish(run, if run.phase == "fight" and not run.race then "fell" else "home", now)
		home(run, now)
	end
end

-- The player has left the game. A lost connection never costs the bag.
function Runs.quit(person: Person)
	local run = person.run :: Run?
	if run then
		if run.phase ~= "down" and not run.opening then
			finish(run, "home", Workspace:GetServerTimeNow())
		end
		Runs.drop(person)
	end
end

-- After a respawn: back into the run where it was, or to the lobby. It heals nothing.
function Runs.back(person: Person)
	local run = person.run :: Run?
	if not run then
		World.arrive(person.player, HUB)
	elseif run.info then
		local ring = run.area.rings[run.info.circle]
		World.move(person.player, run.area, ring.x, ring.z + run.area.ringRadius - 9, 0)
	else
		World.move(person.player, run.area, Config.Start.x, Config.Start.z, 0)
	end
end

-- ───────────────────────── what a player can do ─────────────────────────

function Runs.autoOpen(profile: Types.Profile): boolean
	return (profile.stats.captains or 0) >= Config.Auto.unlockCaptains and Flags.on("autoFarm")
end

function Runs.setAuto(person: Person, on: boolean)
	if on and not Runs.autoOpen(person.profile) then
		Link.toast(person.player, "Beat a captain first", "bad")
		return
	end
	person.auto, person.care, person.setOut = on, 1, 0
	Runs.switches(person)
	local run = person.run :: Run?
	if run and run.phase == "gate" and run.info then
		run.at, run.stay = Workspace:GetServerTimeNow(), on and turnsBack(run)
		sign(run)
	end
	Runs.say(person, "auto", { on = on })
	People.changed(person)
end

function Runs.cast(person: Person, slot: string, target: number?)
	local run = person.run :: Run?
	if run and run.lessons then
		if run.phase == "fight" then
			Lessons.cast(run.lessons, slot, target, Workspace:GetServerTimeNow())
		end
	elseif run and (run.phase == "fight" or run.phase == "gate") then
		run.fight:cast(person.player.UserId, slot, target)
	end
end

function Runs.holdBeast(person: Person, seconds: number)
	local run = person.run :: Run?
	if run then
		run.fight:holdBeast(person.player.UserId, seconds)
	end
end

function Runs.dodge(person: Person)
	local run = person.run :: Run?
	if run and run.lessons then
		Lessons.dodge(run.lessons, Workspace:GetServerTimeNow())
	elseif run then
		run.fight:dodge(person.player.UserId)
	end
end

-- In the lobby: walking up to the barrier starts a run without a menu, and auto-farm sets out when you stand still.
function Runs.wander(now: number)
	for player, person in People.all() do
		local x, z = World.where(player)
		if not person.run and person.ready and person.profile.book ~= "" and person.profile.clan ~= "" and x then
			local dx, dz = x - HUB.origin.x, z - HUB.origin.z
			local moved = math.abs(x - person.stood[1]) + math.abs(z - person.stood[2]) > 2
			person.stood = { x, z }
			if moved then
				person.setOut = math.max(person.setOut, now + Config.Auto.home)
			end
			if math.abs(dx) < FIRST.width / 2 + 10 and dz < FIRST.z + NEAR and dz > -FAR then
				local n = door(person.profile)
				Runs.enter(person, n, Levels.get(n).area == HUB)
			elseif person.auto and now >= person.setOut and dx < GRIND then
				Runs.enter(person, Runs.best(person), false, true)
			end
		end
	end
end

-- ───────────────────────── every step ─────────────────────────

-- Through the barrier: the next round begins, or the next level.
local function goOn(run: Run, now: number)
	run.waves += 1
	run.bonus = math.min(Config.Bonus.most, Config.Bonus.step * (run.waves - 1))
	local save = Pay.area(run.person.profile, run.area.id)
	if not save.open then
		save.open = true -- the first barrier of this place, told at once
		People.changed(run.person)
	end
	if run.onward then
		run.phase, run.at = "onward", now
	else
		begin(run, run.ahead :: Info, now, false)
	end
end

-- Between two rounds. Nobody has to hit anything: the first barrier bursts for whoever walks up to it, all others have burst
-- with the last enemy in front of them.
local function between(run: Run, now: number, x: number?, z: number)
	local person, wall = run.person, run.wall
	local dx, dz = Shapes.dir(wall.face)
	local deep = if x then (x - wall.x) * dx + (z - wall.z) * dz else -math.huge -- studs behind the barrier
	if not run.open and run.shut == nil and (run.race or deep > -NEAR) then
		run.open, run.burstAt = true, now
		sign(run)
	end
	burst(run, now)
	local fighter = run.fight.fighters[person.player.UserId]
	if run.open and (if run.race then now >= math.max(run.at + Config.Race.open, fighter.sceneUntil) else deep > PASSED) then
		goOn(run, now)
	elseif run.back and now >= run.back then
		begin(run, run.info :: Info, now, true)
	elseif person.auto and now >= run.at + (if run.info then Config.Auto.look else 1) then
		if run.stay or run.shut then
			finish(run, "home", now)
			home(run, now)
		elseif now >= run.at + STUCK then
			run.at = now
			World.move(person.player, run.area, wall.x + dx * (PASSED + 4) - run.area.origin.x, wall.z + dz * (PASSED + 4) - run.area.origin.z, 0)
		end
	end
end

local function keepNear(run: Run, now: number, here: boolean)
	if here or not run.person.auto then
		run.awaySince = nil
		return
	end
	run.awaySince = run.awaySince or now
	if now - (run.awaySince :: number) > PLACE_AFTER then
		run.awaySince = now
		local ring = run.area.rings[(run.info :: Info).circle]
		World.move(run.person.player, run.area, ring.x, ring.z + run.area.ringRadius * 0.5, 0)
	end
end

-- Whoever turns round in front of the first barrier, goes over to the shops beside it, or walks all the way back from a round
-- they have won, is simply in the lobby again. Nothing is lost.
local function strolledBack(run: Run, x: number, z: number): boolean
	local dx, dz = math.abs(x - HUB.origin.x), z - HUB.origin.z
	local away = dz > Config.Start.z + BACK or (dz > FIRST.z + NEAR + 2 and (dx > ASIDE or run.info ~= nil))
	return away and run.phase == "gate" and run.area == HUB and not run.person.auto
end

local function stepRun(run: Run, now: number, dt: number)
	local person = run.person
	local id = person.player.UserId
	local x, z, face = World.where(person.player)
	if x then
		if strolledBack(run, x, z) then
			if run.info then
				finish(run, "home", now)
			end
			push(run, "leave")
			flush(run)
			Runs.drop(person)
			People.changed(person)
			return
		end
		run.fight:place(id, x, z, face)
	end
	local lessons = run.lessons
	if run.phase ~= "arrive" then
		run.fight:step(now - (if lessons then Lessons.lag(lessons, now) else 0), if lessons then dt * lessons.rate else dt)
	end
	if run.phase == "gate" then
		between(run, now, x, z)
	elseif run.phase == "fight" and lessons then
		if Lessons.step(lessons, now) then
			opened(run, now)
		end
	elseif run.phase == "fight" then
		if run.fight:left() == 0 then
			win(run, now)
		elseif run.fight:allDown() then
			fall(run, now)
		else
			strain(run)
			keepNear(run, now, run.fight.fighters[id].here)
		end
	elseif run.phase == "onward" and now >= (if run.race then run.at + Config.Race.onward else math.max(run.at + Config.Fight.onward, run.fight.fighters[id].safeUntil)) then
		-- outside a race the last ultimate plays to its end first
		if not person.auto then
			person.profile.place = run.level + 1
		end
		start(run, run.level + 1)
	elseif (run.phase == "down" and now >= run.at + Config.Fight.getUp) or (run.phase == "opened" and now >= run.at + Config.Opening.after) then
		home(run, now)
	end
	if list[person] == run then
		for _, fn in steps do
			fn(person, run, now, x, z)
		end
		flush(run)
	end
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
			local b = Net.pack(run.seq, if run.lessons then now - Lessons.lag(run.lessons, now) else now, run.fight.x, run.fight.z, foes)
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
