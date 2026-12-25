--!strict
-- The fighting in one run, as plain numbers: no parts and no remotes, so a test can play an hour in seconds.
-- Runs.luau feeds in places and rounds; everything that happens goes out through emit(event, fields, onlyFor).
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Config = require(Shared.Config)
local Content = require(Shared.Content)
local Depth = require(Shared.Kit.Depth)
local Feel = require(Shared.Kit.Feel)
local Net = require(Shared.Net)
local Combo = require(Shared.Rules.Combo)
local Levels = require(Shared.Rules.Levels)
local Rounds = require(Shared.Rules.Rounds)
local Shapes = require(Shared.Rules.Shapes)
local Types = require(Shared.Types)
local Bosses = require(script.Parent.Bosses)

type Attack = Types.Attack

-- What a player brings into a fight. Worked out by Stats.luau from the saved profile.
export type Stats = {
	book: number, -- damage of one second of book magic
	power: number, -- the power level: book plus beasts
	health: number,
	spells: Types.SpellSet,
	times: { [string]: number }, -- how much harder each button hits than its spell says. nil = not learned yet
	beast: string?, share: number, -- the beast at your side and its part of your power
	second: string?, secondShare: number,
	speed: number, -- how much shorter waits are, 0 to 0.4
	ultimate: number, -- how much sooner the ultimate is back
}

export type Fighter = {
	id: number, stats: Stats, x: number, z: number, face: number, here: boolean,
	hp: number, max: number, down: boolean,
	auto: boolean, -- auto-farm: also uses the ultimate
	bookAuto: boolean, beastAuto: boolean, -- they fight by themselves
	bookFree: number, beastFree: number, -- until then the player is in charge of that side
	held: number, -- until then the beast is busy with something else, see Fight.holdBeast
	ready: { [string]: number }, busyUntil: number, safeUntil: number, stunUntil: number, graceUntil: number,
	hurtAt: number, healAt: number, tellAt: number, beastAt: number, secondAt: number, turns: { number }, -- turns: how far each beast is in its own list of attacks
	step: number, stepAt: number, -- the combo of basic spells
	dodgedAt: number, edgeUntil: number, -- after a perfect dodge the next attack is stronger until then
	sceneHits: number, sceneUntil: number, -- the first blow of an ultimate that has the camera, and when the player has it back
	wish: { slot: string, till: number }?, -- a button pressed on the way to the next round of a race
	trail: { { number } },
	least: number, -- no hit brings them below this share of their health. Only in the very first fight more than 0
}

export type Foe = {
	id: number, kind: string, content: string, x: number, z: number, face: number, hp: number, max: number, state: number,
	body: number, speed: number, reach: number, role: string, boss: boolean, captain: boolean, damage: number,
	attacks: { Attack }, ready: { [string]: number }, nextAt: number, last: string,
	phase: number, phases: { number }, busyUntil: number, strikeAt: number, stunUntil: number, slowUntil: number, slow: number,
	dash: { Shapes.Piece }?, helper: boolean, chain: number, liftAt: number,
	side: number, sideAt: number, backTill: number, rushAt: number, rushTill: number, -- how it moves between two attacks
	size: number?, worth: number, -- so many times as big as usual, for the phone, and as strong: few of them leave as much loot as many
	keeps: number, -- no hit brings it below this for now, see Lessons
	post: { number }, dreadAt: number, dreadTill: number, strollAt: number, strollTo: { number }?, look: number, -- what it does while nobody is there
	bout: Bosses.Bout?, -- a boss that fights in rows of attacks
	leap: { number }?, -- where it jumps: from x, z to x, z, landing at this moment
}

-- One attack of a player: who it is from, how hard it hits, and what it does to those it touches.
type Blow = {
	fighter: Fighter, attack: Attack, amount: number, source: string, target: Foe,
	heavy: boolean, -- the third basic spell of a row: splashes and throws
	ultimate: boolean, -- knocks a boss off balance
	whole: number?, -- what all blows of an ultimate do together
	hitAt: number, -- the moment of its first hit
}
type Active = {
	foe: Foe?, blow: Blow?, attack: Attack, pieces: { Shapes.Piece },
	done: { boolean }, struck: { { [number]: boolean } }, ends: number,
}
type Flight = { at: number, target: number, blow: Blow, x: number, z: number }
-- Ground that keeps burning after a big attack: a player's (blow) hurts enemies, an enemy's (foe) hurts players.
type Patch = {
	x: number, z: number, radius: number, gap: number, nextAt: number, ends: number,
	attack: Attack, blow: Blow?, foe: Foe?, told: boolean,
}
-- A hit from outside the spells: share of the player's power, on everybody within radius of a spot, or on one enemy.
-- Without x and z it goes where most enemies stand. after = seconds until it lands. More fields go to the phone as they are.
export type Strike = { share: number, x: number?, z: number?, radius: number?, after: number?, book: boolean?, from: string? }
type Struck = { at: number, x: number, z: number, radius: number, target: Foe?, blow: Blow }
-- Marks of a boss that follow the player, one after the other: what is still to come.
type Hunt = { foe: Foe, attack: Attack, n: number, at: number, warn: number }

export type Emit = (event: string, fields: { [any]: any }, onlyFor: number?) -> ()

local S = Net.State
local A, B, C, F, R = Config.Auto, Config.Boss, Config.Cast, Config.Fight, Config.Race
local max, min, sqrt = math.max, math.min, math.sqrt

local Fight = {}
Fight.__index = Fight

export type Fight = typeof(setmetatable({} :: {
	x: number, z: number, radius: number, now: number, rng: () -> number, emit: Emit,
	fighters: { [number]: Fighter }, foes: { [number]: Foe }, actives: { Active }, flights: { Flight },
	patches: { Patch }, strikes: { Struck }, hunts: { Hunt }, nextId: number, holdUntil: number, awaySince: number?, attackers: number, kind: string, foePower: number, asked: number,
	pourAt: number, pourFew: number, pourMost: number, small: any, smallHp: number, -- the small ones that pour in: when, how many, which, how strong
	whole: number, -- the health of everybody who has to fall in this round, when it began
	fast: boolean, -- somebody races through, see Rules/Race: blows are quicker, and what one has left over hits the next enemy
	fell: ((Foe, boolean) -> ())?, struck: ((Foe, number, string) -> ())?, -- for whoever pays: an enemy fell, an enemy was hit
}, Fight))

local function gap(ax: number, az: number, bx: number, bz: number): number
	local dx, dz = ax - bx, az - bz
	return sqrt(dx * dx + dz * dz)
end

-- attackers: how many knights may wind up at the same moment
function Fight.new(o: { x: number, z: number, radius: number, emit: Emit, rng: () -> number, now: number, attackers: number? }): Fight
	return setmetatable({
		x = o.x, z = o.z, radius = o.radius, now = o.now, rng = o.rng, emit = o.emit,
		fighters = {}, foes = {}, actives = {}, flights = {}, patches = {}, strikes = {}, hunts = {}, nextId = 0, holdUntil = 0, awaySince = nil :: number?,
		attackers = o.attackers or F.attackers, kind = "none", foePower = 0, asked = 1, whole = 1,
		fast = false,
		pourAt = math.huge, pourFew = 0, pourMost = 0, small = Content.swarm.blot, smallHp = 1,
		fell = nil :: ((Foe, boolean) -> ())?, struck = nil :: ((Foe, number, string) -> ())?,
	}, Fight)
end

-- The next round is fought in another circle.
function Fight.move(self: Fight, x: number, z: number)
	self.x, self.z = x, z
end

-- ───────────────────────── players ─────────────────────────

function Fight.join(self: Fight, id: number, stats: Stats): Fighter
	local f: Fighter = {
		id = id, stats = stats, x = self.x, z = self.z + self.radius, face = 0, here = false,
		hp = stats.health, max = stats.health, down = false, auto = false,
		bookAuto = true, beastAuto = true, bookFree = 0, beastFree = 0, held = 0,
		ready = {}, busyUntil = 0, safeUntil = 0, stunUntil = 0, graceUntil = 0,
		hurtAt = 0, healAt = 0, tellAt = 0, beastAt = 0, secondAt = 0, turns = { 0, 0 },
		step = 0, stepAt = 0, dodgedAt = 0, edgeUntil = 0, sceneHits = 0, sceneUntil = 0, trail = {}, least = 0,
	}
	self.fighters[id] = f
	return f
end

function Fight.quit(self: Fight, id: number)
	self.fighters[id] = nil
	for i = #self.actives, 1, -1 do
		local blow = self.actives[i].blow
		if blow and blow.fighter.id == id then
			table.remove(self.actives, i)
		end
	end
	for i = #self.patches, 1, -1 do
		local blow = self.patches[i].blow
		if blow and blow.fighter.id == id then
			table.remove(self.patches, i)
		end
	end
end

-- New numbers in the middle of a fight, for example after a level up. Health keeps its share, or fills up.
function Fight.stats(self: Fight, id: number, stats: Stats, fill: boolean?)
	local f = self.fighters[id]
	if not f then
		return
	end
	local share = if fill then 1 else f.hp / f.max
	f.stats, f.max = stats, stats.health
	if not f.down then
		f.hp = max(1, stats.health * share)
		self.emit("heal", { hp = f.hp, max = f.max }, id)
	end
end

-- The place the server sees the player at, every step.
function Fight.place(self: Fight, id: number, x: number, z: number, face: number)
	local f = self.fighters[id]
	if f then
		f.x, f.z, f.face = x, z, face
		f.here = gap(x, z, self.x, self.z) <= self.radius + F.edge
	end
end

local function placeAt(f: Fighter, at: number): (number, number)
	for i = #f.trail, 1, -1 do
		if f.trail[i][1] <= at then
			return f.trail[i][2], f.trail[i][3]
		end
	end
	return f.x, f.z
end

function Fight.up(self: Fight, id: number)
	local f = self.fighters[id]
	if f then
		f.down, f.hp, f.stunUntil = false, f.max, 0
		f.safeUntil = max(f.safeUntil, self.now + 1.5)
		self.emit("up", { hp = f.hp }, id)
	end
end

-- A won round gives a part of the health back.
function Fight.breath(self: Fight, id: number, share: number)
	local f = self.fighters[id]
	if f and not f.down and f.hp < f.max then
		f.hp = min(f.max, f.hp + f.max * share)
		self.emit("heal", { hp = f.hp, max = f.max }, id)
	end
end

function Fight.allDown(self: Fight): boolean
	for _, f in self.fighters do
		if not f.down then
			return false
		end
	end
	return next(self.fighters) ~= nil
end

-- ───────────────────────── casting ─────────────────────────

-- The attack behind a button, how hard it hits for 1 damage, and where it comes from.
function Fight.attackOf(f: Fighter, slot: string): (Attack?, number, string)
	local s = f.stats
	local beast = if s.beast then Content.beast[s.beast] else nil
	if slot == "special" then
		if beast then
			return beast.special, s.book * s.share * s.times.special, "beast"
		end
		return nil, 0, ""
	elseif slot == "ultimate" then
		if beast then
			return beast.ultimate, s.power * s.times.beastUltimate, "beast"
		end
		return s.spells.burst, s.book * s.times.burst, "book"
	elseif (slot == "basic" or slot == "skill1" or slot == "skill2") and s.times[slot] then
		return (s.spells :: any)[slot], s.book * s.times[slot], "book"
	end
	return nil, 0, ""
end

function Fight.wait(f: Fighter, slot: string, attack: Attack): number
	local s = f.stats
	return attack.cooldown * (1 - (if slot == "ultimate" then s.ultimate else s.speed))
end

local function touchable(foe: Foe, x: number, z: number): number
	return max(0, gap(foe.x, foe.z, x, z) - foe.body)
end

-- The tapped enemy if it is close enough, else bosses first, else the nearest.
function Fight.target(self: Fight, f: Fighter, wanted: number?): Foe?
	local pick = wanted and self.foes[wanted]
	if pick and touchable(pick, f.x, f.z) <= C.reach then
		return pick
	end
	local best: Foe?, bestScore = nil, math.huge
	for _, foe in self.foes do
		local d = touchable(foe, f.x, f.z)
		if d <= C.reach then
			local score = d - (if foe.boss then 1000 else 0) + (if foe.role == "swarm" then 500 else 0)
			if score < bestScore then
				best, bestScore = foe, score
			end
		end
	end
	return best
end

local function nearest(self: Fight, x: number, z: number, reach: number, skip: { [number]: boolean }?): Foe?
	local best: Foe?, bestD = nil, reach
	for id, foe in self.foes do
		if not (skip and skip[id]) then
			local d = touchable(foe, x, z)
			if d <= bestD then
				best, bestD = foe, d
			end
		end
	end
	return best
end

local function send(self: Fight, blow: Blow, target: Foe, at: number)
	table.insert(self.flights, { at = at, target = target.id, blow = blow, x = target.x, z = target.z })
end

-- The same number of empty lists as there are pieces, to remember who each piece has hit.
local function nobody(count: number): { { [number]: boolean } }
	local out: { { [number]: boolean } } = {}
	for i = 1, count do
		out[i] = {}
	end
	return out
end

-- One wave of a player's attack over the ground.
local function press(self: Fight, blow: Blow, aim: Shapes.Aim)
	local pieces = Shapes.pieces(blow.attack, aim)
	table.insert(self.actives, {
		foe = nil, blow = blow, attack = blow.attack, pieces = pieces, done = {}, struck = nobody(#pieces), ends = aim.hitAt + Shapes.length(blow.attack),
	})
end

-- An ultimate comes in layers: Kit.Depth says when each blow lands and how long the ground burns after the last.
local function layers(self: Fight, blow: Blow, aim: Shapes.Aim, depth: Depth.Depth)
	for _, layer in depth.blows do
		local part, there = table.clone(blow), table.clone(aim)
		part.amount, part.hitAt = blow.amount * layer.share, aim.hitAt + layer.at
		there.hitAt = part.hitAt
		press(self, part, there)
	end
	if depth.burn > 0 then
		local ash = table.clone(blow)
		ash.amount, ash.ultimate = blow.amount * depth.burn * C.burnGap, false
		table.insert(self.patches, {
			x = aim.tx, z = aim.tz, radius = depth.radius, gap = C.burnGap, nextAt = aim.hitAt + depth.blows[#depth.blows].at,
			ends = aim.hitAt + depth.after, attack = blow.attack, blow = ash, foe = nil, told = false,
		})
	end
end

local function launch(self: Fight, blow: Blow, lead: number, step: number?, depth: Depth.Depth?)
	local now, f, attack, target = self.now, blow.fighter, blow.attack, blow.target
	local x, z = f.x, f.z
	local tx, tz = target.x, target.z
	local face = Shapes.faceTo(x, z, tx, tz)
	if self.fast and not depth then
		lead = min(lead, R.flight)
		blow.hitAt = now + lead
	end
	local hitAt = now + lead
	local spots: { { number } }? = nil
	if attack.shape == "bolt" then
		-- a spell flies, a beast's attack always takes the same time so its move can be read
		local function flight(toX: number, toZ: number): number
			local time = if blow.source == "book" then C.lead + gap(x, z, toX, toZ) / (attack.speed or 80) else lead
			return if self.fast then min(time, R.flight) else time
		end
		hitAt = now + flight(tx, tz)
		blow.hitAt = hitAt
		send(self, blow, target, hitAt)
		local count = attack.count or 1
		if count > 1 then
			-- a flock spreads over everyone in reach and comes back to the first target
			local order, skip = { target }, { [target.id] = true }
			while #order < count and not attack.same do
				local other = nearest(self, tx, tz, 40, skip)
				if not other then
					break
				end
				skip[other.id] = true
				table.insert(order, other)
			end
			spots = { { tx, tz } }
			for i = 2, count do
				local to = order[(i - 1) % #order + 1]
				spots[i] = { to.x, to.z }
				send(self, blow, to, now + flight(to.x, to.z) + (i - 1) * (attack.gap or 0.08))
			end
		end
	elseif attack.shape == "chain" then
		local at: Foe?, skip = target, {}
		local line = {}
		for i = 1, attack.count or 3 do
			if not at then
				break
			end
			skip[at.id] = true
			line[i] = { at.x, at.z }
			send(self, blow, at, hitAt + (i - 1) * 0.07)
			at = nearest(self, at.x, at.z, attack.range or 16, skip)
		end
		spots = line
	else
		spots = Shapes.spots(attack, tx, tz, self.x, self.z, self.radius, self.rng)
		local aim: Shapes.Aim = { x = x, z = z, face = face, tx = tx, tz = tz, hitAt = hitAt, spots = spots, arena = self.radius }
		if depth then
			layers(self, blow, aim, depth)
		else
			press(self, blow, aim)
		end
	end
	self.emit("cast", {
		by = f.id, attack = attack.id, x = x, z = z, face = face, tx = tx, tz = tz, target = target.id, hitAt = hitAt,
		spots = spots, short = (depth == Depth.Short) or nil, step = step, source = blow.source,
	})
end

-- The boost of a perfect dodge, used up by the attack it goes into.
local function edge(f: Fighter, now: number): number
	if now < f.edgeUntil then
		f.edgeUntil = 0
		return C.perfectBoost
	end
	return 1
end

-- The health of everybody who still stands.
local function alive(self: Fight): number
	local sum = 0
	for _, foe in self.foes do
		sum += foe.hp
	end
	return sum
end

-- What this player has already sent off no longer lands.
local function recall(self: Fight, f: Fighter)
	for _, list in { self.actives, self.flights, self.patches } :: { { any } } do
		for i = #list, 1, -1 do
			local blow = list[i].blow
			if blow and blow.fighter == f then
				table.remove(list, i)
			end
		end
	end
end

-- A long move of a beast (busy and grip in Types.Attack): its basics wait until it is through, and nobody walks out of it.
-- Whoever is already swinging finishes the swing first.
local function seize(self: Fight, f: Fighter, attack: Attack, target: Foe)
	local now = self.now
	if attack.busy then
		f.beastAt = max(f.beastAt, now + attack.busy)
	end
	if attack.grip then
		for _, foe in self.foes do
			if gap(foe.x, foe.z, target.x, target.z) - foe.body <= (attack.radius or 0) then
				foe.stunUntil = max(foe.stunUntil, now + attack.grip * (if foe.boss then F.bossStun else 1))
			end
		end
	end
end

-- One press of a button. Returns true if something was cast. alone = nobody pressed, book or beast did it by themselves
function Fight.cast(self: Fight, id: number, slot: string, wanted: number?, alone: boolean?): boolean
	local f = self.fighters[id]
	local now = self.now
	if f and not alone then
		if slot == "special" then
			f.beastFree = now + A.yours
		else
			f.bookFree = now + A.yours
		end
	end
	if f and self.fast and not alone and slot ~= "basic" and (not f.here or not next(self.foes)) then
		f.wish = { slot = slot, till = now + R.wish }
	end
	if not f or f.down or not f.here or now < f.stunUntil or (slot ~= "basic" and now < f.busyUntil) then
		return false
	end
	local attack, power, source = Fight.attackOf(f, slot)
	if not attack then
		return false
	end
	local step = if slot == "basic" then Combo.step(f.step, now - f.stepAt) else nil
	local wait = if step then Combo.wait(step, f.stats.speed) else Fight.wait(f, slot, attack)
	local ready = f.ready[slot] or 0
	if now < ready - max(wait * C.early, C.earlyLeast) then
		return false
	end
	local target = self:target(f, wanted)
	if not target then
		return false
	end
	f.ready[slot] = max(now, ready) + wait
	local depth: Depth.Depth? = nil
	local lead = attack.warn or C.windup
	if slot == "ultimate" then
		-- auto-farm keeps the long scene for captains, a race for rounds that outlive its first blow
		local short = (f.auto and not target.captain) or (self.fast and alive(self) < f.stats.power * R.outlive)
		local beast = if source == "beast" and f.stats.beast then Content.beast[f.stats.beast] else nil
		if beast and (beast :: any).depth then
			-- a scene of its own length: whoever presses the button sees all of it, everywhere, and everybody stands until its blow
			short = alone == true
			if not short then
				recall(self, f)
			end
		end
		local deep = Depth.of(attack.id, short)
		depth, lead = deep, deep.hit
		if deep.camera then
			f.sceneHits, f.sceneUntil = now + deep.hit, now + deep.hold
		end
		self.holdUntil = max(self.holdUntil, now + deep.hold)
		for _, foe in self.foes do
			if foe.bout then
				Bosses.hold(foe.bout, now, self.holdUntil)
			end
		end
		f.safeUntil = max(f.safeUntil, now + deep.safe)
		f.busyUntil = now + lead
	elseif step then
		f.step, f.stepAt = step, now
	else
		f.busyUntil = now + C.between
	end
	if slot == "special" then
		seize(self, f, attack, target)
	end
	local amount = attack.damage * power * edge(f, now) * (if step then C.combo[step] else 1)
	launch(self, {
		fighter = f, attack = attack, source = source, target = target, heavy = step == 3, ultimate = slot == "ultimate", hitAt = now + lead,
		amount = amount, whole = if slot == "ultimate" then amount else nil,
	}, lead, step, depth)
	if slot ~= "basic" then
		self.emit("cool", { slot = slot, left = f.ready[slot] - now, length = wait }, id)
	end
	return true
end

-- The beast has something else to do, like changing its form. The book goes on.
function Fight.holdBeast(self: Fight, id: number, seconds: number)
	local f = self.fighters[id]
	if f then
		local till = self.now + seconds
		f.held = max(f.held, till)
		f.beastAt = max(f.beastAt, till)
		f.ready.special = max(f.ready.special or 0, till)
		if f.stats.beast then
			f.ready.ultimate = max(f.ready.ultimate or 0, till)
		end
	end
end

-- Book and beast may strike again at once, and so may everybody else's.
local function fresh(self: Fight)
	for _, f in self.fighters do
		f.ready.basic, f.step, f.stepAt, f.busyUntil = 0, 0, 0, min(f.busyUntil, self.now)
		f.beastAt, f.secondAt = min(f.beastAt, max(self.now, f.held)), min(f.secondAt, max(self.now, f.held))
	end
end

-- Book and beast wait for a moment.
function Fight.pause(self: Fight, id: number, seconds: number)
	local f = self.fighters[id]
	if f then
		f.busyUntil = max(f.busyUntil, self.now + seconds)
	end
end

function Fight.dodge(self: Fight, id: number): boolean
	local f = self.fighters[id]
	local now = self.now
	if not f or f.down or now < (f.ready.dodge or 0) - 0.2 then
		return false
	end
	f.ready.dodge, f.dodgedAt = now + C.dodge, now
	f.safeUntil = max(f.safeUntil, now + C.dodgeSafe + C.mercy)
	self.emit("cool", { slot = "dodge", left = C.dodge, length = C.dodge }, id)
	return true
end

-- ───────────────────────── enemies ─────────────────────────

local function spawnFoe(self: Fight, o: { [string]: any }): Foe
	self.nextId = self.nextId % 60000 + 1
	local now = self.now
	local foe: Foe = {
		id = self.nextId, kind = o.kind, content = o.content, x = o.x, z = o.z, face = Shapes.faceTo(o.x, o.z, self.x, self.z),
		hp = o.hp, max = o.hp, state = S.spawn, body = o.body or 1.5, speed = o.speed or 10, reach = o.reach or 8, role = o.role or "light",
		boss = o.boss == true, captain = o.captain == true, damage = o.damage or self.foePower * (o.strong or 1), size = o.size, worth = o.strong or 1, keeps = 0, attacks = o.attacks or {}, ready = {},
		nextAt = now + (o.wait or 1), last = "", phase = o.phase or 1, phases = o.phases or {},
		busyUntil = now + (o.enter or 0.5), strikeAt = 0, stunUntil = 0, slowUntil = 0, slow = 1, dash = nil, helper = o.helper == true,
		chain = 0, liftAt = 0, side = 1, sideAt = 0, backTill = 0, rushAt = 0, rushTill = 0, post = { o.x, o.z }, dreadAt = 0, dreadTill = 0, strollAt = 0, strollTo = nil, look = 0,
		bout = o.bout, leap = nil,
	}
	self.foes[foe.id] = foe
	return foe
end

local function card(foe: Foe)
	return { id = foe.id, kind = foe.kind, content = foe.content, x = foe.x, z = foe.z, face = foe.face, hp = foe.hp, max = foe.max, small = not foe.boss, size = foe.size }
end

-- An animal that runs with the knights has the two lighter attacks of the wild beast, and they hurt less.
local gentle: { [string]: { Attack } } = {}
local function lighter(beast: any): { Attack }
	local list = gentle[beast.id]
	if not list then
		list = {}
		for i = 1, min(2, #beast.wild.attacks) do
			local attack = table.clone(beast.wild.attacks[i])
			attack.damage *= F.animalDamage
			list[i] = attack
		end
		gentle[beast.id] = list
	end
	return list
end

type Post = { kind: string, id: string, weight: number, role: string, body: number, speed: number, reach: number, attacks: { Attack } }

-- Everybody who comes in a wave, in the order in which they step in.
local function lineUp(info: { knights: { [string]: number }?, beasts: { [string]: number }? }): ({ Post }, number)
	local line: { Post }, weight = {}, 0
	for id, count in info.knights or {} do
		local k = Content.knight[id]
		for _ = 1, count do
			table.insert(line, { kind = "knight", id = id, weight = k.health, role = k.role, body = if k.role == "heavy" then 2.6 else 1.6, speed = k.speed, reach = k.reach, attacks = { k.attack } })
		end
	end
	for id, count in info.beasts or {} do
		local b = Content.beast[id]
		for _ = 1, count do
			table.insert(line, { kind = "beast", id = id, weight = F.animalHealth, role = "animal", body = 2.2, speed = b.wild.speed, reach = b.wild.reach, attacks = lighter(b) })
		end
	end
	table.sort(line, function(a: Post, b: Post)
		return a.id < b.id
	end)
	for _, one in line do
		weight += one.weight
	end
	return line, weight
end

-- A place inside the circle, `far` studs from its middle.
local function around(self: Fight, turn: number, far: number): (number, number)
	return self.x + math.cos(turn) * far, self.z + math.sin(turn) * far
end

-- The side of the circle away from the players, as an angle.
local function farSide(self: Fight): number
	for _, f in self.fighters do
		local dx, dz = self.x - f.x, self.z - f.z
		if dx * dx + dz * dz > 16 then
			return math.atan2(dz, dx)
		end
	end
	return -math.pi / 2
end

local SMALL: { [string]: any } = {} -- the small creature of each place
for _, small in Content.swarm do
	SMALL[small.area] = small
end

-- Small ones out of the edge of the circle: a stream from the left or the right, where nothing hides them.
local function pour(self: Fight, count: number)
	local small, list = self.small, {}
	local way = if self.rng() < 0.5 then -1 else 1
	local side = farSide(self) + way * (0.8 + self.rng() * 0.6)
	for i = 1, count do
		local x, z = around(self, side + way * i * 0.09, self.radius * (0.92 - 0.1 * (i % 3)))
		table.insert(list, card(spawnFoe(self, {
			kind = "swarm", content = small.id, x = x, z = z, hp = self.smallHp, body = small.body, speed = small.speed * (0.85 + self.rng() * 0.3),
			reach = small.reach, role = "swarm", helper = true, attacks = { small.attack }, enter = 0.4 + i * 0.09,
		})))
	end
	self.emit("swarm", list)
end

local function smallOnes(self: Fight): number
	local n = 0
	for _, foe in self.foes do
		n += if foe.role == "swarm" then 1 else 0
	end
	return n
end

-- Puts the enemies of a round into the circle. health and recommended come from Runs, fast from Rules/Race.
function Fight.begin(self: Fight, info: { kind: string, level: number?, index: number?, knights: { [string]: number }?, beasts: { [string]: number }?, boss: string?, beast: string?, enraged: boolean?, far: number? }, recommended: number, health: number, fast: boolean?)
	self:clear()
	self.kind, self.fast = info.kind, fast == true
	if self.fast then
		fresh(self)
	end
	self.foePower, self.asked = recommended * Config.Power.healthPerPower * F.enemyDamage, max(1, recommended)
	local W, level = F.swarm, info.level or 1
	self.small = SMALL[Levels.get(level).area.id]
	self.smallHp = max(1, math.floor(health * self.small.health))
	self.pourFew, self.pourMost = W.few[min(level, #W.few)], W.most[min(level, #W.most)]
	self.pourAt = if info.kind == "wave" and (level > 1 or (info.index or 1) > 1) then self.now + W.wait else math.huge
	local list = {}
	local side = farSide(self)
	self.whole = max(1, health)
	if info.kind == "wave" and info.knights then
		local line, weight = lineUp(info)
		local strong, size = Rounds.few(#line)
		for i, one in line do
			-- a loose crowd: every one somewhere else, casters at the back
			local spread = (i - (#line + 1) / 2) * 0.42 + (self.rng() - 0.5) * 0.3
			local x, z = around(self, side + spread, info.far or self.radius * (if one.role == "caster" then 0.7 else 0.38) + self.rng() * 12)
			table.insert(list, card(spawnFoe(self, {
				kind = one.kind, content = one.id, x = x, z = z, hp = max(1, math.floor(health * one.weight / weight + 0.5)),
				body = one.body * size, speed = one.speed, reach = one.reach * size, role = one.role, attacks = one.attacks, strong = strong,
				size = if size > 1 then size else nil,
				wait = 0.9 + i * 0.35 + self.rng() * 0.8, enter = if fast then R.enter else 0.5 + i * 0.07,
			})))
		end
	elseif info.boss then
		local b = Content.boss[info.boss]
		local x, z = around(self, side, self.radius * 0.45)
		table.insert(list, card(spawnFoe(self, {
			kind = "boss", content = b.id, x = x, z = z, hp = math.floor(health + 0.5), body = if b.kind == "captain" then 4.2 else 3.4,
			speed = b.speed, reach = b.reach, role = "boss", boss = true, captain = b.kind == "captain", attacks = b.attacks,
			phases = b.phases, phase = if info.enraged then #b.phases + 1 else 1, wait = 2.2, enter = if fast then R.enter else 1.6,
			bout = Bosses.new(b.id), damage = if b.rows then recommended * Config.Power.healthPerPower else nil,
		})))
	elseif info.beast then
		local b = Content.beast[info.beast]
		local x, z = around(self, side, self.radius * 0.5)
		table.insert(list, card(spawnFoe(self, {
			kind = "beast", content = b.id, x = x, z = z, hp = math.floor(health + 0.5), body = 3.4, speed = b.wild.speed, reach = b.wild.reach,
			role = "boss", boss = true, captain = true, attacks = b.wild.attacks, wait = 2.2, enter = if fast then R.enter else 1.6,
		})))
	end
	self.emit("spawn", list)
end

function Fight.clear(self: Fight)
	table.clear(self.foes)
	table.clear(self.actives)
	table.clear(self.flights)
	table.clear(self.strikes)
	table.clear(self.hunts)
	self.holdUntil, self.pourAt = 0, math.huge
	self.awaySince = nil
	self.kind = "none"
end

function Fight.left(self: Fight): number
	local n = 0
	for _, foe in self.foes do
		if not foe.helper then
			n += 1
		end
	end
	return n
end

-- How much of this round's health is left, 1 to 0. Small ones and helpers don't count.
function Fight.share(self: Fight): number
	local sum = 0
	for _, foe in self.foes do
		sum += if foe.helper then 0 else foe.hp
	end
	return math.clamp(sum / self.whole, 0, 1)
end

-- What an enemy has already marked on the ground never lands.
local function calm(self: Fight, foe: Foe)
	for _, list in { self.actives, self.hunts } :: { { any } } do
		for i = #list, 1, -1 do
			if list[i].foe == foe then
				table.remove(list, i)
			end
		end
	end
end

local function drop(self: Fight, foe: Foe)
	self.foes[foe.id] = nil
	calm(self, foe)
end

-- A small one is gone. by: who burst it (0 = it burst by itself), n: with how much damage.
local function pop(self: Fight, foe: Foe, by: number, n: number?)
	drop(self, foe)
	self.emit("pop", { id = foe.id, by = by, n = n, x = foe.x, z = foe.z })
	if by ~= 0 and self.fell then
		self.fell(foe, false)
	end
end

-- What a hit does besides damage: a stun, a knight thrown into the air, or a boss knocked off balance.
-- Whoever is already swinging finishes the swing. Kit.Feel says which hits throw and how long that takes.
local function shake(self: Fight, blow: Blow, foe: Foe): (number?, number?, boolean?)
	local now, stun = self.now, blow.attack.stun
	local swinging = now < foe.busyUntil
	if foe.boss and swinging then
		return nil, nil, nil
	end
	if stun then
		stun = stun * (if foe.boss then F.bossStun else 1)
		foe.stunUntil = max(foe.stunUntil, now + stun)
	end
	if foe.boss then
		if blow.ultimate then
			foe.stunUntil = max(foe.stunUntil, now + F.stagger)
		end
		return stun, nil, blow.ultimate or nil
	end
	local power = Feel.power(blow.attack, blow.heavy, now - blow.hitAt)
	if power < 3 or swinging or now < foe.liftAt then
		return stun, nil, nil
	end
	local b = Feel.Blows[power]
	foe.liftAt = now + F.liftEvery
	foe.stunUntil = max(foe.stunUntil, now + b.time + b.rest + 0.2)
	return stun, power, nil
end

local function shove(foe: Foe, push: number, x: number, z: number)
	local far = gap(foe.x, foe.z, x, z)
	if far > 0.5 then
		local go = max(-0.9, push / far * (if foe.role == "heavy" then 0.4 else 1))
		foe.x += (foe.x - x) * go
		foe.z += (foe.z - z) * go
	end
end

-- share: less than the whole for those only touched by the splash. burn: burning ground, which moves nobody
local hitFoe: (Fight, Blow, Foe, number, number, number?, boolean?) -> number

-- What a blow has left over goes on to the next enemy, and so on: one blow of somebody strong enough sweeps the circle.
local function sweep(self: Fight, blow: Blow, from: Foe, over: number, burn: boolean?)
	local best: Foe?, bestFar = nil, math.huge
	for _, foe in self.foes do
		local far = gap(foe.x, foe.z, from.x, from.z) + (if foe.helper then 1000 else 0)
		if far < bestFar then
			best, bestFar = foe, far
		end
	end
	if best and over > 0 then
		hitFoe(self, blow, best, from.x, from.z, over / blow.amount, burn)
	end
end

-- How many times a hit counts on a boss that fights in rows: more while it is out of breath. A whole ultimate takes a set share
-- of its health at the recommended power, whoever the beast is, and half of that from a boss that still stands firm.
local function weight(self: Fight, blow: Blow, foe: Foe): number
	local bout = foe.bout
	if not bout then
		return 1
	end
	local open = Bosses.open(bout, self.now)
	if not blow.ultimate then
		return if open then B.openHits else 1
	end
	local most = foe.max * (if foe.captain then B.ultimate.captain else B.ultimate.mid) * blow.fighter.stats.power / self.asked
	return min(if open then B.openUltimate else 1, most * (if open then 1 else 0.5) / max(1, blow.whole or 1))
end

function hitFoe(self: Fight, blow: Blow, foe: Foe, x: number, z: number, share: number?, burn: boolean?): number
	if foe.hp <= 0 or self.foes[foe.id] ~= foe then
		return 0
	end
	local now, f, attack = self.now, blow.fighter, blow.attack
	local open = foe.bout ~= nil and Bosses.open(foe.bout, now)
	local n = max(1, math.floor(blow.amount * (share or 1) * weight(self, blow, foe) * (0.94 + 0.12 * self.rng()) + 0.5))
	local over = n - foe.hp
	foe.hp = max(foe.keeps, foe.hp - n)
	if foe.role == "swarm" and foe.hp <= 0 then
		pop(self, foe, f.id, n)
		if self.fast then
			sweep(self, blow, foe, over, burn)
		end
		return n
	end
	local stun, lift, stagger = nil, nil, nil
	if not burn then
		stun, lift, stagger = shake(self, blow, foe)
	end
	self.emit("hit", {
		id = foe.id, n = n, hp = foe.hp, big = (blow.heavy or attack.damage >= 1) and not share, attack = attack.id, by = f.id, source = blow.source,
		stun = stun, lift = lift, stagger = stagger, burn = burn, open = open or nil,
	})
	if self.struck and not foe.helper then
		self.struck(foe, n, blow.source)
	end
	if attack.slow then
		foe.slow, foe.slowUntil = attack.slow, now + 2
	end
	if attack.push and not burn and not foe.boss and now >= foe.busyUntil then
		shove(foe, attack.push, x, z)
	end
	if attack.heal and not f.down and f.hp < f.max then
		f.hp = min(f.max, f.hp + n * attack.heal)
		self.emit("heal", { hp = f.hp, max = f.max }, f.id)
	end
	if attack.id == f.stats.spells.basic.id and not share then
		local ready = f.ready.ultimate
		if ready and ready > now then
			f.ready.ultimate = max(now, ready - C.ultimateHitBack)
			if now >= f.tellAt then
				f.tellAt = now + 1
				self.emit("cool", { slot = "ultimate", left = f.ready.ultimate - now, length = Fight.wait(f, "ultimate", Fight.attackOf(f, "ultimate") :: Attack) }, f.id)
			end
		end
	end
	if foe.hp <= 0 then
		drop(self, foe)
		local last = self:left() == 0
		self.emit("die", { id = foe.id, by = f.id, last = last, x = foe.x, z = foe.z })
		if self.fell then
			self.fell(foe, last)
		end
		if last then
			for id, helper in self.foes do
				self.foes[id] = nil
				self.emit(if helper.role == "swarm" then "pop" else "die", { id = id, by = f.id, last = false, x = helper.x, z = helper.z })
			end
			self.pourAt = math.huge
			table.clear(self.actives)
		elseif self.fast then
			sweep(self, blow, foe, over, burn)
		end
	elseif foe.phases[foe.phase] and foe.hp / foe.max <= foe.phases[foe.phase] then
		foe.phase += 1
		foe.chain = 0
		foe.busyUntil = now + F.roar
		foe.dash, foe.state = nil, S.roar
		foe.nextAt = foe.busyUntil + 0.4
		calm(self, foe)
		if foe.bout then
			Bosses.stop(foe.bout)
			foe.leap, foe.stunUntil = nil, 0
		end
		self.emit("phase", { id = foe.id, n = foe.phase })
		pour(self, F.swarm.phase)
	end
	return n
end

-- The enemy within reach that stands closest to the others, so a strike with a radius hits most of them.
local function crowd(self: Fight, f: Fighter, radius: number): Foe?
	local best, most = nil :: Foe?, 0
	for _, foe in self.foes do
		if touchable(foe, f.x, f.z) <= C.reach then
			local n = 0
			for _, other in self.foes do
				n += if gap(foe.x, foe.z, other.x, other.z) <= radius + other.body then 1 else 0
			end
			if n > most then
				best, most = foe, n
			end
		end
	end
	return best
end

local function strikeNow(self: Fight, s: Struck)
	for _, foe in table.clone(self.foes) do
		if foe == s.target or (not s.target and gap(foe.x, foe.z, s.x, s.z) <= s.radius + foe.body) then
			hitFoe(self, s.blow, foe, s.x, s.z, 1)
		end
	end
end

-- An extra hit. Phones hear of it at once, with every field the caller gave; the damage falls o.after seconds later.
function Fight.strike(self: Fight, id: number, o: Strike): boolean
	local f = self.fighters[id]
	local radius = o.radius or 0
	local target = if f and not f.down then crowd(self, f, radius) else nil
	if not f or not target then
		return false
	end
	local fields = table.clone(o) :: { [any]: any }
	fields.by, fields.x, fields.z, fields.hitAt = id, o.x or target.x, o.z or target.z, self.now + (o.after or 0)
	self.emit("strike", fields)
	local s: Struck = {
		at = fields.hitAt, x = fields.x, z = fields.z, radius = radius, target = if radius == 0 then target else nil,
		blow = {
			fighter = f, attack = f.stats.spells.basic, amount = o.share * f.stats.power, source = if o.book then "book" else "beast",
			target = target, heavy = false, ultimate = false, hitAt = fields.hitAt,
		},
	}
	if o.after then
		table.insert(self.strikes, s)
	else
		strikeNow(self, s)
	end
	return true
end

local function hurt(self: Fight, f: Fighter, foe: Foe, attack: Attack, x: number, z: number)
	local now = self.now
	if f.down or now < f.graceUntil then
		return
	elseif now < f.safeUntil then
		local perfect = now - f.dodgedAt <= C.perfect + C.mercy
		if perfect then
			f.edgeUntil = now + C.perfectTime
		end
		self.emit("miss", { attack = attack.id, perfect = perfect or nil }, f.id)
		return
	end
	local n = attack.damage * foe.damage
	f.graceUntil = now + F.grace
	f.hurtAt = now
	f.hp = max(f.max * f.least, f.hp - n)
	if attack.stun then
		f.stunUntil = max(f.stunUntil, now + attack.stun)
	end
	self.emit("hurt", { n = math.floor(n + 0.5), hp = f.hp, max = f.max, attack = attack.id, x = x, z = z, by = foe.id }, f.id)
	if f.hp <= 0 then
		f.down = true
		self.emit("down", { seconds = F.getUp, attack = attack.id }, f.id)
	end
end

local function prey(self: Fight, foe: Foe): (Fighter?, number)
	local best: Fighter?, bestD = nil, math.huge
	for _, f in self.fighters do
		if f.here and not f.down then
			local d = gap(f.x, f.z, foe.x, foe.z)
			if d < bestD then
				best, bestD = f, d
			end
		end
	end
	return best, bestD
end

-- How many attacks in a row a boss makes before it rests.
local function inRow(foe: Foe): number
	return if foe.boss then min(F.chain, foe.phase) else 1
end

local function choose(self: Fight, foe: Foe, far: number): Attack?
	local now = self.now
	local total = 0
	local list = {}
	local ending = inRow(foe) > 1 and foe.chain == inRow(foe) - 1
	for i, attack in foe.attacks do
		if (attack.phase or 1) <= foe.phase and now >= (foe.ready[attack.id] or 0) and far <= Shapes.reach(attack) + foe.body then
			local w = (attack.weight or 1) * (if attack.id == foe.last then 0.25 else 1)
			if ending and i == #foe.attacks then
				w *= 3 -- the biggest one is last in the list and ends a row best
			end
			total += w
			table.insert(list, { attack = attack, w = w })
		end
	end
	local at = self.rng() * total
	for _, item in list do
		at -= item.w
		if at <= 0 then
			return item.attack
		end
	end
	return nil
end

-- Marks an attack on the ground and sends its blows on their way. n: which one of the marks that follow the player.
local function announce(self: Fight, foe: Foe, attack: Attack, tx: number, tz: number, hitAt: number, n: number?): (number, { Shapes.Piece })
	local spots = Shapes.spots(attack, tx, tz, self.x, self.z, self.radius, self.rng)
	if attack.shape == "flood" then
		tx, tz = self.x, self.z
	end
	-- the opening of a ring never begins where the player stands
	local way = if attack.shape == "ring" and attack.angle then (attack.angle / 2 + B.beside) * (if self.rng() < 0.5 then -1 else 1) else nil
	local aim: Shapes.Aim = { x = foe.x, z = foe.z, face = foe.face, tx = tx, tz = tz, hitAt = hitAt, spots = spots, arena = self.radius + F.edge, way = way }
	local pieces = Shapes.pieces(attack, aim)
	local ends = hitAt + Shapes.length(attack)
	table.insert(self.actives, {
		foe = foe, blow = nil, attack = attack, pieces = pieces, done = {}, struck = nobody(#pieces), ends = ends,
	})
	self.emit("warn", { id = foe.id, attack = attack.id, x = foe.x, z = foe.z, face = foe.face, tx = tx, tz = tz, hitAt = hitAt, spots = spots, way = way, n = n })
	return ends, pieces
end

-- Where somebody who runs will be when the blow lands: further round the boss, nearer to it or further away, just as they go.
local function ahead(self: Fight, foe: Foe, f: Fighter, time: number): (number, number)
	local ox, oz = placeAt(f, self.now - B.look)
	local moved = gap(f.x, f.z, ox, oz)
	if moved < 1 then
		return f.x, f.z
	end
	local on = min(1, B.run * B.look / moved) * time / B.look -- a dash counts as running
	local far, way = gap(f.x, f.z, foe.x, foe.z), Shapes.faceTo(foe.x, foe.z, f.x, f.z)
	local round = Shapes.turn(Shapes.faceTo(foe.x, foe.z, ox, oz), way) * on
	local to = max(4, far + (far - gap(ox, oz, foe.x, foe.z)) * on)
	local turn = math.rad(way + max(-150, min(150, round)))
	local dx, dz = foe.x - math.sin(turn) * to - self.x, foe.z - math.cos(turn) * to - self.z
	local inside = min(1, (self.radius - 2) / max(0.1, sqrt(dx * dx + dz * dz)))
	return self.x + dx * inside, self.z + dz * inside
end

-- The next mark that follows the player.
local function hunting(self: Fight)
	local now = self.now
	for i = #self.hunts, 1, -1 do
		local h = self.hunts[i]
		if now < self.holdUntil then
			h.at = max(h.at, self.holdUntil + 0.3)
		elseif now >= h.at then
			local f, bout = prey(self, h.foe), h.foe.bout
			if f then
				local x, z = f.x, f.z
				if bout and Bosses.leads(bout, h.foe.phase) then
					x, z = ahead(self, h.foe, f, h.warn)
				end
				announce(self, h.foe, h.attack, x, z, now + h.warn, h.n)
			end
			h.n, h.at = h.n + 1, h.at + (h.attack.gap or 0.5)
			if h.n > (h.attack.hunt or 1) then
				table.remove(self.hunts, i)
			end
		end
	end
end

-- move: the step in the row of a boss
local function strike(self: Fight, foe: Foe, attack: Attack, f: Fighter, move: Bosses.Move?)
	local now, bout = self.now, foe.bout
	local warn = if bout and move then Bosses.warn(bout, foe.phase, move) else attack.warn or 1
	local hitAt = now + warn
	local tx, tz = f.x, f.z
	if bout and Bosses.leads(bout, foe.phase) then
		tx, tz = ahead(self, foe, f, warn)
	end
	foe.face = Shapes.faceTo(foe.x, foe.z, tx, tz)
	local ends, pieces = announce(self, foe, attack, tx, tz, hitAt)
	if attack.hunt then
		local gap = attack.gap or 0.5
		table.insert(self.hunts, { foe = foe, attack = attack, n = 2, at = now + gap, warn = warn })
		ends = hitAt + (attack.hunt - 1) * gap
	end
	foe.leap = if attack.leap then { foe.x, foe.z, tx, tz, hitAt } else nil
	local hot = attack.linger
	if hot then
		table.insert(self.patches, {
			x = tx, z = tz, radius = hot.radius, gap = hot.gap, nextAt = ends, ends = ends + hot.time, blow = nil, foe = foe, told = false,
			attack = { id = attack.id, name = attack.name, shape = "zone", damage = hot.damage, cooldown = 0 } :: Attack,
		})
	end
	foe.state, foe.strikeAt = S.windup, hitAt
	foe.ready[attack.id] = now + attack.cooldown
	foe.chain += 1
	if bout and move then
		foe.busyUntil, foe.nextAt = Bosses.after(bout, foe.phase, move, hitAt, ends)
	elseif foe.chain < inRow(foe) then
		foe.busyUntil = ends + F.chainGap
		foe.nextAt = foe.busyUntil
	else
		foe.busyUntil = ends + (if foe.boss then F.settle else 0.45)
		foe.backTill = foe.busyUntil + (if foe.boss or foe.role == "heavy" then 0 else F.hop)
		foe.nextAt = if foe.boss then foe.busyUntil + F.bossRest + F.chainRest * (foe.chain - 1) else foe.backTill + 0.2
		foe.chain = 0
	end
	foe.last = attack.id
	foe.dash = if attack.shape == "charge" then pieces else nil
end

local function windups(self: Fight): number
	local n = 0
	for _, foe in self.foes do
		if foe.state == S.windup and foe.role ~= "swarm" then
			n += 1
		end
	end
	return n
end

local function keepInside(self: Fight, foe: Foe)
	local dx, dz = foe.x - self.x, foe.z - self.z
	local far = sqrt(dx * dx + dz * dz)
	local edge = self.radius - 2
	if far > edge then
		foe.x, foe.z = self.x + dx / far * edge, self.z + dz / far * edge
	end
end

local function face(foe: Foe, to: number, most: number)
	foe.face = (foe.face + max(-most, min(most, Shapes.turn(foe.face, to)))) % 360
end

-- Nobody has come yet: it strolls around its post, stops, looks about, and strolls on.
local function stroll(self: Fight, foe: Foe, dt: number)
	local now, to = self.now, foe.strollTo
	if now >= foe.strollAt then
		if to then
			to, foe.strollAt = nil, now + 0.6 + self.rng() * 1.8
			foe.look = foe.face + (self.rng() - 0.5) * 220
		else
			local turn, far = self.rng() * 2 * math.pi, 3 + self.rng() * F.strollFar
			to, foe.strollAt = { foe.post[1] + math.cos(turn) * far, foe.post[2] + math.sin(turn) * far }, now + 3.5
		end
		foe.strollTo = to
	end
	if not to then
		foe.state = S.idle
		face(foe, foe.look, 130 * dt)
		return
	end
	local dx, dz = to[1] - foe.x, to[2] - foe.z
	local far = sqrt(dx * dx + dz * dz)
	if far < 0.6 then
		foe.strollAt = now
		return
	end
	local pace = min(foe.speed * F.strollPace * dt, far)
	foe.x += dx / far * pace
	foe.z += dz / far * pace
	foe.state = S.walk
	face(foe, Shapes.faceTo(foe.x, foe.z, to[1], to[2]), 260 * dt)
	keepInside(self, foe)
end

-- It sees a player after a stroll: a moment of surprise, then the fight.
local function notice(self: Fight, foe: Foe, f: Fighter): boolean
	if foe.strollAt == 0 then
		return false
	end
	foe.strollAt, foe.strollTo = 0, nil
	foe.state = S.idle
	foe.face = Shapes.faceTo(foe.x, foe.z, f.x, f.z)
	foe.busyUntil = self.now + 0.35 + self.rng() * 0.45
	foe.nextAt = max(foe.nextAt, foe.busyUntil + 0.3)
	self.emit("notice", { id = foe.id })
	return true
end

-- Close to a devil the smaller enemies lose heart now and then: a few steps back and a late attack.
local function shies(self: Fight, foe: Foe, f: Fighter, far: number): boolean
	local beast = f.stats.beast
	if foe.boss or far > F.dread.reach or not (beast and Content.grind.Beast.devils[beast]) then
		return false
	end
	local now = self.now
	if now >= foe.dreadAt then
		foe.dreadAt = now + F.dread.every * (0.7 + self.rng() * 0.6)
		foe.dreadTill = now + F.dread.time
		foe.nextAt = max(foe.nextAt, now + F.dread.time + 0.3)
	end
	return now < foe.dreadTill
end

-- A small one: straight at the player in a wobbly line, a jump, and it bursts.
local function scurry(self: Fight, foe: Foe, dt: number)
	local now = self.now
	if now < max(foe.busyUntil, foe.stunUntil) then
		return
	elseif foe.strikeAt > 0 then
		pop(self, foe, 0)
		return
	end
	local f, far = prey(self, foe)
	if not f then
		foe.state = S.idle
	elseif far <= foe.reach then
		strike(self, foe, foe.attacks[1], f)
		foe.busyUntil = foe.strikeAt + C.mercy + 0.1
	else
		local way = math.atan2(f.z - foe.z, f.x - foe.x) + math.sin(now * 5 + foe.id) * 0.7
		local pace = foe.speed * (if now < foe.slowUntil then foe.slow else 1) * dt
		local x, z = foe.x + math.cos(way) * pace, foe.z + math.sin(way) * pace
		foe.face, foe.state = Shapes.faceTo(foe.x, foe.z, x, z), S.walk
		foe.x, foe.z = x, z
		keepInside(self, foe)
	end
end

-- A boss in its row of attacks: the next one, or out of breath. True if it has decided what to do.
local function perform(self: Fight, foe: Foe, bout: Bosses.Bout, f: Fighter, far: number): boolean
	if self.now < foe.nextAt then
		return false
	end
	local move = Bosses.next(bout, foe.phase, self.now, self.rng, function(attack: Attack): boolean
		return far <= Shapes.reach(attack) + foe.body
	end)
	if move then
		strike(self, foe, move.attack, f, move)
	end
	return move ~= nil
end

-- What a boss does while it is busy: it flies to the mark it jumps to, and phones hear when it is out of breath.
local function carry(self: Fight, foe: Foe, bout: Bosses.Bout)
	local now, leap = self.now, foe.leap
	if leap and now >= leap[5] - B.leap then
		local x = min(1, 1 - (leap[5] - now) / B.leap)
		foe.x, foe.z = leap[1] + (leap[3] - leap[1]) * x, leap[2] + (leap[4] - leap[2]) * x
		keepInside(self, foe)
		foe.leap = if x >= 1 then nil else leap
	end
	if not bout.told and now >= bout.openAt then
		bout.told = true
		foe.stunUntil = max(foe.stunUntil, bout.openTill)
		self.emit("open", { id = foe.id, time = bout.openTill - now })
	end
end

-- Where to go between two attacks: toward the player (1 to -1) and sideways around them.
local function roam(self: Fight, foe: Foe, far: number, shy: boolean): (number, number)
	local now, O = self.now, F.circle
	if now >= foe.sideAt then
		foe.side = if self.rng() < 0.5 then -1 else 1
		foe.sideAt = now + O.change * (0.6 + self.rng() * 0.8)
	end
	local across = foe.side * (if foe.boss then O.boss else O.pace)
	if shy then
		return -0.7, 0
	elseif now < foe.backTill then
		return -1.2, 0
	elseif far > foe.reach * 0.8 then
		return 1, across * 0.7
	elseif foe.role == "caster" and far < foe.reach * 0.45 then
		return -0.7, across
	end
	return 0, across
end

-- Light ones storm in from far away now and then.
local function storms(self: Fight, foe: Foe, far: number): boolean
	local now, R = self.now, F.rush
	if now >= foe.rushAt and far > foe.reach + R.from and foe.role ~= "caster" and foe.role ~= "heavy" and not foe.boss then
		foe.rushAt, foe.rushTill = now + R.every * (0.7 + self.rng() * 0.8), now + R.time
		self.emit("rush", { id = foe.id })
	end
	return now < foe.rushTill
end

local function think(self: Fight, foe: Foe, dt: number)
	local now = self.now
	if foe.role == "swarm" then
		scurry(self, foe, dt)
		return
	end
	if foe.dash then
		for _, p in foe.dash do
			if now >= p.at and now <= p.till + dt then
				foe.x, foe.z = Shapes.dashAt(p, now)
				foe.face = p.face
				keepInside(self, foe)
			end
		end
	end
	local bout = foe.bout
	if bout then
		carry(self, foe, bout)
	end
	if now < foe.busyUntil then
		if foe.state == S.windup and now >= foe.strikeAt then
			foe.state = S.strike
		end
		return
	elseif now < foe.stunUntil then
		foe.state = S.stun
		return
	end
	foe.dash = nil
	if now < self.holdUntil then
		foe.state = S.idle
		return
	end
	local f, far = prey(self, foe)
	if not f then
		stroll(self, foe, dt)
		return
	elseif notice(self, foe, f) then
		return
	end
	local shy = shies(self, foe, f, far)
	if bout then
		if perform(self, foe, bout, f, far) then
			return
		end
	elseif not shy and now >= foe.nextAt and (foe.boss or windups(self) < self.attackers) then
		if foe.boss or far <= foe.reach + 1 then
			local attack = choose(self, foe, far)
			if attack then
				strike(self, foe, attack, f)
				return
			end
		end
	end
	local toX, toZ = (f.x - foe.x) / max(far, 0.01), (f.z - foe.z) / max(far, 0.01)
	local want, across = roam(self, foe, far, shy)
	local fast = if bout then (if now >= foe.nextAt then B.hurry else B.stalk) elseif storms(self, foe, far) then F.rush.pace elseif want < -1 then 1.4 else 1
	local mx, mz = toX * want - toZ * across, toZ * want + toX * across
	for _, other in self.foes do
		if other ~= foe and other.role ~= "swarm" then -- nobody stands inside anybody
			local dx, dz = foe.x - other.x, foe.z - other.z
			local d = sqrt(dx * dx + dz * dz)
			local room = foe.body + other.body + 1.6
			if d < room then
				if d < 0.05 then
					dx, dz, d = self.rng() - 0.5, self.rng() - 0.5, 0.5
				end
				local push = (room - d) / room * 1.6
				mx += dx / d * push
				mz += dz / d * push
			end
		end
	end
	local len = sqrt(mx * mx + mz * mz)
	if len > 0.12 then
		local pace = foe.speed * (if now < foe.slowUntil then foe.slow else 1) * min(1, len) * fast
		foe.x += mx / len * pace * dt
		foe.z += mz / len * pace * dt
		keepInside(self, foe)
		foe.state = S.walk
	else
		foe.state = S.idle
	end
	face(foe, Shapes.faceTo(foe.x, foe.z, f.x, f.z), 420 * dt)
end

-- ───────────────────────── every step ─────────────────────────

-- A flying spell arrives. The heavy one also touches everybody close to its target.
local function land(self: Fight, blow: Blow, foe: Foe)
	local f = blow.fighter
	hitFoe(self, blow, foe, f.x, f.z)
	if blow.heavy then
		-- a copy, because a hit can remove enemies
		for _, other in table.clone(self.foes) do
			if other ~= foe and gap(other.x, other.z, foe.x, foe.z) <= C.splash + other.body then
				hitFoe(self, blow, other, foe.x, foe.z, C.splashShare)
			end
		end
	end
end

local function landPlayer(self: Fight, a: Active, blow: Blow)
	local now, f = self.now, blow.fighter
	for i, p in a.pieces do
		if not a.done[i] and now >= p.at then
			if a.attack.shape == "orbit" then
				p.x, p.z = f.x, f.z
			end
			local struck = a.struck[i]
			-- a copy, because a hit can remove enemies
			for id, foe in table.clone(self.foes) do
				if not struck[id] and Shapes.touches(p, now, foe.x, foe.z, foe.body) then
					struck[id] = true
					hitFoe(self, blow, foe, p.x, p.z)
				end
			end
			if now >= p.till then
				a.done[i] = true
			end
		end
	end
end

local function landFoe(self: Fight, a: Active, foe: Foe)
	local now = self.now
	local seen = now - C.mercy -- the moment players see on their screens
	for i, p in a.pieces do
		if not a.done[i] and seen >= p.at then
			local still = p.till <= p.at
			local struck = a.struck[i]
			for id, f in self.fighters do
				if not struck[id] and Shapes.touches(p, seen, f.x, f.z, F.playerBody) then
					local clear = false
					if still then
						local ox, oz = placeAt(f, p.at)
						clear = not Shapes.touches(p, seen, ox, oz, F.playerBody)
					end
					if not clear then
						struck[id] = true
						hurt(self, f, foe, a.attack, p.x, p.z)
					end
				end
			end
			if still or seen >= p.till then
				a.done[i] = true
			end
		end
	end
end

-- A devil goes through its own list of attacks one after the other. Every other beast repeats the same one.
local function beastAttack(f: Fighter, beast: any, n: number): Attack
	if not beast.chain then
		return beast.basic
	end
	f.turns[n] = f.turns[n] % #beast.chain + 1
	return beast.chain[f.turns[n]]
end

local function beastTurn(self: Fight, f: Fighter)
	local s, now = f.stats, self.now
	for n = 1, 2 do
		local id = if n == 1 then s.beast else s.second
		local at = if n == 1 then f.beastAt else f.secondAt
		if id and now >= at then
			local beast = Content.beast[id]
			local target = self:target(f, nil)
			if beast and target then
				local attack = beastAttack(f, beast, n)
				local lead = attack.warn or C.beast
				local nextAt = now + attack.cooldown * (1 - s.speed)
				if n == 1 then
					f.beastAt = nextAt
				else
					f.secondAt = nextAt
				end
				launch(self, {
					fighter = f, attack = attack, target = target, source = if n == 1 then "beast" else "second",
					amount = attack.damage * s.book * (if n == 1 then s.share else s.secondShare),
					heavy = false, ultimate = false, hitAt = now + lead,
				}, lead)
			end
		end
	end
end

-- Burning ground hurts everybody who stands on it, once every gap. When it starts to burn, phones hear of it first.
local function smoulder(self: Fight, p: Patch)
	local now, blow, foe = self.now, p.blow, p.foe
	if not p.told then
		p.told = true
		self.emit("burn", {
			attack = p.attack.id, x = p.x, z = p.z, radius = p.radius, time = p.ends - now,
			by = if blow then blow.fighter.id else nil, id = if foe then foe.id else nil,
		})
	elseif blow then
		for _, other in table.clone(self.foes) do
			if gap(other.x, other.z, p.x, p.z) <= p.radius + other.body then
				hitFoe(self, blow, other, p.x, p.z, 1, true)
			end
		end
	elseif foe then
		for _, f in self.fighters do
			if now >= f.safeUntil and gap(f.x, f.z, p.x, p.z) <= p.radius then
				hurt(self, f, foe, p.attack, p.x, p.z)
			end
		end
	end
end

local function burning(self: Fight)
	for i = #self.patches, 1, -1 do
		local p = self.patches[i]
		if self.now > p.ends or (p.foe and self.foes[p.foe.id] ~= p.foe) then
			table.remove(self.patches, i)
		elseif self.now >= p.nextAt then
			p.nextAt += p.gap
			smoulder(self, p)
		end
	end
end

-- Auto-farm presses the ultimate too, for bosses that can be hit right now.
local function big(self: Fight, f: Fighter)
	for _, foe in self.foes do
		-- in a race it is kept for a captain, unless a smaller boss would hold the race up
		local worth = foe.captain or not self.fast or foe.hp > f.stats.power * R.outlive
		if foe.boss and worth and self.now > foe.busyUntil - 1 and foe.hp > foe.max * 0.15 then
			self:cast(f.id, "ultimate", nil, true)
			return
		end
	end
end

-- Grimoire and beast fight by themselves, a little slower than under your own hand. A pressed button goes first:
-- after it, that side waits a moment for the player.
local function alone(self: Fight, f: Fighter)
	local now = self.now
	local swift = f.auto or self.fast
	local function due(slot: string): boolean
		return now >= (f.ready[slot] or 0) + (if swift then 0 else A.late)
	end
	if f.auto then
		big(self, f)
	end
	if f.beastAuto and now >= f.beastFree and due("special") then
		self:cast(f.id, "special", nil, true)
	end
	if f.bookAuto and now >= f.bookFree then
		if due("skill2") then
			self:cast(f.id, "skill2", nil, true)
		end
		if due("skill1") then
			self:cast(f.id, "skill1", nil, true)
		end
		if now >= f.stepAt + Combo.wait(math.max(1, f.step), f.stats.speed) * (if swift then 1 else A.slow) then
			self:cast(f.id, "basic", nil, true)
		end
	end
end

function Fight.step(self: Fight, now: number, dt: number)
	self.now = now
	local anyone = false
	for _, f in self.fighters do
		table.insert(f.trail, { now, f.x, f.z })
		if #f.trail > 10 then
			table.remove(f.trail, 1)
		end
		if not f.down then
			anyone = anyone or f.here
			if f.hp < f.max and now - f.hurtAt > 4 then
				f.hp = min(f.max, f.hp + f.max * F.regen * dt)
				if now >= f.healAt or f.hp >= f.max then
					f.healAt = now + 0.5
					self.emit("heal", { hp = f.hp, max = f.max }, f.id)
				end
			end
			if f.here and next(self.foes) and now >= f.stunUntil and now >= f.busyUntil then
				local wish = f.wish
				if wish and (now > wish.till or self:cast(f.id, wish.slot)) then
					f.wish = nil
				end
				beastTurn(self, f)
				alone(self, f)
			end
		end
	end

	-- nobody in the circle: enemies wait and recover, so a fight cannot be won from outside
	if anyone or not next(self.foes) then
		self.awaySince = nil
	else
		self.awaySince = self.awaySince or now
		if now - (self.awaySince :: number) > 4 then
			for _, foe in self.foes do
				foe.hp = min(foe.max, foe.hp + foe.max * 0.2 * dt)
			end
		end
	end

	for i = #self.strikes, 1, -1 do
		if now >= self.strikes[i].at then
			strikeNow(self, table.remove(self.strikes, i) :: Struck)
		end
	end
	for _, foe in table.clone(self.foes) do -- a small one may burst meanwhile
		think(self, foe, dt)
	end
	hunting(self)
	if now >= self.pourAt then
		self.pourAt = now + F.swarm.every * (0.8 + self.rng() * 0.4)
		local room = self.pourMost - smallOnes(self)
		if anyone and room > 0 then
			pour(self, min(room, self.pourFew))
		end
	end
	for _, f in self.fighters do -- a dash goes right through the small ones
		if now - f.dodgedAt < F.swarm.dashTime then
			for _, foe in table.clone(self.foes) do
				if foe.role == "swarm" and gap(f.x, f.z, foe.x, foe.z) < F.swarm.dash then
					pop(self, foe, f.id)
				end
			end
		end
	end

	for i = #self.flights, 1, -1 do
		local b = self.flights[i]
		if now >= b.at then
			table.remove(self.flights, i)
			local foe = self.foes[b.target] or nearest(self, b.x, b.z, 16)
			if foe then
				land(self, b.blow, foe)
			end
		else
			local foe = self.foes[b.target]
			if foe then
				b.x, b.z = foe.x, foe.z
			end
		end
	end

	for _, a in table.clone(self.actives) do
		if a.blow then
			landPlayer(self, a, a.blow)
		elseif a.foe and self.foes[a.foe.id] == a.foe then
			landFoe(self, a, a.foe)
		end
	end
	for i = #self.actives, 1, -1 do
		if now > self.actives[i].ends + C.mercy + 0.1 then
			table.remove(self.actives, i)
		end
	end
	burning(self)
end

return Fight
