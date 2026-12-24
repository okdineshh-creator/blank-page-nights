--!strict
-- The training yard: gives every trainer a place, pays them every second while they are in the lobby, and puts up the
-- golden marks. Phones only ask. What everybody sees is the attribute "Train" on the Player: "place|target|beasts".
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Content = require(Shared.Content)
local Economy = require(Shared.Rules.Economy)
local Rules = require(Shared.Rules.Yard)
local Link = require(script.Parent.Link)
local Pay = require(script.Parent.Pay)
local People = require(script.Parent.People)
local Profiles = require(script.Parent.Profiles)
local Runs = require(script.Parent.Runs)
local View = require(script.Parent.View)
local World = require(script.Parent.World)

type Person = People.Person
type Trainer = {
	person: Person,
	place: number, spot: Vector3?, -- where the beasts stand
	target: Rules.Target, team: { string },
	since: number, earned: number, -- server time, and power won since then
	paid: number, -- os.clock of the last pay
	ink: number, points: number, -- parts that are not whole or not written down yet
	mark: { id: number, til: number }?, marks: number, nextMark: number, streak: number, -- server times
}

local Yard = {}

local NEAR = 70 -- studs from the place within which a player gets golden marks
local WRITE = 10 -- seconds between two times the beasts' training points go into the save
local trainers: { [Person]: Trainer } = {}
local places: { [number]: Trainer } = {}
local total: { [Person]: number } = {} -- power trained in this visit, for the sign in the yard

local function count(): number
	local n = 0
	for _ in trainers do
		n += 1
	end
	return n
end

local function spotOf(place: number): Vector3?
	local world = Workspace:FindFirstChild("World")
	local hub = world and world:FindFirstChild(Content.areas[1].id)
	local spots = hub and hub:FindFirstChild("Spots")
	local part = spots and spots:FindFirstChild(string.format("Train%02d", place))
	return if part and part:IsA("BasePart") then part.CFrame.Position else nil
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

-- What every player sees: the place, the target, and each beast with the stage of its bond.
local function wear(t: Trainer)
	local beasts, team = (t.person.profile :: any).beasts, {}
	for i, id in t.team do
		team[i] = `{id}:{if beasts[id] then beasts[id].star else 0}`
	end
	t.person.player:SetAttribute("Train", `{t.place}|{t.target.id}|{table.concat(team, ",")}`)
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

-- What so many seconds of training are worth, counted in won waves.
local function worth(t: Trainer, seconds: number): number
	return Rules.waves(t.target.id, #t.team, seconds) * Rules.together(count()) * Rules.boost(t.person.profile)
end

local function pay(t: Trainer, seconds: number)
	local person = t.person
	local got = Pay.train(person, worth(t, seconds))
	t.earned += got
	total[person] = (total[person] or 0) + got
	t.points += Rules.point * t.target.learn * seconds
	if t.points >= Rules.point * t.target.learn * WRITE then
		learned(t)
		person.player:SetAttribute("Trained", math.floor(total[person]))
	end
	if t.target.ink > 0 then
		t.ink += Economy.waveInk(person.profile) * Economy.pace * t.target.ink * seconds
		if t.ink >= 1 then
			Pay.ink(person.profile, math.floor(t.ink))
			t.ink -= math.floor(t.ink)
		end
	end
	People.changed(person)
end

-- ───────────── start and stop ─────────────

local function show(t: Trainer)
	wear(t)
	View.push(t.person)
end

local function stop(person: Person)
	local t = trainers[person]
	if t then
		learned(t)
		trainers[person], places[t.place] = nil, nil
		person.player:SetAttribute("Train", nil)
		View.push(person)
	end
end

local function start(person: Person)
	local target = Rules.get((person.profile :: any).yard.target)
	local place = 1
	while places[place] do
		place += 1
	end
	if not target or place > Rules.places then
		return
	end
	local now = Workspace:GetServerTimeNow()
	local t: Trainer = {
		person = person, place = place, spot = spotOf(place), target = target, team = teamOf(person.profile),
		since = now, earned = 0, paid = os.clock(), ink = 0, points = 0,
		mark = nil, marks = 0, nextMark = now + Rules.mark.first, streak = 0,
	}
	trainers[person], places[place] = t, t
	total[person] = total[person] or 0
	show(t)
end

-- ───────────── golden marks ─────────────

local function marks(t: Trainer, now: number)
	local mark = t.mark
	if mark then
		if now > mark.til + Rules.mark.late then
			t.mark, t.streak, t.nextMark = nil, 0, now + Rules.mark.gap
			View.push(t.person)
		end
	elseif now >= t.nextMark and near(t) then
		t.marks += 1
		t.mark = { id = t.marks, til = now + Rules.mark.stay }
		View.push(t.person)
	end
end

-- A tap on the mark. Too late, or a number that is not up: nothing happens.
local function hit(person: Person, id: number)
	local t = trainers[person]
	local mark = t and t.mark
	if not t or not mark or mark.id ~= id then
		return
	end
	local streaks = Rules.mark.worth
	t.mark, t.nextMark = nil, Workspace:GetServerTimeNow() + Rules.mark.gap
	t.streak = math.min(t.streak + 1, #streaks)
	local yard = (person.profile :: any).yard
	yard.marks += 1
	pay(t, streaks[t.streak])
end

-- ───────────── every moment ─────────────

local function wanted(person: Person): boolean
	return (person.profile :: any).yard.target ~= "" and person.profile.book ~= "" and Runs.inLobby(person)
end

-- The same beasts as when it started? Somebody may have won, forged or picked another one since.
local function same(t: Trainer): boolean
	return table.concat(t.team, ",") == table.concat(teamOf(t.person.profile), ",")
end

local function step()
	local clock, now = os.clock(), Workspace:GetServerTimeNow()
	for _, person in People.all() do
		local t = trainers[person]
		if not wanted(person) then
			stop(person)
		elseif not t then
			start(person)
		else
			marks(t, now)
			if clock - t.paid >= 1 then
				if not same(t) then
					learned(t)
					t.team = teamOf(person.profile)
					show(t)
				end
				local seconds = math.min(clock - t.paid, 5)
				t.paid = clock
				pay(t, seconds)
			end
		end
	end
end

local function train(person: Person, targetId: string, beastId: string)
	local profile: any = person.profile
	if targetId == "" then
		profile.yard.target = ""
	elseif Rules.isOpen(profile, targetId) then
		profile.yard.target = targetId
		profile.yard.beast = if profile.beasts[beastId] then beastId else ""
	else
		return
	end
	stop(person)
	View.push(person)
end

-- What the beasts learned while their player was away.
local function back(person: Person)
	local away = person.offline
	local profile: any = person.profile
	local target = Rules.get(profile.yard.target)
	if away and target then
		for _, id in teamOf(profile) do
			local owned = profile.beasts[id]
			owned.train = (owned.train or 0) + Rules.point * target.learn * Rules.away * away.seconds
		end
		People.changed(person)
	end
end

-- What this player's screen gets, see Rules/Yard for the numbers.
local function view(person: Person, out: { [string]: any })
	local t = trainers[person]
	out.training = if t
		then {
			target = t.target.id, beast = t.team[1] or "", team = t.team, place = t.place, since = t.since,
			rate = Economy.trained(person.profile, person.boosts, worth(t, 60)),
			earned = math.floor(t.earned), streak = t.streak, mark = t.mark,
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
	on("Mark", hit)
	View.extra(view)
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
				total[person] = nil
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
