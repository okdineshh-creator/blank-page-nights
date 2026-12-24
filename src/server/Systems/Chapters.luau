--!strict
-- The Lost Chapters on the server: the second grimoire, the notes after a boss, the giant beast and Red Ink.
-- Which of them a player has comes from their rebirths. All numbers are in Shared/Rules/Chapters.
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Content = require(Shared.Content)
local Rules = require(Shared.Rules.Chapters)
local Link = require(script.Parent.Link)
local Pay = require(script.Parent.Pay)
local People = require(script.Parent.People)
local Runs: any = require(script.Parent.Runs) -- strike takes words of our own that its type does not know
local View = require(script.Parent.View)

type Person = any
type State = { -- what lasts for one run
	twinAt: number, twins: number, -- os.clock of the next strike, and how many there were
	gauge: number, shown: number, full: number?, -- 0 to 1, what the phone knows, and os.clock when it was full
	giant: { til: number, blow: number }?, -- os.clock when it ends and when the next blow falls
	offer: { string }?, til: number, -- server time
}

local Chapters = {}

local WAIT = 1.5 -- with a beast that fights by itself, it grows this long after the gauge is full
local states: { [Person]: State } = {}

local function stateOf(person: Person): State
	local s: State = states[person] or { twinAt = 0, twins = 0, gauge = 0, shown = 0, til = 0 }
	states[person] = s
	return s
end

-- What other players see: the second book at the player's side and the strength of the curse.
local function wear(person: Person)
	local profile = person.profile
	local twin = if Rules.open(profile, "twin") and profile.chapters.twin ~= profile.book then profile.chapters.twin else ""
	local curse = if Rules.open(profile, "red") then profile.chapters.curse else 0
	local player: Player = person.player
	if (player:GetAttribute("Twin") or "") ~= twin then
		player:SetAttribute("Twin", if twin ~= "" then twin else nil)
	end
	if (player:GetAttribute("Curse") or 0) ~= curse then
		player:SetAttribute("Curse", if curse > 0 then curse else nil)
	end
end

-- ───────────── Twin Books ─────────────

local function twin(person: Person, s: State, now: number)
	local profile = person.profile
	local book = profile.chapters.twin
	if now < s.twinAt or book == "" or book == profile.book or not Rules.open(profile, "twin") then
		return
	end
	local both = (s.twins + 1) % Rules.twin.every == 0
	local mix = Rules.mix(Content.book[profile.book].element, Content.book[book].element)
	local hit = Runs.strike(person, {
		share = if both then mix.share else Rules.twin.share, radius = if both then mix.radius else Rules.twin.radius, after = Rules.twin.after,
		book = book, from = "twin", mix = if both then mix.name else nil,
	})
	s.twinAt = now + (if hit == false then 0.3 else Rules.twin.gap)
	if hit ~= false then
		s.twins += 1
	end
end

-- ───────────── Margin Notes ─────────────

local function take(person: Person, s: State, i: number)
	local offer = s.offer
	if offer then
		s.offer = nil
		table.insert(person.profile.chapters.notes, offer[i])
		People.changed(person)
	end
end

local function offer(person: Person, info: any)
	if Rules.open(person.profile, "notes") and (info.kind == "mid" or info.kind == "captain" or info.kind == "wild") then
		local s = stateOf(person)
		take(person, s, 2)
		s.offer, s.til = Rules.draw(Pay.rng), Workspace:GetServerTimeNow() + Rules.choose
		View.push(person)
	end
end

-- ───────────── Colossus ─────────────

local function hasBeast(profile: any): boolean
	return profile.beast ~= "" and profile.beasts[profile.beast] ~= nil
end

local function fill(person: Person, amount: number)
	local s = states[person]
	if not s or s.giant or s.gauge >= 1 or not Rules.open(person.profile, "colossus") or not hasBeast(person.profile) then
		return
	end
	s.gauge = math.min(1, s.gauge + amount / math.max(person.stats.power, 1) / Rules.colossus.full)
	if s.gauge >= 1 then
		s.full = os.clock()
	end
	if s.gauge >= 1 or s.gauge - s.shown >= 0.02 then
		s.shown = s.gauge
		View.push(person)
	end
end

local function grow(person: Person)
	local s = states[person]
	if s and s.gauge >= 1 and not s.giant and hasBeast(person.profile) and not Runs.inLobby(person) then
		local now = os.clock()
		s.giant = { til = now + Rules.colossus.grow + Rules.colossus.time, blow = now + Rules.colossus.grow }
		s.gauge, s.shown, s.full = 0, 0, nil
		person.player:SetAttribute("Giant", Workspace:GetServerTimeNow() + Rules.colossus.grow + Rules.colossus.time)
		View.push(person)
	end
end

local function shrink(person: Person, s: State)
	s.giant = nil
	person.player:SetAttribute("Giant", nil)
	View.push(person)
end

local function giant(person: Person, s: State, now: number)
	local g = s.giant
	if g then
		if now >= g.til then
			shrink(person, s)
		elseif now >= g.blow then
			local hit = Runs.strike(person, { share = Rules.colossus.share, radius = Rules.colossus.radius, after = Rules.colossus.after, from = "giant" })
			g.blow = now + (if hit == false then 0.3 else Rules.colossus.gap)
		end
	elseif s.full and now - s.full > WAIT and person.profile.settings.beastAuto ~= "off" then
		grow(person)
	end
end

-- ───────────── the run ─────────────

local function step(person: Person)
	local s, now = stateOf(person), os.clock()
	twin(person, s, now)
	giant(person, s, now)
	if s.offer and Workspace:GetServerTimeNow() > s.til then
		take(person, s, 2)
	end
end

local function over(person: Person)
	local s = states[person]
	if s and s.giant then
		shrink(person, s)
	end
	states[person] = nil
	if #person.profile.chapters.notes > 0 then
		person.profile.chapters.notes = {}
		People.changed(person)
	end
	View.push(person)
end

-- ───────────── what phones ask ─────────────

local function chooseTwin(person: Person, id: string)
	local profile = person.profile
	if Rules.open(profile, "twin") and (id == "" or (profile.books[id] and id ~= profile.book)) then
		profile.chapters.twin = id
		wear(person)
		View.push(person)
	end
end

-- Only in the lobby, so nobody fights the plain enemies and takes the pay of the cursed ones.
local function curse(person: Person, n: number)
	if Rules.open(person.profile, "red") and Runs.inLobby(person) and n <= Rules.curses then
		person.profile.chapters.curse = n
		wear(person)
		People.changed(person)
	end
end

local function note(person: Person, i: number)
	local s = states[person]
	if s then
		take(person, s, i)
	end
end

local function on(name: string, fn: (Person, any) -> ())
	Link.on(name, function(player, value)
		local person = People.get(player)
		if person then
			fn(person, value)
		end
	end)
end

local function view(person: Person, out: { [string]: any })
	local mine, s = person.profile.chapters, states[person]
	local gauge = if s and Rules.open(person.profile, "colossus") and hasBeast(person.profile) then s.shown else nil
	out.chapters = {
		twin = mine.twin, curse = mine.curse, notes = table.clone(mine.notes), offer = if s then s.offer else nil, til = if s and s.offer then s.til else nil,
		gauge = gauge, giant = person.player:GetAttribute("Giant"),
	}
end

function Chapters.start()
	on("Twin", chooseTwin)
	on("Curse", curse)
	on("Note", note)
	on("Grow", grow)
	View.extra(view)
	People.onChange(wear)
	Runs.onStep(step)
	Runs.onOver(over)
	Runs.onWin(function(person: Person, _area: any, info: any)
		offer(person, info)
	end)
	Runs.onHit(function(person: Person, _run: any, _foe: any, amount: number)
		fill(person, amount)
	end)
	Runs.harder(function(person: Person): number
		return Rules.curseTimes(person.profile)
	end)
	Players.PlayerRemoving:Connect(function(player)
		for person in states do
			if person.player == player then
				states[person] = nil
			end
		end
	end)
end

return Chapters
