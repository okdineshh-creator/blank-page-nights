--!strict
-- The Lost Chapters on the server: the second grimoire, the notes after a boss, the giant beast, Red Ink, the open page
-- and the pen.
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
local World = require(script.Parent.World)

type Person = any
type Run = any
type State = { -- what lasts for one run
	twinAt: number, twins: number, -- os.clock of the next strike, and how many there were
	gauge: number, shown: number, full: number?, -- 0 to 1, what the phone knows, and os.clock when it was full
	giant: { til: number, blow: number }?, -- os.clock when it ends and when the next blow falls
	offer: { string }?, til: number, -- server time
	pageAt: number, penAt: number, -- os.clock when they are ready again
	page: { x: number, z: number, from: number, til: number }?, -- the one that lies there now, os.clock
}

local Chapters = {}

local WAIT = 1.5 -- with a beast that fights by itself, it grows this long after the gauge is full. The page waits as long
local REACH = 70 -- studs from the player at which the page and the pen still find enemies
local CROWD = 3 -- by itself the page waits for so many enemies in one place, or for a boss
local AHEAD = 45 -- and where they go when a player asks while the enemies are still far away
local MEET = 6 -- studs the page lies nearer to the player than the crowd, because the crowd is on its way
local STEP = 1 / 20 -- seconds between two steps of a run
local states: { [Person]: State } = {}

local function stateOf(person: Person): State
	local now = os.clock()
	local s: State = states[person] or { twinAt = 0, twins = 0, gauge = 0, shown = 0, til = 0, pageAt = now, penAt = now }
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
		local run = person.run :: Runs.Run?
		if run and run.race then
			take(person, s, 2) -- nobody stops a race to read three cards
		else
			View.push(person)
		end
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

-- ───────────── Open Page ─────────────

-- The enemies within reach of the player, seen from the middle of the arena: { x, z, how wide, how important }. With
-- asked = true and all of them still far away it is a place on their way to the player.
local function around(person: Person, run: Run, asked: boolean?): ({ { number } }, number, number)
	local fight = run.fight
	local x, z = World.where(person.player)
	if not x or run.phase ~= "fight" then
		return {}, 0, 0
	end
	local out, nearest, first = {}, math.huge, nil
	for _, foe in fight.foes do
		local gap = math.sqrt((foe.x - x) ^ 2 + (foe.z - z) ^ 2)
		if foe.kind ~= "barrier" and gap <= REACH then
			table.insert(out, { foe.x - fight.x, foe.z - fight.z, foe.body, if foe.boss then CROWD else 1 })
		elseif foe.kind ~= "barrier" and gap < nearest then
			nearest, first = gap, foe
		end
	end
	x, z = x - fight.x, z - fight.z
	if asked and first and #out == 0 then
		local k = AHEAD / nearest
		out[1] = { x + (first.x - fight.x - x) * k, z + (first.z - fight.z - z) * k, first.body, 1 }
	end
	return out, x, z
end

-- The middle of the thickest crowd that fits on the page, and how much it weighs.
local function crowd(foes: { { number } }, radius: number): (number, number, number)
	local most, x, z = 0, 0, 0
	for _, foe in foes do
		local n, sumX, sumZ = 0, 0, 0
		for _, other in foes do
			if (foe[1] - other[1]) ^ 2 + (foe[2] - other[2]) ^ 2 <= radius * radius then
				n, sumX, sumZ = n + other[4], sumX + other[1] * other[4], sumZ + other[2] * other[4]
			end
		end
		if n > most then
			most, x, z = n, sumX / n, sumZ / n
		end
	end
	return x, z, most
end

local function lay(person: Person, asked: boolean?)
	local s, run, P = states[person], person.run, Rules.page
	local now = os.clock()
	if not s or not run or now < s.pageAt or not Rules.open(person.profile, "slow") then
		return
	end
	local foes, meX, meZ = around(person, run, asked)
	local x, z, count = crowd(foes, P.radius * 0.8)
	if count >= (if asked then 1 else CROWD) then
		local gap = math.sqrt((meX - x) ^ 2 + (meZ - z) ^ 2)
		local k = if gap > 0 then math.min(MEET / gap, 0.5) else 0
		x, z = x + (meX - x) * k, z + (meZ - z) * k
		s.pageAt = now + P.wait
		s.page = { x = run.fight.x + x, z = run.fight.z + z, from = now + P.open, til = now + P.open + P.lie }
		person.player:SetAttribute("Page", string.format("%.3f|%.1f|%.1f", Workspace:GetServerTimeNow(), run.fight.x + x, run.fight.z + z))
		View.push(person)
	end
end

-- Everything on the page walks slowly and waits longer between two attacks. Then the book shuts.
local function pages(person: Person, run: Run, s: State, now: number, dt: number)
	local page, P = s.page, Rules.page
	if page and now >= page.til then
		s.page = nil
		Runs.strike(person, { share = P.share, x = page.x, z = page.z, radius = P.radius, after = P.shut, from = "page", book = true })
	elseif page and now >= page.from then
		for _, foe in run.fight.foes do
			if (foe.x - page.x) ^ 2 + (foe.z - page.z) ^ 2 <= P.radius * P.radius then
				local slow = if foe.boss then P.boss else P.slow
				foe.slow, foe.slowUntil = slow, run.fight.now + 0.2
				foe.nextAt += dt * (1 - slow)
			end
		end
	elseif not page and now > s.pageAt + WAIT and person.profile.settings.bookAuto ~= "off" then
		lay(person)
	end
end

-- ───────────── The Pen ─────────────

-- text = the line somebody drew, "" = the pen finds its own way.
local function write(person: Person, text: string, asked: boolean?)
	local s, run, P = states[person], person.run, Rules.pen
	local now = os.clock()
	if not s or not run or run.phase ~= "fight" or now < s.penAt or not Rules.open(person.profile, "pen") then
		return
	end
	local fight = run.fight
	local line = Rules.unpack(text)
	if line then
		for _, spot in line do
			if spot[1] ^ 2 + spot[2] ^ 2 > (fight.radius + 15) ^ 2 then
				return
			end
		end
		line = Rules.even(line)
	elseif text == "" then
		local foes, x, z = around(person, run, asked)
		line = if #foes > 0 then Rules.scribble(x, z, foes) else nil
	end
	if not line or #line < 2 then
		return
	end
	s.penAt = now + P.wait
	local script = Rules.script(line)
	for _, blow in script.blows do
		Runs.strike(person, { share = P.share, x = fight.x + blow.x, z = fight.z + blow.z, radius = P.radius, after = blow.at, from = "pen", book = true })
	end
	local seal = script.seal
	if seal then
		Runs.strike(person, { share = P.seal, x = fight.x + seal.x, z = fight.z + seal.z, radius = seal.radius, after = seal.at, from = "pen", book = true })
	end
	person.player:SetAttribute("Pen", string.format("%.3f|%.1f|%.1f|%s", Workspace:GetServerTimeNow(), fight.x, fight.z, Rules.pack(line)))
	View.push(person)
end

local function pens(person: Person, s: State, now: number)
	local wait = if person.auto then WAIT else Rules.pen.own
	if now > s.penAt + wait and person.profile.settings.bookAuto ~= "off" and Rules.open(person.profile, "pen") then
		write(person, "")
	end
end

-- ───────────── the run ─────────────

local function step(person: Person, run: Run)
	local s, now = stateOf(person), os.clock()
	twin(person, s, now)
	giant(person, s, now)
	if run.phase == "fight" then
		pages(person, run, s, now, STEP)
		pens(person, s, now)
	else
		s.page = nil
	end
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
	person.player:SetAttribute("Page", nil)
	person.player:SetAttribute("Pen", nil)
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
	local function ready(at: number): number -- server time, rounded so that it stays the same from one look to the next
		return math.floor((at - os.clock() + Workspace:GetServerTimeNow()) * 5 + 0.5) / 5
	end
	out.chapters = {
		twin = mine.twin, curse = mine.curse, notes = table.clone(mine.notes), offer = if s then s.offer else nil, til = if s and s.offer then s.til else nil,
		gauge = gauge, giant = person.player:GetAttribute("Giant"),
		page = if s and Rules.open(person.profile, "slow") then ready(s.pageAt) else nil,
		pen = if s and Rules.open(person.profile, "pen") then ready(s.penAt) else nil,
	}
end

function Chapters.start()
	on("Twin", chooseTwin)
	on("Curse", curse)
	on("Note", note)
	on("Grow", grow)
	on("Page", function(person: Person)
		lay(person, true)
	end)
	on("Pen", function(person: Person, text: string)
		write(person, text, true)
	end)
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
