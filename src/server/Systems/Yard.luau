--!strict
-- Power Level Grinding: beasts train at their player's station for as long as that player is in the lobby. Pays every
-- second, more while the player strikes in time, opens stations, sells them and brings finds. Phones only ask.
-- What everybody sees are attributes on the Player: Train = "station|beast:stage,beast:stage", Heat = how warm it is,
-- Aura = how far the aura of a long training has come, 0 to 4.
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Content = require(Shared.Content)
local Grind = require(Shared.Content.Grind)
local Economy = require(Shared.Rules.Economy)
local Levels = require(Shared.Rules.Levels)
local Loot = require(Shared.Rules.Loot)
local Rules = require(Shared.Rules.Yard)
local Link = require(script.Parent.Link)
local Pay = require(script.Parent.Pay)
local People = require(script.Parent.People)
local Profiles = require(script.Parent.Profiles)
local Runs = require(script.Parent.Runs)
local Shop = require(script.Parent.Shop)
local View = require(script.Parent.View)
local World = require(script.Parent.World)

type Person = People.Person
type Trainer = {
	person: Person,
	station: Rules.Station, spot: Vector3?, -- where the beasts stand
	team: { string },
	since: number, earned: number, -- server time, and power won since then
	paid: number, -- os.clock of the last pay
	points: number, -- training points that are not in the save yet
	heat: number, ring: number, cooled: number, -- how warm it is, the last ring that was struck, the last one that cooled
	find: number, -- seconds on the way to the next find
	found: { n: number, id: string }?, -- the last one
}

local Yard = {}

local HUB = Content.areas[1]
local NEAR = 70 -- studs from the station within which strikes count
local LATE = 1 -- a strike may be this many seconds on its way
local WRITE = 10 -- seconds between two times the beasts' training points go into the save
local EMBLEM = 4 -- pieces of a find
local BOND = 0.4 -- a second of training brings beast and player as close as this share of a second of fighting
local trainers: { [Person]: Trainer } = {}
local total: { [Person]: number } = {} -- power trained in this visit, for the board
local before: { [Person]: number } = {} -- the strongest station that was open a moment ago
local long: { [Person]: { seconds: number, away: number } } = {} -- of training without a break, and how long the break is

local function count(): number
	local n = 0
	for _ in trainers do
		n += 1
	end
	return n
end

local function mark(name: string): BasePart?
	local world = Workspace:FindFirstChild("World")
	local hub = world and world:FindFirstChild(HUB.id)
	local spots = hub and hub:FindFirstChild("Spots")
	local part = spots and spots:FindFirstChild(name)
	return if part and part:IsA("BasePart") then part else nil
end

local function spotOf(station: Rules.Station): Vector3?
	local part = mark(station.spot)
	return part and part.CFrame.Position
end

local function near(t: Trainer): boolean
	local root = World.root(t.person.player)
	return root ~= nil and t.spot ~= nil and (root.CFrame.Position - t.spot).Magnitude < NEAR
end

-- Who trains for this player: the beast they picked, or the one at their side. Nobody = the grimoire.
local function teamOf(profile: any): { string }
	local lead = profile.yard.beast
	return Rules.team(profile, if lead ~= "" then lead else profile.beast)
end

-- ───────────── pay ─────────────

-- What every player sees: the station, and each beast with the stage of its bond.
local function wear(t: Trainer)
	local beasts, team = (t.person.profile :: any).beasts, {}
	for i, id in t.team do
		team[i] = `{id}:{if beasts[id] then beasts[id].star else 0}`
	end
	t.person.player:SetAttribute("Train", `{t.station.id}|{table.concat(team, ",")}`)
	t.person.player:SetAttribute("Heat", t.heat)
end

local function learned(t: Trainer)
	local beasts = (t.person.profile :: any).beasts
	for _, id in t.team do
		if beasts[id] then
			beasts[id].train = (beasts[id].train or 0) + t.points
		end
	end
	t.points = 0
	wear(t)
end

-- An emblem of the station's own level. The better the station, the better the chances, see Rules/Loot. Where paid
-- chances are forbidden, a bought station finds what a free one does. The first forge holds only its own four emblems.
local function find(t: Trainer)
	local profile: any = t.person.profile
	if profile.forges == 0 then
		return
	end
	local level = if t.station.level > 0 then t.station.level else Levels.top(profile)
	local kind = if t.station.price and Shop.random(t.person.player) then t.station.kind else "free"
	local id = Loot.found(level, kind, Pay.rng)
	Loot.add(profile.loot, id, EMBLEM)
	t.found = { n = (if t.found then t.found.n else 0) + 1, id = id }
end

-- The power so many seconds are worth as warm as it is now.
local function worth(t: Trainer, seconds: number): number
	return Rules.pay(t.person.profile, t.person.boosts, t.station.times * Rules.warm(t.heat), #t.team, seconds) * Rules.together(count())
end

local function pay(t: Trainer, seconds: number)
	local person = t.person
	local profile, warm = person.profile, Rules.warm(t.heat)
	local got = Economy.learn(profile, person.boosts, worth(t, seconds))
	t.earned += got
	total[person] = (total[person] or 0) + got
	t.points += Rules.point * warm * seconds
	if t.points >= Rules.point * WRITE then
		learned(t)
		person.player:SetAttribute("Trained", math.floor(total[person]))
	end
	if Pay.onTrain then
		Pay.onTrain(person, Economy.pace * BOND * warm * seconds)
	end
	t.find += seconds * (1 + t.heat / Rules.heat.steps)
	if t.find >= Grind.Find.every then
		t.find = 0
		find(t)
	end
	People.changed(person)
end

-- ───────────── start and stop ─────────────

local function stop(person: Person)
	local t = trainers[person]
	if t then
		learned(t)
		trainers[person] = nil
		person.player:SetAttribute("Train", nil)
		person.player:SetAttribute("Heat", nil)
		View.push(person)
	end
end

local function start(person: Person)
	local profile: any = person.profile
	local station = Rules.get(profile, profile.yard.target)
	if not station or not station.open then
		profile.yard.target = ""
		return
	end
	local t: Trainer = {
		person = person, station = station, spot = spotOf(station), team = teamOf(profile),
		since = Workspace:GetServerTimeNow(), earned = 0, paid = os.clock(), points = 0, heat = 0, ring = 0, cooled = 0, find = 0, found = nil,
	}
	trainers[person] = t
	total[person] = total[person] or 0
	wear(t)
	View.push(person)
end

-- ───────────── strikes ─────────────

local function warmTo(t: Trainer, heat: number)
	heat = math.clamp(heat, 0, Rules.heat.steps)
	if heat ~= t.heat then
		t.heat = heat
		t.person.player:SetAttribute("Heat", heat)
	end
	View.push(t.person)
end

-- The phone says when it struck, in milliseconds since the training began. That has to be just now, and every ring counts once.
local function strike(person: Person, ms: number)
	local t = trainers[person]
	if not t or not near(t) then
		return
	end
	local at = t.since + ms / 1000
	if math.abs(Workspace:GetServerTimeNow() - at) > LATE then
		return
	end
	local grade, ring = Rules.grade(t.station.target, at)
	if ring > t.ring then
		t.ring, t.cooled = ring, ring
		if grade == "perfect" then
			(person.profile :: any).yard.marks += 1
		end
		warmTo(t, t.heat + Rules.heat.up[grade])
	end
end

local function cool(t: Trainer, now: number)
	local ring = math.floor((now - LATE) / Rules.pulse(t.station.target))
	if t.heat > 0 and ring > t.cooled and ring - t.ring > Rules.heat.rest then
		t.cooled = ring
		warmTo(t, t.heat - 1)
	end
end

-- ───────────── every moment ─────────────

local function wanted(person: Person): boolean
	return (person.profile :: any).yard.target ~= "" and person.profile.book ~= "" and Runs.inLobby(person)
end

-- The same beasts as when it started? Somebody may have won, forged or picked another one since.
local function same(t: Trainer): boolean
	return table.concat(t.team, ",") == table.concat(teamOf(t.person.profile), ",")
end

-- A stronger station has opened: the beasts move there by themselves.
local function moveUp(person: Person)
	local profile: any = person.profile
	local best = Rules.best(profile)
	local last = before[person]
	before[person] = best.times
	if person.auto and profile.yard.target == "" then
		profile.yard.target = best.id -- auto-farm trains too, whenever it is at home
	elseif last and best.times > last and profile.yard.target ~= "" then
		profile.yard.target = best.id
		stop(person)
		Link.toast(person.player, `New station: {best.target.name}, {best.times}x`, "good")
	end
end

-- Minutes of training without a break build up an aura that everybody sees. It gives no power.
local function glow(person: Person, seconds: number)
	local t, l = trainers[person], long[person]
	if t and near(t) then
		l = l or { seconds = 0, away = 0 }
		l.seconds, l.away = l.seconds + seconds, 0
		long[person] = l
	elseif l then
		l.away += seconds
		if l.away > Rules.auraRest then
			long[person], l = nil, nil :: any
		end
	end
	local steps = if l then Rules.auraOf(l.seconds) else 0
	if (person.player:GetAttribute("Aura") or 0) ~= steps then
		person.player:SetAttribute("Aura", steps)
	end
end

local last = os.clock()
local function step()
	local clock, now = os.clock(), Workspace:GetServerTimeNow()
	local passed = math.min(clock - last, 5)
	last = clock
	for _, person in People.all() do
		if person.profile.book ~= "" then
			moveUp(person)
		end
		local t = trainers[person]
		if not wanted(person) then
			stop(person)
		elseif not t then
			start(person)
		else
			cool(t, now)
			if clock - t.paid >= 1 then
				if not same(t) then
					learned(t)
					t.team = teamOf(person.profile)
					wear(t)
				end
				local seconds = math.min(clock - t.paid, 5)
				t.paid = clock
				pay(t, seconds)
			end
		end
		glow(person, passed)
	end
end

-- ───────────── what phones ask ─────────────

local function train(person: Person, id: string, beastId: string)
	local profile: any = person.profile
	local station = if id ~= "" then Rules.get(profile, id) else nil
	if id == "" then
		profile.yard.target = ""
	elseif station and station.open then
		profile.yard.target = station.id
		profile.yard.beast = if profile.beasts[beastId] then beastId else ""
	else
		return
	end
	stop(person)
	View.push(person)
end

local function buy(person: Person, id: string)
	local item = Rules.want(person.profile, id)
	if item then
		Shop.buy(person, item)
	end
end

-- To the foot of the hill, or straight to the free stations of the level this player fights in. Back = to the square.
local function travel(person: Person, goal: string)
	local player = person.player
	if not Runs.inLobby(person) then
		return
	elseif goal == "square" then
		World.arrive(player, HUB)
	elseif goal == "grind" then
		local step = (Levels.top(person.profile) - 1) % Rules.levels * Rules.steps // Rules.levels + 1
		local part = mark(if step == 1 then "Grind" else string.format("Way%02d", step))
		local character = player.Character
		if part and character then
			local side = player.UserId % 5 * 2.4 - 4.8
			character:PivotTo(part.CFrame * CFrame.new(side, 3, 0))
		end
	end
end

-- Won waves of the highest level open its free stations one after another.
local function won(person: Person, _area: any, info: any)
	local yard, top = (person.profile :: any).yard, Levels.top(person.profile)
	if yard.level ~= top then
		yard.level, yard.waves = top, 0
	end
	if info.level == top then
		yard.waves = math.max(yard.waves, info.index)
	end
end

-- What the beasts learned while their player was away.
local function back(person: Person)
	local away = person.offline
	local profile: any = person.profile
	if away and profile.yard.target ~= "" then
		for _, id in teamOf(profile) do
			local owned = profile.beasts[id]
			owned.train = (owned.train or 0) + Rules.point * Rules.away * away.seconds
		end
		People.changed(person)
	end
end

-- What this player's screen gets, see Rules/Yard for the numbers.
local function view(person: Person, out: { [string]: any })
	local t = trainers[person]
	out.training = if t
		then {
			target = t.station.id, beast = t.team[1] or "", team = t.team, since = t.since, heat = t.heat, found = t.found,
			rate = worth(t, 60) * t.person.boosts.timesPower, earned = math.floor(t.earned),
		}
		else nil
end

function Yard.start()
	local function on(name: string, fn: (Person, ...any) -> ())
		Link.on(name, function(player, ...)
			local person = People.get(player)
			if person then
				fn(person, ...)
			end
		end)
	end
	on("Train", train)
	on("Strike", strike)
	on("BuyStation", buy)
	on("Travel", travel)
	View.extra(view)
	Runs.onWin(won)
	People.onJoin(back)
	Profiles.beforeSave(function(player)
		for person, t in trainers do
			if person.player == player then
				learned(t)
			end
		end
	end)
	Players.PlayerRemoving:Connect(function(player)
		for person in total do
			if person.player == player then
				stop(person)
				total[person], before[person], long[person] = nil, nil, nil
			end
		end
	end)
	task.spawn(function()
		while true do
			task.wait(0.25)
			step()
		end
	end)
end

return Yard
