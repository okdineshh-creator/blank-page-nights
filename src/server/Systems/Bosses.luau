--!strict
-- How a boss fights: not one attack after a long wait, but rows of them, which it knows by heart. The rows of every phase stand
-- with the boss in Content/Areas, for example "bounce*3", "drop toll!" and "sticks+rings". A space: one after the other.
-- *3: three times, aimed anew each time. +: the next one begins while the marks of this one still fall. !: afterwards it is
-- out of breath, and for a moment every hit counts more. Fight.luau moves it and lands the blows, the numbers are in Config.Boss.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Config = require(Shared.Config)
local Content = require(Shared.Content)
local Types = require(Shared.Types)

type Attack = Types.Attack
export type Move = { attack: Attack, again: boolean, over: boolean } -- again: the same attack once more. over: the next one does not wait
type Row = { moves: { Move }, tired: boolean }
export type Bout = {
	rows: { { Row } }, -- for each phase
	row: Row?, step: number, last: Row?, phase: number,
	since: number, -- how long it has been running after somebody who is out of reach
	openAt: number, openTill: number, told: boolean, -- when it is out of breath, and whether phones know
	aimed: number, -- marks so far
}

local B = Config.Boss
local Bosses = {}

-- One row of a boss, from its words to its moves.
local function read(boss: Types.Boss, text: string): Row
	local moves: { Move } = {}
	for name, times, join in string.gmatch(text .. " ", "(%a+)%*?(%d*)!?([ +])") do
		local attack = Content.attack[`{boss.id}.{name}`]
		assert(attack, `{boss.id} has no attack {name}`)
		for i = 1, tonumber(times) or 1 do
			table.insert(moves, { attack = attack, again = i > 1, over = join == "+" })
		end
	end
	return { moves = moves, tired = string.sub(text, -1) == "!" }
end

local known: { [string]: { { Row } } } = {}
local function rowsOf(boss: Types.Boss): { { Row } }
	local rows = known[boss.id]
	if not rows then
		rows = {}
		for phase, list in boss.rows do
			rows[phase] = {}
			for i, text in list do
				rows[phase][i] = read(boss, text)
			end
		end
		known[boss.id] = rows
	end
	return rows
end

function Bosses.new(id: string): Bout?
	local boss = Content.boss[id]
	return if boss and boss.rows then { rows = rowsOf(boss), row = nil, step = 0, last = nil, phase = 0, since = 0, openAt = 0, openTill = 0, told = true, aimed = 0 } else nil
end

-- A number of Config.Boss for this phase. The last phase of every boss takes the last one, however many it has.
local function by(list: { number }, bout: Bout, phase: number): number
	return list[if phase >= #bout.rows then #list else math.min(phase, #list - 1)]
end

-- The first row of a phase shows what is new in it. After that any row but the one it has just done.
local function pick(bout: Bout, phase: number, rng: () -> number): Row
	local list = bout.rows[math.min(phase, #bout.rows)]
	if bout.phase ~= phase then
		bout.phase = phase
		return list[1]
	end
	local row = list[1 + math.floor(rng() * #list) % #list]
	if row == bout.last and #list > 1 then
		row = list[(table.find(list, row) :: number) % #list + 1]
	end
	return row
end

-- What it does now. reaches(attack) = could it hit the player from here? nil = it has to come closer first, and if the player
-- keeps running, it goes on to something that reaches further.
function Bosses.next(bout: Bout, phase: number, now: number, rng: () -> number, reaches: (Attack) -> boolean): Move?
	local row = bout.row
	if not row or bout.phase ~= phase then
		row = pick(bout, phase, rng)
		bout.row, bout.step, bout.since = row, 1, now
	end
	local moves = (row :: Row).moves
	for step = bout.step, #moves do
		if reaches(moves[step].attack) then
			bout.step = step
			return moves[step]
		elseif now - bout.since < B.chase then
			return nil
		end
	end
	bout.last, bout.row = row, nil
	return nil
end

-- Seconds between the mark on the ground and the blow. Later phases are faster, and so is the same attack once more.
function Bosses.warn(bout: Bout, phase: number, move: Move): number
	local warn = (move.attack.warn or 1) * by(B.tempo, bout, phase) * (if move.again then B.again else 1)
	return math.max(B.least, warn)
end

-- Is the next mark for where a running player will be, and not for where they are now? Every second one is, and later two of
-- three, so neither standing nor running in circles is safe.
function Bosses.leads(bout: Bout, phase: number): boolean
	bout.aimed += 1
	return if phase > 1 then bout.aimed % 3 ~= 0 else bout.aimed % 2 == 0
end

-- An attack is on its way: it lands at hitAt and is over at ends. When does the boss move again, and when does it strike again?
function Bosses.after(bout: Bout, phase: number, move: Move, hitAt: number, ends: number): (number, number)
	local row = bout.row :: Row
	if bout.step < #row.moves then
		bout.step += 1
		local free = (if move.over then hitAt else ends) + by(B.between, bout, phase)
		bout.since = free
		return free, free
	end
	bout.last, bout.row = row, nil
	local free, rest = ends + B.settle, by(B.rest, bout, phase)
	if row.tired then
		bout.openAt, bout.openTill, bout.told = free, free + B.open, false
		return free, bout.openTill + rest / 2
	end
	return free, free + rest
end

function Bosses.open(bout: Bout, now: number): boolean
	return now >= bout.openAt and now < bout.openTill
end

-- Somebody casts an ultimate while it is out of breath: it stays so until the blow has landed, however long the scene is.
function Bosses.hold(bout: Bout, now: number, till: number)
	if Bosses.open(bout, now) then
		bout.openTill = math.max(bout.openTill, till)
	end
end

-- The change to the next phase throws it out of its row.
function Bosses.stop(bout: Bout)
	bout.row, bout.openAt, bout.openTill, bout.told = nil, 0, 0, true
end

return Bosses
