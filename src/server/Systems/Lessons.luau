--!strict
-- The very first fight of the game, right after the choice of a grimoire. It is always won. Three times the world slows down
-- until the player has pressed one button: attack, dash, ultimate. If nobody presses, the game does it after a while.
-- While the world is slow, the fight has a clock of its own that falls behind real time. Phones follow it, see their Tempo.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Config = require(Shared.Config)
local Shapes = require(Shared.Rules.Shapes)
local Fight = require(script.Parent.Fight)

export type Lessons = {
	fight: Fight.Fight, id: number, say: (string, { [any]: any }?) -> (),
	stage: string, since: number, -- meet clash finish breath crowd storm, and since when, on the fight's clock
	step: string?, till: number, -- what is being shown: attack dash ultimate, and when the game does it by itself
	dashed: boolean, hit: number, -- has the dash been shown, and when does the blow land that it is for
	at: number, lag: number, rate: number, -- since `at` the fight runs at this rate, and it was `lag` seconds behind real time then
	book: boolean, -- does the grimoire fight by itself, once the first spell is cast
	ends: number, -- it never lasts longer than this
}

local O, C = Config.Opening, Config.Cast
local SLOT = { attack = "basic", dash = "dodge", ultimate = "ultimate" }
local LATE = 1.5 -- seconds more than the phone has, before the server presses for it

local Lessons = {}

-- ───────────────────────── the slow clock ─────────────────────────

-- Seconds the fight lies behind real time.
function Lessons.lag(l: Lessons, now: number): number
	return l.lag + (1 - l.rate) * math.max(0, now - l.at)
end

local function pace(l: Lessons, now: number, rate: number)
	l.lag, l.at, l.rate = Lessons.lag(l, now), now, rate
	l.say("tempo", { at = l.at, lag = l.lag, rate = rate })
end

-- ───────────────────────── showing one thing ─────────────────────────

local function teach(l: Lessons, step: string, now: number)
	l.step, l.till = step, now + O.patience
	if step == "ultimate" then
		local f = l.fight.fighters[l.id]
		f.ready.ultimate, f.busyUntil = 0, math.min(f.busyUntil, l.fight.now)
		l.say("cool", { slot = "ultimate", left = 0, length = C.dodge })
	elseif step == "dash" then
		l.fight.fighters[l.id].ready.dodge = 0
	end
	pace(l, now, O.slow)
	l.say("lesson", { step = step, slot = (SLOT :: any)[step], seconds = O.patience })
end

local function go(l: Lessons, stage: string)
	l.stage, l.since = stage, l.fight.now
end

-- Enemies cannot fall below this share of their health while they are still needed.
local function spare(l: Lessons, share: number)
	for _, foe in l.fight.foes do
		foe.keeps = foe.max * share
	end
end

local function learned(l: Lessons, now: number)
	l.step = nil
	pace(l, now, 1)
	l.say("lesson", {})
end

-- The next blow that will land where the player stands.
local function coming(l: Lessons): number?
	local fight, best = l.fight, nil :: number?
	local f = fight.fighters[l.id]
	for _, a in fight.actives do
		for _, piece in if a.foe then a.pieces else {} do
			if piece.at > fight.now and piece.at < (best or math.huge) and Shapes.touches(piece, piece.at, f.x, f.z, O.close) then
				best = piece.at
			end
		end
	end
	return best
end

-- ───────────────────────── buttons ─────────────────────────

function Lessons.cast(l: Lessons, slot: string, target: number?, now: number)
	local fight, step = l.fight, l.step
	if (step and slot ~= SLOT.ultimate and step ~= "attack") or (step == "attack" and slot == SLOT.ultimate) or (step == "dash") then
		return -- something else is being shown
	elseif not step and l.stage == "meet" then
		return -- they are still on their way
	end
	if step then
		learned(l, now)
		spare(l, if step == "attack" then O.spare else 0)
		go(l, if step == "attack" then "clash" else "storm")
	end
	fight:cast(l.id, slot, target)
	if step == "attack" then
		local f = fight.fighters[l.id]
		f.bookAuto, f.bookFree = l.book, fight.now + O.alone
		for _, foe in fight.foes do
			foe.nextAt = fight.now + O.first.rest
		end
	end
end

function Lessons.dodge(l: Lessons, now: number)
	local fight, step = l.fight, l.step
	if step and step ~= "dash" then
		return
	end
	if not step then
		fight:dodge(l.id)
		return
	end
	learned(l, now)
	l.dashed = true
	if l.stage == "clash" then
		spare(l, 0)
		go(l, "finish")
	end
	if fight:dodge(l.id) then
		-- it is always a perfect one, wherever the dash has led
		local f = fight.fighters[l.id]
		f.safeUntil, f.dodgedAt, f.edgeUntil = math.max(f.safeUntil, l.hit + C.mercy), -math.huge, fight.now + C.perfectTime
		l.say("miss", { attack = "", perfect = true })
	end
end

-- ───────────────────────── how it goes ─────────────────────────

local function wave(l: Lessons, side: typeof(O.first))
	local f = l.fight.fighters[l.id]
	l.fight.attackers = side.attackers
	l.fight:begin({ kind = "wave", level = 1, index = 1, knights = side.knights, far = side.far }, O.power, f.stats.book * side.health)
	spare(l, O.spare)
end

function Lessons.new(fight: Fight.Fight, id: number, say: (string, { [any]: any }?) -> (), now: number): Lessons
	local f = fight.fighters[id]
	local l: Lessons = {
		fight = fight, id = id, say = say, stage = "meet", since = fight.now, step = nil, till = 0, dashed = false, hit = 0,
		at = now, lag = 0, rate = 1, book = f.bookAuto, ends = now + O.most,
	}
	f.bookAuto, f.least = false, O.least
	f.ready.ultimate = fight.now + O.charge
	say("cool", { slot = "ultimate", left = O.charge, length = O.charge })
	wave(l, O.first)
	for _, foe in fight.foes do
		foe.nextAt = math.huge -- nobody strikes before the first spell
	end
	return l
end

-- Every step. True once everybody has fallen.
function Lessons.step(l: Lessons, now: number): boolean
	local fight, stage, step = l.fight, l.stage, l.step
	local f, since = fight.fighters[l.id], fight.now - l.since
	if step then
		if now >= l.till + LATE then
			if step == "dash" then
				Lessons.dodge(l, now)
			else
				Lessons.cast(l, (SLOT :: any)[step], nil, now)
			end
		elseif step == "dash" and l.rate > 0 and l.hit - fight.now < O.still then
			pace(l, now, 0) -- the blow hangs in the air until the player has dashed
		end
		return false
	end
	local hit = if l.dashed or not f.here or (stage ~= "clash" and stage ~= "crowd") then nil else coming(l)
	if hit and hit - fight.now < O.notice then
		l.hit = hit
		teach(l, "dash", now)
	elseif stage == "meet" and f.here and since > O.meet then
		teach(l, "attack", now)
	elseif stage == "clash" and since > O.first.most then
		spare(l, 0) -- the player keeps away from them, so the dash has to wait for the next ones
		go(l, "finish")
	elseif stage == "finish" and fight:left() == 0 then
		go(l, "breath")
	elseif stage == "breath" and since > O.breath then
		go(l, "crowd")
		wave(l, O.crowd)
	elseif stage == "crowd" and f.here and since > O.crowd.rest then
		teach(l, "ultimate", now)
	elseif stage == "storm" and fight:left() > 0 and since > O.storm then
		fight:strike(l.id, { share = 1000, radius = 300 }) -- whoever stood too far away
		go(l, "storm")
	end
	return (stage == "storm" and fight:left() == 0) or now > l.ends
end

return Lessons
